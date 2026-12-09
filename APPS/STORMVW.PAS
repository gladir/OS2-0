{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/meteopolis)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: STORMVW - StormView Radar, visualisation meteorologique
                (radar anime, alertes meteo, foudre, stations, suivi de
                cellules orageuses et mesures) pour le Presentation
                Manager d'OS2-Zero (dossier Science).

  Ligne de commande (celle de la version DOS) :
    STORMVW [fichier ...] [options]
      fichier           .SVR (sequence), .ASC (grille ESRI, une image par
                        fichier) ou .LST (liste de fichiers) ; plusieurs
                        fichiers = animation
      /? ou /AIDE       aide
      /SOURCE:nom       MRMS, NEXRAD, NOWCOAST, HRRR, RAINVIEWER ou GEOMET
      /TITRE:texte      titre de la sequence
      /PAS:minutes      pas de temps entre les images (fichiers .ASC)
      /HEURE:hh:mm      heure de la premiere image (fichiers .ASC)
      /MMH              valeurs des .ASC en mm/h (converties en dBZ)
      /LIEU:lon,lat     centre la carte sur cette position
      /ZOOM:n           facteur de zoom initial
      /VITESSE:ms       delai entre les images, de 100 a 3000 (700)
      /SEUIL:dbz        seuil d'affichage radar : 10, 20, 30 ou 40 dBZ
      /SANSANIM         ne lance pas l'animation au demarrage
      /SANSBOUCLE       arrete l'animation a la derniere image
      /SOURCES          liste les sources prises en charge
      /LISTE            liste les echantillons (repertoire C:\STORMVW)
      /URL              adresse de telechargement de la source
      /EXPORT:fichier   convertit la sequence en .SVR (sans fenetre)
      /TEST             essais automatiques (resultat sur COM1)
    Sans fichier : ouvre C:\STORMVW\OKLAHOMA.SVR.

  Fonctionnement (celui de la version DOS) :
    Une sequence est une suite d'images radar (au plus 24) sur une
    grille d'au plus 120 x 80 cases ; chaque case garde un niveau de 0
    a 35 (2 dBZ par niveau). Le fichier .SVR (texte) donne la source, le
    titre, le produit, la boite geographique (BOITE), la grille, le pas,
    les lieux, les stations (temperature, vent, rafale, pression), la
    foudre (heure, position), les alertes (type, debut, fin, polygone,
    details) et les images (TRAME hh:mm puis une ligne par rangee, un
    caractere 0-9 A-Z par case) ; un balayage polaire (RADAR, RADIAUX)
    est converti en grille. Le fichier .ASC est une grille ESRI ASCII
    (gdal_translate -of AAIGrid), reduite si elle depasse 120 x 80
    (maximum des cases regroupees) ; .LST liste des .ASC (options
    SOURCE, PAS, HEURE, MMH, TITRE). Les cellules orageuses sont les
    zones connexes d'au moins 40 dBZ (3 cases ou plus, parcours en
    largeur), avec leur centre et leur maximum. Le suivi d'une cellule
    cherche, image apres image (en avant puis en arriere), la cellule la
    plus proche de la position prevue (vitesse estimee), puis donne la
    vitesse, le cap, la trajectoire prevue a +1 h et +2 h et l'heure
    d'arrivee sur le lieu choisi. La carte est une projection
    equirectangulaire (cosinus de la latitude du centre) avec contours,
    villes, grille de latitudes et longitudes, echelle et boutons de
    zoom. La mesure donne la distance (haversine) et le cap.

  Portage vers OS2-Zero de STORMVIEW.PAS du depot METEOPOLIS (Turbo
  Pascal 7, Free Pascal : unites Graph (BGI 640 x 480), Crt, Dos et
  souris INT 33h, menus deroulants et boites dessines par le
  programme). Les donnees, la lecture des fichiers, les calculs, les
  dessins de la carte et des panneaux et toutes les commandes sont
  conserves. Pour OS/2 :
  - fenetre de Presentation Manager de 640 x 432 points ; l'ecran est
    dessine dans une image en memoire (couche Graph emulee : traits,
    rectangles, cercles, ellipses, police 8 x 8 du BGI, fenetre de
    dessin) recopiee par GpiDrawBits ;
  - barre de menus d'OS/2 (Fichier, Source, Couches, Animation,
    Outils, Aide) a la place des menus dessines, avec mnemoniques,
    raccourcis, coches (source, couches, seuil, lecture, boucle, outil)
    et choix grises ; menu contextuel d'OS/2 sur la carte (bouton 2) ;
    le bouton Couches de la barre d'outils ouvre le menu des couches ;
  - barre d'outils, ligne du temps et barre d'etat grises d'OS/2
    (boutons en relief) ; carte et panneaux gardent le fond noir du
    radar ;
  - boites de dialogue grises d'OS/2 : Ouvrir (nom, repertoires,
    fichiers *.SVR, *.ASC, *.LST avec leur taille, case Tous les
    fichiers), Exporter la sequence (meme boite, bouton Enregistrer),
    choix d'un echantillon (liste de PM), Informations sur la sequence,
    Aide, Legende (pastilles de couleur), Formats, Source, A propos ;
  - l'animation avance a la minuterie de PM (WM_TIMER) au lieu de la
    boucle avec Delay, et s'arrete pendant qu'un menu ou une boite est
    ouvert ; souris de PM (glisser la carte, ligne du temps, clics) ;
  - les echantillons (repertoire TEST de la version DOS) sont dans
    C:\STORMVW ; GRANDSLACS.SVR devient GRDLACS.SVR (nom 8.3) ;
  - une erreur de lecture au demarrage est montree dans une boite de
    message (la fenetre s'ouvre vide) ; /GENERER (Free Pascal) n'est
    pas repris ; gardes contre les divisions par zero (le processeur
    arithmetique d'OS2-Zero ne masque pas les exceptions) ;
  - mode /TEST : lecture de tous les echantillons, cellules, suivi,
    mesure, export puis relecture, dessin, resultat sur COM1.
}

Program STORMVW;

{$R-,S-,I-}

Const
 MaxCols=120;      { Taille maximale de la grille radar }
 MaxRows=80;
 MaxFrames=24;     { Nombre maximal d'images dans une sequence }
 MaxAlerts=16;
 MaxPoly=20;
 MaxStations=12;
 MaxStrikes=300;
 MaxLieux=10;
 MaxCells=12;
 MaxCoast=1100;
 NbSrc=6;
 NbKind=10;
 NbCity=94;
 CoastCount=56;

 { Disposition de la zone client (640 x 432) : sans la barre de menus
   dessinee de la version DOS (celle d'OS/2 la remplace) }
 ScrW=640;
 ScrH=432;
 ToolY1=0;
 ToolY2=21;
 PanY1=23;
 PanY2=388;
 LeftX2=127;
 MapX1=129;
 MapX2=478;
 MapY1=23;
 MapY2=388;
 MapW=350;
 MapH=366;
 RightX1=481;
 TimeY1=390;
 TimeY2=409;
 StatY1=411;

 CellLvl=20;       { Niveau minimal (40 dBZ) d'un noyau orageux }

 DirSep='\';

 { couleurs et styles du BGI }
 Black = 0; Blue = 1; Green = 2; Cyan = 3; Red = 4; Magenta = 5; Brown = 6;
 LightGray = 7; DarkGray = 8; LightBlue = 9; LightGreen = 10; LightCyan = 11;
 LightRed = 12; LightMagenta = 13; Yellow = 14; White = 15;
 EmptyFill = 0; SolidFill = 1;
 SolidLn = 0; DottedLn = 1; DashedLn = 3; NormWidth = 1; ThickWidth = 3;
 DefaultFont = 0; HorizDir = 0;

 { Presentation Manager }
 WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_CONTROL = $0030;
 WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
 WM_INITMENU = $0033; WM_MENUEND = $0035;
 WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
 WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074;
 WM_CHAR = $007A; WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30; MB_MOVEABLE = $4000;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_NEWLINE = $08; VK_ESC = $0F; VK_SPACE = $10;
 VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
 VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
 VK_ENTER = $1E; VK_F1 = $20;
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
 SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20; ID_PLIST = 21; ID_FDIRS = 30; ID_FFILES = 31;
 ID_FPATH = 32; ID_FALL = 33;
 PmChW = 8; PmChH = 16;
 TIMER_MS = 50;

 { commandes ajoutees a celles de la version DOS }
 CM_SEQINFO = 104;
 CM_NEXTLIEU = 508;
 CM_CENTERHERE = 509;
 CM_CANCEL = 510;

 { couleurs de PM correspondant aux 16 couleurs du VGA (pastilles de la
   Legende) }
 PmOfVga : Array[0..15] Of LongInt = (-1, 9, 12, 13, 10, 11, 14, 15, 8, 1, 4, 5, 2, 3, 6, -2);

Const
  Font8 : Array[0..2047] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$7E,$81,$A5,$81,$BD,$99,$81,$7E,
    $7E,$FF,$DB,$FF,$C3,$E7,$FF,$7E,$6C,$FE,$FE,$FE,$7C,$38,$10,$00,
    $10,$38,$7C,$FE,$7C,$38,$10,$00,$38,$7C,$38,$FE,$FE,$7C,$38,$7C,
    $10,$10,$38,$7C,$FE,$7C,$38,$7C,$00,$00,$18,$3C,$3C,$18,$00,$00,
    $FF,$FF,$E7,$C3,$C3,$E7,$FF,$FF,$00,$3C,$66,$42,$42,$66,$3C,$00,
    $FF,$C3,$99,$BD,$BD,$99,$C3,$FF,$0F,$07,$0F,$7D,$CC,$CC,$CC,$78,
    $3C,$66,$66,$66,$3C,$18,$7E,$18,$3F,$33,$3F,$30,$30,$70,$F0,$E0,
    $7F,$63,$7F,$63,$63,$67,$E6,$C0,$99,$5A,$3C,$E7,$E7,$3C,$5A,$99,
    $80,$E0,$F8,$FE,$F8,$E0,$80,$00,$02,$0E,$3E,$FE,$3E,$0E,$02,$00,
    $18,$3C,$7E,$18,$18,$7E,$3C,$18,$66,$66,$66,$66,$66,$00,$66,$00,
    $7F,$DB,$DB,$7B,$1B,$1B,$1B,$00,$3E,$63,$38,$6C,$6C,$38,$CC,$78,
    $00,$00,$00,$00,$7E,$7E,$7E,$00,$18,$3C,$7E,$18,$7E,$3C,$18,$FF,
    $18,$3C,$7E,$18,$18,$18,$18,$00,$18,$18,$18,$18,$7E,$3C,$18,$00,
    $00,$18,$0C,$FE,$0C,$18,$00,$00,$00,$30,$60,$FE,$60,$30,$00,$00,
    $00,$00,$C0,$C0,$C0,$FE,$00,$00,$00,$24,$66,$FF,$66,$24,$00,$00,
    $00,$18,$3C,$7E,$FF,$FF,$00,$00,$00,$FF,$FF,$7E,$3C,$18,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$30,$78,$78,$78,$30,$00,$30,$00,
    $6C,$6C,$6C,$00,$00,$00,$00,$00,$6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
    $30,$7C,$C0,$78,$0C,$F8,$30,$00,$00,$C6,$CC,$18,$30,$66,$C6,$00,
    $38,$6C,$38,$76,$DC,$CC,$76,$00,$60,$60,$C0,$00,$00,$00,$00,$00,
    $18,$30,$60,$60,$60,$30,$18,$00,$60,$30,$18,$18,$18,$30,$60,$00,
    $00,$66,$3C,$FF,$3C,$66,$00,$00,$00,$30,$30,$FC,$30,$30,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$60,$00,$00,$00,$FC,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$00,$06,$0C,$18,$30,$60,$C0,$80,$00,
    $7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,$30,$70,$30,$30,$30,$30,$FC,$00,
    $78,$CC,$0C,$38,$60,$CC,$FC,$00,$78,$CC,$0C,$38,$0C,$CC,$78,$00,
    $1C,$3C,$6C,$CC,$FE,$0C,$1E,$00,$FC,$C0,$F8,$0C,$0C,$CC,$78,$00,
    $38,$60,$C0,$F8,$CC,$CC,$78,$00,$FC,$CC,$0C,$18,$30,$30,$30,$00,
    $78,$CC,$CC,$78,$CC,$CC,$78,$00,$78,$CC,$CC,$7C,$0C,$18,$70,$00,
    $00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$60,
    $18,$30,$60,$C0,$60,$30,$18,$00,$00,$00,$FC,$00,$00,$FC,$00,$00,
    $60,$30,$18,$0C,$18,$30,$60,$00,$78,$CC,$0C,$18,$30,$00,$30,$00,
    $7C,$C6,$DE,$DE,$DE,$C0,$78,$00,$38,$6C,$C6,$C6,$FE,$C6,$C6,$00,
    $FC,$C6,$C6,$FC,$C6,$C6,$FC,$00,$7C,$C6,$C6,$C0,$C0,$C6,$7C,$00,
    $F8,$CC,$C6,$C6,$C6,$CC,$F8,$00,$FE,$C0,$C0,$FC,$C0,$C0,$FE,$00,
    $FE,$C0,$C0,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C0,$CE,$C6,$C6,$7E,$00,
    $C6,$C6,$C6,$FE,$C6,$C6,$C6,$00,$78,$30,$30,$30,$30,$30,$78,$00,
    $1E,$06,$06,$06,$C6,$C6,$7C,$00,$C6,$CC,$D8,$F0,$D8,$CC,$C6,$00,
    $C0,$C0,$C0,$C0,$C0,$C0,$FE,$00,$C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
    $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $FC,$C6,$C6,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$06,
    $FC,$C6,$C6,$FC,$C6,$C6,$C6,$00,$78,$CC,$60,$30,$18,$CC,$78,$00,
    $FC,$30,$30,$30,$30,$30,$30,$00,$C6,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $C6,$C6,$C6,$C6,$C6,$6C,$38,$00,$C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
    $C6,$C6,$6C,$38,$6C,$C6,$C6,$00,$C3,$C3,$66,$3C,$18,$18,$18,$00,
    $FE,$0C,$18,$30,$60,$C0,$FE,$00,$3C,$30,$30,$30,$30,$30,$3C,$00,
    $C0,$60,$30,$18,$0C,$06,$03,$00,$3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
    $00,$38,$6C,$C6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $30,$30,$18,$00,$00,$00,$00,$00,$00,$00,$7C,$06,$7E,$C6,$7E,$00,
    $C0,$C0,$FC,$C6,$C6,$E6,$DC,$00,$00,$00,$7C,$C6,$C0,$C0,$7E,$00,
    $06,$06,$7E,$C6,$C6,$CE,$76,$00,$00,$00,$7C,$C6,$FE,$C0,$7E,$00,
    $1E,$30,$7C,$30,$30,$30,$30,$00,$00,$00,$7E,$C6,$CE,$76,$06,$7C,
    $C0,$C0,$FC,$C6,$C6,$C6,$C6,$00,$18,$00,$38,$18,$18,$18,$3C,$00,
    $18,$00,$38,$18,$18,$18,$18,$F0,$C0,$C0,$CC,$D8,$F0,$D8,$CC,$00,
    $38,$18,$18,$18,$18,$18,$3C,$00,$00,$00,$CC,$FE,$D6,$C6,$C6,$00,
    $00,$00,$FC,$C6,$C6,$C6,$C6,$00,$00,$00,$7C,$C6,$C6,$C6,$7C,$00,
    $00,$00,$FC,$C6,$C6,$E6,$DC,$C0,$00,$00,$7E,$C6,$C6,$CE,$76,$06,
    $00,$00,$6E,$70,$60,$60,$60,$00,$00,$00,$7C,$C0,$7C,$06,$FC,$00,
    $30,$30,$7C,$30,$30,$30,$1C,$00,$00,$00,$C6,$C6,$C6,$C6,$7E,$00,
    $00,$00,$C6,$C6,$C6,$6C,$38,$00,$00,$00,$C6,$C6,$D6,$FE,$6C,$00,
    $00,$00,$C6,$6C,$38,$6C,$C6,$00,$00,$00,$C6,$C6,$CE,$76,$06,$7C,
    $00,$00,$FC,$18,$30,$60,$FC,$00,$1C,$30,$30,$E0,$30,$30,$1C,$00,
    $18,$18,$18,$00,$18,$18,$18,$00,$E0,$30,$30,$1C,$30,$30,$E0,$00,
    $76,$DC,$00,$00,$00,$00,$00,$00,$00,$10,$38,$6C,$C6,$C6,$FE,$00,
    $78,$CC,$C0,$CC,$78,$18,$0C,$78,$00,$CC,$00,$CC,$CC,$CC,$7E,$00,
    $1C,$00,$78,$CC,$FC,$C0,$78,$00,$7E,$C3,$3C,$06,$3E,$66,$3F,$00,
    $CC,$00,$78,$0C,$7C,$CC,$7E,$00,$E0,$00,$78,$0C,$7C,$CC,$7E,$00,
    $30,$30,$78,$0C,$7C,$CC,$7E,$00,$00,$00,$78,$C0,$C0,$78,$0C,$38,
    $7E,$C3,$3C,$66,$7E,$60,$3C,$00,$CC,$00,$78,$CC,$FC,$C0,$78,$00,
    $E0,$00,$78,$CC,$FC,$C0,$78,$00,$CC,$00,$70,$30,$30,$30,$78,$00,
    $7C,$C6,$38,$18,$18,$18,$3C,$00,$E0,$00,$70,$30,$30,$30,$78,$00,
    $C6,$38,$6C,$C6,$FE,$C6,$C6,$00,$30,$30,$00,$78,$CC,$FC,$CC,$00,
    $1C,$00,$FC,$60,$78,$60,$FC,$00,$00,$00,$7F,$0C,$7F,$CC,$7F,$00,
    $3E,$6C,$CC,$FE,$CC,$CC,$CE,$00,$78,$CC,$00,$78,$CC,$CC,$78,$00,
    $00,$CC,$00,$78,$CC,$CC,$78,$00,$00,$E0,$00,$78,$CC,$CC,$78,$00,
    $78,$CC,$00,$CC,$CC,$CC,$7E,$00,$00,$E0,$00,$CC,$CC,$CC,$7E,$00,
    $00,$CC,$00,$CC,$CC,$7C,$0C,$F8,$C3,$18,$3C,$66,$66,$3C,$18,$00,
    $CC,$00,$CC,$CC,$CC,$CC,$78,$00,$18,$18,$7E,$C0,$C0,$7E,$18,$18,
    $38,$6C,$64,$F0,$60,$E6,$FC,$00,$CC,$CC,$78,$FC,$30,$FC,$30,$30,
    $F8,$CC,$CC,$FA,$C6,$CF,$C6,$C7,$0E,$1B,$18,$3C,$18,$18,$D8,$70,
    $1C,$00,$78,$0C,$7C,$CC,$7E,$00,$38,$00,$70,$30,$30,$30,$78,$00,
    $00,$1C,$00,$78,$CC,$CC,$78,$00,$00,$1C,$00,$CC,$CC,$CC,$7E,$00,
    $00,$F8,$00,$F8,$CC,$CC,$CC,$00,$FC,$00,$CC,$EC,$FC,$DC,$CC,$00,
    $3C,$6C,$6C,$3E,$00,$7E,$00,$00,$38,$6C,$6C,$38,$00,$7C,$00,$00,
    $30,$00,$30,$60,$C0,$CC,$78,$00,$00,$00,$00,$FC,$C0,$C0,$00,$00,
    $00,$00,$00,$FC,$0C,$0C,$00,$00,$C3,$C6,$CC,$DE,$33,$66,$CC,$0F,
    $C3,$C6,$CC,$DB,$37,$6F,$CF,$03,$18,$18,$00,$18,$18,$18,$18,$00,
    $00,$33,$66,$CC,$66,$33,$00,$00,$00,$CC,$66,$33,$66,$CC,$00,$00,
    $22,$88,$22,$88,$22,$88,$22,$88,$55,$AA,$55,$AA,$55,$AA,$55,$AA,
    $DB,$77,$DB,$EE,$DB,$77,$DB,$EE,$18,$18,$18,$18,$18,$18,$18,$18,
    $18,$18,$18,$18,$F8,$18,$18,$18,$18,$18,$F8,$18,$F8,$18,$18,$18,
    $36,$36,$36,$36,$F6,$36,$36,$36,$00,$00,$00,$00,$FE,$36,$36,$36,
    $00,$00,$F8,$18,$F8,$18,$18,$18,$36,$36,$F6,$06,$F6,$36,$36,$36,
    $36,$36,$36,$36,$36,$36,$36,$36,$00,$00,$FE,$06,$F6,$36,$36,$36,
    $36,$36,$F6,$06,$FE,$00,$00,$00,$36,$36,$36,$36,$FE,$00,$00,$00,
    $18,$18,$F8,$18,$F8,$00,$00,$00,$00,$00,$00,$00,$F8,$18,$18,$18,
    $18,$18,$18,$18,$1F,$00,$00,$00,$18,$18,$18,$18,$FF,$00,$00,$00,
    $00,$00,$00,$00,$FF,$18,$18,$18,$18,$18,$18,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$FF,$00,$00,$00,$18,$18,$18,$18,$FF,$18,$18,$18,
    $18,$18,$1F,$18,$1F,$18,$18,$18,$36,$36,$36,$36,$37,$36,$36,$36,
    $36,$36,$37,$30,$3F,$00,$00,$00,$00,$00,$3F,$30,$37,$36,$36,$36,
    $36,$36,$F7,$00,$FF,$00,$00,$00,$00,$00,$FF,$00,$F7,$36,$36,$36,
    $36,$36,$37,$30,$37,$36,$36,$36,$00,$00,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$F7,$00,$F7,$36,$36,$36,$18,$18,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$36,$36,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$18,$18,$18,
    $00,$00,$00,$00,$FF,$36,$36,$36,$36,$36,$36,$36,$3F,$00,$00,$00,
    $18,$18,$1F,$18,$1F,$00,$00,$00,$00,$00,$1F,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$3F,$36,$36,$36,$36,$36,$36,$36,$FF,$36,$36,$36,
    $18,$18,$FF,$18,$FF,$18,$18,$18,$18,$18,$18,$18,$F8,$00,$00,$00,
    $00,$00,$00,$00,$1F,$18,$18,$18,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,
    $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$FF,$FF,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$76,$DC,$C8,$DC,$76,$00,$00,$78,$CC,$F8,$CC,$F8,$C0,$C0,
    $00,$FC,$CC,$C0,$C0,$C0,$C0,$00,$00,$FE,$6C,$6C,$6C,$6C,$6C,$00,
    $FC,$CC,$60,$30,$60,$CC,$FC,$00,$00,$00,$7E,$D8,$D8,$D8,$70,$00,
    $00,$66,$66,$66,$66,$7C,$60,$C0,$00,$76,$DC,$18,$18,$18,$18,$00,
    $FC,$30,$78,$CC,$CC,$78,$30,$FC,$38,$6C,$C6,$FE,$C6,$6C,$38,$00,
    $38,$6C,$C6,$C6,$6C,$6C,$EE,$00,$1C,$30,$18,$7C,$CC,$CC,$78,$00,
    $00,$00,$7E,$DB,$DB,$7E,$00,$00,$06,$0C,$7E,$DB,$DB,$7E,$60,$C0,
    $38,$60,$C0,$F8,$C0,$60,$38,$00,$78,$CC,$CC,$CC,$CC,$CC,$CC,$00,
    $00,$FC,$00,$FC,$00,$FC,$00,$00,$30,$30,$FC,$30,$30,$00,$FC,$00,
    $60,$30,$18,$30,$60,$00,$FC,$00,$18,$30,$60,$30,$18,$00,$FC,$00,
    $0E,$1B,$1B,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$D8,$D8,$70,
    $30,$30,$00,$FC,$00,$30,$30,$00,$00,$76,$DC,$00,$76,$DC,$00,$00,
    $38,$6C,$6C,$38,$00,$00,$00,$00,$00,$00,$00,$18,$18,$00,$00,$00,
    $00,$00,$00,$00,$18,$00,$00,$00,$0F,$0C,$0C,$0C,$EC,$6C,$3C,$1C,
    $78,$6C,$6C,$6C,$6C,$00,$00,$00,$70,$18,$30,$60,$78,$00,$00,$00,
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);

Type
 TGrid=Array[0..MaxRows-1,0..MaxCols-1] of Byte;
 PGrid=^TGrid;
 TBytes=Array[0..MaxRows*MaxCols-1] of Byte;
 PBytes=^TBytes;
 TWords=Array[0..MaxRows*MaxCols-1] of Word;
 PWords=^TWords;
 TPolar=Array[0..57599] of Byte;
 PPolar=^TPolar;

 TSrcInfo=Record
  nm:String[12];
  nom:String[22];
  prod:String[30];
  res:String[8];
  pas:Integer;
  fmt:String[64];
  url:String[96];
 End;

 TKindInfo=Record
  cd:String[3];
  nom:String[18];
  col:Byte;
 End;

 TFrame=Record
  g:PGrid;
  tm:Integer;
 End;

 TCell=Record
  x,y:Real;
  mx:Byte;
  n:Integer;
 End;

 TAlert=Record
  kind:Byte;
  t0,t1:Integer;
  ti:String[34];
  tx:String[200];
  n:Integer;
  px,py:Array[0..MaxPoly-1] of Real;
 End;

 TStation=Record
  id:String[6];
  x,y:Real;
  t:Real;
  dr,v,r,p:Integer;
 End;

 TStrike=Record
  t:Integer;
  x,y:Real;
 End;

 TLieu=Record
  nm:String[16];
  x,y:Real;
 End;

 TCity=Record
  nm:String[14];
  lo,la:Integer;
 End;

 PointType=Record
  X,Y:Integer;
 End;

Const
 Src:Array[0..NbSrc-1] of TSrcInfo=(
  (nm:'MRMS'; nom:'NOAA MRMS'; prod:'MergedReflectivityQCComposite'; res:'1 km'; pas:2;
   fmt:'GRIB2 (.gz) -> gdal_translate -of AAIGrid -> .ASC';
   url:'https://mrms.ncep.noaa.gov/data/2D/MergedReflectivityQCComposite/'),
  (nm:'NEXRAD'; nom:'NEXRAD Niveau II'; prod:'Reflectivite de base (sweep)'; res:'250 m'; pas:5;
   fmt:'Archive II (.bz2) -> balayage polaire -> .SVR (RADAR/RADIAUX)';
   url:'https://noaa-nexrad-level2.s3.amazonaws.com/AAAA/MM/JJ/STATION/'),
  (nm:'NOWCOAST'; nom:'NOAA nowCOAST'; prod:'radar_meteo_imagery_nexrad'; res:'1 km'; pas:5;
   fmt:'WMS/ArcGIS (images) -> valeurs dBZ -> .ASC ou .SVR';
   url:'https://nowcoast.noaa.gov/geoserver/observations/weather_radar/wms'),
  (nm:'HRRR'; nom:'NOAA HRRR (prevision)'; prod:'REFC reflectivite composite'; res:'3 km'; pas:60;
   fmt:'GRIB2 (REFC) -> wgrib2/gdal_translate -of AAIGrid -> .ASC';
   url:'https://noaa-hrrr-bdp-pds.s3.amazonaws.com/hrrr.AAAAMMJJ/conus/'),
  (nm:'RAINVIEWER'; nom:'RainViewer'; prod:'Mosaique radar mondiale'; res:'1 km'; pas:10;
   fmt:'Tuiles PNG -> valeurs dBZ -> .ASC ou .SVR';
   url:'https://api.rainviewer.com/public/weather-maps.json'),
  (nm:'GEOMET'; nom:'ECCC GeoMet'; prod:'RADAR_1KM_RRAI (pluie mm/h)'; res:'1 km'; pas:6;
   fmt:'WMS/WCS -> GeoTIFF -> gdal_translate -of AAIGrid (option MMH)';
   url:'https://geo.weather.gc.ca/geomet?SERVICE=WMS&LAYERS=RADAR_1KM_RRAI')
 );

 Kinds:Array[0..NbKind-1] of TKindInfo=(
  (cd:'TOR'; nom:'Tornade'; col:12),
  (cd:'FFW'; nom:'Crue eclair'; col:10),
  (cd:'SVR'; nom:'Orage violent'; col:14),
  (cd:'SMW'; nom:'Marine speciale'; col:11),
  (cd:'WSW'; nom:'Tempete hivernale'; col:9),
  (cd:'HWW'; nom:'Vents forts'; col:13),
  (cd:'FLW'; nom:'Inondation'; col:2),
  (cd:'RFW'; nom:'Feu meteo'; col:6),
  (cd:'EHW'; nom:'Chaleur extreme'; col:5),
  (cd:'VEI'; nom:'Veille orage'; col:1)
 );

 { Couleurs de la legende radar : seuil en dBZ, couleur }
 LegDbz:Array[0..10] of Integer=(10,20,30,35,40,45,50,55,60,65,70);
 LegCol:Array[0..10] of Byte=(9,3,2,10,14,6,12,4,5,13,15);

 BtnTxt:Array[0..5] of String[8]=('Radar','Foudre','Alertes','Couches','Mesure','Suivi');

 Cities:Array[0..NbCity-1] of TCity=(
  (nm:'Montreal'; lo:-7357; la:4550), (nm:'Quebec'; lo:-7121; la:4681),
  (nm:'Ottawa'; lo:-7570; la:4542), (nm:'Toronto'; lo:-7938; la:4365),
  (nm:'Winnipeg'; lo:-9714; la:4990), (nm:'Halifax'; lo:-6357; la:4465),
  (nm:'Sherbrooke'; lo:-7190; la:4540), (nm:'Trois-Rivieres'; lo:-7255; la:4635),
  (nm:'Saguenay'; lo:-7107; la:4843), (nm:'Rimouski'; lo:-6852; la:4845),
  (nm:'Gaspe'; lo:-6448; la:4883), (nm:'Sept-Iles'; lo:-6638; la:5020),
  (nm:'Val-d''Or'; lo:-7776; la:4810), (nm:'Thunder Bay'; lo:-8925; la:4838),
  (nm:'Sudbury'; lo:-8099; la:4649), (nm:'London'; lo:-8125; la:4298),
  (nm:'Windsor'; lo:-8303; la:4231), (nm:'Kingston'; lo:-7650; la:4423),
  (nm:'Fredericton'; lo:-6665; la:4596), (nm:'Charlottetown'; lo:-6313; la:4623),
  (nm:'Oklahoma City'; lo:-9752; la:3547), (nm:'Tulsa'; lo:-9599; la:3615),
  (nm:'Wichita'; lo:-9734; la:3769), (nm:'Dallas'; lo:-9680; la:3278),
  (nm:'Fort Worth'; lo:-9733; la:3275), (nm:'Houston'; lo:-9537; la:2976),
  (nm:'San Antonio'; lo:-9849; la:2942), (nm:'Austin'; lo:-9774; la:3027),
  (nm:'Kansas City'; lo:-9458; la:3910), (nm:'Chicago'; lo:-8763; la:4188),
  (nm:'Saint-Louis'; lo:-9020; la:3863), (nm:'Memphis'; lo:-9005; la:3515),
  (nm:'Little Rock'; lo:-9229; la:3475), (nm:'Amarillo'; lo:-10183; la:3522),
  (nm:'Lubbock'; lo:-10186; la:3358), (nm:'Denver'; lo:-10499; la:3974),
  (nm:'Minneapolis'; lo:-9327; la:4498), (nm:'Detroit'; lo:-8305; la:4233),
  (nm:'Cleveland'; lo:-8169; la:4150), (nm:'New York'; lo:-7401; la:4071),
  (nm:'Boston'; lo:-7106; la:4236), (nm:'Philadelphie'; lo:-7517; la:3995),
  (nm:'Washington'; lo:-7704; la:3891), (nm:'Atlanta'; lo:-8439; la:3375),
  (nm:'Miami'; lo:-8019; la:2576), (nm:'Orlando'; lo:-8138; la:2854),
  (nm:'Tampa'; lo:-8246; la:2795), (nm:'Jacksonville'; lo:-8166; la:3033),
  (nm:'Nlle-Orleans'; lo:-9007; la:2995), (nm:'Nashville'; lo:-8678; la:3616),
  (nm:'Charlotte'; lo:-8084; la:3523), (nm:'Pittsburgh'; lo:-7999; la:4044),
  (nm:'Buffalo'; lo:-7888; la:4289), (nm:'Burlington'; lo:-7321; la:4448),
  (nm:'Portland'; lo:-7026; la:4366), (nm:'Tallahassee'; lo:-8428; la:3044),
  (nm:'Mobile'; lo:-8804; la:3069), (nm:'Shreveport'; lo:-9375; la:3252),
  (nm:'Baton Rouge'; lo:-9115; la:3045), (nm:'Corpus Christi'; lo:-9739; la:2780),
  (nm:'Brownsville'; lo:-9750; la:2590), (nm:'Albuquerque'; lo:-10665; la:3508),
  (nm:'Wichita Falls'; lo:-9849; la:3391), (nm:'Springfield'; lo:-9330; la:3720),
  (nm:'Des Moines'; lo:-9361; la:4160), (nm:'Omaha'; lo:-9594; la:4126),
  (nm:'Indianapolis'; lo:-8616; la:3977), (nm:'Columbus'; lo:-8300; la:3996),
  (nm:'Louisville'; lo:-8575; la:3825), (nm:'Raleigh'; lo:-7864; la:3578),
  (nm:'Norfolk'; lo:-7628; la:3685), (nm:'Savannah'; lo:-8110; la:3208),
  (nm:'La Havane'; lo:-8237; la:2313), (nm:'Monterrey'; lo:-10032; la:2567),
  (nm:'Cancun'; lo:-8685; la:2116), (nm:'Key West'; lo:-8180; la:2455),
  (nm:'Jackson'; lo:-9018; la:3230), (nm:'Birmingham'; lo:-8680; la:3350),
  (nm:'Duluth'; lo:-9210; la:4678), (nm:'Green Bay'; lo:-8802; la:4451),
  (nm:'Milwaukee'; lo:-8791; la:4304), (nm:'Grand Rapids'; lo:-8567; la:4296),
  (nm:'Rochester'; lo:-7762; la:4316), (nm:'Albany'; lo:-7376; la:4265),
  (nm:'Hartford'; lo:-7267; la:4176), (nm:'Syracuse'; lo:-7615; la:4305),
  (nm:'Fargo'; lo:-9679; la:4688), (nm:'Pensacola'; lo:-8722; la:3042),
  (nm:'Daytona'; lo:-8102; la:2921), (nm:'Fort Myers'; lo:-8187; la:2664),
  (nm:'Gainesville'; lo:-8233; la:2965), (nm:'Charleston'; lo:-7994; la:3278),
  (nm:'Lafayette'; lo:-9202; la:3022), (nm:'Laredo'; lo:-9951; la:2750)
 );

 { Contours simplifies (degres lon,lat). '/' au debut = nouvelle polyligne }
 CoastS:Array[0..56] of String[110]=(
  '/-123.3,49.0 -95.2,49.0 -95.2,49.4 -94.8,49.3 -94.6,48.7 -93.0,48.6 -91.5,48.1 -90.0,48.1 -89.6,48.0',
  '/-89.6,48.0 -88.4,48.3 -86.6,48.5 -84.9,47.0 -84.4,46.5 -83.6,46.1 -83.0,45.3 -82.5,45.3 -82.1,43.6',
  ' -82.5,43.0 -82.6,42.6 -83.1,42.3 -83.1,42.0 -82.5,41.7 -81.0,42.2 -79.0,42.8 -79.0,43.3 -77.6,43.6',
  ' -76.5,43.6 -76.3,44.1 -75.3,44.8 -74.7,45.0 -71.5,45.0 -70.8,45.4 -70.3,46.4 -70.0,46.7 -69.2,47.45',
  ' -68.3,47.35 -67.8,47.07 -67.8,45.7 -67.4,45.2 -67.0,44.9',
  '/-117.1,32.5 -114.7,32.7 -111.1,31.3 -108.2,31.3 -108.2,31.8 -106.5,31.8 -104.9,30.6 -104.5,29.6',
  ' -103.2,28.98 -102.4,29.8 -101.4,29.8 -100.6,28.9 -99.5,27.5 -99.1,26.4 -97.15,25.95',
  '/-124.7,48.4 -124.1,46.9 -124.0,46.2 -124.1,44.0 -124.5,42.8 -124.2,41.8 -124.4,40.4 -123.8,39.4',
  ' -122.5,37.8 -121.9,36.6 -120.6,34.6 -119.2,34.1 -118.5,34.0 -117.2,32.7 -117.1,32.5',
  '/-117.1,32.5 -116.0,30.7 -114.8,28.0 -112.3,24.8 -110.0,22.9 -109.5,23.5 -110.3,24.2 -111.3,25.9',
  ' -112.8,28.0 -114.6,31.0 -114.8,31.8 -113.0,31.0 -112.2,29.0 -110.6,27.8 -109.4,26.3 -108.6,25.2',
  ' -107.2,23.6 -105.6,21.9 -105.3,20.5',
  '/-97.15,25.95 -97.4,27.5 -96.4,28.3 -95.0,29.2 -93.8,29.7 -92.0,29.5 -90.5,29.1 -89.4,29.0',
  ' -89.0,29.2 -89.4,30.0 -88.4,30.3 -87.5,30.3 -86.0,30.0 -85.3,29.7 -84.0,30.1 -83.0,29.0',
  ' -82.7,27.8 -82.0,26.6 -81.7,25.9 -81.1,25.2 -80.4,25.2 -80.1,26.0 -80.0,26.8 -80.6,28.4',
  ' -81.3,29.9 -81.5,30.7 -81.1,32.0 -79.9,32.7 -78.9,33.7 -77.9,34.0 -76.5,34.7 -75.5,35.2',
  ' -75.9,36.9 -76.0,37.1 -75.9,37.5 -75.2,38.0 -75.1,38.8 -74.9,38.9 -74.1,39.7 -74.0,40.4',
  ' -73.9,40.6 -72.0,41.0 -71.5,41.4 -70.6,41.6 -70.0,41.7 -70.0,42.0 -70.6,42.0 -71.0,42.3',
  ' -70.7,42.7 -70.6,43.1 -70.2,43.6 -69.0,44.0 -68.0,44.3 -67.0,44.8',
  '/-67.0,44.8 -66.2,44.4 -65.8,43.6 -64.5,43.6 -63.5,44.5 -61.9,45.0 -60.2,45.9 -60.0,46.1',
  ' -60.5,47.0 -61.2,46.4 -61.5,45.7 -62.7,45.7 -64.0,45.9 -64.7,45.8 -64.3,45.3 -65.3,45.2',
  ' -66.1,44.7 -66.2,44.4',
  '/-67.0,44.9 -66.1,45.2 -65.0,45.8 -64.7,46.0 -64.7,46.9 -64.8,47.5 -65.0,47.9 -64.6,47.8',
  '/-73.5,45.5 -72.0,46.2 -71.2,46.8 -70.3,47.3 -69.4,48.0 -68.5,48.7 -67.0,49.2 -65.5,49.3',
  ' -64.2,49.1 -64.2,48.5 -64.8,48.0 -66.0,48.0 -66.7,47.9',
  '/-69.5,48.6 -68.0,49.4 -66.5,50.1 -64.5,50.3 -62.0,50.2 -60.0,50.2 -58.0,51.2 -56.2,51.6',
  '/-59.3,47.6 -57.0,47.6 -55.5,47.1 -53.1,46.7 -52.7,47.5 -53.6,49.2 -55.4,49.6 -56.1,51.4',
  ' -55.6,51.9 -57.3,51.4 -58.3,50.2 -59.2,48.6 -59.3,47.6',
  '/-92.1,46.7 -90.8,46.9 -89.5,46.9 -88.0,47.4 -87.5,46.5 -85.0,46.7 -84.6,46.5 -84.8,47.2',
  ' -85.9,47.9 -86.8,48.7 -88.2,48.9 -89.3,48.0 -90.5,47.6 -91.8,46.9 -92.1,46.7',
  '/-87.8,42.0 -87.5,41.7 -86.8,41.8 -86.3,42.4 -86.5,43.5 -86.2,44.7 -85.5,45.2 -85.0,45.7',
  ' -85.6,45.9 -86.5,45.8 -87.6,45.1 -88.0,44.5 -87.6,44.0 -87.8,43.0 -87.8,42.0',
  '/-84.7,45.8 -83.4,45.3 -83.4,44.3 -83.9,43.9 -83.0,44.0 -82.5,43.0 -81.7,43.2 -81.7,44.0',
  ' -81.3,44.6 -81.4,45.2 -80.0,44.7 -80.1,45.5 -81.5,45.9 -83.0,46.2 -84.0,46.1 -84.7,45.8',
  '/-83.4,41.7 -82.7,41.5 -81.7,41.5 -80.5,42.0 -79.0,42.8 -79.3,42.9 -80.5,42.6 -81.5,42.6',
  ' -82.5,42.0 -83.1,42.2 -83.4,41.7',
  '/-79.8,43.3 -79.3,43.6 -78.0,43.9 -76.5,44.0 -76.2,43.5 -76.7,43.3 -77.6,43.3 -79.0,43.3',
  ' -79.8,43.3',
  '/-97.15,25.95 -97.8,22.5 -96.0,19.4 -94.5,18.2 -92.5,18.6 -91.0,19.0 -90.5,20.7 -88.5,21.5',
  ' -87.0,21.5 -87.5,19.5 -88.0,17.5 -88.5,16.0',
  '/-85.0,21.9 -83.5,22.0 -81.5,22.1 -80.0,21.7 -78.5,21.3 -77.7,20.0 -76.0,19.9 -74.2,20.2',
  ' -75.5,21.0 -77.5,21.8 -79.0,22.5 -80.0,23.0 -81.5,23.1 -83.0,22.9 -84.5,22.0 -85.0,21.9',
  '/-103.0,37.0 -94.6,37.0 -94.4,35.4 -94.5,33.6 -96.0,33.8 -97.0,33.9 -99.0,34.2 -100.0,34.6',
  ' -100.0,36.5 -103.0,36.5 -103.0,37.0',
  '/-102.0,40.0 -95.3,40.0 -94.6,39.1 -94.6,37.0',
  '/-102.0,37.0 -102.0,40.0',
  '/-109.0,41.0 -102.0,41.0 -102.0,37.0 -109.0,37.0 -109.0,41.0',
  '/-103.0,36.5 -103.0,32.0 -106.5,31.8',
  '/-94.5,33.6 -94.0,33.55 -94.0,31.0 -93.5,31.0 -93.7,30.0 -93.8,29.7',
  '/-94.6,36.5 -90.1,36.5 -89.7,36.0 -90.4,35.0 -91.1,33.0 -94.0,33.0',
  '/-94.0,33.0 -91.2,33.0 -91.0,31.0 -89.7,31.0 -89.5,30.2',
  '/-85.4,31.0 -81.0,31.0 -81.5,30.7',
  '/-87.5,35.0 -85.6,35.0 -84.3,35.0 -83.1,35.0 -81.7,36.6 -75.9,36.55',
  '/-79.5,46.4 -77.0,45.9 -75.6,45.3 -74.5,45.0',
  '/-73.3,45.0 -73.4,43.6 -73.3,42.7 -73.5,42.05 -72.0,42.7 -70.8,42.9',
  '/-71.5,45.0 -71.5,43.0 -70.8,42.9',
  '/-104.0,45.0 -111.0,45.0 -111.0,41.0'
 );

Var
 { Donnees meteorologiques }
 Frames:Array[0..MaxFrames-1] of TFrame;
 NF,Cur:Integer;
 GCols,GRows:Integer;
 BLon0,BLat0,BLon1,BLat1:Real;
 SrcIdx:Integer;
 Title:String[60];
 ProdName:String[40];
 StepMin:Integer;
 Al:Array[0..MaxAlerts-1] of TAlert;
 NA,SelAl:Integer;
 Sta:Array[0..MaxStations-1] of TStation;
 NS:Integer;
 Stk:Array[0..MaxStrikes-1] of TStrike;
 NK:Integer;
 Lx:Array[0..MaxLieux-1] of TLieu;
 NL,SelL:Integer;
 Cl:Array[0..MaxFrames-1,0..MaxCells-1] of TCell;
 CN:Array[0..MaxFrames-1] of Integer;
 CoastX,CoastY:Array[0..MaxCoast] of Integer;
 NCoast:Integer;
 Vis:PBytes;
 Que:PWords;
 MaxDbz:Integer;
 { Vue cartographique }
 VLon,VLat,VScale,CosV:Real;
 { Couches et outils }
 LRadar,LFoudre,LAlert,LStation,LVille,LGrille,LCoast,LCell:Boolean;
 MinLv:Integer;
 Tool:Integer;
 Playing,Looping:Boolean;
 AnimMs:Integer;
 MeasN:Integer;
 MeasX,MeasY:Array[0..1] of Real;
 TrOn:Boolean;
 TrX,TrY:Array[0..MaxFrames-1] of Real;
 TrOk:Array[0..MaxFrames-1] of Boolean;
 TrSpd,TrDir,TrMx:Real;
 { Interface }
 MenuOpen:Integer;            { toujours -1 : menus de PM }
 BtnX,BtnW:Array[0..5] of Integer;
 StatMsg:String[80];
 RAlY:Array[0..MaxAlerts-1] of Integer;
 RAlI:Array[0..MaxAlerts-1] of Integer;
 RAlN,RBackY:Integer;
 HovTxt:String[40];
 DragOn,DragMoved,TlDrag:Boolean;
 DragSX,DragSY:LongInt;
 DragLon,DragLat:Real;
 LastMX,LastMY:LongInt;
 SmpName:Array[0..29] of String[40];
 DL:Array[0..39] of String[78];
 DN:Integer;
 LastErr:String[80];
 StartMin:Integer;
 AscMmh:Boolean;
 CurFile:String[80];
 BoxSet:Boolean;
 BtnDown:Integer;             { bouton de la ligne du temps enfonce }
 PopX,PopY:LongInt;           { point du menu contextuel de la carte }

 { Presentation Manager }
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, PopMenu, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending, TimerOn : LongInt;
 TestMode : Boolean;
 StartMsg : String;
 AnimAcc, LastTick : LongInt;
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..4095] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 CurTitle : String;

 { image de la zone client (lignes de bas en haut) et couche Graph }
 Fb  : Array[0..ScrW * ScrH - 1] Of Byte;
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
 GColor, GFillColor, GFillStyle, GLinePat, GThick, GTextSz : LongInt;
 GVX, GVY : LongInt;                        { origine de SetViewPort }
 ClipX1, ClipY1, ClipX2, ClipY2 : LongInt;  { decoupe }
 GCurX, GCurY : LongInt;                    { position de MoveTo/LineTo }
 DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;

{ ---------------------------------------------------------------------------
  Utilitaires generaux
  --------------------------------------------------------------------------- }

Function IMin(a,b:Integer):Integer;Begin
 If a<b Then IMin:=a Else IMin:=b;
End;

Function IMax(a,b:Integer):Integer;Begin
 If a>b Then IMax:=a Else IMax:=b;
End;

Function Clamp(v:LongInt):Integer;Begin
 If v<-30000 Then v:=-30000;
 If v>30000 Then v:=30000;
 Clamp:=v;
End;

Function UpStr(s:String):String;
Var
 i:Integer;
Begin
 For i:=1 to Length(s)do s[i]:=UpCase(s[i]);
 UpStr:=s;
End;

Function IntStr(n:LongInt):String;
Var
 s:String;
Begin
 Str(n,s);
 IntStr:=s;
End;

Function RStr(r:Real;d:Integer):String;
Var
 s:String;
Begin
 If r>1E9 Then r:=1E9;
 If r<-1E9 Then r:=-1E9;
 Str(r:0:d,s);
 RStr:=s;
End;

Function Pad2(n:Integer):String;Begin
 If n<10 Then Pad2:='0'+IntStr(n) Else Pad2:=IntStr(n);
End;

Function TimeStr(m:Integer):String;Begin
 m:=m Mod 1440;
 If m<0 Then Inc(m,1440);
 TimeStr:=Pad2(m div 60)+':'+Pad2(m Mod 60);
End;

Function Tok(Var s:String):String;
Var
 i:Integer;
Begin
 While(Length(s)>0)and(s[1]=' ')do Delete(s,1,1);
 i:=Pos(' ',s);
 If i=0Then Begin
  Tok:=s;
  s:='';
 End
  Else
 Begin
  Tok:=Copy(s,1,i-1);
  Delete(s,1,i);
 End;
End;

Function LastTok(Var s:String):String;
Var
 i:Integer;
Begin
 While(Length(s)>0)and(s[Length(s)]=' ')do Dec(s[0]);
 i:=Length(s);
 While(i>0)and(s[i]<>' ')do Dec(i);
 LastTok:=Copy(s,i+1,255);
 s:=Copy(s,1,i);
 While(Length(s)>0)and(s[Length(s)]=' ')do Dec(s[0]);
End;

Function CleanLine(s:String):String;
Var
 i:Integer;
Begin
 For i:=1 to Length(s)do If s[i]<' 'Then s[i]:=' ';
 While(Length(s)>0)and(s[1]=' ')do Delete(s,1,1);
 While(Length(s)>0)and(s[Length(s)]=' ')do Dec(s[0]);
 CleanLine:=s;
End;

Function ValR(s:String;Var r:Real):Boolean;
Var
 e:Integer;
Begin
 Val(s,r,e);
 ValR:=(e=0)and(s<>'');
End;

Function ValI(s:String;Var n:Integer):Boolean;
Var
 e:Integer;
Begin
 Val(s,n,e);
 ValI:=(e=0)and(s<>'');
End;

Function ParseTime(s:String):Integer;
Var
 p,h,m:Integer;
Begin
 ParseTime:=-1;
 p:=Pos(':',s);
 If p=0Then Exit;
 If Not ValI(Copy(s,1,p-1),h)Then Exit;
 If Not ValI(Copy(s,p+1,2),m)Then Exit;
 ParseTime:=h*60+m;
End;

Function Atan2(y,x:Real):Real;
Var
 a:Real;
Begin
 If x=0Then Begin
  If y>0Then a:=Pi/2 Else If y<0Then a:=-Pi/2 Else a:=0;
 End
  Else
 Begin
  a:=ArcTan(y/x);
  If x<0Then Begin
   If y>=0Then a:=a+Pi Else a:=a-Pi;
  End;
 End;
 Atan2:=a;
End;

Function DistKm(lo1,la1,lo2,la2:Real):Real;
Var
 a,dla,dlo:Real;
Begin
 dla:=(la2-la1)*Pi/180;
 dlo:=(lo2-lo1)*Pi/180;
 a:=Sqr(Sin(dla/2))+Cos(la1*Pi/180)*Cos(la2*Pi/180)*Sqr(Sin(dlo/2));
 If a>1Then a:=1;
 DistKm:=6371*2*Atan2(Sqrt(a),Sqrt(1-a));
End;

Function BearingDeg(lo1,la1,lo2,la2:Real):Real;
Var
 y,x,b,dlo,p1,p2:Real;
Begin
 p1:=la1*Pi/180;
 p2:=la2*Pi/180;
 dlo:=(lo2-lo1)*Pi/180;
 y:=Sin(dlo)*Cos(p2);
 x:=Cos(p1)*Sin(p2)-Sin(p1)*Cos(p2)*Cos(dlo);
 b:=Atan2(y,x)*180/Pi;
 If b<0Then b:=b+360;
 BearingDeg:=b;
End;

Function Compass(b:Real):String;
Const
 Pts:Array[0..7] of String[2]=('N','NE','E','SE','S','SO','O','NO');
Var
 i:Integer;
Begin
 i:=Trunc((b+22.5)/45)Mod 8;
 If i<0Then i:=0;
 Compass:=Pts[i];
End;

Function IntensText(d:Integer):String;Begin
 If d<10Then IntensText:='Aucune' Else
 If d<20Then IntensText:='Tres faible' Else
 If d<30Then IntensText:='Faible' Else
 If d<40Then IntensText:='Moderee' Else
 If d<50Then IntensText:='Forte' Else
 If d<60Then IntensText:='Tres forte' Else
  IntensText:='Extreme (grele)';
End;

Function KTicks0:LongInt;External 'DOSCALLS' Name 'GetTickCount';

Function Ticks:LongInt;Begin
 Ticks:=KTicks0 Div 10;
End;

Function LvlColor(lv:Integer):Byte;
Var
 d,i,c:Integer;
Begin
 d:=lv*2;
 c:=0;
 For i:=0 to 10do If d>=LegDbz[i]Then c:=LegCol[i];
 LvlColor:=c;
End;

Function LvChar(l:Integer):Char;Begin
 If l<0Then l:=0;
 If l>35Then l:=35;
 If l<10Then LvChar:=Chr(48+l) Else LvChar:=Chr(55+l);
End;

Function CharLv(c:Char):Integer;Begin
 If(c>='0')and(c<='9')Then CharLv:=Ord(c)-48 Else
 If(c>='A')and(c<='Z')Then CharLv:=Ord(c)-55 Else
 If(c>='a')and(c<='z')Then CharLv:=Ord(c)-87 Else
  CharLv:=0;
End;

Function FindSrc(s:String):Integer;
Var
 i:Integer;
Begin
 FindSrc:=-1;
 s:=UpStr(s);
 For i:=0 to NbSrc-1do If(s<>'')and(Pos(s,Src[i].nm)=1)Then Begin
  FindSrc:=i;
  Exit;
 End;
End;

Function KindOf(s:String):Integer;
Var
 i:Integer;
Begin
 KindOf:=2;
 s:=UpStr(s);
 For i:=0 to NbKind-1do If Kinds[i].cd=s Then KindOf:=i;
End;

Function FrameLbl(i:Integer):String;
Var
 h:Integer;
Begin
 If NF<=0Then Begin
  FrameLbl:='--:--';
  Exit;
 End;
 If SrcIdx=3Then Begin
  h:=(Frames[i].tm-Frames[0].tm)div 60;
  FrameLbl:='Prev. +'+IntStr(h)+'h ('+TimeStr(Frames[i].tm)+')';
 End
  Else
 FrameLbl:=TimeStr(Frames[i].tm);
End;

{ ---------------------------------------------------------------------------
  Presentation Manager : fonctions importees
  --------------------------------------------------------------------------- }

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
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPRESPARAM';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ---------------------------------------------------------------------------
  Utilitaires du portage
  --------------------------------------------------------------------------- }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
 WrB(A, V And 255);
 WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
 WrW(A, V And $FFFF);
 WrW(A + 2, (V Shr 16) And $FFFF);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
 For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
 WrB(A + Length(S), 0);
End;

Function OsZ(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ), S);
 OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ2), S);
 OsZ2 := LongInt(@NameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
 Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
 Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 S16 := V;
End;

{ journal du mode /TEST : port serie COM1 }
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

{ la souris est celle de PM : plus rien a cacher pendant le dessin }
Procedure MHide;
Begin
End;

Procedure MShow;
Begin
End;

{ ---------------------------------------------------------------------------
  Couche Graph emulee : image de 640 x 432 en memoire (16 couleurs du
  VGA), recopiee dans la fenetre par GpiDrawBits
  --------------------------------------------------------------------------- }

Procedure DirtyReset;
Begin
 DirtyX1 := ScrW; DirtyY1 := ScrH; DirtyX2 := -1; DirtyY2 := -1;
End;

{ zone (coordonnees de l'image) modifiee par un dessin }
Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < ClipX1 Then X1 := ClipX1;
 If Y1 < ClipY1 Then Y1 := ClipY1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If Y2 > ClipY2 Then Y2 := ClipY2;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If X1 < DirtyX1 Then DirtyX1 := X1;
 If Y1 < DirtyY1 Then DirtyY1 := Y1;
 If X2 > DirtyX2 Then DirtyX2 := X2;
 If Y2 > DirtyY2 Then DirtyY2 := Y2;
End;

Procedure Plot(X, Y, C : LongInt);
Begin
 If (X < ClipX1) Or (Y < ClipY1) Or (X > ClipX2) Or (Y > ClipY2) Then Exit;
 Fb[(ScrH - 1 - Y) * ScrW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Begin
 If (Y < ClipY1) Or (Y > ClipY2) Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If X2 < X1 Then Exit;
 FillChar(Fb[(ScrH - 1 - Y) * ScrW + X1], X2 - X1 + 1, C);
End;

Procedure SetColor(C : LongInt);
Begin
 GColor := C And 255;
End;

Procedure SetFillStyle(Pat : Word; C : LongInt);
Begin
 GFillStyle := Pat;
 GFillColor := C And 255;
End;

Procedure SetLineStyle(Style : Integer; Pattern : Word; Thick : Integer);
Begin
 If Style = DashedLn Then GLinePat := $F8F8
 Else If Style = DottedLn Then GLinePat := $CCCC
 Else GLinePat := $FFFF;
 If Thick >= 3 Then GThick := 3 Else GThick := 1;
End;

Procedure SetTextStyle(Font, Dir, Size : Integer);
Begin
 If Size < 1 Then Size := 1;
 If Size > 10 Then Size := 10;
 GTextSz := Size;
End;

{ fenetre de dessin : origine (X1, Y1), decoupe a la fenetre et a
  l'image }
Procedure SetViewPort(X1, Y1, X2, Y2 : Integer; Clip : Boolean);
Begin
 GVX := X1; GVY := Y1;
 ClipX1 := X1; ClipY1 := Y1; ClipX2 := X2; ClipY2 := Y2;
 If ClipX1 < 0 Then ClipX1 := 0;
 If ClipY1 < 0 Then ClipY1 := 0;
 If ClipX2 > ScrW - 1 Then ClipX2 := ScrW - 1;
 If ClipY2 > ScrH - 1 Then ClipY2 := ScrH - 1;
End;

{ decoupe seule (l'origine reste en 0, 0) : les panneaux lateraux ne
  debordent pas sur la ligne du temps }
Procedure SetClip(X1, Y1, X2, Y2 : Integer);
Begin
 SetViewPort(X1, Y1, X2, Y2, True);
 GVX := 0; GVY := 0;
End;

Procedure LineThin(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 If ((X1 < ClipX1) And (X2 < ClipX1)) Or ((X1 > ClipX2) And (X2 > ClipX2)) Or
    ((Y1 < ClipY1) And (Y2 < ClipY1)) Or ((Y1 > ClipY2) And (Y2 > ClipY2)) Then Exit;
 If (Y1 = Y2) And (GLinePat = $FFFF) Then
 Begin
  If X1 < X2 Then HSpan(X1, X2, Y1, GColor) Else HSpan(X2, X1, Y1, GColor);
  Exit;
 End;
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If (Dx > 40000) Or (Dy < -40000) Then Exit;
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  If (GLinePat And ($8000 Shr (N And 15))) <> 0 Then Plot(X1, Y1, GColor);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then
  Begin
   E := E + Dy; X1 := X1 + Sx;
  End;
  If E2 <= Dx Then
  Begin
   E := E + Dx; Y1 := Y1 + Sy;
  End;
 End;
End;

Function Min2(A, B : LongInt) : LongInt;
Begin
 If A < B Then Min2 := A Else Min2 := B;
End;

Function Max2(A, B : LongInt) : LongInt;
Begin
 If A > B Then Max2 := A Else Max2 := B;
End;

Procedure Line(X1, Y1, X2, Y2 : LongInt);
Var A1, B1, A2, B2 : LongInt;
Begin
 A1 := X1 + GVX; B1 := Y1 + GVY; A2 := X2 + GVX; B2 := Y2 + GVY;
 GTouch(Min2(A1, A2) - 1, Min2(B1, B2) - 1, Max2(A1, A2) + 1, Max2(B1, B2) + 1);
 If GThick = 3 Then
 Begin
  If Abs(A2 - A1) >= Abs(B2 - B1) Then
  Begin
   LineThin(A1, B1 - 1, A2, B2 - 1); LineThin(A1, B1, A2, B2); LineThin(A1, B1 + 1, A2, B2 + 1);
  End
  Else
  Begin
   LineThin(A1 - 1, B1, A2 - 1, B2); LineThin(A1, B1, A2, B2); LineThin(A1 + 1, B1, A2 + 1, B2);
  End;
 End
 Else LineThin(A1, B1, A2, B2);
End;

Procedure MoveTo(X, Y : LongInt);
Begin
 GCurX := X; GCurY := Y;
End;

Procedure LineTo(X, Y : LongInt);
Begin
 Line(GCurX, GCurY, X, Y);
 GCurX := X; GCurY := Y;
End;

Procedure Rectangle(X1, Y1, X2, Y2 : LongInt);
Begin
 Line(X1, Y1, X2, Y1); Line(X2, Y1, X2, Y2);
 Line(X2, Y2, X1, Y2); Line(X1, Y2, X1, Y1);
End;

Procedure Bar(X1, Y1, X2, Y2 : LongInt);
Var A1, B1, A2, B2, Y, T : LongInt;
Begin
 A1 := X1 + GVX; B1 := Y1 + GVY; A2 := X2 + GVX; B2 := Y2 + GVY;
 If A1 > A2 Then Begin T := A1; A1 := A2; A2 := T; End;
 If B1 > B2 Then Begin T := B1; B1 := B2; B2 := T; End;
 If B1 < ClipY1 Then B1 := ClipY1;
 If B2 > ClipY2 Then B2 := ClipY2;
 GTouch(A1, B1, A2, B2);
 If GFillStyle = EmptyFill Then Exit;
 For Y := B1 To B2 Do HSpan(A1, A2, Y, GFillColor);
End;

Procedure PutPixel(X, Y, C : LongInt);
Begin
 GTouch(X + GVX, Y + GVY, X + GVX, Y + GVY);
 Plot(X + GVX, Y + GVY, C And 255);
End;

{ ligne brisee (DrawPoly du BGI) }
Procedure DrawPoly(N : Integer; Var Pts);
Type TPts = Array[0..511] Of PointType;
Var P : ^TPts; I : LongInt;
Begin
 P := @Pts;
 If (N < 2) Or (N > 512) Then Exit;
 For I := 0 To N - 2 Do Line(P^[I].X, P^[I].Y, P^[I + 1].X, P^[I + 1].Y);
End;

{ ellipse (contour) }
Procedure EllipseLine(X, Y, XR, YR : LongInt);
Var K, Steps, Px, Py, Qx, Qy : LongInt; T : Double;
Begin
 If (XR <= 0) And (YR <= 0) Then
 Begin
  Plot(X, Y, GColor);
  Exit;
 End;
 Steps := (XR + YR) * 2 + 8;
 If Steps > 720 Then Steps := 720;
 Px := X + XR; Py := Y;
 For K := 1 To Steps Do
 Begin
  T := 2.0 * Pi * K / Steps;
  Qx := X + Round(XR * Cos(T)); Qy := Y - Round(YR * Sin(T));
  If (Qx <> Px) Or (Qy <> Py) Then
  Begin
   LineThin(Px, Py, Qx, Qy);
   Px := Qx; Py := Qy;
  End;
 End;
End;

Procedure Circle(X, Y, Radius : LongInt);
Var A, B : LongInt;
Begin
 If (Radius < 0) Or (Radius > 4000) Then Exit;
 A := X + GVX; B := Y + GVY;
 If (A + Radius < ClipX1) Or (A - Radius > ClipX2) Or (B + Radius < ClipY1) Or (B - Radius > ClipY2) Then Exit;
 GTouch(A - Radius - 1, B - Radius - 1, A + Radius + 1, B + Radius + 1);
 EllipseLine(A, B, Radius, Radius);
End;

Procedure FillEllipse(X, Y, XR, YR : LongInt);
Var A, B, Dy, W, Y1, Y2 : LongInt; T : Double;
Begin
 A := X + GVX; B := Y + GVY;
 If (XR < 0) Or (YR < 0) Or (XR > 4000) Or (YR > 4000) Then Exit;
 If (A + XR < ClipX1) Or (A - XR > ClipX2) Or (B + YR < ClipY1) Or (B - YR > ClipY2) Then Exit;
 GTouch(A - XR - 1, B - YR - 1, A + XR + 1, B + YR + 1);
 Y1 := -YR; Y2 := YR;
 If B + Y1 < ClipY1 Then Y1 := ClipY1 - B;
 If B + Y2 > ClipY2 Then Y2 := ClipY2 - B;
 For Dy := Y1 To Y2 Do
 Begin
  If YR = 0 Then W := XR
  Else
  Begin
   T := 1 - (Dy * Dy) / (YR * 1.0 * YR);
   If T < 0 Then T := 0;
   W := Round(XR * Sqrt(T));
  End;
  HSpan(A - W, A + W, B + Dy, GFillColor);
 End;
 EllipseLine(A, B, XR, YR);
End;

{ texte : police 8 x 8 du BGI agrandie GTextSz fois, fond transparent }
Procedure OutTextXY(X, Y : LongInt; S : String);
Var I, R, K, B, C, Sz, W, Cx, A, Bb : LongInt;
Begin
 If S = '' Then Exit;
 Sz := GTextSz;
 A := X + GVX; Bb := Y + GVY;
 W := Length(S) * 8 * Sz;
 GTouch(A, Bb, A + W - 1, Bb + 8 * Sz - 1);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  Cx := A + (I - 1) * 8 * Sz;
  If (Cx + 8 * Sz >= ClipX1) And (Cx <= ClipX2) Then
   For R := 0 To 7 Do
   Begin
    B := Font8[C * 8 + R];
    If B <> 0 Then
     For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then
      Begin
       If Sz = 1 Then Plot(Cx + K, Bb + R, GColor)
       Else For W := 0 To Sz - 1 Do
        HSpan(Cx + K * Sz, Cx + (K + 1) * Sz - 1, Bb + R * Sz + W, GColor);
      End;
   End;
 End;
End;

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, ScrW);
 WrL(LongInt(@Bmi) + 8, ScrH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
End;

Procedure InitializeGraphics;
Begin
 FillChar(Fb, SizeOf(Fb), 0);
 GColor := White; GFillColor := White; GFillStyle := SolidFill;
 GLinePat := $FFFF; GThick := 1; GTextSz := 1;
 GCurX := 0; GCurY := 0;
 SetViewPort(0, 0, ScrW - 1, ScrH - 1, True);
 DirtyReset;
End;
{ ---------------------------------------------------------------------------
  Gestion des donnees : memoire, chargement, analyse
  --------------------------------------------------------------------------- }

Procedure FreeFrames;
Var
 i:Integer;
Begin
 For i:=0 to NF-1do If Frames[i].g<>NIL Then Begin
  FreeMem(Frames[i].g,SizeOf(TGrid));
  Frames[i].g:=NIL;
 End;
 NF:=0;
End;

Procedure ResetData;Begin
 FreeFrames;
 NA:=0;NS:=0;NK:=0;NL:=0;
 SelAl:=-1;SelL:=0;Cur:=0;
 GCols:=0;GRows:=0;
 BLon0:=-102;BLat0:=33;BLon1:=-92;BLat1:=39;
 Title:='';
 ProdName:='';
 StepMin:=0;
 TrOn:=False;
 MeasN:=0;
 MaxDbz:=0;
 BoxSet:=False;
 FillChar(CN,SizeOf(CN),0);
End;

Function NewFrame:Boolean;Begin
 NewFrame:=False;
 If NF>=MaxFrames Then Begin
  LastErr:='Trop d''images (maximum '+IntStr(MaxFrames)+')';
  Exit;
 End;
 GetMem(Frames[NF].g,SizeOf(TGrid));
 FillChar(Frames[NF].g^,SizeOf(TGrid),0);
 Frames[NF].tm:=0;
 Inc(NF);
 NewFrame:=True;
End;

Procedure SkipRows(Var f:Text;n:Integer);
Var
 i:Integer;
 s:String;
Begin
 For i:=1 to n do If Not Eof(f)Then ReadLn(f,s);
End;

{ Convertit un balayage polaire (n radiaux x ng portes) en grille }
Procedure PolarToGrid(pb:PPolar;n,ng:Integer;rlon,rlat,rng:Real;g:PGrid);
Var
 r,c,ri,gi:Integer;
 dlon,dlat,lo,la,dx,dy,d,az,kx:Real;
Begin
 dlon:=(BLon1-BLon0)/GCols;
 dlat:=(BLat1-BLat0)/GRows;
 kx:=111.19*Cos(rlat*Pi/180);
 For r:=0 to GRows-1do For c:=0 to GCols-1do Begin
  lo:=BLon0+(c+0.5)*dlon;
  la:=BLat1-(r+0.5)*dlat;
  dx:=(lo-rlon)*kx;
  dy:=(la-rlat)*111.19;
  d:=Sqrt(dx*dx+dy*dy);
  If d<rng Then Begin
   az:=Atan2(dx,dy)*180/Pi;
   If az<0Then az:=az+360;
   ri:=Round(az*n/360)Mod n;
   gi:=Trunc(d/rng*ng);
   If gi>=ng Then gi:=ng-1;
   g^[r,c]:=pb^[LongInt(ri)*ng+gi];
  End;
 End;
End;

Function ParseSVR(fn:String):Boolean;
Var
 f:Text;
 ln,cmd,w,w2:String;
 i,j,k,nrad,ngate,t:Integer;
 a,b:Real;
 polar:Boolean;
 rlon,rlat,rng:Real;
 pb:PPolar;
 Buf:Array[0..2047] of Byte;
Begin
 ParseSVR:=False;
 Assign(f,fn);
 SetTextBuf(f,Buf);
 {$I-}
 Reset(f);
 {$I+}
 If IOResult<>0Then Begin
  LastErr:='Fichier introuvable : '+fn;
  Exit;
 End;
 polar:=False;pb:=NIL;nrad:=0;ngate:=0;rlon:=0;rlat:=0;rng:=0;
 While Not Eof(f)do Begin
  ReadLn(f,ln);
  ln:=CleanLine(ln);
  If(ln='')or(ln[1]=';')or(ln[1]='#')Then Continue;
  cmd:=UpStr(Tok(ln));
  If cmd='SOURCE'Then Begin
   k:=FindSrc(Tok(ln));
   If k>=0Then SrcIdx:=k;
  End
  Else If cmd='TITRE'Then Title:=Copy(ln,1,60)
  Else If cmd='PRODUIT'Then ProdName:=Copy(ln,1,40)
  Else If cmd='PAS'Then Begin
   If ValI(Tok(ln),k)Then StepMin:=k;
  End
  Else If cmd='BOITE'Then Begin
   BoxSet:=True;
   If ValR(Tok(ln),a)Then BLon0:=a;
   If ValR(Tok(ln),a)Then BLat0:=a;
   If ValR(Tok(ln),a)Then BLon1:=a;
   If ValR(Tok(ln),a)Then BLat1:=a;
  End
  Else If cmd='GRILLE'Then Begin
   If ValI(Tok(ln),i)and ValI(Tok(ln),j)Then Begin
    GCols:=IMin(i,MaxCols);
    GRows:=IMin(j,MaxRows);
   End;
  End
  Else If cmd='RADAR'Then Begin
   Tok(ln);
   If ValR(Tok(ln),rlon)and ValR(Tok(ln),rlat)and ValR(Tok(ln),rng)Then Begin
    polar:=True;
    If ProdName=''Then ProdName:='Reflectivite de base (sweep)';
   End;
  End
  Else If cmd='RADIAUX'Then Begin
   If ValI(Tok(ln),nrad)and ValI(Tok(ln),ngate)Then
    If(nrad<1)or(ngate<1)or(LongInt(nrad)*ngate>57600)Then Begin
     LastErr:='RADIAUX : taille invalide (maximum 57600 echantillons)';
     Close(f);
     Exit;
    End;
  End
  Else If cmd='LIEU'Then Begin
   w:=LastTok(ln);w2:=LastTok(ln);
   If(NL<MaxLieux)and ValR(w,b)and ValR(w2,a)Then Begin
    Lx[NL].nm:=Copy(ln,1,16);
    Lx[NL].x:=a;Lx[NL].y:=b;
    Inc(NL);
   End;
  End
  Else If cmd='STATION'Then Begin
   If NS<MaxStations Then Begin
    Sta[NS].id:=Copy(Tok(ln),1,6);
    ValR(Tok(ln),Sta[NS].x);ValR(Tok(ln),Sta[NS].y);
    ValR(Tok(ln),Sta[NS].t);
    ValI(Tok(ln),Sta[NS].dr);ValI(Tok(ln),Sta[NS].v);
    ValI(Tok(ln),Sta[NS].r);ValI(Tok(ln),Sta[NS].p);
    Inc(NS);
   End;
  End
  Else If cmd='FOUDRE'Then Begin
   t:=ParseTime(Tok(ln));
   If(NK<MaxStrikes)and(t>=0)and ValR(Tok(ln),a)and ValR(Tok(ln),b)Then Begin
    Stk[NK].t:=t;Stk[NK].x:=a;Stk[NK].y:=b;
    Inc(NK);
   End;
  End
  Else If cmd='ALERTE'Then Begin
   If NA<MaxAlerts Then Begin
    Al[NA].kind:=KindOf(Tok(ln));
    Al[NA].t0:=ParseTime(Tok(ln));
    Al[NA].t1:=ParseTime(Tok(ln));
    If Al[NA].t0<0Then Al[NA].t0:=0;
    If Al[NA].t1<0Then Al[NA].t1:=1439;
    Al[NA].ti:=Copy(ln,1,34);
    If Al[NA].ti=''Then Al[NA].ti:=Kinds[Al[NA].kind].nom;
    Al[NA].tx:='';
    Al[NA].n:=0;
    Inc(NA);
   End;
  End
  Else If cmd='POLY'Then Begin
   If NA>0Then While ln<>''do Begin
    w:=Tok(ln);w2:=Tok(ln);
    If(Al[NA-1].n<MaxPoly)and ValR(w,a)and ValR(w2,b)Then Begin
     Al[NA-1].px[Al[NA-1].n]:=a;
     Al[NA-1].py[Al[NA-1].n]:=b;
     Inc(Al[NA-1].n);
    End;
   End;
  End
  Else If cmd='DETAIL'Then Begin
   If NA>0Then Begin
    If Al[NA-1].tx<>''Then ln:=' '+ln;
    Al[NA-1].tx:=Copy(Al[NA-1].tx+ln,1,200);
   End;
  End
  Else If cmd='TRAME'Then Begin
   t:=ParseTime(Tok(ln));
   If polar Then Begin
    If(GCols<1)or(GRows<1)Then Begin
     GCols:=100;GRows:=80;
    End;
    If Not BoxSet Then Begin
     BoxSet:=True;
     BLat0:=rlat-rng/111.19;BLat1:=rlat+rng/111.19;
     BLon0:=rlon-rng/(111.19*Cos(rlat*Pi/180));
     BLon1:=rlon+rng/(111.19*Cos(rlat*Pi/180));
    End;
   End;
   If(GCols<1)or(GRows<1)Then Begin
    LastErr:='TRAME avant GRILLE dans '+fn;
    Close(f);
    Exit;
   End;
   If Not NewFrame Then Begin
    Close(f);
    Exit;
   End;
   If t<0Then t:=StartMin+(NF-1)*StepMin;
   If(NF>1)Then While t<Frames[NF-2].tm do Inc(t,1440);
   Frames[NF-1].tm:=t;
   If polar and(nrad>0)and(ngate>0)Then Begin
    GetMem(pb,SizeOf(TPolar));
    FillChar(pb^,SizeOf(TPolar),0);
    For i:=0 to nrad-1do Begin
     If Not Eof(f)Then ReadLn(f,w) Else w:='';
     For j:=1 to IMin(Length(w),ngate)do pb^[LongInt(i)*ngate+j-1]:=CharLv(w[j]);
    End;
    PolarToGrid(pb,nrad,ngate,rlon,rlat,rng,Frames[NF-1].g);
    FreeMem(pb,SizeOf(TPolar));
   End
    Else
   For i:=0 to GRows-1do Begin
    If Not Eof(f)Then ReadLn(f,w) Else w:='';
    For j:=1 to IMin(Length(w),GCols)do Frames[NF-1].g^[i,j-1]:=CharLv(w[j]);
   End;
  End;
 End;
 Close(f);
 ParseSVR:=True;
End;

{ Lecture d'une grille ESRI ASCII (gdal_translate -of AAIGrid) comme image }
Function ParseASC(fn:String):Boolean;
Var
 f:Text;
 s,key:String;
 nc,nr,i,k,tc,tr,r,c,lv,e:Integer;
 xl,yl,cs,nd,v,d:Real;
 first,cen:Boolean;
 Buf:Array[0..4095] of Byte;
Begin
 ParseASC:=False;
 Assign(f,fn);
 SetTextBuf(f,Buf);
 {$I-}
 Reset(f);
 {$I+}
 If IOResult<>0Then Begin
  LastErr:='Fichier introuvable : '+fn;
  Exit;
 End;
 nc:=0;nr:=0;xl:=0;yl:=0;cs:=1;nd:=-9999;cen:=False;
 For i:=1 to 6do If Not Eof(f)Then Begin
  ReadLn(f,s);
  s:=CleanLine(s);
  key:=UpStr(Tok(s));
  If key='NCOLS'Then ValI(Tok(s),nc) Else
  If key='NROWS'Then ValI(Tok(s),nr) Else
  If(key='XLLCORNER')or(key='XLLCENTER')Then Begin
   ValR(Tok(s),xl);
   If key='XLLCENTER'Then cen:=True;
  End Else
  If(key='YLLCORNER')or(key='YLLCENTER')Then ValR(Tok(s),yl) Else
  If key='CELLSIZE'Then ValR(Tok(s),cs) Else
  If key='NODATA_VALUE'Then ValR(Tok(s),nd);
 End;
 If(nc<1)or(nr<1)or(cs<=0)Then Begin
  LastErr:='Entete ESRI ASCII invalide dans '+fn;
  Close(f);
  Exit;
 End;
 If cen Then Begin
  xl:=xl-cs/2;yl:=yl-cs/2;
 End;
 first:=(NF=0);
 k:=IMax((nc+MaxCols-1)div MaxCols,(nr+MaxRows-1)div MaxRows);
 tc:=(nc+k-1)div k;
 tr:=(nr+k-1)div k;
 If first Then Begin
  GCols:=tc;GRows:=tr;
  BLon0:=xl;BLon1:=xl+tc*k*cs;
  BLat1:=yl+nr*cs;BLat0:=BLat1-tr*k*cs;
  If Title=''Then Title:=Copy(fn,1,60);
 End
  Else If(tc<>GCols)or(tr<>GRows)Then Begin
  LastErr:='Dimensions differentes de la premiere image : '+fn;
  Close(f);
  Exit;
 End;
 If Not NewFrame Then Begin
  Close(f);
  Exit;
 End;
 Frames[NF-1].tm:=StartMin+(NF-1)*StepMin;
 For r:=0 to nr-1do For c:=0 to nc-1do Begin
  {$I-}
  Read(f,v);
  {$I+}
  If IOResult<>0Then v:=nd;
  If(v<>nd)and(v>0)Then Begin
   If AscMmh Then Begin
    If v<0.01Then d:=0 Else d:=10*Ln(200*Exp(1.6*Ln(v)))/Ln(10);
   End
    Else
   d:=v;
   lv:=Trunc(d/2+0.5);
   If lv>35Then lv:=35;
   If lv<0Then lv:=0;
   e:=Frames[NF-1].g^[r div k,c div k];
   If lv>e Then Frames[NF-1].g^[r div k,c div k]:=lv;
  End;
 End;
 Close(f);
 ParseASC:=True;
End;

Function LoadAny(fn:String):Boolean;
Forward;

{ Liste de fichiers : un nom par ligne + options SOURCE, PAS, HEURE, MMH, TITRE }
Function ParseLST(fn:String):Boolean;
Var
 f:Text;
 ln,cmd,w,dir:String;
 k:Integer;
Begin
 ParseLST:=False;
 k:=Length(fn);
 While(k>0)and(fn[k]<>'/')and(fn[k]<>'\')do Dec(k);
 dir:=Copy(fn,1,k);
 Assign(f,fn);
 {$I-}
 Reset(f);
 {$I+}
 If IOResult<>0Then Begin
  LastErr:='Fichier introuvable : '+fn;
  Exit;
 End;
 While Not Eof(f)do Begin
  ReadLn(f,ln);
  ln:=CleanLine(ln);
  If(ln='')or(ln[1]=';')or(ln[1]='#')Then Continue;
  w:=ln;
  cmd:=UpStr(Tok(w));
  If cmd='SOURCE'Then Begin
   k:=FindSrc(Tok(w));
   If k>=0Then SrcIdx:=k;
  End
  Else If cmd='PAS'Then Begin
   If ValI(Tok(w),k)Then StepMin:=k;
  End
  Else If cmd='HEURE'Then Begin
   k:=ParseTime(Tok(w));
   If k>=0Then StartMin:=k;
  End
  Else If cmd='MMH'Then AscMmh:=True
  Else If cmd='TITRE'Then Title:=Copy(w,1,60)
  Else Begin
   If(Pos('/',ln)=0)and(Pos('\',ln)=0)Then ln:=dir+ln;
   If Not LoadAny(ln)Then Begin
    Close(f);
    Exit;
   End;
  End;
 End;
 Close(f);
 ParseLST:=True;
End;

Function LoadAny(fn:String):Boolean;
Var
 e:String;
Begin
 e:=UpStr(Copy(fn,Length(fn)-3,4));
 If e='.ASC'Then LoadAny:=ParseASC(fn) Else
 If e='.LST'Then LoadAny:=ParseLST(fn) Else
  LoadAny:=ParseSVR(fn);
End;

{ Detection des cellules orageuses (zones connexes >= 40 dBZ) }
Procedure FindCells(f:Integer);
Var
 r,c,qh,qt,cr,cc,nr,nc,n,i,mx:Integer;
 sr,sc,dlon,dlat:Real;
 g:PGrid;
Begin
 CN[f]:=0;
 g:=Frames[f].g;
 If g=NIL Then Exit;
 dlon:=(BLon1-BLon0)/GCols;
 dlat:=(BLat1-BLat0)/GRows;
 FillChar(Vis^,GRows*GCols,0);
 For r:=0 to GRows-1do For c:=0 to GCols-1do
  If(g^[r,c]>=CellLvl)and(Vis^[r*GCols+c]=0)Then Begin
   qh:=0;qt:=0;n:=0;sr:=0;sc:=0;mx:=0;
   Que^[qt]:=r*GCols+c;Inc(qt);
   Vis^[r*GCols+c]:=1;
   While qh<qt do Begin
    cr:=Que^[qh]div GCols;
    cc:=Que^[qh]Mod GCols;
    Inc(qh);
    Inc(n);sr:=sr+cr;sc:=sc+cc;
    If g^[cr,cc]>mx Then mx:=g^[cr,cc];
    For i:=0 to 3do Begin
     nr:=cr;nc:=cc;
     Case i of
      0:Inc(nr);
      1:Dec(nr);
      2:Inc(nc);
      3:Dec(nc);
     End;
     If(nr>=0)and(nr<GRows)and(nc>=0)and(nc<GCols)Then
      If(g^[nr,nc]>=CellLvl)and(Vis^[nr*GCols+nc]=0)Then Begin
       Vis^[nr*GCols+nc]:=1;
       Que^[qt]:=nr*GCols+nc;Inc(qt);
      End;
    End;
   End;
   If(n>=3)and(CN[f]<MaxCells)Then Begin
    Cl[f,CN[f]].x:=BLon0+(sc/n+0.5)*dlon;
    Cl[f,CN[f]].y:=BLat1-(sr/n+0.5)*dlat;
    Cl[f,CN[f]].mx:=mx;
    Cl[f,CN[f]].n:=n;
    Inc(CN[f]);
   End;
  End;
End;

Procedure FitView;
Var
 sx,sy:Real;
Begin
 VLon:=(BLon0+BLon1)/2;
 VLat:=(BLat0+BLat1)/2;
 CosV:=Cos(VLat*Pi/180);
 sy:=MapH/(BLat1-BLat0);
 sx:=MapW/((BLon1-BLon0)*CosV);
 If sx<sy Then VScale:=sx Else VScale:=sy;
 VScale:=VScale*0.97;
End;

Procedure ComputeMax;
Var
 r,c,m:Integer;
Begin
 m:=0;
 If(NF>0)and(Frames[Cur].g<>NIL)Then
  For r:=0 to GRows-1do For c:=0 to GCols-1do
   If Frames[Cur].g^[r,c]>m Then m:=Frames[Cur].g^[r,c];
 MaxDbz:=m*2;
End;

Procedure FinishLoad;
Var
 i:Integer;
 lo,la:Real;
Begin
 If StepMin<=0Then StepMin:=Src[SrcIdx].pas;
 If ProdName=''Then ProdName:=Src[SrcIdx].prod;
 For i:=0 to NA-1do Begin
  If NF>0Then Begin
   If Al[i].t0<Frames[0].tm-720Then Inc(Al[i].t0,1440);
   If Al[i].t1<Al[i].t0 Then Inc(Al[i].t1,1440);
  End;
 End;
 For i:=0 to NK-1do If(NF>0)and(Stk[i].t<Frames[0].tm-720)Then Inc(Stk[i].t,1440);
 For i:=0 to NF-1do FindCells(i);
 If NL=0Then Begin
  For i:=0 to NbCity-1do Begin
   lo:=Cities[i].lo/100;la:=Cities[i].la/100;
   If(NL<6)and(lo>BLon0)and(lo<BLon1)and(la>BLat0)and(la<BLat1)Then Begin
    Lx[NL].nm:=Cities[i].nm;
    Lx[NL].x:=lo;Lx[NL].y:=la;
    Inc(NL);
   End;
  End;
 End;
 FitView;
 Cur:=0;
 SelAl:=-1;SelL:=0;
 ComputeMax;
End;

Procedure LoadBasemap;
Var
 i,p,e:Integer;
 s,w:String;
 r:Real;
 lo,la:Integer;
Begin
 NCoast:=0;
 For i:=0 to CoastCount do Begin
  s:=CoastS[i];
  If s[1]='/'Then Begin
   CoastX[NCoast]:=32000;CoastY[NCoast]:=0;
   Inc(NCoast);
  End;
  While s<>''do Begin
   w:=Tok(s);
   If w[1]='/'Then Delete(w,1,1);
   p:=Pos(',',w);
   If(p>0)and(NCoast<MaxCoast)Then Begin
    Val(Copy(w,1,p-1),r,e);lo:=Round(r*100);
    Val(Copy(w,p+1,20),r,e);la:=Round(r*100);
    CoastX[NCoast]:=lo;CoastY[NCoast]:=la;
    Inc(NCoast);
   End;
  End;
 End;
End;
Procedure Txt(x,y:Integer;s:String;c:Byte);Begin
 SetColor(c);
 OutTextXY(x,y,s);
End;

Procedure FillR(x1,y1,x2,y2:Integer;c:Byte);Begin
 SetFillStyle(SolidFill,c);
 Bar(x1,y1,x2,y2);
End;

Procedure Frame3D(x1,y1,x2,y2:Integer;up:Boolean);Begin
 If up Then SetColor(15) Else SetColor(8);
 Line(x1,y1,x2,y1);Line(x1,y1,x1,y2);
 If up Then SetColor(8) Else SetColor(15);
 Line(x2,y1,x2,y2);Line(x1,y2,x2,y2);
End;

Function InRect(x,y,x1,y1,x2,y2:LongInt):Boolean;Begin
 InRect:=(x>=x1)and(x<=x2)and(y>=y1)and(y<=y2);
End;

Function Wrap(s:String;x,y,w:Integer;c:Byte):Integer;
Var
 k:Integer;
Begin
 While s<>''do Begin
  If Length(s)<=w Then Begin
   Txt(x,y,s,c);
   s:='';
  End
   Else
  Begin
   k:=w;
   While(k>0)and(s[k+1]<>' ')do Dec(k);
   If k=0Then k:=w;
   Txt(x,y,Copy(s,1,k),c);
   Delete(s,1,k);
   While(Length(s)>0)and(s[1]=' ')do Delete(s,1,1);
  End;
  Inc(y,10);
 End;
 Wrap:=y;
End;

{ ---------------------------------------------------------------------------
  Projection cartographique (coordonnees relatives a la fenetre de la carte)
  --------------------------------------------------------------------------- }

Function PX(lon:Real):Integer;Begin
 PX:=Clamp(Round((lon-VLon)*VScale*CosV)+MapW div 2);
End;

Function PY(lat:Real):Integer;Begin
 PY:=Clamp(MapH div 2-Round((lat-VLat)*VScale));
End;

Function UnX(x:Integer):Real;Begin
 UnX:=VLon+(x-MapW div 2)/(VScale*CosV);
End;

Function UnY(y:Integer):Real;Begin
 UnY:=VLat-(y-MapH div 2)/VScale;
End;

Function DbzAt(lo,la:Real):Integer;
Var
 r,c:Integer;
Begin
 DbzAt:=-1;
 If(NF=0)or(lo<BLon0)or(lo>=BLon1)or(la<=BLat0)or(la>BLat1)Then Exit;
 c:=Trunc((lo-BLon0)/(BLon1-BLon0)*GCols);
 r:=Trunc((BLat1-la)/(BLat1-BLat0)*GRows);
 If(c>=0)and(c<GCols)and(r>=0)and(r<GRows)Then DbzAt:=Frames[Cur].g^[r,c]*2;
End;

Function AlertOn(i:Integer):Boolean;Begin
 AlertOn:=(NF>0)and(Frames[Cur].tm>=Al[i].t0)and(Frames[Cur].tm<=Al[i].t1);
End;

Function InPoly(lo,la:Real;i:Integer):Boolean;
Var
 j,k:Integer;
 r:Boolean;
Begin
 r:=False;
 k:=Al[i].n-1;
 For j:=0 to Al[i].n-1do Begin
  If((Al[i].py[j]>la)<>(Al[i].py[k]>la))Then
   If lo<(Al[i].px[k]-Al[i].px[j])*(la-Al[i].py[j])/(Al[i].py[k]-Al[i].py[j])+Al[i].px[j]Then r:=Not r;
  k:=j;
 End;
 InPoly:=r;
End;

{ Alerte active couvrant un point (la plus recente d'abord), -1 si aucune }
Function AlertAt(lo,la:Real):Integer;
Var
 i:Integer;
Begin
 AlertAt:=-1;
 For i:=NA-1 downto 0do If AlertOn(i)and(Al[i].n>=3)and InPoly(lo,la,i)Then Begin
  AlertAt:=i;
  Exit;
 End;
End;

{ ---------------------------------------------------------------------------
  Dessin de la carte
  --------------------------------------------------------------------------- }

Procedure DrawGrid;
Const
 Steps:Array[0..9] of Real=(0.05,0.1,0.25,0.5,1,2,5,10,20,30);
Var
 st,v,la0,la1,lo0,lo1:Real;
 i,k,d,x,y:Integer;
Begin
 st:=30;
 For i:=9 downto 0do If Steps[i]*VScale>=60Then st:=Steps[i];
 If st>=1Then d:=0 Else If st>=0.1Then d:=1 Else d:=2;
 lo0:=UnX(0);lo1:=UnX(MapW-1);
 la1:=UnY(0);la0:=UnY(MapH-1);
 SetLineStyle(DottedLn,0,1);
 SetColor(8);
 For k:=Trunc(lo0/st)-1 to Trunc(lo1/st)+1do Begin
  v:=k*st;
  x:=PX(v);
  If(x>=0)and(x<MapW)Then Begin
   Line(x,0,x,MapH-1);
   Txt(x+2,2,RStr(v,d),8);
  End;
 End;
 For k:=Trunc(la0/st)-1 to Trunc(la1/st)+1do Begin
  v:=k*st;
  y:=PY(v);
  If(y>=0)and(y<MapH)Then Begin
   Line(0,y,MapW-1,y);
   Txt(2,y+2,RStr(v,d),8);
  End;
 End;
 SetLineStyle(SolidLn,0,1);
End;

Procedure DrawRadar;
Var
 r,c,k,x1,x2,y1,y2:Integer;
 col,col2:Byte;
 g:PGrid;
 dlon,dlat:Real;
 xs:Array[0..MaxCols] of Integer;
 ys:Array[0..MaxRows] of Integer;

 Function CC(lv:Integer):Byte;Begin
  If(lv<5)or(lv<MinLv)Then CC:=0 Else CC:=LvlColor(lv);
 End;

Begin
 g:=Frames[Cur].g;
 If g=NIL Then Exit;
 dlon:=(BLon1-BLon0)/GCols;
 dlat:=(BLat1-BLat0)/GRows;
 For c:=0 to GCols do xs[c]:=PX(BLon0+c*dlon);
 For r:=0 to GRows do ys[r]:=PY(BLat1-r*dlat);
 For r:=0 to GRows-1do Begin
  y1:=ys[r];y2:=ys[r+1]-1;
  If y2<y1 Then y2:=y1;
  If(y2>=0)and(y1<MapH)Then Begin
   c:=0;
   While c<GCols do Begin
    col:=CC(g^[r,c]);
    If col=0Then Inc(c)
     Else
    Begin
     k:=c;
     While k+1<GCols do Begin
      col2:=CC(g^[r,k+1]);
      If col2<>col Then Break;
      Inc(k);
     End;
     x1:=xs[c];x2:=xs[k+1]-1;
     If x2<x1 Then x2:=x1;
     If(x2>=0)and(x1<MapW)Then Begin
      SetFillStyle(SolidFill,col);
      Bar(x1,y1,x2,y2);
     End;
     c:=k+1;
    End;
   End;
  End;
 End;
End;

Procedure DrawCoast;
Var
 i:Integer;
 pen:Boolean;
Begin
 SetColor(7);
 pen:=False;
 For i:=0 to NCoast-1do Begin
  If CoastX[i]=32000Then pen:=False
   Else
  Begin
   If pen Then LineTo(PX(CoastX[i]/100),PY(CoastY[i]/100))
    Else MoveTo(PX(CoastX[i]/100),PY(CoastY[i]/100));
   pen:=True;
  End;
 End;
End;

Procedure DrawAlerts;
Var
 i,j,n,x,y,x1,y1,x2,y2,c:Integer;
 pts:Array[0..MaxPoly] of PointType;
 lo,la:Real;
Begin
 For i:=0 to NA-1do If AlertOn(i)and(Al[i].n>=3)Then Begin
  n:=Al[i].n;
  x1:=32000;y1:=32000;x2:=-32000;y2:=-32000;
  For j:=0 to n-1do Begin
   pts[j].x:=PX(Al[i].px[j]);
   pts[j].y:=PY(Al[i].py[j]);
   If pts[j].x<x1 Then x1:=pts[j].x;
   If pts[j].x>x2 Then x2:=pts[j].x;
   If pts[j].y<y1 Then y1:=pts[j].y;
   If pts[j].y>y2 Then y2:=pts[j].y;
  End;
  pts[n]:=pts[0];
  c:=Kinds[Al[i].kind].col;
  If i=SelAl Then Begin
   { Hachures de l'alerte selectionnee }
   If x1<0Then x1:=0;
   If y1<0Then y1:=0;
   If x2>=MapW Then x2:=MapW-1;
   If y2>=MapH Then y2:=MapH-1;
   y:=y1;
   While y<=y2 do Begin
    x:=x1+(y-y1)Mod 4;
    While x<=x2 do Begin
     lo:=UnX(x);la:=UnY(y);
     If InPoly(lo,la,i)Then PutPixel(x,y,c);
     Inc(x,4);
    End;
    Inc(y,2);
   End;
  End;
  SetColor(c);
  SetLineStyle(SolidLn,0,ThickWidth);
  DrawPoly(n+1,pts);
  SetLineStyle(SolidLn,0,NormWidth);
 End;
End;

Procedure DrawStrikes;
Var
 i,x,y:Integer;
 age:Integer;
Begin
 If NF=0Then Exit;
 For i:=0 to NK-1do Begin
  age:=Frames[Cur].tm-Stk[i].t;
  If(age>=0)and(age<IMax(StepMin,10))Then Begin
   x:=PX(Stk[i].x);y:=PY(Stk[i].y);
   If(x>=0)and(x<MapW)and(y>=0)and(y<MapH)Then Begin
    If age*2<IMax(StepMin,10)Then SetColor(14) Else SetColor(6);
    Line(x-3,y,x+3,y);Line(x,y-3,x,y+3);
    Line(x-2,y-2,x+2,y+2);Line(x-2,y+2,x+2,y-2);
   End;
  End;
 End;
End;

Procedure DrawCells;
Var
 i,x,y:Integer;
Begin
 If NF=0Then Exit;
 For i:=0 to CN[Cur]-1do Begin
  x:=PX(Cl[Cur,i].x);y:=PY(Cl[Cur,i].y);
  If(x>=0)and(x<MapW)and(y>=0)and(y<MapH)Then Begin
   SetColor(15);
   Circle(x,y,5);
   Txt(x+7,y-3,IntStr(Cl[Cur,i].mx*2),15);
  End;
 End;
End;

Procedure DrawStations;
Var
 i,x,y:Integer;
Begin
 For i:=0 to NS-1do Begin
  x:=PX(Sta[i].x);y:=PY(Sta[i].y);
  If(x>=0)and(x<MapW)and(y>=0)and(y<MapH)Then Begin
   SetColor(15);
   Circle(x,y,3);
   SetFillStyle(SolidFill,15);
   FillEllipse(x,y,2,2);
   Txt(x+5,y+3,IntStr(Round(Sta[i].t))+'C',15);
  End;
 End;
End;

Procedure DrawCities;
Var
 i,x,y,n,k:Integer;
 cxs,cys:Array[0..79] of Integer;
 ok:Boolean;
Begin
 n:=0;
 For i:=0 to NbCity-1do Begin
  x:=PX(Cities[i].lo/100);y:=PY(Cities[i].la/100);
  If(x>=4)and(x<MapW-8)and(y>=4)and(y<MapH-8)and(n<80)Then Begin
   ok:=True;
   For k:=0 to n-1do If(Abs(cxs[k]-x)<Length(Cities[i].nm)*8+16)and(Abs(cys[k]-y)<11)Then ok:=False;
   For k:=0 to NL-1do If Lx[k].nm=Cities[i].nm Then ok:=False;
   If ok Then Begin
    cxs[n]:=x;cys[n]:=y;Inc(n);
    PutPixel(x,y,15);PutPixel(x+1,y,15);PutPixel(x,y+1,15);PutPixel(x+1,y+1,15);
    Txt(x+5,y-3,Cities[i].nm,7);
   End;
  End;
 End;
End;

Procedure DrawLieux;
Var
 i,x,y:Integer;
Begin
 For i:=0 to NL-1do Begin
  x:=PX(Lx[i].x);y:=PY(Lx[i].y);
  If(x>=0)and(x<MapW)and(y>=0)and(y<MapH)Then Begin
   If i=SelL Then Begin
    SetColor(11);
    Circle(x,y,6);
    Line(x-9,y,x-3,y);Line(x+3,y,x+9,y);Line(x,y-9,x,y-3);Line(x,y+3,x,y+9);
    Txt(x+9,y+6,Lx[i].nm,11);
   End
    Else
   Begin
    SetColor(3);
    Rectangle(x-2,y-2,x+2,y+2);
   End;
  End;
 End;
End;

Procedure DrawMeasure;
Var
 i,x1,y1,x2,y2:Integer;
 d:Real;
Begin
 For i:=0 to MeasN-1do Begin
  x1:=PX(MeasX[i]);y1:=PY(MeasY[i]);
  SetColor(15);
  Circle(x1,y1,4);
 End;
 If MeasN=2Then Begin
  x1:=PX(MeasX[0]);y1:=PY(MeasY[0]);
  x2:=PX(MeasX[1]);y2:=PY(MeasY[1]);
  SetColor(15);
  Line(x1,y1,x2,y2);
  d:=DistKm(MeasX[0],MeasY[0],MeasX[1],MeasY[1]);
  FillR((x1+x2)div 2+4,(y1+y2)div 2-12,(x1+x2)div 2+12+Length(RStr(d,1))*8+24,(y1+y2)div 2-2,0);
  Txt((x1+x2)div 2+8,(y1+y2)div 2-10,RStr(d,1)+' km',15);
 End;
End;

Procedure DrawTrack;
Var
 f,x,y,k:Integer;
 first:Boolean;
 lo,la,vx,vy,t0,t1:Real;
 f0,f1:Integer;
Begin
 f0:=-1;f1:=-1;
 first:=True;
 SetColor(15);
 For f:=0 to NF-1do If TrOk[f]Then Begin
  x:=PX(TrX[f]);y:=PY(TrY[f]);
  If first Then MoveTo(x,y) Else LineTo(x,y);
  first:=False;
  If f0<0Then f0:=f;
  f1:=f;
 End;
 For f:=0 to NF-1do If TrOk[f]Then Begin
  x:=PX(TrX[f]);y:=PY(TrY[f]);
  If f=Cur Then Begin
   SetFillStyle(SolidFill,15);
   FillEllipse(x,y,4,4);
  End
   Else
  Circle(x,y,3);
 End;
 If(f1>f0)and(f0>=0)Then Begin
  t0:=Frames[f0].tm;t1:=Frames[f1].tm;
  vx:=(TrX[f1]-TrX[f0])/(t1-t0);
  vy:=(TrY[f1]-TrY[f0])/(t1-t0);
  SetColor(13);
  SetLineStyle(DashedLn,0,1);
  MoveTo(PX(TrX[f1]),PY(TrY[f1]));
  For k:=1 to 2do Begin
   lo:=TrX[f1]+vx*60*k;la:=TrY[f1]+vy*60*k;
   LineTo(PX(lo),PY(la));
  End;
  SetLineStyle(SolidLn,0,1);
  For k:=1 to 2do Begin
   lo:=TrX[f1]+vx*60*k;la:=TrY[f1]+vy*60*k;
   x:=PX(lo);y:=PY(la);
   Circle(x,y,3);
   Txt(x+5,y-3,'+'+IntStr(k)+'h',13);
  End;
 End;
End;

Procedure DrawMapOverlay;
Var
 km,L:Real;
 i,px1:Integer;
 sc:Array[0..9] of Real;
 s:String;
Begin
 { Etiquette de l'image courante }
 If NF>0Then Begin
  s:=FrameLbl(Cur);
  FillR(4,4,12+Length(s)*8,16,0);
  Txt(8,7,s,11);
 End;
 { Echelle }
 km:=111.19/VScale;
 sc[0]:=1;sc[1]:=2;sc[2]:=5;sc[3]:=10;sc[4]:=20;sc[5]:=50;sc[6]:=100;sc[7]:=200;sc[8]:=500;sc[9]:=1000;
 L:=1000;
 For i:=9 downto 0do If sc[i]/km>=40Then L:=sc[i];
 px1:=Round(L/km);
 If px1<MapW-40Then Begin
  FillR(6,MapH-22,px1+14+Length(IntStr(Round(L)))*8+24,MapH-4,0);
  SetColor(15);
  Line(10,MapH-8,10+px1,MapH-8);
  Line(10,MapH-12,10,MapH-8);
  Line(10+px1,MapH-12,10+px1,MapH-8);
  Txt(14,MapH-19,IntStr(Round(L))+' km',15);
 End;
 { Boutons de zoom }
 FillR(MapW-28,6,MapW-6,28,8);
 Frame3D(MapW-28,6,MapW-6,28,True);
 Txt(MapW-20,13,'+',15);
 FillR(MapW-28,32,MapW-6,54,8);
 Frame3D(MapW-28,32,MapW-6,54,True);
 Txt(MapW-20,39,'-',15);
End;

Procedure DrawMap;Begin
 MHide;
 SetViewPort(MapX1,MapY1,MapX2,MapY2,True);
 SetFillStyle(SolidFill,0);
 Bar(0,0,MapW-1,MapH-1);
 If LGrille Then DrawGrid;
 If LRadar and(NF>0)Then DrawRadar;
 If LCoast Then DrawCoast;
 If LAlert Then DrawAlerts;
 If LFoudre Then DrawStrikes;
 If LCell Then DrawCells;
 If TrOn Then DrawTrack;
 If LStation Then DrawStations;
 If LVille Then DrawCities;
 DrawLieux;
 DrawMeasure;
 DrawMapOverlay;
 SetViewPort(0,0,639,479,True);
 SetColor(8);
 Rectangle(MapX1-1,MapY1-1,MapX2+1,MapY2+1);
 MShow;
End;

{ ---------------------------------------------------------------------------
  Coches des menus
  --------------------------------------------------------------------------- }

Function IsChecked(id:Integer):Boolean;Begin
 Case id of
  201..206:IsChecked:=SrcIdx=id-201;
  301:IsChecked:=LRadar;
  302:IsChecked:=LFoudre;
  303:IsChecked:=LAlert;
  304:IsChecked:=LStation;
  305:IsChecked:=LVille;
  306:IsChecked:=LGrille;
  307:IsChecked:=LCoast;
  308:IsChecked:=LCell;
  311:IsChecked:=MinLv=5;
  312:IsChecked:=MinLv=10;
  313:IsChecked:=MinLv=15;
  314:IsChecked:=MinLv=20;
  401:IsChecked:=Playing;
  408:IsChecked:=Looping;
  501:IsChecked:=Tool=1;
  502:IsChecked:=Tool=2;
  Else IsChecked:=False;
 End;
End;

{ ---------------------------------------------------------------------------
  Barre d'outils, panneaux lateraux, ligne temporelle et barre d'etat
  --------------------------------------------------------------------------- }

Function LayerCount:Integer;
Var
 n:Integer;
Begin
 n:=0;
 If LRadar Then Inc(n);
 If LFoudre Then Inc(n);
 If LAlert Then Inc(n);
 If LStation Then Inc(n);
 If LVille Then Inc(n);
 If LGrille Then Inc(n);
 If LCoast Then Inc(n);
 If LCell Then Inc(n);
 LayerCount:=n;
End;

Function BtnOn(i:Integer):Boolean;Begin
 Case i of
  0:BtnOn:=LRadar;
  1:BtnOn:=LFoudre;
  2:BtnOn:=LAlert;
  3:BtnOn:=False;
  4:BtnOn:=Tool=1;
  5:BtnOn:=Tool=2;
  Else BtnOn:=False;
 End;
End;

Procedure DrawToolbar;
Var
 i,x:Integer;
 s:String;
Begin
 MHide;
 FillR(0,ToolY1,639,ToolY2,7);
 SetColor(15);Line(0,ToolY1,639,ToolY1);
 SetColor(8);Line(0,ToolY2,639,ToolY2);
 x:=4;
 For i:=0 to 5do Begin
  s:=BtnTxt[i];
  If i=3Then s:=s+' '+IntStr(LayerCount);
  BtnX[i]:=x;
  BtnW[i]:=Length(s)*8+14;
  SetColor(0);
  Rectangle(x,ToolY1+2,x+BtnW[i],ToolY2-2);
  If BtnOn(i)Then Begin
   FillR(x+1,ToolY1+3,x+BtnW[i]-1,ToolY2-3,7);
   Frame3D(x+1,ToolY1+3,x+BtnW[i]-1,ToolY2-3,False);
   Txt(x+8,ToolY1+7,s,1);
  End
   Else
  Begin
   FillR(x+1,ToolY1+3,x+BtnW[i]-1,ToolY2-3,7);
   Frame3D(x+1,ToolY1+3,x+BtnW[i]-1,ToolY2-3,True);
   Txt(x+7,ToolY1+6,s,0);
  End;
  Inc(x,BtnW[i]+4);
 End;
 If NF>0Then Txt(x+8,ToolY1+7,Copy(Src[SrcIdx].nom+' - '+Title,1,(640-x-12)div 8),1);
 MShow;
End;

Function NearStation(lo,la:Real):Integer;
Var
 i,b:Integer;
 d,bd:Real;
Begin
 b:=-1;bd:=250;
 For i:=0 to NS-1do Begin
  d:=DistKm(lo,la,Sta[i].x,Sta[i].y);
  If d<bd Then Begin
   bd:=d;b:=i;
  End;
 End;
 NearStation:=b;
End;

Function NearCell(f:Integer;lo,la:Real;Var d:Real):Integer;
Var
 i,b:Integer;
 dd:Real;
Begin
 b:=-1;d:=1E9;
 If(f>=0)and(f<NF)Then For i:=0 to CN[f]-1do Begin
  dd:=DistKm(lo,la,Cl[f,i].x,Cl[f,i].y);
  If dd<d Then Begin
   d:=dd;b:=i;
  End;
 End;
 NearCell:=b;
End;

Procedure DrawLeft;
Var
 i,y,a,s,c:Integer;
 d:Real;
Begin
 MHide;
 SetClip(0,PanY1,LeftX2,PanY2);
 FillR(0,PanY1,LeftX2,PanY2,0);
 SetColor(8);
 Rectangle(0,PanY1-1,LeftX2,PanY2+1);
 Txt(6,PanY1+4,'LIEUX',11);
 For i:=0 to NL-1do Begin
  y:=PanY1+16+i*14;
  If i=SelL Then FillR(2,y-2,LeftX2-2,y+10,1);
  a:=AlertAt(Lx[i].x,Lx[i].y);
  If a>=0Then c:=Kinds[Al[a].kind].col Else c:=2;
  SetFillStyle(SolidFill,c);
  FillEllipse(9,y+3,3,3);
  Txt(18,y,Copy(Lx[i].nm,1,13),15);
 End;
 y:=PanY1+16+NL*14+8;
 SetColor(8);
 Line(2,y-4,LeftX2-2,y-4);
 Txt(6,y,'ETAT DU LIEU',11);
 Inc(y,13);
 If(NL>0)and(SelL<NL)Then Begin
  a:=AlertAt(Lx[SelL].x,Lx[SelL].y);
  If a>=0Then Begin
   Txt(6,y,'ALERTE '+Kinds[Al[a].kind].cd,Kinds[Al[a].kind].col);
   Txt(6,y+10,Copy(Al[a].ti,1,15),Kinds[Al[a].kind].col);
   Inc(y,24);
  End
   Else
  Begin
   Txt(6,y,'Aucune alerte',10);
   Inc(y,12);
  End;
  c:=DbzAt(Lx[SelL].x,Lx[SelL].y);
  If c>=0Then Begin
   Txt(6,y,'Radar : '+IntStr(c)+' dBZ',15);
   Txt(6,y+10,IntensText(c),7);
  End
   Else
  Txt(6,y,'Radar : hors zone',8);
  Inc(y,24);
  i:=NearCell(Cur,Lx[SelL].x,Lx[SelL].y,d);
  If i>=0Then Begin
   Txt(6,y,'Cellule '+IntStr(Cl[Cur,i].mx*2)+' dBZ',15);
   Txt(6,y+10,IntStr(Round(d))+' km '+Compass(BearingDeg(Lx[SelL].x,Lx[SelL].y,Cl[Cur,i].x,Cl[Cur,i].y)),7);
   Inc(y,24);
  End;
  Inc(y,4);
  SetColor(8);
  Line(2,y-4,LeftX2-2,y-4);
  Txt(6,y,'CONDITIONS',11);
  Inc(y,13);
  s:=NearStation(Lx[SelL].x,Lx[SelL].y);
  If s>=0Then Begin
   SetTextStyle(DefaultFont,HorizDir,2);
   Txt(6,y,IntStr(Round(Sta[s].t))+' C',15);
   SetTextStyle(DefaultFont,HorizDir,1);
   Txt(6,y+20,'Vent '+Compass(Sta[s].dr)+' '+IntStr(Sta[s].v)+' km/h',7);
   Txt(6,y+30,'Rafale '+IntStr(Sta[s].r)+' km/h',7);
   Txt(6,y+40,'Press. '+IntStr(Sta[s].p)+' hPa',7);
   Txt(6,y+50,Sta[s].id+' ('+IntStr(Round(DistKm(Lx[SelL].x,Lx[SelL].y,Sta[s].x,Sta[s].y)))+' km)',8);
  End
   Else
  Txt(6,y,'Aucune station',8);
 End;
 SetClip(0,0,ScrW-1,ScrH-1);
 MShow;
End;

Procedure DrawRight;
Var
 i,y,x0,n,k,f0,f1,a:Integer;
 d,h:Real;
 s:String;
Begin
 MHide;
 SetClip(RightX1-1,PanY1-1,639,PanY2+1);
 FillR(RightX1,PanY1,639,PanY2,0);
 SetColor(8);
 Rectangle(RightX1-1,PanY1-1,639,PanY2+1);
 x0:=RightX1+5;
 y:=PanY1+4;
 RAlN:=0;RBackY:=-1;
 If(SelAl>=0)and(SelAl<NA)Then Begin
  RBackY:=y;
  FillR(x0,y,x0+80,y+12,8);
  Frame3D(x0,y,x0+80,y+12,True);
  Txt(x0+4,y+3,'< Retour',15);
  Inc(y,18);
  a:=SelAl;
  Txt(x0,y,Kinds[Al[a].kind].nom,Kinds[Al[a].kind].col);
  Inc(y,12);
  y:=Wrap(Al[a].ti,x0,y,19,15);
  Inc(y,4);
  If NF>0Then Begin
   If AlertOn(a)Then Begin
    Txt(x0,y,'Etat : active',10);
    h:=(Al[a].t1-Frames[Cur].tm)/60;
    Txt(x0,y+10,'Expire dans '+IntStr(Trunc(h))+'h '+Pad2(Round((h-Trunc(h))*60))+'m',7);
   End
    Else
   Txt(x0,y,'Etat : inactive',8);
  End;
  Inc(y,24);
  Txt(x0,y,'Debut '+TimeStr(Al[a].t0),7);
  Txt(x0,y+10,'Fin   '+TimeStr(Al[a].t1),7);
  Txt(x0,y+20,'Type  '+Kinds[Al[a].kind].cd,7);
  Inc(y,36);
  Txt(x0,y,'DETAILS',11);
  Inc(y,12);
  If Al[a].tx=''Then Txt(x0,y,'(aucun detail)',8)
   Else y:=Wrap(Al[a].tx,x0,y,19,7);
 End
  Else
 Begin
  Txt(x0,y,'VUE D''ENSEMBLE',11);
  Inc(y,12);
  Txt(x0,y,Copy(Src[SrcIdx].nom,1,19),15);
  Inc(y,10);
  If NF>0Then Begin
   Txt(x0,y,'Image '+IntStr(Cur+1)+'/'+IntStr(NF)+' '+TimeStr(Frames[Cur].tm),7);
   Inc(y,10);
   Txt(x0,y,'Pas : '+IntStr(StepMin)+' min',7);
   Inc(y,10);
   Txt(x0,y,'Max : '+IntStr(MaxDbz)+' dBZ',7);
   Inc(y,10);
   Txt(x0,y,'Cellules 40+ : '+IntStr(CN[Cur]),7);
   Inc(y,10);
  End;
  y:=Wrap(ProdName,x0,y,19,8);
  Inc(y,4);
  SetColor(8);
  Line(x0,y,637,y);
  Inc(y,5);
  Txt(x0,y,'LEGENDE (dBZ)',11);
  Inc(y,12);
  For i:=0 to 10do Begin
   FillR(x0,y,x0+22,y+7,LegCol[i]);
   If i<10Then s:=IntStr(LegDbz[i])+'-'+IntStr(LegDbz[i+1]-1) Else s:=IntStr(LegDbz[i])+'+';
   Txt(x0+30,y,s,7);
   Inc(y,10);
  End;
  Inc(y,3);
  SetColor(8);
  Line(x0,y,637,y);
  Inc(y,5);
  n:=0;
  For i:=0 to NA-1do If AlertOn(i)Then Inc(n);
  Txt(x0,y,'ALERTES ACTIVES ('+IntStr(n)+')',11);
  Inc(y,12);
  For i:=0 to NA-1do If AlertOn(i)and(y<PanY2-100)Then Begin
   SetFillStyle(SolidFill,Kinds[Al[i].kind].col);
   Bar(x0,y,x0+6,y+6);
   Txt(x0+11,y,Copy(Kinds[Al[i].kind].cd+' '+Al[i].ti,1,17),15);
   RAlY[RAlN]:=y;RAlI[RAlN]:=i;Inc(RAlN);
   Inc(y,10);
  End;
  If n=0Then Begin
   Txt(x0,y,'Aucune alerte',10);
   Inc(y,10);
  End;
  Inc(y,3);
  If TrOn Then Begin
   SetColor(8);
   Line(x0,y,637,y);
   Inc(y,5);
   Txt(x0,y,'SUIVI DE CELLULE',13);
   Inc(y,12);
   Txt(x0,y,'Vitesse '+IntStr(Round(TrSpd))+' km/h',15);
   Txt(x0,y+10,'Vers '+Compass(TrDir)+' ('+IntStr(Round(TrDir))+' deg)',15);
   Txt(x0,y+20,'Max '+IntStr(Round(TrMx))+' dBZ',7);
   Inc(y,30);
   If(NL>0)and(TrSpd>0.5)Then Begin
    f0:=-1;f1:=-1;
    For k:=0 to NF-1do If TrOk[k]Then Begin
     If f0<0Then f0:=k;
     f1:=k;
    End;
    d:=DistKm(TrX[f1],TrY[f1],Lx[SelL].x,Lx[SelL].y);
    h:=BearingDeg(TrX[f1],TrY[f1],Lx[SelL].x,Lx[SelL].y)-TrDir;
    If h<0Then h:=h+360;
    If(h<35)or(h>325)Then Begin
     k:=Round(d/TrSpd*60);
     Txt(x0,y,Copy(Lx[SelL].nm,1,19),11);
     Txt(x0,y+10,IntStr(Round(d))+' km, arrivee',7);
     Txt(x0,y+20,'dans ~'+IntStr(k div 60)+'h '+Pad2(k Mod 60)+'m',14);
    End
     Else Txt(x0,y,'Ne vise pas '+Copy(Lx[SelL].nm,1,7),8);
    Inc(y,32);
   End;
  End;
  If MeasN=2Then Begin
   SetColor(8);
   Line(x0,y,637,y);
   Inc(y,5);
   Txt(x0,y,'MESURE',11);
   d:=DistKm(MeasX[0],MeasY[0],MeasX[1],MeasY[1]);
   Txt(x0,y+12,RStr(d,1)+' km',15);
   Txt(x0,y+22,RStr(d/1.609344,1)+' mi',7);
   h:=BearingDeg(MeasX[0],MeasY[0],MeasX[1],MeasY[1]);
   Txt(x0,y+32,'Cap '+IntStr(Round(h))+' '+Compass(h),7);
  End;
 End;
 SetClip(0,0,ScrW-1,ScrH-1);
 MShow;
End;

Function TlX(i:Integer):Integer;Begin
 If NF<=1Then TlX:=150 Else TlX:=150+Round(i*(468-150)/(NF-1));
End;

Procedure DrawTimeline;
Const
 Cap:Array[0..4] of String[2]=('|<','<','>','>','>|');
Var
 i,x:Integer;
 s:String;
Begin
 MHide;
 FillR(0,TimeY1-1,639,TimeY2,7);
 SetColor(15);
 Line(0,TimeY1-1,639,TimeY1-1);
 For i:=0 to 4do Begin
  x:=4+i*28;
  SetColor(0);
  Rectangle(x,TimeY1+2,x+25,TimeY2-1);
  Frame3D(x+1,TimeY1+3,x+24,TimeY2-2,Not((i=2)and Playing));
  s:=Cap[i];
  If(i=2)and Playing Then s:='||';
  Txt(x+13-Length(s)*4,TimeY1+7,s,0);
 End;
 FillR(148,TimeY1+8,470,TimeY1+12,15);
 Frame3D(148,TimeY1+8,470,TimeY1+12,False);
 If NF>0Then Begin
  For i:=0 to NF-1do Begin
   SetColor(8);
   Line(TlX(i),TimeY1+3,TlX(i),TimeY1+6);
   Line(TlX(i),TimeY1+14,TlX(i),TimeY1+17);
  End;
  x:=TlX(Cur);
  FillR(x-3,TimeY1+2,x+3,TimeY2-1,7);
  SetColor(0);Rectangle(x-4,TimeY1+1,x+4,TimeY2);
  Frame3D(x-3,TimeY1+2,x+3,TimeY2-1,True);
  Txt(478,TimeY1+7,Copy(FrameLbl(Cur),1,20),1);
 End;
 MShow;
End;

Procedure DrawStatus;
Var
 s:String;
Begin
 MHide;
 FillR(0,StatY1,639,ScrH-1,7);
 SetColor(15);
 Line(0,StatY1,639,StatY1);
 FillR(3,StatY1+3,462,ScrH-4,7);
 Frame3D(3,StatY1+3,462,ScrH-4,False);
 FillR(466,StatY1+3,636,ScrH-4,7);
 Frame3D(466,StatY1+3,636,ScrH-4,False);
 Txt(8,StatY1+6,Copy(StatMsg,1,56),0);
 s:=Copy(HovTxt,1,20);
 Txt(632-Length(s)*8,StatY1+6,s,1);
 MShow;
End;

Procedure Msg(s:String);Begin
 StatMsg:=Copy(s,1,80);
 DrawStatus;
End;

Procedure DrawAll;Begin
 MHide;
 FillR(0,0,ScrW-1,ScrH-1,7);
 DrawMap;
 DrawLeft;
 DrawRight;
 DrawToolbar;
 DrawTimeline;
 DrawStatus;
 MShow;
End;

Procedure FrameChanged;Begin
 ComputeMax;
 DrawMap;
 DrawLeft;
 DrawRight;
 DrawTimeline;
End;

Procedure SetFrame(n:Integer);Begin
 If NF=0Then Exit;
 If n<0Then n:=0;
 If n>=NF Then n:=NF-1;
 If n<>Cur Then Begin
  Cur:=n;
  FrameChanged;
 End;
End;

{ ---------------------------------------------------------------------------
  Fenetre de PM : recopie de l'image
  --------------------------------------------------------------------------- }

{ recopie d'une zone de l'image (coordonnees du haut) dans la fenetre }
Procedure BlitRows(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > ScrW - 1 Then X2 := ScrW - 1;
 If Y2 > ScrH - 1 Then Y2 := ScrH - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 P[0] := X1; P[1] := ScrH - 1 - Y2; P[2] := X2 + 1; P[3] := ScrH - Y1;
 P[4] := X1; P[5] := ScrH - 1 - Y2; P[6] := X2 + 1; P[7] := ScrH - Y1;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ la fenetre peut-elle etre dessinee hors de WM_PAINT ? PM ne decoupe pas
  le dessin autour des menus et des boites qui la recouvrent : rien n'est
  montre quand un menu ou une boite est ouvert ou que la fenetre n'est
  pas active (tout est remontre ensuite) }
Function CanShow : Boolean;
Var Cap : LongInt;
Begin
 CanShow := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If InDlg > 0 Then Exit;
 Cap := WinQueryCapture(HWND_DESKTOP);
 If MenuUp <> 0 Then
 Begin
  If Cap = 0 Then
  Begin
   Inc(MenuStale);
   If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If MenuUp <> 0 Then Exit;
 End;
 If (Cap <> 0) And (Cap <> OsClient) Then Exit;
 If WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame Then Exit;
 CanShow := True;
End;

{ montrer ce qui a change dans l'image (tout si Pending) }
Procedure ShowFrame;
Var Hps : LongInt;
Begin
 If Not CanShow Then
 Begin
  If DirtyX2 >= 0 Then Pending := 1;
  DirtyReset;
  Exit;
 End;
 If (Pending = 0) And (DirtyX2 < 0) Then Exit;
 Hps := WinGetPS(OsClient);
 If Hps = 0 Then Exit;
 If Pending <> 0 Then BlitRows(Hps, 0, 0, ScrW - 1, ScrH - 1)
 Else BlitRows(Hps, DirtyX1, DirtyY1, DirtyX2, DirtyY2);
 Pending := 0;
 DirtyReset;
 Dummy := WinReleasePS(Hps);
End;

Procedure SetTitle;
Var S, N : String;
    K : LongInt;
Begin
 If OsFrame = 0 Then Exit;
 N := CurFile;
 K := Length(N);
 While (K > 0) And (N[K] <> '\') And (N[K] <> '/') And (N[K] <> ':') Do Dec(K);
 N := Copy(N, K + 1, 80);
 If N = '' Then S := 'StormView Radar' Else S := 'StormView Radar - ' + N;
 If S = CurTitle Then Exit;
 CurTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ ---------------------------------------------------------------------------
  Boites de dialogue d'OS/2
  ---------------------------------------------------------------------------
  De vraies fenetres de PM (fond gris, controles de PM) : pendant une
  boite, la fenetre principale est desactivee, la minuterie est
  suspendue (l'animation s'arrete comme dans la version DOS) et les
  messages sont distribues par une boucle WinGetMsg. }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee }
 PmTopFr : LongInt;

Procedure DlgEnter;
Begin
 Inc(InDlg);
 If (TimerOn <> 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStopTimer(OsHab, OsClient, 1);
  TimerOn := 0;
 End;
End;

Procedure DlgLeave;
Begin
 If InDlg > 0 Then Dec(InDlg);
 If (InDlg = 0) And (TimerOn = 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
  TimerOn := 1;
 End;
 LastTick := 0;
 Pending := 1;
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 PmBox := 0;
 If TestMode Or (OsClient = 0) Then Exit;
 DlgEnter;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, OsFrame, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
 DlgLeave;
End;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ rectangle plein dans une zone de dessin (Y compte depuis le haut) }
Procedure PmBar(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 Rc[0] := X1; Rc[1] := Hh - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := Hh - Y1;
 Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ cadre de boite de dialogue de zone client W x H, centre sur l'ecran }
Function PmOpenBox(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl := 0;
 Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
 If Fr <> 0 Then
 Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
 End;
 PmOpenBox := Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   PmEnd[Lv] := 2;
   Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
 Fl := Lo16(Mp1); Vk := Hi16(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; K := 0;
 While (K < N) And (K < 250) And (Buf[K] <> 0) Do Begin S := S + Chr(Buf[K]); Inc(K); End;
 CtlText := S;
End;

Function TrimS(S : String) : String;
Begin
 While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
 While (Length(S) > 0) And (S[Length(S)] = ' ') Do Dec(S[0]);
 TrimS := S;
End;

{ --- lignes des boites de texte (DL de la version DOS) --- }

Procedure AddDL(s:String);Begin
 While(Length(s)>74)and(DN<39)do Begin
  DL[DN]:=Copy(s,1,74);
  Inc(DN);
  Delete(s,1,74);
 End;
 If DN<40Then Begin
  DL[DN]:=s;
  Inc(DN);
 End;
End;

{ --- boite de texte (InfoBox de la version DOS) ---
  Ligne '#texte' : titre (bleu fonce) ; ligne '@' + lettre + texte :
  pastille de la couleur du VGA (A = 0 ... P = 15) puis le texte ;
  ligne '|' : la suite va dans une seconde colonne. }

Var
 TdClsDone : Boolean;
 TdSplit, TdColX : LongInt;

Procedure TdLine(Hps, Hh, X, Y : LongInt; S : String);
Var C : LongInt;
Begin
 If (Length(S) > 0) And (S[1] = '#') Then
  PmText(Hps, Hh, X, Y, Copy(S, 2, 90), CLR_DARKBLUE, CLR_PALEGRAY)
 Else If (Length(S) > 1) And (S[1] = '@') Then
 Begin
  C := (Ord(S[2]) - Ord('A')) And 15;
  PmBar(Hps, Hh, X, Y + 3, X + 25, Y + 12, CLR_PMBLACK);
  PmBar(Hps, Hh, X + 1, Y + 4, X + 24, Y + 11, PmOfVga[C]);
  PmText(Hps, Hh, X + 34, Y, Copy(S, 3, 90), CLR_PMBLACK, CLR_PALEGRAY);
 End
 Else PmText(Hps, Hh, X, Y, S, CLR_PMBLACK, CLR_PALEGRAY);
End;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 TdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    If TdSplit < 0 Then
     For K := 0 To DN - 1 Do TdLine(Hps, Rc[3], 16, 12 + K * PmChH, DL[K])
    Else
    Begin
     For K := 0 To TdSplit - 1 Do TdLine(Hps, Rc[3], 16, 12 + K * PmChH, DL[K]);
     For K := TdSplit + 1 To DN - 1 Do TdLine(Hps, Rc[3], TdColX, 12 + (K - TdSplit - 1) * PmChH, DL[K]);
    End;
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
  WM_CHAR : TdProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  TdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function TdWidth(S : String) : LongInt;
Begin
 If (Length(S) > 1) And (S[1] = '@') Then TdWidth := (Length(S) - 2) * PmChW + 34
 Else If (Length(S) > 0) And (S[1] = '#') Then TdWidth := (Length(S) - 1) * PmChW
 Else TdWidth := Length(S) * PmChW;
End;

Procedure InfoBox(ttl:String);
Var W, H, K, W1, W2, N1, N2, Fr, Cl, Bt : LongInt;
Begin
 If (OsClient = 0) Or TestMode Then Exit;
 If Not TdClsDone Then
 Begin
  TdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('STORMTXT'), LongInt(@TdProc), 0, 0);
 End;
 TdSplit := -1;
 For K := 0 To DN - 1 Do If (TdSplit < 0) And (DL[K] = '|') Then TdSplit := K;
 W1 := Length(ttl) * PmChW + 48; W2 := 0;
 If TdSplit < 0 Then
 Begin
  For K := 0 To DN - 1 Do If TdWidth(DL[K]) > W1 Then W1 := TdWidth(DL[K]);
  N1 := DN; N2 := 0;
 End
 Else
 Begin
  For K := 0 To TdSplit - 1 Do If TdWidth(DL[K]) > W1 Then W1 := TdWidth(DL[K]);
  For K := TdSplit + 1 To DN - 1 Do If TdWidth(DL[K]) > W2 Then W2 := TdWidth(DL[K]);
  N1 := TdSplit; N2 := DN - TdSplit - 1;
 End;
 If N2 > N1 Then N1 := N2;
 TdColX := 16 + W1 + 24;
 If TdSplit < 0 Then W := W1 + 32 Else W := W1 + W2 + 56;
 If W < 320 Then W := 320;
 If W > 630 Then W := 630;
 H := N1 * PmChH + 24 + 44;
 If H > 440 Then H := 440;
 DlgEnter;
 Fr := PmOpenBox('STORMTXT', ttl, W, H, Cl);
 If Fr <> 0 Then
 Begin
  Bt := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    (W - 88) Div 2, 10, 88, 26, Cl, HWND_TOP, ID_POK, 0, 0);
  Dummy := PmModal(Fr, Bt);
 End;
 DlgLeave;
End;

{ --- choix dans une liste (ListBox de la version DOS) : liste de PM,
  boutons OK et Annuler ; retourne l'index ou -1 --- }

Var
 LbClsDone : Boolean;
 LbList, LbSel : LongInt;
 LbPrompt : String;

Function LbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 LbProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, LbPrompt, CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   If (Lo16(Mp1) = ID_PLIST) And (Hi16(Mp1) = LN_ENTER) Then
   Begin
    LbSel := WinSendMsg(LbList, LM_QUERYSELECTION, -1, 0);
    If LbSel >= 0 Then PmDone(1);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then
   Begin
    LbSel := WinSendMsg(LbList, LM_QUERYSELECTION, -1, 0);
    PmDone(1);
   End
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR :
   If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
      ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
   Begin
    LbSel := WinSendMsg(LbList, LM_QUERYSELECTION, -1, 0);
    PmDone(1);
    LbProc := 1;
   End
   Else LbProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  LbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function ListBox(ttl,prompt:String):Integer;
Var W, H, K, Lh, Fr, Cl, R : LongInt;
Begin
 ListBox := -1;
 If (OsClient = 0) Or TestMode Or (DN = 0) Then Exit;
 If Not LbClsDone Then
 Begin
  LbClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('STORMLST'), LongInt(@LbProc), 0, 0);
 End;
 LbPrompt := prompt;
 W := Length(prompt) * PmChW + 24;
 For K := 0 To DN - 1 Do If Length(DL[K]) * PmChW + 40 > W Then W := Length(DL[K]) * PmChW + 40;
 If W < 360 Then W := 360;
 If W > 620 Then W := 620;
 K := DN;
 If K < 6 Then K := 6;
 If K > 14 Then K := 14;
 Lh := K * PmChH + 8;
 H := Lh + 32 + 48;
 DlgEnter;
 Fr := PmOpenBox('STORMLST', ttl, W, H, Cl);
 If Fr <> 0 Then
 Begin
  LbList := WinCreateWindow(Cl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
    10, 44, W - 20, Lh, Cl, HWND_TOP, ID_PLIST, 0, 0);
  For K := 0 To DN - 1 Do Dummy := WinSendMsg(LbList, LM_INSERTITEM, -1, OsZ(DL[K]));
  Dummy := WinSendMsg(LbList, LM_SELECTITEM, 0, 1);
  Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    W - 208, 8, 96, 26, Cl, HWND_TOP, ID_POK, 0, 0);
  Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    W - 104, 8, 96, 26, Cl, HWND_TOP, ID_PCANCEL, 0, 0);
  LbSel := -1;
  R := PmModal(Fr, LbList);
  If (R = 1) And (LbSel >= 0) And (LbSel < DN) Then ListBox := LbSel;
 End;
 DlgLeave;
End;

{ --- boite Ouvrir / Enregistrer ---
  Champ du nom, repertoire courant, liste des repertoires (a gauche),
  liste des fichiers du masque avec leur taille (a droite), case Tous
  les fichiers (*.*), boutons Ouvrir (ou Enregistrer) et Annuler.
  Double clic (ou Entree) sur un repertoire : on y entre ; sur un
  fichier : il est choisi. Un nom avec * ou ? change le masque. }

Const
 FD_MAXENT = 256;

Var
 FdFr, FdCl, FdEf, FdLbD, FdLbF, FdPath, FdChk : LongInt;
 FdDir, FdMask, FdRes : String;
 FdShowAll, FdClsDone : Boolean;
 FdNDirs, FdNFiles : LongInt;
 FdDirs, FdFiles : Array[0..FD_MAXENT - 1] Of String[64];
 FdSizes : Array[0..FD_MAXENT - 1] Of LongInt;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch1(N, M: String): Boolean;
Var I, J, SI, SJ: LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
  Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
  Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
  Else Begin FdMatch1 := False; Exit; End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch1 := J > Length(M);
End;

{ masques separes par ; }
Function FdMaskOk(N: String): Boolean;
Var M, P : String; K : LongInt;
Begin
 FdMaskOk := True;
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then Exit;
 M := FdMask;
 While M <> '' Do
 Begin
  K := Pos(';', M);
  If K = 0 Then Begin P := M; M := ''; End
  Else Begin P := Copy(M, 1, K - 1); Delete(M, 1, K); End;
  P := TrimS(P);
  If (P <> '') And FdMatch1(N, P) Then Exit;
 End;
 FdMaskOk := False;
End;

{ tri par insertion (ordre alphabetique) }
Procedure FdSortLists;
Var I, J, Ts: LongInt; T: String[64];
Begin
 For I := 1 To FdNDirs - 1 Do Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR: SearchRec; N, S, Z: String; K: LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then Begin
   If (SR.Attr And Directory) <> 0 Then Begin
    If FdNDirs < FD_MAXENT Then Begin FdDirs[FdNDirs] := N; Inc(FdNDirs); End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then Begin
    If FdNFiles < FD_MAXENT Then Begin
     FdFiles[FdNFiles] := N; FdSizes[FdNFiles] := SR.Size; Inc(FdNFiles);
    End;
   End;
  End;
  FindNext(SR);
 End;
 FdSortLists;
 Dummy := WinSendMsg(FdLbD, LM_DELETEALL, 0, 0);
 Dummy := WinSendMsg(FdLbF, LM_DELETEALL, 0, 0);
 If Length(FdDir) > 3 Then Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
 For K := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[K] + ']'));
 For K := 0 To FdNFiles - 1 Do Begin
  S := FdFiles[K];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[K]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 If FdShowAll Then S := '*.*' Else S := FdMask;
 Dummy := WinSetWindowText(FdPath, OsZ(FdDir + S));
End;

Procedure FdEnter(D: String);
Var K: LongInt;
Begin
 If D = '..' Then Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdDir := Copy(FdDir, 1, K);
 End Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec; K: LongInt;
Begin
 FdChoose := False;
 S := TrimS(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then Begin
  FdEnter(Copy(S, 2, Length(S) - 2)); Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Begin
  FdMask := S; FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill; Exit;
 End;
 For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then Begin FdDir := S; FdFill; Exit; End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Begin
  FdDir := S + '\'; FdFill; Exit;
 End;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 56, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 80, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 200, 80, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   Begin
    If Lo16(Mp1) = ID_FDIRS Then Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then Begin
      If Length(FdDir) > 3 Then Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then Begin
      If Hi16(Mp1) = LN_ENTER Then Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
       ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ boite Ouvrir (Save = False) ou Enregistrer (Save = True) : FN recoit
  le nom complet choisi ; en entree, FN est le nom propose }
Function FileDialog(Const Title: String; Save: Boolean; Var FN: String): Boolean;
Var W, H, K, R: LongInt; S: String;
Begin
 FileDialog := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If Not FdClsDone Then Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('STORMOPN'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then Begin
  GetDir(0, FdDir);
  If IOResult <> 0 Then FdDir := 'C:\';
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 FdMask := '*.SVR;*.ASC;*.LST';
 If Save Then FdMask := '*.SVR';
 W := 464; H := 318;
 DlgEnter;
 FdFr := PmOpenBox('STORMOPN', Title, W, H, FdCl);
 If FdFr = 0 Then Begin DlgLeave; Exit; End;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 K := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@K));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@K));
 If FdShowAll Then Dummy := WinSendMsg(FdChk, BM_SETCHECK, 1, 0);
 If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 208, 8, 96, 26, FdCl, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 104, 8, 96, 26, FdCl, HWND_TOP, ID_PCANCEL, 0, 0);
 FdFill;
 S := '';
 If Save Then S := FN
 Else If FdNFiles > 0 Then
 Begin
  S := FdFiles[0];
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
 End;
 If S <> '' Then
 Begin
  Dummy := WinSetWindowText(FdEf, OsZ(S));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(S) Shl 16, 0);
 End;
 FdRes := '';
 R := PmModal(FdFr, FdEf);
 DlgLeave;
 If (R = 1) And (FdRes <> '') Then Begin
  FN := FdRes;
  FileDialog := True;
 End;
End;
{ ---------------------------------------------------------------------------
  Suivi de cellule, mesure, export
  --------------------------------------------------------------------------- }

Procedure TrackExtend(dir:Integer);
Var
 f,f2,k:Integer;
 px0,py0,vx,vy,qx,qy,dt,d,lim,maxkm:Real;
 have:Boolean;
Begin
 maxkm:=110*StepMin/60+25;
 f:=Cur;
 px0:=TrX[Cur];py0:=TrY[Cur];
 vx:=0;vy:=0;have:=False;
 While True do Begin
  f2:=f+dir;
  If(f2<0)or(f2>=NF)Then Break;
  dt:=Frames[f2].tm-Frames[f].tm;
  qx:=px0+vx*dt;qy:=py0+vy*dt;
  If have Then lim:=0.5*maxkm+10 Else lim:=maxkm;
  k:=NearCell(f2,qx,qy,d);
  If(k<0)or(d>lim)Then Break;
  vx:=(Cl[f2,k].x-px0)/dt;
  vy:=(Cl[f2,k].y-py0)/dt;
  have:=True;
  px0:=Cl[f2,k].x;py0:=Cl[f2,k].y;
  TrX[f2]:=px0;TrY[f2]:=py0;TrOk[f2]:=True;
  f:=f2;
 End;
End;

Procedure DoTrack(lo,la:Real);
Var
 k,f,f0,f1:Integer;
 d,hrs:Real;
Begin
 k:=NearCell(Cur,lo,la,d);
 If(k<0)or(d>60+StepMin/2)Then Begin
  Msg('Aucune cellule orageuse (>= 40 dBZ) a cet endroit.');
  Exit;
 End;
 FillChar(TrOk,SizeOf(TrOk),0);
 TrX[Cur]:=Cl[Cur,k].x;TrY[Cur]:=Cl[Cur,k].y;TrOk[Cur]:=True;
 TrMx:=Cl[Cur,k].mx*2;
 TrackExtend(1);
 TrackExtend(-1);
 f0:=-1;f1:=-1;
 For f:=0 to NF-1do If TrOk[f]Then Begin
  If f0<0Then f0:=f;
  f1:=f;
 End;
 TrSpd:=0;TrDir:=0;
 If f1>f0 Then Begin
  hrs:=(Frames[f1].tm-Frames[f0].tm)/60;
  TrSpd:=DistKm(TrX[f0],TrY[f0],TrX[f1],TrY[f1])/hrs;
  TrDir:=BearingDeg(TrX[f0],TrY[f0],TrX[f1],TrY[f1]);
  Msg('Cellule suivie sur '+IntStr(f1-f0+1)+' images : '+IntStr(Round(TrSpd))+' km/h vers '+Compass(TrDir));
 End
  Else Msg('Cellule trouvee, mais non retrouvee dans les autres images.');
 TrOn:=True;
End;

Procedure WriteHead(Var f:Text);Begin
 WriteLn(f,'; StormView Radar - sequence meteorologique (STORMVIEW.PAS)');
 WriteLn(f,'STORMVIEW 1');
 WriteLn(f,'SOURCE ',Src[SrcIdx].nm);
 WriteLn(f,'TITRE ',Title);
 WriteLn(f,'PRODUIT ',ProdName);
 WriteLn(f,'BOITE ',RStr(BLon0,4),' ',RStr(BLat0,4),' ',RStr(BLon1,4),' ',RStr(BLat1,4));
 WriteLn(f,'GRILLE ',GCols,' ',GRows);
 WriteLn(f,'PAS ',StepMin);
End;

Procedure WriteTail(Var f:Text);
Var
 i,j:Integer;
Begin
 For i:=0 to NL-1do WriteLn(f,'LIEU ',Lx[i].nm,' ',RStr(Lx[i].x,3),' ',RStr(Lx[i].y,3));
 For i:=0 to NS-1do WriteLn(f,'STATION ',Sta[i].id,' ',RStr(Sta[i].x,3),' ',RStr(Sta[i].y,3),' ',
                  RStr(Sta[i].t,1),' ',Sta[i].dr,' ',Sta[i].v,' ',Sta[i].r,' ',Sta[i].p);
 For i:=0 to NA-1do Begin
  WriteLn(f,'ALERTE ',Kinds[Al[i].kind].cd,' ',TimeStr(Al[i].t0),' ',TimeStr(Al[i].t1),' ',Al[i].ti);
  Write(f,'POLY');
  For j:=0 to Al[i].n-1do Write(f,' ',RStr(Al[i].px[j],3),' ',RStr(Al[i].py[j],3));
  WriteLn(f);
  If Al[i].tx<>''Then WriteLn(f,'DETAIL ',Al[i].tx);
 End;
 For i:=0 to NK-1do WriteLn(f,'FOUDRE ',TimeStr(Stk[i].t),' ',RStr(Stk[i].x,3),' ',RStr(Stk[i].y,3));
End;

Function WriteSVR(fn:String):Boolean;
Var
 f:Text;
 i,r,c:Integer;
 s:String;
Begin
 WriteSVR:=False;
 Assign(f,fn);
 {$I-}
 Rewrite(f);
 {$I+}
 If IOResult<>0Then Begin
  LastErr:='Impossible de creer : '+fn;
  Exit;
 End;
 WriteHead(f);
 WriteTail(f);
 For i:=0 to NF-1do Begin
  WriteLn(f,'TRAME ',TimeStr(Frames[i].tm));
  For r:=0 to GRows-1do Begin
   s:='';
   For c:=0 to GCols-1do s:=s+LvChar(Frames[i].g^[r,c]);
   WriteLn(f,s);
  End;
 End;
 Close(f);
 WriteSVR:=True;
End;
{ ---------------------------------------------------------------------------
  Ouverture de fichiers et echantillons
  --------------------------------------------------------------------------- }

Function FileOk(fn:String):Boolean;
Var
 f:File;
Begin
 Assign(f,fn);
 {$I-}
 Reset(f);
 {$I+}
 If IOResult=0Then Begin
  Close(f);
  FileOk:=True;
 End
  Else FileOk:=False;
End;

Function PeekInfo(fn:String):String;
Var
 f:Text;
 ln,cmd,s1,t1,e:String;
 i:Integer;
Begin
 e:=UpStr(Copy(fn,Length(fn)-3,4));
 If e='.ASC'Then Begin
  PeekInfo:='ASC   Grille ESRI ASCII';
  Exit;
 End;
 s1:='';t1:='';
 Assign(f,fn);
 {$I-}
 Reset(f);
 {$I+}
 If IOResult<>0Then Begin
  PeekInfo:='';
  Exit;
 End;
 For i:=1 to 16do If Not Eof(f)Then Begin
  ReadLn(f,ln);
  ln:=CleanLine(ln);
  cmd:=UpStr(Tok(ln));
  If cmd='SOURCE'Then s1:=UpStr(Tok(ln))
   Else If cmd='TITRE'Then t1:=ln;
 End;
 Close(f);
 While Length(s1)<11do s1:=s1+' ';
 PeekInfo:=Copy(s1+t1,1,58);
End;

Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\STORMVW';
End;

Procedure ListSamples;
Const
 Pats:Array[0..2] of String[6]=('*.SVR','*.ASC','*.LST');
Var
 sr:SearchRec;
 k,i,j:Integer;
 t:String[40];
 u:String[78];
Begin
 DN:=0;
 For k:=0 to 2do Begin
  FindFirst(SmpDir+DirSep+Pats[k],AnyFile,sr);
  While(DosError=0)and(DN<30)do Begin
   If(sr.Attr And Directory)=0Then Begin
    SmpName[DN]:=sr.Name;
    DL[DN]:=Copy(sr.Name+'                ',1,16)+PeekInfo(SmpDir+DirSep+sr.Name);
    Inc(DN);
   End;
   FindNext(sr);
  End;
  {$IFDEF FPC}
  FindClose(sr);
  {$ENDIF}
 End;
 For i:=1 to DN-1do Begin
  j:=i;
  While(j>0)and(SmpName[j-1]>SmpName[j])do Begin
   t:=SmpName[j];SmpName[j]:=SmpName[j-1];SmpName[j-1]:=t;
   u:=DL[j];DL[j]:=DL[j-1];DL[j-1]:=u;
   Dec(j);
  End;
 End;
End;

Function LoadNew(fn:String):Boolean;Begin
 LoadNew:=False;
 If Not FileOk(fn)Then Begin
  LastErr:='Fichier introuvable : '+fn;
  Exit;
 End;
 ResetData;
 If LoadAny(fn)and(NF>0)Then Begin
  FinishLoad;
  CurFile:=Copy(fn,1,64);
  LoadNew:=True;
 End
  Else Begin
  If(NF=0)and(LastErr='')Then LastErr:='Aucune image dans '+fn;
  FinishLoad;
 End;
End;

Procedure OpenFile;
Var
 s:String;
Begin
 s:='';
 If FileDialog('Ouvrir une s'#130'quence radar',False,s)Then Begin
  LastErr:='';
  If LoadNew(s)Then Begin
   DrawAll;
   Msg('Fichier charg'#130' : '+s);
  End
   Else Begin
   DrawAll;
   Msg(LastErr);
  End;
 End;
End;

Procedure OpenSample;
Var
 k:Integer;
Begin
 ListSamples;
 If DN=0Then Begin
  DN:=0;
  AddDL('Aucun fichier .SVR, .ASC ou .LST dans le dossier '+SmpDir);
  InfoBox(#144'chantillons');
  Exit;
 End;
 k:=ListBox(#144'chantillons','Fichiers d''exemple du dossier '+SmpDir+' :');
 If k>=0Then Begin
  LastErr:='';
  If LoadNew(SmpDir+DirSep+SmpName[k])Then Begin
   DrawAll;
   Msg(#144'chantillon charg'#130' : '+SmpName[k]);
  End
   Else Begin
   DrawAll;
   Msg(LastErr);
  End;
 End;
End;

Procedure ExportFile;
Var
 s:String;
 i:Integer;
 HasExt:Boolean;
Begin
 If NF=0Then Begin
  Msg('Aucune s'#130'quence '#133' exporter.');
  Exit;
 End;
 s:='EXPORT.SVR';
 If FileDialog('Exporter la s'#130'quence (.SVR)',True,s)Then Begin
  HasExt:=False;
  For i:=Length(s)downto 1do If s[i]='.'Then HasExt:=True Else If s[i]=DirSep Then Break;
  If Not HasExt Then s:=s+'.SVR';
  If WriteSVR(s)Then Msg('S'#130'quence export'#130'e : '+s) Else Msg(LastErr);
 End;
End;
{ ---------------------------------------------------------------------------
  Textes d'aide
  --------------------------------------------------------------------------- }

Procedure ShowHelp;Begin
 DN:=0;
 AddDL('#Souris');
 AddDL('Glisser sur la carte : d'#130'placer la vue');
 AddDL('Clic sur une alerte : afficher ses d'#130'tails');
 AddDL('Clic sur un lieu (liste) : centrer la carte');
 AddDL('Clic sur la ligne du temps : choisir l''image');
 AddDL('Bouton 2 sur la carte : menu contextuel');
 AddDL('Bouton 2 ailleurs : annuler l''outil');
 AddDL('Boutons + et - de la carte : zoom');
 AddDL('');
 AddDL('#Menus');
 AddDL('Fichier, Source, Couches, Animation,');
 AddDL('Outils et Aide ; le bouton Couches de');
 AddDL('la barre d''outils ouvre le menu des couches.');
 AddDL('|');
 AddDL('#Clavier');
 AddDL('Espace   Lecture / pause');
 AddDL('PgPr'#130'c/PgSuiv, < >  Image - / +');
 AddDL('D'#130'but/Fin  Premi'#138're / derni'#138're');
 AddDL('Fl'#138'ches  D'#130'placer      + -  Zoom');
 AddDL('R Radar   F Foudre   A Alertes');
 AddDL('S Stations  V Villes  G Grille');
 AddDL('K Contours  C Cellules');
 AddDL('M Mesure  T Suivi  L Lieu suivant');
 AddDL('Z Ajuster  O Ouvrir  P '#144'chantillons');
 AddDL('E Exporter  I Informations');
 AddDL('F1 Aide  '#144'chap. Annuler  Q Quitter');
 InfoBox('Aide et raccourcis');
End;

{ accents (page de code 850) des libelles de la legende : les textes
  du tampon d'image restent en ASCII (police 8 x 8 sans accents) }
Function FrAcc(s:String):String;
Const
 NW=9;
 Mo:Array[1..NW] of String[12]=('Tres','Moderee','Extreme','grele','eclair',
   'speciale','Tempete','meteo','abondante');
 Ac:Array[1..NW] of String[12]=('Tr'#138's','Mod'#130'r'#130'e','Extr'#136'me','gr'#136'le',#130'clair',
   'sp'#130'ciale','Temp'#136'te','m'#130't'#130'o','abondante');
Var
 i,k:Integer;
Begin
 For i:=1 to NW do Begin
  k:=Pos(Mo[i],s);
  If k>0Then s:=Copy(s,1,k-1)+Ac[i]+Copy(s,k+Length(Mo[i]),255);
 End;
 FrAcc:=s;
End;

Procedure ShowLegend;
Var
 i:Integer;
Begin
 DN:=0;
 AddDL('#R'#130'flectivit'#130' radar (dBZ)');
 For i:=0 to 10do Begin
  If i<10Then AddDL('@'+Chr(65+(LegCol[i] And 15))+IntStr(LegDbz[i])+' '#133' '+IntStr(LegDbz[i+1]-1)+' : '+FrAcc(IntensText(LegDbz[i])))
   Else AddDL('@'+Chr(65+(LegCol[i] And 15))+IntStr(LegDbz[i])+' et plus : '+FrAcc(IntensText(LegDbz[i])));
 End;
 AddDL('|');
 AddDL('#Alertes (contour '#130'pais)');
 For i:=0 to NbKind-1do AddDL('@'+Chr(65+(Kinds[i].col And 15))+Kinds[i].cd+'  '+FrAcc(Kinds[i].nom));
 InfoBox('L'#130'gende');
End;

Procedure ShowFormats;Begin
 DN:=0;
 AddDL('#Fichier .SVR (texte, une instruction par ligne)');
 AddDL(' SOURCE nom | TITRE texte | PRODUIT texte | PAS minutes');
 AddDL(' BOITE lonmin latmin lonmax latmax | GRILLE colonnes lignes');
 AddDL(' LIEU nom lon lat | STATION id lon lat tC dir kmh raf hPa');
 AddDL(' FOUDRE hh:mm lon lat');
 AddDL(' ALERTE type hh:mm hh:mm titre / POLY lon lat ... / DETAIL texte');
 AddDL(' TRAME hh:mm puis une ligne par rangee (0-9,A-Z = 2 dBZ/niveau)');
 AddDL(' RADAR id lon lat portee_km + RADIAUX n portes : balayage polaire');
 AddDL('');
 AddDL('#Fichiers .ASC et .LST');
 AddDL('Fichier .ASC : grille ESRI ASCII (gdal_translate -of AAIGrid),');
 AddDL(' une image par fichier. Fichier .LST : liste de fichiers .ASC');
 AddDL(' (options SOURCE, PAS, HEURE, MMH, TITRE).');
 AddDL('');
 AddDL('Types d''alertes : TOR FFW SVR SMW WSW HWW FLW RFW EHW VEI');
 InfoBox('Formats de fichiers');
End;

Procedure ShowAbout;Begin
 DN:=0;
 AddDL('#StormView Radar pour OS2-Zero, version 1.00');
 AddDL('');
 AddDL('Projet METEOPOLIS - Sylvain Maltais');
 AddDL('https://www.gladir.com/meteopolis');
 AddDL('Port'#130' sur Presentation Manager pour OS2-Zero.');
 AddDL('');
 AddDL('Visualisation radar anim'#130'e, alertes, foudre,');
 AddDL('stations, suivi de cellules et mesures.');
 AddDL('Profils de sources : MRMS, NEXRAD, nowCOAST,');
 AddDL('HRRR, RainViewer et ECCC GeoMet.');
 AddDL('');
 AddDL('Licence MIT.');
 InfoBox(#133' propos de StormView');
End;

Procedure ShowSource(url:Boolean);
Var
 s:TSrcInfo;
Begin
 s:=Src[SrcIdx];
 DN:=0;
 AddDL(s.nom);
 AddDL('');
 AddDL('Produit     : '+s.prod);
 AddDL('Resolution  : '+s.res+'   Pas typique : '+IntStr(s.pas)+' min');
 AddDL('Conversion  : '+s.fmt);
 AddDL('Adresse     :');
 AddDL(s.url);
 AddDL('');
 AddDL('Ce programme ne fait aucun acces reseau : telechargez les');
 AddDL('donnees (curl, wget), convertissez-les en .ASC ou .SVR,');
 AddDL('puis ouvrez-les avec Fichier > Ouvrir.');
 If url Then InfoBox('Adresse de la source') Else InfoBox('Informations sur la source');
End;
Procedure ShowSeqInfo;
Var
 i,nc:Integer;
Begin
 DN:=0;
 If NF=0Then Begin
  AddDL('Aucune s'#130'quence charg'#130'e.');
  AddDL('');
  AddDL('Utilisez Fichier > Ouvrir... ou Fichier > '#144'chantillons...');
  InfoBox('Informations sur la s'#130'quence');
  Exit;
 End;
 nc:=0;
 For i:=0 to NF-1do Inc(nc,CN[i]);
 AddDL('#Fichier');
 AddDL(Copy(CurFile,1,44));
 AddDL('');
 AddDL('#Source et produit');
 AddDL(Copy(Src[SrcIdx].nom,1,44));
 AddDL(Copy(ProdName,1,44));
 AddDL(Copy(Title,1,44));
 AddDL('');
 AddDL('#Grille');
 AddDL(IntStr(GCols)+' colonnes x '+IntStr(GRows)+' lignes');
 AddDL('Ouest '+RStr(BLon0,2)+'   Est  '+RStr(BLon1,2));
 AddDL('Sud   '+RStr(BLat0,2)+'   Nord '+RStr(BLat1,2));
 AddDL('Largeur : '+IntStr(Round(DistKm(BLon0,(BLat0+BLat1)/2,BLon1,(BLat0+BLat1)/2)))+' km');
 AddDL('Hauteur : '+IntStr(Round(DistKm(BLon0,BLat0,BLon0,BLat1)))+' km');
 AddDL('|');
 AddDL('#Animation');
 AddDL('Images : '+IntStr(NF)+'   pas : '+IntStr(StepMin)+' min');
 AddDL('Premi'#138're : '+Copy(FrameLbl(0),1,24));
 AddDL('Derni'#138're : '+Copy(FrameLbl(NF-1),1,24));
 AddDL('Image courante : '+IntStr(Cur+1));
 AddDL('');
 AddDL('#Contenu');
 AddDL('Alertes        : '+IntStr(NA));
 AddDL('Stations       : '+IntStr(NS));
 AddDL('Impacts foudre : '+IntStr(NK));
 AddDL('Lieux          : '+IntStr(NL));
 AddDL('Cellules       : '+IntStr(nc));
 AddDL('Maximum        : '+IntStr(MaxDbz)+' dBZ');
 AddDL('Intensit'#130'      : '+FrAcc(IntensText(MaxDbz)));
 InfoBox('Informations sur la s'#130'quence');
End;
{ ---------------------------------------------------------------------------
  Commandes
  --------------------------------------------------------------------------- }

Procedure ZoomBy(f:Real);Begin
 VScale:=VScale*f;
 If VScale<3Then VScale:=3;
 If VScale>4000Then VScale:=4000;
 DrawMap;
End;

Procedure CenterOn(lo,la:Real);Begin
 VLon:=lo;VLat:=la;
 CosV:=Cos(VLat*Pi/180);
 DrawMap;
End;

Procedure ClearTools;Begin
 Tool:=0;
 MeasN:=0;
 TrOn:=False;
 SelAl:=-1;
End;

Procedure SetPlay(p:Boolean);Begin
 Playing:=p;
 If Playing and(Cur>=NF-1)Then Cur:=0;
 If Playing Then FrameChanged Else DrawTimeline;
End;

Procedure DoCmd(id:Integer);Begin
 Case id of
  101:OpenFile;
  102:OpenSample;
  103:ExportFile;
  109:If OsClient<>0Then Dummy:=WinPostMsg(OsClient,WM_CLOSE,0,0);
  CM_SEQINFO:ShowSeqInfo;
  CM_NEXTLIEU:If NL>0Then Begin
   SelL:=(SelL+1)Mod NL;
   CenterOn(Lx[SelL].x,Lx[SelL].y);
   DrawLeft;DrawRight;
   Msg('Lieu : '+Lx[SelL].nm);
  End;
  CM_CENTERHERE:CenterOn(UnX(PopX-MapX1),UnY(PopY-MapY1));
  CM_CANCEL:If(Tool<>0)or TrOn or(MeasN>0)or(SelAl>=0)Then Begin
   ClearTools;
   DrawAll;
  End;
  201..206:Begin
   SrcIdx:=id-201;
   If NF>0Then Begin
    ProdName:=Src[SrcIdx].prod;
   End;
   DrawAll;
   Msg('Profil de source : '+Src[SrcIdx].nom);
  End;
  210:ShowSource(False);
  211:ShowSource(True);
  301:Begin LRadar:=Not LRadar;DrawMap;End;
  302:Begin LFoudre:=Not LFoudre;DrawMap;End;
  303:Begin LAlert:=Not LAlert;DrawMap;End;
  304:Begin LStation:=Not LStation;DrawMap;End;
  305:Begin LVille:=Not LVille;DrawMap;End;
  306:Begin LGrille:=Not LGrille;DrawMap;End;
  307:Begin LCoast:=Not LCoast;DrawMap;End;
  308:Begin LCell:=Not LCell;DrawMap;End;
  311:Begin MinLv:=5;DrawMap;End;
  312:Begin MinLv:=10;DrawMap;End;
  313:Begin MinLv:=15;DrawMap;End;
  314:Begin MinLv:=20;DrawMap;End;
  401:SetPlay(Not Playing);
  402:Begin SetPlay(False);SetFrame(Cur-1);End;
  403:Begin SetPlay(False);SetFrame(Cur+1);End;
  404:Begin SetPlay(False);SetFrame(0);End;
  405:Begin SetPlay(False);SetFrame(NF-1);End;
  406:Begin
   AnimMs:=IMax(100,AnimMs-150);
   Msg('Delai entre images : '+IntStr(AnimMs)+' ms');
  End;
  407:Begin
   AnimMs:=IMin(3000,AnimMs+150);
   Msg('Delai entre images : '+IntStr(AnimMs)+' ms');
  End;
  408:Looping:=Not Looping;
  501:Begin
   If Tool=1Then Tool:=0 Else Tool:=1;
   MeasN:=0;
   DrawAll;
   If Tool=1Then Msg('Mesure : cliquez deux points sur la carte.');
  End;
  502:Begin
   If Tool=2Then Tool:=0 Else Tool:=2;
   DrawAll;
   If Tool=2Then Msg('Suivi : cliquez sur une cellule orageuse (>= 40 dBZ).');
  End;
  503:ZoomBy(1.5);
  504:ZoomBy(1/1.5);
  505:Begin FitView;DrawMap;End;
  506:If NL>0Then CenterOn(Lx[SelL].x,Lx[SelL].y);
  507:Begin ClearTools;DrawAll;End;
  601:ShowHelp;
  602:ShowLegend;
  603:ShowFormats;
  604:ShowAbout;
 End;
End;
{ ---------------------------------------------------------------------------
  Gestion des evenements souris et clavier
  --------------------------------------------------------------------------- }

Procedure MapClick(x,y:Integer);
Var
 lo,la:Real;
 i,a:Integer;
Begin
 lo:=UnX(x-MapX1);la:=UnY(y-MapY1);
 Case Tool of
  1:Begin
   If MeasN>=2Then MeasN:=0;
   MeasX[MeasN]:=lo;MeasY[MeasN]:=la;
   Inc(MeasN);
   DrawMap;
   DrawRight;
   If MeasN=2Then Msg('Distance : '+RStr(DistKm(MeasX[0],MeasY[0],MeasX[1],MeasY[1]),1)+' km')
    Else Msg('Mesure : cliquez le second point.');
  End;
  2:Begin
   DoTrack(lo,la);
   DrawMap;
   DrawRight;
  End;
  Else Begin
   For i:=0 to NL-1do If(Abs(PX(Lx[i].x)-(x-MapX1))<8)and(Abs(PY(Lx[i].y)-(y-MapY1))<8)Then Begin
    SelL:=i;
    DrawMap;DrawLeft;DrawRight;
    Msg('Lieu : '+Lx[i].nm);
    Exit;
   End;
   a:=-1;
   If LAlert Then a:=AlertAt(lo,la);
   If a<>SelAl Then Begin
    SelAl:=a;
    DrawMap;
    DrawRight;
    If a>=0Then Msg(Kinds[Al[a].kind].nom+' : '+Al[a].ti);
   End;
  End;
 End;
End;

Procedure PopupAt(Kind, X, Y : LongInt); Forward;

Procedure ToolbarClick(x:Integer);
Var
 i:Integer;
Begin
 For i:=0 to 5do If(x>=BtnX[i])and(x<=BtnX[i]+BtnW[i])Then Case i of
  0:DoCmd(301);
  1:DoCmd(302);
  2:DoCmd(303);
  3:PopupAt(0,BtnX[3],ToolY2+1);
  4:DoCmd(501);
  5:DoCmd(502);
 End;
 DrawToolbar;
End;

Procedure TimelineClick(x,y:Integer);
Var
 i,b,best:Integer;
Begin
 If x<146Then Begin
  b:=(x-4)div 28;
  Case b of
   0:DoCmd(404);
   1:DoCmd(402);
   2:DoCmd(401);
   3:DoCmd(403);
   4:DoCmd(405);
  End;
 End
  Else
 If(x>=140)and(x<=474)and(NF>0)Then Begin
  best:=0;
  For i:=0 to NF-1do If Abs(TlX(i)-x)<Abs(TlX(best)-x)Then best:=i;
  SetPlay(False);
  SetFrame(best);
  TlDrag:=True;
 End;
End;

Procedure LeftClick(x,y:Integer);
Var
 i:Integer;
Begin
 For i:=0 to NL-1do If InRect(x,y,2,PanY1+14+i*14,LeftX2-2,PanY1+26+i*14)Then Begin
  SelL:=i;
  CenterOn(Lx[i].x,Lx[i].y);
  DrawLeft;
  DrawRight;
  Msg('Lieu : '+Lx[i].nm+'  ('+RStr(Lx[i].y,2)+', '+RStr(Lx[i].x,2)+')');
 End;
End;

Procedure RightClick(x,y:Integer);
Var
 i:Integer;
Begin
 If(SelAl>=0)Then Begin
  If InRect(x,y,RightX1+5,RBackY,RightX1+85,RBackY+12)Then Begin
   SelAl:=-1;
   DrawMap;DrawRight;
  End;
 End
  Else
 For i:=0 to RAlN-1do If(y>=RAlY[i]-1)and(y<=RAlY[i]+9)Then Begin
  SelAl:=RAlI[i];
  DrawMap;DrawRight;
  Msg(Kinds[Al[SelAl].kind].nom+' : '+Al[SelAl].ti);
  Exit;
 End;
End;

Procedure OnPress(x,y:Integer);
Var
 i:Integer;
Begin
 If InRect(x,y,0,ToolY1,639,ToolY2)Then ToolbarClick(x)
 Else If InRect(x,y,0,TimeY1,639,TimeY2)Then TimelineClick(x,y)
 Else If InRect(x,y,0,PanY1,LeftX2,PanY2)Then LeftClick(x,y)
 Else If InRect(x,y,RightX1,PanY1,639,PanY2)Then RightClick(x,y)
 Else If InRect(x,y,MapX1,MapY1,MapX2,MapY2)Then Begin
  If InRect(x-MapX1,y-MapY1,MapW-28,6,MapW-6,28)Then ZoomBy(1.5) Else
  If InRect(x-MapX1,y-MapY1,MapW-28,32,MapW-6,54)Then ZoomBy(1/1.5)
   Else Begin
   DragOn:=True;DragMoved:=False;
   DragSX:=x;DragSY:=y;LastMX:=x;LastMY:=y;
   DragLon:=VLon;DragLat:=VLat;
  End;
 End;
End;

Procedure OnDrag(x,y:LongInt);Begin
 If TlDrag Then Begin
  If NF>0Then SetFrame(Round((x-150)*(NF-1)/(468-150)));
  Exit;
 End;
 If Not DragOn Then Exit;
 If(Abs(x-DragSX)>3)or(Abs(y-DragSY)>3)or DragMoved Then Begin
  If(Abs(x-LastMX)>=3)or(Abs(y-LastMY)>=3)Then Begin
   DragMoved:=True;
   VLon:=DragLon-(x-DragSX)/(VScale*CosV);
   VLat:=DragLat+(y-DragSY)/VScale;
   LastMX:=x;LastMY:=y;
   DrawMap;
  End;
 End;
End;

Procedure OnRelease(x,y:LongInt);Begin
 TlDrag:=False;
 If DragOn Then Begin
  DragOn:=False;
  If Not DragMoved Then MapClick(x,y)
   Else Begin
   CosV:=Cos(VLat*Pi/180);
   DrawMap;
  End;
 End;
End;

Procedure Hover(x,y:LongInt);
Var
 m,i:Integer;
 lo,la:Real;
 d:Integer;
Begin
 If InRect(x,y,MapX1,MapY1,MapX2,MapY2)Then Begin
  lo:=UnX(x-MapX1);la:=UnY(y-MapY1);
  HovTxt:=RStr(la,2)+','+RStr(lo,2);
  d:=DbzAt(lo,la);
  If d>=0Then HovTxt:=HovTxt+' '+IntStr(d)+'dBZ';
 End
  Else HovTxt:='';
 DrawStatus;
End;

Procedure NextLieu;Begin
 If NL=0Then Exit;
 SelL:=(SelL+1)Mod NL;
 CenterOn(Lx[SelL].x,Lx[SelL].y);
 DrawLeft;DrawRight;
End;

Procedure PanBy(dx,dy:Integer);Begin
 VLon:=VLon+dx/(VScale*CosV);
 VLat:=VLat-dy/VScale;
 CosV:=Cos(VLat*Pi/180);
 DrawMap;
End;

{ ---------------------------------------------------------------------------
  Clavier : touches de la version DOS (codes du BIOS : caractere, ou
  256 + code de balayage)
  --------------------------------------------------------------------------- }

Function KeyCode(Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Ch, Vk, K : LongInt;
Begin
 KeyCode := -1;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Exit;
 If (Fl And KC_ALT) <> 0 Then Exit;
 If (Fl And KC_CTRL) <> 0 Then Exit;
 K := -1;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_ESC : K := 27;
   VK_SPACE : K := 32;
   VK_UP : K := 256 + 72;
   VK_DOWN : K := 256 + 80;
   VK_LEFT : K := 256 + 75;
   VK_RIGHT : K := 256 + 77;
   VK_HOME : K := 256 + 71;
   VK_END : K := 256 + 79;
   VK_PAGEUP : K := 256 + 73;
   VK_PAGEDOWN : K := 256 + 81;
   VK_F1 : K := 256 + 59;
  End;
 End;
 If (K < 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 32) Then K := Ch;
 KeyCode := K;
End;

{ OnKey de la version DOS (F10 et Alt+lettre ouvrent les menus d'OS/2) }
Procedure OnKey(K:LongInt);
Begin
 If K>=256 Then Begin
  Case K-256 of
   59:DoCmd(601);
   75:PanBy(-40,0);
   77:PanBy(40,0);
   72:PanBy(0,-40);
   80:PanBy(0,40);
   73:DoCmd(402);
   81:DoCmd(403);
   71:DoCmd(404);
   79:DoCmd(405);
  End;
 End
  Else
 Case UpCase(Chr(K))of
  ' ':DoCmd(401);
  '+','=':DoCmd(503);
  '-','_':DoCmd(504);
  ',','<':DoCmd(402);
  '.','>':DoCmd(403);
  'R':DoCmd(301);
  'F':DoCmd(302);
  'A':DoCmd(303);
  'S':DoCmd(304);
  'V':DoCmd(305);
  'G':DoCmd(306);
  'K':DoCmd(307);
  'C':DoCmd(308);
  'M':DoCmd(501);
  'T':DoCmd(502);
  'L':DoCmd(CM_NEXTLIEU);
  'Z':DoCmd(505);
  'O':DoCmd(101);
  'P':DoCmd(102);
  'E':DoCmd(103);
  'I':DoCmd(CM_SEQINFO);
  'H':DoCmd(601);
  'Q':DoCmd(109);
  #27:DoCmd(CM_CANCEL);
 End;
 DrawToolbar;
End;

{ ---------------------------------------------------------------------------
  Barre de menus d'OS/2 (memes commandes que les menus de la version DOS)
  --------------------------------------------------------------------------- }

Procedure MnB(V : LongInt);
Begin
 MenuT[MenuLen] := V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
 MnB(V And 255);
 MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
 MnOpen := MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
 WrW(LongInt(@MenuT) + H, MenuLen - H);
 WrW(LongInt(@MenuT) + H + 4, Count);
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

Procedure MnSep(Id : LongInt);
Begin
 MnItem(MIS_SEPARATOR, 0, Id, '');
End;

{ sous-menu Couches (barre de menus et bouton Couches de la barre
  d'outils) : 13 elements }
Procedure MnLayers;
Begin
 MnItem(MIS_TEXT, 0, 301, '~Radar'#9'R');
 MnItem(MIS_TEXT, 0, 302, '~Foudre'#9'F');
 MnItem(MIS_TEXT, 0, 303, '~Alertes'#9'A');
 MnItem(MIS_TEXT, 0, 304, '~Stations'#9'S');
 MnItem(MIS_TEXT, 0, 305, '~Villes'#9'V');
 MnItem(MIS_TEXT, 0, 306, '~Grille lat/lon'#9'G');
 MnItem(MIS_TEXT, 0, 307, '~Contours'#9'K');
 MnItem(MIS_TEXT, 0, 308, 'C~ellules orageuses'#9'C');
 MnSep(805);
 MnItem(MIS_TEXT, 0, 311, 'Seuil radar ~10 dBZ');
 MnItem(MIS_TEXT, 0, 312, 'Seuil radar ~20 dBZ');
 MnItem(MIS_TEXT, 0, 313, 'Seuil radar ~30 dBZ');
 MnItem(MIS_TEXT, 0, 314, 'Seuil radar ~40 dBZ');
End;

Procedure BuildMenuBar;
Var H0, H1 : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Fichier');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, 101, '~Ouvrir un fichier...'#9'O');
 MnItem(MIS_TEXT, 0, 102, 'Ouvrir un ~'#130'chantillon...'#9'P');
 MnItem(MIS_TEXT, 0, 103, '~Exporter la s'#130'quence...'#9'E');
 MnSep(801);
 MnItem(MIS_TEXT, 0, CM_SEQINFO, '~Informations sur la s'#130'quence...'#9'I');
 MnSep(802);
 MnItem(MIS_TEXT, 0, 109, '~Quitter'#9'Alt+F4');
 MnClose(H1, 7);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, '~Source');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, 201, '~MRMS (NOAA)');
 MnItem(MIS_TEXT, 0, 202, '~NEXRAD Niveau II');
 MnItem(MIS_TEXT, 0, 203, 'NOAA now~COAST');
 MnItem(MIS_TEXT, 0, 204, '~HRRR (pr'#130'vision)');
 MnItem(MIS_TEXT, 0, 205, '~RainViewer');
 MnItem(MIS_TEXT, 0, 206, 'ECCC ~GeoMet');
 MnSep(803);
 MnItem(MIS_TEXT, 0, 210, '~Informations sur la source...');
 MnItem(MIS_TEXT, 0, 211, '~Adresse (URL) de la source...');
 MnClose(H1, 9);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Couches');
 H1 := MnOpen;
 MnLayers;
 MnClose(H1, 13);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, '~Animation');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, 401, '~Lecture / Pause'#9'Espace');
 MnItem(MIS_TEXT, 0, 402, 'Image ~pr'#130'c'#130'dente'#9'Pg.pr'#130'c.');
 MnItem(MIS_TEXT, 0, 403, 'Image ~suivante'#9'Pg.suiv.');
 MnItem(MIS_TEXT, 0, 404, 'P~remi'#138're image'#9'D'#130'but');
 MnItem(MIS_TEXT, 0, 405, '~Derni'#138're image'#9'Fin');
 MnSep(806);
 MnItem(MIS_TEXT, 0, 406, 'Plus r~apide');
 MnItem(MIS_TEXT, 0, 407, 'Plus le~nt');
 MnItem(MIS_TEXT, 0, 408, 'Lecture en ~boucle');
 MnClose(H1, 9);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, '~Outils');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, 501, '~Mesurer une distance'#9'M');
 MnItem(MIS_TEXT, 0, 502, '~Suivre une cellule'#9'T');
 MnSep(807);
 MnItem(MIS_TEXT, 0, 503, 'Zoom ~avant'#9'+');
 MnItem(MIS_TEXT, 0, 504, 'Zoom a~rri'#138're'#9'-');
 MnItem(MIS_TEXT, 0, 505, 'A~juster '#133' la zone'#9'Z');
 MnItem(MIS_TEXT, 0, 506, '~Centrer sur le lieu');
 MnItem(MIS_TEXT, 0, CM_NEXTLIEU, '~Lieu suivant'#9'L');
 MnSep(808);
 MnItem(MIS_TEXT, 0, 507, '~Effacer mesure/suivi'#9'Echap');
 MnClose(H1, 10);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, 'Ai~de');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, 601, '~Aide et raccourcis...'#9'F1');
 MnItem(MIS_TEXT, 0, 602, '~L'#130'gende radar...');
 MnItem(MIS_TEXT, 0, 603, '~Formats de fichiers...');
 MnSep(809);
 MnItem(MIS_TEXT, 0, 604, 'A ~propos de StormView...');
 MnClose(H1, 5);
 MnClose(H0, 6);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttrH(H, Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If H = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(H, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ coches (IsChecked de la version DOS) et choix grises }
Procedure MenuInitH(H : LongInt);
Var Id : LongInt;
Begin
 For Id := 201 To 206 Do MnAttrH(H, Id, MIA_CHECKED, IsChecked(Id));
 For Id := 301 To 308 Do MnAttrH(H, Id, MIA_CHECKED, IsChecked(Id));
 For Id := 311 To 314 Do MnAttrH(H, Id, MIA_CHECKED, IsChecked(Id));
 MnAttrH(H, 401, MIA_CHECKED, IsChecked(401));
 MnAttrH(H, 408, MIA_CHECKED, IsChecked(408));
 MnAttrH(H, 501, MIA_CHECKED, IsChecked(501));
 MnAttrH(H, 502, MIA_CHECKED, IsChecked(502));
 MnAttrH(H, 103, MIA_DISABLED, NF = 0);
 MnAttrH(H, 401, MIA_DISABLED, NF <= 1);
 MnAttrH(H, 402, MIA_DISABLED, Cur <= 0);
 MnAttrH(H, 404, MIA_DISABLED, Cur <= 0);
 MnAttrH(H, 403, MIA_DISABLED, Cur >= NF - 1);
 MnAttrH(H, 405, MIA_DISABLED, Cur >= NF - 1);
 MnAttrH(H, 406, MIA_DISABLED, AnimMs <= 100);
 MnAttrH(H, 407, MIA_DISABLED, AnimMs >= 3000);
 MnAttrH(H, 502, MIA_DISABLED, NF = 0);
 MnAttrH(H, 506, MIA_DISABLED, NL = 0);
 MnAttrH(H, CM_NEXTLIEU, MIA_DISABLED, NL <= 1);
 MnAttrH(H, 507, MIA_DISABLED, (Tool = 0) And Not TrOn And (MeasN = 0) And (SelAl < 0));
End;

{ menu contextuel d'OS/2 : Couches (bouton de la barre d'outils) ou
  carte (bouton 2) ; X, Y : coordonnees de la zone client (du haut) }
Procedure PopupAt(Kind, X, Y : LongInt);
Var H0, N : LongInt;
Begin
 If OsClient = 0 Then Exit;
 MenuLen := 0;
 H0 := MnOpen;
 If Kind = 0 Then
 Begin
  MnLayers;
  N := 13;
 End
 Else
 Begin
  MnItem(MIS_TEXT, 0, 503, 'Zoom ~avant'#9'+');
  MnItem(MIS_TEXT, 0, 504, 'Zoom a~rri'#138're'#9'-');
  MnItem(MIS_TEXT, 0, CM_CENTERHERE, '~Centrer ici');
  MnItem(MIS_TEXT, 0, 505, 'A~juster '#133' la zone'#9'Z');
  MnSep(811);
  MnItem(MIS_TEXT, 0, 501, '~Mesurer une distance'#9'M');
  MnItem(MIS_TEXT, 0, 502, '~Suivre une cellule'#9'T');
  MnItem(MIS_TEXT, 0, 507, '~Effacer mesure/suivi'#9'Echap');
  MnSep(812);
  MnItem(MIS_TEXT, 0, 401, '~Lecture / Pause'#9'Espace');
  MnItem(MIS_TEXT, 0, CM_SEQINFO, '~Informations sur la s'#130'quence...');
  N := 11;
 End;
 MnClose(H0, N);
 If PopMenu <> 0 Then Dummy := WinDestroyWindow(PopMenu);
 PopMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
 If PopMenu = 0 Then Exit;
 MenuInitH(PopMenu);
 MenuUp := 1; MenuStale := 0;
 Dummy := WinPopupMenu(OsClient, OsClient, PopMenu, X, ScrH - 1 - Y, 0, 0);
End;

{ ---------------------------------------------------------------------------
  Minuterie (animation) et procedure de la fenetre
  --------------------------------------------------------------------------- }

{ boucle Run de la version DOS : une image toutes les AnimMs ms }
Procedure TimerTick;
Var T, D : LongInt;
Begin
 T := KTicks;
 If (LastTick = 0) Or (T < LastTick) Then D := 0 Else D := T - LastTick;
 If D > 1000 Then D := 1000;
 LastTick := T;
 If (InDlg > 0) Or (MenuUp <> 0) Then Exit;
 If Playing And (NF > 1) Then
 Begin
  AnimAcc := AnimAcc + D;
  If AnimAcc >= AnimMs Then
  Begin
   AnimAcc := 0;
   If Cur >= NF - 1 Then
   Begin
    If Looping Then SetFrame(0)
    Else
    Begin
     Playing := False;
     DrawTimeline;
    End;
   End
   Else SetFrame(Cur + 1);
  End;
 End
 Else If AnimAcc > AnimMs Then AnimAcc := AnimMs;
 ShowFrame;
End;

Var
 Btn1 : Boolean;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, X, Y, K : LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitRows(Hps, 0, 0, ScrW - 1, ScrH - 1);
    Dummy := WinEndPaint(Hps);
    Pending := 0;
    DirtyReset;
   End;
  WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then
    Begin
     OnKey(K);
     SetTitle;
     ShowFrame;
     ClientProc := 1;
    End
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_COMMAND :
   Begin
    DoCmd(Lo16(Mp1));
    DrawToolbar;
    SetTitle;
    ShowFrame;
   End;
  WM_INITMENU :
   Begin
    MenuUp := 1; MenuStale := 0;
    MenuInitH(OsMenu);
   End;
  WM_MENUEND :
   Begin
    MenuUp := 0;
    Pending := 1;
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    X := S16(Lo16(Mp1)); Y := ScrH - 1 - S16(Hi16(Mp1));
    Btn1 := True;
    Dummy := WinSetCapture(HWND_DESKTOP, H);
    OnPress(X, Y);
    ShowFrame;
    ClientProc := 1;
   End;
  WM_MOUSEMOVE :
   Begin
    X := S16(Lo16(Mp1)); Y := ScrH - 1 - S16(Hi16(Mp1));
    If (X <> LastMX) Or (Y <> LastMY) Then
    Begin
     If Btn1 Then OnDrag(X, Y)
     Else
     Begin
      LastMX := X; LastMY := Y;
      Hover(X, Y);
     End;
     ShowFrame;
    End;
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1UP :
   Begin
    If Btn1 Then
    Begin
     Btn1 := False;
     Dummy := WinSetCapture(HWND_DESKTOP, 0);
     X := S16(Lo16(Mp1)); Y := ScrH - 1 - S16(Hi16(Mp1));
     OnRelease(X, Y);
     DrawToolbar;
     ShowFrame;
    End;
    ClientProc := 1;
   End;
  WM_BUTTON2DOWN :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    X := S16(Lo16(Mp1)); Y := ScrH - 1 - S16(Hi16(Mp1));
    If InRect(X, Y, MapX1, MapY1, MapX2, MapY2) Then
    Begin
     PopX := X; PopY := Y;
     PopupAt(1, X, Y);
    End
    Else
    Begin
     { bouton 2 de la version DOS : annuler outil et selection }
     ClearTools;
     DrawAll;
     Msg('Outils et s'#130'lection annul'#130's.');
     ShowFrame;
    End;
    ClientProc := 1;
   End;
  WM_USER :
   If StartMsg <> '' Then Begin
    Dummy := PmBox('StormView Radar', StartMsg, MB_OK Or MB_ICONEXCLAMATION);
    StartMsg := '';
   End;
  WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ ---------------------------------------------------------------------------
  Repertoire des echantillons : C:\STORMVW (TEST de la version DOS), sur
  le lecteur du programme. Lance sans fichier, le programme se place
  dans ce repertoire ; un nom de fichier relatif absent du repertoire
  courant y est cherche.
  --------------------------------------------------------------------------- }

Function SmpFile(N : String) : String;
Begin
 SmpFile := N;
 If (N = '') Or (Pos('\', N) > 0) Or (Pos('/', N) > 0) Or (Pos(':', N) > 0) Then Exit;
 If Not FileOk(N) Then SmpFile := SmpDir + '\' + N;
End;

Procedure SmpGo;
Begin
 ChDir(SmpDir);
 If IOResult <> 0 Then ;
End;

{ ---------------------------------------------------------------------------
  Essais (/TEST) : resultat sur COM1
  --------------------------------------------------------------------------- }

Var
 TstOk, TTot : LongInt;

Procedure Chk(Nm : String; B : Boolean);
Begin
 Inc(TTot);
 If B Then Begin Inc(TstOk); Log('  OK    ' + Nm); End
 Else Log('  ECHEC ' + Nm);
End;

Function MapPixels : LongInt;
Var X, Y, N : LongInt;
Begin
 N := 0;
 For Y := MapY1 To MapY2 Do
  For X := MapX1 To MapX2 Do
   If Fb[(ScrH - 1 - Y) * ScrW + X] <> 0 Then Inc(N);
 MapPixels := N;
End;

Procedure RunTests;
Const
 Smp : Array[0..7] Of String[12] = ('OKLAHOMA.SVR', 'TEXAS.SVR', 'FLORIDE.SVR',
   'GRDLACS.SVR', 'QUEBEC.SVR', 'KTLX.SVR', 'QC_ASC.LST', 'QC_1.ASC');
Var
 I, K, Tc, F0 : LongInt;
 D : Real;
 Fe : File;
 Ok : Boolean;
 S, Ex : String;
 SaveNF, SaveA, SaveK : LongInt;
Begin
 TstOk := 0; TTot := 0;
 Log('STORMVW /TEST : debut');
 Chk('ParseTime 15:30', ParseTime('15:30') = 930);
 Chk('TimeStr 1450', TimeStr(1450) = '00:10');
 Chk('LvlColor 25 (50 dBZ)', LvlColor(25) = 12);
 Chk('IntensText 45', IntensText(45) = 'Forte');
 Chk('FindSrc GEO', FindSrc('GEO') = 5);
 Chk('Compass 90', Compass(90) = 'E');
 D := DistKm(-97.52, 35.47, -95.99, 36.15);
 Chk('DistKm OKC-Tulsa ' + RStr(D, 1), (D > 150) And (D < 170));
 InitializeGraphics;
 For I := 0 To 7 Do
 Begin
  LastErr := '';
  S := SmpDir + '\' + Smp[I];
  If (I = 6) Or (I = 7) Then AscMmh := True Else AscMmh := False;
  Ok := LoadNew(S);
  Tc := 0;
  For K := 0 To NF - 1 Do Tc := Tc + CN[K];
  Log('  ' + Smp[I] + ' : ' + IntStr(NF) + ' images ' + IntStr(GCols) + 'x' + IntStr(GRows) +
      ', ' + IntStr(NA) + ' alertes, ' + IntStr(NS) + ' stations, ' + IntStr(NK) +
      ' eclairs, ' + IntStr(NL) + ' lieux, ' + IntStr(Tc) + ' cellules, max ' + IntStr(MaxDbz) + ' dBZ ' + LastErr);
  Chk('lecture ' + Smp[I], Ok And (NF > 0) And (GCols > 0) And (GRows > 0));
  DrawAll;
  Chk('dessin ' + Smp[I], MapPixels > 1000);
  If I = 5 Then Chk('KTLX polaire -> grille 100x80', (GCols = 100) And (GRows = 80) And (SrcIdx = 1));
  If I = 6 Then Chk('QC_ASC.LST : 4 images GeoMet', (NF = 4) And (SrcIdx = 5) And (StepMin = 60));
 End;
 { suivi, mesure, alertes et export sur OKLAHOMA.SVR }
 AscMmh := False;
 Ok := LoadNew(SmpDir + '\OKLAHOMA.SVR');
 Chk('relecture OKLAHOMA.SVR', Ok);
 F0 := -1;
 For K := 0 To NF - 1 Do If (F0 < 0) And (CN[K] > 0) Then F0 := K;
 Chk('cellule orageuse trouvee', F0 >= 0);
 If F0 >= 0 Then
 Begin
  Cur := F0;
  DoTrack(Cl[F0, 0].x, Cl[F0, 0].y);
  Log('  suivi : ' + StatMsg);
  Chk('suivi de cellule', TrOn);
  DrawAll;
 End;
 Tool := 1; MeasN := 0;
 MapClick(MapX1 + PX(Lx[0].x), MapY1 + PY(Lx[0].y));
 MapClick(MapX1 + PX(Lx[1].x), MapY1 + PY(Lx[1].y));
 Log('  mesure : ' + StatMsg);
 Chk('mesure de deux lieux', (MeasN = 2) And (Pos('km', StatMsg) > 0));
 ClearTools;
 K := 0;
 For Cur := 0 To NF - 1 Do For I := 0 To NA - 1 Do If AlertOn(I) Then Inc(K);
 Cur := 0;
 Chk('alertes actives dans la sequence', K > 0);
 DoCmd(503); DoCmd(504); DoCmd(505);
 For I := 301 To 308 Do DoCmd(I);
 For I := 301 To 308 Do DoCmd(I);
 DoCmd(306); DoCmd(308); DrawAll; DoCmd(306); DoCmd(308);
 Chk('couches et zoom', LRadar And LFoudre And (VScale > 0));
 SaveNF := NF; SaveA := NA; SaveK := NK;
 Ex := 'C:\SVTEST.SVR';
 LastErr := '';
 If WriteSVR(Ex) Then
 Begin
  Ok := LoadNew(Ex);
  Chk('export puis relecture', Ok And (NF = SaveNF) And (NA = SaveA) And (NK = SaveK));
  Assign(Fe, Ex); Erase(Fe); If IOResult <> 0 Then ;
 End
 Else Log('  (export non essaye : ' + LastErr + ')');
 Log('STORMVW /TEST : ' + IntStr(TstOk) + '/' + IntStr(TTot) + ' reussis');
End;

{ ---------------------------------------------------------------------------
  Ligne de commande
  --------------------------------------------------------------------------- }

Procedure ShowUsage;Begin
 WriteLn('STORMVW 1.0 - Cette commande permet de lancer le ',
         'StormView Radar (radar anime, alertes, foudre).');
 WriteLn;
 WriteLn('Syntaxe : STORMVW [fichier ...] [options]');
 WriteLn;
 WriteLn('  fichier           .SVR (sequence), .ASC (grille ESRI, une image par fichier)');
 WriteLn('                    ou .LST (liste de fichiers). Plusieurs fichiers = animation.');
 WriteLn;
 WriteLn('Options :');
 WriteLn('  /? ou /AIDE       Affiche cette aide');
 WriteLn('  /SOURCE:nom       MRMS, NEXRAD, NOWCOAST, HRRR, RAINVIEWER ou GEOMET');
 WriteLn('  /TITRE:texte      Titre de la sequence');
 WriteLn('  /PAS:minutes      Pas de temps entre les images (fichiers .ASC)');
 WriteLn('  /HEURE:hh:mm      Heure de la premiere image (fichiers .ASC)');
 WriteLn('  /MMH              Les valeurs des fichiers .ASC sont en mm/h (converties en dBZ)');
 WriteLn('  /LIEU:lon,lat     Centre la carte sur cette position (ex. /LIEU:-73.57,45.50)');
 WriteLn('  /ZOOM:n           Facteur de zoom initial (ex. /ZOOM:2)');
 WriteLn('  /VITESSE:ms       Delai entre les images, de 100 a 3000 (defaut 700)');
 WriteLn('  /SEUIL:dbz        Seuil d''affichage radar : 10, 20, 30 ou 40 dBZ');
 WriteLn('  /SANSANIM         Ne lance pas l''animation au demarrage');
 WriteLn('  /SANSBOUCLE       Arrete l''animation a la derniere image');
 WriteLn('  /SOURCES          Liste les sources prises en charge');
 WriteLn('  /LISTE            Liste les echantillons du dossier ',SmpDir);
 WriteLn('  /URL              Affiche l''adresse de telechargement de la source');
 WriteLn('  /EXPORT:fichier   Convertit la sequence en .SVR (sans ecran graphique)');
 WriteLn('  /TEST             Essais automatiques (resultats sur COM1)');
 WriteLn;
 WriteLn('Sans fichier : ouvre ',SmpDir,DirSep,'OKLAHOMA.SVR.');
 WriteLn('Un nom de fichier sans chemin absent du repertoire courant est');
 WriteLn('cherche dans ',SmpDir,'.');
 WriteLn('Les options peuvent commencer par / ou par -.');
End;

Procedure ShowSources;
Var
 i:Integer;
Begin
 WriteLn('Sources prises en charge (profils) :');
 For i:=0 to NbSrc-1do Begin
  WriteLn;
  WriteLn('  ',Src[i].nm,' - ',Src[i].nom);
  WriteLn('    Produit    : ',Src[i].prod,' (',Src[i].res,', pas ',Src[i].pas,' min)');
  WriteLn('    Conversion : ',Src[i].fmt);
  WriteLn('    Adresse    : ',Src[i].url);
 End;
End;

Procedure ShowSamples;
Var
 i:Integer;
Begin
 ListSamples;
 If DN=0Then WriteLn('Aucun echantillon dans le dossier ',SmpDir)
  Else Begin
  WriteLn('Echantillons du dossier ',SmpDir,' :');
  For i:=0 to DN-1do WriteLn('  ',DL[i]);
 End;
End;

Function IsOption(s:String):Boolean;
Var
 j,c:Integer;
Begin
 IsOption:=False;
 If s=''Then Exit;
 If s[1]='-'Then IsOption:=True
  Else If s[1]='/'Then Begin
   j:=Pos('/',Copy(s,2,255));
   c:=Pos(':',Copy(s,2,255));
   IsOption:=(j=0)or((c>0)and(c<j));
  End;
End;

Procedure InitGlobals;Begin
 NF:=0;Cur:=0;NA:=0;NS:=0;NK:=0;NL:=0;
 FillChar(Frames,SizeOf(Frames),0);
 LRadar:=True;LFoudre:=True;LAlert:=True;LStation:=True;LVille:=True;
 LGrille:=False;LCoast:=True;LCell:=False;
 MinLv:=5;Tool:=0;
 Playing:=True;Looping:=True;AnimMs:=700;
 SrcIdx:=0;StepMin:=0;StartMin:=720;AscMmh:=False;
 MenuOpen:=-1;
 StatMsg:='Bienvenue dans StormView Radar. F1 = aide.';
 HovTxt:='';LastErr:='';CurFile:='';
 TlDrag:=False;DragOn:=False;
 GetMem(Vis,SizeOf(TBytes));
 GetMem(Que,SizeOf(TWords));
 ResetData;
 LoadBasemap;
End;


Var
 Files:Array[0..9] of String[80];
 NFiles,i,k:Integer;
 p,o,v,optExport,optTitle:String;
 optSrc,optAnim,optLoop,doUrl:Boolean;
 optSrcIdx:Integer;
 optZoom:Real;
 optLon,optLat:Real;
 hasLieu:Boolean;
 optStep,optMs,optSeuil:Integer;
 optHeure:Integer;
 Fl, Fw, Fh, Sw, Sh, Wx, Wy : LongInt;
 Rc : Array[0..3] Of LongInt;
BEGIN
 NFiles:=0;optExport:='';optTitle:='';optSrc:=False;optAnim:=True;optLoop:=True;
 doUrl:=False;optZoom:=1;hasLieu:=False;optStep:=0;optMs:=0;optSeuil:=0;optHeure:=-1;
 optSrcIdx:=0;optLon:=0;optLat:=0;
 OsHab := 0; OsFrame := 0; OsClient := 0; OsMenu := 0; PopMenu := 0;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1; TimerOn := 0;
 PmLevel := 0; PmTopFr := 0; TdClsDone := False; LbClsDone := False; FdClsDone := False;
 FdDir := ''; FdMask := ''; FdShowAll := False; CurTitle := '';
 TestMode := False; StartMsg := ''; AnimAcc := 0; LastTick := 0; Btn1 := False;
 InitGlobals;
 InitializeGraphics;
 InitBmi;
 For i:=1 to ParamCount do Begin
  p:=ParamStr(i);
  If IsOption(p)Then Begin
   Delete(p,1,1);
   k:=Pos(':',p);
   If k>0Then Begin
    o:=UpStr(Copy(p,1,k-1));
    v:=Copy(p,k+1,255);
   End
    Else Begin
    o:=UpStr(p);
    v:='';
   End;
   If(o='?')or(o='AIDE')or(o='H')or(o='HELP')Then Begin
    ShowUsage;
    Halt(0);
   End
   Else If o='TEST'Then TestMode:=True
   Else If o='SOURCES'Then Begin
    ShowSources;
    Halt(0);
   End
   Else If o='LISTE'Then Begin
    ShowSamples;
    Halt(0);
   End
   Else If o='URL'Then doUrl:=True
   Else If o='SOURCE'Then Begin
    k:=FindSrc(v);
    If k<0Then Begin
     WriteLn('Source inconnue : ',v,' (voir /SOURCES)');
     Halt(1);
    End;
    SrcIdx:=k;optSrcIdx:=k;optSrc:=True;
   End
   Else If o='TITRE'Then optTitle:=v
   Else If o='PAS'Then Begin
    If Not ValI(v,optStep)or(optStep<1)Then Begin
     WriteLn('Valeur invalide pour /PAS : ',v);
     Halt(1);
    End;
    StepMin:=optStep;
   End
   Else If o='HEURE'Then Begin
    optHeure:=ParseTime(v);
    If optHeure<0Then Begin
     WriteLn('Heure invalide pour /HEURE : ',v,' (format hh:mm)');
     Halt(1);
    End;
    StartMin:=optHeure;
   End
   Else If o='MMH'Then AscMmh:=True
   Else If o='LIEU'Then Begin
    k:=Pos(',',v);
    If(k=0)or Not ValR(Copy(v,1,k-1),optLon)or Not ValR(Copy(v,k+1,40),optLat)Then Begin
     WriteLn('Position invalide pour /LIEU : ',v,' (format lon,lat)');
     Halt(1);
    End;
    hasLieu:=True;
   End
   Else If o='ZOOM'Then Begin
    If Not ValR(v,optZoom)or(optZoom<=0)or(optZoom>1000)Then Begin
     WriteLn('Valeur invalide pour /ZOOM : ',v);
     Halt(1);
    End;
   End
   Else If o='VITESSE'Then Begin
    If Not ValI(v,optMs)Then Begin
     WriteLn('Valeur invalide pour /VITESSE : ',v);
     Halt(1);
    End;
    AnimMs:=IMax(100,IMin(3000,optMs));
   End
   Else If o='SEUIL'Then Begin
    If Not ValI(v,optSeuil)Then Begin
     WriteLn('Valeur invalide pour /SEUIL : ',v);
     Halt(1);
    End;
    MinLv:=IMax(5,IMin(20,optSeuil div 2));
   End
   Else If o='SANSANIM'Then optAnim:=False
   Else If o='SANSBOUCLE'Then optLoop:=False
   Else If o='EXPORT'Then optExport:=v
   Else Begin
    WriteLn('Option inconnue : ',ParamStr(i));
    WriteLn('Tapez STORMVW /? pour obtenir l''aide.');
    Halt(1);
   End;
  End
   Else If NFiles<=9Then Begin
   Files[NFiles]:=SmpFile(p);
   Inc(NFiles);
  End;
 End;
 If TestMode Then Begin
  RunTests;
  Halt(0);
 End;
 If doUrl Then Begin
  WriteLn(Src[SrcIdx].nom,' : ',Src[SrcIdx].url);
  Halt(0);
 End;
 ResetData;
 If optTitle<>''Then Title:=Copy(optTitle,1,60);
 If NFiles=0Then Begin
  { lance sans fichier (bureau) : repertoire des echantillons }
  SmpGo;
  Files[0]:=SmpDir+DirSep+'OKLAHOMA.SVR';
  NFiles:=1;
  If Not FileOk(Files[0])Then Begin
   If optExport<>''Then Begin
    WriteLn('Fichier ',Files[0],' introuvable. Tapez STORMVW /? pour l''aide.');
    Halt(1);
   End;
   NFiles:=0;
  End;
 End;
 For i:=0 to NFiles-1do If StartMsg=''Then Begin
  LastErr:='';
  If Not FileOk(Files[i])Then LastErr:='Fichier introuvable : '+Files[i]
   Else If Not LoadAny(Files[i])Then Begin
    If LastErr=''Then LastErr:='Lecture impossible : '+Files[i];
   End
   Else CurFile:=Copy(Files[i],1,80);
  If LastErr<>''Then Begin
   If optExport<>''Then Begin
    WriteLn(LastErr);
    Halt(1);
   End;
   StartMsg:=LastErr;
  End;
 End;
 If(NF=0)and(NFiles>0)and(StartMsg='')Then StartMsg:='Aucune image dans les fichiers donn'#130's.';
 If StartMsg<>''Then Begin
  { la fenetre s'ouvre vide ; l'erreur est montree dans une boite }
  ResetData;
  CurFile:='';
 End;
 If optSrc Then SrcIdx:=optSrcIdx;
 FinishLoad;
 If optTitle<>''Then Title:=Copy(optTitle,1,60);
 If optExport<>''Then Begin
  If NF=0Then Begin
   WriteLn('Aucune image dans les fichiers donnes.');
   Halt(1);
  End;
  If WriteSVR(optExport)Then WriteLn('Sequence exportee : ',optExport,' (',NF,' images)')
   Else Begin
   WriteLn(LastErr);
   Halt(1);
  End;
  Halt(0);
 End;
 If hasLieu Then Begin
  VLon:=optLon;VLat:=optLat;CosV:=Cos(VLat*Pi/180);
 End;
 VScale:=VScale*optZoom;
 If VScale<3Then VScale:=3;
 If VScale>4000Then VScale:=4000;
 Playing:=optAnim and(NF>1);
 Looping:=optLoop;
 If NF>0Then Msg('Fichier charg'#130' : '+CurFile);
 DrawAll;

 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('STORMVW'), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('STORMVW'),
   OsZ2('StormView Radar'), 0, 0, 0, LongInt(@OsClient));
 BuildMenuBar;
 MenuInitH(OsMenu);
 SetTitle;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := ScrW; Rc[3] := ScrH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 Wx := (Sw - Fw) Div 2; Wy := (Sh - Fh) Div 2;
 If Wx < 0 Then Wx := 0;
 If Wy < 0 Then Wy := Sh - Fh;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, Wx, Wy, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
 TimerOn := 1;
 If StartMsg <> '' Then Dummy := WinPostMsg(OsClient, WM_USER, 0, 0);
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 If TimerOn <> 0 Then Dummy := WinStopTimer(OsHab, OsClient, 1);
 If PopMenu <> 0 Then Dummy := WinDestroyWindow(PopMenu);
 Dummy := WinDestroyWindow(OsFrame);
 FreeFrames;
END.
