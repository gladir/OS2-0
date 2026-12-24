{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2025
  @website(https://www.gladir.com/dev-cools)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Free Pascal 3.2 (-Mtp))
  @description: LINK - editeur de liens OMF compatible Microsoft LINK et
                LINK386 : programmes MS-DOS (MZ et .COM), OS/2 1.x (NE
                16 bits), OS/2 2.x et Warp (LX 32 bits) et Windows (PE
                32 bits). Porte de LINK.PAS du depot DEV-COOLS pour
                OS2-Zero.
}

{ ======================================================================
  LINK.PAS - editeur de liens d'OS2-Zero
  ======================================================================

  Origine
  -------
  LINK.PAS du depot DEV-COOLS (Turbo Pascal 7 / Free Pascal) : un
  editeur de liens OMF qui ecrivait des executables MS-DOS (MZ). Il a ete
  porte sur OS2-Zero (commande de CMD.EXE, compilee par OS2PC) et elargi
  pour produire aussi les formats d'OS/2 et de Windows. On en a garde :
  la syntaxe de la ligne de commande (champs separes par des virgules,
  fichier reponse @, point-virgule final), les options (/MAP, /STACK,
  /CPARMAXALLOC, /DOSSEG, /DSALLOCATE, /HIGH, /NOD, /NOG, /NOI, /SE,
  /LINENUMBERS, /TRACE, /PAUSE...), la recherche dans les bibliotheques
  .LIB, les enregistrements OMF reconnus et la carte (.MAP). Le coeur de
  l'edition de liens a ete recrit : l'original placait chaque SEGDEF bout
  a bout sans reunir les segments de meme nom, ne lisait pas les threads
  des FIXUPP, n'ajustait pas la valeur des corrections de segment et ne
  resolvait pas les references externes (un programme de plusieurs
  modules ne pouvait pas fonctionner).

  Syntaxe (comme LINK de Microsoft et LINK386 d'OS/2)
  ---------------------------------------------------
    LINK objets[+objets...] [,executable [,carte [,bibliotheques [,def]]]] [;]
    LINK @fichier_reponse
  Les options (/xxx) peuvent etre placees n'importe ou. Un champ vide
  prend la valeur par defaut (nom du premier objet, .EXE). Le
  point-virgule termine la ligne : les champs restants prennent leur
  valeur par defaut.

  Fonctionnement
  --------------
  1. Passe 1 : chaque module objet (fichiers .OBJ, puis modules tires des
     bibliotheques) est lu enregistrement par enregistrement. Les
     segments logiques (SEGDEF) de meme nom et de meme classe sont reunis
     (combinaison PUBLIC, STACK ou COMMON ; les segments PRIVATE restent
     seuls) ; chaque SEGDEF d'un module devient une "contribution" (un
     segment global et un deplacement). Les groupes (GRPDEF), les
     symboles publics (PUBDEF, LPUBDEF), les externes (EXTDEF, LEXTDEF,
     CEXTDEF), les variables communes (COMDEF), les alias (ALIAS), les
     bibliotheques par defaut (COMENT 9Fh) et les importations (COMENT
     A0h/01h, IMPDEF) sont notes.
  2. Bibliotheques (.LIB, format de LIB de Microsoft : en-tete F0h,
     modules alignes sur la taille de page, dictionnaire) : tant qu'il
     reste des externes non resolus, les modules qui les definissent sont
     ajoutes et lus (passe 1). La variable LIB donne d'autres repertoires.
  3. Choix du format de sortie (voir plus bas), puis resolution :
     importations du fichier .DEF (IMPORTS) et des enregistrements IMPDEF,
     importations automatiques (/API), variables communes (placees dans un
     segment c_common de classe BSS), alias. Un externe qui reste non
     resolu est une erreur (L2029) : aucun executable n'est ecrit.
  4. Disposition : les segments sont ordonnes (par classe, dans l'ordre
     d'apparition, ou selon /DOSSEG) et recoivent une adresse "lineaire"
     dans une image en memoire (pages de 4 Ko allouees a la demande) :
     adresse dans le module de chargement (MZ, .COM), segment physique
     (NE : un groupe ou un segment seul par segment NE), objet (LX : code,
     donnees, pile) ou section (PE : .text, .data, .idata).
  5. Passe 2 : les donnees (LEDATA, LIDATA itere) sont copiees dans
     l'image et les corrections (FIXUPP, avec leurs threads ; BAKPAT) sont
     calculees : cible (segment, groupe, externe, numero de trame) plus
     deplacement, trame (segment, groupe, externe, emplacement, cible),
     relative a la trame (M=1) ou a l'emplacement (M=0). Comme le LINK de
     Microsoft, la valeur calculee s'ajoute au contenu de l'emplacement.
     Ce qui ne peut pas etre resolu a l'edition de liens devient une
     relocation du format : MZ (mot de segment), NE (selecteur, pointeur
     16:16, importations par ordinal ou par nom), LX (corrections
     internes 32 bits, relatives et importations) ; dans un PE l'image
     est liee a son adresse (/BASE, 00400000h) et les importations
     passent par la table d'adresses (IAT) : un appel direct a une
     fonction importee va a une petite souche JMP [IAT] ajoutee au code,
     une reference a __imp_NOM (ou __imp__NOM) designe l'entree de l'IAT.
  6. Ecriture de l'executable, puis de la carte (/MAP).

  Formats de sortie et choix
  --------------------------
    DOS (MZ)  : programme MS-DOS .EXE (machine virtuelle DOS d'OS2-Zero) ;
                en-tete, table de relocations, SS:SP sur le segment de
                pile (une pile de /STACK octets, 2048 par defaut, est
                ajoutee s'il n'y en a pas), CS:IP sur l'adresse de depart
                du module principal (MODEND) ; les segments sans donnees
                de la fin de l'image ne sont pas ecrits (MINALLOC).
    COM       : /TINY ou /FORMAT:COM : image a partir de 100h (ORG 100h),
                sans reference de segment relogeable, point d'entree
                0100h, 64 Ko au plus.
    NE        : OS/2 1.x (16 bits, Windows 3.x avec EXETYPE WINDOWS) ;
                chaque groupe (DGROUP...) ou segment hors groupe devient un
                segment NE ; DGROUP est le segment de donnees automatique ;
                les appels aux API (DOSCALLS, VIOCALLS, KBDCALLS...) sont
                des importations par ordinal (relocations additives).
    LX        : OS/2 2.x, Warp et OS2-Zero (32 bits, segments USE32) ;
                objets code, donnees et pile, pages de 4 Ko, corrections
                internes et importations (DOSCALLS.282 pour DosWrite...).
    PE        : Windows (Win32, i386) console ou fenetre (/SUBSYSTEM),
                sections .text, .data et .idata, lie a 00400000h
                (adresse exigee par OS2-Zero) sans relocations de base.
  Le format est choisi, dans cet ordre, par l'option /FORMAT:DOS|COM|NE|
  LX|PE (ou /DOS, /TINY, /NE, /LX, /PE), par /SUBSYSTEM (PE), par le
  fichier .DEF (EXETYPE DOS, EXETYPE OS2 ou une ligne NAME : NE ou LX
  selon les segments, EXETYPE WINDOWS : NE ou PE, EXETYPE NT : PE), et
  sinon par les objets : segments 32 bits -> LX (ou PE si les externes
  portent les decorations de Win32 : _Nom@n, __imp_), 16 bits -> MS-DOS.

  Fichier .DEF (5e champ ou /DEF:fichier)
  ---------------------------------------
    NAME [nom] [WINDOWAPI|WINDOWCOMPAT|NOTWINDOWCOMPAT]
    DESCRIPTION 'texte'      EXETYPE OS2|WINDOWS|DOS|NT
    STUB 'fichier.exe'       HEAPSIZE n        STACKSIZE n
    IMPORTS
      [interne=]MODULE.nom   ou   [interne=]MODULE.ordinal
  (CODE, DATA, SEGMENTS, PROTMODE, OLD : acceptes et ignores ; LIBRARY
  et EXPORTS : les DLL ne sont pas produites.)

  Importations automatiques (/API)
  --------------------------------
  Les externes restants sont importes : NE -> DOSCALLS, VIOCALLS,
  KBDCALLS, NLS, MSG (ordinaux 16 bits connus d'API16.DLL d'OS2-Zero,
  DOSWRITE = DOSCALLS.138, DOSEXIT = DOSCALLS.5...) ; LX -> DOSCALLS
  (ordinaux 32 bits, DosWrite = 282, DosExit = 234, la meme table
  qu'OS2PC) ; PE -> KERNEL32.DLL par nom (un "_" initial et un suffixe
  "@n" stdcall sont enleves).

  Objets de MASM.PAS (OS2-Zero)
  -----------------------------
  Le MASM d'OS2-Zero (version 1.0, commentaire "Assembled by MASM.PAS
  1.0") ecrivait des corrections qui s'ecartent de l'OMF : mot LOCAT dans
  l'ordre Intel (octet de poids faible en premier), pas de donnee de
  trame, deplacement deja ecrit dans les donnees, MODEND avec un octet de
  plus, et en tete du premier FIXUPP des corrections a l'offset 0
  laissees par sa passe 1. LINK reconnait ces modules a leur
  commentaire et les lit en consequence (trame = cible, corrections non
  additives, corrections parasites ignorees) : MASM HELLO puis
  LINK HELLO; donne le meme programme que MASM /EXE HELLO.
  Depuis la version 1.1 de MASM.PAS (commentaire "Assembled by MASM.PAS
  1.1", demande 169), MASM ecrit des objets OMF conformes (LOCAT octet
  fort d'abord, cadre F5, groupe DGROUP nomme, MODEND normal) : LINK les
  lit par le chemin ordinaire, comme ceux de TASM, de NASM (-f obj) ou
  de Turbo Pascal, et donne les memes programmes qu'avec les objets 1.0
  (exemples de C:\MASM : HELLO, ARITH, FIBO, MACRO, CALLSUB, COMHELLO,
  en MS-DOS, .COM et NE). La lecture a l'ancienne ne sert plus qu'aux
  objets 1.0 deja ecrits.

  Limites
  -------
  Pas de DLL (LIBRARY/EXPORTS), pas de recouvrements (overlays), pas
  d'EXEPACK (/EXEPACK est accepte et ignore), COMDAT ignores, corrections
  dans un LIDATA appliquees a la premiere repetition seulement, segments
  16 bits refuses en LX et en PE. Le noyau d'OS2-Zero n'importe que par
  nom dans un PE et seulement par ordinal dans un NE ; il execute les NE
  d'OS/2 (pas ceux de Windows 3.x). Un PE appelle les fonctions de
  Win32 exportees par le noyau (WriteFile, GetStdHandle, ExitProcess...)
  avec la convention stdcall de Windows, un LX celles de DOSCALLS avec la
  convention _System d'OS/2, un NE les API 16 bits avec la convention
  Pascal (arguments de gauche a droite, pile rendue par la fonction).

  Changements faits pour OS2-Zero
  -------------------------------
  - Messages en francais (page de code 850), banniere OS2-Zero, codes
    d'erreur de style Microsoft (L1xxx fatal, L2xxx erreur, L4xxx
    avertissement) ; code de retour 0, 2 (erreurs) ou 4 (erreur fatale).
  - Tables dans le tas, compteurs en LongInt (Integer = 16 bits sous
    OS2PC), image en pages de 4 Ko : de gros programmes 32 bits passent.
  - Modules des bibliotheques lus directement dans le .LIB (l'original
    les copiait dans des fichiers ~LNKLIBn.OBJ).
  - Nouvelles options : /FORMAT, /DOS, /TINY, /NE, /LX, /PE, /SUBSYSTEM,
    /BASE, /ENTRY, /DEF, /API, /PMTYPE, /HEAP, /NOLOGO, /INFORMATION.
  ====================================================================== }

Program LINK;

{$R-,S-,I-}

{$IFNDEF OS2PC}
Uses Dos;
{$ENDIF}

Const
  LINK_VER    = '2.0';
  MAX_GSEG    = 1024;     { segments globaux (apres combinaison) }
  MAX_GRP     = 128;      { groupes }
  MAX_SYM     = 32000;    { symboles }
  HASH_N      = 2048;     { entrees de la table de hachage }
  MAX_IMP     = 4096;     { importations }
  MAX_MOD     = 2048;     { modules (objets et modules de bibliotheques) }
  MAX_LIB     = 64;       { bibliotheques }
  MAX_CONTRIB = 32000;    { SEGDEF de tous les modules }
  MAX_EXTMAP  = 65000;    { EXTDEF de tous les modules }
  MAX_GRPMAP  = 8000;     { GRPDEF de tous les modules }
  MAX_MLN     = 4096;     { LNAMES d'un module }
  MAX_REL     = 65000;    { relocations du fichier de sortie }
  MAX_LINES   = 8192;     { numeros de lignes (carte) }
  MAX_ALIAS   = 1024;
  MAX_UNIT    = 250;      { segments NE, objets LX, sections PE }
  PG_SIZE     = 4096;     { page de l'image en memoire }
  MAX_PG      = 16384;    { 64 Mo d'espace lineaire }
  MAX_OBJ     = 256;      { fichiers objets de la ligne de commande }

  FMT_NONE = 0; FMT_DOS = 1; FMT_COM = 2; FMT_NE = 3; FMT_LX = 4; FMT_PE = 5;

  SK_UNDEF = 0; SK_PUB = 1; SK_ABS = 2; SK_IMP = 3; SK_COMM = 4;
  SK_ALIAS = 5; SK_IMPPTR = 6;

  { genres de relocations du fichier de sortie }
  RK_MZ  = 0;   { mot de segment d'un MZ }
  RK_INT = 1;   { NE/LX : reference interne (NE : segment ; LX : adresse) }
  RK_IMP = 2;   { NE/LX : importation }

  { genres de cible et de trame d'une correction }
  TK_LIN = 0; TK_ABS = 1; TK_IMP = 2;
  FK_LIN = 0; FK_ABS = 1; FK_IMP = 2;

  DEF_STACK_DOS = 2048;
  DEF_STACK_NE  = 4096;
  DEF_STACK_LX  = 65536;
  DEF_STACK_PE  = 1048576;

Type
  TStr40  = String[40];
  TName   = String[80];
  TPath   = String[127];
  PByteArr = ^TByteArr;
  TByteArr = Array[0..69999] Of Byte;
  PLongArr = ^TLongArr;
  TLongArr = Array[0..99999] Of LongInt;
  PPage    = ^TPage;
  TPage    = Array[0..PG_SIZE - 1] Of Byte;

  { segment global : reunion des SEGDEF de meme nom et de meme classe }
  PGSeg = ^TGSeg;
  TGSeg = Record
    Name, Cls : TStr40;
    Align     : LongInt;    { alignement en octets }
    Comb      : LongInt;    { combinaison OMF (0 prive, 2 public, 5 pile, 6 commun) }
    Use32     : Boolean;
    IsAbs     : Boolean;    { segment AT (pas dans l'image) }
    AbsFrame  : LongInt;
    Size      : LongInt;
    Lin       : LongInt;    { adresse dans l'image }
    Grp       : LongInt;    { groupe (0 : aucun) }
    HasData   : Boolean;
    UnitNo    : LongInt;    { segment NE, objet LX, section PE }
    Rank      : LongInt;    { cle de l'ordre de disposition }
  End;

  PGrp = ^TGrp;
  TGrp = Record
    Name   : TStr40;
    Lin    : LongInt;       { plus petite adresse d'un membre (-1 : aucun) }
    UnitNo : LongInt;
  End;

  PSym = ^TSym;
  TSym = Record
    Key, Name : TName;
    Kind      : Byte;
    Ref       : Boolean;    { reference par un EXTDEF }
    SegNo     : LongInt;    { segment global (PUB), trame (ABS), symbole (ALIAS) }
    Grp       : LongInt;    { groupe de base du PUBDEF }
    Off       : LongInt;
    Imp       : LongInt;    { importation (IMP, IMPPTR) }
    Size      : LongInt;    { taille d'une variable commune }
    Next      : LongInt;    { chaine de hachage }
    ModNo     : LongInt;    { module qui le definit }
  End;

  PImp = ^TImp;
  TImp = Record
    Name     : TName;       { nom interne (celui des objets) }
    Module   : TStr40;
    Entry    : TName;       { nom dans le module ('' : par ordinal) }
    Ordn     : LongInt;     { ordinal (0 : par nom) }
    Used     : Boolean;
    ModIdx, NameOfs, Slot, SlotLin, ThunkLin, HintRva : LongInt;
  End;

  PModIn = ^TModIn;
  TModIn = Record
    FName    : TPath;
    StartPos, EndPos : LongInt;
    LibNo    : LongInt;     { 0 : objet de la ligne de commande }
    Name     : TStr40;
    CBase, NSeg, EBase, NExt, GBase, NGrp : LongInt;
    Compat   : Boolean;     { objet de MASM.PAS 1.0 }
  End;

  PAlias = ^TAlias;
  TAlias = Record
    Name, Sub : TName;
  End;

  TLNArr = Array[1..MAX_MLN] Of TStr40;
  PLNArr = ^TLNArr;
  TSymArr = Array[1..MAX_SYM] Of PSym;
  PSymArr = ^TSymArr;

Var
  { --- segments, groupes, symboles, importations --- }
  GSeg      : Array[1..MAX_GSEG] Of PGSeg;
  GSegCnt   : LongInt;
  Grps      : Array[1..MAX_GRP] Of PGrp;
  GrpCnt    : LongInt;
  Syms      : PSymArr;
  SymCnt    : LongInt;
  SymHead   : Array[0..HASH_N - 1] Of LongInt;
  Imps      : Array[1..MAX_IMP] Of PImp;
  ImpCnt    : LongInt;
  Aliases   : Array[1..MAX_ALIAS] Of PAlias;
  AliasCnt  : LongInt;
  Mods      : Array[1..MAX_MOD] Of PModIn;
  ModCnt    : LongInt;
  CSeg, COfs, CLen : PLongArr;      { contributions }
  ContribCnt : LongInt;
  ExtMap    : PLongArr;
  ExtMapCnt : LongInt;
  GrpMap    : PLongArr;
  GrpMapCnt : LongInt;
  LNm       : PLNArr;
  LnCount   : LongInt;

  { --- image et relocations --- }
  ImgPg     : Array[0..MAX_PG - 1] Of PPage;
  RelLin, RelVal, RelAdd : PLongArr;
  RelSrc, RelKind : PByteArr;
  RelCnt    : LongInt;
  LinSeg, LinOfs, LinNum : PLongArr;
  LineCnt   : LongInt;

  { --- disposition --- }
  Fmt       : LongInt;
  UBase, USize, UData, UKind : Array[0..MAX_UNIT] Of LongInt;
  UName     : Array[0..MAX_UNIT] Of TStr40;
  UnitCnt   : LongInt;
  ImgTotal, FileEnd : LongInt;
  StackSeg  : LongInt;
  EntryLin, EntrySeg : LongInt;
  HasEntry  : Boolean;
  EntKind, EntC, EntSym, EntDisp, EntFrSeg : LongInt;
  ImageBase : LongInt;
  ThunkSeg, SlotSeg, IdataSeg : LongInt;
  TextSect, DataSect, IdataSect : LongInt;
  IdataRva, IdataSize, IatRva, IatSize, NDll : LongInt;
  AutoUnit  : LongInt;

  { --- lecture des objets --- }
  InF       : File;
  InOpen    : Boolean;
  InPos, InEnd : LongInt;
  RecType   : Byte;
  RecLen, RP, RL : LongInt;
  Rec       : PByteArr;
  RecBad    : Boolean;
  CurMod    : LongInt;
  CompatMod : Boolean;

  { --- passe 2 : corrections --- }
  LDSeg, LDLin, LDC : LongInt;
  LDIter    : Boolean;
  FTM, FTD, TTM, TTD : Array[0..3] Of LongInt;
  LISkip    : LongInt;
  WarnLIFix, WarnComdat, WarnExp : Boolean;

  { --- sortie --- }
  OutF      : File;
  OBuf      : Array[0..8191] Of Byte;
  OCnt, OPos : LongInt;

  { --- ligne de commande et options --- }
  ObjList   : Array[1..MAX_OBJ] Of TPath;
  ObjCnt    : LongInt;
  LibList   : Array[1..MAX_LIB] Of TPath;
  LibCnt, CmdLibCnt : LongInt;
  LibLoaded : Array[1..MAX_LIB] Of Boolean;
  ExeFileName, MapFileName, DefFileName : TPath;
  ExeNamed  : Boolean;
  MapRequested, PublicsMapRequested, LineNumbersRequested : Boolean;
  NoDefaultLibrarySearch, NoGroupAssociation, NoIgnoreCase : Boolean;
  DosSegOrdering, DsAllocateTop, ExePackRequested, HighLoadRequested : Boolean;
  PauseRequested, OverlayInterruptSet, NoLogo, InfoMode, AutoApi : Boolean;
  TraceLibRequested, TraceLibSymbolsRequested : Boolean;
  TraceLibNameFilter : TPath;
  TraceSymNameFilter : TStr40;
  OverlayInterruptValue : LongInt;
  MaxAllocParagraphs : LongInt;
  MaxSegmentsOption : LongInt;
  StackSize : LongInt;
  StackSet  : Boolean;
  HeapSize  : LongInt;
  FmtOpt    : LongInt;
  SubSystem : LongInt;      { 0 : non precise, 2 fenetre, 3 console }
  EntryName : TName;
  BaseSet   : Boolean;
  AppType   : LongInt;      { 0 : defaut, 1 NOTWINDOWCOMPAT, 2 WINDOWCOMPAT, 3 WINDOWAPI }
  SpecField : LongInt;
  SpecTerminated : Boolean;
  SpecCurrentItem : TPath;
  ResponseDepth : LongInt;

  { --- fichier .DEF --- }
  DefSeen   : Boolean;
  DefName, DefExeType : TStr40;
  DefDesc   : TPath;
  DefStub   : TPath;
  DefIsLib  : Boolean;

  { --- statistiques --- }
  ErrCount, WarnCount : LongInt;
  LibModulesScanned, LibModulesLoaded, LibPasses : LongInt;
  I         : LongInt;
Const
  { ordinaux des API d'OS/2 2.x (DOSCALLS 32 bits : meme table qu'OS2PC)
    et d'OS/2 1.x (16 bits : modules connus d'API16.DLL d'OS2-Zero) }
  API32_N = 13;
  API32 : Array[1..API32_N] Of String[250] = (
    '|DOSACKNOWLEDGESIGNALEXCEPTION=418|DOSADDMUXWAITSEM=341|DOSALIASMEM=298|DOSALLOCMEM=299|DOSALLOCSHAREDMEM=300|DOSALLOCTHREADLOCALMEMORY=454|DOSASYNCTIMER=350|DOSBEEP=286|DOSCALLNPIPE=240|DOSCANCELLOCKREQUEST=429|DOSCLOSE=257',
    '|DOSCLOSEEVENTSEM=326|DOSCLOSEMUTEXSEM=333|DOSCLOSEMUXWAITSEM=339|DOSCLOSEVDD=310|DOSCONNECTNPIPE=241|DOSCOPY=258|DOSCREATEDIR=270|DOSCREATEEVENTSEM=324|DOSCREATEMUTEXSEM=331|DOSCREATEMUXWAITSEM=337|DOSCREATENPIPE=243|DOSCREATEPIPE=239',
    '|DOSCREATETHREAD=311|DOSDEBUG=317|DOSDELETE=259|DOSDELETEDIR=226|DOSDELETEMUXWAITSEM=342|DOSDEVCONFIG=231|DOSDEVIOCTL=284|DOSDISCONNECTNPIPE=242|DOSDUPHANDLE=260|DOSEDITNAME=261|DOSENTERCRITSEC=232|DOSENTERMUSTCOMPLETE=380',
    '|DOSENUMATTRIBUTE=372|DOSERRCLASS=211|DOSERROR=212|DOSEXECPGM=283|DOSEXIT=234|DOSEXITCRITSEC=233|DOSEXITLIST=296|DOSEXITMUSTCOMPLETE=381|DOSFINDCLOSE=263|DOSFINDFIRST=264|DOSFINDNEXT=265|DOSFORCEDELETE=110|DOSFREEMEM=304|DOSFREEMODULE=322',
    '|DOSFREERESOURCE=353|DOSFREETHREADLOCALMEMORY=455|DOSFSATTACH=269|DOSFSCTL=285|DOSGETDATETIME=230|DOSGETINFOBLOCKS=312|DOSGETNAMEDSHAREDMEM=301|DOSGETRESOURCE=352|DOSGETSHAREDMEM=302|DOSGIVESHAREDMEM=303|DOSKILLPROCESS=235|DOSKILLTHREAD=111',
    '|DOSLOADMODULE=318|DOSMOVE=271|DOSOPEN=273|DOSOPENEVENTSEM=325|DOSOPENMUTEXSEM=332|DOSOPENMUXWAITSEM=338|DOSOPENVDD=308|DOSPEEKNPIPE=244|DOSPHYSICALDISK=287|DOSPOSTEVENTSEM=328|DOSQUERYAPPTYPE=323|DOSQUERYCP=291|DOSQUERYCURRENTDIR=274',
    '|DOSQUERYCURRENTDISK=275|DOSQUERYEVENTSEM=330|DOSQUERYFHSTATE=276|DOSQUERYFILEINFO=279|DOSQUERYFSATTACH=277|DOSQUERYFSINFO=278|DOSQUERYHTYPE=224|DOSQUERYMEM=306|DOSQUERYMEMSTATE=307|DOSQUERYMODULEHANDLE=319|DOSQUERYMODULENAME=320',
    '|DOSQUERYMUTEXSEM=336|DOSQUERYMUXWAITSEM=343|DOSQUERYNPHSTATE=245|DOSQUERYNPIPEINFO=248|DOSQUERYNPIPESEMSTATE=249|DOSQUERYPATHINFO=223|DOSQUERYPROCADDR=321|DOSQUERYPROCTYPE=586|DOSQUERYRESOURCESIZE=572|DOSQUERYSYSINFO=348|DOSQUERYVERIFY=225',
    '|DOSRAISEEXCEPTION=356|DOSREAD=281|DOSRELEASEMUTEXSEM=335|DOSREPLACEMODULE=417|DOSREQUESTMUTEXSEM=334|DOSREQUESTVDD=309|DOSRESETBUFFER=254|DOSRESETEVENTSEM=327|DOSRESUMETHREAD=237|DOSSCANENV=227|DOSSEARCHPATH=228|DOSSENDSIGNALEXCEPTION=379',
    '|DOSSETCP=288|DOSSETCURRENTDIR=255|DOSSETDATETIME=292|DOSSETDEFAULTDISK=220|DOSSETEXCEPTIONHANDLER=354|DOSSETFHSTATE=221|DOSSETFILEINFO=218|DOSSETFILELOCKS=428|DOSSETFILEPTR=256|DOSSETFILESIZE=272|DOSSETFSINFO=222|DOSSETMAXFH=209',
    '|DOSSETMEM=305|DOSSETNPHSTATE=250|DOSSETNPIPESEM=251|DOSSETPATHINFO=219|DOSSETPRIORITY=236|DOSSETPROCESSCP=289|DOSSETRELMAXFH=382|DOSSETSIGNALEXCEPTIONFOCUS=378|DOSSETVERIFY=210|DOSSHUTDOWN=415|DOSSLEEP=229|DOSSTARTTIMER=351',
    '|DOSSTOPTIMER=290|DOSSUBALLOCMEM=345|DOSSUBFREEMEM=346|DOSSUBSETMEM=344|DOSSUBUNSETMEM=347|DOSSUSPENDTHREAD=238|DOSTMRQUERYFREQ=362|DOSTMRQUERYTIME=363|DOSTRANSACTNPIPE=252|DOSUNSETEXCEPTIONHANDLER=355|DOSUNWINDEXCEPTION=357',
    '|DOSWAITCHILD=280|DOSWAITEVENTSEM=329|DOSWAITMUXWAITSEM=340|DOSWAITNPIPE=253|DOSWAITTHREAD=349|DOSWRITE=282|');

  API16_N = 7;
  API16 : Array[1..API16_N] Of String[250] = (
    '|DOSCALLS.DOSENTERCRITSEC=3|DOSCALLS.DOSEXIT=5|DOSCALLS.DOSSETSIGHANDLER=14|DOSCALLS.DOSSEMSETWAIT=20|DOSCALLS.DOSSLEEP=32|DOSCALLS.DOSGETDATETIME=33|DOSCALLS.DOSALLOCSEG=34|DOSCALLS.DOSREALLOCSEG=38|DOSCALLS.DOSFREESEG=39',
    '|DOSCALLS.DOSGETMACHINEMODE=49|DOSCALLS.DOSBEEP=50|DOSCALLS.DOSCHGFILEPTR=58|DOSCALLS.DOSCLOSE=59|DOSCALLS.DOSDELETE=60|DOSCALLS.DOSFINDCLOSE=63|DOSCALLS.DOSFINDNEXT=65|DOSCALLS.DOSMKDIR=66|DOSCALLS.DOSOPEN=70|DOSCALLS.DOSQCURDIR=71',
    '|DOSCALLS.DOSQCURDISK=72|DOSCALLS.DOSQFILEINFO=74|DOSCALLS.DOSQFILEMODE=75|DOSCALLS.DOSQHANDTYPE=77|DOSCALLS.DOSSETFILEINFO=83|DOSCALLS.DOSSETFILEMODE=84|DOSCALLS.DOSSETVERIFY=86|DOSCALLS.DOSSETVEC=89|DOSCALLS.DOSGETENV=91',
    '|DOSCALLS.DOSGETVERSION=92|DOSCALLS.DOSOPEN2=95|DOSCALLS.DOSQPATHINFO=98|DOSCALLS.DOSERROR=120|DOSCALLS.DOSREAD=137|DOSCALLS.DOSWRITE=138|DOSCALLS.DOSSEMCLEAR=141|DOSCALLS.DOSSEMWAIT=142|DOSCALLS.DOSSEMSET=143|DOSCALLS.DOSEXECPGM=144',
    '|DOSCALLS.DOSCREATETHREAD=145|DOSCALLS.DOSFINDFIRST2=184|DOSCALLS.DOSENUMATTRIBUTE=204|KBDCALLS.KBDCHARIN=4|KBDCALLS.KBDGETSTATUS=10|KBDCALLS.KBDSETSTATUS=11|KBDCALLS.KBDFLUSHBUFFER=13|KBDCALLS.KBDPEEK=22|VIOCALLS.VIOWRTCHARSTR=13',
    '|VIOCALLS.VIOWRTTTY=19|VIOCALLS.VIOWRTNATTR=26|VIOCALLS.VIOGETCURTYPE=27|VIOCALLS.VIOSETCURTYPE=32|VIOCALLS.VIOGETCONFIG=46|VIOCALLS.VIOWRTNCELL=52|VIOCALLS.VIOWRTNCHAR=53|NLS.DOSCASEMAP=1|NLS.DOSGETDBCSEV=4|MSG.DOSPUTMESSAGE=1',
    '|MSG.DOSTRUEGETMESSAGE=2|');


Const
  MAX_LMOD = 4096;        { modules des bibliotheques }
  MAX_LPUB = 32000;       { symboles publics des bibliotheques }

Type
  PStrP = ^String;
  TStrPArr = Array[1..MAX_LPUB] Of PStrP;
  PStrPArr = ^TStrPArr;

Var
  LMStart, LMEnd, LMLib, LMDone : PLongArr;
  LMCnt     : LongInt;
  LPubKey   : PStrPArr;
  LPubMod, LPubNext : PLongArr;
  LPubCnt   : LongInt;
  LPubHead  : Array[0..HASH_N - 1] Of LongInt;
  LibPgSize : LongInt;

{ ====================================================================
  Utilitaires
  ==================================================================== }

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function IStr(L : LongInt) : String;
Var S : String;
Begin
  Str(L, S);
  IStr := S;
End;

Function HexN(L, N : LongInt) : String;
Const HD : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := HD[(L And 15) + 1] + S;
    L := L Shr 4;
  End;
  HexN := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9) Or
        (S[Length(S)] = #13) Or (S[Length(S)] = #10)) Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function AlignUp(X, A : LongInt) : LongInt;
Begin
  If A <= 1 Then AlignUp := X
  Else AlignUp := ((X + A - 1) Div A) * A;
End;

{ nombre : decimal, 0x... ou ...H (hexadecimal) ; rend False si invalide }
Function ParseNum(S : String; Var V : LongInt) : Boolean;
Var K, D : LongInt; Hx : Boolean;
Begin
  ParseNum := False;
  V := 0;
  S := UpStr(TrimS(S));
  If S = '' Then Exit;
  Hx := False;
  If (Length(S) > 2) And (S[1] = '0') And (S[2] = 'X') Then
  Begin
    Hx := True; Delete(S, 1, 2);
  End
  Else If (Length(S) > 1) And (S[Length(S)] = 'H') Then
  Begin
    Hx := True; Delete(S, Length(S), 1);
  End;
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then D := Ord(S[K]) - 48
    Else If Hx And (S[K] >= 'A') And (S[K] <= 'F') Then D := Ord(S[K]) - 55
    Else Exit;
    If Hx Then V := V * 16 + D Else V := V * 10 + D;
  End;
  ParseNum := True;
End;

{ nom de fichier : partie sans repertoire }
Function BaseOf(S : String) : String;
Var K : LongInt;
Begin
  For K := Length(S) DownTo 1 Do
    If (S[K] = '\') Or (S[K] = '/') Or (S[K] = ':') Then
    Begin
      BaseOf := Copy(S, K + 1, 255);
      Exit;
    End;
  BaseOf := S;
End;

Function HasExt(S : String) : Boolean;
Var B : String;
Begin
  B := BaseOf(S);
  HasExt := Pos('.', B) > 0;
End;

{ remplacer l'extension (ou l'ajouter) }
Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  For K := Length(S) DownTo 1 Do
  Begin
    If (S[K] = '\') Or (S[K] = '/') Or (S[K] = ':') Then Break;
    If S[K] = '.' Then
    Begin
      ChangeExt := Copy(S, 1, K - 1) + E;
      Exit;
    End;
  End;
  ChangeExt := S + E;
End;

Function DefaultExt(S, E : String) : String;
Begin
  If HasExt(S) Then DefaultExt := S Else DefaultExt := S + E;
End;

Function FileExists(S : String) : Boolean;
Var F : File;
Begin
  Assign(F, S);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End
  Else FileExists := False;
End;

{ ====================================================================
  Messages (style du LINK de Microsoft)
  ==================================================================== }

Procedure Warn(Code : LongInt; S : String);
Begin
  WriteLn('LINK : avertissement L', Code, ' : ', S);
  Inc(WarnCount);
End;

Procedure Err(Code : LongInt; S : String);
Begin
  WriteLn('LINK : erreur L', Code, ' : ', S);
  Inc(ErrCount);
End;

Procedure Fatal(Code : LongInt; S : String);
Begin
  WriteLn('LINK : erreur fatale L', Code, ' : ', S);
  Halt(4);
End;

Procedure NoMem;
Begin
  Fatal(1102, 'm'#130'moire insuffisante');
End;

Function ModName(M : LongInt) : String;
Begin
  If (M >= 1) And (M <= ModCnt) Then
  Begin
    If Mods[M]^.Name <> '' Then ModName := BaseOf(Mods[M]^.FName) + '(' + Mods[M]^.Name + ')'
    Else ModName := BaseOf(Mods[M]^.FName);
  End
  Else ModName := '?';
End;

{ ====================================================================
  Image en memoire : pages de 4 Ko allouees a la demande, adressees par
  l'adresse "lineaire" de la disposition choisie
  ==================================================================== }

Function PageOf(Lin : LongInt) : PPage;
Var N : LongInt; P : PPage;
Begin
  N := Lin Shr 12;
  If (Lin < 0) Or (N >= MAX_PG) Then Fatal(1105, 'image trop grande (64 Mo au plus)');
  P := ImgPg[N];
  If P = Nil Then
  Begin
    New(P);
    If P = Nil Then NoMem;
    FillChar(P^, PG_SIZE, 0);
    ImgPg[N] := P;
  End;
  PageOf := P;
End;

Procedure PutB(Lin, B : LongInt);
Var P : PPage;
Begin
  P := PageOf(Lin);
  P^[Lin And (PG_SIZE - 1)] := B And $FF;
End;

Function GetB(Lin : LongInt) : LongInt;
Var N : LongInt;
Begin
  N := Lin Shr 12;
  If (Lin < 0) Or (N >= MAX_PG) Then GetB := 0
  Else If ImgPg[N] = Nil Then GetB := 0
  Else GetB := ImgPg[N]^[Lin And (PG_SIZE - 1)];
End;

Procedure PutW(Lin, W : LongInt);
Begin
  PutB(Lin, W); PutB(Lin + 1, W Shr 8);
End;

Procedure PutD(Lin, D : LongInt);
Begin
  PutB(Lin, D); PutB(Lin + 1, D Shr 8); PutB(Lin + 2, D Shr 16); PutB(Lin + 3, D Shr 24);
End;

Function GetW(Lin : LongInt) : LongInt;
Begin
  GetW := GetB(Lin) Or (GetB(Lin + 1) Shl 8);
End;

Function GetD(Lin : LongInt) : LongInt;
Begin
  GetD := GetB(Lin) Or (GetB(Lin + 1) Shl 8) Or (GetB(Lin + 2) Shl 16) Or (GetB(Lin + 3) Shl 24);
End;

{ relocation du fichier de sortie }
Procedure AddRel(Lin, Src, Kind, Val, Add : LongInt);
Begin
  If RelCnt >= MAX_REL Then Fatal(1103, 'trop de relocations');
  RelLin^[RelCnt] := Lin;
  RelSrc^[RelCnt] := Src;
  RelKind^[RelCnt] := Kind;
  RelVal^[RelCnt] := Val;
  RelAdd^[RelCnt] := Add;
  Inc(RelCnt);
End;

{ ====================================================================
  Symboles
  ==================================================================== }

Function HashOf(Const S : String) : LongInt;
Var H, K : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := ((H * 31) + Ord(S[K])) And $FFFFFF;
  HashOf := H Mod HASH_N;
End;

Function SymKey(Const S : String) : String;
Begin
  If NoIgnoreCase Then SymKey := S Else SymKey := UpStr(S);
End;

Function FindKey(Const K : String) : LongInt;
Var N : LongInt;
Begin
  N := SymHead[HashOf(K)];
  While N <> 0 Do
  Begin
    If Syms^[N]^.Key = K Then
    Begin
      FindKey := N;
      Exit;
    End;
    N := Syms^[N]^.Next;
  End;
  FindKey := 0;
End;

Function FindSym(Const S : String) : LongInt;
Begin
  FindSym := FindKey(SymKey(S));
End;

{ symbole (cree non defini s'il n'existe pas) ; Local : nom propre au
  module M (LPUBDEF, LEXTDEF) }
Function GetSym(Const S : String; Local : Boolean; M : LongInt) : LongInt;
Var K : TName; N, H : LongInt; P : PSym;
Begin
  If Local Then K := '#' + IStr(M) + '#' + SymKey(S) Else K := SymKey(S);
  N := FindKey(K);
  If N = 0 Then
  Begin
    If SymCnt >= MAX_SYM Then Fatal(1053, 'table des symboles pleine');
    New(P);
    If P = Nil Then NoMem;
    FillChar(P^, SizeOf(TSym), 0);
    P^.Key := K;
    P^.Name := S;
    P^.Kind := SK_UNDEF;
    Inc(SymCnt);
    Syms^[SymCnt] := P;
    H := HashOf(K);
    P^.Next := SymHead[H];
    SymHead[H] := SymCnt;
    N := SymCnt;
  End;
  GetSym := N;
End;

{ suivre les alias jusqu'au symbole reel }
Function RealSym(N : LongInt) : LongInt;
Var G : LongInt;
Begin
  G := 0;
  While (N > 0) And (Syms^[N]^.Kind = SK_ALIAS) And (G < 64) Do
  Begin
    N := Syms^[N]^.SegNo;
    Inc(G);
  End;
  RealSym := N;
End;

{ ====================================================================
  Importations
  ==================================================================== }

Function FindImp(Const Nm : String) : LongInt;
Var K : LongInt; U : String;
Begin
  U := SymKey(Nm);
  For K := 1 To ImpCnt Do
    If SymKey(Imps[K]^.Name) = U Then
    Begin
      FindImp := K;
      Exit;
    End;
  FindImp := 0;
End;

Function AddImp(Const Nm, Md, En : String; Od : LongInt) : LongInt;
Var K : LongInt; P : PImp;
Begin
  K := FindImp(Nm);
  If K = 0 Then
  Begin
    If ImpCnt >= MAX_IMP Then Fatal(1104, 'trop d''importations');
    New(P);
    If P = Nil Then NoMem;
    FillChar(P^, SizeOf(TImp), 0);
    P^.Name := Nm;
    P^.Module := UpStr(Md);
    P^.Entry := En;
    P^.Ordn := Od;
    Inc(ImpCnt);
    Imps[ImpCnt] := P;
    K := ImpCnt;
  End;
  AddImp := K;
End;

Function ModuleBase(Const S : String) : String;
Var U : String;
Begin
  U := UpStr(S);
  If (Length(U) > 4) And (Copy(U, Length(U) - 3, 4) = '.DLL') Then U := Copy(U, 1, Length(U) - 4);
  ModuleBase := U;
End;

{ ordinal d'une API connue (16 bits : Md recoit le module) }
Function ApiLookup(Const Nm : String; Bits32 : Boolean; Var Md : String) : LongInt;
Var K, P, Q, V : LongInt; U, S : String;
Begin
  ApiLookup := 0;
  U := UpStr(Nm);
  If Bits32 Then
  Begin
    For K := 1 To API32_N Do
    Begin
      S := API32[K];
      P := Pos('|' + U + '=', S);
      If P > 0 Then
      Begin
        Q := P + Length(U) + 2;
        V := 0;
        While (Q <= Length(S)) And (S[Q] >= '0') And (S[Q] <= '9') Do
        Begin
          V := V * 10 + Ord(S[Q]) - 48;
          Inc(Q);
        End;
        Md := 'DOSCALLS';
        ApiLookup := V;
        Exit;
      End;
    End;
  End
  Else
  Begin
    For K := 1 To API16_N Do
    Begin
      S := API16[K];
      P := Pos('.' + U + '=', S);
      If P > 0 Then
      Begin
        Q := P;
        While (Q > 1) And (S[Q - 1] <> '|') Do Dec(Q);
        Md := Copy(S, Q, P - Q);
        Q := P + Length(U) + 2;
        V := 0;
        While (Q <= Length(S)) And (S[Q] >= '0') And (S[Q] <= '9') Do
        Begin
          V := V * 10 + Ord(S[Q]) - 48;
          Inc(Q);
        End;
        ApiLookup := V;
        Exit;
      End;
    End;
  End;
End;

{ ====================================================================
  Lecture des enregistrements OMF
  ==================================================================== }

Procedure CloseIn;
Begin
  If InOpen Then Close(InF);
  InOpen := False;
End;

Function OpenIn(Const FN : String) : Boolean;
Begin
  CloseIn;
  Assign(InF, FN);
  Reset(InF, 1);
  If IOResult <> 0 Then
  Begin
    OpenIn := False;
    Exit;
  End;
  InOpen := True;
  OpenIn := True;
End;

{ lire l'enregistrement a la position InPos ; False a la fin }
Function ReadRec : Boolean;
Var H : Array[0..2] Of Byte; Got : LongInt;
Begin
  ReadRec := False;
  If InPos + 3 > InEnd Then Exit;
  Seek(InF, InPos);
  Got := 0;
  BlockRead(InF, H, 3, Got);
  If Got <> 3 Then Exit;
  RecType := H[0];
  RecLen := H[1] Or (LongInt(H[2]) Shl 8);
  If (RecLen > 0) And (InPos + 3 + RecLen <= InEnd) Then
  Begin
    BlockRead(InF, Rec^, RecLen, Got);
    If Got <> RecLen Then Exit;
  End
  Else If RecLen > 0 Then Exit;
  RL := RecLen - 1;            { sans la somme de controle }
  If RL < 0 Then RL := 0;
  RP := 0;
  RecBad := False;
  InPos := InPos + 3 + RecLen;
  ReadRec := True;
End;

Function MoreData : Boolean;
Begin
  MoreData := RP < RL;
End;

Function GB : LongInt;
Begin
  If RP < RL Then
  Begin
    GB := Rec^[RP];
    Inc(RP);
  End
  Else
  Begin
    GB := 0;
    RecBad := True;
  End;
End;

Function GW : LongInt;
Var A, B : LongInt;
Begin
  A := GB; B := GB;
  GW := A Or (B Shl 8);
End;

Function GD : LongInt;
Var A, B : LongInt;
Begin
  A := GW; B := GW;
  GD := A Or (B Shl 16);
End;

{ deplacement : 16 ou 32 bits selon le type de l'enregistrement }
Function GOfs : LongInt;
Begin
  If (RecType And 1) <> 0 Then GOfs := GD Else GOfs := GW;
End;

Function GIdx : LongInt;
Var A, B : LongInt;
Begin
  A := GB;
  If (A And $80) <> 0 Then
  Begin
    B := GB;
    GIdx := ((A And $7F) Shl 8) Or B;
  End
  Else GIdx := A;
End;

Function GName : String;
Var N, K : LongInt; S : String;
Begin
  N := GB;
  S := '';
  For K := 1 To N Do S := S + Chr(GB);
  GName := S;
End;

{ longueur d'une variable commune (COMDEF) }
Function GComLen : LongInt;
Var A : LongInt;
Begin
  A := GB;
  If A <= $80 Then GComLen := A
  Else If A = $81 Then GComLen := GW
  Else If A = $84 Then
  Begin
    A := GW;
    GComLen := A Or (GB Shl 16);
  End
  Else If A = $88 Then GComLen := GD
  Else GComLen := 0;
End;

{ ====================================================================
  Bibliotheques par defaut et modules
  ==================================================================== }

Procedure AddLibName(S : String; FromCmd : Boolean);
Var K : LongInt;
Begin
  S := TrimS(S);
  If S = '' Then Exit;
  S := DefaultExt(S, '.LIB');
  For K := 1 To LibCnt Do
    If UpStr(BaseOf(LibList[K])) = UpStr(BaseOf(S)) Then Exit;
  If LibCnt >= MAX_LIB Then
  Begin
    Warn(4053, 'trop de biblioth'#138'ques : ' + S + ' ignor'#130'e');
    Exit;
  End;
  Inc(LibCnt);
  LibList[LibCnt] := S;
  LibLoaded[LibCnt] := False;
  If FromCmd Then CmdLibCnt := LibCnt;
End;

Function NewMod(Const FN : String; LibNo, StartP, EndP : LongInt) : LongInt;
Var P : PModIn;
Begin
  If ModCnt >= MAX_MOD Then Fatal(1056, 'trop de modules');
  New(P);
  If P = Nil Then NoMem;
  FillChar(P^, SizeOf(TModIn), 0);
  P^.FName := FN;
  P^.LibNo := LibNo;
  P^.StartPos := StartP;
  P^.EndPos := EndP;
  Inc(ModCnt);
  Mods[ModCnt] := P;
  NewMod := ModCnt;
End;

{ ====================================================================
  Passe 1 : lecture des definitions d'un module
  ==================================================================== }

Function LName(N : LongInt) : String;
Begin
  If (N >= 1) And (N <= LnCount) Then LName := LNm^[N] Else LName := '';
End;

Function AlignBytes(A : LongInt) : LongInt;
Begin
  Case A Of
    1 : AlignBytes := 1;
    2 : AlignBytes := 2;
    3 : AlignBytes := 16;
    4 : AlignBytes := 256;
    5 : AlignBytes := 4;
    6 : AlignBytes := 4096;
  Else
    AlignBytes := 1;
  End;
End;

Function NewGSeg(Const Nm, Cl : String) : LongInt;
Var P : PGSeg;
Begin
  If GSegCnt >= MAX_GSEG Then Fatal(1049, 'trop de segments');
  New(P);
  If P = Nil Then NoMem;
  FillChar(P^, SizeOf(TGSeg), 0);
  P^.Name := Nm;
  P^.Cls := Cl;
  P^.Align := 1;
  P^.Comb := 2;
  Inc(GSegCnt);
  GSeg[GSegCnt] := P;
  NewGSeg := GSegCnt;
End;

Function FindGrp(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To GrpCnt Do
    If UpStr(Grps[K]^.Name) = UpStr(Nm) Then
    Begin
      FindGrp := K;
      Exit;
    End;
  FindGrp := 0;
End;

Function NewGrp(Const Nm : String) : LongInt;
Var P : PGrp; K : LongInt;
Begin
  K := FindGrp(Nm);
  If K = 0 Then
  Begin
    If GrpCnt >= MAX_GRP Then Fatal(1050, 'trop de groupes');
    New(P);
    If P = Nil Then NoMem;
    P^.Name := Nm;
    P^.Lin := -1;
    P^.UnitNo := 0;
    Inc(GrpCnt);
    Grps[GrpCnt] := P;
    K := GrpCnt;
  End;
  NewGrp := K;
End;

{ nouvelle contribution (SEGDEF d'un module ou zone ajoutee par LINK) }
Function AddContrib(GS, Len, Comb : LongInt) : LongInt;
Var O : LongInt;
Begin
  If ContribCnt >= MAX_CONTRIB Then Fatal(1049, 'trop de SEGDEF');
  Inc(ContribCnt);
  If GSeg[GS]^.IsAbs Or (Comb = 6) Then
  Begin
    O := 0;
    If Len > GSeg[GS]^.Size Then GSeg[GS]^.Size := Len;
  End
  Else
  Begin
    O := AlignUp(GSeg[GS]^.Size, GSeg[GS]^.Align);
    GSeg[GS]^.Size := O + Len;
  End;
  CSeg^[ContribCnt] := GS;
  COfs^[ContribCnt] := O;
  CLen^[ContribCnt] := Len;
  AddContrib := ContribCnt;
End;

Procedure DoSegdef(M : LongInt);
Var Acbp, A, C, Bg, Fr, Len, Ni, Ci, K, GS, Al : LongInt;
    Nm, Cl : String; U32 : Boolean;
Begin
  Acbp := GB;
  A := Acbp Shr 5;
  C := (Acbp Shr 2) And 7;
  Bg := (Acbp Shr 1) And 1;
  U32 := (Acbp And 1) <> 0;
  Fr := 0;
  If A = 0 Then
  Begin
    Fr := GW;
    GB;
  End;
  Len := GOfs;
  If Bg <> 0 Then
  Begin
    If RecType = $98 Then Len := 65536
    Else Fatal(1072, 'segment de 4 Go dans ' + ModName(M));
  End;
  Ni := GIdx; Ci := GIdx;
  GIdx;
  Nm := LName(Ni); Cl := LName(Ci);
  Al := AlignBytes(A);
  GS := 0;
  If (A <> 0) And (C <> 0) Then
    For K := 1 To GSegCnt Do
      If (GSeg[K]^.Comb <> 0) And Not GSeg[K]^.IsAbs And
         (UpStr(GSeg[K]^.Name) = UpStr(Nm)) And (UpStr(GSeg[K]^.Cls) = UpStr(Cl)) Then
      Begin
        GS := K;
        Break;
      End;
  If GS = 0 Then
  Begin
    GS := NewGSeg(Nm, Cl);
    GSeg[GS]^.Comb := C;
    GSeg[GS]^.Use32 := U32;
    If A = 0 Then
    Begin
      GSeg[GS]^.IsAbs := True;
      GSeg[GS]^.AbsFrame := Fr;
    End;
  End
  Else If GSeg[GS]^.Use32 <> U32 Then
    Warn(4014, 'segment ' + Nm + ' : USE16 et USE32 m'#130'lang'#130's (' + ModName(M) + ')');
  If Al > GSeg[GS]^.Align Then GSeg[GS]^.Align := Al;
  If (C = 5) And (GSeg[GS]^.Comb <> 5) Then GSeg[GS]^.Comb := 5;
  AddContrib(GS, Len, C);
  Inc(Mods[M]^.NSeg);
End;

Procedure DoGrpdef(M : LongInt);
Var Nm : String; G, T, Si, C, GS : LongInt;
Begin
  Nm := LName(GIdx);
  If (Nm = '') And CompatMod Then Nm := 'DGROUP';
  If Nm = '' Then Nm := 'GROUPE' + IStr(GrpCnt + 1);
  G := NewGrp(Nm);
  If GrpMapCnt >= MAX_GRPMAP Then Fatal(1050, 'trop de GRPDEF');
  Inc(GrpMapCnt);
  GrpMap^[GrpMapCnt] := G;
  Inc(Mods[M]^.NGrp);
  While MoreData And Not RecBad Do
  Begin
    T := GB;
    If T <> $FF Then Break;
    Si := GIdx;
    If (Si < 1) Or (Si > Mods[M]^.NSeg) Then Continue;
    C := Mods[M]^.CBase + Si;
    GS := CSeg^[C];
    If GSeg[GS]^.Grp = 0 Then GSeg[GS]^.Grp := G
    Else If GSeg[GS]^.Grp <> G Then
      Warn(4011, 'segment ' + GSeg[GS]^.Name + ' dans deux groupes (' + Grps[GSeg[GS]^.Grp]^.Name +
           ', ' + Nm + ')');
  End;
End;

Procedure AddExt(M, S : LongInt);
Begin
  If ExtMapCnt >= MAX_EXTMAP Then Fatal(1053, 'trop d''EXTDEF');
  Inc(ExtMapCnt);
  ExtMap^[ExtMapCnt] := S;
  Inc(Mods[M]^.NExt);
  Syms^[S]^.Ref := True;
End;

Procedure DoComdef(M : LongInt);
Var Nm : String; Dt, N, E, Sz, S : LongInt;
Begin
  While MoreData And Not RecBad Do
  Begin
    Nm := GName;
    GIdx;
    Dt := GB;
    If Dt = $61 Then
    Begin
      N := GComLen; E := GComLen;
      Sz := N * E;
    End
    Else Sz := GComLen;
    S := GetSym(Nm, RecType = $B8, M);
    AddExt(M, S);
    If Syms^[S]^.Kind = SK_UNDEF Then
    Begin
      Syms^[S]^.Kind := SK_COMM;
      Syms^[S]^.Size := Sz;
    End
    Else If (Syms^[S]^.Kind = SK_COMM) And (Sz > Syms^[S]^.Size) Then Syms^[S]^.Size := Sz;
  End;
End;

Procedure DoPubdef(M : LongInt);
Var Bg, Bs, Fr, Off, S : LongInt; Nm : String; Loc : Boolean;
Begin
  Loc := (RecType = $B6) Or (RecType = $B7);
  Bg := GIdx; Bs := GIdx;
  Fr := 0;
  If Bs = 0 Then Fr := GW;
  While MoreData And Not RecBad Do
  Begin
    Nm := GName;
    Off := GOfs;
    GIdx;
    If RecBad Then Break;
    S := GetSym(Nm, Loc, M);
    With Syms^[S]^ Do
    Begin
      If (Kind = SK_PUB) Or (Kind = SK_ABS) Then
      Begin
        Err(2025, 'symbole d'#130'fini plusieurs fois : ' + Nm + ' (' + ModName(ModNo) + ', ' + ModName(M) + ')');
        Continue;
      End;
      ModNo := M;
      If Bs = 0 Then
      Begin
        Kind := SK_ABS;
        SegNo := Fr;
        Grp := 0;
      End
      Else
      Begin
        Kind := SK_PUB;
        If Bs > Mods[M]^.NSeg Then Bs := 1;
        SegNo := Mods[M]^.CBase + Bs;
        If (Bg >= 1) And (Bg <= Mods[M]^.NGrp) Then Grp := GrpMap^[Mods[M]^.GBase + Bg]
        Else Grp := 0;
      End;
    End;
    Syms^[S]^.Off := Off;
  End;
End;

Procedure DoLinnum(M : LongInt);
Var Bs, Ln, Off : LongInt;
Begin
  GIdx; Bs := GIdx;
  While MoreData And Not RecBad Do
  Begin
    Ln := GW;
    Off := GOfs;
    If RecBad Then Break;
    If (LineCnt < MAX_LINES) And (Bs >= 1) And (Bs <= Mods[M]^.NSeg) Then
    Begin
      LinSeg^[LineCnt] := Mods[M]^.CBase + Bs;
      LinOfs^[LineCnt] := Off;
      LinNum^[LineCnt] := Ln;
      Inc(LineCnt);
    End;
  End;
End;

Procedure DoComent(M : LongInt);
Var Cl, Sub, Od, K : LongInt; S, Nm, Md, En : String;
Begin
  GB;
  Cl := GB;
  Case Cl Of
    $00 :
      Begin
        S := '';
        While MoreData Do S := S + Chr(GB);
        If Pos('MASM.PAS 1.0', UpStr(S)) > 0 Then CompatMod := True;
      End;
    $9F :
      Begin
        S := '';
        While MoreData Do S := S + Chr(GB);
        If (Length(S) > 1) And (Ord(S[1]) = Length(S) - 1) Then Delete(S, 1, 1);
        If Not NoDefaultLibrarySearch Then AddLibName(S, False);
      End;
    $A0 :
      Begin
        Sub := GB;
        If Sub = 1 Then
        Begin
          Od := GB;
          Nm := GName; Md := GName;
          En := ''; K := 0;
          If Od <> 0 Then K := GW Else En := GName;
          If (En = '') And (K = 0) Then En := Nm;
          K := AddImp(Nm, Md, En, K);
        End
        Else If Sub = 2 Then
        Begin
          If Not WarnExp Then Warn(4064, 'EXPDEF ignor'#130' : LINK ne produit pas de DLL');
          WarnExp := True;
        End;
      End;
  End;
End;

Procedure DoModend1(M : LongInt);
Var Mt, Ed, Fm, Tm, Fd, Td, Disp : LongInt;
Begin
  Mt := GB;
  If ((Mt And $C0) <> $C0) Or HasEntry Or (Mods[M]^.LibNo <> 0) Then Exit;
  Ed := GB;
  Fd := 0; Td := 0; Disp := 0;
  If CompatMod Then
  Begin
    Fm := 0; Tm := 0;
    Fd := GIdx; GB; Td := GIdx; Disp := GW;
  End
  Else
  Begin
    If (Ed And $88) <> 0 Then
    Begin
      Warn(4065, 'adresse de d'#130'part par thread ignor'#130'e (' + ModName(M) + ')');
      Exit;
    End;
    Fm := (Ed Shr 4) And 7;
    Tm := Ed And 3;
    If Fm < 3 Then Fd := GIdx Else If Fm = 3 Then Fd := GW;
    If Tm < 3 Then Td := GIdx Else Td := GW;
    If (Ed And 4) = 0 Then Disp := GOfs;
  End;
  If RecBad Then Exit;
  { indices du module -> indices globaux }
  Case Fm Of
    0 : Fd := Mods[M]^.CBase + Fd;
    1 : If (Fd >= 1) And (Fd <= Mods[M]^.NGrp) Then Fd := GrpMap^[Mods[M]^.GBase + Fd];
    2 : If (Fd >= 1) And (Fd <= Mods[M]^.NExt) Then Fd := ExtMap^[Mods[M]^.EBase + Fd];
  End;
  Case Tm Of
    0 : Td := Mods[M]^.CBase + Td;
    1 : If (Td >= 1) And (Td <= Mods[M]^.NGrp) Then Td := GrpMap^[Mods[M]^.GBase + Td];
    2 : If (Td >= 1) And (Td <= Mods[M]^.NExt) Then Td := ExtMap^[Mods[M]^.EBase + Td];
  End;
  HasEntry := True;
  EntKind := Tm; EntC := Td; EntDisp := Disp;
  EntSym := Fm; EntFrSeg := Fd;
End;

Procedure Pass1(M : LongInt);
Var Si, Off, Len, C : LongInt; Done : Boolean; A, B : String;
Begin
  CurMod := M;
  With Mods[M]^ Do
  Begin
    CBase := ContribCnt; EBase := ExtMapCnt; GBase := GrpMapCnt;
    NSeg := 0; NExt := 0; NGrp := 0;
    If Not OpenIn(FName) Then Fatal(1101, 'impossible d''ouvrir ' + FName);
    InPos := StartPos; InEnd := EndPos;
  End;
  LnCount := 0;
  CompatMod := False;
  Done := False;
  While Not Done And ReadRec Do
  Begin
    Case RecType Of
      $80, $82 : Mods[M]^.Name := GName;
      $88 : DoComent(M);
      $96, $CA :
        While MoreData And Not RecBad Do
        Begin
          If LnCount >= MAX_MLN Then Fatal(1057, 'trop de LNAMES dans ' + ModName(M));
          Inc(LnCount);
          LNm^[LnCount] := GName;
        End;
      $98, $99 : DoSegdef(M);
      $9A : DoGrpdef(M);
      $8C, $B4 :
        While MoreData And Not RecBad Do
        Begin
          A := GName;
          GIdx;
          AddExt(M, GetSym(A, RecType = $B4, M));
        End;
      $BC :
        While MoreData And Not RecBad Do
        Begin
          A := LName(GIdx);
          GIdx;
          AddExt(M, GetSym(A, False, M));
        End;
      $B0, $B8 : DoComdef(M);
      $90, $91, $B6, $B7 : DoPubdef(M);
      $94, $95 : If LineNumbersRequested Then DoLinnum(M);
      $A0, $A1, $A2, $A3 :
        Begin
          Si := GIdx;
          Off := GOfs;
          If (Si >= 1) And (Si <= Mods[M]^.NSeg) Then
          Begin
            C := Mods[M]^.CBase + Si;
            GSeg[CSeg^[C]]^.HasData := True;
            Len := RL - RP;
            If (RecType <= $A1) And (Off + Len > CLen^[C]) Then
            Begin
              { segment trop court (erreur de phase de l'assembleur) : on
                l'agrandit s'il est la derniere contribution }
              If (COfs^[C] + CLen^[C] = GSeg[CSeg^[C]]^.Size) And (GSeg[CSeg^[C]]^.Comb <> 6) Then
              Begin
                Warn(4030, 'donn'#130'es hors du segment ' + GSeg[CSeg^[C]]^.Name + ' : segment agrandi (' +
                     ModName(M) + ')');
                CLen^[C] := Off + Len;
                GSeg[CSeg^[C]]^.Size := COfs^[C] + CLen^[C];
              End
              Else Err(1093, 'donn'#130'es hors du segment ' + GSeg[CSeg^[C]]^.Name + ' (' + ModName(M) + ')');
            End;
          End;
        End;
      $C2, $C3 :
        Begin
          If Not WarnComdat Then Warn(4066, 'enregistrements COMDAT ignor'#130's (' + ModName(M) + ')');
          WarnComdat := True;
        End;
      $C6 :
        While MoreData And Not RecBad Do
        Begin
          A := GName; B := GName;
          If AliasCnt < MAX_ALIAS Then
          Begin
            Inc(AliasCnt);
            New(Aliases[AliasCnt]);
            Aliases[AliasCnt]^.Name := A;
            Aliases[AliasCnt]^.Sub := B;
          End;
        End;
      $8A, $8B :
        Begin
          DoModend1(M);
          Done := True;
        End;
    End;
    If RecBad Then Warn(4067, 'enregistrement ' + HexN(RecType, 2) + 'h incomplet dans ' + ModName(M));
  End;
  Mods[M]^.Compat := CompatMod;
End;

{ ====================================================================
  Fichiers objets : un ou plusieurs modules (THEADR ... MODEND)
  ==================================================================== }

Procedure ScanObj(Const FN : String);
Var StartP, M : LongInt; InMod : Boolean;
Begin
  If Not OpenIn(FN) Then Fatal(1104, 'impossible d''ouvrir le fichier objet ' + FN);
  InPos := 0;
  InEnd := FileSize(InF);
  InMod := False;
  StartP := 0;
  While ReadRec Do
  Begin
    If (RecType = $80) Or (RecType = $82) Then
    Begin
      StartP := InPos - 3 - RecLen;
      InMod := True;
    End
    Else If ((RecType = $8A) Or (RecType = $8B)) And InMod Then
    Begin
      M := NewMod(FN, 0, StartP, InPos);
      InMod := False;
    End
    Else If Not InMod Then
    Begin
      If (RecType = $F0) Then
        Fatal(1101, FN + ' est une biblioth'#138'que : la mettre dans le champ des biblioth'#138'ques')
      Else If RecType <> 0 Then
        Fatal(1101, FN + ' n''est pas un fichier objet OMF valide');
      Break;
    End;
  End;
  If InMod Then Fatal(1101, FN + ' : MODEND manquant (fichier objet tronqu'#130')');
  CloseIn;
End;

{ ====================================================================
  Bibliotheques (.LIB) : liste des modules et de leurs symboles publics
  ==================================================================== }

Function FindLibFile(S : String) : String;
Var E, D : String; K : LongInt;
Begin
  FindLibFile := '';
  If FileExists(S) Then
  Begin
    FindLibFile := S;
    Exit;
  End;
  If (Pos('\', S) > 0) Or (Pos('/', S) > 0) Or (Pos(':', S) > 0) Then Exit;
  E := GetEnv('LIB');
  While E <> '' Do
  Begin
    K := Pos(';', E);
    If K = 0 Then K := Length(E) + 1;
    D := TrimS(Copy(E, 1, K - 1));
    Delete(E, 1, K);
    If D <> '' Then
    Begin
      If (D[Length(D)] <> '\') And (D[Length(D)] <> '/') Then D := D + '\';
      If FileExists(D + S) Then
      Begin
        FindLibFile := D + S;
        Exit;
      End;
    End;
  End;
End;

Procedure AddLibPub(Const Nm : String; LM : LongInt);
Var K : String; H : LongInt; P : PStrP;
Begin
  If LPubCnt >= MAX_LPUB Then Exit;
  K := SymKey(Nm);
  GetMem(P, Length(K) + 1);
  If P = Nil Then NoMem;
  P^ := K;
  Inc(LPubCnt);
  LPubKey^[LPubCnt] := P;
  LPubMod^[LPubCnt] := LM;
  H := HashOf(K);
  LPubNext^[LPubCnt] := LPubHead[H];
  LPubHead[H] := LPubCnt;
End;

Function FindLibPub(Const K : String) : LongInt;
Var N : LongInt;
Begin
  N := LPubHead[HashOf(K)];
  While N <> 0 Do
  Begin
    If LPubKey^[N]^ = K Then
    Begin
      FindLibPub := LPubMod^[N];
      Exit;
    End;
    N := LPubNext^[N];
  End;
  FindLibPub := 0;
End;

Procedure ScanLib(L : LongInt);
Var FN : String; P, FSz, StartP, Cls, Sub, Od : LongInt; InMod : Boolean; Nm : String;
Begin
  FN := FindLibFile(LibList[L]);
  If FN = '' Then
  Begin
    Warn(4051, 'impossible de trouver la biblioth'#138'que ' + LibList[L]);
    Exit;
  End;
  LibList[L] := FN;
  If Not OpenIn(FN) Then
  Begin
    Warn(4051, 'impossible d''ouvrir la biblioth'#138'que ' + FN);
    Exit;
  End;
  FSz := FileSize(InF);
  InPos := 0; InEnd := FSz;
  If Not ReadRec Or (RecType <> $F0) Then
  Begin
    Err(1103, FN + ' n''est pas une biblioth'#138'que valide');
    CloseIn;
    Exit;
  End;
  LibPgSize := RecLen + 3;
  If LibPgSize < 16 Then LibPgSize := 16;
  P := LibPgSize;
  While P < FSz Do
  Begin
    InPos := P;
    If Not ReadRec Then Break;
    If RecType = $F1 Then Break;
    If (RecType <> $80) And (RecType <> $82) Then
    Begin
      P := AlignUp(P + 1, LibPgSize);
      Continue;
    End;
    StartP := P;
    InMod := True;
    If LMCnt >= MAX_LMOD Then Fatal(1104, 'trop de modules dans les biblioth'#138'ques');
    Inc(LMCnt);
    LMStart^[LMCnt] := StartP;
    LMLib^[LMCnt] := L;
    LMDone^[LMCnt] := 0;
    Inc(LibModulesScanned);
    While InMod And ReadRec Do
    Begin
      Case RecType Of
        $90, $91 :
          Begin
            GIdx;
            If GIdx = 0 Then GW;
            While MoreData And Not RecBad Do
            Begin
              Nm := GName;
              GOfs; GIdx;
              If Not RecBad Then AddLibPub(Nm, LMCnt);
            End;
          End;
        $88 :
          Begin
            GB; Cls := GB;
            If Cls = $A0 Then
            Begin
              Sub := GB;
              If Sub = 1 Then
              Begin
                Od := GB;
                Nm := GName;
                AddLibPub(Nm, LMCnt);
              End;
            End;
          End;
        $8A, $8B : InMod := False;
      End;
    End;
    LMEnd^[LMCnt] := InPos;
    P := AlignUp(InPos, LibPgSize);
  End;
  CloseIn;
End;

{ ====================================================================
  Resolution : alias, importations, bibliotheques
  ==================================================================== }

Procedure ApplyAliases;
Var K, S, T : LongInt;
Begin
  For K := 1 To AliasCnt Do
  Begin
    S := FindSym(Aliases[K]^.Name);
    If (S > 0) And (Syms^[S]^.Kind = SK_UNDEF) Then
    Begin
      T := GetSym(Aliases[K]^.Sub, False, 0);
      If T <> S Then
      Begin
        Syms^[S]^.Kind := SK_ALIAS;
        Syms^[S]^.SegNo := T;
        Syms^[T]^.Ref := True;
      End;
    End;
  End;
End;

Procedure ApplyImports;
Var K, S : LongInt;
Begin
  For K := 1 To ImpCnt Do
  Begin
    S := FindSym(Imps[K]^.Name);
    If (S > 0) And (Syms^[S]^.Kind = SK_UNDEF) Then
    Begin
      Syms^[S]^.Kind := SK_IMP;
      Syms^[S]^.Imp := K;
    End;
  End;
End;

Procedure ResolveLibs;
Var Changed : Boolean; L, S, LM, M, N : LongInt;
Begin
  Repeat
    Changed := False;
    For L := 1 To LibCnt Do
      If Not LibLoaded[L] Then
      Begin
        LibLoaded[L] := True;
        ScanLib(L);
      End;
    ApplyAliases;
    ApplyImports;
    N := SymCnt;
    For S := 1 To N Do
      If Syms^[S]^.Ref And (Syms^[S]^.Kind = SK_UNDEF) And (Syms^[S]^.Key[1] <> '#') Then
      Begin
        LM := FindLibPub(Syms^[S]^.Key);
        If (LM > 0) And (LMDone^[LM] = 0) Then
        Begin
          LMDone^[LM] := 1;
          M := NewMod(LibList[LMLib^[LM]], LMLib^[LM], LMStart^[LM], LMEnd^[LM]);
          Pass1(M);
          Inc(LibModulesLoaded);
          If TraceLibRequested Then
            If (TraceLibNameFilter = '') Or (Pos(UpStr(TraceLibNameFilter), UpStr(LibList[LMLib^[LM]])) > 0) Then
              If TraceLibSymbolsRequested Then
              Begin
                If (TraceSymNameFilter = '') Or (Pos(UpStr(TraceSymNameFilter), UpStr(Syms^[S]^.Name)) > 0) Then
                  WriteLn('  ', BaseOf(LibList[LMLib^[LM]]), ' : module ', Mods[M]^.Name, ' (', Syms^[S]^.Name, ')');
              End
              Else WriteLn('  ', BaseOf(LibList[LMLib^[LM]]), ' : module ', Mods[M]^.Name);
          Changed := True;
        End;
      End;
    If Changed Then Inc(LibPasses);
    { une bibliotheque par defaut ajoutee par un module : nouveau tour }
    For L := 1 To LibCnt Do
      If Not LibLoaded[L] Then Changed := True;
  Until Not Changed;
  ApplyAliases;
  ApplyImports;
End;

Function Any32 : Boolean;
Var K : LongInt;
Begin
  Any32 := False;
  For K := 1 To GSegCnt Do
    If GSeg[K]^.Use32 Then
    Begin
      Any32 := True;
      Exit;
    End;
End;

{ externes decores a la facon de Win32 (_Nom@n, __imp_) : programme PE }
Function WinDecorated : Boolean;
Var S, K : LongInt; N : String;
Begin
  WinDecorated := False;
  For S := 1 To SymCnt Do
    If Syms^[S]^.Ref And (Syms^[S]^.Kind = SK_UNDEF) Then
    Begin
      N := Syms^[S]^.Name;
      If Copy(UpStr(N), 1, 6) = '__IMP_' Then
      Begin
        WinDecorated := True;
        Exit;
      End;
      K := Pos('@', N);
      If (Length(N) > 2) And (N[1] = '_') And (K > 2) And (K < Length(N)) Then
        If (N[K + 1] >= '0') And (N[K + 1] <= '9') Then
        Begin
          WinDecorated := True;
          Exit;
        End;
    End;
End;

Procedure DecideFormat;
Var A32 : Boolean; K : LongInt;
Begin
  A32 := Any32;
  If FmtOpt <> FMT_NONE Then Fmt := FmtOpt
  Else If SubSystem <> 0 Then Fmt := FMT_PE
  Else If DefExeType = 'DOS' Then Fmt := FMT_DOS
  Else If DefExeType = 'NT' Then Fmt := FMT_PE
  Else If DefExeType = 'WINDOWS' Then
  Begin
    If A32 Then Fmt := FMT_PE Else Fmt := FMT_NE;
  End
  Else If (DefExeType = 'OS2') Or (DefName <> '') Then
  Begin
    If A32 Then Fmt := FMT_LX Else Fmt := FMT_NE;
  End
  Else If A32 Then
  Begin
    If WinDecorated Then Fmt := FMT_PE Else Fmt := FMT_LX;
  End
  Else Fmt := FMT_DOS;
  If (Fmt = FMT_LX) Or (Fmt = FMT_PE) Then
  Begin
    For K := 1 To GSegCnt Do
      If Not GSeg[K]^.Use32 And Not GSeg[K]^.IsAbs And (GSeg[K]^.Size > 0) Then
      Begin
        Warn(4070, 'segment 16 bits ' + GSeg[K]^.Name + ' dans un programme 32 bits');
        Break;
      End;
  End
  Else If A32 Then Warn(4071, 'segments 32 bits (USE32) dans un programme 16 bits');
  If (Fmt = FMT_PE) And (SubSystem = 0) Then
  Begin
    If AppType = 3 Then SubSystem := 2 Else SubSystem := 3;
  End;
End;

Function FmtName(F : LongInt) : String;
Begin
  Case F Of
    FMT_DOS : FmtName := 'MS-DOS (MZ)';
    FMT_COM : FmtName := 'MS-DOS (.COM)';
    FMT_NE  : FmtName := 'OS/2 1.x (NE 16 bits)';
    FMT_LX  : FmtName := 'OS/2 2.x (LX 32 bits)';
    FMT_PE  : FmtName := 'Windows (PE 32 bits)';
  Else
    FmtName := '?';
  End;
End;

{ nom d'une fonction sans le "_" initial ni le suffixe "@n" }
Function PlainName(S : String) : String;
Var K : LongInt;
Begin
  If (Length(S) > 1) And (S[1] = '_') Then Delete(S, 1, 1);
  K := Length(S);
  While (K > 1) And (S[K] >= '0') And (S[K] <= '9') Do Dec(K);
  If (K > 1) And (K < Length(S)) And (S[K] = '@') Then S := Copy(S, 1, K - 1);
  PlainName := S;
End;

{ importation automatique d'une API (/API) ; 0 si inconnue }
Function AutoImport(Const Nm : String) : LongInt;
Var Md, P : String; O : LongInt;
Begin
  AutoImport := 0;
  Md := '';
  P := PlainName(Nm);
  Case Fmt Of
    FMT_NE :
      Begin
        O := ApiLookup(Nm, False, Md);
        If O = 0 Then O := ApiLookup(P, False, Md);
        If O > 0 Then AutoImport := AddImp(Nm, Md, '', O);
      End;
    FMT_LX :
      Begin
        O := ApiLookup(P, True, Md);
        If O > 0 Then AutoImport := AddImp(Nm, Md, '', O);
      End;
    FMT_PE :
      AutoImport := AddImp(Nm, 'KERNEL32.DLL', P, 0);
  End;
End;

Procedure ResolveImports;
Var S, K, O : LongInt; N, R, Md : String;
Begin
  ApplyImports;
  { importations par nom d'API connues : par ordinal (NE, LX) }
  For K := 1 To ImpCnt Do
    With Imps[K]^ Do
      If (Ordn = 0) And ((Fmt = FMT_NE) Or (Fmt = FMT_LX)) Then
      Begin
        Md := '';
        If Entry <> '' Then R := Entry Else R := Name;
        O := ApiLookup(R, Fmt = FMT_LX, Md);
        If (O > 0) And (Md = ModuleBase(Module)) Then
        Begin
          Ordn := O;
          Entry := '';
        End;
      End;
  For S := 1 To SymCnt Do
    With Syms^[S]^ Do
      If Ref And (Kind = SK_UNDEF) Then
      Begin
        N := UpStr(Name);
        If Copy(N, 1, 6) = '__IMP_' Then
        Begin
          R := Copy(Name, 7, 80);
          K := FindImp(R);
          If (K = 0) And (Length(R) > 1) And (R[1] = '_') Then K := FindImp(Copy(R, 2, 80));
          If (K = 0) And AutoApi Then K := AutoImport(R);
          If K > 0 Then
          Begin
            Kind := SK_IMPPTR;
            Imp := K;
          End;
        End
        Else If AutoApi Then
        Begin
          K := AutoImport(Name);
          If K > 0 Then
          Begin
            Kind := SK_IMP;
            Imp := K;
          End;
        End;
      End;
  For S := 1 To SymCnt Do
    With Syms^[S]^ Do
      If Ref And ((Kind = SK_IMP) Or (Kind = SK_IMPPTR)) Then Imps[Imp]^.Used := True;
End;

Procedure AllocCommons;
Var S, GS, C, G : LongInt;
Begin
  GS := 0;
  For S := 1 To SymCnt Do
    If Syms^[S]^.Kind = SK_COMM Then
    Begin
      If GS = 0 Then
      Begin
        GS := NewGSeg('c_common', 'BSS');
        If (Fmt = FMT_LX) Or (Fmt = FMT_PE) Then
        Begin
          GSeg[GS]^.Use32 := True;
          GSeg[GS]^.Align := 4;
        End
        Else
        Begin
          GSeg[GS]^.Align := 2;
          G := FindGrp('DGROUP');
          GSeg[GS]^.Grp := G;
        End;
      End;
      C := AddContrib(GS, Syms^[S]^.Size, 2);
      Syms^[S]^.Kind := SK_PUB;
      Syms^[S]^.SegNo := C;
      Syms^[S]^.Off := 0;
      Syms^[S]^.Grp := GSeg[GS]^.Grp;
    End;
End;

Function CheckUnresolved : Boolean;
Var S, N : LongInt;
Begin
  N := 0;
  For S := 1 To SymCnt Do
    With Syms^[S]^ Do
      If Ref And ((Kind = SK_UNDEF) Or ((Kind = SK_ALIAS) And (Syms^[RealSym(S)]^.Kind = SK_UNDEF))) Then
      Begin
        Err(2029, '''' + Name + ''' : externe non r'#130'solu');
        Inc(N);
      End
      Else If Ref And (Kind = SK_IMP) And ((Fmt = FMT_DOS) Or (Fmt = FMT_COM)) Then
      Begin
        Err(2029, '''' + Name + ''' : importation impossible dans un programme MS-DOS');
        Inc(N);
      End
      Else If Ref And (Kind = SK_IMPPTR) And (Fmt <> FMT_PE) And (Fmt <> FMT_LX) Then
      Begin
        Err(2029, '''' + Name + ''' : pointeur d''importation possible seulement en PE ou LX');
        Inc(N);
      End;
  If N > 0 Then WriteLn('LINK : ', N, ' externe(s) non r'#130'solu(s)');
  CheckUnresolved := N = 0;
End;

{ ====================================================================
  Disposition des segments
  ==================================================================== }

Var
  SegOrd    : Array[1..MAX_GSEG] Of LongInt;
  SegOrdCnt : LongInt;
  StackUnit : LongInt;     { LX : objet de la pile }

Function IsCodeClass(Const C : String) : Boolean;
Var U : String;
Begin
  U := UpStr(C);
  IsCodeClass := (Length(U) >= 4) And (Copy(U, Length(U) - 3, 4) = 'CODE');
End;

Procedure OrderSegments;
Var K, J, T, Cat, CF, U : LongInt; Key : Array[1..MAX_GSEG] Of LongInt; C : String;
    DG : LongInt;
Begin
  DG := FindGrp('DGROUP');
  SegOrdCnt := 0;
  For K := 1 To GSegCnt Do
  Begin
    If GSeg[K]^.IsAbs Then Continue;
    CF := K;
    For J := 1 To K - 1 Do
      If UpStr(GSeg[J]^.Cls) = UpStr(GSeg[K]^.Cls) Then
      Begin
        CF := J;
        Break;
      End;
    Cat := 0;
    If DosSegOrdering Then
    Begin
      C := UpStr(GSeg[K]^.Cls);
      If IsCodeClass(C) Then Cat := 0
      Else If (DG = 0) Or (GSeg[K]^.Grp <> DG) Then Cat := 1
      Else If C = 'BEGDATA' Then Cat := 2
      Else If (C <> 'BSS') And (C <> 'STACK') Then Cat := 3
      Else If C = 'BSS' Then Cat := 4
      Else Cat := 5;
    End;
    Inc(SegOrdCnt);
    SegOrd[SegOrdCnt] := K;
    Key[SegOrdCnt] := Cat * 4194304 + CF * 2048 + K;
  End;
  { tri par insertion (stable) }
  For K := 2 To SegOrdCnt Do
  Begin
    T := SegOrd[K]; U := Key[K];
    J := K - 1;
    While (J >= 1) And (Key[J] > U) Do
    Begin
      SegOrd[J + 1] := SegOrd[J];
      Key[J + 1] := Key[J];
      Dec(J);
    End;
    SegOrd[J + 1] := T;
    Key[J + 1] := U;
  End;
End;

Function FindStackSeg : LongInt;
Var K : LongInt;
Begin
  FindStackSeg := 0;
  For K := 1 To GSegCnt Do
    If (GSeg[K]^.Comb = 5) And Not GSeg[K]^.IsAbs Then
    Begin
      FindStackSeg := K;
      Exit;
    End;
End;

{ segment de pile ajoute par LINK }
Procedure MakeStack(Sz : LongInt);
Var GS, G : LongInt;
Begin
  GS := NewGSeg('STACK', 'STACK');
  GSeg[GS]^.Comb := 5;
  GSeg[GS]^.Align := 16;
  G := FindGrp('DGROUP');
  If Fmt = FMT_NE Then GSeg[GS]^.Grp := G;
  AddContrib(GS, Sz, 5);
  StackSeg := GS;
End;

Function NewUnit(Const Nm : String; Kind : LongInt) : LongInt;
Begin
  If UnitCnt >= MAX_UNIT Then Fatal(1049, 'trop de segments physiques');
  Inc(UnitCnt);
  UName[UnitCnt] := Nm;
  UKind[UnitCnt] := Kind;
  UBase[UnitCnt] := 0;
  USize[UnitCnt] := 0;
  UData[UnitCnt] := 0;
  NewUnit := UnitCnt;
End;

{ fin des donnees initialisees d'un segment (relative a la base U) }
Procedure UnitAdd(U, GS : LongInt);
Var E : LongInt;
Begin
  GSeg[GS]^.UnitNo := U;
  E := GSeg[GS]^.Lin + GSeg[GS]^.Size - UBase[U];
  If E > USize[U] Then USize[U] := E;
  If GSeg[GS]^.HasData And (E > UData[U]) Then UData[U] := E;
End;

Procedure GroupBases;
Var K, G, E : LongInt; Lo, Hi : Array[1..MAX_GRP] Of LongInt;
Begin
  For G := 1 To GrpCnt Do
  Begin
    Lo[G] := -1; Hi[G] := 0;
  End;
  For K := 1 To GSegCnt Do
  Begin
    G := GSeg[K]^.Grp;
    If (G > 0) And Not GSeg[K]^.IsAbs Then
    Begin
      If (Lo[G] < 0) Or (GSeg[K]^.Lin < Lo[G]) Then Lo[G] := GSeg[K]^.Lin;
      E := GSeg[K]^.Lin + GSeg[K]^.Size;
      If E > Hi[G] Then Hi[G] := E;
    End;
  End;
  For G := 1 To GrpCnt Do
  Begin
    Grps[G]^.Lin := Lo[G];
    If UpStr(Grps[G]^.Name) = 'FLAT' Then Grps[G]^.Lin := 0
    Else If (Lo[G] >= 0) And ((Fmt = FMT_DOS) Or (Fmt = FMT_COM)) Then
    Begin
      If Hi[G] - (Lo[G] And Not 15) > 65536 Then
        Err(1070, 'le groupe ' + Grps[G]^.Name + ' d'#130'passe 64 Ko');
    End;
  End;
End;

Procedure LayoutDos;
Var K, GS, P : LongInt;
Begin
  If Fmt = FMT_DOS Then
  Begin
    StackSeg := FindStackSeg;
    If StackSeg = 0 Then
    Begin
      If Not StackSet Then StackSize := DEF_STACK_DOS;
      Warn(4021, 'pas de segment de pile : pile de ' + IStr(StackSize) + ' octets ajout'#130'e');
      MakeStack(StackSize);
    End
    Else If StackSet And Not GSeg[StackSeg]^.HasData Then GSeg[StackSeg]^.Size := StackSize;
  End;
  OrderSegments;
  P := 0;
  FileEnd := 0;
  For K := 1 To SegOrdCnt Do
  Begin
    GS := SegOrd[K];
    GSeg[GS]^.Lin := AlignUp(P, GSeg[GS]^.Align);
    P := GSeg[GS]^.Lin + GSeg[GS]^.Size;
    If GSeg[GS]^.HasData And (P > FileEnd) Then FileEnd := P;
  End;
  ImgTotal := P;
  GroupBases;
End;

Procedure LayoutNe;
Var K, GS, G, U, P, DG : LongInt;
Begin
  StackSeg := FindStackSeg;
  If StackSeg = 0 Then
  Begin
    If Not StackSet Then StackSize := DEF_STACK_NE;
    MakeStack(StackSize);
  End
  Else If StackSet And Not GSeg[StackSeg]^.HasData Then GSeg[StackSeg]^.Size := StackSize;
  OrderSegments;
  { un segment NE par groupe ou par segment hors groupe }
  For K := 1 To SegOrdCnt Do
  Begin
    GS := SegOrd[K];
    G := GSeg[GS]^.Grp;
    If G > 0 Then
    Begin
      If Grps[G]^.UnitNo = 0 Then Grps[G]^.UnitNo := NewUnit(Grps[G]^.Name, 1);
      U := Grps[G]^.UnitNo;
    End
    Else U := NewUnit(GSeg[GS]^.Name, 1);
    GSeg[GS]^.UnitNo := U;
    If IsCodeClass(GSeg[GS]^.Cls) Then UKind[U] := 0;
  End;
  For U := 1 To UnitCnt Do
  Begin
    UBase[U] := U * 65536;
    P := UBase[U];
    For K := 1 To SegOrdCnt Do
    Begin
      GS := SegOrd[K];
      If GSeg[GS]^.UnitNo <> U Then Continue;
      GSeg[GS]^.Lin := AlignUp(P, GSeg[GS]^.Align);
      P := GSeg[GS]^.Lin + GSeg[GS]^.Size;
      UnitAdd(U, GS);
    End;
    If USize[U] > 65536 Then Err(1070, 'segment ' + UName[U] + ' : plus de 64 Ko (' + IStr(USize[U]) + ' octets)');
    If USize[U] = 0 Then USize[U] := 2;
  End;
  For G := 1 To GrpCnt Do
    If Grps[G]^.UnitNo > 0 Then Grps[G]^.Lin := UBase[Grps[G]^.UnitNo]
    Else Grps[G]^.Lin := -1;
  { segment de donnees automatique }
  AutoUnit := 0;
  DG := FindGrp('DGROUP');
  If DG > 0 Then AutoUnit := Grps[DG]^.UnitNo;
  If AutoUnit = 0 Then
    For K := 1 To SegOrdCnt Do
    Begin
      GS := SegOrd[K];
      If (UpStr(GSeg[GS]^.Cls) = 'DATA') Or (UpStr(GSeg[GS]^.Name) = '_DATA') Then
      Begin
        AutoUnit := GSeg[GS]^.UnitNo;
        Break;
      End;
    End;
  If UnitCnt > 254 Then Fatal(1049, 'plus de 254 segments');
  ImgTotal := (UnitCnt + 1) * 65536;
End;

Procedure LayoutLx;
Var K, GS, P, Pass, U, CodeU, DataU, StackU : LongInt; Take : Boolean;
Begin
  OrderSegments;
  StackSeg := FindStackSeg;
  P := $10000;
  CodeU := 0; DataU := 0; StackU := 0;
  UnitCnt := 0;
  For Pass := 0 To 2 Do
  Begin
    U := 0;
    For K := 1 To SegOrdCnt Do
    Begin
      GS := SegOrd[K];
      Case Pass Of
        0 : Take := IsCodeClass(GSeg[GS]^.Cls);
        1 : Take := Not IsCodeClass(GSeg[GS]^.Cls) And (GSeg[GS]^.Comb <> 5);
      Else
        Take := Not IsCodeClass(GSeg[GS]^.Cls) And (GSeg[GS]^.Comb = 5);
      End;
      If Not Take Then Continue;
      If U = 0 Then
      Begin
        Case Pass Of
          0 : U := NewUnit('CODE', 0);
          1 : U := NewUnit('DATA', 1);
        Else
          U := NewUnit('STACK', 2);
        End;
        UBase[U] := P;
      End;
      GSeg[GS]^.Lin := AlignUp(P, GSeg[GS]^.Align);
      P := GSeg[GS]^.Lin + GSeg[GS]^.Size;
      UnitAdd(U, GS);
    End;
    If (Pass = 2) And (U = 0) Then
    Begin
      { pile ajoutee : objet sans donnees }
      U := NewUnit('STACK', 2);
      UBase[U] := P;
      If Not StackSet Then StackSize := DEF_STACK_LX;
      USize[U] := AlignUp(StackSize, 4);
    End
    Else If (Pass = 2) And StackSet And (USize[U] < StackSize) Then USize[U] := AlignUp(StackSize, 4);
    If U > 0 Then
    Begin
      If USize[U] = 0 Then USize[U] := 4;
      P := AlignUp(UBase[U] + USize[U], 65536);
    End;
    Case Pass Of
      0 : CodeU := U;
      1 : DataU := U;
    Else
      StackU := U;
    End;
  End;
  If CodeU = 0 Then Err(1080, 'aucun segment de code (classe CODE)');
  ImgTotal := P;
  AutoUnit := DataU;
  StackUnit := StackU;
  GroupBases;
End;

Procedure LayoutPe;
Var K, GS, P, Pass, U, N : LongInt; Take : Boolean;
Begin
  OrderSegments;
  { souches JMP [IAT] des fonctions importees }
  N := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used Then
    Begin
      Imps[K]^.Slot := N;
      Inc(N);
    End;
  ThunkSeg := 0;
  If N > 0 Then
  Begin
    ThunkSeg := NewGSeg('$$IMPORTS', 'CODE');
    GSeg[ThunkSeg]^.Use32 := True;
    GSeg[ThunkSeg]^.Align := 16;
    GSeg[ThunkSeg]^.Size := N * 8;
    GSeg[ThunkSeg]^.HasData := True;
    Inc(SegOrdCnt);
    SegOrd[SegOrdCnt] := ThunkSeg;
  End;
  P := $1000;
  TextSect := 0; DataSect := 0;
  For Pass := 0 To 1 Do
  Begin
    U := 0;
    For K := 1 To SegOrdCnt Do
    Begin
      GS := SegOrd[K];
      If Pass = 0 Then Take := IsCodeClass(GSeg[GS]^.Cls)
      Else Take := Not IsCodeClass(GSeg[GS]^.Cls);
      If Not Take Then Continue;
      If U = 0 Then
      Begin
        If Pass = 0 Then U := NewUnit('.text', 0) Else U := NewUnit('.data', 1);
        UBase[U] := P;
      End;
      GSeg[GS]^.Lin := AlignUp(P, GSeg[GS]^.Align);
      P := GSeg[GS]^.Lin + GSeg[GS]^.Size;
      UnitAdd(U, GS);
    End;
    If U > 0 Then
    Begin
      If USize[U] = 0 Then USize[U] := 4;
      P := AlignUp(UBase[U] + USize[U], $1000);
    End;
    If Pass = 0 Then TextSect := U Else DataSect := U;
  End;
  If TextSect = 0 Then Err(1080, 'aucun segment de code (classe CODE)');
  IdataRva := P;
  IdataSect := 0;
  ImgTotal := P;
  GroupBases;
End;

{ table des importations d'un PE (section .idata) }
Procedure BuildIdata;
Var K, J, D, N, P, Q, IltP, IatP, HnP, DnP, Cnt : LongInt;
    DllName : Array[1..64] Of TStr40; DllCnt : Array[1..64] Of LongInt;
    DllIlt, DllIat : Array[1..64] Of LongInt; S : String;
Begin
  NDll := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used Then
    Begin
      D := 0;
      For J := 1 To NDll Do
        If DllName[J] = UpStr(Imps[K]^.Module) Then D := J;
      If D = 0 Then
      Begin
        If NDll >= 64 Then Fatal(1104, 'trop de DLL import'#130'es');
        Inc(NDll);
        DllName[NDll] := UpStr(Imps[K]^.Module);
        DllCnt[NDll] := 0;
        D := NDll;
      End;
      Imps[K]^.ModIdx := D;
      Inc(DllCnt[D]);
    End;
  If NDll = 0 Then
  Begin
    IdataSize := 0; IatRva := 0; IatSize := 0;
    Exit;
  End;
  P := IdataRva;
  IltP := P + 20 * (NDll + 1);
  N := 0;
  For D := 1 To NDll Do N := N + DllCnt[D] + 1;
  IatP := IltP + 4 * N;
  HnP := IatP + 4 * N;
  IatRva := IatP;
  IatSize := 4 * N;
  Q := IltP;
  For D := 1 To NDll Do
  Begin
    DllIlt[D] := Q;
    DllIat[D] := Q + 4 * N;
    Q := Q + 4 * (DllCnt[D] + 1);
  End;
  { noms (indice + nom) }
  For D := 1 To NDll Do
  Begin
    Cnt := 0;
    For K := 1 To ImpCnt Do
      If Imps[K]^.Used And (Imps[K]^.ModIdx = D) Then
      Begin
        Imps[K]^.SlotLin := DllIat[D] + 4 * Cnt;
        If Imps[K]^.Ordn > 0 Then
        Begin
          PutD(DllIlt[D] + 4 * Cnt, Imps[K]^.Ordn Or LongInt($80000000));
          PutD(DllIat[D] + 4 * Cnt, Imps[K]^.Ordn Or LongInt($80000000));
        End
        Else
        Begin
          PutD(DllIlt[D] + 4 * Cnt, HnP);
          PutD(DllIat[D] + 4 * Cnt, HnP);
          PutW(HnP, 0);
          S := Imps[K]^.Entry;
          If S = '' Then S := Imps[K]^.Name;
          For J := 1 To Length(S) Do PutB(HnP + 1 + J, Ord(S[J]));
          PutB(HnP + 2 + Length(S), 0);
          HnP := AlignUp(HnP + 3 + Length(S), 2);
        End;
        Inc(Cnt);
      End;
  End;
  DnP := HnP;
  For D := 1 To NDll Do
  Begin
    Q := P + 20 * (D - 1);
    PutD(Q, DllIlt[D]);         { OriginalFirstThunk }
    PutD(Q + 4, 0);
    PutD(Q + 8, 0);
    PutD(Q + 12, DnP);          { nom de la DLL }
    PutD(Q + 16, DllIat[D]);    { FirstThunk (IAT) }
    S := DllName[D];
    If Pos('.', S) = 0 Then S := S + '.DLL';
    For J := 1 To Length(S) Do PutB(DnP + J - 1, Ord(S[J]));
    PutB(DnP + Length(S), 0);
    DnP := AlignUp(DnP + Length(S) + 1, 2);
  End;
  IdataSize := DnP - IdataRva;
  IdataSect := NewUnit('.idata', 1);
  UBase[IdataSect] := IdataRva;
  USize[IdataSect] := IdataSize;
  UData[IdataSect] := IdataSize;
  ImgTotal := AlignUp(IdataRva + IdataSize, $1000);
  { souches : JMP DWORD PTR [IAT] }
  If ThunkSeg > 0 Then
    For K := 1 To ImpCnt Do
      If Imps[K]^.Used Then
      Begin
        Q := GSeg[ThunkSeg]^.Lin + 8 * Imps[K]^.Slot;
        Imps[K]^.ThunkLin := Q;
        PutB(Q, $FF); PutB(Q + 1, $25);
        PutD(Q + 2, ImageBase + Imps[K]^.SlotLin);
        PutB(Q + 6, $CC); PutB(Q + 7, $CC);
      End;
End;

{ pointeurs d'importation d'un LX (__imp_NOM) : un mot double par
  fonction, rempli par le chargeur }
Procedure MakeLxSlots;
Var K, S, N : LongInt;
Begin
  N := 0;
  For S := 1 To SymCnt Do
    If Syms^[S]^.Ref And (Syms^[S]^.Kind = SK_IMPPTR) And (Imps[Syms^[S]^.Imp]^.Slot = 0) Then
    Begin
      Inc(N);
      Imps[Syms^[S]^.Imp]^.Slot := N;
    End;
  SlotSeg := 0;
  If N = 0 Then Exit;
  SlotSeg := NewGSeg('$$IMPPTR', 'DATA');
  GSeg[SlotSeg]^.Use32 := True;
  GSeg[SlotSeg]^.Align := 4;
  GSeg[SlotSeg]^.HasData := True;
  K := AddContrib(SlotSeg, 4 * N, 2);
End;

{ ====================================================================
  Passe 2 : donnees et corrections
  ==================================================================== }

Var
  TK, TLin, TFr, TOff, TImpN, TFrLin, TFrK : LongInt;
  FK, FLin, FAbs, FImp : LongInt;
  FirstFix : Boolean;
  WarnFlat16, WarnOvf : Boolean;
  AddrBias : LongInt;

Function UnitOfLin(L : LongInt) : LongInt;
Var U : LongInt;
Begin
  UnitOfLin := 0;
  For U := 1 To UnitCnt Do
    If (L >= UBase[U]) And (L < UBase[U] + AlignUp(USize[U] + 1, 4096)) Then
    Begin
      UnitOfLin := U;
      Exit;
    End;
End;

Function SegFrame(GS : LongInt) : LongInt;
Begin
  Case Fmt Of
    FMT_DOS, FMT_COM : SegFrame := GSeg[GS]^.Lin And Not 15;
    FMT_NE : SegFrame := UBase[GSeg[GS]^.UnitNo];
  Else
    SegFrame := 0;
  End;
End;

Function GrpFrame(G : LongInt) : LongInt;
Begin
  GrpFrame := 0;
  If (G < 1) Or (G > GrpCnt) Then Exit;
  If Grps[G]^.Lin < 0 Then Exit;
  Case Fmt Of
    FMT_DOS, FMT_COM : GrpFrame := Grps[G]^.Lin And Not 15;
    FMT_NE : If Grps[G]^.UnitNo > 0 Then GrpFrame := UBase[Grps[G]^.UnitNo];
  End;
End;

{ adresse d'un symbole public (False s'il n'est pas dans l'image) }
Function SymLin(S : LongInt; Var L, Fr : LongInt) : Boolean;
Var C, GS : LongInt;
Begin
  SymLin := False;
  S := RealSym(S);
  If S = 0 Then Exit;
  With Syms^[S]^ Do
    Case Kind Of
      SK_PUB :
        Begin
          C := SegNo; GS := CSeg^[C];
          If GSeg[GS]^.IsAbs Then Exit;
          L := GSeg[GS]^.Lin + COfs^[C] + Off;
          If (Grp > 0) And Not NoGroupAssociation And (Grps[Grp]^.Lin >= 0) Then Fr := GrpFrame(Grp)
          Else Fr := SegFrame(GS);
          SymLin := True;
        End;
      SK_IMP :
        If Fmt = FMT_PE Then
        Begin
          L := Imps[Imp]^.ThunkLin; Fr := 0;
          SymLin := True;
        End;
      SK_IMPPTR :
        Begin
          L := Imps[Imp]^.SlotLin; Fr := 0;
          SymLin := True;
        End;
    End;
End;

{ cible : TK (TK_LIN, TK_ABS, TK_IMP), TLin, TFr/TOff, TImpN ; trame
  derivee de la cible : TFrK, TFrLin }
Function ResolveTarget(Tm, Td, Disp : LongInt) : Boolean;
Var C, GS, S, L, Fr : LongInt;
Begin
  ResolveTarget := True;
  TK := TK_LIN; TLin := 0; TFr := 0; TOff := 0; TImpN := 0;
  TFrK := FK_LIN; TFrLin := 0;
  Case Tm Of
    0 :
      Begin
        If (Td < 1) Or (Td > ContribCnt) Then
        Begin
          ResolveTarget := False;
          Exit;
        End;
        C := Td; GS := CSeg^[C];
        If GSeg[GS]^.IsAbs Then
        Begin
          TK := TK_ABS; TFr := GSeg[GS]^.AbsFrame; TOff := COfs^[C] + Disp;
          TFrK := FK_ABS;
        End
        Else
        Begin
          TLin := GSeg[GS]^.Lin + COfs^[C] + Disp;
          TFrLin := SegFrame(GS);
        End;
      End;
    1 :
      Begin
        If (Td < 1) Or (Td > GrpCnt) Then
        Begin
          ResolveTarget := False;
          Exit;
        End;
        If Grps[Td]^.Lin >= 0 Then TLin := Grps[Td]^.Lin;
        TLin := TLin + Disp;
        TFrLin := GrpFrame(Td);
      End;
    2 :
      Begin
        S := 0;
        If (Td >= 1) And (Td <= SymCnt) Then S := RealSym(Td);
        If S = 0 Then
        Begin
          ResolveTarget := False;
          Exit;
        End;
        With Syms^[S]^ Do
          Case Kind Of
            SK_PUB, SK_IMPPTR :
              If SymLin(S, L, Fr) Then
              Begin
                TLin := L + Disp;
                TFrLin := Fr;
              End
              Else
              Begin
                TK := TK_ABS;
                C := SegNo;
                TFr := GSeg[CSeg^[C]]^.AbsFrame;
                TOff := COfs^[C] + Off + Disp;
                TFrK := FK_ABS;
              End;
            SK_ABS :
              Begin
                TK := TK_ABS; TFr := SegNo; TOff := Off + Disp;
                TFrK := FK_ABS;
              End;
            SK_IMP :
              If Fmt = FMT_PE Then
              Begin
                TLin := Imps[Imp]^.ThunkLin + Disp;
              End
              Else
              Begin
                TK := TK_IMP; TImpN := Imp; TOff := Disp;
                TFrK := FK_IMP;
              End;
          Else
            ResolveTarget := False;
          End;
      End;
    3 :
      Begin
        TK := TK_ABS; TFr := Td; TOff := Disp;
        TFrK := FK_ABS;
      End;
  End;
  If TFrK = FK_ABS Then TFrLin := TFr;
End;

Procedure ResolveFrame(Fm, Fd : LongInt);
Var S, L, Fr : LongInt;
Begin
  FK := FK_LIN; FLin := 0; FAbs := 0; FImp := 0;
  Case Fm Of
    0 :
      If (Fd < 1) Or (Fd > ContribCnt) Then FLin := 0
      Else If GSeg[CSeg^[Fd]]^.IsAbs Then
      Begin
        FK := FK_ABS; FAbs := GSeg[CSeg^[Fd]]^.AbsFrame;
      End
      Else FLin := SegFrame(CSeg^[Fd]);
    1 : FLin := GrpFrame(Fd);
    2 :
      Begin
        S := 0;
        If (Fd >= 1) And (Fd <= SymCnt) Then S := RealSym(Fd);
        If S > 0 Then
          Case Syms^[S]^.Kind Of
            SK_PUB, SK_IMPPTR :
              If SymLin(S, L, Fr) Then FLin := Fr;
            SK_ABS :
              Begin
                FK := FK_ABS; FAbs := Syms^[S]^.SegNo;
              End;
            SK_IMP :
              If Fmt <> FMT_PE Then
              Begin
                FK := FK_IMP; FImp := Syms^[S]^.Imp;
              End;
          End;
      End;
    3 :
      Begin
        FK := FK_ABS; FAbs := Fd;
      End;
    4 : If LDSeg > 0 Then FLin := SegFrame(LDSeg);
    5 :
      Begin
        FK := TFrK;
        FLin := TFrLin; FAbs := TFr; FImp := TImpN;
      End;
  End;
End;

Procedure Ovf(Loc : LongInt);
Begin
  Err(2002, 'd'#130'bordement de correction ' + HexN(Loc, 6) + 'h (' + ModName(CurMod) + ')');
End;

{ ecrire une valeur (taille N) : additive (ajoutee au contenu) sauf pour
  les objets de MASM.PAS 1.0 }
Procedure PutVal(Loc, N, V : LongInt);
Begin
  If Not CompatMod Then
    Case N Of
      1 : V := V + GetB(Loc);
      2 : V := V + GetW(Loc);
      4 : V := V + GetD(Loc);
    End;
  Case N Of
    1 : PutB(Loc, V);
    2 : PutW(Loc, V);
    4 : PutD(Loc, V);
  End;
End;

Function Existing(Loc, N : LongInt) : LongInt;
Begin
  If CompatMod Then Existing := 0
  Else
    Case N Of
      1 : Existing := GetB(Loc);
      2 : Existing := GetW(Loc);
    Else
      Existing := GetD(Loc);
    End;
End;

{ partie "segment" d'une correction (base, pointeur) a l'adresse Loc }
Procedure SegPart(Loc : LongInt);
Var U : LongInt;
Begin
  Case Fmt Of
    FMT_DOS :
      If FK = FK_LIN Then
      Begin
        PutVal(Loc, 2, FLin Shr 4);
        AddRel(Loc, 0, RK_MZ, 0, 0);
      End
      Else If FK = FK_ABS Then PutVal(Loc, 2, FAbs)
      Else Err(2029, 'importation dans un programme MS-DOS');
    FMT_COM :
      If FK = FK_ABS Then PutVal(Loc, 2, FAbs)
      Else Err(2030, 'r'#130'f'#130'rence de segment relogeable dans un .COM (' + ModName(CurMod) + ')');
    FMT_NE :
      If FK = FK_LIN Then
      Begin
        U := FLin Div 65536;
        If CompatMod Then PutW(Loc, 0);
        AddRel(Loc, 2, RK_INT, U, 0);
      End
      Else If FK = FK_IMP Then
      Begin
        If CompatMod Then PutW(Loc, 0);
        AddRel(Loc, 2, RK_IMP, FImp, 0);
      End
      Else PutVal(Loc, 2, FAbs);
    FMT_LX :
      If TK = TK_IMP Then AddRel(Loc, 2, RK_IMP, TImpN, 0)
      Else AddRel(Loc, 2, RK_INT, TLin, 0);
  Else
    Err(2031, 'correction de segment impossible dans un programme PE (' + ModName(CurMod) + ')');
  End;
End;

Procedure ApplyFix(Mm, Lt, Dro, Fm, Fd, Tm, Td, Disp : LongInt);
Var Loc, V, A, N, U : LongInt; Flat : Boolean;
Begin
  If LDC = 0 Then Exit;
  If LDIter Then
  Begin
    If Not WarnLIFix Then Warn(4072, 'correction dans un LIDATA ignor'#130'e (' + ModName(CurMod) + ')');
    WarnLIFix := True;
    Exit;
  End;
  If Not ResolveTarget(Tm, Td, Disp) Then Exit;
  ResolveFrame(Fm, Fd);
  Loc := LDLin + Dro;
  Flat := (Fmt = FMT_LX) Or (Fmt = FMT_PE);
  { base et pointeurs : le bit M n'a pas de sens (MASM.PAS le laisse a 0) }
  If (Lt = 2) Or (Lt = 3) Or (Lt = 11) Then Mm := 1;
  Case Lt Of
    0, 4 : N := 1;
    1, 5, 2 : N := 2;
    3, 9, 13 : N := 4;
    11 : N := 6;
  Else
    Begin
      Err(2032, 'type de correction ' + IStr(Lt) + ' inconnu (' + ModName(CurMod) + ')');
      Exit;
    End;
  End;
  { valeur du deplacement }
  V := 0;
  If Mm <> 0 Then
  Begin
    If TK = TK_LIN Then
    Begin
      If Flat Then V := TLin + AddrBias
      Else If FK = FK_LIN Then V := TLin - FLin
      Else V := TLin;
    End
    Else If TK = TK_ABS Then V := TOff
    Else V := 0;
  End
  Else
  Begin
    If TK = TK_LIN Then
    Begin
      Case Lt Of
        0, 4 : V := TLin - (Loc + 1);
        1, 5 : V := TLin - (Loc + 2);
      Else
        V := TLin - (Loc + 4);
      End;
    End
    Else If TK = TK_ABS Then
    Begin
      Err(2003, 'r'#130'f'#130'rence relative vers une adresse absolue (' + ModName(CurMod) + ')');
      Exit;
    End;
    If (TK = TK_LIN) And (Fmt = FMT_NE) And (UnitOfLin(TLin) <> UnitOfLin(Loc)) Then
    Begin
      Err(2003, 'r'#130'f'#130'rence proche vers un autre segment (' + ModName(CurMod) + ')');
      Exit;
    End;
  End;
  { importation (NE, LX) }
  If TK = TK_IMP Then
  Begin
    Case Fmt Of
      FMT_NE :
        Case Lt Of
          0 : AddRel(Loc, 0, RK_IMP, TImpN, 0);
          1, 5 :
            If Mm <> 0 Then AddRel(Loc, 5, RK_IMP, TImpN, 0)
            Else Err(2003, 'appel proche d''une fonction import'#130'e : ' + Imps[TImpN]^.Name);
          2 :
            Begin
              If CompatMod Then PutW(Loc, 0);
              AddRel(Loc, 2, RK_IMP, TImpN, 0);
            End;
          3 :
            Begin
              If CompatMod Then PutD(Loc, 0);
              PutW(Loc + 2, 0);
              AddRel(Loc, 3, RK_IMP, TImpN, 0);
            End;
          11 :
            Begin
              PutW(Loc + 4, 0);
              AddRel(Loc, 11, RK_IMP, TImpN, 0);
            End;
          9, 13 : AddRel(Loc, 13, RK_IMP, TImpN, 0);
        Else
          Err(2032, 'correction d''importation de type ' + IStr(Lt) + ' impossible');
        End;
      FMT_LX :
        Begin
          A := Existing(Loc, N) + TOff;
          Case Lt Of
            9, 13 : If Mm <> 0 Then AddRel(Loc, 7, RK_IMP, TImpN, A) Else AddRel(Loc, 8, RK_IMP, TImpN, A);
            11 : AddRel(Loc, 6, RK_IMP, TImpN, A);
            3 : AddRel(Loc, 3, RK_IMP, TImpN, A);
            2 : AddRel(Loc, 2, RK_IMP, TImpN, 0);
            1, 5 : AddRel(Loc, 5, RK_IMP, TImpN, A);
          Else
            Err(2032, 'correction d''importation de type ' + IStr(Lt) + ' impossible');
          End;
        End;
    End;
    Exit;
  End;
  Case Lt Of
    0 :
      Begin
        A := Existing(Loc, 1) + V;
        If (Mm = 0) And ((A < -128) Or (A > 127)) Then Ovf(Loc);
        PutB(Loc, A);
      End;
    4 : PutVal(Loc, 1, V Shr 8);
    1, 5 :
      Begin
        A := Existing(Loc, 2) + V;
        If Flat And (Mm <> 0) Then
        Begin
          If Not WarnFlat16 Then Warn(4073, 'd'#130'placement 16 bits dans un programme 32 bits (' + ModName(CurMod) + ')');
          WarnFlat16 := True;
        End
        Else If (Mm <> 0) And ((A < -32768) Or (A > 65535)) Then Ovf(Loc);
        PutW(Loc, A);
        If (Fmt = FMT_LX) And (Mm <> 0) Then AddRel(Loc, 5, RK_INT, TLin + A - V, 0);
      End;
    9, 13 :
      Begin
        A := Existing(Loc, 4);
        PutD(Loc, A + V);
        If Fmt = FMT_LX Then
        Begin
          If Mm <> 0 Then AddRel(Loc, 7, RK_INT, TLin + A, 0)
          Else
          Begin
            U := UnitOfLin(TLin);
            If U <> UnitOfLin(Loc) Then AddRel(Loc, 8, RK_INT, TLin + A, 0);
          End;
        End;
      End;
    2 : SegPart(Loc);
    3 :
      Begin
        If Fmt = FMT_NE Then
        Begin
          { selecteur et deplacement par le chargeur (additif) }
          If FK = FK_LIN Then
          Begin
            A := Existing(Loc, 2);
            PutW(Loc, A);
            PutW(Loc + 2, 0);
            AddRel(Loc, 3, RK_INT, FLin Div 65536, V);
          End
          Else
          Begin
            PutVal(Loc, 2, V);
            SegPart(Loc + 2);
          End;
        End
        Else If Fmt = FMT_LX Then
        Begin
          A := Existing(Loc, 2);
          PutW(Loc, A + V);
          AddRel(Loc, 3, RK_INT, TLin + A, 0);
        End
        Else
        Begin
          A := Existing(Loc, 2) + V;
          If (A < -32768) Or (A > 65535) Then Ovf(Loc);
          PutW(Loc, A);
          SegPart(Loc + 2);
        End;
      End;
    11 :
      Begin
        A := Existing(Loc, 4);
        PutD(Loc, A + V);
        If Fmt = FMT_LX Then AddRel(Loc, 6, RK_INT, TLin + A, 0)
        Else SegPart(Loc + 4);
      End;
  End;
End;

Procedure DoFixupp;
Var B, Locat, Mm, Lt, Dro, Fd, Fm, Fdat, Tm, Tdat, Disp, Thr, Meth : LongInt;
    Skip : Boolean;
Begin
  While MoreData And Not RecBad Do
  Begin
    B := GB;
    Skip := False;
    If CompatMod Then
    Begin
      Locat := (GB Shl 8) Or B;
      If FirstFix And ((Locat And $3FF) = 0) Then Skip := True;
    End
    Else If (B And $80) = 0 Then
    Begin
      { THREAD }
      Thr := B And 3;
      Meth := (B Shr 2) And 7;
      If (B And $40) <> 0 Then
      Begin
        FTM[Thr] := Meth; FTD[Thr] := 0;
        If Meth < 3 Then FTD[Thr] := GIdx Else If Meth = 3 Then FTD[Thr] := GW;
      End
      Else
      Begin
        TTM[Thr] := Meth And 3;
        If (Meth And 3) < 3 Then TTD[Thr] := GIdx Else TTD[Thr] := GW;
      End;
      Continue;
    End
    Else Locat := (B Shl 8) Or GB;
    Mm := (Locat Shr 14) And 1;
    Lt := (Locat Shr 10) And 15;
    Dro := Locat And $3FF;
    Fd := GB;
    If (Fd And $80) <> 0 Then
    Begin
      Fm := FTM[(Fd Shr 4) And 3];
      Fdat := FTD[(Fd Shr 4) And 3];
    End
    Else
    Begin
      Fm := (Fd Shr 4) And 7;
      Fdat := 0;
      If CompatMod Then Fm := 5
      Else If Fm < 3 Then Fdat := GIdx
      Else If Fm = 3 Then Fdat := GW;
    End;
    If (Fd And 8) <> 0 Then
    Begin
      Tm := TTM[Fd And 3];
      Tdat := TTD[Fd And 3];
    End
    Else
    Begin
      Tm := Fd And 3;
      If Tm < 3 Then Tdat := GIdx Else Tdat := GW;
    End;
    Disp := 0;
    If (Fd And 4) = 0 Then Disp := GOfs;
    If RecBad Then Break;
    If Skip Then Continue;
    If (Fm < 0) Or (Tm < 0) Then
    Begin
      Err(2033, 'thread de correction non d'#130'fini (' + ModName(CurMod) + ')');
      Continue;
    End;
    { indices du module -> indices globaux }
    With Mods[CurMod]^ Do
    Begin
      Case Fm Of
        0 : If (Fdat >= 1) And (Fdat <= NSeg) Then Fdat := CBase + Fdat Else Fm := 5;
        1 : If (Fdat >= 1) And (Fdat <= NGrp) Then Fdat := GrpMap^[GBase + Fdat] Else Fm := 5;
        2 : If (Fdat >= 1) And (Fdat <= NExt) Then Fdat := ExtMap^[EBase + Fdat] Else Fm := 5;
      End;
      Case Tm Of
        0 : If (Tdat >= 1) And (Tdat <= NSeg) Then Tdat := CBase + Tdat Else Tm := -1;
        1 : If (Tdat >= 1) And (Tdat <= NGrp) Then Tdat := GrpMap^[GBase + Tdat] Else Tm := -1;
        2 : If (Tdat >= 1) And (Tdat <= NExt) Then Tdat := ExtMap^[EBase + Tdat] Else Tm := -1;
      End;
    End;
    If Tm < 0 Then
    Begin
      Err(2033, 'cible de correction invalide (' + ModName(CurMod) + ')');
      Continue;
    End;
    ApplyFix(Mm, Lt, Dro, Fm, Fdat, Tm, Tdat, Disp);
  End;
  FirstFix := False;
End;

{ LIDATA : bloc itere (recursif) }
Procedure LIBlock(Var Lin : LongInt; Emit : Boolean);
Var Rc, Bc, Start, R, K, N : LongInt;
Begin
  Rc := GOfs;
  Bc := GW;
  If RecBad Then Exit;
  Start := RP;
  If Rc = 0 Then
  Begin
    Emit := False;
    Rc := 1;
  End;
  For R := 1 To Rc Do
  Begin
    RP := Start;
    If Bc = 0 Then
    Begin
      N := GB;
      For K := 1 To N Do
      Begin
        If Emit Then PutB(Lin, GB) Else GB;
        If Emit Then Inc(Lin);
      End;
    End
    Else
      For K := 1 To Bc Do
      Begin
        LIBlock(Lin, Emit);
        If RecBad Then Exit;
      End;
  End;
End;

Procedure Pass2(M : LongInt);
Var Si, Off, C, K, Lt, V, L : LongInt; Done : Boolean;
Begin
  CurMod := M;
  CompatMod := Mods[M]^.Compat;
  If Not OpenIn(Mods[M]^.FName) Then Fatal(1101, 'impossible d''ouvrir ' + Mods[M]^.FName);
  InPos := Mods[M]^.StartPos; InEnd := Mods[M]^.EndPos;
  For K := 0 To 3 Do
  Begin
    FTM[K] := -1; TTM[K] := -1; FTD[K] := 0; TTD[K] := 0;
  End;
  LDC := 0; LDIter := False; LDSeg := 0;
  FirstFix := True;
  Done := False;
  While Not Done And ReadRec Do
  Begin
    Case RecType Of
      $A0, $A1, $A2, $A3 :
        Begin
          Si := GIdx;
          Off := GOfs;
          LDC := 0;
          If (Si >= 1) And (Si <= Mods[M]^.NSeg) Then
          Begin
            C := Mods[M]^.CBase + Si;
            If Not GSeg[CSeg^[C]]^.IsAbs Then
            Begin
              LDC := C;
              LDSeg := CSeg^[C];
              LDLin := GSeg[LDSeg]^.Lin + COfs^[C] + Off;
              LDIter := RecType >= $A2;
              L := LDLin;
              If Not LDIter Then
                While RP < RL Do
                Begin
                  PutB(L, Rec^[RP]);
                  Inc(L); Inc(RP);
                End
              Else
                While (RP < RL) And Not RecBad Do LIBlock(L, True);
            End;
          End;
        End;
      $9C, $9D : DoFixupp;
      $B2, $B3 :
        Begin
          Si := GIdx;
          Lt := GB;
          If (Si >= 1) And (Si <= Mods[M]^.NSeg) Then
          Begin
            C := Mods[M]^.CBase + Si;
            While MoreData And Not RecBad Do
            Begin
              Off := GOfs; V := GOfs;
              If RecBad Then Break;
              L := GSeg[CSeg^[C]]^.Lin + COfs^[C] + Off;
              Case Lt Of
                0 : PutB(L, GetB(L) + V);
                1 : PutW(L, GetW(L) + V);
                2 : PutD(L, GetD(L) + V);
              End;
            End;
          End;
        End;
      $8A, $8B : Done := True;
    End;
  End;
End;

{ point d'entree (MODEND du module principal, ou /ENTRY) }
Procedure ComputeEntry;
Var S, L, Fr : LongInt;
Begin
  EntryLin := 0; EntrySeg := 0;
  If EntryName <> '' Then
  Begin
    S := FindSym(EntryName);
    If (S = 0) Or Not SymLin(S, L, Fr) Then
    Begin
      Err(2034, 'point d''entr'#130'e ' + EntryName + ' introuvable');
      Exit;
    End;
    HasEntry := True;
    EntryLin := L; EntrySeg := Fr;
    Exit;
  End;
  If Not HasEntry Then
  Begin
    If Fmt = FMT_COM Then
    Begin
      EntryLin := $100;
      Exit;
    End;
    Warn(4038, 'pas d''adresse de d'#130'part (END d'#130'but dans le module principal)');
    Exit;
  End;
  LDSeg := 0;
  If (EntKind = 2) And ((EntC < 1) Or (EntC > SymCnt)) Then Exit;
  If Not ResolveTarget(EntKind, EntC, EntDisp) Or (TK <> TK_LIN) Then
  Begin
    Err(2034, 'adresse de d'#130'part invalide');
    Exit;
  End;
  If (EntSym = 2) And ((EntFrSeg < 1) Or (EntFrSeg > SymCnt)) Then EntSym := 5;
  If EntSym > 5 Then EntSym := 5;
  If EntSym = 4 Then EntSym := 5;
  ResolveFrame(EntSym, EntFrSeg);
  EntryLin := TLin;
  If FK = FK_LIN Then EntrySeg := FLin Else EntrySeg := TFrLin;
End;

{ ====================================================================
  Ecriture du fichier de sortie
  ==================================================================== }

Procedure OFlush;
Var W : LongInt;
Begin
  If OCnt > 0 Then
  Begin
    W := 0;
    BlockWrite(OutF, OBuf, OCnt, W);
    If W <> OCnt Then Fatal(1085, 'impossible d'''#130'crire ' + ExeFileName + ' (disque plein ?)');
  End;
  OCnt := 0;
End;

Procedure OOpen(Const FN : String);
Begin
  Assign(OutF, FN);
  Rewrite(OutF, 1);
  If IOResult <> 0 Then Fatal(1085, 'impossible de cr'#130'er ' + FN);
  OCnt := 0; OPos := 0;
End;

Procedure OClose;
Begin
  OFlush;
  Close(OutF);
  If IOResult <> 0 Then Fatal(1085, 'erreur d'''#130'criture de ' + ExeFileName);
End;

Procedure OB(B : LongInt);
Begin
  If OCnt >= SizeOf(OBuf) Then OFlush;
  OBuf[OCnt] := B And $FF;
  Inc(OCnt);
  Inc(OPos);
End;

Procedure OW(W : LongInt);
Begin
  OB(W); OB(W Shr 8);
End;

Procedure OD(D : LongInt);
Begin
  OW(D); OW(D Shr 16);
End;

Procedure OPadTo(P : LongInt);
Begin
  While OPos < P Do OB(0);
End;

Procedure OStr(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do OB(Ord(S[K]));
End;

Procedure OPStr(Const S : String);
Begin
  OB(Length(S));
  OStr(S);
End;

{ octets de l'image [L, L + N[ }
Procedure OImage(L, N : LongInt);
Var K, P, Q : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    P := (L + K) Shr 12;
    Q := (L + K) And (PG_SIZE - 1);
    If (P < MAX_PG) And (ImgPg[P] <> Nil) Then OB(ImgPg[P]^[Q]) Else OB(0);
    Inc(K);
  End;
End;

{ programme MS-DOS place devant un en-tete NE, LX ou PE (80h octets) }
Procedure OStub(NewHdr : LongInt; Const Msg : String);
Var F : File; Buf : Array[0..511] Of Byte; N, K, Got : LongInt; S : String;
Begin
  If (DefStub <> '') And (UpStr(DefStub) <> 'NONE') Then
  Begin
    Assign(F, DefStub);
    Reset(F, 1);
    If IOResult = 0 Then
    Begin
      N := FileSize(F);
      If N + 64 <= NewHdr Then
      Begin
        Got := 0;
        BlockRead(F, Buf, N, Got);
        Close(F);
        If (Got = N) And (N >= $1C) And (Buf[0] = Ord('M')) And (Buf[1] = Ord('Z')) Then
        Begin
          For K := 0 To N - 1 Do
            If K < $3C Then OB(Buf[K]) Else If K >= $40 Then Break;
          OPadTo($3C);
          OD(NewHdr);
          For K := $40 To N - 1 Do OB(Buf[K]);
          OPadTo(NewHdr);
          Exit;
        End;
      End
      Else Close(F);
      Warn(4045, 'programme STUB ' + DefStub + ' inutilisable (trop grand ou invalide)');
    End
    Else Warn(4045, 'programme STUB ' + DefStub + ' introuvable');
  End;
  S := Msg + #13#10'$';
  OW($5A4D); OW(NewHdr); OW(1); OW(0); OW(4); OW($10); OW($FFFF);
  OW(0); OW($B8); OW(0); OW(0); OW(0); OW($40); OW(0);
  OPadTo($3C); OD(NewHdr);
  OPadTo($40);
  { push cs / pop ds / mov dx,0Eh / mov ah,9 / int 21h / mov ax,4C01h / int 21h }
  OB($0E); OB($1F); OB($BA); OW($000E); OB($B4); OB($09); OB($CD); OB($21);
  OB($B8); OW($4C01); OB($CD); OB($21);
  OStr(S);
  OPadTo(NewHdr);
End;

{ -------------------------------------------------------------------- }
{ MS-DOS : MZ et .COM                                                   }
{ -------------------------------------------------------------------- }

Procedure WriteMz;
Var NRel, K, HdrSz, FSz, MinA, MaxA, SsF, Sp, Cs, Ip, L, Sg, G, E : LongInt;
Begin
  NRel := 0;
  For K := 0 To RelCnt - 1 Do
    If RelKind^[K] = RK_MZ Then Inc(NRel);
  If NRel > 65535 Then Fatal(1103, 'trop de relocations MZ');
  HdrSz := AlignUp($1E + 4 * NRel, 16);
  If HdrSz < $20 Then HdrSz := $20;
  FSz := HdrSz + FileEnd;
  MinA := (ImgTotal - FileEnd + 15) Div 16;
  MaxA := MaxAllocParagraphs;
  If HighLoadRequested Then MaxA := 0
  Else If MaxA < MinA Then MaxA := MinA;
  If MinA > $FFFF Then Err(1104, 'programme trop grand pour MS-DOS');
  { pile : SS sur le groupe de la pile (DGROUP) ou sur son segment }
  SsF := 0; Sp := 0;
  If StackSeg > 0 Then
  Begin
    E := GSeg[StackSeg]^.Lin + GSeg[StackSeg]^.Size;
    G := GSeg[StackSeg]^.Grp;
    SsF := GSeg[StackSeg]^.Lin And Not 15;
    If (G > 0) And (Grps[G]^.Lin >= 0) And (E - (Grps[G]^.Lin And Not 15) <= 65536) Then
      SsF := Grps[G]^.Lin And Not 15;
    Sp := E - SsF;
    If Sp >= 65536 Then Sp := $FFFE;
  End;
  Cs := EntrySeg;
  Ip := EntryLin - EntrySeg;
  If (Ip < 0) Or (Ip > 65535) Then
  Begin
    Cs := EntryLin And Not 15;
    Ip := EntryLin - Cs;
  End;
  OOpen(ExeFileName);
  OW($5A4D);
  OW(FSz Mod 512);
  OW((FSz + 511) Div 512);
  OW(NRel);
  OW(HdrSz Div 16);
  OW(MinA);
  OW(MaxA);
  OW(SsF Shr 4);
  OW(Sp);
  OW(0);
  OW(Ip);
  OW(Cs Shr 4);
  OW($1E);
  OW(0);
  OW(0);
  For K := 0 To RelCnt - 1 Do
    If RelKind^[K] = RK_MZ Then
    Begin
      L := RelLin^[K];
      Sg := (L Shr 4) And $F000;
      OW(L - Sg * 16);
      OW(Sg);
    End;
  OPadTo(HdrSz);
  OImage(0, FileEnd);
  OClose;
End;

Procedure WriteCom;
Begin
  If (EntryLin <> $100) Or (EntrySeg <> 0) Then
    Err(2035, 'le point d''entr'#130'e d''un .COM doit '#136'tre 0000:0100 (ORG 100h), il est ' +
        HexN(EntrySeg Shr 4, 4) + ':' + HexN(EntryLin - EntrySeg, 4));
  If FileEnd > 65536 Then Err(1104, 'programme .COM de plus de 64 Ko');
  If ErrCount > 0 Then Exit;
  If FileEnd < $100 Then FileEnd := $100;
  OOpen(ExeFileName);
  OImage($100, FileEnd - $100);
  OClose;
End;

{ -------------------------------------------------------------------- }
{ modules importes (NE, LX)                                             }
{ -------------------------------------------------------------------- }

Var
  IModName  : Array[1..64] Of TStr40;
  IModCnt   : LongInt;
  INameTab  : PByteArr;    { noms importes (NE) / noms des fonctions (LX) }
  INameLen  : LongInt;

Procedure INamePut(Const S : String);
Var K : LongInt;
Begin
  If INameLen + Length(S) + 1 > 65000 Then Fatal(1104, 'table des noms import'#130's pleine');
  INameTab^[INameLen] := Length(S);
  For K := 1 To Length(S) Do INameTab^[INameLen + K] := Ord(S[K]);
  INameLen := INameLen + Length(S) + 1;
End;

{ NE : noms des modules puis des fonctions dans la meme table ;
  LX : ModIdx seulement (les noms de fonctions vont dans INameTab) }
Procedure CollectImports(NeStyle : Boolean);
Var K, J, D : LongInt; M : String;
Begin
  IModCnt := 0;
  INameLen := 0;
  If NeStyle Then
  Begin
    INameTab^[0] := 0;
    INameLen := 1;
  End
  Else
  Begin
    INameTab^[0] := 0;
    INameLen := 1;
  End;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used Then
    Begin
      M := ModuleBase(Imps[K]^.Module);
      D := 0;
      For J := 1 To IModCnt Do
        If IModName[J] = M Then D := J;
      If D = 0 Then
      Begin
        If IModCnt >= 64 Then Fatal(1104, 'trop de modules import'#130's');
        Inc(IModCnt);
        IModName[IModCnt] := M;
        D := IModCnt;
        If NeStyle Then
        Begin
          Imps[K]^.NameOfs := INameLen;
          INamePut(M);
        End;
      End;
      Imps[K]^.ModIdx := D;
    End;
  { noms des fonctions importees par nom }
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used And (Imps[K]^.Ordn = 0) Then
    Begin
      Imps[K]^.HintRva := INameLen;
      If Imps[K]^.Entry <> '' Then INamePut(Imps[K]^.Entry) Else INamePut(Imps[K]^.Name);
    End;
End;

{ -------------------------------------------------------------------- }
{ OS/2 1.x : NE                                                         }
{ -------------------------------------------------------------------- }

Procedure WriteNe;
Var H, K, U, SegTab, ResTab, ModRef, ImpTab, EntTab, NonRes, NonResLen, P, Shift, Al,
    NR, Fl, MinA, DLen, Cnt, Src, Ss, Sp, Cs, Ip, E, G : LongInt;
    SegOfs : Array[0..MAX_UNIT] Of LongInt;
    MName, Desc : String;
    ModNameOfs : Array[1..64] Of LongInt;
Begin
  CollectImports(True);
  { decalage du nom de chaque module dans la table des noms importes }
  P := 1;
  For K := 1 To IModCnt Do
  Begin
    ModNameOfs[K] := P;
    P := P + Length(IModName[K]) + 1;
  End;
  { longueur des donnees : jusqu'a la derniere relocation au moins }
  For K := 0 To RelCnt - 1 Do
  Begin
    U := RelLin^[K] Div 65536;
    If (U >= 1) And (U <= UnitCnt) Then
    Begin
      Case RelSrc^[K] Of
        0 : E := 1;
        2, 5 : E := 2;
        3, 13 : E := 4;
      Else
        E := 6;
      End;
      E := RelLin^[K] - UBase[U] + E;
      If E > UData[U] Then UData[U] := E;
    End;
  End;
  MName := TrimS(DefName);
  If MName = '' Then MName := UpStr(ChangeExt(BaseOf(ExeFileName), ''));
  Desc := DefDesc;
  If Desc = '' Then Desc := MName;
  H := $80;
  SegTab := $40;
  ResTab := SegTab + 8 * UnitCnt;
  ModRef := ResTab + Length(MName) + 1 + 2 + 1;
  ImpTab := ModRef + 2 * IModCnt;
  EntTab := ImpTab + INameLen;
  Shift := 4;
  Al := 1 Shl Shift;
  NonRes := H + EntTab + 2;
  NonResLen := Length(Desc) + 1 + 2 + 1;
  P := AlignUp(NonRes + NonResLen, Al);
  { position des segments }
  For U := 1 To UnitCnt Do
  Begin
    If UData[U] > 0 Then
    Begin
      SegOfs[U] := P;
      NR := 0;
      For K := 0 To RelCnt - 1 Do
        If RelLin^[K] Div 65536 = U Then Inc(NR);
      P := P + UData[U];
      If NR > 0 Then P := P + 2 + 8 * NR;
      P := AlignUp(P, Al);
    End
    Else SegOfs[U] := 0;
  End;
  { registres de depart }
  Cs := 0; Ip := 0;
  If HasEntry Then
  Begin
    Cs := EntryLin Div 65536;
    Ip := EntryLin - UBase[Cs];
  End;
  Ss := 0; Sp := 0;
  If StackSeg > 0 Then
  Begin
    Ss := GSeg[StackSeg]^.UnitNo;
    Sp := GSeg[StackSeg]^.Lin + GSeg[StackSeg]^.Size - UBase[Ss];
    If Sp >= 65536 Then Sp := $FFFE;
  End;
  OOpen(ExeFileName);
  OStub(H, 'Ce programme exige OS/2.');
  { en-tete NE }
  OB(Ord('N')); OB(Ord('E'));
  OB(5); OB(1);
  OW(EntTab); OW(2);
  OD(0);
  Fl := $0002;
  Case AppType Of
    1 : Fl := Fl Or $0100;
    3 : Fl := Fl Or $0300;
  Else
    Fl := Fl Or $0200;
  End;
  OW(Fl);
  OW(AutoUnit);
  OW(HeapSize);
  OW(0);
  OW(Ip); OW(Cs);
  OW(Sp); OW(Ss);
  OW(UnitCnt);
  OW(IModCnt);
  OW(NonResLen);
  OW(SegTab);
  OW(ResTab);
  OW(ResTab);
  OW(ModRef);
  OW(ImpTab);
  OD(NonRes);
  OW(0);
  OW(Shift);
  OW(0);
  If DefExeType = 'WINDOWS' Then OB(2) Else OB(1);
  OB(0);
  OW(0); OW(0); OW(0);
  If DefExeType = 'WINDOWS' Then OW($030A) Else OW(0);
  { table des segments }
  For U := 1 To UnitCnt Do
  Begin
    DLen := UData[U];
    MinA := USize[U];
    If MinA < DLen Then MinA := DLen;
    If UKind[U] = 0 Then Fl := $0C40 Else Fl := $0C41;
    NR := 0;
    For K := 0 To RelCnt - 1 Do
      If RelLin^[K] Div 65536 = U Then Inc(NR);
    If NR > 0 Then Fl := Fl Or $0100;
    OW(SegOfs[U] Shr Shift);
    OW(DLen And $FFFF);
    OW(Fl);
    OW(MinA And $FFFF);
  End;
  { noms residents }
  OPStr(MName); OW(0); OB(0);
  { modules importes }
  For K := 1 To IModCnt Do OW(ModNameOfs[K]);
  For K := 0 To INameLen - 1 Do OB(INameTab^[K]);
  { points d'entree : aucun }
  OB(0); OB(0);
  { noms non residents : description }
  OPStr(Desc); OW(0); OB(0);
  { segments et relocations }
  For U := 1 To UnitCnt Do
    If SegOfs[U] > 0 Then
    Begin
      OPadTo(SegOfs[U]);
      OImage(UBase[U], UData[U]);
      NR := 0;
      For K := 0 To RelCnt - 1 Do
        If RelLin^[K] Div 65536 = U Then Inc(NR);
      If NR > 0 Then
      Begin
        OW(NR);
        For K := 0 To RelCnt - 1 Do
          If RelLin^[K] Div 65536 = U Then
          Begin
            Src := RelSrc^[K];
            OB(Src);
            If RelKind^[K] = RK_INT Then
            Begin
              OB($04);
              OW(RelLin^[K] - UBase[U]);
              OB(RelVal^[K]); OB(0);
              OW(RelAdd^[K]);
            End
            Else
            Begin
              G := RelVal^[K];
              If Imps[G]^.Ordn > 0 Then
              Begin
                OB($05);
                OW(RelLin^[K] - UBase[U]);
                OW(Imps[G]^.ModIdx);
                OW(Imps[G]^.Ordn);
              End
              Else
              Begin
                OB($06);
                OW(RelLin^[K] - UBase[U]);
                OW(Imps[G]^.ModIdx);
                OW(Imps[G]^.HintRva);
              End;
            End;
          End;
      End;
    End;
  OClose;
  Cnt := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used And (Imps[K]^.Ordn = 0) Then Inc(Cnt);
  If Cnt > 0 Then
    Warn(4074, IStr(Cnt) + ' importation(s) par nom : le noyau d''OS2-Zero n''importe que par ordinal dans un NE');
End;

{ -------------------------------------------------------------------- }
{ OS/2 2.x : LX                                                         }
{ -------------------------------------------------------------------- }

Var
  FxPg, FxOff, FxRel : PLongArr;  { corrections : page, deplacement, relocation }
  FxSorted : PLongArr;
  FxCnt : LongInt;

Function LxRecLen(R : LongInt) : LongInt;
Var N, I : LongInt;
Begin
  N := 4;
  If RelKind^[R] = RK_INT Then
  Begin
    N := N + 1;
    If RelSrc^[R] <> 2 Then N := N + 4;
  End
  Else
  Begin
    I := RelVal^[R];
    N := N + 1;
    If Imps[I]^.Ordn > 0 Then
    Begin
      If Imps[I]^.Ordn < 256 Then N := N + 1 Else N := N + 2;
    End
    Else N := N + 2;
    If RelAdd^[R] <> 0 Then N := N + 4;
  End;
  LxRecLen := N;
End;

Procedure LxRecOut(R, SrcOff : LongInt);
Var I, T, U, Fl : LongInt;
Begin
  OB(RelSrc^[R]);
  If RelKind^[R] = RK_INT Then
  Begin
    T := RelVal^[R];
    U := UnitOfLin(T);
    If U = 0 Then U := 1;
    OB($10);
    OW(SrcOff);
    OB(U);
    If RelSrc^[R] <> 2 Then OD(T - UBase[U]);
  End
  Else
  Begin
    I := RelVal^[R];
    If Imps[I]^.Ordn > 0 Then
    Begin
      Fl := $01;
      If Imps[I]^.Ordn < 256 Then Fl := Fl Or $80;
    End
    Else Fl := $02;
    If RelAdd^[R] <> 0 Then Fl := Fl Or $24;
    OB(Fl);
    OW(SrcOff);
    OB(Imps[I]^.ModIdx);
    If Imps[I]^.Ordn > 0 Then
    Begin
      If Imps[I]^.Ordn < 256 Then OB(Imps[I]^.Ordn) Else OW(Imps[I]^.Ordn);
    End
    Else OW(Imps[I]^.HintRva);
    If RelAdd^[R] <> 0 Then OD(RelAdd^[R]);
  End;
End;

Procedure WriteLx;
Var H, K, J, U, NPages, PgIdx, ObjTab, PgTab, ResName, EntOfs, LoaderEnd, FixPg, FixRec,
    ImpModOfs, ImpProcOfs, FixEnd, DataPages, NonRes, NonResLen, MFlags, EipObj, Eip,
    EspObj, Esp, Pg, O, Sz, L, Fl, Cnt : LongInt;
    UPg, UFirst : Array[0..MAX_UNIT] Of LongInt;
    PgCnt, PgStart : PLongArr;
    MName, Desc : String;
Begin
  CollectImports(False);
  { pointeurs d'importation (__imp_NOM) : relocations des emplacements }
  If SlotSeg > 0 Then
    For K := 1 To ImpCnt Do
      If Imps[K]^.Slot > 0 Then
      Begin
        Imps[K]^.SlotLin := GSeg[SlotSeg]^.Lin + 4 * (Imps[K]^.Slot - 1);
      End;
  { pages : jusqu'a la derniere donnee de chaque objet }
  NPages := 0;
  For U := 1 To UnitCnt Do
  Begin
    UPg[U] := (UData[U] + 4095) Div 4096;
    UFirst[U] := NPages + 1;
    NPages := NPages + UPg[U];
  End;
  GetMem(PgCnt, 4 * (NPages + 2));
  GetMem(PgStart, 4 * (NPages + 2));
  For K := 0 To NPages + 1 Do
  Begin
    PgCnt^[K] := 0; PgStart^[K] := 0;
  End;
  { corrections par page (les champs a cheval aussi dans la page suivante) }
  GetMem(FxPg, 4 * (2 * RelCnt + 2));
  GetMem(FxOff, 4 * (2 * RelCnt + 2));
  GetMem(FxRel, 4 * (2 * RelCnt + 2));
  If (PgCnt = Nil) Or (PgStart = Nil) Or (FxPg = Nil) Or (FxOff = Nil) Or (FxRel = Nil) Then NoMem;
  FxCnt := 0;
  For K := 0 To RelCnt - 1 Do
  Begin
    L := RelLin^[K];
    U := UnitOfLin(L);
    If (U = 0) Or (L - UBase[U] >= UPg[U] * 4096) Then
    Begin
      Err(2036, 'correction hors des pages de donn'#130'es (' + HexN(L, 8) + 'h)');
      Continue;
    End;
    Pg := UFirst[U] - 1 + (L - UBase[U]) Div 4096;
    O := (L - UBase[U]) Mod 4096;
    FxPg^[FxCnt] := Pg; FxOff^[FxCnt] := O; FxRel^[FxCnt] := K;
    Inc(FxCnt);
    Case RelSrc^[K] Of
      0 : Sz := 1;
      2, 5 : Sz := 2;
      3, 7, 8 : Sz := 4;
    Else
      Sz := 6;
    End;
    If (O + Sz > 4096) And ((L - UBase[U]) Div 4096 + 1 < UPg[U]) Then
    Begin
      FxPg^[FxCnt] := Pg + 1; FxOff^[FxCnt] := O - 4096; FxRel^[FxCnt] := K;
      Inc(FxCnt);
    End;
  End;
  For K := 0 To FxCnt - 1 Do Inc(PgCnt^[FxPg^[K]]);
  J := 0;
  For K := 0 To NPages - 1 Do
  Begin
    PgStart^[K] := J;
    J := J + PgCnt^[K];
    PgCnt^[K] := 0;
  End;
  GetMem(FxSorted, 4 * (FxCnt + 1));
  If FxSorted = Nil Then NoMem;
  For K := 0 To FxCnt - 1 Do
  Begin
    FxSorted^[PgStart^[FxPg^[K]] + PgCnt^[FxPg^[K]]] := K;
    Inc(PgCnt^[FxPg^[K]]);
  End;
  { disposition de l'en-tete }
  MName := TrimS(DefName);
  If MName = '' Then MName := UpStr(ChangeExt(BaseOf(ExeFileName), ''));
  Desc := DefDesc;
  If Desc = '' Then Desc := MName;
  H := $80;
  ObjTab := $C4;
  PgTab := ObjTab + 24 * UnitCnt;
  ResName := PgTab + 8 * NPages;
  EntOfs := ResName + Length(MName) + 1 + 2 + 1;
  LoaderEnd := EntOfs + 1;
  FixPg := LoaderEnd;
  FixRec := FixPg + 4 * (NPages + 1);
  L := 0;
  For K := 0 To FxCnt - 1 Do L := L + LxRecLen(FxRel^[K]);
  ImpModOfs := FixRec + L;
  ImpProcOfs := ImpModOfs;
  For K := 1 To IModCnt Do ImpProcOfs := ImpProcOfs + 1 + Length(IModName[K]);
  FixEnd := ImpProcOfs + INameLen;
  DataPages := AlignUp(H + FixEnd, 512);
  NonRes := DataPages;
  For U := 1 To UnitCnt Do NonRes := NonRes + UData[U];
  NonResLen := Length(Desc) + 1 + 2 + 1;
  { point d'entree et pile }
  EipObj := 0; Eip := 0;
  If HasEntry Then
  Begin
    EipObj := UnitOfLin(EntryLin);
    If EipObj > 0 Then Eip := EntryLin - UBase[EipObj];
  End;
  EspObj := StackUnit;
  Esp := 0;
  If EspObj > 0 Then Esp := USize[EspObj];
  MFlags := $0200;
  Case AppType Of
    1 : MFlags := $0100;
    3 : MFlags := $0300;
  End;
  OOpen(ExeFileName);
  OStub(H, 'Ce programme exige OS/2.');
  OB(Ord('L')); OB(Ord('X')); OB(0); OB(0);
  OD(0);
  OW(2); OW(1);
  OD(0);
  OD(MFlags);
  OD(NPages);
  OD(EipObj); OD(Eip);
  OD(EspObj); OD(Esp);
  OD(4096); OD(0);
  OD(FixEnd - FixPg); OD(0);
  OD(LoaderEnd - ObjTab); OD(0);
  OD(ObjTab); OD(UnitCnt);
  OD(PgTab); OD(0);
  OD(ResName); OD(0);
  OD(ResName); OD(EntOfs);
  OD(0); OD(0);
  OD(FixPg); OD(FixRec);
  OD(ImpModOfs); OD(IModCnt);
  OD(ImpProcOfs); OD(0);
  OD(DataPages); OD(0);
  OD(NonRes); OD(NonResLen); OD(0);
  OD(AutoUnit);
  OD(0); OD(0); OD(0); OD(0);
  OD(HeapSize); OD(Esp);
  OPadTo(H + ObjTab);
  { objets }
  For U := 1 To UnitCnt Do
  Begin
    Case UKind[U] Of
      0 : Fl := $2005;
    Else
      Fl := $2003;
    End;
    OD(USize[U]);
    OD(UBase[U]);
    OD(Fl);
    OD(UFirst[U]);
    OD(UPg[U]);
    OD(0);
  End;
  { pages }
  L := 0;
  For U := 1 To UnitCnt Do
    For K := 0 To UPg[U] - 1 Do
    Begin
      OD(L);
      If K < UPg[U] - 1 Then Sz := 4096 Else Sz := UData[U] - K * 4096;
      OW(Sz); OW(0);
      L := L + Sz;
    End;
  { noms residents, points d'entree }
  OPStr(MName); OW(0); OB(0);
  OB(0);
  { table des pages de corrections }
  L := 0;
  For Pg := 0 To NPages Do
  Begin
    OD(L);
    If Pg < NPages Then
      For J := PgStart^[Pg] To PgStart^[Pg] + PgCnt^[Pg] - 1 Do
        L := L + LxRecLen(FxRel^[FxSorted^[J]]);
  End;
  { enregistrements de corrections }
  For Pg := 0 To NPages - 1 Do
    For J := PgStart^[Pg] To PgStart^[Pg] + PgCnt^[Pg] - 1 Do
    Begin
      K := FxSorted^[J];
      LxRecOut(FxRel^[K], FxOff^[K] And $FFFF);
    End;
  For K := 1 To IModCnt Do OPStr(IModName[K]);
  For K := 0 To INameLen - 1 Do OB(INameTab^[K]);
  OPadTo(DataPages);
  { pages de donnees }
  For U := 1 To UnitCnt Do OImage(UBase[U], UData[U]);
  { noms non residents }
  OPStr(Desc); OW(0); OB(0);
  OClose;
  Cnt := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used And (Imps[K]^.Ordn = 0) Then Inc(Cnt);
  If Cnt > 0 Then
    Warn(4074, IStr(Cnt) + ' importation(s) par nom (OS/2 importe surtout par ordinal)');
End;

{ -------------------------------------------------------------------- }
{ Windows : PE 32 bits                                                  }
{ -------------------------------------------------------------------- }

Procedure WriteSectHdr(Const Nm : String; U, RawPtr, Ch : LongInt);
Var K : LongInt;
Begin
  For K := 1 To 8 Do
    If K <= Length(Nm) Then OB(Ord(Nm[K])) Else OB(0);
  OD(USize[U]);
  OD(UBase[U]);
  OD(AlignUp(UData[U], $200));
  If UData[U] > 0 Then OD(RawPtr) Else OD(0);
  OD(0); OD(0); OW(0); OW(0);
  OD(Ch);
End;

Procedure WritePe;
Var NSec, HdrSz, P, U, K, Code, IData, UData0, StkRes, Cnt : LongInt;
    Raw : Array[0..MAX_UNIT] Of LongInt;
    Secs : Array[1..3] Of LongInt;
Begin
  NSec := 0;
  If TextSect > 0 Then Begin Inc(NSec); Secs[NSec] := TextSect; End;
  If DataSect > 0 Then Begin Inc(NSec); Secs[NSec] := DataSect; End;
  If IdataSect > 0 Then Begin Inc(NSec); Secs[NSec] := IdataSect; End;
  HdrSz := AlignUp($178 + 40 * NSec, $200);
  P := HdrSz;
  Code := 0; IData := 0; UData0 := 0;
  For K := 1 To NSec Do
  Begin
    U := Secs[K];
    Raw[U] := P;
    P := P + AlignUp(UData[U], $200);
    If U = TextSect Then Code := Code + AlignUp(UData[U], $200)
    Else IData := IData + AlignUp(UData[U], $200);
    If USize[U] > UData[U] Then UData0 := UData0 + AlignUp(USize[U] - UData[U], $200);
  End;
  StkRes := StackSize;
  If Not StackSet Then StkRes := DEF_STACK_PE;
  OOpen(ExeFileName);
  OStub($80, 'Ce programme exige Windows.');
  OStr('PE'); OB(0); OB(0);
  { en-tete COFF }
  OW($014C);
  OW(NSec);
  OD(0); OD(0); OD(0);
  OW($E0);
  OW($010F);
  { en-tete optionnel }
  OW($010B);
  OB(2); OB(0);
  OD(Code);
  OD(IData);
  OD(UData0);
  OD(EntryLin);
  If TextSect > 0 Then OD(UBase[TextSect]) Else OD(0);
  If DataSect > 0 Then OD(UBase[DataSect])
  Else If IdataSect > 0 Then OD(UBase[IdataSect])
  Else OD(0);
  OD(ImageBase);
  OD($1000); OD($200);
  OW(4); OW(0);
  OW(0); OW(0);
  OW(4); OW(0);
  OD(0);
  OD(ImgTotal);
  OD(HdrSz);
  OD(0);
  OW(SubSystem);
  OW(0);
  OD(StkRes); OD($1000);
  If HeapSize > 0 Then OD(HeapSize) Else OD($100000);
  OD($1000);
  OD(0);
  OD(16);
  { repertoires de donnees }
  For K := 0 To 15 Do
    If (K = 1) And (IdataSect > 0) Then
    Begin
      OD(IdataRva); OD(20 * (NDll + 1));
    End
    Else If (K = 12) And (IdataSect > 0) Then
    Begin
      OD(IatRva); OD(IatSize);
    End
    Else
    Begin
      OD(0); OD(0);
    End;
  { sections }
  For K := 1 To NSec Do
  Begin
    U := Secs[K];
    If U = TextSect Then WriteSectHdr('.text', U, Raw[U], LongInt($60000020))
    Else If U = DataSect Then
    Begin
      If UData[U] > 0 Then WriteSectHdr('.data', U, Raw[U], LongInt($C0000040))
      Else WriteSectHdr('.bss', U, Raw[U], LongInt($C0000080));
    End
    Else WriteSectHdr('.idata', U, Raw[U], LongInt($C0000040));
  End;
  OPadTo(HdrSz);
  For K := 1 To NSec Do
  Begin
    U := Secs[K];
    If UData[U] > 0 Then
    Begin
      OPadTo(Raw[U]);
      OImage(UBase[U], UData[U]);
      OPadTo(Raw[U] + AlignUp(UData[U], $200));
    End;
  End;
  OClose;
  If ImageBase <> $400000 Then
    Warn(4075, 'OS2-Zero ne charge un PE qu''a l''adresse 00400000h (/BASE)');
  Cnt := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used And (Imps[K]^.Ordn > 0) Then Inc(Cnt);
  If Cnt > 0 Then
    Warn(4074, IStr(Cnt) + ' importation(s) par ordinal : OS2-Zero n''importe que par nom dans un PE');
End;

{ ====================================================================
  Carte (.MAP)
  ==================================================================== }

Var
  MapF : Text;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

{ adresse lisible d'une adresse lineaire (trame Fr pour MS-DOS) }
Function AddrStr(L, Fr : LongInt) : String;
Var U : LongInt;
Begin
  Case Fmt Of
    FMT_DOS, FMT_COM : AddrStr := HexN(Fr Shr 4, 4) + ':' + HexN(L - Fr, 4);
    FMT_NE :
      Begin
        U := L Div 65536;
        AddrStr := HexN(U, 4) + ':' + HexN(L - U * 65536, 4);
      End;
  Else
    Begin
      U := UnitOfLin(L);
      If U > 0 Then AddrStr := HexN(U, 4) + ':' + HexN(L - UBase[U], 8)
      Else AddrStr := '0000:' + HexN(L + AddrBias, 8);
    End;
  End;
End;

Function SymAddr(S : LongInt; Var KeyV : LongInt) : String;
Var L, Fr, R : LongInt;
Begin
  R := RealSym(S);
  KeyV := 0;
  SymAddr := '';
  If R = 0 Then Exit;
  With Syms^[R]^ Do
    Case Kind Of
      SK_PUB, SK_IMPPTR :
        If SymLin(R, L, Fr) Then
        Begin
          KeyV := L;
          If (Fmt = FMT_LX) Or (Fmt = FMT_PE) Then
            SymAddr := AddrStr(L, Fr) + '  ' + HexN(L + AddrBias, 8)
          Else SymAddr := AddrStr(L, Fr);
        End
        Else
        Begin
          SymAddr := HexN(GSeg[CSeg^[SegNo]]^.AbsFrame, 4) + ':' + HexN(COfs^[SegNo] + Off, 4) + '  Abs';
          KeyV := -1;
        End;
      SK_ABS :
        Begin
          SymAddr := HexN(SegNo, 4) + ':' + HexN(Off, 4) + '  Abs';
          KeyV := -1;
        End;
      SK_IMP :
        Begin
          If Fmt = FMT_PE Then
          Begin
            KeyV := Imps[Imp]^.ThunkLin;
            SymAddr := AddrStr(KeyV, 0) + '  Imp';
          End
          Else
          Begin
            KeyV := -2;
            SymAddr := '0000:0000  Imp';
          End;
        End;
    End;
End;

Function ImpDesc(K : LongInt) : String;
Begin
  If Imps[K]^.Ordn > 0 Then ImpDesc := Imps[K]^.Module + '.' + IStr(Imps[K]^.Ordn)
  Else If Imps[K]^.Entry <> '' Then ImpDesc := Imps[K]^.Module + '.' + Imps[K]^.Entry
  Else ImpDesc := Imps[K]^.Module + '.' + Imps[K]^.Name;
End;

Procedure WriteMap;
Var K, J, N, T, G, Gap, Lin, Fr, Ky : LongInt; Idx, Val : PLongArr; S, A : String; Sw : Boolean;
Begin
  If (MapFileName = '') Or (UpStr(MapFileName) = 'NUL') Then Exit;
  Assign(MapF, MapFileName);
  Rewrite(MapF);
  If IOResult <> 0 Then
  Begin
    Warn(4080, 'impossible de cr'#130'er la carte ' + MapFileName);
    Exit;
  End;
  WriteLn(MapF);
  WriteLn(MapF, ' ', UpStr(ChangeExt(BaseOf(ExeFileName), '')));
  WriteLn(MapF, ' Format : ', FmtName(Fmt));
  WriteLn(MapF);
  If (Fmt = FMT_DOS) Or (Fmt = FMT_COM) Then
    WriteLn(MapF, ' Start  Stop   Length Name                   Class')
  Else If Fmt = FMT_NE Then
    WriteLn(MapF, ' Start     Length Name                   Class')
  Else
    WriteLn(MapF, ' Start         Length    Name                   Class');
  For K := 1 To SegOrdCnt Do
  Begin
    G := SegOrd[K];
    With GSeg[G]^ Do
      If (Fmt = FMT_DOS) Or (Fmt = FMT_COM) Then
      Begin
        If Size > 0 Then T := Lin + Size - 1 Else T := Lin;
        WriteLn(MapF, ' ', HexN(Lin, 5), 'H ', HexN(T, 5), 'H ', HexN(Size, 5), 'H ',
                PadR(Name, 22), ' ', Cls);
      End
      Else If Fmt = FMT_NE Then
        WriteLn(MapF, ' ', AddrStr(Lin, 0), ' ', HexN(Size, 5), 'H ', PadR(Name, 22), ' ', Cls)
      Else
        WriteLn(MapF, ' ', AddrStr(Lin, 0), ' ', HexN(Size, 8), 'H ', PadR(Name, 22), ' ', Cls);
  End;
  For K := 1 To GSegCnt Do
    If GSeg[K]^.IsAbs Then
      WriteLn(MapF, ' ', HexN(GSeg[K]^.AbsFrame, 4), ':0000 ', HexN(GSeg[K]^.Size, 5), 'H ',
              PadR(GSeg[K]^.Name, 22), ' ', GSeg[K]^.Cls, ' (AT)');
  If GrpCnt > 0 Then
  Begin
    WriteLn(MapF);
    WriteLn(MapF, ' Origin   Group');
    For K := 1 To GrpCnt Do
      If Grps[K]^.Lin >= 0 Then
      Begin
        If (Fmt = FMT_DOS) Or (Fmt = FMT_COM) Then
          WriteLn(MapF, ' ', HexN(Grps[K]^.Lin Shr 4, 4), ':0   ', Grps[K]^.Name)
        Else If Fmt = FMT_NE Then
          WriteLn(MapF, ' ', HexN(Grps[K]^.UnitNo, 4), ':0   ', Grps[K]^.Name)
        Else
          WriteLn(MapF, ' 0000:0   ', Grps[K]^.Name);
      End;
  End;
  If (Fmt = FMT_NE) Or (Fmt = FMT_LX) Or (Fmt = FMT_PE) Then
  Begin
    WriteLn(MapF);
    If Fmt = FMT_PE Then WriteLn(MapF, ' Section  Adresse   Taille    Nom')
    Else WriteLn(MapF, ' Segment  Base      Taille    Nom');
    For K := 1 To UnitCnt Do
      WriteLn(MapF, ' ', HexN(K, 4), '     ', HexN(UBase[K] + AddrBias, 8), '  ', HexN(USize[K], 8), '  ', UName[K]);
  End;
  { symboles publics }
  N := 0;
  For K := 1 To SymCnt Do
    If (Syms^[K]^.Key[1] <> '#') And ((Syms^[K]^.Kind = SK_PUB) Or (Syms^[K]^.Kind = SK_ABS) Or
       ((Syms^[K]^.Kind = SK_IMP) And Syms^[K]^.Ref)) Then Inc(N);
  If (N > 0) And PublicsMapRequested Then
  Begin
    GetMem(Idx, 4 * (N + 1));
    GetMem(Val, 4 * (N + 1));
    If (Idx = Nil) Or (Val = Nil) Then NoMem;
    J := 0;
    For K := 1 To SymCnt Do
      If (Syms^[K]^.Key[1] <> '#') And ((Syms^[K]^.Kind = SK_PUB) Or (Syms^[K]^.Kind = SK_ABS) Or
         ((Syms^[K]^.Kind = SK_IMP) And Syms^[K]^.Ref)) Then
      Begin
        Idx^[J] := K;
        S := SymAddr(K, Ky);
        Val^[J] := Ky;
        Inc(J);
      End;
    { par nom (tri de Shell) }
    Gap := N Div 2;
    While Gap > 0 Do
    Begin
      Repeat
        Sw := False;
        For K := 0 To N - 1 - Gap Do
          If UpStr(Syms^[Idx^[K]]^.Name) > UpStr(Syms^[Idx^[K + Gap]]^.Name) Then
          Begin
            T := Idx^[K]; Idx^[K] := Idx^[K + Gap]; Idx^[K + Gap] := T;
            T := Val^[K]; Val^[K] := Val^[K + Gap]; Val^[K + Gap] := T;
            Sw := True;
          End;
      Until Not Sw;
      Gap := Gap Div 2;
    End;
    WriteLn(MapF);
    WriteLn(MapF, '  Address         Publics by Name');
    WriteLn(MapF);
    For K := 0 To N - 1 Do
    Begin
      A := SymAddr(Idx^[K], Ky);
      S := Syms^[Idx^[K]]^.Name;
      If Syms^[RealSym(Idx^[K])]^.Kind = SK_IMP Then S := S + ' (' + ImpDesc(Syms^[RealSym(Idx^[K])]^.Imp) + ')';
      WriteLn(MapF, ' ', PadR(A, 24), ' ', S);
    End;
    { par valeur }
    Gap := N Div 2;
    While Gap > 0 Do
    Begin
      Repeat
        Sw := False;
        For K := 0 To N - 1 - Gap Do
          If Val^[K] > Val^[K + Gap] Then
          Begin
            T := Idx^[K]; Idx^[K] := Idx^[K + Gap]; Idx^[K + Gap] := T;
            T := Val^[K]; Val^[K] := Val^[K + Gap]; Val^[K + Gap] := T;
            Sw := True;
          End;
      Until Not Sw;
      Gap := Gap Div 2;
    End;
    WriteLn(MapF);
    WriteLn(MapF, '  Address         Publics by Value');
    WriteLn(MapF);
    For K := 0 To N - 1 Do
      WriteLn(MapF, ' ', PadR(SymAddr(Idx^[K], Ky), 24), ' ', Syms^[Idx^[K]]^.Name);
    FreeMem(Idx, 4 * (N + 1));
    FreeMem(Val, 4 * (N + 1));
  End;
  { numeros de lignes }
  If LineNumbersRequested And (LineCnt > 0) Then
  Begin
    WriteLn(MapF);
    WriteLn(MapF, ' Line numbers');
    WriteLn(MapF);
    S := '';
    For K := 0 To LineCnt - 1 Do
    Begin
      G := CSeg^[LinSeg^[K]];
      Lin := GSeg[G]^.Lin + COfs^[LinSeg^[K]] + LinOfs^[K];
      Fr := SegFrame(G);
      S := S + PadR(IStr(LinNum^[K]), 6) + AddrStr(Lin, Fr) + '   ';
      If Length(S) > 60 Then
      Begin
        WriteLn(MapF, ' ', S);
        S := '';
      End;
    End;
    If S <> '' Then WriteLn(MapF, ' ', S);
  End;
  { importations }
  J := 0;
  For K := 1 To ImpCnt Do
    If Imps[K]^.Used Then Inc(J);
  If J > 0 Then
  Begin
    WriteLn(MapF);
    WriteLn(MapF, ' Importations');
    WriteLn(MapF);
    For K := 1 To ImpCnt Do
      If Imps[K]^.Used Then WriteLn(MapF, ' ', PadR(Imps[K]^.Name, 32), ' ', ImpDesc(K));
  End;
  WriteLn(MapF);
  If HasEntry Then
    WriteLn(MapF, 'Program entry point at ', AddrStr(EntryLin, EntrySeg))
  Else
    WriteLn(MapF, 'Pas de point d''entr'#130'e');
  If (ErrCount > 0) Or (WarnCount > 0) Then
  Begin
    WriteLn(MapF);
    WriteLn(MapF, ErrCount, ' erreur(s), ', WarnCount, ' avertissement(s)');
  End;
  Close(MapF);
End;

{ ====================================================================
  Aide
  ==================================================================== }

Procedure ShowLinkHelp;
Begin
  WriteLn('LINK : '#130'diteur de liens OMF (MS-DOS, OS/2 et Windows).');
  WriteLn;
  WriteLn('Syntaxe :');
  WriteLn('  LINK objets[+objets...] [,ex'#130'cutable [,carte [,biblioth'#138'ques [,fichier.DEF]]]] [;]');
  WriteLn('  LINK @fichier_r'#130'ponse');
  WriteLn;
  WriteLn('Formats (choisis par option, sinon par le .DEF, sinon par les objets :');
  WriteLn('segments USE32 -> LX, USE16 -> MS-DOS) :');
  WriteLn('  /FORMAT:DOS  /DOS       MS-DOS .EXE (MZ)');
  WriteLn('  /FORMAT:COM  /TINY /T   MS-DOS .COM (ORG 100h)');
  WriteLn('  /FORMAT:NE   /NE        OS/2 1.x 16 bits (NE)');
  WriteLn('  /FORMAT:LX   /LX        OS/2 2.x et Warp 32 bits (LX)');
  WriteLn('  /FORMAT:PE   /PE        Windows 32 bits (PE)');
  WriteLn('  /SUBSYSTEM:CONSOLE|WINDOWS  programme PE console ou fen'#136'tre');
  WriteLn('Options :');
  WriteLn('  /MAP[:fichier] /M    carte avec les symboles publics (:NUL : aucune)');
  WriteLn('  /LINENUMBERS /LI     num'#130'ros de lignes dans la carte');
  WriteLn('  /STACK:n /ST:n       taille de la pile        /HEAP:n  tas (NE, LX, PE)');
  WriteLn('  /CPARMAXALLOC:n /CP  MAXALLOC d''un MZ (paragraphes)  /HIGH /HI  MAXALLOC 0');
  WriteLn('  /DOSSEG /DO          ordre DOS des segments (code, autres, DGROUP)');
  WriteLn('  /DSALLOCATE /DS      accept'#130' (avec /DOSSEG)  /EXEPACK /E, /O:n  ignor'#130's');
  WriteLn('  /NOD                 sans les biblioth'#138'ques par d'#130'faut des objets');
  WriteLn('  /NOG                 symboles sans leur groupe   /NOI  majuscules distinctes');
  WriteLn('  /SEGMENTS:n /SE:n    nombre maximal de segments');
  WriteLn('  /TRACE[:LIB|SYM|ALL[=filtre],...] /TR  modules tir'#130's des biblioth'#138'ques');
  WriteLn('  /DEF:fichier         fichier de d'#130'finitions (.DEF)');
  WriteLn('  /API                 importe les API connues (NE : DOSCALLS, VIOCALLS,');
  WriteLn('                       KBDCALLS... ; LX : DOSCALLS ; PE : KERNEL32)');
  WriteLn('  /ENTRY:nom           point d''entr'#130'e      /BASE:adresse  base d''un PE');
  WriteLn('  /PMTYPE:PM|VIO|NOVIO type d''application OS/2');
  WriteLn('  /INFORMATION /INF    d'#130'roulement   /NOLOGO  sans banni'#138're   /PAUSE /P');
  WriteLn('  /HELP /H /?          cette aide');
  WriteLn('.DEF : NAME, DESCRIPTION, EXETYPE OS2|WINDOWS|DOS|NT, STUB, HEAPSIZE,');
  WriteLn('       STACKSIZE, IMPORTS [interne=]MODULE.nom|MODULE.ordinal');
End;

{ ====================================================================
  Ligne de commande (syntaxe du LINK de Microsoft)
  ==================================================================== }

Procedure FlushSpecItem;
Var Item : String;
Begin
  Item := TrimS(SpecCurrentItem);
  SpecCurrentItem := '';
  If Item = '' Then Exit;
  Case SpecField Of
    0 :
      Begin
        If ObjCnt >= MAX_OBJ Then Fatal(1056, 'trop de fichiers objets');
        Inc(ObjCnt);
        ObjList[ObjCnt] := DefaultExt(Item, '.OBJ');
      End;
    1 :
      If Not ExeNamed Then
      Begin
        ExeFileName := Item;
        ExeNamed := True;
      End;
    2 :
      Begin
        If UpStr(Item) = 'NUL' Then MapFileName := 'NUL'
        Else MapFileName := DefaultExt(Item, '.MAP');
        MapRequested := True;
      End;
    3 : AddLibName(Item, True);
  Else
    DefFileName := DefaultExt(Item, '.DEF');
  End;
End;

Procedure FeedSpecToken(Const Tok : String);
Var K : LongInt; Ch : Char;
Begin
  For K := 1 To Length(Tok) Do
  Begin
    If SpecTerminated Then Break;
    Ch := Tok[K];
    Case Ch Of
      ';' :
        Begin
          FlushSpecItem;
          SpecTerminated := True;
        End;
      ',' :
        Begin
          FlushSpecItem;
          If SpecField < 4 Then Inc(SpecField);
        End;
      '+' :
        If (SpecField = 0) Or (SpecField = 3) Then FlushSpecItem
        Else SpecCurrentItem := SpecCurrentItem + Ch;
    Else
      SpecCurrentItem := SpecCurrentItem + Ch;
    End;
  End;
  { un espace separe aussi les objets et les bibliotheques }
  If (SpecField = 0) Or (SpecField = 3) Then FlushSpecItem;
End;

Procedure ApplyTraceDirective(RawItem : String; Var HadError : Boolean);
Var Item, KeyPart, ValPart : String; EqPos : LongInt;
Begin
  Item := UpStr(TrimS(RawItem));
  If Item = '' Then Exit;
  EqPos := Pos('=', Item);
  If EqPos > 0 Then
  Begin
    KeyPart := TrimS(Copy(Item, 1, EqPos - 1));
    ValPart := TrimS(Copy(Item, EqPos + 1, 255));
  End
  Else
  Begin
    KeyPart := Item;
    ValPart := '';
  End;
  If (KeyPart = '') Or (KeyPart = 'ALL') Then
  Begin
    TraceLibSymbolsRequested := True;
    If EqPos > 0 Then
    Begin
      TraceLibNameFilter := ValPart;
      TraceSymNameFilter := Copy(ValPart, 1, 40);
    End;
  End
  Else If (KeyPart = 'LIB') Or (KeyPart = 'MODULE') Or (KeyPart = 'MOD') Or (KeyPart = 'NOSYM') Then
  Begin
    TraceLibSymbolsRequested := False;
    If EqPos > 0 Then TraceLibNameFilter := ValPart;
  End
  Else If (KeyPart = 'SYM') Or (KeyPart = 'SYMBOL') Or (KeyPart = 'SYMBOLS') Then
  Begin
    TraceLibSymbolsRequested := True;
    If EqPos > 0 Then TraceSymNameFilter := Copy(ValPart, 1, 40);
  End
  Else HadError := True;
End;

Procedure ParseTraceOptionValue(TraceValue : String);
Var Rest, Item : String; CommaPos : LongInt; HadError : Boolean;
Begin
  Rest := TrimS(TraceValue);
  If Rest = '' Then
  Begin
    TraceLibSymbolsRequested := True;
    Exit;
  End;
  HadError := False;
  Repeat
    CommaPos := Pos(',', Rest);
    If CommaPos > 0 Then
    Begin
      Item := Copy(Rest, 1, CommaPos - 1);
      Delete(Rest, 1, CommaPos);
    End
    Else
    Begin
      Item := Rest;
      Rest := '';
    End;
    ApplyTraceDirective(Item, HadError);
  Until Rest = '';
  If HadError Then
    Warn(4081, '/TRACE:' + TraceValue + ' invalide (LIB, SYM, ALL et =filtre, s'#130'par'#130's par des virgules)');
End;

Procedure NeedNum(Const Opt, Val : String; Var N : LongInt);
Begin
  If Not ParseNum(Val, N) Then Fatal(1083, 'valeur invalide pour /' + Opt + ' : ' + Val);
End;

Procedure ParseOptionToken(RawTok : String);
Var Work, Opt, Val, VU : String; P, Num : LongInt;
Begin
  Work := TrimS(RawTok);
  If Work = '' Then Exit;
  If (Work[1] = '/') Or (Work[1] = '-') Then Delete(Work, 1, 1);
  P := Pos(':', Work);
  If P > 0 Then
  Begin
    Opt := UpStr(Copy(Work, 1, P - 1));
    Val := Copy(Work, P + 1, 255);
  End
  Else
  Begin
    Opt := UpStr(Work);
    Val := '';
  End;
  VU := UpStr(Val);
  If (Opt = '?') Or (Opt = 'H') Or (Opt = 'HE') Or (Opt = 'HELP') Then
  Begin
    ShowLinkHelp;
    Halt(0);
  End
  Else If (Opt = 'CP') Or (Opt = 'CPARMAXALLOC') Then
  Begin
    NeedNum(Opt, Val, Num);
    If Num > 65535 Then Num := 65535;
    MaxAllocParagraphs := Num;
  End
  Else If (Opt = 'DS') Or (Opt = 'DSALLOCATE') Then
  Begin
    DsAllocateTop := True;
    DosSegOrdering := True;
  End
  Else If (Opt = 'DO') Or (Opt = 'DOSSEG') Then DosSegOrdering := True
  Else If (Opt = 'E') Or (Opt = 'EXEPACK') Then ExePackRequested := True
  Else If (Opt = 'HI') Or (Opt = 'HIGH') Then HighLoadRequested := True
  Else If (Opt = 'LI') Or (Opt = 'LINENUMBERS') Then
  Begin
    LineNumbersRequested := True;
    MapRequested := True;
  End
  Else If (Opt = 'M') Or (Opt = 'MAP') Then
  Begin
    PublicsMapRequested := True;
    MapRequested := True;
    If Val <> '' Then
    Begin
      If VU = 'NUL' Then MapFileName := 'NUL'
      Else If (VU <> 'FULL') And (VU <> 'F') Then MapFileName := DefaultExt(Val, '.MAP');
    End;
  End
  Else If (Opt = 'NOD') Or (Opt = 'NODEFAULTLIBRARYSEARCH') Then NoDefaultLibrarySearch := True
  Else If (Opt = 'NOG') Or (Opt = 'NOGROUPASSOCIATION') Then NoGroupAssociation := True
  Else If (Opt = 'NOI') Or (Opt = 'NOIGNORECASE') Then NoIgnoreCase := True
  Else If (Opt = 'NOL') Or (Opt = 'NOLOGO') Then NoLogo := True
  Else If (Opt = 'INF') Or (Opt = 'INFORMATION') Then InfoMode := True
  Else If (Opt = 'O') Or (Opt = 'OVERLAYINTERRUPT') Then
  Begin
    NeedNum(Opt, Val, Num);
    If Num > 255 Then Fatal(1083, '/' + Opt + ' doit '#136'tre entre 0 et 255');
    OverlayInterruptSet := True;
    OverlayInterruptValue := Num;
  End
  Else If (Opt = 'P') Or (Opt = 'PAUSE') Then PauseRequested := True
  Else If (Opt = 'SE') Or (Opt = 'SEGMENTS') Then
  Begin
    NeedNum(Opt, Val, Num);
    If Num < 1 Then Num := 1;
    If Num > MAX_UNIT Then Num := MAX_UNIT;
    MaxSegmentsOption := Num;
  End
  Else If (Opt = 'ST') Or (Opt = 'STACK') Then
  Begin
    NeedNum(Opt, Val, Num);
    If Num < 16 Then Num := 16;
    If Num > $4000000 Then Num := $4000000;
    StackSize := Num;
    StackSet := True;
  End
  Else If (Opt = 'HEAP') Or (Opt = 'HEAPSIZE') Then
  Begin
    NeedNum(Opt, Val, Num);
    HeapSize := Num;
  End
  Else If (Opt = 'TR') Or (Opt = 'TRACE') Then
  Begin
    TraceLibRequested := True;
    ParseTraceOptionValue(Val);
  End
  Else If (Opt = 'T') Or (Opt = 'TINY') Or (Opt = 'COM') Then FmtOpt := FMT_COM
  Else If Opt = 'DOS' Then FmtOpt := FMT_DOS
  Else If Opt = 'NE' Then FmtOpt := FMT_NE
  Else If Opt = 'LX' Then FmtOpt := FMT_LX
  Else If Opt = 'PE' Then FmtOpt := FMT_PE
  Else If (Opt = 'F') Or (Opt = 'FORMAT') Then
  Begin
    If (VU = 'DOS') Or (VU = 'MZ') Or (VU = 'EXE') Then FmtOpt := FMT_DOS
    Else If (VU = 'COM') Or (VU = 'TINY') Then FmtOpt := FMT_COM
    Else If (VU = 'NE') Or (VU = 'OS2') Or (VU = 'OS216') Then FmtOpt := FMT_NE
    Else If (VU = 'LX') Or (VU = 'OS232') Or (VU = 'WARP') Then FmtOpt := FMT_LX
    Else If (VU = 'PE') Or (VU = 'WIN32') Or (VU = 'WINDOWS') Or (VU = 'NT') Then FmtOpt := FMT_PE
    Else Fatal(1083, 'format inconnu : ' + Val + ' (DOS, COM, NE, LX ou PE)');
  End
  Else If (Opt = 'SUBSYSTEM') Or (Opt = 'SUBSYS') Then
  Begin
    P := Pos(',', VU);
    If P > 0 Then VU := Copy(VU, 1, P - 1);
    If VU = 'CONSOLE' Then SubSystem := 3
    Else If VU = 'WINDOWS' Then SubSystem := 2
    Else Fatal(1083, 'sous-syst'#138'me inconnu : ' + Val + ' (CONSOLE ou WINDOWS)');
  End
  Else If Opt = 'BASE' Then
  Begin
    NeedNum(Opt, Val, Num);
    ImageBase := Num And LongInt($FFFF0000);
    BaseSet := True;
  End
  Else If Opt = 'ENTRY' Then EntryName := Val
  Else If Opt = 'DEF' Then DefFileName := DefaultExt(Val, '.DEF')
  Else If Opt = 'API' Then AutoApi := True
  Else If (Opt = 'PM') Or (Opt = 'PMTYPE') Then
  Begin
    If VU = 'PM' Then AppType := 3
    Else If VU = 'VIO' Then AppType := 2
    Else If VU = 'NOVIO' Then AppType := 1
    Else Fatal(1083, '/PMTYPE:' + Val + ' (PM, VIO ou NOVIO)');
  End
  Else Warn(4082, 'option inconnue ignor'#130'e : /' + Opt);
End;

Procedure ProcessInputToken(Const Tok : String); Forward;

Procedure TokenizeAndProcessLine(Const Line : String);
Var K : LongInt; InQuote : Boolean; Ch : Char; Tok : String;
Begin
  InQuote := False;
  Tok := '';
  For K := 1 To Length(Line) Do
  Begin
    Ch := Line[K];
    If Ch = '"' Then
    Begin
      InQuote := Not InQuote;
      Continue;
    End;
    If Not InQuote And ((Ch = ' ') Or (Ch = #9)) Then
    Begin
      If Tok <> '' Then
      Begin
        ProcessInputToken(Tok);
        Tok := '';
        If SpecTerminated Then Exit;
      End;
    End
    Else Tok := Tok + Ch;
  End;
  If Tok <> '' Then ProcessInputToken(Tok);
End;

Procedure ProcessResponseFile(RespFile : String);
Var F : Text; Line, FName, S : String; E : LongInt;
Begin
  FName := TrimS(RespFile);
  If FName = '' Then Exit;
  If ResponseDepth >= 8 Then Fatal(1084, 'trop de fichiers r'#130'ponse imbriqu'#130's');
  Assign(F, FName);
  Reset(F);
  E := IOResult;
  If (E <> 0) And Not HasExt(FName) Then
  Begin
    FName := FName + '.LNK';
    Assign(F, FName);
    Reset(F);
    E := IOResult;
  End;
  If E <> 0 Then Fatal(1084, 'impossible de lire le fichier r'#130'ponse ' + RespFile);
  Inc(ResponseDepth);
  While Not Eof(F) Do
  Begin
    ReadLn(F, Line);
    { une fin de ligne separe les champs comme une virgule (LINK de Microsoft) }
    TokenizeAndProcessLine(Line);
    If SpecTerminated Then Break;
    If SpecField < 4 Then
    Begin
      FlushSpecItem;
      S := TrimS(Line);
      If S <> '' Then
        If S[Length(S)] <> '+' Then Inc(SpecField);
    End;
  End;
  Close(F);
  Dec(ResponseDepth);
End;

Procedure ProcessInputToken(Const Tok : String);
Var K : LongInt; S : String;
Begin
  If Tok = '' Then Exit;
  If Tok[1] = '@' Then ProcessResponseFile(Copy(Tok, 2, 255))
  Else If (Tok[1] = '/') Or ((Tok[1] = '-') And (Length(Tok) > 1)) Then
  Begin
    { plusieurs options collees : /MAP/NOI }
    S := Tok;
    K := 2;
    While K <= Length(S) Do
    Begin
      If (S[K] = '/') And (S[K - 1] <> ':') Then
      Begin
        ParseOptionToken(Copy(S, 1, K - 1));
        Delete(S, 1, K - 1);
        K := 2;
      End
      Else Inc(K);
    End;
    { une option suivie de champs : /MAP;  /NOI,  }
    K := Pos(';', S);
    If K = 0 Then K := Pos(',', S);
    If K > 0 Then
    Begin
      ParseOptionToken(Copy(S, 1, K - 1));
      FeedSpecToken(Copy(S, K, 255));
    End
    Else ParseOptionToken(S);
  End
  Else
  Begin
    { des options collees au nom : HELLO/MAP; }
    K := Pos('/', Tok);
    {$IFNDEF OS2PC}
    If (K > 0) And (Pos('\', Tok) = 0) And (Tok[1] <> '.') And (Pos('/', Copy(Tok, K + 1, 255)) = 0) And
       (K < Length(Tok)) And (UpCase(Tok[K + 1]) In ['A'..'Z', '?']) And (Pos('.', Copy(Tok, K, 255)) = 0) Then
    {$ELSE}
    If K > 0 Then
    {$ENDIF}
    Begin
      FeedSpecToken(Copy(Tok, 1, K - 1));
      ProcessInputToken(Copy(Tok, K, 255));
    End
    Else FeedSpecToken(Tok);
  End;
End;

{ ====================================================================
  Fichier de definitions (.DEF)
  ==================================================================== }

Function DefWord(Var S : String) : String;
Var W : String; Q : Char;
Begin
  S := TrimS(S);
  W := '';
  If S = '' Then
  Begin
    DefWord := '';
    Exit;
  End;
  If (S[1] = '''') Or (S[1] = '"') Then
  Begin
    Q := S[1];
    Delete(S, 1, 1);
    While (S <> '') And (S[1] <> Q) Do
    Begin
      W := W + S[1];
      Delete(S, 1, 1);
    End;
    If S <> '' Then Delete(S, 1, 1);
  End
  Else
    While (S <> '') And (S[1] <> ' ') And (S[1] <> #9) And (S[1] <> '=') Do
    Begin
      W := W + S[1];
      Delete(S, 1, 1);
    End;
  DefWord := W;
End;

Procedure DefImport(S : String);
Var Intern, Rhs, Md, En : String; P, Od : LongInt;
Begin
  Intern := DefWord(S);
  S := TrimS(S);
  If (S <> '') And (S[1] = '=') Then
  Begin
    Delete(S, 1, 1);
    Rhs := DefWord(S);
  End
  Else
  Begin
    Rhs := Intern;
    Intern := '';
  End;
  P := Pos('.', Rhs);
  If P = 0 Then
  Begin
    Warn(4083, 'importation invalide dans ' + DefFileName + ' : ' + Rhs);
    Exit;
  End;
  Md := Copy(Rhs, 1, P - 1);
  En := Copy(Rhs, P + 1, 255);
  If ParseNum(En, Od) And (En[1] >= '0') And (En[1] <= '9') Then
  Begin
    If Intern = '' Then
    Begin
      Warn(4083, 'importation par ordinal sans nom interne : ' + Rhs);
      Exit;
    End;
    AddImp(Intern, Md, '', Od);
  End
  Else
  Begin
    If Intern = '' Then Intern := En;
    AddImp(Intern, Md, En, 0);
  End;
End;

Procedure ReadDef;
Var F : Text; Line, S, W, Sec : String; K, N : LongInt; InQ : Boolean;
Begin
  If DefFileName = '' Then Exit;
  Assign(F, DefFileName);
  Reset(F);
  If IOResult <> 0 Then Fatal(1092, 'impossible d''ouvrir le fichier de d'#130'finitions ' + DefFileName);
  DefSeen := True;
  Sec := '';
  While Not Eof(F) Do
  Begin
    ReadLn(F, Line);
    { commentaires ";" hors des chaines }
    InQ := False;
    For K := 1 To Length(Line) Do
    Begin
      If (Line[K] = '''') Or (Line[K] = '"') Then InQ := Not InQ;
      If (Line[K] = ';') And Not InQ Then
      Begin
        Line := Copy(Line, 1, K - 1);
        Break;
      End;
    End;
    S := TrimS(Line);
    If S = '' Then Continue;
    W := S;
    W := UpStr(DefWord(W));
    If W = 'NAME' Then
    Begin
      S := TrimS(Copy(TrimS(Line), 5, 255));
      DefName := '';
      While S <> '' Do
      Begin
        W := DefWord(S);
        If UpStr(W) = 'WINDOWAPI' Then AppType := 3
        Else If UpStr(W) = 'WINDOWCOMPAT' Then AppType := 2
        Else If UpStr(W) = 'NOTWINDOWCOMPAT' Then AppType := 1
        Else If W <> '' Then DefName := UpStr(W)
        Else Break;
      End;
      If DefName = '' Then DefName := ' ';
      Sec := '';
    End
    Else If W = 'LIBRARY' Then
    Begin
      DefIsLib := True;
      Fatal(1093, 'LIBRARY : LINK ne produit pas de DLL');
    End
    Else If W = 'DESCRIPTION' Then
    Begin
      S := TrimS(Copy(TrimS(Line), 12, 255));
      DefDesc := DefWord(S);
      Sec := '';
    End
    Else If W = 'EXETYPE' Then
    Begin
      S := TrimS(Copy(TrimS(Line), 8, 255));
      DefExeType := UpStr(DefWord(S));
      If (DefExeType <> 'OS2') And (DefExeType <> 'WINDOWS') And (DefExeType <> 'DOS') And
         (DefExeType <> 'NT') Then
        Warn(4084, 'EXETYPE ' + DefExeType + ' inconnu (OS2, WINDOWS, DOS ou NT)');
      Sec := '';
    End
    Else If W = 'STUB' Then
    Begin
      S := TrimS(Copy(TrimS(Line), 5, 255));
      DefStub := DefWord(S);
      Sec := '';
    End
    Else If (W = 'HEAPSIZE') Or (W = 'STACKSIZE') Then
    Begin
      S := TrimS(Copy(TrimS(Line), Length(W) + 1, 255));
      S := DefWord(S);
      If UpStr(S) = 'MAXVAL' Then N := 65520
      Else If Not ParseNum(S, N) Then
      Begin
        Warn(4083, W + ' invalide : ' + S);
        N := 0;
      End;
      If W = 'HEAPSIZE' Then HeapSize := N
      Else If (N > 0) And Not StackSet Then
      Begin
        StackSize := N;
        StackSet := True;
      End;
      Sec := '';
    End
    Else If W = 'IMPORTS' Then
    Begin
      Sec := W;
      S := TrimS(Copy(TrimS(Line), 8, 255));
      If S <> '' Then DefImport(S);
    End
    Else If W = 'EXPORTS' Then
    Begin
      Sec := W;
      If Not WarnExp Then Warn(4064, 'EXPORTS ignor'#130' : LINK ne produit pas de DLL');
      WarnExp := True;
    End
    Else If (W = 'CODE') Or (W = 'DATA') Or (W = 'SEGMENTS') Or (W = 'PROTMODE') Or
            (W = 'REALMODE') Or (W = 'OLD') Or (W = 'APPLOADER') Or (W = 'HEAPSIZE') Then
      Sec := W
    Else If Sec = 'IMPORTS' Then DefImport(S)
    Else If (Sec = 'SEGMENTS') Or (Sec = 'EXPORTS') Then
    Else Warn(4085, 'ligne ignor'#130'e dans ' + DefFileName + ' : ' + S);
  End;
  Close(F);
End;

{ ====================================================================
  Programme principal
  ==================================================================== }

Procedure Info(Const S : String);
Begin
  If InfoMode Then WriteLn('  ', S);
End;

Procedure AllocTables;
Begin
  New(Syms);
  GetMem(CSeg, 4 * (MAX_CONTRIB + 1));
  GetMem(COfs, 4 * (MAX_CONTRIB + 1));
  GetMem(CLen, 4 * (MAX_CONTRIB + 1));
  GetMem(ExtMap, 4 * (MAX_EXTMAP + 1));
  GetMem(GrpMap, 4 * (MAX_GRPMAP + 1));
  New(LNm);
  GetMem(RelLin, 4 * MAX_REL);
  GetMem(RelVal, 4 * MAX_REL);
  GetMem(RelAdd, 4 * MAX_REL);
  GetMem(RelSrc, MAX_REL);
  GetMem(RelKind, MAX_REL);
  GetMem(LinSeg, 4 * MAX_LINES);
  GetMem(LinOfs, 4 * MAX_LINES);
  GetMem(LinNum, 4 * MAX_LINES);
  GetMem(LMStart, 4 * (MAX_LMOD + 1));
  GetMem(LMEnd, 4 * (MAX_LMOD + 1));
  GetMem(LMLib, 4 * (MAX_LMOD + 1));
  GetMem(LMDone, 4 * (MAX_LMOD + 1));
  New(LPubKey);
  GetMem(LPubMod, 4 * (MAX_LPUB + 1));
  GetMem(LPubNext, 4 * (MAX_LPUB + 1));
  GetMem(Rec, 70000);
  GetMem(INameTab, 65536);
  If (Syms = Nil) Or (CSeg = Nil) Or (COfs = Nil) Or (CLen = Nil) Or (ExtMap = Nil) Or
     (GrpMap = Nil) Or (LNm = Nil) Or (RelLin = Nil) Or (RelVal = Nil) Or (RelAdd = Nil) Or
     (RelSrc = Nil) Or (RelKind = Nil) Or (LinSeg = Nil) Or (LinOfs = Nil) Or (LinNum = Nil) Or
     (LMStart = Nil) Or (LMEnd = Nil) Or (LMLib = Nil) Or (LMDone = Nil) Or (LPubKey = Nil) Or
     (LPubMod = Nil) Or (LPubNext = Nil) Or (Rec = Nil) Or (INameTab = Nil) Then NoMem;
End;

Procedure InitVars;
Var K : LongInt;
Begin
  GSegCnt := 0; GrpCnt := 0; SymCnt := 0; ImpCnt := 0; AliasCnt := 0; ModCnt := 0;
  ContribCnt := 0; ExtMapCnt := 0; GrpMapCnt := 0; LnCount := 0; RelCnt := 0; LineCnt := 0;
  UnitCnt := 0; LMCnt := 0; LPubCnt := 0;
  For K := 0 To HASH_N - 1 Do
  Begin
    SymHead[K] := 0;
    LPubHead[K] := 0;
  End;
  For K := 0 To MAX_PG - 1 Do ImgPg[K] := Nil;
  Fmt := FMT_NONE; FmtOpt := FMT_NONE;
  InOpen := False;
  HasEntry := False;
  EntryName := '';
  ImageBase := $400000; BaseSet := False;
  StackSize := 0; StackSet := False; HeapSize := 0;
  SubSystem := 0; AppType := 0;
  MaxAllocParagraphs := $FFFF;
  MaxSegmentsOption := MAX_UNIT;
  OverlayInterruptValue := $3F;
  ObjCnt := 0; LibCnt := 0; CmdLibCnt := 0;
  ExeFileName := ''; MapFileName := ''; DefFileName := '';
  ExeNamed := False;
  MapRequested := False; PublicsMapRequested := False; LineNumbersRequested := False;
  NoDefaultLibrarySearch := False; NoGroupAssociation := False; NoIgnoreCase := False;
  DosSegOrdering := False; DsAllocateTop := False; ExePackRequested := False;
  HighLoadRequested := False; PauseRequested := False; OverlayInterruptSet := False;
  NoLogo := False; InfoMode := False; AutoApi := False;
  TraceLibRequested := False; TraceLibSymbolsRequested := False;
  TraceLibNameFilter := ''; TraceSymNameFilter := '';
  SpecField := 0; SpecTerminated := False; SpecCurrentItem := ''; ResponseDepth := 0;
  DefSeen := False; DefName := ''; DefExeType := ''; DefDesc := ''; DefStub := ''; DefIsLib := False;
  ErrCount := 0; WarnCount := 0;
  LibModulesScanned := 0; LibModulesLoaded := 0; LibPasses := 0;
  WarnLIFix := False; WarnComdat := False; WarnExp := False; WarnFlat16 := False; WarnOvf := False;
  StackSeg := 0; StackUnit := 0; ThunkSeg := 0; SlotSeg := 0;
  TextSect := 0; DataSect := 0; IdataSect := 0; NDll := 0;
  AutoUnit := 0; AddrBias := 0;
End;

Procedure Banner;
Begin
  If NoLogo Then Exit;
  WriteLn('LINK ', LINK_VER, ' - '#130'diteur de liens OMF d''OS2-Zero (MS-DOS, OS/2, Windows)');
  WriteLn('Port'#130' de LINK de DEV-COOLS - www.gladir.com/os2-0');
  WriteLn;
End;

Function OutSize : LongInt;
Var F : File; N : LongInt;
Begin
  OutSize := 0;
  Assign(F, ExeFileName);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    N := FileSize(F);
    Close(F);
    OutSize := N;
  End;
End;

Var
  M, K, NObjMods : LongInt;
  Ext : String;

BEGIN
  InitVars;
  AllocTables;
  If ParamCount = 0 Then
  Begin
    Banner;
    ShowLinkHelp;
    Halt(0);
  End;
  { banniere avant les messages (sauf /NOLOGO) }
  For K := 1 To ParamCount Do
  Begin
    Ext := UpStr(ParamStr(K));
    If (Pos('/NOL', Ext) > 0) Or (Pos('-NOL', Ext) > 0) Then NoLogo := True;
  End;
  Banner;
  NoLogo := True;
  For K := 1 To ParamCount Do
  Begin
    ProcessInputToken(ParamStr(K));
    If SpecTerminated Then Break;
  End;
  FlushSpecItem;
  If ObjCnt = 0 Then Fatal(1020, 'aucun fichier objet indiqu'#130' (LINK /? pour l''aide)');
  If OverlayInterruptSet Or ExePackRequested Then
    Info('/OVERLAYINTERRUPT et /EXEPACK sont accept'#130's sans effet');
  ReadDef;
  { passe 1 : fichiers objets }
  For K := 1 To ObjCnt Do
  Begin
    Info('Objet ' + ObjList[K]);
    ScanObj(ObjList[K]);
  End;
  NObjMods := ModCnt;
  For M := 1 To NObjMods Do Pass1(M);
  { bibliotheques }
  If LibCnt > 0 Then Info('Recherche dans les biblioth'#138'ques');
  ResolveLibs;
  If TraceLibRequested Or InfoMode Then
    WriteLn('LINK : ', LibModulesScanned, ' module(s) de biblioth'#138'que examin'#130's, ',
            LibModulesLoaded, ' ajout'#130's');
  { format }
  DecideFormat;
  If Not ExeNamed Then ExeFileName := ChangeExt(ObjList[1], '');
  If Not HasExt(ExeFileName) Then
  Begin
    If Fmt = FMT_COM Then Ext := '.COM' Else Ext := '.EXE';
    ExeFileName := ExeFileName + Ext;
  End;
  If MapRequested And (MapFileName = '') Then MapFileName := ChangeExt(ExeFileName, '.MAP');
  Info('Format : ' + FmtName(Fmt));
  If Fmt = FMT_PE Then AddrBias := ImageBase;
  { resolution }
  ResolveImports;
  AllocCommons;
  If Not CheckUnresolved Then
  Begin
    WriteLN('LINK : aucun ex'#130'cutable '#130'crit');
    Halt(2);
  End;
  { disposition }
  Case Fmt Of
    FMT_DOS, FMT_COM : LayoutDos;
    FMT_NE : LayoutNe;
    FMT_LX :
      Begin
        MakeLxSlots;
        LayoutLx;
        If SlotSeg > 0 Then
          For K := 1 To ImpCnt Do
            If Imps[K]^.Slot > 0 Then Imps[K]^.SlotLin := GSeg[SlotSeg]^.Lin + 4 * (Imps[K]^.Slot - 1);
      End;
    FMT_PE :
      Begin
        LayoutPe;
        BuildIdata;
      End;
  End;
  If UnitCnt > MaxSegmentsOption Then
    Err(1051, 'trop de segments (' + IStr(UnitCnt) + ', /SEGMENTS:' + IStr(MaxSegmentsOption) + ')');
  { passe 2 }
  For M := 1 To ModCnt Do
  Begin
    Info('Passe 2 : ' + ModName(M));
    Pass2(M);
  End;
  If (Fmt = FMT_LX) And (SlotSeg > 0) Then
    For K := 1 To ImpCnt Do
      If Imps[K]^.Slot > 0 Then AddRel(Imps[K]^.SlotLin, 7, RK_IMP, K, 0);
  ComputeEntry;
  If ErrCount > 0 Then
  Begin
    WriteLn('LINK : ', ErrCount, ' erreur(s) : aucun ex'#130'cutable '#130'crit');
    WriteMap;
    Halt(2);
  End;
  Case Fmt Of
    FMT_DOS : WriteMz;
    FMT_COM : WriteCom;
    FMT_NE  : WriteNe;
    FMT_LX  : WriteLx;
    FMT_PE  : WritePe;
  End;
  WriteMap;
  If ErrCount > 0 Then
  Begin
    WriteLn('LINK : ', ErrCount, ' erreur(s)');
    Halt(2);
  End;
  WriteLn(ExeFileName, ' : ', FmtName(Fmt), ', ', OutSize, ' octets');
  If PauseRequested Then
  Begin
    Write('Pause (/PAUSE) : appuyez sur Entr'#130'e...');
    ReadLn;
  End;
  Halt(0);
END.
