{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: QBASIC - environnement QBasic d'OS2-Zero : editeur plein
                ecran, interpreteur BASIC structure (SUB, FUNCTION, DO,
                SELECT CASE, IF en bloc) dans une fenetre de PM, ou en
                mode texte dans une session OS/2 plein ecran.
}

(* Compilation : OS2PC QBASIC.PAS QBASIC.EXE

  Syntaxe (comme la commande QBASIC d'OS/2) :

    QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN][unite:][chemin]fichier]

    /B        affichage en noir et blanc
    /EDITOR   editeur de texte seul (titre "Editeur OS2-Zero" ; les menus
              Execution et Debogage sont absents)
    /G        mise a jour rapide de l'ecran CGA : acceptee, sans effet
              (l'ecran est une image en memoire montree par GpiDrawBits)
    /H        nombre de lignes maximal : 50 lignes de 8 points pour l'EDI
              (la police 8 x 16 du VGA est lue une ligne sur deux)
    /MBF      MKS$, MKD$, CVS et CVD agissent comme MKSMBF$, MKDMBF$,
              CVSMBF et CVDMBF (format binaire Microsoft des anciens BASIC)
    /NOHI     8 couleurs seulement (pas de couleurs intenses dans l'EDI)
    /RUN      executer le fichier tout de suite, puis revenir a l'EDI
    fichier   ouvert dans l'editeur (sans /RUN)
    /PM       toujours la fenetre de Presentation Manager (voir plus bas)

  Plein ecran : tape a l'invite d'une session OS/2 plein ecran, QBASIC
  reste dans cette session en mode texte, comme le QBasic du DOS
  (FsDetect : la session qui le lance est au premier plan et n'est pas
  celle de PM, KrnSesCtl 1, 9 et 10 ; WinInitialize n'est alors pas
  appele). L'EDI est ecrit dans l'ecran texte par VioWrtCellStr (lignes
  changees seulement, FsIdeFlush), avec le curseur materiel ; le clavier
  est lu par KbdCharIn (FsPoll : Alt seul -> 511, Alt+lettre -> code
  etendu, Ctrl+Pause par KrnKbdCtl 11) et la souris par MOUCALLS.
  L'ecran du programme est l'ecran texte de la session ; SCREEN 12
  passe en VGA 12h (plans ecrits par FsFlush), SCREEN 13 en mode 13h
  (FsFlush13) ; SHELL lance CMD.EXE dans la meme session (FsShell).
  Lance du bureau ou d'une fenetre OS/2, QBASIC ouvre sa fenetre de PM.

  Origine : l'interpreteur est celui de GWBASIC.PAS (depot GWBASIC-0,
  porte sur PM dans APPS/GWBASIC.PAS : expressions, types %, !, #, $,
  tableaux, fichiers, graphisme SCREEN 1, 2, 7, 8, 9, son SOUND et PLAY,
  PRINT USING, evenements ON KEY/TIMER, ON ERROR). L'idee d'un EDI en
  texte plein ecran (barre de menus, fenetre d'edition, touches de
  fonction) vient de TB.PAS du depot TURBOBASIC-0. Tout est dans ce
  fichier ; la couche Presentation Manager (image en memoire 640 x 400
  ou 640 x 480 montree par GpiDrawBits, clavier traduit en codes du BIOS,
  son par MDM.DLL) est celle de GWBASIC.PAS.

  L'EDI (dessine en texte 80 x 25 dans la fenetre, sans menus de PM) :

    - barre de menus : Fichier, Edition, Affichage, Recherche, Execution,
      Debogage, Options, Aide ; Alt seul, F10 ou Alt+lettre ouvre un
      menu (la fenetre de PM recoit F10 par une sous-classe du cadre), fleches
      et Entree (ou la lettre en surbrillance) choisissent, Echap ferme ;
      un clic de souris sur un titre ouvre aussi le menu ;
    - fenetre d'edition bleue (titre : nom du fichier ou "Sans titre") :
      fleches, Debut, Fin, Pg.Prec, Pg.Suiv, Ctrl+Debut/Fin, Inser
      (insertion/refrappe), Suppr, Retour arriere, Entree (retrait
      conserve), Tab ; selection par Maj+fleches ; Couper (Maj+Suppr),
      Copier (Ctrl+Inser), Coller (Maj+Inser), Ctrl+Y supprime la ligne ;
      quand le curseur quitte une ligne modifiee, les mots-clefs sont mis
      en MAJUSCULES comme dans QBasic ;
    - fenetre Immediate en bas (F6 passe d'une fenetre a l'autre) : une
      ligne y est executee en mode direct avec les variables du
      programme (PRINT X, A = 5, CLS...) ;
    - ligne d'etat : rappel des touches et ligne:colonne du curseur ;
    - Fichier : Nouveau, Ouvrir..., Enregistrer, Enregistrer sous...,
      Imprimer (texte ajoute au fichier QBASIC.PRN), Quitter (demande
      d'enregistrer un programme modifie) ;
    - Recherche : Rechercher... (Ctrl+F), Rechercher le suivant (F3),
      Modifier... (remplacement, avec confirmation de chaque occurrence
      ou tout), Aller a la ligne... (Ctrl+G) ;
    - Affichage : SUBs... (F2 : liste des SUB et FUNCTION, Entree y
      place le curseur), Ecran de sortie (F4) ;
    - Execution : Demarrer (Maj+F5), Redemarrer, Continuer (F5) ;
      Ctrl+Pause ou Ctrl+C arrete le programme ; a la fin, "Appuyez sur
      une touche pour continuer" puis retour a l'EDI ; une erreur est
      montree dans une boite et le curseur est mis sur la ligne fautive ;
    - Debogage : Pas a pas (F8, entre dans les SUB), Pas principal
      (Maj+F8, une SUB est executee d'un coup), Suivre l'execution (numero de ligne
      affiche a chaque ligne executee, comme TRON), Point d'arret (F9,
      ligne en rouge), Effacer tous les points d'arret ; la prochaine
      instruction a executer est en surbrillance ;
    - Options : Noir et blanc, Mots-clefs en majuscules, Coloration
      syntaxique (amelioration de Zero QBasic, cochee au depart : voir
      SynColor) ;
    - Aide : Index des mots-clefs (resume en francais ; F1 donne l'aide
      du mot sous le curseur), Utilisation de l'editeur, A propos.

  Le langage : tout le GW-BASIC de GWBASIC.PAS (programmes numerotes
  compris : les numeros deviennent des etiquettes), plus le QBasic :

    - lignes sans numeros ; etiquettes "nom:" ou numeros en debut de
      ligne pour GOTO, GOSUB, RETURN, RESTORE, RESUME, ON ... GOTO ;
    - IF ... THEN / ELSEIF ... THEN / ELSE / END IF sur plusieurs lignes
      (IF sur une ligne comme avant) ;
    - DO [WHILE | UNTIL cond] ... LOOP [WHILE | UNTIL cond] ;
    - EXIT DO, EXIT FOR, EXIT SUB, EXIT FUNCTION ;
    - SELECT CASE expr / CASE valeur, a TO b, IS < x (listes separees
      par des virgules) / CASE ELSE / END SELECT ;
    - SUB nom (params) [STATIC] ... END SUB, FUNCTION nom (params)
      [STATIC] ... END FUNCTION : parametres passes par reference
      (variable ou element de tableau de l'appelant ; tableau entier
      par "a()") ou par valeur (expression, ou variable entre
      parentheses), variables locales a chaque appel (recursion),
      CALL nom(args) ou nom args, valeur d'une FUNCTION rendue par
      l'affectation "nom = valeur" ; DECLARE est accepte ;
    - DIM SHARED, SHARED et STATIC dans une procedure ; CONST ;
    - DIM x AS INTEGER | LONG | SINGLE | DOUBLE | STRING [* n],
      DIM t(1 TO 10, -5 TO 5), REDIM, LBOUND, UBOUND ;
    - TYPE ... END TYPE : DIM p AS Point donne les variables P.X, P.Y ;
      un tableau d'enregistrements t(i).x est range en tableaux
      paralleles (un par champ) ;
    - UCASE$, LCASE$, CLNG, MKSMBF$, MKDMBF$, CVSMBF, CVDMBF, MKL$,
      CVL, SLEEP (sans argument : attendre une touche), RANDOMIZE TIMER ;
    - SCREEN 12 (640 x 480, 16 couleurs, 30 lignes de texte) et
      SCREEN 13 (320 x 200, 256 couleurs, palette par defaut du VGA ;
      PALETTE attribut, rouge + 256 * vert + 65536 * bleu) ;
    - messages d'erreur en francais.

  Les SUB sont appelees sans quitter la boucle d'execution (une trame
  garde le retour) : on peut s'arreter et continuer a l'interieur. Une
  FUNCTION est evaluee au milieu d'une expression : son corps est
  execute par une boucle imbriquee (pas a pas et points d'arret n'y
  agissent pas ; Ctrl+Pause est pris au retour). Les variables locales
  sont des variables dont le nom commence par le numero de la trame
  (#1, #2... ; 100 + numero de la procedure pour une procedure STATIC)
  et sont liberees au retour.

  Lance sans fichier, QBASIC se place dans C:\QBASIC (exemples). *)

{$R-,B-,V-,S-,I-}
{$M 2097152}      { pile de 2 Mo : FUNCTION recursives (boucle imbriquee) }

Program QBASIC;

Uses DOS;

Const
 Version='1.0';
 MaxLine=4000;
 MaxFile=15;
 { QBasic : trames d'appel, alias des parametres, declarations AS,
   procedures, etiquettes, boucles DO, SELECT CASE }
 MaxFrame=60;
 MaxAlias=240;
 MaxDecl=600;
 MaxProc=100;
 MaxLabel=1500;
 MaxDo=48;
 MaxSel=32;
 MaxQParm=16;
 MaxShared=200;
 MaxTypes=32;
 MaxFields=160;
 MaxDim=8;
 MaxSS=200;
 MaxFor=32;
 MaxGosub=100;
 MaxWhile=32;
 MaxParm=8;
 MaxNum=1.701411834604692E+38;
 NK=215;

  { Table des mots reserves : les index 1 a 116 correspondent aux jetons
    $81 a $F4 du GW-BASIC, 128 a 164 aux jetons $FF81 a $FFA5,
    165 a 204 aux jetons $FE81 a $FEA8 et 205 a 215 aux jetons $FD81 a $FD8B. }
 KW:Array[1..NK]of String[9]=(
  'END','FOR','NEXT','DATA','INPUT','DIM','READ','LET','GOTO','RUN',
  'IF','RESTORE','GOSUB','RETURN','REM','STOP','PRINT','CLEAR','LIST','NEW',
  'ON','WAIT','DEF','POKE','CONT','','','OUT','LPRINT','LLIST',
  '','WIDTH','ELSE','TRON','TROFF','SWAP','ERASE','EDIT','ERROR','RESUME',
  'DELETE','AUTO','RENUM','DEFSTR','DEFINT','DEFSNG','DEFDBL','LINE','WHILE','WEND',
  'CALL','','','','WRITE','OPTION','RANDOMIZE','OPEN','CLOSE','LOAD',
  'MERGE','SAVE','COLOR','CLS','MOTOR','BSAVE','BLOAD','SOUND','BEEP','PSET',
  'PRESET','SCREEN','KEY','LOCATE','','TO','THEN','TAB(','STEP','USR',
  'FN','SPC(','NOT','ERL','ERR','STRING$','USING','INSTR','','VARPTR',
  'CSRLIN','POINT','OFF','INKEY$','','','','','','',
  '','','','','','','','','','AND',
  'OR','XOR','EQV','IMP','MOD','','HELP','SLEEP','CAT','CLR',
  'LTRIM$','RTRIM$','TRIM$','','','','','LEFT$','RIGHT$','MID$',
  'SGN','INT','ABS','SQR','RND','SIN','LOG','EXP','COS','TAN',
  'ATN','FRE','INP','POS','LEN','STR$','VAL','ASC','CHR$','PEEK',
  'SPACE$','OCT$','HEX$','LPOS','CINT','CSNG','CDBL','FIX','PEN','STICK',
  'STRIG','EOF','LOC','LOF','FILES','FIELD','SYSTEM','NAME','LSET','RSET',
  'KILL','PUT','GET','RESET','COMMON','CHAIN','DATE$','TIME$','PAINT','COM',
  'CIRCLE','DRAW','PLAY','TIMER','ERDEV','IOCTL','CHDIR','MKDIR','RMDIR','SHELL',
  'ENVIRON','VIEW','WINDOW','PMAP','PALETTE','LCOPY','CALLS','','','',
  'PCOPY','','LOCK','UNLOCK','CVI','CVS','CVD','MKI$','MKS$','MKD$',
  '','','','','EXTERR');

 kEND=1;kFOR=2;kNEXT=3;kDATA=4;kINPUT=5;kDIM=6;kREAD=7;kLET=8;kGOTO=9;kRUN=10;
 kIF=11;kRESTORE=12;kGOSUB=13;kRETURN=14;kREM=15;kSTOP=16;kPRINT=17;kCLEAR=18;
 kLIST=19;kNEW=20;kON=21;kWAIT=22;kDEF=23;kPOKE=24;kCONT=25;kOUT=28;kLPRINT=29;
 kLLIST=30;kWIDTH=32;kELSE=33;kTRON=34;kTROFF=35;kSWAP=36;kERASE=37;kEDIT=38;
 kERROR=39;kRESUME=40;kDELETE=41;kAUTO=42;kRENUM=43;kDEFSTR=44;kDEFDBL=47;
 kLINE=48;kWHILE=49;kWEND=50;kWRITE=55;kOPTION=56;kRANDOMIZE=57;kOPEN=58;
 kCLOSE=59;kLOAD=60;kMERGE=61;kSAVE=62;kCOLOR=63;kCLS=64;kMOTOR=65;kBSAVE=66;
 kSOUND=68;kBEEP=69;kPSET=70;kPRESET=71;kSCREEN=72;kKEY=73;kLOCATE=74;kTO=76;
 kTHEN=77;kTAB=78;kSTEP=79;kUSR=80;kFN=81;kSPC=82;kNOT=83;kERL=84;kERR=85;
 kSTRING=86;kUSING=87;kINSTR=88;kVARPTR=90;kCSRLIN=91;kPOINT=92;kOFF=93;
 kINKEY=94;kAND=110;kOR=111;kXOR=112;kEQV=113;kIMP=114;kMOD=115;kHELP=117;
 kSLEEP=118;kLEFT=128;kRIGHT=129;kMID=130;kRND=135;kFRE=142;kLEN=145;kVAL=147;
 kHEX=153;kCVI=205;kMKI=208;kFILES=165;kSYSTEM=167;kNAME=168;kKILL=171;
 kRESET=174;kCOMMON=175;kCHAIN=176;kDATE=177;kTIME=178;kPAINT=179;kCIRCLE=181;
 kDRAW=182;kPLAY=183;kTIMER=184;kIOCTL=186;kCHDIR=187;kMKDIR=188;kRMDIR=189;
 kSHELL=190;kENVIRON=191;kERDEV=185;kCAT=119;kCLR=120;kCALL=51;kBLOAD=67;
 kCOM=180;kPEN=159;kSTRIG=161;kFIELD=166;kLSET=169;kRSET=170;kPUT=172;kGET=173;
 kVIEW=192;kWINDOW=193;kPMAP=194;kPALETTE=195;kLCOPY=196;kCALLS=197;kPCOPY=201;
 kLOCK=203;kUNLOCK=204;kLTRIM=121;kTRIM=123;kEXTERR=215;

  { Messages d'erreur (numeros identiques a ceux du GW-BASIC) }
 ErrMsg:Array[1..76]of String[38]=(
  'NEXT sans FOR','Erreur de syntaxe','RETURN sans GOSUB','Plus de DATA',
  'Appel de fonction ill'#130'gal','D'#130'passement de capacit'#130,'M'#130'moire insuffisante',
  #144'tiquette non d'#130'finie','Indice hors limites','D'#130'finition en double',
  'Division par z'#130'ro','Ill'#130'gal en mode direct','Types incompatibles',
  'Plus d''espace pour les cha'#140'nes','Cha'#140'ne trop longue',
  'Formule de cha'#140'ne trop complexe','Impossible de continuer',
  'Fonction utilisateur non d'#130'finie','Pas de RESUME','RESUME sans erreur','',
  'Op'#130'rande manquant','D'#130'bordement du tampon de ligne',
  'D'#130'lai du p'#130'riph'#130'rique d'#130'pass'#130,'D'#130'faillance du p'#130'riph'#130'rique','FOR sans NEXT',
  'Plus de papier','','WHILE sans WEND','WEND sans WHILE',
  '','',#144'tiquette en double','Bloc IF sans END IF',
  'SUB ou FUNCTION non d'#130'finie','DO sans LOOP',
  'Nombre d''arguments incorrect','Tableau non d'#130'fini','LOOP sans DO',
  'Variable requise','SELECT CASE sans END SELECT','CASE sans SELECT CASE',
  'EXIT hors de son bloc','Trop d''appels imbriqu'#130's',
  'Param'#138'tre de type incorrect','END SUB ou END FUNCTION sans appel',
  'Type non d'#130'fini','ELSE ou END IF sans IF','',
  'D'#130'bordement de FIELD','Erreur interne','Mauvais num'#130'ro de fichier',
  'Fichier introuvable','Mauvais mode de fichier','Fichier d'#130'j'#133' ouvert','',
  'Erreur d''E/S du p'#130'riph'#130'rique','Le fichier existe d'#130'j'#133,'','','Disque plein',
  'Lecture au-del'#133' de la fin','Mauvais num'#130'ro d''enregistrement',
  'Mauvais nom de fichier','','Instruction directe dans le fichier',
  'Trop de fichiers','P'#130'riph'#130'rique non disponible',
  'D'#130'bordement du tampon de communication','Permission refus'#130'e',
  'Disque pas pr'#136't','Erreur de support du disque','Fonction avanc'#130'e',
  'Renommage entre disques','Erreur d''acc'#138's chemin/fichier',
  'Chemin introuvable');

 { Messages (constantes typees : rangees dans le segment de donnees) }
 MsgSeed:String[48]='Germe du g'#130'n'#130'rateur al'#130'atoire (-32768 '#133' 32767)? ';
 MsgClone:String[46]=' - Clone Pascal de corail, MS-DOS-0, GWBASIC-0';
 MsgRedo:String[28]='?Recommencez depuis le d'#130'but';
 MsgAuthor:String[25]=#144'crit par Sylvain Maltais';
 MsgUnprint:String[21]='Erreur non imprimable';
 MsgDigits:String[16]='0123456789ABCDEF';
 MsgFree:String[14]=' octets libres';
 MsgAtLine:String[12]=' '#133' la ligne ';
 MsgBreak:String[10]='Interrompu';

  { Raccourcis Alt+lettre (code de balayage 16 a 50) vers un mot reserve }
 AltKey:Array[16..50]of Byte=(
  0,kWIDTH,kELSE,kRUN,kTHEN,0,kUSING,kINPUT,kOPEN,kPRINT,0,0,0,0,
  kAUTO,kSCREEN,kDELETE,kFOR,kGOTO,kHEX,0,kKEY,kLOCATE,0,0,0,0,0,0,
  kXOR,kCOLOR,kVAL,kBSAVE,kNEXT,kMOTOR);

Type
 StrPointer=^String;
 PStrPtr=^StrPointer;
 TStrArr=Array[0..63]of StrPointer;
 PStrArr=^TStrArr;
 PInt=^Integer;
 PSng=^Single;
 PDbl=^Double;
 TByteArr=Array[0..65519]of Byte;
 PByteArr=^TByteArr;
 TKey=String[41];
 PLine=^TLine;
 TLine=Record
  Num:Word;
  Text:String;
 End;
 PVar=^TVar;
 TVar=Record
  Next:PVar;
  Value:Double;
  Name:TKey;
 End;
 PArr=^TArr;
 TArr=Record
  Next:PArr;
  Data:PByteArr;
  Size:Word;
  NDim:Byte;
  Dim:Array[1..MaxDim]of Integer;
  Lo:Array[1..MaxDim]of Integer;   { QBasic : bornes inferieures (DIM a(1 TO 10)) }
  Name:TKey;
 End;
 PFn=^TFn;
 TFn=Record
  Next:PFn;
  LinePtr,Pos:Integer;
  Name:TKey;
 End;
 TRef=Record
  T:Char;
  P:Pointer;
 End;
 ForRec=Record
  P:Pointer;
  T:Char;
  Lim,Stp:Double;
  LP,Pos:Integer;
 End;
 GosubRec=Record
  LP,Pos,FSP,WSP:Integer;
  Jmp:Boolean;
  Ev:Byte;
 End;
 PField=^TField;
 TField=Record
  Next:PField;
  F:Byte;
  Ofs,Len:Word;
  P:PStrPtr;
 End;
 
  TVMem=Array[0..65535]of Byte;
 
 WhileRec=Record
  LP,Pos:Integer;
 End;

 { QBasic : procedures SUB et FUNCTION (relevees avant l'execution) }
 TProc=Record
  Name:String[40];                     { nom sans suffixe }
  Sfx:Char;                            { suffixe du nom (' ' : DEFtype) }
  IsFunc,IsStatic:Boolean;
  Line:Integer;                        { ligne de l'en-tete }
  LEnd:Integer;                        { ligne de END SUB ou END FUNCTION }
  NP:Byte;
  PN:Array[1..MaxQParm]of String[40];  { parametres }
  PT:Array[1..MaxQParm]of Char;        { %, !, #, $, & ou ' ' (DEFtype) }
  PAs,PIsArr:Array[1..MaxQParm]of Boolean;
 End;
 { trame d'un appel de SUB ou de FUNCTION }
 TFrame=Record
  Proc:Integer;
  Pfx:String[2];                       { prefixe des variables locales }
  RetLP,RetPos:Integer;                { retour d'un SUB }
  FSP,WSP,DSP,SlP,GSP,ATop,DTop,STop:Integer;
  IsFunc:Boolean;
 End;
 DoRec=Record
  LP,Pos:Integer;
 End;
 SelRec=Record
  T:Char;
  N:Double;
  S:String;
 End;

Var
 PA:Array[1..MaxLine]of PLine;
 NumberLine:Integer;
 CurrLine,DirectLine,EditBuf:String;
 CurrPos,CurrLinePtr,StmtPtr,StmtPos:Integer;
 ErrCode,ErrNum,ForceLine:Integer;
 ErrLin,OnErrLine:Word;
 InHandler:Boolean;
 ResPtr,ResPos:Integer;
 Jumped,StopExec,Terminated,Tron,KeyFunction,BreakFlag:Boolean;
 ContOk,ContJump:Boolean;
 ContPtr,ContPos:Integer;
 VT:Char;
 VN:Double;
 VS:String;
 SS:Array[1..MaxSS]of String;
 SSP:Integer;
 VarList:PVar;
 ArrList:PArr;
 FnList:PFn;
 DefT:Array['A'..'Z']of Char;
 OptBase,FnDepth,EvDepth:Integer;
 ForStk:Array[1..MaxFor]of ForRec;
 GosubStk:Array[1..MaxGosub]of GosubRec;
 WhileStk:Array[1..MaxWhile]of WhileRec;
 ForSP,GosubSP,WhileSP:Integer;
 DataPtr,DataPos,DataLine:Integer;
 DataIn:Boolean;
 RndX:LongInt;
 OutF,LPCol:Integer;
 FT:Array[1..MaxFile]of Text;
 FMode:Array[1..MaxFile]of Char;
 FCol,FLook:Array[1..MaxFile]of Integer;
 KeyBuf:String[20];
 FileName:String;
 FunctionKeyList:Array[1..10]of String[15];
 AutoLines,IncrAuto:Word;
 IsAuto,IsEdit,ShowOk:Boolean;
 InGraph:Boolean;
 GMode,GW,GH,GLX,GLY,GCol,GRow,GFore:Integer;
 ScrW:Integer;
 DefSeg:Word;
 PollCnt:Byte;
 POct,PLen,PTempo,PStyle:Integer;
 FR:Array[1..MaxFile]of File;
 FBuf:Array[1..MaxFile]of PByteArr;
 FLen:Array[1..MaxFile]of Word;
 FRec,FCnt:Array[1..MaxFile]of LongInt;
 FREof:Array[1..MaxFile]of Boolean;
 FNm:Array[1..MaxFile]of StrPointer;
 FieldList:PField;
 EvLine:Array[1..29]of Word;
 EvSt:Array[1..29]of Byte;
 EvPend:Array[1..29]of Boolean;
 TimerInt,TimerRef:Double;
 ViewOn,WinOn,WinScr:Boolean;
 VX1,VY1,VX2,VY2,VOX,VOY,VTop,VBot:Integer;
 WX1,WY1,WX2,WY2:Double;
 CommonStr:String;
 EnvList:PStrArr;
 EnvCnt:Integer;
 UsrAddr:Array[0..9]of Word;
 UsrDef:Word;
 VPKey:Array[0..15]of Word;
 VPRef:Array[0..15]of TRef;
 VPN:Byte;
 
  VMem:^TVMem;
 { QBasic }
 Procs:Array[1..MaxProc]of TProc;
 NProc:Integer;
 Frames:Array[1..MaxFrame]of TFrame;
 FrDepth:Integer;
 AlKey:Array[1..MaxAlias]of TKey;     { parametres passes par reference }
 AlP:Array[1..MaxAlias]of Pointer;
 AlArr:Array[1..MaxAlias]of Boolean;
 AlFr:Array[1..MaxAlias]of Byte;
 AlTop:Integer;
 DcName:Array[1..MaxDecl]of String[40];  { declarations AS (DIM, CONST, parametres) }
 DcT:Array[1..MaxDecl]of Char;
 DcFr:Array[1..MaxDecl]of Byte;
 DcTy:Array[1..MaxDecl]of Byte;
 DcTop:Integer;
 ShName:Array[1..MaxShared]of String[40]; { SHARED, STATIC, DIM SHARED, CONST }
 ShFr,ShKind:Array[1..MaxShared]of Byte;
 ShTop:Integer;
 LbName:Array[1..MaxLabel]of String[40];  { etiquettes et numeros de ligne }
 LbLine:Array[1..MaxLabel]of Integer;
 NLabel:Integer;
 LnNum:Array[1..MaxLine]of Word;         { dernier numero de ligne (ERL) }
 TyName:Array[1..MaxTypes]of String[40]; { TYPE ... END TYPE }
 TyF1,TyFN:Array[1..MaxTypes]of Integer;
 NType:Integer;
 FdName:Array[1..MaxFields]of String[40];
 FdT:Array[1..MaxFields]of Char;
 NField:Integer;
 DoStk:Array[1..MaxDo]of DoRec;
 DoSP:Integer;
 SelStk:Array[1..MaxSel]of SelRec;
 SelSP:Integer;
 FnRetT:Char;
 FnRetN:Double;
 FnRetS:String;
 LastArr:PArr;
 MbfMode,IdeRun,RunOnly,EditorOnly:Boolean;
 Bp:Array[1..MaxLine]of Boolean;         { points d'arret (F9) }
 StepMode,StepDepth:Integer;             { pas a pas : 1 F8, 2 F10 }
 SkipBp:Boolean;
 LastErr,LastErrLine:Integer;
 OutTouched:Boolean;
 GRows:Integer;                          { lignes de texte de l'ecran graphique (25 ou 30) }
 BrkHit:Boolean;                         { arret (Ctrl+Pause, STOP, pas a pas) : on peut continuer }
 AltSolo:Boolean;                        { Alt enfoncee seule (ouvre la barre de menus) }

{ ====================================================================== }
{ OS2-Zero : PRESENTATION MANAGER, ECRAN TEXTE, CRT ET GRAPH EMULES       }
{ ====================================================================== }
{ La version DOS ecrit avec l'unite Crt (ecran texte de 80 x 25) et      }
{ dessine avec l'unite Graph (VGA). Ici, tout est dessine dans une image }
{ en memoire de 640 x 400 points (un octet par point, 16 couleurs de la  }
{ palette de l'EGA) montree dans la zone client d'une fenetre de PM par  }
{ GpiDrawBits (seule la zone modifiee est recopiee) :                     }
{  - ecran texte : 25 lignes de 80 (ou 40) cellules de 8 (ou 16) x 16    }
{    points, police 8 x 16 du VGA (VioGetFont) ; Window, GotoXY, WhereX,  }
{    ClrScr, ClrEol, TextColor, TextBackground, defilement de la fenetre  }
{    de texte, curseur clignotant pendant l'attente d'une touche ;        }
{  - SCREEN 1, 2, 7, 8 et 9 : les routines de Graph employees (Line, Bar, }
{    Rectangle, Ellipse, GetPixel, SetViewPort, ClearDevice, palettes)    }
{    dessinent dans la meme image (GetMaxX = 639, GetMaxY = 399 : les     }
{    modes de 200 lignes sont doubles exactement) ;                       }
{  - clavier : WM_CHAR traduit en codes du BIOS (#0 + code de balayage    }
{    pour F1 a F10, fleches, Alt + lettre...), Ctrl+Pause = Ctrl+C ;      }
{  - le travail n'est pas preempte par PM : la file de messages est       }
{    videe (et la main rendue au bureau) toutes les 40 ms pendant         }
{    l'execution d'un programme BASIC ;                                   }
{  - SOUND, BEEP et PLAY : onde carree jouee par MDM.DLL (DosBeep si     }
{    aucune carte son) ;                                                  }
{  - menus d'OS/2 : les commandes (RUN, LIST, LOAD, SAVE...) sont tapees }
{    a l'invite Ok comme au clavier ; boites de fichiers et messages de   }
{    PM.                                                                  }

Const
 WM_CONTROL=$0030; WM_COMMAND=$0020; WM_PAINT=$0023; WM_CLOSE=$0029; WM_QUIT=$002A;
 WM_INITMENU=$0033; WM_MENUEND=$0035;
 WM_BUTTON1DOWN=$0071; WM_BUTTON2DOWN=$0074; WM_CHAR=$007A; WM_SYSCOMMAND=$0021;
 SC_APPMENU=$8006; VK_ALT=$0B;
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_MINBUTTON=$10; FCF_DLGBORDER=$100; FCF_TASKLIST=$800;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_ACTIVATE=$80;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10; MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 MB_OK=0; MB_YESNOCANCEL=5; MB_QUERY=$10; MB_WARNING=$20; MB_INFORMATION=$30; MB_ERROR=$40;
 MB_MOVEABLE=$4000; MBID_YES=6; MBID_NO=7; MBID_CANCEL=2;
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SHIFT=8; KC_CTRL=$10; KC_ALT=$20; KC_KEYUP=$40;
 VK_BREAK=$04; VK_BACKSPACE=$05; VK_TAB=$06; VK_BACKTAB=$07; VK_NEWLINE=$08; VK_PAUSE=$0D;
 VK_ESC=$0F; VK_PAGEUP=$11; VK_PAGEDOWN=$12; VK_END=$13; VK_HOME=$14; VK_LEFT=$15;
 VK_UP=$16; VK_RIGHT=$17; VK_DOWN=$18; VK_INSERT=$1A; VK_DELETE=$1B; VK_ENTER=$1E; VK_F1=$20;
 PM_REMOVE=1;
 FbW=640; FbMaxH=480; IdeH=400;
 TxRows=25;
 { Crt }
 Blink=128; C40=1; C80=3;
 { Graph }
 VGA=9; VGAHi=2; grOk=0; SolidFill=1; ClipOn=True;
 { commandes des menus }
 CM_NEW=101; CM_OPEN=102; CM_SAVE=103; CM_SAVEAS=104; CM_EXIT=105;
 CM_COPY=201; CM_PASTE=202;
 CM_LIST=301; CM_RUN=302; CM_CONT=303; CM_BREAK=304; CM_TRON=305; CM_CLS=306;
 CM_KEYS=401; CM_W80=402; CM_W40=403; CM_SCR0=404;
 CM_HELPKW=501; CM_HELPUSE=502; CM_ABOUT=503;
 SM_FILE=901; SM_EDIT=902; SM_PROG=903; SM_VIEW=904; SM_HELP=905;

Type
 PaletteType=Record
  Size:Byte;
  Colors:Array[0..15]of ShortInt;
 End;

Function WinInitialize(Fl:LongInt):LongInt;External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt;External 'PMWIN';
Function WinPeekMsg(Hab,P,HF,First,Last,Fl:LongInt):LongInt;External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt;External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt;External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt;External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt;External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt;External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt;External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt;External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt;External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt;External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt;External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt;External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinSetCapture(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinQueryCapture(HD:LongInt):LongInt;External 'PMWIN';
Function WinQueryActiveWindow(HD:LongInt):LongInt;External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt;External 'PMWIN';
Function WinGetPS(H:LongInt):LongInt;External 'PMWIN';
Function WinReleasePS(Hps:LongInt):LongInt;External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowPos(H,P:LongInt):LongInt;External 'PMWIN';
Function WinSubclassWindow(H,Proc:LongInt):LongInt;External 'PMWIN';
Function WinSysClassProc(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinFillRect(Hps,P,C:LongInt):LongInt;External 'PMWIN';
Function WinDrawText(Hps,Cch,P,PR,Fg,Bg,Fl:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt;External 'PMWIN';
Function WinOpenClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinEmptyClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinSetClipbrdData(Hab,Data,Fmt,Info:LongInt):LongInt;External 'PMWIN';
Function WinQueryClipbrdData(Hab,Fmt:LongInt):LongInt;External 'PMWIN';
Function WinCloseClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt;External 'PMWIN';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt;External 'PMGPI';
Function DosSleep(Ms:LongInt):LongInt;External 'DOSCALLS';
Function DosBeep(Freq,Dur:LongInt):LongInt;External 'DOSCALLS';
Function DosQuerySysInfo(A,B,P,N:LongInt):LongInt;External 'DOSCALLS';
Function DosExecPgm(PObj,CbObj,Flags,PArg,PEnv,PRes,PName:LongInt):LongInt;External 'DOSCALLS';
Function KSes(Op,P1,P2:LongInt):LongInt;External 'DOSCALLS' Name 'KrnSesCtl';
Function VioGetFont(PInfo,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioGetFont';
Function WinInitShield(Hab,Hmq:LongInt):LongInt;External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own,PTitle,Fl,PH:LongInt):LongInt;External 'PMVIOP' Name 'WINCREATECONSOLE';
Function MdmPlay(PData,Bytes,Rate,Bits,Ch:LongInt):LongInt;External 'MDM' Name 'MDMPLAY';
Function MdmStop:LongInt;External 'MDM' Name 'MDMSTOP';
Function VioWrtCellStr(PCells,Cb,Row,Col,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioWrtCellStr';
Function VioReadCellStr(PBuf,PCb,Row,Col,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioReadCellStr';
Function VioSetCurPos(Row,Col,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioSetCurPos';
Function VioGetCurPos(PRow,PCol,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioGetCurPos';
Function VioSetCurType(P,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioSetCurType';
Function VioSetMode(P,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioSetMode';
Function KbdCharIn(P,Wait,H:LongInt):LongInt;External 'KBDCALLS' Name 'KbdCharIn';
Function KKbdCtl(Op,V:LongInt):LongInt;External 'DOSCALLS' Name 'KrnKbdCtl';
Function MouOpen(PDrv,PH:LongInt):LongInt;External 'MOUCALLS' Name 'MouOpen';
Function MouClose(H:LongInt):LongInt;External 'MOUCALLS' Name 'MouClose';
Function MouReadEventQue(PEv,PWait,H:LongInt):LongInt;External 'MOUCALLS' Name 'MouReadEventQue';
Function MouDrawPtr(H:LongInt):LongInt;External 'MOUCALLS' Name 'MouDrawPtr';

Var
 OsHab,OsHmq,OsFrame,OsClient,OsMenu,Dummy:LongInt;
 Fb:Array[0..FbW*FbMaxH-1]of Byte;        { ecran du programme, lignes de bas en haut }
 Bmi:Array[0..16+256*4-1]of Byte;          { BITMAPINFO2 et palette (256 couleurs) }
 FbH:LongInt;                              { hauteur de l'ecran du programme (400 ou 480) }
 ColMask:LongInt;                          { 15 (16 couleurs) ou 255 (SCREEN 13) }
 IFb:Array[0..FbW*IdeH-1]of Byte;          { ecran de l'EDI (80 x 25 ou 80 x 50) }
 IBmi:Array[0..16+16*4-1]of Byte;          { palette de l'EDI }
 DispIde:Boolean;                          { l'EDI est montre (sinon l'ecran du programme) }
 ClientH:LongInt;                          { hauteur actuelle de la zone client }
 IdeKeys:Boolean;                          { touches de l'EDI (Maj+fleches...) }
 IdeRows:LongInt;                          { lignes de l'EDI : 25 ou 50 (/H) }
 ICH,ICurR,ICurC:LongInt;                  { hauteur d'une cellule de l'EDI, curseur }
 ICurVis,ICurBlk:Boolean;                  { curseur visible, en bloc (refrappe) }
 Font:Array[0..4095]of Byte;               { police 8 x FontH du VGA }
 FontH:LongInt;
 DirtyX1,DirtyY1,DirtyX2,DirtyY2:LongInt;
 Qmsg:Array[0..7]of LongInt;
 NameZ,NameZ2:Array[0..511]of Byte;
 TxtBuf:Array[0..4095]of Byte;
 OsTitle:String;
 { ecran texte }
 TxCh,TxAt:Array[0..TxRows-1,0..79]of Byte;
 TxCols,TxCW,TxX,TxY:LongInt;              { colonnes, largeur d'une cellule, curseur (0..) }
 WinX1,WinY1,WinX2,WinY2:LongInt;          { fenetre de Crt (1..) }
 TextAttr:Byte;
 { Graph }
 GxGraph:Boolean;
 GxColor,GxFill,GxResult:LongInt;
 GxVX1,GxVY1,GxVX2,GxVY2:LongInt;          { fenetre de Graph : origine et decoupe }
 GxPal:Array[0..15]of Byte;                { couleurs de l'EGA (0..63) des 16 entrees }
 { clavier, commandes, souris }
 KeyQ:Array[0..255]of LongInt;
 KeyH,KeyT,PendScan:LongInt;
 CmdQ:Array[0..31]of LongInt;
 CmdH,CmdT:LongInt;
 MenuUp,MenuStale,WasActive:LongInt;
 LastPump,CurOn:LongInt;
 PmAtPrompt,PmQuitReq,ProgDirty,PmBusy:Boolean;
 MnTpl:Array[0..4095]of Byte;
 MnLen,MnCnt,MnDepth:LongInt;
 MnOuter,MnHdr:Array[0..3]of LongInt;
 SndBuf:Array[0..22049]of Byte;            { 2 s a 11 025 Hz }
 SndOk:LongInt;                            { 0 inconnu, 1 carte son, 2 haut-parleur }
 LstOpen,ShieldOk:Boolean;
 Lst:Text;                                 { imprimante (LPRINT, Imprimer) : QBASIC.PRN }
 { plein ecran (session texte de CMD.EXE, sans PM) : voir FsDetect }
 FsOn,FsMine,FsShadOk,FsPalReq,FsCurWant,FsAltDown,FsAltOther,FsBtn:Boolean;
 FsEp,FsMask,FsCx,FsCy,FsCurT,FsMode,FsMou:LongInt;
 FsShCh,FsShAt:Array[0..TxRows-1,0..79]of Byte;   { ecran du programme montre }
 FsICh,FsIAt:Array[0..49,0..79]of Byte;           { ecran de l'EDI montre }
 FsTab:Array[0..255]of LongInt;
 FsShad:Array[0..3,0..9599]of LongInt;
 FsSh13:Array[0..15999]of LongInt;
 FsPl:Array[0..3,0..19]of LongInt;

{ --- utilitaires --- }

Procedure WrB(A,V:LongInt);
Type PB1=^Byte;
Var Q:PB1;
Begin
 Q:=Pointer(A);
 Q^:=V And 255;
End;

Procedure WrW(A,V:LongInt);
Begin
 WrB(A,V);
 WrB(A+1,V Shr 8);
End;

Procedure WrL(A,V:LongInt);
Begin
 WrW(A,V);
 WrW(A+2,V Shr 16);
End;

Function RdB(A:LongInt):LongInt;
Type PB2=^Byte;
Var Q:PB2;
Begin
 Q:=Pointer(A);
 RdB:=Q^;
End;

Function RdL(A:LongInt):LongInt;
Type PL2=^LongInt;
Var Q:PL2;
Begin
 Q:=Pointer(A);
 RdL:=Q^;
End;

Procedure PutZ(A:LongInt;S:String);
Var K:LongInt;
Begin
 For K:=1 to Length(S)do WrB(A+K-1,Ord(S[K]));
 WrB(A+Length(S),0);
End;

Function GetZ(A:LongInt):String;
Var S:String;
Begin
 S:='';
 While(Length(S)<255)and(RdB(A+Length(S))<>0)do S:=S+Chr(RdB(A+Length(S)));
 GetZ:=S;
End;

Function OsZ(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ),S);
 OsZ:=LongInt(@NameZ);
End;

Function OsZ2(S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ2),S);
 OsZ2:=LongInt(@NameZ2);
End;

Function Lo16(V:LongInt):LongInt;Begin
 Lo16:=V And $FFFF;
End;

Function Hi16(V:LongInt):LongInt;Begin
 Hi16:=(V Shr 16)And $FFFF;
End;

Function MsNow:LongInt;
Var V:LongInt;
Begin
 V:=0;
 Dummy:=DosQuerySysInfo(14,14,LongInt(@V),4);
 MsNow:=V;
End;

{ --- image en memoire --- }

{ zone (Y vers le bas) a recopier a l'ecran au prochain FlushScreen }
Procedure GTouch(X1,Y1,X2,Y2:LongInt);
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbMaxH-1 Then Y2:=FbMaxH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 If DirtyX1<0 Then Begin
  DirtyX1:=X1;DirtyY1:=Y1;DirtyX2:=X2;DirtyY2:=Y2;
 End
  Else
 Begin
  If X1<DirtyX1 Then DirtyX1:=X1;
  If Y1<DirtyY1 Then DirtyY1:=Y1;
  If X2>DirtyX2 Then DirtyX2:=X2;
  If Y2>DirtyY2 Then DirtyY2:=Y2;
 End;
 OutTouched:=True;
End;

{ zone de l'ecran de l'EDI a recopier (sans marquer la sortie du programme) }
Procedure ITouch(X1,Y1,X2,Y2:LongInt);
Var B:Boolean;
Begin
 B:=OutTouched;
 GTouch(X1,Y1,X2,Y2);
 OutTouched:=B;
End;

{ couleur d'une entree de la palette : couleur de l'EGA (rgbRGB, 0..63) }
Procedure SetPalEntry(I,E:LongInt);
Var A,R,G,B:LongInt;
Begin
 GxPal[I]:=E;
 R:=((E Shr 2)And 1)*$AA+((E Shr 5)And 1)*$55;
 G:=((E Shr 1)And 1)*$AA+((E Shr 4)And 1)*$55;
 B:=(E And 1)*$AA+((E Shr 3)And 1)*$55;
 A:=LongInt(@Bmi)+16+I*4;
 WrB(A,B);WrB(A+1,G);WrB(A+2,R);WrB(A+3,0);
 GTouch(0,0,FbW-1,FbH-1);
 FsPalReq:=True;
End;

{ couleur d'une entree de la palette en RVB du VGA (0..63 chacune) }
Procedure SetPalRGB(I,R,G,B:LongInt);
Var A:LongInt;
Begin
 If(I<0)or(I>255)Then Exit;
 A:=LongInt(@Bmi)+16+I*4;
 WrB(A,(B And 63)*255 Div 63);WrB(A+1,(G And 63)*255 Div 63);
 WrB(A+2,(R And 63)*255 Div 63);WrB(A+3,0);
 GTouch(0,0,FbW-1,FbH-1);
 FsPalReq:=True;
End;

{ palette de 256 couleurs du VGA (SCREEN 13) : 16 couleurs de l'EGA,
  16 gris, puis 9 cercles de 24 teintes (3 intensites x 3 saturations) }
Procedure Pal256;
Const
 Hi:Array[0..2]of Byte=(63,28,16);
Var I,B,H,K,Lo,Hh,R,G,Bl,V:LongInt;
Function Ramp(N:LongInt):LongInt;Begin
 Ramp:=Lo+(Hh-Lo)*N Div 4;
End;
Begin
 DefaultPal;
 For I:=0 to 15 do Begin
  V:=I*63 Div 15;
  SetPalRGB(16+I,V,V,V);
 End;
 For B:=0 to 8 do Begin
  Hh:=Hi[B Div 3];
  Case B Mod 3 of
   0:Lo:=0;
   1:Lo:=Hh*7 Div 16;
   Else Lo:=Hh*11 Div 16;
  End;
  For H:=0 to 23 do Begin
   K:=H Mod 4;
   Case H Div 4 of
    0:Begin R:=Ramp(K);G:=Lo;Bl:=Hh;End;
    1:Begin R:=Hh;G:=Lo;Bl:=Ramp(4-K);End;
    2:Begin R:=Hh;G:=Ramp(K);Bl:=Lo;End;
    3:Begin R:=Ramp(4-K);G:=Hh;Bl:=Lo;End;
    4:Begin R:=Lo;G:=Hh;Bl:=Ramp(K);End;
    Else Begin R:=Lo;G:=Ramp(4-K);Bl:=Hh;End;
   End;
   SetPalRGB(32+B*24+H,R,G,Bl);
  End;
 End;
 For I:=248 to 255 do SetPalRGB(I,0,0,0);
End;

Procedure DefaultPal;
Const
 EgaDef:Array[0..15]of Byte=(0,1,2,3,4,5,20,7,56,57,58,59,60,61,62,63);
Var I:LongInt;
Begin
 For I:=0 to 15 do SetPalEntry(I,EgaDef[I]);
End;

Procedure LoadFont;
Var P,K:LongInt;Inf:Array[0..15]of Byte;
Begin
 FontH:=0;
 For K:=0 to 15 do Inf[K]:=0;
 WrW(LongInt(@Inf),14);WrW(LongInt(@Inf)+2,1);
 If VioGetFont(LongInt(@Inf),0)<>0 Then Exit;
 P:=RdL(LongInt(@Inf)+8);
 K:=Inf[6]Or(Inf[7]Shl 8);
 If(P=0)or(K<8)or(K>16)Then Exit;
 FontH:=K;
 For K:=0 to 256*FontH-1 do Font[K]:=RdB(P+K);
End;

{ caractere C dans une cellule W x 16 en (X, Y) (Y vers le bas) }
Procedure DrawGlyph(X,Y,W:LongInt;C,Fg,Bg:Byte);
Var R,I,B,A,Row:LongInt;
Begin
 If(X<0)or(Y<0)or(X+W>FbW)or(Y+16>FbH)Then Exit;
 For R:=0 to 15 do Begin
  If FontH>0 Then Begin
   Row:=R*FontH Div 16;
   B:=Font[C*FontH+Row];
  End
   Else
  If(C>32)and(R>=4)and(R<=11)Then B:=$7E Else B:=0;
  A:=(FbH-1-(Y+R))*FbW+X;
  If W=8 Then Begin
   For I:=0 to 7 do
    If(B And($80 Shr I))<>0 Then Fb[A+I]:=Fg Else Fb[A+I]:=Bg;
  End
   Else
  For I:=0 to W-1 do
   If(B And($80 Shr(I*8 Div W)))<>0 Then Fb[A+I]:=Fg Else Fb[A+I]:=Bg;
 End;
 GTouch(X,Y,X+W-1,Y+15);
End;

{ --- ecran texte (Crt) --- }

Procedure DrawCell(R,C:LongInt);
Var A:Byte;
Begin
 A:=TxAt[R,C];
 DrawGlyph(C*TxCW,R*16,TxCW,TxCh[R,C],A And 15,(A Shr 4)And 7);
End;

Procedure RedrawText;
Var R,C:LongInt;
Begin
 For R:=0 to TxRows-1 do
  For C:=0 to TxCols-1 do DrawCell(R,C);
End;

Procedure ClearCells(R,C1,C2:LongInt);
Var C:LongInt;
Begin
 For C:=C1 to C2 do Begin
  TxCh[R,C]:=32;
  TxAt[R,C]:=TextAttr;
  DrawCell(R,C);
 End;
End;

{ defilement d'une ligne vers le haut de la fenetre de Crt }
Procedure ScrollUp;
Var R,C,Src,N:LongInt;
Begin
 For R:=WinY1-1 to WinY2-2 do
  For C:=WinX1-1 to WinX2-1 do Begin
   TxCh[R,C]:=TxCh[R+1,C];
   TxAt[R,C]:=TxAt[R+1,C];
  End;
 If(WinX1=1)and(WinX2=TxCols)and(WinY2>WinY1)Then Begin
  { lignes de bas en haut : le bloc des lignes WinY1+1..WinY2 monte de 16 }
  Src:=(FbH-WinY2*16)*FbW;
  N:=(WinY2-WinY1)*16*FbW;
  Move(Fb[Src],Fb[Src+16*FbW],N);
  GTouch(0,(WinY1-1)*16,FbW-1,WinY2*16-1);
 End
  Else
 For R:=WinY1-1 to WinY2-2 do
  For C:=WinX1-1 to WinX2-1 do DrawCell(R,C);
 ClearCells(WinY2-1,WinX1-1,WinX2-1);
End;

Procedure GrOut(Const S:String);Forward;
Procedure GrNewLine;Forward;

Procedure CrtLF;
Begin
 If TxY+1>WinY2-1 Then ScrollUp
                  Else Inc(TxY);
End;

Procedure CrtWrite(Const S:String);
Var I:Integer;C:Char;
Begin
 If(InGraph)Then Begin
  GrOut(S);
  Exit;
 End;
 For I:=1 to Length(S)do Begin
  C:=S[I];
  Case C of
   #13:TxX:=WinX1-1;
   #10:CrtLF;
   #7:Dummy:=DosBeep(800,100);
   #8:If TxX>WinX1-1 Then Dec(TxX);
   Else Begin
    If TxX>WinX2-1 Then Begin
     TxX:=WinX1-1;
     CrtLF;
    End;
    TxCh[TxY,TxX]:=Ord(C);
    TxAt[TxY,TxX]:=TextAttr;
    DrawCell(TxY,TxX);
    Inc(TxX);
    If TxX>WinX2-1 Then Begin
     TxX:=WinX1-1;
     CrtLF;
    End;
   End;
  End;
 End;
End;

Procedure CrtWriteLn(Const S:String);Begin
 If(InGraph)Then Begin
  GrOut(S);
  GrNewLine;
  Exit;
 End;
 CrtWrite(S);
 TxX:=WinX1-1;
 CrtLF;
End;

Procedure ClrScr;
Var R:LongInt;
Begin
 For R:=WinY1-1 to WinY2-1 do ClearCells(R,WinX1-1,WinX2-1);
 TxX:=WinX1-1;
 TxY:=WinY1-1;
End;

Procedure ClrEol;Begin
 If(InGraph)Then Exit;
 ClearCells(TxY,TxX,WinX2-1);
End;

Procedure GotoXY(X,Y:Integer);Begin
 If(InGraph)Then Begin
  If(X>=1)and(X<=ScrW)Then GCol:=X-1;
  If(Y>=1)and(Y<=GRows)Then GRow:=Y-1;
  Exit;
 End;
 If(X<1)or(Y<1)or(X>WinX2-WinX1+1)or(Y>WinY2-WinY1+1)Then Exit;
 TxX:=WinX1-1+X-1;
 TxY:=WinY1-1+Y-1;
End;

Function WhereX:Integer;Begin
 If(InGraph)Then WhereX:=GCol+1
            Else WhereX:=TxX-(WinX1-1)+1;
End;

Function WhereY:Integer;Begin
 If(InGraph)Then WhereY:=GRow+1
            Else WhereY:=TxY-(WinY1-1)+1;
End;

Procedure Window(X1,Y1,X2,Y2:Integer);Begin
 If(X1<1)or(Y1<1)or(X2>TxCols)or(Y2>TxRows)or(X1>X2)or(Y1>Y2)Then Exit;
 WinX1:=X1;WinY1:=Y1;WinX2:=X2;WinY2:=Y2;
 TxX:=X1-1;TxY:=Y1-1;
End;

Procedure TextColor(C:Byte);Begin
 TextAttr:=(TextAttr And $70)Or(C And $8F);
End;

Procedure TextBackground(C:Byte);Begin
 TextAttr:=(TextAttr And $8F)Or((C And 7)Shl 4);
End;

Procedure TextMode(M:Integer);Begin
 If M=C40 Then TxCols:=40
          Else TxCols:=80;
 TxCW:=FbW Div TxCols;
 WinX1:=1;WinY1:=1;WinX2:=TxCols;WinY2:=TxRows;
 TextAttr:=7;
 FillChar(TxCh,SizeOf(TxCh),32);
 FillChar(TxAt,SizeOf(TxAt),7);
 FillChar(Fb,SizeOf(Fb),0);
 GTouch(0,0,FbW-1,FbH-1);
 TxX:=0;TxY:=0;
End;

{ curseur : trait en bas de la cellule (inversion des couleurs) }
Procedure ToggleCursor;
Var X,Y,W,I,R,A,R1,R2:LongInt;
Begin
 If(FsOn)Then Exit;      { plein ecran : curseur materiel du mode texte }
 If(DispIde)Then Begin
  If Not(ICurVis)Then Exit;
  If(ICurBlk)Then Begin
   R1:=ICH Div 2;
   R2:=ICH-2;
  End
   Else
  Begin
   R1:=ICH-3;
   R2:=ICH-2;
  End;
  X:=ICurC*8;
  Y:=ICurR*ICH;
  If(X<0)or(X+8>FbW)or(Y+ICH>IdeH)Then Exit;
  For R:=R1 to R2 do Begin
   A:=(IdeH-1-(Y+R))*FbW+X;
   For I:=0 to 7 do IFb[A+I]:=IFb[A+I]Xor 15;
  End;
  ITouch(X,Y+R1,X+7,Y+R2);
  CurOn:=1-CurOn;
  Exit;
 End;
 If(InGraph)Then Begin
  W:=FbW Div ScrW;
  X:=GCol*W;
  Y:=GRow*16;
 End
  Else
 Begin
  W:=TxCW;
  X:=TxX*TxCW;
  Y:=TxY*16;
  If TxX>=TxCols Then Exit;
 End;
 If(X<0)or(X+W>FbW)or(Y+16>FbH)Then Exit;
 For R:=13 to 14 do Begin
  A:=(FbH-1-(Y+R))*FbW+X;
  For I:=0 to W-1 do Fb[A+I]:=Fb[A+I]Xor 15;
 End;
 GTouch(X,Y+13,X+W-1,Y+14);
 CurOn:=1-CurOn;
End;

{ --- Graph --- }

Procedure GxPlot(X,Y,C:LongInt);
Begin
 X:=X+GxVX1;Y:=Y+GxVY1;
 If(X<GxVX1)or(X>GxVX2)or(Y<GxVY1)or(Y>GxVY2)Then Exit;
 Fb[(FbH-1-Y)*FbW+X]:=C And ColMask;
 GTouch(X,Y,X,Y);
End;

Procedure InitGraph(Var Driver,Mode:Integer;Path:String);Begin
 GxGraph:=True;
 GxResult:=grOk;
 GxVX1:=0;GxVY1:=0;GxVX2:=FbW-1;GxVY2:=FbH-1;
 GxColor:=15;GxFill:=15;
 FillChar(Fb,SizeOf(Fb),0);
 DefaultPal;
End;

Procedure CloseGraph;Begin
 GxGraph:=False;
 DefaultPal;
 RedrawText;
End;

Function GraphResult:Integer;Begin
 GraphResult:=GxResult;
 GxResult:=grOk;
End;

Function GraphErrorMsg(N:Integer):String;Begin
 GraphErrorMsg:='Erreur graphique';
End;

Function GetMaxX:Integer;Begin
 GetMaxX:=FbW-1;
End;

Function GetMaxY:Integer;Begin
 GetMaxY:=FbH-1;
End;

Procedure SetColor(C:Word);Begin
 GxColor:=C And ColMask;
End;

Procedure SetFillStyle(Pattern:Word;C:Word);Begin
 GxFill:=C And ColMask;
End;

{ fond : l'entree 0 de la palette prend la couleur C (0..15) }
Procedure SetBkColor(C:Word);
Const
 EgaDef:Array[0..15]of Byte=(0,1,2,3,4,5,20,7,56,57,58,59,60,61,62,63);
Begin
 SetPalEntry(0,EgaDef[C And 15]);
End;

Procedure SetPalette(I:Word;C:ShortInt);Begin
 If(I<16)and(C>=0)Then SetPalEntry(I,C And 63);
End;

Procedure GetDefaultPalette(Var P:PaletteType);
Const
 EgaDef:Array[0..15]of Byte=(0,1,2,3,4,5,20,7,56,57,58,59,60,61,62,63);
Var I:Integer;
Begin
 P.Size:=16;
 For I:=0 to 15 do P.Colors[I]:=EgaDef[I];
End;

Procedure SetAllPalette(Var P:PaletteType);
Var I:Integer;
Begin
 For I:=0 to 15 do If P.Colors[I]>=0 Then SetPalEntry(I,P.Colors[I]);
End;

Procedure SetViewPort(X1,Y1,X2,Y2:Integer;Clip:Boolean);Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 GxVX1:=X1;GxVY1:=Y1;GxVX2:=X2;GxVY2:=Y2;
End;

Procedure GxHSpan(X1,X2,Y,C:LongInt);
Var A,X:LongInt;
Begin
 X1:=X1+GxVX1;X2:=X2+GxVX1;Y:=Y+GxVY1;
 If(Y<GxVY1)or(Y>GxVY2)Then Exit;
 If X1>X2 Then Begin A:=X1;X1:=X2;X2:=A;End;
 If X1<GxVX1 Then X1:=GxVX1;
 If X2>GxVX2 Then X2:=GxVX2;
 If X2<X1 Then Exit;
 A:=(FbH-1-Y)*FbW;
 For X:=X1 to X2 do Fb[A+X]:=C And ColMask;
 GTouch(X1,Y,X2,Y);
End;

Procedure Bar(X1,Y1,X2,Y2:Integer);
Var Y,T:LongInt;
Begin
 If X1>X2 Then Begin T:=X1;X1:=X2;X2:=T;End;
 If Y1>Y2 Then Begin T:=Y1;Y1:=Y2;Y2:=T;End;
 For Y:=Y1 to Y2 do GxHSpan(X1,X2,Y,GxFill);
End;

Procedure Line(X1,Y1,X2,Y2:Integer);
Var Dx,Dy,Sx,Sy,E,E2,X,Y:LongInt;
Begin
 If Y1=Y2 Then Begin
  GxHSpan(X1,X2,Y1,GxColor);
  Exit;
 End;
 X:=X1;Y:=Y1;
 Dx:=Abs(LongInt(X2)-X1);Dy:=-Abs(LongInt(Y2)-Y1);
 If X1<X2 Then Sx:=1 Else Sx:=-1;
 If Y1<Y2 Then Sy:=1 Else Sy:=-1;
 E:=Dx+Dy;
 Repeat
  GxPlot(X,Y,GxColor);
  If(X=X2)and(Y=Y2)Then Break;
  E2:=2*E;
  If E2>=Dy Then Begin E:=E+Dy;X:=X+Sx;End;
  If E2<=Dx Then Begin E:=E+Dx;Y:=Y+Sy;End;
 Until False;
End;

Procedure Rectangle(X1,Y1,X2,Y2:Integer);Begin
 Line(X1,Y1,X2,Y1);
 Line(X2,Y1,X2,Y2);
 Line(X2,Y2,X1,Y2);
 Line(X1,Y2,X1,Y1);
End;

{ arc d'ellipse de StA a EndA degres (sens trigonometrique), rayons XR, YR }
Procedure Ellipse(X,Y:Integer;StA,EndA:Word;XR,YR:Word);
Var A0,A1,Steps,K,Px,Py,Qx,Qy:LongInt;T:Double;
Begin
 A0:=StA;A1:=EndA;
 If A1<=A0 Then A1:=A1+360;
 If(A0=0)and(EndA=360)Then A1:=360;
 Steps:=(LongInt(XR)+YR)*(A1-A0)Div 45+8;
 If Steps>4000 Then Steps:=4000;
 Qx:=0;Qy:=0;
 For K:=0 to Steps do Begin
  T:=(A0+(A1-A0)*K/Steps)*Pi/180;
  Px:=X+Round(XR*Cos(T));
  Py:=Y-Round(YR*Sin(T));
  If K>0 Then Line(Qx,Qy,Px,Py)
         Else GxPlot(Px,Py,GxColor);
  Qx:=Px;Qy:=Py;
 End;
End;

Function GetPixel(X,Y:Integer):Word;Begin
 X:=X+GxVX1;Y:=Y+GxVY1;
 If(X<0)or(X>FbW-1)or(Y<0)or(Y>FbH-1)Then GetPixel:=0
  Else GetPixel:=Fb[(FbH-1-Y)*FbW+X];
End;

Procedure ClearViewPort;
Var Y:LongInt;
Begin
 For Y:=GxVY1 to GxVY2 do
  FillChar(Fb[(FbH-1-Y)*FbW+GxVX1],GxVX2-GxVX1+1,0);
 GTouch(GxVX1,GxVY1,GxVX2,GxVY2);
End;

Procedure ClearDevice;Begin
 FillChar(Fb,SizeOf(Fb),0);
 GTouch(0,0,FbW-1,FbH-1);
End;

{ caractere C dans une cellule W x H en (X, Y) de la fenetre de Graph }
Procedure GxChar(X,Y,W,H:Integer;C:Char;Fg:Integer);Begin
 DrawGlyph(X+GxVX1,Y+GxVY1,W,Ord(C),Fg And ColMask,0);
End;

{ --- affichage dans la zone client --- }

Procedure InitBmi;
Const
 EgaRGB:Array[0..47]of Byte=(0,0,0, 0,0,170, 0,170,0, 0,170,170, 170,0,0, 170,0,170,
  170,85,0, 170,170,170, 85,85,85, 85,85,255, 85,255,85, 85,255,255, 255,85,85,
  255,85,255, 255,255,85, 255,255,255);
Var I:LongInt;
Begin
 FbH:=400;
 ColMask:=15;
 FillChar(Bmi,SizeOf(Bmi),0);
 WrL(LongInt(@Bmi),16);
 WrL(LongInt(@Bmi)+4,FbW);
 WrL(LongInt(@Bmi)+8,FbH);
 WrW(LongInt(@Bmi)+12,1);
 WrW(LongInt(@Bmi)+14,8);
 DefaultPal;
 FillChar(IBmi,SizeOf(IBmi),0);
 WrL(LongInt(@IBmi),16);
 WrL(LongInt(@IBmi)+4,FbW);
 WrL(LongInt(@IBmi)+8,IdeH);
 WrW(LongInt(@IBmi)+12,1);
 WrW(LongInt(@IBmi)+14,8);
 For I:=0 to 15 do Begin
  WrB(LongInt(@IBmi)+16+I*4,EgaRGB[I*3+2]);
  WrB(LongInt(@IBmi)+17+I*4,EgaRGB[I*3+1]);
  WrB(LongInt(@IBmi)+18+I*4,EgaRGB[I*3]);
 End;
 DirtyX1:=-1;
End;

Procedure Blit(Hps,X1,Y1,X2,Y2:LongInt);
Var P:Array[0..7]of LongInt;H:LongInt;
Begin
 If(DispIde)Then H:=IdeH Else H:=FbH;
 If Y2>H-1 Then Y2:=H-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 P[0]:=X1;P[1]:=H-1-Y2;P[2]:=X2+1;P[3]:=H-Y1;
 P[4]:=X1;P[5]:=H-1-Y2;P[6]:=X2+1;P[7]:=H-Y1;
 If(DispIde)Then Dummy:=GpiDrawBits(Hps,LongInt(@IFb),LongInt(@IBmi),4,LongInt(@P),$CC,0)
            Else Dummy:=GpiDrawBits(Hps,LongInt(@Fb),LongInt(@Bmi),4,LongInt(@P),$CC,0);
End;

{ zone client de 640 x H : la fenetre garde la position de sa barre de titre }
Const SvTop:LongInt=-1; { haut du cadre avant l'agrandissement a 480 lignes }

Procedure SetClientH(H:LongInt);
Var Rc:Array[0..3]of LongInt;Swp:Array[0..8]of LongInt;W,Fh,Y,Tp:LongInt;
Begin
 If(H=ClientH)or(OsFrame=0)Then Exit;
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=FbW;Rc[3]:=H;
 Dummy:=WinCalcFrameRect(OsFrame,LongInt(@Rc),0);
 W:=Rc[2]-Rc[0];Fh:=Rc[3]-Rc[1];
 FillChar(Swp,SizeOf(Swp),0);
 Dummy:=WinQueryWindowPos(OsFrame,LongInt(@Swp));
 Tp:=Swp[3]+Swp[1];
 { en revenant a 400 lignes, le cadre reprend sa place d'avant (sa barre
   de titre a pu sortir de l'ecran pendant l'affichage de 480 lignes) }
 If H>ClientH Then Begin
  If SvTop<0 Then SvTop:=Tp;
 End
  Else
 If SvTop>=0 Then Begin
  Tp:=SvTop;
  SvTop:=-1;
 End;
 Y:=Tp-Fh;
 If Y<0 Then Y:=0;
 Dummy:=WinSetWindowPos(OsFrame,0,Swp[4],Y,W,Fh,SWP_SIZE Or SWP_MOVE);
 ClientH:=H;
 GTouch(0,0,FbW-1,FbMaxH-1);
End;

{ hauteur de l'ecran du programme (400 ou 480 lignes) }
Procedure SetUserH(H:LongInt);Begin
 FbH:=H;
 WrL(LongInt(@Bmi)+8,FbH);
 If Not(DispIde)Then SetClientH(FbH);
 GTouch(0,0,FbW-1,FbMaxH-1);
End;

{ montrer l'EDI (True) ou l'ecran du programme (False) }
Procedure ShowIde(B:Boolean);Begin
 DispIde:=B;
 If(B)Then SetClientH(IdeH)
      Else SetClientH(FbH);
 GTouch(0,0,FbW-1,FbMaxH-1);
End;

{ ====================================================================== }
{ OS2-Zero : PLEIN ECRAN (lance depuis CMD.EXE d'une session plein ecran) }
{ ====================================================================== }
{ Pas de fenetre de PM : l'EDI (FCh, FAt : barre de menus, fenetre      }
{ d'edition, fenetre Immediate, boites) est ecrit dans le vrai mode texte }
{ 80 x 25 de la session par VioWrtCellStr (une rangee n'est reecrite que }
{ si elle a change : copie FsICh/FsIAt), avec le curseur materiel        }
{ (souligne en insertion, demi-bloc en refrappe). L'ecran du programme : }
{ texte 80 colonnes (TxCh, TxAt) de la meme facon ; SCREEN 1, 2, 7, 8, 9, }
{ 12 et WIDTH 40 en VGA 640 x 480 x 16 (mode 12h, image de 400 lignes     }
{ centree, ecrite par plans de 32 bits compares a une copie, comme dans  }
{ GWBASIC.PAS) ; SCREEN 13 dans le mode 13h du VGA (320 x 200 x 256 :     }
{ un point sur deux de l'image doublee). Apres une bascule de session    }
{ (Alt+Echap, Ctrl+Echap), le compteur KrnSesCtl 2 change : le mode est  }
{ remis et tout est redessine.                                           }
{ Mode d'affichage montre (FsMode) : 0 EDI en texte, 4 programme en      }
{ texte, 1 programme en VGA 12h (400 lignes), 3 VGA 12h (480 lignes,     }
{ SCREEN 12), 2 VGA 13h (SCREEN 13) ; -1 rien encore.                    }

Procedure FsOutB(P,V:LongInt);
Begin
 asm
  mov edx,P
  mov eax,V
  out dx,al
 end;
End;

Procedure FsPokeL(A,V:LongInt);
Type PL=^LongInt;
Var Q:PL;
Begin
 Q:=Pointer(A);
 Q^:=V;
End;

{ lance depuis une session plein ecran (et non depuis le bureau, ni
  depuis une fenetre OS/2, dont la session n'est jamais au premier plan) ;
  /PM force la fenetre de Presentation Manager }
Function FsDetect:Boolean;
Var I:Integer;S:String;
Begin
 FsDetect:=False;
 For I:=1 to ParamCount do Begin
  S:=ParamStr(I);
  If(S='/PM')or(S='/pm')Then Exit;
 End;
 If(KSes(9,0,0)=1)and(KSes(1,0,0)<>KSes(10,0,0))Then FsDetect:=True;
End;

Procedure FsInitTab;
Var C:LongInt;
Begin
 For C:=0 to 255 do Begin
  FsTab[C]:=0;
  If(C And 1)<>0 Then FsTab[C]:=FsTab[C]Or $00000001;
  If(C And 2)<>0 Then FsTab[C]:=FsTab[C]Or $00000100;
  If(C And 4)<>0 Then FsTab[C]:=FsTab[C]Or $00010000;
  If(C And 8)<>0 Then FsTab[C]:=FsTab[C]Or $01000000;
 End;
End;

{ mode du VGA d'un affichage : 0 texte, 1 mode 12h, 2 mode 13h }
Function FsVgaOf(K:LongInt):LongInt;Begin
 Case K of
  1,3:FsVgaOf:=1;
  2:FsVgaOf:=2;
  Else FsVgaOf:=0;
 End;
End;

{ palette (Bmi) dans le DAC : 16 entrees du mode 12h (registres de
  l'attribut par defaut), ou les 256 du mode 13h }
Procedure FsPalette;
Const AttrMap:Array[0..15]of Byte=(0,1,2,3,4,5,$14,7,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F);
Var I,A,N:LongInt;
Begin
 If FsVgaOf(FsMode)=2 Then N:=255 Else N:=15;
 For I:=0 to N do Begin
  A:=LongInt(@Bmi)+16+I*4;
  If N=15 Then FsOutB($3C8,AttrMap[I])
          Else FsOutB($3C8,I);
  FsOutB($3C9,RdB(A+2)Shr 2);
  FsOutB($3C9,RdB(A+1)Shr 2);
  FsOutB($3C9,RdB(A)Shr 2);
 End;
 FsPalReq:=False;
End;

{ forme du curseur materiel : 0 cache, 1 souligne, 2 demi-bloc }
Procedure FsCurShape(T:LongInt);
Var C:Array[0..3]of Word;
Begin
 If T=FsCurT Then Exit;
 C[2]:=1;C[3]:=0;
 Case T of
  0:Begin C[0]:=14;C[1]:=15;C[3]:=$FFFF;End;
  1:Begin C[0]:=14;C[1]:=15;End;
  Else Begin C[0]:=8;C[1]:=15;End;
 End;
 Dummy:=VioSetCurType(LongInt(@C),0);
 FsCurT:=T;
End;

Procedure FsCurAt(R,C:LongInt);Begin
 If C>79 Then C:=79;
 If C<0 Then C:=0;
 If(C<>FsCx)or(R<>FsCy)Then Begin
  Dummy:=VioSetCurPos(R,C,0);
  FsCx:=C;FsCy:=R;
 End;
End;

{ V : 0 mode texte de 80 x 25 (police et palette rechargees), 1 VGA 12h,
  2 VGA 13h }
Procedure FsSetMode(V:LongInt);
Var M:Array[0..5]of Word;
Begin
 FillChar(M,SizeOf(M),0);
 M[0]:=12;
 If V=1 Then Begin
  M[1]:=3+(4 Shl 8);       { fbType : couleur, graphique ; 4 bits par pel }
  M[2]:=80;M[3]:=30;M[4]:=640;M[5]:=480;
 End
  Else
 If V=2 Then Begin
  M[1]:=3+(8 Shl 8);       { 8 bits par pel : 320 x 200 }
  M[2]:=40;M[3]:=25;M[4]:=320;M[5]:=200;
 End
  Else
 Begin
  M[1]:=1;                 { texte couleur, 80 x 25 }
  M[2]:=80;M[3]:=25;
 End;
 If V<>0 Then Dummy:=KSes(8,1,0);
 Dummy:=VioSetMode(LongInt(@M),0);
 If V=0 Then Dummy:=KSes(8,0,0);
 FsShadOk:=False;
 FsMask:=-1;
 FsCx:=-1;FsCy:=-1;FsCurT:=-1;
 FsPalReq:=True;
 GTouch(0,0,FbW-1,FbMaxH-1);
End;

{ rangees R1 a R2 de l'image (de haut en bas) vers l'ecran du mode 12h ;
  une image de 400 lignes est centree (40 lignes noires en haut) }
Procedure FsFlush(R1,R2:LongInt);
Var R,Y,Y0,A,S,X,D,G,K,P,Acc,W:LongInt;Dif:Boolean;
Begin
 If R1<0 Then R1:=0;
 If R2>FbH-1 Then R2:=FbH-1;
 Y0:=(480-FbH)Div 2;
 FsOutB($3CE,5);FsOutB($3CF,0);
 FsOutB($3CE,1);FsOutB($3CF,0);
 FsOutB($3CE,3);FsOutB($3CF,0);
 FsOutB($3CE,8);FsOutB($3CF,$FF);
 For R:=R1 to R2 do Begin
  Y:=Y0+R;
  S:=(FbH-1-R)*FbW;
  For D:=0 to 19 do Begin
   For P:=0 to 3 do FsPl[P,D]:=0;
   For G:=0 to 3 do Begin
    Acc:=0;
    X:=S+D*32+G*8;
    For K:=0 to 7 do Acc:=(Acc Shl 1)Or FsTab[Fb[X+K]And 15];
    For P:=0 to 3 do
     FsPl[P,D]:=FsPl[P,D]Or(((Acc Shr(P*8))And $FF)Shl(G*8));
   End;
  End;
  A:=$A0000+Y*80;
  W:=Y*20;
  For P:=0 to 3 do
   For D:=0 to 19 do Begin
    If Not(FsShadOk)Then Dif:=True Else Dif:=FsShad[P,W+D]<>FsPl[P,D];
    If(Dif)Then Begin
     If FsMask<>P Then Begin
      FsOutB($3C4,2);FsOutB($3C5,1 Shl P);
      FsMask:=P;
     End;
     FsPokeL(A+D*4,FsPl[P,D]);
     FsShad[P,W+D]:=FsPl[P,D];
    End;
   End;
 End;
 If(R1=0)and(R2=FbH-1)Then FsShadOk:=True;
End;

{ rangees R1 a R2 de l'image doublee de SCREEN 13 vers le mode 13h : un
  point sur deux ; des deux lignes de l'image, le point qui n'est pas du
  fond (0) : le texte, ecrit avec la police de 8 x 16 sur deux lignes par
  ligne de 320 x 200, reste lisible }
Function Fs13Pel(S,T:LongInt):LongInt;Begin
 If Fb[S]<>0 Then Fs13Pel:=Fb[S]
             Else Fs13Pel:=Fb[T];
End;

Procedure FsFlush13(R1,R2:LongInt);
Var Y,S,T,D,V:LongInt;
Begin
 If R1<0 Then R1:=0;
 If R2>FbH-1 Then R2:=FbH-1;
 For Y:=R1 Div 2 to R2 Div 2 do Begin
  If Y>199 Then Break;
  S:=(FbH-1-2*Y)*FbW;
  T:=S-FbW;
  For D:=0 to 79 do Begin
   V:=Fs13Pel(S+D*8,T+D*8)Or(Fs13Pel(S+D*8+2,T+D*8+2)Shl 8)Or
      (Fs13Pel(S+D*8+4,T+D*8+4)Shl 16)Or(Fs13Pel(S+D*8+6,T+D*8+6)Shl 24);
   If Not(FsShadOk)or(FsSh13[Y*80+D]<>V)Then Begin
    FsPokeL($A0000+Y*320+D*4,V);
    FsSh13[Y*80+D]:=V;
   End;
  End;
 End;
 If(R1=0)and(R2>=FbH-2)Then FsShadOk:=True;
End;

{ texte d'aide (/?) sur la console : #13 = fin de ligne }
Procedure FsText(S:String);
Var I:Integer;
Begin
 For I:=1 to Length(S)do
  If S[I]=#13 Then WriteLn
              Else Write(S[I]);
 WriteLn;
End;

Procedure FsIdeFlush;Forward;

Procedure FsFlushScreen;
Var K,E,R,C:LongInt;Same:Boolean;Cells:Array[0..159]of Byte;
Begin
 If KSes(9,0,0)<>1 Then Begin
  FsMine:=False;
  Exit;
 End;
 If(DispIde)Then K:=0 Else
 If(GxGraph)and(ColMask=255)Then K:=2 Else
 If(GxGraph)or(TxCols<>80)Then Begin
  If FbH>400 Then K:=3 Else K:=1;
 End
  Else
 K:=4;
 E:=KSes(2,0,0);
 If Not(FsMine)or(E<>FsEp)or(K<>FsMode)Then Begin
  { retour dans la session, ou changement d'ecran }
  If(FsVgaOf(K)<>FsVgaOf(FsMode))or(K<>FsMode)and(FsVgaOf(K)=1)or
    (FsVgaOf(K)<>0)and(Not(FsMine)or(E<>FsEp))Then Begin
   FsMode:=K;
   FsSetMode(FsVgaOf(K));
  End;
  FillChar(FsIAt,SizeOf(FsIAt),$FF);
  FillChar(FsShAt,SizeOf(FsShAt),$FF);
  FsCx:=-1;FsCy:=-1;FsCurT:=-1;
  FsMine:=True;FsEp:=E;FsMode:=K;
 End;
 Case K of
  0:Begin
   FsIdeFlush;
   DirtyX1:=-1;
  End;
  1,2,3:Begin
   If(FsPalReq)Then FsPalette;
   If DirtyX1>=0 Then Begin
    If K=2 Then FsFlush13(DirtyY1,DirtyY2)
           Else FsFlush(DirtyY1,DirtyY2);
   End;
   DirtyX1:=-1;
  End;
  Else Begin
   DirtyX1:=-1;
   For R:=0 to TxRows-1 do Begin
    Same:=True;
    For C:=0 to 79 do
     If(TxCh[R,C]<>FsShCh[R,C])or(TxAt[R,C]<>FsShAt[R,C])Then Same:=False;
    If Not(Same)Then Begin
     For C:=0 to 79 do Begin
      Cells[C*2]:=TxCh[R,C];
      Cells[C*2+1]:=TxAt[R,C];
     End;
     Dummy:=VioWrtCellStr(LongInt(@Cells),160,R,0,0);
     Move(TxCh[R],FsShCh[R],80);
     Move(TxAt[R],FsShAt[R],80);
    End;
   End;
   { curseur souligne pendant l'attente d'une touche (INPUT, INKEY$...) }
   If(FsCurWant)Then Begin
    FsCurShape(1);
    FsCurAt(TxY,TxX);
   End
    Else
   FsCurShape(0);
  End;
 End;
End;

{ envoyer a l'ecran ce qui a change depuis le dernier appel ; rien n'est
  montre hors de WM_PAINT quand un menu est ouvert ou que la fenetre
  n'est pas active (PM ne decoupe pas le dessin par les fenetres qui la
  recouvrent) : tout est remontre au retour }
Procedure FlushScreen;
Var Hps,Cap:LongInt;
Begin
 If(FsOn)Then Begin
  FsFlushScreen;
  Exit;
 End;
 If OsClient=0 Then Exit;
 Cap:=WinQueryCapture(HWND_DESKTOP);
 If(MenuUp<>0)and(Cap=0)Then Begin
  Inc(MenuStale);
  If MenuStale>5 Then MenuUp:=0;
 End
  Else
 MenuStale:=0;
 If(MenuUp<>0)or((Cap<>0)and(Cap<>OsClient))or
   (WinQueryActiveWindow(HWND_DESKTOP)<>OsFrame)Then Begin
  WasActive:=0;
  Exit;
 End;
 If WasActive=0 Then Begin
  GTouch(0,0,FbW-1,FbMaxH-1);
  WasActive:=1;
 End;
 If DirtyX1<0 Then Exit;
 Hps:=WinGetPS(OsClient);
 If Hps<>0 Then Begin
  Blit(Hps,DirtyX1,DirtyY1,DirtyX2,DirtyY2);
  Dummy:=WinReleasePS(Hps);
 End;
 DirtyX1:=-1;
End;

{ --- clavier et commandes --- }

Procedure KeyPush(K:LongInt);
Var N:LongInt;
Begin
 N:=(KeyT+1)And 255;
 If N=KeyH Then Exit;
 KeyQ[KeyT]:=K;
 KeyT:=N;
End;

Procedure CmdPush(C:LongInt);
Var N:LongInt;
Begin
 N:=(CmdT+1)And 31;
 If N=CmdH Then Exit;
 CmdQ[CmdT]:=C;
 CmdT:=N;
End;

{ Alt + lettre -> code de balayage du clavier du PC }
Function AltScan(C:Char):LongInt;
Const
 R1:String[10]='QWERTYUIOP';
 R2:String[9]='ASDFGHJKL';
 R3:String[7]='ZXCVBNM';
Begin
 AltScan:=0;
 C:=UpCase(C);
 If Pos(C,R1)>0 Then AltScan:=15+Pos(C,R1);
 If Pos(C,R2)>0 Then AltScan:=29+Pos(C,R2);
 If Pos(C,R3)>0 Then AltScan:=43+Pos(C,R3);
End;

{ touche de PM (WM_CHAR) -> code du BIOS : caractere = Ord, touche
  etendue = 256 + code de balayage ; -1 : touche laissee a PM ; -2 :
  touche prise sans code. Dans l'EDI (IdeKeys) : + 1024 avec Maj sur les
  touches de deplacement, Inser et Suppr, + 2048 pour Ctrl+Inser, 511 :
  Alt enfoncee puis relachee seule (barre de menus) }
Function KeyCode(Mp1,Mp2:LongInt):LongInt;
Var Fl,Ch,Vk,K:LongInt;
Begin
 KeyCode:=-1;
 Fl:=Lo16(Mp1);Ch:=Lo16(Mp2);Vk:=Hi16(Mp2);
 If((Fl And KC_VIRTUALKEY)<>0)and(Vk=VK_ALT)Then Begin
  KeyCode:=-2;
  If(Fl And KC_KEYUP)<>0 Then Begin
   If(AltSolo)and(IdeKeys)Then KeyCode:=511;
   AltSolo:=False;
  End
   Else
  AltSolo:=True;
  Exit;
 End;
 If(Fl And KC_KEYUP)<>0 Then Exit;
 AltSolo:=False;
 K:=-1;
 If(Fl And KC_VIRTUALKEY)<>0 Then Begin
  Case Vk of
   VK_BREAK,VK_PAUSE:If(Fl And KC_CTRL)<>0 Then K:=3;
   VK_ESC:K:=27;
   VK_NEWLINE,VK_ENTER:K:=13;
   VK_BACKSPACE:K:=8;
   VK_TAB:If(Fl And KC_SHIFT)<>0 Then K:=256+15 Else K:=9;
   VK_BACKTAB:K:=256+15;
   VK_UP:K:=256+72;
   VK_DOWN:K:=256+80;
   VK_LEFT:If(Fl And KC_CTRL)<>0 Then K:=256+115 Else K:=256+75;
   VK_RIGHT:If(Fl And KC_CTRL)<>0 Then K:=256+116 Else K:=256+77;
   VK_HOME:If(Fl And KC_CTRL)<>0 Then K:=256+119 Else K:=256+71;
   VK_END:If(Fl And KC_CTRL)<>0 Then K:=256+117 Else K:=256+79;
   VK_PAGEUP:K:=256+73;
   VK_PAGEDOWN:K:=256+81;
   VK_INSERT:K:=256+82;
   VK_DELETE:K:=256+83;
  End;
  If(IdeKeys)and(K>256)and(Vk<>VK_TAB)and(Vk<>VK_BACKTAB)Then Begin
   If(Fl And KC_SHIFT)<>0 Then K:=K+1024 Else
   If(Vk=VK_INSERT)and((Fl And KC_CTRL)<>0)Then K:=K+2048;
  End;
  If(Vk>=VK_F1)and(Vk<=VK_F1+9)and((Fl And(KC_ALT Or KC_CTRL))=0)Then Begin
   If(Fl And KC_SHIFT)<>0 Then K:=256+84+Vk-VK_F1
                          Else K:=256+59+Vk-VK_F1;
  End;
   { Maj+F4 et Maj+F5 : PMWIN lit leurs codes etendus (57h, 58h) comme
     ceux de F11 et F12 ; avec Maj, ce sont Maj+F4 et Maj+F5 }
  If((Vk=VK_F1+10)or(Vk=VK_F1+11))and((Fl And KC_SHIFT)<>0)and
    ((Fl And(KC_ALT Or KC_CTRL))=0)Then K:=256+84+Vk-VK_F1-7;
 End;
 If(K<0)and((Fl And KC_ALT)<>0)and(Ch>0)and(Ch<256)Then Begin
  If AltScan(Chr(Ch))>0 Then K:=256+AltScan(Chr(Ch));
 End
  Else
 If(K<0)and((Fl And KC_CHAR)<>0)and(Ch>0)and(Ch<256)Then Begin
  K:=Ch;
  If((Fl And KC_CTRL)<>0)and(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then
   K:=Ord(UpCase(Chr(Ch)))-64;
 End;
 If(K<0)and((Fl And KC_CTRL)<>0)and((Fl And KC_ALT)=0)and(Ch>0)and(Ch<256)Then
  If(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then K:=Ord(UpCase(Chr(Ch)))-64;
 KeyCode:=K;
End;

{ procedure de la zone client }
Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,K,X,Y,Ch:LongInt;Rc:Array[0..3]of LongInt;
Begin
 ClientProc:=0;
 Case Msg of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,LongInt(@Rc));
   Blit(Hps,0,0,FbW-1,FbMaxH-1);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin
    KeyPush(K);
    ClientProc:=1;
   End
    Else
   If K=-2 Then ClientProc:=1
           Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON2DOWN:Begin
   Dummy:=WinSetFocus(HWND_DESKTOP,H);
    { clic dans l'EDI : $10000 + ligne * 256 + colonne }
   If(IdeKeys)and(DispIde)and(Msg=WM_BUTTON1DOWN)Then Begin
    X:=Lo16(Mp1);Y:=Hi16(Mp1);
    If IdeRows>25 Then Ch:=8 Else Ch:=16;
    Y:=(ClientH-1-Y)Div Ch;
    X:=X Div 8;
    If(X>=0)and(X<80)and(Y>=0)and(Y<IdeRows)Then KeyPush($10000+Y*256+X);
   End;
   ClientProc:=1;
  End;
  WM_COMMAND:CmdPush(Lo16(Mp1));
  WM_CLOSE:CmdPush(CM_EXIT);
  Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ cadre : F10 (accelerateur du systeme de PM) reste la touche F10 }
Function FrameProc(H,Msg,Mp1,Mp2:LongInt):LongInt;Begin
 If(Msg=WM_SYSCOMMAND)and(Lo16(Mp1)=SC_APPMENU)Then Begin
  KeyPush(256+68);
  FrameProc:=0;
 End
  Else
 FrameProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
End;

Procedure PmCommands;Forward;

{ plein ecran : touches de KbdCharIn (sans attente) -> codes de KeyCode
  (caractere, 256 + code de balayage ; dans l'EDI + 1024 avec Maj sur
  les touches de deplacement, 2048 + Ctrl+Inser, 511 : Alt seule) ;
  Ctrl+Break (Ctrl+Pause), que KBDCALLS ne rend pas, est lu dans
  l'indicateur du noyau (KrnKbdCtl 11) et donne Ctrl+C ; souris :
  MouReadEventQue (un clic du bouton 1 dans l'EDI : $10000 + ligne * 256
  + colonne, comme dans la fenetre de PM) }
Procedure FsPoll;
Var Ki:Array[0..15]of Byte;Ev:Array[0..7]of Word;
 Ch,Sc,St,K,W:LongInt;Got3,Sh,B:Boolean;
Begin
 Got3:=False;St:=0;
 Repeat
  FillChar(Ki,SizeOf(Ki),0);
  Dummy:=KbdCharIn(LongInt(@Ki),1,0);
  St:=Ki[4]+Ki[5]*256;
  If(Ki[2]And $40)<>0 Then Begin
   { une touche frappee pendant que Alt est enfoncee (Alt+F...) : la
     barre de menus ne s'ouvrira pas au relachement de Alt }
   If((St And 8)<>0)Then Begin
    FsAltDown:=True;
    FsAltOther:=True;
   End
    Else
   If(FsAltDown)Then FsAltOther:=True;
   Ch:=Ki[0];Sc:=Ki[1];Sh:=(St And 3)<>0;
   K:=-1;
   If((Ch=0)or(Ch=$E0))and(Sc<>0)Then K:=256+Sc
    Else
   If(Sh)and(IdeKeys)and(Sc>=71)and(Sc<=83)and(Sc<>74)and(Sc<>76)and(Sc<>78)and
     (((Ch>=48)and(Ch<=57))or(Ch=46))Then K:=256+Sc      { Maj + pave numerique }
    Else
   If Ch<>0 Then Begin
    If Ch=3 Then Got3:=True;
    K:=Ch;
   End;
   If(K>256)and(IdeKeys)Then Begin
    Sc:=K-256;
    If Sc=$92 Then K:=256+82+2048           { Ctrl+Inser : copier }
     Else
    If Sc=$93 Then K:=256+83                { Ctrl+Suppr }
     Else
    If(Sh)and(Sc>=71)and(Sc<=83)and(Sc<>74)and(Sc<>76)and(Sc<>78)Then K:=K+1024;
   End;
   If(K>=0)and(K<>256+$46)Then KeyPush(K);
  End;
 Until(Ki[2]And $40)=0;
 { Alt enfoncee puis relachee seule : barre de menus (comme sous le DOS) }
 If(St And 8)<>0 Then Begin
  If Not(FsAltDown)Then Begin
   FsAltDown:=True;
   FsAltOther:=False;
  End;
 End
  Else
 If(FsAltDown)Then Begin
  FsAltDown:=False;
  If Not(FsAltOther)and(IdeKeys)Then KeyPush(511);
 End;
 If(Got3)Then Dummy:=KKbdCtl(11,1)
  Else
 If KKbdCtl(11,0)<>0 Then KeyPush(3);
 If FsMou<>0 Then
  Repeat
   FillChar(Ev,SizeOf(Ev),0);
   W:=0;
   If MouReadEventQue(LongInt(@Ev),LongInt(@W),FsMou)<>0 Then Break;
   If(Ev[0]=0)and(Ev[1]=0)and(Ev[2]=0)Then Break;    { file vide }
   B:=(Ev[0]And 6)<>0;
   If(B)and Not(FsBtn)and(IdeKeys)and(DispIde)and(Ev[3]<IdeRows)and(Ev[4]<80)Then
    KeyPush($10000+Ev[3]*256+Ev[4]);
   FsBtn:=B;
  Until False;
End;

Procedure PumpMessages;Begin
 If(FsOn)Then Begin
  FsPoll;
  If(CmdH<>CmdT)and Not(PmBusy)Then PmCommands;
  LastPump:=MsNow;
  Exit;
 End;
 While WinPeekMsg(OsHab,LongInt(@Qmsg),0,0,0,PM_REMOVE)<>0 do Begin
  If Qmsg[1]=WM_QUIT Then CmdPush(CM_EXIT)
                     Else Dummy:=WinDispatchMsg(OsHab,LongInt(@Qmsg));
 End;
 If(CmdH<>CmdT)and Not(PmBusy)Then PmCommands;
 LastPump:=MsNow;
End;

{ pendant l'execution : la main est rendue a PM toutes les 40 ms }
Procedure PmIdle;
Var T:LongInt;
Begin
 T:=MsNow;
 If(T-LastPump>=40)or(T<LastPump)Then Begin
  FlushScreen;
  Dummy:=DosSleep(0);
  PumpMessages;
 End;
End;

Function KeyPressed:Boolean;Begin
 PmIdle;
 KeyPressed:=(KeyH<>KeyT)or(PendScan>=0);
End;

{ touche etendue : #0 puis le code de balayage ; curseur clignotant
  pendant l'attente }
Function ReadKey:Char;
Var K,T0,T:LongInt;
Begin
 If PendScan>=0 Then Begin
  ReadKey:=Chr(PendScan);
  PendScan:=-1;
  Exit;
 End;
 CurOn:=0;
 T0:=MsNow-1000;
 FsCurWant:=True;
 While KeyH=KeyT do Begin
  T:=MsNow;
  If(T-T0>=300)or(T<T0)Then Begin
   ToggleCursor;
   T0:=T;
  End;
  FlushScreen;
  PumpMessages;
  If KeyH=KeyT Then Dummy:=DosSleep(20);
 End;
 If CurOn<>0 Then ToggleCursor;
 FsCurWant:=False;
 K:=KeyQ[KeyH];
 KeyH:=(KeyH+1)And 255;
 If K>=256 Then Begin
  PendScan:=K-256;
  ReadKey:=#0;
 End
  Else
 ReadKey:=Chr(K);
End;

Procedure Delay(Ms:Word);
Var T0,T:LongInt;
Begin
 T0:=MsNow;
 Repeat
  FlushScreen;
  PumpMessages;
  T:=MsNow-T0;
  If T<0 Then Break;
  If T<Ms Then Begin
   If Ms-T>20 Then Dummy:=DosSleep(20)
              Else Dummy:=DosSleep(Ms-T);
  End;
 Until MsNow-T0>=Ms;
End;

{ son : onde carree de F Hz pendant D ms (MDM.DLL, sinon haut-parleur) }
Procedure PmTone(F,D:LongInt);
Var N,K,Half,Ch:LongInt;
Begin
 If D<=0 Then Exit;
 If(F<37)or(F>32767)Then Begin
  Delay(D);
  Exit;
 End;
 While D>0 do Begin
  Ch:=D;
  If Ch>2000 Then Ch:=2000;
  If SndOk<>2 Then Begin
   N:=11025*Ch Div 1000;
   If N>SizeOf(SndBuf)Then N:=SizeOf(SndBuf);
   Half:=11025 Div(2*F);
   If Half<1 Then Half:=1;
   For K:=0 to N-1 do
    If((K Div Half)And 1)=0 Then SndBuf[K]:=128+48 Else SndBuf[K]:=128-48;
   If MdmPlay(LongInt(@SndBuf),N,11025,8,1)=0 Then SndOk:=1
    Else SndOk:=2;
  End;
  If SndOk=2 Then Begin
   If Ch>300 Then Dummy:=DosBeep(F,300)
             Else Dummy:=DosBeep(F,Ch);
   If Ch>300 Then Delay(Ch-300);
  End
   Else
  Delay(Ch);
  D:=D-Ch;
 End;
 If SndOk=1 Then Dummy:=MdmStop;
End;

{ --- boites de message --- }

Function PmBox(Title,Txt:String;Fl:LongInt):LongInt;Begin
 FlushScreen;
 PutZ(LongInt(@TxtBuf),Txt);
 PmBox:=WinMessageBox(HWND_DESKTOP,OsFrame,LongInt(@TxtBuf),OsZ(Title),0,Fl Or MB_MOVEABLE);
End;

Procedure SetTitle(S:String);Begin
 If(S=OsTitle)or(OsFrame=0)Then Exit;
 OsTitle:=S;
 Dummy:=WinSetWindowText(OsFrame,OsZ(S));
End;

{ fenetre principale : zone client de 640 x 400 (EDI) }
Procedure OpenWindow;
Var Fl,W,H,X,Y,Sw,Sh:LongInt;Rc:Array[0..3]of LongInt;
Begin
 OsHab:=WinInitialize(0);
 OsHmq:=WinCreateMsgQueue(OsHab,64);
 Dummy:=WinRegisterClass(OsHab,OsZ('QBASIC'),LongInt(@ClientProc),0,0);
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsClient:=0;
 OsFrame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('QBASIC'),
   OsZ2('Zero QBasic'),0,0,0,LongInt(@OsClient));
 OsTitle:='Zero QBasic';
 Dummy:=WinSubclassWindow(OsFrame,LongInt(@FrameProc));
 DispIde:=True;
 ClientH:=IdeH;
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=FbW;Rc[3]:=IdeH;
 Dummy:=WinCalcFrameRect(OsFrame,LongInt(@Rc),0);
 W:=Rc[2]-Rc[0];H:=Rc[3]-Rc[1];
 Sw:=WinQuerySysValue(HWND_DESKTOP,20);Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 X:=(Sw-W)Div 2;Y:=(Sh-H)Div 2;
 If X<0 Then X:=0;
 If Y<0 Then Y:=Sh-H;
 Dummy:=WinSetWindowPos(OsFrame,HWND_TOP,X,Y,W,H,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy:=WinSetFocus(HWND_DESKTOP,OsClient);
 LastPump:=MsNow;
End;

{ commandes de PM : fermeture de la fenetre (menu du systeme, Alt+F4) ;
  un programme en cours est d'abord interrompu (Ctrl+Pause), puis l'EDI
  demande s'il faut enregistrer }
Procedure PmCommands;
Var C:LongInt;
Begin
 PmBusy:=True;
 While CmdH<>CmdT do Begin
  C:=CmdQ[CmdH];
  CmdH:=(CmdH+1)And 31;
  If C=CM_EXIT Then Begin
   PmQuitReq:=True;
   If(IdeRun)Then KeyPush(3)
             Else KeyPush(510);
  End;
 End;
 PmBusy:=False;
End;

{ imprimante (LPRINT, Fichier -> Imprimer) : fichier QBASIC.PRN du
  repertoire courant }
Procedure LstNeed;Begin
 If(LstOpen)Then Exit;
 Assign(Lst,'QBASIC.PRN');
 {$I-}Append(Lst);{$I+}
 If IoResult<>0 Then Begin
  {$I-}Rewrite(Lst);{$I+}
  If IoResult<>0 Then Exit;
 End;
 LstOpen:=True;
End;


 { Utilitaires }
Procedure Err(N:Integer);Begin
 If ErrCode=0 Then ErrCode:=N;
End;

Procedure SynErr;Begin
 Err(2);
End;

Function Alloc(Size:Word):Pointer;
Var
 P:Pointer;
Begin
 
 GetMem(P,Size);
 Alloc:=P;
End;

Function IntToStr(L:LongInt):String;
Var
 S:String;
Begin
 Str(L,S);
 IntToStr:=S;
End;

Function Rep(C:Char;N:Integer):String;
Var
 S:String;
Begin
 If N<0 Then N:=0;
 If N>255 Then N:=255;
 S[0]:=Chr(N);
 FillChar(S[1],N,C);
 Rep:=S;
End;

Procedure Order(Var A,B:Integer);
Var
 T:Integer;
Begin
 If A>B Then Begin
  T:=A;
  A:=B;
  B:=T;
 End;
End;

Function NumBase(L:LongInt;B:Integer):String;
Var
 S:String;
Begin
 S:='';
 Repeat
  S:=MsgDigits[L mod B+1]+S;
  L:=L div B;
 Until L=0;
 NumBase:=S;
End;

Function LTrim(S:String):String;
Var
 I:Integer;
Begin
 I:=1;
 While(I<=Length(s))and(S[I] in [#9,' '])do Inc(I);
 Delete(S,1,I-1);
 LTrim:=S;
End;

Function RTrim(S:String):String;
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]in[#9,' '])do Dec(I);
 S[0]:=Chr(I);
 RTrim:=S;
End;

Function StrToUpper(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do S[I]:=UpCase(S[I]);
 StrToUpper:=S;
End;

Function Pow10(E:Integer):Double;
Var
 R:Double;
 I:Integer;
Begin
 R:=1;
 For I:=1 to Abs(E)do R:=R*10;
 If E<0 Then Pow10:=1/R
        Else Pow10:=R;
End;

Function RoundI(X:Double):LongInt;Begin
 If X>=0 Then RoundI:=Trunc(X+0.5)
         Else RoundI:=-Trunc(0.5-X);
End;

Function Sng(X:Double):Double;
Var
 S:Single;
Begin
 S:=X;
 Sng:=S;
End;

Function CInt(X:Double):Integer;Begin
 If(X<=-32768.5)or(X>=32767.5)Then Begin
  Err(6);
  CInt:=0;
 End
  Else
 CInt:=RoundI(X);
End;

 { Analyse du texte de la ligne courante }
Function Cur:Char;Begin
 If CurrPos<=Length(CurrLine)Then Cur:=CurrLine[CurrPos]
                             Else Cur:=#0;
End;

Procedure SkipSp;Begin
 While(CurrPos<=Length(CurrLine))and(CurrLine[CurrPos]in[' ',#9])do Inc(CurrPos);
End;

Function NextCh:Char;Begin
 SkipSp;
 NextCh:=Cur;
End;

Function TokAt(P:Integer):Integer;
Var
 C:Char;
Begin
 TokAt:=0;
 If P<=Length(CurrLine)Then Begin
  C:=CurrLine[P];
  If C=#$FF Then Begin
   If P<Length(CurrLine)Then TokAt:=Ord(CurrLine[P+1]);
  End
   Else
  If C>=#$81 Then TokAt:=Ord(C)-$80;
 End;
End;

Function PeekTok:Integer;Begin
 SkipSp;
 PeekTok:=TokAt(CurrPos);
End;

Procedure SkipTok;Begin
 If Cur=#$FF Then Inc(CurrPos,2)
             Else Inc(CurrPos);
End;

Function AcceptTok(T:Integer):Boolean;Begin
 AcceptTok:=False;
 If PeekTok=T Then Begin
  SkipTok;
  AcceptTok:=True;
 End;
End;

Procedure ExpectTok(T:Integer);Begin
 If Not AcceptTok(T)Then SynErr;
End;

Function Accept(C:Char):Boolean;Begin
 Accept:=False;
 If NextCh=C Then Begin
  Inc(CurrPos);
  Accept:=True;
 End;
End;

Procedure Expect(C:Char);Begin
 If Not Accept(C)Then SynErr;
End;

Function IsDigit:Boolean;Begin
 IsDigit:=NextCh in['0'..'9'];
End;

Function EndOfStmt:Boolean;
Var
 C:Char;
Begin
 C:=NextCh;
 EndOfStmt:=(C=#0)or(C=':')or(C='''')or(TokAt(CurrPos)=kELSE);
End;

Function TokStr(K:Integer):String;Begin
 If K<=126 Then TokStr:=Chr($80+K)
           Else TokStr:=#$FF+Chr(K);
End;

Procedure SkipString;Begin
 Repeat
  Inc(CurrPos);
 Until(CurrPos>Length(CurrLine))or(CurrLine[CurrPos]='"');
 Inc(CurrPos);
End;

 { Avance jusqu'a la fin d'un DATA (':' hors guillemets) }
Procedure SkipData;
Var
 Q:Boolean;
Begin
 Q:=False;
 While CurrPos<=Length(CurrLine)do Begin
  If CurrLine[CurrPos]='"'Then Q:=Not Q Else
  If(CurrLine[CurrPos]=':')and Not Q Then Exit;
  Inc(CurrPos);
 End;
End;

 { Avance jusqu'a la fin de l'instruction courante }
Procedure SkipStmt;
Var
 C:Char;
Begin
 While CurrPos<=Length(CurrLine)do Begin
  C:=CurrLine[CurrPos];
  If C='"'Then SkipString Else
  If(C=':')or(C='''')or(TokAt(CurrPos)=kELSE)Then Exit Else
  If C=#$FF Then Inc(CurrPos,2)
            Else Inc(CurrPos);
 End;
End;

 { Lecture d'un nom de variable (avec son suffixe de type) }
Procedure ReadName(Var K:TKey);
Var
 T:Char;
Begin
 K:='';
 SkipSp;
 While(CurrPos<=Length(CurrLine))and(CurrLine[CurrPos]in['A'..'Z','0'..'9','.'])do Begin
  If Length(K)<40 Then K:=K+CurrLine[CurrPos];
  Inc(CurrPos);
 End;
 T:=Cur;
 If T in['%','!','#','$']Then Inc(CurrPos)
                         Else T:=DefT[K[1]];
 K:=K+T;
End;

Function ParseLineNum:Word;
Var
 L:LongInt;
Begin
 L:=0;
 ParseLineNum:=0;
 If Not IsDigit Then Begin
  SynErr;
  Exit;
 End;
 While Cur in['0'..'9']do Begin
  If L<100000 Then L:=L*10+Ord(Cur)-48;
  Inc(CurrPos);
 End;
 If L>65529 Then SynErr
            Else ParseLineNum:=L;
End;

 { Gestion de la liste des lignes du programme }
Function FindLine(N:Word;Var I:Integer):Boolean;
Var
 L,H,M:Integer;
Begin
 FindLine:=False;
 L:=1;
 H:=NumberLine;
 While L<=H do Begin
  M:=(L+H)shr 1;
  If PA[M]^.Num=N Then Begin
   I:=M;
   FindLine:=True;
   Exit;
  End;
  If PA[M]^.Num<N Then L:=M+1
                  Else H:=M-1;
 End;
 I:=L;
End;

Function LineSize(P:PLine):Word;Begin
 LineSize:=SizeOf(TLine)-255+Length(P^.Text);
End;

Procedure RemoveLine(I:Integer);
Var
 J:Integer;
Begin
 ProgDirty:=True;
 FreeMem(PA[I],LineSize(PA[I]));
 For J:=I to NumberLine-1 do PA[J]:=PA[J+1];
 Dec(NumberLine);
End;

Procedure StoreLine(N:Word;Const T:String);
Var
 I,J:Integer;
 P:PLine;
Begin
 ProgDirty:=True;
 If FindLine(N,I)Then RemoveLine(I);
 If T=''Then Exit;
 If NumberLine>=MaxLine Then Begin
  Err(7);
  Exit;
 End;
 P:=Alloc(SizeOf(TLine)-255+Length(T));
 If P=NIL Then Exit;
 P^.Num:=N;
 P^.Text:=T;
 For J:=NumberLine downto I do PA[J+1]:=PA[J];
 PA[I]:=P;
 Inc(NumberLine);
End;

Procedure LoadLine(P:Integer);Begin
 If P=0 Then CurrLine:=DirectLine
        Else CurrLine:=PA[P]^.Text;
 CurrLinePtr:=P;
End;

 { ==================================================================== }
 { QBasic : mots, etiquettes, portee des noms                            }
 { ==================================================================== }

 { Nom (lettres, chiffres, points) a la position courante, sans avancer }
Function PeekName:String;
Var
 P:Integer;
 W:String;
Begin
 SkipSp;
 W:='';
 P:=CurrPos;
 If(P<=Length(CurrLine))and(CurrLine[P]in['A'..'Z'])Then
  While(P<=Length(CurrLine))and(CurrLine[P]in['A'..'Z','0'..'9','.'])do Begin
   If Length(W)<40 Then W:=W+CurrLine[P];
   Inc(P);
  End;
 PeekName:=W;
End;

 { Mot de l'instruction (sans suffixe de type) a la position courante }
Function PeekWord:String;
Var
 W:String;
 P:Integer;
Begin
 W:=PeekName;
 P:=CurrPos+Length(W);
 If(W<>'')and(P<=Length(CurrLine))and(CurrLine[P]in['$','%','!','#','&'])Then W:='';
 PeekWord:=W;
End;

Function AcceptWord(Const W:String):Boolean;Begin
 AcceptWord:=False;
 If PeekWord=W Then Begin
  Inc(CurrPos,Length(W));
  AcceptWord:=True;
 End;
End;

 { Le mot de longueur N a la position courante est-il suivi de '=' ? }
Function AssignAfter(N:Integer):Boolean;
Var
 P:Integer;
Begin
 P:=CurrPos+N;
 If(P<=Length(CurrLine))and(CurrLine[P]in['$','%','!','#','&'])Then Inc(P);
 While(P<=Length(CurrLine))and(CurrLine[P]in[' ',#9])do Inc(P);
 AssignAfter:=(P<=Length(CurrLine))and(CurrLine[P]='=');
End;

 { Etiquette (nom ou numero) -> ligne du programme ; '0' -> 0 }
Function FindLabel(Const W:String):Integer;
Var
 I:Integer;
Begin
 FindLabel:=0;
 For I:=1 to NLabel do If LbName[I]=W Then Begin
  FindLabel:=LbLine[I];
  Exit;
 End;
End;

Function ParseLabel:Word;
Var
 W:String;
 I:Integer;
 Zero:Boolean;
Begin
 ParseLabel:=0;
 SkipSp;
 W:='';
 If Cur in['0'..'9']Then Begin
  Zero:=True;
  While Cur in['0'..'9']do Begin
   If Cur<>'0'Then Zero:=False;
   If Not((W='')and(Cur='0'))Then W:=W+Cur;
   Inc(CurrPos);
  End;
  If(Zero)Then Exit;
 End
  Else
 If Cur in['A'..'Z']Then Begin
  While Cur in['A'..'Z','0'..'9','.']do Begin
   If Length(W)<40 Then W:=W+Cur;
   Inc(CurrPos);
  End;
 End
  Else
 Begin
  SynErr;
  Exit;
 End;
 I:=FindLabel(W);
 If I=0 Then Err(8)
        Else ParseLabel:=I;
End;

 { Etiquette facultative (RETURN, RESUME, RESTORE) }
Function LabelNext:Boolean;Begin
 LabelNext:=NextCh in['0'..'9','A'..'Z'];
End;

Function FindProc(Const W:String):Integer;
Var
 I:Integer;
Begin
 FindProc:=0;
 If W=''Then Exit;
 For I:=1 to NProc do If Procs[I].Name=W Then Begin
  FindProc:=I;
  Exit;
 End;
End;

 { Type d'une procedure (FUNCTION) : suffixe ou DEFtype }
Function ProcType(I:Integer):Char;Begin
 If Procs[I].Sfx<>' 'Then ProcType:=Procs[I].Sfx
                     Else ProcType:=DefT[Procs[I].Name[1]];
End;

Function FindType(Const W:String):Integer;
Var
 I:Integer;
Begin
 FindType:=0;
 For I:=1 to NType do If TyName[I]=W Then Begin
  FindType:=I;
  Exit;
 End;
End;

 { INTEGER, LONG, SINGLE, DOUBLE, STRING -> caractere de type }
Function TypeCode(Const W:String):Char;Begin
 If W='INTEGER'Then TypeCode:='%' Else
 If W='LONG'Then TypeCode:='&' Else
 If W='SINGLE'Then TypeCode:='!' Else
 If W='DOUBLE'Then TypeCode:='#' Else
 If W='STRING'Then TypeCode:='$'
              Else TypeCode:=' ';
End;

 { Cle de rangement : LONG est range en double precision (X&#) }
Function TKeyOf(Const B:String;T:Char):TKey;Begin
 If T='&'Then TKeyOf:=B+'&#'
         Else TKeyOf:=B+T;
End;

 { Type declare (AS) d'un nom dans la procedure courante ou le module }
Function DeclIdx(Const B:String):Integer;
Var
 I:Integer;
Begin
 DeclIdx:=0;
 For I:=DcTop downto 1 do
  If((DcFr[I]=FrDepth)or(DcFr[I]=0))and(DcName[I]=B)Then Begin
   DeclIdx:=I;
   Exit;
  End;
End;

Function DeclType(Const B:String):Char;
Var
 I:Integer;
Begin
 I:=DeclIdx(B);
 If I=0 Then DeclType:=' '
        Else DeclType:=DcT[I];
End;

Procedure AddDecl(Const B:String;T:Char;Ty:Integer);Begin
 If DcTop>=MaxDecl Then Begin
  Err(7);
  Exit;
 End;
 Inc(DcTop);
 DcName[DcTop]:=B;
 DcT[DcTop]:=T;
 DcFr[DcTop]:=FrDepth;
 DcTy[DcTop]:=Ty;
End;

 { SHARED (Kind 1) ou STATIC (Kind 2) dans la procedure courante ;
   au niveau du module : DIM SHARED et CONST }
Procedure AddShared(Const B:String;Kind:Byte);Begin
 If ShTop>=MaxShared Then Begin
  Err(7);
  Exit;
 End;
 Inc(ShTop);
 ShName[ShTop]:=B;
 ShFr[ShTop]:=FrDepth;
 ShKind[ShTop]:=Kind;
End;

 { Lecture d'un nom : B sans suffixe, T son type (suffixe, AS, DEFtype) }
Procedure ReadVBase(Var B:String;Var T:Char);
Var
 C:Char;
Begin
 B:='';
 SkipSp;
 While(CurrPos<=Length(CurrLine))and(CurrLine[CurrPos]in['A'..'Z','0'..'9','.'])do Begin
  If Length(B)<37 Then B:=B+CurrLine[CurrPos];
  Inc(CurrPos);
 End;
 If B=''Then B:='A';
 C:=Cur;
 If C in['%','!','#','$','&']Then Begin
  T:=C;
  Inc(CurrPos);
 End
  Else
 Begin
  T:=DeclType(B);
  If T=' 'Then T:=DefT[B[1]];
 End;
End;

 { Nom de variable -> cle selon la portee : variable locale d'un SUB ou
   d'une FUNCTION (prefixe de la trame), SHARED, STATIC, DIM SHARED }
Function ScopeKey(Const B:String;Const K:TKey):TKey;
Var
 I,L:Integer;
Begin
 ScopeKey:=K;
 If FrDepth=0 Then Exit;
 With Frames[FrDepth]do Begin
  If(IsFunc)and(B=Procs[Proc].Name)Then Begin
   ScopeKey:=Chr(FrDepth)+K;
   Exit;
  End;
  For I:=ShTop downto 1 do Begin
   L:=Length(ShName[I]);
   If(ShName[I]=B)or((Length(B)>L)and(B[L+1]='.')and(Copy(B,1,L)=ShName[I]))Then Begin
    If ShFr[I]=FrDepth Then Begin
     If ShKind[I]=2 Then ScopeKey:=#$7F+Chr(Proc)+K;
     Exit;
    End;
    If ShFr[I]=0 Then Exit;
   End;
  End;
  ScopeKey:=Pfx+K;
 End;
End;

 { Parametre passe par reference (alias de la variable de l'appelant) }
Function FindAlias(Const K:TKey;IsA:Boolean):Pointer;
Var
 I:Integer;
Begin
 FindAlias:=NIL;
 If FrDepth=0 Then Exit;
 For I:=AlTop downto 1 do Begin
  If AlFr[I]<FrDepth Then Exit;
  If(AlFr[I]=FrDepth)and(AlArr[I]=IsA)and(AlKey[I]=K)Then Begin
   FindAlias:=AlP[I];
   Exit;
  End;
 End;
End;

Procedure AddAlias(Const K:TKey;P:Pointer;IsA:Boolean);Begin
 If AlTop>=MaxAlias Then Begin
  Err(7);
  Exit;
 End;
 Inc(AlTop);
 AlKey[AlTop]:=K;
 AlP[AlTop]:=P;
 AlArr[AlTop]:=IsA;
 AlFr[AlTop]:=FrDepth;
End;

 { Conversion en jetons (comme le " cruncher " du GW-BASIC) }
Function MatchKW(Const S:String;I:Integer;Var L:Integer):Integer;
Var
 K,J,N:Integer;
 C:Char;
Begin
 MatchKW:=0;
 If(I+3<Length(S))and(UpCase(S[I])='G')and(UpCase(S[I+1])='O')and(S[I+2]=' ')Then Begin
  J:=I+2;
  While(J<Length(S))and(S[J]=' ')do Inc(J);
  C:=UpCase(S[J+1]);
  If(UpCase(S[J])='T')and(C='O')Then K:=kGOTO Else
  If(UpCase(S[J])='S')and(C='U')and(UpCase(S[J+2])='B')Then K:=kGOSUB
                                                       Else K:=0;
  If K>0 Then Begin
   If K=kGOTO Then L:=J+2-I
              Else L:=J+3-I;
   MatchKW:=K;
   Exit;
  End;
 End;
 For K:=1 to NK do Begin
  N:=Length(KW[K]);
  If(N>0)and(I+N-1<=Length(S))Then Begin
   J:=1;
   While(J<=N)and(UpCase(S[I+J-1])=KW[K][J])do Inc(J);
   If J>N Then Begin
    If(KW[K][N]='(')or(K=kFN)or(K=kUSR)or(I+N>Length(S))or
      Not(UpCase(S[I+N])in['A'..'Z','0'..'9','.'])Then Begin
     L:=N;
     MatchKW:=K;
     Exit;
    End;
   End;
  End;
 End;
End;

Function Crunch(Const S:String):String;
Var
 R:String;
 I,K,L:Integer;
 C:Char;
 InQ,Lit,DataM:Boolean;
Begin
 R:='';
 I:=1;
 InQ:=False;
 Lit:=False;
 DataM:=False;
 While I<=Length(S)do Begin
  C:=S[I];
  If Lit Then R:=R+C Else
  If C='"'Then Begin
   InQ:=Not InQ;
   R:=R+C;
  End
   Else
  If InQ Then R:=R+C Else
  If DataM Then Begin
   R:=R+C;
   If C=':'Then DataM:=False;
  End
   Else
  If C=''''Then Begin
   Lit:=True;
   R:=R+C;
  End
   Else
  If C='?'Then R:=R+TokStr(kPRINT) Else
  If UpCase(C)in['A'..'Z']Then Begin
   K:=MatchKW(S,I,L);
   If K>0 Then Begin
    R:=R+TokStr(K);
    Inc(I,L);
    If K=kREM Then Lit:=True;
    If K=kDATA Then DataM:=True;
    Continue;
   End;
   While(I<=Length(S))and(UpCase(S[I])in['A'..'Z','0'..'9','.'])do Begin
    R:=R+UpCase(S[I]);
    Inc(I);
   End;
   Continue;
  End
   Else
  If C in['0'..'9','.']Then Begin
   While(I<=Length(S))and(S[I]in['0'..'9','.'])do Begin
    R:=R+S[I];
    Inc(I);
   End;
   If(I<Length(S))and(UpCase(S[I])in['E','D'])and(S[I+1]in['0'..'9','+','-'])Then Begin
    R:=R+UpCase(S[I])+S[I+1];
    Inc(I,2);
    While(I<=Length(S))and(S[I]in['0'..'9'])do Begin
     R:=R+S[I];
     Inc(I);
    End;
   End;
   Continue;
  End
   Else
  If C='&'Then Begin
   R:=R+C;
   Inc(I);
   While(I<=Length(S))and(UpCase(S[I])in['0'..'9','A'..'F','H','O'])do Begin
    R:=R+UpCase(S[I]);
    Inc(I);
   End;
   Continue;
  End
   Else
  If C<#$80 Then R:=R+C;
  Inc(I);
 End;
 Crunch:=R;
End;

 { Conversion inverse pour LIST/SAVE }
Function Detok(Const S:String):String;
Var
 R:String;
 I,T:Integer;
 C:Char;
 InQ,Lit,DataM:Boolean;
Begin
 R:='';
 I:=1;
 InQ:=False;
 Lit:=False;
 DataM:=False;
 While I<=Length(S)do Begin
  C:=S[I];
  If Lit Then R:=R+C Else
  If C='"'Then Begin
   InQ:=Not InQ;
   R:=R+C;
  End
   Else
  If InQ Then R:=R+C Else
  If DataM Then Begin
   R:=R+C;
   If C=':'Then DataM:=False;
  End
   Else
  If C=''''Then Begin
   Lit:=True;
   R:=R+C;
  End
   Else
  If C>=#$81 Then Begin
   If C=#$FF Then Begin
    Inc(I);
    T:=Ord(S[I]);
   End
    Else
   T:=Ord(C)-$80;
   If T<=NK Then R:=R+KW[T];
   If T=kREM Then Lit:=True;
   If T=kDATA Then DataM:=True;
  End
   Else
  R:=R+C;
  Inc(I);
 End;
 Detok:=R;
End;

 { Sortie vers l'ecran, l'imprimante ou un fichier }
Procedure GrScroll;
Var
 N:LongInt;
Begin
 N:=16*FbW;
 Move(Fb[0],Fb[N],FbH*FbW-N);
 FillChar(Fb[0],N,0);
 GTouch(0,0,FbW-1,FbH-1);
End;

Procedure GrNewLine;Begin
 GCol:=0;
 If GRow<GRows-1 Then Inc(GRow)
                 Else GrScroll;
End;

Procedure GrOut(Const S:String);
Var
 I,CW,CH:Integer;
Begin
 CW:=(GetMaxX+1)div ScrW;
 CH:=(GetMaxY+1)div GRows;
 For I:=1 to Length(S)do Begin
  If S[I]=#13 Then GrNewLine Else
  If S[I]>=' 'Then Begin
   If GCol>=ScrW Then GrNewLine;
   GxChar(GCol*CW,GRow*CH,CW,CH,S[I],GFore);
   Inc(GCol);
  End;
 End;
End;

Procedure OutS(Const S:String);Begin
 Case OutF of
  0:If(InGraph)Then GrOut(S)
               Else CrtWrite(S);
  -1:Begin
   LstNeed;
   If(LstOpen)Then Begin {$I-}Write(Lst,S);{$I+} End;
   If IoResult<>0 Then;
   Inc(LPCol,Length(S));
  End;
  Else Begin
   {$I-}Write(FT[OutF],S);{$I+}
   If IoResult<>0 Then Err(57);
   Inc(FCol[OutF],Length(S));
   Inc(FCnt[OutF],Length(S));
  End;
 End;
End;

Procedure OutLn;Begin
 Case OutF of
  0:If(InGraph)Then GrNewLine
               Else CrtWriteLn('');
  -1:Begin
   LstNeed;
   If(LstOpen)Then Begin {$I-}WriteLn(Lst);Flush(Lst);{$I+} End;
   If IoResult<>0 Then;
   LPCol:=0;
  End;
  Else Begin
   {$I-}WriteLn(FT[OutF]);{$I+}
   If IoResult<>0 Then Err(57);
   FCol[OutF]:=0;
  End;
 End;
End;

Function OutCol:Integer;Begin
 Case OutF of
  0:If(InGraph)Then OutCol:=GCol
               Else OutCol:=WhereX-1;
  -1:OutCol:=LPCol;
  Else OutCol:=FCol[OutF];
 End;
End;

Function OutWidth:Integer;Begin
 Case OutF of
  0:OutWidth:=ScrW;
  -1:OutWidth:=80;
  Else OutWidth:=255;
 End;
End;

Function ErrText(N:Integer):String;Begin
 If(N>=1)and(N<=76)and(ErrMsg[N]<>'')Then ErrText:=ErrMsg[N]
                                     Else ErrText:=MsgUnprint;
End;

Procedure ScreenMsg(Const S:String);Begin
 OutF:=0;
 If OutCol>0 Then OutLn;
 OutS(S);
 OutLn;
End;

 { Erreurs " douces " : division par zero et depassement en virgule
   flottante affichent un message et l'execution continue. }
Procedure SoftErr(N:Integer);
Var
 F:Integer;
Begin
 If(OnErrLine<>0)and Not InHandler Then Err(N)
  Else
 Begin
  F:=OutF;
  ScreenMsg(ErrText(N));
  OutF:=F;
 End;
End;

 { Valeurs numeriques }
Function MaxT(A,B:Char):Char;Begin
 If(A='#')or(B='#')Then MaxT:='#' Else
 If(A='!')or(B='!')Then MaxT:='!'
                   Else MaxT:='%';
End;

Procedure Fix(X:Double;T:Char);Begin
 If Abs(X)>MaxNum Then Begin
  SoftErr(6);
  If X<0 Then X:=-MaxNum
         Else X:=MaxNum;
 End;
 If(T='%')and((X<-32768)or(X>32767))Then T:='!';
 If T='!'Then X:=Sng(X);
 VN:=X;
 VT:=T;
End;

Procedure FixI(I:LongInt);Begin
 Fix(I,'%');
End;

Procedure NeedNum;Begin
 If VT='$'Then Err(13);
End;

Function ToInt:Integer;Begin
 ToInt:=0;
 If VT='$'Then Err(13)
          Else ToInt:=CInt(VN);
End;

Function ToByte:Integer;
Var
 I:Integer;
Begin
 I:=ToInt;
 If(I<0)or(I>255)Then Err(5);
 ToByte:=I;
End;

 { Extraction des 18 premiers chiffres decimaux de X (X>0) :
   X = 0,D x 10^(E+1). Le Str de Turbo Pascal etant imprecis au-dela du
   15e chiffre, on calcule les chiffres avec des puissances de 10 exactes. }
Procedure GetDigits(X:Double;Var D:String;Var E:Integer);
Var
 
  S:String;
  K,I,Code:Integer;
  Ex:Extended;

Begin
 
  Ex:=X;
  Str(Ex:26,S);
  I:=Pos('E',S);
  Val(Copy(S,I+1,6),E,Code);
  D:='';
  For K:=1 to I-1 do If S[K]in['0'..'9']Then D:=D+S[K];
  While(Length(D)>1)and(D[1]='0')do Begin
   Delete(D,1,1);
   Dec(E);
  End;
 
End;

 { Conversion d'un nombre en texte selon les regles du GW-BASIC :
   7 chiffres en simple precision, 16 en double precision. }
Function NumToStr(X:Double;T:Char):String;
Var
 S,D:String;
 E,K,N,P,I:Integer;
 Neg:Boolean;
Begin
 Neg:=X<0;
 If(Neg)Then X:=-X;
 If T='%'Then Str(RoundI(X),S) Else
 If X=0 Then S:='0'
  Else
 Begin
  If T='#'Then P:=16
          Else P:=7;
  GetDigits(X,D,E);
  If Length(D)>P Then Begin
   If D[P+1]>='5'Then Begin
    I:=P;
    While(I>0)and(D[I]='9')do Begin
     D[I]:='0';
     Dec(I);
    End;
    If I=0 Then Begin
     D:='1'+D;
     Inc(E);
    End
     Else
    D[I]:=Succ(D[I]);
   End;
   D[0]:=Chr(P);
  End;
  N:=Length(D);
  While(N>1)and(D[N]='0')do Dec(N);
  D[0]:=Chr(N);
  K:=E+1;
  If(K>P)or((K<=0)and(N-K>P))Then Begin
   S:=D[1];
   If N>1 Then S:=S+'.'+Copy(D,2,P);
   If T='#'Then S:=S+'D'
           Else S:=S+'E';
   If K<1 Then S:=S+'-'
          Else S:=S+'+';
   E:=Abs(K-1);
   If E<10 Then S:=S+'0';
   S:=S+IntToStr(E);
  End
   Else
  If K<=0 Then S:='.'+Rep('0',-K)+D Else
  If N<=K Then S:=D+Rep('0',K-N)
          Else S:=Copy(D,1,K)+'.'+Copy(D,K+1,P);
 End;
 If(Neg)Then NumToStr:='-'+S
        Else NumToStr:=' '+S;
End;

 { Lecture d'un nombre (constante, VAL, INPUT, READ) }
Function ScanNum(Const S:String;Var P:Integer;Var X:Double;Var T:Char;Lenient:Boolean):Boolean;
Var
 M:String[20];
 B,Dig,FracCnt,ExpV,I,Code,P0:Integer;
 Dot,ExpS,Neg,ExpNeg,Any:Boolean;
 C:Char;
 L:LongInt;

 Function Ch:Char;Begin
  If(Lenient)Then While(P<=Length(S))and(S[P]in[' ',#9])do Inc(P);
  If P<=Length(S)Then Ch:=UpCase(S[P])
                 Else Ch:=#0;
 End;

Begin
 X:=0;
 T:='!';
 Neg:=False;
 Any:=False;
 P0:=P;
 C:=Ch;
 If(Lenient)and(C in['+','-'])Then Begin
  Neg:=C='-';
  Inc(P);
  C:=Ch;
 End;
 If C='&'Then Begin
  Inc(P);
  C:=Ch;
  B:=8;
  If C='H'Then Begin
   B:=16;
   Inc(P);
  End
   Else
  If C='O'Then Inc(P);
  L:=0;
  Repeat
   C:=Ch;
   If C in['0'..'9']Then I:=Ord(C)-48 Else
   If C in['A'..'F']Then I:=Ord(C)-55
                    Else I:=99;
   If I>=B Then Break;
   L:=L*B+I;
   Inc(P);
   Any:=True;
   If L>65535 Then Begin
    Err(6);
    L:=0;
   End;
  Until False;
  If L>32767 Then L:=L-65536;
  X:=L;
  T:='%';
 End
  Else
 Begin
  M:='';
  Dot:=False;
  ExpS:=False;
  Dig:=0;
  FracCnt:=0;
  ExpV:=0;
  Repeat
   C:=Ch;
   If C in['0'..'9']Then Begin
    Any:=True;
    If(M='')and(C='0')Then Begin
     If(Dot)Then Inc(FracCnt);
    End
     Else
    If Length(M)<20 Then Begin
     M:=M+C;
     If(Dot)Then Inc(FracCnt);
    End
     Else
    If Not Dot Then Dec(FracCnt);
    If M<>''Then Inc(Dig);
   End
    Else
   If(C='.')and Not Dot Then Dot:=True
                        Else Break;
   Inc(P);
  Until False;
  If(Any)and(C in['E','D'])Then Begin
   I:=P;
   Inc(P);
   ExpNeg:=False;
   C:=Ch;
   If C in['+','-']Then Begin
    ExpNeg:=C='-';
    Inc(P);
   End;
   If Ch in['0'..'9']Then Begin
    ExpS:=True;
    If UpCase(S[I])='D'Then T:='#';
    While Ch in['0'..'9']do Begin
     If ExpV<1000 Then ExpV:=ExpV*10+Ord(Ch)-48;
     Inc(P);
    End;
    If(ExpNeg)Then ExpV:=-ExpV;
   End
    Else
   P:=I;
  End;
  C:=Ch;
  If(Not Lenient)and(C in['%','!','#'])Then Begin
   T:=C;
   Inc(P);
  End
   Else
  If Not ExpS Then Begin
   If Dig>7 Then T:='#' Else
   If Not Dot Then T:='%';
  End;
  If M<>''Then Begin
   ExpV:=ExpV-FracCnt;
   If Length(M)+ExpV>39 Then Begin
    SoftErr(6);
    X:=MaxNum;
   End
    Else
   If Length(M)+ExpV>=-38 Then Val(M+'E'+IntToStr(ExpV),X,Code);
   If X>MaxNum Then X:=MaxNum;
  End;
  If(T='%')and(X>32767)Then Begin
   If(C='%')and Not Lenient Then Err(6)
                            Else T:='!';
  End;
 End;
 If Not Any Then P:=P0;
 ScanNum:=Any;
 If(Neg)Then X:=-X;
 If T='%'Then X:=CInt(X) Else
 If T='!'Then X:=Sng(X);
End;

 { Pile de chaines temporaires (evite les grosses variables locales) }
Procedure PushS(Const S:String);Begin
 Inc(SSP);
 If SSP>MaxSS Then Err(16)
              Else SS[SSP]:=S;
End;

 { Variables et tableaux }
Function ESize(T:Char):Integer;Begin
 Case T of
  '%':ESize:=2;
  '!':ESize:=4;
  '#':ESize:=8;
  Else ESize:=SizeOf(StrPointer);
 End;
End;

Procedure SetStrP(P:PStrPtr;Const S:String);Begin
 If P^<>NIL Then FreeMem(P^,Length(P^^)+1);
 P^:=NIL;
 If S<>''Then Begin
  P^:=Alloc(Length(S)+1);
  If P^<>NIL Then P^^:=S;
 End;
End;

Function FindVar(Const K:TKey):PVar;
Var
 V:PVar;
Begin
 V:=VarList;
 While(V<>NIL)and(V^.Name<>K)do V:=V^.Next;
 FindVar:=V;
End;

Function FindArr(Const K:TKey):PArr;
Var
 A:PArr;
Begin
 A:=ArrList;
 While(A<>NIL)and(A^.Name<>K)do A:=A^.Next;
 FindArr:=A;
End;

Var
 ArrLo:Array[0..MaxDim-1]of Integer;     { bornes inferieures du prochain MakeArr }
 ArrLoSet:Boolean;

Function MakeArr(Const K:TKey;N:Integer;Var D:Array of Integer):PArr;
Var
 A:PArr;
 I:Integer;
 C:LongInt;
 L:Array[0..MaxDim-1]of Integer;
Begin
 MakeArr:=NIL;
 For I:=0 to MaxDim-1 do If(ArrLoSet)Then L[I]:=ArrLo[I] Else L[I]:=OptBase;
 ArrLoSet:=False;
 C:=ESize(K[Length(K)]);
 For I:=0 to N-1 do Begin
  If D[I]<L[I]Then Begin
   Err(9);
   Exit;
  End;
  C:=C*(D[I]-L[I]+1);
  If C>65520 Then Begin
   Err(7);
   Exit;
  End;
 End;
 A:=Alloc(SizeOf(TArr)-41+Length(K));
 If A=NIL Then Exit;
 A^.Data:=Alloc(C);
 If A^.Data=NIL Then Begin
  FreeMem(A,SizeOf(TArr)-41+Length(K));
  Exit;
 End;
 FillChar(A^.Data^,C,0);
 A^.Size:=C;
 A^.NDim:=N;
 For I:=1 to N do Begin
  A^.Dim[I]:=D[I-1];
  A^.Lo[I]:=L[I-1];
 End;
 A^.Name:=K;
 A^.Next:=ArrList;
 ArrList:=A;
 MakeArr:=A;
End;

Procedure FreeArr(A:PArr);
Var
 I:Word;
Begin
 If A^.Name[Length(A^.Name)]='$'Then Begin
  I:=0;
  While I<A^.Size do Begin
   SetStrP(@A^.Data^[I],'');
   Inc(I,SizeOf(StrPointer));
  End;
 End;
 FreeMem(A^.Data,A^.Size);
 FreeMem(A,SizeOf(TArr)-41+Length(A^.Name));
End;

Procedure FreeFns;
Var
 F:PFn;
Begin
 While FnList<>NIL do Begin
  F:=FnList;
  FnList:=F^.Next;
  FreeMem(F,SizeOf(TFn)-41+Length(F^.Name));
 End;
End;

Procedure DropFields(N:Integer;V:Pointer);
Var
 P,Q,Prev:PField;
Begin
 P:=FieldList;
 Prev:=NIL;
 While P<>NIL do Begin
  Q:=P^.Next;
  If((N=0)or(P^.F=N))and((V=NIL)or(P^.P=V))Then Begin
   If Prev=NIL Then FieldList:=Q
               Else Prev^.Next:=Q;
   FreeMem(P,SizeOf(TField));
  End
   Else
  Prev:=P;
  P:=Q;
 End;
End;

Procedure ClearVars;
Var
 V:PVar;
 A:PArr;
Begin
 DropFields(0,NIL);
 While VarList<>NIL do Begin
  V:=VarList;
  VarList:=V^.Next;
  If V^.Name[Length(V^.Name)]='$'Then SetStrP(@V^.Value,'');
  FreeMem(V,SizeOf(TVar)-41+Length(V^.Name));
 End;
 While ArrList<>NIL do Begin
  A:=ArrList;
  ArrList:=A^.Next;
  FreeArr(A);
 End;
 FreeFns;
End;

Procedure Eval;Forward;

 { Analyse d'une reference de variable (scalaire ou element de tableau) ;
   QBasic : portee (variables locales, SHARED, STATIC), parametres par
   reference, bornes inferieures, champs d'enregistrement (p.x, t(i).x) }
Procedure GetVarRef(Var R:TRef);
Var
 K,K2:TKey;
 B,F:String[40];
 T:Char;
 Sub,Dm:Array[0..MaxDim-1]of Integer;
 N,I:Integer;
 A:PArr;
 V:PVar;
 Idx:LongInt;
 P:Pointer;
Begin
 R.P:=NIL;
 R.T:='!';
 LastArr:=NIL;
 If Not(NextCh in['A'..'Z'])Then Begin
  SynErr;
  Exit;
 End;
 ReadVBase(B,T);
 If Cur in['(','[']Then Begin
  Inc(CurrPos);
  N:=0;
  Repeat
   If N>=MaxDim Then Begin
    Err(9);
    Exit;
   End;
   Eval;
   Sub[N]:=ToInt;
   Dm[N]:=10;
   Inc(N);
   If ErrCode<>0 Then Exit;
  Until Not Accept(',');
  If Not(Accept(')')or Accept(']'))Then Begin
   SynErr;
   Exit;
  End;
  If(Cur='.')and(CurrPos<Length(CurrLine))and(CurrLine[CurrPos+1]in['A'..'Z'])Then Begin
   Inc(CurrPos);
   F:='';
   While Cur in['A'..'Z','0'..'9']do Begin
    If Length(F)<20 Then F:=F+Cur;
    Inc(CurrPos);
   End;
   B:=Copy(B+'.'+F,1,37);
   T:=DeclType(B);
   If T=' 'Then Begin
    Err(47);
    Exit;
   End;
  End;
  If T='R'Then Begin
   Err(13);
   Exit;
  End;
  K:=TKeyOf(B,T);
  R.T:=K[Length(K)];
  A:=PArr(FindAlias(K,True));
  If A=NIL Then Begin
   K2:=ScopeKey(B,K);
   A:=FindArr(K2);
   If A=NIL Then A:=MakeArr(K2,N,Dm);
  End;
  If A=NIL Then Exit;
  If A^.NDim<>N Then Begin
   Err(9);
   Exit;
  End;
  Idx:=0;
  For I:=0 to N-1 do Begin
   If(Sub[I]<A^.Lo[I+1])or(Sub[I]>A^.Dim[I+1])Then Begin
    Err(9);
    Exit;
   End;
   Idx:=Idx*(A^.Dim[I+1]-A^.Lo[I+1]+1)+Sub[I]-A^.Lo[I+1];
  End;
  R.P:=@A^.Data^[Idx*ESize(R.T)];
  LastArr:=A;
 End
  Else
 Begin
  If T='R'Then Begin
   Err(13);
   Exit;
  End;
  K:=TKeyOf(B,T);
  R.T:=K[Length(K)];
  P:=FindAlias(K,False);
  If P<>NIL Then Begin
   R.P:=P;
   Exit;
  End;
  K:=ScopeKey(B,K);
  V:=FindVar(K);
  If V=NIL Then Begin
   V:=Alloc(SizeOf(TVar)-41+Length(K));
   If V=NIL Then Exit;
   V^.Value:=0;
   V^.Name:=K;
   V^.Next:=VarList;
   VarList:=V;
  End;
  R.P:=@V^.Value;
 End;
End;

 { Lecture et ecriture d'une valeur a l'adresse d'une reference }
Procedure LoadRef(Const R:TRef);Begin
 VT:=R.T;
 Case R.T of
  '%':VN:=PInt(R.P)^;
  '!':VN:=PSng(R.P)^;
  '#':VN:=PDbl(R.P)^;
  Else If PStrPtr(R.P)^=NIL Then VS:=''
                            Else VS:=PStrPtr(R.P)^^;
 End;
End;

Procedure StoreNum(Const R:TRef;X:Double);Begin
 Case R.T of
  '%':PInt(R.P)^:=CInt(X);
  '!':PSng(R.P)^:=X;
  '#':PDbl(R.P)^:=X;
 End;
End;

 { Range l'accumulateur dans la variable }
Procedure StoreVal(Const R:TRef);Begin
 If ErrCode<>0 Then Exit;
 If(R.T='$')<>(VT='$')Then Err(13) Else
 If R.T='$'Then SetStrP(R.P,VS)
           Else StoreNum(R,VN);
End;

 { QBasic : tableau designe par son nom (portee et parametres) }
Function FindArrName(Const B:String;T:Char):PArr;
Var
 K:TKey;
 A:PArr;
Begin
 K:=TKeyOf(B,T);
 A:=PArr(FindAlias(K,True));
 If A=NIL Then A:=FindArr(ScopeKey(B,K));
 FindArrName:=A;
End;

 { Variable (creee au besoin) de cle K deja resolue }
Procedure VarRefOf(Const K:TKey;Var R:TRef);
Var
 V:PVar;
Begin
 R.T:=K[Length(K)];
 R.P:=NIL;
 V:=FindVar(K);
 If V=NIL Then Begin
  V:=Alloc(SizeOf(TVar)-41+Length(K));
  If V=NIL Then Exit;
  V^.Value:=0;
  V^.Name:=K;
  V^.Next:=VarList;
  VarList:=V;
 End;
 R.P:=@V^.Value;
End;

 { Liberation des variables et tableaux locaux d'une trame (prefixe C) }
Procedure FreeLocals(C:Char);
Var
 V,Prev,Nx:PVar;
 A,PrevA,NxA:PArr;
Begin
 Prev:=NIL;
 V:=VarList;
 While V<>NIL do Begin
  Nx:=V^.Next;
  If V^.Name[1]=C Then Begin
   If Prev=NIL Then VarList:=Nx
               Else Prev^.Next:=Nx;
   DropFields(0,@V^.Value);
   If V^.Name[Length(V^.Name)]='$'Then SetStrP(@V^.Value,'');
   FreeMem(V,SizeOf(TVar)-41+Length(V^.Name));
  End
   Else
  Prev:=V;
  V:=Nx;
 End;
 PrevA:=NIL;
 A:=ArrList;
 While A<>NIL do Begin
  NxA:=A^.Next;
  If A^.Name[1]=C Then Begin
   If PrevA=NIL Then ArrList:=NxA
                Else PrevA^.Next:=NxA;
   FreeArr(A);
  End
   Else
  PrevA:=A;
  A:=NxA;
 End;
End;

 { Clavier : tampon interne pour detecter Ctrl+C sans perdre de touches }
Procedure PollKey;
Var
 C,E:Char;
 K:Integer;
Begin
 While KeyPressed do Begin
  C:=ReadKey;
  E:=#0;
  K:=0;
  If C=#0 Then Begin
   E:=ReadKey;
   Case E of
    #59..#68:K:=Ord(E)-58;
    #72:K:=11;
    #75:K:=12;
    #77:K:=13;
    #80:K:=14;
   End;
  End;
  If(K>0)and(EvSt[K]>0)Then EvPend[K]:=True Else
  If C=#3 Then BreakFlag:=True Else
  If Length(KeyBuf)<18 Then Begin
   KeyBuf:=KeyBuf+C;
   If C=#0 Then KeyBuf:=KeyBuf+E;
  End;
 End;
End;

Function GetKey:Char;Begin
 If(IdeRun)and(DispIde)Then ShowIde(False);
 If KeyBuf<>''Then Begin
  GetKey:=KeyBuf[1];
  Delete(KeyBuf,1,1);
 End
  Else
 GetKey:=ReadKey;
End;

 { Fichiers sequentiels }
Function FGet(N:Integer):Char;
Var
 C:Char;
Begin
 If FLook[N]>=0 Then Begin
  FGet:=Chr(FLook[N]);
  FLook[N]:=-1;
  Exit;
 End;
 Inc(FCnt[N]);
 {$I-}
 If Eof(FT[N])Then C:=#26
              Else Read(FT[N],C);
 {$I+}
 If IoResult<>0 Then C:=#26;
 FGet:=C;
End;

Function FEof(N:Integer):Boolean;Begin
 If FLook[N]>=0 Then FEof:=FLook[N]=26
  Else
 Begin
  {$I-}FEof:=Eof(FT[N]);{$I+}
  If IoResult<>0 Then FEof:=True;
 End;
End;

Function CheckFile(N:Integer;M:Char):Integer;Begin
 CheckFile:=0;
 If ErrCode<>0 Then Exit;
 If(N<1)or(N>MaxFile)Then Err(52) Else
 If FMode[N]=#0 Then Err(52) Else
 If((M='I')and(FMode[N]<>'I'))or((M='O')and Not(FMode[N]in['O','A']))or
   ((M='R')and(FMode[N]<>'R'))Then Err(54)
  Else
 CheckFile:=N;
End;

Function FileLen(N:Integer):LongInt;
Var
 F:File;
Begin
 FileLen:=0;
 {$I-}
 If FMode[N]='R'Then FileLen:=FileSize(FR[N])
  Else
 Begin
  If FMode[N]<>'I'Then Flush(FT[N]);
  Assign(F,FNm[N]^);
  Reset(F,1);
  If IoResult=0 Then Begin
   FileLen:=FileSize(F);
   Close(F);
  End;
 End;
 {$I+}
 If IoResult<>0 Then;
End;

 { Memoire (PEEK, POKE, BLOAD, BSAVE) : sous Free Pascal, un segment
   de 64 Ko simule remplace la memoire reelle du DOS. }
Function PeekB(S,A:Word):Byte;Begin
 
  If VMem=NIL Then PeekB:=0
              Else PeekB:=VMem^[A];
 
End;

Procedure PokeB(S,A:Word;B:Byte);Begin
 
  If VMem=NIL Then Begin
   New(VMem);
   FillChar(VMem^,SizeOf(TVMem),0);
  End;
  VMem^[A]:=B;
 
End;

Function Z2(N:Word):String;Begin
 Z2:=Chr(48+N div 10)+Chr(48+N mod 10);
End;

 { Format binaire Microsoft (MBF) utilise par CVS/CVD/MKS$/MKD$ }
Function MBFToNum(Const S:String;N:Integer):Double;
Var
 M:Double;
 I,E:Integer;
Begin
 M:=0;
 E:=Ord(S[N+1]);
 If E<>0 Then Begin
  For I:=1 to N do If I=N Then M:=(M+(Ord(S[I])or $80))/256
                          Else M:=(M+Ord(S[I]))/256;
  Dec(E,128);
  While E>0 do Begin
   M:=M*2;
   Dec(E);
  End;
  While E<0 do Begin
   M:=M/2;
   Inc(E);
  End;
  If Ord(S[N])and $80<>0 Then M:=-M;
 End;
 MBFToNum:=M;
End;

Function NumToMBF(X:Double;N:Integer):String;
Var
 S:String;
 I,E,B:Integer;
 Neg:Boolean;
Begin
 S[0]:=Chr(N+1);
 FillChar(S[1],N+1,0);
 If X<>0 Then Begin
  Neg:=X<0;
  X:=Abs(X);
  E:=128;
  While X>=1 do Begin
   X:=X/2;
   Inc(E);
  End;
  While X<0.5 do Begin
   X:=X*2;
   Dec(E);
  End;
  If(E>0)and(E<256)Then Begin
   For I:=N downto 1 do Begin
    X:=X*256;
    B:=Trunc(X);
    X:=X-B;
    S[I]:=Chr(B);
   End;
   S[N]:=Chr((Ord(S[N])and $7F)or(Ord(Neg)shl 7));
   S[N+1]:=Chr(E);
  End;
 End;
 NumToMBF:=S;
End;

 { Generateur aleatoire identique a celui du GW-BASIC (congruentiel 24 bits) }
 { QBasic : CVS, CVD, MKS$, MKD$ au format IEEE (MBF avec /MBF) }
Function IeeeToNum(Const S:String;N:Integer):Double;
Var
 Sg:Single;
 D:Double;
Begin
 IeeeToNum:=0;
 If N=3 Then Begin
  If(((Ord(S[4])And $7F)Shl 1)Or(Ord(S[3])Shr 7))=255 Then Exit;
  Move(S[1],Sg,4);
  IeeeToNum:=Sg;
 End
  Else
 Begin
  If(((Ord(S[8])And $7F)Shl 4)Or(Ord(S[7])Shr 4))=2047 Then Exit;
  Move(S[1],D,8);
  IeeeToNum:=D;
 End;
End;

Function NumToIeee(X:Double;N:Integer):String;
Var
 Sg:Single;
 S:String;
Begin
 If N=3 Then Begin
  If X>3.4E38 Then X:=3.4E38;
  If X<-3.4E38 Then X:=-3.4E38;
  Sg:=X;
  S[0]:=#4;
  Move(Sg,S[1],4);
 End
  Else
 Begin
  S[0]:=#8;
  Move(X,S[1],8);
 End;
 NumToIeee:=S;
End;

Function DoRnd(X:Double):Double;
Var
 S:Single;
 L:LongInt;
 Y:Double;
Begin
 If X<0 Then Begin
  S:=X;
  Move(S,L,4);
  RndX:=(L and $FFFF)or(((L shr 16)and $7F)or((L shr 24)and $80))shl 16;
 End;
 If X<>0 Then Begin
  Y:=RndX;
  Y:=Y*214013+2531011;
  RndX:=Trunc(Y-Int(Y/16777216)*16777216);
 End;
 DoRnd:=RndX/16777216.0;
End;

 { Graphiques : conversion des coordonnees logiques en coordonnees physiques }
Function SXp(X:Integer):Integer;Begin
 SXp:=LongInt(X-VOX)*(GetMaxX+1)div GW;
End;

Function SYp(Y:Integer):Integer;Begin
 SYp:=LongInt(Y-VOY)*(GetMaxY+1)div GH;
End;

Function GColor(C:Integer):Word;Begin
 Case GMode of
  1:Case C and 3 of
   0:GColor:=0;
   1:GColor:=3;
   2:GColor:=5;
   Else GColor:=15;
  End;
  2:If C<>0 Then GColor:=15
            Else GColor:=0;
  13:GColor:=C and 255;
  Else GColor:=C and 15;
 End;
End;

 { Couleur logique correspondant a une couleur physique }
Function LogColor(P:Word):Integer;
Var
 I:Integer;
Begin
 If GMode=13 Then Begin
  LogColor:=P;
  Exit;
 End;
 I:=0;
 While(I<15)and(GColor(I)<>P)do Inc(I);
 LogColor:=I;
End;

 { WINDOW : conversion entre coordonnees du monde et coordonnees logiques }
Function VWid:Integer;Begin
 If(ViewOn)Then VWid:=VX2-VX1+1
           Else VWid:=GW;
End;

Function VHgt:Integer;Begin
 If(ViewOn)Then VHgt:=VY2-VY1+1
           Else VHgt:=GH;
End;

Function Clip(X:Double):Integer;Begin
 If X>32000 Then X:=32000;
 If X<-32000 Then X:=-32000;
 Clip:=RoundI(X);
End;

Function MapX(X:Double):Integer;Begin
 If(WinOn)Then X:=(X-WX1)*(VWid-1)/(WX2-WX1)+VOX;
 MapX:=Clip(X);
End;

Function MapY(Y:Double):Integer;Begin
 If(WinOn)Then Begin
  If(WinScr)Then Y:=(Y-WY1)*(VHgt-1)/(WY2-WY1)+VOY
            Else Y:=(WY2-Y)*(VHgt-1)/(WY2-WY1)+VOY;
 End;
 MapY:=Clip(Y);
End;

Function UnX(L:Integer):Double;Begin
 If(WinOn)Then UnX:=(L-VOX)*(WX2-WX1)/(VWid-1)+WX1
          Else UnX:=L;
End;

Function UnY(L:Integer):Double;Begin
 If Not(WinOn)Then UnY:=L Else
 If(WinScr)Then UnY:=(L-VOY)*(WY2-WY1)/(VHgt-1)+WY1
           Else UnY:=WY2-(L-VOY)*(WY2-WY1)/(VHgt-1);
End;

Function Secs:Double;
Var
 H,M,S,S100:Word;
Begin
 GetTime(H,M,S,S100);
 Secs:=H*3600.0+M*60.0+S+S100/100;
End;

 { VARPTR : cle de 16 bits identifiant l'adresse d'une variable }
Function PtrKey(P:Pointer):Word;Begin
 
  PtrKey:=Word(LongInt(P));
 
End;

 { Variable designee dans une chaine DRAW/PLAY par VARPTR$ ou par nom; }
Function SubRef(Const S:String;Var I:Integer;Var R:TRef):Boolean;
Var
 K:TKey;
 V:PVar;
 C:Char;
 J:Integer;
Begin
 SubRef:=False;
 R.P:=NIL;
 If(I+2<=Length(S))and(S[I]in[#2,#3,#4,#8])Then Begin
  Case S[I]of
   #2:C:='%';
   #3:C:='$';
   #4:C:='!';
   Else C:='#';
  End;
  For J:=0 to 15 do If(VPRef[J].P<>NIL)and(VPRef[J].T=C)and
                      (VPKey[J]=Ord(S[I+1])+Ord(S[I+2])*256)Then Begin
   R:=VPRef[J];
   SubRef:=True;
  End;
  Inc(I,3);
 End
  Else
 Begin
  K:='';
  While(I<=Length(S))and(UpCase(S[I])in['A'..'Z','0'..'9','.','%','!','#','$'])do Begin
   K:=K+UpCase(S[I]);
   Inc(I);
  End;
  If(K<>'')and(K[1]in['A'..'Z'])Then Begin
   If Not(K[Length(K)]in['%','!','#','$'])Then K:=K+DefT[K[1]];
   V:=FindVar(K);
   If V<>NIL Then Begin
    R.T:=K[Length(K)];
    R.P:=@V^.Value;
    SubRef:=True;
   End;
  End;
 End;
 If(I<=Length(S))and(S[I]=';')Then Inc(I);
End;

Function SubNum(Const S:String;Var I:Integer):Integer;
Var
 R:TRef;
Begin
 SubNum:=0;
 If SubRef(S,I,R)and(R.T<>'$')Then Begin
  LoadRef(R);
  SubNum:=CInt(VN);
 End;
End;

 { USR, STICK, STRIG et EXTERR (services du BIOS et du DOS sous Turbo Pascal) }
Procedure CallUsr(N:Integer);

Begin
 
  Err(5);
 
End;

Function DosInfo(T,N:Integer):Integer;

Begin
 DosInfo:=0;
 
End;

 { ENVIRON : variables d'environnement definies par le programme }
Function EnvFind(Const N:String):Integer;
Var
 I:Integer;
Begin
 EnvFind:=-1;
 For I:=0 to EnvCnt-1 do
  If Copy(EnvList^[I]^,1,Length(N)+1)=N+'='Then EnvFind:=I;
End;

Function EnvGet(N:String):String;
Var
 I:Integer;
Begin
 N:=StrToUpper(N);
 I:=EnvFind(N);
 If I<0 Then EnvGet:=GetEnv(N)
        Else EnvGet:=Copy(EnvList^[I]^,Length(N)+2,255);
End;

 { Evaluation des expressions }
Procedure EvalPrimary;Forward;
Procedure CallFunc(PI:Integer);Forward;
Function IsQbFunc(Const W:String):Boolean;Forward;
Procedure EvalNeg;Forward;
Procedure EvalRel;Forward;

Procedure EvalS;Begin
 Eval;
 If(ErrCode=0)and(VT<>'$')Then Err(13);
End;

Function EvalN:Double;Begin
 Eval;
 NeedNum;
 EvalN:=VN;
End;

Function EvalI:Integer;Begin
 Eval;
 EvalI:=ToInt;
End;

Function EvalB:Integer;Begin
 Eval;
 EvalB:=ToByte;
End;

Function DoPow(X,Y:Double):Double;
Var
 R,T:Double;
 N:LongInt;
 Neg:Boolean;
Begin
 DoPow:=1;
 If Y=0 Then Exit;
 If X=0 Then Begin
  If Y<0 Then Begin
   SoftErr(11);
   DoPow:=MaxNum;
  End
   Else
  DoPow:=0;
  Exit;
 End;
 Neg:=False;
 If X<0 Then Begin
  If Frac(Y)<>0 Then Begin
   Err(5);
   Exit;
  End;
  X:=-X;
  Neg:=Frac(Abs(Y)/2)<>0;
 End;
 T:=Y*Ln(X);
 If T>88.03 Then Begin
  SoftErr(6);
  R:=MaxNum;
 End
  Else
 If T<-104 Then R:=0 Else
 If(Frac(Y)=0)and(Abs(Y)<=64)Then Begin
  N:=Trunc(Abs(Y));
  R:=1;
  T:=X;
  While N>0 do Begin
   If Odd(N)Then R:=R*T;
   T:=T*T;
   N:=N shr 1;
  End;
  If Y<0 Then R:=1/R;
 End
  Else
 R:=Exp(T);
 If(Neg)Then R:=-R;
 DoPow:=R;
End;

Procedure EvalPow;
Var
 L:Double;
 LT:Char;
Begin
 EvalPrimary;
 While(ErrCode=0)and(NextCh='^')do Begin
  Inc(CurrPos);
  NeedNum;
  L:=VN;
  LT:=VT;
  If NextCh in['-','+']Then EvalNeg
                       Else EvalPrimary;
  NeedNum;
  If ErrCode=0 Then Begin
   If MaxT(LT,VT)='#'Then Fix(DoPow(L,VN),'#')
                     Else Fix(DoPow(L,VN),'!');
  End;
 End;
End;

Procedure EvalNeg;Begin
 Case NextCh of
  '-':Begin
   Inc(CurrPos);
   EvalNeg;
   NeedNum;
   If ErrCode=0 Then Fix(-VN,VT);
  End;
  '+':Begin
   Inc(CurrPos);
   EvalNeg;
  End;
  Else EvalPow;
 End;
End;

Procedure EvalMul;
Var
 L:Double;
 LT,C:Char;
Begin
 EvalNeg;
 While ErrCode=0 do Begin
  C:=NextCh;
  If Not(C in['*','/'])Then Exit;
  Inc(CurrPos);
  NeedNum;
  L:=VN;
  LT:=VT;
  EvalNeg;
  NeedNum;
  If ErrCode<>0 Then Exit;
  If C='*'Then Fix(L*VN,MaxT(LT,VT))
   Else
  Begin
   If MaxT(LT,VT)='#'Then LT:='#'
                     Else LT:='!';
   If VN=0 Then Begin
    SoftErr(11);
    If L<0 Then Fix(-MaxNum,LT)
           Else Fix(MaxNum,LT);
   End
    Else
   Fix(L/VN,LT);
  End;
 End;
End;

 { \ (division entiere) et MOD }
Procedure EvalIM(IsMod:Boolean);
Var
 A,B:Integer;
Begin
 If(IsMod)Then EvalIM(False)
          Else EvalMul;
 While ErrCode=0 do Begin
  If(IsMod)Then Begin
   If Not AcceptTok(kMOD)Then Exit;
  End
   Else
  If NextCh='\'Then Inc(CurrPos)
               Else Exit;
  A:=ToInt;
  If(IsMod)Then EvalIM(False)
           Else EvalMul;
  B:=ToInt;
  If ErrCode<>0 Then Exit;
  If B=0 Then Begin
   SoftErr(11);
   If A<0 Then FixI(-32768)
          Else FixI(32767);
  End
   Else
  If(IsMod)Then FixI(A mod B)
           Else FixI(LongInt(A)div B);
 End;
End;

Procedure EvalAdd;
Var
 L:Double;
 LT,C:Char;
 K:Integer;
Begin
 EvalIM(True);
 While ErrCode=0 do Begin
  C:=NextCh;
  If Not(C in['+','-'])Then Exit;
  Inc(CurrPos);
  If VT='$'Then Begin
   If C='-'Then Begin
    Err(13);
    Exit;
   End;
   K:=SSP;
   PushS(VS);
   EvalIM(True);
   If(ErrCode=0)and(VT<>'$')Then Err(13);
   If ErrCode=0 Then Begin
    If Length(SS[K+1])+Length(VS)>255 Then Err(15)
                                      Else VS:=SS[K+1]+VS;
   End;
   SSP:=K;
  End
   Else
  Begin
   L:=VN;
   LT:=VT;
   EvalIM(True);
   NeedNum;
   If ErrCode<>0 Then Exit;
   If C='+'Then Fix(L+VN,MaxT(LT,VT))
           Else Fix(L-VN,MaxT(LT,VT));
  End;
 End;
End;

 { Operateurs relationnels : = <> >< < > <= =< >= => }
Procedure EvalRel;
Var
 Op,K,Cmp:Integer;
 L:Double;
Begin
 EvalAdd;
 While ErrCode=0 do Begin
  Op:=0;
  Repeat
   Case NextCh of
    '<':Op:=Op or 1;
    '=':Op:=Op or 2;
    '>':Op:=Op or 4;
    Else Break;
   End;
   Inc(CurrPos);
  Until False;
  If Op=0 Then Exit;
  Cmp:=0;
  If VT='$'Then Begin
   K:=SSP;
   PushS(VS);
   EvalAdd;
   If(ErrCode=0)and(VT<>'$')Then Err(13);
   If ErrCode=0 Then Begin
    If SS[K+1]<VS Then Cmp:=1 Else
    If SS[K+1]=VS Then Cmp:=2
                  Else Cmp:=4;
   End;
   SSP:=K;
  End
   Else
  Begin
   L:=VN;
   EvalAdd;
   NeedNum;
   If L<VN Then Cmp:=1 Else
   If L=VN Then Cmp:=2
           Else Cmp:=4;
  End;
  If ErrCode<>0 Then Exit;
  FixI(-Ord(Op and Cmp<>0));
 End;
End;

 { AND, OR, XOR, EQV et IMP (NOT est traite comme operande) }
Procedure EvalLog(Lev:Integer);
Const
 Ops:Array[0..4]of Byte=(kIMP,kEQV,kXOR,kOR,kAND);
Var
 A,B:Integer;
Begin
 If Lev=4 Then EvalRel
          Else EvalLog(Lev+1);
 While(ErrCode=0)and AcceptTok(Ops[Lev])do Begin
  A:=ToInt;
  If Lev=4 Then EvalRel
           Else EvalLog(Lev+1);
  B:=ToInt;
  If ErrCode<>0 Then Exit;
  Case Lev of
   0:A:=(Not A)or B;
   1:A:=Not(A xor B);
   2:A:=A xor B;
   3:A:=A or B;
   Else A:=A and B;
  End;
  FixI(A);
 End;
End;

Procedure Eval;Begin
 Inc(EvDepth);
 If EvDepth>30 Then Err(7)
               Else EvalLog(0);
 Dec(EvDepth);
End;

 { Appel d'une fonction definie par DEF FN }
Procedure CallFn;
Var
 K:TKey;
 F:PFn;
 NA,NP,I,S0,LSlot,SP,SPos:Integer;
 Num,Old:Array[1..MaxParm]of Double;
 Typ:Array[1..MaxParm]of Char;
 OldP:Array[1..MaxParm]of StrPointer;
 Refs:Array[1..MaxParm]of TRef;
Begin
 If Not(NextCh in['A'..'Z'])Then Begin
  SynErr;
  Exit;
 End;
 ReadName(K);
 F:=FnList;
 While(F<>NIL)and(F^.Name<>K)do F:=F^.Next;
 If F=NIL Then Begin
  Err(18);
  Exit;
 End;
 If FnDepth>=8 Then Begin
  Err(7);
  Exit;
 End;
 S0:=SSP;
 NA:=0;
 If Accept('(')Then Begin
  Repeat
   If NA>=MaxParm Then Begin
    SynErr;
    Break;
   End;
   Inc(NA);
   Eval;
   If ErrCode<>0 Then Break;
   Typ[NA]:=VT;
   If VT='$'Then Begin
    PushS(VS);
    Num[NA]:=SSP;
   End
    Else
   Num[NA]:=VN;
  Until Not Accept(',');
  Expect(')');
 End;
 PushS(CurrLine);
 If ErrCode<>0 Then Begin
  SSP:=S0;
  Exit;
 End;
 Inc(FnDepth);
 LSlot:=SSP;
 SP:=CurrLinePtr;
 SPos:=CurrPos;
 LoadLine(F^.LinePtr);
 CurrPos:=F^.Pos;
 NP:=0;
 If Accept('(')Then Begin
  Repeat
   If NP>=NA Then Begin
    SynErr;
    Break;
   End;
   GetVarRef(Refs[NP+1]);
   If ErrCode<>0 Then Break;
   If(Refs[NP+1].T='$')<>(Typ[NP+1]='$')Then Begin
    Err(13);
    Break;
   End;
   Inc(NP);
   If Typ[NP]='$'Then Begin
    OldP[NP]:=PStrPtr(Refs[NP].P)^;
    PStrPtr(Refs[NP].P)^:=NIL;
    SetStrP(Refs[NP].P,SS[Trunc(Num[NP])]);
   End
    Else
   Begin
    LoadRef(Refs[NP]);
    Old[NP]:=VN;
    StoreNum(Refs[NP],Num[NP]);
   End;
  Until Not Accept(',');
  Expect(')');
 End;
 If(ErrCode=0)and(NP<>NA)Then SynErr;
 Expect('=');
 If ErrCode=0 Then Eval;
 For I:=NP downto 1 do Begin
  If Refs[I].T='$'Then Begin
   SetStrP(Refs[I].P,'');
   PStrPtr(Refs[I].P)^:=OldP[I];
  End
   Else
  StoreNum(Refs[I],Old[I]);
 End;
 CurrLine:=SS[LSlot];
 CurrLinePtr:=SP;
 CurrPos:=SPos;
 SSP:=S0;
 Dec(FnDepth);
 If ErrCode=0 Then Begin
  If(VT='$')<>(K[Length(K)]='$')Then Err(13) Else
  If VT<>'$'Then Begin
   If K[Length(K)]='%'Then FixI(CInt(VN))
                      Else Fix(VN,K[Length(K)]);
  End;
 End;
End;

 { Fonctions predefinies }
Procedure EvalFunc(T:Integer);
Var
 X,Y:Double;
 I,N,K:Integer;
 L:LongInt;
 C:Char;
 H,M,S,S100:Word;
 R:TRef;
Begin
 Case T of
  kFN:CallFn;
  kNOT:Begin
   EvalRel;
   I:=ToInt;
   If ErrCode=0 Then FixI(Not I);
  End;
  kERL:Fix(ErrLin,'!');
  kERR:FixI(ErrNum);
  kCSRLIN:If(InGraph)Then FixI(GRow+1)
                     Else FixI(WhereY+VTop-1);
  kINKEY:Begin
   PollKey;
   VS:='';
   If KeyBuf<>''Then Begin
    N:=1;
    If KeyBuf[1]=#0 Then N:=2;
    VS:=Copy(KeyBuf,1,N);
    Delete(KeyBuf,1,N);
   End;
   VT:='$';
  End;
  kTIMER:Fix(Secs,'!');
  kPMAP:Begin
   Expect('(');
   X:=EvalN;
   Expect(',');
   N:=EvalI;
   Expect(')');
   If ErrCode=0 Then Case N of
    0:FixI(MapX(X));
    1:FixI(MapY(X));
    2:Fix(UnX(Clip(X)),'!');
    3:Fix(UnY(Clip(X)),'!');
    Else Err(5);
   End;
  End;
  kDATE:Begin
   GetDate(H,M,S,S100);
   VS:=Z2(M)+'-'+Z2(S)+'-'+IntToStr(H);
   VT:='$';
  End;
  kTIME:Begin
   GetTime(H,M,S,S100);
   VS:=Z2(H)+':'+Z2(M)+':'+Z2(S);
   VT:='$';
  End;
  kERDEV:Begin
   If Cur='$'Then Begin
    Inc(CurrPos);
    VS:='';
    VT:='$';
   End
    Else
   FixI(0);
  End;
  kENVIRON:Begin
   If Cur<>'$'Then Begin
    SynErr;
    Exit;
   End;
   Inc(CurrPos);
   Expect('(');
   Eval;
   Expect(')');
   If ErrCode=0 Then Begin
    If VT='$'Then VS:=EnvGet(VS)
             Else VS:=EnvStr(ToInt);
    VT:='$';
   End;
  End;
  kINPUT:Begin { INPUT$(n[,#f]) }
   If Cur<>'$'Then Begin
    SynErr;
    Exit;
   End;
   Inc(CurrPos);
   Expect('(');
   N:=EvalB;
   If(ErrCode=0)and(N=0)Then Err(5);
   K:=0;
   If Accept(',')Then Begin
    Accept('#');
    K:=CheckFile(EvalI,'I');
   End;
   Expect(')');
   If ErrCode<>0 Then Exit;
   VS:='';
   For I:=1 to N do Begin
    If K>0 Then Begin
     If FEof(K)Then Begin
      Err(62);
      Exit;
     End;
     VS:=VS+FGet(K);
    End
     Else
    VS:=VS+GetKey;
   End;
   VT:='$';
  End;
  kSTRING:Begin
   Expect('(');
   N:=EvalB;
   Expect(',');
   Eval;
   C:=' ';
   If ErrCode=0 Then Begin
    If VT='$'Then Begin
     If VS=''Then Err(5)
             Else C:=VS[1];
    End
     Else
    C:=Chr(ToByte);
   End;
   Expect(')');
   If ErrCode=0 Then Begin
    VS:=Rep(C,N);
    VT:='$';
   End;
  End;
  kINSTR:Begin
   Expect('(');
   Eval;
   N:=1;
   If(ErrCode=0)and(VT<>'$')Then Begin
    N:=ToInt;
    If(N<1)or(N>255)Then Err(5);
    Expect(',');
    EvalS;
   End;
   K:=SSP;
   PushS(VS);
   Expect(',');
   EvalS;
   Expect(')');
   If ErrCode=0 Then Begin
    I:=0;
    If N<=Length(SS[K+1])Then Begin
     If VS=''Then I:=N
      Else
     Begin
      I:=Pos(VS,Copy(SS[K+1],N,255));
      If I>0 Then Inc(I,N-1);
     End;
    End;
    FixI(I);
   End;
   SSP:=K;
  End;
  kLEFT,kRIGHT,kMID:Begin
   Expect('(');
   EvalS;
   K:=SSP;
   PushS(VS);
   Expect(',');
   N:=EvalB;
   I:=255;
   If T=kMID Then Begin
    If(ErrCode=0)and(N=0)Then Err(5);
    If Accept(',')Then I:=EvalB;
   End;
   Expect(')');
   If ErrCode=0 Then Begin
    Case T of
     kLEFT:VS:=Copy(SS[K+1],1,N);
     kRIGHT:If N>=Length(SS[K+1])Then VS:=SS[K+1]
                                 Else VS:=Copy(SS[K+1],Length(SS[K+1])-N+1,N);
     Else VS:=Copy(SS[K+1],N,I);
    End;
    VT:='$';
   End;
   SSP:=K;
  End;
  kRND:Begin
   X:=1;
   If Accept('(')Then Begin
    X:=EvalN;
    Expect(')');
   End;
   If ErrCode=0 Then Fix(DoRnd(X),'!');
  End;
  kPOINT:Begin
   Expect('(');
   X:=EvalN;
   If Accept(',')Then Begin
    Y:=EvalN;
    Expect(')');
    If(ErrCode=0)and Not(InGraph)Then Err(5);
    If ErrCode<>0 Then Exit;
    I:=SXp(MapX(X));
    N:=SYp(MapY(Y));
    If(I<0)or(N<0)or(I>GetMaxX)or(N>GetMaxY)Then FixI(-1)
                                            Else FixI(LogColor(GetPixel(I,N)));
   End
    Else
   Begin
    Expect(')');
    If ErrCode=0 Then Case RoundI(X)of
     0:FixI(GLX);
     1:FixI(GLY);
     2:Fix(UnX(GLX),'!');
     3:Fix(UnY(GLY),'!');
     Else Err(5);
    End;
   End;
  End;
  kSCREEN:Begin { SCREEN(ligne,colonne[,z]) }
   Expect('(');
   N:=EvalI;
   Expect(',');
   K:=EvalI;
   I:=0;
   If Accept(',')Then I:=EvalI;
   Expect(')');
   If ErrCode<>0 Then Exit;
   If(N<1)or(N>25)or(K<1)or(K>ScrW)Then Err(5)
    Else
   Begin
    If(InGraph)Then Begin
     If I<>0 Then FixI(0)
             Else FixI(32);
    End
     Else
    If I<>0 Then FixI(TxAt[N-1,K-1])
            Else FixI(TxCh[N-1,K-1]);
   End;
  End;
  kVARPTR:Begin
   I:=Ord(Cur='$');
   Inc(CurrPos,I);
   Expect('(');
   If(I=0)and Accept('#')Then Begin
    N:=CheckFile(EvalI,' ');
    Expect(')');
    If ErrCode=0 Then Fix(PtrKey(@FT[N]),'!');
    Exit;
   End;
   GetVarRef(R);
   Expect(')');
   If ErrCode<>0 Then Exit;
   H:=PtrKey(R.P);
   If I=0 Then Fix(H,'!')
    Else
   Begin
    VPKey[VPN]:=H;
    VPRef[VPN]:=R;
    VPN:=(VPN+1)and 15;
    Case R.T of
     '%':C:=#2;
     '$':C:=#3;
     '!':C:=#4;
     Else C:=#8;
    End;
    VS:=C+Chr(Lo(H))+Chr(Hi(H));
    VT:='$';
   End;
  End;
  kUSR:Begin
   N:=0;
   If Cur in['0'..'9']Then Begin
    N:=Ord(Cur)-48;
    Inc(CurrPos);
   End;
   Expect('(');
   Eval;
   Expect(')');
   If ErrCode<>0 Then Exit;
   If(UsrDef and(1 shl N)=0)or(VT='$')Then Err(5)
                                      Else CallUsr(N);
  End;
  kIOCTL:Begin
   If Cur='$'Then Inc(CurrPos);
   Expect('(');
   Accept('#');
   CheckFile(EvalI,' ');
   Expect(')');
   Err(5);
  End;
  kLTRIM..kTRIM:Begin
   Expect('(');
   EvalS;
   Expect(')');
   If ErrCode=0 Then Begin
    If T<>kLTRIM+1 Then VS:=LTrim(VS);
    If T<>kLTRIM Then VS:=RTrim(VS);
   End;
  End;
  kPLAY,159..161,kEXTERR:Begin
   Expect('(');
   N:=EvalI;
   Expect(')');
   If ErrCode<>0 Then Exit;
   If(N<0)or((T=160)and(N>3))or((T=161)and(N>7))or((T=kEXTERR)and(N>3))Then Err(5) Else
   If T in[160,161,kEXTERR]Then FixI(DosInfo(T,N))
                           Else FixI(0);
  End;
  131..134,136..158,162..164,205..210:Begin
   Expect('(');
   If T in[162..164]Then Accept('#');
   Eval;
   Expect(')');
   If ErrCode<>0 Then Exit;
   If T in[kLEN,kVAL,148,205..207]Then Begin
    If VT<>'$'Then Begin
     Err(13);
     Exit;
    End;
   End
    Else
   If(T<>kFRE)and(VT='$')Then Begin
    Err(13);
    Exit;
   End;
   X:=VN;
   Case T of
    131:If X>0 Then FixI(1) Else
        If X<0 Then FixI(-1)
               Else FixI(0);
    132:Begin { INT }
     Y:=Int(X);
     If Y>X Then Y:=Y-1;
     Fix(Y,VT);
    End;
    133:Fix(Abs(X),VT);
    134:If X<0 Then Err(5)
               Else Fix(Sqrt(X),'!');
    136:Fix(Sin(X),'!');
    137:If X<=0 Then Err(5)
                Else Fix(Ln(X),'!');
    138:If X>88.02969 Then Begin
     SoftErr(6);
     Fix(MaxNum,'!');
    End
     Else
    Fix(Exp(X),'!');
    139:Fix(Cos(X),'!');
    140:If Cos(X)=0 Then Fix(MaxNum,'!')
                    Else Fix(Sin(X)/Cos(X),'!');
    141:Fix(ArcTan(X),'!');
    kFRE:Fix(60000,'!');
    143:Begin
     
      FixI(255);
     
    End;
    144:If(InGraph)Then FixI(GCol+1)
                   Else FixI(WhereX);
    kLEN:FixI(Length(VS));
    146:Begin
     VS:=NumToStr(X,VT);
     VT:='$';
    End;
    kVAL:Begin
     I:=1;
     If ScanNum(VS,I,X,C,True)Then Fix(X,C)
                              Else Fix(0,'!');
    End;
    148:If VS=''Then Err(5)
                Else FixI(Ord(VS[1]));
    149:Begin
     N:=ToByte;
     VS:=Chr(N);
     VT:='$';
    End;
    150:FixI(PeekB(DefSeg,Word(RoundI(X))));
    151:Begin
     VS:=Rep(' ',ToByte);
     VT:='$';
    End;
    152,kHEX:Begin
     L:=RoundI(X);
     If(L<-32768)or(L>65535)Then Err(6);
     If L<0 Then Inc(L,65536);
     If T=kHEX Then VS:=NumBase(L,16)
               Else VS:=NumBase(L,8);
     VT:='$';
    End;
    154:FixI(LPCol+1);
    155:FixI(CInt(X));
    156:Fix(X,'!');
    157:Fix(X,'#');
    158:Fix(Int(X),VT);
    162:Begin { EOF }
     N:=CheckFile(ToInt,' ');
     If ErrCode=0 Then Begin
      If FMode[N]='I'Then FixI(-Ord(FEof(N))) Else
      If FMode[N]='R'Then FixI(-Ord(FREof[N]))
                     Else FixI(0);
     End;
    End;
    163,164:Begin
     N:=CheckFile(ToInt,' ');
     If ErrCode=0 Then Begin
      If T=164 Then Fix(FileLen(N),'!') Else
      If FMode[N]='R'Then Fix(FRec[N],'!')
                     Else Fix(FCnt[N]div 128,'!');
     End;
    End;
    205:If Length(VS)<2 Then Err(5)
                        Else FixI(Integer(Word(Ord(VS[1])+Ord(VS[2])*256)));
    206:If Length(VS)<4 Then Err(5) Else
        If(MbfMode)Then Fix(MBFToNum(VS,3),'!')
                   Else Fix(IeeeToNum(VS,3),'!');
    207:If Length(VS)<8 Then Err(5) Else
        If(MbfMode)Then Fix(MBFToNum(VS,7),'#')
                   Else Fix(IeeeToNum(VS,7),'#');
    kMKI:Begin
     N:=ToInt;
     VS:=Chr(Lo(N))+Chr(Hi(N));
     VT:='$';
    End;
    209:Begin
     If(MbfMode)Then VS:=NumToMBF(X,3)
                Else VS:=NumToIeee(X,3);
     VT:='$';
    End;
    210:Begin
     If(MbfMode)Then VS:=NumToMBF(X,7)
                Else VS:=NumToIeee(X,7);
     VT:='$';
    End;
   End;
  End;
  Else SynErr;
 End;
End;

Var
 QbArgs:String;                          { COMMAND$ }

 { Fonctions de QBasic designees par un mot : UCASE$, LCASE$, LBOUND,
   UBOUND, CLNG, MKSMBF$, MKDMBF$, CVSMBF, CVDMBF, MKL$, CVL, COMMAND$,
   FREEFILE }
Function QbBuiltin(Const W:String):Boolean;
Var
 B:String[40];
 T:Char;
 A:PArr;
 N,I:Integer;
 L:LongInt;
Begin
 QbBuiltin:=False;
 If Not IsQbFunc(W)Then Exit;
 QbBuiltin:=True;
 Inc(CurrPos,Length(W));
 If Cur in['$','%','!','#','&']Then Inc(CurrPos);
 If W='COMMAND'Then Begin
  VS:=QbArgs;
  VT:='$';
  Exit;
 End;
 If W='FREEFILE'Then Begin
  I:=1;
  While(I<=MaxFile)and(FMode[I]<>#0)do Inc(I);
  If I>MaxFile Then Err(67)
               Else FixI(I);
  Exit;
 End;
 Expect('(');
 If(W='LBOUND')or(W='UBOUND')Then Begin
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  ReadVBase(B,T);
  A:=FindArrName(B,T);
  N:=1;
  If Accept(',')Then N:=EvalI;
  Expect(')');
  If ErrCode<>0 Then Exit;
  If A=NIL Then Begin
   Err(9);
   Exit;
  End;
  If(N<1)or(N>A^.NDim)Then Begin
   Err(9);
   Exit;
  End;
  If W='LBOUND'Then FixI(A^.Lo[N])
               Else FixI(A^.Dim[N]);
  Exit;
 End;
 Eval;
 Expect(')');
 If ErrCode<>0 Then Exit;
 If(W='UCASE')or(W='LCASE')Then Begin
  If VT<>'$'Then Begin
   Err(13);
   Exit;
  End;
  For I:=1 to Length(VS)do
   If W='UCASE'Then VS[I]:=UpCase(VS[I]) Else
   If VS[I]in['A'..'Z']Then VS[I]:=Chr(Ord(VS[I])+32);
 End
  Else
 If(W='CLNG')or(W='MKSMBF')or(W='MKDMBF')or(W='MKL')Then Begin
  NeedNum;
  If ErrCode<>0 Then Exit;
  If W='CLNG'Then Begin
   If(VN>2147483647.5)or(VN<-2147483648.5)Then Err(6)
                                           Else Fix(RoundI(VN),'#');
  End
   Else
  If W='MKL'Then Begin
   If(VN>2147483647.5)or(VN<-2147483648.5)Then Begin
    Err(6);
    Exit;
   End;
   L:=RoundI(VN);
   VS:=Chr(L And 255)+Chr((L Shr 8)And 255)+Chr((L Shr 16)And 255)+Chr((L Shr 24)And 255);
   VT:='$';
  End
   Else
  Begin
   If W='MKSMBF'Then VS:=NumToMBF(VN,3)
                Else VS:=NumToMBF(VN,7);
   VT:='$';
  End;
 End
  Else
 Begin
  If VT<>'$'Then Begin
   Err(13);
   Exit;
  End;
  If W='CVL'Then Begin
   If Length(VS)<4 Then Err(5)
    Else
   Begin
    L:=Ord(VS[1])Or(LongInt(Ord(VS[2]))Shl 8)Or(LongInt(Ord(VS[3]))Shl 16)Or(LongInt(Ord(VS[4]))Shl 24);
    Fix(L,'#');
   End;
  End
   Else
  If W='CVSMBF'Then Begin
   If Length(VS)<4 Then Err(5)
                   Else Fix(MBFToNum(VS,3),'!');
  End
   Else
  Begin
   If Length(VS)<8 Then Err(5)
                   Else Fix(MBFToNum(VS,7),'#');
  End;
 End;
End;

Procedure EvalPrimary;
Var
 C:Char;
 T,I,P:Integer;
 R:TRef;
 W:String;
Begin
 If ErrCode<>0 Then Exit;
 C:=NextCh;
 If C in['0'..'9','.','&']Then Begin
  If Not ScanNum(CurrLine,CurrPos,VN,VT,False)Then SynErr
   Else
  If Cur='&'Then Begin
   Inc(CurrPos);
   VT:='#';
  End;
 End
  Else
 If C='"'Then Begin
  Inc(CurrPos);
  T:=CurrPos;
  While(CurrPos<=Length(CurrLine))and(CurrLine[CurrPos]<>'"')do Inc(CurrPos);
  VS:=Copy(CurrLine,T,CurrPos-T);
  VT:='$';
  If CurrPos<=Length(CurrLine)Then Inc(CurrPos);
 End
  Else
 If C='('Then Begin
  Inc(CurrPos);
  Eval;
  Expect(')');
 End
  Else
 If C in['A'..'Z']Then Begin
   { QBasic : FUNCTION de l'utilisateur (dans la fonction elle-meme, son
     nom sans parenthese designe la valeur a rendre) }
  W:=PeekName;
  I:=FindProc(W);
  If(I>0)and(Procs[I].IsFunc)Then Begin
   P:=CurrPos+Length(W);
   If(P<=Length(CurrLine))and(CurrLine[P]in['$','%','!','#','&'])Then Inc(P);
   While(P<=Length(CurrLine))and(CurrLine[P]=' ')do Inc(P);
   If((P<=Length(CurrLine))and(CurrLine[P]='('))or(FrDepth=0)or
     Not(Frames[FrDepth].IsFunc and(Frames[FrDepth].Proc=I))Then Begin
    CurrPos:=P;
    CallFunc(I);
    Exit;
   End;
  End;
  If QbBuiltin(W)Then Exit;
  GetVarRef(R);
  If ErrCode=0 Then LoadRef(R);
 End
  Else
 If C>=#$81 Then Begin
  T:=TokAt(CurrPos);
  SkipTok;
  EvalFunc(T);
 End
  Else
 If(C=#0)or(C=':')Then Err(22)
                  Else SynErr;
End;

 { Saut vers une ligne }
Procedure GotoIdx(I:Integer);Begin
 LoadLine(I);
 CurrPos:=1;
 Jumped:=True;
 If(Tron)Then OutS('['+IntToStr(PA[I]^.Num)+']');
End;

Procedure JumpTo(N:Word);
Var
 I:Integer;
Begin
 If ErrCode<>0 Then Exit;
 If FindLine(N,I)Then GotoIdx(I)
                 Else Err(8);
End;

Procedure DoBreak(P:Integer);Begin
 BrkHit:=True;
 If CurrLinePtr>0 Then Begin
  If Not(IdeRun)Then ScreenMsg(MsgBreak+MsgAtLine+IntToStr(PA[CurrLinePtr]^.Num));
  ContOk:=True;
  ContPtr:=CurrLinePtr;
  ContPos:=P;
  ContJump:=True;
 End
  Else
 ScreenMsg(MsgBreak);
 StopExec:=True;
End;

 { Editeur de ligne (invite, INPUT, LINE INPUT, AUTO, EDIT) }
Function EditLine(Var S:String):Boolean;
Var
 SX,SY,I,Old,P:Integer;
 K:Char;
 Ins,Done:Boolean;
 Ext:String[20];
Begin
 EditLine:=False;
 SX:=WhereX;
 SY:=WhereY;
 I:=Length(S)+1;
 Old:=0;
 Ins:=False;
 Done:=False;
 Repeat
  GotoXY(SX,SY);
  CrtWrite(S);
  P:=Length(S);
  If Old>P Then Begin
   CrtWrite(Rep(' ',Old-P));
   P:=Old;
  End;
  P:=SX-1+P;
  If SY+P div ScrW>VBot-VTop+1 Then SY:=VBot-VTop+1-P div ScrW;
  Old:=Length(S);
  P:=SX-2+I;
  GotoXY(P mod ScrW+1,SY+P div ScrW);
  If(Done)Then Break;
  K:=GetKey;
  Ext:='';
  Case K of
   #0:Begin
    K:=GetKey;
    Case K of
     #71:I:=1;
     #75:If I>1 Then Dec(I);
     #77:If I<=Length(S)Then Inc(I);
     #79:I:=Length(S)+1;
     #82:Ins:=Not Ins;
     #83:Delete(S,I,1);
    End;
   End;
   #3:Exit;
   #8:If I>1 Then Begin
    Delete(S,I-1,1);
    Dec(I);
   End;
   #13:Done:=True;
   #27:Begin
    S:='';
    I:=1;
   End;
   Else If K>=' 'Then Ext:=K;
  End;
  If Ext<>''Then Begin
   If Ext[Length(Ext)]=#13 Then Begin
    Dec(Ext[0]);
    Done:=True;
   End;
   If Not(Ins)and(I<=Length(S))Then Delete(S,I,Length(Ext));
   Insert(Ext,S,I);
   Inc(I,Length(Ext));
   If Length(S)>254 Then S[0]:=#254;
   If I>Length(S)+1 Then I:=Length(S)+1;
  End;
  If(Done)Then I:=Length(S)+1;
 Until False;
 EditLine:=True;
End;

 { PRINT USING }
Function FmtNum(X:Double;B,A,Fl:Integer):String;
Var
 S,D:String;
 Neg:Boolean;
 W,E,I,Dg:Integer;
 M:Double;
Begin
 Neg:=X<0;
 X:=Abs(X);
 If A<0 Then I:=0
        Else I:=A;
 W:=B+A+1+Ord(Fl and 2<>0)+Ord(Fl and 97<>0);
 If Fl and 16<>0 Then Begin
  Inc(W,4);
  Dg:=B;
  If Fl and 97=0 Then Dec(Dg);
  E:=0;
  If X<>0 Then Begin
   E:=Trunc(Ln(X)/Ln(10))-Dg+1;
   M:=X/Pow10(E);
   While M>=Pow10(Dg)do Begin
    M:=M/10;
    Inc(E);
   End;
   While(M<Pow10(Dg-1))and(Dg>0)do Begin
    M:=M*10;
    Dec(E);
   End;
   M:=Int(M*Pow10(I)+0.5)/Pow10(I);
   If M>=Pow10(Dg)Then Begin
    M:=M/10;
    Inc(E);
   End;
   X:=M;
  End;
 End;
 Str(X:0:I,S);
 If A<0 Then Begin
  I:=Pos('.',S);
  If I>0 Then S[0]:=Chr(I-1);
 End;
 If((B=0)or(Fl and 16<>0)and(Dg=0))and(Copy(S,1,2)='0.')Then Delete(S,1,1);
 If Fl and 8<>0 Then Begin
  I:=Pos('.',S);
  If I=0 Then I:=Length(S)+1;
  D:=Copy(S,I,255);
  S:=Copy(S,1,I-1);
  I:=Length(S)-3;
  While I>0 do Begin
   Insert(',',S,I+1);
   Dec(I,3);
  End;
  S:=S+D;
 End;
 If Fl and 16<>0 Then Begin
  S:=S+'E';
  If E<0 Then S:=S+'-'
         Else S:=S+'+';
  S:=S+Z2(Abs(E));
 End;
 If Fl and 2<>0 Then S:='$'+S;
 D:='';
 If(Neg)Then D:='-' Else
 If Fl and 33<>0 Then D:='+' Else
 If Fl and 64<>0 Then D:=' ';
 If Fl and 96<>0 Then S:=S+D
                 Else S:=D+S;
 If Length(S)>W Then S:='%'+S Else
 If Fl and 4<>0 Then S:=Rep('*',W-Length(S))+S
                Else S:=Rep(' ',W-Length(S))+S;
 FmtNum:=S;
End;

Procedure DoUsing;
Var
 F,P,L,B,A,Fl,Q:Integer;
 NoNL:Boolean;

 Function FieldAt(J:Integer):Boolean;
 Var
  C,N:Char;
 Begin
  C:=SS[F][J];
  If J<L Then N:=SS[F][J+1]
         Else N:=#0;
  Case C of
   '!','&','#':FieldAt:=True;
   '\':Begin
    Q:=J+1;
    While(Q<=L)and(SS[F][Q]=' ')do Inc(Q);
    FieldAt:=(Q<=L)and(SS[F][Q]='\');
   End;
   '.':FieldAt:=N='#';
   '+':FieldAt:=N in['#','.','$','*'];
   '$':FieldAt:=N='$';
   '*':FieldAt:=N='*';
   Else FieldAt:=False;
  End;
 End;

 Function Lit(Wrap:Boolean):Boolean;Begin
  Lit:=False;
  Repeat
   If P>L Then Begin
    If Not(Wrap)Then Exit;
    P:=1;
   End;
   If FieldAt(P)Then Begin
    Lit:=True;
    Exit;
   End;
   If(SS[F][P]='_')and(P<L)Then Inc(P);
   OutS(SS[F][P]);
   Inc(P);
  Until False;
 End;

Begin
 EvalS;
 If ErrCode<>0 Then Exit;
 L:=Length(VS);
 F:=SSP+1;
 PushS(VS);
 If Not(Accept(';')or Accept(','))Then SynErr;
 If ErrCode<>0 Then Exit;
 Q:=0;
 For P:=1 to L do If FieldAt(P)Then Q:=1;
 If Q=0 Then Begin
  Err(5);
  Exit;
 End;
 P:=1;
 NoNL:=False;
 Repeat
  Lit(True);
  Eval;
  If ErrCode<>0 Then Exit;
  Case SS[F][P]of
   '!','&','\':Begin
    If VT<>'$'Then Begin
     Err(13);
     Exit;
    End;
    Case SS[F][P]of
     '!':Begin
      OutS(Copy(VS+' ',1,1));
      Inc(P);
     End;
     '&':Begin
      OutS(VS);
      Inc(P);
     End;
     Else Begin
      FieldAt(P);
      B:=Q-P+1;
      OutS(Copy(VS+Rep(' ',B),1,B));
      P:=Q+1;
     End;
    End;
   End;
   Else Begin
    If VT='$'Then Begin
     Err(13);
     Exit;
    End;
    Fl:=0;
    B:=0;
    A:=-1;
    If SS[F][P]='+'Then Begin
     Fl:=1;
     Inc(P);
    End;
    If Copy(SS[F],P,3)='**$'Then Begin
     Fl:=Fl or 6;
     B:=2;
     Inc(P,3);
    End
     Else
    If Copy(SS[F],P,2)='**'Then Begin
     Fl:=Fl or 4;
     B:=2;
     Inc(P,2);
    End
     Else
    If Copy(SS[F],P,2)='$$'Then Begin
     Fl:=Fl or 2;
     B:=1;
     Inc(P,2);
    End;
    While(P<=L)and(SS[F][P]in['#',','])do Begin
     If SS[F][P]=','Then Fl:=Fl or 8;
     Inc(B);
     Inc(P);
    End;
    If(P<=L)and(SS[F][P]='.')Then Begin
     A:=0;
     Inc(P);
     While(P<=L)and(SS[F][P]='#')do Begin
      Inc(A);
      Inc(P);
     End;
    End;
    If Copy(SS[F],P,4)='^^^^'Then Begin
     Fl:=Fl or 16;
     Inc(P,4);
    End;
    If(Fl and 1=0)and(P<=L)Then Begin
     If SS[F][P]='+'Then Begin
      Fl:=Fl or 32;
      Inc(P);
     End
      Else
     If SS[F][P]='-'Then Begin
      Fl:=Fl or 64;
      Inc(P);
     End;
    End;
    OutS(FmtNum(VN,B,A,Fl));
   End;
  End;
  If Accept(';')or Accept(',')Then Begin
   If(EndOfStmt)Then Begin
    NoNL:=True;
    Break;
   End;
  End
   Else
  Begin
   If Not(EndOfStmt)Then SynErr
                    Else Lit(False);
   Break;
  End;
 Until ErrCode<>0;
 If(ErrCode=0)and Not(NoNL)Then OutLn;
End;

 { PRINT, LPRINT, PRINT # }
Procedure DoPrint(Dev:Integer);
Var
 C:Char;
 NoNL:Boolean;
 N,W,P:Integer;
 S:String;
Begin
 OutF:=Dev;
 If(Dev=0)and Accept('#')Then Begin
  OutF:=CheckFile(EvalI,'O');
  If ErrCode<>0 Then Exit;
  If Not Accept(',')Then If Not(EndOfStmt)Then SynErr;
 End;
 If AcceptTok(kUSING)Then Begin
  DoUsing;
  Exit;
 End;
 NoNL:=False;
 W:=OutWidth;
 While(ErrCode=0)and Not(EndOfStmt)do Begin
  C:=NextCh;
  NoNL:=True;
  N:=TokAt(CurrPos);
  If C=';'Then Inc(CurrPos) Else
  If C=','Then Begin
   Inc(CurrPos);
   P:=OutCol;
   If(W<255)and(P>=W-W mod 14-14)Then OutLn
                                 Else OutS(Rep(' ',14-P mod 14));
  End
   Else
  If(N=kTAB)or(N=kSPC)Then Begin
   SkipTok;
   P:=EvalI;
   Expect(')');
   If ErrCode<>0 Then Exit;
   If P<0 Then P:=0;
   If(N=kTAB)and(P>0)Then Dec(P);
   If W<255 Then P:=P mod W;
   If N=kSPC Then OutS(Rep(' ',P))
    Else
   Begin
    N:=OutCol;
    If P>N Then OutS(Rep(' ',P-N)) Else
    If P<N Then Begin
     OutLn;
     OutS(Rep(' ',P));
    End;
   End;
  End
   Else
  Begin
   NoNL:=False;
   Eval;
   If ErrCode<>0 Then Exit;
   If VT='$'Then S:=VS
    Else
   Begin
    S:=NumToStr(VN,VT);
    P:=OutCol+Length(S);
    If(NextCh<>',')or((W<255)and(P>=W-W mod 14-14))or((P+1)mod 14<>0)Then S:=S+' ';
   End;
   P:=OutCol;
   If(W<255)and(P>0)and(P+Length(S)>W)Then OutLn;
   OutS(S);
  End;
 End;
 If(ErrCode=0)and Not(NoNL)Then OutLn;
End;

Procedure DoWrite;
Var
 S:String;
Begin
 OutF:=0;
 If Accept('#')Then Begin
  OutF:=CheckFile(EvalI,'O');
  If ErrCode<>0 Then Exit;
  If Not Accept(',')Then If Not(EndOfStmt)Then SynErr;
 End;
 While(ErrCode=0)and Not(EndOfStmt)do Begin
  Eval;
  If ErrCode<>0 Then Exit;
  If VT='$'Then S:='"'+VS+'"'
   Else
  Begin
   S:=NumToStr(VN,VT);
   If S[1]=' 'Then Delete(S,1,1);
  End;
  OutS(S);
  If Accept(',')or Accept(';')Then OutS(',')
                              Else Break;
 End;
 If ErrCode=0 Then OutLn;
End;

 { INPUT # et LINE INPUT # }
Procedure FileInput(IsLine:Boolean);
Var
 N,P:Integer;
 R:TRef;
 C:Char;
Begin
 N:=CheckFile(EvalI,'I');
 Expect(',');
 If ErrCode<>0 Then Exit;
 Repeat
  GetVarRef(R);
  If ErrCode<>0 Then Exit;
  If FEof(N)Then Begin
   Err(62);
   Exit;
  End;
  VS:='';
  C:=FGet(N);
  If(IsLine)Then Begin
   While Not(C in[#13,#10,#26])do Begin
    VS:=VS+C;
    C:=FGet(N);
   End;
  End
   Else
  Begin
   While C in[' ',#13,#10]do C:=FGet(N);
   If C=#26 Then Begin
    Err(62);
    Exit;
   End;
   If(C='"')and(R.T='$')Then Begin
    C:=FGet(N);
    While Not(C in['"',#26])do Begin
     VS:=VS+C;
     C:=FGet(N);
    End;
    C:=FGet(N);
    While C=' 'do C:=FGet(N);
   End
    Else
   Begin
    While Not(C in[',',#13,#10,#26])and((R.T='$')or(C<>' '))do Begin
     VS:=VS+C;
     C:=FGet(N);
    End;
    If R.T='$'Then VS:=RTrim(VS)
              Else While C=' 'do C:=FGet(N);
   End;
   If Not(C in[',',#13,#10,#26])Then FLook[N]:=Ord(C);
  End;
  If C=#13 Then Begin
   C:=FGet(N);
   If C<>#10 Then FLook[N]:=Ord(C);
  End;
  If R.T='$'Then VT:='$'
   Else
  Begin
   P:=1;
   If Not ScanNum(VS,P,VN,VT,True)Then Fix(0,'!');
  End;
  StoreVal(R);
 Until(IsLine)or Not Accept(',');
End;

 { INPUT et LINE INPUT au clavier }
Procedure DoInput(IsLine:Boolean);
Var
 Prompt,Ln:String;
 VarPos,P,Pass,N:Integer;
 NoCR,Ok:Boolean;
 R:TRef;
Begin
 If Accept('#')Then Begin
  FileInput(IsLine);
  Exit;
 End;
 NoCR:=Accept(';');
 Prompt:='';
 If NextCh='"'Then Begin
  Inc(CurrPos);
  P:=CurrPos;
  While(CurrPos<=Length(CurrLine))and(CurrLine[CurrPos]<>'"')do Inc(CurrPos);
  Prompt:=Copy(CurrLine,P,CurrPos-P);
  If CurrPos<=Length(CurrLine)Then Inc(CurrPos);
  If Accept(';')Then Begin
   If Not(IsLine)Then Prompt:=Prompt+'? ';
  End
   Else
  If Not Accept(',')Then Begin
   SynErr;
   Exit;
  End;
 End
  Else
 If Not(IsLine)Then Prompt:='? ';
 VarPos:=CurrPos;
 Repeat
  OutF:=0;
  OutS(Prompt);
  Ln:='';
  If Not EditLine(Ln)Then Begin
   OutLn;
   DoBreak(StmtPos);
   Exit;
  End;
  If Not(NoCR)Then OutLn;
  If(IsLine)Then Begin
   GetVarRef(R);
   VS:=Ln;
   VT:='$';
   StoreVal(R);
   Exit;
  End;
  Ok:=True;
  For Pass:=0 to 1 do Begin
   CurrPos:=VarPos;
   P:=1;
   Repeat
    GetVarRef(R);
    If ErrCode<>0 Then Exit;
    While(P<=Length(Ln))and(Ln[P]=' ')do Inc(P);
    If R.T='$'Then Begin
     If(P<=Length(Ln))and(Ln[P]='"')Then Begin
      Inc(P);
      N:=P;
      While(P<=Length(Ln))and(Ln[P]<>'"')do Inc(P);
      VS:=Copy(Ln,N,P-N);
      Inc(P);
      While(P<=Length(Ln))and(Ln[P]=' ')do Inc(P);
     End
      Else
     Begin
      N:=P;
      While(P<=Length(Ln))and(Ln[P]<>',')do Inc(P);
      VS:=RTrim(Copy(Ln,N,P-N));
     End;
     VT:='$';
    End
     Else
    Begin
     VN:=0;
     VT:='!';
     If(P<=Length(Ln))and(Ln[P]<>',')Then Ok:=ScanNum(Ln,P,VN,VT,True);
     While(P<=Length(Ln))and(Ln[P]=' ')do Inc(P);
     If ErrCode<>0 Then Begin
      ErrCode:=0;
      Ok:=False;
     End;
     If(R.T='%')and((VN<-32768)or(VN>32767))Then Ok:=False;
    End;
    If(Ok)and(Pass=1)Then StoreVal(R);
    If(Ok)Then Begin
     If Accept(',')Then Begin
      If(P<=Length(Ln))and(Ln[P]=',')Then Inc(P)
                                     Else Ok:=False;
     End
      Else
     Begin
      If P<=Length(Ln)Then Ok:=False;
      Break;
     End;
    End;
   Until Not(Ok);
   If Not(Ok)Then Break;
  End;
  If(Ok)or(ErrCode<>0)Then Exit;
  OutS(MsgRedo);
  OutLn;
 Until False;
End;

 { DATA, READ et RESTORE }
Function NextData:Boolean;
Var
 L:PLine;
 P,Q:Integer;
 C:Char;
Begin
 NextData:=False;
 While DataPtr<=NumberLine do Begin
  L:=PA[DataPtr];
  P:=DataPos;
  If Not(DataIn)Then Begin
   While P<=Length(L^.Text)do Begin
    C:=L^.Text[P];
    If C='"'Then Begin
     Repeat
      Inc(P);
     Until(P>Length(L^.Text))or(L^.Text[P]='"');
     Inc(P);
    End
     Else
    If(C='''')or(C=Chr($80+kREM))Then P:=256 Else
    If C=Chr($80+kDATA)Then Begin
     DataIn:=True;
     Inc(P);
     Break;
    End
     Else
    If C=#$FF Then Inc(P,2)
              Else Inc(P);
   End;
   If Not(DataIn)Then Begin
    Inc(DataPtr);
    DataPos:=1;
    Continue;
   End;
  End;
  While(P<=Length(L^.Text))and(L^.Text[P]=' ')do Inc(P);
  If(P<=Length(L^.Text))and(L^.Text[P]='"')Then Begin
   Inc(P);
   Q:=P;
   While(P<=Length(L^.Text))and(L^.Text[P]<>'"')do Inc(P);
   VS:=Copy(L^.Text,Q,P-Q);
   While(P<=Length(L^.Text))and Not(L^.Text[P]in[',',':'])do Inc(P);
  End
   Else
  Begin
   Q:=P;
   While(P<=Length(L^.Text))and Not(L^.Text[P]in[',',':'])do Inc(P);
   VS:=RTrim(Copy(L^.Text,Q,P-Q));
  End;
  If(P<=Length(L^.Text))and(L^.Text[P]=',')Then Inc(P)
                                           Else DataIn:=False;
  DataPos:=P;
  DataLine:=L^.Num;
  NextData:=True;
  Exit;
 End;
End;

Procedure DoRead;
Var
 R:TRef;
 P:Integer;
Begin
 Repeat
  GetVarRef(R);
  If ErrCode<>0 Then Exit;
  If Not NextData Then Begin
   Err(4);
   Exit;
  End;
  If R.T='$'Then VT:='$'
   Else
  Begin
   P:=1;
   VN:=0;
   VT:='!';
   If VS<>''Then Begin
    If Not ScanNum(VS,P,VN,VT,True)or(P<=Length(VS))Then Begin
     ForceLine:=DataLine;
     SynErr;
     Exit;
    End;
   End;
  End;
  StoreVal(R);
 Until(ErrCode<>0)or Not Accept(',');
End;

Procedure DoRestore;
Var
 I:Integer;
Begin
 DataPtr:=1;
 DataPos:=1;
 DataIn:=False;
 If(LabelNext)Then Begin
  I:=ParseLabel;
  If ErrCode=0 Then DataPtr:=I;
 End;
End;

 { Fichiers : OPEN et CLOSE }
Function IOErr(R:Integer):Integer;Begin
 Case R of
  2:IOErr:=53;
  3:IOErr:=76;
  4:IOErr:=67;
  5:IOErr:=75;
  15:IOErr:=68;
  17:IOErr:=74;
  100:IOErr:=62;
  101:IOErr:=61;
  150:IOErr:=70;
  152:IOErr:=71;
  Else IOErr:=57;
 End;
End;

Function ReadWord:TKey;
Var
 K:TKey;
Begin
 K:='';
 SkipSp;
 While Cur in['A'..'Z']do Begin
  K:=K+Cur;
  Inc(CurrPos);
 End;
 ReadWord:=K;
End;

Procedure CloseFile(N:Integer);Begin
 If FMode[N]<>#0 Then Begin
  {$I-}
  If FMode[N]='R'Then Begin
   Close(FR[N]);
   FreeMem(FBuf[N],FLen[N]);
   DropFields(N,NIL);
  End
   Else
  Close(FT[N]);
  {$I+}
  If IoResult<>0 Then;
  SetStrP(@FNm[N],'');
  FMode[N]:=#0;
 End;
End;

Procedure CloseAll;
Var
 N:Integer;
Begin
 For N:=1 to MaxFile do CloseFile(N);
End;

Procedure DoOpen;
Var
 M:Char;
 N,E,K,RL:Integer;
 W:TKey;
Begin
 EvalS;
 K:=SSP;
 PushS(VS);
 M:=' ';
 N:=0;
 RL:=128;
 If AcceptTok(kFOR)Then Begin
  If AcceptTok(kINPUT)Then M:='I'
   Else
  Begin
   W:=ReadWord;
   If W='OUTPUT'Then M:='O' Else
   If W='APPEND'Then M:='A' Else
   If W='RANDOM'Then M:='R'
                Else SynErr;
  End;
  If ReadWord<>'AS'Then SynErr;
  Accept('#');
  N:=EvalI;
  If AcceptTok(kLEN)Then Begin
   Expect('=');
   RL:=EvalI;
  End;
 End
  Else
 If ErrCode=0 Then Begin
  M:=' ';
  If VS<>''Then M:=UpCase(VS[1]);
  Expect(',');
  Accept('#');
  N:=EvalI;
  Expect(',');
  EvalS;
  If ErrCode=0 Then SS[K+1]:=VS;
  If Accept(',')Then RL:=EvalI;
 End;
 If ErrCode<>0 Then Exit;
 If(N<1)or(N>MaxFile)Then Err(52) Else
 If FMode[N]<>#0 Then Err(55) Else
 If(RL<1)or(RL>32767)Then Err(5) Else
 If Not(M in['I','O','A','R'])Then Err(54);
 If ErrCode<>0 Then Exit;
 Assign(FT[N],SS[K+1]);
 Assign(FR[N],SS[K+1]);
 {$I-}
 Case M of
  'I':Reset(FT[N]);
  'O':Rewrite(FT[N]);
  'R':Begin
   Reset(FR[N],1);
   If IoResult<>0 Then Rewrite(FR[N],1);
  End;
  Else Begin
   Append(FT[N]);
   If IoResult<>0 Then Rewrite(FT[N]);
  End;
 End;
 {$I+}
 E:=IoResult;
 If E<>0 Then Err(IOErr(E))
  Else
 Begin
  FMode[N]:=M;
  FCol[N]:=0;
  FCnt[N]:=0;
  FLook[N]:=-1;
  SetStrP(@FNm[N],SS[K+1]);
  If M='R'Then Begin
   FBuf[N]:=Alloc(RL);
   If FBuf[N]=NIL Then Begin
    {$I-}Close(FR[N]);{$I+}
    If IoResult<>0 Then;
    FMode[N]:=#0;
    Exit;
   End;
   FillChar(FBuf[N]^,RL,0);
   FLen[N]:=RL;
   FRec[N]:=0;
   FREof[N]:=False;
  End;
 End;
 SSP:=K;
End;

Procedure DoClose;
Var
 N:Integer;
Begin
 If(EndOfStmt)Then CloseAll
  Else
 Repeat
  Accept('#');
  N:=EvalI;
  If ErrCode<>0 Then Exit;
  If(N<1)or(N>MaxFile)Then Err(52)
                      Else CloseFile(N);
 Until Not Accept(',');
End;

 { Fichiers a acces direct : FIELD, GET, PUT, LSET et RSET }
Procedure SyncFields(N:Integer);
Var
 P:PField;
 S:String;
Begin
 P:=FieldList;
 While P<>NIL do Begin
  If P^.F=N Then Begin
   S[0]:=Chr(P^.Len);
   Move(FBuf[N]^[P^.Ofs],S[1],P^.Len);
   SetStrP(P^.P,S);
  End;
  P:=P^.Next;
 End;
End;

Procedure DoField;
Var
 N,W,O:Integer;
 R:TRef;
 P:PField;
Begin
 Accept('#');
 N:=CheckFile(EvalI,'R');
 O:=0;
 While(ErrCode=0)and Accept(',')do Begin
  W:=EvalB;
  If ReadWord<>'AS'Then SynErr;
  GetVarRef(R);
  If ErrCode<>0 Then Exit;
  If R.T<>'$'Then Err(13) Else
  If O+W>FLen[N]Then Err(50)
   Else
  Begin
   DropFields(0,R.P);
   P:=Alloc(SizeOf(TField));
   If P=NIL Then Exit;
   P^.F:=N;
   P^.Ofs:=O;
   P^.Len:=W;
   P^.P:=R.P;
   P^.Next:=FieldList;
   FieldList:=P;
   Inc(O,W);
  End;
 End;
 If ErrCode=0 Then SyncFields(N);
End;

Procedure DoFileGetPut(IsPut:Boolean);
Var
 N,E:Integer;
 Rec:Double;
 Got:Word;
Begin
 Accept('#');
 N:=CheckFile(EvalI,'R');
 If ErrCode<>0 Then Exit;
 Rec:=FRec[N]+1;
 If Accept(',')Then Rec:=Int(EvalN);
 If ErrCode<>0 Then Exit;
 If(Rec<1)or(Rec>16777215.0)Then Begin
  Err(63);
  Exit;
 End;
 {$I-}
 Seek(FR[N],(Trunc(Rec)-1)*LongInt(FLen[N]));
 If(IsPut)Then BlockWrite(FR[N],FBuf[N]^,FLen[N])
  Else
 Begin
  FillChar(FBuf[N]^,FLen[N],0);
  Got:=0;
  If FilePos(FR[N])<FileSize(FR[N])Then BlockRead(FR[N],FBuf[N]^,FLen[N],Got);
  FREof[N]:=Got<FLen[N];
  SyncFields(N);
 End;
 {$I+}
 E:=IoResult;
 If E<>0 Then Err(IOErr(E));
 FRec[N]:=Trunc(Rec);
End;

Procedure DoLRSet(IsR:Boolean);
Var
 R:TRef;
 P:PField;
 L:Integer;
 S:String;
Begin
 GetVarRef(R);
 If(ErrCode=0)and(R.T<>'$')Then Err(13);
 Expect('=');
 If ErrCode=0 Then EvalS;
 If ErrCode<>0 Then Exit;
 P:=FieldList;
 While(P<>NIL)and(P^.P<>R.P)do P:=P^.Next;
 If P<>NIL Then L:=P^.Len Else
 If PStrPtr(R.P)^=NIL Then L:=0
                      Else L:=Length(PStrPtr(R.P)^^);
 If Length(VS)>L Then VS[0]:=Chr(L);
 If(IsR)Then S:=Rep(' ',L-Length(VS))+VS
        Else S:=VS+Rep(' ',L-Length(VS));
 If P<>NIL Then Move(S[1],FBuf[P^.F]^[P^.Ofs],L);
 SetStrP(R.P,S);
End;

 { Reference a un tableau (nom seul ou element de depart) }
Procedure ArrRef(Var A:PArr;Var O:Word);
Var
 B:String[40];
 T:Char;
 P:Integer;
 R:TRef;
Begin
 O:=0;
 A:=NIL;
 SkipSp;
 P:=CurrPos;
 If Not(Cur in['A'..'Z'])Then Begin
  SynErr;
  Exit;
 End;
 ReadVBase(B,T);
 If Cur in['(','[']Then Begin
  CurrPos:=P;
  GetVarRef(R);
  If ErrCode<>0 Then Exit;
  A:=LastArr;
  If A<>NIL Then O:=LongInt(R.P)-LongInt(A^.Data);
 End
  Else
 A:=FindArrName(B,T);
 If A=NIL Then Err(5);
End;

 { BSAVE "fichier",deplacement,longueur et BLOAD "fichier"[,deplacement] }
Procedure DoBSaveLoad(IsLoad:Boolean);
Var
 F:File;
 H:Array[0..6]of Byte;
 Buf:Array[0..255]of Byte;
 K,E,I:Integer;
 S,O,L,N,R:Word;
 HasO:Boolean;
Begin
 EvalS;
 K:=SSP;
 PushS(VS);
 S:=DefSeg;
 O:=0;
 L:=0;
 HasO:=Accept(',');
 If(HasO)Then O:=Word(RoundI(EvalN));
 If Not(IsLoad)Then Begin
  Expect(',');
  L:=Word(RoundI(EvalN));
 End;
 If ErrCode<>0 Then Exit;
 Assign(F,SS[K+1]);
 {$I-}
 If(IsLoad)Then Begin
  Reset(F,1);
  E:=IoResult;
  If E=0 Then Begin
   BlockRead(F,H,7,R);
   If(R<7)or(H[0]<>$FD)Then E:=-1
    Else
   Begin
    If Not(HasO)Then Begin
     S:=H[1]+H[2]*256;
     O:=H[3]+H[4]*256;
    End;
    L:=H[5]+H[6]*256;
    While L>0 do Begin
     N:=SizeOf(Buf);
     If N>L Then N:=L;
     BlockRead(F,Buf,N,R);
     If R=0 Then L:=0;
     For I:=0 to Integer(R)-1 do PokeB(S,O+I,Buf[I]);
     Inc(O,R);
     Dec(L,R);
    End;
   End;
   Close(F);
  End;
 End
  Else
 Begin
  Rewrite(F,1);
  E:=IoResult;
  If E=0 Then Begin
   H[0]:=$FD;
   H[1]:=Lo(S);
   H[2]:=Hi(S);
   H[3]:=Lo(O);
   H[4]:=Hi(O);
   H[5]:=Lo(L);
   H[6]:=Hi(L);
   BlockWrite(F,H,7);
   While L>0 do Begin
    N:=SizeOf(Buf);
    If N>L Then N:=L;
    For I:=0 to N-1 do Buf[I]:=PeekB(S,O+I);
    BlockWrite(F,Buf,N);
    Inc(O,N);
    Dec(L,N);
   End;
   Close(F);
  End;
 End;
 {$I+}
 If IoResult<>0 Then;
 If E<0 Then Err(54) Else
 If E>0 Then Err(IOErr(E));
 SSP:=K;
End;

 { CALL et CALLS : appel d'une routine en langage machine (DEF SEG:adresse).
   CALL passe le deplacement de chaque variable, CALLS son adresse longue. }
Procedure DoCall(IsS:Boolean);
Var
 K:TKey;
 V:PVar;
 R:TRef;
 N:Integer;
 A:Array[1..MaxParm]of Pointer;
 P:Pointer;
 SaveDS:Word;
Begin
 If Not(NextCh in['A'..'Z'])Then Begin
  SynErr;
  Exit;
 End;
 ReadName(K);
 V:=FindVar(K);
 VN:=0;
 If V<>NIL Then Begin
  R.T:=K[Length(K)];
  R.P:=@V^.Value;
  LoadRef(R);
  If VT='$'Then Err(13);
 End;
 P:=NIL;
 
 N:=0;
 If Accept('(')Then Begin
  Repeat
   If N>=MaxParm Then SynErr;
   GetVarRef(R);
   If ErrCode<>0 Then Exit;
   Inc(N);
   A[N]:=R.P;
  Until Not Accept(',');
  Expect(')');
 End;
 If ErrCode<>0 Then Exit;
 
  Err(5);
 
End;

Procedure SetPal(A,C:Integer);

Begin
 If(InGraph)Then SetPalette(GColor(A),C)
            Else SetPalette(A And 15,C);
End;

Procedure DoPalette;
Var
 X:Double;
 L:LongInt;
 A,C,I:Integer;
 Arr:PArr;
 O:Word;
 Pal:PaletteType;
Begin
 If(EndOfStmt)Then Begin
  If(InGraph)and(GMode=13)Then Pal256 Else
  If(InGraph)Then Begin
   GetDefaultPalette(Pal);
   SetAllPalette(Pal);
  End;
  Exit;
 End;
  { QBasic, SCREEN 12 et 13 : PALETTE attribut, rouge + 256 * vert +
    65536 * bleu (0 a 63 chacune) }
 If(InGraph)and(GMode in[12,13])and(NextCh<>Chr($80+kUSING))Then Begin
  A:=EvalI;
  Expect(',');
  X:=EvalN;
  If ErrCode<>0 Then Exit;
  If(X<0)or(X>4144959.0)or(A<0)or(A>ColMask)Then Begin
   Err(5);
   Exit;
  End;
  L:=Trunc(X);
  SetPalRGB(A,L And 63,(L Shr 8)And 63,(L Shr 16)And 63);
  Exit;
 End;
 If AcceptTok(kUSING)Then Begin
  ArrRef(Arr,O);
  If ErrCode<>0 Then Exit;
  If Arr^.Name[Length(Arr^.Name)]<>'%'Then Err(13) Else
  If O+32>Arr^.Size Then Err(5)
   Else
  For I:=0 to 15 do Begin
   C:=PInt(@Arr^.Data^[O+I*2])^;
   If(C>=0)and(C<=63)Then SetPal(I,C);
  End;
  Exit;
 End;
 A:=EvalI;
 Expect(',');
 C:=EvalI;
 If ErrCode<>0 Then Exit;
 If(A<0)or(A>15)or(C<-1)or(C>63)Then Err(5) Else
 If C>=0 Then SetPal(A,C);
End;

Procedure DoWait;
Var
 P:Word;
 A,X:Integer;
Begin
 P:=Word(RoundI(EvalN));
 Expect(',');
 A:=EvalB;
 X:=0;
 If Accept(',')Then X:=EvalB;
 
End;

 { Affectations et declarations }
Procedure DoLet;
Var
 R:TRef;
Begin
 GetVarRef(R);
 Expect('=');
 If ErrCode<>0 Then Exit;
 Eval;
 StoreVal(R);
End;

Procedure DoMidStmt;
Var
 R:TRef;
 N,M,I:Integer;
 S:String;
Begin
 Expect('(');
 GetVarRef(R);
 If(ErrCode=0)and(R.T<>'$')Then Err(13);
 Expect(',');
 N:=EvalB;
 M:=255;
 If Accept(',')Then M:=EvalB;
 Expect(')');
 Expect('=');
 If ErrCode<>0 Then Exit;
 EvalS;
 If ErrCode<>0 Then Exit;
 S:=VS;
 LoadRef(R);
 If(N=0)or(N>Length(VS))Then Begin
  Err(5);
  Exit;
 End;
 If M>Length(S)Then M:=Length(S);
 If M>Length(VS)-N+1 Then M:=Length(VS)-N+1;
 For I:=1 to M do VS[N+I-1]:=S[I];
 SetStrP(R.P,VS);
End;

 { QBasic : DIM [SHARED] nom[(bornes)] [AS type] [, ...] et REDIM ;
   bornes : [inf TO] sup, ... ; type : INTEGER, LONG, SINGLE, DOUBLE,
   STRING [* n] ou un type defini par TYPE ... END TYPE }
Procedure DimArr(Const B:String;T:Char;N:Integer;Var L,D:Array of Integer;IsRedim:Boolean);
Var
 K:TKey;
 A,P,Q:PArr;
 I:Integer;
Begin
 K:=ScopeKey(B,TKeyOf(B,T));
 A:=FindArr(K);
 If A<>NIL Then Begin
  If Not(IsRedim)Then Begin
   Err(10);
   Exit;
  End;
  P:=ArrList;
  Q:=NIL;
  While(P<>NIL)and(P<>A)do Begin
   Q:=P;
   P:=P^.Next;
  End;
  If Q=NIL Then ArrList:=A^.Next
           Else Q^.Next:=A^.Next;
  FreeArr(A);
 End;
 For I:=0 to N-1 do ArrLo[I]:=L[I];
 ArrLoSet:=True;
 MakeArr(K,N,D);
 ArrLoSet:=False;
End;

Procedure DoDim(IsRedim:Boolean);
Var
 B,W:String[40];
 T:Char;
 D,L:Array[0..MaxDim-1]of Integer;
 N,Ty,F:Integer;
 IsA,IsShr,HasAs:Boolean;
Begin
 IsShr:=AcceptWord('SHARED');
 Repeat
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  B:='';
  While Cur in['A'..'Z','0'..'9','.']do Begin
   If Length(B)<37 Then B:=B+Cur;
   Inc(CurrPos);
  End;
  T:=' ';
  If Cur in['%','!','#','$','&']Then Begin
   T:=Cur;
   Inc(CurrPos);
  End;
  IsA:=False;
  N:=0;
  If Accept('(')or Accept('[')Then Begin
   IsA:=True;
   Repeat
    If N>=MaxDim Then Begin
     Err(9);
     Exit;
    End;
    L[N]:=OptBase;
    D[N]:=EvalI;
    If AcceptTok(kTO)Then Begin
     L[N]:=D[N];
     D[N]:=EvalI;
    End;
    Inc(N);
    If ErrCode<>0 Then Exit;
   Until Not Accept(',');
   If Not(Accept(')')or Accept(']'))Then Begin
    SynErr;
    Exit;
   End;
  End;
  Ty:=0;
  HasAs:=AcceptWord('AS');
  If(HasAs)Then Begin
   W:=PeekName;
   Inc(CurrPos,Length(W));
   T:=TypeCode(W);
   If(W='STRING')and Accept('*')Then EvalI;
   If T=' 'Then Begin
    Ty:=FindType(W);
    If Ty=0 Then Begin
     Err(47);
     Exit;
    End;
    T:='R';
   End;
  End;
  If T=' 'Then Begin
   T:=DeclType(B);
   If T=' 'Then T:=DefT[B[1]];
  End;
  If(HasAs)Then AddDecl(B,T,Ty);
  If(IsShr)and(FrDepth=0)Then AddShared(B,1);
  If ErrCode<>0 Then Exit;
  If T='R'Then Begin
   For F:=TyF1[Ty]to TyFN[Ty]do Begin
    AddDecl(Copy(B+'.'+FdName[F],1,37),FdT[F],0);
    If(IsA)Then DimArr(Copy(B+'.'+FdName[F],1,37),FdT[F],N,L,D,IsRedim);
    If ErrCode<>0 Then Exit;
   End;
  End
   Else
  If(IsA)Then DimArr(B,T,N,L,D,IsRedim);
  If ErrCode<>0 Then Exit;
 Until Not Accept(',');
End;

Procedure DoErase;
Var
 B:String[40];
 T:Char;
 A,P,Q:PArr;
Begin
 Repeat
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  ReadVBase(B,T);
  If Accept('(')Then Expect(')');
  A:=FindArrName(B,T);
  If A=NIL Then Begin
   Err(5);
   Exit;
  End;
  P:=ArrList;
  Q:=NIL;
  While(P<>NIL)and(P<>A)do Begin
   Q:=P;
   P:=P^.Next;
  End;
  If P=NIL Then Begin
    { tableau passe en parametre : remis a zero }
   FillChar(A^.Data^,A^.Size,0);
  End
   Else
  Begin
   If Q=NIL Then ArrList:=A^.Next
            Else Q^.Next:=A^.Next;
   FreeArr(A);
  End;
 Until Not Accept(',');
End;

Procedure DoOption;
Var
 N:Word;
Begin
 If ReadWord<>'BASE'Then Begin
  SynErr;
  Exit;
 End;
 N:=ParseLineNum;
 If N>1 Then SynErr Else
 If ArrList<>NIL Then Err(10)
                 Else OptBase:=N;
End;

Procedure DoDef;
Var
 K:TKey;
 F:PFn;
Begin
 If AcceptTok(kFN)Then Begin
  If CurrLinePtr=0 Then Begin
   Err(12);
   Exit;
  End;
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  ReadName(K);
  F:=FnList;
  While(F<>NIL)and(F^.Name<>K)do F:=F^.Next;
  If F=NIL Then Begin
   F:=Alloc(SizeOf(TFn)-41+Length(K));
   If F=NIL Then Exit;
   F^.Name:=K;
   F^.Next:=FnList;
   FnList:=F;
  End;
  F^.LinePtr:=CurrLinePtr;
  F^.Pos:=CurrPos;
  SkipStmt;
 End
  Else
 If AcceptTok(kUSR)Then Begin
  K:='0';
  If Cur in['0'..'9']Then Begin
   K:=Cur;
   Inc(CurrPos);
  End;
  Expect('=');
  UsrAddr[Ord(K[1])-48]:=Word(RoundI(EvalN));
  If ErrCode=0 Then UsrDef:=UsrDef or(1 shl(Ord(K[1])-48));
 End
  Else
 Begin
  If ReadWord<>'SEG'Then Begin
   SynErr;
   Exit;
  End;
  
   DefSeg:=0;
  
  If Accept('=')Then DefSeg:=Word(RoundI(EvalN));
 End;
End;

Procedure DoDefType(T:Integer);
Var
 C,D,E,F:Char;
Begin
 Case T of
  44:C:='$';
  45:C:='%';
  46:C:='!';
  Else C:='#';
 End;
 Repeat
  D:=NextCh;
  If Not(D in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  Inc(CurrPos);
  E:=D;
  If Accept('-')Then Begin
   E:=NextCh;
   If Not(E in['A'..'Z'])Then Begin
    SynErr;
    Exit;
   End;
   Inc(CurrPos);
  End;
  For F:=D to E do DefT[F]:=C;
 Until Not Accept(',');
End;

Procedure DoSwap;
Var
 A,B:TRef;
 Buf:Array[0..7]of Byte;
Begin
 GetVarRef(A);
 Expect(',');
 GetVarRef(B);
 If ErrCode<>0 Then Exit;
 If A.T<>B.T Then Begin
  Err(13);
  Exit;
 End;
 Move(A.P^,Buf,ESize(A.T));
 Move(B.P^,A.P^,ESize(A.T));
 Move(Buf,B.P^,ESize(A.T));
End;

 { Recherche du NEXT (ou WEND) correspondant, en sautant les blocs imbriques }
 { ==================================================================== }
 { QBasic : analyse instruction par instruction des blocs               }
 { ==================================================================== }
 { StmtHead reconnait l'instruction qui commence a la position courante }
 { (et avance apres ses mots) : IF bloc (THEN suivi de rien), IF d'une  }
 { ligne (saute jusqu'a la fin de la ligne), ELSE, ELSEIF, END IF, DO,  }
 { LOOP, SELECT CASE, CASE, CASE ELSE, END SELECT, FOR, NEXT, WHILE,    }
 { WEND, SUB, FUNCTION, END SUB, END FUNCTION, TYPE, END TYPE. BlkScan  }
 { parcourt les instructions suivantes en comptant les blocs imbriques  }
 { jusqu'a l'instruction cherchee. Les mots-cles reconnus seulement en  }
 { tete d'instruction : FOR de OPEN ... FOR, WHILE de DO WHILE ou       }
 { EXIT FOR ne sont pas comptes.                                        }
Const
 hOTHER=0;hBIF=1;hSIF=2;hELSE=3;hELSEIF=4;hENDIF=5;hDO=6;hLOOP=7;hSELECT=8;
 hCASE=9;hCASEELSE=10;hENDSEL=11;hFOR=12;hNEXT=13;hWHILE=14;hWEND=15;
 hSUB=16;hFUNC=17;hENDSUB=18;hENDFUNC=19;hTYPE=20;hENDTYPE=21;
 msIF=1;msENDIF=2;msLOOP=3;msCASE=4;msENDSEL=5;msNEXT=6;msWEND=7;msENDTYPE=8;

 { CurrPos juste apres IF : THEN est-il suivi de rien (IF bloc) ? }
Function IsBlockIf:Boolean;
Var
 P,T:Integer;
 C:Char;
Begin
 IsBlockIf:=False;
 P:=CurrPos;
 While P<=Length(CurrLine)do Begin
  C:=CurrLine[P];
  If C='"'Then Begin
   Inc(P);
   While(P<=Length(CurrLine))and(CurrLine[P]<>'"')do Inc(P);
   Inc(P);
   Continue;
  End;
  If C=''''Then Exit;
  T:=TokAt(P);
  If T=kTHEN Then Begin
   Inc(P);
   While(P<=Length(CurrLine))and(CurrLine[P]in[' ',#9])do Inc(P);
   IsBlockIf:=(P>Length(CurrLine))or(CurrLine[P]='''')or(TokAt(P)=kREM);
   Exit;
  End;
  If T=kGOTO Then Exit;
  If C=#$FF Then Inc(P,2)
            Else Inc(P);
 End;
End;

Function StmtHead:Integer;
Var
 T:Integer;
 W:String;
Begin
 StmtHead:=hOTHER;
 SkipSp;
 T:=TokAt(CurrPos);
 If T>0 Then Begin
  Case T of
   kIF:Begin
    SkipTok;
    If(IsBlockIf)Then StmtHead:=hBIF
     Else
    Begin
     StmtHead:=hSIF;
     CurrPos:=Length(CurrLine)+1;
    End;
   End;
   kELSE:Begin
    SkipTok;
    StmtHead:=hELSE;
   End;
   kEND:Begin
    SkipTok;
    If AcceptTok(kIF)Then StmtHead:=hENDIF Else
    If AcceptWord('SELECT')Then StmtHead:=hENDSEL Else
    If AcceptWord('SUB')Then StmtHead:=hENDSUB Else
    If AcceptWord('FUNCTION')Then StmtHead:=hENDFUNC Else
    If AcceptWord('TYPE')Then StmtHead:=hENDTYPE;
   End;
   kFOR:Begin
    SkipTok;
    StmtHead:=hFOR;
   End;
   kNEXT:Begin
    SkipTok;
    StmtHead:=hNEXT;
   End;
   kWHILE:Begin
    SkipTok;
    StmtHead:=hWHILE;
   End;
   kWEND:Begin
    SkipTok;
    StmtHead:=hWEND;
   End;
  End;
  Exit;
 End;
 W:=PeekWord;
 If(W='')or(AssignAfter(Length(W)))Then Exit;
 If W='DO'Then T:=hDO Else
 If W='LOOP'Then T:=hLOOP Else
 If W='SELECT'Then T:=hSELECT Else
 If W='CASE'Then T:=hCASE Else
 If W='ELSEIF'Then T:=hELSEIF Else
 If W='SUB'Then T:=hSUB Else
 If W='FUNCTION'Then T:=hFUNC Else
 If W='TYPE'Then T:=hTYPE
            Else Exit;
 Inc(CurrPos,Length(W));
 If(T=hCASE)and AcceptTok(kELSE)Then T:=hCASEELSE;
 StmtHead:=T;
End;

Function BlkScan(Mode:Integer):Integer;
Var
 Depth,H,T:Integer;
 C:Char;
Begin
 BlkScan:=0;
 Depth:=0;
 Repeat
  SkipSp;
  C:=Cur;
  If(C=#0)or(C='''')Then Begin
   If(CurrLinePtr=0)or(CurrLinePtr>=NumberLine)Then Exit;
   LoadLine(CurrLinePtr+1);
   CurrPos:=1;
   Continue;
  End;
  If C=':'Then Begin
   Inc(CurrPos);
   Continue;
  End;
  T:=TokAt(CurrPos);
  If T=kREM Then Begin
   CurrPos:=Length(CurrLine)+1;
   Continue;
  End;
  If T=kDATA Then Begin
   SkipTok;
   SkipData;
   Continue;
  End;
  H:=StmtHead;
  Case Mode of
   msIF,msENDIF:Case H of
    hBIF:Inc(Depth);
    hENDIF:If Depth=0 Then Begin
     BlkScan:=H;
     Exit;
    End
     Else
    Dec(Depth);
    hELSE,hELSEIF:If(Depth=0)and(Mode=msIF)Then Begin
     BlkScan:=H;
     Exit;
    End;
   End;
   msLOOP:Case H of
    hDO:Inc(Depth);
    hLOOP:If Depth=0 Then Begin
     BlkScan:=H;
     Exit;
    End
     Else
    Dec(Depth);
   End;
   msCASE,msENDSEL:Case H of
    hSELECT:Inc(Depth);
    hENDSEL:If Depth=0 Then Begin
     BlkScan:=H;
     Exit;
    End
     Else
    Dec(Depth);
    hCASE,hCASEELSE:If(Depth=0)and(Mode=msCASE)Then Begin
     BlkScan:=H;
     Exit;
    End;
   End;
   msWEND:Case H of
    hWHILE:Inc(Depth);
    hWEND:If Depth=0 Then Begin
     BlkScan:=H;
     Exit;
    End
     Else
    Dec(Depth);
   End;
   msENDTYPE:If H=hENDTYPE Then Begin
    BlkScan:=H;
    Exit;
   End;
   msNEXT:Case H of
    hFOR:Inc(Depth);
    hNEXT:Begin
     Repeat
      If NextCh in['A'..'Z']Then Begin
       While Cur in['A'..'Z','0'..'9','.']do Inc(CurrPos);
       If Cur in['%','!','#','$','&']Then Inc(CurrPos);
      End;
      If Depth=0 Then Begin
       BlkScan:=H;
       Exit;
      End;
      Dec(Depth);
     Until Not Accept(',');
    End;
   End;
  End;
   { debut d'une autre procedure : le bloc n'est pas termine }
  If H in[hSUB,hFUNC]Then Exit;
  If H=hSIF Then Continue;
  SkipStmt;
  If TokAt(CurrPos)=kELSE Then CurrPos:=Length(CurrLine)+1;
 Until False;
End;

Function ScanTo(Open,Close:Integer):Boolean;Begin
 If Close=kNEXT Then ScanTo:=BlkScan(msNEXT)<>0
                Else ScanTo:=BlkScan(msWEND)<>0;
End;

 { Controle du deroulement }
Procedure DoNext;
Var
 R:TRef;
 I:Integer;
Begin
 Repeat
  If ForSP=0 Then Begin
   Err(1);
   Exit;
  End;
  I:=ForSP;
  If Not(EndOfStmt)Then Begin
   GetVarRef(R);
   If ErrCode<>0 Then Exit;
   While(I>0)and(ForStk[I].P<>R.P)do Dec(I);
   If I=0 Then Begin
    Err(1);
    Exit;
   End;
  End;
  ForSP:=I;
  With ForStk[I]do Begin
   R.P:=P;
   R.T:=T;
   LoadRef(R);
   StoreNum(R,VN+Stp);
   If ErrCode<>0 Then Exit;
   LoadRef(R);
   If((Stp>=0)and(VN<=Lim))or((Stp<0)and(VN>=Lim))Then Begin
    LoadLine(LP);
    CurrPos:=Pos;
    Exit;
   End;
  End;
  Dec(ForSP);
 Until Not Accept(',');
End;

Procedure DoFor;
Var
 R:TRef;
 X,L,S:Double;
 I:Integer;
Begin
 GetVarRef(R);
 If(ErrCode=0)and(R.T='$')Then Err(13);
 Expect('=');
 X:=EvalN;
 ExpectTok(kTO);
 L:=EvalN;
 S:=1;
 If AcceptTok(kSTEP)Then S:=EvalN;
 If(ErrCode=0)and Not(EndOfStmt)Then SynErr;
 If ErrCode<>0 Then Exit;
 Case R.T of
  '%':Begin
   L:=CInt(L);
   S:=CInt(S);
  End;
  '!':Begin
   L:=Sng(L);
   S:=Sng(S);
  End;
 End;
 StoreNum(R,X);
 If ErrCode<>0 Then Exit;
 For I:=ForSP downto 1 do If ForStk[I].P=R.P Then Begin
  ForSP:=I-1;
  Break;
 End;
 If ForSP>=MaxFor Then Begin
  Err(7);
  Exit;
 End;
 Inc(ForSP);
 With ForStk[ForSP]do Begin
  P:=R.P;
  T:=R.T;
  Lim:=L;
  Stp:=S;
  LP:=CurrLinePtr;
  Pos:=CurrPos;
 End;
 LoadRef(R);
 If((S>=0)and(VN>L))or((S<0)and(VN<L))Then Begin
  Dec(ForSP);
  If Not ScanTo(kFOR,kNEXT)Then Err(26) Else
  If Accept(',')Then DoNext;
 End;
End;

Procedure DoWhile;
Var
 P:Integer;
 Top:Boolean;
Begin
 P:=StmtPos;
 While(P<=Length(CurrLine))and(CurrLine[P]in[' ',#9])do Inc(P);
 Eval;
 NeedNum;
 If ErrCode<>0 Then Exit;
 Top:=(WhileSP>0)and(WhileStk[WhileSP].LP=CurrLinePtr)and(WhileStk[WhileSP].Pos=P);
 If VN<>0 Then Begin
  If Not(Top)Then Begin
   If WhileSP>=MaxWhile Then Begin
    Err(7);
    Exit;
   End;
   Inc(WhileSP);
   WhileStk[WhileSP].LP:=CurrLinePtr;
   WhileStk[WhileSP].Pos:=P;
  End;
 End
  Else
 Begin
  If(Top)Then Dec(WhileSP);
  If Not ScanTo(kWHILE,kWEND)Then Err(29);
 End;
End;

Procedure DoWend;Begin
 If WhileSP=0 Then Err(30)
  Else
 Begin
  LoadLine(WhileStk[WhileSP].LP);
  CurrPos:=WhileStk[WhileSP].Pos;
  Jumped:=True;
 End;
End;

Procedure PushGosub(N:Word);Begin
 If ErrCode<>0 Then Exit;
 If GosubSP>=MaxGosub Then Begin
  Err(7);
  Exit;
 End;
 Inc(GosubSP);
 With GosubStk[GosubSP]do Begin
  LP:=CurrLinePtr;
  Pos:=CurrPos;
  FSP:=ForSP;
  WSP:=WhileSP;
  Jmp:=False;
  Ev:=0;
 End;
 JumpTo(N);
 If ErrCode<>0 Then Dec(GosubSP);
End;

Procedure DoReturn;Begin
 If GosubSP=0 Then Begin
  Err(3);
  Exit;
 End;
 With GosubStk[GosubSP]do Begin
  ForSP:=FSP;
  WhileSP:=WSP;
  Dec(GosubSP);
  If(Ev>0)and(EvSt[Ev]=2)Then EvSt[Ev]:=1;
  If(LabelNext)Then JumpTo(ParseLabel)
   Else
  Begin
   LoadLine(LP);
   CurrPos:=Pos;
   Jumped:=Jmp;
  End;
 End;
End;

 { Interception des evenements : KEY(n), TIMER, COM(n), PEN, PLAY, STRIG(n) }
Function EvParse(T:Integer;IsOn:Boolean):Integer;
Var
 X:Double;
 N:Integer;
Begin
 EvParse:=0;
 X:=0;
 If(T<>kPEN)and(IsOn or Not(T in[kTIMER,kPLAY]))Then Begin
  Expect('(');
  X:=EvalN;
  Expect(')');
 End;
 If ErrCode<>0 Then Exit;
 N:=RoundI(X);
 Case T of
  kKEY:If(N<1)or(N>20)Then Err(5)
                      Else EvParse:=N;
  kTIMER:Begin
   If(IsOn)Then Begin
    If(X<=0)or(X>86400)Then Err(5);
    TimerInt:=X;
   End;
   EvParse:=21;
  End;
  kCOM:If(N<1)or(N>2)Then Err(5)
                     Else EvParse:=21+N;
  kPEN:EvParse:=24;
  kPLAY:EvParse:=25;
  Else If(N<0)or(N>6)or Odd(N)Then Err(5)
                              Else EvParse:=26+N div 2;
 End;
End;

Procedure DoEvSet(I:Integer);Begin
 If ErrCode<>0 Then Exit;
 If AcceptTok(kON)Then Begin
  EvSt[I]:=1;
  If I=21 Then TimerRef:=Secs;
 End
  Else
 If AcceptTok(kOFF)Then Begin
  EvSt[I]:=0;
  EvPend[I]:=False;
 End
  Else
 If AcceptTok(kSTOP)Then EvSt[I]:=2
                    Else SynErr;
End;

 { Declenche un evenement en attente : GOSUB implicite }
Procedure FireEvent;
Var
 I,J:Integer;
 S:Double;
Begin
 If EvSt[21]=1 Then Begin
  S:=Secs-TimerRef;
  If S<0 Then S:=S+86400;
  If S>=TimerInt Then Begin
   EvPend[21]:=True;
   TimerRef:=Secs;
  End;
 End;
 For I:=1 to 29 do If(EvPend[I])and(EvSt[I]=1)and(EvLine[I]<>0)Then Begin
  EvPend[I]:=False;
  If(GosubSP<MaxGosub)and FindLine(EvLine[I],J)Then Begin
   Inc(GosubSP);
   With GosubStk[GosubSP]do Begin
    LP:=CurrLinePtr;
    Pos:=CurrPos;
    FSP:=ForSP;
    WSP:=WhileSP;
    Jmp:=True;
    Ev:=I;
   End;
   EvSt[I]:=2;
   GotoIdx(J);
  End;
  Exit;
 End;
End;

Procedure DoOn;
Var
 N,K,T:Integer;
 L,Target:Word;
 IsSub:Boolean;
Begin
 T:=PeekTok;
 If T in[kKEY,kTIMER,kCOM,kPEN,kPLAY,kSTRIG]Then Begin
  SkipTok;
  N:=EvParse(T,True);
  ExpectTok(kGOSUB);
  L:=ParseLabel;
  If ErrCode<>0 Then Exit;
  If(L<>0)and Not FindLine(L,K)Then Err(8)
                               Else EvLine[N]:=L;
  Exit;
 End;
 If AcceptTok(kERROR)Then Begin
  ExpectTok(kGOTO);
  L:=ParseLabel;
  If ErrCode<>0 Then Exit;
  If L=0 Then Begin
   OnErrLine:=0;
   If(InHandler)Then Begin
    ForceLine:=ErrLin;
    Err(ErrNum);
   End;
  End
   Else
  If FindLine(L,K)Then OnErrLine:=L
                  Else Err(8);
  Exit;
 End;
 N:=EvalI;
 If ErrCode<>0 Then Exit;
 If(N<0)or(N>255)Then Begin
  Err(5);
  Exit;
 End;
 IsSub:=False;
 If AcceptTok(kGOSUB)Then IsSub:=True Else
 If Not AcceptTok(kGOTO)Then Begin
  SynErr;
  Exit;
 End;
 K:=0;
 Target:=0;
 Repeat
  Inc(K);
  L:=ParseLabel;
  If K=N Then Target:=L;
 Until(ErrCode<>0)or Not Accept(',');
 If(ErrCode<>0)or(N=0)or(N>K)Then Exit;
 If(IsSub)Then PushGosub(Target)
          Else JumpTo(Target);
End;

Procedure DoIf;
Var
 Depth,T,H:Integer;
 Cond,IsGoto:Boolean;
 C:Char;
Begin
 Eval;
 If ErrCode<>0 Then Exit;
 If VT='$'Then Begin
  Err(13);
  Exit;
 End;
 Cond:=VN<>0;
 Accept(',');
 IsGoto:=AcceptTok(kGOTO);
 If Not(IsGoto)and Not AcceptTok(kTHEN)Then Begin
  SynErr;
  Exit;
 End;
  { QBasic : IF bloc (THEN en fin de ligne) jusqu'a ELSEIF, ELSE ou END IF }
 If Not(IsGoto)and((NextCh=#0)or(NextCh='''')or(PeekTok=kREM))Then Begin
  Jumped:=True;
  If(Cond)Then Exit;
  Repeat
   H:=BlkScan(msIF);
   Case H of
    hELSE,hENDIF:Exit;
    hELSEIF:Begin
     Eval;
     If ErrCode<>0 Then Exit;
     If VT='$'Then Begin
      Err(13);
      Exit;
     End;
     If Not AcceptTok(kTHEN)Then Begin
      SynErr;
      Exit;
     End;
     If VN<>0 Then Exit;
    End;
    Else Begin
     Err(34);
     Exit;
    End;
   End;
  Until False;
 End;
 If Not(Cond)Then Begin
   { Recherche du ELSE correspondant en tenant compte des IF imbriques }
  IsGoto:=False;
  Depth:=0;
  Repeat
   If CurrPos>Length(CurrLine)Then Exit;
   C:=CurrLine[CurrPos];
   If C='"'Then SkipString Else
   If C=''''Then CurrPos:=Length(CurrLine)+1
    Else
   Begin
    T:=TokAt(CurrPos);
    If T>0 Then SkipTok
           Else Inc(CurrPos);
    If T=kREM Then CurrPos:=Length(CurrLine)+1 Else
    If T=kDATA Then SkipData Else
    If T=kIF Then Inc(Depth) Else
    If T=kELSE Then Begin
     If Depth=0 Then Break;
     Dec(Depth);
    End;
   End;
  Until False;
 End;
 If(IsDigit)or((IsGoto)and(LabelNext))Then JumpTo(ParseLabel) Else
 If(IsGoto)Then SynErr
           Else Jumped:=True;
End;

 { ==================================================================== }
 { QBasic : ELSE / ELSEIF rencontres, DO ... LOOP, SELECT CASE, EXIT     }
 { ==================================================================== }

 { ELSE ou ELSEIF atteint a la fin de la branche executee : END IF }
Procedure DoElseFlow;Begin
 If BlkScan(msENDIF)=0 Then Err(48)
                       Else Jumped:=True;
End;

 { Condition facultative de DO ou LOOP : WHILE cond ou UNTIL cond }
Function DoCond:Boolean;Begin
 DoCond:=True;
 If AcceptTok(kWHILE)Then Begin
  Eval;
  NeedNum;
  DoCond:=VN<>0;
 End
  Else
 If AcceptWord('UNTIL')Then Begin
  Eval;
  NeedNum;
  DoCond:=VN=0;
 End;
End;

Procedure DoDo;
Var
 P:Integer;
 Top,Cond:Boolean;
Begin
 P:=StmtPos;
 While(P<=Length(CurrLine))and(CurrLine[P]in[' ',#9])do Inc(P);
 Top:=(DoSP>0)and(DoStk[DoSP].LP=CurrLinePtr)and(DoStk[DoSP].Pos=P);
 Cond:=DoCond;
 If ErrCode<>0 Then Exit;
 If(Cond)Then Begin
  If Not(Top)Then Begin
   If DoSP>=MaxDo Then Begin
    Err(7);
    Exit;
   End;
   Inc(DoSP);
   DoStk[DoSP].LP:=CurrLinePtr;
   DoStk[DoSP].Pos:=P;
  End;
 End
  Else
 Begin
  If(Top)Then Dec(DoSP);
  If BlkScan(msLOOP)=0 Then Err(36)
   Else
  Begin
   SkipStmt;
   Jumped:=True;
  End;
 End;
End;

Procedure DoLoop;
Var
 Cond:Boolean;
Begin
 If DoSP=0 Then Begin
  Err(39);
  Exit;
 End;
 Cond:=DoCond;
 If ErrCode<>0 Then Exit;
 If(Cond)Then Begin
  LoadLine(DoStk[DoSP].LP);
  CurrPos:=DoStk[DoSP].Pos;
  Jumped:=True;
 End
  Else
 Dec(DoSP);
End;

 { Comparaison du selecteur de SELECT CASE avec l'accumulateur }
Function SelCmp:Integer;Begin
 SelCmp:=0;
 With SelStk[SelSP]do Begin
  If(T='$')<>(VT='$')Then Begin
   Err(13);
   Exit;
  End;
  If T='$'Then Begin
   If S<VS Then SelCmp:=-1 Else
   If S>VS Then SelCmp:=1;
  End
   Else
  Begin
   If N<VN Then SelCmp:=-1 Else
   If N>VN Then SelCmp:=1;
  End;
 End;
End;

 { Elements d'un CASE : expr, expr TO expr, IS op expr (separes par ,) }
Function CaseMatch:Boolean;
Var
 M,Ok:Boolean;
 Op:String[2];
 C,LoC:Integer;
Begin
 M:=False;
 Repeat
  Ok:=False;
  If AcceptWord('IS')Then Begin
   Op:='';
   While(NextCh in['<','>','='])and(Length(Op)<2)do Begin
    Op:=Op+Cur;
    Inc(CurrPos);
   End;
   Eval;
   If ErrCode<>0 Then Break;
   C:=SelCmp;
   If Op='='Then Ok:=C=0 Else
   If Op='<'Then Ok:=C<0 Else
   If Op='>'Then Ok:=C>0 Else
   If(Op='<=')or(Op='=<')Then Ok:=C<=0 Else
   If(Op='>=')or(Op='=>')Then Ok:=C>=0 Else
   If(Op='<>')or(Op='><')Then Ok:=C<>0
                         Else SynErr;
  End
   Else
  Begin
   Eval;
   If ErrCode<>0 Then Break;
   LoC:=SelCmp;
   If AcceptTok(kTO)Then Begin
    Eval;
    If ErrCode<>0 Then Break;
    Ok:=(LoC>=0)and(SelCmp<=0);
   End
    Else
   Ok:=LoC=0;
  End;
  If ErrCode<>0 Then Break;
  If(Ok)Then M:=True;
 Until Not Accept(',');
 CaseMatch:=M;
End;

Procedure DoSelect;
Var
 H:Integer;
Begin
 If Not AcceptWord('CASE')Then Begin
  SynErr;
  Exit;
 End;
 Eval;
 If ErrCode<>0 Then Exit;
 If SelSP>=MaxSel Then Begin
  Err(7);
  Exit;
 End;
 Inc(SelSP);
 SelStk[SelSP].T:=VT;
 If VT='$'Then SelStk[SelSP].S:=VS
          Else SelStk[SelSP].N:=VN;
 Jumped:=True;
 Repeat
  H:=BlkScan(msCASE);
  Case H of
   hCASEELSE:Exit;
   hENDSEL:Begin
    Dec(SelSP);
    Exit;
   End;
   hCASE:Begin
    If(CaseMatch)Then Exit;
    If ErrCode<>0 Then Exit;
   End;
   Else Begin
    Err(41);
    Exit;
   End;
  End;
 Until False;
End;

 { CASE atteint a la fin de la branche executee : END SELECT }
Procedure DoCaseFlow;Begin
 If SelSP=0 Then Err(42) Else
 If BlkScan(msENDSEL)=0 Then Err(41)
  Else
 Begin
  Dec(SelSP);
  Jumped:=True;
 End;
End;

 { ==================================================================== }
 { QBasic : SUB et FUNCTION                                              }
 { ==================================================================== }
 { Un SUB s'execute dans la boucle principale : sa trame garde le point  }
 { de retour ; END SUB y revient. Une FUNCTION, appelee au milieu d'une  }
 { expression, s'execute dans une boucle imbriquee (RunLoop de niveau   }
 { superieur) qui s'arrete a END FUNCTION ; la valeur est celle de la   }
 { variable locale qui porte le nom de la fonction.                     }
Const
 MaxArgStk=256;
Var
 ArgK:Array[1..MaxArgStk]of Byte;      { 0 valeur, 1 variable, 2 tableau }
 ArgT:Array[1..MaxArgStk]of Char;
 ArgN:Array[1..MaxArgStk]of Double;
 ArgS:Array[1..MaxArgStk]of StrPointer;
 ArgP:Array[1..MaxArgStk]of Pointer;
 ArgSP:Integer;

Procedure RunLoop(Lev,SBase:Integer);Forward;

 { Nom d'une fonction (de l'utilisateur ou de QBasic) : jamais une variable }
Function IsQbFunc(Const W:String):Boolean;Begin
 IsQbFunc:=(W='UCASE')or(W='LCASE')or(W='LBOUND')or(W='UBOUND')or(W='CLNG')or
  (W='MKSMBF')or(W='MKDMBF')or(W='CVSMBF')or(W='CVDMBF')or(W='MKL')or(W='CVL')or
  (W='COMMAND')or(W='FREEFILE');
End;

Function IsFuncName(Const W:String):Boolean;
Var
 I:Integer;
Begin
 I:=FindProc(W);
 IsFuncName:=((I>0)and Procs[I].IsFunc)or IsQbFunc(W);
End;

 { Arguments d'un appel ; une variable (ou un element de tableau) seule
   est passee par reference, une expression par valeur, nom() : tableau }
Function ParseArgs(PI:Integer;Paren:Boolean;Var Base,N:Integer):Boolean;
Var
 R:TRef;
 P0,J:Integer;
 B:String[40];
 T,C:Char;
 IsRef:Boolean;
 A:PArr;
Begin
 ParseArgs:=False;
 Base:=ArgSP;
 N:=0;
 If(Paren)Then Begin
  If Not Accept('(')Then Paren:=False
   Else
  If Accept(')')Then Paren:=False
   Else
  Begin
   Repeat
    Inc(N);
    If ArgSP>=MaxArgStk Then Begin
     Err(7);
     Exit;
    End;
    Inc(ArgSP);
    J:=ArgSP;
    ArgS[J]:=NIL;
    SkipSp;
    P0:=CurrPos;
    IsRef:=False;
    If(N<=Procs[PI].NP)and(Procs[PI].PIsArr[N])Then Begin
     ReadVBase(B,T);
     Expect('(');
     Expect(')');
     If ErrCode<>0 Then Exit;
     A:=FindArrName(B,T);
     If A=NIL Then Begin
      Err(38);
      Exit;
     End;
     ArgK[J]:=2;
     ArgP[J]:=A;
     ArgT[J]:=A^.Name[Length(A^.Name)];
    End
     Else
    Begin
     If(Cur in['A'..'Z'])and Not IsFuncName(PeekName)Then Begin
      GetVarRef(R);
      If ErrCode<>0 Then Exit;
      C:=NextCh;
      IsRef:=(C=',')or(C=')');
      If Not(IsRef)Then CurrPos:=P0;
     End;
     If(IsRef)Then Begin
      ArgK[J]:=1;
      ArgP[J]:=R.P;
      ArgT[J]:=R.T;
     End
      Else
     Begin
      Eval;
      If ErrCode<>0 Then Exit;
      ArgK[J]:=0;
      ArgT[J]:=VT;
      If VT='$'Then SetStrP(@ArgS[J],VS)
               Else ArgN[J]:=VN;
     End;
    End;
   Until Not Accept(',');
   Expect(')');
  End;
 End
  Else
 If Not(EndOfStmt)Then Begin
  Repeat
   Inc(N);
   If ArgSP>=MaxArgStk Then Begin
    Err(7);
    Exit;
   End;
   Inc(ArgSP);
   J:=ArgSP;
   ArgS[J]:=NIL;
   SkipSp;
   P0:=CurrPos;
   IsRef:=False;
   If(N<=Procs[PI].NP)and(Procs[PI].PIsArr[N])Then Begin
    ReadVBase(B,T);
    Expect('(');
    Expect(')');
    If ErrCode<>0 Then Exit;
    A:=FindArrName(B,T);
    If A=NIL Then Begin
     Err(38);
     Exit;
    End;
    ArgK[J]:=2;
    ArgP[J]:=A;
    ArgT[J]:=A^.Name[Length(A^.Name)];
   End
    Else
   Begin
    If(Cur in['A'..'Z'])and Not IsFuncName(PeekName)Then Begin
     GetVarRef(R);
     If ErrCode<>0 Then Exit;
     C:=NextCh;
     IsRef:=(C=',')or(EndOfStmt);
     If Not(IsRef)Then CurrPos:=P0;
    End;
    If(IsRef)Then Begin
     ArgK[J]:=1;
     ArgP[J]:=R.P;
     ArgT[J]:=R.T;
    End
     Else
    Begin
     Eval;
     If ErrCode<>0 Then Exit;
     ArgK[J]:=0;
     ArgT[J]:=VT;
     If VT='$'Then SetStrP(@ArgS[J],VS)
              Else ArgN[J]:=VN;
    End;
   End;
  Until Not Accept(',');
 End;
 If ErrCode<>0 Then Exit;
 If N<>Procs[PI].NP Then Begin
  Err(37);
  Exit;
 End;
 ParseArgs:=True;
End;

 { Liberation des chaines des arguments passes par valeur }
Procedure DropArgs(Base:Integer);Begin
 While ArgSP>Base do Begin
  If ArgS[ArgSP]<>NIL Then SetStrP(@ArgS[ArgSP],'');
  Dec(ArgSP);
 End;
End;

 { Nouvelle trame : parametres lies aux arguments Base+1..Base+N }
Procedure PushFrame(PI:Integer;IsF:Boolean;Base:Integer);
Var
 J,S:Integer;
 T:Char;
 K:TKey;
 R,RA:TRef;
Begin
 If FrDepth>=MaxFrame Then Begin
  Err(44);
  Exit;
 End;
 Inc(FrDepth);
 With Frames[FrDepth]do Begin
  Proc:=PI;
  If Procs[PI].IsStatic Then Pfx:=#$7F+Chr(PI)
                        Else Pfx:=Chr(FrDepth);
  RetLP:=CurrLinePtr;
  RetPos:=CurrPos;
  FSP:=ForSP;
  WSP:=WhileSP;
  DSP:=DoSP;
  SlP:=SelSP;
  GSP:=GosubSP;
  ATop:=AlTop;
  DTop:=DcTop;
  STop:=ShTop;
  IsFunc:=IsF;
 End;
 With Procs[PI]do For J:=1 to NP do Begin
  T:=PT[J];
  If T=' 'Then T:=DefT[PN[J][1]];
  K:=TKeyOf(PN[J],T);
  If PAs[J]Then AddDecl(PN[J],T,0);
  S:=Base+J;
  If PIsArr[J]Then Begin
   If(ArgK[S]<>2)or(ArgT[S]<>K[Length(K)])Then Begin
    Err(45);
    Exit;
   End;
   AddAlias(K,ArgP[S],True);
  End
   Else
  If(ArgK[S]=1)and(ArgT[S]=K[Length(K)])Then AddAlias(K,ArgP[S],False)
   Else
  Begin
   If ArgK[S]=2 Then Begin
    Err(45);
    Exit;
   End;
   If ArgK[S]=1 Then Begin
    RA.T:=ArgT[S];
    RA.P:=ArgP[S];
    LoadRef(RA);
   End
    Else
   Begin
    VT:=ArgT[S];
    If VT='$'Then Begin
     If ArgS[S]=NIL Then VS:=''
                    Else VS:=ArgS[S]^;
    End
     Else
    VN:=ArgN[S];
   End;
   If(VT='$')<>(K[Length(K)]='$')Then Begin
    Err(45);
    Exit;
   End;
   VarRefOf(Frames[FrDepth].Pfx+K,R);
   StoreVal(R);
  End;
  If ErrCode<>0 Then Exit;
 End;
 If(IsF)Then Begin
  VarRefOf(Chr(FrDepth)+TKeyOf(Procs[PI].Name,ProcType(PI)),R);
  If R.T='$'Then SetStrP(R.P,'')
            Else StoreNum(R,0);
 End;
End;

Procedure PopFrame;Begin
 If FrDepth=0 Then Exit;
 FreeLocals(Chr(FrDepth));
 With Frames[FrDepth]do Begin
  AlTop:=ATop;
  DcTop:=DTop;
  ShTop:=STop;
  ForSP:=FSP;
  WhileSP:=WSP;
  DoSP:=DSP;
  SelSP:=SlP;
  GosubSP:=GSP;
 End;
 Dec(FrDepth);
End;

 { END SUB, END FUNCTION, EXIT SUB, EXIT FUNCTION }
Procedure DoEndProc;
Var
 LP,P:Integer;
 R:TRef;
 V:PVar;
Begin
 If FrDepth=0 Then Begin
  Err(46);
  Exit;
 End;
 If Frames[FrDepth].IsFunc Then Begin
  With Frames[FrDepth]do V:=FindVar(Chr(FrDepth)+TKeyOf(Procs[Proc].Name,ProcType(Proc)));
  FnRetT:='!';
  FnRetN:=0;
  FnRetS:='';
  If V<>NIL Then Begin
   R.T:=V^.Name[Length(V^.Name)];
   R.P:=@V^.Value;
   LoadRef(R);
   FnRetT:=VT;
   If VT='$'Then FnRetS:=VS
            Else FnRetN:=VN;
  End;
  PopFrame;
  Jumped:=True;
 End
  Else
 Begin
  LP:=Frames[FrDepth].RetLP;
  P:=Frames[FrDepth].RetPos;
  PopFrame;
  LoadLine(LP);
  CurrPos:=P;
  Jumped:=False;
 End;
End;

 { Appel d'un SUB (avec CALL : arguments entre parentheses) }
Procedure CallSub(PI:Integer;Paren:Boolean);
Var
 Base,N:Integer;
Begin
 If Not ParseArgs(PI,Paren,Base,N)Then Begin
  DropArgs(Base);
  Exit;
 End;
 PushFrame(PI,False,Base);
 DropArgs(Base);
 If ErrCode<>0 Then Exit;
 LoadLine(Procs[PI].Line);
 CurrPos:=Length(CurrLine)+1;
 Jumped:=True;
End;

 { Appel d'une FUNCTION au milieu d'une expression }
Procedure CallFunc(PI:Integer);
Var
 Base,N,D:Integer;
 SvLine:String;
 SvPtr,SvPos,SvSP,SvSPos,SvSSP,SvEv,SvOutF:Integer;
 SvJ:Boolean;
 FT:Char;
Begin
 If Not ParseArgs(PI,True,Base,N)Then Begin
  DropArgs(Base);
  Exit;
 End;
 SvLine:=CurrLine;
 SvPtr:=CurrLinePtr;
 SvPos:=CurrPos;
 SvSP:=StmtPtr;
 SvSPos:=StmtPos;
 SvSSP:=SSP;
 SvEv:=EvDepth;
 SvOutF:=OutF;
 SvJ:=Jumped;
 PushFrame(PI,True,Base);
 DropArgs(Base);
 D:=FrDepth;
 If ErrCode=0 Then Begin
  LoadLine(Procs[PI].Line);
  CurrPos:=Length(CurrLine)+1;
  Jumped:=True;
  RunLoop(D,SvSSP);
  If(ErrCode=0)and(FrDepth>=D)Then ErrCode:=-1;
 End;
 While FrDepth>=D do PopFrame;
 CurrLine:=SvLine;
 CurrLinePtr:=SvPtr;
 CurrPos:=SvPos;
 SSP:=SvSSP;
 EvDepth:=SvEv;
 OutF:=SvOutF;
 Jumped:=SvJ;
 If ErrCode<>0 Then Begin
  If(ErrCode<0)or(OnErrLine<>0)Then Begin
   StmtPtr:=SvSP;
   StmtPos:=SvSPos;
  End;
  Exit;
 End;
 StmtPtr:=SvSP;
 StmtPos:=SvSPos;
 FT:=ProcType(PI);
 VT:=FnRetT;
 If VT='$'Then VS:=FnRetS
          Else VN:=FnRetN;
 If(VT='$')<>(FT='$')Then Err(13) Else
 If VT<>'$'Then Begin
  If FT='%'Then FixI(CInt(VN)) Else
  If FT='&'Then Fix(Int(VN),'#')
            Else Fix(VN,FT);
 End;
End;

 { EXIT DO, EXIT FOR, EXIT SUB, EXIT FUNCTION }
Procedure DoExit;Begin
 If AcceptTok(kFOR)Then Begin
  If ForSP=0 Then Err(43)
   Else
  Begin
   Dec(ForSP);
   If BlkScan(msNEXT)=0 Then Err(26) Else
   If Accept(',')Then DoNext;
  End;
 End
  Else
 If AcceptWord('DO')Then Begin
  If DoSP=0 Then Err(43)
   Else
  Begin
   Dec(DoSP);
   If BlkScan(msLOOP)=0 Then Err(36)
    Else
   Begin
    SkipStmt;
    Jumped:=True;
   End;
  End;
 End
  Else
 If AcceptWord('SUB')or AcceptWord('FUNCTION')Then DoEndProc Else
 If AcceptTok(kDEF)Then Err(73)
                   Else SynErr;
End;

 { CONST nom = valeur [, ...] }
Procedure DoConst;
Var
 B:String[40];
 T:Char;
 R:TRef;
Begin
 Repeat
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  B:='';
  While Cur in['A'..'Z','0'..'9','.']do Begin
   If Length(B)<37 Then B:=B+Cur;
   Inc(CurrPos);
  End;
  T:=' ';
  If Cur in['%','!','#','$','&']Then Begin
   T:=Cur;
   Inc(CurrPos);
  End;
  Expect('=');
  Eval;
  If ErrCode<>0 Then Exit;
  If T=' 'Then Begin
   If VT='$'Then T:='$'
            Else T:='#';
  End;
  If(T='$')<>(VT='$')Then Begin
   Err(13);
   Exit;
  End;
  AddDecl(B,T,0);
  If FrDepth=0 Then AddShared(B,1);
  VarRefOf(ScopeKey(B,TKeyOf(B,T)),R);
  If R.P=NIL Then Exit;
  StoreVal(R);
 Until Not Accept(',');
End;

 { SHARED (Kind 1) ou STATIC (Kind 2) dans un SUB ou une FUNCTION }
Procedure DoShared(Kind:Byte);
Var
 B,W:String[40];
 T:Char;
Begin
 Repeat
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  B:='';
  While Cur in['A'..'Z','0'..'9','.']do Begin
   If Length(B)<37 Then B:=B+Cur;
   Inc(CurrPos);
  End;
  If Cur in['%','!','#','$','&']Then Inc(CurrPos);
  If Accept('(')Then Expect(')');
  If AcceptWord('AS')Then Begin
   W:=PeekName;
   Inc(CurrPos,Length(W));
   T:=TypeCode(W);
   If T<>' 'Then AddDecl(B,T,0);
   If(W='STRING')and Accept('*')Then EvalI;
  End;
  If FrDepth>0 Then AddShared(B,Kind);
 Until(ErrCode<>0)or Not Accept(',');
End;

 { TYPE ... END TYPE rencontre : deja releve avant l'execution }
Procedure DoTypeFlow;Begin
 If BlkScan(msENDTYPE)=0 Then Err(47)
                         Else Jumped:=True;
End;

 { Instructions de QBasic qui commencent par un mot (non reserve du
   GW-BASIC) ; False : affectation (LET implicite) }
Function QbWordStmt:Boolean;
Var
 W:String;
 I:Integer;
Begin
 QbWordStmt:=True;
 W:=PeekWord;
 If(W='')or(AssignAfter(Length(W)))Then Begin
  QbWordStmt:=False;
  Exit;
 End;
 If W='DO'Then Begin
  Inc(CurrPos,2);
  DoDo;
 End
  Else
 If W='LOOP'Then Begin
  Inc(CurrPos,4);
  DoLoop;
 End
  Else
 If W='SELECT'Then Begin
  Inc(CurrPos,6);
  DoSelect;
 End
  Else
 If W='CASE'Then Begin
  Inc(CurrPos,4);
  DoCaseFlow;
 End
  Else
 If W='ELSEIF'Then Begin
  Inc(CurrPos,6);
  DoElseFlow;
 End
  Else
 If W='EXIT'Then Begin
  Inc(CurrPos,4);
  DoExit;
 End
  Else
 If(W='SUB')or(W='FUNCTION')Then Begin
   { debut d'une procedure atteint par le module : le code du module
     reprend apres END SUB ou END FUNCTION (comme dans QBasic, ou les
     procedures sont a part) }
  I:=1;
  While(I<=NProc)and(Procs[I].Line<>CurrLinePtr)do Inc(I);
  If(I>NProc)or(Procs[I].LEnd<=0)Then Err(35) Else
  If Procs[I].LEnd>=NumberLine Then Begin
   CloseAll;
   StopExec:=True;
  End
   Else
  Begin
   LoadLine(Procs[I].LEnd+1);
   CurrPos:=1;
   Jumped:=True;
  End;
 End
  Else
 If W='DECLARE'Then SkipStmt Else
 If W='CONST'Then Begin
  Inc(CurrPos,5);
  DoConst;
 End
  Else
 If W='SHARED'Then Begin
  Inc(CurrPos,6);
  DoShared(1);
 End
  Else
 If W='STATIC'Then Begin
  Inc(CurrPos,6);
  DoShared(2);
 End
  Else
 If W='TYPE'Then Begin
  Inc(CurrPos,4);
  DoTypeFlow;
 End
  Else
 If W='REDIM'Then Begin
  Inc(CurrPos,5);
  DoDim(True);
 End
  Else
 Begin
  I:=FindProc(W);
  If(I>0)and Not(Procs[I].IsFunc)Then Begin
   Inc(CurrPos,Length(W));
   CallSub(I,False);
  End
   Else
  QbWordStmt:=False;
 End;
End;

 { Programme : effacement, chargement, sauvegarde }
Procedure FreeLines;Begin
 While NumberLine>0 do RemoveLine(NumberLine);
End;

Procedure ResetRun;Begin
 ForSP:=0;
 GosubSP:=0;
 WhileSP:=0;
 DoSP:=0;
 SelSP:=0;
 DataPtr:=1;
 DataPos:=1;
 DataIn:=False;
End;

Procedure ClearAll;
Var
 C:Char;
Begin
 ClearVars;
 FrDepth:=0;
 AlTop:=0;
 DcTop:=0;
 ShTop:=0;
 For C:='A'to'Z'do DefT[C]:='!';
 OptBase:=0;
 ResetRun;
 RndX:=$4FC752;
 OnErrLine:=0;
 InHandler:=False;
 ContOk:=False;
 CloseAll;
 FillChar(EvSt,SizeOf(EvSt),0);
 FillChar(EvPend,SizeOf(EvPend),0);
 FillChar(EvLine,SizeOf(EvLine),0);
 CommonStr:=',';
End;

Procedure AddExt(Var S:String);
Var
 I:Integer;
Begin
 I:=Length(S);
 While(I>0)and Not(S[I]in['.','\','/',':'])do Dec(I);
 If(I=0)or(S[I]<>'.')Then S:=S+'.BAS';
End;

Procedure LoadBinary(Var F:File);
Var
 S:String;
 N,W:Word;
 B,B2,Pend:Integer;
 Buf:String[8];
 Lit,InQ,DataM,Eof0:Boolean;
 X:Double;

 Function RB:Integer;
 Var
  Y:Byte;
  R:Word;
 Begin
  If Pend>=0 Then Begin
   RB:=Pend;
   Pend:=-1;
   Exit;
  End;
  Y:=0;
  BlockRead(F,Y,1,R);
  If R=0 Then Eof0:=True;
  RB:=Y;
 End;

 Function RW:Word;
 Var
  W:Word;
 Begin
  W:=RB;
  RW:=W+RB*256;
 End;

 Procedure Num(T:Char;K:Integer);
 Var
  I:Integer;
 Begin
  Buf[0]:=Chr(K);
  For I:=1 to K do Buf[I]:=Chr(RB);
  If K=4 Then X:=MBFToNum(Buf,3)
         Else X:=MBFToNum(Buf,7);
  Buf:=NumToStr(X,T);
  Delete(Buf,1,Ord(Buf[1]=' '));
  If(T='#')and(Pos('D',Buf)=0)and(Length(Buf)<=8)Then Buf:=Buf+'#' Else
  If(T='!')and(Pos('.',Buf)=0)and(Pos('E',Buf)=0)and(Abs(X)<=32767)Then Buf:=Buf+'!';
  S:=S+Buf;
 End;

Begin
 Pend:=-1;
 Eof0:=False;
 Repeat
  If RW=0 Then Break;
  N:=RW;
  S:='';
  Lit:=False;
  InQ:=False;
  DataM:=False;
  Repeat
   B:=RB;
   If(B=0)or(Eof0)Then Break;
   If(Lit)or(InQ)and(B<>$22)Then S:=S+Chr(B) Else
   If B=$22 Then Begin
    InQ:=Not InQ;
    S:=S+'"';
   End
    Else
   If(DataM)Then Begin
    S:=S+Chr(B);
    If B=$3A Then DataM:=False;
   End
    Else
   Case B of
    $0B:S:=S+'&O'+NumBase(RW,8);
    $0C:S:=S+'&H'+NumBase(RW,16);
    $0D,$0E:S:=S+IntToStr(RW);
    $0F:S:=S+IntToStr(RB);
    $11..$1B:S:=S+IntToStr(B-$11);
    $1C:S:=S+IntToStr(Integer(RW));
    $1D:Num('!',4);
    $1F:Num('#',8);
    $3A:Begin
     B2:=RB;
     If B2=$A1 Then S:=S+TokStr(kELSE) Else
     If B2=$8F Then Pend:=B2
      Else
     Begin
      S:=S+':';
      Pend:=B2;
     End;
    End;
    $8F:Begin
     B2:=RB;
     If B2=$D9 Then S:=S+''''
      Else
     Begin
      S:=S+TokStr(kREM);
      Pend:=B2;
     End;
     Lit:=True;
    End;
    $84:Begin
     S:=S+TokStr(kDATA);
     DataM:=True;
    End;
    $E6..$ED:S:=S+Copy('>=<+-*/^',B-$E5,1);
    $F4:S:=S+'\';
    $D9:S:=S+'''';
    $FD,$FE,$FF:Begin
     B2:=RB-$81;
     Case B of
      $FD:B2:=B2+205;
      $FE:B2:=B2+165;
      Else B2:=B2+128;
     End;
     If(B2>=128)and(B2<=NK)Then S:=S+TokStr(B2);
    End;
    Else S:=S+Chr(B);
   End;
  Until False;
  StoreLine(N,S);
 Until(Eof0)or(ErrCode<>0);
End;

Procedure LoadProgram(Name:String;Merge:Boolean);
Var
 F:File;
 T:Text;
 B:Byte;
 R:Word;
 S:String;
 N:LongInt;
 P,E:Integer;
 C:Char;
Begin
 AddExt(Name);
 Assign(F,Name);
 {$I-}Reset(F,1);{$I+}
 E:=IoResult;
 If E<>0 Then Begin
  Err(IOErr(E));
  Exit;
 End;
 B:=0;
 BlockRead(F,B,1,R);
 If Not(Merge)Then FreeLines;
 If B=$FF Then Begin
  If(Merge)Then Err(54)
           Else LoadBinary(F);
  Close(F);
 End
  Else
 Begin
  Close(F);
  If B=$FE Then Begin
   Err(54);
   Exit;
  End;
  Assign(T,Name);
  Reset(T);
  S:='';
  While ErrCode=0 do Begin
   If Eof(T)Then C:=#26
            Else Read(T,C);
   If C in[#10,#13,#26]Then Begin
    S:=LTrim(S);
    If S<>''Then Begin
     If Not(S[1]in['0'..'9'])Then Err(66)
      Else
     Begin
      P:=1;
      N:=0;
      While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
       If N<100000 Then N:=N*10+Ord(S[P])-48;
       Inc(P);
      End;
      If N>65529 Then SynErr
                 Else StoreLine(N,Crunch(LTrim(Copy(S,P,255))));
     End;
    End;
    S:='';
    If C=#26 Then Break;
   End
    Else
   If Length(S)<255 Then S:=S+C;
  End;
  Close(T);
 End;
 FileName:=Name;SetTitle('Zero QBasic - '+FileName);
 If Not(Merge)Then ProgDirty:=False;
End;

Procedure DoSave;
Var
 T:Text;
 I,E:Integer;
 Name:String;
Begin
 Name:=FileName;
 If Not(EndOfStmt)and(NextCh<>',')Then Begin
  EvalS;
  Name:=VS;
 End;
 If Accept(',')Then ReadWord;
 If ErrCode<>0 Then Exit;
 If Name=''Then Begin
  Err(64);
  Exit;
 End;
 AddExt(Name);
 Assign(T,Name);
 {$I-}Rewrite(T);{$I+}
 E:=IoResult;
 If E<>0 Then Begin
  Err(IOErr(E));
  Exit;
 End;
 For I:=1 to NumberLine do WriteLn(T,PA[I]^.Num,' ',Detok(PA[I]^.Text));
 Close(T);
 FileName:=Name;SetTitle('Zero QBasic - '+FileName);
 ProgDirty:=False;
End;

Procedure ParseRange(Var A,B:Word);Begin
 A:=0;
 B:=65535;
 If(IsDigit)Then Begin
  A:=ParseLineNum;
  B:=A;
  If Accept('-')Then Begin
   B:=65535;
   If(IsDigit)Then B:=ParseLineNum;
  End;
 End
  Else
 If Accept('-')Then B:=ParseLineNum;
End;

Procedure DoList(Dev:Integer);
Var
 A,B:Word;
 I:Integer;
Begin
 ParseRange(A,B);
 If ErrCode<>0 Then Exit;
 OutF:=Dev;
 For I:=1 to NumberLine do With PA[I]^do If(Num>=A)and(Num<=B)Then Begin
  OutS(IntToStr(Num)+' ');
  OutS(Detok(Text));
  OutLn;
  If Dev=0 Then Begin
   PollKey;
   If(BreakFlag)Then Begin
    BreakFlag:=False;
    Break;
   End;
  End;
 End;
 OutF:=0;
 StopExec:=True;
End;

Procedure DoDelete;
Var
 A,B:Word;
 I,C:Integer;
Begin
 ParseRange(A,B);
 If ErrCode<>0 Then Exit;
 C:=0;
 I:=1;
 While I<=NumberLine do If(PA[I]^.Num>=A)and(PA[I]^.Num<=B)Then Begin
  RemoveLine(I);
  Inc(C);
 End
  Else
 Inc(I);
 If C=0 Then Err(5);
 ClearAll;
 StopExec:=True;
End;

Procedure DoRenum;
Var
 NewS,OldS,Step:Word;
 I,I0,J,P,Q,T:Integer;
 N:LongInt;
 S,U:String;
 L:PLine;
Begin
 ProgDirty:=True;
 NewS:=10;
 OldS:=0;
 Step:=10;
 If(IsDigit)Then NewS:=ParseLineNum;
 If Accept(',')Then Begin
  If(IsDigit)Then OldS:=ParseLineNum;
  If Accept(',')Then Step:=ParseLineNum;
 End;
 If ErrCode<>0 Then Exit;
 FindLine(OldS,I0);
 If(Step=0)or((I0>1)and(I0<=NumberLine)and(PA[I0-1]^.Num>=NewS))or
   (NewS+LongInt(NumberLine-I0)*Step>65529)Then Begin
  Err(5);
  Exit;
 End;
 For I:=1 to NumberLine do Begin
  S:=PA[I]^.Text;
  P:=1;
  While P<=Length(S)do Begin
   If S[P]='"'Then Begin
    Repeat
     Inc(P);
    Until(P>Length(S))or(S[P]='"');
    Inc(P);
   End
    Else
   If(S[P]='''')or(S[P]=Chr($80+kREM))or(S[P]=Chr($80+kDATA))Then P:=256
    Else
   Begin
    If S[P]=#$FF Then Begin
     T:=Ord(S[P+1]);
     Inc(P,2);
    End
     Else
    Begin
     T:=Ord(S[P])-$80;
     Inc(P);
    End;
    If T in[kGOTO,kGOSUB,kTHEN,kELSE,kRESTORE,kRESUME,kRUN]Then Repeat
     While(P<=Length(S))and(S[P]=' ')do Inc(P);
     If(P>Length(S))or Not(S[P]in['0'..'9'])Then Break;
     Q:=P;
     N:=0;
     While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
      If N<100000 Then N:=N*10+Ord(S[P])-48;
      Inc(P);
     End;
     If(N<=65529)and FindLine(N,J)Then Begin
      If J>=I0 Then Begin
       U:=IntToStr(NewS+LongInt(J-I0)*Step);
       Delete(S,Q,P-Q);
       Insert(U,S,Q);
       P:=Q+Length(U);
      End;
     End
      Else
     ScreenMsg('Ligne '+IntToStr(N)+' ind'#130'finie'+MsgAtLine+IntToStr(PA[I]^.Num));
     While(P<=Length(S))and(S[P]=' ')do Inc(P);
     If(P>Length(S))or(S[P]<>',')Then Break;
     Inc(P);
    Until False;
   End;
  End;
  If S<>PA[I]^.Text Then Begin
   L:=Alloc(SizeOf(TLine)-255+Length(S));
   If L=NIL Then Exit;
   L^.Num:=PA[I]^.Num;
   L^.Text:=S;
   FreeMem(PA[I],LineSize(PA[I]));
   PA[I]:=L;
  End;
 End;
 For I:=I0 to NumberLine do PA[I]^.Num:=NewS+LongInt(I-I0)*Step;
 ClearAll;
 StopExec:=True;
End;

 { Commandes du systeme de fichiers }
Procedure DoFiles;
Var
 Info:SearchRec;
 Dir,N:String;
 I:Integer;
Begin
 Dir:='*.*';
 If Not(EndOfStmt)Then Begin
  EvalS;
  If ErrCode<>0 Then Exit;
  Dir:=VS;
 End;
 FindFirst(Dir,AnyFile,Info);
 If DosError<>0 Then Begin
  Err(53);
  Exit;
 End;
 GetDir(0,Dir);
 OutF:=0;
 OutS(Dir);
 OutLn;
 While DosError=0 do Begin
  N:=Info.Name;
  I:=Pos('.',N);
  If(I>1)and(I<=9)and(Length(N)-I<=3)Then N:=Copy(N,1,I-1)+Rep(' ',9-I)+Copy(N,I,4) Else
  If(I=0)and(Length(N)<=8)Then N:=N+Rep(' ',8-Length(N));
  N:=N+Rep(' ',12-Length(N));
  If Info.Attr and Directory<>0 Then N:=N+'<DIR>';
  N:=N+Rep(' ',18-Length(N))+' ';
  If OutCol+Length(N)>ScrW Then OutLn;
  OutS(N);
  FindNext(Info);
 End;
 FindClose(Info);
 If OutCol>0 Then OutLn;
 Str(DiskFree(0),N);
 OutS(N+MsgFree);
 OutLn;
End;

Procedure DoKill;
Var
 F:File;
 Info:SearchRec;
 D:DirStr;
 N:NameStr;
 E:ExtStr;
 R:Integer;
Begin
 EvalS;
 If ErrCode<>0 Then Exit;
 FSplit(VS,D,N,E);
 FindFirst(VS,AnyFile-Directory-VolumeID,Info);
 If DosError<>0 Then Begin
  Err(53);
  Exit;
 End;
 While DosError=0 do Begin
  Assign(F,D+Info.Name);
  {$I-}Erase(F);{$I+}
  R:=IoResult;
  If R<>0 Then Err(IOErr(R));
  FindNext(Info);
 End;
 FindClose(Info);
End;

Procedure DoName;
Var
 F:File;
 K,E:Integer;
Begin
 EvalS;
 K:=SSP;
 PushS(VS);
 If ReadWord<>'AS'Then SynErr;
 EvalS;
 If ErrCode<>0 Then Exit;
 Assign(F,SS[K+1]);
 {$I-}Rename(F,VS);{$I+}
 E:=IoResult;
 If E=5 Then Err(58) Else
 If E<>0 Then Err(IOErr(E));
 SSP:=K;
End;

Procedure DoDir(T:Integer);
Var
 E:Integer;
Begin
 EvalS;
 If ErrCode<>0 Then Exit;
 {$I-}
 Case T of
  kCHDIR:ChDir(VS);
  kMKDIR:MkDir(VS);
  Else RmDir(VS);
 End;
 {$I+}
 E:=IoResult;
 If E<>0 Then Err(IOErr(E));
End;

{ plein ecran : SHELL execute CMD.EXE dans la session de QBasic et en
  attend la fin (comme sous le DOS) ; l'ecran laisse par la commande est
  relu (VioReadCellStr) et le programme continue dessous }
Procedure FsShell(Cmd,C:String);
Var Rc,K,R,Cb:LongInt;
 Res:Array[0..1]of LongInt;
 Fail:Array[0..63]of Byte;
 Arg:Array[0..523]of Byte;
 Cells:Array[0..159]of Byte;
 Row,Col:Word;
Begin
 FlushScreen;
 If FsVgaOf(FsMode)<>0 Then Begin
  FsSetMode(0);
  FsMode:=4;
 End;
 FsCurShape(1);
 FillChar(Arg,SizeOf(Arg),0);
 For K:=1 to Length(Cmd)do Arg[K-1]:=Ord(Cmd[K]);
 If C<>''Then Begin
  C:='/C '+C;
  For K:=1 to Length(C)do Arg[Length(Cmd)+K]:=Ord(C[K]);
 End;
 Res[0]:=0;Res[1]:=0;
 Rc:=DosExecPgm(LongInt(@Fail),64,0,LongInt(@Arg),0,LongInt(@Res),OsZ2(Cmd));
 Dummy:=KKbdCtl(11,1);
 FsCurT:=-1;FsCx:=-1;
 If Rc<>0 Then Begin
  FsMine:=False;
  Err(53);
  Exit;
 End;
 If(InGraph)or(TxCols<>80)Then Begin
  FsMine:=False;
  Exit;
 End;
 { l'ecran de la commande devient celui du programme }
 For R:=0 to TxRows-1 do Begin
  Cb:=160;
  FillChar(Cells,SizeOf(Cells),0);
  Dummy:=VioReadCellStr(LongInt(@Cells),LongInt(@Cb),R,0,0);
  For K:=0 to 79 do Begin
   TxCh[R,K]:=Cells[K*2];
   TxAt[R,K]:=Cells[K*2+1];
  End;
  Move(TxCh[R],FsShCh[R],80);
  Move(TxAt[R],FsShAt[R],80);
 End;
 RedrawText;
 Row:=0;Col:=0;
 Dummy:=VioGetCurPos(LongInt(@Row),LongInt(@Col),0);
 TxX:=WinX1-1;
 If Row>WinY2-1 Then Row:=WinY2-1;
 If Row<WinY1-1 Then Row:=WinY1-1;
 TxY:=Row;
 If Col>WinX1-1 Then CrtLF;
End;

Procedure DoShell;
Var
 C,Cmd,Args:String;
 Ses,Rc,Hc,K:LongInt;
 Res:Array[0..1]of LongInt;
 Fail:Array[0..63]of Byte;
 Arg:Array[0..523]of Byte;
Begin
 C:='';
 If Not(EndOfStmt)Then Begin
  EvalS;
  If ErrCode<>0 Then Exit;
  C:=VS;
 End;
 { nouvelle session dans une fenetre OS/2 : CMD.EXE (avec /C commande
   puis PAUSE) ; GW-BASIC continue sans attendre }
 Cmd:=GetEnv('COMSPEC');
 If Cmd=''Then Cmd:='C:\CMD.EXE';
 { & PAUSE (commandes enchainees) : un second /C PAUSE devenait un
   parametre de la commande et la fenetre se fermait aussitot }
 If C=''Then Args:='' Else Args:='/C '+C+' & PAUSE';
 FillChar(Arg,SizeOf(Arg),0);
 For K:=1 to Length(Cmd)do Arg[K-1]:=Ord(Cmd[K]);
 For K:=1 to Length(Args)do Arg[Length(Cmd)+K]:=Ord(Args[K]);
 If(FsOn)Then Begin
  FsShell(Cmd,C);
  Exit;
 End;
 Ses:=KSes(4,OsZ('Zero QBasic - SHELL'),0);
 If Ses<0 Then Begin
  Err(67);
  Exit;
 End;
 Dummy:=KSes(12,Ses,0);
 Res[0]:=0;Res[1]:=0;
 Rc:=DosExecPgm(LongInt(@Fail),64,4,LongInt(@Arg),0,LongInt(@Res),OsZ2(Cmd));
 If Rc<>0 Then Begin
  Dummy:=KSes(12,-1,0);
  Dummy:=KSes(17,Ses,0);
  Err(53);
  Exit;
 End;
 If Not(ShieldOk)Then Begin
  Dummy:=WinInitShield(OsHab,OsHmq);
  ShieldOk:=True;
 End;
 Hc:=0;
 If WinCreateConsole(HWND_DESKTOP,OsZ('Zero QBasic - SHELL'),1 Or 2 Or(Ses Shl 8),LongInt(@Hc))<>0 Then
  Dummy:=KSes(3,Ses,0);
End;

Procedure DoSetDateTime(T:Integer);
Var
 N:Array[0..2]of Word;
 I,P:Integer;
 S:String;
Begin
 Expect('=');
 EvalS;
 If ErrCode<>0 Then Exit;
 S:=VS;
 P:=1;
 For I:=0 to 2 do Begin
  N[I]:=0;
  While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
   N[I]:=N[I]*10+Ord(S[P])-48;
   Inc(P);
  End;
  If(P<=Length(S))and(S[P]in['-','/',':'])Then Inc(P);
 End;
 If T=kDATE Then Begin
  If N[2]<100 Then Inc(N[2],1900);
  If N[2]<1980 Then Inc(N[2],100);
  If(N[0]<1)or(N[0]>12)or(N[1]<1)or(N[1]>31)Then Err(5)
                                            Else SetDate(N[2],N[0],N[1]);
 End
  Else
 If(N[0]>23)or(N[1]>59)or(N[2]>59)Then Err(5)
                                  Else SetTime(N[0],N[1],N[2],0);
End;

Procedure DoRandomize;
Var
 S:String;
 P:Integer;
 X:Double;
 T:Char;
 Ok:Boolean;
Begin
 If(EndOfStmt)Then Begin
  Repeat
   OutF:=0;
   OutS(MsgSeed);
   S:='';
   If Not EditLine(S)Then Begin
    OutLn;
    DoBreak(StmtPos);
    Exit;
   End;
   OutLn;
   P:=1;
   Ok:=ScanNum(S,P,X,T,True);
   While(P<=Length(S))and(S[P]=' ')do Inc(P);
  Until(Ok)and(P>Length(S))and(X>=-32768)and(X<=32767);
 End
  Else
 X:=EvalN;
 If ErrCode<>0 Then Exit;
 RndX:=(RndX and $FF)or((RoundI(X)and $FFFF)shl 8);
 DoRnd(1);
End;

 { Ecran et clavier }
 { derniere ligne de texte : 24 avec KEY ON, sinon 25 }
Function TxBot:Integer;Begin
 If(KeyFunction)Then TxBot:=24
                Else TxBot:=25;
End;

Procedure ShowFunctionKey;
Var
 I,J,N,OldX,OldY:Byte;
 Temp:String;
Begin
 If(InGraph)Then Exit;
 OldX:=WhereX;
 OldY:=WhereY;
  { QBasic : sans KEY ON, la ligne 25 fait partie de l'ecran }
 If Not(KeyFunction)Then Begin
  If VBot=24 Then Begin
   Window(1,1,ScrW,25);
   GotoXY(1,25);
   ClrEol;
   VBot:=25;
  End;
  Window(1,VTop,ScrW,VBot);
  GotoXY(OldX,OldY);
  Exit;
 End;
 If VBot>24 Then VBot:=24;
 Window(1,1,ScrW,25);
 GotoXY(1,25);
 ClrEol;
 If(KeyFunction)Then Begin
  N:=ScrW div 8;
  For I:=1 to N do Begin
   TextColor(7);
   TextBackground(0);
   CrtWrite(Chr(48+I mod 10));
   TextColor(0);
   TextBackground(7);
   Temp:='';
   For J:=1 to Length(FunctionKeyList[I])do Begin
    If FunctionKeyList[I][J]<>#13 Then Temp:=Temp+FunctionKeyList[I][J];
   End;
   Temp:=Copy(Temp,1,6);
   CrtWrite(Temp);
   TextColor(7);
   TextBackground(0);
   If I<N Then CrtWrite(Rep(' ',7-Length(Temp)));
  End;
 End;
 Window(1,VTop,ScrW,VBot);
 GotoXY(OldX,OldY);
End;

Procedure DoCls;Begin
 If Not(EndOfStmt)Then EvalI;
 If(InGraph)Then Begin
  If(ViewOn)Then ClearViewPort
            Else ClearDevice;
  GCol:=0;
  GRow:=0;
 End
  Else
 ClrScr;
 ShowFunctionKey;
End;

Procedure DoColor;
Var
 F,B:Integer;
Begin
 F:=-1;
 B:=-1;
 If Not(EndOfStmt)and(NextCh<>',')Then F:=EvalI;
 If Accept(',')Then Begin
  If Not(EndOfStmt)and(NextCh<>',')Then B:=EvalI;
  If Accept(',')Then EvalI;
 End;
 If ErrCode<>0 Then Exit;
 If((F>31)and Not((InGraph)and(GMode=13)and(F<=255)))or(B>15)Then Err(5) Else
 If(InGraph)Then Begin
  If GMode=1 Then Begin
   If F>=0 Then SetBkColor(F and 15);
  End
   Else
  Begin
   If F>=0 Then GFore:=GColor(F);
   If B>=0 Then SetBkColor(B);
  End;
 End
  Else
 Begin
  If F>=0 Then Begin
   If F>15 Then TextColor((F and 15)+Blink)
           Else TextColor(F);
  End;
  If B>=0 Then TextBackground(B and 7);
 End;
End;

Procedure DoLocate;
Var
 R,C:Integer;
Begin
 R:=WhereY+VTop-1;
 C:=WhereX;
 If(InGraph)Then Begin
  R:=GRow+1;
  C:=GCol+1;
 End;
 If Not(EndOfStmt)and(NextCh<>',')Then R:=EvalI;
 If Accept(',')Then Begin
  If Not(EndOfStmt)and(NextCh<>',')Then C:=EvalI;
  While Accept(',')do If Not(EndOfStmt)and(NextCh<>',')Then EvalI;
 End;
 If ErrCode<>0 Then Exit;
 If(InGraph)Then Begin
  If(R<1)or(R>GRows)or(C<1)or(C>ScrW)Then Err(5)
   Else
  Begin
   GRow:=R-1;
   GCol:=C-1;
  End;
 End
  Else
 If(R<VTop)or(R>VBot)or(C<1)or(C>ScrW)Then Err(5)
                                      Else GotoXY(C,R-VTop+1);
End;

Procedure DoKey;
Var
 N:Integer;
Begin
 If NextCh='('Then DoEvSet(EvParse(kKEY,False)) Else
 If AcceptTok(kON)Then Begin
  KeyFunction:=True;
  ShowFunctionKey;
 End
  Else
 If AcceptTok(kOFF)Then Begin
  KeyFunction:=False;
  ShowFunctionKey;
 End
  Else
 If AcceptTok(kLIST)Then Begin
  For N:=1 to 10 do Begin
   VS:=FunctionKeyList[N];
   While Pos(#13,VS)>0 do Delete(VS,Pos(#13,VS),1);
   OutS('F'+IntToStr(N)+' '+VS);
   OutLn;
  End;
 End
  Else
 Begin
  N:=EvalI;
  Expect(',');
  EvalS;
  If ErrCode<>0 Then Exit;
  If(N<1)or(N>10)Then Err(5)
   Else
  Begin
   FunctionKeyList[N]:=Copy(VS,1,15);
   ShowFunctionKey;
  End;
 End;
End;

Procedure DoWidth;
Var
 N:Integer;
Begin
 If(NextCh='"')or(NextCh='#')Then Begin
  SkipStmt;
  Exit;
 End;
 N:=EvalI;
 If Accept(',')Then EvalI;
 If ErrCode<>0 Then Exit;
 If(N<>40)and(N<>80)Then Err(5)
  Else
 Begin
  If N=40 Then TextMode(C40)
          Else TextMode(C80);
  ScrW:=N;
  VTop:=1;
  VBot:=TxBot;
  Window(1,1,ScrW,VBot);
  ClrScr;
  ShowFunctionKey;
 End;
End;

 { Son }
Procedure Tone(F,D:LongInt);Begin
 PmTone(F,D);
End;

Procedure DoSound;
Var
 F,D:Double;
Begin
 F:=EvalN;
 Expect(',');
 D:=EvalN;
 If ErrCode<>0 Then Exit;
 If((F<37)and(F<>0))or(F>32767)or(D<0)or(D>65535)Then Err(5)
                                                 Else Tone(Trunc(F),Trunc(D*1000/18.2));
End;

Procedure PlayStr(Const S:String;Depth:Integer);
Const
 NoteOfs:Array['A'..'G']of Byte=(9,11,0,2,4,5,7);
Var
 I,N,L:Integer;
 C:Char;
 D:Double;
 R:TRef;

 Function Num(Def:Integer):Integer;
 Var
  V:Integer;
 Begin
  While(I<=Length(S))and(S[I]=' ')do Inc(I);
  If(I<=Length(S))and(S[I]='=')Then Begin
   Inc(I);
   Num:=SubNum(S,I);
  End
   Else
  If(I<=Length(S))and(S[I]in['0'..'9'])Then Begin
   V:=0;
   While(I<=Length(S))and(S[I]in['0'..'9'])do Begin
    If V<1000 Then V:=V*10+Ord(S[I])-48;
    Inc(I);
   End;
   Num:=V;
  End
   Else
  Num:=Def;
 End;

Begin
 If Depth>8 Then Err(7);
 I:=1;
 While(I<=Length(S))and(ErrCode=0)do Begin
  C:=UpCase(S[I]);
  Inc(I);
  N:=-2;
  Case C of
   'A'..'G':Begin
    N:=POct*12+NoteOfs[C];
    If(I<=Length(S))and(S[I]in['#','+','-'])Then Begin
     If S[I]='-'Then Dec(N)
                Else Inc(N);
     Inc(I);
    End;
    L:=Num(PLen);
   End;
   'N':Begin
    N:=Num(0)-1;
    L:=PLen;
   End;
   'P','R':Begin
    N:=-1;
    L:=Num(PLen);
   End;
   'O':POct:=Num(4)mod 7;
   '>':If POct<6 Then Inc(POct);
   '<':If POct>0 Then Dec(POct);
   'L':PLen:=Num(4);
   'T':PTempo:=Num(120);
   'X':If SubRef(S,I,R)and(R.T='$')and(PStrPtr(R.P)^<>NIL)Then PlayStr(PStrPtr(R.P)^^,Depth+1);
   'M':If I<=Length(S)Then Begin
    Case UpCase(S[I])of
     'N':PStyle:=7;
     'L':PStyle:=8;
     'S':PStyle:=6;
    End;
    Inc(I);
   End;
  End;
  If(PLen<1)or(PLen>64)or(PTempo<32)or(PTempo>255)Then Err(5);
  If(N>-2)and(ErrCode=0)Then Begin
   If(L<1)or(L>64)Then L:=PLen;
   D:=240000.0/(PTempo*L);
   While(I<=Length(S))and(S[I]='.')do Begin
    D:=D*1.5;
    Inc(I);
   End;
   If N<0 Then Delay(Trunc(D))
    Else
   Begin
    Tone(Trunc(440*Exp((N-57)*Ln(2)/12)+0.5),Trunc(D*PStyle/8));
    Delay(Trunc(D*(8-PStyle)/8));
   End;
  End;
 End;
End;

Procedure DoPlay;Begin
 EvalS;
 PushS(VS);
 If ErrCode=0 Then PlayStr(SS[SSP],0);
End;

 { Graphiques }
Function NeedGraph:Boolean;Begin
 NeedGraph:=InGraph;
 If Not(InGraph)Then Err(5);
End;

Procedure Pair(Var A,B:Double);Begin
 Expect('(');
 A:=EvalN;
 Expect(',');
 B:=EvalN;
 Expect(')');
End;

Procedure ParseXY(Var X,Y:Integer);
Var
 Rel:Boolean;
 A,B:Double;
Begin
 Rel:=AcceptTok(kSTEP);
 Pair(A,B);
 If(Rel)Then Begin
  A:=A+UnX(GLX);
  B:=B+UnY(GLY);
 End;
 X:=MapX(A);
 Y:=MapY(B);
End;

Function OptColor:Integer;Begin
 OptColor:=GFore;
 If Not(EndOfStmt)and(NextCh<>',')Then OptColor:=GColor(EvalI);
End;

Procedure DoScreen;
Var
 M,Driver,Mode,H:Integer;
Begin
 M:=0;
 If NextCh<>','Then M:=EvalI;
 While Accept(',')do If Not(EndOfStmt)and(NextCh<>',')Then EvalI;
 If ErrCode<>0 Then Exit;
 Case M of
  0:If(InGraph)Then Begin
   InGraph:=False;
   ColMask:=15;
   GMode:=0;
   SetUserH(400);
   CloseGraph;
   TextMode(C80);
   ScrW:=80;
   VTop:=1;
   VBot:=TxBot;
   Window(1,1,ScrW,VBot);
   ClrScr;
   ShowFunctionKey;
  End;
  1,2,7,8,9,12,13:Begin
    { QBasic : SCREEN 12 = 640 x 480 (30 lignes de texte), SCREEN 13 =
      320 x 200 en 256 couleurs (points doubles, 40 colonnes) }
   If M=12 Then H:=480
           Else H:=400;
   If M=13 Then ColMask:=255
           Else ColMask:=15;
   If H<>FbH Then SetUserH(H);
   If Not(InGraph)Then Begin
    Driver:=VGA;
    Mode:=VGAHi;
    InitGraph(Driver,Mode,'');
    Mode:=GraphResult;
    If Mode<>grOk Then Begin
     ScreenMsg(GraphErrorMsg(Mode));
     Err(5);
     Exit;
    End;
    InGraph:=True;
   End;
   If M=13 Then Pal256
           Else DefaultPal;
   SetViewPort(0,0,GetMaxX,GetMaxY,ClipOn);
   ViewOn:=False;
   WinOn:=False;
   VOX:=0;
   VOY:=0;
   GMode:=M;
   GW:=640;
   GH:=200;
   If M in[1,7,13]Then GW:=320;
   If M=9 Then GH:=350;
   If M=12 Then GH:=480;
   GRows:=25;
   If M=12 Then GRows:=30;
   GFore:=15;
   If M=1 Then GFore:=GColor(3);
   ScrW:=GW div 8;
   GLX:=GW div 2;
   GLY:=GH div 2;
   GCol:=0;
   GRow:=0;
   ClearDevice;
  End;
  Else Err(5);
 End;
End;

Procedure DoPset(IsSet:Boolean);
Var
 X,Y,C:Integer;
Begin
 If Not(NeedGraph)Then Exit;
 ParseXY(X,Y);
 If(IsSet)Then C:=GFore
          Else C:=0;
 If Accept(',')Then C:=GColor(EvalI);
 If ErrCode<>0 Then Exit;
 SetFillStyle(SolidFill,C);
 Bar(SXp(X),SYp(Y),SXp(X+1)-1,SYp(Y+1)-1);
 GLX:=X;
 GLY:=Y;
End;

Procedure DoLine;
Var
 X1,Y1,X2,Y2,C:Integer;
 B:TKey;
Begin
 If Not(NeedGraph)Then Exit;
 X1:=GLX;
 Y1:=GLY;
 If NextCh<>'-'Then ParseXY(X1,Y1);
 Expect('-');
 GLX:=X1;
 GLY:=Y1;
 ParseXY(X2,Y2);
 C:=GFore;
 B:='';
 If Accept(',')Then Begin
  C:=OptColor;
  If Accept(',')Then B:=ReadWord;
 End;
 If ErrCode<>0 Then Exit;
 SetColor(C);
 If B='B'Then Rectangle(SXp(X1),SYp(Y1),SXp(X2),SYp(Y2)) Else
 If B='BF'Then Begin
  SetFillStyle(SolidFill,C);
  Order(X1,X2);
  Order(Y1,Y2);
  Bar(SXp(X1),SYp(Y1),SXp(X2+1)-1,SYp(Y2+1)-1);
 End
  Else
 Line(SXp(X1),SYp(Y1),SXp(X2),SYp(Y2));
 GLX:=X2;
 GLY:=Y2;
End;

Procedure DoCircle;
Var
 X,Y,C:Integer;
 R,A1,A2,Asp,RX,RY:Double;
Begin
 If Not(NeedGraph)Then Exit;
 ParseXY(X,Y);
 Expect(',');
 R:=EvalN;
 C:=GFore;
 A1:=0;
 A2:=2*Pi;
 Asp:=4/3*GH/GW;
 If Accept(',')Then Begin
  C:=OptColor;
  If Accept(',')Then Begin
   If NextCh<>','Then A1:=Abs(EvalN);
   If Accept(',')Then Begin
    If NextCh<>','Then A2:=Abs(EvalN);
    If Accept(',')Then Asp:=EvalN;
   End;
  End;
 End;
 If ErrCode<>0 Then Exit;
 If(WinOn)Then R:=R*(VWid-1)/Abs(WX2-WX1);
 If Asp<=0 Then Asp:=1;
 RX:=R;
 RY:=R*Asp;
 If Asp>1 Then Begin
  RX:=R/Asp;
  RY:=R;
 End;
 SetColor(C);
 Ellipse(SXp(X),SYp(Y),Trunc(A1*180/Pi+0.5),Trunc(A2*180/Pi+0.5),
         Trunc(RX*(GetMaxX+1)/GW),Trunc(RY*(GetMaxY+1)/GH));
 GLX:=X;
 GLY:=Y;
End;

Procedure DoPaint;
Const
 MaxSeed=1000;
Var
 X,Y,C,B,N,XL,XR,DY:Integer;
 SX,SY:Array[1..MaxSeed]of Integer;
 Run:Boolean;

 Function Free(PX,PY:Integer):Boolean;
 Var
  P:Word;
 Begin
  P:=GetPixel(PX,PY);
  Free:=(P<>B)and(P<>C);
 End;

 Procedure Push(PX,PY:Integer);Begin
  If N<MaxSeed Then Begin
   Inc(N);
   SX[N]:=PX;
   SY[N]:=PY;
  End;
 End;

Begin
 If Not(NeedGraph)Then Exit;
 ParseXY(X,Y);
 C:=GFore;
 B:=-1;
 If Accept(',')Then Begin
  C:=OptColor;
  If Accept(',')Then B:=GColor(EvalI);
 End;
 If ErrCode<>0 Then Exit;
 If B<0 Then B:=C;
 X:=SXp(X);
 Y:=SYp(Y);
 If(X<0)or(Y<0)or(X>GetMaxX)or(Y>GetMaxY)Then Exit;
 SetColor(C);
 N:=0;
 Push(X,Y);
 While N>0 do Begin
  X:=SX[N];
  Y:=SY[N];
  Dec(N);
  If Free(X,Y)Then Begin
   XL:=X;
   While(XL>0)and Free(XL-1,Y)do Dec(XL);
   XR:=X;
   While(XR<GetMaxX)and Free(XR+1,Y)do Inc(XR);
   Line(XL,Y,XR,Y);
   DY:=-1;
   Repeat
    If(Y+DY>=0)and(Y+DY<=GetMaxY)Then Begin
     Run:=False;
     For X:=XL to XR do If Free(X,Y+DY)Then Begin
      If Not(Run)Then Push(X,Y+DY);
      Run:=True;
     End
      Else
     Run:=False;
    End;
    Inc(DY,2);
   Until DY>1;
  End;
 End;
End;

Procedure DrawStr(Const S:String;Depth:Integer);
Const
 DrawScale:Integer=4;
Var
 I,N,X,Y,DX,DY:Integer;
 C:Char;
 NoDraw,NoMove:Boolean;
 R:TRef;

 Function Num(Def:Integer):Integer;
 Var
  V:Integer;
  Neg:Boolean;
 Begin
  While(I<=Length(S))and(S[I]=' ')do Inc(I);
  Neg:=False;
  If(I<=Length(S))and(S[I]in['+','-'])Then Begin
   Neg:=S[I]='-';
   Inc(I);
  End;
  If(I<=Length(S))and(S[I]='=')Then Begin
   Inc(I);
   V:=SubNum(S,I);
  End
   Else
  If(I<=Length(S))and(S[I]in['0'..'9'])Then Begin
   V:=0;
   While(I<=Length(S))and(S[I]in['0'..'9'])do Begin
    If V<10000 Then V:=V*10+Ord(S[I])-48;
    Inc(I);
   End;
  End
   Else
  V:=Def;
  If(Neg)Then V:=-V;
  Num:=V;
 End;

Begin
 If Depth>8 Then Err(7);
 I:=1;
 NoDraw:=False;
 NoMove:=False;
 While(I<=Length(S))and(ErrCode=0)do Begin
  C:=UpCase(S[I]);
  Inc(I);
  DX:=0;
  DY:=0;
  Case C of
   'U':DY:=-1;
   'D':DY:=1;
   'L':DX:=-1;
   'R':DX:=1;
   'E':Begin
    DX:=1;
    DY:=-1;
   End;
   'F':Begin
    DX:=1;
    DY:=1;
   End;
   'G':Begin
    DX:=-1;
    DY:=1;
   End;
   'H':Begin
    DX:=-1;
    DY:=-1;
   End;
   'B':NoDraw:=True;
   'N':NoMove:=True;
   'C':GFore:=GColor(Num(15));
   'S':DrawScale:=Num(4);
   'A':Num(0);
   'X':If SubRef(S,I,R)and(R.T='$')and(PStrPtr(R.P)^<>NIL)Then DrawStr(PStrPtr(R.P)^^,Depth+1);
  End;
  If C in['U','D','L','R','E','F','G','H','M']Then Begin
   If C='M'Then Begin
    While(I<=Length(S))and(S[I]=' ')do Inc(I);
    If(I<=Length(S))and(S[I]in['+','-'])Then Begin
     X:=GLX+Num(0)*DrawScale div 4;
     If(I<=Length(S))and(S[I]=',')Then Inc(I);
     Y:=GLY+Num(0)*DrawScale div 4;
    End
     Else
    Begin
     X:=Num(GLX);
     If(I<=Length(S))and(S[I]=',')Then Inc(I);
     Y:=Num(GLY);
    End;
   End
    Else
   Begin
    N:=Num(1)*DrawScale div 4;
    X:=GLX+DX*N;
    Y:=GLY+DY*N;
   End;
   If Not(NoDraw)Then Begin
    SetColor(GFore);
    Line(SXp(GLX),SYp(GLY),SXp(X),SYp(Y));
   End;
   If Not(NoMove)Then Begin
    GLX:=X;
    GLY:=Y;
   End;
   NoDraw:=False;
   NoMove:=False;
  End;
 End;
End;

Procedure DoDraw;Begin
 If Not(NeedGraph)Then Exit;
 EvalS;
 PushS(VS);
 If ErrCode=0 Then DrawStr(SS[SSP],0);
End;

Function Bpp:Integer;Begin
 Case GMode of
  1:Bpp:=2;
  2:Bpp:=1;
  Else Bpp:=4;
 End;
End;

 { GET (x1,y1)-(x2,y2),tableau et PUT (x,y),tableau[,action] graphiques,
   au format du GW-BASIC : largeur en bits, hauteur, puis les pixels. }
Procedure DoGraphGetPut(IsPut:Boolean);
Var
 X1,Y1,X2,Y2,X,Y,B,W,H,RB,C,E,Act:Integer;
 A:PArr;
 O,Q:Word;
Begin
 If Not(NeedGraph)Then Exit;
 ParseXY(X1,Y1);
 If Not(IsPut)Then Begin
  Expect('-');
  ParseXY(X2,Y2);
 End;
 Expect(',');
 ArrRef(A,O);
 Act:=kXOR;
 If(IsPut)and Accept(',')Then Begin
  Act:=PeekTok;
  If Act in[kPSET,kPRESET,kAND,kOR,kXOR]Then SkipTok
                                       Else SynErr;
 End;
 If ErrCode<>0 Then Exit;
 B:=Bpp;
 If(IsPut)Then Begin
  W:=PInt(@A^.Data^[O])^div B;
  H:=PInt(@A^.Data^[O+2])^;
  X2:=X1+W-1;
  Y2:=Y1+H-1;
 End
  Else
 Begin
  Order(X1,X2);
  Order(Y1,Y2);
  W:=X2-X1+1;
  H:=Y2-Y1+1;
 End;
 RB:=(W*B+7)div 8;
 If(W<1)or(H<1)or(4+LongInt(RB)*H>A^.Size-O)or(X1<0)or(Y1<0)or
   (X2>=GW)or(Y2>=GH)Then Begin
  Err(5);
  Exit;
 End;
 If Not(IsPut)Then Begin
  PInt(@A^.Data^[O])^:=W*B;
  PInt(@A^.Data^[O+2])^:=H;
  FillChar(A^.Data^[O+4],RB*H,0);
 End;
 For Y:=0 to H-1 do For X:=0 to W-1 do Begin
  Q:=O+4+Y*RB+(X*B)div 8;
  E:=8-B-(X*B)mod 8;
  C:=LogColor(GetPixel(SXp(X1+X),SYp(Y1+Y)));
  If(IsPut)Then Begin
   E:=(A^.Data^[Q]shr E)and(1 shl B-1);
   Case Act of
    kPSET:C:=E;
    kPRESET:C:=Not E and(1 shl B-1);
    kAND:C:=C and E;
    kOR:C:=C or E;
    Else C:=C xor E;
   End;
   SetFillStyle(SolidFill,GColor(C));
   Bar(SXp(X1+X),SYp(Y1+Y),SXp(X1+X+1)-1,SYp(Y1+Y+1)-1);
  End
   Else
  A^.Data^[Q]:=A^.Data^[Q]or((C and(1 shl B-1))shl E);
 End;
End;

 { VIEW [[SCREEN](x1,y1)-(x2,y2)[,[couleur][,bordure]]] et VIEW PRINT }
Procedure DoView;
Var
 S:Boolean;
 X1,Y1,X2,Y2,F,B:Integer;
Begin
 If AcceptTok(kPRINT)Then Begin
  X1:=1;
  Y1:=24;
  If Not(EndOfStmt)Then Begin
   X1:=EvalI;
   ExpectTok(kTO);
   Y1:=EvalI;
  End;
  If ErrCode<>0 Then Exit;
  If(X1<1)or(Y1>24)or(X1>Y1)Then Err(5)
   Else
  Begin
   VTop:=X1;
   VBot:=Y1;
   If Not(InGraph)Then Window(1,VTop,ScrW,VBot);
  End;
  Exit;
 End;
 If Not(NeedGraph)Then Exit;
 SetViewPort(0,0,GetMaxX,GetMaxY,ClipOn);
 ViewOn:=False;
 VOX:=0;
 VOY:=0;
 If(EndOfStmt)Then Exit;
 S:=AcceptTok(kSCREEN);
 Expect('(');
 X1:=EvalI;
 Expect(',');
 Y1:=EvalI;
 Expect(')');
 Expect('-');
 Expect('(');
 X2:=EvalI;
 Expect(',');
 Y2:=EvalI;
 Expect(')');
 F:=-1;
 B:=-1;
 If Accept(',')Then Begin
  If Not(EndOfStmt)and(NextCh<>',')Then F:=EvalI;
  If Accept(',')Then B:=EvalI;
 End;
 If ErrCode<>0 Then Exit;
 Order(X1,X2);
 Order(Y1,Y2);
 If(X1<0)or(Y1<0)or(X2>=GW)or(Y2>=GH)Then Begin
  Err(5);
  Exit;
 End;
 If B>=0 Then Begin
  SetColor(GColor(B));
  Rectangle(SXp(X1-1),SYp(Y1-1),SXp(X2+1),SYp(Y2+1));
 End;
 SetViewPort(SXp(X1),SYp(Y1),SXp(X2+1)-1,SYp(Y2+1)-1,ClipOn);
 If F>=0 Then Begin
  SetFillStyle(SolidFill,GColor(F));
  Bar(0,0,SXp(X2+1)-1-SXp(X1),SYp(Y2+1)-1-SYp(Y1));
 End;
 ViewOn:=True;
 VX1:=X1;
 VY1:=Y1;
 VX2:=X2;
 VY2:=Y2;
 If(S)Then Begin
  VOX:=X1;
  VOY:=Y1;
 End;
 GLX:=VOX+(X2-X1)div 2;
 GLY:=VOY+(Y2-Y1)div 2;
End;

 { WINDOW [[SCREEN](x1,y1)-(x2,y2)] }
Procedure DoWindow;
Var
 T:Double;
Begin
 If Not(NeedGraph)Then Exit;
 WinOn:=False;
 If(EndOfStmt)Then Exit;
 WinScr:=AcceptTok(kSCREEN);
 Pair(WX1,WY1);
 Expect('-');
 Pair(WX2,WY2);
 If ErrCode<>0 Then Exit;
 If(WX1=WX2)or(WY1=WY2)Then Begin
  Err(5);
  Exit;
 End;
 If WX1>WX2 Then Begin
  T:=WX1;
  WX1:=WX2;
  WX2:=T;
 End;
 If WY1>WY2 Then Begin
  T:=WY1;
  WY1:=WY2;
  WY2:=T;
 End;
 WinOn:=True;
End;

 { COMMON et CHAIN [MERGE] f$[,[ligne][,[ALL][,DELETE intervalle]]] }
Procedure DoCommon;
Var
 K:TKey;
Begin
 Repeat
  If Not(NextCh in['A'..'Z'])Then Begin
   SynErr;
   Exit;
  End;
  ReadName(K);
  If Accept('(')Then Begin
   Expect(')');
   K:=K+'()';
  End;
  If Length(CommonStr)+Length(K)<254 Then CommonStr:=CommonStr+K+',';
 Until Not Accept(',');
End;

Procedure KeepCommon;
Var
 V,PV,NV:PVar;
 A,PAr,NA:PArr;
Begin
 DropFields(0,NIL);
 V:=VarList;
 PV:=NIL;
 While V<>NIL do Begin
  NV:=V^.Next;
  If Pos(','+V^.Name+',',CommonStr)=0 Then Begin
   If PV=NIL Then VarList:=NV
             Else PV^.Next:=NV;
   If V^.Name[Length(V^.Name)]='$'Then SetStrP(@V^.Value,'');
   FreeMem(V,SizeOf(TVar)-41+Length(V^.Name));
  End
   Else
  PV:=V;
  V:=NV;
 End;
 A:=ArrList;
 PAr:=NIL;
 While A<>NIL do Begin
  NA:=A^.Next;
  If Pos(','+A^.Name+'(),',CommonStr)=0 Then Begin
   If PAr=NIL Then ArrList:=NA
              Else PAr^.Next:=NA;
   FreeArr(A);
  End
   Else
  PAr:=A;
  A:=NA;
 End;
End;

Procedure DoChain;
Var
 Mg,All,Del:Boolean;
 L,A,B:Word;
 K,I:Integer;
Begin
 Mg:=AcceptTok(kMERGE);
 EvalS;
 K:=SSP;
 PushS(VS);
 L:=0;
 I:=-1;
 All:=False;
 Del:=False;
 If Accept(',')Then Begin
  If(IsDigit)Then Begin
   L:=ParseLineNum;
   I:=0;
  End;
  If Accept(',')Then Begin
   If Not(PeekTok=kDELETE)and(NextCh<>',')Then All:=ReadWord='ALL';
   If Accept(',')or(PeekTok=kDELETE)Then Begin
    ExpectTok(kDELETE);
    ParseRange(A,B);
    Del:=True;
   End;
  End;
 End;
 If ErrCode<>0 Then Exit;
 If(Del)Then Begin
  I:=1;
  While I<=NumberLine do If(PA[I]^.Num>=A)and(PA[I]^.Num<=B)Then RemoveLine(I)
                                                         Else Inc(I);
  I:=-1;
  If L<>0 Then I:=0;
 End;
 If Not(All or Mg)Then KeepCommon;
 CommonStr:=',';
 LoadProgram(SS[K+1],Mg);
 SSP:=K;
 If ErrCode<>0 Then Exit;
 FreeFns;
 ResetRun;
 If NumberLine=0 Then StopExec:=True Else
 If I>=0 Then JumpTo(L)
         Else GotoIdx(1);
End;

Procedure HelpCommand;
Var
 I:Integer;
Begin
 For I:=1 to NK do If KW[I]<>''Then Begin
  If OutCol+10>ScrW Then OutLn;
  OutS(KW[I]+Rep(' ',10-Length(KW[I])));
 End;
 OutLn;
End;

 { Execution d'une instruction }
Procedure DoSleep(X:Double);
Var
 T0:LongInt;
Begin
 T0:=MsNow;
 Repeat
  If(KeyBuf<>'')or KeyPressed Then Exit;
  If(X>0)and(MsNow-T0>=X*1000)Then Exit;
  Delay(20);
 Until False;
End;

Procedure ExecStatement;
Var
 T,I:Integer;
 C:Char;
 X:Double;
Begin
 C:=NextCh;
 If(C=#0)or(C=':')Then Exit;
 If C=''''Then Begin
  CurrPos:=Length(CurrLine)+1;
  Exit;
 End;
 If C in['A'..'Z']Then Begin
  If Not QbWordStmt Then DoLet;
  Exit;
 End;
 T:=TokAt(CurrPos);
 If T=0 Then Begin
  SynErr;
  Exit;
 End;
 SkipTok;
 { QBasic : END IF, END SELECT, END SUB, END FUNCTION, END TYPE }
 If T=kEND Then Begin
  If AcceptTok(kIF)Then Exit;
  If AcceptWord('SELECT')Then Begin
   If SelSP=0 Then Err(42)
              Else Dec(SelSP);
   Exit;
  End;
  If AcceptWord('SUB')or AcceptWord('FUNCTION')Then Begin
   DoEndProc;
   Exit;
  End;
  If AcceptWord('TYPE')Then Exit;
 End;
 Case T of
  kEND:Begin
   CloseAll;
   InHandler:=False;
   If CurrLinePtr>0 Then Begin
    ContOk:=True;
    ContPtr:=CurrLinePtr;
    ContPos:=CurrPos;
    ContJump:=False;
   End;
   StopExec:=True;
  End;
  kFOR:DoFor;
  kNEXT:DoNext;
  kDATA:SkipData;
  kINPUT:DoInput(False);
  kDIM:DoDim(False);
  kREAD:DoRead;
  kLET:DoLet;
  kGOTO:JumpTo(ParseLabel);
  kRUN:Begin
   If NextCh='"'Then Begin
    Err(73);
    Exit;
   End
    Else
   Begin
    I:=-1;
    If(LabelNext)Then I:=ParseLabel;
    If ErrCode<>0 Then Exit;
   End;
   ClearAll;
   If NumberLine=0 Then StopExec:=True Else
   If I>=0 Then JumpTo(I)
           Else GotoIdx(1);
  End;
  kIF:DoIf;
  kRESTORE:DoRestore;
  kGOSUB:PushGosub(ParseLabel);
  kRETURN:DoReturn;
  kREM:CurrPos:=Length(CurrLine)+1;
  kSTOP:Begin
   DoBreak(CurrPos);
   ContJump:=False;
  End;
  kPRINT:DoPrint(0);
  kLIST,kNEW,kLLIST,kEDIT,kDELETE,kAUTO,kRENUM,kLOAD,kMERGE,kSAVE,kCHAIN:Err(73);
  kON:DoOn;
  kMOTOR:SkipStmt;
  kDEF:DoDef;
  kPOKE,kOUT:Begin
   X:=EvalN;
   Expect(',');
   I:=EvalB;
   If ErrCode=0 Then Begin
    If T=kPOKE Then PokeB(DefSeg,Word(RoundI(X)),I)
    ;
   End;
  End;
  kCONT:Err(73);
  kLPRINT:DoPrint(-1);
  kWIDTH:DoWidth;
  kELSE:Begin
    { QBasic : ELSE seul en tete de ligne (IF bloc) -> END IF }
   I:=1;
   While(I<StmtPos)and(CurrLine[I]in[' ',#9])do Inc(I);
   If I>=StmtPos Then DoElseFlow
                 Else CurrPos:=Length(CurrLine)+1;
  End;
  kTRON:Tron:=True;
  kTROFF:Tron:=False;
  kSWAP:DoSwap;
  kERASE:DoErase;
  kERROR:Begin
   I:=EvalI;
   If ErrCode=0 Then Begin
    If(I<1)or(I>255)Then Err(5)
                    Else Err(I);
   End;
  End;
  kRESUME:Begin
   If Not(InHandler)Then Err(20)
    Else
   Begin
    InHandler:=False;
    If AcceptTok(kNEXT)Then Begin
     LoadLine(ResPtr);
     CurrPos:=ResPos;
     SkipStmt;
    End
     Else
    Begin
     I:=0;
     If(LabelNext)Then I:=ParseLabel;
     If ErrCode<>0 Then Exit;
     If I<>0 Then JumpTo(I)
      Else
     Begin
      LoadLine(ResPtr);
      CurrPos:=ResPos;
      Jumped:=True;
     End;
    End;
   End;
  End;
  44..47:DoDefType(T);
  kLINE:If AcceptTok(kINPUT)Then DoInput(True)
                            Else DoLine;
  kWHILE:DoWhile;
  kWEND:DoWend;
  kWRITE:DoWrite;
  kOPTION:DoOption;
  kRANDOMIZE:DoRandomize;
  kOPEN:DoOpen;
  kCLOSE:DoClose;
  kCOLOR:DoColor;
  kCLS:DoCls;
  kSOUND:DoSound;
  kBEEP:Tone(800,250);
  kPSET,kPRESET:DoPset(T=kPSET);
  kSCREEN:DoScreen;
  kKEY:DoKey;
  kLOCATE:DoLocate;
  kHELP:HelpCommand;
  kSLEEP:Begin
    { QBasic : SLEEP [secondes] ; une touche interrompt l'attente }
   X:=0;
   If Not(EndOfStmt)Then X:=EvalN;
   If ErrCode=0 Then DoSleep(X);
  End;
  kMID:DoMidStmt;
  kFILES:DoFiles;
  kSYSTEM:Begin
   CloseAll;
   If(RunOnly)Then Terminated:=True;
   StopExec:=True;
  End;
  kNAME:DoName;
  kKILL:DoKill;
  kRESET:CloseAll;
  kCOMMON:DoCommon;
  kCAT:DoFiles;
  kCLEAR,kCLR:Begin
   SkipStmt;
   ClearAll;
  End;
  kFIELD:DoField;
  kGET,kPUT:If(NextCh='(')or(PeekTok=kSTEP)Then DoGraphGetPut(T=kPUT)
                                           Else DoFileGetPut(T=kPUT);
  kLSET,kRSET:DoLRSet(T=kRSET);
  kBLOAD,kBSAVE:DoBSaveLoad(T=kBLOAD);
  kCALL,kCALLS:Begin
   I:=FindProc(PeekName);
   If(I>0)and(T=kCALL)and Not(Procs[I].IsFunc)Then Begin
    Inc(CurrPos,Length(Procs[I].Name));
    CallSub(I,True);
   End
    Else
   If T=kCALL Then Err(35)
              Else DoCall(True);
  End;
  kPALETTE:DoPalette;
  kWAIT:DoWait;
  kVIEW:DoView;
  kWINDOW:DoWindow;
  kTIMER,kCOM,kPEN,kSTRIG:Begin
   If(T=kSTRIG)and(NextCh<>'(')Then Begin
    If Not(AcceptTok(kON)or AcceptTok(kOFF))Then SynErr;
   End
    Else
   DoEvSet(EvParse(T,False));
  End;
  kLOCK,kUNLOCK,kLCOPY,kPCOPY:SkipStmt;
  kENVIRON:Begin
   EvalS;
   If ErrCode<>0 Then Exit;
   I:=Pos('=',VS);
   If(I<2)or(EnvCnt>=64)Then Err(5)
    Else
   Begin
    VS:=StrToUpper(Copy(VS,1,I-1))+Copy(VS,I,255);
    I:=EnvFind(Copy(VS,1,I-1));
    If I<0 Then Begin
     I:=EnvCnt;
     Inc(EnvCnt);
    End;
    SetStrP(@EnvList^[I],VS);
   End;
  End;
  kIOCTL:Begin
   Accept('#');
   CheckFile(EvalI,' ');
   Expect(',');
   EvalS;
   Err(5);
  End;
  kDATE,kTIME:DoSetDateTime(T);
  kPAINT:DoPaint;
  kCIRCLE:DoCircle;
  kDRAW:DoDraw;
  kPLAY:If PeekTok in[kON,kOFF,kSTOP]Then DoEvSet(25)
                                    Else DoPlay;
  kCHDIR,kMKDIR,kRMDIR:DoDir(T);
  kSHELL:DoShell;
  kTO,kTHEN,kTAB,kSTEP,kUSR,kFN,kSPC,kNOT,kERL,kERR,kSTRING,kUSING,kINSTR,
  kVARPTR,kCSRLIN,kPOINT,kOFF,kINKEY,kAND..kMOD,128,129,131..158,160,162..164,
  kERDEV,kPMAP,kLTRIM..kTRIM,205..215:SynErr;
  Else Err(73);
 End;
End;

 { Traitement d'une erreur : interception par ON ERROR ou affichage }
Function HandleError:Boolean;
Var
 E:Integer;
 L:Word;
Begin
 HandleError:=False;
 E:=ErrCode;
 ErrCode:=0;
 If ForceLine>=0 Then L:=ForceLine Else
 If StmtPtr>0 Then L:=LnNum[StmtPtr]
              Else L:=0;
 ForceLine:=-1;
 ErrNum:=E;
 ErrLin:=L;
 If(OnErrLine<>0)and Not(InHandler)Then Begin
  InHandler:=True;
  ResPtr:=StmtPtr;
  ResPos:=StmtPos;
  JumpTo(OnErrLine);
  If ErrCode=0 Then Begin
   HandleError:=True;
   Exit;
  End;
  E:=ErrCode;
  ErrCode:=0;
 End;
 InHandler:=False;
  { QBasic : l'erreur est montree par l'EDI, curseur sur la ligne }
 LastErr:=E;
 LastErrLine:=StmtPtr;
 If Not(IdeRun)Then Begin
  If StmtPtr>0 Then ScreenMsg(ErrText(E)+MsgAtLine+IntToStr(StmtPtr))
               Else ScreenMsg(ErrText(E));
 End;
 ContOk:=False;
End;

 { Boucle d'execution. Lev = 0 : programme (SUB compris) ; Lev > 0 :
   corps d'une FUNCTION appelee dans une expression (jusqu'a END
   FUNCTION). SBase : base de la pile des chaines de l'expression
   appelante. Dans l'EDI : points d'arret (F9) et pas a pas (F8, F10). }
Var
 StepArmed:Boolean;

Function StmtEmpty:Boolean;
Var
 P:Integer;
Begin
 P:=CurrPos;
 While(P<=Length(CurrLine))and(CurrLine[P]in[' ',#9,':'])do Inc(P);
 StmtEmpty:=(P>Length(CurrLine))or(CurrLine[P]='''')or(TokAt(P)=kREM);
End;

Function AtLineStart:Boolean;
Var
 P:Integer;
Begin
 P:=1;
 While(P<CurrPos)and(CurrLine[P]in[' ',#9])do Inc(P);
 AtLineStart:=P>=CurrPos;
End;

Procedure RunLoop(Lev,SBase:Integer);
Var
 C:Char;
Begin
 Repeat
  Inc(PollCnt);
  If PollCnt and 15=0 Then Begin
   PollKey;
   If(CurrLinePtr>0)and(Lev=0)Then FireEvent;
  End;
  If(BreakFlag)Then Begin
   If Lev>0 Then Begin
    ErrCode:=-2;
    Exit;
   End;
   BreakFlag:=False;
   DoBreak(CurrPos);
   Exit;
  End;
  StmtPtr:=CurrLinePtr;
  StmtPos:=CurrPos;
  If(Lev=0)and(IdeRun)and(CurrLinePtr>0)and Not(StmtEmpty)Then Begin
   If StepMode>0 Then Begin
    If(StepArmed)and((StepMode=1)or(FrDepth<=StepDepth))Then Begin
     DoBreak(CurrPos);
     Exit;
    End;
    StepArmed:=True;
   End
    Else
   If(Bp[CurrLinePtr])and Not(SkipBp)and(AtLineStart)Then Begin
    DoBreak(CurrPos);
    Exit;
   End;
   SkipBp:=False;
  End;
  SSP:=SBase;
  If Lev=0 Then EvDepth:=0;
  OutF:=0;
  Jumped:=False;
  ExecStatement;
  If ErrCode<>0 Then Begin
   If Lev>0 Then Exit;
   If ErrCode=-1 Then Begin
    ErrCode:=0;
    StopExec:=True;
    Exit;
   End;
   If ErrCode=-2 Then Begin
    ErrCode:=0;
    BreakFlag:=False;
    CurrLinePtr:=StmtPtr;
    LoadLine(StmtPtr);
    DoBreak(StmtPos);
    Exit;
   End;
   If HandleError Then Continue;
   Exit;
  End;
  If(StopExec)Then Exit;
  If(Lev>0)and(FrDepth<Lev)Then Exit;
  If Not(Jumped)Then Begin
   C:=NextCh;
   If C=':'Then Inc(CurrPos) Else
   If(C='''')or(TokAt(CurrPos)=kELSE)Then CurrPos:=Length(CurrLine)+1 Else
   If C<>#0 Then Begin
    SynErr;
    If Lev>0 Then Exit;
    If HandleError Then Continue;
    Exit;
   End;
  End;
  If NextCh=#0 Then Begin
   If CurrLinePtr=0 Then Begin
    If Lev>0 Then Err(35);
    Exit;
   End;
   If CurrLinePtr>=NumberLine Then Begin
    If Lev>0 Then Begin
     Err(35);
     Exit;
    End;
    If(InHandler)Then Begin
     Err(19);
     HandleError;
    End;
    CloseAll;
    Exit;
   End;
   GotoIdx(CurrLinePtr+1);
  End;
 Until False;
End;

Procedure Execute;Begin
 StopExec:=False;
 RunLoop(0,0);
End;

 { Traitement d'une ligne tapee au clavier }
 { ==================================================================== }
 { QBasic : l'EDI (editeur plein ecran dessine en texte)                 }
 { ==================================================================== }
 { L'EDI est un ecran de texte de 80 x 25 (80 x 50 avec /H) dessine     }
 { dans sa propre image en memoire (IFb, palette IBmi). Tout est d'abord }
 { compose dans un tampon (BCh, BAt), puis Present ne redessine que les }
 { cellules qui ont change depuis l'image precedente (FCh, FAt) : on    }
 { peut tout recomposer a chaque touche sans clignotement.              }

Const
 KbUp=328;KbDown=336;KbLeft=331;KbRight=333;KbHome=327;KbEnd=335;
 KbPgUp=329;KbPgDn=337;KbIns=338;KbDel=339;KbCLeft=371;KbCRight=372;
 KbCHome=375;KbCEnd=373;KbShTab=271;KbF1=315;KbF2=316;KbF3=317;KbF4=318;
 KbF5=319;KbF6=320;KbF8=322;KbF9=323;KbF10=324;KbSF5=344;KbSF8=347;
 KbShift=1024;KbCtrlIns=2386;KbAltMenu=511;KbWake=510;KbMouse=$10000;
 MaxClip=1000;
 MaxHelpL=1200;
 MaxDItem=600;
 NMenu=8;
 NItem=38;
 cmNew=1;cmOpen=2;cmSave=3;cmSaveAs=4;cmPrint=5;cmQuit=6;cmCut=7;cmCopy=8;
 cmPaste=9;cmClear=10;cmDelLine=11;cmSelAll=12;cmSubs=13;cmOutput=14;
 cmFind=15;cmFindNext=16;cmChange=17;cmGoto=18;cmStart=19;cmRestart=20;
 cmCont=21;cmStep=22;cmStepOver=23;cmTrace=24;cmBp=25;cmClearBp=26;
 cmMono=27;cmUpper=28;cmHelpIdx=29;cmHelpEd=30;cmAbout=31;cmSyntax=32;
 MnTitle:Array[1..NMenu]of String[12]=('~Fichier','~'#144'dition','~Affichage',
  '~Recherche','E~x'#130'cution','~D'#130'bogage','~Options','A~ide');
 MnKeys:String[8]='FEARXDOI';
 MnFirst:Array[1..NMenu]of Byte=(1,9,16,18,22,25,32,35);
 MnCount:Array[1..NMenu]of Byte=(8,7,2,4,3,7,3,4);
 MnText:Array[1..NItem]of String[40]=(
  '~Nouveau','~Ouvrir...','~Enregistrer','Enregistrer ~sous...','-',
  '~Imprimer...','-','~Quitter',
  'Co~uper'#9'Maj+Suppr','~Copier'#9'Ctrl+Inser','C~oller'#9'Maj+Inser',
  '~Effacer'#9'Suppr','-','Supprimer la ~ligne'#9'Ctrl+Y','Tout ~s'#130'lectionner',
  '~SUBs...'#9'F2',#144'~cran de sortie'#9'F4',
  '~Rechercher...'#9'Ctrl+F','Rechercher le ~suivant'#9'F3','~Modifier...',
  '~Aller '#133' la ligne...'#9'Ctrl+G',
  '~D'#130'marrer'#9'Maj+F5','~Red'#130'marrer','~Continuer'#9'F5',
  '~Pas '#133' pas'#9'F8','Pas ~principal'#9'Maj+F8','-','~Suivre l''ex'#130'cution','-',
  'Point d''~arr'#136't'#9'F9','~Effacer les points d''arr'#136't',
  '~Noir et blanc','~Majuscules des mots-clefs','~Coloration syntaxique',
  '~Index des mots-clefs'#9'F1','~Utilisation de l'''#130'diteur','-',#133' ~propos de Zero QBasic...');
 MnCmd:Array[1..NItem]of Byte=(cmNew,cmOpen,cmSave,cmSaveAs,0,cmPrint,0,cmQuit,
  cmCut,cmCopy,cmPaste,cmClear,0,cmDelLine,cmSelAll,cmSubs,cmOutput,
  cmFind,cmFindNext,cmChange,cmGoto,cmStart,cmRestart,cmCont,
  cmStep,cmStepOver,0,cmTrace,0,cmBp,cmClearBp,cmMono,cmUpper,cmSyntax,
  cmHelpIdx,cmHelpEd,0,cmAbout);
  { mots du QBasic qui ne sont pas des jetons du GW-BASIC (majuscules) }
 QbList:String[255]=' DO LOOP SELECT CASE ELSEIF EXIT SUB FUNCTION AS INTEGER LONG SINGLE DOUBLE STRING UNTIL IS CONST SHARED STATIC DECLARE TYPE REDIM UCASE$ LCASE$ LBOUND UBOUND CLNG COMMAND$ FREEFILE MKL$ CVL MKSMBF$ MKDMBF$ CVSMBF CVDMBF ANY ';
 MsgPress:String[40]='Appuyez sur une touche pour continuer';

Type
 TCtl=Record
  Kind:Byte;                           { 1 champ, 2 liste, 3 bouton }
  R,C,W,H:Integer;                     { position dans l'ecran }
  S:String;                            { champ : texte ; bouton : libelle }
  P,Top:Integer;                       { champ : curseur ; liste : choix, 1re ligne }
 End;

Var
 BCh,BAt,FCh,FAt:Array[0..49,0..79]of Byte;
 BwMode,NoHi,UpperKw:Boolean; { BwMode (/B) : le nom Mono est la constante 7 de Crt }
 SynHi:Boolean;                        { coloration syntaxique de l'editeur }
 SynAt:Array[1..255]of Byte;           { couleur de chaque caractere de la ligne }
 AtMenu,AtMenuHi,AtMenuSel,AtMenuSelHi,AtEd,AtEdSel,AtEdCur,AtEdBp,AtBorder,
 AtTitle,AtStatus,AtStatusR,AtDlg,AtDlgHi,AtField,AtBtnF,AtListSel,AtScroll:Byte;
 EdL:Array[1..MaxLine]of StrPointer;   { texte du programme dans l'editeur }
 EdN,EdR,EdC,EdTop,EdLeft,EdSR,EdSC,EdMod:Integer;
 EdIns,EdDirty,EdSel,BuildDirty:Boolean;
 EdRows,EdTopRow,ImmRow:Integer;
 ClipL:Array[1..MaxClip]of StrPointer; { presse-papiers interne }
 ClipN:Integer;
 ImmL:Array[1..10]of String[80];       { fenetre Immediate }
 ImmN,ImmR,ImmC,ImmTop:Integer;
 FocusImm:Boolean;
 FindS,ChangeS:String;
 RunState:Integer;                     { 0 : pas de programme suspendu ; 1 : suspendu }
 BErrLine,BErrCode:Integer;
 MnX:Array[1..NMenu]of Integer;
 HelpL:Array[1..MaxHelpL]of StrPointer;
 HelpN,HelpKind:Integer;
 StatusTxt:String;
 Ctl:Array[1..8]of TCtl;               { boites de dialogue }
 NCtl,DFocus,DLink:Integer;
 DSel:Boolean; { texte initial du champ remplace a la premiere frappe }
 DLR,DLC:Array[1..12]of Integer;
 DLS:Array[1..12]of String[78];
 NDL:Integer;
 DItem:Array[1..MaxDItem]of String[60];
 DIdx:Array[1..MaxDItem]of Integer;
 NDItem:Integer;
 DR1,DC1,DR2,DC2:Integer;
 DTitle:String[60];
 FdDir,FdMask:String;

 { --- couleurs de l'EDI --- }
Procedure SetScheme;Begin
 If Not(BwMode)Then Begin
  AtMenu:=$70;AtMenuHi:=$7F;AtMenuSel:=$07;AtMenuSelHi:=$0F;
  AtEd:=$17;AtEdSel:=$71;AtEdCur:=$3F;AtEdBp:=$4F;AtBorder:=$17;AtTitle:=$71;
  AtStatus:=$3F;AtStatusR:=$30;AtDlg:=$70;AtDlgHi:=$7F;AtField:=$1F;AtBtnF:=$7F;
  AtListSel:=$1F;AtScroll:=$70;
 End
  Else
 Begin
  AtMenu:=$70;AtMenuHi:=$7F;AtMenuSel:=$07;AtMenuSelHi:=$0F;
  AtEd:=$07;AtEdSel:=$70;AtEdCur:=$70;AtEdBp:=$0F;AtBorder:=$07;AtTitle:=$70;
  AtStatus:=$70;AtStatusR:=$70;AtDlg:=$70;AtDlgHi:=$7F;AtField:=$07;AtBtnF:=$7F;
  AtListSel:=$07;AtScroll:=$70;
 End;
 If(NoHi)Then Begin
   { /NOHI : 8 couleurs, sans intensite ; les lettres des menus en rouge }
  AtMenuHi:=$74;AtMenuSelHi:=$04;AtDlgHi:=$74;AtBtnF:=$74;
  If Not(BwMode)Then Begin
   AtStatus:=$30;AtEdCur:=$30;AtEdBp:=$47;AtField:=$17;AtListSel:=$17;
  End;
 End;
End;

 { --- tampon de l'ecran de l'EDI --- }
Procedure BPut(R,C:Integer;Ch:Char;A:Byte);Begin
 If(R<0)or(R>=IdeRows)or(C<0)or(C>79)Then Exit;
 If(NoHi)Then A:=A And $77;
 BCh[R,C]:=Ord(Ch);
 BAt[R,C]:=A;
End;

Procedure BStr(R,C:Integer;Const S:String;A:Byte);
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do BPut(R,C+I-1,S[I],A);
End;

Procedure BFill(R,C1,C2:Integer;Ch:Char;A:Byte);
Var
 I:Integer;
Begin
 For I:=C1 to C2 do BPut(R,I,Ch,A);
End;

 { longueur visible d'un libelle (sans les ~) }
Function VisLen(Const S:String):Integer;
Var
 I,N:Integer;
Begin
 N:=0;
 For I:=1 to Length(S)do If S[I]<>'~'Then Inc(N);
 VisLen:=N;
End;

 { libelle avec mnemonique : la lettre apres ~ en couleur AHi }
Procedure BHi(R,C:Integer;Const S:String;A,AHi:Byte);
Var
 I:Integer;
 Hi:Boolean;
Begin
 Hi:=False;
 For I:=1 to Length(S)do Begin
  If S[I]='~'Then Hi:=True
   Else
  Begin
   If(Hi)Then BPut(R,C,S[I],AHi)
         Else BPut(R,C,S[I],A);
   Hi:=False;
   Inc(C);
  End;
 End;
End;

 { lettre mnemonique d'un libelle (majuscule ; E pour E accent aigu) }
Function MnLetter(Const S:String):Char;
Var
 I:Integer;
 C:Char;
Begin
 MnLetter:=#0;
 I:=Pos('~',S);
 If(I=0)or(I=Length(S))Then Exit;
 C:=UpCase(S[I+1]);
 If(C=#130)or(C=#144)Then C:='E';
 If(C=#133)Then C:='A';
 MnLetter:=C;
End;

 { boite : cadre simple, titre centre, ombre a droite et en bas }
Procedure BBox(R1,C1,R2,C2:Integer;A:Byte;Const Title:String);
Var
 R,C:Integer;
 T:String;
Begin
 For R:=R1 to R2 do BFill(R,C1,C2,' ',A);
 BPut(R1,C1,#218,A);BFill(R1,C1+1,C2-1,#196,A);BPut(R1,C2,#191,A);
 BPut(R2,C1,#192,A);BFill(R2,C1+1,C2-1,#196,A);BPut(R2,C2,#217,A);
 For R:=R1+1 to R2-1 do Begin
  BPut(R,C1,#179,A);
  BPut(R,C2,#179,A);
 End;
 If Title<>''Then Begin
  T:=' '+Title+' ';
  BStr(R1,C1+(C2-C1+1-Length(T))Div 2,T,A);
 End;
 For R:=R1+1 to R2+1 do
  For C:=C2+1 to C2+2 do If(R<IdeRows)and(C<80)Then BAt[R,C]:=$08;
 If R2+1<IdeRows Then
  For C:=C1+2 to C2+2 do If C<80 Then BAt[R2+1,C]:=$08;
End;

 { cellule (R, C) de l'EDI dessinee dans IFb }
Procedure IGlyph(R,C:LongInt);
Var
 Y,I,B,A,Row,Fg,Bg,Ch:LongInt;
Begin
 Ch:=FCh[R,C];
 Fg:=FAt[R,C]And 15;
 Bg:=(FAt[R,C]Shr 4)And 7;
 For Y:=0 to ICH-1 do Begin
  If FontH>0 Then Begin
   Row:=Y*FontH Div ICH;
   B:=Font[Ch*FontH+Row];
  End
   Else
  If(Ch>32)and(Y>=ICH Div 4)and(Y<ICH*3 Div 4)Then B:=$7E
                                             Else B:=0;
  A:=(IdeH-1-(R*ICH+Y))*FbW+C*8;
  For I:=0 to 7 do
   If(B And($80 Shr I))<>0 Then IFb[A+I]:=Fg
                           Else IFb[A+I]:=Bg;
 End;
End;

 { seules les cellules changees sont redessinees }
Procedure Present;
Var
 R,C,R1,R2,C1,C2:LongInt;
Begin
 R1:=99;R2:=-1;C1:=99;C2:=-1;
 For R:=0 to IdeRows-1 do
  For C:=0 to 79 do
   If(BCh[R,C]<>FCh[R,C])or(BAt[R,C]<>FAt[R,C])Then Begin
    FCh[R,C]:=BCh[R,C];
    FAt[R,C]:=BAt[R,C];
    If Not(FsOn)Then IGlyph(R,C);
    If R<R1 Then R1:=R;
    If R>R2 Then R2:=R;
    If C<C1 Then C1:=C;
    If C>C2 Then C2:=C;
   End;
 If R2>=0 Then ITouch(C1*8,R1*ICH,C2*8+7,R2*ICH+ICH-1);
 FlushScreen;
End;

 { plein ecran : rangees de l'EDI changees vers le mode texte, curseur
   materiel (souligne en insertion, demi-bloc en refrappe) }
Procedure FsIdeFlush;
Var R,C:LongInt;Same:Boolean;Cells:Array[0..159]of Byte;
Begin
 For R:=0 to IdeRows-1 do Begin
  Same:=True;
  For C:=0 to 79 do
   If(FCh[R,C]<>FsICh[R,C])or(FAt[R,C]<>FsIAt[R,C])Then Same:=False;
  If Not(Same)Then Begin
   For C:=0 to 79 do Begin
    Cells[C*2]:=FCh[R,C];
    Cells[C*2+1]:=FAt[R,C];
   End;
   Dummy:=VioWrtCellStr(LongInt(@Cells),160,R,0,0);
   Move(FCh[R],FsICh[R],80);
   Move(FAt[R],FsIAt[R],80);
  End;
 End;
 If(ICurVis)and(ICurR>=0)and(ICurR<IdeRows)Then Begin
  If(ICurBlk)Then FsCurShape(2)
             Else FsCurShape(1);
  FsCurAt(ICurR,ICurC);
 End
  Else
 FsCurShape(0);
 If FsMou<>0 Then Dummy:=MouDrawPtr(FsMou);
End;

 { touche de l'EDI : code entier (voir KeyCode) ; curseur clignotant }
Function IdeGetKey:LongInt;
Var
 K,T0,T:LongInt;
Begin
 CurOn:=0;
 T0:=MsNow-1000;
 While KeyH=KeyT do Begin
  T:=MsNow;
  If(T-T0>=300)or(T<T0)Then Begin
   ToggleCursor;
   T0:=T;
  End;
  FlushScreen;
  PumpMessages;
  If KeyH=KeyT Then Dummy:=DosSleep(20);
 End;
 If CurOn<>0 Then ToggleCursor;
 K:=KeyQ[KeyH];
 KeyH:=(KeyH+1)And 255;
 PendScan:=-1;
 IdeGetKey:=K;
End;

 { lettre d'une touche Alt + lettre (code de balayage) }
Function ScanLetter(Sc:LongInt):Char;
Const
 R1:String[10]='QWERTYUIOP';
 R2:String[9]='ASDFGHJKL';
 R3:String[7]='ZXCVBNM';
Begin
 ScanLetter:=#0;
 If(Sc>=16)and(Sc<=25)Then ScanLetter:=R1[Sc-15];
 If(Sc>=30)and(Sc<=38)Then ScanLetter:=R2[Sc-29];
 If(Sc>=44)and(Sc<=50)Then ScanLetter:=R3[Sc-43];
End;

 { --- texte de l'editeur --- }
Function GetL(I:Integer):String;Begin
 If(I<1)or(I>EdN)or(EdL[I]=NIL)Then GetL:=''
                                Else GetL:=EdL[I]^;
End;

Procedure SetL(I:Integer;Const S:String);Begin
 SetStrP(@EdL[I],S);
End;

Function ClipS(I:Integer):String;Begin
 If ClipL[I]=NIL Then ClipS:=''
                 Else ClipS:=ClipL[I]^;
End;

Procedure ClearClip;Begin
 While ClipN>0 do Begin
  SetStrP(@ClipL[ClipN],'');
  Dec(ClipN);
 End;
End;

Procedure Touched;Begin
 EdDirty:=True;
 BuildDirty:=True;
 RunState:=0;
End;

Procedure Beep;Begin
 Dummy:=DosBeep(800,60);
End;

 { nouvelle ligne I (les points d'arret suivent leurs lignes) }
Function InsLine(I:Integer;Const S:String):Boolean;
Var
 J:Integer;
Begin
 InsLine:=False;
 If EdN>=MaxLine Then Begin
  Beep;
  Exit;
 End;
 For J:=EdN downto I do Begin
  EdL[J+1]:=EdL[J];
  Bp[J+1]:=Bp[J];
 End;
 EdL[I]:=NIL;
 Bp[I]:=False;
 Inc(EdN);
 SetL(I,S);
 InsLine:=True;
End;

Procedure DelLine(I:Integer);
Var
 J:Integer;
Begin
 If EdN<=1 Then Begin
  SetL(1,'');
  Bp[1]:=False;
  Exit;
 End;
 SetL(I,'');
 For J:=I to EdN-1 do Begin
  EdL[J]:=EdL[J+1];
  Bp[J]:=Bp[J+1];
 End;
 EdL[EdN]:=NIL;
 Bp[EdN]:=False;
 Dec(EdN);
End;

Procedure ClearEditor;
Var
 I:Integer;
Begin
 For I:=1 to EdN do SetL(I,'');
 EdN:=1;
 EdR:=1;EdC:=1;EdTop:=1;EdLeft:=1;
 EdSel:=False;EdMod:=0;
 FillChar(Bp,SizeOf(Bp),0);
 EdDirty:=False;
 BuildDirty:=True;
 RunState:=0;
End;

 { mot reserve (GW-BASIC ou QBasic) ? }
Function IsKeyWord(Const U:String):Boolean;
Var
 K:Integer;
Begin
 IsKeyWord:=True;
 For K:=1 to NK do If KW[K]=U Then Exit;
 If Pos(' '+U+' ',QbList)>0 Then Exit;
 IsKeyWord:=False;
End;

 { mots-clefs en majuscules (hors chaines et commentaires) }
Function Pretty(Const S:String):String;
Var
 R,W,U:String;
 I,J:Integer;
 C:Char;
Begin
 R:='';
 I:=1;
 While I<=Length(S)do Begin
  C:=S[I];
  If C='"'Then Begin
   J:=I+1;
   While(J<=Length(S))and(S[J]<>'"')do Inc(J);
   R:=R+Copy(S,I,J-I+1);
   I:=J+1;
   Continue;
  End;
  If C=''''Then Begin
   R:=R+Copy(S,I,255);
   Break;
  End;
  If UpCase(C)in['A'..'Z']Then Begin
   J:=I;
   While(J<=Length(S))and(UpCase(S[J])in['A'..'Z','0'..'9','.'])do Inc(J);
   If(J<=Length(S))and(S[J]in['$','%','!','#','&'])Then Inc(J);
   W:=Copy(S,I,J-I);
   U:=StrToUpper(W);
   If IsKeyWord(U)Then W:=U Else
   If(J<=Length(S))and(S[J]='(')and IsKeyWord(U+'(')Then W:=U;
   R:=R+W;
   I:=J;
   If(U='REM')or(U='DATA')Then Begin
    R:=R+Copy(S,I,255);
    Break;
   End;
   Continue;
  End;
  If C in['0'..'9']Then Begin
   J:=I;
   While(J<=Length(S))and(S[J]in['0'..'9','.'])do Inc(J);
   R:=R+Copy(S,I,J-I);
   I:=J;
   Continue;
  End;
  R:=R+C;
  Inc(I);
 End;
 Pretty:=R;
End;

 { la ligne modifiee est validee : mots-clefs en majuscules }
Procedure CommitMod;
Var
 S:String;
Begin
 If(EdMod>0)and(EdMod<=EdN)Then Begin
  S:=RTrim(GetL(EdMod));
  If(UpperKw)Then S:=Pretty(S);
  If S<>GetL(EdMod)Then SetL(EdMod,S);
 End;
 EdMod:=0;
End;

 { position du curseur visible ; bornes de la fenetre }
Procedure EdFix;Begin
 If EdN<1 Then EdN:=1;
 If EdR<1 Then EdR:=1;
 If EdR>EdN Then EdR:=EdN;
 If EdC<1 Then EdC:=1;
 If EdC>255 Then EdC:=255;
 If EdR<EdTop Then EdTop:=EdR;
 If EdR>=EdTop+EdRows Then EdTop:=EdR-EdRows+1;
 If EdTop<1 Then EdTop:=1;
 If EdC<EdLeft Then EdLeft:=EdC;
 If EdC>EdLeft+77 Then EdLeft:=EdC-77;
 If EdLeft<1 Then EdLeft:=1;
End;

 { selection normalisee : de (R1, C1) inclus a (R2, C2) exclu }
Procedure SelBounds(Var R1,C1,R2,C2:Integer);Begin
 If(EdSR<EdR)or((EdSR=EdR)and(EdSC<=EdC))Then Begin
  R1:=EdSR;C1:=EdSC;R2:=EdR;C2:=EdC;
 End
  Else
 Begin
  R1:=EdR;C1:=EdC;R2:=EdSR;C2:=EdSC;
 End;
End;

Function InSel(L,X:Integer):Boolean;
Var
 R1,C1,R2,C2:Integer;
Begin
 SelBounds(R1,C1,R2,C2);
 InSel:=False;
 If(L<R1)or(L>R2)Then Exit;
 If(L=R1)and(X<C1)Then Exit;
 If(L=R2)and(X>=C2)Then Exit;
 InSel:=True;
End;

Function DispName:String;
Var
 I:Integer;
Begin
 If FileName=''Then DispName:='Sans titre'
  Else
 Begin
  I:=Length(FileName);
  While(I>0)and Not(FileName[I]in['\','/',':'])do Dec(I);
  DispName:=StrToUpper(Copy(FileName,I+1,255));
 End;
End;

Procedure IdeTitle;Begin
 If(EditorOnly)Then Begin
  If FileName=''Then SetTitle('Editeur OS2-Zero')
                Else SetTitle('Editeur OS2-Zero - '+DispName);
 End
  Else
 Begin
  If FileName=''Then SetTitle('Zero QBasic')
                Else SetTitle('Zero QBasic - '+DispName);
 End;
End;

Function MnVisible(M:Integer):Boolean;Begin
 MnVisible:=Not((EditorOnly)and((M=5)or(M=6)));
End;

Function ItemChecked(I:Integer):Boolean;Begin
 Case MnCmd[I]of
  cmTrace:ItemChecked:=Tron;
  cmMono:ItemChecked:=BwMode;
  cmUpper:ItemChecked:=UpperKw;
  cmSyntax:ItemChecked:=SynHi;
  Else ItemChecked:=False;
 End;
End;

Function Pad0(N,W:LongInt):String;
Var
 S:String;
Begin
 S:=IntToStr(N);
 While Length(S)<W do S:='0'+S;
 Pad0:=S;
End;

 { --- dessin de l'EDI --- }
 { --- coloration syntaxique (amelioration de Zero QBasic : le QBasic
   d'origine n'en a pas) ---
   SynColor remplit SynAt[1..Length(S)] pour une ligne du programme, sur
   le fond bleu de l'editeur : mots-clefs en blanc brillant, chaines en
   jaune, nombres en magenta clair, commentaires (' et REM) en vert clair,
   etiquettes et numeros de ligne en debut de ligne en cyan clair, le
   reste (variables, operateurs) en gris. Une ligne de QBasic ne continue
   jamais sur la suivante (chaines et commentaires finissent avec la
   ligne) : chaque ligne se colore seule. Apres DATA, les valeurs prennent
   la couleur des chaines. En noir et blanc (/B), ou quand l'option est
   decochee, la ligne garde la couleur unie de l'editeur ; la ligne d'un
   point d'arret ou de la prochaine instruction aussi. }
Const
 SynKw=$1F;SynStr=$1E;SynNum=$1D;SynRem=$1A;SynLbl=$1B;SynTxt=$17;

Procedure SynColor(Const S:String);
Var
 I,J,K,N:Integer;
 C:Char;
 U:String;
Begin
 N:=Length(S);
 For I:=1 to N do SynAt[I]:=SynTxt;
 I:=1;
 While(I<=N)and(S[I]=' ')do Inc(I);
  { numero de ligne ou etiquette (NOM:) en tete de ligne }
 If(I<=N)and(S[I]in['0'..'9'])Then Begin
  While(I<=N)and(S[I]in['0'..'9'])do Begin SynAt[I]:=SynLbl;Inc(I);End;
 End
  Else
 If(I<=N)and(UpCase(S[I])in['A'..'Z'])Then Begin
  J:=I;
  While(J<=N)and(UpCase(S[J])in['A'..'Z','0'..'9','.','_'])do Inc(J);
  If(J<=N)and(S[J]=':')and Not IsKeyWord(StrToUpper(Copy(S,I,J-I)))Then Begin
   For K:=I to J do SynAt[K]:=SynLbl;
   I:=J+1;
  End;
 End;
 While I<=N do Begin
  C:=S[I];
  If C='"'Then Begin
   J:=I+1;
   While(J<=N)and(S[J]<>'"')do Inc(J);
   If J>N Then J:=N;
   For K:=I to J do SynAt[K]:=SynStr;
   I:=J+1;
   Continue;
  End;
  If C=''''Then Begin
   For K:=I to N do SynAt[K]:=SynRem;
   Exit;
  End;
  If UpCase(C)in['A'..'Z']Then Begin
   J:=I;
   While(J<=N)and(UpCase(S[J])in['A'..'Z','0'..'9','.','_'])do Inc(J);
   If(J<=N)and(S[J]in['$','%','!','#','&'])Then Inc(J);
   U:=StrToUpper(Copy(S,I,J-I));
   If(U='REM')Then Begin
    For K:=I to N do SynAt[K]:=SynRem;
    Exit;
   End;
   If IsKeyWord(U)or((J<=N)and(S[J]='(')and IsKeyWord(U+'('))Then
    For K:=I to J-1 do SynAt[K]:=SynKw;
   I:=J;
   If(U='DATA')Then Begin
    For K:=I to N do If S[K]<>','Then SynAt[K]:=SynStr;
    Exit;
   End;
   Continue;
  End;
  If(C in['0'..'9'])or((C='.')and(I<N)and(S[I+1]in['0'..'9']))Then Begin
   J:=I;
   While(J<=N)and(S[J]in['0'..'9','.'])do Inc(J);
   If(J<N)and(UpCase(S[J])in['E','D'])and(S[J+1]in['0'..'9','+','-'])Then Begin
    Inc(J);
    If S[J]in['+','-']Then Inc(J);
    While(J<=N)and(S[J]in['0'..'9'])do Inc(J);
   End;
   If(J<=N)and(S[J]in['!','#','%','&'])Then Inc(J);
   For K:=I to J-1 do SynAt[K]:=SynNum;
   I:=J;
   Continue;
  End;
  If(C='&')and(I<N)and(UpCase(S[I+1])in['H','O'])Then Begin
   J:=I+2;
   While(J<=N)and(UpCase(S[J])in['0'..'9','A'..'F'])do Inc(J);
   If(J<=N)and(S[J]='&')Then Inc(J);
   For K:=I to J-1 do SynAt[K]:=SynNum;
   I:=J;
   Continue;
  End;
  Inc(I);
 End;
End;

Procedure DrawMenuBar(Sel:Integer);
Var
 M,X:Integer;
Begin
 BFill(0,0,79,' ',AtMenu);
 X:=1;
 For M:=1 to NMenu do If MnVisible(M)Then Begin
  If M=NMenu Then X:=80-VisLen(MnTitle[M])-3;
  MnX[M]:=X;
  If M=Sel Then BHi(0,X,' '+MnTitle[M]+' ',AtMenuSel,AtMenuSelHi)
           Else BHi(0,X,' '+MnTitle[M]+' ',AtMenu,AtMenuHi);
  X:=X+VisLen(MnTitle[M])+2;
 End;
End;

Procedure DrawIde;
Var
 R,C,L,X,Th,N:Integer;
 Base:Byte;
 Syn:Boolean;
 S,T:String;
 Ch:Char;
Begin
 EdFix;
 DrawMenuBar(0);
  { fenetre d'edition }
 BPut(1,0,#218,AtBorder);BFill(1,1,78,#196,AtBorder);BPut(1,79,#191,AtBorder);
 T:=' '+DispName+' ';
 If(FocusImm)Then BStr(1,(80-Length(T))Div 2,T,AtBorder)
             Else BStr(1,(80-Length(T))Div 2,T,AtTitle);
 If EdN>1 Then Th:=EdTopRow+1+LongInt(EdR-1)*(EdRows-3)Div(EdN-1)
          Else Th:=EdTopRow+1;
 For R:=0 to EdRows-1 do Begin
  BPut(EdTopRow+R,0,#179,AtBorder);
  L:=EdTop+R;
  If L<=EdN Then S:=GetL(L)
            Else S:='';
  Base:=AtEd;
  Syn:=SynHi and Not(BwMode);
  If L<=EdN Then Begin
   If Bp[L]Then Begin Base:=AtEdBp;Syn:=False;End;
   If(RunState=1)and(L=ContPtr)Then Begin Base:=AtEdCur;Syn:=False;End;
  End;
  If(Syn)Then SynColor(S);
  For C:=1 to 78 do Begin
   X:=EdLeft+C-1;
   If X<=Length(S)Then Ch:=S[X]
                  Else Ch:=' ';
   If(EdSel)and(L<=EdN)and InSel(L,X)Then BPut(EdTopRow+R,C,Ch,AtEdSel) Else
   If(Syn)and(X<=Length(S))Then BPut(EdTopRow+R,C,Ch,SynAt[X])
                          Else BPut(EdTopRow+R,C,Ch,Base);
  End;
  If R=0 Then BPut(EdTopRow,79,#24,AtScroll) Else
  If R=EdRows-1 Then BPut(EdTopRow+R,79,#25,AtScroll) Else
  If EdTopRow+R=Th Then BPut(EdTopRow+R,79,#219,AtScroll)
                   Else BPut(EdTopRow+R,79,#176,AtScroll);
 End;
 If(EditorOnly)Then Begin
  R:=EdTopRow+EdRows;
  BPut(R,0,#192,AtBorder);BFill(R,1,78,#196,AtBorder);BPut(R,79,#217,AtBorder);
 End
  Else
 Begin
   { fenetre Immediate }
  R:=ImmRow-1;
  BPut(R,0,#195,AtBorder);BFill(R,1,78,#196,AtBorder);BPut(R,79,#180,AtBorder);
  T:=' Imm'#130'diate ';
  If(FocusImm)Then BStr(R,(80-Length(T))Div 2,T,AtTitle)
              Else BStr(R,(80-Length(T))Div 2,T,AtBorder);
  For R:=0 to 1 do Begin
   BPut(ImmRow+R,0,#179,AtBorder);
   BPut(ImmRow+R,79,#179,AtBorder);
   If ImmTop+R<=ImmN Then S:=ImmL[ImmTop+R]
                     Else S:='';
   BFill(ImmRow+R,1,78,' ',AtEd);
   BStr(ImmRow+R,1,Copy(S,1,78),AtEd);
  End;
 End;
  { ligne d'etat }
 R:=IdeRows-1;
 BFill(R,0,79,' ',AtStatus);
 If StatusTxt<>''Then BStr(R,1,StatusTxt,AtStatus) Else
 If(EditorOnly)Then BStr(R,1,'<F1=Aide> <F2=SUBs> <F3=Suivant> <Alt=Menus>',AtStatus)
  Else
 BStr(R,1,'<F1=Aide> <F4=Sortie> <F5=Continuer> <Maj+F5=D'#130'marrer>',AtStatus);
 If StatusTxt=''Then Begin
  If(FocusImm)Then T:=Pad0(1,5)+':'+Pad0(ImmC,3)
              Else T:=Pad0(EdR,5)+':'+Pad0(EdC,3);
  If(EdIns)Then T:=' '+T+' '
           Else T:='R'+T+' ';
  BStr(R,79-Length(T),T,AtStatusR);
 End;
  { curseur }
 ICurVis:=True;
 ICurBlk:=Not(EdIns);
 If(FocusImm)Then Begin
  ICurR:=ImmRow+ImmR-ImmTop;
  ICurC:=ImmC;
  If ICurC>78 Then ICurC:=78;
 End
  Else
 Begin
  ICurR:=EdTopRow+EdR-EdTop;
  ICurC:=1+EdC-EdLeft;
 End;
End;

 { menu deroulant M ; Item = article en surbrillance (indice global) }
Function DropWidth(M:Integer):Integer;
Var
 I,K,WA,WB:Integer;
 T:String;
Begin
 WA:=0;WB:=0;
 For I:=MnFirst[M]to MnFirst[M]+MnCount[M]-1 do Begin
  T:=MnText[I];
  K:=Pos(#9,T);
  If K>0 Then Begin
   If VisLen(Copy(T,1,K-1))>WA Then WA:=VisLen(Copy(T,1,K-1));
   If Length(T)-K>WB Then WB:=Length(T)-K;
  End
   Else
  If VisLen(T)>WA Then WA:=VisLen(T);
 End;
 If WB>0 Then DropWidth:=WA+WB+4
         Else DropWidth:=WA+2;
End;

Function DropX(M:Integer):Integer;
Var
 X:Integer;
Begin
 X:=MnX[M];
 If X+DropWidth(M)+3>77 Then X:=77-DropWidth(M)-3;
 DropX:=X;
End;

Procedure DrawDrop(M,Item:Integer);
Var
 I,K,R,C1,C2:Integer;
 A,AH:Byte;
 T,B:String;
Begin
 C1:=DropX(M);
 C2:=C1+DropWidth(M)+3;
 BBox(1,C1,2+MnCount[M],C2,AtMenu,'');
 For I:=MnFirst[M]to MnFirst[M]+MnCount[M]-1 do Begin
  R:=2+I-MnFirst[M];
  T:=MnText[I];
  If T='-'Then Begin
   BPut(R,C1,#195,AtMenu);
   BFill(R,C1+1,C2-1,#196,AtMenu);
   BPut(R,C2,#180,AtMenu);
   Continue;
  End;
  If I=Item Then Begin
   A:=AtMenuSel;
   AH:=AtMenuSelHi;
  End
   Else
  Begin
   A:=AtMenu;
   AH:=AtMenuHi;
  End;
  BFill(R,C1+1,C2-1,' ',A);
  If ItemChecked(I)Then BPut(R,C1+1,#7,A);
  K:=Pos(#9,T);
  B:='';
  If K>0 Then Begin
   B:=Copy(T,K+1,255);
   T:=Copy(T,1,K-1);
  End;
  BHi(R,C1+2,T,A,AH);
  If B<>''Then BStr(R,C2-1-Length(B),B,A);
 End;
End;

 { --- boites de dialogue en texte --- }
 { Une boite est faite de libelles (DLR, DLC, DLS) et de controles      }
 { (Ctl) : champs, une liste et des boutons. DlgRun rend le numero du  }
 { bouton choisi, 0 pour Echap, -1 pour Entree dans la liste et -2 pour }
 { Entree dans un champ ; la boite garde son etat entre deux appels.   }

Procedure DlgBegin(R1,C1,R2,C2:Integer;Const Title:String);Begin
 DR1:=R1;DC1:=C1;DR2:=R2;DC2:=C2;
 DTitle:=Title;
 NCtl:=0;NDL:=0;DLink:=0;DFocus:=1;
 DSel:=True;
End;

Procedure AddLbl(R,C:Integer;Const S:String);Begin
 If NDL>=12 Then Exit;
 Inc(NDL);
 DLR[NDL]:=DR1+R;DLC[NDL]:=DC1+C;DLS[NDL]:=S;
End;

Procedure AddCtl(K,R,C,W,H:Integer;Const S:String);Begin
 If NCtl>=8 Then Exit;
 Inc(NCtl);
 Ctl[NCtl].Kind:=K;
 Ctl[NCtl].R:=DR1+R;Ctl[NCtl].C:=DC1+C;
 Ctl[NCtl].W:=W;Ctl[NCtl].H:=H;
 Ctl[NCtl].S:=S;
 Ctl[NCtl].P:=1;Ctl[NCtl].Top:=1;
 If K=1 Then Ctl[NCtl].P:=Length(S)+1;
End;

Procedure DlgDraw;
Var
 I,K,Off,Idx:Integer;
 A:Byte;
 T:String;
Begin
 DrawIde;
 BBox(DR1,DC1,DR2,DC2,AtDlg,DTitle);
 For I:=1 to NDL do BStr(DLR[I],DLC[I],DLS[I],AtDlg);
 ICurVis:=False;
 ICurBlk:=False;
 For I:=1 to NCtl do With Ctl[I]do Case Kind of
  1:Begin
   Off:=0;
   If P>W Then Off:=P-W;
   BFill(R,C,C+W-1,' ',AtField);
   BStr(R,C,Copy(S,Off+1,W),AtField);
   If I=DFocus Then Begin
    ICurVis:=True;
    ICurR:=R;
    ICurC:=C+P-1-Off;
   End;
  End;
  2:Begin
   BPut(R-1,C-1,#218,AtDlg);BFill(R-1,C,C+W-1,#196,AtDlg);BPut(R-1,C+W,#191,AtDlg);
   BPut(R+H,C-1,#192,AtDlg);BFill(R+H,C,C+W-1,#196,AtDlg);BPut(R+H,C+W,#217,AtDlg);
   For K:=0 to H-1 do Begin
    BPut(R+K,C-1,#179,AtDlg);
    BPut(R+K,C+W,#179,AtDlg);
    Idx:=Top+K;
    A:=AtDlg;
    T:='';
    If Idx<=NDItem Then Begin
     T:=DItem[Idx];
     If Idx=P Then Begin
      If I=DFocus Then A:=AtListSel
                  Else A:=AtMenuSel;
     End;
    End;
    BFill(R+K,C,C+W-1,' ',A);
    BStr(R+K,C+1,Copy(T,1,W-1),A);
    If(I=DFocus)and(Idx=P)Then Begin
     ICurVis:=True;
     ICurR:=R+K;
     ICurC:=C;
    End;
   End;
  End;
  3:Begin
   BStr(R,C,'< '+S+' >',AtDlg);
   If I=DFocus Then Begin
    BPut(R,C,'<',AtBtnF);
    BPut(R,C+Length(S)+3,'>',AtBtnF);
    ICurVis:=True;
    ICurR:=R;
    ICurC:=C+2;
   End;
  End;
 End;
End;

 { liste : choix N visible }
Procedure ListSet(I,N:Integer);Begin
 With Ctl[I]do Begin
  If N>NDItem Then N:=NDItem;
  If N<1 Then N:=1;
  P:=N;
  If P<Top Then Top:=P;
  If P>=Top+H Then Top:=P-H+1;
  If Top<1 Then Top:=1;
 End;
 If(DLink>0)and(NDItem>0)Then Begin
  Ctl[DLink].S:=DItem[Ctl[I].P];
  Ctl[DLink].P:=Length(Ctl[DLink].S)+1;
 End;
End;

Function DlgRun:Integer;
Var
 K,I,R,C,J:LongInt;
 Ch:Char;
Begin
 DlgRun:=0;
 Repeat
  DlgDraw;
  Present;
  K:=IdeGetKey;
  If K=KbWake Then Exit;
  If K=27 Then Exit;
  If Not((K>=32)and(K<=255)and(Ctl[DFocus].Kind=1))Then DSel:=False;
  If K=9 Then Begin
   DFocus:=DFocus Mod NCtl+1;
   Continue;
  End;
  If K=KbShTab Then Begin
   Dec(DFocus);
   If DFocus<1 Then DFocus:=NCtl;
   Continue;
  End;
  If K>=KbMouse Then Begin
   R:=(K-KbMouse)Shr 8;
   C:=(K-KbMouse)And 255;
   For I:=1 to NCtl do With Ctl[I]do Begin
    If(Kind=3)and(R=Ctl[I].R)and(C>=Ctl[I].C)and(C<Ctl[I].C+Length(S)+4)Then Begin
     DlgRun:=I;
     Exit;
    End;
    If(Kind=1)and(R=Ctl[I].R)and(C>=Ctl[I].C)and(C<Ctl[I].C+W)Then DFocus:=I;
    If(Kind=2)and(R>=Ctl[I].R)and(R<Ctl[I].R+H)and(C>=Ctl[I].C)and(C<Ctl[I].C+W)Then Begin
     If(DFocus=I)and(Top+R-Ctl[I].R=P)Then Begin
      DlgRun:=-1;
      Exit;
     End;
     DFocus:=I;
     ListSet(I,Top+R-Ctl[I].R);
    End;
   End;
   Continue;
  End;
  With Ctl[DFocus]do Case Kind of
   1:Begin
    If K=13 Then Begin
     DlgRun:=-2;
     Exit;
    End;
    Case K of
     KbLeft:If P>1 Then Dec(P);
     KbRight:If P<=Length(S)Then Inc(P);
     KbHome:P:=1;
     KbEnd:P:=Length(S)+1;
     KbDel:Delete(S,P,1);
     8:If P>1 Then Begin
      Delete(S,P-1,1);
      Dec(P);
     End;
     KbUp,KbDown:If NCtl>1 Then Begin
      If K=KbUp Then Begin
       Dec(DFocus);
       If DFocus<1 Then DFocus:=NCtl;
      End
       Else
      DFocus:=DFocus Mod NCtl+1;
     End;
     32..255:If Length(S)<250 Then Begin
      If(DSel)Then Begin
       S:='';
       P:=1;
      End;
      Insert(Chr(K),S,P);
      Inc(P);
      DSel:=False;
     End;
    End;
   End;
   2:Begin
    If K=13 Then Begin
     DlgRun:=-1;
     Exit;
    End;
    J:=DFocus;
    Case K of
     KbUp:ListSet(J,P-1);
     KbDown:ListSet(J,P+1);
     KbPgUp:ListSet(J,P-H+1);
     KbPgDn:ListSet(J,P+H-1);
     KbHome:ListSet(J,1);
     KbEnd:ListSet(J,NDItem);
     33..255:Begin
      Ch:=UpCase(Chr(K));
      I:=P;
      Repeat
       I:=I Mod NDItem+1;
       If(DItem[I]<>'')and((UpCase(DItem[I][1])=Ch)or
         ((DItem[I][1]='[')and(Length(DItem[I])>1)and(UpCase(DItem[I][2])=Ch)))Then Begin
        ListSet(J,I);
        Break;
       End;
      Until I=P;
     End;
    End;
   End;
   3:Begin
    If(K=13)or(K=32)Then Begin
     DlgRun:=DFocus;
     Exit;
    End;
    If(K=KbLeft)or(K=KbUp)Then Begin
     Dec(DFocus);
     If DFocus<1 Then DFocus:=NCtl;
    End
     Else
    If(K=KbRight)or(K=KbDown)Then DFocus:=DFocus Mod NCtl+1
     Else
    If(K>32)and(K<256)Then Begin
      { premiere lettre d'un bouton (boites sans champ) }
     For I:=1 to NCtl do
      If(Ctl[I].Kind=3)and(UpCase(Ctl[I].S[1])=UpCase(Chr(K)))Then Begin
       DlgRun:=I;
       Exit;
      End;
    End;
   End;
  End;
 Until False;
End;

 { boite de message : lignes separees par |, boutons separes par | ;
   rend le numero du bouton (1...) ou 0 (Echap) }
Function MsgBox(Const Title,Txt,Btns:String):Integer;
Var
 L:Array[1..10]of String[76];
 B:Array[1..4]of String[20];
 NL,NB,I,W,BW,H,R1,C1,X:Integer;
 S:String;
Begin
 NL:=0;
 S:=Txt+'|';
 While(S<>'')and(NL<10)do Begin
  Inc(NL);
  L[NL]:=Copy(S,1,Pos('|',S)-1);
  Delete(S,1,Pos('|',S));
 End;
 NB:=0;
 S:=Btns+'|';
 While(S<>'')and(NB<4)do Begin
  Inc(NB);
  B[NB]:=Copy(S,1,Pos('|',S)-1);
  Delete(S,1,Pos('|',S));
 End;
 W:=30;
 For I:=1 to NL do If Length(L[I])+6>W Then W:=Length(L[I])+6;
 BW:=0;
 For I:=1 to NB do BW:=BW+Length(B[I])+6;
 If BW+4>W Then W:=BW+4;
 If W>76 Then W:=76;
 H:=NL+5;
 R1:=(IdeRows-H)Div 2;
 C1:=(80-W)Div 2;
 DlgBegin(R1,C1,R1+H-1,C1+W-1,Title);
 For I:=1 to NL do AddLbl(1+I,3,L[I]);
 X:=(W-BW)Div 2+1;
 For I:=1 to NB do Begin
  AddCtl(3,H-2,X,0,0,B[I]);
  X:=X+Length(B[I])+6;
 End;
 MsgBox:=DlgRun;
 StatusTxt:='';
End;

 { saisie d'une ligne ; True = OK }
Function InputBox(Const Title,Prompt:String;Var S:String;W:Integer):Boolean;
Var
 R,BW,R1,C1,Wd:Integer;
Begin
 InputBox:=False;
 Wd:=Length(Prompt)+W+7;
 If Wd<40 Then Wd:=40;
 If Wd>76 Then Wd:=76;
 R1:=(IdeRows-8)Div 2;
 C1:=(80-Wd)Div 2;
 DlgBegin(R1,C1,R1+7,C1+Wd-1,Title);
 AddLbl(2,2,Prompt);
 AddCtl(1,2,Length(Prompt)+3,Wd-Length(Prompt)-6,1,S);
 BW:=(Wd-22)Div 2;
 AddCtl(3,5,BW,0,0,'OK');
 AddCtl(3,5,BW+8,0,0,'Annuler');
 Repeat
  R:=DlgRun;
 Until R<>-1;
 If(R=-2)or(R=2)Then Begin
  S:=Ctl[1].S;
  InputBox:=True;
 End;
End;

 { --- boite des fichiers (Ouvrir, Enregistrer sous) --- }
Function WildOk(Const M,N:String):Boolean;
Var
 I,J:Integer;
Begin
 WildOk:=False;
 I:=1;J:=1;
 While I<=Length(M)do Begin
  If M[I]='*'Then Begin
   If I=Length(M)Then Begin
    WildOk:=True;
    Exit;
   End;
   While J<=Length(N)do Begin
    If WildOk(Copy(M,I+1,255),Copy(N,J,255))Then Begin
     WildOk:=True;
     Exit;
    End;
    Inc(J);
   End;
   Exit;
  End;
  If J>Length(N)Then Exit;
  If(M[I]<>'?')and(UpCase(M[I])<>UpCase(N[J]))Then Exit;
  Inc(I);Inc(J);
 End;
 WildOk:=J>Length(N);
End;

Procedure FdFill;
Var
 SR:SearchRec;
 N:String;
 Pass:Integer;
Begin
 NDItem:=0;
 If Length(FdDir)>3 Then Begin
  NDItem:=1;
  DItem[1]:='[..]';
 End;
 For Pass:=1 to 2 do Begin
  FindFirst(FdDir+'*.*',AnyFile,SR);
  While(DosError=0)and(NDItem<MaxDItem)do Begin
   N:=SR.Name;
   If(N<>'.')and(N<>'..')Then Begin
    If Pass=1 Then Begin
     If(SR.Attr And Directory)<>0 Then Begin
      Inc(NDItem);
      DItem[NDItem]:='['+StrToUpper(N)+']';
     End;
    End
     Else
    If((SR.Attr And Directory)=0)and WildOk(FdMask,N)Then Begin
     Inc(NDItem);
     DItem[NDItem]:=StrToUpper(N);
    End;
   End;
   FindNext(SR);
  End;
  FindClose(SR);
 End;
 Ctl[2].P:=1;
 Ctl[2].Top:=1;
 DLS[2]:=Copy(FdDir+FdMask,1,60);
End;

Function FileExists0(Const N:String):Boolean;
Var
 SR:SearchRec;
Begin
 FindFirst(N,AnyFile,SR);
 FileExists0:=(DosError=0)and((SR.Attr And Directory)=0);
 FindClose(SR);
End;

 { nom choisi (champ ou liste) : True si la boite est finie (Res) }
Function FdChoose(S:String;Save:Boolean;Var Res:String):Boolean;
Var
 SR:SearchRec;
 K:Integer;
Begin
 FdChoose:=False;
 S:=LTrim(RTrim(S));
 If S=''Then Exit;
 If(S[1]='[')and(S[Length(S)]=']')Then Begin
  S:=Copy(S,2,Length(S)-2);
  If S='..'Then Begin
   K:=Length(FdDir)-1;
   While(K>0)and(FdDir[K]<>'\')do Dec(K);
   If K>0 Then FdDir:=Copy(FdDir,1,K);
  End
   Else
  FdDir:=FdDir+S+'\';
  FdFill;
  Exit;
 End;
 If(Pos('*',S)>0)or(Pos('?',S)>0)Then Begin
  FdMask:=S;
  FdFill;
  Exit;
 End;
 If(Length(S)=2)and(S[2]=':')Then S:=S+'\';
 If(Pos(':',S)=0)and(S[1]<>'\')Then S:=FdDir+S Else
 If S[1]='\'Then S:=Copy(FdDir,1,2)+S;
 If S[Length(S)]='\'Then Begin
  FdDir:=S;
  FdFill;
  Exit;
 End;
 FindFirst(S,Directory,SR);
 If(DosError=0)and((SR.Attr And Directory)<>0)Then Begin
  FindClose(SR);
  FdDir:=S+'\';
  FdFill;
  Exit;
 End;
 FindClose(SR);
 K:=Length(S);
 While(K>0)and Not(S[K]in['.','\'])do Dec(K);
 If(K=0)or(S[K]<>'.')Then Begin
  If(Save)or Not FileExists0(S)Then S:=S+'.BAS';
 End;
 If Not(Save)and Not FileExists0(S)Then Begin
  MsgBox('Ouvrir','Fichier introuvable :|'+Copy(S,1,70),'OK');
  Exit;
 End;
 If(Save)and FileExists0(S)and(StrToUpper(S)<>StrToUpper(FileName))Then
  If MsgBox('Enregistrer sous','Le fichier '+Copy(S,1,50)+' existe d'#130'j'#133'.|Le remplacer ?','Oui|Non')<>1 Then Exit;
 Res:=StrToUpper(S);
 FdChoose:=True;
End;

Function FileDlg(Const Title:String;Save:Boolean;Var Name:String):Boolean;
Var
 R:Integer;
 S,Res:String;
Begin
 FileDlg:=False;
 GetDir(0,FdDir);
 If(FdDir='')or(FdDir[Length(FdDir)]<>'\')Then FdDir:=FdDir+'\';
 FdMask:='*.BAS';
 DlgBegin(2,8,IdeRows-4,71,Title);
 AddLbl(2,2,'Nom du fichier :');
 AddLbl(4,2,'');
 AddLbl(5,2,'Fichiers et r'#130'pertoires :');
 If(Save)and(Name<>'')Then AddCtl(1,2,19,40,1,DispName)
                      Else AddCtl(1,2,19,40,1,FdMask);
 AddCtl(2,7,3,56,IdeRows-18,'');
 AddCtl(3,IdeRows-8,14,0,0,'OK');
 AddCtl(3,IdeRows-8,36,0,0,'Annuler');
 DLink:=1;
 FdFill;
 Repeat
  R:=DlgRun;
  If(R=0)or(R=4)Then Exit;
  If R=-1 Then Begin
   If NDItem=0 Then Continue;
   S:=DItem[Ctl[2].P];
  End
   Else
  S:=Ctl[1].S;
  If FdChoose(S,Save,Res)Then Begin
   Name:=Res;
   FileDlg:=True;
   Exit;
  End;
  Ctl[1].S:=FdMask;
  Ctl[1].P:=Length(FdMask)+1;
  DFocus:=1;
  DSel:=True;
 Until False;
End;

 { --- aide --- }
Const
 NHelp=98;
 HelpTx:Array[1..NHelp]of String[255]=(
 'ABS|ABS(x)|Valeur absolue de x.',
 'ASC|ASC(cha'#140'ne$)|Code ASCII du premier caract'#138're de la cha'#140'ne.',
 'ATN|ATN(x)|Arc tangente de x, en radians.',
 'BEEP|BEEP|'#144'met un bip sonore.',
 'CALL|CALL nom [(arguments)]|Appelle une proc'#130'dure SUB. Sans CALL, les arguments suivent le nom sans parenth'#138'ses : Dessine 10, 20.',
 'CASE|CASE valeur [, a TO b] [, IS < x]|Branche d''un bloc SELECT CASE ; CASE ELSE est choisie si aucune autre branche ne convient.',
 'CHR$|CHR$(code)|Caract'#138're dont le code ASCII est donn'#130'.',
 'CINT|CINT(x)|Arrondit x '#133' l''entier le plus proche (-32768 '#133' 32767).',
 'CIRCLE|CIRCLE [STEP](x, y), rayon [, couleur [, d'#130'but, fin [, aspect]]]|Dessine un cercle, un arc ou une ellipse en mode graphique.',
 'CLNG|CLNG(x)|Arrondit x en entier long (-2147483648 '#133' 2147483647).',
 'CLOSE|CLOSE [[#]n [, ...]]|Ferme des fichiers (tous, sans argument).',
 'CLS|CLS|Efface l'''#130'cran (ou la zone graphique d'#130'finie par VIEW).',
 'COLOR|COLOR [avant] [, fond]|Choisit les couleurs du texte ou du dessin ; en SCREEN 13, la couleur va de 0 '#133' 255.',
 'CONST|CONST nom = expression [, ...]|D'#130'clare une constante symbolique.',
 'COS|COS(x)|Cosinus de x (en radians).',
 'DATA|DATA constante [, ...]|Valeurs lues par READ.',
 'DATE$|DATE$|Date du jour (mm-jj-aaaa).',
 'DECLARE|DECLARE {SUB | FUNCTION} nom [(param'#138'tres)]|Annonce une proc'#130'dure. Accept'#130' pour la compatibilit'#130' : Zero QBasic rel'#138've les proc'#130'dures avant l''ex'#130'cution.',
 'DEF FN|DEF FNnom[(param'#138'tres)] = expression|D'#130'finit une fonction d''une ligne (GW-BASIC).',
 'DIM|DIM [SHARED] nom[(bornes)] [AS type] [, ...]|D'#130'clare des variables ou des tableaux. Bornes : n ou a TO b. Type : INTEGER, LONG, SINGLE, DOUBLE, STRING ou un type d'#130'fini par TYPE.',
 'DO|DO [{WHILE | UNTIL} condition] ... LOOP [{WHILE | UNTIL} condition]|R'#130'p'#138'te un bloc tant que la condition est vraie (WHILE) ou jusqu'''#133' ce qu''elle le devienne (UNTIL). EXIT DO quitte la boucle.',
 'DRAW|DRAW cha'#140'ne$|Dessine avec un petit langage de commandes (U, D, L, R, E, F, G, H, M, C, B, N...).',
 'ELSE|ELSE|Partie ex'#130'cut'#130'e quand la condition d''un IF est fausse.',
 'ELSEIF|ELSEIF condition THEN|Autre condition d''un bloc IF.',
 'END|END [IF | SELECT | SUB | FUNCTION | TYPE]|Seul, termine le programme ; sinon, termine le bloc indiqu'#130'.',
 'EOF|EOF(n)|Vrai (-1) '#133' la fin du fichier n.',
 'ERASE|ERASE tableau [, ...]|Efface des tableaux.',
 'ERR|ERR, ERL|Num'#130'ro de la derni'#138're erreur et num'#130'ro de la ligne o'#151' elle s''est produite.',
 'EXIT|EXIT {DO | FOR | SUB | FUNCTION}|Quitte la boucle ou la proc'#130'dure en cours.',
 'EXP|EXP(x)|e '#130'lev'#130' '#133' la puissance x.',
 'FIX|FIX(x)|Partie enti'#138're de x (tronqu'#130'e vers z'#130'ro).',
 'FOR|FOR compteur = d'#130'but TO fin [STEP pas] ... NEXT [compteur]|R'#130'p'#138'te un bloc en faisant varier un compteur. EXIT FOR quitte la boucle.',
 'FREEFILE|FREEFILE|Premier num'#130'ro de fichier libre.',
 'FUNCTION|FUNCTION nom[type] [(param'#138'tres)] [STATIC] ... END FUNCTION|D'#130'finit une fonction. La valeur rendue est donn'#130'e par l''affectation nom = valeur. Les param'#138'tres sont pass'#130's par r'#130'f'#130'rence ; les variables sont locales.',
 'GOSUB|GOSUB '#130'tiquette ... RETURN|Appelle un sous-programme d'#130'sign'#130' par une '#130'tiquette ou un num'#130'ro de ligne.',
 'GOTO|GOTO '#130'tiquette|Saute '#133' une '#130'tiquette (nom: en d'#130'but de ligne) ou '#133' un num'#130'ro de ligne.',
 'HEX$|HEX$(n)|Repr'#130'sentation hexad'#130'cimale de n.',
 'IF|IF condition THEN ... [ELSEIF condition THEN ...] [ELSE ...] END IF|Ex'#130'cute un bloc selon une condition. La forme sur une ligne (IF c THEN instructions ELSE instructions) est aussi accept'#130'e.',
 'INKEY$|INKEY$|Touche lue au clavier sans attendre ("" si aucune ; CHR$(0) + code pour les touches '#130'tendues).',
 'INPUT|INPUT [;] ["invite" {; | ,}] variable [, ...]|Lit des valeurs tap'#130'es au clavier.',
 'INPUT$|INPUT$(n [, #fichier])|Lit n caract'#138'res au clavier ou dans un fichier.',
 'INSTR|INSTR([d'#130'but,] cha'#140'ne$, cherch'#130'e$)|Position d''une cha'#140'ne dans une autre (0 si absente).',
 'INT|INT(x)|Plus grand entier inf'#130'rieur ou '#130'gal '#133' x.',
 'LBOUND|LBOUND(tableau [, dimension])|Plus petit indice d''un tableau.',
 'LCASE$|LCASE$(cha'#140'ne$)|Cha'#140'ne en minuscules.',
 'LEFT$|LEFT$(cha'#140'ne$, n)|Les n premiers caract'#138'res d''une cha'#140'ne.',
 'LEN|LEN(cha'#140'ne$)|Longueur d''une cha'#140'ne.',
 'LET|[LET] variable = expression|Affectation.',
 'LINE|LINE [[STEP](x1, y1)]-[STEP](x2, y2) [, couleur [, B | BF]]|Trace une ligne, un rectangle (B) ou un rectangle plein (BF).',
 'LINE INPUT|LINE INPUT [;] ["invite";] variable$|Lit une ligne enti'#138're au clavier (ou dans un fichier avec #n).',
 'LOCATE|LOCATE [ligne] [, colonne]|Place le curseur du texte.',
 'LOG|LOG(x)|Logarithme naturel de x.',
 'LOOP|LOOP [{WHILE | UNTIL} condition]|Fin d''une boucle DO.',
 'LTRIM$|LTRIM$(cha'#140'ne$)|Cha'#140'ne sans les espaces de gauche.',
 'MID$|MID$(cha'#140'ne$, d'#130'but [, n])|Partie d''une cha'#140'ne. MID$(a$, i, n) = b$ remplace des caract'#138'res.',
 'MKSMBF$|MKSMBF$(x), MKDMBF$(x), CVSMBF(c$), CVDMBF(c$)|Conversions vers et depuis le format binaire Microsoft (MBF) des anciens BASIC. Avec /MBF, MKS$, MKD$, CVS et CVD utilisent aussi ce format.',
 'MOD|a MOD b|Reste de la division enti'#138're de a par b.',
 'NEXT|NEXT [compteur [, ...]]|Fin d''une boucle FOR.',
 'ON ERROR|ON ERROR GOTO '#130'tiquette ... RESUME [NEXT]|Traitement des erreurs ; ON ERROR GOTO 0 l''arr'#136'te.',
 'OPEN|OPEN fichier$ FOR {INPUT | OUTPUT | APPEND | RANDOM} AS #n [LEN = taille]|Ouvre un fichier.',
 'PAINT|PAINT [STEP](x, y) [, couleur [, bordure]]|Remplit une r'#130'gion.',
 'PALETTE|PALETTE [attribut, couleur]|Change une couleur. En SCREEN 12 et 13 : couleur = rouge + 256 * vert + 65536 * bleu (0 '#133' 63 chacune).',
 'PLAY|PLAY cha'#140'ne$|Joue de la musique (notes A '#133' G, O octave, L dur'#130'e, T tempo, P pause...).',
 'POINT|POINT(x, y)|Couleur du point (x, y).',
 'PRINT|PRINT [expressions] [{; | ,}]|Affiche des valeurs ; le point d''interrogation (?) est une abr'#130'viation de PRINT.',
 'PRINT USING|PRINT USING format$; expressions|Affiche des valeurs selon un format (#, ., $$, **, ^^^^, &, !).',
 'PSET|PSET [STEP](x, y) [, couleur]|Dessine un point.',
 'RANDOMIZE|RANDOMIZE [germe]|Initialise le g'#130'n'#130'rateur al'#130'atoire ; RANDOMIZE TIMER donne une suite diff'#130'rente '#133' chaque ex'#130'cution.',
 'READ|READ variable [, ...]|Lit les valeurs des instructions DATA.',
 'REDIM|REDIM tableau(bornes) [AS type]|Redimensionne un tableau (son contenu est effac'#130').',
 'REM|REM commentaire|Commentaire ; l''apostrophe ('') est une abr'#130'viation de REM.',
 'RESTORE|RESTORE ['#130'tiquette]|Reprend la lecture des DATA au d'#130'but ou '#133' une '#130'tiquette.',
 'RETURN|RETURN ['#130'tiquette]|Fin d''un sous-programme appel'#130' par GOSUB.',
 'RIGHT$|RIGHT$(cha'#140'ne$, n)|Les n derniers caract'#138'res d''une cha'#140'ne.',
 'RND|RND|Nombre al'#130'atoire entre 0 et 1.',
 'RTRIM$|RTRIM$(cha'#140'ne$)|Cha'#140'ne sans les espaces de droite.',
 'SCREEN|SCREEN mode|Mode de l'''#130'cran : 0 texte ; 1 (320 x 200) ; 2 (640 x 200) ; 7, 8, 9 ; 12 (640 x 480, 16 couleurs, 30 lignes) ; 13 (320 x 200, 256 couleurs).',
 'SELECT CASE|SELECT CASE expression ... CASE ... [CASE ELSE ...] END SELECT|Choisit un bloc selon la valeur d''une expression.',
 'SGN|SGN(x)|Signe de x : -1, 0 ou 1.',
 'SHARED|SHARED variable [, ...]|Dans une proc'#130'dure, donne acc'#138's '#133' des variables du module.',
 'SIN|SIN(x)|Sinus de x (en radians).',
 'SLEEP|SLEEP [secondes]|Attend le nombre de secondes indiqu'#130' ou une touche ; sans argument, attend une touche.',
 'SOUND|SOUND fr'#130'quence, dur'#130'e|'#144'met un son (dur'#130'e en tops d''horloge, 18,2 par seconde).',
 'SPACE$|SPACE$(n)|Cha'#140'ne de n espaces.',
 'SQR|SQR(x)|Racine carr'#130'e de x.',
 'STATIC|STATIC variable [, ...]|Variables d''une proc'#130'dure qui gardent leur valeur d''un appel '#133' l''autre.',
 'STOP|STOP|Suspend le programme ; F5 continue.',
 'STR$|STR$(x)|Repr'#130'sentation d''un nombre en cha'#140'ne.',
 'STRING$|STRING$(n, caract'#138're)|Cha'#140'ne de n caract'#138'res identiques.',
 'SUB|SUB nom [(param'#138'tres)] [STATIC] ... END SUB|D'#130'finit une proc'#130'dure. Ses variables sont locales et elle peut s''appeler elle-m'#136'me (r'#130'cursion).',
 'SWAP|SWAP variable1, variable2|'#144'change deux variables.',
 'SYSTEM|SYSTEM|Termine le programme (et quitte Zero QBasic quand il a '#130't'#130' lanc'#130' avec /RUN).',
 'TIMER|TIMER|Nombre de secondes '#130'coul'#130'es depuis minuit.',
 'TYPE|TYPE nom ... END TYPE|D'#130'finit un enregistrement (champ AS type) ; DIM p AS nom, puis p.champ.',
 'UBOUND|UBOUND(tableau [, dimension])|Plus grand indice d''un tableau.',
 'UCASE$|UCASE$(cha'#140'ne$)|Cha'#140'ne en majuscules.',
 'VAL|VAL(cha'#140'ne$)|Valeur num'#130'rique d''une cha'#140'ne.',
 'WHILE|WHILE condition ... WEND|R'#130'p'#138'te un bloc tant que la condition est vraie.');
 NHelpEd=32;
 HelpEdTx:Array[1..NHelpEd]of String[78]=(
 #1'Utilisation de l'''#130'diteur',
 '',
 'Fen'#136'tres : l'''#130'diteur (en haut) et la fen'#136'tre Imm'#130'diate (en bas). F6 passe',
 'de l''une '#133' l''autre. Une ligne tap'#130'e dans la fen'#136'tre Imm'#130'diate est ex'#130'cut'#130'e',
 'tout de suite (PRINT X, A = 5...) avec les variables du programme.',
 '',
 #1'D'#130'placements',
 'Fl'#138'ches, D'#130'but, Fin, Pg.Pr'#130'c, Pg.Suiv ; Ctrl+D'#130'but et Ctrl+Fin : d'#130'but et',
 'fin du programme ; Ctrl+Gauche et Ctrl+Droite : mot pr'#130'c'#130'dent ou suivant.',
 '',
 #1'Modification',
 'Inser : insertion ou refrappe (R dans la ligne d'''#130'tat). Suppr, Retour',
 'arri'#138're ; Entr'#130'e garde le retrait de la ligne ; Ctrl+Y supprime la ligne.',
 'Quand le curseur quitte une ligne, ses mots-clefs passent en majuscules.',
 'Coloration syntaxique (menu Options) : mots-clefs en blanc, cha'#140'nes en',
 'jaune, nombres en magenta, commentaires en vert, '#130'tiquettes en cyan.',
 '',
 #1'S'#130'lection et presse-papiers',
 'Maj+fl'#138'ches s'#130'lectionne ; Maj+Suppr coupe, Ctrl+Inser copie, Maj+Inser',
 'colle.',
 '',
 #1'Ex'#130'cution et d'#130'bogage',
 'Maj+F5 d'#130'marre le programme, F5 le continue, F4 montre l'''#130'cran de sortie.',
 'Ctrl+Pause (ou Ctrl+C) l''interrompt. F8 ex'#130'cute une instruction (pas '#133,
 'pas), Maj+F8 aussi sans entrer dans les proc'#130'dures ; F9 pose ou enl'#138've un',
 'point d''arr'#136't. La prochaine instruction est en surbrillance.',
 '',
 #1'Menus',
 'Alt ou F10 active la barre de menus ; Alt+lettre ouvre un menu. Fl'#138'ches et',
 'Entr'#130'e (ou la lettre en surbrillance) choisissent ; '#144'chap ferme le menu.',
 'F2 : liste des SUB et FUNCTION. F1 : aide sur le mot sous le curseur.',
 '');

 { lignes de l'aide : #1 titre, #2 syntaxe }
Procedure HelpAdd(Const S:String);Begin
 If HelpN>=MaxHelpL Then Exit;
 Inc(HelpN);
 SetStrP(@HelpL[HelpN],S);
End;

Procedure HelpBuild(Kind:Integer);
Var
 I,K,P:Integer;
 S,N,Sy,D,W:String;
Begin
 While HelpN>0 do Begin
  SetStrP(@HelpL[HelpN],'');
  Dec(HelpN);
 End;
 HelpKind:=Kind;
 If Kind=2 Then Begin
  For I:=1 to NHelpEd do HelpAdd(HelpEdTx[I]);
  Exit;
 End;
 HelpAdd(#1'Index des mots-clefs');
 HelpAdd('Tapez la premi'#138're lettre d''un mot pour y aller ; F1 dans l'''#130'diteur');
 HelpAdd('donne l''aide du mot sous le curseur.');
 HelpAdd('');
 For I:=1 to NHelp do Begin
  S:=HelpTx[I];
  K:=Pos('|',S);
  N:=Copy(S,1,K-1);
  Delete(S,1,K);
  K:=Pos('|',S);
  Sy:=Copy(S,1,K-1);
  D:=Copy(S,K+1,255);
  HelpAdd(#1+N);
  HelpAdd(#2+Sy);
  While D<>''do Begin
   If Length(D)<=70 Then Begin
    HelpAdd('  '+D);
    D:='';
   End
    Else
   Begin
    P:=70;
    While(P>1)and(D[P]<>' ')do Dec(P);
    If P<=1 Then P:=70;
    W:=Copy(D,1,P);
    HelpAdd('  '+RTrim(W));
    Delete(D,1,P);
    D:=LTrim(D);
   End;
  End;
  HelpAdd('');
 End;
End;

Procedure HelpView(Kind:Integer;Const Key:String);
Var
 Top,I,R,H,K,R1,R2:Integer;
 S:String;
 A:Byte;
Begin
 HelpBuild(Kind);
 R1:=1;R2:=IdeRows-3;
 H:=R2-R1-1;
 Top:=1;
 If Key<>''Then
  For I:=1 to HelpN do If(HelpL[I]<>NIL)and(HelpL[I]^=#1+Key)Then Begin
   Top:=I;
   Break;
  End;
 StatusTxt:='Fl'#138'ches, Pg.Pr'#130'c, Pg.Suiv : d'#130'filer   Lettre : mot suivant   '#144'chap : fermer';
 Repeat
  If Top>HelpN-H+1 Then Top:=HelpN-H+1;
  If Top<1 Then Top:=1;
  DrawIde;
  BBox(R1,2,R2,77,AtDlg,'Aide');
  For R:=0 to H-1 do Begin
   I:=Top+R;
   S:='';
   A:=AtDlg;
   If(I<=HelpN)and(HelpL[I]<>NIL)Then S:=HelpL[I]^;
   If(S<>'')and(S[1]=#1)Then Begin
    S:=Copy(S,2,255);
    A:=AtDlgHi;
   End
    Else
   If(S<>'')and(S[1]=#2)Then S:='Syntaxe : '+Copy(S,2,255);
   BStr(R1+1+R,4,Copy(S,1,72),A);
  End;
  ICurVis:=False;
  Present;
  K:=IdeGetKey;
  Case K of
   KbUp:Dec(Top);
   KbDown:Inc(Top);
   KbPgUp:Top:=Top-H+1;
   KbPgDn:Top:=Top+H-1;
   KbHome,KbCHome:Top:=1;
   KbEnd,KbCEnd:Top:=HelpN;
   27,13,KbWake:Break;
   65..90,97..122:Begin
    I:=Top;
    Repeat
     I:=I Mod HelpN+1;
     If(HelpL[I]<>NIL)and(Length(HelpL[I]^)>1)and(HelpL[I]^[1]=#1)and
       (UpCase(HelpL[I]^[2])=UpCase(Chr(K)))Then Begin
      Top:=I;
      Break;
     End;
    Until I=Top;
   End;
  End;
 Until False;
 StatusTxt:='';
End;

 { mot sous le curseur (pour F1) }
Function WordAtCursor:String;
Var
 S,W:String;
 I,J:Integer;
Begin
 S:=GetL(EdR);
 I:=EdC;
 If I>Length(S)Then I:=Length(S);
 While(I>1)and(UpCase(S[I-1])in['A'..'Z','0'..'9','$'])do Dec(I);
 J:=I;
 While(J<=Length(S))and(UpCase(S[J])in['A'..'Z','0'..'9','$'])do Inc(J);
 W:=StrToUpper(Copy(S,I,J-I));
 WordAtCursor:=W;
End;

Procedure HelpWord;
Var
 W:String;
 I,K:Integer;
Begin
 W:=WordAtCursor;
 K:=0;
 If W<>''Then
  For I:=1 to NHelp do
   If Copy(HelpTx[I],1,Length(W)+1)=W+'|'Then K:=I;
 If(K=0)and(W='SELECT')Then W:='SELECT CASE';
 If(K=0)and((W='MKDMBF$')or(W='CVSMBF')or(W='CVDMBF'))Then W:='MKSMBF$';
 If(K=0)and(W='ERL')Then W:='ERR';
 If(K=0)and(W='WEND')Then W:='WHILE';
 If(K=0)and(W='THEN')Then W:='IF';
 If(K=0)and(W='TO')Then W:='FOR';
 HelpView(1,W);
End;

 { --- construction du programme a partir de l'editeur --- }
 { Chaque ligne de l'editeur devient la ligne PA[i] (Num = i, lignes   }
 { vides comprises) : un numero de ligne d'erreur, un point d'arret ou }
 { la prochaine instruction sont des lignes de l'editeur. Les          }
 { etiquettes (numero ou nom: en tete de ligne) sont retirees du texte }
 { et rangees dans LbName/LbLine ; les en-tetes SUB et FUNCTION et les }
 { types (TYPE ... END TYPE) sont releves avant l'execution.           }

 { mot (lettres, chiffres, points) de T a partir de P, en majuscules }
Function HdWord(Const T:String;Var P:Integer):String;
Var
 W:String;
Begin
 While(P<=Length(T))and(T[P]in[' ',#9])do Inc(P);
 W:='';
 While(P<=Length(T))and(UpCase(T[P])in['A'..'Z','0'..'9','.'])do Begin
  If Length(W)<40 Then W:=W+UpCase(T[P]);
  Inc(P);
 End;
 HdWord:=W;
End;

Procedure HdSkip(Const T:String;Var P:Integer);Begin
 While(P<=Length(T))and(T[P]in[' ',#9])do Inc(P);
End;

 { en-tete SUB ou FUNCTION (texte compacte T, ligne Ln) ; rend 0, un
   numero d'erreur, ou -1 si la ligne n'est pas un en-tete }
Function ParseHeader(Const T:String;Ln:Integer):Integer;
Var
 P,Q,K,J:Integer;
 W,N,Ty:String;
 IsF,Ok:Boolean;
 Sf,C:Char;
Begin
 ParseHeader:=-1;
 P:=1;
 W:=HdWord(T,P);
 If(W<>'SUB')and(W<>'FUNCTION')Then Exit;
 If(P<=Length(T))and Not(T[P]in[' ',#9])Then Exit;
 ParseHeader:=2;
 IsF:=W='FUNCTION';
 N:=HdWord(T,P);
 If(N='')or Not(N[1]in['A'..'Z'])Then Exit;
 Sf:=' ';
 If(P<=Length(T))and(T[P]in['%','!','#','$','&'])Then Begin
  Sf:=T[P];
  Inc(P);
 End;
 If FindProc(N)>0 Then Begin
  ParseHeader:=10;
  Exit;
 End;
 If NProc>=MaxProc Then Begin
  ParseHeader:=7;
  Exit;
 End;
 Inc(NProc);
 K:=NProc;
 Procs[K].Name:=N;
 Procs[K].Sfx:=Sf;
 Procs[K].IsFunc:=IsF;
 Procs[K].IsStatic:=False;
 Procs[K].Line:=Ln;
 Procs[K].LEnd:=0;
 Procs[K].NP:=0;
 HdSkip(T,P);
 Ok:=True;
 If(P<=Length(T))and(T[P]='(')Then Begin
  Inc(P);
  HdSkip(T,P);
  If(P<=Length(T))and(T[P]=')')Then Inc(P)
   Else
  Begin
   Ok:=False;
   While True do Begin
    W:=HdWord(T,P);
    If(W='')or Not(W[1]in['A'..'Z'])Then Break;
    If Procs[K].NP>=MaxQParm Then Begin
     ParseHeader:=37;
     Exit;
    End;
    J:=Procs[K].NP+1;
    Procs[K].NP:=J;
    Procs[K].PN[J]:=W;
    Procs[K].PT[J]:=' ';
    Procs[K].PAs[J]:=False;
    Procs[K].PIsArr[J]:=False;
    If(P<=Length(T))and(T[P]in['%','!','#','$','&'])Then Begin
     Procs[K].PT[J]:=T[P];
     Inc(P);
    End;
    HdSkip(T,P);
    If(P<=Length(T))and(T[P]='(')Then Begin
     Inc(P);
     HdSkip(T,P);
     If(P>Length(T))or(T[P]<>')')Then Break;
     Inc(P);
     Procs[K].PIsArr[J]:=True;
    End;
    Q:=P;
    W:=HdWord(T,Q);
    If W='AS'Then Begin
     P:=Q;
     Ty:=HdWord(T,P);
     C:=TypeCode(Ty);
     If C=' 'Then Begin
      ParseHeader:=47;
      Exit;
     End;
     Procs[K].PT[J]:=C;
     Procs[K].PAs[J]:=True;
    End;
    HdSkip(T,P);
    If(P<=Length(T))and(T[P]=',')Then Inc(P)
     Else
    Begin
     If(P<=Length(T))and(T[P]=')')Then Begin
      Inc(P);
      Ok:=True;
     End;
     Break;
    End;
   End;
  End;
 End;
 If Not(Ok)Then Exit;
 W:=HdWord(T,P);
 If W='STATIC'Then Procs[K].IsStatic:=True;
 ParseHeader:=0;
End;

 { etiquette en tete de la ligne source S : retiree de S }
Function TakeLabel(Var S:String;Ln:Integer;Var Num:LongInt):Integer;
Var
 P,Q,L:Integer;
 W:String;
 Zero:Boolean;
Begin
 TakeLabel:=0;
 P:=1;
 While(P<=Length(S))and(S[P]in[' ',#9])do Inc(P);
 If P>Length(S)Then Exit;
 W:='';
 If S[P]in['0'..'9']Then Begin
  Zero:=True;
  Num:=0;
  While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
   If S[P]<>'0'Then Zero:=False;
   If Not((W='')and(S[P]='0'))Then W:=W+S[P];
   If Num<100000 Then Num:=Num*10+Ord(S[P])-48;
   Inc(P);
  End;
  If Num>65529 Then Num:=65529;
  If(Zero)Then W:='';
  S:=Copy(S,P,255);
 End
  Else
 If UpCase(S[P])in['A'..'Z']Then Begin
  Q:=P;
  While(Q<=Length(S))and(UpCase(S[Q])in['A'..'Z','0'..'9','.'])do Inc(Q);
  If(Q>Length(S))or(S[Q]<>':')Then Exit;
  W:=StrToUpper(Copy(S,P,Q-P));
  If(MatchKW(S,P,L)>0)or(Pos(' '+W+' ',' DO LOOP SELECT CASE EXIT SUB FUNCTION DECLARE CONST SHARED STATIC TYPE REDIM ELSEIF ')>0)Then Exit;
  If Length(W)>40 Then W:=Copy(W,1,40);
  S:=Copy(S,Q+1,255);
 End
  Else
 Exit;
 If W='' Then Exit;
 If FindLabel(W)>0 Then Begin
  TakeLabel:=33;
  Exit;
 End;
 If NLabel>=MaxLabel Then Begin
  TakeLabel:=7;
  Exit;
 End;
 Inc(NLabel);
 LbName[NLabel]:=W;
 LbLine[NLabel]:=Ln;
End;

Function BuildProgram:Boolean;
Var
 I,E,P,Q,CurP,InTy:Integer;
 S,T,U,W:String;
 Num,LastNum:LongInt;
 PL:PLine;
 C:Char;

 Function Fail(N:Integer):Boolean;Begin
  BErrCode:=N;
  BErrLine:=I;
  Fail:=False;
 End;

Begin
 BuildProgram:=False;
 CommitMod;
 FreeLines;
 NLabel:=0;
 NProc:=0;
 NType:=0;
 NField:=0;
 LastNum:=0;
 CurP:=0;
 InTy:=0;
 For I:=1 to EdN do Begin
  S:=GetL(I);
  Num:=-1;
  E:=TakeLabel(S,I,Num);
  If E<>0 Then Begin
   BuildProgram:=Fail(E);
   Exit;
  End;
  If Num>=0 Then LastNum:=Num;
  LnNum[I]:=LastNum;
  T:=Crunch(S);
  PL:=Alloc(SizeOf(TLine)-255+Length(T));
  If PL=NIL Then Begin
   BuildProgram:=Fail(7);
   Exit;
  End;
  PL^.Num:=I;
  PL^.Text:=T;
  PA[I]:=PL;
  NumberLine:=I;
   { TYPE ... END TYPE, SUB, FUNCTION : releves sur le texte source }
  U:=StrToUpper(S);
  P:=1;
  HdSkip(U,P);
  If InTy>0 Then Begin
   Q:=P;
   W:=HdWord(U,Q);
   If W='END'Then Begin
    If HdWord(U,Q)='TYPE'Then Begin
     TyFN[InTy]:=NField;
     InTy:=0;
    End;
    Continue;
   End;
   W:=HdWord(U,P);
   If(W='')or(W='REM')Then Continue;
   If NField>=MaxFields Then Begin
    BuildProgram:=Fail(7);
    Exit;
   End;
   If HdWord(U,P)<>'AS'Then Begin
    BuildProgram:=Fail(2);
    Exit;
   End;
   C:=TypeCode(HdWord(U,P));
   If C=' 'Then Begin
    BuildProgram:=Fail(47);
    Exit;
   End;
   Inc(NField);
   FdName[NField]:=W;
   FdT[NField]:=C;
   Continue;
  End;
  Q:=P;
  If HdWord(U,Q)='END'Then Begin
   W:=HdWord(U,Q);
   If(W='SUB')or(W='FUNCTION')Then Begin
    If CurP=0 Then Begin
     BuildProgram:=Fail(46);
     Exit;
    End;
    Procs[CurP].LEnd:=I;
    CurP:=0;
   End;
   Continue;
  End;
  W:=HdWord(U,P);
  If(W='TYPE')and(CurP=0)Then Begin
   W:=HdWord(U,P);
   If W=''Then Begin
    BuildProgram:=Fail(2);
    Exit;
   End;
   If NType>=MaxTypes Then Begin
    BuildProgram:=Fail(7);
    Exit;
   End;
   Inc(NType);
   TyName[NType]:=W;
   TyF1[NType]:=NField+1;
   TyFN[NType]:=NField;
   InTy:=NType;
   Continue;
  End;
  E:=ParseHeader(U,I);
  If E>0 Then Begin
   BuildProgram:=Fail(E);
   Exit;
  End;
  If E=0 Then Begin
   If CurP>0 Then Begin
    I:=Procs[CurP].Line;
    BuildProgram:=Fail(35);
    Exit;
   End;
   CurP:=NProc;
  End;
 End;
 If CurP>0 Then Begin
  I:=Procs[CurP].Line;
  BuildProgram:=Fail(35);
  Exit;
 End;
 If InTy>0 Then Begin
  I:=EdN;
  BuildProgram:=Fail(47);
  Exit;
 End;
 BuildDirty:=False;
 BuildProgram:=True;
End;

Procedure GoLine(L:Integer);
Var
 S:String;
Begin
 If(L<1)or(L>EdN)Then Exit;
 CommitMod;
 EdSel:=False;
 FocusImm:=False;
 EdR:=L;
 S:=GetL(L);
 EdC:=1;
 While(EdC<=Length(S))and(S[EdC]=' ')do Inc(EdC);
 If EdC>Length(S)Then EdC:=1;
 If(EdR<EdTop)or(EdR>=EdTop+EdRows)Then EdTop:=EdR-EdRows Div 2;
 EdFix;
End;

 { --- execution depuis l'EDI --- }

 { message en bas de l'ecran de sortie, puis une touche }
Procedure PressKey;
Var
 K:LongInt;
Begin
 If(InGraph)Then Begin
  GRow:=GRows-1;
  GCol:=0;
  GrOut(Rep(' ',ScrW));
  GCol:=0;
  GrOut(MsgPress);
 End
  Else
 Begin
  Window(1,1,ScrW,25);
  GotoXY(1,25);
  ClrEol;
  CrtWrite(MsgPress);
  Window(1,VTop,ScrW,VBot);
 End;
 KeyH:=KeyT;
 KeyBuf:='';
 PendScan:=-1;
 FlushScreen;
 K:=IdeGetKey;
End;

Procedure ShowRunError;
Var
 S:String;
Begin
 ShowIde(True);
 S:=ErrText(LastErr);
 If LastErrLine>0 Then Begin
  GoLine(LastErrLine);
  MsgBox('Erreur',S+'|(ligne '+IntToStr(LastErrLine)+')','OK');
 End
  Else
 MsgBox('Erreur',S,'OK');
End;

 { Mode : 0 executer, 1 pas a pas, 2 pas principal ; Fresh : depuis le
   debut (Maj+F5), sinon reprise du programme suspendu (F5) }
Procedure RunProgram(Mode:Integer;Fresh:Boolean);
Var
 C:Char;
 Ended:Boolean;
Begin
 CommitMod;
 If(RunState=0)or(BuildDirty)Then Fresh:=True;
 Ended:=False;
 If(Fresh)Then Begin
  If Not BuildProgram Then Begin
   GoLine(BErrLine);
   MsgBox('Erreur',ErrText(BErrCode)+'|(ligne '+IntToStr(BErrLine)+')','OK');
   Exit;
  End;
  ClearAll;
  KeyBuf:='';
  RunState:=0;
  If NumberLine=0 Then Exit;
  LoadLine(1);
  CurrPos:=1;
 End
  Else
 Begin
  LoadLine(ContPtr);
  CurrPos:=ContPos;
  If Not(ContJump)Then Begin
   C:=NextCh;
   If C=':'Then Inc(CurrPos) Else
   If(C='''')or(TokAt(CurrPos)=kELSE)Then CurrPos:=Length(CurrLine)+1;
   If NextCh=#0 Then Begin
    If ContPtr>=NumberLine Then Ended:=True
     Else
    Begin
     LoadLine(ContPtr+1);
     CurrPos:=1;
    End;
   End;
  End;
 End;
 StepMode:=Mode;
 StepDepth:=FrDepth;
 StepArmed:=(Fresh)and(Mode>0);
 SkipBp:=Not(Fresh);
 BrkHit:=False;
 LastErr:=0;
 StopExec:=False;
 BreakFlag:=False;
 ContOk:=False;
 If Mode=0 Then ShowIde(False);
 IdeKeys:=False;
 IdeRun:=True;
 RunState:=0;
 If Not(Ended)Then RunLoop(0,0);
 IdeRun:=False;
 IdeKeys:=True;
 StepMode:=0;
 If LastErr<>0 Then Begin
  ShowRunError;
  Exit;
 End;
 If(BrkHit)and(ContOk)and(ContPtr>0)Then Begin
  RunState:=1;
  ShowIde(True);
  GoLine(ContPtr);
  Exit;
 End;
 If(Terminated)Then Exit;
 ShowIde(False);
 PressKey;
 ShowIde(True);
End;

 { ligne de la fenetre Immediate : executee en mode direct }
Procedure ImmExec(S:String);
Var
 Susp:Boolean;
Begin
 If LTrim(S)=''Then Exit;
 CommitMod;
 Susp:=RunState=1;
 If(BuildDirty)and Not(Susp)Then Begin
  If BuildProgram Then ClearAll
                  Else FreeLines;
 End;
 ShowIde(False);
 OutTouched:=False;
 DirectLine:=Crunch(S);
 LoadLine(0);
 CurrPos:=1;
 BrkHit:=False;
 LastErr:=0;
 StopExec:=False;
 BreakFlag:=False;
 StepMode:=0;
 IdeKeys:=False;
 IdeRun:=True;
 RunLoop(0,0);
 IdeRun:=False;
 IdeKeys:=True;
 If(InGraph)and(GCol>0)Then GrNewLine;
 If LastErr<>0 Then Begin
  ShowRunError;
  Exit;
 End;
 If(BrkHit)and(ContOk)and(ContPtr>0)Then Begin
  RunState:=1;
  ShowIde(True);
  GoLine(ContPtr);
  Exit;
 End;
 If(Susp)and Not(ContOk)Then Susp:=False;
 If(Terminated)Then Exit;
 If(OutTouched)Then PressKey;
 If(Susp)Then RunState:=1;
 ShowIde(True);
End;

 { --- fichiers --- }
Function LoadFile(N:String):Boolean;
Var
 T:Text;
 S,R:String;
 I,E,Cnt:Integer;
Begin
 LoadFile:=False;
 Assign(T,N);
 {$I-}Reset(T);{$I+}
 E:=IoResult;
 If E<>0 Then Begin
  MsgBox('Ouvrir','Impossible d''ouvrir '+Copy(N,1,50)+'|'+ErrText(IOErr(E)),'OK');
  Exit;
 End;
 ClearEditor;
 Cnt:=0;
 While Not Eof(T)do Begin
  {$I-}ReadLn(T,S);{$I+}
  If IoResult<>0 Then Break;
  If(Cnt=0)and(S<>'')and(S[1]=#255)Then Begin
   Close(T);
   MsgBox('Ouvrir','Ce fichier est un programme GW-BASIC enregistr'#130' en binaire.|'+
          'Enregistrez-le en texte (SAVE "nom", A) avant de l''ouvrir.','OK');
   Exit;
  End;
  While(S<>'')and(S[Length(S)]in[#13,#26])do Delete(S,Length(S),1);
   { tabulations : tous les 8 caracteres }
  R:='';
  For I:=1 to Length(S)do
   If S[I]=#9 Then Repeat R:=R+' ' Until(Length(R)Mod 8=0)or(Length(R)>=255)
              Else If Length(R)<255 Then R:=R+S[I];
  If Cnt>=MaxLine Then Break;
  Inc(Cnt);
  If Cnt>EdN Then EdN:=Cnt;
  SetL(Cnt,R);
 End;
 Close(T);
 While(EdN>1)and(GetL(EdN)='')do Dec(EdN);
 FileName:=StrToUpper(N);
 EdDirty:=False;
 BuildDirty:=True;
 IdeTitle;
 LoadFile:=True;
End;

Function SaveFile(N:String):Boolean;
Var
 T:Text;
 I,E,Last:Integer;
Begin
 SaveFile:=False;
 CommitMod;
 Assign(T,N);
 {$I-}Rewrite(T);{$I+}
 E:=IoResult;
 If E<>0 Then Begin
  MsgBox('Enregistrer','Impossible d'''#130'crire '+Copy(N,1,50)+'|'+ErrText(IOErr(E)),'OK');
  Exit;
 End;
 Last:=EdN;
 While(Last>1)and(RTrim(GetL(Last))='')do Dec(Last);
 For I:=1 to Last do Begin
  {$I-}WriteLn(T,RTrim(GetL(I)));{$I+}
  If IoResult<>0 Then E:=1;
 End;
 {$I-}Close(T);{$I+}
 If(IoResult<>0)or(E<>0)Then Begin
  MsgBox('Enregistrer','Erreur d'''#130'criture : '+Copy(N,1,50),'OK');
  Exit;
 End;
 FileName:=StrToUpper(N);
 EdDirty:=False;
 IdeTitle;
 SaveFile:=True;
End;

Function SaveAs:Boolean;
Var
 N:String;
Begin
 SaveAs:=False;
 N:=FileName;
 If Not FileDlg('Enregistrer sous',True,N)Then Exit;
 SaveAs:=SaveFile(N);
End;

Function SaveCur:Boolean;Begin
 If FileName=''Then SaveCur:=SaveAs
               Else SaveCur:=SaveFile(FileName);
End;

 { programme modifie : l'enregistrer ? False = annule }
Function AskSave:Boolean;
Var
 R:Integer;
Begin
 AskSave:=True;
 CommitMod;
 If Not(EdDirty)Then Exit;
 R:=MsgBox('Zero QBasic','Le programme n''a pas '#130't'#130' enregistr'#130'.|L''enregistrer maintenant ?','Oui|Non|Annuler');
 If R=1 Then AskSave:=SaveCur Else
 If R<>2 Then AskSave:=False;
End;

 { Fichier -> Imprimer : texte ajoute a QBASIC.PRN }
Procedure PrintProg;
Var
 I:Integer;
Begin
 CommitMod;
 If MsgBox('Imprimer','Imprimer le programme dans le fichier QBASIC.PRN ?','OK|Annuler')<>1 Then Exit;
 LstNeed;
 If Not(LstOpen)Then Begin
  MsgBox('Imprimer','Impossible d''ouvrir QBASIC.PRN','OK');
  Exit;
 End;
 {$I-}
 WriteLn(Lst,DispName);
 WriteLn(Lst);
 For I:=1 to EdN do WriteLn(Lst,GetL(I));
 Write(Lst,#12);
 Flush(Lst);
 {$I+}
 If IoResult<>0 Then;
End;

 { --- edition --- }
Procedure ClipCopy;
Var
 R1,C1,R2,C2,L,A,B:Integer;
 S:String;
Begin
 If Not(EdSel)Then Exit;
 CommitMod;
 ClearClip;
 SelBounds(R1,C1,R2,C2);
 For L:=R1 to R2 do Begin
  S:=GetL(L);
  If L=R1 Then A:=C1 Else A:=1;
  If L=R2 Then B:=C2 Else B:=Length(S)+1;
  If ClipN>=MaxClip Then Break;
  Inc(ClipN);
  ClipL[ClipN]:=NIL;
  If B>A Then SetStrP(@ClipL[ClipN],Copy(S,A,B-A));
 End;
End;

Procedure DelSel;
Var
 R1,C1,R2,C2,K:Integer;
 S1,S2:String;
Begin
 If Not(EdSel)Then Exit;
 CommitMod;
 SelBounds(R1,C1,R2,C2);
 S1:=GetL(R1);
 While Length(S1)<C1-1 do S1:=S1+' ';
 S2:=GetL(R2);
 SetL(R1,Copy(Copy(S1,1,C1-1)+Copy(S2,C2,255),1,255));
 For K:=R1+1 to R2 do DelLine(R1+1);
 EdR:=R1;
 EdC:=C1;
 EdSel:=False;
 EdMod:=R1;
 Touched;
End;

Procedure ClipPaste;
Var
 S,Head,Tail:String;
 K:Integer;
Begin
 If ClipN=0 Then Exit;
 If(EdSel)Then DelSel;
 CommitMod;
 S:=GetL(EdR);
 While Length(S)<EdC-1 do S:=S+' ';
 Head:=Copy(S,1,EdC-1);
 Tail:=Copy(S,EdC,255);
 If ClipN=1 Then Begin
  SetL(EdR,Copy(Head+ClipS(1)+Tail,1,255));
  EdC:=EdC+Length(ClipS(1));
 End
  Else
 Begin
  SetL(EdR,Copy(Head+ClipS(1),1,255));
  For K:=2 to ClipN-1 do If Not InsLine(EdR+K-1,ClipS(K))Then Break;
  If InsLine(EdR+ClipN-1,Copy(ClipS(ClipN)+Tail,1,255))Then Begin
   EdR:=EdR+ClipN-1;
   EdC:=Length(ClipS(ClipN))+1;
  End;
 End;
 EdMod:=EdR;
 Touched;
End;

Procedure EdType(Ch:Char);
Var
 S:String;
Begin
 If(EdSel)Then DelSel;
 S:=GetL(EdR);
 While Length(S)<EdC-1 do S:=S+' ';
 If(EdIns)or(EdC>Length(S))Then Begin
  If Length(S)>=255 Then Begin
   Beep;
   Exit;
  End;
  Insert(Ch,S,EdC);
 End
  Else
 S[EdC]:=Ch;
 SetL(EdR,S);
 Inc(EdC);
 EdMod:=EdR;
 Touched;
End;

Procedure EdEnter;
Var
 S,L,R:String;
 Ind:Integer;
Begin
 EdSel:=False;
 S:=GetL(EdR);
 Ind:=0;
 While(Ind<Length(S))and(S[Ind+1]=' ')do Inc(Ind);
 If Ind>=Length(S)Then Ind:=EdC-1;
 If Ind>EdC-1 Then Ind:=EdC-1;
 L:=Copy(S,1,EdC-1);
 R:=LTrim(Copy(S,EdC,255));
 If EdN>=MaxLine Then Begin
  Beep;
  Exit;
 End;
 SetL(EdR,L);
 EdMod:=EdR;
 CommitMod;
 InsLine(EdR+1,Rep(' ',Ind)+R);
 Inc(EdR);
 EdC:=Ind+1;
 If R<>''Then EdMod:=EdR;
 Touched;
End;

Procedure EdBack;
Var
 S,P:String;
Begin
 If(EdSel)Then Begin
  DelSel;
  Exit;
 End;
 If EdC>1 Then Begin
  S:=GetL(EdR);
  If EdC-1<=Length(S)Then Begin
   Delete(S,EdC-1,1);
   SetL(EdR,S);
   EdMod:=EdR;
   Touched;
  End;
  Dec(EdC);
 End
  Else
 If EdR>1 Then Begin
  CommitMod;
  P:=GetL(EdR-1);
  S:=GetL(EdR);
  If Length(P)+Length(S)>255 Then Begin
   Beep;
   Exit;
  End;
  SetL(EdR-1,P+S);
  DelLine(EdR);
  Dec(EdR);
  EdC:=Length(P)+1;
  EdMod:=EdR;
  Touched;
 End;
End;

Procedure EdDelete;
Var
 S,N:String;
Begin
 If(EdSel)Then Begin
  DelSel;
  Exit;
 End;
 S:=GetL(EdR);
 If EdC<=Length(S)Then Begin
  Delete(S,EdC,1);
  SetL(EdR,S);
  EdMod:=EdR;
  Touched;
 End
  Else
 If EdR<EdN Then Begin
  CommitMod;
  While Length(S)<EdC-1 do S:=S+' ';
  N:=GetL(EdR+1);
  If Length(S)+Length(N)>255 Then Begin
   Beep;
   Exit;
  End;
  SetL(EdR,S+N);
  DelLine(EdR+1);
  EdMod:=EdR;
  Touched;
 End;
End;

 { Ctrl+Y : la ligne passe dans le presse-papiers }
Procedure EdCutLine;Begin
 CommitMod;
 EdSel:=False;
 ClearClip;
 ClipN:=2;
 ClipL[1]:=NIL;
 ClipL[2]:=NIL;
 SetStrP(@ClipL[1],GetL(EdR));
 DelLine(EdR);
 EdC:=1;
 Touched;
End;

Function IsWordCh(C:Char):Boolean;Begin
 IsWordCh:=UpCase(C)in['A'..'Z','0'..'9','.','$','%','!','#','&','_'];
End;

Procedure EdMove(K:LongInt);
Var
 S:String;
 I:Integer;
Begin
 S:=GetL(EdR);
 Case K of
  KbUp:Dec(EdR);
  KbDown:Inc(EdR);
  KbLeft:If EdC>1 Then Dec(EdC);
  KbRight:If EdC<255 Then Inc(EdC);
  KbHome:Begin
   I:=1;
   While(I<=Length(S))and(S[I]=' ')do Inc(I);
   If(I<=Length(S))and(EdC<>I)Then EdC:=I
                              Else EdC:=1;
  End;
  KbEnd:EdC:=Length(RTrim(S))+1;
  KbPgUp:Begin
   EdR:=EdR-(EdRows-1);
   EdTop:=EdTop-(EdRows-1);
  End;
  KbPgDn:Begin
   EdR:=EdR+(EdRows-1);
   EdTop:=EdTop+(EdRows-1);
   If EdTop>EdN Then EdTop:=EdN;
  End;
  KbCHome:Begin
   EdR:=1;
   EdC:=1;
  End;
  KbCEnd:Begin
   EdR:=EdN;
   EdC:=Length(GetL(EdN))+1;
  End;
  KbCRight:Begin
   If EdC>Length(S)Then Begin
    If EdR<EdN Then Begin
     Inc(EdR);
     EdC:=1;
     S:=GetL(EdR);
     While(EdC<=Length(S))and Not IsWordCh(S[EdC])do Inc(EdC);
    End;
   End
    Else
   Begin
    While(EdC<=Length(S))and IsWordCh(S[EdC])do Inc(EdC);
    While(EdC<=Length(S))and Not IsWordCh(S[EdC])do Inc(EdC);
   End;
  End;
  KbCLeft:Begin
   If EdC>Length(S)+1 Then EdC:=Length(S)+1;
   If EdC<=1 Then Begin
    If EdR>1 Then Begin
     Dec(EdR);
     EdC:=Length(GetL(EdR))+1;
    End;
   End
    Else
   Begin
    Dec(EdC);
    While(EdC>1)and Not IsWordCh(S[EdC])do Dec(EdC);
    While(EdC>1)and IsWordCh(S[EdC-1])do Dec(EdC);
   End;
  End;
 End;
 If EdR<1 Then EdR:=1;
 If EdR>EdN Then EdR:=EdN;
 If EdTop<1 Then EdTop:=1;
End;

Function IsNavKey(K:LongInt):Boolean;Begin
 IsNavKey:=(K=KbUp)or(K=KbDown)or(K=KbLeft)or(K=KbRight)or(K=KbHome)or
  (K=KbEnd)or(K=KbPgUp)or(K=KbPgDn)or(K=KbCHome)or(K=KbCEnd)or
  (K=KbCLeft)or(K=KbCRight);
End;

Procedure EdKey(K:LongInt);
Var
 Shift:Boolean;
Begin
 Shift:=False;
 If(K>=KbShift)and(K<KbShift+512)Then Begin
  Shift:=True;
  K:=K-KbShift;
 End;
 If IsNavKey(K)Then Begin
  If(Shift)and Not(EdSel)Then Begin
   EdSel:=True;
   EdSR:=EdR;
   EdSC:=EdC;
  End;
  If Not(Shift)Then EdSel:=False;
  EdMove(K);
  If(EdSel)and(EdSR=EdR)and(EdSC=EdC)Then EdSel:=False;
  Exit;
 End;
 If(Shift)and(K=KbDel)Then Begin
  ClipCopy;
  DelSel;
  Exit;
 End;
 If(Shift)and(K=KbIns)Then Begin
  ClipPaste;
  Exit;
 End;
 Case K of
  KbCtrlIns:ClipCopy;
  KbIns:EdIns:=Not(EdIns);
  KbDel:EdDelete;
  8:EdBack;
  13:EdEnter;
  9:Begin
   EdSel:=False;
   Repeat
    EdType(' ');
   Until(EdC-1)Mod 8=0;
  End;
  25:EdCutLine;
  27:EdSel:=False;
  32..255:EdType(Chr(K));
 End;
End;

 { fenetre Immediate }
Procedure ImmKey(K:LongInt);
Var
 S:String;
 I:Integer;
Begin
 If(K>=KbShift)and(K<KbShift+512)Then K:=K-KbShift;
 S:=ImmL[ImmR];
 Case K of
  KbLeft:If ImmC>1 Then Dec(ImmC);
  KbRight:If ImmC<78 Then Inc(ImmC);
  KbHome:ImmC:=1;
  KbEnd:ImmC:=Length(S)+1;
  KbUp:If ImmR>1 Then Dec(ImmR);
  KbDown:If ImmR<ImmN Then Inc(ImmR);
  KbDel:Delete(S,ImmC,1);
  8:If ImmC>1 Then Begin
   Delete(S,ImmC-1,1);
   Dec(ImmC);
  End;
  27:Begin
   S:='';
   ImmC:=1;
  End;
  13:Begin
   ImmExec(S);
   If ImmR=ImmN Then Begin
    If ImmN>=10 Then Begin
     For I:=1 to 9 do ImmL[I]:=ImmL[I+1];
     ImmN:=9;
    End;
    Inc(ImmN);
    ImmL[ImmN]:='';
   End;
   ImmR:=ImmN;
   ImmC:=1;
   S:=ImmL[ImmR];
  End;
  32..255:If Length(S)<77 Then Begin
   While Length(S)<ImmC-1 do S:=S+' ';
   If(EdIns)Then Insert(Chr(K),S,ImmC)
            Else Begin
    If ImmC>Length(S)Then S:=S+Chr(K)
                     Else S[ImmC]:=Chr(K);
   End;
   Inc(ImmC);
  End;
 End;
 If K<>13 Then ImmL[ImmR]:=S;
 If ImmR<ImmTop Then ImmTop:=ImmR;
 If ImmR>ImmTop+1 Then ImmTop:=ImmR-1;
 If ImmTop<1 Then ImmTop:=1;
 If ImmC>Length(ImmL[ImmR])+1 Then ImmC:=Length(ImmL[ImmR])+1;
End;

 { --- recherche --- }
Function FindNextS:Boolean;
Var
 U,S:String;
 L,X,N:Integer;
Begin
 FindNextS:=False;
 If FindS=''Then Exit;
 CommitMod;
 U:=StrToUpper(FindS);
 L:=EdR;
 X:=EdC;
 For N:=0 to EdN do Begin
  S:=StrToUpper(GetL(L));
  If X<=Length(S)Then Begin
   S:=Copy(S,X,255);
   If Pos(U,S)>0 Then Begin
    X:=X+Pos(U,S)-1;
    EdSel:=True;
    EdSR:=L;
    EdSC:=X;
    EdR:=L;
    EdC:=X+Length(U);
    FocusImm:=False;
    FindNextS:=True;
    Exit;
   End;
  End;
  Inc(L);
  If L>EdN Then L:=1;
  X:=1;
 End;
End;

Procedure DoFind(Ask:Boolean);
Var
 S:String;
Begin
 If(Ask)or(FindS='')Then Begin
  S:=FindS;
  If(S='')Then S:=WordAtCursor;
  If Not InputBox('Rechercher','Texte cherch'#130' :',S,40)Then Exit;
  FindS:=S;
 End;
 If FindS=''Then Exit;
 If Not FindNextS Then MsgBox('Rechercher','Texte introuvable :|'+Copy(FindS,1,60),'OK');
End;

 { Recherche -> Modifier : avec confirmation ou partout }
Procedure DoChange;
Var
 R,Cnt,Tot,L,P:Integer;
 S,U,T:String;
Begin
 DlgBegin(6,8,15,71,'Modifier');
 AddLbl(2,2,'Rechercher :');
 AddLbl(4,2,'Remplacer par :');
 AddCtl(1,2,19,40,1,FindS);
 AddCtl(1,4,19,40,1,ChangeS);
 AddCtl(3,7,5,0,0,'V'#130'rifier');
 AddCtl(3,7,21,0,0,'Tout modifier');
 AddCtl(3,7,42,0,0,'Annuler');
 Repeat
  R:=DlgRun;
  If R=-2 Then R:=3;
 Until R<>-1;
 If(R<>3)and(R<>4)Then Exit;
 FindS:=Ctl[1].S;
 ChangeS:=Ctl[2].S;
 If FindS=''Then Exit;
 CommitMod;
 U:=StrToUpper(FindS);
 Tot:=0;
 For L:=1 to EdN do Begin
  S:=StrToUpper(GetL(L));
  While Pos(U,S)>0 do Begin
   Inc(Tot);
   Delete(S,1,Pos(U,S)+Length(U)-1);
  End;
 End;
 Cnt:=0;
 If R=4 Then Begin
  For L:=1 to EdN do Begin
   S:=GetL(L);
   T:='';
   P:=Pos(U,StrToUpper(S));
   If P=0 Then Continue;
   While P>0 do Begin
    T:=T+Copy(S,1,P-1)+ChangeS;
    Delete(S,1,P+Length(U)-1);
    Inc(Cnt);
    P:=Pos(U,StrToUpper(S));
   End;
   SetL(L,Copy(T+S,1,255));
  End;
  If Cnt>0 Then Touched;
  EdSel:=False;
 End
  Else
 While Tot>0 do Begin
  Dec(Tot);
  If Not FindNextS Then Break;
  StatusTxt:='Modifier cette occurrence ?';
  R:=MsgBox('Modifier','Remplacer cette occurrence ?','Oui|Non|Annuler');
  If R=1 Then Begin
   S:=GetL(EdR);
   SetL(EdR,Copy(Copy(S,1,EdSC-1)+ChangeS+Copy(S,EdC,255),1,255));
   EdC:=EdSC+Length(ChangeS);
   EdSel:=False;
   Inc(Cnt);
   Touched;
  End
   Else
  If R<>2 Then Break;
 End;
 StatusTxt:='';
 EdSel:=False;
 MsgBox('Modifier',IntToStr(Cnt)+' remplacement(s)','OK');
End;

 { Affichage -> SUBs : liste des procedures }
Procedure SubsDlg;
Var
 I,P,R:Integer;
 S,W:String;
Begin
 CommitMod;
 NDItem:=1;
 DItem[1]:=DispName+'  (module)';
 DIdx[1]:=1;
 For I:=1 to EdN do Begin
  S:=GetL(I);
  P:=1;
  W:=HdWord(S,P);
  If((W='SUB')or(W='FUNCTION'))and(NDItem<MaxDItem)Then Begin
   Inc(NDItem);
   S:=LTrim(Copy(S,P,255));
   If Pos('(',S)>0 Then S:=Copy(S,1,Pos('(',S)-1);
   DItem[NDItem]:='  '+RTrim(S)+' ('+W+')';
   DIdx[NDItem]:=I;
  End;
 End;
 DlgBegin(3,15,IdeRows-5,64,'SUBs');
 AddLbl(1,2,'Choisissez un module ou une proc'#130'dure :');
 AddCtl(2,3,3,44,IdeRows-14,'');
 AddCtl(3,IdeRows-10,10,0,0,'Aller');
 AddCtl(3,IdeRows-10,26,0,0,'Annuler');
 R:=DlgRun;
 If(R=-1)or(R=2)Then Begin
  I:=DIdx[Ctl[1].P];
  GoLine(I);
  EdTop:=I;
  EdFix;
 End;
End;

Procedure DoGoto;
Var
 S:String;
 N,E:Integer;
Begin
 S:=IntToStr(EdR);
 If Not InputBox('Aller '#133' la ligne','Num'#130'ro de ligne :',S,8)Then Exit;
 Val(S,N,E);
 If(E=0)and(N>=1)Then Begin
  If N>EdN Then N:=EdN;
  GoLine(N);
 End;
End;

Procedure ShowOutput;Begin
 ShowIde(False);
 FlushScreen;
 IdeGetKey;
 ShowIde(True);
End;

Procedure About;Begin
 MsgBox(#133' propos de Zero QBasic','Zero QBasic '+Version+' pour OS2-Zero|'+
  'Ce n''est pas le QBasic original de Microsoft.||'+
  'Interpr'#130'teur BASIC structur'#130' et '#130'diteur plein '#130'cran dans PM.||'+
  'Interpr'#130'teur repris de GWBASIC-0, EDI d''apr'#138's TURBOBASIC-0.|'+
  'Sylvain Maltais - Licence MIT','OK');
End;

Function QuitCheck:Boolean;Begin
 QuitCheck:=AskSave;
End;

Procedure DoCmd(C:Integer);
Var
 N:String;
Begin
 Case C of
  cmNew:If AskSave Then Begin
   ClearEditor;
   FileName:='';
   IdeTitle;
  End;
  cmOpen:If AskSave Then Begin
   N:='';
   If FileDlg('Ouvrir',False,N)Then Begin
    LoadFile(N);
    EdR:=1;EdC:=1;EdTop:=1;
   End;
  End;
  cmSave:SaveCur;
  cmSaveAs:SaveAs;
  cmPrint:PrintProg;
  cmQuit:If QuitCheck Then Terminated:=True;
  cmCut:Begin
   ClipCopy;
   DelSel;
  End;
  cmCopy:ClipCopy;
  cmPaste:ClipPaste;
  cmClear:DelSel;
  cmDelLine:EdCutLine;
  cmSelAll:Begin
   CommitMod;
   EdSel:=True;
   EdSR:=1;EdSC:=1;
   EdR:=EdN;
   EdC:=Length(GetL(EdN))+1;
   FocusImm:=False;
  End;
  cmSubs:SubsDlg;
  cmOutput:ShowOutput;
  cmFind:DoFind(True);
  cmFindNext:DoFind(False);
  cmChange:DoChange;
  cmGoto:DoGoto;
  cmStart:RunProgram(0,True);
  cmRestart:RunProgram(1,True);
  cmCont:RunProgram(0,False);
  cmStep:RunProgram(1,False);
  cmStepOver:RunProgram(2,False);
  cmTrace:Tron:=Not(Tron);
  cmBp:Bp[EdR]:=Not(Bp[EdR]);
  cmClearBp:FillChar(Bp,SizeOf(Bp),0);
  cmMono:Begin
   BwMode:=Not(BwMode);
   SetScheme;
  End;
  cmUpper:UpperKw:=Not(UpperKw);
  cmSyntax:SynHi:=Not(SynHi);
  cmHelpIdx:HelpView(1,'');
  cmHelpEd:HelpView(2,'');
  cmAbout:About;
 End;
End;

 { --- menus --- }
Function NextMenu(M,D:Integer):Integer;Begin
 Repeat
  M:=M+D;
  If M>NMenu Then M:=1;
  If M<1 Then M:=NMenu;
 Until MnVisible(M);
 NextMenu:=M;
End;

Function NextItem(M,I,D:Integer):Integer;
Var
 N:Integer;
Begin
 N:=0;
 Repeat
  I:=I+D;
  If I>MnFirst[M]+MnCount[M]-1 Then I:=MnFirst[M];
  If I<MnFirst[M]Then I:=MnFirst[M]+MnCount[M]-1;
  Inc(N);
 Until(MnText[I]<>'-')or(N>20);
 NextItem:=I;
End;

Procedure DoMenu(M:Integer;Open:Boolean);
Var
 K,I,R,C,J,Cmd:LongInt;
 Ch:Char;
Begin
 CommitMod;
 I:=MnFirst[M];
 Cmd:=0;
 StatusTxt:='F1=Aide  Entr'#130'e=Choisir  '#144'chap=Annuler  Fl'#138'ches=Autre menu ou article';
 Repeat
  DrawIde;
  DrawMenuBar(M);
  If(Open)Then DrawDrop(M,I);
  ICurVis:=False;
  Present;
  K:=IdeGetKey;
  If(K=KbWake)or(K=27)or(K=KbAltMenu)or(K=KbF10)Then Break;
  If K=KbF1 Then Begin
   HelpView(2,'');
   Break;
  End;
  If K>=KbMouse Then Begin
   R:=(K-KbMouse)Shr 8;
   C:=(K-KbMouse)And 255;
   If R=0 Then Begin
    J:=0;
    For K:=1 to NMenu do
     If(MnVisible(K))and(C>=MnX[K])and(C<MnX[K]+VisLen(MnTitle[K])+2)Then J:=K;
    If J=0 Then Break;
    M:=J;
    I:=MnFirst[M];
    Open:=True;
    Continue;
   End;
   If(Open)and(R>=2)and(R<2+MnCount[M])and(C>DropX(M))and(C<DropX(M)+DropWidth(M)+3)Then Begin
    J:=MnFirst[M]+R-2;
    If MnText[J]='-'Then Continue;
    Cmd:=MnCmd[J];
   End;
   Break;
  End;
  If K>=KbShift Then K:=K And 1023;
  Case K of
   KbLeft:Begin
    M:=NextMenu(M,-1);
    I:=MnFirst[M];
   End;
   KbRight:Begin
    M:=NextMenu(M,1);
    I:=MnFirst[M];
   End;
   KbDown:If Not(Open)Then Open:=True
                      Else I:=NextItem(M,I,1);
   KbUp:If(Open)Then I:=NextItem(M,I,-1);
   KbHome:If(Open)Then I:=MnFirst[M];
   KbEnd:If(Open)Then I:=MnFirst[M]+MnCount[M]-1;
   13:If Not(Open)Then Open:=True
       Else Begin
    Cmd:=MnCmd[I];
    Break;
   End;
   Else Begin
    Ch:=#0;
    If(K>32)and(K<256)Then Ch:=UpCase(Chr(K));
    If(K>256)and(K<256+60)Then Ch:=ScanLetter(K-256);
    If Ch<>#0 Then Begin
     If Not(Open)or(K>256)Then Begin
      For J:=1 to NMenu do
       If(MnVisible(J))and(MnKeys[J]=Ch)Then Begin
        M:=J;
        I:=MnFirst[M];
        Open:=True;
       End;
     End
      Else
     Begin
      For J:=MnFirst[M]to MnFirst[M]+MnCount[M]-1 do
       If(MnText[J]<>'-')and(MnLetter(MnText[J])=Ch)Then Cmd:=MnCmd[J];
      If Cmd<>0 Then Break;
     End;
    End;
   End;
  End;
 Until False;
 StatusTxt:='';
 If Cmd<>0 Then DoCmd(Cmd);
End;

 { clic de souris dans l'EDI }
Procedure MouseKey(K:LongInt);
Var
 R,C,M:Integer;
Begin
 R:=(K-KbMouse)Shr 8;
 C:=(K-KbMouse)And 255;
 If R=0 Then Begin
  For M:=1 to NMenu do
   If(MnVisible(M))and(C>=MnX[M])and(C<MnX[M]+VisLen(MnTitle[M])+2)Then Begin
    DoMenu(M,True);
    Exit;
   End;
  Exit;
 End;
 If(R>=EdTopRow)and(R<EdTopRow+EdRows)Then Begin
  CommitMod;
  FocusImm:=False;
  If C=79 Then Begin
   If R=EdTopRow Then EdMove(KbUp) Else
   If R=EdTopRow+EdRows-1 Then EdMove(KbDown) Else
   If R<ICurR Then EdMove(KbPgUp)
              Else EdMove(KbPgDn);
   Exit;
  End;
  EdSel:=False;
  EdR:=EdTop+R-EdTopRow;
  If EdR>EdN Then EdR:=EdN;
  If C>=1 Then EdC:=EdLeft+C-1;
  Exit;
 End;
 If Not(EditorOnly)and(R>=ImmRow)and(R<=ImmRow+1)Then Begin
  CommitMod;
  FocusImm:=True;
  If ImmTop+R-ImmRow<=ImmN Then ImmR:=ImmTop+R-ImmRow;
  If C>=1 Then ImmC:=C;
  If ImmC>Length(ImmL[ImmR])+1 Then ImmC:=Length(ImmL[ImmR])+1;
 End;
End;

 { touche dans l'EDI }
Procedure IdeKey(K:LongInt);
Var
 J:Integer;
 Ch:Char;
Begin
 If K=KbWake Then Exit;
 If K>=KbMouse Then Begin
  MouseKey(K);
  Exit;
 End;
 If(K=KbAltMenu)or(K=KbF10)Then Begin
  DoMenu(1,False);
  Exit;
 End;
 If(K>256)and(K<256+60)Then Begin
  Ch:=ScanLetter(K-256);
  If Ch<>#0 Then Begin
   For J:=1 to NMenu do
    If(MnVisible(J))and(MnKeys[J]=Ch)Then Begin
     DoMenu(J,True);
     Exit;
    End;
  End;
 End;
 Case K of
  KbF1:Begin
   CommitMod;
   HelpWord;
  End;
  KbF2:DoCmd(cmSubs);
  KbF3:DoCmd(cmFindNext);
  KbF4:If Not(EditorOnly)Then DoCmd(cmOutput);
  KbF5:If Not(EditorOnly)Then DoCmd(cmCont);
  KbSF5:If Not(EditorOnly)Then DoCmd(cmStart);
  KbF6:If Not(EditorOnly)Then Begin
   CommitMod;
   FocusImm:=Not(FocusImm);
  End;
  KbF8:If Not(EditorOnly)Then DoCmd(cmStep);
  KbSF8:If Not(EditorOnly)Then DoCmd(cmStepOver);
  KbF9:If Not(EditorOnly)Then DoCmd(cmBp);
  6:DoCmd(cmFind);
  7:DoCmd(cmGoto);
  Else Begin
   If(FocusImm)Then ImmKey(K)
               Else EdKey(K);
  End;
 End;
 If(EdMod>0)and(EdMod<>EdR)Then CommitMod;
End;

 { --- programme principal --- }
Var
 I0:Integer;
 P0,Arg0:String;
 RunArg:Boolean;

BEGIN
 KeyH:=0;KeyT:=0;PendScan:=-1;CmdH:=0;CmdT:=0;
 BwMode:=False;NoHi:=False;EditorOnly:=False;MbfMode:=False;RunArg:=False;
 IdeRows:=25;
 Arg0:='';
 { lance depuis une session OS/2 plein ecran : EDI en mode texte, sans
   fenetre de PM (comme le QBasic du DOS) }
 FsOn:=FsDetect;
 FsMine:=False;FsPalReq:=False;FsCurWant:=False;FsAltDown:=False;FsBtn:=False;
 FsMode:=-1;FsCurT:=-1;FsCx:=-1;FsCy:=-1;FsMou:=0;
 OsFrame:=0;OsClient:=0;
 For I0:=1 to ParamCount do Begin
  P0:=StrToUpper(ParamStr(I0));
  If(P0='/?')or(P0='-H')or(P0='--HELP')Then Begin
   If(FsOn)Then Begin
    FsText('Zero QBasic '+Version+#13#13+
     'QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [/PM] [[/RUN][unit'#130':][chemin]fichier]'#13#13+
     '/B : noir et blanc ; /EDITOR : '#130'diteur seul ; /G : sans effet ; /H : 50 lignes (fen'#136'tre de PM) ;'#13+
     '/MBF : MKS$, MKD$, CVS et CVD au format MBF ; /NOHI : 8 couleurs ;'#13+
     '/PM : fen'#136'tre de Presentation Manager ; /RUN : ex'#130'cuter le fichier puis revenir '#133' l''EDI.');
    Halt;
   End;
   InitBmi;
   OpenWindow;
   Dummy:=PmBox('Zero QBasic',
    'QBASIC [/B] [/EDITOR] [/G] [/H] [/MBF] [/NOHI] [[/RUN][unit'#130':][chemin]fichier]'#13#13+
    '/B : noir et blanc ; /EDITOR : '#130'diteur seul ; /G : sans effet ; /H : 50 lignes ; '+
    '/MBF : MKS$, MKD$, CVS et CVD au format MBF ; /NOHI : 8 couleurs ; '+
    '/RUN : ex'#130'cuter le fichier puis revenir '#133' l''EDI.',MB_OK Or MB_INFORMATION);
   Dummy:=WinDestroyWindow(OsFrame);
   Halt;
  End
   Else
  If P0='/B'Then BwMode:=True Else
  If(P0='/EDITOR')or(P0='/ED')Then EditorOnly:=True Else
  If P0='/G'Then Else
  If P0='/H'Then IdeRows:=50 Else
  If P0='/MBF'Then MbfMode:=True Else
  If P0='/NOHI'Then NoHi:=True Else
  If P0='/PM'Then Else
  If Copy(P0,1,4)='/RUN'Then Begin
   RunArg:=True;
   If Length(P0)>4 Then Arg0:=Copy(ParamStr(I0),5,255);
  End
   Else
  Arg0:=ParamStr(I0);
 End;
 If(EditorOnly)Then RunArg:=False;
 If(FsOn)Then IdeRows:=25;       { plein ecran : mode texte de 80 x 25 }
 If IdeRows=50 Then ICH:=8
               Else ICH:=16;
 InitBmi;
 If(FsOn)Then Begin
  FsInitTab;
  Dummy:=KKbdCtl(11,1);
  If MouOpen(0,LongInt(@FsMou))<>0 Then FsMou:=0;
 End
  Else
 OpenWindow;
 LoadFont;
 TextMode(C80);
 FileName:='';
 For I0:=1 to 10 do FunctionKeyList[I0]:='';
 FunctionKeyList[1]:='LIST ';
 FunctionKeyList[2]:='RUN'#13;
 FunctionKeyList[5]:='CONT'#13;
 ScrW:=80;
 VTop:=1;
 VBot:=25;
 GRows:=25;
 TimerInt:=1;
 FieldList:=NIL;
 EnvList:=Alloc(64*SizeOf(StrPointer));
 FillChar(EnvList^,64*SizeOf(StrPointer),0);
 EnvCnt:=0;
 InGraph:=False;
 Tron:=False;
 KeyFunction:=False;
 NumberLine:=0;
 VarList:=NIL;
 ArrList:=NIL;
 FnList:=NIL;
 ErrCode:=0;
 ForceLine:=-1;
 KeyBuf:='';
 LPCol:=0;
 POct:=4;
 PLen:=4;
 PTempo:=120;
 PStyle:=7;
 DefSeg:=0;
 For I0:=1 to MaxFile do FMode[I0]:=#0;
 ClearAll;
 Terminated:=False;
 IsAuto:=False;
 IsEdit:=False;
 Window(1,1,80,25);
  { EDI }
 SetScheme;
 FillChar(FAt,SizeOf(FAt),$FF);
 FillChar(EdL,SizeOf(EdL),0);
 FillChar(ClipL,SizeOf(ClipL),0);
 FillChar(HelpL,SizeOf(HelpL),0);
 ClipN:=0;HelpN:=0;
 EdN:=1;
 ClearEditor;
 EdIns:=True;
 UpperKw:=True;
 SynHi:=True;
 EdTopRow:=2;
 If(EditorOnly)Then EdRows:=IdeRows-4
  Else
 Begin
  EdRows:=IdeRows-6;
  ImmRow:=IdeRows-3;
 End;
 ImmN:=1;ImmR:=1;ImmC:=1;ImmTop:=1;
 ImmL[1]:='';
 FocusImm:=False;
 FindS:='';ChangeS:='';StatusTxt:='';
 IdeKeys:=True;
 IdeRun:=False;
 RunOnly:=False;
 ShowIde(True);
 IdeTitle;
 DrawIde;
 Present;
 If Arg0<>''Then Begin
  P0:=Arg0;
  If(Pos('.',P0)=0)and Not FileExists0(P0)Then P0:=P0+'.BAS';
  If FileExists0(P0)Then LoadFile(P0)
   Else
  Begin
    { fichier nouveau : l'editeur prend son nom }
   FileName:=StrToUpper(P0);
   IdeTitle;
   RunArg:=False;
  End;
 End
  Else
 Begin
   { lance sans fichier : C:\QBASIC, ou sont ranges les exemples }
  {$I-}ChDir('C:\QBASIC');{$I+}
  If IoResult<>0 Then;
 End;
 If(RunArg)and(Arg0<>'')Then Begin
  RunOnly:=True;
  RunProgram(0,True);
  RunOnly:=False;
 End;
 While Not(Terminated)do Begin
  If(PmQuitReq)Then Begin
   PmQuitReq:=False;
   If QuitCheck Then Break;
  End;
  DrawIde;
  Present;
  IdeKey(IdeGetKey);
 End;
 CloseAll;
 If(LstOpen)Then Close(Lst);
 If(FsOn)Then Begin
  { retour a CMD.EXE : mode texte, ecran efface, curseur en haut a gauche }
  If FsVgaOf(FsMode)<>0 Then FsSetMode(0);
  For I0:=0 to 79 do Begin
   TxtBuf[I0*2]:=32;
   TxtBuf[I0*2+1]:=7;
  End;
  For I0:=0 to 24 do Dummy:=VioWrtCellStr(LongInt(@TxtBuf),160,I0,0,0);
  Dummy:=VioSetCurPos(0,0,0);
  FsCurShape(1);
  If FsMou<>0 Then Dummy:=MouClose(FsMou);
 End
  Else
 Dummy:=WinDestroyWindow(OsFrame);
END.
