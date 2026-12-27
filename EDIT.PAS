{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (Pasdows95), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: EDIT - editeur de texte plein ecran en mode texte, a la
                maniere de l'editeur de MS-DOS : portage d'EDIT.PAS du
                depot Pasdows95 pour OS2-Zero (session plein ecran ou
                fenetre OS/2).
}

(* Compilation : OS2PC EDIT.PAS EDIT.EXE

  Origine : EDIT.PAS du depot Pasdows95 de l'auteur
  (https://github.com/gladir/Pasdows95, dossier DOS ; meme programme que
  EDIT.PAS du depot CORAIL), un clone de l'editeur de MS-DOS ecrit pour
  Turbo Pascal et Free Pascal avec l'unite Crt. Ce portage garde son
  apparence et ses menus :

    - ligne 1 : barre de menus grise Fichier, Edition, Recherche, Vue,
      Options, Aide (titres a partir de la colonne 4, menu ouvert en
      blanc sur noir) ;
    - ligne 2 : cadre du haut, nom du fichier au centre (SANSNOM1 pour
      un nouveau texte), etoile en colonne 3 quand le texte est modifie ;
    - lignes 3 a 23 : le texte (78 colonnes) entre un trait vertical
      et la barre de defilement verticale, gris clair sur noir ;
      ligne 24 : barre de defilement horizontale (comme l'editeur de
      MS-DOS ; demande 207) ;
    - ligne 25 : ligne d'etat grise : Mode : Insertion ou Ecrasement,
      | Colonne : n, Ligne : n ;
    - menus deroulants encadres, article choisi en blanc sur noir, les
      memes articles que l'original (Fichier : Nouveau, Ouvrir...,
      Sauvegarde, Sauvegarde sous..., Fermer, Imprimer..., Sortir ;
      Edition : Couper, Copier, Coller, Efface ; Recherche :
      Recherche..., Repete la derniere recherche, Remplace... ; Vue :
      Fragmente une fenetre, Taille de la fenetre, Ferme la fenetre ;
      Options : Ajustements..., Couleurs... ; Aide : Commandes...,
      A propos...) ;
    - langues : variable LANGUAGE (FR par defaut, EN anglais, GR
      allemand pour les menus), comme l'original ;
    - option /ASCII128 : cadres en caracteres - | + au lieu des
      caracteres semi-graphiques ;
    - Echap quitte l'editeur (apres la question d'enregistrement si le
      texte est modifie) ;
    - Alt+F, Alt+E, Alt+R (ou Alt+S), Alt+V, Alt+O, Alt+A (ou Alt+H)
      ouvrent les menus, comme dans l'original.

  Dans l'original, la plupart des articles affichaient "Cette
  fonctionnalite n'est pas implemented", Entree ne coupait pas la ligne
  et le mode Ecrasement n'existait pas. Ici tout est fait :

    - Fichier : Nouveau, Ouvrir (boite avec le nom, le repertoire et la
      liste des repertoires et des fichiers, masque *.* ou autre),
      Sauvegarde, Sauvegarde sous, Fermer, Imprimer (texte entier ou
      selection, vers PRN, LPT1 a LPT3 ou un fichier), Sortir ; question
      "Sauvegarder ?" avant de perdre un texte modifie ;
    - edition : insertion et ecrasement (Inser), Entree coupe la ligne
      et garde le retrait, Retour arriere et Suppr joignent les lignes,
      Tab (espaces jusqu'au taquet suivant), Ctrl+Y supprime la ligne,
      Debut (premier caractere non blanc, puis colonne 1), Fin, Pg.Prec,
      Pg.Suiv, Ctrl+Debut, Ctrl+Fin, Ctrl+fleches (mot par mot,
      defilement), defilement horizontal ;
    - selection par Maj+deplacement (ou a la souris), Couper
      (Maj+Suppr, Ctrl+X), Copier (Ctrl+Inser, Ctrl+C), Coller
      (Maj+Inser, Ctrl+V), Efface (Suppr) : le presse-papiers est celui
      du systeme (KrnTaskCtl 140 et 141), commun aux sessions plein
      ecran, aux fenetres OS/2 et a Presentation Manager ;
    - Recherche (respecter la casse, mot entier), F3 repete la
      recherche, Remplace (avec verification de chaque occurrence ou
      tout remplacer) ;
    - Vue : la fenetre d'edition se fragmente en deux vues du meme texte
      (F6 passe de l'une a l'autre), Taille de la fenetre (Haut et Bas
      deplacent la separation), Ferme la fenetre ;
    - Options : Ajustements (taquets de tabulation, retrait automatique,
      cadres ASCII, fin de ligne LF ou CR LF du fichier), Couleurs
      (texte et fond, apercu) ;
    - Aide : Commandes (liste des touches, F1), A propos.

  Ajouts d'OS2-Zero (demandes 280 a 293) :

    - selection en bloc (rectangulaire), comme Notepad++ (demande 280) :
      Alt+Maj+fleches, Alt+Maj+Debut/Fin/Pg.Prec/Pg.Suiv, ou Alt+glisser
      avec la souris ; la ligne d'etat montre "Bloc LxC" ; Copier, Couper,
      Efface et Coller agissent sur le bloc (un bloc copie se recolle en
      colonne, reconnu par sa longueur et son empreinte) ; la frappe,
      Retour arriere et Suppr s'appliquent a toutes les lignes du bloc
      (un bloc de largeur nulle est un curseur sur plusieurs lignes) ;
      Echap ou un deplacement sans Alt+Maj termine le bloc ;
    - menus a la souris (demande 290) : clic sur un titre ouvre le menu
      sans le refermer au relachement, le survol met l'article en
      evidence et passe d'un titre a l'autre, les sous-menus s'ouvrent
      au survol (en cascade, places au-dessus ou au-dessous de l'article
      parent s'ils cacheraient le menu parent), un clic hors des menus
      les ferme, glisser puis relacher choisit aussi ;
    - menu Edition du Bloc-notes (demande 291) : Annuler (Ctrl+Z, un
      niveau, un second Annuler retablit ; la frappe continue compte
      pour une seule operation), Selectionner tout (Ctrl+A), Heure/Date
      (F5), Indentation (Tab, Maj+Tab), MAJUSCULE/minuscule (Ctrl+Maj+U,
      Ctrl+U, casse de titre, de phrase, inverser, aleatoire), Ligne
      (dupliquer Ctrl+D, supprimer les doubles ou les doubles
      consecutifs, joindre Ctrl+J, separer, deplacer Ctrl+Maj+Haut/Bas,
      enlever ou inserer des lignes vides, inverser, melanger, trier :
      lexicographique, sans casse, entier, decimal, croissant ou
      decroissant, tri stable), Commentaire (Ctrl+Q, prefixe selon
      l'extension : REM, //, ;, #, --, ' ...), Traitement des espacements
      (blancs de fin, de debut, les deux, tabulations en espaces,
      espaces en tabulations au debut ou partout) ; chaque operation
      agit sur la selection ; sans selection, sur tout le texte (tris,
      doubles, lignes vides, separer, espacements), sur la ligne du
      curseur (dupliquer, deplacer, indentation, commentaire ; joindre :
      avec la suivante) ou sur le mot du curseur (casse) ;
    - optimisations d'OS2PC (demande 292) : {$OPTIMIZATION REGVAR,
      PEEPHOLE}, convention Register sur les petites routines (MinL,
      MaxL, LnLen, FreeLn, DupLine, LnEq, LnHash, LineCmp, NumCmp,
      IsDigit, IsLetter, BlkHash), recherche par table de majuscules et
      lecture directe des lignes, lecture du fichier sans concatenation
      de chaines, suppression de lignes et affichage sans copie ; mode
      /BENCH (mesures sur COM1) ;
    - entree standard (demande 293) : "HISTORY | EDIT", "DIR | EDIT",
      "TYPE fichier | EDIT" ouvrent un document SANSNOM1 avec le texte
      recu (KrnTaskCtl 133, puis ReadFile sur GetStdHandle(-10)).
    - lignes (demande 305) : LnNew et LnDispose reservent et liberent
      chaque ligne (L + 1 octets). Elles plantaient EDIT (SYS3175,
      EIP=0000000B) a cause d'un defaut d'OS2PC, corrige : dans
      P := LnNew(Ord(Lines^[J]^[0])), le S[0] du membre de droite faisait
      croire a OS2PC que la destination etait l'octet de longueur d'une
      chaine, et il ecrivait un octet 0 en [@P + octet bas de P + 1]
      (dans la pile de DupLine). Le meme defaut ecrivait aussi un 0 en
      page zero dans DrawPane, LineCmp et SearchFrom (Len := Ord(Q^[0])).

  Couche OS/2 (a la place de Crt, de la memoire video B800h et des
  interruptions de MS-DOS) :

    - ecran : un tableau de cellules (caractere + attribut) de la taille
      du mode courant (VioGetMode : 80 x 25 au moins), recopie par
      VioWrtCellStr (VIOCALLS.DLL) seulement pour les lignes qui ont
      change ; curseur par VioSetCurPos et VioSetCurType (souligne en
      insertion, demi-bloc en ecrasement, cache dans les menus) ;
      VioSetState met le fond intense au lieu du clignotement ;
    - clavier : KbdCharIn (KBDCALLS.DLL) sans attente, codes etendus
      du BIOS (00h ou E0h + code de balayage) et etat des touches Maj,
      Ctrl et Alt (fsState) pour la selection par Maj+fleches ; la lettre
      d'Alt+lettre vient de la disposition du clavier (KrnKbdCtl 8) ;
    - souris en plein ecran : MouOpen, MouReadEventQue, MouDrawPtr
      (MOUCALLS.DLL, pointeur dessine par MOUCALLS) ; dans une fenetre
      OS/2 (demande 207) : file de la console de PMVIOP.DLL
      (ScreenGroupToFPConsole, WinConsoleAttachMouseUser,
      WinConsoleReadPointerEvent), qui rend les memes evenements
      (appui, glisser, relachement, molette) en cellules et retient la
      souris pendant un glisser. Les deux sources passent par MouDecode
      (appui, glisser, relachement, double clic, molette) et, bouton
      tenu sans mouvement, WaitEvent rend une repetition toutes les
      60 ms (apres 350 ms). Ce que fait la souris : clic ou glisser sur
      la barre de menus (changer de menu bouton enfonce, relacher sur un
      article), clic hors du menu pour le fermer ; dans le texte, clic
      (curseur), glisser (selection, defilement automatique au bord),
      double clic (mot), Maj+clic (etendre la selection), molette (la
      vue sous le pointeur) ; barres de defilement verticale (une par
      vue) et horizontale (fleches repetees, piste = page, curseur
      glisse) ; ligne de titre de la vue du bas glissee (taille des deux
      vues) ; ligne d'etat (F1=Aide, Mode) ; boites : boutons (actifs au
      relachement sur le bouton), cases, boutons radio, choix (fleches),
      champs (curseur), listes (clic, glisser, double clic = Entree,
      barre de defilement, molette) ; aide : molette et barre ;
    - Alt seul (qui ouvre la barre de menus) n'est lu que lorsque la
      session a l'ecran (KrnSesCtl 9) : dans une fenetre OS/2, l'etat
      des touches est celui de tout le clavier ;
    - fichiers : noms longs et chemins d'OS/2, lecture par blocs de
      32 Ko (CR LF, LF seul ou CR seul, Ctrl+Z final, tabulations
      developpees en espaces comme l'editeur de MS-DOS), ecriture en
      CR LF (ou LF si le fichier lu n'avait que des LF) ;
    - le texte : un tableau dynamique de lignes (GetMem, agrandi au
      besoin) a la place de la liste chainee ArrayList de l'original :
      pas de limite de 64 Ko, acces direct a chaque ligne ; une ligne a
      254 caracteres au plus (chaine courte, comme l'original ; les
      chaines d'OS2PC ont 254 caracteres utiles) : une ligne plus longue
      est coupee en plusieurs lignes a la lecture, avec un avertissement ;
      un octet nul devient une espace.

  La meme commande fonctionne dans une session plein ecran (lancee par
  l'Invite de commandes OS/2) et dans une fenetre OS/2 (PMVIOP.DLL relit
  le tampon video logique de la session, les touches frappees dans la
  fenetre arrivent au clavier de la session). Dans une fenetre OS/2,
  Maj+Inser et Ctrl+Inser sont pris par la fenetre (coller et copier du
  bouclier VIO) : Ctrl+V, Ctrl+C et le menu Edition font la meme chose.

  Syntaxe :
    EDIT [/ASCII128] [[unite:][chemin]fichier]
    commande | EDIT   texte de l'entree standard dans SANSNOM1
    EDIT /?       aide
    EDIT /BENCH   mesures (20000 lignes : lecture, affichage, recherche,
                  remplacer tout, tri, doubles, annuler, majuscules,
                  suppression, sauvegarde ; temps en ms sur COM1)
    EDIT /TEST    essais automatiques (resultats sur le port serie COM1) :
                  lecture d'un fichier de 20000 lignes, lecture d'un
                  fichier avec tabulation et ligne trop longue, frappe,
                  Entree, selection, copier et coller, ecrasement, menus,
                  Recherche, Remplace (tout), fenetre fragmentee, puis
                  Sauvegarde et verification du fichier ecrit ; souris
                  (evenements bruts simules, decodes comme les vrais :
                  clic, glisser, double clic, Maj+clic, menus, vues,
                  molette, barres de defilement, ligne d'etat, aide,
                  boites, liste de la boite Ouvrir), Sortir avec la
                  question d'enregistrement (fichiers D:\EDT*.TXT,
                  disque virtuel du CD) ; bloc (Alt+Maj+fleches, frappe,
                  collage en colonne, Alt+glisser), outils du menu
                  Edition, Annuler, menus en cascade au survol *)

Program EDIT;

{$R-,S-,I-}
{$OPTIMIZATION REGVAR,PEEPHOLE}

Uses DOS;

Const
 Version='1.0';
 _French=0;_English=1;_Germany=2;_Italian=3;_Spain=4;
 MaxLineLen=254;  { chaine courte d'OS2PC : 254 caracteres au plus }
 MaxCols=160;
 MaxRows=64;
 MaxCells=MaxCols*MaxRows;
 MaxSave=4;
 MaxCtl=20;
 MaxList=1500;
 MaxTQ=2048;

 { genres des controles des boites de dialogue }
 ckLabel=0;ckInput=1;ckCheck=2;ckButton=3;ckList=4;ckChoice=5;ckSample=6;ckRadio=7;
 DlgList=1000;  { resultat de DlgRun : Entree ou double clic dans la liste }

 { codes de balayage des touches etendues (BIOS) }
 kF1=$3B;kF3=$3D;kF5=$3F;kF6=$40;kF10=$44;
 { Alt+touches grises de deplacement (BIOS) : selection en bloc
   (Alt+Maj+fleches, demande 280) }
 kAltHome=$97;kAltUp=$98;kAltPgUp=$99;kAltLeft=$9B;kAltRight=$9D;
 kAltEnd=$9F;kAltDown=$A0;kAltPgDn=$A1;
 kHome=$47;kUp=$48;kPgUp=$49;kLeft=$4B;kRight=$4D;kEnd=$4F;kDown=$50;kPgDn=$51;
 kIns=$52;kDel=$53;kShTab=$0F;
 kCtLeft=$73;kCtRight=$74;kCtEnd=$75;kCtPgDn=$76;kCtHome=$77;kCtPgUp=$84;
 kCtUp=$8D;kCtDown=$91;kCtIns=$92;kCtDel=$93;
 kAltAlone=$FE;kCheck=$FF;

 MainMenu:Array[0..5]of String[12]=(
  'Fichier','Edition','Recherche','Vue','Options','Aide'
 );

 MainMenuEnglish:Array[0..5]of String[12]=(
  'File','Edit','Search','View','Options','Help'
 );

 MainMenuGermany:Array[0..5]of String[12]=(
  'Datei','Bearbeiten','Suchen','Ansicht','Optionen','Hilfe'
 );

 SubMenuFile:Array[0..8]of String[24]=(
  'Nouveau','Ouvrir...','Sauvegarde','Sauvegarde sous...',
  'Fermer','','Imprimer...','','Sortir'
 );

 SubMenuFileEnglish:Array[0..8]of String[24]=(
  'New','Open...','Save','Save As...',
  'Close','','Print...','','Exit'
 );

 SubMenuFileGermany:Array[0..8]of String[24]=(
  'Neu',#153'ffnen...','Speichern','Speichern unter...',
  'Schlie'#225'en','','Drucken...','','Beenden'
 );

 { menu Edition : les articles de l'original (Couper, Copier, Coller,
   Efface) et ceux du menu Edition du Bloc-notes (demande 291) ; les
   cinq derniers ouvrent un sous-menu (SubOf) }
 SubMenuEdit:Array[0..14]of String[28]=(
  'Annuler','','Couper','Copier','Coller','Efface','',
  'S'#130'lectionner tout','Heure/Date','',
  'Indentation','MAJUSCULE/minuscule','Ligne','Commentaire',
  'Traitement des espacements'
 );

 SubMenuEditEnglish:Array[0..14]of String[28]=(
  'Undo','','Cut','Copy','Paste','Clear','',
  'Select All','Time/Date','',
  'Indent','UPPER/lower case','Line operations','Comment',
  'Blank operations'
 );

 SubMenuEditGermany:Array[0..14]of String[28]=(
  'R'#129'ckg'#132'ngig','','Ausschneiden','Kopieren','Einf'#129'gen','L'#148'schen','',
  'Alles markieren','Uhrzeit/Datum','',
  'Einzug','GROSS/klein','Zeilen','Kommentar',
  'Leerraum'
 );

 SubMenuSearch:Array[0..2]of String[30]=(
  'Recherche...','R'#130'p'#138'te la derni'#138're recherche','Remplace...'
 );

 SubMenuSearchEnglish:Array[0..2]of String[30]=(
  'Find...','Repeat Last Find','Replace...'
 );

 SubMenuSearchGermany:Array[0..2]of String[30]=(
  'Suchen...','Weitersuchen',#142'ndern...'
 );

 SubMenuView:Array[0..2]of String[25]=(
  'Fragmente une fen'#136'tre','Taille de la fen'#136'tre','Ferme la fen'#136'tre'
 );

 SubMenuViewEnglish:Array[0..2]of String[25]=(
  'Split Window','Size Window','Close Window'
 );

 SubMenuViewGermany:Array[0..2]of String[25]=(
  'Fenster teilen','Fenstergr'#148#225'e','Fenster schlie'#225'en'
 );

 SubMenuOptions:Array[0..1]of String[20]=(
  'Ajustements...','Couleurs...'
 );

 SubMenuOptionsEnglish:Array[0..1]of String[20]=(
  'Settings...','Colors...'
 );

 SubMenuOptionsGermany:Array[0..1]of String[20]=(
  'Einstellungen...','Bildschirmanzeige...'
 );

 SubMenuHelp:Array[0..1]of String[15]=(
  'Commandes...','A propos...'
 );

 SubMenuHelpEnglish:Array[0..1]of String[15]=(
  'Commands...','About...'
 );

 SubMenuHelpGermany:Array[0..1]of String[15]=(
  'Befehle...','Info...'
 );

 { menus 1 a 6 : la barre de menus ; 7 a 12 : sous-menus du menu
   Edition (demande 291) : 7 Indentation, 8 MAJUSCULE/minuscule, 9 Ligne,
   10 Trier les lignes (sous-menu de Ligne), 11 Commentaire, 12
   Traitement des espacements }
 NMenus=12;
 YMenuMax:Array[1..NMenus]of Byte=(8,14,2,2,1,1,1,5,15,10,2,6);

 { largeur interieure minimale des menus (celle de l'original) }
 MenuMinW:Array[1..NMenus]of Byte=(26,29,30,23,16,15,10,10,10,10,10,10);

 ColorName:Array[0..15]of String[16]=(
  'Noir','Bleu','Vert','Cyan','Rouge','Magenta','Brun','Gris clair',
  'Gris fonc'#130,'Bleu clair','Vert clair','Cyan clair','Rouge clair',
  'Magenta clair','Jaune','Blanc'
 );

 ColorNameEnglish:Array[0..15]of String[16]=(
  'Black','Blue','Green','Cyan','Red','Magenta','Brown','Light gray',
  'Dark gray','Light blue','Light green','Light cyan','Light red',
  'Light magenta','Yellow','White'
 );

 NHelp=65;
 HelpFr:Array[1..NHelp]of String[80]=(
  'EDIT - touches de l'''#130'diteur',
  '',
  'Menus',
  '  Alt, F10 ou Alt+lettre   Alt+F Fichier, Alt+E Edition, Alt+R Recherche,',
  '                           Alt+V Vue, Alt+O Options, Alt+A Aide',
  '  Fl'#138'ches, Entr'#130'e, '#144'chap   choisir un article, fermer le menu',
  '  Souris                   cliquer/glisser sur un titre, puis sur un article',
  '                           survol : article, sous-menu ; clic ailleurs : fermer',
  '',
  'D'#130'placements',
  '  Fl'#138'ches                  caract'#138're, ligne',
  '  Ctrl+Gauche, Ctrl+Droite mot pr'#130'c'#130'dent, mot suivant',
  '  D'#130'but, Fin               premier caract'#138're non blanc (puis colonne 1), fin',
  '  Pg.Pr'#130'c, Pg.Suiv         page pr'#130'c'#130'dente, page suivante',
  '  Ctrl+D'#130'but, Ctrl+Fin     d'#130'but, fin du texte',
  '  Ctrl+Haut, Ctrl+Bas      faire d'#130'filer le texte d''une ligne',
  '  Ctrl+Pg.Pr'#130'c/Pg.Suiv     faire d'#130'filer d''un '#130'cran '#133' gauche, '#133' droite',
  '  Souris                   clic : placer le curseur ; molette : d'#130'filer',
  '',
  #144'dition',
  '  Inser                    mode Insertion ou '#144'crasement',
  '  Retour arri'#138're, Suppr    effacer un caract'#138're (ou la s'#130'lection)',
  '  Entr'#130'e                   couper la ligne (le retrait est gard'#130')',
  '  Tab                      espaces jusqu''au taquet suivant',
  '  Ctrl+Y                   supprimer la ligne (copi'#130'e dans le presse-papiers)',
  '  Maj+d'#130'placement          s'#130'lectionner (ou glisser avec la souris)',
  '  Maj+Suppr ou Ctrl+X      couper la s'#130'lection',
  '  Ctrl+Inser ou Ctrl+C     copier la s'#130'lection',
  '  Maj+Inser ou Ctrl+V      coller le presse-papiers du syst'#138'me',
  '  Ctrl+Z                   annuler (une seconde fois : r'#130'tablir)',
  '  Ctrl+A, F5               s'#130'lectionner tout, ins'#130'rer l''heure et la date',
  '  Tab, Maj+Tab             indenter, d'#130'sindenter les lignes s'#130'lectionn'#130'es',
  '  Ctrl+Maj+U, Ctrl+U       MAJUSCULES, minuscules',
  '  Ctrl+D, Ctrl+J           dupliquer la ligne, joindre les lignes',
  '  Ctrl+Maj+Haut/Bas        d'#130'placer la ligne vers le haut, vers le bas',
  '  Ctrl+Q                   commenter, d'#130'commenter',
  '',
  'S'#130'lection en bloc (rectangulaire)',
  '  Alt+Maj+fl'#138'ches          '#130'tendre le bloc (aussi D'#130'but, Fin, Pg.Pr'#130'c/Suiv)',
  '  Alt+glisser (souris)     tracer le bloc',
  '  Frappe, Retour, Suppr    sur toutes les lignes du bloc',
  '  Ctrl+C, Ctrl+X, Ctrl+V   copier, couper, coller (en colonne)',
  '  Fen'#136'tre OS/2 : Maj+Inser, Ctrl+Inser, Maj+Haut/Bas, F10 et Alt seul vont',
  '  '#133' la fen'#136'tre : Ctrl+V, Ctrl+C, Maj+Gauche/Droite/Fin, Alt+lettre suffisent.',
  '',
  'Recherche',
  '  F3                       r'#130'p'#130'ter la derni'#138're recherche',
  '',
  'Fen'#136'tres',
  '  F6                       passer '#133' l''autre vue (Vue - Fragmente une fen'#136'tre)',
  '  '#144'chap                    annuler la s'#130'lection, sinon quitter (comme Sortir)',
  '  F1                       cette aide',
  '',
  'Souris (plein '#130'cran et fen'#136'tre OS/2)',
  '  Clic, glisser            curseur, s'#130'lection (d'#130'filement au bord du texte)',
  '  Double clic, Maj+clic    s'#130'lectionner le mot, '#130'tendre la s'#130'lection',
  '  Barres de d'#130'filement    fl'#138'ches (tenues : r'#130'p'#130'tition), piste, curseur gliss'#130,
  '  Titre de la vue du bas   glisser : taille des deux vues',
  '  Ligne d'''#130'tat            F1=Aide : aide ; Mode : Insertion ou '#144'crasement',
  '  Bo'#140'tes                   boutons, cases, listes (double clic = Entr'#130'e)',
  '',
  'Entr'#130'e standard',
  '  HISTORY | EDIT           ouvrir le texte re'#135'u dans un document SANSNOM1',
  '',
  'Portage d''EDIT.PAS de Pasdows95 pour OS2-Zero (plein '#130'cran et fen'#136'tre OS/2)'
 );

 HelpEn:Array[1..NHelp]of String[78]=(
  'EDIT - editor keys',
  '',
  'Menus',
  '  Alt, F10 or Alt+letter   open a menu: Alt+F File, Alt+E Edit,',
  '                           Alt+S Search, Alt+V View, Alt+O Options, Alt+H Help',
  '  Arrows, Enter, Esc       choose an item, close the menu',
  '  Mouse                    click or drag on a title, release on an item',
  '                           (hover: item and submenu; click elsewhere: close)',
  '',
  'Moving',
  '  Arrows                   character, line',
  '  Ctrl+Left, Ctrl+Right    previous word, next word',
  '  Home, End                first non blank character (then column 1), end',
  '  PgUp, PgDn               previous page, next page',
  '  Ctrl+Home, Ctrl+End      start, end of the text',
  '  Ctrl+Up, Ctrl+Down       scroll the text one line',
  '  Ctrl+PgUp, Ctrl+PgDn     scroll one screen left, right',
  '  Mouse                    click: place the cursor; wheel: scroll',
  '',
  'Editing',
  '  Ins                      Insert or Overwrite mode',
  '  Backspace, Del           delete a character (or the selection)',
  '  Enter                    split the line (indentation is kept)',
  '  Tab                      spaces up to the next tab stop',
  '  Ctrl+Y                   delete the line (copied to the clipboard)',
  '  Shift+moving             select (or drag with the mouse)',
  '  Shift+Del or Ctrl+X      cut the selection',
  '  Ctrl+Ins or Ctrl+C       copy the selection',
  '  Shift+Ins or Ctrl+V      paste the system clipboard',
  '  Ctrl+Z                   undo (a second time: redo)',
  '  Ctrl+A, F5               select all, insert the time and date',
  '  Tab, Shift+Tab           indent, unindent the selected lines',
  '  Ctrl+Shift+U, Ctrl+U     UPPER CASE, lower case',
  '  Ctrl+D, Ctrl+J           duplicate the line, join the lines',
  '  Ctrl+Shift+Up/Down       move the line up, down',
  '  Ctrl+Q                   comment, uncomment',
  '',
  'Block (rectangular) selection',
  '  Alt+Shift+arrows         extend the block (also Home, End, PgUp/PgDn)',
  '  Alt+drag (mouse)         draw the block',
  '  Typing, Backspace, Del   on every line of the block',
  '  Ctrl+C, Ctrl+X, Ctrl+V   copy, cut, paste (as a column)',
  '  OS/2 window: Shift+Ins, Ctrl+Ins, Shift+Up/Down, F10 and Alt alone belong to',
  '  the window: use Ctrl+V, Ctrl+C, Shift+Left/Right/End, Alt+letter instead.',
  '',
  'Search',
  '  F3                       repeat the last find',
  '',
  'Windows',
  '  F6                       go to the other view (View - Split Window)',
  '  Esc                      cancel the selection, otherwise exit (like Exit)',
  '  F1                       this help',
  '',
  'Mouse (full screen and OS/2 window)',
  '  Click, drag              place the cursor, select (scrolls at the edge)',
  '  Double click, Shift+click select the word, extend the selection',
  '  Scroll bars              arrows (held: repeat), track, dragged thumb',
  '  Lower view title bar     drag: size of the two views',
  '  Status line              F1=Help: this help; Mode: Insert or Overwrite',
  '  Dialog boxes             buttons, check boxes, lists (double click = Enter)',
  '',
  'Standard input',
  '  HISTORY | EDIT           open the received text in an untitled document',
  '',
  'Port of EDIT.PAS from Pasdows95 to OS2-Zero (full screen and OS/2 window)'
 );

Type
 PLine=^String;
 TLineArr=Array[0..0]of PLine;
 PLineArr=^TLineArr;
 TBytes=Array[0..0]of Char;
 PBytes=^TBytes;
 TLongArr=Array[0..0]of LongInt;
 PLongArr=^TLongArr;

{ ==================================================================== }
{ Services d'OS/2 (VIOCALLS, KBDCALLS, MOUCALLS) et du noyau           }
{ ==================================================================== }

Function VioWrtCellStr(PCells,Cb,Row,Col,Hvio:LongInt):LongInt; External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioSetCurPos(Row,Col,Hvio:LongInt):LongInt; External 'VIOCALLS' Name 'VioSetCurPos';
Function VioSetCurType(P,Hvio:LongInt):LongInt; External 'VIOCALLS' Name 'VioSetCurType';
Function VioGetMode(P,Hvio:LongInt):LongInt; External 'VIOCALLS' Name 'VioGetMode';
Function VioSetState(P,Hvio:LongInt):LongInt; External 'VIOCALLS' Name 'VioSetState';
Function KbdCharIn(PInfo,Wait,Hkbd:LongInt):LongInt; External 'KBDCALLS' Name 'KbdCharIn';
Function MouOpen(PDrv,PHmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouOpen';
Function MouClose(Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouClose';
Function MouReadEventQue(PEv,PWait,Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouReadEventQue';
Function MouGetNumQueEl(PQue,Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouGetNumQueEl';
Function MouSetEventMask(PMask,Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouSetEventMask';
Function MouDrawPtr(Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouDrawPtr';
Function MouRemovePtr(PRect,Hmou:LongInt):LongInt; External 'MOUCALLS' Name 'MouRemovePtr';
{ souris dans une fenetre OS/2 : file de la console de PMVIOP.DLL }
Function ScreenGroupToFPConsole(Sg:LongInt):LongInt; External 'PMVIOP' Name 'SCREENGROUPTOFPCONSOLE';
Function WinConsoleAttachMouseUser(Hc:LongInt):LongInt; External 'PMVIOP' Name 'WINCONSOLEATTACHMOUSEUSER';
Function WinConsoleDetachMouseUser(Hc:LongInt):LongInt; External 'PMVIOP' Name 'WINCONSOLEDETACHMOUSEUSER';
Function WinConsoleReadPointerEvent(Hc,PEv,Wait:LongInt):LongInt; External 'PMVIOP' Name 'WINCONSOLEREADPOINTEREVENT';
Function KSesCtl(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op,V:LongInt):LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks:LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms:LongInt):LongInt; External 'DOSCALLS';
Function DosBeep(F,D:LongInt):LongInt; External 'DOSCALLS';
Function DosGetDateTime(P:LongInt):LongInt; External 'DOSCALLS';
{ entree standard redirigee (tube de CMD.EXE : HISTORY | EDIT, demande
  293) : KrnTaskCtl 133 bit 0, puis lecture par ReadFile }
Function GetStdHandle(N:LongInt):LongInt; External 'DOSCALLS' Name 'GetStdHandle';
Function ReadFile(H,PBuf,N,PRead,Ovl:LongInt):LongInt; External 'DOSCALLS' Name 'ReadFile';

{ ==================================================================== }
{ Variables                                                            }
{ ==================================================================== }

Type
 TView=Record
  Top,Left,Line,Col,Y0,H:LongInt;
 End;

Var
 Language:Byte;
 TmpLanguage:String;
 ShowASCII128,TestMode,BenchMode,Terminated,InsMode,Modified,AutoIndent,UnixEOL:Boolean;
 FileName:String;
 TabSize:LongInt;
 TxtAttr:Byte;
 I:LongInt;

 { texte }
 Lines:PLineArr;
 NLines,LCap:LongInt;
 LongCut:LongInt;
 IOBuf:Array[0..32767]of Char;

 { vues (fenetre fragmentee) }
 V:Array[0..1]of TView;
 Act:LongInt;
 Split:Boolean;
 SelOn:Boolean;
 SelL,SelC:LongInt;
 MouseSel:Boolean;
 StatusMsg:String;

 { ecran }
 ScrW,ScrH,TxtRows:LongInt;
 Scr,Shown:Array[0..MaxCells-1]of Word;
 SaveBuf:Array[0..MaxSave*MaxCells-1]of Word;
 SaveDepth:LongInt;
 CurX,CurY,ShCurX,ShCurY,ShCurKind:LongInt;
 CurOn:Boolean;

 { evenements : 1 touche, 2 souris }
 EvType,EvCh,EvSc,EvSt:LongInt;
 EvMx,EvMy,EvMk:LongInt;  { EvMk : 1 bouton enfonce, 2 glisser, 3 relache, 4 molette haut, 5 molette bas, 6 double clic,
                            7 bouton tenu (repetition toutes les 60 ms), 0 rien ; EvSt : Maj (bits 0 et 1) }
 MouH:LongInt;
 MouOk,MouTried,MouBtn:Boolean;
 MouRow,MouCol,LastClkT,LastClkX,LastClkY:LongInt;
 RepT:LongInt;            { prochaine repetition du bouton tenu }
 Hcon,HconT,MySes:LongInt; { console de PMVIOP (fenetre OS/2) }
 ConAtt:Boolean;
 { souris : glisser en cours (1 curseur de la barre verticale, 2 de la
   barre horizontale, 3 fleche ou piste verticale tenue, 4 horizontale,
   5 separation des deux vues), partie tenue, bouton de boite enfonce }
 SbDrag,SbHeld,BtnDown,ListDrag,ListHeld:LongInt;
 HelpTopLast:LongInt;
 AltWasDown,AltArmed:Boolean;
 { menus (demande 290) : evenement de survol (EvMk 8, deplacement sans
   bouton) rendu seulement quand un menu est ouvert }
 WantHover:Boolean;
 HovX,HovY:LongInt;

 { selection en bloc (rectangulaire, Alt+Maj+fleches ou Alt+glisser,
   demande 280) : coin d'ancrage BkL1/BkC1, coin du curseur BkL2/BkC2
   (la colonne peut depasser la fin de la ligne) ; BlkClipN/BlkClipH :
   longueur et empreinte du dernier bloc copie (collage en colonne) }
 BlkOn,MouseBlk:Boolean;
 BkL1,BkC1,BkL2,BkC2:LongInt;
 BlkClipN,BlkClipH:LongInt;

 { Annuler (demande 291) : avant chaque operation, les lignes UA a
   UA+USaveN-1 sont gardees (USave) avec le nombre de lignes du texte
   (UBaseN) ; la region modifiee a ensuite USaveN+NLines-UBaseN lignes.
   Annuler echange la region et la copie : un second Annuler retablit,
   comme dans le Bloc-notes. La frappe sur une meme ligne est groupee. }
 UOk,UTyping,CmdSnapped:Boolean;
 UA,USaveN,UBaseN:LongInt;
 USave:PLineArr;
 UCurL,UCurC:LongInt;

 { recherche ; UpTab : majuscule de chaque caractere (comme UpC) }
 FindStr,ReplStr:String;
 UpTab:Array[0..255]of Char;
 MatchCase,WholeWord:Boolean;

 { boites de dialogue }
 DlgX,DlgY,DlgW,DlgH,DlgForceY:LongInt;
 DlgTitle:String;
 NCtl,Focus,DefBtn,DlgLinkInput:LongInt;
 CK,CX,CY,CW,CHt,CV,CP,CS:Array[0..MaxCtl-1]of LongInt;
 CT:Array[0..MaxCtl-1]of String;
 NLI:LongInt;
 LI:Array[0..MaxList-1]of String;
 LIDir:Array[0..MaxList-1]of Boolean;

 { essais (/TEST) : file principale et file prioritaire (evenements
   ajoutes par un essai pendant qu'une boite est ouverte) ; un evenement
   de la souris a TQCh = -1, TQSc = fs (+ 10000h : Maj), TQSt = ligne *
   1000 + colonne, TQDt = temps ecoule depuis le precedent (ms) }
 TQCh,TQSc,TQSt,TQDt:Array[0..MaxTQ-1]of LongInt;
 TQHead,TQTail,TestOk,TestFail:LongInt;
 PQCh,PQSc,PQSt,PQDt:Array[0..63]of LongInt;
 PQHead,PQTail,TClock:LongInt;
 TFront:Boolean;

{ ==================================================================== }
{ Utilitaires                                                          }
{ ==================================================================== }

Function T(Fr,En:String):String;Begin
 If Language=_English Then T:=En Else T:=Fr;
End;

Function IStr(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 IStr:=S;
End;

Function PadRight(S:String;Space:LongInt):String;Begin
 If Space>MaxLineLen Then Space:=MaxLineLen;
 While Length(S)<Space do S:=S+' ';
 PadRight:=S;
End;

Function PadLeft(S:String;Space:LongInt):String;Begin
 While Length(S)<Space do S:=' '+S;
 PadLeft:=S;
End;

Function DuplicateString(C:Char;Num:LongInt):String;
Var
 S:String;
 J:LongInt;
Begin
 S:='';
 If Num>MaxLineLen Then Num:=MaxLineLen;
 For J:=1 to Num do S:=S+C;
 DuplicateString:=S;
End;

Function StrToUpper(S:String):String;
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do Begin
  If S[J] in['a'..'z']Then S[J]:=Chr(Ord(S[J])-32);
 End;
 StrToUpper:=S;
End;

Function UpC(C:Char):Char;Begin
 If C in['a'..'z']Then UpC:=Chr(Ord(C)-32) Else UpC:=C;
End;

Function TrimS(S:String):String;Begin
 While(Length(S)>0)and(S[1]=' ')do Delete(S,1,1);
 While(Length(S)>0)and(S[Length(S)]=' ')do Delete(S,Length(S),1);
 TrimS:=S;
End;

Function IsWordCh(C:Char):Boolean;Begin
 IsWordCh:=(C in['A'..'Z','a'..'z','0'..'9','_'])or(Ord(C)>=128);
End;

Function BaseName(S:String):String;
Var
 J:LongInt;
Begin
 J:=Length(S);
 While(J>0)and(S[J]<>'\')and(S[J]<>'/')and(S[J]<>':')do Dec(J);
 BaseName:=Copy(S,J+1,255);
End;

Function MinL(A,B:LongInt):LongInt;Register;Begin
 If A<B Then MinL:=A Else MinL:=B;
End;

Function MaxL(A,B:LongInt):LongInt;Register;Begin
 If A>B Then MaxL:=A Else MaxL:=B;
End;

Procedure Beep;Begin
 If Not TestMode Then DosBeep(880,30);
End;

{ comparaison avec jokers * et ? (sans tenir compte de la casse) }
Function WildOk(Mask,N:String):Boolean;
Var
 PM,PN,SM,SN:LongInt;
Begin
 Mask:=StrToUpper(Mask);N:=StrToUpper(N);
 If(Mask='*.*')or(Mask='*')Then Begin
  WildOk:=True;
  Exit;
 End;
 { "*.TXT" accepte aussi un nom sans point quand le masque finit par ".*" }
 PM:=1;PN:=1;SM:=0;SN:=0;
 While PN<=Length(N)do Begin
  If(PM<=Length(Mask))and((Mask[PM]='?')or(Mask[PM]=N[PN]))Then Begin
   Inc(PM);Inc(PN);
  End
   Else
  If(PM<=Length(Mask))and(Mask[PM]='*')Then Begin
   SM:=PM;SN:=PN;Inc(PM);
  End
   Else
  If SM<>0 Then Begin
   PM:=SM+1;Inc(SN);PN:=SN;
  End
   Else
  Begin
   WildOk:=False;
   Exit;
  End;
 End;
 While(PM<=Length(Mask))and(Mask[PM]='*')do Inc(PM);
 If(PM<=Length(Mask))and(Mask[PM]='.')and(PM+1<=Length(Mask))and(Mask[PM+1]='*')Then PM:=PM+2;
 WildOk:=PM>Length(Mask);
End;

Function HasWild(S:String):Boolean;Begin
 HasWild:=(Pos('*',S)>0)or(Pos('?',S)>0);
End;

Function FileExists(N:String):Boolean;
Var
 SR:SearchRec;
Begin
 FindFirst(N,AnyFile,SR);
 FileExists:=(DosError=0)and((SR.Attr And Directory)=0);
 FindClose(SR);
End;

Function DirExists(N:String):Boolean;
Var
 SR:SearchRec;
Begin
 If(Length(N)>0)and(N[Length(N)]='\')Then N:=Copy(N,1,Length(N)-1);
 FindFirst(N,AnyFile,SR);
 DirExists:=(DosError=0)and((SR.Attr And Directory)<>0);
 FindClose(SR);
End;

{ ==================================================================== }
{ Port serie COM1 (mode /TEST)                                         }
{ ==================================================================== }

Procedure LogCom(S:String);
Var
 J,C:LongInt;
Begin
 S:=S+Chr(13)+Chr(10);
 For J:=1 to Length(S)do Begin
  C:=Ord(S[J]);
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
{ Le texte : tableau dynamique de lignes                               }
{ ==================================================================== }

Procedure DocInit;Begin
 LCap:=1024;
 GetMem(Lines,LCap*4);
 NLines:=1;
 Lines^[0]:=Nil;
End;

Procedure DocGrow(Need:LongInt);
Var
 NC,J:LongInt;
 NL:PLineArr;
Begin
 If Need<=LCap Then Exit;
 NC:=LCap*2;
 While NC<Need do NC:=NC*2;
 GetMem(NL,NC*4);
 For J:=0 to NLines-1 do NL^[J]:=Lines^[J];
 FreeMem(Lines,LCap*4);
 Lines:=NL;
 LCap:=NC;
End;

{ une ligne de L caracteres (L+1 octets : longueur et caracteres) }
Function LnNew(L:LongInt):PLine;
Var
 P:PLine;
Begin
 GetMem(P,L+1);
 LnNew:=P;
End;

{ libere une ligne (Nil : rien) }
Procedure LnDispose(P:PLine);Begin
 If P<>Nil Then FreeMem(P,Ord(P^[0])+1);
End;

Function LnLen(J:LongInt):LongInt;Register;Begin
 LnLen:=0;
 If(J<0)or(J>=NLines)Then Exit;
 If Lines^[J]<>Nil Then LnLen:=Ord(Lines^[J]^[0]);
End;

Function GetLn(J:LongInt):String;
Var
 P:PLine;
 S:String;
Begin
 GetLn:='';
 If(J<0)or(J>=NLines)Then Exit;
 P:=Lines^[J];
 If P=Nil Then Exit;
 Move(P^,S,Ord(P^[0])+1);
 GetLn:=S;
End;

Procedure FreeLn(J:LongInt);Register;Begin
 If Lines^[J]<>Nil Then Begin
  LnDispose(Lines^[J]);
  Lines^[J]:=Nil;
 End;
End;

Procedure SetLn(J:LongInt;S:String);
Var
 P:PLine;
Begin
 If(J<0)or(J>=NLines)Then Exit;
 FreeLn(J);
 If Length(S)>0 Then Begin
  P:=LnNew(Length(S));
  Move(S,P^,Length(S)+1);
  Lines^[J]:=P;
 End;
End;

Procedure InsLn(J:LongInt;S:String);
Var
 K:LongInt;
Begin
 If J<0 Then J:=0;
 If J>NLines Then J:=NLines;
 DocGrow(NLines+1);
 K:=NLines;
 While K>J do Begin
  Lines^[K]:=Lines^[K-1];
  Dec(K);
 End;
 Lines^[J]:=Nil;
 Inc(NLines);
 SetLn(J,S);
End;

Procedure AppendLn(S:String);Begin
 DocGrow(NLines+1);
 Lines^[NLines]:=Nil;
 Inc(NLines);
 SetLn(NLines-1,S);
End;

Procedure DelLn(J:LongInt);
Var
 K:LongInt;
Begin
 If(J<0)or(J>=NLines)Then Exit;
 FreeLn(J);
 For K:=J to NLines-2 do Lines^[K]:=Lines^[K+1];
 Dec(NLines);
 If NLines=0 Then Begin
  NLines:=1;
  Lines^[0]:=Nil;
 End;
End;

Procedure DocClear;
Var
 J:LongInt;
Begin
 For J:=0 to NLines-1 do FreeLn(J);
 NLines:=1;
 Lines^[0]:=Nil;
End;

{ ==================================================================== }
{ Ecran : cellules en memoire, recopiees par VioWrtCellStr             }
{ ==================================================================== }

Procedure PutC(X,Y:LongInt;C:Char;A:Byte);Begin
 If(X<0)or(Y<0)or(X>=ScrW)or(Y>=ScrH)Then Exit;
 Scr[Y*ScrW+X]:=Ord(C)or(A shl 8);
End;

Procedure PutS(X,Y:LongInt;S:String;A:Byte);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do PutC(X+J-1,Y,S[J],A);
End;

Procedure FillR(X1,Y1,X2,Y2:LongInt;C:Char;A:Byte);
Var
 X,Y:LongInt;
Begin
 For Y:=Y1 to Y2 do For X:=X1 to X2 do PutC(X,Y,C,A);
End;

Function BoxCh(K:LongInt):Char;Begin
 { 0 horizontal, 1 vertical, 2 haut gauche, 3 haut droite, 4 bas gauche,
   5 bas droite, 6 jonction gauche, 7 jonction droite }
 If ShowASCII128 Then Begin
  Case K of
   0:BoxCh:='-';
   1:BoxCh:='|';
   Else BoxCh:='+';
  End;
 End
  Else
 Case K of
  0:BoxCh:=#196;
  1:BoxCh:=#179;
  2:BoxCh:=#218;
  3:BoxCh:=#191;
  4:BoxCh:=#192;
  5:BoxCh:=#217;
  6:BoxCh:=#195;
  Else BoxCh:=#180;
 End;
End;

Procedure FrameEmpty(X1,Y1,X2,Y2:LongInt;Couleur:Byte);
Var
 J:LongInt;
Begin
 For J:=Y1+1 to Y2-1 do Begin
  PutC(X1,J,BoxCh(1),Couleur);
  PutC(X2,J,BoxCh(1),Couleur);
 End;
 For J:=X1+1 to X2-1 do Begin
  PutC(J,Y1,BoxCh(0),Couleur);
  PutC(J,Y2,BoxCh(0),Couleur);
 End;
 PutC(X1,Y1,BoxCh(2),Couleur);
 PutC(X2,Y1,BoxCh(3),Couleur);
 PutC(X1,Y2,BoxCh(4),Couleur);
 PutC(X2,Y2,BoxCh(5),Couleur);
End;

Procedure Box(X1,Y1,X2,Y2:LongInt;Couleur:Byte);Begin
 FillR(X1,Y1,X2,Y2,' ',Couleur);
End;

{ barres de defilement (souris) : fleche du debut en P1, fleche de la
  fin en P2, piste entre les deux avec le curseur ; Pos de 0 a Max }
Function SbThumb(P1,P2,Pos,Max:LongInt):LongInt;
Var
 TL:LongInt;
Begin
 TL:=P2-P1-1;
 If TL<=0 Then SbThumb:=-1 Else
 If Max<=0 Then SbThumb:=P1+1 Else
 SbThumb:=P1+1+(MaxL(0,MinL(Pos,Max))*(TL-1))div Max;
End;

{ partie sous P : 1 fleche du debut, 2 piste avant le curseur, 3
  curseur, 4 piste apres le curseur, 5 fleche de la fin, 0 hors de la
  barre }
Function SbPart(P,P1,P2,Pos,Max:LongInt):LongInt;
Var
 Th:LongInt;
Begin
 SbPart:=0;
 If(P<P1)or(P>P2)Then Exit;
 If P=P1 Then SbPart:=1 Else
 If P=P2 Then SbPart:=5 Else Begin
  Th:=SbThumb(P1,P2,Pos,Max);
  If P<Th Then SbPart:=2 Else
  If P=Th Then SbPart:=3 Else SbPart:=4;
 End;
End;

{ valeur pour le curseur glisse en P }
Function SbValue(P,P1,P2,Max:LongInt):LongInt;
Var
 TL,R:LongInt;
Begin
 TL:=P2-P1-1;
 If(TL<=1)or(Max<=0)Then Begin
  If(Max>0)and(P>=P2)Then SbValue:=Max Else SbValue:=0;
  Exit;
 End;
 R:=((P-P1-1)*Max+(TL-1)div 2)div(TL-1);
 SbValue:=MaxL(0,MinL(Max,R));
End;

{ dessin d'une barre (verticale : colonne Fix, lignes P1 a P2 ;
  horizontale : ligne Fix, colonnes P1 a P2) ; A : couleur de la piste }
Procedure DrawSb(Vert:Boolean;Fix,P1,P2,Pos,Max:LongInt;A:Byte);
Var
 P,Th:LongInt;
 C:Char;
 CA:Byte;
Begin
 If P2<P1 Then Exit;
 Th:=SbThumb(P1,P2,Pos,Max);
 For P:=P1 to P2 do Begin
  CA:=A;
  If P=P1 Then Begin
   CA:=$70;
   If ShowASCII128 Then Begin If Vert Then C:='^' Else C:='<';End
                   Else Begin If Vert Then C:=#24 Else C:=#27;End;
  End
   Else
  If P=P2 Then Begin
   CA:=$70;
   If ShowASCII128 Then Begin If Vert Then C:='v' Else C:='>';End
                   Else Begin If Vert Then C:=#25 Else C:=#26;End;
  End
   Else
  If P=Th Then Begin
   If ShowASCII128 Then C:='#' Else C:=#219;
  End
   Else
  If ShowASCII128 Then C:='.' Else C:=#177;
  If Vert Then PutC(Fix,P,C,CA)Else PutC(P,Fix,C,CA);
 End;
End;

Procedure PushScr;Begin
 If SaveDepth<MaxSave Then Move(Scr[0],SaveBuf[SaveDepth*MaxCells],ScrW*ScrH*2);
 Inc(SaveDepth);
End;

Procedure TopScr;Begin
 If(SaveDepth>0)and(SaveDepth<=MaxSave)Then Move(SaveBuf[(SaveDepth-1)*MaxCells],Scr[0],ScrW*ScrH*2);
End;

Procedure PopScr;Begin
 TopScr;
 If SaveDepth>0 Then Dec(SaveDepth);
End;

Procedure SetCurType(Kind:LongInt);
Var
 CI:Array[0..3]of Word;
Begin
 Case Kind of
  0:Begin CI[0]:=14;CI[1]:=15;CI[2]:=0;CI[3]:=$FFFF;End;
  1:Begin CI[0]:=14;CI[1]:=15;CI[2]:=0;CI[3]:=0;End;
  Else Begin CI[0]:=7;CI[1]:=15;CI[2]:=0;CI[3]:=0;End;
 End;
 VioSetCurType(LongInt(@CI),0);
End;

Function IsForeground:Boolean;Begin
 IsForeground:=KSesCtl(9,0,0)<>0;
End;

Procedure Flush;
Var
 Y,X,B,K:LongInt;
 Changed:Boolean;
Begin
 Changed:=False;
 For Y:=0 to ScrH-1 do Begin
  B:=Y*ScrW;X:=0;
  While(X<ScrW)and(Scr[B+X]=Shown[B+X])do Inc(X);
  If X<ScrW Then Begin
   VioWrtCellStr(LongInt(@Scr[B]),ScrW*2,Y,0,0);
   Move(Scr[B],Shown[B],ScrW*2);
   Changed:=True;
  End;
 End;
 K:=0;
 If CurOn Then Begin
  If InsMode Then K:=1 Else K:=2;
 End;
 If K<>ShCurKind Then Begin
  SetCurType(K);
  ShCurKind:=K;
  ShCurX:=-1;
 End;
 If(K<>0)and((CurX<>ShCurX)or(CurY<>ShCurY))Then Begin
  VioSetCurPos(CurY,CurX,0);
  ShCurX:=CurX;ShCurY:=CurY;
 End;
 If Changed and MouOk and IsForeground Then MouDrawPtr(MouH);
End;

{ ==================================================================== }
{ Clavier, souris et file des essais                                   }
{ ==================================================================== }

Procedure MouseOpen;
Var
 Mask:LongInt;
Begin
 If MouTried Then Exit;
 MouTried:=True;
 MouH:=0;
 If MouOpen(0,LongInt(@MouH))=0 Then Begin
  MouOk:=True;
  { deplacement sans bouton (survol des menus, demande 290), boutons 1
    et 2, glisser, molette }
  Mask:=$031F;
  MouSetEventMask(LongInt(@Mask),MouH);
  MouDrawPtr(MouH);
 End;
End;

Procedure MouseDone;
Var
 R:Array[0..3]of Word;
Begin
 If(Hcon<>0)and ConAtt Then WinConsoleDetachMouseUser(Hcon);
 ConAtt:=False;Hcon:=0;
 If Not MouOk Then Exit;
 If IsForeground Then Begin
  R[0]:=0;R[1]:=0;R[2]:=ScrH;R[3]:=ScrW;
  MouRemovePtr(LongInt(@R),MouH);
 End;
 MouClose(MouH);
 MouOk:=False;
End;

Procedure TPush4(Ch,Sc,St,Dt:LongInt);Begin
 If TFront Then Begin
  { essai pendant une boite : file prioritaire, lue avant la principale }
  If(PQTail+1)mod 64=PQHead Then Exit;
  PQCh[PQTail]:=Ch;PQSc[PQTail]:=Sc;PQSt[PQTail]:=St;PQDt[PQTail]:=Dt;
  PQTail:=(PQTail+1)mod 64;
  Exit;
 End;
 If(TQTail+1)mod MaxTQ=TQHead Then Exit;
 TQCh[TQTail]:=Ch;TQSc[TQTail]:=Sc;TQSt[TQTail]:=St;TQDt[TQTail]:=Dt;
 TQTail:=(TQTail+1)mod MaxTQ;
End;

Procedure TPush(Ch,Sc,St:LongInt);Begin
 TPush4(Ch,Sc,St,0);
End;

Procedure TKey(Sc,St:LongInt);Begin
 TPush(0,Sc,St);
End;

Procedure TType(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do TPush(Ord(S[J]),0,0);
End;

Procedure TCheck(Id:LongInt);Begin
 TPush(0,kCheck,Id);
End;

{ evenement brut de la souris simule (MOUEVENTINFO : fs, ligne, colonne),
  Dt ms apres le precedent }
Procedure TMou(Fs,X,Y,Dt:LongInt);Begin
 TPush4(-1,Fs,Y*1000+X,Dt);
End;

{ clic (appui puis relachement), Maj tenue si Sh }
Procedure TClick(X,Y:LongInt;Sh:Boolean);
Var
 F:LongInt;
Begin
 F:=0;
 If Sh Then F:=$10000;
 TMou(4+F,X,Y,700);
 TMou(0+F,X,Y,80);
End;

Procedure TDbl(X,Y:LongInt);Begin
 TMou(4,X,Y,700);TMou(0,X,Y,60);
 TMou(4,X,Y,120);TMou(0,X,Y,60);
End;

{ bouton tenu : une repetition }
Procedure TRepeat;Begin
 TPush4(-1,$8000,0,60);
End;

{ evenement brut de la souris (MOUEVENTINFO : fs, temps en ms, ligne,
  colonne) venu de MOUCALLS (plein ecran), de la console de PMVIOP
  (fenetre OS/2) ou des essais : rend True s'il donne un evenement de
  l'editeur (EvType 2, EvMk, EvMx, EvMy, EvSt = Maj). fs : 1 deplacement
  sans bouton, 2 deplacement bouton 1 tenu, 4 bouton 1 enfonce, 0
  relachement, 100h et 200h molette ; le bouton 2 est ignore. Sh : etat
  des touches Maj (bits 0 et 1) et Alt (bit 3 : Alt+glisser = bloc).
  Survol (demande 290) : un deplacement sans bouton donne EvMk 8 quand
  un menu est ouvert (WantHover), une fois par cellule. }
Function MouDecode(Fs,Tm,R,C,Sh:LongInt):Boolean;
Var
 Down:Boolean;
Begin
 MouDecode:=False;
 If R<0 Then R:=0;
 If R>ScrH-1 Then R:=ScrH-1;
 If C<0 Then C:=0;
 If C>ScrW-1 Then C:=ScrW-1;
 EvMx:=C;EvMy:=R;EvSt:=Sh and $0B;
 If(Fs and $0100)<>0 Then Begin
  EvType:=2;EvMk:=4;MouDecode:=True;Exit;
 End;
 If(Fs and $0200)<>0 Then Begin
  EvType:=2;EvMk:=5;MouDecode:=True;Exit;
 End;
 Down:=(Fs and $06)<>0;
 If Down and Not MouBtn Then Begin
  MouBtn:=True;MouRow:=R;MouCol:=C;
  EvType:=2;EvMk:=1;
  If(Tm-LastClkT<500)and(Tm-LastClkT>=0)and(LastClkX=C)and(LastClkY=R)Then Begin
   EvMk:=6;LastClkT:=-10000;
  End
   Else
  LastClkT:=Tm;
  LastClkX:=C;LastClkY:=R;
  { premiere repetition apres 350 ms (comme le clavier), puis 60 ms }
  RepT:=KTicks+350;
  MouDecode:=True;
  Exit;
 End;
 If Down and MouBtn and((R<>MouRow)or(C<>MouCol))Then Begin
  MouRow:=R;MouCol:=C;
  EvType:=2;EvMk:=2;MouDecode:=True;
  Exit;
 End;
 If(Not Down)and MouBtn Then Begin
  MouBtn:=False;MouRow:=R;MouCol:=C;
  EvType:=2;EvMk:=3;MouDecode:=True;
  Exit;
 End;
 If(Not Down)and(Not MouBtn)and WantHover and((R<>HovY)or(C<>HovX))Then Begin
  HovX:=C;HovY:=R;
  EvType:=2;EvMk:=8;MouDecode:=True;
 End;
End;

{ lecture d'un evenement de la souris en plein ecran (MOUCALLS) : rend
  True si un evenement est pret }
Function MouseEvent:Boolean;
Var
 Ev:Array[0..11]of Byte;
 Q:Array[0..3]of Word;
 W,Fs,Tm,R,C:LongInt;
Begin
 MouseEvent:=False;
 Q[0]:=0;Q[1]:=0;
 If MouGetNumQueEl(LongInt(@Q),MouH)<>0 Then Exit;
 While Q[0]>0 do Begin
  FillChar(Ev,SizeOf(Ev),0);
  W:=0;
  If MouReadEventQue(LongInt(@Ev),LongInt(@W),MouH)<>0 Then Exit;
  Dec(Q[0]);
  Fs:=Ev[0]+Ev[1]*256;
  Tm:=Ev[2]+Ev[3]*256+Ev[4]*65536+Ev[5]*16777216;
  R:=Ev[6]+Ev[7]*256;
  C:=Ev[8]+Ev[9]*256;
  If MouDecode(Fs,Tm,R,C,KKbdCtl(0,0))Then Begin
   MouseEvent:=True;
   Exit;
  End;
 End;
End;

{ souris dans une fenetre OS/2 : la console de PMVIOP.DLL qui montre la
  session (ScreenGroupToFPConsole, cherchee toutes les 300 ms : la
  session peut passer du plein ecran a la fenetre) rend les evenements
  de la souris du programme qui s'y est attache
  (WinConsoleAttachMouseUser), en cellules : appui, glisser, relachement
  (la fenetre retient la souris pendant le glisser), molette }
Function ConEvent:Boolean;
Var
 Ev:Array[0..11]of Byte;
 N,Fs,Tm,R,C:LongInt;
Begin
 ConEvent:=False;
 If(HconT=0)or(KTicks-HconT>300)Then Begin
  HconT:=KTicks;
  If HconT=0 Then HconT:=1;
  R:=ScreenGroupToFPConsole(MySes);
  If R<>Hcon Then Begin
   If(Hcon<>0)and ConAtt Then WinConsoleDetachMouseUser(Hcon);
   ConAtt:=False;Hcon:=R;MouBtn:=False;
  End;
  If(Hcon<>0)and Not ConAtt Then ConAtt:=WinConsoleAttachMouseUser(Hcon)=0;
 End;
 If(Hcon=0)or Not ConAtt Then Exit;
 N:=0;
 While N<32 do Begin
  Inc(N);
  FillChar(Ev,SizeOf(Ev),0);
  If WinConsoleReadPointerEvent(Hcon,LongInt(@Ev),0)<>0 Then Exit;
  Fs:=Ev[0]+Ev[1]*256;
  Tm:=Ev[2]+Ev[3]*256+Ev[4]*65536+Ev[5]*16777216;
  R:=Ev[6]+Ev[7]*256;
  C:=Ev[8]+Ev[9]*256;
  If MouDecode(Fs,Tm,R,C,KKbdCtl(0,0))Then Begin
   ConEvent:=True;
   Exit;
  End;
 End;
End;

Procedure WaitEvent;
Var
 Ki:Array[0..15]of Byte;
 St,Fs:LongInt;
 Fg,Got:Boolean;
Begin
 EvType:=0;
 Repeat
  Flush;
  If TestMode Then Begin
   EvType:=1;
   If PQHead<>PQTail Then Begin
    EvCh:=PQCh[PQHead];EvSc:=PQSc[PQHead];EvSt:=PQSt[PQHead];TClock:=TClock+PQDt[PQHead];
    PQHead:=(PQHead+1)mod 64;
   End
    Else
   If TQHead<>TQTail Then Begin
    EvCh:=TQCh[TQHead];EvSc:=TQSc[TQHead];EvSt:=TQSt[TQHead];TClock:=TClock+TQDt[TQHead];
    TQHead:=(TQHead+1)mod MaxTQ;
   End
    Else
   Begin
    EvCh:=27;EvSc:=1;EvSt:=0;
   End;
   If EvCh=-1 Then Begin
    { evenement de la souris simule, decode comme un vrai }
    Fs:=EvSc;St:=EvSt;
    If Fs=$8000 Then Begin
     EvType:=2;EvMk:=7;EvMx:=MouCol;EvMy:=MouRow;EvSt:=0;
    End
     Else
    If Not MouDecode(Fs and $FFFF,TClock,St div 1000,St mod 1000,(Fs shr 16)and $0B)Then Begin
     EvType:=2;EvMk:=0;
    End;
   End;
   Exit;
  End;
  FillChar(Ki,SizeOf(Ki),0);
  KbdCharIn(LongInt(@Ki),1,0);
  If(Ki[2]and $40)<>0 Then Begin
   EvType:=1;
   EvCh:=Ki[0];EvSc:=Ki[1];EvSt:=Ki[4]+Ki[5]*256;
   If(EvCh=$E0)and(((Ki[2]and 2)<>0)or(EvSc in[$47..$53,$73..$77,$84..$93,$97..$A3]))Then EvCh:=0;
   { fenetre OS/2 (PMVIOP) : code de balayage de la touche et etat Ctrl
     ou Maj a part ; on le ramene aux codes etendus du BIOS }
   If(EvCh=0)and((EvSt and 4)<>0)Then Case EvSc of
    kHome:EvSc:=kCtHome;
    kEnd:EvSc:=kCtEnd;
    kLeft:EvSc:=kCtLeft;
    kRight:EvSc:=kCtRight;
    kPgUp:EvSc:=kCtPgUp;
    kPgDn:EvSc:=kCtPgDn;
    kUp:EvSc:=kCtUp;
    kDown:EvSc:=kCtDown;
    kIns:EvSc:=kCtIns;
    kDel:EvSc:=kCtDel;
   End;
   If(EvCh=9)and((EvSt and 3)<>0)Then Begin
    EvCh:=0;EvSc:=kShTab;
   End;
   AltArmed:=False;
   Exit;
  End;
  Fg:=IsForeground;
  Got:=False;
  If Fg Then Begin
   { Alt seul (enfonce puis relache sans autre touche) : barre de menus }
   St:=KKbdCtl(0,0);
   If(St and 8)<>0 Then Begin
    If Not AltWasDown Then AltArmed:=True;
    AltWasDown:=True;
   End
    Else
   Begin
    If AltWasDown and AltArmed Then Begin
     AltWasDown:=False;AltArmed:=False;
     EvType:=1;EvCh:=0;EvSc:=kAltAlone;EvSt:=0;
     Exit;
    End;
    AltWasDown:=False;AltArmed:=False;
   End;
   MouseOpen;
   If MouOk Then Got:=MouseEvent;
  End
   Else
  Begin
   AltWasDown:=False;AltArmed:=False;
   { fenetre OS/2 : souris de la console de PMVIOP }
   Got:=ConEvent;
   If(Not Got)and(Hcon=0)Then MouBtn:=False;
  End;
  If Got Then Begin
   { Alt tenu pendant un clic (Alt+glisser) : pas de barre de menus au
     relachement d'Alt }
   AltArmed:=False;
   Exit;
  End;
  { bouton tenu sans mouvement : repetition (defilement automatique au
    bord du texte, fleches et pistes des barres de defilement) }
  If MouBtn and(KTicks-RepT>=0)Then Begin
   RepT:=KTicks+60;
   EvType:=2;EvMk:=7;EvMx:=MouCol;EvMy:=MouRow;EvSt:=KKbdCtl(0,0)and $0B;
   Exit;
  End;
  DosSleep(10);
 Until False;
End;

Function KShift:Boolean;Begin
 KShift:=(EvSt and 3)<>0;
End;

Function KCtrl:Boolean;Begin
 KCtrl:=(EvSt and 4)<>0;
End;

Function KAlt:Boolean;Begin
 KAlt:=(EvSt and 8)<>0;
End;

{ lettre d'une touche Alt+lettre (selon la disposition du clavier) }
Function AltLetter:Char;
Const
 Row1:String[10]='QWERTYUIOP';
 Row2:String[9]='ASDFGHJKL';
 Row3:String[7]='ZXCVBNM';
Var
 C:LongInt;
Begin
 AltLetter:=#0;
 If EvCh<>0 Then Exit;
 C:=0;
 If Not TestMode Then C:=KKbdCtl(8,EvSc);
 If(C>=Ord('a'))and(C<=Ord('z'))Then C:=C-32;
 If(C>=Ord('A'))and(C<=Ord('Z'))Then Begin
  AltLetter:=Chr(C);
  Exit;
 End;
 If(EvSc>=16)and(EvSc<=25)Then AltLetter:=Row1[EvSc-15] Else
 If(EvSc>=30)and(EvSc<=38)Then AltLetter:=Row2[EvSc-29] Else
 If(EvSc>=44)and(EvSc<=50)Then AltLetter:=Row3[EvSc-43];
End;

{ ==================================================================== }
{ Menus                                                                }
{ ==================================================================== }

Function MenuName(M:LongInt):String;Begin
 Case Language of
  _English:MenuName:=MainMenuEnglish[M-1];
  _Germany:MenuName:=MainMenuGermany[M-1];
  Else MenuName:=MainMenu[M-1];
 End;
End;

Function T3(Fr,En,Gr:String):String;Begin
 Case Language of
  _English:T3:=En;
  _Germany:T3:=Gr;
  Else T3:=Fr;
 End;
End;

{ articles des sous-menus du menu Edition : ceux du menu Edition du
  Bloc-notes (APPS/NOTEPAD.PAS, demandes 26 et 28), demande 291 }
Function SubItemName(M,Y:LongInt):String;
Var
 S:String;
Begin
 S:='';
 Case M of
  7:Case Y of
   0:S:=T3('Augmenter l''indentation','Increase indent','Einzug vergr'#148#225'ern');
   1:S:=T3('Diminuer l''indentation','Decrease indent','Einzug verkleinern');
  End;
  8:Case Y of
   0:S:=T3('MAJUSCULES','UPPERCASE','GROSSBUCHSTABEN');
   1:S:=T3('minuscules','lowercase','kleinbuchstaben');
   2:S:=T3('Premi'#138're Lettre En Majuscule','Proper Case','Erster Buchstabe Gross');
   3:S:=T3('Premi'#138're lettre de la phrase','Sentence case','Satzanfang gross');
   4:S:=T3('Inverser la casse','Invert case','Gross/klein umkehren');
   5:S:=T3('Casse al'#130'atoire','Random case','Zuf'#132'llig gross/klein');
  End;
  9:Case Y of
   0:S:=T3('Dupliquer la ligne actuelle','Duplicate current line','Zeile duplizieren');
   1:S:=T3('Supprimer les lignes en double','Remove duplicate lines','Doppelte Zeilen entfernen');
   2:S:=T3('Supprimer les doubles cons'#130'cutifs','Remove consecutive duplicates','Aufeinanderfolgende Doppelte entfernen');
   3:S:=T3('S'#130'parer en plusieurs lignes','Split lines','Zeilen teilen');
   4:S:=T3('Joindre plusieurs lignes','Join lines','Zeilen verbinden');
   5:S:=T3('D'#130'placer vers le haut','Move line up','Nach oben verschieben');
   6:S:=T3('D'#130'placer vers le bas','Move line down','Nach unten verschieben');
   8:S:=T3('Enlever les lignes vides','Remove empty lines','Leere Zeilen entfernen');
   9:S:=T3('Enlever les lignes vides (avec blancs)','Remove empty lines (with blanks)','Leere Zeilen (mit Leerzeichen)');
   10:S:=T3('Ins'#130'rer une ligne vide avant','Insert blank line above','Leerzeile dar'#129'ber einf'#129'gen');
   11:S:=T3('Ins'#130'rer une ligne vide apr'#138's','Insert blank line below','Leerzeile darunter einf'#129'gen');
   13:S:=T3('Inverser l''ordre des lignes','Reverse line order','Reihenfolge umkehren');
   14:S:=T3('Trier al'#130'atoirement','Randomize line order','Zuf'#132'llig sortieren');
   15:S:=T3('Trier les lignes','Sort lines','Zeilen sortieren');
  End;
  10:Case Y of
   0:S:=T3('Lexicographique croissant','Lexicographic ascending','Lexikografisch aufsteigend');
   1:S:=T3('Lexicographique sans casse croissant','Lexicographic, ignore case, ascending','Lexikografisch ohne Gross/klein auf.');
   2:S:=T3('Ordre d''entier croissant','Integer ascending','Ganzzahl aufsteigend');
   3:S:=T3('D'#130'cimal (virgule) croissant','Decimal (comma) ascending','Dezimal (Komma) aufsteigend');
   4:S:=T3('D'#130'cimal (point) croissant','Decimal (dot) ascending','Dezimal (Punkt) aufsteigend');
   6:S:=T3('Lexicographique d'#130'croissant','Lexicographic descending','Lexikografisch absteigend');
   7:S:=T3('Lexicographique sans casse d'#130'croissant','Lexicographic, ignore case, descending','Lexikografisch ohne Gross/klein abst.');
   8:S:=T3('Ordre d''entier d'#130'croissant','Integer descending','Ganzzahl absteigend');
   9:S:=T3('D'#130'cimal (virgule) d'#130'croissant','Decimal (comma) descending','Dezimal (Komma) absteigend');
   10:S:=T3('D'#130'cimal (point) d'#130'croissant','Decimal (dot) descending','Dezimal (Punkt) absteigend');
  End;
  11:Case Y of
   0:S:=T3('Commenter/D'#130'commenter','Toggle comment','Kommentar umschalten');
   1:S:=T3('Commenter les lignes','Comment lines','Zeilen auskommentieren');
   2:S:=T3('D'#130'commenter les lignes','Uncomment lines','Kommentar entfernen');
  End;
  12:Case Y of
   0:S:=T3('Supprimer les blancs en fin de ligne','Trim trailing space','Leerzeichen am Ende entfernen');
   1:S:=T3('Supprimer les blancs en d'#130'but de ligne','Trim leading space','Leerzeichen am Anfang entfernen');
   2:S:=T3('Supprimer les blancs au d'#130'but et '#133' la fin','Trim leading and trailing','Leerzeichen vorn und hinten entfernen');
   4:S:=T3('Tabulations en espaces','TAB to space','Tabulatoren in Leerzeichen');
   5:S:=T3('Espaces en tabulations (d'#130'but)','Space to TAB (leading)','Leerzeichen in Tabs (Anfang)');
   6:S:=T3('Espaces en tabulations (tout)','Space to TAB (all)','Leerzeichen in Tabs (alle)');
  End;
 End;
 SubItemName:=S;
End;

Function ItemName(M,Y:LongInt):String;
Var
 S:String;
Begin
 S:='';
 Case M of
  1:Case Language of
   _English:S:=SubMenuFileEnglish[Y];
   _Germany:S:=SubMenuFileGermany[Y];
   Else S:=SubMenuFile[Y];
  End;
  2:Case Language of
   _English:S:=SubMenuEditEnglish[Y];
   _Germany:S:=SubMenuEditGermany[Y];
   Else S:=SubMenuEdit[Y];
  End;
  3:Case Language of
   _English:S:=SubMenuSearchEnglish[Y];
   _Germany:S:=SubMenuSearchGermany[Y];
   Else S:=SubMenuSearch[Y];
  End;
  4:Case Language of
   _English:S:=SubMenuViewEnglish[Y];
   _Germany:S:=SubMenuViewGermany[Y];
   Else S:=SubMenuView[Y];
  End;
  5:Case Language of
   _English:S:=SubMenuOptionsEnglish[Y];
   _Germany:S:=SubMenuOptionsGermany[Y];
   Else S:=SubMenuOptions[Y];
  End;
  6:Case Language of
   _English:S:=SubMenuHelpEnglish[Y];
   _Germany:S:=SubMenuHelpGermany[Y];
   Else S:=SubMenuHelp[Y];
  End;
  Else S:=SubItemName(M,Y);
 End;
 ItemName:=S;
End;

{ sous-menu ouvert par l'article Y du menu M (0 : aucun) }
Function SubOf(M,Y:LongInt):LongInt;Begin
 SubOf:=0;
 If M=2 Then Begin
  Case Y of
   10:SubOf:=7;
   11:SubOf:=8;
   12:SubOf:=9;
   13:SubOf:=11;
   14:SubOf:=12;
  End;
 End
  Else
 If(M=9)and(Y=15)Then SubOf:=10;
End;

Function ItemKey(M,Y:LongInt):String;
Var
 S:String;
Begin
 S:='';
 Case M of
  2:Case Y of
   0:S:=T3('Ctrl+Z','Ctrl+Z','Strg+Z');
   2:S:=T3('Maj+Suppr','Shift+Del','Umschalt+Entf');
   3:S:=T3('Ctrl+Inser','Ctrl+Ins','Strg+Einfg');
   4:S:=T3('Maj+Inser','Shift+Ins','Umschalt+Einfg');
   5:S:=T3('Suppr','Del','Entf');
   7:S:=T3('Ctrl+A','Ctrl+A','Strg+A');
   8:S:='F5';
  End;
  3:If Y=1 Then S:='F3';
  4:If Y=0 Then S:='F6';
  6:If Y=0 Then S:='F1';
  7:Case Y of
   0:S:='Tab';
   1:S:=T3('Maj+Tab','Shift+Tab','Umschalt+Tab');
  End;
  8:Case Y of
   0:S:=T3('Ctrl+Maj+U','Ctrl+Shift+U','Strg+Umsch+U');
   1:S:=T3('Ctrl+U','Ctrl+U','Strg+U');
  End;
  9:Case Y of
   0:S:=T3('Ctrl+D','Ctrl+D','Strg+D');
   4:S:=T3('Ctrl+J','Ctrl+J','Strg+J');
   5:S:=T3('Ctrl+Maj+Haut','Ctrl+Shift+Up','Strg+Umsch+Auf');
   6:S:=T3('Ctrl+Maj+Bas','Ctrl+Shift+Down','Strg+Umsch+Ab');
  End;
  11:If Y=0 Then S:=T3('Ctrl+Q','Ctrl+Q','Strg+Q');
 End;
 ItemKey:=S;
End;

Function HasSel:Boolean;Begin
 HasSel:=SelOn and((SelL<>V[Act].Line)or(SelC<>V[Act].Col));
End;

{ lignes et colonnes du bloc (L1 <= L2, C1 <= C2 ; demande 280) }
Procedure BlkBounds(Var L1,L2,C1,C2:LongInt);Begin
 L1:=MinL(BkL1,BkL2);L2:=MaxL(BkL1,BkL2);
 C1:=MinL(BkC1,BkC2);C2:=MaxL(BkC1,BkC2);
End;

Function ItemEnabled(M,Y:LongInt):Boolean;Begin
 ItemEnabled:=True;
 If ItemName(M,Y)=''Then ItemEnabled:=False Else
 If(M=2)and(Y=0)Then ItemEnabled:=UOk Else
 If(M=2)and(Y in[2,3,5])Then ItemEnabled:=HasSel or BlkOn Else
 If(M=2)and(Y=4)Then ItemEnabled:=KTaskCtl(141,0,0,0)>0 Else
 If(M=3)and(Y=1)Then ItemEnabled:=FindStr<>'' Else
 If(M=4)and(Y=0)Then ItemEnabled:=(Not Split)and(TxtRows>=7) Else
 If(M=4)and(Y in[1,2])Then ItemEnabled:=Split;
End;

{ position (1..) de la lettre en surbrillance d'un article : la premiere
  lettre qui n'est pas deja prise par un article precedent du menu }
Function HotPos(M,Y:LongInt):LongInt;
Var
 Used:Array[0..255]of Boolean;
 K,J,P:LongInt;
 S:String;
 C:Char;
Begin
 FillChar(Used,SizeOf(Used),0);
 P:=0;
 For K:=0 to Y do Begin
  S:=ItemName(M,K);
  P:=0;
  For J:=1 to Length(S)do Begin
   C:=UpC(S[J]);
   If(P=0)and(C in['A'..'Z'])and Not Used[Ord(C)]Then P:=J;
  End;
  If P>0 Then Used[Ord(UpC(S[P]))]:=True;
 End;
 HotPos:=P;
End;

Function MenuTitleX(M:LongInt):LongInt;
Var
 X,K:LongInt;
Begin
 X:=3;
 For K:=1 to M-1 do X:=X+Length(MenuName(K))+2;
 MenuTitleX:=X;
End;

Function MenuInnerW(M:LongInt):LongInt;
Var
 W,Y,L:LongInt;
Begin
 W:=MenuMinW[M];
 For Y:=0 to YMenuMax[M]do Begin
  L:=Length(ItemName(M,Y))+2;
  If ItemKey(M,Y)<>''Then L:=L+Length(ItemKey(M,Y))+3;
  If SubOf(M,Y)>0 Then L:=L+3;
  If L>W Then W:=L;
 End;
 MenuInnerW:=W;
End;

Function MenuBoxX(M:LongInt):LongInt;
Var
 X:LongInt;
Begin
 X:=MenuTitleX(M);
 If X+MenuInnerW(M)+2>ScrW Then X:=ScrW-MenuInnerW(M)-2;
 If X<0 Then X:=0;
 MenuBoxX:=X;
End;

Procedure ShowMenu(Sel:LongInt);
Var
 K,X:LongInt;
 A:Byte;
 S:String;
Begin
 Box(0,0,ScrW-1,0,$70);
 For K:=1 to 6 do Begin
  X:=MenuTitleX(K);
  S:=' '+MenuName(K)+' ';
  If K=Sel Then A:=$0F Else A:=$70;
  PutS(X,0,S,A);
  If(Sel>0)and(K<>Sel)Then PutC(X+1,0,S[2],$7F);
 End;
End;

{ article Y du menu M dans la boite dont le coin haut gauche est (X, Y0)
  (Sel : article en surbrillance, -1 aucun) ; un article qui ouvre un
  sous-menu finit par une fleche }
Procedure MenuItemAt(M,Y,Sel,X,Y0:LongInt);
Var
 W,P,R:LongInt;
 S,Key:String;
 A:Byte;
 En:Boolean;
Begin
 W:=MenuInnerW(M);R:=Y0+1+Y;
 S:=ItemName(M,Y);
 If S=''Then Begin
  PutC(X,R,BoxCh(6),$70);
  PutS(X+1,R,DuplicateString(BoxCh(0),W),$70);
  PutC(X+W+1,R,BoxCh(7),$70);
  Exit;
 End;
 En:=ItemEnabled(M,Y);
 If Y=Sel Then A:=$0F Else If En Then A:=$70 Else A:=$78;
 Key:=ItemKey(M,Y);
 PutS(X+1,R,' '+PadRight(S,W-1),A);
 If Key<>''Then PutS(X+W-Length(Key),R,Key,A);
 If SubOf(M,Y)>0 Then Begin
  If ShowASCII128 Then PutC(X+W-1,R,'>',A)Else PutC(X+W-1,R,#16,A);
 End;
 P:=HotPos(M,Y);
 If En and(P>0)and(Y<>Sel)Then PutC(X+1+P,R,S[P],$7F);
End;

Procedure MenuBoxAt(M,Sel,X,Y0:LongInt);
Var
 W,Y:LongInt;
Begin
 W:=MenuInnerW(M);
 Box(X,Y0,X+W+1,Y0+2+YMenuMax[M],$70);
 FrameEmpty(X,Y0,X+W+1,Y0+2+YMenuMax[M],$70);
 For Y:=0 to YMenuMax[M]do MenuItemAt(M,Y,Sel,X,Y0);
End;

Function MenuAtX(X:LongInt):LongInt;
Var
 K,X0:LongInt;
Begin
 MenuAtX:=0;
 For K:=1 to 6 do Begin
  X0:=MenuTitleX(K);
  If(X>=X0)and(X<X0+Length(MenuName(K))+2)Then MenuAtX:=K;
 End;
End;

Function MenuByLetter(C:Char):LongInt;
Var
 K:LongInt;
Begin
 MenuByLetter:=0;
 For K:=1 to 6 do If UpC(MenuName(K)[1])=C Then Begin
  MenuByLetter:=K;
  Exit;
 End;
 { touches de l'original : Alt+S Recherche, Alt+A et Alt+H Aide }
 If C='S'Then MenuByLetter:=3 Else
 If(C='A')or(C='H')Then MenuByLetter:=6 Else
 If C='D'Then MenuByLetter:=1;
End;

Function NextItem(M,Y,Dir:LongInt):LongInt;
Var
 K:LongInt;
Begin
 K:=0;
 Repeat
  Y:=Y+Dir;
  If Y<0 Then Y:=YMenuMax[M];
  If Y>YMenuMax[M]Then Y:=0;
  Inc(K);
 Until(ItemName(M,Y)<>'')or(K>20);
 NextItem:=Y;
End;

{ menus ouverts (MnDep + 1 niveaux) : niveau 0 le menu de la barre,
  niveaux suivants les sous-menus en cascade ; menu, article choisi
  (-1 : aucun), colonne et ligne du coin haut gauche de chaque boite }
Var
 MnM,MnY,MnX,MnT:Array[0..3]of LongInt;
 MnDep:LongInt;

{ place la boite du niveau L : sous son titre (niveau 0), sinon a droite
  de la boite du niveau precedent (a gauche s'il n'y a pas la place), le
  premier article en face de l'article qui l'ouvre, sans passer sous la
  ligne d'etat }
{ position (colonne X du cadre, ligne T du cadre) du sous-menu M ouvert
  par l'article PY du menu PM place en PX, PT : a droite du menu parent,
  sinon a gauche, sinon contre le bord ; premier article en face de
  l'article parent, sans depasser le bas de l'ecran }
Procedure MenuPos(M,PM,PX,PT,PY:LongInt;Var X,T:LongInt);
Var
 W,WP,R:LongInt;
Begin
 W:=MenuInnerW(M);WP:=MenuInnerW(PM);
 X:=PX+WP+2;
 If X+W+1>ScrW-1 Then X:=PX-W-2;
 If X<0 Then X:=ScrW-W-2;
 If X<0 Then X:=0;
 T:=PT+PY;
 If T+YMenuMax[M]+2>ScrH-2 Then T:=ScrH-4-YMenuMax[M];
 If T<1 Then T:=1;
 { sous-menu par-dessus son menu parent (ecran trop etroit) : l'article
   parent reste visible, le sous-menu va au-dessus ou au-dessous de lui
   s'il y a la place }
 R:=PT+1+PY;
 If(X<PX+WP+2)and(X+W+2>PX)and(R>=T)and(R<=T+YMenuMax[M]+2)Then Begin
  If R-YMenuMax[M]-3>=1 Then T:=R-YMenuMax[M]-3 Else
  If R+1+YMenuMax[M]+2<=ScrH-2 Then T:=R+1;
 End;
End;

Procedure MenuPlace(L:LongInt);Begin
 If L=0 Then Begin
  MnX[0]:=MenuBoxX(MnM[0]);MnT[0]:=1;
  Exit;
 End;
 MenuPos(MnM[L],MnM[L-1],MnX[L-1],MnT[L-1],MnY[L-1],MnX[L],MnT[L]);
End;

Procedure MenuOpenSub(L:LongInt);Begin
 If(L>=3)or(MnY[L]<0)or(SubOf(MnM[L],MnY[L])=0)Then Exit;
 MnDep:=L+1;
 MnM[MnDep]:=SubOf(MnM[L],MnY[L]);
 MnY[MnDep]:=-1;
 MenuPlace(MnDep);
End;

{ boite de menu sous la cellule (X, Y) : rend son niveau (-1 : aucune) ;
  It : article sous la cellule (-2 : cadre ou separateur) }
Function MenuHit(X,Y:LongInt;Var It:LongInt):LongInt;
Var
 L,W,M:LongInt;
Begin
 MenuHit:=-1;It:=-2;
 For L:=MnDep downto 0 do Begin
  M:=MnM[L];W:=MenuInnerW(M);
  If(X>=MnX[L])and(X<=MnX[L]+W+1)and(Y>=MnT[L])and(Y<=MnT[L]+2+YMenuMax[M])Then Begin
   MenuHit:=L;
   If(X>MnX[L])and(X<=MnX[L]+W)and(Y>MnT[L])and(Y<=MnT[L]+1+YMenuMax[M])Then
    If ItemName(M,Y-MnT[L]-1)<>''Then It:=Y-MnT[L]-1;
   Exit;
  End;
 End;
End;

{ menu ouvert : rend le code de la commande (menu * 100 + article) ou 0 ;
  ByMouse : ouvert par un clic (aucun article choisi avant le survol) }
Function RunMenu(M:LongInt;ByMouse:Boolean):LongInt;
Var
 R,K,L,It,Tl:LongInt;
 Done,Dragged,OldHover:Boolean;
 C:Char;
Begin
 R:=0;Done:=False;Dragged:=False;
 MnDep:=0;MnM[0]:=M;
 If ByMouse Then MnY[0]:=-1 Else MnY[0]:=0;
 MenuPlace(0);
 OldHover:=WantHover;WantHover:=True;HovX:=-1;HovY:=-1;
 PushScr;
 Repeat
  TopScr;
  ShowMenu(MnM[0]);
  For L:=0 to MnDep do MenuBoxAt(MnM[L],MnY[L],MnX[L],MnT[L]);
  CurOn:=False;
  WaitEvent;
  L:=MnDep;
  If EvType=1 Then Begin
   If EvCh=0 Then Begin
    C:=#0;
    If KAlt Then C:=AltLetter;
    If(C<>#0)and(MenuByLetter(C)>0)Then Begin
     MnDep:=0;MnM[0]:=MenuByLetter(C);MnY[0]:=0;MenuPlace(0);
    End
     Else
    Case EvSc of
     kAltAlone,kF10:Done:=True;
     kLeft:If L>0 Then Dec(MnDep)Else Begin
      If MnM[0]>1 Then Dec(MnM[0])Else MnM[0]:=6;
      MnY[0]:=0;MenuPlace(0);
     End;
     kRight:If(MnY[L]>=0)and(SubOf(MnM[L],MnY[L])>0)Then Begin
      MenuOpenSub(L);
      MnY[MnDep]:=NextItem(MnM[MnDep],-1,1);
     End
      Else
     Begin
      MnDep:=0;
      If MnM[0]<6 Then Inc(MnM[0])Else MnM[0]:=1;
      MnY[0]:=0;MenuPlace(0);
     End;
     kUp:MnY[L]:=NextItem(MnM[L],MnY[L],-1);
     kDown:MnY[L]:=NextItem(MnM[L],MnY[L],1);
     kHome:MnY[L]:=NextItem(MnM[L],-1,1);
     kEnd:MnY[L]:=NextItem(MnM[L],YMenuMax[MnM[L]]+1,-1);
     kCheck:Done:=True;
    End;
   End
    Else
   Case EvCh of
    27:If L>0 Then Dec(MnDep)Else Done:=True;
    13:If MnY[L]>=0 Then Begin
     If SubOf(MnM[L],MnY[L])>0 Then Begin
      MenuOpenSub(L);
      MnY[MnDep]:=NextItem(MnM[MnDep],-1,1);
     End
      Else
     If ItemEnabled(MnM[L],MnY[L])Then Begin
      R:=MnM[L]*100+MnY[L];Done:=True;
     End
      Else
     Beep;
    End;
    Else Begin
     { lettre en surbrillance d'un article du menu le plus a droite }
     C:=UpC(Chr(EvCh));
     For K:=0 to YMenuMax[MnM[L]]do Begin
      If(Not Done)and(MnDep=L)and(HotPos(MnM[L],K)>0)and ItemEnabled(MnM[L],K)Then
      If UpC(ItemName(MnM[L],K)[HotPos(MnM[L],K)])=C Then Begin
       MnY[L]:=K;
       If SubOf(MnM[L],K)>0 Then Begin
        MenuOpenSub(L);
        MnY[MnDep]:=NextItem(MnM[MnDep],-1,1);
       End
        Else
       Begin
        R:=MnM[L]*100+K;Done:=True;
       End;
      End;
     End;
    End;
   End;
  End
   Else
  If(EvType=2)and(EvMk in[1,2,3,6,8])Then Begin
   { souris (demande 290) : le survol ou le glisser met l'article sous le
     pointeur en surbrillance et ouvre son sous-menu ; sur la barre, il
     ouvre le menu du titre ; relacher sur un article le choisit ; un
     clic sur le titre du menu ouvert ou hors des menus les ferme, comme
     un relachement hors des menus apres un glisser }
   If EvMk=2 Then Dragged:=True;
   If EvMk in[1,6]Then Dragged:=False;
   Tl:=0;
   If EvMy=0 Then Tl:=MenuAtX(EvMx);
   L:=MenuHit(EvMx,EvMy,It);
   If Tl>0 Then Begin
    If(EvMk in[1,6])and(Tl=MnM[0])Then Done:=True Else
    If(Tl<>MnM[0])and(EvMk<>3)Then Begin
     MnDep:=0;MnM[0]:=Tl;MnY[0]:=-1;MenuPlace(0);
    End;
   End
    Else
   If L>=0 Then Begin
    If It>=0 Then Begin
     If Not((L<MnDep)and(It=MnY[L]))Then MnDep:=L;
     MnY[L]:=It;
     If SubOf(MnM[L],It)>0 Then Begin
      If MnDep=L Then MenuOpenSub(L);
     End
      Else
     If(EvMk=3)and ItemEnabled(MnM[L],It)Then Begin
      R:=MnM[L]*100+It;Done:=True;
     End;
    End;
   End
    Else
   If EvMk in[1,6]Then Done:=True Else
   If(EvMk=3)and Dragged Then Done:=True;
  End;
 Until Done;
 WantHover:=OldHover;
 PopScr;
 RunMenu:=R;
End;

{ ==================================================================== }
{ Boites de dialogue (mode texte)                                      }
{ ==================================================================== }

{ essais (/TEST) : verification ou evenements ajoutes pendant une boite }
Procedure TestCheck(Id:LongInt);Forward;

Procedure DlgInit(Title:String;W,H:LongInt);Begin
 DlgTitle:=Title;
 If W>ScrW-2 Then W:=ScrW-2;
 If H>ScrH-2 Then H:=ScrH-2;
 DlgW:=W;DlgH:=H;
 DlgX:=(ScrW-W)div 2;
 If DlgForceY>=0 Then DlgY:=DlgForceY Else DlgY:=(ScrH-H)div 2;
 If DlgY+H>ScrH Then DlgY:=ScrH-H;
 NCtl:=0;Focus:=-1;DefBtn:=-1;DlgLinkInput:=-1;
End;

Function AddCtl(Kind,X,Y,W:LongInt;Text:String):LongInt;Begin
 AddCtl:=-1;
 If NCtl>=MaxCtl Then Exit;
 CK[NCtl]:=Kind;CX[NCtl]:=X;CY[NCtl]:=Y;CW[NCtl]:=W;CHt[NCtl]:=1;
 CT[NCtl]:=Text;CV[NCtl]:=0;CP[NCtl]:=Length(Text);CS[NCtl]:=0;
 If(Focus<0)and(Kind in[ckInput,ckCheck,ckButton,ckList,ckChoice,ckRadio])Then Focus:=NCtl;
 If(Kind=ckButton)and(DefBtn<0)Then DefBtn:=NCtl;
 AddCtl:=NCtl;
 Inc(NCtl);
End;

Function ButtonText(K:LongInt):String;Begin
 ButtonText:='< '+CT[K]+' >';
End;

{ boutons centres sur la ligne Y (textes separes par |) }
Procedure AddButtons(Y:LongInt;S:String);
Var
 Names:Array[0..5]of String[30];
 N,J,Tot,X:LongInt;
Begin
 N:=0;
 While(S<>'')and(N<6)do Begin
  J:=Pos('|',S);
  If J=0 Then J:=Length(S)+1;
  Names[N]:=Copy(S,1,J-1);
  Delete(S,1,J);
  Inc(N);
 End;
 Tot:=0;
 For J:=0 to N-1 do Tot:=Tot+Length(Names[J])+4;
 Tot:=Tot+(N-1)*3;
 X:=(DlgW-Tot)div 2;
 If X<1 Then X:=1;
 For J:=0 to N-1 do Begin
  AddCtl(ckButton,X,Y,Length(Names[J])+4,Names[J]);
  X:=X+Length(Names[J])+4+3;
 End;
End;

Function ChoiceText(K:LongInt):String;Begin
 If Language=_English Then ChoiceText:=ColorNameEnglish[CV[K]and 15]
                      Else ChoiceText:=ColorName[CV[K]and 15];
End;

Procedure DrawDlg;
Var
 K,J,X,Y,W,L,Top:LongInt;
 S:String;
 A:Byte;
Begin
 TopScr;
 Box(DlgX,DlgY,DlgX+DlgW-1,DlgY+DlgH-1,$70);
 FrameEmpty(DlgX,DlgY,DlgX+DlgW-1,DlgY+DlgH-1,$70);
 If DlgTitle<>''Then Begin
  S:=' '+DlgTitle+' ';
  PutS(DlgX+(DlgW-Length(S))div 2,DlgY,S,$70);
 End;
 CurOn:=False;
 For K:=0 to NCtl-1 do Begin
  X:=DlgX+CX[K];Y:=DlgY+CY[K];W:=CW[K];
  Case CK[K]of
   ckLabel:PutS(X,Y,Copy(CT[K],1,W),$70);
   ckInput:Begin
    If CP[K]<CS[K]Then CS[K]:=CP[K];
    If CP[K]>CS[K]+W-1 Then CS[K]:=CP[K]-W+1;
    PutS(X,Y,PadRight(Copy(CT[K],CS[K]+1,W),W),$07);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+CP[K]-CS[K];CurY:=Y;
    End;
   End;
   ckCheck:Begin
    If CV[K]<>0 Then S:='[X] ' Else S:='[ ] ';
    If K=Focus Then A:=$7F Else A:=$70;
    PutS(X,Y,S,$70);
    PutS(X+4,Y,CT[K],A);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+1;CurY:=Y;
    End;
   End;
   ckRadio:Begin
    If CV[K]<>0 Then S:='(*) ' Else S:='( ) ';
    If K=Focus Then A:=$7F Else A:=$70;
    PutS(X,Y,S,$70);
    PutS(X+4,Y,CT[K],A);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+1;CurY:=Y;
    End;
   End;
   ckButton:Begin
    If K=Focus Then A:=$7F Else A:=$70;
    PutS(X,Y,ButtonText(K),A);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+2;CurY:=Y;
    End;
   End;
   ckChoice:Begin
    S:=' '+#17+' '+PadRight(ChoiceText(K),W-6)+' '+#16+' ';
    If K=Focus Then A:=$0F Else A:=$07;
    PutS(X,Y,S,A);
   End;
   ckSample:Begin
    { apercu : couleurs des deux premiers choix }
    A:=$07;
    For J:=0 to NCtl-1 do If CK[J]=ckChoice Then Begin
     If CS[J]=0 Then A:=(A and $F0)or(CV[J]and 15)
                Else A:=(A and $0F)or((CV[J]and 15)shl 4);
    End;
    PutS(X,Y,PadRight(' '+CT[K],W),A);
   End;
   ckList:Begin
    FrameEmpty(X-1,Y-1,X+W,Y+CHt[K],$70);
    Top:=CS[K];
    If CV[K]<Top Then Top:=CV[K];
    If CV[K]>=Top+CHt[K]Then Top:=CV[K]-CHt[K]+1;
    If Top<0 Then Top:=0;
    CS[K]:=Top;
    For J:=0 to CHt[K]-1 do Begin
     L:=Top+J;
     If L<NLI Then S:=LI[L] Else S:='';
     If(L=CV[K])and(L<NLI)Then Begin
      If K=Focus Then A:=$07 Else A:=$0F;
     End
      Else
     A:=$70;
     PutS(X,Y+J,PadRight(' '+Copy(S,1,W-1),W),A);
    End;
    { barre de defilement de la liste (souris) dans le cadre de droite }
    If(NLI>CHt[K])and(CHt[K]>=2)Then DrawSb(True,X+W,Y,Y+CHt[K]-1,CV[K],NLI-1,$70);
   End;
  End;
 End;
End;

Function Focusable(K:LongInt):Boolean;Begin
 Focusable:=CK[K]in[ckInput,ckCheck,ckButton,ckList,ckChoice,ckRadio];
End;

Procedure FocusMove(Dir:LongInt);
Var
 K,N:LongInt;
Begin
 If NCtl=0 Then Exit;
 K:=Focus;N:=0;
 Repeat
  K:=K+Dir;
  If K<0 Then K:=NCtl-1;
  If K>=NCtl Then K:=0;
  Inc(N);
 Until Focusable(K)or(N>NCtl);
 Focus:=K;
End;

Procedure ListChanged(K:LongInt);Begin
 If(DlgLinkInput>=0)and(CV[K]>=0)and(CV[K]<NLI)and Not LIDir[CV[K]]Then Begin
  CT[DlgLinkInput]:=LI[CV[K]];
  CP[DlgLinkInput]:=Length(CT[DlgLinkInput]);
 End;
End;

Procedure RadioSet(K:LongInt);
Var
 J:LongInt;
Begin
 For J:=0 to NCtl-1 do If(CK[J]=ckRadio)and(CS[J]=CS[K])Then CV[J]:=0;
 CV[K]:=1;
End;

{ controle de la boite sous la cellule (X, Y) de l'ecran, ou -1 }
Function CtlAt(X,Y:LongInt):LongInt;
Var
 K,X0,Y0,W:LongInt;
Begin
 CtlAt:=-1;
 For K:=0 to NCtl-1 do If Focusable(K)Then Begin
  X0:=DlgX+CX[K];Y0:=DlgY+CY[K];
  Case CK[K]of
   ckCheck,ckRadio:W:=4+Length(CT[K]);
   ckList:W:=CW[K]+1;  { avec la barre de defilement }
   Else W:=CW[K];
  End;
  If(Y>=Y0)and(Y<Y0+CHt[K])and(X>=X0)and(X<X0+W)Then CtlAt:=K;
 End;
End;

{ liste K : barre de defilement sous la cellule (X, Y) (partie 1 a 5) }
Function ListSbPart(K,X,Y:LongInt):LongInt;Begin
 ListSbPart:=0;
 If(NLI<=CHt[K])or(CHt[K]<2)or(X<>DlgX+CX[K]+CW[K])Then Exit;
 ListSbPart:=SbPart(Y,DlgY+CY[K],DlgY+CY[K]+CHt[K]-1,CV[K],NLI-1);
End;

Procedure ListSbDo(K,Part:LongInt);
Var
 J:LongInt;
Begin
 J:=CV[K];
 Case Part of
  1:If CV[K]>0 Then Dec(CV[K]);
  2:CV[K]:=MaxL(0,CV[K]-CHt[K]+1);
  4:CV[K]:=MaxL(0,MinL(NLI-1,CV[K]+CHt[K]-1));
  5:If CV[K]<NLI-1 Then Inc(CV[K]);
 End;
 If J<>CV[K]Then ListChanged(K);
End;

{ souris dans une boite : boutons (relacher sur le bouton enfonce),
  cases a cocher, boutons radio, choix (fleches), champs (curseur),
  listes (clic, glisser, double clic = Entree, barre de defilement,
  molette) ; hors de la boite : rien (boite modale) }
Procedure DlgMouse(Var R:LongInt;Var Done:Boolean);
Var
 K,J,P,X0:LongInt;
Begin
 Case EvMk of
  1,6:Begin
   BtnDown:=-1;ListDrag:=-1;ListHeld:=0;
   K:=CtlAt(EvMx,EvMy);
   If K<0 Then Exit;
   Focus:=K;
   X0:=DlgX+CX[K];
   Case CK[K]of
    ckButton:BtnDown:=K;
    ckCheck:CV[K]:=1-CV[K];
    ckRadio:RadioSet(K);
    ckChoice:Begin
     { fleche de gauche : couleur precedente, ailleurs : suivante }
     If EvMx<X0+3 Then CV[K]:=(CV[K]+15)and 15 Else CV[K]:=(CV[K]+1)and 15;
    End;
    ckInput:CP[K]:=MinL(Length(CT[K]),CS[K]+EvMx-X0);
    ckList:Begin
     P:=ListSbPart(K,EvMx,EvMy);
     If P=3 Then ListDrag:=K Else
     If P>0 Then Begin
      ListSbDo(K,P);ListHeld:=P;ListDrag:=K;
     End
      Else
     If EvMx<X0+CW[K]Then Begin
      J:=CS[K]+EvMy-DlgY-CY[K];
      If J<NLI Then Begin
       CV[K]:=J;
       ListChanged(K);
       ListDrag:=K;
       If EvMk=6 Then Begin
        R:=DlgList;Done:=True;
       End;
      End;
     End;
    End;
   End;
  End;
  2,7:If(ListDrag>=0)and(ListDrag<NCtl)Then Begin
   K:=ListDrag;
   If ListHeld>0 Then Begin
    { fleche ou piste tenue : repetition tant que la souris y reste }
    If(EvMk=7)and(ListSbPart(K,EvMx,EvMy)=ListHeld)Then ListSbDo(K,ListHeld);
   End
    Else
   If EvMx=DlgX+CX[K]+CW[K]Then Begin
    { curseur de la barre glisse }
    J:=CV[K];
    CV[K]:=SbValue(EvMy,DlgY+CY[K],DlgY+CY[K]+CHt[K]-1,NLI-1);
    If J<>CV[K]Then ListChanged(K);
   End
    Else
   Begin
    { glisser dans la liste : l'entree suit, defilement au bord }
    J:=CV[K];
    If EvMy<DlgY+CY[K]Then Begin
     If CV[K]>0 Then Dec(CV[K]);
    End
     Else
    If EvMy>=DlgY+CY[K]+CHt[K]Then Begin
     If CV[K]<NLI-1 Then Inc(CV[K]);
    End
     Else
    If EvMk=2 Then CV[K]:=MaxL(0,MinL(NLI-1,CS[K]+EvMy-DlgY-CY[K]));
    If J<>CV[K]Then ListChanged(K);
   End;
  End;
  3:Begin
   If(BtnDown>=0)and(CtlAt(EvMx,EvMy)=BtnDown)Then Begin
    R:=BtnDown;Done:=True;
   End;
   BtnDown:=-1;ListDrag:=-1;ListHeld:=0;
  End;
  4,5:Begin
   K:=CtlAt(EvMx,EvMy);
   If K<0 Then K:=Focus Else If CK[K]<>ckList Then K:=Focus;
   If K>=0 Then If CK[K]=ckList Then Begin
    If EvMk=4 Then CV[K]:=MaxL(0,CV[K]-3)Else CV[K]:=MaxL(0,MinL(NLI-1,CV[K]+3));
    ListChanged(K);
   End;
  End;
 End;
End;

{ boucle de la boite : rend le numero du bouton, DlgList ou -1 (Echap) }
Function DlgRun:LongInt;
Var
 R,K,J:LongInt;
 Done:Boolean;
 C:Char;
Begin
 R:=-1;Done:=False;
 BtnDown:=-1;ListDrag:=-1;ListHeld:=0;
 PushScr;
 Repeat
  DrawDlg;
  WaitEvent;
  If(EvType=1)and(Focus>=0)Then Begin
   K:=Focus;
   If(EvCh=0)and(EvSc=kCheck)and(EvSt>=100)Then TestCheck(EvSt)Else
   If(EvCh=0)and(EvSc=kCheck)Then Done:=True Else
   If EvCh=27 Then Done:=True Else
   If EvCh=9 Then FocusMove(1)Else
   If(EvCh=0)and(EvSc=kShTab)Then FocusMove(-1)Else
   If EvCh=13 Then Begin
    If CK[K]=ckButton Then R:=K Else
    If CK[K]=ckList Then R:=DlgList Else R:=DefBtn;
    Done:=True;
   End
    Else
   Case CK[K]of
    ckInput:If EvCh=0 Then Begin
     Case EvSc of
      kLeft:If CP[K]>0 Then Dec(CP[K]);
      kRight:If CP[K]<Length(CT[K])Then Inc(CP[K]);
      kHome:CP[K]:=0;
      kEnd:CP[K]:=Length(CT[K]);
      kDel:If CP[K]<Length(CT[K])Then Delete(CT[K],CP[K]+1,1);
      kUp:FocusMove(-1);
      kDown:FocusMove(1);
     End;
    End
     Else
    If EvCh=8 Then Begin
     If CP[K]>0 Then Begin
      Delete(CT[K],CP[K],1);
      Dec(CP[K]);
     End;
    End
     Else
    If EvCh=25 Then Begin
     CT[K]:='';CP[K]:=0;
    End
     Else
    If(EvCh>=32)and(Length(CT[K])<MaxLineLen)Then Begin
     Insert(Chr(EvCh),CT[K],CP[K]+1);
     Inc(CP[K]);
    End;
    ckList:If EvCh=0 Then Begin
     J:=CV[K];
     Case EvSc of
      kUp:If CV[K]>0 Then Dec(CV[K]);
      kDown:If CV[K]<NLI-1 Then Inc(CV[K]);
      kPgUp:CV[K]:=MaxL(0,CV[K]-CHt[K]+1);
      kPgDn:CV[K]:=MaxL(0,MinL(NLI-1,CV[K]+CHt[K]-1));
      kHome:CV[K]:=0;
      kEnd:CV[K]:=MaxL(0,NLI-1);
     End;
     If J<>CV[K]Then ListChanged(K);
    End
     Else
    If EvCh>32 Then Begin
     { premiere entree qui commence par la lettre }
     C:=UpC(Chr(EvCh));
     For J:=NLI-1 downto 0 do If(Length(LI[J])>0)and(UpC(LI[J][1])=C)Then CV[K]:=J;
     ListChanged(K);
    End;
    ckChoice:If EvCh=0 Then Begin
     Case EvSc of
      kLeft,kUp:CV[K]:=(CV[K]+15)and 15;
      kRight,kDown:CV[K]:=(CV[K]+1)and 15;
     End;
    End
     Else
    If EvCh=32 Then CV[K]:=(CV[K]+1)and 15;
    ckCheck:If EvCh=32 Then CV[K]:=1-CV[K] Else
            If(EvCh=0)and(EvSc in[kUp,kLeft])Then FocusMove(-1)Else
            If(EvCh=0)and(EvSc in[kDown,kRight])Then FocusMove(1);
    ckRadio:If EvCh=32 Then RadioSet(K) Else
            If(EvCh=0)and(EvSc in[kUp,kLeft])Then Begin FocusMove(-1);If CK[Focus]=ckRadio Then RadioSet(Focus);End Else
            If(EvCh=0)and(EvSc in[kDown,kRight])Then Begin FocusMove(1);If CK[Focus]=ckRadio Then RadioSet(Focus);End;
    ckButton:If EvCh=32 Then Begin
     R:=K;Done:=True;
    End
     Else
    If(EvCh=0)and(EvSc in[kLeft,kUp])Then FocusMove(-1)Else
    If(EvCh=0)and(EvSc in[kRight,kDown])Then FocusMove(1)Else
    If EvCh>32 Then Begin
     { lettre : bouton dont le texte commence par cette lettre }
     C:=UpC(Chr(EvCh));
     For J:=0 to NCtl-1 do If(CK[J]=ckButton)and(UpC(CT[J][1])=C)Then Begin
      R:=J;Done:=True;
     End;
    End;
   End;
  End
   Else
  If EvType=2 Then DlgMouse(R,Done);
 Until Done;
 PopScr;
 CurOn:=False;
 DlgRun:=R;
End;

{ boite de message : rend le numero du bouton (0..) ou -1 }
Function MsgBox(Title,L1,L2,Buttons:String):LongInt;
Var
 W,R,First:LongInt;
Begin
 W:=MaxL(Length(L1),Length(L2))+6;
 If W<Length(Buttons)+14 Then W:=Length(Buttons)+14;
 If W<30 Then W:=30;
 If L2<>''Then DlgInit(Title,W,7)Else DlgInit(Title,W,6);
 AddCtl(ckLabel,(W-Length(L1))div 2,2,Length(L1),L1);
 If L2<>''Then Begin
  AddCtl(ckLabel,(W-Length(L2))div 2,3,Length(L2),L2);
  First:=NCtl;
  AddButtons(5,Buttons);
 End
  Else
 Begin
  First:=NCtl;
  AddButtons(4,Buttons);
 End;
 R:=DlgRun;
 If R>=0 Then R:=R-First;
 MsgBox:=R;
End;

Procedure ErrorBox(L1,L2:String);Begin
 MsgBox('EDIT',L1,L2,'OK');
End;

{ ==================================================================== }
{ Dessin de l'editeur                                                  }
{ ==================================================================== }

Function SelAttr:Byte;Begin
 SelAttr:=((TxtAttr and $0F)shl 4)or((TxtAttr shr 4)and $0F);
End;

Procedure SelNorm(Var L1,C1,L2,C2:LongInt);Begin
 L1:=SelL;C1:=SelC;L2:=V[Act].Line;C2:=V[Act].Col;
 If(L2<L1)or((L2=L1)and(C2<C1))Then Begin
  L1:=V[Act].Line;C1:=V[Act].Col;L2:=SelL;C2:=SelC;
 End;
End;

Function DocTitle:String;Begin
 If FileName=''Then DocTitle:=T('SANSNOM1','UNTITLED1')
               Else DocTitle:=StrToUpper(BaseName(FileName));
End;

Procedure DrawTitleBar(Y:LongInt;Junction:Boolean);
Var
 S:String;
Begin
 If Junction Then PutC(0,Y,BoxCh(6),TxtAttr)Else PutC(0,Y,BoxCh(2),TxtAttr);
 PutS(1,Y,DuplicateString(BoxCh(0),ScrW-2),TxtAttr);
 If Junction Then PutC(ScrW-1,Y,BoxCh(7),TxtAttr)Else PutC(ScrW-1,Y,BoxCh(3),TxtAttr);
 S:=' '+DocTitle+' ';
 PutS((ScrW-Length(S))div 2,Y,S,$70);
 If Modified Then PutC(2,Y,'*',TxtAttr);
End;

Procedure DrawPane(N:LongInt);
Var
 R,X,Y,L,C,B,WT,L1,C1,L2,C2,Len,BL1,BL2,BC1,BC2:LongInt;
 Sel,InS,Blk:Boolean;
 Q:PLine;
 A,SA:Byte;
 Ch:Char;
Begin
 WT:=ScrW-2;
 Sel:=(N=Act)and HasSel;
 If Sel Then SelNorm(L1,C1,L2,C2);
 { bloc (demande 280) : rectangle en video inverse ; un bloc de largeur
   nulle montre sa colonne }
 Blk:=(N=Act)and BlkOn;
 If Blk Then Begin
  BlkBounds(BL1,BL2,BC1,BC2);
  If BC1=BC2 Then Inc(BC2);
 End;
 SA:=SelAttr;
 For R:=0 to V[N].H-1 do Begin
  Y:=V[N].Y0+R;
  L:=V[N].Top+R;
  PutC(0,Y,BoxCh(1),TxtAttr);
  PutC(ScrW-1,Y,BoxCh(1),TxtAttr);
  { la ligne est lue sur place (demande 292 : plus de copie par GetLn) }
  Q:=Nil;
  If L<NLines Then Q:=Lines^[L];
  Len:=0;
  If Q<>Nil Then Len:=Ord(Q^[0]);
  B:=Y*ScrW+1;
  For X:=0 to WT-1 do Begin
   C:=V[N].Left+X;
   If C<Len Then Ch:=Q^[C+1]Else Ch:=' ';
   A:=TxtAttr;
   If Sel and(L<NLines)and(L>=L1)and(L<=L2)Then Begin
    If L1=L2 Then InS:=(C>=C1)and(C<C2) Else
    If L=L1 Then InS:=C>=C1 Else
    If L=L2 Then InS:=C<C2 Else InS:=True;
    If InS Then A:=SA;
   End;
   If Blk and(L>=BL1)and(L<=BL2)and(C>=BC1)and(C<BC2)Then A:=SA;
   Scr[B+X]:=Ord(Ch)or(A shl 8);
  End;
 End;
 { barre de defilement verticale (souris) : position de la ligne du
   curseur dans le texte }
 If V[N].H>=2 Then DrawSb(True,ScrW-1,V[N].Y0,V[N].Y0+V[N].H-1,V[N].Line,NLines-1,TxtAttr);
End;

Procedure DrawStatus;
Var
 Y,L1,L2,C1,C2:LongInt;
 S:String;
Begin
 Y:=ScrH-1;
 Box(0,Y,ScrW-1,Y,$70);
 If StatusMsg<>''Then Begin
  PutS(1,Y,StatusMsg,$70);
  Exit;
 End;
 If BlkOn Then Begin
  BlkBounds(L1,L2,C1,C2);
  PutS(1,Y,T('Bloc ','Block ')+IStr(L2-L1+1)+'x'+IStr(C2-C1),$70);
 End
  Else
 PutS(1,Y,T('F1=Aide','F1=Help'),$70);
 S:=T('Mode : ','Mode : ');
 If InsMode Then S:=S+T('Insertion','Insert')Else S:=S+T(#144'crasement','Overwrite');
 PutS(17,Y,S,$70);
 PutS(39,Y,T('| Colonne : ','| Column : ')+PadLeft(IStr(V[Act].Col+1),6),$70);
 PutS(59,Y,T('Ligne : ','Line : ')+PadLeft(IStr(V[Act].Line+1),6),$70);
End;

Procedure ShowEditor;Begin
 Box(0,0,ScrW-1,ScrH-1,TxtAttr);
 ShowMenu(0);
 DrawTitleBar(1,False);
 DrawPane(0);
 If Split Then Begin
  DrawTitleBar(V[0].Y0+V[0].H,True);
  DrawPane(1);
 End;
 { barre de defilement horizontale (souris) de la vue active, sous le
   texte : position de la colonne du curseur }
 PutC(0,ScrH-2,BoxCh(1),TxtAttr);
 PutC(ScrW-1,ScrH-2,BoxCh(1),TxtAttr);
 DrawSb(False,ScrH-2,1,ScrW-2,V[Act].Col,MaxLineLen,TxtAttr);
 DrawStatus;
 CurOn:=True;
 CurX:=1+V[Act].Col-V[Act].Left;
 CurY:=V[Act].Y0+V[Act].Line-V[Act].Top;
End;

Procedure EnsureVisible;
Var
 WT:LongInt;
Begin
 WT:=ScrW-2;
 If V[Act].Line>=NLines Then V[Act].Line:=NLines-1;
 If V[Act].Line<0 Then V[Act].Line:=0;
 If V[Act].Col<0 Then V[Act].Col:=0;
 If V[Act].Col>MaxLineLen Then V[Act].Col:=MaxLineLen;
 If V[Act].Line<V[Act].Top Then V[Act].Top:=V[Act].Line;
 If V[Act].Line>=V[Act].Top+V[Act].H Then V[Act].Top:=V[Act].Line-V[Act].H+1;
 If V[Act].Col<V[Act].Left Then V[Act].Left:=V[Act].Col;
 If V[Act].Col>=V[Act].Left+WT Then V[Act].Left:=V[Act].Col-WT+1;
 If V[Act].Top<0 Then V[Act].Top:=0;
End;

{ l'autre vue : rester dans le texte apres une suppression de lignes }
Procedure ClampOther;
Var
 O:LongInt;
Begin
 O:=1-Act;
 If V[O].Line>=NLines Then V[O].Line:=NLines-1;
 If V[O].Top>=NLines Then V[O].Top:=MaxL(0,NLines-1);
End;

Procedure SetModified;Begin
 Modified:=True;
 ClampOther;
End;

{ ==================================================================== }
{ Annuler (demande 291) : copie de la region touchee par l'operation   }
{ ==================================================================== }

{ copie de la ligne J (Nil pour une ligne vide) }
Function DupLine(J:LongInt):PLine;Register;
Var
 P:PLine;
Begin
 DupLine:=Nil;
 If(J<0)or(J>=NLines)Then Exit;
 If Lines^[J]=Nil Then Exit;
 P:=LnNew(Ord(Lines^[J]^[0]));
 Move(Lines^[J]^,P^,Ord(Lines^[J]^[0])+1);
 DupLine:=P;
End;

{ libere les N lignes du tableau P et le tableau }
Procedure FreeLines(P:PLineArr;N:LongInt);
Var
 K:LongInt;
Begin
 If P=Nil Then Exit;
 For K:=0 to N-1 do LnDispose(P^[K]);
 FreeMem(P,MaxL(1,N)*4);
End;

{ les lignes A..A+OldN-1 du texte sont remplacees par les NewN lignes
  de Src (pointeurs recopies, rien n'est libere) ; le texte garde au
  moins une ligne }
Procedure SpliceLines(A,OldN:LongInt;Src:PLineArr;NewN:LongInt);
Var
 K,NN,D:LongInt;
Begin
 NN:=NLines-OldN+NewN;
 DocGrow(NN+1);
 D:=NewN-OldN;
 If D>0 Then Begin
  For K:=NLines-1 downto A+OldN do Lines^[K+D]:=Lines^[K];
 End
  Else
 If D<0 Then Begin
  For K:=A+OldN to NLines-1 do Lines^[K+D]:=Lines^[K];
 End;
 For K:=0 to NewN-1 do Lines^[A+K]:=Src^[K];
 NLines:=NN;
 If NLines<=0 Then Begin
  NLines:=1;
  Lines^[0]:=Nil;
 End;
End;

Procedure UFree;Begin
 If USave<>Nil Then FreeLines(USave,USaveN);
 USave:=Nil;USaveN:=0;UOk:=False;UTyping:=False;
End;

Procedure SnapDo(A,B:LongInt);
Var
 K:LongInt;
Begin
 UFree;
 If A>NLines-1 Then A:=NLines-1;
 If A<0 Then A:=0;
 If B>NLines-1 Then B:=NLines-1;
 If B<A Then B:=A;
 USaveN:=B-A+1;
 GetMem(USave,USaveN*4);
 For K:=0 to USaveN-1 do USave^[K]:=DupLine(A+K);
 UA:=A;UBaseN:=NLines;
 UCurL:=V[Act].Line;UCurC:=V[Act].Col;
 UOk:=True;
End;

{ avant une operation qui change les lignes A..B (et peut en ajouter ou
  en enlever juste apres) : la premiere copie d'une commande compte }
Procedure Snap(A,B:LongInt);Begin
 If CmdSnapped Then Exit;
 CmdSnapped:=True;
 SnapDo(A,B);
 UTyping:=False;
End;

{ frappe sur la ligne L : groupee avec la frappe precedente sur la meme
  ligne (un seul Annuler defait le mot tape) }
Procedure SnapType(L:LongInt);Begin
 If CmdSnapped Then Exit;
 CmdSnapped:=True;
 If UTyping and UOk and(UA=L)and(USaveN=1)and(NLines=UBaseN)Then Exit;
 SnapDo(L,L);
 UTyping:=True;
End;

{ Annuler : la region et sa copie sont echangees (un second Annuler
  retablit), le curseur revient ou il etait }
Procedure DoUndo;
Var
 R,S,K,NB:LongInt;
 T:PLineArr;
Begin
 If Not UOk Then Begin
  Beep;
  Exit;
 End;
 S:=USaveN;
 R:=USaveN+NLines-UBaseN;
 If UA+R>NLines Then R:=NLines-UA;
 If R<0 Then R:=0;
 GetMem(T,MaxL(1,R)*4);
 For K:=0 to R-1 do T^[K]:=Lines^[UA+K];
 SpliceLines(UA,R,USave,S);
 FreeMem(USave,MaxL(1,S)*4);
 USave:=T;USaveN:=R;
 UBaseN:=NLines+R-S;
 K:=V[Act].Line;NB:=V[Act].Col;
 V[Act].Line:=MinL(UCurL,NLines-1);V[Act].Col:=UCurC;
 UCurL:=K;UCurC:=NB;
 SelOn:=False;BlkOn:=False;UTyping:=False;
 Modified:=True;
 ClampOther;
End;

{ les lignes A..A+OldN-1 deviennent les NewN lignes de NL (qui
  appartiennent ensuite au texte ; le tableau NL est libere) }
Procedure ReplaceLines(A,OldN:LongInt;NL:PLineArr;NewN,NLCap:LongInt);
Var
 K:LongInt;
Begin
 If Not CmdSnapped Then Begin
  { la copie pour Annuler est faite des lignes enlevees elles-memes
    (demande 292 : ni copie ni liberation de chaque ligne) }
  CmdSnapped:=True;
  UFree;
  GetMem(USave,MaxL(1,OldN)*4);
  For K:=0 to OldN-1 do Begin
   USave^[K]:=Lines^[A+K];Lines^[A+K]:=Nil;
  End;
  USaveN:=OldN;UA:=A;UBaseN:=NLines;
  UCurL:=V[Act].Line;UCurC:=V[Act].Col;
  UOk:=True;
 End
  Else
 For K:=A to A+OldN-1 do FreeLn(K);
 SpliceLines(A,OldN,NL,NewN);
 FreeMem(NL,MaxL(1,NLCap)*4);
 SetModified;
End;

{ ==================================================================== }
{ Fichiers                                                             }
{ ==================================================================== }

Procedure LoadText(Name:String;Var Ok:Boolean);
Var
 F:File;
 N,J,K,Loaded,HIn:LongInt;
 S:String;
 C:Char;
 LastCR,HasCR,HasLF,Done,Cut,StdIn:Boolean;
 SL:LongInt;   { longueur de S (demande 292 : S[SL] au lieu de S:=S+C) }

 Procedure AddLine;Begin
  S[0]:=Chr(SL);
  If Loaded=0 Then SetLn(0,S)Else AppendLn(S);
  Inc(Loaded);
  SL:=0;
 End;

Begin
 Ok:=False;
 DocClear;
 LongCut:=0;UnixEOL:=False;
 { nom vide : l'entree standard redirigee (HISTORY | EDIT, demande 293) }
 StdIn:=Name='';
 If StdIn Then HIn:=GetStdHandle(-10)
  Else
 Begin
  If Not FileExists(Name)Then Exit;
  FileMode:=0;
  Assign(F,Name);
  Reset(F,1);
  FileMode:=2;
  If IOResult<>0 Then Exit;
 End;
 S:='';SL:=0;Loaded:=0;LastCR:=False;HasCR:=False;HasLF:=False;Done:=False;Cut:=False;
 Repeat
  N:=0;
  If StdIn Then Begin
   If ReadFile(HIn,LongInt(@IOBuf),SizeOf(IOBuf),LongInt(@N),0)=0 Then N:=0;
  End
   Else
  BlockRead(F,IOBuf,SizeOf(IOBuf),N);
  If(IOResult<>0)or(N<=0)Then Done:=True;
  J:=0;
  While(J<N)and Not Done do Begin
   C:=IOBuf[J];
   If C=#13 Then Begin
    AddLine;Cut:=False;
    LastCR:=True;HasCR:=True;
   End
    Else
   If C=#10 Then Begin
    If Not LastCR Then Begin
     AddLine;Cut:=False;
     HasLF:=True;
    End;
    LastCR:=False;
   End
    Else
   Begin
    LastCR:=False;
    If C=#26 Then Done:=True
     Else
    If C=#0 Then Begin
     { #0 : les chaines d'OS2PC s'arretent au premier #0 }
     If SL>=MaxLineLen Then Begin
      AddLine;
      If Not Cut Then Inc(LongCut);
      Cut:=True;
     End;
     Inc(SL);S[SL]:=' ';
    End
     Else
    If C=#9 Then Begin
     K:=TabSize-(SL mod TabSize);
     While(K>0)and(SL<MaxLineLen)do Begin
      Inc(SL);S[SL]:=' ';Dec(K);
     End;
    End
     Else
    Begin
     If SL>=MaxLineLen Then Begin
      AddLine;
      If Not Cut Then Inc(LongCut);
      Cut:=True;
     End;
     Inc(SL);S[SL]:=C;
    End;
   End;
   Inc(J);
  End;
 Until Done;
 If Not StdIn Then Close(F);
 If IOResult<>0 Then;
 If SL>0 Then AddLine;
 UnixEOL:=HasLF and Not HasCR;
 Ok:=True;
End;

Function SaveText(Name:String):Boolean;
Var
 F:File;
 J,K,N,W:LongInt;
 S:String;
 Err:Boolean;
Begin
 SaveText:=False;
 Assign(F,Name);
 Rewrite(F,1);
 If IOResult<>0 Then Exit;
 N:=0;Err:=False;
 For J:=0 to NLines-1 do Begin
  S:=GetLn(J);
  For K:=1 to Length(S)do Begin
   IOBuf[N]:=S[K];Inc(N);
  End;
  If Not UnixEOL Then Begin
   IOBuf[N]:=#13;Inc(N);
  End;
  IOBuf[N]:=#10;Inc(N);
  If N>SizeOf(IOBuf)-300 Then Begin
   W:=0;
   BlockWrite(F,IOBuf,N,W);
   If(IOResult<>0)or(W<>N)Then Err:=True;
   N:=0;
  End;
 End;
 If N>0 Then Begin
  W:=0;
  BlockWrite(F,IOBuf,N,W);
  If(IOResult<>0)or(W<>N)Then Err:=True;
 End;
 Close(F);
 If IOResult<>0 Then Err:=True;
 SaveText:=Not Err;
End;

{ ==================================================================== }
{ Presse-papiers du systeme et selection                               }
{ ==================================================================== }

{ texte de la selection (CR LF entre les lignes) dans un bloc alloue }
Procedure SelText(Var B:PBytes;Var Len,Size:LongInt);
Var
 L1,C1,L2,C2,J,K,A,Z:LongInt;
 S:String;
Begin
 SelNorm(L1,C1,L2,C2);
 Size:=16;
 For J:=L1 to L2 do Size:=Size+LnLen(J)+2;
 GetMem(B,Size);
 Len:=0;
 For J:=L1 to L2 do Begin
  S:=GetLn(J);
  If J=L1 Then A:=C1 Else A:=0;
  If J=L2 Then Z:=C2 Else Z:=Length(S);
  If Z>Length(S)Then Z:=Length(S);
  For K:=A+1 to Z do Begin
   B^[Len]:=S[K];Inc(Len);
  End;
  If J<L2 Then Begin
   B^[Len]:=#13;Inc(Len);
   B^[Len]:=#10;Inc(Len);
  End;
 End;
 B^[Len]:=#0;
End;

Procedure ClipSet(B:PBytes;Len:LongInt);Begin
 KTaskCtl(140,LongInt(B),Len,0);
End;

Procedure DeleteSel;
Var
 L1,C1,L2,C2,J:LongInt;
 S1,S2:String;
Begin
 If Not HasSel Then Begin
  SelOn:=False;
  Exit;
 End;
 SelNorm(L1,C1,L2,C2);
 Snap(L1,L2);
 S1:=GetLn(L1);S2:=GetLn(L2);
 S1:=Copy(S1,1,C1);
 If C2<Length(S2)Then S1:=S1+Copy(S2,C2+1,255);
 SetLn(L1,S1);
 { lignes L1+1 a L2 enlevees d'un coup (demande 292 : une boucle DelLn
   deplacait la fin du texte a chaque ligne) }
 For J:=L1+1 to L2 do FreeLn(J);
 If L2>L1 Then Begin
  For J:=L2+1 to NLines-1 do Lines^[J-(L2-L1)]:=Lines^[J];
  NLines:=NLines-(L2-L1);
 End;
 V[Act].Line:=L1;V[Act].Col:=C1;
 SelOn:=False;
 SetModified;
End;

Procedure CopySel;
Var
 B:PBytes;
 Len,Size:LongInt;
Begin
 If Not HasSel Then Exit;
 SelText(B,Len,Size);
 ClipSet(B,Len);
 FreeMem(B,Size);
End;

Procedure CutSel;Begin
 If Not HasSel Then Exit;
 CopySel;
 DeleteSel;
End;

{ inserer un texte (CR LF, LF ou CR entre les lignes) au curseur }
Procedure InsertText(B:PBytes;Len:LongInt);
Var
 J,L,K:LongInt;
 S,Tail,Cur:String;
 C:Char;
 Over:Boolean;
Begin
 If HasSel Then DeleteSel;
 SelOn:=False;
 L:=V[Act].Line;
 Snap(L,L);
 S:=GetLn(L);
 If V[Act].Col>Length(S)Then S:=PadRight(S,V[Act].Col);
 Cur:=Copy(S,1,V[Act].Col);
 Tail:=Copy(S,V[Act].Col+1,255);
 Over:=False;
 J:=0;
 While J<Len do Begin
  C:=B^[J];
  If(C=#13)or(C=#10)Then Begin
   SetLn(L,Cur);
   Inc(L);
   InsLn(L,'');
   Cur:='';
   If(C=#13)and(J+1<Len)and(B^[J+1]=#10)Then Inc(J);
  End
   Else
  If C=#9 Then Begin
   K:=TabSize-(Length(Cur)mod TabSize);
   While(K>0)and(Length(Cur)<MaxLineLen)do Begin
    Cur:=Cur+' ';Dec(K);
   End;
  End
   Else
  If C<>#0 Then Begin
   If Length(Cur)<MaxLineLen Then Cur:=Cur+C Else Over:=True;
  End;
  Inc(J);
 End;
 V[Act].Line:=L;
 V[Act].Col:=Length(Cur);
 If Length(Cur)+Length(Tail)>MaxLineLen Then Begin
  Over:=True;
  Tail:=Copy(Tail,1,MaxLineLen-Length(Cur));
 End;
 SetLn(L,Cur+Tail);
 SetModified;
 If Over Then Beep;
End;

Procedure PasteClip;
Var
 N:LongInt;
 B:PBytes;
Begin
 N:=KTaskCtl(141,0,0,0);
 If N<=0 Then Exit;
 GetMem(B,N+8);
 N:=KTaskCtl(141,LongInt(B),N+8,0);
 If N>0 Then InsertText(B,N);
 FreeMem(B,KTaskCtl(141,0,0,0)+8);
End;

{ ==================================================================== }
{ Selection en bloc (rectangulaire), comme Notepad++ (demande 280)      }
{ ==================================================================== }

{ Alt+Maj+fleches (et Alt+Maj+Debut, Fin, Pg.Prec, Pg.Suiv) ou
  Alt+glisser avec la souris choisissent un rectangle de texte : lignes
  BkL1..BkL2, colonnes BkC1..BkC2 ; la colonne du curseur peut depasser
  la fin des lignes. Sur le bloc (repris du Bloc-notes, demande 125) :
   - Copier (Ctrl+C, Ctrl+Inser) : chaque ligne du bloc, suivie de CR LF ;
   - Couper (Ctrl+X, Maj+Suppr), Suppr, Retour arriere : le rectangle est
     enleve de chaque ligne ; sur un bloc de largeur nulle (une colonne),
     Suppr et Retour arriere enlevent un caractere de chaque ligne ;
   - un caractere tape remplace le rectangle sur chaque ligne (saisie sur
     plusieurs lignes a la fois ; les lignes trop courtes sont completees
     par des espaces) ;
   - Coller (Ctrl+V, Maj+Inser) : un texte copie depuis un bloc est colle
     en colonne (une ligne du presse-papiers par ligne du texte, a la
     colonne du bloc ou du curseur), sinon le rectangle est enleve et le
     texte est colle normalement.
  Annuler defait chaque operation. Une fleche sans Alt, un clic sans Alt
  ou Echap quittent le mode bloc. }

{ le curseur suit le coin du curseur du bloc }
Procedure BlkSync;Begin
 V[Act].Line:=BkL2;V[Act].Col:=BkC2;
 SelOn:=False;
 EnsureVisible;
End;

Procedure BlkStart;Begin
 If BlkOn Then Exit;
 BkL1:=V[Act].Line;BkC1:=V[Act].Col;
 BkL2:=BkL1;BkC2:=BkC1;
 SelOn:=False;
 BlkOn:=True;
End;

Procedure BlkEnd;Begin
 BlkOn:=False;MouseBlk:=False;
End;

{ empreinte d'un texte (reconnaitre au collage un bloc copie) }
Function BlkHash(B:PBytes;N:LongInt):LongInt;Register;
Var
 I,H:LongInt;
Begin
 H:=N*7+3;
 For I:=0 to N-1 do H:=(H*31+Ord(B^[I]))and $3FFFFFFF;
 BlkHash:=H;
End;

Procedure BlkCopy;
Var
 L1,L2,C1,C2,L,J,N,Sz:LongInt;
 B:PBytes;
 S:String;
Begin
 If Not BlkOn Then Exit;
 BlkBounds(L1,L2,C1,C2);
 Sz:=(L2-L1+1)*(C2-C1+2)+16;
 GetMem(B,Sz);
 N:=0;
 For L:=L1 to L2 do Begin
  S:=GetLn(L);
  For J:=C1+1 to MinL(C2,Length(S))do Begin
   B^[N]:=S[J];Inc(N);
  End;
  B^[N]:=#13;B^[N+1]:=#10;N:=N+2;
 End;
 B^[N]:=#0;
 ClipSet(B,N);
 BlkClipN:=N;BlkClipH:=BlkHash(B,N);
 FreeMem(B,Sz);
End;

{ chaque ligne du bloc : Mode 0 enleve le rectangle, 1 le remplace par
  le caractere Ch, 2 Retour arriere, 3 Suppr (2 et 3 : sur un bloc de
  largeur nulle seulement, sinon comme 0) }
Procedure BlkEdit(Mode:LongInt;Ch:Char);
Var
 L1,L2,C1,C2,L,A,Z,NC:LongInt;
 S:String;
 Full:Boolean;
Begin
 If Not BlkOn Then Exit;
 BlkBounds(L1,L2,C1,C2);
 If(C1<>C2)and(Mode>=2)Then Mode:=0;
 If(Mode=2)and(C1=0)Then Exit;
 Snap(L1,L2);
 Full:=False;
 For L:=L1 to L2 do Begin
  S:=GetLn(L);
  Case Mode of
   2:Begin A:=C1-1;Z:=C1;End;
   3:Begin A:=C1;Z:=C1+1;End;
   Else Begin A:=C1;Z:=C2;End;
  End;
  If A<Length(S)Then Delete(S,A+1,MinL(Z,Length(S))-A);
  If Mode=1 Then Begin
   If(Not InsMode)and(C1=C2)and(C1<Length(S))Then S[C1+1]:=Ch Else
   If Length(S)<MaxLineLen Then Begin
    If Length(S)<C1 Then S:=PadRight(S,C1);
    Insert(Ch,S,C1+1);
   End
    Else
   Full:=True;
  End;
  SetLn(L,S);
 End;
 Case Mode of
  1:NC:=C1+1;
  2:NC:=C1-1;
  Else NC:=C1;
 End;
 BkC1:=NC;BkC2:=NC;
 SetModified;
 If Full Then Beep;
 BlkSync;
End;

{ colle en colonne le texte B (N octets, lignes CR LF) a la colonne du
  bloc (enleve d'abord) ou du curseur, une ligne par ligne du texte ;
  des lignes sont ajoutees au bout du texte si besoin }
Procedure BlkPasteCol(B:PBytes;N:LongInt);
Var
 L1,L2,C1,C2,NL,I,L,LastW:LongInt;
 S,T:String;
 Full:Boolean;
Begin
 If BlkOn Then BlkBounds(L1,L2,C1,C2)
  Else
 Begin
  L1:=V[Act].Line;C1:=V[Act].Col;
 End;
 NL:=0;
 For I:=0 to N-1 do If B^[I]=#10 Then Inc(NL);
 If(N>0)and(B^[N-1]<>#10)Then Inc(NL);
 If NL=0 Then Exit;
 Snap(L1,L1+NL-1);
 If BlkOn Then BlkEdit(0,' ');
 BlkEnd;
 While NLines<L1+NL do AppendLn('');
 I:=0;L:=L1;LastW:=0;Full:=False;
 While(I<N)and(L<L1+NL)do Begin
  T:='';
  While(I<N)and(B^[I]<>#10)do Begin
   If(B^[I]<>#13)and(B^[I]<>#0)and(Length(T)<MaxLineLen)Then T:=T+B^[I];
   Inc(I);
  End;
  Inc(I);
  S:=GetLn(L);
  If Length(S)<C1 Then S:=PadRight(S,C1);
  If Length(S)+Length(T)>MaxLineLen Then Begin
   T:=Copy(T,1,MaxLineLen-Length(S));
   Full:=True;
  End;
  Insert(T,S,C1+1);
  SetLn(L,S);
  LastW:=Length(T);
  Inc(L);
 End;
 V[Act].Line:=L-1;V[Act].Col:=C1+LastW;
 SelOn:=False;
 SetModified;
 If Full Then Beep;
End;

{ Coller : en colonne si le presse-papiers contient le dernier bloc
  copie, sinon collage normal (apres avoir enleve le bloc) }
Procedure BlkPaste;
Var
 N,M:LongInt;
 B:PBytes;
Begin
 N:=KTaskCtl(141,0,0,0);
 If N<=0 Then Exit;
 GetMem(B,N+8);
 M:=KTaskCtl(141,LongInt(B),N+8,0);
 If M>N Then M:=N;
 If(M>0)and(M=BlkClipN)and(BlkHash(B,M)=BlkClipH)Then BlkPasteCol(B,M)
  Else
 Begin
  If BlkOn Then BlkEdit(0,' ');
  BlkEnd;
  If M>0 Then InsertText(B,M);
 End;
 FreeMem(B,N+8);
End;

{ Alt+Maj+touche de deplacement : etendre le bloc }
Procedure BlkKey(Sc:LongInt);Begin
 BlkStart;
 Case Sc of
  kLeft,kAltLeft:If BkC2>0 Then Dec(BkC2);
  kRight,kAltRight:If BkC2<MaxLineLen Then Inc(BkC2);
  kUp,kAltUp:If BkL2>0 Then Dec(BkL2);
  kDown,kAltDown:If BkL2<NLines-1 Then Inc(BkL2);
  kPgUp,kAltPgUp:BkL2:=MaxL(0,BkL2-(V[Act].H-1));
  kPgDn,kAltPgDn:BkL2:=MinL(NLines-1,BkL2+(V[Act].H-1));
  kHome,kAltHome:BkC2:=0;
  kEnd,kAltEnd:BkC2:=LnLen(BkL2);
 End;
 BlkSync;
End;

{ commandes du menu Edition qui tiennent compte du bloc }
Procedure DoCopy;Begin
 If BlkOn Then BlkCopy Else CopySel;
End;

Procedure DoCut;Begin
 If BlkOn Then Begin
  BlkCopy;
  BlkEdit(0,' ');
 End
  Else
 CutSel;
End;

Procedure DoClear;Begin
 If BlkOn Then BlkEdit(3,' ')Else DeleteSel;
End;

{ ==================================================================== }
{ Edition                                                              }
{ ==================================================================== }

Procedure InsertLetter(C:Char);
Var
 S:String;
Begin
 If HasSel Then DeleteSel;
 SelOn:=False;
 S:=GetLn(V[Act].Line);
 If V[Act].Col>Length(S)Then S:=PadRight(S,V[Act].Col);
 If InsMode or(V[Act].Col>=Length(S))Then Begin
  If(Length(S)>=MaxLineLen)or(V[Act].Col>=MaxLineLen)Then Begin
   Beep;
   Exit;
  End;
  SnapType(V[Act].Line);
  Insert(C,S,V[Act].Col+1);
 End
  Else
 Begin
  SnapType(V[Act].Line);
  S[V[Act].Col+1]:=C;
 End;
 SetLn(V[Act].Line,S);
 Inc(V[Act].Col);
 SetModified;
End;

Procedure DeleteLetter;
Var
 S,N:String;
Begin
 If HasSel Then Begin
  DeleteSel;
  Exit;
 End;
 SelOn:=False;
 S:=GetLn(V[Act].Line);
 If V[Act].Col<Length(S)Then Begin
  SnapType(V[Act].Line);
  Delete(S,V[Act].Col+1,1);
  SetLn(V[Act].Line,S);
  SetModified;
 End
  Else
 If V[Act].Line<NLines-1 Then Begin
  N:=GetLn(V[Act].Line+1);
  If V[Act].Col+Length(N)>MaxLineLen Then Begin
   Beep;
   Exit;
  End;
  Snap(V[Act].Line,V[Act].Line+1);
  S:=PadRight(S,V[Act].Col)+N;
  SetLn(V[Act].Line,S);
  DelLn(V[Act].Line+1);
  SetModified;
 End;
End;

Procedure BackSpaceLetter;
Var
 S,P:String;
Begin
 If HasSel Then Begin
  DeleteSel;
  Exit;
 End;
 SelOn:=False;
 If V[Act].Col>0 Then Begin
  S:=GetLn(V[Act].Line);
  If V[Act].Col<=Length(S)Then Begin
   SnapType(V[Act].Line);
   Delete(S,V[Act].Col,1);
   SetLn(V[Act].Line,S);
   SetModified;
  End;
  Dec(V[Act].Col);
 End
  Else
 If V[Act].Line>0 Then Begin
  P:=GetLn(V[Act].Line-1);
  S:=GetLn(V[Act].Line);
  If Length(P)+Length(S)>MaxLineLen Then Begin
   Beep;
   Exit;
  End;
  Snap(V[Act].Line-1,V[Act].Line);
  SetLn(V[Act].Line-1,P+S);
  DelLn(V[Act].Line);
  Dec(V[Act].Line);
  V[Act].Col:=Length(P);
  SetModified;
 End;
End;

Procedure KbdEnter;
Var
 S,Head,Tail:String;
 Ind:LongInt;
Begin
 If HasSel Then DeleteSel;
 SelOn:=False;
 Snap(V[Act].Line,V[Act].Line);
 S:=GetLn(V[Act].Line);
 If V[Act].Col>=Length(S)Then Begin
  Head:=S;Tail:='';
 End
  Else
 Begin
  Head:=Copy(S,1,V[Act].Col);
  Tail:=Copy(S,V[Act].Col+1,255);
 End;
 Ind:=0;
 If AutoIndent Then Begin
  While(Ind<Length(S))and(S[Ind+1]=' ')do Inc(Ind);
  If Ind>V[Act].Col Then Ind:=V[Act].Col;
  If Ind>=Length(S)Then Ind:=0;
  While(Length(Tail)>0)and(Tail[1]=' ')and(Ind>0)do Delete(Tail,1,1);
  If Length(Tail)+Ind>MaxLineLen Then Ind:=0;
 End;
 SetLn(V[Act].Line,Head);
 InsLn(V[Act].Line+1,DuplicateString(' ',Ind)+Tail);
 Inc(V[Act].Line);
 V[Act].Col:=Ind;
 SetModified;
End;

Procedure KbdTab;
Var
 K:LongInt;
Begin
 K:=TabSize-(V[Act].Col mod TabSize);
 If InsMode Then Begin
  While K>0 do Begin
   InsertLetter(' ');
   Dec(K);
  End;
 End
  Else
 V[Act].Col:=MinL(MaxLineLen,V[Act].Col+K);
End;

Procedure DeleteLine;
Var
 S:String;
Begin
 SelOn:=False;
 Snap(V[Act].Line,V[Act].Line);
 S:=GetLn(V[Act].Line)+#13#10;
 KTaskCtl(140,LongInt(@S[1]),Length(S),0);
 If NLines>1 Then DelLn(V[Act].Line)Else SetLn(0,'');
 V[Act].Col:=0;
 SetModified;
End;

Procedure WordLeft;
Var
 S:String;
 C:LongInt;
Begin
 S:=GetLn(V[Act].Line);
 C:=MinL(V[Act].Col,Length(S));
 If C=0 Then Begin
  If V[Act].Line>0 Then Begin
   Dec(V[Act].Line);
   V[Act].Col:=LnLen(V[Act].Line);
  End;
  Exit;
 End;
 While(C>0)and Not IsWordCh(S[C])do Dec(C);
 While(C>0)and IsWordCh(S[C])do Dec(C);
 V[Act].Col:=C;
End;

Procedure WordRight;
Var
 S:String;
 C:LongInt;
Begin
 S:=GetLn(V[Act].Line);
 C:=V[Act].Col;
 If C>=Length(S)Then Begin
  If V[Act].Line<NLines-1 Then Begin
   Inc(V[Act].Line);
   S:=GetLn(V[Act].Line);
   C:=0;
   While(C<Length(S))and Not IsWordCh(S[C+1])do Inc(C);
   V[Act].Col:=C;
  End;
  Exit;
 End;
 While(C<Length(S))and IsWordCh(S[C+1])do Inc(C);
 While(C<Length(S))and Not IsWordCh(S[C+1])do Inc(C);
 V[Act].Col:=C;
End;

Procedure SmartHome;
Var
 S:String;
 C:LongInt;
Begin
 S:=GetLn(V[Act].Line);
 C:=0;
 While(C<Length(S))and(S[C+1]=' ')do Inc(C);
 If C=Length(S)Then C:=0;
 If V[Act].Col=C Then V[Act].Col:=0 Else V[Act].Col:=C;
End;

Procedure SelectWord;
Var
 S:String;
 A,Z:LongInt;
Begin
 S:=GetLn(V[Act].Line);
 A:=V[Act].Col;
 If(A>=Length(S))or Not IsWordCh(S[A+1])Then Exit;
 Z:=A;
 While(A>0)and IsWordCh(S[A])do Dec(A);
 While(Z<Length(S))and IsWordCh(S[Z+1])do Inc(Z);
 SelOn:=True;SelL:=V[Act].Line;SelC:=A;
 V[Act].Col:=Z;
End;

{ ==================================================================== }
{ Outils du menu Edition, repris du Bloc-notes (demande 291)           }
{ ==================================================================== }

{ Indentation, MAJUSCULE/minuscule, Ligne (et Trier les lignes),
  Commentaire et Traitement des espacements, avec le meme comportement
  que le menu Edition du Bloc-notes (APPS/NOTEPAD.PAS). Les operations de
  lignes portent sur les lignes touchees par la selection (ou par le
  bloc), ou sur tout le texte sans selection (la ligne courante pour
  Dupliquer, Deplacer, Indentation et Commentaire) ; la casse porte sur
  la selection, sur le bloc, ou sur le mot sous le curseur. Les nouvelles
  lignes sont preparees dans TL puis remplacent la region d'un coup
  (ReplaceLines) : Annuler defait chaque operation. Une ligne garde au
  plus 254 caracteres : une operation qui la rallongerait au-dela laisse
  la ligne telle quelle (bip). }

Var
 TL:PLineArr;
 TN,TCap:LongInt;
 TOver:Boolean;
 Up850,Lo850:Array[0..255]of Byte;
 SortMode:LongInt;
 SortDesc:Boolean;
 LIx,LTm:PLongArr;  { indices des lignes (tri, doublons) }

{ casse de la page de codes 850 : lettres accentuees comprises }
Procedure CaseInit;
Const
 Pairs:Array[0..31]of Byte=(
  $87,$80, $81,$9A, $82,$90, $83,$B6, $84,$8E, $85,$B7, $86,$8F, $88,$D2,
  $89,$D3, $8A,$D4, $8B,$D8, $8C,$D7, $8D,$DE, $91,$92, $93,$E2, $94,$99);
 Pairs2:Array[0..29]of Byte=(
  $95,$E3, $96,$EA, $97,$EB, $9B,$9D, $A0,$B5, $A1,$D6, $A2,$E0, $A3,$E9,
  $A4,$A5, $C6,$C7, $D0,$D1, $E4,$E5, $E7,$E8, $EC,$ED, $00,$00);
Var
 K:LongInt;
Begin
 For K:=0 to 255 do Begin
  Up850[K]:=K;Lo850[K]:=K;
 End;
 For K:=Ord('a')to Ord('z')do Begin
  Up850[K]:=K-32;Lo850[K-32]:=K;
 End;
 For K:=0 to 15 do Begin
  Up850[Pairs[K*2]]:=Pairs[K*2+1];Lo850[Pairs[K*2+1]]:=Pairs[K*2];
 End;
 For K:=0 to 13 do Begin
  Up850[Pairs2[K*2]]:=Pairs2[K*2+1];Lo850[Pairs2[K*2+1]]:=Pairs2[K*2];
 End;
End;

Function IsLetter(C:LongInt):Boolean;Register;Begin
 IsLetter:=(Up850[C]<>C)or(Lo850[C]<>C)or(C=$E1)or(C=$98);
End;

Function IsDigit(C:LongInt):Boolean;Register;Begin
 IsDigit:=(C>=48)and(C<=57);
End;

Function IsBlank(C:Char):Boolean;Begin
 IsBlank:=(C=' ')or(C=#9);
End;

Procedure NlStart;Begin
 TN:=0;TCap:=64;TOver:=False;
 GetMem(TL,TCap*4);
End;

Procedure NlAddP(P:PLine);
Var
 NC,K:LongInt;
 N:PLineArr;
Begin
 If TN>=TCap Then Begin
  NC:=TCap*2;
  GetMem(N,NC*4);
  For K:=0 to TN-1 do N^[K]:=TL^[K];
  FreeMem(TL,TCap*4);
  TL:=N;TCap:=NC;
 End;
 TL^[TN]:=P;
 Inc(TN);
End;

{ ajoute une ligne (coupee a 254 caracteres) }
Procedure NlAdd(S:String);
Var
 P:PLine;
Begin
 If Length(S)>MaxLineLen Then Begin
  S:=Copy(S,1,MaxLineLen);
  TOver:=True;
 End;
 P:=Nil;
 If Length(S)>0 Then Begin
  P:=LnNew(Length(S));
  Move(S,P^,Length(S)+1);
 End;
 NlAddP(P);
End;

{ ajoute une copie de la ligne J du texte }
Procedure NlAddLn(J:LongInt);Begin
 NlAddP(DupLine(J));
End;

Procedure NlDrop;
Var
 K:LongInt;
Begin
 For K:=0 to TN-1 do LnDispose(TL^[K]);
 FreeMem(TL,TCap*4);
End;

{ les lignes A..A+N-1 deviennent celles de TL ; False si rien ne change }
Function NlStore(A,N:LongInt):Boolean;
Var
 K:LongInt;
 Same:Boolean;
Begin
 NlStore:=False;
 If TOver Then Beep;
 Same:=TN=N;
 K:=0;
 While Same and(K<N)do Begin
  If TL^[K]=Nil Then Same:=Lines^[A+K]=Nil Else
  If Lines^[A+K]=Nil Then Same:=False Else
  Same:=TL^[K]^=Lines^[A+K]^;
  Inc(K);
 End;
 If Same Then Begin
  NlDrop;
  Exit;
 End;
 ReplaceLines(A,N,TL,TN,TCap);
 NlStore:=True;
End;

{ region d'une operation : les lignes de la selection (une selection
  qui finit au debut d'une ligne ne prend pas cette ligne) ou du bloc,
  sinon tout le texte (Doc) ou la ligne courante }
Procedure Region(Doc:Boolean;Var A,N:LongInt);
Var
 L1,C1,L2,C2:LongInt;
Begin
 If BlkOn Then Begin
  BlkBounds(L1,L2,C1,C2);
  A:=L1;N:=L2-L1+1;
 End
  Else
 If HasSel Then Begin
  SelNorm(L1,C1,L2,C2);
  If(C2=0)and(L2>L1)Then Dec(L2);
  A:=L1;N:=L2-L1+1;
 End
  Else
 If Doc Then Begin
  A:=0;N:=NLines;
 End
  Else
 Begin
  A:=V[Act].Line;N:=1;
 End;
End;

{ fin d'une operation : la region reste selectionnee s'il y avait une
  selection, sinon le curseur va en (NL, NC) }
Procedure ToolDone(WasSel:Boolean;A,NewN,NL,NC:LongInt);Begin
 BlkEnd;
 If WasSel and(NewN>0)Then Begin
  SelOn:=True;SelL:=A;SelC:=0;
  V[Act].Line:=MinL(NLines-1,A+NewN-1);
  V[Act].Col:=LnLen(V[Act].Line);
  If Not HasSel Then SelOn:=False;
 End
  Else
 Begin
  SelOn:=False;
  V[Act].Line:=MaxL(0,MinL(NLines-1,NL));
  V[Act].Col:=MaxL(0,MinL(MaxLineLen,NC));
 End;
 EnsureVisible;
End;

{ ----- comparaison des lignes (tri, doublons) }

Function LnEq(I,J:LongInt):Boolean;Register;Begin
 If(Lines^[I]=Nil)or(Lines^[J]=Nil)Then LnEq:=Lines^[I]=Lines^[J]
                                   Else LnEq:=Lines^[I]^=Lines^[J]^;
End;

Function LnHash(I:LongInt):LongInt;Register;
Var
 K,H:LongInt;
 P:PLine;
Begin
 H:=5381;
 P:=Lines^[I];
 If P<>Nil Then
  For K:=1 to Ord(P^[0])do H:=((H shl 5)xor((H shr 26)and 31)xor Ord(P^[K]))and $7FFFFFFF;
 LnHash:=H;
End;

{ nombre en tete de la ligne S (blancs, signe, chiffres, separateur
  decimal Dc, 0 : entier) ; IP/IL partie entiere sans les zeros de
  tete, FP/FL decimales sans les zeros de fin ; False : pas de nombre }
Function NumOf(Var S:String;Dc:LongInt;Var Neg:Boolean;Var IP,IL,FP,FL:LongInt):Boolean;
Var
 P,E:LongInt;
 Ok:Boolean;
Begin
 P:=1;E:=Length(S)+1;
 While(P<E)and IsBlank(S[P])do Inc(P);
 Neg:=False;
 If(P<E)and((S[P]='-')or(S[P]='+'))Then Begin
  Neg:=S[P]='-';
  Inc(P);
 End;
 Ok:=False;
 While(P<E)and(S[P]='0')do Begin Inc(P);Ok:=True;End;
 IP:=P;
 While(P<E)and IsDigit(Ord(S[P]))do Begin Inc(P);Ok:=True;End;
 IL:=P-IP;
 FP:=P;FL:=0;
 If(Dc<>0)and(P+1<E)and(Ord(S[P])=Dc)and IsDigit(Ord(S[P+1]))Then Begin
  Inc(P);FP:=P;
  While(P<E)and IsDigit(Ord(S[P]))do Inc(P);
  FL:=P-FP;
  While(FL>0)and(S[FP+FL-1]='0')do Dec(FL);
  Ok:=True;
 End;
 If(IL=0)and(FL=0)Then Neg:=False;
 NumOf:=Ok;
End;

Function NumCmp(I,J,Dc:LongInt):LongInt;Register;
Var
 SI,SJ:String;
 NI,NJ,OI,OJ:Boolean;
 IPi,ILi,FPi,FLi,IPj,ILj,FPj,FLj,K,R,A,B:LongInt;
Begin
 SI:=GetLn(I);SJ:=GetLn(J);
 OI:=NumOf(SI,Dc,NI,IPi,ILi,FPi,FLi);
 OJ:=NumOf(SJ,Dc,NJ,IPj,ILj,FPj,FLj);
 NumCmp:=0;
 If Not OI or Not OJ Then Begin
  { lignes sans nombre : avant les nombres }
  If OI Then NumCmp:=1 Else If OJ Then NumCmp:=-1;
  Exit;
 End;
 If NI<>NJ Then Begin
  If NI Then NumCmp:=-1 Else NumCmp:=1;
  Exit;
 End;
 R:=0;
 If ILi<>ILj Then Begin
  If ILi<ILj Then R:=-1 Else R:=1;
 End
  Else
 Begin
  K:=0;
  While(R=0)and(K<ILi)do Begin
   If SI[IPi+K]<>SJ[IPj+K]Then Begin
    If SI[IPi+K]<SJ[IPj+K]Then R:=-1 Else R:=1;
   End;
   Inc(K);
  End;
  K:=0;
  While(R=0)and(K<MaxL(FLi,FLj))do Begin
   If K<FLi Then A:=Ord(SI[FPi+K])Else A:=48;
   If K<FLj Then B:=Ord(SJ[FPj+K])Else B:=48;
   If A<B Then R:=-1 Else If A>B Then R:=1;
   Inc(K);
  End;
 End;
 If NI Then R:=-R;
 NumCmp:=R;
End;

Function LineCmp(I,J:LongInt):LongInt;Register;
Var
 P,Q:PLine;
 NI,NJ,N,K,A,B,R:LongInt;
Begin
 Case SortMode of
  2:R:=NumCmp(I,J,0);
  3:R:=NumCmp(I,J,Ord(','));
  4:R:=NumCmp(I,J,Ord('.'));
  Else Begin
   P:=Lines^[I];Q:=Lines^[J];
   NI:=0;NJ:=0;
   If P<>Nil Then NI:=Ord(P^[0]);
   If Q<>Nil Then NJ:=Ord(Q^[0]);
   N:=MinL(NI,NJ);
   R:=0;K:=1;
   While(R=0)and(K<=N)do Begin
    A:=Ord(P^[K]);B:=Ord(Q^[K]);
    If SortMode=1 Then Begin
     A:=Lo850[A];B:=Lo850[B];
    End;
    If A<B Then R:=-1 Else If A>B Then R:=1;
    Inc(K);
   End;
   If R=0 Then Begin
    If NI<NJ Then R:=-1 Else If NI>NJ Then R:=1;
   End;
  End;
 End;
 If SortDesc Then R:=-R;
 LineCmp:=R;
End;

{ tri stable (fusion de bas en haut) des N indices de LIx (lignes du
  texte a partir de A) }
Procedure SortIx(A,N:LongInt);
Var
 W,Lo,Mi,Hi,I,J,K:LongInt;
 T:PLongArr;
Begin
 W:=1;
 While W<N do Begin
  Lo:=0;
  While Lo<N do Begin
   Mi:=MinL(Lo+W,N);Hi:=MinL(Lo+2*W,N);
   I:=Lo;J:=Mi;K:=Lo;
   While(I<Mi)and(J<Hi)do Begin
    If LineCmp(A+LIx^[I],A+LIx^[J])<=0 Then Begin
     LTm^[K]:=LIx^[I];Inc(I);
    End
     Else
    Begin
     LTm^[K]:=LIx^[J];Inc(J);
    End;
    Inc(K);
   End;
   While I<Mi do Begin LTm^[K]:=LIx^[I];Inc(I);Inc(K);End;
   While J<Hi do Begin LTm^[K]:=LIx^[J];Inc(J);Inc(K);End;
   Lo:=Hi;
  End;
  T:=LIx;LIx:=LTm;LTm:=T;
  W:=W*2;
 End;
End;

{ Ligne : supprimer les doubles (901), les doubles consecutifs (902),
  enlever les lignes vides (908) ou blanches (909), inverser (913),
  trier aleatoirement (914), trier (1000 a 1010) : la region (selection
  ou tout le texte) devient la liste des lignes de LIx }
Procedure LinesOp(Op:LongInt);
Var
 A,N,Cnt,I,J,K,T,HSz,H,OldL:LongInt;
 WasSel,Keep:Boolean;
 Ht:PLongArr;
 S:String;
Begin
 WasSel:=HasSel or BlkOn;OldL:=V[Act].Line;
 Region(True,A,N);
 GetMem(LIx,MaxL(1,N)*4);GetMem(LTm,MaxL(1,N)*4);
 For I:=0 to N-1 do LIx^[I]:=I;
 Cnt:=0;
 Case Op of
  901:Begin
   { table de hachage (adressage ouvert) : la premiere ligne reste }
   HSz:=16;
   While HSz<N*2 do HSz:=HSz*2;
   GetMem(Ht,HSz*4);
   For K:=0 to HSz-1 do Ht^[K]:=-1;
   For I:=0 to N-1 do Begin
    H:=LnHash(A+I)and(HSz-1);
    Keep:=True;
    While Keep and(Ht^[H]>=0)do Begin
     If LnEq(A+Ht^[H],A+I)Then Keep:=False
                                    Else H:=(H+1)and(HSz-1);
    End;
    If Keep Then Begin
     Ht^[H]:=I;
     LIx^[Cnt]:=I;Inc(Cnt);
    End;
   End;
   FreeMem(Ht,HSz*4);
  End;
  902:For I:=0 to N-1 do If(I=0)or Not LnEq(A+I-1,A+I)Then Begin
   LIx^[Cnt]:=I;Inc(Cnt);
  End;
  908:For I:=0 to N-1 do If Lines^[A+I]<>Nil Then Begin
   LIx^[Cnt]:=I;Inc(Cnt);
  End;
  909:For I:=0 to N-1 do Begin
   S:=GetLn(A+I);
   Keep:=False;
   For J:=1 to Length(S)do If Not IsBlank(S[J])Then Keep:=True;
   If Keep Then Begin
    LIx^[Cnt]:=I;Inc(Cnt);
   End;
  End;
  913:Begin
   For I:=0 to N-1 do LIx^[I]:=N-1-I;
   Cnt:=N;
  End;
  914:Begin
   Cnt:=N;
   For I:=N-1 downto 1 do Begin
    J:=Random(I+1);
    T:=LIx^[I];LIx^[I]:=LIx^[J];LIx^[J]:=T;
   End;
  End;
  Else Begin
   { tris : 1000 + 0..4 croissant, 1000 + 6..10 decroissant }
   K:=Op-1000;
   If K>5 Then Dec(K);
   SortMode:=K mod 5;
   SortDesc:=K>=5;
   Cnt:=N;
   SortIx(A,N);
  End;
 End;
 NlStart;
 For I:=0 to Cnt-1 do NlAddLn(A+LIx^[I]);
 FreeMem(LIx,MaxL(1,N)*4);FreeMem(LTm,MaxL(1,N)*4);
 If NlStore(A,N)Then ToolDone(WasSel,A,Cnt,MinL(OldL,A+Cnt-1),0)
  Else
 If Cnt<N Then Beep;
End;

{ Dupliquer : la ligne courante (ou les lignes de la selection) est
  recopiee en dessous ; le curseur et la selection restent sur l'original }
Procedure DupLines;
Var
 A,N,K,OL,OC:LongInt;
 OS:Boolean;
Begin
 OL:=V[Act].Line;OC:=V[Act].Col;OS:=SelOn;
 Region(False,A,N);
 NlStart;
 For K:=0 to N-1 do NlAddLn(A+K);
 For K:=0 to N-1 do NlAddLn(A+K);
 If NlStore(A,N)Then Begin
  V[Act].Line:=OL;V[Act].Col:=OC;SelOn:=OS;BlkEnd;
 End;
End;

{ Deplacer la ligne (ou les lignes de la selection) d'un cran }
Procedure MoveLines(Down:Boolean);
Var
 A,N,K,D:LongInt;
Begin
 Region(False,A,N);
 NlStart;
 If Not Down Then Begin
  If A=0 Then Begin
   NlDrop;Beep;
   Exit;
  End;
  For K:=0 to N-1 do NlAddLn(A+K);
  NlAddLn(A-1);
  D:=-1;
  If Not NlStore(A-1,N+1)Then Exit;
 End
  Else
 Begin
  If A+N>=NLines Then Begin
   NlDrop;Beep;
   Exit;
  End;
  NlAddLn(A+N);
  For K:=0 to N-1 do NlAddLn(A+K);
  D:=1;
  If Not NlStore(A,N+1)Then Exit;
 End;
 V[Act].Line:=V[Act].Line+D;
 If SelOn Then SelL:=SelL+D;
 If BlkOn Then Begin
  BkL1:=BkL1+D;BkL2:=BkL2+D;
 End;
End;

{ Inserer une ligne vide avant ou apres la ligne courante : le curseur
  va sur la nouvelle ligne }
Procedure InsBlankLine(After:Boolean);
Var
 L:LongInt;
Begin
 L:=V[Act].Line;
 Snap(L,L);
 If After Then Inc(L);
 InsLn(L,'');
 SelOn:=False;BlkEnd;
 V[Act].Line:=L;V[Act].Col:=0;
 SetModified;
End;

{ Joindre : les lignes de la selection (sans selection : la ligne
  courante et la suivante) ; une espace entre deux lignes, les blancs de
  tete des lignes jointes enleves ; une ligne qui deborderait (254
  caracteres) en commence une autre }
Procedure JoinLines;
Var
 A,N,I,P,J0:LongInt;
 WasSel:Boolean;
 Cur,S:String;
Begin
 WasSel:=HasSel or BlkOn;
 If WasSel Then Region(False,A,N)
  Else
 Begin
  A:=V[Act].Line;N:=2;
  If A+1>=NLines Then Begin
   Beep;
   Exit;
  End;
 End;
 If N<2 Then Begin
  Beep;
  Exit;
 End;
 NlStart;
 Cur:=GetLn(A);J0:=Length(Cur);
 For I:=1 to N-1 do Begin
  S:=GetLn(A+I);
  P:=1;
  While(P<=Length(S))and IsBlank(S[P])do Inc(P);
  If P<=Length(S)Then Begin
   S:=Copy(S,P,255);
   If(Length(Cur)>0)and Not IsBlank(Cur[Length(Cur)])Then Begin
    If Length(Cur)+1+Length(S)>MaxLineLen Then Begin
     NlAdd(Cur);Cur:=S;TOver:=True;
    End
     Else
    Cur:=Cur+' '+S;
   End
    Else
   If Length(Cur)+Length(S)>MaxLineLen Then Begin
    NlAdd(Cur);Cur:=S;TOver:=True;
   End
    Else
   Cur:=Cur+S;
  End;
 End;
 NlAdd(Cur);
 I:=TN;
 If NlStore(A,N)Then ToolDone(WasSel,A,I,A,J0);
End;

{ Separer : les lignes plus longues que la largeur de la fenetre sont
  coupees aux blancs }
Procedure SplitLines;
Var
 A,N,I,P,W,K,B,OldL:LongInt;
 WasSel:Boolean;
 S:String;
Begin
 WasSel:=HasSel or BlkOn;OldL:=V[Act].Line;
 Region(True,A,N);
 W:=MaxL(8,ScrW-3);
 NlStart;
 For I:=0 to N-1 do Begin
  S:=GetLn(A+I);
  P:=1;
  While Length(S)-P+1>W do Begin
   { dernier blanc avant la limite, sinon premier apres }
   B:=-1;
   For K:=P+W downto P+1 do If(B<0)and IsBlank(S[K])Then B:=K;
   If B<0 Then For K:=P+W+1 to Length(S)do If(B<0)and IsBlank(S[K])Then B:=K;
   If B<0 Then Break;
   K:=B;
   While(K>P)and IsBlank(S[K-1])do Dec(K);
   NlAdd(Copy(S,P,K-P));
   P:=B;
   While(P<=Length(S))and IsBlank(S[P])do Inc(P);
  End;
  NlAdd(Copy(S,P,255));
 End;
 I:=TN;
 If NlStore(A,N)Then ToolDone(WasSel,A,I,MinL(OldL,A+I-1),0);
End;

{ ----- indentation }

{ unite d'indentation : une tabulation si le texte indente deja par
  tabulations, sinon TabSize espaces }
Function IndUnit:String;
Var
 J:LongInt;
 S:String;
Begin
 For J:=0 to NLines-1 do If Lines^[J]<>Nil Then Begin
  If Lines^[J]^[1]=#9 Then Begin
   IndUnit:=#9;
   Exit;
  End;
  If Lines^[J]^[1]=' 'Then Break;
 End;
 S:='';
 For J:=1 to TabSize do S:=S+' ';
 IndUnit:=S;
End;

Procedure Indent(More:Boolean);
Var
 A,N,I,K,D,OL,OC:LongInt;
 WasSel:Boolean;
 U,S:String;
Begin
 WasSel:=HasSel or BlkOn;OL:=V[Act].Line;OC:=V[Act].Col;
 Region(False,A,N);
 U:=IndUnit;D:=0;
 NlStart;
 For I:=0 to N-1 do Begin
  S:=GetLn(A+I);
  If More Then Begin
   If((Length(S)>0)or(N=1))and(Length(S)+Length(U)<=MaxLineLen)Then Begin
    S:=U+S;
    If A+I=OL Then D:=Length(U);
   End
    Else
   If Length(S)+Length(U)>MaxLineLen Then TOver:=True;
  End
   Else
  Begin
   K:=0;
   If(Length(S)>0)and(S[1]=#9)Then K:=1
    Else
   While(K<TabSize)and(K<Length(S))and(S[K+1]=' ')do Inc(K);
   Delete(S,1,K);
   If A+I=OL Then D:=-K;
  End;
  NlAdd(S);
 End;
 I:=TN;
 If NlStore(A,N)Then ToolDone(WasSel,A,I,OL,MaxL(0,OC+D));
End;

{ ----- MAJUSCULE/minuscule (800 a 805) }

{ change la casse de S[A..B] (positions 1..) ; InWord, Start : etat
  (Premiere Lettre En Majuscule, Premiere lettre de la phrase) }
Procedure CaseRange(Op:LongInt;Var S:String;A,B:LongInt;Var InWord,Start:Boolean);
Var
 I,C:LongInt;
Begin
 For I:=A to B do Begin
  C:=Ord(S[I]);
  Case Op of
   800:C:=Up850[C];
   801:C:=Lo850[C];
   804:If Up850[C]<>C Then C:=Up850[C]Else C:=Lo850[C];
   805:If Random(2)=0 Then C:=Up850[C]Else C:=Lo850[C];
   802:If IsLetter(C)Then Begin
    If InWord Then C:=Lo850[C]Else C:=Up850[C];
    InWord:=True;
   End
    Else
   If IsDigit(C)Then InWord:=True Else
   If(C=39)and InWord and(I<B)and IsLetter(Ord(S[I+1]))Then InWord:=True
    Else
   InWord:=False;
   803:If IsLetter(C)Then Begin
    If Start Then C:=Up850[C]Else C:=Lo850[C];
    Start:=False;
   End
    Else
   If(C=Ord('.'))or(C=Ord('!'))or(C=Ord('?'))Then Start:=True Else
   If IsDigit(C)Then Start:=False;
  End;
  S[I]:=Chr(C);
 End;
End;

Procedure ChangeCase(Op:LongInt);
Var
 L1,C1,L2,C2,L,A,B,OL,OC:LongInt;
 S:String;
 InWord,Start,WasSel,WasBlk:Boolean;
Begin
 WasSel:=HasSel;WasBlk:=BlkOn;OL:=V[Act].Line;OC:=V[Act].Col;
 If WasBlk Then BlkBounds(L1,L2,C1,C2)
  Else
 If WasSel Then SelNorm(L1,C1,L2,C2)
  Else
 Begin
  { le mot sous le curseur }
  S:=GetLn(OL);
  C1:=MinL(OC,Length(S));C2:=C1;
  While(C1>0)and(IsLetter(Ord(S[C1]))or IsDigit(Ord(S[C1])))do Dec(C1);
  While(C2<Length(S))and(IsLetter(Ord(S[C2+1]))or IsDigit(Ord(S[C2+1])))do Inc(C2);
  If C1>=C2 Then Begin
   Beep;
   Exit;
  End;
  L1:=OL;L2:=OL;
 End;
 NlStart;
 InWord:=False;Start:=True;
 If(Op=802)and(C1>0)and Not WasBlk Then Begin
  S:=GetLn(L1);
  If C1<=Length(S)Then InWord:=IsLetter(Ord(S[C1]))or IsDigit(Ord(S[C1]));
 End;
 For L:=L1 to L2 do Begin
  S:=GetLn(L);
  If WasBlk Then Begin
   A:=C1+1;B:=MinL(C2,Length(S));
   InWord:=False;
  End
   Else
  Begin
   If L=L1 Then A:=C1+1 Else A:=1;
   If L=L2 Then B:=MinL(C2,Length(S))Else B:=Length(S);
  End;
  If A<=B Then CaseRange(Op,S,A,B,InWord,Start);
  { fin de ligne : fin de mot }
  InWord:=False;
  NlAdd(S);
 End;
 If NlStore(L1,L2-L1+1)Then Begin
  V[Act].Line:=OL;V[Act].Col:=OC;
  SelOn:=WasSel;BlkOn:=WasBlk;
  If Not WasSel and Not WasBlk Then SelOn:=False;
 End;
End;

{ ----- commentaire d'une ligne (selon l'extension du fichier) }

Function ComPrefix:String;
Var
 X:String;
 K:LongInt;
Begin
 X:=StrToUpper(FileName);
 K:=Length(X);
 While(K>0)and(X[K]<>'.')and(X[K]<>'\')do Dec(K);
 If(K>0)and(X[K]='.')Then X:=Copy(X,K+1,8)Else X:='';
 If(X='CMD')or(X='BAT')or(X='SYS')Then ComPrefix:='REM' Else
 If(X='INI')or(X='ASM')or(X='INF')or(X='LSP')or(X='SCM')or(X='CLJ')Then ComPrefix:=';' Else
 If(X='SQL')or(X='ADA')or(X='ADB')or(X='LUA')or(X='HS')Then ComPrefix:='--' Else
 If(X='BAS')or(X='VB')or(X='FRM')Then ComPrefix:='''' Else
 If(X='TEX')or(X='STY')Then ComPrefix:='%' Else
 If(X='PY')or(X='SH')or(X='PL')or(X='RB')or(X='MAK')or(X='CONF')or(X='CFG')or
   (X='YML')or(X='YAML')or(X='TCL')or(X='PS1')or(X='R')or(X='TXT')or(X='')Then ComPrefix:='#'
  Else
 ComPrefix:='//';
End;

{ la ligne S a le prefixe Pf (sans la casse) a la position P }
Function HasPf(Var S,Pf:String;P:LongInt):Boolean;
Var
 J:LongInt;
Begin
 HasPf:=False;
 If Length(S)-P+1<Length(Pf)Then Exit;
 For J:=1 to Length(Pf)do If Chr(Up850[Ord(S[P+J-1])])<>Pf[J]Then Exit;
 HasPf:=True;
End;

{ Op : 1100 commenter/decommenter, 1101 commenter, 1102 decommenter }
Procedure Comment(Op:LongInt);
Var
 A,N,I,K,D,OL,OC:LongInt;
 WasSel,All,Add,Has:Boolean;
 Pf,S:String;
Begin
 WasSel:=HasSel or BlkOn;OL:=V[Act].Line;OC:=V[Act].Col;
 Region(False,A,N);
 Pf:=ComPrefix;
 All:=True;Has:=False;
 For I:=0 to N-1 do Begin
  S:=GetLn(A+I);
  K:=1;
  While(K<=Length(S))and IsBlank(S[K])do Inc(K);
  If K<=Length(S)Then Begin
   Has:=True;
   If Not HasPf(S,Pf,K)Then All:=False;
  End;
 End;
 Case Op of
  1101:Add:=True;
  1102:Add:=False;
  Else Add:=Not(All and Has);
 End;
 D:=0;
 NlStart;
 For I:=0 to N-1 do Begin
  S:=GetLn(A+I);
  K:=1;
  While(K<=Length(S))and IsBlank(S[K])do Inc(K);
  If Add and((K<=Length(S))or(N=1))Then Begin
   If Length(S)+Length(Pf)+1<=MaxLineLen Then Begin
    Insert(Pf+' ',S,K);
    If A+I=OL Then D:=Length(Pf)+1;
   End
    Else
   TOver:=True;
  End
   Else
  If(Not Add)and HasPf(S,Pf,K)Then Begin
   If(K+Length(Pf)<=Length(S))and(S[K+Length(Pf)]=' ')Then Begin
    Delete(S,K,Length(Pf)+1);
    If A+I=OL Then D:=-(Length(Pf)+1);
   End
    Else
   Begin
    Delete(S,K,Length(Pf));
    If A+I=OL Then D:=-Length(Pf);
   End;
  End;
  NlAdd(S);
 End;
 I:=TN;
 If NlStore(A,N)Then ToolDone(WasSel,A,I,OL,MaxL(0,OC+D));
End;

{ ----- traitement des espacements (region : selection ou texte) }

Procedure Blanks(Op:LongInt);
Var
 A,N,I,K,Col,W,Sp,OldL,P,Q:LongInt;
 WasSel:Boolean;
 S,O:String;
 Over:Boolean;
Begin
 WasSel:=HasSel or BlkOn;OldL:=V[Act].Line;
 Region(True,A,N);
 NlStart;
 For I:=0 to N-1 do Begin
  S:=GetLn(A+I);
  P:=1;Q:=Length(S);
  O:='';Over:=False;
  Case Op of
   1200,1201,1202:Begin
    If Op<>1200 Then While(P<=Q)and IsBlank(S[P])do Inc(P);
    If Op<>1201 Then While(Q>=P)and IsBlank(S[Q])do Dec(Q);
    O:=Copy(S,P,Q-P+1);
   End;
   1204:Begin
    Col:=0;
    For K:=1 to Length(S)do
     If S[K]=#9 Then Begin
      Repeat
       If Length(O)<MaxLineLen Then O:=O+' ' Else Over:=True;
       Inc(Col);
      Until Col mod TabSize=0;
     End
      Else
     Begin
      If Length(O)<MaxLineLen Then O:=O+S[K]Else Over:=True;
      Inc(Col);
     End;
   End;
   1205:Begin
    { blancs de tete : largeur W -> W div TabSize tabulations + reste }
    W:=0;K:=1;
    While(K<=Length(S))and IsBlank(S[K])do Begin
     If S[K]=#9 Then W:=(W div TabSize+1)*TabSize Else Inc(W);
     Inc(K);
    End;
    For Col:=1 to W div TabSize do O:=O+#9;
    For Col:=1 to W mod TabSize do O:=O+' ';
    If Length(O)+Length(S)-K+1>MaxLineLen Then Over:=True
                                          Else O:=O+Copy(S,K,255);
   End;
   1206:Begin
    { au moins deux espaces qui finissent sur un taquet -> tabulation }
    Col:=0;Sp:=0;
    For K:=1 to Length(S)do Begin
     If S[K]=' 'Then Begin
      Inc(Sp);Inc(Col);
      If Col mod TabSize=0 Then Begin
       If Sp>=2 Then O:=O+#9 Else O:=O+' ';
       Sp:=0;
      End;
     End
      Else
     If S[K]=#9 Then Begin
      Sp:=0;O:=O+#9;
      Col:=(Col div TabSize+1)*TabSize;
     End
      Else
     Begin
      While Sp>0 do Begin O:=O+' ';Dec(Sp);End;
      O:=O+S[K];Inc(Col);
     End;
    End;
    While Sp>0 do Begin O:=O+' ';Dec(Sp);End;
   End;
  End;
  { une ligne qui deborderait reste telle quelle }
  If Over Then Begin
   TOver:=True;
   NlAdd(S);
  End
   Else
  NlAdd(O);
 End;
 I:=TN;
 If NlStore(A,N)Then ToolDone(WasSel,A,I,MinL(OldL,A+I-1),0);
End;

{ Selectionner tout }
Procedure SelectAll;Begin
 BlkEnd;
 SelOn:=True;SelL:=0;SelC:=0;
 V[Act].Line:=NLines-1;V[Act].Col:=LnLen(NLines-1);
 If Not HasSel Then SelOn:=False;
End;

Function Pad2(N:LongInt):String;Begin
 If N<10 Then Pad2:='0'+IStr(N)Else Pad2:=IStr(N);
End;

{ Heure/Date (F5) : comme le Bloc-notes, HH:MM JJ/MM/AAAA au curseur }
Procedure TimeDate;
Var
 B:Array[0..15]of Byte;
 S:String;
Begin
 FillChar(B,SizeOf(B),0);
 DosGetDateTime(LongInt(@B));
 S:=Pad2(B[0])+':'+Pad2(B[1])+' '+Pad2(B[4])+'/'+Pad2(B[5])+'/'+IStr(B[6]or(B[7]shl 8));
 If BlkOn Then Begin
  BlkEdit(0,' ');BlkEnd;
 End;
 InsertText(@S[1],Length(S));
End;

{ ==================================================================== }
{ Recherche et remplacement                                            }
{ ==================================================================== }

Function MatchAt(Var S:String;P:LongInt):Boolean;
Var
 J:LongInt;
Begin
 MatchAt:=False;
 If P+Length(FindStr)-1>Length(S)Then Exit;
 For J:=1 to Length(FindStr)do Begin
  If MatchCase Then Begin
   If S[P+J-1]<>FindStr[J]Then Exit;
  End
   Else
  If UpC(S[P+J-1])<>UpC(FindStr[J])Then Exit;
 End;
 If WholeWord Then Begin
  If(P>1)and IsWordCh(S[P-1])Then Exit;
  If(P+Length(FindStr)<=Length(S))and IsWordCh(S[P+Length(FindStr)])Then Exit;
 End;
 MatchAt:=True;
End;

{ recherche a partir de (L, C) ; Wrap : reprendre au debut du texte }
{ cherche FindStr a partir de la ligne L, colonne C (avec retour au
  debut si Wrap) ; meme resultat que MatchAt a chaque position, mais
  (demande 292) sans recopier les lignes (acces direct a Lines^), avec
  une table des majuscules et un premier caractere teste avant le reste }
Function SearchFrom(L,C:LongInt;Wrap:Boolean;Var FL,FC:LongInt):Boolean;
Var
 J,P,K,M,N,Lo,Hi,First,Last,Pass:LongInt;
 Q:PLine;
 F:String;
 F1:Char;
 Ok:Boolean;
Begin
 SearchFrom:=False;
 If FindStr=''Then Exit;
 F:=FindStr;M:=Length(F);
 If Not MatchCase Then For K:=1 to M do F[K]:=UpTab[Ord(F[K])];
 F1:=F[1];
 For Pass:=0 to 1 do Begin
  If(Pass=1)and Not Wrap Then Exit;
  If Pass=0 Then Begin
   First:=L;Last:=NLines-1;
  End
   Else
  Begin
   First:=0;Last:=MinL(L,NLines-1);
  End;
  For J:=First to Last do Begin
   Q:=Lines^[J];
   N:=0;
   If Q<>Nil Then N:=Ord(Q^[0]);
   Lo:=1;Hi:=N-M+1;
   If J=L Then Begin
    If Pass=0 Then Lo:=MaxL(1,C+1)Else Hi:=MinL(Hi,C);
   End;
   For P:=Lo to Hi do Begin
    If MatchCase Then Ok:=Q^[P]=F1 Else Ok:=UpTab[Ord(Q^[P])]=F1;
    If Ok Then Begin
     K:=2;
     If MatchCase Then Begin
      While(K<=M)and(Q^[P+K-1]=F[K])do Inc(K);
     End
      Else
     While(K<=M)and(UpTab[Ord(Q^[P+K-1])]=F[K])do Inc(K);
     If K>M Then Begin
      If WholeWord Then Begin
       If(P>1)and IsWordCh(Q^[P-1])Then Ok:=False;
       If(P+M<=N)and IsWordCh(Q^[P+M])Then Ok:=False;
      End;
      If Ok Then Begin
       FL:=J;FC:=P-1;
       SearchFrom:=True;
       Exit;
      End;
     End;
    End;
   End;
  End;
 End;
End;

Procedure ShowFound(FL,FC:LongInt);Begin
 SelOn:=True;SelL:=FL;SelC:=FC;
 V[Act].Line:=FL;V[Act].Col:=FC+Length(FindStr);
 EnsureVisible;
End;

Procedure NotFound;Begin
 MsgBox(T('Recherche','Find'),T('Correspondance introuvable.','Match not found.'),'','OK');
End;

Procedure DoFindNext;
Var
 FL,FC:LongInt;
Begin
 If FindStr=''Then Exit;
 If SearchFrom(V[Act].Line,V[Act].Col,True,FL,FC)Then ShowFound(FL,FC)Else NotFound;
End;

Function SelWord:String;
Var
 S:String;
 L1,C1,L2,C2:LongInt;
Begin
 SelWord:='';
 If HasSel Then Begin
  SelNorm(L1,C1,L2,C2);
  If L1=L2 Then SelWord:=Copy(GetLn(L1),C1+1,C2-C1);
 End
  Else
 Begin
  S:=GetLn(V[Act].Line);
  C1:=V[Act].Col;
  If(C1<Length(S))and IsWordCh(S[C1+1])Then Begin
   While(C1>0)and IsWordCh(S[C1])do Dec(C1);
   C2:=C1;
   While(C2<Length(S))and IsWordCh(S[C2+1])do Inc(C2);
   SelWord:=Copy(S,C1+1,C2-C1);
  End;
 End;
End;

Procedure DoFind;
Var
 FIn,FCase,FWord,R:LongInt;
 S:String;
Begin
 S:=FindStr;
 If SelWord<>''Then S:=SelWord;
 DlgInit(T('Recherche','Find'),60,9);
 AddCtl(ckLabel,2,2,20,T('Rechercher :','Find What:'));
 FIn:=AddCtl(ckInput,16,2,41,S);
 FCase:=AddCtl(ckCheck,2,4,25,T('Respecter la casse','Match Upper/Lowercase'));
 If MatchCase Then CV[FCase]:=1;
 FWord:=AddCtl(ckCheck,32,4,25,T('Mot entier','Whole Word'));
 If WholeWord Then CV[FWord]:=1;
 AddButtons(6,T('OK|Annuler','OK|Cancel'));
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 If CT[FIn]=''Then Exit;
 FindStr:=CT[FIn];
 MatchCase:=CV[FCase]<>0;
 WholeWord:=CV[FWord]<>0;
 { la recherche part du debut de la selection courante }
 If HasSel Then Begin
  If(SelL<V[Act].Line)or((SelL=V[Act].Line)and(SelC<V[Act].Col))Then Begin
   V[Act].Line:=SelL;V[Act].Col:=SelC;
  End;
  SelOn:=False;
 End;
 DoFindNext;
End;

Function ReplaceAt(L,C:LongInt):Boolean;
Var
 S:String;
Begin
 ReplaceAt:=False;
 S:=GetLn(L);
 If Length(S)-Length(FindStr)+Length(ReplStr)>MaxLineLen Then Exit;
 Delete(S,C+1,Length(FindStr));
 Insert(ReplStr,S,C+1);
 SetLn(L,S);
 SetModified;
 ReplaceAt:=True;
End;

{ Remplacer tout : FindStr -> ReplStr dans tout le texte ; N
  remplacements, Skip lignes trop longues }
Procedure ReplaceAllCore(Var N,Skip:LongInt);
Var
 L,C,FL,FC:LongInt;
Begin
 N:=0;Skip:=0;
 L:=0;C:=0;
 While SearchFrom(L,C,False,FL,FC)do Begin
  If ReplaceAt(FL,FC)Then Begin
   Inc(N);
   L:=FL;C:=FC+Length(ReplStr);
  End
   Else
  Begin
   Inc(Skip);
   L:=FL;C:=FC+1;
  End;
 End;
End;

Procedure DoReplace;
Var
 FIn,RIn,FCase,FWord,R,BVerify,BAll,FL,FC,L,C,N,Skip,Ans,OL,OC:LongInt;
 S:String;
 Wrapped,Stop:Boolean;
Begin
 S:=FindStr;
 If SelWord<>''Then S:=SelWord;
 DlgInit(T('Remplace','Change'),66,11);
 AddCtl(ckLabel,2,2,20,T('Rechercher :','Find What:'));
 FIn:=AddCtl(ckInput,19,2,44,S);
 AddCtl(ckLabel,2,4,20,T('Remplacer par :','Change To:'));
 RIn:=AddCtl(ckInput,19,4,44,ReplStr);
 FCase:=AddCtl(ckCheck,2,6,25,T('Respecter la casse','Match Upper/Lowercase'));
 If MatchCase Then CV[FCase]:=1;
 FWord:=AddCtl(ckCheck,34,6,25,T('Mot entier','Whole Word'));
 If WholeWord Then CV[FWord]:=1;
 BVerify:=NCtl;
 AddButtons(8,T('Rechercher et v'#130'rifier|Remplacer tout|Annuler','Find and Verify|Change All|Cancel'));
 BAll:=BVerify+1;
 R:=DlgRun;
 If(R<0)or((R<>BVerify)and(R<>BAll))Then Exit;
 If CT[FIn]=''Then Exit;
 FindStr:=CT[FIn];ReplStr:=CT[RIn];
 MatchCase:=CV[FCase]<>0;WholeWord:=CV[FWord]<>0;
 SelOn:=False;
 { Annuler defait tous les remplacements d'un coup }
 Snap(0,NLines-1);
 N:=0;Skip:=0;
 If R=BAll Then ReplaceAllCore(N,Skip)
  Else
 Begin
  OL:=V[Act].Line;OC:=V[Act].Col;
  L:=OL;C:=OC;Wrapped:=False;Stop:=False;
  Repeat
   If Not SearchFrom(L,C,False,FL,FC)Then Begin
    If Wrapped Then Stop:=True
     Else
    Begin
     Wrapped:=True;L:=0;C:=0;
    End;
   End
    Else
   If Wrapped and((FL>OL)or((FL=OL)and(FC>=OC)))Then Stop:=True
    Else
   Begin
    ShowFound(FL,FC);
    ShowEditor;
    DlgForceY:=ScrH-8;
    If V[Act].Line-V[Act].Top+V[Act].Y0>=ScrH-9 Then DlgForceY:=3;
    Ans:=MsgBox(T('Remplace','Change'),T('Remplacer cette occurrence ?','Change this occurrence?'),'',
                T('Remplacer|Passer|Annuler','Change|Skip|Cancel'));
    DlgForceY:=-1;
    SelOn:=False;
    If Ans=0 Then Begin
     If ReplaceAt(FL,FC)Then Begin
      Inc(N);
      If(FL=OL)and(FC<OC)Then OC:=OC+Length(ReplStr)-Length(FindStr);
      L:=FL;C:=FC+Length(ReplStr);
     End
      Else
     Begin
      Inc(Skip);L:=FL;C:=FC+1;
     End;
     V[Act].Col:=C;
    End
     Else
    If Ans=1 Then Begin
     L:=FL;C:=FC+1;
    End
     Else
    Stop:=True;
   End;
  Until Stop;
 End;
 EnsureVisible;
 If(N=0)and(Skip=0)Then NotFound
  Else
 Begin
  S:=T('Remplacement termin'#130' : ','Change complete: ')+IStr(N)+T(' occurrence(s).',' occurrence(s).');
  If Skip>0 Then MsgBox(T('Remplace','Change'),S,IStr(Skip)+T(' ligne(s) trop longue(s) : non remplac'#130'e(s).',' line(s) too long: not changed.'),'OK')
            Else MsgBox(T('Remplace','Change'),S,'','OK');
 End;
End;

{ ==================================================================== }
{ Boites Ouvrir et Sauvegarde sous                                     }
{ ==================================================================== }

Procedure SortList(A,Z:LongInt);
Var
 J,K:LongInt;
 S:String;
 D:Boolean;
Begin
 For J:=A+1 to Z do Begin
  S:=LI[J];D:=LIDir[J];
  K:=J-1;
  While(K>=A)and(StrToUpper(LI[K])>StrToUpper(S))do Begin
   LI[K+1]:=LI[K];LIDir[K+1]:=LIDir[K];
   Dec(K);
  End;
  LI[K+1]:=S;LIDir[K+1]:=D;
 End;
End;

Procedure FillFiles(Dir,Mask:String);
Var
 SR:SearchRec;
 N:String;
 FirstDir,FirstFile:LongInt;
Begin
 NLI:=0;
 If(Length(Dir)>0)and(Dir[Length(Dir)]<>'\')Then Dir:=Dir+'\';
 If Length(Dir)>3 Then Begin
  LI[0]:='..\';LIDir[0]:=True;NLI:=1;
 End;
 FirstDir:=NLI;
 FindFirst(Dir+'*.*',AnyFile,SR);
 While(DosError=0)and(NLI<MaxList)do Begin
  N:=SR.Name;
  If(N<>'.')and(N<>'..')and((SR.Attr And Directory)<>0)Then Begin
   LI[NLI]:=N+'\';LIDir[NLI]:=True;Inc(NLI);
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 SortList(FirstDir,NLI-1);
 FirstFile:=NLI;
 FindFirst(Dir+'*.*',AnyFile,SR);
 While(DosError=0)and(NLI<MaxList)do Begin
  N:=SR.Name;
  If((SR.Attr And Directory)=0)and((SR.Attr And $08)=0)and WildOk(Mask,N)Then Begin
   LI[NLI]:=N;LIDir[NLI]:=False;Inc(NLI);
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 SortList(FirstFile,NLI-1);
End;

Function CurDir:String;
Var
 S:String;
Begin
 GetDir(0,S);
 If IOResult<>0 Then S:='C:\';
 CurDir:=S;
End;

Procedure ChangeDir(S:String;Var Ok:Boolean);Begin
 If(Length(S)>3)and(S[Length(S)]='\')Then S:=Copy(S,1,Length(S)-1);
 If(Length(S)=2)and(S[2]=':')Then S:=S+'\';
 ChDir(S);
 Ok:=IOResult=0;
End;

Function FileDialog(Title:String;Var Name:String;ForSave:Boolean):Boolean;
Var
 Mask,S,D:String;
 FIn,FList,FDir,R:LongInt;
 Ok:Boolean;
Begin
 FileDialog:=False;
 Mask:='*.*';
 If ForSave Then S:=BaseName(Name)Else S:=Mask;
 Repeat
  D:=CurDir;
  FillFiles(D,Mask);
  DlgInit(Title,64,MinL(20,ScrH-2));
  AddCtl(ckLabel,2,2,20,T('Nom du fichier :','File Name:'));
  FIn:=AddCtl(ckInput,19,2,42,S);
  FDir:=AddCtl(ckLabel,2,4,60,Copy(D,1,60));
  AddCtl(ckLabel,2,5,40,T('Fichiers et r'#130'pertoires :','Files and Directories:'));
  FList:=AddCtl(ckList,3,7,57,'');
  CHt[FList]:=DlgH-11;
  DlgLinkInput:=FIn;
  AddButtons(DlgH-2,T('OK|Annuler','OK|Cancel'));
  If FDir<0 Then;
  R:=DlgRun;
  If(R<0)or(R=NCtl-1)Then Exit;
  If R=DlgList Then Begin
   If(CV[FList]>=0)and(CV[FList]<NLI)Then Begin
    If LIDir[CV[FList]]Then Begin
     ChangeDir(LI[CV[FList]],Ok);
     S:=Mask;
    End
     Else
    Begin
     Name:=FExpand(LI[CV[FList]]);
     FileDialog:=True;
     Exit;
    End;
   End;
  End
   Else
  Begin
   S:=TrimS(CT[FIn]);
   If S='' Then S:=Mask
    Else
   If HasWild(S)Then Begin
    Mask:=BaseName(S);
    If Length(S)>Length(Mask)Then Begin
     ChangeDir(Copy(S,1,Length(S)-Length(Mask)),Ok);
     If Not Ok Then ErrorBox(T('R'#130'pertoire introuvable.','Path not found.'),'');
    End;
    S:=Mask;
   End
    Else
   If((Length(S)=2)and(S[2]=':'))or(S[Length(S)]='\')or DirExists(S)Then Begin
    ChangeDir(S,Ok);
    If Not Ok Then ErrorBox(T('R'#130'pertoire introuvable.','Path not found.'),S);
    S:=Mask;
   End
    Else
   Begin
    Name:=FExpand(S);
    FileDialog:=True;
    Exit;
   End;
  End;
 Until False;
End;

{ ==================================================================== }
{ Commandes du menu Fichier                                            }
{ ==================================================================== }

Procedure ResetViews;Begin
 Split:=False;Act:=0;BlkOn:=False;MouseBlk:=False;
 V[0].Top:=0;V[0].Left:=0;V[0].Line:=0;V[0].Col:=0;
 V[0].Y0:=2;V[0].H:=TxtRows;
 V[1]:=V[0];
 SelOn:=False;
End;

Procedure LoadFile(Name:String;Var Ok:Boolean);Begin
 UFree;
 LoadText(Name,Ok);
 FileName:=Name;
 Modified:=False;
 ResetViews;
 If LongCut>0 Then ShowEditor;
 If LongCut>0 Then
  ErrorBox(IStr(LongCut)+T(' ligne(s) de plus de 254 caract'#138'res',' line(s) longer than 254 characters'),
           T('ont '#130't'#130' coup'#130'e(s) en plusieurs lignes.','were split into several lines.'));
End;

Function DoSaveAs:Boolean;
Var
 N:String;
Begin
 DoSaveAs:=False;
 N:=FileName;
 If N=''Then N:='';
 If Not FileDialog(T('Sauvegarde sous','Save As'),N,True)Then Exit;
 If FileExists(N)and(StrToUpper(N)<>StrToUpper(FileName))Then Begin
  If MsgBox(T('Sauvegarde sous','Save As'),StrToUpper(BaseName(N))+T(' existe d'#130'j'#133'.',' already exists.'),
            T('Voulez-vous le remplacer ?','Do you want to replace it?'),T('Oui|Non','Yes|No'))<>0 Then Exit;
 End;
 If Not SaveText(N)Then Begin
  ErrorBox(T('Impossible d'''#130'crire le fichier','Cannot write the file'),N);
  Exit;
 End;
 FileName:=N;
 Modified:=False;
 DoSaveAs:=True;
End;

Function DoSave:Boolean;Begin
 If FileName=''Then DoSave:=DoSaveAs
  Else
 Begin
  DoSave:=False;
  If Not SaveText(FileName)Then Begin
   ErrorBox(T('Impossible d'''#130'crire le fichier','Cannot write the file'),FileName);
   Exit;
  End;
  Modified:=False;
  DoSave:=True;
 End;
End;

{ question avant de perdre un texte modifie : True pour continuer }
Function AskSave:Boolean;
Var
 R:LongInt;
Begin
 AskSave:=True;
 If Not Modified Then Exit;
 R:=MsgBox('EDIT',T('Le fichier ','The file ')+DocTitle+T(' n''est pas sauvegard'#130'.',' is not saved.'),
           T('Le sauvegarder maintenant ?','Save it now?'),T('Oui|Non|Annuler','Yes|No|Cancel'));
 Case R of
  0:AskSave:=DoSave;
  1:AskSave:=True;
  Else AskSave:=False;
 End;
End;

Procedure DoNew;Begin
 If Not AskSave Then Exit;
 UFree;
 DocClear;
 FileName:='';
 Modified:=False;
 UnixEOL:=False;
 ResetViews;
End;

Procedure DoOpen;
Var
 N:String;
 Ok:Boolean;
Begin
 If Not AskSave Then Exit;
 N:='';
 If Not FileDialog(T('Ouvrir','Open'),N,False)Then Exit;
 If Not FileExists(N)Then Begin
  ErrorBox(T('Fichier introuvable.','File not found.'),N);
  Exit;
 End;
 LoadFile(N,Ok);
 If Not Ok Then ErrorBox(T('Impossible de lire le fichier','Cannot read the file'),N);
End;

Procedure DoPrint;
Var
 RSel,RAll,FDest,R,J,K,L1,C1,L2,C2,A,Z,N,W:LongInt;
 Dest,S:String;
 F:File;
 Err:Boolean;
Begin
 DlgInit(T('Imprimer','Print'),56,11);
 RSel:=AddCtl(ckRadio,4,2,40,T('Texte s'#130'lectionn'#130' seulement','Selected Text Only'));
 RAll:=AddCtl(ckRadio,4,3,40,T('Fichier entier','Complete Document'));
 CS[RSel]:=1;CS[RAll]:=1;
 If HasSel Then CV[RSel]:=1 Else CV[RAll]:=1;
 AddCtl(ckLabel,4,5,20,T('Imprimante :','Printer:'));
 FDest:=AddCtl(ckInput,18,5,34,'PRN');
 AddCtl(ckLabel,4,6,50,T('(PRN, LPT1 '#133' LPT3 ou un nom de fichier)','(PRN, LPT1 to LPT3 or a file name)'));
 AddButtons(8,T('OK|Annuler','OK|Cancel'));
 If HasSel Then Focus:=RSel Else Focus:=RAll;
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 Dest:=TrimS(CT[FDest]);
 If Dest=''Then Dest:='PRN';
 If(CV[RSel]<>0)and HasSel Then SelNorm(L1,C1,L2,C2)
  Else
 Begin
  L1:=0;C1:=0;L2:=NLines-1;C2:=MaxLineLen+1;
 End;
 Assign(F,Dest);
 Rewrite(F,1);
 If IOResult<>0 Then Begin
  ErrorBox(T('Impossible d''imprimer sur ','Cannot print to ')+Dest,'');
  Exit;
 End;
 Err:=False;N:=0;
 For J:=L1 to L2 do Begin
  S:=GetLn(J);
  If J=L1 Then A:=C1 Else A:=0;
  If J=L2 Then Z:=MinL(C2,Length(S))Else Z:=Length(S);
  For K:=A+1 to Z do Begin
   IOBuf[N]:=S[K];Inc(N);
  End;
  IOBuf[N]:=#13;Inc(N);
  IOBuf[N]:=#10;Inc(N);
  If(N>SizeOf(IOBuf)-300)or(J=L2)Then Begin
   If J=L2 Then Begin
    IOBuf[N]:=#12;Inc(N);
   End;
   W:=0;
   BlockWrite(F,IOBuf,N,W);
   If(IOResult<>0)or(W<>N)Then Err:=True;
   N:=0;
  End;
 End;
 Close(F);
 If IOResult<>0 Then Err:=True;
 If Err Then ErrorBox(T('Erreur d''impression sur ','Printing error on ')+Dest,'');
End;

{ ==================================================================== }
{ Commandes des menus Vue, Options et Aide                             }
{ ==================================================================== }

Procedure DoSplit;Begin
 If Split or(TxtRows<7)Then Exit;
 Split:=True;
 V[1]:=V[0];
 V[0].H:=(TxtRows-1)div 2;
 V[1].Y0:=V[0].Y0+V[0].H+1;
 V[1].H:=TxtRows-V[0].H-1;
 Act:=0;
 EnsureVisible;
 Act:=1;
 EnsureVisible;
 Act:=0;
End;

Procedure DoCloseWin;Begin
 If Not Split Then Exit;
 If Act=0 Then V[0]:=V[1];
 V[0].Y0:=2;V[0].H:=TxtRows;
 Split:=False;Act:=0;SelOn:=False;
 EnsureVisible;
End;

Procedure SwitchPane;Begin
 If Not Split Then Exit;
 SelOn:=False;
 Act:=1-Act;
 EnsureVisible;
End;

Procedure DoSizeWin;
Var
 Old:LongInt;
 Done:Boolean;
Begin
 If Not Split Then Exit;
 Old:=V[0].H;Done:=False;
 StatusMsg:=T('Haut, Bas : taille de la fen'#136'tre   Entr'#130'e : accepter   '#144'chap : annuler',
              'Up, Down: window size   Enter: accept   Esc: cancel');
 Repeat
  V[1].Y0:=V[0].Y0+V[0].H+1;
  V[1].H:=TxtRows-V[0].H-1;
  ShowEditor;
  CurOn:=False;
  WaitEvent;
  If EvType=1 Then Begin
   If(EvCh=0)and(EvSc=kUp)and(V[0].H>1)Then Dec(V[0].H) Else
   If(EvCh=0)and(EvSc=kDown)and(V[0].H<TxtRows-2)Then Inc(V[0].H) Else
   If EvCh=13 Then Done:=True Else
   If(EvCh=27)or((EvCh=0)and(EvSc=kCheck))Then Begin
    V[0].H:=Old;Done:=True;
   End;
  End
   Else
  If(EvType=2)and(EvMk in[1,2])Then Begin
   If(EvMy>V[0].Y0)and(EvMy-V[0].Y0<=TxtRows-2)Then V[0].H:=EvMy-V[0].Y0;
  End;
 Until Done;
 V[1].Y0:=V[0].Y0+V[0].H+1;
 V[1].H:=TxtRows-V[0].H-1;
 StatusMsg:='';
 Act:=1-Act;EnsureVisible;Act:=1-Act;EnsureVisible;
End;

Procedure DoSettings;
Var
 FTab,FInd,FAsc,FLf,R,N,E:LongInt;
Begin
 DlgInit(T('Ajustements','Settings'),58,12);
 AddCtl(ckLabel,3,2,30,T('Taquets de tabulation :','Tab Stops:'));
 FTab:=AddCtl(ckInput,28,2,5,IStr(TabSize));
 FInd:=AddCtl(ckCheck,3,4,45,T('Retrait automatique (Entr'#130'e)','Automatic indent (Enter)'));
 If AutoIndent Then CV[FInd]:=1;
 FAsc:=AddCtl(ckCheck,3,5,45,T('Cadres en caract'#138'res ASCII (- | +)','ASCII frames (- | +)'));
 If ShowASCII128 Then CV[FAsc]:=1;
 FLf:=AddCtl(ckCheck,3,6,45,T('Fin de ligne LF seul (fichiers Unix)','LF only line ends (Unix files)'));
 If UnixEOL Then CV[FLf]:=1;
 AddButtons(9,T('OK|Annuler','OK|Cancel'));
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 Val(TrimS(CT[FTab]),N,E);
 If(E=0)and(N>=1)and(N<=32)Then TabSize:=N;
 AutoIndent:=CV[FInd]<>0;
 ShowASCII128:=CV[FAsc]<>0;
 If(CV[FLf]<>0)<>UnixEOL Then Begin
  UnixEOL:=CV[FLf]<>0;
  Modified:=True;
 End;
End;

Procedure DoColors;
Var
 FFg,FBg,R:LongInt;
Begin
 DlgInit(T('Couleurs','Colors'),50,11);
 AddCtl(ckLabel,3,2,12,T('Texte :','Text:'));
 FFg:=AddCtl(ckChoice,15,2,24,'');
 CV[FFg]:=TxtAttr and 15;CS[FFg]:=0;
 AddCtl(ckLabel,3,4,12,T('Fond :','Background:'));
 FBg:=AddCtl(ckChoice,15,4,24,'');
 CV[FBg]:=(TxtAttr shr 4)and 15;CS[FBg]:=1;
 AddCtl(ckSample,15,6,24,T('Exemple de texte','Sample text'));
 AddButtons(8,T('OK|Annuler','OK|Cancel'));
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 If(CV[FFg]and 15)=(CV[FBg]and 15)Then Begin
  ErrorBox(T('Le texte et le fond doivent '#136'tre','Text and background must be'),
           T('de couleurs diff'#130'rentes.','different colors.'));
  Exit;
 End;
 TxtAttr:=(CV[FFg]and 15)or((CV[FBg]and 15)shl 4);
End;

Procedure DoHelp;
Var
 Top,H,J,X,Y,W:LongInt;
 Done:Boolean;
 S:String;
Begin
 W:=MinL(ScrW,80);
 H:=ScrH-4;
 X:=(ScrW-W)div 2;Y:=2;
 Top:=0;Done:=False;
 PushScr;
 Repeat
  TopScr;
  Box(X,Y,X+W-1,Y+H-1,$70);
  FrameEmpty(X,Y,X+W-1,Y+H-1,$70);
  S:=' '+T('Commandes','Commands')+' ';
  PutS(X+(W-Length(S))div 2,Y,S,$70);
  For J:=0 to H-3 do Begin
   If Top+J+1<=NHelp Then Begin
    If Language=_English Then S:=HelpEn[Top+J+1]Else S:=HelpFr[Top+J+1];
    PutS(X+1,Y+1+J,Copy(S,1,W-2),$70);
   End;
  End;
  S:=T(' Haut, Bas, Pg.Pr'#130'c, Pg.Suiv : d'#130'filer   '#144'chap : fermer ',' Up, Down, PgUp, PgDn: scroll   Esc: close ');
  PutS(X+(W-Length(S))div 2,Y+H-1,S,$70);
  { barre de defilement (souris) dans le cadre de droite }
  DrawSb(True,X+W-1,Y+1,Y+H-2,Top,MaxL(0,NHelp-(H-2)),$70);
  CurOn:=False;
  WaitEvent;
  If EvType=1 Then Begin
   If(EvCh=27)or(EvCh=13)Then Done:=True Else
   If EvCh=0 Then Case EvSc of
    kUp:If Top>0 Then Dec(Top);
    kDown:If Top<NHelp-(H-2)Then Inc(Top);
    kPgUp:Top:=MaxL(0,Top-(H-3));
    kPgDn:Top:=MaxL(0,MinL(NHelp-(H-2),Top+(H-3)));
    kHome:Top:=0;
    kEnd:Top:=MaxL(0,NHelp-(H-2));
    kF1,kCheck:Done:=True;
   End;
  End
   Else
  If EvType=2 Then Begin
   { souris : molette, barre de defilement (fleches et pistes repetees
     tant que le bouton est tenu, curseur glisse) ; un clic hors de la
     boite ou sur sa ligne du bas la ferme }
   If EvMk=4 Then Top:=MaxL(0,Top-3) Else
   If EvMk=5 Then Top:=MaxL(0,MinL(NHelp-(H-2),Top+3)) Else
   If EvMk in[1,6]Then Begin
    SbHeld:=0;SbDrag:=0;
    If EvMx=X+W-1 Then J:=SbPart(EvMy,Y+1,Y+H-2,Top,MaxL(0,NHelp-(H-2)))Else J:=0;
    If J=3 Then SbDrag:=1 Else
    If J>0 Then SbHeld:=J Else
    If(EvMx<X)or(EvMx>=X+W)or(EvMy<Y)or(EvMy>=Y+H-1)Then Done:=True;
   End
    Else
   If EvMk=3 Then Begin
    SbHeld:=0;SbDrag:=0;
   End
    Else
   If(EvMk in[2,7])and(SbDrag=1)Then Top:=SbValue(EvMy,Y+1,Y+H-2,MaxL(0,NHelp-(H-2)));
   If(SbHeld>0)and(EvMk in[1,6,7])Then Begin
    If(EvMk in[1,6])or(SbPart(EvMy,Y+1,Y+H-2,Top,MaxL(0,NHelp-(H-2)))=SbHeld)and(EvMx=X+W-1)Then
     Case SbHeld of
      1:If Top>0 Then Dec(Top);
      2:Top:=MaxL(0,Top-(H-3));
      4:Top:=MaxL(0,MinL(NHelp-(H-2),Top+(H-3)));
      5:If Top<NHelp-(H-2)Then Inc(Top);
     End;
   End;
  End;
 Until Done;
 HelpTopLast:=Top;
 SbHeld:=0;SbDrag:=0;
 PopScr;
End;

Procedure AboutBox;
Var
 W:LongInt;
Begin
 W:=48;
 DlgInit(T('A propos de EDIT','About EDIT'),W,12);
 AddCtl(ckLabel,(W-19)div 2,2,19,'MS-DOS Editor Clone');
 AddCtl(ckLabel,(W-18)div 2,3,18,'EDIT pour OS2-Zero');
 AddCtl(ckLabel,(W-36)div 2,4,36,T('Portage d''EDIT.PAS du d'#130'p'#147't Pasdows95','Port of EDIT.PAS from Pasdows95'));
 AddCtl(ckLabel,(W-29)div 2,5,29,'github.com/gladir/Pasdows95');
 AddCtl(ckLabel,(W-12)div 2,6,12,'Version '+Version);
 AddCtl(ckLabel,(W-21)div 2,7,21,T('Licence MIT 2022-2026','MIT License 2022-2026'));
 AddButtons(9,'OK');
 DlgRun;
End;

{ ==================================================================== }
{ Essais automatiques (/TEST) : resultats sur COM1                     }
{ ==================================================================== }

Procedure TResult(Name:String;Ok:Boolean);Begin
 If Ok Then Begin
  Inc(TestOk);
  LogCom('EDIT /TEST : OK     '+Name);
 End
  Else
 Begin
  Inc(TestFail);
  LogCom('EDIT /TEST : ECHEC  '+Name);
 End;
End;

Function TWrite(Name:String;B:PBytes;Len:LongInt):Boolean;
Var
 F:File;
 W:LongInt;
Begin
 Assign(F,Name);
 Rewrite(F,1);
 TWrite:=False;
 If IOResult<>0 Then Exit;
 W:=0;
 BlockWrite(F,B^,Len,W);
 Close(F);
 TWrite:=(IOResult=0)and(W=Len);
End;

Var
 TBuf:PBytes;
 TLen:LongInt;

Procedure TAdd(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do Begin
  TBuf^[TLen]:=S[J];Inc(TLen);
 End;
End;

{ contenu attendu du fichier D:\EDT1.TXT apres les modifications }
Procedure TExpected;Begin
 TLen:=0;
 TAdd('bonjour le monde'#13#10'Deuxieme LIGNE'#13#10'        tab'#13#10);
 TAdd(DuplicateString('x',254));
 TAdd(#13#10);
 TAdd(DuplicateString('x',46)+#13#10);
 TAdd('Fin'#13#10'Ajout OS2'#13#10);
End;

Function TFileIs(Name:String):Boolean;
Var
 F:File;
 N,J:LongInt;
Begin
 TFileIs:=False;
 If Not FileExists(Name)Then Exit;
 FileMode:=0;
 Assign(F,Name);
 Reset(F,1);
 FileMode:=2;
 If IOResult<>0 Then Exit;
 N:=0;
 BlockRead(F,IOBuf,SizeOf(IOBuf),N);
 Close(F);
 If IOResult<>0 Then Exit;
 TExpected;
 If N<>TLen Then Begin
  LogCom('EDIT /TEST : taille '+IStr(N)+', attendu '+IStr(TLen));
  Exit;
 End;
 For J:=0 to N-1 do If IOBuf[J]<>TBuf^[J]Then Begin
  LogCom('EDIT /TEST : octet '+IStr(J)+' different');
  Exit;
 End;
 TFileIs:=True;
End;

Function TClip:String;
Var
 N:LongInt;
 S:String;
 B:Array[0..300]of Char;
Begin
 S:='';
 N:=KTaskCtl(141,0,0,0);
 If(N>0)and(N<=MaxLineLen)Then Begin
  N:=KTaskCtl(141,LongInt(@B),SizeOf(B),0);
  If N>MaxLineLen Then N:=MaxLineLen;
  Move(B,S[1],N);
  S[0]:=Chr(N);
 End;
 TClip:=S;
End;

{ essais pendant une boite : controle du genre Kind (le N-ieme, 0..) ou
  bouton de texte S }
Function TCtl(Kind,N:LongInt):LongInt;
Var
 J:LongInt;
Begin
 TCtl:=-1;
 For J:=0 to NCtl-1 do If CK[J]=Kind Then Begin
  If N=0 Then Begin
   TCtl:=J;
   Exit;
  End;
  Dec(N);
 End;
End;

Function TBtn(S:String):LongInt;
Var
 J:LongInt;
Begin
 TBtn:=-1;
 For J:=0 to NCtl-1 do If(CK[J]=ckButton)and(CT[J]=S)Then TBtn:=J;
End;

{ clic sur le controle K de la boite ouverte (file prioritaire) }
Procedure TClickCtl(K:LongInt);Begin
 If K<0 Then Begin
  LogCom('EDIT /TEST : controle introuvable dans la boite');
  Exit;
 End;
 TClick(DlgX+CX[K]+1,DlgY+CY[K],False);
End;

{ texte d'essai : lignes separees par '|', curseur en (L, C) ; Annuler
  oublie, pas de selection ni de bloc }
Procedure TDoc(S:String;L,C:LongInt);
Var
 J:LongInt;
 Cur:String;
Begin
 UFree;
 DocClear;
 Cur:='';
 For J:=1 to Length(S)do
  If S[J]='|'Then Begin
   SetLn(NLines-1,Cur);AppendLn('');Cur:='';
  End
   Else
  Cur:=Cur+S[J];
 SetLn(NLines-1,Cur);
 FileName:='D:\EDT3.TXT';
 ResetViews;
 SelOn:=False;BlkEnd;
 V[0].Line:=L;V[0].Col:=C;
 Modified:=True;
End;

{ toutes les lignes du texte, separees par '|' }
Function TAll:String;
Var
 J:LongInt;
 S:String;
Begin
 S:='';
 For J:=0 to NLines-1 do Begin
  If J>0 Then S:=S+'|';
  S:=S+GetLn(J);
 End;
 TAll:=S;
End;

Procedure TestCheck(Id:LongInt);
Var
 Ok:Boolean;
 J,K,Th,Y0,H,L1,L2,C1,C2:LongInt;
Begin
 Y0:=V[Act].Y0;H:=V[Act].H;
 { essais qui ajoutent des evenements (positions connues seulement
   maintenant) : file prioritaire }
 TFront:=True;
 Case Id of
  150:Begin
   Th:=SbThumb(Y0,Y0+H-1,V[Act].Line,NLines-1);
   TMou(4,ScrW-1,Th,700);TMou(2,ScrW-1,Th-2,40);TMou(2,ScrW-1,Y0+1,40);TMou(0,ScrW-1,Y0+1,40);
  End;
  151:Begin
   Th:=SbThumb(1,ScrW-2,V[Act].Col,MaxLineLen);
   TMou(4,Th,ScrH-2,700);TMou(2,Th-5,ScrH-2,40);TMou(2,2,ScrH-2,40);TMou(0,2,ScrH-2,40);
  End;
  160:Begin
   { Ajustements : case Retrait automatique ; Annuler enfonce puis
     relache hors du bouton (rien) ; OK }
   TClickCtl(TCtl(ckCheck,0));
   K:=TBtn(T('Annuler','Cancel'));
   If K>=0 Then Begin
    TMou(4,DlgX+CX[K]+2,DlgY+CY[K],700);TMou(2,DlgX+2,DlgY+1,40);TMou(0,DlgX+2,DlgY+1,40);
   End;
   TClickCtl(TBtn('OK'));
  End;
  161,162:Begin
   { Couleurs : fleche de droite (161) ou de gauche (162) du texte, OK }
   K:=TCtl(ckChoice,0);
   If K>=0 Then Begin
    If Id=161 Then TClick(DlgX+CX[K]+CW[K]-2,DlgY+CY[K],False)
              Else TClick(DlgX+CX[K]+1,DlgY+CY[K],False);
   End;
   TClickCtl(TBtn('OK'));
  End;
  170:TClickCtl(TBtn(T('Non','No')));
  { demandes 280, 291 : textes d'essai }
  180:TDoc('abcdef|ghijkl|mnopqr|st',0,1);
  188:TDoc('pomme|Banane|c'#130'rise|banane|10|9|pomme',0,0);
  210:TDoc('b|a|c',0,0);
  211:TDoc('abcdef|ghijkl|mnopqr',0,0);
  212:TDoc('abc',0,3);
  213:TDoc('abcdef',0,3);
  171,173:Begin
   { Ouvrir : clic (171) puis double clic (173) sur EDT1.TXT dans la liste }
   K:=TCtl(ckList,0);
   J:=-1;
   For Th:=0 to NLI-1 do If LI[Th]='EDT1.TXT'Then J:=Th;
   If(K>=0)and(J>=CS[K])and(J<CS[K]+CHt[K])Then Begin
    If Id=171 Then TClick(DlgX+CX[K]+2,DlgY+CY[K]+J-CS[K],False)
              Else TDbl(DlgX+CX[K]+2,DlgY+CY[K]+J-CS[K]);
   End
    Else
   LogCom('EDIT /TEST : EDT1.TXT absent de la liste ('+IStr(NLI)+' entree(s))');
  End;
 End;
 TFront:=False;
 Case Id of
  2:TResult('frappe et Entree (ligne 7 = "Ajout OS2")',(NLines=7)and(GetLn(6)='Ajout OS2')and(V[Act].Line=6)and(V[Act].Col=9));
  3:TResult('Maj+Fin et Ctrl+Inser : presse-papiers = "Ajout OS2"',TClip='Ajout OS2');
  4:TResult('Maj+Inser : texte colle en fin de ligne 1',GetLn(0)='Bonjour le mondeAjout OS2');
  5:TResult('Retour arriere et ecrasement (Inser)',(GetLn(0)='bonjour le monde')and InsMode);
  6:TResult('Recherche "DEUX" (sans la casse) : ligne 2 choisie',HasSel and(V[Act].Line=1)and(SelC=0)and(V[Act].Col=4));
  7:TResult('Remplace tout "ligne" -> "LIGNE"',GetLn(1)='Deuxieme LIGNE');
  8:TResult('Vue : fragmenter, F6, fermer la fenetre',(Not Split)and(Act=0));
  9:Begin
   Ok:=(Not Modified)and TFileIs('D:\EDT1.TXT');
   TResult('Sauvegarde : fichier D:\EDT1.TXT conforme',Ok);
  End;
  10:TResult('Fragmenter : deux vues',Split and(Act=1));
  11:TResult('Couper (Maj+Suppr) puis Coller (Ctrl+V)',(GetLn(5)='Fin')and Modified);
  { souris (demande 207) }
  20:TResult('souris : clic dans le texte (ligne 2, colonne 4)',(V[Act].Line=1)and(V[Act].Col=3)and Not HasSel and Not MouBtn);
  21:TResult('souris : glisser = selection "bonjour"',HasSel and(SelL=0)and(SelC=0)and(V[Act].Line=0)and(V[Act].Col=7));
  22:TResult('souris : menu Edition, Copier : presse-papiers = "bonjour"',TClip='bonjour');
  23:TResult('souris : glisser de Fichier a Vue puis sur Fragmente, relacher',Split and(Act=0));
  24:TResult('souris : clic dans la vue du bas (vue active)',(Act=1)and(V[1].Line=V[1].Top+1));
  25:TResult('souris : separation des vues glissee de 3 lignes',Split and(V[0].H=(TxtRows-1)div 2+3)and(V[1].H=TxtRows-V[0].H-1));
  26:TResult('souris : Vue, Ferme la fenetre',(Not Split)and(V[0].H=TxtRows));
  27:TResult('souris : molette (bas, bas, haut)',(NLines=47)and(V[Act].Top=3)and(V[Act].Line=6));
  28:TResult('souris : fleche du bas de la barre verticale',(V[Act].Top=4)and(V[Act].Line=6));
  29:TResult('souris : fleche tenue (3 repetitions)',(V[Act].Top=8)and(V[Act].Line=8)and Not MouBtn);
  30:TResult('souris : piste sous le curseur = page suivante',(V[Act].Top=8+H-1)and(V[Act].Line=MinL(NLines-1,8+H-1)));
  31:TResult('souris : curseur de la barre verticale glisse en haut',(V[Act].Line=0)and(V[Act].Top=0));
  32:TResult('souris : fleche de droite de la barre horizontale',(V[Act].Left=1)and(V[Act].Col=1));
  33:TResult('souris : piste de droite = un ecran a droite',(V[Act].Left=1+ScrW-2)and(V[Act].Col=V[Act].Left));
  34:TResult('souris : curseur de la barre horizontale glisse a gauche',(V[Act].Left=0)and(V[Act].Col=0));
  35:TResult('souris : double clic = mot "Deuxieme"',HasSel and(SelL=1)and(SelC=0)and(V[Act].Line=1)and(V[Act].Col=8));
  36:TResult('souris : Maj+clic etend la selection',HasSel and(SelL=0)and(SelC=0)and(V[Act].Line=1)and(V[Act].Col=4));
  37:TResult('souris : glisser sous le texte = defilement automatique',HasSel and(V[Act].Top=4)and(V[Act].Line=4+H-1)and Not MouBtn);
  38:TResult('souris : clic sur Mode (ligne d''etat) = Ecrasement',Not InsMode);
  39:TResult('souris : second clic sur Mode = Insertion',InsMode);
  40:TResult('souris : F1=Aide, molette, fleche de la barre, clic dehors',HelpTopLast=4);
  41:TResult('souris : Ajustements, case cochee, Annuler relache dehors, OK',Not AutoIndent);
  42:TResult('souris : Couleurs, fleche de droite, OK (texte gris fonce)',TxtAttr=$08);
  43:TResult('souris : Couleurs, fleche de gauche, OK (texte gris clair)',TxtAttr=$07);
  { selection en bloc (demande 280) }
  181:Begin
   BlkBounds(L1,L2,C1,C2);
   TResult('bloc : Alt+Maj+Droite x 2, Alt+Maj+Bas x 2 = lignes 1-3, colonnes 2-3',BlkOn and(L1=0)and(L2=2)and(C1=1)and(C2=3));
  End;
  182:TResult('bloc : Ctrl+C = colonne "bc hi no"',TClip='bc'#13#10'hi'#13#10'no'#13#10);
  183:TResult('bloc : frappe "X" sur les 3 lignes',(TAll='aXdef|gXjkl|mXpqr|st')and BlkOn);
  184:TResult('bloc : Retour arriere sur les 3 lignes',TAll='adef|gjkl|mpqr|st');
  185:TResult('Annuler (Ctrl+Z) : retour avant Retour arriere',TAll='aXdef|gXjkl|mXpqr|st');
  186:TResult('second Annuler : retablit',TAll='adef|gjkl|mpqr|st');
  187:TResult('bloc : Ctrl+V = collage en colonne',TAll='bcadef|higjkl|nompqr|st');
  { outils du menu Edition (demande 291) }
  189:TResult('menu Edition, Ligne, Trier, sans casse croissant',TAll='10|9|Banane|banane|c'#130'rise|pomme|pomme');
  190:TResult('menu Edition, Ligne, Supprimer les lignes en double',TAll='10|9|Banane|banane|c'#130'rise|pomme');
  191:TResult('menu Edition, Ligne, Trier, entier croissant',TAll='Banane|banane|c'#130'rise|pomme|9|10');
  192:TResult('Ctrl+A, Ctrl+Maj+U : MAJUSCULES (accents de la page 850)',TAll='BANANE|BANANE|C'#144'RISE|POMME|9|10');
  193:TResult('Annuler : minuscules revenues',TAll='Banane|banane|c'#130'rise|pomme|9|10');
  194:TResult('Ctrl+Q : commentaire "# " (fichier .TXT)',GetLn(0)='# Banane');
  195:TResult('Ctrl+Q : decommenter',GetLn(0)='Banane');
  196:TResult('Ctrl+D : dupliquer la ligne',(NLines=7)and(GetLn(0)='Banane')and(GetLn(1)='Banane'));
  197:TResult('Ctrl+Maj+Bas : deplacer la ligne vers le bas',(GetLn(1)='banane')and(GetLn(2)='Banane')and(V[Act].Line=2));
  198:TResult('menu Edition, Indentation, Augmenter',GetLn(1)=DuplicateString(' ',TabSize)+'banane');
  199:TResult('Maj+Tab : diminuer l''indentation',GetLn(1)='banane');
  200:TResult('Ctrl+J : joindre deux lignes',(GetLn(1)='banane Banane')and(NLines=6));
  201:TResult('F5 : heure et date (hh:mm jj/mm/aaaa)',(LnLen(1)=13+16)and(Copy(GetLn(1),9,1)=':')and(Copy(GetLn(1),15,1)='/'));
  202:TResult('souris : survol de Ligne, Trier, clic sur Lexicographique croissant',TAll='a|b|c');
  203:Begin
   BlkBounds(L1,L2,C1,C2);
   TResult('souris : Alt+glisser = bloc lignes 1-3, colonnes 2-4',BlkOn and(L1=0)and(L2=2)and(C1=1)and(C2=4));
  End;
  204:TResult('bloc : Suppr enleve le rectangle',TAll='aef|gkl|mqr');
  205:TResult('Annuler : la frappe "xyz" est defaite d''un coup',TAll='abc');
  206:TResult('second Annuler : "xyz" retabli',TAll='abcxyz');
  207:TResult('Annuler apres Entree : ligne rejointe',(TAll='abcdef')and(NLines=1));
  172:Begin
   K:=TCtl(ckList,0);
   Ok:=(K>=0)and(DlgLinkInput>=0);
   If Ok Then Ok:=(CV[K]>=0)and(CV[K]<NLI)and(LI[CV[K]]='EDT1.TXT')and(CT[DlgLinkInput]='EDT1.TXT');
   TResult('souris : Ouvrir, clic dans la liste = nom du fichier',Ok);
  End;
  174:TResult('souris : double clic dans la liste = ouvrir D:\EDT1.TXT',(StrToUpper(FileName)='D:\EDT1.TXT')and
               Not Modified and(NLines=7)and(GetLn(6)='Ajout OS2'));
 End;
End;

{ ==================================================================== }
{ Mesure des performances (/BENCH, demande 292)                        }
{ ==================================================================== }

{ EDIT /BENCH : sans clavier, chaque etape sur un texte de 20000 lignes
  (ecrit dans D:\EDB.TXT), avec son temps (ms, GetTickCount) et une
  empreinte du texte sur COM1 ; l'empreinte doit etre la meme avant et
  apres une optimisation (meme comportement). }

Function DocHash:LongInt;
Var
 J,K,H:LongInt;
 P:PLine;
Begin
 H:=NLines;
 For J:=0 to NLines-1 do Begin
  P:=Lines^[J];
  If P<>Nil Then For K:=1 to Ord(P^[0])do H:=((H shl 5)+H+Ord(P^[K]))and $FFFFFF;
  H:=((H shl 5)+H+13)and $FFFFFF;
 End;
 DocHash:=H;
End;

Var
 BT0,BTot:LongInt;

Procedure BStart;Begin
 BT0:=KTicks;
End;

Procedure BStop(Name:String);
Var
 D:LongInt;
Begin
 D:=KTicks-BT0;
 BTot:=BTot+D;
 LogCom('EDIT /BENCH : '+PadRight(Name,34)+IStr(D)+' ms  ('+IStr(NLines)+' lignes, empreinte '+IStr(DocHash)+')');
End;

Procedure BenchRun;
Var
 J,K,N,Skip,FL,FC:LongInt;
 Ok:Boolean;
 B:PBytes;
 S:String;
Begin
 LogCom('EDIT /BENCH : debut ('+IStr(ScrW)+' x '+IStr(ScrH)+')');
 BTot:=0;
 GetMem(B,1200000);
 N:=0;
 For J:=1 to 20000 do Begin
  If J mod 10=0 Then S:='doublon '+IStr(J mod 100)
   Else
  S:='Ligne '+IStr(J)+' : le renard brun saute par-dessus le chien '+IStr((J*7919)mod 20011);
  If J mod 7=0 Then S:=#9+S;
  For K:=1 to Length(S)do Begin B^[N]:=S[K];Inc(N);End;
  B^[N]:=#13;B^[N+1]:=#10;N:=N+2;
 End;
 Ok:=TWrite('D:\EDB.TXT',B,N);
 FreeMem(B,1200000);
 If Not Ok Then LogCom('EDIT /BENCH : D:\EDB.TXT non ecrit');
 FileName:='D:\EDB.TXT';
 BStart;
 For K:=1 to 3 do LoadText('D:\EDB.TXT',Ok);
 ResetViews;
 BStop('lecture du fichier (x 3)');
 BStart;
 For K:=0 to 299 do Begin
  V[0].Top:=(K*67)mod(NLines-30);V[0].Line:=V[0].Top+5;V[0].Left:=(K mod 3)*7;
  ShowEditor;Flush;
 End;
 V[0].Top:=0;V[0].Line:=0;V[0].Left:=0;
 BStop('affichage de 300 ecrans');
 FindStr:='renard gris';MatchCase:=False;WholeWord:=False;
 BStart;
 For K:=1 to 5 do If SearchFrom(0,0,False,FL,FC)Then LogCom('EDIT /BENCH : trouve ?');
 BStop('recherche absente, sans casse (x 5)');
 MatchCase:=True;
 BStart;
 For K:=1 to 5 do If SearchFrom(0,0,False,FL,FC)Then LogCom('EDIT /BENCH : trouve ?');
 BStop('recherche absente, casse (x 5)');
 MatchCase:=False;FindStr:='RENARD';ReplStr:='loup';
 BStart;
 CmdSnapped:=False;Snap(0,NLines-1);
 ReplaceAllCore(N,Skip);
 BStop('remplacer tout ('+IStr(N)+')');
 BStart;
 CmdSnapped:=False;LinesOp(1001);
 BStop('trier (sans casse)');
 BStart;
 CmdSnapped:=False;LinesOp(901);
 BStop('supprimer les doubles');
 BStart;
 DoUndo;
 BStop('annuler');
 BStart;
 CmdSnapped:=False;SelectAll;ChangeCase(800);
 BStop('MAJUSCULES (tout)');
 BStart;
 CmdSnapped:=False;
 SelOn:=True;SelL:=100;SelC:=3;V[0].Line:=15000;V[0].Col:=5;
 DeleteSel;
 BStop('supprimer une selection de 14900 lignes');
 BStart;
 DoUndo;
 BStop('annuler');
 BStart;
 Ok:=SaveText('D:\EDB2.TXT');
 BStop('sauvegarde');
 LogCom('EDIT /BENCH : total '+IStr(BTot)+' ms');
End;

Procedure TestRun;
Var
 J,Y0,Y1,H,HX,SX,ST,SX2,ST2:LongInt;
 Ok:Boolean;
 T0:LongInt;
Begin
 LogCom('EDIT /TEST : debut des essais ('+IStr(ScrW)+' x '+IStr(ScrH)+')');
 GetMem(TBuf,400000);
 { 1. gros fichier : 20000 lignes }
 TLen:=0;
 For J:=1 to 20000 do TAdd('Ligne '+IStr(J)+#13#10);
 Ok:=TWrite('D:\EDT2.TXT',TBuf,TLen);
 TResult('ecriture de D:\EDT2.TXT ('+IStr(TLen)+' octets)',Ok);
 T0:=KTicks;
 LoadText('D:\EDT2.TXT',Ok);
 TResult('lecture de 20000 lignes en '+IStr(KTicks-T0)+' ms',Ok and(NLines=20000)and(GetLn(19999)='Ligne 20000')and(GetLn(0)='Ligne 1'));
 V[0].Line:=19999;EnsureVisible;ShowEditor;Flush;
 DocClear;
 { 2. fichier avec tabulation et ligne trop longue (300 caracteres) }
 TLen:=0;
 TAdd('Bonjour le monde'#13#10'Deuxieme ligne'#13#10#9'tab'#13#10);
 TAdd(DuplicateString('x',254));
 TAdd(DuplicateString('x',46)+#13#10'Fin'#13#10);
 Ok:=TWrite('D:\EDT1.TXT',TBuf,TLen);
 LoadText('D:\EDT1.TXT',Ok);
 FileName:='D:\EDT1.TXT';
 ResetViews;
 TResult('lecture : 6 lignes, tabulation developpee, ligne de 300 coupee',
         Ok and(NLines=6)and(GetLn(2)='        tab')and(LnLen(3)=254)and(LnLen(4)=46)and(LongCut=1)and(GetLn(5)='Fin'));
 { 3. touches simulees }
 TKey(kCtEnd,4);TPush(13,$1C,0);TType('Ajout OS2');TCheck(2);
 TKey(kHome,0);TKey(kHome,0);TKey(kEnd,1);TKey(kCtIns,4);TCheck(3);
 TKey(kCtHome,4);TKey(kEnd,0);TKey(kIns,1);TCheck(4);
 For J:=1 to 9 do TPush(8,$0E,0);
 TKey(kHome,0);TKey(kIns,0);TType('b');TKey(kIns,0);TCheck(5);
 { Recherche par le menu : Alt+R, Entree, "DEUX", Entree }
 TKey($13,8);TPush(13,$1C,0);TPush(25,$15,4);TType('DEUX');TPush(13,$1C,0);TCheck(6);
 { Remplace : Alt+R, Bas, Bas, Entree, "ligne", Tab, "LIGNE", Tab x 4 (Remplacer tout), Entree, Entree }
 TKey($13,8);TKey(kDown,0);TKey(kDown,0);TPush(13,$1C,0);
 TPush(25,$15,4);TType('ligne');TPush(9,$0F,0);TPush(25,$15,4);TType('LIGNE');
 For J:=1 to 4 do TPush(9,$0F,0);
 TPush(13,$1C,0);TPush(13,$1C,0);TCheck(7);
 { Vue : Alt+V, Entree (fragmenter), F6, verification, Alt+V, Bas, Bas, Entree (fermer) }
 TKey($2F,8);TPush(13,$1C,0);TKey(kF6,0);TCheck(10);
 TKey($2F,8);TKey(kDown,0);TKey(kDown,0);TPush(13,$1C,0);TCheck(8);
 { Fichier, Sauvegarde : Alt+F, Bas, Bas, Entree }
 TKey($21,8);TKey(kDown,0);TKey(kDown,0);TPush(13,$1C,0);TCheck(9);
 { Couper la ligne "Fin" (Maj+Bas, Maj+Suppr) puis Ctrl+V }
 TKey(kCtHome,4);For J:=1 to 5 do TKey(kDown,0);
 TKey(kHome,0);TKey(kDown,1);TKey(kDel,1);TPush(22,$2F,4);TCheck(11);
 { 4. souris (demande 207) : evenements bruts simules (MOUEVENTINFO),
   decodes comme ceux de MOUCALLS (plein ecran) et de la console de
   PMVIOP (fenetre OS/2) ; positions calculees comme a l'ecran }
 ChDir('D:\');
 If IOResult<>0 Then LogCom('EDIT /TEST : D:\ inaccessible');
 Y0:=2;H:=TxtRows;
 Y1:=Y0+(TxtRows-1)div 2+1;   { ligne du haut de la vue du bas }
 HX:=(ScrW-MinL(ScrW,80))div 2+MinL(ScrW,80)-1;
 TKey(kCtHome,4);
 TClick(1+3,Y0+1,False);TCheck(20);
 TMou(4,1,Y0,700);TMou(2,4,Y0,40);TMou(2,8,Y0,40);TMou(0,8,Y0,40);TCheck(21);
 TClick(MenuTitleX(2)+1,0,False);TClick(MenuBoxX(2)+3,2+3,False);TCheck(22);
 TMou(4,MenuTitleX(1)+1,0,700);TMou(2,MenuTitleX(4)+1,0,60);TMou(2,MenuBoxX(4)+3,2,60);TMou(0,MenuBoxX(4)+3,2,60);TCheck(23);
 TClick(5,Y1+1,False);TCheck(24);
 TMou(4,10,Y1-1,700);TMou(2,10,Y1+1,60);TMou(2,10,Y1+2,60);TMou(0,10,Y1+2,60);TCheck(25);
 TClick(MenuTitleX(4)+1,0,False);TClick(MenuBoxX(4)+3,2+2,False);TCheck(26);
 TKey(kCtEnd,4);For J:=1 to 40 do TPush(13,$1C,0);TKey(kCtHome,4);
 TMou($200,10,5,50);TMou($200,10,5,50);TMou($100,10,5,50);TCheck(27);
 TClick(ScrW-1,Y0+H-1,False);TCheck(28);
 TMou(4,ScrW-1,Y0+H-1,700);TRepeat;TRepeat;TRepeat;TMou(0,ScrW-1,Y0+H-1,40);TCheck(29);
 TClick(ScrW-1,Y0+H-2,False);TCheck(30);
 TCheck(150);TCheck(31);
 TClick(ScrW-2,ScrH-2,False);TCheck(32);
 TClick(ScrW-3,ScrH-2,False);TCheck(33);
 TCheck(151);TCheck(34);
 TDbl(3,Y0+1);TCheck(35);
 TClick(1,Y0,False);TClick(5,Y0+1,True);TCheck(36);
 TMou(4,10,Y0+H-1,700);TMou(2,10,ScrH-1,40);TRepeat;TRepeat;TRepeat;TMou(0,10,ScrH-1,40);TCheck(37);
 TClick(20,ScrH-1,False);TCheck(38);TClick(20,ScrH-1,False);TCheck(39);
 TClick(2,ScrH-1,False);TMou($200,10,10,50);TClick(HX,ScrH-4,False);TClick(10,0,False);TCheck(40);
 TClick(MenuTitleX(5)+1,0,False);TClick(MenuBoxX(5)+3,2,False);TCheck(160);TCheck(41);
 TClick(MenuTitleX(5)+1,0,False);TClick(MenuBoxX(5)+3,3,False);TCheck(161);TCheck(42);
 TClick(MenuTitleX(5)+1,0,False);TClick(MenuBoxX(5)+3,3,False);TCheck(162);TCheck(43);
 TClick(MenuTitleX(1)+1,0,False);TClick(MenuBoxX(1)+3,3,False);
 TCheck(170);TCheck(171);TCheck(172);TCheck(173);TCheck(174);
 { 5. selection en bloc (demande 280) : codes Alt du BIOS (plein ecran,
   SSH) et code de la touche avec Alt+Maj (fenetre OS/2) }
 TCheck(180);
 TKey(kAltRight,$0A);TKey(kRight,$0A);TKey(kAltDown,$0A);TKey(kDown,$0A);TCheck(181);
 TPush(3,$2E,4);TCheck(182);
 TType('X');TCheck(183);
 TPush(8,$0E,0);TCheck(184);
 TPush(26,$2C,4);TCheck(185);
 TPush(26,$2C,4);TCheck(186);
 TKey(kCtHome,4);TPush(22,$2F,4);TCheck(187);
 { 6. outils du menu Edition (demande 291), au clavier : Alt+E, Fin
   (Traitement des espacements), Haut, Haut (Ligne), Droite (sous-menu) }
 TCheck(188);
 TKey($12,8);TKey(kEnd,0);TKey(kUp,0);TKey(kUp,0);TKey(kRight,0);
 TKey(kEnd,0);TKey(kRight,0);TKey(kDown,0);TPush(13,$1C,0);TCheck(189);
 TKey($12,8);TKey(kEnd,0);TKey(kUp,0);TKey(kUp,0);TKey(kRight,0);
 TKey(kDown,0);TPush(13,$1C,0);TCheck(190);
 TKey($12,8);TKey(kEnd,0);TKey(kUp,0);TKey(kUp,0);TKey(kRight,0);
 TKey(kEnd,0);TKey(kRight,0);TKey(kDown,0);TKey(kDown,0);TPush(13,$1C,0);TCheck(191);
 TPush(1,$1E,4);TPush(21,$16,5);TCheck(192);
 TPush(26,$2C,4);TCheck(193);
 TKey(kCtHome,4);TPush(17,$10,4);TCheck(194);
 TPush(17,$10,4);TCheck(195);
 TPush(4,$20,4);TCheck(196);
 TKey(kDown,0);TKey(kCtDown,5);TCheck(197);
 TKey(kUp,0);TKey($12,8);TKey(kEnd,0);For J:=1 to 4 do TKey(kUp,0);TKey(kRight,0);TPush(13,$1C,0);TCheck(198);
 TKey(kShTab,1);TCheck(199);
 TPush(10,$24,4);TCheck(200);
 TKey(kF5,0);TCheck(201);
 { 7. souris : survol des menus (demande 290) : clic sur Edition, survol
   de Recherche puis retour sur Edition, survol de Ligne (sous-menu),
   de Trier les lignes (sous-sous-menu), clic sur le premier tri }
 TCheck(210);
 TClick(MenuTitleX(2)+1,0,False);
 TMou(0,MenuTitleX(3)+1,0,60);TMou(0,MenuTitleX(2)+1,0,60);
 TMou(0,MenuBoxX(2)+3,2+12,60);
 MenuPos(9,2,MenuBoxX(2),1,12,SX,ST);
 TMou(0,SX+3,ST+1+15,60);
 MenuPos(10,9,SX,ST,15,SX2,ST2);
 TMou(0,SX2+3,ST2+1,60);
 TClick(SX2+3,ST2+1,False);TCheck(202);
 { Alt+glisser (demande 280) puis Suppr }
 TCheck(211);
 TMou(4+$80000,1+1,Y0,700);TMou(2+$80000,1+3,Y0+1,60);TMou(2+$80000,1+4,Y0+2,60);TMou(0+$80000,1+4,Y0+2,60);
 TCheck(203);
 TKey(kDel,0);TCheck(204);
 { Annuler : frappe groupee, Entree }
 TCheck(212);TType('xyz');TPush(26,$2C,4);TCheck(205);
 TPush(26,$2C,4);TCheck(206);
 TCheck(213);TPush(13,$1C,0);TPush(26,$2C,4);TCheck(207);
 { Sortir : Echap -> "Sauvegarder ?" -> Tab (Non), Entree }
 TPush(27,1,0);TPush(9,$0F,0);TPush(13,$1C,0);
End;

Procedure TestDone;
Var
 Ok:Boolean;
Begin
 Ok:=TFileIs('D:\EDT1.TXT');
 TResult('Sortir sans sauvegarder : fichier inchange',Ok);
 LogCom('EDIT /TEST : '+IStr(TestOk)+' essai(s) reussi(s), '+IStr(TestFail)+' echec(s)');
End;

{ ==================================================================== }
{ Boucle de l'editeur                                                  }
{ ==================================================================== }

Procedure DoCommand(R:LongInt);Begin
 Case R of
  100:DoNew;
  101:DoOpen;
  102:DoSave;
  103:DoSaveAs;
  104:DoNew;
  106:DoPrint;
  108:If AskSave Then Terminated:=True;
  { menu Edition (demande 291) }
  200:DoUndo;
  202:DoCut;
  203:DoCopy;
  204:BlkPaste;
  205:DoClear;
  207:SelectAll;
  208:TimeDate;
  700:Indent(True);
  701:Indent(False);
  800..805:ChangeCase(R);
  900:DupLines;
  901,902,908,909,913,914:LinesOp(R);
  903:SplitLines;
  904:JoinLines;
  905:MoveLines(False);
  906:MoveLines(True);
  910:InsBlankLine(False);
  911:InsBlankLine(True);
  1000..1004,1006..1010:LinesOp(R);
  1100..1102:Comment(R);
  1200..1202,1204..1206:Blanks(R);
  300:DoFind;
  301:DoFindNext;
  302:DoReplace;
  400:DoSplit;
  401:DoSizeWin;
  402:DoCloseWin;
  500:DoSettings;
  501:DoColors;
  600:DoHelp;
  601:AboutBox;
 End;
 EnsureVisible;
End;

{ deplacement du curseur avec ou sans Maj (selection) }
Procedure MoveKey(Sc:LongInt);
Var
 Sh:Boolean;
 H:LongInt;
Begin
 { une touche de deplacement sans Alt quitte le mode bloc (le curseur
   reste au coin du bloc) }
 BlkEnd;
 Sh:=KShift;
 If Sh and Not SelOn Then Begin
  SelOn:=True;SelL:=V[Act].Line;SelC:=V[Act].Col;
 End;
 If Not Sh Then SelOn:=False;
 H:=V[Act].H;
 Case Sc of
  kLeft:If V[Act].Col>0 Then Dec(V[Act].Col);
  kRight:If V[Act].Col<MaxLineLen Then Inc(V[Act].Col);
  kUp:If V[Act].Line>0 Then Dec(V[Act].Line);
  kDown:If V[Act].Line<NLines-1 Then Inc(V[Act].Line);
  kHome:SmartHome;
  kEnd:V[Act].Col:=LnLen(V[Act].Line);
  kPgUp:Begin
   V[Act].Top:=MaxL(0,V[Act].Top-(H-1));
   V[Act].Line:=MaxL(0,V[Act].Line-(H-1));
  End;
  kPgDn:Begin
   If V[Act].Top+(H-1)<NLines Then V[Act].Top:=V[Act].Top+(H-1);
   V[Act].Line:=MinL(NLines-1,V[Act].Line+(H-1));
  End;
  kCtHome:Begin
   V[Act].Line:=0;V[Act].Col:=0;
  End;
  kCtEnd:Begin
   V[Act].Line:=NLines-1;V[Act].Col:=LnLen(NLines-1);
  End;
  kCtLeft:WordLeft;
  kCtRight:WordRight;
 End;
 EnsureVisible;
End;

Procedure HandleKey;
Var
 C:Char;
 M:LongInt;
Begin
 If EvCh=0 Then Begin
  If(EvSc=kCheck)Then Begin
   TestCheck(EvSt);
   Exit;
  End;
  { Alt+Maj+touche de deplacement : selection en bloc (demande 280) ;
    plein ecran et SSH : codes Alt du BIOS (97h a A1h), fenetre OS/2 :
    code de la touche avec l'etat Alt }
  If KAlt and KShift and(EvSc in[kHome,kUp,kPgUp,kLeft,kRight,kEnd,kDown,kPgDn,$97..$A1])Then Begin
   BlkKey(EvSc);
   Exit;
  End;
  If KAlt Then Begin
   C:=AltLetter;
   If C<>#0 Then Begin
    M:=MenuByLetter(C);
    If M>0 Then DoCommand(RunMenu(M,False));
    Exit;
   End;
  End;
  Case EvSc of
   kAltAlone,kF10:DoCommand(RunMenu(1,False));
   kF1:DoHelp;
   kF3:If FindStr<>''Then DoFindNext Else DoFind;
   kF5:DoCommand(208);
   kF6:Begin BlkEnd;SwitchPane;End;
   kShTab:DoCommand(701);
   kLeft,kRight,kUp,kDown,kHome,kEnd,kPgUp,kPgDn,kCtHome,kCtEnd,kCtLeft,kCtRight:MoveKey(EvSc);
   kCtUp:If KShift Then DoCommand(905)Else Begin
    If V[Act].Top>0 Then Dec(V[Act].Top);
    If V[Act].Line>=V[Act].Top+V[Act].H Then V[Act].Line:=V[Act].Top+V[Act].H-1;
   End;
   kCtDown:If KShift Then DoCommand(906)Else Begin
    If V[Act].Top<NLines-1 Then Inc(V[Act].Top);
    If V[Act].Line<V[Act].Top Then V[Act].Line:=MinL(NLines-1,V[Act].Top);
   End;
   kCtPgUp:Begin
    V[Act].Left:=MaxL(0,V[Act].Left-(ScrW-2));
    V[Act].Col:=MaxL(0,V[Act].Col-(ScrW-2));
    EnsureVisible;
   End;
   kCtPgDn:Begin
    V[Act].Left:=MinL(MaxLineLen-(ScrW-3),V[Act].Left+(ScrW-2));
    V[Act].Col:=MinL(MaxLineLen,V[Act].Col+(ScrW-2));
    EnsureVisible;
   End;
   kIns:Begin
    If KShift Then BlkPaste Else InsMode:=Not InsMode;
    EnsureVisible;
   End;
   kCtIns:DoCopy;
   kDel:Begin
    If KShift Then DoCut Else
    If BlkOn Then BlkEdit(3,' ')Else DeleteLetter;
    EnsureVisible;
   End;
  End;
 End
  Else
 Begin
  Case EvCh of
   8:If BlkOn Then BlkEdit(2,' ')Else BackSpaceLetter;
   9:Begin
    { Tab sur une selection de plusieurs lignes : indenter }
    BlkEnd;
    If HasSel and(SelL<>V[Act].Line)Then DoCommand(700)Else KbdTab;
   End;
   13:Begin BlkEnd;KbdEnter;End;
   27:If BlkOn Then BlkEnd Else If HasSel Then SelOn:=False Else DoCommand(108);
   1:SelectAll;                                 { Ctrl+A }
   3:DoCopy;                                    { Ctrl+C }
   4:DoCommand(900);                            { Ctrl+D : dupliquer }
   10:If EvSc=$24 Then DoCommand(904);          { Ctrl+J : joindre }
   17:DoCommand(1100);                          { Ctrl+Q : commentaire }
   21:If KShift Then DoCommand(800)Else DoCommand(801); { Ctrl+(Maj+)U }
   22:BlkPaste;                                 { Ctrl+V }
   24:DoCut;                                    { Ctrl+X }
   25:Begin BlkEnd;DeleteLine;End;              { Ctrl+Y }
   26:DoUndo;                                   { Ctrl+Z }
   Else If EvCh>=32 Then Begin
    If BlkOn Then BlkEdit(1,Chr(EvCh))Else InsertLetter(Chr(EvCh));
   End;
  End;
  EnsureVisible;
 End;
End;

{ position d'une cellule de l'ecran dans le texte : rend la vue ou -1 }
Function PaneAt(X,Y:LongInt):LongInt;
Var
 N:LongInt;
Begin
 PaneAt:=-1;
 If(X<1)or(X>ScrW-2)Then Exit;
 For N:=0 to 1 do If(N=0)or Split Then Begin
  If(Y>=V[N].Y0)and(Y<V[N].Y0+V[N].H)Then PaneAt:=N;
 End;
End;

{ barre verticale de la vue N : action de la partie P (1 fleche du haut,
  2 piste au-dessus du curseur, 4 au-dessous, 5 fleche du bas) }
Procedure VSbDo(N,P:LongInt);
Var
 H,OL:LongInt;
Begin
 H:=V[N].H;OL:=V[N].Line;
 Case P of
  1:If V[N].Top>0 Then Dec(V[N].Top);
  5:If V[N].Top<NLines-1 Then Inc(V[N].Top);
  2:Begin
   V[N].Top:=MaxL(0,V[N].Top-(H-1));
   V[N].Line:=MaxL(0,V[N].Line-(H-1));
  End;
  4:Begin
   If V[N].Top+(H-1)<NLines Then V[N].Top:=V[N].Top+(H-1);
   V[N].Line:=MinL(NLines-1,V[N].Line+(H-1));
  End;
 End;
 If V[N].Line<V[N].Top Then V[N].Line:=MinL(NLines-1,V[N].Top);
 If V[N].Line>=V[N].Top+H Then V[N].Line:=V[N].Top+H-1;
 { le curseur deplace par le defilement n'etend pas la selection }
 If(V[N].Line<>OL)and(N=Act)Then SelOn:=False;
End;

{ barre horizontale de la vue active : action de la partie P }
Procedure HSbDo(P:LongInt);
Var
 WT,OC:LongInt;
Begin
 WT:=ScrW-2;OC:=V[Act].Col;
 Case P of
  1:If V[Act].Left>0 Then Dec(V[Act].Left);
  5:If V[Act].Left<MaxLineLen-(WT-1)Then Inc(V[Act].Left);
  2:V[Act].Left:=MaxL(0,V[Act].Left-WT);
  4:V[Act].Left:=MaxL(0,MinL(MaxLineLen-(WT-1),V[Act].Left+WT));
 End;
 If V[Act].Col<V[Act].Left Then V[Act].Col:=V[Act].Left;
 If V[Act].Col>=V[Act].Left+WT Then V[Act].Col:=V[Act].Left+WT-1;
 If V[Act].Col<>OC Then SelOn:=False;
End;

Function VSbPartAt(N,X,Y:LongInt):LongInt;Begin
 VSbPartAt:=0;
 If(X<>ScrW-1)or(V[N].H<2)Then Exit;
 VSbPartAt:=SbPart(Y,V[N].Y0,V[N].Y0+V[N].H-1,V[N].Line,NLines-1);
End;

Function HSbPartAt(X,Y:LongInt):LongInt;Begin
 HSbPartAt:=0;
 If Y<>ScrH-2 Then Exit;
 HSbPartAt:=SbPart(X,1,ScrW-2,V[Act].Col,MaxLineLen);
End;

{ selection a la souris : le curseur suit le pointeur ; hors du texte,
  le texte defile d'une ligne ou d'une colonne (a chaque deplacement et,
  bouton tenu, toutes les 60 ms) }
Procedure MouseSelTo(X,Y:LongInt);
Var
 WT:LongInt;
Begin
 WT:=ScrW-2;
 If Y<V[Act].Y0 Then Begin
  If V[Act].Top>0 Then Dec(V[Act].Top);
  Y:=V[Act].Y0;
 End;
 If Y>=V[Act].Y0+V[Act].H Then Begin
  If V[Act].Top+V[Act].H<NLines Then Inc(V[Act].Top);
  Y:=V[Act].Y0+V[Act].H-1;
 End;
 If X<1 Then Begin
  If V[Act].Left>0 Then Dec(V[Act].Left);
  X:=1;
 End;
 If X>WT Then Begin
  If V[Act].Left<MaxLineLen-(WT-1)Then Inc(V[Act].Left);
  X:=WT;
 End;
 V[Act].Line:=MinL(NLines-1,V[Act].Top+Y-V[Act].Y0);
 V[Act].Col:=MaxL(0,MinL(MaxLineLen,V[Act].Left+X-1));
 EnsureVisible;
End;

{ separation des deux vues glissee sur la ligne Y }
Procedure SplitTo(Y:LongInt);
Var
 H,K:LongInt;
Begin
 H:=Y-V[0].Y0;
 If H<1 Then H:=1;
 If H>TxtRows-2 Then H:=TxtRows-2;
 If H=V[0].H Then Exit;
 V[0].H:=H;
 V[1].Y0:=V[0].Y0+V[0].H+1;
 V[1].H:=TxtRows-V[0].H-1;
 K:=Act;
 Act:=0;EnsureVisible;Act:=1;EnsureVisible;
 Act:=K;
End;

Procedure HandleMouse;
Var
 N,P,X0,WM,WT:LongInt;
Begin
 WT:=ScrW-2;
 If EvMk in[4,5]Then Begin
  { molette : la vue sous le pointeur defile de trois lignes }
  N:=PaneAt(EvMx,EvMy);
  If(N<0)and(EvMx=ScrW-1)Then Begin
   N:=Act;
   If Split and(EvMy>=V[1].Y0)Then N:=1 Else If Split Then N:=0;
  End;
  If N<0 Then N:=Act;
  X0:=V[N].Line;
  If EvMk=4 Then V[N].Top:=MaxL(0,V[N].Top-3)
            Else V[N].Top:=MaxL(0,MinL(NLines-1,V[N].Top+3));
  If V[N].Line<V[N].Top Then V[N].Line:=MinL(NLines-1,V[N].Top);
  If V[N].Line>=V[N].Top+V[N].H Then V[N].Line:=V[N].Top+V[N].H-1;
  If(V[N].Line<>X0)and(N=Act)Then SelOn:=False;
  Exit;
 End;
 If EvMk in[1,6]Then Begin
  SbDrag:=0;SbHeld:=0;MouseSel:=False;
  { barre de menus }
  If EvMy=0 Then Begin
   N:=MenuAtX(EvMx);
   If N>0 Then DoCommand(RunMenu(N,True));
   Exit;
  End;
  { ligne d'etat : F1=Aide ouvre l'aide, Mode : change de mode }
  If EvMy=ScrH-1 Then Begin
   If StatusMsg<>''Then Exit;
   If(EvMx>=1)and(EvMx<1+Length(T('F1=Aide','F1=Help')))Then DoHelp Else
   If(EvMx>=17)and(EvMx<38)Then InsMode:=Not InsMode;
   Exit;
  End;
  { barre de defilement horizontale }
  P:=HSbPartAt(EvMx,EvMy);
  If P>0 Then Begin
   SelOn:=False;
   If P=3 Then SbDrag:=2 Else Begin
    HSbDo(P);SbDrag:=4;SbHeld:=P;
   End;
   EnsureVisible;
   Exit;
  End;
  { separation des deux vues (ligne de titre de la vue du bas) }
  If Split and(EvMy=V[1].Y0-1)Then Begin
   SbDrag:=5;
   Exit;
  End;
  { barres de defilement verticales }
  For N:=0 to 1 do If(N=0)or Split Then Begin
   P:=VSbPartAt(N,EvMx,EvMy);
   If P>0 Then Begin
    If N<>Act Then Begin
     Act:=N;
    End;
    SelOn:=False;
    If P=3 Then SbDrag:=1 Else Begin
     VSbDo(Act,P);SbDrag:=3;SbHeld:=P;
    End;
    EnsureVisible;
    Exit;
   End;
  End;
  { le texte : clic = curseur, double clic = mot, Maj+clic = etendre la
    selection, glisser = selectionner }
  N:=PaneAt(EvMx,EvMy);
  If N<0 Then Exit;
  If N<>Act Then Begin
   Act:=N;SelOn:=False;
  End;
  BlkEnd;
  { Alt+clic, Alt+glisser : selection en bloc (demande 280) }
  If(EvMk=1)and((EvSt and 8)<>0)Then Begin
   V[Act].Line:=MinL(NLines-1,V[Act].Top+EvMy-V[Act].Y0);
   V[Act].Col:=MinL(MaxLineLen,V[Act].Left+EvMx-1);
   SelOn:=False;
   BlkStart;
   MouseBlk:=True;
   EnsureVisible;
   Exit;
  End;
  If(EvMk=1)and((EvSt and 3)<>0)Then Begin
   If Not SelOn Then Begin
    SelOn:=True;SelL:=V[Act].Line;SelC:=V[Act].Col;
   End;
   V[Act].Line:=MinL(NLines-1,V[Act].Top+EvMy-V[Act].Y0);
   V[Act].Col:=MinL(MaxLineLen,V[Act].Left+EvMx-1);
   MouseSel:=True;
   EnsureVisible;
   Exit;
  End;
  V[Act].Line:=MinL(NLines-1,V[Act].Top+EvMy-V[Act].Y0);
  V[Act].Col:=MinL(MaxLineLen,V[Act].Left+EvMx-1);
  SelOn:=False;
  If EvMk=6 Then SelectWord
   Else
  Begin
   SelOn:=True;SelL:=V[Act].Line;SelC:=V[Act].Col;
   MouseSel:=True;
  End;
  EnsureVisible;
 End
  Else
 If EvMk in[2,7]Then Begin
  Case SbDrag of
   1:If EvMk=2 Then Begin
    V[Act].Line:=SbValue(EvMy,V[Act].Y0,V[Act].Y0+V[Act].H-1,NLines-1);
    EnsureVisible;
   End;
   2:If EvMk=2 Then Begin
    V[Act].Col:=SbValue(EvMx,1,ScrW-2,MaxLineLen);
    EnsureVisible;
   End;
   3:If(EvMk=7)and(VSbPartAt(Act,EvMx,EvMy)=SbHeld)Then Begin
    VSbDo(Act,SbHeld);EnsureVisible;
   End;
   4:If(EvMk=7)and(HSbPartAt(EvMx,EvMy)=SbHeld)Then Begin
    HSbDo(SbHeld);EnsureVisible;
   End;
   5:SplitTo(EvMy);
   Else If MouseBlk and BlkOn Then Begin
    X0:=EvMx;WM:=EvMy;
    If(EvMk=2)or(WM<V[Act].Y0)or(WM>=V[Act].Y0+V[Act].H)or(X0<1)or(X0>WT)Then Begin
     MouseSelTo(X0,WM);
     BkL2:=V[Act].Line;BkC2:=V[Act].Col;
     SelOn:=False;
    End;
   End
    Else
   If MouseSel Then Begin
    { au repos dans le texte, la repetition ne change rien }
    X0:=EvMx;WM:=EvMy;
    If(EvMk=2)or(WM<V[Act].Y0)or(WM>=V[Act].Y0+V[Act].H)or(X0<1)or(X0>WT)Then MouseSelTo(X0,WM);
   End;
  End;
 End
  Else
 If EvMk=3 Then Begin
  { simple clic : pas de selection vide (Echap quitte aussitot) }
  If MouseSel and Not HasSel Then SelOn:=False;
  MouseSel:=False;SbDrag:=0;SbHeld:=0;MouseBlk:=False;
 End;
End;

Procedure RunEditor;Begin
 Terminated:=False;
 Repeat
  ShowEditor;
  WaitEvent;
  { une copie pour Annuler par commande au plus (Snap) }
  CmdSnapped:=False;
  { la frappe groupee (SnapType) s'arrete a toute autre touche ou clic }
  If Not((EvType=1)and((EvCh>=32)or(EvCh=8)or((EvCh=0)and(EvSc in[kDel,kCheck]))))Then UTyping:=False;
  If EvType=1 Then HandleKey Else
  If EvType=2 Then HandleMouse;
  If TestMode and(TQHead=TQTail)Then Terminated:=True;
 Until Terminated;
End;

Procedure InitScreen;
Var
 Mode:Array[0..17]of Word;
 St:Array[0..2]of Word;
Begin
 ScrW:=80;ScrH:=25;
 FillChar(Mode,SizeOf(Mode),0);
 Mode[0]:=12;
 If VioGetMode(LongInt(@Mode),0)=0 Then Begin
  If(Mode[2]>=80)and(Mode[2]<=MaxCols)Then ScrW:=Mode[2];
  If(Mode[3]>=25)and(Mode[3]<=MaxRows)Then ScrH:=Mode[3];
 End;
 { lignes 3 a 24 (80 x 25) : le texte, puis la barre de defilement
   horizontale, comme l'editeur de MS-DOS }
 TxtRows:=ScrH-4;
 { fond intense au lieu du clignotement (VIOINTENSITY) }
 St[0]:=6;St[1]:=2;St[2]:=1;
 VioSetState(LongInt(@St),0);
 FillChar(Shown,SizeOf(Shown),$FF);
 SaveDepth:=0;
 ShCurKind:=-1;ShCurX:=-1;ShCurY:=-1;
End;

Procedure DoneEditor;
Var
 St:Array[0..2]of Word;
Begin
 MouseDone;
 Box(0,0,ScrW-1,ScrH-1,$07);
 CurOn:=True;CurX:=0;CurY:=0;InsMode:=True;
 Flush;
 VioSetCurPos(0,0,0);
 St[0]:=6;St[1]:=2;St[2]:=0;
 VioSetState(LongInt(@St),0);
 DocClear;
End;

Var
 Ok:Boolean;
 P:String;

BEGIN
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English Else
  If StrToUpper(Copy(TmpLanguage,1,2))='GR'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='DE'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='IT'Then Language:=_Italian Else
  If StrToUpper(Copy(TmpLanguage,1,2))='SP'Then Language:=_Spain;
 End;
 If(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')Then Begin
  Case Language of
   _Germany:Begin
    WriteLn('Startet den MS-DOS-Editor, der ASCII-Dateien erzeugt und ver'#132'ndert.');
    WriteLn;
    WriteLn('EDIT [/ASCII128] [[Laufwerk:][Pfad]Dateiname]');
   End;
   _English:Begin
    WriteLn('EDIT : Starts the editor, which creates and changes ASCII text files.');
    WriteLn;
    WriteLn('Syntax : EDIT [/ASCII128] [[drive:][path]filename]');
    WriteLn;
    WriteLn('  /ASCII128  frames drawn with - | + characters');
    WriteLn('  /TEST      automatic tests (results on the COM1 serial port)');
    WriteLn('  /BENCH     performance measurement (results on COM1)');
    WriteLn;
    WriteLn('Full screen session or OS/2 window. Alt or F10: menus; F1: keys.');
    WriteLn('Standard input redirected (HISTORY | EDIT): its text in an untitled document.');
   End;
   Else Begin
    WriteLn('EDIT : Cette commande permet d'''#130'diter un fichier texte ASCII.');
    WriteLn;
    WriteLn('Syntaxe : EDIT [/ASCII128] [[unit'#130':][chemin]nomdufichier]');
    WriteLn;
    WriteLn('  /ASCII128  cadres dessin'#130's avec les caract'#138'res - | +');
    WriteLn('  /TEST      essais automatiques (r'#130'sultats sur le port s'#130'rie COM1)');
    WriteLn('  /BENCH     mesure des performances (r'#130'sultats sur COM1)');
    WriteLn;
    WriteLn('Session plein '#130'cran ou fen'#136'tre OS/2. Alt ou F10 : menus ; F1 : touches.');
    WriteLn('Un fichier qui n''existe pas est cr'#130#130' '#133' la premi'#138're sauvegarde.');
    WriteLn('Entr'#130'e standard redirig'#130'e (HISTORY | EDIT) : son texte dans un document sans nom.');
   End;
  End;
 End
  Else
 Begin
  { cadres en caracteres semi-graphiques (page de codes 437 ou 850) ;
    /ASCII128 pour des cadres en - | + }
  ShowASCII128:=False;
  TestMode:=False;BenchMode:=False;
  Modified:=False;
  InsMode:=True;
  AutoIndent:=True;
  UnixEOL:=False;
  TabSize:=8;
  TxtAttr:=$07;
  FindStr:='';ReplStr:='';MatchCase:=False;WholeWord:=False;
  DlgForceY:=-1;StatusMsg:='';
  MouOk:=False;MouTried:=False;MouBtn:=False;MouseSel:=False;LastClkT:=-10000;
  RepT:=0;Hcon:=0;HconT:=0;ConAtt:=False;MySes:=KSesCtl(1,0,0);
  SbDrag:=0;SbHeld:=0;BtnDown:=-1;ListDrag:=-1;ListHeld:=0;HelpTopLast:=-1;
  PQHead:=0;PQTail:=0;TClock:=100000;TFront:=False;
  AltWasDown:=False;AltArmed:=False;
  WantHover:=False;HovX:=-1;HovY:=-1;
  BlkOn:=False;MouseBlk:=False;BlkClipN:=-1;BlkClipH:=0;
  UOk:=False;UTyping:=False;CmdSnapped:=False;USave:=Nil;USaveN:=0;
  CaseInit;
  For I:=0 to 255 do UpTab[I]:=UpC(Chr(I));
  TQHead:=0;TQTail:=0;TestOk:=0;TestFail:=0;
  FileName:='';
  For I:=1 to ParamCount do Begin
   P:=ParamStr(I);
   If StrToUpper(P)='/ASCII128'Then ShowASCII128:=True Else
   If StrToUpper(P)='/TEST'Then TestMode:=True Else
   If StrToUpper(P)='/BENCH'Then BenchMode:=True
                         Else FileName:=P;
  End;
  DocInit;
  InitScreen;
  ResetViews;
  If BenchMode Then Begin
   BenchRun;
   DoneEditor;
   Halt(0);
  End;
  If TestMode Then Begin
   FileName:='';
   TestRun;
  End
   Else
  If(FileName='')and((KTaskCtl(133,0,0,0)and 1)<>0)Then Begin
   { HISTORY | EDIT, DIR | EDIT, TYPE F | EDIT (demande 293) : le texte
     de l'entree standard dans un document sans nom ; le clavier et la
     souris restent ceux de la console }
   LoadText('',Ok);
   FileName:='';Modified:=False;
   ResetViews;
  End
   Else
  If FileName<>''Then Begin
   If FileExists(FileName)Then LoadFile(FExpand(FileName),Ok)
                          Else FileName:=FExpand(FileName);
  End;
  RunEditor;
  If TestMode Then TestDone;
  DoneEditor;
  If TestMode and(TestFail>0)Then Halt(1);
 End;
END.
