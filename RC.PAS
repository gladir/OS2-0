{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: RC - compilateur de ressources : un script .RC devient un
                fichier .RES d'OS/2 (Presentation Manager) ou de Windows
                (16 ou 32 bits) ; liaison d'un .RES a un .EXE d'OS2PC.
  @license: MIT
}

{ Origine
  -------
  Portage pour OS2-Zero de la commande RC.PAS du depot DEV-COOLS
  (https://github.com/gladir/DEV-COOLS), qui compilait les scripts de
  ressources de Windows en .RES 16 bits (Windows 3.x, Borland Pascal) ou
  32 bits (Windows NT et suivants). Le compilateur Windows d'origine est
  garde tel quel (memes options, memes .RES) ; le portage ajoute la
  cible OS/2, qui est aussi complete que la cible Windows.

  Adaptations pour OS2-Zero
  -------------------------
  - Compile par OS2PC (-COS2) et toujours par Free Pascal (-Mtp) pour
    des essais sous Linux ; DirectorySeparator est declare pour OS2PC.
  - MAX_RESOURCES passe de 4096 a 1024 : le programme (tables globales
    comprises) doit tenir dans la fenetre de 4 Mo d'un processus.
  - Preprocesseur branche (il etait ecrit mais jamais appele) :
    #include (pile de fichiers), #define, #undef, #if, #ifdef, #ifndef,
    #elif, #else, #endif, defined(), #pragma code_page, #error ; un
    symbole defini devient sa valeur (les numeros IDM_..., IDD_... ne
    valent plus 0). Les fichiers .H inclus ne comptent que par leurs
    directives, comme avec le RC de Microsoft. Les options -D / /d sont
    transmises au preprocesseur.
  - Suffixes L et U des nombres (0x8000L), "" dans une chaine, sequences
    \a \b \xHH \ooo.
  - Aide (/?) en francais ; message final des TODO retire ; un fichier
    source absent est signale avant le choix de la cible (code 2).
  - Corrige (cible Windows) : MENU, DIALOG, ACCELERATORS, STRINGTABLE et
    VERSIONINFO etaient ecrits sans en-tete de ressource (ou avec une
    taille nulle) : WinResBegin / WinResEnd l'ecrivent et y reportent la
    taille. Pas de bourrage d'alignement dans un .RES 16 bits. IDOK,
    IDCANCEL... (winuser.h) sont connus.
  - Corrige pour OS2PC : la variable Continue de NextToken etait lue par
    OS2PC comme l'instruction Continue (boucle sans fin des la premiere
    ligne) : elle s'appelle Again.

  Cible OS/2 ou Windows
  ---------------------
  /OS2, -OS2 ou -T:OS2 : .RES d'OS/2 ; /WIN, -WIN ou -T:WIN : .RES de
  Windows (-16 ou -32, 32 bits par defaut). Sans option, RC lit le
  script et compte les indices : DLGTEMPLATE, WINDOWTEMPLATE, SUBMENU,
  ACCELTABLE, RCINCLUDE, HELPTABLE, HELPSUBTABLE, ASSOCTABLE, CODEPAGE,
  DEFAULTICON, POINTER, PRESPARAMS, CTLDATA, ENTRYFIELD, les prefixes
  MIS_, MIA_, FCF_, FS_, PP_ et #include <os2.h> pour OS/2 ; POPUP,
  ACCELERATORS, VERSIONINFO, DIALOGEX, MENUEX, LANGUAGE, CAPTION, STYLE,
  EXSTYLE, CURSOR, EDITTEXT, WS_EX_, DS_, MF_ et #include <windows.h>
  (winres.h, afxres.h) pour Windows. OS/2 l'emporte s'il a plus de
  points ; a egalite (ou sans indice), Windows, comme avant le portage.

  Ressources d'OS/2
  -----------------
  ICON, POINTER, BITMAP, FONT, DEFAULTICON, MENU (SUBMENU, MENUITEM,
  MENUITEM SEPARATOR, styles MIS_* et attributs MIA_*), DLGTEMPLATE /
  WINDOWTEMPLATE (DIALOG, FRAME, WINDOW, CONTROL, PUSHBUTTON,
  DEFPUSHBUTTON, CHECKBOX, AUTOCHECKBOX, RADIOBUTTON, AUTORADIOBUTTON,
  ENTRYFIELD, EDITTEXT, LISTBOX, COMBOBOX, LTEXT, CTEXT, RTEXT,
  GROUPBOX, ICON, MLE, SPINBUTTON, SLIDER, VALUESET, NOTEBOOK,
  CONTAINER, avec PRESPARAMS et CTLDATA), STRINGTABLE, MESSAGETABLE,
  ACCELTABLE, RCDATA, RESOURCE, HELPTABLE, HELPSUBTABLE, DLGINCLUDE,
  RCINCLUDE, CODEPAGE ; les symboles d'OS/2 (WS_*, FS_*, FCF_*, BS_*,
  SS_*, DT_*, ES_*, LS_*, CBS_*, MLS_*, SPBS_*, SLS_*, CCS_*, BKS_*,
  VS_*, MIS_*, MIA_*, DID_*, WC_*, VK_*, AF_*, SC_*, PP_*, CLR_*, RT_*)
  sont connus sans os2.h. ASSOCTABLE est compile (demande 276, voir
  plus bas).
  Options du RC d'OS/2 : -r (compiler seulement), -i rep, -d sym, -x
  (ignorer INCLUDE). Le format des donnees est decrit plus bas, en tete
  de la partie OS/2.

  Liaison (OS/2)
  --------------
  RC fichier.RC prog.EXE compile puis lie ; RC fichier.RES prog.EXE lie
  seulement. Le .RES (d'OS/2, ou de Windows 32 bits, ressources
  numerotees) devient une section .rsrc du PE produit par OS2PC (une
  ancienne section .rsrc placee en dernier est remplacee ; si la table
  des sections est pleine, les en-tetes grandissent d'un alignement de
  fichier et les sections sont decalees dans le fichier) ; le noyau la
  charge avec l'image et DosGetResource / WinLoadMenu / WinLoadDlg /
  WinLoadString / WinLoadAccelTable / WinLoadPointer la trouvent.
  OS2-Zero (demande 276) : la liaison accepte aussi les executables LX
  (OS/2 2.x et Warp, ex. OS2PC -COS2LX), comme le RC d'IBM : RC ajoute
  un objet de ressources (drapeaux lisible + ressource, pages a la fin
  du fichier) et remplit la table des ressources de l'en-tete LX
  (type, numero, taille, objet, deplacement) ; les tables de l'en-tete
  sont recopiees, la table des pages de corrections est prolongee et
  les donnees qui suivent sont decalees. Relier un LX remplace l'objet
  de ressources mis par RC. Le noyau (partie 13c) lit cette table :
  DosGetResource, WinLoadMenu, WinDlgBox, WinLoadString, GpiLoadBitmap
  trouvent les ressources (essai : C:\RC\LXDEMO.EXE). Les NE d'OS/2 1.x
  ne sont pas pris en charge (message d'erreur).

  Preprocesseur (demande 276)
  ---------------------------
  #define NOM valeur (expression entiere ou chaine), macros a parametres
  #define F(a,b) corps (avec #a et a ## b), #undef, #ifdef, #ifndef,
  #if / #elif avec defined() et les macros, #else, #endif, #include
  "x.h" ; une macro est remplacee partout ou un identificateur peut
  paraitre (nombres, styles, textes, instructions entieres comme
  BOUTON("OK", 1, 10)). Les constantes d'OS/2 sont predefinies en cible
  OS/2, celles de Windows (IDOK, WS_*, DS_*, BS_*, VK_*...) en cible
  Windows. -D NOM=valeur (ou /D) definit une macro.

  BITMAP et FONT (demande 276)
  ----------------------------
  BITMAP : un BMP de Windows (1, 4, 8, 16, 24 ou 32 bits, RLE4, RLE8,
  BITFIELDS, de haut en bas) est converti au format d'OS/2 1.x
  (BITMAPFILEHEADER 'BM' + en-tete de 12 octets, table de couleurs RGB
  de 3 octets ; 16 et 32 bits deviennent 24 bits) ; un BMP d'OS/2 ('BM'
  a en-tete de 12 ou 64 octets, tableau 'BA', icones 'CI'/'IC',
  pointeurs 'PT'/'CP') passe tel quel. FONT : une police d'OS/2 (.FNT,
  signature FFFFFFFEh) passe telle quelle ; une police .FNT de Windows
  2.0 ou 3.0 (matricielle) est convertie au format d'OS/2 (signature
  "OS/2 FONT", FOCAMETRICS, FONTDEFINITIONHEADER, FONTCHARDEF de 6
  octets, images par colonnes de 8 pels, fin). RC ajoute le repertoire
  des polices (RT_FONTDIR 1) avec les mesures de chaque police.

  ASSOCTABLE (demande 276)
  ------------------------
  ASSOCTABLE id BEGIN "nom", "filtre", drapeaux [, icone] ... END :
  ressource de type 17 (RT_FKALONG, le numero que donne pmwin.h a
  RT_ASSOCTABLE dans OS2-Zero) : USHORT nombre d'entrees, puis pour
  chacune nom ASCIIZ, filtre ASCIIZ, USHORT drapeaux (EAF_DEFAULTOWNER
  1, EAF_UNCHANGEABLE 2, EAF_REUSEICON 4), USHORT taille de l'icone et
  les octets de l'icone (0 sans icone). /DUMP en liste les entrees.

  /DUMP fichier.RES
  -----------------
  Liste les ressources d'un .RES (OS/2, Windows 16 ou 32 bits) : type,
  numero, langue, drapeaux, taille et CRC-32 des donnees, puis le CRC-32
  du fichier entier (pour comparer deux .RES, ou ceux produits sous
  Linux et dans OS2-Zero). Code de retour 0 si la structure est valide,
  1 sinon, 2 si le fichier est introuvable. Demande 276 : pour un .RES
  d'OS/2, details des BITMAP (format, taille, bits par pel), FONT (nom,
  points, caracteres), FONTDIR et ASSOCTABLE (entrees).

  Limites
  -------
  La liaison accepte les PE et les LX (pas les NE d'OS/2 1.x) et les
  ressources numerotees ; un LX qui a un repertoire des modules ou des
  sommes de controle par page est refuse ou perd ces sommes (mises a 0).
  Les polices vectorielles et les .FON (polices dans un executable) de
  Windows sont refusees : seule une police .FNT matricielle est
  convertie. Le GPI d'OS2-Zero n'a que la police du systeme : une FONT
  liee se lit par DosGetResource (LXDEMO.PAS dessine ses caracteres).
  Le format de l'ASSOCTABLE est celui decrit plus haut (les outils
  d'IBM n'en publient pas le detail). }


(* ============================================================
  RC.PAS - Compilateur de ressources Windows (.RC -> .RES)
  Free Pascal (-Mtp)

  Supporte :
    - Generation de format RES 16 bits (Windows 3.x, Borland Pascal 7.x,
      Turbo Pascal pour Windows)
    - Generation de format RES 32 bits (Windows NT/9x+, MSVC, Delphi,
      Free Pascal/windres)

  Usage :
    RC fichier.rc [-o sortie.res] [-16|-32] [-I<chemin>] [-D<sym>] [-v] [-h]
    RC [options MSVC] fichier.rc

  Options principales :
    -o nom        : specifier le nom du fichier de sortie .RES
    -16           : generer en format 16 bits
    -32           : generer en format 32 bits (defaut)
    -I<chemin>    : ajouter un chemin de recherche pour les includes
    -D<sym>       : definir un symbole de preprocesseur
    -v            : mode verbeux (afficher details des ressources)
    -h            : afficher l aide

  Options supplementaires (compatibilite MSVC rc.exe) :
    /r            : emettre un fichier .RES (facultatif)
    /v            : mode verbeux
    /d<sym>       : definir un symbole
    /u<sym>       : supprimer la definition d un symbole
    /fo<fichier>  : renommer le fichier .RES
    /l<hex>       : ID de langue par defaut en hexadecimal
    /x            : ignorer la variable d environnement INCLUDE
    /c<cp>        : page de codes pour la conversion NLS
    /w            : avertir en cas de page de codes invalide
    /y            : ne pas avertir en cas d ID de controle dupliques
    /n            : ajouter des valeurs nulles aux chaines
    /fm<fichier>  : nom du fichier DLL de ressources localisables
    /j<types>     : types de ressources localisables
    /k<types>     : types de ressources a conserver
    /q<fichier>   : fichier de configuration RC
    /g<hex>       : ID de langue de repli
    /g1           : fichier MUI de version uniquement
    /g2<version>  : version personnalisee pour la somme de controle MUI

  Voir DOC/RES_FORMAT.txt pour la description complete du format .RES.

  TODO 01 - INFRASTRUCTURE, OPTIONS ET CONSTANTES [IMPLEMENTE]
            RC_VERSION ('1.0') et RC_DATE ('2026-03-30')
            {$A-} pour desactiver l alignement automatique des records
            TOptions : SrcFile (String), OutFile (String),
              Output16 (Boolean), Output32 (Boolean),
              Verbose (Boolean), IncludePaths (Array[1..16] Of String),
              IncludeCount (Integer), Defines (Array[1..64] Of String),
              DefineCount (Integer),
              EmitRes (Boolean), Undefines (Array), UndefineCount (Integer),
              ResFileName (String), DefaultLangId (Word), IgnoreInclude (Boolean),
              CodePage (Word), WarnCodePage (Boolean), NoWarnDupCtrl (Boolean),
              NullStrings (Boolean), MUIFileName (String), LocalTypes (Array),
              LocalTypeCount (Integer), KeepTypes (Array), KeepTypeCount (Integer),
              ConfigFile (String), FallbackLangId (Word), MUIVersionOnly (Boolean),
              MUICustomVersion (String)
            Constantes de codes de retour : EXIT_OK = 0, EXIT_ERROR = 1,
              EXIT_USAGE = 2
            Constantes de format : FMT_RES16 = 1, FMT_RES32 = 2
            Constantes de tailles internes : MAX_RESOURCES = 4096,
              MAX_STRINGS = 4096, MAX_ACCEL = 256,
              MAX_MENU_ITEMS = 512, MAX_DIALOG_CTRL = 256,
              MAX_TOKENS = 8192, MAX_INCLUDES = 64
            Procedure FatalError(Msg: String) : afficher l erreur et
              appeler Halt(EXIT_ERROR)
            Procedure ParseCommandLine(Var Opts: TOptions) :
              analyser ParamStr(1..ParamCount), detecter les options
              -o / -16 / -32 / -I / -D / -v / -h / --help, valider que
              SrcFile est fourni et se termine par .rc ou .RC
              Options MSVC (compatibilite rc.exe) :
              /r /v /d /u /fo /l /x /c /w /y /n /fm /j /k /q /g /g1 /g2
            Procedure ShowHelp : afficher la syntaxe, les options et
              la version, puis quitter avec EXIT_OK
            Afficher la banniere de version au demarrage

  TODO 02 - FONCTIONS UTILITAIRES [IMPLEMENTE]
            Function HexByte(B: Byte): String
              retourne la representation hexadecimale sur 2 chiffres
            Function HexWord(W: Word): String
              retourne la representation hexadecimale sur 4 chiffres
            Function HexDWord(D: LongInt): String
              retourne la representation hexadecimale sur 8 chiffres
            Function IntToStr(N: LongInt): String
              convertit un entier en chaine decimale
            Function StrToInt(Const S: String): LongInt
              convertit une chaine decimale ou hexadecimale en entier
              supporter les formats : 123, 0x7B, 7Bh, 0x7B
            Function UpCaseStr(Const S: String): String
              convertir une chaine en majuscules
            Function Trim(Const S: String): String
              supprimer les espaces de debut et de fin
            Function FileExists(Const FName: String): Boolean
              verifier l existence d un fichier
            Function ChangeFileExt(Const FName, NewExt: String): String
              remplacer l extension d un nom de fichier
            Function ExtractFileName(Const FName: String): String
              extraire le nom du fichier sans le chemin
            Function ExtractFilePath(Const FName: String): String
              extraire le chemin du fichier sans le nom
            Function CharToWChar(C: Char): Word
              convertir un Char Latin-1 en WCHAR Unicode
            Function StrToUniStr(Const S: String): Array Of Word
              convertir une String Pascal en tableau de WCHAR

  TODO 03 - LEXER RC (TOKENISATION) [IMPLEMENTE]
            Type TTokenKind : enumeration des types de tokens
              TK_EOF, TK_IDENT, TK_NUMBER, TK_STRING, TK_CHAR,
              TK_COMMA, TK_LPAREN, TK_RPAREN, TK_LBRACE, TK_RBRACE,
              TK_PIPE, TK_PLUS, TK_MINUS, TK_NOT, TK_COLON,
              TK_BEGIN, TK_END, TK_PREPROCESSOR, TK_COMMENT,
              TK_NEWLINE
            Type TToken : record
              Kind   : TTokenKind
              Value  : String     (contenu textuel du token)
              IntVal : LongInt    (valeur numerique si TK_NUMBER)
              Line   : Integer    (numero de ligne pour les erreurs)
              Col    : Integer    (colonne pour les erreurs)
            End
            Variables globales :
              SrcFile    : Text       (fichier source ouvert)
              SrcLine    : Integer    (numero de ligne courant)
              SrcCol     : Integer    (colonne courante)
              SrcChar    : Char       (caractere courant)
              CurrToken  : TToken     (token courant)
              PeekToken  : TToken     (token en avance si peek actif)
              HasPeek    : Boolean    (True si PeekToken est valide)
            Procedure OpenSourceFile(Const FName: String)
              ouvrir le fichier .RC en mode texte ({$I-}/{$I+}),
              initialiser SrcLine := 1, SrcCol := 0, lire le premier char
            Procedure CloseSourceFile
              fermer le fichier SrcFile
            Function ReadChar: Char
              lire le prochain caractere, mettre a jour SrcCol et SrcLine
            Function PeekChar: Char
              retourner le prochain caractere sans l avancer
            Procedure SkipWhitespace
              sauter les espaces, tabulations et retours chariot
            Procedure SkipLineComment
              sauter les commentaires // jusqu a fin de ligne
            Procedure SkipBlockComment
              sauter les commentaires /* ... */
            Function LexNumber: TToken
              lire un nombre decimal ou hexadecimal (0x...)
            Function LexString: TToken
              lire une chaine entre guillemets doubles "..."
              gerer les sequences d echappement \n \t \\ \"
            Function LexIdent: TToken
              lire un identifiant ou mot-cle (lettres, chiffres, _)
            Function NextToken: TToken
              retourner le prochain token, stocker dans CurrToken
            Function PeekTokenFn: TToken
              retourner le prochain token sans avancer

  TODO 04 - PARSER RC (ANALYSE SYNTAXIQUE) [IMPLEMENTE]
            Type TStatementKind : enumeration des types de declarations
              ST_INCLUDE, ST_DEFINE, ST_UNDEF, ST_IFDEF, ST_IFNDEF,
              ST_ELSE, ST_ENDIF, ST_PRAGMA, ST_LANGUAGE,
              ST_STRINGTABLE, ST_ACCELERATORS, ST_MENU, ST_MENUEX,
              ST_DIALOG, ST_DIALOGEX, ST_VERSIONINFO,
              ST_ICON, ST_CURSOR, ST_BITMAP, ST_FONT, ST_RCDATA,
              ST_MESSAGETABLE, ST_MANIFEST, ST_HTML,
              ST_USER_TYPE
            Function ExpectToken(Kind: TTokenKind): TToken
              lire le token suivant et verifier qu il est du bon type,
              sinon lever une erreur de syntaxe
            Function ExpectIdent: String
              lire et retourner la valeur d un identifiant attendu
            Function ExpectNumber: LongInt
              lire et retourner un nombre attendu
            Function ExpectString: String
              lire et retourner une chaine attendue
            Function ParseExpression: LongInt
              parser une expression arithmetique simple :
              nombre | ident | expr + expr | expr | expr | expr - expr
              | NOT expr | (expr)
            Function ParseResourceId: TResourceId
              lire un identifiant de ressource (nombre ou chaine)
            Procedure ParseStatement
              lire et dispatcher vers le bon parseur selon le token courant
            Procedure ParseFile
              boucle principale : appeler ParseStatement jusqu a EOF
            Function IsRCKeyword(Const Ident: String): Boolean
              verifier si l identifiant est un mot-cle RC :
              ACCELERATORS, BEGIN, BITMAP, CURSOR, DIALOG, DIALOGEX,
              END, ICON, LANGUAGE, MENU, MENUEX, POPUP, RCDATA,
              STRINGTABLE, VERSIONINFO, etc.

  TODO 05 - ECRITURE BINAIRE DU FICHIER .RES [IMPLEMENTE]
            Variables globales : ResFile (File Of Byte),
              ResFileName (String), ResFileSize (LongInt),
              ResFilePos (LongInt)
            Procedure CreateResFile(Const FName: String)
              creer le fichier binaire en ecriture ({$I-}/{$I+}),
              gerer l erreur si le fichier ne peut etre cree,
              initialiser ResFilePos := 0
            Procedure CloseResFile
              fermer le fichier ResFile
            Procedure WriteByte(B: Byte)
              ecrire un octet dans ResFile, incrementer ResFilePos
            Procedure WriteWord(W: Word)
              ecrire 2 octets little-endian (Lo puis Hi)
            Procedure WriteDWord(D: LongInt)
              ecrire 4 octets little-endian
            Procedure WriteWChar(W: Word)
              ecrire un WCHAR (2 octets little-endian = WriteWord)
            Procedure WriteBytes(Const Buf: Array Of Byte; Count: LongInt)
              ecrire un tableau d octets
            Procedure WriteString(Const S: String)
              ecrire une chaine Pascal (1 octet longueur + chars)
            Procedure WriteUnicodeString(Const S: String)
              ecrire une chaine Unicode UTF-16LE terminee par $0000
            Procedure PadToAlignment(Align: Byte)
              ecrire des octets $00 jusqu a ce que ResFilePos soit
              multiple de Align (2 pour 16 bits, 4 pour 32 bits)
            Function GetResPos: LongInt
              retourner ResFilePos courant
            Procedure SeekResPos(Pos: LongInt)
              se deplacer a la position Pos dans le fichier

  TODO 06 - GENERATION EN-TETE RES 16/32 BITS [IMPLEMENTE]
            Procedure WriteNullHeader32
              ecrire la ressource nulle de 32 octets au debut du fichier
              32 bits : DataSize=0, HeaderSize=32, Type=$FFFF,
              Name=$FFFF, DataVersion=0, MemFlags=0, LangId=0,
              Version=0, Characteristics=0
            Procedure WriteResHeader16(TypeId, NameId: Word;
              DataSize, Attribs: Word)
              ecrire l en-tete 16 bits : TypeId avec bit $8000,
              NameId avec bit $8000, DataSize (DWORD), Attribs (WORD),
              Reserved (WORD = 0)
            Procedure WriteResHeader16Str(Const TypeName, ResName: String;
              DataSize, Attribs: Word)
              variante avec noms en chaines Pascal
            Procedure WriteResHeader32(TypeIsId: Boolean; TypeId: Word;
              Const TypeName: String; NameIsId: Boolean; NameId: Word;
              Const ResName: String; DataSize: LongInt; MemFlags: Word;
              LangId: Word)
              ecrire l en-tete 32 bits complet : DataSize, HeaderSize,
              Type (FFFF+ID ou Unicode), Name (FFFF+ID ou Unicode),
              alignement, DataVersion, MemFlags, LangId, Version,
              Characteristics
            Function CalculateHeaderSize32(TypeIsId: Boolean;
              Const TypeName: String; NameIsId: Boolean;
              Const ResName: String): LongInt
              calculer la taille de l en-tete 32 bits variable
            Procedure WriteEndMarker16
              ecrire le marqueur de fin 16 bits : WORD $0000

  TODO 07 - TABLE DES TYPES DE RESSOURCES [RT_*] [IMPLEMENTE]
            Constantes des types standards :
              RT_CURSOR = 1, RT_BITMAP = 2, RT_ICON = 3,
              RT_MENU = 4, RT_DIALOG = 5, RT_STRING = 6,
              RT_FONTDIR = 7, RT_FONT = 8, RT_ACCELERATOR = 9,
              RT_RCDATA = 10, RT_MESSAGETABLE = 11,
              RT_GROUP_CURSOR = 12, RT_GROUP_ICON = 14,
              RT_VERSION = 16, RT_DLGINCLUDE = 17,
              RT_PLUGPLAY = 19, RT_VXD = 20,
              RT_ANICURSOR = 21, RT_ANIICON = 22,
              RT_HTML = 23, RT_MANIFEST = 24,
              RT_TOOLBAR = 241
            Function ResourceTypeFromKeyword(Const Kw: String): Word
              retourner le type numerique correspondant au mot-cle :
              'CURSOR' -> 1, 'BITMAP' -> 2, 'ICON' -> 3,
              'MENU' -> 4, 'DIALOG' -> 5, 'STRINGTABLE' -> 6,
              'ACCELERATORS' -> 9, 'RCDATA' -> 10, 'MESSAGETABLE' -> 11,
              'VERSIONINFO' -> 16, 'MANIFEST' -> 24, 'HTML' -> 23
              retourner 0 si inconnu (type utilisateur)
            Function ResourceTypeName(TypeId: Word): String
              retourner le nom symbolique RT_xxx correspondant

  TODO 08 - TRAITEMENT DE LANGUAGE ID [IMPLEMENTE]
            Variables globales :
              CurrentLangId : Word (langue courante, defaut = $0000)
            Constantes de langues courantes :
              LANG_NEUTRAL = $0000, LANG_ENGLISH_US = $0409,
              LANG_ENGLISH_UK = $0809, LANG_FRENCH = $040C,
              LANG_FRENCH_CANADA = $0C0C, LANG_GERMAN = $0407,
              LANG_ITALIAN = $0410, LANG_SPANISH = $0C0A,
              LANG_PORTUGUESE_BR = $0416, LANG_RUSSIAN = $0419,
              LANG_JAPANESE = $0411, LANG_CHINESE_SIMPL = $0804
            Function MakeLangId(Primary, Sub: Word): Word
              combiner PRIMARYLANGID et SUBLANGID en un LANGID complet
              formule : (Sub shl 10) or Primary
            Function PrimaryLangIdFromName(Const Name: String): Word
              retourner LANG_xxx depuis le nom :
              'ENGLISH' -> $09, 'FRENCH' -> $0C, 'GERMAN' -> $07, etc.
            Function SubLangIdFromName(Const Name: String): Word
              retourner SUBLANG_xxx depuis le nom :
              'DEFAULT' -> 1, 'NEUTRAL' -> 0, 'ENGLISH_US' -> 1,
              'FRENCH' -> 1, 'FRENCH_CANADIAN' -> 3, etc.
            Procedure ParseLanguageDirective
              lire LANGUAGE LANG_xxx, SUBLANG_xxx et mettre a jour
              CurrentLangId := MakeLangId(primary, sub)

  TODO 09 - TRAITEMENT DES FLAGS MEMOIRE [IMPLEMENTE]
            Variables globales :
              DefaultMemFlags : Word (flags par defaut pour les ressources)
            Constantes de flags memoire :
              MF_MOVEABLE = $0010, MF_PURE = $0020, MF_PRELOAD = $0040,
              MF_DISCARDABLE = $1000, MF_FIXED = $0000
            Function MemFlagFromName(Const Name: String): Word
              retourner le flag correspondant au mot-cle :
              'MOVEABLE' -> $0010, 'PURE' -> $0020, 'PRELOAD' -> $0040,
              'DISCARDABLE' -> $1000, 'FIXED' -> $0000,
              'LOADONCALL' -> $0000, 'SHARED' -> $0030
            Function ParseMemoryOptions: Word
              lire les options de memoire optionnelles apres une declaration
              de ressource : MOVEABLE, DISCARDABLE, PRELOAD, etc.
              retourner la combinaison des flags, ou DefaultMemFlags
              si aucune option specifiee

  TODO 10 - TABLE DES RESSOURCES (COLLECTE) [IMPLEMENTE]
            Type TResourceEntry : record
              TypeIsId   : Boolean   (True si type numerique)
              TypeId     : Word      (identifiant de type)
              TypeName   : String    (nom de type si Non TypeIsId)
              NameIsId   : Boolean   (True si nom numerique)
              NameId     : Word      (identifiant de nom)
              NameStr    : String    (nom si Non NameIsId)
              DataSize   : LongInt   (taille des donnees)
              DataOfs    : LongInt   (offset dans le fichier genere)
              MemFlags   : Word      (attributs memoire)
              LangId     : Word      (identifiant de langue)
            End
            Variables globales :
              Resources    : Array[1..MAX_RESOURCES] Of TResourceEntry
              ResCount     : Integer   (nombre de ressources compilees)
            Function AddResource(TypeIsId: Boolean; TypeId: Word;
              Const TypeName: String; NameIsId: Boolean; NameId: Word;
              Const ResName: String; MemFlags: Word; LangId: Word): Integer
              ajouter une nouvelle ressource a la table, retourner l index
            Procedure SetResourceDataOfs(Index: Integer; Ofs: LongInt)
              mettre a jour l offset des donnees pour une ressource
            Procedure SetResourceDataSize(Index: Integer; Size: LongInt)
              mettre a jour la taille des donnees pour une ressource

  TODO 11 - COMPILATION STRINGTABLE [IMPLEMENTE]
            Type TStringEntry : record
              StringId : Word   (identifiant de la chaine)
              Text     : String (texte de la chaine)
              LangId   : Word   (langue)
            End
            Variables globales :
              StringEntries : Array[1..MAX_STRINGS] Of TStringEntry
              StringCount   : Integer
            Procedure AddStringEntry
              ajoute une entree dans la table des chaines
            Procedure ParseStringTable
              lire le bloc STRINGTABLE ... BEGIN ... END :
              pour chaque ligne : lire ID, virgule, chaine entre ""
              ajouter dans StringEntries avec CurrentLangId
            Function FindStringBlock
              trouve si un bloc de 16 chaines contient au moins une chaine
            Function GetStringFromBlock
              retourne la chaine pour un slot dans un bloc
            Function GetMaxStringBlockId
              retourne le numero de bloc maximal utilise
            Procedure WriteStringTable
              grouper les StringEntries par bloc de 16 IDs consecutifs
              (bloc N contient les IDs (N-1)*16 a (N-1)*16+15)
              pour chaque bloc present :
              - ecrire l en-tete de ressource RT_STRING avec ID = N
              - pour chaque slot 0..15 : ecrire WORD longueur (en WCHARs)
                puis les WCHARs (0 si slot vide)
              aligner les donnees sur 4 octets

  TODO 12 - COMPILATION ACCELERATORS [IMPLEMENTE]
            Type TAccelEntry : record
              fVirt  : Word   (drapeaux de l accelerateur)
              Key    : Word   (code de touche ou ASCII)
              Cmd    : Word   (identifiant de commande)
            End
            Constantes fVirt :
              FVIRTKEY = $01, FNOINVERT = $02, FSHIFT = $04,
              FCONTROL = $08, FALT = $10, FLAST = $80
            Constantes de touches virtuelles :
              VK_BACK = $08, VK_TAB = $09, VK_RETURN = $0D,
              VK_ESCAPE = $1B, VK_SPACE = $20, VK_END = $23,
              VK_HOME = $24, VK_LEFT = $25, VK_UP = $26,
              VK_RIGHT = $27, VK_DOWN = $28, VK_INSERT = $2D,
              VK_DELETE = $2E, VK_F1..$7B = VK_F12
            Variables globales :
              AccelEntries : Array[1..MAX_ACCEL] Of TAccelEntry
              AccelCount   : Integer
            Function VKeyFromName(Const Name: String): Word
              retourne le code de touche virtuelle depuis le nom
            Function IsAccelOption(Const S: String): Boolean
              verifie si le token est une option d accelerateur
            Procedure ParseAccelerators(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word)
              lire le bloc ACCELERATORS ... BEGIN ... END :
              pour chaque ligne : lire touche, virgule, commande,
              options (VIRTKEY, SHIFT, CONTROL, ALT, NOINVERT)
              compiler en TAccelEntry
            Procedure WriteAccelerators(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word; LangId: Word)
              ecrire l en-tete de ressource RT_ACCELERATOR,
              puis pour chaque entree : WORD fVirt, WORD key, WORD cmd,
              WORD padding (bit $80 dans fVirt pour la derniere entree)

  TODO 13 - COMPILATION MENU [IMPLEMENTE]
            Type TMenuItem : record
              Flags    : Word    (fItemFlags)
              MenuID   : Word    (identifiant ou 0 si popup)
              Text     : String  (texte de l element)
              IsPopup  : Boolean (True si sous-menu)
              IsSep    : Boolean (True si separateur)
              Level    : Integer (niveau d imbrication)
            End
            Constantes fItemFlags :
              MF_GRAYED = $0001, MF_DISABLED = $0002,
              MF_CHECKED = $0010, MF_POPUP = $0010,
              MF_MENUBARBREAK = $0020, MF_MENUBREAK = $0040,
              MF_SEPARATOR = $0800, MF_END = $0080
            Variables globales :
              MenuItems : Array[1..MAX_MENU_ITEMS] Of TMenuItem
              MenuItemCount : Integer
            Procedure ParseMenu(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word)
              lire le bloc MENU ... BEGIN ... END :
              POPUP "text" ... BEGIN ... END pour les sous-menus
              MENUITEM "text", id [, options] pour les elements
              MENUITEM SEPARATOR pour les separateurs
            Procedure WriteMenu(Const Items: Array Of TMenuItem;
              Count: Integer; NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word; LangId: Word)
              ecrire l en-tete RT_MENU (WORD wVersion=0, WORD cbHeader=0),
              puis ecrire les elements recursivement :
              WORD fItemFlags, WORD menuId (si non popup),
              chaine Unicode terminee par $0000

  TODO 14 - COMPILATION DIALOG [IMPLEMENTE]
            Type TDialogTemplate : record
              Style    : LongInt  (styles de fenetre)
              ExStyle  : LongInt  (styles etendus)
              X, Y     : Word     (position)
              CX, CY   : Word     (dimensions)
              Menu     : String   (ressource menu ou vide)
              Class    : String   (classe de fenetre ou vide)
              Title    : String   (titre de la boite)
              Font     : String   (nom de police si DS_SETFONT)
              FontSize : Word     (taille de police si DS_SETFONT)
            End
            Type TDialogControl : record
              Style    : LongInt  (styles du controle)
              ExStyle  : LongInt  (styles etendus)
              X, Y     : Word     (position)
              CX, CY   : Word     (dimensions)
              Id       : Word     (identifiant de controle)
              Class    : String   (classe ou atom predefini)
              Text     : String   (texte ou ressource)
            End
            Constantes de classes predefinies :
              DC_BUTTON = $0080, DC_EDIT = $0081, DC_STATIC = $0082,
              DC_LISTBOX = $0083, DC_SCROLLBAR = $0084, DC_COMBOBOX = $0085
            Constantes DS_* :
              DS_SETFONT = $0040, DS_MODALFRAME = $0080,
              DS_CENTER = $0800, DS_SYSMODAL = $0002
            Procedure ParseDialog(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word; IsEx: Boolean)
              lire le bloc DIALOG/DIALOGEX x,y,cx,cy ... BEGIN ... END :
              STYLE style | style | ...
              EXSTYLE exstyle
              CAPTION "titre"
              FONT pointsize, "nom"
              CLASS "classe"
              MENU ressource
              controles : PUSHBUTTON, DEFPUSHBUTTON, CHECKBOX, RADIOBUTTON,
              GROUPBOX, LTEXT, RTEXT, CTEXT, EDITTEXT, COMBOBOX, LISTBOX,
              SCROLLBAR, ICON, CONTROL
            Procedure WriteDialog(Const Dlg: TDialogTemplate;
              Const Controls: Array Of TDialogControl; CtrlCount: Integer;
              NameIsId: Boolean; NameId: Word; Const NameStr: String;
              MemFlags: Word; LangId: Word)
              ecrire l en-tete RT_DIALOG (DLGTEMPLATE 32 bits) :
              style, exstyle, cdit, x, y, cx, cy,
              menu (IdOrName), class (IdOrName), title (Unicode),
              [pointsize, typeface si DS_SETFONT],
              puis pour chaque controle : aligner sur 4 octets,
              style, exstyle, x, y, cx, cy, id, class (IdOrName),
              title (IdOrName), extraCount=0

  TODO 15 - COMPILATION VERSIONINFO [IMPLEMENTE]
            Type TVersionInfo : record
              FileVersionMS, FileVersionLS : LongInt
              ProductVersionMS, ProductVersionLS : LongInt
              FileFlags, FileFlagsMask : LongInt
              FileOS, FileType, FileSubtype : LongInt
              StringValues : Array[1..64] Of record
                Key   : String
                Value : String
              End
              StringCount : Integer
              TranslationLang : Word
              TranslationCP   : Word
            End
            Constantes VFT_* :
              VFT_UNKNOWN = 0, VFT_APP = 1, VFT_DLL = 2,
              VFT_DRV = 3, VFT_FONT = 4, VFT_VXD = 5
            Constantes VOS_* :
              VOS_UNKNOWN = 0, VOS_NT_WINDOWS32 = $00040004
            Procedure ParseVersionInfo(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word)
              lire le bloc VERSIONINFO ... BEGIN ... END :
              FILEVERSION a,b,c,d
              PRODUCTVERSION a,b,c,d
              FILEFLAGSMASK hex
              FILEFLAGS hex
              FILEOS hex
              FILETYPE hex
              FILESUBTYPE hex
              blocs BLOCK "StringFileInfo" et "VarFileInfo"
              dans StringFileInfo : BLOCK "codepage" puis VALUE "key", "value"
            Procedure WriteVersionInfo(Const Info: TVersionInfo;
              NameIsId: Boolean; NameId: Word; Const NameStr: String;
              MemFlags: Word; LangId: Word)
              ecrire l en-tete RT_VERSION (VS_VERSIONINFO) :
              WORD wLength, WORD wValueLength=52, WORD wType=0,
              WCHAR[] szKey="VS_VERSION_INFO", alignement,
              VS_FIXEDFILEINFO (52 octets), blocs StringFileInfo et
              VarFileInfo recursivement avec alignement sur 4 octets

  TODO 16 - COMPILATION ICON/CURSOR [IMPLEMENTE]
            Type TIconDirEntry : record
              Width    : Byte   (largeur, 0 = 256)
              Height   : Byte   (hauteur, 0 = 256)
              ColorCount : Byte (nombre de couleurs, 0 si >= 256)
              Reserved : Byte   (= 0)
              Planes   : Word   (1 pour ICO; hotspot X pour CUR)
              BitCount : Word   (bits par pixel; hotspot Y pour CUR)
              BytesInRes : LongInt (taille des donnees DIB)
              ImageOffset : LongInt (offset dans le fichier .ico/.cur)
            End
            Procedure LoadIconFile(Const FileName: String;
              Var Entries: Array Of TIconDirEntry; Var EntryCount: Integer;
              Var Data: Array Of Pointer; Var DataSizes: Array Of LongInt)
              lire un fichier .ico : en-tete (6 octets), repertoire
              (EntryCount * 16 octets), puis les donnees DIB de chaque image
            Procedure LoadCursorFile(Const FileName: String;
              Var Entries: Array Of TIconDirEntry; Var EntryCount: Integer;
              Var Data: Array Of Pointer; Var DataSizes: Array Of LongInt)
              similaire a LoadIconFile pour les fichiers .cur
            Procedure WriteIcon(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; Const FileName: String;
              MemFlags: Word; LangId: Word)
              charger le fichier .ico, ecrire chaque image comme ressource
              RT_ICON individuelle (IDs generes automatiquement),
              puis ecrire une ressource RT_GROUP_ICON avec le repertoire
            Procedure WriteCursor(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; Const FileName: String;
              MemFlags: Word; LangId: Word)
              similaire a WriteIcon pour RT_CURSOR / RT_GROUP_CURSOR

  TODO 17 - COMPILATION BITMAP [IMPLEMENTE]
            Type TBitmapFileHeader : record
              bfType      : Word    (doit etre 'BM' = $4D42)
              bfSize      : LongInt (taille totale du fichier)
              bfReserved1 : Word
              bfReserved2 : Word
              bfOffBits   : LongInt (offset des donnees pixels)
            End
            Type TBitmapInfoHeader : record
              biSize          : LongInt (= 40)
              biWidth         : LongInt
              biHeight        : LongInt
              biPlanes        : Word    (= 1)
              biBitCount      : Word    (bits par pixel)
              biCompression   : LongInt
              biSizeImage     : LongInt
              biXPelsPerMeter : LongInt
              biYPelsPerMeter : LongInt
              biClrUsed       : LongInt
              biClrImportant  : LongInt
            End
            Procedure LoadBitmapFile(Const FileName: String;
              Var Header: TBitmapInfoHeader; Var DataPtr: Pointer;
              Var DataSize: LongInt)
              lire un fichier .bmp : verifier bfType='BM',
              lire TBitmapInfoHeader, puis les donnees DIB
              (palette + pixels), retourner sans le TBitmapFileHeader
            Procedure WriteBitmap(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; Const FileName: String;
              MemFlags: Word; LangId: Word)
              charger le fichier .bmp, ecrire une ressource RT_BITMAP
              contenant TBitmapInfoHeader + palette + pixels (sans
              TBitmapFileHeader)

  TODO 18 - COMPILATION GROUP_ICON/GROUP_CURSOR [IMPLEMENTE]
            Type TGrpIconDirEntry : record
              Width    : Byte
              Height   : Byte
              ColorCount : Byte
              Reserved : Byte
              Planes   : Word
              BitCount : Word
              BytesInRes : LongInt
              Id       : Word    (identifiant de la ressource RT_ICON associee)
            End
            Variables globales :
              NextIconId   : Word (prochain ID pour RT_ICON = 1)
              NextCursorId : Word (prochain ID pour RT_CURSOR = 1)
            Procedure WriteGroupIconHeader(GroupId: Word;
              Const Entries: Array Of TGrpIconDirEntry;
              EntryCount: Integer; MemFlags: Word; LangId: Word)
              ecrire une ressource RT_GROUP_ICON :
              WORD Reserved=0, WORD ResType=1 (ICO), WORD Count,
              puis pour chaque entree : TGrpIconDirEntry (14 octets)
            Procedure WriteGroupCursorHeader(GroupId: Word;
              Const Entries: Array Of TGrpIconDirEntry;
              EntryCount: Integer; MemFlags: Word; LangId: Word)
              similaire avec ResType=2 (CUR) pour RT_GROUP_CURSOR

  TODO 19 - COMPILATION RCDATA [IMPLEMENTE]
            Procedure InitRCData
              initialiser RCDataBuffer a Nil et RCDataSize a 0
            Procedure ClearRCData
              liberer RCDataBuffer si alloue, reinitialiser a Nil/0
            Procedure LoadRCDataFile(Const FileName: String;
              Var DataPtr: Pointer; Var DataSize: LongInt)
              ouvrir le fichier binaire, allouer memoire, lire le contenu
            Procedure WriteRCDataResource(DataPtr: Pointer; DataSize: LongInt)
              ecrire les donnees brutes dans le fichier ressource
            Procedure WriteRCData(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; Const FileName: String;
              MemFlags: Word; LangId: Word)
              charger le fichier et ecrire la ressource RT_RCDATA complete
            Procedure WriteRCDataFromBuffer(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; DataPtr: Pointer; DataSize: LongInt;
              MemFlags: Word; LangId: Word)
              ecrire une ressource RT_RCDATA depuis un buffer en memoire
            Procedure ParseRCData(NameIsId: Boolean; NameId: Word;
              Const NameStr: String)
              parser RCDATA : si chaine -> fichier externe
              si BEGIN -> donnees litterales ou inline

  TODO 20 - COMPILATION MANIFEST [IMPLEMENTE]
            Procedure ParseManifest(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; MemFlags: Word)
              lire la declaration MANIFEST "fichier.xml" ou
              MANIFEST id "fichier.xml" :
              si fichier externe : lire le contenu XML (UTF-8)
              si bloc inline BEGIN ... END : parser les donnees comme texte
            Procedure WriteManifest(NameIsId: Boolean; NameId: Word;
              Const NameStr: String; Const FileName: String;
              MemFlags: Word; LangId: Word)
              lire le fichier .xml externe et ecrire comme RT_MANIFEST
              (les donnees sont stockees telles quelles, UTF-8)
            Function ValidateManifestXML(Const Data: Array Of Char;
              Size: LongInt): Boolean
              validation basique du XML : verifier que le fichier commence
              par <?xml ou <assembly, et contient </assembly>

  TODO 21 - PREPROCESSEUR #INCLUDE / #DEFINE [IMPLEMENTE]
            Variables globales :
              Defines      : Array[1..256] Of record
                Name  : String
                Value : String
              End
              DefineCount  : Integer
              IncludeStack : Array[1..MAX_INCLUDES] Of record
                FileName : String
                FileHandle : Text
                Line     : Integer
                Col      : Integer
              End
              IncludeLevel : Integer
            Procedure AddDefine(Const Name, Value: String)
              ajouter une definition au tableau Defines
            Procedure RemoveDefine(Const Name: String)
              supprimer une definition (#undef)
            Function IsDefined(Const Name: String): Boolean
              verifier si un symbole est defini
            Function ExpandDefines(Const Line: String): String
              remplacer les occurrences des symboles definis par leur valeur
            Procedure ProcessInclude(Const FileName: String)
              empiler le fichier courant sur IncludeStack,
              ouvrir le nouveau fichier, incrementer IncludeLevel,
              parser recursivement puis revenir au fichier parent
            Procedure ProcessDefine
              lire #define NOM [valeur] et appeler AddDefine
            Procedure ProcessUndef
              lire #undef NOM et appeler RemoveDefine
            Procedure ProcessIfdef
              lire #ifdef NOM, si non defini : sauter jusqu a #else/#endif
            Procedure ProcessIfndef
              lire #ifndef NOM, si defini : sauter jusqu a #else/#endif
            Procedure ProcessElse
              inverser l etat conditionnel
            Procedure ProcessEndif
              terminer le bloc conditionnel
            Function FindIncludeFile(Const FileName: String): String
              chercher le fichier dans les chemins IncludePaths

  TODO 22 - RESOLUTION DES CHEMINS DE FICHIERS [IMPLEMENTE]
            Variables globales :
              BasePath : String (repertoire du fichier .RC source)
            Procedure InitBasePath(Const SrcFileName: String)
              extraire le chemin du fichier source pour resoudre
              les chemins relatifs des ressources
            Function ResolveResourcePath(Const FileName: String): String
              resoudre le chemin d un fichier ressource (icone, bitmap, etc.)
              essayer dans l ordre :
              1. chemin absolu si commence par / ou X:\
              2. chemin relatif a BasePath
              3. chemins dans IncludePaths
              4. chemin relatif au repertoire courant
              retourner le premier chemin existant, ou lever une erreur
            Function NormalizePath(Const Path: String): String
              normaliser les separateurs de chemin (/ vs \)
              et resoudre les .. et .
            Function IsAbsolutePath(Const Path: String): Boolean
              determiner si un chemin est absolu
            Function CombinePath(Const BasePath, FileName: String): String
              combine deux chemins en un chemin complet
            Function ResolveResourcePathOrError(Const FileName: String): String
              resout le chemin ou genere une erreur fatale

  TODO 23 - VALIDATION ET MESSAGES D'ERREUR [IMPLEMENTE]
            Variables globales :
              ErrorCount   : Integer
              WarningCount : Integer
            Procedure Error(Const Msg: String)
              afficher une erreur avec le numero de ligne et colonne,
              incrementer ErrorCount
            Procedure ErrorFmt(Const Fmt: String; Args: Array Of String)
              erreur formatee avec arguments
            Procedure Warning(Const Msg: String)
              afficher un avertissement, incrementer WarningCount
            Procedure WarningFmt(Const Fmt: String; Args: Array Of String)
              avertissement formate
            Procedure ExpectError(Expected, Found: String)
              'Attendu "expected", trouve "found"'
            Procedure SyntaxError(Const Msg: String)
              erreur de syntaxe fatale, arreter la compilation
            Procedure FileNotFoundError(Const FileName: String)
              erreur fichier non trouve
            Procedure DuplicateResourceError(TypeId, NameId: Word;
              Const NameStr: String)
              erreur ressource deja definie
            Function HasErrors: Boolean
              retourner True si ErrorCount > 0
            Procedure DisplayErrorSummary
              afficher le nombre d erreurs et d avertissements

  TODO 24 - GENERATION FICHIER .RES COMPLET [IMPLEMENTE]
            Procedure CompileRC(Const Opts: TOptions)
              orchestrateur principal :
              1. initialiser les structures (ressources, chaines, defines)
              2. ouvrir le fichier source .RC
              3. creer le fichier de sortie .RES
              4. si format 32 bits : ecrire WriteNullHeader32
              5. parser le fichier source : ParseFile
              6. ecrire les ressources collectees :
                 - pour chaque ressource dans Resources[] :
                   ecrire l en-tete puis les donnees
                 - grouper les STRINGTABLE et les ecrire
              7. si format 16 bits : ecrire WriteEndMarker16
              8. fermer les fichiers
              9. afficher le rapport de compilation
            Procedure WriteAllResources(OutputFormat: Integer)
              parcourir Resources[] et ecrire chaque ressource
              avec l en-tete approprie (16 ou 32 bits)
            Procedure SortResourcesByType
              optionnel : trier les ressources par type pour optimiser
              la structure du fichier .RES

  TODO 25 - VERIFICATION ET RAPPORT FINAL [IMPLEMENTE]
            Function GetFileSize(Const FName: String): LongInt
              ouvrir le fichier, chercher la fin, retourner la taille
            Procedure VerifyResFile(Const OutFileName: String)
              verifier que OutFileName existe et n est pas vide
              ouvrir le fichier .RES en lecture et verifier l en-tete
              (ressource nulle pour 32 bits, en-tete valide pour 16 bits)
              afficher un avertissement si le fichier semble corrompu
            Procedure DisplayFinalReport(Const Opts: TOptions)
              afficher le rapport complet :
              '=== RC - Rapport de compilation ==='
              'Fichier source   : ' + Opts.SrcFile
              'Format genere    : RES ' + (16/32) + ' bits'
              'Ressources total : ' + IntToStr(ResCount)
              Pour chaque type RT_* present : compter et afficher
              '  RT_ICON        : N ressource(s)'
              '  RT_BITMAP      : N ressource(s)'
              '  RT_MENU        : N ressource(s)'
              '  RT_DIALOG      : N ressource(s)'
              '  RT_STRING      : N bloc(s), N chaine(s)'
              '  RT_ACCELERATOR : N table(s)'
              '  RT_VERSION     : N ressource(s)'
              '  RT_RCDATA      : N ressource(s)'
              '  RT_MANIFEST    : N ressource(s)'
              'Erreurs   : ' + IntToStr(ErrorCount)
              'Warnings  : ' + IntToStr(WarningCount)
              'Fichier RES genere: ' + Opts.OutFile
              'Taille RES        : ' + IntToStr(GetFileSize(Opts.OutFile)) + ' octets'
              Si Opts.Verbose : afficher le detail de chaque ressource
              (type, nom/ID, langue, taille, flags memoire)

*)

Program RC;

{$IFDEF FPC}
 {$MODE TP}
 {$H-}
{$ENDIF}

{$A-}
{$I-}

Uses DOS;

{ ============================================================
  CONSTANTES GLOBALES
  ============================================================ }
Const
  RC_VERSION = '1.0';
  RC_DATE    = '2026-03-30';

  {$IFDEF OS2PC}
  { OS2-Zero : DirectorySeparator n'existe pas dans le System d'OS2PC }
  DirectorySeparator = '\';
  {$ENDIF}

  { Codes de retour }
  EXIT_OK    = 0;
  EXIT_ERROR = 1;
  EXIT_USAGE = 2;

  { Formats de fichier .RES }
  FMT_RES16  = 1;   { Windows 3.x / Borland Pascal 16 bits }
  FMT_RES32  = 2;   { Windows NT/9x+ 32 bits               }

  { Types de ressources standards (RT_*) }
  RT_CURSOR       = 1;
  RT_BITMAP       = 2;
  RT_ICON         = 3;
  RT_MENU         = 4;
  RT_DIALOG       = 5;
  RT_STRING       = 6;
  RT_FONTDIR      = 7;
  RT_FONT         = 8;
  RT_ACCELERATOR  = 9;
  RT_RCDATA       = 10;
  RT_MESSAGETABLE = 11;
  RT_GROUP_CURSOR = 12;
  RT_GROUP_ICON   = 14;
  RT_VERSION      = 16;
  RT_DLGINCLUDE   = 17;
  RT_PLUGPLAY     = 19;
  RT_VXD          = 20;
  RT_ANICURSOR    = 21;
  RT_ANIICON      = 22;
  RT_HTML         = 23;
  RT_MANIFEST     = 24;
  RT_TOOLBAR      = 241;

  { Tailles maximales }
  MAX_RESOURCES   = 1024;  { OS2-Zero : 4096 dans DEV-COOLS ; la table
                             doit tenir dans la fenetre de 4 Mo }
  MAX_STRINGS     = 4096;
  MAX_ACCEL       = 256;
  MAX_MENU_ITEMS  = 512;
  MAX_DIALOG_CTRL = 256;
  MAX_TOKENS      = 8192;
  MAX_INCLUDES    = 64;
  MAX_DEFINES     = 256;
  MAX_INCLUDE_PATHS = 16;
  MAX_INCLUDE_STACK = 32;     { TODO 21 : profondeur max de #include imbriques
                                (OS2-Zero : et des macros en cours d'expansion) }
  MAC_BUFSIZE     = 2048;     { OS2-Zero : texte d'une expansion de macro }
  MAX_IFDEF_STACK = 32;       { TODO 21 : profondeur max de #ifdef imbriques }

  { OS2-Zero : symboles d'OS/2 connus de RC sans os2.h (valeurs des
    en-tetes de la boite a outils : pmwin.h, pmstddlg.h, pmhelp.h...) ;
    table produite a partir de la liste des symboles et de leurs valeurs }
  O2SYM_COUNT = 407;
  O2SymName : Array[1..O2SYM_COUNT] Of String[31] = (
   'WS_VISIBLE', 'WS_DISABLED', 'WS_CLIPCHILDREN', 'WS_CLIPSIBLINGS',
   'WS_PARENTCLIP', 'WS_SAVEBITS', 'WS_SYNCPAINT', 'WS_MINIMIZED',
   'WS_MAXIMIZED', 'WS_ANIMATE', 'WS_GROUP', 'WS_TABSTOP',
   'WS_MULTISELECT', 'FS_ICON', 'FS_ACCELTABLE', 'FS_SHELLPOSITION',
   'FS_TASKLIST', 'FS_NOBYTEALIGN', 'FS_NOMOVEWITHOWNER', 'FS_SYSMODAL',
   'FS_DLGBORDER', 'FS_BORDER', 'FS_SCREENALIGN', 'FS_MOUSEALIGN',
   'FS_SIZEBORDER', 'FS_AUTOICON', 'FS_STANDARD', 'FCF_TITLEBAR',
   'FCF_SYSMENU', 'FCF_MENU', 'FCF_SIZEBORDER', 'FCF_MINBUTTON',
   'FCF_MAXBUTTON', 'FCF_MINMAX', 'FCF_VERTSCROLL', 'FCF_HORZSCROLL',
   'FCF_DLGBORDER', 'FCF_BORDER', 'FCF_SHELLPOSITION', 'FCF_TASKLIST',
   'FCF_NOBYTEALIGN', 'FCF_NOMOVEWITHOWNER', 'FCF_ICON', 'FCF_ACCELTABLE',
   'FCF_SYSMODAL', 'FCF_SCREENALIGN', 'FCF_MOUSEALIGN', 'FCF_HIDEBUTTON',
   'FCF_HIDEMAX', 'FCF_CLOSEBUTTON', 'FCF_AUTOICON', 'FCF_STANDARD',
   'BS_PUSHBUTTON', 'BS_CHECKBOX', 'BS_AUTOCHECKBOX', 'BS_RADIOBUTTON',
   'BS_AUTORADIOBUTTON', 'BS_3STATE', 'BS_AUTO3STATE', 'BS_USERBUTTON',
   'BS_NOTEBOOKBUTTON', 'BS_PRIMARYSTYLES', 'BS_MINIICON', 'BS_BITMAP',
   'BS_ICON', 'BS_HELP', 'BS_SYSCOMMAND', 'BS_DEFAULT',
   'BS_NOPOINTERFOCUS', 'BS_NOBORDER', 'BS_NOCURSORSELECT', 'BS_AUTOSIZE',
   'SS_TEXT', 'SS_GROUPBOX', 'SS_ICON', 'SS_BITMAP', 'SS_FGNDRECT',
   'SS_HALFTONERECT', 'SS_BKGNDRECT', 'SS_FGNDFRAME', 'SS_HALFTONEFRAME',
   'SS_BKGNDFRAME', 'SS_SYSICON', 'SS_AUTOSIZE', 'DT_LEFT',
   'DT_QUERYEXTENT', 'DT_UNDERSCORE', 'DT_STRIKEOUT', 'DT_TEXTATTRS',
   'DT_EXTERNALLEADING', 'DT_CENTER', 'DT_RIGHT', 'DT_TOP', 'DT_VCENTER',
   'DT_BOTTOM', 'DT_HALFTONE', 'DT_MNEMONIC', 'DT_WORDBREAK',
   'DT_ERASERECT', 'ES_LEFT', 'ES_CENTER', 'ES_RIGHT', 'ES_AUTOSCROLL',
   'ES_MARGIN', 'ES_AUTOTAB', 'ES_READONLY', 'ES_COMMAND', 'ES_UNREADABLE',
   'ES_AUTOSIZE', 'ES_ANY', 'ES_SBCS', 'ES_DBCS', 'ES_MIXED',
   'LS_MULTIPLESEL', 'LS_OWNERDRAW', 'LS_NOADJUSTPOS', 'LS_HORZSCROLL',
   'LS_EXTENDEDSEL', 'CBS_SIMPLE', 'CBS_DROPDOWN', 'CBS_DROPDOWNLIST',
   'CBS_COMPATIBLE', 'MLS_WORDWRAP', 'MLS_BORDER', 'MLS_VSCROLL',
   'MLS_HSCROLL', 'MLS_READONLY', 'MLS_IGNORETAB', 'MLS_DISABLEUNDO',
   'SBS_HORZ', 'SBS_VERT', 'SBS_THUMBSIZE', 'SBS_AUTOTRACK',
   'SBS_AUTOSIZE', 'SPBS_ALLCHARACTERS', 'SPBS_NUMERICONLY',
   'SPBS_READONLY', 'SPBS_MASTER', 'SPBS_SERVANT', 'SPBS_JUSTDEFAULT',
   'SPBS_JUSTLEFT', 'SPBS_JUSTRIGHT', 'SPBS_JUSTCENTER', 'SPBS_NOBORDER',
   'SPBS_PADWITHZEROS', 'SPBS_FASTSPIN', 'SLS_HORIZONTAL', 'SLS_VERTICAL',
   'SLS_CENTER', 'SLS_BOTTOM', 'SLS_TOP', 'SLS_LEFT', 'SLS_RIGHT',
   'SLS_SNAPTOINCREMENT', 'SLS_BUTTONSBOTTOM', 'SLS_BUTTONSLEFT',
   'SLS_BUTTONSTOP', 'SLS_BUTTONSRIGHT', 'SLS_OWNERDRAW', 'SLS_READONLY',
   'SLS_RIBBONSTRIP', 'SLS_HOMELEFT', 'SLS_HOMEBOTTOM', 'SLS_HOMERIGHT',
   'SLS_HOMETOP', 'SLS_PRIMARYSCALE1', 'SLS_PRIMARYSCALE2',
   'CCS_EXTENDSEL', 'CCS_MULTIPLESEL', 'CCS_SINGLESEL', 'CCS_AUTOPOSITION',
   'CCS_VERIFYPOINTERS', 'CCS_READONLY', 'CCS_MINIRECORDCORE',
   'BKS_BACKPAGESBR', 'BKS_BACKPAGESBL', 'BKS_BACKPAGESTR',
   'BKS_BACKPAGESTL', 'BKS_MAJORTABRIGHT', 'BKS_MAJORTABLEFT',
   'BKS_MAJORTABTOP', 'BKS_MAJORTABBOTTOM', 'BKS_SQUARETABS',
   'BKS_ROUNDEDTABS', 'BKS_POLYGONTABS', 'BKS_SOLIDBIND', 'BKS_SPIRALBIND',
   'BKS_STATUSTEXTLEFT', 'BKS_STATUSTEXTRIGHT', 'BKS_STATUSTEXTCENTER',
   'BKS_TABTEXTLEFT', 'BKS_TABTEXTRIGHT', 'BKS_TABTEXTCENTER', 'VS_BITMAP',
   'VS_ICON', 'VS_TEXT', 'VS_RGB', 'VS_COLORINDEX', 'VS_BORDER',
   'VS_ITEMBORDER', 'VS_SCALEBITMAPS', 'VS_RIGHTTOLEFT', 'VS_OWNERDRAW',
   'MIS_TEXT', 'MIS_BITMAP', 'MIS_SEPARATOR', 'MIS_OWNERDRAW',
   'MIS_SUBMENU', 'MIS_MULTMENU', 'MIS_SYSCOMMAND', 'MIS_HELP',
   'MIS_STATIC', 'MIS_BUTTONSEPARATOR', 'MIS_BREAK', 'MIS_BREAKSEPARATOR',
   'MIS_GROUP', 'MIS_SINGLE', 'MIA_NODISMISS', 'MIA_FRAMED', 'MIA_CHECKED',
   'MIA_DISABLED', 'MIA_HILITED', 'DID_OK', 'DID_CANCEL', 'DID_ERROR',
   'FID_SYSMENU', 'FID_TITLEBAR', 'FID_MINMAX', 'FID_MENU',
   'FID_VERTSCROLL', 'FID_HORZSCROLL', 'FID_CLIENT', 'WC_FRAME',
   'WC_COMBOBOX', 'WC_BUTTON', 'WC_MENU', 'WC_STATIC', 'WC_ENTRYFIELD',
   'WC_LISTBOX', 'WC_SCROLLBAR', 'WC_TITLEBAR', 'WC_MLE', 'WC_APPSTAT',
   'WC_KBDSTAT', 'WC_PECIC', 'WC_DBE_KKPOPUP', 'WC_SPINBUTTON',
   'WC_CONTAINER', 'WC_SLIDER', 'WC_VALUESET', 'WC_NOTEBOOK',
   'WC_CIRCULARSLIDER', 'VK_BUTTON1', 'VK_BUTTON2', 'VK_BUTTON3',
   'VK_BREAK', 'VK_BACKSPACE', 'VK_TAB', 'VK_BACKTAB', 'VK_NEWLINE',
   'VK_SHIFT', 'VK_CTRL', 'VK_ALT', 'VK_ALTGRAF', 'VK_PAUSE',
   'VK_CAPSLOCK', 'VK_ESC', 'VK_SPACE', 'VK_PAGEUP', 'VK_PAGEDOWN',
   'VK_END', 'VK_HOME', 'VK_LEFT', 'VK_UP', 'VK_RIGHT', 'VK_DOWN',
   'VK_PRINTSCRN', 'VK_INSERT', 'VK_DELETE', 'VK_SCRLLOCK', 'VK_NUMLOCK',
   'VK_ENTER', 'VK_SYSRQ', 'VK_F1', 'VK_F2', 'VK_F3', 'VK_F4', 'VK_F5',
   'VK_F6', 'VK_F7', 'VK_F8', 'VK_F9', 'VK_F10', 'VK_F11', 'VK_F12',
   'VK_F13', 'VK_F14', 'VK_F15', 'VK_F16', 'VK_F17', 'VK_F18', 'VK_F19',
   'VK_F20', 'VK_F21', 'VK_F22', 'VK_F23', 'VK_F24', 'VK_ENDDRAG',
   'VK_CLEAR', 'VK_EREOF', 'VK_PA1', 'VK_MENU', 'AF_CHAR', 'AF_VIRTUALKEY',
   'AF_SCANCODE', 'AF_SHIFT', 'AF_CONTROL', 'AF_ALT', 'AF_LONEKEY',
   'AF_SYSCOMMAND', 'AF_HELP', 'SC_SIZE', 'SC_MOVE', 'SC_MINIMIZE',
   'SC_MAXIMIZE', 'SC_CLOSE', 'SC_NEXT', 'SC_APPMENU', 'SC_SYSMENU',
   'SC_RESTORE', 'SC_NEXTFRAME', 'SC_NEXTWINDOW', 'SC_TASKMANAGER',
   'PP_FOREGROUNDCOLOR', 'PP_FOREGROUNDCOLORINDEX', 'PP_BACKGROUNDCOLOR',
   'PP_BACKGROUNDCOLORINDEX', 'PP_HILITEFOREGROUNDCOLOR',
   'PP_HILITEFOREGROUNDCOLORINDEX', 'PP_HILITEBACKGROUNDCOLOR',
   'PP_HILITEBACKGROUNDCOLORINDEX', 'PP_DISABLEDFOREGROUNDCOLOR',
   'PP_DISABLEDFOREGROUNDCOLORINDEX', 'PP_DISABLEDBACKGROUNDCOLOR',
   'PP_DISABLEDBACKGROUNDCOLORINDEX', 'PP_BORDERCOLOR',
   'PP_BORDERCOLORINDEX', 'PP_FONTNAMESIZE', 'PP_FONTHANDLE',
   'PP_RESERVED', 'PP_ACTIVECOLOR', 'PP_ACTIVECOLORINDEX',
   'PP_INACTIVECOLOR', 'PP_INACTIVECOLORINDEX', 'PP_ACTIVETEXTFGNDCOLOR',
   'PP_ACTIVETEXTFGNDCOLORINDEX', 'PP_ACTIVETEXTBGNDCOLOR',
   'PP_ACTIVETEXTBGNDCOLORINDEX', 'PP_INACTIVETEXTFGNDCOLOR',
   'PP_INACTIVETEXTFGNDCOLORINDEX', 'PP_INACTIVETEXTBGNDCOLOR',
   'PP_INACTIVETEXTBGNDCOLORINDEX', 'PP_SHADOW', 'CLR_ERROR', 'CLR_FALSE',
   'CLR_TRUE', 'CLR_DEFAULT', 'CLR_WHITE', 'CLR_BLACK', 'CLR_BACKGROUND',
   'CLR_BLUE', 'CLR_RED', 'CLR_PINK', 'CLR_GREEN', 'CLR_CYAN',
   'CLR_YELLOW', 'CLR_NEUTRAL', 'CLR_DARKGRAY', 'CLR_DARKBLUE',
   'CLR_DARKRED', 'CLR_DARKPINK', 'CLR_DARKGREEN', 'CLR_DARKCYAN',
   'CLR_BROWN', 'CLR_PALEGRAY', 'RT_POINTER', 'RT_BITMAP', 'RT_MENU',
   'RT_DIALOG', 'RT_STRING', 'RT_FONTDIR', 'RT_FONT', 'RT_ACCELTABLE',
   'RT_RCDATA', 'RT_MESSAGE', 'RT_DLGINCLUDE', 'RT_VKEYTBL', 'RT_KEYTBL',
   'RT_CHARTBL', 'RT_DISPLAYINFO', 'RT_FKASHORT', 'RT_FKALONG',
   'RT_HELPTABLE', 'RT_HELPSUBTABLE', 'RT_FDDIR', 'RT_FD', 'RT_DEFAULTICON');
  O2SymValue : Array[1..O2SYM_COUNT] Of LongInt = (
   LongInt($80000000), $40000000, $20000000, $10000000, $8000000, $4000000,
   $2000000, $1000000, $800000, $400000, $10000, $20000, $40000, 1, 2, 4,
   8, $10, $20, $40, $80, $100, $200, $400, $800, $1000, $F, 1, 2, 4, 8,
   $10, $20, $30, $40, $80, $100, $200, $400, $800, $1000, $2000, $4000,
   $8000, $10000, $20000, $40000, $1000000, $1000020, $4000000, $40000000,
   $CC3F, 0, 1, 2, 3, 4, 5, 6, 7, 8, $F, $20, $40, $80, $100, $200, $400,
   $800, $1000, $2000, $4000, 1, 2, 3, 4, 5, 6, 7, 8, 9, $A, $B, $40, 0, 2,
   $10, $20, $40, $80, $100, $200, 0, $400, $800, $1000, $2000, $4000,
   $8000, 0, 1, 2, 4, 8, $10, $20, $40, $80, $200, 0, $1000, $2000, $3000,
   1, 2, 4, 8, $10, 1, 2, 4, 8, 1, 2, 4, 8, $10, $20, $40, 0, 1, 2, 4,
   $2000, 0, 1, 2, $10, 0, 0, 8, 4, $C, $20, $80, $100, 0, 1, 0, 2, 4, 2,
   4, 8, $10, $10, $20, $20, $40, $80, $100, 0, 0, $200, $200, 0, $400, 1,
   2, 4, 8, $10, $20, $40, 1, 2, 4, 8, $10, $20, $40, $80, 0, $100, $200,
   0, $400, 0, $1000, $2000, 0, $4000, $8000, 1, 2, 4, 8, $10, $20, $40,
   $80, $100, $200, 1, 2, 4, 8, $10, $20, $40, $80, $100, $200, $400, $800,
   $1000, $2000, $20, $1000, $2000, $4000, $8000, 1, 2, $FFFF, $8002,
   $8003, $8004, $8005, $8006, $8007, $8008, LongInt($FFFF0001),
   LongInt($FFFF0002), LongInt($FFFF0003), LongInt($FFFF0004),
   LongInt($FFFF0005), LongInt($FFFF0006), LongInt($FFFF0007),
   LongInt($FFFF0008), LongInt($FFFF0009), LongInt($FFFF000A),
   LongInt($FFFF0010), LongInt($FFFF0011), LongInt($FFFF0012),
   LongInt($FFFF0013), LongInt($FFFF0020), LongInt($FFFF0025),
   LongInt($FFFF0026), LongInt($FFFF0027), LongInt($FFFF0028),
   LongInt($FFFF0041), 1, 2, 3, 4, 5, 6, 7, 8, 9, $A, $B, $C, $D, $E, $F,
   $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $1A, $1B, $1C, $1D,
   $1E, $1F, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2A, $2B,
   $2C, $2D, $2E, $2F, $30, $31, $32, $33, $34, $35, $36, $37, $38, $39,
   $3A, $3B, $B, 1, 2, 4, 8, $10, $20, $40, $100, $200, $8000, $8001,
   $8002, $8003, $8004, $8005, $8006, $8007, $8008, $8009, $8010, $8011, 1,
   2, 3, 4, 5, 6, 7, 8, 9, $A, $B, $C, $D, $E, $F, $10, $11, $12, $13, $14,
   $15, $16, $17, $18, $19, $1A, $1B, $1C, $1D, $1E, -255, -5, -4, -3, -2,
   -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, $A, $B, $C, $D, $E, $F, 1, 2, 3, 4, 5,
   6, 7, 8, 9, $A, $B, $C, $D, $E, $F, $10, $11, $12, $13, $14, $15, $16);

  { Flags memoire }
  MF_MOVEABLE    = $0010;
  MF_PURE        = $0020;
  MF_PRELOAD     = $0040;
  MF_DISCARDABLE = $1000;
  MF_FIXED       = $0000;

  { Langues courantes }
  LANG_NEUTRAL      = $0000;
  LANG_ENGLISH_US   = $0409;
  LANG_ENGLISH_UK   = $0809;
  LANG_FRENCH       = $040C;
  LANG_FRENCH_CANADA = $0C0C;
  LANG_GERMAN       = $0407;
  LANG_ITALIAN      = $0410;
  LANG_SPANISH      = $0C0A;
  LANG_PORTUGUESE_BR = $0416;
  LANG_RUSSIAN      = $0419;
  LANG_JAPANESE     = $0411;
  LANG_CHINESE_SIMPL = $0804;

  { TODO 12 : Constantes pour accelerateurs }
  { Drapeaux fVirt }
  FVIRTKEY   = $01;   { La touche est une touche virtuelle }
  FNOINVERT  = $02;   { Ne pas inverser l element de menu }
  FSHIFT     = $04;   { Touche SHIFT enfoncee }
  FCONTROL   = $08;   { Touche CONTROL enfoncee }
  FALT       = $10;   { Touche ALT enfoncee }
  FLAST      = $80;   { Dernier accelerateur dans la table }

  { Codes de touches virtuelles }
  VK_BACK    = $08;   { Backspace }
  VK_TAB     = $09;   { Tab }
  VK_CLEAR   = $0C;   { Clear }
  VK_RETURN  = $0D;   { Enter }
  VK_SHIFT   = $10;   { Shift }
  VK_CONTROL = $11;   { Ctrl }
  VK_MENU    = $12;   { Alt }
  VK_PAUSE   = $13;   { Pause }
  VK_CAPITAL = $14;   { Caps Lock }
  VK_ESCAPE  = $1B;   { Escape }
  VK_SPACE   = $20;   { Space }
  VK_PRIOR   = $21;   { Page Up }
  VK_NEXT    = $22;   { Page Down }
  VK_END     = $23;   { End }
  VK_HOME    = $24;   { Home }
  VK_LEFT    = $25;   { Left Arrow }
  VK_UP      = $26;   { Up Arrow }
  VK_RIGHT   = $27;   { Right Arrow }
  VK_DOWN    = $28;   { Down Arrow }
  VK_SELECT  = $29;   { Select }
  VK_PRINT   = $2A;   { Print }
  VK_EXECUTE = $2B;   { Execute }
  VK_SNAPSHOT= $2C;   { Print Screen }
  VK_INSERT  = $2D;   { Insert }
  VK_DELETE  = $2E;   { Delete }
  VK_HELP    = $2F;   { Help }
  VK_F1      = $70;   { F1 }
  VK_F2      = $71;   { F2 }
  VK_F3      = $72;   { F3 }
  VK_F4      = $73;   { F4 }
  VK_F5      = $74;   { F5 }
  VK_F6      = $75;   { F6 }
  VK_F7      = $76;   { F7 }
  VK_F8      = $77;   { F8 }
  VK_F9      = $78;   { F9 }
  VK_F10     = $79;   { F10 }
  VK_F11     = $7A;   { F11 }
  VK_F12     = $7B;   { F12 }
  VK_NUMLOCK = $90;   { Num Lock }
  VK_SCROLL  = $91;   { Scroll Lock }

  { TODO 13 : Constantes pour menus }
  { Drapeaux fItemFlags }
  MFT_STRING     = $0000;   { Element texte normal }
  MF_GRAYED      = $0001;   { Element grise }
  MF_DISABLED    = $0002;   { Element desactive }
  MF_BITMAP      = $0004;   { Element bitmap }
  MF_CHECKED     = $0008;   { Element coche }
  MF_POPUP       = $0010;   { Sous-menu popup }
  MF_MENUBARBREAK= $0020;   { Nouvelle colonne avec separateur }
  MF_MENUBREAK   = $0040;   { Nouvelle colonne }
  MF_END         = $0080;   { Dernier element au niveau courant }
  MF_OWNERDRAW   = $0100;   { Element dessine par le proprietaire }
  MF_SEPARATOR   = $0800;   { Separateur }
  MF_HELP        = $4000;   { Element d aide }

  { TODO 14 : Constantes pour dialogues }
  { Classes predefinies de controles }
  DC_BUTTON    = $0080;     { Boutons }
  DC_EDIT      = $0081;     { Zone de texte editable }
  DC_STATIC    = $0082;     { Texte statique }
  DC_LISTBOX   = $0083;     { Liste }
  DC_SCROLLBAR = $0084;     { Barre de defilement }
  DC_COMBOBOX  = $0085;     { Liste deroulante }

  { Styles de dialogue (DS_*) }
  DS_ABSALIGN      = $0001;  { Alignement absolu }
  DS_SYSMODAL      = $0002;  { Modal systeme }
  DS_3DLOOK        = $0004;  { Apparence 3D }
  DS_FIXEDSYS      = $0008;  { Police fixe }
  DS_NOFAILCREATE  = $0010;  { Ne pas echouer la creation }
  DS_LOCALEDIT     = $0020;  { Edition locale }
  DS_SETFONT       = $0040;  { Definir une police }
  DS_MODALFRAME    = $0080;  { Cadre modal }
  DS_NOIDLEMSG     = $0100;  { Pas de message idle }
  DS_SETFOREGROUND = $0200;  { Mettre au premier plan }
  DS_CONTROL       = $0400;  { Controle enfant }
  DS_CENTER        = $0800;  { Centrer sur l ecran }
  DS_CENTERMOUSE   = $1000;  { Centrer sur la souris }
  DS_CONTEXTHELP   = $2000;  { Aide contextuelle }
  DS_SHELLFONT     = $0048;  { Police shell (DS_SETFONT + DS_FIXEDSYS) }

  { Styles de fenetre (WS_*) pour dialogues }
  WS_POPUP         = LongInt($80000000);
  WS_CHILD         = $40000000;
  WS_MINIMIZE      = $20000000;
  WS_VISIBLE       = $10000000;
  WS_DISABLED      = $08000000;
  WS_CLIPSIBLINGS  = $04000000;
  WS_CLIPCHILDREN  = $02000000;
  WS_MAXIMIZE      = $01000000;
  WS_CAPTION       = $00C00000;
  WS_BORDER        = $00800000;
  WS_DLGFRAME      = $00400000;
  WS_VSCROLL       = $00200000;
  WS_HSCROLL       = $00100000;
  WS_SYSMENU       = $00080000;
  WS_THICKFRAME    = $00040000;
  WS_GROUP         = $00020000;
  WS_TABSTOP       = $00010000;
  WS_MINIMIZEBOX   = $00020000;
  WS_MAXIMIZEBOX   = $00010000;

  { Styles de boutons (BS_*) }
  BS_PUSHBUTTON    = $0000;
  BS_DEFPUSHBUTTON = $0001;
  BS_CHECKBOX      = $0002;
  BS_AUTOCHECKBOX  = $0003;
  BS_RADIOBUTTON   = $0004;
  BS_3STATE        = $0005;
  BS_AUTO3STATE    = $0006;
  BS_GROUPBOX      = $0007;
  BS_AUTORADIOBUTTON = $0009;
  BS_PUSHBOX       = $000A;
  BS_LEFTTEXT      = $0020;

  { Styles de texte statique (SS_*) }
  SS_LEFT          = $0000;
  SS_CENTER        = $0001;
  SS_RIGHT         = $0002;
  SS_ICON          = $0003;
  SS_BLACKRECT     = $0004;
  SS_GRAYRECT      = $0005;
  SS_WHITERECT     = $0006;
  SS_BLACKFRAME    = $0007;
  SS_GRAYFRAME     = $0008;
  SS_WHITEFRAME    = $0009;
  SS_SIMPLE        = $000B;
  SS_LEFTNOWORDWRAP= $000C;
  SS_OWNERDRAW     = $000D;
  SS_BITMAP        = $000E;
  SS_CENTERIMAGE   = $0200;

  { Styles d editbox (ES_*) }
  ES_LEFT          = $0000;
  ES_CENTER        = $0001;
  ES_RIGHT         = $0002;
  ES_MULTILINE     = $0004;
  ES_UPPERCASE     = $0008;
  ES_LOWERCASE     = $0010;
  ES_PASSWORD      = $0020;
  ES_AUTOVSCROLL   = $0040;
  ES_AUTOHSCROLL   = $0080;
  ES_NOHIDESEL     = $0100;
  ES_READONLY      = $0800;
  ES_WANTRETURN    = $1000;

  { Styles de listbox (LBS_*) }
  LBS_NOTIFY       = $0001;
  LBS_SORT         = $0002;
  LBS_NOREDRAW     = $0004;
  LBS_MULTIPLESEL  = $0008;
  LBS_HASSTRINGS   = $0040;
  LBS_USETABSTOPS  = $0080;
  LBS_NOINTEGRALHEIGHT = $0100;

  { Styles de combobox (CBS_*) }
  CBS_SIMPLE       = $0001;
  CBS_DROPDOWN     = $0002;
  CBS_DROPDOWNLIST = $0003;
  CBS_OWNERDRAWFIXED = $0010;
  CBS_AUTOHSCROLL  = $0040;
  CBS_SORT         = $0100;
  CBS_HASSTRINGS   = $0200;

  { TODO 15 : Constantes pour VERSIONINFO }
  { Types de fichier (VFT_*) }
  VFT_UNKNOWN    = $00000000;   { Type inconnu }
  VFT_APP        = $00000001;   { Application }
  VFT_DLL        = $00000002;   { DLL }
  VFT_DRV        = $00000003;   { Driver }
  VFT_FONT       = $00000004;   { Police }
  VFT_VXD        = $00000005;   { VxD }
  VFT_STATIC_LIB = $00000007;   { Bibliotheque statique }

  { Sous-types de fichier (VFT2_*) }
  VFT2_UNKNOWN         = $00000000;
  VFT2_DRV_PRINTER     = $00000001;
  VFT2_DRV_KEYBOARD    = $00000002;
  VFT2_DRV_LANGUAGE    = $00000003;
  VFT2_DRV_DISPLAY     = $00000004;
  VFT2_DRV_MOUSE       = $00000005;
  VFT2_DRV_NETWORK     = $00000006;
  VFT2_DRV_SYSTEM      = $00000007;
  VFT2_DRV_INSTALLABLE = $00000008;
  VFT2_DRV_SOUND       = $00000009;
  VFT2_DRV_COMM        = $0000000A;
  VFT2_FONT_RASTER     = $00000001;
  VFT2_FONT_VECTOR     = $00000002;
  VFT2_FONT_TRUETYPE   = $00000003;

  { Systemes d exploitation cibles (VOS_*) }
  VOS_UNKNOWN    = $00000000;   { OS inconnu }
  VOS_DOS        = $00010000;   { DOS }
  VOS_OS216      = $00020000;   { OS/2 16 bits }
  VOS_OS232      = $00030000;   { OS/2 32 bits }
  VOS_NT         = $00040000;   { Windows NT }
  VOS__WINDOWS16 = $00000001;   { Windows 16 bits }
  VOS__PM16      = $00000002;   { Presentation Manager 16 bits }
  VOS__PM32      = $00000003;   { Presentation Manager 32 bits }
  VOS__WINDOWS32 = $00000004;   { Windows 32 bits }
  VOS_DOS_WINDOWS16 = $00010001;
  VOS_DOS_WINDOWS32 = $00010004;
  VOS_OS216_PM16 = $00020002;
  VOS_OS232_PM32 = $00030003;
  VOS_NT_WINDOWS32 = $00040004; { Windows NT 32 bits }

  { Drapeaux de fichier (VS_FF_*) }
  VS_FF_DEBUG        = $00000001;   { Fichier debug }
  VS_FF_PRERELEASE   = $00000002;   { Version prerelease }
  VS_FF_PATCHED      = $00000004;   { Fichier patche }
  VS_FF_PRIVATEBUILD = $00000008;   { Build prive }
  VS_FF_INFOINFERRED = $00000010;   { Info inferee }
  VS_FF_SPECIALBUILD = $00000020;   { Build special }
  VS_FFI_FILEFLAGSMASK = $0000003F; { Masque valide }

  { Signature VS_FIXEDFILEINFO }
  VS_FFI_SIGNATURE_LO = $04BD;       { Partie basse de la signature }
  VS_FFI_SIGNATURE_HI = $FEEF;       { Partie haute de la signature }
  VS_FFI_STRUCVERSION= $00010000;   { Version de structure }

  { Taille maximale pour les valeurs de version }
  MAX_VERSION_STRINGS = 64;

  { TODO 16 : Taille maximale pour les entrees icone/curseur }
  MAX_ICON_ENTRIES = 64;

  { TODO 19 : Taille maximale pour les donnees RCDATA }
  MAX_RCDATA_SIZE = 1048576;   { 1 Mo max pour les donnees brutes }

  { TODO 20 : Taille maximale pour les fichiers MANIFEST }
  MAX_MANIFEST_SIZE = 1048576;  { 1 Mo max pour les manifestes XML }

{ ============================================================
  TYPES
  ============================================================ }
Type
  TString = String[255];

  TOptions = Record
    SrcFile      : TString;
    OutFile      : TString;
    Output16     : Boolean;
    Output32     : Boolean;
    Verbose      : Boolean;
    IncludePaths : Array[1..MAX_INCLUDE_PATHS] Of TString;
    IncludeCount : Integer;
    Defines      : Array[1..64] Of TString;
    DefineCount  : Integer;
    { Options supplementaires }
    EmitRes      : Boolean;     { /r - Emettre un fichier .RES (facultatif) }
    Undefines    : Array[1..64] Of TString;  { /u - Symboles a supprimer }
    UndefineCount: Integer;
    ResFileName  : TString;     { /fo - Renommer le fichier .RES }
    DefaultLangId: Word;        { /l - ID de langue par defaut en hexadecimal }
    IgnoreInclude: Boolean;     { /x - Ignorer la variable d'environnement INCLUDE }
    CodePage     : Word;        { /c - Page de codes utilisee par la conversion NLS }
    WarnCodePage : Boolean;     { /w - Avertir en cas de page de codes invalide }
    NoWarnDupCtrl: Boolean;     { /y - Ne pas avertir en cas d'ID de controle dupliques }
    NullStrings  : Boolean;     { /n - Ajouter des valeurs nulles aux chaines }
    MUIFileName  : TString;     { /fm - Nom du fichier DLL de ressources localisables }
    LocalTypes   : Array[1..32] Of TString;  { /j - Types de ressources localisables }
    LocalTypeCount: Integer;
    KeepTypes    : Array[1..32] Of TString;  { /k - Types de ressources a conserver }
    KeepTypeCount: Integer;
    ConfigFile   : TString;     { /q - Fichier de configuration RC }
    FallbackLangId: Word;       { /g - ID de langue de repli en hexadecimal }
    MUIVersionOnly: Boolean;    { /g1 - Fichier MUI de version uniquement }
    MUICustomVersion: TString;  { /g2 - Version personnalisee pour la somme de controle MUI }
  End;

  { TODO 10 : Table des ressources }
  TResourceEntry = Record
    TypeIsId   : Boolean;   { True si type numerique }
    TypeId     : Word;      { identifiant de type }
    TypeName   : TString;   { nom de type si Non TypeIsId }
    NameIsId   : Boolean;   { True si nom numerique }
    NameId     : Word;      { identifiant de nom }
    NameStr    : TString;   { nom si Non NameIsId }
    DataSize   : LongInt;   { taille des donnees }
    DataOfs    : LongInt;   { offset dans le fichier genere }
    MemFlags   : Word;      { attributs memoire }
    LangId     : Word;      { identifiant de langue }
  End;

  { TODO 11 : Table des chaines STRINGTABLE }
  TStringEntry = Record
    StringId : Word;        { identifiant de la chaine }
    Text     : TString;     { texte de la chaine }
    LangId   : Word;        { langue }
  End;

  { TODO 12 : Accelerateurs }
  TAccelEntry = Record
    fVirt : Word;           { drapeaux de l accelerateur }
    Key   : Word;           { code de touche ou ASCII }
    Cmd   : Word;           { identifiant de commande }
  End;

  { TODO 13 : Menus }
  TMenuItem = Record
    Flags   : Word;         { drapeaux fItemFlags }
    MenuID  : Word;         { identifiant ou 0 si popup }
    Text    : TString;      { texte de l element }
    IsPopup : Boolean;      { True si sous-menu }
    IsSep   : Boolean;      { True si separateur }
    Level   : Integer;      { niveau d imbrication }
  End;

  { TODO 14 : Dialogues }
  TDialogTemplate = Record
    Style    : LongInt;     { styles de fenetre }
    ExStyle  : LongInt;     { styles etendus }
    X, Y     : Integer;     { position }
    CX, CY   : Integer;     { dimensions }
    Menu     : TString;     { ressource menu ou vide }
    MenuIsId : Boolean;     { True si menu est un ID }
    MenuId   : Word;        { ID du menu }
    DlgClass : TString;     { classe de fenetre ou vide }
    ClassIsId: Boolean;     { True si classe est un ID }
    ClassId  : Word;        { ID de classe }
    Title    : TString;     { titre de la boite }
    FontName : TString;     { nom de police si DS_SETFONT }
    FontSize : Word;        { taille de police si DS_SETFONT }
    IsEx     : Boolean;     { True si DIALOGEX }
  End;

  TDialogControl = Record
    Style    : LongInt;     { styles du controle }
    ExStyle  : LongInt;     { styles etendus }
    X, Y     : Integer;     { position }
    CX, CY   : Integer;     { dimensions }
    Id       : Word;        { identifiant de controle }
    CtrlClass: TString;     { classe ou vide si atom }
    ClassIsId: Boolean;     { True si classe predefinie }
    ClassId  : Word;        { atom de classe predefinie }
    Text     : TString;     { texte ou ressource }
    TextIsId : Boolean;     { True si texte est un ID ressource }
    TextId   : Word;        { ID de ressource si TextIsId }
  End;

  { TODO 15 : VERSIONINFO }
  TVersionStringValue = Record
    Key   : TString;        { cle (CompanyName, FileVersion, etc.) }
    Value : TString;        { valeur de la chaine }
  End;

  TVersionInfo = Record
    { VS_FIXEDFILEINFO }
    FileVersionMS     : LongInt;  { HIWORD=majeur, LOWORD=mineur }
    FileVersionLS     : LongInt;  { HIWORD=build, LOWORD=revision }
    ProductVersionMS  : LongInt;  { HIWORD=majeur, LOWORD=mineur }
    ProductVersionLS  : LongInt;  { HIWORD=build, LOWORD=revision }
    FileFlagsMask     : LongInt;  { Masque des drapeaux valides }
    FileFlags         : LongInt;  { Drapeaux du fichier }
    FileOS            : LongInt;  { OS cible }
    FileType          : LongInt;  { Type de fichier }
    FileSubtype       : LongInt;  { Sous-type de fichier }
    { StringFileInfo }
    StringValues      : Array[1..MAX_VERSION_STRINGS] Of TVersionStringValue;
    StringCount       : Integer;  { Nombre de paires cle/valeur }
    { VarFileInfo - Translation }
    TranslationLang   : Word;     { Langue (ex: $0409 = anglais US) }
    TranslationCP     : Word;     { Code page (ex: $04B0 = Unicode) }
  End;

  { TODO 16 : Structure pour les entrees de repertoire icone/curseur }
  TIconDirEntry = Record
    Width      : Byte;      { largeur, 0 = 256 }
    Height     : Byte;      { hauteur, 0 = 256 }
    ColorCount : Byte;      { nombre de couleurs, 0 si >= 256 }
    Reserved   : Byte;      { = 0 }
    Planes     : Word;      { 1 pour ICO; hotspot X pour CUR }
    BitCount   : Word;      { bits par pixel; hotspot Y pour CUR }
    BytesInRes : LongInt;   { taille des donnees DIB }
    ImageOffset: LongInt;   { offset dans le fichier .ico/.cur }
  End;

  { TODO 16 : Structure pour le repertoire de groupe }
  TGrpIconDirEntry = Record
    Width      : Byte;      { largeur, 0 = 256 }
    Height     : Byte;      { hauteur, 0 = 256 }
    ColorCount : Byte;      { nombre de couleurs, 0 si >= 256 }
    Reserved   : Byte;      { = 0 }
    Planes     : Word;      { 1 pour ICO; hotspot X pour CUR }
    BitCount   : Word;      { bits par pixel; hotspot Y pour CUR }
    BytesInRes : LongInt;   { taille des donnees DIB }
    Id         : Word;      { identifiant de la ressource RT_ICON associee }
  End;

  { TODO 17 : Structure pour l'en-tete de fichier bitmap }
  TBitmapFileHeader = Record
    bfType      : Word;     { doit etre 'BM' = $4D42 }
    bfSize      : LongInt;  { taille totale du fichier }
    bfReserved1 : Word;     { reserve, = 0 }
    bfReserved2 : Word;     { reserve, = 0 }
    bfOffBits   : LongInt;  { offset des donnees pixels }
  End;

  { TODO 17 : Structure pour l'en-tete d'info bitmap }
  TBitmapInfoHeader = Record
    biSize          : LongInt;  { = 40 }
    biWidth         : LongInt;  { largeur en pixels }
    biHeight        : LongInt;  { hauteur en pixels }
    biPlanes        : Word;     { = 1 }
    biBitCount      : Word;     { bits par pixel }
    biCompression   : LongInt;  { type de compression }
    biSizeImage     : LongInt;  { taille des donnees image }
    biXPelsPerMeter : LongInt;  { resolution horizontale }
    biYPelsPerMeter : LongInt;  { resolution verticale }
    biClrUsed       : LongInt;  { nombre de couleurs utilisees }
    biClrImportant  : LongInt;  { nombre de couleurs importantes }
  End;

  { TODO 21 : Structure pour une definition de preprocesseur }
  TDefineEntry = Record
    Name  : TString;    { nom du symbole }
    Value : TString;    { valeur (peut etre vide) }
    Params : TString;   { OS2-Zero (demande 276) : macro a parametres :
                          '(a,b)' ; vide pour une constante }
  End;

  { TODO 21 : Structure pour la pile d'inclusion }
  TIncludeEntry = Record
    FileName   : TString;   { nom du fichier }
    FileHandle : Text;      { handle du fichier }
    Line       : Integer;   { ligne courante }
    Col        : Integer;   { colonne courante }
  End;

  { TODO 21 : Structure pour la pile ifdef/ifndef }
  TIfdefEntry = Record
    Active   : Boolean;     { True si on execute ce bloc }
    ElseSeen : Boolean;     { True si on a deja vu #else }
  End;

{ ============================================================
  VARIABLES GLOBALES
  ============================================================ }
Var
  Opts : TOptions;

  { TODO 08 : Variables pour le traitement des Language IDs }
  CurrentLangId : Word;

  { TODO 09 : Variables pour le traitement des flags memoire }
  DefaultMemFlags : Word;

  { TODO 10 : Table des ressources }
  Resources : Array[1..MAX_RESOURCES] Of TResourceEntry;
  ResCount  : Integer;

  { TODO 11 : Table des chaines STRINGTABLE }
  StringEntries : Array[1..MAX_STRINGS] Of TStringEntry;
  StringCount   : Integer;

  { TODO 12 : Table des accelerateurs }
  AccelEntries : Array[1..MAX_ACCEL] Of TAccelEntry;
  AccelCount   : Integer;

  { TODO 13 : Table des elements de menu }
  MenuItems    : Array[1..MAX_MENU_ITEMS] Of TMenuItem;
  MenuItemCount: Integer;

  { TODO 14 : Dialogues }
  DialogTemplate  : TDialogTemplate;
  DialogControls  : Array[1..MAX_DIALOG_CTRL] Of TDialogControl;
  DialogCtrlCount : Integer;

  { TODO 15 : VERSIONINFO }
  VersionInfo : TVersionInfo;

  { TODO 16 : ICON/CURSOR }
  NextIconId   : Word;     { prochain ID pour RT_ICON }
  NextCursorId : Word;     { prochain ID pour RT_CURSOR }
  IconEntries  : Array[1..MAX_ICON_ENTRIES] Of TIconDirEntry;
  IconCount    : Integer;
  IconData     : Array[1..MAX_ICON_ENTRIES] Of Pointer;
  IconDataSizes: Array[1..MAX_ICON_ENTRIES] Of LongInt;

  { TODO 17 : BITMAP }
  BitmapData     : Pointer;   { donnees du bitmap (sans BITMAPFILEHEADER) }
  BitmapDataSize : LongInt;   { taille des donnees du bitmap }

  { TODO 19 : RCDATA }
  RCDataBuffer   : Pointer;   { buffer pour les donnees RCDATA }
  RCDataSize     : LongInt;   { taille des donnees RCDATA }

  { TODO 20 : MANIFEST }
  ManifestBuffer : Pointer;   { buffer pour les donnees MANIFEST }
  ManifestSize   : LongInt;   { taille des donnees MANIFEST }

  { TODO 21 : PREPROCESSEUR }
  DefineEntries  : Array[1..MAX_DEFINES] Of TDefineEntry;
  DefineCount    : Integer;
  IncludeStack   : Array[1..MAX_INCLUDE_STACK] Of TIncludeEntry;
  IncludeLevel   : Integer;
  IfdefStack     : Array[1..MAX_IFDEF_STACK] Of TIfdefEntry;
  IfdefLevel     : Integer;

  { TODO 22 : RESOLUTION DES CHEMINS DE FICHIERS }
  BasePath       : TString;   { repertoire du fichier .RC source }

  { TODO 23 : VALIDATION ET MESSAGES D'ERREUR }
  ErrorCount     : Integer;   { nombre d'erreurs rencontrees }
  WarningCount   : Integer;   { nombre d'avertissements }

{ ============================================================
  PROCEDURES ET FONCTIONS
  ============================================================ }

{ ----- Procedure FatalError ----- }
Procedure FatalError(Msg : TString);
Begin
  WriteLn('RC: ERREUR FATALE: ', Msg);
  Halt(EXIT_ERROR);
End;

{ ----- Procedure ShowHelp ----- }
Procedure ShowHelp;
Begin
  WriteLn('Syntaxe : RC [options] fichier.RC [fichier.RES | programme.EXE]');
  WriteLn('          RC fichier.RES programme.EXE      (liaison seulement)');
  WriteLn('          RC /DUMP fichier.RES               (contenu d''un .RES)');
  WriteLn;
  WriteLn('Cible :');
  WriteLn('  /OS2, -OS2, -T:OS2  .RES d''OS/2 (Presentation Manager)');
  WriteLn('  /WIN, -WIN, -T:WIN  .RES de Windows (-32 par d'#130'faut, ou -16)');
  WriteLn('  Sans option, RC lit le script : DLGTEMPLATE, SUBMENU, ACCELTABLE,');
  WriteLn('  RCINCLUDE, HELPTABLE, CODEPAGE, PRESPARAMS, MIS_, FCF_, <os2.h>...');
  WriteLn('  comptent pour OS/2 ; POPUP, ACCELERATORS, VERSIONINFO, DIALOGEX,');
  WriteLn('  CAPTION, STYLE, LANGUAGE, <windows.h>... pour Windows. OS/2 doit');
  WriteLn('  avoir plus de points, sinon Windows (cible par d'#130'faut).');
  WriteLn;
  WriteLn('Options :');
  WriteLn('  -o nom, /fo nom     nom du .RES (d'#130'faut : nom du .RC, extension .RES)');
  WriteLn('  -16 / -32           format de Windows 16 ou 32 bits');
  WriteLn('  -I<rep>, -i rep, /i rep   r'#130'pertoire des fichiers inclus');
  WriteLn('  -D<sym>[=val], -d sym, /D sym=val   d'#130'finir un symbole (macro)');
  WriteLn('  /u<sym>             retirer un symbole');
  WriteLn('  -r                  compiler seulement (ne pas lier au programme)');
  WriteLn('  -x, /x              ignorer la variable INCLUDE');
  WriteLn('  -v, /v              mode d'#130'taill'#130);
  WriteLn('  /DUMP fichier.RES   lister les ressources (types, tailles, CRC-32)');
  WriteLn('  /?, -h              cette aide');
  WriteLn('  Options de rc.exe accept'#130'es : /r /l /c /w /y /n /fm /j /k /q /g /g1 /g2');
  WriteLn;
  WriteLn('Exemples :');
  WriteLn('  RC RCDEMO.RC              RCDEMO.RES (OS/2, d'#130'tect'#130')');
  WriteLn('  RC RCDEMO.RC RCDEMO.EXE   compiler puis lier au programme d''OS2PC');
  WriteLn('  RC LXDEMO.RC LXDEMO.EXE   lier a un ex'#130'cutable LX (OS2PC -COS2LX)');
  WriteLn('  RC /WIN -16 WINDEMO.RC    .RES de Windows 3.x');
  WriteLn('  RC /DUMP RCDEMO.RES       v'#130'rifier un .RES');
  WriteLn;
  WriteLn('Codes de retour : 0 succ'#138's, 1 erreur de compilation, 2 usage.');
  Halt(EXIT_OK);
End;

{ ----- Function UpCaseStr ----- }
Function UpCaseStr(Const S : TString) : TString;
Var
  I   : Integer;
  Res : TString;
Begin
  Res := '';
  For I := 1 To Length(S) Do
    Res := Res + UpCase(S[I]);
  UpCaseStr := Res;
End;

{ ----- Function ChangeFileExt ----- }
Function ChangeFileExt(Const FName, NewExt : TString) : TString;
Var
  I   : Integer;
  Res : TString;
Begin
  Res := FName;
  For I := Length(FName) DownTo 1 Do
  Begin
    If FName[I] = '.' Then
    Begin
      Res := Copy(FName, 1, I - 1) + NewExt;
      Break;
    End;
    If (FName[I] = '\') Or (FName[I] = '/') Then
      Break;
  End;
  If Res = FName Then
    Res := FName + NewExt;
  ChangeFileExt := Res;
End;

{ ============================================================
  TODO 02 : FONCTIONS UTILITAIRES
  ============================================================ }

{ ----- Function HexByte ----- }
Function HexByte(B : Byte) : TString;
Const
  HexChars : Array[0..15] Of Char = '0123456789ABCDEF';
Begin
  HexByte := HexChars[B Shr 4] + HexChars[B And $0F];
End;

{ ----- Function HexWord ----- }
Function HexWord(W : Word) : TString;
Begin
  HexWord := HexByte(Hi(W)) + HexByte(Lo(W));
End;

{ ----- Function HexDWord ----- }
Function HexDWord(D : LongInt) : TString;
Begin
  HexDWord := HexWord((D Shr 16) And $FFFF) + HexWord(D And $FFFF);
End;

{ ----- Function IntToStr ----- }
Function IntToStr(N : LongInt) : TString;
Var
  S : TString;
Begin
  Str(N, S);
  IntToStr := S;
End;

{ ----- Function StrToInt ----- }
Function StrToInt(Const S : TString) : LongInt;
Var
  I, Code : Integer;
  Val     : LongInt;
  Tmp     : TString;
Begin
  Tmp := S;
  { Supprimer les espaces }
  While (Length(Tmp) > 0) And (Tmp[1] = ' ') Do
    Delete(Tmp, 1, 1);
  While (Length(Tmp) > 0) And (Tmp[Length(Tmp)] = ' ') Do
    Delete(Tmp, Length(Tmp), 1);

  Val := 0;
  If Length(Tmp) = 0 Then
  Begin
    StrToInt := 0;
    Exit;
  End;

  { Format hexadecimal 0x... ou 0X... }
  If (Length(Tmp) > 2) And (Tmp[1] = '0') And
     ((Tmp[2] = 'x') Or (Tmp[2] = 'X')) Then
  Begin
    Delete(Tmp, 1, 2);
    For I := 1 To Length(Tmp) Do
    Begin
      Val := Val Shl 4;
      Case Tmp[I] Of
        '0'..'9': Val := Val + Ord(Tmp[I]) - Ord('0');
        'A'..'F': Val := Val + Ord(Tmp[I]) - Ord('A') + 10;
        'a'..'f': Val := Val + Ord(Tmp[I]) - Ord('a') + 10;
      End;
    End;
    StrToInt := Val;
    Exit;
  End;

  { Format hexadecimal ...h ou ...H }
  If (Length(Tmp) > 1) And ((Tmp[Length(Tmp)] = 'h') Or (Tmp[Length(Tmp)] = 'H')) Then
  Begin
    Delete(Tmp, Length(Tmp), 1);
    For I := 1 To Length(Tmp) Do
    Begin
      Val := Val Shl 4;
      Case Tmp[I] Of
        '0'..'9': Val := Val + Ord(Tmp[I]) - Ord('0');
        'A'..'F': Val := Val + Ord(Tmp[I]) - Ord('A') + 10;
        'a'..'f': Val := Val + Ord(Tmp[I]) - Ord('a') + 10;
      End;
    End;
    StrToInt := Val;
    Exit;
  End;

  { Format decimal }
  System.Val(S, Val, Code);
  If Code = 0 Then
    StrToInt := Val
  Else
    StrToInt := 0;
End;

{ ----- Function Trim ----- }
Function Trim(Const S : TString) : TString;
Var
  L, R : Integer;
Begin
  L := 1;
  R := Length(S);
  While (L <= R) And (S[L] = ' ') Do
    Inc(L);
  While (R >= L) And (S[R] = ' ') Do
    Dec(R);
  If L > R Then
    Trim := ''
  Else
    Trim := Copy(S, L, R - L + 1);
End;

{ ----- Function FileExists ----- }
Function FileExists(Const FName : TString) : Boolean;
Var
  F : File;
Begin
  {$I-}
  Assign(F, FName);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End
  Else
    FileExists := False;
  {$I+}
End;

{ ----- Function ExtractFileName ----- }
Function ExtractFileName(Const FName : TString) : TString;
Var
  I : Integer;
Begin
  For I := Length(FName) DownTo 1 Do
  Begin
    If (FName[I] = '\') Or (FName[I] = '/') Then
    Begin
      ExtractFileName := Copy(FName, I + 1, Length(FName) - I);
      Exit;
    End;
  End;
  ExtractFileName := FName;
End;

{ ----- Function ExtractFilePath ----- }
Function ExtractFilePath(Const FName : TString) : TString;
Var
  I : Integer;
Begin
  For I := Length(FName) DownTo 1 Do
  Begin
    If (FName[I] = '\') Or (FName[I] = '/') Then
    Begin
      ExtractFilePath := Copy(FName, 1, I);
      Exit;
    End;
  End;
  ExtractFilePath := '';
End;

{ ----- Function CharToWChar ----- }
Function CharToWChar(C : Char) : Word;
Begin
  { Latin-1 vers Unicode (les 256 premiers caracteres sont identiques) }
  CharToWChar := Ord(C);
End;

{ ----- Type pour tableau de WCHAR ----- }
Type
  TWCharArray = Array[0..255] Of Word;

{ ----- Procedure StrToUniStr ----- }
Procedure StrToUniStr(Const S : TString; Var Arr : TWCharArray; Var Len : Integer);
Var
  I : Integer;
Begin
  Len := Length(S);
  For I := 1 To Len Do
    Arr[I - 1] := CharToWChar(S[I]);
  { Ajouter le terminateur null }
  Arr[Len] := 0;
  Inc(Len); { Len inclut le terminateur null }
End;

{ ============================================================
  TODO 03 : LEXER RC (TOKENISATION)
  ============================================================ }

{ ----- Type TTokenKind ----- }
Type
  TTokenKind = (
    TK_EOF,           { Fin de fichier }
    TK_IDENT,         { Identifiant ou mot-cle }
    TK_NUMBER,        { Nombre decimal ou hexadecimal }
    TK_STRING,        { Chaine entre guillemets "..." }
    TK_CHAR,          { Caractere unique }
    TK_COMMA,         (* , *)
    TK_LPAREN,        (* ( *)
    TK_RPAREN,        (* ) *)
    TK_LBRACE,        (* accolade ouvrante *)
    TK_RBRACE,        (* accolade fermante *)
    TK_PIPE,          (* | *)
    TK_PLUS,          { + }
    TK_MINUS,         { - }
    TK_NOT,           { ~ ou NOT }
    TK_COLON,         { : }
    TK_BEGIN,         { BEGIN }
    TK_END,           { END }
    TK_PREPROCESSOR,  { #directive }
    TK_COMMENT,       { Commentaire }
    TK_NEWLINE        { Nouvelle ligne }
  );

{ ----- Type TToken ----- }
Type
  TToken = Record
    Kind   : TTokenKind;  { Type du token }
    Value  : TString;     { Contenu textuel du token }
    IntVal : LongInt;     { Valeur numerique si TK_NUMBER }
    Line   : Integer;     { Numero de ligne pour les erreurs }
    Col    : Integer;     { Colonne pour les erreurs }
    IsLong : Boolean;     { OS2-Zero : nombre suffixe par L (RCDATA) }
  End;

{ ----- Variables globales du lexer ----- }
{ OS2-Zero : le lexer lit une pile de fichiers (#include, RCINCLUDE) ;
  LexFiles[LexLevel] est le fichier courant, LexSaved[] garde l'etat du
  fichier qui a fait l'inclusion. Demande 276 : un niveau de la pile
  peut aussi etre le texte d'une macro en cours d'expansion (LexMac,
  tampon de MAC_BUFSIZE caracteres) : il est relu comme un petit fichier
  (les macros qu'il contient sont developpees a leur tour, sauf celles
  de Hide, deja en cours : pas de recursion sans fin). }
Type
  TMacBuf = Record
    Len, Pos : Integer;
    Hide     : TString;
    Txt      : Array[1..MAC_BUFSIZE] Of Char;
  End;
  PMacBuf = ^TMacBuf;

Var
  LexFiles   : Array[1..MAX_INCLUDE_STACK] Of Text;
  LexLevel   : Integer;
  LexSaved   : Array[1..MAX_INCLUDE_STACK] Of Record
                 Ch   : Char;
                 Line : Integer;
                 Col  : Integer;
                 Name : TString;
                 Ef   : Boolean;
               End;
  LexName    : TString;    { Nom du fichier courant (messages) }
  LexHdr     : Array[1..MAX_INCLUDE_STACK] Of Boolean; { .H : directives seules }
  LexMac     : Array[1..MAX_INCLUDE_STACK] Of PMacBuf;  { OS2-Zero (demande 276) :
                                    expansion d'une macro (Nil : un fichier) }
  LexTokHide : TString;    { macros en cours au debut du jeton (',A,B,') }
  Os2Mode    : Boolean;    { OS2-Zero : cible OS/2 (symboles d'OS/2) }
  LexLine    : Integer;    { Numero de ligne courant }
  LexCol     : Integer;    { Colonne courante }
  LexChar    : Char;       { Caractere courant }
  LexEOF     : Boolean;    { True si fin de fichier atteinte }
  CurrToken  : TToken;     { Token courant }
  PeekToken  : TToken;     { Token en avance si peek actif }
  HasPeek    : Boolean;    { True si PeekToken est valide }

{ ----- Procedure OpenSourceFile ----- }
Procedure OpenSourceFile(Const FName : TString);
Begin
  LexLevel := 1;
  LexName := FName;
  LexHdr[1] := False;
  LexMac[1] := Nil;
  LexTokHide := '';
  {$I-}
  Assign(LexFiles[LexLevel], FName);
  Reset(LexFiles[LexLevel]);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Impossible d''ouvrir le fichier : ' + FName);

  LexLine := 1;
  LexCol := 0;
  LexEOF := False;
  HasPeek := False;

  { Lire le premier caractere }
  If Not Eof(LexFiles[LexLevel]) Then
  Begin
    Read(LexFiles[LexLevel], LexChar);
    LexCol := 1;
  End
  Else
  Begin
    LexChar := #0;
    LexEOF := True;
  End;
End;

{ ----- Procedure CloseSourceFile ----- }
Procedure CloseSourceFile;
Begin
  {$I-}
  While LexLevel > 1 Do
  Begin
    If LexMac[LexLevel] = Nil Then Close(LexFiles[LexLevel])
    Else Dispose(LexMac[LexLevel]);
    Dec(LexLevel);
  End;
  Close(LexFiles[LexLevel]);
  {$I+}
  If IOResult <> 0 Then ;
End;

{ ----- Procedure LexPushFile (OS2-Zero) ----- }
{ Ouvre un fichier inclus (#include, RCINCLUDE) : il est lu a partir du
  caractere courant ; a sa fin, la lecture reprend dans le fichier
  parent. }
Procedure LexPushFile(Const FName : TString);
Begin
  If LexLevel >= MAX_INCLUDE_STACK Then
    FatalError('Trop de fichiers inclus imbriques : ' + FName);
  LexSaved[LexLevel].Ch := LexChar;
  LexSaved[LexLevel].Line := LexLine;
  LexSaved[LexLevel].Col := LexCol;
  LexSaved[LexLevel].Name := LexName;
  Inc(LexLevel);
  LexMac[LexLevel] := Nil;
  {$I-}
  Assign(LexFiles[LexLevel], FName);
  Reset(LexFiles[LexLevel]);
  {$I+}
  If IOResult <> 0 Then
  Begin
    Dec(LexLevel);
    FatalError('Impossible d''ouvrir le fichier inclus : ' + FName);
  End;
  LexName := FName;
  LexLine := 1;
  LexCol := 0;
  If Not Eof(LexFiles[LexLevel]) Then
  Begin
    Read(LexFiles[LexLevel], LexChar);
    LexCol := 1;
  End
  Else
    LexChar := #10;
End;

{ ----- Function ReadChar ----- }
Function ReadChar : Char;
Begin
  If LexEOF Then
  Begin
    ReadChar := #0;
    Exit;
  End;

  ReadChar := LexChar;

  { OS2-Zero (demande 276) : texte d'une macro }
  If LexMac[LexLevel] <> Nil Then
  Begin
    If LexMac[LexLevel]^.Pos <= LexMac[LexLevel]^.Len Then
    Begin
      LexChar := LexMac[LexLevel]^.Txt[LexMac[LexLevel]^.Pos];
      Inc(LexMac[LexLevel]^.Pos);
      Exit;
    End;
    { fin de l'expansion : reprendre ou elle a commence }
    Dispose(LexMac[LexLevel]);
    LexMac[LexLevel] := Nil;
    Dec(LexLevel);
    LexEOF := LexSaved[LexLevel].Ef;
    LexChar := LexSaved[LexLevel].Ch;
    LexLine := LexSaved[LexLevel].Line;
    LexCol := LexSaved[LexLevel].Col;
    LexName := LexSaved[LexLevel].Name;
    Exit;
  End;

  { Fin d'un fichier inclus : reprendre dans le fichier parent }
  While (LexLevel > 1) And Eof(LexFiles[LexLevel]) Do
  Begin
    {$I-}
    Close(LexFiles[LexLevel]);
    {$I+}
    If IOResult <> 0 Then ;
    Dec(LexLevel);
    LexChar := LexSaved[LexLevel].Ch;
    LexLine := LexSaved[LexLevel].Line;
    LexCol := LexSaved[LexLevel].Col;
    LexName := LexSaved[LexLevel].Name;
    Exit;
  End;

  { Lire le caractere suivant }
  If Not Eof(LexFiles[LexLevel]) Then
  Begin
    Read(LexFiles[LexLevel], LexChar);
    If LexChar = #10 Then
    Begin
      Inc(LexLine);
      LexCol := 0;
    End
    Else If LexChar <> #13 Then
      Inc(LexCol);
  End
  Else
  Begin
    LexChar := #0;
    LexEOF := True;
  End;
End;

{ ----- Function PeekChar ----- }
Function PeekChar : Char;
Begin
  PeekChar := LexChar;
End;

{ ----- Procedure SkipWhitespace ----- }
Procedure SkipWhitespace;
Var
  C : Char;
Begin
  While Not LexEOF Do
  Begin
    C := PeekChar;
    If (C = ' ') Or (C = #9) Or (C = #13) Then
      ReadChar
    Else
      Exit;
  End;
End;

{ ----- Procedure SkipLineComment ----- }
Procedure SkipLineComment;
Var
  C : Char;
Begin
  { On a deja lu les // }
  While Not LexEOF Do
  Begin
    C := PeekChar;
    If (C = #10) Or (C = #13) Then
      Exit;
    ReadChar;
  End;
End;

{ ----- Procedure SkipBlockComment ----- }
Procedure SkipBlockComment;
Var
  C : Char;
Begin
  { On a deja lu le /* }
  While Not LexEOF Do
  Begin
    C := ReadChar;
    If (C = '*') And (PeekChar = '/') Then
    Begin
      ReadChar; { Consommer le / }
      Exit;
    End;
  End;
End;

{ ----- Function LexNumber ----- }
Function LexNumber : TToken;
Var
  Tok    : TToken;
  S      : TString;
  C      : Char;
  IsHex  : Boolean;
Begin
  Tok.Kind := TK_NUMBER;
  Tok.Line := LexLine;
  Tok.Col := LexCol;
  S := '';
  IsHex := False;

  C := PeekChar;

  { Verifier si c est un nombre hexadecimal 0x... }
  If C = '0' Then
  Begin
    S := S + ReadChar;
    C := PeekChar;
    If (C = 'x') Or (C = 'X') Then
    Begin
      S := S + ReadChar;
      IsHex := True;
      { Lire les chiffres hexadecimaux }
      While Not LexEOF Do
      Begin
        C := PeekChar;
        If ((C >= '0') And (C <= '9')) Or
           ((C >= 'A') And (C <= 'F')) Or
           ((C >= 'a') And (C <= 'f')) Then
          S := S + ReadChar
        Else
          Break;
      End;
    End;
  End;

  { Lire les chiffres decimaux si pas hexadecimal }
  If Not IsHex Then
  Begin
    While Not LexEOF Do
    Begin
      C := PeekChar;
      If (C >= '0') And (C <= '9') Then
        S := S + ReadChar
      Else
        Break;
    End;

    { Verifier le suffixe h ou H pour hexadecimal }
    C := PeekChar;
    If (C = 'h') Or (C = 'H') Then
    Begin
      S := S + ReadChar;
      IsHex := True;
    End;
  End;

  { OS2-Zero : suffixes L et U du C (0x80000000L, 2L) }
  Tok.IsLong := False;
  While (PeekChar = 'L') Or (PeekChar = 'l') Or (PeekChar = 'U') Or (PeekChar = 'u') Do
  Begin
    C := ReadChar;
    If (C = 'L') Or (C = 'l') Then Tok.IsLong := True;
  End;

  Tok.Value := S;
  Tok.IntVal := StrToInt(S);
  LexNumber := Tok;
End;

{ ----- Function LexString ----- }
Function LexString : TToken;
Var
  Tok   : TToken;
  S     : TString;
  C     : Char;
  Quote : Char;
  V, N  : Integer;
Begin
  Tok.Kind := TK_STRING;
  Tok.Line := LexLine;
  Tok.Col := LexCol;
  S := '';

  Quote := ReadChar; { Lire le guillemet ouvrant }

  While Not LexEOF Do
  Begin
    C := PeekChar;
    If C = Quote Then
    Begin
      ReadChar; { Consommer le guillemet fermant }
      { OS2-Zero : "" dans une chaine = un guillemet (comme le RC de
        Microsoft et celui d'OS/2) }
      If PeekChar = Quote Then
        S := S + ReadChar
      Else
        Break;
    End
    Else If C = '\' Then
    Begin
      { Sequence d echappement }
      ReadChar;
      C := ReadChar;
      Case C Of
        'n' : S := S + #10;
        't' : S := S + #9;
        'r' : S := S + #13;
        '\' : S := S + '\';
        '"' : S := S + '"';
        '''' : S := S + '''';
        'a' : S := S + #7;
        'b' : S := S + #8;
        { OS2-Zero : \xHH et \ooo (ex. "\x82" ou "\202" : e accent aigu
          en page de codes 850, dans un .RC ecrit en ASCII) }
        'x', 'X' :
        Begin
          V := 0;
          N := 0;
          While (N < 2) And (UpCase(PeekChar) In ['0'..'9', 'A'..'F']) Do
          Begin
            C := UpCase(ReadChar);
            If C <= '9' Then V := V * 16 + Ord(C) - 48 Else V := V * 16 + Ord(C) - 55;
            Inc(N);
          End;
          S := S + Chr(V And $FF);
        End;
        '0'..'7' :
        Begin
          V := Ord(C) - 48;
          N := 1;
          While (N < 3) And (PeekChar In ['0'..'7']) Do
          Begin
            V := V * 8 + Ord(ReadChar) - 48;
            Inc(N);
          End;
          S := S + Chr(V And $FF);
        End;
      Else
        S := S + C;
      End;
    End
    Else If (C = #10) Or (C = #13) Then
    Begin
      FatalError('Chaine non terminee a la ligne ' + IntToStr(LexLine));
    End
    Else
      S := S + ReadChar;
  End;

  Tok.Value := S;
  Tok.IntVal := 0;
  LexString := Tok;
End;

{ ----- Function LexIdent ----- }
Function LexIdent : TToken;
Var
  Tok : TToken;
  S   : TString;
  C   : Char;
  SUp : TString;
Begin
  Tok.Kind := TK_IDENT;
  Tok.Line := LexLine;
  Tok.Col := LexCol;
  S := '';

  While Not LexEOF Do
  Begin
    C := PeekChar;
    If ((C >= 'A') And (C <= 'Z')) Or
       ((C >= 'a') And (C <= 'z')) Or
       ((C >= '0') And (C <= '9')) Or
       (C = '_') Then
      S := S + ReadChar
    Else
      Break;
  End;

  Tok.Value := S;
  Tok.IntVal := 0;

  { Verifier les mots-cles speciaux }
  SUp := UpCaseStr(S);
  If SUp = 'BEGIN' Then
    Tok.Kind := TK_BEGIN
  Else If SUp = 'END' Then
    Tok.Kind := TK_END
  Else If SUp = 'NOT' Then
    Tok.Kind := TK_NOT;

  LexIdent := Tok;
End;

{ ----- Declarations anticipees (OS2-Zero) ----- }
{ Le preprocesseur (TODO 21) et la substitution des symboles sont
  branches sur le lexer : une ligne qui commence par # est une directive
  traitee ici (#include, #define, #undef, #ifdef, #ifndef, #if, #elif,
  #else, #endif, #pragma...), les lignes d'un bloc conditionnel inactif
  sont sautees, et un identificateur defini par #define (ou, pour la
  cible OS/2, un symbole d'OS/2 connu : WS_VISIBLE, FCF_TITLEBAR...)
  devient le nombre ou la chaine qu'il represente. }
Function IsPreprocessorActive : Boolean; Forward;
Procedure LexDirective(Const ALine : TString); Forward;
Procedure LexSubstitute(Var Tok : TToken); Forward;

{ ----- Procedure LexReadLine (OS2-Zero) ----- }
{ Lit le reste de la ligne courante (sans le saut de ligne) ; une barre
  oblique inverse en fin de ligne la prolonge. }
Function LexReadLine : TString;
Var
  S : TString;
  C : Char;
Begin
  S := '';
  While (Not LexEOF) And (PeekChar <> #10) Do
  Begin
    C := ReadChar;
    If (C = '\') And ((PeekChar = #13) Or (PeekChar = #10)) Then
    Begin
      While PeekChar = #13 Do ReadChar;
      If PeekChar = #10 Then ReadChar;
      C := ' ';
    End;
    If (C <> #13) And (Length(S) < 255) Then S := S + C;
  End;
  LexReadLine := S;
End;

{ ----- Macros (OS2-Zero, demande 276) ----- }
{ Un identificateur defini par #define est developpe ici, dans le
  lexer, avant l'analyse : son texte (apres remplacement des parametres
  pour une macro F(a,b)) est empile comme un petit fichier et relu ; les
  macros qu'il contient sont developpees a leur tour (sauf celles deja
  en cours : ensemble Hide, comme les ensembles caches du C). Une
  constante dont la valeur n'est faite que de nombres et d'autres
  constantes numeriques reste traitee par LexSubstitute (un nombre,
  avec le suffixe L) ; une chaine "..." aussi. #x (parametre mis entre
  guillemets) et a ## b (collage) sont compris. }
Function FindDefine(Const AName : TString) : Integer; Forward;
Function EvalCExpr(Const S : TString; Var V : LongInt; Var Unknown : Boolean) : Boolean; Forward;
Procedure Warning(Const Msg : TString); Forward;

Const
  MAC_MAXARGS = 16;

Type
  TMacArgs = Array[1..MAC_MAXARGS] Of TString;

Function MacIsIdCh(C : Char; First : Boolean) : Boolean;
Begin
  MacIsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
               (C = '_') Or ((Not First) And (C >= '0') And (C <= '9'));
End;

{ valeur faite de nombres et de constantes numeriques (sans symbole
  d'OS/2 ou de Windows, sans macro a parametres) ? }
Function MacIsNumeric(Const V : TString; Depth : Integer) : Boolean;
Var
  I, K : Integer;
  Id   : TString;
Begin
  MacIsNumeric := False;
  If (Depth > 16) Or (Trim(V) = '') Then Exit;
  I := 1;
  While I <= Length(V) Do
  Begin
    If (V[I] = '"') Or (V[I] = '''') Then Exit;
    If (V[I] >= '0') And (V[I] <= '9') Then
    Begin
      While (I <= Length(V)) And MacIsIdCh(V[I], False) Do Inc(I);
    End
    Else If MacIsIdCh(V[I], True) Then
    Begin
      Id := '';
      While (I <= Length(V)) And MacIsIdCh(V[I], False) Do
      Begin
        Id := Id + V[I];
        Inc(I);
      End;
      K := FindDefine(Id);
      If K = 0 Then Exit;
      If DefineEntries[K].Params <> '' Then Exit;
      If Not MacIsNumeric(DefineEntries[K].Value, Depth + 1) Then Exit;
    End
    Else
      Inc(I);
  End;
  MacIsNumeric := True;
End;

{ ajoute un caractere au tampon d'expansion }
Procedure MacPut(B : PMacBuf; C : Char);
Begin
  If B^.Len < MAC_BUFSIZE Then
  Begin
    Inc(B^.Len);
    B^.Txt[B^.Len] := C;
  End;
End;

Procedure MacPutS(B : PMacBuf; Const S : TString);
Var I : Integer;
Begin
  For I := 1 To Length(S) Do MacPut(B, S[I]);
End;

{ retire les espaces de fin du tampon (avant ##) }
Procedure MacTrimEnd(B : PMacBuf);
Begin
  While (B^.Len > 0) And ((B^.Txt[B^.Len] = ' ') Or (B^.Txt[B^.Len] = #9)) Do Dec(B^.Len);
End;

{ texte d'une macro : Body ou les parametres (Params = '(a,b)') sont
  remplaces par les arguments }
Procedure MacExpandBody(Const Body, Params : TString; Const Args : TMacArgs;
                        NArgs : Integer; B : PMacBuf);
Var
  PNames      : TMacArgs;
  NP, I, J, K : Integer;
  Id, A       : TString;
  Str         : Boolean;
  Q           : Char;

  Function ParamIndex(Const N : TString) : Integer;
  Var M : Integer;
  Begin
    ParamIndex := 0;
    For M := 1 To NP Do
      If PNames[M] = N Then
      Begin
        ParamIndex := M;
        Exit;
      End;
  End;

Begin
  { noms des parametres }
  NP := 0;
  Id := '';
  For I := 2 To Length(Params) Do
  Begin
    If (Params[I] = ',') Or (Params[I] = ')') Then
    Begin
      If (Trim(Id) <> '') And (NP < MAC_MAXARGS) Then
      Begin
        Inc(NP);
        PNames[NP] := Trim(Id);
      End;
      Id := '';
    End
    Else
      Id := Id + Params[I];
  End;
  I := 1;
  While I <= Length(Body) Do
  Begin
    If (Body[I] = '"') Or (Body[I] = '''') Then
    Begin
      Q := Body[I];
      MacPut(B, Q);
      Inc(I);
      While (I <= Length(Body)) And (Body[I] <> Q) Do
      Begin
        If (Body[I] = '\') And (I < Length(Body)) Then
        Begin
          MacPut(B, Body[I]);
          Inc(I);
        End;
        MacPut(B, Body[I]);
        Inc(I);
      End;
      If I <= Length(Body) Then MacPut(B, Body[I]);
      Inc(I);
    End
    Else If (Body[I] = '#') And (I < Length(Body)) And (Body[I + 1] = '#') Then
    Begin
      { collage : a ## b }
      MacTrimEnd(B);
      Inc(I, 2);
      While (I <= Length(Body)) And ((Body[I] = ' ') Or (Body[I] = #9)) Do Inc(I);
    End
    Else If Body[I] = '#' Then
    Begin
      { #x : argument entre guillemets }
      J := I + 1;
      While (J <= Length(Body)) And ((Body[J] = ' ') Or (Body[J] = #9)) Do Inc(J);
      Id := '';
      While (J <= Length(Body)) And MacIsIdCh(Body[J], Id = '') Do
      Begin
        Id := Id + Body[J];
        Inc(J);
      End;
      K := ParamIndex(Id);
      If K > 0 Then
      Begin
        If K <= NArgs Then A := Args[K] Else A := '';
        MacPut(B, '"');
        For J := 1 To Length(A) Do
        Begin
          If (A[J] = '"') Or (A[J] = '\') Then MacPut(B, '\');
          MacPut(B, A[J]);
        End;
        MacPut(B, '"');
        I := I + 1;
        While (I <= Length(Body)) And ((Body[I] = ' ') Or (Body[I] = #9)) Do Inc(I);
        I := I + Length(Id);
      End
      Else
      Begin
        MacPut(B, '#');
        Inc(I);
      End;
    End
    Else If MacIsIdCh(Body[I], True) Then
    Begin
      Id := '';
      While (I <= Length(Body)) And MacIsIdCh(Body[I], False) Do
      Begin
        Id := Id + Body[I];
        Inc(I);
      End;
      K := ParamIndex(Id);
      If K > 0 Then
      Begin
        If K <= NArgs Then MacPutS(B, Args[K]);
      End
      Else
        MacPutS(B, Id);
    End
    Else If (Body[I] >= '0') And (Body[I] <= '9') Then
    Begin
      While (I <= Length(Body)) And MacIsIdCh(Body[I], False) Do
      Begin
        MacPut(B, Body[I]);
        Inc(I);
      End;
    End
    Else
    Begin
      Str := (Body[I] = #9) Or (Body[I] = #10) Or (Body[I] = #13);
      If Str Then MacPut(B, ' ') Else MacPut(B, Body[I]);
      Inc(I);
    End;
  End;
End;

{ separe les arguments d'un appel 'a, (b, c), "d,e"' (le texte entre
  les parentheses) }
Procedure MacSplitArgs(Const S : TString; Var Args : TMacArgs; Var NArgs : Integer);
Var
  I, Depth : Integer;
  Cur      : TString;
  Q        : Char;
Begin
  NArgs := 0;
  Cur := '';
  Depth := 0;
  I := 1;
  While I <= Length(S) Do
  Begin
    If (S[I] = '"') Or (S[I] = '''') Then
    Begin
      Q := S[I];
      Cur := Cur + Q;
      Inc(I);
      While (I <= Length(S)) And (S[I] <> Q) Do
      Begin
        If (S[I] = '\') And (I < Length(S)) Then
        Begin
          Cur := Cur + S[I];
          Inc(I);
        End;
        Cur := Cur + S[I];
        Inc(I);
      End;
      If I <= Length(S) Then Cur := Cur + S[I];
    End
    Else If S[I] = '(' Then
    Begin
      Inc(Depth);
      Cur := Cur + S[I];
    End
    Else If S[I] = ')' Then
    Begin
      Dec(Depth);
      Cur := Cur + S[I];
    End
    Else If (S[I] = ',') And (Depth = 0) Then
    Begin
      If NArgs < MAC_MAXARGS Then
      Begin
        Inc(NArgs);
        Args[NArgs] := Trim(Cur);
      End;
      Cur := '';
    End
    Else
      Cur := Cur + S[I];
    Inc(I);
  End;
  If (Trim(Cur) <> '') Or (NArgs > 0) Then
    If NArgs < MAC_MAXARGS Then
    Begin
      Inc(NArgs);
      Args[NArgs] := Trim(Cur);
    End;
End;

{ nombre de parametres d'une liste '(a,b)' }
Function MacParamCount(Const Params : TString) : Integer;
Var I, N : Integer;
Begin
  N := 0;
  If Trim(Copy(Params, 2, Length(Params) - 2)) <> '' Then
  Begin
    N := 1;
    For I := 1 To Length(Params) Do
      If Params[I] = ',' Then Inc(N);
  End;
  MacParamCount := N;
End;

{ empile le texte d'une expansion (lu avant le caractere courant) }
Procedure LexPushMacro(B : PMacBuf);
Begin
  If (B^.Len = 0) Or (LexLevel >= MAX_INCLUDE_STACK) Then
  Begin
    If B^.Len > 0 Then Warning('Macros imbriquees trop profondement');
    Dispose(B);
    Exit;
  End;
  LexSaved[LexLevel].Ch := LexChar;
  LexSaved[LexLevel].Line := LexLine;
  LexSaved[LexLevel].Col := LexCol;
  LexSaved[LexLevel].Name := LexName;
  LexSaved[LexLevel].Ef := LexEOF;
  Inc(LexLevel);
  LexMac[LexLevel] := B;
  LexHdr[LexLevel] := False;
  LexEOF := False;
  LexChar := B^.Txt[1];
  B^.Pos := 2;
End;

{ developpe l'identificateur Name s'il est une macro : rend True si son
  texte a ete empile (ou s'il est vide), False s'il reste tel quel }
Function LexTryMacro(Const Name : TString) : Boolean;
Var
  K, NArgs, Depth : Integer;
  Body, Params    : TString;
  ArgTxt          : TString;
  Args            : TMacArgs;
  B               : PMacBuf;
  C, Q            : Char;
  V               : LongInt;
  Unk             : Boolean;
Begin
  LexTryMacro := False;
  K := FindDefine(Name);
  If K = 0 Then Exit;
  If Pos(',' + UpCaseStr(Name) + ',', LexTokHide) > 0 Then Exit;
  Body := Trim(DefineEntries[K].Value);
  Params := DefineEntries[K].Params;
  NArgs := 0;
  If Params = '' Then
  Begin
    { constante : nombre ou chaine -> LexSubstitute }
    If (Length(Body) >= 2) And (Body[1] = '"') And (Body[Length(Body)] = '"') And
       (Pos('"', Copy(Body, 2, Length(Body) - 2)) = 0) Then Exit;
    If MacIsNumeric(Body, 0) Then
    Begin
      Unk := False;
      If EvalCExpr(Body, V, Unk) And Not Unk Then Exit;
    End;
  End
  Else
  Begin
    { macro a parametres : il faut une parenthese ouvrante }
    While (Not LexEOF) And ((PeekChar = ' ') Or (PeekChar = #9)) Do ReadChar;
    If PeekChar <> '(' Then Exit;
    ReadChar;
    ArgTxt := '';
    Depth := 0;
    While True Do
    Begin
      If LexEOF Then
      Begin
        Warning('Appel de la macro ' + Name + ' sans parenthese fermante');
        Break;
      End;
      C := ReadChar;
      If (C = '"') Or (C = '''') Then
      Begin
        Q := C;
        ArgTxt := ArgTxt + C;
        While (Not LexEOF) And (PeekChar <> Q) And (PeekChar <> #10) Do
        Begin
          C := ReadChar;
          ArgTxt := ArgTxt + C;
          If (C = '\') And (Not LexEOF) Then ArgTxt := ArgTxt + ReadChar;
        End;
        If PeekChar = Q Then ArgTxt := ArgTxt + ReadChar;
      End
      Else If C = '(' Then
      Begin
        Inc(Depth);
        ArgTxt := ArgTxt + C;
      End
      Else If C = ')' Then
      Begin
        If Depth = 0 Then Break;
        Dec(Depth);
        ArgTxt := ArgTxt + C;
      End
      Else If (C = #10) Or (C = #13) Or (C = #9) Then
        ArgTxt := ArgTxt + ' '
      Else
        ArgTxt := ArgTxt + C;
    End;
    MacSplitArgs(ArgTxt, Args, NArgs);
    If NArgs <> MacParamCount(Params) Then
      Warning('Macro ' + Name + ' : ' + IntToStr(MacParamCount(Params)) +
              ' parametre(s) attendu(s), ' + IntToStr(NArgs) + ' donne(s)');
  End;
  New(B);
  B^.Len := 0;
  B^.Pos := 1;
  If LexTokHide = '' Then B^.Hide := ',' + UpCaseStr(Name) + ','
  Else B^.Hide := LexTokHide + UpCaseStr(Name) + ',';
  MacExpandBody(Body, Params, Args, NArgs, B);
  { le texte est suivi d'un espace : pas de collage avec ce qui suit }
  MacPut(B, ' ');
  LexPushMacro(B);
  LexTryMacro := True;
End;

{ ----- Function NextToken ----- }
Function NextToken : TToken;
Var
  Tok      : TToken;
  C        : Char;
  C2       : Char;
  Again    : Boolean;  { OS2-Zero : s'appelait Continue, que OS2PC lit
                         comme l'instruction Continue (boucle sans fin) }
  DirLine  : TString;
Begin
  { Verifier si on a un token en avance }
  If HasPeek Then
  Begin
    CurrToken := PeekToken;
    HasPeek := False;
    NextToken := CurrToken;
    Exit;
  End;

  { Initialiser le token }
  Tok.Kind := TK_EOF;
  Tok.Value := '';
  Tok.IntVal := 0;
  Tok.Line := LexLine;
  Tok.Col := LexCol;
  Tok.IsLong := False;

  { Boucle pour sauter les commentaires }
  Again := True;
  While Again Do
  Begin
    Again := False;

    { Sauter les espaces }
    SkipWhitespace;

    If LexEOF Then
    Begin
      CurrToken := Tok;
      NextToken := Tok;
      Exit;
    End;

    Tok.Line := LexLine;
    Tok.Col := LexCol;
    C := PeekChar;

    { OS2-Zero : directive du preprocesseur (ligne commencant par #) }
    If C = '#' Then
    Begin
      DirLine := LexReadLine;
      LexDirective(DirLine);
      Again := True;
    End
    { OS2-Zero : bloc conditionnel inactif : sauter la ligne }
    Else If (Not IsPreprocessorActive) Or LexHdr[LexLevel] Then
    Begin
      DirLine := LexReadLine;
      If PeekChar = #10 Then ReadChar;
      Again := True;
    End;
    If Again Then
      { recommencer la boucle }
    Else
    Begin

    { Nouvelle ligne }
    If C = #10 Then
    Begin
      Tok.Kind := TK_NEWLINE;
      Tok.Value := ReadChar;
      CurrToken := Tok;
      NextToken := Tok;
      Exit;
    End;

    { Commentaire // ou /* }
    If C = '/' Then
    Begin
      ReadChar;
      C2 := PeekChar;
      If C2 = '/' Then
      Begin
        ReadChar;
        SkipLineComment;
        Again := True;
      End
      Else If C2 = '*' Then
      Begin
        ReadChar;
        SkipBlockComment;
        Again := True;
      End
      Else
      Begin
        { C est juste un / (rare en RC) }
        Tok.Kind := TK_IDENT;
        Tok.Value := '/';
        CurrToken := Tok;
        NextToken := Tok;
        Exit;
      End;
    End;
    End;
  End;

  { Preprocesseur # }
  C := PeekChar;
  If C = '#' Then
  Begin
    Tok.Kind := TK_PREPROCESSOR;
    Tok.Value := ReadChar;
    { Lire le nom de la directive }
    While Not LexEOF Do
    Begin
      C := PeekChar;
      If ((C >= 'A') And (C <= 'Z')) Or
         ((C >= 'a') And (C <= 'z')) Or
         (C = '_') Then
        Tok.Value := Tok.Value + ReadChar
      Else
        Break;
    End;
    CurrToken := Tok;
    NextToken := Tok;
    Exit;
  End;

  { Nombre }
  If (C >= '0') And (C <= '9') Then
  Begin
    Tok := LexNumber;
    CurrToken := Tok;
    NextToken := Tok;
    Exit;
  End;

  { Chaine }
  If (C = '"') Or (C = '''') Then
  Begin
    Tok := LexString;
    CurrToken := Tok;
    NextToken := Tok;
    Exit;
  End;

  { Identifiant }
  If ((C >= 'A') And (C <= 'Z')) Or
     ((C >= 'a') And (C <= 'z')) Or
     (C = '_') Then
  Begin
    { OS2-Zero (demande 276) : macros en cours au debut du jeton }
    If LexMac[LexLevel] <> Nil Then LexTokHide := LexMac[LexLevel]^.Hide
    Else LexTokHide := '';
    Tok := LexIdent;
    Tok.IsLong := False;
    { OS2-Zero : macro (texte relu), symbole defini (#define), symboles
      d'OS/2 }
    If (Tok.Kind = TK_IDENT) And LexTryMacro(Tok.Value) Then
    Begin
      Tok := NextToken;
      CurrToken := Tok;
      NextToken := Tok;
      Exit;
    End;
    If Tok.Kind = TK_IDENT Then
      LexSubstitute(Tok);
    CurrToken := Tok;
    NextToken := Tok;
    Exit;
  End;

  { Ponctuation et operateurs }
  Case C Of
    ',' :
    Begin
      Tok.Kind := TK_COMMA;
      Tok.Value := ReadChar;
    End;
    '(' :
    Begin
      Tok.Kind := TK_LPAREN;
      Tok.Value := ReadChar;
    End;
    ')' :
    Begin
      Tok.Kind := TK_RPAREN;
      Tok.Value := ReadChar;
    End;
    '{' :
    Begin
      Tok.Kind := TK_LBRACE;
      Tok.Value := ReadChar;
    End;
    '}' :
    Begin
      Tok.Kind := TK_RBRACE;
      Tok.Value := ReadChar;
    End;
    '|' :
    Begin
      Tok.Kind := TK_PIPE;
      Tok.Value := ReadChar;
    End;
    '+' :
    Begin
      Tok.Kind := TK_PLUS;
      Tok.Value := ReadChar;
    End;
    '-' :
    Begin
      Tok.Kind := TK_MINUS;
      Tok.Value := ReadChar;
    End;
    '~' :
    Begin
      Tok.Kind := TK_NOT;
      Tok.Value := ReadChar;
    End;
    ':' :
    Begin
      Tok.Kind := TK_COLON;
      Tok.Value := ReadChar;
    End;
  Else
    { Caractere inconnu - le sauter }
    Tok.Kind := TK_CHAR;
    Tok.Value := ReadChar;
  End;

  CurrToken := Tok;
  NextToken := Tok;
End;

{ ----- Function PeekTokenFn ----- }
Function PeekTokenFn : TToken;
Begin
  If Not HasPeek Then
  Begin
    PeekToken := NextToken;
    HasPeek := True;
  End;
  PeekTokenFn := PeekToken;
End;

{ ============================================================
  TODO 04 : PARSER RC (ANALYSE SYNTAXIQUE)
  ============================================================ }

{ ----- Type TStatementKind ----- }
Type
  TStatementKind = (
    ST_INCLUDE,       { #include }
    ST_DEFINE,        { #define }
    ST_UNDEF,         { #undef }
    ST_IFDEF,         { #ifdef }
    ST_IFNDEF,        { #ifndef }
    ST_ELSE,          { #else }
    ST_ENDIF,         { #endif }
    ST_PRAGMA,        { #pragma }
    ST_LANGUAGE,      { LANGUAGE }
    ST_STRINGTABLE,   { STRINGTABLE }
    ST_ACCELERATORS,  { ACCELERATORS }
    ST_MENU,          { MENU }
    ST_MENUEX,        { MENUEX }
    ST_DIALOG,        { DIALOG }
    ST_DIALOGEX,      { DIALOGEX }
    ST_VERSIONINFO,   { VERSIONINFO }
    ST_ICON,          { ICON }
    ST_CURSOR,        { CURSOR }
    ST_BITMAP,        { BITMAP }
    ST_FONT,          { FONT }
    ST_RCDATA,        { RCDATA }
    ST_MESSAGETABLE,  { MESSAGETABLE }
    ST_MANIFEST,      { MANIFEST }
    ST_HTML,          { HTML }
    ST_USER_TYPE      { Type utilisateur }
  );

{ ----- Type TResourceId ----- }
Type
  TResourceId = Record
    IsNumeric : Boolean;   { True si ID numerique, False si chaine }
    NumId     : LongInt;   { ID numerique }
    StrId     : TString;   { ID chaine }
  End;

{ ----- Variables globales du parser ----- }
Var
  ParseError     : Boolean;    { True si une erreur de parsing s est produite }
  ParseErrorMsg  : TString;    { Message d erreur }

{ ----- Procedure SyntaxError ----- }
Procedure SyntaxError(Const Msg : TString);
Begin
  ParseError := True;
  ParseErrorMsg := Msg;
  WriteLn('Erreur de syntaxe ligne ', LexLine, ' col ', LexCol, ': ', Msg);
End;

{ ----- Function ExpectToken ----- }
Function ExpectToken(Kind : TTokenKind) : TToken;
Var
  Tok : TToken;
Begin
  Tok := NextToken;
  If Tok.Kind <> Kind Then
  Begin
    SyntaxError('Token inattendu: ' + Tok.Value);
  End;
  ExpectToken := Tok;
End;

{ ----- Function ExpectIdent ----- }
Function ExpectIdent : TString;
Var
  Tok : TToken;
Begin
  Tok := NextToken;
  If Tok.Kind <> TK_IDENT Then
  Begin
    SyntaxError('Identifiant attendu, trouve: ' + Tok.Value);
    ExpectIdent := '';
  End
  Else
    ExpectIdent := Tok.Value;
End;

{ ----- Function ExpectNumber ----- }
Function ExpectNumber : LongInt;
Var
  Tok : TToken;
Begin
  Tok := NextToken;
  If Tok.Kind <> TK_NUMBER Then
  Begin
    SyntaxError('Nombre attendu, trouve: ' + Tok.Value);
    ExpectNumber := 0;
  End
  Else
    ExpectNumber := Tok.IntVal;
End;

{ ----- Function ExpectString ----- }
Function ExpectString : TString;
Var
  Tok : TToken;
Begin
  Tok := NextToken;
  If Tok.Kind <> TK_STRING Then
  Begin
    SyntaxError('Chaine attendue, trouvee: ' + Tok.Value);
    ExpectString := '';
  End
  Else
    ExpectString := Tok.Value;
End;

{ ----- Forward declaration pour ParseExpression ----- }
Function ParseExpression : LongInt; Forward;

{ ----- Forward declarations pour ParseStatement ----- }
Function ParseMemoryOptions : Word; Forward;
Procedure SkipNewlines; Forward;
Procedure ParseStringTable; Forward;
Function ResolveResourcePath(Const FileName : TString) : TString; Forward;
Procedure WriteIcon(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const FileName : TString;
  MemFlags : Word; LangId : Word); Forward;
Procedure WriteCursor(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const FileName : TString;
  MemFlags : Word; LangId : Word); Forward;
Procedure WriteBitmap(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const AFileName : TString;
  MemFlags : Word; LangId : Word); Forward;
Procedure WriteManifest(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const AFileName : TString;
  MemFlags : Word; LangId : Word); Forward;
Procedure ParseRCData(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString); Forward;
Procedure ParseVersionInfo(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word); Forward;
Procedure ParseDialog(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; IsEx : Boolean); Forward;
Procedure WriteDialog(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word); Forward;
Procedure ParseMenu(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word); Forward;
Procedure WriteMenu(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word); Forward;
Procedure ParseAccelerators(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word); Forward;
Procedure WriteAccelerators(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word); Forward;

{ ----- Function ParsePrimaryExpr ----- }
Function ParsePrimaryExpr : LongInt;
Var
  Tok : TToken;
  Val : LongInt;
Begin
  Tok := PeekTokenFn;

  If Tok.Kind = TK_NUMBER Then
  Begin
    Tok := NextToken;
    ParsePrimaryExpr := Tok.IntVal;
  End
  Else If Tok.Kind = TK_IDENT Then
  Begin
    Tok := NextToken;
    { Les identifiants sont traites comme 0 pour l instant }
    { Dans une impl complete, on chercherait dans les defines }
    ParsePrimaryExpr := 0;
  End
  Else If Tok.Kind = TK_LPAREN Then
  Begin
    Tok := NextToken; { Consommer ( }
    Val := ParseExpression;
    ExpectToken(TK_RPAREN); { Attendre ) }
    ParsePrimaryExpr := Val;
  End
  Else If Tok.Kind = TK_NOT Then
  Begin
    Tok := NextToken; { Consommer NOT ou ~ }
    Val := ParsePrimaryExpr;
    ParsePrimaryExpr := Not Val;
  End
  Else If Tok.Kind = TK_MINUS Then
  Begin
    Tok := NextToken; { Consommer - }
    Val := ParsePrimaryExpr;
    ParsePrimaryExpr := -Val;
  End
  Else
  Begin
    SyntaxError('Expression attendue, trouvee: ' + Tok.Value);
    ParsePrimaryExpr := 0;
  End;
End;

{ ----- Function ParseExpression ----- }
Function ParseExpression : LongInt;
Var
  Left  : LongInt;
  Right : LongInt;
  Tok   : TToken;
Begin
  Left := ParsePrimaryExpr;

  { Verifier les operateurs binaires }
  Tok := PeekTokenFn;
  While (Tok.Kind = TK_PLUS) Or (Tok.Kind = TK_MINUS) Or (Tok.Kind = TK_PIPE) Do
  Begin
    Tok := NextToken; { Consommer l operateur }
    Right := ParsePrimaryExpr;

    Case Tok.Kind Of
      TK_PLUS  : Left := Left + Right;
      TK_MINUS : Left := Left - Right;
      TK_PIPE  : Left := Left Or Right;
    End;

    Tok := PeekTokenFn;
  End;

  ParseExpression := Left;
End;

{ ----- Function ParseResourceId ----- }
Function ParseResourceId : TResourceId;
Var
  Tok : TToken;
  Res : TResourceId;
Begin
  Tok := PeekTokenFn;

  If Tok.Kind = TK_NUMBER Then
  Begin
    Tok := NextToken;
    Res.IsNumeric := True;
    Res.NumId := Tok.IntVal;
    Res.StrId := '';
  End
  Else If Tok.Kind = TK_STRING Then
  Begin
    Tok := NextToken;
    Res.IsNumeric := False;
    Res.NumId := 0;
    Res.StrId := Tok.Value;
  End
  Else If Tok.Kind = TK_IDENT Then
  Begin
    Tok := NextToken;
    Res.IsNumeric := False;
    Res.NumId := 0;
    Res.StrId := Tok.Value;
  End
  Else
  Begin
    SyntaxError('ID de ressource attendu, trouve: ' + Tok.Value);
    Res.IsNumeric := True;
    Res.NumId := 0;
    Res.StrId := '';
  End;

  ParseResourceId := Res;
End;

{ ----- Function IsRCKeyword ----- }
Function IsRCKeyword(Const Ident : TString) : Boolean;
Var
  U : TString;
Begin
  U := UpCaseStr(Ident);
  IsRCKeyword :=
    (U = 'ACCELERATORS') Or
    (U = 'ALT') Or
    (U = 'ASCII') Or
    (U = 'AUTO3STATE') Or
    (U = 'AUTOCHECKBOX') Or
    (U = 'AUTORADIOBUTTON') Or
    (U = 'BEGIN') Or
    (U = 'BITMAP') Or
    (U = 'BLOCK') Or
    (U = 'CAPTION') Or
    (U = 'CHARACTERISTICS') Or
    (U = 'CHECKBOX') Or
    (U = 'CLASS') Or
    (U = 'COMBOBOX') Or
    (U = 'CONTROL') Or
    (U = 'CTEXT') Or
    (U = 'CURSOR') Or
    (U = 'DEFPUSHBUTTON') Or
    (U = 'DIALOG') Or
    (U = 'DIALOGEX') Or
    (U = 'DISCARDABLE') Or
    (U = 'EDITTEXT') Or
    (U = 'END') Or
    (U = 'EXSTYLE') Or
    (U = 'FILEFLAGS') Or
    (U = 'FILEFLAGSMASK') Or
    (U = 'FILEOS') Or
    (U = 'FILESUBTYPE') Or
    (U = 'FILETYPE') Or
    (U = 'FILEVERSION') Or
    (U = 'FIXED') Or
    (U = 'FONT') Or
    (U = 'GRAYED') Or
    (U = 'GROUPBOX') Or
    (U = 'HELP') Or
    (U = 'HTML') Or
    (U = 'ICON') Or
    (U = 'IMPURE') Or
    (U = 'INACTIVE') Or
    (U = 'LANGUAGE') Or
    (U = 'LISTBOX') Or
    (U = 'LOADONCALL') Or
    (U = 'LTEXT') Or
    (U = 'MANIFEST') Or
    (U = 'MENU') Or
    (U = 'MENUBARBREAK') Or
    (U = 'MENUBREAK') Or
    (U = 'MENUEX') Or
    (U = 'MENUITEM') Or
    (U = 'MESSAGETABLE') Or
    (U = 'MOVEABLE') Or
    (U = 'NOINVERT') Or
    (U = 'NOT') Or
    (U = 'POPUP') Or
    (U = 'PRELOAD') Or
    (U = 'PRODUCTVERSION') Or
    (U = 'PURE') Or
    (U = 'PUSHBOX') Or
    (U = 'PUSHBUTTON') Or
    (U = 'RADIOBUTTON') Or
    (U = 'RCDATA') Or
    (U = 'RTEXT') Or
    (U = 'SCROLLBAR') Or
    (U = 'SEPARATOR') Or
    (U = 'SHIFT') Or
    (U = 'STATE3') Or
    (U = 'STRINGTABLE') Or
    (U = 'STYLE') Or
    (U = 'VALUE') Or
    (U = 'VERSION') Or
    (U = 'VERSIONINFO') Or
    (U = 'VIRTKEY');
End;

{ ----- Function GetStatementKind ----- }
Function GetStatementKind(Const Ident : TString) : TStatementKind;
Var
  U : TString;
Begin
  U := UpCaseStr(Ident);
  If U = 'STRINGTABLE' Then
    GetStatementKind := ST_STRINGTABLE
  Else If U = 'ACCELERATORS' Then
    GetStatementKind := ST_ACCELERATORS
  Else If U = 'MENU' Then
    GetStatementKind := ST_MENU
  Else If U = 'MENUEX' Then
    GetStatementKind := ST_MENUEX
  Else If U = 'DIALOG' Then
    GetStatementKind := ST_DIALOG
  Else If U = 'DIALOGEX' Then
    GetStatementKind := ST_DIALOGEX
  Else If U = 'VERSIONINFO' Then
    GetStatementKind := ST_VERSIONINFO
  Else If U = 'ICON' Then
    GetStatementKind := ST_ICON
  Else If U = 'CURSOR' Then
    GetStatementKind := ST_CURSOR
  Else If U = 'BITMAP' Then
    GetStatementKind := ST_BITMAP
  Else If U = 'FONT' Then
    GetStatementKind := ST_FONT
  Else If U = 'RCDATA' Then
    GetStatementKind := ST_RCDATA
  Else If U = 'MESSAGETABLE' Then
    GetStatementKind := ST_MESSAGETABLE
  Else If U = 'MANIFEST' Then
    GetStatementKind := ST_MANIFEST
  Else If U = 'HTML' Then
    GetStatementKind := ST_HTML
  Else If U = 'LANGUAGE' Then
    GetStatementKind := ST_LANGUAGE
  Else
    GetStatementKind := ST_USER_TYPE;
End;

{ ----- Procedure SkipToEndBlock ----- }
Procedure SkipToEndBlock;
Var
  Tok   : TToken;
  Depth : Integer;
Begin
  Depth := 1;
  While (Depth > 0) And (Not ParseError) Do
  Begin
    Tok := NextToken;
    If Tok.Kind = TK_EOF Then
    Begin
      SyntaxError('Fin de fichier inattendue dans un bloc');
      Exit;
    End
    Else If Tok.Kind = TK_BEGIN Then
      Inc(Depth)
    Else If Tok.Kind = TK_END Then
      Dec(Depth);
  End;
End;

{ ----- Procedure ParsePreprocessor ----- }
Procedure ParsePreprocessor(Const Directive : TString);
Var
  D   : TString;
  Tok : TToken;
Begin
  D := UpCaseStr(Directive);

  If D = '#INCLUDE' Then
  Begin
    { Lire le nom de fichier }
    Tok := NextToken;
    If (Tok.Kind = TK_STRING) Or (Tok.Kind = TK_IDENT) Then
    Begin
      { TODO: implementer l inclusion de fichiers }
    End;
  End
  Else If D = '#DEFINE' Then
  Begin
    { Lire l identifiant et eventuellement la valeur }
    Tok := NextToken;
    If Tok.Kind = TK_IDENT Then
    Begin
      { TODO: implementer les defines }
    End;
  End
  Else If D = '#UNDEF' Then
  Begin
    Tok := NextToken;
    { TODO: implementer undef }
  End
  Else If D = '#IFDEF' Then
  Begin
    Tok := NextToken;
    { TODO: implementer ifdef }
  End
  Else If D = '#IFNDEF' Then
  Begin
    Tok := NextToken;
    { TODO: implementer ifndef }
  End
  Else If D = '#ELSE' Then
  Begin
    { TODO: implementer else }
  End
  Else If D = '#ENDIF' Then
  Begin
    { TODO: implementer endif }
  End
  Else If D = '#PRAGMA' Then
  Begin
    { Ignorer le reste de la ligne }
    Tok := NextToken;
  End;
End;

{ ----- Procedure ParseStatement ----- }
Procedure ParseStatement;
Var
  Tok      : TToken;
  ResId    : TResourceId;
  StmtKind : TStatementKind;
  IdUp     : TString;
  MemFlags : Word;
  FileName : TString;
Begin
  Tok := PeekTokenFn;

  { Fin de fichier }
  If Tok.Kind = TK_EOF Then
    Exit;

  { Nouvelle ligne - ignorer }
  If Tok.Kind = TK_NEWLINE Then
  Begin
    Tok := NextToken;
    Exit;
  End;

  { Directive preprocesseur }
  If Tok.Kind = TK_PREPROCESSOR Then
  Begin
    Tok := NextToken;
    ParsePreprocessor(Tok.Value);
    Exit;
  End;

  { Identifiant - peut etre un ID de ressource ou un mot-cle }
  If (Tok.Kind = TK_IDENT) Or (Tok.Kind = TK_NUMBER) Then
  Begin
    IdUp := UpCaseStr(Tok.Value);

    { Verifier si c est LANGUAGE en premier }
    If IdUp = 'LANGUAGE' Then
    Begin
      Tok := NextToken; { Consommer LANGUAGE }
      { Lire les parametres de language }
      Tok := PeekTokenFn;
      If Tok.Kind = TK_NUMBER Then
        Tok := NextToken;
      Tok := PeekTokenFn;
      If Tok.Kind = TK_COMMA Then
      Begin
        Tok := NextToken;
        Tok := PeekTokenFn;
        If Tok.Kind = TK_NUMBER Then
          Tok := NextToken;
      End;
      Exit;
    End;

    { Verifier si c est STRINGTABLE sans ID }
    If IdUp = 'STRINGTABLE' Then
    Begin
      NextToken; { Consommer STRINGTABLE : CurrToken := STRINGTABLE }
      NextToken; { Avancer CurrToken au premier token apres STRINGTABLE }
      ParseStringTable;
      Exit;
    End;

    { Sinon, c est un ID de ressource suivi d un type }
    ResId := ParseResourceId;

    { Lire le type de ressource }
    Tok := PeekTokenFn;
    If Tok.Kind = TK_IDENT Then
    Begin
      Tok := NextToken;
      StmtKind := GetStatementKind(Tok.Value);

      { Pour les ressources simples (ICON, CURSOR, BITMAP, etc.), }
      { lire le nom de fichier et ecrire la ressource }
      If (StmtKind = ST_ICON) Or (StmtKind = ST_CURSOR) Or
         (StmtKind = ST_BITMAP) Or (StmtKind = ST_FONT) Or
         (StmtKind = ST_MANIFEST) Or (StmtKind = ST_HTML) Then
      Begin
        { Avancer CurrToken au premier token apres le mot-cle de type }
        NextToken;
        { Options memoire optionnelles }
        MemFlags := ParseMemoryOptions;
        SkipNewlines;
        { Lire le nom du fichier }
        If CurrToken.Kind = TK_STRING Then
        Begin
          FileName := CurrToken.Value;
          NextToken;
          FileName := ResolveResourcePath(FileName);
          If StmtKind = ST_ICON Then
            WriteIcon(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                      FileName, MemFlags, CurrentLangId)
          Else If StmtKind = ST_CURSOR Then
            WriteCursor(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                        FileName, MemFlags, CurrentLangId)
          Else If StmtKind = ST_BITMAP Then
            WriteBitmap(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                        FileName, MemFlags, CurrentLangId)
          Else If StmtKind = ST_MANIFEST Then
            WriteManifest(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                          FileName, MemFlags, CurrentLangId)
          { ST_FONT, ST_HTML : non implemente, ignorer }
        End;
      End
      { Pour DIALOG, DIALOGEX, MENU, MENUEX, ACCELERATORS, RCDATA, VERSIONINFO }
      { appeler le vrai parseur }
      Else If (StmtKind = ST_DIALOG) Or (StmtKind = ST_DIALOGEX) Or
              (StmtKind = ST_MENU) Or (StmtKind = ST_MENUEX) Or
              (StmtKind = ST_ACCELERATORS) Or (StmtKind = ST_RCDATA) Or
              (StmtKind = ST_VERSIONINFO) Or (StmtKind = ST_MESSAGETABLE) Then
      Begin
        { Avancer CurrToken au premier token apres le mot-cle de type }
        NextToken;
        If StmtKind = ST_RCDATA Then
        Begin
          { ParseRCData gere ses propres options memoire et ecriture }
          ParseRCData(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId);
        End
        Else If StmtKind = ST_VERSIONINFO Then
        Begin
          { ParseVersionInfo gere son propre BEGIN et appelle WriteVersionInfo }
          MemFlags := ParseMemoryOptions;
          ParseVersionInfo(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId, MemFlags);
        End
        Else If (StmtKind = ST_DIALOG) Or (StmtKind = ST_DIALOGEX) Then
        Begin
          MemFlags := ParseMemoryOptions;
          ParseDialog(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                      MemFlags, (StmtKind = ST_DIALOGEX));
          WriteDialog(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                      MemFlags, CurrentLangId);
        End
        Else If (StmtKind = ST_MENU) Or (StmtKind = ST_MENUEX) Then
        Begin
          MemFlags := ParseMemoryOptions;
          SkipNewlines;
          ParseMenu(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId, MemFlags);
          WriteMenu(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                    MemFlags, CurrentLangId);
        End
        Else If StmtKind = ST_ACCELERATORS Then
        Begin
          MemFlags := ParseMemoryOptions;
          SkipNewlines;
          ParseAccelerators(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId, MemFlags);
          WriteAccelerators(ResId.IsNumeric, Word(ResId.NumId), ResId.StrId,
                            MemFlags, CurrentLangId);
        End;
      End
      { Type utilisateur ou inconnu }
      Else
      Begin
        { Sauter jusqu a la fin de la ligne ou BEGIN }
        Tok := PeekTokenFn;
        While (Tok.Kind <> TK_NEWLINE) And (Tok.Kind <> TK_BEGIN) And
              (Tok.Kind <> TK_LBRACE) And (Tok.Kind <> TK_EOF) Do
        Begin
          Tok := NextToken;
          Tok := PeekTokenFn;
        End;
        If (Tok.Kind = TK_BEGIN) Or (Tok.Kind = TK_LBRACE) Then
        Begin
          Tok := NextToken;
          SkipToEndBlock;
        End;
      End;
    End;
  End
  Else
  Begin
    { Token inattendu - le sauter }
    Tok := NextToken;
  End;
End;

{ ----- Procedure ParseFile ----- }
Procedure ParseFile;
Var
  Tok : TToken;
Begin
  ParseError := False;
  ParseErrorMsg := '';

  Tok := PeekTokenFn;
  While (Tok.Kind <> TK_EOF) And (Not ParseError) Do
  Begin
    ParseStatement;
    Tok := PeekTokenFn;
  End;
End;

{ ============================================================
  TODO 05 : ECRITURE BINAIRE DU FICHIER .RES
  ============================================================ }

Var
  ResFile     : File Of Byte;   { Fichier binaire de sortie }
  ResFileName : TString;        { Nom du fichier .RES }
  ResFileSize : LongInt;        { Taille totale du fichier }
  ResFilePos  : LongInt;        { Position courante dans le fichier }

{ ----- Procedure CreateResFile ----- }
Procedure CreateResFile(Const FName : TString);
Begin
  ResFileName := FName;
  ResFilePos := 0;
  ResFileSize := 0;

  {$I-}
  Assign(ResFile, FName);
  Rewrite(ResFile);
  {$I+}

  If IOResult <> 0 Then
    FatalError('Impossible de creer le fichier : ' + FName);
End;

{ ----- Procedure CloseResFile ----- }
Procedure CloseResFile;
Begin
  {$I-}
  Close(ResFile);
  {$I+}
  If IOResult <> 0 Then
    { Ignorer les erreurs de fermeture }
    ;
  ResFileSize := ResFilePos;
End;

{ ----- Procedure WriteByte ----- }
Procedure WriteByte(B : Byte);
Begin
  {$I-}
  Write(ResFile, B);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Erreur d''ecriture dans le fichier .RES');
  Inc(ResFilePos);
End;

{ ----- Procedure WriteWord ----- }
Procedure WriteWord(W : Word);
Begin
  { Little-endian : octet de poids faible en premier }
  WriteByte(Lo(W));
  WriteByte(Hi(W));
End;

{ ----- Procedure WriteDWord ----- }
Procedure WriteDWord(D : LongInt);
Begin
  { Little-endian : 4 octets du moins significatif au plus significatif }
  WriteByte(Byte(D And $FF));
  WriteByte(Byte((D Shr 8) And $FF));
  WriteByte(Byte((D Shr 16) And $FF));
  WriteByte(Byte((D Shr 24) And $FF));
End;

{ ----- Procedure WriteWChar ----- }
Procedure WriteWChar(W : Word);
Begin
  { WCHAR = 2 octets little-endian }
  WriteWord(W);
End;

{ ----- Procedure WriteBytes ----- }
Procedure WriteBytes(Const Buf : Array Of Byte; Count : LongInt);
Var
  I : LongInt;
Begin
  For I := 0 To Count - 1 Do
    WriteByte(Buf[I]);
End;

{ ----- Procedure WriteBytesFromPtr ----- }
Procedure WriteBytesFromPtr(Ptr : Pointer; Count : LongInt);
Var
  I   : LongInt;
  P   : PByte;
Begin
  P := PByte(Ptr);
  For I := 0 To Count - 1 Do
  Begin
    WriteByte(P^);
    Inc(P);
  End;
End;

{ ----- Procedure WriteString ----- }
Procedure WriteString(Const S : TString);
Var
  I   : Integer;
  Len : Byte;
Begin
  { Chaine Pascal : 1 octet longueur + caracteres }
  Len := Length(S);
  WriteByte(Len);
  For I := 1 To Len Do
    WriteByte(Ord(S[I]));
End;

{ ----- Procedure WriteUnicodeString ----- }
Procedure WriteUnicodeString(Const S : TString);
Var
  I : Integer;
Begin
  { Chaine Unicode UTF-16LE terminee par $0000 }
  For I := 1 To Length(S) Do
    WriteWChar(CharToWChar(S[I]));
  { Terminateur nul Unicode }
  WriteWChar($0000);
End;

{ ----- Procedure PadToAlignment ----- }
Procedure PadToAlignment(Align : Byte);
Begin
  { OS2-Zero : pas d'alignement dans un .RES 16 bits (les ressources s'y
    suivent sans bourrage) }
  If Opts.Output16 Then Exit;
  { Ecrire des octets $00 jusqu a alignement }
  While (ResFilePos Mod Align) <> 0 Do
    WriteByte($00);
End;

{ ----- Function GetResPos ----- }
Function GetResPos : LongInt;
Begin
  GetResPos := ResFilePos;
End;

{ ----- Procedure SeekResPos ----- }
Procedure SeekResPos(Pos : LongInt);
Begin
  {$I-}
  Seek(ResFile, Pos);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Erreur de positionnement dans le fichier .RES');
  ResFilePos := Pos;
End;

{ ============================================================
  TODO 06 : GENERATION EN-TETE RES 16/32 BITS
  ============================================================ }

{ ----- Procedure WriteNullHeader32 ----- }
{ Ecrit la ressource nulle de 32 octets au debut du fichier .RES 32 bits }
Procedure WriteNullHeader32;
Begin
  { DataSize = 0 }
  WriteDWord(0);
  { HeaderSize = 32 }
  WriteDWord(32);
  { Type = $FFFF + 0 (ressource nulle) }
  WriteWord($FFFF);
  WriteWord(0);
  { Name = $FFFF + 0 }
  WriteWord($FFFF);
  WriteWord(0);
  { DataVersion = 0 }
  WriteDWord(0);
  { MemFlags = 0 }
  WriteWord(0);
  { LangId = 0 }
  WriteWord(0);
  { Version = 0 }
  WriteDWord(0);
  { Characteristics = 0 }
  WriteDWord(0);
End;

{ ----- Procedure WriteResHeader16 ----- }
{ Ecrit l'en-tete 16 bits avec IDs numeriques }
Procedure WriteResHeader16(TypeId, NameId : Word; DataSize, Attribs : Word);
Begin
  { TypeId avec bit $8000 indiquant ID numerique }
  WriteWord(TypeId Or $8000);
  { NameId avec bit $8000 indiquant ID numerique }
  WriteWord(NameId Or $8000);
  { DataSize en DWORD }
  WriteDWord(DataSize);
  { Attributs }
  WriteWord(Attribs);
  { Reserved = 0 }
  WriteWord(0);
End;

{ ----- Procedure WriteResHeader16Str ----- }
{ Variante avec noms en chaines Pascal }
Procedure WriteResHeader16Str(Const TypeName, ResName : TString;
                               DataSize, Attribs : Word);
Var
  I : Integer;
Begin
  { TypeName - chaine sans bit $8000, terminee par null }
  For I := 1 To Length(TypeName) Do
    WriteByte(Ord(TypeName[I]));
  WriteByte(0);

  { ResName - chaine terminee par null }
  For I := 1 To Length(ResName) Do
    WriteByte(Ord(ResName[I]));
  WriteByte(0);

  { DataSize en DWORD }
  WriteDWord(DataSize);
  { Attributs }
  WriteWord(Attribs);
  { Reserved = 0 }
  WriteWord(0);
End;

{ ----- Function CalculateHeaderSize32 ----- }
{ Calcule la taille de l'en-tete 32 bits variable }
Function CalculateHeaderSize32(TypeIsId : Boolean; Const TypeName : TString;
                                NameIsId : Boolean; Const ResName : TString) : LongInt;
Var
  Size : LongInt;
Begin
  { Taille de base : DataSize(4) + HeaderSize(4) = 8 }
  Size := 8;

  { Type : FFFF+ID (4 octets) ou Unicode (2 octets par char + 2 null) }
  If TypeIsId Then
    Size := Size + 4
  Else
    Size := Size + (Length(TypeName) + 1) * 2;

  { Name : FFFF+ID (4 octets) ou Unicode (2 octets par char + 2 null) }
  If NameIsId Then
    Size := Size + 4
  Else
    Size := Size + (Length(ResName) + 1) * 2;

  { Alignement sur DWORD (4 octets) }
  If (Size Mod 4) <> 0 Then
    Size := Size + (4 - (Size Mod 4));

  { Reste de l'en-tete : DataVersion(4) + MemFlags(2) + LangId(2) + }
  { Version(4) + Characteristics(4) = 16 }
  Size := Size + 16;

  CalculateHeaderSize32 := Size;
End;

{ ----- Procedure WriteResHeader32 ----- }
{ Ecrit l'en-tete 32 bits complet }
Procedure WriteResHeader32(TypeIsId : Boolean; TypeId : Word;
                            Const TypeName : TString;
                            NameIsId : Boolean; NameId : Word;
                            Const ResName : TString;
                            DataSize : LongInt; MemFlags : Word;
                            LangId : Word);
Var
  HeaderSize : LongInt;
  I : Integer;
Begin
  { Calculer la taille de l'en-tete }
  HeaderSize := CalculateHeaderSize32(TypeIsId, TypeName, NameIsId, ResName);

  { DataSize }
  WriteDWord(DataSize);

  { HeaderSize }
  WriteDWord(HeaderSize);

  { Type : FFFF+ID ou chaine Unicode }
  If TypeIsId Then
  Begin
    WriteWord($FFFF);
    WriteWord(TypeId);
  End
  Else
  Begin
    For I := 1 To Length(TypeName) Do
      WriteWChar(CharToWChar(TypeName[I]));
    WriteWChar(0);
  End;

  { Name : FFFF+ID ou chaine Unicode }
  If NameIsId Then
  Begin
    WriteWord($FFFF);
    WriteWord(NameId);
  End
  Else
  Begin
    For I := 1 To Length(ResName) Do
      WriteWChar(CharToWChar(ResName[I]));
    WriteWChar(0);
  End;

  { Alignement sur DWORD }
  PadToAlignment(4);

  { DataVersion = 0 }
  WriteDWord(0);

  { MemFlags }
  WriteWord(MemFlags);

  { LangId }
  WriteWord(LangId);

  { Version = 0 }
  WriteDWord(0);

  { Characteristics = 0 }
  WriteDWord(0);
End;

{ ----- WinResBegin / WinResEnd (OS2-Zero) ----- }
{ Dans DEV-COOLS, MENU, DIALOG, ACCELERATORS, STRINGTABLE et VERSIONINFO
  ecrivaient leurs donnees sans en-tete de ressource (ou avec une taille
  nulle) : le .RES n'etait pas lisible. WinResBegin ecrit l'en-tete (16
  ou 32 bits) avec une taille provisoire ; WinResEnd y reporte la taille
  des donnees ecrites depuis. }
Var
  WinHdrSizePos : LongInt;

Function ResourceTypeName(TypeId : Word) : TString; Forward;

Procedure WinResBegin(TypeId : Word; NameIsId : Boolean; NameId : Word;
                      Const NameStr : TString; MemFlags, LangId : Word);
Var
  TN : TString;
Begin
  WinHdrSizePos := GetResPos;
  If Opts.Output16 Then
  Begin
    If NameIsId Then
    Begin
      WriteResHeader16(TypeId, NameId, 0, MemFlags);
      WinHdrSizePos := WinHdrSizePos + 4;
    End
    Else
    Begin
      TN := ResourceTypeName(TypeId);
      WriteResHeader16Str(TN, NameStr, 0, MemFlags);
      WinHdrSizePos := WinHdrSizePos + Length(TN) + 1 + Length(NameStr) + 1;
    End;
  End
  Else
    WriteResHeader32(True, TypeId, '', NameIsId, NameId, NameStr, 0, MemFlags, LangId);
End;

Procedure WinResEnd(DataStart : LongInt);
Var
  EndPos : LongInt;
Begin
  EndPos := GetResPos;
  SeekResPos(WinHdrSizePos);
  WriteDWord(EndPos - DataStart);
  SeekResPos(EndPos);
End;

{ ----- Procedure WriteEndMarker16 ----- }
{ Ecrit le marqueur de fin 16 bits }
Procedure WriteEndMarker16;
Begin
  WriteWord($0000);
End;

{ ============================================================
  TODO 07 : TABLE DES TYPES DE RESSOURCES [RT_*]
  (Constantes RT_* definies avec TODO 01)
  ============================================================ }

{ ----- Function ResourceTypeFromKeyword ----- }
{ Retourne le type numerique correspondant au mot-cle RC }
Function ResourceTypeFromKeyword(Const Kw : TString) : Word;
Var
  KwUp : TString;
Begin
  KwUp := UpCaseStr(Kw);

  If KwUp = 'CURSOR' Then
    ResourceTypeFromKeyword := RT_CURSOR
  Else If KwUp = 'BITMAP' Then
    ResourceTypeFromKeyword := RT_BITMAP
  Else If KwUp = 'ICON' Then
    ResourceTypeFromKeyword := RT_ICON
  Else If KwUp = 'MENU' Then
    ResourceTypeFromKeyword := RT_MENU
  Else If (KwUp = 'DIALOG') Or (KwUp = 'DIALOGEX') Then
    ResourceTypeFromKeyword := RT_DIALOG
  Else If KwUp = 'STRINGTABLE' Then
    ResourceTypeFromKeyword := RT_STRING
  Else If KwUp = 'FONTDIR' Then
    ResourceTypeFromKeyword := RT_FONTDIR
  Else If KwUp = 'FONT' Then
    ResourceTypeFromKeyword := RT_FONT
  Else If (KwUp = 'ACCELERATORS') Or (KwUp = 'ACCELERATOR') Then
    ResourceTypeFromKeyword := RT_ACCELERATOR
  Else If KwUp = 'RCDATA' Then
    ResourceTypeFromKeyword := RT_RCDATA
  Else If KwUp = 'MESSAGETABLE' Then
    ResourceTypeFromKeyword := RT_MESSAGETABLE
  Else If (KwUp = 'VERSIONINFO') Or (KwUp = 'VERSION') Then
    ResourceTypeFromKeyword := RT_VERSION
  Else If KwUp = 'DLGINCLUDE' Then
    ResourceTypeFromKeyword := RT_DLGINCLUDE
  Else If KwUp = 'PLUGPLAY' Then
    ResourceTypeFromKeyword := RT_PLUGPLAY
  Else If KwUp = 'VXD' Then
    ResourceTypeFromKeyword := RT_VXD
  Else If KwUp = 'ANICURSOR' Then
    ResourceTypeFromKeyword := RT_ANICURSOR
  Else If KwUp = 'ANIICON' Then
    ResourceTypeFromKeyword := RT_ANIICON
  Else If KwUp = 'HTML' Then
    ResourceTypeFromKeyword := RT_HTML
  Else If KwUp = 'MANIFEST' Then
    ResourceTypeFromKeyword := RT_MANIFEST
  Else If KwUp = 'TOOLBAR' Then
    ResourceTypeFromKeyword := RT_TOOLBAR
  Else
    ResourceTypeFromKeyword := 0; { Type utilisateur ou inconnu }
End;

{ ----- Function ResourceTypeName ----- }
{ Retourne le nom symbolique RT_xxx correspondant au type }
Function ResourceTypeName(TypeId : Word) : TString;
Begin
  Case TypeId Of
    RT_CURSOR       : ResourceTypeName := 'RT_CURSOR';
    RT_BITMAP       : ResourceTypeName := 'RT_BITMAP';
    RT_ICON         : ResourceTypeName := 'RT_ICON';
    RT_MENU         : ResourceTypeName := 'RT_MENU';
    RT_DIALOG       : ResourceTypeName := 'RT_DIALOG';
    RT_STRING       : ResourceTypeName := 'RT_STRING';
    RT_FONTDIR      : ResourceTypeName := 'RT_FONTDIR';
    RT_FONT         : ResourceTypeName := 'RT_FONT';
    RT_ACCELERATOR  : ResourceTypeName := 'RT_ACCELERATOR';
    RT_RCDATA       : ResourceTypeName := 'RT_RCDATA';
    RT_MESSAGETABLE : ResourceTypeName := 'RT_MESSAGETABLE';
    RT_GROUP_CURSOR : ResourceTypeName := 'RT_GROUP_CURSOR';
    RT_GROUP_ICON   : ResourceTypeName := 'RT_GROUP_ICON';
    RT_VERSION      : ResourceTypeName := 'RT_VERSION';
    RT_DLGINCLUDE   : ResourceTypeName := 'RT_DLGINCLUDE';
    RT_PLUGPLAY     : ResourceTypeName := 'RT_PLUGPLAY';
    RT_VXD          : ResourceTypeName := 'RT_VXD';
    RT_ANICURSOR    : ResourceTypeName := 'RT_ANICURSOR';
    RT_ANIICON      : ResourceTypeName := 'RT_ANIICON';
    RT_HTML         : ResourceTypeName := 'RT_HTML';
    RT_MANIFEST     : ResourceTypeName := 'RT_MANIFEST';
    RT_TOOLBAR      : ResourceTypeName := 'RT_TOOLBAR';
  Else
    ResourceTypeName := 'RT_USER(' + IntToStr(TypeId) + ')';
  End;
End;

{ ============================================================
  TODO 08 : TRAITEMENT DE LANGUAGE ID
  ============================================================ }

{ ----- Function MakeLangId ----- }
{ Combine PRIMARYLANGID et SUBLANGID en un LANGID complet }
{ Formule : (Sub shl 10) or Primary }
Function MakeLangId(Primary, Sub : Word) : Word;
Begin
  MakeLangId := (Sub Shl 10) Or Primary;
End;

{ ----- Function PrimaryLangIdFromName ----- }
{ Retourne le PRIMARYLANGID depuis le nom de la langue }
Function PrimaryLangIdFromName(Const Name : TString) : Word;
Var
  N : TString;
Begin
  N := UpCaseStr(Name);

  { Langues principales - PRIMARYLANGID }
  If (N = 'NEUTRAL') Or (N = 'LANG_NEUTRAL') Then
    PrimaryLangIdFromName := $00
  Else If (N = 'ARABIC') Or (N = 'LANG_ARABIC') Then
    PrimaryLangIdFromName := $01
  Else If (N = 'BULGARIAN') Or (N = 'LANG_BULGARIAN') Then
    PrimaryLangIdFromName := $02
  Else If (N = 'CATALAN') Or (N = 'LANG_CATALAN') Then
    PrimaryLangIdFromName := $03
  Else If (N = 'CHINESE') Or (N = 'LANG_CHINESE') Then
    PrimaryLangIdFromName := $04
  Else If (N = 'CZECH') Or (N = 'LANG_CZECH') Then
    PrimaryLangIdFromName := $05
  Else If (N = 'DANISH') Or (N = 'LANG_DANISH') Then
    PrimaryLangIdFromName := $06
  Else If (N = 'GERMAN') Or (N = 'LANG_GERMAN') Then
    PrimaryLangIdFromName := $07
  Else If (N = 'GREEK') Or (N = 'LANG_GREEK') Then
    PrimaryLangIdFromName := $08
  Else If (N = 'ENGLISH') Or (N = 'LANG_ENGLISH') Then
    PrimaryLangIdFromName := $09
  Else If (N = 'SPANISH') Or (N = 'LANG_SPANISH') Then
    PrimaryLangIdFromName := $0A
  Else If (N = 'FINNISH') Or (N = 'LANG_FINNISH') Then
    PrimaryLangIdFromName := $0B
  Else If (N = 'FRENCH') Or (N = 'LANG_FRENCH') Then
    PrimaryLangIdFromName := $0C
  Else If (N = 'HEBREW') Or (N = 'LANG_HEBREW') Then
    PrimaryLangIdFromName := $0D
  Else If (N = 'HUNGARIAN') Or (N = 'LANG_HUNGARIAN') Then
    PrimaryLangIdFromName := $0E
  Else If (N = 'ICELANDIC') Or (N = 'LANG_ICELANDIC') Then
    PrimaryLangIdFromName := $0F
  Else If (N = 'ITALIAN') Or (N = 'LANG_ITALIAN') Then
    PrimaryLangIdFromName := $10
  Else If (N = 'JAPANESE') Or (N = 'LANG_JAPANESE') Then
    PrimaryLangIdFromName := $11
  Else If (N = 'KOREAN') Or (N = 'LANG_KOREAN') Then
    PrimaryLangIdFromName := $12
  Else If (N = 'DUTCH') Or (N = 'LANG_DUTCH') Then
    PrimaryLangIdFromName := $13
  Else If (N = 'NORWEGIAN') Or (N = 'LANG_NORWEGIAN') Then
    PrimaryLangIdFromName := $14
  Else If (N = 'POLISH') Or (N = 'LANG_POLISH') Then
    PrimaryLangIdFromName := $15
  Else If (N = 'PORTUGUESE') Or (N = 'LANG_PORTUGUESE') Then
    PrimaryLangIdFromName := $16
  Else If (N = 'ROMANIAN') Or (N = 'LANG_ROMANIAN') Then
    PrimaryLangIdFromName := $18
  Else If (N = 'RUSSIAN') Or (N = 'LANG_RUSSIAN') Then
    PrimaryLangIdFromName := $19
  Else If (N = 'SERBIAN') Or (N = 'LANG_SERBIAN') Then
    PrimaryLangIdFromName := $1A
  Else If (N = 'SLOVAK') Or (N = 'LANG_SLOVAK') Then
    PrimaryLangIdFromName := $1B
  Else If (N = 'SLOVENIAN') Or (N = 'LANG_SLOVENIAN') Then
    PrimaryLangIdFromName := $24
  Else If (N = 'SWEDISH') Or (N = 'LANG_SWEDISH') Then
    PrimaryLangIdFromName := $1D
  Else If (N = 'THAI') Or (N = 'LANG_THAI') Then
    PrimaryLangIdFromName := $1E
  Else If (N = 'TURKISH') Or (N = 'LANG_TURKISH') Then
    PrimaryLangIdFromName := $1F
  Else If (N = 'UKRAINIAN') Or (N = 'LANG_UKRAINIAN') Then
    PrimaryLangIdFromName := $22
  Else If (N = 'VIETNAMESE') Or (N = 'LANG_VIETNAMESE') Then
    PrimaryLangIdFromName := $2A
  Else
    PrimaryLangIdFromName := $00; { LANG_NEUTRAL par defaut }
End;

{ ----- Function SubLangIdFromName ----- }
{ Retourne le SUBLANGID depuis le nom de la sous-langue }
Function SubLangIdFromName(Const Name : TString) : Word;
Var
  N : TString;
Begin
  N := UpCaseStr(Name);

  { Sous-langues - SUBLANGID }
  If (N = 'NEUTRAL') Or (N = 'SUBLANG_NEUTRAL') Then
    SubLangIdFromName := $00
  Else If (N = 'DEFAULT') Or (N = 'SUBLANG_DEFAULT') Then
    SubLangIdFromName := $01
  Else If (N = 'SYS_DEFAULT') Or (N = 'SUBLANG_SYS_DEFAULT') Then
    SubLangIdFromName := $02
  Else If (N = 'CUSTOM_DEFAULT') Or (N = 'SUBLANG_CUSTOM_DEFAULT') Then
    SubLangIdFromName := $03
  { Anglais }
  Else If (N = 'ENGLISH_US') Or (N = 'SUBLANG_ENGLISH_US') Then
    SubLangIdFromName := $01
  Else If (N = 'ENGLISH_UK') Or (N = 'SUBLANG_ENGLISH_UK') Then
    SubLangIdFromName := $02
  Else If (N = 'ENGLISH_AUS') Or (N = 'SUBLANG_ENGLISH_AUS') Then
    SubLangIdFromName := $03
  Else If (N = 'ENGLISH_CAN') Or (N = 'SUBLANG_ENGLISH_CAN') Then
    SubLangIdFromName := $04
  { Francais }
  Else If (N = 'FRENCH') Or (N = 'SUBLANG_FRENCH') Then
    SubLangIdFromName := $01
  Else If (N = 'FRENCH_BELGIAN') Or (N = 'SUBLANG_FRENCH_BELGIAN') Then
    SubLangIdFromName := $02
  Else If (N = 'FRENCH_CANADIAN') Or (N = 'SUBLANG_FRENCH_CANADIAN') Then
    SubLangIdFromName := $03
  Else If (N = 'FRENCH_SWISS') Or (N = 'SUBLANG_FRENCH_SWISS') Then
    SubLangIdFromName := $04
  { Allemand }
  Else If (N = 'GERMAN') Or (N = 'SUBLANG_GERMAN') Then
    SubLangIdFromName := $01
  Else If (N = 'GERMAN_SWISS') Or (N = 'SUBLANG_GERMAN_SWISS') Then
    SubLangIdFromName := $02
  Else If (N = 'GERMAN_AUSTRIAN') Or (N = 'SUBLANG_GERMAN_AUSTRIAN') Then
    SubLangIdFromName := $03
  { Espagnol }
  Else If (N = 'SPANISH') Or (N = 'SUBLANG_SPANISH') Then
    SubLangIdFromName := $01
  Else If (N = 'SPANISH_MEXICAN') Or (N = 'SUBLANG_SPANISH_MEXICAN') Then
    SubLangIdFromName := $02
  Else If (N = 'SPANISH_MODERN') Or (N = 'SUBLANG_SPANISH_MODERN') Then
    SubLangIdFromName := $03
  { Italien }
  Else If (N = 'ITALIAN') Or (N = 'SUBLANG_ITALIAN') Then
    SubLangIdFromName := $01
  Else If (N = 'ITALIAN_SWISS') Or (N = 'SUBLANG_ITALIAN_SWISS') Then
    SubLangIdFromName := $02
  { Portugais }
  Else If (N = 'PORTUGUESE') Or (N = 'SUBLANG_PORTUGUESE') Then
    SubLangIdFromName := $02
  Else If (N = 'PORTUGUESE_BRAZILIAN') Or (N = 'SUBLANG_PORTUGUESE_BRAZILIAN') Then
    SubLangIdFromName := $01
  { Chinois }
  Else If (N = 'CHINESE_TRADITIONAL') Or (N = 'SUBLANG_CHINESE_TRADITIONAL') Then
    SubLangIdFromName := $01
  Else If (N = 'CHINESE_SIMPLIFIED') Or (N = 'SUBLANG_CHINESE_SIMPLIFIED') Then
    SubLangIdFromName := $02
  { Neerlandais }
  Else If (N = 'DUTCH') Or (N = 'SUBLANG_DUTCH') Then
    SubLangIdFromName := $01
  Else If (N = 'DUTCH_BELGIAN') Or (N = 'SUBLANG_DUTCH_BELGIAN') Then
    SubLangIdFromName := $02
  { Autres }
  Else If (N = 'KOREAN') Or (N = 'SUBLANG_KOREAN') Then
    SubLangIdFromName := $01
  Else If (N = 'SERBIAN_LATIN') Or (N = 'SUBLANG_SERBIAN_LATIN') Then
    SubLangIdFromName := $02
  Else If (N = 'SERBIAN_CYRILLIC') Or (N = 'SUBLANG_SERBIAN_CYRILLIC') Then
    SubLangIdFromName := $03
  Else
    SubLangIdFromName := $00; { SUBLANG_NEUTRAL par defaut }
End;

{ ----- Procedure ParseLanguageDirective ----- }
{ Parse la directive LANGUAGE LANG_xxx, SUBLANG_xxx }
{ et met a jour CurrentLangId }
Procedure ParseLanguageDirective;
Var
  PrimaryId : Word;
  SubId     : Word;
  LangName  : TString;
  SubName   : TString;
Begin
  { On suppose que le token LANGUAGE a deja ete lu }
  { Lire le token de langue primaire }
  NextToken;

  If CurrToken.Kind <> TK_IDENT Then
    SyntaxError('Identifiant de langue attendu')
  Else
  Begin
    LangName := CurrToken.Value;
    PrimaryId := PrimaryLangIdFromName(LangName);

    { Lire la virgule }
    NextToken;
    If CurrToken.Kind = TK_COMMA Then
    Begin
      { Lire le sous-identifiant de langue }
      NextToken;

      If CurrToken.Kind <> TK_IDENT Then
        SyntaxError('Identifiant de sous-langue attendu')
      Else
      Begin
        SubName := CurrToken.Value;
        SubId := SubLangIdFromName(SubName);

        { Combiner les IDs pour former le LANGID complet }
        CurrentLangId := MakeLangId(PrimaryId, SubId);
      End;
    End
    Else
    Begin
      { Pas de sous-langue specifiee, utiliser SUBLANG_NEUTRAL }
      SubId := $00;
      CurrentLangId := MakeLangId(PrimaryId, SubId);
    End;
  End;
End;

{ ============================================================
  TODO 09 : TRAITEMENT DES FLAGS MEMOIRE
  ============================================================ }

{ ----- Function MemFlagFromName ----- }
{ Retourne le flag memoire correspondant au mot-cle }
Function MemFlagFromName(Const Name : TString) : Word;
Var
  N : TString;
Begin
  N := UpCaseStr(Name);

  If N = 'MOVEABLE' Then
    MemFlagFromName := MF_MOVEABLE       { $0010 }
  Else If N = 'MOVABLE' Then
    MemFlagFromName := MF_MOVEABLE       { Orthographe alternative }
  Else If N = 'PURE' Then
    MemFlagFromName := MF_PURE           { $0020 }
  Else If N = 'PRELOAD' Then
    MemFlagFromName := MF_PRELOAD        { $0040 }
  Else If N = 'DISCARDABLE' Then
    MemFlagFromName := MF_DISCARDABLE    { $1000 }
  Else If N = 'FIXED' Then
    MemFlagFromName := MF_FIXED          { $0000 }
  Else If N = 'LOADONCALL' Then
    MemFlagFromName := MF_FIXED          { $0000 - meme que FIXED }
  Else If N = 'SHARED' Then
    MemFlagFromName := MF_MOVEABLE Or MF_PURE  { $0030 }
  Else If N = 'IMPURE' Then
    MemFlagFromName := MF_FIXED          { Oppose de PURE }
  Else If N = 'NONSHARED' Then
    MemFlagFromName := MF_FIXED          { Oppose de SHARED }
  Else
    MemFlagFromName := 0;                { Flag inconnu }
End;

{ ----- Function IsMemoryOption ----- }
{ Verifie si le token courant est une option memoire }
Function IsMemoryOption(Const Name : TString) : Boolean;
Var
  N : TString;
Begin
  N := UpCaseStr(Name);
  IsMemoryOption := (N = 'MOVEABLE') Or (N = 'MOVABLE') Or
                    (N = 'PURE') Or (N = 'PRELOAD') Or
                    (N = 'DISCARDABLE') Or (N = 'FIXED') Or
                    (N = 'LOADONCALL') Or (N = 'SHARED') Or
                    (N = 'IMPURE') Or (N = 'NONSHARED');
End;

{ ----- Function ParseMemoryOptions ----- }
{ Lit les options de memoire optionnelles apres une declaration }
{ de ressource. Retourne la combinaison des flags ou DefaultMemFlags }
{ si aucune option n'est specifiee. }
Function ParseMemoryOptions : Word;
Var
  Flags    : Word;
  HasFlags : Boolean;
  FlagVal  : Word;
Begin
  Flags := 0;
  HasFlags := False;

  { Lire les options de memoire tant qu'il y en a }
  While (CurrToken.Kind = TK_IDENT) And IsMemoryOption(CurrToken.Value) Do
  Begin
    FlagVal := MemFlagFromName(CurrToken.Value);

    { FIXED et MOVEABLE sont exclusifs mutuellement }
    If (FlagVal = MF_MOVEABLE) Then
      Flags := (Flags And (Not MF_FIXED)) Or MF_MOVEABLE
    Else If (CurrToken.Value = 'FIXED') Or (CurrToken.Value = 'fixed') Then
      Flags := (Flags And (Not MF_MOVEABLE)) Or MF_FIXED
    Else
      Flags := Flags Or FlagVal;

    HasFlags := True;
    NextToken;
  End;

  { Si aucune option specifiee, utiliser les flags par defaut }
  If Not HasFlags Then
    ParseMemoryOptions := DefaultMemFlags
  Else
    ParseMemoryOptions := Flags;
End;

{ =============================================================
  TODO 10 - TABLE DES RESSOURCES (COLLECTE)
  ============================================================= }

{ ----- Function AddResource ----- }
{ Ajoute une nouvelle ressource a la table et retourne l index }
Function AddResource(ATypeIsId: Boolean; ATypeId: Word;
  Const ATypeName: TString; ANameIsId: Boolean; ANameId: Word;
  Const AResName: TString; AMemFlags: Word; ALangId: Word): Integer;
Begin
  If ResCount >= MAX_RESOURCES Then
  Begin
    FatalError('Nombre maximal de ressources atteint (' + IntToStr(MAX_RESOURCES) + ')');
    AddResource := 0;
    Exit;
  End;

  Inc(ResCount);

  With Resources[ResCount] Do
  Begin
    TypeIsId := ATypeIsId;
    TypeId   := ATypeId;
    TypeName := ATypeName;
    NameIsId := ANameIsId;
    NameId   := ANameId;
    NameStr  := AResName;
    DataSize := 0;      { Sera mis a jour plus tard }
    DataOfs  := 0;      { Sera mis a jour plus tard }
    MemFlags := AMemFlags;
    LangId   := ALangId;
  End;

  AddResource := ResCount;
End;

{ ----- Procedure SetResourceDataOfs ----- }
{ Met a jour l offset des donnees pour une ressource }
Procedure SetResourceDataOfs(Index: Integer; Ofs: LongInt);
Begin
  If (Index >= 1) And (Index <= ResCount) Then
    Resources[Index].DataOfs := Ofs
  Else
    FatalError('Index de ressource invalide: ' + IntToStr(Index));
End;

{ ----- Procedure SetResourceDataSize ----- }
{ Met a jour la taille des donnees pour une ressource }
Procedure SetResourceDataSize(Index: Integer; Size: LongInt);
Begin
  If (Index >= 1) And (Index <= ResCount) Then
    Resources[Index].DataSize := Size
  Else
    FatalError('Index de ressource invalide: ' + IntToStr(Index));
End;

{ =============================================================
  TODO 11 - COMPILATION STRINGTABLE
  ============================================================= }

{ ----- Procedure AddStringEntry ----- }
{ Ajoute une entree dans la table des chaines }
Procedure AddStringEntry(AStringId: Word; Const AText: TString; ALangId: Word);
Begin
  If StringCount >= MAX_STRINGS Then
  Begin
    FatalError('Nombre maximal de chaines atteint (' + IntToStr(MAX_STRINGS) + ')');
    Exit;
  End;

  Inc(StringCount);

  With StringEntries[StringCount] Do
  Begin
    StringId := AStringId;
    Text     := AText;
    LangId   := ALangId;
  End;
End;

{ ----- Procedure SkipNewlines ----- }
{ Avance CurrToken en sautant les tokens NEWLINE et COMMENT }
Procedure SkipNewlines;
Begin
  While (CurrToken.Kind = TK_NEWLINE) Or (CurrToken.Kind = TK_COMMENT) Do
    NextToken;
End;

{ ----- Procedure ParseStringTable ----- }
{ Parse un bloc STRINGTABLE ... BEGIN ... END }
{ Format : STRINGTABLE [options memoire]
           BEGIN
             id, "texte"
             id, "texte"
             ...
           END }
Procedure ParseStringTable;
Var
  StringId : LongInt;
  Text     : TString;
  MemFlags : Word;
Begin
  { Lire les options memoire optionnelles }
  MemFlags := ParseMemoryOptions;

  { Sauter les nouvelles lignes entre la ligne STRINGTABLE et BEGIN }
  SkipNewlines;

  { Attendre BEGIN ou { }
  If (CurrToken.Kind <> TK_BEGIN) And (CurrToken.Kind <> TK_LBRACE) Then
  Begin
    SyntaxError('BEGIN ou accolade ouvrante attendu apres STRINGTABLE');
    Exit;
  End;
  NextToken; (* Consommer BEGIN ou accolade ouvrante *)

  (* Lire les entrees jusqu a END ou accolade fermante *)
  While (CurrToken.Kind <> TK_END) And (CurrToken.Kind <> TK_RBRACE) And
        (CurrToken.Kind <> TK_EOF) Do
  Begin
    { Ignorer les commentaires et nouvelles lignes }
    If CurrToken.Kind = TK_NEWLINE Then
    Begin
      NextToken;
      Continue;
    End;

    If CurrToken.Kind = TK_COMMENT Then
    Begin
      NextToken;
      Continue;
    End;

    { Lire l identifiant de la chaine (nombre) }
    If CurrToken.Kind <> TK_NUMBER Then
    Begin
      SyntaxError('Identifiant numerique attendu dans STRINGTABLE');
      SkipToEndBlock;
      Exit;
    End;
    StringId := CurrToken.IntVal;
    NextToken;

    { Optionnel : virgule ou comma }
    If CurrToken.Kind = TK_COMMA Then
      NextToken;

    { Lire la chaine entre guillemets }
    If CurrToken.Kind <> TK_STRING Then
    Begin
      SyntaxError('Chaine entre guillemets attendue dans STRINGTABLE');
      SkipToEndBlock;
      Exit;
    End;
    Text := CurrToken.Value;
    NextToken;

    { Ajouter l entree dans la table }
    AddStringEntry(Word(StringId), Text, CurrentLangId);
  End;

  (* Consommer END ou accolade fermante *)
  If (CurrToken.Kind = TK_END) Or (CurrToken.Kind = TK_RBRACE) Then
    NextToken;
End;

{ ----- Function FindStringBlock ----- }
{ Trouve si un bloc de 16 chaines contient au moins une chaine }
{ BlockId = 1..n, contient les chaines (BlockId-1)*16 a (BlockId-1)*16+15 }
Function FindStringBlock(BlockId: Integer; LangId: Word): Boolean;
Var
  I       : Integer;
  MinId   : Word;
  MaxId   : Word;
Begin
  MinId := Word((BlockId - 1) * 16);
  MaxId := MinId + 15;
  FindStringBlock := False;

  For I := 1 To StringCount Do
  Begin
    If (StringEntries[I].LangId = LangId) And
       (StringEntries[I].StringId >= MinId) And
       (StringEntries[I].StringId <= MaxId) Then
    Begin
      FindStringBlock := True;
      Exit;
    End;
  End;
End;

{ ----- Function GetStringFromBlock ----- }
{ Retourne la chaine pour un slot dans un bloc }
{ BlockId = 1..n, Slot = 0..15 }
Function GetStringFromBlock(BlockId: Integer; Slot: Integer; LangId: Word): TString;
Var
  I        : Integer;
  TargetId : Word;
Begin
  TargetId := Word((BlockId - 1) * 16 + Slot);
  GetStringFromBlock := '';

  For I := 1 To StringCount Do
  Begin
    If (StringEntries[I].LangId = LangId) And
       (StringEntries[I].StringId = TargetId) Then
    Begin
      GetStringFromBlock := StringEntries[I].Text;
      Exit;
    End;
  End;
End;

{ ----- Function GetMaxStringBlockId ----- }
{ Retourne le numero de bloc maximal utilise }
Function GetMaxStringBlockId(LangId: Word): Integer;
Var
  I       : Integer;
  BlockId : Integer;
  MaxBlock: Integer;
Begin
  MaxBlock := 0;

  For I := 1 To StringCount Do
  Begin
    If StringEntries[I].LangId = LangId Then
    Begin
      BlockId := (StringEntries[I].StringId Div 16) + 1;
      If BlockId > MaxBlock Then
        MaxBlock := BlockId;
    End;
  End;

  GetMaxStringBlockId := MaxBlock;
End;

{ ----- Procedure WriteStringTable ----- }
{ Ecrit les blocs STRINGTABLE dans le fichier .RES }
{ Format 32 bits : chaque bloc contient 16 chaines }
{ Pour chaque chaine : WORD longueur (en WCHARs), puis WCHARs }
Procedure WriteStringTable;
Var
  BlockId    : Integer;
  MaxBlock   : Integer;
  Slot       : Integer;
  Str        : TString;
  I          : Integer;
  DataStart  : LongInt;
  DataSize   : LongInt;
  LangId     : Word;
  LangList   : Array[1..256] Of Word;
  LangCount  : Integer;
  LangIdx    : Integer;
  Found      : Boolean;
  ResIdx     : Integer;
Begin
  If StringCount = 0 Then
    Exit;

  { Collecter la liste des langues utilisees }
  LangCount := 0;
  For I := 1 To StringCount Do
  Begin
    LangId := StringEntries[I].LangId;
    Found := False;
    For LangIdx := 1 To LangCount Do
    Begin
      If LangList[LangIdx] = LangId Then
      Begin
        Found := True;
        Break;
      End;
    End;
    If Not Found Then
    Begin
      Inc(LangCount);
      If LangCount <= 256 Then
        LangList[LangCount] := LangId;
    End;
  End;

  { Pour chaque langue, ecrire les blocs de chaines }
  For LangIdx := 1 To LangCount Do
  Begin
    LangId := LangList[LangIdx];
    MaxBlock := GetMaxStringBlockId(LangId);

    { Pour chaque bloc qui contient des chaines }
    For BlockId := 1 To MaxBlock Do
    Begin
      If Not FindStringBlock(BlockId, LangId) Then
        Continue;

      { Enregistrer la ressource dans la table }
      ResIdx := AddResource(True, RT_STRING, '', True, Word(BlockId), '',
                           DefaultMemFlags, LangId);

      { Ecrire l en-tete 32 bits }
      { On va d abord calculer la taille des donnees }
      WinResBegin(RT_STRING, True, Word(BlockId), '', DefaultMemFlags, LangId);
      DataStart := GetResPos;

      { Ecrire les 16 slots du bloc }
      For Slot := 0 To 15 Do
      Begin
        Str := GetStringFromBlock(BlockId, Slot, LangId);

        { Ecrire la longueur en WCHARs }
        WriteWord(Word(Length(Str)));

        { Ecrire les caracteres en Unicode }
        For I := 1 To Length(Str) Do
          WriteWChar(CharToWChar(Str[I]));
      End;

      { Calculer la taille des donnees }
      DataSize := GetResPos - DataStart;
      WinResEnd(DataStart);

      { Aligner sur 4 octets }
      PadToAlignment(4);

      { Mettre a jour la taille et l offset dans la table des ressources }
      SetResourceDataOfs(ResIdx, DataStart);
      SetResourceDataSize(ResIdx, DataSize);
    End;
  End;
End;

{ =============================================================
  TODO 12 - COMPILATION ACCELERATORS
  ============================================================= }

{ ----- Function VKeyFromName ----- }
{ Retourne le code de touche virtuelle depuis le nom }
Function VKeyFromName(Const Name: TString): Word;
Var
  UpName : TString;
Begin
  UpName := UpCaseStr(Name);

  { Touches de fonction }
  If UpName = 'VK_F1' Then VKeyFromName := VK_F1
  Else If UpName = 'VK_F2' Then VKeyFromName := VK_F2
  Else If UpName = 'VK_F3' Then VKeyFromName := VK_F3
  Else If UpName = 'VK_F4' Then VKeyFromName := VK_F4
  Else If UpName = 'VK_F5' Then VKeyFromName := VK_F5
  Else If UpName = 'VK_F6' Then VKeyFromName := VK_F6
  Else If UpName = 'VK_F7' Then VKeyFromName := VK_F7
  Else If UpName = 'VK_F8' Then VKeyFromName := VK_F8
  Else If UpName = 'VK_F9' Then VKeyFromName := VK_F9
  Else If UpName = 'VK_F10' Then VKeyFromName := VK_F10
  Else If UpName = 'VK_F11' Then VKeyFromName := VK_F11
  Else If UpName = 'VK_F12' Then VKeyFromName := VK_F12
  { Touches de navigation }
  Else If UpName = 'VK_LEFT' Then VKeyFromName := VK_LEFT
  Else If UpName = 'VK_RIGHT' Then VKeyFromName := VK_RIGHT
  Else If UpName = 'VK_UP' Then VKeyFromName := VK_UP
  Else If UpName = 'VK_DOWN' Then VKeyFromName := VK_DOWN
  Else If UpName = 'VK_HOME' Then VKeyFromName := VK_HOME
  Else If UpName = 'VK_END' Then VKeyFromName := VK_END
  Else If UpName = 'VK_PRIOR' Then VKeyFromName := VK_PRIOR
  Else If (UpName = 'VK_NEXT') Or (UpName = 'VK_PAGEDOWN') Then VKeyFromName := VK_NEXT
  Else If UpName = 'VK_PAGEUP' Then VKeyFromName := VK_PRIOR
  { Touches speciales }
  Else If UpName = 'VK_BACK' Then VKeyFromName := VK_BACK
  Else If UpName = 'VK_TAB' Then VKeyFromName := VK_TAB
  Else If (UpName = 'VK_RETURN') Or (UpName = 'VK_ENTER') Then VKeyFromName := VK_RETURN
  Else If (UpName = 'VK_ESCAPE') Or (UpName = 'VK_ESC') Then VKeyFromName := VK_ESCAPE
  Else If UpName = 'VK_SPACE' Then VKeyFromName := VK_SPACE
  Else If UpName = 'VK_INSERT' Then VKeyFromName := VK_INSERT
  Else If UpName = 'VK_DELETE' Then VKeyFromName := VK_DELETE
  Else If UpName = 'VK_HELP' Then VKeyFromName := VK_HELP
  Else If UpName = 'VK_PAUSE' Then VKeyFromName := VK_PAUSE
  Else If UpName = 'VK_CAPITAL' Then VKeyFromName := VK_CAPITAL
  Else If UpName = 'VK_CLEAR' Then VKeyFromName := VK_CLEAR
  Else If UpName = 'VK_SELECT' Then VKeyFromName := VK_SELECT
  Else If UpName = 'VK_PRINT' Then VKeyFromName := VK_PRINT
  Else If UpName = 'VK_EXECUTE' Then VKeyFromName := VK_EXECUTE
  Else If UpName = 'VK_SNAPSHOT' Then VKeyFromName := VK_SNAPSHOT
  Else If UpName = 'VK_NUMLOCK' Then VKeyFromName := VK_NUMLOCK
  Else If UpName = 'VK_SCROLL' Then VKeyFromName := VK_SCROLL
  Else If UpName = 'VK_SHIFT' Then VKeyFromName := VK_SHIFT
  Else If UpName = 'VK_CONTROL' Then VKeyFromName := VK_CONTROL
  Else If UpName = 'VK_MENU' Then VKeyFromName := VK_MENU
  { Valeur inconnue }
  Else VKeyFromName := 0;
End;

{ ----- Function IsAccelOption ----- }
{ Verifie si le token est une option d accelerateur }
Function IsAccelOption(Const S: TString): Boolean;
Var
  UpS : TString;
Begin
  UpS := UpCaseStr(S);
  IsAccelOption := (UpS = 'VIRTKEY') Or (UpS = 'ASCII') Or
                   (UpS = 'SHIFT') Or (UpS = 'CONTROL') Or
                   (UpS = 'ALT') Or (UpS = 'NOINVERT');
End;

{ ----- Procedure ParseAccelerators ----- }
{ Parse un bloc ACCELERATORS ... BEGIN ... END }
Procedure ParseAccelerators(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word);
Var
  Key      : Word;
  Cmd      : Word;
  fVirt    : Word;
  KeyStr   : TString;
  IsVirtKey: Boolean;
Begin
  { Reinitialiser le compteur d accelerateurs }
  AccelCount := 0;

  { Attendre BEGIN ou accolade ouvrante }
  If (CurrToken.Kind <> TK_BEGIN) And (CurrToken.Kind <> TK_LBRACE) Then
  Begin
    SyntaxError('BEGIN ou accolade ouvrante attendu apres ACCELERATORS');
    Exit;
  End;
  NextToken; (* Consommer BEGIN ou accolade ouvrante *)

  (* Lire les entrees jusqu a END ou accolade fermante *)
  While (CurrToken.Kind <> TK_END) And (CurrToken.Kind <> TK_RBRACE) And
        (CurrToken.Kind <> TK_EOF) Do
  Begin
    { Ignorer les commentaires et nouvelles lignes }
    If CurrToken.Kind = TK_NEWLINE Then
    Begin
      NextToken;
      Continue;
    End;

    If CurrToken.Kind = TK_COMMENT Then
    Begin
      NextToken;
      Continue;
    End;

    { Lire la touche (chaine ASCII ou identifiant VK_xxx) }
    Key := 0;
    fVirt := 0;
    IsVirtKey := False;

    If CurrToken.Kind = TK_STRING Then
    Begin
      { Caractere ASCII entre guillemets }
      KeyStr := CurrToken.Value;
      If Length(KeyStr) > 0 Then
        Key := Ord(KeyStr[1]);
      NextToken;
    End
    Else If CurrToken.Kind = TK_NUMBER Then
    Begin
      { Code numerique }
      Key := Word(CurrToken.IntVal);
      NextToken;
    End
    Else If CurrToken.Kind = TK_IDENT Then
    Begin
      { Identifiant de touche virtuelle }
      KeyStr := CurrToken.Value;
      Key := VKeyFromName(KeyStr);
      If Key = 0 Then
      Begin
        { Peut etre une lettre simple comme A, B, etc. }
        If Length(KeyStr) = 1 Then
          Key := Ord(UpCase(KeyStr[1]))
        Else
          SyntaxError('Touche inconnue: ' + KeyStr);
      End
      Else
        IsVirtKey := True;
      NextToken;
    End
    Else
    Begin
      SyntaxError('Touche attendue dans ACCELERATORS');
      SkipToEndBlock;
      Exit;
    End;

    { Attendre une virgule }
    If CurrToken.Kind = TK_COMMA Then
      NextToken;

    { Lire l identifiant de commande }
    If CurrToken.Kind = TK_NUMBER Then
    Begin
      Cmd := Word(CurrToken.IntVal);
      NextToken;
    End
    Else If CurrToken.Kind = TK_IDENT Then
    Begin
      { Identificateur symbolique - convertir en nombre si possible }
      Cmd := Word(StrToInt(CurrToken.Value));
      NextToken;
    End
    Else
    Begin
      SyntaxError('Identifiant de commande attendu dans ACCELERATORS');
      SkipToEndBlock;
      Exit;
    End;

    { Lire les options (virgule puis VIRTKEY, SHIFT, CONTROL, ALT, NOINVERT) }
    While CurrToken.Kind = TK_COMMA Do
    Begin
      NextToken;

      If CurrToken.Kind = TK_IDENT Then
      Begin
        KeyStr := UpCaseStr(CurrToken.Value);

        If KeyStr = 'VIRTKEY' Then
        Begin
          fVirt := fVirt Or FVIRTKEY;
          IsVirtKey := True;
        End
        Else If KeyStr = 'ASCII' Then
        Begin
          { ASCII = pas VIRTKEY, ne rien faire }
        End
        Else If KeyStr = 'SHIFT' Then
          fVirt := fVirt Or FSHIFT
        Else If KeyStr = 'CONTROL' Then
          fVirt := fVirt Or FCONTROL
        Else If KeyStr = 'ALT' Then
          fVirt := fVirt Or FALT
        Else If KeyStr = 'NOINVERT' Then
          fVirt := fVirt Or FNOINVERT;

        NextToken;
      End;
    End;

    { Si la touche est virtuelle, ajouter le flag }
    If IsVirtKey Then
      fVirt := fVirt Or FVIRTKEY;

    { Ajouter l entree dans la table }
    If AccelCount < MAX_ACCEL Then
    Begin
      Inc(AccelCount);
      AccelEntries[AccelCount].fVirt := fVirt;
      AccelEntries[AccelCount].Key := Key;
      AccelEntries[AccelCount].Cmd := Cmd;
    End;
  End;

  (* Consommer END ou accolade fermante *)
  If (CurrToken.Kind = TK_END) Or (CurrToken.Kind = TK_RBRACE) Then
    NextToken;
End;

{ ----- Procedure WriteAccelerators ----- }
{ Ecrit une table d accelerateurs dans le fichier .RES }
Procedure WriteAccelerators(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word; LangId: Word);
Var
  I         : Integer;
  DataStart : LongInt;
  DataSize  : LongInt;
  ResIdx    : Integer;
  fVirt     : Word;
Begin
  If AccelCount = 0 Then
    Exit;

  { Enregistrer la ressource dans la table }
  ResIdx := AddResource(True, RT_ACCELERATOR, '', NameIsId, NameId, NameStr,
                       MemFlags, LangId);
  WinResBegin(RT_ACCELERATOR, NameIsId, NameId, NameStr, MemFlags, LangId);

  { Memoriser la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire chaque entree d accelerateur }
  { Format: WORD fVirt, WORD key, WORD cmd, WORD padding }
  For I := 1 To AccelCount Do
  Begin
    fVirt := AccelEntries[I].fVirt;

    { Marquer la derniere entree avec le bit $80 }
    If I = AccelCount Then
      fVirt := fVirt Or FLAST;

    WriteWord(fVirt);
    WriteWord(AccelEntries[I].Key);
    WriteWord(AccelEntries[I].Cmd);
    WriteWord(0);  { Padding }
  End;

  { Calculer la taille des donnees }
  DataSize := GetResPos - DataStart;
  WinResEnd(DataStart);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l offset dans la table des ressources }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ =============================================================
  TODO 13 - COMPILATION MENU
  ============================================================= }

{ ----- Function IsMenuOption ----- }
{ Verifie si le token est une option de menu }
Function IsMenuOption(Const S: TString): Boolean;
Var
  UpS : TString;
Begin
  UpS := UpCaseStr(S);
  IsMenuOption := (UpS = 'GRAYED') Or (UpS = 'INACTIVE') Or
                  (UpS = 'CHECKED') Or (UpS = 'MENUBARBREAK') Or
                  (UpS = 'MENUBREAK') Or (UpS = 'HELP') Or
                  (UpS = 'OWNERDRAW');
End;

{ ----- Function MenuFlagFromName ----- }
{ Retourne le flag MF_* depuis le nom }
Function MenuFlagFromName(Const Name: TString): Word;
Var
  UpName : TString;
Begin
  UpName := UpCaseStr(Name);

  If (UpName = 'GRAYED') Or (UpName = 'INACTIVE') Then
    MenuFlagFromName := MF_GRAYED
  Else If UpName = 'CHECKED' Then
    MenuFlagFromName := MF_CHECKED
  Else If UpName = 'MENUBARBREAK' Then
    MenuFlagFromName := MF_MENUBARBREAK
  Else If UpName = 'MENUBREAK' Then
    MenuFlagFromName := MF_MENUBREAK
  Else If UpName = 'HELP' Then
    MenuFlagFromName := MF_HELP
  Else If UpName = 'OWNERDRAW' Then
    MenuFlagFromName := MF_OWNERDRAW
  Else
    MenuFlagFromName := 0;
End;

{ ----- Procedure AddMenuItem ----- }
{ Ajoute un element de menu a la table }
Procedure AddMenuItem(Flags: Word; MenuID: Word; Const Text: TString;
                      IsPopup, IsSep: Boolean; Level: Integer);
Begin
  If MenuItemCount < MAX_MENU_ITEMS Then
  Begin
    Inc(MenuItemCount);
    MenuItems[MenuItemCount].Flags := Flags;
    MenuItems[MenuItemCount].MenuID := MenuID;
    MenuItems[MenuItemCount].Text := Text;
    MenuItems[MenuItemCount].IsPopup := IsPopup;
    MenuItems[MenuItemCount].IsSep := IsSep;
    MenuItems[MenuItemCount].Level := Level;
  End;
End;

{ ----- Procedure ParseMenuBlock ----- }
{ Parse un bloc de menu recursivement (entre BEGIN et END) }
Procedure ParseMenuBlock(Level: Integer); Forward;

Procedure ParseMenuBlock(Level: Integer);
Var
  ItemText  : TString;
  ItemId    : Word;
  ItemFlags : Word;
  KeyWord   : TString;
Begin
  (* Consommer BEGIN ou accolade ouvrante *)
  If (CurrToken.Kind = TK_BEGIN) Or (CurrToken.Kind = TK_LBRACE) Then
    NextToken;

  (* Lire les elements jusqu a END ou accolade fermante *)
  While (CurrToken.Kind <> TK_END) And (CurrToken.Kind <> TK_RBRACE) And
        (CurrToken.Kind <> TK_EOF) Do
  Begin
    { Ignorer les nouvelles lignes et commentaires }
    If CurrToken.Kind = TK_NEWLINE Then
    Begin
      NextToken;
      Continue;
    End;

    If CurrToken.Kind = TK_COMMENT Then
    Begin
      NextToken;
      Continue;
    End;

    If CurrToken.Kind = TK_IDENT Then
    Begin
      KeyWord := UpCaseStr(CurrToken.Value);

      If KeyWord = 'POPUP' Then
      Begin
        { POPUP "text" ... BEGIN ... END }
        NextToken;

        { Lire le texte du popup }
        ItemText := '';
        If CurrToken.Kind = TK_STRING Then
        Begin
          ItemText := CurrToken.Value;
          NextToken;
        End;

        { Lire les options }
        ItemFlags := MF_POPUP;
        While CurrToken.Kind = TK_COMMA Do
        Begin
          NextToken;
          If CurrToken.Kind = TK_IDENT Then
          Begin
            ItemFlags := ItemFlags Or MenuFlagFromName(CurrToken.Value);
            NextToken;
          End;
        End;

        { Ajouter l element popup }
        AddMenuItem(ItemFlags, 0, ItemText, True, False, Level);

        { Parser le sous-menu }
        If (CurrToken.Kind = TK_BEGIN) Or (CurrToken.Kind = TK_LBRACE) Then
          ParseMenuBlock(Level + 1);
      End
      Else If KeyWord = 'MENUITEM' Then
      Begin
        { MENUITEM "text", id [, options] ou MENUITEM SEPARATOR }
        NextToken;

        { Verifier si c est un separateur }
        If (CurrToken.Kind = TK_IDENT) And
           (UpCaseStr(CurrToken.Value) = 'SEPARATOR') Then
        Begin
          NextToken;
          AddMenuItem(MF_SEPARATOR, 0, '', False, True, Level);
        End
        Else
        Begin
          { MENUITEM "text", id [, options] }
          ItemText := '';
          If CurrToken.Kind = TK_STRING Then
          Begin
            ItemText := CurrToken.Value;
            NextToken;
          End;

          { Virgule et identifiant }
          ItemId := 0;
          If CurrToken.Kind = TK_COMMA Then
          Begin
            NextToken;
            If CurrToken.Kind = TK_NUMBER Then
            Begin
              ItemId := Word(CurrToken.IntVal);
              NextToken;
            End
            Else If CurrToken.Kind = TK_IDENT Then
            Begin
              ItemId := Word(StrToInt(CurrToken.Value));
              NextToken;
            End;
          End;

          { Options supplementaires }
          ItemFlags := 0;
          While CurrToken.Kind = TK_COMMA Do
          Begin
            NextToken;
            If CurrToken.Kind = TK_IDENT Then
            Begin
              ItemFlags := ItemFlags Or MenuFlagFromName(CurrToken.Value);
              NextToken;
            End;
          End;

          AddMenuItem(ItemFlags, ItemId, ItemText, False, False, Level);
        End;
      End
      Else
      Begin
        { Mot-cle inconnu, ignorer }
        NextToken;
      End;
    End
    Else
    Begin
      NextToken;
    End;
  End;

  { Marquer le dernier element du niveau avec MF_END }
  If MenuItemCount > 0 Then
  Begin
    { Trouver le dernier element au niveau courant }
    If MenuItems[MenuItemCount].Level = Level Then
      MenuItems[MenuItemCount].Flags := MenuItems[MenuItemCount].Flags Or MF_END;
  End;

  (* Consommer END ou accolade fermante *)
  If (CurrToken.Kind = TK_END) Or (CurrToken.Kind = TK_RBRACE) Then
    NextToken;
End;

{ ----- Procedure ParseMenu ----- }
{ Parse un bloc MENU ... BEGIN ... END }
Procedure ParseMenu(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word);
Begin
  { Reinitialiser le compteur d elements de menu }
  MenuItemCount := 0;

  { Attendre BEGIN ou accolade ouvrante }
  If (CurrToken.Kind <> TK_BEGIN) And (CurrToken.Kind <> TK_LBRACE) Then
  Begin
    SyntaxError('BEGIN ou accolade ouvrante attendu apres MENU');
    Exit;
  End;

  { Parser le bloc de menu }
  ParseMenuBlock(0);
End;

{ ----- Procedure WriteMenu ----- }
{ Ecrit une ressource menu dans le fichier .RES }
Procedure WriteMenu(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word; LangId: Word);
Var
  I         : Integer;
  DataStart : LongInt;
  DataSize  : LongInt;
  ResIdx    : Integer;
  ItemFlags : Word;
  S         : TString;
  J         : Integer;
Begin
  If MenuItemCount = 0 Then
    Exit;

  { Enregistrer la ressource dans la table }
  ResIdx := AddResource(True, RT_MENU, '', NameIsId, NameId, NameStr,
                       MemFlags, LangId);
  WinResBegin(RT_MENU, NameIsId, NameId, NameStr, MemFlags, LangId);

  { Memoriser la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire l en-tete de menu (WORD wVersion=0, WORD cbHeaderSize=0) }
  WriteWord(0);  { wVersion }
  WriteWord(0);  { cbHeaderSize }

  { Ecrire chaque element de menu }
  For I := 1 To MenuItemCount Do
  Begin
    ItemFlags := MenuItems[I].Flags;

    { Ajuster les flags pour le format binaire }
    If MenuItems[I].IsSep Then
      ItemFlags := ItemFlags Or MF_SEPARATOR;
    If MenuItems[I].IsPopup Then
      ItemFlags := ItemFlags Or MF_POPUP;

    { Ecrire les flags }
    WriteWord(ItemFlags);

    { Ecrire l ID seulement si ce n est pas un popup }
    If Not MenuItems[I].IsPopup Then
      WriteWord(MenuItems[I].MenuID);

    { Ecrire le texte en Unicode termine par $0000 }
    S := MenuItems[I].Text;
    For J := 1 To Length(S) Do
      WriteWChar(CharToWChar(S[J]));
    WriteWChar(0);  { Terminateur Unicode }
  End;

  { Calculer la taille des donnees }
  DataSize := GetResPos - DataStart;
  WinResEnd(DataStart);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l offset dans la table des ressources }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ============================================================
  TODO 14 - COMPILATION DIALOG
  ============================================================ }

{ ----- Function IsDialogOption ----- }
{ Verifie si le token actuel est une option de style de dialogue }
Function IsDialogOption(Const S: TString): Boolean;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  IsDialogOption := (U = 'STYLE') Or (U = 'EXSTYLE') Or (U = 'CAPTION') Or
                   (U = 'FONT') Or (U = 'CLASS') Or (U = 'MENU') Or
                   (U = 'CHARACTERISTICS') Or (U = 'VERSION') Or
                   (U = 'LANGUAGE');
End;

{ ----- Function DialogStyleFromName ----- }
{ Convertit un nom de style en valeur }
Function DialogStyleFromName(Const S: TString): LongInt;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  DialogStyleFromName := 0;
  { Styles de fenetre WS_* }
  If U = 'WS_POPUP'         Then DialogStyleFromName := WS_POPUP
  Else If U = 'WS_CHILD'         Then DialogStyleFromName := WS_CHILD
  Else If U = 'WS_MINIMIZE'      Then DialogStyleFromName := WS_MINIMIZE
  Else If U = 'WS_VISIBLE'       Then DialogStyleFromName := WS_VISIBLE
  Else If U = 'WS_DISABLED'      Then DialogStyleFromName := WS_DISABLED
  Else If U = 'WS_CLIPSIBLINGS'  Then DialogStyleFromName := WS_CLIPSIBLINGS
  Else If U = 'WS_CLIPCHILDREN'  Then DialogStyleFromName := WS_CLIPCHILDREN
  Else If U = 'WS_MAXIMIZE'      Then DialogStyleFromName := WS_MAXIMIZE
  Else If U = 'WS_CAPTION'       Then DialogStyleFromName := WS_CAPTION
  Else If U = 'WS_BORDER'        Then DialogStyleFromName := WS_BORDER
  Else If U = 'WS_DLGFRAME'      Then DialogStyleFromName := WS_DLGFRAME
  Else If U = 'WS_VSCROLL'       Then DialogStyleFromName := WS_VSCROLL
  Else If U = 'WS_HSCROLL'       Then DialogStyleFromName := WS_HSCROLL
  Else If U = 'WS_SYSMENU'       Then DialogStyleFromName := WS_SYSMENU
  Else If U = 'WS_THICKFRAME'    Then DialogStyleFromName := WS_THICKFRAME
  Else If U = 'WS_GROUP'         Then DialogStyleFromName := WS_GROUP
  Else If U = 'WS_TABSTOP'       Then DialogStyleFromName := WS_TABSTOP
  Else If U = 'WS_MINIMIZEBOX'   Then DialogStyleFromName := WS_MINIMIZEBOX
  Else If U = 'WS_MAXIMIZEBOX'   Then DialogStyleFromName := WS_MAXIMIZEBOX
  { Styles de dialogue DS_* }
  Else If U = 'DS_ABSALIGN'      Then DialogStyleFromName := DS_ABSALIGN
  Else If U = 'DS_SYSMODAL'      Then DialogStyleFromName := DS_SYSMODAL
  Else If U = 'DS_3DLOOK'        Then DialogStyleFromName := DS_3DLOOK
  Else If U = 'DS_FIXEDSYS'      Then DialogStyleFromName := DS_FIXEDSYS
  Else If U = 'DS_NOFAILCREATE'  Then DialogStyleFromName := DS_NOFAILCREATE
  Else If U = 'DS_LOCALEDIT'     Then DialogStyleFromName := DS_LOCALEDIT
  Else If U = 'DS_SETFONT'       Then DialogStyleFromName := DS_SETFONT
  Else If U = 'DS_MODALFRAME'    Then DialogStyleFromName := DS_MODALFRAME
  Else If U = 'DS_NOIDLEMSG'     Then DialogStyleFromName := DS_NOIDLEMSG
  Else If U = 'DS_SETFOREGROUND' Then DialogStyleFromName := DS_SETFOREGROUND
  Else If U = 'DS_CONTROL'       Then DialogStyleFromName := DS_CONTROL
  Else If U = 'DS_CENTER'        Then DialogStyleFromName := DS_CENTER
  Else If U = 'DS_CENTERMOUSE'   Then DialogStyleFromName := DS_CENTERMOUSE
  Else If U = 'DS_CONTEXTHELP'   Then DialogStyleFromName := DS_CONTEXTHELP
  Else If U = 'DS_SHELLFONT'     Then DialogStyleFromName := DS_SHELLFONT;
End;

{ ----- Function ControlStyleFromName ----- }
{ Convertit un nom de style de controle en valeur }
Function ControlStyleFromName(Const S: TString): LongInt;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  ControlStyleFromName := 0;
  { Styles de boutons BS_* }
  If U = 'BS_PUSHBUTTON'       Then ControlStyleFromName := BS_PUSHBUTTON
  Else If U = 'BS_DEFPUSHBUTTON'   Then ControlStyleFromName := BS_DEFPUSHBUTTON
  Else If U = 'BS_CHECKBOX'        Then ControlStyleFromName := BS_CHECKBOX
  Else If U = 'BS_AUTOCHECKBOX'    Then ControlStyleFromName := BS_AUTOCHECKBOX
  Else If U = 'BS_RADIOBUTTON'     Then ControlStyleFromName := BS_RADIOBUTTON
  Else If U = 'BS_3STATE'          Then ControlStyleFromName := BS_3STATE
  Else If U = 'BS_AUTO3STATE'      Then ControlStyleFromName := BS_AUTO3STATE
  Else If U = 'BS_GROUPBOX'        Then ControlStyleFromName := BS_GROUPBOX
  Else If U = 'BS_AUTORADIOBUTTON' Then ControlStyleFromName := BS_AUTORADIOBUTTON
  Else If U = 'BS_LEFTTEXT'        Then ControlStyleFromName := BS_LEFTTEXT
  { Styles de texte statique SS_* }
  Else If U = 'SS_LEFT'            Then ControlStyleFromName := SS_LEFT
  Else If U = 'SS_CENTER'          Then ControlStyleFromName := SS_CENTER
  Else If U = 'SS_RIGHT'           Then ControlStyleFromName := SS_RIGHT
  Else If U = 'SS_ICON'            Then ControlStyleFromName := SS_ICON
  Else If U = 'SS_BLACKRECT'       Then ControlStyleFromName := SS_BLACKRECT
  Else If U = 'SS_GRAYRECT'        Then ControlStyleFromName := SS_GRAYRECT
  Else If U = 'SS_WHITERECT'       Then ControlStyleFromName := SS_WHITERECT
  Else If U = 'SS_BLACKFRAME'      Then ControlStyleFromName := SS_BLACKFRAME
  Else If U = 'SS_GRAYFRAME'       Then ControlStyleFromName := SS_GRAYFRAME
  Else If U = 'SS_WHITEFRAME'      Then ControlStyleFromName := SS_WHITEFRAME
  Else If U = 'SS_SIMPLE'          Then ControlStyleFromName := SS_SIMPLE
  Else If U = 'SS_BITMAP'          Then ControlStyleFromName := SS_BITMAP
  Else If U = 'SS_CENTERIMAGE'     Then ControlStyleFromName := SS_CENTERIMAGE
  { Styles d editbox ES_* }
  Else If U = 'ES_LEFT'            Then ControlStyleFromName := ES_LEFT
  Else If U = 'ES_CENTER'          Then ControlStyleFromName := ES_CENTER
  Else If U = 'ES_RIGHT'           Then ControlStyleFromName := ES_RIGHT
  Else If U = 'ES_MULTILINE'       Then ControlStyleFromName := ES_MULTILINE
  Else If U = 'ES_UPPERCASE'       Then ControlStyleFromName := ES_UPPERCASE
  Else If U = 'ES_LOWERCASE'       Then ControlStyleFromName := ES_LOWERCASE
  Else If U = 'ES_PASSWORD'        Then ControlStyleFromName := ES_PASSWORD
  Else If U = 'ES_AUTOVSCROLL'     Then ControlStyleFromName := ES_AUTOVSCROLL
  Else If U = 'ES_AUTOHSCROLL'     Then ControlStyleFromName := ES_AUTOHSCROLL
  Else If U = 'ES_NOHIDESEL'       Then ControlStyleFromName := ES_NOHIDESEL
  Else If U = 'ES_READONLY'        Then ControlStyleFromName := ES_READONLY
  Else If U = 'ES_WANTRETURN'      Then ControlStyleFromName := ES_WANTRETURN
  { Styles de listbox LBS_* }
  Else If U = 'LBS_NOTIFY'         Then ControlStyleFromName := LBS_NOTIFY
  Else If U = 'LBS_SORT'           Then ControlStyleFromName := LBS_SORT
  Else If U = 'LBS_NOREDRAW'       Then ControlStyleFromName := LBS_NOREDRAW
  Else If U = 'LBS_MULTIPLESEL'    Then ControlStyleFromName := LBS_MULTIPLESEL
  Else If U = 'LBS_HASSTRINGS'     Then ControlStyleFromName := LBS_HASSTRINGS
  Else If U = 'LBS_USETABSTOPS'    Then ControlStyleFromName := LBS_USETABSTOPS
  { Styles de combobox CBS_* }
  Else If U = 'CBS_SIMPLE'         Then ControlStyleFromName := CBS_SIMPLE
  Else If U = 'CBS_DROPDOWN'       Then ControlStyleFromName := CBS_DROPDOWN
  Else If U = 'CBS_DROPDOWNLIST'   Then ControlStyleFromName := CBS_DROPDOWNLIST
  Else If U = 'CBS_AUTOHSCROLL'    Then ControlStyleFromName := CBS_AUTOHSCROLL
  Else If U = 'CBS_SORT'           Then ControlStyleFromName := CBS_SORT
  Else If U = 'CBS_HASSTRINGS'     Then ControlStyleFromName := CBS_HASSTRINGS
  { Styles generiques WS_* pour controles }
  Else If U = 'WS_CHILD'           Then ControlStyleFromName := WS_CHILD
  Else If U = 'WS_VISIBLE'         Then ControlStyleFromName := WS_VISIBLE
  Else If U = 'WS_DISABLED'        Then ControlStyleFromName := WS_DISABLED
  Else If U = 'WS_GROUP'           Then ControlStyleFromName := WS_GROUP
  Else If U = 'WS_TABSTOP'         Then ControlStyleFromName := WS_TABSTOP
  Else If U = 'WS_BORDER'          Then ControlStyleFromName := WS_BORDER
  Else If U = 'WS_VSCROLL'         Then ControlStyleFromName := WS_VSCROLL
  Else If U = 'WS_HSCROLL'         Then ControlStyleFromName := WS_HSCROLL;
End;

{ ----- Function IsControlKeyword ----- }
{ Verifie si le token est un mot-cle de controle de dialogue }
Function IsControlKeyword(Const S: TString): Boolean;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  IsControlKeyword := (U = 'PUSHBUTTON') Or (U = 'DEFPUSHBUTTON') Or
                     (U = 'CHECKBOX') Or (U = 'AUTOCHECKBOX') Or
                     (U = 'RADIOBUTTON') Or (U = 'AUTORADIOBUTTON') Or
                     (U = 'GROUPBOX') Or (U = 'LTEXT') Or
                     (U = 'RTEXT') Or (U = 'CTEXT') Or
                     (U = 'EDITTEXT') Or (U = 'COMBOBOX') Or
                     (U = 'LISTBOX') Or (U = 'SCROLLBAR') Or
                     (U = 'ICON') Or (U = 'CONTROL') Or
                     (U = 'STATE3') Or (U = 'AUTO3STATE');
End;

{ ----- Procedure InitDialogTemplate ----- }
{ Initialise le template de dialogue }
Procedure InitDialogTemplate;
Begin
  DialogTemplate.Style    := 0;
  DialogTemplate.ExStyle  := 0;
  DialogTemplate.X        := 0;
  DialogTemplate.Y        := 0;
  DialogTemplate.CX       := 0;
  DialogTemplate.CY       := 0;
  DialogTemplate.Menu     := '';
  DialogTemplate.MenuIsId := False;
  DialogTemplate.MenuId   := 0;
  DialogTemplate.DlgClass := '';
  DialogTemplate.ClassIsId:= False;
  DialogTemplate.ClassId  := 0;
  DialogTemplate.Title    := '';
  DialogTemplate.FontName := '';
  DialogTemplate.FontSize := 8;
  DialogTemplate.IsEx     := False;
  DialogCtrlCount := 0;
End;

{ ----- Procedure AddDialogControl ----- }
{ Ajoute un controle a la liste }
Procedure AddDialogControl(Style, ExStyle: LongInt; X, Y, CX, CY: Integer;
  Id: Word; Const CtrlClass: TString; ClassIsId: Boolean; ClassId: Word;
  Const Text: TString; TextIsId: Boolean; TextId: Word);
Begin
  If DialogCtrlCount < MAX_DIALOG_CTRL Then
  Begin
    Inc(DialogCtrlCount);
    DialogControls[DialogCtrlCount].Style     := Style;
    DialogControls[DialogCtrlCount].ExStyle   := ExStyle;
    DialogControls[DialogCtrlCount].X         := X;
    DialogControls[DialogCtrlCount].Y         := Y;
    DialogControls[DialogCtrlCount].CX        := CX;
    DialogControls[DialogCtrlCount].CY        := CY;
    DialogControls[DialogCtrlCount].Id        := Id;
    DialogControls[DialogCtrlCount].CtrlClass := CtrlClass;
    DialogControls[DialogCtrlCount].ClassIsId := ClassIsId;
    DialogControls[DialogCtrlCount].ClassId   := ClassId;
    DialogControls[DialogCtrlCount].Text      := Text;
    DialogControls[DialogCtrlCount].TextIsId  := TextIsId;
    DialogControls[DialogCtrlCount].TextId    := TextId;
  End;
End;

{ ----- Procedure ParseDialogControl ----- }
{ Parse un controle de dialogue }
Procedure ParseDialogControl;
Var
  CtrlType    : TString;
  CtrlText    : TString;
  CtrlId      : Word;
  CtrlX       : Integer;
  CtrlY       : Integer;
  CtrlCX      : Integer;
  CtrlCY      : Integer;
  CtrlStyle   : LongInt;
  CtrlExStyle : LongInt;
  CtrlClass   : TString;
  ClassIsId   : Boolean;
  ClassId     : Word;
  TextIsId    : Boolean;
  TextId      : Word;
  U           : TString;
Begin
  CtrlType := UpCaseStr(CurrToken.Value);
  NextToken;  { Consommer le mot-cle }

  CtrlText    := '';
  CtrlId      := 0;
  CtrlX       := 0;
  CtrlY       := 0;
  CtrlCX      := 0;
  CtrlCY      := 0;
  CtrlStyle   := WS_CHILD Or WS_VISIBLE;
  CtrlExStyle := 0;
  CtrlClass   := '';
  ClassIsId   := False;
  ClassId     := 0;
  TextIsId    := False;
  TextId      := 0;

  { Determiner la classe et les styles par defaut selon le type }
  If CtrlType = 'PUSHBUTTON' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_PUSHBUTTON Or WS_TABSTOP;
  End
  Else If CtrlType = 'DEFPUSHBUTTON' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_DEFPUSHBUTTON Or WS_TABSTOP;
  End
  Else If CtrlType = 'CHECKBOX' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_CHECKBOX Or WS_TABSTOP;
  End
  Else If CtrlType = 'AUTOCHECKBOX' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_AUTOCHECKBOX Or WS_TABSTOP;
  End
  Else If CtrlType = 'RADIOBUTTON' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_RADIOBUTTON Or WS_TABSTOP;
  End
  Else If CtrlType = 'AUTORADIOBUTTON' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_AUTORADIOBUTTON Or WS_TABSTOP;
  End
  Else If CtrlType = 'GROUPBOX' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_GROUPBOX;
  End
  Else If CtrlType = 'LTEXT' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_STATIC;
    CtrlStyle := CtrlStyle Or SS_LEFT;
  End
  Else If CtrlType = 'RTEXT' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_STATIC;
    CtrlStyle := CtrlStyle Or SS_RIGHT;
  End
  Else If CtrlType = 'CTEXT' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_STATIC;
    CtrlStyle := CtrlStyle Or SS_CENTER;
  End
  Else If CtrlType = 'ICON' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_STATIC;
    CtrlStyle := CtrlStyle Or SS_ICON;
  End
  Else If CtrlType = 'EDITTEXT' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_EDIT;
    CtrlStyle := CtrlStyle Or ES_LEFT Or WS_BORDER Or WS_TABSTOP;
  End
  Else If CtrlType = 'COMBOBOX' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_COMBOBOX;
    CtrlStyle := CtrlStyle Or CBS_DROPDOWN Or WS_TABSTOP;
  End
  Else If CtrlType = 'LISTBOX' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_LISTBOX;
    CtrlStyle := CtrlStyle Or LBS_NOTIFY Or WS_BORDER Or WS_TABSTOP;
  End
  Else If CtrlType = 'SCROLLBAR' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_SCROLLBAR;
  End
  Else If CtrlType = 'STATE3' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_3STATE Or WS_TABSTOP;
  End
  Else If CtrlType = 'AUTO3STATE' Then
  Begin
    ClassIsId := True;
    ClassId   := DC_BUTTON;
    CtrlStyle := CtrlStyle Or BS_AUTO3STATE Or WS_TABSTOP;
  End
  Else If CtrlType = 'CONTROL' Then
  Begin
    { Format generique CONTROL text, id, class, style, x, y, cx, cy }
    ClassIsId := False;
  End;

  { Lire le texte du controle (sauf pour certains types) }
  If (CtrlType <> 'EDITTEXT') And (CtrlType <> 'COMBOBOX') And
     (CtrlType <> 'LISTBOX') And (CtrlType <> 'SCROLLBAR') Then
  Begin
    If CurrToken.Kind = TK_STRING Then
    Begin
      CtrlText := CurrToken.Value;
      NextToken;
    End
    Else If CurrToken.Kind = TK_NUMBER Then
    Begin
      { Texte est un ID de ressource (ex: pour ICON) }
      TextIsId := True;
      TextId   := StrToInt(CurrToken.Value);
      NextToken;
    End;

    { Attendre la virgule }
    If CurrToken.Kind = TK_COMMA Then
      NextToken;
  End;

  { Lire l identifiant du controle }
  If CurrToken.Kind = TK_NUMBER Then
    CtrlId := StrToInt(CurrToken.Value)
  Else If CurrToken.Kind = TK_IDENT Then
    CtrlId := ParseExpression;  { Peut etre une constante }
  NextToken;

  { Pour CONTROL, lire la classe apres l ID }
  If CtrlType = 'CONTROL' Then
  Begin
    If CurrToken.Kind = TK_COMMA Then
      NextToken;
    If CurrToken.Kind = TK_STRING Then
    Begin
      CtrlClass := CurrToken.Value;
      U := UpCaseStr(CtrlClass);
      { Verifier si c est une classe predefinie }
      If U = 'BUTTON' Then
      Begin
        ClassIsId := True;
        ClassId := DC_BUTTON;
      End
      Else If U = 'EDIT' Then
      Begin
        ClassIsId := True;
        ClassId := DC_EDIT;
      End
      Else If U = 'STATIC' Then
      Begin
        ClassIsId := True;
        ClassId := DC_STATIC;
      End
      Else If U = 'LISTBOX' Then
      Begin
        ClassIsId := True;
        ClassId := DC_LISTBOX;
      End
      Else If U = 'SCROLLBAR' Then
      Begin
        ClassIsId := True;
        ClassId := DC_SCROLLBAR;
      End
      Else If U = 'COMBOBOX' Then
      Begin
        ClassIsId := True;
        ClassId := DC_COMBOBOX;
      End;
      NextToken;
    End;

    { Lire le style pour CONTROL }
    If CurrToken.Kind = TK_COMMA Then
      NextToken;
    If CurrToken.Kind = TK_NUMBER Then
    Begin
      CtrlStyle := StrToInt(CurrToken.Value);
      NextToken;
    End
    Else If CurrToken.Kind = TK_IDENT Then
    Begin
      CtrlStyle := WS_CHILD Or WS_VISIBLE;
      While (CurrToken.Kind = TK_IDENT) Or (CurrToken.Kind = TK_PIPE) Do
      Begin
        If CurrToken.Kind = TK_IDENT Then
        Begin
          CtrlStyle := CtrlStyle Or ControlStyleFromName(CurrToken.Value);
          CtrlStyle := CtrlStyle Or DialogStyleFromName(CurrToken.Value);
        End;
        NextToken;
      End;
    End;
  End;

  { Lire les coordonnees : x, y, cx, cy }
  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    CtrlX := StrToInt(CurrToken.Value);
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    CtrlY := StrToInt(CurrToken.Value);
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    CtrlCX := StrToInt(CurrToken.Value);
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    CtrlCY := StrToInt(CurrToken.Value);
    NextToken;
  End;

  { Lire les styles optionnels supplementaires }
  While CurrToken.Kind = TK_COMMA Do
  Begin
    NextToken;
    If CurrToken.Kind = TK_NUMBER Then
    Begin
      CtrlStyle := CtrlStyle Or StrToInt(CurrToken.Value);
      NextToken;
    End
    Else If CurrToken.Kind = TK_IDENT Then
    Begin
      CtrlStyle := CtrlStyle Or ControlStyleFromName(CurrToken.Value);
      CtrlStyle := CtrlStyle Or DialogStyleFromName(CurrToken.Value);
      NextToken;
    End;

    While CurrToken.Kind = TK_PIPE Do
    Begin
      NextToken;
      If CurrToken.Kind = TK_IDENT Then
      Begin
        CtrlStyle := CtrlStyle Or ControlStyleFromName(CurrToken.Value);
        CtrlStyle := CtrlStyle Or DialogStyleFromName(CurrToken.Value);
        NextToken;
      End
      Else If CurrToken.Kind = TK_NUMBER Then
      Begin
        CtrlStyle := CtrlStyle Or StrToInt(CurrToken.Value);
        NextToken;
      End;
    End;
  End;

  { Ajouter le controle }
  AddDialogControl(CtrlStyle, CtrlExStyle, CtrlX, CtrlY, CtrlCX, CtrlCY,
    CtrlId, CtrlClass, ClassIsId, ClassId, CtrlText, TextIsId, TextId);
End;

{ ----- Procedure ParseDialog ----- }
{ Parse un bloc DIALOG ... BEGIN ... END }
Procedure ParseDialog(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word; IsEx: Boolean);
Var
  DlgX, DlgY, DlgCX, DlgCY : Integer;
  U : TString;
Begin
  { Initialiser le template }
  InitDialogTemplate;
  DialogTemplate.IsEx := IsEx;

  { Styles par defaut pour un dialogue }
  DialogTemplate.Style := WS_POPUP Or WS_BORDER Or WS_SYSMENU Or DS_MODALFRAME;

  { Lire les coordonnees x, y, cx, cy }
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    DlgX := StrToInt(CurrToken.Value);
    DialogTemplate.X := DlgX;
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    DlgY := StrToInt(CurrToken.Value);
    DialogTemplate.Y := DlgY;
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    DlgCX := StrToInt(CurrToken.Value);
    DialogTemplate.CX := DlgCX;
    NextToken;
  End;

  If CurrToken.Kind = TK_COMMA Then
    NextToken;
  If CurrToken.Kind = TK_NUMBER Then
  Begin
    DlgCY := StrToInt(CurrToken.Value);
    DialogTemplate.CY := DlgCY;
    NextToken;
  End;

  { Lire les options du dialogue avant BEGIN }
  While (CurrToken.Kind <> TK_BEGIN) And (CurrToken.Kind <> TK_LBRACE) And
        (CurrToken.Kind <> TK_EOF) Do
  Begin
    If CurrToken.Kind = TK_IDENT Then
    Begin
      U := UpCaseStr(CurrToken.Value);

      If U = 'STYLE' Then
      Begin
        NextToken;
        DialogTemplate.Style := 0;
        While (CurrToken.Kind = TK_NUMBER) Or (CurrToken.Kind = TK_IDENT) Or
              (CurrToken.Kind = TK_PIPE) Or (CurrToken.Kind = TK_NOT) Do
        Begin
          If CurrToken.Kind = TK_NUMBER Then
            DialogTemplate.Style := DialogTemplate.Style Or StrToInt(CurrToken.Value)
          Else If CurrToken.Kind = TK_IDENT Then
            DialogTemplate.Style := DialogTemplate.Style Or DialogStyleFromName(CurrToken.Value)
          Else If CurrToken.Kind = TK_NOT Then
          Begin
            NextToken;
            If CurrToken.Kind = TK_IDENT Then
              DialogTemplate.Style := DialogTemplate.Style And Not DialogStyleFromName(CurrToken.Value);
          End;
          NextToken;
        End;
      End
      Else If U = 'EXSTYLE' Then
      Begin
        NextToken;
        DialogTemplate.ExStyle := 0;
        While (CurrToken.Kind = TK_NUMBER) Or (CurrToken.Kind = TK_IDENT) Or
              (CurrToken.Kind = TK_PIPE) Do
        Begin
          If CurrToken.Kind = TK_NUMBER Then
            DialogTemplate.ExStyle := DialogTemplate.ExStyle Or StrToInt(CurrToken.Value)
          Else If CurrToken.Kind = TK_IDENT Then
            DialogTemplate.ExStyle := DialogTemplate.ExStyle Or DialogStyleFromName(CurrToken.Value);
          NextToken;
        End;
      End
      Else If U = 'CAPTION' Then
      Begin
        NextToken;
        If CurrToken.Kind = TK_STRING Then
        Begin
          DialogTemplate.Title := CurrToken.Value;
          DialogTemplate.Style := DialogTemplate.Style Or WS_CAPTION;
          NextToken;
        End;
      End
      Else If U = 'FONT' Then
      Begin
        NextToken;
        { Lire la taille de police }
        If CurrToken.Kind = TK_NUMBER Then
        Begin
          DialogTemplate.FontSize := StrToInt(CurrToken.Value);
          NextToken;
        End;
        If CurrToken.Kind = TK_COMMA Then
          NextToken;
        { Lire le nom de la police }
        If CurrToken.Kind = TK_STRING Then
        Begin
          DialogTemplate.FontName := CurrToken.Value;
          DialogTemplate.Style := DialogTemplate.Style Or DS_SETFONT;
          NextToken;
        End;
      End
      Else If U = 'CLASS' Then
      Begin
        NextToken;
        If CurrToken.Kind = TK_STRING Then
        Begin
          DialogTemplate.DlgClass := CurrToken.Value;
          NextToken;
        End
        Else If CurrToken.Kind = TK_NUMBER Then
        Begin
          DialogTemplate.ClassIsId := True;
          DialogTemplate.ClassId := StrToInt(CurrToken.Value);
          NextToken;
        End;
      End
      Else If U = 'MENU' Then
      Begin
        NextToken;
        If CurrToken.Kind = TK_STRING Then
        Begin
          DialogTemplate.Menu := CurrToken.Value;
          NextToken;
        End
        Else If CurrToken.Kind = TK_NUMBER Then
        Begin
          DialogTemplate.MenuIsId := True;
          DialogTemplate.MenuId := StrToInt(CurrToken.Value);
          NextToken;
        End
        Else If CurrToken.Kind = TK_IDENT Then
        Begin
          DialogTemplate.Menu := CurrToken.Value;
          NextToken;
        End;
      End
      Else If U = 'LANGUAGE' Then
      Begin
        NextToken;
        ParseLanguageDirective;
      End
      Else
      Begin
        { Ignorer les options inconnues }
        NextToken;
      End;
    End
    Else
    Begin
      NextToken;
    End;
  End;

  { Verifier BEGIN ou accolade }
  If (CurrToken.Kind <> TK_BEGIN) And (CurrToken.Kind <> TK_LBRACE) Then
  Begin
    SyntaxError('BEGIN ou { attendu apres les options du dialogue');
    Exit;
  End;
  NextToken;  { Consommer BEGIN }

  { Lire les controles }
  While (CurrToken.Kind <> TK_END) And (CurrToken.Kind <> TK_RBRACE) And
        (CurrToken.Kind <> TK_EOF) Do
  Begin
    If CurrToken.Kind = TK_IDENT Then
    Begin
      If IsControlKeyword(CurrToken.Value) Then
        ParseDialogControl
      Else
        NextToken;  { Ignorer les mots-cles inconnus }
    End
    Else
    Begin
      NextToken;
    End;
  End;

  { Consommer END }
  If (CurrToken.Kind = TK_END) Or (CurrToken.Kind = TK_RBRACE) Then
    NextToken;
End;

{ ----- Procedure WriteDialog ----- }
{ Ecrit une ressource dialogue dans le fichier .RES }
Procedure WriteDialog(NameIsId: Boolean; NameId: Word;
  Const NameStr: TString; MemFlags: Word; LangId: Word);
Var
  I         : Integer;
  J         : Integer;
  DataStart : LongInt;
  DataSize  : LongInt;
  ResIdx    : Integer;
  S         : TString;
Begin
  { Enregistrer la ressource dans la table }
  ResIdx := AddResource(True, RT_DIALOG, '', NameIsId, NameId, NameStr,
                       MemFlags, LangId);
  WinResBegin(RT_DIALOG, NameIsId, NameId, NameStr, MemFlags, LangId);

  { Memoriser la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire l en-tete DLGTEMPLATE }
  { DWORD style }
  WriteDWord(DialogTemplate.Style);
  { DWORD dwExtendedStyle }
  WriteDWord(DialogTemplate.ExStyle);
  { WORD cdit (nombre de controles) }
  WriteWord(DialogCtrlCount);
  { short x }
  WriteWord(DialogTemplate.X);
  { short y }
  WriteWord(DialogTemplate.Y);
  { short cx }
  WriteWord(DialogTemplate.CX);
  { short cy }
  WriteWord(DialogTemplate.CY);

  { Menu (sz_Or_Ord) }
  If DialogTemplate.MenuIsId Then
  Begin
    WriteWord($FFFF);
    WriteWord(DialogTemplate.MenuId);
  End
  Else If DialogTemplate.Menu <> '' Then
  Begin
    S := DialogTemplate.Menu;
    For J := 1 To Length(S) Do
      WriteWChar(CharToWChar(S[J]));
    WriteWChar(0);
  End
  Else
    WriteWord(0);  { Pas de menu }

  { Classe de fenetre (sz_Or_Ord) }
  If DialogTemplate.ClassIsId Then
  Begin
    WriteWord($FFFF);
    WriteWord(DialogTemplate.ClassId);
  End
  Else If DialogTemplate.DlgClass <> '' Then
  Begin
    S := DialogTemplate.DlgClass;
    For J := 1 To Length(S) Do
      WriteWChar(CharToWChar(S[J]));
    WriteWChar(0);
  End
  Else
    WriteWord(0);  { Classe par defaut }

  { Titre (Unicode) }
  S := DialogTemplate.Title;
  For J := 1 To Length(S) Do
    WriteWChar(CharToWChar(S[J]));
  WriteWChar(0);

  { Police si DS_SETFONT }
  If (DialogTemplate.Style And DS_SETFONT) <> 0 Then
  Begin
    WriteWord(DialogTemplate.FontSize);
    S := DialogTemplate.FontName;
    For J := 1 To Length(S) Do
      WriteWChar(CharToWChar(S[J]));
    WriteWChar(0);
  End;

  { Ecrire chaque controle }
  For I := 1 To DialogCtrlCount Do
  Begin
    { Aligner sur DWORD }
    PadToAlignment(4);

    { DLGITEMTEMPLATE }
    { DWORD style }
    WriteDWord(DialogControls[I].Style);
    { DWORD dwExtendedStyle }
    WriteDWord(DialogControls[I].ExStyle);
    { short x }
    WriteWord(DialogControls[I].X);
    { short y }
    WriteWord(DialogControls[I].Y);
    { short cx }
    WriteWord(DialogControls[I].CX);
    { short cy }
    WriteWord(DialogControls[I].CY);
    { WORD id }
    WriteWord(DialogControls[I].Id);

    { Classe du controle (sz_Or_Ord) }
    If DialogControls[I].ClassIsId Then
    Begin
      WriteWord($FFFF);
      WriteWord(DialogControls[I].ClassId);
    End
    Else If DialogControls[I].CtrlClass <> '' Then
    Begin
      S := DialogControls[I].CtrlClass;
      For J := 1 To Length(S) Do
        WriteWChar(CharToWChar(S[J]));
      WriteWChar(0);
    End
    Else
    Begin
      WriteWord($FFFF);
      WriteWord(DC_STATIC);  { Par defaut }
    End;

    { Texte du controle (sz_Or_Ord) }
    If DialogControls[I].TextIsId Then
    Begin
      WriteWord($FFFF);
      WriteWord(DialogControls[I].TextId);
    End
    Else
    Begin
      S := DialogControls[I].Text;
      For J := 1 To Length(S) Do
        WriteWChar(CharToWChar(S[J]));
      WriteWChar(0);
    End;

    { WORD extraCount (toujours 0) }
    WriteWord(0);
  End;

  { Calculer la taille des donnees }
  DataSize := GetResPos - DataStart;
  WinResEnd(DataStart);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l offset dans la table des ressources }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ============================================================
  TODO 15 - COMPILATION VERSIONINFO
  ============================================================ }

{ ----- Forward declarations pour TODO 15 ----- }
Procedure WriteVersionInfo(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word); Forward;

{ ----- Function IsVersionOption ----- }
{ Verifie si le token est une option VERSIONINFO }
Function IsVersionOption(Const S : TString) : Boolean;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  IsVersionOption := (U = 'FILEVERSION') Or
                     (U = 'PRODUCTVERSION') Or
                     (U = 'FILEFLAGSMASK') Or
                     (U = 'FILEFLAGS') Or
                     (U = 'FILEOS') Or
                     (U = 'FILETYPE') Or
                     (U = 'FILESUBTYPE');
End;

{ ----- Function VersionFlagFromName ----- }
{ Retourne la valeur d une constante VERSIONINFO }
Function VersionFlagFromName(Const S : TString) : LongInt;
Var
  U : TString;
Begin
  U := UpCaseStr(S);
  { Types de fichier VFT_* }
  If U = 'VFT_UNKNOWN'    Then VersionFlagFromName := VFT_UNKNOWN
  Else If U = 'VFT_APP'   Then VersionFlagFromName := VFT_APP
  Else If U = 'VFT_DLL'   Then VersionFlagFromName := VFT_DLL
  Else If U = 'VFT_DRV'   Then VersionFlagFromName := VFT_DRV
  Else If U = 'VFT_FONT'  Then VersionFlagFromName := VFT_FONT
  Else If U = 'VFT_VXD'   Then VersionFlagFromName := VFT_VXD
  Else If U = 'VFT_STATIC_LIB' Then VersionFlagFromName := VFT_STATIC_LIB
  { Sous-types VFT2_* }
  Else If U = 'VFT2_UNKNOWN' Then VersionFlagFromName := VFT2_UNKNOWN
  Else If U = 'VFT2_DRV_PRINTER' Then VersionFlagFromName := VFT2_DRV_PRINTER
  Else If U = 'VFT2_DRV_KEYBOARD' Then VersionFlagFromName := VFT2_DRV_KEYBOARD
  Else If U = 'VFT2_DRV_LANGUAGE' Then VersionFlagFromName := VFT2_DRV_LANGUAGE
  Else If U = 'VFT2_DRV_DISPLAY' Then VersionFlagFromName := VFT2_DRV_DISPLAY
  Else If U = 'VFT2_DRV_MOUSE' Then VersionFlagFromName := VFT2_DRV_MOUSE
  Else If U = 'VFT2_DRV_NETWORK' Then VersionFlagFromName := VFT2_DRV_NETWORK
  Else If U = 'VFT2_DRV_SYSTEM' Then VersionFlagFromName := VFT2_DRV_SYSTEM
  Else If U = 'VFT2_DRV_INSTALLABLE' Then VersionFlagFromName := VFT2_DRV_INSTALLABLE
  Else If U = 'VFT2_DRV_SOUND' Then VersionFlagFromName := VFT2_DRV_SOUND
  Else If U = 'VFT2_DRV_COMM' Then VersionFlagFromName := VFT2_DRV_COMM
  Else If U = 'VFT2_FONT_RASTER' Then VersionFlagFromName := VFT2_FONT_RASTER
  Else If U = 'VFT2_FONT_VECTOR' Then VersionFlagFromName := VFT2_FONT_VECTOR
  Else If U = 'VFT2_FONT_TRUETYPE' Then VersionFlagFromName := VFT2_FONT_TRUETYPE
  { OS cibles VOS_* }
  Else If U = 'VOS_UNKNOWN' Then VersionFlagFromName := VOS_UNKNOWN
  Else If U = 'VOS_DOS'   Then VersionFlagFromName := VOS_DOS
  Else If U = 'VOS_OS216' Then VersionFlagFromName := VOS_OS216
  Else If U = 'VOS_OS232' Then VersionFlagFromName := VOS_OS232
  Else If U = 'VOS_NT'    Then VersionFlagFromName := VOS_NT
  Else If U = 'VOS__WINDOWS16' Then VersionFlagFromName := VOS__WINDOWS16
  Else If U = 'VOS__PM16' Then VersionFlagFromName := VOS__PM16
  Else If U = 'VOS__PM32' Then VersionFlagFromName := VOS__PM32
  Else If U = 'VOS__WINDOWS32' Then VersionFlagFromName := VOS__WINDOWS32
  Else If U = 'VOS_DOS_WINDOWS16' Then VersionFlagFromName := VOS_DOS_WINDOWS16
  Else If U = 'VOS_DOS_WINDOWS32' Then VersionFlagFromName := VOS_DOS_WINDOWS32
  Else If U = 'VOS_OS216_PM16' Then VersionFlagFromName := VOS_OS216_PM16
  Else If U = 'VOS_OS232_PM32' Then VersionFlagFromName := VOS_OS232_PM32
  Else If U = 'VOS_NT_WINDOWS32' Then VersionFlagFromName := VOS_NT_WINDOWS32
  { Drapeaux VS_FF_* }
  Else If U = 'VS_FF_DEBUG' Then VersionFlagFromName := VS_FF_DEBUG
  Else If U = 'VS_FF_PRERELEASE' Then VersionFlagFromName := VS_FF_PRERELEASE
  Else If U = 'VS_FF_PATCHED' Then VersionFlagFromName := VS_FF_PATCHED
  Else If U = 'VS_FF_PRIVATEBUILD' Then VersionFlagFromName := VS_FF_PRIVATEBUILD
  Else If U = 'VS_FF_INFOINFERRED' Then VersionFlagFromName := VS_FF_INFOINFERRED
  Else If U = 'VS_FF_SPECIALBUILD' Then VersionFlagFromName := VS_FF_SPECIALBUILD
  Else If U = 'VS_FFI_FILEFLAGSMASK' Then VersionFlagFromName := VS_FFI_FILEFLAGSMASK
  Else VersionFlagFromName := 0;
End;

{ ----- Procedure InitVersionInfo ----- }
{ Initialise la structure VersionInfo avec des valeurs par defaut }
Procedure InitVersionInfo;
Begin
  VersionInfo.FileVersionMS := 0;
  VersionInfo.FileVersionLS := 0;
  VersionInfo.ProductVersionMS := 0;
  VersionInfo.ProductVersionLS := 0;
  VersionInfo.FileFlagsMask := VS_FFI_FILEFLAGSMASK;
  VersionInfo.FileFlags := 0;
  VersionInfo.FileOS := VOS_NT_WINDOWS32;
  VersionInfo.FileType := VFT_APP;
  VersionInfo.FileSubtype := VFT2_UNKNOWN;
  VersionInfo.StringCount := 0;
  VersionInfo.TranslationLang := $0409;  { Anglais US par defaut }
  VersionInfo.TranslationCP := $04B0;    { Unicode }
End;

{ ----- Procedure AddVersionString ----- }
{ Ajoute une paire cle/valeur a VersionInfo }
Procedure AddVersionString(Const Key, Value : TString);
Begin
  If VersionInfo.StringCount < MAX_VERSION_STRINGS Then
  Begin
    Inc(VersionInfo.StringCount);
    VersionInfo.StringValues[VersionInfo.StringCount].Key := Key;
    VersionInfo.StringValues[VersionInfo.StringCount].Value := Value;
  End;
End;

{ ----- Function ParseVersionExpression ----- }
{ Parse une expression pour VERSIONINFO (nombre, constante, ou combinaison) }
Function ParseVersionExpression : LongInt;
Var
  Result : LongInt;
  Val    : LongInt;
  Tok    : TToken;
  Done   : Boolean;
Begin
  Result := 0;
  Done := False;

  While Not Done Do
  Begin
    Tok := CurrToken;
    If Tok.Kind = TK_NUMBER Then
    Begin
      Result := Result Or Tok.IntVal;
      NextToken;
    End
    Else If Tok.Kind = TK_IDENT Then
    Begin
      Val := VersionFlagFromName(Tok.Value);
      Result := Result Or Val;
      NextToken;
    End
    Else
      Done := True;

    { Verifier si on continue avec | }
    If (CurrToken.Kind = TK_PIPE) Then
      NextToken
    Else
      Done := True;
  End;

  ParseVersionExpression := Result;
End;

{ ----- Procedure ParseVersionInfoBlock ----- }
{ Parse le contenu d un bloc VERSIONINFO }
Procedure ParseVersionInfoBlock;
Var
  Tok    : TToken;
  InBlock : Boolean;
  Key    : TString;
  Value  : TString;
  BlockName : TString;
  CodePage  : TString;
Begin
  InBlock := True;

  While InBlock Do
  Begin
    Tok := CurrToken;

    If Tok.Kind = TK_EOF Then
      InBlock := False
    Else If (Tok.Kind = TK_IDENT) And (UpCaseStr(Tok.Value) = 'END') Then
    Begin
      NextToken;
      InBlock := False;
    End
    Else If (Tok.Kind = TK_IDENT) And (UpCaseStr(Tok.Value) = 'BLOCK') Then
    Begin
      NextToken;  { Passer BLOCK }

      { Lire le nom du bloc entre guillemets }
      If CurrToken.Kind = TK_STRING Then
      Begin
        BlockName := UpCaseStr(CurrToken.Value);
        NextToken;

        { Chercher BEGIN }
        While (CurrToken.Kind <> TK_EOF) And
              Not ((CurrToken.Kind = TK_IDENT) And
                   ((UpCaseStr(CurrToken.Value) = 'BEGIN') Or
                    (CurrToken.Value = '{'))) Do
          NextToken;

        If CurrToken.Kind <> TK_EOF Then
          NextToken;  { Passer BEGIN ou { }

        If BlockName = 'STRINGFILEINFO' Then
        Begin
          { Parser StringFileInfo - contient un bloc avec code page }
          While (CurrToken.Kind <> TK_EOF) And
                Not ((CurrToken.Kind = TK_IDENT) And
                     (UpCaseStr(CurrToken.Value) = 'END')) Do
          Begin
            If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'BLOCK') Then
            Begin
              NextToken;
              If CurrToken.Kind = TK_STRING Then
              Begin
                CodePage := CurrToken.Value;  { Ex: "040904B0" }
                { Extraire langue et code page }
                If Length(CodePage) >= 8 Then
                Begin
                  VersionInfo.TranslationLang := StrToInt('$' + Copy(CodePage, 1, 4));
                  VersionInfo.TranslationCP := StrToInt('$' + Copy(CodePage, 5, 4));
                End;
                NextToken;
              End;

              { Chercher BEGIN du bloc code page }
              While (CurrToken.Kind <> TK_EOF) And
                    Not ((CurrToken.Kind = TK_IDENT) And
                         ((UpCaseStr(CurrToken.Value) = 'BEGIN') Or
                          (CurrToken.Value = '{'))) Do
                NextToken;

              If CurrToken.Kind <> TK_EOF Then
                NextToken;

              { Parser les VALUE }
              While (CurrToken.Kind <> TK_EOF) And
                    Not ((CurrToken.Kind = TK_IDENT) And
                         (UpCaseStr(CurrToken.Value) = 'END')) Do
              Begin
                If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'VALUE') Then
                Begin
                  NextToken;
                  If CurrToken.Kind = TK_STRING Then
                  Begin
                    Key := CurrToken.Value;
                    NextToken;
                    If CurrToken.Kind = TK_COMMA Then
                      NextToken;
                    If CurrToken.Kind = TK_STRING Then
                    Begin
                      Value := CurrToken.Value;
                      AddVersionString(Key, Value);
                      NextToken;
                    End;
                  End;
                End
                Else
                  NextToken;
              End;

              If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'END') Then
                NextToken;  { Fin du bloc code page }
            End
            Else
              NextToken;
          End;

          If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'END') Then
            NextToken;  { Fin StringFileInfo }
        End
        Else If BlockName = 'VARFILEINFO' Then
        Begin
          { Parser VarFileInfo - contient VALUE "Translation", lang, cp }
          While (CurrToken.Kind <> TK_EOF) And
                Not ((CurrToken.Kind = TK_IDENT) And
                     (UpCaseStr(CurrToken.Value) = 'END')) Do
          Begin
            If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'VALUE') Then
            Begin
              NextToken;
              If (CurrToken.Kind = TK_STRING) And (UpCaseStr(CurrToken.Value) = 'TRANSLATION') Then
              Begin
                NextToken;
                If CurrToken.Kind = TK_COMMA Then
                  NextToken;
                If CurrToken.Kind = TK_NUMBER Then
                Begin
                  VersionInfo.TranslationLang := CurrToken.IntVal;
                  NextToken;
                  If CurrToken.Kind = TK_COMMA Then
                    NextToken;
                  If CurrToken.Kind = TK_NUMBER Then
                  Begin
                    VersionInfo.TranslationCP := CurrToken.IntVal;
                    NextToken;
                  End;
                End;
              End
              Else
                NextToken;
            End
            Else
              NextToken;
          End;

          If (CurrToken.Kind = TK_IDENT) And (UpCaseStr(CurrToken.Value) = 'END') Then
            NextToken;  { Fin VarFileInfo }
        End
        Else
        Begin
          { Bloc inconnu - sauter jusqu'au END correspondant }
          While (CurrToken.Kind <> TK_EOF) And
                Not ((CurrToken.Kind = TK_IDENT) And
                     (UpCaseStr(CurrToken.Value) = 'END')) Do
            NextToken;
          If CurrToken.Kind <> TK_EOF Then
            NextToken;
        End;
      End;
    End
    Else
      NextToken;  { Passer les tokens inconnus }
  End;
End;

{ ----- Procedure ParseVersionInfo ----- }
{ Parse le bloc VERSIONINFO complet }
Procedure ParseVersionInfo(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word);
Var
  Tok   : TToken;
  TokUp : TString;
  V1, V2, V3, V4 : LongInt;
Begin
  { Initialiser la structure }
  InitVersionInfo;

  { Parser les options avant BEGIN }
  While (CurrToken.Kind <> TK_EOF) And
        Not ((CurrToken.Kind = TK_IDENT) And
             ((UpCaseStr(CurrToken.Value) = 'BEGIN') Or
              (CurrToken.Value = '{'))) Do
  Begin
    Tok := CurrToken;
    If Tok.Kind = TK_IDENT Then
    Begin
      TokUp := UpCaseStr(Tok.Value);

      If TokUp = 'FILEVERSION' Then
      Begin
        NextToken;
        V1 := 0; V2 := 0; V3 := 0; V4 := 0;
        If CurrToken.Kind = TK_NUMBER Then
        Begin
          V1 := CurrToken.IntVal;
          NextToken;
          If CurrToken.Kind = TK_COMMA Then NextToken;
          If CurrToken.Kind = TK_NUMBER Then
          Begin
            V2 := CurrToken.IntVal;
            NextToken;
            If CurrToken.Kind = TK_COMMA Then NextToken;
            If CurrToken.Kind = TK_NUMBER Then
            Begin
              V3 := CurrToken.IntVal;
              NextToken;
              If CurrToken.Kind = TK_COMMA Then NextToken;
              If CurrToken.Kind = TK_NUMBER Then
              Begin
                V4 := CurrToken.IntVal;
                NextToken;
              End;
            End;
          End;
        End;
        VersionInfo.FileVersionMS := (V1 Shl 16) Or V2;
        VersionInfo.FileVersionLS := (V3 Shl 16) Or V4;
      End
      Else If TokUp = 'PRODUCTVERSION' Then
      Begin
        NextToken;
        V1 := 0; V2 := 0; V3 := 0; V4 := 0;
        If CurrToken.Kind = TK_NUMBER Then
        Begin
          V1 := CurrToken.IntVal;
          NextToken;
          If CurrToken.Kind = TK_COMMA Then NextToken;
          If CurrToken.Kind = TK_NUMBER Then
          Begin
            V2 := CurrToken.IntVal;
            NextToken;
            If CurrToken.Kind = TK_COMMA Then NextToken;
            If CurrToken.Kind = TK_NUMBER Then
            Begin
              V3 := CurrToken.IntVal;
              NextToken;
              If CurrToken.Kind = TK_COMMA Then NextToken;
              If CurrToken.Kind = TK_NUMBER Then
              Begin
                V4 := CurrToken.IntVal;
                NextToken;
              End;
            End;
          End;
        End;
        VersionInfo.ProductVersionMS := (V1 Shl 16) Or V2;
        VersionInfo.ProductVersionLS := (V3 Shl 16) Or V4;
      End
      Else If TokUp = 'FILEFLAGSMASK' Then
      Begin
        NextToken;
        VersionInfo.FileFlagsMask := ParseVersionExpression;
      End
      Else If TokUp = 'FILEFLAGS' Then
      Begin
        NextToken;
        VersionInfo.FileFlags := ParseVersionExpression;
      End
      Else If TokUp = 'FILEOS' Then
      Begin
        NextToken;
        VersionInfo.FileOS := ParseVersionExpression;
      End
      Else If TokUp = 'FILETYPE' Then
      Begin
        NextToken;
        VersionInfo.FileType := ParseVersionExpression;
      End
      Else If TokUp = 'FILESUBTYPE' Then
      Begin
        NextToken;
        VersionInfo.FileSubtype := ParseVersionExpression;
      End
      Else
        NextToken;
    End
    Else
      NextToken;
  End;

  { Passer BEGIN ou { }
  If (CurrToken.Kind = TK_IDENT) Or (CurrToken.Value = '{') Then
    NextToken;

  { Parser le contenu du bloc }
  ParseVersionInfoBlock;

  { Ecrire la ressource }
  WriteVersionInfo(NameIsId, NameId, NameStr, MemFlags, CurrentLangId);
End;

{ ----- Procedure WriteVersionInfoString ----- }
{ Ecrit un bloc String (cle, valeur) aligne }
Procedure WriteVersionInfoString(Const Key, Value : TString);
Var
  BlockStart, BlockLen : LongInt;
  ValLen : Integer;
  I : Integer;
Begin
  { Aligner sur DWORD }
  PadToAlignment(4);

  { Memoriser la position de debut }
  BlockStart := GetResPos;

  { Calculer la longueur de la valeur }
  ValLen := Length(Value) + 1;  { +1 pour le null terminator }

  { WORD wLength - sera mis a jour }
  WriteWord(0);
  { WORD wValueLength - taille de la valeur en WORDs }
  WriteWord(ValLen);
  { WORD wType = 1 (texte) }
  WriteWord(1);

  { szKey - nom de la cle en Unicode }
  For I := 1 To Length(Key) Do
    WriteWChar(CharToWChar(Key[I]));
  WriteWChar(0);  { Null terminator }

  { Aligner sur DWORD }
  PadToAlignment(4);

  { Value - valeur en Unicode }
  For I := 1 To Length(Value) Do
    WriteWChar(CharToWChar(Value[I]));
  WriteWChar(0);  { Null terminator }

  { Calculer et mettre a jour la taille du bloc }
  BlockLen := GetResPos - BlockStart;
  SeekResPos(BlockStart);
  WriteWord(BlockLen);
  SeekResPos(BlockStart + BlockLen);
End;

{ ----- Procedure WriteVersionInfo ----- }
{ Ecrit une ressource VERSIONINFO complete }
Procedure WriteVersionInfo(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word);
Var
  ResIdx      : Integer;
  DataStart   : LongInt;
  DataSize    : LongInt;
  VerInfoStart: LongInt;
  VerInfoLen  : LongInt;
  SFIStart    : LongInt;
  SFILen      : LongInt;
  STStart     : LongInt;
  STLen       : LongInt;
  VFIStart    : LongInt;
  VFILen      : LongInt;
  TransStart  : LongInt;
  TransLen    : LongInt;
  I           : Integer;
  S           : TString;
  LangCP      : TString;
Begin
  { Ajouter a la table des ressources }
  ResIdx := AddResource(True, RT_VERSION, '',
                        NameIsId, NameId, NameStr, MemFlags, LangId);

  { Ecrire l en-tete de ressource 32 bits }
  WinResBegin(RT_VERSION, NameIsId, NameId, NameStr, MemFlags, LangId);

  { Memoriser la position de debut des donnees }
  DataStart := GetResPos;

  { ===== VS_VERSIONINFO ===== }
  VerInfoStart := GetResPos;

  { WORD wLength - sera mis a jour a la fin }
  WriteWord(0);
  { WORD wValueLength = 52 (taille de VS_FIXEDFILEINFO) }
  WriteWord(52);
  { WORD wType = 0 (binaire) }
  WriteWord(0);

  { szKey = "VS_VERSION_INFO" en Unicode }
  S := 'VS_VERSION_INFO';
  For I := 1 To Length(S) Do
    WriteWChar(CharToWChar(S[I]));
  WriteWChar(0);  { Null terminator }

  { Aligner sur DWORD }
  PadToAlignment(4);

  { ===== VS_FIXEDFILEINFO (52 octets) ===== }
  { DWORD dwSignature - ecrit en deux WORDs pour eviter overflow }
  WriteWord(VS_FFI_SIGNATURE_LO);
  WriteWord(VS_FFI_SIGNATURE_HI);
  { DWORD dwStrucVersion }
  WriteDWord(VS_FFI_STRUCVERSION);
  { DWORD dwFileVersionMS }
  WriteDWord(VersionInfo.FileVersionMS);
  { DWORD dwFileVersionLS }
  WriteDWord(VersionInfo.FileVersionLS);
  { DWORD dwProductVersionMS }
  WriteDWord(VersionInfo.ProductVersionMS);
  { DWORD dwProductVersionLS }
  WriteDWord(VersionInfo.ProductVersionLS);
  { DWORD dwFileFlagsMask }
  WriteDWord(VersionInfo.FileFlagsMask);
  { DWORD dwFileFlags }
  WriteDWord(VersionInfo.FileFlags);
  { DWORD dwFileOS }
  WriteDWord(VersionInfo.FileOS);
  { DWORD dwFileType }
  WriteDWord(VersionInfo.FileType);
  { DWORD dwFileSubtype }
  WriteDWord(VersionInfo.FileSubtype);
  { DWORD dwFileDateMS }
  WriteDWord(0);
  { DWORD dwFileDateLS }
  WriteDWord(0);

  { ===== StringFileInfo ===== }
  If VersionInfo.StringCount > 0 Then
  Begin
    { Aligner sur DWORD }
    PadToAlignment(4);

    SFIStart := GetResPos;

    { WORD wLength - sera mis a jour }
    WriteWord(0);
    { WORD wValueLength = 0 }
    WriteWord(0);
    { WORD wType = 1 (texte) }
    WriteWord(1);

    { szKey = "StringFileInfo" en Unicode }
    S := 'StringFileInfo';
    For I := 1 To Length(S) Do
      WriteWChar(CharToWChar(S[I]));
    WriteWChar(0);

    { Aligner sur DWORD }
    PadToAlignment(4);

    { ===== StringTable ===== }
    STStart := GetResPos;

    { WORD wLength - sera mis a jour }
    WriteWord(0);
    { WORD wValueLength = 0 }
    WriteWord(0);
    { WORD wType = 1 (texte) }
    WriteWord(1);

    { szKey = "hhhhHHHH" (langue + codepage) en Unicode }
    LangCP := HexWord(VersionInfo.TranslationLang) +
              HexWord(VersionInfo.TranslationCP);
    For I := 1 To Length(LangCP) Do
      WriteWChar(CharToWChar(LangCP[I]));
    WriteWChar(0);

    { Aligner sur DWORD }
    PadToAlignment(4);

    { Ecrire chaque paire String (cle, valeur) }
    For I := 1 To VersionInfo.StringCount Do
      WriteVersionInfoString(VersionInfo.StringValues[I].Key,
                             VersionInfo.StringValues[I].Value);

    { Mettre a jour la taille de StringTable }
    STLen := GetResPos - STStart;
    SeekResPos(STStart);
    WriteWord(STLen);
    SeekResPos(STStart + STLen);

    { Mettre a jour la taille de StringFileInfo }
    SFILen := GetResPos - SFIStart;
    SeekResPos(SFIStart);
    WriteWord(SFILen);
    SeekResPos(SFIStart + SFILen);
  End;

  { ===== VarFileInfo ===== }
  { Aligner sur DWORD }
  PadToAlignment(4);

  VFIStart := GetResPos;

  { WORD wLength - sera mis a jour }
  WriteWord(0);
  { WORD wValueLength = 0 }
  WriteWord(0);
  { WORD wType = 1 (texte) }
  WriteWord(1);

  { szKey = "VarFileInfo" en Unicode }
  S := 'VarFileInfo';
  For I := 1 To Length(S) Do
    WriteWChar(CharToWChar(S[I]));
  WriteWChar(0);

  { Aligner sur DWORD }
  PadToAlignment(4);

  { ===== Var (Translation) ===== }
  TransStart := GetResPos;

  { WORD wLength - sera mis a jour }
  WriteWord(0);
  { WORD wValueLength = 4 (taille de Translation) }
  WriteWord(4);
  { WORD wType = 0 (binaire) }
  WriteWord(0);

  { szKey = "Translation" en Unicode }
  S := 'Translation';
  For I := 1 To Length(S) Do
    WriteWChar(CharToWChar(S[I]));
  WriteWChar(0);

  { Aligner sur DWORD }
  PadToAlignment(4);

  { Value = WORD langID, WORD codepage }
  WriteWord(VersionInfo.TranslationLang);
  WriteWord(VersionInfo.TranslationCP);

  { Mettre a jour la taille de Var (Translation) }
  TransLen := GetResPos - TransStart;
  SeekResPos(TransStart);
  WriteWord(TransLen);
  SeekResPos(TransStart + TransLen);

  { Mettre a jour la taille de VarFileInfo }
  VFILen := GetResPos - VFIStart;
  SeekResPos(VFIStart);
  WriteWord(VFILen);
  SeekResPos(VFIStart + VFILen);

  { Mettre a jour la taille totale de VS_VERSIONINFO }
  VerInfoLen := GetResPos - VerInfoStart;
  SeekResPos(VerInfoStart);
  WriteWord(VerInfoLen);
  SeekResPos(VerInfoStart + VerInfoLen);

  { Calculer la taille des donnees }
  DataSize := GetResPos - DataStart;
  WinResEnd(DataStart);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l offset dans la table des ressources }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ============================================================
  TODO 16 - COMPILATION ICON/CURSOR
  ============================================================ }

{ ----- Procedure InitIconCursor ----- }
Procedure InitIconCursor;
Begin
  NextIconId   := 1;
  NextCursorId := 1;
  IconCount    := 0;
End;

{ ----- Procedure ClearIconData ----- }
Procedure ClearIconData;
Var
  I : Integer;
Begin
  For I := 1 To IconCount Do
  Begin
    If IconData[I] <> Nil Then
    Begin
      FreeMem(IconData[I], IconDataSizes[I]);
      IconData[I] := Nil;
    End;
  End;
  IconCount := 0;
End;

{ ----- Function LoadIconFile ----- }
Function LoadIconFile(Const FileName : TString) : Boolean;
Var
  F         : File;
  Reserved  : Word;
  ResType   : Word;
  ImageCount: Word;
  I         : Integer;
  Entry     : TIconDirEntry;
  Buffer    : Pointer;
Begin
  LoadIconFile := False;
  ClearIconData;

  {$I-}
  Assign(F, FileName);
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('RC: Erreur: Impossible d''ouvrir le fichier ', FileName);
    Exit;
  End;

  { Lire l'en-tete du fichier ICO/CUR (6 octets) }
  { WORD Reserved = 0, WORD Type = 1 (ICO) ou 2 (CUR), WORD Count }
  BlockRead(F, Reserved, 2);
  BlockRead(F, ResType, 2);
  BlockRead(F, ImageCount, 2);

  If (Reserved <> 0) Or ((ResType <> 1) And (ResType <> 2)) Then
  Begin
    WriteLn('RC: Erreur: Format de fichier icone/curseur invalide');
    Close(F);
    Exit;
  End;

  If ImageCount > MAX_ICON_ENTRIES Then
    ImageCount := MAX_ICON_ENTRIES;

  IconCount := ImageCount;

  { Lire le repertoire des images (16 octets par entree) }
  For I := 1 To IconCount Do
  Begin
    BlockRead(F, Entry.Width, 1);
    BlockRead(F, Entry.Height, 1);
    BlockRead(F, Entry.ColorCount, 1);
    BlockRead(F, Entry.Reserved, 1);
    BlockRead(F, Entry.Planes, 2);
    BlockRead(F, Entry.BitCount, 2);
    BlockRead(F, Entry.BytesInRes, 4);
    BlockRead(F, Entry.ImageOffset, 4);
    IconEntries[I] := Entry;
    IconData[I] := Nil;
    IconDataSizes[I] := Entry.BytesInRes;
  End;

  { Lire les donnees de chaque image }
  For I := 1 To IconCount Do
  Begin
    If IconDataSizes[I] > 0 Then
    Begin
      GetMem(Buffer, IconDataSizes[I]);
      Seek(F, IconEntries[I].ImageOffset);
      BlockRead(F, Buffer^, IconDataSizes[I]);
      IconData[I] := Buffer;
    End;
  End;

  Close(F);
  LoadIconFile := True;
End;

{ ----- Function LoadCursorFile ----- }
Function LoadCursorFile(Const FileName : TString) : Boolean;
Begin
  { Les fichiers .CUR ont le meme format que .ICO }
  { La seule difference est ResType = 2 et Planes/BitCount = hotspot X/Y }
  LoadCursorFile := LoadIconFile(FileName);
End;

{ ----- Procedure WriteIconResource ----- }
Procedure WriteIconResource(IconId : Word; DataPtr : Pointer;
  DataSize : LongInt; MemFlags : Word; LangId : Word);
Var
  ResIdx    : Integer;
  DataStart : LongInt;
Begin
  { Ajouter a la table des ressources }
  ResIdx := AddResource(True, RT_ICON, '', True, IconId, '', MemFlags, LangId);

  { Ecrire l'en-tete }
  If Opts.Output32 Then
    WriteResHeader32(True, RT_ICON, '', True, IconId, '', DataSize, MemFlags, LangId)
  Else
    WriteResHeader16(RT_ICON, IconId, DataSize, MemFlags);

  { Enregistrer la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire les donnees de l'icone (donnees DIB) }
  WriteBytesFromPtr(DataPtr, DataSize);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l'offset }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ----- Procedure WriteCursorResource ----- }
Procedure WriteCursorResource(CursorId : Word; DataPtr : Pointer;
  DataSize : LongInt; HotspotX, HotspotY : Word; MemFlags : Word; LangId : Word);
Var
  ResIdx      : Integer;
  DataStart   : LongInt;
  TotalSize   : LongInt;
Begin
  { Pour les curseurs, on doit ajouter un en-tete de 4 octets (hotspot) }
  TotalSize := DataSize + 4;

  { Ajouter a la table des ressources }
  ResIdx := AddResource(True, RT_CURSOR, '', True, CursorId, '', MemFlags, LangId);

  { Ecrire l'en-tete }
  If Opts.Output32 Then
    WriteResHeader32(True, RT_CURSOR, '', True, CursorId, '', TotalSize, MemFlags, LangId)
  Else
    WriteResHeader16(RT_CURSOR, CursorId, TotalSize, MemFlags);

  { Enregistrer la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire le hotspot (2 WORDs) }
  WriteWord(HotspotX);
  WriteWord(HotspotY);

  { Ecrire les donnees du curseur (donnees DIB) }
  WriteBytesFromPtr(DataPtr, DataSize);

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l'offset }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, TotalSize);
End;

{ ----- Procedure WriteGroupIconHeader ----- }
Procedure WriteGroupIconHeader(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const GrpEntries : Array Of TGrpIconDirEntry;
  GrpCount : Integer; MemFlags : Word; LangId : Word);
Var
  ResIdx    : Integer;
  DataStart : LongInt;
  DataSize  : LongInt;
  I         : Integer;
Begin
  { Calculer la taille des donnees :
    6 octets pour l'en-tete + 14 octets par entree }
  DataSize := 6 + (GrpCount * 14);

  { Ajouter a la table des ressources }
  ResIdx := AddResource(True, RT_GROUP_ICON, '', NameIsId, NameId, NameStr,
                        MemFlags, LangId);

  { Ecrire l'en-tete }
  If Opts.Output32 Then
    WriteResHeader32(True, RT_GROUP_ICON, '', NameIsId, NameId, NameStr,
                     DataSize, MemFlags, LangId)
  Else
    WriteResHeader16(RT_GROUP_ICON, NameId, DataSize, MemFlags);

  { Enregistrer la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire l'en-tete du groupe (GRPICONDIR) }
  { WORD Reserved = 0 }
  WriteWord(0);
  { WORD ResType = 1 (ICON) }
  WriteWord(1);
  { WORD Count }
  WriteWord(GrpCount);

  { Ecrire chaque entree (GRPICONDIRENTRY) }
  For I := 0 To GrpCount - 1 Do
  Begin
    WriteByte(GrpEntries[I].Width);
    WriteByte(GrpEntries[I].Height);
    WriteByte(GrpEntries[I].ColorCount);
    WriteByte(GrpEntries[I].Reserved);
    WriteWord(GrpEntries[I].Planes);
    WriteWord(GrpEntries[I].BitCount);
    WriteDWord(GrpEntries[I].BytesInRes);
    WriteWord(GrpEntries[I].Id);
  End;

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l'offset }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ----- Procedure WriteGroupCursorHeader ----- }
Procedure WriteGroupCursorHeader(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const GrpEntries : Array Of TGrpIconDirEntry;
  GrpCount : Integer; MemFlags : Word; LangId : Word);
Var
  ResIdx    : Integer;
  DataStart : LongInt;
  DataSize  : LongInt;
  I         : Integer;
Begin
  { Calculer la taille des donnees :
    6 octets pour l'en-tete + 14 octets par entree }
  DataSize := 6 + (GrpCount * 14);

  { Ajouter a la table des ressources }
  ResIdx := AddResource(True, RT_GROUP_CURSOR, '', NameIsId, NameId, NameStr,
                        MemFlags, LangId);

  { Ecrire l'en-tete }
  If Opts.Output32 Then
    WriteResHeader32(True, RT_GROUP_CURSOR, '', NameIsId, NameId, NameStr,
                     DataSize, MemFlags, LangId)
  Else
    WriteResHeader16(RT_GROUP_CURSOR, NameId, DataSize, MemFlags);

  { Enregistrer la position de debut des donnees }
  DataStart := GetResPos;

  { Ecrire l'en-tete du groupe (GRPCURSORDIR) }
  { WORD Reserved = 0 }
  WriteWord(0);
  { WORD ResType = 2 (CURSOR) }
  WriteWord(2);
  { WORD Count }
  WriteWord(GrpCount);

  { Ecrire chaque entree (GRPCURSORDIRENTRY) }
  For I := 0 To GrpCount - 1 Do
  Begin
    { Pour les curseurs, Width et Height sont des WORDs }
    WriteWord(GrpEntries[I].Width);
    WriteWord(GrpEntries[I].Height);
    WriteWord(GrpEntries[I].Planes);
    WriteWord(GrpEntries[I].BitCount);
    WriteDWord(GrpEntries[I].BytesInRes + 4); { +4 pour le hotspot }
    WriteWord(GrpEntries[I].Id);
  End;

  { Aligner sur 4 octets }
  PadToAlignment(4);

  { Mettre a jour la taille et l'offset }
  SetResourceDataOfs(ResIdx, DataStart);
  SetResourceDataSize(ResIdx, DataSize);
End;

{ ----- Procedure WriteIcon ----- }
Procedure WriteIcon(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const FileName : TString;
  MemFlags : Word; LangId : Word);
Var
  I          : Integer;
  GrpEntries : Array[0..MAX_ICON_ENTRIES-1] Of TGrpIconDirEntry;
  IconIds    : Array[1..MAX_ICON_ENTRIES] Of Word;
Begin
  { Charger le fichier icone }
  If Not LoadIconFile(FileName) Then
  Begin
    FatalError('Impossible de charger le fichier icone: ' + FileName);
    Exit;
  End;

  If IconCount = 0 Then
  Begin
    FatalError('Fichier icone vide ou invalide: ' + FileName);
    Exit;
  End;

  { Ecrire chaque image comme ressource RT_ICON individuelle }
  For I := 1 To IconCount Do
  Begin
    IconIds[I] := NextIconId;
    WriteIconResource(NextIconId, IconData[I], IconDataSizes[I], MemFlags, LangId);
    Inc(NextIconId);
  End;

  { Creer les entrees pour le groupe }
  For I := 1 To IconCount Do
  Begin
    GrpEntries[I-1].Width      := IconEntries[I].Width;
    GrpEntries[I-1].Height     := IconEntries[I].Height;
    GrpEntries[I-1].ColorCount := IconEntries[I].ColorCount;
    GrpEntries[I-1].Reserved   := 0;
    GrpEntries[I-1].Planes     := IconEntries[I].Planes;
    GrpEntries[I-1].BitCount   := IconEntries[I].BitCount;
    GrpEntries[I-1].BytesInRes := IconEntries[I].BytesInRes;
    GrpEntries[I-1].Id         := IconIds[I];
  End;

  { Ecrire la ressource RT_GROUP_ICON }
  WriteGroupIconHeader(NameIsId, NameId, NameStr, GrpEntries, IconCount,
                       MemFlags, LangId);

  { Liberer les donnees }
  ClearIconData;

  If Opts.Verbose Then
    WriteLn('  ICON ', FileName, ' -> ', IconCount, ' image(s)');
End;

{ ----- Procedure WriteCursor ----- }
Procedure WriteCursor(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const FileName : TString;
  MemFlags : Word; LangId : Word);
Var
  I          : Integer;
  GrpEntries : Array[0..MAX_ICON_ENTRIES-1] Of TGrpIconDirEntry;
  CursorIds  : Array[1..MAX_ICON_ENTRIES] Of Word;
  HotspotX   : Word;
  HotspotY   : Word;
Begin
  { Charger le fichier curseur }
  If Not LoadCursorFile(FileName) Then
  Begin
    FatalError('Impossible de charger le fichier curseur: ' + FileName);
    Exit;
  End;

  If IconCount = 0 Then
  Begin
    FatalError('Fichier curseur vide ou invalide: ' + FileName);
    Exit;
  End;

  { Ecrire chaque image comme ressource RT_CURSOR individuelle }
  For I := 1 To IconCount Do
  Begin
    CursorIds[I] := NextCursorId;
    { Pour les curseurs, Planes contient hotspot X et BitCount contient hotspot Y }
    HotspotX := IconEntries[I].Planes;
    HotspotY := IconEntries[I].BitCount;
    WriteCursorResource(NextCursorId, IconData[I], IconDataSizes[I],
                        HotspotX, HotspotY, MemFlags, LangId);
    Inc(NextCursorId);
  End;

  { Creer les entrees pour le groupe }
  For I := 1 To IconCount Do
  Begin
    GrpEntries[I-1].Width      := IconEntries[I].Width;
    GrpEntries[I-1].Height     := IconEntries[I].Height;
    GrpEntries[I-1].ColorCount := IconEntries[I].ColorCount;
    GrpEntries[I-1].Reserved   := 0;
    { Pour les curseurs dans le groupe, Planes et BitCount sont les vraies valeurs }
    GrpEntries[I-1].Planes     := 1;  { Toujours 1 pour les curseurs }
    GrpEntries[I-1].BitCount   := 1;  { Bits par pixel, typiquement 1 pour curseurs }
    GrpEntries[I-1].BytesInRes := IconEntries[I].BytesInRes;
    GrpEntries[I-1].Id         := CursorIds[I];
  End;

  { Ecrire la ressource RT_GROUP_CURSOR }
  WriteGroupCursorHeader(NameIsId, NameId, NameStr, GrpEntries, IconCount,
                         MemFlags, LangId);

  { Liberer les donnees }
  ClearIconData;

  If Opts.Verbose Then
    WriteLn('  CURSOR ', FileName, ' -> ', IconCount, ' image(s)');
End;

{ ----- Procedure ParseIcon ----- }
Procedure ParseIcon(NameIsId : Boolean; NameId : Word; Const NameStr : TString);
Var
  MemFlags : Word;
  FileName : TString;
Begin
  { Lire les options memoire }
  MemFlags := ParseMemoryOptions;

  { Lire le nom du fichier }
  FileName := ExpectString;

  { Ecrire la ressource }
  WriteIcon(NameIsId, NameId, NameStr, FileName, MemFlags, CurrentLangId);
End;

{ ----- Procedure ParseCursor ----- }
Procedure ParseCursor(NameIsId : Boolean; NameId : Word; Const NameStr : TString);
Var
  MemFlags : Word;
  FileName : TString;
Begin
  { Lire les options memoire }
  MemFlags := ParseMemoryOptions;

  { Lire le nom du fichier }
  FileName := ExpectString;

  { Ecrire la ressource }
  WriteCursor(NameIsId, NameId, NameStr, FileName, MemFlags, CurrentLangId);
End;

{ ============================================================
  TODO 17 : COMPILATION BITMAP
  ============================================================ }

{ ----- Procedure InitBitmap ----- }
{ Initialise les variables globales pour le traitement des bitmaps }
Procedure InitBitmap;
Begin
  BitmapData := Nil;
  BitmapDataSize := 0;
End;

{ ----- Procedure ClearBitmapData ----- }
{ Libere la memoire du bitmap }
Procedure ClearBitmapData;
Begin
  If BitmapData <> Nil Then
  Begin
    FreeMem(BitmapData, BitmapDataSize);
    BitmapData := Nil;
    BitmapDataSize := 0;
  End;
End;

{ ----- Procedure LoadBitmapFile ----- }
{ Charge un fichier .bmp et extrait les donnees DIB (sans BITMAPFILEHEADER) }
Procedure LoadBitmapFile(Const AFileName : TString;
  Var AHeader : TBitmapInfoHeader; Var ADataPtr : Pointer;
  Var ADataSize : LongInt);
Var
  F          : File;
  FileHdr    : TBitmapFileHeader;
  BytesRead  : LongInt;
Begin
  { Initialiser les sorties }
  ADataPtr := Nil;
  ADataSize := 0;
  FillChar(AHeader, SizeOf(AHeader), 0);

  { Ouvrir le fichier }
  {$I-}
  Assign(F, AFileName);
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Impossible d''ouvrir le fichier bitmap : ' + AFileName);

  { Lire l'en-tete du fichier bitmap }
  {$I-}
  BlockRead(F, FileHdr, SizeOf(FileHdr), BytesRead);
  {$I+}
  If (IOResult <> 0) Or (BytesRead <> SizeOf(FileHdr)) Then
  Begin
    Close(F);
    FatalError('Erreur de lecture de l''en-tete du fichier bitmap : ' + AFileName);
  End;

  { Verifier la signature 'BM' }
  If FileHdr.bfType <> $4D42 Then
  Begin
    Close(F);
    FatalError('Fichier bitmap invalide (signature incorrecte) : ' + AFileName);
  End;

  { Lire l'en-tete d'info bitmap }
  {$I-}
  BlockRead(F, AHeader, SizeOf(AHeader), BytesRead);
  {$I+}
  If (IOResult <> 0) Or (BytesRead <> SizeOf(AHeader)) Then
  Begin
    Close(F);
    FatalError('Erreur de lecture de l''en-tete info bitmap : ' + AFileName);
  End;

  { Verifier la taille de l'en-tete }
  If AHeader.biSize < 40 Then
  Begin
    Close(F);
    FatalError('En-tete bitmap non supporte (taille < 40) : ' + AFileName);
  End;

  { Calculer la taille des donnees (tout apres BITMAPFILEHEADER) }
  ADataSize := FileHdr.bfSize - SizeOf(FileHdr);

  { Allouer la memoire }
  GetMem(ADataPtr, ADataSize);
  If ADataPtr = Nil Then
  Begin
    Close(F);
    FatalError('Memoire insuffisante pour le bitmap : ' + AFileName);
  End;

  { Revenir au debut des donnees DIB (apres BITMAPFILEHEADER) }
  {$I-}
  Seek(F, SizeOf(FileHdr));
  {$I+}
  If IOResult <> 0 Then
  Begin
    FreeMem(ADataPtr, ADataSize);
    ADataPtr := Nil;
    ADataSize := 0;
    Close(F);
    FatalError('Erreur de positionnement dans le fichier bitmap : ' + AFileName);
  End;

  { Lire les donnees DIB (BITMAPINFOHEADER + palette + pixels) }
  {$I-}
  BlockRead(F, ADataPtr^, ADataSize, BytesRead);
  {$I+}
  If (IOResult <> 0) Or (BytesRead <> ADataSize) Then
  Begin
    FreeMem(ADataPtr, ADataSize);
    ADataPtr := Nil;
    ADataSize := 0;
    Close(F);
    FatalError('Erreur de lecture des donnees bitmap : ' + AFileName);
  End;

  { Fermer le fichier }
  Close(F);
End;

{ ----- Procedure WriteBitmapResource ----- }
{ Ecrit les donnees brutes d'un bitmap dans le fichier ressource }
Procedure WriteBitmapResource(ADataPtr : Pointer; ADataSize : LongInt);
Var
  I : LongInt;
  P : PByte;
Begin
  P := PByte(ADataPtr);
  For I := 0 To ADataSize - 1 Do
  Begin
    WriteByte(P^);
    Inc(P);
  End;
End;

{ ----- Procedure WriteBitmap ----- }
{ Ecrit une ressource RT_BITMAP complete }
Procedure WriteBitmap(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const AFileName : TString;
  MemFlags : Word; LangId : Word);
Var
  Header   : TBitmapInfoHeader;
  DataPtr  : Pointer;
  DataSize : LongInt;
  ResIdx   : Integer;
  DataPos  : LongInt;
Begin
  { Charger le fichier bitmap }
  LoadBitmapFile(AFileName, Header, DataPtr, DataSize);

  { Ajouter la ressource a la table }
  ResIdx := AddResource(True, RT_BITMAP, '', NameIsId, NameId, NameStr,
                        MemFlags, LangId);

  { Ecrire l'en-tete de ressource }
  If Opts.Output32 Then
  Begin
    WriteResHeader32(True, RT_BITMAP, '', NameIsId, NameId, NameStr,
                     DataSize, MemFlags, LangId);
  End
  Else
  Begin
    If NameIsId Then
      WriteResHeader16(RT_BITMAP, NameId, DataSize, MemFlags)
    Else
      WriteResHeader16Str('BITMAP', NameStr, DataSize, MemFlags);
  End;

  { Enregistrer la position des donnees }
  DataPos := GetResPos;
  SetResourceDataOfs(ResIdx, DataPos);

  { Ecrire les donnees du bitmap }
  WriteBitmapResource(DataPtr, DataSize);

  { Aligner sur 4 octets pour 32 bits }
  If Opts.Output32 Then
    PadToAlignment(4);

  { Enregistrer la taille des donnees }
  SetResourceDataSize(ResIdx, DataSize);

  { Liberer la memoire }
  FreeMem(DataPtr, DataSize);

  { Afficher en mode verbeux }
  If Opts.Verbose Then
  Begin
    Write('  BITMAP ');
    If NameIsId Then
      Write('#', NameId)
    Else
      Write('"', NameStr, '"');
    WriteLn(' <- ', AFileName, ' (', DataSize, ' octets, ',
            Header.biWidth, 'x', Header.biHeight, ' ', Header.biBitCount, 'bpp)');
  End;
End;

{ ----- Procedure ParseBitmap ----- }
{ Parse une declaration BITMAP et ecrit la ressource }
Procedure ParseBitmap(NameIsId : Boolean; NameId : Word; Const NameStr : TString);
Var
  MemFlags : Word;
  FileName : TString;
Begin
  { Lire les options memoire }
  MemFlags := ParseMemoryOptions;

  { Lire le nom du fichier }
  FileName := ExpectString;

  { Ecrire la ressource }
  WriteBitmap(NameIsId, NameId, NameStr, FileName, MemFlags, CurrentLangId);
End;

{ ============================================================
  TODO 19 : COMPILATION RCDATA
  ============================================================ }

{ ----- Procedure InitRCData ----- }
{ Initialise les variables globales RCDATA }
Procedure InitRCData;
Begin
  RCDataBuffer := Nil;
  RCDataSize := 0;
End;

{ ----- Procedure ClearRCData ----- }
{ Libere la memoire allouee pour RCDATA }
Procedure ClearRCData;
Begin
  If RCDataBuffer <> Nil Then
  Begin
    FreeMem(RCDataBuffer, RCDataSize);
    RCDataBuffer := Nil;
  End;
  RCDataSize := 0;
End;

{ ----- Procedure LoadRCDataFile ----- }
{ Charge un fichier binaire dans un buffer alloue dynamiquement }
Procedure LoadRCDataFile(Const AFileName : TString; Var ADataPtr : Pointer;
  Var ADataSize : LongInt);
Var
  F         : File;
  BytesRead : LongInt;
Begin
  { Ouvrir le fichier en mode binaire }
  {$I-}
  Assign(F, AFileName);
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Impossible d''ouvrir le fichier : ' + AFileName);

  { Obtenir la taille du fichier }
  ADataSize := FileSize(F);

  { Verifier que le fichier n est pas vide }
  If ADataSize <= 0 Then
  Begin
    Close(F);
    FatalError('Fichier vide ou taille invalide : ' + AFileName);
  End;

  { Verifier la taille maximale }
  If ADataSize > MAX_RCDATA_SIZE Then
  Begin
    Close(F);
    FatalError('Fichier trop grand (max ' + IntToStr(MAX_RCDATA_SIZE) + ' octets) : ' + AFileName);
  End;

  { Allouer la memoire }
  GetMem(ADataPtr, ADataSize);
  If ADataPtr = Nil Then
  Begin
    Close(F);
    FatalError('Impossible d''allouer ' + IntToStr(ADataSize) + ' octets pour : ' + AFileName);
  End;

  { Lire le contenu du fichier }
  {$I-}
  BlockRead(F, ADataPtr^, ADataSize, BytesRead);
  {$I+}
  If (IOResult <> 0) Or (BytesRead <> ADataSize) Then
  Begin
    FreeMem(ADataPtr, ADataSize);
    ADataPtr := Nil;
    ADataSize := 0;
    Close(F);
    FatalError('Erreur de lecture du fichier : ' + AFileName);
  End;

  { Fermer le fichier }
  Close(F);
End;

{ ----- Procedure WriteRCDataResource ----- }
{ Ecrit les donnees brutes RCDATA dans le fichier ressource }
Procedure WriteRCDataResource(ADataPtr : Pointer; ADataSize : LongInt);
Var
  I : LongInt;
  P : PByte;
Begin
  P := PByte(ADataPtr);
  For I := 0 To ADataSize - 1 Do
  Begin
    WriteByte(P^);
    Inc(P);
  End;
End;

{ ----- Procedure WriteRCDataFromBuffer ----- }
{ Ecrit une ressource RT_RCDATA depuis un buffer en memoire }
Procedure WriteRCDataFromBuffer(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; ADataPtr : Pointer; ADataSize : LongInt;
  MemFlags : Word; LangId : Word);
Var
  ResIdx  : Integer;
  DataPos : LongInt;
Begin
  { Ajouter la ressource a la table }
  ResIdx := AddResource(True, RT_RCDATA, '', NameIsId, NameId, NameStr,
                        MemFlags, LangId);

  { Ecrire l'en-tete de ressource }
  If Opts.Output32 Then
  Begin
    WriteResHeader32(True, RT_RCDATA, '', NameIsId, NameId, NameStr,
                     ADataSize, MemFlags, LangId);
  End
  Else
  Begin
    If NameIsId Then
      WriteResHeader16(RT_RCDATA, NameId, ADataSize, MemFlags)
    Else
      WriteResHeader16Str('RCDATA', NameStr, ADataSize, MemFlags);
  End;

  { Enregistrer la position des donnees }
  DataPos := GetResPos;
  SetResourceDataOfs(ResIdx, DataPos);

  { Ecrire les donnees RCDATA }
  WriteRCDataResource(ADataPtr, ADataSize);

  { Aligner sur 4 octets pour 32 bits }
  If Opts.Output32 Then
    PadToAlignment(4);

  { Enregistrer la taille des donnees }
  SetResourceDataSize(ResIdx, ADataSize);
End;

{ ----- Procedure WriteRCData ----- }
{ Charge un fichier et ecrit une ressource RT_RCDATA complete }
Procedure WriteRCData(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const AFileName : TString;
  MemFlags : Word; LangId : Word);
Var
  DataPtr  : Pointer;
  DataSize : LongInt;
Begin
  { Charger le fichier }
  LoadRCDataFile(AFileName, DataPtr, DataSize);

  { Ecrire la ressource }
  WriteRCDataFromBuffer(NameIsId, NameId, NameStr, DataPtr, DataSize,
                        MemFlags, LangId);

  { Liberer la memoire }
  FreeMem(DataPtr, DataSize);

  { Afficher en mode verbeux }
  If Opts.Verbose Then
  Begin
    Write('  RCDATA ');
    If NameIsId Then
      Write('#', NameId)
    Else
      Write('"', NameStr, '"');
    WriteLn(' <- ', AFileName, ' (', DataSize, ' octets)');
  End;
End;

{ ----- Procedure ParseRCDataBlock ----- }
{ Parse un bloc BEGIN ... END avec des donnees litterales }
Procedure ParseRCDataBlock(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; MemFlags : Word; LangId : Word);
Var
  Buffer    : Array[0..65535] Of Byte;  { Buffer temporaire 64Ko }
  BufSize   : LongInt;
  Tok       : TToken;
  I         : Integer;
  StrVal    : TString;
  NumVal    : LongInt;
  DataPtr   : Pointer;
Begin
  BufSize := 0;

  { Lire les donnees jusqu'a END }
  Tok := PeekTokenFn;
  While (Tok.Kind <> TK_END) And (Tok.Kind <> TK_EOF) Do
  Begin
    If Tok.Kind = TK_STRING Then
    Begin
      { Chaine de caracteres : ajouter chaque caractere au buffer }
      Tok := NextToken;
      StrVal := Tok.Value;
      For I := 1 To Length(StrVal) Do
      Begin
        If BufSize < 65536 Then
        Begin
          Buffer[BufSize] := Ord(StrVal[I]);
          Inc(BufSize);
        End
        Else
          FatalError('RCDATA: donnees trop grandes (max 64 Ko en mode inline)');
      End;
    End
    Else If Tok.Kind = TK_NUMBER Then
    Begin
      { Nombre : ajouter comme octet(s) }
      Tok := NextToken;
      NumVal := Tok.IntVal;

      { Si la valeur tient dans un octet }
      If (NumVal >= 0) And (NumVal <= 255) Then
      Begin
        If BufSize < 65536 Then
        Begin
          Buffer[BufSize] := Byte(NumVal);
          Inc(BufSize);
        End
        Else
          FatalError('RCDATA: donnees trop grandes (max 64 Ko en mode inline)');
      End
      Else If (NumVal >= 0) And (NumVal <= 65535) Then
      Begin
        { WORD : 2 octets little-endian }
        If BufSize + 2 <= 65536 Then
        Begin
          Buffer[BufSize] := Byte(NumVal And $FF);
          Inc(BufSize);
          Buffer[BufSize] := Byte((NumVal Shr 8) And $FF);
          Inc(BufSize);
        End
        Else
          FatalError('RCDATA: donnees trop grandes (max 64 Ko en mode inline)');
      End
      Else
      Begin
        { DWORD : 4 octets little-endian }
        If BufSize + 4 <= 65536 Then
        Begin
          Buffer[BufSize] := Byte(NumVal And $FF);
          Inc(BufSize);
          Buffer[BufSize] := Byte((NumVal Shr 8) And $FF);
          Inc(BufSize);
          Buffer[BufSize] := Byte((NumVal Shr 16) And $FF);
          Inc(BufSize);
          Buffer[BufSize] := Byte((NumVal Shr 24) And $FF);
          Inc(BufSize);
        End
        Else
          FatalError('RCDATA: donnees trop grandes (max 64 Ko en mode inline)');
      End;
    End
    Else If Tok.Kind = TK_COMMA Then
    Begin
      { Ignorer les virgules }
      NextToken;
    End
    Else If Tok.Kind = TK_IDENT Then
    Begin
      { Identifiant : traiter comme 0 (ou chercher dans defines) }
      Tok := NextToken;
      { Pour l'instant, on ignore les identifiants non reconnus }
    End
    Else If (Tok.Kind = TK_NEWLINE) Or (Tok.Kind = TK_COMMENT) Then
    Begin
      { Ignorer les nouvelles lignes et commentaires }
      NextToken;
    End
    Else
    Begin
      { Token inattendu }
      SyntaxError('RCDATA: valeur inattendue: ' + Tok.Value);
      NextToken;
    End;

    Tok := PeekTokenFn;
  End;

  { Consommer END }
  If Tok.Kind = TK_END Then
    NextToken
  Else
    SyntaxError('RCDATA: END attendu');

  { Verifier qu'il y a des donnees }
  If BufSize = 0 Then
    FatalError('RCDATA: bloc vide');

  { Allouer et copier les donnees }
  GetMem(DataPtr, BufSize);
  If DataPtr = Nil Then
    FatalError('Impossible d''allouer ' + IntToStr(BufSize) + ' octets pour RCDATA');
  Move(Buffer, DataPtr^, BufSize);

  { Ecrire la ressource }
  WriteRCDataFromBuffer(NameIsId, NameId, NameStr, DataPtr, BufSize,
                        MemFlags, LangId);

  { Liberer la memoire }
  FreeMem(DataPtr, BufSize);

  { Afficher en mode verbeux }
  If Opts.Verbose Then
  Begin
    Write('  RCDATA ');
    If NameIsId Then
      Write('#', NameId)
    Else
      Write('"', NameStr, '"');
    WriteLn(' (inline, ', BufSize, ' octets)');
  End;
End;

{ ----- Procedure ParseRCData ----- }
{ Parse une declaration RCDATA et ecrit la ressource }
Procedure ParseRCData(NameIsId : Boolean; NameId : Word; Const NameStr : TString);
Var
  MemFlags : Word;
  FileName : TString;
  Tok      : TToken;
Begin
  { Lire les options memoire }
  MemFlags := ParseMemoryOptions;

  { Verifier le prochain token : chaine (fichier) ou BEGIN (inline) }
  Tok := PeekTokenFn;

  If Tok.Kind = TK_STRING Then
  Begin
    { Fichier externe }
    FileName := ExpectString;
    WriteRCData(NameIsId, NameId, NameStr, FileName, MemFlags, CurrentLangId);
  End
  Else If Tok.Kind = TK_BEGIN Then
  Begin
    { Donnees inline BEGIN ... END }
    NextToken;  { Consommer BEGIN }
    ParseRCDataBlock(NameIsId, NameId, NameStr, MemFlags, CurrentLangId);
  End
  Else
  Begin
    SyntaxError('RCDATA: nom de fichier ou BEGIN attendu');
  End;
End;

{ ============================================================
  TODO 20 : COMPILATION MANIFEST
  ============================================================ }

{ ----- Procedure InitManifest ----- }
{ Initialise les variables globales MANIFEST }
Procedure InitManifest;
Begin
  ManifestBuffer := Nil;
  ManifestSize := 0;
End;

{ ----- Procedure ClearManifest ----- }
{ Libere la memoire allouee pour MANIFEST }
Procedure ClearManifest;
Begin
  If ManifestBuffer <> Nil Then
  Begin
    FreeMem(ManifestBuffer, ManifestSize);
    ManifestBuffer := Nil;
  End;
  ManifestSize := 0;
End;

{ ----- Function ValidateManifestXML ----- }
{ Validation basique du XML : verifier que le fichier commence par }
{ <?xml ou <assembly, et contient </assembly> }
Function ValidateManifestXML(DataPtr : Pointer; DataSize : LongInt) : Boolean;
Var
  P        : PChar;
  I        : LongInt;
  StartOK  : Boolean;
  EndOK    : Boolean;
  Ch       : Char;
  Header   : String[20];
  HdrLen   : Integer;
Begin
  ValidateManifestXML := False;

  If (DataPtr = Nil) Or (DataSize < 20) Then
    Exit;

  P := PChar(DataPtr);
  StartOK := False;
  EndOK := False;

  { Sauter les espaces/BOM au debut }
  I := 0;
  While (I < DataSize) And (I < 10) Do
  Begin
    Ch := P[I];
    If (Ch <> ' ') And (Ch <> #9) And (Ch <> #10) And (Ch <> #13) And
       (Ord(Ch) <> $EF) And (Ord(Ch) <> $BB) And (Ord(Ch) <> $BF) Then
      Break;
    Inc(I);
  End;

  { Verifier le debut : <?xml ou <assembly }
  HdrLen := 0;
  While (I < DataSize) And (HdrLen < 20) Do
  Begin
    Inc(HdrLen);
    Header[HdrLen] := P[I];
    Inc(I);
  End;
  Header[0] := Chr(HdrLen);

  { Convertir en minuscules pour la comparaison }
  For I := 1 To HdrLen Do
    If (Header[I] >= 'A') And (Header[I] <= 'Z') Then
      Header[I] := Chr(Ord(Header[I]) + 32);

  If (Pos('<?xml', Header) = 1) Or (Pos('<assembly', Header) = 1) Then
    StartOK := True;

  { Chercher </assembly> a la fin du fichier }
  If DataSize > 15 Then
  Begin
    For I := DataSize - 15 To DataSize - 1 Do
    Begin
      If I < 0 Then Continue;
      If (P[I] = '<') Or (P[I] = '/') Then
      Begin
        { Verifier si on a </assembly> quelque part }
        HdrLen := 0;
        While (I + HdrLen < DataSize) And (HdrLen < 15) Do
        Begin
          Inc(HdrLen);
          Header[HdrLen] := P[I + HdrLen - 1];
        End;
        Header[0] := Chr(HdrLen);

        For HdrLen := 1 To Length(Header) Do
          If (Header[HdrLen] >= 'A') And (Header[HdrLen] <= 'Z') Then
            Header[HdrLen] := Chr(Ord(Header[HdrLen]) + 32);

        If Pos('</assembly>', Header) > 0 Then
        Begin
          EndOK := True;
          Break;
        End;
      End;
    End;
  End;

  { Accepter si au moins le debut est valide }
  { (certains manifestes peuvent avoir une structure differente) }
  ValidateManifestXML := StartOK;
End;

{ ----- Procedure LoadManifestFile ----- }
{ Charge un fichier XML manifest dans un buffer alloue dynamiquement }
Procedure LoadManifestFile(Const AFileName : TString; Var ADataPtr : Pointer;
  Var ADataSize : LongInt);
Var
  F         : File;
  BytesRead : LongInt;
Begin
  { Ouvrir le fichier en mode binaire }
  {$I-}
  Assign(F, AFileName);
  Reset(F, 1);
  {$I+}
  If IOResult <> 0 Then
    FatalError('Impossible d''ouvrir le fichier manifest : ' + AFileName);

  { Obtenir la taille du fichier }
  ADataSize := FileSize(F);

  { Verifier que le fichier n est pas vide }
  If ADataSize <= 0 Then
  Begin
    Close(F);
    FatalError('Fichier manifest vide : ' + AFileName);
  End;

  { Verifier la taille maximale }
  If ADataSize > MAX_MANIFEST_SIZE Then
  Begin
    Close(F);
    FatalError('Fichier manifest trop grand (max ' + IntToStr(MAX_MANIFEST_SIZE) + ' octets) : ' + AFileName);
  End;

  { Allouer la memoire }
  GetMem(ADataPtr, ADataSize);
  If ADataPtr = Nil Then
  Begin
    Close(F);
    FatalError('Impossible d''allouer ' + IntToStr(ADataSize) + ' octets pour : ' + AFileName);
  End;

  { Lire le contenu du fichier }
  {$I-}
  BlockRead(F, ADataPtr^, ADataSize, BytesRead);
  {$I+}
  If (IOResult <> 0) Or (BytesRead <> ADataSize) Then
  Begin
    FreeMem(ADataPtr, ADataSize);
    ADataPtr := Nil;
    ADataSize := 0;
    Close(F);
    FatalError('Erreur de lecture du fichier manifest : ' + AFileName);
  End;

  { Fermer le fichier }
  Close(F);

  { Valider le XML (avertissement seulement) }
  If Not ValidateManifestXML(ADataPtr, ADataSize) Then
  Begin
    If Opts.Verbose Then
      WriteLn('  Avertissement: le fichier ne semble pas etre un manifest XML valide');
  End;
End;

{ ----- Procedure WriteManifestResource ----- }
{ Ecrit les donnees manifest dans le fichier ressource }
Procedure WriteManifestResource(ADataPtr : Pointer; ADataSize : LongInt);
Var
  I : LongInt;
  P : PByte;
Begin
  P := PByte(ADataPtr);
  For I := 0 To ADataSize - 1 Do
  Begin
    WriteByte(P^);
    Inc(P);
  End;
End;

{ ----- Procedure WriteManifestFromBuffer ----- }
{ Ecrit une ressource RT_MANIFEST depuis un buffer en memoire }
Procedure WriteManifestFromBuffer(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; ADataPtr : Pointer; ADataSize : LongInt;
  MemFlags : Word; LangId : Word);
Var
  ResIdx  : Integer;
  DataPos : LongInt;
Begin
  { Ajouter la ressource a la table }
  ResIdx := AddResource(True, RT_MANIFEST, '', NameIsId, NameId, NameStr,
                        MemFlags, LangId);

  { Ecrire l'en-tete de ressource }
  If Opts.Output32 Then
  Begin
    WriteResHeader32(True, RT_MANIFEST, '', NameIsId, NameId, NameStr,
                     ADataSize, MemFlags, LangId);
  End
  Else
  Begin
    If NameIsId Then
      WriteResHeader16(RT_MANIFEST, NameId, ADataSize, MemFlags)
    Else
      WriteResHeader16Str('MANIFEST', NameStr, ADataSize, MemFlags);
  End;

  { Enregistrer la position des donnees }
  DataPos := GetResPos;
  SetResourceDataOfs(ResIdx, DataPos);

  { Ecrire les donnees MANIFEST }
  WriteManifestResource(ADataPtr, ADataSize);

  { Aligner sur 4 octets pour 32 bits }
  If Opts.Output32 Then
    PadToAlignment(4);

  { Enregistrer la taille des donnees }
  SetResourceDataSize(ResIdx, ADataSize);
End;

{ ----- Procedure WriteManifest ----- }
{ Charge un fichier et ecrit une ressource RT_MANIFEST complete }
Procedure WriteManifest(NameIsId : Boolean; NameId : Word;
  Const NameStr : TString; Const AFileName : TString;
  MemFlags : Word; LangId : Word);
Var
  DataPtr  : Pointer;
  DataSize : LongInt;
Begin
  { Charger le fichier }
  LoadManifestFile(AFileName, DataPtr, DataSize);

  { Ecrire la ressource }
  WriteManifestFromBuffer(NameIsId, NameId, NameStr, DataPtr, DataSize,
                          MemFlags, LangId);

  { Liberer la memoire }
  FreeMem(DataPtr, DataSize);

  { Afficher en mode verbeux }
  If Opts.Verbose Then
  Begin
    Write('  MANIFEST ');
    If NameIsId Then
      Write('#', NameId)
    Else
      Write('"', NameStr, '"');
    WriteLn(' <- ', AFileName, ' (', DataSize, ' octets)');
  End;
End;

{ ----- Procedure ParseManifest ----- }
{ Parse une declaration MANIFEST et ecrit la ressource }
Procedure ParseManifest(NameIsId : Boolean; NameId : Word; Const NameStr : TString);
Var
  MemFlags : Word;
  FileName : TString;
  Tok      : TToken;
Begin
  { Lire les options memoire }
  MemFlags := ParseMemoryOptions;

  { Verifier le prochain token : chaine (fichier) }
  Tok := PeekTokenFn;

  If Tok.Kind = TK_STRING Then
  Begin
    { Fichier externe }
    FileName := ExpectString;
    WriteManifest(NameIsId, NameId, NameStr, FileName, MemFlags, CurrentLangId);
  End
  Else
  Begin
    SyntaxError('MANIFEST: nom de fichier attendu');
  End;
End;

{ ============================================================
  TODO 21 : PREPROCESSEUR #INCLUDE / #DEFINE
  ============================================================ }

{ ----- Procedure InitPreprocessor ----- }
{ Initialise les variables globales du preprocesseur }
Procedure InitPreprocessor;
Var
  I : Integer;
Begin
  DefineCount := 0;
  IncludeLevel := 0;
  IfdefLevel := 0;

  { Initialiser les tableaux }
  For I := 1 To MAX_DEFINES Do
  Begin
    DefineEntries[I].Name := '';
    DefineEntries[I].Value := '';
    DefineEntries[I].Params := '';
  End;

  For I := 1 To MAX_IFDEF_STACK Do
  Begin
    IfdefStack[I].Active := True;
    IfdefStack[I].ElseSeen := False;
  End;
End;

{ ----- Procedure AddDefine ----- }
{ Ajoute une definition au tableau Defines }
Procedure AddDefine(Const AName, AValue : TString);
Var
  I     : Integer;
  UName : TString;
Begin
  UName := UpCaseStr(AName);

  { Verifier si deja defini, si oui, mettre a jour }
  For I := 1 To DefineCount Do
  Begin
    If UpCaseStr(DefineEntries[I].Name) = UName Then
    Begin
      DefineEntries[I].Value := AValue;
      DefineEntries[I].Params := '';
      Exit;
    End;
  End;

  { Ajouter une nouvelle definition }
  If DefineCount >= MAX_DEFINES Then
    FatalError('Trop de definitions de preprocesseur')
  Else
  Begin
    Inc(DefineCount);
    DefineEntries[DefineCount].Name := AName;
    DefineEntries[DefineCount].Value := AValue;
    DefineEntries[DefineCount].Params := '';
  End;
End;

{ ----- Procedure RemoveDefine ----- }
{ Supprime une definition (#undef) }
Procedure RemoveDefine(Const AName : TString);
Var
  I, J  : Integer;
  UName : TString;
Begin
  UName := UpCaseStr(AName);

  For I := 1 To DefineCount Do
  Begin
    If UpCaseStr(DefineEntries[I].Name) = UName Then
    Begin
      { Decaler les elements suivants }
      For J := I To DefineCount - 1 Do
        DefineEntries[J] := DefineEntries[J + 1];
      Dec(DefineCount);
      Exit;
    End;
  End;
End;

{ ----- Function IsDefined ----- }
{ Verifie si un symbole est defini }
Function IsDefined(Const AName : TString) : Boolean;
Var
  I     : Integer;
  UName : TString;
Begin
  IsDefined := False;
  UName := UpCaseStr(AName);

  For I := 1 To DefineCount Do
  Begin
    If UpCaseStr(DefineEntries[I].Name) = UName Then
    Begin
      IsDefined := True;
      Exit;
    End;
  End;
End;

{ ----- Function GetDefineValue ----- }
{ Retourne la valeur d'un symbole defini }
Function GetDefineValue(Const AName : TString) : TString;
Var
  I     : Integer;
  UName : TString;
Begin
  GetDefineValue := '';
  UName := UpCaseStr(AName);

  For I := 1 To DefineCount Do
  Begin
    If UpCaseStr(DefineEntries[I].Name) = UName Then
    Begin
      GetDefineValue := DefineEntries[I].Value;
      Exit;
    End;
  End;
End;

{ ----- OS2-Zero (demande 276) : macros a parametres ----- }
{ FindDefine rend l'indice d'un symbole (0 s'il n'est pas defini) ;
  GetDefineParams rend la liste des parametres d'une macro '(a,b)' (vide
  pour une constante) ; AddMacro definit une macro a parametres. }
Function FindDefine(Const AName : TString) : Integer;
Var
  I     : Integer;
  UName : TString;
Begin
  FindDefine := 0;
  UName := UpCaseStr(AName);
  For I := 1 To DefineCount Do
    If UpCaseStr(DefineEntries[I].Name) = UName Then
    Begin
      FindDefine := I;
      Exit;
    End;
End;

Function GetDefineParams(Const AName : TString) : TString;
Var I : Integer;
Begin
  I := FindDefine(AName);
  If I = 0 Then GetDefineParams := ''
  Else GetDefineParams := DefineEntries[I].Params;
End;

Procedure AddMacro(Const AName, AParams, AValue : TString);
Var I : Integer;
Begin
  AddDefine(AName, AValue);
  I := FindDefine(AName);
  If I > 0 Then DefineEntries[I].Params := AParams;
End;

{ ----- Function ExpandDefines ----- }
{ Remplace les occurrences des symboles definis par leur valeur }
Function ExpandDefines(Const ALine : TString) : TString;
Var
  Result  : TString;
  I       : Integer;
  InIdent : Boolean;
  Ident   : TString;
  Ch      : Char;
Begin
  Result := '';
  I := 1;

  While I <= Length(ALine) Do
  Begin
    Ch := ALine[I];

    { Detecter le debut d'un identifiant }
    If ((Ch >= 'A') And (Ch <= 'Z')) Or
       ((Ch >= 'a') And (Ch <= 'z')) Or (Ch = '_') Then
    Begin
      Ident := '';
      InIdent := True;

      { Lire l'identifiant complet }
      While (I <= Length(ALine)) And InIdent Do
      Begin
        Ch := ALine[I];
        If ((Ch >= 'A') And (Ch <= 'Z')) Or
           ((Ch >= 'a') And (Ch <= 'z')) Or
           ((Ch >= '0') And (Ch <= '9')) Or (Ch = '_') Then
        Begin
          Ident := Ident + Ch;
          Inc(I);
        End
        Else
          InIdent := False;
      End;

      { Verifier si c'est un symbole defini }
      If IsDefined(Ident) Then
        Result := Result + GetDefineValue(Ident)
      Else
        Result := Result + Ident;
    End
    Else
    Begin
      Result := Result + Ch;
      Inc(I);
    End;
  End;

  ExpandDefines := Result;
End;

{ ----- Function FindIncludeFile ----- }
{ Cherche le fichier dans les chemins IncludePaths }
Function FindIncludeFile(Const AFileName : TString) : TString;
Var
  I        : Integer;
  TestPath : TString;
Begin
  { D'abord essayer le chemin tel quel }
  If FileExists(AFileName) Then
  Begin
    FindIncludeFile := AFileName;
    Exit;
  End;

  { Ensuite essayer avec les chemins d'inclusion }
  For I := 1 To Opts.IncludeCount Do
  Begin
    TestPath := Opts.IncludePaths[I];
    If (Length(TestPath) > 0) And
       (TestPath[Length(TestPath)] <> '/') And
       (TestPath[Length(TestPath)] <> '\') Then
      TestPath := TestPath + '/';
    TestPath := TestPath + AFileName;

    If FileExists(TestPath) Then
    Begin
      FindIncludeFile := TestPath;
      Exit;
    End;
  End;

  { Non trouve }
  FindIncludeFile := '';
End;

{ ----- Function IsPreprocessorActive ----- }
{ Retourne True si on est dans un bloc conditionnel actif }
Function IsPreprocessorActive : Boolean;
Var
  I : Integer;
Begin
  IsPreprocessorActive := True;

  For I := 1 To IfdefLevel Do
  Begin
    If Not IfdefStack[I].Active Then
    Begin
      IsPreprocessorActive := False;
      Exit;
    End;
  End;
End;

{ ----- Procedure ProcessDefine ----- }
{ Lit #define NOM [valeur] et appelle AddDefine }
Procedure ProcessDefine(Const ALine : TString);
Var
  I        : Integer;
  Name     : TString;
  Value    : TString;
Begin
  { Sauter #define et les espaces }
  I := 1;
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Sauter le mot "define" }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') Do
    Inc(I);

  { Sauter les espaces }
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Lire le nom }
  Name := '';
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And (ALine[I] <> #9) Do
  Begin
    Name := Name + ALine[I];
    Inc(I);
  End;

  { Sauter les espaces }
  While (I <= Length(ALine)) And ((ALine[I] = ' ') Or (ALine[I] = #9)) Do
    Inc(I);

  { Lire la valeur (le reste de la ligne) }
  Value := '';
  While I <= Length(ALine) Do
  Begin
    Value := Value + ALine[I];
    Inc(I);
  End;

  { Supprimer les espaces de fin }
  While (Length(Value) > 0) And
        ((Value[Length(Value)] = ' ') Or (Value[Length(Value)] = #9) Or
         (Value[Length(Value)] = #13) Or (Value[Length(Value)] = #10)) Do
    Delete(Value, Length(Value), 1);

  If Length(Name) > 0 Then
    AddDefine(Name, Value);
End;

{ ----- Procedure ProcessUndef ----- }
{ Lit #undef NOM et appelle RemoveDefine }
Procedure ProcessUndef(Const ALine : TString);
Var
  I    : Integer;
  Name : TString;
Begin
  { Sauter #undef et les espaces }
  I := 1;
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Sauter le mot "undef" }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') Do
    Inc(I);

  { Sauter les espaces }
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Lire le nom }
  Name := '';
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And
        (ALine[I] <> #9) And (ALine[I] <> #13) And (ALine[I] <> #10) Do
  Begin
    Name := Name + ALine[I];
    Inc(I);
  End;

  If Length(Name) > 0 Then
    RemoveDefine(Name);
End;

{ ----- Procedure ProcessIfdef ----- }
{ Lit #ifdef NOM, si non defini : sauter jusqu'a #else/#endif }
Procedure ProcessIfdef(Const ALine : TString);
Var
  I    : Integer;
  Name : TString;
Begin
  If IfdefLevel >= MAX_IFDEF_STACK Then
    FatalError('Trop de #ifdef imbriques');

  { Sauter #ifdef et les espaces }
  I := 1;
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Sauter le mot "ifdef" }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') Do
    Inc(I);

  { Sauter les espaces }
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Lire le nom }
  Name := '';
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And
        (ALine[I] <> #9) And (ALine[I] <> #13) And (ALine[I] <> #10) Do
  Begin
    Name := Name + ALine[I];
    Inc(I);
  End;

  Inc(IfdefLevel);
  IfdefStack[IfdefLevel].ElseSeen := False;

  { Si le bloc parent n'est pas actif, ce bloc est inactif aussi }
  If (IfdefLevel > 1) And (Not IfdefStack[IfdefLevel - 1].Active) Then
    IfdefStack[IfdefLevel].Active := False
  Else
    IfdefStack[IfdefLevel].Active := IsDefined(Name);
End;

{ ----- Procedure ProcessIfndef ----- }
{ Lit #ifndef NOM, si defini : sauter jusqu'a #else/#endif }
Procedure ProcessIfndef(Const ALine : TString);
Var
  I    : Integer;
  Name : TString;
Begin
  If IfdefLevel >= MAX_IFDEF_STACK Then
    FatalError('Trop de #ifndef imbriques');

  { Sauter #ifndef et les espaces }
  I := 1;
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Sauter le mot "ifndef" }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') Do
    Inc(I);

  { Sauter les espaces }
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Lire le nom }
  Name := '';
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And
        (ALine[I] <> #9) And (ALine[I] <> #13) And (ALine[I] <> #10) Do
  Begin
    Name := Name + ALine[I];
    Inc(I);
  End;

  Inc(IfdefLevel);
  IfdefStack[IfdefLevel].ElseSeen := False;

  { Si le bloc parent n'est pas actif, ce bloc est inactif aussi }
  If (IfdefLevel > 1) And (Not IfdefStack[IfdefLevel - 1].Active) Then
    IfdefStack[IfdefLevel].Active := False
  Else
    IfdefStack[IfdefLevel].Active := Not IsDefined(Name);
End;

{ ----- Procedure ProcessElse ----- }
{ Inverse l'etat conditionnel }
Procedure ProcessElse;
Begin
  If IfdefLevel <= 0 Then
    FatalError('#else sans #ifdef/#ifndef correspondant');

  If IfdefStack[IfdefLevel].ElseSeen Then
    FatalError('#else duplique');

  IfdefStack[IfdefLevel].ElseSeen := True;

  { Inverser seulement si le bloc parent est actif }
  If (IfdefLevel = 1) Or IfdefStack[IfdefLevel - 1].Active Then
    IfdefStack[IfdefLevel].Active := Not IfdefStack[IfdefLevel].Active;
End;

{ ----- Procedure ProcessEndif ----- }
{ Termine le bloc conditionnel }
Procedure ProcessEndif;
Begin
  If IfdefLevel <= 0 Then
    FatalError('#endif sans #ifdef/#ifndef correspondant');

  Dec(IfdefLevel);
End;

{ ----- Function ExtractIncludeFileName ----- }
{ Extrait le nom de fichier d'une directive #include }
Function ExtractIncludeFileName(Const ALine : TString) : TString;
Var
  I      : Integer;
  Ch     : Char;
  Name   : TString;
  QuoteChar: Char;
Begin
  ExtractIncludeFileName := '';
  Name := '';

  { Sauter #include et les espaces }
  I := 1;
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  { Sauter le mot "include" }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And
        (ALine[I] <> '"') And (ALine[I] <> '<') Do
    Inc(I);

  { Sauter les espaces }
  While (I <= Length(ALine)) And (ALine[I] = ' ') Do
    Inc(I);

  If I > Length(ALine) Then Exit;

  Ch := ALine[I];

  { Determiner le type de quote }
  If Ch = '"' Then
  Begin
    QuoteChar := '"';
    Inc(I);
  End
  Else If Ch = '<' Then
  Begin
    QuoteChar := '>';
    Inc(I);
  End
  Else
  Begin
    { Pas de quotes, lire jusqu'a l'espace }
    While (I <= Length(ALine)) And (ALine[I] <> ' ') And
          (ALine[I] <> #9) And (ALine[I] <> #13) And (ALine[I] <> #10) Do
    Begin
      Name := Name + ALine[I];
      Inc(I);
    End;
    ExtractIncludeFileName := Name;
    Exit;
  End;

  { Lire le nom de fichier }
  While (I <= Length(ALine)) And (ALine[I] <> QuoteChar) Do
  Begin
    Name := Name + ALine[I];
    Inc(I);
  End;

  ExtractIncludeFileName := Name;
End;

{ ----- Function IsPreprocessorDirective ----- }
{ Verifie si une ligne est une directive de preprocesseur }
Function IsPreprocessorDirective(Const ALine : TString) : Boolean;
Var
  I  : Integer;
Begin
  IsPreprocessorDirective := False;

  { Sauter les espaces au debut }
  I := 1;
  While (I <= Length(ALine)) And ((ALine[I] = ' ') Or (ALine[I] = #9)) Do
    Inc(I);

  If I <= Length(ALine) Then
  Begin
    If ALine[I] = '#' Then
      IsPreprocessorDirective := True;
  End;
End;

{ ----- Function GetPreprocessorDirective ----- }
{ Retourne le type de directive (#define, #include, etc.) }
Function GetPreprocessorDirective(Const ALine : TString) : TString;
Var
  I    : Integer;
  Dir  : TString;
Begin
  Dir := '';

  { Sauter les espaces au debut }
  I := 1;
  While (I <= Length(ALine)) And ((ALine[I] = ' ') Or (ALine[I] = #9)) Do
    Inc(I);

  { Sauter le # }
  If (I <= Length(ALine)) And (ALine[I] = '#') Then
    Inc(I);

  { Sauter les espaces apres # }
  While (I <= Length(ALine)) And ((ALine[I] = ' ') Or (ALine[I] = #9)) Do
    Inc(I);

  { Lire le nom de la directive }
  While (I <= Length(ALine)) And (ALine[I] <> ' ') And
        (ALine[I] <> #9) And (ALine[I] <> #13) And (ALine[I] <> #10) Do
  Begin
    Dir := Dir + ALine[I];
    Inc(I);
  End;

  GetPreprocessorDirective := UpCaseStr(Dir);
End;

{ ----- Procedure HandlePreprocessorDirective ----- }
{ Traite une directive de preprocesseur }
Procedure HandlePreprocessorDirective(Const ALine : TString);
Var
  Dir      : TString;
  FileName : TString;
  FullPath : TString;
Begin
  Dir := GetPreprocessorDirective(ALine);

  { Directives qui doivent toujours etre traitees }
  If Dir = 'IFDEF' Then
    ProcessIfdef(ALine)
  Else If Dir = 'IFNDEF' Then
    ProcessIfndef(ALine)
  Else If Dir = 'ELSE' Then
    ProcessElse
  Else If Dir = 'ENDIF' Then
    ProcessEndif
  Else If IsPreprocessorActive Then
  Begin
    { Directives conditionnelles }
    If Dir = 'DEFINE' Then
      ProcessDefine(ALine)
    Else If Dir = 'UNDEF' Then
      ProcessUndef(ALine)
    Else If Dir = 'INCLUDE' Then
    Begin
      FileName := ExtractIncludeFileName(ALine);
      If Length(FileName) > 0 Then
      Begin
        FullPath := FindIncludeFile(FileName);
        If Length(FullPath) = 0 Then
          FatalError('Fichier include non trouve: ' + FileName);
        { Note: L'inclusion de fichier sera geree par le lexer }
        If Opts.Verbose Then
          WriteLn('  #include "', FileName, '" -> ', FullPath);
      End;
    End
    Else If (Dir = 'PRAGMA') Or (Dir = 'ERROR') Or (Dir = 'WARNING') Or
            (Dir = 'LINE') Or (Dir = 'IF') Or (Dir = 'ELIF') Then
    Begin
      { Directives ignorees ou non supportees pour l'instant }
      If Opts.Verbose Then
        WriteLn('  Directive ignoree: #', Dir);
    End;
  End;
End;

{ ============================================================
  TODO 22 : RESOLUTION DES CHEMINS DE FICHIERS
  ============================================================ }

{ ----- Procedure InitBasePath ----- }
{ Extrait le chemin du fichier source pour resoudre les chemins relatifs }
Procedure InitBasePath(Const SrcFileName : TString);
Begin
  BasePath := ExtractFilePath(SrcFileName);
  { Si le chemin est vide, utiliser le repertoire courant }
  If BasePath = '' Then
    BasePath := '.' + DirectorySeparator;
End;

{ ----- Function IsAbsolutePath ----- }
{ Determine si un chemin est absolu }
Function IsAbsolutePath(Const APath : TString) : Boolean;
Begin
  IsAbsolutePath := False;

  If Length(APath) = 0 Then
    Exit;

  { Chemin Unix absolu : commence par / }
  If APath[1] = '/' Then
  Begin
    IsAbsolutePath := True;
    Exit;
  End;

  { Chemin Windows absolu : commence par X:\ ou X:/ }
  If (Length(APath) >= 3) And
     (((APath[1] >= 'A') And (APath[1] <= 'Z')) Or
      ((APath[1] >= 'a') And (APath[1] <= 'z'))) And
     (APath[2] = ':') And
     ((APath[3] = '\') Or (APath[3] = '/')) Then
  Begin
    IsAbsolutePath := True;
    Exit;
  End;

  { Chemin UNC Windows : commence par \\ }
  If (Length(APath) >= 2) And (APath[1] = '\') And (APath[2] = '\') Then
  Begin
    IsAbsolutePath := True;
    Exit;
  End;
End;

{ ----- Function NormalizePath ----- }
{ Normalise les separateurs de chemin et resout les .. et . }
Function NormalizePath(Const APath : TString) : TString;
Var
  Result : TString;
  I      : Integer;
  Ch     : Char;
Begin
  Result := '';

  { Convertir les separateurs en separateur systeme }
  For I := 1 To Length(APath) Do
  Begin
    Ch := APath[I];
    {$IFDEF WINDOWS}
    If Ch = '/' Then
      Ch := '\';
    {$ELSE}
    If Ch = '\' Then
      Ch := '/';
    {$ENDIF}
    Result := Result + Ch;
  End;

  { Supprimer les doubles separateurs }
  I := 1;
  While I < Length(Result) Do
  Begin
    If (Result[I] = DirectorySeparator) And
       (Result[I + 1] = DirectorySeparator) Then
    Begin
      { Garder les doubles \ pour les chemins UNC Windows }
      {$IFDEF WINDOWS}
      If I = 1 Then
      Begin
        Inc(I);
        Continue;
      End;
      {$ENDIF}
      Delete(Result, I, 1);
    End
    Else
      Inc(I);
  End;

  NormalizePath := Result;
End;

{ ----- Function CombinePath ----- }
{ Combine deux chemins en un chemin complet }
Function CombinePath(Const ABasePath, AFileName : TString) : TString;
Var
  Base : TString;
Begin
  Base := ABasePath;

  { Ajouter un separateur a la fin du chemin de base si necessaire }
  If (Length(Base) > 0) And (Base[Length(Base)] <> DirectorySeparator) And
     (Base[Length(Base)] <> '/') And (Base[Length(Base)] <> '\') Then
    Base := Base + DirectorySeparator;

  CombinePath := NormalizePath(Base + AFileName);
End;

{ ----- Function ResolveResourcePath ----- }
{ Resout le chemin d'un fichier ressource (icone, bitmap, etc.)
  Essaie dans l'ordre :
  1. chemin absolu si commence par / ou X:\
  2. chemin relatif a BasePath
  3. chemins dans IncludePaths
  4. chemin relatif au repertoire courant }
Function ResolveResourcePath(Const FileName : TString) : TString;
Var
  TestPath : TString;
  I        : Integer;
Begin
  ResolveResourcePath := '';

  { Si le nom de fichier est vide, retourner vide }
  If Length(FileName) = 0 Then
    Exit;

  { Normaliser le nom de fichier }
  TestPath := NormalizePath(FileName);

  { 1. Chemin absolu : verifier directement }
  If IsAbsolutePath(TestPath) Then
  Begin
    If FileExists(TestPath) Then
      ResolveResourcePath := TestPath;
    Exit;
  End;

  { 2. Chemin relatif a BasePath }
  TestPath := CombinePath(BasePath, FileName);
  If FileExists(TestPath) Then
  Begin
    ResolveResourcePath := TestPath;
    Exit;
  End;

  { 3. Chemins dans IncludePaths }
  For I := 1 To Opts.IncludeCount Do
  Begin
    TestPath := CombinePath(Opts.IncludePaths[I], FileName);
    If FileExists(TestPath) Then
    Begin
      ResolveResourcePath := TestPath;
      Exit;
    End;
  End;

  { 4. Chemin relatif au repertoire courant }
  TestPath := NormalizePath(FileName);
  If FileExists(TestPath) Then
  Begin
    ResolveResourcePath := TestPath;
    Exit;
  End;

  { Fichier non trouve - retourner le nom original pour le message d'erreur }
  ResolveResourcePath := '';
End;

{ ----- Function ResolveResourcePathOrError ----- }
{ Resout le chemin d'un fichier ressource ou genere une erreur }
Function ResolveResourcePathOrError(Const FileName : TString) : TString;
Var
  Resolved : TString;
Begin
  Resolved := ResolveResourcePath(FileName);

  If Length(Resolved) = 0 Then
    FatalError('Fichier ressource non trouve: ' + FileName);

  ResolveResourcePathOrError := Resolved;
End;

{ ============================================================
  TODO 23 : VALIDATION ET MESSAGES D'ERREUR
  ============================================================ }

{ ----- Procedure InitErrorTracking ----- }
{ Initialise les compteurs d'erreurs et d'avertissements }
Procedure InitErrorTracking;
Begin
  ErrorCount := 0;
  WarningCount := 0;
End;

{ ----- Procedure Error ----- }
{ Affiche une erreur avec le numero de ligne et colonne, incremente ErrorCount }
Procedure Error(Const Msg : TString);
Begin
  WriteLn('RC: Erreur ligne ', LexLine, ', colonne ', LexCol, ': ', Msg);
  Inc(ErrorCount);
End;

{ ----- Procedure ErrorFmt ----- }
{ Erreur formatee avec arguments (remplace %1, %2, ... par les arguments) }
Procedure ErrorFmt(Const Fmt : TString; Const Arg1 : TString);
Var
  Result : TString;
  P      : Integer;
Begin
  Result := Fmt;
  P := Pos('%1', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg1, Result, P);
  End;
  Error(Result);
End;

{ ----- Procedure ErrorFmt2 ----- }
{ Erreur formatee avec 2 arguments }
Procedure ErrorFmt2(Const Fmt : TString; Const Arg1, Arg2 : TString);
Var
  Result : TString;
  P      : Integer;
Begin
  Result := Fmt;
  P := Pos('%1', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg1, Result, P);
  End;
  P := Pos('%2', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg2, Result, P);
  End;
  Error(Result);
End;

{ ----- Procedure Warning ----- }
{ Affiche un avertissement, incremente WarningCount }
Procedure Warning(Const Msg : TString);
Begin
  WriteLn('RC: Avertissement ligne ', LexLine, ', colonne ', LexCol, ': ', Msg);
  Inc(WarningCount);
End;

{ ----- Procedure WarningFmt ----- }
{ Avertissement formate avec 1 argument }
Procedure WarningFmt(Const Fmt : TString; Const Arg1 : TString);
Var
  Result : TString;
  P      : Integer;
Begin
  Result := Fmt;
  P := Pos('%1', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg1, Result, P);
  End;
  Warning(Result);
End;

{ ----- Procedure WarningFmt2 ----- }
{ Avertissement formate avec 2 arguments }
Procedure WarningFmt2(Const Fmt : TString; Const Arg1, Arg2 : TString);
Var
  Result : TString;
  P      : Integer;
Begin
  Result := Fmt;
  P := Pos('%1', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg1, Result, P);
  End;
  P := Pos('%2', Result);
  If P > 0 Then
  Begin
    Delete(Result, P, 2);
    Insert(Arg2, Result, P);
  End;
  Warning(Result);
End;

{ ----- Procedure ExpectError ----- }
{ Affiche une erreur "Attendu expected, trouve found" }
Procedure ExpectError(Const Expected, Found : TString);
Begin
  Error('Attendu "' + Expected + '", trouve "' + Found + '"');
End;

{ ----- Procedure SyntaxErrorMsg ----- }
{ Erreur de syntaxe fatale, arreter la compilation }
Procedure SyntaxErrorMsg(Const Msg : TString);
Begin
  WriteLn('RC: Erreur de syntaxe ligne ', LexLine, ', colonne ', LexCol, ': ', Msg);
  Inc(ErrorCount);
  { Erreur fatale - on pourrait continuer pour collecter plus d'erreurs, }
  { mais pour simplifier, on arrete la compilation }
  Halt(EXIT_ERROR);
End;

{ ----- Procedure FileNotFoundError ----- }
{ Erreur fichier non trouve }
Procedure FileNotFoundError(Const FileName : TString);
Begin
  Error('Fichier non trouve: "' + FileName + '"');
End;

{ ----- Procedure DuplicateResourceError ----- }
{ Erreur ressource deja definie }
Procedure DuplicateResourceError(TypeId, NameId : Word; Const NameStr : TString);
Begin
  If Length(NameStr) > 0 Then
    Error('Ressource deja definie: type=' + IntToStr(TypeId) + ', nom="' + NameStr + '"')
  Else
    Error('Ressource deja definie: type=' + IntToStr(TypeId) + ', id=' + IntToStr(NameId));
End;

{ ----- Function HasErrors ----- }
{ Retourne True si ErrorCount > 0 }
Function HasErrors : Boolean;
Begin
  HasErrors := ErrorCount > 0;
End;

{ ----- Procedure DisplayErrorSummary ----- }
{ Affiche le nombre d'erreurs et d'avertissements }
Procedure DisplayErrorSummary;
Begin
  WriteLn;
  If ErrorCount = 0 Then
  Begin
    If WarningCount = 0 Then
      WriteLn('Compilation terminee sans erreur.')
    Else If WarningCount = 1 Then
      WriteLn('Compilation terminee avec 1 avertissement.')
    Else
      WriteLn('Compilation terminee avec ', WarningCount, ' avertissements.');
  End
  Else
  Begin
    If ErrorCount = 1 Then
      Write('1 erreur')
    Else
      Write(ErrorCount, ' erreurs');

    If WarningCount > 0 Then
    Begin
      If WarningCount = 1 Then
        Write(', 1 avertissement')
      Else
        Write(', ', WarningCount, ' avertissements');
    End;

    WriteLn('.');
  End;
End;

{ ============================================================
  TODO 24 : GENERATION FICHIER .RES COMPLET
  ============================================================ }

{ ----- Procedure SortResourcesByType ----- }
{ Trie les ressources par type puis par nom pour optimiser la structure }
Procedure SortResourcesByType;
Var
  I, J   : Integer;
  Temp   : TResourceEntry;
  Swapped: Boolean;
Begin
  If ResCount < 2 Then
    Exit;

  { Tri a bulles stable par type de ressource }
  Repeat
    Swapped := False;
    For I := 1 To ResCount - 1 Do
    Begin
      { Comparer par type d abord }
      If Resources[I].TypeId > Resources[I + 1].TypeId Then
      Begin
        { Echanger les ressources }
        Temp := Resources[I];
        Resources[I] := Resources[I + 1];
        Resources[I + 1] := Temp;
        Swapped := True;
      End
      Else If Resources[I].TypeId = Resources[I + 1].TypeId Then
      Begin
        { Meme type, comparer par nom/ID }
        If Resources[I].NameIsId And Resources[I + 1].NameIsId Then
        Begin
          If Resources[I].NameId > Resources[I + 1].NameId Then
          Begin
            Temp := Resources[I];
            Resources[I] := Resources[I + 1];
            Resources[I + 1] := Temp;
            Swapped := True;
          End;
        End
        Else If (Not Resources[I].NameIsId) And Resources[I + 1].NameIsId Then
        Begin
          { Les noms textuels viennent apres les IDs numeriques }
          Temp := Resources[I];
          Resources[I] := Resources[I + 1];
          Resources[I + 1] := Temp;
          Swapped := True;
        End;
      End;
    End;
  Until Not Swapped;
End;

{ ----- Procedure WriteAllResources ----- }
{ Parcourt la table des ressources et ecrit chaque ressource }
Procedure WriteAllResources(OutputFormat : Integer);
Var
  I         : Integer;
  Res       : TResourceEntry;
  DataStart : LongInt;
  HdrStart  : LongInt;
Begin
  { Trier les ressources par type }
  SortResourcesByType;

  { Ecrire chaque ressource de la table }
  For I := 1 To ResCount Do
  Begin
    Res := Resources[I];

    { Enregistrer la position de debut des donnees }
    DataStart := GetResPos;

    { Note: La plupart des ressources (ICON, CURSOR, BITMAP, RCDATA, etc.)
      sont deja ecrites lors du parsing dans leurs procedures respectives
      (WriteIcon, WriteCursor, WriteBitmap, WriteRCData, etc.).

      Cette procedure est principalement utilisee pour les ressources
      qui n'ont pas ete ecrites immediatement, ou pour une reecriture
      complete du fichier .RES apres collecte de toutes les ressources. }

    { Les ressources individuelles sont ecrites par leurs procedures
      specifiques lors du parsing (WriteIcon, WriteBitmap, etc.)
      Cette boucle permet de verifier et afficher le contenu en mode verbeux }

    If Opts.Verbose Then
    Begin
      Write('  ');
      If Res.TypeIsId Then
        Write(ResourceTypeName(Res.TypeId))
      Else
        Write('"', Res.TypeName, '"');

      Write(' ');
      If Res.NameIsId Then
        Write('#', Res.NameId)
      Else
        Write('"', Res.NameStr, '"');

      Write(' (', Res.DataSize, ' octets');
      If Res.LangId <> 0 Then
        Write(', lang=', HexWord(Res.LangId));
      WriteLn(')');
    End;
  End;
End;

{ ============================================================
  OS2-ZERO : PREPROCESSEUR BRANCHE SUR LE LEXER
  ============================================================
  Le RC de DEV-COOLS avait les procedures du preprocesseur (TODO 21)
  mais ne les appelait pas : les #include, #define et #ifdef etaient
  lus puis ignores, et un identificateur dans une expression valait 0.
  Ici :
  - LexDirective recoit la ligne d'une directive (lue par le lexer) et
    traite #include (pile de fichiers, LexPushFile), #define (symboles
    simples ; demande 276 : aussi les macros a parametres), #undef, #ifdef,
    #ifndef, #if, #elif, #else, #endif (avec defined(), les operateurs
    du C et les symboles connus), #pragma code_page(n) et #error ;
  - les lignes d'un bloc conditionnel inactif sont sautees ; dans un
    fichier inclus d'extension .H ou .C seules les directives comptent
    (comme le RC de Microsoft : les declarations du C sont ignorees) ;
  - un en-tete du systeme introuvable (windows.h, os2.h...) est ignore
    sans message : les symboles d'OS/2 sont connus de RC et ceux de
    Windows sont lus par l'analyseur d'origine ;
  - LexSubstitute remplace un identificateur defini par sa valeur :
    nombre (l'expression est evaluee), chaine ou autre identificateur ;
    pour la cible OS/2, les symboles d'OS/2 (WS_*, FCF_*, MIS_*, ...)
    deviennent aussi des nombres. }

Const
  O2_SYSHDR_COUNT = 24;
  O2SysHdr : Array[1..O2_SYSHDR_COUNT] Of String[12] = (
    'WINDOWS.H', 'WINRES.H', 'AFXRES.H', 'WINUSER.H', 'WINVER.H',
    'COMMCTRL.H', 'WINNT.H', 'WINBASE.H', 'DLGS.H', 'RICHEDIT.H',
    'NTVERP.H', 'COMMON.VER', 'OS2.H', 'OS2DEF.H', 'PMWIN.H', 'PMSTDDLG.H',
    'PMHELP.H', 'PMSHL.H', 'BSEDOS.H', 'PMGPI.H', 'PMBITMAP.H', 'OS2EMX.H',
    'PMWP.H', 'WPCONFIG.H');

  { OS2-Zero (demande 276) : symboles d'OS/2 ajoutes a la table
    O2SymName (ASSOCTABLE : EAF_* de pmwin.h ; RT_ASSOCTABLE, nom donne
    par RC au type RT_FKALONG qui porte la table des associations) }
  O2SYM2_COUNT = 5;
  O2Sym2Name : Array[1..O2SYM2_COUNT] Of String[20] = (
    'EAF_DEFAULTOWNER', 'EAF_UNCHANGEABLE', 'EAF_REUSEICON', 'RT_ASSOCTABLE',
    'DID_HELP');
  O2Sym2Value : Array[1..O2SYM2_COUNT] Of LongInt = (1, 2, 4, 17, 3);

  { OS2-Zero (demande 276) : constantes de Windows (winuser.h) connues
    du preprocesseur quand la cible est Windows (#if, valeurs de
    #define) ; valeurs nulles et identificateurs de boutons }
  WINSYM_COUNT = 40;
  WinSymName : Array[1..WINSYM_COUNT] Of String[20] = (
    'WS_OVERLAPPED', 'BS_PUSHBUTTON', 'SS_LEFT', 'ES_LEFT', 'IDOK',
    'IDCANCEL', 'IDABORT', 'IDRETRY', 'IDIGNORE', 'IDYES', 'IDNO', 'IDCLOSE',
    'IDHELP', 'IDC_STATIC', 'WM_USER', 'WS_EX_DLGMODALFRAME', 'WS_EX_TOPMOST',
    'WS_EX_ACCEPTFILES', 'WS_EX_TRANSPARENT', 'WS_EX_TOOLWINDOW',
    'WS_EX_WINDOWEDGE', 'WS_EX_CLIENTEDGE', 'WS_EX_CONTEXTHELP',
    'WS_EX_STATICEDGE', 'WS_EX_APPWINDOW', 'WS_OVERLAPPEDWINDOW',
    'WS_POPUPWINDOW', 'WS_CHILDWINDOW', 'WS_TILED', 'WS_ICONIC', 'WS_SIZEBOX',
    'BS_OWNERDRAW', 'BS_ICON', 'BS_BITMAP', 'BS_FLAT', 'LBS_STANDARD',
    'CBS_OWNERDRAWFIXED', 'SS_NOTIFY', 'ES_NUMBER', 'MB_OK');
  WinSymValue : Array[1..WINSYM_COUNT] Of LongInt = (
    0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, $400, 1, 8, $10, $20, $80,
    $100, $200, $400, $20000, $40000, $CF0000, LongInt($80880000), $40000000,
    0, $20000000, $40000, $B, $40, $80, $8000, $A00003, $10, $100, $2000, 0);

Var
  IfTaken    : Array[1..MAX_IFDEF_STACK] Of Boolean;
  O2CodePage : Word;        { CODEPAGE / #pragma code_page (OS/2) }
  SubstDepth : Integer;

{ ----- Function O2SymLookup ----- }
{ Cherche un symbole d'OS/2 (table O2SymName / O2SymValue) }
Function O2SymLookup(Const Name : TString; Var V : LongInt) : Boolean;
Var
  I : Integer;
Begin
  O2SymLookup := False;
  If (Length(Name) < 4) Or (Length(Name) > 31) Then Exit;
  { OS2-Zero (demande 276) : drapeaux de l'ASSOCTABLE (pmwin.h) }
  For I := 1 To O2SYM2_COUNT Do
    If O2Sym2Name[I] = Name Then
    Begin
      V := O2Sym2Value[I];
      O2SymLookup := True;
      Exit;
    End;
  For I := 1 To O2SYM_COUNT Do
    If O2SymName[I] = Name Then
    Begin
      V := O2SymValue[I];
      O2SymLookup := True;
      Exit;
    End;
End;

{ ----- Function WinSymLookup (OS2-Zero, demande 276) ----- }
{ Cherche une constante de Windows (cible Windows) : styles WS_*, DS_*,
  BS_*, SS_*, ES_*, LBS_*, CBS_* de l'analyseur d'origine, touches VK_*,
  table WinSymName }
Function WinSymLookup(Const Name : TString; Var V : LongInt) : Boolean;
Var
  I : Integer;
  U : TString;
Begin
  WinSymLookup := False;
  U := UpCaseStr(Name);
  For I := 1 To WINSYM_COUNT Do
    If WinSymName[I] = U Then
    Begin
      V := WinSymValue[I];
      WinSymLookup := True;
      Exit;
    End;
  V := DialogStyleFromName(U);
  If V = 0 Then V := ControlStyleFromName(U);
  If (V = 0) And (Copy(U, 1, 3) = 'VK_') Then V := VKeyFromName(U);
  WinSymLookup := V <> 0;
End;

{ ----- Evaluation d'une expression du C ----- }
{ EvalCExpr evalue une expression du C (valeur d'un #define, condition
  d'un #if). Unknown devient True si un identificateur inconnu a ete
  rencontre (il vaut alors 0). Rend False si l'expression est mal formee.
  Les fonctions Ev* travaillent sur EvS / EvP (sauvegardes par EvalCExpr,
  qui est rappelee pour la valeur d'un symbole). }
Var
  EvS   : TString;
  EvP   : Integer;
  EvOk  : Boolean;
  EvUnk : Boolean;

Function EvCur : Char;
Begin
  If EvP <= Length(EvS) Then EvCur := EvS[EvP] Else EvCur := #0;
End;

Function EvNxt : Char;
Begin
  If EvP + 1 <= Length(EvS) Then EvNxt := EvS[EvP + 1] Else EvNxt := #0;
End;

Procedure EvBlank;
Begin
  While (EvP <= Length(EvS)) And ((EvS[EvP] = ' ') Or (EvS[EvP] = #9)) Do Inc(EvP);
End;

Function EvIsIdCh(C : Char; First : Boolean) : Boolean;
Begin
  EvIsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            (C = '_') Or ((Not First) And (C >= '0') And (C <= '9'));
End;

Function EvReadId : TString;
Var R : TString;
Begin
  R := '';
  While (EvP <= Length(EvS)) And EvIsIdCh(EvS[EvP], R = '') Do
  Begin
    R := R + EvS[EvP];
    Inc(EvP);
  End;
  EvReadId := R;
End;

Function EvCond : LongInt; Forward;
Function EvUnary : LongInt; Forward;

Function EvIdValue(Const Id : TString) : LongInt;
Var
  W  : LongInt;
  U  : Boolean;
  DV : TString;
Begin
  EvIdValue := 0;
  If IsDefined(Id) And (SubstDepth < 16) Then
  Begin
    DV := Trim(GetDefineValue(Id));
    If DV = '' Then Exit;
    Inc(SubstDepth);
    U := False;
    If EvalCExpr(DV, W, U) Then EvIdValue := W
    Else EvUnk := True;
    If U Then EvUnk := True;
    Dec(SubstDepth);
  End
  Else If Os2Mode And O2SymLookup(Id, W) Then
    EvIdValue := W
  Else If (Not Os2Mode) And WinSymLookup(Id, W) Then
    EvIdValue := W
  Else If Id = 'WM_USER' Then
    EvIdValue := $1000
  Else
    EvUnk := True;
End;

Function EvPrimary : LongInt;
Var
  R, Save : LongInt;
  Id      : TString;
  Paren   : Boolean;
  C       : Char;
  Depth   : Integer;
  Args    : TMacArgs;
  NArgs   : Integer;
  B       : PMacBuf;
  K       : Integer;
  U       : Boolean;
Begin
  EvPrimary := 0;
  EvBlank;
  C := EvCur;
  If (C >= '0') And (C <= '9') Then
  Begin
    R := 0;
    If (C = '0') And ((EvNxt = 'x') Or (EvNxt = 'X')) Then
    Begin
      Inc(EvP, 2);
      While True Do
      Begin
        C := EvCur;
        If (C >= '0') And (C <= '9') Then R := (R Shl 4) + Ord(C) - 48
        Else If (C >= 'a') And (C <= 'f') Then R := (R Shl 4) + Ord(C) - 87
        Else If (C >= 'A') And (C <= 'F') Then R := (R Shl 4) + Ord(C) - 55
        Else Break;
        Inc(EvP);
      End;
    End
    Else
      While (EvCur >= '0') And (EvCur <= '9') Do
      Begin
        R := R * 10 + Ord(EvCur) - 48;
        Inc(EvP);
      End;
    While (EvCur = 'L') Or (EvCur = 'l') Or (EvCur = 'U') Or (EvCur = 'u') Do Inc(EvP);
    EvPrimary := R;
  End
  Else If C = '''' Then
  Begin
    Inc(EvP);
    If (EvCur = '\') And (EvP < Length(EvS)) Then Inc(EvP);
    EvPrimary := Ord(EvCur);
    Inc(EvP);
    If EvCur = '''' Then Inc(EvP);
  End
  Else If C = '(' Then
  Begin
    { conversion de type du C : (PSZ)x, (ULONG)x... }
    Save := EvP;
    Inc(EvP);
    EvBlank;
    Id := EvReadId;
    EvBlank;
    While EvCur = '*' Do
    Begin
      Inc(EvP);
      EvBlank;
    End;
    If (Id <> '') And (EvCur = ')') And (Not IsDefined(Id)) And
       (Not O2SymLookup(Id, R)) Then
    Begin
      Inc(EvP);
      EvPrimary := EvUnary;
      Exit;
    End;
    EvP := Save + 1;
    R := EvCond;
    EvBlank;
    If EvCur = ')' Then Inc(EvP) Else EvOk := False;
    EvPrimary := R;
  End
  Else If EvIsIdCh(C, True) Then
  Begin
    Id := EvReadId;
    If Id = 'defined' Then
    Begin
      EvBlank;
      Paren := EvCur = '(';
      If Paren Then
      Begin
        Inc(EvP);
        EvBlank;
      End;
      Id := EvReadId;
      EvBlank;
      If Paren Then
      Begin
        If EvCur = ')' Then Inc(EvP) Else EvOk := False;
      End;
      If IsDefined(Id) Then EvPrimary := 1 Else EvPrimary := 0;
    End
    Else If (FindDefine(Id) > 0) And (DefineEntries[FindDefine(Id)].Params <> '') Then
    Begin
      { OS2-Zero (demande 276) : appel d'une macro a parametres }
      EvBlank;
      If (EvCur <> '(') Or (SubstDepth >= 16) Then
      Begin
        EvUnk := True;
        Exit;
      End;
      Inc(EvP);
      Save := EvP;
      Depth := 0;
      While (EvP <= Length(EvS)) And Not ((EvCur = ')') And (Depth = 0)) Do
      Begin
        If EvCur = '(' Then Inc(Depth)
        Else If EvCur = ')' Then Dec(Depth);
        Inc(EvP);
      End;
      MacSplitArgs(Copy(EvS, Save, EvP - Save), Args, NArgs);
      If EvCur = ')' Then Inc(EvP) Else EvOk := False;
      New(B);
      B^.Len := 0;
      K := FindDefine(Id);
      MacExpandBody(DefineEntries[K].Value, DefineEntries[K].Params, Args, NArgs, B);
      Id := '';
      For K := 1 To B^.Len Do
        If Length(Id) < 255 Then Id := Id + B^.Txt[K];
      Dispose(B);
      Inc(SubstDepth);
      U := False;
      If EvalCExpr(Id, R, U) Then EvPrimary := R Else EvOk := False;
      If U Then EvUnk := True;
      Dec(SubstDepth);
    End
    Else
      EvPrimary := EvIdValue(Id);
  End
  Else
    EvOk := False;
End;

Function EvUnary : LongInt;
Var C : Char;
Begin
  EvBlank;
  C := EvCur;
  If C = '-' Then
  Begin
    Inc(EvP);
    EvUnary := -EvUnary;
  End
  Else If C = '+' Then
  Begin
    Inc(EvP);
    EvUnary := EvUnary;
  End
  Else If C = '~' Then
  Begin
    Inc(EvP);
    EvUnary := Not EvUnary;
  End
  Else If (C = '!') And (EvNxt <> '=') Then
  Begin
    Inc(EvP);
    If EvUnary = 0 Then EvUnary := 1 Else EvUnary := 0;
  End
  Else
    EvUnary := EvPrimary;
End;

Function EvMul : LongInt;
Var R, B : LongInt; C : Char;
Begin
  R := EvUnary;
  While True Do
  Begin
    EvBlank;
    C := EvCur;
    If (C = '*') Or (C = '/') Or (C = '%') Then
    Begin
      Inc(EvP);
      B := EvUnary;
      If C = '*' Then R := R * B
      Else If B = 0 Then EvOk := False
      Else If C = '/' Then R := R Div B
      Else R := R Mod B;
    End
    Else Break;
  End;
  EvMul := R;
End;

Function EvAdd : LongInt;
Var R : LongInt; C : Char;
Begin
  R := EvMul;
  While True Do
  Begin
    EvBlank;
    C := EvCur;
    If C = '+' Then
    Begin
      Inc(EvP);
      R := R + EvMul;
    End
    Else If C = '-' Then
    Begin
      Inc(EvP);
      R := R - EvMul;
    End
    Else Break;
  End;
  EvAdd := R;
End;

Function EvShift : LongInt;
Var R : LongInt;
Begin
  R := EvAdd;
  While True Do
  Begin
    EvBlank;
    If (EvCur = '<') And (EvNxt = '<') Then
    Begin
      Inc(EvP, 2);
      R := R Shl EvAdd;
    End
    Else If (EvCur = '>') And (EvNxt = '>') Then
    Begin
      Inc(EvP, 2);
      R := R Shr EvAdd;
    End
    Else Break;
  End;
  EvShift := R;
End;

Function EvRel : LongInt;
Var R, B : LongInt; Op : String[2];
Begin
  R := EvShift;
  While True Do
  Begin
    EvBlank;
    If ((EvCur = '<') Or (EvCur = '>')) And (EvNxt <> EvCur) Then
    Begin
      Op := EvCur;
      Inc(EvP);
      If EvCur = '=' Then
      Begin
        Op := Op + '=';
        Inc(EvP);
      End;
      B := EvShift;
      If Op = '<' Then R := Ord(R < B)
      Else If Op = '>' Then R := Ord(R > B)
      Else If Op = '<=' Then R := Ord(R <= B)
      Else R := Ord(R >= B);
    End
    Else Break;
  End;
  EvRel := R;
End;

Function EvEqu : LongInt;
Var R, B : LongInt; C : Char;
Begin
  R := EvRel;
  While True Do
  Begin
    EvBlank;
    C := EvCur;
    If ((C = '=') Or (C = '!')) And (EvNxt = '=') Then
    Begin
      Inc(EvP, 2);
      B := EvRel;
      If C = '=' Then R := Ord(R = B) Else R := Ord(R <> B);
    End
    Else Break;
  End;
  EvEqu := R;
End;

Function EvBAnd : LongInt;
Var R : LongInt;
Begin
  R := EvEqu;
  While True Do
  Begin
    EvBlank;
    If (EvCur = '&') And (EvNxt <> '&') Then
    Begin
      Inc(EvP);
      R := R And EvEqu;
    End
    Else Break;
  End;
  EvBAnd := R;
End;

Function EvBXor : LongInt;
Var R : LongInt;
Begin
  R := EvBAnd;
  While True Do
  Begin
    EvBlank;
    If EvCur = '^' Then
    Begin
      Inc(EvP);
      R := R Xor EvBAnd;
    End
    Else Break;
  End;
  EvBXor := R;
End;

Function EvBOr : LongInt;
Var R : LongInt;
Begin
  R := EvBXor;
  While True Do
  Begin
    EvBlank;
    If (EvCur = '|') And (EvNxt <> '|') Then
    Begin
      Inc(EvP);
      R := R Or EvBXor;
    End
    Else Break;
  End;
  EvBOr := R;
End;

Function EvLAnd : LongInt;
Var R, B : LongInt;
Begin
  R := EvBOr;
  While True Do
  Begin
    EvBlank;
    If (EvCur = '&') And (EvNxt = '&') Then
    Begin
      Inc(EvP, 2);
      B := EvBOr;
      R := Ord((R <> 0) And (B <> 0));
    End
    Else Break;
  End;
  EvLAnd := R;
End;

Function EvLOr : LongInt;
Var R, B : LongInt;
Begin
  R := EvLAnd;
  While True Do
  Begin
    EvBlank;
    If (EvCur = '|') And (EvNxt = '|') Then
    Begin
      Inc(EvP, 2);
      B := EvLAnd;
      R := Ord((R <> 0) Or (B <> 0));
    End
    Else Break;
  End;
  EvLOr := R;
End;

Function EvCond : LongInt;
Var R, A, B : LongInt;
Begin
  R := EvLOr;
  EvBlank;
  If EvCur = '?' Then
  Begin
    Inc(EvP);
    A := EvCond;
    EvBlank;
    If EvCur = ':' Then Inc(EvP) Else EvOk := False;
    B := EvCond;
    If R <> 0 Then R := A Else R := B;
  End;
  EvCond := R;
End;

Function EvalCExpr(Const S : TString; Var V : LongInt; Var Unknown : Boolean) : Boolean;
Var
  SS : TString;
  SP : Integer;
  SO, SU : Boolean;
Begin
  SS := EvS; SP := EvP; SO := EvOk; SU := EvUnk;
  EvS := S;
  EvP := 1;
  EvOk := True;
  EvUnk := False;
  V := EvCond;
  EvBlank;
  If EvP <= Length(EvS) Then EvOk := False;
  EvalCExpr := EvOk;
  If EvUnk Then Unknown := True;
  EvS := SS; EvP := SP; EvOk := SO; EvUnk := SU;
End;

{ ----- Function PpStripComments ----- }
{ Retire les commentaires // et /* */ d'une ligne de directive (hors
  chaines) et remplace les tabulations par des espaces }
Function PpStripComments(Const L : TString) : TString;
Var
  R    : TString;
  I    : Integer;
  InQ  : Char;
Begin
  R := '';
  I := 1;
  InQ := #0;
  While I <= Length(L) Do
  Begin
    If InQ <> #0 Then
    Begin
      R := R + L[I];
      If L[I] = InQ Then InQ := #0;
      Inc(I);
    End
    Else If (L[I] = '"') Or (L[I] = '''') Then
    Begin
      InQ := L[I];
      R := R + L[I];
      Inc(I);
    End
    Else If (L[I] = '/') And (I < Length(L)) And (L[I + 1] = '/') Then
      I := Length(L) + 1
    Else If (L[I] = '/') And (I < Length(L)) And (L[I + 1] = '*') Then
    Begin
      Inc(I, 2);
      While (I < Length(L)) And Not ((L[I] = '*') And (L[I + 1] = '/')) Do Inc(I);
      Inc(I, 2);
      R := R + ' ';
    End
    Else
    Begin
      If L[I] = #9 Then R := R + ' ' Else R := R + L[I];
      Inc(I);
    End;
  End;
  PpStripComments := Trim(R);
End;

{ ----- Function PpFindInclude ----- }
{ Cherche un fichier inclus : repertoire du source, repertoire courant,
  options -i / -I / /I, puis variable INCLUDE (sauf /X ou -x) }
Function PpFindInclude(Const AName : TString) : TString;
Var
  R, Env, D : TString;
  I         : Integer;
Begin
  PpFindInclude := '';
  If (BasePath <> '') And (BasePath <> '.' + DirectorySeparator) And
     FileExists(BasePath + AName) Then
  Begin
    PpFindInclude := BasePath + AName;
    Exit;
  End;
  R := FindIncludeFile(AName);
  If R <> '' Then
  Begin
    PpFindInclude := R;
    Exit;
  End;
  If Opts.IgnoreInclude Then Exit;
  Env := GetEnv('INCLUDE');
  While Env <> '' Do
  Begin
    I := Pos(';', Env);
    If I = 0 Then I := Length(Env) + 1;
    D := Trim(Copy(Env, 1, I - 1));
    Delete(Env, 1, I);
    If D <> '' Then
    Begin
      If (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then
        D := D + DirectorySeparator;
      If FileExists(D + AName) Then
      Begin
        PpFindInclude := D + AName;
        Exit;
      End;
    End;
  End;
End;

{ ----- Function PpIsSysHeader ----- }
Function PpIsSysHeader(Const AName : TString) : Boolean;
Var
  I : Integer;
  U : TString;
Begin
  U := UpCaseStr(ExtractFileName(AName));
  PpIsSysHeader := False;
  For I := 1 To O2_SYSHDR_COUNT Do
    If O2SysHdr[I] = U Then PpIsSysHeader := True;
End;

{ ----- Procedure PpInclude ----- }
{ Ouvre un fichier inclus (#include ou RCINCLUDE) }
Procedure PpInclude(Const AName : TString; Angle, HdrOnly : Boolean);
Var
  Full : TString;
  U    : TString;
Begin
  Full := PpFindInclude(AName);
  If Full = '' Then
  Begin
    If Angle Or PpIsSysHeader(AName) Then
    Begin
      If Opts.Verbose Then
        WriteLn('  En-tete du systeme ignore : ', AName);
    End
    Else
      Warning('Fichier inclus introuvable : ' + AName);
    Exit;
  End;
  If Opts.Verbose Then
    WriteLn('  Inclusion de ', Full);
  LexPushFile(Full);
  U := UpCaseStr(Full);
  LexHdr[LexLevel] := HdrOnly And
    ((Copy(U, Length(U) - 1, 2) = '.H') Or (Copy(U, Length(U) - 1, 2) = '.C') Or
     (Copy(U, Length(U) - 3, 4) = '.HPP'));
End;

{ ----- Function PpParentActive ----- }
Function PpParentActive : Boolean;
Begin
  If IfdefLevel <= 1 Then PpParentActive := True
  Else PpParentActive := IfdefStack[IfdefLevel - 1].Active;
End;

{ ----- Procedure LexDirective ----- }
Procedure LexDirective(Const ALine : TString);
Var
  L, Dir, Rest, Name, Value : TString;
  I       : Integer;
  V       : LongInt;
  Unk     : Boolean;
  Angle   : Boolean;
Begin
  L := PpStripComments(ALine);
  { retirer le # et les espaces qui le suivent }
  If (L <> '') And (L[1] = '#') Then Delete(L, 1, 1);
  L := Trim(L);
  I := 1;
  While (I <= Length(L)) And (L[I] <> ' ') And (L[I] <> '"') And (L[I] <> '<') And
        (L[I] <> '(') Do Inc(I);
  Dir := UpCaseStr(Copy(L, 1, I - 1));
  Rest := Trim(Copy(L, I, 255));

  If (Dir = 'IFDEF') Or (Dir = 'IFNDEF') Then
  Begin
    If Dir = 'IFDEF' Then ProcessIfdef(L) Else ProcessIfndef(L);
    IfTaken[IfdefLevel] := IfdefStack[IfdefLevel].Active Or (Not PpParentActive);
    Exit;
  End;
  If Dir = 'IF' Then
  Begin
    If IfdefLevel >= MAX_IFDEF_STACK Then
      FatalError('Trop de #if imbriques');
    Inc(IfdefLevel);
    IfdefStack[IfdefLevel].ElseSeen := False;
    If PpParentActive Then
    Begin
      Unk := False;
      If Not EvalCExpr(Rest, V, Unk) Then
      Begin
        Warning('Expression de #if non comprise : ' + Rest);
        V := 0;
      End;
      IfdefStack[IfdefLevel].Active := V <> 0;
      IfTaken[IfdefLevel] := V <> 0;
    End
    Else
    Begin
      IfdefStack[IfdefLevel].Active := False;
      IfTaken[IfdefLevel] := True;
    End;
    Exit;
  End;
  If Dir = 'ELIF' Then
  Begin
    If IfdefLevel <= 0 Then
      FatalError('#elif sans #if correspondant');
    If IfTaken[IfdefLevel] Then
      IfdefStack[IfdefLevel].Active := False
    Else
    Begin
      Unk := False;
      If Not EvalCExpr(Rest, V, Unk) Then V := 0;
      IfdefStack[IfdefLevel].Active := V <> 0;
      IfTaken[IfdefLevel] := V <> 0;
    End;
    Exit;
  End;
  If Dir = 'ELSE' Then
  Begin
    If IfdefLevel <= 0 Then
      FatalError('#else sans #if correspondant');
    IfdefStack[IfdefLevel].ElseSeen := True;
    IfdefStack[IfdefLevel].Active := (Not IfTaken[IfdefLevel]) And PpParentActive;
    IfTaken[IfdefLevel] := True;
    Exit;
  End;
  If Dir = 'ENDIF' Then
  Begin
    ProcessEndif;
    Exit;
  End;

  { les autres directives ne comptent que dans un bloc actif }
  If Not IsPreprocessorActive Then Exit;

  If Dir = 'DEFINE' Then
  Begin
    I := 1;
    Name := '';
    While (I <= Length(Rest)) And (((Rest[I] >= 'A') And (Rest[I] <= 'Z')) Or
          ((Rest[I] >= 'a') And (Rest[I] <= 'z')) Or (Rest[I] = '_') Or
          ((Rest[I] >= '0') And (Rest[I] <= '9'))) Do
    Begin
      Name := Name + Rest[I];
      Inc(I);
    End;
    If Name = '' Then
      Warning('#define sans nom')
    Else If (I <= Length(Rest)) And (Rest[I] = '(') Then
    Begin
      { OS2-Zero (demande 276) : macro a parametres F(a,b) valeur }
      Value := '';
      While (I <= Length(Rest)) And (Rest[I] <> ')') Do
      Begin
        If Rest[I] <> ' ' Then Value := Value + Rest[I];
        Inc(I);
      End;
      If I > Length(Rest) Then
        Warning('#define ' + Name + ' : parenthese fermante absente')
      Else
      Begin
        AddMacro(Name, Value + ')', Trim(Copy(Rest, I + 1, 255)));
        If Opts.Verbose Then
          WriteLn('  Macro a parametres : ', Name, Value, ')');
      End;
    End
    Else
    Begin
      Value := Trim(Copy(Rest, I, 255));
      AddDefine(Name, Value);
    End;
  End
  Else If Dir = 'UNDEF' Then
    RemoveDefine(Rest)
  Else If Dir = 'INCLUDE' Then
  Begin
    Angle := (Rest <> '') And (Rest[1] = '<');
    Name := ExtractIncludeFileName('include ' + Rest);
    If Name <> '' Then
      PpInclude(Name, Angle, True);
  End
  Else If Dir = 'PRAGMA' Then
  Begin
    If Pos('CODE_PAGE', UpCaseStr(Rest)) > 0 Then
    Begin
      I := Pos('(', Rest);
      Value := Copy(Rest, I + 1, 255);
      If Pos(')', Value) > 0 Then Value := Copy(Value, 1, Pos(')', Value) - 1);
      Unk := False;
      If EvalCExpr(Trim(Value), V, Unk) And (V > 0) Then
        O2CodePage := Word(V);
    End;
  End
  Else If Dir = 'ERROR' Then
    Error('#error ' + Rest)
  Else If Opts.Verbose Then
    WriteLn('  Directive ignoree : #', Dir);
End;

{ ----- Procedure LexSubstitute ----- }
Procedure LexSubstitute(Var Tok : TToken);
Var
  DV  : TString;
  V   : LongInt;
  Unk : Boolean;
  K   : Integer;
Begin
  { constante numerique ou chaine (les autres macros sont developpees
    par LexTryMacro) }
  K := FindDefine(Tok.Value);
  If (Tok.Kind = TK_IDENT) And (K > 0) And (DefineEntries[K].Params = '') Then
  Begin
    DV := Trim(DefineEntries[K].Value);
    If DV = '' Then Exit;
    If (Length(DV) >= 2) And (DV[1] = '"') And (DV[Length(DV)] = '"') Then
    Begin
      Tok.Kind := TK_STRING;
      Tok.Value := Copy(DV, 2, Length(DV) - 2);
      Exit;
    End;
    Unk := False;
    SubstDepth := 0;
    If MacIsNumeric(DV, 0) And EvalCExpr(DV, V, Unk) And Not Unk Then
    Begin
      Tok.Kind := TK_NUMBER;
      Tok.IntVal := V;
      Tok.Value := IntToStr(V);
      Tok.IsLong := (DV[Length(DV)] = 'L') Or (DV[Length(DV)] = 'l');
      Exit;
    End;
  End;
  If (Tok.Kind = TK_IDENT) And Os2Mode And O2SymLookup(Tok.Value, V) Then
  Begin
    Tok.Kind := TK_NUMBER;
    Tok.IntVal := V;
    Tok.Value := IntToStr(V);
  End
  Else If (Tok.Kind = TK_IDENT) And (Not Os2Mode) Then
  Begin
    { cible Windows : numeros des boutons de winuser.h (les styles WS_*,
      DS_*... restent lus par l'analyseur d'origine) }
    V := -32768;
    If Tok.Value = 'IDOK' Then V := 1
    Else If Tok.Value = 'IDCANCEL' Then V := 2
    Else If Tok.Value = 'IDABORT' Then V := 3
    Else If Tok.Value = 'IDRETRY' Then V := 4
    Else If Tok.Value = 'IDIGNORE' Then V := 5
    Else If Tok.Value = 'IDYES' Then V := 6
    Else If Tok.Value = 'IDNO' Then V := 7
    Else If Tok.Value = 'IDCLOSE' Then V := 8
    Else If Tok.Value = 'IDHELP' Then V := 9
    Else If Tok.Value = 'IDC_STATIC' Then V := -1;
    If V <> -32768 Then
    Begin
      Tok.Kind := TK_NUMBER;
      Tok.IntVal := V;
      Tok.Value := IntToStr(V);
    End;
  End;
End;

{ ----- tampon d'octets et lecture d'un fichier entier (OS2-Zero) ----- }
{ (servent a la conversion des BITMAP et FONT, a /DUMP et a la liaison) }
Type
  TBigBytes = Array[0..$7FFFFF] Of Byte;
  PBigBytes = ^TBigBytes;

{ ----- lecture d'un fichier entier en memoire ----- }
Function LoadWhole(Const FName : TString; Var P : PBigBytes; Var Size : LongInt) : Boolean;
Var
  F     : File;
  OldFM : Byte;
  Got   : LongInt;
  N     : Word;
  Chunk : Word;
Begin
  LoadWhole := False;
  P := Nil;
  Size := 0;
  OldFM := FileMode;
  FileMode := 0;
  Assign(F, FName);
  {$I-}
  Reset(F, 1);
  {$I+}
  FileMode := OldFM;
  If IOResult <> 0 Then Exit;
  Size := FileSize(F);
  If (Size <= 0) Or (Size > $7FFFF0) Then
  Begin
    Close(F);
    Exit;
  End;
  GetMem(P, Size + 16);
  Got := 0;
  While Got < Size Do
  Begin
    If Size - Got > 32768 Then Chunk := 32768 Else Chunk := Size - Got;
    {$I-}
    BlockRead(F, P^[Got], Chunk, N);
    {$I+}
    If (IOResult <> 0) Or (N = 0) Then Break;
    Got := Got + N;
  End;
  Close(F);
  LoadWhole := Got = Size;
End;

Function PW(P : PBigBytes; O : LongInt) : LongInt;
Begin
  PW := P^[O] Or (LongInt(P^[O + 1]) Shl 8);
End;

Function PL(P : PBigBytes; O : LongInt) : LongInt;
Begin
  PL := PW(P, O) Or (PW(P, O + 2) Shl 16);
End;

Procedure SetW(P : PBigBytes; O, V : LongInt);
Begin
  P^[O] := V And $FF;
  P^[O + 1] := (V Shr 8) And $FF;
End;

Procedure SetL(P : PBigBytes; O, V : LongInt);
Begin
  SetW(P, O, V And $FFFF);
  SetW(P, O + 2, (V Shr 16) And $FFFF);
End;

{ ============================================================
  OS2-ZERO : COMPILATEUR DE RESSOURCES D'OS/2 (PRESENTATION MANAGER)
  ============================================================
  Cible OS/2 (option /OS2, -OS2, -T:OS2 ou detection automatique) :
  le .RC d'OS/2 est lu par l'analyseur ci-dessous et le .RES ecrit au
  format d'OS/2 (celui du RC d'IBM) : pour chaque ressource,
    FFh, WORD type, FFh, WORD id, WORD drapeaux, DWORD taille, donnees.
  Drapeaux : MOVEABLE 0010h, PURE 0020h, PRELOAD 0040h, DISCARDABLE
  1000h ; par defaut 1030h (MOVEABLE DISCARDABLE PURE), 0030h pour
  BITMAP et ACCELTABLE. Types (RT_*) : POINTER 1 (ICON et POINTER),
  BITMAP 2, MENU 3, DIALOG 4, STRING 5, FONTDIR 6, FONT 7, ACCELTABLE 8,
  RCDATA 9, MESSAGE 10, DLGINCLUDE 11, HELPTABLE 18, HELPSUBTABLE 19,
  DEFAULTICON 22.
  Formats des donnees :
  - MENU : ULONG cbSize, USHORT codepage, USHORT classe (4), USHORT
    nombre d'elements, puis pour chaque element USHORT afStyle, USHORT
    afAttribute, USHORT id, le texte ASCIIZ (sauf MIS_SEPARATOR) et,
    pour un MIS_SUBMENU, le sous-menu (meme structure) ;
  - DLGTEMPLATE : en-tete de 14 octets (cbTemplate, type 0, codepage,
    offadlgti 14, fsTemplateStatus 1, iItemFocus FFFFh, coffPresParams
    0), les DLGTITEM de 30 octets en ordre prefixe (fsItemStatus,
    cChildren, cchClassName, offClassName -- ou numero de la classe
    WC_* --, cchText, offText, flStyle, x, y, cx, cy, id, offPresParams,
    offCtlData), puis les classes, textes, CTLDATA (FCF sur 4 octets
    pour DIALOG, FRAME et WINDOW) et PRESPARAMS ;
  - STRINGTABLE / MESSAGETABLE : paquets de 16 chaines (ressource
    id Div 16 + 1) : USHORT codepage, puis pour chaque chaine un octet
    de longueur (zero final compris), le texte et le zero ;
  - ACCELTABLE : USHORT nombre, USHORT codepage, puis USHORT fs, key,
    cmd par touche (AF_CHAR, AF_VIRTUALKEY, AF_SHIFT...) ;
  - HELPTABLE : idApp, idSubtable, FFFFh, idExtPanel, ... 0 ;
    HELPSUBTABLE : SUBITEMSIZE, les elements, 0 ;
  - RCDATA / RESOURCE : nombres sur 16 bits (32 avec L), chaines ;
  - ICON, POINTER, BITMAP, FONT, DEFAULTICON : le fichier tel quel ; la
    premiere icone de numero 1 est aussi ecrite en DEFAULTICON (22),
    comme le font le RC d'IBM et celui de Watcom.
  Les expressions suivent le RC d'OS/2 : un style donne a un controle
  (PUSHBUTTON...) se combine a son style par defaut ; NOT X retire les
  bits de X (ex. WS_TABSTOP | NOT WS_VISIBLE). }

Const
  O2RT_POINTER      = 1;
  O2RT_BITMAP       = 2;
  O2RT_MENU         = 3;
  O2RT_DIALOG       = 4;
  O2RT_STRING       = 5;
  O2RT_FONTDIR      = 6;
  O2RT_FONT         = 7;
  O2RT_ACCELTABLE   = 8;
  O2RT_RCDATA       = 9;
  O2RT_MESSAGE      = 10;
  O2RT_DLGINCLUDE   = 11;
  O2RT_HELPTABLE    = 18;
  O2RT_HELPSUBTABLE = 19;
  O2RT_DEFAULTICON  = 22;
  O2RT_ASSOCTABLE   = 17;   { demande 276 : RT_FKALONG (voir O2AssocTable) }
  O2_MAXFONTS       = 32;   { polices (repertoire FONTDIR) }

  O2MF_MDP = $1030;
  O2MF_MP  = $0030;

  O2_BUFSIZE  = 65520;
  O2_POOLSIZE = 32000;
  O2_MAXITEMS = 300;
  O2_MAXRES   = 1024;

  O2_KW_COUNT = 62;
  O2Keywords : Array[1..O2_KW_COUNT] Of String[16] = (
    'ACCELTABLE', 'ASSOCTABLE', 'AUTOCHECKBOX', 'AUTORADIOBUTTON', 'BITMAP',
    'CHECKBOX', 'CODEPAGE', 'COMBOBOX', 'CONTAINER', 'CONTROL', 'CTEXT',
    'CTLDATA', 'DEFAULTICON', 'DEFPUSHBUTTON', 'DIALOG', 'DLGINCLUDE',
    'DLGTEMPLATE', 'EDITTEXT', 'ENTRYFIELD', 'FONT', 'FRAME', 'GROUPBOX',
    'HELPITEM', 'HELPSUBITEM', 'HELPSUBTABLE', 'HELPTABLE', 'ICON', 'LISTBOX',
    'LTEXT', 'MENU', 'MENUITEM', 'MESSAGETABLE', 'MLE', 'NOTEBOOK', 'POINTER',
    'PRESPARAMS', 'PUSHBUTTON', 'RADIOBUTTON', 'RCDATA', 'RCINCLUDE', 'RESOURCE',
    'RTEXT', 'SLIDER', 'SPINBUTTON', 'STRINGTABLE', 'SUBMENU', 'VALUESET',
    'WINDOW', 'WINDOWTEMPLATE', 'PRELOAD', 'LOADONCALL', 'FIXED', 'MOVEABLE',
    'DISCARDABLE', 'PURE', 'IMPURE', 'SEGALIGN', 'SEPARATOR', 'SUBITEMSIZE',
    'VIRTUALKEY', 'SCANCODE', 'SYSCOMMAND');

Type
  TO2Buf = Array[0..O2_BUFSIZE - 1] Of Byte;
  TO2Item = Record
    Children : Integer;
    Parent   : Integer;
    ClsOrd   : Word;        { classe WC_* (mot faible) si ClsLen = 0 }
    ClsOfs   : Integer;     { classe nommee : position dans O2Pool }
    ClsLen   : Integer;
    TxtOfs   : Integer;     { texte (position et longueur, zero non compris) }
    TxtLen   : Integer;
    TxtNum   : Boolean;     { texte numerique : 3 octets FFh lo hi }
    Style    : LongInt;
    X, Y     : Integer;
    CX, CY   : Integer;
    Id       : Word;
    Frame    : Boolean;     { DIALOG, FRAME, WINDOW : 4 octets de FCF }
    Fcf      : LongInt;
    CtlOfs   : Integer;
    CtlLen   : Integer;
    PpOfs    : Integer;
    PpLen    : Integer;
  End;

Var
  O2Tok       : TToken;     { jeton courant (non consomme) }
  O2Nl        : Boolean;    { un saut de ligne precede O2Tok }
  O2Buf       : TO2Buf;
  O2Len       : LongInt;
  O2Pool      : Array[0..O2_POOLSIZE - 1] Of Byte;
  O2PoolLen   : Integer;
  O2Items     : Array[1..O2_MAXITEMS] Of TO2Item;
  O2ItemCount : Integer;
  O2ResType   : Array[1..O2_MAXRES] Of Word;
  O2ResId     : Array[1..O2_MAXRES] Of Word;
  O2ResFlags  : Array[1..O2_MAXRES] Of Word;
  O2ResSize   : Array[1..O2_MAXRES] Of LongInt;
  O2ResCount  : Integer;
  O2FirstIcon : Boolean;
  O2StrKind   : Array[1..MAX_STRINGS] Of Byte;   { 0 STRING, 1 MESSAGE }
  O2StrCp     : Array[1..MAX_STRINGS] Of Word;
  O2StrFl     : Array[1..MAX_STRINGS] Of Word;
  O2FontCnt   : Integer;    { demande 276 : polices ecrites (FONTDIR) }
  O2FontId    : Array[1..O2_MAXFONTS] Of Word;
  O2FontMet   : Array[1..O2_MAXFONTS] Of Array[0..255] Of Byte;
  O2FontMetSz : Array[1..O2_MAXFONTS] Of Integer;
  O2Mask      : LongInt;    { masque de la derniere expression }
  O2Long      : Boolean;    { derniere expression : nombre suffixe L }

{ ----- lecture des jetons (sauts de ligne ignores) ----- }
Procedure O2Advance;
Begin
  O2Nl := False;
  Repeat
    NextToken;
    If CurrToken.Kind = TK_NEWLINE Then O2Nl := True;
  Until CurrToken.Kind <> TK_NEWLINE;
  O2Tok := CurrToken;
End;

Function O2Up : TString;
Begin
  If O2Tok.Kind In [TK_IDENT, TK_BEGIN, TK_END] Then O2Up := UpCaseStr(O2Tok.Value)
  Else O2Up := '';
End;

Function O2IsWord(Const W : TString) : Boolean;
Begin
  O2IsWord := (O2Tok.Kind = TK_IDENT) And (UpCaseStr(O2Tok.Value) = W);
End;

Function O2IsBegin : Boolean;
Begin
  O2IsBegin := (O2Tok.Kind = TK_BEGIN) Or (O2Tok.Kind = TK_LBRACE);
End;

Function O2IsEnd : Boolean;
Begin
  O2IsEnd := (O2Tok.Kind = TK_END) Or (O2Tok.Kind = TK_RBRACE) Or (O2Tok.Kind = TK_EOF);
End;

Procedure O2Comma;
Begin
  If O2Tok.Kind = TK_COMMA Then O2Advance;
End;

Function O2IsKeyword(Const W : TString) : Boolean;
Var I : Integer;
Begin
  O2IsKeyword := False;
  For I := 1 To O2_KW_COUNT Do
    If O2Keywords[I] = W Then
    Begin
      O2IsKeyword := True;
      Exit;
    End;
End;

{ le jeton courant commence-t-il une expression ? }
Function O2StartsExpr : Boolean;
Begin
  Case O2Tok.Kind Of
    TK_NUMBER, TK_MINUS, TK_LPAREN, TK_NOT : O2StartsExpr := True;
    TK_IDENT : O2StartsExpr := Not O2IsKeyword(UpCaseStr(O2Tok.Value));
  Else
    O2StartsExpr := (O2Tok.Kind = TK_CHAR) And (O2Tok.Value = '!');
  End;
End;

Procedure O2Expect(Const What : TString);
Begin
  Error('Attendu ' + What + ', trouve "' + O2Tok.Value + '"');
End;

{ ----- expressions (valeur et masque, comme le RC d'OS/2) ----- }
Function O2Or(Var M : LongInt) : LongInt; Forward;

Function O2Unary(Var M : LongInt) : LongInt;
Var V : LongInt;
Begin
  O2Unary := 0;
  M := 0;
  Case O2Tok.Kind Of
    TK_NUMBER :
    Begin
      V := O2Tok.IntVal;
      If O2Tok.IsLong Then O2Long := True;
      M := V;
      O2Unary := V;
      O2Advance;
    End;
    TK_MINUS :
    Begin
      O2Advance;
      O2Unary := -O2Unary(M);
    End;
    TK_NOT :
    Begin
      If O2Tok.Value = '~' Then
      Begin
        O2Advance;
        O2Unary := Not O2Unary(M);
      End
      Else
      Begin
        O2Advance;
        If O2Unary(M) = 0 Then O2Unary := 1 Else O2Unary := 0;
      End;
    End;
    TK_LPAREN :
    Begin
      O2Advance;
      V := O2Or(M);
      If O2Tok.Kind = TK_RPAREN Then O2Advance Else O2Expect('")"');
      O2Unary := V;
    End;
    TK_IDENT :
    Begin
      Error('Symbole non defini : ' + O2Tok.Value);
      O2Advance;
    End;
  Else
    If (O2Tok.Kind = TK_CHAR) And (O2Tok.Value = '!') Then
    Begin
      O2Advance;
      If O2Unary(M) = 0 Then O2Unary := 1 Else O2Unary := 0;
    End
    Else
      O2Expect('une expression');
  End;
End;

Function O2Mul(Var M : LongInt) : LongInt;
Var V, B, M2 : LongInt; Op : Char;
Begin
  V := O2Unary(M);
  While ((O2Tok.Kind = TK_CHAR) And ((O2Tok.Value = '*') Or (O2Tok.Value = '%'))) Or
        ((O2Tok.Kind = TK_IDENT) And (O2Tok.Value = '/')) Do
  Begin
    Op := O2Tok.Value[1];
    O2Advance;
    B := O2Unary(M2);
    M := M Or M2;
    If Op = '*' Then V := V * B
    Else If B = 0 Then Error('Division par zero')
    Else If Op = '/' Then V := V Div B
    Else V := V Mod B;
  End;
  O2Mul := V;
End;

Function O2Add(Var M : LongInt) : LongInt;
Var V, M2 : LongInt;
Begin
  V := O2Mul(M);
  While (O2Tok.Kind = TK_PLUS) Or (O2Tok.Kind = TK_MINUS) Do
  Begin
    If O2Tok.Kind = TK_PLUS Then
    Begin
      O2Advance;
      V := V + O2Mul(M2);
    End
    Else
    Begin
      O2Advance;
      V := V - O2Mul(M2);
    End;
    M := M Or M2;
  End;
  O2Add := V;
End;

Function O2And(Var M : LongInt) : LongInt;
Var V, M2 : LongInt;
Begin
  V := O2Add(M);
  While (O2Tok.Kind = TK_CHAR) And (O2Tok.Value = '&') Do
  Begin
    O2Advance;
    V := V And O2Add(M2);
    M := M Or M2;
  End;
  O2And := V;
End;

Function O2Xor(Var M : LongInt) : LongInt;
Var V, M2 : LongInt;
Begin
  V := O2And(M);
  While (O2Tok.Kind = TK_CHAR) And (O2Tok.Value = '^') Do
  Begin
    O2Advance;
    V := V Xor O2And(M2);
    M := M Or M2;
  End;
  O2Xor := V;
End;

Function O2Or(Var M : LongInt) : LongInt;
Var V, M2 : LongInt;
Begin
  V := O2Xor(M);
  While O2Tok.Kind = TK_PIPE Do
  Begin
    O2Advance;
    V := V Or O2Xor(M2);
    M := M Or M2;
  End;
  O2Or := V;
End;

{ expression complete : valeur ; O2Mask recoit le masque }
Function O2Expr : LongInt;
Var M : LongInt;
Begin
  O2Long := False;
  O2Expr := O2Or(M);
  O2Mask := M;
End;

{ chaine (des chaines voisines sont mises bout a bout) }
Function O2String : TString;
Var S : TString;
Begin
  S := '';
  If O2Tok.Kind <> TK_STRING Then
    O2Expect('une chaine')
  Else
    While O2Tok.Kind = TK_STRING Do
    Begin
      S := S + O2Tok.Value;
      O2Advance;
    End;
  O2String := S;
End;

{ ----- tampon de la ressource ----- }
Procedure O2PutB(B : Byte);
Begin
  If O2Len < O2_BUFSIZE Then
  Begin
    O2Buf[O2Len] := B;
    Inc(O2Len);
  End
  Else If O2Len = O2_BUFSIZE Then
  Begin
    Error('Ressource trop grande (64 Ko au plus)');
    Inc(O2Len);
  End;
End;

Procedure O2PutW(W : Word);
Begin
  O2PutB(Lo(W));
  O2PutB(Hi(W));
End;

Procedure O2PutL(L : LongInt);
Begin
  O2PutW(Word(L And $FFFF));
  O2PutW(Word((L Shr 16) And $FFFF));
End;

Procedure O2PutZ(Const S : TString);
Var I : Integer;
Begin
  For I := 1 To Length(S) Do O2PutB(Ord(S[I]));
  O2PutB(0);
End;

Procedure O2PatchW(Ofs : LongInt; W : Word);
Begin
  If Ofs + 1 < O2_BUFSIZE Then
  Begin
    O2Buf[Ofs] := Lo(W);
    O2Buf[Ofs + 1] := Hi(W);
  End;
End;

Procedure O2PatchL(Ofs : LongInt; L : LongInt);
Begin
  O2PatchW(Ofs, Word(L And $FFFF));
  O2PatchW(Ofs + 2, Word((L Shr 16) And $FFFF));
End;

{ ----- en-tete d'une ressource d'OS/2 ----- }
Procedure O2Header(Typ, Id, Flags : Word; Size : LongInt);
Begin
  WriteByte($FF);
  WriteWord(Typ);
  WriteByte($FF);
  WriteWord(Id);
  WriteWord(Flags);
  WriteDWord(Size);
  If O2ResCount < O2_MAXRES Then
  Begin
    Inc(O2ResCount);
    O2ResType[O2ResCount] := Typ;
    O2ResId[O2ResCount] := Id;
    O2ResFlags[O2ResCount] := Flags;
    O2ResSize[O2ResCount] := Size;
  End;
End;

{ ecrit la ressource construite dans O2Buf }
Procedure O2Emit(Typ, Id, Flags : Word);
Var I : LongInt;
Begin
  If O2Len > O2_BUFSIZE Then Exit;
  O2Header(Typ, Id, Flags, O2Len);
  For I := 0 To O2Len - 1 Do WriteByte(O2Buf[I]);
End;

{ ecrit un fichier tel quel comme ressource }
Procedure O2EmitFile(Typ, Id, Flags : Word; Const FName : TString);
Var
  F     : File;
  Full  : TString;
  Size  : LongInt;
  Chunk : Array[0..1023] Of Byte;
  N     : Word;
  I     : Integer;
  OldFM : Byte;
Begin
  Full := ResolveResourcePath(FName);
  If (Full = '') Or Not FileExists(Full) Then
  Begin
    FileNotFoundError(FName);
    Exit;
  End;
  OldFM := FileMode;
  FileMode := 0;
  Assign(F, Full);
  {$I-}
  Reset(F, 1);
  {$I+}
  FileMode := OldFM;
  If IOResult <> 0 Then
  Begin
    Error('Impossible d''ouvrir le fichier : ' + Full);
    Exit;
  End;
  Size := FileSize(F);
  O2Header(Typ, Id, Flags, Size);
  While Not Eof(F) Do
  Begin
    {$I-}
    BlockRead(F, Chunk, SizeOf(Chunk), N);
    {$I+}
    If (IOResult <> 0) Or (N = 0) Then Break;
    For I := 0 To N - 1 Do WriteByte(Chunk[I]);
  End;
  Close(F);
  If Opts.Verbose Then
    WriteLn('  Fichier ', Full, ' (', Size, ' octets)');
End;

{ ----- options memoire (PRELOAD, LOADONCALL, ...) ----- }
Function O2MemOptions(Def : Word) : Word;
Var
  F : Word;
  U : TString;
Begin
  F := Def;
  While True Do
  Begin
    U := O2Up;
    If U = 'PRELOAD' Then F := F Or $40 Or $20
    Else If U = 'LOADONCALL' Then F := (F And Not $40) Or $20
    Else If U = 'FIXED' Then F := (F And Not $10) Or $20
    Else If U = 'MOVEABLE' Then F := F Or $10 Or $20
    Else If U = 'DISCARDABLE' Then F := F Or $1000 Or $10 Or $20
    Else If U = 'PURE' Then F := F Or $20
    Else If U = 'IMPURE' Then F := F And Not $20
    Else If U = 'SEGALIGN' Then F := F
    Else Break;
    O2Advance;
  End;
  O2MemOptions := F;
End;

{ page de codes facultative apres les options }
Function O2OptCodePage : Word;
Begin
  O2OptCodePage := O2CodePage;
  If (O2Tok.Kind = TK_NUMBER) And (Not O2Nl) Then
  Begin
    O2OptCodePage := Word(O2Tok.IntVal);
    O2Advance;
  End;
End;

{ numero d'une ressource }
Function O2ResIdent : Word;
Begin
  O2ResIdent := 0;
  If O2Tok.Kind = TK_IDENT Then
  Begin
    Error('Numero de ressource non defini : ' + O2Tok.Value +
          ' (les ressources d''OS/2 sont numerotees)');
    O2Advance;
  End
  Else If O2Tok.Kind = TK_STRING Then
  Begin
    Error('Nom de ressource "' + O2Tok.Value + '" : OS/2 n''accepte que des numeros');
    O2Advance;
  End
  Else
    O2ResIdent := Word(O2Expr);
End;

{ nom de fichier : chaine, ou mots jusqu'a la fin de la ligne }
Function O2FileName : TString;
Var S : TString;
Begin
  If O2Tok.Kind = TK_STRING Then
  Begin
    O2FileName := O2Tok.Value;
    O2Advance;
    Exit;
  End;
  S := '';
  Repeat
    S := S + O2Tok.Value;
    O2Advance;
  Until O2Nl Or (O2Tok.Kind = TK_EOF) Or (O2Tok.Kind = TK_STRING);
  O2FileName := S;
End;

{ saute un bloc BEGIN ... END (instruction non geree) }
Procedure O2SkipBlock;
Var Depth : Integer;
Begin
  While (Not O2IsBegin) And (O2Tok.Kind <> TK_EOF) Do O2Advance;
  Depth := 0;
  Repeat
    If O2IsBegin Then Inc(Depth)
    Else If (O2Tok.Kind = TK_END) Or (O2Tok.Kind = TK_RBRACE) Then Dec(Depth);
    O2Advance;
  Until (Depth <= 0) Or (O2Tok.Kind = TK_EOF);
End;

Procedure O2ExpectBegin;
Begin
  If O2IsBegin Then O2Advance Else O2Expect('BEGIN');
End;

Procedure O2ExpectEnd;
Begin
  If (O2Tok.Kind = TK_END) Or (O2Tok.Kind = TK_RBRACE) Then O2Advance
  Else O2Expect('END');
End;

{ ============================================================
  OS2-ZERO (demande 276) : BITMAP, FONT ET ASSOCTABLE
  ============================================================
  BITMAP id fichier.BMP
    Un bitmap deja au format d'OS/2 passe tel quel : BITMAPFILEHEADER
    d'OS/2 1.x (en-tete BITMAPINFOHEADER de 12 octets), d'OS/2 2.x
    (BITMAPINFOHEADER2 de 16 a 64 octets, sauf 40), tableau de bitmaps
    'BA', icones et pointeurs 'CI', 'IC', 'PT', 'CP'. Un BMP de Windows
    (BITMAPINFOHEADER de 40 octets, V4 de 108, V5 de 124 ; 1, 4, 8, 16,
    24 ou 32 bits par pel ; BI_RGB, BI_RLE8, BI_RLE4 ou BI_BITFIELDS ;
    lignes de bas en haut ou de haut en bas) est converti au format le
    plus repandu d'OS/2, celui d'OS/2 1.x que lisent toutes les versions
    (et GpiLoadBitmap d'OS2-Zero) :
      BITMAPFILEHEADER : usType 'BM', cbSize (taille de la structure,
        26), xHotspot 0, yHotspot 0, offBits ;
      BITMAPINFOHEADER : cbFix 12, cx et cy (USHORT), cPlanes 1,
        cBitCount (1, 4, 8 ou 24 ; 16 et 32 bits deviennent 24) ;
      table des couleurs : 2^n triplets RGB (bleu, vert, rouge) ;
      pels : lignes de bas en haut, alignees sur 4 octets (RLE
        decompresse).
  FONT id fichier.FNT
    Une police d'OS/2 (signature FFFFFFFEh, "OS/2 FONT") passe telle
    quelle. Une police bitmap de Windows (.FNT version 2.0 ou 3.0 ; pas
    les polices vectorielles ni les .FON) est convertie au format des
    polices d'OS/2 :
      FOCASIGNATURE  : FFFFFFFEh, 20, "OS/2 FONT" ;
      FOCAMETRICS    : 1, 168, famille et nom (32 octets chacun, le nom
        de Windows), page de codes 850, hauteurs (em, x, ascendante,
        descendante, interligne), largeurs (moyenne, maximale),
        resolution, premier caractere puis dernier, defaut et separateur
        relatifs au premier, taille nominale (dixiemes de point),
        drapeaux (FM_TYPE_FIXED, italique, souligne, barre, gras),
        poids (1 a 9), soulignement et barre ;
      FONTDEFINITIONHEADER : 2, 28, fsFontdef 47h (chasse fixe, type 1)
        ou 42h (proportionnelle, type 2), fsChardef 81h, usCellSize 6,
        xCellWidth, yCellHeight, xCellIncrement, A, B, C (0),
        pCellBaseOffset (ascendante) ;
      un FONTCHARDEF de 6 octets par caractere : deplacement de l'image
        depuis le debut de la police (ULONG) et largeur (USHORT) ;
      les images, comme dans la police de Windows : colonnes de 8 pels
        de large, de haut en bas, un octet par ligne ;
      fin : FFFFFFFFh, 8.
    Chaque police ajoute ses mesures au repertoire des polices FONTDIR
    (RT_FONTDIR, numero 1), ecrit a la fin : USHORT 6 (taille de
    l'en-tete), USHORT nombre de polices, USHORT taille des mesures,
    puis pour chaque police USHORT numero et sa FOCAMETRICS.
    Limites : pas de table de crenage, ni de mesures supplementaires ;
    les polices vectorielles et les .FON (ensemble de polices dans un
    executable NE de Windows) sont refuses.
  ASSOCTABLE id
  BEGIN
    "nom de l'association", "filtre", [drapeaux EAF_*], [icone]
  END
    Table des associations du Plan de travail (types et filtres de
    fichiers que le programme sait ouvrir). pmwin.h ne nomme pas de
    type RT_ASSOCTABLE : RC range la table sous le numero RT_FKALONG
    (17), comme le RC d'IBM d'apres la documentation disponible (le nom
    RT_ASSOCTABLE est accepte dans les expressions). Donnees : USHORT
    nombre d'entrees, puis pour chacune le nom ASCIIZ, le filtre ASCIIZ,
    USHORT drapeaux (EAF_DEFAULTOWNER 1, EAF_UNCHANGEABLE 2,
    EAF_REUSEICON 4), USHORT taille de l'icone (0 sans icone) et le
    fichier .ICO tel quel. }

{ charge un fichier de ressource (chemin resolu) ; Nil s'il manque }
Function O2LoadRes(Const FName : TString; Var P : PBigBytes; Var Size : LongInt) : Boolean;
Var Full : TString;
Begin
  O2LoadRes := False;
  P := Nil;
  Size := 0;
  Full := ResolveResourcePath(FName);
  If (Full = '') Or Not FileExists(Full) Then
  Begin
    FileNotFoundError(FName);
    Exit;
  End;
  If Not LoadWhole(Full, P, Size) Then
  Begin
    Error('Impossible de lire le fichier : ' + Full);
    Exit;
  End;
  If Opts.Verbose Then
    WriteLn('  Fichier ', Full, ' (', Size, ' octets)');
  O2LoadRes := True;
End;

{ ecrit Size octets de P comme ressource }
Procedure O2EmitBytes(Typ, Id, Flags : Word; P : PBigBytes; Size : LongInt);
Var I : LongInt;
Begin
  O2Header(Typ, Id, Flags, Size);
  For I := 0 To Size - 1 Do WriteByte(P^[I]);
End;

{ ----- BITMAP ----- }
Procedure O2EmitBitmap(Id, Fl : Word; Const FName : TString);
Var
  P, Q, Pix          : PBigBytes;
  Size, QSize        : LongInt;
  HSz, W, H, Bpp, Cmp : LongInt;
  NCol, OutBpp       : LongInt;
  SrcStride, Stride  : LongInt;
  Off, PalOfs, I, X, Y, Yo, Px : LongInt;
  TopDown            : Boolean;
  RMask, GMask, BMask : LongInt;
  RSh, GSh, BSh, RBits, GBits, BBits : LongInt;
  V, R, G, B, Cnt, C2 : LongInt;
  Sig                : Word;

  { position de depart et nombre de bits d'un masque }
  Procedure MaskInfo(M : LongInt; Var Sh, Bits : LongInt);
  Begin
    Sh := 0;
    Bits := 0;
    If M = 0 Then Exit;
    While (M And 1) = 0 Do
    Begin
      M := (M Shr 1) And $7FFFFFFF;
      Inc(Sh);
    End;
    While (M And 1) <> 0 Do
    Begin
      M := (M Shr 1) And $7FFFFFFF;
      Inc(Bits);
    End;
  End;

  Function Scale(V, Bits : LongInt) : LongInt;
  Begin
    If Bits <= 0 Then Scale := 0
    Else If Bits >= 8 Then Scale := (V Shr (Bits - 8)) And 255
    Else Scale := (V * 255) Div ((1 Shl Bits) - 1);
  End;

  { pel (X, Y) de la ligne Y (0 : bas) dans l'image Pix (OutBpp) }
  Procedure SetPel(X, Y, V : LongInt);
  Var A : LongInt;
  Begin
    If (X < 0) Or (X >= W) Or (Y < 0) Or (Y >= H) Then Exit;
    A := Y * Stride;
    Case OutBpp Of
      4 :
        If (X And 1) = 0 Then
          Pix^[A + X Shr 1] := (Pix^[A + X Shr 1] And $0F) Or ((V And 15) Shl 4)
        Else
          Pix^[A + X Shr 1] := (Pix^[A + X Shr 1] And $F0) Or (V And 15);
      8 : Pix^[A + X] := V And 255;
    End;
  End;

Begin
  If Not O2LoadRes(FName, P, Size) Then Exit;
  Sig := 0;
  If Size >= 2 Then Sig := PW(P, 0);
  { formats d'OS/2 : tels quels }
  If (Sig = $4142) Or (Sig = $4943) Or (Sig = $4349) Or (Sig = $5450) Or (Sig = $5043) Then
  Begin
    O2EmitBytes(O2RT_BITMAP, Id, Fl, P, Size);
    FreeMem(P, Size + 16);
    Exit;
  End;
  If (Sig <> $4D42) Or (Size < 26) Then
  Begin
    Warning('BITMAP ' + FName + ' : format inconnu (ecrit tel quel)');
    O2EmitBytes(O2RT_BITMAP, Id, Fl, P, Size);
    FreeMem(P, Size + 16);
    Exit;
  End;
  HSz := PL(P, 14);
  If Not ((HSz = 40) Or (HSz = 52) Or (HSz = 56) Or (HSz = 108) Or (HSz = 124)) Then
  Begin
    { BITMAPINFOHEADER d'OS/2 (12 octets) ou BITMAPINFOHEADER2 }
    If Opts.Verbose Then
      WriteLn('  BITMAP ', FName, ' : format d''OS/2 (en-tete de ', HSz, ' octets)');
    O2EmitBytes(O2RT_BITMAP, Id, Fl, P, Size);
    FreeMem(P, Size + 16);
    Exit;
  End;
  { BMP de Windows }
  Off := PL(P, 10);
  W := PL(P, 18);
  H := PL(P, 22);
  Bpp := PW(P, 28);
  Cmp := PL(P, 30);
  NCol := PL(P, 46);
  TopDown := H < 0;
  If TopDown Then H := -H;
  If (W <= 0) Or (H <= 0) Or (W > 65535) Or (H > 65535) Then
  Begin
    Error('BITMAP ' + FName + ' : dimensions non acceptees par OS/2 (' +
          IntToStr(W) + ' x ' + IntToStr(H) + ')');
    FreeMem(P, Size + 16);
    Exit;
  End;
  If Not ((Bpp = 1) Or (Bpp = 4) Or (Bpp = 8) Or (Bpp = 16) Or (Bpp = 24) Or (Bpp = 32)) Or
     Not ((Cmp = 0) Or ((Cmp = 1) And (Bpp = 8)) Or ((Cmp = 2) And (Bpp = 4)) Or
          ((Cmp = 3) And ((Bpp = 16) Or (Bpp = 32)))) Then
  Begin
    Error('BITMAP ' + FName + ' : ' + IntToStr(Bpp) + ' bits par pel, compression ' +
          IntToStr(Cmp) + ' : non pris en charge');
    FreeMem(P, Size + 16);
    Exit;
  End;
  If Bpp <= 8 Then OutBpp := Bpp Else OutBpp := 24;
  If (Bpp <= 8) And ((NCol <= 0) Or (NCol > (1 Shl Bpp))) Then NCol := 1 Shl Bpp;
  If Bpp > 8 Then NCol := 0;
  PalOfs := 14 + HSz;
  If Cmp = 3 Then
  Begin
    If HSz = 40 Then
    Begin
      RMask := PL(P, PalOfs); GMask := PL(P, PalOfs + 4); BMask := PL(P, PalOfs + 8);
    End
    Else
    Begin
      RMask := PL(P, 54); GMask := PL(P, 58); BMask := PL(P, 62);
    End;
  End
  Else If Bpp = 16 Then
  Begin
    RMask := $7C00; GMask := $03E0; BMask := $001F;
  End
  Else
  Begin
    RMask := $FF0000; GMask := $00FF00; BMask := $0000FF;
  End;
  MaskInfo(RMask, RSh, RBits);
  MaskInfo(GMask, GSh, GBits);
  MaskInfo(BMask, BSh, BBits);
  SrcStride := ((W * Bpp + 31) Div 32) * 4;
  Stride := ((W * OutBpp + 31) Div 32) * 4;
  GetMem(Pix, Stride * H + 16);
  FillChar(Pix^, Stride * H + 16, 0);
  If Cmp = 0 Then
  Begin
    If Off + SrcStride * H > Size Then
      Warning('BITMAP ' + FName + ' : fichier tronque');
    For Y := 0 To H - 1 Do
    Begin
      If TopDown Then Yo := H - 1 - Y Else Yo := Y;
      I := Off + Y * SrcStride;
      If Bpp <= 8 Then
      Begin
        For X := 0 To SrcStride - 1 Do
          If (X < Stride) And (I + X < Size) Then Pix^[Yo * Stride + X] := P^[I + X];
      End
      Else
        For X := 0 To W - 1 Do
        Begin
          If Bpp = 24 Then
          Begin
            If I + X * 3 + 2 < Size Then
            Begin
              Pix^[Yo * Stride + X * 3] := P^[I + X * 3];
              Pix^[Yo * Stride + X * 3 + 1] := P^[I + X * 3 + 1];
              Pix^[Yo * Stride + X * 3 + 2] := P^[I + X * 3 + 2];
            End;
          End
          Else
          Begin
            If Bpp = 16 Then V := PW(P, I + X * 2) Else V := PL(P, I + X * 4);
            R := Scale((V Shr RSh) And ((1 Shl RBits) - 1), RBits);
            G := Scale((V Shr GSh) And ((1 Shl GBits) - 1), GBits);
            B := Scale((V Shr BSh) And ((1 Shl BBits) - 1), BBits);
            Pix^[Yo * Stride + X * 3] := B;
            Pix^[Yo * Stride + X * 3 + 1] := G;
            Pix^[Yo * Stride + X * 3 + 2] := R;
          End;
        End;
    End;
  End
  Else
  Begin
    { RLE8 / RLE4 : lignes de bas en haut }
    I := Off;
    X := 0;
    Y := 0;
    While I + 1 < Size Do
    Begin
      Cnt := P^[I];
      V := P^[I + 1];
      I := I + 2;
      If Cnt > 0 Then
      Begin
        For Px := 0 To Cnt - 1 Do
        Begin
          If Cmp = 1 Then SetPel(X, Y, V)
          Else If (Px And 1) = 0 Then SetPel(X, Y, V Shr 4)
          Else SetPel(X, Y, V And 15);
          Inc(X);
        End;
      End
      Else If V = 0 Then
      Begin
        X := 0;
        Inc(Y);
      End
      Else If V = 1 Then
        Break
      Else If V = 2 Then
      Begin
        If I + 1 < Size Then
        Begin
          X := X + P^[I];
          Y := Y + P^[I + 1];
        End;
        I := I + 2;
      End
      Else
      Begin
        { suite de V pels litteraux (mots alignes) }
        C2 := 0;
        For Px := 0 To V - 1 Do
        Begin
          If Cmp = 1 Then
          Begin
            If I + Px < Size Then SetPel(X, Y, P^[I + Px]);
            C2 := Px + 1;
          End
          Else
          Begin
            If I + Px Shr 1 < Size Then
            Begin
              If (Px And 1) = 0 Then SetPel(X, Y, P^[I + Px Shr 1] Shr 4)
              Else SetPel(X, Y, P^[I + Px Shr 1] And 15);
            End;
            C2 := (Px + 2) Shr 1;
          End;
          Inc(X);
        End;
        I := I + ((C2 + 1) And Not 1);
      End;
    End;
  End;
  { bitmap d'OS/2 1.x }
  QSize := 26 + NCol * 3 + Stride * H;
  GetMem(Q, QSize + 16);
  FillChar(Q^, QSize + 16, 0);
  SetW(Q, 0, $4D42);
  SetL(Q, 2, 26);
  SetW(Q, 6, 0);
  SetW(Q, 8, 0);
  SetL(Q, 10, 26 + NCol * 3);
  SetL(Q, 14, 12);
  SetW(Q, 18, W);
  SetW(Q, 20, H);
  SetW(Q, 22, 1);
  SetW(Q, 24, OutBpp);
  For I := 0 To NCol - 1 Do
    If PalOfs + I * 4 + 2 < Size Then
    Begin
      Q^[26 + I * 3] := P^[PalOfs + I * 4];
      Q^[26 + I * 3 + 1] := P^[PalOfs + I * 4 + 1];
      Q^[26 + I * 3 + 2] := P^[PalOfs + I * 4 + 2];
    End;
  Move(Pix^, Q^[26 + NCol * 3], Stride * H);
  O2EmitBytes(O2RT_BITMAP, Id, Fl, Q, QSize);
  WriteLn('  BITMAP ', Id, ' : BMP de Windows (', W, ' x ', H, ', ', Bpp,
            ' bits) converti au format d''OS/2 1.x (', OutBpp, ' bits, ', QSize, ' octets)');
  FreeMem(Q, QSize + 16);
  FreeMem(Pix, Stride * H + 16);
  FreeMem(P, Size + 16);
End;

{ ----- FONT ----- }
{ retient les mesures d'une police pour le FONTDIR }
Procedure O2KeepMetrics(Id : Word; P : PBigBytes; Ofs, Len : LongInt);
Var I : Integer;
Begin
  If O2FontCnt >= O2_MAXFONTS Then
  Begin
    Warning('Trop de polices : le FONTDIR n''en garde que ' + IntToStr(O2_MAXFONTS));
    Exit;
  End;
  If Len > 256 Then Len := 256;
  Inc(O2FontCnt);
  O2FontId[O2FontCnt] := Id;
  O2FontMetSz[O2FontCnt] := Len;
  For I := 0 To Len - 1 Do O2FontMet[O2FontCnt][I] := P^[Ofs + I];
End;

Procedure O2EmitFont(Id, Fl : Word; Const FName : TString);
Var
  P, Q                  : PBigBytes;
  Size, QSize           : LongInt;
  Ver, First, Last, NCh : LongInt;
  PixW, PixH, Ascent    : LongInt;
  IntLead, ExtLead      : LongInt;
  CharTab, EntSz, I, K  : LongInt;
  Wd, GOfs, GLen, MaxW  : LongInt;
  SumW, Img, Pos0, MetO : LongInt;
  DefO, CharO           : LongInt;
  Face                  : TString;
  Fixed                 : Boolean;
  Weight, Sel           : LongInt;

  Procedure PutZ32(O : LongInt; Const S : TString);
  Var J : Integer;
  Begin
    For J := 1 To Length(S) Do
      If J <= 31 Then Q^[O + J - 1] := Ord(S[J]);
  End;

Begin
  If Not O2LoadRes(FName, P, Size) Then Exit;
  { police d'OS/2 : telle quelle }
  If (Size >= 32) And (PL(P, 0) = LongInt($FFFFFFFE)) Then
  Begin
    O2EmitBytes(O2RT_FONT, Id, Fl, P, Size);
    MetO := PL(P, 4);
    If (MetO > 0) And (MetO + 8 < Size) And (PL(P, MetO) = 1) Then
      O2KeepMetrics(Id, P, MetO, PL(P, MetO + 4))
    Else
      Warning('FONT ' + FName + ' : mesures (FOCAMETRICS) introuvables');
    FreeMem(P, Size + 16);
    Exit;
  End;
  Ver := PW(P, 0);
  If (Size < 118) Or ((Ver <> $0200) And (Ver <> $0300)) Then
  Begin
    Error('FONT ' + FName + ' : ni police d''OS/2, ni police .FNT de Windows (2.0 ou 3.0)');
    FreeMem(P, Size + 16);
    Exit;
  End;
  If (PW(P, 66) And 1) <> 0 Then
  Begin
    Error('FONT ' + FName + ' : police vectorielle de Windows non prise en charge');
    FreeMem(P, Size + 16);
    Exit;
  End;
  PixW := PW(P, 86);
  PixH := PW(P, 88);
  Ascent := PW(P, 74);
  IntLead := PW(P, 76);
  ExtLead := PW(P, 78);
  First := P^[95];
  Last := P^[96];
  Fixed := PixW <> 0;
  If Last < First Then Last := First;
  NCh := Last - First + 1;
  If Ver = $0200 Then
  Begin
    CharTab := 118;
    EntSz := 4;
  End
  Else
  Begin
    CharTab := 148;
    EntSz := 6;
  End;
  If CharTab + NCh * EntSz > Size Then
  Begin
    Error('FONT ' + FName + ' : table des caracteres tronquee');
    FreeMem(P, Size + 16);
    Exit;
  End;
  Face := '';
  K := PL(P, 105);
  If (K > 0) And (K < Size) Then
    While (K < Size) And (P^[K] <> 0) And (Length(Face) < 31) Do
    Begin
      Face := Face + Chr(P^[K]);
      Inc(K);
    End;
  If Face = '' Then Face := 'Police ' + IntToStr(Id);
  { taille : en-tetes, table, images }
  MaxW := 0;
  SumW := 0;
  Img := 0;
  For I := 0 To NCh - 1 Do
  Begin
    Wd := PW(P, CharTab + I * EntSz);
    If Wd > MaxW Then MaxW := Wd;
    SumW := SumW + Wd;
    Img := Img + ((Wd + 7) Div 8) * PixH;
  End;
  Pos0 := 20 + 168 + 28;
  QSize := Pos0 + NCh * 6 + Img + 8;
  GetMem(Q, QSize + 16);
  FillChar(Q^, QSize + 16, 0);
  { signature }
  SetL(Q, 0, LongInt($FFFFFFFE));
  SetL(Q, 4, 20);
  PutZ32(8, 'OS/2 FONT');
  { FOCAMETRICS }
  MetO := 20;
  SetL(Q, MetO, 1);
  SetL(Q, MetO + 4, 168);
  PutZ32(MetO + 8, Face);
  PutZ32(MetO + 40, Face);
  K := MetO + 72;
  SetW(Q, K, 0);                                { usRegistryId }
  SetW(Q, K + 2, 850);                          { usCodePage }
  SetW(Q, K + 4, PixH - IntLead);               { yEmHeight }
  SetW(Q, K + 6, ((Ascent - IntLead) * 2) Div 3); { yXHeight }
  SetW(Q, K + 8, Ascent);                       { yMaxAscender }
  SetW(Q, K + 10, PixH - Ascent);               { yMaxDescender }
  SetW(Q, K + 12, Ascent - IntLead);            { yLowerCaseAscent }
  SetW(Q, K + 14, PixH - Ascent);               { yLowerCaseDescent }
  SetW(Q, K + 16, IntLead);                     { yInternalLeading }
  SetW(Q, K + 18, ExtLead);                     { yExternalLeading }
  If NCh > 0 Then SetW(Q, K + 20, SumW Div NCh); { xAveCharWidth }
  SetW(Q, K + 22, MaxW);                        { xMaxCharInc }
  SetW(Q, K + 24, MaxW);                        { xEmInc }
  SetW(Q, K + 26, PixH + ExtLead);              { yMaxBaselineExt }
  { sCharSlope, sInlineDir, sCharRot : 0 }
  Weight := PW(P, 83) Div 100;
  If Weight < 1 Then Weight := 5;
  If Weight > 9 Then Weight := 9;
  SetW(Q, K + 34, Weight);                      { usWeightClass }
  SetW(Q, K + 36, 5);                           { usWidthClass }
  SetW(Q, K + 38, PW(P, 72));                   { xDeviceRes }
  SetW(Q, K + 40, PW(P, 70));                   { yDeviceRes }
  SetW(Q, K + 42, First);                       { usFirstChar }
  SetW(Q, K + 44, Last - First);                { usLastChar (relatif) }
  DefO := P^[97];
  If DefO > Last - First Then DefO := 0;
  SetW(Q, K + 46, DefO);                        { usDefaultChar (relatif) }
  CharO := P^[98];
  If CharO > Last - First Then CharO := 0;
  SetW(Q, K + 48, CharO);                       { usBreakChar (relatif) }
  SetW(Q, K + 50, PW(P, 68) * 10);              { usNominalPointSize }
  SetW(Q, K + 52, PW(P, 68) * 10);
  SetW(Q, K + 54, PW(P, 68) * 10);
  If Fixed Then SetW(Q, K + 56, 1);             { fsTypeFlags : FM_TYPE_FIXED }
  SetW(Q, K + 58, 0);                           { fsDefn : bitmap }
  Sel := 0;
  If P^[80] <> 0 Then Sel := Sel Or 1;
  If P^[81] <> 0 Then Sel := Sel Or 2;
  If P^[82] <> 0 Then Sel := Sel Or $10;
  If Weight >= 7 Then Sel := Sel Or $20;
  SetW(Q, K + 60, Sel);                         { fsSelectionFlags }
  SetW(Q, K + 62, 0);                           { fsCapabilities }
  SetW(Q, K + 64, MaxW Div 2);                  { indices et exposants }
  SetW(Q, K + 66, PixH Div 2);
  SetW(Q, K + 68, 0);
  SetW(Q, K + 70, PixH Div 5);
  SetW(Q, K + 72, MaxW Div 2);
  SetW(Q, K + 74, PixH Div 2);
  SetW(Q, K + 76, 0);
  SetW(Q, K + 78, PixH Div 3);
  SetW(Q, K + 80, 1);                           { yUnderscoreSize }
  SetW(Q, K + 82, 1);                           { yUnderscorePosition }
  SetW(Q, K + 84, 1);                           { yStrikeoutSize }
  SetW(Q, K + 86, (Ascent - IntLead) Div 3);    { yStrikeoutPosition }
  { usKerningPairs, sFamilyClass, pszDeviceNameOffset : 0 }
  { FONTDEFINITIONHEADER }
  K := 20 + 168;
  SetL(Q, K, 2);
  SetL(Q, K + 4, 28);
  If Fixed Then SetW(Q, K + 8, $47) Else SetW(Q, K + 8, $42);
  SetW(Q, K + 10, $81);
  SetW(Q, K + 12, 6);
  If Fixed Then SetW(Q, K + 14, PixW) Else SetW(Q, K + 14, MaxW);
  SetW(Q, K + 16, PixH);
  If Fixed Then SetW(Q, K + 18, PixW) Else SetW(Q, K + 18, 0);
  SetW(Q, K + 26, Ascent);
  { caracteres et images }
  Img := Pos0 + NCh * 6;
  For I := 0 To NCh - 1 Do
  Begin
    Wd := PW(P, CharTab + I * EntSz);
    If EntSz = 4 Then GOfs := PW(P, CharTab + I * EntSz + 2)
    Else GOfs := PL(P, CharTab + I * EntSz + 2);
    GLen := ((Wd + 7) Div 8) * PixH;
    SetL(Q, Pos0 + I * 6, Img);
    SetW(Q, Pos0 + I * 6 + 4, Wd);
    For K := 0 To GLen - 1 Do
      If GOfs + K < Size Then Q^[Img + K] := P^[GOfs + K];
    Img := Img + GLen;
  End;
  SetL(Q, Img, LongInt($FFFFFFFF));
  SetL(Q, Img + 4, 8);
  O2EmitBytes(O2RT_FONT, Id, Fl, Q, QSize);
  O2KeepMetrics(Id, Q, 20, 168);
  WriteLn('  FONT ', Id, ' : police de Windows "', Face, '" (', PixH, ' pels, ',
          First, '..', Last, ') convertie au format d''OS/2 (', QSize, ' octets)');
  FreeMem(Q, QSize + 16);
  FreeMem(P, Size + 16);
End;

{ repertoire des polices (a la fin de la compilation) }
Procedure O2WriteFontDir;
Var
  I, J, MSz : Integer;
Begin
  If O2FontCnt = 0 Then Exit;
  MSz := 0;
  For I := 1 To O2FontCnt Do
    If O2FontMetSz[I] > MSz Then MSz := O2FontMetSz[I];
  O2Len := 0;
  O2PutW(6);
  O2PutW(O2FontCnt);
  O2PutW(MSz);
  For I := 1 To O2FontCnt Do
  Begin
    O2PutW(O2FontId[I]);
    For J := 0 To MSz - 1 Do
      If J < O2FontMetSz[I] Then O2PutB(O2FontMet[I][J]) Else O2PutB(0);
  End;
  O2Emit(O2RT_FONTDIR, 1, O2MF_MDP);
End;

{ ----- ASSOCTABLE ----- }
Procedure O2AssocTable;
Var
  Id, Fl, Cp, N, Fla : Word;
  CountOfs, I        : LongInt;
  Nm, Filt, Ico      : TString;
  P                  : PBigBytes;
  Size               : LongInt;
Begin
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  If Cp = 0 Then ;
  O2ExpectBegin;
  O2Len := 0;
  CountOfs := O2Len;
  O2PutW(0);
  N := 0;
  While Not O2IsEnd Do
  Begin
    If O2Tok.Kind <> TK_STRING Then
    Begin
      O2Expect('le nom de l''association (chaine)');
      O2Advance;
      Continue;
    End;
    Nm := O2String;
    O2Comma;
    Filt := '';
    If O2Tok.Kind = TK_STRING Then Filt := O2String
    Else O2Expect('le filtre des fichiers (chaine)');
    Fla := 0;
    Ico := '';
    If O2Tok.Kind = TK_COMMA Then
    Begin
      O2Advance;
      If O2StartsExpr And Not O2Nl Then Fla := Word(O2Expr);
      If (O2Tok.Kind = TK_COMMA) And Not O2Nl Then
      Begin
        O2Advance;
        If Not O2Nl Then Ico := O2FileName;
      End
      Else If (O2Tok.Kind = TK_STRING) And Not O2Nl Then
        Ico := O2FileName;
    End;
    O2PutZ(Nm);
    O2PutZ(Filt);
    O2PutW(Fla);
    If Ico <> '' Then
    Begin
      If O2LoadRes(Ico, P, Size) Then
      Begin
        If Size > 32000 Then
        Begin
          Error('ASSOCTABLE : icone trop grande : ' + Ico);
          O2PutW(0);
        End
        Else
        Begin
          O2PutW(Size);
          For I := 0 To Size - 1 Do O2PutB(P^[I]);
        End;
        FreeMem(P, Size + 16);
      End
      Else
        O2PutW(0);
    End
    Else
      O2PutW(0);
    Inc(N);
  End;
  O2ExpectEnd;
  O2PatchW(CountOfs, N);
  O2Emit(O2RT_ASSOCTABLE, Id, Fl);
End;

{ ----- ICON, POINTER, BITMAP, FONT, DEFAULTICON ----- }
Procedure O2SingleLine(Const Kw : TString);
Var
  Id, Fl, Def : Word;
  FName       : TString;
  CpTxt       : TString;
Begin
  If Kw = 'DEFAULTICON' Then Id := 999 Else Id := O2ResIdent;
  If Kw = 'BITMAP' Then Def := O2MF_MP Else Def := O2MF_MDP;
  Fl := O2MemOptions(Def);
  { page de codes facultative (ignoree pour les ressources binaires) }
  CpTxt := '';
  If (O2Tok.Kind = TK_NUMBER) And (Not O2Nl) Then
  Begin
    CpTxt := O2Tok.Value;
    O2Advance;
    If (O2Tok.Kind = TK_STRING) And (Not O2Nl) Then CpTxt := '';
  End;
  If CpTxt <> '' Then
  Begin
    { le nombre commencait le nom du fichier (1.ICO) }
    If O2Nl Then FName := CpTxt
    Else FName := CpTxt + O2FileName;
  End
  Else
    FName := O2FileName;
  If (Kw = 'ICON') Or (Kw = 'POINTER') Or (Kw = 'DEFAULTICON') Then
  Begin
    O2EmitFile(O2RT_POINTER, Id, Fl, FName);
    If O2FirstIcon And ((Id = 1) Or (Id = 999)) Then
    Begin
      O2FirstIcon := False;
      O2EmitFile(O2RT_DEFAULTICON, O2RT_DEFAULTICON, O2MF_MDP, FName);
    End;
  End
  Else If Kw = 'BITMAP' Then
    O2EmitBitmap(Id, Fl, FName)
  Else
    O2EmitFont(Id, Fl, FName);
End;

{ ----- MENU ----- }
Procedure O2MenuItems(Cp : Word);
Var
  Start, CountOfs : LongInt;
  Count           : Word;
  Kw, Txt         : TString;
  St, At, Id      : Word;
  Sub             : Boolean;
Begin
  Start := O2Len;
  O2PutL(0);
  O2PutW(Cp);
  O2PutW(4);
  CountOfs := O2Len;
  O2PutW(0);
  Count := 0;
  O2ExpectBegin;
  While Not O2IsEnd Do
  Begin
    Kw := O2Up;
    If (Kw = 'MENUITEM') Or (Kw = 'SUBMENU') Then
    Begin
      Sub := Kw = 'SUBMENU';
      O2Advance;
      If (Not Sub) And O2IsWord('SEPARATOR') Then
      Begin
        O2Advance;
        St := $0004; At := $4000; Id := $FFFF; Txt := '';
      End
      Else
      Begin
        Txt := O2String;
        If O2Tok.Kind = TK_COMMA Then O2Advance Else O2Expect('","');
        Id := Word(O2Expr);
        If Sub Then St := $0010 Or $0001 Else St := $0001;
        At := 0;
        If O2Tok.Kind = TK_COMMA Then
        Begin
          O2Advance;
          If O2Tok.Kind <> TK_COMMA Then
          Begin
            St := Word(O2Expr);
            If Sub Then St := St Or $0010;
          End;
          If O2Tok.Kind = TK_COMMA Then
          Begin
            O2Advance;
            At := Word(O2Expr);
          End;
        End;
      End;
      O2PutW(St);
      O2PutW(At);
      O2PutW(Id);
      If (St And $0004) = 0 Then O2PutZ(Txt);
      Inc(Count);
      If (St And $0010) <> 0 Then
      Begin
        If O2IsBegin Then O2MenuItems(Cp)
        Else
        Begin
          { sous-menu sans bloc : en-tete vide }
          O2PutL(10); O2PutW(Cp); O2PutW(4); O2PutW(0);
        End;
      End;
    End
    Else
    Begin
      O2Expect('MENUITEM, SUBMENU ou END');
      O2Advance;
    End;
  End;
  O2ExpectEnd;
  O2PatchL(Start, O2Len - Start);
  O2PatchW(CountOfs, Count);
End;

Procedure O2Menu;
Var Id, Fl, Cp : Word;
Begin
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  O2Len := 0;
  O2MenuItems(Cp);
  O2Emit(O2RT_MENU, Id, Fl);
End;

{ ----- STRINGTABLE, MESSAGETABLE ----- }
Procedure O2StringTable(Kind : Byte);
Var
  Fl, Cp, Id : Word;
  Txt        : TString;
  I          : Integer;
  Dup        : Boolean;
Begin
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  O2ExpectBegin;
  While Not O2IsEnd Do
  Begin
    If Not O2StartsExpr Then
    Begin
      O2Expect('un numero de chaine');
      O2Advance;
    End
    Else
    Begin
    Id := Word(O2Expr);
    O2Comma;
    Txt := O2String;
    Dup := False;
    For I := 1 To StringCount Do
      If (O2StrKind[I] = Kind) And (StringEntries[I].StringId = Id) Then Dup := True;
    If Dup Then
      Error('Chaine ' + IntToStr(Id) + ' deja definie')
    Else If StringCount >= MAX_STRINGS Then
      Error('Trop de chaines')
    Else
    Begin
      Inc(StringCount);
      StringEntries[StringCount].StringId := Id;
      StringEntries[StringCount].Text := Txt;
      StringEntries[StringCount].LangId := 0;
      O2StrKind[StringCount] := Kind;
      O2StrCp[StringCount] := Cp;
      O2StrFl[StringCount] := Fl;
    End;
    End;
  End;
  O2ExpectEnd;
End;

{ ecrit les paquets de 16 chaines (a la fin de la compilation) }
Procedure O2WriteStrings;
Var
  Kind      : Byte;
  B, MaxB   : LongInt;
  I, J, K   : Integer;
  Found     : Boolean;
  Cp, Fl    : Word;
  S         : TString;
Begin
  For Kind := 0 To 1 Do
  Begin
    MaxB := -1;
    For I := 1 To StringCount Do
      If (O2StrKind[I] = Kind) And (StringEntries[I].StringId Div 16 > MaxB) Then
        MaxB := StringEntries[I].StringId Div 16;
    For B := 0 To MaxB Do
    Begin
      Found := False;
      Cp := O2CodePage; Fl := O2MF_MDP;
      For I := 1 To StringCount Do
        If (O2StrKind[I] = Kind) And (StringEntries[I].StringId Div 16 = B) And
           Not Found Then
        Begin
          Found := True;
          Cp := O2StrCp[I];
          Fl := O2StrFl[I];
        End;
      If Found Then
      Begin
      O2Len := 0;
      O2PutW(Cp);
      For J := 0 To 15 Do
      Begin
        K := 0;
        For I := 1 To StringCount Do
          If (O2StrKind[I] = Kind) And (StringEntries[I].StringId = B * 16 + J) Then K := I;
        If K = 0 Then
        Begin
          O2PutB(1);
          O2PutB(0);
        End
        Else
        Begin
          S := StringEntries[K].Text;
          If Length(S) > 254 Then S := Copy(S, 1, 254);
          O2PutB(Length(S) + 1);
          O2PutZ(S);
        End;
      End;
      If Kind = 0 Then O2Emit(O2RT_STRING, Word(B + 1), Fl)
      Else O2Emit(O2RT_MESSAGE, Word(B + 1), Fl);
      End;
    End;
  End;
End;

{ ----- ACCELTABLE ----- }
Procedure O2AccelTable;
Var
  Id, Fl, Cp     : Word;
  CountOfs       : LongInt;
  Count          : Word;
  Key, Cmd, Fs   : Word;
  Opt, F1        : Word;
  S, U           : TString;
  First          : Boolean;
Begin
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MP);
  Cp := O2OptCodePage;
  O2Len := 0;
  CountOfs := 0;
  O2PutW(0);
  O2PutW(Cp);
  Count := 0;
  O2ExpectBegin;
  While Not O2IsEnd Do
  Begin
    Fs := 0;
    Key := 0;
    If O2Tok.Kind = TK_STRING Then
    Begin
      S := O2String;
      If (Length(S) >= 2) And (S[1] = '^') And (UpCase(S[2]) In ['A'..'Z']) Then
      Begin
        Key := Ord(S[2]);
        Fs := $10;
      End
      Else If (Length(S) >= 1) And (S[1] >= ' ') Then
        Key := Ord(S[1])
      Else
        Error('Touche d''acceleration invalide : "' + S + '"');
    End
    Else If O2StartsExpr Then
      Key := Word(O2Expr)
    Else
    Begin
      O2Expect('une touche');
      O2Advance;
      Key := $FFFF;
    End;
    If Key <> $FFFF Then
    Begin
    O2Comma;
    Cmd := Word(O2Expr);
    First := True;
    Opt := 0;
    While True Do
    Begin
      O2Comma;
      U := O2Up;
      If U = 'ALT' Then F1 := $20
      Else If U = 'CHAR' Then F1 := $01
      Else If U = 'CONTROL' Then F1 := $10
      Else If U = 'HELP' Then F1 := $200
      Else If U = 'LONEKEY' Then F1 := $40
      Else If U = 'SCANCODE' Then F1 := $04
      Else If U = 'SHIFT' Then F1 := $08
      Else If U = 'SYSCOMMAND' Then F1 := $100
      Else If U = 'VIRTUALKEY' Then F1 := $02
      Else Break;
      O2Advance;
      If First Then Opt := F1
      Else If F1 = $01 Then Opt := Opt And Not $02
      Else Opt := Opt Or F1;
      First := False;
    End;
    Fs := Fs Or Opt;
    If (Fs And ($02 Or $01)) = 0 Then Fs := Fs Or $01;
    O2PutW(Fs);
    O2PutW(Key);
    O2PutW(Cmd);
    Inc(Count);
    End;
  End;
  O2ExpectEnd;
  O2PatchW(CountOfs, Count);
  O2Emit(O2RT_ACCELTABLE, Id, Fl);
End;

{ ----- donnees brutes (RCDATA, RESOURCE, CTLDATA, PRESPARAMS) ----- }
{ Nul = True : chaines suivies d'un zero ; Long = True : nombres sur
  32 bits (PRESPARAMS) }
Procedure O2RawItems(Nul, Long, AllowL : Boolean; Blocked : Boolean);
Var
  V : LongInt;
  S : TString;
Begin
  While True Do
  Begin
    If Blocked And O2IsEnd Then Break;
    If O2Tok.Kind = TK_COMMA Then
      O2Advance
    Else If O2Tok.Kind = TK_STRING Then
    Begin
      S := O2String;
      If Nul Then O2PutZ(S)
      Else
      Begin
        V := 1;
        While V <= Length(S) Do
        Begin
          O2PutB(Ord(S[V]));
          Inc(V);
        End;
      End;
    End
    Else If O2StartsExpr Then
    Begin
      V := O2Expr;
      If Long Or (AllowL And O2Long) Then O2PutL(V) Else O2PutW(Word(V And $FFFF));
    End
    Else If Blocked Then
    Begin
      O2Expect('une donnee');
      O2Advance;
    End
    Else
      Break;
  End;
End;

Procedure O2RCData;
Var Id, Fl, Cp : Word;
Begin
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  O2Len := 0;
  O2ExpectBegin;
  O2RawItems(True, False, True, True);
  O2ExpectEnd;
  O2Emit(O2RT_RCDATA, Id, Fl);
End;

Procedure O2UserResource;
Var Typ, Id, Fl, Cp : Word;
Begin
  Typ := O2ResIdent;
  O2Comma;
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  If O2IsBegin Then
  Begin
    O2Len := 0;
    O2Advance;
    O2RawItems(False, False, True, True);
    O2ExpectEnd;
    O2Emit(Typ, Id, Fl);
  End
  Else
    O2EmitFile(Typ, Id, Fl, O2FileName);
End;

{ ----- HELPTABLE, HELPSUBTABLE ----- }
Procedure O2HelpTable;
Var Id, A, B, C : Word;
Begin
  Id := O2ResIdent;
  O2Len := 0;
  O2ExpectBegin;
  While Not O2IsEnd Do
  Begin
    If O2IsWord('HELPITEM') Then
    Begin
      O2Advance;
      A := Word(O2Expr); O2Comma;
      B := Word(O2Expr); O2Comma;
      C := Word(O2Expr); O2Comma;
      O2PutW(A); O2PutW(B); O2PutW($FFFF); O2PutW(C);
    End
    Else
    Begin
      O2Expect('HELPITEM');
      O2Advance;
    End;
  End;
  O2ExpectEnd;
  O2PutW(0);
  O2Emit(O2RT_HELPTABLE, Id, O2MF_MDP);
End;

Procedure O2HelpSubTable;
Var
  Id, Size : Word;
  N        : Integer;
  V        : LongInt;
Begin
  Id := O2ResIdent;
  Size := 2;
  If O2IsWord('SUBITEMSIZE') Then
  Begin
    O2Advance;
    Size := Word(O2Expr);
  End;
  O2Len := 0;
  O2PutW(Size);
  O2ExpectBegin;
  While Not O2IsEnd Do
  Begin
    If O2IsWord('HELPSUBITEM') Then
    Begin
      O2Advance;
      N := 0;
      While True Do
      Begin
        O2Comma;
        If Not O2StartsExpr Then Break;
        V := O2Expr;
        If N < Size Then O2PutW(Word(V));
        Inc(N);
      End;
      If N > Size Then Warning('HELPSUBITEM : trop de valeurs');
      While N < Size Do
      Begin
        O2PutW(0);
        Inc(N);
      End;
    End
    Else
    Begin
      O2Expect('HELPSUBITEM');
      O2Advance;
    End;
  End;
  O2ExpectEnd;
  O2PutW(0);
  O2Emit(O2RT_HELPSUBTABLE, Id, O2MF_MDP);
End;

{ ----- DLGTEMPLATE / WINDOWTEMPLATE ----- }
Procedure O2PoolB(B : Byte);
Begin
  If O2PoolLen < O2_POOLSIZE Then
  Begin
    O2Pool[O2PoolLen] := B;
    Inc(O2PoolLen);
  End
  Else If O2PoolLen = O2_POOLSIZE Then
  Begin
    Error('Modele de dialogue trop grand');
    Inc(O2PoolLen);
  End;
End;

Procedure O2PoolStr(Const S : TString; Var Ofs, Len : Integer);
Var I : Integer;
Begin
  Ofs := O2PoolLen;
  Len := Length(S);
  For I := 1 To Length(S) Do O2PoolB(Ord(S[I]));
End;

{ deplace les octets ecrits dans O2Buf depuis Start vers le pool }
Procedure O2BufToPool(Start : LongInt; Var Ofs, Len : Integer);
Var I : LongInt;
Begin
  Ofs := O2PoolLen;
  Len := O2Len - Start;
  For I := Start To O2Len - 1 Do O2PoolB(O2Buf[I]);
  O2Len := Start;
End;

Function O2NewItem(Parent : Integer) : Integer;
Var K : Integer;
Begin
  O2NewItem := 0;
  If O2ItemCount >= O2_MAXITEMS Then
  Begin
    Error('Trop de controles dans le dialogue');
    Exit;
  End;
  Inc(O2ItemCount);
  K := O2ItemCount;
  FillChar(O2Items[K], SizeOf(TO2Item), 0);
  O2Items[K].Parent := Parent;
  O2Items[K].PpOfs := -1;
  O2Items[K].CtlOfs := -1;
  If Parent > 0 Then Inc(O2Items[Parent].Children);
  O2NewItem := K;
End;

{ PRESPARAMS id|"nom", donnees... (apres l'instruction d'un controle) }
Procedure O2PresParams(K : Integer);
Var
  Start, SzOfs, DStart : LongInt;
  Name                 : TString;
  Id                   : LongInt;
  First                : Boolean;
  Ofs, Len             : Integer;
Begin
  First := True;
  Start := O2Len;
  While O2IsWord('PRESPARAMS') Do
  Begin
    O2Advance;
    If First Then O2PutL(0);
    First := False;
    If O2Tok.Kind = TK_STRING Then
    Begin
      Name := O2String;
      O2PutL(0);
      O2PutL(Length(Name) + 1);
      O2PutZ(Name);
      O2PutL(-1);
    End
    Else
    Begin
      Id := O2Expr;
      O2PutL(Id);
    End;
    SzOfs := O2Len;
    O2PutL(0);
    DStart := O2Len;
    O2Comma;
    O2RawItems(True, True, False, False);
    O2PatchL(SzOfs, O2Len - DStart);
  End;
  If Not First Then
  Begin
    O2PatchL(Start, O2Len - Start - 4);
    If (K > 0) And (O2Items[K].PpOfs < 0) Then
    Begin
      O2BufToPool(Start, Ofs, Len);
      O2Items[K].PpOfs := Ofs;
      O2Items[K].PpLen := Len;
    End
    Else
      O2Len := Start;
  End;
End;

{ CTLDATA donnees... (apres un controle et ses enfants) }
Procedure O2CtlData(K : Integer);
Var
  Start    : LongInt;
  Ofs, Len : Integer;
Begin
  If Not O2IsWord('CTLDATA') Then Exit;
  O2Advance;
  Start := O2Len;
  O2RawItems(True, False, False, False);
  If K > 0 Then
  Begin
    O2BufToPool(Start, Ofs, Len);
    O2Items[K].CtlOfs := Ofs;
    O2Items[K].CtlLen := Len;
  End
  Else
    O2Len := Start;
End;

{ x, y, cx, cy (virgules facultatives) }
Procedure O2SizeInfo(K : Integer);
Begin
  O2Comma;
  O2Items[K].X := Integer(O2Expr); O2Comma;
  O2Items[K].Y := Integer(O2Expr); O2Comma;
  O2Items[K].CX := Integer(O2Expr); O2Comma;
  O2Items[K].CY := Integer(O2Expr);
End;

{ style d'un controle combine a son style par defaut }
Function O2MergeStyle(Def : LongInt) : LongInt;
Var V : LongInt;
Begin
  O2MergeStyle := Def;
  O2Comma;
  If O2StartsExpr Then
  Begin
    V := O2Expr;
    O2MergeStyle := (O2Mask And V) Or ((Not O2Mask) And Def);
  End;
End;

{ classe d'un CONTROL / WINDOW : WC_* ou "nom" }
Procedure O2ClassName(K : Integer);
Var S : TString;
Begin
  O2Comma;
  If O2Tok.Kind = TK_STRING Then
  Begin
    S := O2String;
    O2PoolStr(S, O2Items[K].ClsOfs, O2Items[K].ClsLen);
  End
  Else If (O2Tok.Kind = TK_IDENT) And Not O2IsKeyword(UpCaseStr(O2Tok.Value)) Then
  Begin
    { nom de classe ecrit sans guillemets }
    O2PoolStr(O2Tok.Value, O2Items[K].ClsOfs, O2Items[K].ClsLen);
    O2Advance;
  End
  Else
    O2Items[K].ClsOrd := Word(O2Expr And $FFFF);
End;

{ texte d'un CONTROL / WINDOW / ICON : chaine ou numero }
Procedure O2CtlText(K : Integer);
Var S : TString;
Begin
  If O2Tok.Kind = TK_STRING Then
  Begin
    S := O2String;
    O2PoolStr(S, O2Items[K].TxtOfs, O2Items[K].TxtLen);
  End
  Else If O2StartsExpr Then
  Begin
    O2Items[K].TxtNum := True;
    O2Items[K].TxtOfs := Integer(Word(O2Expr));
  End
  Else
    O2Expect('un texte ou un numero');
End;

Procedure O2DlgStatements(Parent : Integer); Forward;

{ une instruction de controle ; rend False si le jeton n'en est pas une }
Function O2DlgStatement(Parent : Integer) : Boolean;
Var
  Kw   : TString;
  K    : Integer;
  Cls  : Word;
  Def  : LongInt;
  S    : TString;
  V    : LongInt;
Begin
  O2DlgStatement := True;
  Kw := O2Up;
  Cls := 0; Def := 0;
  If Kw = 'AUTOCHECKBOX' Then Begin Cls := 3; Def := LongInt($80020002); End
  Else If Kw = 'AUTORADIOBUTTON' Then Begin Cls := 3; Def := LongInt($80000004); End
  Else If Kw = 'CHECKBOX' Then Begin Cls := 3; Def := LongInt($80020001); End
  Else If Kw = 'COMBOBOX' Then Begin Cls := 2; Def := LongInt($80020001); End
  Else If Kw = 'CONTAINER' Then Begin Cls := $25; Def := LongInt($80020000); End
  Else If Kw = 'CTEXT' Then Begin Cls := 5; Def := LongInt($80010101); End
  Else If Kw = 'DEFPUSHBUTTON' Then Begin Cls := 3; Def := LongInt($80020400); End
  Else If (Kw = 'EDITTEXT') Or (Kw = 'ENTRYFIELD') Then Begin Cls := 6; Def := LongInt($80020004); End
  Else If Kw = 'GROUPBOX' Then Begin Cls := 5; Def := LongInt($80010002); End
  Else If Kw = 'ICON' Then Begin Cls := 5; Def := LongInt($80000003); End
  Else If Kw = 'LISTBOX' Then Begin Cls := 7; Def := LongInt($80020000); End
  Else If Kw = 'LTEXT' Then Begin Cls := 5; Def := LongInt($80010001); End
  Else If Kw = 'MLE' Then Begin Cls := $0A; Def := LongInt($80020002); End
  Else If Kw = 'NOTEBOOK' Then Begin Cls := $28; Def := LongInt($80020000); End
  Else If Kw = 'PUSHBUTTON' Then Begin Cls := 3; Def := LongInt($80020000); End
  Else If Kw = 'RADIOBUTTON' Then Begin Cls := 3; Def := LongInt($80000003); End
  Else If Kw = 'RTEXT' Then Begin Cls := 5; Def := LongInt($80010201); End
  Else If Kw = 'SLIDER' Then Begin Cls := $26; Def := LongInt($80020000); End
  Else If Kw = 'SPINBUTTON' Then Begin Cls := $20; Def := LongInt($80020000); End
  Else If Kw = 'VALUESET' Then Begin Cls := $27; Def := LongInt($80020000); End;

  If Cls <> 0 Then
  Begin
    O2Advance;
    K := O2NewItem(Parent);
    If K = 0 Then Exit;
    O2Items[K].ClsOrd := Cls;
    If Kw = 'ICON' Then
      O2CtlText(K)
    Else If (Kw = 'LISTBOX') Or (Kw = 'CONTAINER') Or (Kw = 'NOTEBOOK') Or
            (Kw = 'SLIDER') Or (Kw = 'SPINBUTTON') Or (Kw = 'VALUESET') Then
      { pas de texte }
    Else
    Begin
      S := O2String;
      O2PoolStr(S, O2Items[K].TxtOfs, O2Items[K].TxtLen);
    End;
    O2Comma;
    O2Items[K].Id := Word(O2Expr);
    O2SizeInfo(K);
    O2Items[K].Style := O2MergeStyle(Def);
    O2PresParams(K);
    O2CtlData(K);
    Exit;
  End;

  If Kw = 'CONTROL' Then
  Begin
    O2Advance;
    K := O2NewItem(Parent);
    If K = 0 Then Exit;
    O2CtlText(K);
    O2Comma;
    O2Items[K].Id := Word(O2Expr);
    O2SizeInfo(K);
    O2ClassName(K);
    O2Comma;
    If O2StartsExpr Then O2Items[K].Style := O2Expr;
    O2PresParams(K);
    If O2IsBegin Then O2DlgStatements(K);
    O2CtlData(K);
    Exit;
  End;

  If Kw = 'WINDOW' Then
  Begin
    O2Advance;
    K := O2NewItem(Parent);
    If K = 0 Then Exit;
    O2Items[K].Frame := True;
    O2CtlText(K);
    O2Comma;
    O2Items[K].Id := Word(O2Expr);
    O2SizeInfo(K);
    O2ClassName(K);
    O2Comma;
    If O2StartsExpr Then O2Items[K].Style := O2Expr;
    O2Comma;
    If O2StartsExpr Then O2Items[K].Fcf := O2Expr;
    O2PresParams(K);
    If O2IsBegin Then O2DlgStatements(K);
    O2CtlData(K);
    Exit;
  End;

  If (Kw = 'DIALOG') Or (Kw = 'FRAME') Then
  Begin
    O2Advance;
    K := O2NewItem(Parent);
    If K = 0 Then Exit;
    O2Items[K].Frame := True;
    O2Items[K].ClsOrd := 1;
    S := O2String;
    O2PoolStr(S, O2Items[K].TxtOfs, O2Items[K].TxtLen);
    O2Comma;
    O2Items[K].Id := Word(O2Expr);
    O2SizeInfo(K);
    If Kw = 'FRAME' Then Def := LongInt($80000000)
    Else Def := $10000000 Or $04000000 Or $80;
    O2Items[K].Style := Def;
    If O2Tok.Kind = TK_COMMA Then
    Begin
      O2Advance;
      If O2StartsExpr Then
      Begin
        V := O2Expr;
        O2Items[K].Style := (O2Mask And V) Or ((Not O2Mask) And Def);
      End;
      If O2Tok.Kind = TK_COMMA Then
      Begin
        O2Advance;
        If O2StartsExpr Then O2Items[K].Fcf := O2Expr;
      End;
    End;
    { le RC d'IBM retire FS_DLGBORDER quand FCF_SIZEBORDER est demande }
    If (O2Items[K].Fcf And $08) <> 0 Then
      O2Items[K].Style := O2Items[K].Style And Not $80;
    O2PresParams(K);
    If O2IsBegin Then O2DlgStatements(K);
    O2CtlData(K);
    Exit;
  End;

  O2DlgStatement := False;
End;

{ BEGIN instructions END }
Procedure O2DlgStatements(Parent : Integer);
Begin
  O2ExpectBegin;
  While Not O2IsEnd Do
    If Not O2DlgStatement(Parent) Then
    Begin
      O2Expect('une instruction de dialogue (DIALOG, PUSHBUTTON, ...)');
      O2Advance;
    End;
  O2ExpectEnd;
End;

{ assemble le modele de dialogue dans O2Buf }
Procedure O2BuildDialog(Cp : Word);
Var
  K, I          : Integer;
  Base          : LongInt;
  ItemOfs       : LongInt;
Begin
  O2Len := 0;
  O2PutW(0);          { cbTemplate (corrige a la fin) }
  O2PutW(0);          { type }
  O2PutW(Cp);
  O2PutW(14);         { offadlgti }
  O2PutW(1);          { fsTemplateStatus }
  O2PutW($FFFF);      { iItemFocus }
  O2PutW(0);          { coffPresParams }
  Base := O2Len;
  { les DLGTITEM }
  For K := 1 To O2ItemCount Do
    For I := 1 To 30 Do O2PutB(0);
  { les donnees, dans le meme ordre }
  For K := 1 To O2ItemCount Do
  Begin
    ItemOfs := Base + (K - 1) * 30;
    With O2Items[K] Do
    Begin
      O2PatchW(ItemOfs + 0, 0);
      O2PatchW(ItemOfs + 2, Children);
      If ClsLen > 0 Then
      Begin
        O2PatchW(ItemOfs + 4, ClsLen);
        O2PatchW(ItemOfs + 6, O2Len);
        For I := 0 To ClsLen - 1 Do O2PutB(O2Pool[ClsOfs + I]);
        O2PutB(0);
      End
      Else
      Begin
        O2PatchW(ItemOfs + 4, 0);
        O2PatchW(ItemOfs + 6, ClsOrd);
      End;
      O2PatchW(ItemOfs + 10, O2Len);
      If TxtNum Then
      Begin
        O2PatchW(ItemOfs + 8, 3);
        O2PutB($FF);
        O2PutW(Word(TxtOfs));
      End
      Else
      Begin
        O2PatchW(ItemOfs + 8, TxtLen);
        For I := 0 To TxtLen - 1 Do O2PutB(O2Pool[TxtOfs + I]);
        O2PutB(0);
      End;
      O2PatchL(ItemOfs + 12, Style);
      O2PatchW(ItemOfs + 16, Word(X));
      O2PatchW(ItemOfs + 18, Word(Y));
      O2PatchW(ItemOfs + 20, Word(CX));
      O2PatchW(ItemOfs + 22, Word(CY));
      O2PatchW(ItemOfs + 24, Id);
      O2PatchW(ItemOfs + 26, $FFFF);
      O2PatchW(ItemOfs + 28, $FFFF);
      If Frame Or (CtlOfs >= 0) Then
      Begin
        O2PatchW(ItemOfs + 28, O2Len);
        If Frame Then O2PutL(Fcf);
        If CtlOfs >= 0 Then
          For I := 0 To CtlLen - 1 Do O2PutB(O2Pool[CtlOfs + I]);
      End;
      If PpOfs >= 0 Then
      Begin
        O2PatchW(ItemOfs + 26, O2Len);
        For I := 0 To PpLen - 1 Do O2PutB(O2Pool[PpOfs + I]);
      End;
    End;
  End;
  O2PatchW(0, Word(O2Len));
End;

Procedure O2DlgTemplate;
Var Id, Fl, Cp : Word;
Begin
  Id := O2ResIdent;
  Fl := O2MemOptions(O2MF_MDP);
  Cp := O2OptCodePage;
  O2ItemCount := 0;
  O2PoolLen := 0;
  O2Len := 0;
  O2DlgStatements(0);
  O2BuildDialog(Cp);
  O2Emit(O2RT_DIALOG, Id, Fl);
End;

{ ----- DLGINCLUDE id fichier ----- }
Procedure O2DlgInclude;
Var Id : Word;
Begin
  Id := O2ResIdent;
  O2Len := 0;
  O2PutZ(O2FileName);
  O2Emit(O2RT_DLGINCLUDE, Id, O2MF_MDP);
End;

{ ----- une instruction de premier niveau ----- }
Procedure O2Statement;
Var Kw, FName : TString;
Begin
  Kw := O2Up;
  If (Kw = 'ICON') Or (Kw = 'POINTER') Or (Kw = 'BITMAP') Or (Kw = 'FONT') Or
     (Kw = 'DEFAULTICON') Then
  Begin
    O2Advance;
    O2SingleLine(Kw);
  End
  Else If Kw = 'MENU' Then
  Begin
    O2Advance;
    O2Menu;
  End
  Else If (Kw = 'DLGTEMPLATE') Or (Kw = 'WINDOWTEMPLATE') Then
  Begin
    O2Advance;
    O2DlgTemplate;
  End
  Else If Kw = 'STRINGTABLE' Then
  Begin
    O2Advance;
    O2StringTable(0);
  End
  Else If Kw = 'MESSAGETABLE' Then
  Begin
    O2Advance;
    O2StringTable(1);
  End
  Else If Kw = 'ACCELTABLE' Then
  Begin
    O2Advance;
    O2AccelTable;
  End
  Else If Kw = 'RCDATA' Then
  Begin
    O2Advance;
    O2RCData;
  End
  Else If Kw = 'RESOURCE' Then
  Begin
    O2Advance;
    O2UserResource;
  End
  Else If Kw = 'HELPTABLE' Then
  Begin
    O2Advance;
    O2HelpTable;
  End
  Else If Kw = 'HELPSUBTABLE' Then
  Begin
    O2Advance;
    O2HelpSubTable;
  End
  Else If Kw = 'DLGINCLUDE' Then
  Begin
    O2Advance;
    O2DlgInclude;
  End
  Else If Kw = 'CODEPAGE' Then
  Begin
    O2Advance;
    O2CodePage := Word(O2Expr);
  End
  Else If Kw = 'RCINCLUDE' Then
  Begin
    { le nom du fichier est lu sur la ligne meme, puis le fichier est
      ouvert avant de lire le jeton suivant }
    FName := Trim(LexReadLine);
    If (Length(FName) >= 2) And (FName[1] = '"') Then
    Begin
      Delete(FName, 1, 1);
      If Pos('"', FName) > 0 Then FName := Copy(FName, 1, Pos('"', FName) - 1);
    End;
    If FName <> '' Then PpInclude(FName, False, False)
    Else Error('RCINCLUDE sans nom de fichier');
    O2Advance;
  End
  Else If Kw = 'ASSOCTABLE' Then
  Begin
    { demande 276 : table des associations (RT_FKALONG, 17) }
    O2Advance;
    O2AssocTable;
  End
  Else If (Kw = 'DIALOG') Or (Kw = 'DIALOGEX') Or (Kw = 'POPUP') Or
          (Kw = 'ACCELERATORS') Or (Kw = 'VERSIONINFO') Or (Kw = 'MENUEX') Or
          (Kw = 'LANGUAGE') Or (Kw = 'CURSOR') Or (Kw = 'MANIFEST') Then
  Begin
    Error('Instruction de Windows "' + O2Tok.Value + '" : compiler avec /WIN');
    O2Advance;
    If Kw <> 'LANGUAGE' Then O2SkipBlock;
  End
  Else If O2Tok.Kind = TK_NUMBER Then
  Begin
    { id TYPE ... : forme inversee (ex. 1 ICON fichier) }
    Error('Le numero doit suivre le mot-cle (ex. ICON 1 fichier.ICO)');
    O2Advance;
  End
  Else
  Begin
    Error('Instruction inconnue : "' + O2Tok.Value + '"');
    O2Advance;
  End;
End;

{ ----- compilation d'un .RC d'OS/2 ----- }
Procedure O2ParseFile;
Begin
  O2ResCount := 0;
  O2FirstIcon := True;
  O2FontCnt := 0;
  O2Advance;
  While O2Tok.Kind <> TK_EOF Do
    O2Statement;
  O2WriteStrings;
  O2WriteFontDir;
End;

{ nom d'un type de ressource d'OS/2 }
Function O2TypeName(T : Word) : TString;
Begin
  Case T Of
    1  : O2TypeName := 'POINTER';
    2  : O2TypeName := 'BITMAP';
    3  : O2TypeName := 'MENU';
    4  : O2TypeName := 'DIALOG';
    5  : O2TypeName := 'STRING';
    6  : O2TypeName := 'FONTDIR';
    7  : O2TypeName := 'FONT';
    8  : O2TypeName := 'ACCELTABLE';
    9  : O2TypeName := 'RCDATA';
    10 : O2TypeName := 'MESSAGE';
    11 : O2TypeName := 'DLGINCLUDE';
    12 : O2TypeName := 'VKEYTBL';
    13 : O2TypeName := 'KEYTBL';
    14 : O2TypeName := 'CHARTBL';
    15 : O2TypeName := 'DISPLAYINFO';
    16 : O2TypeName := 'FKASHORT';
    17 : O2TypeName := 'ASSOCTABLE';
    18 : O2TypeName := 'HELPTABLE';
    19 : O2TypeName := 'HELPSUBTABLE';
    22 : O2TypeName := 'DEFAULTICON';
  Else
    O2TypeName := 'TYPE ' + IntToStr(T);
  End;
End;

{ ============================================================
  OS2-ZERO : CHOIX DE LA CIBLE, /DUMP ET LIAISON A UN .EXE
  ============================================================ }

Const
  TARGET_AUTO = 0;
  TARGET_WIN  = 1;
  TARGET_OS2  = 2;

Var
  Target      : Integer;    { TARGET_AUTO, TARGET_WIN, TARGET_OS2 }
  TargetWhy   : TString;    { raison du choix (affichee) }
  BindExe     : TString;    { .EXE ou .DLL a lier (vide : aucun) }
  BindOnly    : Boolean;    { RC fichier.RES prog.EXE }
  DumpFile    : TString;    { /DUMP fichier.RES }
  NoBind      : Boolean;    { -r : ne pas lier }
  CrcTab      : Array[0..255] Of LongInt;
  CrcReady    : Boolean;

{ ----- CRC-32 (polynome EDB88320h) ----- }
Procedure CrcInit;
Var
  I, J : Integer;
  C    : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 1 To 8 Do
      If (C And 1) <> 0 Then C := (C Shr 1) Xor LongInt($EDB88320)
      Else C := C Shr 1;
    CrcTab[I] := C;
  End;
  CrcReady := True;
End;

Function CrcBlock(P : PBigBytes; Ofs, Len : LongInt) : LongInt;
Var
  C, I : LongInt;
Begin
  If Not CrcReady Then CrcInit;
  C := LongInt($FFFFFFFF);
  For I := Ofs To Ofs + Len - 1 Do
    C := CrcTab[(C Xor P^[I]) And $FF] Xor (C Shr 8);
  CrcBlock := Not C;
End;

{ ----- lecture d'un .RES (OS/2, Windows 16 ou 32 bits) ----- }
Const
  MAX_RESLIST = 1024;
  RESFMT_OS2  = 1;
  RESFMT_W16  = 2;
  RESFMT_W32  = 3;

Var
  RlType  : Array[1..MAX_RESLIST] Of Word;
  RlId    : Array[1..MAX_RESLIST] Of Word;
  RlLang  : Array[1..MAX_RESLIST] Of Word;
  RlFlags : Array[1..MAX_RESLIST] Of Word;
  RlOfs   : Array[1..MAX_RESLIST] Of LongInt;
  RlSize  : Array[1..MAX_RESLIST] Of LongInt;
  RlName  : Array[1..MAX_RESLIST] Of String[40];   { nom si non numerique }
  RlCount : Integer;
  RlBad   : TString;    { premiere anomalie (vide : aucune) }

{ format d'apres les premiers octets }
Function ResFormatOf(P : PBigBytes; Size : LongInt) : Integer;
Begin
  If (Size >= 32) And (PL(P, 0) = 0) And (PL(P, 4) = 32) Then ResFormatOf := RESFMT_W32
  Else If (Size >= 12) And (P^[0] = $FF) And (P^[3] = $FF) Then ResFormatOf := RESFMT_OS2
  Else ResFormatOf := RESFMT_W16;
End;

Procedure RlAdd(T, I, L, F : Word; O, S : LongInt; Const N : TString);
Begin
  If RlCount >= MAX_RESLIST Then Exit;
  Inc(RlCount);
  RlType[RlCount] := T;
  RlId[RlCount] := I;
  RlLang[RlCount] := L;
  RlFlags[RlCount] := F;
  RlOfs[RlCount] := O;
  RlSize[RlCount] := S;
  RlName[RlCount] := Copy(N, 1, 40);
End;

{ lit une chaine UTF-16 terminee par 0 (32 bits) }
Function RdUni(P : PBigBytes; Var O : LongInt; Size : LongInt) : TString;
Var
  S : TString;
  W : LongInt;
Begin
  S := '';
  While O + 1 < Size Do
  Begin
    W := PW(P, O);
    Inc(O, 2);
    If W = 0 Then Break;
    If Length(S) < 255 Then
      If W < 256 Then S := S + Chr(W) Else S := S + '?';
  End;
  RdUni := S;
End;

Procedure ParseResList(P : PBigBytes; Size : LongInt; Fmt : Integer);
Var
  O, Start, DS, HS : LongInt;
  T, I, L, F       : Word;
  TN, NN, Nm       : TString;
  TNum, NNum       : Boolean;
Begin
  RlCount := 0;
  RlBad := '';
  O := 0;
  If Fmt = RESFMT_OS2 Then
  Begin
    While O < Size Do
    Begin
      If (O + 12 > Size) Or (P^[O] <> $FF) Or (P^[O + 3] <> $FF) Then
      Begin
        RlBad := 'en-tete d''OS/2 invalide a la position ' + IntToStr(O);
        Exit;
      End;
      T := PW(P, O + 1);
      I := PW(P, O + 4);
      F := PW(P, O + 6);
      DS := PL(P, O + 8);
      If (DS < 0) Or (O + 12 + DS > Size) Then
      Begin
        RlBad := 'taille hors du fichier a la position ' + IntToStr(O);
        Exit;
      End;
      RlAdd(T, I, 0, F, O + 12, DS, '');
      O := O + 12 + DS;
    End;
  End
  Else If Fmt = RESFMT_W32 Then
  Begin
    O := 32;
    While O + 8 <= Size Do
    Begin
      Start := O;
      DS := PL(P, O);
      HS := PL(P, O + 4);
      If (HS < 24) Or (Start + HS + DS > Size) Or (DS < 0) Then
      Begin
        RlBad := 'en-tete 32 bits invalide a la position ' + IntToStr(O);
        Exit;
      End;
      O := O + 8;
      TNum := PW(P, O) = $FFFF;
      If TNum Then
      Begin
        T := PW(P, O + 2);
        O := O + 4;
        TN := '';
      End
      Else
      Begin
        T := 0;
        TN := RdUni(P, O, Size);
      End;
      NNum := PW(P, O) = $FFFF;
      If NNum Then
      Begin
        I := PW(P, O + 2);
        O := O + 4;
        NN := '';
      End
      Else
      Begin
        I := 0;
        NN := RdUni(P, O, Size);
      End;
      F := PW(P, Start + HS - 12);
      L := PW(P, Start + HS - 10);
      Nm := '';
      If Not TNum Then Nm := '"' + TN + '"';
      If Not NNum Then Nm := Nm + '/"' + NN + '"';
      RlAdd(T, I, L, F, Start + HS, DS, Nm);
      O := Start + HS + DS;
      O := (O + 3) And Not 3;
    End;
  End
  Else
  Begin
    { 16 bits (format de DEV-COOLS) : WORD type Or 8000h (ou nom
      ASCIIZ), WORD id Or 8000h (ou nom), DWORD taille, WORD attributs,
      WORD reserve, donnees ; WORD 0 a la fin }
    While O + 2 <= Size Do
    Begin
      If PW(P, O) = 0 Then Exit;
      Nm := '';
      If (P^[O + 1] And $80) <> 0 Then
      Begin
        T := PW(P, O) And $7FFF;
        O := O + 2;
      End
      Else
      Begin
        T := 0;
        TN := '';
        While (O < Size) And (P^[O] <> 0) Do
        Begin
          If Length(TN) < 255 Then TN := TN + Chr(P^[O]);
          Inc(O);
        End;
        Inc(O);
        Nm := '"' + TN + '"';
      End;
      If O + 2 > Size Then Break;
      If (P^[O + 1] And $80) <> 0 Then
      Begin
        I := PW(P, O) And $7FFF;
        O := O + 2;
      End
      Else
      Begin
        I := 0;
        NN := '';
        While (O < Size) And (P^[O] <> 0) Do
        Begin
          If Length(NN) < 255 Then NN := NN + Chr(P^[O]);
          Inc(O);
        End;
        Inc(O);
        Nm := Nm + '/"' + NN + '"';
      End;
      If O + 8 > Size Then
      Begin
        RlBad := 'en-tete 16 bits tronque';
        Exit;
      End;
      DS := PL(P, O);
      F := PW(P, O + 4);
      O := O + 8;
      If (DS < 0) Or (O + DS > Size) Then
      Begin
        RlBad := 'taille 16 bits hors du fichier';
        Exit;
      End;
      RlAdd(T, I, 0, F, O, DS, Nm);
      O := O + DS;
    End;
    RlBad := 'marqueur de fin (WORD 0) absent';
  End;
End;

{ ----- details d'une ressource d'OS/2 (/DUMP, demande 276) ----- }
{ BITMAP : format et dimensions ; FONT : nom, hauteur, caracteres ;
  FONTDIR : polices ; ASSOCTABLE : entrees }
Procedure DumpO2Details(P : PBigBytes; Typ, Id : Word; O, Sz : LongInt);
Var
  S, T     : TString;
  N, I, K  : LongInt;
  M        : LongInt;

  Function Z(Var A : LongInt; Lim : LongInt) : TString;
  Var R : TString;
  Begin
    R := '';
    While (A < Lim) And (P^[A] <> 0) Do
    Begin
      If Length(R) < 200 Then R := R + Chr(P^[A]);
      Inc(A);
    End;
    Inc(A);
    Z := R;
  End;

  Function Fix32(A : LongInt) : TString;
  Var R : TString; J : Integer;
  Begin
    R := '';
    For J := 0 To 31 Do
      If (P^[A + J] = 0) Then Break Else R := R + Chr(P^[A + J]);
    Fix32 := R;
  End;

Begin
  Case Typ Of
    2 :
      Begin
        If Sz < 26 Then Exit;
        K := O;
        S := '';
        If PW(P, K) = $4142 Then
        Begin
          S := 'tableau BA, ';
          K := K + 14;
        End;
        If PW(P, K) <> $4D42 Then
        Begin
          WriteLn('     BITMAP ', Id, ' : signature ', HexWord(PW(P, K)), 'h');
          Exit;
        End;
        M := PL(P, K + 14);
        If M = 12 Then
          WriteLn('     BITMAP ', Id, ' : ', S, 'OS/2 1.x (en-tete de 12 octets), ',
                  PW(P, K + 18), ' x ', PW(P, K + 20), ', ', PW(P, K + 24), ' bits par pel')
        Else
          WriteLn('     BITMAP ', Id, ' : ', S, 'en-tete de ', M, ' octets (OS/2 2.x ou Windows), ',
                  PL(P, K + 18), ' x ', PL(P, K + 22), ', ', PW(P, K + 28), ' bits par pel');
      End;
    7 :
      Begin
        If (Sz < 40) Or (PL(P, O) <> LongInt($FFFFFFFE)) Then
        Begin
          WriteLn('     FONT ', Id, ' : pas de signature de police d''OS/2');
          Exit;
        End;
        K := O + PL(P, O + 4);
        If PL(P, K) <> 1 Then Exit;
        S := Fix32(K + 40);
        N := PL(P, K + 8 + 64 + 0);
        M := K + PL(P, K + 4);
        T := '';
        If PL(P, M) = 2 Then
        Begin
          If PW(P, M + 8) = $47 Then T := ', chasse fixe ' + IntToStr(PW(P, M + 14))
          Else T := ', proportionnelle';
          T := T + ', cellule ' + IntToStr(PW(P, M + 16)) + ' pels';
        End;
        WriteLn('     FONT ', Id, ' : "', S, '", ', PW(P, K + 72 + 50) Div 10, ' points, caracteres ',
                PW(P, K + 72 + 42), '..', PW(P, K + 72 + 42) + PW(P, K + 72 + 44), T);
      End;
    6 :
      Begin
        N := PW(P, O + 2);
        M := PW(P, O + 4);
        Write('     FONTDIR ', Id, ' : ', N, ' police(s)');
        K := O + PW(P, O);
        For I := 1 To N Do
        Begin
          If K + 2 + M > O + Sz Then Break;
          Write(' ; FONT ', PW(P, K), ' "', Fix32(K + 2 + 40), '"');
          K := K + 2 + M;
        End;
        WriteLn;
      End;
    17 :
      Begin
        N := PW(P, O);
        WriteLn('     ASSOCTABLE ', Id, ' : ', N, ' entree(s)');
        K := O + 2;
        For I := 1 To N Do
        Begin
          If K >= O + Sz Then Break;
          S := Z(K, O + Sz);
          T := Z(K, O + Sz);
          M := PW(P, K);
          WriteLn('       "', S, '", "', T, '", drapeaux ', HexWord(M), 'h, icone ',
                  PW(P, K + 2), ' octets');
          K := K + 4 + PW(P, K + 2);
        End;
      End;
  End;
End;

{ ----- /DUMP fichier.RES ----- }
Procedure DumpResFile(Const FName : TString);
Var
  P    : PBigBytes;
  Size : LongInt;
  Fmt  : Integer;
  K    : Integer;
  S    : TString;
Begin
  If Not LoadWhole(FName, P, Size) Then
  Begin
    WriteLn('RC: fichier introuvable ou illisible : ', FName);
    Halt(EXIT_USAGE);
  End;
  Fmt := ResFormatOf(P, Size);
  ParseResList(P, Size, Fmt);
  WriteLn('Fichier          : ', FName, ' (', Size, ' octets)');
  Case Fmt Of
    RESFMT_OS2 : WriteLn('Format           : OS/2 (Presentation Manager)');
    RESFMT_W32 : WriteLn('Format           : Windows 32 bits');
  Else
    WriteLn('Format           : Windows 16 bits');
  End;
  WriteLn('Ressources       : ', RlCount);
  WriteLn(' No  Type              Id     Langue Drap.  Taille  CRC-32');
  For K := 1 To RlCount Do
  Begin
    If Fmt = RESFMT_OS2 Then S := O2TypeName(RlType[K])
    Else If RlName[K] <> '' Then S := RlName[K]
    Else S := ResourceTypeName(RlType[K]);
    While Length(S) < 16 Do S := S + ' ';
    Write(K:3, '  ', Copy(S, 1, 16), ' ', RlId[K]:6, '  ', HexWord(RlLang[K]), '  ',
          HexWord(RlFlags[K]), ' ', RlSize[K]:7, '  ');
    WriteLn(HexDWord(CrcBlock(P, RlOfs[K], RlSize[K])));
  End;
  If Fmt = RESFMT_OS2 Then
    For K := 1 To RlCount Do
      If (RlType[K] = 2) Or (RlType[K] = 6) Or (RlType[K] = 7) Or (RlType[K] = 17) Then
        DumpO2Details(P, RlType[K], RlId[K], RlOfs[K], RlSize[K]);
  WriteLn('CRC-32 du fichier: ', HexDWord(CrcBlock(P, 0, Size)));
  If RlBad = '' Then
  Begin
    WriteLn('Structure        : valide');
    Halt(EXIT_OK);
  End
  Else
  Begin
    WriteLn('Structure        : anomalie (', RlBad, ')');
    Halt(EXIT_ERROR);
  End;
End;

{ ----- detection de la cible d'apres le contenu du .RC ----- }
Function DetectTarget(Const FName : TString) : Integer;
Var
  F         : Text;
  L, U, W   : TString;
  I         : Integer;
  SOs2, SWin: Integer;
  InCom     : Boolean;

  Procedure Score(Const Wd : TString);
  Begin
    If (Wd = 'DLGTEMPLATE') Or (Wd = 'WINDOWTEMPLATE') Or (Wd = 'ACCELTABLE') Or
       (Wd = 'RCINCLUDE') Or (Wd = 'HELPTABLE') Or (Wd = 'HELPSUBTABLE') Or
       (Wd = 'ASSOCTABLE') Or (Wd = 'DEFAULTICON') Or (Wd = 'PRESPARAMS') Or
       (Wd = 'CTLDATA') Then Inc(SOs2, 3)
    Else If (Wd = 'SUBMENU') Or (Wd = 'CODEPAGE') Or (Wd = 'POINTER') Then Inc(SOs2, 2)
    Else If (Wd = 'ENTRYFIELD') Or (Copy(Wd, 1, 4) = 'MIS_') Or (Copy(Wd, 1, 4) = 'MIA_') Or
            (Copy(Wd, 1, 4) = 'FCF_') Or (Copy(Wd, 1, 3) = 'FS_') Or
            (Copy(Wd, 1, 4) = 'PP_') Then Inc(SOs2)
    Else If (Wd = 'ACCELERATORS') Or (Wd = 'VERSIONINFO') Or (Wd = 'DIALOGEX') Or
            (Wd = 'MENUEX') Then Inc(SWin, 3)
    Else If (Wd = 'POPUP') Or (Wd = 'LANGUAGE') Or (Wd = 'CAPTION') Or
            (Wd = 'EXSTYLE') Or (Wd = 'CURSOR') Then Inc(SWin, 2)
    Else If (Wd = 'STYLE') Or (Wd = 'EDITTEXT') Or (Copy(Wd, 1, 6) = 'WS_EX_') Or
            (Copy(Wd, 1, 3) = 'DS_') Or (Copy(Wd, 1, 3) = 'MF_') Then Inc(SWin);
  End;

Begin
  DetectTarget := TARGET_WIN;
  SOs2 := 0;
  SWin := 0;
  InCom := False;
  Assign(F, FName);
  {$I-}
  Reset(F);
  {$I+}
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, L);
    U := UpCaseStr(L);
    If Pos('#INCLUDE', U) > 0 Then
    Begin
      If (Pos('OS2.H', U) > 0) Or (Pos('PMWIN.H', U) > 0) Then Inc(SOs2, 5);
      If (Pos('WINDOWS.H', U) > 0) Or (Pos('WINRES.H', U) > 0) Or
         (Pos('AFXRES.H', U) > 0) Then Inc(SWin, 5);
    End
    Else
    Begin
      I := 1;
      W := '';
      While I <= Length(U) + 1 Do
      Begin
        If InCom Then
        Begin
          If (I < Length(U)) And (U[I] = '*') And (U[I + 1] = '/') Then
          Begin
            InCom := False;
            Inc(I);
          End;
        End
        Else If (I < Length(U)) And (U[I] = '/') And (U[I + 1] = '/') Then
          I := Length(U) + 1
        Else If (I < Length(U)) And (U[I] = '/') And (U[I + 1] = '*') Then
        Begin
          InCom := True;
          Inc(I);
        End
        Else If U[I] = '"' Then
        Begin
          Inc(I);
          While (I <= Length(U)) And (U[I] <> '"') Do Inc(I);
        End
        Else If (I <= Length(U)) And (((U[I] >= 'A') And (U[I] <= 'Z')) Or (U[I] = '_') Or
                ((W <> '') And (U[I] >= '0') And (U[I] <= '9'))) Then
          W := W + U[I]
        Else
        Begin
          If W <> '' Then Score(W);
          W := '';
        End;
        Inc(I);
      End;
      If W <> '' Then Score(W);
    End;
  End;
  Close(F);
  If SOs2 > SWin Then
  Begin
    DetectTarget := TARGET_OS2;
    TargetWhy := 'syntaxe d''OS/2 reconnue (' + IntToStr(SOs2) + ' contre ' +
                 IntToStr(SWin) + ')';
  End
  Else If SWin > 0 Then
    TargetWhy := 'syntaxe de Windows reconnue (' + IntToStr(SWin) + ' contre ' +
                 IntToStr(SOs2) + ')'
  Else
    TargetWhy := 'aucun indice : Windows par defaut';
End;

{ ----- liaison d'un .RES a un .EXE ou une .DLL (PE d'OS2PC) ----- }
{ Ajoute (ou remplace) une section .rsrc : repertoire des ressources du
  PE (types, numeros, langue) que DosGetResource lit dans OS2-Zero. Le
  .RES d'OS/2 (ou de Windows 32 bits) ne doit avoir que des numeros. }
Procedure BindErr(Const Msg : TString);
Begin
  WriteLn('RC: Erreur de liaison : ', Msg);
  Inc(ErrorCount);
End;

{ ----- liaison dans un executable LX (OS2-Zero, demande 276) ----- }
{ Comme le RC d'IBM : les ressources du .RES deviennent un objet de
  ressources de plus (lecture seule, drapeaux 2009h : lisible,
  ressource, 32 bits) dont les pages sont ajoutees a la fin du fichier,
  et une table des ressources (type, numero, taille, objet, deplacement
  ; 14 octets par ressource) dans la section du chargeur. Les tables du
  chargeur et des corrections sont recopiees dans l'ordre normal du
  format LX (objets, pages, ressources, noms residents, points
  d'entree ; pages, enregistrements, modules et procedures importes
  des corrections) avec une entree de plus par nouvelle page dans la
  table des pages des corrections (pages sans correction) ; les pages de
  donnees, les noms non residents et les informations de mise au point
  sont decales d'autant. Des ressources deja liees par RC (un objet de
  ressources en dernier, ses pages en dernier) sont remplacees.
  Limites : pas de directives de module, la table des sommes de
  controle par page est retiree ; les executables NE (OS/2 1.x) ne sont
  pas pris en charge. }
Function BindLX(R : PBigBytes; Var Order : Array Of Integer; E : PBigBytes;
                ESize, H : LongInt; Const ResName, ExeName : TString) : Boolean;
Var
  Out                             : PBigBytes;
  NObj, NPg, NRes, Shift, PgSz    : LongInt;
  ObjT, PgT, ResT, RNm, Ent, FPg  : LongInt;
  FRec, IMod, NMod, IProc, FixSz  : LongInt;
  OldDP, OldEnd, RNmLen, EntLen   : LongInt;
  IModLen, IProcLen, FRecLen      : LongInt;
  StripObj                        : Boolean;
  K, J, P, Cnt, Typ, Q            : LongInt;
  ResData, NRPg, NewObjBase       : LongInt;
  NewDP, Delta, Pos, ResStart     : LongInt;
  OObj, OPg, ORes, ORNm, OEnt     : LongInt;
  OFPg, OFRec, OIMod, OIProc      : LongInt;
  LoaderEnd, FixEnd, OutSize      : LongInt;
  RObj, RPmi, RPmn, RStart, A     : LongInt;
  F                               : File;
  Ok                              : Boolean;
  Chunk                           : LongInt;

  Function LxL(O : LongInt) : LongInt;
  Begin
    LxL := PL(E, H + O);
  End;

  Function Align(V, Al : LongInt) : LongInt;
  Begin
    If Al <= 1 Then Align := V Else Align := ((V + Al - 1) Div Al) * Al;
  End;

Begin
  BindLX := False;
  NObj := LxL($44);
  NPg := LxL($14);
  NRes := LxL($54);
  Shift := LxL($2C);
  PgSz := LxL($28);
  ObjT := H + LxL($40);
  PgT := H + LxL($48);
  ResT := H + LxL($50);
  RNm := H + LxL($58);
  Ent := H + LxL($5C);
  FPg := H + LxL($68);
  FRec := H + LxL($6C);
  IMod := H + LxL($70);
  NMod := LxL($74);
  IProc := H + LxL($78);
  FixSz := LxL($30);
  OldDP := LxL($80);
  If (PgSz <> 4096) Or (NObj <= 0) Or (NObj > 250) Or (Shift < 0) Or (Shift > 15) Or
     (ObjT + NObj * 24 > ESize) Or (FPg + (NPg + 1) * 4 > ESize) Or (OldDP > ESize) Then
  Begin
    BindErr(ExeName + ' : en-tete LX invalide');
    Exit;
  End;
  If LxL($64) <> 0 Then
  Begin
    BindErr(ExeName + ' : directives de module LX non prises en charge');
    Exit;
  End;
  If LxL($7C) <> 0 Then
    WriteLn('  Table des sommes de controle par page retiree');
  OldEnd := ESize;
  { anciennes ressources : un objet de ressources en dernier }
  StripObj := False;
  If NRes > 0 Then
  Begin
    RObj := NObj;
    Ok := True;
    For K := 0 To NRes - 1 Do
      If PW(E, ResT + K * 14 + 8) <> RObj Then Ok := False;
    RPmi := PL(E, ObjT + (RObj - 1) * 24 + 12);
    RPmn := PL(E, ObjT + (RObj - 1) * 24 + 16);
    If (PL(E, ObjT + (RObj - 1) * 24 + 8) And 8) = 0 Then Ok := False;
    If RPmi + RPmn - 1 <> NPg Then Ok := False;
    If Not Ok Then
    Begin
      BindErr(ExeName + ' contient deja des ressources (autres que celles liees par RC)');
      Exit;
    End;
    { donnees en fin de fichier : tronquees }
    RStart := ESize;
    For K := RPmi To RPmi + RPmn - 1 Do
    Begin
      A := OldDP + (PL(E, PgT + (K - 1) * 8) Shl Shift);
      If A < RStart Then RStart := A;
    End;
    Ok := True;
    For K := 1 To RPmi - 1 Do
      If OldDP + (PL(E, PgT + (K - 1) * 8) Shl Shift) + PW(E, PgT + (K - 1) * 8 + 4) > RStart Then
        Ok := False;
    If (LxL($88) <> 0) And (LxL($88) + LxL($8C) > RStart) Then Ok := False;
    If (LxL($98) <> 0) And (LxL($98) + LxL($9C) > RStart) Then Ok := False;
    If Ok Then OldEnd := RStart;
    Dec(NObj);
    NPg := NPg - RPmn;
    StripObj := True;
    WriteLn('  Anciennes ressources remplacees (', NRes, ')');
  End;
  { longueurs des tables }
  P := RNm;
  While (P < ESize) And (E^[P] <> 0) Do P := P + E^[P] + 3;
  RNmLen := P + 1 - RNm;
  P := Ent;
  While (P < ESize) And (E^[P] <> 0) Do
  Begin
    Cnt := E^[P];
    Typ := E^[P + 1] And $7F;
    Case Typ Of
      0 : P := P + 2;
      1 : P := P + 4 + Cnt * 3;
      2, 3 : P := P + 4 + Cnt * 5;
      4 : P := P + 4 + Cnt * 7;
    Else
      Begin
        BindErr(ExeName + ' : table des points d''entree LX inconnue');
        Exit;
      End;
    End;
  End;
  EntLen := P + 1 - Ent;
  FRecLen := PL(E, FPg + NPg * 4);
  If StripObj Then FRecLen := PL(E, FPg + (NPg + RPmn) * 4);
  P := IMod;
  For K := 1 To NMod Do P := P + E^[P] + 1;
  IModLen := P - IMod;
  IProcLen := FPg + FixSz - IProc;
  If IProcLen < 0 Then IProcLen := 0;
  { donnees des ressources (alignees sur 4 octets) }
  ResData := 0;
  For K := 1 To RlCount Do
    ResData := Align(ResData, 4) + RlSize[Order[K - 1]];
  If ResData = 0 Then ResData := 4;
  NRPg := (ResData + 4095) Div 4096;
  NewObjBase := 0;
  For K := 0 To NObj - 1 Do
  Begin
    A := PL(E, ObjT + K * 24 + 4) + PL(E, ObjT + K * 24);
    If A > NewObjBase Then NewObjBase := A;
  End;
  NewObjBase := Align(NewObjBase, $10000);
  { nouvelle disposition }
  OObj := $C4;
  If ObjT - H > OObj Then OObj := ObjT - H;     { garder la taille de l'en-tete }
  OPg := OObj + (NObj + 1) * 24;
  ORes := OPg + (NPg + NRPg) * 8;
  ORNm := ORes + RlCount * 14;
  OEnt := ORNm + RNmLen;
  LoaderEnd := OEnt + EntLen;
  OFPg := LoaderEnd;
  OFRec := OFPg + (NPg + NRPg + 1) * 4;
  OIMod := OFRec + FRecLen;
  OIProc := OIMod + IModLen;
  FixEnd := OIProc + IProcLen;
  NewDP := Align(H + FixEnd, 512);
  If NewDP < OldDP Then NewDP := OldDP;          { jamais vers l'avant }
  Delta := NewDP - OldDP;
  ResStart := Align(NewDP + (OldEnd - OldDP), 16);
  If Shift > 0 Then
    ResStart := NewDP + Align(ResStart - NewDP, 1 Shl Shift);
  OutSize := ResStart + NRPg * 4096;
  GetMem(Out, OutSize + 16);
  FillChar(Out^, OutSize + 16, 0);
  Move(E^, Out^, H + OObj);
  { objets }
  Move(E^[ObjT], Out^[H + OObj], NObj * 24);
  Q := H + OObj + NObj * 24;
  SetL(Out, Q, ResData);
  SetL(Out, Q + 4, NewObjBase);
  SetL(Out, Q + 8, $2009);
  SetL(Out, Q + 12, NPg + 1);
  SetL(Out, Q + 16, NRPg);
  SetL(Out, Q + 20, 0);
  { pages }
  Move(E^[PgT], Out^[H + OPg], NPg * 8);
  For K := 0 To NRPg - 1 Do
  Begin
    Q := H + OPg + (NPg + K) * 8;
    SetL(Out, Q, (ResStart - NewDP + K * 4096) Shr Shift);
    If K < NRPg - 1 Then SetW(Out, Q + 4, 4096)
    Else SetW(Out, Q + 4, ResData - K * 4096);
    SetW(Out, Q + 6, 0);
  End;
  { table des ressources et donnees }
  Pos := 0;
  For K := 1 To RlCount Do
  Begin
    J := Order[K - 1];
    Pos := Align(Pos, 4);
    Q := H + ORes + (K - 1) * 14;
    SetW(Out, Q, RlType[J]);
    SetW(Out, Q + 2, RlId[J]);
    SetL(Out, Q + 4, RlSize[J]);
    SetW(Out, Q + 8, NObj + 1);
    SetL(Out, Q + 10, Pos);
    If RlSize[J] > 0 Then Move(R^[RlOfs[J]], Out^[ResStart + Pos], RlSize[J]);
    Pos := Pos + RlSize[J];
  End;
  { noms residents, points d'entree }
  Move(E^[RNm], Out^[H + ORNm], RNmLen);
  Move(E^[Ent], Out^[H + OEnt], EntLen);
  { corrections : table des pages (une entree de plus par page) }
  Move(E^[FPg], Out^[H + OFPg], (NPg + 1) * 4);
  For K := 1 To NRPg Do
    SetL(Out, H + OFPg + (NPg + K) * 4, FRecLen);
  Move(E^[FRec], Out^[H + OFRec], FRecLen);
  Move(E^[IMod], Out^[H + OIMod], IModLen);
  If IProcLen > 0 Then Move(E^[IProc], Out^[H + OIProc], IProcLen);
  { pages de donnees, noms non residents, mise au point }
  Move(E^[OldDP], Out^[NewDP], OldEnd - OldDP);
  { en-tete LX }
  Q := H;
  SetL(Out, Q + $14, NPg + NRPg);
  SetL(Out, Q + $30, FixEnd - OFPg);
  SetL(Out, Q + $34, 0);
  SetL(Out, Q + $38, LoaderEnd - OObj);
  SetL(Out, Q + $3C, 0);
  SetL(Out, Q + $40, OObj);
  SetL(Out, Q + $44, NObj + 1);
  SetL(Out, Q + $48, OPg);
  If (LxL($4C) <> 0) And (LxL($4C) >= OldDP) Then SetL(Out, Q + $4C, LxL($4C) + Delta);
  SetL(Out, Q + $50, ORes);
  SetL(Out, Q + $54, RlCount);
  SetL(Out, Q + $58, ORNm);
  SetL(Out, Q + $5C, OEnt);
  SetL(Out, Q + $60, 0);
  SetL(Out, Q + $64, 0);
  SetL(Out, Q + $68, OFPg);
  SetL(Out, Q + $6C, OFRec);
  SetL(Out, Q + $70, OIMod);
  SetL(Out, Q + $78, OIProc);
  SetL(Out, Q + $7C, 0);
  SetL(Out, Q + $80, NewDP);
  If LxL($88) <> 0 Then SetL(Out, Q + $88, LxL($88) + Delta);
  If LxL($98) <> 0 Then SetL(Out, Q + $98, LxL($98) + Delta);
  { ecriture }
  Assign(F, ExeName);
  {$I-}
  Rewrite(F, 1);
  {$I+}
  If IOResult <> 0 Then
  Begin
    BindErr('Impossible d''ecrire ' + ExeName);
    Exit;
  End;
  Ok := True;
  Pos := 0;
  While (Pos < OutSize) And Ok Do
  Begin
    If OutSize - Pos > 32768 Then Chunk := 32768 Else Chunk := OutSize - Pos;
    {$I-}
    BlockWrite(F, Out^[Pos], Chunk);
    {$I+}
    Ok := IOResult = 0;
    Pos := Pos + Chunk;
  End;
  Close(F);
  If Not Ok Then
  Begin
    BindErr('Erreur d''ecriture dans ' + ExeName);
    Exit;
  End;
  WriteLn('Liaison reussie : ', RlCount, ' ressource(s) de ', ResName, ' dans ', ExeName, ' (LX)');
  WriteLn('  Objet de ressources ', NObj + 1, ' : ', ResData, ' octets, ', NRPg,
          ' page(s) ; programme : ', OutSize, ' octets');
  BindLX := True;
End;

Function BindResources(Const ResName, ExeName : TString) : Boolean;
Var
  R, E, Out         : PBigBytes;
  RSize, ESize      : LongInt;
  Fmt               : Integer;
  Pe, Opt, NSec     : LongInt;
  OptSize, SecTab   : LongInt;
  FAlign, SAlign    : LongInt;
  HdrSize, MinRaw   : LongInt;
  K, J, NT, T       : Integer;
  Last, VA, VEnd    : LongInt;
  RawPtr, RawSize   : LongInt;
  TreeSize, DirOfs  : LongInt;
  TypeDir, NameDir  : LongInt;
  DataEnt, DataPos  : LongInt;
  TypeStart         : Integer;
  NIds              : Integer;
  Order             : Array[1..MAX_RESLIST] Of Integer;
  OrdLx             : Array[0..MAX_RESLIST - 1] Of Integer;
  Tmp               : Integer;
  F                 : File;
  OutSize           : LongInt;
  Nm                : String[8];
  Ok                : Boolean;
  Need, MinVA, Delta : LongInt;

  Function Align(V, A : LongInt) : LongInt;
  Begin
    If A <= 1 Then Align := V
    Else Align := ((V + A - 1) Div A) * A;
  End;

Begin
  BindResources := False;
  If Not LoadWhole(ResName, R, RSize) Then
  Begin
    BindErr('Fichier .RES introuvable : ' + ResName);
    Exit;
  End;
  Fmt := ResFormatOf(R, RSize);
  If Fmt = RESFMT_W16 Then
  Begin
    BindErr('La liaison accepte un .RES d''OS/2 ou de Windows 32 bits, pas 16 bits');
    Exit;
  End;
  ParseResList(R, RSize, Fmt);
  If RlBad <> '' Then
  Begin
    BindErr('.RES invalide : ' + RlBad);
    Exit;
  End;
  For K := 1 To RlCount Do
    If RlName[K] <> '' Then
    Begin
      BindErr('Ressource nommee ' + RlName[K] + ' : la liaison n''accepte que des numeros');
      Exit;
    End;
  If RlCount = 0 Then
  Begin
    BindErr('Le .RES ne contient aucune ressource');
    Exit;
  End;
  If Not LoadWhole(ExeName, E, ESize) Then
  Begin
    BindErr('Programme introuvable : ' + ExeName);
    Exit;
  End;
  { demande 276 : executable LX (OS/2 2.x, Warp), avec ou sans talon MZ }
  Pe := -1;
  If (ESize >= 64) And (PW(E, 0) = $5A4D) Then Pe := PL(E, $3C)
  Else If (ESize >= $C4) And (PW(E, 0) = $584C) Then Pe := 0;
  If (Pe >= 0) And (Pe + $C4 <= ESize) And (PW(E, Pe) = $584C) Then
  Begin
    For K := 1 To RlCount Do Order[K] := K;
    For K := 1 To RlCount - 1 Do
      For J := K + 1 To RlCount Do
        If (RlType[Order[J]] < RlType[Order[K]]) Or
           ((RlType[Order[J]] = RlType[Order[K]]) And (RlId[Order[J]] < RlId[Order[K]])) Then
        Begin
          Tmp := Order[K];
          Order[K] := Order[J];
          Order[J] := Tmp;
        End;
    For K := 1 To RlCount - 1 Do
      If (RlType[Order[K]] = RlType[Order[K + 1]]) And (RlId[Order[K]] = RlId[Order[K + 1]]) Then
      Begin
        BindErr('Ressource en double : type ' + IntToStr(RlType[Order[K]]) + ', numero ' +
              IntToStr(RlId[Order[K]]));
        Exit;
      End;
    For K := 1 To RlCount Do OrdLx[K - 1] := Order[K];
    BindResources := BindLX(R, OrdLx, E, ESize, Pe, ResName, ExeName);
    Exit;
  End;
  If (Pe >= 0) And (Pe + 2 <= ESize) And (PW(E, Pe) = $454E) Then
  Begin
    BindErr(ExeName + ' est un executable NE (OS/2 1.x) : la liaison accepte les PE et les LX');
    Exit;
  End;
  { en-tete PE }
  If (ESize < 64) Or (PW(E, 0) <> $5A4D) Then
  Begin
    BindErr(ExeName + ' n''est pas un executable (MZ) non compresse');
    Exit;
  End;
  Pe := PL(E, $3C);
  If (Pe <= 0) Or (Pe + 248 > ESize) Or (PL(E, Pe) <> $00004550) Then
  Begin
    BindErr(ExeName + ' n''est ni un PE ni un LX (pas les NE d''OS/2 1.x)');
    Exit;
  End;
  NSec := PW(E, Pe + 6);
  OptSize := PW(E, Pe + 20);
  Opt := Pe + 24;
  If (PW(E, Opt) <> $10B) Or (OptSize < 96 + 3 * 8) Then
  Begin
    BindErr(ExeName + ' : en-tete optionnel PE32 attendu');
    Exit;
  End;
  SAlign := PL(E, Opt + 32);
  FAlign := PL(E, Opt + 36);
  HdrSize := PL(E, Opt + 60);
  SecTab := Opt + OptSize;
  { une ancienne section .rsrc en derniere position est remplacee }
  If NSec > 0 Then
  Begin
    Nm := '';
    For K := 0 To 7 Do
      If E^[SecTab + (NSec - 1) * 40 + K] <> 0 Then
        Nm := Nm + Chr(E^[SecTab + (NSec - 1) * 40 + K]);
    If (Nm = '.rsrc') And
       (PL(E, SecTab + (NSec - 1) * 40 + 20) + PL(E, SecTab + (NSec - 1) * 40 + 16) >= ESize) Then
    Begin
      ESize := PL(E, SecTab + (NSec - 1) * 40 + 20);
      SetL(E, Opt + 8, PL(E, Opt + 8) - PL(E, SecTab + (NSec - 1) * 40 + 16));
      Dec(NSec);
      SetW(E, Pe + 6, NSec);
      SetL(E, Opt + 96 + 16, 0);
      SetL(E, Opt + 96 + 20, 0);
      For K := 0 To 39 Do E^[SecTab + NSec * 40 + K] := 0;
      WriteLn('  Ancienne section .rsrc remplacee');
    End;
  End;
  If PL(E, Opt + 96 + 16) <> 0 Then
  Begin
    BindErr(ExeName + ' contient deja des ressources (autre que la derniere section .rsrc)');
    Exit;
  End;
  { place pour une entree de plus dans la table des sections }
  MinRaw := HdrSize;
  For K := 0 To NSec - 1 Do
    If (PL(E, SecTab + K * 40 + 20) <> 0) And (PL(E, SecTab + K * 40 + 20) < MinRaw) Then
      MinRaw := PL(E, SecTab + K * 40 + 20);
  If SecTab + (NSec + 1) * 40 > MinRaw Then
  Begin
    { agrandir les en-tetes d'un alignement de fichier : les sections
      sont decalees dans le fichier (pas en memoire) }
    Need := Align(SecTab + (NSec + 1) * 40, FAlign);
    MinVA := $7FFFFFFF;
    For K := 0 To NSec - 1 Do
      If PL(E, SecTab + K * 40 + 12) < MinVA Then MinVA := PL(E, SecTab + K * 40 + 12);
    If (Need > MinVA) Or (MinRaw <> HdrSize) Then
    Begin
      BindErr('Pas de place dans la table des sections de ' + ExeName);
      Exit;
    End;
    Delta := Need - HdrSize;
    GetMem(Out, ESize + Delta + 16);
    FillChar(Out^, ESize + Delta, 0);
    Move(E^, Out^, HdrSize);
    Move(E^[HdrSize], Out^[Need], ESize - HdrSize);
    E := Out;
    ESize := ESize + Delta;
    SetL(E, Opt + 60, Need);
    HdrSize := Need;
    For K := 0 To NSec - 1 Do
      If PL(E, SecTab + K * 40 + 20) <> 0 Then
        SetL(E, SecTab + K * 40 + 20, PL(E, SecTab + K * 40 + 20) + Delta);
    If PL(E, Pe + 12) <> 0 Then SetL(E, Pe + 12, PL(E, Pe + 12) + Delta);
    WriteLn('  En-tetes agrandis de ', Delta, ' octets (table des sections)');
  End;
  { tri par type puis par numero }
  For K := 1 To RlCount Do Order[K] := K;
  For K := 1 To RlCount - 1 Do
    For J := K + 1 To RlCount Do
      If (RlType[Order[J]] < RlType[Order[K]]) Or
         ((RlType[Order[J]] = RlType[Order[K]]) And (RlId[Order[J]] < RlId[Order[K]])) Then
      Begin
        Tmp := Order[K];
        Order[K] := Order[J];
        Order[J] := Tmp;
      End;
  For K := 1 To RlCount - 1 Do
    If (RlType[Order[K]] = RlType[Order[K + 1]]) And (RlId[Order[K]] = RlId[Order[K + 1]]) Then
    Begin
      BindErr('Ressource en double : type ' + IntToStr(RlType[Order[K]]) + ', numero ' +
            IntToStr(RlId[Order[K]]));
      Exit;
    End;
  NT := 0;
  For K := 1 To RlCount Do
    If (K = 1) Or (RlType[Order[K]] <> RlType[Order[K - 1]]) Then Inc(NT);
  { taille du repertoire : racine, un repertoire par type, un par
    ressource (langue), une entree de donnees par ressource }
  TypeDir := 16 + NT * 8;
  NameDir := TypeDir + NT * 16 + RlCount * 8;
  DataEnt := NameDir + RlCount * (16 + 8);
  DataPos := DataEnt + RlCount * 16;
  TreeSize := DataPos;
  For K := 1 To RlCount Do
    TreeSize := ((TreeSize + 7) And Not 7) + RlSize[Order[K]];
  { nouvelle section }
  Last := SecTab + (NSec - 1) * 40;
  VEnd := PL(E, Last + 12) + PL(E, Last + 8);
  If PL(E, Last + 16) > PL(E, Last + 8) Then VEnd := PL(E, Last + 12) + PL(E, Last + 16);
  VA := Align(VEnd, SAlign);
  RawPtr := Align(ESize, FAlign);
  RawSize := Align(TreeSize, FAlign);
  OutSize := RawPtr + RawSize;
  GetMem(Out, OutSize + 16);
  FillChar(Out^, OutSize, 0);
  Move(E^, Out^, ESize);
  { repertoire }
  DirOfs := RawPtr;
  SetW(Out, DirOfs + 14, NT);
  T := 0;
  K := 1;
  While K <= RlCount Do
  Begin
    TypeStart := K;
    NIds := 0;
    While (K <= RlCount) And (RlType[Order[K]] = RlType[Order[TypeStart]]) Do
    Begin
      Inc(NIds);
      Inc(K);
    End;
    { entree du type dans la racine }
    SetL(Out, DirOfs + 16 + T * 8, RlType[Order[TypeStart]]);
    SetL(Out, DirOfs + 16 + T * 8 + 4, LongInt($80000000) Or TypeDir);
    { repertoire du type }
    SetW(Out, DirOfs + TypeDir + 14, NIds);
    For J := 0 To NIds - 1 Do
    Begin
      Tmp := Order[TypeStart + J];
      SetL(Out, DirOfs + TypeDir + 16 + J * 8, RlId[Tmp]);
      SetL(Out, DirOfs + TypeDir + 16 + J * 8 + 4, LongInt($80000000) Or NameDir);
      { repertoire de la langue }
      SetW(Out, DirOfs + NameDir + 14, 1);
      SetL(Out, DirOfs + NameDir + 16, RlLang[Tmp]);
      SetL(Out, DirOfs + NameDir + 20, DataEnt);
      NameDir := NameDir + 24;
      { entree de donnees }
      DataPos := (DataPos + 7) And Not 7;
      SetL(Out, DirOfs + DataEnt, VA + DataPos);
      SetL(Out, DirOfs + DataEnt + 4, RlSize[Tmp]);
      DataEnt := DataEnt + 16;
      If RlSize[Tmp] > 0 Then
        Move(R^[RlOfs[Tmp]], Out^[DirOfs + DataPos], RlSize[Tmp]);
      DataPos := DataPos + RlSize[Tmp];
    End;
    TypeDir := TypeDir + 16 + NIds * 8;
    Inc(T);
  End;
  { en-tete de section }
  Last := SecTab + NSec * 40;
  Nm := '.rsrc';
  For K := 1 To Length(Nm) Do Out^[Last + K - 1] := Ord(Nm[K]);
  SetL(Out, Last + 8, TreeSize);
  SetL(Out, Last + 12, VA);
  SetL(Out, Last + 16, RawSize);
  SetL(Out, Last + 20, RawPtr);
  SetL(Out, Last + 36, $40000040);
  SetW(Out, Pe + 6, NSec + 1);
  SetL(Out, Opt + 8, PL(Out, Opt + 8) + RawSize);
  SetL(Out, Opt + 56, Align(VA + TreeSize, SAlign));
  SetL(Out, Opt + 64, 0);
  SetL(Out, Opt + 96 + 16, VA);
  SetL(Out, Opt + 96 + 20, TreeSize);
  { ecriture }
  Assign(F, ExeName);
  {$I-}
  Rewrite(F, 1);
  {$I+}
  If IOResult <> 0 Then
  Begin
    BindErr('Impossible d''ecrire ' + ExeName);
    Exit;
  End;
  K := 0;
  Ok := True;
  DirOfs := 0;
  While (DirOfs < OutSize) And Ok Do
  Begin
    If OutSize - DirOfs > 32768 Then RawSize := 32768 Else RawSize := OutSize - DirOfs;
    {$I-}
    BlockWrite(F, Out^[DirOfs], RawSize);
    {$I+}
    Ok := IOResult = 0;
    DirOfs := DirOfs + RawSize;
  End;
  Close(F);
  If Not Ok Then
  Begin
    BindErr('Erreur d''ecriture dans ' + ExeName);
    Exit;
  End;
  WriteLn('Liaison reussie : ', RlCount, ' ressource(s) de ', ResName, ' dans ', ExeName);
  WriteLn('  Section .rsrc : RVA ', HexDWord(VA), 'h, ', TreeSize, ' octets ; ',
          'programme : ', OutSize, ' octets');
  BindResources := True;
End;

{ ----- compilation d'un .RC d'OS/2 ----- }
Procedure CompileOS2(Const AOpts : TOptions);
Var K : Integer;
Begin
  WriteLn('Cible            : OS/2 (Presentation Manager) - ', TargetWhy);
  OpenSourceFile(AOpts.SrcFile);
  CreateResFile(AOpts.OutFile);
  O2ParseFile;
  CloseSourceFile;
  CloseResFile;
  WriteLn;
  If HasErrors Then
  Begin
    DisplayErrorSummary;
    Halt(EXIT_ERROR);
  End;
  WriteLn('Compilation reussie.');
  WriteLn('  Fichier source : ', AOpts.SrcFile);
  WriteLn('  Fichier sortie : ', AOpts.OutFile);
  WriteLn('  Format         : RES d''OS/2');
  WriteLn('  Ressources     : ', O2ResCount);
  For K := 1 To O2ResCount Do
    WriteLn('    ', O2TypeName(O2ResType[K]), ' ', O2ResId[K], ' (', O2ResSize[K],
            ' octets, drapeaux ', HexWord(O2ResFlags[K]), 'h)');
  WriteLn('  Taille         : ', ResFileSize, ' octets');
  If WarningCount > 0 Then DisplayErrorSummary;
End;

{ ----- symboles de la ligne de commande (-D, /d, -d ; /u) ----- }
Procedure ApplyCmdDefines(Const AOpts : TOptions);
Var
  K, P : Integer;
  S    : TString;
Begin
  For K := 1 To AOpts.DefineCount Do
  Begin
    S := AOpts.Defines[K];
    P := Pos('=', S);
    If P > 0 Then AddDefine(Copy(S, 1, P - 1), Copy(S, P + 1, 255))
    Else AddDefine(S, '1');
  End;
  For K := 1 To AOpts.UndefineCount Do
    RemoveDefine(AOpts.Undefines[K]);
End;

{ ----- Procedure CompileRC ----- }
{ Orchestrateur principal de la compilation .RC -> .RES }
Procedure CompileRC(Const AOpts : TOptions);
Var
  OutputFormat : Integer;
Begin
  { Determiner le format de sortie }
  If AOpts.Output16 Then
    OutputFormat := FMT_RES16
  Else
    OutputFormat := FMT_RES32;

  { 1. Initialiser les structures }
  ResCount := 0;
  StringCount := 0;
  AccelCount := 0;
  MenuItemCount := 0;
  DialogCtrlCount := 0;
  CurrentLangId := $0409;    { Defaut : anglais US }
  DefaultMemFlags := MF_MOVEABLE Or MF_PURE;
  InitVersionInfo;
  InitIconCursor;
  InitBitmap;
  InitRCData;
  InitPreprocessor;
  InitErrorTracking;
  { OS2-Zero : symboles de -D / /d / -d et /u, page de codes d'OS/2 }
  ApplyCmdDefines(AOpts);
  If AOpts.CodePage <> 0 Then O2CodePage := AOpts.CodePage Else O2CodePage := 850;

  { 2. Initialiser le chemin de base pour les fichiers relatifs }
  InitBasePath(AOpts.SrcFile);

  { OS2-Zero : cible OS/2 }
  If Target = TARGET_OS2 Then
  Begin
    Os2Mode := True;
    If Not FileExists(AOpts.SrcFile) Then
      FatalError('Fichier source introuvable: ' + AOpts.SrcFile);
    CompileOS2(AOpts);
    Exit;
  End;

  { 3. Ouvrir le fichier source .RC }
  If Not FileExists(AOpts.SrcFile) Then
  Begin
    FileNotFoundError(AOpts.SrcFile);
    FatalError('Fichier source introuvable: ' + AOpts.SrcFile);
  End;

  OpenSourceFile(AOpts.SrcFile);

  { 4. Creer le fichier de sortie .RES }
  CreateResFile(AOpts.OutFile);

  { 5. Si format 32 bits : ecrire l en-tete nul }
  If OutputFormat = FMT_RES32 Then
    WriteNullHeader32;

  { 6. Parser le fichier source }
  If AOpts.Verbose Then
    WriteLn('Parsing ', AOpts.SrcFile, '...');

  ParseFile;

  { Fermer le fichier source }
  CloseSourceFile;

  { Verifier les erreurs de parsing }
  If ParseError Then
  Begin
    Error(ParseErrorMsg);
    CloseResFile;
    DisplayErrorSummary;
    Halt(EXIT_ERROR);
  End;

  { 7. Ecrire les chaines STRINGTABLE groupees }
  WriteStringTable;

  { 8. Afficher les ressources en mode verbeux }
  If AOpts.Verbose Then
  Begin
    WriteLn;
    WriteLn('Ressources compilees:');
    WriteAllResources(OutputFormat);
  End;

  { 9. Si format 16 bits : ecrire le marqueur de fin }
  If OutputFormat = FMT_RES16 Then
    WriteEndMarker16;

  { 10. Fermer le fichier .RES }
  CloseResFile;

  { 11. Afficher le rapport de compilation }
  WriteLn;
  If HasErrors Then
  Begin
    DisplayErrorSummary;
    Halt(EXIT_ERROR);
  End
  Else
  Begin
    WriteLn('Compilation reussie.');
    WriteLn('  Fichier source : ', AOpts.SrcFile);
    WriteLn('  Fichier sortie : ', AOpts.OutFile);
    If OutputFormat = FMT_RES16 Then
      WriteLn('  Format         : RES 16 bits')
    Else
      WriteLn('  Format         : RES 32 bits');
    WriteLn('  Ressources     : ', ResCount);
    If StringCount > 0 Then
      WriteLn('  Chaines        : ', StringCount);
    WriteLn('  Taille         : ', ResFileSize, ' octets');

    If WarningCount > 0 Then
      DisplayErrorSummary;
  End;
End;

{ ============================================================
  TODO 25 : VERIFICATION ET RAPPORT FINAL
  ============================================================ }

{ ----- Function GetFileSize ----- }
{ Retourne la taille d'un fichier en octets, ou -1 si erreur }
Function GetFileSize(Const FName: TString): LongInt;
Var
  F      : File Of Byte;
  OldFM  : Byte;
Begin
  GetFileSize := -1;

  If Not FileExists(FName) Then
    Exit;

  OldFM := FileMode;
  FileMode := 0;  { Lecture seule }

  Assign(F, FName);
  {$I-}
  Reset(F);
  {$I+}

  If IOResult <> 0 Then
  Begin
    FileMode := OldFM;
    Exit;
  End;

  GetFileSize := FileSize(F);

  Close(F);
  FileMode := OldFM;
End;

{ ----- Procedure VerifyResFile ----- }
{ Verifie que le fichier .RES genere est valide }
Procedure VerifyResFile(Const OutFileName: TString; OutputFormat: Integer);
Var
  F         : File;
  ResSize   : LongInt;
  Header    : Array[0..31] Of Byte;
  BytesRead : Word;
  Valid     : Boolean;
Begin
  Valid := True;

  { Verifier que le fichier existe }
  If Not FileExists(OutFileName) Then
  Begin
    Warning('Le fichier de sortie n''a pas ete cree: ' + OutFileName);
    Exit;
  End;

  { Verifier que le fichier n'est pas vide }
  ResSize := GetFileSize(OutFileName);
  If ResSize <= 0 Then
  Begin
    Warning('Le fichier de sortie est vide ou inaccessible');
    Exit;
  End;

  { Ouvrir le fichier en mode binaire }
  Assign(F, OutFileName);
  {$I-}
  Reset(F, 1);
  {$I+}

  If IOResult <> 0 Then
  Begin
    Warning('Impossible d''ouvrir le fichier pour verification');
    Exit;
  End;

  { Lire les premiers octets pour verifier l'en-tete }
  {$I-}
  BlockRead(F, Header, SizeOf(Header), BytesRead);
  {$I+}

  If IOResult <> 0 Then
  Begin
    Close(F);
    Warning('Erreur de lecture du fichier .RES');
    Exit;
  End;

  { Verifier selon le format }
  If OutputFormat = FMT_RES32 Then
  Begin
    { Format 32 bits : doit commencer par ressource nulle (32 octets de zeros) }
    If BytesRead < 32 Then
    Begin
      Warning('Fichier RES 32 bits trop court (moins de 32 octets)');
      Valid := False;
    End
    Else
    Begin
      { Verifier la ressource nulle : DataSize=0, HeaderSize=32 }
      If (Header[0] <> 0) Or (Header[1] <> 0) Or
         (Header[2] <> 0) Or (Header[3] <> 0) Then
      Begin
        { DataSize devrait etre 0 }
        Warning('En-tete RES 32 bits invalide: DataSize non nul');
        Valid := False;
      End;
      If (Header[4] <> 32) Or (Header[5] <> 0) Or
         (Header[6] <> 0) Or (Header[7] <> 0) Then
      Begin
        { HeaderSize devrait etre 32 }
        Warning('En-tete RES 32 bits invalide: HeaderSize incorrect');
        Valid := False;
      End;
    End;
  End
  Else
  Begin
    { Format 16 bits : verifier la presence d'un en-tete de ressource }
    { Les fichiers 16 bits commencent directement par une ressource }
    If BytesRead < 8 Then
    Begin
      Warning('Fichier RES 16 bits trop court');
      Valid := False;
    End;
  End;

  Close(F);

  If Valid And (Opts.Verbose) Then
    WriteLn('Verification du fichier .RES : OK');
End;

{ ----- Function CountResourcesByType ----- }
{ Compte le nombre de ressources d'un type donne }
Function CountResourcesByType(TypeId: Word): Integer;
Var
  I     : Integer;
  Count : Integer;
Begin
  Count := 0;
  For I := 1 To ResCount Do
  Begin
    If Resources[I].TypeIsId And (Resources[I].TypeId = TypeId) Then
      Inc(Count);
  End;
  CountResourcesByType := Count;
End;

{ ----- Procedure DisplayFinalReport ----- }
{ Affiche le rapport complet de compilation }
Procedure DisplayFinalReport(Const AOpts: TOptions);
Var
  ResSize   : LongInt;
  TypeCount : Integer;
  I         : Integer;
Begin
  WriteLn;
  WriteLn('=== RC - Rapport de compilation ===');
  WriteLn;

  WriteLn('Fichier source    : ', AOpts.SrcFile);

  If AOpts.Output16 Then
    WriteLn('Format genere     : RES 16 bits')
  Else
    WriteLn('Format genere     : RES 32 bits');

  WriteLn;
  WriteLn('--- Ressources ---');
  WriteLn('Total             : ', ResCount, ' ressource(s)');

  { Afficher le detail par type de ressource }
  TypeCount := CountResourcesByType(RT_CURSOR);
  If TypeCount > 0 Then
    WriteLn('  RT_CURSOR       : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_BITMAP);
  If TypeCount > 0 Then
    WriteLn('  RT_BITMAP       : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_ICON);
  If TypeCount > 0 Then
    WriteLn('  RT_ICON         : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_MENU);
  If TypeCount > 0 Then
    WriteLn('  RT_MENU         : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_DIALOG);
  If TypeCount > 0 Then
    WriteLn('  RT_DIALOG       : ', TypeCount, ' ressource(s)');

  { Pour les chaines, afficher le nombre de blocs et de chaines }
  If StringCount > 0 Then
  Begin
    TypeCount := CountResourcesByType(RT_STRING);
    WriteLn('  RT_STRING       : ', TypeCount, ' bloc(s), ', StringCount, ' chaine(s)');
  End;

  TypeCount := CountResourcesByType(RT_ACCELERATOR);
  If TypeCount > 0 Then
    WriteLn('  RT_ACCELERATOR  : ', TypeCount, ' table(s)');

  TypeCount := CountResourcesByType(RT_GROUP_CURSOR);
  If TypeCount > 0 Then
    WriteLn('  RT_GROUP_CURSOR : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_GROUP_ICON);
  If TypeCount > 0 Then
    WriteLn('  RT_GROUP_ICON   : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_VERSION);
  If TypeCount > 0 Then
    WriteLn('  RT_VERSION      : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_RCDATA);
  If TypeCount > 0 Then
    WriteLn('  RT_RCDATA       : ', TypeCount, ' ressource(s)');

  TypeCount := CountResourcesByType(RT_MANIFEST);
  If TypeCount > 0 Then
    WriteLn('  RT_MANIFEST     : ', TypeCount, ' ressource(s)');

  WriteLn;
  WriteLn('--- Statistiques ---');
  WriteLn('Erreurs           : ', ErrorCount);
  WriteLn('Avertissements    : ', WarningCount);

  WriteLn;
  WriteLn('--- Sortie ---');
  WriteLn('Fichier RES genere: ', AOpts.OutFile);

  ResSize := GetFileSize(AOpts.OutFile);
  If ResSize >= 0 Then
    WriteLn('Taille RES        : ', ResSize, ' octets')
  Else
    WriteLn('Taille RES        : (erreur de lecture)');

  { En mode verbeux, afficher le detail de chaque ressource }
  If AOpts.Verbose Then
  Begin
    WriteLn;
    WriteLn('--- Detail des ressources ---');
    For I := 1 To ResCount Do
    Begin
      Write('  [', I, '] Type=');
      If Resources[I].TypeIsId Then
        Write(ResourceTypeName(Resources[I].TypeId))
      Else
        Write('"', Resources[I].TypeName, '"');

      Write(', Nom=');
      If Resources[I].NameIsId Then
        Write('#', Resources[I].NameId)
      Else
        Write('"', Resources[I].NameStr, '"');

      Write(', Langue=$', HexWord(Resources[I].LangId));
      Write(', Taille=', Resources[I].DataSize);
      Write(', Flags=$', HexWord(Resources[I].MemFlags));
      WriteLn;
    End;
  End;

  WriteLn;
  WriteLn('=== Fin du rapport ===');
End;

{ ----- Procedure ParseCommandLine ----- }
Procedure ParseCommandLine(Var AOpts : TOptions);
Var
  I      : Integer;
  Arg    : TString;
  ArgUp  : TString;
  TmpVal : TString;
Begin
  AOpts.SrcFile        := '';
  AOpts.OutFile        := '';
  AOpts.Output16       := False;
  AOpts.Output32       := True;  { Defaut : 32 bits }
  AOpts.Verbose        := False;
  AOpts.IncludeCount   := 0;
  AOpts.DefineCount    := 0;
  { Initialiser les nouvelles options }
  AOpts.EmitRes        := False;
  AOpts.UndefineCount  := 0;
  AOpts.ResFileName    := '';
  AOpts.DefaultLangId  := LANG_NEUTRAL;
  AOpts.IgnoreInclude  := False;
  AOpts.CodePage       := 0;       { 0 = page de codes par defaut }
  AOpts.WarnCodePage   := False;
  AOpts.NoWarnDupCtrl  := False;
  AOpts.NullStrings    := False;
  AOpts.MUIFileName    := '';
  AOpts.LocalTypeCount := 0;
  AOpts.KeepTypeCount  := 0;
  AOpts.ConfigFile     := '';
  AOpts.FallbackLangId := LANG_NEUTRAL;
  AOpts.MUIVersionOnly := False;
  AOpts.MUICustomVersion := '';
  { OS2-Zero }
  Target := TARGET_AUTO;
  TargetWhy := '';
  BindExe := '';
  BindOnly := False;
  DumpFile := '';
  NoBind := False;
  Os2Mode := False;

  If ParamCount = 0 Then
    ShowHelp;

  I := 1;
  While I <= ParamCount Do
  Begin
    Arg   := ParamStr(I);
    ArgUp := UpCaseStr(Arg);

    If (ArgUp = '-H') Or (ArgUp = '--HELP') Or (ArgUp = '/?') Or (ArgUp = '-?') Or
       (ArgUp = '/H') Then
      ShowHelp
    { --- OS2-Zero : cible, /DUMP, options du RC d'OS/2 --- }
    Else If (ArgUp = '/OS2') Or (ArgUp = '-OS2') Or (ArgUp = '-T:OS2') Or
            (ArgUp = '/T:OS2') Then
    Begin
      Target := TARGET_OS2;
      TargetWhy := 'option ' + Arg;
    End
    Else If (ArgUp = '/WIN') Or (ArgUp = '-WIN') Or (ArgUp = '-T:WIN') Or
            (ArgUp = '/T:WIN') Then
    Begin
      Target := TARGET_WIN;
      TargetWhy := 'option ' + Arg;
    End
    Else If (ArgUp = '/DUMP') Or (ArgUp = '-DUMP') Then
    Begin
      If I < ParamCount Then
      Begin
        Inc(I);
        DumpFile := ParamStr(I);
      End
      Else
        FatalError('/DUMP : nom du fichier .RES attendu');
    End
    Else If (ArgUp = '-R') Or (ArgUp = '/R') Then
    Begin
      AOpts.EmitRes := True;
      NoBind := True;
    End
    Else If ArgUp = '-X' Then
      AOpts.IgnoreInclude := True
    Else If ((ArgUp = '-I') Or (ArgUp = '-D')) And (I < ParamCount) Then
    Begin
      Inc(I);
      If ArgUp = '-I' Then
      Begin
        If AOpts.IncludeCount < MAX_INCLUDE_PATHS Then
        Begin
          Inc(AOpts.IncludeCount);
          AOpts.IncludePaths[AOpts.IncludeCount] := ParamStr(I);
        End;
      End
      Else If AOpts.DefineCount < 64 Then
      Begin
        Inc(AOpts.DefineCount);
        AOpts.Defines[AOpts.DefineCount] := ParamStr(I);
      End;
    End
    Else If (ArgUp = '-V') Or (ArgUp = '/V') Then
      AOpts.Verbose := True
    Else If ArgUp = '-16' Then
    Begin
      AOpts.Output16 := True;
      AOpts.Output32 := False;
    End
    Else If ArgUp = '-32' Then
    Begin
      AOpts.Output32 := True;
      AOpts.Output16 := False;
    End
    Else If Copy(ArgUp, 1, 2) = '-O' Then
    Begin
      If Length(Arg) > 2 Then
        AOpts.OutFile := Copy(Arg, 3, Length(Arg) - 2)
      Else If I < ParamCount Then
      Begin
        Inc(I);
        AOpts.OutFile := ParamStr(I);
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '-I' Then
    Begin
      If AOpts.IncludeCount < MAX_INCLUDE_PATHS Then
      Begin
        Inc(AOpts.IncludeCount);
        AOpts.IncludePaths[AOpts.IncludeCount] := Copy(Arg, 3, Length(Arg) - 2);
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '-D' Then
    Begin
      If AOpts.DefineCount < 64 Then
      Begin
        Inc(AOpts.DefineCount);
        AOpts.Defines[AOpts.DefineCount] := Copy(Arg, 3, Length(Arg) - 2);
      End;
    End
    { --- Options style MSVC (/) --- }
    Else If Copy(ArgUp, 1, 3) = '/FO' Then
    Begin
      TmpVal := Copy(Arg, 4, Length(Arg) - 3);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      AOpts.ResFileName := TmpVal;
      If AOpts.OutFile = '' Then
        AOpts.OutFile := TmpVal;
    End
    Else If Copy(ArgUp, 1, 3) = '/FM' Then
    Begin
      TmpVal := Copy(Arg, 4, Length(Arg) - 3);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      AOpts.MUIFileName := TmpVal;
    End
    Else If Copy(ArgUp, 1, 2) = '/D' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If (TmpVal <> '') And (AOpts.DefineCount < 64) Then
      Begin
        Inc(AOpts.DefineCount);
        AOpts.Defines[AOpts.DefineCount] := TmpVal;
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '/U' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If (TmpVal <> '') And (AOpts.UndefineCount < 64) Then
      Begin
        Inc(AOpts.UndefineCount);
        AOpts.Undefines[AOpts.UndefineCount] := TmpVal;
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '/L' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      { Convertir l'ID de langue hexadecimal }
      If TmpVal <> '' Then
        AOpts.DefaultLangId := Word(StrToInt('0x' + TmpVal));
    End
    Else If ArgUp = '/X' Then
      AOpts.IgnoreInclude := True
    Else If Copy(ArgUp, 1, 2) = '/C' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If TmpVal <> '' Then
        AOpts.CodePage := Word(StrToInt(TmpVal));
    End
    Else If ArgUp = '/W' Then
      AOpts.WarnCodePage := True
    Else If ArgUp = '/Y' Then
      AOpts.NoWarnDupCtrl := True
    Else If ArgUp = '/N' Then
      AOpts.NullStrings := True
    Else If Copy(ArgUp, 1, 2) = '/J' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If (TmpVal <> '') And (AOpts.LocalTypeCount < 32) Then
      Begin
        Inc(AOpts.LocalTypeCount);
        AOpts.LocalTypes[AOpts.LocalTypeCount] := TmpVal;
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '/K' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If (TmpVal <> '') And (AOpts.KeepTypeCount < 32) Then
      Begin
        Inc(AOpts.KeepTypeCount);
        AOpts.KeepTypes[AOpts.KeepTypeCount] := TmpVal;
      End;
    End
    Else If Copy(ArgUp, 1, 2) = '/Q' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      AOpts.ConfigFile := TmpVal;
    End
    Else If Copy(ArgUp, 1, 3) = '/G2' Then
    Begin
      TmpVal := Copy(Arg, 4, Length(Arg) - 3);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      AOpts.MUICustomVersion := TmpVal;
    End
    Else If ArgUp = '/G1' Then
      AOpts.MUIVersionOnly := True
    Else If Copy(ArgUp, 1, 2) = '/G' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      { Convertir l'ID de langue de repli hexadecimal }
      If TmpVal <> '' Then
        AOpts.FallbackLangId := Word(StrToInt('0x' + TmpVal));
    End
    Else If Copy(ArgUp, 1, 2) = '/I' Then
    Begin
      TmpVal := Copy(Arg, 3, Length(Arg) - 2);
      If TmpVal = '' Then
      Begin
        If I < ParamCount Then
        Begin
          Inc(I);
          TmpVal := ParamStr(I);
        End;
      End;
      If (TmpVal <> '') And (AOpts.IncludeCount < MAX_INCLUDE_PATHS) Then
      Begin
        Inc(AOpts.IncludeCount);
        AOpts.IncludePaths[AOpts.IncludeCount] := TmpVal;
      End;
    End
    { Detecter le fichier source par son extension .RC }
    Else If (AOpts.SrcFile = '') And (Length(ArgUp) > 3) And
            (Copy(ArgUp, Length(ArgUp) - 2, 3) = '.RC') Then
      AOpts.SrcFile := Arg
    Else If (Length(Arg) > 0) And (Arg[1] <> '-') And (Arg[1] <> '/') And
            (AOpts.SrcFile = '') Then
      AOpts.SrcFile := Arg
    { OS2-Zero : second nom : .RES de sortie, ou .EXE / .DLL a lier }
    Else If (Length(Arg) > 0) And (Arg[1] <> '-') And (Arg[1] <> '/') Then
    Begin
      If (Copy(ArgUp, Length(ArgUp) - 3, 4) = '.EXE') Or
         (Copy(ArgUp, Length(ArgUp) - 3, 4) = '.DLL') Then
        BindExe := Arg
      Else If AOpts.OutFile = '' Then
        AOpts.OutFile := Arg;
    End;
    Inc(I);
  End;

  { OS2-Zero : /DUMP n'a pas besoin de source }
  If DumpFile <> '' Then Exit;

  { Verifier que le fichier source est fourni }
  If AOpts.SrcFile = '' Then
    FatalError('Aucun fichier source specifie');

  { OS2-Zero : RC fichier.RES programme.EXE = liaison seulement }
  ArgUp := UpCaseStr(AOpts.SrcFile);
  If (Copy(ArgUp, Length(ArgUp) - 3, 4) = '.RES') And (BindExe <> '') Then
  Begin
    BindOnly := True;
    Exit;
  End;

  { Verifier l extension }
  If (Copy(ArgUp, Length(ArgUp) - 2, 3) <> '.RC') Then
    FatalError('Le fichier source doit avoir l''extension .RC');

  { Generer le nom de sortie par defaut }
  If AOpts.OutFile = '' Then
    AOpts.OutFile := ChangeFileExt(AOpts.SrcFile, '.RES');

  { Appliquer l'ID de langue par defaut si specifie }
  If AOpts.DefaultLangId <> LANG_NEUTRAL Then
    CurrentLangId := AOpts.DefaultLangId;
End;

{ ----- Programme principal ----- }
Begin
  { Banniere de version }
  WriteLn('RC v', RC_VERSION, ' (', RC_DATE, ') - ',
          'Compilateur de ressources d''OS/2 et de Windows');
  WriteLn;

  { Analyser la ligne de commande }
  ParseCommandLine(Opts);

  { OS2-Zero : /DUMP et liaison seule }
  If DumpFile <> '' Then
    DumpResFile(DumpFile);
  If BindOnly Then
  Begin
    InitErrorTracking;
    If BindResources(Opts.SrcFile, BindExe) Then Halt(EXIT_OK)
    Else Halt(EXIT_ERROR);
  End;

  { OS2-Zero : source absent : le dire avant de choisir la cible }
  If Not FileExists(Opts.SrcFile) Then
  Begin
    WriteLn('RC: fichier source introuvable : ', Opts.SrcFile);
    Halt(EXIT_USAGE);
  End;

  { OS2-Zero : choix de la cible }
  If Target = TARGET_AUTO Then
    Target := DetectTarget(Opts.SrcFile);

  { Afficher les parametres en mode verbeux }
  If Opts.Verbose Then
  Begin
    WriteLn('Fichier source : ', Opts.SrcFile);
    WriteLn('Fichier sortie : ', Opts.OutFile);
    If Target = TARGET_OS2 Then
      WriteLn('Format         : RES d''OS/2')
    Else If Opts.Output16 Then
      WriteLn('Format         : RES 16 bits')
    Else
      WriteLn('Format         : RES 32 bits');
    WriteLn;
  End;

  If Target = TARGET_OS2 Then
  Begin
    { Compiler le fichier .RC d'OS/2 }
    CompileRC(Opts);
  End
  Else
  Begin
    If Opts.Output16 Then
      WriteLn('Cible            : Windows 16 bits - ', TargetWhy)
    Else
      WriteLn('Cible            : Windows 32 bits - ', TargetWhy);

    { Compiler le fichier .RC }
    CompileRC(Opts);

    { Verifier le fichier genere }
    If Opts.Output16 Then
      VerifyResFile(Opts.OutFile, FMT_RES16)
    Else
      VerifyResFile(Opts.OutFile, FMT_RES32);

    { Afficher le rapport final }
    DisplayFinalReport(Opts);
  End;

  { OS2-Zero : liaison au programme }
  If (BindExe <> '') And Not NoBind Then
  Begin
    WriteLn;
    If Not BindResources(Opts.OutFile, BindExe) Then
    Begin
      DisplayErrorSummary;
      Halt(EXIT_ERROR);
    End;
  End;
End.
