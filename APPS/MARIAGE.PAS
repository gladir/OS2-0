{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: MARIAGE - Mariage : planificateur de mariage (le couple,
                la ceremonie, la liste des etapes avec leur statut, les
                faire-part, les tenues, le repas et la reception, les
                invites, le budget, les prestataires, le jour J, la lune
                de miel et l'apres) pour le Presentation Manager
                d'OS2-Zero (dossier Loisirs).
}

{ Compilation : OS2PC MARIAGE.PAS   (produit MARIAGE.EXE)

  L'objet "Mariage" du dossier Loisirs. Le programme aide un couple a
  planifier tout son mariage, du choix de la date jusqu'aux cartes de
  remerciement. Le coeur est la LISTE DES ETAPES : une liste type d'une
  centaine de choses a faire, rangees en dix periodes (12 mois et plus
  avant, 9 a 12 mois, 6 a 9 mois, 4 a 6 mois, 2 a 4 mois, 1 a 2 mois,
  2 a 4 semaines, la derniere semaine, le jour J, apres le mariage) et
  en douze categories (Organisation, Budget, Administratif, Ceremonie,
  Reception, Repas, Invites, Faire-part, Tenues, Prestataires,
  Decoration, Lune de miel). Chaque etape a un titre, une description
  (un conseil), une echeance calculee a partir de la date du mariage
  (la fin de sa periode ; elle peut etre fixee a la main), une note et
  un STATUT : Non commencee, En cours, Completee ou Sans objet. Le
  statut est une pastille dessinee : grise (non commencee), jaune (en
  cours), verte avec un crochet (completee), un cercle vide barre (sans
  objet) ; une etape dont l'echeance est passee sans etre completee est
  ecrite en rouge (en retard). Les etapes propres a un type de
  ceremonie (religieuse, civile, laique) ne paraissent que si ce type
  est choisi dans la page Ceremonie.

  La fenetre a l'apparence d'OS/2 Warp 3 : barre de menus (Fichier,
  Edition, Affichage, Etape, Outils, Aide), a gauche le sommaire en arbre
  (cases + et - pour deplier une section ; sous "Liste des etapes", une
  branche par periode avec sa pastille et le compte "completees/total"),
  a droite la page avec son titre, une bande d'outils grise (boutons,
  listes deroulantes, zone de saisie) selon la page, une barre de
  defilement dessinee, et la barre d'etat (progression globale, jours
  restants avant le mariage, modifications non enregistrees). Pages :
    Tableau de bord     noms des maries, date et compte a rebours (en
                        grands chiffres), ceremonie et reception,
                        progression (barre), etapes par statut,
                        prochaines echeances, invites (confirmes, en
                        attente, refuses, couverts), budget (prevu,
                        depense, reste), liens vers chaque section ;
    Les maries          les deux personnes (prenom, nom, role : mariee,
                        marie ou conjoint(e), telephone, courriel,
                        parents), adresse du couple, date et heure du
                        mariage, theme, couleurs, nombre d'invites vise,
                        budget total, temoins (2 a 4) ;
    Ceremonie           type (religieuse : eglise catholique,
                        protestante, orthodoxe, synagogue, mosquee,
                        autre ; civile : palais de justice, mairie,
                        celebrant designe ; laique ; civile et
                        religieuse), lieu, adresse, officiant, heure,
                        duree, publication des bans, documents requis
                        (cases a cocher selon le type), deroulement,
                        musique, lectures, alliances, etapes liees ;
    Liste des etapes    toutes les etapes par periode (ou une seule
                        periode, choisie dans l'arbre) ; filtres par
                        statut (tous, non commencees, en cours,
                        completees, en retard, sans objet), par
                        categorie, et par texte ; la fiche de l'etape
                        choisie est montree au bas de la page ;
    Faire-part          editeur : faire-part, carton "Reservez la date"
                        et carte de remerciement ; cinq modeles
                        dessines (Classique, Elegant, Champetre,
                        Moderne, Romantique) ; le texte est compose a
                        partir des donnees (parents, noms, date ecrite
                        en toutes lettres, heure, lieu de la ceremonie,
                        de la reception, date limite de reponse) et
                        peut etre modifie ligne par ligne (une ligne
                        qui commence par * est mise en valeur) ; suivi
                        de l'envoi lie a la liste des invites ;
    Tenues              articles de la mariee (ou de la personne 1), du
                        marie (personne 2) et du cortege : boutique,
                        prix, essayages, retouches, cueillette, statut ;
    Repas et reception  salle, traiteur, type de service, menu par
                        service, choix des plats et restrictions
                        alimentaires comptes a partir des invites,
                        nombre de couverts ; plan de tables (tables
                        numerotees, table d'honneur, placement
                        automatique des invites confirmes) ;
    Invites             nom, cote, groupe, adresse, personnes
                        (adultes et enfants), envois (Reservez la date,
                        faire-part, remerciement), reponse, plat,
                        restriction, table ; filtres, tri, recherche,
                        totaux ;
    Budget              postes (montant prevu, reel, verse, reste a
                        payer), sous-totaux par poste, totaux, ecart
                        avec le budget total ; montants en dollars
                        tenus en cents (entiers, sans virgule
                        flottante) ;
    Prestataires        photographe, videaste, fleuriste, musique,
                        patissier, coiffure, transport, location...
                        (contact, prix, acompte, contrat, statut) ;
    Jour J              deroulement horaire et etapes du jour J ;
    Lune de miel        destination, dates, transport, hebergement,
                        liste a cocher des documents et reservations ;
    Apres le mariage    etapes de la periode, suivi des remerciements.
  Promenade dans les etapes : fleches, Pg. prec., Pg. suiv., Debut, Fin,
  souris et molette ; Espace fait avancer le statut ; Entree ou un
  double-clic ouvre la fiche de l'etape (boite de dialogue : titre,
  periode, categorie, echeance, statut en boutons radio, note,
  description) ; un clic sur la pastille fait aussi avancer le statut.
  Les autres listes (invites, budget, prestataires, tenues) se
  parcourent de la meme facon (Entree : modifier, Suppr : supprimer).
  Les saisies se font dans des boites de dialogue grises de PM (zones
  de saisie, listes deroulantes, cases a cocher, boutons radio), faites
  par un formulaire generique (Form*) qui tourne dans sa propre boucle
  de messages ; une boite de liste (Ajouter, Remplacer, Retirer,
  Monter, Descendre) sert au deroulement de la ceremonie, a l'horaire
  du jour J et au texte des faire-part. Les fichiers se choisissent
  dans une boite faite de controles de PM (WinFileDlg ne rend rien
  dans OS2-Zero ; reprise du Carnet d'adresses).

  Fichier du plan : texte (page de codes 850), extension .MAR ; par
  defaut MARIAGE.MAR dans le repertoire du programme (D:\MARIAGE.MAR si
  l'ecriture y est refusee : sur le CD-ROM, C: est un disque virtuel en
  memoire). Sections et lignes Cle=Valeur :
    [Mariage]     Version, Date (AAAA-MM-JJ), Heure (HH:MM), Theme,
                  Couleurs, Invites, Budget (cents), Adresse
    [Personne]    Role, Prenom, Nom, Telephone, Courriel, Parents
    [Temoin]      Nom
    [Ceremonie]   Type, Lieu, Adresse, Officiant, Heure, Duree, Bans,
                  Musique, Lectures, Alliances, Documents (bits),
                  Ordre (une ligne par moment du deroulement)
    [Etape]       Std (numero dans la liste type, -1 : etape ajoutee),
                  Titre, Periode, Categorie, Besoin, Echeance (vide :
                  automatique), Statut, Note, Description
    [Invite]      Nom, Cote, Groupe, Adresse, Adultes, Enfants,
                  Envois (bits), Reponse, Repas, Restriction, Table
    [Depense]     Poste, Libelle, Prevu, Reel, Verse (cents), Note
    [Prestataire] Type, Nom, Telephone, Courriel, Prix, Acompte,
                  Contrat, Statut, Note
    [Tenue]       Pour, Article, Boutique, Prix, Essai1, Essai2,
                  Retouches, Cueillette, Statut
    [Reception]   Salle, Adresse, Capacite, PrixSalle, Traiteur,
                  TelTraiteur, PrixCouvert, Service, Heure, Tables,
                  Places, Menu (une ligne par service), NomTable
    [Horaire]     Ligne (HH:MM texte)
    [LuneDeMiel]  Destination, Depart, Retour, Transport, Hebergement,
                  Note, Liste (bits)
    [FairePart]   Modele, Reponse (date limite), puis pour chaque sorte
                  Sorte, Auto, Ligne...
  Au premier lancement sans fichier, le plan est vide mais deja rempli
  de la liste type des etapes, des postes du budget, des tenues et de
  l'horaire type. Fichier -> Plan d'exemple charge un plan fictif.
  Fichier -> Exporter le plan ecrit tout le plan dans un fichier texte
  lisible ; Outils -> Exporter le faire-part ecrit le texte de la carte.
  Edition -> Copier la page met le texte de la page dans le
  presse-papiers.

  Parametres : MARIAGE [fichier.MAR] [/PAGE:n] [/EXEMPLE] [/TEST]
    /PAGE:n   page de depart (0 tableau de bord, 1 maries, 2 ceremonie,
              3 etapes, 4 faire-part, 5 tenues, 6 repas, 7 invites,
              8 budget, 9 prestataires, 10 jour J, 11 lune de miel,
              12 apres) ;
    /EXEMPLE  ouvre le plan d'exemple ;
    /TEST     essais sans fenetre, resultat sur COM1 : dates, echeances,
              pourcentages, totaux du budget en cents, date en toutes
              lettres du faire-part, ecriture puis relecture d'un
              fichier .MAR. }

Program MARIAGE;

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_QUERY = $10; MB_WARNING = $20;
  MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_ESC = $0F; VK_SPACE = $10; VK_NEWLINE = $08; VK_PAGEUP = $11;
  VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18;
  VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; SS_GROUPBOX = 2; CBS_DROPDOWNLIST = 4;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143; EN_CHANGE = 4; LN_SELECT = 1; LN_ENTER = 5;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166; LM_QUERYITEMTEXT = $0168;
  LM_DELETEALL = $016E;
  SB_LINEUP = 1; SB_LINEDOWN = 2;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;

  { commandes des menus }
  CM_NEW = 101; CM_OPEN = 102; CM_SAMPLE = 103; CM_SAVE = 104; CM_SAVEAS = 105; CM_EXPORT = 106;
  CM_SAVEPAGE = 107; CM_QUIT = 108;
  CM_COPY = 111; CM_FIND = 112; CM_ADD = 113; CM_EDIT = 114; CM_DEL = 115; CM_BACK = 116;
  CM_PAGE = 120;              { + numero de page (P_*) }
  CM_OPENALL = 140; CM_CLOSEALL = 141; CM_TREE = 142;
  CM_ST = 150;                { + statut 0..3 }
  CM_STNEXT = 155; CM_PREV = 156; CM_NEXT = 157; CM_STADD = 158; CM_STEDIT = 159; CM_STDEL = 160;
  CM_FILT = 170;              { + filtre 0..5 }
  CM_FP = 180; CM_FPEXP = 181; CM_FPTEXT = 182; CM_FPRESET = 183;
  CM_TABLES = 185; CM_PLACE = 186; CM_RECALC = 187; CM_SHOWNA = 188;
  CM_COUPLE = 190;            { + 0..3 : personne 1, personne 2, mariage, temoins }
  CM_CER = 195; CM_ORDER = 196; CM_CERMUS = 197;
  CM_SALLE = 200; CM_MENU = 201; CM_HOURS = 202; CM_HONEY = 203; CM_GSENT = 204;
  CM_HELP = 211; CM_STEPSHELP = 212; CM_ABOUT = 213;
  { controles de la bande d'outils }
  ID_BTN = 300;               { + numero du bouton (0..NBTN-1) }
  ID_CBA = 320; ID_CBB = 321; ID_FIND = 322;
  NBTN = 6;
  { dialogues }
  ID_OK = 1; ID_CANCEL = 2;
  { pages }
  P_DASH = 0; P_COUPLE = 1; P_CER = 2; P_STEPS = 3; P_FP = 4; P_DRESS = 5; P_MEAL = 6; P_GUESTS = 7;
  P_BUDGET = 8; P_VEND = 9; P_DAY = 10; P_HONEY = 11; P_AFTER = 12;
  NPAGE = 13;
  { sortes de lignes de la page }
  K_TEXT = 0; K_HEAD = 1; K_SUB = 2; K_LINK = 3; K_NOTE = 4; K_BLANK = 5; K_RULE = 6; K_CHECK = 7;
  K_ITEM = 8; K_BAR = 9; K_COLS = 10; K_COUNT = 11; K_CARD = 12; K_TOTAL = 13; K_STAT = 14;
  { actions des lignes (LArg) }
  A_NAV = 1000000;            { + page * 1000 + argument }
  A_STEP = 10000; A_GUEST = 20000; A_EXP = 30000; A_VEND = 40000; A_DRESS = 50000; A_HOUR = 60000;
  A_DOC = 70000; A_HDOC = 71000; A_EDIT = 90000; A_GFILT = 95000;
  { pastilles }
  PS_NONE = 0; PS_TODO = 1; PS_DOING = 2; PS_DONE = 3; PS_NA = 4; PS_NO = 5;
  { limites }
  MAXL = 1400; MAXR = 40; MAXHIST = 32;
  MAXST = 200; MAXG = 400; MAXE = 80; MAXV = 40; MAXD = 48; MAXH = 30; MAXORD = 20; MAXTAB = 40;
  MAXFPL = 16; NFPK = 3;
  ROWH = 16; LISTW = 188; STATH = 22; HDRH = 26; SBW = 14; STRIPH = 30; FICHEL = 6;
  BUFSZ = 262144;
  { statuts des etapes }
  ST_TODO = 0; ST_DOING = 1; ST_DONE = 2; ST_NA = 3;
  NPER = 10; NCAT = 12; NCER = 11; NDOC = 13; NBCAT = 13; NVT = 13; NHDOC = 10;

  { liste type des etapes : periode (0..9), categorie (A..L), besoin
    (0 toujours, R religieuse, C civile, L laique), titre | conseil }
  NSTD = 104;
  StdTab : Array[0..NSTD - 1] Of String[200] = (
    '0A0Annoncer les fian'#135'ailles aux proches|Partagez la nouvelle avec la famille et les amis proches avant de l''annoncer plus largement.',
    '0B0Fixer le budget global|'#144'tablissez le montant total, qui contribue (couple, parents) et gardez 10 % pour les impr'#130'vus.',
    '0A0Choisir la date et la saison|Tenez compte des proches, des cong'#130's et de la saison : les prix sont plus bas hors saison.',
    '0D0Choisir le type de c'#130'r'#130'monie|Religieuse, civile, la'#139'que ou civile et religieuse : le type ajoute les '#130'tapes qui lui sont propres.',
    '0G0Dresser une premi'#138're liste d''invit'#130's|Le nombre d''invit'#130's guide le choix de la salle et le budget du repas.',
    '0A0Choisir le th'#138'me et les couleurs|Le th'#138'me guide la d'#130'coration, les faire-part, les fleurs et les tenues du cort'#138'ge.',
    '0E0Visiter et r'#130'server la salle de r'#130'ception|V'#130'rifiez la capacit'#130', l''acc'#138's, le stationnement, l''heure de fin et ce qui est inclus.',
    '0DRRencontrer le pr'#136'tre ou le ministre du culte|R'#130'servez la date au lieu de culte et demandez les documents et la pr'#130'paration exig'#130's.',
    '0DCR'#130'server la date au palais de justice|Au Qu'#130'bec : palais de justice ou c'#130'l'#130'brant d'#130'sign'#130' ; en France : mairie de la commune de r'#130'sidence.',
    '0DLChoisir l''officiant de la c'#130'r'#130'monie la'#139'que|Un proche ou un officiant professionnel ; la c'#130'r'#130'monie la'#139'que n''a pas de valeur l'#130'gale.',
    '0A0Choisir les t'#130'moins et le cort'#138'ge|T'#130'moins, demoiselles et gar'#135'ons d''honneur, bouqueti'#138're, porteur des alliances.',
    '0J0R'#130'server le photographe|Les bons photographes se r'#130'servent 12 '#133' 18 mois '#133' l''avance : comparez les portfolios.',
    '0L0Discuter de la lune de miel|Destination, p'#130'riode et budget ; certains pays demandent un passeport valide six mois.',
    '1J0R'#130'server le traiteur|D'#130'gustation, prix par couvert, service, vaisselle et personnel inclus.',
    '1J0R'#130'server le vid'#130'aste|Demandez un extrait d''un mariage complet et la dur'#130'e du film remis.',
    '1J0R'#130'server la musique (DJ ou orchestre)|C'#130'r'#130'monie, cocktail et soir'#130'e : notez les moments musicaux voulus.',
    '1J0Choisir le fleuriste|Apportez des photos du th'#138'me et des couleurs ; demandez un devis d'#130'taill'#130'.',
    '1I0Commencer la recherche de la robe|Les robes se commandent 6 '#133' 9 mois avant le mariage : pr'#130'voyez les retouches.',
    '1C0V'#130'rifier les pi'#138'ces d''identit'#130' et passeports|Nom exact et date d''expiration ; utile aussi pour la lune de miel.',
    '1DRCommencer la pr'#130'paration au mariage|Session ou rencontres demand'#130'es par la paroisse ou la communaut'#130' religieuse.',
    '1G0Cr'#130'er la page Web du mariage|Facultatif : horaire, lieux, h'#130'bergement, liste de cadeaux et r'#130'ponses en ligne.',
    '1H0Envoyer les cartons R'#130'servez la date|Surtout pour les invit'#130's qui viennent de loin ou pour un mariage en '#130't'#130'.',
    '1E0R'#130'server l''h'#130'bergement des invit'#130's|Un bloc de chambres dans un h'#147'tel pr'#138's de la salle, '#133' tarif de groupe.',
    '1B0Ouvrir le suivi des d'#130'penses|Notez chaque devis, acompte et solde dans la page Budget.',
    '2I0Commander la robe de la mari'#130'e|Notez la date de livraison pr'#130'vue et les dates d''essayage.',
    '2I0Choisir les tenues du cort'#138'ge|Demoiselles et gar'#135'ons d''honneur : couleurs assorties au th'#138'me.',
    '2J0R'#130'server la coiffure et le maquillage|Un essai est '#133' pr'#130'voir 1 '#133' 2 mois avant le mariage.',
    '2J0R'#130'server le transport|Limousine, voiture ancienne ou autobus pour les invit'#130's.',
    '2L0R'#130'server la lune de miel|Vols, h'#147'tel et assurance voyage ; gardez les confirmations.',
    '2K0Planifier la d'#130'coration|Salle, c'#130'r'#130'monie, centres de table, '#130'clairage, livre d''or.',
    '2CCPr'#130'parer les documents du mariage civil|Actes de naissance, pi'#138'ces d''identit'#130', preuve de domicile, t'#130'moins.',
    '2DRObtenir les certificats de bapt'#136'me|Certificats de bapt'#136'me et de confirmation r'#130'cents (moins de six mois).',
    '2E0R'#130'server la location de mat'#130'riel|Tables, chaises, tente, vaisselle, nappes, '#130'clairage.',
    '2G0Compl'#130'ter les adresses des invit'#130's|Adresse postale compl'#138'te de chaque invit'#130' pour l''envoi des faire-part.',
    '3H0Choisir et commander les faire-part|Mod'#138'le, papier et texte ; commandez quelques exemplaires de plus.',
    '3I0Choisir l''habit du mari'#130'|Complet ou habit, chemise, cravate ou noeud papillon, chaussures.',
    '3J0Commander le g'#131'teau de noces|D'#130'gustation, saveurs, nombre de parts, livraison et montage.',
    '3A0Acheter les alliances|Pr'#130'voyez la gravure et l''ajustement de la taille.',
    '3F0Faire la d'#130'gustation du menu|Go'#150'tez les plats et les vins ; pr'#130'voyez un menu v'#130'g'#130'tarien.',
    '3D0Choisir les lectures et la musique de la c'#130'r'#130'monie|Textes, lecteurs, chants et pi'#138'ces musicales de l''entr'#130'e et de la sortie.',
    '3DCPublier les bans|Au Qu'#130'bec : publication 20 jours avant au lieu du mariage ; en France : '#133' la mairie, dix jours avant.',
    '3DRPublier les bans '#133' la paroisse|La paroisse publie les bans avant le mariage religieux.',
    '3A0Planifier les enterrements de vie de c'#130'libataire|Les t'#130'moins s''en chargent souvent : date, budget, invit'#130's.',
    '3L0V'#130'rifier les documents de voyage|Passeport, visa ou autorisation de voyage, vaccins.',
    '3G0Organiser la venue des invit'#130's de l''ext'#130'rieur|Transport, h'#130'bergement et plan d''acc'#138's.',
    '4H0Envoyer les faire-part|Huit '#133' dix semaines avant ; indiquez la date limite de r'#130'ponse.',
    '4I0Premier essayage de la robe|Apportez les chaussures et les sous-v'#136'tements du jour J.',
    '4I0Choisir les chaussures et les accessoires|Chaussures confortables, bijoux, voile, jarreti'#138're.',
    '4F0Arr'#136'ter le menu et les vins|Menu de chaque service, choix du plat principal, menu des enfants.',
    '4K0Commander les fleurs|Bouquet, boutonni'#138'res, corsages, centres de table, fleurs de la c'#130'r'#130'monie.',
    '4J0Choisir la premi'#138're danse et la liste des chansons|Remettez au DJ la liste des chansons voulues et '#133' '#130'viter.',
    '4D0'#144'crire les voeux|Voeux personnalis'#130's : '#133' relire avec l''officiant.',
    '4H0Faire imprimer les menus et les cartons de table|Menus, livrets de c'#130'r'#130'monie, cartons de table et marque-places.',
    '4A0Acheter les cadeaux du cort'#138'ge et des parents|Un souvenir pour les t'#130'moins, le cort'#138'ge et les parents.',
    '4DRRencontrer l''officiant pour le d'#130'roulement|Lectures, chants, rites et horaire de la c'#130'l'#130'bration.',
    '4DL'#144'crire le texte de la c'#130'r'#130'monie la'#139'que|Histoire du couple, t'#130'moignages, rituel symbolique.',
    '5G0Relancer les invit'#130's sans r'#130'ponse|Appelez les invit'#130's qui n''ont pas r'#130'pondu avant la date limite.',
    '5I0Deuxi'#138'me essayage et retouches|V'#130'rifiez la longueur et l''ajustement avec les chaussures.',
    '5C0Remettre le dossier de mariage '#133' l''officiant|Les documents demand'#130's selon le type de c'#130'r'#130'monie.',
    '5E0Confirmer le nombre de couverts au traiteur|Un premier compte, '#133' confirmer deux semaines avant.',
    '5E0Faire le plan de tables|Table d''honneur, familles, amis ; voir Repas et r'#130'ception.',
    '5J0Confirmer chaque prestataire|Horaires, adresses, contacts et solde '#133' payer.',
    '5A0Pr'#130'parer le d'#130'roulement horaire du jour J|Voir la page Jour J ; remettez-le aux t'#130'moins.',
    '5B0Payer les acomptes restants|Notez chaque versement dans la page Budget.',
    '5I0Essai coiffure et maquillage|Apportez le voile et des photos de la robe.',
    '5F0Signaler les restrictions alimentaires|Allergies et r'#130'gimes particuliers, compt'#130's dans la page Repas.',
    '6I0Dernier essayage de la robe|La robe doit '#136'tre pr'#136'te : prenez rendez-vous pour la cueillette.',
    '6E0Donner le nombre final de couverts|Nombre d''adultes, d''enfants et de repas de chaque sorte.',
    '6A0Remettre l''horaire aux t'#130'moins et aux prestataires|Avec les num'#130'ros de t'#130'l'#130'phone de chacun.',
    '6K0Pr'#130'parer les centres de table et la d'#130'coration|Pr'#130'parez et '#130'tiquetez tout ce qui va '#133' la salle.',
    '6L0Confirmer les r'#130'servations de la lune de miel|Vols, h'#147'tel, transport sur place.',
    '6G0Pr'#130'parer les cartons de table et les cadeaux des invit'#130's|Un carton par invit'#130', selon le plan de tables.',
    '6D0Planifier la r'#130'p'#130'tition de la c'#130'r'#130'monie|Date, heure, pr'#130'sence du cort'#138'ge et de l''officiant.',
    '6A0Pr'#130'parer une trousse d''urgence|Couture, maquillage, m'#130'dicaments, '#130'pingles, collation.',
    '7I0R'#130'cup'#130'rer la robe et les tenues|V'#130'rifiez chaque pi'#138'ce et les accessoires.',
    '7D0R'#130'p'#130'tition de la c'#130'r'#130'monie|Entr'#130'es, places de chacun, lectures, sortie.',
    '7J0Confirmer les heures d''arriv'#130'e des prestataires|Dernier appel '#133' chacun ; donnez un contact sur place.',
    '7B0Pr'#130'parer les enveloppes des soldes et pourboires|Une enveloppe par prestataire, confi'#130'e '#133' un t'#130'moin.',
    '7A0Pr'#130'parer les valises de la lune de miel|Documents de voyage, billets, adaptateurs.',
    '7E0Livrer la d'#130'coration '#133' la salle|Avec la liste de ce qui va sur chaque table.',
    '7A0Se reposer et d'#130'l'#130'guer|Confiez les derniers d'#130'tails aux t'#130'moins.',
    '8I0Coiffure et maquillage|Pr'#130'voyez une marge pour les photos des pr'#130'paratifs.',
    '8J0Photos des pr'#130'paratifs|Robe, alliances, bouquet, d'#130'tails.',
    '8D0C'#130'r'#130'monie|'#144'change des consentements et des alliances.',
    '8J0Photos du couple et des familles|Liste des groupes de photos remise au photographe.',
    '8E0Cocktail et accueil des invit'#130's|Livre d''or, plan de tables '#133' l''entr'#130'e.',
    '8F0Repas et discours|Discours des t'#130'moins et des parents.',
    '8E0Premi'#138're danse et ouverture du bal|La chanson choisie, puis la soir'#130'e.',
    '8F0Coupe du g'#131'teau|Photo et service du g'#131'teau.',
    '9H0Envoyer les cartes de remerciement|Dans les deux '#133' trois mois qui suivent le mariage.',
    '9C0Changer le nom ou l''adresse|Si voulu : permis de conduire, assurance maladie, banques, employeur.',
    '9I0Faire nettoyer et conserver la robe|Nettoyage professionnel et bo'#140'te de conservation.',
    '9J0Commander l''album photo|Choisissez les photos et les tirages pour les parents.',
    '9B0Payer les soldes des prestataires|Notez chaque paiement dans la page Budget.',
    '9J0Retourner les locations|Habit, vaisselle, d'#130'coration, mat'#130'riel lou'#130'.',
    '9J0Laisser un avis aux prestataires|Un mot de remerciement et un avis aident les autres couples.',
    '9C0Obtenir la copie de l''acte de mariage|Au Qu'#130'bec : Directeur de l'''#130'tat civil ; en France : mairie du mariage.',
    '2A0Choisir les alliances (style)|Or, platine, gravure : comparez les bijoutiers.',
    '5H0Pr'#130'parer le livre d''or|Livre, stylos et pr'#130'sentation '#133' l''entr'#130'e de la salle.',
    '6B0Faire le point sur le budget|Comparez le pr'#130'vu et le r'#130'el ; ajustez les derniers achats.',
    '1A0Choisir la liste de cadeaux|Liste dans un magasin ou cagnotte pour la lune de miel.',
    '7C0Confier les alliances et les documents au t'#130'moin|Alliances, licence ou dossier, enveloppes.',
    '3K0Choisir le style des centres de table|Fleurs, chandelles, hauteur, nombre de tables.',
    '4H0Pr'#130'parer les petits cadeaux des invit'#130's|Drag'#130'es, bougies ou sachets de graines : un souvenir '#133' chaque place.'
  );

  PerName : Array[0..NPER - 1] Of String[30] = (
    '12 mois et plus avant', '9 '#133' 12 mois avant', '6 '#133' 9 mois avant', '4 '#133' 6 mois avant', '2 '#133' 4 mois avant',
    '1 '#133' 2 mois avant', '2 '#133' 4 semaines avant', 'La derni'#138're semaine', 'Le jour J', 'Apr'#138's le mariage');
  PerShort : Array[0..NPER - 1] Of String[13] = (
    '12 mois et +', '9 '#133' 12 mois', '6 '#133' 9 mois', '4 '#133' 6 mois', '2 '#133' 4 mois', '1 '#133' 2 mois', '2 '#133' 4 sem.',
    'Dern. semaine', 'Jour J', 'Apr'#138's');
  { echeance : jours apres (+) ou avant (-) le mariage, a la fin de la periode }
  PerDays : Array[0..NPER - 1] Of LongInt = (-365, -270, -182, -120, -60, -30, -14, -2, 0, 60);
  CatName : Array[0..NCAT - 1] Of String[14] = (
    'Organisation', 'Budget', 'Administratif', 'C'#130'r'#130'monie', 'R'#130'ception', 'Repas', 'Invit'#130's', 'Faire-part',
    'Tenues', 'Prestataires', 'D'#130'coration', 'Lune de miel');
  StName : Array[0..3] Of String[14] = ('Non commenc'#130'e', 'En cours', 'Compl'#130't'#130'e', 'Sans objet');
  FiltName : Array[0..5] Of String[16] = ('Tous statuts', 'Non commenc'#130'es', 'En cours', 'Compl'#130't'#130'es', 'En retard',
    'Sans objet');
  { types de ceremonie et besoins (1 religieuse, 2 civile, 4 laique) }
  CerName : Array[0..NCER - 1] Of String[40] = (
    'Religieuse : '#130'glise catholique', 'Religieuse : '#130'glise protestante', 'Religieuse : '#130'glise orthodoxe',
    'Religieuse : synagogue', 'Religieuse : mosqu'#130'e', 'Religieuse : autre tradition',
    'Civile : palais de justice', 'Civile : mairie (h'#147'tel de ville)', 'Civile : c'#130'l'#130'brant d'#130'sign'#130,
    'La'#139'que (symbolique)', 'Civile et religieuse');
  CerMaskT : Array[0..NCER - 1] Of LongInt = (1, 1, 1, 1, 1, 1, 2, 2, 2, 4, 3);
  { documents requis : texte et types concernes }
  DocName : Array[0..NDOC - 1] Of String[60] = (
    'Actes de naissance des deux futurs '#130'poux', 'Pi'#138'ces d''identit'#130' avec photo', 'Preuve de domicile',
    'Certificat de bapt'#136'me r'#130'cent (moins de 6 mois)', 'Certificat de confirmation',
    'Attestation de pr'#130'paration au mariage', 'Lettre de la paroisse d''origine',
    'Publication des bans', 'Jugement de divorce ou acte de d'#130'c'#138's (s''il y a lieu)',
    'Nom et coordonn'#130'es des t'#130'moins', 'Contrat de mariage chez le notaire (facultatif)',
    'Texte de la c'#130'r'#130'monie et des voeux', 'Dispense (mariage de deux confessions)');
  DocMask : Array[0..NDOC - 1] Of LongInt = (3, 7, 2, 1, 1, 1, 1, 3, 3, 7, 3, 7, 1);
  RoleName : Array[0..2] Of String[12] = ('Mari'#130'e', 'Mari'#130, 'Conjoint(e)');
  CoteName : Array[0..2] Of String[10] = ('Personne 1', 'Personne 2', 'Commun');
  GrpName : Array[0..4] Of String[10] = ('Famille', 'Amis', 'Coll'#138'gues', 'Voisins', 'Autre');
  RepName : Array[0..2] Of String[10] = ('En attente', 'Confirm'#130, 'Refus'#130);
  GFiltName : Array[0..6] Of String[18] = ('Tous les invit'#130's', 'En attente', 'Confirm'#130's', 'Refus'#130's',
    'Faire-part '#133' env.', 'Sans table', 'Merci '#133' envoyer');
  GSortName : Array[0..4] Of String[14] = ('Tri : nom', 'Tri : c'#147't'#130, 'Tri : groupe', 'Tri : r'#130'ponse',
    'Tri : table');
  BCatName : Array[0..NBCAT - 1] Of String[24] = (
    'C'#130'r'#130'monie', 'Salle', 'Traiteur et boissons', 'Tenues', 'Photo et vid'#130'o', 'Fleurs et d'#130'coration',
    'Musique', 'Faire-part et papeterie', 'Alliances', 'Transport', 'H'#130'bergement', 'Lune de miel', 'Divers');
  VTName : Array[0..NVT - 1] Of String[22] = (
    'Photographe', 'Vid'#130'aste', 'Fleuriste', 'DJ ou musiciens', 'P'#131'tissier (g'#131'teau)', 'Coiffure et maquillage',
    'Transport', 'Location', 'Officiant', 'H'#130'bergement', 'Traiteur', 'Salle', 'Autre');
  VStName : Array[0..2] Of String[16] = ('Non contact'#130, 'Devis, en cours', 'R'#130'serv'#130);
  DStName : Array[0..2] Of String[16] = ('Non choisi', 'En cours', 'Pr'#136't');
  ServName : Array[0..3] Of String[22] = ('Repas assis', 'Buffet', 'Cocktail d'#140'natoire', 'Service familial');
  MenuName : Array[0..9] Of String[22] = (
    'Cocktail, amuse-bouche', 'Entr'#130'e', 'Potage', 'Plat 1', 'Plat 2', 'Plat 3 (v'#130'g'#130'tarien)', 'Dessert',
    'G'#131'teau de noces', 'Vins et boissons', 'Repas des enfants');
  HDocName : Array[0..NHDOC - 1] Of String[34] = (
    'Passeports valides', 'Visa ou autorisation de voyage', 'Billets d''avion', 'R'#130'servation de l''h'#147'tel',
    'Assurance voyage', 'Vaccins', 'Devises et cartes', 'Location de voiture', 'Valises pr'#130'par'#130'es',
    'Garde des animaux et de la maison');
  FpKName : Array[0..NFPK - 1] Of String[18] = ('Faire-part', 'R'#130'servez la date', 'Remerciements');
  NMOD = 5;
  ModName : Array[0..NMOD - 1] Of String[12] = ('Classique', #144'l'#130'gant', 'Champ'#136'tre', 'Moderne', 'Romantique');
  MonName : Array[1..12] Of String[10] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin', 'juillet',
    'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  DayName : Array[0..6] Of String[10] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi');
  NumW : Array[0..19] Of String[10] = ('z'#130'ro', 'un', 'deux', 'trois', 'quatre', 'cinq', 'six', 'sept', 'huit', 'neuf',
    'dix', 'onze', 'douze', 'treize', 'quatorze', 'quinze', 'seize', 'dix-sept', 'dix-huit', 'dix-neuf');
  TenW : Array[2..6] Of String[10] = ('vingt', 'trente', 'quarante', 'cinquante', 'soixante');
  PageName : Array[0..NPAGE - 1] Of String[20] = (
    'Tableau de bord', 'Les mari'#130's', 'C'#130'r'#130'monie', #144'tapes', 'Faire-part', 'Tenues',
    'Repas et r'#130'ception', 'Invit'#130's', 'Budget', 'Prestataires', 'Jour J', 'Lune de miel', 'Apr'#138's le mariage');
  { horaire type du jour J }
  NHDEF = 13;
  HourDef : Array[0..NHDEF - 1] Of String[60] = (
    '10:00 Coiffure et maquillage', '12:30 Photos des pr'#130'paratifs', '14:15 D'#130'part vers la c'#130'r'#130'monie',
    '15:00 C'#130'r'#130'monie', '16:00 Photos du couple et des familles', '17:00 Cocktail', '18:30 Entr'#130'e des mari'#130's',
    '19:00 Souper', '20:30 Discours des t'#130'moins', '21:00 Premi'#138're danse et ouverture du bal',
    '22:00 Coupe du g'#131'teau', '23:30 Buffet de fin de soir'#130'e', '01:00 Fin de la soir'#130'e');
  { cosinus et sinus (x 1000) de 0 a 360 degres par pas de 15 }
  CosT : Array[0..24] Of LongInt = (1000, 966, 866, 707, 500, 259, 0, -259, -500, -707, -866, -966, -1000,
    -966, -866, -707, -500, -259, 0, 259, 500, 707, 866, 966, 1000);

Type
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps, MenuHw : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  NormTab : Array[0..255] Of Char;
  TestMode : Boolean;
  { page courante }
  Page, PArg, Top, NL, SelArg, ShowTree, ShowNA : LongInt;
  PTitle, PSub : String;
  Hist, HistA : Array[0..MAXHIST - 1] Of LongInt;
  NHist : LongInt;
  { lignes de la page }
  LKind, LX, LClr, LArg, LBul, LLab : Array[0..MAXL - 1] Of LongInt;
  LTxt : Array[0..MAXL - 1] Of String[100];
  { tampon de mise en lignes }
  WB : Array[0..4095] Of Byte;
  WBLen : LongInt;
  FL : Array[0..15] Of String[100];
  FLLab : Array[0..15] Of LongInt;
  NFL : LongInt;
  { arbre du sommaire }
  SecOpen : Array[0..NPAGE - 1] Of LongInt;
  NR, TreeTop : LongInt;
  RKind, RSec, RPage, RArg : Array[0..MAXR - 1] Of LongInt;
  RTxt : Array[0..MAXR - 1] Of String[30];
  { bande d'outils }
  Btn, BtnCmd : Array[0..NBTN - 1] Of LongInt;
  CbA, CbB, EfFind, CbAKind, CbBKind, InFill : LongInt;
  StFilt, StCat, GFilt, GSort, FpKind : LongInt;
  StFind, GFind : String[60];
  Today : LongInt;
  { --- le plan --- }
  PPre, PNom : Array[0..1] Of String[30];
  PRole : Array[0..1] Of LongInt;
  PTel : Array[0..1] Of String[24];
  PMail : Array[0..1] Of String[44];
  PPar : Array[0..1] Of String[64];
  CAdr : String[80];
  Tem : Array[0..3] Of String[40];
  WDate, WTime, InvVise, Budget : LongInt;
  Theme, Colors : String[44];
  { ceremonie }
  CerType, CerHeure, CerBans, DocOk, NOrd, OrdAuto : LongInt;
  CerLieu, CerOff : String[60];
  CerAdr : String[80];
  CerDuree : String[24];
  CerMus, CerLect : String[100];
  CerAll : String[80];
  OrdTxt : Array[0..MAXORD - 1] Of String[60];
  { etapes }
  NSt : LongInt;
  StTit : Array[0..MAXST - 1] Of String[60];
  StPer, StCat_, StNeed, StStd, StStat, StEch : Array[0..MAXST - 1] Of LongInt;
  StNote : Array[0..MAXST - 1] Of String[120];
  StDesc : Array[0..MAXST - 1] Of String[150];
  { invites }
  NG : LongInt;
  GNom : Array[0..MAXG - 1] Of String[40];
  GAdr : Array[0..MAXG - 1] Of String[64];
  GRestr : Array[0..MAXG - 1] Of String[30];
  GCote, GGrp, GAd, GEnf, GEnv, GRep, GRepas, GTab, GOrd : Array[0..MAXG - 1] Of LongInt;
  { budget }
  NE : LongInt;
  ECat, EPrev, EReel, EVers : Array[0..MAXE - 1] Of LongInt;
  ELib : Array[0..MAXE - 1] Of String[40];
  ENote : Array[0..MAXE - 1] Of String[60];
  { prestataires }
  NV : LongInt;
  VType, VPrix, VAcpt, VCtr, VStat : Array[0..MAXV - 1] Of LongInt;
  VNom, VMail : Array[0..MAXV - 1] Of String[44];
  VTel : Array[0..MAXV - 1] Of String[24];
  VNote : Array[0..MAXV - 1] Of String[80];
  { tenues }
  NDr : LongInt;
  DPour, DPrix, DEs1, DEs2, DCue, DStat : Array[0..MAXD - 1] Of LongInt;
  DArt, DBout : Array[0..MAXD - 1] Of String[40];
  DRet : Array[0..MAXD - 1] Of String[60];
  { reception }
  SaNom, TrNom : String[50];
  SaAdr : String[80];
  TrTel : String[24];
  SaCap, SaPrix, TrCouv, Serv, RecHeure, NTab, TabCap : LongInt;
  TabNom : Array[0..MAXTAB] Of String[30];
  MenuTx : Array[0..9] Of String[60];
  { jour J }
  NHr : LongInt;
  HrTxt : Array[0..MAXH - 1] Of String[66];
  { lune de miel }
  LmDest, LmTrans : String[50];
  LmHotel : String[60];
  LmNote : String[100];
  LmDep, LmRet, LmOk : LongInt;
  { faire-part }
  FpModel, FpRsvp : LongInt;
  FpLn : Array[0..NFPK * MAXFPL - 1] Of String[64];
  FpN, FpAuto : Array[0..NFPK - 1] Of LongInt;
  { fichiers }
  FilePath, ExeDir, DefDir, LastDir, LoadMsg : String;
  Dirty : LongInt;
  Buf : Array[0..BUFSZ - 1] Of Byte;
  BufLen : LongInt;
  RepBuf : Array[0..BUFSZ - 1] Of Byte;
  RepLen : LongInt;
  InModal : LongInt;
  SortTrack : LongInt;     { indice suivi par SortSteps }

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
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(P, Lev, Buf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < 255) And (RdB(A + K) <> 0) Do
  Begin
    S := S + Chr(RdB(A + K));
    Inc(K);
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Pad2(V : LongInt) : String;
Begin
  If (V >= 0) And (V < 10) Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Bit(V, N : LongInt) : Boolean;
Begin
  Bit := ((V Shr N) And 1) <> 0;
End;

Function FileExists(S : String) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@B), 64) = 0;
End;

{ taille d'un fichier ; -1 absent, -2 repertoire }
Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte; K : LongInt;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  For K := 0 To 63 Do B[K] := 0;
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If N < 1 Then Cut := ''
  Else If Length(S) > N Then Cut := Copy(S, 1, MaxI(0, N - 1)) + '.'
  Else Cut := S;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 250) Do
  Begin
    S := S + C;
    Dec(N);
  End;
  Rep := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  S := Cut(S, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

{ premiere lettre en majuscule (lettres non accentuees seulement) }
Function CapFirst(S : String) : String;
Begin
  If (Length(S) > 0) And (S[1] >= 'a') And (S[1] <= 'z') Then S[1] := UpCase(S[1]);
  CapFirst := S;
End;

{ --- comparaison sans accents ni casse (page de codes 850) --- }

Procedure NS(C : LongInt; T : Char);
Begin
  NormTab[C] := T;
End;

Procedure InitNorm;
Var K : LongInt;
Begin
  For K := 0 To 255 Do NormTab[K] := Chr(K);
  For K := Ord('A') To Ord('Z') Do NormTab[K] := Chr(K + 32);
  NS(Ord('-'), ' '); NS(39, ' '); NS(Ord('.'), ' '); NS(Ord(','), ' ');
  NS(129, 'u'); NS(130, 'e'); NS(131, 'a'); NS(132, 'a'); NS(133, 'a'); NS(134, 'a'); NS(135, 'c');
  NS(136, 'e'); NS(137, 'e'); NS(138, 'e'); NS(139, 'i'); NS(140, 'i'); NS(141, 'i'); NS(142, 'a');
  NS(143, 'a'); NS(144, 'e'); NS(145, 'a'); NS(146, 'a'); NS(147, 'o'); NS(148, 'o'); NS(149, 'o');
  NS(150, 'u'); NS(151, 'u'); NS(152, 'y'); NS(153, 'o'); NS(154, 'u'); NS(128, 'c');
  NS(181, 'a'); NS(182, 'a'); NS(183, 'a'); NS(210, 'e'); NS(211, 'e'); NS(212, 'e'); NS(215, 'i');
  NS(226, 'o');
End;

{ minuscules sans accents, espaces reduits }
Function NormS(S : String) : String;
Var K : LongInt; R : String; C : Char;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := NormTab[Ord(S[K])];
    If (C <> ' ') Or ((R <> '') And (R[Length(R)] <> ' ')) Then R := R + C;
  End;
  While (R <> '') And (R[Length(R)] = ' ') Do Delete(R, Length(R), 1);
  NormS := R;
End;

{ Needle (deja normalise) dans Hay ? }
Function Contains(Hay, Needle : String) : Boolean;
Begin
  If Needle = '' Then Contains := True
  Else Contains := Pos(Needle, NormS(Hay)) > 0;
End;

Function ValI(S : String; Var V : LongInt) : Boolean;
Var K : LongInt; Neg : Boolean;
Begin
  ValI := False;
  V := 0;
  S := Trim(S);
  If S = '' Then Exit;
  Neg := S[1] = '-';
  If Neg Then Delete(S, 1, 1);
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    If V < 100000000 Then V := V * 10 + Ord(S[K]) - 48;
  End;
  If Neg Then V := -V;
  ValI := True;
End;

Function IntOf(S : String) : LongInt;
Var V : LongInt;
Begin
  If ValI(S, V) Then IntOf := V Else IntOf := 0;
End;

{ ==================================================================== }
{ Dates (numero de jour : jours depuis le 1er janvier 1970)             }
{ ==================================================================== }

Function DayNum(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe, Mp : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mp := M - 3 Else Mp := M + 9;
  Doy := (153 * Mp + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DayNum := Era * 146097 + Doe - 719468;
End;

Procedure FromDay(N : LongInt; Var Y, M, D : LongInt);
Var Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z_ := N + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

{ 0 dimanche .. 6 samedi }
Function WeekDay(N : LongInt) : LongInt;
Begin
  WeekDay := ((N Mod 7) + 11) Mod 7;
End;

Function ValidDate(Y, M, D : LongInt) : Boolean;
Var Y2, M2, D2 : LongInt;
Begin
  ValidDate := False;
  If (Y < 1900) Or (Y > 2200) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Exit;
  FromDay(DayNum(Y, M, D), Y2, M2, D2);
  ValidDate := (Y2 = Y) And (M2 = M) And (D2 = D);
End;

Function DStr(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DStr := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DStr := Pad2(D) + '/' + Pad2(M) + '/' + IStr(Y);
End;

Function DShort(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DShort := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DShort := Pad2(D) + '/' + Pad2(M) + '/' + Pad2(Y Mod 100);
End;

Function DIso(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DIso := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DIso := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D);
End;

{ "samedi 19 juin 2027" }
Function DLong(N : LongInt) : String;
Var Y, M, D : LongInt; S : String;
Begin
  If N = 0 Then
  Begin
    DLong := '(date '#133' fixer)';
    Exit;
  End;
  FromDay(N, Y, M, D);
  If D = 1 Then S := '1er' Else S := IStr(D);
  DLong := DayName[WeekDay(N)] + ' ' + S + ' ' + MonName[M] + ' ' + IStr(Y);
End;

{ "19 juin 2027" }
Function DMed(N : LongInt) : String;
Var Y, M, D : LongInt; S : String;
Begin
  If N = 0 Then
  Begin
    DMed := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  If D = 1 Then S := '1er' Else S := IStr(D);
  DMed := S + ' ' + MonName[M] + ' ' + IStr(Y);
End;

{ AAAA-MM-JJ, JJ/MM/AAAA ou JJ-MM-AAAA ; vide : N = 0 }
Function ParseDate(S : String; Var N : LongInt) : Boolean;
Var P : Array[0..2] Of LongInt; K, J, Y, M, D : LongInt;
Begin
  ParseDate := False;
  S := Trim(S);
  N := 0;
  If S = '' Then
  Begin
    ParseDate := True;
    Exit;
  End;
  For K := 0 To 2 Do P[K] := -1;
  J := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If P[J] < 0 Then P[J] := 0;
      If P[J] < 100000 Then P[J] := P[J] * 10 + Ord(S[K]) - 48;
    End
    Else If (S[K] = '-') Or (S[K] = '/') Or (S[K] = '.') Or (S[K] = ' ') Then
    Begin
      If P[J] >= 0 Then Inc(J);
      If J > 2 Then Exit;
    End
    Else Exit;
  If (P[0] < 0) Or (P[1] < 0) Or (P[2] < 0) Then Exit;
  If P[0] > 31 Then
  Begin
    Y := P[0]; M := P[1]; D := P[2];
  End
  Else
  Begin
    D := P[0]; M := P[1]; Y := P[2];
    If Y < 100 Then Y := Y + 2000;
  End;
  If Not ValidDate(Y, M, D) Then Exit;
  N := DayNum(Y, M, D);
  ParseDate := True;
End;

{ heures en minutes depuis minuit ; -1 : pas d'heure }
Function TStr(M : LongInt) : String;
Begin
  If M < 0 Then TStr := '' Else TStr := Pad2(M Div 60) + ':' + Pad2(M Mod 60);
End;

{ "15 h 30" }
Function TLong(M : LongInt) : String;
Begin
  If M < 0 Then TLong := ''
  Else If M Mod 60 = 0 Then TLong := IStr(M Div 60) + ' h'
  Else TLong := IStr(M Div 60) + ' h ' + Pad2(M Mod 60);
End;

{ HH:MM, HHhMM, HH h MM ou HH ; vide : -1 }
Function ParseTime(S : String; Var M : LongInt) : Boolean;
Var K, H, Mi, J : LongInt;
Begin
  ParseTime := False;
  S := Trim(S);
  M := -1;
  If S = '' Then
  Begin
    ParseTime := True;
    Exit;
  End;
  H := -1; Mi := -1; J := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If J = 0 Then
      Begin
        If H < 0 Then H := 0;
        H := H * 10 + Ord(S[K]) - 48;
      End
      Else
      Begin
        If Mi < 0 Then Mi := 0;
        Mi := Mi * 10 + Ord(S[K]) - 48;
      End;
    End
    Else If (S[K] = ':') Or (S[K] = 'h') Or (S[K] = 'H') Then J := 1
    Else If S[K] <> ' ' Then Exit;
  If Mi < 0 Then Mi := 0;
  If (H < 0) Or (H > 23) Or (Mi > 59) Then Exit;
  M := H * 60 + Mi;
  ParseTime := True;
End;

Procedure InitToday;
Var D : Array[0..15] Of Byte; K : LongInt;
Begin
  For K := 0 To 15 Do D[K] := 0;
  Dummy := DosGetDateTime(LongInt(@D));
  K := D[6] Or (D[7] Shl 8);
  If ValidDate(K, D[5], D[4]) Then Today := DayNum(K, D[5], D[4])
  Else Today := DayNum(2026, 1, 1);
End;

{ ==================================================================== }
{ Nombres et dates en toutes lettres                                    }
{ ==================================================================== }

{ 0 .. 99 }
Function Num99(N : LongInt; Fem : Boolean) : String;
Var T, U : LongInt; S : String;
Begin
  If N < 20 Then
  Begin
    S := NumW[N];
    If Fem And (N = 1) Then S := 'une';
  End
  Else
  Begin
    T := N Div 10; U := N Mod 10;
    If (T = 7) Or (T = 9) Then
    Begin
      If T = 7 Then S := 'soixante' Else S := 'quatre-vingt';
      If (T = 7) And (U = 1) Then S := S + ' et onze'
      Else S := S + '-' + NumW[10 + U];
    End
    Else If T = 8 Then
    Begin
      If U = 0 Then S := 'quatre-vingts' Else S := 'quatre-vingt-' + NumW[U];
      If Fem And (U = 1) Then S := 'quatre-vingt-une';
    End
    Else
    Begin
      S := TenW[T];
      If U = 1 Then
      Begin
        If Fem Then S := S + ' et une' Else S := S + ' et un';
      End
      Else If U > 0 Then S := S + '-' + NumW[U];
    End;
  End;
  Num99 := S;
End;

{ 0 .. 999999 (orthographe traditionnelle) }
Function NumFr(N : LongInt) : String;
Var M, C, R : LongInt; S : String;
Begin
  If N = 0 Then
  Begin
    NumFr := 'z'#130'ro';
    Exit;
  End;
  S := '';
  M := N Div 1000; R := N Mod 1000;
  If M > 0 Then
  Begin
    If M = 1 Then S := 'mille' Else S := NumFr(M) + ' mille';
    { "deux cents mille" -> "deux cent mille" }
    If (Length(S) > 12) And (Copy(S, Length(S) - 10, 11) = 'cents mille') Then
      S := Copy(S, 1, Length(S) - 11) + 'cent mille';
  End;
  C := R Div 100; R := R Mod 100;
  If C > 0 Then
  Begin
    If S <> '' Then S := S + ' ';
    If C = 1 Then S := S + 'cent' Else S := S + NumW[C] + ' cent';
    If (C > 1) And (R = 0) Then S := S + 's';
  End;
  If R > 0 Then
  Begin
    If S <> '' Then S := S + ' ';
    S := S + Num99(R, False);
  End;
  NumFr := S;
End;

{ "samedi dix-neuf juin deux mille vingt-sept" }
Function DateLettres(N : LongInt) : String;
Var Y, M, D : LongInt; S : String;
Begin
  If N = 0 Then
  Begin
    DateLettres := '(date '#133' fixer)';
    Exit;
  End;
  FromDay(N, Y, M, D);
  If D = 1 Then S := 'premier' Else S := Num99(D, False);
  DateLettres := DayName[WeekDay(N)] + ' ' + S + ' ' + MonName[M] + ' ' + NumFr(Y);
End;

{ "quinze heures trente", "midi", "minuit et quart"... }
Function HeureLettres(M : LongInt) : String;
Var H, Mi : LongInt; S : String;
Begin
  If M < 0 Then
  Begin
    HeureLettres := '';
    Exit;
  End;
  H := M Div 60; Mi := M Mod 60;
  If H = 12 Then S := 'midi'
  Else If H = 0 Then S := 'minuit'
  Else If H = 1 Then S := 'une heure'
  Else S := Num99(H, True) + ' heures';
  If Mi > 0 Then
  Begin
    If (Mi = 15) And ((H = 12) Or (H = 0)) Then S := S + ' et quart'
    Else If (Mi = 30) And ((H = 12) Or (H = 0)) Then S := S + ' et demie'
    Else S := S + ' ' + Num99(Mi, True);
  End;
  HeureLettres := S;
End;

{ ==================================================================== }
{ Montants (cents)                                                      }
{ ==================================================================== }

{ "12 345,67 $" }
Function Money(C : LongInt) : String;
Var A, B : LongInt; S, T : String; Neg : Boolean;
Begin
  Neg := C < 0;
  If Neg Then C := -C;
  A := C Div 100; B := C Mod 100;
  S := IStr(A); T := '';
  While Length(S) > 3 Do
  Begin
    T := ' ' + Copy(S, Length(S) - 2, 3) + T;
    S := Copy(S, 1, Length(S) - 3);
  End;
  S := S + T + ',' + Pad2(B) + ' $';
  If Neg Then S := '-' + S;
  Money := S;
End;

{ sans les cents quand ils sont nuls : "35 000 $" }
Function MoneyR(C : LongInt) : String;
Var S : String;
Begin
  S := Money(C);
  If (C Mod 100) = 0 Then S := Copy(S, 1, Length(S) - 5) + ' $';
  MoneyR := S;
End;

{ "1234.5", "1 234,50 $", "1234" ; vide : 0 }
Function ParseMoney(S : String; Var C : LongInt) : Boolean;
Var K, A, B, Nb, Dec_ : LongInt; Neg : Boolean;
Begin
  ParseMoney := False;
  C := 0;
  A := 0; B := 0; Nb := 0; Dec_ := 0; Neg := False;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If Dec_ = 0 Then
      Begin
        If A > 20000000 Then Exit;
        A := A * 10 + Ord(S[K]) - 48;
      End
      Else If Nb < 2 Then
      Begin
        B := B * 10 + Ord(S[K]) - 48;
        Inc(Nb);
      End;
    End
    Else If (S[K] = ',') Or (S[K] = '.') Then
    Begin
      If Dec_ <> 0 Then Exit;
      Dec_ := 1;
    End
    Else If S[K] = '-' Then Neg := True
    Else If (S[K] <> ' ') And (S[K] <> '$') Then Exit;
  If Nb = 1 Then B := B * 10;
  C := A * 100 + B;
  If Neg Then C := -C;
  ParseMoney := True;
End;

Function Pct(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then Pct := 0 Else Pct := (A * 100) Div B;
End;

{ ==================================================================== }
{ Le plan : etapes, invites, budget                                     }
{ ==================================================================== }

Function PName(K : LongInt) : String;
Var S : String;
Begin
  S := PPre[K];
  If S = '' Then S := RoleName[PRole[K]] + ' ' + IStr(K + 1);
  PName := S;
End;

{ "de Marc" ou "d'Isabelle" }
Function DeNom(S : String) : String;
Var C : Char;
Begin
  If S = '' Then C := ' ' Else C := UpCase(S[1]);
  If (C = 'A') Or (C = 'E') Or (C = 'I') Or (C = 'O') Or (C = 'U') Or (C = 'Y') Or (C = 'H') Or (S[1] = #144) Or
     (S[1] = #130) Then DeNom := 'd''' + S
  Else DeNom := 'de ' + S;
End;

Function PFull(K : LongInt) : String;
Begin
  If (PPre[K] = '') And (PNom[K] = '') Then PFull := RoleName[PRole[K]] + ' ' + IStr(K + 1)
  Else PFull := Trim(PPre[K] + ' ' + PNom[K]);
End;

{ "Isabelle et Marc-Antoine" }
Function CoupleNames : String;
Begin
  CoupleNames := PName(0) + ' et ' + PName(1);
End;

Function CerMask : LongInt;
Begin
  If (CerType < 0) Or (CerType >= NCER) Then CerMask := 0 Else CerMask := CerMaskT[CerType];
End;

Function StActive(I : LongInt) : Boolean;
Begin
  StActive := (StNeed[I] = 0) Or ((StNeed[I] And CerMask) <> 0);
End;

Function StDue(I : LongInt) : LongInt;
Begin
  If StEch[I] <> 0 Then StDue := StEch[I]
  Else If WDate <> 0 Then StDue := WDate + PerDays[StPer[I]]
  Else StDue := 0;
End;

Function StLate(I : LongInt) : Boolean;
Var D : LongInt;
Begin
  StLate := False;
  If Not StActive(I) Then Exit;
  If (StStat[I] = ST_DONE) Or (StStat[I] = ST_NA) Then Exit;
  D := StDue(I);
  StLate := (D <> 0) And (D < Today);
End;

{ comptes des etapes actives d'une periode (-1 : toutes) ; Tot ne compte
  pas les etapes sans objet }
Procedure StCount(Per : LongInt; Var Tot, Done, Doing, Todo, NA, Late : LongInt);
Var I : LongInt;
Begin
  Tot := 0; Done := 0; Doing := 0; Todo := 0; NA := 0; Late := 0;
  For I := 0 To NSt - 1 Do
    If StActive(I) And ((Per < 0) Or (StPer[I] = Per)) Then
    Begin
      Case StStat[I] Of
        ST_DONE : Inc(Done);
        ST_DOING : Inc(Doing);
        ST_NA : Inc(NA);
      Else Inc(Todo);
      End;
      If StStat[I] <> ST_NA Then Inc(Tot);
      If StLate(I) Then Inc(Late);
    End;
End;

Function Progress : LongInt;
Var T, D, G, O, N, L : LongInt;
Begin
  StCount(-1, T, D, G, O, N, L);
  Progress := Pct(D, T);
End;

Function StPastille(I : LongInt) : LongInt;
Begin
  If StLate(I) Then
  Begin
    StPastille := 6;    { PS_LATE }
    Exit;
  End;
  Case StStat[I] Of
    ST_DONE : StPastille := PS_DONE;
    ST_DOING : StPastille := PS_DOING;
    ST_NA : StPastille := PS_NA;
  Else StPastille := PS_TODO;
  End;
End;

Function DaysLeft : LongInt;
Begin
  If WDate = 0 Then DaysLeft := 0 Else DaysLeft := WDate - Today;
End;

Function DaysText : String;
Var N : LongInt;
Begin
  N := DaysLeft;
  If WDate = 0 Then DaysText := 'Date du mariage '#133' fixer'
  Else If N > 1 Then DaysText := 'J-' + IStr(N) + ' (' + IStr(N) + ' jours)'
  Else If N = 1 Then DaysText := 'Demain !'
  Else If N = 0 Then DaysText := 'C''est aujourd''hui !'
  Else DaysText := 'Mari'#130's depuis ' + IStr(-N) + ' jour(s)';
End;

{ --- invites --- }

Function GPers(I : LongInt) : LongInt;
Begin
  GPers := GAd[I] + GEnf[I];
End;

{ personnes invitees, confirmees, en attente, refusees ; adultes et
  enfants confirmes }
Procedure GCount(Var Pers, Yes, Wait, No, YAd, YEnf : LongInt);
Var I : LongInt;
Begin
  Pers := 0; Yes := 0; Wait := 0; No := 0; YAd := 0; YEnf := 0;
  For I := 0 To NG - 1 Do
  Begin
    Pers := Pers + GPers(I);
    Case GRep[I] Of
      1 :
        Begin
          Yes := Yes + GPers(I);
          YAd := YAd + GAd[I];
          YEnf := YEnf + GEnf[I];
        End;
      2 : No := No + GPers(I);
    Else Wait := Wait + GPers(I);
    End;
  End;
End;

Function GSentCount(B : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To NG - 1 Do
    If (GEnv[I] And B) <> 0 Then Inc(N);
  GSentCount := N;
End;

{ personnes placees a la table T }
Function TabCount(T : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To NG - 1 Do
    If (GTab[I] = T) And (GRep[I] <> 2) Then N := N + GPers(I);
  TabCount := N;
End;

Function TabName(T : LongInt) : String;
Begin
  If (T >= 1) And (T <= MAXTAB) And (TabNom[T] <> '') Then TabName := 'Table ' + IStr(T) + ' - ' + TabNom[T]
  Else TabName := 'Table ' + IStr(T);
End;

{ --- budget --- }

Procedure BTotals(Var Prev, Reel, Vers : LongInt);
Var I : LongInt;
Begin
  Prev := 0; Reel := 0; Vers := 0;
  For I := 0 To NE - 1 Do
  Begin
    Prev := Prev + EPrev[I];
    Reel := Reel + EReel[I];
    Vers := Vers + EVers[I];
  End;
End;

{ depense engagee d'un poste : le reel s'il est connu, sinon le prevu }
Function ECost(I : LongInt) : LongInt;
Begin
  If EReel[I] <> 0 Then ECost := EReel[I] Else ECost := EPrev[I];
End;

Function ERest(I : LongInt) : LongInt;
Begin
  ERest := ECost(I) - EVers[I];
End;

{ ==================================================================== }
{ Nouveau plan, plan d'exemple                                          }
{ ==================================================================== }

Procedure AddStd(K : LongInt);
Var S : String; P : LongInt;
Begin
  If NSt >= MAXST Then Exit;
  S := StdTab[K];
  StPer[NSt] := Ord(S[1]) - 48;
  StCat_[NSt] := Ord(S[2]) - 65;
  Case S[3] Of
    'R' : StNeed[NSt] := 1;
    'C' : StNeed[NSt] := 2;
    'L' : StNeed[NSt] := 4;
  Else StNeed[NSt] := 0;
  End;
  P := Pos('|', S);
  StTit[NSt] := Copy(S, 4, P - 4);
  StDesc[NSt] := Copy(S, P + 1, 150);
  StStd[NSt] := K;
  StStat[NSt] := ST_TODO;
  StEch[NSt] := 0;
  StNote[NSt] := '';
  Inc(NSt);
End;

Function StdDesc(K : LongInt) : String;
Var S : String;
Begin
  If (K < 0) Or (K >= NSTD) Then
  Begin
    StdDesc := '';
    Exit;
  End;
  S := StdTab[K];
  StdDesc := Copy(S, Pos('|', S) + 1, 150);
End;

{ etapes dans l'ordre des periodes (tri stable par insertion) }
Procedure SortSteps;
Var I, J : LongInt; T60 : String[60]; T120 : String[120]; T150 : String[150];
  A, B, C, D, E, F : LongInt;
Begin
  For I := 1 To NSt - 1 Do
  Begin
    J := I;
    While (J > 0) And (StPer[J - 1] > StPer[J]) Do
    Begin
      T60 := StTit[J]; StTit[J] := StTit[J - 1]; StTit[J - 1] := T60;
      T120 := StNote[J]; StNote[J] := StNote[J - 1]; StNote[J - 1] := T120;
      T150 := StDesc[J]; StDesc[J] := StDesc[J - 1]; StDesc[J - 1] := T150;
      A := StPer[J]; StPer[J] := StPer[J - 1]; StPer[J - 1] := A;
      B := StCat_[J]; StCat_[J] := StCat_[J - 1]; StCat_[J - 1] := B;
      C := StNeed[J]; StNeed[J] := StNeed[J - 1]; StNeed[J - 1] := C;
      D := StStd[J]; StStd[J] := StStd[J - 1]; StStd[J - 1] := D;
      E := StStat[J]; StStat[J] := StStat[J - 1]; StStat[J - 1] := E;
      F := StEch[J]; StEch[J] := StEch[J - 1]; StEch[J - 1] := F;
      If SortTrack = J Then SortTrack := J - 1 Else If SortTrack = J - 1 Then SortTrack := J;
      Dec(J);
    End;
  End;
End;

Procedure AddExp(C : LongInt; L : String; P, R, V : LongInt);
Begin
  If NE >= MAXE Then Exit;
  ECat[NE] := C; ELib[NE] := L; EPrev[NE] := P; EReel[NE] := R; EVers[NE] := V; ENote[NE] := '';
  Inc(NE);
End;

Procedure AddDress(P : LongInt; A, B : String; Pr, St : LongInt);
Begin
  If NDr >= MAXD Then Exit;
  DPour[NDr] := P; DArt[NDr] := A; DBout[NDr] := B; DPrix[NDr] := Pr; DStat[NDr] := St;
  DEs1[NDr] := 0; DEs2[NDr] := 0; DCue[NDr] := 0; DRet[NDr] := '';
  Inc(NDr);
End;

{ articles types selon le role de chaque personne }
Procedure DefaultDress;
Var K : LongInt;
Begin
  NDr := 0;
  For K := 0 To 1 Do
    Case PRole[K] Of
      0 :
        Begin
          AddDress(K, 'Robe', '', 0, 0);
          AddDress(K, 'Voile', '', 0, 0);
          AddDress(K, 'Chaussures', '', 0, 0);
          AddDress(K, 'Bijoux', '', 0, 0);
          AddDress(K, 'Coiffure', '', 0, 0);
          AddDress(K, 'Maquillage', '', 0, 0);
          AddDress(K, 'Bouquet', '', 0, 0);
        End;
      1 :
        Begin
          AddDress(K, 'Habit ou complet', '', 0, 0);
          AddDress(K, 'Chemise', '', 0, 0);
          AddDress(K, 'Cravate ou noeud papillon', '', 0, 0);
          AddDress(K, 'Chaussures', '', 0, 0);
          AddDress(K, 'Boutonni'#138're', '', 0, 0);
        End;
    Else
      Begin
        AddDress(K, 'Tenue', '', 0, 0);
        AddDress(K, 'Chaussures', '', 0, 0);
        AddDress(K, 'Accessoires', '', 0, 0);
        AddDress(K, 'Coiffure', '', 0, 0);
        AddDress(K, 'Boutonni'#138're ou bouquet', '', 0, 0);
      End;
    End;
  AddDress(2, 'Robes des demoiselles d''honneur', '', 0, 0);
  AddDress(2, 'Habits des gar'#135'ons d''honneur', '', 0, 0);
  AddDress(2, 'Tenue de la bouqueti'#138're', '', 0, 0);
  AddDress(2, 'Tenue du porteur des alliances', '', 0, 0);
End;

{ deroulement type de la ceremonie }
Procedure DefaultOrder;
Var M : LongInt;

  Procedure O(S : String);
  Begin
    If NOrd < MAXORD Then
    Begin
      OrdTxt[NOrd] := S;
      Inc(NOrd);
    End;
  End;

Begin
  NOrd := 0;
  M := CerMask;
  If (M And 1) <> 0 Then
  Begin
    O('Entr'#130'e des invit'#130's et des familles');
    O('Entr'#130'e du cort'#138'ge et des t'#130'moins');
    O('Entr'#130'e des futurs '#130'poux');
    O('Mot d''accueil de l''officiant');
    O('Lectures');
    O('Hom'#130'lie ou enseignement');
    O(#144'change des consentements');
    O('B'#130'n'#130'diction et '#130'change des alliances');
    O('Pri'#138're ou chant');
    O('Signature du registre');
    O('Sortie des mari'#130's');
  End
  Else If (M And 2) <> 0 Then
  Begin
    O('Accueil des invit'#130's');
    O('Entr'#130'e des futurs '#130'poux');
    O('Mot du c'#130'l'#130'brant');
    O('Lecture des articles du Code civil');
    O(#144'change des consentements');
    O(#144'change des alliances');
    O('Signature de l''acte de mariage');
    O('Sortie des mari'#130's');
  End
  Else If (M And 4) <> 0 Then
  Begin
    O('Accueil des invit'#130's');
    O('Entr'#130'e du cort'#138'ge');
    O('Mot de l''officiant');
    O('Histoire du couple');
    O('Lectures et t'#130'moignages');
    O('Voeux personnalis'#130's');
    O(#144'change des alliances');
    O('Rituel symbolique (sable, chandelle)');
    O('Sortie des mari'#130's');
  End;
End;

Procedure NewPlan;
Var K : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    PPre[K] := ''; PNom[K] := ''; PTel[K] := ''; PMail[K] := ''; PPar[K] := '';
  End;
  PRole[0] := 0; PRole[1] := 1;
  CAdr := '';
  For K := 0 To 3 Do Tem[K] := '';
  WDate := 0; WTime := 15 * 60; InvVise := 0; Budget := 0; Theme := ''; Colors := '';
  CerType := -1; CerHeure := -1; CerBans := 0; DocOk := 0; CerLieu := ''; CerOff := ''; CerAdr := '';
  CerDuree := ''; CerMus := ''; CerLect := ''; CerAll := ''; NOrd := 0; OrdAuto := 1;
  NSt := 0;
  For K := 0 To NSTD - 1 Do AddStd(K);
  SortSteps;
  NG := 0;
  NE := 0;
  For K := 0 To NBCAT - 1 Do AddExp(K, BCatName[K], 0, 0, 0);
  NV := 0;
  DefaultDress;
  SaNom := ''; SaAdr := ''; TrNom := ''; TrTel := ''; SaCap := 0; SaPrix := 0; TrCouv := 0; Serv := 0;
  RecHeure := -1; NTab := 0; TabCap := 10;
  For K := 0 To MAXTAB Do TabNom[K] := '';
  TabNom[1] := 'Table d''honneur';
  For K := 0 To 9 Do MenuTx[K] := '';
  NHr := 0;
  For K := 0 To NHDEF - 1 Do
  Begin
    HrTxt[NHr] := HourDef[K];
    Inc(NHr);
  End;
  LmDest := ''; LmTrans := ''; LmHotel := ''; LmNote := ''; LmDep := 0; LmRet := 0; LmOk := 0;
  FpModel := 0; FpRsvp := 0;
  For K := 0 To NFPK - 1 Do
  Begin
    FpN[K] := 0; FpAuto[K] := 1;
  End;
  Dirty := 0;
End;

{ --- plan d'exemple (noms et lieux fictifs) --- }

Procedure SetSt(T : String; St : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NSt - 1 Do
    If StTit[I] = T Then StStat[I] := St;
End;

Procedure SetPer(P, St : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NSt - 1 Do
    If StPer[I] = P Then StStat[I] := St;
End;

Procedure AddGuest(N : String; Cote, Grp, Ad, Enf, Env, Rep_, Repas, Tab : LongInt; Adr, Restr : String);
Begin
  If NG >= MAXG Then Exit;
  GNom[NG] := N; GCote[NG] := Cote; GGrp[NG] := Grp; GAd[NG] := Ad; GEnf[NG] := Enf; GEnv[NG] := Env;
  GRep[NG] := Rep_; GRepas[NG] := Repas; GTab[NG] := Tab; GAdr[NG] := Adr; GRestr[NG] := Restr;
  Inc(NG);
End;

Procedure AddVend(T : LongInt; N, Tel, Mail : String; Prix, Ac, Ctr, St : LongInt; Note : String);
Begin
  If NV >= MAXV Then Exit;
  VType[NV] := T; VNom[NV] := N; VTel[NV] := Tel; VMail[NV] := Mail; VPrix[NV] := Prix; VAcpt[NV] := Ac;
  VCtr[NV] := Ctr; VStat[NV] := St; VNote[NV] := Note;
  Inc(NV);
End;

Procedure SamplePlan;
Var K : LongInt;
Begin
  NewPlan;
  PPre[0] := 'Isabelle'; PNom[0] := 'Tremblay'; PRole[0] := 0;
  PTel[0] := '418 555-0142'; PMail[0] := 'isabelle@exemple.org';
  PPar[0] := 'Jean Tremblay et Louise Bergeron';
  PPre[1] := 'Marc-Antoine'; PNom[1] := 'Gagnon'; PRole[1] := 1;
  PTel[1] := '418 555-0187'; PMail[1] := 'marc-antoine@exemple.org';
  PPar[1] := 'Pierre Gagnon et Sylvie C'#147't'#130;
  CAdr := '1250, rue des '#144'rables, Qu'#130'bec (Qu'#130'bec)';
  Tem[0] := 'Catherine Roy'; Tem[1] := 'Julien Lavoie'; Tem[2] := 'Sophie Tremblay'; Tem[3] := 'Olivier Gagnon';
  WDate := DayNum(2027, 6, 19); WTime := 15 * 60 + 30;
  Theme := 'Champ'#136'tre chic'; Colors := 'Vert sauge, ivoire et or';
  InvVise := 110; Budget := 3500000;
  CerType := 0; CerLieu := #144'glise Sainte-Anne'; CerAdr := '45, rue de l'''#144'glise, Qu'#130'bec';
  CerOff := 'Abb'#130' Denis Fortin'; CerHeure := 15 * 60 + 30; CerDuree := '1 heure';
  CerBans := DayNum(2027, 5, 23);
  CerMus := 'Canon de Pachelbel (entr'#130'e), Ave Maria, Hymne '#133' la joie (sortie)';
  CerLect := 'Premi'#138're lettre aux Corinthiens (13), Cantique des cantiques';
  CerAll := 'Or jaune, grav'#130'es '#174' I & M 19.06.2027 '#175;
  DocOk := 1 + 2 + 8 + 512;
  DefaultOrder; OrdAuto := 1;
  { etapes : les premieres periodes sont faites }
  SetPer(0, ST_DONE); SetPer(1, ST_DONE); SetPer(2, ST_DONE);
  SetSt('Discuter de la lune de miel', ST_DONE);
  SetSt('Cr'#130'er la page Web du mariage', ST_NA);
  SetSt('R'#130'server le vid'#130'aste', ST_DOING);
  SetSt('R'#130'server la lune de miel', ST_DOING);
  SetSt('R'#130'server le transport', ST_DOING);
  SetSt('Choisir les tenues du cort'#138'ge', ST_DOING);
  SetSt('Choisir et commander les faire-part', ST_DONE);
  SetSt('Choisir l''habit du mari'#130, ST_DOING);
  SetSt('Commander le g'#131'teau de noces', ST_DOING);
  SetSt('Acheter les alliances', ST_DONE);
  SetSt('Faire la d'#130'gustation du menu', ST_DOING);
  SetSt('Choisir les lectures et la musique de la c'#130'r'#130'monie', ST_DONE);
  SetSt('V'#130'rifier les documents de voyage', ST_DOING);
  SetSt('Choisir le style des centres de table', ST_DONE);
  SetSt('Choisir la premi'#138're danse et la liste des chansons', ST_DOING);
  SetSt('Envoyer les faire-part', ST_DOING);
  For K := 0 To NSt - 1 Do
    If StTit[K] = 'R'#130'server le vid'#130'aste' Then StNote[K] := 'Deux devis re'#135'us : Studio Lumi'#138're et Vid'#130'o Bor'#130'ale.';
  For K := 0 To NSt - 1 Do
    If StTit[K] = 'Commander le g'#131'teau de noces' Then
    Begin
      StNote[K] := 'D'#130'gustation chez P'#131'tisserie du Vieux-Port le 16 janvier.';
      StEch[K] := DayNum(2027, 1, 30);
    End;
  { invites }
  NG := 0;
  AddGuest('Jean Tremblay et Louise Bergeron', 0, 0, 2, 0, 3, 1, 1, 1, '1250, rue des '#144'rables, Qu'#130'bec', '');
  AddGuest('Pierre Gagnon et Sylvie C'#147't'#130, 1, 0, 2, 0, 3, 1, 2, 1, '88, avenue du Parc, L'#130'vis', '');
  AddGuest('Catherine Roy', 0, 1, 1, 0, 3, 1, 3, 1, '12, rue Saint-Jean, Qu'#130'bec', 'V'#130'g'#130'tarienne');
  AddGuest('Julien Lavoie', 1, 1, 2, 0, 3, 1, 1, 1, '305, boulevard Laurier, Qu'#130'bec', '');
  AddGuest('Sophie Tremblay et Alexandre Morin', 0, 0, 2, 2, 3, 1, 2, 2, '9, rue des Pins, Sherbrooke', 'Sans gluten');
  AddGuest('Olivier Gagnon', 1, 0, 1, 0, 3, 1, 1, 1, '88, avenue du Parc, L'#130'vis', '');
  AddGuest('Grand-maman Th'#130'r'#138'se Bergeron', 0, 0, 1, 0, 3, 1, 2, 2, '21, rue Racine, Qu'#130'bec', '');
  AddGuest('Famille Pelletier', 0, 0, 2, 3, 3, 0, 0, 0, '450, chemin du Lac, Saguenay', '');
  AddGuest('Famille Ouellet', 1, 0, 2, 1, 3, 1, 1, 3, '17, rue Principale, Rimouski', 'Allergie aux noix');
  AddGuest('Marie-'#212've Bouchard', 0, 1, 2, 0, 3, 1, 3, 4, '60, rue Cartier, Qu'#130'bec', 'V'#130'g'#130'tarienne');
  AddGuest('Simon Leblanc', 1, 2, 2, 0, 3, 2, 0, 0, '3, rue du Fleuve, L'#130'vis', '');
  AddGuest(#144'milie Gauthier', 0, 2, 1, 0, 3, 0, 0, 0, '77, rue Dalhousie, Qu'#130'bec', '');
  AddGuest('Famille Dubois', 1, 0, 2, 2, 3, 1, 2, 3, '5, avenue Royale, Beauport', '');
  AddGuest('Nathalie Girard', 0, 1, 2, 0, 3, 1, 1, 4, '230, rue de la Couronne, Qu'#130'bec', '');
  AddGuest('Fran'#135'ois B'#130'langer', 1, 1, 2, 0, 1, 0, 0, 0, '41, rue Murray, Montr'#130'al', '');
  AddGuest('Famille Caron', 2, 3, 2, 0, 1, 0, 0, 0, '1260, rue des '#144'rables, Qu'#130'bec', '');
  AddGuest('Val'#130'rie Fortin', 0, 2, 1, 0, 3, 1, 2, 4, '18, rue Sainte-Ursule, Qu'#130'bec', '');
  AddGuest('Mathieu C'#147't'#130, 1, 2, 2, 0, 3, 1, 1, 0, '602, avenue Cartier, Qu'#130'bec', 'Sans lactose');
  AddGuest('Oncle Robert Tremblay', 0, 0, 2, 0, 3, 2, 0, 0, '12, rang Saint-Paul, Baie-Saint-Paul', '');
  AddGuest('Tante Lucie Gagnon', 1, 0, 1, 0, 1, 0, 0, 0, '25, rue du Quai, Gasp'#130, '');
  AddGuest('Karine L'#130'vesque', 0, 1, 2, 1, 3, 0, 0, 0, '9, rue Belv'#130'd'#138're, Qu'#130'bec', '');
  AddGuest('Philippe Roy', 1, 1, 1, 0, 3, 1, 3, 4, '74, rue Saint-Joseph, Qu'#130'bec', 'V'#130'g'#130'tarien');
  { budget : prevu, reel, verse }
  NE := 0;
  AddExp(0, #144'glise et offrande', 50000, 50000, 50000);
  AddExp(1, 'Domaine du Lac-Beauport', 600000, 650000, 200000);
  AddExp(2, 'Traiteur Saveurs d''ici', 1100000, 0, 150000);
  AddExp(2, 'Vins et bar', 250000, 0, 0);
  AddExp(3, 'Robe et retouches', 250000, 275000, 100000);
  AddExp(3, 'Habit du mari'#130, 90000, 0, 0);
  AddExp(4, 'Photographe', 300000, 320000, 100000);
  AddExp(4, 'Vid'#130'aste', 200000, 0, 0);
  AddExp(5, 'Fleurs et centres de table', 180000, 0, 50000);
  AddExp(6, 'DJ Soir'#130'e '#144'toile', 120000, 120000, 30000);
  AddExp(7, 'Faire-part et menus', 60000, 54500, 54500);
  AddExp(8, 'Alliances', 220000, 214900, 214900);
  AddExp(9, 'Limousine', 60000, 0, 0);
  AddExp(11, 'Lune de miel au Portugal', 450000, 0, 80000);
  AddExp(12, 'G'#131'teau de noces', 65000, 0, 15000);
  { prestataires }
  NV := 0;
  AddVend(0, 'Atelier Photo Lumi'#138're', '418 555-0110', 'info@photolumiere.exemple', 320000, 100000,
          DayNum(2026, 5, 2), 2, '8 heures de couverture, album de 40 pages.');
  AddVend(1, 'Vid'#130'o Bor'#130'ale', '418 555-0123', 'contact@boreale.exemple', 200000, 0, 0, 1,
          'Devis re'#135'u ; '#133' comparer avec Studio Lumi'#138're.');
  AddVend(2, 'Fleuriste P'#130'tales et Cie', '418 555-0177', 'petales@exemple.org', 180000, 50000,
          DayNum(2026, 10, 14), 2, 'Bouquet de pivoines blanches et eucalyptus.');
  AddVend(3, 'DJ Soir'#130'e '#144'toile', '581 555-0199', 'etoile@exemple.org', 120000, 30000, DayNum(2026, 9, 3), 2,
          'Premi'#138're danse : '#174' La vie en rose '#175'.');
  AddVend(4, 'P'#131'tisserie du Vieux-Port', '418 555-0150', 'gateaux@vieuxport.exemple', 65000, 15000, 0, 1,
          'Trois '#130'tages : vanille, framboise, chocolat.');
  AddVend(5, 'Salon Belle Allure', '418 555-0164', '', 45000, 0, DayNum(2026, 11, 20), 2, 'Essai le 8 mai.');
  AddVend(6, 'Limousines Royales', '418 555-0105', '', 60000, 0, 0, 0, '');
  AddVend(10, 'Traiteur Saveurs d''ici', '418 555-0133', 'saveurs@exemple.org', 1100000, 150000,
          DayNum(2026, 4, 18), 2, '125 $ par couvert, vins en sus.');
  { tenues }
  NDr := 0;
  AddDress(0, 'Robe', 'Boutique Mari'#130'e '#144'l'#130'gance', 275000, 1);
  DEs1[0] := DayNum(2027, 3, 13); DEs2[0] := DayNum(2027, 5, 8); DCue[0] := DayNum(2027, 6, 5);
  DRet[0] := 'Ourlet et bretelles';
  AddDress(0, 'Voile', 'Boutique Mari'#130'e '#144'l'#130'gance', 32000, 2);
  AddDress(0, 'Chaussures', 'Chaussures Lambert', 18000, 2);
  AddDress(0, 'Bijoux', 'Bijouterie Lacroix', 25000, 1);
  AddDress(0, 'Coiffure', 'Salon Belle Allure', 25000, 1);
  AddDress(0, 'Maquillage', 'Salon Belle Allure', 20000, 1);
  AddDress(0, 'Bouquet', 'Fleuriste P'#130'tales et Cie', 15000, 2);
  AddDress(1, 'Habit trois pi'#138'ces', 'Tailleur Moreau', 90000, 1);
  DEs1[7] := DayNum(2027, 4, 10); DCue[7] := DayNum(2027, 6, 12);
  AddDress(1, 'Chemise', 'Tailleur Moreau', 12000, 0);
  AddDress(1, 'Noeud papillon', 'Tailleur Moreau', 6000, 0);
  AddDress(1, 'Chaussures', 'Chaussures Lambert', 16000, 2);
  AddDress(1, 'Boutonni'#138're', 'Fleuriste P'#130'tales et Cie', 2500, 2);
  AddDress(2, 'Robes des demoiselles d''honneur', 'Boutique Mari'#130'e '#144'l'#130'gance', 60000, 1);
  AddDress(2, 'Habits des gar'#135'ons d''honneur', 'Location Smoking Plus', 40000, 0);
  AddDress(2, 'Tenue de la bouqueti'#138're', '', 0, 0);
  { reception et menu }
  SaNom := 'Domaine du Lac-Beauport'; SaAdr := '1000, chemin du Lac, Lac-Beauport';
  SaCap := 140; SaPrix := 650000; TrNom := 'Traiteur Saveurs d''ici'; TrTel := '418 555-0133';
  TrCouv := 12500; Serv := 0; RecHeure := 17 * 60;
  MenuTx[0] := 'Bouch'#130'es de saumon fum'#130', mini quiches, crudit'#130's';
  MenuTx[1] := 'Salade de betteraves et fromage de ch'#138'vre';
  MenuTx[2] := 'Velout'#130' de courge et pommes';
  MenuTx[3] := 'Filet de boeuf, sauce au porto';
  MenuTx[4] := 'Saumon de l''Atlantique, beurre blanc';
  MenuTx[5] := 'Risotto aux champignons sauvages';
  MenuTx[6] := 'Tartelette aux fraises du Qu'#130'bec';
  MenuTx[7] := 'G'#131'teau trois '#130'tages vanille et framboise';
  MenuTx[8] := 'Vin rouge et blanc, mousseux pour les toasts';
  MenuTx[9] := 'Poulet croustillant, frites et l'#130'gumes';
  NTab := 4; TabCap := 10;
  TabNom[1] := 'Table d''honneur'; TabNom[2] := 'Famille Tremblay'; TabNom[3] := 'Famille Gagnon';
  TabNom[4] := 'Les amis';
  { lune de miel }
  LmDest := 'Lisbonne et l''Algarve (Portugal)'; LmDep := DayNum(2027, 6, 22); LmRet := DayNum(2027, 7, 6);
  LmTrans := 'Vol Montr'#130'al-Lisbonne, voiture lou'#130'e'; LmHotel := 'H'#147'tel Miradouro, puis villa '#133' Lagos';
  LmNote := 'Assurance voyage incluse avec la carte de cr'#130'dit : v'#130'rifier la couverture.';
  LmOk := 1 + 4 + 16;
  FpModel := 2; FpRsvp := DayNum(2027, 5, 1);
  Dirty := 0;
End;

{ ==================================================================== }
{ Fichier du plan (.MAR)                                                }
{ ==================================================================== }

Procedure BAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BufLen < BUFSZ - 2 Then
    Begin
      If (S[K] = #13) Or (S[K] = #10) Then Buf[BufLen] := 32 Else Buf[BufLen] := Ord(S[K]);
      Inc(BufLen);
    End;
  If BufLen < BUFSZ - 2 Then
  Begin
    Buf[BufLen] := 13; Buf[BufLen + 1] := 10;
    BufLen := BufLen + 2;
  End;
End;

Procedure KV(K, V : String);
Begin
  BAdd(K + '=' + V);
End;

Procedure KI(K : String; V : LongInt);
Begin
  BAdd(K + '=' + IStr(V));
End;

Procedure BuildFile;
Var I, K : LongInt;
Begin
  BufLen := 0;
  BAdd('; Mariage (OS2-Zero) : plan de mariage');
  BAdd('[Mariage]');
  KI('Version', 1);
  KV('Date', DIso(WDate)); KV('Heure', TStr(WTime)); KV('Theme', Theme); KV('Couleurs', Colors);
  KI('Invites', InvVise); KI('Budget', Budget); KV('Adresse', CAdr);
  For K := 0 To 1 Do
  Begin
    BAdd('');
    BAdd('[Personne]');
    KI('Role', PRole[K]); KV('Prenom', PPre[K]); KV('Nom', PNom[K]); KV('Telephone', PTel[K]);
    KV('Courriel', PMail[K]); KV('Parents', PPar[K]);
  End;
  For K := 0 To 3 Do
    If Tem[K] <> '' Then
    Begin
      BAdd('');
      BAdd('[Temoin]');
      KV('Nom', Tem[K]);
    End;
  BAdd('');
  BAdd('[Ceremonie]');
  KI('Type', CerType); KV('Lieu', CerLieu); KV('Adresse', CerAdr); KV('Officiant', CerOff);
  KV('Heure', TStr(CerHeure)); KV('Duree', CerDuree); KV('Bans', DIso(CerBans)); KV('Musique', CerMus);
  KV('Lectures', CerLect); KV('Alliances', CerAll); KI('Documents', DocOk); KI('OrdreAuto', OrdAuto);
  For K := 0 To NOrd - 1 Do KV('Ordre', OrdTxt[K]);
  For I := 0 To NSt - 1 Do
  Begin
    BAdd('');
    BAdd('[Etape]');
    KI('Std', StStd[I]); KV('Titre', StTit[I]); KI('Periode', StPer[I]); KI('Categorie', StCat_[I]);
    KI('Besoin', StNeed[I]); KV('Echeance', DIso(StEch[I])); KI('Statut', StStat[I]);
    If StNote[I] <> '' Then KV('Note', StNote[I]);
    If (StStd[I] < 0) Or (StDesc[I] <> StdDesc(StStd[I])) Then KV('Description', StDesc[I]);
  End;
  For I := 0 To NG - 1 Do
  Begin
    BAdd('');
    BAdd('[Invite]');
    KV('Nom', GNom[I]); KI('Cote', GCote[I]); KI('Groupe', GGrp[I]); KV('Adresse', GAdr[I]);
    KI('Adultes', GAd[I]); KI('Enfants', GEnf[I]); KI('Envois', GEnv[I]); KI('Reponse', GRep[I]);
    KI('Repas', GRepas[I]); KV('Restriction', GRestr[I]); KI('Table', GTab[I]);
  End;
  For I := 0 To NE - 1 Do
  Begin
    BAdd('');
    BAdd('[Depense]');
    KI('Poste', ECat[I]); KV('Libelle', ELib[I]); KI('Prevu', EPrev[I]); KI('Reel', EReel[I]);
    KI('Verse', EVers[I]); KV('Note', ENote[I]);
  End;
  For I := 0 To NV - 1 Do
  Begin
    BAdd('');
    BAdd('[Prestataire]');
    KI('Type', VType[I]); KV('Nom', VNom[I]); KV('Telephone', VTel[I]); KV('Courriel', VMail[I]);
    KI('Prix', VPrix[I]); KI('Acompte', VAcpt[I]); KV('Contrat', DIso(VCtr[I])); KI('Statut', VStat[I]);
    KV('Note', VNote[I]);
  End;
  For I := 0 To NDr - 1 Do
  Begin
    BAdd('');
    BAdd('[Tenue]');
    KI('Pour', DPour[I]); KV('Article', DArt[I]); KV('Boutique', DBout[I]); KI('Prix', DPrix[I]);
    KV('Essai1', DIso(DEs1[I])); KV('Essai2', DIso(DEs2[I])); KV('Retouches', DRet[I]);
    KV('Cueillette', DIso(DCue[I])); KI('Statut', DStat[I]);
  End;
  BAdd('');
  BAdd('[Reception]');
  KV('Salle', SaNom); KV('Adresse', SaAdr); KI('Capacite', SaCap); KI('PrixSalle', SaPrix);
  KV('Traiteur', TrNom); KV('TelTraiteur', TrTel); KI('PrixCouvert', TrCouv); KI('Service', Serv);
  KV('Heure', TStr(RecHeure)); KI('Tables', NTab); KI('Places', TabCap);
  For K := 0 To 9 Do KV('Menu', MenuTx[K]);
  For K := 1 To MAXTAB Do
    If TabNom[K] <> '' Then KV('NomTable', IStr(K) + '|' + TabNom[K]);
  BAdd('');
  BAdd('[Horaire]');
  For K := 0 To NHr - 1 Do KV('Ligne', HrTxt[K]);
  BAdd('');
  BAdd('[LuneDeMiel]');
  KV('Destination', LmDest); KV('Depart', DIso(LmDep)); KV('Retour', DIso(LmRet)); KV('Transport', LmTrans);
  KV('Hebergement', LmHotel); KV('Note', LmNote); KI('Liste', LmOk);
  BAdd('');
  BAdd('[FairePart]');
  KI('Modele', FpModel); KV('Reponse', DIso(FpRsvp));
  For K := 0 To NFPK - 1 Do
  Begin
    KI('Sorte', K);
    KI('Auto', FpAuto[K]);
    If FpAuto[K] = 0 Then
      For I := 0 To FpN[K] - 1 Do KV('Ligne', FpLn[K * MAXFPL + I]);
  End;
End;

{ --- lecture --- }

Var
  PSec, PCur, PFpK, PMenu : LongInt;

Function DateOf(S : String) : LongInt;
Var N : LongInt;
Begin
  If ParseDate(S, N) Then DateOf := N Else DateOf := 0;
End;

Function TimeOf(S : String) : LongInt;
Var N : LongInt;
Begin
  If ParseTime(S, N) Then TimeOf := N Else TimeOf := -1;
End;

Function Clip(V, Lo, Hi : LongInt) : LongInt;
Begin
  If V < Lo Then V := Lo;
  If V > Hi Then V := Hi;
  Clip := V;
End;

Procedure ParseSection(S : String);
Begin
  S := UpStr(S);
  PCur := -1;
  If S = 'MARIAGE' Then PSec := 1
  Else If S = 'PERSONNE' Then
  Begin
    PSec := 2;
    If PMenu < 2 Then PCur := PMenu;
    Inc(PMenu);
  End
  Else If S = 'TEMOIN' Then
  Begin
    PSec := 3;
    PCur := 0;
    While (PCur < 4) And (Tem[PCur] <> '') Do Inc(PCur);
    If PCur >= 4 Then PCur := -1;
  End
  Else If S = 'CEREMONIE' Then PSec := 4
  Else If S = 'ETAPE' Then
  Begin
    PSec := 5;
    If NSt < MAXST Then
    Begin
      PCur := NSt;
      StStd[PCur] := -1; StTit[PCur] := ''; StPer[PCur] := 0; StCat_[PCur] := 0; StNeed[PCur] := 0;
      StEch[PCur] := 0; StStat[PCur] := 0; StNote[PCur] := ''; StDesc[PCur] := '';
      Inc(NSt);
    End;
  End
  Else If S = 'INVITE' Then
  Begin
    PSec := 6;
    If NG < MAXG Then
    Begin
      PCur := NG;
      GNom[PCur] := ''; GCote[PCur] := 0; GGrp[PCur] := 0; GAdr[PCur] := ''; GAd[PCur] := 1; GEnf[PCur] := 0;
      GEnv[PCur] := 0; GRep[PCur] := 0; GRepas[PCur] := 0; GRestr[PCur] := ''; GTab[PCur] := 0;
      Inc(NG);
    End;
  End
  Else If S = 'DEPENSE' Then
  Begin
    PSec := 7;
    If NE < MAXE Then
    Begin
      PCur := NE;
      ECat[PCur] := 12; ELib[PCur] := ''; EPrev[PCur] := 0; EReel[PCur] := 0; EVers[PCur] := 0; ENote[PCur] := '';
      Inc(NE);
    End;
  End
  Else If S = 'PRESTATAIRE' Then
  Begin
    PSec := 8;
    If NV < MAXV Then
    Begin
      PCur := NV;
      VType[PCur] := 12; VNom[PCur] := ''; VTel[PCur] := ''; VMail[PCur] := ''; VPrix[PCur] := 0;
      VAcpt[PCur] := 0; VCtr[PCur] := 0; VStat[PCur] := 0; VNote[PCur] := '';
      Inc(NV);
    End;
  End
  Else If S = 'TENUE' Then
  Begin
    PSec := 9;
    If NDr < MAXD Then
    Begin
      PCur := NDr;
      AddDress(0, '', '', 0, 0);
    End;
  End
  Else If S = 'RECEPTION' Then
  Begin
    PSec := 10;
    PCur := 0;
  End
  Else If S = 'HORAIRE' Then PSec := 11
  Else If S = 'LUNEDEMIEL' Then PSec := 12
  Else If S = 'FAIREPART' Then
  Begin
    PSec := 13;
    PFpK := -1;
  End
  Else PSec := 0;
End;

Procedure ParseKV(K, V : String);
Var N, J : LongInt;
Begin
  K := UpStr(Trim(K));
  N := IntOf(V);
  Case PSec Of
    1 :
      If K = 'DATE' Then WDate := DateOf(V)
      Else If K = 'HEURE' Then WTime := TimeOf(V)
      Else If K = 'THEME' Then Theme := V
      Else If K = 'COULEURS' Then Colors := V
      Else If K = 'INVITES' Then InvVise := N
      Else If K = 'BUDGET' Then Budget := N
      Else If K = 'ADRESSE' Then CAdr := V;
    2 :
      If PCur >= 0 Then
      Begin
        If K = 'ROLE' Then PRole[PCur] := Clip(N, 0, 2)
        Else If K = 'PRENOM' Then PPre[PCur] := V
        Else If K = 'NOM' Then PNom[PCur] := V
        Else If K = 'TELEPHONE' Then PTel[PCur] := V
        Else If K = 'COURRIEL' Then PMail[PCur] := V
        Else If K = 'PARENTS' Then PPar[PCur] := V;
      End;
    3 :
      If (PCur >= 0) And (K = 'NOM') Then Tem[PCur] := V;
    4 :
      If K = 'TYPE' Then CerType := Clip(N, -1, NCER - 1)
      Else If K = 'LIEU' Then CerLieu := V
      Else If K = 'ADRESSE' Then CerAdr := V
      Else If K = 'OFFICIANT' Then CerOff := V
      Else If K = 'HEURE' Then CerHeure := TimeOf(V)
      Else If K = 'DUREE' Then CerDuree := V
      Else If K = 'BANS' Then CerBans := DateOf(V)
      Else If K = 'MUSIQUE' Then CerMus := V
      Else If K = 'LECTURES' Then CerLect := V
      Else If K = 'ALLIANCES' Then CerAll := V
      Else If K = 'DOCUMENTS' Then DocOk := N
      Else If K = 'ORDREAUTO' Then OrdAuto := N
      Else If (K = 'ORDRE') And (NOrd < MAXORD) Then
      Begin
        OrdTxt[NOrd] := V;
        Inc(NOrd);
      End;
    5 :
      If PCur >= 0 Then
      Begin
        If K = 'STD' Then
        Begin
          StStd[PCur] := Clip(N, -1, NSTD - 1);
          If (StStd[PCur] >= 0) And (StDesc[PCur] = '') Then StDesc[PCur] := StdDesc(StStd[PCur]);
        End
        Else If K = 'TITRE' Then StTit[PCur] := V
        Else If K = 'PERIODE' Then StPer[PCur] := Clip(N, 0, NPER - 1)
        Else If K = 'CATEGORIE' Then StCat_[PCur] := Clip(N, 0, NCAT - 1)
        Else If K = 'BESOIN' Then StNeed[PCur] := N And 7
        Else If K = 'ECHEANCE' Then StEch[PCur] := DateOf(V)
        Else If K = 'STATUT' Then StStat[PCur] := Clip(N, 0, 3)
        Else If K = 'NOTE' Then StNote[PCur] := V
        Else If K = 'DESCRIPTION' Then StDesc[PCur] := V;
      End;
    6 :
      If PCur >= 0 Then
      Begin
        If K = 'NOM' Then GNom[PCur] := V
        Else If K = 'COTE' Then GCote[PCur] := Clip(N, 0, 2)
        Else If K = 'GROUPE' Then GGrp[PCur] := Clip(N, 0, 4)
        Else If K = 'ADRESSE' Then GAdr[PCur] := V
        Else If K = 'ADULTES' Then GAd[PCur] := Clip(N, 0, 20)
        Else If K = 'ENFANTS' Then GEnf[PCur] := Clip(N, 0, 20)
        Else If K = 'ENVOIS' Then GEnv[PCur] := N And 7
        Else If K = 'REPONSE' Then GRep[PCur] := Clip(N, 0, 2)
        Else If K = 'REPAS' Then GRepas[PCur] := Clip(N, 0, 4)
        Else If K = 'RESTRICTION' Then GRestr[PCur] := V
        Else If K = 'TABLE' Then GTab[PCur] := Clip(N, 0, MAXTAB);
      End;
    7 :
      If PCur >= 0 Then
      Begin
        If K = 'POSTE' Then ECat[PCur] := Clip(N, 0, NBCAT - 1)
        Else If K = 'LIBELLE' Then ELib[PCur] := V
        Else If K = 'PREVU' Then EPrev[PCur] := N
        Else If K = 'REEL' Then EReel[PCur] := N
        Else If K = 'VERSE' Then EVers[PCur] := N
        Else If K = 'NOTE' Then ENote[PCur] := V;
      End;
    8 :
      If PCur >= 0 Then
      Begin
        If K = 'TYPE' Then VType[PCur] := Clip(N, 0, NVT - 1)
        Else If K = 'NOM' Then VNom[PCur] := V
        Else If K = 'TELEPHONE' Then VTel[PCur] := V
        Else If K = 'COURRIEL' Then VMail[PCur] := V
        Else If K = 'PRIX' Then VPrix[PCur] := N
        Else If K = 'ACOMPTE' Then VAcpt[PCur] := N
        Else If K = 'CONTRAT' Then VCtr[PCur] := DateOf(V)
        Else If K = 'STATUT' Then VStat[PCur] := Clip(N, 0, 2)
        Else If K = 'NOTE' Then VNote[PCur] := V;
      End;
    9 :
      If PCur >= 0 Then
      Begin
        If K = 'POUR' Then DPour[PCur] := Clip(N, 0, 2)
        Else If K = 'ARTICLE' Then DArt[PCur] := V
        Else If K = 'BOUTIQUE' Then DBout[PCur] := V
        Else If K = 'PRIX' Then DPrix[PCur] := N
        Else If K = 'ESSAI1' Then DEs1[PCur] := DateOf(V)
        Else If K = 'ESSAI2' Then DEs2[PCur] := DateOf(V)
        Else If K = 'RETOUCHES' Then DRet[PCur] := V
        Else If K = 'CUEILLETTE' Then DCue[PCur] := DateOf(V)
        Else If K = 'STATUT' Then DStat[PCur] := Clip(N, 0, 2);
      End;
    10 :
      If K = 'SALLE' Then SaNom := V
      Else If K = 'ADRESSE' Then SaAdr := V
      Else If K = 'CAPACITE' Then SaCap := N
      Else If K = 'PRIXSALLE' Then SaPrix := N
      Else If K = 'TRAITEUR' Then TrNom := V
      Else If K = 'TELTRAITEUR' Then TrTel := V
      Else If K = 'PRIXCOUVERT' Then TrCouv := N
      Else If K = 'SERVICE' Then Serv := Clip(N, 0, 3)
      Else If K = 'HEURE' Then RecHeure := TimeOf(V)
      Else If K = 'TABLES' Then NTab := Clip(N, 0, MAXTAB)
      Else If K = 'PLACES' Then TabCap := Clip(N, 1, 30)
      Else If K = 'MENU' Then
      Begin
        If PCur <= 9 Then MenuTx[PCur] := V;
        Inc(PCur);
      End
      Else If K = 'NOMTABLE' Then
      Begin
        J := Pos('|', V);
        If J > 0 Then
        Begin
          N := IntOf(Copy(V, 1, J - 1));
          If (N >= 1) And (N <= MAXTAB) Then TabNom[N] := Copy(V, J + 1, 30);
        End;
      End;
    11 :
      If (K = 'LIGNE') And (NHr < MAXH) Then
      Begin
        HrTxt[NHr] := V;
        Inc(NHr);
      End;
    12 :
      If K = 'DESTINATION' Then LmDest := V
      Else If K = 'DEPART' Then LmDep := DateOf(V)
      Else If K = 'RETOUR' Then LmRet := DateOf(V)
      Else If K = 'TRANSPORT' Then LmTrans := V
      Else If K = 'HEBERGEMENT' Then LmHotel := V
      Else If K = 'NOTE' Then LmNote := V
      Else If K = 'LISTE' Then LmOk := N;
    13 :
      If K = 'MODELE' Then FpModel := Clip(N, 0, NMOD - 1)
      Else If K = 'REPONSE' Then FpRsvp := DateOf(V)
      Else If K = 'SORTE' Then
      Begin
        PFpK := Clip(N, 0, NFPK - 1);
        FpN[PFpK] := 0;
      End
      Else If (K = 'AUTO') And (PFpK >= 0) Then FpAuto[PFpK] := Ord(N <> 0)
      Else If (K = 'LIGNE') And (PFpK >= 0) And (FpN[PFpK] < MAXFPL) Then
      Begin
        FpLn[PFpK * MAXFPL + FpN[PFpK]] := V;
        Inc(FpN[PFpK]);
      End;
  End;
End;

{ analyser Buf (BufLen octets) ; le plan est remplace }
Procedure ParseFile;
Var P, E, J : LongInt; S : String;
Begin
  NewPlan;
  NSt := 0; NE := 0; NDr := 0; NHr := 0; NOrd := 0; NG := 0; NV := 0;
  For J := 0 To 3 Do Tem[J] := '';
  For J := 0 To MAXTAB Do TabNom[J] := '';
  PSec := 0; PCur := -1; PFpK := -1; PMenu := 0;
  P := 0;
  While P < BufLen Do
  Begin
    E := P;
    While (E < BufLen) And (Buf[E] <> 10) And (Buf[E] <> 13) Do Inc(E);
    S := '';
    For J := P To E - 1 Do
      If Length(S) < 255 Then S := S + Chr(Buf[J]);
    While (E < BufLen) And ((Buf[E] = 10) Or (Buf[E] = 13)) Do Inc(E);
    P := E;
    S := Trim(S);
    If (S = '') Or (S[1] = ';') Then Continue;
    If (S[1] = '[') And (S[Length(S)] = ']') Then ParseSection(Copy(S, 2, Length(S) - 2))
    Else
    Begin
      J := Pos('=', S);
      If J > 0 Then ParseKV(Copy(S, 1, J - 1), Copy(S, J + 1, 255));
    End;
  End;
  If NSt = 0 Then
  Begin
    For J := 0 To NSTD - 1 Do AddStd(J);
  End;
  SortSteps;
  Dirty := 0;
End;

{ lire un fichier entier dans Buf ; -1 : absent }
Function ReadFile(Path : String) : LongInt;
Var H, Act, Rd, Rc : LongInt;
Begin
  BufLen := 0; H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, $01, $40, 0);
  If Rc <> 0 Then
  Begin
    ReadFile := -1;
    Exit;
  End;
  Rd := 0;
  Rc := DosRead(H, LongInt(@Buf), BUFSZ, LongInt(@Rd));
  Dummy := DosClose(H);
  If Rc = 0 Then BufLen := Rd;
  ReadFile := Rc;
End;

Function WriteFile(Path : String; A, Len : LongInt) : LongInt;
Var H, Act, Wr, Rc : LongInt;
Begin
  H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), Len, 0, $12, $41, 0);
  If Rc = 0 Then
  Begin
    Wr := 0;
    If Len > 0 Then Rc := DosWrite(H, A, Len, LongInt(@Wr));
    If (Rc = 0) And (Wr <> Len) Then Rc := 112;
    Dummy := DosClose(H);
  End;
  WriteFile := Rc;
End;

Function BaseName(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> ':') Do Dec(K);
  BaseName := Copy(P, K + 1, 255);
End;

{ enregistrer le plan ; sur refus, essayer D:\ (CD-ROM en lecture seule) }
Function SavePlan : LongInt;
Var Rc : LongInt; Alt : String;
Begin
  BuildFile;
  Rc := WriteFile(FilePath, LongInt(@Buf), BufLen);
  Alt := 'D:\' + BaseName(FilePath);
  If (Rc <> 0) And (UpStr(FilePath) <> UpStr(Alt)) Then
  Begin
    Rc := WriteFile(Alt, LongInt(@Buf), BufLen);
    If Rc = 0 Then FilePath := Alt;
  End;
  If Rc = 0 Then Dirty := 0;
  SavePlan := Rc;
End;

Function LoadPlan(Path : String) : LongInt;
Var Rc : LongInt;
Begin
  Rc := ReadFile(Path);
  If Rc = 0 Then
  Begin
    ParseFile;
    FilePath := Path;
  End;
  LoadPlan := Rc;
End;

{ ==================================================================== }
{ Faire-part                                                            }
{ ==================================================================== }

{ premiere lettre en minuscule (E accent aigu compris) }
Function LowFirst(S : String) : String;
Begin
  If S <> '' Then
  Begin
    If (S[1] >= 'A') And (S[1] <= 'Z') Then S[1] := Chr(Ord(S[1]) + 32)
    Else If S[1] = #144 Then S[1] := #130;
  End;
  LowFirst := S;
End;

Function StartsW(S, W : String) : Boolean;
Begin
  StartsW := Copy(NormS(S), 1, Length(W)) = W;
End;

{ "en l'eglise Sainte-Anne", "au palais de justice", "a la mairie"... }
Function LieuPrep(L : String) : String;
Begin
  L := Trim(L);
  If L = '' Then LieuPrep := ''
  Else If StartsW(L, 'eglise') Or StartsW(L, 'egl') Then LieuPrep := 'en l''' + LowFirst(L)
  Else If StartsW(L, 'chapelle') Or StartsW(L, 'cathedrale') Or StartsW(L, 'basilique') Then
    LieuPrep := 'en la ' + LowFirst(L)
  Else If StartsW(L, 'palais') Or StartsW(L, 'domaine') Or StartsW(L, 'temple') Or StartsW(L, 'chateau') Or
          StartsW(L, 'club') Or StartsW(L, 'centre') Or StartsW(L, 'restaurant') Or StartsW(L, 'manoir') Or
          StartsW(L, 'jardin') Or StartsW(L, 'parc') Or StartsW(L, 'vignoble') Then LieuPrep := 'au ' + LowFirst(L)
  Else If StartsW(L, 'mairie') Or StartsW(L, 'salle') Or StartsW(L, 'synagogue') Or StartsW(L, 'mosquee') Or
          StartsW(L, 'grange') Or StartsW(L, 'cabane') Or StartsW(L, 'maison') Or StartsW(L, 'ferme') Then
    LieuPrep := #133' la ' + LowFirst(L)
  Else If StartsW(L, 'hotel') Or StartsW(L, 'auberge') Then LieuPrep := #133' l''' + LowFirst(L)
  Else LieuPrep := #133' ' + L;
End;

Function RsvpDate : LongInt;
Begin
  If FpRsvp <> 0 Then RsvpDate := FpRsvp
  Else If WDate <> 0 Then RsvpDate := WDate - 49
  Else RsvpDate := 0;
End;

Function CerTime : LongInt;
Begin
  If CerHeure >= 0 Then CerTime := CerHeure Else CerTime := WTime;
End;

Procedure FpAdd(K : LongInt; S : String);
Begin
  If FpN[K] >= MAXFPL Then Exit;
  FpLn[K * MAXFPL + FpN[K]] := Copy(S, 1, 64);
  Inc(FpN[K]);
End;

{ composer le texte d'une carte a partir des donnees du plan }
Procedure ComposeFp(K : LongInt);
Var Par : Boolean; S : String;
Begin
  FpN[K] := 0;
  Case K Of
    0 :
      Begin
        Par := (PPar[0] <> '') Or (PPar[1] <> '');
        If Par Then
        Begin
          If PPar[0] <> '' Then FpAdd(K, PPar[0]);
          If PPar[1] <> '' Then FpAdd(K, PPar[1]);
          FpAdd(K, 'ont la joie de vous annoncer le mariage de');
          FpAdd(K, '*' + CoupleNames);
          FpAdd(K, 'qui sera c'#130'l'#130'br'#130' le ' + DateLettres(WDate));
        End
        Else
        Begin
          FpAdd(K, '*' + PFull(0) + ' et ' + PFull(1));
          If CerMask = 4 Then FpAdd(K, 'vous invitent '#133' la c'#130'l'#130'bration de leur union')
          Else FpAdd(K, 'ont la joie de vous inviter '#133' leur mariage');
          FpAdd(K, 'le ' + DateLettres(WDate));
        End;
        If CerTime >= 0 Then FpAdd(K, #133' ' + HeureLettres(CerTime));
        If CerLieu <> '' Then FpAdd(K, LieuPrep(CerLieu));
        If CerAdr <> '' Then FpAdd(K, CerAdr);
        If SaNom <> '' Then
        Begin
          FpAdd(K, '');
          FpAdd(K, 'La r'#130'ception suivra ' + LieuPrep(SaNom));
        End;
        FpAdd(K, '');
        S := DMed(RsvpDate);
        If S <> '' Then FpAdd(K, 'R'#130'ponse souhait'#130'e avant le ' + S)
        Else FpAdd(K, 'R'#130'ponse souhait'#130'e');
      End;
    1 :
      Begin
        FpAdd(K, '*R'#130'servez la date !');
        FpAdd(K, '');
        FpAdd(K, '*' + CoupleNames);
        FpAdd(K, 'se marient le');
        FpAdd(K, '*' + DLong(WDate));
        If CerLieu <> '' Then FpAdd(K, LieuPrep(CerLieu))
        Else If SaNom <> '' Then FpAdd(K, LieuPrep(SaNom));
        FpAdd(K, '');
        FpAdd(K, 'Faire-part '#133' suivre');
      End;
  Else
    Begin
      FpAdd(K, '*Merci !');
      FpAdd(K, '');
      FpAdd(K, 'Du fond du coeur, merci d''avoir partag'#130);
      FpAdd(K, 'avec nous ce jour inoubliable');
      FpAdd(K, 'et pour votre grande g'#130'n'#130'rosit'#130'.');
      FpAdd(K, '');
      FpAdd(K, '*' + CoupleNames);
      If WDate <> 0 Then FpAdd(K, DMed(WDate));
    End;
  End;
End;

Procedure ComposeAll;
Var K : LongInt;
Begin
  For K := 0 To NFPK - 1 Do
    If FpAuto[K] <> 0 Then ComposeFp(K);
End;

{ ==================================================================== }
{ Texte exporte (plan, page, faire-part)                                }
{ ==================================================================== }

Procedure RAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If RepLen < BUFSZ - 3 Then
    Begin
      RepBuf[RepLen] := Ord(S[K]);
      Inc(RepLen);
    End;
  If RepLen < BUFSZ - 3 Then
  Begin
    RepBuf[RepLen] := 13; RepBuf[RepLen + 1] := 10;
    RepLen := RepLen + 2;
  End;
End;

Procedure RTitle(S : String);
Begin
  RAdd('');
  RAdd(S);
  RAdd(Rep('-', MinI(78, Length(S))));
End;

Procedure RKV(L, V : String);
Begin
  If V <> '' Then RAdd('  ' + PadR(L, 22) + ' : ' + V);
End;

Function StMark(St : LongInt) : String;
Begin
  Case St Of
    ST_DONE : StMark := '[x]';
    ST_DOING : StMark := '[~]';
    ST_NA : StMark := '[-]';
  Else StMark := '[ ]';
  End;
End;

Procedure FpText(K : LongInt);
Var I : LongInt; S : String;
Begin
  ComposeAll;
  For I := 0 To FpN[K] - 1 Do
  Begin
    S := FpLn[K * MAXFPL + I];
    If (S <> '') And (S[1] = '*') Then Delete(S, 1, 1);
    RAdd('    ' + S);
  End;
End;

Procedure ExportPlan;
Var I, K, P, T, D, G, O, N, L, A, B, C : LongInt; S : String;
Begin
  RepLen := 0;
  RAdd('PLAN DE MARIAGE - ' + PFull(0) + ' et ' + PFull(1));
  RAdd(Rep('=', 70));
  RAdd('Date : ' + DLong(WDate) + '   ' + TLong(WTime));
  RAdd('Plan export'#130' le ' + DLong(Today) + ' par Mariage (OS2-Zero)');
  StCount(-1, T, D, G, O, N, L);
  RAdd('Progression : ' + IStr(Pct(D, T)) + ' % (' + IStr(D) + ' '#130'tapes compl'#130't'#130'es sur ' + IStr(T) + ', ' +
       IStr(G) + ' en cours, ' + IStr(L) + ' en retard)');
  RTitle('Les mari'#130's');
  For K := 0 To 1 Do
  Begin
    RKV(RoleName[PRole[K]], PFull(K));
    RKV('  T'#130'l'#130'phone', PTel[K]);
    RKV('  Courriel', PMail[K]);
    RKV('  Parents', PPar[K]);
  End;
  RKV('Adresse', CAdr);
  For K := 0 To 3 Do RKV('T'#130'moin ' + IStr(K + 1), Tem[K]);
  RKV('Th'#138'me', Theme);
  RKV('Couleurs', Colors);
  If InvVise > 0 Then RKV('Invit'#130's vis'#130's', IStr(InvVise));
  If Budget > 0 Then RKV('Budget total', Money(Budget));
  RTitle('C'#130'r'#130'monie');
  If CerType >= 0 Then RKV('Type', CerName[CerType]) Else RKV('Type', '('#133' choisir)');
  RKV('Lieu', CerLieu);
  RKV('Adresse', CerAdr);
  RKV('Officiant', CerOff);
  RKV('Heure', TLong(CerTime));
  RKV('Dur'#130'e', CerDuree);
  RKV('Publication des bans', DStr(CerBans));
  RKV('Musique', CerMus);
  RKV('Lectures', CerLect);
  RKV('Alliances', CerAll);
  For K := 0 To NDOC - 1 Do
    If (DocMask[K] And CerMask) <> 0 Then
      If Bit(DocOk, K) Then RAdd('  [x] ' + DocName[K]) Else RAdd('  [ ] ' + DocName[K]);
  If NOrd > 0 Then
  Begin
    RAdd('  D'#130'roulement :');
    For K := 0 To NOrd - 1 Do RAdd('    ' + IStr(K + 1) + '. ' + OrdTxt[K]);
  End;
  RTitle('Liste des '#130'tapes ([x] compl'#130't'#130'e, [~] en cours, [ ] non commenc'#130'e, [-] sans objet)');
  For P := 0 To NPER - 1 Do
  Begin
    StCount(P, T, D, G, O, N, L);
    RAdd('');
    RAdd('  ' + PerName[P] + ' (' + IStr(D) + '/' + IStr(T) + ')');
    For I := 0 To NSt - 1 Do
      If (StPer[I] = P) And StActive(I) Then
      Begin
        S := '  ' + StMark(StStat[I]) + ' ' + PadR(StTit[I], 48) + ' ' + DStr(StDue(I));
        If StLate(I) Then S := S + ' EN RETARD';
        RAdd(S);
        If StNote[I] <> '' Then RAdd('        Note : ' + StNote[I]);
      End;
  End;
  GCount(T, D, G, O, A, B);
  RTitle('Invit'#130's (' + IStr(NG) + ' invitations, ' + IStr(T) + ' personnes ; ' + IStr(D) + ' confirm'#130'es, ' +
         IStr(G) + ' en attente, ' + IStr(O) + ' refus'#130'es)');
  For I := 0 To NG - 1 Do
  Begin
    S := '  ' + PadR(GNom[I], 34) + ' ' + PadR(RepName[GRep[I]], 10) + ' ' + IStr(GAd[I]) + '+' + IStr(GEnf[I]);
    If GTab[I] > 0 Then S := S + '  table ' + IStr(GTab[I]);
    RAdd(S);
  End;
  BTotals(A, B, C);
  RTitle('Budget');
  RAdd('  ' + PadR('Poste', 30) + PadL('Pr'#130'vu', 14) + PadL('R'#130'el', 14) + PadL('Vers'#130, 14));
  For I := 0 To NE - 1 Do
    RAdd('  ' + PadR(ELib[I], 30) + PadL(Money(EPrev[I]), 14) + PadL(Money(EReel[I]), 14) +
         PadL(Money(EVers[I]), 14));
  RAdd('  ' + PadR('Total', 30) + PadL(Money(A), 14) + PadL(Money(B), 14) + PadL(Money(C), 14));
  If Budget > 0 Then RAdd('  Budget total : ' + Money(Budget));
  RTitle('Prestataires');
  For I := 0 To NV - 1 Do
  Begin
    RAdd('  ' + PadR(VTName[VType[I]], 22) + ' ' + PadR(VNom[I], 30) + ' ' + VStName[VStat[I]]);
    If (VTel[I] <> '') Or (VMail[I] <> '') Then RAdd('      ' + VTel[I] + '  ' + VMail[I]);
    If VPrix[I] <> 0 Then RAdd('      Prix ' + Money(VPrix[I]) + ', acompte ' + Money(VAcpt[I]));
  End;
  RTitle('Tenues');
  For I := 0 To NDr - 1 Do
  Begin
    If DPour[I] = 2 Then S := 'Cort'#138'ge' Else S := PName(DPour[I]);
    RAdd('  ' + PadR(S, 14) + ' ' + PadR(DArt[I], 30) + ' ' + PadR(DStName[DStat[I]], 10) + ' ' + Money(DPrix[I]));
  End;
  RTitle('Repas et r'#130'ception');
  RKV('Salle', SaNom);
  RKV('Adresse', SaAdr);
  RKV('Traiteur', TrNom);
  RKV('Service', ServName[Serv]);
  For K := 0 To 9 Do RKV(MenuName[K], MenuTx[K]);
  If NTab > 0 Then
    For K := 1 To NTab Do
    Begin
      RAdd('  ' + TabName(K) + ' (' + IStr(TabCount(K)) + ' places sur ' + IStr(TabCap) + ')');
      For I := 0 To NG - 1 Do
        If (GTab[I] = K) And (GRep[I] <> 2) Then RAdd('      ' + GNom[I]);
    End;
  RTitle('Jour J');
  For K := 0 To NHr - 1 Do RAdd('  ' + HrTxt[K]);
  RTitle('Lune de miel');
  RKV('Destination', LmDest);
  RKV('D'#130'part', DStr(LmDep));
  RKV('Retour', DStr(LmRet));
  RKV('Transport', LmTrans);
  RKV('H'#130'bergement', LmHotel);
  RKV('Note', LmNote);
  For K := 0 To NHDOC - 1 Do
    If Bit(LmOk, K) Then RAdd('  [x] ' + HDocName[K]) Else RAdd('  [ ] ' + HDocName[K]);
  RTitle('Faire-part (mod'#138'le ' + ModName[FpModel] + ')');
  FpText(0);
End;

{ ==================================================================== }
{ Disposition (coordonnees Yt comptees depuis le haut de la fenetre)    }
{ ==================================================================== }

Function ListX2 : LongInt;
Begin
  If ShowTree <> 0 Then ListX2 := 6 + LISTW Else ListX2 := 0;
End;

Function BoxX1 : LongInt;
Begin
  BoxX1 := ListX2 + 6;
End;

Function StripRows : LongInt;
Begin
  Case Page Of
    P_STEPS, P_GUESTS : StripRows := 2;
    P_DASH, P_AFTER : StripRows := 0;
  Else StripRows := 1;
  End;
End;

Function StripYt : LongInt;
Begin
  StripYt := 6 + HDRH + 4;
End;

Function CYt1 : LongInt;
Begin
  If StripRows > 0 Then CYt1 := StripYt + StripRows * STRIPH + 4 Else CYt1 := 6 + HDRH + 4;
End;

Function CYt2 : LongInt;
Begin
  CYt2 := CH - STATH - 4;
End;

Function SbX1 : LongInt;
Begin
  SbX1 := CW - 6 - 2 - SBW;
End;

Function X0 : LongInt;
Begin
  X0 := BoxX1 + 10;
End;

{ caracteres d'une ligne de texte de la page }
Function TW : LongInt;
Begin
  TW := MaxI(24, (SbX1 - 6 - X0) Div 8);
End;

Function VisRows : LongInt;
Begin
  VisRows := MaxI(1, (CYt2 - CYt1 - 8) Div ROWH);
End;

Function TreeVis : LongInt;
Begin
  TreeVis := MaxI(1, (CYt2 - 10) Div ROWH);
End;

{ fiche de l'element choisi au bas des listes }
Function SelValid : Boolean;
Var K, I : LongInt;
Begin
  SelValid := False;
  If SelArg <= 0 Then Exit;
  K := SelArg Div 10000; I := SelArg Mod 10000;
  Case K Of
    1 : SelValid := I < NSt;
    2 : SelValid := I < NG;
    3 : SelValid := I < NE;
    4 : SelValid := I < NV;
    5 : SelValid := I < NDr;
  End;
End;

Function DetRows : LongInt;
Begin
  DetRows := 0;
  If (Page = P_STEPS) Or (Page = P_GUESTS) Or (Page = P_BUDGET) Or (Page = P_VEND) Or (Page = P_DRESS) Then
    If VisRows >= FICHEL + 6 Then DetRows := FICHEL + 1;
End;

Function ListRows : LongInt;
Begin
  ListRows := MaxI(1, VisRows - DetRows);
End;

Function MaxTop : LongInt;
Begin
  MaxTop := MaxI(0, NL - ListRows);
End;

{ ==================================================================== }
{ Lignes de la page                                                     }
{ ==================================================================== }

Procedure ClearLines;
Begin
  NL := 0;
End;

Procedure AddLine(K, X, Clr, Arg, Bul, Lab : LongInt; S : String);
Begin
  If NL >= MAXL Then Exit;
  LKind[NL] := K; LX[NL] := X; LClr[NL] := Clr; LArg[NL] := Arg; LBul[NL] := Bul; LLab[NL] := Lab;
  LTxt[NL] := Copy(S, 1, 100);
  Inc(NL);
End;

Procedure AddBlank;
Begin
  If (NL > 0) And (LKind[NL - 1] <> K_BLANK) Then AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
End;

Procedure WBClear;
Begin
  WBLen := 0;
End;

Procedure WBAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If WBLen < SizeOf(WB) Then
    Begin
      WB[WBLen] := Ord(S[K]);
      Inc(WBLen);
    End;
End;

{ couper WB en lignes d'au plus Wc caracteres ; Bul et Lab ne valent que
  pour la premiere ligne ; ToFL : dans FL (fiche) plutot que dans la page }
Procedure WrapWB(K, X, Wc, Clr, Arg, Bul, Lab : LongInt; ToFL : Boolean);
Var P, J, E, Nx, Sp : LongInt; S : String; First : Boolean;
Begin
  If Wc < 8 Then Wc := 8;
  If Wc > 100 Then Wc := 100;
  P := 0; First := True;
  While P < WBLen Do
  Begin
    While (P < WBLen) And (WB[P] = 32) Do Inc(P);
    If P >= WBLen Then Break;
    J := P;
    While (J < WBLen) And (J - P < Wc) Do Inc(J);
    If J >= WBLen Then
    Begin
      E := J; Nx := J;
    End
    Else If WB[J] = 32 Then
    Begin
      E := J; Nx := J + 1;
    End
    Else
    Begin
      Sp := J - 1;
      While (Sp > P) And (WB[Sp] <> 32) Do Dec(Sp);
      If Sp > P Then
      Begin
        E := Sp; Nx := Sp + 1;
      End
      Else
      Begin
        E := J; Nx := J;
      End;
    End;
    S := '';
    For J := P To E - 1 Do S := S + Chr(WB[J]);
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    If ToFL Then
    Begin
      If NFL < 16 Then
      Begin
        FL[NFL] := S;
        If First Then FLLab[NFL] := Lab Else FLLab[NFL] := 0;
        Inc(NFL);
      End;
    End
    Else If First Then AddLine(K, X, Clr, Arg, Bul, Lab, S)
    Else AddLine(K, X, Clr, Arg, 0, 0, S);
    First := False;
    P := Nx;
  End;
End;

Procedure AddWrap(K, X, Wc, Clr : LongInt; S : String);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K, X, Wc, Clr, 0, 0, 0, False);
End;

Procedure AddHead(S : String);
Begin
  AddWrap(K_HEAD, X0, TW, CLR_DARKBLUE, S);
End;

Procedure AddSub(S : String);
Begin
  AddBlank;
  AddWrap(K_SUB, X0, TW, CLR_DARKBLUE, S);
End;

Procedure AddPara(S : String);
Begin
  AddWrap(K_TEXT, X0, TW, CLR_BLACK, S);
End;

Procedure AddNote(S : String);
Begin
  AddWrap(K_NOTE, X0, TW, CLR_DARKGRAY, S);
End;

Procedure AddLink(S : String; Arg : LongInt);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K_LINK, X0 + 14, TW - 2, CLR_BLUE, Arg, 1, 0, False);
End;

Procedure AddBullet(S : String);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 1, 0, False);
End;

{ ligne "Etiquette : valeur" (etiquette en gris fonce) }
Procedure AddLab(L, V : String);
Begin
  If V = '' Then V := '-';
  WBClear;
  WBAdd(L + ' : ' + V);
  WrapWB(K_TEXT, X0, TW, CLR_BLACK, 0, 0, Length(L) + 3, False);
End;

{ element d'une liste (choisi par la souris ou le clavier) }
Procedure AddItem(Arg, Ps, Clr : LongInt; S : String);
Begin
  AddLine(K_ITEM, X0 + 16, Clr, Arg, Ps, 0, S);
End;

Procedure AddStat(Ps, Clr : LongInt; S : String);
Begin
  AddLine(K_STAT, X0 + 16, Clr, 0, Ps, 0, S);
End;

Procedure AddCols(S : String);
Begin
  AddLine(K_COLS, X0 + 16, CLR_DARKGRAY, 0, 0, 0, S);
End;

Procedure AddTotal(S : String);
Begin
  AddLine(K_TOTAL, X0 + 16, CLR_DARKBLUE, 0, 0, 0, S);
End;

{ barre de progression : V sur 100 }
Procedure AddBar(V, Clr : LongInt; S : String);
Begin
  AddLine(K_BAR, X0, Clr, MaxI(0, MinI(100, V)), 0, 0, S);
End;

Procedure AddCheck(Arg, On : LongInt; S : String);
Begin
  AddLine(K_CHECK, X0 + 18, CLR_BLACK, Arg, On, 0, S);
End;

{ largeur utile d'un element (caracteres apres la pastille) }
Function IW : LongInt;
Begin
  IW := TW - 2;
End;

{ montant court : "11 000" ou "2 149,50" (sans le $) }
Function MoneyK(C : LongInt) : String;
Var S : String;
Begin
  S := Money(C);
  S := Copy(S, 1, Length(S) - 2);
  If Copy(S, Length(S) - 2, 3) = ',00' Then S := Copy(S, 1, Length(S) - 3);
  MoneyK := S;
End;

{ ==================================================================== }
{ Construction des pages                                                }
{ ==================================================================== }

Function StepRow(I : LongInt) : String;
Var W : LongInt;
Begin
  W := IW - 9;
  StepRow := PadR(StTit[I], W) + ' ' + PadL(DShort(StDue(I)), 8);
End;

Function StepClr(I : LongInt) : LongInt;
Begin
  If StLate(I) Then StepClr := CLR_RED
  Else If (StStat[I] = ST_NA) Or Not StActive(I) Then StepClr := CLR_DARKGRAY
  Else StepClr := CLR_BLACK;
End;

Procedure AddStep(I : LongInt);
Begin
  AddItem(A_STEP + I, StPastille(I), StepClr(I), StepRow(I));
End;

Function StepMatch(I : LongInt) : Boolean;
Var R : Boolean;
Begin
  StepMatch := False;
  If Not StActive(I) Then Exit;
  Case StFilt Of
    1 : R := StStat[I] = ST_TODO;
    2 : R := StStat[I] = ST_DOING;
    3 : R := StStat[I] = ST_DONE;
    4 : R := StLate(I);
    5 : R := StStat[I] = ST_NA;
  Else R := True;
  End;
  If Not R Then Exit;
  If (StCat >= 0) And (StCat_[I] <> StCat) Then Exit;
  If StFind <> '' Then
    If Not (Contains(StTit[I], NormS(StFind)) Or Contains(StDesc[I], NormS(StFind)) Or
            Contains(StNote[I], NormS(StFind))) Then Exit;
  StepMatch := True;
End;

Procedure BuildSteps;
Var P, I, N, T, D, G, O, NA, L, Sh, ShD : LongInt;
Begin
  Sh := 0; ShD := 0;
  For I := 0 To NSt - 1 Do
    If StepMatch(I) And ((PArg < 0) Or (PArg >= NPER) Or (StPer[I] = PArg)) Then
    Begin
      Inc(Sh);
      If StStat[I] = ST_DONE Then Inc(ShD);
    End;
  If (PArg >= 0) And (PArg < NPER) Then
    StCount(PArg, T, D, G, O, NA, L)
  Else StCount(-1, T, D, G, O, NA, L);
  AddBar(Pct(D, T), CLR_DARKGREEN, IStr(Pct(D, T)) + ' % (' + IStr(D) + ' sur ' + IStr(T) + ')');
  If L > 0 Then
    AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, IStr(G) + ' en cours, ' + IStr(O) + ' non commenc'#130'e(s), ' + IStr(L) +
            ' en retard')
  Else AddNote(IStr(G) + ' en cours, ' + IStr(O) + ' non commenc'#130'e(s), aucune en retard');
  If (StFilt <> 0) Or (StCat >= 0) Or (StFind <> '') Then
    AddNote(IStr(Sh) + ' '#130'tape(s) affich'#130'e(s) avec le filtre.');
  For P := 0 To NPER - 1 Do
  Begin
    If (PArg >= 0) And (PArg < NPER) And (P <> PArg) Then Continue;
    N := 0;
    For I := 0 To NSt - 1 Do
      If (StPer[I] = P) And StepMatch(I) Then Inc(N);
    If N = 0 Then Continue;
    StCount(P, T, D, G, O, NA, L);
    AddSub(PerName[P] + '  (' + IStr(D) + '/' + IStr(T) + ')');
    For I := 0 To NSt - 1 Do
      If (StPer[I] = P) And StepMatch(I) Then AddStep(I);
  End;
  If Sh = 0 Then
  Begin
    AddBlank;
    AddNote('Aucune '#130'tape ne correspond au filtre choisi.');
  End;
End;

Procedure BuildDash;
Var T, D, G, O, NA, L, K, I, J, Best, BD, A, B, C, Y, Yes, W, No : LongInt; Used : Array[0..MAXST - 1] Of Byte;
Begin
  If (PPre[0] = '') And (PPre[1] = '') And (PNom[0] = '') And (PNom[1] = '') Then
    AddHead('Nouveau plan de mariage')
  Else AddHead(PFull(0) + ' et ' + PFull(1));
  AddLine(K_COUNT, X0, 0, 0, 0, 0, '');
  For K := 1 To 3 Do AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
  AddSub('C'#130'r'#130'monie et r'#130'ception');
  If CerType >= 0 Then AddLab('C'#130'r'#130'monie', CerName[CerType]) Else AddLab('C'#130'r'#130'monie', '(type '#133' choisir)');
  If CerLieu <> '' Then AddLab('Lieu', CerLieu);
  If SaNom <> '' Then AddLab('R'#130'ception', SaNom);
  AddSub('Progression des '#130'tapes');
  StCount(-1, T, D, G, O, NA, L);
  AddBar(Pct(D, T), CLR_DARKGREEN, IStr(Pct(D, T)) + ' % compl'#130't'#130'es (' + IStr(D) + ' sur ' +
         IStr(T) + ')');
  AddStat(PS_DONE, CLR_BLACK, 'Compl'#130't'#130'es : ' + IStr(D));
  AddStat(PS_DOING, CLR_BLACK, 'En cours : ' + IStr(G));
  AddStat(PS_TODO, CLR_BLACK, 'Non commenc'#130'es : ' + IStr(O));
  If L > 0 Then AddLink('En retard : ' + IStr(L) + ' (voir la liste)', A_GFILT + 100 + 4)
  Else AddStat(PS_NONE, CLR_DARKGREEN, 'Aucune '#130'tape en retard');
  AddSub('Prochaines '#130'ch'#130'ances');
  For I := 0 To NSt - 1 Do Used[I] := 0;
  J := 0;
  While J < 7 Do
  Begin
    Best := -1; BD := 0;
    For I := 0 To NSt - 1 Do
      If (Used[I] = 0) And StActive(I) And ((StStat[I] = ST_TODO) Or (StStat[I] = ST_DOING)) Then
        If (Best < 0) Or ((StDue(I) <> 0) And ((BD = 0) Or (StDue(I) < BD))) Then
        Begin
          Best := I; BD := StDue(I);
        End;
    If Best < 0 Then Break;
    Used[Best] := 1;
    AddStep(Best);
    Inc(J);
  End;
  If J = 0 Then AddNote('Toutes les '#130'tapes sont compl'#130't'#130'es. F'#130'licitations !');
  AddSub('Invit'#130's');
  GCount(T, Yes, W, No, A, B);
  AddPara(IStr(NG) + ' invitation(s), ' + IStr(T) + ' personne(s)' + ' (objectif : ' + IStr(InvVise) + ')');
  AddStat(PS_DONE, CLR_BLACK, 'Confirm'#130'es : ' + IStr(Yes) + ' (' + IStr(A) + ' adultes, ' + IStr(B) + ' enfants)');
  AddStat(PS_TODO, CLR_BLACK, 'En attente : ' + IStr(W));
  AddStat(PS_NO, CLR_BLACK, 'Refus'#130'es : ' + IStr(No));
  AddSub('Budget');
  BTotals(A, B, C);
  Y := 0;
  For I := 0 To NE - 1 Do Y := Y + ECost(I);
  If Budget > 0 Then
    AddBar(Pct(Y Div 100, Budget Div 100), CLR_DARKCYAN, 'Engag'#130' : ' + MoneyR(Y) + ' sur ' + MoneyR(Budget))
  Else AddLab('Engag'#130, MoneyR(Y));
  AddLab('Vers'#130, Money(C) + ' ; reste '#133' payer : ' + Money(Y - C));
  If (Budget > 0) And (Y > Budget) Then
    AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'D'#130'passement du budget : ' + Money(Y - Budget));
  AddSub('Sections');
  For K := 1 To NPAGE - 1 Do AddLink(PageName[K], A_NAV + K * 1000);
End;

Procedure BuildCouple;
Var K, N : LongInt;
Begin
  For K := 0 To 1 Do
  Begin
    If K > 0 Then AddBlank;
    AddLine(K_SUB, X0, CLR_DARKBLUE, 0, 0, 0, 'Personne ' + IStr(K + 1) + ' : ' + RoleName[PRole[K]]);
    AddLab('Pr'#130'nom et nom', PFull(K));
    AddLab('T'#130'l'#130'phone', PTel[K]);
    AddLab('Courriel', PMail[K]);
    AddLab('Parents', PPar[K]);
    AddLink('Modifier la personne ' + IStr(K + 1) + '...', A_EDIT + K);
  End;
  AddSub('Le mariage');
  AddLab('Date', DLong(WDate));
  AddLab('Heure', TLong(WTime));
  AddLab('Adresse du couple', CAdr);
  AddLab('Th'#138'me', Theme);
  AddLab('Couleurs', Colors);
  If InvVise > 0 Then AddLab('Invit'#130's vis'#130's', IStr(InvVise) + ' (' + IStr(NG) + ' invitation(s) dans la liste)')
  Else AddLab('Invit'#130's vis'#130's', '-');
  If Budget > 0 Then AddLab('Budget total', Money(Budget)) Else AddLab('Budget total', '-');
  AddLink('Modifier le mariage...', A_EDIT + 2);
  AddSub('T'#130'moins');
  N := 0;
  For K := 0 To 3 Do
    If Tem[K] <> '' Then
    Begin
      AddBullet(Tem[K]);
      Inc(N);
    End;
  If N = 0 Then AddNote('Aucun t'#130'moin pour l''instant (deux '#133' quatre).');
  AddLink('Modifier les t'#130'moins...', A_EDIT + 3);
End;

Procedure BuildCer;
Var K, M, N : LongInt;
Begin
  AddSub('Type de c'#130'r'#130'monie');
  If CerType >= 0 Then AddLine(K_TEXT, X0, CLR_BLACK, 0, 0, 0, CerName[CerType])
  Else AddNote('Le type n''est pas encore choisi : choisissez-le pour ajouter les '#130'tapes qui lui sont propres.');
  M := CerMask;
  If M = 1 Then AddNote('Un mariage religieux n''a de valeur civile que si l''officiant est autoris'#130' '#133' c'#130'l'#130'brer ' +
                        'les mariages (au Qu'#130'bec, c''est le cas des ministres du culte reconnus).')
  Else If M = 4 Then AddNote('La c'#130'r'#130'monie la'#139'que est symbolique : le mariage civil doit '#136'tre c'#130'l'#130'br'#130' '#133' part.')
  Else If M = 3 Then AddNote('Mariage civil puis religieux : les '#130'tapes et documents des deux types sont list'#130's.');
  AddLab('Lieu', CerLieu);
  AddLab('Adresse', CerAdr);
  AddLab('Officiant', CerOff);
  AddLab('Heure', TLong(CerTime));
  AddLab('Dur'#130'e', CerDuree);
  AddLab('Publication des bans', DStr(CerBans));
  AddLink('Modifier le type et le lieu...', A_EDIT + 4);
  AddSub('Documents requis');
  If M = 0 Then AddNote('Choisissez d''abord le type de c'#130'r'#130'monie.')
  Else
  Begin
    N := 0;
    For K := 0 To NDOC - 1 Do
      If (DocMask[K] And M) <> 0 Then
      Begin
        AddCheck(A_DOC + K, Ord(Bit(DocOk, K)), DocName[K]);
        Inc(N);
      End;
    AddNote('Cliquez sur une case pour la cocher.');
  End;
  AddSub('D'#130'roulement');
  If NOrd = 0 Then AddNote('(aucun moment not'#130')');
  For K := 0 To NOrd - 1 Do
  Begin
    WBClear;
    WBAdd(IStr(K + 1) + '. ' + OrdTxt[K]);
    WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 0, 0, False);
  End;
  AddLink('Modifier le d'#130'roulement...', A_EDIT + 5);
  AddSub('Musique, lectures et alliances');
  AddLab('Musique', CerMus);
  AddLab('Lectures', CerLect);
  AddLab('Alliances', CerAll);
  AddLink('Modifier la musique et les lectures...', A_EDIT + 6);
  AddSub(#144'tapes de la c'#130'r'#130'monie');
  For K := 0 To NSt - 1 Do
    If StActive(K) And ((StCat_[K] = 3) Or (StCat_[K] = 2)) And (StPer[K] < 8) Then AddStep(K);
End;

Procedure BuildFp;
Var K, N, H, R : LongInt;
Begin
  ComposeAll;
  H := MinI(300, MaxI(160, VisRows * ROWH - 12));
  R := (H + 8 + ROWH - 1) Div ROWH;
  AddLine(K_CARD, X0, 0, H, 0, 0, '');
  For K := 2 To R Do AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
  AddSub('Envoi et suivi');
  N := GSentCount(1);
  AddStat(PS_DONE, CLR_BLACK, 'R'#130'servez la date : ' + IStr(N) + ' envoy'#130'(s) sur ' + IStr(NG) + ' invitation(s)');
  N := GSentCount(2);
  AddStat(PS_DONE, CLR_BLACK, 'Faire-part : ' + IStr(N) + ' envoy'#130'(s) sur ' + IStr(NG));
  N := GSentCount(4);
  AddStat(PS_DONE, CLR_BLACK, 'Remerciements : ' + IStr(N) + ' envoy'#130'(s) sur ' + IStr(NG));
  AddLink('Invit'#130's '#133' qui envoyer le faire-part', A_GFILT + 4);
  AddLink('Invit'#130's '#133' remercier', A_GFILT + 6);
  AddSub('Texte');
  If FpAuto[FpKind] <> 0 Then
    AddNote('Le texte est compos'#130' '#133' partir des donn'#130'es du plan (noms, parents, date en toutes lettres, heure, ' +
            'lieux, date limite de r'#130'ponse).')
  Else AddNote('Le texte a '#130't'#130' modifi'#130' '#133' la main ; Outils -> Recomposer le texte revient au texte automatique.');
  AddNote('Bouton Texte... : modifier les lignes ; une ligne qui commence par * est mise en valeur.');
  AddLab('Date limite de r'#130'ponse', DStr(RsvpDate));
End;

Function DressRow(I : LongInt) : String;
Begin
  DressRow := PadR(DArt[I], IW - 24) + ' ' + PadR(DStName[DStat[I]], 10) + PadL(MoneyK(DPrix[I]), 12);
End;

Function DressFor(P : LongInt) : String;
Begin
  If P = 2 Then DressFor := 'Cort'#138'ge' Else DressFor := RoleName[PRole[P]] + ' : ' + PName(P);
End;

Procedure BuildDress;
Var P, I, Tot, N, Rdy : LongInt;
Begin
  Tot := 0; Rdy := 0;
  For I := 0 To NDr - 1 Do
  Begin
    Tot := Tot + DPrix[I];
    If DStat[I] = 2 Then Inc(Rdy);
  End;
  AddBar(Pct(Rdy, NDr), CLR_DARKGREEN, IStr(Rdy) + ' pr'#136't(s) sur ' + IStr(NDr) + ' article(s)');
  AddNote('Co'#150't total des tenues : ' + Money(Tot));
  For P := 0 To 2 Do
  Begin
    AddSub(DressFor(P));
    N := 0;
    For I := 0 To NDr - 1 Do
      If DPour[I] = P Then
      Begin
        AddItem(A_DRESS + I, DStat[I] + 1, CLR_BLACK, DressRow(I));
        Inc(N);
      End;
    If N = 0 Then AddNote('(aucun article)');
  End;
End;

Procedure BuildMeal;
Var I, K, N, T, Yes, W, No, A, B : LongInt; Cnt : Array[0..4] Of LongInt;
  RN : Array[0..19] Of String[30]; RC : Array[0..19] Of LongInt; NRn : LongInt; S : String;
Begin
  AddSub('Salle de r'#130'ception');
  AddLab('Salle', SaNom);
  AddLab('Adresse', SaAdr);
  If SaCap > 0 Then AddLab('Capacit'#130, IStr(SaCap) + ' personnes') Else AddLab('Capacit'#130, '');
  If SaPrix > 0 Then AddLab('Prix de la salle', Money(SaPrix)) Else AddLab('Prix de la salle', '');
  AddLab('Heure de la r'#130'ception', TLong(RecHeure));
  AddSub('Traiteur');
  AddLab('Traiteur', TrNom);
  AddLab('T'#130'l'#130'phone', TrTel);
  AddLab('Service', ServName[Serv]);
  If TrCouv > 0 Then AddLab('Prix par couvert', Money(TrCouv)) Else AddLab('Prix par couvert', '');
  AddLink('Modifier la salle et le traiteur...', A_EDIT + 7);
  AddSub('Couverts');
  GCount(T, Yes, W, No, A, B);
  AddLab('Confirm'#130's', IStr(A) + ' adulte(s) et ' + IStr(B) + ' enfant(s)');
  AddLab('En attente', IStr(W) + ' personne(s)');
  If TrCouv > 0 Then AddLab('Co'#150't estim'#130, Money(TrCouv * (A + W)) + ' (' + IStr(A + W) + ' couverts adultes)');
  If (SaCap > 0) And (A + B + W > SaCap) Then
    AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'Attention : plus de personnes que la capacit'#130' de la salle.');
  AddSub('Menu');
  For K := 0 To 9 Do
    If (MenuTx[K] <> '') Or (K = 1) Or (K = 3) Then AddLab(MenuName[K], MenuTx[K]);
  AddLink('Modifier le menu...', A_EDIT + 8);
  AddSub('Choix des plats (invit'#130's confirm'#130's)');
  For K := 0 To 4 Do Cnt[K] := 0;
  For I := 0 To NG - 1 Do
    If GRep[I] = 1 Then Cnt[GRepas[I]] := Cnt[GRepas[I]] + GAd[I];
  For K := 1 To 3 Do
  Begin
    S := MenuTx[K + 2];
    If S = '' Then S := MenuName[K + 2];
    AddStat(PS_NONE, CLR_BLACK, PadL(IStr(Cnt[K]), 3) + '  ' + S);
  End;
  AddStat(PS_NONE, CLR_BLACK, PadL(IStr(B), 3) + '  repas des enfants');
  If Cnt[0] > 0 Then AddStat(PS_NONE, CLR_DARKGRAY, PadL(IStr(Cnt[0]), 3) + '  choix '#133' faire');
  AddSub('Restrictions alimentaires');
  NRn := 0;
  For I := 0 To NG - 1 Do
    If (GRep[I] <> 2) And (Trim(GRestr[I]) <> '') Then
    Begin
      S := NormS(GRestr[I]);
      K := 0;
      While (K < NRn) And (NormS(RN[K]) <> S) Do Inc(K);
      If K < NRn Then RC[K] := RC[K] + 1
      Else If NRn < 20 Then
      Begin
        RN[NRn] := GRestr[I]; RC[NRn] := 1;
        Inc(NRn);
      End;
    End;
  If NRn = 0 Then AddNote('Aucune restriction not'#130'e dans la liste des invit'#130's.');
  For K := 0 To NRn - 1 Do AddBullet(RN[K] + ' : ' + IStr(RC[K]) + ' invitation(s)');
End;

Procedure BuildTables;
Var T, I, N, P : LongInt;
Begin
  AddPara(IStr(NTab) + ' table(s) de ' + IStr(TabCap) + ' places. Le placement se fait dans la fiche de chaque ' +
          'invit'#130' (Table) ou par le bouton Placer.');
  For T := 1 To NTab Do
  Begin
    N := TabCount(T);
    AddSub(TabName(T) + '  (' + IStr(N) + '/' + IStr(TabCap) + ')');
    If N > TabCap Then AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'Table trop pleine.');
    For I := 0 To NG - 1 Do
      If (GTab[I] = T) And (GRep[I] <> 2) Then
        AddItem(A_GUEST + I, 1 + 2 * Ord(GRep[I] = 1), CLR_BLACK,
                PadR(GNom[I], IW - 6) + PadL(IStr(GPers(I)), 5));
  End;
  AddSub('Invit'#130's sans table');
  N := 0; P := 0;
  For I := 0 To NG - 1 Do
    If ((GTab[I] = 0) Or (GTab[I] > NTab)) And (GRep[I] <> 2) Then
    Begin
      AddItem(A_GUEST + I, 1 + 2 * Ord(GRep[I] = 1), CLR_BLACK, PadR(GNom[I], IW - 6) + PadL(IStr(GPers(I)), 5));
      Inc(N);
      P := P + GPers(I);
    End;
  If N = 0 Then AddNote('Tous les invit'#130's ont une table.')
  Else AddNote(IStr(P) + ' personne(s) sans table.');
End;

{ --- invites --- }

Function GuestMatch(I : LongInt) : Boolean;
Var R : Boolean;
Begin
  Case GFilt Of
    1 : R := GRep[I] = 0;
    2 : R := GRep[I] = 1;
    3 : R := GRep[I] = 2;
    4 : R := (GEnv[I] And 2) = 0;
    5 : R := (GRep[I] <> 2) And ((GTab[I] = 0) Or (GTab[I] > NTab));
    6 : R := (GRep[I] = 1) And ((GEnv[I] And 4) = 0);
  Else R := True;
  End;
  If R And (GFind <> '') Then
    R := Contains(GNom[I], NormS(GFind)) Or Contains(GAdr[I], NormS(GFind)) Or Contains(GRestr[I], NormS(GFind));
  GuestMatch := R;
End;

Function GKeyLess(A, B : LongInt) : Boolean;
Var Ka, Kb : LongInt;
Begin
  Case GSort Of
    1 : Begin Ka := GCote[A]; Kb := GCote[B]; End;
    2 : Begin Ka := GGrp[A]; Kb := GGrp[B]; End;
    3 : Begin Ka := GRep[A]; Kb := GRep[B]; End;
    4 :
      Begin
        Ka := GTab[A]; Kb := GTab[B];
        If Ka = 0 Then Ka := 999;
        If Kb = 0 Then Kb := 999;
      End;
  Else
    Begin
      Ka := 0; Kb := 0;
    End;
  End;
  If Ka <> Kb Then GKeyLess := Ka < Kb
  Else GKeyLess := NormS(GNom[A]) < NormS(GNom[B]);
End;

Procedure SortGuests;
Var I, J, T : LongInt;
Begin
  For I := 0 To NG - 1 Do GOrd[I] := I;
  For I := 1 To NG - 1 Do
  Begin
    T := GOrd[I];
    J := I;
    While (J > 0) And GKeyLess(T, GOrd[J - 1]) Do
    Begin
      GOrd[J] := GOrd[J - 1];
      Dec(J);
    End;
    GOrd[J] := T;
  End;
End;

Function GPast(I : LongInt) : LongInt;
Begin
  Case GRep[I] Of
    1 : GPast := PS_DONE;
    2 : GPast := PS_NO;
  Else GPast := PS_TODO;
  End;
End;

Function GuestRow(I : LongInt) : String;
Var S, F : String;
Begin
  If GEnf[I] > 0 Then S := IStr(GAd[I]) + '+' + IStr(GEnf[I]) Else S := IStr(GAd[I]);
  F := '';
  If (GEnv[I] And 2) <> 0 Then F := 'FP';
  If (GEnv[I] And 4) <> 0 Then F := 'M ';
  If GTab[I] > 0 Then GuestRow := PadR(GNom[I], IW - 15) + PadL(S, 5) + '   ' + PadR(F, 2) + PadL(IStr(GTab[I]), 5)
  Else GuestRow := PadR(GNom[I], IW - 15) + PadL(S, 5) + '   ' + PadR(F, 2) + PadL('-', 5);
End;

Procedure BuildGuests;
Var K, I, N, T, Yes, W, No, A, B, Grp : LongInt;
Begin
  GCount(T, Yes, W, No, A, B);
  AddPara(IStr(NG) + ' invitation(s), ' + IStr(T) + ' personne(s) : ' + IStr(Yes) + ' confirm'#130'e(s), ' + IStr(W) +
          ' en attente, ' + IStr(No) + ' refus'#130'e(s).');
  SortGuests;
  AddCols(PadR('Nom', IW - 15) + PadL('Pers.', 5) + '   ' + 'Env' + ' Tab');
  N := 0; Grp := -1;
  For K := 0 To NG - 1 Do
  Begin
    I := GOrd[K];
    If Not GuestMatch(I) Then Continue;
    If (GSort >= 1) And (GSort <= 3) Then
    Begin
      Case GSort Of
        1 : A := GCote[I];
        2 : A := GGrp[I];
      Else A := GRep[I];
      End;
      If A <> Grp Then
      Begin
        Grp := A;
        Case GSort Of
          1 : If A = 2 Then AddSub('C'#147't'#130' commun') Else AddSub('C'#147't'#130' ' + DeNom(PName(A)));
          2 : AddSub(GrpName[A]);
        Else AddSub(RepName[A]);
        End;
      End;
    End;
    AddItem(A_GUEST + I, GPast(I), CLR_BLACK, GuestRow(I));
    Inc(N);
  End;
  If N = 0 Then
  Begin
    AddBlank;
    If NG = 0 Then AddNote('Aucun invit'#130' : cliquez sur Ajouter... pour commencer la liste.')
    Else AddNote('Aucun invit'#130' ne correspond au filtre.');
  End
  Else If N < NG Then AddNote(IStr(N) + ' invitation(s) affich'#130'e(s) sur ' + IStr(NG) + '.');
  AddBlank;
  AddNote('Env : FP faire-part envoy'#130', M remerciement envoy'#130'. Espace : r'#130'ponse suivante.');
End;

{ --- budget --- }

Function ExpRow(I : LongInt) : String;
Begin
  ExpRow := PadR(ELib[I], IW - 30) + PadL(MoneyK(EPrev[I]), 10) + PadL(MoneyK(EReel[I]), 10) +
            PadL(MoneyK(ERest(I)), 10);
End;

Procedure BuildBudget;
Var C, I, N, A, B, V, Eng, SP : LongInt;
Begin
  BTotals(A, B, V);
  Eng := 0;
  For I := 0 To NE - 1 Do Eng := Eng + ECost(I);
  If Budget > 0 Then
  Begin
    AddBar(Pct(Eng Div 100, Budget Div 100), CLR_DARKCYAN, IStr(Pct(Eng Div 100, Budget Div 100)) +
           ' % du budget de ' + MoneyR(Budget));
    If Eng > Budget Then AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'Engag'#130' : ' + MoneyR(Eng) + ', d'#130'passement de ' +
                                 MoneyR(Eng - Budget))
    Else AddNote('Engag'#130' : ' + MoneyR(Eng) + ' ; disponible : ' + MoneyR(Budget - Eng));
  End
  Else AddNote('Fixez le budget total dans la page Les mari'#130's.');
  AddCols(PadR('Poste', IW - 30) + PadL('Pr'#130'vu', 10) + PadL('R'#130'el', 10) + PadL('Reste', 10));
  For C := 0 To NBCAT - 1 Do
  Begin
    N := 0; SP := 0;
    For I := 0 To NE - 1 Do
      If ECat[I] = C Then
      Begin
        Inc(N);
        SP := SP + EPrev[I];
      End;
    If N = 0 Then Continue;
    AddLine(K_SUB, X0, CLR_DARKBLUE, 0, 0, 0, BCatName[C]);
    For I := 0 To NE - 1 Do
      If ECat[I] = C Then AddItem(A_EXP + I, PS_NONE, CLR_BLACK, ExpRow(I));
  End;
  AddBlank;
  AddTotal(PadR('Total', IW - 30) + PadL(MoneyK(A), 10) + PadL(MoneyK(B), 10) + PadL(MoneyK(Eng - V), 10));
  AddLab('Total vers'#130, Money(V));
  AddLab('Reste '#133' payer', Money(Eng - V));
  If Budget > 0 Then
  Begin
    If A > Budget Then AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'Le pr'#130'vu d'#130'passe le budget de ' + Money(A - Budget))
    Else AddLab('Marge sur le pr'#130'vu', Money(Budget - A));
    If Eng > Budget Then AddLine(K_TEXT, X0, CLR_RED, 0, 0, 0, 'L''engag'#130' d'#130'passe le budget de ' + Money(Eng - Budget))
    Else AddLab(#144'cart avec le budget', Money(Budget - Eng) + ' disponible(s)');
  End;
  AddNote('Montants en dollars. R'#130'el vide : le pr'#130'vu compte dans l''engag'#130'. Reste = engag'#130' - vers'#130'.');
End;

{ --- prestataires --- }

Function VendRow(I : LongInt) : String;
Begin
  VendRow := PadR(VTName[VType[I]], 15) + ' ' + PadR(VNom[I], IW - 27) + PadL(MoneyK(VPrix[I]), 11);
End;

Procedure BuildVend;
Var T, I, N, Tot, Ac, R : LongInt;
Begin
  Tot := 0; Ac := 0; R := 0;
  For I := 0 To NV - 1 Do
  Begin
    Tot := Tot + VPrix[I];
    Ac := Ac + VAcpt[I];
    If VStat[I] = 2 Then Inc(R);
  End;
  AddBar(Pct(R, NV), CLR_DARKGREEN, IStr(R) + ' r'#130'serv'#130'(s) sur ' + IStr(NV));
  AddNote('Total ' + MoneyR(Tot) + ' ; acomptes vers'#130's ' + MoneyR(Ac) + ' ; reste ' + MoneyR(Tot - Ac));
  AddCols(PadR('Type', 15) + ' ' + PadR('Nom', IW - 27) + PadL('Prix', 11));
  N := 0;
  For T := 0 To NVT - 1 Do
    For I := 0 To NV - 1 Do
      If VType[I] = T Then
      Begin
        AddItem(A_VEND + I, VStat[I] + 1, CLR_BLACK, VendRow(I));
        Inc(N);
      End;
  If N = 0 Then AddNote('Aucun prestataire : cliquez sur Ajouter...');
  AddSub('Prestataires '#133' pr'#130'voir');
  For T := 0 To 9 Do
  Begin
    N := 0;
    For I := 0 To NV - 1 Do
      If VType[I] = T Then Inc(N);
    If N = 0 Then AddStat(PS_TODO, CLR_DARKGRAY, VTName[T] + ' : aucun');
  End;
End;

Procedure BuildDay;
Var I, P : LongInt; S, H : String;
Begin
  AddPara(DLong(WDate) + ' : le d'#130'roulement de la journ'#130'e, '#133' remettre aux t'#130'moins et aux prestataires.');
  AddSub('Horaire');
  If NHr = 0 Then AddNote('(horaire vide)');
  For I := 0 To NHr - 1 Do
  Begin
    S := HrTxt[I];
    P := Pos(' ', S);
    If (P > 0) And (P <= 6) Then
    Begin
      H := Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 255);
    End
    Else H := '';
    AddItem(A_HOUR + I, PS_NONE, CLR_BLACK, PadL(H, 5) + '   ' + S);
  End;
  AddLink('Modifier l''horaire...', A_EDIT + 9);
  AddSub(#144'tapes du jour J');
  For I := 0 To NSt - 1 Do
    If StActive(I) And (StPer[I] = 8) Then AddStep(I);
  AddSub(#183' confier aux t'#130'moins');
  AddBullet('Alliances, documents de la c'#130'r'#130'monie et enveloppes des prestataires.');
  AddBullet('Liste des num'#130'ros de t'#130'l'#130'phone (prestataires, salle, transport).');
  AddBullet('Trousse d''urgence et horaire imprim'#130'.');
End;

Procedure BuildHoney;
Var K, I : LongInt;
Begin
  AddSub('Voyage');
  AddLab('Destination', LmDest);
  AddLab('D'#130'part', DLong(LmDep));
  AddLab('Retour', DLong(LmRet));
  If (LmDep <> 0) And (LmRet > LmDep) Then AddLab('Dur'#130'e', IStr(LmRet - LmDep) + ' nuit(s)');
  AddLab('Transport', LmTrans);
  AddLab('H'#130'bergement', LmHotel);
  AddLab('Note', LmNote);
  AddLink('Modifier le voyage...', A_EDIT + 10);
  AddSub('Pr'#130'paratifs');
  For K := 0 To NHDOC - 1 Do AddCheck(A_HDOC + K, Ord(Bit(LmOk, K)), HDocName[K]);
  AddSub(#144'tapes de la lune de miel');
  For I := 0 To NSt - 1 Do
    If StActive(I) And (StCat_[I] = 11) Then AddStep(I);
End;

Procedure BuildAfter;
Var I, Yes, Th : LongInt;
Begin
  AddPara('Le mariage est c'#130'l'#130'br'#130' : il reste '#133' remercier, r'#130'gler les comptes et garder les souvenirs.');
  AddSub(#144'tapes apr'#138's le mariage');
  For I := 0 To NSt - 1 Do
    If StActive(I) And (StPer[I] = 9) Then AddStep(I);
  AddSub('Cartes de remerciement');
  Yes := 0; Th := 0;
  For I := 0 To NG - 1 Do
    If GRep[I] = 1 Then
    Begin
      Inc(Yes);
      If (GEnv[I] And 4) <> 0 Then Inc(Th);
    End;
  AddBar(Pct(Th, Yes), CLR_DARKGREEN, IStr(Th) + ' envoy'#130'e(s) sur ' + IStr(Yes));
  AddNote('Une carte par invitation confirm'#130'e.');
  AddLink('Invit'#130's '#133' remercier', A_GFILT + 6);
  AddLink('Carte de remerciement', A_NAV + P_FP * 1000 + 2);
  AddSub('Conseils');
  AddBullet('Envoyez les remerciements dans les deux '#133' trois mois, en nommant le cadeau re'#135'u.');
  AddBullet('Changement de nom (si voulu) : permis de conduire, carte d''assurance maladie, passeport, banques, ' +
            'employeur.');
  AddBullet('Faites nettoyer la robe rapidement et rangez-la '#133' l''abri de la lumi'#138're.');
  AddBullet('Gardez une copie de l''acte de mariage avec vos papiers importants.');
End;

Procedure PageTitles;
Begin
  PTitle := PageName[Page];
  PSub := '';
  Case Page Of
    P_STEPS : If (PArg >= 0) And (PArg < NPER) Then PSub := PerName[PArg] Else PSub := 'Toutes les p'#130'riodes';
    P_FP : PSub := FpKName[FpKind] + ' - ' + ModName[FpModel];
    P_MEAL : If PArg = 1 Then PSub := 'Plan de tables' Else PSub := 'Salle et menu';
    P_DASH : PSub := DLong(WDate);
  End;
End;

Procedure BuildPage;
Begin
  ClearLines;
  PageTitles;
  Case Page Of
    P_DASH : BuildDash;
    P_COUPLE : BuildCouple;
    P_CER : BuildCer;
    P_STEPS : BuildSteps;
    P_FP : BuildFp;
    P_DRESS : BuildDress;
    P_MEAL : If PArg = 1 Then BuildTables Else BuildMeal;
    P_GUESTS : BuildGuests;
    P_BUDGET : BuildBudget;
    P_VEND : BuildVend;
    P_DAY : BuildDay;
    P_HONEY : BuildHoney;
    P_AFTER : BuildAfter;
  End;
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
End;

{ --- fiche de l'element choisi --- }

Procedure FAdd(L, V : String);
Begin
  WBClear;
  If L <> '' Then WBAdd(L + ' : ' + V) Else WBAdd(V);
  If L <> '' Then WrapWB(0, 0, TW, 0, 0, 0, Length(L) + 3, True) Else WrapWB(0, 0, TW, 0, 0, 0, 0, True);
End;

Procedure BuildDetail;
Var K, I : LongInt; S : String;
Begin
  NFL := 0;
  If Not SelValid Then Exit;
  K := SelArg Div 10000; I := SelArg Mod 10000;
  Case K Of
    1 :
      Begin
        FAdd('', StTit[I]);
        FAdd('P'#130'riode', PerName[StPer[I]] + ' ; ' + CatName[StCat_[I]]);
        If StEch[I] <> 0 Then S := DStr(StDue(I)) + ' (fix'#130'e)' Else S := DStr(StDue(I));
        If S = '' Then S := '(date du mariage '#133' fixer)';
        If StLate(I) Then S := S + ' - EN RETARD';
        FAdd(#144'ch'#130'ance', S + ' ; ' + StName[StStat[I]]);
        If StNote[I] <> '' Then FAdd('Note', StNote[I]);
        FAdd('', StDesc[I]);
      End;
    2 :
      Begin
        FAdd('', GNom[I]);
        If GCote[I] = 2 Then S := 'commun' Else S := PName(GCote[I]);
        FAdd('C'#147't'#130, S + ' ; ' + GrpName[GGrp[I]] + ' ; ' + RepName[GRep[I]]);
        FAdd('Personnes', IStr(GAd[I]) + ' adulte(s), ' + IStr(GEnf[I]) + ' enfant(s)');
        S := '';
        If (GEnv[I] And 1) <> 0 Then S := S + 'R'#130'servez la date, ';
        If (GEnv[I] And 2) <> 0 Then S := S + 'faire-part, ';
        If (GEnv[I] And 4) <> 0 Then S := S + 'remerciement, ';
        If S = '' Then S := 'rien, ' ;
        S := Copy(S, 1, Length(S) - 2);
        FAdd('Envoy'#130, S);
        If GRepas[I] = 0 Then S := '('#133' choisir)'
        Else If GRepas[I] = 4 Then S := 'repas des enfants'
        Else
        Begin
          S := MenuTx[GRepas[I] + 2];
          If S = '' Then S := MenuName[GRepas[I] + 2];
        End;
        If GRestr[I] <> '' Then S := S + ' ; ' + GRestr[I];
        If GTab[I] > 0 Then S := S + ' ; ' + TabName(GTab[I]);
        FAdd('Repas', S);
        FAdd('Adresse', GAdr[I]);
      End;
    3 :
      Begin
        FAdd('', ELib[I] + ' (' + BCatName[ECat[I]] + ')');
        FAdd('Pr'#130'vu', Money(EPrev[I]));
        FAdd('R'#130'el', Money(EReel[I]));
        FAdd('Vers'#130, Money(EVers[I]));
        FAdd('Reste '#133' payer', Money(ERest(I)));
        If ENote[I] <> '' Then FAdd('Note', ENote[I]);
      End;
    4 :
      Begin
        FAdd('', VNom[I] + ' (' + VTName[VType[I]] + ')');
        FAdd('Statut', VStName[VStat[I]] + ' ; contrat : ' + DStr(VCtr[I]));
        FAdd('Contact', VTel[I] + '  ' + VMail[I]);
        FAdd('Prix', Money(VPrix[I]) + ' ; acompte ' + Money(VAcpt[I]) + ' ; reste ' + Money(VPrix[I] - VAcpt[I]));
        If VNote[I] <> '' Then FAdd('Note', VNote[I]);
      End;
    5 :
      Begin
        FAdd('', DArt[I] + ' (' + DressFor(DPour[I]) + ')');
        FAdd('Boutique', DBout[I] + ' ; ' + Money(DPrix[I]) + ' ; ' + DStName[DStat[I]]);
        S := DStr(DEs1[I]);
        If DEs2[I] <> 0 Then S := S + ' et ' + DStr(DEs2[I]);
        If S = '' Then S := '-';
        FAdd('Essayages', S);
        If DRet[I] <> '' Then FAdd('Retouches', DRet[I]);
        If DCue[I] <> 0 Then FAdd('Cueillette', DLong(DCue[I]));
      End;
  End;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Const
  PS_LATE = 6;
  DiscW : Array[0..11] Of LongInt = (2, 4, 5, 5, 6, 6, 6, 6, 5, 5, 4, 2);
  DiscI : Array[0..9] Of LongInt = (2, 3, 4, 5, 5, 5, 5, 4, 3, 2);

Var
  UpdT, UpdB, UpdL, UpdR : LongInt;    { zone a mettre a jour (depuis le haut) }
  ClipOn, ClipT, ClipB, ClipL, ClipR : LongInt;

Procedure Fill(X1, Yt1, X2, Yt2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If ClipOn <> 0 Then
  Begin
    If X1 < ClipL Then X1 := ClipL;
    If X2 > ClipR Then X2 := ClipR;
    If Yt1 < ClipT Then Yt1 := ClipT;
    If Yt2 > ClipB Then Yt2 := ClipB;
  End;
  If (X2 <= X1) Or (Yt2 <= Yt1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure GLn(X1, Yt1, X2, Yt2, C : LongInt);
Var P : Array[0..1] Of LongInt; T : LongInt;
Begin
  If ClipOn <> 0 Then
  Begin
    If Yt1 = Yt2 Then
    Begin
      If (Yt1 < ClipT) Or (Yt1 >= ClipB) Then Exit;
      If X1 > X2 Then
      Begin
        T := X1; X1 := X2; X2 := T;
      End;
      If X1 < ClipL Then X1 := ClipL;
      If X2 >= ClipR Then X2 := ClipR - 1;
      If X2 < X1 Then Exit;
    End
    Else If X1 = X2 Then
    Begin
      If (X1 < ClipL) Or (X1 >= ClipR) Then Exit;
      If Yt1 > Yt2 Then
      Begin
        T := Yt1; Yt1 := Yt2; Yt2 := T;
      End;
      If Yt1 < ClipT Then Yt1 := ClipT;
      If Yt2 >= ClipB Then Yt2 := ClipB - 1;
      If Yt2 < Yt1 Then Exit;
    End
    Else If (Yt1 < ClipT) Or (Yt1 >= ClipB) Or (Yt2 < ClipT) Or (Yt2 >= ClipB) Or (X1 < ClipL) Or
            (X2 < ClipL) Or (X1 >= ClipR) Or (X2 >= ClipR) Then Exit;
  End;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Yt1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Yt2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Box(X1, Yt1, X2, Yt2, C : LongInt);
Begin
  GLn(X1, Yt1, X2, Yt1, C);
  GLn(X2, Yt1, X2, Yt2, C);
  GLn(X2, Yt2, X1, Yt2, C);
  GLn(X1, Yt2, X1, Yt1, C);
End;

{ relief de Warp 3 : saillant ou creux }
Procedure Bevel(X1, Yt1, X2, Yt2 : LongInt; Raised : Boolean);
Begin
  If Raised Then
  Begin
    GLn(X1, Yt1, X2 - 1, Yt1, CLR_WHITE);
    GLn(X1, Yt1, X1, Yt2 - 1, CLR_WHITE);
    GLn(X1, Yt2, X2, Yt2, CLR_BLACK);
    GLn(X2, Yt1, X2, Yt2, CLR_BLACK);
    GLn(X1 + 1, Yt2 - 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
    GLn(X2 - 1, Yt1 + 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
  End
  Else
  Begin
    GLn(X1, Yt1, X2, Yt1, CLR_DARKGRAY);
    GLn(X1, Yt1, X1, Yt2, CLR_DARKGRAY);
    GLn(X1 + 1, Yt1 + 1, X2 - 1, Yt1 + 1, CLR_BLACK);
    GLn(X1 + 1, Yt1 + 1, X1 + 1, Yt2 - 1, CLR_BLACK);
    GLn(X1, Yt2, X2, Yt2, CLR_WHITE);
    GLn(X2, Yt1, X2, Yt2, CLR_WHITE);
  End;
End;

Procedure TextT(X, Yt : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  If ClipOn <> 0 Then
  Begin
    If (Yt < ClipT) Or (Yt + 16 > ClipB) Then Exit;
    If X + Length(S) * 8 > ClipR Then S := Copy(S, 1, MaxI(0, (ClipR - X) Div 8));
    If S = '' Then Exit;
  End;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Yt - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Yt;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte centre sur Cx }
Procedure TextC(Cx, Yt : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TextT(Cx - Length(S) * 4, Yt, S, Fg, Bg);
End;

{ la zone (Yt1..Yt2) touche-t-elle la zone a mettre a jour ? }
Function NeedY(Yt1, Yt2 : LongInt) : Boolean;
Begin
  NeedY := (Yt2 > UpdT) And (Yt1 < UpdB);
End;

Function NeedXY(X1, Yt1, X2, Yt2 : LongInt) : Boolean;
Begin
  NeedXY := (Yt2 > UpdT) And (Yt1 < UpdB) And (X2 > UpdL) And (X1 < UpdR);
End;

Function ISqrt(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  If V <= 0 Then
  Begin
    ISqrt := 0;
    Exit;
  End;
  While (R + 1) * (R + 1) <= V Do Inc(R);
  ISqrt := R;
End;

{ disque plein de rayon R centre en (Cx, Cy) }
Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, Hw : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    Hw := ISqrt(R * R - Dy * Dy);
    Fill(Cx - Hw, Cy + Dy, Cx + Hw + 1, Cy + Dy + 1, C);
  End;
End;

{ ellipse pleine (demi-axes A, B) }
Procedure Ellipse(Cx, Cy, A, B, C : LongInt);
Var Dy, Hw : LongInt;
Begin
  If B <= 0 Then Exit;
  For Dy := -B To B Do
  Begin
    Hw := A * ISqrt(B * B - Dy * Dy) Div B;
    Fill(Cx - Hw, Cy + Dy, Cx + Hw + 1, Cy + Dy + 1, C);
  End;
End;

{ cercle (24 segments) }
Procedure Circle(Cx, Cy, R, C : LongInt);
Var K, X1, Y1, X2, Y2 : LongInt;
Begin
  For K := 0 To 23 Do
  Begin
    X1 := Cx + R * CosT[K] Div 1000; Y1 := Cy - R * CosT[(K + 18) Mod 24] Div 1000;
    X2 := Cx + R * CosT[K + 1] Div 1000; Y2 := Cy - R * CosT[(K + 19) Mod 24] Div 1000;
    GLn(X1, Y1, X2, Y2, C);
  End;
End;

{ anneau epais (alliance) }
Procedure Ring(Cx, Cy, R, C : LongInt);
Begin
  Circle(Cx, Cy, R, C);
  Circle(Cx, Cy, R - 1, C);
  If R > 6 Then Circle(Cx, Cy, R - 2, C);
End;

{ coeur dans un carre de cote 2R a partir de (X, Yt) }
Procedure Heart(X, Yt, R, C : LongInt);
Var Dy, Hw, H : LongInt;
Begin
  Disc(X + R Div 2, Yt + R Div 2, R Div 2, C);
  Disc(X + R + R Div 2, Yt + R Div 2, R Div 2, C);
  H := R + R Div 2;
  For Dy := 0 To H Do
  Begin
    Hw := R * (H - Dy) Div H;
    Fill(X + R - Hw, Yt + R Div 2 + Dy, X + R + Hw + 1, Yt + R Div 2 + Dy + 1, C);
  End;
End;

{ crochet (case cochee, pastille completee) }
Procedure Check(X, Yt, C : LongInt);
Begin
  GLn(X, Yt + 4, X + 2, Yt + 7, C);
  GLn(X, Yt + 3, X + 2, Yt + 6, C);
  GLn(X + 2, Yt + 7, X + 7, Yt, C);
  GLn(X + 2, Yt + 6, X + 6, Yt, C);
End;

{ pastille de statut (12 x 12) a partir de (X, Yt + 2) }
Procedure Pastille(Ps, X, Yt : LongInt);
Var K, Cx, Ol, Fi : LongInt;
Begin
  If Ps = PS_NONE Then Exit;
  Cx := X + 6;
  Case Ps Of
    PS_TODO : Begin Ol := CLR_DARKGRAY; Fi := CLR_PALEGRAY; End;
    PS_DOING : Begin Ol := CLR_BROWN; Fi := CLR_YELLOW; End;
    PS_DONE : Begin Ol := CLR_DARKGREEN; Fi := CLR_DARKGREEN; End;
    PS_NO : Begin Ol := CLR_DARKRED; Fi := CLR_RED; End;
    PS_LATE : Begin Ol := CLR_DARKRED; Fi := CLR_RED; End;
  Else Begin Ol := CLR_DARKGRAY; Fi := CLR_WHITE; End;
  End;
  For K := 0 To 11 Do Fill(Cx - DiscW[K], Yt + 2 + K, Cx + DiscW[K], Yt + 3 + K, Ol);
  For K := 0 To 9 Do Fill(Cx - DiscI[K], Yt + 3 + K, Cx + DiscI[K], Yt + 4 + K, Fi);
  Case Ps Of
    PS_DONE : Check(X + 3, Yt + 4, CLR_WHITE);
    PS_NA : GLn(X + 3, Yt + 8, X + 8, Yt + 8, CLR_DARKGRAY);
    PS_NO :
      Begin
        GLn(X + 3, Yt + 5, X + 8, Yt + 10, CLR_WHITE);
        GLn(X + 3, Yt + 10, X + 8, Yt + 5, CLR_WHITE);
      End;
    PS_LATE :
      Begin
        Fill(X + 5, Yt + 4, X + 7, Yt + 9, CLR_WHITE);
        Fill(X + 5, Yt + 10, X + 7, Yt + 12, CLR_WHITE);
      End;
    PS_DOING : Fill(X + 3, Yt + 7, X + 9, Yt + 9, CLR_BROWN);
  End;
End;

{ --- icones 16 x 16 des sections --- }
Procedure DrawIcon(S, X, Y : LongInt);
Var K : LongInt;
Begin
  Case S Of
    P_DASH :
      Begin
        Fill(X + 1, Y + 2, X + 15, Y + 14, CLR_WHITE);
        Box(X + 1, Y + 2, X + 15, Y + 14, CLR_DARKBLUE);
        Fill(X + 3, Y + 9, X + 6, Y + 13, CLR_RED);
        Fill(X + 7, Y + 6, X + 10, Y + 13, CLR_YELLOW);
        Fill(X + 11, Y + 4, X + 14, Y + 13, CLR_DARKGREEN);
      End;
    P_COUPLE :
      Begin
        Ring(X + 6, Y + 9, 4, CLR_BROWN);
        Ring(X + 10, Y + 8, 4, CLR_YELLOW);
        Fill(X + 9, Y + 2, X + 12, Y + 4, CLR_CYAN);
      End;
    P_CER :
      Begin
        Fill(X + 3, Y + 8, X + 13, Y + 15, CLR_WHITE);
        Box(X + 3, Y + 8, X + 13, Y + 15, CLR_BLACK);
        For K := 0 To 4 Do GLn(X + 3 + K, Y + 8 - K, X + 13 - K, Y + 8 - K, CLR_DARKRED);
        GLn(X + 8, Y, X + 8, Y + 4, CLR_BROWN);
        GLn(X + 6, Y + 1, X + 10, Y + 1, CLR_BROWN);
        Fill(X + 7, Y + 11, X + 10, Y + 15, CLR_BROWN);
      End;
    P_STEPS :
      Begin
        Fill(X + 2, Y + 1, X + 14, Y + 15, CLR_WHITE);
        Box(X + 2, Y + 1, X + 14, Y + 15, CLR_BLACK);
        Check(X + 3, Y + 3, CLR_DARKGREEN);
        Check(X + 3, Y + 8, CLR_DARKGREEN);
        GLn(X + 11, Y + 5, X + 13, Y + 5, CLR_DARKGRAY);
        GLn(X + 11, Y + 10, X + 13, Y + 10, CLR_DARKGRAY);
        Fill(X + 4, Y + 12, X + 8, Y + 14, CLR_PALEGRAY);
      End;
    P_FP :
      Begin
        Fill(X + 1, Y + 4, X + 15, Y + 14, CLR_WHITE);
        Box(X + 1, Y + 4, X + 15, Y + 14, CLR_BLACK);
        GLn(X + 1, Y + 4, X + 8, Y + 9, CLR_BLACK);
        GLn(X + 15, Y + 4, X + 8, Y + 9, CLR_BLACK);
        Heart(X + 6, Y + 8, 2, CLR_RED);
      End;
    P_DRESS :
      Begin
        Fill(X + 6, Y + 1, X + 10, Y + 6, CLR_PINK);
        For K := 0 To 8 Do Fill(X + 6 - K Div 2, Y + 6 + K, X + 10 + K Div 2, Y + 7 + K, CLR_PINK);
        GLn(X + 5, Y + 1, X + 6, Y + 1, CLR_DARKPINK);
        GLn(X + 10, Y + 1, X + 11, Y + 1, CLR_DARKPINK);
        GLn(X + 6, Y + 6, X + 9, Y + 6, CLR_DARKPINK);
      End;
    P_MEAL :
      Begin
        Disc(X + 8, Y + 8, 6, CLR_DARKGRAY);
        Disc(X + 8, Y + 8, 5, CLR_WHITE);
        Disc(X + 8, Y + 8, 3, CLR_PALEGRAY);
        GLn(X + 1, Y + 2, X + 1, Y + 14, CLR_DARKGRAY);
        GLn(X + 15, Y + 2, X + 15, Y + 14, CLR_DARKGRAY);
        GLn(X + 14, Y + 2, X + 14, Y + 7, CLR_DARKGRAY);
      End;
    P_GUESTS :
      Begin
        Disc(X + 5, Y + 4, 2, CLR_BROWN);
        Fill(X + 2, Y + 8, X + 9, Y + 15, CLR_DARKBLUE);
        Disc(X + 11, Y + 5, 2, CLR_BROWN);
        Fill(X + 8, Y + 9, X + 15, Y + 15, CLR_DARKRED);
      End;
    P_BUDGET :
      Begin
        Disc(X + 8, Y + 8, 7, CLR_BROWN);
        Disc(X + 8, Y + 8, 6, CLR_YELLOW);
        TextT(X + 4, Y, '$', CLR_BROWN, CLR_YELLOW);
      End;
    P_VEND :
      Begin
        Fill(X + 1, Y + 5, X + 15, Y + 14, CLR_BROWN);
        Box(X + 1, Y + 5, X + 15, Y + 14, CLR_BLACK);
        Box(X + 5, Y + 2, X + 11, Y + 5, CLR_BLACK);
        GLn(X + 1, Y + 9, X + 15, Y + 9, CLR_BLACK);
        Fill(X + 7, Y + 8, X + 10, Y + 11, CLR_YELLOW);
      End;
    P_DAY :
      Begin
        Disc(X + 8, Y + 8, 7, CLR_DARKBLUE);
        Disc(X + 8, Y + 8, 6, CLR_WHITE);
        GLn(X + 8, Y + 8, X + 8, Y + 3, CLR_BLACK);
        GLn(X + 8, Y + 8, X + 12, Y + 8, CLR_BLACK);
      End;
    P_HONEY :
      Begin
        Disc(X + 11, Y + 4, 3, CLR_YELLOW);
        Fill(X + 1, Y + 13, X + 15, Y + 16, CLR_CYAN);
        GLn(X + 6, Y + 13, X + 5, Y + 4, CLR_BROWN);
        GLn(X + 7, Y + 13, X + 6, Y + 4, CLR_BROWN);
        GLn(X + 5, Y + 4, X + 1, Y + 6, CLR_DARKGREEN);
        GLn(X + 5, Y + 4, X + 9, Y + 6, CLR_DARKGREEN);
        GLn(X + 5, Y + 4, X + 3, Y + 2, CLR_DARKGREEN);
        GLn(X + 5, Y + 4, X + 8, Y + 2, CLR_DARKGREEN);
      End;
  Else
    Heart(X + 2, Y + 2, 6, CLR_RED);
  End;
End;

{ --- arbre du sommaire --- }

Function HasKids(S : LongInt) : Boolean;
Begin
  HasKids := (S = P_STEPS) Or (S = P_FP) Or (S = P_MEAL);
End;

Procedure AddRow(K, S, Pg, A : LongInt; T : String);
Begin
  If NR >= MAXR Then Exit;
  RKind[NR] := K; RSec[NR] := S; RPage[NR] := Pg; RArg[NR] := A; RTxt[NR] := Copy(T, 1, 30);
  Inc(NR);
End;

Procedure BuildTree;
Var S, K : LongInt;
Begin
  NR := 0;
  For S := 0 To NPAGE - 1 Do
  Begin
    If S = P_STEPS Then AddRow(0, S, S, -1, PageName[S])
    Else If S = P_FP Then AddRow(0, S, S, FpKind, PageName[S])
    Else AddRow(0, S, S, 0, PageName[S]);
    If HasKids(S) And (SecOpen[S] <> 0) Then
      Case S Of
        P_STEPS : For K := 0 To NPER - 1 Do AddRow(1, S, P_STEPS, K, PerShort[K]);
        P_FP : For K := 0 To NFPK - 1 Do AddRow(1, S, P_FP, K, FpKName[K]);
        P_MEAL :
          Begin
            AddRow(1, S, P_MEAL, 0, 'Salle et menu');
            AddRow(1, S, P_MEAL, 1, 'Plan de tables');
          End;
      End;
  End;
  TreeTop := MaxI(0, MinI(TreeTop, NR - TreeVis));
End;

Function RowSelected(R : LongInt) : Boolean;
Begin
  RowSelected := False;
  If RPage[R] <> Page Then Exit;
  If RKind[R] = 1 Then
  Begin
    If Page = P_FP Then RowSelected := RArg[R] = FpKind Else RowSelected := RArg[R] = PArg;
  End
  Else If Page = P_STEPS Then RowSelected := (PArg < 0) Or (PArg >= NPER) Or (SecOpen[P_STEPS] = 0)
  Else If HasKids(Page) Then RowSelected := SecOpen[Page] = 0
  Else RowSelected := True;
End;

{ pastille d'une periode dans l'arbre }
Function PerPast(P : LongInt) : LongInt;
Var T, D, G, O, NA, L : LongInt;
Begin
  StCount(P, T, D, G, O, NA, L);
  If L > 0 Then PerPast := PS_LATE
  Else If (T > 0) And (D = T) Then PerPast := PS_DONE
  Else If D + G > 0 Then PerPast := PS_DOING
  Else If T = 0 Then PerPast := PS_NA
  Else PerPast := PS_TODO;
End;

{ fleche de barre de defilement (Dir -1 haut, 1 bas) }
Procedure Arrow(X1, Yt1, Dir : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  Fill(X1, Yt1, X1 + SBW, Yt1 + SBW, CLR_PALEGRAY);
  Bevel(X1, Yt1, X1 + SBW - 1, Yt1 + SBW - 1, True);
  Cx := X1 + SBW Div 2 - 1; Cy := Yt1 + SBW Div 2;
  For K := 0 To 3 Do
    If Dir < 0 Then GLn(Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK)
    Else GLn(Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
End;

{ barre de defilement verticale entre T1 et T2 }
Procedure PaintSB(X1, T1, T2, Tot, Vis, Tp : LongInt);
Var TH, ThH, ThY : LongInt;
Begin
  Fill(X1, T1, X1 + SBW, T2, CLR_PALEGRAY);
  If Tot <= Vis Then
  Begin
    GLn(X1, T1, X1, T2 - 1, CLR_DARKGRAY);
    Exit;
  End;
  Arrow(X1, T1, -1);
  Arrow(X1, T2 - SBW, 1);
  TH := (T2 - SBW) - (T1 + SBW);
  Fill(X1, T1 + SBW, X1 + SBW, T2 - SBW, CLR_WHITE);
  GLn(X1, T1 + SBW, X1, T2 - SBW - 1, CLR_DARKGRAY);
  ThH := MaxI(10, TH * Vis Div MaxI(1, Tot));
  ThY := T1 + SBW + (TH - ThH) * Tp Div MaxI(1, Tot - Vis);
  Fill(X1, ThY, X1 + SBW, ThY + ThH, CLR_PALEGRAY);
  Box(X1, ThY, X1 + SBW - 1, ThY + ThH - 1, CLR_BLACK);
  Bevel(X1 + 1, ThY + 1, X1 + SBW - 2, ThY + ThH - 2, True);
End;

{ clic dans une barre de defilement : deplacement (0 : rien) }
Function ClickSB(Yt, T1, T2, Tot, Vis, Tp : LongInt) : LongInt;
Var TH, ThH, ThY : LongInt;
Begin
  ClickSB := 0;
  If Tot <= Vis Then Exit;
  If (Yt >= T1) And (Yt < T1 + SBW) Then ClickSB := -1
  Else If (Yt >= T2 - SBW) And (Yt < T2) Then ClickSB := 1
  Else If (Yt >= T1 + SBW) And (Yt < T2 - SBW) Then
  Begin
    TH := (T2 - SBW) - (T1 + SBW);
    ThH := MaxI(10, TH * Vis Div MaxI(1, Tot));
    ThY := T1 + SBW + (TH - ThH) * Tp Div MaxI(1, Tot - Vis);
    If Yt < ThY Then ClickSB := -(Vis - 1) Else If Yt >= ThY + ThH Then ClickSB := Vis - 1;
  End;
End;

Procedure PaintTree;
Var R, Yt, Fg, Bg, X, Xr, Vis, T, D, G, O, NA, L, Xe : LongInt; Sel : Boolean; S, C : String;
Begin
  Bevel(6, 6, ListX2, CYt2, False);
  Fill(8, 8, ListX2, CYt2, CLR_WHITE);
  Vis := TreeVis;
  If NR > Vis Then Xr := ListX2 - 2 - SBW Else Xr := ListX2 - 1;
  For R := TreeTop To MinI(NR - 1, TreeTop + Vis - 1) Do
  Begin
    Yt := 10 + (R - TreeTop) * ROWH;
    Sel := RowSelected(R);
    C := '';
    If RKind[R] = 0 Then
    Begin
      If HasKids(RSec[R]) Then
      Begin
        Fill(10, Yt + 4, 19, Yt + 13, CLR_WHITE);
        Box(10, Yt + 4, 18, Yt + 12, CLR_DARKGRAY);
        GLn(12, Yt + 8, 16, Yt + 8, CLR_BLACK);
        If SecOpen[RSec[R]] = 0 Then GLn(14, Yt + 6, 14, Yt + 10, CLR_BLACK);
      End;
      DrawIcon(RSec[R], 22, Yt);
      X := 41;
      If RSec[R] = P_STEPS Then C := IStr(Progress) + '%';
    End
    Else
    Begin
      GLn(14, Yt, 14, Yt + 8, CLR_DARKGRAY);
      If (R + 1 < NR) And (RKind[R + 1] = 1) Then GLn(14, Yt + 8, 14, Yt + ROWH, CLR_DARKGRAY);
      GLn(14, Yt + 8, 22, Yt + 8, CLR_DARKGRAY);
      X := 25;
      If RPage[R] = P_STEPS Then
      Begin
        Pastille(PerPast(RArg[R]), 24, Yt);
        X := 39;
        StCount(RArg[R], T, D, G, O, NA, L);
        C := IStr(D) + '/' + IStr(T);
      End;
    End;
    Xe := Xr - 2;
    If C <> '' Then Xe := Xr - 4 - Length(C) * 8;
    S := Cut(RTxt[R], (Xe - X) Div 8);
    If Sel Then
    Begin
      Fill(X - 2, Yt, MinI(Xr, X + Length(S) * 8 + 2), Yt + ROWH, CLR_DARKBLUE);
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := CLR_BLACK; Bg := CLR_WHITE;
      If RKind[R] = 0 Then Fg := CLR_DARKBLUE;
    End;
    TextT(X, Yt, S, Fg, Bg);
    If C <> '' Then TextT(Xr - 2 - Length(C) * 8, Yt, C, CLR_DARKGRAY, CLR_WHITE);
  End;
  If NR > Vis Then PaintSB(ListX2 - 1 - SBW, 8, CYt2 - 1, NR, Vis, TreeTop);
End;

Procedure PaintHeader;
Var X1, X2, Room, Yt : LongInt; S : String;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Fill(X1, 6, X2, 6 + HDRH, CLR_PALEGRAY);
  Bevel(X1, 6, X2, 6 + HDRH, True);
  Yt := 6 + (HDRH - 16) Div 2;
  DrawIcon(Page, X1 + 6, Yt);
  Room := (X2 - 8 - (X1 + 28)) Div 8;
  S := Cut(PTitle, Room);
  TextT(X1 + 28, Yt, S, CLR_DARKBLUE, CLR_PALEGRAY);
  Room := (X2 - 8 - (X1 + 28 + Length(S) * 8 + 16)) Div 8;
  If (PSub <> '') And (Room > 4) Then
    TextT(X1 + 28 + Length(S) * 8 + 16, Yt, Cut(PSub, Room), CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ --- bande d'outils : etiquettes (les controles sont des fenetres de PM) --- }

Var
  StripLabX : LongInt;     { position de l'etiquette "Texte :" (0 : aucune) }
  StripInfo : String;      { texte a droite de la premiere rangee }
  StripInfoX : LongInt;

Procedure PaintStrip;
Var X1, X2, Yt, R : LongInt;
Begin
  R := StripRows;
  If R = 0 Then Exit;
  X1 := BoxX1; X2 := CW - 6;
  Yt := StripYt;
  Fill(X1, Yt, X2, Yt + R * STRIPH, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, Yt + R * STRIPH, True);
  If R = 2 Then GLn(X1 + 2, Yt + STRIPH, X2 - 2, Yt + STRIPH, CLR_DARKGRAY);
  If StripLabX > 0 Then TextT(StripLabX, Yt + (R - 1) * STRIPH + 7, 'Texte :', CLR_BLACK, CLR_PALEGRAY);
  If (StripInfo <> '') And (StripInfoX > 0) And (StripInfoX + Length(StripInfo) * 8 < X2 - 4) Then
    TextT(StripInfoX, Yt + 7, StripInfo, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ --- grands chiffres (compte a rebours) --- }

Procedure Seg7(X, Y, D, C, Off : LongInt);
Const DW = 22; DH = 42; T = 4;
Var M, Cl : LongInt;
Begin
  Case D Of
    0 : M := $3F; 1 : M := $06; 2 : M := $5B; 3 : M := $4F; 4 : M := $66;
    5 : M := $6D; 6 : M := $7D; 7 : M := $07; 8 : M := $7F; 9 : M := $6F;
  Else M := 0;
  End;
  If Bit(M, 0) Then Cl := C Else Cl := Off;
  Fill(X + T, Y, X + DW - T, Y + T, Cl);
  If Bit(M, 1) Then Cl := C Else Cl := Off;
  Fill(X + DW - T, Y + T, X + DW, Y + DH Div 2, Cl);
  If Bit(M, 2) Then Cl := C Else Cl := Off;
  Fill(X + DW - T, Y + DH Div 2, X + DW, Y + DH - T, Cl);
  If Bit(M, 3) Then Cl := C Else Cl := Off;
  Fill(X + T, Y + DH - T, X + DW - T, Y + DH, Cl);
  If Bit(M, 4) Then Cl := C Else Cl := Off;
  Fill(X, Y + DH Div 2, X + T, Y + DH - T, Cl);
  If Bit(M, 5) Then Cl := C Else Cl := Off;
  Fill(X, Y + T, X + T, Y + DH Div 2, Cl);
  If Bit(M, 6) Then Cl := C Else Cl := Off;
  Fill(X + T, Y + DH Div 2 - 2, X + DW - T, Y + DH Div 2 + 2, Cl);
End;

Procedure PaintCount(Yt : LongInt);
Var N, K, X, Nd : LongInt; S : String;
Begin
  N := DaysLeft;
  X := X0 + 4;
  Fill(X0, Yt, X0 + 10 + 4 * 28, Yt + 54, CLR_WHITE);
  Box(X0, Yt + 1, X0 + 10 + 4 * 28 - 1, Yt + 53, CLR_PALEGRAY);
  If (WDate = 0) Or (N < 0) Then S := '----' Else S := IStr(N);
  While Length(S) < 4 Do S := ' ' + S;
  Nd := Length(S);
  For K := 1 To Nd Do
  Begin
    If S[K] = '-' Then Seg7(X + 4 + (K - 1) * 28, Yt + 6, 10, CLR_DARKPINK, CLR_PALEGRAY)
    Else If S[K] = ' ' Then Seg7(X + 4 + (K - 1) * 28, Yt + 6, 10, CLR_DARKPINK, CLR_WHITE)
    Else Seg7(X + 4 + (K - 1) * 28, Yt + 6, Ord(S[K]) - 48, CLR_DARKPINK, CLR_PALEGRAY);
  End;
  X := X0 + 10 + 4 * 28 + 10;
  If WDate = 0 Then
  Begin
    TextT(X, Yt + 4, 'Date du mariage', CLR_DARKBLUE, CLR_WHITE);
    TextT(X, Yt + 20, #133' fixer (Les mari'#130's)', CLR_DARKGRAY, CLR_WHITE);
  End
  Else
  Begin
    If N >= 0 Then TextT(X, Yt + 4, 'jour(s) avant le mariage', CLR_DARKBLUE, CLR_WHITE)
    Else TextT(X, Yt + 4, 'Mari'#130's depuis ' + IStr(-N) + ' jour(s)', CLR_DARKBLUE, CLR_WHITE);
    TextT(X, Yt + 20, Cut(CapFirst(DLong(WDate)), (SbX1 - 8 - X) Div 8), CLR_BLACK, CLR_WHITE);
    If WTime >= 0 Then TextT(X, Yt + 36, #133' ' + TLong(WTime), CLR_DARKGRAY, CLR_WHITE);
  End;
End;

{ --- carte (faire-part) --- }

{ lignes de la carte coupees a Wc caracteres (dans FL ; FLLab = mise en
  valeur) }
Procedure CardLines(K, Wc : LongInt);
Var I, J : LongInt; S : String; Acc : Boolean;
Begin
  NFL := 0;
  For I := 0 To FpN[K] - 1 Do
  Begin
    S := FpLn[K * MAXFPL + I];
    Acc := (S <> '') And (S[1] = '*');
    If Acc Then Delete(S, 1, 1);
    If Trim(S) = '' Then
    Begin
      If NFL < 16 Then
      Begin
        FL[NFL] := ''; FLLab[NFL] := 0;
        Inc(NFL);
      End;
      Continue;
    End;
    J := NFL;
    WBClear;
    WBAdd(S);
    WrapWB(0, 0, Wc, 0, 0, 0, 0, True);
    While J < NFL Do
    Begin
      FLLab[J] := Ord(Acc);
      Inc(J);
    End;
  End;
End;

Procedure Leaf(Cx, Cy, C : LongInt);
Begin
  Ellipse(Cx, Cy, 4, 2, C);
End;

Procedure Flower(Cx, Cy, C : LongInt);
Begin
  Disc(Cx - 3, Cy, 2, C);
  Disc(Cx + 3, Cy, 2, C);
  Disc(Cx, Cy - 3, 2, C);
  Disc(Cx, Cy + 3, 2, C);
  Disc(Cx, Cy, 1, CLR_YELLOW);
End;

Procedure PaintCard(Yt, H : LongInt);
Var Avail, Wc, X1, X2, Y2, Cx, I, Nl_, Ty, Acc, Txt, Top_, Bot, K, Ch_ : LongInt; S, A : String;
Begin
  Avail := SbX1 - 6 - X0;
  Wc := MinI(Avail - 10, 400);
  X1 := X0 + (Avail - Wc) Div 2; X2 := X1 + Wc;
  Y2 := Yt + H;
  Cx := (X1 + X2) Div 2;
  { ombre et fond }
  Fill(X1 + 5, Yt + 5, X2 + 5, Y2 + 5, CLR_DARKGRAY);
  Fill(X1, Yt, X2, Y2, CLR_WHITE);
  Top_ := Yt + 26; Bot := Y2 - 14;
  Txt := CLR_BLACK; Acc := CLR_DARKBLUE;
  Case FpModel Of
    0 :
      Begin
        Box(X1, Yt, X2 - 1, Y2 - 1, CLR_BLACK);
        Box(X1 + 6, Yt + 6, X2 - 7, Y2 - 7, CLR_BLACK);
        Box(X1 + 8, Yt + 8, X2 - 9, Y2 - 9, CLR_DARKGRAY);
        For K := 0 To 3 Do
        Begin
          If K Mod 2 = 0 Then I := X1 + 8 Else I := X2 - 9;
          If K < 2 Then Ch_ := Yt + 8 Else Ch_ := Y2 - 9;
          Fill(I - 3, Ch_ - 3, I + 4, Ch_ + 4, CLR_DARKBLUE);
        End;
        Ring(Cx - 5, Yt + 22, 7, CLR_BROWN);
        Ring(Cx + 5, Yt + 22, 7, CLR_BROWN);
        Top_ := Yt + 36;
      End;
    1 :
      Begin
        For K := 0 To 3 Do Box(X1 + K, Yt + K, X2 - 1 - K, Y2 - 1 - K, CLR_DARKBLUE);
        Box(X1 + 9, Yt + 9, X2 - 10, Y2 - 10, CLR_BROWN);
        Box(X1 + 11, Yt + 11, X2 - 12, Y2 - 12, CLR_BROWN);
        For K := 0 To 7 Do
        Begin
          GLn(X1 + 9 + K, Yt + 18 + K, X1 + 18 + K, Yt + 9 + K, CLR_BROWN);
          GLn(X2 - 10 - K, Yt + 18 + K, X2 - 19 - K, Yt + 9 + K, CLR_BROWN);
          GLn(X1 + 9 + K, Y2 - 19 - K, X1 + 18 + K, Y2 - 10 - K, CLR_BROWN);
          GLn(X2 - 10 - K, Y2 - 19 - K, X2 - 19 - K, Y2 - 10 - K, CLR_BROWN);
        End;
        For K := 0 To 4 Do Fill(Cx - 40 + K * 20, Yt + 20, Cx - 36 + K * 20, Yt + 24, CLR_BROWN);
        Txt := CLR_DARKBLUE; Acc := CLR_BROWN;
        Top_ := Yt + 34;
      End;
    2 :
      Begin
        Box(X1, Yt, X2 - 1, Y2 - 1, CLR_DARKGREEN);
        GLn(X1 + 14, Yt + 12, X2 - 15, Yt + 12, CLR_DARKGREEN);
        GLn(X1 + 14, Y2 - 13, X2 - 15, Y2 - 13, CLR_DARKGREEN);
        K := X1 + 24;
        While K < X2 - 24 Do
        Begin
          If (K Div 16) Mod 2 = 0 Then
          Begin
            Leaf(K, Yt + 9, CLR_GREEN);
            Leaf(K + 8, Y2 - 10, CLR_DARKGREEN);
          End
          Else
          Begin
            Leaf(K, Yt + 15, CLR_DARKGREEN);
            Leaf(K + 8, Y2 - 16, CLR_GREEN);
          End;
          K := K + 16;
        End;
        Flower(X1 + 10, Yt + 10, CLR_PINK);
        Flower(X2 - 11, Yt + 10, CLR_PINK);
        Flower(X1 + 10, Y2 - 11, CLR_PINK);
        Flower(X2 - 11, Y2 - 11, CLR_PINK);
        Txt := CLR_BLACK; Acc := CLR_DARKGREEN;
        Top_ := Yt + 28; Bot := Y2 - 22;
      End;
    3 :
      Begin
        Box(X1, Yt, X2 - 1, Y2 - 1, CLR_DARKGRAY);
        Fill(X1, Yt, X2, Yt + 40, CLR_DARKCYAN);
        S := PName(0);
        A := PName(1);
        S := Copy(S, 1, 1) + ' & ' + Copy(A, 1, 1);
        TextC(Cx, Yt + 12, S, CLR_WHITE, CLR_DARKCYAN);
        Fill(X1 + 20, Y2 - 10, X2 - 20, Y2 - 7, CLR_DARKCYAN);
        Txt := CLR_BLACK; Acc := CLR_DARKCYAN;
        Top_ := Yt + 48;
      End;
  Else
    Begin
      Box(X1, Yt, X2 - 1, Y2 - 1, CLR_DARKPINK);
      Box(X1 + 4, Yt + 4, X2 - 5, Y2 - 5, CLR_PINK);
      Heart(X1 + 8, Yt + 8, 6, CLR_RED);
      Heart(X2 - 20, Yt + 8, 6, CLR_RED);
      Heart(X1 + 8, Y2 - 22, 6, CLR_PINK);
      Heart(X2 - 20, Y2 - 22, 6, CLR_PINK);
      Heart(Cx - 12, Yt + 10, 5, CLR_DARKPINK);
      Heart(Cx + 2, Yt + 12, 5, CLR_PINK);
      Txt := CLR_BLACK; Acc := CLR_DARKPINK;
      Top_ := Yt + 30;
    End;
  End;
  { texte centre }
  CardLines(FpKind, MinI(60, (Wc - 40) Div 8));
  Nl_ := NFL;
  I := 18;
  While (Nl_ * I > Bot - Top_) And (I > 16) Do Dec(I);
  Ty := Top_ + MaxI(0, (Bot - Top_ - Nl_ * I) Div 2);
  For K := 0 To Nl_ - 1 Do
  Begin
    If Ty + 16 > Bot + 4 Then Break;
    If FLLab[K] <> 0 Then TextC(Cx, Ty, FL[K], Acc, CLR_WHITE)
    Else TextC(Cx, Ty, FL[K], Txt, CLR_WHITE);
    Ty := Ty + I;
  End;
End;

{ --- lignes de la page --- }

Procedure PaintLine(I, Yt : LongInt);
Var X, N, Wc, Bw, Fg, Bg : LongInt; S, A : String;
Begin
  X := LX[I];
  S := LTxt[I];
  Wc := MaxI(1, (SbX1 - 4 - X) Div 8);
  Case LKind[I] Of
    K_HEAD :
      Begin
        TextT(X, Yt, Cut(S, Wc), CLR_DARKBLUE, CLR_WHITE);
        If (I + 1 >= NL) Or (LKind[I + 1] <> K_HEAD) Then GLn(X0 - 2, Yt + 15, SbX1 - 6, Yt + 15, CLR_DARKGRAY);
      End;
    K_SUB : TextT(X, Yt, Cut(S, Wc), CLR_DARKBLUE, CLR_WHITE);
    K_LINK :
      Begin
        If LBul[I] <> 0 Then Fill(X - 10, Yt + 6, X - 5, Yt + 11, CLR_BLUE);
        S := Cut(S, Wc);
        TextT(X, Yt, S, CLR_BLUE, CLR_WHITE);
        GLn(X, Yt + 14, X + Length(S) * 8 - 1, Yt + 14, CLR_BLUE);
      End;
    K_NOTE : TextT(X, Yt, Cut(S, Wc), CLR_DARKGRAY, CLR_WHITE);
    K_RULE : GLn(X0, Yt + 8, SbX1 - 8, Yt + 8, CLR_PALEGRAY);
    K_CHECK :
      Begin
        Fill(X - 15, Yt + 3, X - 4, Yt + 14, CLR_WHITE);
        Box(X - 15, Yt + 3, X - 5, Yt + 13, CLR_BLACK);
        If LBul[I] <> 0 Then Check(X - 13, Yt + 5, CLR_DARKGREEN);
        TextT(X, Yt, Cut(S, Wc), CLR_BLACK, CLR_WHITE);
      End;
    K_ITEM, K_STAT :
      Begin
        Fg := LClr[I]; Bg := CLR_WHITE;
        If (LKind[I] = K_ITEM) And (LArg[I] = SelArg) Then
        Begin
          Fill(X0 - 2, Yt, SbX1 - 3, Yt + ROWH, CLR_DARKBLUE);
          Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
          If LClr[I] = CLR_RED Then Fg := CLR_YELLOW;
        End;
        If LBul[I] <> 0 Then Pastille(LBul[I], X0, Yt);
        TextT(X, Yt, Cut(S, Wc), Fg, Bg);
      End;
    K_COLS :
      Begin
        Fill(X0 - 2, Yt + 1, SbX1 - 3, Yt + ROWH, CLR_PALEGRAY);
        TextT(X, Yt, Cut(S, Wc), CLR_BLACK, CLR_PALEGRAY);
      End;
    K_TOTAL :
      Begin
        GLn(X0, Yt, SbX1 - 6, Yt, CLR_DARKBLUE);
        TextT(X, Yt + 1, Cut(S, Wc), CLR_DARKBLUE, CLR_WHITE);
      End;
    K_BAR :
      Begin
        Bw := MinI(150, (SbX1 - 8 - X) Div 3);
        Fill(X, Yt + 3, X + Bw, Yt + 13, CLR_WHITE);
        Box(X, Yt + 2, X + Bw, Yt + 13, CLR_DARKGRAY);
        N := (Bw - 2) * LArg[I] Div 100;
        If N > 0 Then Fill(X + 1, Yt + 3, X + 1 + N, Yt + 13, LClr[I]);
        TextT(X + Bw + 8, Yt, Cut(S, (SbX1 - 4 - (X + Bw + 8)) Div 8), CLR_BLACK, CLR_WHITE);
      End;
    K_COUNT : PaintCount(Yt);
    K_CARD : PaintCard(Yt + 2, LArg[I]);
    K_TEXT :
      Begin
        If LBul[I] = 1 Then Fill(X - 10, Yt + 6, X - 5, Yt + 11, CLR_BLACK);
        S := Cut(S, Wc);
        N := MinI(LLab[I], Length(S));
        If N > 0 Then
        Begin
          A := Copy(S, 1, N);
          TextT(X, Yt, A, CLR_DARKGRAY, CLR_WHITE);
          TextT(X + N * 8, Yt, Copy(S, N + 1, 255), LClr[I], CLR_WHITE);
        End
        Else TextT(X, Yt, S, LClr[I], CLR_WHITE);
      End;
  End;
End;

{ debut de la fiche (Yt) }
Function DetYt : LongInt;
Begin
  DetYt := CYt1 + 4 + ListRows * ROWH;
End;

Procedure PaintDetail;
Var Yd, K, Yt, N : LongInt; S : String;
Begin
  Yd := DetYt;
  Fill(X0 - 8, Yd, SbX1 + SBW, Yd + 4, CLR_PALEGRAY);
  GLn(X0 - 8, Yd, SbX1 + SBW - 1, Yd, CLR_WHITE);
  GLn(X0 - 8, Yd + 3, SbX1 + SBW - 1, Yd + 3, CLR_DARKGRAY);
  BuildDetail;
  If NFL = 0 Then
  Begin
    TextT(X0, Yd + 8, Cut('Choisissez un '#130'l'#130'ment de la liste (Entr'#130'e : modifier).', TW), CLR_DARKGRAY, CLR_WHITE);
    Exit;
  End;
  For K := 0 To MinI(NFL, FICHEL) - 1 Do
  Begin
    Yt := Yd + 6 + K * ROWH;
    If Yt + 16 > CYt2 Then Break;
    S := Cut(FL[K], TW);
    If K = 0 Then TextT(X0, Yt, S, CLR_DARKBLUE, CLR_WHITE)
    Else
    Begin
      N := MinI(FLLab[K], Length(S));
      If N > 0 Then
      Begin
        TextT(X0, Yt, Copy(S, 1, N), CLR_DARKGRAY, CLR_WHITE);
        TextT(X0 + N * 8, Yt, Copy(S, N + 1, 255), CLR_BLACK, CLR_WHITE);
      End
      Else TextT(X0, Yt, S, CLR_BLACK, CLR_WHITE);
    End;
  End;
End;

Procedure PaintContent;
Var X1, X2, R, I, Yt, LR, K : LongInt;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Bevel(X1, CYt1, X2, CYt2, False);
  Fill(X1 + 2, CYt1 + 2, X2, CYt2, CLR_WHITE);
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
  LR := ListRows;
  ClipOn := 1; ClipL := X1 + 2; ClipR := SbX1 - 1; ClipT := CYt1 + 2;
  If DetRows > 0 Then ClipB := DetYt Else ClipB := CYt2 - 1;
  { une carte ou un compte a rebours commence peut-etre au-dessus }
  For K := MaxI(0, Top - 20) To Top - 1 Do
    If (LKind[K] = K_CARD) Or (LKind[K] = K_COUNT) Then
    Begin
      Yt := CYt1 + 4 + (K - Top) * ROWH;
      PaintLine(K, Yt);
    End;
  For R := 0 To LR - 1 Do
  Begin
    I := Top + R;
    If I >= NL Then Break;
    Yt := CYt1 + 4 + R * ROWH;
    If NeedY(Yt, Yt + ROWH) Or (LKind[I] = K_CARD) Or (LKind[I] = K_COUNT) Then PaintLine(I, Yt);
  End;
  ClipOn := 0;
  If DetRows > 0 Then
  Begin
    PaintSB(SbX1, CYt1 + 2, DetYt, NL, LR, Top);
    PaintDetail;
  End
  Else PaintSB(SbX1, CYt1 + 2, CYt2 - 1, NL, LR, Top);
End;

Procedure Panel(X1, X2 : LongInt; S : String);
Var Yt : LongInt;
Begin
  Yt := CH - STATH;
  Fill(X1 + 2, Yt + 2, X2, CH - 3, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, CH - 3, False);
  TextT(X1 + 5, Yt + 2, Cut(S, (X2 - X1 - 8) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Function StatusLeft : String;
Var S : String; K, I : LongInt;
Begin
  S := PageName[Page];
  If SelValid Then
  Begin
    K := SelArg Div 10000; I := SelArg Mod 10000;
    Case K Of
      1 : S := #144'tape : ' + StName[StStat[I]];
      2 : S := 'Invit'#130' : ' + RepName[GRep[I]];
      3 : S := 'Poste : ' + BCatName[ECat[I]];
      4 : S := VTName[VType[I]];
      5 : S := 'Tenue : ' + DStName[DStat[I]];
    End;
  End;
  StatusLeft := S;
End;

Procedure PaintStatus;
Var A, B, C : LongInt; S : String;
Begin
  A := 6 + (CW - 12) * 28 Div 100;
  B := 6 + (CW - 12) * 52 Div 100;
  C := 6 + (CW - 12) * 80 Div 100;
  Panel(6, A - 2, StatusLeft);
  Panel(A + 2, B - 2, 'Progression ' + IStr(Progress) + ' %');
  If WDate = 0 Then S := 'Date '#133' fixer'
  Else If DaysLeft >= 0 Then S := 'J-' + IStr(DaysLeft) + ' ' + DShort(WDate)
  Else S := 'Mari'#130'(e)s ' + DShort(WDate);
  Panel(B + 2, C - 2, S);
  If Dirty <> 0 Then S := 'Modifi'#130 Else S := 'Enregistr'#130;
  Panel(C + 2, CW - 7, S);
End;

Procedure PaintAll(H : LongInt);
Var Rc, Up : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Up));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  UpdL := Up[0]; UpdR := Up[2]; UpdT := CH - Up[3]; UpdB := CH - Up[1];
  If (UpdR <= UpdL) Or (UpdB <= UpdT) Then
  Begin
    UpdL := 0; UpdR := CW; UpdT := 0; UpdB := CH;
  End;
  ClipOn := 0;
  If NeedXY(0, 0, CW, 6) Then Fill(0, 0, CW, 6, CLR_PALEGRAY);
  If NeedXY(0, 0, 6, CH) Then Fill(0, 0, 6, CH, CLR_PALEGRAY);
  If (ShowTree <> 0) And NeedXY(ListX2, 0, BoxX1, CH) Then Fill(ListX2 + 1, 0, BoxX1, CH, CLR_PALEGRAY);
  If NeedXY(CW - 6, 0, CW, CH) Then Fill(CW - 5, 0, CW, CH, CLR_PALEGRAY);
  If NeedXY(BoxX1, 6 + HDRH, CW, CYt1) Then Fill(BoxX1, 6 + HDRH + 1, CW, CYt1, CLR_PALEGRAY);
  If NeedXY(0, CYt2, CW, CH) Then Fill(0, CYt2 + 1, CW, CH - STATH, CLR_PALEGRAY);
  If (ShowTree <> 0) And NeedXY(0, 0, ListX2 + 1, CYt2 + 1) Then PaintTree;
  If NeedXY(BoxX1, 0, CW, 6 + HDRH + 1) Then PaintHeader;
  If (StripRows > 0) And NeedXY(BoxX1, StripYt, CW, StripYt + StripRows * STRIPH + 1) Then PaintStrip;
  If NeedXY(BoxX1, CYt1, CW, CYt2 + 1) Then PaintContent;
  If NeedY(CH - STATH, CH) Then PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

{ invalider une zone (coordonnees depuis le haut) }
Procedure InvalT(X1, Yt1, X2, Yt2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

Procedure RedrawContent;
Begin
  InvalT(BoxX1, CYt1, CW, CYt2 + 1);
  InvalT(0, CH - STATH, CW, CH);
End;

Procedure RedrawStatus;
Begin
  InvalT(0, CH - STATH, CW, CH);
End;

{ ==================================================================== }
{ Listes de choix des boites de dialogue                                }
{ ==================================================================== }

Const
  L_PER = 1; L_CAT = 2; L_ST = 3; L_CER = 4; L_ROLE = 5; L_COTE = 6; L_GRP = 7; L_REP = 8; L_REPAS = 9;
  L_BCAT = 10; L_VT = 11; L_VST = 12; L_DST = 13; L_SERV = 14; L_POUR = 15; L_TAB = 16; L_MOD = 17;
  L_FPK = 18; L_FILT = 19; L_CATF = 20; L_GFILT = 21; L_GSORT = 22;

Function ListCount(L : LongInt) : LongInt;
Begin
  Case L Of
    L_PER : ListCount := NPER;
    L_CAT : ListCount := NCAT;
    L_ST : ListCount := 4;
    L_CER : ListCount := NCER + 1;
    L_ROLE, L_COTE, L_REP, L_VST, L_DST, L_POUR, L_FPK : ListCount := 3;
    L_GRP : ListCount := 5;
    L_REPAS : ListCount := 5;
    L_BCAT : ListCount := NBCAT;
    L_VT : ListCount := NVT;
    L_SERV : ListCount := 4;
    L_TAB : ListCount := NTab + 1;
    L_MOD : ListCount := NMOD;
    L_FILT : ListCount := 6;
    L_CATF : ListCount := NCAT + 1;
    L_GFILT : ListCount := 7;
    L_GSORT : ListCount := 5;
  Else ListCount := 0;
  End;
End;

Function ListItem(L, K : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case L Of
    L_PER : S := PerName[K];
    L_CAT : S := CatName[K];
    L_ST : S := StName[K];
    L_CER : If K = 0 Then S := '('#133' choisir)' Else S := CerName[K - 1];
    L_ROLE : S := RoleName[K];
    L_COTE : If K = 2 Then S := 'Commun' Else S := 'C'#147't'#130' ' + DeNom(PName(K));
    L_GRP : S := GrpName[K];
    L_REP : S := RepName[K];
    L_REPAS :
      Case K Of
        0 : S := '('#133' choisir)';
        4 : S := 'Repas des enfants';
      Else
        Begin
          S := MenuTx[K + 2];
          If S = '' Then S := MenuName[K + 2];
        End;
      End;
    L_BCAT : S := BCatName[K];
    L_VT : S := VTName[K];
    L_VST : S := VStName[K];
    L_DST : S := DStName[K];
    L_SERV : S := ServName[K];
    L_POUR : If K = 2 Then S := 'Cort'#138'ge' Else S := PName(K) + ' (' + RoleName[PRole[K]] + ')';
    L_TAB : If K = 0 Then S := '(aucune)' Else S := TabName(K);
    L_MOD : S := ModName[K];
    L_FPK : S := FpKName[K];
    L_FILT : S := FiltName[K];
    L_CATF : If K = 0 Then S := 'Toutes cat'#130'g.' Else S := CatName[K - 1];
    L_GFILT : S := GFiltName[K];
    L_GSORT : S := GSortName[K];
  End;
  ListItem := S;
End;

{ ==================================================================== }
{ Boites de message                                                     }
{ ==================================================================== }

Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';

Procedure ShowMsg(T, C : String; Fl : LongInt);
Begin
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskYes(T, C : String) : Boolean;
Begin
  Inc(InModal);
  AskYes := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES;
  Dec(InModal);
End;

Function CtlText(H : LongInt) : String;
Var K : LongInt;
Begin
  For K := 0 To 259 Do TxtBuf[K] := 0;
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function LbText(H, I : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinSendMsg(H, LM_QUERYITEMTEXT, (I And $FFFF) Or (255 Shl 16), LongInt(@TxtBuf));
  LbText := GetZ(LongInt(@TxtBuf));
End;

Function LbSel(H : LongInt) : LongInt;
Begin
  LbSel := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

{ texte dans une fenetre de dialogue (PS et hauteur donnees) }
Var
  SvHps, SvCH : LongInt;

Procedure DlgPaintBegin(Ps, H : LongInt);
Begin
  SvHps := Hps; SvCH := CH;
  Hps := Ps; CH := H;
  ClipOn := 0;
End;

Procedure DlgPaintEnd;
Begin
  Hps := SvHps; CH := SvCH;
End;

{ boucle modale : la fenetre principale est desactivee tant que Done = 0 }
Var
  ModalDone : LongInt;

Procedure ModalLoop(Fr, Focus : LongInt);
Var Q : Array[0..7] Of LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Inc(InModal);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  While ModalDone = 0 Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      ModalDone := 1;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(InModal);
  Dummy := WinEnableWindow(Frame, 1);
End;

Procedure ModalEnd(Fr : LongInt);
Begin
  Dummy := WinDestroyWindow(Fr);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ cadre de dialogue centre, zone client de W x H }
Function DlgFrame(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, Fw, Fh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
    Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
    Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
    If (Fw < W) Or (Fw > W + 40) Then Fw := W + 8;
    If (Fh < H) Or (Fh > H + 60) Then Fh := H + 30;
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  End;
  DlgFrame := Fr;
End;

Function MkCtl(Par : LongInt; Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  If T = '' Then MkCtl := WinCreateWindow(Par, Cls, 0, WS_VISIBLE Or St, X, Y, W, H, Par, HWND_TOP, Id, 0, 0)
  Else MkCtl := WinCreateWindow(Par, Cls, Z(T), WS_VISIBLE Or St, X, Y, W, H, Par, HWND_TOP, Id, 0, 0);
End;

Function MkEf(Par, X, Y, W, Id, Lim : LongInt; V : String) : LongInt;
Var E : LongInt;
Begin
  E := MkCtl(Par, WC_ENTRYFIELD, '', WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, Lim, 0);
  Dummy := WinSetWindowText(E, Z(V));
  MkEf := E;
End;

Function MkBtn(Par : LongInt; T : String; X, Y, W, Id : LongInt; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkBtn := MkCtl(Par, WC_BUTTON, T, St, X, Y, W, 26, Id);
End;

{ ==================================================================== }
{ Formulaire generique (boite de saisie modale)                         }
{ ==================================================================== }

Const
  FMAX = 16; FRMAX = 6;
  FK_TEXT = 0; FK_COMBO = 1; FK_CHECK = 2; FK_RADIO = 3;
  FLW = 148;                   { colonne des etiquettes }

Var
  FN, FFr, FCl, FOk, FW, FH, FRadF, FAbout, FIntroN, FFirst : LongInt;
  FKind, FSel, FWid, FLim, FCtl, FRow, FRowH : Array[0..FMAX - 1] Of LongInt;
  FLab : Array[0..FMAX - 1] Of String[34];
  FVal : Array[0..FMAX - 1] Of String[160];
  FList : Array[0..FMAX - 1] Of LongInt;
  FHint : Array[0..FMAX - 1] Of String[60];
  FRadH : Array[0..FRMAX - 1] Of LongInt;
  FIntro : Array[0..3] Of String[80];
  FTitle : String;

Procedure FormBegin(Title, Intro : String);
Var K : LongInt;
Begin
  FN := 0; FRadF := -1; FAbout := 0; FTitle := Title;
  NFL := 0;
  If Intro <> '' Then
  Begin
    WBClear;
    WBAdd(Intro);
    WrapWB(0, 0, 62, 0, 0, 0, 0, True);
  End;
  FIntroN := MinI(4, NFL);
  For K := 0 To FIntroN - 1 Do FIntro[K] := FL[K];
End;

Function FAddF(Kind : LongInt; Lab : String) : LongInt;
Begin
  FAddF := -1;
  If FN >= FMAX Then Exit;
  FKind[FN] := Kind; FLab[FN] := Lab; FVal[FN] := ''; FSel[FN] := 0; FWid[FN] := 0; FLim[FN] := 60;
  FList[FN] := 0; FHint[FN] := '';
  FAddF := FN;
  Inc(FN);
End;

Procedure FText(Lab, V : String; Lim, Wid : LongInt; Hint : String);
Var K : LongInt;
Begin
  K := FAddF(FK_TEXT, Lab);
  If K < 0 Then Exit;
  FVal[K] := V; FLim[K] := Lim; FWid[K] := Wid; FHint[K] := Hint;
End;

Procedure FCombo(Lab : String; L, Sel, Wid : LongInt);
Var K : LongInt;
Begin
  K := FAddF(FK_COMBO, Lab);
  If K < 0 Then Exit;
  FList[K] := L; FSel[K] := Sel; FWid[K] := Wid;
End;

Procedure FCheck(Lab : String; On : Boolean);
Var K : LongInt;
Begin
  K := FAddF(FK_CHECK, Lab);
  If K < 0 Then Exit;
  FSel[K] := Ord(On);
End;

Procedure FRadio(Lab : String; L, Sel : LongInt);
Var K : LongInt;
Begin
  K := FAddF(FK_RADIO, Lab);
  If K < 0 Then Exit;
  FList[K] := L; FSel[K] := Sel;
End;

Procedure FormRead;
Var K, J : LongInt;
Begin
  For K := 0 To FN - 1 Do
    Case FKind[K] Of
      FK_TEXT : FVal[K] := CtlText(FCtl[K]);
      FK_COMBO : FSel[K] := MaxI(0, WinSendMsg(FCtl[K], LM_QUERYSELECTION, -1, 0));
      FK_CHECK : FSel[K] := Ord(WinSendMsg(FCtl[K], BM_QUERYCHECK, 0, 0) <> 0);
      FK_RADIO :
        For J := 0 To MinI(FRMAX, ListCount(FList[K])) - 1 Do
          If WinSendMsg(FRadH[J], BM_QUERYCHECK, 0, 0) <> 0 Then FSel[K] := J;
    End;
End;

Procedure PaintAboutIcon(X, Yt : LongInt);
Begin
  Fill(X, Yt, X + 64, Yt + 64, CLR_WHITE);
  Box(X, Yt, X + 63, Yt + 63, CLR_DARKGRAY);
  Heart(X + 22, Yt + 6, 10, CLR_RED);
  Ring(X + 24, Yt + 42, 13, CLR_BROWN);
  Ring(X + 40, Yt + 42, 13, CLR_YELLOW);
  Circle(X + 40, Yt + 42, 13, CLR_BROWN);
End;

Function FormProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps, K, Yt, F : LongInt; Rc : Array[0..3] Of LongInt; IsCb : Boolean;
Begin
  FormProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaintBegin(Ps, Rc[3]);
        If FAbout <> 0 Then
        Begin
          PaintAboutIcon(16, 16);
          For K := 0 To FIntroN - 1 Do TextT(96, 14 + K * 18, FIntro[K], CLR_BLACK, CLR_PALEGRAY);
        End
        Else
          For K := 0 To FIntroN - 1 Do TextT(12, 10 + K * 16, FIntro[K], CLR_DARKBLUE, CLR_PALEGRAY);
        For K := 0 To FN - 1 Do
        Begin
          Yt := FRow[K];
          If FKind[K] <> FK_CHECK Then TextT(12, Yt + 3, Cut(FLab[K] + ' :', 18), CLR_BLACK, CLR_PALEGRAY);
          If (FHint[K] <> '') And (FKind[K] = FK_TEXT) And (FWid[K] > 0) Then
            TextT(FLW + 12 + FWid[K] + 8, Yt + 3, Cut(FHint[K], (FW - FLW - FWid[K] - 24) Div 8), CLR_DARKGRAY,
                  CLR_PALEGRAY);
        End;
        DlgPaintEnd;
        Dummy := WinEndPaint(Ps);
      End;
    WM_ERASEBACKGROUND : FormProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK :
          Begin
            FormRead;
            FOk := 1;
            ModalDone := 1;
          End;
        ID_CANCEL : ModalDone := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          FormRead;
          FOk := 1;
          ModalDone := 1;
          FormProc := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
        Begin
          { Echap sur une liste deroulante (peut-etre ouverte) : ignore }
          F := WinQueryFocus(HWND_DESKTOP);
          IsCb := False;
          For K := 0 To FN - 1 Do
            If (FKind[K] = FK_COMBO) And (FCtl[K] = F) Then IsCb := True;
          If Not IsCb Then ModalDone := 1;
          FormProc := 1;
        End
        Else FormProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    FormProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ montrer le formulaire ; vrai si OK (valeurs dans FVal et FSel) }
Function FormRun : Boolean;
Var K, J, Y, Nc, W, X, Hh, St, Rh : LongInt; T : String;
Begin
  FW := 540;
  { hauteur des rangees }
  Y := 10 + FIntroN * 16;
  If FIntroN > 0 Then Y := Y + 8;
  If FAbout <> 0 Then Y := 10 + MaxI(FIntroN * 18, 72);
  For K := 0 To FN - 1 Do
  Begin
    FRow[K] := Y;
    If FKind[K] = FK_RADIO Then Rh := ((MinI(FRMAX, ListCount(FList[K])) + 1) Div 2) * 22 + 6 Else Rh := 28;
    FRowH[K] := Rh;
    Y := Y + Rh;
  End;
  FH := Y + 46;
  FOk := 0; ModalDone := 0;
  FFr := DlgFrame('MaForm', FTitle, FW, FH, FCl);
  If FFr = 0 Then
  Begin
    FormRun := False;
    Exit;
  End;
  FFirst := 0;
  For K := 0 To FN - 1 Do
  Begin
    Y := FH - FRow[K];          { haut de la rangee, compte depuis le bas }
    W := FWid[K];
    If W = 0 Then W := FW - FLW - 24;
    X := FLW + 12;
    Case FKind[K] Of
      FK_TEXT :
        FCtl[K] := MkEf(FCl, X, Y - 23, W, 100 + K, FLim[K], FVal[K]);
      FK_COMBO :
        Begin
          FCtl[K] := MkCtl(FCl, WC_COMBOBOX, '', WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, X, Y - 24, W, 22, 100 + K);
          Nc := ListCount(FList[K]);
          For J := 0 To Nc - 1 Do Dummy := WinSendMsg(FCtl[K], LM_INSERTITEM, -1, Z(ListItem(FList[K], J)));
          Dummy := WinSendMsg(FCtl[K], LM_SELECTITEM, MaxI(0, MinI(Nc - 1, FSel[K])), 1);
        End;
      FK_CHECK :
        Begin
          FCtl[K] := MkCtl(FCl, WC_BUTTON, FLab[K], WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX, X, Y - 22,
                           FW - X - 12, 20, 100 + K);
          Gray(FCtl[K]);
          Dummy := WinSendMsg(FCtl[K], BM_SETCHECK, FSel[K], 0);
        End;
      FK_RADIO :
        Begin
          Nc := MinI(FRMAX, ListCount(FList[K]));
          For J := 0 To Nc - 1 Do
          Begin
            St := WS_TABSTOP Or BS_AUTORADIOBUTTON;
            If J = Nc - 1 Then St := St Or WS_GROUP;
            T := ListItem(FList[K], J);
            Hh := Y - 22 - (J Div 2) * 22;
            FRadH[J] := MkCtl(FCl, WC_BUTTON, T, St, X + (J Mod 2) * 172, Hh, 168, 20, 200 + J);
            Gray(FRadH[J]);
            Dummy := WinSendMsg(FRadH[J], BM_SETCHECK, Ord(J = FSel[K]), 0);
          End;
          FCtl[K] := FRadH[0];
          FRadF := K;
        End;
    End;
  End;
  If FAbout <> 0 Then Dummy := MkBtn(FCl, 'OK', FW - 112, 10, 96, ID_OK, True)
  Else
  Begin
    Dummy := MkBtn(FCl, 'OK', 12, 10, 96, ID_OK, True);
    Dummy := MkBtn(FCl, 'Annuler', 116, 10, 96, ID_CANCEL, False);
  End;
  Dummy := WinInvalidateRect(FCl, 0, 1);
  If FN > 0 Then ModalLoop(FFr, FCtl[0]) Else ModalLoop(FFr, 0);
  ModalEnd(FFr);
  FFr := 0;
  FormRun := FOk <> 0;
End;

{ ==================================================================== }
{ Boite de liste (Ajouter, Remplacer, Retirer, Monter, Descendre)       }
{ ==================================================================== }

Const
  LEMAX = 40;
  ID_LB = 401; ID_LE = 402; ID_LADD = 403; ID_LREP = 404; ID_LDEL = 405; ID_LUP = 406; ID_LDN = 407;

Var
  LeN, LeLim, LeOk, LeFr, LeCl, LeLb, LeEf : LongInt;
  LeItem : Array[0..LEMAX - 1] Of String[66];
  LeIntro : Array[0..2] Of String[80];
  LeIntroN : LongInt;

Procedure LeOp(Op : LongInt);
Var S, T : String; I, N, J_ : LongInt;
Begin
  S := CtlText(LeEf);
  I := LbSel(LeLb);
  N := WinSendMsg(LeLb, LM_QUERYITEMCOUNT, 0, 0);
  Case Op Of
    0 :
      If (S <> '') And (N < LEMAX) Then
      Begin
        If (I >= 0) And (I < N) Then
        Begin
          Dummy := WinSendMsg(LeLb, LM_INSERTITEM, I + 1, Z(S));
          Dummy := WinSendMsg(LeLb, LM_SELECTITEM, I + 1, 1);
        End
        Else
        Begin
          Dummy := WinSendMsg(LeLb, LM_INSERTITEM, -1, Z(S));
          Dummy := WinSendMsg(LeLb, LM_SELECTITEM, N, 1);
        End;
        Dummy := WinSetWindowText(LeEf, Z(''));
      End;
    1 :
      If (I >= 0) And (I < N) Then Dummy := WinSendMsg(LeLb, LM_SETITEMTEXT, I, Z(S));
    2 :
      If (I >= 0) And (I < N) Then
      Begin
        Dummy := WinSendMsg(LeLb, LM_DELETEITEM, I, 0);
        Dummy := WinSetWindowText(LeEf, Z(''));
        If I < N - 1 Then Dummy := WinSendMsg(LeLb, LM_SELECTITEM, I, 1)
        Else If I > 0 Then Dummy := WinSendMsg(LeLb, LM_SELECTITEM, I - 1, 1);
      End;
    3, 4 :
      If (I >= 0) And (I < N) Then
      Begin
        If Op = 3 Then J_ := I - 1 Else J_ := I + 1;
        If (J_ >= 0) And (J_ < N) Then
        Begin
          S := LbText(LeLb, I); T := LbText(LeLb, J_);
          Dummy := WinSendMsg(LeLb, LM_SETITEMTEXT, I, Z(T));
          Dummy := WinSendMsg(LeLb, LM_SETITEMTEXT, J_, Z(S));
          Dummy := WinSendMsg(LeLb, LM_SELECTITEM, J_, 1);
        End;
      End;
  End;
  If Op <= 2 Then Dummy := WinSetFocus(HWND_DESKTOP, LeEf);
End;

Procedure LeDone;
Var N, I : LongInt;
Begin
  N := MinI(LEMAX, WinSendMsg(LeLb, LM_QUERYITEMCOUNT, 0, 0));
  LeN := 0;
  For I := 0 To N - 1 Do
  Begin
    LeItem[LeN] := Copy(LbText(LeLb, I), 1, 66);
    Inc(LeN);
  End;
  LeOk := 1;
  ModalDone := 1;
End;

Function ListProcE(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps, K, F : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ListProcE := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaintBegin(Ps, Rc[3]);
        For K := 0 To LeIntroN - 1 Do TextT(12, 8 + K * 16, LeIntro[K], CLR_DARKBLUE, CLR_PALEGRAY);
        DlgPaintEnd;
        Dummy := WinEndPaint(Ps);
      End;
    WM_ERASEBACKGROUND : ListProcE := 0;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_LB) And ((Hi16(Mp1) = LN_SELECT) Or (Hi16(Mp1) = LN_ENTER)) Then
      Begin
        F := LbSel(LeLb);
        If F >= 0 Then Dummy := WinSetWindowText(LeEf, Z(LbText(LeLb, F)));
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK : LeDone;
        ID_CANCEL : ModalDone := 1;
        ID_LADD : LeOp(0);
        ID_LREP : LeOp(1);
        ID_LDEL : LeOp(2);
        ID_LUP : LeOp(3);
        ID_LDN : LeOp(4);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          F := WinQueryFocus(HWND_DESKTOP);
          If (F = LeEf) And (CtlText(LeEf) <> '') Then LeOp(0) Else LeDone;
          ListProcE := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then ModalDone := 1
        Else ListProcE := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    ListProcE := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ modifier LeItem[0..LeN-1] ; vrai si OK }
Function ListEdit(Title, Intro : String; Lim : LongInt) : Boolean;
Var W, H, K, Ew : LongInt;
Begin
  NFL := 0;
  WBClear;
  WBAdd(Intro);
  WrapWB(0, 0, 62, 0, 0, 0, 0, True);
  LeIntroN := MinI(3, NFL);
  For K := 0 To LeIntroN - 1 Do LeIntro[K] := FL[K];
  W := 540; H := 380;
  LeOk := 0; ModalDone := 0;
  LeFr := DlgFrame('MaList', Title, W, H, LeCl);
  If LeFr = 0 Then
  Begin
    ListEdit := False;
    Exit;
  End;
  K := H - 16 - LeIntroN * 16;
  LeLb := MkCtl(LeCl, WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 12, 96, W - 24, K - 96, ID_LB);
  For K := 0 To LeN - 1 Do Dummy := WinSendMsg(LeLb, LM_INSERTITEM, -1, Z(LeItem[K]));
  Ew := W - 24;
  LeEf := MkEf(LeCl, 12, 68, Ew, ID_LE, Lim, '');
  Dummy := MkBtn(LeCl, 'Ajouter', 12, 38, 92, ID_LADD, False);
  Dummy := MkBtn(LeCl, 'Remplacer', 108, 38, 100, ID_LREP, False);
  Dummy := MkBtn(LeCl, 'Retirer', 212, 38, 92, ID_LDEL, False);
  Dummy := MkBtn(LeCl, 'Monter', 308, 38, 84, ID_LUP, False);
  Dummy := MkBtn(LeCl, 'Descendre', 396, 38, 100, ID_LDN, False);
  Dummy := MkBtn(LeCl, 'OK', 12, 6, 96, ID_OK, True);
  Dummy := MkBtn(LeCl, 'Annuler', 116, 6, 96, ID_CANCEL, False);
  If LeN > 0 Then
  Begin
    Dummy := WinSendMsg(LeLb, LM_SELECTITEM, 0, 1);
    Dummy := WinSetWindowText(LeEf, Z(LeItem[0]));
  End;
  Dummy := WinInvalidateRect(LeCl, 0, 1);
  ModalLoop(LeFr, LeEf);
  ModalEnd(LeFr);
  ListEdit := LeOk <> 0;
End;

{ ==================================================================== }
{ Boite de choix d'un fichier (controles de PM, car WinFileDlg ne rend  }
{ rien dans OS2-Zero ; reprise du Carnet d'adresses)                    }
{ ==================================================================== }

Const
  FbW = 460; FbH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH : LongInt;
  FbOk, FbFilt, FbSave : Boolean;
  FbDir, FbMask, FbExt, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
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
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.' + FbExt)
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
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
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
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
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := Trim(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If (Not FbSave) And (Sz < 0) Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2('Mariage'), 0,
                               MB_OK Or MB_WARNING Or MB_MOVEABLE)
      Else
      Begin
        If FbSave And (Pos('.', Copy(S, Length(S) - 4, 5)) = 0) Then S := S + '.' + FbExt;
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(P, LongInt(@Rc), CLR_PALEGRAY);
          DlgPaintBegin(P, Rc[3]);
          TextT(10, 6, 'Nom du fichier :', CLR_BLACK, CLR_PALEGRAY);
          S := 'Dossier : ' + FbDir;
          If FbFilt Then S := S + '*.' + FbExt Else S := S + FbMask;
          TextT(10, 54, Cut(S, (FbW - 20) Div 8), CLR_DARKBLUE, CLR_PALEGRAY);
          DlgPaintEnd;
          Dummy := WinEndPaint(P);
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; ModalDone := 1;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then
              Dummy := WinSetWindowText(FbName, Z(FbItem[I]));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) <> 0;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If CtlText(FbName) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; ModalDone := 1;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; ModalDone := 1;
              End;
          End;
      Else
        ModalDone := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then ModalDone := 1
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Save : enregistrer (sinon ouvrir) ; Ext : MAR ou TXT ; Path : nom
  propose, puis choisi }
Function FileBox(Title, Ext : String; Save : Boolean; Var Path : String) : Boolean;
Var I : LongInt; S : String;
Begin
  FileBox := False;
  FbSave := Save; FbExt := Ext;
  Path := Trim(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If PathSize(Copy(FbDir, 1, MaxI(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  FbMask := '*.*';
  FbFilt := True;
  ModalDone := 0; FbOk := False; FbRes := '';
  FbFrame := DlgFrame('MaFile', Title, FbW, FbH, FbClient);
  If FbFrame = 0 Then Exit;
  FbName := MkEf(FbClient, 10, FbH - 50, FbW - 20, 101, 250, S);
  FbList := MkCtl(FbClient, WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 10, 76, FbW - 20, FbH - 160, 102);
  FbChkH := MkCtl(FbClient, WC_BUTTON, 'Seulement les fichiers *.' + Ext, WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX,
                  10, 46, FbW - 20, 20, 103);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := MkBtn(FbClient, S, 10, 10, 110, 1, True);
  Dummy := MkBtn(FbClient, 'Annuler', 128, 10, 90, 2, False);
  FbFill;
  If Save Then ModalLoop(FbFrame, FbName) Else ModalLoop(FbFrame, FbList);
  ModalEnd(FbFrame);
  FbFrame := 0; FbClient := 0;
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Bande d'outils et navigation                                          }
{ ==================================================================== }

Procedure CheckMenus;
Var K : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  For K := 0 To NPAGE - 1 Do
    If K = Page Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + K) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + K) Or (1 Shl 16), MIA_CHECKED);
  For K := 0 To 5 Do
    If K = StFilt Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_FILT + K) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_FILT + K) Or (1 Shl 16), MIA_CHECKED);
  If ShowTree <> 0 Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, CM_TREE Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, CM_TREE Or (1 Shl 16), MIA_CHECKED);
End;

Procedure SetTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  If FilePath = '' Then S := 'Mariage - Sans titre' Else S := 'Mariage - ' + BaseName(FilePath);
  Dummy := WinSetWindowText(Frame, Z(S));
End;

{ placer un controle dans la rangee Row de la bande }
Procedure PlaceCtl(H, X, W, Row, Kind : LongInt);
Var Y, Hh, Yt : LongInt;
Begin
  Yt := StripYt + Row * STRIPH;
  Case Kind Of
    1 : Begin Hh := 20; Y := CH - (Yt + 5 + Hh); End;
    2 : Begin Hh := 22; Y := CH - (Yt + 4 + Hh); End;
  Else Begin Hh := 22; Y := CH - (Yt + 4 + Hh); End;
  End;
  Dummy := WinSetWindowPos(H, 0, X, Y, W, Hh, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
End;

Procedure FillCombo(Cb, L, Sel : LongInt; Var Kind : LongInt);
Var K : LongInt;
Begin
  Inc(InFill);
  If Kind <> L Then
  Begin
    Dummy := WinSendMsg(Cb, LM_DELETEALL, 0, 0);
    For K := 0 To ListCount(L) - 1 Do Dummy := WinSendMsg(Cb, LM_INSERTITEM, -1, Z(ListItem(L, K)));
    Kind := L;
  End;
  Dummy := WinSendMsg(Cb, LM_SELECTITEM, Sel, 1);
  Dec(InFill);
End;

Var
  NBtnUsed, BtnX : LongInt;

Procedure SBtn(T : String; Cmd, Row : LongInt);
Var W : LongInt;
Begin
  If NBtnUsed >= NBTN Then Exit;
  W := MaxI(28, Length(T) * 8 + 16);
  If BtnX + W > CW - 10 Then Exit;
  Dummy := WinSetWindowText(Btn[NBtnUsed], Z(T));
  BtnCmd[NBtnUsed] := Cmd;
  PlaceCtl(Btn[NBtnUsed], BtnX, W, Row, 0);
  BtnX := BtnX + W + 4;
  Inc(NBtnUsed);
End;

Procedure ShowStripCtl;
Var K, X1, X2, X : LongInt; VisA, VisB, VisF : Boolean;
Begin
  If Client = 0 Then Exit;
  X1 := BoxX1; X2 := CW - 6;
  VisA := False; VisB := False; VisF := False;
  NBtnUsed := 0; BtnX := X1 + 6;
  StripLabX := 0; StripInfo := ''; StripInfoX := 0;
  Case Page Of
    P_STEPS :
      Begin
        SBtn('Non commenc'#130'e', CM_ST + 0, 0);
        SBtn('En cours', CM_ST + 1, 0);
        SBtn('Compl'#130't'#130'e', CM_ST + 2, 0);
        SBtn('<', CM_PREV, 0);
        SBtn('>', CM_NEXT, 0);
        SBtn('Fiche...', CM_STEDIT, 0);
        X := X1 + 6;
        FillCombo(CbA, L_FILT, StFilt, CbAKind);
        PlaceCtl(CbA, X, 136, 1, 2);
        FillCombo(CbB, L_CATF, StCat + 1, CbBKind);
        PlaceCtl(CbB, X + 140, 124, 1, 2);
        StripLabX := X + 272;
        PlaceCtl(EfFind, X + 272 + 60, MaxI(60, X2 - 6 - (X + 332)), 1, 1);
        Inc(InFill);
        Dummy := WinSetWindowText(EfFind, Z(StFind));
        Dec(InFill);
        VisA := True; VisB := True; VisF := True;
      End;
    P_GUESTS :
      Begin
        SBtn('Ajouter...', CM_ADD, 0);
        SBtn('Modifier...', CM_EDIT, 0);
        SBtn('Supprimer', CM_DEL, 0);
        SBtn('Faire-part', CM_GSENT, 0);
        X := X1 + 6;
        FillCombo(CbA, L_GFILT, GFilt, CbAKind);
        PlaceCtl(CbA, X, 148, 1, 2);
        FillCombo(CbB, L_GSORT, GSort, CbBKind);
        PlaceCtl(CbB, X + 152, 124, 1, 2);
        StripLabX := X + 284;
        PlaceCtl(EfFind, X + 284 + 60, MaxI(60, X2 - 6 - (X + 344)), 1, 1);
        Inc(InFill);
        Dummy := WinSetWindowText(EfFind, Z(GFind));
        Dec(InFill);
        VisA := True; VisB := True; VisF := True;
      End;
    P_FP :
      Begin
        X := X1 + 6;
        FillCombo(CbA, L_FPK, FpKind, CbAKind);
        PlaceCtl(CbA, X, 148, 0, 2);
        FillCombo(CbB, L_MOD, FpModel, CbBKind);
        PlaceCtl(CbB, X + 152, 112, 0, 2);
        BtnX := X + 268;
        SBtn('Texte...', CM_FPTEXT, 0);
        SBtn('Exporter...', CM_FPEXP, 0);
        VisA := True; VisB := True;
      End;
    P_COUPLE :
      Begin
        SBtn('Personne 1', CM_COUPLE + 0, 0);
        SBtn('Personne 2', CM_COUPLE + 1, 0);
        SBtn('Mariage', CM_COUPLE + 2, 0);
        SBtn('T'#130'moins', CM_COUPLE + 3, 0);
      End;
    P_CER :
      Begin
        SBtn('Type et lieu...', CM_CER, 0);
        SBtn('D'#130'roulement...', CM_ORDER, 0);
        SBtn('Musique...', CM_CERMUS, 0);
      End;
    P_DRESS, P_BUDGET, P_VEND :
      Begin
        SBtn('Ajouter...', CM_ADD, 0);
        SBtn('Modifier...', CM_EDIT, 0);
        SBtn('Supprimer', CM_DEL, 0);
        If (Page = P_BUDGET) And (Budget > 0) Then StripInfo := 'Budget : ' + MoneyR(Budget);
        StripInfoX := BtnX + 8;
      End;
    P_MEAL :
      Begin
        SBtn('Salle...', CM_SALLE, 0);
        SBtn('Menu...', CM_MENU, 0);
        SBtn('Tables...', CM_TABLES, 0);
        SBtn('Placer les invit'#130's', CM_PLACE, 0);
      End;
    P_DAY :
      Begin
        SBtn('Modifier l''horaire...', CM_HOURS, 0);
        SBtn('Exporter le plan...', CM_EXPORT, 0);
      End;
    P_HONEY : SBtn('Modifier le voyage...', CM_HONEY, 0);
  End;
  For K := NBtnUsed To NBTN - 1 Do Dummy := WinShowWindow(Btn[K], 0);
  If Not VisA Then Dummy := WinShowWindow(CbA, 0);
  If Not VisB Then Dummy := WinShowWindow(CbB, 0);
  If Not VisF Then Dummy := WinShowWindow(EfFind, 0);
End;

{ faire voir la rangee selectionnee de l'arbre }
Procedure TreeShowSel;
Var R : LongInt;
Begin
  For R := 0 To NR - 1 Do
    If RowSelected(R) Then
    Begin
      If R < TreeTop Then TreeTop := R;
      If R >= TreeTop + TreeVis Then TreeTop := R - TreeVis + 1;
      Exit;
    End;
End;

Function SelLine : LongInt;
Var I : LongInt;
Begin
  SelLine := -1;
  If SelArg <= 0 Then Exit;
  For I := 0 To NL - 1 Do
    If (LKind[I] = K_ITEM) And (LArg[I] = SelArg) Then
    Begin
      SelLine := I;
      Exit;
    End;
End;

Procedure EnsureVisible;
Var L : LongInt;
Begin
  L := SelLine;
  If L < 0 Then Exit;
  If L < Top Then Top := L;
  If L >= Top + ListRows Then Top := L - ListRows + 1;
  { garder le titre de la periode visible quand c'est possible }
  If (L = Top) And (L > 0) And (LKind[L - 1] = K_SUB) Then Dec(Top);
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
End;

{ choisir le premier element de la liste si rien n'est choisi }
Procedure AutoSel;
Var I : LongInt;
Begin
  If DetRows = 0 Then Exit;
  If SelLine >= 0 Then Exit;
  For I := 0 To NL - 1 Do
    If LKind[I] = K_ITEM Then
    Begin
      SelArg := LArg[I];
      Exit;
    End;
  SelArg := 0;
End;

Procedure GoPage(Pg, A : LongInt; Push : Boolean);
Var Same : Boolean; K : LongInt;
Begin
  If (Pg < 0) Or (Pg >= NPAGE) Then Pg := P_DASH;
  If Pg = P_FP Then
  Begin
    If (A >= 0) And (A < NFPK) Then FpKind := A;
    A := 0;
  End;
  Same := (Page = Pg) And (PArg = A);
  If Push And Not Same Then
  Begin
    If NHist >= MAXHIST Then
    Begin
      Move(Hist[1], Hist[0], (MAXHIST - 1) * 4);
      Move(HistA[1], HistA[0], (MAXHIST - 1) * 4);
      NHist := MAXHIST - 1;
    End;
    Hist[NHist] := Page;
    HistA[NHist] := PArg;
    Inc(NHist);
  End;
  If Page <> Pg Then SelArg := 0;
  If Not Same Then Top := 0;
  Page := Pg; PArg := A;
  { sommaire en accordeon : seule la section choisie est depliee }
  If HasKids(Page) And Push And Not Same Then
    For K := 0 To NPAGE - 1 Do
      If HasKids(K) Then SecOpen[K] := Ord(K = Page);
  BuildTree;
  TreeShowSel;
  BuildPage;
  AutoSel;
  EnsureVisible;
  ShowStripCtl;
  CheckMenus;
  Redraw;
  If InModal = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure GoBack;
Begin
  If NHist <= 0 Then Exit;
  Dec(NHist);
  GoPage(Hist[NHist], HistA[NHist], False);
End;

{ reconstruire la page sans changer de position }
Procedure Rebuild;
Begin
  BuildPage;
  AutoSel;
  EnsureVisible;
  RedrawContent;
End;

{ apres une modification du plan }
Procedure Changed;
Begin
  Dirty := 1;
  BuildTree;
  BuildPage;
  AutoSel;
  EnsureVisible;
  ShowStripCtl;
  Redraw;
End;

Procedure Scroll(D : LongInt);
Var T : LongInt;
Begin
  T := MaxI(0, MinI(MaxTop, Top + D));
  If T <> Top Then
  Begin
    Top := T;
    RedrawContent;
  End;
End;

Function HasItems : Boolean;
Var I : LongInt;
Begin
  HasItems := False;
  For I := 0 To NL - 1 Do
    If LKind[I] = K_ITEM Then
    Begin
      HasItems := True;
      Exit;
    End;
End;

{ deplacer la selection de D elements (liste) }
Procedure SelMove(D : LongInt);
Var I, Cur, N, Want, K : LongInt; Idx : Array[0..MAXL - 1] Of LongInt;
Begin
  N := 0; Cur := -1;
  For I := 0 To NL - 1 Do
    If LKind[I] = K_ITEM Then
    Begin
      If LArg[I] = SelArg Then Cur := N;
      Idx[N] := I;
      Inc(N);
    End;
  If N = 0 Then
  Begin
    If D = -100000 Then Scroll(-100000)
    Else If D = 100000 Then Scroll(100000)
    Else Scroll(D);
    Exit;
  End;
  If Cur < 0 Then
  Begin
    If D < 0 Then Want := N - 1 Else Want := 0;
    { premier element visible }
    For K := 0 To N - 1 Do
      If Idx[K] >= Top Then
      Begin
        Want := K;
        Break;
      End;
  End
  Else Want := MaxI(0, MinI(N - 1, Cur + D));
  SelArg := LArg[Idx[Want]];
  { premier ou dernier element : montrer aussi l'en-tete ou les totaux }
  If Want = 0 Then Top := 0
  Else If Want = N - 1 Then Top := MaxTop;
  EnsureVisible;
  RedrawContent;
End;

{ ==================================================================== }
{ Boites de saisie du plan                                              }
{ ==================================================================== }

{ montant pour une zone de saisie (vide si nul) }
Function MoneyE(C : LongInt) : String;
Var S : String;
Begin
  If C = 0 Then MoneyE := ''
  Else
  Begin
    S := Money(C);
    MoneyE := Copy(S, 1, Length(S) - 2);
  End;
End;

Function NumE(V : LongInt) : String;
Begin
  If V = 0 Then NumE := '' Else NumE := IStr(V);
End;

Procedure Bad(S : String);
Begin
  ShowMsg(S, 'Mariage', MB_OK Or MB_WARNING);
End;

{ --- etapes --- }

Function EditStep(I : LongInt) : Boolean;
Var T, Ech, Note, Desc, H : String; P, C, St, E, Auto, J : LongInt; IsNew : Boolean;
Begin
  EditStep := False;
  IsNew := (I < 0) Or (I >= NSt);
  If IsNew Then
  Begin
    If NSt >= MAXST Then
    Begin
      Bad('La liste des '#130'tapes est pleine (' + IStr(MAXST) + ').');
      Exit;
    End;
    T := ''; Note := ''; Desc := ''; Ech := '';
    If (Page = P_STEPS) And (PArg >= 0) And (PArg < NPER) Then P := PArg Else P := 3;
    If StCat >= 0 Then C := StCat Else C := 0;
    St := ST_TODO;
  End
  Else
  Begin
    T := StTit[I]; Note := StNote[I]; Desc := StDesc[I];
    P := StPer[I]; C := StCat_[I]; St := StStat[I];
    If StEch[I] <> 0 Then Ech := DStr(StEch[I]) Else Ech := '';
  End;
  Repeat
    If WDate <> 0 Then H := 'vide : ' + DStr(WDate + PerDays[P]) + ' (auto.)'
    Else H := 'vide : automatique';
    If IsNew Then FormBegin('Nouvelle '#130'tape', 'Ajoutez une t'#131'che '#133' la liste des '#130'tapes du mariage.')
    Else FormBegin('Fiche de l'''#130'tape', 'L'''#130'ch'#130'ance vide suit la date du mariage selon la p'#130'riode choisie.');
    FText('Titre', T, 60, 0, '');
    FCombo('P'#130'riode', L_PER, P, 260);
    FCombo('Cat'#130'gorie', L_CAT, C, 160);
    FText(#144'ch'#130'ance', Ech, 10, 104, H);
    FRadio('Statut', L_ST, St);
    FText('Note', Note, 120, 0, '');
    FText('Description', Desc, 150, 0, '');
    If Not FormRun Then Exit;
    T := FVal[0]; P := FSel[1]; C := FSel[2]; Ech := FVal[3]; St := FSel[4]; Note := FVal[5]; Desc := FVal[6];
    If T = '' Then
    Begin
      Bad('Le titre de l'''#130'tape est obligatoire.');
      Continue;
    End;
    If Not ParseDate(Ech, E) Then
    Begin
      Bad(#144'ch'#130'ance invalide : '#130'crivez JJ/MM/AAAA (ex. 15/03/2027) ou laissez vide.');
      Continue;
    End;
    Break;
  Until False;
  If IsNew Then
  Begin
    I := NSt;
    Inc(NSt);
    StStd[I] := -1; StNeed[I] := 0;
  End;
  StTit[I] := T; StPer[I] := P; StCat_[I] := C; StStat[I] := St; StNote[I] := Note; StDesc[I] := Desc;
  Auto := 0;
  If WDate <> 0 Then Auto := WDate + PerDays[P];
  If E = Auto Then E := 0;
  StEch[I] := E;
  SortTrack := I;
  SortSteps;
  J := SortTrack;
  SelArg := A_STEP + J;
  Dirty := 1;
  EditStep := True;
End;

Procedure DelStep(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or (I >= NSt) Then Exit;
  For J := I To NSt - 2 Do
  Begin
    StTit[J] := StTit[J + 1]; StNote[J] := StNote[J + 1]; StDesc[J] := StDesc[J + 1];
    StPer[J] := StPer[J + 1]; StCat_[J] := StCat_[J + 1]; StNeed[J] := StNeed[J + 1];
    StStd[J] := StStd[J + 1]; StStat[J] := StStat[J + 1]; StEch[J] := StEch[J + 1];
  End;
  Dec(NSt);
End;

{ --- invites --- }

Function EditGuest(I : LongInt) : Boolean;
Var N, Adr, Restr, SA, SE : String; Co, Gr, Re, Rp, Tb, Ev, A, E : LongInt; IsNew : Boolean;
Begin
  EditGuest := False;
  IsNew := (I < 0) Or (I >= NG);
  If IsNew Then
  Begin
    If NG >= MAXG Then
    Begin
      Bad('La liste des invit'#130's est pleine (' + IStr(MAXG) + ').');
      Exit;
    End;
    N := ''; Adr := ''; Restr := ''; Co := 2; Gr := 0; Re := 0; Rp := 0; Tb := 0; Ev := 0; SA := '1'; SE := '';
  End
  Else
  Begin
    N := GNom[I]; Adr := GAdr[I]; Restr := GRestr[I]; Co := GCote[I]; Gr := GGrp[I]; Re := GRep[I];
    Rp := GRepas[I]; Tb := GTab[I]; Ev := GEnv[I]; SA := IStr(GAd[I]); SE := NumE(GEnf[I]);
    If Tb > NTab Then Tb := 0;
  End;
  Repeat
    If IsNew Then FormBegin('Nouvel invit'#130, '') Else FormBegin('Invit'#130, '');
    FText('Nom', N, 40, 0, '');
    FCombo('C'#147't'#130, L_COTE, Co, 220);
    FCombo('Groupe', L_GRP, Gr, 160);
    FText('Adresse', Adr, 64, 0, '');
    FText('Adultes', SA, 3, 48, '');
    FText('Enfants', SE, 3, 48, '');
    FCombo('R'#130'ponse', L_REP, Re, 160);
    FCombo('Repas', L_REPAS, Rp, 220);
    FText('Restriction', Restr, 30, 0, '');
    FCombo('Table', L_TAB, Tb, 220);
    FCheck('R'#130'servez la date envoy'#130, (Ev And 1) <> 0);
    FCheck('Faire-part envoy'#130, (Ev And 2) <> 0);
    FCheck('Remerciement envoy'#130, (Ev And 4) <> 0);
    If Not FormRun Then Exit;
    N := FVal[0]; Co := FSel[1]; Gr := FSel[2]; Adr := FVal[3]; SA := FVal[4]; SE := FVal[5];
    Re := FSel[6]; Rp := FSel[7]; Restr := FVal[8]; Tb := FSel[9];
    Ev := FSel[10] Or (FSel[11] Shl 1) Or (FSel[12] Shl 2);
    If N = '' Then
    Begin
      Bad('Le nom de l''invit'#130' est obligatoire (ex. Famille Tremblay, M. Jean Roy).');
      Continue;
    End;
    If Not ValI(SA, A) Or (A < 0) Or (A > 20) Then
    Begin
      Bad('Nombre d''adultes invalide (0 '#133' 20).');
      Continue;
    End;
    If SE = '' Then E := 0
    Else If Not ValI(SE, E) Or (E < 0) Or (E > 20) Then
    Begin
      Bad('Nombre d''enfants invalide (0 '#133' 20).');
      Continue;
    End;
    If A + E = 0 Then
    Begin
      Bad('Une invitation compte au moins une personne.');
      Continue;
    End;
    Break;
  Until False;
  If IsNew Then
  Begin
    I := NG;
    Inc(NG);
  End;
  GNom[I] := N; GCote[I] := Co; GGrp[I] := Gr; GAdr[I] := Adr; GAd[I] := A; GEnf[I] := E; GRep[I] := Re;
  GRepas[I] := Rp; GRestr[I] := Restr; GTab[I] := Tb; GEnv[I] := Ev;
  SelArg := A_GUEST + I;
  Dirty := 1;
  EditGuest := True;
End;

Procedure DelGuest(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or (I >= NG) Then Exit;
  For J := I To NG - 2 Do
  Begin
    GNom[J] := GNom[J + 1]; GAdr[J] := GAdr[J + 1]; GRestr[J] := GRestr[J + 1];
    GCote[J] := GCote[J + 1]; GGrp[J] := GGrp[J + 1]; GAd[J] := GAd[J + 1]; GEnf[J] := GEnf[J + 1];
    GEnv[J] := GEnv[J + 1]; GRep[J] := GRep[J + 1]; GRepas[J] := GRepas[J + 1]; GTab[J] := GTab[J + 1];
  End;
  Dec(NG);
End;

{ --- budget --- }

Function EditExp(I : LongInt) : Boolean;
Var L, Nt, SP, SR, SV : String; C, P, R, V : LongInt; IsNew : Boolean;
Begin
  EditExp := False;
  IsNew := (I < 0) Or (I >= NE);
  If IsNew Then
  Begin
    If NE >= MAXE Then
    Begin
      Bad('Le budget est plein (' + IStr(MAXE) + ' lignes).');
      Exit;
    End;
    L := ''; Nt := ''; SP := ''; SR := ''; SV := ''; C := NBCAT - 1;
    If SelValid And (SelArg Div 10000 = 3) Then C := ECat[SelArg Mod 10000];
  End
  Else
  Begin
    L := ELib[I]; Nt := ENote[I]; C := ECat[I];
    SP := MoneyE(EPrev[I]); SR := MoneyE(EReel[I]); SV := MoneyE(EVers[I]);
  End;
  Repeat
    If IsNew Then FormBegin('Nouvelle d'#130'pense', 'Montants en dollars (ex. 1 250,00). Le co'#150't r'#130'el, s''il est donn'#130', ' +
                            'remplace le montant pr'#130'vu dans les totaux.')
    Else FormBegin('D'#130'pense', 'Montants en dollars (ex. 1 250,00). Le co'#150't r'#130'el, s''il est donn'#130', remplace le ' +
                   'montant pr'#130'vu dans les totaux.');
    FCombo('Poste', L_BCAT, C, 220);
    FText('Libell'#130, L, 40, 0, '');
    FText('Pr'#130'vu', SP, 16, 120, '$');
    FText('R'#130'el', SR, 16, 120, '$ (vide : pas encore connu)');
    FText('Vers'#130, SV, 16, 120, '$ (acomptes pay'#130's)');
    FText('Note', Nt, 60, 0, '');
    If Not FormRun Then Exit;
    C := FSel[0]; L := FVal[1]; SP := FVal[2]; SR := FVal[3]; SV := FVal[4]; Nt := FVal[5];
    If L = '' Then L := BCatName[C];
    If Not ParseMoney(SP, P) Or Not ParseMoney(SR, R) Or Not ParseMoney(SV, V) Then
    Begin
      Bad('Montant invalide : '#130'crivez par exemple 1250 ou 1 250,50.');
      Continue;
    End;
    Break;
  Until False;
  If IsNew Then
  Begin
    I := NE;
    Inc(NE);
  End;
  ECat[I] := C; ELib[I] := L; EPrev[I] := P; EReel[I] := R; EVers[I] := V; ENote[I] := Nt;
  SelArg := A_EXP + I;
  Dirty := 1;
  EditExp := True;
End;

Procedure DelExp(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or (I >= NE) Then Exit;
  For J := I To NE - 2 Do
  Begin
    ECat[J] := ECat[J + 1]; EPrev[J] := EPrev[J + 1]; EReel[J] := EReel[J + 1]; EVers[J] := EVers[J + 1];
    ELib[J] := ELib[J + 1]; ENote[J] := ENote[J + 1];
  End;
  Dec(NE);
End;

{ --- prestataires --- }

Function EditVend(I : LongInt) : Boolean;
Var N, Tel, Ml, Nt, SP, SA, SC : String; T, P, A, C, St : LongInt; IsNew : Boolean;
Begin
  EditVend := False;
  IsNew := (I < 0) Or (I >= NV);
  If IsNew Then
  Begin
    If NV >= MAXV Then
    Begin
      Bad('La liste des prestataires est pleine (' + IStr(MAXV) + ').');
      Exit;
    End;
    N := ''; Tel := ''; Ml := ''; Nt := ''; SP := ''; SA := ''; SC := ''; T := 0; St := 0;
  End
  Else
  Begin
    N := VNom[I]; Tel := VTel[I]; Ml := VMail[I]; Nt := VNote[I]; T := VType[I]; St := VStat[I];
    SP := MoneyE(VPrix[I]); SA := MoneyE(VAcpt[I]); SC := DStr(VCtr[I]);
  End;
  Repeat
    If IsNew Then FormBegin('Nouveau prestataire', '') Else FormBegin('Prestataire', '');
    FCombo('Type', L_VT, T, 220);
    FText('Nom', N, 44, 0, '');
    FText('T'#130'l'#130'phone', Tel, 24, 200, '');
    FText('Courriel', Ml, 44, 0, '');
    FText('Prix', SP, 16, 120, '$');
    FText('Acompte vers'#130, SA, 16, 120, '$');
    FText('Contrat sign'#130' le', SC, 10, 104, 'JJ/MM/AAAA');
    FRadio('Statut', L_VST, St);
    FText('Note', Nt, 80, 0, '');
    If Not FormRun Then Exit;
    T := FSel[0]; N := FVal[1]; Tel := FVal[2]; Ml := FVal[3]; SP := FVal[4]; SA := FVal[5]; SC := FVal[6];
    St := FSel[7]; Nt := FVal[8];
    If N = '' Then
    Begin
      Bad('Le nom du prestataire est obligatoire.');
      Continue;
    End;
    If Not ParseMoney(SP, P) Or Not ParseMoney(SA, A) Then
    Begin
      Bad('Montant invalide : '#130'crivez par exemple 2400 ou 2 400,00.');
      Continue;
    End;
    If Not ParseDate(SC, C) Then
    Begin
      Bad('Date du contrat invalide : JJ/MM/AAAA ou vide.');
      Continue;
    End;
    Break;
  Until False;
  If IsNew Then
  Begin
    I := NV;
    Inc(NV);
  End;
  VType[I] := T; VNom[I] := N; VTel[I] := Tel; VMail[I] := Ml; VPrix[I] := P; VAcpt[I] := A; VCtr[I] := C;
  VStat[I] := St; VNote[I] := Nt;
  SelArg := A_VEND + I;
  Dirty := 1;
  EditVend := True;
End;

Procedure DelVend(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or (I >= NV) Then Exit;
  For J := I To NV - 2 Do
  Begin
    VType[J] := VType[J + 1]; VPrix[J] := VPrix[J + 1]; VAcpt[J] := VAcpt[J + 1]; VCtr[J] := VCtr[J + 1];
    VStat[J] := VStat[J + 1]; VNom[J] := VNom[J + 1]; VMail[J] := VMail[J + 1]; VTel[J] := VTel[J + 1];
    VNote[J] := VNote[J + 1];
  End;
  Dec(NV);
End;

{ --- tenues --- }

Function EditDress(I : LongInt) : Boolean;
Var Ar, Bo, Rt, SP, S1, S2, SC : String; Po, P, E1, E2, C, St : LongInt; IsNew : Boolean;
Begin
  EditDress := False;
  IsNew := (I < 0) Or (I >= NDr);
  If IsNew Then
  Begin
    If NDr >= MAXD Then
    Begin
      Bad('La liste des tenues est pleine (' + IStr(MAXD) + ').');
      Exit;
    End;
    Ar := ''; Bo := ''; Rt := ''; SP := ''; S1 := ''; S2 := ''; SC := ''; Po := 0; St := 0;
    If SelValid And (SelArg Div 10000 = 5) Then Po := DPour[SelArg Mod 10000];
  End
  Else
  Begin
    Ar := DArt[I]; Bo := DBout[I]; Rt := DRet[I]; Po := DPour[I]; St := DStat[I];
    SP := MoneyE(DPrix[I]); S1 := DStr(DEs1[I]); S2 := DStr(DEs2[I]); SC := DStr(DCue[I]);
  End;
  Repeat
    If IsNew Then FormBegin('Nouvelle tenue', 'Dates : JJ/MM/AAAA.') Else FormBegin('Tenue', 'Dates : JJ/MM/AAAA.');
    FCombo('Pour', L_POUR, Po, 260);
    FText('Article', Ar, 40, 0, '');
    FText('Boutique', Bo, 40, 0, '');
    FText('Prix', SP, 16, 120, '$');
    FText('1er essayage', S1, 10, 104, '');
    FText('2e essayage', S2, 10, 104, '');
    FText('Retouches', Rt, 60, 0, '');
    FText('Cueillette', SC, 10, 104, '');
    FRadio('Statut', L_DST, St);
    If Not FormRun Then Exit;
    Po := FSel[0]; Ar := FVal[1]; Bo := FVal[2]; SP := FVal[3]; S1 := FVal[4]; S2 := FVal[5]; Rt := FVal[6];
    SC := FVal[7]; St := FSel[8];
    If Ar = '' Then
    Begin
      Bad('Indiquez l''article (ex. Robe, Complet, Chaussures).');
      Continue;
    End;
    If Not ParseMoney(SP, P) Then
    Begin
      Bad('Prix invalide.');
      Continue;
    End;
    If Not ParseDate(S1, E1) Or Not ParseDate(S2, E2) Or Not ParseDate(SC, C) Then
    Begin
      Bad('Date invalide : '#130'crivez JJ/MM/AAAA ou laissez vide.');
      Continue;
    End;
    Break;
  Until False;
  If IsNew Then
  Begin
    I := NDr;
    Inc(NDr);
  End;
  DPour[I] := Po; DArt[I] := Ar; DBout[I] := Bo; DPrix[I] := P; DEs1[I] := E1; DEs2[I] := E2; DRet[I] := Rt;
  DCue[I] := C; DStat[I] := St;
  SelArg := A_DRESS + I;
  Dirty := 1;
  EditDress := True;
End;

Procedure DelDress(I : LongInt);
Var J : LongInt;
Begin
  If (I < 0) Or (I >= NDr) Then Exit;
  For J := I To NDr - 2 Do
  Begin
    DPour[J] := DPour[J + 1]; DPrix[J] := DPrix[J + 1]; DEs1[J] := DEs1[J + 1]; DEs2[J] := DEs2[J + 1];
    DCue[J] := DCue[J + 1]; DStat[J] := DStat[J + 1]; DArt[J] := DArt[J + 1]; DBout[J] := DBout[J + 1];
    DRet[J] := DRet[J + 1];
  End;
  Dec(NDr);
End;

{ --- les maries --- }

Function EditPerson(K : LongInt) : Boolean;
Begin
  EditPerson := False;
  FormBegin('Personne ' + IStr(K + 1), 'Parents : tels qu''ils para'#140'tront sur le faire-part (ex. M. et Mme ' +
            'Jean Tremblay). Laissez vide si le couple invite lui-m'#136'me.');
  FRadio('R'#147'le', L_ROLE, PRole[K]);
  FText('Pr'#130'nom', PPre[K], 30, 0, '');
  FText('Nom', PNom[K], 30, 0, '');
  FText('T'#130'l'#130'phone', PTel[K], 24, 200, '');
  FText('Courriel', PMail[K], 44, 0, '');
  FText('Parents', PPar[K], 64, 0, '');
  If Not FormRun Then Exit;
  PRole[K] := FSel[0]; PPre[K] := FVal[1]; PNom[K] := FVal[2]; PTel[K] := FVal[3]; PMail[K] := FVal[4];
  PPar[K] := FVal[5];
  Dirty := 1;
  EditPerson := True;
End;

Function EditWedding : Boolean;
Var SD, ST, SAdr, STh, SCo, SI, SB, SR : String; D, T, I, B, R : LongInt;
Begin
  EditWedding := False;
  SD := DStr(WDate); ST := TStr(WTime); SAdr := CAdr; STh := Theme; SCo := Colors; SI := NumE(InvVise);
  SB := MoneyE(Budget);
  If FpRsvp <> 0 Then SR := DStr(FpRsvp) Else SR := '';
  Repeat
    FormBegin('Le mariage', 'Les '#130'ch'#130'ances des '#130'tapes, le compte '#133' rebours et le faire-part suivent la date du ' +
              'mariage.');
    FText('Date', SD, 10, 104, 'JJ/MM/AAAA');
    FText('Heure', ST, 5, 64, 'HH:MM');
    FText('Adresse (couple)', SAdr, 80, 0, '');
    FText('Th'#138'me', STh, 44, 0, '');
    FText('Couleurs', SCo, 44, 0, '');
    FText('Invit'#130's vis'#130's', SI, 4, 64, 'personnes');
    FText('Budget total', SB, 16, 120, '$');
    FText('R'#130'ponse avant le', SR, 10, 104, 'vide : 7 semaines avant');
    If Not FormRun Then Exit;
    SD := FVal[0]; ST := FVal[1]; SAdr := FVal[2]; STh := FVal[3]; SCo := FVal[4]; SI := FVal[5]; SB := FVal[6];
    SR := FVal[7];
    If Not ParseDate(SD, D) Then
    Begin
      Bad('Date invalide : '#130'crivez JJ/MM/AAAA (ex. 19/06/2027).');
      Continue;
    End;
    If Not ParseTime(ST, T) Then
    Begin
      Bad('Heure invalide : '#130'crivez HH:MM (ex. 15:30).');
      Continue;
    End;
    If SI = '' Then I := 0
    Else If Not ValI(SI, I) Or (I < 0) Or (I > 5000) Then
    Begin
      Bad('Nombre d''invit'#130's invalide.');
      Continue;
    End;
    If Not ParseMoney(SB, B) Then
    Begin
      Bad('Budget invalide : '#130'crivez par exemple 35000 ou 35 000,00.');
      Continue;
    End;
    If Not ParseDate(SR, R) Then
    Begin
      Bad('Date limite de r'#130'ponse invalide.');
      Continue;
    End;
    Break;
  Until False;
  WDate := D; If T >= 0 Then WTime := T;
  CAdr := SAdr; Theme := STh; Colors := SCo; InvVise := I; Budget := B; FpRsvp := R;
  Dirty := 1;
  EditWedding := True;
End;

Function EditTem : Boolean;
Var K : LongInt;
Begin
  EditTem := False;
  FormBegin('T'#130'moins', 'Deux t'#130'moins sont exig'#130's au Qu'#130'bec ; jusqu'''#133' quatre peuvent '#136'tre nomm'#130's.');
  For K := 0 To 3 Do FText('T'#130'moin ' + IStr(K + 1), Tem[K], 40, 0, '');
  If Not FormRun Then Exit;
  For K := 0 To 3 Do Tem[K] := FVal[K];
  Dirty := 1;
  EditTem := True;
End;

{ --- ceremonie --- }

Function EditCer : Boolean;
Var Ty, H, Old, K, Add, Rem, I, Ba : LongInt; SL, SA, SO, SH, SD, SAl, SB, Msg : String;
  Was : Array[0..MAXST - 1] Of Byte;
Begin
  EditCer := False;
  Ty := CerType + 1; SL := CerLieu; SA := CerAdr; SO := CerOff; SH := TStr(CerHeure); SD := CerDuree;
  SAl := CerAll; SB := DStr(CerBans);
  Repeat
    FormBegin('Type et lieu de la c'#130'r'#130'monie', 'Le type de c'#130'r'#130'monie choisit les '#130'tapes et les documents '#133' ' +
              'pr'#130'voir (religieuse, civile, la'#139'que, ou civile et religieuse).');
    FCombo('Type', L_CER, Ty, 330);
    FText('Lieu', SL, 60, 0, '');
    FText('Adresse', SA, 80, 0, '');
    FText('Officiant', SO, 60, 0, '');
    FText('Heure', SH, 5, 64, 'vide : heure du mariage');
    FText('Dur'#130'e', SD, 24, 120, '');
    FText('Alliances', SAl, 80, 0, '');
    FText('Bans publi'#130's le', SB, 10, 104, 'JJ/MM/AAAA (religieuse)');
    If Not FormRun Then Exit;
    Ty := FSel[0]; SL := FVal[1]; SA := FVal[2]; SO := FVal[3]; SH := FVal[4]; SD := FVal[5]; SAl := FVal[6];
    SB := FVal[7];
    If Not ParseTime(SH, H) Then
    Begin
      Bad('Heure invalide : '#130'crivez HH:MM ou laissez vide.');
      Continue;
    End;
    If Not ParseDate(SB, Ba) Then
    Begin
      Bad('Date de publication des bans invalide : JJ/MM/AAAA ou vide.');
      Continue;
    End;
    Break;
  Until False;
  For I := 0 To NSt - 1 Do Was[I] := Ord(StActive(I));
  Old := CerType;
  CerType := Ty - 1; CerLieu := SL; CerAdr := SA; CerOff := SO; CerHeure := H; CerDuree := SD; CerAll := SAl;
  CerBans := Ba;
  If Old <> CerType Then
  Begin
    Add := 0; Rem := 0;
    For I := 0 To NSt - 1 Do
    Begin
      K := Ord(StActive(I));
      If (K = 1) And (Was[I] = 0) Then Inc(Add);
      If (K = 0) And (Was[I] = 1) Then Inc(Rem);
    End;
    If OrdAuto <> 0 Then DefaultOrder;
    If CerType >= 0 Then Msg := 'C'#130'r'#130'monie : ' + CerName[CerType] + '.' Else Msg := 'Type de c'#130'r'#130'monie '#133' choisir.';
    Msg := Msg + ' ' + IStr(Add) + ' '#130'tape(s) ajout'#130'e(s) '#133' la liste, ' + IStr(Rem) + ' retir'#130'e(s).';
    If OrdAuto <> 0 Then Msg := Msg + ' Le d'#130'roulement type a '#130't'#130' mis '#133' jour.';
    ShowMsg(Msg, 'C'#130'r'#130'monie', MB_OK Or MB_INFORMATION);
  End;
  Dirty := 1;
  EditCer := True;
End;

Function EditOrder : Boolean;
Var K : LongInt;
Begin
  EditOrder := False;
  LeN := 0;
  For K := 0 To NOrd - 1 Do
  Begin
    LeItem[LeN] := OrdTxt[K];
    Inc(LeN);
  End;
  If Not ListEdit('D'#130'roulement de la c'#130'r'#130'monie', 'Un moment par ligne, dans l''ordre. Le d'#130'roulement type ' +
                  'suit le type de c'#130'r'#130'monie tant qu''il n''a pas '#130't'#130' modifi'#130'.', 60) Then Exit;
  NOrd := MinI(MAXORD, LeN);
  For K := 0 To NOrd - 1 Do OrdTxt[K] := Copy(LeItem[K], 1, 60);
  OrdAuto := 0;
  Dirty := 1;
  EditOrder := True;
End;

Function EditMus : Boolean;
Begin
  EditMus := False;
  FormBegin('Musique et lectures', 'Pi'#138'ces musicales (entr'#130'e, signature, sortie) et textes lus pendant la ' +
            'c'#130'r'#130'monie.');
  FText('Musique', CerMus, 100, 0, '');
  FText('Lectures', CerLect, 100, 0, '');
  If Not FormRun Then Exit;
  CerMus := FVal[0]; CerLect := FVal[1];
  Dirty := 1;
  EditMus := True;
End;

{ --- reception --- }

Function EditSalle : Boolean;
Var SN, SA, SC, SP, TN, TT, SCv, SH : String; Sv, C, P, Cv, H : LongInt;
Begin
  EditSalle := False;
  SN := SaNom; SA := SaAdr; SC := NumE(SaCap); SP := MoneyE(SaPrix); TN := TrNom; TT := TrTel;
  SCv := MoneyE(TrCouv); Sv := Serv; SH := TStr(RecHeure);
  Repeat
    FormBegin('Salle et traiteur', '');
    FText('Salle', SN, 50, 0, '');
    FText('Adresse', SA, 80, 0, '');
    FText('Capacit'#130, SC, 5, 64, 'personnes');
    FText('Prix de la salle', SP, 16, 120, '$');
    FText('Traiteur', TN, 50, 0, '');
    FText('T'#130'l. du traiteur', TT, 24, 200, '');
    FText('Prix par couvert', SCv, 16, 120, '$');
    FCombo('Service', L_SERV, Sv, 220);
    FText('Heure', SH, 5, 64, 'd'#130'but de la r'#130'ception');
    If Not FormRun Then Exit;
    SN := FVal[0]; SA := FVal[1]; SC := FVal[2]; SP := FVal[3]; TN := FVal[4]; TT := FVal[5]; SCv := FVal[6];
    Sv := FSel[7]; SH := FVal[8];
    If SC = '' Then C := 0
    Else If Not ValI(SC, C) Or (C < 0) Then
    Begin
      Bad('Capacit'#130' invalide.');
      Continue;
    End;
    If Not ParseMoney(SP, P) Or Not ParseMoney(SCv, Cv) Then
    Begin
      Bad('Montant invalide.');
      Continue;
    End;
    If Not ParseTime(SH, H) Then
    Begin
      Bad('Heure invalide : HH:MM.');
      Continue;
    End;
    Break;
  Until False;
  SaNom := SN; SaAdr := SA; SaCap := C; SaPrix := P; TrNom := TN; TrTel := TT; TrCouv := Cv; Serv := Sv;
  RecHeure := H;
  Dirty := 1;
  EditSalle := True;
End;

Function EditMenu : Boolean;
Var K : LongInt;
Begin
  EditMenu := False;
  FormBegin('Menu de la r'#130'ception', 'Plat 1, Plat 2 et Plat 3 sont les choix offerts aux invit'#130's (fiche de ' +
            'l''invit'#130', Repas).');
  For K := 0 To 9 Do FText(MenuName[K], MenuTx[K], 60, 0, '');
  If Not FormRun Then Exit;
  For K := 0 To 9 Do MenuTx[K] := FVal[K];
  Dirty := 1;
  EditMenu := True;
End;

Function EditTables : Boolean;
Var SN, SC : String; N, C, K : LongInt;
Begin
  EditTables := False;
  SN := IStr(NTab); SC := IStr(TabCap);
  Repeat
    FormBegin('Plan de tables', 'Les noms des tables se donnent ensuite, une ligne par table.');
    FText('Nombre de tables', SN, 3, 64, '0 '#133' ' + IStr(MAXTAB));
    FText('Places par table', SC, 3, 64, '');
    If Not FormRun Then Exit;
    SN := FVal[0]; SC := FVal[1];
    If Not ValI(SN, N) Or (N < 0) Or (N > MAXTAB) Then
    Begin
      Bad('Nombre de tables invalide (0 '#133' ' + IStr(MAXTAB) + ').');
      Continue;
    End;
    If Not ValI(SC, C) Or (C < 1) Or (C > 30) Then
    Begin
      Bad('Nombre de places invalide (1 '#133' 30).');
      Continue;
    End;
    Break;
  Until False;
  NTab := N; TabCap := C;
  LeN := 0;
  For K := 1 To NTab Do
  Begin
    If TabNom[K] <> '' Then LeItem[LeN] := TabNom[K] Else LeItem[LeN] := '(sans nom)';
    Inc(LeN);
  End;
  If (NTab > 0) And ListEdit('Noms des tables', 'Le nom de chaque table, une ligne par table dans l''ordre (table 1, ' +
                             'table 2...) ; (sans nom) : la table garde son num'#130'ro seul.', 30) Then
  Begin
    For K := 1 To NTab Do
    Begin
      If K <= LeN Then TabNom[K] := Trim(Copy(LeItem[K - 1], 1, 30)) Else TabNom[K] := '';
      If (TabNom[K] = '(sans nom)') Or (TabNom[K] = '-') Then TabNom[K] := '';
    End;
  End;
  Dirty := 1;
  EditTables := True;
End;

{ placer les invites sans table, table d'honneur exclue }
Procedure PlaceGuests;
Var I, T, P, Tot, Placed, Left, Need, Added : LongInt;
Begin
  Tot := 0;
  For I := 0 To NG - 1 Do
    If (GRep[I] <> 2) And ((GTab[I] = 0) Or (GTab[I] > NTab)) Then Tot := Tot + GPers(I);
  If Tot = 0 Then
  Begin
    ShowMsg('Tous les invit'#130's ont d'#130'j'#133' une table.', 'Plan de tables', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If NTab < 2 Then
  Begin
    Need := 1 + (Tot + TabCap - 1) Div TabCap;
    NTab := MinI(MAXTAB, MaxI(NTab, Need));
  End;
  Placed := 0; Left := 0; Added := 0;
  For I := 0 To NG - 1 Do
    If (GRep[I] <> 2) And ((GTab[I] = 0) Or (GTab[I] > NTab)) Then
    Begin
      P := GPers(I);
      GTab[I] := 0;
      For T := 2 To NTab Do
        If TabCount(T) + P <= TabCap Then
        Begin
          GTab[I] := T;
          Break;
        End;
      If (GTab[I] = 0) And (NTab < MAXTAB) And (P <= TabCap) Then
      Begin
        Inc(NTab);
        TabNom[NTab] := '';
        Inc(Added);
        GTab[I] := NTab;
      End;
      If GTab[I] <> 0 Then Placed := Placed + P Else Left := Left + P;
    End;
  Dirty := 1;
  If Left > 0 Then
    ShowMsg(IStr(Placed) + ' personne(s) plac'#130'e(s) ; ' + IStr(Left) + ' sans place : ajoutez des tables.',
            'Plan de tables', MB_OK Or MB_WARNING)
  Else If Added > 0 Then
    ShowMsg(IStr(Placed) + ' personne(s) plac'#130'e(s) ; ' + IStr(Added) + ' table(s) ajout'#130'e(s) (' + IStr(NTab) +
            ' en tout).', 'Plan de tables', MB_OK Or MB_INFORMATION)
  Else ShowMsg(IStr(Placed) + ' personne(s) plac'#130'e(s) aux tables 2 '#133' ' + IStr(NTab) + '.', 'Plan de tables',
               MB_OK Or MB_INFORMATION);
End;

{ --- jour J, lune de miel, faire-part --- }

Function EditHours : Boolean;
Var K : LongInt;
Begin
  EditHours := False;
  LeN := 0;
  For K := 0 To NHr - 1 Do
  Begin
    LeItem[LeN] := HrTxt[K];
    Inc(LeN);
  End;
  If Not ListEdit('Horaire du jour J', 'Une ligne par moment : HH:MM puis le texte (ex. 15:30 C'#130'r'#130'monie). ' +
                  'Une ligne sans heure est une note.', 66) Then Exit;
  NHr := MinI(MAXH, LeN);
  For K := 0 To NHr - 1 Do HrTxt[K] := LeItem[K];
  Dirty := 1;
  EditHours := True;
End;

Function EditHoney : Boolean;
Var SDe, SDp, SRe, STr, SHo, SNo : String; D, R : LongInt;
Begin
  EditHoney := False;
  SDe := LmDest; SDp := DStr(LmDep); SRe := DStr(LmRet); STr := LmTrans; SHo := LmHotel; SNo := LmNote;
  Repeat
    FormBegin('Lune de miel', 'Dates : JJ/MM/AAAA.');
    FText('Destination', SDe, 50, 0, '');
    FText('D'#130'part', SDp, 10, 104, '');
    FText('Retour', SRe, 10, 104, '');
    FText('Transport', STr, 50, 0, '');
    FText('H'#130'bergement', SHo, 60, 0, '');
    FText('Note', SNo, 100, 0, '');
    If Not FormRun Then Exit;
    SDe := FVal[0]; SDp := FVal[1]; SRe := FVal[2]; STr := FVal[3]; SHo := FVal[4]; SNo := FVal[5];
    If Not ParseDate(SDp, D) Or Not ParseDate(SRe, R) Then
    Begin
      Bad('Date invalide : '#130'crivez JJ/MM/AAAA ou laissez vide.');
      Continue;
    End;
    If (D <> 0) And (R <> 0) And (R < D) Then
    Begin
      Bad('Le retour est avant le d'#130'part.');
      Continue;
    End;
    Break;
  Until False;
  LmDest := SDe; LmDep := D; LmRet := R; LmTrans := STr; LmHotel := SHo; LmNote := SNo;
  Dirty := 1;
  EditHoney := True;
End;

Function EditFpText : Boolean;
Var K : LongInt;
Begin
  EditFpText := False;
  ComposeAll;
  LeN := 0;
  For K := 0 To FpN[FpKind] - 1 Do
  Begin
    LeItem[LeN] := FpLn[FpKind * MAXFPL + K];
    Inc(LeN);
  End;
  If Not ListEdit('Texte : ' + FpKName[FpKind], 'Une ligne par ligne de la carte (au plus ' + IStr(MAXFPL) +
                  ') ; une ligne qui commence par * est mise en valeur. Outils -> Recomposer revient au texte ' +
                  'automatique.', 64) Then Exit;
  FpN[FpKind] := 0;
  For K := 0 To MinI(MAXFPL, LeN) - 1 Do FpAdd(FpKind, LeItem[K]);
  FpAuto[FpKind] := 0;
  Dirty := 1;
  EditFpText := True;
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Const
  HMAX = 27;

Var
  HelpN, HelpFr, HelpCl : LongInt;
  HelpL : Array[0..HMAX - 1] Of String[74];

Procedure HL(S : String);
Begin
  If HelpN < HMAX Then
  Begin
    HelpL[HelpN] := S;
    Inc(HelpN);
  End;
End;

Function HelpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, K, Fl, Vk, C : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  HelpProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaintBegin(Ps, Rc[3]);
        Fill(10, 8, Rc[2] - 10, 14 + HelpN * 16, CLR_WHITE);
        Bevel(9, 7, Rc[2] - 10, 14 + HelpN * 16, False);
        For K := 0 To HelpN - 1 Do
        Begin
          S := HelpL[K];
          C := CLR_BLACK;
          If (S <> '') And (S[1] = '*') Then
          Begin
            Delete(S, 1, 1);
            C := CLR_DARKBLUE;
          End;
          TextT(16, 10 + K * 16, S, C, CLR_WHITE);
        End;
        DlgPaintEnd;
        Dummy := WinEndPaint(Ps);
      End;
    WM_ERASEBACKGROUND : HelpProc := 0;
    WM_COMMAND : ModalDone := 1;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_ESC)) Then
        Begin
          ModalDone := 1;
          HelpProc := 1;
        End
        Else HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure HelpRun(Title : String);
Var W, H, B : LongInt;
Begin
  W := 600; H := 24 + HelpN * 16 + 40;
  ModalDone := 0;
  HelpFr := DlgFrame('MaHelp', Title, W, H, HelpCl);
  If HelpFr = 0 Then Exit;
  B := MkBtn(HelpCl, 'OK', W - 108, 8, 96, ID_OK, True);
  Dummy := WinInvalidateRect(HelpCl, 0, 1);
  ModalLoop(HelpFr, B);
  ModalEnd(HelpFr);
End;

Procedure HelpMain;
Begin
  HelpN := 0;
  HL('*Mariage - planifier toutes les '#130'tapes d''un mariage');
  HL('Le sommaire ('#133' gauche) m'#138'ne aux pages : tableau de bord, mari'#130's,');
  HL('c'#130'r'#130'monie, '#130'tapes (par p'#130'riode), faire-part, tenues, repas,');
  HL('invit'#130's, budget, prestataires, jour J, lune de miel, apr'#138's.');
  HL('');
  HL('*Clavier');
  HL('Haut, Bas, Pg. pr'#130'c., Pg. suiv., D'#130'but, Fin : parcourir la liste');
  HL('Gauche, Droite : page pr'#130'c'#130'dente ou suivante du sommaire');
  HL('Espace : statut suivant ('#130'tape, r'#130'ponse d''un invit'#130', tenue...)');
  HL('Entr'#130'e : fiche de l'''#130'l'#130'ment ; Inser : ajouter ; Suppr : supprimer');
  HL('Ret. arr. : page pr'#130'c'#130'dente ; Ctrl+F : rechercher ;');
  HL('Ctrl+S : enregistrer ; F1 : cette aide.');
  HL('');
  HL('*Souris');
  HL('Clic : choisir ; clic sur la pastille : statut suivant ;');
  HL('double-clic : ouvrir la fiche ; molette : faire d'#130'filer.');
  HL('');
  HL('*Pastilles');
  HL('grise : non commenc'#130'e, jaune : en cours, verte : compl'#130't'#130'e,');
  HL('blanche barr'#130'e : sans objet ; rouge avec ! : en retard.');
  HL('');
  HL('*Fichier');
  HL('Le plan est un fichier texte .MAR (MARIAGE.MAR par d'#130'faut) ;');
  HL('Fichier -> Exporter le plan '#130'crit tout le plan en texte lisible.');
  HelpRun('Utilisation de Mariage');
End;

Procedure HelpSteps;
Begin
  HelpN := 0;
  HL('*Les '#130'tapes d''un mariage');
  HL('La liste type compte plus de cent t'#131'ches, rang'#130'es en dix p'#130'riodes :');
  HL('12 mois et plus, 9 '#133' 12 mois, 6 '#133' 9 mois, 4 '#133' 6 mois, 2 '#133' 4 mois,');
  HL('1 '#133' 2 mois, 2 '#133' 4 semaines, la derni'#138're semaine, le jour J, apr'#138's.');
  HL('');
  HL('Chaque '#130'tape a une cat'#130'gorie (c'#130'r'#130'monie, r'#130'ception, tenues...),');
  HL('une '#130'ch'#130'ance calcul'#130'e '#133' partir de la date du mariage (modifiable');
  HL('dans la fiche), une note et un statut : non commenc'#130'e, en cours,');
  HL('compl'#130't'#130'e ou sans objet. Une '#130'tape non compl'#130't'#130'e dont l'''#130'ch'#130'ance');
  HL('est pass'#130'e est en retard (en rouge).');
  HL('');
  HL('Le type de c'#130'r'#130'monie (religieuse, civile, la'#139'que, civile et');
  HL('religieuse) ajoute ou retire les '#130'tapes qui lui sont propres :');
  HL('bans et pr'#130'paration au mariage, c'#130'l'#130'brant d'#130'sign'#130', r'#130'daction de');
  HL('la c'#130'r'#130'monie la'#139'que...');
  HL('');
  HL('La barre d''outils de la page '#144'tapes filtre la liste (statut, en');
  HL('retard, cat'#130'gorie) et cherche un mot dans les titres et les notes.');
  HL('Menu '#144'tape : statut, '#130'tape pr'#130'c'#130'dente ou suivante, nouvelle '#130'tape.');
  HelpRun('Les '#130'tapes du mariage');
End;

Procedure About;
Begin
  FormBegin('A propos de Mariage', '');
  FAbout := 1;
  FIntro[0] := 'Mariage - planification d''un mariage';
  FIntro[1] := 'OS2-Zero, 2026 - Sylvain Maltais';
  FIntro[2] := 'www.gladir.com/os2-0';
  FIntro[3] := #144'tapes, faire-part, invit'#130's, budget...';
  FIntroN := 4;
  Dummy := FormRun;
End;

{ ==================================================================== }
{ Texte de la page (presse-papiers, Enregistrer la page)                }
{ ==================================================================== }

Procedure PageText;
Var I : LongInt; S : String;
Begin
  RepLen := 0;
  RAdd(PTitle);
  If PSub <> '' Then RAdd(PSub);
  RAdd('');
  For I := 0 To NL - 1 Do
  Begin
    S := LTxt[I];
    Case LKind[I] Of
      K_CARD : FpText(FpKind);
      K_COUNT : RAdd('  ' + DaysText);
      K_HEAD, K_SUB :
        Begin
          RAdd('');
          RAdd(S);
        End;
      K_CHECK : If LBul[I] <> 0 Then RAdd('  [x] ' + S) Else RAdd('  [ ] ' + S);
      K_ITEM, K_STAT :
        Begin
          Case LBul[I] Of
            PS_DONE : RAdd('  [x] ' + S);
            PS_DOING : RAdd('  [~] ' + S);
            PS_TODO, PS_LATE : RAdd('  [ ] ' + S);
            PS_NA, PS_NO : RAdd('  [-] ' + S);
          Else RAdd('      ' + S);
          End;
        End;
      K_BAR, K_LINK, K_NOTE, K_COLS, K_TOTAL, K_TEXT : RAdd('  ' + S);
      K_BLANK : ;
    End;
  End;
End;

Procedure CopyPage;
Begin
  PageText;
  RepBuf[RepLen] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@RepBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Function HasExt(P : String) : Boolean;
Var K : LongInt;
Begin
  HasExt := False;
  For K := Length(P) DownTo 1 Do
  Begin
    If P[K] = '\' Then Exit;
    If P[K] = '.' Then
    Begin
      HasExt := True;
      Exit;
    End;
  End;
End;

Procedure AfterFile;
Begin
  SetTitle;
  SelArg := 0; Top := 0; NHist := 0;
  GoPage(Page, PArg, False);
End;

Function DoSave : Boolean;
Var Rc : LongInt; Old : String;
Begin
  DoSave := False;
  If FilePath = '' Then FilePath := ExeDir + 'MARIAGE.MAR';
  Old := FilePath;
  Rc := SavePlan;
  If Rc <> 0 Then
  Begin
    ShowMsg('Impossible d''enregistrer ' + FilePath + ' (erreur ' + IStr(Rc) + ').', 'Enregistrer',
            MB_OK Or MB_ERROR);
    Exit;
  End;
  SetTitle;
  RedrawStatus;
  If UpStr(Old) <> UpStr(FilePath) Then
    ShowMsg('Le disque ' + Copy(Old, 1, 2) + ' refuse l'''#130'criture : le plan est enregistr'#130' dans ' + FilePath + '.',
            'Enregistrer', MB_OK Or MB_INFORMATION);
  DoSave := True;
End;

Function DoSaveAs : Boolean;
Var P : String;
Begin
  DoSaveAs := False;
  P := FilePath;
  If P = '' Then P := DefDir + 'MARIAGE.MAR';
  If Not FileBox('Enregistrer le plan sous', 'MAR', True, P) Then Exit;
  If Not HasExt(P) Then P := P + '.MAR';
  FilePath := P;
  DoSaveAs := DoSave;
End;

{ vrai si on peut continuer (plan enregistre ou abandonne) }
Function ConfirmSave : Boolean;
Var R : LongInt;
Begin
  ConfirmSave := True;
  If Dirty = 0 Then Exit;
  Inc(InModal);
  R := WinMessageBox(HWND_DESKTOP, Frame, Z('Le plan a '#130't'#130' modifi'#130'. Voulez-vous enregistrer les modifications ?'),
                     Z2('Mariage'), 0, MB_YESNOCANCEL Or MB_QUERY Or MB_MOVEABLE);
  Dec(InModal);
  If R = MBID_YES Then ConfirmSave := DoSave
  Else If R = MBID_NO Then ConfirmSave := True
  Else ConfirmSave := False;
End;

Procedure DoOpen;
Var P : String; Rc : LongInt;
Begin
  If Not ConfirmSave Then Exit;
  P := FilePath;
  If P = '' Then P := DefDir + '*.MAR';
  If Not FileBox('Ouvrir un plan de mariage', 'MAR', False, P) Then Exit;
  Rc := LoadPlan(P);
  If Rc <> 0 Then
  Begin
    ShowMsg('Impossible de lire ' + P + ' (erreur ' + IStr(Rc) + ').', 'Ouvrir', MB_OK Or MB_ERROR);
    Exit;
  End;
  AfterFile;
End;

Procedure WriteText(Title, Name : String);
Var P : String; Rc : LongInt;
Begin
  P := DefDir + Name;
  If Not FileBox(Title, 'TXT', True, P) Then Exit;
  If Not HasExt(P) Then P := P + '.TXT';
  Rc := WriteFile(P, LongInt(@RepBuf), RepLen);
  If Rc <> 0 Then ShowMsg('Impossible d'''#130'crire ' + P + ' (erreur ' + IStr(Rc) + ').', Title, MB_OK Or MB_ERROR)
  Else ShowMsg(P + ' : ' + IStr(RepLen) + ' octets '#130'crits.', Title, MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure EditAction(K : LongInt);
Var Ok : Boolean;
Begin
  Ok := False;
  Case K Of
    0, 1 : Ok := EditPerson(K);
    2 : Ok := EditWedding;
    3 : Ok := EditTem;
    4 : Ok := EditCer;
    5 : Ok := EditOrder;
    6 : Ok := EditMus;
    7 : Ok := EditSalle;
    8 : Ok := EditMenu;
    9 : Ok := EditHours;
    10 : Ok := EditHoney;
  End;
  If Ok Then Changed;
End;

Procedure DoAction(A : LongInt);
Var Pg, Ar, K : LongInt;
Begin
  If A >= A_NAV Then
  Begin
    Pg := (A - A_NAV) Div 1000; Ar := (A - A_NAV) Mod 1000;
    If Pg = P_STEPS Then Ar := -1;
    GoPage(Pg, Ar, True);
  End
  Else If A >= A_GFILT Then
  Begin
    K := A - A_GFILT;
    If K >= 100 Then
    Begin
      StFilt := K - 100; StCat := -1; StFind := '';
      GoPage(P_STEPS, -1, True);
    End
    Else
    Begin
      GFilt := K; GFind := '';
      GoPage(P_GUESTS, 0, True);
    End;
  End
  Else If A >= A_EDIT Then EditAction(A - A_EDIT)
  Else If A >= A_HDOC Then
  Begin
    LmOk := LmOk Xor (1 Shl (A - A_HDOC));
    Dirty := 1;
    Rebuild;
  End
  Else If A >= A_DOC Then
  Begin
    DocOk := DocOk Xor (1 Shl (A - A_DOC));
    Dirty := 1;
    Rebuild;
  End;
End;

Function SelKind : LongInt;
Begin
  If SelValid Then SelKind := SelArg Div 10000 Else SelKind := 0;
End;

Procedure EditSel;
Var I : LongInt; Ok : Boolean;
Begin
  I := SelArg Mod 10000;
  Ok := False;
  Case SelKind Of
    1 : Ok := EditStep(I);
    2 : Ok := EditGuest(I);
    3 : Ok := EditExp(I);
    4 : Ok := EditVend(I);
    5 : Ok := EditDress(I);
  End;
  If Ok Then Changed;
End;

{ statut suivant de l'element choisi }
Procedure CycleSel;
Var I : LongInt;
Begin
  I := SelArg Mod 10000;
  Case SelKind Of
    1 : If (StStat[I] = ST_DONE) Or (StStat[I] = ST_NA) Then StStat[I] := ST_TODO Else Inc(StStat[I]);
    2 : GRep[I] := (GRep[I] + 1) Mod 3;
    4 : VStat[I] := (VStat[I] + 1) Mod 3;
    5 : DStat[I] := (DStat[I] + 1) Mod 3;
  Else Exit;
  End;
  Changed;
End;

Procedure SetStepStat(St : LongInt);
Begin
  If SelKind <> 1 Then
  Begin
    ShowMsg('Choisissez d''abord une '#130'tape dans la liste.', #144'tape', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  StStat[SelArg Mod 10000] := St;
  Changed;
End;

Procedure AddNew;
Var Ok : Boolean;
Begin
  Ok := False;
  Case Page Of
    P_STEPS, P_DASH : Ok := EditStep(-1);
    P_GUESTS, P_MEAL : Ok := EditGuest(-1);
    P_BUDGET : Ok := EditExp(-1);
    P_VEND : Ok := EditVend(-1);
    P_DRESS : Ok := EditDress(-1);
  Else Exit;
  End;
  If Ok Then
  Begin
    If Page = P_STEPS Then
    Begin
      StFilt := 0; StCat := -1; StFind := '';
      If (PArg >= 0) And (PArg < NPER) And (PArg <> StPer[SelArg Mod 10000]) Then PArg := -1;
    End;
    If Page = P_GUESTS Then
    Begin
      GFilt := 0; GFind := '';
    End;
    Changed;
  End;
End;

Procedure DelSel;
Var K, I, N : LongInt; S : String;
Begin
  K := SelKind;
  If K = 0 Then Exit;
  I := SelArg Mod 10000;
  Case K Of
    1 : S := 'l'''#130'tape '#174' ' + StTit[I] + ' '#175;
    2 : S := 'l''invit'#130' '#174' ' + GNom[I] + ' '#175;
    3 : S := 'la d'#130'pense '#174' ' + ELib[I] + ' '#175;
    4 : S := 'le prestataire '#174' ' + VNom[I] + ' '#175;
  Else S := 'la tenue '#174' ' + DArt[I] + ' '#175;
  End;
  If Not AskYes('Supprimer ' + S + ' ?', 'Supprimer') Then Exit;
  Case K Of
    1 : Begin DelStep(I); N := NSt; End;
    2 : Begin DelGuest(I); N := NG; End;
    3 : Begin DelExp(I); N := NE; End;
    4 : Begin DelVend(I); N := NV; End;
  Else Begin DelDress(I); N := NDr; End;
  End;
  If I >= N Then I := N - 1;
  If I >= 0 Then SelArg := K * 10000 + I Else SelArg := 0;
  Changed;
End;

{ page voisine dans le sommaire }
Procedure TreeStep(D : LongInt);
Var R, Cur : LongInt;
Begin
  Cur := -1;
  For R := 0 To NR - 1 Do
    If RowSelected(R) Then
    Begin
      Cur := R;
      Break;
    End;
  R := Cur + D;
  If (R < 0) Or (R >= NR) Then Exit;
  GoPage(RPage[R], RArg[R], True);
End;

Procedure FindFocus;
Begin
  If (Page <> P_STEPS) And (Page <> P_GUESTS) Then GoPage(P_STEPS, -1, True);
  Dummy := WinSetFocus(HWND_DESKTOP, EfFind);
  Dummy := WinSendMsg(EfFind, EM_SETSEL, $7FFF0000, 0);
End;

Procedure Quit;
Begin
  If InModal > 0 Then Exit;
  If ConfirmSave Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
End;

Procedure Command(Id : LongInt);
Var K : LongInt; S : String;
Begin
  If (Id >= CM_PAGE) And (Id < CM_PAGE + NPAGE) Then
  Begin
    K := Id - CM_PAGE;
    If K = P_STEPS Then GoPage(K, -1, True)
    Else If K = P_FP Then GoPage(K, FpKind, True)
    Else GoPage(K, 0, True);
    Exit;
  End;
  If (Id >= CM_ST) And (Id <= CM_ST + 3) Then
  Begin
    SetStepStat(Id - CM_ST);
    Exit;
  End;
  If (Id >= CM_FILT) And (Id <= CM_FILT + 5) Then
  Begin
    StFilt := Id - CM_FILT;
    If Page = P_STEPS Then
    Begin
      Top := 0;
      ShowStripCtl;
      CheckMenus;
      Rebuild;
    End
    Else GoPage(P_STEPS, -1, True);
    Exit;
  End;
  If (Id >= CM_COUPLE) And (Id <= CM_COUPLE + 3) Then
  Begin
    EditAction(Id - CM_COUPLE);
    Exit;
  End;
  Case Id Of
    CM_NEW :
      If ConfirmSave Then
      Begin
        NewPlan;
        FilePath := '';
        AfterFile;
      End;
    CM_OPEN : DoOpen;
    CM_SAMPLE :
      If ConfirmSave Then
      Begin
        SamplePlan;
        Dirty := 0;
        FilePath := ExeDir + 'EXEMPLE.MAR';
        AfterFile;
      End;
    CM_SAVE : Dummy := Ord(DoSave);
    CM_SAVEAS : Dummy := Ord(DoSaveAs);
    CM_EXPORT :
      Begin
        ExportPlan;
        WriteText('Exporter le plan', 'PLAN.TXT');
      End;
    CM_SAVEPAGE :
      Begin
        PageText;
        WriteText('Enregistrer la page', 'PAGE.TXT');
      End;
    CM_QUIT : Quit;
    CM_COPY : CopyPage;
    CM_FIND : FindFocus;
    CM_ADD : AddNew;
    CM_EDIT : EditSel;
    CM_DEL : DelSel;
    CM_BACK : GoBack;
    CM_OPENALL, CM_CLOSEALL :
      Begin
        For K := 0 To NPAGE - 1 Do
          If HasKids(K) Then SecOpen[K] := Ord(Id = CM_OPENALL);
        BuildTree;
        TreeShowSel;
        Redraw;
      End;
    CM_TREE :
      Begin
        ShowTree := 1 - ShowTree;
        BuildPage;
        EnsureVisible;
        ShowStripCtl;
        CheckMenus;
        Redraw;
      End;
    CM_STNEXT : CycleSel;
    CM_PREV : SelMove(-1);
    CM_NEXT : SelMove(1);
    CM_STADD :
      Begin
        If Page <> P_STEPS Then GoPage(P_STEPS, -1, True);
        AddNew;
      End;
    CM_STEDIT :
      If SelKind = 1 Then EditSel
      Else ShowMsg('Choisissez d''abord une '#130'tape dans la liste.', #144'tape', MB_OK Or MB_INFORMATION);
    CM_STDEL : If SelKind = 1 Then DelSel;
    CM_FP : GoPage(P_FP, FpKind, True);
    CM_FPTEXT : If EditFpText Then Changed;
    CM_FPRESET :
      Begin
        FpAuto[FpKind] := 1;
        Changed;
      End;
    CM_FPEXP :
      Begin
        RepLen := 0;
        RAdd(FpKName[FpKind] + ' - ' + CoupleNames + ' (mod'#138'le ' + ModName[FpModel] + ')');
        RAdd('');
        FpText(FpKind);
        S := 'FAIRPART.TXT';
        If FpKind = 1 Then S := 'RESERVEZ.TXT' Else If FpKind = 2 Then S := 'MERCI.TXT';
        WriteText('Exporter le faire-part', S);
      End;
    CM_TABLES : If EditTables Then
      Begin
        Changed;
        If (Page <> P_MEAL) Or (PArg <> 1) Then GoPage(P_MEAL, 1, True);
      End;
    CM_PLACE :
      Begin
        PlaceGuests;
        If (Page <> P_MEAL) Or (PArg <> 1) Then GoPage(P_MEAL, 1, True);
        Changed;
      End;
    CM_RECALC :
      If AskYes('Remettre toutes les '#130'ch'#130'ances des '#130'tapes '#133' la date calcul'#130'e '#133' partir de la date du mariage ?',
                #144'ch'#130'ances') Then
      Begin
        For K := 0 To NSt - 1 Do StEch[K] := 0;
        Changed;
      End;
    CM_CER, CM_ORDER, CM_CERMUS : EditAction(Id - CM_CER + 4);
    CM_SALLE : EditAction(7);
    CM_MENU : EditAction(8);
    CM_HOURS : EditAction(9);
    CM_HONEY : EditAction(10);
    CM_GSENT :
      If SelKind = 2 Then
      Begin
        K := SelArg Mod 10000;
        GEnv[K] := GEnv[K] Xor 2;
        Changed;
      End;
    CM_HELP : HelpMain;
    CM_STEPSHELP : HelpSteps;
    CM_ABOUT : About;
  End;
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Procedure Click(X, Yt : LongInt; Dbl : Boolean);
Var R, D, T2, I, K : LongInt;
Begin
  If InModal > 0 Then Exit;
  { sommaire }
  If (ShowTree <> 0) And (X < ListX2) Then
  Begin
    If (NR > TreeVis) And (X >= ListX2 - 1 - SBW) Then
    Begin
      D := ClickSB(Yt, 8, CYt2 - 1, NR, TreeVis, TreeTop);
      If D <> 0 Then
      Begin
        TreeTop := MaxI(0, MinI(NR - TreeVis, TreeTop + D));
        InvalT(0, 0, ListX2 + 1, CYt2 + 1);
      End;
      Exit;
    End;
    If Yt < 10 Then Exit;
    R := TreeTop + (Yt - 10) Div ROWH;
    If (R >= NR) Or (R >= TreeTop + TreeVis) Then Exit;
    If (RKind[R] = 0) And HasKids(RSec[R]) And ((X < 21) Or Dbl) Then
    Begin
      SecOpen[RSec[R]] := 1 - SecOpen[RSec[R]];
      BuildTree;
      InvalT(0, 0, ListX2 + 1, CYt2 + 1);
      If X < 21 Then Exit;
    End;
    GoPage(RPage[R], RArg[R], True);
    Exit;
  End;
  If (X < BoxX1) Or (Yt < CYt1) Or (Yt > CYt2) Then Exit;
  { barre de defilement }
  If X >= SbX1 Then
  Begin
    If DetRows > 0 Then T2 := DetYt Else T2 := CYt2 - 1;
    If Yt < T2 Then
    Begin
      D := ClickSB(Yt, CYt1 + 2, T2, NL, ListRows, Top);
      If D <> 0 Then Scroll(D);
      Exit;
    End;
  End;
  { fiche au bas de la liste }
  If (DetRows > 0) And (Yt >= DetYt) Then
  Begin
    If Dbl Then EditSel;
    Exit;
  End;
  If Yt < CYt1 + 4 Then Exit;
  R := (Yt - CYt1 - 4) Div ROWH;
  If R >= ListRows Then Exit;
  I := Top + R;
  If I >= NL Then Exit;
  K := LKind[I];
  Case K Of
    K_ITEM :
      Begin
        If SelArg <> LArg[I] Then
        Begin
          SelArg := LArg[I];
          RedrawContent;
        End;
        If Dbl Then EditSel
        Else If (X >= X0 - 2) And (X < X0 + 14) And (LBul[I] <> PS_NONE) Then CycleSel;
      End;
    K_LINK :
      If X < X0 + 16 + Length(LTxt[I]) * 8 Then DoAction(LArg[I]);
    K_CHECK :
      If Not Dbl Then DoAction(LArg[I]);
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure CtlChanged(Id, Code : LongInt);
Var S : LongInt;
Begin
  If InFill > 0 Then Exit;
  If (Id = ID_FIND) And (Code = EN_CHANGE) Then
  Begin
    If Page = P_STEPS Then StFind := CtlText(EfFind)
    Else If Page = P_GUESTS Then GFind := CtlText(EfFind)
    Else Exit;
    Top := 0;
    Rebuild;
    Exit;
  End;
  { 1 et 5 : liste ; 3 : CBN_LBSELECT d'un champ combine }
  If ((Id <> ID_CBA) And (Id <> ID_CBB)) Or ((Code <> LN_SELECT) And (Code <> LN_ENTER) And (Code <> 3)) Then Exit;
  If Id = ID_CBA Then S := LbSel(CbA) Else S := LbSel(CbB);
  If S < 0 Then Exit;
  If Id = ID_CBA Then
    Case Page Of
      P_STEPS : If StFilt = S Then Exit Else StFilt := S;
      P_GUESTS : If GFilt = S Then Exit Else GFilt := S;
      P_FP : If FpKind = S Then Exit Else FpKind := S;
    Else Exit;
    End
  Else
    Case Page Of
      P_STEPS : If StCat = S - 1 Then Exit Else StCat := S - 1;
      P_GUESTS : If GSort = S Then Exit Else GSort := S;
      P_FP :
        If FpModel = S Then Exit
        Else
        Begin
          FpModel := S;
          Dirty := 1;
        End;
    Else Exit;
    End;
  Top := 0;
  BuildTree;
  BuildPage;
  AutoSel;
  EnsureVisible;
  CheckMenus;
  Redraw;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Cc, K, Ct : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        Client := H;
        For K := 0 To NBTN - 1 Do
        Begin
          Btn[K] := WinCreateWindow(H, WC_BUTTON, Z('?'), WS_TABSTOP Or BS_PUSHBUTTON, 0, 0, 80, 22, H,
                                    HWND_TOP, ID_BTN + K, 0, 0);
          BtnCmd[K] := 0;
        End;
        CbA := WinCreateWindow(H, WC_COMBOBOX, 0, WS_TABSTOP Or CBS_DROPDOWNLIST, 0, 0, 120, 22, H, HWND_TOP,
                               ID_CBA, 0, 0);
        CbB := WinCreateWindow(H, WC_COMBOBOX, 0, WS_TABSTOP Or CBS_DROPDOWNLIST, 0, 0, 120, 22, H, HWND_TOP,
                               ID_CBB, 0, 0);
        EfFind := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 0, 0, 100, 20, H,
                                  HWND_TOP, ID_FIND, 0, 0);
        Dummy := WinSendMsg(EfFind, EM_SETTEXTLIMIT, 40, 0);
      End;
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Rc[2] <> CW) Or (Rc[3] <> CH) Then
        Begin
          CW := Rc[2]; CH := Rc[3];
          BuildTree;
          BuildPage;
          EnsureVisible;
          ShowStripCtl;
          Redraw;
        End;
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 1;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        If InModal = 0 Then
        Begin
          Dummy := WinSetFocus(HWND_DESKTOP, Client);
          Click(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Msg = WM_BUTTON1DBLCLK);
        End;
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If (K >= ID_BTN) And (K < ID_BTN + NBTN) Then K := BtnCmd[K - ID_BTN];
        If (InModal = 0) And (K <> 0) Then
        Begin
          Command(K);
          If (InModal = 0) And (WinQueryFocus(HWND_DESKTOP) <> EfFind) Then
            Dummy := WinSetFocus(HWND_DESKTOP, Client);
        End;
      End;
    WM_CONTROL :
      Begin
        CtlChanged(Lo16(Mp1), Hi16(Mp1));
      End;
    WM_VSCROLL :
      Begin
        If Hi16(Mp2) = SB_LINEUP Then Scroll(-3)
        Else If Hi16(Mp2) = SB_LINEDOWN Then Scroll(3);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Cc := Lo16(Mp2); Vk := Hi16(Mp2);
        Ct := Fl And KC_CTRL;
        If ((Fl And KC_KEYUP) <> 0) Or (InModal > 0) Then
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Ct <> 0) And ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('f')) Or (Cc = Ord('F')) Or (Cc = 6)) Then
        Begin
          Command(CM_FIND);
          MainProc := 1;
        End
        Else If (Ct <> 0) And ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('s')) Or (Cc = Ord('S')) Or (Cc = 19)) Then
        Begin
          Command(CM_SAVE);
          MainProc := 1;
        End
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          MainProc := 1;
          Case Vk Of
            VK_UP : SelMove(-1);
            VK_DOWN : SelMove(1);
            VK_PAGEUP : SelMove(-(ListRows - 1));
            VK_PAGEDOWN : SelMove(ListRows - 1);
            VK_HOME : If HasItems Then SelMove(-100000) Else Scroll(-100000);
            VK_END : If HasItems Then SelMove(100000) Else Scroll(100000);
            VK_LEFT : TreeStep(-1);
            VK_RIGHT : TreeStep(1);
            VK_SPACE : CycleSel;
            VK_ENTER, VK_NEWLINE : EditSel;
            VK_INSERT : AddNew;
            VK_DELETE : DelSel;
            VK_BACKSPACE : GoBack;
            VK_F1 : Command(CM_HELP);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End;
        End
        Else If ((Fl And KC_CHAR) <> 0) And (Cc = 32) Then
        Begin
          CycleSel;
          MainProc := 1;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menu (gabarit MENUTEMPLATE)                                           }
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

Function MSubBegin : LongInt;
Begin
  MSubBegin := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MSubEnd(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := 0;
End;

Var
  MCount : LongInt;

Procedure MAdd(Style, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(0); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
  Inc(MCount);
End;

Procedure MSep;
Begin
  MAdd(MIS_SEPARATOR, 0, '');
End;

Procedure BuildMenu;
Var H0, H1, K, N0 : LongInt;
Begin
  MenuLen := 0;
  H0 := MSubBegin;
  N0 := 0;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 90, '~Fichier'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_NEW, '~Nouveau plan');
  MAdd(MIS_TEXT, CM_OPEN, '~Ouvrir...');
  MAdd(MIS_TEXT, CM_SAMPLE, 'Plan d''~exemple');
  MSep;
  MAdd(MIS_TEXT, CM_SAVE, '~Enregistrer' + Chr(9) + 'Ctrl+S');
  MAdd(MIS_TEXT, CM_SAVEAS, 'Enregistrer ~sous...');
  MSep;
  MAdd(MIS_TEXT, CM_EXPORT, 'E~xporter le plan...');
  MAdd(MIS_TEXT, CM_SAVEPAGE, 'Enregistrer la ~page...');
  MSep;
  MAdd(MIS_TEXT, CM_QUIT, '~Quitter');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 91, #144'~dition'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_COPY, '~Copier la page');
  MAdd(MIS_TEXT, CM_FIND, '~Rechercher' + Chr(9) + 'Ctrl+F');
  MSep;
  MAdd(MIS_TEXT, CM_ADD, '~Ajouter...' + Chr(9) + 'Inser');
  MAdd(MIS_TEXT, CM_EDIT, '~Modifier...' + Chr(9) + 'Entr'#130'e');
  MAdd(MIS_TEXT, CM_DEL, '~Supprimer' + Chr(9) + 'Suppr');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 92, '~Affichage'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_PAGE + P_DASH, '~Tableau de bord');
  MAdd(MIS_TEXT, CM_PAGE + P_COUPLE, 'Les ~mari'#130's');
  MAdd(MIS_TEXT, CM_PAGE + P_CER, '~C'#130'r'#130'monie');
  MAdd(MIS_TEXT, CM_PAGE + P_STEPS, #144'~tapes');
  MAdd(MIS_TEXT, CM_PAGE + P_FP, '~Faire-part');
  MAdd(MIS_TEXT, CM_PAGE + P_DRESS, 'Te~nues');
  MAdd(MIS_TEXT, CM_PAGE + P_MEAL, '~Repas et r'#130'ception');
  MAdd(MIS_TEXT, CM_PAGE + P_GUESTS, '~Invit'#130's');
  MAdd(MIS_TEXT, CM_PAGE + P_BUDGET, '~Budget');
  MAdd(MIS_TEXT, CM_PAGE + P_VEND, '~Prestataires');
  MAdd(MIS_TEXT, CM_PAGE + P_DAY, '~Jour J');
  MAdd(MIS_TEXT, CM_PAGE + P_HONEY, '~Lune de miel');
  MAdd(MIS_TEXT, CM_PAGE + P_AFTER, 'Apr~'#138's le mariage');
  MSep;
  MAdd(MIS_TEXT, CM_BACK, 'Page ~pr'#130'c'#130'dente' + Chr(9) + 'Ret. arr.');
  MAdd(MIS_TEXT, CM_OPENALL, 'Tout ~d'#130'plier');
  MAdd(MIS_TEXT, CM_CLOSEALL, 'Tout ~replier');
  MAdd(MIS_TEXT, CM_TREE, '~Sommaire');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 93, #144'~tape'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_ST + 0, '~Non commenc'#130'e');
  MAdd(MIS_TEXT, CM_ST + 1, '~En cours');
  MAdd(MIS_TEXT, CM_ST + 2, '~Compl'#130't'#130'e');
  MAdd(MIS_TEXT, CM_ST + 3, 'Sans ~objet');
  MAdd(MIS_TEXT, CM_STNEXT, 'Statut ~suivant' + Chr(9) + 'Espace');
  MSep;
  MAdd(MIS_TEXT, CM_PREV, #144'tape ~pr'#130'c'#130'dente' + Chr(9) + 'Haut');
  MAdd(MIS_TEXT, CM_NEXT, #144'tape s~uivante' + Chr(9) + 'Bas');
  MSep;
  MAdd(MIS_TEXT, CM_STADD, 'Nou~velle '#130'tape...');
  MAdd(MIS_TEXT, CM_STEDIT, '~Fiche de l'''#130'tape...' + Chr(9) + 'Entr'#130'e');
  MAdd(MIS_TEXT, CM_STDEL, 'Supp~rimer l'''#130'tape');
  MSep;
  For K := 0 To 5 Do MAdd(MIS_TEXT, CM_FILT + K, 'Afficher : ' + FiltName[K]);
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 94, '~Outils'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_FP, '~Faire-part');
  MAdd(MIS_TEXT, CM_FPTEXT, 'Te~xte du faire-part...');
  MAdd(MIS_TEXT, CM_FPRESET, '~Recomposer le texte');
  MAdd(MIS_TEXT, CM_FPEXP, '~Exporter le faire-part...');
  MSep;
  MAdd(MIS_TEXT, CM_SALLE, '~Salle et traiteur...');
  MAdd(MIS_TEXT, CM_MENU, '~Menu de la r'#130'ception...');
  MAdd(MIS_TEXT, CM_TABLES, 'Plan de ~tables...');
  MAdd(MIS_TEXT, CM_PLACE, '~Placer les invit'#130's');
  MSep;
  MAdd(MIS_TEXT, CM_CER, 'Type de ~c'#130'r'#130'monie...');
  MAdd(MIS_TEXT, CM_RECALC, 'Recalculer les '#130'~ch'#130'ances');
  MAdd(MIS_TEXT, CM_HOURS, 'Horaire du ~jour J...');
  MAdd(MIS_TEXT, CM_HONEY, '~Lune de miel...');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 95, 'A~ide'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_HELP, '~Utilisation' + Chr(9) + 'F1');
  MAdd(MIS_TEXT, CM_STEPSHELP, 'Les ~'#130'tapes du mariage');
  MSep;
  MAdd(MIS_TEXT, CM_ABOUT, 'A ~propos de Mariage');
  MSubEnd(H1, MCount);
  MSubEnd(H0, N0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Var
  TTot, TOk : LongInt;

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

Procedure TCheck(Ok : Boolean; S : String);
Begin
  Inc(TTot);
  If Ok Then
  Begin
    Inc(TOk);
    Log('MARIAGE : OK     ' + S);
  End
  Else Log('MARIAGE : ECHEC  ' + S);
End;

Procedure RunTests;
Var D, Y, M, J, I, A, B, C, N, P, Len, Rc, T, Dn, G, O, NA, L : LongInt; S, Path : String; Same : Boolean;
Begin
  TTot := 0; TOk := 0;
  Log('MARIAGE : essais (aujourd''hui ' + DStr(Today) + ')');
  { dates }
  D := DayNum(2027, 6, 19);
  FromDay(D, Y, M, J);
  TCheck((DayNum(1970, 1, 1) = 0) And (Y = 2027) And (M = 6) And (J = 19), 'numero de jour 2027-06-19 = ' + IStr(D));
  TCheck(WeekDay(D) = 6, 'jour de la semaine : ' + DayName[WeekDay(D)]);
  S := DLong(D);
  TCheck(S = 'samedi 19 juin 2027', 'date longue : ' + S);
  TCheck(ParseDate('19/06/2027', A) And ParseDate('2027-06-19', B) And (A = D) And (B = D), 'lecture des dates');
  TCheck(Not ParseDate('31/02/2027', A), 'date invalide refusee (31/02/2027)');
  S := DateLettres(D);
  TCheck(S = 'samedi dix-neuf juin deux mille vingt-sept', 'date en lettres : ' + S);
  S := DateLettres(DayNum(2027, 5, 1));
  TCheck(S = 'samedi premier mai deux mille vingt-sept', 'date en lettres : ' + S);
  S := HeureLettres(15 * 60 + 30);
  TCheck(S = 'quinze heures trente', 'heure en lettres : ' + S);
  S := NumFr(71) + ', ' + NumFr(80) + ', ' + NumFr(1999);
  TCheck(S = 'soixante et onze, quatre-vingts, mille neuf cent quatre-vingt-dix-neuf', 'nombres : ' + S);
  { argent }
  S := Money(123456789);
  TCheck(S = '1 234 567,89 $', 'montant : ' + S);
  TCheck(ParseMoney('1 234,5', A) And (A = 123450) And ParseMoney('35000', B) And (B = 3500000),
         'lecture des montants (' + IStr(A) + ', ' + IStr(B) + ' cents)');
  TCheck((Pct(1, 3) = 33) And (Pct(5, 0) = 0) And (Pct(7, 7) = 100), 'pourcentages');
  { plan d'exemple }
  SamplePlan;
  TCheck(WDate = D, 'plan d''exemple : mariage le ' + DStr(WDate) + ' a ' + TStr(WTime));
  N := -1;
  For I := 0 To NSt - 1 Do
    If (N < 0) And (StPer[I] = 0) And (StEch[I] = 0) Then N := I;
  TCheck((N >= 0) And (StDue(N) = DayNum(2026, 6, 19)), 'echeance d''une etape a 12 mois : ' + DStr(StDue(N)));
  N := -1;
  For I := 0 To NSt - 1 Do
    If (N < 0) And (StPer[I] = 7) And (StEch[I] = 0) Then N := I;
  TCheck((N >= 0) And (StDue(N) = DayNum(2027, 6, 17)), 'echeance d''une etape de la derniere semaine : ' +
         DStr(StDue(N)));
  StCount(-1, T, Dn, G, O, NA, L);
  TCheck((T = Dn + G + O) And (Progress = Pct(Dn, T)), 'progression : ' + IStr(Dn) + '/' + IStr(T) + ' = ' +
         IStr(Progress) + ' %, ' + IStr(G) + ' en cours, ' + IStr(L) + ' en retard');
  A := 0; B := 0; C := 0;
  For I := 0 To NE - 1 Do
  Begin
    A := A + EPrev[I]; B := B + EReel[I]; C := C + EVers[I];
  End;
  BTotals(P, Y, M);
  TCheck((P = A) And (Y = B) And (M = C), 'budget : prevu ' + IStr(P) + ', reel ' + IStr(Y) + ', verse ' + IStr(M) +
         ' cents');
  GCount(P, A, B, C, Y, M);
  TCheck((NG > 0) And (P = A + B + C), 'invites : ' + IStr(NG) + ' invitations, ' + IStr(P) + ' personnes, ' +
         IStr(A) + ' confirmees');
  ComposeFp(0);
  Same := False;
  For I := 0 To FpN[0] - 1 Do
    If Pos('dix-neuf juin', FpLn[I]) > 0 Then Same := True;
  TCheck(Same, 'faire-part : ' + IStr(FpN[0]) + ' lignes, date en lettres');
  { ecriture puis relecture }
  BuildFile;
  Len := BufLen;
  Move(Buf, RepBuf, Len);
  Path := ExeDir + 'MARTEST.MAR';
  Rc := WriteFile(Path, LongInt(@Buf), Len);
  If Rc <> 0 Then
  Begin
    Path := 'D:\MARTEST.MAR';
    Rc := WriteFile(Path, LongInt(@Buf), Len);
  End;
  TCheck(Rc = 0, 'ecriture de ' + Path + ' (' + IStr(Len) + ' octets)');
  A := NSt; B := NG; C := NE;
  NewPlan;
  Rc := ReadFile(Path);
  TCheck((Rc = 0) And (BufLen = Len), 'relecture (' + IStr(BufLen) + ' octets)');
  ParseFile;
  TCheck((NSt = A) And (NG = B) And (NE = C) And (WDate = D), 'plan relu : ' + IStr(NSt) + ' etapes, ' + IStr(NG) +
         ' invites, ' + IStr(NE) + ' depenses');
  BuildFile;
  Dummy := DosDelete(Z(Path));
  Same := BufLen = Len;
  If Same Then
    For I := 0 To Len - 1 Do
      If Buf[I] <> RepBuf[I] Then
      Begin
        Same := False;
        Break;
      End;
  If Not Same Then
  Begin
    N := 0;
    While (N < Len) And (N < BufLen) And (Buf[N] = RepBuf[N]) Do Inc(N);
    While (N > 0) And (RepBuf[N - 1] <> 10) Do Dec(N);
    S := ''; Path := '';
    For I := N To MinI(Len, N + 70) - 1 Do If RepBuf[I] >= 32 Then S := S + Chr(RepBuf[I]) Else S := S + '|';
    For I := N To MinI(BufLen, N + 70) - 1 Do If Buf[I] >= 32 Then Path := Path + Chr(Buf[I]) Else Path := Path + '|';
    Log('MARIAGE : avant  ' + S);
    Log('MARIAGE : apres  ' + Path);
  End;
  TCheck(Same, 'fichier reecrit identique (' + IStr(BufLen) + ' octets)');
  Log('MARIAGE : ' + IStr(TOk) + '/' + IStr(TTot) + ' essais reussis');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  FrFl, Sw, Sh, Ww, Wh, K, D, Mp, StartPage, Rc : LongInt;
  Arg, FArg : String;
  Sample : Boolean;

BEGIN
  Page := P_DASH; PArg := 0; Top := 0; NL := 0; SelArg := 0; ShowTree := 1; ShowNA := 0; NHist := 0;
  TreeTop := 0; NR := 0; MenuHw := 0; Client := 0; Frame := 0; CW := 624; CH := 420; InModal := 0;
  StFilt := 0; StCat := -1; GFilt := 0; GSort := 0; FpKind := 0; StFind := ''; GFind := '';
  CbA := 0; CbB := 0; EfFind := 0; CbAKind := -1; CbBKind := -1; InFill := 0; LastDir := ''; LoadMsg := '';
  StripLabX := 0; StripInfo := ''; StripInfoX := 0; ClipOn := 0; SortTrack := -1;
  For K := 0 To NPAGE - 1 Do SecOpen[K] := 0;
  SecOpen[P_STEPS] := 1;
  TestMode := False; Sample := False; StartPage := P_DASH; FArg := '';
  For K := 1 To ParamCount Do
  Begin
    Arg := ParamStr(K);
    If UpStr(Arg) = '/TEST' Then TestMode := True
    Else If UpStr(Arg) = '/EXEMPLE' Then Sample := True
    Else If (UpStr(Copy(Arg, 1, 6)) = '/PAGE:') And (Length(Arg) >= 7) Then
    Begin
      D := 0;
      For Mp := 7 To Length(Arg) Do
        If (Arg[Mp] >= '0') And (Arg[Mp] <= '9') Then D := D * 10 + Ord(Arg[Mp]) - 48;
      If D < NPAGE Then StartPage := D;
    End
    Else If (Arg <> '') And (Arg[1] <> '/') Then FArg := Arg;
  End;
  ExeDir := ParamStr(0);
  K := Length(ExeDir);
  While (K > 0) And (ExeDir[K] <> '\') Do Dec(K);
  ExeDir := Copy(ExeDir, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  DefDir := 'C:\';
  D := 0; Mp := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Mp));
  If (KDisk(12, 0, 0) = 2) And Bit(Mp, 3) Then DefDir := 'D:\';
  LastDir := DefDir;
  InitNorm;
  InitToday;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  { le plan }
  NewPlan;
  If Sample Then
  Begin
    SamplePlan;
    Dirty := 0;
    FilePath := ExeDir + 'EXEMPLE.MAR';
  End
  Else If FArg <> '' Then
  Begin
    If (Pos('\', FArg) = 0) And (Pos(':', FArg) = 0) Then FArg := ExeDir + FArg;
    If Not HasExt(FArg) Then FArg := FArg + '.MAR';
    Rc := LoadPlan(FArg);
    If Rc <> 0 Then
    Begin
      LoadMsg := 'Impossible de lire ' + FArg + ' : un nouveau plan est ouvert sous ce nom.';
      FilePath := FArg;
    End;
  End
  Else
  Begin
    FilePath := ExeDir + 'MARIAGE.MAR';
    If LoadPlan(FilePath) <> 0 Then
      If LoadPlan('D:\MARIAGE.MAR') <> 0 Then FilePath := ExeDir + 'MARIAGE.MAR';
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('MARIAGE'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MaForm'), LongInt(@FormProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MaList'), LongInt(@ListProcE), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MaFile'), LongInt(@FbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('MaHelp'), LongInt(@HelpProc), 0, 0);
  FrFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FrFl), Z('MARIAGE'), Z2('Mariage'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  SetTitle;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Ww := MinI(Sw, 636); Wh := MinI(Sh, 472);
  If Sw >= 800 Then Ww := 700;
  If Sh >= 600 Then Wh := 540;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Ww) Div 2), MaxI(0, (Sh - Wh) Div 2), Ww, Wh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  If StartPage = P_STEPS Then GoPage(StartPage, -1, False)
  Else If StartPage = P_FP Then GoPage(StartPage, 0, False)
  Else GoPage(StartPage, 0, False);
  If LoadMsg <> '' Then ShowMsg(LoadMsg, 'Mariage', MB_OK Or MB_WARNING);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
