{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/office-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ACCES - Acces, gestionnaire graphique de bases de donnees
                (clone de Microsoft Access) pour le Presentation Manager
                d'OS2-Zero (dossier Productivite)

  Portage vers OS2-Zero (OS2PC -COS2) de ACCESS.PAS du depot OFFICE-0
  (Turbo Pascal 7 / Free Pascal, unites Graph, Crt et Dos, souris par
  l'interruption 33h). Tout le gestionnaire de bases de donnees est
  conserve :
   - fenetre Base de donnees : panneau des objets (Tables, Requetes,
     Formulaires, Etats ; onglets Macros et Modules inactifs comme dans
     l'original), boutons Ouvrir / Creer / Supprimer, double clic ;
   - tables : 15 types de champs (Texte, Memo, Entier, Entier long,
     Reel simple, Reel double, Monetaire, Date, Heure, Date/Heure,
     Oui/Non, NumeroAuto, Objet OLE, Lien hypertexte, Binaire), cle
     primaire, 32 champs et 2000 enregistrements par table, 32 tables ;
   - feuille de donnees : edition des cellules (F2, Entree, frappe
     directe, Echap), colonnes redimensionnables a la souris, barre de
     navigation (premier, precedent, suivant, dernier, nouveau,
     supprimer), annuler / retablir sur 64 niveaux ;
   - mode Creation : grille Nom / Type / Description, liste des types
     (F4), panneau des proprietes du champ (taille, format, masque de
     saisie, legende, valeur par defaut, regle et texte de validation,
     null interdit, indexe ; F6 bascule), ajout (Inser) et suppression
     (Suppr) de champs, cle primaire (clic dans la marge) ;
   - requetes SQL : editeur et grille des resultats (F5 executer, F6
     basculer) ; SELECT [DISTINCT] colonnes|* FROM ... WHERE ... ORDER
     BY ... ASC|DESC, INSERT INTO ... [(colonnes)] VALUES (...), UPDATE
     ... SET ... WHERE, DELETE FROM ... WHERE, CREATE TABLE (types TEXT,
     VARCHAR, INTEGER, LONG, DOUBLE, CURRENCY, DATE, BOOLEAN, AUTONUMBER
     ..., PRIMARY KEY, NOT NULL), DROP TABLE ; expressions avec = <> !=
     < <= > >= LIKE (% et _), AND, OR, NOT, + - * /, parentheses, NULL,
     TRUE, FALSE, chaines 'entre apostrophes' ;
   - formulaires (un champ par ligne, case a cocher pour Oui/Non,
     boutons |< < > >| Nouv. Suppr.) ;
   - etats (apercu pagine d'une table, total, PgUp / PgDn) ;
   - relations : boites des tables deplacables a la souris, jointures
     1-N, integrite referentielle, mise a jour et suppression en
     cascade, ajout (Inser), suppression (Suppr), reorganisation ;
   - fichiers : .MDB (format binaire propre a OFFICE-0, signature
     "OFFA"), .SQL (script CREATE TABLE / INSERT INTO), import et export
     .CSV, impression vers un fichier texte (.TXT, .PRN) ;
   - options de la ligne de commande /?, -h, --help, /CLASSICMENU,
     /RUBANMENU et le nom d'une base .MDB ou .SQL (entre guillemets si le
     chemin contient des espaces).

  Pour OS/2 :
   - fenetre de Presentation Manager (640 x 414 points de zone client),
     barre de titre "Acces - nom de la base" ;
   - la barre de menus dessinee par la version DOS est remplacee par la
     vraie barre de menus de PM (Fichier, Edition, Affichage, Inserer,
     Format, Enregistrements, Outils, Fenetre, Aide), avec mnemoniques ~,
     raccourcis, choix grises selon la vue et coche de la vue courante ;
     la barre d'outils dessinee (icones vectorielles) est conservee sous
     la barre de menus ;
   - /CLASSICMENU et /RUBANMENU sont acceptes, mais tous deux donnent
     l'interface d'OS/2 (barre de menus de PM et barre d'outils) : le
     ruban d'Office 2007 n'a pas sa place dans le look d'OS/2 Warp ;
   - le dessin (unite Graph du BGI) va dans une image en memoire de
     640 x 480 (un octet par point) montree par GpiDrawBits ; seules les
     parties qui ont change sont recopiees ;
   - clavier et souris : la file de messages de PM est videe dans une
     file de touches (codes du BIOS de la version DOS) et l'etat de la
     souris (le double clic de PM est respecte) ;
   - messages, questions (Oui / Non / Annuler), saisies et boite de
     fichiers sont ceux de PM ; les boites dessinees de la version DOS
     (A propos, Ajouter une relation, Aide) s'ouvrent dans leur propre
     fenetre de dialogue de PM ;
   - presse-papiers de PM (texte CF_TEXT) : Couper, Copier, Coller d'une
     cellule, d'un enregistrement entier (colonnes separees par des
     tabulations), de toute la table (Selectionner tout) ou du texte de
     l'editeur SQL ;
   - F10 ouvre la barre de menus (convention d'OS/2) au lieu de quitter ;
     on quitte par Fichier -> Quitter, Alt+F4 ou Alt+X ;
   - ACCES /TEST : essais du moteur (SQL, tri, filtres, recherche,
     formats .MDB, .SQL et .CSV, exemples de C:\ACCES), sortie sur COM1,
     sans fenetre ;
   - ACCES /BENCH : mesures (2000 INSERT, SELECT, UPDATE, tris, recherche,
     fichiers .MDB, .SQL et .CSV, dessin des vues), temps et empreinte de
     chaque etape sur COM1, sans fenetre ;
   - lance sans fichier, le programme se place dans C:\ACCES (bases
     d'exemple COMMERCE.MDB, BIBLIO.MDB, INVENT.SQL, ECOLE.SQL) si ce
     repertoire existe et ouvre COMMERCE.MDB ; lance avec un fichier, il
     l'ouvre.

  Fonctions de l'original qui n'etaient pas faites (choix de menu qui
  affichaient "Action ... : a implementer") et qui le sont ici :
  Couper, Copier, Coller, Supprimer, Rechercher (et F3 suivant),
  Remplacer, Atteindre, Selectionner tout, Tri croissant, Tri
  decroissant, Filtre / Tri (expression WHERE et tri, resultat dans la
  vue Requete), Image (nom d'un fichier image dans un champ Objet OLE,
  Binaire ou Lien hypertexte), Enregistrer l'enregistrement
  (Maj+Entree), Nouvel enregistrement (Ctrl++), Supprimer (Ctrl+-),
  Rapports (liste des etats), Rubriques d'aide (F1 ouvrait A propos),
  Format -> Police, Cellules (quadrillage), Hauteur de ligne, Largeur
  de colonne, Renommer un objet, Supprimer une requete, un formulaire
  ou un etat (seules les tables pouvaient l'etre).

  Defauts de la version d'origine corriges dans le portage :
   - le format .MDB n'enregistrait ni les requetes, ni les formulaires,
     ni les etats : ils sont maintenant dans un bloc "OFQ1" ajoute apres
     les relations (un .MDB d'OFFICE-0 reste lisible, et l'ACCESS d'origine
     ignore ce bloc) ;
   - le format .SQL perdait les relations (simples commentaires), les
     requetes, les formulaires et les etats : ils sont ecrits dans des
     commentaires "--@REL", "--@REQ", "--@SQL", "--@FRM", "--@ETAT" que
     l'original ignore et que le portage relit ;
   - la lecture .SQL coupait a 250 caracteres toute instruction plus
     longue (INSERT d'une table de plus de quelques champs) : le moteur
     SQL lit maintenant des instructions de 4000 caracteres ;
   - les calculs SQL (+ - * /) tronquaient au nombre entier (10 / 4 = 2,
     19.95 * 2 = 39) : ils gardent les decimales ;
   - DROP TABLE et la suppression d'une table laissaient des relations,
     formulaires et etats pointer sur une mauvaise table ;
   - l'export .CSV et l'etat comptaient les enregistrements supprimes ;
   - quitter (Alt+F4, Fichier -> Quitter) une base modifiee ne proposait
     pas de l'enregistrer ; Ctrl+H (Remplacer) etait pris pour Retour
     arriere ;
   - UPDATE ... SET ... WHERE modifiait toutes les lignes (l'expression du
     SET avalait le WHERE) ; une condition WHERE incomplete ("WHERE Prix
     20") gardait toutes les lignes et DELETE les supprimait toutes : elle
     est maintenant une erreur ; DISTINCT et les alias AS etaient ignores ;
     ORDER BY sur une colonne absente du SELECT ne triait pas ;
   - la saisie n'etait pas controlee : texte dans un champ numerique ou
     Oui/Non ; elle l'est (virgule decimale acceptee, oui/non -> T/F) ;
   - Ouvrir un fichier introuvable vidait la base en cours ; Ctrl+Z apres
     Ouvrir ou Nouvelle base modifiait la nouvelle base ;
   - une erreur de lecture ou d'ecriture arretait le programme (controle
     des E/S remis en marche apres chaque ouverture de fichier) ;
   - fenetre Relations : boites placees les unes sur les autres ;
     fenetre Etats : colonnes 3 et suivantes en gris ; editeur SQL :
     caracteres de 8 points espaces de 6 (illisibles) ; boutons Ouvrir,
     Creer, Supprimer de la fenetre Base de donnees sans effet ; liste
     des objets inaccessible au clavier ; champs au-dela de 640 points
     invisibles dans la feuille de donnees (defilement horizontal ajoute).

  Optimisations d'OS2PC (demande 331)
  -----------------------------------
  La directive $OPTIMIZATION REGVAR,PEEPHOLE : OS2PC garde dans ESI, EDI
  et EBX les variables locales les plus utilisees ; Register sur 29
  petites routines appelees souvent (WrB, WrW, WrL, Lo16, Hi16, S16,
  Min2, Max2, Plot, FillBit, FillSpan, PeekB, SqlIsAlpha, SqlIsDigit,
  SqlIsAlnum, DocCol, CatSrc, GetPixelA, PutPixelA, SetColor,
  SetFillStyle, SetTextJustify, SetBkColor, RowAtY, DesignColumnX,
  DesignColumnW, FormFieldRowY, RelFieldRowY, SkCmp) : leurs parametres
  passent par EAX, EDX et ECX. Algorithmes, a resultat identique :
   - les tris (ORDER BY, Tri croissant / decroissant, tri d'un resultat
     de requete) passent par un tri par fusion stable sur des cles
     preparees une fois (nombre ou texte en majuscules) au lieu du tri a
     bulles et de l'insertion, qui convertissaient les deux valeurs a
     chaque comparaison ; une colonne melee (nombres et textes) garde
     l'algorithme d'origine ;
   - le moteur SQL garde les jetons d'une condition WHERE ou d'un SET
     (NextToken) pendant la boucle des enregistrements au lieu de relire
     le texte a chaque ligne ; les noms de tables et de champs et les
     textes se comparent sans copie en majuscules (SqlCmpUp) ; SqlSub et
     SqlIsNumeric travaillent sur place ;
   - HSpan remplit une ligne d'un FillChar ; OutTextXYA ecrit les lettres
     de taille 1 directement dans l'image.
  ACCES /BENCH (sans fenetre, resultats sur COM1) : CREATE et 2012
  INSERT, 10 SELECT trois fois, UPDATE et DELETE, 7 tris de 2000
  enregistrements, Rechercher et Remplacer, .MDB, .SQL et .CSV, puis le
  dessin des vues, avec le temps et l'empreinte de chaque etape. Dans
  QEMU (-icount shift=1, temps de l'invite) : total 66010 -> 7500 ms ;
  SELECT 5640 -> 890 ms, tris 47200 -> 160 ms, feuille de donnees 5260
  -> 2270 ms, etat 1800 -> 720 ms, formulaire 1350 -> 640 ms ; les 17
  empreintes et les 90 essais de /TEST sont identiques avant et apres.
  ACCES.EXE passe de 445440 a 378880 octets.
}

Program ACCES;

{$R-,S-,I-}
{$IFDEF OS2PC}
{ demande 331 : variables en registres (ESI, EDI, EBX) et lucarne d'OS2PC }
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Const
 CanvasTop = 16;
 CanvasBot = 429;

{ ================================================================== }
{ OS/2-0 : PRESENTATION MANAGER, GRAPH ET CRT EMULES                  }
{ ================================================================== }
{ La version DOS dessine avec l'unite Graph du BGI (640 x 480, 16     }
{ couleurs) et lit le clavier et la souris dans sa propre boucle.     }
{ Ici :                                                               }
{  - le dessin va dans une image en memoire de 640 x 480 (un octet    }
{    par point), montree dans la zone client d'une fenetre de PM par  }
{    GpiDrawBits (seules les zones modifiees sont recopiees) ;        }
{  - les lignes 0 a MENU_H - 1 de la version DOS (barre de menus      }
{    dessinee par le programme) sont remplacees par la barre de       }
{    titre et la barre de menus de PM, construites a partir des       }
{    tables de menus d'origine ;                                      }
{  - les routines de Graph utilisees (Line, Rectangle, Bar, Circle,   }
{    Arc, FillEllipse, PieSlice, PutPixel, OutTextXY agrandi par      }
{    SetTextStyle, styles de trait et de remplissage) sont ecrites    }
{    ici ;                                                            }
{  - la file de messages de PM (WinPeekMsg) est videe dans une file   }
{    d'evenements : touches (WM_CHAR, en codes du BIOS de la version  }
{    DOS), clics (WM_BUTTON1DOWN), commandes des menus (WM_COMMAND) ; }
{  - les messages et les questions passent par WinMessageBox.         }
{ Palette de l'image : couleurs 0 a 15 du BGI, puis 16 a 31 : memes   }
{ couleurs foncees, lisibles sur le fond blanc des pages de texte.    }

Const
 NormalPut = 0;
 ClipOn = True; ClipOff = False;
 WM_SIZE = $0007; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023;
 WM_CLOSE = $0029; WM_MENUEND = $0035; WM_QUIT = $002A; WM_INITMENU = $0033; WM_MOUSEMOVE = $0070;
 WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
 WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
 MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20;
 MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
 KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
 VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A;
 VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
 SC_APPMENU = $8006; CMDSRC_ACCELERATOR = 3;
 PM_REMOVE = 1;
 FbW = 640; FbH = 480;
 EvQMax = 64;
 { evenements : 1 touche, 2 clic, 5 commande de menu (9999 = fermer) }
 EV_KEY = 1; EV_CLICK = 2; EV_CMD = 5; CMD_CLOSE = 9999;

Type
 PointType = Record
  X, Y : Integer;
 End;
 FillPatternType = Array[1..8] Of Byte;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSysClassProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinSubclassWindow(H, Proc : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';

{ police 8 x 8 (256 caracteres, page de codes 437) : police du BGI }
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

Var
 OsHab, OsHmq, OsFrame, OsClient, Dummy, OsMenu : LongInt;
 Fb : Array[0..FbW * FbH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;   { BITMAPINFO2 et palette }
 DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;
 GColor, GBk, GFillStyle, GFillColor, GLineStyle, GThick, GWrite : LongInt;
 GLinePat, GTextSz, GJustH, GJustV : LongInt;
 EvMX, EvMY, EvMB, EvDbl : LongInt;
 EvKind, EvKey, EvX, EvY : Array[0..EvQMax - 1] Of LongInt;
 EvHead, EvTail : LongInt;
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..4095] Of Byte;
 MenuT : Array[0..16383] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 OsTitle : String;
 MnemoKeys : String;                         { lettres des titres de menus }
 PaperMode : Boolean;                        { page sur fond blanc }
 { fenetre de Graph (SetViewPort) : origine et rectangle de decoupe }
 VOX, VOY, ClipX1, ClipY1, ClipX2, ClipY2 : LongInt;
 GFillPat : Array[1..8] Of Byte;
 { Crt emule : touches (codes du BIOS), commandes des menus, souris }
 KeyQ : Array[0..127] Of LongInt;
 KeyH, KeyT, PendScan : LongInt;
 CmdQ : Array[0..31] Of LongInt;
 CmdH, CmdT : LongInt;
 MBtn, MLatch : LongInt;
 MenuUp, MenuStale, WasActive : LongInt;

{ --- utilitaires --- }

Procedure WrB(A, V : LongInt); Register;
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 Q^ := V;
End;

Procedure WrW(A, V : LongInt); Register;
Begin
 WrB(A, V And 255);
 WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt); Register;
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

Function Lo16(V : LongInt) : LongInt; Register;
Begin
 Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt; Register;
Begin
 Hi16 := (V Shr 16) And $FFFF;
End;

Function S16(V : LongInt) : LongInt; Register;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 S16 := V;
End;

Function Min2(A, B : LongInt) : LongInt; Register;
Begin
 If A < B Then Min2 := A Else Min2 := B;
End;

Function Max2(A, B : LongInt) : LongInt; Register;
Begin
 If A > B Then Max2 := A Else Max2 := B;
End;

{ --- image et zones modifiees --- }

Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If DirtyX1 < 0 Then
 Begin
  DirtyX1 := X1; DirtyY1 := Y1; DirtyX2 := X2; DirtyY2 := Y2;
 End
 Else
 Begin
  If X1 < DirtyX1 Then DirtyX1 := X1;
  If Y1 < DirtyY1 Then DirtyY1 := Y1;
  If X2 > DirtyX2 Then DirtyX2 := X2;
  If Y2 > DirtyY2 Then DirtyY2 := Y2;
 End;
End;

Procedure Plot(X, Y, C : LongInt); Register;
Var A : LongInt;
Begin
 If (X < ClipX1) Or (Y < ClipY1) Or (X > ClipX2) Or (Y > ClipY2) Then Exit;
 A := (FbH - 1 - Y) * FbW + X;
 If GWrite = XORPut Then Fb[A] := (Fb[A] Xor C) And 255 Else Fb[A] := C And 255;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < ClipY1) Or (Y > ClipY2) Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If X2 < X1 Then Exit;
 A := (FbH - 1 - Y) * FbW;
 If GWrite = XORPut Then
  For X := X1 To X2 Do Fb[A + X] := (Fb[A + X] Xor C) And 255
 Else
  FillChar(Fb[A + X1], X2 - X1 + 1, C And 255);   { demande 331 }
End;

{ motif de remplissage : bit du point (X, Y) }
Function FillBit(X, Y : LongInt) : Boolean; Register;
Var B : LongInt;
Begin
 Case GFillStyle Of
  EmptyFill : B := 0;
  SolidFill : B := $FF;
  LineFill : If (Y And 7) < 2 Then B := $FF Else B := 0;
  LtSlashFill, SlashFill : B := $80 Shr ((X + Y) And 7);
  BkSlashFill, LtBkSlashFill : B := $01 Shl ((X + Y) And 7);
  HatchFill : If (Y And 7) = 0 Then B := $FF Else B := $80;
  XHatchFill : B := ($80 Shr ((X + Y) And 7)) Or ($01 Shl ((X + Y) And 7));
  InterleaveFill : If (Y And 1) = 0 Then B := $CC Else B := $33;
  WideDotFill : If (Y And 7) = 0 Then B := $80 Else B := 0;
  CloseDotFill : If (Y And 1) = 0 Then B := $88 Else B := 0;
  UserFill : B := GFillPat[(Y And 7) + 1];
 Else
  B := $FF;
 End;
 FillBit := (B And ($80 Shr (X And 7))) <> 0;
End;

{ ligne horizontale remplie selon le motif (bits a 0 : couleur de fond) }
Procedure FillSpan(X1, X2, Y : LongInt); Register;
Var X : LongInt;
Begin
 If GFillStyle = SolidFill Then
 Begin
  HSpan(X1, X2, Y, GFillColor);
  Exit;
 End;
 For X := X1 To X2 Do
  If FillBit(X, Y) Then Plot(X, Y, GFillColor) Else Plot(X, Y, GBk);
End;

{ --- Graph : etat --- }

{ sur une page a fond blanc (PaperMode), les traits et le texte prennent
  la version foncee de leur couleur (blanc -> noir) ; les remplissages
  gardent leurs couleurs }
Procedure SetColor(C : Integer); Register;
Begin
 C := C And 255;
 If PaperMode And (C > 0) And (C < 16) Then C := 16 + C;
 GColor := C;
End;

Function GetColor : Integer;
Begin
 GetColor := GColor;
End;

Procedure SetLineStyle(Style : Integer; Pattern : Word; Thick : Integer);
Begin
 GLineStyle := Style;
 Case Style Of
  DottedLn : GLinePat := $CCCC;
  CenterLn : GLinePat := $FC78;
  DashedLn : GLinePat := $F8F8;
  UserBitLn : GLinePat := Pattern;
 Else
  GLinePat := $FFFF;
 End;
 If Thick >= 3 Then GThick := 3 Else GThick := 1;
End;

Procedure SetFillStyle(Pattern : Integer; Color : Integer); Register;
Begin
 GFillStyle := Pattern;
 GFillColor := Color And 255;
End;

Procedure SetTextStyle(Font, Dir, Size : Integer);
Begin
 If Size < 1 Then Size := 1;
 If Size > 10 Then Size := 10;
 GTextSz := Size;
End;

Procedure SetTextJustify(H, V : Integer); Register;
Begin
 GJustH := H;
 GJustV := V;
End;

{ --- Graph : traits --- }

Procedure LineThin(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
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

Procedure LineA(X1, Y1, X2, Y2 : Integer);
Begin
 GTouch(Min2(X1, X2) - 1, Min2(Y1, Y2) - 1, Max2(X1, X2) + 1, Max2(Y1, Y2) + 1);
 If GThick = 3 Then
 Begin
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
  Begin
   LineThin(X1, Y1 - 1, X2, Y2 - 1); LineThin(X1, Y1, X2, Y2); LineThin(X1, Y1 + 1, X2, Y2 + 1);
  End
  Else
  Begin
   LineThin(X1 - 1, Y1, X2 - 1, Y2); LineThin(X1, Y1, X2, Y2); LineThin(X1 + 1, Y1, X2 + 1, Y2);
  End;
 End
 Else LineThin(X1, Y1, X2, Y2);
End;

Procedure RectangleA(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1, Y1, X2, Y1); LineA(X2, Y1, X2, Y2);
 LineA(X2, Y2, X1, Y2); LineA(X1, Y2, X1, Y1);
End;

Procedure BarA(X1, Y1, X2, Y2 : Integer);
Var Y, T : LongInt;
Begin
 If X1 > X2 Then
 Begin
  T := X1; X1 := X2; X2 := T;
 End;
 If Y1 > Y2 Then
 Begin
  T := Y1; Y1 := Y2; Y2 := T;
 End;
 GTouch(X1, Y1, X2, Y2);
 For Y := Y1 To Y2 Do FillSpan(X1, X2, Y);
End;

Procedure PutPixelA(X, Y : Integer; C : Word); Register;
Begin
 GTouch(X, Y, X, Y);
 Plot(X, Y, C);
End;

Function GetPixelA(X, Y : Integer) : Word; Register;
Begin
 If (X < 0) Or (Y < 0) Or (X >= FbW) Or (Y >= FbH) Then GetPixelA := 0
 Else GetPixelA := Fb[(FbH - 1 - Y) * FbW + X];
End;

{ --- Graph : remplissage d'une region bornee par la couleur Border
  (FloodFill du BGI : lignes de balayage, pile de germes) --- }
Type TFloodMap = Array[0..FbW * FbH - 1] Of Byte;
Var FloodMap : ^TFloodMap;

Procedure FloodFill(X, Y : Integer; Border : Word);
Var Sx, Sy : Array[0..4095] Of Integer; N, L, R, I, Cx, Cy, Dy, Ny : LongInt; Run : Boolean;

 Function Inside(A, B : LongInt) : Boolean;
 Begin
  Inside := (A >= ClipX1) And (A <= ClipX2) And (B >= ClipY1) And (B <= ClipY2) And
   (FloodMap^[B * FbW + A] = 0) And (GetPixelA(A, B) <> (Border And 255));
 End;

Begin
 If FloodMap = Nil Then GetMem(FloodMap, FbW * FbH);
 FillChar(FloodMap^, FbW * FbH, 0);
 N := 0;
 Sx[0] := X + VOX; Sy[0] := Y + VOY; N := 1;
 While N > 0 Do
 Begin
  Dec(N); Cx := Sx[N]; Cy := Sy[N];
  If Inside(Cx, Cy) Then
  Begin
   L := Cx; R := Cx;
   While Inside(L - 1, Cy) Do Dec(L);
   While Inside(R + 1, Cy) Do Inc(R);
   For I := L To R Do FloodMap^[Cy * FbW + I] := 1;
   FillSpan(L, R, Cy);
   For Dy := -1 To 1 Do
    If Dy <> 0 Then
    Begin
     Ny := Cy + Dy; Run := False;
     For I := L To R Do
      If Inside(I, Ny) Then
      Begin
       If (Not Run) And (N <= 4095) Then
       Begin
        Sx[N] := I; Sy[N] := Ny; Inc(N);
       End;
       Run := True;
      End
      Else Run := False;
    End;
  End;
 End;
End;

Procedure CloseGraph;
Begin
End;

{ --- Graph : ellipses (angles en degres, sens trigonometrique) --- }

Procedure EllipseA(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Var A, A2, Steps, K, Px, Py, Qx, Qy : LongInt; T : Double;
Begin
 If (XR = 0) And (YR = 0) Then
 Begin
  PutPixelA(X, Y, GColor);
  Exit;
 End;
 A := StAngle; A2 := EndAngle;
 If A2 <= A Then A2 := A2 + 360;
 If (StAngle = 0) And (EndAngle = 360) Then A2 := 360;
 Steps := ((A2 - A) * (XR + YR)) Div 60 + 8;
 If Steps > 720 Then Steps := 720;
 GTouch(X - XR - 2, Y - YR - 2, X + XR + 2, Y + YR + 2);
 T := A * Pi / 180;
 Px := X + Round(XR * Cos(T)); Py := Y - Round(YR * Sin(T));
 For K := 1 To Steps Do
 Begin
  T := (A + (A2 - A) * K / Steps) * Pi / 180;
  Qx := X + Round(XR * Cos(T)); Qy := Y - Round(YR * Sin(T));
  If (Qx <> Px) Or (Qy <> Py) Then
  Begin
   If GThick = 3 Then LineA(Px, Py, Qx, Qy) Else LineThin(Px, Py, Qx, Qy);
   Px := Qx; Py := Qy;
  End;
 End;
End;

Procedure FillEllipseA(X, Y : Integer; XR, YR : Word);
Var Dy, W : LongInt; T : Double;
Begin
 GTouch(X - XR - 1, Y - YR - 1, X + XR + 1, Y + YR + 1);
 For Dy := -YR To YR Do
 Begin
  If YR = 0 Then W := XR
  Else
  Begin
   T := 1 - (Dy * Dy) / (YR * 1.0 * YR);
   If T < 0 Then T := 0;
   W := Round(XR * Sqrt(T));
  End;
  FillSpan(X - W, X + W, Y + Dy);
 End;
 EllipseA(X, Y, 0, 360, XR, YR);
End;

Procedure ArcA(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 EllipseA(X, Y, StAngle, EndAngle, Radius, Radius);
End;

Procedure CircleA(X, Y : Integer; Radius : Word);
Begin
 EllipseA(X, Y, 0, 360, Radius, Radius);
End;

{ secteur plein de StAngle a EndAngle (degres), puis son contour }
Procedure PieSliceA(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Var Dx, Dy, R2, A0, A1 : LongInt; Ang : Double; Inside : Boolean;
Begin
 A0 := StAngle; A1 := EndAngle;
 If A1 < A0 Then A1 := A1 + 360;
 R2 := LongInt(Radius) * Radius;
 GTouch(X - Radius - 1, Y - Radius - 1, X + Radius + 1, Y + Radius + 1);
 For Dy := -Radius To Radius Do
  For Dx := -Radius To Radius Do
   If Dx * Dx + Dy * Dy <= R2 Then
   Begin
    If (Dx = 0) And (Dy = 0) Then Ang := 0
    Else
    Begin
     If Dx = 0 Then
     Begin
      If Dy < 0 Then Ang := 90 Else Ang := 270;
     End
     Else
     Begin
      Ang := ArcTan(-Dy / Dx) * 180 / Pi;
      If Dx < 0 Then Ang := Ang + 180
      Else If -Dy < 0 Then Ang := Ang + 360;
     End;
    End;
    Inside := (Ang >= A0) And (Ang <= A1);
    If (Not Inside) And (A1 > 360) Then Inside := Ang + 360 <= A1;
    If Inside Then
    Begin
     If FillBit(X + Dx, Y + Dy) Then Plot(X + Dx, Y + Dy, GFillColor)
     Else Plot(X + Dx, Y + Dy, GBk);
    End;
   End;
 { contour : couleur du trait ; si c'est la version foncee (page blanche)
   de la couleur de remplissage, la couleur de remplissage (comme le BGI,
   ou le secteur et son contour sont de la meme couleur) }
 If GColor = 16 + GFillColor Then GColor := GFillColor;
 EllipseA(X, Y, StAngle, EndAngle, Radius, Radius);
 LineA(X, Y, X + Round(Radius * Cos(A0 * Pi / 180)), Y - Round(Radius * Sin(A0 * Pi / 180)));
 LineA(X, Y, X + Round(Radius * Cos(A1 * Pi / 180)), Y - Round(Radius * Sin(A1 * Pi / 180)));
End;

{ --- Graph : texte (police 8 x 8 agrandie GTextSz fois, fond transparent) --- }

Procedure OutTextXYA(X, Y : Integer; S : String);
Var I, R, K, B, C, Sz, W, Cx, R0, Pa : LongInt; Hat : Boolean;
Begin
 If S = '' Then Exit;
 Sz := GTextSz;
 W := Length(S) * 8 * Sz;
 If GJustH = CenterText Then X := X - W Div 2
 Else If GJustH = RightText Then X := X - W;
 If GJustV = CenterText Then Y := Y - 4 * Sz
 Else If GJustV = BottomText Then Y := Y - 8 * Sz;
 GTouch(X, Y - Sz, X + W - 1, Y + 8 * Sz - 1);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  { a, e, i, o, u circonflexes : dans la police 8 x 8, l'accent colle a
    la lettre ; on dessine la lettre de base puis l'accent au-dessus }
  Hat := True;
  Case C Of
   131 : C := Ord('a');
   136 : C := Ord('e');
   140 : C := Ord('i');
   147 : C := Ord('o');
   150 : C := Ord('u');
  Else Hat := False;
  End;
  If Hat Then R0 := 2 Else R0 := 0;
  Cx := X + (I - 1) * 8 * Sz;
  { demande 331 : taille 1, lettre entiere dans le rectangle de decoupe,
    ecriture normale : points ecrits directement dans l'image (meme
    resultat que Plot, sans ses tests) }
  If (Sz = 1) And (GWrite <> XORPut) And (Cx >= ClipX1) And (Cx + 7 <= ClipX2) And
     (Y + R0 >= ClipY1) And (Y + 7 <= ClipY2) Then
  Begin
   For R := R0 To 7 Do
   Begin
    B := Font8[C * 8 + R];
    If B <> 0 Then
    Begin
     Pa := (FbH - 1 - (Y + R)) * FbW + Cx;
     For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then Fb[Pa + K] := GColor And 255;
    End;
   End;
  End
  Else
  For R := R0 To 7 Do
  Begin
   B := Font8[C * 8 + R];
   If B <> 0 Then
    For K := 0 To 7 Do
     If (B And ($80 Shr K)) <> 0 Then
     Begin
      If Sz = 1 Then Plot(Cx + K, Y + R, GColor)
      Else For W := 0 To Sz - 1 Do
       HSpan(Cx + K * Sz, Cx + (K + 1) * Sz - 1, Y + R * Sz + W, GColor);
     End;
  End;
  If Hat Then
   For W := 0 To Sz - 1 Do
   Begin
    HSpan(Cx + 3 * Sz, Cx + 5 * Sz - 1, Y - Sz + W, GColor);
    HSpan(Cx + 2 * Sz, Cx + 3 * Sz - 1, Y + W, GColor);
    HSpan(Cx + 5 * Sz, Cx + 6 * Sz - 1, Y + W, GColor);
   End;
 End;
End;

Procedure ClearDevice;
Var K : LongInt;
Begin
 For K := 0 To FbW * FbH - 1 Do Fb[K] := GBk;
 GTouch(0, 0, FbW - 1, FbH - 1);
End;

{ --- Graph : fenetre (SetViewPort), fonctions publiques (coordonnees
  relatives a la fenetre courante) --- }

Procedure SetViewPort(X1, Y1, X2, Y2 : Integer; Clip : Boolean);
Begin
 VOX := X1; VOY := Y1;
 If Clip Then
 Begin
  ClipX1 := Max2(X1, 0); ClipY1 := Max2(Y1, 0);
  ClipX2 := Min2(X2, FbW - 1); ClipY2 := Min2(Y2, FbH - 1);
 End
 Else
 Begin
  ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 End;
End;

Procedure ClearViewPort;
Var Y : LongInt;
Begin
 GTouch(ClipX1, ClipY1, ClipX2, ClipY2);
 For Y := ClipY1 To ClipY2 Do HSpan(ClipX1, ClipX2, Y, GBk);
End;

Function GetMaxX : Integer;
Begin
 GetMaxX := FbW - 1;
End;

Function GetMaxY : Integer;
Begin
 GetMaxY := CanvasBot;
End;

Function GraphResult : Integer;
Begin
 GraphResult := 0;
End;

Procedure SetBkColor(C : Integer); Register;
Begin
 GBk := C And 255;
End;

Procedure SetWriteMode(M : Integer);
Begin
 If M = XORPut Then GWrite := XORPut Else GWrite := NormalPut;
End;

Procedure SetFillPattern(Pat : FillPatternType; Color : Integer);
Var I : Integer;
Begin
 For I := 1 To 8 Do GFillPat[I] := Pat[I];
 GFillStyle := UserFill;
 GFillColor := Color And 255;
End;

Function TextWidth(S : String) : Integer;
Begin
 TextWidth := Length(S) * 8 * GTextSz;
End;

Function TextHeight(S : String) : Integer;
Begin
 TextHeight := 8 * GTextSz;
End;

Procedure Line(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure Rectangle(X1, Y1, X2, Y2 : Integer);
Begin
 RectangleA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure Bar(X1, Y1, X2, Y2 : Integer);
Begin
 BarA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure PutPixel(X, Y : Integer; C : Word);
Begin
 PutPixelA(X + VOX, Y + VOY, C);
End;

Function GetPixel(X, Y : Integer) : Word;
Begin
 GetPixel := GetPixelA(X + VOX, Y + VOY);
End;

Procedure Ellipse(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Begin
 EllipseA(X + VOX, Y + VOY, StAngle, EndAngle, XR, YR);
End;

Procedure FillEllipse(X, Y : Integer; XR, YR : Word);
Begin
 FillEllipseA(X + VOX, Y + VOY, XR, YR);
End;

Procedure Arc(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 ArcA(X + VOX, Y + VOY, StAngle, EndAngle, Radius);
End;

Procedure Circle(X, Y : Integer; Radius : Word);
Begin
 CircleA(X + VOX, Y + VOY, Radius);
End;

Procedure PieSlice(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 PieSliceA(X + VOX, Y + VOY, StAngle, EndAngle, Radius);
End;

Procedure OutTextXY(X, Y : Integer; S : String);
Begin
 OutTextXYA(X + VOX, Y + VOY, S);
End;

{ polygone plein (regle pair-impair), puis son contour }
Procedure FillPoly(N : Integer; Var Pts);
Type TPts = Array[1..512] Of PointType;
Var P : ^TPts; I, J, Y, Y1, Y2, K, Cnt, T, Xa, Ya, Xb, Yb : LongInt; Xs : Array[0..127] Of LongInt;
Begin
 P := @Pts;
 If (N < 2) Or (N > 512) Then Exit;
 Y1 := P^[1].Y; Y2 := P^[1].Y;
 For I := 2 To N Do
 Begin
  If P^[I].Y < Y1 Then Y1 := P^[I].Y;
  If P^[I].Y > Y2 Then Y2 := P^[I].Y;
 End;
 For Y := Y1 To Y2 Do
 Begin
  Cnt := 0;
  For I := 1 To N Do
  Begin
   J := I + 1;
   If J > N Then J := 1;
   Xa := P^[I].X; Ya := P^[I].Y; Xb := P^[J].X; Yb := P^[J].Y;
   If ((Ya <= Y) And (Yb > Y)) Or ((Yb <= Y) And (Ya > Y)) Then
    If Cnt < 128 Then
    Begin
     Xs[Cnt] := Xa + ((Y - Ya) * (Xb - Xa)) Div (Yb - Ya);
     Inc(Cnt);
    End;
  End;
  For I := 1 To Cnt - 1 Do
  Begin
   T := Xs[I]; K := I - 1;
   While (K >= 0) And (Xs[K] > T) Do
   Begin
    Xs[K + 1] := Xs[K];
    Dec(K);
   End;
   Xs[K + 1] := T;
  End;
  I := 0;
  While I + 1 < Cnt Do
  Begin
   GTouch(Xs[I] + VOX, Y + VOY, Xs[I + 1] + VOX, Y + VOY);
   FillSpan(Xs[I] + VOX, Xs[I + 1] + VOX, Y + VOY);
   I := I + 2;
  End;
 End;
 For I := 1 To N Do
 Begin
  J := I + 1;
  If J > N Then J := 1;
  Line(P^[I].X, P^[I].Y, P^[J].X, P^[J].Y);
 End;
End;

Procedure DrawPoly(N : Integer; Var Pts);
Type TPtsD = Array[1..512] Of PointType;
Var P : ^TPtsD; I : LongInt;
Begin
 P := @Pts;
 For I := 1 To N - 1 Do Line(P^[I].X, P^[I].Y, P^[I + 1].X, P^[I + 1].Y);
End;

{ images : largeur, hauteur (2 mots) puis un octet par point }
Function ImageSize(X1, Y1, X2, Y2 : Integer) : Word;
Begin
 ImageSize := (Abs(X2 - X1) + 1) * (Abs(Y2 - Y1) + 1) + 4;
End;

Procedure GetImage(X1, Y1, X2, Y2 : Integer; Var BitMap);
Type TBy64K = Array[0..65535] Of Byte;
Var P : ^TBy64K; X, Y, W, H, K : LongInt;
Begin
 P := @BitMap;
 W := X2 - X1 + 1; H := Y2 - Y1 + 1;
 P^[0] := W And 255; P^[1] := W Shr 8; P^[2] := H And 255; P^[3] := H Shr 8;
 K := 4;
 For Y := Y1 To Y2 Do
  For X := X1 To X2 Do
  Begin
   P^[K] := GetPixel(X, Y);
   Inc(K);
  End;
End;

Procedure PutImage(X1, Y1 : Integer; Var BitMap; Op : Word);
Type TBP = Array[0..65535] Of Byte;
Var P : ^TBP; X, Y, W, H, K, Old : LongInt;
Begin
 P := @BitMap;
 W := P^[0] + P^[1] * 256; H := P^[2] + P^[3] * 256;
 Old := GWrite;
 If Op = XORPut Then GWrite := XORPut Else GWrite := NormalPut;
 GTouch(X1 + VOX, Y1 + VOY, X1 + VOX + W - 1, Y1 + VOY + H - 1);
 K := 4;
 For Y := 0 To H - 1 Do
  For X := 0 To W - 1 Do
  Begin
   Plot(X1 + VOX + X, Y1 + VOY + Y, P^[K]);
   Inc(K);
  End;
 GWrite := Old;
End;

{ --- palette de l'image (BITMAPINFO2 de 8 bits) --- }

Procedure InitBmi;
Const
 Pal : Array[0..31] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF,
  { couleurs foncees pour le fond blanc (16 + couleur du BGI) }
  $000000, $00008C, $00782A, $006E78, $A00000, $820082, $8C4600, $505050,
  $969696, $1E46C8, $00963C, $0082A0, $D21E1E, $B400B4, $A07800, $000000);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, FbW);
 WrL(LongInt(@Bmi) + 8, FbH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 31 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
 GColor := White; GBk := Black; GFillStyle := SolidFill; GFillColor := White;
 GLineStyle := SolidLn; GLinePat := $FFFF; GThick := 1; GWrite := NormalPut;
 GTextSz := 1; GJustH := LeftText; GJustV := TopText; PaperMode := False;
 VOX := 0; VOY := 0; ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 KeyH := 0; KeyT := 0; PendScan := -1; MenuUp := 0; MenuStale := 0; WasActive := 1; CmdH := 0; CmdT := 0; MBtn := 0; MLatch := 0;
 DirtyX1 := -1;
End;

{ couleur I de la palette de l'image (32 a 255 : couleurs du programme),
  RGB = $RRGGBB }
Procedure SetPalEntry(I, RGB : LongInt);
Var A : LongInt;
Begin
 A := LongInt(@Bmi) + 16 + I * 4;
 WrB(A, RGB And 255);
 WrB(A + 1, (RGB Shr 8) And 255);
 WrB(A + 2, (RGB Shr 16) And 255);
End;

{ couleur foncee (lisible sur fond blanc) d'une couleur du BGI }
Function DocCol(C : Integer) : Integer; Register;
Begin
 DocCol := 16 + (C And 15);
End;


{ --- affichage dans la zone client --- }

{ La fenetre principale montre les lignes CanvasTop a CanvasBot de
  l'image : la ligne Y de l'image est la ligne CanvasBot - Y du client.

  Boites dessinees (niveaux 1 a CatMax) : chacune est une fenetre de PM
  a part (cadre de dialogue, barre de titre) dont la zone client montre
  le rectangle CatX0, CatY0, CatW x CatH de l'image (l'interieur de la
  boite dessinee, sans son cadre ni sa barre de titre). Quand une boite
  s'ouvre, l'image d'avant est gardee (CatSv) : c'est elle que montrent
  la fenetre principale et les boites de dessous ; a la fermeture, elle
  revient dans l'image. }

Const
 CatMax = 4;
 VK_SHIFT = $09; VK_CTRL = $0A; VK_ALT = $0B; VK_F10 = $29;

Type
 TFbL = Array[0..(FbW * FbH) Div 4 - 1] Of LongInt;
 PFbL = ^TFbL;

Var
 CatN : LongInt;
 CatFrA, CatClA, CatX0A, CatY0A, CatWA, CatHA, CatPrevA : Array[1..CatMax] Of LongInt;
 CatSvA : Array[1..CatMax] Of Pointer;
 CatTitA : Array[1..CatMax] Of String[80];
 CatReq : Array[0..15] Of LongInt;
 CatReqN : LongInt;
 CatClsDone : Boolean;
 CatStale : Boolean;
 PmTopFr : LongInt;                       { fenetre qui recoit la saisie }
 { image telle qu'elle est a l'ecran (seuls les points changes sont recopies) }
 Shadow : PFbL;
 ShadowOk : Boolean;
 TestMode : Boolean;

{ octet a l'adresse A (presse-papiers de PM) }
Function PeekB(A : LongInt) : LongInt; Register;
Type PB = ^Byte;
Var Q : PB;
Begin
 Q := Pointer(A);
 PeekB := Q^;
End;

{ source de l'image montree au niveau L (0 : fenetre principale) }
Function CatSrc(L : LongInt) : LongInt; Register;
Begin
 If (L < CatN) And (CatSvA[L + 1] <> Nil) Then CatSrc := LongInt(CatSvA[L + 1])
 Else CatSrc := LongInt(@Fb);
End;

{ montrer la zone X1..X2, Y1..Y2 de l'image dans la fenetre du niveau L }
Procedure BlitTo(Hps, L, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt; X0, Y0, W, H : LongInt;
Begin
 If L = 0 Then
 Begin
  If Y1 < CanvasTop Then Y1 := CanvasTop;
  If Y2 > CanvasBot Then Y2 := CanvasBot;
  If X1 < 0 Then X1 := 0;
  If X2 > FbW - 1 Then X2 := FbW - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CanvasBot - Y2; P[2] := X2 + 1; P[3] := CanvasBot - Y1 + 1;
 End
 Else
 Begin
  X0 := CatX0A[L]; Y0 := CatY0A[L]; W := CatWA[L]; H := CatHA[L];
  If X1 < X0 Then X1 := X0;
  If Y1 < Y0 Then Y1 := Y0;
  If X2 > X0 + W - 1 Then X2 := X0 + W - 1;
  If Y2 > Y0 + H - 1 Then Y2 := Y0 + H - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1 - X0; P[1] := Y0 + H - 1 - Y2; P[2] := X2 + 1 - X0; P[3] := Y0 + H - Y1;
 End;
 P[4] := X1; P[5] := FbH - 1 - Y2; P[6] := X2 + 1; P[7] := FbH - Y1;
 Dummy := GpiDrawBits(Hps, CatSrc(L), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ partie du rectangle X1..X2, Y1..Y2 qui differe de l'image deja montree
  (Shadow, mise a jour) ; False : rien n'a change }
Function Changed(Var X1, Y1, X2, Y2 : LongInt) : Boolean;
Var Y, W, W1, W2, A, Mx1, Mx2, My1, My2 : LongInt; F : PFbL;
Begin
 If Shadow = Nil Then
 Begin
  GetMem(Shadow, FbW * FbH);
  ShadowOk := False;
 End;
 F := PFbL(@Fb);
 If Not ShadowOk Then
 Begin
  Move(Fb, Shadow^, FbW * FbH);
  ShadowOk := True;
  Changed := True;
  Exit;
 End;
 W1 := X1 Div 4; W2 := X2 Div 4;
 Mx1 := 99999; Mx2 := -1; My1 := -1; My2 := -1;
 For Y := Y1 To Y2 Do
 Begin
  A := ((FbH - 1 - Y) * FbW) Div 4;
  For W := A + W1 To A + W2 Do
   If F^[W] <> Shadow^[W] Then
   Begin
    Shadow^[W] := F^[W];
    If W - A < Mx1 Then Mx1 := W - A;
    If W - A > Mx2 Then Mx2 := W - A;
    If My1 < 0 Then My1 := Y;
    My2 := Y;
   End;
 End;
 Changed := My1 >= 0;
 If My1 < 0 Then Exit;
 X1 := Mx1 * 4; X2 := Mx2 * 4 + 3; Y1 := My1; Y2 := My2;
End;

{ envoyer a l'ecran ce qui a change depuis le dernier appel }
Procedure FlushScreen;
Var Hps, Cap, Win, L, X1, Y1, X2, Y2 : LongInt;
Begin
 If (OsClient = 0) Or TestMode Then Exit;
 { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci :
   rien n'est montre hors de WM_PAINT quand un menu est ouvert ou que la
   fenetre n'est pas active ; tout est remontre au retour }
 Cap := WinQueryCapture(HWND_DESKTOP);
 If (MenuUp <> 0) And (Cap = 0) Then
 Begin
  Inc(MenuStale);
  If MenuStale > 5 Then MenuUp := 0;
 End
 Else MenuStale := 0;
 L := CatN;
 If L > 0 Then
 Begin
  Win := CatClA[L];
  WasActive := 0;
  If (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) <> CatFrA[L]) Then
  Begin
   CatStale := True;
   Exit;
  End;
  If CatStale Then
  Begin
   CatStale := False;
   ShadowOk := False;
   GTouch(CatX0A[L], CatY0A[L], CatX0A[L] + CatWA[L] - 1, CatY0A[L] + CatHA[L] - 1);
  End;
  If DirtyX1 < 0 Then Exit;
  X1 := Max2(DirtyX1, CatX0A[L]); Y1 := Max2(DirtyY1, CatY0A[L]);
  X2 := Min2(DirtyX2, CatX0A[L] + CatWA[L] - 1); Y2 := Min2(DirtyY2, CatY0A[L] + CatHA[L] - 1);
 End
 Else
 Begin
  Win := OsClient;
  If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> OsClient)) Or
     (WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame) Then
  Begin
   WasActive := 0;
   Exit;
  End;
  If WasActive = 0 Then
  Begin
   GTouch(0, 0, FbW - 1, FbH - 1);
   ShadowOk := False;
   WasActive := 1;
  End;
  If DirtyX1 < 0 Then Exit;
  X1 := DirtyX1; Y1 := Max2(DirtyY1, CanvasTop); X2 := DirtyX2; Y2 := Min2(DirtyY2, CanvasBot);
 End;
 DirtyX1 := -1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If Not Changed(X1, Y1, X2, Y2) Then Exit;
 Hps := WinGetPS(Win);
 If Hps <> 0 Then
 Begin
  BlitTo(Hps, L, X1, Y1, X2, Y2);
  Dummy := WinReleasePS(Hps);
 End;
End;

{ --- file d'evenements (remplie par la procedure de fenetre) --- }

Procedure EvPush(K, Key, X, Y : LongInt);
Var N : LongInt;
Begin
 N := (EvTail + 1) Mod EvQMax;
 If N = EvHead Then Exit;
 EvKind[EvTail] := K; EvKey[EvTail] := Key; EvX[EvTail] := X; EvY[EvTail] := Y;
 EvTail := N;
End;

{ Alt + lettre -> code de balayage du clavier du PC }
Function AltScan(C : Char) : LongInt;
Const
 R1 : String[10] = 'QWERTYUIOP';
 R2 : String[9] = 'ASDFGHJKL';
 R3 : String[7] = 'ZXCVBNM';
Begin
 AltScan := 0;
 C := UpCase(C);
 If Pos(C, R1) > 0 Then AltScan := 15 + Pos(C, R1);
 If Pos(C, R2) > 0 Then AltScan := 29 + Pos(C, R2);
 If Pos(C, R3) > 0 Then AltScan := 43 + Pos(C, R3);
End;

{ touche de PM (WM_CHAR) -> code de la version DOS : caractere = Ord,
  touche etendue = 256 + code de balayage du BIOS }
Function KeyCode(Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Ch, Vk, K : LongInt;
Begin
 KeyCode := -1;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Exit;
 K := -1;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_ESC : K := 27;
   VK_NEWLINE, VK_ENTER : K := 13;
   VK_BACKSPACE : K := 8;
   VK_TAB : If (Fl And KC_SHIFT) <> 0 Then K := 271 Else K := 9;
   VK_BACKTAB : K := 271;
   VK_UP : K := 328;
   VK_DOWN : K := 336;
   VK_LEFT : If (Fl And KC_CTRL) <> 0 Then K := 371
             Else If (Fl And KC_ALT) <> 0 Then K := 256 + 155
             Else K := 331;
   VK_RIGHT : If (Fl And KC_CTRL) <> 0 Then K := 372
              Else If (Fl And KC_ALT) <> 0 Then K := 256 + 157
              Else K := 333;
   VK_HOME : If (Fl And KC_CTRL) <> 0 Then K := 375 Else K := 327;
   VK_END : If (Fl And KC_CTRL) <> 0 Then K := 373 Else K := 335;
   VK_PAGEUP : If (Fl And KC_CTRL) <> 0 Then K := 388 Else K := 329;
   VK_PAGEDOWN : If (Fl And KC_CTRL) <> 0 Then K := 374 Else K := 337;
   VK_INSERT : K := 338;
   VK_DELETE : K := 339;
  End;
  { F1 a F10 : seules (59..68), Maj (84..93), Ctrl (94..103), Alt (104..113) }
  If (Vk >= VK_F1) And (Vk <= VK_F1 + 9) Then
  Begin
   If (Fl And KC_ALT) <> 0 Then K := 256 + 104 + Vk - VK_F1
   Else If (Fl And KC_CTRL) <> 0 Then K := 256 + 94 + Vk - VK_F1
   Else If (Fl And KC_SHIFT) <> 0 Then K := 256 + 84 + Vk - VK_F1
   Else K := 315 + Vk - VK_F1;
   { Alt+F4 : fermeture de la fenetre (systeme) }
   If K = 256 + 107 Then K := -1;
   { F10 seule : barre de menus de PM (convention d'OS/2) }
   If K = 315 + 9 Then K := -1;
  End;
  If Vk = VK_F1 + 10 Then K := 256 + 133;
  If Vk = VK_F1 + 11 Then K := 256 + 134;
  { Maj+Entree : enregistrer l'enregistrement }
  If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And ((Fl And KC_SHIFT) <> 0) Then K := 256 + 202;
 End;
 If (K < 0) And ((Fl And KC_ALT) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  { Alt + lettre d'un titre de menu : laissee a la barre de menus de PM }
  If (AltScan(Chr(Ch)) > 0) And (Pos(UpCase(Chr(Ch)), MnemoKeys) = 0) Then
   K := 256 + AltScan(Chr(Ch));
 End
 Else If (K < 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  K := Ch;
  If ((Fl And KC_CTRL) <> 0) And (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then
   K := Ord(UpCase(Chr(Ch))) - 64;
  { Ctrl++ et Ctrl+- : nouvel enregistrement, supprimer l'enregistrement }
  If ((Fl And KC_CTRL) <> 0) And (Chr(Ch) = '+') Then K := 256 + 200;
  If ((Fl And KC_CTRL) <> 0) And (Chr(Ch) = '-') Then K := 256 + 201;
 End;
 { Ctrl + lettre sans KC_CHAR }
 If (K < 0) And ((Fl And KC_CTRL) <> 0) And ((Fl And KC_ALT) = 0) And (Ch > 0) And (Ch < 256) Then
  If (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then K := Ord(UpCase(Chr(Ch))) - 64;
 { Ctrl+H (Remplacer) : distinct de Retour arriere }
 If (K = 8) And ((Fl And KC_CTRL) <> 0) Then K := 256 + 203;
 KeyCode := K;
End;

Procedure MenuInit(M : LongInt); Forward;
Procedure BuildMenuBar; Forward;

Procedure KeyPush(K : LongInt);
Var N : LongInt;
Begin
 N := (KeyT + 1) And 127;
 If N = KeyH Then Exit;
 KeyQ[KeyT] := K;
 KeyT := N;
End;

Procedure CmdPush(C : LongInt);
Var N : LongInt;
Begin
 N := (CmdT + 1) And 31;
 If N = CmdH Then Exit;
 CmdQ[CmdT] := C;
 CmdT := N;
End;

{ position de la souris (Mp1 de PM) dans la fenetre du niveau L -> image }
Procedure MouseAt(L, Mp1 : LongInt);
Begin
 If L = 0 Then
 Begin
  EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
 End
 Else
 Begin
  EvMX := CatX0A[L] + S16(Mp1); EvMY := CatY0A[L] + CatHA[L] - 1 - S16(Mp1 Shr 16);
 End;
End;

{ souris et clavier, communs a la fenetre principale et aux boites }
Function InputMsg(L, H, Msg, Mp1, Mp2 : LongInt; Var Res : LongInt) : Boolean;
Var K : LongInt;
Begin
 InputMsg := True;
 Res := 0;
 Case Msg Of
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then
    Begin
     KeyPush(K);
     Res := 1;
    End
    Else Res := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_MOUSEMOVE :
   Begin
    MouseAt(L, Mp1);
    Res := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, $0076 :
   Begin
    MouseAt(L, Mp1);
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    Dummy := WinSetCapture(HWND_DESKTOP, H);
    If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then K := 1 Else K := 2;
    If Msg = WM_BUTTON1DBLCLK Then EvDbl := 1;
    MBtn := MBtn Or K; MLatch := MLatch Or K;
    EvPush(EV_CLICK, K, EvMX, EvMY);
    Res := 1;
   End;
  WM_BUTTON1UP, $0075 :
   Begin
    MouseAt(L, Mp1);
    If Msg = WM_BUTTON1UP Then MBtn := MBtn And Not 1 Else MBtn := MBtn And Not 2;
    If MBtn = 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
    Res := 1;
   End;
 Else
  InputMsg := False;
 End;
End;

{ procedure de la zone client : touches (file des touches, codes du BIOS),
  souris (position, boutons ; un clic bref reste vu une fois par
  GetMouseState) et commandes des menus (file des commandes) }
Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 ClientProc := 0;
 If InputMsg(0, H, Msg, Mp1, Mp2, R) Then
 Begin
  ClientProc := R;
  Exit;
 End;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    BlitTo(Hps, 0, 0, CanvasTop, FbW - 1, CanvasBot);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND : CmdPush(Lo16(Mp1));
  WM_INITMENU : Begin MenuUp := 1; MenuInit(Lo16(Mp1)); End;
  WM_MENUEND : Begin MenuUp := 0; EvMY := -100; End;  { souris hors de la zone client }
  WM_CLOSE : CmdPush(CMD_CLOSE);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ procedure de la zone client d'une boite dessinee }
Function CatProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, R, L, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 CatProc := 0;
 L := 0;
 For K := 1 To CatN Do If CatClA[K] = H Then L := K;
 If L = 0 Then
 Begin
  CatProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Exit;
 End;
 If InputMsg(L, H, Msg, Mp1, Mp2, R) Then
 Begin
  CatProc := R;
  Exit;
 End;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    BlitTo(Hps, L, CatX0A[L], CatY0A[L], CatX0A[L] + CatWA[L] - 1, CatY0A[L] + CatHA[L] - 1);
    Dummy := WinEndPaint(Hps);
   End;
  { case de fermeture : comme Echap }
  WM_CLOSE : KeyPush(27);
 Else
  CatProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure PumpMessages;
Begin
 If TestMode Then Exit;
 While WinPeekMsg(OsHab, LongInt(@Qmsg), 0, 0, 0, PM_REMOVE) <> 0 Do
 Begin
  If Qmsg[1] = WM_QUIT Then CmdPush(CMD_CLOSE)
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
End;

{ --- Crt et souris emules --- }

Function KeyPressed : Boolean;
Begin
 FlushScreen;
 PumpMessages;
 If (KeyH = KeyT) And (PendScan < 0) Then Dummy := DosSleep(1);
 KeyPressed := (KeyH <> KeyT) Or (PendScan >= 0);
End;

{ touche etendue (code >= 256) : #0 puis le code de balayage }
Function ReadKey : Char;
Var K : LongInt;
Begin
 If PendScan >= 0 Then
 Begin
  ReadKey := Chr(PendScan);
  PendScan := -1;
  Exit;
 End;
 While KeyH = KeyT Do
 Begin
  FlushScreen;
  PumpMessages;
  If KeyH = KeyT Then Dummy := DosSleep(10);
  If TestMode And (KeyH = KeyT) Then KeyPush(27);
 End;
 K := KeyQ[KeyH];
 KeyH := (KeyH + 1) And 127;
 If K >= 256 Then
 Begin
  PendScan := K - 256;
  ReadKey := #0;
 End
 Else ReadKey := Chr(K);
End;

Procedure Delay(Ms : Word);
Begin
 FlushScreen;
 PumpMessages;
 Dummy := DosSleep(Ms);
End;

Procedure GetMouseState(Var X, Y, Button : LongInt);
Begin
 FlushScreen;
 PumpMessages;
 X := EvMX; Y := EvMY;
 Button := MBtn Or MLatch;
 MLatch := 0;
End;

{ commande de la barre de menus en attente (CMD_CLOSE : fermeture) }
Function PollCmd(Var C : LongInt) : Boolean;
Begin
 PumpMessages;
 PollCmd := CmdH <> CmdT;
 If CmdH <> CmdT Then
 Begin
  C := CmdQ[CmdH];
  CmdH := (CmdH + 1) And 31;
 End;
End;

{ --- gabarit de la barre de menus (MENUTEMPLATE) --- }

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

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ --- boites de message d'OS/2 --- }

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 If TestMode Then
 Begin
  PmBox := MBID_YES;
  Exit;
 End;
 FlushScreen;
 { le bouton enfonce qui a ouvert la boite est relache dans la boite :
   la fenetre ne le verrait jamais remonter }
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 MBtn := 0; MLatch := 0;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, PmTopFr, LongInt(@TxtBuf), OsZ(Title), 0, Fl Or MB_MOVEABLE);
 MBtn := 0; MLatch := 0;
End;

{ titre de la fenetre (change seulement s'il differe) }
Procedure SetTitle(S : String);
Begin
 If (S = OsTitle) Or (OsFrame = 0) Then Exit;
 OsTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ fenetre principale : zone client de 640 x (CanvasBot + 1 - CanvasTop) }
Procedure OpenWindow(Cls, Title : String);
Var Fl, W, H, X, Y, Sw, Sh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ(Cls), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsClient := 0;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls),
   OsZ2(Title), 0, 0, 0, LongInt(@OsClient));
 OsTitle := Title;
 PmTopFr := OsFrame;
 BuildMenuBar;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := CanvasBot + 1 - CanvasTop;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
 If X < 0 Then X := 0;
 { ecran trop petit : barre de titre en haut de l'ecran }
 If Y < 0 Then Y := Sh - H;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, W, H,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
End;

{ ================================================================== }
{ OS/2-0 : BOITES DE DIALOGUE DE PRESENTATION MANAGER                 }
{ ================================================================== }
{  - saisie : boite modale avec un champ de saisie (WC_ENTRYFIELD) et }
{    les boutons OK / Annuler (WC_BUTTON) ;                           }
{  - fichiers : champ du nom, repertoire, liste (WC_LISTBOX) ;        }
{  - boites dessinees par la version DOS : fenetre de PM a part ;     }
{  - messages et questions : WinMessageBox.                           }
{ Pendant une boite modale, la fenetre qui l'a ouverte est desactivee }
{ (WinEnableWindow) et les messages sont distribues par WinGetMsg.    }

Const
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
 WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
 ES_AUTOSCROLL = 4; ES_MARGIN = 8;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162;
 LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYTOPINDEX = $016D;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5;
 WM_CREATE = $0001; WM_CONTROL = $0030;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20;
 ID_FLIST = 30; ID_FDIR = 31;
 PmChW = 8; PmChH = 16;
 MB_YESNOCANCEL = 5; MBID_NO = 7; MBID_CANCEL = 2;
 MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182;

Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindowVisible(H : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdFmtInfo(Hab, Fmt, P : LongInt) : LongInt; External 'PMWIN';

Var
 PmLevel : LongInt;                       { profondeur des boites modales }
 PmEnd : Array[0..7] Of LongInt;          { 0 : ouverte, 1 : OK, 2 : annulee }
 PmClsDone : Boolean;
 { boite de saisie }
 InFr, InCl, InEf : LongInt;
 InP1, InP2, InVal : String;
 InMax : LongInt;

Function PmLo(V : LongInt) : LongInt;
Begin
 PmLo := V And $FFFF;
End;

Function PmHi(V : LongInt) : LongInt;
Begin
 PmHi := (V Shr 16) And $FFFF;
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

{ cadre de fenetre de dialogue de la taille de zone client W x H, centre
  sur l'ecran }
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

{ boucle modale : la fenetre Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus, Ef : LongInt) : LongInt;
Var Prev, Lv, N : LongInt; Buf : Array[0..259] Of Byte;
Begin
 FlushScreen;
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 { la fenetre qui avait la souris (clic en cours) la rend }
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 MBtn := 0; MLatch := 0;
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   CmdPush(CMD_CLOSE);
   PmEnd[Lv] := 2;
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 { texte du champ de saisie, lu avant la destruction de la boite }
 If (Ef <> 0) And (PmEnd[Lv] = 1) Then
 Begin
  N := WinQueryWindowText(Ef, 252, LongInt(@Buf));
  If N < 0 Then N := 0;
  InVal := '';
  While (Length(InVal) < N) And (Buf[Length(InVal)] <> 0) Do InVal := InVal + Chr(Buf[Length(InVal)]);
 End;
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 { la fenetre d'origine redevient active (barre de titre) avant que la
   boite disparaisse }
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient)
 Else If (CatN > 0) And (Prev = CatFrA[CatN]) Then Dummy := WinSetFocus(HWND_DESKTOP, CatClA[CatN]);
 Dummy := WinDestroyWindow(Fr);
 MBtn := 0; MLatch := 0;
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
 Fl := PmLo(Mp1); Vk := PmHi(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ --- boite de saisie --- }

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 InputProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Y := 8;
    PmText(Hps, Rc[3], 12, Y, InP1, CLR_PMBLACK, CLR_PALEGRAY);
    If InP2 <> '' Then PmText(Hps, Rc[3], 12, Y + PmChH, InP2, CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If PmLo(Mp1) = ID_POK Then PmDone(1) Else If PmLo(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : InputProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ controles de la boite de saisie (zone client W de large) }
Procedure InControls(H, W : LongInt);
Begin
 InEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12, 44, W - 24, 20, H, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, InMax, 0);
 Dummy := WinCreateWindow(H, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W - 196, 8, 88, 26, H, HWND_TOP, ID_POK, 0, 0);
 Dummy := WinCreateWindow(H, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W - 100, 8, 88, 26, H, HWND_TOP, ID_PCANCEL, 0, 0);
End;

Procedure PmRegister;
Begin
 If PmClsDone Then Exit;
 PmClsDone := True;
 Dummy := WinRegisterClass(OsHab, OsZ('ACCINPUT'), LongInt(@InputProc), 0, 0);
End;

{ coupe un texte trop long en deux lignes (a un espace) }
Procedure PmSplit(S : String; Max : LongInt; Var A, B : String);
Var K : LongInt;
Begin
 A := S; B := '';
 If Length(S) <= Max Then Exit;
 K := Max;
 While (K > 1) And (S[K] <> ' ') Do Dec(K);
 If K <= 1 Then K := Max;
 A := Copy(S, 1, K);
 B := Copy(S, K + 1, 255);
 While (B <> '') And (B[1] = ' ') Do Delete(B, 1, 1);
 If Length(B) > Max Then B := Copy(B, 1, Max);
End;

Function PmInput(Title, Prompt : String; Var S : String; MaxLen : LongInt) : Boolean;
Var W, H, L, R : LongInt;
Begin
 If TestMode Then
 Begin
  PmInput := False;
  Exit;
 End;
 PmRegister;
 PmSplit(Prompt, 70, InP1, InP2);
 L := Length(InP1);
 If Length(InP2) > L Then L := Length(InP2);
 W := L * PmChW + 24;
 If W < 380 Then W := 380;
 If W < Length(Title) * PmChW + 80 Then W := Length(Title) * PmChW + 80;
 If W > 600 Then W := 600;
 H := 96;
 If InP2 <> '' Then H := H + PmChH;
 If MaxLen < 1 Then MaxLen := 1;
 If MaxLen > 250 Then MaxLen := 250;
 InMax := MaxLen;
 FlushScreen;
 InFr := PmOpenBox('ACCINPUT', Title, W, H, InCl);
 If InFr = 0 Then
 Begin
  PmInput := False;
  Exit;
 End;
 InControls(InCl, W);
 Dummy := WinSetWindowText(InEf, OsZ(S));
 Dummy := WinSendMsg(InEf, EM_SETSEL, Length(S) Shl 16, 0);
 R := PmModal(InFr, InEf, InEf);
 If R = 1 Then S := InVal;
 PmInput := R = 1;
End;


{ --- boite de fichiers de PM ---
  champ du nom (WC_ENTRYFIELD), repertoire courant, liste de PM
  (WC_LISTBOX) des repertoires puis des fichiers du masque (plusieurs
  masques separes par ';'), boutons Ouvrir/Enregistrer et Annuler.
  Double clic (ou Entree) sur un repertoire : on y entre ; sur un
  fichier : il est choisi. Un nom avec * ou ? change le masque. }


Var
 FdFr, FdCl, FdEf, FdLb, FdDl : LongInt;
 FdDir, FdMask, FdRes : String;
 FdN : Integer;
 FdItem : Array[0..511] Of String[64];
 FdClsDone, FdSave : Boolean;

Function FdUp(S: String): String;
Var I: Integer;
Begin
 For I:=1 To Length(S) Do S[I]:=UpCase(S[I]);
 FdUp:=S;
End;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch(N, M: String): Boolean;
Var I, J, SI, SJ: Integer;
Begin
 N:=FdUp(N);M:=FdUp(M);
 I:=1;J:=1;SI:=0;SJ:=0;
 While I<=Length(N) Do Begin
  If (J<=Length(M)) And ((M[J]='?') Or (M[J]=N[I])) Then Begin Inc(I);Inc(J);End
  Else If (J<=Length(M)) And (M[J]='*') Then Begin SJ:=J;SI:=I;Inc(J);End
  Else If SJ>0 Then Begin J:=SJ+1;Inc(SI);I:=SI;End
  Else Begin FdMatch:=False;Exit;End;
 End;
 While (J<=Length(M)) And (M[J]='*') Do Inc(J);
 FdMatch:=J>Length(M);
End;

Function FdMaskOk(N: String): Boolean;
Var M, P: String; K: Integer;
Begin
 FdMaskOk:=False;
 M:=FdMask;
 If M='' Then M:='*.*';
 While M<>'' Do Begin
  K:=Pos(';',M);
  If K=0 Then Begin P:=M;M:='';End Else Begin P:=Copy(M,1,K-1);Delete(M,1,K);End;
  If (P='*.*') Or (P='*') Or FdMatch(N,P) Then Begin FdMaskOk:=True;Exit;End;
 End;
End;

Function FdText(H: LongInt): String;
Var Buf: Array[0..259] Of Byte; N, K: LongInt; S: String;
Begin
 N:=WinQueryWindowText(H,250,LongInt(@Buf));
 S:='';K:=0;
 While (K<N) And (Buf[K]<>0) Do Begin S:=S+Chr(Buf[K]);Inc(K);End;
 FdText:=S;
End;

Procedure FdAdd(S: String);
Begin
 If FdN>511 Then Exit;
 FdItem[FdN]:=S;Inc(FdN);
 Dummy:=WinSendMsg(FdLb,LM_INSERTITEM,-1,OsZ(S));
End;

{ repertoires puis fichiers du masque, tries par ordre alphabetique }
Procedure FdFill;
Var SR: SearchRec; N: String; Pass: Integer;
Begin
 Dummy:=WinSendMsg(FdLb,LM_DELETEALL,0,0);
 FdN:=0;
 If Length(FdDir)>3 Then FdAdd('[..]');
 For Pass:=1 To 2 Do Begin
  FindFirst(FdDir+'*.*',AnyFile,SR);
  While DosError=0 Do Begin
   N:=SR.Name;
   If (N<>'.') And (N<>'..') Then Begin
    If Pass=1 Then Begin
     If (SR.Attr And Directory)<>0 Then FdAdd('['+N+']');
    End Else If ((SR.Attr And Directory)=0) And FdMaskOk(N) Then FdAdd(N);
   End;
   FindNext(SR);
  End;
 End;
 Dummy:=WinSetWindowText(FdDl,OsZ(FdDir+FdMask));
End;

Procedure FdEnter(D: String);
Var K: Integer;
Begin
 If D='..' Then Begin
  K:=Length(FdDir)-1;
  While (K>0) And (FdDir[K]<>'\') Do Dec(K);
  If K>0 Then FdDir:=Copy(FdDir,1,K);
 End Else FdDir:=FdDir+D+'\';
 FdFill;
End;

{ choix du nom S (champ ou liste) : True si la boite est finie }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec;
Begin
 FdChoose:=False;
 While (S<>'') And (S[1]=' ') Do Delete(S,1,1);
 While (S<>'') And (S[Length(S)]=' ') Do Delete(S,Length(S),1);
 If S='' Then Exit;
 If (S[1]='[') And (S[Length(S)]=']') Then Begin
  FdEnter(Copy(S,2,Length(S)-2));Exit;
 End;
 If (Pos('*',S)>0) Or (Pos('?',S)>0) Then Begin
  FdMask:=S;FdFill;Exit;
 End;
 If (Length(S)=2) And (S[2]=':') Then S:=S+'\';
 If (Pos(':',S)=0) And (S[1]<>'\') Then S:=FdDir+S
 Else If S[1]='\' Then S:=Copy(FdDir,1,2)+S;
 If S[Length(S)]='\' Then Begin FdDir:=S;FdFill;Exit;End;
 FindFirst(S,Directory,SR);
 If (DosError=0) And ((SR.Attr And Directory)<>0) Then Begin
  FdDir:=S+'\';FdFill;Exit;
 End;
 FdRes:=S;
 FdChoose:=True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc:=0;
 Case Msg Of
  WM_PAINT : Begin
    Hps:=WinBeginPaint(H,0,0);
    Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
    Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
    PmText(Hps,Rc[3],10,8,'Nom du fichier :',CLR_PMBLACK,CLR_PALEGRAY);
    PmText(Hps,Rc[3],10,58,'R'#130'pertoire :',CLR_PMBLACK,CLR_PALEGRAY);
    Dummy:=WinEndPaint(Hps);
   End;
  WM_CONTROL :
   If PmLo(Mp1)=ID_FLIST Then Begin
    I:=WinSendMsg(FdLb,LM_QUERYSELECTION,-1,0);
    If (I>=0) And (I<FdN) Then Begin
     If PmHi(Mp1)=LN_ENTER Then Begin
      If FdChoose(FdItem[I]) Then PmDone(1);
     End Else If PmHi(Mp1)=LN_SELECT Then
      If FdItem[I][1]<>'[' Then Dummy:=WinSetWindowText(FdEf,OsZ(FdItem[I]));
    End;
   End;
  WM_COMMAND :
   If PmLo(Mp1)=ID_POK Then Begin
    If FdChoose(FdText(FdEf)) Then PmDone(1);
   End Else If PmLo(Mp1)=ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If ((PmLo(Mp1) And KC_KEYUP)=0) And ((PmLo(Mp1) And KC_VIRTUALKEY)<>0) And
       ((PmHi(Mp2)=VK_ENTER) Or (PmHi(Mp2)=VK_NEWLINE)) Then Begin
     If FdChoose(FdText(FdEf)) Then PmDone(1);
     FdProc:=1;
    End Else FdProc:=PmDlgKey(H,Msg,Mp1,Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ boite de fichiers de PM : Name recoit le nom complet choisi }
Function PmFileDlg(Title, Mask: String; Var Name: String; Save: Boolean): Boolean;
Var W, H, K: LongInt; S: String;
Begin
 If Not FdClsDone Then Begin
  FdClsDone:=True;
  Dummy:=WinRegisterClass(OsHab,OsZ('ACCFILE'),LongInt(@FdProc),0,0);
 End;
 If FdDir='' Then Begin
  GetDir(0,FdDir);
  If (FdDir='') Or (FdDir[Length(FdDir)]<>'\') Then FdDir:=FdDir+'\';
 End;
 FdMask:=Mask;
 If FdMask='' Then FdMask:='*.*';
 FdSave:=Save;
 W:=440;H:=330;
 FdFr:=PmOpenBox('ACCFILE',Title,W,H,FdCl);
 If FdFr=0 Then Begin PmFileDlg:=False;Exit;End;
 FdEf:=WinCreateWindow(FdCl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10,H-50,W-20,20,FdCl,HWND_TOP,ID_PEF,0,0);
 Dummy:=WinSendMsg(FdEf,EM_SETTEXTLIMIT,250,0);
 FdDl:=WinCreateWindow(FdCl,WC_STATIC,0,WS_VISIBLE Or 1,
   110,H-74,W-120,16,FdCl,HWND_TOP,ID_FDIR,0,0);
 K:=CLR_PALEGRAY;
 Dummy:=WinSetPresParam(FdDl,4,4,LongInt(@K));
 FdLb:=WinCreateWindow(FdCl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,
   10,44,W-20,H-44-84,FdCl,HWND_TOP,ID_FLIST,0,0);
 If Save Then S:='Enregistrer' Else S:='Ouvrir';
 Dummy:=WinCreateWindow(FdCl,WC_BUTTON,OsZ(S),WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
   W-208,8,96,26,FdCl,HWND_TOP,ID_POK,0,0);
 Dummy:=WinCreateWindow(FdCl,WC_BUTTON,OsZ('Annuler'),WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
   W-104,8,96,26,FdCl,HWND_TOP,ID_PCANCEL,0,0);
 { nom propose : son repertoire devient le repertoire courant }
 S:=Name;
 K:=Length(S);
 While (K>0) And (S[K]<>'\') Do Dec(K);
 If (K>0) And (Pos(':',S)>0) Then Begin FdDir:=Copy(S,1,K);Delete(S,1,K);End;
 FdFill;
 Dummy:=WinSetWindowText(FdEf,OsZ(S));
 Dummy:=WinSendMsg(FdEf,EM_SETSEL,Length(S) Shl 16,0);
 FdRes:='';
 PmFileDlg:=PmModal(FdFr,FdEf,0)=1;
 If FdRes<>'' Then Name:=FdRes;
End;


{ --- boites dessinees dans des fenetres de PM a part --- }

{ la boite dessinee X1, Y1, X2, Y2 de l'image (son interieur, sans cadre
  ni titre) s'ouvre dans une fenetre de PM, titre Title }
Procedure CatOpen(Title : String; X1, Y1, X2, Y2 : LongInt);
Var L, Cl : LongInt;
Begin
 If (CatN >= CatMax) Or TestMode Then Exit;
 If Not CatClsDone Then
 Begin
  CatClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('ACCCAT'), LongInt(@CatProc), 0, 0);
 End;
 FlushScreen;
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
 Inc(CatN);
 L := CatN;
 If CatSvA[L] = Nil Then GetMem(CatSvA[L], FbW * FbH);
 Move(Fb, CatSvA[L]^, FbW * FbH);
 CatX0A[L] := X1; CatY0A[L] := Y1; CatWA[L] := X2 - X1 + 1; CatHA[L] := Y2 - Y1 + 1;
 CatTitA[L] := Title;
 CatClA[L] := 0; CatFrA[L] := 0;
 MBtn := 0; MLatch := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 { la fenetre qui l'ouvre (principale ou boite) est desactivee }
 CatPrevA[L] := PmTopFr;
 Dummy := WinEnableWindow(PmTopFr, 0);
 Cl := 0;
 CatFrA[L] := PmOpenBox('ACCCAT', Title, CatWA[L], CatHA[L], Cl);
 CatClA[L] := Cl;
 PmTopFr := CatFrA[L];
 Dummy := WinSetFocus(HWND_DESKTOP, Cl);
 ShadowOk := False;
 CatStale := False;
 GTouch(X1, Y1, X2, Y2);
End;

{ fermeture de la boite du dessus : l'image d'avant revient }
Procedure CatClose;
Var L, Fr, Prev : LongInt;
Begin
 L := CatN;
 If L < 1 Then Exit;
 Fr := CatFrA[L];
 If CatSvA[L] <> Nil Then Move(CatSvA[L]^, Fb, FbW * FbH);
 Prev := CatPrevA[L];
 If Prev = 0 Then Prev := OsFrame;
 Dec(CatN);
 PmTopFr := Prev;
 MBtn := 0; MLatch := 0;
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 Dummy := WinEnableWindow(Prev, 1);
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient)
 Else If CatN > 0 Then Dummy := WinSetFocus(HWND_DESKTOP, CatClA[CatN]);
 If Fr <> 0 Then Dummy := WinDestroyWindow(Fr);
 ShadowOk := False;
 GTouch(0, 0, FbW - 1, FbH - 1);
End;

{ debut et fin d'une boite dessinee : la premiere boite dessinee apres
  CatEnter s'ouvre dans sa fenetre ; CatLeave ferme celles ouvertes
  depuis }
Procedure CatEnter;
Begin
 If CatReqN >= 15 Then Exit;
 Inc(CatReqN);
 CatReq[CatReqN] := CatN;
End;

Procedure CatLeave;
Begin
 If CatReqN < 1 Then Exit;
 While CatN > CatReq[CatReqN] Do CatClose;
 Dec(CatReqN);
End;

{ fermeture des boites ouvertes depuis CatEnter (une autre boite suit) }
Procedure CatDoneHere;
Begin
 If CatReqN < 1 Then Exit;
 While CatN > CatReq[CatReqN] Do CatClose;
End;

{ cadre d'une boite dessinee : l'interieur X1, Y1, X2, Y2 s'ouvre dans une
  fenetre de PM si la boite n'a pas encore la sienne }
Procedure CatHook(Title : String; X1, Y1, X2, Y2 : LongInt);
Begin
 If CatReqN < 1 Then Exit;
 If CatN = CatReq[CatReqN] Then CatOpen(Title, X1, Y1, X2, Y2)
 Else If (CatN > 0) And (CatN = CatReq[CatReqN] + 1) And (Title <> CatTitA[CatN]) Then
 Begin
  { titre qui change (ex. total des CFP) : barre de titre de PM }
  CatTitA[CatN] := Title;
  Dummy := WinSetWindowText(CatFrA[CatN], OsZ(Title));
 End;
End;

{ trace sur le port serie COM1 (essais /TEST) }
Procedure LogRaw(S : String);
Var I, C : LongInt;
Begin
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  asm
   mov dx,3FDh
   mov ecx,20000000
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

Procedure LogCom(S : String);
Begin
 LogRaw(S + Chr(13) + Chr(10));
End;

Procedure InitializeGraphics;
Begin
 InitBmi;
 GBk := 7;
 If TestMode Then Exit;
 OsFrame := 0; OsClient := 0;
 { la fenetre s'ouvre apres InitMenus (programme principal) }
End;

{ souris de PM : le pointeur est celui du systeme }
Function MouseDriverFound: Boolean;
Begin
 MouseDriverFound := True;
End;

Procedure ShowMouse;
Begin
End;

Procedure HideMouse;
Begin
End;

{ ====================================================================== }
{                       CONSTANTES                                       }
{ ====================================================================== }

Const
 SCREEN_W      = 640;
 SCREEN_H      = 430;       { OS/2 : zone client de 414 lignes (16 a 429) }
 MENU_H        = 16;
 TOOL_H        = 24;
 STAT_H        = 14;
 TS_H          = 24;       { Tab strip / object bar }
 ROW_H         = 14;
 GRID_HDR_H    = 18;
 NAV_H         = 18;
 SPLIT_W       = 3;

 MAX_TABLES    = 32;
 MAX_FIELDS    = 32;
 MAX_RECORDS   = 2000;
 MAX_INDEXES   = 16;
 MAX_RELATIONS = 32;
 MAX_QUERIES   = 32;
 MAX_FORMS     = 16;
 MAX_REPORTS   = 16;
 MAX_PICTURES  = 8;
 MAX_QRES_COLS = 16;
 MAX_QRES_ROWS = 200;

 FLD_NAME_LEN  = 32;
 TBL_NAME_LEN  = 32;
 VAL_LEN       = 80;       { longueur max valeur texte d'une cellule }

 { Types de champs (compatibles Access) }
 FT_TEXT       = 1;
 FT_MEMO       = 2;
 FT_INTEGER    = 3;
 FT_LONG       = 4;
 FT_SINGLE     = 5;
 FT_DOUBLE     = 6;
 FT_CURRENCY   = 7;
 FT_DATE       = 8;
 FT_TIME       = 9;
 FT_DATETIME   = 10;
 FT_BOOL       = 11;
 FT_AUTONUM    = 12;
 FT_OLE        = 13;
 FT_HYPERLINK  = 14;
 FT_BINARY     = 15;

 { Objets de la base }
 OBJ_TABLE     = 1;
 OBJ_QUERY     = 2;
 OBJ_FORM      = 3;
 OBJ_REPORT    = 4;
 OBJ_MACRO     = 5;
 OBJ_MODULE    = 6;

 { Vues actives }
 VIEW_NAV      = 0;        { fenetre base de donnees (liste objets) }
 VIEW_DSHEET   = 1;        { feuille de donnees }
 VIEW_DESIGN   = 2;        { mode creation table }
 VIEW_QUERY    = 3;        { requete (concepteur ou SQL) }
 VIEW_FORM     = 4;
 VIEW_REPORT   = 5;
 VIEW_RELATIONS = 6;

 { Couleurs VGA 16 (palette par defaut) }
 CLR_BLACK     = 0;  CLR_BLUE      = 1;  CLR_GREEN     = 2;  CLR_CYAN      = 3;
 CLR_RED       = 4;  CLR_MAGENTA   = 5;  CLR_BROWN     = 6;  CLR_LGRAY     = 7;
 CLR_DGRAY     = 8;  CLR_LBLUE     = 9;  CLR_LGREEN    = 10; CLR_LCYAN     = 11;
 CLR_LRED      = 12; CLR_LMAGENTA  = 13; CLR_YELLOW    = 14; CLR_WHITE     = 15;

 { Couleurs UI (style Access 97/2000) }
 CLR_WIN_BG       = 7;     { LGRAY }
 CLR_WIN_TEXT     = 0;
 CLR_WIN_HI       = 15;    { white border raised }
 CLR_WIN_LO       = 8;     { dgray border sunken }
 CLR_MENU_BG      = 7;
 CLR_MENU_FG      = 0;
 CLR_MENU_SEL_BG  = 1;     { bleu Office }
 CLR_MENU_SEL_FG  = 15;
 CLR_DLG_BG       = 7;
 CLR_DLG_TITLE_BG = 1;
 CLR_DLG_TITLE_FG = 15;
 CLR_GRID_BG      = 15;    { blanc }
 CLR_GRID_TEXT    = 0;
 CLR_GRID_LINE    = 7;
 CLR_GRID_HDR_BG  = 7;
 CLR_GRID_HDR_FG  = 0;
 CLR_GRID_SEL_BG  = 1;
 CLR_GRID_SEL_FG  = 15;
 CLR_STATUS_BG    = 7;
 CLR_STATUS_FG    = 0;
 CLR_NAV_BG       = 15;
 CLR_NAV_SIDE     = 9;     { panneau lateral bleu }

 { Identifiants d'actions }
 ACT_NEW          = 1;
 ACT_OPEN         = 2;
 ACT_SAVE         = 3;
 ACT_SAVEAS       = 4;
 ACT_CLOSE        = 5;
 ACT_PRINT        = 6;
 ACT_QUIT         = 7;
 ACT_UNDO         = 10;
 ACT_REDO         = 11;
 ACT_CUT          = 12;
 ACT_COPY         = 13;
 ACT_PASTE        = 14;
 ACT_DELETE       = 15;
 ACT_FIND         = 16;
 ACT_REPLACE      = 17;
 ACT_GOTO_REC     = 18;
 ACT_SELECTALL    = 19;
 ACT_VIEW_NAV     = 20;
 ACT_VIEW_DSHEET  = 21;
 ACT_VIEW_DESIGN  = 22;
 ACT_VIEW_QUERY   = 23;
 ACT_VIEW_FORM    = 24;
 ACT_VIEW_REPORT  = 25;
 ACT_NEW_TABLE    = 30;
 ACT_NEW_QUERY    = 31;
 ACT_NEW_FORM     = 32;
 ACT_NEW_REPORT   = 33;
 ACT_OPEN_OBJ     = 34;
 ACT_DESIGN_OBJ   = 35;
 ACT_DELETE_OBJ   = 36;
 ACT_RENAME_OBJ   = 37;
 ACT_RUN_QUERY    = 40;
 ACT_SQL_VIEW     = 41;
 ACT_TABLE_ADDF   = 42;
 ACT_TABLE_DELF   = 43;
 ACT_TABLE_KEY    = 44;
 ACT_REL_EDIT     = 50;
 ACT_NEW_RELATION = 51;
 ACT_DEL_RELATION = 52;
 ACT_INS_REC      = 60;
 ACT_DEL_REC      = 61;
 ACT_SAVE_REC     = 62;
 ACT_FIRST_REC    = 63;
 ACT_PREV_REC     = 64;
 ACT_NEXT_REC     = 65;
 ACT_LAST_REC     = 66;
 ACT_NEW_REC      = 67;
 ACT_SORT_ASC     = 70;
 ACT_SORT_DESC    = 71;
 ACT_FILTER       = 72;
 ACT_INS_PIC      = 75;
 ACT_IMPORT_CSV   = 76;
 ACT_EXPORT_CSV   = 77;
 ACT_RUN_SQL      = 78;
 ACT_REPORTS      = 80;
 ACT_HELP_TOPIC   = 90;
 ACT_HELP_ABOUT   = 91;
 ACT_ZOOM_IN      = 92;
 ACT_ZOOM_OUT     = 93;
 ACT_FIND_NEXT    = 94;
 ACT_FONT         = 95;
 ACT_CELLS        = 96;
 ACT_ROWH         = 97;
 ACT_COLW         = 98;

 { Icones de la barre d'outils (vectoriel 18x18) }
 ICO_NEW       = 1;
 ICO_OPEN      = 2;
 ICO_SAVE      = 3;
 ICO_PRINT     = 4;
 ICO_CUT       = 5;
 ICO_COPY      = 6;
 ICO_PASTE     = 7;
 ICO_UNDO      = 8;
 ICO_REDO      = 9;
 ICO_FIND      = 10;
 ICO_TABLE     = 11;
 ICO_QUERY     = 12;
 ICO_FORM      = 13;
 ICO_REPORT    = 14;
 ICO_DESIGN    = 15;
 ICO_DSHEET    = 16;
 ICO_RUN       = 17;
 ICO_REL       = 18;
 ICO_KEY       = 19;
 ICO_INSREC    = 20;
 ICO_DELREC    = 21;
 ICO_FIRST     = 22;
 ICO_PREV      = 23;
 ICO_NEXT      = 24;
 ICO_LAST      = 25;
 ICO_SORTA     = 26;
 ICO_SORTD     = 27;
 ICO_FILTER    = 28;
 ICO_HELP      = 29;
 ICO_PIC       = 30;

{ ====================================================================== }
{                       TYPES                                            }
{ ====================================================================== }

Type
 TFieldName = String[FLD_NAME_LEN];
 TTableName = String[TBL_NAME_LEN];
 TCellStr   = String[VAL_LEN];

 TField = Record
  Name        : TFieldName;
  FType       : Byte;
  Size        : Word;       { taille en octets/caracteres }
  Decimals    : Byte;
  Required    : Boolean;
  Indexed     : Byte;       { 0=non 1=oui 2=oui sans doublons }
  PrimaryKey  : Boolean;
  AllowNull   : Boolean;
  DefaultVal  : String[40];
  Caption     : String[40];
  Description : String[64];
  Format      : String[24];
  InputMask   : String[24];
  ValidRule   : String[60];
  ValidText   : String[60];
 End;
 PField = ^TField;

 PRecord = ^TRecordData;
 TRecordData = Record
  Deleted : Boolean;
  Values  : Array[1..MAX_FIELDS] Of TCellStr;
 End;

 PTable = ^TTable;
 TTable = Record
  Name       : TTableName;
  Description: String[64];
  FldCount   : Integer;
  Fields     : Array[1..MAX_FIELDS] Of TField;
  RecCount   : Integer;
  Records    : Array[1..MAX_RECORDS] Of PRecord;
  NextAutoNum: LongInt;
  Dirty      : Boolean;
 End;

 PIndex = ^TIndex;
 TIndex = Record
  Name      : String[32];
  TblIdx    : Integer;
  FldIdx    : Integer;
  Unique    : Boolean;
  Ascending : Boolean;
 End;

 PRelation = ^TRelation;
 TRelation = Record
  Name        : String[32];
  TblFromIdx  : Integer;
  FldFromIdx  : Integer;
  TblToIdx    : Integer;
  FldToIdx    : Integer;
  Enforce     : Boolean;   { integrite referentielle }
  CascadeUpd  : Boolean;
  CascadeDel  : Boolean;
 End;

 PQuery = ^TQuery;
 TQuery = Record
  Name : String[32];
  SQL  : String[255];      { texte SQL }
  SQL2 : String[255];      { suite eventuelle }
 End;

 PForm = ^TForm;
 TForm = Record
  Name       : String[32];
  SrcTable   : Integer;
  CtrlCount  : Integer;
 End;

 PReport = ^TReport;
 TReport = Record
  Name       : String[32];
  SrcTable   : Integer;
 End;

 TDatabase = Record
  Name       : String[40];
  FileName   : String[80];
  Title      : String[60];
  Author     : String[40];
  Company    : String[60];
  Comments   : String[120];
  TblCount   : Integer;
  Tables     : Array[1..MAX_TABLES] Of PTable;
  IdxCount   : Integer;
  Indexes    : Array[1..MAX_INDEXES] Of PIndex;
  RelCount   : Integer;
  Relations  : Array[1..MAX_RELATIONS] Of PRelation;
  QryCount   : Integer;
  Queries    : Array[1..MAX_QUERIES] Of PQuery;
  FrmCount   : Integer;
  Forms      : Array[1..MAX_FORMS] Of PForm;
  RptCount   : Integer;
  Reports    : Array[1..MAX_REPORTS] Of PReport;
  Dirty      : Boolean;
 End;

 TMouseState = Record
  X, Y, B : LongInt;
 End;

 TMenuItem = Record
  Caption  : String[40];
  Shortcut : String[16];
  IsSep    : Boolean;
  Action   : Integer;
  Enabled  : Boolean;
  Checked  : Boolean;
 End;

 TMenu = Record
  Caption : String[14];
  X1, X2  : Integer;
  Count   : Integer;
  Items   : Array[1..24] Of TMenuItem;
 End;

 TToolButton = Record
  Icon    : Integer;
  Hint    : String[40];
  Action  : Integer;
  IsSep   : Boolean;
  Enabled : Boolean;
  X1,Y1,X2,Y2 : Integer;
 End;

{ ====================================================================== }
{                       VARIABLES GLOBALES                               }
{ ====================================================================== }

Var
 DB              : TDatabase;
 CurView         : Integer;
 CurObjType      : Integer;       { OBJ_TABLE..OBJ_REPORT }
 CurTblIdx       : Integer;       { table active }
 CurRecIdx       : Integer;
 CurFldIdx       : Integer;
 CurQryIdx       : Integer;
 CurFrmIdx       : Integer;
 CurRptIdx       : Integer;
 NavSelObj       : Integer;       { selection dans la fenetre Database }
 NavScroll       : Integer;
 DSheetColX      : Array[1..MAX_FIELDS] Of Integer;
 DSheetColW      : Array[1..MAX_FIELDS] Of Integer;
 DSheetRowTop    : Integer;
 DSheetScroll    : Integer;
 EditMode        : Boolean;
 EditBuf         : String;
 EditCaret       : Integer;
 BlinkState      : Boolean;
 { OS/2 : Ctrl+A (tout selectionner), hauteur des lignes et quadrillage
   de la feuille de donnees (menu Format) }
 SelAll          : Boolean;
 DsFirstCol      : Integer;
 DsWPtr          : Pointer;
 TestFile        : String;
 DsRowH          : Integer;
 DsGrid          : Boolean;

 { Mode Creation }
 DesignSelRow    : Integer;
 DesignSelCol    : Integer;
 DesignTopRow    : Integer;
 DesignVis       : Integer;
 DesignPropSel   : Integer;
 DesignFocus     : Integer;   { 0=grille, 1=proprietes }
 DesignTypeDrop  : Boolean;
 DesignTypeDropSel : Integer;
 DesignTypeDropX : Integer;
 DesignTypeDropY : Integer;
 DesignSplitY    : Integer;
 DesignPropY     : Integer;
 DesignGridY     : Integer;
 DesignBodyY     : Integer;
 DesignGridY2    : Integer;

 { Mode Requete }
 QSqlBuf         : String;
 QCaret          : Integer;
 QFocus          : Integer;       { 0=editeur, 1=resultats }
 QSplitY         : Integer;
 QResColCount    : Integer;
 QResRowCount    : Integer;
 QResColName     : Array[1..MAX_QRES_COLS] Of String;
 QResColW        : Array[1..MAX_QRES_COLS] Of Integer;
 QResRows        : Array[1..MAX_QRES_ROWS,1..MAX_QRES_COLS] Of TCellStr;
 QKey            : Array[1..MAX_QRES_ROWS] Of TCellStr;
 QResSelRow      : Integer;
 QResSelCol      : Integer;
 QResScroll      : Integer;
 QResColScroll   : Integer;
 QStatusMsg      : String;
 QStatusErr      : Boolean;
 QDirty          : Boolean;        { SQL modifie non sauvegarde }

 { Mode Formulaire }
 FormScroll      : Integer;        { 1er champ visible }
 FormVisFlds     : Integer;        { nombre de champs visibles }
 FormLabelX      : Integer;
 FormEditX       : Integer;
 FormEditX2      : Integer;
 FormFldY0       : Integer;
 FormFldH        : Integer;
 FormBtnY        : Integer;
 FormBtnH        : Integer;

 { Mode Etat }
 RptPage         : Integer;
 RptPageCount    : Integer;
 RptRowsPerPage  : Integer;
 RptColX         : Array[1..MAX_FIELDS] Of Integer;
 RptColW         : Array[1..MAX_FIELDS] Of Integer;
 RptBodyY1       : Integer;
 RptBodyY2       : Integer;
 RptBtnY         : Integer;
 RptBtnH         : Integer;

 { Mode Relations }
 RelLayoutDone   : Boolean;
 RelBoxX         : Array[1..MAX_TABLES] Of Integer;
 RelBoxY         : Array[1..MAX_TABLES] Of Integer;
 RelBoxW         : Array[1..MAX_TABLES] Of Integer;
 RelBoxH         : Array[1..MAX_TABLES] Of Integer;
 RelSelIdx       : Integer;
 RelDragTbl      : Integer;
 RelDragDX       : Integer;
 RelDragDY       : Integer;
 RelArea1        : Integer;
 RelArea2        : Integer;
 RelBtnY         : Integer;
 RelBtnH         : Integer;

 Mouse           : TMouseState;
 LastClickB      : LongInt;
 LastClickTime   : LongInt;
 LastClickX      : LongInt;
 LastClickY      : LongInt;
 DoubleClicked   : Boolean;

 MenuCount       : Integer;
 Menus           : Array[1..16] Of TMenu;
 MenuY1, MenuY2  : Integer;
 MenuHover       : Integer;
 MenuOpen        : Integer;
 MenuItemHover   : Integer;

 RibbonInk       : Integer;   { -1 : icones dans leurs couleurs (le ruban de
                                la version DOS n'existe pas sous OS/2) }
 CommandLineFile: String;
 ToolCount       : Integer;
 Tools           : Array[1..40] Of TToolButton;
 ToolY1, ToolY2  : Integer;
 ToolHover       : Integer;

 StatusMsg       : String;
 TickCount       : LongInt;

 NeedFullRedraw  : Boolean;
 NeedGridRedraw  : Boolean;
 NeedMenuRedraw  : Boolean;
 NeedStatRedraw  : Boolean;
 NeedDropRedraw  : Boolean;
 NeedNavRedraw   : Boolean;

 Quitting        : Boolean;

{ ====================================================================== }
{                       UTILITAIRES STRING                               }
{ ====================================================================== }

Function IntToStr(N: LongInt): String;
Var S: String;
Begin
 Str(N, S); IntToStr := S;
End;

Function StrToIntDef(Const S: String; Def: LongInt): LongInt;
Var V: LongInt; Code: Integer;
Begin
 Val(S, V, Code);
 If Code = 0 Then StrToIntDef := V Else StrToIntDef := Def;
End;

Function UpperStr(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := S;
 For I := 1 To Length(R) Do R[I] := UpCase(R[I]);
 UpperStr := R;
End;

Function TrimStr(Const S: String): String;
Var A, B: Integer;
Begin
 A := 1; B := Length(S);
 While (A <= B) And (S[A] <= ' ') Do Inc(A);
 While (B >= A) And (S[B] <= ' ') Do Dec(B);
 TrimStr := Copy(S, A, B - A + 1);
End;

Function ExtractExt(Const F: String): String;
Var I: Integer;
Begin
 For I := Length(F) Downto 1 Do
  If F[I] = '.' Then Begin
   ExtractExt := UpperStr(Copy(F, I, Length(F) - I + 1)); Exit;
  End;
 ExtractExt := '';
End;

Function FieldTypeName(T: Byte): String;
Begin
 Case T Of
  FT_TEXT     : FieldTypeName := 'Texte';
  FT_MEMO     : FieldTypeName := 'M'#130'mo';
  FT_INTEGER  : FieldTypeName := 'Entier';
  FT_LONG     : FieldTypeName := 'Entier long';
  FT_SINGLE   : FieldTypeName := 'R'#130'el simple';
  FT_DOUBLE   : FieldTypeName := 'R'#130'el double';
  FT_CURRENCY : FieldTypeName := 'Mon'#130'taire';
  FT_DATE     : FieldTypeName := 'Date';
  FT_TIME     : FieldTypeName := 'Heure';
  FT_DATETIME : FieldTypeName := 'Date/Heure';
  FT_BOOL     : FieldTypeName := 'Oui/Non';
  FT_AUTONUM  : FieldTypeName := 'Num'#130'roAuto';
  FT_OLE      : FieldTypeName := 'Objet OLE';
  FT_HYPERLINK: FieldTypeName := 'Lien hypertexte';
  FT_BINARY   : FieldTypeName := 'Binaire';
 Else FieldTypeName := '?';
 End;
End;

{ ====================================================================== }
{                       PRIMITIVES SOURIS                                }
{ ====================================================================== }

Procedure UpdateMouse;
Var Dt: LongInt;
Begin
 LastClickB := Mouse.B;
 GetMouseState(Mouse.X, Mouse.Y, Mouse.B);
 DoubleClicked := False;
 If ((Mouse.B And 1) <> 0) And ((LastClickB And 1) = 0) Then Begin
  Dt := TickCount - LastClickTime;
  If (Dt > 0) And (Dt < 8) And (Abs(Mouse.X - LastClickX) < 4)
     And (Abs(Mouse.Y - LastClickY) < 4) Then DoubleClicked := True;
  LastClickTime := TickCount;
  LastClickX := Mouse.X;
  LastClickY := Mouse.Y;
 End;
 { OS/2 : double clic signale par PM (WM_BUTTON1DBLCLK) }
 If EvDbl <> 0 Then Begin
  { le second clic peut arriver avant que la boucle ait vu le premier
    relachement : on le compte quand meme comme un nouvel appui }
  Mouse.B := Mouse.B Or 1;
  LastClickB := LastClickB And Not 1;
  DoubleClicked := True;
  EvDbl := 0;
 End;
End;

Function LeftPressed: Boolean;
Begin LeftPressed := ((Mouse.B And 1) <> 0) And ((LastClickB And 1) = 0); End;

Function LeftDown: Boolean;
Begin LeftDown := (Mouse.B And 1) <> 0; End;

Function RightPressed: Boolean;
Begin RightPressed := ((Mouse.B And 2) <> 0) And ((LastClickB And 2) = 0); End;

Function InRect(X, Y, X1, Y1, X2, Y2: LongInt): Boolean;
Begin
 InRect := (X >= X1) And (X <= X2) And (Y >= Y1) And (Y <= Y2);
End;

{ ====================================================================== }
{                       PRIMITIVES DE DESSIN                             }
{ ====================================================================== }

Procedure FillBox(X1, Y1, X2, Y2, Col: Integer);
Begin
 SetFillStyle(1, Col);
 Bar(X1, Y1, X2, Y2);
End;

Procedure HLine(X1, X2, Y, Col: Integer);
Begin
 SetColor(Col);
 Line(X1, Y, X2, Y);
End;

Procedure VLine(X, Y1, Y2, Col: Integer);
Begin
 SetColor(Col);
 Line(X, Y1, X, Y2);
End;

Procedure DrawRaised(X1, Y1, X2, Y2, Bg, Hi, Lo: Integer);
Begin
 FillBox(X1, Y1, X2, Y2, Bg);
 HLine(X1, X2, Y1, Hi);
 VLine(X1, Y1, Y2, Hi);
 HLine(X1, X2, Y2, Lo);
 VLine(X2, Y1, Y2, Lo);
End;

Procedure DrawSunken(X1, Y1, X2, Y2, Bg, Hi, Lo: Integer);
Begin
 FillBox(X1, Y1, X2, Y2, Bg);
 HLine(X1, X2, Y1, Lo);
 VLine(X1, Y1, Y2, Lo);
 HLine(X1, X2, Y2, Hi);
 VLine(X2, Y1, Y2, Hi);
End;

Procedure DropShadow(X1, Y1, X2, Y2: Integer);
Begin
 FillBox(X1 + 4, Y2 + 1, X2 + 4, Y2 + 3, CLR_BLACK);
 FillBox(X2 + 1, Y1 + 4, X2 + 3, Y2 + 3, CLR_BLACK);
End;

Procedure DrawCheckBox(X, Y: Integer; Checked: Boolean);
Begin
 DrawSunken(X, Y, X + 11, Y + 11, CLR_WHITE, CLR_WIN_HI, CLR_WIN_LO);
 If Checked Then Begin
  SetColor(CLR_BLACK);
  Line(X + 2, Y + 5, X + 4, Y + 8);
  Line(X + 3, Y + 5, X + 5, Y + 8);
  Line(X + 4, Y + 8, X + 9, Y + 2);
  Line(X + 5, Y + 8, X + 9, Y + 3);
 End;
End;

Procedure DrawRadioBtn(X, Y: Integer; Checked: Boolean);
Begin
 SetColor(CLR_WIN_LO);
 Circle(X + 5, Y + 5, 5);
 SetColor(CLR_WIN_HI);
 Arc(X + 5, Y + 5, 45, 225, 5);
 If Checked Then Begin
  SetFillStyle(1, CLR_BLACK);
  FillEllipse(X + 5, Y + 5, 2, 2);
 End;
End;

{ ====================================================================== }
{                       PRIMITIVES DIALOGUES                             }
{ ====================================================================== }

Procedure DlgFrame(X1, Y1, X2, Y2: Integer; Const Title: String);
Begin
 { boite dessinee : son interieur s'ouvre dans une fenetre de dialogue de
   PM (le cadre et la barre de titre dessines sont remplaces par ceux
   d'OS/2) quand elle est appelee entre CatEnter et CatLeave }
 CatHook(Title, X1 + 2, Y1 + 17, X2 - 2, Y2 - 2);
 HideMouse;
 DropShadow(X1, Y1, X2, Y2);
 DrawRaised(X1, Y1, X2, Y2, CLR_DLG_BG, CLR_WIN_HI, CLR_WIN_LO);
 FillBox(X1 + 2, Y1 + 2, X2 - 2, Y1 + 15, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 OutTextXY(X1 + 6, Y1 + 4, Title);
 { Close box stylise [x] }
 DrawRaised(X2 - 16, Y1 + 3, X2 - 4, Y1 + 13, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 Line(X2 - 13, Y1 + 6, X2 - 7, Y1 + 10);
 Line(X2 - 13, Y1 + 10, X2 - 7, Y1 + 6);
 ShowMouse;
End;

Procedure DlgBtn(X1, Y1, X2, Y2: Integer; Const Caption: String;
                 Pressed, Focused: Boolean);
Var Tw: Integer;
Begin
 If Pressed Then
  DrawSunken(X1, Y1, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO)
 Else
  DrawRaised(X1, Y1, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 If Focused Then Begin
  SetColor(CLR_BLACK);
  Rectangle(X1 + 3, Y1 + 3, X2 - 3, Y2 - 3);
 End;
 SetColor(CLR_BLACK);
 Tw := TextWidth(Caption);
 OutTextXY(X1 + ((X2 - X1) - Tw) Div 2 + Ord(Pressed),
           Y1 + ((Y2 - Y1) - 8) Div 2 + Ord(Pressed), Caption);
End;

Procedure DlgEdit(X1, Y1, X2, Y2: Integer; Const Text: String;
                  Focused: Boolean; Caret: Integer);
Var S: String; Cx: Integer;
Begin
 FillBox(X1, Y1, X2, Y2, CLR_WHITE);
 SetColor(CLR_WIN_LO); Rectangle(X1, Y1, X2, Y2);
 S := Text;
 While (Length(S) > 0) And (TextWidth(S) > X2 - X1 - 6) Do
  S := Copy(S, 2, Length(S) - 1);
 SetColor(CLR_BLACK);
 OutTextXY(X1 + 4, Y1 + ((Y2 - Y1) - 8) Div 2, S);
 If Focused And BlinkState Then Begin
  If Caret > Length(S) Then Caret := Length(S);
  Cx := X1 + 4 + TextWidth(Copy(S, 1, Caret));
  Line(Cx, Y1 + 3, Cx, Y2 - 3);
 End;
End;

Procedure DlgLabel(X, Y: Integer; Const S: String);
Begin
 SetColor(CLR_BLACK);
 OutTextXY(X, Y, S);
End;

Procedure DlgCheck(X, Y: Integer; Const Caption: String; Checked: Boolean);
Begin
 DrawCheckBox(X, Y, Checked);
 SetColor(CLR_BLACK);
 OutTextXY(X + 16, Y + 2, Caption);
End;

{ OS/2 : boite de message de PM (WinMessageBox) }
Procedure MessageBox(Const Title, Msg: String);
Var Fl: LongInt;
Begin
 Fl := MB_OK Or MB_INFORMATION;
 If (Pos('Erreur', Title) > 0) Or (Pos('Impossible', Msg) > 0) Or
    (Pos('invalide', Msg) > 0) Then Fl := MB_OK Or MB_ICONEXCLAMATION;
 Dummy := PmBox(Title, Msg, Fl);
 NeedFullRedraw := True;
End;

{ ====================================================================== }
{                       MENUS                                            }
{ ====================================================================== }

Procedure AddMenu(Const Caption: String);
Begin
 If MenuCount >= 16 Then Exit;
 Inc(MenuCount);
 Menus[MenuCount].Caption := Caption;
 Menus[MenuCount].Count   := 0;
End;

Procedure AddMenuItem(M: Integer; Const Caption, Shortcut: String;
                      IsSep: Boolean; Action: Integer);
Var C: Integer;
Begin
 If (M < 1) Or (M > MenuCount) Then Exit;
 If Menus[M].Count >= 24 Then Exit;
 Inc(Menus[M].Count);
 C := Menus[M].Count;
 Menus[M].Items[C].Caption  := Caption;
 Menus[M].Items[C].Shortcut := Shortcut;
 Menus[M].Items[C].IsSep    := IsSep;
 Menus[M].Items[C].Action   := Action;
 Menus[M].Items[C].Enabled  := True;
 Menus[M].Items[C].Checked  := False;
End;

{ Menus de la version DOS, ecrits pour la barre de menus de PM : la lettre
  qui suit ~ est le mnemonique d'OS/2, le raccourci est affiche a droite
  (separe par une tabulation). Les choix de l'original sont tous la (ceux
  du mode ruban aussi : cle primaire, ajouter et supprimer un champ), plus
  quelques choix qui completent les fonctions a implementer. }
Procedure InitMenus;
Begin
 MenuCount := 0;
 AddMenu('~Fichier');
 AddMenu('~Edition');
 AddMenu('~Affichage');
 AddMenu('~Ins'#130'rer');
 AddMenu('F~ormat');
 AddMenu('En~registrements');
 AddMenu('O~utils');
 AddMenu('Fe~n'#136'tre');
 AddMenu('Ai~de');

 AddMenuItem(1, '~Nouvelle base...',          'Ctrl+N',   False, ACT_NEW);
 AddMenuItem(1, '~Ouvrir...',                 'Ctrl+O',   False, ACT_OPEN);
 AddMenuItem(1, '~Fermer',                    '',         False, ACT_CLOSE);
 AddMenuItem(1, '',                           '',         True,  0);
 AddMenuItem(1, '~Enregistrer',               'Ctrl+S',   False, ACT_SAVE);
 AddMenuItem(1, 'Enregistrer ~sous...',       'F12',      False, ACT_SAVEAS);
 AddMenuItem(1, '',                           '',         True,  0);
 AddMenuItem(1, '~Importer CSV...',           '',         False, ACT_IMPORT_CSV);
 AddMenuItem(1, 'E~xporter CSV...',           '',         False, ACT_EXPORT_CSV);
 AddMenuItem(1, '',                           '',         True,  0);
 AddMenuItem(1, 'Im~primer...',               'Ctrl+P',   False, ACT_PRINT);
 AddMenuItem(1, '',                           '',         True,  0);
 AddMenuItem(1, '~Quitter',                   'Alt+F4',   False, ACT_QUIT);

 AddMenuItem(2, '~Annuler',                   'Ctrl+Z',   False, ACT_UNDO);
 AddMenuItem(2, '~R'#130'tablir',             'Ctrl+Y',   False, ACT_REDO);
 AddMenuItem(2, '',                           '',         True,  0);
 AddMenuItem(2, 'Co~uper',                    'Ctrl+X',   False, ACT_CUT);
 AddMenuItem(2, '~Copier',                    'Ctrl+C',   False, ACT_COPY);
 AddMenuItem(2, 'C~oller',                    'Ctrl+V',   False, ACT_PASTE);
 AddMenuItem(2, '~Supprimer',                 'Suppr',    False, ACT_DELETE);
 AddMenuItem(2, '',                           '',         True,  0);
 AddMenuItem(2, 'Rec~hercher...',             'Ctrl+F',   False, ACT_FIND);
 AddMenuItem(2, 'Rechercher le sui~vant',     'F3',       False, ACT_FIND_NEXT);
 AddMenuItem(2, 'Re~mplacer...',              'Ctrl+H',   False, ACT_REPLACE);
 AddMenuItem(2, 'A~tteindre...',              'F5',       False, ACT_GOTO_REC);
 AddMenuItem(2, 'S'#130'lectionner ~tout',    'Ctrl+A',   False, ACT_SELECTALL);
 AddMenuItem(2, '',                           '',         True,  0);
 AddMenuItem(2, 'Re~nommer l''objet...',      '',         False, ACT_RENAME_OBJ);
 AddMenuItem(2, 'Supprimer l''ob~jet',        '',         False, ACT_DELETE_OBJ);

 AddMenuItem(3, 'Fen'#136'tre ~Base de donn'#130'es', 'F11', False, ACT_VIEW_NAV);
 AddMenuItem(3, '',                           '',         True,  0);
 AddMenuItem(3, '~Feuille de donn'#130'es',   '',         False, ACT_VIEW_DSHEET);
 AddMenuItem(3, 'Mode ~Cr'#130'ation',        '',         False, ACT_VIEW_DESIGN);
 AddMenuItem(3, 'Mode ~Requ'#136'te',         '',         False, ACT_VIEW_QUERY);
 AddMenuItem(3, 'Mode ~SQL',                  '',         False, ACT_SQL_VIEW);
 AddMenuItem(3, 'Mode F~ormulaire',           '',         False, ACT_VIEW_FORM);
 AddMenuItem(3, 'Mode ~Etat',                 '',         False, ACT_VIEW_REPORT);

 AddMenuItem(4, 'Nouvelle ~table',            '',         False, ACT_NEW_TABLE);
 AddMenuItem(4, 'Nouvelle ~requ'#136'te',     '',         False, ACT_NEW_QUERY);
 AddMenuItem(4, 'Nouveau ~formulaire',        '',         False, ACT_NEW_FORM);
 AddMenuItem(4, 'Nouvel ~'#130'tat',          '',         False, ACT_NEW_REPORT);
 AddMenuItem(4, '',                           '',         True,  0);
 AddMenuItem(4, 'Nouvel ~enregistrement',     'Ctrl++',   False, ACT_NEW_REC);
 AddMenuItem(4, '~Image...',                  '',         False, ACT_INS_PIC);

 AddMenuItem(5, '~Police...',                 '',         False, ACT_FONT);
 AddMenuItem(5, '~Cellules...',               '',         False, ACT_CELLS);
 AddMenuItem(5, '~Hauteur de ligne...',       '',         False, ACT_ROWH);
 AddMenuItem(5, '~Largeur de colonne...',     '',         False, ACT_COLW);
 AddMenuItem(5, '',                           '',         True,  0);
 AddMenuItem(5, 'Cl'#130' p~rimaire',         '',         False, ACT_TABLE_KEY);
 AddMenuItem(5, '~Ajouter un champ',          'Inser',    False, ACT_TABLE_ADDF);
 AddMenuItem(5, '~Supprimer un champ',        'Suppr',    False, ACT_TABLE_DELF);

 AddMenuItem(6, '~Premier',                   'Ctrl+Home',False, ACT_FIRST_REC);
 AddMenuItem(6, 'P~r'#130'c'#130'dent',       'PgUp',     False, ACT_PREV_REC);
 AddMenuItem(6, '~Suivant',                   'PgDn',     False, ACT_NEXT_REC);
 AddMenuItem(6, '~Dernier',                   'Ctrl+End', False, ACT_LAST_REC);
 AddMenuItem(6, '',                           '',         True,  0);
 AddMenuItem(6, '~Nouveau',                   'Ctrl++',   False, ACT_INS_REC);
 AddMenuItem(6, 'S~upprimer',                 'Ctrl+-',   False, ACT_DEL_REC);
 AddMenuItem(6, '~Enregistrer',               'Maj+Entr'#130'e', False, ACT_SAVE_REC);
 AddMenuItem(6, '',                           '',         True,  0);
 AddMenuItem(6, '~Tri croissant',             '',         False, ACT_SORT_ASC);
 AddMenuItem(6, 'Tri d'#130'~croissant',      '',         False, ACT_SORT_DESC);
 AddMenuItem(6, '~Filtre / Tri...',           '',         False, ACT_FILTER);

 AddMenuItem(7, '~Relations...',              '',         False, ACT_REL_EDIT);
 AddMenuItem(7, '~Ex'#130'cuter la requ'#136'te', 'F5',    False, ACT_RUN_QUERY);
 AddMenuItem(7, 'Ex'#130'cuter ~SQL...',      '',         False, ACT_RUN_SQL);
 AddMenuItem(7, '',                           '',         True,  0);
 AddMenuItem(7, 'Ra~pports...',               '',         False, ACT_REPORTS);

 AddMenuItem(8, 'Fen'#136'tre ~Base de donn'#130'es', 'F11', False, ACT_VIEW_NAV);

 AddMenuItem(9, '~Rubriques d''aide',         'F1',       False, ACT_HELP_TOPIC);
 AddMenuItem(9, '',                           '',         True,  0);
 AddMenuItem(9, '~A propos d''Acc'#138's...', '',         False, ACT_HELP_ABOUT);
End;

{ barre de menus de PM construite a partir de la table des menus : choix I
  du menu M = identificateur 100 + 32 * M + I ; sous-menu M = 900 + M }
Procedure BuildMenuBar;
Var M, I, K, H0, H1: Integer; S: String;
Begin
 MenuLen := 0;
 MnemoKeys := '';
 H0 := MnOpen;
 For M := 1 To MenuCount Do Begin
  S := Menus[M].Caption;
  K := Pos('~', S);
  If (K > 0) And (K < Length(S)) Then MnemoKeys := MnemoKeys + UpCase(S[K + 1]);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 900 + M, S);
  H1 := MnOpen;
  For I := 1 To Menus[M].Count Do
   If Menus[M].Items[I].IsSep Then MnItem(MIS_SEPARATOR, 0, 100 + 32 * M + I, '')
   Else Begin
    S := Menus[M].Items[I].Caption;
    If Menus[M].Items[I].Shortcut <> '' Then S := S + #9 + Menus[M].Items[I].Shortcut;
    MnItem(MIS_TEXT, 0, 100 + 32 * M + I, S);
   End;
  MnClose(H1, Menus[M].Count);
 End;
 MnClose(H0, MenuCount);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure UpdateMenuState; Forward;

{ ouverture d'un menu de PM : choix grises et coches selon la vue }
Procedure MenuInit(M: LongInt);
Var I: Integer;
Begin
 M := M - 900;
 If (M < 1) Or (M > MenuCount) Then Exit;
 { la souris a quitte la zone client : plus de bulle d'outil }
 If ToolHover <> 0 Then Begin
  ToolHover := 0; NeedMenuRedraw := True; NeedStatRedraw := True;
 End;
 UpdateMenuState;
 For I := 1 To Menus[M].Count Do
  If Not Menus[M].Items[I].IsSep Then Begin
   MnAttr(100 + 32 * M + I, MIA_DISABLED, Not Menus[M].Items[I].Enabled);
   MnAttr(100 + 32 * M + I, MIA_CHECKED, Menus[M].Items[I].Checked);
  End;
End;

{ ====================================================================== }
{                       ICONES VECTORIELLES 18x18                        }
{ ====================================================================== }

Procedure IconSetColor(C: Integer);
Begin If RibbonInk>=0 Then C:=RibbonInk;SetColor(C);End;
Procedure IconSetFillStyle(Style,C: Integer);
Begin If RibbonInk>=0 Then C:=RibbonInk;SetFillStyle(Style,C);End;
Procedure IconFillBox(X1,Y1,X2,Y2,C: Integer);
Begin
 If RibbonInk>=0 Then Begin C:=CLR_MENU_BG;If RibbonInk=CLR_WHITE Then C:=CLR_MENU_SEL_BG;End;
 FillBox(X1,Y1,X2,Y2,C);
End;
Procedure IconHLine(X1,X2,Y,C: Integer);
Begin If RibbonInk>=0 Then C:=RibbonInk;HLine(X1,X2,Y,C);End;
Procedure IconVLine(X,Y1,Y2,C: Integer);
Begin If RibbonInk>=0 Then C:=RibbonInk;VLine(X,Y1,Y2,C);End;

Procedure IconNew(X, Y: Integer);
Begin
 { Page blanche avec coin replie }
 IconFillBox(X + 3, Y + 1, X + 12, Y + 16, CLR_WHITE);
 IconSetColor(CLR_BLACK);
 Rectangle(X + 3, Y + 1, X + 12, Y + 16);
 Line(X + 9, Y + 1, X + 12, Y + 4);
 Line(X + 9, Y + 1, X + 9, Y + 4);
 Line(X + 9, Y + 4, X + 12, Y + 4);
 IconHLine(X + 5, X + 10, Y + 7, CLR_DGRAY);
 IconHLine(X + 5, X + 10, Y + 9, CLR_DGRAY);
 IconHLine(X + 5, X + 10, Y + 11, CLR_DGRAY);
End;

Procedure IconOpen(X, Y: Integer);
Begin
 { Dossier ouvert jaune }
 IconSetColor(CLR_BLACK);
 IconFillBox(X + 1, Y + 5, X + 15, Y + 14, CLR_YELLOW);
 Rectangle(X + 1, Y + 5, X + 15, Y + 14);
 Line(X + 1, Y + 5, X + 4, Y + 3);
 Line(X + 4, Y + 3, X + 8, Y + 3);
 Line(X + 8, Y + 3, X + 9, Y + 5);
 IconHLine(X + 2, X + 14, Y + 7, CLR_BROWN);
End;

Procedure IconSave(X, Y: Integer);
Begin
 { Disquette }
 IconFillBox(X + 2, Y + 2, X + 15, Y + 15, CLR_BLUE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 2, X + 15, Y + 15);
 IconFillBox(X + 5, Y + 2, X + 12, Y + 6, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 5, Y + 2, X + 12, Y + 6);
 IconFillBox(X + 9, Y + 3, X + 11, Y + 5, CLR_BLACK);
 IconFillBox(X + 4, Y + 9, X + 13, Y + 14, CLR_WHITE);
End;

Procedure IconPrint(X, Y: Integer);
Begin
 IconFillBox(X + 4, Y + 2, X + 13, Y + 6, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 4, Y + 2, X + 13, Y + 6);
 IconFillBox(X + 1, Y + 6, X + 16, Y + 12, CLR_LGRAY);
 IconSetColor(CLR_BLACK); Rectangle(X + 1, Y + 6, X + 16, Y + 12);
 IconFillBox(X + 4, Y + 12, X + 13, Y + 15, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 4, Y + 12, X + 13, Y + 15);
 PutPixel(X + 13, Y + 8, CLR_GREEN);
End;

Procedure IconCut(X, Y: Integer);
Begin
 { Ciseaux }
 IconSetColor(CLR_BLACK);
 Line(X + 3, Y + 3, X + 13, Y + 13);
 Line(X + 13, Y + 3, X + 3, Y + 13);
 IconSetColor(CLR_RED);
 Circle(X + 4, Y + 14, 2);
 Circle(X + 12, Y + 14, 2);
End;

Procedure IconCopy(X, Y: Integer);
Begin
 IconFillBox(X + 5, Y + 3, X + 13, Y + 14, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 5, Y + 3, X + 13, Y + 14);
 IconFillBox(X + 2, Y + 6, X + 10, Y + 16, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 6, X + 10, Y + 16);
End;

Procedure IconPaste(X, Y: Integer);
Begin
 IconFillBox(X + 5, Y + 2, X + 12, Y + 4, CLR_BROWN);
 IconFillBox(X + 3, Y + 4, X + 14, Y + 15, CLR_YELLOW);
 IconSetColor(CLR_BLACK); Rectangle(X + 3, Y + 4, X + 14, Y + 15);
 IconFillBox(X + 5, Y + 7, X + 12, Y + 13, CLR_WHITE);
End;

Procedure IconUndo(X, Y: Integer);
Begin
 IconSetColor(CLR_BLUE);
 Arc(X + 9, Y + 11, 30, 200, 6);
 Line(X + 3, Y + 11, X + 3, Y + 5);
 Line(X + 3, Y + 5, X + 7, Y + 5);
 Line(X + 3, Y + 5, X + 5, Y + 3);
 Line(X + 3, Y + 5, X + 5, Y + 7);
End;

Procedure IconRedo(X, Y: Integer);
Begin
 IconSetColor(CLR_BLUE);
 Arc(X + 9, Y + 11, 0, 150, 6);
 Line(X + 15, Y + 11, X + 15, Y + 5);
 Line(X + 11, Y + 5, X + 15, Y + 5);
 Line(X + 15, Y + 5, X + 13, Y + 3);
 Line(X + 15, Y + 5, X + 13, Y + 7);
End;

Procedure IconFind(X, Y: Integer);
Begin
 IconSetColor(CLR_BLACK);
 Circle(X + 7, Y + 7, 5);
 Line(X + 11, Y + 11, X + 15, Y + 15);
 Line(X + 12, Y + 11, X + 15, Y + 14);
End;

Procedure IconTable(X, Y: Integer);
Begin
 IconFillBox(X + 2, Y + 2, X + 15, Y + 15, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 2, X + 15, Y + 15);
 IconFillBox(X + 2, Y + 2, X + 15, Y + 5, CLR_LBLUE);
 IconSetColor(CLR_BLACK);
 IconHLine(X + 2, X + 15, Y + 8, CLR_DGRAY);
 IconHLine(X + 2, X + 15, Y + 11, CLR_DGRAY);
 IconVLine(X + 8, Y + 2, Y + 15, CLR_DGRAY);
End;

Procedure IconQuery(X, Y: Integer);
Begin
 IconFillBox(X + 2, Y + 2, X + 15, Y + 15, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 2, X + 15, Y + 15);
 IconFillBox(X + 2, Y + 2, X + 15, Y + 5, CLR_LBLUE);
 IconSetColor(CLR_RED);
 Line(X + 4, Y + 14, X + 10, Y + 8);
 Line(X + 5, Y + 14, X + 11, Y + 8);
End;

Procedure IconForm(X, Y: Integer);
Begin
 IconFillBox(X + 2, Y + 2, X + 15, Y + 15, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 2, X + 15, Y + 15);
 IconFillBox(X + 2, Y + 2, X + 15, Y + 5, CLR_LBLUE);
 IconSetColor(CLR_DGRAY);
 Rectangle(X + 4, Y + 7, X + 13, Y + 9);
 Rectangle(X + 4, Y + 11, X + 13, Y + 13);
End;

Procedure IconReport(X, Y: Integer);
Begin
 IconFillBox(X + 3, Y + 2, X + 14, Y + 16, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 3, Y + 2, X + 14, Y + 16);
 IconSetColor(CLR_DGRAY);
 IconHLine(X + 5, X + 12, Y + 5, CLR_DGRAY);
 IconHLine(X + 5, X + 12, Y + 7, CLR_DGRAY);
 IconHLine(X + 5, X + 12, Y + 9, CLR_DGRAY);
 IconHLine(X + 5, X + 12, Y + 11, CLR_DGRAY);
 IconHLine(X + 5, X + 12, Y + 13, CLR_DGRAY);
End;

Procedure IconDesign(X, Y: Integer);
Begin
 { Regle + crayon }
 IconSetColor(CLR_BLUE);
 Line(X + 2, Y + 14, X + 15, Y + 14);
 Line(X + 2, Y + 15, X + 15, Y + 15);
 IconSetColor(CLR_BROWN);
 Line(X + 4, Y + 2, X + 14, Y + 12);
 Line(X + 5, Y + 2, X + 15, Y + 12);
 PutPixel(X + 3, Y + 3, CLR_BLACK);
 PutPixel(X + 4, Y + 3, CLR_BLACK);
End;

Procedure IconDSheet(X, Y: Integer);
Begin
 IconTable(X, Y);
 IconSetColor(CLR_RED);
 Rectangle(X + 9, Y + 6, X + 14, Y + 10);
End;

Procedure IconRun(X, Y: Integer);
Begin
 { Triangle play vert }
 IconSetFillStyle(1, CLR_LGREEN);
 Bar(X + 4, Y + 3, X + 5, Y + 14);
 IconSetColor(CLR_GREEN);
 Line(X + 4, Y + 3, X + 14, Y + 9);
 Line(X + 4, Y + 14, X + 14, Y + 9);
 Line(X + 5, Y + 4, X + 13, Y + 9);
 Line(X + 5, Y + 13, X + 13, Y + 9);
End;

Procedure IconRel(X, Y: Integer);
Begin
 IconTable(X, Y);
 IconFillBox(X + 10, Y + 9, X + 16, Y + 16, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 10, Y + 9, X + 16, Y + 16);
 Line(X + 8, Y + 13, X + 10, Y + 13);
End;

Procedure IconKey(X, Y: Integer);
Begin
 { Cle jaune }
 IconSetColor(CLR_YELLOW);
 Circle(X + 5, Y + 9, 3);
 Line(X + 8, Y + 9, X + 15, Y + 9);
 Line(X + 13, Y + 9, X + 13, Y + 12);
 Line(X + 15, Y + 9, X + 15, Y + 12);
End;

Procedure IconInsRec(X, Y: Integer);
Begin
 IconTable(X, Y);
 IconSetColor(CLR_LGREEN);
 Line(X + 13, Y + 4, X + 13, Y + 10);
 Line(X + 10, Y + 7, X + 16, Y + 7);
End;

Procedure IconDelRec(X, Y: Integer);
Begin
 IconTable(X, Y);
 IconSetColor(CLR_RED);
 Line(X + 10, Y + 4, X + 16, Y + 10);
 Line(X + 16, Y + 4, X + 10, Y + 10);
End;

Procedure IconArrow(X, Y, Dir: Integer);
{ Dir: 0=first, 1=prev, 2=next, 3=last }
Begin
 IconSetColor(CLR_BLACK);
 Case Dir Of
  0: Begin
      Line(X + 4, Y + 4, X + 4, Y + 14);
      Line(X + 5, Y + 4, X + 5, Y + 14);
      Line(X + 6, Y + 9, X + 12, Y + 4);
      Line(X + 6, Y + 9, X + 12, Y + 14);
      Line(X + 6, Y + 9, X + 12, Y + 9);
     End;
  1: Begin
      Line(X + 4, Y + 9, X + 10, Y + 4);
      Line(X + 4, Y + 9, X + 10, Y + 14);
      Line(X + 4, Y + 9, X + 14, Y + 9);
     End;
  2: Begin
      Line(X + 4, Y + 9, X + 14, Y + 9);
      Line(X + 14, Y + 9, X + 8, Y + 4);
      Line(X + 14, Y + 9, X + 8, Y + 14);
     End;
  3: Begin
      Line(X + 13, Y + 4, X + 13, Y + 14);
      Line(X + 14, Y + 4, X + 14, Y + 14);
      Line(X + 6, Y + 4, X + 12, Y + 9);
      Line(X + 6, Y + 14, X + 12, Y + 9);
      Line(X + 6, Y + 9, X + 12, Y + 9);
     End;
 End;
End;

Procedure IconSort(X, Y: Integer; Asc: Boolean);
Begin
 IconSetColor(CLR_BLACK);
 If Asc Then Begin
  OutTextXY(X + 3, Y + 2, 'A');
  OutTextXY(X + 3, Y + 9, 'Z');
  Line(X + 11, Y + 3, X + 11, Y + 14);
  Line(X + 9, Y + 12, X + 11, Y + 14);
  Line(X + 13, Y + 12, X + 11, Y + 14);
 End
 Else Begin
  OutTextXY(X + 3, Y + 2, 'Z');
  OutTextXY(X + 3, Y + 9, 'A');
  Line(X + 11, Y + 14, X + 11, Y + 3);
  Line(X + 9, Y + 5, X + 11, Y + 3);
  Line(X + 13, Y + 5, X + 11, Y + 3);
 End;
End;

Procedure IconFilter(X, Y: Integer);
Begin
 IconSetColor(CLR_DGRAY);
 Line(X + 2, Y + 3, X + 14, Y + 3);
 Line(X + 4, Y + 6, X + 12, Y + 6);
 Line(X + 6, Y + 9, X + 10, Y + 9);
 Line(X + 7, Y + 12, X + 9, Y + 12);
 PutPixel(X + 8, Y + 15, CLR_DGRAY);
End;

Procedure IconHelp(X, Y: Integer);
Begin
 IconSetColor(CLR_YELLOW);
 IconSetFillStyle(1, CLR_BLUE);
 FillEllipse(X + 8, Y + 9, 6, 6);
 IconSetColor(CLR_WHITE);
 OutTextXY(X + 5, Y + 5, '?');
End;

Procedure IconPic(X, Y: Integer);
Begin
 IconFillBox(X + 2, Y + 3, X + 15, Y + 14, CLR_WHITE);
 IconSetColor(CLR_BLACK); Rectangle(X + 2, Y + 3, X + 15, Y + 14);
 IconSetFillStyle(1, CLR_YELLOW); FillEllipse(X + 6, Y + 7, 2, 2);
 IconSetColor(CLR_GREEN);
 Line(X + 3, Y + 13, X + 8, Y + 8);
 Line(X + 8, Y + 8, X + 12, Y + 11);
 Line(X + 12, Y + 11, X + 14, Y + 9);
End;

Procedure DrawIcon(IconId, X, Y: Integer);
Begin
 Case IconId Of
  ICO_NEW:    IconNew(X, Y);
  ICO_OPEN:   IconOpen(X, Y);
  ICO_SAVE:   IconSave(X, Y);
  ICO_PRINT:  IconPrint(X, Y);
  ICO_CUT:    IconCut(X, Y);
  ICO_COPY:   IconCopy(X, Y);
  ICO_PASTE:  IconPaste(X, Y);
  ICO_UNDO:   IconUndo(X, Y);
  ICO_REDO:   IconRedo(X, Y);
  ICO_FIND:   IconFind(X, Y);
  ICO_TABLE:  IconTable(X, Y);
  ICO_QUERY:  IconQuery(X, Y);
  ICO_FORM:   IconForm(X, Y);
  ICO_REPORT: IconReport(X, Y);
  ICO_DESIGN: IconDesign(X, Y);
  ICO_DSHEET: IconDSheet(X, Y);
  ICO_RUN:    IconRun(X, Y);
  ICO_REL:    IconRel(X, Y);
  ICO_KEY:    IconKey(X, Y);
  ICO_INSREC: IconInsRec(X, Y);
  ICO_DELREC: IconDelRec(X, Y);
  ICO_FIRST:  IconArrow(X, Y, 0);
  ICO_PREV:   IconArrow(X, Y, 1);
  ICO_NEXT:   IconArrow(X, Y, 2);
  ICO_LAST:   IconArrow(X, Y, 3);
  ICO_SORTA:  IconSort(X, Y, True);
  ICO_SORTD:  IconSort(X, Y, False);
  ICO_FILTER: IconFilter(X, Y);
  ICO_HELP:   IconHelp(X, Y);
  ICO_PIC:    IconPic(X, Y);
 End;
End;

{ ====================================================================== }
{                       BARRE D'OUTILS                                   }
{ ====================================================================== }

Procedure AddTool(Icon: Integer; Const Hint: String; Action: Integer);
Begin
 If ToolCount >= 40 Then Exit;
 Inc(ToolCount);
 Tools[ToolCount].Icon    := Icon;
 Tools[ToolCount].Hint    := Hint;
 Tools[ToolCount].Action  := Action;
 Tools[ToolCount].IsSep   := False;
 Tools[ToolCount].Enabled := True;
End;

Procedure AddToolSep;
Begin
 If ToolCount >= 40 Then Exit;
 Inc(ToolCount);
 Tools[ToolCount].IsSep   := True;
 Tools[ToolCount].Enabled := False;
End;

Procedure InitTools;
Var I, X, Y: Integer;
Begin
 ToolCount := 0;
 AddTool(ICO_NEW,    'Nouvelle base',           ACT_NEW);
 AddTool(ICO_OPEN,   'Ouvrir...',               ACT_OPEN);
 AddTool(ICO_SAVE,   'Enregistrer',             ACT_SAVE);
 AddTool(ICO_PRINT,  'Imprimer',                ACT_PRINT);
 AddToolSep;
 AddTool(ICO_CUT,    'Couper',                  ACT_CUT);
 AddTool(ICO_COPY,   'Copier',                  ACT_COPY);
 AddTool(ICO_PASTE,  'Coller',                  ACT_PASTE);
 AddToolSep;
 AddTool(ICO_UNDO,   'Annuler',                 ACT_UNDO);
 AddTool(ICO_REDO,   'R'#130'tablir',                ACT_REDO);
 AddTool(ICO_FIND,   'Rechercher',              ACT_FIND);
 AddToolSep;
 AddTool(ICO_DSHEET, 'Feuille de donn'#130'es',      ACT_VIEW_DSHEET);
 AddTool(ICO_DESIGN, 'Mode Creation',           ACT_VIEW_DESIGN);
 AddTool(ICO_RUN,    'Ex'#130'cuter requ'#136'te',        ACT_RUN_QUERY);
 AddTool(ICO_KEY,    'Cl'#130' primaire',            ACT_TABLE_KEY);
 AddTool(ICO_REL,    'Relations',               ACT_REL_EDIT);
 AddToolSep;
 AddTool(ICO_INSREC, 'Nouvel enregistrement',   ACT_INS_REC);
 AddTool(ICO_DELREC, 'Supprimer enregistrement',ACT_DEL_REC);
 AddTool(ICO_FIRST,  'Premier',                 ACT_FIRST_REC);
 AddTool(ICO_PREV,   'Pr'#130'c'#130'dent',               ACT_PREV_REC);
 AddTool(ICO_NEXT,   'Suivant',                 ACT_NEXT_REC);
 AddTool(ICO_LAST,   'Dernier',                 ACT_LAST_REC);
 AddToolSep;
 AddTool(ICO_SORTA,  'Tri croissant',           ACT_SORT_ASC);
 AddTool(ICO_SORTD,  'Tri d'#130'croissant',         ACT_SORT_DESC);
 AddTool(ICO_FILTER, 'Filtre',                  ACT_FILTER);
 AddToolSep;
 AddTool(ICO_PIC,    'Ins'#130'rer une image',       ACT_INS_PIC);
 AddToolSep;
 AddTool(ICO_HELP,   'Aide',                    ACT_HELP_TOPIC);

 ToolY1 := MENU_H;
 ToolY2 := MENU_H + TOOL_H - 1;
 X := 4;
 Y := ToolY1 + 2;
 For I := 1 To ToolCount Do Begin
  If Tools[I].IsSep Then Begin
   Tools[I].X1 := X; Tools[I].Y1 := Y;
   Tools[I].X2 := X + 4; Tools[I].Y2 := Y + 19;
   X := X + 6;
  End
  Else Begin
   Tools[I].X1 := X; Tools[I].Y1 := Y;
   Tools[I].X2 := X + 19; Tools[I].Y2 := Y + 19;
   X := X + 21;
  End;
 End;
End;

{ OS/2 : barre d'outils grise, boutons en relief (enfonces pendant le
  clic), comme les barres d'outils des programmes d'OS/2 Warp }
Procedure DrawToolbar;
Var I: Integer;
Begin
 HideMouse;
 FillBox(0, ToolY1, SCREEN_W - 1, ToolY2, CLR_WIN_BG);
 HLine(0, SCREEN_W - 1, ToolY1, CLR_WIN_HI);
 HLine(0, SCREEN_W - 1, ToolY2, CLR_WIN_LO);
 For I := 1 To ToolCount Do Begin
  If Tools[I].IsSep Then Begin
   VLine(Tools[I].X1 + 1, Tools[I].Y1 + 2, Tools[I].Y2 - 2, CLR_WIN_LO);
   VLine(Tools[I].X1 + 2, Tools[I].Y1 + 2, Tools[I].Y2 - 2, CLR_WIN_HI);
  End
  Else Begin
   If (I = ToolHover) And LeftDown Then
    DrawSunken(Tools[I].X1, Tools[I].Y1, Tools[I].X2, Tools[I].Y2,
               CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO)
   Else Begin
    DrawRaised(Tools[I].X1, Tools[I].Y1, Tools[I].X2, Tools[I].Y2,
               CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
    HLine(Tools[I].X1 + 1, Tools[I].X2 - 1, Tools[I].Y2 - 1, CLR_DGRAY);
    VLine(Tools[I].X2 - 1, Tools[I].Y1 + 1, Tools[I].Y2 - 1, CLR_DGRAY);
   End;
   DrawIcon(Tools[I].Icon, Tools[I].X1 + 1, Tools[I].Y1 + 1);
  End;
 End;
 ShowMouse;
End;

Function ToolAtXY(X, Y: LongInt): Integer;
Var I: Integer;
Begin
 ToolAtXY := 0;
 For I := 1 To ToolCount Do
  If Not Tools[I].IsSep Then
   If InRect(X, Y, Tools[I].X1, Tools[I].Y1, Tools[I].X2, Tools[I].Y2) Then Begin
    ToolAtXY := I; Exit;
   End;
End;

{ ====================================================================== }
{                       BARRE D'ETAT                                     }
{ ====================================================================== }

Procedure DrawStatusBar;
Var Y1, Y2: Integer; S: String;
Begin
 HideMouse;
 Y1 := SCREEN_H - STAT_H;
 Y2 := SCREEN_H - 1;
 { OS/2 : barre d'etat grise a deux cases en creux }
 FillBox(0, Y1, SCREEN_W - 1, Y2, CLR_STATUS_BG);
 HLine(0, SCREEN_W - 1, Y1, CLR_WIN_HI);
 DrawSunken(2, Y1 + 1, SCREEN_W - 132, Y2 - 1, CLR_STATUS_BG, CLR_WIN_HI, CLR_WIN_LO);
 DrawSunken(SCREEN_W - 128, Y1 + 1, SCREEN_W - 3, Y2 - 1, CLR_STATUS_BG, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_STATUS_FG);
 If (ToolHover > 0) And (ToolHover <= ToolCount) And (Not Tools[ToolHover].IsSep) Then
  S := Tools[ToolHover].Hint
 Else S := StatusMsg;
 If Length(S) > 62 Then S := Copy(S, 1, 61) + '.';
 OutTextXY(6, Y1 + 3, S);
 { Indicateur enregistrement courant a droite }
 S := '';
 If ((CurView = VIEW_DSHEET) Or (CurView = VIEW_FORM)) And (CurTblIdx > 0) And
    (CurTblIdx <= DB.TblCount) And (DB.Tables[CurTblIdx] <> Nil) Then
  S := 'Enr ' + IntToStr(CurRecIdx) + ' / ' +
       IntToStr(DB.Tables[CurTblIdx]^.RecCount)
 Else If DB.Dirty Then S := 'Modifi'#130'e'
 Else S := 'Pr'#136't';
 OutTextXY(SCREEN_W - TextWidth(S) - 10, Y1 + 3, S);
 ShowMouse;
End;

{ ====================================================================== }
{                       GESTION DE LA BASE                               }
{ ====================================================================== }

Procedure InitDatabase;
Begin
 FillChar(DB, SizeOf(DB), 0);
 DB.Name      := 'Base1';
 DB.Title     := 'Nouvelle base de donn'#130'es';
 DB.Author    := 'Sylvain Maltais';
 DB.Company   := 'Gladir.com';
 DB.FileName  := '';
 DB.TblCount  := 0;
 DB.QryCount  := 0;
 DB.FrmCount  := 0;
 DB.RptCount  := 0;
 DB.IdxCount  := 0;
 DB.RelCount  := 0;
 DB.Dirty     := False;
End;

Function NewTable(Const Name: String): Integer;
Var T: PTable;
Begin
 NewTable := 0;
 If DB.TblCount >= MAX_TABLES Then Exit;
 GetMem(T, SizeOf(TTable));
 FillChar(T^, SizeOf(TTable), 0);
 T^.Name        := Name;
 T^.FldCount    := 0;
 T^.RecCount    := 0;
 T^.NextAutoNum := 1;
 Inc(DB.TblCount);
 DB.Tables[DB.TblCount] := T;
 NewTable := DB.TblCount;
End;

Procedure AddField(TIdx: Integer; Const FName: String; FT: Byte; Size: Word);
Var T: PTable; F: Integer;
Begin
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 If T^.FldCount >= MAX_FIELDS Then Exit;
 Inc(T^.FldCount);
 F := T^.FldCount;
 FillChar(T^.Fields[F], SizeOf(TField), 0);
 T^.Fields[F].Name      := FName;
 T^.Fields[F].FType     := FT;
 T^.Fields[F].Size      := Size;
 T^.Fields[F].AllowNull := True;
End;

Function NewRecord(TIdx: Integer): Integer;
Var T: PTable; R: PRecord;
Begin
 NewRecord := 0;
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 If T^.RecCount >= MAX_RECORDS Then Exit;
 GetMem(R, SizeOf(TRecordData));
 FillChar(R^, SizeOf(TRecordData), 0);
 Inc(T^.RecCount);
 T^.Records[T^.RecCount] := R;
 NewRecord := T^.RecCount;
End;

Procedure FreeDatabase;
Var I, J: Integer; T: PTable;
Begin
 For I := 1 To DB.TblCount Do Begin
  T := DB.Tables[I];
  If T <> Nil Then Begin
   For J := 1 To T^.RecCount Do
    If T^.Records[J] <> Nil Then FreeMem(T^.Records[J], SizeOf(TRecordData));
   FreeMem(T, SizeOf(TTable));
   DB.Tables[I] := Nil;
  End;
 End;
 DB.TblCount := 0;
 For I := 1 To DB.QryCount Do
  If DB.Queries[I] <> Nil Then FreeMem(DB.Queries[I], SizeOf(TQuery));
 DB.QryCount := 0;
 For I := 1 To DB.FrmCount Do
  If DB.Forms[I] <> Nil Then FreeMem(DB.Forms[I], SizeOf(TForm));
 DB.FrmCount := 0;
 For I := 1 To DB.RptCount Do
  If DB.Reports[I] <> Nil Then FreeMem(DB.Reports[I], SizeOf(TReport));
 DB.RptCount := 0;
 For I := 1 To DB.IdxCount Do
  If DB.Indexes[I] <> Nil Then FreeMem(DB.Indexes[I], SizeOf(TIndex));
 DB.IdxCount := 0;
 For I := 1 To DB.RelCount Do
  If DB.Relations[I] <> Nil Then FreeMem(DB.Relations[I], SizeOf(TRelation));
 DB.RelCount := 0;
End;

Procedure SeedSampleDatabase;
Var T, I: Integer;
Begin
 T := NewTable('Clients');
 AddField(T, 'NoClient',  FT_AUTONUM, 4);
 AddField(T, 'Nom',       FT_TEXT,    40);
 AddField(T, 'Prenom',    FT_TEXT,    30);
 AddField(T, 'Ville',     FT_TEXT,    30);
 AddField(T, 'Telephone', FT_TEXT,    20);
 DB.Tables[T]^.Fields[1].PrimaryKey := True;
 DB.Tables[T]^.Fields[1].Indexed    := 2;
 I := NewRecord(T);
 DB.Tables[T]^.Records[I]^.Values[1] := '1';
 DB.Tables[T]^.Records[I]^.Values[2] := 'Tremblay';
 DB.Tables[T]^.Records[I]^.Values[3] := 'Marie';
 DB.Tables[T]^.Records[I]^.Values[4] := 'Quebec';
 DB.Tables[T]^.Records[I]^.Values[5] := '418-555-0001';
 I := NewRecord(T);
 DB.Tables[T]^.Records[I]^.Values[1] := '2';
 DB.Tables[T]^.Records[I]^.Values[2] := 'Lavoie';
 DB.Tables[T]^.Records[I]^.Values[3] := 'Jean';
 DB.Tables[T]^.Records[I]^.Values[4] := 'Montreal';
 DB.Tables[T]^.Records[I]^.Values[5] := '514-555-0002';
 I := NewRecord(T);
 DB.Tables[T]^.Records[I]^.Values[1] := '3';
 DB.Tables[T]^.Records[I]^.Values[2] := 'Bouchard';
 DB.Tables[T]^.Records[I]^.Values[3] := 'Sophie';
 DB.Tables[T]^.Records[I]^.Values[4] := 'Gatineau';
 DB.Tables[T]^.Records[I]^.Values[5] := '819-555-0003';
 DB.Tables[T]^.NextAutoNum := 4;

 T := NewTable('Produits');
 AddField(T, 'NoProduit',   FT_AUTONUM, 4);
 AddField(T, 'Description', FT_TEXT,    50);
 AddField(T, 'PrixUnitaire',FT_CURRENCY,8);
 AddField(T, 'EnStock',     FT_LONG,    4);
 DB.Tables[T]^.Fields[1].PrimaryKey := True;
 DB.Tables[T]^.NextAutoNum := 1;

 T := NewTable('Commandes');
 AddField(T, 'NoCommande', FT_AUTONUM, 4);
 AddField(T, 'NoClient',   FT_LONG,    4);
 AddField(T, 'Date',       FT_DATE,    8);
 AddField(T, 'Montant',    FT_CURRENCY,8);
 DB.Tables[T]^.Fields[1].PrimaryKey := True;
 DB.Tables[T]^.NextAutoNum := 1;

 CurTblIdx  := 1;
 CurRecIdx  := 1;
 CurFldIdx  := 1;
 NavSelObj  := 1;
 CurObjType := OBJ_TABLE;
End;

{ ====================================================================== }
{                       VUE NAVIGATEUR (Fenetre Base de donnees)         }
{ ====================================================================== }

Var
 NavTabY      : Integer;       { y de la rangee d'onglets objets }
 NavListY1    : Integer;
 NavListY2    : Integer;
 NavTabBoxes  : Array[1..6] Of Record X1,Y1,X2,Y2:Integer; End;

Procedure ComputeNavLayout;
Var I, X, W: Integer;
Begin
 { OS/2 : onglets sous le titre de la fenetre interne (ils le
   recouvraient) et largeur de chaque onglet selon son texte }
 NavTabY   := ToolY2 + 20;
 NavListY1 := NavTabY + 22;
 NavListY2 := SCREEN_H - STAT_H - 4;
 X := 110;
 For I := 1 To 6 Do Begin
  Case I Of
   1: W := 62; 2: W := 78; 3: W := 102; 4: W := 54; 5: W := 62;
  Else W := 70;
  End;
  NavTabBoxes[I].X1 := X;
  NavTabBoxes[I].Y1 := NavTabY;
  NavTabBoxes[I].X2 := X + W;
  NavTabBoxes[I].Y2 := NavTabY + 18;
  X := X + W + 2;
 End;
End;

Function NavObjCount(OT: Integer): Integer;
Begin
 Case OT Of
  OBJ_TABLE  : NavObjCount := DB.TblCount;
  OBJ_QUERY  : NavObjCount := DB.QryCount;
  OBJ_FORM   : NavObjCount := DB.FrmCount;
  OBJ_REPORT : NavObjCount := DB.RptCount;
 Else NavObjCount := 0;
 End;
End;

Function NavObjName(OT, Idx: Integer): String;
Begin
 NavObjName := '';
 Case OT Of
  OBJ_TABLE :
   If (Idx >= 1) And (Idx <= DB.TblCount) And (DB.Tables[Idx] <> Nil) Then
    NavObjName := DB.Tables[Idx]^.Name;
  OBJ_QUERY :
   If (Idx >= 1) And (Idx <= DB.QryCount) And (DB.Queries[Idx] <> Nil) Then
    NavObjName := DB.Queries[Idx]^.Name;
  OBJ_FORM  :
   If (Idx >= 1) And (Idx <= DB.FrmCount) And (DB.Forms[Idx] <> Nil) Then
    NavObjName := DB.Forms[Idx]^.Name;
  OBJ_REPORT:
   If (Idx >= 1) And (Idx <= DB.RptCount) And (DB.Reports[Idx] <> Nil) Then
    NavObjName := DB.Reports[Idx]^.Name;
 End;
End;

Function NavObjIcon(OT: Integer): Integer;
Begin
 Case OT Of
  OBJ_TABLE : NavObjIcon := ICO_TABLE;
  OBJ_QUERY : NavObjIcon := ICO_QUERY;
  OBJ_FORM  : NavObjIcon := ICO_FORM;
  OBJ_REPORT: NavObjIcon := ICO_REPORT;
 Else NavObjIcon := ICO_TABLE;
 End;
End;

Procedure DrawNavTab(Idx: Integer; Const Caption: String; Active: Boolean);
Var X1, Y1, X2, Y2: Integer;
Begin
 X1 := NavTabBoxes[Idx].X1; Y1 := NavTabBoxes[Idx].Y1;
 X2 := NavTabBoxes[Idx].X2; Y2 := NavTabBoxes[Idx].Y2;
 If Active Then Begin
  DrawRaised(X1, Y1, X2, Y2 + 2, CLR_WIN_BG, CLR_WIN_HI, CLR_WIN_LO);
  FillBox(X1 + 1, Y2 + 1, X2 - 1, Y2 + 2, CLR_WIN_BG);
 End
 Else
  DrawRaised(X1, Y1 + 2, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 OutTextXY(X1 + 6, Y1 + 6, Caption);
End;

Procedure DrawNavSidePanel;
Var X1, Y1, X2, Y2: Integer;
Begin
 X1 := 0; Y1 := NavTabY;
 X2 := 100; Y2 := NavListY2;
 FillBox(X1, Y1, X2, Y2, CLR_NAV_SIDE);
 SetColor(CLR_WHITE);
 OutTextXY(X1 + 8, Y1 + 10, 'Objets');
 SetColor(CLR_LGRAY);
 Line(X1 + 6, Y1 + 24, X2 - 6, Y1 + 24);
 SetColor(CLR_WHITE);
 { OS/2 : marque > a gauche, libelles complets dans le panneau }
 OutTextXY(X1 + 2, Y1 + 32 + 18 * (CurObjType - 1), '>');
 OutTextXY(X1 + 11, Y1 + 32, 'Tables');
 OutTextXY(X1 + 11, Y1 + 50, 'Requ'#136'tes');
 OutTextXY(X1 + 11, Y1 + 68, 'Formulaires');
 OutTextXY(X1 + 11, Y1 + 86, 'Etats');
End;

Procedure DrawNavList;
Var X1, X2, Y, Yy, I, RowH, N, Vis: Integer;
    Name: String;
Begin
 X1 := 102; X2 := SCREEN_W - 4;
 Y  := NavListY1;
 FillBox(X1, Y, X2, NavListY2, CLR_NAV_BG);
 DrawSunken(X1, Y, X2, NavListY2, CLR_NAV_BG, CLR_WIN_HI, CLR_WIN_LO);

 N := NavObjCount(CurObjType);
 RowH := 22;
 Vis  := (NavListY2 - Y - 4) Div RowH;
 If NavScroll > N - Vis Then NavScroll := N - Vis;
 If NavScroll < 0 Then NavScroll := 0;

 { Boutons d'action en haut a droite }
 DlgBtn(X2 - 254, Y + 4, X2 - 190, Y + 22, 'Ouvrir',     False, False);
 DlgBtn(X2 - 186, Y + 4, X2 - 122, Y + 22, 'Cr'#130'er',      False, False);
 DlgBtn(X2 - 118, Y + 4, X2 -  30, Y + 22, 'Supprimer',  False, False);

 Yy := Y + 32;
 For I := 1 To Vis Do Begin
  If NavScroll + I > N Then Break;
  If NavScroll + I = NavSelObj Then Begin
   FillBox(X1 + 4, Yy - 2, X2 - 4, Yy + RowH - 4, CLR_GRID_SEL_BG);
   SetColor(CLR_GRID_SEL_FG);
  End
  Else SetColor(CLR_BLACK);
  DrawIcon(NavObjIcon(CurObjType), X1 + 8, Yy - 2);
  { OS/2 : couleur du texte remise apres l'icone (texte choisi illisible) }
  If NavScroll + I = NavSelObj Then SetColor(CLR_GRID_SEL_FG) Else SetColor(CLR_BLACK);
  Name := NavObjName(CurObjType, NavScroll + I);
  OutTextXY(X1 + 30, Yy + 4, Name);
  Yy := Yy + RowH;
 End;
End;

Procedure DrawNavView;
Var X1, Y1, X2, Y2: Integer;
Begin
 HideMouse;
 ComputeNavLayout;
 { Fond global espace travail }
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_WIN_BG);
 { Cadre de la fenetre "Base de donnees" }
 X1 := 0; Y1 := ToolY2 + 1;
 X2 := SCREEN_W - 1; Y2 := SCREEN_H - STAT_H - 1;
 DrawRaised(X1, Y1, X2, Y2, CLR_WIN_BG, CLR_WIN_HI, CLR_WIN_LO);
 { Titre de la fenetre interne }
 FillBox(X1 + 2, Y1 + 2, X2 - 2, Y1 + 16, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 OutTextXY(X1 + 6, Y1 + 4, 'Base de donn'#130'es : ' + DB.Name);
 DrawNavSidePanel;
 { Onglets d'objets }
 DrawNavTab(1, 'Tables',       CurObjType = OBJ_TABLE);
 DrawNavTab(2, 'Requ'#136'tes',     CurObjType = OBJ_QUERY);
 DrawNavTab(3, 'Formulaires',  CurObjType = OBJ_FORM);
 DrawNavTab(4, 'Etats',        CurObjType = OBJ_REPORT);
 DrawNavTab(5, 'Macros',       False);
 DrawNavTab(6, 'Modules',      False);
 DrawNavList;
 ShowMouse;
End;

{ ====================================================================== }
{                       UNDO / REDO                                      }
{ ====================================================================== }

Const
 UNDO_STACK = 64;
 UND_EDIT   = 1;
 UND_INSREC = 2;
 UND_DELREC = 3;

Type
 PUndoOp = ^TUndoOp;
 TUndoOp = Record
  Kind   : Byte;
  TblIdx : Integer;
  RecIdx : Integer;
  FldIdx : Integer;
  OldVal : TCellStr;
  NewVal : TCellStr;
  RecBak : TRecordData;
 End;

Var
 UndoStack : Array[1..UNDO_STACK] Of PUndoOp;
 UndoTop   : Integer;        { dernier valide }
 RedoStack : Array[1..UNDO_STACK] Of PUndoOp;
 RedoTop   : Integer;

Procedure UndoClear;
Var I: Integer;
Begin
 For I := 1 To UNDO_STACK Do Begin
  If UndoStack[I] <> Nil Then Begin FreeMem(UndoStack[I], SizeOf(TUndoOp)); UndoStack[I] := Nil; End;
  If RedoStack[I] <> Nil Then Begin FreeMem(RedoStack[I], SizeOf(TUndoOp)); RedoStack[I] := Nil; End;
 End;
 UndoTop := 0; RedoTop := 0;
End;

Procedure RedoClear;
Var I: Integer;
Begin
 For I := 1 To UNDO_STACK Do
  If RedoStack[I] <> Nil Then Begin FreeMem(RedoStack[I], SizeOf(TUndoOp)); RedoStack[I] := Nil; End;
 RedoTop := 0;
End;

{ OS/2 : suppression d'une table (menu ou DROP TABLE). L'original ne
  corrigeait pas les numeros de table des relations, formulaires et etats
  (ils designaient ensuite une autre table, ou une table hors limites) ;
  ici les relations de la table disparaissent, les formulaires et etats
  qui en dependent aussi, et les autres numeros sont decales. L'historique
  d'annulation (numeros de table) est vide. }
Procedure RemoveTable(Idx: Integer);
Var I, J: Integer; T: PTable;
Begin
 If (Idx < 1) Or (Idx > DB.TblCount) Then Exit;
 T := DB.Tables[Idx];
 If T <> Nil Then Begin
  For J := 1 To T^.RecCount Do
   If T^.Records[J] <> Nil Then FreeMem(T^.Records[J], SizeOf(TRecordData));
  FreeMem(T, SizeOf(TTable));
 End;
 For I := Idx To DB.TblCount - 1 Do DB.Tables[I] := DB.Tables[I + 1];
 DB.Tables[DB.TblCount] := Nil;
 Dec(DB.TblCount);
 { relations }
 J := 0;
 For I := 1 To DB.RelCount Do
  If DB.Relations[I] <> Nil Then Begin
   If (DB.Relations[I]^.TblFromIdx = Idx) Or (DB.Relations[I]^.TblToIdx = Idx) Then
    FreeMem(DB.Relations[I], SizeOf(TRelation))
   Else Begin
    If DB.Relations[I]^.TblFromIdx > Idx Then Dec(DB.Relations[I]^.TblFromIdx);
    If DB.Relations[I]^.TblToIdx > Idx Then Dec(DB.Relations[I]^.TblToIdx);
    Inc(J); DB.Relations[J] := DB.Relations[I];
   End;
  End;
 For I := J + 1 To DB.RelCount Do DB.Relations[I] := Nil;
 DB.RelCount := J;
 { formulaires }
 J := 0;
 For I := 1 To DB.FrmCount Do
  If DB.Forms[I] <> Nil Then Begin
   If DB.Forms[I]^.SrcTable = Idx Then FreeMem(DB.Forms[I], SizeOf(TForm))
   Else Begin
    If DB.Forms[I]^.SrcTable > Idx Then Dec(DB.Forms[I]^.SrcTable);
    Inc(J); DB.Forms[J] := DB.Forms[I];
   End;
  End;
 For I := J + 1 To DB.FrmCount Do DB.Forms[I] := Nil;
 DB.FrmCount := J;
 { etats }
 J := 0;
 For I := 1 To DB.RptCount Do
  If DB.Reports[I] <> Nil Then Begin
   If DB.Reports[I]^.SrcTable = Idx Then FreeMem(DB.Reports[I], SizeOf(TReport))
   Else Begin
    If DB.Reports[I]^.SrcTable > Idx Then Dec(DB.Reports[I]^.SrcTable);
    Inc(J); DB.Reports[J] := DB.Reports[I];
   End;
  End;
 For I := J + 1 To DB.RptCount Do DB.Reports[I] := Nil;
 DB.RptCount := J;
 If CurTblIdx = Idx Then Begin CurTblIdx := 0; CurRecIdx := 1; End
 Else If CurTblIdx > Idx Then Dec(CurTblIdx);
 If CurTblIdx > DB.TblCount Then CurTblIdx := DB.TblCount;
 UndoClear;
 DB.Dirty := True;
End;

Procedure UndoPush(Op: PUndoOp);
Var I: Integer; Old: PUndoOp;
Begin
 RedoClear;
 If UndoTop >= UNDO_STACK Then Begin
  { Drop bottom }
  Old := UndoStack[1];
  If Old <> Nil Then FreeMem(Old, SizeOf(TUndoOp));
  For I := 1 To UNDO_STACK - 1 Do UndoStack[I] := UndoStack[I + 1];
  UndoStack[UNDO_STACK] := Nil;
  Dec(UndoTop);
 End;
 Inc(UndoTop);
 UndoStack[UndoTop] := Op;
End;

Procedure DoUndo; Forward;
Procedure DoRedo; Forward;

{ ====================================================================== }
{                       EDITION CELLULE + COLONNE                        }
{ ====================================================================== }

Var
 DragCol      : Integer;       { colonne en cours de redimensionnement, 0=aucun }
 DragStartX   : LongInt;
 DragStartW   : Integer;
 DSheetY1     : Integer;       { y debut zone titre }
 DSheetHdrY   : Integer;       { y debut en-tete colonnes }
 DSheetBodyY  : Integer;       { y debut premiere ligne }
 DSheetBodyY2 : Integer;       { y fin zone donnees }
 DSheetVis    : Integer;       { lignes visibles }

Function CurTable: PTable;
Begin
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) Then
  CurTable := DB.Tables[CurTblIdx]
 Else CurTable := Nil;
End;

Procedure ComputeDSheetColumns; Forward;

Procedure EnsureDSheetVisible;
Var T: PTable;
Begin
 T := CurTable;
 If T = Nil Then Exit;
 If CurRecIdx < 1 Then CurRecIdx := 1;
 If CurRecIdx > T^.RecCount Then CurRecIdx := T^.RecCount;
 If CurFldIdx < 1 Then CurFldIdx := 1;
 If CurFldIdx > T^.FldCount Then CurFldIdx := T^.FldCount;
 If DSheetVis < 1 Then DSheetVis := 1;
 If CurRecIdx <= DSheetScroll Then DSheetScroll := CurRecIdx - 1;
 If CurRecIdx > DSheetScroll + DSheetVis Then
  DSheetScroll := CurRecIdx - DSheetVis;
 If DSheetScroll < 0 Then DSheetScroll := 0;
 { OS/2 : champ courant visible (defilement horizontal) }
 If (CurFldIdx >= 1) And (CurFldIdx < DsFirstCol) Then DsFirstCol := CurFldIdx;
 ComputeDSheetColumns;
 While (CurFldIdx > DsFirstCol) And
       (DSheetColX[CurFldIdx] + DSheetColW[CurFldIdx] > SCREEN_W - 2) Do Begin
  Inc(DsFirstCol);
  ComputeDSheetColumns;
 End;
End;

Procedure BeginEdit;
Var T: PTable;
Begin
 T := CurTable;
 If T = Nil Then Exit;
 If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then Exit;
 If (CurFldIdx < 1) Or (CurFldIdx > T^.FldCount) Then Exit;
 If T^.Fields[CurFldIdx].FType = FT_AUTONUM Then Exit;
 EditBuf   := T^.Records[CurRecIdx]^.Values[CurFldIdx];
 EditCaret := Length(EditBuf);
 EditMode  := True;
 NeedGridRedraw := True;
End;

{ OS/2 : controle de la saisie selon le type du champ (l'original
  acceptait n'importe quel texte dans un champ numerique ou Oui/Non) :
  nombre (virgule acceptee), entier sans decimales, Oui/Non ramene a T/F,
  texte coupe a la taille du champ. Faux : valeur refusee. }
Function CellCheck(Var F: TField; Var S: String): Boolean;
Var I, P: Integer; U: String; Dot: Boolean;
Begin
 CellCheck := True;
 Case F.FType Of
  FT_INTEGER, FT_LONG, FT_SINGLE, FT_DOUBLE, FT_CURRENCY: Begin
   U := '';
   For I := 1 To Length(S) Do
    If S[I] = ',' Then U := U + '.'
    Else If S[I] <> ' ' Then U := U + S[I];
   If U = '' Then Begin S := ''; Exit; End;
   P := 1; Dot := False;
   If (U[1] = '-') Or (U[1] = '+') Then P := 2;
   If P > Length(U) Then Begin CellCheck := False; Exit; End;
   For I := P To Length(U) Do
    If U[I] = '.' Then Begin
     If Dot Or (F.FType = FT_INTEGER) Or (F.FType = FT_LONG) Then Begin CellCheck := False; Exit; End;
     Dot := True;
    End
    Else If (U[I] < '0') Or (U[I] > '9') Then Begin CellCheck := False; Exit; End;
   If U[1] = '+' Then Delete(U, 1, 1);
   S := U;
  End;
  FT_BOOL: Begin
   U := '';
   For I := 1 To Length(S) Do U := U + UpCase(S[I]);
   If (U = 'T') Or (U = 'O') Or (U = 'OUI') Or (U = 'V') Or (U = 'VRAI') Or (U = 'Y') Or
      (U = 'YES') Or (U = 'TRUE') Or (U = '1') Or (U = '-1') Or (U = 'X') Then S := 'T'
   Else If (U = '') Or (U = 'F') Or (U = 'N') Or (U = 'NON') Or (U = 'FAUX') Or (U = 'NO') Or
      (U = 'FALSE') Or (U = '0') Then S := 'F'
   Else CellCheck := False;
  End;
  FT_TEXT:
   If (F.Size > 0) And (Length(S) > F.Size) Then S := Copy(S, 1, F.Size);
 End;
End;

Procedure CommitEdit;
Var T: PTable; Op: PUndoOp; OldS: TCellStr; NewS: String;
Begin
 If Not EditMode Then Exit;
 T := CurTable;
 If T = Nil Then Begin EditMode := False; Exit; End;
 NewS := EditBuf;
 If Not CellCheck(T^.Fields[CurFldIdx], NewS) Then Begin
  EditMode := False;
  NeedGridRedraw := True;
  If T^.Fields[CurFldIdx].FType = FT_BOOL Then
   StatusMsg := T^.Fields[CurFldIdx].Name + ' : Oui ou Non attendu, valeur refus'#130'e.'
  Else
   StatusMsg := T^.Fields[CurFldIdx].Name + ' : nombre attendu, valeur refus'#130'e.';
  NeedStatRedraw := True;
  Exit;
 End;
 EditBuf := NewS;
 If Pos('valeur refus', StatusMsg) > 0 Then Begin StatusMsg := ''; NeedStatRedraw := True; End;
 { colonne elargie pour la nouvelle valeur (26 caracteres au plus) }
 If (CurView = VIEW_DSHEET) And (DSheetColW[CurFldIdx] < (Length(NewS) + 1) * 8) And
    (Length(NewS) < 26) Then DSheetColW[CurFldIdx] := (Length(NewS) + 1) * 8;
 OldS := T^.Records[CurRecIdx]^.Values[CurFldIdx];
 If OldS <> EditBuf Then Begin
  GetMem(Op, SizeOf(TUndoOp));
  FillChar(Op^, SizeOf(TUndoOp), 0);
  Op^.Kind   := UND_EDIT;
  Op^.TblIdx := CurTblIdx;
  Op^.RecIdx := CurRecIdx;
  Op^.FldIdx := CurFldIdx;
  Op^.OldVal := OldS;
  Op^.NewVal := EditBuf;
  UndoPush(Op);
  T^.Records[CurRecIdx]^.Values[CurFldIdx] := EditBuf;
  T^.Dirty := True;
  DB.Dirty := True;
 End;
 EditMode := False;
 NeedGridRedraw := True;
End;

Procedure CancelEdit;
Begin
 If Not EditMode Then Exit;
 EditMode := False;
 NeedGridRedraw := True;
End;

Procedure EditInsertChar(C: Char);
Begin
 If Length(EditBuf) >= VAL_LEN Then Exit;
 If EditCaret < 0 Then EditCaret := 0;
 If EditCaret > Length(EditBuf) Then EditCaret := Length(EditBuf);
 EditBuf := Copy(EditBuf, 1, EditCaret) + C + Copy(EditBuf, EditCaret + 1, 255);
 Inc(EditCaret);
 NeedGridRedraw := True;
End;

Procedure EditBackspace;
Begin
 If EditCaret = 0 Then Exit;
 EditBuf := Copy(EditBuf, 1, EditCaret - 1) + Copy(EditBuf, EditCaret + 1, 255);
 Dec(EditCaret);
 NeedGridRedraw := True;
End;

Procedure EditDeleteChar;
Begin
 If EditCaret >= Length(EditBuf) Then Exit;
 EditBuf := Copy(EditBuf, 1, EditCaret) + Copy(EditBuf, EditCaret + 2, 255);
 NeedGridRedraw := True;
End;

{ ====================================================================== }
{                       VUE FEUILLE DE DONNEES                           }
{ ====================================================================== }

Procedure ComputeDSheetColumns;
Var T: PTable; I, J, X, W: Integer;
Begin
 T := CurTable;
 If T = Nil Then Exit;
 { OS/2 : largeur des colonnes d'apres le nom du champ et les 50 premieres
   valeurs, une fois par table ouverte (l'original : 96 points pour tous) }
 If DsWPtr <> Pointer(T) Then Begin
  DsWPtr := Pointer(T);
  For I := 1 To T^.FldCount Do Begin
   W := Length(T^.Fields[I].Name) + 2;
   If T^.Fields[I].PrimaryKey Then W := W + 1;
   For J := 1 To T^.RecCount Do Begin
    If J > 50 Then Break;
    If Length(T^.Records[J]^.Values[I]) + 1 > W Then
     W := Length(T^.Records[J]^.Values[I]) + 1;
   End;
   If W < 5 Then W := 5;
   { table encore vide : largeur de l'original (12 caracteres) }
   If (T^.RecCount = 0) And (W < 12) And (T^.Fields[I].FType <> FT_AUTONUM) Then W := 12;
   If W > 26 Then W := 26;
   DSheetColW[I] := W * 8;
  End;
 End;
 X := 30;                       { marge gauche pour selecteur ligne }
 { OS/2 : defilement horizontal ; les champs avant DsFirstCol sont caches
   (l'original ne montrait jamais les champs au-dela de 640 points) }
 If DsFirstCol < 1 Then DsFirstCol := 1;
 If DsFirstCol > T^.FldCount Then DsFirstCol := T^.FldCount;
 For I := 1 To T^.FldCount Do Begin
  If DSheetColW[I] = 0 Then DSheetColW[I] := 96;
  If I < DsFirstCol Then DSheetColX[I] := -2000
  Else Begin
   DSheetColX[I] := X;
   X := X + DSheetColW[I];
  End;
 End;
End;

Function FieldAtX(X: LongInt; Var OverSep: Boolean): Integer;
Var T: PTable; I, Lx: Integer;
Begin
 OverSep := False;
 FieldAtX := 0;
 T := CurTable;
 If T = Nil Then Exit;
 For I := 1 To T^.FldCount Do Begin
  Lx := DSheetColX[I] + DSheetColW[I];
  If (X >= Lx - 3) And (X <= Lx + 3) Then Begin
   OverSep := True; FieldAtX := I; Exit;
  End;
  If (X >= DSheetColX[I]) And (X < Lx) Then Begin
   FieldAtX := I; Exit;
  End;
 End;
End;

{ OS/2 : quadrillage de la feuille (Format -> Cellules) }
Function GridLineClr: Integer;
Begin
 If DsGrid Then GridLineClr := CLR_GRID_LINE Else GridLineClr := CLR_GRID_BG;
End;

Function RowAtY(Y: LongInt): Integer; Register;
Begin
 RowAtY := 0;
 If Y < DSheetBodyY Then Exit;
 If Y >= DSheetBodyY2 Then Exit;
 RowAtY := DSheetScroll + (Y - DSheetBodyY) Div DsRowH + 1;
End;

Procedure DrawDSheetView;
Var T: PTable; X1, X2, Cx, I, J, RowY, R: Integer;
    S: TCellStr; Sel: Boolean; Cwidth: Integer;
    EditX1, EditY1, EditX2, EditY2, CxCaret: Integer; EditS: String;
    MaxC, FirstC: Integer;
Begin
 HideMouse;
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_GRID_BG);
 T := CurTable;
 If T = Nil Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Aucune table s'#130'lectionn'#130'e.');
  ShowMouse; Exit;
 End;
 EnsureDSheetVisible;
 ComputeDSheetColumns;
 DSheetY1     := ToolY2 + 2;
 DSheetHdrY   := DSheetY1 + 16;
 DSheetBodyY  := DSheetHdrY + GRID_HDR_H;
 DSheetBodyY2 := SCREEN_H - STAT_H - NAV_H - 2;
 DSheetVis    := (DSheetBodyY2 - DSheetBodyY) Div DsRowH;
 EnsureDSheetVisible;

 { Titre }
 FillBox(0, DSheetY1, SCREEN_W - 1, DSheetY1 + 14, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 OutTextXY(6, DSheetY1 + 3, 'Table : ' + T^.Name);
 If DsFirstCol > 1 Then OutTextXY(SCREEN_W - 200, DSheetY1 + 3, '<< champs ' + IntToStr(DsFirstCol) + '..');

 { En-tetes }
 FillBox(0, DSheetHdrY, SCREEN_W - 1, DSheetHdrY + GRID_HDR_H - 1, CLR_GRID_HDR_BG);
 HLine(0, SCREEN_W - 1, DSheetHdrY + GRID_HDR_H - 1, CLR_WIN_LO);
 SetColor(CLR_GRID_HDR_FG);
 For I := 1 To T^.FldCount Do Begin
  If DSheetColX[I] < 0 Then Continue;
  Cx := DSheetColX[I];
  Cwidth := DSheetColW[I];
  VLine(Cx, DSheetHdrY, DSheetHdrY + GRID_HDR_H - 1, CLR_WIN_LO);
  If I = CurFldIdx Then Begin
   FillBox(Cx + 1, DSheetHdrY + 1, Cx + Cwidth - 1, DSheetHdrY + GRID_HDR_H - 2,
           CLR_LGRAY);
   SetColor(CLR_BLACK);
  End
  Else SetColor(CLR_GRID_HDR_FG);
  OutTextXY(Cx + 4, DSheetHdrY + 4, T^.Fields[I].Name);
  If T^.Fields[I].PrimaryKey Then Begin
   SetColor(CLR_YELLOW);
   OutTextXY(Cx + Cwidth - 14, DSheetHdrY + 4, #20);
  End;
 End;

 { Lignes }
 RowY := DSheetBodyY;
 For J := 1 To DSheetVis Do Begin
  R := DSheetScroll + J;
  If R > T^.RecCount Then Break;
  Sel := (R = CurRecIdx);

  { Selecteur ligne }
  FillBox(0, RowY, 28, RowY + DsRowH - 1, CLR_GRID_HDR_BG);
  HLine(0, 28, RowY + DsRowH - 1, GridLineClr);
  VLine(28, RowY, RowY + DsRowH - 1, CLR_WIN_LO);
  If Sel Then Begin
   SetColor(CLR_BLACK);
   If EditMode Then OutTextXY(8, RowY + 3, #18)   { crayon edition }
   Else             OutTextXY(8, RowY + 3, #16);  { fleche enr courant }
  End;

  For I := 1 To T^.FldCount Do Begin
   If DSheetColX[I] < 0 Then Continue;
   X1 := DSheetColX[I]; X2 := X1 + DSheetColW[I] - 1;
   If Sel And (I = CurFldIdx) Then Begin
    If EditMode Then
     FillBox(X1 + 1, RowY, X2, RowY + DsRowH - 1, CLR_WHITE)
    Else
     FillBox(X1 + 1, RowY, X2, RowY + DsRowH - 1, CLR_GRID_SEL_BG);
   End
   Else If SelAll Then
    FillBox(X1 + 1, RowY, X2, RowY + DsRowH - 1, CLR_GRID_SEL_BG)
   Else
    FillBox(X1 + 1, RowY, X2, RowY + DsRowH - 1, CLR_GRID_BG);
   VLine(X1, RowY, RowY + DsRowH - 1, GridLineClr);
   If T^.Records[R]^.Deleted Then S := '(supprim'#130')'
   Else                            S := T^.Records[R]^.Values[I];
   { OS/2 : texte limite a la cellule ; en saisie, la partie qui contient
     le curseur defile (le texte debordait sur la cellule voisine) }
   MaxC := (X2 - X1 - 6) Div 8;
   If MaxC < 1 Then MaxC := 1;
   If Sel And (I = CurFldIdx) And EditMode Then Begin
    FirstC := 1;
    If EditCaret > MaxC - 1 Then FirstC := EditCaret - MaxC + 2;
    EditS := Copy(EditBuf, FirstC, MaxC);
    SetColor(CLR_BLACK);
    OutTextXY(X1 + 4, RowY + (DsRowH - 8) Div 2, EditS);
    If BlinkState Then Begin
     CxCaret := X1 + 4 + TextWidth(Copy(EditS, 1, EditCaret - FirstC + 1));
     Line(CxCaret, RowY + 1, CxCaret, RowY + DsRowH - 3);
    End;
   End
   Else Begin
    If (Sel And (I = CurFldIdx)) Or SelAll Then SetColor(CLR_GRID_SEL_FG)
    Else If Sel Then SetColor(CLR_BLACK)
    Else SetColor(CLR_GRID_TEXT);
    If Length(S) > MaxC Then S := Copy(S, 1, MaxC);
    OutTextXY(X1 + 4, RowY + (DsRowH - 8) Div 2, S);
   End;
  End;
  { Bord droit dernier separateur }
  Cx := DSheetColX[T^.FldCount] + DSheetColW[T^.FldCount];
  VLine(Cx, RowY, RowY + DsRowH - 1, GridLineClr);
  HLine(0, SCREEN_W - 1, RowY + DsRowH - 1, GridLineClr);

  { Bordure cellule active }
  If Sel And (Not EditMode) Then Begin
   X1 := DSheetColX[CurFldIdx]; X2 := X1 + DSheetColW[CurFldIdx] - 1;
   SetColor(CLR_BLACK);
   Rectangle(X1, RowY, X2, RowY + DsRowH - 1);
  End;

  { Bordure cellule en edition }
  If Sel And EditMode Then Begin
   EditX1 := DSheetColX[CurFldIdx]; EditX2 := EditX1 + DSheetColW[CurFldIdx] - 1;
   EditY1 := RowY; EditY2 := RowY + DsRowH - 1;
   SetColor(CLR_BLACK);
   Rectangle(EditX1, EditY1, EditX2, EditY2);
  End;

  RowY := RowY + DsRowH;
 End;

 { Ligne "nouvel enregistrement" si place }
 If (T^.RecCount < MAX_RECORDS) And (RowY + DsRowH <= DSheetBodyY2) Then Begin
  FillBox(0, RowY, SCREEN_W - 1, RowY + DsRowH - 1, CLR_GRID_BG);
  SetColor(CLR_DGRAY);
  OutTextXY(36, RowY + 3, '*  (Nouvel enregistrement)');
  HLine(0, SCREEN_W - 1, RowY + DsRowH - 1, GridLineClr);
 End;

 { Barre de navigation en bas }
 RowY := DSheetBodyY2 + 2;
 FillBox(0, RowY, SCREEN_W - 1, RowY + NAV_H, CLR_WIN_BG);
 HLine(0, SCREEN_W - 1, RowY, CLR_WIN_HI);
 SetColor(CLR_BLACK);
 OutTextXY(8, RowY + 5, 'Enregistrement :');
 DrawIcon(ICO_FIRST,  120, RowY);
 DrawIcon(ICO_PREV,   140, RowY);
 OutTextXY(168, RowY + 5,
   IntToStr(CurRecIdx) + ' sur ' + IntToStr(T^.RecCount));
 DrawIcon(ICO_NEXT,   250, RowY);
 DrawIcon(ICO_LAST,   270, RowY);
 DrawIcon(ICO_INSREC, 296, RowY);
 DrawIcon(ICO_DELREC, 320, RowY);
 ShowMouse;
End;

{ ====================================================================== }
{                       MODE CREATION DE TABLE (Phase 3)                 }
{ ====================================================================== }

Function TypeName(T: Byte): String;
Begin
 Case T Of
  FT_TEXT      : TypeName := 'Texte';
  FT_MEMO      : TypeName := 'M'#130'mo';
  FT_INTEGER   : TypeName := 'Entier';
  FT_LONG      : TypeName := 'Entier long';
  FT_SINGLE    : TypeName := 'R'#130'el simple';
  FT_DOUBLE    : TypeName := 'R'#130'el double';
  FT_CURRENCY  : TypeName := 'Mon'#130'taire';
  FT_DATE      : TypeName := 'Date';
  FT_TIME      : TypeName := 'Heure';
  FT_DATETIME  : TypeName := 'Date/Heure';
  FT_BOOL      : TypeName := 'Oui/Non';
  FT_AUTONUM   : TypeName := 'Num'#130'roAuto';
  FT_OLE       : TypeName := 'Objet OLE';
  FT_HYPERLINK : TypeName := 'Lien hypertexte';
  FT_BINARY    : TypeName := 'Binaire';
 Else
  TypeName := '?';
 End;
End;

Function TypeDefaultSize(T: Byte): Integer;
Begin
 Case T Of
  FT_TEXT     : TypeDefaultSize := 50;
  FT_INTEGER  : TypeDefaultSize := 2;
  FT_LONG     : TypeDefaultSize := 4;
  FT_SINGLE   : TypeDefaultSize := 4;
  FT_DOUBLE   : TypeDefaultSize := 8;
  FT_CURRENCY : TypeDefaultSize := 8;
  FT_AUTONUM  : TypeDefaultSize := 4;
  FT_BOOL     : TypeDefaultSize := 1;
  FT_DATE     : TypeDefaultSize := 8;
  FT_TIME     : TypeDefaultSize := 8;
  FT_DATETIME : TypeDefaultSize := 8;
 Else
  TypeDefaultSize := 0;
 End;
End;

Const
 PROP_COUNT = 9;
 PROP_SIZE     = 1;
 PROP_FORMAT   = 2;
 PROP_INPMASK  = 3;
 PROP_CAPTION  = 4;
 PROP_DEFAULT  = 5;
 PROP_VRULE    = 6;
 PROP_VTEXT    = 7;
 PROP_REQUIRED = 8;
 PROP_INDEXED  = 9;

Function PropName(P: Integer): String;
Begin
 Case P Of
  PROP_SIZE     : PropName := 'Taille du champ';
  PROP_FORMAT   : PropName := 'Format';
  PROP_INPMASK  : PropName := 'Masque de saisie';
  PROP_CAPTION  : PropName := 'L'#130'gende';
  PROP_DEFAULT  : PropName := 'Valeur par d'#130'faut';
  PROP_VRULE    : PropName := 'R'#138'gle de validation';
  PROP_VTEXT    : PropName := 'Texte de validation';
  PROP_REQUIRED : PropName := 'Null interdit';
  PROP_INDEXED  : PropName := 'Index'#130'';
 Else
  PropName := '';
 End;
End;

Function PropValue(F: PField; P: Integer): String;
Begin
 PropValue := '';
 If F = Nil Then Exit;
 Case P Of
  PROP_SIZE     : PropValue := IntToStr(F^.Size);
  PROP_FORMAT   : PropValue := F^.Format;
  PROP_INPMASK  : PropValue := F^.InputMask;
  PROP_CAPTION  : PropValue := F^.Caption;
  PROP_DEFAULT  : PropValue := F^.DefaultVal;
  PROP_VRULE    : PropValue := F^.ValidRule;
  PROP_VTEXT    : PropValue := F^.ValidText;
  PROP_REQUIRED : If F^.Required   Then PropValue := 'Oui' Else PropValue := 'Non';
  PROP_INDEXED  : If F^.Indexed > 0 Then PropValue := 'Oui' Else PropValue := 'Non';
 End;
End;

Procedure PropSet(F: PField; P: Integer; Const V: String);
Var Code, N: Integer;
Begin
 If F = Nil Then Exit;
 Case P Of
  PROP_SIZE     : Begin Val(V, N, Code); If Code = 0 Then F^.Size := N; End;
  PROP_FORMAT   : F^.Format     := V;
  PROP_INPMASK  : F^.InputMask  := V;
  PROP_CAPTION  : F^.Caption    := V;
  PROP_DEFAULT  : F^.DefaultVal := V;
  PROP_VRULE    : F^.ValidRule  := V;
  PROP_VTEXT    : F^.ValidText  := V;
  PROP_REQUIRED : F^.Required   := (V = 'Oui') Or (V = 'oui') Or (V = 'O') Or (V = '1');
  PROP_INDEXED  : If (V = 'Oui') Or (V = 'oui') Or (V = 'O') Or (V = '1') Then F^.Indexed := 1 Else F^.Indexed := 0;
 End;
End;

Function DesignColumnX(C: Integer): Integer; Register;
Begin
 Case C Of
  1: DesignColumnX := 0;
  2: DesignColumnX := 28;
  3: DesignColumnX := 228;
  4: DesignColumnX := 378;
 Else
  DesignColumnX := 0;
 End;
End;

Function DesignColumnW(C: Integer): Integer; Register;
Begin
 Case C Of
  1: DesignColumnW := 28;
  2: DesignColumnW := 200;
  3: DesignColumnW := 150;
  4: DesignColumnW := SCREEN_W - 378;
 Else
  DesignColumnW := 0;
 End;
End;

Procedure EnsureDesignVisible;
Var T: PTable;
Begin
 T := CurTable;
 If T = Nil Then Exit;
 If DesignSelRow < 1 Then DesignSelRow := 1;
 If DesignSelRow > T^.FldCount + 1 Then DesignSelRow := T^.FldCount + 1;
 If DesignSelRow > MAX_FIELDS Then DesignSelRow := MAX_FIELDS;
 If DesignVis < 1 Then DesignVis := 1;
 If DesignSelRow <= DesignTopRow Then DesignTopRow := DesignSelRow - 1;
 If DesignSelRow > DesignTopRow + DesignVis Then
  DesignTopRow := DesignSelRow - DesignVis;
 If DesignTopRow < 0 Then DesignTopRow := 0;
End;

Procedure BeginDesignEdit;
Var T: PTable; F: PField;
Begin
 T := CurTable; If T = Nil Then Exit;
 If DesignFocus = 0 Then Begin
  If DesignSelCol = 1 Then Exit;
  If DesignSelCol = 3 Then Begin
   DesignTypeDrop := True;
   If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then
    DesignTypeDropSel := T^.Fields[DesignSelRow].FType
   Else DesignTypeDropSel := FT_TEXT;
   NeedFullRedraw := True;
   Exit;
  End;
  If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then Begin
   F := @T^.Fields[DesignSelRow];
   Case DesignSelCol Of
    2: EditBuf := F^.Name;
    4: EditBuf := F^.Description;
   End;
  End
  Else EditBuf := '';
 End
 Else Begin
  If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then Begin
   F := @T^.Fields[DesignSelRow];
   EditBuf := PropValue(F, DesignPropSel);
  End
  Else Exit;
 End;
 EditCaret := Length(EditBuf);
 EditMode  := True;
 NeedFullRedraw := True;
End;

Procedure CommitDesignEdit;
Var T: PTable; F: PField; I: Integer;
Begin
 If Not EditMode Then Exit;
 T := CurTable; If T = Nil Then Begin EditMode := False; Exit; End;
 If DesignFocus = 0 Then Begin
  If DesignSelCol = 2 Then Begin
   { Nom : si ligne au-dela de FldCount, on ajoute un champ }
   If (DesignSelRow = T^.FldCount + 1) And (EditBuf <> '') Then Begin
    If T^.FldCount < MAX_FIELDS Then Begin
     Inc(T^.FldCount);
     F := @T^.Fields[T^.FldCount];
     FillChar(F^, SizeOf(TField), 0);
     F^.Name  := EditBuf;
     F^.FType := FT_TEXT;
     F^.Size := TypeDefaultSize(FT_TEXT);
     F^.AllowNull := True;
     T^.Dirty := True; DB.Dirty := True;
     { Etendre les enregistrements existants avec valeur vide }
     For I := 1 To T^.RecCount Do
      If T^.Records[I] <> Nil Then T^.Records[I]^.Values[T^.FldCount] := '';
    End;
   End
   Else If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then Begin
    T^.Fields[DesignSelRow].Name := EditBuf;
    T^.Dirty := True; DB.Dirty := True;
   End;
  End
  Else If DesignSelCol = 4 Then Begin
   If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then Begin
    T^.Fields[DesignSelRow].Description := EditBuf;
    T^.Dirty := True; DB.Dirty := True;
   End;
  End;
 End
 Else Begin
  If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then Begin
   F := @T^.Fields[DesignSelRow];
   PropSet(F, DesignPropSel, EditBuf);
   T^.Dirty := True; DB.Dirty := True;
  End;
 End;
 EditMode := False;
 NeedFullRedraw := True;
End;

Procedure CancelDesignEdit;
Begin
 If Not EditMode Then Exit;
 EditMode := False;
 NeedFullRedraw := True;
End;

Procedure DesignAddField;
Var T: PTable; F: PField; I: Integer;
Begin
 T := CurTable; If T = Nil Then Exit;
 If T^.FldCount >= MAX_FIELDS Then Begin
  StatusMsg := 'Limite de champs atteinte.'; NeedStatRedraw := True; Exit;
 End;
 Inc(T^.FldCount);
 F := @T^.Fields[T^.FldCount];
 FillChar(F^, SizeOf(TField), 0);
 F^.Name  := 'Champ' + IntToStr(T^.FldCount);
 F^.FType := FT_TEXT;
 F^.Size := TypeDefaultSize(FT_TEXT);
 F^.AllowNull := True;
 For I := 1 To T^.RecCount Do
  If T^.Records[I] <> Nil Then T^.Records[I]^.Values[T^.FldCount] := '';
 DesignSelRow := T^.FldCount;
 DesignSelCol := 2;
 T^.Dirty := True; DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure DesignDelField;
Var T: PTable; I, J: Integer;
Begin
 T := CurTable; If T = Nil Then Exit;
 If (DesignSelRow < 1) Or (DesignSelRow > T^.FldCount) Then Exit;
 If T^.FldCount <= 1 Then Begin
  StatusMsg := 'Une table doit avoir au moins un champ.';
  NeedStatRedraw := True; Exit;
 End;
 { Decaler champs }
 For I := DesignSelRow To T^.FldCount - 1 Do
  T^.Fields[I] := T^.Fields[I + 1];
 FillChar(T^.Fields[T^.FldCount], SizeOf(TField), 0);
 { Decaler valeurs des enregistrements }
 For J := 1 To T^.RecCount Do
  If T^.Records[J] <> Nil Then Begin
   For I := DesignSelRow To T^.FldCount - 1 Do
    T^.Records[J]^.Values[I] := T^.Records[J]^.Values[I + 1];
   T^.Records[J]^.Values[T^.FldCount] := '';
  End;
 Dec(T^.FldCount);
 { OS/2 : relations sur ce champ retirees, numeros des champs suivants
   decales (l'original laissait des relations vers un autre champ) ;
   historique d'annulation vide (numeros de champ) }
 J := 0;
 For I := 1 To DB.RelCount Do
  If DB.Relations[I] <> Nil Then Begin
   If ((DB.Relations[I]^.TblFromIdx = CurTblIdx) And (DB.Relations[I]^.FldFromIdx = DesignSelRow)) Or
      ((DB.Relations[I]^.TblToIdx = CurTblIdx) And (DB.Relations[I]^.FldToIdx = DesignSelRow)) Then
    FreeMem(DB.Relations[I], SizeOf(TRelation))
   Else Begin
    If (DB.Relations[I]^.TblFromIdx = CurTblIdx) And (DB.Relations[I]^.FldFromIdx > DesignSelRow) Then
     Dec(DB.Relations[I]^.FldFromIdx);
    If (DB.Relations[I]^.TblToIdx = CurTblIdx) And (DB.Relations[I]^.FldToIdx > DesignSelRow) Then
     Dec(DB.Relations[I]^.FldToIdx);
    Inc(J); DB.Relations[J] := DB.Relations[I];
   End;
  End;
 For I := J + 1 To DB.RelCount Do DB.Relations[I] := Nil;
 DB.RelCount := J;
 RelLayoutDone := False;
 UndoClear;
 If DesignSelRow > T^.FldCount Then DesignSelRow := T^.FldCount;
 If DesignSelRow < 1 Then DesignSelRow := 1;
 T^.Dirty := True; DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure DesignTogglePK;
Var T: PTable; I: Integer;
Begin
 T := CurTable; If T = Nil Then Exit;
 If (DesignSelRow < 1) Or (DesignSelRow > T^.FldCount) Then Exit;
 If T^.Fields[DesignSelRow].PrimaryKey Then
  T^.Fields[DesignSelRow].PrimaryKey := False
 Else Begin
  For I := 1 To T^.FldCount Do T^.Fields[I].PrimaryKey := False;
  T^.Fields[DesignSelRow].PrimaryKey := True;
  T^.Fields[DesignSelRow].Required   := True;
  T^.Fields[DesignSelRow].Indexed    := 2;
 End;
 T^.Dirty := True; DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure DesignSetType(NewType: Byte);
Var T: PTable; F: PField;
Begin
 T := CurTable; If T = Nil Then Exit;
 If (DesignSelRow < 1) Or (DesignSelRow > T^.FldCount) Then Exit;
 F := @T^.Fields[DesignSelRow];
 F^.FType := NewType;
 F^.Size := TypeDefaultSize(NewType);
 T^.Dirty := True; DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure DrawDesignView;
Var T: PTable; F: PField; X, Y, X1, X2, I, J, R, RowY, NumRows: Integer;
    S: String; Sel: Boolean; CellX, CellW, CxCaret: Integer;
    Y0, PropX1, PropX2, PropY1, PropY2, PropRowH: Integer;
Begin
 HideMouse;
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_WIN_BG);
 T := CurTable;
 If T = Nil Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Aucune table s'#130'lectionn'#130'e. Cr'#130'er une nouvelle table.');
  ShowMouse; Exit;
 End;
 Y0 := ToolY2 + 2;
 DesignSplitY := Y0 + 14 + 18 + 16 * 10 + 4;
 If DesignSplitY > SCREEN_H - STAT_H - 130 Then
  DesignSplitY := SCREEN_H - STAT_H - 130;
 DesignGridY  := Y0 + 16;
 DesignBodyY  := DesignGridY + 18;
 DesignGridY2 := DesignSplitY - 4;
 DesignVis    := (DesignGridY2 - DesignBodyY) Div 16;
 DesignPropY  := DesignSplitY + 2;
 EnsureDesignVisible;

 { Titre }
 FillBox(0, Y0, SCREEN_W - 1, Y0 + 14, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 OutTextXY(6, Y0 + 3, 'Table : ' + T^.Name + '   (Mode cr'#130'ation)');

 { En-tete grille }
 FillBox(0, DesignGridY, SCREEN_W - 1, DesignGridY + 17, CLR_GRID_HDR_BG);
 SetColor(CLR_GRID_HDR_FG);
 OutTextXY(DesignColumnX(2) + 4, DesignGridY + 4, 'Nom du champ');
 OutTextXY(DesignColumnX(3) + 4, DesignGridY + 4, 'Type de donn'#130'es');
 OutTextXY(DesignColumnX(4) + 4, DesignGridY + 4, 'Description');
 For I := 1 To 4 Do Begin
  X := DesignColumnX(I);
  VLine(X, DesignGridY, DesignGridY + 17, CLR_WIN_LO);
 End;
 HLine(0, SCREEN_W - 1, DesignGridY + 17, CLR_WIN_LO);

 { Lignes grille }
 NumRows := T^.FldCount + 1;     { ligne supplementaire pour nouveau }
 If NumRows > MAX_FIELDS Then NumRows := MAX_FIELDS;
 RowY := DesignBodyY;
 For J := 1 To DesignVis Do Begin
  R := DesignTopRow + J;
  If R > NumRows Then Break;
  Sel := (DesignFocus = 0) And (R = DesignSelRow);
  FillBox(0, RowY, SCREEN_W - 1, RowY + 15, CLR_GRID_BG);
  { Selecteur ligne }
  If Sel Then Begin
   FillBox(0, RowY, 27, RowY + 15, CLR_GRID_HDR_BG);
   SetColor(CLR_BLACK);
   OutTextXY(10, RowY + 3, #16);
  End;
  { PK : icone cle si primaire }
  If (R <= T^.FldCount) And T^.Fields[R].PrimaryKey Then Begin
   SetColor(CLR_YELLOW); FillBox(8, RowY + 4, 16, RowY + 9, CLR_YELLOW);
   SetColor(CLR_BLACK); Rectangle(8, RowY + 4, 16, RowY + 9);
   Line(16, RowY + 6, 22, RowY + 6);
   Line(20, RowY + 5, 20, RowY + 8);
  End;
  { Nom du champ }
  CellX := DesignColumnX(2); CellW := DesignColumnW(2);
  If R <= T^.FldCount Then S := T^.Fields[R].Name Else S := '';
  If Sel And (DesignSelCol = 2) Then Begin
   If EditMode Then FillBox(CellX + 1, RowY, CellX + CellW - 1, RowY + 15, CLR_WHITE)
   Else             FillBox(CellX + 1, RowY, CellX + CellW - 1, RowY + 15, CLR_GRID_SEL_BG);
   If EditMode Then Begin
    SetColor(CLR_BLACK);
    OutTextXY(CellX + 4, RowY + 3, EditBuf);
    If BlinkState Then Begin
     CxCaret := CellX + 4 + TextWidth(Copy(EditBuf, 1, EditCaret));
     Line(CxCaret, RowY + 1, CxCaret, RowY + 13);
    End;
   End
   Else Begin SetColor(CLR_GRID_SEL_FG); OutTextXY(CellX + 4, RowY + 3, S); End;
  End
  Else Begin
   SetColor(CLR_GRID_TEXT);
   OutTextXY(CellX + 4, RowY + 3, S);
  End;
  { Type }
  CellX := DesignColumnX(3); CellW := DesignColumnW(3);
  If R <= T^.FldCount Then S := TypeName(T^.Fields[R].FType) Else S := '';
  If Sel And (DesignSelCol = 3) Then Begin
   FillBox(CellX + 1, RowY, CellX + CellW - 1, RowY + 15, CLR_GRID_SEL_BG);
   SetColor(CLR_GRID_SEL_FG);
  End
  Else SetColor(CLR_GRID_TEXT);
  OutTextXY(CellX + 4, RowY + 3, S);
  { Fleche combo }
  If R <= T^.FldCount Then Begin
   SetColor(CLR_BLACK);
   OutTextXY(CellX + CellW - 10, RowY + 3, #25);
  End;
  { Description }
  CellX := DesignColumnX(4); CellW := DesignColumnW(4);
  If R <= T^.FldCount Then S := T^.Fields[R].Description Else S := '';
  If Sel And (DesignSelCol = 4) Then Begin
   If EditMode Then FillBox(CellX + 1, RowY, CellX + CellW - 1, RowY + 15, CLR_WHITE)
   Else             FillBox(CellX + 1, RowY, CellX + CellW - 1, RowY + 15, CLR_GRID_SEL_BG);
   If EditMode Then Begin
    SetColor(CLR_BLACK);
    OutTextXY(CellX + 4, RowY + 3, EditBuf);
    If BlinkState Then Begin
     CxCaret := CellX + 4 + TextWidth(Copy(EditBuf, 1, EditCaret));
     Line(CxCaret, RowY + 1, CxCaret, RowY + 13);
    End;
   End
   Else Begin SetColor(CLR_GRID_SEL_FG); OutTextXY(CellX + 4, RowY + 3, S); End;
  End
  Else Begin
   SetColor(CLR_GRID_TEXT);
   OutTextXY(CellX + 4, RowY + 3, S);
  End;
  { Separateurs verticaux }
  For I := 1 To 4 Do Begin
   X := DesignColumnX(I);
   SetColor(CLR_WIN_LO); VLine(X, RowY, RowY + 15, CLR_WIN_LO);
  End;
  HLine(0, SCREEN_W - 1, RowY + 15, CLR_GRID_LINE);
  { Bordure cellule active }
  If Sel And (Not EditMode) Then Begin
   X1 := DesignColumnX(DesignSelCol);
   X2 := X1 + DesignColumnW(DesignSelCol) - 1;
   SetColor(CLR_BLACK);
   Rectangle(X1, RowY, X2, RowY + 15);
  End;
  RowY := RowY + 16;
 End;

 { Splitter }
 FillBox(0, DesignSplitY - 4, SCREEN_W - 1, DesignSplitY, CLR_WIN_BG);
 DrawRaised(0, DesignSplitY - 3, SCREEN_W - 1, DesignSplitY - 1, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);

 { Panneau proprietes }
 PropY1 := DesignPropY;
 PropY2 := SCREEN_H - STAT_H - 1;
 FillBox(0, PropY1, SCREEN_W - 1, PropY2, CLR_WIN_BG);
 SetColor(CLR_DLG_TITLE_BG);
 FillBox(0, PropY1, SCREEN_W - 1, PropY1 + 14, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then
  OutTextXY(6, PropY1 + 3, 'Propri'#130't'#130's du champ : ' + T^.Fields[DesignSelRow].Name)
 Else
  OutTextXY(6, PropY1 + 3, 'Propri'#130't'#130's du champ');
 PropX1 := 0; PropX2 := 220;
 PropRowH := 12;
 Y := PropY1 + 18;
 If (DesignSelRow >= 1) And (DesignSelRow <= T^.FldCount) Then
  F := @T^.Fields[DesignSelRow]
 Else F := Nil;
 For I := 1 To PROP_COUNT Do Begin
  Sel := (DesignFocus = 1) And (I = DesignPropSel);
  If Sel Then Begin
   FillBox(0, Y, SCREEN_W - 1, Y + PropRowH - 1, CLR_GRID_SEL_BG);
   SetColor(CLR_GRID_SEL_FG);
  End
  Else SetColor(CLR_BLACK);
  OutTextXY(8, Y + 2, PropName(I));
  If Sel And EditMode Then Begin
   FillBox(PropX2, Y, SCREEN_W - 4, Y + PropRowH - 1, CLR_WHITE);
   SetColor(CLR_BLACK);
   OutTextXY(PropX2 + 4, Y + 2, EditBuf);
   If BlinkState Then Begin
    CxCaret := PropX2 + 4 + TextWidth(Copy(EditBuf, 1, EditCaret));
    Line(CxCaret, Y + 1, CxCaret, Y + PropRowH - 2);
   End;
  End
  Else Begin
   OutTextXY(PropX2 + 4, Y + 2, PropValue(F, I));
  End;
  VLine(PropX2 - 2, Y, Y + PropRowH - 1, CLR_WIN_LO);
  Y := Y + PropRowH;
 End;
 { Aide en bas }
 SetColor(CLR_DGRAY);
 OutTextXY(8, PropY2 - 16,
  'F6=Basculer  F2/Entree=Editer  Ins=Nouv. champ  Suppr=Eff. champ  F4=Type');

 { Liste deroulante des types }
 If DesignTypeDrop Then Begin
  X1 := DesignColumnX(3); X2 := X1 + DesignColumnW(3);
  Y := DesignBodyY + ((DesignSelRow - DesignTopRow) * 16);
  If Y > DesignGridY2 - 16 * 15 Then Y := DesignBodyY;
  Y0 := Y + 16;
  X := Y0 + 15 * 14;
  If X > SCREEN_H - STAT_H - 4 Then Begin Y0 := Y - 15 * 14; End;
  FillBox(X1, Y0, X2 + 2, Y0 + 15 * 14, CLR_WHITE);
  SetColor(CLR_BLACK); Rectangle(X1, Y0, X2 + 2, Y0 + 15 * 14);
  For I := 1 To 15 Do Begin
   If I = DesignTypeDropSel Then Begin
    FillBox(X1 + 1, Y0 + (I - 1) * 14 + 1, X2 + 1, Y0 + I * 14, CLR_GRID_SEL_BG);
    SetColor(CLR_GRID_SEL_FG);
   End
   Else SetColor(CLR_BLACK);
   OutTextXY(X1 + 6, Y0 + (I - 1) * 14 + 3, TypeName(I));
  End;
  DesignTypeDropX := X1;
  DesignTypeDropY := Y0;
 End;
 ShowMouse;
End;

{ ====================================================================== }
{                       MOTEUR SQL (Phase 4)                             }
{ ====================================================================== }

Const
 TK_EOF=0; TK_IDENT=1; TK_KW=2; TK_NUMBER=3; TK_STRING=4;
 TK_OP=5; TK_COMMA=6; TK_LPAREN=7; TK_RPAREN=8; TK_STAR=9; TK_SEMI=10;
 TK_DOT=11;
 SQL_MAX=4000;

 KW_SELECT=1; KW_FROM=2; KW_WHERE=3; KW_ORDER=4; KW_BY=5; KW_ASC=6;
 KW_DESC=7; KW_INSERT=8; KW_INTO=9; KW_VALUES=10; KW_UPDATE=11;
 KW_SET=12; KW_DELETE=13; KW_CREATE=14; KW_TABLE=15; KW_DROP=16;
 KW_AND=17; KW_OR=18; KW_NOT=19; KW_LIKE=20; KW_NULL=21;
 KW_TRUE=22; KW_FALSE=23; KW_AS=24; KW_DISTINCT=25;

 OP_EQ=1; OP_NE=2; OP_LT=3; OP_LE=4; OP_GT=5; OP_GE=6;
 OP_ADD=7; OP_SUB=8; OP_MUL=9; OP_DIV=10; OP_LIKE=11;

Var
 { OS/2 : texte SQL dans un tableau (instructions de plus de 255
   caracteres, lues des fichiers .SQL) ; TokStart : debut du jeton courant }
 SqlTxt    : Array[1..SQL_MAX] Of Char;
 SqlLen    : Integer;
 TokStart  : Integer;
 SqlPos    : Integer;
 TokKind   : Integer;
 TokKw     : Integer;
 TokOp     : Integer;
 TokStr    : String;
 TokNum    : LongInt;
 SqlErr    : Boolean;
 SqlErrMsg : String;

Function SqlIsAlpha(C: Char): Boolean; Register;
Begin
 SqlIsAlpha := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function SqlIsDigit(C: Char): Boolean; Register;
Begin
 SqlIsDigit := (C >= '0') And (C <= '9');
End;

Function SqlIsAlnum(C: Char): Boolean; Register;
Begin
 SqlIsAlnum := SqlIsAlpha(C) Or SqlIsDigit(C);
End;

Function SqlKwId(Const S: String): Integer;
Var U: String;
Begin
 SqlKwId := 0;
 { demande 331 : les mots-cles ont de 2 a 8 lettres (les identificateurs
   plus courts ou plus longs ne sont pas mis en majuscules) }
 If (Length(S) < 2) Or (Length(S) > 8) Then Exit;
 U := UpperStr(S);
 If U = 'SELECT'   Then SqlKwId := KW_SELECT
 Else If U = 'FROM'     Then SqlKwId := KW_FROM
 Else If U = 'WHERE'    Then SqlKwId := KW_WHERE
 Else If U = 'ORDER'    Then SqlKwId := KW_ORDER
 Else If U = 'BY'       Then SqlKwId := KW_BY
 Else If U = 'ASC'      Then SqlKwId := KW_ASC
 Else If U = 'DESC'     Then SqlKwId := KW_DESC
 Else If U = 'INSERT'   Then SqlKwId := KW_INSERT
 Else If U = 'INTO'     Then SqlKwId := KW_INTO
 Else If U = 'VALUES'   Then SqlKwId := KW_VALUES
 Else If U = 'UPDATE'   Then SqlKwId := KW_UPDATE
 Else If U = 'SET'      Then SqlKwId := KW_SET
 Else If U = 'DELETE'   Then SqlKwId := KW_DELETE
 Else If U = 'CREATE'   Then SqlKwId := KW_CREATE
 Else If U = 'TABLE'    Then SqlKwId := KW_TABLE
 Else If U = 'DROP'     Then SqlKwId := KW_DROP
 Else If U = 'AND'      Then SqlKwId := KW_AND
 Else If U = 'OR'       Then SqlKwId := KW_OR
 Else If U = 'NOT'      Then SqlKwId := KW_NOT
 Else If U = 'LIKE'     Then SqlKwId := KW_LIKE
 Else If U = 'NULL'     Then SqlKwId := KW_NULL
 Else If U = 'TRUE'     Then SqlKwId := KW_TRUE
 Else If U = 'FALSE'    Then SqlKwId := KW_FALSE
 Else If U = 'AS'       Then SqlKwId := KW_AS
 Else If U = 'DISTINCT' Then SqlKwId := KW_DISTINCT;
End;

Procedure SqlSetError(Const Msg: String);
Begin
 If Not SqlErr Then Begin
  SqlErr    := True;
  SqlErrMsg := Msg;
 End;
End;

{ partie du texte SQL (255 caracteres au plus) }
Function SqlSub(Start, N: Integer): String;
Var R: String; I, A, B, K: LongInt;
Begin
 { demande 331 : copie directe (l'original ajoutait les caracteres un a
   un a la chaine) }
 If N > 255 Then N := 255;
 A := Start; B := A + N - 1;
 If A < 1 Then A := 1;
 If B > SqlLen Then B := SqlLen;
 K := 0;
 For I := A To B Do Begin
  Inc(K); R[K] := SqlTxt[I];
 End;
 R[0] := Chr(K);
 SqlSub := R;
End;

Procedure NextTokenRaw;
Var C: Char; Start: Integer; S: String; KwId, Code: Integer; N: LongInt;
Begin
 TokKind := TK_EOF;
 TokStr  := '';
 TokKw   := 0;
 TokOp   := 0;
 TokNum  := 0;
 While (SqlPos <= SqlLen) And (SqlTxt[SqlPos] In [' ', #9, #10, #13]) Do Inc(SqlPos);
 TokStart := SqlPos;
 If SqlPos > SqlLen Then Exit;
 C := SqlTxt[SqlPos];
 { Identificateur ou mot-cle }
 If SqlIsAlpha(C) Then Begin
  Start := SqlPos;
  While (SqlPos <= SqlLen) And SqlIsAlnum(SqlTxt[SqlPos]) Do Inc(SqlPos);
  S := SqlSub(Start, SqlPos - Start);
  KwId := SqlKwId(S);
  If KwId = KW_LIKE Then Begin
   TokKind := TK_OP; TokOp := OP_LIKE; TokStr := S; Exit;
  End;
  If KwId > 0 Then Begin
   TokKind := TK_KW; TokKw := KwId; TokStr := S; Exit;
  End;
  TokKind := TK_IDENT; TokStr := S; Exit;
 End;
 { Nombre }
 If SqlIsDigit(C) Then Begin
  Start := SqlPos;
  While (SqlPos <= SqlLen) And SqlIsDigit(SqlTxt[SqlPos]) Do Inc(SqlPos);
  If (SqlPos <= SqlLen) And (SqlTxt[SqlPos] = '.') Then Begin
   Inc(SqlPos);
   While (SqlPos <= SqlLen) And SqlIsDigit(SqlTxt[SqlPos]) Do Inc(SqlPos);
  End;
  TokKind := TK_NUMBER;
  TokStr  := SqlSub(Start, SqlPos - Start);
  Val(TokStr, N, Code);
  If Code = 0 Then TokNum := N Else TokNum := 0;
  Exit;
 End;
 { Chaine 'litterale' }
 If C = '''' Then Begin
  Inc(SqlPos);
  Start := SqlPos;
  While SqlPos <= SqlLen Do Begin
   If SqlTxt[SqlPos] = '''' Then Begin
    If (SqlPos < SqlLen) And (SqlTxt[SqlPos + 1] = '''') Then Begin
     TokStr := TokStr + SqlSub(Start, SqlPos - Start) + '''';
     Inc(SqlPos, 2);
     Start := SqlPos;
    End
    Else Begin
     TokStr := TokStr + SqlSub(Start, SqlPos - Start);
     Inc(SqlPos);
     TokKind := TK_STRING; Exit;
    End;
   End
   Else Inc(SqlPos);
  End;
  SqlSetError('Cha'#140'ne non termin'#130'e');
  TokKind := TK_STRING; Exit;
 End;
 { Operateurs et ponctuation }
 Case C Of
  ',': Begin TokKind := TK_COMMA;  Inc(SqlPos); End;
  '(': Begin TokKind := TK_LPAREN; Inc(SqlPos); End;
  ')': Begin TokKind := TK_RPAREN; Inc(SqlPos); End;
  '*': Begin TokKind := TK_STAR;   Inc(SqlPos); End;
  ';': Begin TokKind := TK_SEMI;   Inc(SqlPos); End;
  '.': Begin TokKind := TK_DOT;    Inc(SqlPos); End;
  '+': Begin TokKind := TK_OP; TokOp := OP_ADD; Inc(SqlPos); End;
  '-': Begin TokKind := TK_OP; TokOp := OP_SUB; Inc(SqlPos); End;
  '/': Begin TokKind := TK_OP; TokOp := OP_DIV; Inc(SqlPos); End;
  '=': Begin TokKind := TK_OP; TokOp := OP_EQ; Inc(SqlPos); End;
  '<': Begin
   Inc(SqlPos);
   If (SqlPos <= SqlLen) And (SqlTxt[SqlPos] = '=') Then Begin
    TokKind := TK_OP; TokOp := OP_LE; Inc(SqlPos);
   End
   Else If (SqlPos <= SqlLen) And (SqlTxt[SqlPos] = '>') Then Begin
    TokKind := TK_OP; TokOp := OP_NE; Inc(SqlPos);
   End
   Else Begin TokKind := TK_OP; TokOp := OP_LT; End;
  End;
  '>': Begin
   Inc(SqlPos);
   If (SqlPos <= SqlLen) And (SqlTxt[SqlPos] = '=') Then Begin
    TokKind := TK_OP; TokOp := OP_GE; Inc(SqlPos);
   End
   Else Begin TokKind := TK_OP; TokOp := OP_GT; End;
  End;
  '!': Begin
   Inc(SqlPos);
   If (SqlPos <= SqlLen) And (SqlTxt[SqlPos] = '=') Then Begin
    TokKind := TK_OP; TokOp := OP_NE; Inc(SqlPos);
   End
   Else SqlSetError('Caract'#138're ! inattendu');
  End;
  Else Begin
   SqlSetError('Caract'#138're inattendu : ' + C);
   Inc(SqlPos);
  End;
 End;
End;

{ demande 331 : memoire des jetons d'une clause WHERE ou d'une expression
  de SET. ExecSelect, ExecUpdate et ExecDelete relisent la clause pour
  chaque enregistrement (SqlPos := WherePos ; NextToken) : un jeton ne
  depend que de sa position dans SqlTxt, il est lu une fois puis rendu
  tel quel (TokKind, TokKw, TokOp, TokNum, TokStr, TokStart et SqlPos
  apres le jeton). Un jeton dont la lecture signale une erreur n'est pas
  garde. TkCacheOn n'est vrai que pendant la boucle des enregistrements. }
Const
 TK_CMAX = 96;
Var
 TkCacheOn : Boolean;
 TkN       : LongInt;
 TkAt      : Array[1..SQL_MAX + 1] Of Byte;     { position -> entree (0 : aucune) }
 TkPosIn, TkPosOut, TkStartA, TkNumA : Array[1..TK_CMAX] Of LongInt;
 TkKindA, TkKwA, TkOpA : Array[1..TK_CMAX] Of Integer;
 TkStrA    : Array[1..TK_CMAX] Of String;

Procedure TkCacheBegin;
Begin
 TkN := 0;
 TkCacheOn := True;
End;

Procedure TkCacheEnd;
Var K: LongInt;
Begin
 For K := 1 To TkN Do TkAt[TkPosIn[K]] := 0;
 TkN := 0;
 TkCacheOn := False;
End;

Procedure NextToken;
Var P, E: LongInt; WasErr: Boolean;
Begin
 P := SqlPos;
 If (Not TkCacheOn) Or (P < 1) Or (P > SqlLen + 1) Then Begin NextTokenRaw; Exit; End;
 E := TkAt[P];
 If E > 0 Then Begin
  TokKind := TkKindA[E]; TokKw := TkKwA[E]; TokOp := TkOpA[E];
  TokNum := TkNumA[E]; TokStr := TkStrA[E]; TokStart := TkStartA[E];
  SqlPos := TkPosOut[E];
  Exit;
 End;
 WasErr := SqlErr;
 NextTokenRaw;
 If WasErr Or SqlErr Or (TkN >= TK_CMAX) Then Exit;
 Inc(TkN); E := TkN;
 TkPosIn[E] := P; TkAt[P] := E;
 TkKindA[E] := TokKind; TkKwA[E] := TokKw; TkOpA[E] := TokOp;
 TkNumA[E] := TokNum; TkStrA[E] := TokStr; TkStartA[E] := TokStart;
 TkPosOut[E] := SqlPos;
End;

{ demande 331 : comparaison de UpperStr(A) et UpperStr(B) sans copier
  les chaines : -1, 0 ou 1, comme les operateurs de chaines d'OS2PC
  (octets compares jusqu'au premier #0, majuscules de a..z seulement,
  comme UpCase) }
Function SqlCmpUp(Const A, B: String): Integer;
Var I, LA, LB, CA, CB: LongInt;
Begin
 LA := Length(A); LB := Length(B); I := 1;
 Repeat
  If I <= LA Then CA := Ord(A[I]) Else CA := 0;
  If I <= LB Then CB := Ord(B[I]) Else CB := 0;
  If (CA >= 97) And (CA <= 122) Then CA := CA - 32;
  If (CB >= 97) And (CB <= 122) Then CB := CB - 32;
  If CA <> CB Then Begin
   If CA < CB Then SqlCmpUp := -1 Else SqlCmpUp := 1;
   Exit;
  End;
  If CB = 0 Then Begin SqlCmpUp := 0; Exit; End;
  Inc(I);
 Until False;
End;

Function FindTableByName(Const N: String): Integer;
Var I: Integer;
Begin
 FindTableByName := 0;
 For I := 1 To DB.TblCount Do
  If (DB.Tables[I] <> Nil) And (SqlCmpUp(DB.Tables[I]^.Name, N) = 0) Then Begin
   FindTableByName := I; Exit;
  End;
End;

Function FindField(TblIdx: Integer; Const N: String): Integer;
Var I: LongInt; T: PTable;
Begin
 FindField := 0;
 If (TblIdx < 1) Or (TblIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TblIdx]; If T = Nil Then Exit;
 For I := 1 To T^.FldCount Do
  If SqlCmpUp(T^.Fields[I].Name, N) = 0 Then Begin
   FindField := I; Exit;
  End;
End;

Function SqlIsNumeric(Const S: String): Boolean;
Var I, L: LongInt; C: Char; HasDigit: Boolean;
Begin
 { demande 331 : chiffres testes sur place (sans appel de SqlIsDigit) }
 SqlIsNumeric := False;
 L := Length(S);
 If L = 0 Then Exit;
 I := 1;
 If (S[1] = '+') Or (S[1] = '-') Then I := 2;
 HasDigit := False;
 While I <= L Do Begin
  C := S[I];
  If (C >= '0') And (C <= '9') Then HasDigit := True
  Else If C <> '.' Then Exit;
  Inc(I);
 End;
 SqlIsNumeric := HasDigit;
End;

Function SqlNum(Const S: String): Real;
Var R: Real; Code: Integer;
Begin
 Val(S, R, Code);
 If Code <> 0 Then SqlNum := 0 Else SqlNum := R;
End;

{ OS/2 : valeur d'un champ Oui/Non (T/F, Oui/Non, Vrai/Faux) en 1 ou 0,
  pour que "Actif = 1" trouve les cases cochees dans un formulaire }
Function SqlBoolNorm(Const S: String): String;
Var U: String;
Begin
 U := UpperStr(S);
 If (U = 'T') Or (U = 'OUI') Or (U = 'VRAI') Or (U = 'TRUE') Or (U = 'YES') Then SqlBoolNorm := '1'
 Else If (U = 'F') Or (U = 'NON') Or (U = 'FAUX') Or (U = 'FALSE') Or (U = 'NO') Then SqlBoolNorm := '0'
 Else SqlBoolNorm := S;
End;

Function SqlCmpNum(Const A, B: String): Integer;
Var X, Y: Real;
Begin
 X := SqlNum(A); Y := SqlNum(B);
 If X < Y Then SqlCmpNum := -1
 Else If X > Y Then SqlCmpNum := 1
 Else SqlCmpNum := 0;
End;

{ demande 331 : meme resultat que l'original (copies de A et B, jusqu'a
  six SqlIsNumeric et deux UpperStr), sans copie : SqlIsNumeric une fois
  par valeur, SqlBoolNorm seulement pour un nombre compare a un texte }
Function SqlCompare(Const A0, B0: String): Integer;
Var NA, NB: Boolean; T: String;
Begin
 NA := SqlIsNumeric(A0); NB := SqlIsNumeric(B0);
 If NA = NB Then Begin
  If NA Then SqlCompare := SqlCmpNum(A0, B0)
  Else SqlCompare := SqlCmpUp(A0, B0);
 End
 Else If NA Then Begin
  T := SqlBoolNorm(B0);
  If SqlIsNumeric(T) Then SqlCompare := SqlCmpNum(A0, T)
  Else SqlCompare := SqlCmpUp(A0, T);
 End
 Else Begin
  T := SqlBoolNorm(A0);
  If SqlIsNumeric(T) Then SqlCompare := SqlCmpNum(T, B0)
  Else SqlCompare := SqlCmpUp(T, B0);
 End;
End;

{ --- demande 331 : tri par fusion stable sur des cles calculees une fois ---
  SortTable (insertion), le tri de ORDER BY et SortQueryResult (bulles)
  sont des tris stables qui comparent par SqlCompare. Quand toutes les
  valeurs triees sont des nombres (SqlIsNumeric), SqlCompare les compare
  par SqlNum ; quand aucune n'en est un, par UpperStr : dans les deux cas
  c'est un ordre total, et tout tri stable donne exactement le meme
  resultat. La cle de chaque valeur (nombre, ou texte en majuscules) est
  alors calculee une seule fois et les numeros sont tries par fusion
  (n log n comparaisons au lieu de n x n / 4 appels de SqlCompare). Une
  colonne melee (nombres et textes : SqlBoolNorm entre en jeu et l'ordre
  n'est plus forcement total) garde l'algorithme d'origine. }
Type
 TSkNum = Array[1..MAX_RECORDS] Of Real;
 TSkUp  = Array[1..MAX_RECORDS] Of TCellStr;
 TSkIdx = Array[1..MAX_RECORDS] Of LongInt;
 PSkIdx = ^TSkIdx;
Var
 SkNum  : ^TSkNum;
 SkUp   : ^TSkUp;
 SkA, SkB : PSkIdx;
 SkNNum : LongInt;
 SkMode : LongInt;     { 1 : nombres ; 2 : textes ; 0 : colonne melee }
 SkDesc : Boolean;

Function SkAlloc: Boolean;
Begin
 If SkNum = Nil Then GetMem(SkNum, SizeOf(TSkNum));
 If SkUp = Nil Then GetMem(SkUp, SizeOf(TSkUp));
 If SkA = Nil Then GetMem(SkA, SizeOf(TSkIdx));
 If SkB = Nil Then GetMem(SkB, SizeOf(TSkIdx));
 SkAlloc := (SkNum <> Nil) And (SkUp <> Nil) And (SkA <> Nil) And (SkB <> Nil);
 SkNNum := 0;
End;

{ cle de la valeur numero I }
Procedure SkPut(I: LongInt; Const V: String);
Begin
 SkA^[I] := I;
 If SqlIsNumeric(V) Then Begin
  SkNum^[I] := SqlNum(V); Inc(SkNNum);
 End
 Else SkUp^[I] := UpperStr(V);
End;

{ apres les N SkPut : vrai si la colonne est homogene (tri par fusion) }
Function SkReady(N: LongInt; Desc: Boolean): Boolean;
Begin
 If SkNNum = N Then SkMode := 1
 Else If SkNNum = 0 Then SkMode := 2
 Else SkMode := 0;
 SkDesc := Desc;
 SkReady := SkMode <> 0;
End;

{ SqlCompare(valeur I, valeur J), inverse pour un tri decroissant }
Function SkCmp(I, J: LongInt): LongInt; Register;
Var R, K, LA, LB, CA, CB: LongInt;
Begin
 If SkMode = 1 Then Begin
  If SkNum^[I] < SkNum^[J] Then R := -1
  Else If SkNum^[I] > SkNum^[J] Then R := 1
  Else R := 0;
 End
 Else Begin
  { textes deja en majuscules : octets compares jusqu'au premier #0 }
  LA := Length(SkUp^[I]); LB := Length(SkUp^[J]); K := 1;
  Repeat
   If K <= LA Then CA := Ord(SkUp^[I][K]) Else CA := 0;
   If K <= LB Then CB := Ord(SkUp^[J][K]) Else CB := 0;
   If CA <> CB Then Begin
    If CA < CB Then R := -1 Else R := 1;
    Break;
   End;
   If CB = 0 Then Begin R := 0; Break; End;
   Inc(K);
  Until False;
 End;
 If SkDesc Then R := -R;
 SkCmp := R;
End;

{ tri par fusion stable (de bas en haut) des numeros SkA^[1..N] ; a
  egalite, l'ordre de depart est garde }
Procedure SkSort(N: LongInt);
Var W, Lo, Mid, Hi, I, J, K: LongInt; P: PSkIdx;
Begin
 W := 1;
 While W < N Do Begin
  Lo := 1;
  While Lo <= N Do Begin
   Mid := Lo + W - 1; If Mid > N Then Mid := N;
   Hi := Lo + 2 * W - 1; If Hi > N Then Hi := N;
   I := Lo; J := Mid + 1; K := Lo;
   While (I <= Mid) And (J <= Hi) Do Begin
    If SkCmp(SkA^[I], SkA^[J]) <= 0 Then Begin SkB^[K] := SkA^[I]; Inc(I); End
    Else Begin SkB^[K] := SkA^[J]; Inc(J); End;
    Inc(K);
   End;
   While I <= Mid Do Begin SkB^[K] := SkA^[I]; Inc(I); Inc(K); End;
   While J <= Hi Do Begin SkB^[K] := SkA^[J]; Inc(J); Inc(K); End;
   Lo := Lo + 2 * W;
  End;
  P := SkA; SkA := SkB; SkB := P;
  W := W * 2;
 End;
End;

{ lignes 1..N du resultat de requete (colonnes 1..NCol, et QKey si
  WithKey) remises dans l'ordre SkA (nouvelle ligne K = ancienne ligne
  SkA^[K]), par cycles, avec une seule ligne de cote }
Procedure SkApplyQRes(N, NCol: LongInt; WithKey: Boolean);
Var S, K, Src, C: LongInt; TmpR: Array[1..MAX_QRES_COLS] Of TCellStr; TmpK: TCellStr;
Begin
 For K := 1 To N Do SkB^[K] := 0;
 For S := 1 To N Do
  If (SkB^[S] = 0) And (SkA^[S] <> S) Then Begin
   For C := 1 To NCol Do TmpR[C] := QResRows[S, C];
   If WithKey Then TmpK := QKey[S];
   K := S;
   Repeat
    SkB^[K] := 1;
    Src := SkA^[K];
    If Src = S Then Begin
     For C := 1 To NCol Do QResRows[K, C] := TmpR[C];
     If WithKey Then QKey[K] := TmpK;
     Break;
    End;
    For C := 1 To NCol Do QResRows[K, C] := QResRows[Src, C];
    If WithKey Then QKey[K] := QKey[Src];
    K := Src;
   Until False;
  End;
End;

{ tri des lignes 1..N du resultat sur QKey (WithKey) ou sur la colonne
  Col ; faux si la colonne est melee (l'appelant garde son tri) }
Function SkSortQRes(N, NCol, Col: LongInt; WithKey, Desc: Boolean): Boolean;
Var K: LongInt;
Begin
 SkSortQRes := False;
 If (N < 2) Or (N > MAX_RECORDS) Or (Not SkAlloc) Then Exit;
 For K := 1 To N Do
  If WithKey Then SkPut(K, QKey[K]) Else SkPut(K, QResRows[K, Col]);
 If Not SkReady(N, Desc) Then Exit;
 SkSort(N);
 SkApplyQRes(N, NCol, WithKey);
 SkSortQRes := True;
End;

Function SqlLikeMatch(Const S, Pat: String): Boolean;
Var Si, Pi: Integer; US, UP: String;
 Function MatchAt(Si, Pi: Integer): Boolean;
 Begin
  While Pi <= Length(UP) Do Begin
   If UP[Pi] = '%' Then Begin
    Inc(Pi);
    If Pi > Length(UP) Then Begin MatchAt := True; Exit; End;
    While Si <= Length(US) + 1 Do Begin
     If MatchAt(Si, Pi) Then Begin MatchAt := True; Exit; End;
     Inc(Si);
    End;
    MatchAt := False; Exit;
   End
   Else If UP[Pi] = '_' Then Begin
    If Si > Length(US) Then Begin MatchAt := False; Exit; End;
    Inc(Si); Inc(Pi);
   End
   Else Begin
    If (Si > Length(US)) Or (US[Si] <> UP[Pi]) Then Begin MatchAt := False; Exit; End;
    Inc(Si); Inc(Pi);
   End;
  End;
  MatchAt := Si > Length(US);
 End;
Begin
 US := UpperStr(S); UP := UpperStr(Pat);
 SqlLikeMatch := MatchAt(1, 1);
End;

{ Evaluation d'expression : forward decls }
Function EvalExpr(TblIdx, RecIdx: Integer): String; Forward;

{ OS/2 : nombre -> texte en gardant les decimales (l'original tronquait
  tous les calculs a l'entier) }
Function NumToStr(R: Real): String;
Var S: String; K: Integer;
Begin
 If (R > -2000000000.0) And (R < 2000000000.0) And (R = Int(R)) Then Begin
  NumToStr := IntToStr(Round(R)); Exit;
 End;
 If (R > 1.0E15) Or (R < -1.0E15) Then Begin
  Str(R, S); NumToStr := TrimStr(S); Exit;
 End;
 Str(R:0:6, S);
 K := Length(S);
 While (K > 1) And (S[K] = '0') Do Dec(K);
 If S[K] = '.' Then Dec(K);
 NumToStr := Copy(S, 1, K);
End;

Function EvalFactor(TblIdx, RecIdx: Integer): String;
Var V, FldName: String; FIdx: Integer; T: PTable;
Begin
 EvalFactor := '';
 If SqlErr Then Exit;
 Case TokKind Of
  TK_NUMBER: Begin EvalFactor := TokStr; NextToken; End;
  TK_STRING: Begin EvalFactor := TokStr; NextToken; End;
  TK_LPAREN: Begin
   NextToken;
   V := EvalExpr(TblIdx, RecIdx);
   If TokKind <> TK_RPAREN Then SqlSetError(') attendue')
   Else NextToken;
   EvalFactor := V;
  End;
  TK_OP: Begin
   If TokOp = OP_SUB Then Begin
    NextToken;
    V := EvalFactor(TblIdx, RecIdx);
    If SqlIsNumeric(V) Then EvalFactor := NumToStr(-SqlNum(V))
    Else EvalFactor := V;
   End
   Else SqlSetError('Op'#130'rateur inattendu');
  End;
  TK_IDENT: Begin
   FldName := TokStr;
   NextToken;
   { tbl.col ignore tbl prefix }
   If TokKind = TK_DOT Then Begin
    NextToken;
    If TokKind = TK_IDENT Then Begin FldName := TokStr; NextToken; End
    Else SqlSetError('Nom de colonne attendu');
   End;
   If (TblIdx > 0) And (RecIdx > 0) Then Begin
    T := DB.Tables[TblIdx];
    FIdx := FindField(TblIdx, FldName);
    If FIdx = 0 Then SqlSetError('Colonne inconnue : ' + FldName)
    Else If (RecIdx <= T^.RecCount) And (T^.Records[RecIdx] <> Nil) Then
     EvalFactor := T^.Records[RecIdx]^.Values[FIdx];
   End
   Else EvalFactor := FldName;
  End;
  TK_KW: Begin
   Case TokKw Of
    KW_NULL : Begin EvalFactor := ''; NextToken; End;
    KW_TRUE : Begin EvalFactor := 'T'; NextToken; End;
    KW_FALSE: Begin EvalFactor := 'F'; NextToken; End;
    Else SqlSetError('Expression attendue');
   End;
  End;
  Else SqlSetError('Expression attendue');
 End;
End;

Function EvalMul(TblIdx, RecIdx: Integer): String;
Var L, R: String; Op: Integer;
Begin
 L := EvalFactor(TblIdx, RecIdx);
 { OS/2 : * (jeton TK_STAR) et / dans la meme boucle (l'original ne
   reprenait pas / apres un *) }
 While (Not SqlErr) And (((TokKind = TK_OP) And ((TokOp = OP_MUL) Or (TokOp = OP_DIV))) Or
       (TokKind = TK_STAR)) Do Begin
  If TokKind = TK_STAR Then Op := OP_MUL Else Op := TokOp;
  NextToken;
  R := EvalFactor(TblIdx, RecIdx);
  If SqlIsNumeric(L) And SqlIsNumeric(R) Then Begin
   If Op = OP_MUL Then L := NumToStr(SqlNum(L) * SqlNum(R))
   Else If SqlNum(R) <> 0 Then L := NumToStr(SqlNum(L) / SqlNum(R))
   Else L := '0';
  End
  Else L := '';
 End;
 EvalMul := L;
End;

Function EvalAdd(TblIdx, RecIdx: Integer): String;
Var L, R: String; Op: Integer;
Begin
 L := EvalMul(TblIdx, RecIdx);
 While (Not SqlErr) And (TokKind = TK_OP) And ((TokOp = OP_ADD) Or (TokOp = OP_SUB)) Do Begin
  Op := TokOp; NextToken;
  R := EvalMul(TblIdx, RecIdx);
  If SqlIsNumeric(L) And SqlIsNumeric(R) Then Begin
   If Op = OP_ADD Then L := NumToStr(SqlNum(L) + SqlNum(R))
   Else                L := NumToStr(SqlNum(L) - SqlNum(R));
  End
  Else If Op = OP_ADD Then L := L + R
  Else L := '';
 End;
 EvalAdd := L;
End;

Function EvalCmp(TblIdx, RecIdx: Integer): String;
Var L, R: String; Op, Cmp: Integer;
Begin
 L := EvalAdd(TblIdx, RecIdx);
 If (Not SqlErr) And (TokKind = TK_OP) And (TokOp >= OP_EQ) And (TokOp <= OP_GE) Then Begin
  Op := TokOp; NextToken;
  R := EvalAdd(TblIdx, RecIdx);
  Cmp := SqlCompare(L, R);
  Case Op Of
   OP_EQ: If Cmp = 0  Then L := 'T' Else L := 'F';
   OP_NE: If Cmp <> 0 Then L := 'T' Else L := 'F';
   OP_LT: If Cmp < 0  Then L := 'T' Else L := 'F';
   OP_LE: If Cmp <= 0 Then L := 'T' Else L := 'F';
   OP_GT: If Cmp > 0  Then L := 'T' Else L := 'F';
   OP_GE: If Cmp >= 0 Then L := 'T' Else L := 'F';
  End;
 End
 Else If (Not SqlErr) And (TokKind = TK_OP) And (TokOp = OP_LIKE) Then Begin
  NextToken;
  R := EvalAdd(TblIdx, RecIdx);
  If SqlLikeMatch(L, R) Then L := 'T' Else L := 'F';
 End;
 EvalCmp := L;
End;

Function EvalNot(TblIdx, RecIdx: Integer): String;
Var V: String;
Begin
 If (TokKind = TK_KW) And (TokKw = KW_NOT) Then Begin
  NextToken;
  V := EvalNot(TblIdx, RecIdx);
  If V = 'T' Then EvalNot := 'F' Else EvalNot := 'T';
 End
 Else EvalNot := EvalCmp(TblIdx, RecIdx);
End;

Function EvalAndE(TblIdx, RecIdx: Integer): String;
Var L, R: String;
Begin
 L := EvalNot(TblIdx, RecIdx);
 While (Not SqlErr) And (TokKind = TK_KW) And (TokKw = KW_AND) Do Begin
  NextToken;
  R := EvalNot(TblIdx, RecIdx);
  If (L = 'T') And (R = 'T') Then L := 'T' Else L := 'F';
 End;
 EvalAndE := L;
End;

Function EvalOrE(TblIdx, RecIdx: Integer): String;
Var L, R: String;
Begin
 L := EvalAndE(TblIdx, RecIdx);
 While (Not SqlErr) And (TokKind = TK_KW) And (TokKw = KW_OR) Do Begin
  NextToken;
  R := EvalAndE(TblIdx, RecIdx);
  If (L = 'T') Or (R = 'T') Then L := 'T' Else L := 'F';
 End;
 EvalOrE := L;
End;

Function EvalExpr(TblIdx, RecIdx: Integer): String;
Begin
 EvalExpr := EvalOrE(TblIdx, RecIdx);
End;

Function EvalBoolExpr(TblIdx, RecIdx: Integer): Boolean;
Var V: String;
Begin
 V := EvalExpr(TblIdx, RecIdx);
 EvalBoolExpr := (V = 'T') Or ((V <> '') And (V <> 'F') And (V <> '0'));
End;

{ OS/2 : condition WHERE entierement lue (l'original acceptait
  "WHERE Prix 20" et gardait toutes les lignes) }
Function EvalWhere(TblIdx, RecIdx: Integer): Boolean;
Begin
 EvalWhere := EvalBoolExpr(TblIdx, RecIdx);
 If SqlErr Then Exit;
 If Not ((TokKind = TK_EOF) Or (TokKind = TK_SEMI) Or
         ((TokKind = TK_KW) And (TokKw = KW_ORDER))) Then Begin
  SqlSetError('Condition WHERE incompl'#138'te pr'#138's de : ' + TokStr);
  EvalWhere := False;
 End;
End;

Procedure SqlSkipExpr;
Var Depth: Integer;
Begin
 Depth := 0;
 While Not SqlErr Do Begin
  If TokKind = TK_EOF Then Exit;
  If TokKind = TK_SEMI Then Exit;
  If TokKind = TK_LPAREN Then Inc(Depth)
  Else If TokKind = TK_RPAREN Then Begin
   If Depth = 0 Then Exit;
   Dec(Depth);
  End
  Else If Depth = 0 Then Begin
   If TokKind = TK_COMMA Then Exit;
   { OS/2 : WHERE arrete aussi l'expression d'un SET (l'original
     l'avalait : UPDATE ... SET ... WHERE modifiait toutes les lignes) }
   If (TokKind = TK_KW) And ((TokKw = KW_ORDER) Or (TokKw = KW_FROM) Or (TokKw = KW_WHERE)) Then Exit;
  End;
  NextToken;
 End;
End;

{ ----- Type SQL pour CREATE TABLE ----- }
Function SqlMapType(Const N: String): Byte;
Var U: String;
Begin
 U := UpperStr(N);
 SqlMapType := FT_TEXT;
 If (U = 'TEXT') Or (U = 'VARCHAR') Or (U = 'CHAR') Or (U = 'STRING') Then SqlMapType := FT_TEXT
 Else If U = 'MEMO' Then SqlMapType := FT_MEMO
 Else If (U = 'INT') Or (U = 'INTEGER') Or (U = 'SMALLINT') Then SqlMapType := FT_INTEGER
 Else If (U = 'LONG') Or (U = 'BIGINT') Then SqlMapType := FT_LONG
 Else If (U = 'SINGLE') Or (U = 'REAL') Or (U = 'FLOAT') Then SqlMapType := FT_SINGLE
 Else If (U = 'DOUBLE') Or (U = 'NUMERIC') Or (U = 'DECIMAL') Then SqlMapType := FT_DOUBLE
 Else If (U = 'MONEY') Or (U = 'CURRENCY') Then SqlMapType := FT_CURRENCY
 Else If U = 'DATE' Then SqlMapType := FT_DATE
 Else If U = 'TIME' Then SqlMapType := FT_TIME
 Else If (U = 'DATETIME') Or (U = 'TIMESTAMP') Then SqlMapType := FT_DATETIME
 Else If (U = 'BOOL') Or (U = 'BOOLEAN') Or (U = 'YESNO') Or (U = 'BIT') Then SqlMapType := FT_BOOL
 Else If (U = 'AUTONUM') Or (U = 'AUTONUMBER') Or (U = 'COUNTER') Or (U = 'IDENTITY') Or (U = 'SERIAL') Then SqlMapType := FT_AUTONUM
 Else If U = 'OLE' Then SqlMapType := FT_OLE
 Else If U = 'HYPERLINK' Then SqlMapType := FT_HYPERLINK
 Else If (U = 'BINARY') Or (U = 'BLOB') Then SqlMapType := FT_BINARY;
End;

{ ----- Executeurs ----- }
Procedure ExecSelect(Var RowsAffected: Integer); Forward;
Procedure ExecInsert(Var RowsAffected: Integer); Forward;
Procedure ExecUpdate(Var RowsAffected: Integer); Forward;
Procedure ExecDelete(Var RowsAffected: Integer); Forward;
Procedure ExecCreate(Var RowsAffected: Integer); Forward;
Procedure ExecDrop(Var RowsAffected: Integer); Forward;

Procedure ExecSelect(Var RowsAffected: Integer);
Var
 ColCount, I, K, TblIdx, FIdx: Integer;
 ColField: Array[1..MAX_QRES_COLS] Of Integer; { 0=*, sinon field idx }
 ColName : Array[1..MAX_QRES_COLS] Of String;
 ColHdr  : Array[1..MAX_QRES_COLS] Of String;
 StarMode, Distinct, Same: Boolean;
 WherePos: Integer;
 OrderField: Integer;
 OrderDesc: Boolean;
 T: PTable;
 Rec: PRecord;
 Keep: Boolean;
 OutCount: Integer;
 SwapTmp: Array[1..MAX_QRES_COLS] Of String;
 A, B: Integer; Better: Boolean; Cmp: Integer;
Begin
 NextToken;
 Distinct := False;
 If (TokKind = TK_KW) And (TokKw = KW_DISTINCT) Then Begin Distinct := True; NextToken; End;
 ColCount := 0;
 StarMode := False;
 If TokKind = TK_STAR Then Begin
  StarMode := True;
  NextToken;
 End
 Else Begin
  Repeat
   If ColCount >= MAX_QRES_COLS Then Begin SqlSetError('Trop de colonnes'); Exit; End;
   Inc(ColCount);
   If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de colonne attendu'); Exit; End;
   ColName[ColCount] := TokStr;
   ColHdr[ColCount] := '';
   ColField[ColCount] := -1; { sera resolu apres FROM }
   NextToken;
   { Optionnel tbl.col }
   If TokKind = TK_DOT Then Begin
    NextToken;
    If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de colonne attendu apr'#138's .'); Exit; End;
    ColName[ColCount] := TokStr;
    NextToken;
   End;
   If (TokKind = TK_KW) And (TokKw = KW_AS) Then Begin
    NextToken;
    If TokKind <> TK_IDENT Then Begin SqlSetError('Alias attendu apr'#138's AS'); Exit; End;
    ColHdr[ColCount] := TokStr;
    NextToken;
   End;
   If TokKind = TK_COMMA Then NextToken Else Break;
  Until False;
 End;
 If (TokKind <> TK_KW) Or (TokKw <> KW_FROM) Then Begin SqlSetError('FROM attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TblIdx := FindTableByName(TokStr);
 If TblIdx = 0 Then Begin SqlSetError('Table inconnue : ' + TokStr); Exit; End;
 NextToken;
 T := DB.Tables[TblIdx];
 { Resolution des colonnes }
 If StarMode Then Begin
  ColCount := T^.FldCount;
  If ColCount > MAX_QRES_COLS Then ColCount := MAX_QRES_COLS;
  For I := 1 To ColCount Do Begin
   ColField[I] := I;
   ColName[I]  := T^.Fields[I].Name;
   ColHdr[I]   := '';
  End;
 End
 Else
  For I := 1 To ColCount Do Begin
   FIdx := FindField(TblIdx, ColName[I]);
   If FIdx = 0 Then Begin SqlSetError('Colonne inconnue : ' + ColName[I]); Exit; End;
   ColField[I] := FIdx;
  End;
 { WHERE }
 WherePos := 0;
 If (TokKind = TK_KW) And (TokKw = KW_WHERE) Then Begin
  NextToken;
  WherePos := SqlPos;
  { On va re-tokeniser per ligne ; il faut un point de reprise = position
    SqlPos est positionnee APRES le token courant. On veut une position
    qui, quand on Set + NextToken, donne le premier token de WHERE. }
  { Astuce : on sauve TokStr et SqlPos courants. Pour reprendre on memorise
    egalement le debut du token. Simplification : on retokenise en
    reinitialisant SqlPos juste avant l'expression. On retro-cherche en
    soustrayant Length(TokStr) du SqlPos courant si IDENT/NUMBER. Plus
    simple : memoriser SqlPos AVANT NextToken au moment ou on entre dans
    WHERE. Faisons-le via WherePos memorise AVANT le NextToken sortant
    de l'evaluation : on remplace donc par un saut au caractere du token
    courant. }
  { OS/2 : debut exact du jeton (l'original retranchait la longueur du
    jeton, faux apres une parenthese ou une chaine avec '') }
  WherePos := TokStart;
  If WherePos < 1 Then WherePos := 1;
  SqlSkipExpr;
 End;
 { ORDER BY }
 OrderField := 0; OrderDesc := False;
 If (TokKind = TK_KW) And (TokKw = KW_ORDER) Then Begin
  NextToken;
  If (TokKind <> TK_KW) Or (TokKw <> KW_BY) Then Begin SqlSetError('BY attendu'); Exit; End;
  NextToken;
  If TokKind <> TK_IDENT Then Begin SqlSetError('Colonne ORDER BY attendue'); Exit; End;
  OrderField := FindField(TblIdx, TokStr);
  If OrderField = 0 Then Begin SqlSetError('Colonne ORDER BY inconnue'); Exit; End;
  NextToken;
  If TokKind = TK_KW Then Begin
   If TokKw = KW_DESC Then Begin OrderDesc := True; NextToken; End
   Else If TokKw = KW_ASC Then NextToken;
  End;
 End;
 { Setup result }
 QResColCount := ColCount;
 For I := 1 To ColCount Do
  If ColHdr[I] <> '' Then QResColName[I] := ColHdr[I] Else QResColName[I] := ColName[I];
 OutCount := 0;
 { Iteration }
 TkCacheBegin;
 For I := 1 To T^.RecCount Do Begin
  Rec := T^.Records[I];
  If (Rec = Nil) Or Rec^.Deleted Then Continue;
  Keep := True;
  If WherePos > 0 Then Begin
   SqlPos := WherePos;
   NextToken;
   Keep := EvalWhere(TblIdx, I);
   If SqlErr Then Begin TkCacheEnd; Exit; End;
  End;
  If Keep Then Begin
   If OutCount >= MAX_QRES_ROWS Then Continue;
   Inc(OutCount);
   For K := 1 To ColCount Do Begin
    If ColField[K] > 0 Then QResRows[OutCount, K] := Rec^.Values[ColField[K]]
    Else QResRows[OutCount, K] := '';
   End;
   If OrderField > 0 Then QKey[OutCount] := Rec^.Values[OrderField];
  End;
 End;
 TkCacheEnd;
 QResRowCount := OutCount;
 { DISTINCT (ignore par l'original) : lignes en double retirees }
 If Distinct And (OutCount > 1) Then Begin
  OutCount := 1;
  For A := 2 To QResRowCount Do Begin
   Same := False;
   For B := 1 To OutCount Do
    If Not Same Then Begin
     Same := True;
     For K := 1 To ColCount Do
      If QResRows[A, K] <> QResRows[B, K] Then Same := False;
    End;
   If Not Same Then Begin
    Inc(OutCount);
    For K := 1 To ColCount Do QResRows[OutCount, K] := QResRows[A, K];
    QKey[OutCount] := QKey[A];
   End;
  End;
  QResRowCount := OutCount;
 End;
 { Tri }
 { OS/2 : la cle de tri est gardee a part (QKey) : ORDER BY sur une
   colonne absente du SELECT triait rien dans l'original }
 { demande 331 : tri par fusion quand la cle est homogene (voir SkSort) ;
   sinon le tri a bulles d'origine }
 If (OrderField > 0) And (OutCount > 1) And
    (Not SkSortQRes(OutCount, ColCount, 0, True, OrderDesc)) Then
  For A := 2 To OutCount Do
   For B := OutCount DownTo A Do Begin
    Cmp := SqlCompare(QKey[B-1], QKey[B]);
    If OrderDesc Then Better := Cmp < 0 Else Better := Cmp > 0;
    If Better Then Begin
     For K := 1 To ColCount Do SwapTmp[K] := QResRows[B-1, K];
     For K := 1 To ColCount Do QResRows[B-1, K] := QResRows[B, K];
     For K := 1 To ColCount Do QResRows[B, K] := SwapTmp[K];
     SwapTmp[1] := QKey[B-1]; QKey[B-1] := QKey[B]; QKey[B] := SwapTmp[1];
    End;
   End;
 RowsAffected := OutCount;
End;

Procedure ExecInsert(Var RowsAffected: Integer);
Var
 TblIdx, I, FIdx: Integer;
 ColList: Array[1..MAX_FIELDS] Of Integer;
 ColCount: Integer;
 HasCols: Boolean;
 T: PTable;
 Rec: PRecord;
 RIdx: Integer;
 V: String;
Begin
 NextToken;
 If (TokKind <> TK_KW) Or (TokKw <> KW_INTO) Then Begin SqlSetError('INTO attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TblIdx := FindTableByName(TokStr);
 If TblIdx = 0 Then Begin SqlSetError('Table inconnue'); Exit; End;
 T := DB.Tables[TblIdx];
 NextToken;
 HasCols := False; ColCount := 0;
 If TokKind = TK_LPAREN Then Begin
  HasCols := True;
  NextToken;
  Repeat
   If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de colonne attendu'); Exit; End;
   FIdx := FindField(TblIdx, TokStr);
   If FIdx = 0 Then Begin SqlSetError('Colonne inconnue : ' + TokStr); Exit; End;
   Inc(ColCount); ColList[ColCount] := FIdx;
   NextToken;
   If TokKind = TK_COMMA Then NextToken Else Break;
  Until False;
  If TokKind <> TK_RPAREN Then Begin SqlSetError(') attendue'); Exit; End;
  NextToken;
 End;
 If (TokKind <> TK_KW) Or (TokKw <> KW_VALUES) Then Begin SqlSetError('VALUES attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_LPAREN Then Begin SqlSetError('( attendue'); Exit; End;
 NextToken;
 RIdx := NewRecord(TblIdx);
 If RIdx = 0 Then Begin SqlSetError('Capacit'#130' maximale atteinte'); Exit; End;
 Rec := T^.Records[RIdx];
 I := 0;
 Repeat
  Inc(I);
  V := EvalExpr(TblIdx, 0);
  If SqlErr Then Exit;
  If HasCols Then Begin
   If I > ColCount Then Begin SqlSetError('Trop de valeurs'); Exit; End;
   FIdx := ColList[I];
  End
  Else FIdx := I;
  If (FIdx >= 1) And (FIdx <= T^.FldCount) Then Begin
   { OS/2 : Oui/Non ecrit T ou F comme la feuille et le formulaire }
   If T^.Fields[FIdx].FType = FT_BOOL Then Begin
    If (V = '1') Or (V = '-1') Or (SqlBoolNorm(V) = '1') Then V := 'T'
    Else If (V = '0') Or (SqlBoolNorm(V) = '0') Then V := 'F';
   End;
   Rec^.Values[FIdx] := V;
  End;
  If TokKind = TK_COMMA Then NextToken Else Break;
 Until False;
 If TokKind <> TK_RPAREN Then Begin SqlSetError(') attendue'); Exit; End;
 NextToken;
 { Auto-incremente NumeroAuto si non specifie ; OS/2 : une valeur
   donnee (fichier .SQL) fait avancer le compteur, sinon le numero
   suivant reprenait a 1 et donnait des doublons }
 For I := 1 To T^.FldCount Do
  If T^.Fields[I].FType = FT_AUTONUM Then Begin
   If Rec^.Values[I] = '' Then Begin
    Rec^.Values[I] := IntToStr(T^.NextAutoNum);
    Inc(T^.NextAutoNum);
   End
   Else If StrToIntDef(Rec^.Values[I], 0) >= T^.NextAutoNum Then
    T^.NextAutoNum := StrToIntDef(Rec^.Values[I], 0) + 1;
  End;
 T^.Dirty := True; DB.Dirty := True;
 RowsAffected := 1;
End;

Procedure ExecUpdate(Var RowsAffected: Integer);
Var
 TblIdx, FIdx, I, NSet: Integer;
 SetField: Array[1..MAX_FIELDS] Of Integer;
 SetExprPos: Array[1..MAX_FIELDS] Of Integer;
 T: PTable;
 WherePos: Integer; Keep: Boolean;
 Rec: PRecord;
 V: String;
Begin
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TblIdx := FindTableByName(TokStr);
 If TblIdx = 0 Then Begin SqlSetError('Table inconnue'); Exit; End;
 T := DB.Tables[TblIdx];
 NextToken;
 If (TokKind <> TK_KW) Or (TokKw <> KW_SET) Then Begin SqlSetError('SET attendu'); Exit; End;
 NextToken;
 NSet := 0;
 Repeat
  If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de colonne attendu'); Exit; End;
  FIdx := FindField(TblIdx, TokStr);
  If FIdx = 0 Then Begin SqlSetError('Colonne inconnue : ' + TokStr); Exit; End;
  Inc(NSet); SetField[NSet] := FIdx;
  NextToken;
  If (TokKind <> TK_OP) Or (TokOp <> OP_EQ) Then Begin SqlSetError('= attendu'); Exit; End;
  NextToken;
  SetExprPos[NSet] := TokStart;
  If SetExprPos[NSet] < 1 Then SetExprPos[NSet] := 1;
  SqlSkipExpr;
  If TokKind = TK_COMMA Then NextToken Else Break;
 Until False;
 WherePos := 0;
 If (TokKind = TK_KW) And (TokKw = KW_WHERE) Then Begin
  NextToken;
  WherePos := TokStart;
  If WherePos < 1 Then WherePos := 1;
  SqlSkipExpr;
 End;
 RowsAffected := 0;
 TkCacheBegin;
 For I := 1 To T^.RecCount Do Begin
  Rec := T^.Records[I];
  If (Rec = Nil) Or Rec^.Deleted Then Continue;
  If WherePos > 0 Then Begin
   SqlPos := WherePos; NextToken;
   Keep := EvalWhere(TblIdx, I);
   If SqlErr Then Begin TkCacheEnd; Exit; End;
   If Not Keep Then Continue;
  End;
  For FIdx := 1 To NSet Do Begin
   SqlPos := SetExprPos[FIdx]; NextToken;
   V := EvalExpr(TblIdx, I);
   If SqlErr Then Begin TkCacheEnd; Exit; End;
   Rec^.Values[SetField[FIdx]] := V;
  End;
  Inc(RowsAffected);
 End;
 TkCacheEnd;
 T^.Dirty := True; DB.Dirty := True;
End;

Procedure ExecDelete(Var RowsAffected: Integer);
Var TblIdx, I: Integer; T: PTable; Rec: PRecord; WherePos: Integer; Keep: Boolean;
Begin
 NextToken;
 If (TokKind <> TK_KW) Or (TokKw <> KW_FROM) Then Begin SqlSetError('FROM attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TblIdx := FindTableByName(TokStr);
 If TblIdx = 0 Then Begin SqlSetError('Table inconnue'); Exit; End;
 T := DB.Tables[TblIdx];
 NextToken;
 WherePos := 0;
 If (TokKind = TK_KW) And (TokKw = KW_WHERE) Then Begin
  NextToken;
  WherePos := TokStart;
  If WherePos < 1 Then WherePos := 1;
  SqlSkipExpr;
 End;
 RowsAffected := 0;
 TkCacheBegin;
 For I := 1 To T^.RecCount Do Begin
  Rec := T^.Records[I];
  If (Rec = Nil) Or Rec^.Deleted Then Continue;
  If WherePos > 0 Then Begin
   SqlPos := WherePos; NextToken;
   Keep := EvalWhere(TblIdx, I);
   If SqlErr Then Begin TkCacheEnd; Exit; End;
   If Not Keep Then Continue;
  End;
  Rec^.Deleted := True;
  Inc(RowsAffected);
 End;
 TkCacheEnd;
 T^.Dirty := True; DB.Dirty := True;
End;

Procedure ExecCreate(Var RowsAffected: Integer);
Var TName, FName, TType: String; T: PTable; F: PField;
 SzN: LongInt; SzCode: Integer; TIdx: Integer;
Begin
 NextToken;
 If (TokKind <> TK_KW) Or (TokKw <> KW_TABLE) Then Begin SqlSetError('TABLE attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TName := TokStr;
 If FindTableByName(TName) <> 0 Then Begin SqlSetError('Table existe d'#130'j'#133''); Exit; End;
 NextToken;
 If TokKind <> TK_LPAREN Then Begin SqlSetError('( attendue'); Exit; End;
 NextToken;
 TIdx := NewTable(TName);
 If TIdx = 0 Then Begin SqlSetError('Capacit'#130' maximale atteinte'); Exit; End;
 T := DB.Tables[TIdx];
 Repeat
  If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de colonne attendu'); Exit; End;
  FName := TokStr;
  NextToken;
  If TokKind <> TK_IDENT Then Begin SqlSetError('Type attendu pour ' + FName); Exit; End;
  TType := TokStr;
  NextToken;
  If TokKind = TK_LPAREN Then Begin
   NextToken;
   If TokKind <> TK_NUMBER Then Begin SqlSetError('Taille attendue'); Exit; End;
   Val(TokStr, SzN, SzCode);
   NextToken;
   If TokKind = TK_COMMA Then Begin NextToken;
    If TokKind = TK_NUMBER Then NextToken;
   End;
   If TokKind <> TK_RPAREN Then Begin SqlSetError(') attendue'); Exit; End;
   NextToken;
  End
  Else SzN := 0;
  If T^.FldCount < MAX_FIELDS Then Begin
   Inc(T^.FldCount);
   F := @T^.Fields[T^.FldCount];
   FillChar(F^, SizeOf(TField), 0);
   F^.Name  := FName;
   F^.FType := SqlMapType(TType);
   If SzN > 0 Then F^.Size := SzN Else F^.Size := TypeDefaultSize(F^.FType);
   F^.AllowNull := True;
  End;
  { Tolere les contraintes inline : NOT NULL, PRIMARY KEY, UNIQUE,
    DEFAULT <val>, etc. On lit jusqu'au prochain , ou ) }
  While (TokKind <> TK_COMMA) And (TokKind <> TK_RPAREN) And
        (TokKind <> TK_EOF) Do Begin
   If TokKind = TK_IDENT Then Begin
    If UpperStr(TokStr) = 'PRIMARY' Then Begin
     F^.PrimaryKey := True; F^.AllowNull := False;
    End;
   End;
   If TokKind = TK_KW Then Begin
    If TokKw = KW_NOT Then F^.AllowNull := False;
   End;
   NextToken;
  End;
  If TokKind = TK_COMMA Then NextToken Else Break;
 Until False;
 If TokKind <> TK_RPAREN Then Begin SqlSetError(') attendue'); Exit; End;
 NextToken;
 T^.Dirty := True; DB.Dirty := True;
 RowsAffected := 0;
 ComputeNavLayout;
End;

Procedure ExecDrop(Var RowsAffected: Integer);
Var TblIdx: Integer;
Begin
 NextToken;
 If (TokKind <> TK_KW) Or (TokKw <> KW_TABLE) Then Begin SqlSetError('TABLE attendu'); Exit; End;
 NextToken;
 If TokKind <> TK_IDENT Then Begin SqlSetError('Nom de table attendu'); Exit; End;
 TblIdx := FindTableByName(TokStr);
 If TblIdx = 0 Then Begin SqlSetError('Table inconnue'); Exit; End;
 RemoveTable(TblIdx);
 RowsAffected := 0;
 NextToken;
 ComputeNavLayout;
End;

{ execute l'instruction deja placee dans SqlTxt[1..SqlLen] }
Procedure ExecSqlCore;
Var Affected, StmtKw: Integer;
Begin
 SqlPos    := 1;
 SqlErr    := False;
 SqlErrMsg := '';
 QResColCount := 0;
 QResRowCount := 0;
 Affected := 0;
 NextToken;
 StmtKw := TokKw;
 If TokKind <> TK_KW Then Begin
  If TokKind = TK_EOF Then Begin QStatusMsg := 'SQL vide'; QStatusErr := True; Exit; End;
  SqlSetError('Mot-cl'#130' SQL attendu');
 End
 Else
  Case TokKw Of
   KW_SELECT: ExecSelect(Affected);
   KW_INSERT: ExecInsert(Affected);
   KW_UPDATE: ExecUpdate(Affected);
   KW_DELETE: ExecDelete(Affected);
   KW_CREATE: ExecCreate(Affected);
   KW_DROP  : ExecDrop(Affected);
   Else SqlSetError('Instruction non prise en charge');
  End;
 If SqlErr Then Begin
  QStatusMsg := 'Erreur : ' + SqlErrMsg;
  QStatusErr := True;
 End
 Else Begin
  QStatusErr := False;
  If StmtKw = KW_SELECT Then
   QStatusMsg := IntToStr(Affected) + ' ligne(s) retourn'#130'e(s)'
  Else
   QStatusMsg := IntToStr(Affected) + ' ligne(s) trait'#130'e(s)';
 End;
End;

Procedure ExecSql(Const Src: String);
Var I: Integer;
Begin
 SqlLen := Length(Src);
 For I := 1 To SqlLen Do SqlTxt[I] := Src[I];
 ExecSqlCore;
End;

{ ====================================================================== }
{                       VUE REQUETE (Phase 4)                            }
{ ====================================================================== }

Procedure QueryComputeColW;
Var I, J, L, M: Integer;
Begin
 For I := 1 To QResColCount Do Begin
  M := Length(QResColName[I]) * 8 + 12;
  For J := 1 To QResRowCount Do Begin
   L := Length(QResRows[J, I]) * 8 + 12;
   If L > M Then M := L;
  End;
  If M < 50 Then M := 50;
  If M > 280 Then M := 280;
  QResColW[I] := M;
 End;
End;

Function CurQuery: PQuery;
Begin
 If (CurQryIdx >= 1) And (CurQryIdx <= DB.QryCount) Then CurQuery := DB.Queries[CurQryIdx]
 Else CurQuery := Nil;
End;

Procedure DrawQueryEditor(X1, Y1, X2, Y2: Integer);
Var
 PaneX1, PaneY1, PaneX2, PaneY2, CurX, CurY, I, LineH, MaxCharsPerLine, LineCount: Integer;
 Ch: Char; CaretPxX, CaretPxY: Integer;
Begin
 DrawSunken(X1, Y1, X2, Y2, CLR_GRID_BG, CLR_WIN_LO, CLR_WIN_HI);
 PaneX1 := X1 + 4; PaneY1 := Y1 + 4;
 PaneX2 := X2 - 4; PaneY2 := Y2 - 4;
 SetColor(CLR_BLACK);
 LineH := 12;
 { OS/2 : caracteres de 8 points (l'original comptait 6 points et les
   lettres se chevauchaient) ; CR LF = une seule fin de ligne }
 MaxCharsPerLine := (PaneX2 - PaneX1) Div 8;
 If MaxCharsPerLine < 10 Then MaxCharsPerLine := 10;
 CurX := PaneX1; CurY := PaneY1; LineCount := 0;
 CaretPxX := CurX; CaretPxY := CurY;
 For I := 1 To Length(QSqlBuf) Do Begin
  If I = QCaret + 1 Then Begin CaretPxX := CurX; CaretPxY := CurY; End;
  Ch := QSqlBuf[I];
  If (Ch = #10) And (I > 1) And (QSqlBuf[I - 1] = #13) Then Continue;
  If (Ch = #10) Or (Ch = #13) Then Begin
   CurX := PaneX1; CurY := CurY + LineH; Inc(LineCount);
   If CurY + LineH > PaneY2 Then Break;
   Continue;
  End;
  If (CurX - PaneX1) Div 8 >= MaxCharsPerLine Then Begin
   CurX := PaneX1; CurY := CurY + LineH;
   If CurY + LineH > PaneY2 Then Break;
  End;
  If Ch >= ' ' Then Begin
   OutTextXY(CurX, CurY + 2, Ch);
   CurX := CurX + 8;
  End;
 End;
 If QCaret >= Length(QSqlBuf) Then Begin CaretPxX := CurX; CaretPxY := CurY; End;
 If (QFocus = 0) And BlinkState Then Begin
  SetColor(CLR_BLACK);
  Line(CaretPxX, CaretPxY, CaretPxX, CaretPxY + LineH - 2);
 End;
End;

Procedure DrawQueryResults(X1, Y1, X2, Y2: Integer);
Var
 I, J, Cx, RowH, HdrH, VisRows, VisCols, MaxRow, Y, ColX, ColW, TextLen: Integer;
 S: String;
 Sel: Boolean;
Begin
 DrawSunken(X1, Y1, X2, Y2, CLR_GRID_BG, CLR_WIN_LO, CLR_WIN_HI);
 If QResColCount = 0 Then Begin
  SetColor(CLR_DGRAY);
  OutTextXY(X1 + 8, Y1 + 8, 'Pas de r'#130'sultat. Tapez une instruction SQL et F5 pour l''ex'#130'cuter.');
  Exit;
 End;
 HdrH := GRID_HDR_H; RowH := ROW_H;
 { Entete }
 FillBox(X1 + 2, Y1 + 2, X2 - 2, Y1 + 2 + HdrH, CLR_GRID_HDR_BG);
 SetColor(CLR_GRID_HDR_FG);
 Cx := X1 + 4;
 For I := QResColScroll + 1 To QResColCount Do Begin
  If Cx >= X2 - 4 Then Break;
  ColW := QResColW[I];
  If Cx + ColW > X2 - 2 Then ColW := X2 - 2 - Cx;
  S := QResColName[I];
  TextLen := Length(S) * 8;
  If TextLen > ColW - 6 Then S := Copy(S, 1, (ColW - 6) Div 8);
  OutTextXY(Cx + 3, Y1 + 6, S);
  SetColor(CLR_WIN_LO);
  Line(Cx + ColW - 1, Y1 + 2, Cx + ColW - 1, Y1 + 2 + HdrH);
  SetColor(CLR_GRID_HDR_FG);
  Cx := Cx + ColW;
 End;
 SetColor(CLR_WIN_LO);
 Line(X1 + 2, Y1 + 2 + HdrH, X2 - 2, Y1 + 2 + HdrH);
 { Lignes }
 Y := Y1 + 3 + HdrH;
 VisRows := (Y2 - Y - 2) Div RowH;
 If VisRows < 1 Then VisRows := 1;
 MaxRow := QResScroll + VisRows;
 If MaxRow > QResRowCount Then MaxRow := QResRowCount;
 VisCols := QResColCount;
 For J := QResScroll + 1 To MaxRow Do Begin
  Sel := (QFocus = 1) And (J = QResSelRow);
  If Sel Then FillBox(X1 + 2, Y, X2 - 2, Y + RowH - 1, CLR_GRID_SEL_BG);
  Cx := X1 + 4;
  For I := QResColScroll + 1 To VisCols Do Begin
   If Cx >= X2 - 4 Then Break;
   ColW := QResColW[I];
   If Cx + ColW > X2 - 2 Then ColW := X2 - 2 - Cx;
   S := QResRows[J, I];
   If Length(S) > (ColW - 6) Div 8 Then S := Copy(S, 1, (ColW - 6) Div 8);
   If Sel Then SetColor(CLR_GRID_SEL_FG) Else SetColor(CLR_GRID_TEXT);
   OutTextXY(Cx + 3, Y + 2, S);
   SetColor(CLR_GRID_LINE);
   Line(Cx + ColW - 1, Y, Cx + ColW - 1, Y + RowH);
   Cx := Cx + ColW;
  End;
  SetColor(CLR_GRID_LINE);
  Line(X1 + 2, Y + RowH - 1, X2 - 2, Y + RowH - 1);
  Y := Y + RowH;
 End;
End;

Procedure DrawQueryView;
Var
 Y0, X1, X2, EditY1, EditY2, ResY1, ResY2: Integer;
 Q: PQuery; Title: String;
Begin
 HideMouse;
 Y0 := ToolY2 + 1;
 FillBox(0, Y0, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_WIN_BG);
 { Titre }
 X1 := 4; X2 := SCREEN_W - 4;
 FillBox(X1, Y0 + 2, X2, Y0 + 16, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 Q := CurQuery;
 If Q <> Nil Then Title := 'Requ'#136'te : ' + Q^.Name
 Else Title := 'Requ'#136'te : (nouvelle)';
 OutTextXY(X1 + 6, Y0 + 5, Title);
 OutTextXY(X2 - 8 - TextWidth('F5 Ex'#130'cuter  F6 Basculer  Echap Retour'), Y0 + 5,
           'F5 Ex'#130'cuter  F6 Basculer  Echap Retour');
 SetColor(CLR_WIN_TEXT);
 { Editeur SQL (haut) ; OS/2 : libelles sous la barre de titre }
 EditY1 := Y0 + 32;
 QSplitY := EditY1 + 112;
 EditY2 := QSplitY - 2;
 OutTextXY(X1 + 4, EditY1 - 11, 'SQL :');
 DrawQueryEditor(X1, EditY1, X2, EditY2);
 { Splitter }
 DrawRaised(X1, QSplitY, X2, QSplitY + 3, CLR_WIN_BG, CLR_WIN_HI, CLR_WIN_LO);
 { Resultats (bas) }
 ResY1 := QSplitY + 18;
 ResY2 := SCREEN_H - STAT_H - 18;
 OutTextXY(X1 + 4, ResY1 - 11, 'R'#130'sultat :');
 QueryComputeColW;
 DrawQueryResults(X1, ResY1, X2, ResY2);
 { Status }
 SetColor(CLR_WIN_TEXT);
 If QStatusErr Then SetColor(CLR_RED);
 If QStatusMsg <> '' Then OutTextXY(X1 + 4, ResY2 + 4, QStatusMsg);
 ShowMouse;
End;

{ ====================================================================== }
{                       VUE GENERIQUE (placeholders)                     }
{ ====================================================================== }

Function CurForm: PForm;
Begin
 If (CurFrmIdx >= 1) And (CurFrmIdx <= DB.FrmCount) Then
  CurForm := DB.Forms[CurFrmIdx]
 Else
  CurForm := Nil;
End;

Procedure FormBindTable;
Var Frm: PForm;
Begin
 Frm := CurForm;
 If Frm = Nil Then Exit;
 If (Frm^.SrcTable >= 1) And (Frm^.SrcTable <= DB.TblCount) Then Begin
  CurTblIdx := Frm^.SrcTable;
  If CurFldIdx < 1 Then CurFldIdx := 1;
  If CurFldIdx > DB.Tables[CurTblIdx]^.FldCount Then CurFldIdx := DB.Tables[CurTblIdx]^.FldCount;
  If CurRecIdx < 1 Then CurRecIdx := 1;
  If CurRecIdx > DB.Tables[CurTblIdx]^.RecCount Then
   CurRecIdx := DB.Tables[CurTblIdx]^.RecCount;
  If CurRecIdx < 1 Then CurRecIdx := 1;
 End;
End;

Procedure FormComputeLayout(T: PTable);
Var Avail: Integer;
Begin
 FormLabelX := 20;
 FormEditX  := 180;
 FormEditX2 := SCREEN_W - 24;
 FormFldY0  := ToolY2 + 26;
 FormFldH   := 22;
 FormBtnH   := 24;
 FormBtnY   := SCREEN_H - STAT_H - 6 - FormBtnH;
 Avail := FormBtnY - 8 - FormFldY0;
 If Avail < FormFldH Then FormVisFlds := 1
 Else FormVisFlds := Avail Div FormFldH;
 If T <> Nil Then
  If FormVisFlds > T^.FldCount Then FormVisFlds := T^.FldCount;
 If FormVisFlds < 1 Then FormVisFlds := 1;
End;

Function FormFieldRowY(Idx: Integer): Integer; Register;
Begin
 FormFieldRowY := FormFldY0 + (Idx - FormScroll) * FormFldH;
End;

Procedure DrawFormNavBtn(X1, Y1, X2, Y2: Integer; Const Cap: String);
Begin
 DrawRaised(X1, Y1, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 OutTextXY(X1 + ((X2 - X1) - TextWidth(Cap)) Div 2,
           Y1 + ((Y2 - Y1) - 8) Div 2, Cap);
End;

Procedure FormGetNavBtnRect(Idx: Integer; Var X1, Y1, X2, Y2: Integer);
Var W, Gap, X0: Integer;
Begin
 W := 56; Gap := 4;
 X0 := 12 + (Idx - 1) * (W + Gap);
 X1 := X0; Y1 := FormBtnY;
 X2 := X0 + W - 1; Y2 := FormBtnY + FormBtnH - 1;
End;

Procedure DrawFormFieldRow(T: PTable; FldIdx, Y: Integer);
Var F: PField; V, S: String;
    EX1, EY1, EX2, EY2, Cx: Integer;
    IsBool, Checked, Sel: Boolean;
Begin
 F := @T^.Fields[FldIdx];
 IsBool := F^.FType = FT_BOOL;
 Sel := FldIdx = CurFldIdx;
 SetColor(CLR_BLACK);
 OutTextXY(FormLabelX, Y + (FormFldH - 8) Div 2, F^.Name + ' :');
 EX1 := FormEditX;
 EY1 := Y + 2;
 EX2 := FormEditX2;
 EY2 := Y + FormFldH - 4;
 If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then V := ''
 Else V := T^.Records[CurRecIdx]^.Values[FldIdx];
 If IsBool Then Begin
  Checked := (V = 'T') Or (V = '1') Or (V = 'Oui') Or (V = 'Yes') Or (V = 'True');
  DrawCheckBox(EX1, Y + (FormFldH - 12) Div 2, Checked);
  If Sel Then Begin
   SetColor(CLR_BLACK);
   Rectangle(EX1 - 2, Y + (FormFldH - 12) Div 2 - 2,
             EX1 + 13, Y + (FormFldH - 12) Div 2 + 13);
  End;
  Exit;
 End;
 DrawSunken(EX1, EY1, EX2, EY2, CLR_WHITE, CLR_WIN_HI, CLR_WIN_LO);
 If Sel And EditMode Then Begin
  S := EditBuf;
  While (Length(S) > 0) And (TextWidth(S) > EX2 - EX1 - 6) Do
   S := Copy(S, 2, Length(S) - 1);
  SetColor(CLR_BLACK);
  OutTextXY(EX1 + 4, EY1 + ((EY2 - EY1) - 8) Div 2, S);
  If BlinkState Then Begin
   Cx := EditCaret; If Cx > Length(S) Then Cx := Length(S);
   Cx := EX1 + 4 + TextWidth(Copy(S, 1, Cx));
   SetColor(CLR_BLACK);
   Line(Cx, EY1 + 3, Cx, EY2 - 3);
  End;
 End
 Else Begin
  If F^.FType = FT_AUTONUM Then SetColor(CLR_DGRAY) Else SetColor(CLR_BLACK);
  S := V;
  While (Length(S) > 0) And (TextWidth(S) > EX2 - EX1 - 6) Do
   S := Copy(S, 1, Length(S) - 1);
  OutTextXY(EX1 + 4, EY1 + ((EY2 - EY1) - 8) Div 2, S);
  If Sel Then Begin
   SetColor(CLR_BLUE);
   Rectangle(EX1 - 1, EY1 - 1, EX2 + 1, EY2 + 1);
  End;
 End;
End;

Procedure DrawFormView;
Var Frm: PForm; T: PTable;
    I, Y, X1, Y1, X2, Y2: Integer;
    Title, Pos: String;
Begin
 HideMouse;
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_WIN_BG);
 Frm := CurForm;
 If Frm = Nil Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Aucun formulaire ouvert.');
  ShowMouse; Exit;
 End;
 FormBindTable;
 If (Frm^.SrcTable < 1) Or (Frm^.SrcTable > DB.TblCount) Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Formulaire ' + Frm^.Name + ' : table source absente.');
  ShowMouse; Exit;
 End;
 T := DB.Tables[Frm^.SrcTable];
 FormComputeLayout(T);
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, ToolY2 + 22, CLR_DLG_TITLE_BG);
 SetColor(CLR_WHITE);
 Title := 'Formulaire : ' + Frm^.Name + '  -  Table : ' + T^.Name;
 OutTextXY(8, ToolY2 + 7, Title);
 SetColor(CLR_LGRAY);
 If Length(Title) < 44 Then
  OutTextXY(SCREEN_W - 8 - TextWidth('Tab Maj+Tab Echap'), ToolY2 + 7, 'Tab Maj+Tab Echap');
 If FormScroll < 1 Then FormScroll := 1;
 If FormScroll > CurFldIdx Then FormScroll := CurFldIdx;
 If CurFldIdx >= FormScroll + FormVisFlds Then
  FormScroll := CurFldIdx - FormVisFlds + 1;
 If FormScroll < 1 Then FormScroll := 1;
 If (T^.FldCount > 0) And (FormScroll + FormVisFlds - 1 > T^.FldCount) Then
  FormScroll := T^.FldCount - FormVisFlds + 1;
 If FormScroll < 1 Then FormScroll := 1;
 If T^.FldCount = 0 Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(FormLabelX, FormFldY0 + 4, '(Aucun champ dans la table)');
 End
 Else For I := FormScroll To FormScroll + FormVisFlds - 1 Do Begin
  If I > T^.FldCount Then Break;
  Y := FormFieldRowY(I);
  DrawFormFieldRow(T, I, Y);
 End;
 If T^.FldCount > FormVisFlds Then Begin
  SetColor(CLR_DGRAY);
  OutTextXY(SCREEN_W - 70, FormFldY0,
            IntToStr(FormScroll) + '-' +
            IntToStr(FormScroll + FormVisFlds - 1) + '/' +
            IntToStr(T^.FldCount));
 End;
 FormGetNavBtnRect(1, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, '|<');
 FormGetNavBtnRect(2, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, '<');
 FormGetNavBtnRect(3, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, '>');
 FormGetNavBtnRect(4, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, '>|');
 FormGetNavBtnRect(5, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, 'Nouv.');
 FormGetNavBtnRect(6, X1, Y1, X2, Y2); DrawFormNavBtn(X1, Y1, X2, Y2, 'Suppr.');
 If T^.RecCount = 0 Then Pos := 'Aucun enregistrement'
 Else Pos := 'Enr. ' + IntToStr(CurRecIdx) + ' / ' + IntToStr(T^.RecCount);
 SetColor(CLR_BLACK);
 OutTextXY(SCREEN_W - 8 - TextWidth(Pos),
           FormBtnY + (FormBtnH - 8) Div 2, Pos);
 ShowMouse;
End;

Function CurReport: PReport;
Begin
 If (CurRptIdx >= 1) And (CurRptIdx <= DB.RptCount) Then
  CurReport := DB.Reports[CurRptIdx]
 Else
  CurReport := Nil;
End;

Procedure RptComputeLayout(T: PTable);
Var I, X, FldW, Avail: Integer;
    F: PField;
Begin
 RptBodyY1 := ToolY2 + 60;
 RptBtnH   := 22;
 RptBtnY   := SCREEN_H - STAT_H - 6 - RptBtnH;
 RptBodyY2 := RptBtnY - 8;
 If RptBodyY2 < RptBodyY1 + ROW_H Then RptBodyY2 := RptBodyY1 + ROW_H;
 RptRowsPerPage := (RptBodyY2 - RptBodyY1 - GRID_HDR_H) Div ROW_H;
 If RptRowsPerPage < 1 Then RptRowsPerPage := 1;
 If T = Nil Then Exit;
 X := 12;
 Avail := SCREEN_W - 24;
 For I := 1 To T^.FldCount Do Begin
  F := @T^.Fields[I];
  Case F^.FType Of
   FT_INTEGER, FT_LONG, FT_AUTONUM         : FldW := 60;
   FT_SINGLE, FT_DOUBLE, FT_CURRENCY       : FldW := 80;
   FT_DATE, FT_TIME                        : FldW := 70;
   FT_DATETIME                             : FldW := 110;
   FT_BOOL                                 : FldW := 36;
   FT_MEMO                                 : FldW := 120;
  Else
   If F^.Size > 0 Then FldW := F^.Size * 7 + 12 Else FldW := 80;
  End;
  If FldW < TextWidth(F^.Name) + 12 Then FldW := TextWidth(F^.Name) + 12;
  If FldW > 200 Then FldW := 200;
  If FldW < 36  Then FldW := 36;
  RptColX[I] := X;
  RptColW[I] := FldW;
  X := X + FldW;
  If X > Avail Then RptColW[I] := Avail - RptColX[I];
  If X > Avail Then Break;
 End;
End;

Procedure RptDrawBtn(X1, Y1, X2, Y2: Integer; Const Cap: String);
Begin
 DrawRaised(X1, Y1, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 OutTextXY(X1 + ((X2 - X1) - TextWidth(Cap)) Div 2,
           Y1 + ((Y2 - Y1) - 8) Div 2, Cap);
End;

Procedure RptGetBtnRect(Idx: Integer; Var X1, Y1, X2, Y2: Integer);
Var W, Gap, X0: Integer;
Begin
 W := 56; Gap := 4;
 X0 := 12 + (Idx - 1) * (W + Gap);
 X1 := X0; Y1 := RptBtnY;
 X2 := X0 + W - 1; Y2 := RptBtnY + RptBtnH - 1;
End;

Procedure DrawReportView;
Var Rpt: PReport; T: PTable;
    I, J, RowIdx, BaseY, ClipX2: Integer;
    X1, Y1, X2, Y2, RecsTotal, FirstRec, LastRec: Integer;
    Title, Pos, S: String;
    R: PRecord;
Begin
 HideMouse;
 FillBox(0, ToolY2 + 1, SCREEN_W - 1, SCREEN_H - STAT_H - 1, CLR_WHITE);
 Rpt := CurReport;
 If Rpt = Nil Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Aucun '#130'tat ouvert.');
  ShowMouse; Exit;
 End;
 If (Rpt^.SrcTable < 1) Or (Rpt^.SrcTable > DB.TblCount) Then Begin
  SetColor(CLR_BLACK);
  OutTextXY(20, ToolY2 + 20, 'Etat ' + Rpt^.Name + ' : table source absente.');
  ShowMouse; Exit;
 End;
 T := DB.Tables[Rpt^.SrcTable];
 RptComputeLayout(T);
 { Compte les enregistrements non supprimes }
 RecsTotal := 0;
 For I := 1 To T^.RecCount Do
  If (T^.Records[I] <> Nil) And (Not T^.Records[I]^.Deleted) Then Inc(RecsTotal);
 If RecsTotal = 0 Then RptPageCount := 1
 Else RptPageCount := (RecsTotal + RptRowsPerPage - 1) Div RptRowsPerPage;
 If RptPage < 1 Then RptPage := 1;
 If RptPage > RptPageCount Then RptPage := RptPageCount;
 { Page simulee : bordure et titre }
 FillBox(8, ToolY2 + 6, SCREEN_W - 9, SCREEN_H - STAT_H - 4, CLR_WHITE);
 SetColor(CLR_WIN_LO);
 Rectangle(8, ToolY2 + 6, SCREEN_W - 9, SCREEN_H - STAT_H - 4);
 SetColor(CLR_BLACK);
 SetTextStyle(0, 0, 2);
 Title := Rpt^.Name;
 OutTextXY((SCREEN_W - TextWidth(Title)) Div 2, ToolY2 + 16, Title);
 SetTextStyle(0, 0, 1);
 OutTextXY(16, ToolY2 + 42, 'Table source : ' + T^.Name);
 OutTextXY(SCREEN_W - 200, ToolY2 + 42,
           'Page ' + IntToStr(RptPage) + ' / ' + IntToStr(RptPageCount));
 { En-tete grille }
 ClipX2 := SCREEN_W - 12;
 FillBox(12, RptBodyY1, ClipX2, RptBodyY1 + GRID_HDR_H, CLR_LGRAY);
 SetColor(CLR_WIN_HI);
 HLine(12, ClipX2, RptBodyY1, CLR_WIN_HI);
 SetColor(CLR_WIN_LO);
 HLine(12, ClipX2, RptBodyY1 + GRID_HDR_H, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 For I := 1 To T^.FldCount Do Begin
  If RptColX[I] = 0 Then Break;
  If RptColX[I] + RptColW[I] > ClipX2 Then Break;
  S := T^.Fields[I].Name;
  While (Length(S) > 0) And (TextWidth(S) > RptColW[I] - 6) Do
   S := Copy(S, 1, Length(S) - 1);
  SetColor(CLR_BLACK);  { OS/2 : VLine change la couleur courante }
  OutTextXY(RptColX[I] + 4, RptBodyY1 + 4, S);
  If I > 1 Then VLine(RptColX[I], RptBodyY1, RptBodyY1 + GRID_HDR_H, CLR_WIN_LO);
 End;
 { Lignes }
 FirstRec := (RptPage - 1) * RptRowsPerPage + 1;
 LastRec  := FirstRec + RptRowsPerPage - 1;
 RowIdx := 0;
 J := 0;
 BaseY := RptBodyY1 + GRID_HDR_H;
 For I := 1 To T^.RecCount Do Begin
  If (T^.Records[I] = Nil) Or (T^.Records[I]^.Deleted) Then Continue;
  Inc(J);
  If J < FirstRec Then Continue;
  If J > LastRec  Then Break;
  R := T^.Records[I];
  Y1 := BaseY + RowIdx * ROW_H;
  Y2 := Y1 + ROW_H - 1;
  If (RowIdx And 1) = 1 Then FillBox(12, Y1, ClipX2, Y2, CLR_LGRAY);
  SetColor(CLR_BLACK);
  X1 := 0;
  For X2 := 1 To T^.FldCount Do Begin
   If RptColX[X2] = 0 Then Break;
   If RptColX[X2] + RptColW[X2] > ClipX2 Then Break;
   S := R^.Values[X2];
   If T^.Fields[X2].FType = FT_BOOL Then Begin
    If (S = 'T') Or (S = '1') Or (S = 'Oui') Then S := '[X]' Else S := '[ ]';
   End;
   While (Length(S) > 0) And (TextWidth(S) > RptColW[X2] - 6) Do
    S := Copy(S, 1, Length(S) - 1);
   SetColor(CLR_BLACK);
   OutTextXY(RptColX[X2] + 4, Y1 + (ROW_H - 8) Div 2, S);
   If X2 > 1 Then VLine(RptColX[X2], Y1, Y2, CLR_LGRAY);
   X1 := RptColX[X2] + RptColW[X2];
  End;
  HLine(12, ClipX2, Y2, CLR_LGRAY);
  Inc(RowIdx);
 End;
 SetColor(CLR_WIN_LO);
 Rectangle(12, RptBodyY1, ClipX2, BaseY + RptRowsPerPage * ROW_H);
 { Pied : total et boutons }
 SetColor(CLR_BLACK);
 OutTextXY(16, RptBodyY2 - 12,
           'Total : ' + IntToStr(RecsTotal) + ' enregistrement(s)');
 RptGetBtnRect(1, X1, Y1, X2, Y2); RptDrawBtn(X1, Y1, X2, Y2, '|<');
 RptGetBtnRect(2, X1, Y1, X2, Y2); RptDrawBtn(X1, Y1, X2, Y2, '<');
 RptGetBtnRect(3, X1, Y1, X2, Y2); RptDrawBtn(X1, Y1, X2, Y2, '>');
 RptGetBtnRect(4, X1, Y1, X2, Y2); RptDrawBtn(X1, Y1, X2, Y2, '>|');
 Pos := 'Echap  PgPr/PgSv';
 SetColor(CLR_BLACK);
 OutTextXY(SCREEN_W - 8 - TextWidth(Pos),
           RptBtnY + (RptBtnH - 8) Div 2, Pos);
 ShowMouse;
End;

{ ====================================================================== }
{                       VUE RELATIONS                                    }
{ ====================================================================== }

Procedure RelComputeArea;
Begin
 RelArea1 := ToolY2 + 4;
 RelBtnH  := 22;
 RelBtnY  := SCREEN_H - STAT_H - 6 - RelBtnH;
 RelArea2 := RelBtnY - 6;
End;

Procedure RelInitLayout;
Var I, Cols, Col, Row, BoxW, BoxH, Gx, Gy, FldCount, RowTop, RowMax: Integer;
Begin
 RelComputeArea;
 If DB.TblCount < 1 Then Exit;
 { OS/2 : jusqu'a 4 boites par rangee et hauteur de rangee = plus haute
   boite de la rangee (dans l'original, les boites se chevauchaient des
   que les tables n'avaient pas le meme nombre de champs) }
 Cols := DB.TblCount;
 If Cols > 4 Then Cols := 4;
 BoxW := (SCREEN_W - 24) Div Cols - 12;
 If BoxW < 110 Then BoxW := 110;
 If BoxW > 180 Then BoxW := 180;
 RowTop := RelArea1 + 26; RowMax := 0;
 For I := 1 To DB.TblCount Do Begin
  If DB.Tables[I] = Nil Then Begin
   RelBoxX[I] := 0; RelBoxY[I] := 0;
   RelBoxW[I] := 0; RelBoxH[I] := 0;
   Continue;
  End;
  FldCount := DB.Tables[I]^.FldCount;
  If FldCount > 8 Then FldCount := 8;
  BoxH := 18 + FldCount * 12 + 4;
  Col := (I - 1) Mod Cols;
  Row := (I - 1) Div Cols;
  If (Col = 0) And (I > 1) Then Begin
   RowTop := RowTop + RowMax + 22; RowMax := 0;
  End;
  If BoxH > RowMax Then RowMax := BoxH;
  Gx := 12 + Col * (BoxW + 12);
  Gy := RowTop;
  If Gy + BoxH > RelArea2 - 4 Then
   Gy := RelArea1 + 26 + (Row Mod 3) * 40;
  RelBoxX[I] := Gx;
  RelBoxY[I] := Gy;
  RelBoxW[I] := BoxW;
  RelBoxH[I] := BoxH;
 End;
 RelLayoutDone := True;
End;

Procedure RelGetBtnRect(Idx: Integer; Var X1, Y1, X2, Y2: Integer);
Const W = 104; Gap = 6;
Begin
 X1 := 12 + (Idx - 1) * (W + Gap);
 X2 := X1 + W - 1;
 Y1 := RelBtnY;
 Y2 := RelBtnY + RelBtnH - 1;
End;

Procedure RelDrawBtn(X1, Y1, X2, Y2: Integer; Const Cap: String);
Var Tw: Integer;
Begin
 DrawRaised(X1, Y1, X2, Y2, CLR_LGRAY, CLR_WIN_HI, CLR_WIN_LO);
 SetColor(CLR_BLACK);
 Tw := TextWidth(Cap);
 OutTextXY(X1 + ((X2 - X1) - Tw) Div 2, Y1 + ((Y2 - Y1) - 8) Div 2, Cap);
End;

Function RelFieldRowY(TblIdx, FldOrdinal: Integer): Integer; Register;
Begin
 RelFieldRowY := RelBoxY[TblIdx] + 18 + (FldOrdinal - 1) * 12 + 6;
End;

Procedure RelDrawTableBox(I: Integer);
Var T: PTable; X1, Y1, X2, Y2, J, Yt, MaxFlds: Integer; S: String;
Begin
 If (I < 1) Or (I > DB.TblCount) Or (DB.Tables[I] = Nil) Then Exit;
 T := DB.Tables[I];
 X1 := RelBoxX[I];
 Y1 := RelBoxY[I];
 X2 := X1 + RelBoxW[I] - 1;
 Y2 := Y1 + RelBoxH[I] - 1;
 DropShadow(X1, Y1, X2, Y2);
 DrawRaised(X1, Y1, X2, Y2, CLR_WHITE, CLR_WIN_HI, CLR_WIN_LO);
 { Bandeau titre }
 FillBox(X1 + 2, Y1 + 2, X2 - 2, Y1 + 15, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 S := T^.Name;
 If TextWidth(S) > RelBoxW[I] - 12 Then
  While (Length(S) > 0) And (TextWidth(S + '..') > RelBoxW[I] - 12) Do
   Delete(S, Length(S), 1);
 OutTextXY(X1 + 6, Y1 + 4, S);
 { Champs }
 MaxFlds := T^.FldCount;
 If MaxFlds > 8 Then MaxFlds := 8;
 For J := 1 To MaxFlds Do Begin
  Yt := RelFieldRowY(I, J) - 4;
  SetColor(CLR_BLACK);
  S := T^.Fields[J].Name;
  If T^.Fields[J].PrimaryKey Then S := S + ' *';
  If TextWidth(S) > RelBoxW[I] - 12 Then
   While (Length(S) > 0) And (TextWidth(S + '..') > RelBoxW[I] - 12) Do
    Delete(S, Length(S), 1);
  OutTextXY(X1 + 6, Yt, S);
 End;
 If T^.FldCount > MaxFlds Then Begin
  SetColor(CLR_DGRAY);
  OutTextXY(X1 + 6, Y2 - 10, '...');
 End;
End;

Procedure RelDrawJoin(R: PRelation; Selected: Boolean);
Var T1, T2: Integer; Y1L, Y2L, X1L, X2L, Mx, My: Integer; Col: Integer;
Begin
 T1 := R^.TblFromIdx; T2 := R^.TblToIdx;
 If (T1 < 1) Or (T1 > DB.TblCount) Or (DB.Tables[T1] = Nil) Then Exit;
 If (T2 < 1) Or (T2 > DB.TblCount) Or (DB.Tables[T2] = Nil) Then Exit;
 If (R^.FldFromIdx < 1) Or (R^.FldFromIdx > DB.Tables[T1]^.FldCount) Then Exit;
 If (R^.FldToIdx < 1) Or (R^.FldToIdx > DB.Tables[T2]^.FldCount) Then Exit;
 { Determine cote droit/gauche pour points d'ancrage }
 If RelBoxX[T1] + RelBoxW[T1] Div 2 <= RelBoxX[T2] + RelBoxW[T2] Div 2 Then Begin
  X1L := RelBoxX[T1] + RelBoxW[T1] - 1;
  X2L := RelBoxX[T2];
 End Else Begin
  X1L := RelBoxX[T1];
  X2L := RelBoxX[T2] + RelBoxW[T2] - 1;
 End;
 Y1L := RelFieldRowY(T1, R^.FldFromIdx);
 Y2L := RelFieldRowY(T2, R^.FldToIdx);
 If Selected Then Col := CLR_LRED Else Col := CLR_BLUE;
 SetColor(Col);
 Line(X1L, Y1L, X2L, Y2L);
 If Selected Then Begin
  Line(X1L, Y1L - 1, X2L, Y2L - 1);
  Line(X1L, Y1L + 1, X2L, Y2L + 1);
 End;
 { Marqueur 1 cote source }
 SetColor(CLR_BLACK);
 OutTextXY(X1L + 4 * (Ord(X2L > X1L) * 2 - 1) - 4, Y1L - 10, '1');
 { Marqueur infini (N) cote cible }
 Mx := X2L + 4 * (Ord(X1L > X2L) * 2 - 1) - 4;
 My := Y2L - 10;
 OutTextXY(Mx, My, 'N');
 If R^.Enforce Then Begin
  SetColor(CLR_DGRAY);
  OutTextXY((X1L + X2L) Div 2 - 4, (Y1L + Y2L) Div 2 - 4, '#');
 End;
End;

Procedure DrawRelationsView;
Var I, X1, Y1, X2, Y2: Integer; Hint, S: String;
Begin
 RelComputeArea;
 If Not RelLayoutDone Then RelInitLayout;
 HideMouse;
 FillBox(0, RelArea1, SCREEN_W - 1, RelArea2, CLR_WIN_BG);
 { Bandeau titre du mode }
 FillBox(0, RelArea1, SCREEN_W - 1, RelArea1 + 16, CLR_DLG_TITLE_BG);
 SetColor(CLR_DLG_TITLE_FG);
 OutTextXY(8, RelArea1 + 4, 'Relations - ' + DB.Name);
 SetColor(CLR_BLACK);
 If DB.TblCount = 0 Then Begin
  OutTextXY(20, RelArea1 + 40,
            'Aucune table. Cr'#130'ez d''abord des tables.');
 End Else Begin
  { Boites tables }
  For I := 1 To DB.TblCount Do RelDrawTableBox(I);
  { Lignes de jointure }
  For I := 1 To DB.RelCount Do
   If DB.Relations[I] <> Nil Then
    RelDrawJoin(DB.Relations[I], I = RelSelIdx);
 End;
 { Barre de boutons }
 FillBox(0, RelBtnY - 4, SCREEN_W - 1, RelBtnY + RelBtnH + 2, CLR_LGRAY);
 HLine(0, SCREEN_W - 1, RelBtnY - 4, CLR_WIN_HI);
 RelGetBtnRect(1, X1, Y1, X2, Y2); RelDrawBtn(X1, Y1, X2, Y2, 'Ajouter...');
 RelGetBtnRect(2, X1, Y1, X2, Y2); RelDrawBtn(X1, Y1, X2, Y2, 'Supprimer');
 RelGetBtnRect(3, X1, Y1, X2, Y2); RelDrawBtn(X1, Y1, X2, Y2, 'R'#130'organiser');
 RelGetBtnRect(4, X1, Y1, X2, Y2); RelDrawBtn(X1, Y1, X2, Y2, 'Fermer');
 SetColor(CLR_BLACK);
 If RelSelIdx > 0 Then Begin
  S := 'Relation : ' + DB.Relations[RelSelIdx]^.Name;
  If Length(S) > 20 Then S := Copy(S, 1, 20);
  OutTextXY(SCREEN_W - 8 - TextWidth(S),
            RelBtnY + (RelBtnH - 8) Div 2 - 7, S);
 End;
 Hint := 'Tab Suppr Inser Echap';
 S := '';
 OutTextXY(SCREEN_W - 8 - TextWidth(Hint),
           RelBtnY + (RelBtnH - 8) Div 2 + 5, Hint);
 ShowMouse;
End;

Function RelTableAt(MX, MY: Integer): Integer;
Var I: Integer;
Begin
 RelTableAt := 0;
 For I := DB.TblCount DownTo 1 Do
  If (DB.Tables[I] <> Nil) And
     InRect(MX, MY, RelBoxX[I], RelBoxY[I],
                    RelBoxX[I] + RelBoxW[I] - 1,
                    RelBoxY[I] + RelBoxH[I] - 1) Then Begin
   RelTableAt := I; Exit;
  End;
End;

Function RelHitTest(MX, MY: Integer): Integer;
Var I, T1, T2: Integer; R: PRelation;
    X1L, Y1L, X2L, Y2L: Integer;
    Dx, Dy, NumL, DenL: LongInt;
Begin
 RelHitTest := 0;
 For I := 1 To DB.RelCount Do Begin
  R := DB.Relations[I];
  If R = Nil Then Continue;
  T1 := R^.TblFromIdx; T2 := R^.TblToIdx;
  If (T1 < 1) Or (T1 > DB.TblCount) Or (DB.Tables[T1] = Nil) Then Continue;
  If (T2 < 1) Or (T2 > DB.TblCount) Or (DB.Tables[T2] = Nil) Then Continue;
  If (R^.FldFromIdx < 1) Or (R^.FldFromIdx > DB.Tables[T1]^.FldCount) Then Continue;
  If (R^.FldToIdx < 1) Or (R^.FldToIdx > DB.Tables[T2]^.FldCount) Then Continue;
  If RelBoxX[T1] + RelBoxW[T1] Div 2 <= RelBoxX[T2] + RelBoxW[T2] Div 2 Then Begin
   X1L := RelBoxX[T1] + RelBoxW[T1] - 1;
   X2L := RelBoxX[T2];
  End Else Begin
   X1L := RelBoxX[T1];
   X2L := RelBoxX[T2] + RelBoxW[T2] - 1;
  End;
  Y1L := RelFieldRowY(T1, R^.FldFromIdx);
  Y2L := RelFieldRowY(T2, R^.FldToIdx);
  { Distance point-segment, tol = 4 px }
  Dx := X2L - X1L; Dy := Y2L - Y1L;
  DenL := Dx*Dx + Dy*Dy;
  If DenL = 0 Then Continue;
  NumL := (LongInt(MX - X1L)*Dx + LongInt(MY - Y1L)*Dy);
  If (NumL < 0) Or (NumL > DenL) Then Continue;
  { Cross product magnitude / sqrt(DenL); compare squared }
  NumL := LongInt(MX - X1L)*Dy - LongInt(MY - Y1L)*Dx;
  If NumL < 0 Then NumL := -NumL;
  If LongInt(NumL)*NumL <= 16 * DenL Then Begin
   RelHitTest := I; Exit;
  End;
 End;
End;

{ ====================================================================== }
{                       REDRAW                                           }
{ ====================================================================== }

{ OS/2 : titre de la fenetre de PM : Acces - nom du fichier }
Function WindowTitle: String;
Var S: String; K: Integer;
Begin
 S := DB.FileName;
 K := Length(S);
 While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
 S := Copy(S, K + 1, 255);
 If S = '' Then S := DB.Name;
 WindowTitle := 'Acc'#138's - ' + S;
End;

Procedure RedrawAll;
Begin
 HideMouse;
 FillBox(0, MENU_H, SCREEN_W - 1, SCREEN_H - 1, CLR_WIN_BG);
 ShowMouse;
 SetTitle(WindowTitle);
 DrawToolbar;
 Case CurView Of
  VIEW_NAV    : DrawNavView;
  VIEW_DSHEET : DrawDSheetView;
  VIEW_DESIGN : DrawDesignView;
  VIEW_QUERY  : DrawQueryView;
  VIEW_FORM   : DrawFormView;
  VIEW_REPORT : DrawReportView;
  VIEW_RELATIONS : DrawRelationsView;
 End;
 DrawStatusBar;
End;

Procedure Redraw;
Begin
 If NeedFullRedraw Then Begin
  RedrawAll;
  NeedFullRedraw := False;
  NeedGridRedraw := False;
  NeedMenuRedraw := False;
  NeedStatRedraw := False;
  NeedDropRedraw := False;
  NeedNavRedraw  := False;
  Exit;
 End;
 If NeedMenuRedraw Then Begin DrawToolbar; NeedMenuRedraw := False; End;
 If NeedGridRedraw Then Begin
  Case CurView Of
   VIEW_DSHEET: DrawDSheetView;
  End;
  NeedGridRedraw := False;
 End;
 If NeedNavRedraw And (CurView = VIEW_NAV) Then Begin
  DrawNavView; NeedNavRedraw := False;
 End;
 If NeedStatRedraw Then Begin DrawStatusBar; NeedStatRedraw := False; End;
End;

{ ====================================================================== }
{                       ACTIONS                                          }
{ ====================================================================== }

{ ====================================================================== }
{                       LOGO / IMAGES (vectoriel)                        }
{ ====================================================================== }

{ Dessine une cle stylisee (logo Access) centree en (Cx, Cy).
  S = facteur d'echelle approx. en pixels (rayon de l'anneau). }
Procedure DrawAccessLogo(Cx, Cy, S: Integer);
Var ShaftLen, ToothH, ToothW, R1, R2, Hole, K: Integer;
    X, Y: Integer;
Begin
 R1   := S;
 R2   := S Div 2;
 Hole := S Div 3;
 ShaftLen := S * 4;
 ToothH   := S Div 2 + 1;
 ToothW   := S Div 2 + 1;
 { Ombre }
 SetFillStyle(1, CLR_BLACK);
 SetColor(CLR_BLACK);
 FillEllipse(Cx + 2, Cy + 3, R1 + 1, R1 + 1);
 FillBox(Cx + R1 + 2, Cy + 3 - R2 Div 2, Cx + R1 + ShaftLen + 2,
         Cy + 3 + R2 Div 2, CLR_BLACK);
 { Anneau exterieur en magenta }
 SetFillStyle(1, CLR_LMAGENTA);
 SetColor(CLR_LMAGENTA);
 FillEllipse(Cx, Cy, R1, R1);
 { Bordure de l'anneau }
 SetColor(CLR_MAGENTA);
 Circle(Cx, Cy, R1);
 { Trou central }
 SetFillStyle(1, CLR_WHITE);
 SetColor(CLR_WHITE);
 FillEllipse(Cx, Cy, Hole, Hole);
 SetColor(CLR_DGRAY);
 Circle(Cx, Cy, Hole);
 { Tige (shaft) }
 FillBox(Cx + R1 - 2, Cy - R2 Div 2, Cx + R1 + ShaftLen,
         Cy + R2 Div 2, CLR_LMAGENTA);
 SetColor(CLR_MAGENTA);
 Rectangle(Cx + R1 - 2, Cy - R2 Div 2, Cx + R1 + ShaftLen,
           Cy + R2 Div 2);
 { Deux dents }
 X := Cx + R1 + ShaftLen - ToothW;
 Y := Cy + R2 Div 2;
 FillBox(X, Y, X + ToothW, Y + ToothH, CLR_LMAGENTA);
 SetColor(CLR_MAGENTA); Rectangle(X, Y, X + ToothW, Y + ToothH);
 X := Cx + R1 + ShaftLen Div 2;
 FillBox(X, Y, X + ToothW Div 2, Y + ToothH - 2, CLR_LMAGENTA);
 SetColor(CLR_MAGENTA); Rectangle(X, Y, X + ToothW Div 2, Y + ToothH - 2);
 { Reflet (highlight) sur l'anneau }
 SetColor(CLR_WHITE);
 K := R1 - 2;
 Arc(Cx, Cy, 100, 160, K);
End;

{ A propos : la boite dessinee de la version DOS (logo de la cle), dans
  une fenetre de dialogue de PM }
Procedure ActionAbout;
Var X1, Y1, X2, Y2: Integer; K: Char;
Begin
 X1 := 110; Y1 := 60; X2 := 530; Y2 := 360;
 CatEnter;
 DlgFrame(X1, Y1, X2, Y2, 'A propos d''Acc'+#138+'s');
 HideMouse;
 { Logo }
 DrawAccessLogo(X1 + 32, Y1 + 84, 16);
 { Texte }
 SetColor(CLR_BLACK);
 SetTextStyle(DefaultFont, HorizDir, 2);
 OutTextXY(X1 + 140, Y1 + 28, 'Acc'+#138+'s');
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetColor(CLR_BLUE);
 OutTextXY(X1 + 140, Y1 + 52, 'Gestionnaire de bases de donn'#130'es');
 OutTextXY(X1 + 140, Y1 + 64, 'pour OS2-Zero (Office-0)');
 SetColor(CLR_BLACK);
 OutTextXY(X1 + 140, Y1 + 82, 'Version 1.00 - 2026');
 OutTextXY(X1 + 140, Y1 + 98, '(c) Sylvain Maltais');
 OutTextXY(X1 + 140, Y1 + 114,'www.gladir.com');
 { Separateur }
 HLine(X1 + 16, X2 - 16, Y1 + 140, CLR_DGRAY);
 HLine(X1 + 16, X2 - 16, Y1 + 141, CLR_WIN_HI);
 { Caracteristiques }
 SetColor(CLR_BLACK);
 OutTextXY(X1 + 20, Y1 + 152, 'Tables, requ'#136'tes SQL, formulaires, '#130'tats,');
 OutTextXY(X1 + 20, Y1 + 164, 'relations, import et export.');
 OutTextXY(X1 + 20, Y1 + 180, 'Formats : .MDB (binaire)  .SQL  .CSV');
 OutTextXY(X1 + 20, Y1 + 196, 'Compilateur : OS2PC (Presentation Manager)');
 OutTextXY(X1 + 20, Y1 + 212, 'Port'#130' depuis ACCESS.PAS (d'#130'p'#147't OFFICE-0)');
 SetColor(CLR_DGRAY);
 OutTextXY(X1 + 20, Y1 + 232, 'Raccourcis : F1 Aide  F11 Base  F5 Ex'#130'cuter');
 OutTextXY(X1 + 20, Y1 + 246, '             Ctrl+N/O/S/P  Ctrl+Z/Y');
 DlgBtn(X2 - 90, Y2 - 32, X2 - 20, Y2 - 12, 'OK', False, True);
 ShowMouse;
 Repeat
  UpdateMouse;
  If KeyPressed Then Begin
   K := ReadKey;
   If K = #0 Then ReadKey;
   If (K = #13) Or (K = #27) Or (K = ' ') Then Break;
  End;
  If LeftPressed Then
   If InRect(Mouse.X, Mouse.Y, X2 - 90, Y2 - 32, X2 - 20, Y2 - 12) Then Break;
  If TestMode Then Break;
 Until False;
 CatLeave;
 NeedFullRedraw := True;
End;

Function ConfirmDiscardChanges: Boolean; Forward;
Function ShowFileDialog(Const Title: String; Var FName: String; Save: Boolean;
                        Const Exts: String): Boolean; Forward;
Procedure SaveQuerySql; Forward;

Procedure ActionQuit;
Begin
 If ConfirmDiscardChanges Then Quitting := True;
End;

Procedure ActionView(V: Integer);
Begin
 If V <> CurView Then DsWPtr := Nil;   { champs peut-etre changes }
 CurView := V;
 NeedFullRedraw := True;
End;

Procedure ActionNavObjType(OT: Integer);
Begin
 CurObjType := OT;
 NavSelObj  := 1;
 NavScroll  := 0;
 NeedFullRedraw := True;
End;

Procedure ActionOpenSelectedObj;
Begin
 Case CurObjType Of
  OBJ_TABLE:
   If (NavSelObj >= 1) And (NavSelObj <= DB.TblCount) Then Begin
    CurTblIdx := NavSelObj;
    CurRecIdx := 1;
    CurFldIdx := 1;
    DsFirstCol := 1; DsWPtr := Nil;
    CurView   := VIEW_DSHEET;
    NeedFullRedraw := True;
   End;
  OBJ_QUERY:
   If (NavSelObj >= 1) And (NavSelObj <= DB.QryCount) And (DB.Queries[NavSelObj] <> Nil) Then Begin
    CurQryIdx := NavSelObj;
    QSqlBuf := DB.Queries[NavSelObj]^.SQL + DB.Queries[NavSelObj]^.SQL2;
    QCaret  := Length(QSqlBuf);
    QFocus  := 0;
    QResColCount := 0; QResRowCount := 0;
    QStatusMsg := ''; QStatusErr := False;
    QDirty := False;
    CurView := VIEW_QUERY;
    NeedFullRedraw := True;
   End;
  OBJ_FORM:
   If (NavSelObj >= 1) And (NavSelObj <= DB.FrmCount) And (DB.Forms[NavSelObj] <> Nil) Then Begin
    CurFrmIdx := NavSelObj;
    If (DB.Forms[NavSelObj]^.SrcTable >= 1) And
       (DB.Forms[NavSelObj]^.SrcTable <= DB.TblCount) Then Begin
     CurTblIdx := DB.Forms[NavSelObj]^.SrcTable;
     CurFldIdx := 1;
     CurRecIdx := 1;
     If DB.Tables[CurTblIdx]^.RecCount < 1 Then CurRecIdx := 0;
    End;
    FormScroll := 1;
    CurView := VIEW_FORM;
    NeedFullRedraw := True;
   End;
  OBJ_REPORT:
   If (NavSelObj >= 1) And (NavSelObj <= DB.RptCount) And (DB.Reports[NavSelObj] <> Nil) Then Begin
    CurRptIdx := NavSelObj;
    If (DB.Reports[NavSelObj]^.SrcTable >= 1) And
       (DB.Reports[NavSelObj]^.SrcTable <= DB.TblCount) Then
     CurTblIdx := DB.Reports[NavSelObj]^.SrcTable;
    RptPage := 1;
    CurView := VIEW_REPORT;
    NeedFullRedraw := True;
   End;
 End;
End;

Procedure ActionFirstRec;
Begin
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) And
    (DB.Tables[CurTblIdx] <> Nil) Then
  If DB.Tables[CurTblIdx]^.RecCount > 0 Then Begin
   CurRecIdx := 1; NeedGridRedraw := True; NeedStatRedraw := True;
  End;
End;

Procedure ActionLastRec;
Begin
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) And
    (DB.Tables[CurTblIdx] <> Nil) Then
  If DB.Tables[CurTblIdx]^.RecCount > 0 Then Begin
   CurRecIdx := DB.Tables[CurTblIdx]^.RecCount;
   NeedGridRedraw := True; NeedStatRedraw := True;
  End;
End;

Procedure ActionPrevRec;
Begin
 If CurRecIdx > 1 Then Begin
  Dec(CurRecIdx); NeedGridRedraw := True; NeedStatRedraw := True;
 End;
End;

Procedure ActionNextRec;
Begin
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) And
    (DB.Tables[CurTblIdx] <> Nil) Then
  If CurRecIdx < DB.Tables[CurTblIdx]^.RecCount Then Begin
   Inc(CurRecIdx); NeedGridRedraw := True; NeedStatRedraw := True;
  End;
End;

Procedure ActionInsRec;
Var T: PTable; I: Integer; R: PRecord; Op: PUndoOp; FType: Byte;
Begin
 If EditMode Then CommitEdit;
 T := CurTable;
 If T = Nil Then Exit;
 If T^.RecCount >= MAX_RECORDS Then Begin
  StatusMsg := 'Limite d''enregistrements atteinte.';
  NeedStatRedraw := True; Exit;
 End;
 If CurRecIdx < 1 Then CurRecIdx := 1;
 If CurRecIdx > T^.RecCount + 1 Then CurRecIdx := T^.RecCount + 1;
 GetMem(R, SizeOf(TRecordData));
 FillChar(R^, SizeOf(TRecordData), 0);
 For I := 1 To T^.FldCount Do Begin
  FType := T^.Fields[I].FType;
  If FType = FT_AUTONUM Then Begin
   R^.Values[I] := IntToStr(T^.NextAutoNum);
   Inc(T^.NextAutoNum);
  End
  Else If T^.Fields[I].DefaultVal <> '' Then
   R^.Values[I] := T^.Fields[I].DefaultVal
  Else
   R^.Values[I] := '';
 End;
 For I := T^.RecCount Downto CurRecIdx Do T^.Records[I + 1] := T^.Records[I];
 T^.Records[CurRecIdx] := R;
 Inc(T^.RecCount);
 T^.Dirty := True; DB.Dirty := True;

 GetMem(Op, SizeOf(TUndoOp));
 FillChar(Op^, SizeOf(TUndoOp), 0);
 Op^.Kind   := UND_INSREC;
 Op^.TblIdx := CurTblIdx;
 Op^.RecIdx := CurRecIdx;
 Op^.RecBak := R^;
 UndoPush(Op);
 NeedGridRedraw := True; NeedStatRedraw := True;
End;

Procedure ActionDelRec;
Var T: PTable; I: Integer; R: PRecord; Op: PUndoOp;
Begin
 If EditMode Then CancelEdit;
 T := CurTable;
 If T = Nil Then Exit;
 If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then Exit;
 R := T^.Records[CurRecIdx];
 If R = Nil Then Exit;

 GetMem(Op, SizeOf(TUndoOp));
 FillChar(Op^, SizeOf(TUndoOp), 0);
 Op^.Kind   := UND_DELREC;
 Op^.TblIdx := CurTblIdx;
 Op^.RecIdx := CurRecIdx;
 Op^.RecBak := R^;
 UndoPush(Op);

 FreeMem(R, SizeOf(TRecordData));
 For I := CurRecIdx To T^.RecCount - 1 Do T^.Records[I] := T^.Records[I + 1];
 T^.Records[T^.RecCount] := Nil;
 Dec(T^.RecCount);
 If CurRecIdx > T^.RecCount Then CurRecIdx := T^.RecCount;
 If CurRecIdx < 1 Then CurRecIdx := 1;
 T^.Dirty := True; DB.Dirty := True;
 NeedGridRedraw := True; NeedStatRedraw := True;
End;

Procedure ActionNewRec;
Var T: PTable;
Begin
 T := CurTable;
 If T = Nil Then Exit;
 If EditMode Then CommitEdit;
 CurRecIdx := T^.RecCount + 1;
 ActionInsRec;
 CurFldIdx := 1;
 NeedGridRedraw := True;
End;

Procedure DoUndo;
Var Op: PUndoOp; T: PTable; I: Integer; R: PRecord; Rebak: PUndoOp;
Begin
 If UndoTop = 0 Then Exit;
 If EditMode Then CancelEdit;
 Op := UndoStack[UndoTop];
 UndoStack[UndoTop] := Nil;
 Dec(UndoTop);
 If Op = Nil Then Exit;
 If (Op^.TblIdx < 1) Or (Op^.TblIdx > DB.TblCount) Then Begin
  FreeMem(Op, SizeOf(TUndoOp)); Exit;
 End;
 T := DB.Tables[Op^.TblIdx];
 If T = Nil Then Begin FreeMem(Op, SizeOf(TUndoOp)); Exit; End;
 CurTblIdx := Op^.TblIdx;
 Case Op^.Kind Of
  UND_EDIT:
   Begin
    If (Op^.RecIdx >= 1) And (Op^.RecIdx <= T^.RecCount) Then Begin
     T^.Records[Op^.RecIdx]^.Values[Op^.FldIdx] := Op^.OldVal;
     CurRecIdx := Op^.RecIdx; CurFldIdx := Op^.FldIdx;
    End;
   End;
  UND_INSREC:
   Begin
    If (Op^.RecIdx >= 1) And (Op^.RecIdx <= T^.RecCount) Then Begin
     R := T^.Records[Op^.RecIdx];
     If R <> Nil Then Begin
      Op^.RecBak := R^;
      FreeMem(R, SizeOf(TRecordData));
     End;
     For I := Op^.RecIdx To T^.RecCount - 1 Do
      T^.Records[I] := T^.Records[I + 1];
     T^.Records[T^.RecCount] := Nil;
     Dec(T^.RecCount);
     CurRecIdx := Op^.RecIdx;
     If CurRecIdx > T^.RecCount Then CurRecIdx := T^.RecCount;
     If CurRecIdx < 1 Then CurRecIdx := 1;
    End;
   End;
  UND_DELREC:
   Begin
    If T^.RecCount < MAX_RECORDS Then Begin
     GetMem(R, SizeOf(TRecordData));
     R^ := Op^.RecBak;
     For I := T^.RecCount Downto Op^.RecIdx Do
      T^.Records[I + 1] := T^.Records[I];
     T^.Records[Op^.RecIdx] := R;
     Inc(T^.RecCount);
     CurRecIdx := Op^.RecIdx;
    End;
   End;
 End;
 { Push to redo stack }
 GetMem(Rebak, SizeOf(TUndoOp));
 Rebak^ := Op^;
 FreeMem(Op, SizeOf(TUndoOp));
 If RedoTop < UNDO_STACK Then Begin
  Inc(RedoTop); RedoStack[RedoTop] := Rebak;
 End
 Else FreeMem(Rebak, SizeOf(TUndoOp));
 T^.Dirty := True; DB.Dirty := True;
 NeedGridRedraw := True; NeedStatRedraw := True;
End;

Procedure DoRedo;
Var Op: PUndoOp; T: PTable; I: Integer; R: PRecord; Pushb: PUndoOp;
Begin
 If RedoTop = 0 Then Exit;
 If EditMode Then CancelEdit;
 Op := RedoStack[RedoTop];
 RedoStack[RedoTop] := Nil;
 Dec(RedoTop);
 If Op = Nil Then Exit;
 If (Op^.TblIdx < 1) Or (Op^.TblIdx > DB.TblCount) Then Begin
  FreeMem(Op, SizeOf(TUndoOp)); Exit;
 End;
 T := DB.Tables[Op^.TblIdx];
 If T = Nil Then Begin FreeMem(Op, SizeOf(TUndoOp)); Exit; End;
 CurTblIdx := Op^.TblIdx;
 Case Op^.Kind Of
  UND_EDIT:
   Begin
    If (Op^.RecIdx >= 1) And (Op^.RecIdx <= T^.RecCount) Then Begin
     T^.Records[Op^.RecIdx]^.Values[Op^.FldIdx] := Op^.NewVal;
     CurRecIdx := Op^.RecIdx; CurFldIdx := Op^.FldIdx;
    End;
   End;
  UND_INSREC:
   Begin
    If T^.RecCount < MAX_RECORDS Then Begin
     GetMem(R, SizeOf(TRecordData));
     R^ := Op^.RecBak;
     For I := T^.RecCount Downto Op^.RecIdx Do
      T^.Records[I + 1] := T^.Records[I];
     T^.Records[Op^.RecIdx] := R;
     Inc(T^.RecCount);
     CurRecIdx := Op^.RecIdx;
    End;
   End;
  UND_DELREC:
   Begin
    If (Op^.RecIdx >= 1) And (Op^.RecIdx <= T^.RecCount) Then Begin
     R := T^.Records[Op^.RecIdx];
     If R <> Nil Then FreeMem(R, SizeOf(TRecordData));
     For I := Op^.RecIdx To T^.RecCount - 1 Do
      T^.Records[I] := T^.Records[I + 1];
     T^.Records[T^.RecCount] := Nil;
     Dec(T^.RecCount);
     If CurRecIdx > T^.RecCount Then CurRecIdx := T^.RecCount;
     If CurRecIdx < 1 Then CurRecIdx := 1;
    End;
   End;
 End;
 { Re-push to undo stack }
 GetMem(Pushb, SizeOf(TUndoOp));
 Pushb^ := Op^;
 FreeMem(Op, SizeOf(TUndoOp));
 If UndoTop < UNDO_STACK Then Begin
  Inc(UndoTop); UndoStack[UndoTop] := Pushb;
 End
 Else FreeMem(Pushb, SizeOf(TUndoOp));
 T^.Dirty := True; DB.Dirty := True;
 NeedGridRedraw := True; NeedStatRedraw := True;
End;

Procedure DoAction(A: Integer); Forward;

Procedure ActionNewTable;
Var T: PTable; F: PField; N: Integer;
Begin
 If DB.TblCount >= MAX_TABLES Then Begin
  MessageBox('Erreur', 'Nombre maximal de tables atteint.');
  Exit;
 End;
 GetMem(T, SizeOf(TTable));
 FillChar(T^, SizeOf(TTable), 0);
 N := DB.TblCount + 1;
 { OS/2 : nom libre (Table3 pouvait deja exister apres une suppression) }
 While FindTableByName('Table' + IntToStr(N)) <> 0 Do Inc(N);
 T^.Name        := 'Table' + IntToStr(N);
 T^.Description := '';
 T^.FldCount    := 1;
 F := @T^.Fields[1];
 FillChar(F^, SizeOf(TField), 0);
 F^.Name       := 'ID';
 F^.FType      := FT_AUTONUM;
 F^.Size       := 4;
 F^.PrimaryKey := True;
 F^.Required   := True;
 F^.Indexed    := 2;
 F^.AllowNull  := False;
 T^.NextAutoNum := 1;
 T^.RecCount   := 0;
 T^.Dirty      := True;
 Inc(DB.TblCount);
 DB.Tables[DB.TblCount] := T;
 DB.Dirty := True;
 CurTblIdx := DB.TblCount;
 CurObjType := OBJ_TABLE;
 CurView := VIEW_DESIGN;
 DesignSelRow := 1; DesignSelCol := 2; DesignTopRow := 0;
 DesignFocus := 0; DesignPropSel := 1; DesignTypeDrop := False;
 NeedFullRedraw := True;
End;

{ OS/2 : suppression de l'objet choisi (table, requete, formulaire ou
  etat ; l'original ne savait supprimer qu'une table), apres confirmation }
Procedure ActionDeleteObj;
Var I, N: Integer; Nm: String;
Begin
 If CurView <> VIEW_NAV Then Begin
  MessageBox('Supprimer', 'Choisissez l''objet dans la fen'#136'tre Base de donn'#130'es (F11).');
  Exit;
 End;
 Case CurObjType Of
  OBJ_TABLE : N := DB.TblCount;
  OBJ_QUERY : N := DB.QryCount;
  OBJ_FORM  : N := DB.FrmCount;
  OBJ_REPORT: N := DB.RptCount;
  Else N := 0;
 End;
 If (NavSelObj < 1) Or (NavSelObj > N) Then Exit;
 Case CurObjType Of
  OBJ_TABLE : Nm := 'la table ' + DB.Tables[NavSelObj]^.Name;
  OBJ_QUERY : Nm := 'la requ'#136'te ' + DB.Queries[NavSelObj]^.Name;
  OBJ_FORM  : Nm := 'le formulaire ' + DB.Forms[NavSelObj]^.Name;
  OBJ_REPORT: Nm := 'l'''#130'tat ' + DB.Reports[NavSelObj]^.Name;
 End;
 If PmBox('Supprimer', 'Supprimer ' + Nm + ' ?', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
 Case CurObjType Of
  OBJ_TABLE : RemoveTable(NavSelObj);
  OBJ_QUERY : Begin
   FreeMem(DB.Queries[NavSelObj], SizeOf(TQuery));
   For I := NavSelObj To DB.QryCount - 1 Do DB.Queries[I] := DB.Queries[I + 1];
   DB.Queries[DB.QryCount] := Nil; Dec(DB.QryCount);
  End;
  OBJ_FORM  : Begin
   FreeMem(DB.Forms[NavSelObj], SizeOf(TForm));
   For I := NavSelObj To DB.FrmCount - 1 Do DB.Forms[I] := DB.Forms[I + 1];
   DB.Forms[DB.FrmCount] := Nil; Dec(DB.FrmCount);
  End;
  OBJ_REPORT: Begin
   FreeMem(DB.Reports[NavSelObj], SizeOf(TReport));
   For I := NavSelObj To DB.RptCount - 1 Do DB.Reports[I] := DB.Reports[I + 1];
   DB.Reports[DB.RptCount] := Nil; Dec(DB.RptCount);
  End;
 End;
 If NavSelObj > N - 1 Then NavSelObj := N - 1;
 If NavSelObj < 1 Then NavSelObj := 1;
 DB.Dirty := True;
 StatusMsg := 'Objet supprim'#130;
 NeedFullRedraw := True;
End;

{ OS/2 : renommer l'objet choisi (nouveau choix du menu Edition) }
Procedure ActionRenameObj;
Var N: Integer; Nm: String;
Begin
 If CurView <> VIEW_NAV Then Begin
  MessageBox('Renommer', 'Choisissez l''objet dans la fen'#136'tre Base de donn'#130'es (F11).');
  Exit;
 End;
 Case CurObjType Of
  OBJ_TABLE : N := DB.TblCount;
  OBJ_QUERY : N := DB.QryCount;
  OBJ_FORM  : N := DB.FrmCount;
  OBJ_REPORT: N := DB.RptCount;
  Else N := 0;
 End;
 If (NavSelObj < 1) Or (NavSelObj > N) Then Exit;
 Case CurObjType Of
  OBJ_TABLE : Nm := DB.Tables[NavSelObj]^.Name;
  OBJ_QUERY : Nm := DB.Queries[NavSelObj]^.Name;
  OBJ_FORM  : Nm := DB.Forms[NavSelObj]^.Name;
  OBJ_REPORT: Nm := DB.Reports[NavSelObj]^.Name;
 End;
 If Not PmInput('Renommer l''objet', 'Nouveau nom :', Nm, 32) Then Exit;
 Nm := TrimStr(Nm);
 If Nm = '' Then Exit;
 If Length(Nm) > 32 Then Nm := Copy(Nm, 1, 32);
 If CurObjType = OBJ_TABLE Then Begin
  For N := 1 To Length(Nm) Do If Nm[N] = ' ' Then Nm[N] := '_';
  N := FindTableByName(Nm);
  If (N > 0) And (N <> NavSelObj) Then Begin
   MessageBox('Renommer', 'Une table porte d'#130'j'#133' ce nom.'); Exit;
  End;
 End;
 Case CurObjType Of
  OBJ_TABLE : DB.Tables[NavSelObj]^.Name := Nm;
  OBJ_QUERY : DB.Queries[NavSelObj]^.Name := Nm;
  OBJ_FORM  : DB.Forms[NavSelObj]^.Name := Nm;
  OBJ_REPORT: DB.Reports[NavSelObj]^.Name := Nm;
 End;
 DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure ActionStub(Const N: String);
Begin
 MessageBox('Information', N + ' : sera implemente dans une phase ulterieure.');
End;

Procedure ActionNewQuery;
Var Q: PQuery; N: Integer;
Begin
 If DB.QryCount >= MAX_QUERIES Then Begin
  MessageBox('Erreur', 'Nombre maximum de requ'#136'tes atteint.');
  Exit;
 End;
 New(Q);
 FillChar(Q^, SizeOf(TQuery), 0);
 N := DB.QryCount + 1;
 Q^.Name := 'Requete' + IntToStr(N);
 Q^.SQL  := 'SELECT * FROM ';
 Q^.SQL2 := '';
 Inc(DB.QryCount);
 DB.Queries[DB.QryCount] := Q;
 CurQryIdx := DB.QryCount;
 QSqlBuf := Q^.SQL;
 QCaret  := Length(QSqlBuf);
 QFocus  := 0;
 QResColCount := 0; QResRowCount := 0;
 QStatusMsg := ''; QStatusErr := False;
 QDirty := False;
 DB.Dirty := True;
 CurObjType := OBJ_QUERY;
 CurView := VIEW_QUERY;
 NeedFullRedraw := True;
End;

Procedure ActionRunQuery;
Var Q: PQuery;
Begin
 If CurView <> VIEW_QUERY Then Begin
  Q := CurQuery;
  If Q = Nil Then Begin
   ActionNewQuery;
   Exit;
  End;
  QSqlBuf := Q^.SQL + Q^.SQL2;
  QCaret  := Length(QSqlBuf);
  CurView := VIEW_QUERY;
 End;
 ExecSql(QSqlBuf);
 QFocus := 1;
 QResSelRow := 1; QResScroll := 0;
 NeedFullRedraw := True;
End;

Procedure SaveQuerySql;
Var Q: PQuery; L: Integer;
Begin
 Q := CurQuery; If Q = Nil Then Exit;
 L := Length(QSqlBuf);
 If L <= 250 Then Begin Q^.SQL := QSqlBuf; Q^.SQL2 := ''; End
 Else Begin Q^.SQL := Copy(QSqlBuf, 1, 250); Q^.SQL2 := Copy(QSqlBuf, 251, 250); End;
 QDirty := False; DB.Dirty := True;
End;

Procedure QEditInsertChar(C: Char);
Begin
 If Length(QSqlBuf) >= 250 Then Exit;
 If QCaret > Length(QSqlBuf) Then QCaret := Length(QSqlBuf);
 QSqlBuf := Copy(QSqlBuf, 1, QCaret) + C + Copy(QSqlBuf, QCaret + 1, 250);
 Inc(QCaret);
 QDirty := True;
 NeedFullRedraw := True;
End;

Procedure QEditBackspace;
Begin
 If QCaret <= 0 Then Exit;
 QSqlBuf := Copy(QSqlBuf, 1, QCaret - 1) + Copy(QSqlBuf, QCaret + 1, 250);
 Dec(QCaret);
 QDirty := True;
 NeedFullRedraw := True;
End;

Procedure QEditDelete;
Begin
 If QCaret >= Length(QSqlBuf) Then Exit;
 QSqlBuf := Copy(QSqlBuf, 1, QCaret) + Copy(QSqlBuf, QCaret + 2, 250);
 QDirty := True;
 NeedFullRedraw := True;
End;

Function QCaretAt(MX, MY, PX1, PY1, PX2: Integer): Integer;
Var I, CurX, CurY, MaxC, Best: Integer; Ch: Char;
Begin
 MaxC := (PX2 - PX1) Div 8;
 CurX := PX1; CurY := PY1;
 Best := Length(QSqlBuf);
 For I := 1 To Length(QSqlBuf) Do Begin
  Ch := QSqlBuf[I];
  If (Ch = #10) And (I > 1) And (QSqlBuf[I - 1] = #13) Then Continue;
  If (Ch <> #10) And (Ch <> #13) And ((CurX - PX1) Div 8 >= MaxC) Then Begin
   CurX := PX1; CurY := CurY + 12;
  End;
  If (MY >= CurY) And (MY < CurY + 12) Then Begin
   If (Ch = #13) Or (Ch = #10) Or (MX < CurX + 4) Then Begin QCaretAt := I - 1; Exit; End;
  End
  Else If MY < CurY Then Begin QCaretAt := I - 1; Exit; End;
  If (Ch = #10) Or (Ch = #13) Then Begin CurX := PX1; CurY := CurY + 12; Continue; End;
  CurX := CurX + 8;
 End;
 QCaretAt := Best;
End;

Procedure HandleQueryClick;
Var EditY1, EditY2, ResY1, ResY2, X1, X2, ApproxIdx, ColW, Cx, I: Integer;
Begin
 X1 := 4; X2 := SCREEN_W - 4;
 EditY1 := ToolY2 + 1 + 32;
 EditY2 := QSplitY - 2;
 ResY1  := QSplitY + 18;
 ResY2  := SCREEN_H - STAT_H - 18;
 If InRect(Mouse.X, Mouse.Y, X1, EditY1, X2, EditY2) Then Begin
  QFocus := 0;
  { OS/2 : position exacte du curseur (ligne et colonne, comme le dessin
    de l'editeur ; l'original ne tenait compte que de la colonne) }
  QCaret := QCaretAt(Mouse.X, Mouse.Y, X1 + 4, EditY1 + 4, X2 - 4);
  NeedFullRedraw := True;
  Exit;
 End;
 If InRect(Mouse.X, Mouse.Y, X1, ResY1, X2, ResY2) Then Begin
  QFocus := 1;
  If QResRowCount > 0 Then Begin
   I := QResScroll + 1 + (Mouse.Y - (ResY1 + 3 + GRID_HDR_H)) Div ROW_H;
   If I >= 1 Then Begin
    If I > QResRowCount Then I := QResRowCount;
    QResSelRow := I;
   End;
   Cx := X1 + 4;
   For I := QResColScroll + 1 To QResColCount Do Begin
    ColW := QResColW[I];
    If (Mouse.X >= Cx) And (Mouse.X < Cx + ColW) Then Begin
     QResSelCol := I; Break;
    End;
    Cx := Cx + ColW;
   End;
  End;
  NeedFullRedraw := True;
 End;
End;

Procedure ActionNewForm;
Var Frm: PForm; N, SrcTbl: Integer;
Begin
 If DB.TblCount < 1 Then Begin
  MessageBox('Erreur', 'Aucune table : cr'#130'ez d''abord une table.'); Exit;
 End;
 If DB.FrmCount >= MAX_FORMS Then Begin
  MessageBox('Erreur', 'Nombre maximum de formulaires atteint.'); Exit;
 End;
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) Then SrcTbl := CurTblIdx
 Else If (CurObjType = OBJ_TABLE) And (NavSelObj >= 1) And (NavSelObj <= DB.TblCount) Then SrcTbl := NavSelObj
 Else SrcTbl := 1;
 GetMem(Frm, SizeOf(TForm));
 FillChar(Frm^, SizeOf(TForm), 0);
 N := DB.FrmCount + 1;
 Frm^.Name      := 'Formulaire' + IntToStr(N);
 Frm^.SrcTable  := SrcTbl;
 Frm^.CtrlCount := 0;
 Inc(DB.FrmCount);
 DB.Forms[DB.FrmCount] := Frm;
 CurFrmIdx := DB.FrmCount;
 CurTblIdx := SrcTbl;
 CurFldIdx := 1;
 CurRecIdx := 1;
 If DB.Tables[SrcTbl]^.RecCount < 1 Then CurRecIdx := 0;
 FormScroll := 1;
 CurObjType := OBJ_FORM;
 CurView := VIEW_FORM;
 DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure HandleFormClick;
Var T: PTable; F: PField; I, Y, BX1, BY1, BX2, BY2: Integer;
    EX1, EY1, EX2, EY2: Integer;
    Cur, V: String;
Begin
 If (CurFrmIdx < 1) Or (CurFrmIdx > DB.FrmCount) Then Exit;
 FormBindTable;
 If (CurTblIdx < 1) Or (CurTblIdx > DB.TblCount) Then Exit;
 T := DB.Tables[CurTblIdx];
 FormComputeLayout(T);
 { Boutons }
 For I := 1 To 6 Do Begin
  FormGetNavBtnRect(I, BX1, BY1, BX2, BY2);
  If InRect(Mouse.X, Mouse.Y, BX1, BY1, BX2, BY2) Then Begin
   If EditMode Then CommitEdit;
   Case I Of
    1: ActionFirstRec;
    2: ActionPrevRec;
    3: ActionNextRec;
    4: ActionLastRec;
    5: ActionNewRec;
    6: ActionDelRec;
   End;
   NeedFullRedraw := True;
   Exit;
  End;
 End;
 { Champs }
 If T^.FldCount < 1 Then Exit;
 For I := FormScroll To FormScroll + FormVisFlds - 1 Do Begin
  If I > T^.FldCount Then Break;
  Y := FormFieldRowY(I);
  F := @T^.Fields[I];
  If F^.FType = FT_BOOL Then Begin
   EX1 := FormEditX - 2;
   EY1 := Y + (FormFldH - 12) Div 2 - 2;
   EX2 := FormEditX + 13;
   EY2 := Y + (FormFldH - 12) Div 2 + 13;
   If InRect(Mouse.X, Mouse.Y, EX1, EY1, EX2, EY2) Then Begin
    If EditMode Then CommitEdit;
    CurFldIdx := I;
    If (CurRecIdx >= 1) And (CurRecIdx <= T^.RecCount) Then Begin
     Cur := T^.Records[CurRecIdx]^.Values[I];
     If (Cur = 'T') Or (Cur = '1') Or (Cur = 'Oui') Or (Cur = 'Yes') Or (Cur = 'True') Then V := 'F'
     Else V := 'T';
     T^.Records[CurRecIdx]^.Values[I] := V;
     T^.Dirty := True; DB.Dirty := True;
    End;
    NeedFullRedraw := True;
    Exit;
   End;
  End
  Else Begin
   EX1 := FormEditX;
   EY1 := Y + 2;
   EX2 := FormEditX2;
   EY2 := Y + FormFldH - 4;
   If InRect(Mouse.X, Mouse.Y, EX1, EY1, EX2, EY2) Then Begin
    If EditMode Then CommitEdit;
    CurFldIdx := I;
    If (CurRecIdx >= 1) And (CurRecIdx <= T^.RecCount) And
       (F^.FType <> FT_AUTONUM) Then BeginEdit;
    NeedFullRedraw := True;
    Exit;
   End;
  End;
 End;
 { Clic ailleurs : sortir d'edit }
 If EditMode Then Begin
  CommitEdit; NeedFullRedraw := True;
 End;
End;

Procedure ActionNewReport;
Var Rpt: PReport; N, SrcTbl: Integer;
Begin
 If DB.TblCount < 1 Then Begin
  MessageBox('Erreur', 'Aucune table : cr'#130'ez d''abord une table.'); Exit;
 End;
 If DB.RptCount >= MAX_REPORTS Then Begin
  MessageBox('Erreur', 'Nombre maximum d''etats atteint.'); Exit;
 End;
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) Then SrcTbl := CurTblIdx
 Else If (CurObjType = OBJ_TABLE) And (NavSelObj >= 1) And (NavSelObj <= DB.TblCount) Then SrcTbl := NavSelObj
 Else SrcTbl := 1;
 GetMem(Rpt, SizeOf(TReport));
 FillChar(Rpt^, SizeOf(TReport), 0);
 N := DB.RptCount + 1;
 Rpt^.Name     := 'Etat' + IntToStr(N);
 Rpt^.SrcTable := SrcTbl;
 Inc(DB.RptCount);
 DB.Reports[DB.RptCount] := Rpt;
 CurRptIdx := DB.RptCount;
 CurTblIdx := SrcTbl;
 RptPage   := 1;
 CurObjType := OBJ_REPORT;
 CurView := VIEW_REPORT;
 DB.Dirty := True;
 NeedFullRedraw := True;
End;

Procedure ActionRptPrev;
Begin
 If RptPage > 1 Then Begin Dec(RptPage); NeedFullRedraw := True; End;
End;

Procedure ActionRptNext;
Begin
 If RptPage < RptPageCount Then Begin Inc(RptPage); NeedFullRedraw := True; End;
End;

Procedure ActionRptFirst;
Begin
 If RptPage <> 1 Then Begin RptPage := 1; NeedFullRedraw := True; End;
End;

Procedure ActionRptLast;
Begin
 If RptPage <> RptPageCount Then Begin RptPage := RptPageCount; NeedFullRedraw := True; End;
End;

Procedure HandleReportClick;
Var I, BX1, BY1, BX2, BY2: Integer;
Begin
 For I := 1 To 4 Do Begin
  RptGetBtnRect(I, BX1, BY1, BX2, BY2);
  If InRect(Mouse.X, Mouse.Y, BX1, BY1, BX2, BY2) Then Begin
   Case I Of
    1: ActionRptFirst;
    2: ActionRptPrev;
    3: ActionRptNext;
    4: ActionRptLast;
   End;
   Exit;
  End;
 End;
End;

{ ====================================================================== }
{                       ACTIONS - RELATIONS                              }
{ ====================================================================== }

Procedure ActionRelEdit;
Begin
 If DB.TblCount < 1 Then Begin
  MessageBox('Relations', 'Aucune table : cr'#130'ez d''abord une table.');
  Exit;
 End;
 RelSelIdx  := 0;
 RelDragTbl := 0;
 If Not RelLayoutDone Then RelInitLayout;
 CurView := VIEW_RELATIONS;
 NeedFullRedraw := True;
End;

Procedure ActionRelReorganize;
Begin
 RelLayoutDone := False;
 RelInitLayout;
 NeedFullRedraw := True;
End;

Procedure RelCycleField(Var FieldVal: Integer; LimitMax: Integer; Delta: Integer);
Begin
 If LimitMax < 1 Then Begin FieldVal := 0; Exit; End;
 FieldVal := FieldVal + Delta;
 If FieldVal < 1 Then FieldVal := LimitMax;
 If FieldVal > LimitMax Then FieldVal := 1;
End;

Procedure DrawAddRelDlg(T1, F1, T2, F2, Foc: Integer;
                        Enf, Cu, Cd: Boolean;
                        X1, Y1, X2, Y2: Integer);
Var Lx, Vx, Vx2, Y, RowH: Integer; S: String;
Begin
 DlgFrame(X1, Y1, X2, Y2, 'Ajouter une relation');
 HideMouse;
 Lx := X1 + 14;
 Vx := X1 + 110;
 Vx2 := X2 - 14;
 RowH := 22;
 Y := Y1 + 28;

 DlgLabel(Lx, Y + 4, 'Table 1 :');
 If (T1 >= 1) And (T1 <= DB.TblCount) And (DB.Tables[T1] <> Nil)
  Then S := DB.Tables[T1]^.Name Else S := '(aucune)';
 DlgEdit(Vx, Y, Vx2, Y + 15, S, Foc = 0, 0);
 Inc(Y, RowH);

 DlgLabel(Lx, Y + 4, 'Champ 1 :');
 If (T1 >= 1) And (T1 <= DB.TblCount) And (DB.Tables[T1] <> Nil) And
    (F1 >= 1) And (F1 <= DB.Tables[T1]^.FldCount)
  Then S := DB.Tables[T1]^.Fields[F1].Name Else S := '(aucun)';
 DlgEdit(Vx, Y, Vx2, Y + 15, S, Foc = 1, 0);
 Inc(Y, RowH);

 DlgLabel(Lx, Y + 4, 'Table 2 :');
 If (T2 >= 1) And (T2 <= DB.TblCount) And (DB.Tables[T2] <> Nil)
  Then S := DB.Tables[T2]^.Name Else S := '(aucune)';
 DlgEdit(Vx, Y, Vx2, Y + 15, S, Foc = 2, 0);
 Inc(Y, RowH);

 DlgLabel(Lx, Y + 4, 'Champ 2 :');
 If (T2 >= 1) And (T2 <= DB.TblCount) And (DB.Tables[T2] <> Nil) And
    (F2 >= 1) And (F2 <= DB.Tables[T2]^.FldCount)
  Then S := DB.Tables[T2]^.Fields[F2].Name Else S := '(aucun)';
 DlgEdit(Vx, Y, Vx2, Y + 15, S, Foc = 3, 0);
 Inc(Y, RowH + 4);

 DlgCheck(Lx, Y,      'Appliquer l''int'#130'grit'#130' r'#130'f'#130'rentielle', Enf);
 If Foc = 4 Then Begin SetColor(CLR_BLACK); Rectangle(Lx-2, Y-2, Lx+260, Y+12); End;
 Inc(Y, 16);
 DlgCheck(Lx, Y,      'Mettre '#133' jour en cascade les enregistrements', Cu);
 If Foc = 5 Then Begin SetColor(CLR_BLACK); Rectangle(Lx-2, Y-2, Lx+260, Y+12); End;
 Inc(Y, 16);
 DlgCheck(Lx, Y,      'Effacer en cascade les enregistrements', Cd);
 If Foc = 6 Then Begin SetColor(CLR_BLACK); Rectangle(Lx-2, Y-2, Lx+260, Y+12); End;

 { Boutons }
 DlgBtn(X2 - 170, Y2 - 28, X2 - 100, Y2 - 8, 'OK',     False, Foc = 7);
 DlgBtn(X2 -  90, Y2 - 28, X2 -  20, Y2 - 8, 'Annuler', False, Foc = 8);

 SetColor(CLR_DGRAY);
 OutTextXY(X1 + 14, Y2 - 22, 'Tab, fl'#138'ches, Espace');
 ShowMouse;
End;

Procedure ActionNewRelation;
Var X1, Y1, X2, Y2: Integer;
    T1, F1, T2, F2, Foc, I, RealMax: Integer;
    Enf, Cu, Cd, Done, Confirm: Boolean;
    K, K2: Char;
    R: PRelation;
Begin
 If DB.TblCount < 2 Then Begin
  MessageBox('Relations',
             'Au moins deux tables sont requises pour cr'#130'er une relation.');
  Exit;
 End;
 If DB.RelCount >= MAX_RELATIONS Then Begin
  MessageBox('Relations', 'Nombre maximum de relations atteint.');
  Exit;
 End;
 X1 := 100; Y1 := 100; X2 := 540; Y2 := 340;
 T1 := 1; T2 := 2; F1 := 1; F2 := 1;
 If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) Then T1 := CurTblIdx;
 If T2 = T1 Then T2 := T1 + 1;
 If T2 > DB.TblCount Then T2 := 1;
 Foc := 0;
 Enf := True; Cu := False; Cd := False; Confirm := False;
 Done := False;
 CatEnter;
 DrawAddRelDlg(T1, F1, T2, F2, Foc, Enf, Cu, Cd, X1, Y1, X2, Y2);
 Repeat
  UpdateMouse;
  If KeyPressed Then Begin
   K := ReadKey; K2 := #0;
   If K = #0 Then K2 := ReadKey;
   If K = #27 Then Begin Done := True; Confirm := False; End
   Else If K = #13 Then Begin
    If Foc = 8 Then Begin Done := True; Confirm := False; End
    Else Begin Done := True; Confirm := True; End;
   End
   Else If K = #9 Then Foc := (Foc + 1) Mod 9
   Else If K = ' ' Then Begin
    Case Foc Of
     4: Enf := Not Enf;
     5: Cu  := Not Cu;
     6: Cd  := Not Cd;
     7: Begin Done := True; Confirm := True; End;
     8: Begin Done := True; Confirm := False; End;
    End;
   End
   Else If K = #0 Then Begin
    Case K2 Of
     #15 : Begin { Shift+Tab }
            If Foc = 0 Then Foc := 8 Else Dec(Foc);
           End;
     #75 : Begin { Left }
            Case Foc Of
             0: Begin RelCycleField(T1, DB.TblCount, -1);
                      If T1 = T2 Then RelCycleField(T1, DB.TblCount, -1);
                      F1 := 1; End;
             1: If (T1 >= 1) And (T1 <= DB.TblCount) Then
                 RelCycleField(F1, DB.Tables[T1]^.FldCount, -1);
             2: Begin RelCycleField(T2, DB.TblCount, -1);
                      If T2 = T1 Then RelCycleField(T2, DB.TblCount, -1);
                      F2 := 1; End;
             3: If (T2 >= 1) And (T2 <= DB.TblCount) Then
                 RelCycleField(F2, DB.Tables[T2]^.FldCount, -1);
            End;
           End;
     #77 : Begin { Right }
            Case Foc Of
             0: Begin RelCycleField(T1, DB.TblCount, 1);
                      If T1 = T2 Then RelCycleField(T1, DB.TblCount, 1);
                      F1 := 1; End;
             1: If (T1 >= 1) And (T1 <= DB.TblCount) Then
                 RelCycleField(F1, DB.Tables[T1]^.FldCount, 1);
             2: Begin RelCycleField(T2, DB.TblCount, 1);
                      If T2 = T1 Then RelCycleField(T2, DB.TblCount, 1);
                      F2 := 1; End;
             3: If (T2 >= 1) And (T2 <= DB.TblCount) Then
                 RelCycleField(F2, DB.Tables[T2]^.FldCount, 1);
            End;
           End;
     #72 : If Foc > 0 Then Dec(Foc);   { Up }
     #80 : If Foc < 8 Then Inc(Foc);   { Down }
    End;
   End;
   DrawAddRelDlg(T1, F1, T2, F2, Foc, Enf, Cu, Cd, X1, Y1, X2, Y2);
  End;
  If LeftPressed Then Begin
   If InRect(Mouse.X, Mouse.Y, X2 - 170, Y2 - 28, X2 - 100, Y2 - 8) Then Begin
    Done := True; Confirm := True;
   End Else If InRect(Mouse.X, Mouse.Y, X2 - 90, Y2 - 28, X2 - 20, Y2 - 8) Then Begin
    Done := True; Confirm := False;
   End;
  End;
 Until Done;
 CatLeave;
 NeedFullRedraw := True;
 If Not Confirm Then Exit;
 If (T1 < 1) Or (T1 > DB.TblCount) Or (T2 < 1) Or (T2 > DB.TblCount) Or
    (T1 = T2) Then Begin
  MessageBox('Relations', 'Tables invalides.'); Exit;
 End;
 If (F1 < 1) Or (F1 > DB.Tables[T1]^.FldCount) Or
    (F2 < 1) Or (F2 > DB.Tables[T2]^.FldCount) Then Begin
  MessageBox('Relations', 'Champs invalides.'); Exit;
 End;
 { Doublon ? }
 For I := 1 To DB.RelCount Do
  If (DB.Relations[I] <> Nil) And
     (DB.Relations[I]^.TblFromIdx = T1) And
     (DB.Relations[I]^.FldFromIdx = F1) And
     (DB.Relations[I]^.TblToIdx   = T2) And
     (DB.Relations[I]^.FldToIdx   = F2) Then Begin
   MessageBox('Relations', 'Cette relation existe d'#130'j'#133'.'); Exit;
  End;
 GetMem(R, SizeOf(TRelation));
 FillChar(R^, SizeOf(TRelation), 0);
 RealMax := DB.RelCount + 1;
 R^.Name       := 'Rel' + IntToStr(RealMax);
 R^.TblFromIdx := T1;
 R^.FldFromIdx := F1;
 R^.TblToIdx   := T2;
 R^.FldToIdx   := F2;
 R^.Enforce    := Enf;
 R^.CascadeUpd := Cu;
 R^.CascadeDel := Cd;
 Inc(DB.RelCount);
 DB.Relations[DB.RelCount] := R;
 RelSelIdx := DB.RelCount;
 DB.Dirty  := True;
End;

Procedure ActionDelRelation;
Var I: Integer;
Begin
 If (RelSelIdx < 1) Or (RelSelIdx > DB.RelCount) Then Begin
  MessageBox('Relations', 'Aucune relation s'#130'lectionn'#130'e.'); Exit;
 End;
 If DB.Relations[RelSelIdx] <> Nil Then
  FreeMem(DB.Relations[RelSelIdx], SizeOf(TRelation));
 For I := RelSelIdx To DB.RelCount - 1 Do
  DB.Relations[I] := DB.Relations[I + 1];
 DB.Relations[DB.RelCount] := Nil;
 Dec(DB.RelCount);
 RelSelIdx := 0;
 DB.Dirty  := True;
 NeedFullRedraw := True;
End;

Procedure HandleRelationsClick;
Var I, BX1, BY1, BX2, BY2, Hit, Tbl: Integer;
Begin
 { Boutons en bas }
 For I := 1 To 4 Do Begin
  RelGetBtnRect(I, BX1, BY1, BX2, BY2);
  If InRect(Mouse.X, Mouse.Y, BX1, BY1, BX2, BY2) Then Begin
   Case I Of
    1: ActionNewRelation;
    2: ActionDelRelation;
    3: ActionRelReorganize;
    4: Begin CurView := VIEW_NAV; NeedFullRedraw := True; End;
   End;
   Exit;
  End;
 End;
 { Selection d'une relation ? }
 Hit := RelHitTest(Mouse.X, Mouse.Y);
 If Hit > 0 Then Begin
  RelSelIdx := Hit;
  NeedFullRedraw := True;
  Exit;
 End;
 { Drag table ? }
 Tbl := RelTableAt(Mouse.X, Mouse.Y);
 If Tbl > 0 Then Begin
  RelDragTbl := Tbl;
  RelDragDX  := Mouse.X - RelBoxX[Tbl];
  RelDragDY  := Mouse.Y - RelBoxY[Tbl];
  RelSelIdx  := 0;
  NeedFullRedraw := True;
 End Else Begin
  If RelSelIdx <> 0 Then Begin
   RelSelIdx := 0; NeedFullRedraw := True;
  End;
 End;
End;

Procedure HandleRelationsDrag;
Var NewX, NewY: Integer;
Begin
 If RelDragTbl = 0 Then Exit;
 If Not LeftDown Then Begin RelDragTbl := 0; Exit; End;
 NewX := Mouse.X - RelDragDX;
 NewY := Mouse.Y - RelDragDY;
 If NewX < 4 Then NewX := 4;
 If NewY < RelArea1 + 18 Then NewY := RelArea1 + 18;
 If NewX + RelBoxW[RelDragTbl] > SCREEN_W - 4 Then
  NewX := SCREEN_W - 4 - RelBoxW[RelDragTbl];
 If NewY + RelBoxH[RelDragTbl] > RelArea2 - 4 Then
  NewY := RelArea2 - 4 - RelBoxH[RelDragTbl];
 If (NewX <> RelBoxX[RelDragTbl]) Or (NewY <> RelBoxY[RelDragTbl]) Then Begin
  RelBoxX[RelDragTbl] := NewX;
  RelBoxY[RelDragTbl] := NewY;
  NeedFullRedraw := True;
 End;
End;

{ ====================================================================== }
{                       CSV                                              }
{ ====================================================================== }

Function CsvQuoteIfNeeded(Const S: String): String;
Var I: Integer; NeedQ: Boolean; R: String;
Begin
 NeedQ := False;
 For I := 1 To Length(S) Do
  If (S[I] = ',') Or (S[I] = '"') Or (S[I] = #10) Or (S[I] = #13) Then Begin
   NeedQ := True; Break;
  End;
 If Not NeedQ Then Begin CsvQuoteIfNeeded := S; Exit; End;
 R := '"';
 For I := 1 To Length(S) Do Begin
  If S[I] = '"' Then R := R + '""'
  Else R := R + S[I];
 End;
 R := R + '"';
 CsvQuoteIfNeeded := R;
End;

Function CsvParseLine(Const Line: String; Var Cells: Array Of String;
                      MaxCells: Integer): Integer;
Var I, N: Integer; Cur: String; InQ: Boolean; C: Char;
Begin
 N := 0; Cur := ''; InQ := False; I := 1;
 While I <= Length(Line) Do Begin
  C := Line[I];
  If InQ Then Begin
   If C = '"' Then Begin
    If (I < Length(Line)) And (Line[I + 1] = '"') Then Begin
     Cur := Cur + '"'; Inc(I, 2); Continue;
    End Else Begin
     InQ := False; Inc(I); Continue;
    End;
   End Else Begin
    Cur := Cur + C; Inc(I); Continue;
   End;
  End Else Begin
   If C = '"' Then Begin InQ := True; Inc(I); Continue; End;
   If C = ',' Then Begin
    If N < MaxCells Then Begin Cells[N] := Cur; Inc(N); End;
    Cur := ''; Inc(I); Continue;
   End;
   Cur := Cur + C; Inc(I);
  End;
 End;
 If N < MaxCells Then Begin Cells[N] := Cur; Inc(N); End;
 CsvParseLine := N;
End;

Procedure ActionImportCsv;
Var FName, Line: String;
    F: Text;
    Cells: Array[0..MAX_FIELDS - 1] Of String;
    NCells, I, TIdx, RIdx: Integer;
    T: PTable; S: String;
Begin
 FName := '';
 If Not ShowFileDialog('Importer CSV', FName, False, 'CSV') Then Exit;
 If DB.TblCount >= MAX_TABLES Then Begin
  MessageBox('Importer', 'Limite de tables atteinte.'); Exit;
 End;
 {$I-} Assign(F, FName); Reset(F); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Importer', 'Impossible d''ouvrir le fichier.'); Exit;
 End;
 { Entete }
 If Eof(F) Then Begin
  Close(F); MessageBox('Importer', 'Fichier vide.'); Exit;
 End;
 ReadLn(F, Line);
 NCells := CsvParseLine(Line, Cells, MAX_FIELDS);
 If NCells < 1 Then Begin
  Close(F); MessageBox('Importer', 'En-t'#136'te invalide.'); Exit;
 End;
 { Cree la table }
 S := 'CsvImport';
 For I := 1 To 99 Do Begin
  S := 'CsvImport' + IntToStr(I);
  TIdx := 0;
  For RIdx := 1 To DB.TblCount Do
   If (DB.Tables[RIdx] <> Nil) And (DB.Tables[RIdx]^.Name = S) Then Begin
    TIdx := 1; Break;
   End;
  If TIdx = 0 Then Break;
 End;
 TIdx := NewTable(S);
 If TIdx = 0 Then Begin
  Close(F); MessageBox('Importer', 'Echec de creation de la table.'); Exit;
 End;
 T := DB.Tables[TIdx];
 For I := 0 To NCells - 1 Do Begin
  S := Cells[I];
  If S = '' Then S := 'Col' + IntToStr(I + 1);
  If Length(S) > FLD_NAME_LEN Then S := Copy(S, 1, FLD_NAME_LEN);
  AddField(TIdx, S, FT_TEXT, VAL_LEN);
 End;
 { Donnees }
 While Not Eof(F) Do Begin
  ReadLn(F, Line);
  If Line = '' Then Continue;
  If T^.RecCount >= MAX_RECORDS Then Break;
  NCells := CsvParseLine(Line, Cells, MAX_FIELDS);
  RIdx := NewRecord(TIdx);
  If RIdx = 0 Then Break;
  For I := 0 To NCells - 1 Do Begin
   If I >= T^.FldCount Then Break;
   S := Cells[I];
   If Length(S) > VAL_LEN Then S := Copy(S, 1, VAL_LEN);
   T^.Records[RIdx]^.Values[I + 1] := S;
  End;
 End;
 Close(F);
 CurTblIdx := TIdx;
 CurRecIdx := 1;
 CurFldIdx := 1;
 DB.Dirty := True;
 StatusMsg := 'Import'#130' : ' + IntToStr(T^.RecCount) + ' enregistrement(s).';
 NeedFullRedraw := True;
End;

Procedure ActionExportCsv;
Var FName, S, Line: String;
    F: Text;
    T: PTable;
    I, J: Integer;
Begin
 T := CurTable;
 If T = Nil Then Begin
  MessageBox('Exporter', 'Aucune table active.'); Exit;
 End;
 FName := T^.Name + '.CSV';
 If Not ShowFileDialog('Exporter CSV', FName, True, 'CSV') Then Exit;
 {$I-} Assign(F, FName); Rewrite(F); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Exporter', 'Impossible de cr'#130'er le fichier.'); Exit;
 End;
 { Entete }
 Line := '';
 For I := 1 To T^.FldCount Do Begin
  If I > 1 Then Line := Line + ',';
  Line := Line + CsvQuoteIfNeeded(T^.Fields[I].Name);
 End;
 WriteLn(F, Line);
 { Donnees }
 For J := 1 To T^.RecCount Do
  If (T^.Records[J] <> Nil) And (Not T^.Records[J]^.Deleted) Then Begin
   Line := '';
   For I := 1 To T^.FldCount Do Begin
    If I > 1 Then Line := Line + ',';
    S := T^.Records[J]^.Values[I];
    Line := Line + CsvQuoteIfNeeded(S);
   End;
   WriteLn(F, Line);
  End;
 Close(F);
 StatusMsg := 'Export'#130' : ' + IntToStr(T^.RecCount) + ' enregistrement(s).';
 NeedStatRedraw := True;
End;

{ ====================================================================== }
{                       IMPRESSION (vers fichier texte)                  }
{ ====================================================================== }

Function PadRight(Const S: String; W: Integer): String;
Var R: String; I, L: Integer;
Begin
 R := S; L := Length(R);
 If L > W Then R := Copy(R, 1, W)
 Else For I := L + 1 To W Do R := R + ' ';
 PadRight := R;
End;

Function MakeBar(W: Integer): String;
Var I: Integer; R: String;
Begin
 R := ''; For I := 1 To W Do R := R + '-'; MakeBar := R;
End;

Procedure PrintTableTo(Var F: Text; T: PTable);
Var Cw: Array[1..MAX_FIELDS] Of Integer;
    I, J, L, Total: Integer; Line, S: String; R: PRecord;
Begin
 If T = Nil Then Exit;
 For I := 1 To T^.FldCount Do Begin
  Cw[I] := Length(T^.Fields[I].Name);
  If Cw[I] < 4 Then Cw[I] := 4;
  For J := 1 To T^.RecCount Do
   If T^.Records[J] <> Nil Then Begin
    L := Length(T^.Records[J]^.Values[I]);
    If L > Cw[I] Then Cw[I] := L;
   End;
  If Cw[I] > 20 Then Cw[I] := 20;
 End;
 Total := 0;
 For I := 1 To T^.FldCount Do Total := Total + Cw[I] + 1;
 WriteLn(F, 'Table : ', T^.Name);
 If T^.Description <> '' Then WriteLn(F, '        ', T^.Description);
 WriteLn(F);
 Line := '';
 For I := 1 To T^.FldCount Do Line := Line + PadRight(T^.Fields[I].Name, Cw[I]) + ' ';
 WriteLn(F, Line);
 WriteLn(F, MakeBar(Total));
 For J := 1 To T^.RecCount Do Begin
  R := T^.Records[J];
  If (R = Nil) Or R^.Deleted Then Continue;
  Line := '';
  For I := 1 To T^.FldCount Do Begin
   S := R^.Values[I];
   Line := Line + PadRight(S, Cw[I]) + ' ';
  End;
  WriteLn(F, Line);
 End;
 WriteLn(F, MakeBar(Total));
 WriteLn(F, IntToStr(T^.RecCount), ' enregistrement(s).');
End;

Procedure PrintQueryTo(Var F: Text);
Var Cw: Array[1..MAX_QRES_COLS] Of Integer;
    I, J, L, Total: Integer; Line: String;
Begin
 If QResColCount = 0 Then Begin
  WriteLn(F, '(Aucun r'#130'sultat de requ'#136'te.)'); Exit;
 End;
 For I := 1 To QResColCount Do Begin
  Cw[I] := Length(QResColName[I]);
  If Cw[I] < 4 Then Cw[I] := 4;
  For J := 1 To QResRowCount Do Begin
   L := Length(QResRows[J, I]);
   If L > Cw[I] Then Cw[I] := L;
  End;
  If Cw[I] > 20 Then Cw[I] := 20;
 End;
 Total := 0;
 For I := 1 To QResColCount Do Total := Total + Cw[I] + 1;
 WriteLn(F, 'R'#130'sultat de requ'#136'te');
 WriteLn(F);
 Line := '';
 For I := 1 To QResColCount Do Line := Line + PadRight(QResColName[I], Cw[I]) + ' ';
 WriteLn(F, Line);
 WriteLn(F, MakeBar(Total));
 For J := 1 To QResRowCount Do Begin
  Line := '';
  For I := 1 To QResColCount Do
   Line := Line + PadRight(QResRows[J, I], Cw[I]) + ' ';
  WriteLn(F, Line);
 End;
 WriteLn(F, MakeBar(Total));
 WriteLn(F, IntToStr(QResRowCount), ' ligne(s).');
End;

Procedure ActionPrint;
Var FName: String; F: Text; T: PTable; What: String;
Begin
 What := '';
 Case CurView Of
  VIEW_DSHEET, VIEW_DESIGN:
   If CurTblIdx > 0 Then Begin
    T := DB.Tables[CurTblIdx];
    If T <> Nil Then What := T^.Name;
   End;
  VIEW_QUERY:
   If QResColCount > 0 Then What := 'Requete';
  VIEW_REPORT:
   If CurRptIdx > 0 Then Begin
    If (CurTblIdx > 0) And (DB.Tables[CurTblIdx] <> Nil) Then
     What := DB.Tables[CurTblIdx]^.Name
    Else What := 'Etat';
   End;
 End;
 If What = '' Then Begin
  MessageBox('Imprimer', 'Aucune vue imprimable.'); Exit;
 End;
 FName := What + '.TXT';
 If Not ShowFileDialog('Imprimer vers fichier', FName, True, 'TXT,PRN') Then Exit;
 {$I-} Assign(F, FName); Rewrite(F); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Imprimer', 'Impossible de cr'#130'er : ' + FName); Exit;
 End;
 WriteLn(F, '================================================================');
 WriteLn(F, 'Office-0 Acc'+#138+'s  -  Base : ', DB.Name);
 WriteLn(F, '================================================================');
 WriteLn(F);
 Case CurView Of
  VIEW_DSHEET, VIEW_DESIGN, VIEW_REPORT:
   PrintTableTo(F, DB.Tables[CurTblIdx]);
  VIEW_QUERY:
   PrintQueryTo(F);
 End;
 WriteLn(F);
 WriteLn(F, '-- Fin --');
 Close(F);
 StatusMsg := 'Imprim'#130' vers ' + FName;
 NeedStatRedraw := True;
End;

{ ====================================================================== }
{                       NOUVELLE / OUVRIR / ENREGISTRER                  }
{ ====================================================================== }

Function ExtOf(Const F: String): String;
Var I: Integer; E: String;
Begin
 E := '';
 For I := Length(F) DownTo 1 Do Begin
  If F[I] = '.' Then Begin E := Copy(F, I + 1, Length(F) - I); Break; End;
  If (F[I] = '\') Or (F[I] = '/') Or (F[I] = ':') Then Break;
 End;
 ExtOf := UpperStr(E);
End;

Procedure ActionSaveDb; Forward;

{ OS/2 : question de PM ; Oui enregistre la base (l'original proposait
  seulement de perdre les changements) }
Function ConfirmDiscardChanges: Boolean;
Var R: LongInt;
Begin
 ConfirmDiscardChanges := True;
 If EditMode And ((CurView = VIEW_DSHEET) Or (CurView = VIEW_FORM)) Then CommitEdit;
 If (CurView = VIEW_QUERY) And QDirty Then SaveQuerySql;
 If Not DB.Dirty Then Exit;
 If TestMode Then Exit;
 R := PmBox('Acc'#138's', 'La base ' + DB.Name + ' a '#130't'#130' modifi'#130'e.' + #13 +
            'Enregistrer les modifications ?', MB_YESNOCANCEL Or MB_ICONQUESTION);
 If R = MBID_YES Then Begin
  ActionSaveDb;
  ConfirmDiscardChanges := Not DB.Dirty;
 End
 Else If R <> MBID_NO Then ConfirmDiscardChanges := False;
 NeedFullRedraw := True;
End;

{ OS/2 : boite de fichiers de PM ; Exts = extensions separees par des
  virgules (la premiere est ajoutee a un nom enregistre sans extension) }
{ OS/2 : le fichier existe-t-il ? (Ouvrir ne vide plus la base en cours
  quand le fichier choisi est introuvable) }
Function FileOk(Const N: String): Boolean;
Var F: File;
Begin
 Assign(F, N); Reset(F, 1);
 If IOResult = 0 Then Begin Close(F); FileOk := True; End
 Else FileOk := False;
End;

Function ShowFileDialog(Const Title: String; Var FName: String; Save: Boolean;
                        Const Exts: String): Boolean;
Var Mask, E, S: String; I: Integer;
Begin
 ShowFileDialog := False;
 { mode /TEST : nom impose par les essais }
 If TestMode Then Begin
  If TestFile <> '' Then FName := TestFile;
  ShowFileDialog := FName <> '';
  Exit;
 End;
 Mask := ''; E := '';
 For I := 1 To Length(Exts) + 1 Do
  If (I > Length(Exts)) Or (Exts[I] = ',') Then Begin
   If E <> '' Then Begin
    If Mask <> '' Then Mask := Mask + ';';
    Mask := Mask + '*.' + E;
   End;
   E := '';
  End
  Else E := E + Exts[I];
 S := FName;
 { OS/2 : la premiere boite s'ouvre dans le repertoire de la base ouverte
   (lancee avec "ACCES C:\DOSSIER\BASE.MDB" depuis un autre repertoire) }
 If (FdDir = '') And (Pos('\', S) = 0) And (Pos('\', DB.FileName) > 0) Then Begin
  I := Length(DB.FileName);
  While (I > 0) And (DB.FileName[I] <> '\') Do Dec(I);
  S := Copy(DB.FileName, 1, I) + S;
 End;
 If Not PmFileDlg(Title, Mask, S, Save) Then Exit;
 If S = '' Then Exit;
 If Save And (ExtOf(S) = '') Then Begin
  E := Exts;
  If Pos(',', E) > 0 Then E := Copy(E, 1, Pos(',', E) - 1);
  S := S + '.' + E;
 End;
 FName := S;
 NeedFullRedraw := True;
 ShowFileDialog := True;
End;

{ ====================================================================== }
{                       FORMAT .MDB                                      }
{ ====================================================================== }

Const
 MDB_MAGIC_1 = 'O'; MDB_MAGIC_2 = 'F'; MDB_MAGIC_3 = 'F'; MDB_MAGIC_4 = 'A';
 MDB_VERSION = 1;

Var
 MdbErr : Boolean;

Procedure MdbWrBytes(Var F: File; Var Buf; N: Word);
Begin
 If MdbErr Then Exit;
 BlockWrite(F, Buf, N);
 If IOResult <> 0 Then MdbErr := True;
End;

Procedure MdbRdBytes(Var F: File; Var Buf; N: Word);
Var Got: Word;
Begin
 If MdbErr Then Exit;
 BlockRead(F, Buf, N, Got);
 If (IOResult <> 0) Or (Got <> N) Then MdbErr := True;
End;

Procedure MdbWrByte(Var F: File; B: Byte);
Begin MdbWrBytes(F, B, 1); End;

Function MdbRdByte(Var F: File): Byte;
Var B: Byte;
Begin B := 0; MdbRdBytes(F, B, 1); MdbRdByte := B; End;

Procedure MdbWrWord(Var F: File; W: Word);
Begin MdbWrBytes(F, W, 2); End;

Function MdbRdWord(Var F: File): Word;
Var W: Word;
Begin W := 0; MdbRdBytes(F, W, 2); MdbRdWord := W; End;

Procedure MdbWrLong(Var F: File; L: LongInt);
Begin MdbWrBytes(F, L, 4); End;

Function MdbRdLong(Var F: File): LongInt;
Var L: LongInt;
Begin L := 0; MdbRdBytes(F, L, 4); MdbRdLong := L; End;

{ Slot longueur fixe : 1 octet de longueur + MaxLen octets de donnees. }
Procedure MdbWrStr(Var F: File; Const S: String; MaxLen: Byte);
Var L: Byte; Buf: Array[0..255] Of Byte; I: Integer;
Begin
 If MdbErr Then Exit;
 L := Length(S); If L > MaxLen Then L := MaxLen;
 Buf[0] := L;
 For I := 1 To MaxLen Do
  If I <= L Then Buf[I] := Ord(S[I]) Else Buf[I] := 0;
 MdbWrBytes(F, Buf, MaxLen + 1);
End;

Function MdbRdStr(Var F: File; MaxLen: Byte): String;
Var L: Byte; Buf: Array[0..255] Of Byte; I: Integer; S: String;
Begin
 MdbRdStr := '';
 If MdbErr Then Exit;
 FillChar(Buf, SizeOf(Buf), 0);
 MdbRdBytes(F, Buf, MaxLen + 1);
 If MdbErr Then Exit;
 L := Buf[0];
 If L > MaxLen Then L := MaxLen;
 S := '';
 For I := 1 To L Do S := S + Chr(Buf[I]);
 MdbRdStr := S;
End;

Function LoadMdb(Const FName: String): Boolean; Forward;
Function LoadSql(Const FName: String): Boolean; Forward;
Function SaveMdb(Const FName: String): Boolean; Forward;
Function SaveSql(Const FName: String): Boolean; Forward;

Function LoadMdb(Const FName: String): Boolean;
Var F: File; Hdr: Array[1..4] Of Char; Ver, Flags, TC, RC: Word;
    I, J, K, FC, NumNonNil: Integer;
    RecN, AutoN: LongInt;
    T: PTable; Fld: PField; R: PRecord; Rel: PRelation;
    Del: Byte; TIdx, RIdx, RelIdx, N: Integer;
    Qry: PQuery; Frm: PForm; Rpt: PReport;
Begin
 LoadMdb := False;
 MdbErr := False;
 {$I-} Assign(F, FName); Reset(F, 1); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Ouvrir', 'Impossible d''ouvrir : ' + FName); Exit;
 End;
 MdbRdBytes(F, Hdr, 4);
 If MdbErr Or (Hdr[1] <> MDB_MAGIC_1) Or (Hdr[2] <> MDB_MAGIC_2) Or
    (Hdr[3] <> MDB_MAGIC_3) Or (Hdr[4] <> MDB_MAGIC_4) Then Begin
  Close(F);
  MessageBox('Ouvrir', 'Format MDB non reconnu (magic).'); Exit;
 End;
 Ver   := MdbRdWord(F);
 Flags := MdbRdWord(F);
 If Ver > MDB_VERSION Then Begin
  Close(F);
  MessageBox('Ouvrir', 'Version MDB non support'#130'e : ' + IntToStr(Ver));
  Exit;
 End;
 If Flags = 0 Then ;
 { Meta DB }
 DB.Name     := MdbRdStr(F, 40);
 DB.Title    := MdbRdStr(F, 60);
 DB.Author   := MdbRdStr(F, 40);
 DB.Company  := MdbRdStr(F, 60);
 DB.Comments := MdbRdStr(F, 120);
 TC := MdbRdWord(F);
 RC := MdbRdWord(F);
 If MdbErr Then Begin Close(F); MessageBox('Ouvrir', 'Fichier MDB tronqu'#130'.'); Exit; End;
 { Tables }
 For I := 1 To TC Do Begin
  If I > MAX_TABLES Then Break;
  TIdx := NewTable(MdbRdStr(F, 32));
  If TIdx = 0 Then Begin
   MdbErr := True; Break;
  End;
  T := DB.Tables[TIdx];
  T^.Description := MdbRdStr(F, 64);
  FC := MdbRdWord(F);
  RecN  := MdbRdLong(F);
  AutoN := MdbRdLong(F);
  T^.NextAutoNum := AutoN;
  For J := 1 To FC Do Begin
   If J > MAX_FIELDS Then Begin
    { On lit quand meme pour ne pas desyncroniser }
    MdbRdStr(F, 32);
    MdbRdByte(F); MdbRdWord(F);
    MdbRdByte(F); MdbRdByte(F); MdbRdByte(F); MdbRdByte(F); MdbRdByte(F);
    MdbRdStr(F, 40); MdbRdStr(F, 40); MdbRdStr(F, 64);
    MdbRdStr(F, 24); MdbRdStr(F, 24); MdbRdStr(F, 60); MdbRdStr(F, 60);
    Continue;
   End;
   Inc(T^.FldCount);
   Fld := @T^.Fields[T^.FldCount];
   FillChar(Fld^, SizeOf(TField), 0);
   Fld^.Name        := MdbRdStr(F, 32);
   Fld^.FType       := MdbRdByte(F);
   Fld^.Size        := MdbRdWord(F);
   Fld^.Decimals    := MdbRdByte(F);
   Fld^.Required    := MdbRdByte(F) <> 0;
   Fld^.Indexed     := MdbRdByte(F);
   Fld^.PrimaryKey  := MdbRdByte(F) <> 0;
   Fld^.AllowNull   := MdbRdByte(F) <> 0;
   Fld^.DefaultVal  := MdbRdStr(F, 40);
   Fld^.Caption     := MdbRdStr(F, 40);
   Fld^.Description := MdbRdStr(F, 64);
   Fld^.Format      := MdbRdStr(F, 24);
   Fld^.InputMask   := MdbRdStr(F, 24);
   Fld^.ValidRule   := MdbRdStr(F, 60);
   Fld^.ValidText   := MdbRdStr(F, 60);
  End;
  For J := 1 To RecN Do Begin
   Del := MdbRdByte(F);
   If T^.RecCount >= MAX_RECORDS Then Begin
    { skip }
    For K := 1 To FC Do MdbRdStr(F, 80);
    Continue;
   End;
   RIdx := NewRecord(TIdx);
   If RIdx = 0 Then Begin
    For K := 1 To FC Do MdbRdStr(F, 80);
    Continue;
   End;
   R := T^.Records[RIdx];
   R^.Deleted := Del <> 0;
   For K := 1 To FC Do Begin
    If K <= T^.FldCount Then R^.Values[K] := MdbRdStr(F, 80)
    Else MdbRdStr(F, 80);
   End;
  End;
  If MdbErr Then Break;
 End;
 { Relations }
 If Not MdbErr Then
  For I := 1 To RC Do Begin
   If DB.RelCount >= MAX_RELATIONS Then Begin
    { skip remaining bytes }
    MdbRdStr(F, 32);
    MdbRdWord(F); MdbRdWord(F); MdbRdWord(F); MdbRdWord(F);
    MdbRdByte(F); MdbRdByte(F); MdbRdByte(F);
    Continue;
   End;
   GetMem(Rel, SizeOf(TRelation));
   FillChar(Rel^, SizeOf(TRelation), 0);
   Rel^.Name       := MdbRdStr(F, 32);
   Rel^.TblFromIdx := MdbRdWord(F);
   Rel^.FldFromIdx := MdbRdWord(F);
   Rel^.TblToIdx   := MdbRdWord(F);
   Rel^.FldToIdx   := MdbRdWord(F);
   Rel^.Enforce    := MdbRdByte(F) <> 0;
   Rel^.CascadeUpd := MdbRdByte(F) <> 0;
   Rel^.CascadeDel := MdbRdByte(F) <> 0;
   Inc(DB.RelCount);
   DB.Relations[DB.RelCount] := Rel;
  End;
 { OS/2 : bloc facultatif "OFQ1" (requetes, formulaires, etats) }
 If (Not MdbErr) And (Not Eof(F)) Then Begin
  MdbRdBytes(F, Hdr, 4);
  If (Not MdbErr) And (Hdr[1] = 'O') And (Hdr[2] = 'F') And (Hdr[3] = 'Q') And (Hdr[4] = '1') Then Begin
   N := MdbRdWord(F);
   For I := 1 To N Do Begin
    GetMem(Qry, SizeOf(TQuery));
    FillChar(Qry^, SizeOf(TQuery), 0);
    Qry^.Name := MdbRdStr(F, 32);
    Qry^.SQL  := MdbRdStr(F, 255);
    Qry^.SQL2 := MdbRdStr(F, 255);
    If (DB.QryCount < MAX_QUERIES) And (Not MdbErr) Then Begin
     Inc(DB.QryCount); DB.Queries[DB.QryCount] := Qry;
    End Else FreeMem(Qry, SizeOf(TQuery));
   End;
   N := MdbRdWord(F);
   For I := 1 To N Do Begin
    GetMem(Frm, SizeOf(TForm));
    FillChar(Frm^, SizeOf(TForm), 0);
    Frm^.Name     := MdbRdStr(F, 32);
    Frm^.SrcTable := MdbRdWord(F);
    If (DB.FrmCount < MAX_FORMS) And (Not MdbErr) And (Frm^.SrcTable <= DB.TblCount) Then Begin
     Inc(DB.FrmCount); DB.Forms[DB.FrmCount] := Frm;
    End Else FreeMem(Frm, SizeOf(TForm));
   End;
   N := MdbRdWord(F);
   For I := 1 To N Do Begin
    GetMem(Rpt, SizeOf(TReport));
    FillChar(Rpt^, SizeOf(TReport), 0);
    Rpt^.Name     := MdbRdStr(F, 32);
    Rpt^.SrcTable := MdbRdWord(F);
    If (DB.RptCount < MAX_REPORTS) And (Not MdbErr) And (Rpt^.SrcTable <= DB.TblCount) Then Begin
     Inc(DB.RptCount); DB.Reports[DB.RptCount] := Rpt;
    End Else FreeMem(Rpt, SizeOf(TReport));
   End;
  End;
 End;
 Close(F);
 If MdbErr Then Begin
  MessageBox('Ouvrir', 'Erreur de lecture MDB.'); Exit;
 End;
 { Compte non-nil pour info }
 NumNonNil := 0;
 For I := 1 To DB.TblCount Do If DB.Tables[I] <> Nil Then Inc(NumNonNil);
 ComputeNavLayout;
 RelLayoutDone := False;
 StatusMsg := 'Base charg'#130'e : ' + IntToStr(NumNonNil) + ' table(s), ' +
              IntToStr(DB.RelCount) + ' relation(s), ' + IntToStr(DB.QryCount) + ' requ'#136'te(s).';
 NeedStatRedraw := True;
 LoadMdb := True;
End;

Function SqlTypeStr(Ft: Byte; Size: Word): String;
Var Sz: Word;
Begin
 Case Ft Of
  FT_TEXT     : Begin
                 Sz := Size; If Sz = 0 Then Sz := 50;
                 SqlTypeStr := 'TEXT(' + IntToStr(Sz) + ')';
                End;
  FT_MEMO     : SqlTypeStr := 'MEMO';
  FT_INTEGER  : SqlTypeStr := 'INTEGER';
  FT_LONG     : SqlTypeStr := 'LONG';
  FT_SINGLE   : SqlTypeStr := 'SINGLE';
  FT_DOUBLE   : SqlTypeStr := 'DOUBLE';
  FT_CURRENCY : SqlTypeStr := 'CURRENCY';
  FT_DATE     : SqlTypeStr := 'DATE';
  FT_TIME     : SqlTypeStr := 'TIME';
  FT_DATETIME : SqlTypeStr := 'DATETIME';
  FT_BOOL     : SqlTypeStr := 'BOOLEAN';
  FT_AUTONUM  : SqlTypeStr := 'AUTONUMBER';
  FT_OLE      : SqlTypeStr := 'OLE';
  FT_HYPERLINK: SqlTypeStr := 'HYPERLINK';
  FT_BINARY   : SqlTypeStr := 'BINARY';
 Else
  SqlTypeStr := 'TEXT(50)';
 End;
End;

Function SqlEscape(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := '''';
 For I := 1 To Length(S) Do
  If S[I] = '''' Then R := R + '''''' Else R := R + S[I];
 R := R + '''';
 SqlEscape := R;
End;

Function SqlIsNumType(Ft: Byte): Boolean;
Begin
 SqlIsNumType := (Ft = FT_INTEGER) Or (Ft = FT_LONG) Or
                 (Ft = FT_SINGLE)  Or (Ft = FT_DOUBLE) Or
                 (Ft = FT_CURRENCY) Or (Ft = FT_AUTONUM);
End;

Function SqlValueLit(Const Val: String; Ft: Byte): String;
Var V: String; I: Integer; Ok: Boolean;
Begin
 V := TrimStr(Val);
 If V = '' Then Begin SqlValueLit := 'NULL'; Exit; End;
 If Ft = FT_BOOL Then Begin
  If (UpperStr(V) = 'TRUE') Or (V = '1') Or (UpperStr(V) = 'OUI') Or (UpperStr(V) = 'T') Or
     (UpperStr(V) = 'YES') Or (UpperStr(V) = '-1') Then SqlValueLit := '1'
  Else SqlValueLit := '0';
  Exit;
 End;
 If SqlIsNumType(Ft) Then Begin
  Ok := True; I := 1;
  If (V[1] = '-') Or (V[1] = '+') Then Inc(I);
  If I > Length(V) Then Ok := False;
  While Ok And (I <= Length(V)) Do Begin
   If Not ((V[I] In ['0'..'9']) Or (V[I] = '.')) Then Ok := False;
   Inc(I);
  End;
  If Ok Then Begin SqlValueLit := V; Exit; End;
 End;
 SqlValueLit := SqlEscape(Val);
End;

{ OS/2 : relations, formulaires et etats lus des commentaires --@ d'un
  fichier .SQL ; resolus par nom une fois toutes les tables creees }
Var
 SqlPendN : Integer;
 SqlPend  : Array[1..64] Of String;

{ champ N (0, 1...) d'une ligne separee par des | }
Function PipeField(Const S: String; N: Integer): String;
Var I, K: Integer; R: String;
Begin
 K := 0; R := '';
 For I := 1 To Length(S) Do
  If S[I] = '|' Then Begin
   If K = N Then Begin PipeField := R; Exit; End;
   Inc(K); R := '';
  End
  Else R := R + S[I];
 If K = N Then PipeField := R Else PipeField := '';
End;

{ fins de ligne d'une requete dans un commentaire --@SQL }
Function SqlEsc(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := '';
 For I := 1 To Length(S) Do
  Case S[I] Of
   #13: R := R + '\r';
   #10: R := R + '\n';
   '\': R := R + '\\';
  Else R := R + S[I];
  End;
 SqlEsc := R;
End;

Function SqlUnesc(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := ''; I := 1;
 While I <= Length(S) Do Begin
  If (S[I] = '\') And (I < Length(S)) Then Begin
   Inc(I);
   Case S[I] Of
    'r': R := R + #13;
    'n': R := R + #10;
   Else R := R + S[I];
   End;
  End
  Else R := R + S[I];
  Inc(I);
 End;
 SqlUnesc := R;
End;

Procedure SqlResolvePending;
Var I, T1, T2, F1, F2: Integer; S, Kind: String;
    Rel: PRelation; Frm: PForm; Rpt: PReport;
Begin
 For I := 1 To SqlPendN Do Begin
  S := SqlPend[I];
  Kind := PipeField(S, 0);
  If Kind = 'REL' Then Begin
   T1 := FindTableByName(PipeField(S, 2));
   T2 := FindTableByName(PipeField(S, 4));
   If (T1 > 0) And (T2 > 0) And (DB.RelCount < MAX_RELATIONS) Then Begin
    F1 := FindField(T1, PipeField(S, 3));
    F2 := FindField(T2, PipeField(S, 5));
    If (F1 > 0) And (F2 > 0) Then Begin
     GetMem(Rel, SizeOf(TRelation));
     FillChar(Rel^, SizeOf(TRelation), 0);
     Rel^.Name := PipeField(S, 1);
     Rel^.TblFromIdx := T1; Rel^.FldFromIdx := F1;
     Rel^.TblToIdx := T2; Rel^.FldToIdx := F2;
     Rel^.Enforce    := PipeField(S, 6) = '1';
     Rel^.CascadeUpd := PipeField(S, 7) = '1';
     Rel^.CascadeDel := PipeField(S, 8) = '1';
     Inc(DB.RelCount); DB.Relations[DB.RelCount] := Rel;
    End;
   End;
  End
  Else If (Kind = 'FRM') And (DB.FrmCount < MAX_FORMS) Then Begin
   T1 := FindTableByName(PipeField(S, 2));
   If T1 > 0 Then Begin
    GetMem(Frm, SizeOf(TForm));
    FillChar(Frm^, SizeOf(TForm), 0);
    Frm^.Name := PipeField(S, 1); Frm^.SrcTable := T1;
    Inc(DB.FrmCount); DB.Forms[DB.FrmCount] := Frm;
   End;
  End
  Else If (Kind = 'ETAT') And (DB.RptCount < MAX_REPORTS) Then Begin
   T1 := FindTableByName(PipeField(S, 2));
   If T1 > 0 Then Begin
    GetMem(Rpt, SizeOf(TReport));
    FillChar(Rpt^, SizeOf(TReport), 0);
    Rpt^.Name := PipeField(S, 1); Rpt^.SrcTable := T1;
    Inc(DB.RptCount); DB.Reports[DB.RptCount] := Rpt;
   End;
  End;
 End;
 SqlPendN := 0;
End;

Procedure SqlPendAdd(Const S: String);
Begin
 If SqlPendN < 64 Then Begin Inc(SqlPendN); SqlPend[SqlPendN] := S; End;
End;

{ OS/2 : les instructions sont rassemblees dans le tableau SqlTxt (4000
  caracteres ; l'original coupait a 250 caracteres une instruction
  longue, ex. un INSERT de nombreux champs) }
Function LoadSql(Const FName: String): Boolean;
Var F: Text; Line, T, U: String;
    I, LineNo, StmtCount: Integer;
    InStr, PrevErr, Over: Boolean; C: Char;
    Qry: PQuery;
 Procedure Run;
 Var K: Integer; Empty: Boolean;
 Begin
  Empty := True;
  For K := 1 To SqlLen Do If Not (SqlTxt[K] In [' ', #9]) Then Empty := False;
  If Not Empty Then Begin
   If Over Then Begin
    MessageBox('Erreur SQL', 'Ligne ' + IntToStr(LineNo) + ' : instruction trop longue (plus de 4000 caract'#138'res)');
    PrevErr := True;
   End
   Else Begin
    ExecSqlCore; Inc(StmtCount);
    If SqlErr Then Begin
     MessageBox('Erreur SQL', 'Ligne ' + IntToStr(LineNo) + ' : ' + SqlErrMsg);
     PrevErr := True;
    End;
   End;
  End;
  SqlLen := 0; Over := False;
 End;
 Procedure Add(Ch: Char);
 Begin
  If SqlLen < SQL_MAX Then Begin Inc(SqlLen); SqlTxt[SqlLen] := Ch; End
  Else Over := True;
 End;
Begin
 LoadSql := False;
 {$I-} Assign(F, FName); Reset(F); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Ouvrir', 'Impossible d''ouvrir : ' + FName); Exit;
 End;
 SqlLen := 0; Over := False; SqlPendN := 0; Qry := Nil;
 InStr := False; LineNo := 0; StmtCount := 0; PrevErr := False;
 While Not Eof(F) Do Begin
  ReadLn(F, Line); Inc(LineNo);
  T := TrimStr(Line);
  If (Length(T) >= 2) And (T[1] = '-') And (T[2] = '-') And (Not InStr) Then Begin
   { commentaires --@ d'OS2-Zero }
   U := UpperStr(Copy(T, 1, 7));
   If Copy(U, 1, 7) = '--@BASE' Then DB.Name := Copy(TrimStr(Copy(T, 8, 255)), 1, 40)
   Else If Copy(U, 1, 6) = '--@REQ' Then Begin
    Qry := Nil;
    If DB.QryCount < MAX_QUERIES Then Begin
     GetMem(Qry, SizeOf(TQuery));
     FillChar(Qry^, SizeOf(TQuery), 0);
     Qry^.Name := Copy(TrimStr(Copy(T, 7, 255)), 1, 32);
     Inc(DB.QryCount); DB.Queries[DB.QryCount] := Qry;
    End;
   End
   Else If (Copy(U, 1, 6) = '--@SQL') And (Qry <> Nil) Then Begin
    { texte exact apres "--@SQL " (espaces compris), \n \r \\ decodes }
    U := SqlUnesc(Copy(Line, Pos('--@', Line) + 7, 255));
    If Length(Qry^.SQL) + Length(U) <= 250 Then Qry^.SQL := Qry^.SQL + U
    Else Qry^.SQL2 := Copy(Qry^.SQL2 + U, 1, 250);
   End
   Else If Copy(U, 1, 6) = '--@REL' Then SqlPendAdd('REL|' + TrimStr(Copy(T, 7, 255)))
   Else If Copy(U, 1, 6) = '--@FRM' Then SqlPendAdd('FRM|' + TrimStr(Copy(T, 7, 255)))
   Else If Copy(U, 1, 7) = '--@ETAT' Then SqlPendAdd('ETAT|' + TrimStr(Copy(T, 8, 255)));
   Continue;
  End;
  If SqlLen > 0 Then Add(' ');
  I := 1;
  While I <= Length(Line) Do Begin
   C := Line[I];
   If C = '''' Then Begin
    Add(C);
    InStr := Not InStr; Inc(I); Continue;
   End;
   If (Not InStr) And (C = '-') And (I < Length(Line)) And
      (Line[I + 1] = '-') Then Break;
   If (Not InStr) And (C = ';') Then Begin
    Run;
    If PrevErr Then Break;
    Inc(I); Continue;
   End;
   Add(C);
   Inc(I);
  End;
  If PrevErr Then Break;
 End;
 If Not PrevErr Then Run;
 Close(F);
 If PrevErr Then Exit;
 SqlResolvePending;
 ComputeNavLayout;
 RelLayoutDone := False;
 StatusMsg := 'Base charg'#130'e : ' + IntToStr(StmtCount) + ' instruction(s) SQL, ' +
              IntToStr(DB.TblCount) + ' table(s).';
 NeedStatRedraw := True;
 LoadSql := True;
End;

Function SaveMdb(Const FName: String): Boolean;
Var F: File; Hdr: Array[1..4] Of Char;
    I, J, K, NumT, NumR: Integer;
    T: PTable; Fld: PField; R: PRecord; Rel: PRelation;
    RealRecCount: LongInt; B: Byte;
Begin
 SaveMdb := False;
 MdbErr := False;
 {$I-} Assign(F, FName); Rewrite(F, 1); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Enregistrer', 'Impossible de cr'#130'er : ' + FName); Exit;
 End;
 Hdr[1] := MDB_MAGIC_1; Hdr[2] := MDB_MAGIC_2;
 Hdr[3] := MDB_MAGIC_3; Hdr[4] := MDB_MAGIC_4;
 MdbWrBytes(F, Hdr, 4);
 MdbWrWord(F, MDB_VERSION);
 MdbWrWord(F, 0);  { flags }
 MdbWrStr(F, DB.Name,     40);
 MdbWrStr(F, DB.Title,    60);
 MdbWrStr(F, DB.Author,   40);
 MdbWrStr(F, DB.Company,  60);
 MdbWrStr(F, DB.Comments, 120);
 { Compte tables et relations effectivement presentes }
 NumT := 0;
 For I := 1 To DB.TblCount Do If DB.Tables[I] <> Nil Then Inc(NumT);
 NumR := 0;
 For I := 1 To DB.RelCount Do If DB.Relations[I] <> Nil Then Inc(NumR);
 MdbWrWord(F, NumT);
 MdbWrWord(F, NumR);
 For I := 1 To DB.TblCount Do Begin
  T := DB.Tables[I];
  If T = Nil Then Continue;
  MdbWrStr(F, T^.Name, 32);
  MdbWrStr(F, T^.Description, 64);
  MdbWrWord(F, T^.FldCount);
  RealRecCount := 0;
  For J := 1 To T^.RecCount Do
   If T^.Records[J] <> Nil Then Inc(RealRecCount);
  MdbWrLong(F, RealRecCount);
  MdbWrLong(F, T^.NextAutoNum);
  For J := 1 To T^.FldCount Do Begin
   Fld := @T^.Fields[J];
   MdbWrStr(F,  Fld^.Name, 32);
   MdbWrByte(F, Fld^.FType);
   MdbWrWord(F, Fld^.Size);
   MdbWrByte(F, Fld^.Decimals);
   If Fld^.Required   Then B := 1 Else B := 0; MdbWrByte(F, B);
   MdbWrByte(F, Fld^.Indexed);
   If Fld^.PrimaryKey Then B := 1 Else B := 0; MdbWrByte(F, B);
   If Fld^.AllowNull  Then B := 1 Else B := 0; MdbWrByte(F, B);
   MdbWrStr(F, Fld^.DefaultVal,  40);
   MdbWrStr(F, Fld^.Caption,     40);
   MdbWrStr(F, Fld^.Description, 64);
   MdbWrStr(F, Fld^.Format,      24);
   MdbWrStr(F, Fld^.InputMask,   24);
   MdbWrStr(F, Fld^.ValidRule,   60);
   MdbWrStr(F, Fld^.ValidText,   60);
  End;
  For J := 1 To T^.RecCount Do Begin
   R := T^.Records[J];
   If R = Nil Then Continue;
   If R^.Deleted Then B := 1 Else B := 0;
   MdbWrByte(F, B);
   For K := 1 To T^.FldCount Do MdbWrStr(F, R^.Values[K], 80);
  End;
  If MdbErr Then Break;
 End;
 If Not MdbErr Then
  For I := 1 To DB.RelCount Do Begin
   Rel := DB.Relations[I];
   If Rel = Nil Then Continue;
   MdbWrStr(F,  Rel^.Name, 32);
   MdbWrWord(F, Rel^.TblFromIdx);
   MdbWrWord(F, Rel^.FldFromIdx);
   MdbWrWord(F, Rel^.TblToIdx);
   MdbWrWord(F, Rel^.FldToIdx);
   If Rel^.Enforce    Then B := 1 Else B := 0; MdbWrByte(F, B);
   If Rel^.CascadeUpd Then B := 1 Else B := 0; MdbWrByte(F, B);
   If Rel^.CascadeDel Then B := 1 Else B := 0; MdbWrByte(F, B);
  End;
 { OS/2 : bloc "OFQ1" apres les relations : requetes, formulaires et
   etats (l'original ne les enregistrait pas et les perdait a la
   fermeture). Un lecteur de la version DOS s'arrete avant ce bloc. }
 If Not MdbErr Then Begin
  Hdr[1] := 'O'; Hdr[2] := 'F'; Hdr[3] := 'Q'; Hdr[4] := '1';
  MdbWrBytes(F, Hdr, 4);
  MdbWrWord(F, DB.QryCount);
  For I := 1 To DB.QryCount Do Begin
   MdbWrStr(F, DB.Queries[I]^.Name, 32);
   MdbWrStr(F, DB.Queries[I]^.SQL, 255);
   MdbWrStr(F, DB.Queries[I]^.SQL2, 255);
  End;
  MdbWrWord(F, DB.FrmCount);
  For I := 1 To DB.FrmCount Do Begin
   MdbWrStr(F, DB.Forms[I]^.Name, 32);
   MdbWrWord(F, DB.Forms[I]^.SrcTable);
  End;
  MdbWrWord(F, DB.RptCount);
  For I := 1 To DB.RptCount Do Begin
   MdbWrStr(F, DB.Reports[I]^.Name, 32);
   MdbWrWord(F, DB.Reports[I]^.SrcTable);
  End;
 End;
 Close(F);
 If MdbErr Then Begin
  MessageBox('Enregistrer', 'Erreur d'''#130'criture MDB.'); Exit;
 End;
 StatusMsg := 'Enregistr'#130' MDB : ' + IntToStr(NumT) + ' table(s).';
 NeedStatRedraw := True;
 SaveMdb := True;
End;

Function SaveSql(Const FName: String): Boolean;
Var F: Text; T: PTable; R: PRelation;
    I, J, K, N: Integer; Line, V: String; Fld: PField;
Begin
 SaveSql := False;
 {$I-} Assign(F, FName); Rewrite(F); {$I-}
 If IOResult <> 0 Then Begin
  MessageBox('Enregistrer', 'Impossible de cr'#130'er : ' + FName); Exit;
 End;
 WriteLn(F, '-- Base de donn'#130'es : ', DB.Name);
 WriteLn(F, '-- Generee par Acc'+#138+'s (Office-0)');
 WriteLn(F, '--@BASE ', DB.Name);
 WriteLn(F);
 N := 0;
 For I := 1 To DB.TblCount Do Begin
  T := DB.Tables[I];
  If T = Nil Then Continue;
  Inc(N);
  WriteLn(F, '-- Table : ', T^.Name);
  WriteLn(F, 'CREATE TABLE ', T^.Name, ' (');
  For J := 1 To T^.FldCount Do Begin
   Fld := @T^.Fields[J];
   Line := '  ' + Fld^.Name + ' ' + SqlTypeStr(Fld^.FType, Fld^.Size);
   If Fld^.PrimaryKey Then Line := Line + ' PRIMARY KEY'
   Else If Not Fld^.AllowNull Then Line := Line + ' NOT NULL';
   If J < T^.FldCount Then Line := Line + ',';
   WriteLn(F, Line);
  End;
  WriteLn(F, ');');
  WriteLn(F);
  For J := 1 To T^.RecCount Do
   If (T^.Records[J] <> Nil) And (Not T^.Records[J]^.Deleted) Then Begin
    Line := 'INSERT INTO ' + T^.Name + ' VALUES (';
    For K := 1 To T^.FldCount Do Begin
     If K > 1 Then Line := Line + ', ';
     V := SqlValueLit(T^.Records[J]^.Values[K], T^.Fields[K].FType);
     If Length(Line) + Length(V) > 230 Then Begin
      WriteLn(F, Line); Line := '       ';
     End;
     Line := Line + V;
    End;
    Line := Line + ');';
    WriteLn(F, Line);
   End;
  WriteLn(F);
 End;
 If DB.RelCount > 0 Then Begin
  WriteLn(F, '-- Relations');
  For I := 1 To DB.RelCount Do Begin
   R := DB.Relations[I];
   If R = Nil Then Continue;
   Line := '-- ' + R^.Name + ' : ';
   If (R^.TblFromIdx >= 1) And (R^.TblFromIdx <= DB.TblCount) And
      (DB.Tables[R^.TblFromIdx] <> Nil) And
      (R^.FldFromIdx >= 1) And
      (R^.FldFromIdx <= DB.Tables[R^.TblFromIdx]^.FldCount) Then
    Line := Line + DB.Tables[R^.TblFromIdx]^.Name + '.' +
            DB.Tables[R^.TblFromIdx]^.Fields[R^.FldFromIdx].Name;
   Line := Line + ' -> ';
   If (R^.TblToIdx >= 1) And (R^.TblToIdx <= DB.TblCount) And
      (DB.Tables[R^.TblToIdx] <> Nil) And
      (R^.FldToIdx >= 1) And
      (R^.FldToIdx <= DB.Tables[R^.TblToIdx]^.FldCount) Then
    Line := Line + DB.Tables[R^.TblToIdx]^.Name + '.' +
            DB.Tables[R^.TblToIdx]^.Fields[R^.FldToIdx].Name;
   WriteLn(F, Line);
  End;
  WriteLn(F);
 End;
 { OS/2 : relations, requetes, formulaires et etats en commentaires --@
   (relus par Acces ; ignores par un autre outil SQL) }
 For I := 1 To DB.RelCount Do Begin
  R := DB.Relations[I];
  If (R = Nil) Or (R^.TblFromIdx < 1) Or (R^.TblFromIdx > DB.TblCount) Or
     (R^.TblToIdx < 1) Or (R^.TblToIdx > DB.TblCount) Then Continue;
  Line := '--@REL ' + R^.Name + '|' + DB.Tables[R^.TblFromIdx]^.Name + '|' +
          DB.Tables[R^.TblFromIdx]^.Fields[R^.FldFromIdx].Name + '|' +
          DB.Tables[R^.TblToIdx]^.Name + '|' +
          DB.Tables[R^.TblToIdx]^.Fields[R^.FldToIdx].Name + '|';
  If R^.Enforce Then Line := Line + '1|' Else Line := Line + '0|';
  If R^.CascadeUpd Then Line := Line + '1|' Else Line := Line + '0|';
  If R^.CascadeDel Then Line := Line + '1' Else Line := Line + '0';
  WriteLn(F, Line);
 End;
 For I := 1 To DB.QryCount Do Begin
  WriteLn(F, '--@REQ ', DB.Queries[I]^.Name);
  V := DB.Queries[I]^.SQL;
  While V <> '' Do Begin WriteLn(F, '--@SQL ', SqlEsc(Copy(V, 1, 100))); Delete(V, 1, 100); End;
  V := DB.Queries[I]^.SQL2;
  While V <> '' Do Begin WriteLn(F, '--@SQL ', SqlEsc(Copy(V, 1, 100))); Delete(V, 1, 100); End;
 End;
 For I := 1 To DB.FrmCount Do
  If (DB.Forms[I]^.SrcTable >= 1) And (DB.Forms[I]^.SrcTable <= DB.TblCount) Then
   WriteLn(F, '--@FRM ', DB.Forms[I]^.Name, '|', DB.Tables[DB.Forms[I]^.SrcTable]^.Name);
 For I := 1 To DB.RptCount Do
  If (DB.Reports[I]^.SrcTable >= 1) And (DB.Reports[I]^.SrcTable <= DB.TblCount) Then
   WriteLn(F, '--@ETAT ', DB.Reports[I]^.Name, '|', DB.Tables[DB.Reports[I]^.SrcTable]^.Name);
 Close(F);
 StatusMsg := 'Enregistr'#130' : ' + IntToStr(N) + ' table(s) SQL.';
 NeedStatRedraw := True;
 SaveSql := True;
End;

Procedure ActionNewDb;
Begin
 If Not ConfirmDiscardChanges Then Exit;
 If EditMode Then CancelEdit;
 FreeDatabase;
 InitDatabase;
 UndoClear;
 NavSelObj := 1; NavScroll := 0; DsWPtr := Nil;
 CurTblIdx := 0; CurFldIdx := 0; CurRecIdx := 0; CurFrmIdx := 0; CurRptIdx := 0;
 CurView := VIEW_NAV;
 RelLayoutDone := False;
 StatusMsg := 'Nouvelle base cr'#130#130'e.';
 NeedFullRedraw := True;
End;

Procedure ActionOpenDb;
Var FName, Ext: String; Ok: Boolean;
Begin
 If Not ConfirmDiscardChanges Then Exit;
 FName := '';
 If Not ShowFileDialog('Ouvrir une base', FName, False, 'MDB,SQL') Then Exit;
 If Not FileOk(FName) Then Begin
  MessageBox('Ouvrir', 'Fichier introuvable : ' + FName);
  Exit;
 End;
 Ext := ExtOf(FName);
 If EditMode Then CancelEdit;
 FreeDatabase;
 InitDatabase;
 { OS/2 : l'historique d'annulation et la selection visent l'ancienne
   base (dans l'original, Ctrl+Z apres Ouvrir modifiait la nouvelle) }
 UndoClear;
 NavSelObj := 1; NavScroll := 0; DsWPtr := Nil;
 RelLayoutDone := False;
 If Ext = 'MDB' Then Ok := LoadMdb(FName)
 Else If Ext = 'SQL' Then Ok := LoadSql(FName)
 Else Begin
  MessageBox('Ouvrir', 'Extension inconnue : ' + Ext);
  Ok := False;
 End;
 If Ok Then Begin
  DB.FileName := FName;
  DB.Dirty := False;
  StatusMsg := 'Base charg'#130'e : ' + FName;
 End;
 CurView := VIEW_NAV;
 NeedFullRedraw := True;
End;

Procedure ActionSaveDbAs;
Var FName, Ext: String; Ok: Boolean;
Begin
 FName := DB.FileName;
 If FName = '' Then FName := DB.Name + '.MDB';
 If Not ShowFileDialog('Enregistrer sous', FName, True, 'MDB,SQL') Then Exit;
 Ext := ExtOf(FName);
 If Ext = 'MDB' Then Ok := SaveMdb(FName)
 Else If Ext = 'SQL' Then Ok := SaveSql(FName)
 Else Begin
  MessageBox('Enregistrer', 'Extension inconnue : ' + Ext);
  Ok := False;
 End;
 If Ok Then Begin
  DB.FileName := FName;
  DB.Dirty := False;
  StatusMsg := 'Base enregistr'#130'e : ' + FName;
  NeedFullRedraw := True;
 End;
End;

Procedure ActionSaveDb;
Var Ext: String; Ok: Boolean;
Begin
 If DB.FileName = '' Then Begin ActionSaveDbAs; Exit; End;
 Ext := ExtOf(DB.FileName);
 If Ext = 'MDB' Then Ok := SaveMdb(DB.FileName)
 Else If Ext = 'SQL' Then Ok := SaveSql(DB.FileName)
 Else Begin ActionSaveDbAs; Exit; End;
 If Ok Then Begin
  DB.Dirty := False;
  StatusMsg := 'Base enregistr'#130'e.';
  NeedStatRedraw := True;
 End;
End;

{ ====================================================================== }
{          OS/2 : FONCTIONS QUE LA VERSION DOS LAISSAIT "A IMPLEMENTER"  }
{ ====================================================================== }
{ Presse-papiers de PM (Couper, Copier, Coller), Rechercher, Remplacer,  }
{ Atteindre, Selectionner tout, Tri, Filtre, Image, Rapports, choix du   }
{ menu Format, Fermer, Aide. Dans la version DOS ces choix affichaient   }
{ seulement "Action N : a implementer" dans la barre d'etat.             }

Const
 CB_MAXL   = 600;
 CB_BUFMAX = 32768;

Type
 TCbBuf = Array[0..CB_BUFMAX - 1] Of Byte;

Var
 CBL       : Array[1..CB_MAXL] Of String[255];
 CBN       : Integer;
 FindText  : String;
 ReplText  : String;

{ envoie CBL[1..CBN] au presse-papiers de PM (texte CF_TEXT, lignes
  separees par CR LF) ; en mode /TEST le texte reste dans CBL }
Procedure CBCommit;
Var P, I, K: LongInt; Buf: ^TCbBuf;
Begin
 If TestMode Or (OsHab = 0) Then Exit;
 GetMem(Buf, SizeOf(TCbBuf));
 P := 0;
 For I := 1 To CBN Do Begin
  For K := 1 To Length(CBL[I]) Do
   If P < CB_BUFMAX - 3 Then Begin Buf^[P] := Ord(CBL[I][K]); Inc(P); End;
  If (I < CBN) Or (CBN > 1) Then
   If P < CB_BUFMAX - 3 Then Begin Buf^[P] := 13; Buf^[P + 1] := 10; P := P + 2; End;
 End;
 Buf^[P] := 0;
 If WinOpenClipbrd(OsHab) <> 0 Then Begin
  Dummy := WinEmptyClipbrd(OsHab);
  Dummy := WinSetClipbrdData(OsHab, LongInt(Buf), 1, $400);
  Dummy := WinCloseClipbrd(OsHab);
 End;
 FreeMem(Buf, SizeOf(TCbBuf));
End;

{ lit le texte du presse-papiers de PM dans CBL (une ligne par article) }
Function CBFetch: Boolean;
Var A, I: LongInt; Cur: String; C: Char; PrevCR: Boolean;
 Procedure Flush;
 Begin
  If CBN < CB_MAXL Then Begin Inc(CBN); CBL[CBN] := Cur; End;
  Cur := '';
 End;
Begin
 CBFetch := False;
 If TestMode Or (OsHab = 0) Then Begin CBFetch := CBN > 0; Exit; End;
 If WinOpenClipbrd(OsHab) = 0 Then Exit;
 A := WinQueryClipbrdData(OsHab, 1);
 If A <> 0 Then Begin
  CBN := 0; Cur := ''; PrevCR := False;
  I := 0;
  While (PeekB(A + I) <> 0) And (I < 32767) Do Begin
   C := Chr(PeekB(A + I));
   If C = #13 Then Begin Flush; PrevCR := True; End
   Else If C = #10 Then Begin
    If Not PrevCR Then Flush;
    PrevCR := False;
   End
   Else Begin
    PrevCR := False;
    If Length(Cur) < 255 Then Cur := Cur + C;
   End;
   Inc(I);
  End;
  If Cur <> '' Then Flush;
  CBFetch := CBN > 0;
 End;
 Dummy := WinCloseClipbrd(OsHab);
End;

Procedure CBAdd(Const S: String);
Begin
 If CBN < CB_MAXL Then Begin Inc(CBN); CBL[CBN] := S; End;
End;

{ valeur d'une cellule avec trace pour Annuler (comme une saisie) }
Procedure SetCell(TIdx, RIdx, FIdx: Integer; Const V: String);
Var T: PTable; Op: PUndoOp; S: TCellStr;
Begin
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 If (RIdx < 1) Or (RIdx > T^.RecCount) Or (FIdx < 1) Or (FIdx > T^.FldCount) Then Exit;
 If T^.Records[RIdx] = Nil Then Exit;
 S := Copy(V, 1, VAL_LEN);
 If T^.Records[RIdx]^.Values[FIdx] = S Then Exit;
 GetMem(Op, SizeOf(TUndoOp));
 FillChar(Op^, SizeOf(TUndoOp), 0);
 Op^.Kind   := UND_EDIT;
 Op^.TblIdx := TIdx;
 Op^.RecIdx := RIdx;
 Op^.FldIdx := FIdx;
 Op^.OldVal := T^.Records[RIdx]^.Values[FIdx];
 Op^.NewVal := S;
 UndoPush(Op);
 T^.Records[RIdx]^.Values[FIdx] := S;
 T^.Dirty := True;
 DB.Dirty := True;
 NeedGridRedraw := True;
End;

{ ligne d'une table, champs separes par des tabulations }
Function RecLine(T: PTable; R: Integer): String;
Var I: Integer; S: String;
Begin
 S := '';
 For I := 1 To T^.FldCount Do Begin
  If I > 1 Then S := S + #9;
  If Length(S) + Length(T^.Records[R]^.Values[I]) < 255 Then
   S := S + T^.Records[R]^.Values[I];
 End;
 RecLine := S;
End;

Function HdrLine(T: PTable): String;
Var I: Integer; S: String;
Begin
 S := '';
 For I := 1 To T^.FldCount Do Begin
  If I > 1 Then S := S + #9;
  If Length(S) + Length(T^.Fields[I].Name) < 255 Then S := S + T^.Fields[I].Name;
 End;
 HdrLine := S;
End;

{ copie la selection dans CBL : True si quelque chose a ete copie }
Function CopySelection: Boolean;
Var T: PTable; I, J: Integer; S: String;
Begin
 CopySelection := False;
 CBN := 0;
 If EditMode Then Begin
  CBAdd(EditBuf);
 End
 Else Case CurView Of
  VIEW_DSHEET, VIEW_FORM: Begin
   T := CurTable;
   If T = Nil Then Exit;
   If SelAll And (CurView = VIEW_DSHEET) Then Begin
    CBAdd(HdrLine(T));
    For J := 1 To T^.RecCount Do
     If (T^.Records[J] <> Nil) And (Not T^.Records[J]^.Deleted) Then CBAdd(RecLine(T, J));
   End
   Else Begin
    If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then Exit;
    If (CurFldIdx < 1) Or (CurFldIdx > T^.FldCount) Then Exit;
    CBAdd(T^.Records[CurRecIdx]^.Values[CurFldIdx]);
   End;
  End;
  VIEW_QUERY:
   If QFocus = 0 Then Begin
    S := '';
    For I := 1 To Length(QSqlBuf) Do
     If QSqlBuf[I] = #13 Then Begin CBAdd(S); S := ''; End
     Else If QSqlBuf[I] <> #10 Then S := S + QSqlBuf[I];
    CBAdd(S);
   End
   Else If QResColCount > 0 Then Begin
    If SelAll Then Begin
     S := '';
     For I := 1 To QResColCount Do Begin
      If I > 1 Then S := S + #9;
      S := S + QResColName[I];
     End;
     CBAdd(S);
     For J := 1 To QResRowCount Do Begin
      S := '';
      For I := 1 To QResColCount Do Begin
       If I > 1 Then S := S + #9;
       If Length(S) + Length(QResRows[J, I]) < 255 Then S := S + QResRows[J, I];
      End;
      CBAdd(S);
     End;
    End
    Else If (QResSelRow >= 1) And (QResSelRow <= QResRowCount) And
            (QResSelCol >= 1) And (QResSelCol <= QResColCount) Then
     CBAdd(QResRows[QResSelRow, QResSelCol]);
   End;
  VIEW_NAV:
   Case CurObjType Of
    OBJ_TABLE : If (NavSelObj >= 1) And (NavSelObj <= DB.TblCount) Then CBAdd(DB.Tables[NavSelObj]^.Name);
    OBJ_QUERY : If (NavSelObj >= 1) And (NavSelObj <= DB.QryCount) Then
                 CBAdd(DB.Queries[NavSelObj]^.SQL + DB.Queries[NavSelObj]^.SQL2);
    OBJ_FORM  : If (NavSelObj >= 1) And (NavSelObj <= DB.FrmCount) Then CBAdd(DB.Forms[NavSelObj]^.Name);
    OBJ_REPORT: If (NavSelObj >= 1) And (NavSelObj <= DB.RptCount) Then CBAdd(DB.Reports[NavSelObj]^.Name);
   End;
 End;
 CopySelection := CBN > 0;
End;

Procedure ActionCopy;
Begin
 If CopySelection Then Begin
  CBCommit;
  If CBN > 1 Then StatusMsg := IntToStr(CBN) + ' lignes copi'#130'es dans le presse-papiers.'
  Else StatusMsg := 'Copi'#130' dans le presse-papiers.';
 End
 Else StatusMsg := 'Rien '#133' copier.';
 NeedStatRedraw := True;
End;

{ supprime tous les enregistrements de la table (Couper apres Ctrl+A) }
Procedure ClearTableRecords(TIdx: Integer);
Var T: PTable; J: Integer;
Begin
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 For J := 1 To T^.RecCount Do
  If T^.Records[J] <> Nil Then Begin
   FreeMem(T^.Records[J], SizeOf(TRecordData));
   T^.Records[J] := Nil;
  End;
 T^.RecCount := 0;
 CurRecIdx := 1;
 UndoClear;
 T^.Dirty := True; DB.Dirty := True;
End;

Procedure ActionCut;
Var T: PTable;
Begin
 If Not CopySelection Then Begin
  StatusMsg := 'Rien '#133' couper.'; NeedStatRedraw := True; Exit;
 End;
 CBCommit;
 If EditMode Then Begin
  EditBuf := ''; EditCaret := 0; NeedFullRedraw := True;
 End
 Else Case CurView Of
  VIEW_DSHEET, VIEW_FORM: Begin
   T := CurTable;
   If SelAll And (CurView = VIEW_DSHEET) Then Begin
    If PmBox('Couper', 'Les enregistrements copi'#130's vont '#136'tre supprim'#130's de la table. Continuer ?',
             MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then ClearTableRecords(CurTblIdx);
   End
   Else If T^.Fields[CurFldIdx].FType <> FT_AUTONUM Then
    SetCell(CurTblIdx, CurRecIdx, CurFldIdx, '');
  End;
  VIEW_QUERY:
   If QFocus = 0 Then Begin QSqlBuf := ''; QCaret := 0; QDirty := True; End;
 End;
 SelAll := False;
 StatusMsg := 'Coup'#130' dans le presse-papiers.';
 NeedFullRedraw := True;
End;

{ coupe une ligne aux tabulations }
Function SplitTabs(Const S: String; Var Cells: Array Of String): Integer;
Var I, N: Integer; Cur: String;
Begin
 N := 0; Cur := '';
 For I := 1 To Length(S) Do
  If S[I] = #9 Then Begin
   If N <= High(Cells) Then Cells[N] := Cur;
   Inc(N); Cur := '';
  End
  Else Cur := Cur + S[I];
 If N <= High(Cells) Then Cells[N] := Cur;
 SplitTabs := N + 1;
End;

{ colle des lignes (separees par des tabulations) comme nouveaux
  enregistrements a la fin de la table ; une ligne d'en-tete identique
  aux noms des champs est sautee. Retourne le nombre de lignes ajoutees }
Function PasteRecords(TIdx: Integer): Integer;
Var T: PTable; L, I, N, R, Added: Integer;
    Cells: Array[0..MAX_FIELDS - 1] Of String;
Begin
 PasteRecords := 0;
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 Added := 0;
 For L := 1 To CBN Do Begin
  If CBL[L] = '' Then Continue;
  If (L = 1) And (CBL[L] = HdrLine(T)) Then Continue;
  If T^.RecCount >= MAX_RECORDS Then Break;
  N := SplitTabs(CBL[L], Cells);
  R := NewRecord(TIdx);
  If R = 0 Then Break;
  For I := 1 To T^.FldCount Do Begin
   If T^.Fields[I].FType = FT_AUTONUM Then Begin
    T^.Records[R]^.Values[I] := IntToStr(T^.NextAutoNum);
    Inc(T^.NextAutoNum);
   End
   Else If I <= N Then T^.Records[R]^.Values[I] := Copy(Cells[I - 1], 1, VAL_LEN);
  End;
  Inc(Added);
 End;
 If Added > 0 Then Begin
  UndoClear;
  T^.Dirty := True; DB.Dirty := True;
 End;
 PasteRecords := Added;
End;

Procedure ActionPaste;
Var S: String; I, N: Integer; T: PTable;
Begin
 If Not CBFetch Then Begin
  StatusMsg := 'Le presse-papiers ne contient pas de texte.';
  NeedStatRedraw := True; Exit;
 End;
 S := CBL[1];
 For I := 1 To Length(S) Do If S[I] = #9 Then S[I] := ' ';
 If EditMode Then Begin
  For I := 1 To Length(S) Do EditInsertChar(S[I]);
  NeedFullRedraw := True; Exit;
 End;
 Case CurView Of
  VIEW_QUERY:
   If QFocus = 0 Then Begin
    For N := 1 To CBN Do Begin
     If N > 1 Then Begin QEditInsertChar(#13); QEditInsertChar(#10); End;
     For I := 1 To Length(CBL[N]) Do
      If CBL[N][I] = #9 Then QEditInsertChar(' ') Else QEditInsertChar(CBL[N][I]);
    End;
   End;
  VIEW_DSHEET, VIEW_FORM: Begin
   T := CurTable;
   If T = Nil Then Exit;
   If (CurView = VIEW_DSHEET) And ((CBN > 1) Or (Pos(#9, CBL[1]) > 0)) Then Begin
    N := PasteRecords(CurTblIdx);
    CurRecIdx := T^.RecCount;
    StatusMsg := IntToStr(N) + ' enregistrement(s) coll'#130'(s).';
   End
   Else If (CurFldIdx >= 1) And (CurFldIdx <= T^.FldCount) And
           (T^.Fields[CurFldIdx].FType <> FT_AUTONUM) Then Begin
    If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then ActionNewRec;
    SetCell(CurTblIdx, CurRecIdx, CurFldIdx, S);
    StatusMsg := 'Coll'#130'.';
   End;
  End;
 End;
 NeedFullRedraw := True;
End;

Procedure ActionSelectAll;
Begin
 If CurView = VIEW_QUERY Then QFocus := 1;
 If (CurView = VIEW_DSHEET) Or ((CurView = VIEW_QUERY) And (QResColCount > 0)) Then Begin
  If EditMode Then CommitEdit;
  SelAll := True;
  StatusMsg := 'Tout est s'#130'lectionn'#130' (Ctrl+C pour copier).';
 End
 Else StatusMsg := 'S'#130'lectionner tout : feuille de donn'#130'es ou r'#130'sultat de requ'#136'te.';
 NeedFullRedraw := True;
End;

{ --- recherche et remplacement --- }

Function ContainsCI(Const S, Sub: String): Boolean;
Begin
 ContainsCI := (Sub <> '') And (Pos(UpperStr(Sub), UpperStr(S)) > 0);
End;

{ cherche FindText apres la cellule courante (table active, resultat de
  requete ou liste des objets) ; True et deplacement si trouve }
Function DoFindNext: Boolean;
Var T: PTable; N, I, R, F, Total, Start: LongInt; Nm: String;
Begin
 DoFindNext := False;
 If FindText = '' Then Exit;
 If (CurView = VIEW_DSHEET) Or (CurView = VIEW_FORM) Then Begin
  T := CurTable;
  If (T = Nil) Or (T^.RecCount < 1) Or (T^.FldCount < 1) Then Exit;
  Total := LongInt(T^.RecCount) * T^.FldCount;
  Start := LongInt(CurRecIdx - 1) * T^.FldCount + (CurFldIdx - 1);
  If Start < 0 Then Start := 0;
  For N := 1 To Total Do Begin
   I := (Start + N) Mod Total;
   R := I Div T^.FldCount + 1; F := I Mod T^.FldCount + 1;
   If (T^.Records[R] <> Nil) And ContainsCI(T^.Records[R]^.Values[F], FindText) Then Begin
    CurRecIdx := R; CurFldIdx := F;
    DoFindNext := True; Exit;
   End;
  End;
 End
 Else If CurView = VIEW_QUERY Then Begin
  If (QResRowCount < 1) Or (QResColCount < 1) Then Exit;
  Total := LongInt(QResRowCount) * QResColCount;
  Start := LongInt(QResSelRow - 1) * QResColCount + (QResSelCol - 1);
  If Start < 0 Then Start := 0;
  For N := 1 To Total Do Begin
   I := (Start + N) Mod Total;
   R := I Div QResColCount + 1; F := I Mod QResColCount + 1;
   If ContainsCI(QResRows[R, F], FindText) Then Begin
    QResSelRow := R; QResSelCol := F; QFocus := 1;
    If QResSelRow <= QResScroll Then QResScroll := QResSelRow - 1;
    DoFindNext := True; Exit;
   End;
  End;
 End
 Else If CurView = VIEW_NAV Then Begin
  Total := NavObjCount(CurObjType);
  For N := 1 To Total Do Begin
   I := (NavSelObj - 1 + N) Mod Total + 1;
   Nm := NavObjName(CurObjType, I);
   If ContainsCI(Nm, FindText) Then Begin
    NavSelObj := I; DoFindNext := True; Exit;
   End;
  End;
 End;
End;

Procedure ActionFindNext;
Begin
 If FindText = '' Then Begin DoAction(ACT_FIND); Exit; End;
 If EditMode Then CommitEdit;
 If DoFindNext Then Begin
  EnsureDSheetVisible;
  StatusMsg := 'Trouv'#130' : ' + FindText;
 End
 Else MessageBox('Rechercher', 'Texte introuvable : ' + FindText);
 NeedFullRedraw := True;
End;

Procedure ActionFind;
Var S: String;
Begin
 S := FindText;
 If Not PmInput('Rechercher', 'Texte '#133' rechercher (F3 : suivant) :', S, 80) Then Exit;
 If S = '' Then Exit;
 FindText := S;
 ActionFindNext;
End;

{ remplace Fnd par Rep dans toutes les cellules de la table (sans tenir
  compte des majuscules) ; retourne le nombre de cellules changees }
Function ReplaceAllIn(TIdx: Integer; Const Fnd, Rep: String): Integer;
Var T: PTable; R, F, K, N: Integer; S, U, UF: String;
Begin
 ReplaceAllIn := 0;
 If (Fnd = '') Or (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If T = Nil Then Exit;
 N := 0;
 UF := UpperStr(Fnd);
 For R := 1 To T^.RecCount Do
  If T^.Records[R] <> Nil Then
   For F := 1 To T^.FldCount Do
    If T^.Fields[F].FType <> FT_AUTONUM Then Begin
     S := T^.Records[R]^.Values[F];
     U := UpperStr(S);
     If Pos(UF, U) > 0 Then Begin
      K := Pos(UF, U);
      While K > 0 Do Begin
       S := Copy(S, 1, K - 1) + Rep + Copy(S, K + Length(Fnd), 255);
       U := Copy(U, 1, K - 1) + UpperStr(Rep) + Copy(U, K + Length(Fnd), 255);
       { suite apres le texte remplace }
       If Pos(UF, Copy(U, K + Length(Rep), 255)) > 0 Then
        K := K + Length(Rep) + Pos(UF, Copy(U, K + Length(Rep), 255)) - 1
       Else K := 0;
      End;
      SetCell(TIdx, R, F, S);
      Inc(N);
     End;
    End;
 ReplaceAllIn := N;
End;

Procedure ActionReplace;
Var S, R: String; N: Integer;
Begin
 If (CurView <> VIEW_DSHEET) And (CurView <> VIEW_FORM) Then Begin
  MessageBox('Remplacer', 'Ouvrez d''abord une table (feuille de donn'#130'es ou formulaire).');
  Exit;
 End;
 If EditMode Then CommitEdit;
 S := FindText;
 If Not PmInput('Remplacer', 'Rechercher :', S, 80) Then Exit;
 If S = '' Then Exit;
 R := ReplText;
 If Not PmInput('Remplacer', 'Remplacer "' + S + '" par :', R, 80) Then Exit;
 FindText := S; ReplText := R;
 N := ReplaceAllIn(CurTblIdx, S, R);
 If N = 0 Then MessageBox('Remplacer', 'Texte introuvable : ' + S)
 Else StatusMsg := IntToStr(N) + ' cellule(s) modifi'#130'e(s) (Ctrl+Z pour annuler).';
 NeedFullRedraw := True;
End;

Procedure ActionGotoRec;
Var S: String; T: PTable; N: LongInt;
Begin
 T := CurTable;
 If ((CurView <> VIEW_DSHEET) And (CurView <> VIEW_FORM)) Or (T = Nil) Then Begin
  MessageBox('Atteindre', 'Ouvrez d''abord une table (feuille de donn'#130'es ou formulaire).');
  Exit;
 End;
 If EditMode Then CommitEdit;
 S := IntToStr(CurRecIdx);
 If Not PmInput('Atteindre', 'Num'#130'ro de l''enregistrement (1 '#133' ' + IntToStr(T^.RecCount) + ') :', S, 6) Then Exit;
 N := StrToIntDef(TrimStr(S), 0);
 If (N < 1) Or (N > T^.RecCount) Then Begin
  MessageBox('Atteindre', 'Num'#130'ro d''enregistrement invalide.'); Exit;
 End;
 CurRecIdx := N;
 EnsureDSheetVisible;
 NeedFullRedraw := True;
End;

{ --- tri, filtre --- }

{ trie les enregistrements de la table sur le champ F (tri stable par
  insertion, comparaison numerique ou texte comme ORDER BY) }
Procedure SortTable(TIdx, F: Integer; Desc: Boolean);
Var T: PTable; I, J, C: Integer; R: PRecord; K, N: LongInt; Fast: Boolean;
Begin
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 T := DB.Tables[TIdx];
 If (T = Nil) Or (F < 1) Or (F > T^.FldCount) Then Exit;
 { demande 331 : tri par fusion sur des cles calculees une fois quand le
   champ est homogene (voir SkSort), meme resultat que l'insertion }
 N := T^.RecCount;
 Fast := False;
 If (N >= 2) And SkAlloc Then Begin
  For K := 1 To N Do SkPut(K, T^.Records[K]^.Values[F]);
  Fast := SkReady(N, Desc);
 End;
 If Fast Then Begin
  SkSort(N);
  For K := 1 To N Do SkB^[K] := LongInt(T^.Records[K]);
  For K := 1 To N Do T^.Records[K] := PRecord(SkB^[SkA^[K]]);
 End
 Else
 For I := 2 To T^.RecCount Do Begin
  R := T^.Records[I];
  J := I - 1;
  While J >= 1 Do Begin
   C := SqlCompare(T^.Records[J]^.Values[F], R^.Values[F]);
   If Desc Then C := -C;
   If C <= 0 Then Break;
   T^.Records[J + 1] := T^.Records[J];
   Dec(J);
  End;
  T^.Records[J + 1] := R;
 End;
 UndoClear;
 T^.Dirty := True; DB.Dirty := True;
End;

Procedure SortQueryResult(Col: Integer; Desc: Boolean);
Var A, B, K, C: Integer; Tmp: TCellStr;
Begin
 If (Col < 1) Or (Col > QResColCount) Then Exit;
 { demande 331 : tri par fusion quand la colonne est homogene }
 If SkSortQRes(QResRowCount, QResColCount, Col, False, Desc) Then Exit;
 For A := 2 To QResRowCount Do
  For B := QResRowCount DownTo A Do Begin
   C := SqlCompare(QResRows[B - 1, Col], QResRows[B, Col]);
   If Desc Then C := -C;
   If C > 0 Then
    For K := 1 To QResColCount Do Begin
     Tmp := QResRows[B - 1, K]; QResRows[B - 1, K] := QResRows[B, K]; QResRows[B, K] := Tmp;
    End;
  End;
End;

Procedure ActionSort(Desc: Boolean);
Var T: PTable; S: String;
Begin
 If Desc Then S := 'd'#130'croissant' Else S := 'croissant';
 If CurView = VIEW_QUERY Then Begin
  If QResColCount = 0 Then Exit;
  If (QResSelCol < 1) Then QResSelCol := 1;
  SortQueryResult(QResSelCol, Desc);
  StatusMsg := 'R'#130'sultat tri'#130' (' + S + ') sur ' + QResColName[QResSelCol];
  NeedFullRedraw := True; Exit;
 End;
 T := CurTable;
 If ((CurView <> VIEW_DSHEET) And (CurView <> VIEW_FORM)) Or (T = Nil) Then Begin
  MessageBox('Trier', 'Ouvrez d''abord une table ; le tri se fait sur le champ courant.');
  Exit;
 End;
 If EditMode Then CommitEdit;
 If (CurFldIdx < 1) Or (CurFldIdx > T^.FldCount) Then Exit;
 SortTable(CurTblIdx, CurFldIdx, Desc);
 CurRecIdx := 1;
 StatusMsg := 'Tri ' + S + ' sur ' + T^.Fields[CurFldIdx].Name + '.';
 NeedFullRedraw := True;
End;

{ Filtre / Tri : condition WHERE sur la table courante, executee comme
  requete SQL (SELECT * FROM table WHERE condition ORDER BY champ) }
Procedure ActionFilter;
Var T: PTable; S: String;
Begin
 T := CurTable;
 If (T = Nil) Or ((CurView <> VIEW_DSHEET) And (CurView <> VIEW_FORM)) Then Begin
  MessageBox('Filtre', 'Ouvrez d''abord une table (feuille de donn'#130'es ou formulaire).');
  Exit;
 End;
 If EditMode Then CommitEdit;
 S := '';
 If (CurFldIdx >= 1) And (CurFldIdx <= T^.FldCount) Then
  S := T^.Fields[CurFldIdx].Name + ' LIKE ''%''';
 If Not PmInput('Filtre / Tri', 'Condition (ex. Prix > 10 AND Nom LIKE ''A%'') :', S, 180) Then Exit;
 S := TrimStr(S);
 QSqlBuf := 'SELECT * FROM ' + T^.Name;
 If S <> '' Then QSqlBuf := QSqlBuf + ' WHERE ' + S;
 If (CurFldIdx >= 1) And (CurFldIdx <= T^.FldCount) And
    (Length(QSqlBuf) + Length(T^.Fields[CurFldIdx].Name) < 240) Then
  QSqlBuf := QSqlBuf + ' ORDER BY ' + T^.Fields[CurFldIdx].Name;
 CurQryIdx := 0;
 QCaret := Length(QSqlBuf);
 QDirty := False;
 CurView := VIEW_QUERY;
 ExecSql(QSqlBuf);
 QFocus := 1; QResSelRow := 1; QResSelCol := 1; QResScroll := 0;
 NeedFullRedraw := True;
End;

{ --- Inserer -> Image : chemin d'un fichier image dans la cellule --- }
Procedure ActionInsPicture;
Var T: PTable; S: String;
Begin
 T := CurTable;
 If (T = Nil) Or ((CurView <> VIEW_DSHEET) And (CurView <> VIEW_FORM)) Or
    (CurFldIdx < 1) Or (CurFldIdx > T^.FldCount) Then Begin
  MessageBox('Image', 'Choisissez d''abord la cellule d''un champ Objet OLE, Binaire, Lien hypertexte ou Texte.');
  Exit;
 End;
 If Not (T^.Fields[CurFldIdx].FType In [FT_OLE, FT_BINARY, FT_HYPERLINK, FT_TEXT, FT_MEMO]) Then Begin
  MessageBox('Image', 'Le champ ' + T^.Fields[CurFldIdx].Name + ' n''accepte pas d''image (type ' +
   TypeName(T^.Fields[CurFldIdx].FType) + ').');
  Exit;
 End;
 If EditMode Then CommitEdit;
 S := '';
 If Not PmFileDlg('Ins'#130'rer une image', '*.BMP;*.PNG;*.JPG;*.GIF;*.ICO;*.PCX', S, False) Then Exit;
 If (CurRecIdx < 1) Or (CurRecIdx > T^.RecCount) Then ActionNewRec;
 SetCell(CurTblIdx, CurRecIdx, CurFldIdx, S);
 StatusMsg := 'Image li'#130'e : ' + S;
 NeedFullRedraw := True;
End;

{ --- menu Format --- }
Procedure ActionFont;
Begin
 MessageBox('Police', 'Acc'#138's affiche ses tables avec la police syst'#138'me de Presentation Manager '+
  '(caract'#138'res de 8 x 8 points). Utilisez Format -> Largeur de colonne et Hauteur de ligne pour la mise en page.');
End;

Procedure ActionCells;
Begin
 If PmBox('Cellules', 'Afficher le quadrillage des cellules ?', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
  DsGrid := True
 Else DsGrid := False;
 NeedFullRedraw := True;
End;

Procedure ActionRowHeight;
Var S: String; N: LongInt;
Begin
 S := IntToStr(DsRowH);
 If Not PmInput('Hauteur de ligne', 'Hauteur des lignes en points (12 '#133' 32) :', S, 3) Then Exit;
 N := StrToIntDef(TrimStr(S), 0);
 If (N < 12) Or (N > 32) Then Begin MessageBox('Hauteur de ligne', 'Valeur invalide (12 '#133' 32).'); Exit; End;
 DsRowH := N;
 NeedFullRedraw := True;
End;

Procedure ActionColWidth;
Var S: String; N: LongInt; T: PTable;
Begin
 T := CurTable;
 If (T = Nil) Or (CurView <> VIEW_DSHEET) Or (CurFldIdx < 1) Or (CurFldIdx > T^.FldCount) Then Begin
  MessageBox('Largeur de colonne', 'Ouvrez d''abord une table en feuille de donn'#130'es.'); Exit;
 End;
 S := IntToStr(DSheetColW[CurFldIdx] Div 8);
 If Not PmInput('Largeur de colonne', 'Largeur de ' + T^.Fields[CurFldIdx].Name + ' en caract'#138'res (3 '#133' 60) :', S, 3) Then Exit;
 N := StrToIntDef(TrimStr(S), 0);
 If (N < 3) Or (N > 60) Then Begin MessageBox('Largeur de colonne', 'Valeur invalide (3 '#133' 60).'); Exit; End;
 DSheetColW[CurFldIdx] := N * 8;
 NeedFullRedraw := True;
End;

{ --- Fichier -> Fermer --- }
Procedure ActionCloseDb;
Begin
 If Not ConfirmDiscardChanges Then Exit;
 If EditMode Then CancelEdit;
 FreeDatabase;
 InitDatabase;
 UndoClear;
 CurTblIdx := 0; CurFldIdx := 0; CurRecIdx := 0; CurFrmIdx := 0; CurRptIdx := 0; CurQryIdx := 0;
 CurView := VIEW_NAV;
 NavSelObj := 1;
 RelLayoutDone := False;
 StatusMsg := 'Base ferm'#130'e.';
 NeedFullRedraw := True;
End;

{ --- Executer SQL : une instruction saisie, resultat en mode Requete --- }
Procedure ActionRunSqlPrompt;
Var S: String;
Begin
 If CurView = VIEW_QUERY Then Begin ActionRunQuery; Exit; End;
 S := 'SELECT * FROM ';
 If CurTable <> Nil Then S := S + CurTable^.Name;
 If Not PmInput('Ex'#130'cuter SQL', 'Instruction SQL :', S, 250) Then Exit;
 If TrimStr(S) = '' Then Exit;
 If EditMode Then CommitEdit;
 CurQryIdx := 0;
 QSqlBuf := S; QCaret := Length(S); QDirty := False;
 CurView := VIEW_QUERY;
 ExecSql(QSqlBuf);
 QFocus := 1; QResSelRow := 1; QResSelCol := 1; QResScroll := 0;
 ComputeNavLayout;
 NeedFullRedraw := True;
End;

Procedure ActionReports;
Begin
 If EditMode Then CommitEdit;
 CurView := VIEW_NAV;
 CurObjType := OBJ_REPORT;
 NavSelObj := 1;
 StatusMsg := IntToStr(DB.RptCount) + ' '#130'tat(s) - Entr'#130'e pour ouvrir, Insertion -> Nouvel '#130'tat.';
 NeedFullRedraw := True;
End;

Procedure ActionDeleteCmd;
Begin
 Case CurView Of
  VIEW_NAV      : ActionDeleteObj;
  VIEW_DSHEET, VIEW_FORM:
   If EditMode Then EditDeleteChar
   Else If SelAll And (CurView = VIEW_DSHEET) Then Begin
    If PmBox('Supprimer', 'Supprimer tous les enregistrements de la table ?', MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then
     ClearTableRecords(CurTblIdx);
   End
   Else ActionDelRec;
  VIEW_DESIGN   : DesignDelField;
  VIEW_RELATIONS: ActionDelRelation;
  VIEW_QUERY    : If QFocus = 0 Then QEditDelete;
 End;
 SelAll := False;
 NeedFullRedraw := True;
End;

{ --- Aide (F1) : pages d'aide dans une boite de PM --- }
Procedure HelpPage(P, X, Y: Integer);
 Procedure L(Const S: String);
 Begin
  OutTextXY(X, Y, S); Y := Y + 13;
 End;
Begin
 SetColor(CLR_BLACK);
 Case P Of
  1: Begin
   L('Acc'#138's g'#138're une base de donn'#130'es relationnelle :');
   L('tables, requ'#136'tes SQL, formulaires, '#130'tats et relations.');
   L('');
   L('Fen'#136'tre Base de donn'#130'es (F11) : onglets Tables,');
   L('Requ'#136'tes, Formulaires, Etats ; Entr'#130'e ou double clic');
   L('ouvre l''objet choisi. Bouton Cr'#130'er / Insertion.');
   L('');
   L('Fichiers : .MDB (binaire OFFA), .SQL (script texte),');
   L('import et export .CSV, impression vers un fichier texte.');
   L('Exemples : C:\ACCES (COMMERCE.MDB, BIBLIO.MDB,');
   L('INVENT.SQL, ECOLE.SQL).');
  End;
  2: Begin
   L('Feuille de donn'#130'es :');
   L('  Fl'#138'ches, Tab   d'#130'placement     Entr'#130'e/F2  modifier');
   L('  Echap           annuler la saisie');
   L('  Ctrl++ / Ctrl+-  nouvel / supprimer enregistrement');
   L('  Maj+Entr'#130'e     valider l''enregistrement');
   L('  Ctrl+F, F3      rechercher, suivant   Ctrl+H remplacer');
   L('  F5              atteindre un enregistrement');
   L('  Ctrl+A          tout s'#130'lectionner (puis Ctrl+C)');
   L('  Ctrl+X/C/V      presse-papiers d''OS/2');
   L('  Ctrl+Z / Ctrl+Y annuler / r'#130'tablir');
   L('Mode Cr'#130'ation : Inser/Suppr champ, F4 type, F6 propri'#130't'#130's');
  End;
  3: Begin
   L('Mode Requ'#136'te (SQL) : F5 ex'#130'cute, F6 '#130'diteur/r'#130'sultat.');
   L('  SELECT [DISTINCT] cols|* FROM t [WHERE ...]');
   L('         [ORDER BY col [ASC|DESC]]');
   L('  INSERT INTO t [(cols)] VALUES (...)');
   L('  UPDATE t SET col=expr,... [WHERE ...]');
   L('  DELETE FROM t [WHERE ...]');
   L('  CREATE TABLE t (col TYPE [PRIMARY KEY],...)');
   L('  DROP TABLE t');
   L('Op'#130'rateurs : + - * / = <> < <= > >= AND OR NOT LIKE');
   L('LIKE : % et _ ; cha'#140'nes entre apostrophes.');
   L('Enregistrements -> Filtre / Tri : condition WHERE.');
  End;
 End;
End;

Procedure ActionHelp;
Var X1, Y1, X2, Y2, P: Integer; K: Char;
Begin
 X1 := 90; Y1 := 50; X2 := 550; Y2 := 340;
 P := 1;
 CatEnter;
 Repeat
  DlgFrame(X1, Y1, X2, Y2, 'Aide de Acc'#138's - page ' + IntToStr(P) + ' sur 3');
  HideMouse;
  FillBox(X1 + 3, Y1 + 18, X2 - 3, Y2 - 40, CLR_DLG_BG);
  HelpPage(P, X1 + 14, Y1 + 28);
  DlgBtn(X2 - 250, Y2 - 32, X2 - 180, Y2 - 12, '< Pr'#130'c.', False, False);
  DlgBtn(X2 - 170, Y2 - 32, X2 - 100, Y2 - 12, 'Suiv. >', False, False);
  DlgBtn(X2 - 90, Y2 - 32, X2 - 20, Y2 - 12, 'OK', False, True);
  ShowMouse;
  K := #255;
  Repeat
   UpdateMouse;
   If KeyPressed Then Begin
    K := ReadKey;
    If K = #0 Then Begin
     K := ReadKey;
     If (K = #77) Or (K = #81) Then K := 'S'
     Else If (K = #75) Or (K = #73) Then K := 'P'
     Else K := #255;
    End;
   End;
   If LeftPressed Then Begin
    If InRect(Mouse.X, Mouse.Y, X2 - 250, Y2 - 32, X2 - 180, Y2 - 12) Then K := 'P';
    If InRect(Mouse.X, Mouse.Y, X2 - 170, Y2 - 32, X2 - 100, Y2 - 12) Then K := 'S';
    If InRect(Mouse.X, Mouse.Y, X2 - 90, Y2 - 32, X2 - 20, Y2 - 12) Then K := #13;
   End;
   If TestMode Then K := #27;
  Until K <> #255;
  If (K = 'S') Or (K = ' ') Then Begin If P < 3 Then Inc(P); End
  Else If K = 'P' Then Begin If P > 1 Then Dec(P); End;
 Until (K = #13) Or (K = #27);
 CatLeave;
 NeedFullRedraw := True;
End;

Procedure DoAction(A: Integer);
Begin
 Case A Of
  ACT_QUIT:        ActionQuit;
  ACT_NEW:         ActionNewDb;
  ACT_OPEN:        ActionOpenDb;
  ACT_SAVE:        ActionSaveDb;
  ACT_SAVEAS:      ActionSaveDbAs;
  ACT_IMPORT_CSV:  ActionImportCsv;
  ACT_EXPORT_CSV:  ActionExportCsv;
  ACT_PRINT:       ActionPrint;
  ACT_HELP_ABOUT:  ActionAbout;
  ACT_HELP_TOPIC:  ActionHelp;
  ACT_VIEW_NAV:    ActionView(VIEW_NAV);
  ACT_VIEW_DSHEET: ActionView(VIEW_DSHEET);
  ACT_VIEW_DESIGN: ActionView(VIEW_DESIGN);
  ACT_VIEW_QUERY:  ActionView(VIEW_QUERY);
  ACT_SQL_VIEW:    ActionView(VIEW_QUERY);
  ACT_VIEW_FORM:   ActionView(VIEW_FORM);
  ACT_VIEW_REPORT: ActionView(VIEW_REPORT);
  ACT_OPEN_OBJ:    ActionOpenSelectedObj;
  ACT_FIRST_REC:   ActionFirstRec;
  ACT_PREV_REC:    ActionPrevRec;
  ACT_NEXT_REC:    ActionNextRec;
  ACT_LAST_REC:    ActionLastRec;
  ACT_INS_REC:     ActionInsRec;
  ACT_DEL_REC:     ActionDelRec;
  ACT_NEW_REC:     ActionNewRec;
  ACT_UNDO:        DoUndo;
  ACT_REDO:        DoRedo;
  ACT_NEW_TABLE:   ActionNewTable;
  ACT_DELETE_OBJ:  ActionDeleteObj;
  ACT_TABLE_ADDF:  If CurView = VIEW_DESIGN Then DesignAddField;
  ACT_TABLE_DELF:  If CurView = VIEW_DESIGN Then DesignDelField;
  ACT_TABLE_KEY:   If CurView = VIEW_DESIGN Then DesignTogglePK;
  ACT_NEW_QUERY:   ActionNewQuery;
  ACT_NEW_FORM:    ActionNewForm;
  ACT_NEW_REPORT:  ActionNewReport;
  ACT_REL_EDIT:    ActionRelEdit;
  ACT_NEW_RELATION: ActionNewRelation;
  ACT_DEL_RELATION: ActionDelRelation;
  ACT_RUN_QUERY:   ActionRunQuery;
  ACT_RUN_SQL:     ActionRunSqlPrompt;
  ACT_CLOSE:       ActionCloseDb;
  ACT_CUT:         ActionCut;
  ACT_COPY:        ActionCopy;
  ACT_PASTE:       ActionPaste;
  ACT_DELETE:      ActionDeleteCmd;
  ACT_FIND:        ActionFind;
  ACT_FIND_NEXT:   ActionFindNext;
  ACT_REPLACE:     ActionReplace;
  ACT_GOTO_REC:    ActionGotoRec;
  ACT_SELECTALL:   ActionSelectAll;
  ACT_RENAME_OBJ:  ActionRenameObj;
  ACT_DESIGN_OBJ:  Begin ActionOpenSelectedObj; If CurView = VIEW_DSHEET Then CurView := VIEW_DESIGN; End;
  ACT_SAVE_REC:    Begin
                    If EditMode Then CommitEdit;
                    StatusMsg := 'Enregistrement valid'#130'.'; NeedStatRedraw := True;
                   End;
  ACT_SORT_ASC:    ActionSort(False);
  ACT_SORT_DESC:   ActionSort(True);
  ACT_FILTER:      ActionFilter;
  ACT_INS_PIC:     ActionInsPicture;
  ACT_REPORTS:     ActionReports;
  ACT_FONT:        ActionFont;
  ACT_CELLS:       ActionCells;
  ACT_ROWH:        ActionRowHeight;
  ACT_COLW:        ActionColWidth;
 End;
 If (A <> ACT_SELECTALL) And (A <> ACT_COPY) Then SelAll := False;
End;

{ ====================================================================== }
{                       HOVERS / EVENTS                                  }
{ ====================================================================== }

{ OS/2 : la barre de menus est celle de PM ; seule la barre d'outils
  reagit au survol (bulle d'aide dans la barre d'etat, sans effacer le
  message d'etat comme le faisait l'original) }
Procedure UpdateHovers;
Var T, OldT: Integer;
Begin
 OldT := ToolHover;
 T := 0;
 If (Mouse.Y >= ToolY1) And (Mouse.Y <= ToolY2) And (MenuUp = 0) Then
  T := ToolAtXY(Mouse.X, Mouse.Y);
 ToolHover := T;
 If ToolHover <> OldT Then Begin
  NeedMenuRedraw := True; NeedStatRedraw := True;
 End;
End;

Procedure HandleDesignClick;
Var T: PTable; Row, Col, I, Y: Integer;
Begin
 T := CurTable; If T = Nil Then Exit;
 { Liste deroulante de type : prioritaire }
 If DesignTypeDrop Then Begin
  If InRect(Mouse.X, Mouse.Y, DesignTypeDropX, DesignTypeDropY,
            DesignTypeDropX + DesignColumnW(3) + 2, DesignTypeDropY + 15 * 14) Then Begin
   I := (Mouse.Y - DesignTypeDropY) Div 14 + 1;
   If (I >= 1) And (I <= 15) Then Begin
    DesignSetType(I);
    DesignTypeDrop := False;
   End;
  End
  Else DesignTypeDrop := False;
  NeedFullRedraw := True;
  Exit;
 End;
 { Clic dans la grille }
 If (Mouse.Y >= DesignBodyY) And (Mouse.Y < DesignGridY2) Then Begin
  Row := DesignTopRow + (Mouse.Y - DesignBodyY) Div 16 + 1;
  If Row < 1 Then Row := 1;
  If Row > T^.FldCount + 1 Then Exit;
  Col := 0;
  If Mouse.X < DesignColumnX(2) Then Col := 1
  Else If Mouse.X < DesignColumnX(3) Then Col := 2
  Else If Mouse.X < DesignColumnX(4) Then Col := 3
  Else Col := 4;
  If EditMode Then CommitDesignEdit;
  DesignFocus  := 0;
  DesignSelRow := Row;
  DesignSelCol := Col;
  NeedFullRedraw := True;
  If Col = 1 Then Begin
   If Row <= T^.FldCount Then DesignTogglePK;
   Exit;
  End;
  If Col = 3 Then Begin
   { Clic sur fleche combo ou double-clic ouvre la liste }
   If (Mouse.X >= DesignColumnX(3) + DesignColumnW(3) - 14) Or DoubleClicked Then Begin
    If Row <= T^.FldCount Then Begin
     DesignTypeDrop := True;
     DesignTypeDropSel := T^.Fields[Row].FType;
     NeedFullRedraw := True;
    End;
   End;
   Exit;
  End;
  If DoubleClicked Then BeginDesignEdit;
  Exit;
 End;
 { Clic dans le panneau de proprietes }
 If (Mouse.Y >= DesignPropY + 18) And (Mouse.Y < SCREEN_H - STAT_H - 1) Then Begin
  Y := DesignPropY + 18;
  For I := 1 To PROP_COUNT Do Begin
   If (Mouse.Y >= Y) And (Mouse.Y < Y + 12) Then Begin
    If EditMode Then CommitDesignEdit;
    DesignFocus   := 1;
    DesignPropSel := I;
    NeedFullRedraw := True;
    If DoubleClicked Then BeginDesignEdit;
    Exit;
   End;
   Y := Y + 12;
  End;
 End;
End;

Procedure HandleDSheetClick;
Var Fld, Row: Integer; OverSep: Boolean;
Begin
 { En-tete : drag de redimensionnement }
 If (Mouse.Y >= DSheetHdrY) And (Mouse.Y < DSheetHdrY + GRID_HDR_H) Then Begin
  Fld := FieldAtX(Mouse.X, OverSep);
  If OverSep And (Fld > 0) Then Begin
   DragCol    := Fld;
   DragStartX := Mouse.X;
   DragStartW := DSheetColW[Fld];
   { Boucle locale de drag }
   Repeat
    UpdateMouse;
    If LeftDown Then Begin
     DSheetColW[Fld] := DragStartW + (Mouse.X - DragStartX);
     If DSheetColW[Fld] < 20  Then DSheetColW[Fld] := 20;
     If DSheetColW[Fld] > 400 Then DSheetColW[Fld] := 400;
     NeedGridRedraw := True;
     Redraw;
    End;
    Delay(15);
   Until Not LeftDown;
   DragCol := 0;
   NeedGridRedraw := True;
   Exit;
  End;
  If Fld > 0 Then Begin
   If EditMode Then CommitEdit;
   CurFldIdx := Fld;
   NeedGridRedraw := True;
  End;
  Exit;
 End;
 { Corps : selection cellule }
 If (Mouse.Y >= DSheetBodyY) And (Mouse.Y < DSheetBodyY2) Then Begin
  Row := RowAtY(Mouse.Y);
  Fld := FieldAtX(Mouse.X, OverSep);
  If (Row >= 1) And (Row <= CurTable^.RecCount) And (Fld > 0) Then Begin
   If EditMode And ((Row <> CurRecIdx) Or (Fld <> CurFldIdx)) Then CommitEdit;
   CurRecIdx := Row;
   CurFldIdx := Fld;
   If DoubleClicked Then BeginEdit;
   NeedGridRedraw := True;
  End
  { OS/2 : clic sur la ligne * (Nouvel enregistrement) : ajoute un
    enregistrement, comme Ctrl++ (sans effet dans l'original) }
  Else If (Row = CurTable^.RecCount + 1) And (Fld > 0) Then Begin
   ActionNewRec;
   CurFldIdx := Fld;
   NeedGridRedraw := True;
  End;
 End;
End;

Procedure HandleMouseClick;
Var I, Idx: Integer;
Begin
 If SelAll And Not ((Mouse.Y >= ToolY1) And (Mouse.Y <= ToolY2)) Then Begin
  SelAll := False; NeedFullRedraw := True;
 End;
 { Barre d'outils : bouton enfonce jusqu'au relachement }
 If (Mouse.Y >= ToolY1) And (Mouse.Y <= ToolY2) Then Begin
  I := ToolAtXY(Mouse.X, Mouse.Y);
  If I > 0 Then Begin
   ToolHover := I; DrawToolbar;
   While LeftDown Do Begin UpdateMouse; Delay(10); End;
   ToolHover := ToolAtXY(Mouse.X, Mouse.Y);
   DrawToolbar;
   If ToolHover = I Then DoAction(Tools[I].Action);
   NeedMenuRedraw := True;
  End;
  Exit;
 End;
 { Navigation : panneau lateral }
 If CurView = VIEW_NAV Then Begin
  If InRect(Mouse.X, Mouse.Y, 0, NavTabY, 100, NavListY2) Then Begin
   If InRect(Mouse.X, Mouse.Y, 4, NavTabY + 32, 96, NavTabY + 44) Then
    ActionNavObjType(OBJ_TABLE);
   If InRect(Mouse.X, Mouse.Y, 4, NavTabY + 50, 96, NavTabY + 62) Then
    ActionNavObjType(OBJ_QUERY);
   If InRect(Mouse.X, Mouse.Y, 4, NavTabY + 68, 96, NavTabY + 80) Then
    ActionNavObjType(OBJ_FORM);
   If InRect(Mouse.X, Mouse.Y, 4, NavTabY + 86, 96, NavTabY + 98) Then
    ActionNavObjType(OBJ_REPORT);
   Exit;
  End;
  { Onglets en haut }
  For I := 1 To 4 Do
   If InRect(Mouse.X, Mouse.Y,
             NavTabBoxes[I].X1, NavTabBoxes[I].Y1,
             NavTabBoxes[I].X2, NavTabBoxes[I].Y2) Then Begin
    Case I Of
     1: ActionNavObjType(OBJ_TABLE);
     2: ActionNavObjType(OBJ_QUERY);
     3: ActionNavObjType(OBJ_FORM);
     4: ActionNavObjType(OBJ_REPORT);
    End;
    Exit;
   End;
  { OS/2 : boutons Ouvrir, Creer, Supprimer (sans effet dans l'original) }
  If InRect(Mouse.X, Mouse.Y, SCREEN_W - 4 - 254, NavListY1 + 4, SCREEN_W - 4 - 190, NavListY1 + 22) Then Begin
   ActionOpenSelectedObj; Exit;
  End;
  If InRect(Mouse.X, Mouse.Y, SCREEN_W - 4 - 186, NavListY1 + 4, SCREEN_W - 4 - 122, NavListY1 + 22) Then Begin
   Case CurObjType Of
    OBJ_TABLE : DoAction(ACT_NEW_TABLE);
    OBJ_QUERY : DoAction(ACT_NEW_QUERY);
    OBJ_FORM  : DoAction(ACT_NEW_FORM);
    OBJ_REPORT: DoAction(ACT_NEW_REPORT);
   End;
   Exit;
  End;
  If InRect(Mouse.X, Mouse.Y, SCREEN_W - 4 - 118, NavListY1 + 4, SCREEN_W - 4 - 30, NavListY1 + 22) Then Begin
   ActionDeleteObj; Exit;
  End;
  { Liste }
  If InRect(Mouse.X, Mouse.Y, 102, NavListY1 + 32, SCREEN_W - 4, NavListY2) Then Begin
   Idx := (Mouse.Y - (NavListY1 + 32)) Div 22 + 1 + NavScroll;
   If (Idx >= 1) And (Idx <= NavObjCount(CurObjType)) Then Begin
    NavSelObj := Idx;
    NeedNavRedraw := True;
    If DoubleClicked Then ActionOpenSelectedObj;
   End;
   Exit;
  End;
 End;
 { Feuille de donnees : navigation enregistrements }
 If CurView = VIEW_DSHEET Then Begin
  If InRect(Mouse.X, Mouse.Y, 120, SCREEN_H - STAT_H - NAV_H, 139,
            SCREEN_H - STAT_H - 2) Then Begin ActionFirstRec; Exit; End;
  If InRect(Mouse.X, Mouse.Y, 140, SCREEN_H - STAT_H - NAV_H, 159,
            SCREEN_H - STAT_H - 2) Then Begin ActionPrevRec;  Exit; End;
  If InRect(Mouse.X, Mouse.Y, 250, SCREEN_H - STAT_H - NAV_H, 269,
            SCREEN_H - STAT_H - 2) Then Begin ActionNextRec;  Exit; End;
  If InRect(Mouse.X, Mouse.Y, 270, SCREEN_H - STAT_H - NAV_H, 289,
            SCREEN_H - STAT_H - 2) Then Begin ActionLastRec;  Exit; End;
  If InRect(Mouse.X, Mouse.Y, 296, SCREEN_H - STAT_H - NAV_H, 315,
            SCREEN_H - STAT_H - 2) Then Begin ActionInsRec;   Exit; End;
  If InRect(Mouse.X, Mouse.Y, 320, SCREEN_H - STAT_H - NAV_H, 339,
            SCREEN_H - STAT_H - 2) Then Begin ActionDelRec;   Exit; End;
  HandleDSheetClick;
 End;
 { Mode Creation }
 If CurView = VIEW_DESIGN Then HandleDesignClick;
 If CurView = VIEW_QUERY  Then HandleQueryClick;
 If CurView = VIEW_FORM   Then HandleFormClick;
 If CurView = VIEW_REPORT Then HandleReportClick;
 If CurView = VIEW_RELATIONS Then HandleRelationsClick;
End;

{ OS/2 : deplacement du curseur de l'editeur SQL par ligne (l'original
  n'avait que gauche/droite ; Debut/Fin allaient au debut/fin du texte) }
Function QLineStart(P: Integer): Integer;
Begin
 While (P > 0) And (QSqlBuf[P] <> #10) And (QSqlBuf[P] <> #13) Do Dec(P);
 QLineStart := P;
End;

Function QLineEnd(P: Integer): Integer;
Begin
 While (P < Length(QSqlBuf)) And (QSqlBuf[P + 1] <> #13) And (QSqlBuf[P + 1] <> #10) Do Inc(P);
 QLineEnd := P;
End;

Procedure QCaretLine(D: Integer);
Var LS, Col, P: Integer;
Begin
 LS := QLineStart(QCaret);
 Col := QCaret - LS;
 If D < 0 Then Begin
  If LS = 0 Then Exit;
  P := LS - 1;                                  { fin de la ligne precedente }
  If (P > 0) And (QSqlBuf[P + 1] = #10) And (QSqlBuf[P] = #13) Then Dec(P);
  LS := QLineStart(P);
 End Else Begin
  P := QLineEnd(QCaret);
  If P >= Length(QSqlBuf) Then Exit;
  Inc(P);
  If (P < Length(QSqlBuf)) And (QSqlBuf[P] = #13) And (QSqlBuf[P + 1] = #10) Then Inc(P);
  LS := P;
 End;
 P := QLineEnd(LS);
 If LS + Col < P Then QCaret := LS + Col Else QCaret := P;
End;

Procedure HandleKey(K, K2: Char);
Var T: PTable; F0: Integer;
Begin
 { ===== RACCOURCIS GLOBAUX (toutes vues) ===== }
 If K = #0 Then Begin
  Case K2 Of
   #107: Begin DoAction(ACT_QUIT); Exit; End;  { Alt+F4 }
   #45 : Begin DoAction(ACT_QUIT); Exit; End;  { Alt+X  }
  End;
 End;
 { ===== OS/2 : raccourcis des menus de PM (toutes vues) ===== }
 If Not ((K = #1) Or (K = #3) Or (K = #24)) Then
  If SelAll Then Begin SelAll := False; NeedFullRedraw := True; End;
 If K = #0 Then
  Case K2 Of
   #200: Begin DoAction(ACT_NEW_REC); NeedFullRedraw := True; Exit; End;   { Ctrl++ }
   #201: Begin DoAction(ACT_DEL_REC); NeedFullRedraw := True; Exit; End;   { Ctrl+- }
   #202: Begin DoAction(ACT_SAVE_REC); NeedFullRedraw := True; Exit; End;  { Maj+Entree }
   #203: Begin DoAction(ACT_REPLACE); Exit; End;                           { Ctrl+H }
   #61 : Begin DoAction(ACT_FIND_NEXT); Exit; End;                         { F3 }
   #134: Begin DoAction(ACT_SAVEAS); Exit; End;                            { F12 }
   #63 : If (CurView = VIEW_DSHEET) Or (CurView = VIEW_FORM) Then Begin   { F5 }
          DoAction(ACT_GOTO_REC); Exit;
         End;
  End;
 If (K >= #1) And (K <= #26) And (K <> #8) And (K <> #9) And (K <> #13) Then
  Case K Of
   #1 : Begin DoAction(ACT_SELECTALL); Exit; End;   { Ctrl+A }
   #3 : Begin DoAction(ACT_COPY); Exit; End;        { Ctrl+C }
   #24: Begin DoAction(ACT_CUT); Exit; End;         { Ctrl+X }
   #22: Begin DoAction(ACT_PASTE); Exit; End;       { Ctrl+V }
   #14, #15, #19, #16, #26, #25, #6: Begin
    If EditMode Then Begin
     If CurView = VIEW_DESIGN Then CommitDesignEdit Else CommitEdit;
    End;
    Case K Of
     #14: DoAction(ACT_NEW);     { Ctrl+N }
     #15: DoAction(ACT_OPEN);    { Ctrl+O }
     #19: DoAction(ACT_SAVE);    { Ctrl+S }
     #16: DoAction(ACT_PRINT);   { Ctrl+P }
     #26: DoAction(ACT_UNDO);    { Ctrl+Z }
     #25: DoAction(ACT_REDO);    { Ctrl+Y }
     #6 : DoAction(ACT_FIND);    { Ctrl+F }
    End;
    NeedFullRedraw := True;
    Exit;
   End;
  End;
 { ===== MODE RELATIONS ===== }
 If CurView = VIEW_RELATIONS Then Begin
  If K = #0 Then Begin
   Case K2 Of
    #59 : Begin DoAction(ACT_HELP_TOPIC); Exit; End;                  { F1 }
    #133: Begin CurView := VIEW_NAV; NeedFullRedraw := True; Exit; End; { F11 }
    #82 : Begin ActionNewRelation; Exit; End;                         { Ins }
    #83 : Begin ActionDelRelation; Exit; End;                         { Del }
    #15 : Begin                                                      { Shift+Tab }
           If DB.RelCount > 0 Then Begin
            If RelSelIdx <= 1 Then RelSelIdx := DB.RelCount
            Else Dec(RelSelIdx);
            NeedFullRedraw := True;
           End; Exit;
          End;
   End;
   Exit;
  End;
  If K = #9 Then Begin   { Tab : cycle selection }
   If DB.RelCount > 0 Then Begin
    If RelSelIdx >= DB.RelCount Then RelSelIdx := 1
    Else Inc(RelSelIdx);
    NeedFullRedraw := True;
   End;
   Exit;
  End;
  If K = #27 Then Begin CurView := VIEW_NAV; NeedFullRedraw := True; Exit; End;
  Exit;
 End;
 { ===== MODE ETAT ===== }
 If CurView = VIEW_REPORT Then Begin
  If K = #0 Then Begin
   Case K2 Of
    #59 : Begin DoAction(ACT_HELP_TOPIC); Exit; End;               { F1 }
    #133: Begin CurView := VIEW_NAV; NeedFullRedraw := True; Exit; End; { F11 }
    #73 : Begin ActionRptPrev;  Exit; End;                         { PgUp }
    #81 : Begin ActionRptNext;  Exit; End;                         { PgDn }
    #71 : Begin ActionRptFirst; Exit; End;                         { Home }
    #79 : Begin ActionRptLast;  Exit; End;                         { End }
    #75 : Begin ActionRptPrev;  Exit; End;                         { Left }
    #77 : Begin ActionRptNext;  Exit; End;                         { Right }
    #119: Begin ActionRptFirst; Exit; End;                         { Ctrl+Home }
    #117: Begin ActionRptLast;  Exit; End;                         { Ctrl+End }
   End;
   Exit;
  End;
  If K = #27 Then Begin
   CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
  End;
  Exit;
 End;
 { ===== MODE FORMULAIRE ===== }
 If CurView = VIEW_FORM Then Begin
  T := Nil;
  If (CurTblIdx >= 1) And (CurTblIdx <= DB.TblCount) Then T := DB.Tables[CurTblIdx];
  If K = #0 Then Begin
   Case K2 Of
    #59: Begin DoAction(ACT_HELP_TOPIC); Exit; End;                { F1 }
    #133: Begin                                                    { F11 }
     If EditMode Then CommitEdit;
     CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
    End;
    #72, #15: Begin                                                { Up, Maj+Tab }
     If EditMode Then CommitEdit;
     If (T <> Nil) And (CurFldIdx > 1) Then Begin Dec(CurFldIdx); NeedFullRedraw := True; End;
     Exit;
    End;
    #80: Begin                                                     { Down }
     If EditMode Then CommitEdit;
     If (T <> Nil) And (CurFldIdx < T^.FldCount) Then Begin Inc(CurFldIdx); NeedFullRedraw := True; End;
     Exit;
    End;
    #73: Begin                                                     { PgUp = prev rec }
     If EditMode Then CommitEdit;
     ActionPrevRec; NeedFullRedraw := True; Exit;
    End;
    #81: Begin                                                     { PgDn = next rec }
     If EditMode Then CommitEdit;
     ActionNextRec; NeedFullRedraw := True; Exit;
    End;
    #71: Begin                                                     { Home }
     If EditMode Then Begin EditCaret := 0; NeedFullRedraw := True; End
     Else Begin
      If T <> Nil Then CurFldIdx := 1;
      NeedFullRedraw := True;
     End;
     Exit;
    End;
    #79: Begin                                                     { End }
     If EditMode Then Begin EditCaret := Length(EditBuf); NeedFullRedraw := True; End
     Else Begin
      If T <> Nil Then CurFldIdx := T^.FldCount;
      NeedFullRedraw := True;
     End;
     Exit;
    End;
    #75: Begin                                                     { Left }
     If EditMode Then Begin
      If EditCaret > 0 Then Dec(EditCaret); NeedFullRedraw := True;
     End;
     Exit;
    End;
    #77: Begin                                                     { Right }
     If EditMode Then Begin
      If EditCaret < Length(EditBuf) Then Inc(EditCaret); NeedFullRedraw := True;
     End;
     Exit;
    End;
    #83: Begin                                                     { Delete }
     If EditMode Then Begin EditDeleteChar; NeedFullRedraw := True; End;
     Exit;
    End;
    #119: Begin ActionFirstRec; NeedFullRedraw := True; Exit; End; { Ctrl+Home }
    #117: Begin ActionLastRec;  NeedFullRedraw := True; Exit; End; { Ctrl+End }
   End;
   Exit;
  End;
  If K = #27 Then Begin
   If EditMode Then Begin CancelEdit; NeedFullRedraw := True; Exit; End;
   CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
  End;
  If K = #13 Then Begin                                            { Enter }
   If EditMode Then Begin CommitEdit; NeedFullRedraw := True; End
   Else Begin
    If T <> Nil Then Begin
     If (CurRecIdx >= 1) And (CurRecIdx <= T^.RecCount) And
        (CurFldIdx >= 1) And (CurFldIdx <= T^.FldCount) Then Begin
      If T^.Fields[CurFldIdx].FType = FT_BOOL Then Begin
       Begin
        If (T^.Records[CurRecIdx]^.Values[CurFldIdx] = 'T') Or
           (T^.Records[CurRecIdx]^.Values[CurFldIdx] = '1') Or
           (T^.Records[CurRecIdx]^.Values[CurFldIdx] = 'Oui') Then
         T^.Records[CurRecIdx]^.Values[CurFldIdx] := 'F'
        Else
         T^.Records[CurRecIdx]^.Values[CurFldIdx] := 'T';
        T^.Dirty := True; DB.Dirty := True;
       End;
      End
      Else If T^.Fields[CurFldIdx].FType <> FT_AUTONUM Then BeginEdit;
     End;
    End;
    NeedFullRedraw := True;
   End;
   Exit;
  End;
  If K = #9 Then Begin                                             { Tab }
   If EditMode Then CommitEdit;
   If T <> Nil Then Begin
    Inc(CurFldIdx);
    If CurFldIdx > T^.FldCount Then CurFldIdx := 1;
   End;
   NeedFullRedraw := True; Exit;
  End;
  If K = #8 Then Begin                                             { Backspace }
   If EditMode Then Begin EditBackspace; NeedFullRedraw := True; End;
   Exit;
  End;
  If (K >= ' ') And (K <= #126) And (T <> Nil) Then Begin
   If (CurRecIdx >= 1) And (CurRecIdx <= T^.RecCount) And
      (CurFldIdx >= 1) And (CurFldIdx <= T^.FldCount) And
      (T^.Fields[CurFldIdx].FType <> FT_AUTONUM) And
      (T^.Fields[CurFldIdx].FType <> FT_BOOL) Then Begin
    If Not EditMode Then Begin
     EditBuf := ''; EditCaret := 0; EditMode := True;
    End;
    EditInsertChar(K);
    NeedFullRedraw := True;
   End;
   Exit;
  End;
  Exit;
 End;
 { ===== MODE REQUETE ===== }
 If CurView = VIEW_QUERY Then Begin
  If K = #0 Then Begin
   Case K2 Of
    #63: Begin ActionRunQuery; Exit; End;                          { F5 }
    #64: Begin QFocus := 1 - QFocus; NeedFullRedraw := True; Exit; End; { F6 }
    #59: Begin DoAction(ACT_HELP_TOPIC); Exit; End;                { F1 }
    #133: Begin                                                    { F11 }
     If QDirty Then SaveQuerySql;
     CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
    End;
   End;
   If QFocus = 0 Then Begin
    Case K2 Of
     #75: Begin If QCaret > 0 Then Dec(QCaret); NeedFullRedraw := True; End;
     #77: Begin If QCaret < Length(QSqlBuf) Then Inc(QCaret); NeedFullRedraw := True; End;
     #71: Begin QCaret := QLineStart(QCaret); NeedFullRedraw := True; End;
     #79: Begin QCaret := QLineEnd(QCaret); NeedFullRedraw := True; End;
     #119: Begin QCaret := 0; NeedFullRedraw := True; End;         { Ctrl+Home }
     #117: Begin QCaret := Length(QSqlBuf); NeedFullRedraw := True; End; { Ctrl+End }
     #72: Begin QCaretLine(-1); NeedFullRedraw := True; End;       { Up }
     #80: Begin QCaretLine(1); NeedFullRedraw := True; End;        { Down }
     #83: QEditDelete;                                             { Delete }
    End;
   End
   Else Begin
    Case K2 Of
     #72: If QResSelRow > 1 Then Begin Dec(QResSelRow); NeedFullRedraw := True; End;
     #80: If QResSelRow < QResRowCount Then Begin Inc(QResSelRow); NeedFullRedraw := True; End;
     #75: If QResSelCol > 1 Then Begin Dec(QResSelCol); NeedFullRedraw := True; End;
     #77: If QResSelCol < QResColCount Then Begin Inc(QResSelCol); NeedFullRedraw := True; End;
     #71: Begin QResSelRow := 1; QResScroll := 0; NeedFullRedraw := True; End;
     #79: Begin QResSelRow := QResRowCount; NeedFullRedraw := True; End;
     #73: Begin Dec(QResSelRow, 10); If QResSelRow < 1 Then QResSelRow := 1; NeedFullRedraw := True; End;
     #81: Begin Inc(QResSelRow, 10); If QResSelRow > QResRowCount Then QResSelRow := QResRowCount; NeedFullRedraw := True; End;
    End;
   End;
   Exit;
  End;
  If QFocus = 0 Then Begin
   If K = #27 Then Begin
    If QDirty Then SaveQuerySql;
    CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
   End;
   If K = #13 Then Begin QEditInsertChar(#13); QEditInsertChar(#10); Exit; End;
   If K = #8  Then Begin QEditBackspace; Exit; End;
   If K = #9  Then Begin QEditInsertChar(' '); QEditInsertChar(' '); Exit; End;
   If (K >= ' ') And (K <> #127) Then Begin QEditInsertChar(K); Exit; End;
  End
  Else Begin
   { OS/2 : Echap revient aussi a la fenetre Base de donnees depuis le
     resultat (l'original repassait d'abord a l'editeur, deja fait par F6) }
   If K = #27 Then Begin
    If QDirty Then SaveQuerySql;
    QFocus := 0; CurView := VIEW_NAV; NeedFullRedraw := True; Exit;
   End;
  End;
  Exit;
 End;
 { ===== MODE CREATION : liste deroulante de type ===== }
 If (CurView = VIEW_DESIGN) And DesignTypeDrop Then Begin
  If K = #27 Then Begin DesignTypeDrop := False; NeedFullRedraw := True; Exit; End;
  If K = #13 Then Begin
   DesignSetType(DesignTypeDropSel);
   DesignTypeDrop := False;
   NeedFullRedraw := True; Exit;
  End;
  If K = #0 Then Begin
   Case K2 Of
    #72: If DesignTypeDropSel > 1  Then Dec(DesignTypeDropSel);  { Up   }
    #80: If DesignTypeDropSel < 15 Then Inc(DesignTypeDropSel);  { Down }
    #71: DesignTypeDropSel := 1;                                  { Home }
    #79: DesignTypeDropSel := 15;                                 { End  }
   End;
   NeedFullRedraw := True;
  End;
  Exit;
 End;
 { ===== MODE CREATION : edition cellule en cours ===== }
 If EditMode And (CurView = VIEW_DESIGN) Then Begin
  If K = #27 Then Begin CancelDesignEdit; Exit; End;
  If K = #13 Then Begin CommitDesignEdit; Exit; End;
  If K = #9  Then Begin
   CommitDesignEdit;
   T := CurTable;
   If T <> Nil Then Begin
    If DesignFocus = 0 Then Begin
     If DesignSelCol = 2 Then DesignSelCol := 3
     Else If DesignSelCol = 3 Then DesignSelCol := 4
     Else Begin
      DesignSelCol := 2;
      If DesignSelRow <= T^.FldCount Then Inc(DesignSelRow);
     End;
    End
    Else Begin
     If DesignPropSel < PROP_COUNT Then Inc(DesignPropSel)
     Else DesignPropSel := 1;
    End;
   End;
   NeedFullRedraw := True; Exit;
  End;
  If K = #8 Then Begin EditBackspace; Exit; End;
  If K = #0 Then Begin
   Case K2 Of
    #75: Begin If EditCaret > 0 Then Dec(EditCaret); NeedFullRedraw := True; End;
    #77: Begin If EditCaret < Length(EditBuf) Then Inc(EditCaret); NeedFullRedraw := True; End;
    #71: Begin EditCaret := 0; NeedFullRedraw := True; End;
    #79: Begin EditCaret := Length(EditBuf); NeedFullRedraw := True; End;
    #83: EditDeleteChar;
    #59: DoAction(ACT_HELP_TOPIC);
   End;
   Exit;
  End;
  If (K >= ' ') And (K <= #126) Then Begin EditInsertChar(K); Exit; End;
  Exit;
 End;
 { ===== MODE CREATION : navigation ===== }
 If (CurView = VIEW_DESIGN) And (Not EditMode) Then Begin
  T := CurTable;
  If K = #0 Then Begin
   Case K2 Of
    #59: Begin DoAction(ACT_HELP_TOPIC); Exit; End;
    #60: Begin BeginDesignEdit; Exit; End;                        { F2 }
    #62: Begin                                                    { F4 : combo type }
     { OS/2 : F4 depuis n'importe quelle colonne (l'original exigeait
       d'etre deja dans la colonne Type de donnees) }
     If (DesignFocus = 0) And (T <> Nil) Then
      If DesignSelRow <= T^.FldCount Then Begin
       DesignSelCol := 3;
       DesignTypeDrop := True;
       DesignTypeDropSel := T^.Fields[DesignSelRow].FType;
       NeedFullRedraw := True;
      End;
     Exit;
    End;
    #64: Begin                                                    { F6 : basculer focus }
     DesignFocus := 1 - DesignFocus;
     NeedFullRedraw := True; Exit;
    End;
    #72: Begin                                                    { Up }
     If DesignFocus = 0 Then Begin If DesignSelRow > 1 Then Dec(DesignSelRow); End
     Else If DesignPropSel > 1 Then Dec(DesignPropSel);
     NeedFullRedraw := True; Exit;
    End;
    #80: Begin                                                    { Down }
     If DesignFocus = 0 Then Begin
      If T <> Nil Then If DesignSelRow < T^.FldCount + 1 Then Inc(DesignSelRow);
     End
     Else If DesignPropSel < PROP_COUNT Then Inc(DesignPropSel);
     NeedFullRedraw := True; Exit;
    End;
    #75: Begin                                                    { Left }
     If DesignFocus = 0 Then If DesignSelCol > 1 Then Dec(DesignSelCol);
     NeedFullRedraw := True; Exit;
    End;
    #77: Begin                                                    { Right }
     If DesignFocus = 0 Then If DesignSelCol < 4 Then Inc(DesignSelCol);
     NeedFullRedraw := True; Exit;
    End;
    #71: Begin                                                    { Home }
     If DesignFocus = 0 Then Begin DesignSelCol := 2; DesignSelRow := 1; End
     Else DesignPropSel := 1;
     NeedFullRedraw := True; Exit;
    End;
    #79: Begin                                                    { End }
     If DesignFocus = 0 Then Begin
      DesignSelCol := 4;
      If T <> Nil Then DesignSelRow := T^.FldCount;
     End
     Else DesignPropSel := PROP_COUNT;
     NeedFullRedraw := True; Exit;
    End;
    #82: Begin DesignAddField; Exit; End;                         { Insert }
    #83: Begin DesignDelField; Exit; End;                         { Delete }
    #133: DoAction(ACT_VIEW_NAV);
    #68: ActionQuit;
   End;
   Exit;
  End;
  If K = #13 Then Begin BeginDesignEdit; Exit; End;
  If K = #9 Then Begin
   If DesignFocus = 0 Then Begin
    If DesignSelCol < 4 Then Inc(DesignSelCol)
    Else Begin DesignSelCol := 2; If T <> Nil Then If DesignSelRow <= T^.FldCount Then Inc(DesignSelRow); End;
   End
   Else If DesignPropSel < PROP_COUNT Then Inc(DesignPropSel)
   Else DesignPropSel := 1;
   NeedFullRedraw := True; Exit;
  End;
  If K = #27 Then Begin CurView := VIEW_NAV; NeedFullRedraw := True; Exit; End;
  If (K >= ' ') And (K <= #126) Then Begin
   BeginDesignEdit;
   If EditMode Then Begin EditBuf := ''; EditCaret := 0; EditInsertChar(K); End;
   Exit;
  End;
  { Ctrl combos partages plus bas }
 End;
 { ===== EDITION CELLULE EN COURS ===== }
 If EditMode And (CurView = VIEW_DSHEET) Then Begin
  If K = #27 Then Begin CancelEdit; Exit; End;
  If K = #13 Then Begin
   CommitEdit;
   T := CurTable;
   If T <> Nil Then
    If CurRecIdx < T^.RecCount Then Inc(CurRecIdx);
   NeedGridRedraw := True; Exit;
  End;
  If K = #9 Then Begin                       { Tab }
   CommitEdit;
   T := CurTable;
   If T <> Nil Then Begin
    If CurFldIdx < T^.FldCount Then Inc(CurFldIdx)
    Else Begin
     CurFldIdx := 1;
     If CurRecIdx < T^.RecCount Then Inc(CurRecIdx);
    End;
   End;
   NeedGridRedraw := True; Exit;
  End;
  If K = #8 Then Begin EditBackspace; Exit; End;
  If K = #0 Then Begin
   Case K2 Of
    #75: Begin If EditCaret > 0 Then Dec(EditCaret); NeedGridRedraw := True; End;     { Left  }
    #77: Begin If EditCaret < Length(EditBuf) Then Inc(EditCaret); NeedGridRedraw := True; End; { Right }
    #71: Begin EditCaret := 0; NeedGridRedraw := True; End;                            { Home  }
    #79: Begin EditCaret := Length(EditBuf); NeedGridRedraw := True; End;             { End   }
    #83: EditDeleteChar;                                                               { Del   }
    #59: DoAction(ACT_HELP_TOPIC);
   End;
   Exit;
  End;
  If (K >= ' ') And (K <= #126) Then Begin EditInsertChar(K); Exit; End;
  Exit;
 End;
 { ===== HORS EDITION ===== }
 If K = #27 Then Begin
  If CurView <> VIEW_NAV Then Begin
   CurView := VIEW_NAV; NeedFullRedraw := True;
  End;
  Exit;
 End;
 { OS/2 : fenetre Base de donnees au clavier (absent de l'original) :
   fleches haut/bas, Debut, Fin, PgPr, PgSv dans la liste ; fleches
   gauche/droite pour changer d'onglet ; Suppr supprime l'objet }
 If (CurView = VIEW_NAV) And (K = #0) And
    ((K2 = #72) Or (K2 = #80) Or (K2 = #71) Or (K2 = #79) Or (K2 = #73) Or
     (K2 = #81) Or (K2 = #75) Or (K2 = #77) Or (K2 = #83)) Then Begin
  F0 := NavObjCount(CurObjType);
  Case K2 Of
   #72: If NavSelObj > 1 Then Dec(NavSelObj);
   #80: If NavSelObj < F0 Then Inc(NavSelObj);
   #71: NavSelObj := 1;
   #79: NavSelObj := F0;
   #73: NavSelObj := NavSelObj - 10;
   #81: NavSelObj := NavSelObj + 10;
   #75: If CurObjType > OBJ_TABLE Then ActionNavObjType(CurObjType - 1);
   #77: If CurObjType < OBJ_REPORT Then ActionNavObjType(CurObjType + 1);
   #83: Begin ActionDeleteObj; NeedFullRedraw := True; Exit; End;
  End;
  F0 := NavObjCount(CurObjType);
  If NavSelObj > F0 Then NavSelObj := F0;
  If NavSelObj < 1 Then NavSelObj := 1;
  If NavSelObj <= NavScroll Then NavScroll := NavSelObj - 1;
  If NavSelObj > NavScroll + 12 Then NavScroll := NavSelObj - 12;
  NeedNavRedraw := True;
  Exit;
 End;
 If K = #0 Then Begin
  Case K2 Of
   #59: DoAction(ACT_HELP_TOPIC);        { F1 }
   #60: Begin                            { F2 : entrer en edition }
    If CurView = VIEW_DSHEET Then BeginEdit;
   End;
   #133: DoAction(ACT_VIEW_NAV);         { F11 }
   #71: If CurView = VIEW_DSHEET Then Begin CurFldIdx := 1; NeedGridRedraw := True; End; { Home }
   #79: If CurView = VIEW_DSHEET Then Begin                                              { End  }
    T := CurTable;
    If T <> Nil Then Begin CurFldIdx := T^.FldCount; NeedGridRedraw := True; End;
   End;
   #73: If CurView = VIEW_DSHEET Then Begin                                              { PgUp }
    CurRecIdx := CurRecIdx - DSheetVis;
    If CurRecIdx < 1 Then CurRecIdx := 1;
    NeedGridRedraw := True;
   End;
   #81: If CurView = VIEW_DSHEET Then Begin                                              { PgDn }
    T := CurTable;
    If T <> Nil Then Begin
     CurRecIdx := CurRecIdx + DSheetVis;
     If CurRecIdx > T^.RecCount Then CurRecIdx := T^.RecCount;
     NeedGridRedraw := True;
    End;
   End;
   #72: If CurView = VIEW_DSHEET Then ActionPrevRec;                                     { Up   }
   #80: If CurView = VIEW_DSHEET Then ActionNextRec;                                     { Down }
   #75: If CurView = VIEW_DSHEET Then Begin                                              { Left }
    If CurFldIdx > 1 Then Dec(CurFldIdx);
    NeedGridRedraw := True;
   End;
   #77: If CurView = VIEW_DSHEET Then Begin                                              { Right }
    T := CurTable;
    If T <> Nil Then If CurFldIdx < T^.FldCount Then Inc(CurFldIdx);
    NeedGridRedraw := True;
   End;
   #83: If CurView = VIEW_DSHEET Then ActionDelRec;                                      { Del   }
   #117:If CurView = VIEW_DSHEET Then Begin                                              { Ctrl+End  }
    T := CurTable;
    If T <> Nil Then Begin CurRecIdx := T^.RecCount; CurFldIdx := T^.FldCount; NeedGridRedraw := True; End;
   End;
   #119:If CurView = VIEW_DSHEET Then Begin                                              { Ctrl+Home }
    CurRecIdx := 1; CurFldIdx := 1; NeedGridRedraw := True;
   End;
   #68: ActionQuit;                       { F10 }
  End;
  Exit;
 End;
 If K = #13 Then Begin
  If CurView = VIEW_DSHEET Then Begin BeginEdit; Exit; End;
  If CurView = VIEW_NAV Then Begin ActionOpenSelectedObj; Exit; End;
 End;
 If K = #9 Then Begin
  If CurView = VIEW_DSHEET Then Begin
   T := CurTable;
   If T <> Nil Then Begin
    If CurFldIdx < T^.FldCount Then Inc(CurFldIdx)
    Else Begin
     CurFldIdx := 1;
     If CurRecIdx < T^.RecCount Then Inc(CurRecIdx);
    End;
    NeedGridRedraw := True;
   End;
   Exit;
  End;
 End;
 { Touches ascii / Ctrl combinations  }
 Case K Of
  #14:  DoAction(ACT_NEW);    { Ctrl+N }
  #15:  DoAction(ACT_OPEN);   { Ctrl+O }
  #19:  DoAction(ACT_SAVE);   { Ctrl+S }
  #16:  DoAction(ACT_PRINT);  { Ctrl+P }
  #26:  DoAction(ACT_UNDO);   { Ctrl+Z }
  #25:  DoAction(ACT_REDO);   { Ctrl+Y }
  #24:  DoAction(ACT_CUT);    { Ctrl+X }
  #3:   DoAction(ACT_COPY);   { Ctrl+C }
  #22:  DoAction(ACT_PASTE);  { Ctrl+V }
  #6:   DoAction(ACT_FIND);   { Ctrl+F }
 Else
  If (CurView = VIEW_DSHEET) And (K >= ' ') And (K <> #127) Then Begin
   { OS/2 : une table vide recoit un premier enregistrement a la frappe }
   If (CurTable <> Nil) And (CurTable^.RecCount = 0) Then Begin
    F0 := CurFldIdx;
    ActionNewRec;
    If (F0 >= 1) And (F0 <= CurTable^.FldCount) Then CurFldIdx := F0;
    If (CurTable^.Fields[CurFldIdx].FType = FT_AUTONUM) And
       (CurFldIdx < CurTable^.FldCount) Then Inc(CurFldIdx);
   End;
   BeginEdit;
   If EditMode Then Begin
    EditBuf := ''; EditCaret := 0;
    EditInsertChar(K);
   End;
  End;
 End;
End;

{ OS/2 : etat des choix des menus de PM (grises, coches) selon la vue }
Procedure UpdateMenuState;
Var M, I, A: Integer; En, Ck, InTbl: Boolean;
Begin
 InTbl := ((CurView = VIEW_DSHEET) Or (CurView = VIEW_FORM)) And (CurTable <> Nil);
 For M := 1 To MenuCount Do
  For I := 1 To Menus[M].Count Do Begin
   A := Menus[M].Items[I].Action;
   En := True; Ck := False;
   Case A Of
    ACT_VIEW_NAV    : Ck := CurView = VIEW_NAV;
    ACT_VIEW_DSHEET : Begin Ck := CurView = VIEW_DSHEET; En := CurTable <> Nil; End;
    ACT_VIEW_DESIGN : Begin Ck := CurView = VIEW_DESIGN; En := CurTable <> Nil; End;
    ACT_VIEW_QUERY, ACT_SQL_VIEW : Ck := CurView = VIEW_QUERY;
    ACT_VIEW_FORM   : Begin Ck := CurView = VIEW_FORM; En := CurTable <> Nil; End;
    ACT_VIEW_REPORT : Begin Ck := CurView = VIEW_REPORT; En := CurTable <> Nil; End;
    ACT_REL_EDIT    : Ck := CurView = VIEW_RELATIONS;
    ACT_UNDO        : En := UndoTop > 0;
    ACT_REDO        : En := RedoTop > 0;
    ACT_FIRST_REC, ACT_PREV_REC, ACT_NEXT_REC, ACT_LAST_REC, ACT_INS_REC,
    ACT_DEL_REC, ACT_SAVE_REC, ACT_NEW_REC, ACT_GOTO_REC, ACT_REPLACE,
    ACT_FILTER, ACT_INS_PIC : En := InTbl;
    ACT_SORT_ASC, ACT_SORT_DESC : En := InTbl Or ((CurView = VIEW_QUERY) And (QResColCount > 0));
    ACT_TABLE_KEY, ACT_TABLE_ADDF, ACT_TABLE_DELF : En := CurView = VIEW_DESIGN;
    ACT_RENAME_OBJ, ACT_DELETE_OBJ : En := (CurView = VIEW_NAV) And (NavObjCount(CurObjType) > 0);
    ACT_EXPORT_CSV  : En := CurTable <> Nil;
    ACT_COLW        : En := (CurView = VIEW_DSHEET) And (CurTable <> Nil);
    ACT_FIND_NEXT   : En := FindText <> '';
    ACT_CELLS       : Ck := DsGrid;
   End;
   Menus[M].Items[I].Enabled := En;
   Menus[M].Items[I].Checked := Ck;
  End;
End;

{ commandes des menus de PM (et fermeture de la fenetre) }
Procedure PmCommands;
Var C: LongInt; M, I, A: Integer;
Begin
 While (Not Quitting) And PollCmd(C) Do Begin
  A := 0;
  If C = CMD_CLOSE Then A := ACT_QUIT
  Else If (C > 132) And (C < 100 + 32 * (MenuCount + 1)) Then Begin
   M := (C - 100) Div 32; I := (C - 100) Mod 32;
   If (I >= 1) And (I <= Menus[M].Count) Then
    If Not Menus[M].Items[I].IsSep Then A := Menus[M].Items[I].Action;
  End;
  If A <> 0 Then Begin
   If EditMode And (A <> ACT_COPY) And (A <> ACT_CUT) And (A <> ACT_PASTE) And (A <> ACT_DELETE) Then Begin
    If CurView = VIEW_DESIGN Then CommitDesignEdit Else CommitEdit;
   End;
   If DesignTypeDrop Then DesignTypeDrop := False;
   DoAction(A);
  End;
  NeedFullRedraw := True;
  Redraw;
 End;
End;

{ ====================================================================== }
{                       BOUCLE PRINCIPALE                                }
{ ====================================================================== }

Procedure MainLoop;
Var K, K2: Char;
Begin
 NeedFullRedraw := True;
 Redraw;
 ShowMouse;
 Repeat
  PmCommands;
  If Quitting Then Exit;
  Inc(TickCount);
  If (TickCount Mod 8) = 0 Then Begin
   BlinkState := Not BlinkState;
   If EditMode Then Begin
    If (CurView = VIEW_DSHEET) Then NeedGridRedraw := True Else NeedFullRedraw := True;
   End;
  End;
  UpdateMouse;
  UpdateHovers;
  If LeftPressed Then HandleMouseClick;
  If (CurView = VIEW_RELATIONS) And (RelDragTbl > 0) Then HandleRelationsDrag;
  K := #0; K2 := #0;
  If KeyPressed Then Begin
   K := ReadKey;
   If K = #0 Then K2 := ReadKey;
   HandleKey(K, K2);
  End;
  Redraw;
  Delay(20);
 Until Quitting;
End;

{ ====================================================================== }
{                       PROGRAMME PRINCIPAL                              }
{ ====================================================================== }

Function CommandLineHelpRequested: Boolean;
Var I,J: Integer;Arg: String;
Begin
 CommandLineHelpRequested:=False;
 For I:=1 To ParamCount Do Begin
  Arg:=ParamStr(I);For J:=1 To Length(Arg) Do Arg[J]:=UpCase(Arg[J]);
  If (Arg='/?') Or (Arg='-H') Or (Arg='--HELP') Then Begin CommandLineHelpRequested:=True;Exit;End;
 End;
End;

Procedure ShowCommandLineHelp;
Var HelpOutput: Text;
Begin
 Assign(HelpOutput,'');Rewrite(HelpOutput);
 WriteLn(HelpOutput,'ACCES - Acc'+#138+'s, gestionnaire de bases de donn'#130'es pour OS2-Zero (Office-0).');
 WriteLn(HelpOutput,'Utilisation : ACCES [/CLASSICMENU | /RUBANMENU] [base] [/?]');
 WriteLn(HelpOutput,'              ACCES /TEST');
 WriteLn(HelpOutput,'              ACCES /BENCH');
 WriteLn(HelpOutput);
 WriteLn(HelpOutput,'  base         Fichier .MDB ou .SQL '#133' ouvrir (chemin entre guillemets');
 WriteLn(HelpOutput,'               s''il contient des espaces) ; sans fichier :');
 WriteLn(HelpOutput,'               C:\ACCES\COMMERCE.MDB.');
 WriteLn(HelpOutput,'  /CLASSICMENU Accept'#130' pour compatibilit'#130' : barre de menus d''OS/2.');
 WriteLn(HelpOutput,'  /RUBANMENU   Accept'#130' pour compatibilit'#130' : la version OS/2 n''a pas de');
 WriteLn(HelpOutput,'               ruban, la barre de menus et la barre d''outils d''OS/2 sont');
 WriteLn(HelpOutput,'               utilis'#130'es.');
 WriteLn(HelpOutput,'  /TEST        Essais internes (moteur SQL, formats, tri...) sur COM1.');
 WriteLn(HelpOutput,'  /BENCH       Mesures (SQL, tris, fichiers, dessin des vues) sur COM1.');
 WriteLn(HelpOutput,'  /?           Affiche cette aide (aussi -h et --help).');
 WriteLn(HelpOutput);
 WriteLn(HelpOutput,'Exemple : ACCES "C:\ACCES\BIBLIO.MDB"');
 Close(HelpOutput);
End;

Procedure ParseCommandLine;
Var I,J: Integer;Arg,U: String;
Begin
 RibbonInk:=-1;CommandLineFile:='';
 For I:=1 To ParamCount Do Begin
  Arg:=ParamStr(I);U:=Arg;For J:=1 To Length(U) Do U[J]:=UpCase(U[J]);
  { /CLASSICMENU et /RUBANMENU : acceptes, l'interface est celle d'OS/2 }
  If (U='/CLASSICMENU') Or (U='/RUBANMENU') Then
  Else Begin
   If CommandLineFile<>'' Then CommandLineFile:=CommandLineFile+' ';
   CommandLineFile:=CommandLineFile+Arg;
  End;
 End;
 { chemin entre guillemets }
 J := 1;
 While J <= Length(CommandLineFile) Do
  If CommandLineFile[J] = '"' Then Delete(CommandLineFile, J, 1) Else Inc(J);
 CommandLineFile := TrimStr(CommandLineFile);
End;

{ etat de depart des vues }
Procedure InitState;
Begin
 CurView         := VIEW_NAV;
 CurObjType      := OBJ_TABLE;
 NavSelObj       := 1;
 NavScroll       := 0;
 DSheetScroll    := 0;
 DSheetRowTop    := 0;
 MenuOpen        := 0;
 MenuHover       := 0;
 MenuItemHover   := 0;
 ToolHover       := 0;
 EditMode        := False;
 BlinkState      := True;
 Quitting        := False;
 StatusMsg       := 'Pr'#136't';
 DragCol         := 0;
 SelAll          := False;
 RibbonInk       := -1;
 DsRowH          := ROW_H;
 DsGrid          := True;

 QSqlBuf         := '';
 QCaret          := 0;
 QFocus          := 0;
 QResColCount    := 0;
 QResRowCount    := 0;
 QResSelRow      := 1;
 QResSelCol      := 1;
 QResScroll      := 0;
 QResColScroll   := 0;
 QStatusMsg      := '';
 QStatusErr      := False;
 QDirty          := False;

 FormScroll      := 1;
 FormVisFlds     := 1;
 CurFrmIdx       := 0;
 CurRptIdx       := 0;
 CurQryIdx       := 0;

 RptPage         := 1;
 RptPageCount    := 1;
 RptRowsPerPage  := 1;

 RelLayoutDone   := False;
 RelSelIdx       := 0;
 RelDragTbl      := 0;
 RelDragDX       := 0;
 RelDragDY       := 0;
End;

{ ouverture d'une base au demarrage (.MDB ou .SQL) }
Function OpenAtStart(Const FName: String): Boolean;
Var Ext: String; Ok: Boolean;
Begin
 Ext := ExtOf(FName);
 Ok := False;
 If Ext = 'MDB' Then Ok := LoadMdb(FName)
 Else If Ext = 'SQL' Then Ok := LoadSql(FName)
 Else MessageBox('Ouvrir', 'Extension inconnue : ' + Ext + ' (.MDB ou .SQL)');
 If Ok Then Begin
  DB.FileName := FName;
  DB.Dirty := False;
  StatusMsg := 'Base charg'#130'e : ' + FName;
 End
 Else Begin
  FreeDatabase;
  InitDatabase;
 End;
 OpenAtStart := Ok;
End;

{$I-}
{ ====================================================================== }
{                       ESSAIS INTERNES (/TEST, sortie sur COM1)          }
{ ====================================================================== }

Var
 TTot, TPass: Integer;

Procedure TCheck(Ok: Boolean; Const S: String);
Begin
 Inc(TTot);
 If Ok Then Begin Inc(TPass); LogCom('  ok     ' + S); End
 Else LogCom('  ECHEC  ' + S);
End;

Procedure TReset;
Begin
 UndoClear;
 FreeDatabase;
 InitDatabase;
 InitState;
 CurTblIdx := 0; CurRecIdx := 0; CurFldIdx := 0;
End;

Function TQ(Const S: String): Boolean;
Begin
 ExecSql(S);
 TQ := Not SqlErr;
 If SqlErr Then LogCom('         (' + SqlErrMsg + ')');
End;

Function TV(TIdx, R, F: Integer): String;
Begin
 TV := '?';
 If (TIdx < 1) Or (TIdx > DB.TblCount) Then Exit;
 If (R < 1) Or (R > DB.Tables[TIdx]^.RecCount) Then Exit;
 TV := DB.Tables[TIdx]^.Records[R]^.Values[F];
End;

Function TLive(TIdx: Integer): Integer;
Var I, N: Integer;
Begin
 N := 0;
 If (TIdx >= 1) And (TIdx <= DB.TblCount) Then
  For I := 1 To DB.Tables[TIdx]^.RecCount Do
   If Not DB.Tables[TIdx]^.Records[I]^.Deleted Then Inc(N);
 TLive := N;
End;

Function TRC(TIdx: Integer): Integer;
Begin
 TRC := -1;
 If (TIdx >= 1) And (TIdx <= DB.TblCount) Then TRC := DB.Tables[TIdx]^.RecCount;
End;

{ base d'essai : Livres + Auteurs }
Procedure TBase;
Begin
 TReset;
 TQ('CREATE TABLE Auteurs (NoAuteur AUTONUMBER PRIMARY KEY, Nom TEXT(40), Pays TEXT(30))');
 TQ('INSERT INTO Auteurs (Nom, Pays) VALUES (''Hugo'', ''France'')');
 TQ('INSERT INTO Auteurs (Nom, Pays) VALUES (''Roy'', ''Canada'')');
 TQ('INSERT INTO Auteurs (Nom, Pays) VALUES (''Verne'', ''France'')');
 TQ('CREATE TABLE Livres (NoLivre AUTONUMBER PRIMARY KEY, Titre TEXT(60), NoAuteur LONG, Annee INTEGER, Prix CURRENCY, Lu BOOLEAN)');
 TQ('INSERT INTO Livres (Titre, NoAuteur, Annee, Prix, Lu) VALUES (''Les Miserables'', 1, 1862, 12.5, 1)');
 TQ('INSERT INTO Livres (Titre, NoAuteur, Annee, Prix, Lu) VALUES (''Bonheur d''''occasion'', 2, 1945, 9.95, 0)');
 TQ('INSERT INTO Livres (Titre, NoAuteur, Annee, Prix, Lu) VALUES (''Vingt mille lieues'', 3, 1870, 8, 1)');
 TQ('INSERT INTO Livres (Titre, NoAuteur, Annee, Prix, Lu) VALUES (''Notre-Dame de Paris'', 1, 1831, 11, 0)');
 TQ('INSERT INTO Livres (Titre, NoAuteur, Annee, Prix, Lu) VALUES (''La Petite Poule d''''Eau'', 2, 1950, 7.25, 1)');
 DB.Dirty := False;
End;

Procedure TAddRel(Const Nm: String; T1, F1, T2, F2: Integer);
Var R: PRelation;
Begin
 GetMem(R, SizeOf(TRelation));
 FillChar(R^, SizeOf(TRelation), 0);
 R^.Name := Nm; R^.TblFromIdx := T1; R^.FldFromIdx := F1;
 R^.TblToIdx := T2; R^.FldToIdx := F2; R^.Enforce := True; R^.CascadeDel := True;
 Inc(DB.RelCount); DB.Relations[DB.RelCount] := R;
End;

Procedure TAddObjs;
Var Q: PQuery; Fr: PForm; Rp: PReport;
Begin
 GetMem(Q, SizeOf(TQuery)); FillChar(Q^, SizeOf(TQuery), 0);
 Q^.Name := 'LivresRecents';
 Q^.SQL := 'SELECT Titre, Annee FROM Livres' + #13#10 + 'WHERE Annee > 1900 ORDER BY Annee';
 Inc(DB.QryCount); DB.Queries[DB.QryCount] := Q;
 GetMem(Fr, SizeOf(TForm)); FillChar(Fr^, SizeOf(TForm), 0);
 Fr^.Name := 'FicheLivre'; Fr^.SrcTable := 2;
 Inc(DB.FrmCount); DB.Forms[DB.FrmCount] := Fr;
 GetMem(Rp, SizeOf(TReport)); FillChar(Rp^, SizeOf(TReport), 0);
 Rp^.Name := 'ListeAuteurs'; Rp^.SrcTable := 1;
 Inc(DB.RptCount); DB.Reports[DB.RptCount] := Rp;
 TAddRel('AuteurLivres', 1, 1, 2, 3);
End;

Function TFileExists(Const N: String): Boolean;
Var F: File;
Begin
 Assign(F, N); Reset(F, 1);
 If IOResult = 0 Then Begin Close(F); TFileExists := True; End
 Else TFileExists := False;
End;

Procedure TErase(Const N: String);
Var F: File;
Begin
 Assign(F, N); Erase(F);
 If IOResult <> 0 Then ;
End;

{ ouvre un exemple de C:\ACCES et verifie ses tables }
Procedure TSample(Const N: String; MinTbl, MinRel, MinQry: Integer);
Var I, Recs: Integer; Ok: Boolean;
Begin
 TReset;
 If Not TFileExists('C:\ACCES\' + N) Then Begin
  TCheck(False, 'exemple C:\ACCES\' + N + ' absent'); Exit;
 End;
 Ok := OpenAtStart('C:\ACCES\' + N);
 Recs := 0;
 For I := 1 To DB.TblCount Do Recs := Recs + DB.Tables[I]^.RecCount;
 TCheck(Ok And (DB.TblCount >= MinTbl) And (DB.RelCount >= MinRel) And (DB.QryCount >= MinQry) And (Recs > 0),
  N + ' : ' + IntToStr(DB.TblCount) + ' tables, ' + IntToStr(Recs) + ' enregistrements, ' +
  IntToStr(DB.RelCount) + ' relations, ' + IntToStr(DB.QryCount) + ' requetes, ' +
  IntToStr(DB.FrmCount) + ' formulaires, ' + IntToStr(DB.RptCount) + ' etats');
 { chaque requete enregistree s'execute sans erreur }
 Ok := True;
 For I := 1 To DB.QryCount Do Begin
  ExecSql(DB.Queries[I]^.SQL + DB.Queries[I]^.SQL2);
  If SqlErr Then Begin Ok := False; LogCom('         ' + DB.Queries[I]^.Name + ' : ' + SqlErrMsg); End;
 End;
 TCheck(Ok, N + ' : les ' + IntToStr(DB.QryCount) + ' requetes s''executent');
 { relations, formulaires et etats designent des tables existantes }
 Ok := True;
 For I := 1 To DB.RelCount Do
  If (DB.Relations[I]^.TblFromIdx < 1) Or (DB.Relations[I]^.TblFromIdx > DB.TblCount) Or
     (DB.Relations[I]^.TblToIdx < 1) Or (DB.Relations[I]^.TblToIdx > DB.TblCount) Then Ok := False;
 For I := 1 To DB.FrmCount Do
  If (DB.Forms[I]^.SrcTable < 1) Or (DB.Forms[I]^.SrcTable > DB.TblCount) Then Ok := False;
 For I := 1 To DB.RptCount Do
  If (DB.Reports[I]^.SrcTable < 1) Or (DB.Reports[I]^.SrcTable > DB.TblCount) Then Ok := False;
 TCheck(Ok, N + ' : relations, formulaires et etats valides');
End;

Procedure RunTests;
Var I, N, T: Integer; S, Long: String; Ok: Boolean; F: Text;
Begin
 LogCom('ACCES /TEST - essais internes');
 TTot := 0; TPass := 0;
 InitMenus;
 InitTools;
 InitDatabase;
 InitState;

 LogCom('Moteur SQL');
 TBase;
 TCheck((DB.TblCount = 2) And (DB.Tables[2]^.FldCount = 6), 'CREATE TABLE : 2 tables, 6 champs');
 TCheck(DB.Tables[2]^.Fields[1].PrimaryKey And (DB.Tables[2]^.Fields[1].FType = FT_AUTONUM) And
        (DB.Tables[2]^.Fields[5].FType = FT_CURRENCY) And (DB.Tables[2]^.Fields[6].FType = FT_BOOL),
        'CREATE TABLE : cle primaire et types');
 TCheck((TRC(2) = 5) And (TV(2, 5, 1) = '5') And (DB.Tables[2]^.NextAutoNum = 6), 'INSERT : 5 lignes, NumeroAuto 1 a 5');
 TCheck(TV(2, 2, 2) = 'Bonheur d''occasion', 'INSERT : apostrophe doublee ''''');
 TCheck(TQ('SELECT * FROM Livres') And (QResRowCount = 5) And (QResColCount = 6), 'SELECT * : 5 x 6');
 TCheck(TQ('SELECT Titre, Annee FROM Livres WHERE Annee > 1860') And (QResRowCount = 4) And (QResColCount = 2),
        'WHERE Annee > 1860 : 4 lignes');
 TCheck(TQ('SELECT Titre FROM Livres WHERE Titre LIKE ''%Paris''') And (QResRowCount = 1), 'LIKE ''%Paris''');
 TCheck(TQ('SELECT Nom FROM Auteurs WHERE Nom LIKE ''_ugo''') And (QResRowCount = 1) And (QResRows[1, 1] = 'Hugo'), 'LIKE ''_ugo''');
 TCheck(TQ('SELECT Titre FROM Livres WHERE NoAuteur = 1 AND Annee < 1850') And (QResRowCount = 1), 'AND');
 TCheck(TQ('SELECT Titre FROM Livres WHERE NoAuteur = 3 OR Prix < 8') And (QResRowCount = 2), 'OR');
 TCheck(TQ('SELECT Titre FROM Livres WHERE NOT (NoAuteur = 1)') And (QResRowCount = 3), 'NOT ( )');
 TCheck(TQ('SELECT Titre FROM Livres WHERE Annee >= 1870 AND (Prix <= 8 OR Lu = 0)') And (QResRowCount = 3), 'parentheses AND / OR');
 TCheck(TQ('SELECT Titre, Prix FROM Livres ORDER BY Prix DESC') And (QResRows[1, 2] = '12.5') And (QResRows[5, 2] = '7.25'),
        'ORDER BY Prix DESC');
 TCheck(TQ('SELECT Titre FROM Livres ORDER BY Annee') And (QResRows[1, 1] = 'Notre-Dame de Paris'),
        'ORDER BY sur une colonne absente du SELECT');
 TCheck(TQ('SELECT DISTINCT Pays FROM Auteurs') And (QResRowCount = 2), 'DISTINCT');
 TCheck(TQ('SELECT Nom AS Ecrivain FROM Auteurs') And (QResColName[1] = 'Ecrivain'), 'alias AS');
 TCheck(TQ('UPDATE Livres SET Prix = Prix + 0.25 WHERE NoLivre = 3') And (TV(2, 3, 5) = '8.25'), 'UPDATE : decimales gardees (8 + 0.25)');
 TCheck(TQ('UPDATE Livres SET Prix = Prix * 2 WHERE NoLivre = 1') And (TV(2, 1, 5) = '25') And (TV(2, 2, 5) = '9.95'),
        'UPDATE ... WHERE : seule la ligne choisie (12.5 * 2 = 25)');
 TCheck(TQ('UPDATE Livres SET Annee = Annee * 2 / 4 + 1 WHERE NoLivre = 5') And (TV(2, 5, 4) = '976'), '* puis / : 1950 * 2 / 4 + 1 = 976');
 TCheck(TQ('UPDATE Livres SET Annee = 7 / 2 WHERE NoLivre = 4') And (TV(2, 4, 4) = '3.5'), 'division 7 / 2 = 3.5');
 TCheck(TQ('UPDATE Livres SET Annee = -(10 - 3) * 2 WHERE NoLivre = 4') And (TV(2, 4, 4) = '-14'), 'priorites et moins unaire');
 TCheck(TQ('UPDATE Livres SET Titre = ''Le d''''ici'' WHERE Titre = ''Bonheur d''''occasion''') And (TV(2, 2, 2) = 'Le d''ici'),
        'WHERE apres une chaine avec ''''');
 TCheck(TQ('DELETE FROM Livres WHERE Lu = 0') And (TLive(2) = 3) And TQ('SELECT * FROM Livres') And (QResRowCount = 3),
        'DELETE WHERE : 3 lignes restent');
 TCheck(TQ('INSERT INTO Livres (Titre) VALUES (''Nouveau'')') And (TV(2, 6, 1) = '6'), 'NumeroAuto continue (6)');
 TCheck(TQ('INSERT INTO Livres VALUES (20, ''Explicite'', 1, 2000, 1, 0)') And
        TQ('INSERT INTO Livres (Titre) VALUES (''Apres'')') And (TV(2, 8, 1) = '21'), 'NumeroAuto apres une valeur donnee (21)');
 TCheck(Not TQ('SELECT * FROM Inconnue'), 'erreur : table inconnue');
 TCheck(Not TQ('SELECT Rien FROM Livres'), 'erreur : colonne inconnue');
 TCheck(Not TQ('BONJOUR'), 'erreur : instruction non SQL');
 TCheck(Not TQ('SELECT * FROM Livres WHERE (Annee > 1'), 'erreur : parenthese manquante');
 TCheck(Not TQ('SELECT * FROM Livres WHERE Annee 1990'), 'erreur : WHERE incomplet (SELECT)');
 I := TLive(2);
 TCheck(Not TQ('DELETE FROM Livres WHERE Annee 1990') And (TLive(2) = I), 'erreur : WHERE incomplet (DELETE), rien de supprime');
 TCheck(TQ('SELECT * FROM Livres WHERE Annee > 0 ORDER BY Titre;'), 'WHERE suivi de ORDER BY et ;');
 Long := 'SELECT Titre FROM Livres WHERE ';
 For I := 1 To 8 Do Long := Long + '(Annee > ' + IntToStr(I) + ') AND ';
 Long := Long + 'Annee < 9999';
 TCheck(TQ(Long) And (QResRowCount = 4), 'WHERE de ' + IntToStr(Length(Long)) + ' caracteres : ' + IntToStr(QResRowCount) + ' lignes');

 LogCom('DROP TABLE et objets lies');
 TBase;
 TAddObjs;
 TQ('CREATE TABLE Prets (NoPret AUTONUMBER PRIMARY KEY, NoLivre LONG)');
 TAddRel('LivrePrets', 2, 1, 3, 2);
 TCheck((DB.RelCount = 2) And (DB.FrmCount = 1), 'base : 3 tables, 2 relations');
 TCheck(TQ('DROP TABLE Auteurs') And (DB.TblCount = 2), 'DROP TABLE Auteurs');
 TCheck((DB.RelCount = 1) And (DB.Relations[1]^.TblFromIdx = 1) And (DB.Relations[1]^.TblToIdx = 2),
        'relation de la table retiree, autre relation renumerotee');
 TCheck((DB.FrmCount = 1) And (DB.Forms[1]^.SrcTable = 1) And (DB.RptCount = 0),
        'formulaire renumerote, etat de la table retire');

 LogCom('Feuille de donnees');
 TBase;
 CurTblIdx := 2; CurView := VIEW_DSHEET; CurRecIdx := 1; CurFldIdx := 2;
 SetCell(2, 1, 2, 'Les Mis');
 TCheck(TV(2, 1, 2) = 'Les Mis', 'modification d''une cellule');
 DoUndo;
 TCheck(TV(2, 1, 2) = 'Les Miserables', 'Annuler (Ctrl+Z)');
 DoRedo;
 TCheck(TV(2, 1, 2) = 'Les Mis', 'Retablir (Ctrl+Y)');
 { saisie au clavier controlee selon le type du champ }
 CurRecIdx := 2; CurFldIdx := 5;
 BeginEdit; EditBuf := '14,5'; CommitEdit;
 TCheck(TV(2, 2, 5) = '14.5', 'saisie Monetaire : virgule -> 14.5');
 BeginEdit; EditBuf := 'abc'; CommitEdit;
 TCheck((TV(2, 2, 5) = '14.5') And Not EditMode, 'saisie Monetaire refusee (abc)');
 CurFldIdx := 4;
 BeginEdit; EditBuf := '19.5'; CommitEdit;
 TCheck(TV(2, 2, 4) = '1945', 'saisie Entier refusee (19.5)');
 CurFldIdx := 6;
 BeginEdit; EditBuf := 'oui'; CommitEdit;
 S := TV(2, 2, 6);
 BeginEdit; EditBuf := 'Peut-etre'; CommitEdit;
 TCheck((S = 'T') And (TV(2, 2, 6) = 'T'), 'saisie Oui/Non : oui -> T, autre refuse');
 DoUndo; DoUndo;
 TCheck((TV(2, 2, 5) = '9.95') And (TV(2, 2, 6) = 'F'), 'Annuler les saisies');
 CurRecIdx := 6; ActionInsRec;
 TCheck((TRC(2) = 6) And (TV(2, 6, 1) = '6'), 'nouvel enregistrement (NumeroAuto 6)');
 DoUndo;
 TCheck(TRC(2) = 5, 'annuler l''ajout');
 CurRecIdx := 2; ActionDelRec;
 TCheck((TRC(2) = 4) And (TV(2, 2, 1) = '3'), 'supprimer un enregistrement');
 DoUndo;
 TCheck((TRC(2) = 5) And (TV(2, 2, 1) = '2'), 'annuler la suppression');
 SortTable(2, 5, False);
 TCheck((TV(2, 1, 5) = '7.25') And (TV(2, 5, 5) = '12.5'), 'tri croissant (Prix, numerique)');
 SortTable(2, 2, True);
 TCheck(TV(2, 1, 2) = 'Vingt mille lieues', 'tri decroissant (Titre)');
 SortTable(2, 1, False);
 FindText := 'poule'; CurRecIdx := 1; CurFldIdx := 1;
 TCheck(DoFindNext And (CurRecIdx = 5) And (CurFldIdx = 2), 'Rechercher (sans tenir compte des majuscules)');
 FindText := 'zzz';
 TCheck(Not DoFindNext, 'Rechercher : texte introuvable');
 N := ReplaceAllIn(2, 'de', 'DE');
 TCheck((N = 1) And (TV(2, 4, 2) = 'Notre-Dame DE Paris'), 'Remplacer tout : ' + IntToStr(N) + ' cellules');
 DoUndo;
 TCheck(TV(2, 4, 2) <> 'Notre-Dame DE Paris', 'annuler un remplacement');
 SelAll := True;
 TCheck(CopySelection And (CBN = 6) And (CBL[1] = HdrLine(DB.Tables[2])), 'Copier tout : en-tete + 5 lignes');
 N := PasteRecords(2);
 TCheck((N = 5) And (TRC(2) = 10) And (TV(2, 10, 1) = IntToStr(StrToIntDef(TV(2, 9, 1), 0) + 1)) And
        (StrToIntDef(TV(2, 6, 1), 0) > 5) And (TV(2, 10, 2) = TV(2, 5, 2)),
        'Coller : 5 enregistrements ajoutes (NumeroAuto refait)');
 SelAll := False;
 CurRecIdx := 3; CurFldIdx := 2;
 TCheck(CopySelection And (CBN = 1) And (CBL[1] = TV(2, 3, 2)), 'Copier une cellule');
 ClearTableRecords(2);
 TCheck(TRC(2) = 0, 'Couper tout : table videe');

 LogCom('Mode Creation');
 TBase;
 CurTblIdx := 2; CurView := VIEW_DESIGN;
 DesignAddField;
 TCheck((DB.Tables[2]^.FldCount = 7) And (DB.Tables[2]^.Fields[7].Name = 'Champ7'), 'ajouter un champ');
 DesignSelRow := 7; DesignSetType(FT_MEMO);
 TCheck(DB.Tables[2]^.Fields[7].FType = FT_MEMO, 'changer le type (Memo)');
 DesignSelRow := 2; DesignTogglePK;
 TCheck(DB.Tables[2]^.Fields[2].PrimaryKey And (Not DB.Tables[2]^.Fields[1].PrimaryKey), 'cle primaire deplacee');
 TAddRel('AuteurLivres', 1, 1, 2, 3);
 DesignSelRow := 2; DesignDelField;
 TCheck((DB.Tables[2]^.FldCount = 6) And (DB.Tables[2]^.Fields[2].Name = 'NoAuteur') And (TV(2, 1, 2) = '1'),
        'supprimer un champ (valeurs decalees)');
 TCheck((DB.RelCount = 1) And (DB.Relations[1]^.FldToIdx = 2), 'relation suit le champ decale');

 LogCom('Fichiers');
 TBase;
 TAddObjs;
 DB.Name := 'Essai';
 Ok := SaveMdb('ACCT.MDB');
 TCheck(Ok, 'enregistrer ACCT.MDB');
 TReset;
 Ok := LoadMdb('ACCT.MDB');
 TCheck(Ok And (DB.TblCount = 2) And (TRC(2) = 5) And (TV(2, 2, 2) = 'Bonheur d''occasion') And (DB.Name = 'Essai'),
        'relire ACCT.MDB : tables et valeurs');
 TCheck((DB.RelCount = 1) And (DB.QryCount = 1) And (DB.FrmCount = 1) And (DB.RptCount = 1) And
        (DB.Queries[1]^.SQL = 'SELECT Titre, Annee FROM Livres' + #13#10 + 'WHERE Annee > 1900 ORDER BY Annee'),
        'relire ACCT.MDB : relation, requete, formulaire, etat (bloc OFQ1)');
 TCheck(DB.Tables[2]^.Fields[1].PrimaryKey And (DB.Tables[2]^.NextAutoNum = 6), 'relire ACCT.MDB : cle et NumeroAuto');
 Ok := SaveSql('ACCT.SQL');
 TCheck(Ok, 'enregistrer ACCT.SQL');
 TReset;
 Ok := LoadSql('ACCT.SQL');
 TCheck(Ok And (DB.TblCount = 2) And (TRC(2) = 5) And (TV(2, 2, 2) = 'Bonheur d''occasion') And (TV(2, 1, 5) = '12.5'),
        'relire ACCT.SQL : tables et valeurs');
 TCheck((DB.RelCount = 1) And (DB.QryCount = 1) And (DB.FrmCount = 1) And (DB.RptCount = 1) And
        (DB.Queries[1]^.SQL = 'SELECT Titre, Annee FROM Livres' + #13#10 + 'WHERE Annee > 1900 ORDER BY Annee') And
        (DB.Name = 'Essai'),
        'relire ACCT.SQL : commentaires --@ (relation, requete, formulaire, etat)');
 TCheck((DB.Tables[2]^.NextAutoNum = 6) And DB.Tables[2]^.Fields[1].PrimaryKey And (DB.Tables[2]^.Fields[6].FType = FT_BOOL),
        'relire ACCT.SQL : NumeroAuto, cle, types');
 { instruction de plus de 255 caracteres dans un fichier .SQL }
 Assign(F, 'ACCL.SQL'); Rewrite(F);
 WriteLn(F, '-- essai');
 WriteLn(F, 'CREATE TABLE Large (');
 For I := 1 To 20 Do Begin
  S := '  ChampNumero' + IntToStr(I) + ' TEXT(40)';
  If I < 20 Then S := S + ',';
  WriteLn(F, S);
 End;
 WriteLn(F, ');');
 S := 'INSERT INTO Large VALUES (';
 WriteLn(F, S);
 For I := 1 To 20 Do Begin
  S := '  ''Valeur numero ' + IntToStr(I) + ' du long enregistrement''';
  If I < 20 Then S := S + ',' Else S := S + ');';
  WriteLn(F, S);
 End;
 Close(F);
 TReset;
 Ok := LoadSql('ACCL.SQL');
 TCheck(Ok And (DB.TblCount = 1) And (DB.Tables[1]^.FldCount = 20) And (TRC(1) = 1) And
        (TV(1, 1, 20) = 'Valeur numero 20 du long enregistrement'),
        'instructions SQL de plus de 255 caracteres (CREATE et INSERT de 20 champs)');
 { CSV }
 TBase;
 CurTblIdx := 2;
 TestFile := 'ACCT.CSV';
 ActionExportCsv;
 TCheck(TFileExists('ACCT.CSV'), 'exporter ACCT.CSV');
 ActionImportCsv;
 T := DB.TblCount;
 TCheck((T = 3) And (TRC(3) = 5) And (DB.Tables[3]^.FldCount = 6) And (TV(3, 2, 2) = 'Bonheur d''occasion'),
        'importer ACCT.CSV : table CsvImport1, 5 lignes');
 { impression vers un fichier texte }
 TestFile := 'ACCT.TXT';
 CurTblIdx := 2; CurView := VIEW_DSHEET;
 ActionPrint;
 TCheck(TFileExists('ACCT.TXT'), 'imprimer vers ACCT.TXT');
 TestFile := '';
 TErase('ACCT.MDB'); TErase('ACCT.SQL'); TErase('ACCL.SQL'); TErase('ACCT.CSV'); TErase('ACCT.TXT');

 LogCom('Exemples (C:\ACCES)');
 TSample('COMMERCE.MDB', 4, 3, 3);
 TSample('BIBLIO.MDB', 3, 2, 2);
 TSample('INVENT.SQL', 3, 2, 2);
 TSample('ECOLE.SQL', 4, 3, 2);

 LogCom('Menus');
 InitMenus;
 N := 0;
 For I := 1 To MenuCount Do N := N + Menus[I].Count;
 TCheck((MenuCount = 9) And (N > 70), IntToStr(MenuCount) + ' menus, ' + IntToStr(N) + ' choix');
 Ok := True;
 For I := 1 To MenuCount Do
  For T := 1 To Menus[I].Count Do
   If (Not Menus[I].Items[T].IsSep) And (Menus[I].Items[T].Action = 0) Then Ok := False;
 TCheck(Ok, 'chaque choix de menu a une action');

 TReset;
 LogCom(IntToStr(TTot) + ' essais, ' + IntToStr(TPass) + ' reussis, ' +
   IntToStr(TTot - TPass) + ' echec(s)');
End;

{ ====================================================================== }
{                MESURES (/BENCH, sortie sur COM1, sans fenetre)          }
{ ====================================================================== }
{ Base de 2000 enregistrements creee par 2000 INSERT, requetes SELECT,    }
{ UPDATE et DELETE, tris, recherche et remplacement, fichiers .MDB, .SQL  }
{ et .CSV, puis dessin des vues (feuille de donnees, creation, formulaire,}
{ etat, requete, relations, fenetre Base de donnees). Chaque etape donne  }
{ son temps (minuterie du noyau) et une empreinte de son resultat (table, }
{ resultat de requete ou image) : deux versions du programme doivent     }
{ donner les memes empreintes.                                            }
{ Le code du banc lui-meme (empreintes...) est compile sans optimiseur,   }
{ pour couter le meme temps qu'avant la demande 331.                      }

{$IFDEF OS2PC}
{$OPTIMIZATION OFF}
{$ENDIF}

Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Var
 BSeed, BT0, BTot : LongInt;

Function BRnd(N: LongInt): LongInt;
Begin
 BSeed := BSeed Xor (BSeed Shl 13);
 BSeed := BSeed Xor ((BSeed Shr 17) And $7FFF);
 BSeed := BSeed Xor (BSeed Shl 5);
 BRnd := (BSeed And $7FFFFFFF) Mod N;
End;

Function BMix(H, V: LongInt): LongInt;
Begin
 BMix := (H Xor V) * 16777619;
End;

Function BHex(V: LongInt): String;
Const Hx: String[16] = '0123456789ABCDEF';
Var S: String; I: Integer;
Begin
 S := '';
 For I := 7 DownTo 0 Do S := S + Hx[((V Shr (I * 4)) And 15) + 1];
 BHex := S;
End;

Function BHashS(H: LongInt; Const S: String): LongInt;
Var I: Integer;
Begin
 For I := 1 To Length(S) Do H := BMix(H, Ord(S[I]));
 BHashS := BMix(H, 255);
End;

{ empreinte de toutes les tables (champs, enregistrements, valeurs) }
Function BHashDb: LongInt;
Var H: LongInt; I, J, K: Integer; T: PTable;
Begin
 H := DB.TblCount;
 For I := 1 To DB.TblCount Do Begin
  T := DB.Tables[I];
  H := BHashS(H, T^.Name);
  H := BMix(H, T^.FldCount); H := BMix(H, T^.RecCount); H := BMix(H, T^.NextAutoNum);
  For K := 1 To T^.FldCount Do Begin
   H := BHashS(H, T^.Fields[K].Name);
   H := BMix(H, T^.Fields[K].FType);
  End;
  For J := 1 To T^.RecCount Do Begin
   If T^.Records[J]^.Deleted Then H := BMix(H, 1);
   For K := 1 To T^.FldCount Do H := BHashS(H, T^.Records[J]^.Values[K]);
  End;
 End;
 H := BMix(H, DB.RelCount); H := BMix(H, DB.QryCount);
 H := BMix(H, DB.FrmCount); H := BMix(H, DB.RptCount);
 BHashDb := H;
End;

{ empreinte du resultat de la derniere requete }
Function BHashQ(H: LongInt): LongInt;
Var I, K: Integer;
Begin
 H := BMix(H, QResRowCount); H := BMix(H, QResColCount);
 For K := 1 To QResColCount Do H := BHashS(H, QResColName[K]);
 For I := 1 To QResRowCount Do
  For K := 1 To QResColCount Do H := BHashS(H, QResRows[I, K]);
 BHashQ := H;
End;

{ empreinte de l'image }
Function BHashFb(H: LongInt): LongInt;
Var K: LongInt;
Begin
 For K := 0 To FbW * FbH - 1 Do H := BMix(H, Fb[K]);
 BHashFb := H;
End;

Procedure BStart;
Begin
 BT0 := KTicks;
End;

Procedure BEnd(Const Nm: String; H: LongInt);
Var Dt: LongInt; S: String;
Begin
 Dt := KTicks - BT0;
 BTot := BTot + Dt;
 S := Nm;
 While Length(S) < 46 Do S := S + ' ';
 LogCom('  ' + S + IntToStr(Dt) + ' ms  empreinte ' + BHex(H));
End;

Function BName: String;
Const Syl: Array[0..15] Of String[4] = ('Tre', 'bla', 'Mon', 'gar', 'Vil', 'leb', 'Roy', 'ouel',
  'Pic', 'dub', 'Mar', 'gau', 'Ber', 'lan', 'Cot', 'ier');
Var S: String; I, N: Integer;
Begin
 N := 2 + BRnd(2);
 S := '';
 For I := 1 To N Do S := S + Syl[BRnd(16)];
 BName := S;
End;

{ dessine la vue courante et ajoute l'image a l'empreinte }
Function BView(H: LongInt): LongInt;
Begin
 RedrawAll;
 BView := BHashFb(H);
End;

Procedure RunBench;
Const
 Villes: Array[0..11] Of String[14] = ('Montreal', 'Quebec', 'Laval', 'Gatineau', 'Longueuil',
  'Sherbrooke', 'Saguenay', 'Levis', 'Trois-Rivieres', 'Terrebonne', 'Rimouski', 'Granby');
 NQ = 10;
 Qs: Array[1..NQ] Of String[120] = (
  'SELECT * FROM Clients WHERE Qte > 500',
  'SELECT Nom, Ville, Prix FROM Clients WHERE Ville = ''Laval'' ORDER BY Prix DESC',
  'SELECT Nom FROM Clients WHERE Nom LIKE ''%ar%'' ORDER BY Nom',
  'SELECT Code, Qte FROM Clients WHERE Qte >= 100 AND Qte < 200 OR Prix < 20 ORDER BY Qte',
  'SELECT DISTINCT Ville FROM Clients ORDER BY Ville',
  'SELECT * FROM Clients WHERE NOT (Actif = 1) AND Poids > 2.5 ORDER BY Poids',
  'SELECT No, Nom FROM Clients WHERE Code LIKE ''B_1%''',
  'SELECT * FROM Clients ORDER BY Nom',
  'SELECT Ville, Nom FROM Clients WHERE Ville <> ''Montreal'' AND Ville <> ''Quebec'' ORDER BY Ville',
  'SELECT Nom, Prix, Qte FROM Clients WHERE Prix * 2 > Qte + 400 ORDER BY Qte DESC');
Var I, J, N: Integer; S: String; H: LongInt; Ok: Boolean;
 Q: PQuery; Fr: PForm; Rp: PReport;
Begin
 LogCom('ACCES /BENCH - mesures');
 BTot := 0;
 InitializeGraphics;
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetLineStyle(0, 0, 1);
 InitMenus;
 InitTools;
 InitDatabase;
 InitState;
 TReset;
 BSeed := 20261228;

 LogCom('Moteur SQL');
 BStart;
 ExecSql('CREATE TABLE Clients (No AUTONUMBER PRIMARY KEY, Nom TEXT(40), Ville TEXT(30), Qte INTEGER, ' +
         'Prix CURRENCY, Poids DOUBLE, Actif BOOLEAN, Code TEXT(12))');
 ExecSql('CREATE TABLE Villes (NoVille AUTONUMBER PRIMARY KEY, Ville TEXT(30), Region TEXT(30))');
 For I := 0 To 11 Do
  ExecSql('INSERT INTO Villes (Ville, Region) VALUES (''' + Villes[I] + ''', ''Region ' + IntToStr(I Mod 5) + ''')');
 For I := 1 To MAX_RECORDS Do Begin
  S := 'INSERT INTO Clients (Nom, Ville, Qte, Prix, Poids, Actif, Code) VALUES (''' + BName + ''', ''' +
       Villes[BRnd(12)] + ''', ' + IntToStr(BRnd(1000)) + ', ' + IntToStr(BRnd(500)) + '.' +
       IntToStr(10 + BRnd(90)) + ', ' + IntToStr(BRnd(10)) + '.' + IntToStr(100 + BRnd(900)) + ', ' +
       IntToStr(BRnd(2)) + ', ''' + Chr(65 + BRnd(4)) + IntToStr(1000 + BRnd(9000)) + ''')';
  ExecSql(S);
  If SqlErr Then Begin LogCom('  ECHEC ' + SqlErrMsg); Exit; End;
 End;
 BEnd('CREATE TABLE et 2012 INSERT', BHashDb);

 BStart;
 H := 0;
 For J := 1 To 3 Do
  For I := 1 To NQ Do Begin
   ExecSql(Qs[I]);
   If SqlErr Then LogCom('  ECHEC ' + SqlErrMsg);
   If J = 1 Then H := BHashQ(H);
  End;
 BEnd('10 SELECT x 3 (WHERE, LIKE, ORDER BY...)', H);

 BStart;
 ExecSql('UPDATE Clients SET Prix = Prix * 2 WHERE Qte < 100');
 ExecSql('UPDATE Clients SET Nom = Nom + ''x'', Actif = 0 WHERE Ville = ''Laval''');
 ExecSql('UPDATE Clients SET Qte = Qte + 1 WHERE Code LIKE ''%7%''');
 ExecSql('DELETE FROM Clients WHERE Qte > 990');
 If SqlErr Then LogCom('  ECHEC ' + SqlErrMsg);
 BEnd('3 UPDATE et 1 DELETE', BHashDb);

 LogCom('Feuille de donnees');
 NavSelObj := 1; CurObjType := OBJ_TABLE; ActionOpenSelectedObj;
 BStart;
 H := 0;
 SortTable(1, 2, False); H := BMix(H, BHashDb);
 SortTable(1, 5, True);  H := BMix(H, BHashDb);
 SortTable(1, 4, False); H := BMix(H, BHashDb);
 SortTable(1, 3, True);  H := BMix(H, BHashDb);
 SortTable(1, 8, False); H := BMix(H, BHashDb);
 SortTable(1, 6, True);  H := BMix(H, BHashDb);
 SortTable(1, 1, False); H := BMix(H, BHashDb);
 BEnd('7 tris de 2000 enregistrements', H);

 BStart;
 H := 0;
 FindText := 'zzz';
 For I := 1 To 5 Do Begin
  CurRecIdx := 1; CurFldIdx := 1;
  If DoFindNext Then H := BMix(H, 1);
 End;
 FindText := 'rimou';
 CurRecIdx := 1; CurFldIdx := 1;
 For I := 1 To 150 Do
  If DoFindNext Then H := BMix(BMix(H, CurRecIdx), CurFldIdx);
 N := ReplaceAllIn(1, 'mon', 'MoN');
 H := BMix(H, N);
 N := ReplaceAllIn(1, 'x', '');
 H := BMix(BMix(H, N), BHashDb);
 BEnd('Rechercher (5 + 150) et 2 Remplacer tout', H);

 LogCom('Fichiers');
 DB.Name := 'Banc';
 UndoClear;
 H := BHashDb;
 BStart;
 Ok := SaveMdb('ACCB.MDB');
 BEnd('enregistrer ACCB.MDB', BMix(H, Ord(Ok)));
 TReset;
 BStart;
 Ok := LoadMdb('ACCB.MDB');
 BEnd('relire ACCB.MDB', BMix(BHashDb, Ord(Ok)));
 BStart;
 Ok := SaveSql('ACCB.SQL');
 BEnd('enregistrer ACCB.SQL', BMix(H, Ord(Ok)));
 TReset;
 BStart;
 Ok := LoadSql('ACCB.SQL');
 BEnd('relire ACCB.SQL (2012 INSERT)', BMix(BHashDb, Ord(Ok)));
 CurTblIdx := 1; CurView := VIEW_DSHEET;
 TestFile := 'ACCB.CSV';
 BStart;
 ActionExportCsv;
 ActionImportCsv;
 BEnd('exporter et importer ACCB.CSV', BHashDb);
 TestFile := '';
 TErase('ACCB.MDB'); TErase('ACCB.SQL'); TErase('ACCB.CSV');

 LogCom('Affichage');
 { une requete, un formulaire, un etat et une relation pour les vues }
 GetMem(Q, SizeOf(TQuery)); FillChar(Q^, SizeOf(TQuery), 0);
 Q^.Name := 'ClientsLaval';
 Q^.SQL := 'SELECT Nom, Ville, Prix, Qte FROM Clients WHERE Ville = ''Laval'' ORDER BY Nom';
 Inc(DB.QryCount); DB.Queries[DB.QryCount] := Q;
 GetMem(Fr, SizeOf(TForm)); FillChar(Fr^, SizeOf(TForm), 0);
 Fr^.Name := 'FicheClient'; Fr^.SrcTable := 1;
 Inc(DB.FrmCount); DB.Forms[DB.FrmCount] := Fr;
 GetMem(Rp, SizeOf(TReport)); FillChar(Rp^, SizeOf(TReport), 0);
 Rp^.Name := 'ListeClients'; Rp^.SrcTable := 1;
 Inc(DB.RptCount); DB.Reports[DB.RptCount] := Rp;
 TAddRel('VilleClients', 2, 2, 1, 3);
 DB.Dirty := False;

 BStart;
 H := 0;
 CurView := VIEW_NAV;
 For I := 1 To 4 Do Begin
  CurObjType := I; NavSelObj := 1;
  H := BView(H);
 End;
 BEnd('fenetre Base de donnees (4 onglets)', H);

 BStart;
 H := 0;
 CurObjType := OBJ_TABLE; NavSelObj := 1; ActionOpenSelectedObj;
 For I := 0 To 59 Do Begin
  CurRecIdx := 1 + I * 33; CurFldIdx := 1 + I Mod 8;
  H := BView(H);
 End;
 BEnd('feuille de donnees, 60 positions', H);

 BStart;
 H := 0;
 CurView := VIEW_DESIGN;
 For I := 1 To 8 Do Begin
  DesignSelRow := I;
  H := BView(H);
 End;
 BEnd('mode Creation, 8 champs', H);

 BStart;
 H := 0;
 CurObjType := OBJ_FORM; NavSelObj := 1; ActionOpenSelectedObj;
 For I := 0 To 19 Do Begin
  CurRecIdx := 1 + I * 97;
  H := BView(H);
 End;
 BEnd('formulaire, 20 enregistrements', H);

 BStart;
 H := 0;
 CurObjType := OBJ_REPORT; NavSelObj := 1; ActionOpenSelectedObj;
 For I := 1 To 20 Do Begin
  RptPage := I;
  H := BView(H);
 End;
 BEnd('etat, 20 pages', H);

 BStart;
 H := 0;
 CurObjType := OBJ_QUERY; NavSelObj := 1; ActionOpenSelectedObj;
 ExecSql(QSqlBuf);
 For I := 0 To 9 Do Begin
  QResScroll := I * 10;
  H := BView(H);
 End;
 BEnd('requete et resultat, 10 positions', H);

 BStart;
 H := 0;
 CurView := VIEW_RELATIONS; RelLayoutDone := False;
 For I := 1 To 10 Do H := BView(H);
 BEnd('relations, 10 fois', H);

 TReset;
 LogCom('Total : ' + IntToStr(BTot) + ' ms');
End;
{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}
{$I-}

{ OS/2 : sans fichier, le programme se place dans le dossier des exemples }
Procedure SampleDir;
Var Sr: SearchRec;
Begin
 FindFirst('C:\ACCES', Directory, Sr);
 If DosError = 0 Then ChDir('C:\ACCES');
End;

BEGIN
 If (ParamCount >= 1) And ((ParamStr(1) = '/TEST') Or (ParamStr(1) = '/test')) Then Begin
  TestMode := True;
  RunTests;
  Halt(0);
 End;
 If (ParamCount >= 1) And ((ParamStr(1) = '/BENCH') Or (ParamStr(1) = '/bench')) Then Begin
  TestMode := True;
  RunBench;
  Halt(0);
 End;
 If CommandLineHelpRequested Then Begin ShowCommandLineHelp; Halt(0); End;
 ParseCommandLine;
 If CommandLineFile = '' Then SampleDir;
 InitializeGraphics;
 SetTextStyle(DefaultFont, HorizDir, 1);
 InitMenus;
 InitTools;
 InitDatabase;
 InitState;
 UndoTop := 0; RedoTop := 0;
 { fenetre de PM et sa barre de menus (construite a partir des menus) }
 OpenWindow('ACCES', 'Acc'#138's');
 SetLineStyle(0, 0, 1);
 If CommandLineFile <> '' Then Begin
  If Not OpenAtStart(CommandLineFile) Then Begin
   MessageBox('Ouvrir', 'Impossible de charger : ' + CommandLineFile);
   SeedSampleDatabase;
  End;
 End
 Else If Not (TFileExists('COMMERCE.MDB') And OpenAtStart('COMMERCE.MDB')) Then
  SeedSampleDatabase;
 DB.Dirty := False;
 CurObjType := OBJ_TABLE;
 NavSelObj := 1;
 ComputeNavLayout;
 MainLoop;
 UndoClear;
 FreeDatabase;
 CloseGraph;
END.
