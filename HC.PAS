{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2 (-Mtp))
  @description: HC - compilateur d'aide compatible Microsoft Help Compiler :
                compile un projet .HPJ et ses sources .RTF en un fichier
                d'aide WinHelp 3.0, 3.1 ou 4.0 (Windows 95) (.HLP), avec
                l'index des mots-cles (|KWBTREE, |KWDATA, |KWMAP). Porte
                de HC.PAS du depot DEV-COOLS pour OS2-Zero.
  @license: MIT
}

{ ======================================================================
  HC.PAS - compilateur d'aide WinHelp (commande de CMD.EXE d'OS2-Zero)
  ======================================================================

  Origine
  -------
  HC.PAS du depot DEV-COOLS de l'auteur (Turbo Pascal 7 / Free Pascal),
  clone en mode texte de HC.EXE, le "Microsoft Help Compiler" du SDK de
  Windows 3.x. Il est porte ici sans changement de fond : c'est une
  commande en mode texte d'OS2-Zero, compilee par OS2PC (cible par
  defaut, executable PE lie a 00400000h) par la boucle des commandes de
  KERNEL/BUILD.sh. Le meme source se compile toujours avec Turbo Pascal
  7 ou Free Pascal (fpc -Mtp HC.PAS) pour des essais sous Linux : rien
  n'est propre a OS2-Zero (Uses DOS pour GetDate et GetTime, fichiers
  par Assign/Reset/BlockWrite).

  Ce qui a ete adapte pour OS2-Zero
  ---------------------------------
  - En-tete et commentaire ; aide (/?) en francais, avec les codes de
    sortie et les sections du projet.
  - Corrige : l'en-tete du fichier interne |SYSTEM declarait 10 octets
    alors que l'en-tete ecrit en fait 12 (Magic, Minor, Major, GenDate
    sur 4 octets, Flags) : le champ UsedSpace de |SYSTEM etait faux de
    2 octets. Il vaut maintenant la vraie taille des donnees.
  - Nouveau : HC /DUMP fichier.hlp verifie un fichier d'aide : magie
    00035F3Fh, en-tete, repertoire interne (B-tree, structure 'z4' depuis la demande 277),
    liste des fichiers internes (nom, position, taille, drapeaux) et
    sommes CRC-32 de chacun (la date de |SYSTEM est mise a zero pour la
    somme : deux compilations du meme projet donnent les memes sommes,
    sous OS2-Zero comme sous Linux). Sert aux essais (console COM1).
  - Les codes de sortie restent ceux de l'original : 0 compilation
    reussie (avec ou sans avertissements), 1 erreurs dans le projet,
    2 erreur de ligne de commande, projet introuvable ou arret par /E.

  Syntaxe
  -------
    HC [options] projet[.HPJ]
    HC /DUMP fichier.HLP
  Options : /A tous les topics, /C nettoyage, /E arret a la premiere
  erreur, /L journal .LOG, /M plus d'informations, /N sans compression
  du fichier |TOPIC, /P conserver les intermediaires, /Q silencieux,
  /T statistiques, /V verbeux, /W30 /W31 /W4 (ou /4) version de WinHelp
  produite (demande 277). Plusieurs lettres peuvent se suivre (/LV) ;
  /Wnn termine l'argument. Le fichier .HLP prend le nom du projet ; les erreurs vont
  aussi dans projet.ERR (efface s'il n'y en a pas).

  Le projet (.HPJ, format INI)
  ----------------------------
    [OPTIONS]  TITLE=, COPYRIGHT=, CONTENTS=, COMPRESS=, WARNING=,
               LANGUAGE=, ROOT=, BMROOT=, ICON=, REPORT=, OLDKEYPHRASE=
               (ERRORLOG, HLP, OPTCDROM, MAPFONTSIZE, REPLACE, FORCEFONT,
               MULTIKEY, CITATION, CNT : reconnus et ignores)
               Demande 277 : VERSION=, HCW=, CITATION=, CNT=, LCID=,
               CHARSET=, DEFFONT=, INDEX_SEPARATORS= sont pris en compte
               (voir plus bas).
    [WINDOWS]  (demande 277) fenetres : enregistrements WINDOW de |SYSTEM
    [CONTENTS] (demande 277, extension) lignes du fichier .CNT a ecrire
    [FILES]    les sources .RTF (cherchees dans le repertoire du projet,
               puis dans ROOT=)
    [MAP]      NOM=valeur (decimal ou $hexadecimal) : contextes
               numeriques (WinHelp HELP_CONTEXT)
    [ALIAS]    contexte=autre contexte
    [BITMAPS]  images referencees (verifiees)
    [CONFIG]   macros de demarrage (comptees)
    [BAGGAGE] : reconnue et ignoree ([WINDOWS] l'etait avant la
               demande 277)
  Le point-virgule commence un commentaire.

  Les sources RTF
  ---------------
  Comme pour le HC de Microsoft, chaque topic se termine par \page et
  ses proprietes sont des notes de bas de page (\footnote) dont le texte
  commence par le caractere de reference : # contexte, $ titre, K mots
  cles (separes par ;), + sequence de parcours, * etiquette de
  construction, A mots-cles ALink (WinHelp 4, demande 277).

  Fonctionnement
  --------------
  1. Lecture du projet (ReadHPJ), resolution des fichiers.
  2. Balayage de chaque RTF (ScanRTF) : position et taille de chaque
     topic dans le source, contexte, titre, mots cles.
  3. Verification des contextes de [MAP] (VerifyMap).
  4. Ecriture du conteneur WinHelp 3.x (WriteHelpFile) : en-tete de 16
     octets (magie 00035F3Fh, position du repertoire, -1, taille), puis
     les fichiers internes, chacun precede de son en-tete de 9 octets
     (ReservedSpace, UsedSpace, FileFlags) :
       |SYSTEM    magie 036Ch, version 3.1 (21/1), date, drapeaux, puis
                  les enregistrements titre (1), copyright (2), contenu (3)
       |TOPIC     les topics (octet 2, taille, puis le RTF du topic),
                  compresses en LZ77 a la facon de WinHelp (fenetre de
                  4096 octets, octet de drapeaux pour 8 elements)
                  quand COMPRESS= le demande et que c'est rentable
       |CONTEXT   hachage du contexte -> position du topic
       |CTXOMAP   valeur de [MAP] -> position du topic
       |TTLBTREE  position -> titre
     et enfin le repertoire, B-tree d'une page de 1024 octets (magie
     293Bh, structure 'z4' depuis la demande 277) : nom ASCIIZ et position de chaque fichier
     interne, tries par nom.
  Le format est simplifie (les topics gardent leur RTF au lieu des
  enregistrements compiles de WinHelp, |TTLBTREE et |CONTEXT ne sont pas
  de vrais B-tree) : le conteneur, son repertoire et |SYSTEM suivent le
  format de WinHelp 3.x.
  (Depuis la demande 277, |TTLBTREE et |CONTEXT sont de vrais B-arbres :
  voir plus bas ; seul |TOPIC garde le RTF des topics.)

  Nouveau (demande 277) : index des mots-cles et WinHelp 4
  --------------------------------------------------------
  Le format des fichiers internes suit la description "Windows Help
  File Format" (helpfile.txt de HELPDECO, M. Winterhoff).
  - Arbres B a plusieurs pages (WriteBTree) : en-tete de 38 octets
    (magie 293Bh, drapeaux, taille de page, structure, page racine,
    nombre de pages, de niveaux, d'entrees), pages feuilles (en-tete de
    8 octets : octets libres, nombre d'entrees, page precedente, page
    suivante, chainage double des feuilles) et pages d'index (en-tete de
    6 octets : octets libres, nombre d'entrees, premiere page fille ;
    puis cle + numero de page), autant de niveaux qu'il faut. Pages de
    2048 octets (1024 pour le repertoire), en WinHelp 3.x comme en
    WinHelp 4 : le lecteur prend la taille dans l'en-tete.
  - |KWBTREE (structure 'F24') : un mot-cle par entree (chaine terminee
    par 0, nombre de topics, position dans |KWDATA), tries sans tenir
    compte des majuscules ni des accents ; un mot-cle repete dans
    plusieurs topics n'a qu'une entree. |KWDATA : les TOPICOFFSET des
    topics de chaque mot-cle, a la suite. |KWMAP : nombre de pages
    feuilles puis, pour chacune, numero du premier mot-cle et numero de
    la page (liste de la boite Rechercher de WinHelp). Les mots-cles A
    (ALink de WinHelp 4) donnent de meme |AWBTREE, |AWDATA et |AWMAP.
  - |CONTEXT (structure 'L4') : B-arbre trie par valeur de hachage
    (table de hachage de WinHelp 3.1 : hash := hash*43 + table[c]), avec
    les contextes de [ALIAS] ; |TTLBTREE (structure 'Lz') : B-arbre des
    titres par TOPICOFFSET ; le repertoire est aussi ecrit par
    WriteBTree (structure 'z4').
  - Version : /W30, /W31 (defaut) ou /W4 (/4) en ligne de commande ;
    sinon VERSION=3.0, 3.1 ou 4 dans [OPTIONS] ; sinon un projet de Help
    Workshop (ligne HCW= dans [OPTIONS]) donne WinHelp 4. |SYSTEM :
    Minor 15 (3.0 : titre seul, pas de compression, |TOMAP en plus),
    21 (3.1, drapeaux 8 si LZ77) ou 33 (4.0, drapeaux 4 si LZ77).
  - Enregistrements |SYSTEM (3.1 et 4.0) : 1 TITLE, 2 COPYRIGHT,
    3 CONTENTS (TOPICOFFSET du topic de CONTENTS=, et non plus le nom),
    4 CONFIG (une macro de [CONFIG] par enregistrement), 6 WINDOW (une
    fenetre de [WINDOWS] : nom = "titre", (x,y,l,h), etat, (r,g,b),
    (r,g,b), au-dessus ; 90 octets), 8 CITATION ; en WinHelp 4 seulement :
    9 LCID (LCID=0x40c 0x0 0x0), 10 CNT, 11 CHARSET, 12 DEFFONT
    (DEFFONT=nom,taille,jeu), 14 INDEX_SEPARATORS.
  - Fichier de contenu (.CNT de WinHelp 4) : une section [CONTENTS] du
    projet (lignes :Base, :Title, :Index, :Link, "1 Livre",
    "2 Titre=contexte") est ecrite dans projet.CNT (ou le nom de CNT=),
    avec :Base et :Title ajoutes s'ils manquent ; sans [CONTENTS], le
    fichier de CNT= est seulement verifie. Les contextes cites doivent
    exister (avertissement 1401 sinon).
  - Lecture du RTF : \'hh donne le caractere (Windows ANSI) dans les
    titres et les mots-cles ; un mot de controle termine par \ ou {
    n'avale plus la suite (\par\page etait manque) ; le caractere de
    reference de la note (# $ K A + * ! > @) est celui qui precede
    \footnote.
  - HC /DUMP : version de WinHelp et enregistrements de |SYSTEM, controle
    de chaque B-arbre (pages, niveaux, chainage des feuilles, nombre
    d'entrees), liste de l'index des mots-cles K et A (mot-cle, nombre de
    topics, titres) et controle de |KWMAP.
  - Non pris en charge : compression de phrases (|Phrases, |PhrIndex et
    |PhrImage de WinHelp 4), |FONT, [MACROS] (|Rose), [CONFIG:n] ; les
    topics restent en RTF dans |TOPIC (pas de blocs de 4 Ko ni de
    TOPICLINK), un vrai WinHelp n'en afficherait donc pas le texte.
}

Program HC;

{$IFDEF FPC}
 {$MODE TP}
{$ENDIF}

{$A-}
{$Q-}
{$R-}

Uses DOS;

Const
 HC_VERSION = '1.10';
 HC_MAGIC   : LongInt = $00035F3F;   { Magic WinHelp .HLP }
 SYS_MAGIC  = $036C;                 { Magic du fichier interne |SYSTEM }

 MAX_FILES    = 256;                 { Fichiers RTF references }
 MAX_TOPICS   = 4096;                { Topics globaux }
 MAX_MAP      = 4096;                { Entrees [MAP] }
 MAX_ALIAS    = 1024;                { Entrees [ALIAS] }
 MAX_BITMAPS  = 256;                 { Entrees [BITMAPS] }
 MAX_WINDOWS  = 64;                  { Fenetres secondaires }
 MAX_CONFIG   = 256;                 { Macros [CONFIG] }
 MAX_KEYS     = 8192;                { Mots-cles globaux }
 MAX_DIR      = 128;                 { Fichiers internes (repertoire) }
 MAX_CNT      = 256;                 { Lignes de [CONTENTS] }

 { Arbres B (demande 277) }
 BT_PAGE      = 2048;                { Page des B-arbres de donnees }
 BT_DIRPAGE   = 1024;                { Page du repertoire interne }
 BT_MAXPAGES  = 1024;                { Pages par B-arbre au plus }
 DUMP_MAXE    = 16384;               { Entrees lues par B-arbre (/DUMP) }

 { Versions de WinHelp produites (demande 277) }
 HV_30        = 30;                  { Windows 3.0, |SYSTEM Minor 15 }
 HV_31        = 31;                  { Windows 3.1, |SYSTEM Minor 21 }
 HV_40        = 40;                  { Windows 95, |SYSTEM Minor 33 }

 { Table de hachage des contextes de WinHelp 3.1 (helpfile.txt) }
 CtxHashTab : Array[0..255] Of ShortInt = (
 0,-47,-46,-45,-44,-43,-42,-41,-40,-39,-38,-37,-36,-35,-34,-33,
 -32,-31,-30,-29,-28,-27,-26,-25,-24,-23,-22,-21,-20,-19,-18,-17,
 -16,11,-14,-13,-12,-11,-10,-9,-8,-7,-6,-5,-4,-3,12,-1,
 10,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,
 16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,
 32,33,34,35,36,37,38,39,40,41,42,11,12,13,14,13,
 16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,
 32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,
 80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,
 96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,
 112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,
 -128,-127,-126,-125,11,-123,-122,-121,-120,-119,-118,-117,-116,-115,-114,-113,
 -112,-111,-110,-109,-108,-107,-106,-105,-104,-103,-102,-101,-100,-99,-98,-97,
 -96,-95,-94,-93,-92,-91,-90,-89,-88,-87,-86,-85,-84,-83,-82,-81,
 -80,-79,-78,-77,-76,-75,-74,-73,-72,-71,-70,-69,-68,-67,-66,-65,
 -64,-63,-62,-61,-60,-59,-58,-57,-56,-55,-54,-53,-52,-51,-50,-49);

 { Lettre de base des lettres accentuees de Windows ANSI (C0h..FFh),
   pour trier les mots-cles comme le fait WinHelp }
 AnsiBase = 'AAAAAAACEEEEIIIIDNOOOOOXOUUUUYTSAAAAAAACEEEEIIIIDNOOOOO/OUUUUYTY';

 { Codes d'erreur HC (compatibles esprit Microsoft) }
 ERR_HPJ_NOTFOUND   = 1001;
 ERR_RTF_NOTFOUND   = 1002;
 ERR_BAD_SECTION    = 1003;
 ERR_BAD_OPTION     = 1004;
 ERR_DUP_CONTEXT    = 1005;
 ERR_BAD_MAP        = 1006;
 ERR_NO_FILES       = 1007;
 ERR_BAD_RTF        = 1008;
 ERR_WRITE          = 1009;
 ERR_BTREE          = 1010;          { B-arbre trop grand (demande 277) }

Type
 TStr80   = String[80];
 TStr255  = String[255];

 { Description d'un fichier RTF reference dans [FILES] }
 TRtfFile = Record
  Name      : TStr80;        { Nom du fichier RTF }
  FullPath  : TStr255;       { Chemin complet resolu }
  Exists    : Boolean;       { True si le fichier a ete trouve }
  TopicCnt  : Integer;       { Nombre de topics decouverts }
  ByteSize  : LongInt;       { Taille en octets }
 End;

 { Description d'un topic decouvert dans un RTF }
 TTopic = Record
  Context   : TStr80;        { Contexte # (peut etre vide) }
  Title     : TStr80;        { Titre $ (peut etre vide) }
  Browse    : TStr80;        { Sequence + }
  BuildTag  : TStr80;        { Tag * }
  FileIdx   : Integer;       { Index dans la table des fichiers }
  Offset    : LongInt;       { Position dans le |TOPIC genere }
  Size      : LongInt;       { Taille du contenu RTF }
  KeyStart  : Integer;       { Premier mot-cle (index dans Keywords) }
  KeyCount  : Integer;       { Nombre de mots-cles K }
 End;

 { Entree [MAP] : symbole numerique vers contexte }
 TMapEntry = Record
  Name      : TStr80;        { Nom symbolique (ex: IDH_INDEX) }
  Value     : LongInt;       { Valeur numerique }
  Resolved  : Boolean;       { True si reference un topic existant }
 End;

 { Entree [ALIAS] }
 TAliasEntry = Record
  Source    : TStr80;
  Target    : TStr80;
 End;

 { Mot-cle K (ou A) }
 TKeyword = Record
  Text      : TStr80;        { Mot-cle }
  TopicIdx  : Integer;       { Topic associe }
  Kind      : Char;          { 'K' ou 'A' (demande 277) }
 End;

 { Fenetre de [WINDOWS] (enregistrement WINDOW de |SYSTEM) }
 TWinDef = Record
  Name      : TStr80;        { nom (8 caracteres au plus) }
  Caption   : TStr80;        { titre (50 caracteres au plus) }
  Flags     : Word;          { champs valides (WSYSFLAG_*) }
  X,Y,W,H   : Integer;       { position et taille (0..1023) }
  Maximize  : Integer;
  Rgb       : LongInt;       { couleur de la zone defilante }
  RgbNsr    : LongInt;       { couleur de la zone fixe }
 End;

 PByteArr = ^TByteArr;
 TByteArr = Array[0..0] Of Byte;

 { Entree d'un B-arbre en construction : cle puis donnees, a la suite
   dans BtPool }
 TBtEnt = Record
  Ofs   : LongInt;           { debut de l'entree dans BtPool }
  KLen  : LongInt;           { longueur de la cle }
  TLen  : LongInt;           { longueur totale (cle + donnees) }
 End;
 PBtEntArr = ^TBtEntArr;
 TBtEntArr = Array[0..0] Of TBtEnt;

 { En-tete .HLP }
 THelpHeader = Record
  Magic     : LongInt;       { 0x00035F3F }
  DirStart  : LongInt;       { Offset de l'en-tete du fichier interne 'directory' }
  FreeChain : LongInt;       { -1 si aucun bloc libre }
  EOFOfs    : LongInt;       { Taille totale du fichier }
 End;

 { En-tete d'un fichier interne dans le container WinHelp }
 TFileHeader = Record
  ReservedSpace : LongInt;   { Espace reserve (taille des donnees + 9) }
  UsedSpace     : LongInt;   { Espace utilise par les donnees }
  FileFlags     : Byte;      { 4 = en lecture seule normal }
 End;

 { En-tete d'une page B-tree }
 TBTreeHeader = Record
  Magic         : Word;      { 0x293B }
  Flags         : Word;      { 0x0402 = directory file }
  PageSize      : Word;      { 0x0400 = 1024 }
  Structure     : Array[1..16] Of Char; { Description structure (ex: 'z4') }
  MustBeZero    : Word;
  PageSplits    : Word;
  RootPage      : Word;
  MustBeNegOne  : Word;      { 0xFFFF }
  TotalPages    : Word;
  NLevels       : Word;
  TotalEntries  : LongInt;
 End;

Var
 { ----- Options en ligne de commande ----- }
 OptCompileAll  : Boolean;   { /A : compiler tous les topics }
 OptCleanTmp    : Boolean;   { /C : supprimer fichiers temporaires }
 OptStopOnError : Boolean;   { /E : arret a la premiere erreur }
 OptMakeLog     : Boolean;   { /L : generer un fichier .LOG }
 OptMoreInfo    : Boolean;   { /M : informations supplementaires }
 OptNoCompress  : Boolean;   { /N : pas de compression }
 OptKeepTmp     : Boolean;   { /P : conserver les fichiers intermediaires }
 OptQuiet       : Boolean;   { /Q : mode silencieux }
 OptStats       : Boolean;   { /T : statistiques de compilation }
 OptVerbose     : Boolean;   { /V : mode verbeux }

 { ----- Fichiers et chemins ----- }
 HpjPath        : TStr255;
 HpjDir         : TStr255;
 HlpPath        : TStr255;
 LogPath        : TStr255;
 ErrPath        : TStr255;

 { ----- Sortie ----- }
 LogF           : Text;
 LogOpen        : Boolean;
 ErrF           : Text;
 ErrOpen        : Boolean;
 HlpF           : File;
 HlpOpen        : Boolean;

 { ----- Donnees du projet ----- }
 ProjTitle      : TStr255;
 ProjCopyright  : TStr255;
 ProjCompress   : Boolean;
 ProjContents   : TStr80;
 ProjReport     : Boolean;
 ProjWarn       : Integer;   { Niveau warning (1..3) }
 ProjLang       : LongInt;
 ProjOldKey     : Boolean;
 ProjBmRoot     : TStr255;
 ProjRoot       : TStr255;
 ProjIcon       : TStr80;

 RtfFiles       : Array[1..MAX_FILES]   Of TRtfFile;
 NumRtfFiles    : Integer;

 Topics         : Array[1..MAX_TOPICS]  Of TTopic;
 NumTopics      : Integer;

 MapEntries     : Array[1..MAX_MAP]     Of TMapEntry;
 NumMapEntries  : Integer;

 Aliases        : Array[1..MAX_ALIAS]   Of TAliasEntry;
 NumAliases     : Integer;

 BitmapPaths    : Array[1..MAX_BITMAPS] Of TStr255;
 NumBitmaps     : Integer;

 ConfigMacros   : Array[1..MAX_CONFIG]  Of TStr255;
 NumConfig      : Integer;

 Keywords       : Array[1..MAX_KEYS]    Of TKeyword;
 NumKeywords    : Integer;

 { ----- Compteurs et statistiques ----- }
 ErrorCount     : Integer;
 WarnCount      : Integer;
 CtxResolved    : Integer;
 CtxUnresolved  : Integer;
 TotalRtfBytes  : LongInt;
 OutputBytes    : LongInt;
 TopicRawBytes  : LongInt;   { Taille |TOPIC avant compression }
 TopicCompBytes : LongInt;   { Taille |TOPIC apres compression }
 CompressUsed   : Boolean;   { True si LZ77 reellement applique }
 StartTimeHi    : Word;
 StartTimeLo    : Word;
 StartDateLo    : Word;
 StartDateHi    : Word;
 StartTicks     : LongInt;

 { ----- Demande 277 : version, WinHelp 4, index ----- }
 OptHelpVer     : Integer;   { /W30 /W31 /W4 : 0 = non precise }
 HelpVer        : Integer;   { version produite : HV_30, HV_31, HV_40 }
 ProjVersion    : Integer;   { VERSION= du projet (0 = absent) }
 ProjHCW        : Boolean;   { HCW= : projet de Help Workshop }
 ProjCitation   : TStr255;   { CITATION= }
 ProjCnt        : TStr80;    { CNT= }
 ProjLcid       : Array[1..3] Of LongInt; { LCID= }
 ProjLcidSet    : Boolean;
 ProjCharset    : LongInt;   { CHARSET= }
 ProjCharsetSet : Boolean;
 ProjDefFont    : TStr80;    { DEFFONT= nom }
 ProjDefFontSz  : LongInt;   {          taille en points }
 ProjDefFontCs  : LongInt;   {          jeu de caracteres }
 ProjIndexSep   : TStr80;    { INDEX_SEPARATORS= }
 Win4Options    : Integer;   { options propres a WinHelp 4 vues }
 WinDefs        : Array[1..MAX_WINDOWS] Of TWinDef;
 NumWinDefs     : Integer;
 CntLines       : Array[1..MAX_CNT] Of TStr255;
 NumCntLines    : Integer;
 CntName        : TStr80;    { nom du .CNT (enregistrement CNT) }
 CntPath        : TStr255;   { chemin du .CNT ecrit ou verifie }
 CntWritten     : Boolean;
 CntBooks       : Integer;
 CntTopics      : Integer;
 ContentsIdx    : Integer;   { topic de CONTENTS= (0 = aucun) }
 NumKwUnique    : Integer;   { mots-cles K distincts }
 NumAwUnique    : Integer;   { mots-cles A distincts }
 KwLeafPages    : Integer;   { pages feuilles de |KWBTREE }
 KwLevels       : Integer;   { niveaux de |KWBTREE }
 TopicOffsets   : Array[1..MAX_TOPICS] Of LongInt; { TOPICOFFSET }

{ ============================================================
  UTILITAIRES GENERIQUES
  ============================================================ }

Function UpStr(Const S:TStr255):TStr255;
Var I:Integer; R:TStr255;
Begin
 R:=S;
 For I:=1 To Length(R) Do
  If(R[I]>='a')And(R[I]<='z')Then R[I]:=Chr(Ord(R[I])-32);
 UpStr:=R;
End;

Function Trim(Const S:TStr255):TStr255;
Var I,J:Integer;
Begin
 I:=1;
 While(I<=Length(S))And(S[I] In [' ',#9,#13,#10])Do Inc(I);
 J:=Length(S);
 While(J>=I)And(S[J] In [' ',#9,#13,#10])Do Dec(J);
 If J<I Then Trim:='' Else Trim:=Copy(S,I,J-I+1);
End;

Function StrToInt(Const S:TStr255;Var OK:Boolean):LongInt;
Var V,Sign:LongInt; I:Integer; T:TStr255;
Begin
 T:=Trim(S); V:=0; Sign:=1; OK:=False;
 If T='' Then Begin StrToInt:=0; Exit; End;
 I:=1;
 If T[I]='-' Then Begin Sign:=-1; Inc(I); End
 Else If T[I]='+' Then Inc(I);
 If(I<=Length(T))And(T[I]='$')Then Begin
  Inc(I);
  While I<=Length(T) Do Begin
   Case T[I] Of
    '0'..'9': V:=V*16+Ord(T[I])-Ord('0');
    'A'..'F': V:=V*16+Ord(T[I])-Ord('A')+10;
    'a'..'f': V:=V*16+Ord(T[I])-Ord('a')+10;
   Else
    Begin StrToInt:=0; Exit; End;
   End;
   Inc(I);
  End;
  OK:=True; StrToInt:=V*Sign; Exit;
 End;
 While I<=Length(T) Do Begin
  If(T[I]<'0')Or(T[I]>'9')Then Begin StrToInt:=0; Exit; End;
  V:=V*10+Ord(T[I])-Ord('0');
  Inc(I);
 End;
 OK:=True;
 StrToInt:=V*Sign;
End;

Function IntToStr(N:LongInt):TStr80;
Var S:TStr80;
Begin
 Str(N,S);
 IntToStr:=S;
End;

Function ExtractFileDir(Const Path:TStr255):TStr255;
Var I:Integer;
Begin
 For I:=Length(Path) DownTo 1 Do
  If(Path[I]='\')Or(Path[I]='/')Or(Path[I]=':')Then Begin
   ExtractFileDir:=Copy(Path,1,I);
   Exit;
  End;
 ExtractFileDir:='';
End;

Function ExtractFileName(Const Path:TStr255):TStr255;
Var I:Integer;
Begin
 For I:=Length(Path) DownTo 1 Do
  If(Path[I]='\')Or(Path[I]='/')Or(Path[I]=':')Then Begin
   ExtractFileName:=Copy(Path,I+1,Length(Path)-I);
   Exit;
  End;
 ExtractFileName:=Path;
End;

Function ChangeExt(Const Path:TStr255;Const NewExt:TStr80):TStr255;
Var I,DotPos,SlashPos:Integer;
Begin
 DotPos:=0; SlashPos:=0;
 For I:=Length(Path) DownTo 1 Do Begin
  If(Path[I]='\')Or(Path[I]='/')Or(Path[I]=':')Then Begin
   SlashPos:=I; Break;
  End;
  If(Path[I]='.')And(DotPos=0)Then DotPos:=I;
 End;
 If(DotPos=0)Or(DotPos<SlashPos)Then
  ChangeExt:=Path+NewExt
 Else
  ChangeExt:=Copy(Path,1,DotPos-1)+NewExt;
End;

Function FileExists(Const Path:TStr255):Boolean;
Var F:File; OldFM:Byte;
Begin
 OldFM:=FileMode; FileMode:=0;
 Assign(F,Path);
 {$I-} Reset(F,1); {$I+}
 If IOResult=0 Then Begin
  Close(F);
  FileMode:=OldFM;
  FileExists:=True;
 End Else Begin
  FileMode:=OldFM;
  FileExists:=False;
 End;
End;

Function ResolvePath(Const Name:TStr255;Const BaseDir:TStr255):TStr255;
Var Try1:TStr255;
Begin
 If FileExists(Name) Then Begin ResolvePath:=Name; Exit; End;
 Try1:=BaseDir+Name;
 If FileExists(Try1) Then Begin ResolvePath:=Try1; Exit; End;
 If(ProjRoot<>'')Then Begin
  Try1:=ProjRoot+Name;
  If FileExists(Try1) Then Begin ResolvePath:=Try1; Exit; End;
 End;
 ResolvePath:=Name;
End;

{ ============================================================
  GESTION DES MESSAGES / LOG / ERREURS
  ============================================================ }

Procedure Emit(Const S:TStr255);
Begin
 If Not OptQuiet Then WriteLn(S);
 If LogOpen Then WriteLn(LogF,S);
End;

Procedure EmitVerbose(Const S:TStr255);
Begin
 If OptVerbose Or OptMoreInfo Then Emit(S);
End;

Procedure EmitWarning(Code:Integer;Const Msg:TStr255);
Var S:TStr255;
Begin
 Inc(WarnCount);
 S:='HC W'+IntToStr(Code)+': '+Msg;
 WriteLn(S);
 If LogOpen Then WriteLn(LogF,S);
 If ErrOpen Then WriteLn(ErrF,S);
End;

Procedure EmitError(Code:Integer;Const Msg:TStr255);
Var S:TStr255;
Begin
 Inc(ErrorCount);
 S:='HC E'+IntToStr(Code)+': '+Msg;
 WriteLn(S);
 If LogOpen Then WriteLn(LogF,S);
 If ErrOpen Then WriteLn(ErrF,S);
 If OptStopOnError Then Begin
  WriteLn('HC : compilation interrompue (/E).');
  If LogOpen Then Close(LogF);
  If ErrOpen Then Close(ErrF);
  If HlpOpen Then Close(HlpF);
  Halt(2);
 End;
End;

Procedure OpenLogs;
Begin
 If OptMakeLog Then Begin
  Assign(LogF,LogPath);
  {$I-} Rewrite(LogF); {$I+}
  If IOResult=0 Then Begin
   LogOpen:=True;
   WriteLn(LogF,'Microsoft Help Compiler clone (HC) v',HC_VERSION);
   WriteLn(LogF,'Projet: ',HpjPath);
   WriteLn(LogF,'-----------------------------------------');
  End;
 End;
 Assign(ErrF,ErrPath);
 {$I-} Rewrite(ErrF); {$I+}
 If IOResult=0 Then ErrOpen:=True;
End;

Procedure CloseLogs;
Begin
 If LogOpen Then Begin
  WriteLn(LogF,'-----------------------------------------');
  WriteLn(LogF,'Erreurs: ',ErrorCount,'  Avertissements: ',WarnCount);
  Close(LogF);
  LogOpen:=False;
 End;
 If ErrOpen Then Begin
  Close(ErrF);
  ErrOpen:=False;
  { Effacer .ERR si vide et qu'il n'y a pas eu d'erreur }
  If(ErrorCount=0)And(WarnCount=0)Then Begin
   Assign(ErrF,ErrPath);
   {$I-} Erase(ErrF); {$I+}
   If IOResult<>0 Then; { ignore }
  End;
 End;
End;

{ ============================================================
  TIMING ET STATISTIQUES
  ============================================================ }

Procedure GetNowTicks(Var Ticks:LongInt);
Var H,M,S,Sec100:Word;
Begin
 GetTime(H,M,S,Sec100);
 Ticks:=LongInt(H)*360000+LongInt(M)*6000+LongInt(S)*100+Sec100;
End;

Function ElapsedSeconds:Real;
Var Now:LongInt;
Begin
 GetNowTicks(Now);
 If Now<StartTicks Then Now:=Now+LongInt(24)*360000;
 ElapsedSeconds:=(Now-StartTicks)/100.0;
End;

Function DosNow:LongInt;
Var Y,Mo,D,DOW,H,Mi,S,SS:Word;
    R:LongInt;
Begin
 GetDate(Y,Mo,D,DOW);
 GetTime(H,Mi,S,SS);
 { Encodage time_t simplifie : secondes depuis 1980-01-01 }
 R:=(LongInt(Y)-1980)*31536000;
 R:=R+(LongInt(Mo)-1)*2592000;
 R:=R+(LongInt(D)-1)*86400;
 R:=R+LongInt(H)*3600+LongInt(Mi)*60+S;
 DosNow:=R;
End;

{ ============================================================
  PARSEUR DE FICHIER .HPJ (format INI)
  ============================================================ }

Function StripComment(Const Line:TStr255):TStr255;
Var I:Integer; InQ:Boolean;
Begin
 InQ:=False;  { demande 277 : ';' entre guillemets (INDEX_SEPARATORS=";,") }
 For I:=1 To Length(Line) Do Begin
  If Line[I]='"' Then InQ:=Not InQ;
  If(Line[I]=';')And Not InQ Then Begin
   StripComment:=Copy(Line,1,I-1);
   Exit;
  End;
 End;
 StripComment:=Line;
End;

Procedure SplitKV(Const Line:TStr255;Var Key,Val:TStr255);
Var I,P:Integer;
Begin
 P:=0;
 For I:=1 To Length(Line) Do
  If Line[I]='=' Then Begin P:=I; Break; End;
 If P=0 Then Begin
  Key:=Trim(Line);
  Val:='';
 End Else Begin
  Key:=Trim(Copy(Line,1,P-1));
  Val:=Trim(Copy(Line,P+1,Length(Line)-P));
 End;
End;

{ ---- Demande 277 : petites analyses des options de WinHelp 4 ---- }

{ Nombre decimal, $hexadecimal ou 0xhexadecimal }
Function ParseNum(Const S:TStr255;Var OK:Boolean):LongInt;
Var T:TStr255;
Begin
 T:=Trim(S);
 If(Length(T)>2)And(T[1]='0')And((T[2]='x')Or(T[2]='X'))Then
  T:='$'+Copy(T,3,Length(T)-2);
 ParseNum:=StrToInt(T,OK);
End;

{ Jusqu'a Max nombres separes par des espaces ou des virgules }
Procedure ParseNumList(Const S:TStr255;Var A:Array Of LongInt;Max:Integer);
Var I,N:Integer; W:TStr255; OK:Boolean;
Begin
 For I:=0 To Max-1 Do A[I]:=0;
 N:=0; W:='';
 For I:=1 To Length(S)+1 Do
  If(I>Length(S))Or(S[I]=' ')Or(S[I]=',')Or(S[I]=#9)Then Begin
   If(W<>'')And(N<Max)Then Begin
    A[N]:=ParseNum(W,OK);
    Inc(N);
   End;
   W:='';
  End Else W:=W+S[I];
End;

{ Retire les guillemets qui entourent une valeur }
Function Unquote(Const S:TStr255):TStr255;
Var T:TStr255;
Begin
 T:=Trim(S);
 If(Length(T)>=2)And(T[1]='"')And(T[Length(T)]='"')Then
  T:=Copy(T,2,Length(T)-2);
 Unquote:=T;
End;

{ VERSION= ou /Wnn : 3.0, 3.1 ou 4 -> HV_30, HV_31, HV_40 (0 si invalide) }
Function ParseHelpVer(Const S:TStr255):Integer;
Var T:TStr255;
Begin
 T:=Trim(S);
 If(T='30')Or(T='3.0')Or(T='3.00')Then ParseHelpVer:=HV_30
 Else If(T='3')Or(T='31')Or(T='3.1')Or(T='3.10')Then ParseHelpVer:=HV_31
 Else If(T='4')Or(T='40')Or(T='4.0')Or(T='4.00')Or(T='95')Then ParseHelpVer:=HV_40
 Else ParseHelpVer:=0;
End;

{ DEFFONT=nom,taille,jeu de caracteres }
Procedure ParseDefFont(Const S:TStr255);
Var P:Integer; R:TStr255; OK:Boolean;
Begin
 ProjDefFontSz:=8; ProjDefFontCs:=0;
 R:=S; P:=Pos(',',R);
 If P=0 Then Begin ProjDefFont:=Unquote(R); Exit; End;
 ProjDefFont:=Unquote(Copy(R,1,P-1));
 R:=Copy(R,P+1,Length(R)-P);
 P:=Pos(',',R);
 If P=0 Then Begin ProjDefFontSz:=ParseNum(R,OK); Exit; End;
 ProjDefFontSz:=ParseNum(Copy(R,1,P-1),OK);
 ProjDefFontCs:=ParseNum(Copy(R,P+1,Length(R)-P),OK);
End;

{ Decoupe Val aux virgules qui ne sont ni entre guillemets ni entre
  parentheses ; renvoie le champ numero Idx (0 = premier) }
Function WinField(Const Val:TStr255;Idx:Integer):TStr255;
Var I,N,Depth:Integer; InQ:Boolean; R:TStr255;
Begin
 N:=0; Depth:=0; InQ:=False; R:='';
 For I:=1 To Length(Val) Do Begin
  If(Val[I]='"')Then InQ:=Not InQ;
  If Not InQ Then Begin
   If Val[I]='(' Then Inc(Depth);
   If Val[I]=')' Then Dec(Depth);
  End;
  If(Val[I]=',')And(Not InQ)And(Depth=0)Then Begin
   If N=Idx Then Begin WinField:=Trim(R); Exit; End;
   Inc(N); R:='';
  End Else R:=R+Val[I];
 End;
 If N=Idx Then WinField:=Trim(R) Else WinField:='';
End;

{ (a,b,c) -> champs ; renvoie le nombre de champs lus et Valid[k] }
Procedure ParseTuple(Const S:TStr255;Var V:Array Of LongInt;
                     Var Valid:Array Of Boolean;Max:Integer);
Var I,N:Integer; T,W:TStr255; OK:Boolean;
Begin
 For I:=0 To Max-1 Do Begin V[I]:=0; Valid[I]:=False; End;
 T:=Trim(S);
 If(Length(T)>=2)And(T[1]='(')Then T:=Copy(T,2,Length(T)-1);
 If(Length(T)>=1)And(T[Length(T)]=')')Then T:=Copy(T,1,Length(T)-1);
 N:=0; W:='';
 For I:=1 To Length(T)+1 Do
  If(I>Length(T))Or(T[I]=',')Then Begin
   If N<Max Then Begin
    W:=Trim(W);
    If W<>'' Then Begin V[N]:=ParseNum(W,OK); Valid[N]:=OK; End;
   End;
   Inc(N); W:='';
  End Else W:=W+T[I];
End;

{ [WINDOWS] : nom = "titre", (x,y,largeur,hauteur), etat, (r,g,b),
  (r,g,b), au-dessus (1, ou f1 f2 f3 de Help Workshop) }
Procedure HandleWindows(Const Line:TStr255);
Var Key,Val,F:TStr255; V:Array[0..3] Of LongInt; Ok4:Array[0..3] Of Boolean;
    W:TWinDef; OK:Boolean; N:LongInt;
Begin
 SplitKV(Line,Key,Val);
 If Key='' Then Exit;
 If NumWinDefs>=MAX_WINDOWS Then Begin
  EmitWarning(1103,'Trop de fenetres dans [WINDOWS]: '+Key);
  Exit;
 End;
 FillChar(W,SizeOf(W),0);
 W.Name:=Copy(Key,1,8);
 W.Flags:=$0001 Or $0002;                         { type et nom }
 F:=WinField(Val,0);
 If F<>'' Then Begin W.Caption:=Copy(Unquote(F),1,50); W.Flags:=W.Flags Or $0004; End;
 F:=WinField(Val,1);
 If F<>'' Then Begin
  ParseTuple(F,V,Ok4,4);
  W.X:=V[0]; W.Y:=V[1]; W.W:=V[2]; W.H:=V[3];
  If Ok4[0] Then W.Flags:=W.Flags Or $0008;
  If Ok4[1] Then W.Flags:=W.Flags Or $0010;
  If Ok4[2] Then W.Flags:=W.Flags Or $0020;
  If Ok4[3] Then W.Flags:=W.Flags Or $0040;
 End;
 F:=WinField(Val,2);
 If F<>'' Then Begin
  W.Maximize:=ParseNum(F,OK);
  If OK Then W.Flags:=W.Flags Or $0080;
 End;
 F:=WinField(Val,3);
 If F<>'' Then Begin
  ParseTuple(F,V,Ok4,3);
  W.Rgb:=(V[0] And $FF) Or ((V[1] And $FF) Shl 8) Or ((V[2] And $FF) Shl 16);
  W.Flags:=W.Flags Or $0100;
 End;
 F:=WinField(Val,4);
 If F<>'' Then Begin
  ParseTuple(F,V,Ok4,3);
  W.RgbNsr:=(V[0] And $FF) Or ((V[1] And $FF) Shl 8) Or ((V[2] And $FF) Shl 16);
  W.Flags:=W.Flags Or $0200;
 End;
 F:=UpStr(WinField(Val,5));
 If F<>'' Then Begin
  If F[1]='F' Then Begin
   N:=ParseNum(Copy(F,2,Length(F)-1),OK);
   If(N And 1)<>0 Then W.Flags:=W.Flags Or $0400;  { au-dessus }
   If(N And 2)<>0 Then W.Flags:=W.Flags Or $0800;  { hauteur automatique (WinHelp 4) }
  End Else If ParseNum(F,OK)<>0 Then W.Flags:=W.Flags Or $0400;
 End;
 Inc(NumWinDefs);
 WinDefs[NumWinDefs]:=W;
End;

{ [CONTENTS] (extension d'OS2-Zero) : lignes du fichier .CNT }
Procedure HandleContents(Const Line:TStr255);
Begin
 If NumCntLines>=MAX_CNT Then Begin
  EmitWarning(1104,'Trop de lignes dans [CONTENTS]');
  Exit;
 End;
 Inc(NumCntLines);
 CntLines[NumCntLines]:=Trim(Line);
End;

Procedure HandleOptions(Const Key,Val:TStr255);
Var U:TStr255; OK:Boolean; V:LongInt;
Begin
 U:=UpStr(Key);
 If U='TITLE' Then ProjTitle:=Val
 Else If U='COPYRIGHT' Then ProjCopyright:=Val
 Else If U='COMPRESS' Then Begin
  ProjCompress:=(UpStr(Val)='TRUE')Or(UpStr(Val)='YES')Or(Val='1')Or(UpStr(Val)='HIGH')Or(UpStr(Val)='MEDIUM');
  { Help Workshop : COMPRESS=12 Hall Zeck, 8 Zeck... (Zeck = LZ77 ;
    Hall, la compression de phrases, n'est pas faite) }
  If Pos('ZECK',UpStr(Val))>0 Then ProjCompress:=True;
  V:=ParseNum(Copy(Val,1,Pos(' ',Val+' ')-1),OK);
  If OK And(V>0)Then ProjCompress:=True;
 End
 Else If U='CONTENTS' Then ProjContents:=Val
 Else If U='REPORT' Then ProjReport:=(UpStr(Val)='ON')Or(UpStr(Val)='YES')Or(Val='1')
 Else If U='WARNING' Then Begin
  V:=StrToInt(Val,OK);
  If OK Then ProjWarn:=V Else EmitWarning(1100,'WARNING= valeur invalide: '+Val);
 End
 Else If U='LANGUAGE' Then ProjLang:=StrToInt(Val,OK)
 Else If U='OLDKEYPHRASE' Then ProjOldKey:=(UpStr(Val)='YES')Or(Val='1')
 Else If U='BMROOT' Then ProjBmRoot:=Val
 Else If U='ROOT' Then ProjRoot:=Val
 Else If U='ICON' Then ProjIcon:=Val
 { ----- demande 277 : version et options de WinHelp 4 ----- }
 Else If U='VERSION' Then Begin
  ProjVersion:=ParseHelpVer(Val);
  If ProjVersion=0 Then EmitWarning(1100,'VERSION= valeur invalide (3.0, 3.1 ou 4): '+Val);
 End
 Else If U='HCW' Then ProjHCW:=True
 Else If U='CITATION' Then ProjCitation:=Val
 Else If U='CNT' Then Begin ProjCnt:=Val; Inc(Win4Options); End
 Else If U='LCID' Then Begin
  ParseNumList(Val,ProjLcid,3);
  ProjLcidSet:=True; Inc(Win4Options);
 End
 Else If U='CHARSET' Then Begin
  ProjCharset:=ParseNum(Val,OK);
  ProjCharsetSet:=OK; Inc(Win4Options);
  If Not OK Then EmitWarning(1100,'CHARSET= valeur invalide: '+Val);
 End
 Else If U='DEFFONT' Then Begin
  ParseDefFont(Val); Inc(Win4Options);
 End
 Else If U='INDEX_SEPARATORS' Then Begin
  ProjIndexSep:=Unquote(Val); Inc(Win4Options);
 End
 Else If(U='ERRORLOG')Or(U='HLP')Or(U='OPTCDROM')Or(U='MAPFONTSIZE')Or
        (U='REPLACE')Or(U='FORCEFONT')Or(U='MULTIKEY')Or
        (U='DBCS')Or(U='TMPDIR')Or(U='NOTES')Or(U='FTS')Or
        (U='PREFIX')Or(U='REVISIONS')Then { reconnu, valeur conservee globalement non requise }
 Else
  EmitWarning(1101,'Option [OPTIONS] inconnue: '+Key);
End;

Procedure HandleFiles(Const Line:TStr255);
Var Name:TStr255;
Begin
 Name:=Trim(Line);
 If Name='' Then Exit;
 If NumRtfFiles>=MAX_FILES Then Begin
  EmitError(ERR_BAD_SECTION,'Trop de fichiers dans [FILES]');
  Exit;
 End;
 Inc(NumRtfFiles);
 RtfFiles[NumRtfFiles].Name:=Name;
 RtfFiles[NumRtfFiles].FullPath:=ResolvePath(Name,HpjDir);
 RtfFiles[NumRtfFiles].Exists:=FileExists(RtfFiles[NumRtfFiles].FullPath);
 RtfFiles[NumRtfFiles].TopicCnt:=0;
 RtfFiles[NumRtfFiles].ByteSize:=0;
 If Not RtfFiles[NumRtfFiles].Exists Then
  EmitError(ERR_RTF_NOTFOUND,'Fichier RTF introuvable: '+Name);
End;

Procedure HandleMap(Const Line:TStr255);
Var Key,Val:TStr255; OK:Boolean; V:LongInt; I:Integer;
Begin
 SplitKV(Line,Key,Val);
 If(Key='')Or(Val='')Then Exit;
 V:=StrToInt(Val,OK);
 If Not OK Then Begin
  EmitError(ERR_BAD_MAP,'Valeur [MAP] invalide pour '+Key+': '+Val);
  Exit;
 End;
 For I:=1 To NumMapEntries Do
  If UpStr(MapEntries[I].Name)=UpStr(Key) Then Begin
   EmitWarning(ERR_DUP_CONTEXT,'Contexte duplique dans [MAP]: '+Key);
   MapEntries[I].Value:=V;
   Exit;
  End;
 If NumMapEntries>=MAX_MAP Then Begin
  EmitError(ERR_BAD_MAP,'Trop d''entrees dans [MAP]');
  Exit;
 End;
 Inc(NumMapEntries);
 MapEntries[NumMapEntries].Name:=Key;
 MapEntries[NumMapEntries].Value:=V;
 MapEntries[NumMapEntries].Resolved:=False;
End;

Procedure HandleAlias(Const Line:TStr255);
Var Key,Val:TStr255;
Begin
 SplitKV(Line,Key,Val);
 If(Key='')Or(Val='')Then Exit;
 If NumAliases>=MAX_ALIAS Then Exit;
 Inc(NumAliases);
 Aliases[NumAliases].Source:=Key;
 Aliases[NumAliases].Target:=Val;
End;

Procedure HandleBitmaps(Const Line:TStr255);
Begin
 If NumBitmaps>=MAX_BITMAPS Then Exit;
 Inc(NumBitmaps);
 BitmapPaths[NumBitmaps]:=ResolvePath(Trim(Line),HpjDir);
 If Not FileExists(BitmapPaths[NumBitmaps]) Then
  EmitWarning(1200,'Bitmap introuvable: '+Line);
End;

Procedure HandleConfig(Const Line:TStr255);
Begin
 If NumConfig>=MAX_CONFIG Then Exit;
 Inc(NumConfig);
 ConfigMacros[NumConfig]:=Trim(Line);
End;

Procedure ReadHPJ(Const Path:TStr255);
Var F:Text; Line,Raw:TStr255; Section:TStr80; SecU:TStr80;
    P:Integer;
Begin
 EmitVerbose('Lecture du projet '+Path+'...');
 Assign(F,Path);
 {$I-} Reset(F); {$I+}
 If IOResult<>0 Then Begin
  EmitError(ERR_HPJ_NOTFOUND,'Impossible d''ouvrir le projet: '+Path);
  Halt(2);
 End;
 Section:=''; SecU:='';
 While Not Eof(F) Do Begin
  ReadLn(F,Raw);
  Line:=Trim(StripComment(Raw));
  If Line='' Then Continue;
  If(Line[1]='[')And(Line[Length(Line)]=']')Then Begin
   Section:=Copy(Line,2,Length(Line)-2);
   SecU:=UpStr(Section);
   EmitVerbose('  Section ['+Section+']');
   Continue;
  End;
  If SecU='OPTIONS' Then Begin
   SplitKV(Line,Raw,Line);  { reuse: Raw=key, Line=val }
   HandleOptions(Raw,Line);
  End
  Else If SecU='FILES' Then HandleFiles(Line)
  Else If SecU='MAP' Then HandleMap(Line)
  Else If SecU='ALIAS' Then HandleAlias(Line)
  Else If SecU='BITMAPS' Then HandleBitmaps(Line)
  Else If SecU='CONFIG' Then HandleConfig(Line)
  Else If SecU='WINDOWS' Then HandleWindows(Line)
  Else If SecU='CONTENTS' Then HandleContents(Trim(Raw)) { ';' garde dans les titres }
  Else If SecU='BAGGAGE' Then  { reconnu, ignore }
  Else If SecU='' Then
   EmitWarning(ERR_BAD_SECTION,'Donnees hors-section ignorees: '+Line)
  Else
   EmitWarning(ERR_BAD_SECTION,'Section inconnue ['+Section+']');
 End;
 Close(F);
 EmitVerbose('Projet lu: '+IntToStr(NumRtfFiles)+' fichier(s), '+
             IntToStr(NumMapEntries)+' map(s).');
End;

{ ============================================================
  SCANNEUR RTF : extraction des topics et footnotes
  ============================================================ }

{ Format Word/WinHelp :
    Chaque topic commence par un footnote special :
      \footnote # ContextString    -> contexte
      \footnote $ TitleString      -> titre
      \footnote K Keyword1;Keyword2 -> mots-cles
      \footnote + BrowseSeq        -> sequence parcours
      \footnote * BuildTag         -> tag de build
    Les topics sont separes par \page                            }

Procedure AddTopic(Var T:TTopic);
Begin
 If NumTopics>=MAX_TOPICS Then Begin
  EmitError(ERR_BAD_RTF,'Trop de topics (>'+IntToStr(MAX_TOPICS)+')');
  Exit;
 End;
 Inc(NumTopics);
 Topics[NumTopics]:=T;
End;

Procedure ResetTopic(Var T:TTopic;FileIdx:Integer);
Begin
 T.Context:=''; T.Title:=''; T.Browse:=''; T.BuildTag:='';
 T.FileIdx:=FileIdx; T.Offset:=0; T.Size:=0;
 T.KeyStart:=NumKeywords+1; T.KeyCount:=0;
End;

{ Texte complet de la derniere note lue (une liste de mots-cles peut
  depasser 255 caracteres) : FnBuf[FnStart..FnLen] (demande 277) }
Const FN_MAX = 8192;
Var FnBuf:Array[1..FN_MAX] Of Char;
    FnLen,FnStart:Integer;

Procedure AddKeywordList(Var T:TTopic;Kind:Char);
Var I:Integer; S:TStr255;
Begin
 I:=FnStart;
 S:='';
 While I<=FnLen+1 Do Begin
  If(I>FnLen)Or(FnBuf[I]=';')Then Begin
   S:=Trim(S);
   If(S<>'')And(NumKeywords<MAX_KEYS)Then Begin
    Inc(NumKeywords);
    Keywords[NumKeywords].Text:=S;
    Keywords[NumKeywords].TopicIdx:=NumTopics+1; { topic en cours, sera ajoute apres }
    Keywords[NumKeywords].Kind:=Kind;
    Inc(T.KeyCount);
   End;
   S:='';
  End Else
   If Length(S)<255 Then S:=S+FnBuf[I];
  Inc(I);
 End;
End;

{ ---- Lecture du RTF caractere par caractere (demande 277) ----
  Un caractere peut etre remis (RtfUnget) : le mot de controle qui se
  termine par une barre inverse ou une accolade ne
  l'avale plus. RtfPos donne la position dans le fichier du prochain caractere a lire (topics de |TOPIC). }
Var RtfHasPend:Boolean;
    RtfPend:Char;
    RtfRead:LongInt;

Function RtfGet(Var F:Text;Var Ch:Char):Boolean;
Begin
 If RtfHasPend Then Begin
  Ch:=RtfPend; RtfHasPend:=False; RtfGet:=True; Exit;
 End;
 If Eof(F) Then Begin RtfGet:=False; Exit; End;
 Read(F,Ch);
 Inc(RtfRead);
 RtfGet:=True;
End;

Procedure RtfUnget(Ch:Char);
Begin
 RtfPend:=Ch; RtfHasPend:=True;
End;

Function RtfPos:LongInt;
Begin
 If RtfHasPend Then RtfPos:=RtfRead-1 Else RtfPos:=RtfRead;
End;

Function HexVal(Ch:Char):Integer;
Begin
 Case Ch Of
  '0'..'9': HexVal:=Ord(Ch)-Ord('0');
  'A'..'F': HexVal:=Ord(Ch)-Ord('A')+10;
  'a'..'f': HexVal:=Ord(Ch)-Ord('a')+10;
 Else HexVal:=-1;
 End;
End;

{ Lit ce qui suit '\' : un mot de controle (Wd, en minuscules, son
  parametre numerique et l'espace qui le termine sont consommes), ou un
  symbole (Sym) ; pour \'hh, Hx recoit le code du caractere. }
Procedure RtfCtl(Var F:Text;Var Wd:TStr80;Var Sym:Char;Var Hx:Integer);
Var Ch:Char; H1,H2:Integer;
Begin
 Wd:=''; Sym:=#0; Hx:=-1;
 If Not RtfGet(F,Ch) Then Exit;
 If((Ch>='a')And(Ch<='z'))Or((Ch>='A')And(Ch<='Z'))Then Begin
  While((Ch>='a')And(Ch<='z'))Or((Ch>='A')And(Ch<='Z'))Do Begin
   If Length(Wd)<32 Then Begin
    If(Ch>='A')And(Ch<='Z')Then Wd:=Wd+Chr(Ord(Ch)+32) Else Wd:=Wd+Ch;
   End;
   If Not RtfGet(F,Ch) Then Exit;
  End;
  If Ch='-' Then Begin
   If Not RtfGet(F,Ch) Then Exit;
  End;
  While(Ch>='0')And(Ch<='9')Do Begin
   If Not RtfGet(F,Ch) Then Exit;
  End;
  If Ch<>' ' Then RtfUnget(Ch);
 End Else Begin
  Sym:=Ch;
  If Ch='''' Then Begin
   H1:=-1; H2:=-1;
   If RtfGet(F,Ch) Then Begin
    H1:=HexVal(Ch);
    If H1<0 Then RtfUnget(Ch)
    Else If RtfGet(F,Ch) Then Begin
     H2:=HexVal(Ch);
     If H2<0 Then RtfUnget(Ch);
    End;
   End;
   If(H1>=0)And(H2>=0)Then Hx:=H1*16+H2
   Else If H1>=0 Then Hx:=H1;
  End;
 End;
End;

(* Recupere le texte d'un footnote RTF jusqu'au '}' fermant equilibre :
   mots de controle ignores, \'hh traduit, \{ \} \\ gardes. *)
Function ReadGroup(Var F:Text):TStr255;
Var Ch,Sym:Char; Depth,Hx:Integer; R:TStr255; Wd:TStr80; Done:Boolean;

 Procedure AddCh(C:Char);
 Begin
  If Length(R)<250 Then R:=R+C;
  If FnLen<FN_MAX Then Begin Inc(FnLen); FnBuf[FnLen]:=C; End;
 End;

Begin
 R:=''; Depth:=1; Done:=False; FnLen:=0;
 While Not Done Do Begin
  If Not RtfGet(F,Ch) Then Done:=True
  Else If Ch='\' Then Begin
   RtfCtl(F,Wd,Sym,Hx);
   If Hx>=0 Then AddCh(Chr(Hx))
   Else If(Sym='\')Or(Sym='{')Or(Sym='}')Then AddCh(Sym)
   Else If Sym='~' Then AddCh(' ')
   Else If Sym='_' Then AddCh('-')
   Else If Wd='tab' Then AddCh(' ');
   { autres mots de controle : ignores }
  End
  Else If Ch='{' Then Inc(Depth)
  Else If Ch='}' Then Begin
   Dec(Depth);
   If Depth<=0 Then Done:=True;
  End
  Else If(Ch<>#13)And(Ch<>#10)Then AddCh(Ch);
 End;
 ReadGroup:=Trim(R);
End;

Procedure ScanRTF(FileIdx:Integer);
Var F:Text; Ch,Sym,FN,RefCh:Char; Wd:TStr80; HasTopic:Boolean;
    T:TTopic; Body:TStr255; Hx:Integer; Sz:LongInt;
Begin
 If Not RtfFiles[FileIdx].Exists Then Exit;
 EmitVerbose('Scan: '+RtfFiles[FileIdx].Name);
 Assign(F,RtfFiles[FileIdx].FullPath);
 {$I-} Reset(F); {$I+}
 If IOResult<>0 Then Begin
  EmitError(ERR_RTF_NOTFOUND,'Echec ouverture RTF: '+RtfFiles[FileIdx].Name);
  Exit;
 End;
 RtfHasPend:=False; RtfRead:=0; RefCh:=' ';
 HasTopic:=False;
 ResetTopic(T,FileIdx);
 T.Offset:=0;
 While RtfGet(F,Ch) Do Begin
  If Ch='\' Then Begin
   RtfCtl(F,Wd,Sym,Hx);
   If Wd='page' Then Begin
    If HasTopic Then Begin
     T.Size:=RtfPos-T.Offset;
     AddTopic(T);
     HasTopic:=False;
    End;
    ResetTopic(T,FileIdx);
    T.Offset:=RtfPos;
    RefCh:=' ';
   End
   Else If Wd='footnote' Then Begin
    { Le caractere de reference de la note est celui qui precede
      \footnote (K suivi du groupe de la note, ou K en exposant) ;
      Word le repete au debut du texte de la note. A defaut, on prend
      le premier caractere du texte. }
    Body:=ReadGroup(F);
    FN:=' ';
    FnStart:=1;                       { debut du texte dans FnBuf }
    While(FnStart<=FnLen)And(FnBuf[FnStart] In [' ',#9])Do Inc(FnStart);
    If RefCh In ['#','$','K','A','+','*','!','>','@'] Then Begin
     FN:=RefCh;
     If(Length(Body)>=1)And(Body[1]=RefCh)Then Begin
      Body:=Trim(Copy(Body,2,Length(Body)-1));
      Inc(FnStart);
     End;
    End
    Else If(Length(Body)>=1)And(Body[1] In ['#','$','K','A','+','*','!','>','@'])Then Begin
     FN:=Body[1];
     Body:=Trim(Copy(Body,2,Length(Body)-1));
     Inc(FnStart);
    End;
    If(FN<>' ')Or(Body<>'')Then Begin
     HasTopic:=True;
     Case FN Of
      '#': T.Context:=Body;
      '$': T.Title:=Body;
      'K': AddKeywordList(T,'K');
      'A': AddKeywordList(T,'A');
      '+': T.Browse:=Body;
      '*': T.BuildTag:=Body;
     End;
    End;
    RefCh:=' ';
   End
   Else RefCh:=' ';
  End
  Else If(Ch='{')Or(Ch='}')Or(Ch=#13)Or(Ch=#10)Or(Ch=' ')Or(Ch=#9)Then
   { ne change pas le caractere de reference }
  Else RefCh:=Ch;
 End;
 Sz:=RtfPos;
 If HasTopic Then Begin
  T.Size:=Sz-T.Offset;
  AddTopic(T);
 End;
 Close(F);
 RtfFiles[FileIdx].ByteSize:=Sz;
 Inc(TotalRtfBytes,Sz);
 RtfFiles[FileIdx].TopicCnt:=NumTopics;
 EmitVerbose('  '+IntToStr(Sz)+' octets, topics cumules: '+IntToStr(NumTopics));
End;

{ ============================================================
  VERIFICATION : resoudre les contextes du [MAP]
  ============================================================ }

Procedure VerifyMap;
Var I,J:Integer; Found:Boolean;
Begin
 CtxResolved:=0; CtxUnresolved:=0;
 For I:=1 To NumMapEntries Do Begin
  Found:=False;
  For J:=1 To NumTopics Do
   If UpStr(Topics[J].Context)=UpStr(MapEntries[I].Name) Then Begin
    Found:=True; Break;
   End;
  MapEntries[I].Resolved:=Found;
  If Found Then Inc(CtxResolved)
  Else Begin
   Inc(CtxUnresolved);
   If OptCompileAll Then
    EmitWarning(1300,'Contexte [MAP] non reference: '+MapEntries[I].Name)
   Else
    EmitWarning(1301,'Contexte [MAP] introuvable: '+MapEntries[I].Name);
  End;
 End;
End;

{ ============================================================
  ECRITURE DU CONTAINER WINHELP 3.x
  ============================================================ }

Procedure WriteByte(B:Byte);
Begin
 BlockWrite(HlpF,B,1);
 Inc(OutputBytes);
End;

Procedure WriteWord(W:Word);
Begin
 BlockWrite(HlpF,W,2);
 Inc(OutputBytes,2);
End;

Procedure WriteLong(L:LongInt);
Begin
 BlockWrite(HlpF,L,4);
 Inc(OutputBytes,4);
End;

Procedure WriteAsciiZ(Const S:TStr255);
Var Z:Byte;
Begin
 If Length(S)>0 Then BlockWrite(HlpF,S[1],Length(S));
 Z:=0;
 BlockWrite(HlpF,Z,1);
 Inc(OutputBytes,Length(S)+1);
End;

Procedure WriteBytes(Var Buf;Count:LongInt);
Begin
 BlockWrite(HlpF,Buf,Count);
 Inc(OutputBytes,Count);
End;

{ En-tete d'un fichier interne : reserved + used + flags }
Procedure WriteFileHeader(DataSize:LongInt);
Var FH:TFileHeader;
Begin
 FH.ReservedSpace:=DataSize+9;
 FH.UsedSpace:=DataSize;
 FH.FileFlags:=4;
 BlockWrite(HlpF,FH,9);
 Inc(OutputBytes,9);
End;

{ ---- Tampon en memoire d'un fichier interne (demande 277) ----
  |SYSTEM, |KWDATA, |KWMAP, |TOMAP se construisent dans MB puis
  s'ecrivent d'un coup (en-tete de 9 octets + donnees). }
Const MB_SIZE = 262144;
Var MB:PByteArr;
    MBPos:LongInt;
    MBOver:Boolean;

Procedure MBReset;
Begin
 MBPos:=0;
End;

Procedure MBByte(B:Byte);
Begin
 If MBPos<MB_SIZE Then Begin MB^[MBPos]:=B; Inc(MBPos); End
 Else MBOver:=True;
End;

Procedure MBWord(W:LongInt);
Begin
 MBByte(W And $FF);
 MBByte((W Shr 8) And $FF);
End;

Procedure MBLong(L:LongInt);
Begin
 MBWord(L And $FFFF);
 MBWord((L Shr 16) And $FFFF);
End;

Procedure MBStrZ(Const S:TStr255);
Var I:Integer;
Begin
 For I:=1 To Length(S) Do MBByte(Ord(S[I]));
 MBByte(0);
End;

{ Chaine dans un champ fixe de N octets (terminee par 0, completee de 0) }
Procedure MBFixStr(Const S:TStr255;N:Integer);
Var I:Integer;
Begin
 For I:=1 To N Do
  If(I<=Length(S))And(I<N)Then MBByte(Ord(S[I])) Else MBByte(0);
End;

Procedure MBFlush(Var Ofs:LongInt);
Begin
 Ofs:=OutputBytes;
 WriteFileHeader(MBPos);
 If MBPos>0 Then WriteBytes(MB^,MBPos);
End;

{ ---- Fichier interne |SYSTEM ---- }
Var SystemFileOfs:LongInt;

Procedure SysRecStr(RecType:Integer;Const S:TStr255);
Begin
 MBWord(RecType);
 MBWord(Length(S)+1);
 MBStrZ(S);
End;

Procedure SysRecWindow(Const W:TWinDef);
Var Fl:Word;
Begin
 Fl:=W.Flags;
 If HelpVer<>HV_40 Then Fl:=Fl And $07FF;      { hauteur auto : WinHelp 4 }
 MBWord(6); MBWord(90);
 MBWord(Fl);
 If UpStr(W.Name)='MAIN' Then MBFixStr('main',10) Else MBFixStr('secondary',10);
 MBFixStr(W.Name,9);
 MBFixStr(W.Caption,51);
 MBWord(W.X); MBWord(W.Y); MBWord(W.W); MBWord(W.H);
 MBWord(W.Maximize);
 MBLong(W.Rgb And $FFFFFF);
 MBLong(W.RgbNsr And $FFFFFF);
End;

Procedure WriteSystemFile;
Var I:Integer; Flags:Word;
Begin
 MBReset;
 MBWord(SYS_MAGIC);               { Magic 0x036C }
 Case HelpVer Of                  { Minor : 15 HC30, 21 HC31, 33 HCW 4.00 }
  HV_30: MBWord(15);
  HV_40: MBWord(33);
 Else MBWord(21);
 End;
 MBWord(1);                       { MajorVer }
 MBLong(DosNow);                  { GenDate }
 Flags:=0;
 If CompressUsed Then Begin
  If HelpVer=HV_40 Then Flags:=4  { LZ77, blocs de 4 Ko }
                   Else Flags:=8; { LZ77, blocs de 2 Ko }
 End;
 MBWord(Flags);
 If HelpVer=HV_30 Then
  MBStrZ(ProjTitle)               { WinHelp 3.0 : le titre seul }
 Else Begin
  If ProjTitle<>'' Then SysRecStr(1,ProjTitle);
  If ProjCopyright<>'' Then SysRecStr(2,ProjCopyright);
  If ContentsIdx>0 Then Begin     { CONTENTS : TOPICOFFSET }
   MBWord(3); MBWord(4);
   MBLong(TopicOffsets[ContentsIdx]);
  End;
  For I:=1 To NumConfig Do SysRecStr(4,ConfigMacros[I]);
  For I:=1 To NumWinDefs Do SysRecWindow(WinDefs[I]);
  If ProjCitation<>'' Then SysRecStr(8,ProjCitation);
  If HelpVer=HV_40 Then Begin
   If ProjLcidSet Then Begin      { LCID : 5 mots, le LCID principal en +8 }
    MBWord(9); MBWord(10);
    MBWord(ProjLcid[2]); MBWord(ProjLcid[3]); MBWord(0); MBWord(0);
    MBWord(ProjLcid[1]);
   End;
   If CntName<>'' Then SysRecStr(10,CntName);
   If ProjCharsetSet Then Begin
    MBWord(11); MBWord(2); MBWord(ProjCharset);
   End;
   If ProjDefFont<>'' Then Begin  { DEFFONT : taille, jeu, nom }
    MBWord(12); MBWord(2+Length(ProjDefFont)+1);
    MBByte(ProjDefFontSz); MBByte(ProjDefFontCs);
    MBStrZ(ProjDefFont);
   End;
   If ProjIndexSep<>'' Then SysRecStr(14,ProjIndexSep);
  End;
 End;
 MBFlush(SystemFileOfs);
End;

{ ---- Fichier interne |TOPIC ---- }
Var TopicFileOfs:LongInt;
    TopicDataSize:LongInt;

{ ------------------------------------------------------------
  LZ77 - Compression simple style WinHelp
  ------------------------------------------------------------
  Format de sortie :
   - 4 octets : taille decompressee (LongInt LE)
   - Suite de groupes de 9 octets max :
       * 1 octet de flags (8 bits, LSB-first)
       * Pour chaque bit a 1 : 1 octet litteral
       * Pour chaque bit a 0 : 2 octets match
                   octet 1 = (length-3) shl 4 | (offset shr 8)
                   octet 2 = offset and $FF
                   offset 1..4096, length 3..18
  ------------------------------------------------------------ }

Const
 LZ_WIN_BITS   = 12;
 LZ_WIN_SIZE   = 4096;     { 1 shl LZ_WIN_BITS }
 LZ_WIN_MASK   = 4095;
 LZ_MIN_MATCH  = 3;
 LZ_MAX_MATCH  = 18;
 LZ_HASH_SIZE  = 4096;

Procedure LZ77Compress(Src:PByteArr;SrcLen:LongInt;
                       Dst:PByteArr;Var DstLen:LongInt);
Var
 SrcPos,DstPos:LongInt;
 Head:Array[0..LZ_HASH_SIZE-1] Of LongInt;
 Prev:Array[0..LZ_WIN_SIZE-1] Of LongInt;
 I,K,L,BestLen,BestOfs,Cand,Limit,MaxLen:LongInt;
 H:LongInt;
 FlagPos:LongInt;
 FlagBit:Byte;
 FlagVal:Byte;

 Procedure EmitLiteral(B:Byte);
 Begin
  If FlagBit=0 Then Begin
   FlagPos:=DstPos;
   Dst^[DstPos]:=0;
   Inc(DstPos);
   FlagBit:=1;
   FlagVal:=0;
  End;
  FlagVal:=FlagVal Or FlagBit;
  Dst^[FlagPos]:=FlagVal;
  Dst^[DstPos]:=B;
  Inc(DstPos);
  If FlagBit=128 Then FlagBit:=0 Else FlagBit:=FlagBit Shl 1;
 End;

 Procedure EmitMatch(Ofs,Len:LongInt);
 Var L2:LongInt;
 Begin
  If FlagBit=0 Then Begin
   FlagPos:=DstPos;
   Dst^[DstPos]:=0;
   Inc(DstPos);
   FlagBit:=1;
   FlagVal:=0;
  End;
  { bit reste a 0 = match }
  Dst^[FlagPos]:=FlagVal;
  L2:=Len-LZ_MIN_MATCH;            { 0..15 }
  Dst^[DstPos]:=((L2 And $0F) Shl 4) Or ((Ofs Shr 8) And $0F);
  Dst^[DstPos+1]:=Ofs And $FF;
  Inc(DstPos,2);
  If FlagBit=128 Then FlagBit:=0 Else FlagBit:=FlagBit Shl 1;
 End;

Begin
 FillChar(Head,SizeOf(Head),$FF);  { -1 partout }
 FillChar(Prev,SizeOf(Prev),$FF);
 SrcPos:=0; DstPos:=0;
 FlagPos:=0; FlagBit:=0; FlagVal:=0;

 { Ecrire la taille originale en tete }
 Dst^[0]:=SrcLen And $FF;
 Dst^[1]:=(SrcLen Shr 8) And $FF;
 Dst^[2]:=(SrcLen Shr 16) And $FF;
 Dst^[3]:=(SrcLen Shr 24) And $FF;
 DstPos:=4;

 While SrcPos<SrcLen Do Begin
  BestLen:=0; BestOfs:=0;
  If SrcPos+LZ_MIN_MATCH<=SrcLen Then Begin
   H:=((LongInt(Src^[SrcPos]) Shl 8) Xor
       (LongInt(Src^[SrcPos+1]) Shl 4) Xor
        LongInt(Src^[SrcPos+2])) And (LZ_HASH_SIZE-1);
   Cand:=Head[H];
   { Offset encode sur 12 bits : 1..4095. Cand doit etre > SrcPos-4096
     pour que BestOfs := SrcPos-Cand reste <= 4095. Sinon l offset 4096
     est code comme 0, ce qui equivaut a "fin de flux" pour le decodeur. }
   Limit:=SrcPos-LZ_WIN_SIZE+1;
   If Limit<0 Then Limit:=0;
   While(Cand>=Limit)And(Cand>=0)Do Begin
    { Verifier le match }
    MaxLen:=SrcLen-SrcPos;
    If MaxLen>LZ_MAX_MATCH Then MaxLen:=LZ_MAX_MATCH;
    L:=0;
    While(L<MaxLen)And(Src^[Cand+L]=Src^[SrcPos+L])Do Inc(L);
    If L>BestLen Then Begin
     BestLen:=L;
     BestOfs:=SrcPos-Cand;
     If L>=LZ_MAX_MATCH Then Break;
    End;
    Cand:=Prev[Cand And LZ_WIN_MASK];
   End;
   { Inserer la position courante dans le hash }
   Prev[SrcPos And LZ_WIN_MASK]:=Head[H];
   Head[H]:=SrcPos;
  End;
  If BestLen>=LZ_MIN_MATCH Then Begin
   EmitMatch(BestOfs,BestLen);
   { Avancer et alimenter le hash sur les positions intermediaires }
   For K:=1 To BestLen-1 Do Begin
    I:=SrcPos+K;
    If I+LZ_MIN_MATCH<=SrcLen Then Begin
     H:=((LongInt(Src^[I]) Shl 8) Xor
         (LongInt(Src^[I+1]) Shl 4) Xor
          LongInt(Src^[I+2])) And (LZ_HASH_SIZE-1);
     Prev[I And LZ_WIN_MASK]:=Head[H];
     Head[H]:=I;
    End;
   End;
   Inc(SrcPos,BestLen);
  End Else Begin
   EmitLiteral(Src^[SrcPos]);
   Inc(SrcPos);
  End;
 End;
 DstLen:=DstPos;
End;

Procedure CopyRtfBytes(Const Src:TStr255;StartOfs,Count:LongInt);
Var F:File; Buf:Array[1..1024] Of Byte; NR,Need,Got:Word;
    Remain:LongInt; OldFM:Byte;
Begin
 OldFM:=FileMode; FileMode:=0;
 Assign(F,Src);
 {$I-} Reset(F,1); {$I+}
 If IOResult<>0 Then Begin FileMode:=OldFM; Exit; End;
 Seek(F,StartOfs);
 Remain:=Count;
 While Remain>0 Do Begin
  If Remain>1024 Then Need:=1024 Else Need:=Remain;
  BlockRead(F,Buf,Need,Got);
  If Got=0 Then Break;
  BlockWrite(HlpF,Buf,Got);
  Inc(OutputBytes,Got);
  Dec(Remain,Got);
 End;
 Close(F);
 FileMode:=OldFM;
End;

Procedure LoadRtfRange(Const Src:TStr255;StartOfs,Count:LongInt;
                       Buf:PByteArr;DstOfs:LongInt);
Var F:File; Tmp:Array[1..1024] Of Byte; Need,Got:Word;
    Remain:LongInt; OldFM:Byte; K:Integer;
Begin
 OldFM:=FileMode; FileMode:=0;
 Assign(F,Src);
 {$I-} Reset(F,1); {$I+}
 If IOResult<>0 Then Begin FileMode:=OldFM; Exit; End;
 Seek(F,StartOfs);
 Remain:=Count;
 While Remain>0 Do Begin
  If Remain>1024 Then Need:=1024 Else Need:=Remain;
  BlockRead(F,Tmp,Need,Got);
  If Got=0 Then Break;
  For K:=1 To Got Do Buf^[DstOfs+K-1]:=Tmp[K];
  Inc(DstOfs,Got);
  Dec(Remain,Got);
 End;
 Close(F);
 FileMode:=OldFM;
End;

Procedure WriteTopicFile;
Var I:Integer; LocalOfs,RawTotal,CompSize:LongInt;
    RawBuf,CompBuf:PByteArr;
    UseCompression:Boolean;
    FlagsByte:Byte;
Begin
 TopicFileOfs:=OutputBytes;
 UseCompression:=ProjCompress And Not OptNoCompress;
 If HelpVer=HV_30 Then UseCompression:=False;  { WinHelp 3.0 : pas de LZ77 }

 { Calculer la taille brute totale du fichier |TOPIC }
 RawTotal:=0;
 For I:=1 To NumTopics Do
  RawTotal:=RawTotal+21+Topics[I].Size;
 If RawTotal=0 Then RawTotal:=1;
 TopicRawBytes:=RawTotal;

 { Allouer le buffer brut et le remplir }
 GetMem(RawBuf,RawTotal);
 FillChar(RawBuf^,RawTotal,0);
 LocalOfs:=0;
 For I:=1 To NumTopics Do Begin
  TopicOffsets[I]:=LocalOfs;
  RawBuf^[LocalOfs]:=2;
  RawBuf^[LocalOfs+1]:=Topics[I].Size And $FF;
  RawBuf^[LocalOfs+2]:=(Topics[I].Size Shr 8) And $FF;
  RawBuf^[LocalOfs+3]:=(Topics[I].Size Shr 16) And $FF;
  RawBuf^[LocalOfs+4]:=(Topics[I].Size Shr 24) And $FF;
  LoadRtfRange(RtfFiles[Topics[I].FileIdx].FullPath,
               Topics[I].Offset,Topics[I].Size,
               RawBuf,LocalOfs+21);
  LocalOfs:=LocalOfs+21+Topics[I].Size;
 End;

 If UseCompression Then Begin
  { Buffer de sortie : au pire (SrcLen + SrcLen/8 + 16) }
  GetMem(CompBuf,RawTotal+(RawTotal Shr 3)+64);
  LZ77Compress(RawBuf,RawTotal,CompBuf,CompSize);
  EmitVerbose('Compression |TOPIC : '+IntToStr(RawTotal)+' -> '+
              IntToStr(CompSize)+' octets ('+
              IntToStr((CompSize*100) Div RawTotal)+'%)');
  { Si la compression gonfle, on retombe sur l'image brute }
  If CompSize>=RawTotal Then Begin
   EmitVerbose('  Compression non rentable, fichier stocke tel quel.');
   FreeMem(CompBuf,RawTotal+(RawTotal Shr 3)+64);
   UseCompression:=False;
  End;
 End;

 If UseCompression Then Begin
  TopicCompBytes:=CompSize;
  CompressUsed:=True;
  { En-tete fichier interne : on encode le flag de compression dans
    FileFlags (bit 0 mis a 1 en plus du bit 2). }
  FlagsByte:=4 Or 1;
  WriteLong(CompSize+9);
  WriteLong(CompSize);
  WriteByte(FlagsByte);
  BlockWrite(HlpF,CompBuf^,CompSize);
  Inc(OutputBytes,CompSize);
  FreeMem(CompBuf,RawTotal+(RawTotal Shr 3)+64);
 End Else Begin
  TopicCompBytes:=RawTotal;
  WriteFileHeader(RawTotal);
  BlockWrite(HlpF,RawBuf^,RawTotal);
  Inc(OutputBytes,RawTotal);
 End;

 FreeMem(RawBuf,RawTotal);
 TopicDataSize:=TopicCompBytes;
End;

{ ---- Fichier interne |CTXOMAP : mapping contexte numerique -> topic ---- }
Var CtxOmapOfs:LongInt;

Procedure WriteCtxomap;
Var I,J,N:Integer; Size:LongInt; W:Word;
Begin
 CtxOmapOfs:=OutputBytes;
 N:=0;
 For I:=1 To NumMapEntries Do If MapEntries[I].Resolved Then Inc(N);
 Size:=2+LongInt(N)*8;
 WriteFileHeader(Size);
 W:=N; WriteWord(W);
 For I:=1 To NumMapEntries Do
  If MapEntries[I].Resolved Then Begin
   WriteLong(MapEntries[I].Value);
   { Trouver l'offset du topic correspondant }
   For J:=1 To NumTopics Do
    If UpStr(Topics[J].Context)=UpStr(MapEntries[I].Name) Then Begin
     WriteLong(TopicOffsets[J]);
     Break;
    End;
  End;
End;

{ ---- Repertoire (B-tree) du systeme de fichiers interne ---- }
Var DirOfs:LongInt;

Type
 TDirEntry = Record
  Name : TStr80;
  Ofs  : LongInt;
 End;

Var DirEntries:Array[1..MAX_DIR] Of TDirEntry;
    NumDirEntries:Integer;

Procedure AddDir(Const Name:TStr80;Ofs:LongInt);
Begin
 If NumDirEntries>=MAX_DIR Then Exit;
 Inc(NumDirEntries);
 DirEntries[NumDirEntries].Name:=Name;
 DirEntries[NumDirEntries].Ofs:=Ofs;
End;

Procedure SortDir;
Var I,J:Integer; Tmp:TDirEntry;
Begin
 For I:=1 To NumDirEntries-1 Do
  For J:=I+1 To NumDirEntries Do
   If DirEntries[I].Name>DirEntries[J].Name Then Begin
    Tmp:=DirEntries[I]; DirEntries[I]:=DirEntries[J]; DirEntries[J]:=Tmp;
   End;
End;

{ ============================================================
  ARBRES B (demande 277)
  ============================================================
  BtBegin reserve la place, BtKey* / BtData* ajoutent la cle puis les
  donnees de chaque entree (dans l'ordre de tri), BtEndEnt la ferme ;
  WriteBTree decoupe les entrees en pages feuilles, construit les
  niveaux de pages d'index et ecrit le fichier interne. }

Var BtPool:PByteArr;          { cles et donnees, a la suite }
    BtPoolSize,BtPoolPos:LongInt;
    BtEnt:PBtEntArr;
    BtMaxEnt,BtN:LongInt;
    BtCurOfs,BtCurKLen:LongInt;
    BtLeaves:LongInt;         { pages feuilles du dernier B-arbre ecrit }
    BtPages,BtLevels:LongInt; { pages et niveaux du dernier B-arbre }
    BtLeafFirst:Array[0..BT_MAXPAGES-1] Of LongInt; { 1re entree par feuille }
    BtCurPg,BtCurMin,BtNxtPg,BtNxtMin:Array[0..BT_MAXPAGES-1] Of LongInt;

Procedure BtBegin(NEnt,Bytes:LongInt);
Begin
 If NEnt<1 Then NEnt:=1;
 BtMaxEnt:=NEnt; BtPoolSize:=Bytes+16;
 GetMem(BtEnt,BtMaxEnt*SizeOf(TBtEnt));
 GetMem(BtPool,BtPoolSize);
 BtN:=0; BtPoolPos:=0; BtCurOfs:=0; BtCurKLen:=-1;
End;

Procedure BtFree;
Begin
 FreeMem(BtEnt,BtMaxEnt*SizeOf(TBtEnt));
 FreeMem(BtPool,BtPoolSize);
End;

Procedure BtByte(B:Byte);
Begin
 If BtPoolPos<BtPoolSize Then Begin BtPool^[BtPoolPos]:=B; Inc(BtPoolPos); End;
End;

Procedure BtStartEnt;
Begin
 BtCurOfs:=BtPoolPos; BtCurKLen:=-1;
End;

Procedure BtKeyStr(Const S:TStr255);
Var I:Integer;
Begin
 BtStartEnt;
 For I:=1 To Length(S) Do BtByte(Ord(S[I]));
 BtByte(0);
 BtCurKLen:=BtPoolPos-BtCurOfs;
End;

Procedure BtKeyLong(L:LongInt);
Begin
 BtStartEnt;
 BtByte(L And $FF); BtByte((L Shr 8) And $FF);
 BtByte((L Shr 16) And $FF); BtByte((L Shr 24) And $FF);
 BtCurKLen:=BtPoolPos-BtCurOfs;
End;

Procedure BtDataWord(W:LongInt);
Begin
 BtByte(W And $FF); BtByte((W Shr 8) And $FF);
End;

Procedure BtDataLong(L:LongInt);
Begin
 BtDataWord(L And $FFFF); BtDataWord((L Shr 16) And $FFFF);
End;

Procedure BtDataStr(Const S:TStr255);
Var I:Integer;
Begin
 For I:=1 To Length(S) Do BtByte(Ord(S[I]));
 BtByte(0);
End;

Procedure BtEndEnt;
Begin
 If BtN>=BtMaxEnt Then Exit;
 BtEnt^[BtN].Ofs:=BtCurOfs;
 BtEnt^[BtN].KLen:=BtCurKLen;
 BtEnt^[BtN].TLen:=BtPoolPos-BtCurOfs;
 Inc(BtN);
End;

{ Ecrit le B-arbre construit : Flags (0002h, 0402h pour le repertoire),
  taille de page, chaine de structure ('z4', 'L4', 'Lz', 'F24'...). }
Procedure WriteBTree(Flags,PageSize:LongInt;Const Struct:TStr80;Var FileOfs:LongInt);
Var Pages:PByteArr; MaxPages,NPages,I,K,P,Pos,Cnt,NCur,NNext,
    TotalBytes,MaxLen,Len,Est:LongInt;

 Procedure PutW(Pg,O,V:LongInt);
 Begin
  Pages^[Pg*PageSize+O]:=V And $FF;
  Pages^[Pg*PageSize+O+1]:=(V Shr 8) And $FF;
 End;

 Procedure PutBytes(Pg,O,Src,N:LongInt);
 Var J:LongInt;
 Begin
  For J:=0 To N-1 Do Pages^[Pg*PageSize+O+J]:=BtPool^[Src+J];
 End;

 Function NewPage:LongInt;
 Begin
  If NPages>=MaxPages Then Begin
   EmitError(ERR_BTREE,'B-arbre '+Struct+' trop grand ('+IntToStr(MaxPages)+' pages)');
   NewPage:=NPages-1;
   Exit;
  End;
  NewPage:=NPages;
  Inc(NPages);
 End;

Begin
 { estimation du nombre de pages }
 TotalBytes:=0; MaxLen:=0;
 For I:=0 To BtN-1 Do Begin
  Inc(TotalBytes,BtEnt^[I].TLen+2);
  If BtEnt^[I].TLen+2>MaxLen Then MaxLen:=BtEnt^[I].TLen+2;
 End;
 If MaxLen+8>=PageSize Then MaxLen:=PageSize-16;
 Est:=TotalBytes Div (PageSize-8-MaxLen)+1;
 MaxPages:=2*Est+2;
 If MaxPages>BT_MAXPAGES Then MaxPages:=BT_MAXPAGES;
 GetMem(Pages,MaxPages*PageSize);
 FillChar(Pages^,MaxPages*PageSize,0);
 { pages feuilles }
 NPages:=1; Pos:=8; Cnt:=0;
 BtLeaves:=1; BtLeafFirst[0]:=0;
 For I:=0 To BtN-1 Do Begin
  If(Pos+BtEnt^[I].TLen>PageSize)And(Cnt>0)Then Begin
   PutW(NPages-1,0,PageSize-Pos);           { octets libres }
   PutW(NPages-1,2,Cnt);                    { entrees }
   P:=NewPage;
   Pos:=8; Cnt:=0;
   If BtLeaves<BT_MAXPAGES Then BtLeafFirst[BtLeaves]:=I;
   Inc(BtLeaves);
  End;
  PutBytes(NPages-1,Pos,BtEnt^[I].Ofs,BtEnt^[I].TLen);
  Inc(Pos,BtEnt^[I].TLen); Inc(Cnt);
 End;
 PutW(NPages-1,0,PageSize-Pos);
 PutW(NPages-1,2,Cnt);
 If BtLeaves>NPages Then BtLeaves:=NPages;
 For K:=0 To BtLeaves-1 Do Begin             { chainage double }
  If K=0 Then PutW(K,4,-1) Else PutW(K,4,K-1);
  If K=BtLeaves-1 Then PutW(K,6,-1) Else PutW(K,6,K+1);
 End;
 { niveaux de pages d'index }
 NCur:=BtLeaves;
 For K:=0 To NCur-1 Do Begin BtCurPg[K]:=K; BtCurMin[K]:=BtLeafFirst[K]; End;
 BtLevels:=1;
 While NCur>1 Do Begin
  P:=NewPage; Pos:=6; Cnt:=0;
  PutW(P,4,BtCurPg[0]);                      { page des cles plus petites }
  BtNxtPg[0]:=P; BtNxtMin[0]:=BtCurMin[0]; NNext:=1;
  For K:=1 To NCur-1 Do Begin
   Len:=BtEnt^[BtCurMin[K]].KLen+2;
   If Pos+Len>PageSize Then Begin
    PutW(P,0,PageSize-Pos); PutW(P,2,Cnt);
    P:=NewPage; Pos:=6; Cnt:=0;
    PutW(P,4,BtCurPg[K]);
    BtNxtPg[NNext]:=P; BtNxtMin[NNext]:=BtCurMin[K]; Inc(NNext);
   End Else Begin
    PutBytes(P,Pos,BtEnt^[BtCurMin[K]].Ofs,Len-2);
    PutW(P,Pos+Len-2,BtCurPg[K]);
    Inc(Pos,Len); Inc(Cnt);
   End;
  End;
  PutW(P,0,PageSize-Pos); PutW(P,2,Cnt);
  For K:=0 To NNext-1 Do Begin BtCurPg[K]:=BtNxtPg[K]; BtCurMin[K]:=BtNxtMin[K]; End;
  NCur:=NNext;
  Inc(BtLevels);
 End;
 BtPages:=NPages;
 { ecriture : en-tete du fichier interne, BTREEHEADER, pages }
 FileOfs:=OutputBytes;
 WriteFileHeader(38+NPages*PageSize);
 WriteWord($293B);
 WriteWord(Flags);
 WriteWord(PageSize);
 For I:=1 To 16 Do
  If I<=Length(Struct) Then WriteByte(Ord(Struct[I])) Else WriteByte(0);
 WriteWord(0);                               { MustBeZero }
 WriteWord(0);                               { PageSplits }
 WriteWord(BtCurPg[0]);                      { RootPage }
 WriteWord($FFFF);                           { MustBeNegOne }
 WriteWord(NPages);                          { TotalPages }
 WriteWord(BtLevels);                        { NLevels }
 WriteLong(BtN);                             { TotalBtreeEntries }
 WriteBytes(Pages^,NPages*PageSize);
 FreeMem(Pages,MaxPages*PageSize);
End;

{ ---- Fichier interne |TTLBTREE : titres des topics (B-arbre 'Lz') ---- }
Var TtlBtreeOfs:LongInt;

Procedure WriteTtlBtree;
Var I:Integer; Bytes:LongInt;
Begin
 Bytes:=0;
 For I:=1 To NumTopics Do Inc(Bytes,5+Length(Topics[I].Title));
 BtBegin(NumTopics,Bytes);
 For I:=1 To NumTopics Do Begin              { deja tries par position }
  BtKeyLong(TopicOffsets[I]);
  BtDataStr(Topics[I].Title);
  BtEndEnt;
 End;
 WriteBTree($0002,BT_PAGE,'Lz',TtlBtreeOfs);
 BtFree;
End;

{ ---- Fichier interne |CONTEXT : B-arbre 'L4' hachage -> topic ---- }
Var ContextOfs:LongInt;
    CtxHash:Array[1..MAX_TOPICS+MAX_ALIAS] Of LongInt;
    CtxTopic:Array[1..MAX_TOPICS+MAX_ALIAS] Of Integer;  { topic vise }
    CtxSrc:Array[1..MAX_TOPICS+MAX_ALIAS] Of Integer;    { >0 topic, <0 alias }

{ Hachage des contextes de WinHelp 3.1 (helpfile.txt) }
Function HashContext(Const S:TStr255):LongInt;
Var I:Integer; H:LongInt;
Begin
 H:=0;
 For I:=1 To Length(S) Do
  H:=H*43+CtxHashTab[Ord(S[I])];
 If S='' Then H:=1;
 HashContext:=H;
End;

Function FindTopicByContext(Const C:TStr255):Integer;
Var J:Integer; U:TStr255;
Begin
 FindTopicByContext:=0;
 U:=UpStr(C);
 If U='' Then Exit;
 For J:=1 To NumTopics Do
  If UpStr(Topics[J].Context)=U Then Begin
   FindTopicByContext:=J;
   Exit;
  End;
End;

Function CtxName(Src:Integer):TStr80;
Begin
 If Src>0 Then CtxName:=Topics[Src].Context
 Else CtxName:=Aliases[-Src].Source;
End;

Procedure WriteContextFile;
Var I,J,N,G:Integer; H,TL:LongInt; TI,TS:Integer;
Begin
 N:=0;
 For I:=1 To NumTopics Do
  If Topics[I].Context<>'' Then Begin
   Inc(N); CtxHash[N]:=HashContext(Topics[I].Context);
   CtxTopic[N]:=I; CtxSrc[N]:=I;
  End;
 For I:=1 To NumAliases Do Begin              { [ALIAS] : autre nom du topic }
  J:=FindTopicByContext(Aliases[I].Target);
  If J>0 Then Begin
   Inc(N); CtxHash[N]:=HashContext(Aliases[I].Source);
   CtxTopic[N]:=J; CtxSrc[N]:=-I;
  End Else
   EmitWarning(1303,'[ALIAS] : contexte cible introuvable: '+Aliases[I].Target);
 End;
 { tri par valeur de hachage (signee), tri par insertion stable }
 For I:=2 To N Do Begin
  H:=CtxHash[I]; TI:=CtxTopic[I]; TS:=CtxSrc[I];
  J:=I-1;
  While(J>=1)And(CtxHash[J]>H)Do Begin
   CtxHash[J+1]:=CtxHash[J]; CtxTopic[J+1]:=CtxTopic[J]; CtxSrc[J+1]:=CtxSrc[J];
   Dec(J);
  End;
  CtxHash[J+1]:=H; CtxTopic[J+1]:=TI; CtxSrc[J+1]:=TS;
 End;
 BtBegin(N,LongInt(N)*8);
 G:=0;
 For I:=1 To N Do Begin
  If(I>1)And(CtxHash[I]=CtxHash[I-1])Then Begin
   If UpStr(CtxName(CtxSrc[I]))=UpStr(CtxName(CtxSrc[I-1])) Then
    EmitWarning(ERR_DUP_CONTEXT,'Contexte duplique: '+CtxName(CtxSrc[I]))
   Else
    EmitWarning(ERR_DUP_CONTEXT,'Meme hachage pour '+CtxName(CtxSrc[I-1])+
                ' et '+CtxName(CtxSrc[I]));
  End Else Begin
   BtKeyLong(CtxHash[I]);
   TL:=TopicOffsets[CtxTopic[I]];
   BtDataLong(TL);
   BtEndEnt;
   Inc(G);
  End;
 End;
 WriteBTree($0002,BT_PAGE,'L4',ContextOfs);
 BtFree;
End;

{ ---- Fichier interne |TOMAP (WinHelp 3.0) : numero de topic -> position ---- }
Var TomapOfs:LongInt;

Procedure WriteTomap;
Var I:Integer;
Begin
 MBReset;
 If ContentsIdx>0 Then MBLong(TopicOffsets[ContentsIdx])
 Else If NumTopics>0 Then MBLong(TopicOffsets[1])
 Else MBLong(-1);
 For I:=1 To 15 Do MBLong(-1);               { les numeros commencent a 16 }
 For I:=1 To NumTopics Do MBLong(TopicOffsets[I]);
 MBFlush(TomapOfs);
End;

{ ---- Index des mots-cles : |KWBTREE, |KWDATA, |KWMAP (et A) ---- }

Var KwOrd:Array[1..MAX_KEYS] Of Integer;     { mots-cles d'un genre, tries }
    KwGrpFirst:Array[1..MAX_KEYS] Of Integer;{ premier de chaque mot-cle distinct }
    KwGrpLen:Array[1..MAX_KEYS] Of Integer;  { nombre de topics }

{ Cle de tri : majuscules, lettres accentuees ramenees a leur base }
Function FoldKey(Const S:TStr255):TStr255;
Var I:Integer; R:TStr255; C:Char;
Begin
 R:=S;
 For I:=1 To Length(R) Do Begin
  C:=R[I];
  If(C>='a')And(C<='z')Then R[I]:=Chr(Ord(C)-32)
  Else If Ord(C)>=$C0 Then R[I]:=AnsiBase[Ord(C)-$C0+1];
 End;
 FoldKey:=R;
End;

{ Egalite sans tenir compte des majuscules (accents distincts) }
Function CaseKey(Const S:TStr255):TStr255;
Var I:Integer; R:TStr255; C:Char;
Begin
 R:=S;
 For I:=1 To Length(R) Do Begin
  C:=R[I];
  If(C>='a')And(C<='z')Then R[I]:=Chr(Ord(C)-32)
  Else If(Ord(C)>=$E0)And(Ord(C)<=$FE)And(Ord(C)<>$F7)Then R[I]:=Chr(Ord(C)-32);
 End;
 CaseKey:=R;
End;

{ <0, 0, >0 : ordre de deux mots-cles (puis topic) }
Function KwCompare(A,B:Integer):Integer;
Var FA,FB:TStr255;
Begin
 FA:=FoldKey(Keywords[A].Text); FB:=FoldKey(Keywords[B].Text);
 If FA<FB Then Begin KwCompare:=-1; Exit; End;
 If FA>FB Then Begin KwCompare:=1; Exit; End;
 FA:=CaseKey(Keywords[A].Text); FB:=CaseKey(Keywords[B].Text);
 If FA<FB Then Begin KwCompare:=-1; Exit; End;
 If FA>FB Then Begin KwCompare:=1; Exit; End;
 If Keywords[A].TopicIdx<Keywords[B].TopicIdx Then KwCompare:=-1
 Else If Keywords[A].TopicIdx>Keywords[B].TopicIdx Then KwCompare:=1
 Else KwCompare:=0;
End;

Procedure SortKw(N:Integer);
Var Gap,I,J,T:Integer;
Begin
 Gap:=N Div 2;
 While Gap>0 Do Begin
  For I:=Gap+1 To N Do Begin
   T:=KwOrd[I]; J:=I;
   While(J>Gap)And(KwCompare(KwOrd[J-Gap],T)>0)Do Begin
    KwOrd[J]:=KwOrd[J-Gap];
    Dec(J,Gap);
   End;
   KwOrd[J]:=T;
  End;
  Gap:=Gap Div 2;
 End;
End;

{ Ecrit |xWBTREE, |xWDATA et |xWMAP pour les mots-cles du genre Kind
  ('K' ou 'A') ; renvoie le nombre de mots-cles distincts (0 = rien) }
Function WriteKeywordFiles(Kind:Char):Integer;
Var N,I,J,U,K,P:Integer; Bytes,DataOfs,O1,O2,O3:LongInt;
Begin
 N:=0;
 For I:=1 To NumKeywords Do
  If(Keywords[I].Kind=Kind)And(Keywords[I].TopicIdx>=1)And
    (Keywords[I].TopicIdx<=NumTopics)Then Begin
   Inc(N); KwOrd[N]:=I;
  End;
 WriteKeywordFiles:=0;
 If N=0 Then Exit;
 SortKw(N);
 { regroupement : un mot-cle distinct par entree, un topic une fois }
 U:=0; J:=0;
 For I:=1 To N Do Begin
  K:=KwOrd[I];
  If(U>0)And(CaseKey(Keywords[K].Text)=CaseKey(Keywords[KwOrd[KwGrpFirst[U]]].Text))Then Begin
   If Keywords[K].TopicIdx<>Keywords[KwOrd[J]].TopicIdx Then Begin
    Inc(J); KwOrd[J]:=K; Inc(KwGrpLen[U]);
   End;
  End Else Begin
   Inc(J); KwOrd[J]:=K;
   Inc(U); KwGrpFirst[U]:=J; KwGrpLen[U]:=1;
  End;
 End;
 { B-arbre }
 Bytes:=0;
 For I:=1 To U Do Inc(Bytes,Length(Keywords[KwOrd[KwGrpFirst[I]]].Text)+7);
 BtBegin(U,Bytes);
 DataOfs:=0;
 For I:=1 To U Do Begin
  BtKeyStr(Keywords[KwOrd[KwGrpFirst[I]]].Text);
  BtDataWord(KwGrpLen[I]);
  BtDataLong(DataOfs);
  BtEndEnt;
  Inc(DataOfs,4*LongInt(KwGrpLen[I]));
 End;
 WriteBTree($0002,BT_PAGE,'F24',O1);
 BtFree;
 AddDir('|'+Kind+'WBTREE',O1);
 { |xWDATA : les TOPICOFFSET de chaque mot-cle, a la suite }
 MBReset;
 For I:=1 To U Do
  For P:=KwGrpFirst[I] To KwGrpFirst[I]+KwGrpLen[I]-1 Do
   MBLong(TopicOffsets[Keywords[KwOrd[P]].TopicIdx]);
 MBFlush(O2);
 AddDir('|'+Kind+'WDATA',O2);
 { |xWMAP : premier mot-cle et numero de chaque page feuille }
 MBReset;
 MBWord(BtLeaves);
 For I:=0 To BtLeaves-1 Do Begin
  MBLong(BtLeafFirst[I]);
  MBWord(I);
 End;
 MBFlush(O3);
 AddDir('|'+Kind+'WMAP',O3);
 If Kind='K' Then Begin KwLeafPages:=BtLeaves; KwLevels:=BtLevels; End;
 WriteKeywordFiles:=U;
End;

{ Le repertoire est un B-arbre (structure 'z4', drapeaux 0402h, pages
  de 1024 octets) : nom ASCIIZ et position de chaque fichier interne,
  tries par nom. }
Procedure WriteDirectory;
Var I:Integer; Bytes:LongInt;
Begin
 SortDir;
 Bytes:=0;
 For I:=1 To NumDirEntries Do Inc(Bytes,Length(DirEntries[I].Name)+5);
 BtBegin(NumDirEntries,Bytes);
 For I:=1 To NumDirEntries Do Begin
  BtKeyStr(DirEntries[I].Name);
  BtDataLong(DirEntries[I].Ofs);
  BtEndEnt;
 End;
 WriteBTree($0402,BT_DIRPAGE,'z4',DirOfs);
 BtFree;
End;

Procedure WriteHelpFile;
Var Hdr:THelpHeader;
Begin
 EmitVerbose('Generation du fichier .HLP: '+HlpPath);
 Assign(HlpF,HlpPath);
 {$I-} Rewrite(HlpF,1); {$I+}
 If IOResult<>0 Then Begin
  EmitError(ERR_WRITE,'Impossible de creer '+HlpPath);
  Exit;
 End;
 HlpOpen:=True;
 OutputBytes:=0;
 GetMem(MB,MB_SIZE); MBOver:=False;

 { Reserver 16 octets pour l'en-tete, a reecrire a la fin }
 FillChar(Hdr,SizeOf(Hdr),0);
 BlockWrite(HlpF,Hdr,16);
 Inc(OutputBytes,16);

 NumDirEntries:=0;
 { |TOPIC d'abord : il donne les TOPICOFFSET et dit si la compression
   LZ77 a servi (drapeaux de |SYSTEM) }
 WriteTopicFile;    AddDir('|TOPIC',   TopicFileOfs);
 WriteSystemFile;   AddDir('|SYSTEM',  SystemFileOfs);
 WriteContextFile;  AddDir('|CONTEXT', ContextOfs);
 WriteCtxomap;      AddDir('|CTXOMAP', CtxOmapOfs);
 WriteTtlBtree;     AddDir('|TTLBTREE',TtlBtreeOfs);
 NumKwUnique:=WriteKeywordFiles('K');
 If HelpVer=HV_40 Then NumAwUnique:=WriteKeywordFiles('A');
 If HelpVer=HV_30 Then Begin WriteTomap; AddDir('|TOMAP',TomapOfs); End;
 WriteDirectory;
 If MBOver Then EmitError(ERR_WRITE,'Fichier interne trop grand (tampon de '+IntToStr(MB_SIZE)+' octets)');
 FreeMem(MB,MB_SIZE);

 { Reecrire l'en-tete avec les bons offsets }
 Hdr.Magic    :=HC_MAGIC;
 Hdr.DirStart :=DirOfs;
 Hdr.FreeChain:=-1;
 Hdr.EOFOfs   :=OutputBytes;
 Seek(HlpF,0);
 BlockWrite(HlpF,Hdr,16);

 Close(HlpF);
 HlpOpen:=False;
 EmitVerbose('Fichier .HLP ecrit: '+IntToStr(OutputBytes)+' octets.');
End;

{ ============================================================
  VERSION, CONTENU (.CNT) ET TOPIC DE CONTENTS= (demande 277)
  ============================================================ }

Function HelpVerName(V:Integer):TStr80;
Begin
 Case V Of
  HV_30: HelpVerName:='WinHelp 3.0 (Windows 3.0, HC30)';
  HV_40: HelpVerName:='WinHelp 4.0 (Windows 95, HCW 4.00)';
 Else HelpVerName:='WinHelp 3.1 (Windows 3.1, HC31)';
 End;
End;

Procedure DetermineVersion;
Var I,NA:Integer;
Begin
 If OptHelpVer<>0 Then HelpVer:=OptHelpVer
 Else If ProjVersion<>0 Then HelpVer:=ProjVersion
 Else If ProjHCW Then HelpVer:=HV_40
 Else HelpVer:=HV_31;
 Emit('Format produit : '+HelpVerName(HelpVer));
 If HelpVer<>HV_40 Then Begin
  If Win4Options>0 Then
   EmitWarning(1102,IntToStr(Win4Options)+' option(s) de WinHelp 4 ignoree(s) : compiler avec /W4');
  NA:=0;
  For I:=1 To NumKeywords Do If Keywords[I].Kind='A' Then Inc(NA);
  If NA>0 Then
   EmitWarning(1105,IntToStr(NA)+' mot(s)-cle(s) A (ALink) ignore(s) : WinHelp 4 seulement (/W4)');
 End;
End;

Procedure FindContentsTopic;
Begin
 ContentsIdx:=0;
 If ProjContents='' Then Exit;
 ContentsIdx:=FindTopicByContext(ProjContents);
 If ContentsIdx=0 Then
  EmitWarning(1302,'CONTENTS= : contexte introuvable: '+ProjContents);
End;

Function ContextKnown(Const C:TStr255):Boolean;
Var I:Integer;
Begin
 ContextKnown:=True;
 If FindTopicByContext(C)>0 Then Exit;
 For I:=1 To NumAliases Do
  If UpStr(Aliases[I].Source)=UpStr(C) Then Exit;
 ContextKnown:=False;
End;

{ Verifie une ligne du fichier de contenu : "n Titre=contexte[@fichier]
  [>fenetre]" doit citer un contexte du projet }
Procedure CheckCntLine(Const L:TStr255);
Var T,C:TStr255; P:Integer;
Begin
 T:=Trim(L);
 If(T='')Or(T[1]=';')Or(T[1]=':')Then Exit;
 If Not(T[1] In ['1'..'9'])Then Begin
  EmitWarning(1402,'Contenu (.CNT) : ligne incomprise: '+T);
  Exit;
 End;
 P:=Pos('=',T);
 If P=0 Then Begin Inc(CntBooks); Exit; End;   { livre (titre seul) }
 Inc(CntTopics);
 C:=Trim(Copy(T,P+1,Length(T)-P));
 P:=Pos('>',C); If P>0 Then C:=Trim(Copy(C,1,P-1));
 If(C='')Or(C[1]='!')Then Exit;               { macro }
 If Pos('@',C)>0 Then Exit;                    { autre fichier d'aide }
 If Not ContextKnown(C) Then
  EmitWarning(1401,'Contenu (.CNT) : contexte introuvable: '+C);
End;

Procedure ProcessContents;
Var F:Text; I:Integer; HasBase,HasTitle:Boolean; L:TStr255;
Begin
 CntName:=''; CntPath:=''; CntWritten:=False; CntBooks:=0; CntTopics:=0;
 If(ProjCnt='')And(NumCntLines=0)Then Exit;
 If ProjCnt<>'' Then Begin
  If(Pos(':',ProjCnt)>0)Or((Length(ProjCnt)>0)And((ProjCnt[1]='\')Or(ProjCnt[1]='/')))Then
   CntPath:=ProjCnt
  Else CntPath:=HpjDir+ProjCnt;
 End Else CntPath:=ChangeExt(HlpPath,'.CNT');
 CntName:=ExtractFileName(CntPath);
 If NumCntLines>0 Then Begin
  { [CONTENTS] : ecrire le fichier de contenu }
  HasBase:=False; HasTitle:=False;
  For I:=1 To NumCntLines Do Begin
   If UpStr(Copy(CntLines[I],1,5))=':BASE' Then HasBase:=True;
   If UpStr(Copy(CntLines[I],1,6))=':TITLE' Then HasTitle:=True;
  End;
  Assign(F,CntPath);
  {$I-} Rewrite(F); {$I+}
  If IOResult<>0 Then Begin
   EmitError(ERR_WRITE,'Impossible de creer '+CntPath);
   Exit;
  End;
  { :Base d'abord, puis les lignes d'en-tete du projet (':'), :Title s'il
    manque, puis les livres et les sujets }
  If Not HasBase Then WriteLn(F,':Base ',ExtractFileName(HlpPath));
  For I:=1 To NumCntLines Do Begin
   If(Not HasTitle)And(ProjTitle<>'')And(Copy(CntLines[I],1,1)<>':')Then Begin
    WriteLn(F,':Title ',ProjTitle);
    HasTitle:=True;
   End;
   WriteLn(F,CntLines[I]);
   CheckCntLine(CntLines[I]);
  End;
  If(Not HasTitle)And(ProjTitle<>'')Then WriteLn(F,':Title ',ProjTitle);
  Close(F);
  CntWritten:=True;
  EmitVerbose('Fichier de contenu ecrit : '+CntPath);
 End Else Begin
  { CNT= sans [CONTENTS] : verifier le fichier existant }
  Assign(F,CntPath);
  {$I-} Reset(F); {$I+}
  If IOResult<>0 Then Begin
   EmitWarning(1400,'Fichier de contenu introuvable: '+CntPath);
   Exit;
  End;
  While Not Eof(F) Do Begin
   ReadLn(F,L);
   CheckCntLine(L);
  End;
  Close(F);
 End;
End;

{ ============================================================
  AIDE EN LIGNE DE COMMANDE
  ============================================================ }

Procedure ShowHelp;Begin
 WriteLn('HC - Compilateur d''aide WinHelp 3.0, 3.1 et 4.0 (clone du Microsoft Help Compiler)');
 WriteLn('     version ',HC_VERSION,', porte du depot DEV-COOLS pour OS2-Zero');
 WriteLn;
 WriteLn('Syntaxe : HC [options] projet[.HPJ]');
 WriteLn('          HC /DUMP fichier.HLP');
 WriteLn;
 WriteLn('Le projet .HPJ (format INI : [OPTIONS], [FILES], [MAP], [ALIAS],');
 WriteLn('[BITMAPS], [CONFIG], [WINDOWS], [CONTENTS]) cite les sources .RTF ;');
 WriteLn('chaque topic finit par \page et ses notes \footnote donnent # contexte,');
 WriteLn('$ titre, K mots-cl'#130's (index |KWBTREE), A mots-cl'#130's ALink (WinHelp 4).');
 WriteLn('Le fichier d''aide porte le nom du projet, extension .HLP.');
 WriteLn;
 WriteLn('Options :');
 WriteLn('  /A     Compiler tous les topics, m'#136'me ceux non r'#130'f'#130'renc'#130's.');
 WriteLn('  /C     Supprimer les fichiers temporaires apr'#138's la compilation.');
 WriteLn('  /E     Arr'#136'ter '#133' la premi'#138're erreur.');
 WriteLn('  /L     Ecrire un journal d'#130'taill'#130' (projet.LOG).');
 WriteLn('  /M     Afficher davantage d''informations.');
 WriteLn('  /N     Ne pas compresser le fichier interne |TOPIC.');
 WriteLn('  /P     Conserver les fichiers interm'#130'diaires.');
 WriteLn('  /Q     Mode silencieux.');
 WriteLn('  /T     Statistiques et temps de compilation.');
 WriteLn('  /V     Mode verbeux.');
 WriteLn('  /W30   Produire un fichier WinHelp 3.0 (Windows 3.0, sans compression).');
 WriteLn('  /W31   Produire un fichier WinHelp 3.1 (d'#130'faut).');
 WriteLn('  /W4    Produire un fichier WinHelp 4.0 (Windows 95) ; aussi /4.');
 WriteLn('         Sans option : VERSION= de [OPTIONS], sinon WinHelp 4 si le');
 WriteLn('         projet vient de Help Workshop (ligne HCW=), sinon 3.1.');
 WriteLn('  /DUMP  V'#130'rifier un fichier .HLP : en-t'#136'te, version, r'#130'pertoire,');
 WriteLn('         fichiers internes, B-arbres, index des mots-cl'#130's, CRC-32.');
 WriteLn('  /?     Cette aide.');
 WriteLn;
 WriteLn('WinHelp 4 : CNT=, LCID=, CHARSET=, DEFFONT=, INDEX_SEPARATORS= dans');
 WriteLn('[OPTIONS] ; la section [CONTENTS] (:Base, :Title, 1 Livre, 2 Titre=contexte)');
 WriteLn('est '#130'crite dans le fichier de contenu projet.CNT.');
 WriteLn;
 WriteLn('Codes de sortie : 0 r'#130'ussite, 1 erreurs dans le projet, 2 erreur de');
 WriteLn('ligne de commande, projet introuvable ou arr'#136't par /E.');
 WriteLn;
 WriteLn('Exemples : HC /L /V C:\HC\EXEMPLE.HPJ');
 WriteLn('           HC /W4 C:\HC\AIDE95.HPJ');
End;

{ ============================================================
  HC /DUMP : verification d'un fichier .HLP (OS2-Zero)
  ============================================================ }

Var CrcTab:Array[0..255] Of LongInt;

Procedure CrcInit;
Var I,K:Integer; C:LongInt;
Begin
 For I:=0 To 255 Do Begin
  C:=I;
  For K:=1 To 8 Do
   If(C And 1)<>0 Then C:=((C Shr 1) And $7FFFFFFF) Xor LongInt($EDB88320)
                  Else C:=(C Shr 1) And $7FFFFFFF;
  CrcTab[I]:=C;
 End;
End;

Function CrcByte(C:LongInt;B:Byte):LongInt;
Begin
 CrcByte:=CrcTab[(C Xor B) And $FF] Xor ((C Shr 8) And $00FFFFFF);
End;

Function HexL(L:LongInt):TStr80;
Const D:Array[0..15] Of Char='0123456789ABCDEF';
Var S:TStr80; I:Integer;
Begin
 S:='';
 For I:=7 DownTo 0 Do S:=S+D[(L Shr (I*4)) And 15];
 HexL:=S;
End;

{ ---- Le fichier entier est lu en memoire (demande 277) ---- }
Var DB:PByteArr;               { contenu du fichier .HLP }
    DBLen:LongInt;
    DBOut:Boolean;             { lecture hors du fichier }
    DBad:Integer;              { anomalies relevees }
    DEnt:Array[0..DUMP_MAXE-1] Of LongInt; { entrees du dernier B-arbre }
    DStruct:TStr80;
    DPageSize,DPages,DLevels,DLeaves,DTotal:LongInt;

Function DByte(O:LongInt):LongInt;
Begin
 If(O<0)Or(O>=DBLen)Then Begin DBOut:=True; DByte:=0; End
 Else DByte:=DB^[O];
End;

Function DW(O:LongInt):LongInt;       { mot non signe }
Begin
 DW:=DByte(O) Or (DByte(O+1) Shl 8);
End;

Function DSW(O:LongInt):LongInt;      { mot signe }
Var W:LongInt;
Begin
 W:=DW(O);
 If W>=32768 Then W:=W-65536;
 DSW:=W;
End;

Function DL(O:LongInt):LongInt;
Begin
 DL:=DW(O) Or (DW(O+2) Shl 16);
End;

{ Chaine terminee par 0 a la position O (255 caracteres au plus) }
Function DStr(O:LongInt):TStr255;
Var R:TStr255; B:LongInt;
Begin
 R:='';
 Repeat
  B:=DByte(O); Inc(O);
  If(B<>0)And(Length(R)<255)Then R:=R+Chr(B);
 Until(B=0)Or DBOut;
 DStr:=R;
End;

Function DStrLen(O:LongInt):LongInt;
Var N:LongInt;
Begin
 N:=0;
 While(DByte(O+N)<>0)And Not DBOut Do Inc(N);
 DStrLen:=N+1;
End;

Procedure DAnomaly(Const S:TStr255);
Begin
 WriteLn('  ! ',S);
 Inc(DBad);
End;

{ CRC-32 des Len octets a partir de Ofs ; si IsSys, les octets 6 a 9
  (GenDate de |SYSTEM) comptent pour zero }
Function CrcMem(Ofs,Len:LongInt;IsSys:Boolean):LongInt;
Var C,K:LongInt;
Begin
 C:=LongInt($FFFFFFFF);
 If Ofs+Len>DBLen Then Len:=DBLen-Ofs;
 For K:=0 To Len-1 Do
  If IsSys And(K>=6)And(K<=9)Then C:=CrcByte(C,0)
  Else C:=CrcByte(C,DB^[Ofs+K]);
 CrcMem:=Not C;
End;

{ Windows ANSI -> page de code 850 pour l'affichage }
Function AnsiTo850(Const S:TStr255):TStr255;
Var I:Integer; R:TStr255; B:Integer;
Begin
 R:=S;
 For I:=1 To Length(R) Do Begin
  B:=Ord(R[I]);
  If B>=128 Then Begin
   Case B Of
    $E0:B:=$85; $E1:B:=$A0; $E2:B:=$83; $E4:B:=$84; $E7:B:=$87;
    $E8:B:=$8A; $E9:B:=$82; $EA:B:=$88; $EB:B:=$89; $ED:B:=$A1;
    $EE:B:=$8C; $EF:B:=$8B; $F1:B:=$A4; $F3:B:=$A2; $F4:B:=$93;
    $F6:B:=$94; $F9:B:=$97; $FA:B:=$A3; $FB:B:=$96; $FC:B:=$81;
    $FF:B:=$98; $C0:B:=$B7; $C2:B:=$B6; $C7:B:=$80; $C8:B:=$D4;
    $C9:B:=$90; $CA:B:=$D2; $CE:B:=$D7; $D1:B:=$A5; $D4:B:=$E2;
    $D9:B:=$EB; $DB:B:=$EA; $DC:B:=$9A;
   Else B:=Ord('?');
   End;
   R[I]:=Chr(B);
  End;
 End;
 AnsiTo850:=R;
End;

{ Taille d'une entree de feuille selon la chaine de structure }
Function DEntSize(O:LongInt;Const St:TStr80):LongInt;
Var I:Integer; N:LongInt;
Begin
 N:=0;
 For I:=1 To Length(St) Do
  Case St[I] Of
   'L','4','a': Inc(N,4);
   '2': Inc(N,2);
   'F','i','z': Inc(N,DStrLen(O+N));
   '!': Inc(N,4+DL(O+N));
  End;
 DEntSize:=N;
End;

{ Parcourt le B-arbre du fichier interne dont l'en-tete est a FOfs :
  descend de la racine a la premiere feuille, suit le chainage des
  feuilles, range la position de chaque entree dans DEnt ; renvoie le
  nombre d'entrees, -1 si ce n'est pas un B-arbre }
Function DCollect(FOfs:LongInt;Const Name:TStr80):LongInt;
Var Used,B,Base,Root,P,L,Prev,PO,N,E,I,Cnt,Guard:LongInt;
Begin
 DCollect:=-1;
 Used:=DL(FOfs+4); B:=FOfs+9;
 If DW(B)<>$293B Then Exit;
 DPageSize:=DW(B+4);
 DStruct:='';
 For I:=0 To 15 Do
  If(DByte(B+6+I)<>0)And(Length(DStruct)=I)Then DStruct:=DStruct+Chr(DByte(B+6+I));
 Root:=DW(B+26); DPages:=DW(B+30); DLevels:=DW(B+32); DTotal:=DL(B+34);
 DLeaves:=0;
 Base:=B+38;
 If(DPageSize<256)Or(DPageSize>16384)Then Begin
  DAnomaly(Name+' : taille de page '+IntToStr(DPageSize)); DCollect:=0; Exit;
 End;
 If 38+DPages*DPageSize>Used Then
  DAnomaly(Name+' : '+IntToStr(DPages)+' pages ne tiennent pas dans le fichier interne');
 If(Root>=DPages)Or(DLevels<1)Then Begin
  DAnomaly(Name+' : page racine ou niveaux invalides'); DCollect:=0; Exit;
 End;
 P:=Root;
 For L:=2 To DLevels Do Begin
  P:=DSW(Base+P*DPageSize+4);                 { premiere page fille }
  If(P<0)Or(P>=DPages)Then Begin
   DAnomaly(Name+' : page d''index invalide'); DCollect:=0; Exit;
  End;
 End;
 Cnt:=0; Prev:=-1; Guard:=0;
 While P<>-1 Do Begin
  If(P<0)Or(P>=DPages)Or(Guard>DPages)Then Begin
   DAnomaly(Name+' : chainage des feuilles invalide'); Break;
  End;
  PO:=Base+P*DPageSize;
  N:=DSW(PO+2);
  If DSW(PO+4)<>Prev Then DAnomaly(Name+' : page precedente fausse (page '+IntToStr(P)+')');
  E:=PO+8;
  For I:=1 To N Do Begin
   If Cnt<DUMP_MAXE Then DEnt[Cnt]:=E;
   Inc(Cnt);
   Inc(E,DEntSize(E,DStruct));
  End;
  If E>PO+DPageSize Then DAnomaly(Name+' : page '+IntToStr(P)+' debordee');
  Inc(DLeaves);
  Prev:=P; P:=DSW(PO+6); Inc(Guard);
 End;
 If Cnt<>DTotal Then
  DAnomaly(Name+' : '+IntToStr(Cnt)+' entrees lues, '+IntToStr(DTotal)+' annoncees');
 If Cnt>DUMP_MAXE Then Cnt:=DUMP_MAXE;
 DCollect:=Cnt;
End;

Function DFindDir(Const Name:TStr80):LongInt;
Var I:Integer;
Begin
 DFindDir:=-1;
 For I:=1 To NumDirEntries Do
  If DirEntries[I].Name=Name Then Begin DFindDir:=DirEntries[I].Ofs; Exit; End;
End;

{ Titre du topic a la position Ofs (d'apres |TTLBTREE lu dans Topics) }
Function DTitle(Ofs:LongInt):TStr80;
Var I:Integer;
Begin
 For I:=1 To NumTopics Do
  If Topics[I].Offset=Ofs Then Begin
   If Topics[I].Title<>'' Then DTitle:=Topics[I].Title
   Else DTitle:='(sans titre)';
   Exit;
  End;
 DTitle:=HexL(Ofs)+'h';
End;

{ Liste de l'index des mots-cles de genre Kind ('K' ou 'A') }
Procedure DumpKeywords(Kind:Char);
Var BO,DO2,MO,N,I,J,E,Cnt,DOfs,Refs,Used2,NMap,PgF:LongInt;
    Kw,Prev,Line:TStr255; T:TStr80;
Begin
 BO:=DFindDir('|'+Kind+'WBTREE');
 If BO<0 Then Exit;
 DO2:=DFindDir('|'+Kind+'WDATA');
 MO:=DFindDir('|'+Kind+'WMAP');
 N:=DCollect(BO,'|'+Kind+'WBTREE');
 If N<0 Then Begin DAnomaly('|'+Kind+'WBTREE n''est pas un B-arbre'); Exit; End;
 If DO2<0 Then DAnomaly('|'+Kind+'WDATA absent');
 If Kind='K' Then WriteLn('Index des mots-cl'#130's K (|KWBTREE, |KWDATA, |KWMAP) :')
 Else WriteLn('Mots-cl'#130's A, ALink (|AWBTREE, |AWDATA, |AWMAP) :');
 WriteLn('  ''',DStruct,''', ',DPages,' page(s) de ',DPageSize,', ',
         DLevels,' niveau(x), ',DLeaves,' feuille(s), ',N,' mot(s)-cl'#130'(s)');
 { |xWMAP : une entree par page feuille }
 If MO>=0 Then Begin
  NMap:=DW(MO+9);
  If NMap<>DLeaves Then
   DAnomaly('|'+Kind+'WMAP : '+IntToStr(NMap)+' entree(s) pour '+IntToStr(DLeaves)+' feuille(s)');
  PgF:=0;
  For I:=0 To NMap-1 Do
   If DW(MO+9+2+I*6+4)>=DPages Then Inc(PgF);
  If PgF>0 Then DAnomaly('|'+Kind+'WMAP : numero de page invalide');
 End;
 Used2:=0; If DO2>=0 Then Used2:=DL(DO2+4);
 Refs:=0; Prev:='';
 For I:=0 To N-1 Do Begin
  E:=DEnt[I];
  Kw:=DStr(E);
  Cnt:=DW(E+Length(Kw)+1);
  DOfs:=DL(E+Length(Kw)+3);
  Inc(Refs,Cnt);
  If(I>0)And(FoldKey(Prev)>FoldKey(Kw))Then DAnomaly('ordre des mots-cles : '+AnsiTo850(Prev)+' > '+AnsiTo850(Kw));
  Prev:=Kw;
  If(DO2>=0)And(DOfs+4*Cnt>Used2)Then DAnomaly('|'+Kind+'WDATA trop court pour '+AnsiTo850(Kw));
  Line:='  '+AnsiTo850(Kw);
  While Length(Line)<26 Do Line:=Line+' ';
  Line:=Line+' '+IntToStr(Cnt)+' ';
  For J:=0 To Cnt-1 Do Begin
   If DO2>=0 Then T:=AnsiTo850(DTitle(DL(DO2+9+DOfs+4*J))) Else T:='?';
   If J>0 Then T:=', '+T;
   If Length(Line)+Length(T)>78 Then Begin
    If Length(Line)<76 Then Line:=Line+'...';
    Break;
   End;
   Line:=Line+T;
  End;
  WriteLn(Line);
 End;
 WriteLn('  ',Refs,' renvoi(s) vers des topics.');
End;

Procedure DumpHelpFile(Const Path:TStr255);
Var F:File; Magic,DirOf,FreeCh,EofOfs,Fo,Sz,Res,SO,SEnd,Minor,Flags,
    RT,RL,E,N,I,K,Fl:LongInt; Name,Vn:TStr80; Got:Word; OldFM:Byte;
Begin
 CrcInit;
 OldFM:=FileMode; FileMode:=0;
 Assign(F,Path);
 {$I-} Reset(F,1); {$I+}
 FileMode:=OldFM;
 If IOResult<>0 Then Begin
  WriteLn('HC E',ERR_HPJ_NOTFOUND,': fichier introuvable : ',Path);
  Halt(2);
 End;
 DBLen:=FileSize(F);
 If(DBLen<16)Or(DBLen>16777216)Then Begin
  WriteLn('HC E',ERR_BAD_RTF,': taille de fichier invalide : ',Path);
  Close(F); Halt(1);
 End;
 GetMem(DB,DBLen);
 Fo:=0;                              { lecture par morceaux de 32 Ko }
 While Fo<DBLen Do Begin
  If DBLen-Fo>32768 Then Sz:=32768 Else Sz:=DBLen-Fo;
  BlockRead(F,DB^[Fo],Sz,Got);
  If Got=0 Then Break;
  Inc(Fo,Got);
 End;
 Close(F);
 DBOut:=False; DBad:=0;
 Magic:=DL(0); DirOf:=DL(4); FreeCh:=DL(8); EofOfs:=DL(12);
 WriteLn('Fichier          : ',Path,' (',DBLen,' octets)');
 Write('Magie            : ',HexL(Magic),'h');
 If Magic=HC_MAGIC Then WriteLn(' (fichier d''aide WinHelp)')
 Else Begin WriteLn(' INVALIDE'); Inc(DBad); End;
 WriteLn('R'#130'pertoire       : ',DirOf,'   bloc libre : ',FreeCh,'   taille : ',EofOfs);
 If EofOfs<>DBLen Then DAnomaly('taille de l''en-t'#136'te diff'#130'rente de celle du fichier');
 { repertoire interne }
 NumDirEntries:=0;
 N:=DCollect(DirOf,'r'#130'pertoire');
 If N<0 Then Begin DAnomaly('B-arbre du r'#130'pertoire : magie 293Bh absente'); N:=0; End;
 For I:=0 To N-1 Do
  If NumDirEntries<MAX_DIR Then Begin
   Inc(NumDirEntries);
   DirEntries[NumDirEntries].Name:=DStr(DEnt[I]);
   DirEntries[NumDirEntries].Ofs:=DL(DEnt[I]+Length(DirEntries[NumDirEntries].Name)+1);
  End;
 WriteLn('B-tree           : ''',DStruct,''', ',N,' fichier(s), ',
         DPages,' page(s) de ',DPageSize,', ',DLevels,' niveau(x)');
 { version d'apres |SYSTEM }
 SO:=DFindDir('|SYSTEM');
 If SO<0 Then DAnomaly('|SYSTEM absent')
 Else Begin
  Minor:=DW(SO+9+2); Flags:=DW(SO+9+10);
  Case Minor Of
   15: Vn:='WinHelp 3.0 (HC30)';
   21: Vn:='WinHelp 3.1 (HC31)';
   27: Vn:='Multimedia Viewer (WMVC)';
   33: Vn:='WinHelp 4.0 (HCW 4)';
  Else Vn:='inconnue';
  End;
  Write('Version          : ',Vn,', |SYSTEM ',Minor,'/',DW(SO+9+4),', drap. ',Flags);
  If Minor<=16 Then WriteLn(' (sans compression)')
  Else If Flags=4 Then WriteLn(' (LZ77, 4 Ko)')
  Else If Flags=8 Then WriteLn(' (LZ77, 2 Ko)')
  Else WriteLn(' (sans compression)');
 End;
 WriteLn('Fichier interne   Position  Taille  Drap.  CRC-32');
 For I:=1 To NumDirEntries Do Begin
  Name:=DirEntries[I].Name; Fo:=DirEntries[I].Ofs;
  Res:=DL(Fo); Sz:=DL(Fo+4); Fl:=DByte(Fo+8);
  If(Fo+9+Sz>DBLen)Or(Res<Sz)Or(Fo<16)Then Begin Inc(DBad); Write('! '); End Else Write('  ');
  Write(Name);
  For K:=Length(Name) To 15 Do Write(' ');
  WriteLn(Fo:8,Sz:8,Fl:6,'  ',HexL(CrcMem(Fo+9,Sz,Name='|SYSTEM')));
 End;
 { enregistrements de |SYSTEM }
 If SO>=0 Then Begin
  If DW(SO+9)<>$036C Then DAnomaly('|SYSTEM : magie 036Ch absente');
  SEnd:=SO+9+DL(SO+4);
  If Minor<=16 Then WriteLn('|SYSTEM           : TITLE=',AnsiTo850(DStr(SO+9+12)))
  Else Begin
   E:=SO+9+12;
   While E+4<=SEnd Do Begin
    RT:=DW(E); RL:=DW(E+2); Inc(E,4);
    If E+RL>SEnd Then Begin DAnomaly('|SYSTEM : enregistrement '+IntToStr(RT)+' tronque'); Break; End;
    Write('|SYSTEM ',RT:2,'        : ');
    Case RT Of
     1: WriteLn('TITLE=',AnsiTo850(DStr(E)));
     2: WriteLn('COPYRIGHT=',AnsiTo850(DStr(E)));
     3: WriteLn('CONTENTS=',HexL(DL(E)),'h (TOPICOFFSET)');
     4: WriteLn('CONFIG ',DStr(E));
     5: WriteLn('ICON (',RL,' octets)');
     6: Begin
         Write('WINDOW ',DStr(E+12));
         If DStr(E+12)<>DStr(E+2) Then Write(' (',DStr(E+2),')');
         If(DW(E) And 4)<>0 Then Write(' "',AnsiTo850(DStr(E+21)),'"');
         If(DW(E) And $78)<>0 Then Write(' (',DSW(E+72),',',DSW(E+74),',',DSW(E+76),',',DSW(E+78),')');
         If RL<>90 Then Write(' taille ',RL);
         WriteLn;
        End;
     8: WriteLn('CITATION=',AnsiTo850(DStr(E)));
     9: WriteLn('LCID=0x',HexL(DW(E+8)),' 0x',HexL(DW(E)),' 0x',HexL(DW(E+2)));
     10: WriteLn('CNT=',DStr(E));
     11: WriteLn('CHARSET=',DW(E));
     12: WriteLn('DEFFONT=',DStr(E+2),',',DByte(E),',',DByte(E+1));
     14: WriteLn('INDEX_SEPARATORS="',DStr(E),'"');
    Else WriteLn('type ',RT,' (',RL,' octets)');
    End;
    Inc(E,RL);
   End;
  End;
 End;
 { titres (|TTLBTREE) pour la liste des mots-cles }
 NumTopics:=0;
 Fo:=DFindDir('|TTLBTREE');
 If Fo>=0 Then Begin
  N:=DCollect(Fo,'|TTLBTREE');
  For I:=0 To N-1 Do
   If NumTopics<MAX_TOPICS Then Begin
    Inc(NumTopics);
    Topics[NumTopics].Offset:=DL(DEnt[I]);
    Topics[NumTopics].Title:=DStr(DEnt[I]+4);
   End;
 End;
 { chaque B-arbre }
 For I:=1 To NumDirEntries Do Begin
  Fo:=DirEntries[I].Ofs;
  If DW(Fo+9)=$293B Then Begin
    N:=DCollect(Fo,DirEntries[I].Name);
    Name:=DirEntries[I].Name;
    Write('B-arbre ',Name);
    For K:=Length(Name) To 9 Do Write(' ');
    WriteLn(': ''',DStruct,''', ',DPages,' page(s) de ',DPageSize,', ',DLevels,
            ' niveau(x), ',N,' entr'#130'e(s)');
   End;
 End;
 DumpKeywords('K');
 DumpKeywords('A');
 WriteLn('CRC-32 du fichier: ',HexL(CrcMem(0,DBLen,False)));
 If DBOut Then DAnomaly('lecture hors du fichier');
 FreeMem(DB,DBLen);
 If DBad=0 Then WriteLn('Structure        : valide') Else WriteLn('Structure        : ',DBad,' anomalie(s)');
 If DBad=0 Then Halt(0) Else Halt(1);
End;

Procedure ParseCommandLine;
Var I,J:Integer; A:TStr255; C:Char;
Begin
 If ParamCount=0 Then Begin ShowHelp; Halt(0); End;
 For I:=1 To ParamCount Do Begin
  A:=ParamStr(I);
  If(A='/?')Or(A='-?')Or(UpStr(A)='--HELP')Or(UpStr(A)='-H')Then Begin
   ShowHelp; Halt(0);
  End;
  If(UpStr(A)='/DUMP')Or(UpStr(A)='-DUMP')Then Begin
   If I<ParamCount Then DumpHelpFile(ParamStr(I+1));
   WriteLn('HC E',ERR_BAD_OPTION,': /DUMP attend un fichier .HLP');
   Halt(2);
  End;
  If(Length(A)>=1)And((A[1]='/')Or(A[1]='-'))Then Begin
   J:=1;
   While J<Length(A) Do Begin
    Inc(J);
    C:=A[J];
    If(C>='a')And(C<='z')Then C:=Chr(Ord(C)-32);
    Case C Of
     'W': Begin                     { /W30 /W31 /W4 : version (demande 277) }
           OptHelpVer:=ParseHelpVer(Copy(A,J+1,Length(A)-J));
           If OptHelpVer=0 Then Begin
            WriteLn('HC E',ERR_BAD_OPTION,': Version inconnue (/W30, /W31 ou /W4): ',A);
            Halt(2);
           End;
           J:=Length(A);
          End;
     '4': OptHelpVer     :=HV_40;
     '3': OptHelpVer     :=HV_31;
     'A': OptCompileAll  :=True;
     'C': OptCleanTmp    :=True;
     'E': OptStopOnError :=True;
     'L': OptMakeLog     :=True;
     'M': OptMoreInfo    :=True;
     'N': OptNoCompress  :=True;
     'P': OptKeepTmp     :=True;
     'Q': OptQuiet       :=True;
     'T': OptStats       :=True;
     'V': OptVerbose     :=True;
    Else
     Begin
      WriteLn('HC E',ERR_BAD_OPTION,': Option inconnue: ',A);
      Halt(2);
     End;
    End;
   End;
  End Else Begin
   If HpjPath<>'' Then Begin
    WriteLn('HC E',ERR_BAD_OPTION,': Un seul projet attendu.');
    Halt(2);
   End;
   HpjPath:=A;
  End;
 End;
 If HpjPath='' Then Begin
  WriteLn('HC : aucun fichier projet specifie.');
  Halt(2);
 End;
 If Pos('.',ExtractFileName(HpjPath))=0 Then HpjPath:=HpjPath+'.HPJ';
End;

{ ============================================================
  PROGRAMME PRINCIPAL
  ============================================================ }

Procedure InitGlobals;
Begin
 OptHelpVer:=0; HelpVer:=HV_31; ProjVersion:=0; ProjHCW:=False;
 ProjCitation:=''; ProjCnt:=''; ProjLcidSet:=False;
 ProjLcid[1]:=0; ProjLcid[2]:=0; ProjLcid[3]:=0;
 ProjCharset:=0; ProjCharsetSet:=False;
 ProjDefFont:=''; ProjDefFontSz:=8; ProjDefFontCs:=0; ProjIndexSep:='';
 Win4Options:=0; NumWinDefs:=0; NumCntLines:=0;
 CntName:=''; CntPath:=''; CntWritten:=False; CntBooks:=0; CntTopics:=0;
 ContentsIdx:=0; NumKwUnique:=0; NumAwUnique:=0; KwLeafPages:=0; KwLevels:=0;

 OptCompileAll:=False; OptCleanTmp:=False; OptStopOnError:=False;
 OptMakeLog:=False; OptMoreInfo:=False; OptNoCompress:=False;
 OptKeepTmp:=False; OptQuiet:=False; OptStats:=False; OptVerbose:=False;

 HpjPath:=''; HpjDir:=''; HlpPath:=''; LogPath:=''; ErrPath:='';
 LogOpen:=False; ErrOpen:=False; HlpOpen:=False;

 ProjTitle:=''; ProjCopyright:=''; ProjCompress:=True;
 ProjContents:=''; ProjReport:=False; ProjWarn:=3;
 ProjLang:=0; ProjOldKey:=False;
 ProjBmRoot:=''; ProjRoot:=''; ProjIcon:='';

 NumRtfFiles:=0; NumTopics:=0; NumMapEntries:=0;
 NumAliases:=0; NumBitmaps:=0; NumConfig:=0; NumKeywords:=0;

 ErrorCount:=0; WarnCount:=0;
 CtxResolved:=0; CtxUnresolved:=0;
 TotalRtfBytes:=0; OutputBytes:=0;
 TopicRawBytes:=0; TopicCompBytes:=0; CompressUsed:=False;

 GetNowTicks(StartTicks);
End;

Procedure PrintBanner;
Begin
 If OptQuiet Then Exit;
 WriteLn('Microsoft Help Compiler clone (HC) v',HC_VERSION);
End;

Procedure PrintStats;
Var Elapsed:Real;
Begin
 If OptQuiet And Not OptStats Then Exit;
 Elapsed:=ElapsedSeconds;
 WriteLn;
 WriteLn('--- Statistiques de compilation ---');
 WriteLn('Fichiers RTF traites  : ',NumRtfFiles);
 WriteLn('Topics decouverts     : ',NumTopics);
 WriteLn('Format produit        : ',HelpVerName(HelpVer));
 WriteLn('Mots-cles indexes     : ',NumKeywords,'  (K distincts: ',NumKwUnique,
         ', A distincts: ',NumAwUnique,')');
 If NumKwUnique>0 Then
  WriteLn('Index |KWBTREE        : ',KwLeafPages,' page(s) feuille(s), ',KwLevels,' niveau(x)');
 If NumWinDefs>0 Then
  WriteLn('Fenetres [WINDOWS]    : ',NumWinDefs);
 If CntName<>'' Then Begin
  If CntWritten Then Write('Contenu (.CNT) ecrit  : ') Else Write('Contenu (.CNT) lu     : ');
  WriteLn(CntName,'  (',CntBooks,' livre(s), ',CntTopics,' sujet(s))');
 End;
 WriteLn('Entrees [MAP]         : ',NumMapEntries,
         '  (resolues: ',CtxResolved,', non resolues: ',CtxUnresolved,')');
 WriteLn('Bitmaps               : ',NumBitmaps);
 WriteLn('Alias                 : ',NumAliases);
 WriteLn('Macros [CONFIG]       : ',NumConfig);
 WriteLn('Octets RTF lus        : ',TotalRtfBytes);
 WriteLn('Octets HLP ecrits     : ',OutputBytes);
 If CompressUsed And (TopicRawBytes>0) Then
  WriteLn('Compression |TOPIC    : ',TopicRawBytes,' -> ',TopicCompBytes,
          ' octets (',(TopicCompBytes*100) Div TopicRawBytes,'%)')
 Else
  WriteLn('Compression |TOPIC    : desactivee');
 WriteLn('Avertissements        : ',WarnCount);
 WriteLn('Erreurs               : ',ErrorCount);
 WriteLn('Temps total           : ',Elapsed:7:2,' s');
 If LogOpen Then Begin
  WriteLn(LogF);
  WriteLn(LogF,'Topics: ',NumTopics,'  Map: ',NumMapEntries,
          '  Bytes RTF: ',TotalRtfBytes,'  Bytes HLP: ',OutputBytes);
  WriteLn(LogF,'Temps: ',Elapsed:7:2,' s');
 End;
End;

Procedure CleanupTemporaries;
Var I:Integer; F:File;
Begin
 If OptKeepTmp Then Exit;
 If Not OptCleanTmp Then Exit;
 EmitVerbose('Nettoyage des fichiers temporaires...');
 { Aucune temporaire generee par ce clone, mais on respecte
   l'intention en supprimant un eventuel .GID associe. }
 Assign(F,ChangeExt(HpjPath,'.GID'));
 {$I-} Erase(F); {$I+}
 If IOResult<>0 Then; { ignore }
 If Not OptMakeLog Then Begin
  Assign(F,ChangeExt(HpjPath,'.LOG'));
  {$I-} Erase(F); {$I+}
  If IOResult<>0 Then;
 End;
 I:=0; If I=0 Then ; { silence }
End;

Var I:Integer;

BEGIN
 InitGlobals;
 ParseCommandLine;
 HpjDir:=ExtractFileDir(HpjPath);
 HlpPath:=ChangeExt(HpjPath,'.HLP');
 LogPath:=ChangeExt(HpjPath,'.LOG');
 ErrPath:=ChangeExt(HpjPath,'.ERR');

 PrintBanner;
 OpenLogs;
 Emit('Compilation du projet : '+HpjPath);

 If Not FileExists(HpjPath) Then Begin
  EmitError(ERR_HPJ_NOTFOUND,'Projet introuvable: '+HpjPath);
  CloseLogs;
  Halt(2);
 End;

 ReadHPJ(HpjPath);

 If NumRtfFiles=0 Then
  EmitError(ERR_NO_FILES,'Aucun fichier RTF declare dans [FILES].');

 EmitVerbose('Scan des fichiers source...');
 For I:=1 To NumRtfFiles Do
  If RtfFiles[I].Exists Then ScanRTF(I);

 EmitVerbose('Verification de la table de mappage...');
 VerifyMap;
 DetermineVersion;
 FindContentsTopic;

 If ErrorCount=0 Then ProcessContents;
 If ErrorCount=0 Then
  WriteHelpFile
 Else
  Emit('Compilation echouee : '+IntToStr(ErrorCount)+' erreur(s).');

 PrintStats;
 CleanupTemporaries;
 CloseLogs;

 If ErrorCount>0 Then Halt(1)
 Else If WarnCount>0 Then Halt(0)
 Else Halt(0);
END.
