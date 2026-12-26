{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2022 (Corail), 2026 (OS2-Zero)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TM - Zero TeleMate, logiciel de communication par modem
                en mode texte (clone de TeleMate 4.21) : repertoire de
                numerotation, terminal ANSI/VT102/VT52/AVATAR, transferts
                XMODEM, YMODEM, ZMODEM, Kermit, ASCII, editeur, tampon de
                defilement arriere, macros, langage de script, fenetre de
                commandes, Telnet ; les transferts tournent dans un fil.
}

(* Compilation : OS2PC TM.PAS TM.EXE

  Origine : TM.PAS du depot Corail de l'auteur (Turbo Pascal, unite Crt),
  une ebauche de TeleMate : barre de menus (Fenetre, Dialogue, Terminal,
  Edition, Vue, Arriere, Macro, Options), sous-menus en francais et en
  anglais (variable LANGUAGE), ligne d'etat, fichier TM.CFG par sections
  (% COMMUNICATION, % TERMINAL...), option /ASCII128. Ce portage garde ses
  menus et sa disposition et fait tout ce qu'ils annoncent, a la maniere
  de TeleMate 4.21 de White River Software (seules les fonctions sont
  reproduites : les textes, les ecrans d'aide, les fichiers et le
  programme d'origine ne sont pas repris).

  Fenetres (Alt + premiere lettre ouvre la fenetre, une seconde fois son
  menu ; Echap la cache ; Alt+Z agrandit ; la souris deplace et
  redimensionne par le cadre) :

    - Dialogue (Alt+D) : repertoire de numerotation TM.FON (200 entrees :
      nom, numero, mot de passe, script, journal, parametres, total des
      appels, dernier appel, memo) ; Espace choisit les entrees de la liste
      d'appel, Entree compose, Ins compose l'entree tout de suite, lettres
      (recherche rapide), Gauche/Droite (colonnes cachees), F2 sauver la
      liste, F3 charger un repertoire, F4/F5 chercher, F6 modifier (boite
      de l'entree sur deux pages), F7 aller a, F8 composition manuelle, F9
      reviser le script, F10 ajouter 10 entrees, Retirer ; pendant la
      composition : essai n, temps ecoule et temps maximal (+ et -), dernier
      resultat, Espace passe a l'entree suivante, Entree arrete sans
      raccrocher (appel vocal), Echap annule, rappel automatique ;
      chaines du modem Hayes (prefixes ATDT/ATDP, suffixes, CONNECT, NO
      CARRIER, BUSY, VOICE, NO DIAL TONE, RING), vitesse lue dans
      "CONNECT 2400" ; un numero "TELNET:hote:port" ou "TCP:hote:port"
      joint un BBS par TCP/IP (TCPIP32.DLL, options Telnet) ;
    - Terminal (Alt+T) : emulations TTY, ANSI-BBS (couleurs, musique
      ANSI), VT102/VT100 (zone de defilement, jeux de caracteres
      graphiques, pave), VT52, AVATAR/0+, PRISM (traite comme ANSI) ; Pg.Prec envoie et
      Pg.Suiv recoit des fichiers, Alt+L journal, Alt+S script, Alt+N
      apprendre un script, Alt+P coller, Alt+Q citer (prefixe @>, initiales
      devinees), Alt+I image de l'ecran, Alt+Y pile de commandes, Alt+C
      clavardage (ecran partage), Alt+G mode origine, Alt+A mode reponse,
      Alt+= mode Doorway (codes de balayage), Alt+H raccrocher, Ctrl+Debut
      effacer, Ctrl+Fin signal Break, Ctrl+ImpEcr journal sur imprimante,
      ZMODEM automatique (**B00) ;
    - Edition (Alt+E) : editeur (conventions CUA et WordStar, marge,
      reformatage F9, marquer F10, copier, couper, etiqueter les noms de
      fichiers, coller, citer, ecrire dans un fichier, chercher,
      remplacer, aller a, filtre du 8e bit, retrait automatique, copie
      .BAK) ;
    - Vue (Alt+V) : visionneuse ; les lettres tapees vont au terminal ;
    - Arriere (Alt+B, 5 du pave, Ctrl+Haut) : tampon de defilement arriere
      (jusqu'a 4000 lignes), marquer, copier, citer au correspondant,
      ecrire, chercher, Arret defil. (SLK), capture (Ins), effacer ;
    - Macro (Alt+M) : touches F1 a F12 seules, avec Alt, Maj et Ctrl,
      Alt+chiffre, pave, pave Alt, table de traduction du clavier (entree
      et sortie) ; symboles ^M ^[ ~ (demi-seconde) ^# (DTR) ^% (Break) ^$
      (memo) ^& (mot de passe) ^* ^( ^) (chaines du modem) ^- (frappes
      simulees, `xxxx code de balayage) ^= (commande) ^\ (script) ;
      fichiers .MAC, .PAD et .KEY ;
    - Fenetre de commandes (Alt+R) : DIR (/W), CD, unites, CLS, COPY,
      DEL, ERASE, REN, TYPE, MOVE, MD, RD, INS/INSIDE (contenu des
      archives ZIP, ARJ, LZH, ZOO), historique de 10 commandes ; toute autre
      commande est lancee par CMD.EXE /C en parallele (sorties redirigees,
      affichees dans la fenetre) ; ;commande : sans attendre ; tout cela
      SANS INTERROMPRE un transfert en cours ;
    - Alt+J : session CMD.EXE (EXIT revient ; le transfert continue) ;
      Alt+F repertoire de fichiers ; Alt+K presse-papiers (voir,
      imprimer, etiqueter ; c'est celui du systeme) ; Imprimer un fichier
      (pendant le reste) ; Alt+X sortir ; Alt+- barre de menus et ligne
      d'etat ; F1 aide selon la fenetre et etat (nom, memo, alarme,
      tampon arriere, port, script, journal, imprimante, date, heure, en ligne,
      hors ligne) ; economiseur d'ecran ; alarmes ;
    - Options (Alt+O) : General, Souris et clavier, Composition,
      Repertoires, Terminal, Communication, Protocoles, Protocoles externes
      (8 : touche, fichiers de commandes d'envoi et de reception, nom
      demande, sequence de reception automatique), Charger, Sauver les
      fenetres, Sauver les options (TM.CFG, texte par sections, comme
      l'ebauche de Corail).

  Protocoles (Pg.Prec / Pg.Suiv, menu par lettre) : Z ZMODEM (CRC-16 et
  CRC-32, flux continu, reprise, ZRPOS, ZSKIP, lot), Y YMODEM, G YMODEM-G,
  B YMODEM en lot, X XMODEM (CRC ou somme), O XMODEM-1K, R XMODEM relache,
  T Telink, M Modem7, K Kermit (prefixes # et &, interoperable avec
  C-Kermit), A ASCII (pacing par caractere et par ligne, caractere
  d'attente, lignes vides, CR/LF), protocoles externes. Fenetre du
  transfert : fichier, taille, octets, temps, temps restant, controle,
  erreurs, CPS, messages, barre de progression, lot (total). Liste de
  fichiers @fichier.lst, jokers, repertoires multiples d'envoi (;) et de
  reception par masque (C:\DL;C:\PIC\(*.GIF,*.PCX)), nom devine.

  Langage de script (.SCR, interprete directement : pas de TMS.EXE) :
  INTEGER, STRING, expressions (+ - * / %, = <> < > <= >= ; les dates
  "MM-JJ-AA" et les heures "HH:MM:SS" se comparent dans l'ordre du
  temps), AND OR NOT, IF/ELSE/ENDIF,
  SWITCH/CASE/OTHERWISE/ENDSWITCH, WHILE/ENDWHILE, REPEAT/UNTIL, EXIT,
  PROCEDURE/ENDPROC (parametres par valeur ou par reference, variables
  locales, RETURN), #include ; variables CONNECTED, FOUND, SUCCESS,
  LOGGING, WIDTH, HEIGHT ; instructions ALARM, APPEND, AT, ATOI, CHDIR,
  CLEAR COM/KEY/TEXT, CLOSE, COMINCOUNT, COMOUTCOUNT, CONCAT, CREATE,
  DATE, DELAY, DELETE, DIAL, DOS, EXITTELEMATE, FILEEXIST, FILESIZE, GET,
  GETCH, HANGUP, IMAGE, INPUT, INPUTCH, ITOA, KEYSTROKE, LENGTH, LOADFON,
  LOADKEY, LOADMAC, LOADPAD, LOGOFF, LOGON, LOGPAUSE, LOGRESUME, OPEN,
  PRINT, PUT, QUERY, READ, READCH, RECEIVE, RENAME, SCRIPT, SEEK, SEND,
  SET, STOP, STRDEL, STRINS, STRPOS, STRSET, SUBSTR, TELL, TIME, USAGE,
  WAITFOR, WAITUNTIL, WHEN, WHENIDLE, WHEREX, WHEREY, WRITE, et les
  procedures des boites a outils (ECHO, ECHOINT, ECHOCOLOR, ECHOBKCOLOR,
  ECHOGOTOXY, ECHOCLEARSCREEN, ECHOHILITE, ECHONORMAL, ECHOREVERSE,
  ECHOBLINK, GETN, INPUTN, READN, ISALPHA, ISALNUM, ISCNTL, ISDIGIT,
  DIFFTIME, PHONESIZE, PHONEREAD, PHONEWRITE, PHONEFIND).

  Concurrence (la question "faut-il une Concurrence Pascal dans OS2PC ?") :
  non. Le noyau d'OS2-Zero preempte les fils (DosCreateThread, tranches de
  30 ms) et OS2PC sait deja tout ce qu'il faut : l'adresse d'une fonction
  (LongInt(@Fil)) et l'instruction XCHG (verrou). TeleMate se fait donc
  en quatre fils et un processus :

    1. le fil de l'interface (celui du programme) : ecran, clavier,
       souris, fenetres, emulation du terminal, composition, fenetre de
       commandes ;
    2. le pilote de ligne (LnThread) : seul a toucher l'UART (16550 de
       COM1 a COM4, 3F8h, 2F8h, 3E8h, 2E8h, par IN/OUT : le noyau ne gere
       pas leurs interruptions) ou la socket Telnet ; il remplit un anneau
       de reception de 64 Ko et vide un anneau d'emission (les deux
       anneaux sont a un producteur et un consommateur : pas de verrou ;
       les emetteurs multiples prennent un verrou XCHG) ; il lit DCD, RI
       et CTS, fait le Break et la chute de DTR, le controle de flux
       RTS/CTS et XON/XOFF, les options Telnet (IAC) ;
    3. le fil du transfert (XfThread) : les protocoles sont ecrits en
       style bloquant (attente d'un octet avec delai) et lisent l'anneau
       de reception ; l'interface ne lit que ses compteurs (taille,
       position, erreurs) ; Echap leve un drapeau d'abandon ;
    4. le fil du script (ScThread) : WAITFOR, DELAY, INPUT bloquent sans
       geler l'interface ; le terminal lui passe le texte recu par un
       anneau, il ecrit a l'ecran par un autre anneau ;
    5. les commandes externes de la fenetre de commandes : CMD.EXE /C
       lance par DosExecPgm en mode asynchrone, sortie standard redirigee
       (SetStdHandle) vers un fichier lu au fur et a mesure.

  Les fils n'utilisent que des chaines courtes et des tampons statiques
  (pas de tas) ; les fichiers des transferts passent par les fonctions du
  noyau (CreateFileA, ReadFile, WriteFile...) plutot que par l'unite
  systeme (IOResult est commun a tout le programme).

  Ports : COM1 est la console serie du noyau ; le port par defaut est
  COM2. Sans modem ni port, la connexion "Ordinateur" (cable direct) ou
  Telnet suffit. Dans QEMU, un second port serie relie a une socket joue
  le modem.

  Syntaxe :
    TM [/T] [/O] [/N] [/D] [/F] [/=repertoire] [/COMn] [/ASCII128] [script]
    TM /?      aide
    TM /TEST   essais automatiques (resultats sur COM1)
    /T terminal au demarrage, /O deja en ligne (pas d'initialisation),
    /N sans initialisation du modem, /D composer la liste d'appel
    sauvee, /F plein ecran (sans barre de menus ni ligne d'etat),
    /=NOM charger NOM.FON, /COMn port, /LOG resultats des transferts
    aussi sur COM1, script : executer NOM.SCR au demarrage. *)

Program TM;

{$R-,S-,I-}

Uses DOS;

Const
 Version='1.0';
 _French=0;_English=1;
 MaxLineLen=254;
 MaxCols=160;
 MaxRows=64;
 MaxCells=MaxCols*MaxRows;
 MaxSave=6;
 MaxCtl=64;
 MaxList=1000;
 MaxTQ=1024;
 MaxFon=200;
 MaxXf=64;
 RxSize=65536;
 TxSize=16384;
 ScSize=8192;

 ckLabel=0;ckInput=1;ckCheck=2;ckButton=3;ckList=4;ckRadio=7;ckFrame=8;
 DlgList=1000;

 kF1=$3B;kF2=$3C;kF3=$3D;kF4=$3E;kF5=$3F;kF6=$40;kF7=$41;kF8=$42;kF9=$43;kF10=$44;
 kF11=$85;kF12=$86;
 kHome=$47;kUp=$48;kPgUp=$49;kLeft=$4B;kCenter=$4C;kRight=$4D;kEnd=$4F;kDown=$50;kPgDn=$51;
 kIns=$52;kDel=$53;kShTab=$0F;
 kCtLeft=$73;kCtRight=$74;kCtEnd=$75;kCtPgDn=$76;kCtHome=$77;kCtPgUp=$84;
 kCtUp=$8D;kCtDown=$91;kCtIns=$92;kCtDel=$93;kCtPrtSc=$72;
 kAltMinus=$82;kAltEqual=$83;
 kAltAlone=$FE;kCheck=$FF;

 { fenetres }
 wDial=1;wTerm=2;wEdit=3;wView=4;wBack=5;wMacro=6;wDos=7;wXfer=8;
 wStack=9;wHelp=10;wClip=11;wFiles=12;NWin=12;

 { emulations }
 tmANSI=0;tmAVATAR=1;tmPRISM=2;tmTTY=3;tmVT52=4;tmVT102=5;

 MainMenu:Array[0..8]of String[10]=(
  #240,'Fen'#136'tre','Dialogue','Terminal','Edition','Vue','Arri'#138're','Macro','Options'
 );
 MainMenuEnglish:Array[0..8]of String[10]=(
  #240,'Window','Dial','Terminal','Edit','View','Back','Macro','Options'
 );
 { lettre Alt de chaque menu (celle de TeleMate) }
 MenuAlt:String[9]=' WDTEVBMO';

 { menus : article|touche ; '' separateur ; '!' en tete : article coche }
 SubWin:Array[0..12]of String[40]=(
  'Agrandir la fen'#136'tre|Alt-Z','D'#130'placer la fen'#136'tre|','Redimensionner la fen'#136'tre|','',
  'Fen'#136'tre de commandes|Alt-R','Aller au DOS|Alt-J','','R'#130'pertoire de fichiers|Alt-F',
  '','Presse-papiers|Alt-K','Imprimer un fichier|','','Sortir|Alt-X'
 );
 SubWinE:Array[0..12]of String[40]=(
  'Zoom window|Alt-Z','Move window|','Resize window|','',
  'DOS command|Alt-R','Jump to DOS|Alt-J','','File directory|Alt-F',
  '','Clipboard|Alt-K','Print file|','','Exit|Alt-X'
 );
 SubDial:Array[0..13]of String[40]=(
  'Sauver la liste d'#39'appel|F2','Charger un r'#130'pertoire|F3','Chercher|F4','Suivant|F5',
  'Modifier|F6','Aller '#133'|F7','Composition manuelle|F8','R'#130'viser le script|F9',
  'Ajouter des entr'#130'es|F10','Retirer l'#39'entr'#130'e|','','Raccrocher|Alt-H',
  'Apprendre un script|Alt-N','Connexion Telnet...|'
 );
 SubDialE:Array[0..13]of String[40]=(
  'Save dial list|F2','Load directory|F3','Find|F4','Next|F5',
  'Edit|F6','Goto|F7','Manual dial|F8','Revise script|F9',
  'Append entries|F10','Remove entry|','','Hang up|Alt-H',
  'Learn script|Alt-N','Telnet connection...|'
 );
 SubTerm:Array[0..19]of String[40]=(
  'Envoi un fichier|PgUp','Re'#135'oit un fichier|PgDn','Fichier journal|Alt-L','Script|Alt-S',
  'Apprendre le script|Alt-N','','Coller|Alt-P','Citer|Alt-Q','Image|Alt-I',
  'Pile de commandes|Alt-Y','','Mode de clavardage|Alt-C','Mode d'#39'origine|Alt-G',
  'Mode r'#130'ponse|Alt-A','Mode Doorway|Alt-=',
  '','Raccrocher|Alt-H','Vider le texte|c-Home','Signal Break|c-End','Journal imprimante|c-PrtSc'
 );
 SubTermE:Array[0..19]of String[40]=(
  'Send file|PgUp','Receive file|PgDn','Log session|Alt-L','Script|Alt-S',
  'Learn script|Alt-N','','Paste|Alt-P','Quote|Alt-Q','Image|Alt-I','Command stack|Alt-Y',
  '','Chat mode|Alt-C','Originate mode|Alt-G','Answer mode|Alt-A','Doorway mode|Alt-=',
  '','Hang up|Alt-H','Clear text|c-Home','Break signal|c-End','Printer log|c-PrtSc'
 );
 SubEdit:Array[0..20]of String[40]=(
  'Marquer|F10','Copier|Alt-C','Couper|Alt-U','Etiqueter|Alt-G','Coller|Alt-P',
  'Citer|Alt-Q','Ecrire|Alt-A','','Nouveau|Alt-N','Sauver|F2','Charger|F3','',
  'Chercher|F4','Suivant|F5','Remplacer|F6','Aller '#133'|F7','Filtrer|F8','Reformater|F9','',
  'Retrait automatique|','Copie de s'#130'curit'#130'|'
 );
 SubEditE:Array[0..20]of String[40]=(
  'Mark|F10','Copy|Alt-C','cUt|Alt-U','Tag|Alt-G','Paste|Alt-P',
  'Quote|Alt-Q','Write|Alt-A','','New|Alt-N','Save|F2','Load|F3','',
  'Find|F4','Next|F5','Replace|F6','Goto|F7','filter|F8','reformat|F9','',
  'Auto Indent|','Backup Source|'
 );
 SubView:Array[0..12]of String[40]=(
  'Marquer|F10','Copier|Alt-C','Etiqueter|Alt-G','Citer|Alt-Q','Ecrire|Alt-A','',
  'Nouveau|Alt-N','Charger|F3','','Chercher|F4','Suivant|F5','Aller '#133'|F7','Filtrer|F8'
 );
 SubViewE:Array[0..12]of String[40]=(
  'Mark|F10','Copy|Alt-C','Tag|Alt-G','Quote|Alt-Q','Write|Alt-A','',
  'New|Alt-N','Load|F3','','Find|F4','Next|F5','Goto|F7','filter|F8'
 );
 SubBack:Array[0..14]of String[40]=(
  'Marquer|F10','Copier|Alt-C','Couper|Alt-U','Etiqueter|Alt-G','Citer|Alt-Q','Ecrire|Alt-A','',
  'Chercher|F4','Suivant|F5','Aller '#133'|F7','Filtrer|F8','',
  'Arr'#136't d'#130'fil.|ScrLk','Capture|Ins','Effacer|Alt-N'
 );
 SubBackE:Array[0..14]of String[40]=(
  'Mark|F10','Copy|Alt-C','cUt|Alt-U','Tag|Alt-G','Quote|Alt-Q','Write|Alt-A','',
  'Find|F4','Next|F5','Goto|F7','filter|F8','',
  'Scroll Lock|ScrLk','Capture|Ins','Clear|Alt-N'
 );
 SubMacro:Array[0..14]of String[40]=(
  'Touches de fonction|','Touches Alt|','Touches Maj|','Touches Ctrl|','Alt + chiffre|',
  'Pav'#130'|','Pav'#130' Alt|','Clavier|','','Charger les macros|','Sauver les macros|',
  'Charger le pav'#130'|','Sauver le pav'#130'|','Charger le clavier|','Sauver le clavier|'
 );
 SubMacroE:Array[0..14]of String[40]=(
  'Function key|','Alt key|','Shift key|','Ctrl key|','alt Number|',
  'Keypad|','alT keypad|','Keyboard|','','Load macro|','Save macro|',
  'Load keypad|','Save keypad|','Load keyboard|','Save keyboard|'
 );
 SubOpt:Array[0..11]of String[40]=(
  'G'#130'n'#130'ral|','Souris et clavier|','Ajustement de la composition|','R'#130'pertoires|',
  'Terminal|','Communication|','Protocoles|','Protocoles externes|',
  '','Charger les options|','Sauvegarder les fen'#136'tres|','Sauvegarder les options|'
 );
 SubOptE:Array[0..11]of String[40]=(
  'General|','Mouse & keyboard|','Dial setup|','dIrectory|',
  'Terminal|','Communication|','Protocol|','External protocol|',
  '','Load options|','save Windows|','Save options|'
 );
 YMenuMax:Array[1..8]of Byte=(12,13,19,20,12,14,14,11);

 { protocoles : touche, nom }
 ProtoKeys:String[13]='ZYGBXORTMKA';
 ProtoName:Array[1..11]of String[16]=(
  'Zmodem','Ymodem','Ymodem-G','Ymodem (lot)','Xmodem','Xmodem-1K','Xmodem relach'#130,
  'Telink','Modem7','Kermit','ASCII'
 );

 BaudList:Array[0..8]of LongInt=(300,1200,2400,4800,9600,19200,38400,57600,115200);
 TermNames:Array[0..5]of String[6]=('ANSI','AVATAR','PRISM','TTY','VT52','VT102');

Type
 PLine=^String;
 TLineArr=Array[0..0]of PLine;
 PLineArr=^TLineArr;
 TXBuf=Array[0..9215]of Byte;
 TBytes=Array[0..0]of Char;
 PBytes=^TBytes;

 { tampon de texte : editeur, visionneuse, arriere, commandes, presse-papiers }
 TText=Record
  L:PLineArr;
  N,Cap:LongInt;
  Top,Left,CL,CC:LongInt;       { premiere ligne vue, colonne vue, curseur }
  MarkOn:Boolean;
  ML,MC:LongInt;                 { debut de la marque }
  Name:String;
  Modified,Filter:Boolean;
 End;

 { entree du repertoire de numerotation }
 TFon=Record
  Name:String[30];
  Phone:String[40];
  Pass:String[16];
  Script:String[12];
  LogF:String[12];
  Memo:String[30];
  Last:String[10];
  Baud,Data,Stop,Port,Prefix,Suffix,Term,Total,Tog,TagSep:LongInt;
  Parity,Proto:Char;
  Sel:Boolean;
 End;

{ ==================================================================== }
{ Services d'OS/2 et du noyau                                          }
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
Function DosCreateThread(PTid,PFn,Param,Flags,CbStack:LongInt):LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj,CbObj,Flags,PArg,PEnv,PRes,PName:LongInt):LongInt; External 'DOSCALLS';
Function DosWaitChild(Action,Option,PRes,PPid,Pid:LongInt):LongInt; External 'DOSCALLS';
Function SetStdHandle(N,H:LongInt):LongInt; External 'DOSCALLS';
Function KCreateFile(PName,Access,Share,Sec,Disp,Flags,Templ:LongInt):LongInt; External 'DOSCALLS' Name 'CreateFileA';
Function KReadFile(H,Buf,N,PRead,Ovl:LongInt):LongInt; External 'DOSCALLS' Name 'ReadFile';
Function KWriteFile(H,Buf,N,PWritten,Ovl:LongInt):LongInt; External 'DOSCALLS' Name 'WriteFile';
Function KCloseHandle(H:LongInt):LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function KSetFilePointer(H,Dist,PHigh,Method:LongInt):LongInt; External 'DOSCALLS' Name 'SetFilePointer';
Function KGetFileSize(H,PHigh:LongInt):LongInt; External 'DOSCALLS' Name 'GetFileSize';
Function KSetEndOfFile(H:LongInt):LongInt; External 'DOSCALLS' Name 'SetEndOfFile';
Function KGetFileAttr(PName:LongInt):LongInt; External 'DOSCALLS' Name 'GetFileAttributesA';
Function KDosDateTimeToFileTime(DDate,DTime,Ft:LongInt):LongInt; External 'DOSCALLS' Name 'DosDateTimeToFileTime';
Function KSetFileTime(H,PC,PA,PW:LongInt):LongInt; External 'DOSCALLS' Name 'SetFileTime';
Function sock_init:LongInt; External 'TCPIP32' Name 'sock_init';
Function socket(D,Ty,P:LongInt):LongInt; External 'TCPIP32' Name 'socket';
Function connect(S,A,L:LongInt):LongInt; External 'TCPIP32' Name 'connect';
Function send(S,B,L,F:LongInt):LongInt; External 'TCPIP32' Name 'send';
Function recv(S,B,L,F:LongInt):LongInt; External 'TCPIP32' Name 'recv';
Function soclose(S:LongInt):LongInt; External 'TCPIP32' Name 'soclose';
Function gethostbyname(P:LongInt):LongInt; External 'TCPIP32' Name 'gethostbyname';
Function inet_addr(P:LongInt):LongInt; External 'TCPIP32' Name 'inet_addr';
Function select(PS,NR,NW,NE,Tm:LongInt):LongInt; External 'TCPIP32' Name 'select';

{ ==================================================================== }
{ Variables                                                            }
{ ==================================================================== }

Var
 Language:Byte;
 ShowASCII128,TestMode,Terminated,LogToCom1:Boolean;
 I:LongInt;

 { ---- options (TM.CFG) ---- }
 { communication }
 ComPort,Baud,DataBits,StopBits:LongInt;
 Parity:String;
 ModemInit,ModemHangup,AutoAnswer,AnswerBack:String;
 { terminal }
 TermType,Connection,TagSep,QuoteMargin:LongInt;
 FlowXon,FlowRts,GuessInit,AddLF,AddCR,AutoWrap,ConfirmHang,DestBS,LocalEcho,Strip8:Boolean;
 QuotePrefix:String;
 { general }
 MenuBarOn,StatusOn,Hour24,ScrollBars,LogFilter,LogHeading,UsageLog,Music,Bell,ExtAlarm:Boolean;
 DateFmt,BackLimit,EdMargin,MsgPause,ErrPause,SaverMin,AlarmSound,AlarmTime:LongInt;
 { souris et clavier }
 MouseOn,SwapButtons,EnhancedKbd:Boolean;
 { composition }
 DialPrefix,DialSuffix,ConnStr,BusyStr:Array[1..4]of String;
 BreakStr,CancelStr:String;
 DialTime,RedialPause,RedialAttempt,CurPrefix,CurSuffix:LongInt;
 AutoBaud,AutoRedial,MultiLine:Boolean;
 { repertoires }
 DirTM,DirUp,DirDown,DirScript,DirEdit,DirView,DirWrite,DirImage,DirLog:String;
 { protocoles }
 GuessName,CheckSpace,ZRecover,ZAutoDown,ZAsciiUp,ExpandBlank:Boolean;
 KmQCtlOpt,KmMark,KmEolOpt,KmPadC,KmNPad,KmMaxPkt,Km8Q:LongInt;
 LinePace,CharPace,PaceChar,ExtPace:LongInt;
 AsUpStrip8,AsUpXlat,AsUpStripCR,AsUpStripLF,AsUpAddCR,AsUpAddLF:Boolean;
 AsDnStrip8,AsDnXlat,AsDnStripCR,AsDnStripLF,AsDnAddCR,AsDnAddLF:Boolean;
 DefProto:String;
 { protocoles externes }
 ExtName,ExtKey,ExtUp,ExtDn,ExtAuto:Array[1..8]of String;
 ExtPrompt:Array[1..8]of Boolean;
 { edition }
 AutoIndent,BackupSrc:Boolean;
 { macros (F1..F12 : 0 seule, 1 Alt, 2 Maj, 3 Ctrl ; Alt+0..9 : 4),
   pave (14 touches) et pave Alt, traduction }
 Mac:Array[0..4,1..12]of String;
 Pad,PadAlt:Array[1..20]of String;
 XlatIn,XlatOut:Array[0..255]of LongInt;
 XlatInOn,XlatOutOn:Boolean;

 { ---- etat de la communication ---- }
 Online,AnswerMode,Doorway,ChatMode,Capture,ScrollLock,PrnLog:Boolean;
 OnlineT,OfflineT:LongInt;
 CurName,CurMemo,CurPass,AlarmMsg,LogName:String;
 CurFon:LongInt;
 LogH:LongInt;  { journal : handle du noyau, -1 ferme }
 LogPaused:Boolean;
 GuessedInit:String;
 GuessedFile:String;
 SaverT:LongInt;

 { ---- ligne (pilote de ligne) ---- }
 LnKind:LongInt;               { 0 aucune, 1 UART, 2 TCP }
 LnBase,LnSock:LongInt;
 LnTelnet:Boolean;
 RxBuf:Array[0..RxSize-1]of Byte;
 RxHead,RxTail:LongInt;
 TxRing:Array[0..TxSize-1]of Byte;
 TxHead,TxTail,TxLock:LongInt;
 LnDCD,LnRI,LnCTS,LnDCDOld,LnXoff:Boolean;
 LnCmd,LnCmdArg,LnTid:LongInt;  { commandes au pilote : 1 regler, 2 DTR, 3 Break, 4 connexion TCP, 5 fermer, 9 fin }
 LnRunning:Boolean;
 LnHost:String;
 LnPort,LnErr:LongInt;
 LnIdleT,LnInCount,LnOutCount:LongInt;
 TnState,TnCmd:LongInt;
 TnSbBuf:String[40];

 { ---- transfert ---- }
 XfActive,XfAbort,XfUpload:Boolean;
 XfProtoK:Char;
 XfState:LongInt;              { 0 rien, 1 en cours, 2 reussi, 3 echec }
 XfName:String[80];
 XfNameSeq:LongInt;
 XfSize,XfPos,XfStart,XfErrors,XfFileNo,XfNFiles:LongInt;
 XfBatchTotal,XfBatchDone,XfFileStart,XfPos0:LongInt;
 XfCheck:String[12];
 XfMsg:String[70];
 XfFiles:Array[1..MaxXf]of String[127];
 XfFDate:Array[1..MaxXf]of LongInt;
 XfDownDir:String;
 XfOneName:String;
 XfTid:LongInt;
 XfEndT:LongInt;

 { ---- anneaux du script ---- }
 ScRx:Array[0..ScSize-1]of Byte;       { texte recu, pour WAITFOR et WHEN }
 ScRxHead,ScRxTail:LongInt;
 ScOut:Array[0..ScSize-1]of Byte;      { PRINT : vers le terminal }
 ScOutHead,ScOutTail:LongInt;
 ScKbd:Array[0..255]of Byte;           { INPUT : clavier }
 ScKbdHead,ScKbdTail:LongInt;
 ScRunning,ScStop,ScWantKbd:Boolean;
 ScName:String;
 ScTid:LongInt;
 ScReq,ScReqArg:LongInt;               { demande du script a l'interface }
 ScReqS,ScReqS2:String;
 ScReqDone:Boolean;
 Learning:Boolean;
 LearnName:String;
 LearnF:Text;
 LearnLine,LearnKeys:String;

 { ---- ecran ---- }
 ScrW,ScrH:LongInt;
 Scr,Shown:Array[0..MaxCells-1]of Word;
 SaveBuf:Array[0..MaxSave*MaxCells-1]of Word;
 SaveDepth:LongInt;
 CurX,CurY,ShCurX,ShCurY,ShCurKind,CurKind:LongInt;
 CurOn:Boolean;
 Dirty:Boolean;
 ModalDepth:LongInt;

 { evenements }
 EvType,EvCh,EvSc,EvSt:LongInt;
 EvMx,EvMy,EvMk:LongInt;
 MouH:LongInt;
 MouOk,MouTried,MouBtn:Boolean;
 MouRow,MouCol,LastClkT,LastClkX,LastClkY,RepT:LongInt;
 Hcon,HconT,MySes:LongInt;
 ConAtt:Boolean;
 AltWasDown,AltArmed:Boolean;
 BtnDown,ListDrag:LongInt;
 KeyQ:Array[0..255]of LongInt;          { frappes simulees (^-, KEYSTROKE) }
 KeyQHead,KeyQTail:LongInt;

 { boites }
 DlgX,DlgY,DlgW,DlgH:LongInt;
 DlgTitle:String;
 NCtl,Focus,DefBtn,DlgLinkInput:LongInt;
 CK,CX,CY,CW,CHt,CV,CP,CS:Array[0..MaxCtl-1]of LongInt;
 CT:Array[0..MaxCtl-1]of String;
 NLI:LongInt;
 LI:Array[0..MaxList-1]of String[80];
 LIDir,LISel:Array[0..MaxList-1]of Boolean;
 ListMulti:Boolean;

 { fenetres }
 WOpen,WZoom:Array[1..NWin]of Boolean;
 WX1,WY1,WX2,WY2:Array[1..NWin]of LongInt;
 ZOrd:Array[1..NWin]of LongInt;
 NZ:LongInt;
 WorkY1,WorkY2:LongInt;

 { terminal }
 TermW,TermH:LongInt;
 TCell:Array[0..MaxCells-1]of Word;
 TX,TY,TAttr,TSavX,TSavY,TSavA,TTop,TBot:LongInt;
 TEsc:LongInt;                 { etat de l'analyseur }
 TParm:Array[0..15]of LongInt;
 TNParm:LongInt;
 TPriv:Char;
 TG0,TG1,TGL:LongInt;          { VT102 : jeux de caracteres (0 ASCII, 1 graphiques) }
 TOrigin,TInsert,TWrapPend,TCurVis,TAppCur,TAppPad,TBold,TRev,TBlink:Boolean;
 TFg,TBg:LongInt;
 AvRep,AvCnt:LongInt;
 AvBuf:String[80];
 MusicS:String;
 LastLine:String;
 ChatLines:Array[0..5]of String[80];
 ChatY:LongInt;
 StackLines:Array[0..19]of String[80];
 StackN,StackSel:LongInt;
 StackCur:String;
 TermLine:String;              { ligne tapee (pile de commandes, apprentissage) }

 { textes }
 Ed,Vw,Bk,DosT,Clip:TText;
 FindStr,ReplStr:String;
 IOBuf:Array[0..32767]of Char;

 { repertoire de numerotation }
 Fon:Array[1..MaxFon]of TFon;
 NFon,FonSel,FonTop,FonCol:LongInt;
 FonName:String;
 FonFind:String;
 { composition }
 Dialing:Boolean;
 DialStage,DialAttempt,DialT0,DialLimit,DialIdx,DialCur:LongInt;
 DialList:Array[0..MaxFon]of LongInt;
 NDial:LongInt;
 DialResult,DialManual:String;
 DialRx:String;
 DialSentT:LongInt;

 { fenetre de commandes }
 DosLine:String;
 DosPos:LongInt;
 DosHist:Array[0..9]of String;
 DosNHist,DosHistI:LongInt;
 DosChildPid,DosChildH:LongInt;
 DosOutName:String;
 DosOutPos:LongInt;
 DosChildT:LongInt;
 DosPaging,DosPageN:LongInt;

 { essais }
 TQCh,TQSc,TQSt:Array[0..MaxTQ-1]of LongInt;
 TQHead,TQTail,TestOk,TestFail:LongInt;
 ClockMin:LongInt;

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

Function Z2(N:LongInt):String;Begin
 If N<10 Then Z2:='0'+IStr(N)Else Z2:=IStr(N);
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

Function Dup(C:Char;Num:LongInt):String;
Var
 S:String;
 J:LongInt;
Begin
 S:='';
 If Num>MaxLineLen Then Num:=MaxLineLen;
 For J:=1 to Num do S:=S+C;
 Dup:=S;
End;

Function StrUp(S:String):String;
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do If S[J] in['a'..'z']Then S[J]:=Chr(Ord(S[J])-32);
 StrUp:=S;
End;

Function UpC(C:Char):Char;Begin
 If C in['a'..'z']Then UpC:=Chr(Ord(C)-32) Else UpC:=C;
End;

Function TrimSp(S:String):String;Begin
 While(Length(S)>0)and(S[1]in[' ',#9])do Delete(S,1,1);
 While(Length(S)>0)and(S[Length(S)]in[' ',#9])do Delete(S,Length(S),1);
 TrimSp:=S;
End;

Function MinL(A,B:LongInt):LongInt;Begin
 If A<B Then MinL:=A Else MinL:=B;
End;

Function MaxL(A,B:LongInt):LongInt;Begin
 If A>B Then MaxL:=A Else MaxL:=B;
End;

Function SVal(S:String;Def:LongInt):LongInt;
Var
 V,E:LongInt;
Begin
 Val(TrimSp(S),V,E);
 If E<>0 Then SVal:=Def Else SVal:=V;
End;

Function BaseName(S:String):String;
Var
 J:LongInt;
Begin
 J:=Length(S);
 While(J>0)and(S[J]<>'\')and(S[J]<>'/')and(S[J]<>':')do Dec(J);
 BaseName:=Copy(S,J+1,255);
End;

Function DirOf(S:String):String;Begin
 DirOf:=Copy(S,1,Length(S)-Length(BaseName(S)));
End;

Function AddSlash(S:String):String;Begin
 If(S<>'')and(S[Length(S)]<>'\')and(S[Length(S)]<>':')Then S:=S+'\';
 AddSlash:=S;
End;

Function PosI(Sub,S:String):LongInt;Begin
 PosI:=Pos(StrUp(Sub),StrUp(S));
End;

Procedure Beep;Begin
 If Not TestMode Then DosBeep(880,30);
End;

Function WildOk(Mask,N:String):Boolean;
Var
 PM,PN,SM,SN:LongInt;
Begin
 Mask:=StrUp(Mask);N:=StrUp(N);
 If(Mask='*.*')or(Mask='*')Then Begin
  WildOk:=True;
  Exit;
 End;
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
 While(PM<=Length(Mask))and(Mask[PM]in['*','?'])do Inc(PM);
 If(PM<=Length(Mask))and(Mask[PM]='.')and(PM+1<=Length(Mask))and(Mask[PM+1]='*')Then PM:=PM+2;
 If(PM=Length(Mask))and(Mask[PM]='.')Then Inc(PM);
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
 If(Length(N)>3)and(N[Length(N)]='\')Then N:=Copy(N,1,Length(N)-1);
 If(Length(N)=2)and(N[2]=':')Then N:=N+'\';
 If(Length(N)=3)and(N[2]=':')Then Begin
  DirExists:=True;
  Exit;
 End;
 FindFirst(N,AnyFile,SR);
 DirExists:=(DosError=0)and((SR.Attr And Directory)<>0);
 FindClose(SR);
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

{ date et heure }
Function NowStr:String;
Var
 H,M,S,C:Word;
 P:String;
Begin
 GetTime(H,M,S,C);
 If Hour24 Then NowStr:=Z2(H)+':'+Z2(M)+':'+Z2(S)
  Else
 Begin
  If H>=12 Then P:='pm' Else P:='am';
  H:=H mod 12;
  If H=0 Then H:=12;
  NowStr:=IStr(H)+':'+Z2(M)+':'+Z2(S)+P;
 End;
End;

Function Time24:String;
Var
 H,M,S,C:Word;
Begin
 GetTime(H,M,S,C);
 Time24:=Z2(H)+':'+Z2(M)+':'+Z2(S);
End;

Function DateFmtStr(Y,M,D:LongInt;F:LongInt):String;
Var
 Sep:String[1];
 YY:String[2];
Begin
 YY:=Z2(Y mod 100);
 Case F div 3 of
  0:Sep:='-';
  1:Sep:='/';
  Else Sep:='.';
 End;
 Case F mod 3 of
  0:DateFmtStr:=Z2(M)+Sep+Z2(D)+Sep+YY;
  1:DateFmtStr:=Z2(D)+Sep+Z2(M)+Sep+YY;
  Else DateFmtStr:=YY+Sep+Z2(M)+Sep+Z2(D);
 End;
End;

Function TodayStr:String;
Var
 Y,M,D,W:Word;
Begin
 GetDate(Y,M,D,W);
 TodayStr:=DateFmtStr(Y,M,D,DateFmt);
End;

{ date du script : toujours MM-DD-YY }
Function ScDateStr:String;
Var
 Y,M,D,W:Word;
Begin
 GetDate(Y,M,D,W);
 ScDateStr:=DateFmtStr(Y,M,D,0);
End;

Function HMS(Ms:LongInt):String;
Var
 S:LongInt;
Begin
 If Ms<0 Then Ms:=0;
 S:=Ms div 1000;
 HMS:=Z2(S div 3600)+':'+Z2((S div 60)mod 60)+':'+Z2(S mod 60);
End;

{ jours depuis le 1er janvier 1970 }
Function DaysFrom1970(Y,M,D:LongInt):LongInt;
Const
 CumDays:Array[1..12]of LongInt=(0,31,59,90,120,151,181,212,243,273,304,334);
Var
 N:LongInt;
Begin
 N:=(Y-1970)*365+((Y-1969)div 4)+CumDays[M]+D-1;
 If(M>2)and((Y mod 4)=0)Then Inc(N);
 DaysFrom1970:=N;
End;

{ date compacte de DOS vers secondes UNIX (heure locale prise pour UTC) }
Function DosToUnix(Pk:LongInt):LongInt;
Var
 DT:DateTime;
Begin
 UnpackTime(Pk,DT);
 If DT.Year<1980 Then DT.Year:=1980;
 If(DT.Month<1)or(DT.Month>12)Then DT.Month:=1;
 If DT.Day<1 Then DT.Day:=1;
 DosToUnix:=DaysFrom1970(DT.Year,DT.Month,DT.Day)*86400+DT.Hour*3600+DT.Min*60+DT.Sec;
End;

Procedure UnixToDos(U:LongInt;Var DD,DTm:LongInt);
Var
 Days,Y,M,Dy,S:LongInt;
Begin
 Days:=U div 86400;S:=U mod 86400;
 Y:=1970;
 While Days>=DaysFrom1970(Y+1,1,1)-DaysFrom1970(Y,1,1)do Begin
  Days:=Days-(DaysFrom1970(Y+1,1,1)-DaysFrom1970(Y,1,1));
  Inc(Y);
 End;
 M:=1;
 While(M<12)and(DaysFrom1970(Y,M+1,1)-DaysFrom1970(Y,1,1)<=Days)do Inc(M);
 Dy:=Days-(DaysFrom1970(Y,M,1)-DaysFrom1970(Y,1,1))+1;
 If Y<1980 Then Begin Y:=1980;M:=1;Dy:=1;End;
 DD:=((Y-1980)shl 9)or(M shl 5)or Dy;
 DTm:=((S div 3600)shl 11)or(((S div 60)mod 60)shl 5)or((S mod 60)div 2);
End;

{ ==================================================================== }
{ Port serie COM1 (essais, /LOG)                                       }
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
{ Fichiers par le noyau (utilisables depuis les fils)                  }
{ ==================================================================== }

Function ZName(Var B:String;S:String):LongInt;Begin
 B:=S+#0;
 ZName:=LongInt(@B[1]);
End;

Function FxOpenR(N:String):LongInt;
Var
 B:String;
Begin
 FxOpenR:=KCreateFile(ZName(B,N),LongInt($80000000),1,0,3,$80,0);
End;

Function FxCreate(N:String):LongInt;
Var
 B:String;
Begin
 FxCreate:=KCreateFile(ZName(B,N),LongInt($C0000000),0,0,2,$80,0);
End;

Function FxOpenW(N:String):LongInt;
Var
 B:String;
Begin
 FxOpenW:=KCreateFile(ZName(B,N),LongInt($C0000000),0,0,3,$80,0);
End;

{ journal : ouvert ou cree, en fin de fichier }
Function FxAppend(N:String):LongInt;
Var
 B:String;
 H:LongInt;
Begin
 H:=KCreateFile(ZName(B,N),LongInt($C0000000),1,0,4,$80,0);
 If H<>-1 Then KSetFilePointer(H,0,0,2);
 FxAppend:=H;
End;

Function FxRead(H:LongInt;Var B:TXBuf;Ofs,N:LongInt):LongInt;
Var
 Got:LongInt;
Begin
 Got:=0;
 If KReadFile(H,LongInt(@B[Ofs]),N,LongInt(@Got),0)=0 Then Got:=-1;
 FxRead:=Got;
End;

Function FxWrite(H:LongInt;Var B:TXBuf;Ofs,N:LongInt):LongInt;
Var
 W:LongInt;
Begin
 W:=0;
 If N<=0 Then Begin
  FxWrite:=0;
  Exit;
 End;
 If KWriteFile(H,LongInt(@B[Ofs]),N,LongInt(@W),0)=0 Then W:=-1;
 FxWrite:=W;
End;

Procedure FxWriteStr(H:LongInt;S:String);
Var
 W:LongInt;
Begin
 If(H=-1)or(S='')Then Exit;
 W:=0;
 KWriteFile(H,LongInt(@S[1]),Length(S),LongInt(@W),0);
End;

Procedure FxSeek(H,P:LongInt);Begin
 KSetFilePointer(H,P,0,0);
End;

Function FxSize(H:LongInt):LongInt;Begin
 FxSize:=KGetFileSize(H,0);
End;

Procedure FxClose(H:LongInt);Begin
 If H<>-1 Then KCloseHandle(H);
End;

{ taille d'un fichier ou -1 }
Function FxExists(N:String):LongInt;
Var
 H,S:LongInt;
 B:String;
Begin
 FxExists:=-1;
 If KGetFileAttr(ZName(B,N))=-1 Then Exit;
 If(KGetFileAttr(ZName(B,N))and $10)<>0 Then Exit;
 H:=FxOpenR(N);
 If H=-1 Then Exit;
 S:=FxSize(H);
 FxClose(H);
 FxExists:=S;
End;

Procedure FxSetDate(H,U:LongInt);
Var
 DD,DTm:LongInt;
 Ft:Array[0..1]of LongInt;
Begin
 UnixToDos(U,DD,DTm);
 If KDosDateTimeToFileTime(DD,DTm,LongInt(@Ft))<>0 Then KSetFileTime(H,0,0,LongInt(@Ft));
End;

{ ==================================================================== }
{ Ecran : cellules en memoire, recopiees par VioWrtCellStr             }
{ ==================================================================== }

Procedure BgPump;Forward;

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

{ 0 horizontal, 1 vertical, 2..5 coins, 6 et 7 jonctions ; Dbl : double }
Function BoxCh(K:LongInt;Dbl:Boolean):Char;Begin
 If ShowASCII128 Then Begin
  Case K of
   0:BoxCh:='-';
   1:BoxCh:='|';
   Else BoxCh:='+';
  End;
 End
  Else
 If Dbl Then Case K of
  0:BoxCh:=#205;1:BoxCh:=#186;2:BoxCh:=#201;3:BoxCh:=#187;
  4:BoxCh:=#200;5:BoxCh:=#188;6:BoxCh:=#204;Else BoxCh:=#185;
 End
  Else
 Case K of
  0:BoxCh:=#196;1:BoxCh:=#179;2:BoxCh:=#218;3:BoxCh:=#191;
  4:BoxCh:=#192;5:BoxCh:=#217;6:BoxCh:=#195;Else BoxCh:=#180;
 End;
End;

Procedure Frame(X1,Y1,X2,Y2:LongInt;A:Byte;Dbl:Boolean);
Var
 J:LongInt;
Begin
 For J:=Y1+1 to Y2-1 do Begin
  PutC(X1,J,BoxCh(1,Dbl),A);PutC(X2,J,BoxCh(1,Dbl),A);
 End;
 For J:=X1+1 to X2-1 do Begin
  PutC(J,Y1,BoxCh(0,Dbl),A);PutC(J,Y2,BoxCh(0,Dbl),A);
 End;
 PutC(X1,Y1,BoxCh(2,Dbl),A);PutC(X2,Y1,BoxCh(3,Dbl),A);
 PutC(X1,Y2,BoxCh(4,Dbl),A);PutC(X2,Y2,BoxCh(5,Dbl),A);
End;

Procedure Box(X1,Y1,X2,Y2:LongInt;A:Byte);Begin
 FillR(X1,Y1,X2,Y2,' ',A);
End;

Procedure PushScr;Begin
 If SaveDepth<MaxSave Then Move(Scr[0],SaveBuf[SaveDepth*MaxCells],ScrW*ScrH*2);
 Inc(SaveDepth);
 Inc(ModalDepth);
End;

Procedure TopScr;Begin
 If(SaveDepth>0)and(SaveDepth<=MaxSave)Then Move(SaveBuf[(SaveDepth-1)*MaxCells],Scr[0],ScrW*ScrH*2);
End;

Procedure PopScr;Begin
 TopScr;
 If SaveDepth>0 Then Dec(SaveDepth);
 If ModalDepth>0 Then Dec(ModalDepth);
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
 If TestMode Then Exit;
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
 If CurOn Then K:=CurKind;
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

{ ecran a redessiner entierement (apres une session CMD.EXE) }
Procedure ForgetScreen;Begin
 FillChar(Shown,SizeOf(Shown),$FF);
 ShCurKind:=-1;
End;

{ ==================================================================== }
{ Clavier et souris                                                    }
{ ==================================================================== }

Procedure MouseOpen;
Var
 Mask:LongInt;
Begin
 If MouTried or Not MouseOn Then Exit;
 MouTried:=True;
 MouH:=0;
 If MouOpen(0,LongInt(@MouH))=0 Then Begin
  MouOk:=True;
  Mask:=$031E;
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
 MouOk:=False;MouTried:=False;
End;

Procedure TPush(Ch,Sc,St:LongInt);Begin
 If(TQTail+1)mod MaxTQ=TQHead Then Exit;
 TQCh[TQTail]:=Ch;TQSc[TQTail]:=Sc;TQSt[TQTail]:=St;
 TQTail:=(TQTail+1)mod MaxTQ;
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

{ frappe simulee (macro ^-, KEYSTROKE) : caractere, ou 256*code de
  balayage pour une touche etendue }
Procedure KeyPush(K:LongInt);Begin
 If(KeyQTail+1)and 255=KeyQHead Then Exit;
 KeyQ[KeyQTail]:=K;
 KeyQTail:=(KeyQTail+1)and 255;
End;

Function MouDecode(Fs,Tm,R,C,Sh:LongInt):Boolean;
Var
 Down:Boolean;
Begin
 MouDecode:=False;
 If R<0 Then R:=0;
 If R>ScrH-1 Then R:=ScrH-1;
 If C<0 Then C:=0;
 If C>ScrW-1 Then C:=ScrW-1;
 EvMx:=C;EvMy:=R;EvSt:=Sh and 3;
 If(Fs and $0100)<>0 Then Begin EvType:=2;EvMk:=4;MouDecode:=True;Exit;End;
 If(Fs and $0200)<>0 Then Begin EvType:=2;EvMk:=5;MouDecode:=True;Exit;End;
 If SwapButtons Then Down:=(Fs and $18)<>0 Else Down:=(Fs and $06)<>0;
 If Down and Not MouBtn Then Begin
  MouBtn:=True;MouRow:=R;MouCol:=C;
  EvType:=2;EvMk:=1;
  If(Tm-LastClkT<500)and(Tm-LastClkT>=0)and(LastClkX=C)and(LastClkY=R)Then Begin
   EvMk:=6;LastClkT:=-10000;
  End
   Else
  LastClkT:=Tm;
  LastClkX:=C;LastClkY:=R;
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
End;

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

Function ConEvent:Boolean;
Var
 Ev:Array[0..11]of Byte;
 N,Fs,Tm,R,C:LongInt;
Begin
 ConEvent:=False;
 If Not MouseOn Then Exit;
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

Var
 WaitTick:Boolean;   { WaitEvent rend EvType 0 toutes les 100 ms }

Procedure WaitEvent;
Var
 Ki:Array[0..15]of Byte;
 St,T0,K:LongInt;
 Fg,Got:Boolean;
Begin
 EvType:=0;
 T0:=KTicks;
 Repeat
  BgPump;
  Flush;
  { frappes simulees }
  If KeyQHead<>KeyQTail Then Begin
   K:=KeyQ[KeyQHead];
   KeyQHead:=(KeyQHead+1)and 255;
   EvType:=1;EvSt:=0;
   If K>=256 Then Begin
    EvCh:=0;EvSc:=(K shr 8)and 255;
    If(K and $10000)<>0 Then EvSt:=8;
   End
    Else
   Begin
    EvCh:=K;EvSc:=0;
   End;
   Exit;
  End;
  If TestMode Then Begin
   If TQHead<>TQTail Then Begin
    EvType:=1;
    EvCh:=TQCh[TQHead];EvSc:=TQSc[TQHead];EvSt:=TQSt[TQHead];
    TQHead:=(TQHead+1)mod MaxTQ;
    Exit;
   End;
   If WaitTick Then Begin
    DosSleep(10);
    Exit;
   End;
   EvType:=1;EvCh:=27;EvSc:=1;EvSt:=0;
   Exit;
  End;
  FillChar(Ki,SizeOf(Ki),0);
  KbdCharIn(LongInt(@Ki),1,0);
  If(Ki[2]and $40)<>0 Then Begin
   EvType:=1;
   EvCh:=Ki[0];EvSc:=Ki[1];EvSt:=Ki[4]+Ki[5]*256;
   If(EvCh=$E0)and(((Ki[2]and 2)<>0)or(EvSc in[$47..$53,$73..$77,$84..$93]))Then EvCh:=0;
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
   SaverT:=KTicks;
   Exit;
  End;
  Fg:=IsForeground;
  Got:=False;
  If Fg Then Begin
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
   Got:=ConEvent;
   If(Not Got)and(Hcon=0)Then MouBtn:=False;
  End;
  If Got Then Begin
   SaverT:=KTicks;
   Exit;
  End;
  If MouBtn and(KTicks-RepT>=0)Then Begin
   RepT:=KTicks+60;
   EvType:=2;EvMk:=7;EvMx:=MouCol;EvMy:=MouRow;EvSt:=KKbdCtl(0,0)and 3;
   Exit;
  End;
  If WaitTick and(KTicks-T0>=100)Then Exit;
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

{ lettre d'une touche Alt+lettre }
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

{ code de balayage d'Alt+lettre (pour les essais et les macros) }
Function AltScan(C:Char):LongInt;
Const
 L:String[26]='QWERTYUIOPASDFGHJKLZXCVBNM';
 S:Array[1..26]of Byte=(16,17,18,19,20,21,22,23,24,25,30,31,32,33,34,35,36,37,38,44,45,46,47,48,49,50);
Var
 J:LongInt;
Begin
 AltScan:=0;
 J:=Pos(UpC(C),L);
 If J>0 Then AltScan:=S[J];
End;

{ ==================================================================== }
{ Menus                                                                }
{ ==================================================================== }

Function ItemChecked(M,Y:LongInt):Boolean;Forward;
Function ItemEnabled(M,Y:LongInt):Boolean;Forward;

Function MenuName(M:LongInt):String;Begin
 If Language=_English Then MenuName:=MainMenuEnglish[M]Else MenuName:=MainMenu[M];
End;

Function ItemRaw(M,Y:LongInt):String;
Var
 E:Boolean;
Begin
 E:=Language=_English;
 ItemRaw:='';
 Case M of
  1:If E Then ItemRaw:=SubWinE[Y]Else ItemRaw:=SubWin[Y];
  2:If E Then ItemRaw:=SubDialE[Y]Else ItemRaw:=SubDial[Y];
  3:If E Then ItemRaw:=SubTermE[Y]Else ItemRaw:=SubTerm[Y];
  4:If E Then ItemRaw:=SubEditE[Y]Else ItemRaw:=SubEdit[Y];
  5:If E Then ItemRaw:=SubViewE[Y]Else ItemRaw:=SubView[Y];
  6:If E Then ItemRaw:=SubBackE[Y]Else ItemRaw:=SubBack[Y];
  7:If E Then ItemRaw:=SubMacroE[Y]Else ItemRaw:=SubMacro[Y];
  8:If E Then ItemRaw:=SubOptE[Y]Else ItemRaw:=SubOpt[Y];
 End;
End;

Function ItemName(M,Y:LongInt):String;
Var
 S:String;
Begin
 S:=ItemRaw(M,Y);
 If Pos('|',S)>0 Then S:=Copy(S,1,Pos('|',S)-1);
 ItemName:=S;
End;

Function ItemKey(M,Y:LongInt):String;
Var
 S:String;
Begin
 S:=ItemRaw(M,Y);
 If Pos('|',S)>0 Then ItemKey:=Copy(S,Pos('|',S)+1,40)Else ItemKey:='';
End;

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
  { une majuscule apres la premiere lettre (cUt, dIrectory) est la lettre choisie }
  For J:=2 to Length(S)do If(P=0)and(S[J]in['A'..'Z'])and(S[1]in['a'..'z'])and Not Used[Ord(S[J])]Then P:=J;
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
 X:=0;
 For K:=0 to M-1 do X:=X+Length(MenuName(K))+2;
 MenuTitleX:=X;
End;

Function MenuInnerW(M:LongInt):LongInt;
Var
 W,Y,L:LongInt;
Begin
 W:=12;
 For Y:=0 to YMenuMax[M]do Begin
  L:=Length(ItemName(M,Y))+4;
  If ItemKey(M,Y)<>''Then L:=L+Length(ItemKey(M,Y))+2;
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

Procedure ShowMenuBar(Sel:LongInt);
Var
 K,X:LongInt;
 A:Byte;
 S:String;
Begin
 Box(0,0,ScrW-1,0,$70);
 For K:=0 to 8 do Begin
  X:=MenuTitleX(K);
  S:=' '+MenuName(K)+' ';
  If K=Sel Then A:=$0F Else A:=$70;
  PutS(X,0,S,A);
  If(K>0)and(K<>Sel)Then Begin
   { lettre Alt de TeleMate en surbrillance si elle est dans le titre }
   If Pos(MenuAlt[K+1],StrUp(MenuName(K)))>0 Then
    PutC(X+Pos(MenuAlt[K+1],StrUp(MenuName(K))),0,S[Pos(MenuAlt[K+1],StrUp(MenuName(K)))+1],$74);
  End;
 End;
 S:=NowStr;
 PutS(ScrW-Length(S)-1,0,S,$70);
End;

Procedure SubMenuItem(M,Y,Sel:LongInt);
Var
 X,W,P:LongInt;
 S,Key:String;
 A:Byte;
 En:Boolean;
Begin
 X:=MenuBoxX(M);W:=MenuInnerW(M);
 S:=ItemName(M,Y);
 If S=''Then Begin
  PutC(X,2+Y,BoxCh(6,False),$70);
  PutS(X+1,2+Y,Dup(BoxCh(0,False),W),$70);
  PutC(X+W+1,2+Y,BoxCh(7,False),$70);
  Exit;
 End;
 En:=ItemEnabled(M,Y);
 If Y=Sel Then A:=$0F Else If En Then A:=$70 Else A:=$78;
 Key:=ItemKey(M,Y);
 If ItemChecked(M,Y)Then PutS(X+1,2+Y,' '+#251+PadRight(S,W-2),A)
                    Else PutS(X+1,2+Y,'  '+PadRight(S,W-2),A);
 If Key<>''Then PutS(X+W-Length(Key),2+Y,Key,A);
 P:=HotPos(M,Y);
 If En and(P>0)and(Y<>Sel)Then PutC(X+2+P,2+Y,S[P],$74);
End;

Procedure ShowSubMenu(M,Sel:LongInt);
Var
 X,W,Y:LongInt;
Begin
 X:=MenuBoxX(M);W:=MenuInnerW(M);
 Box(X,1,X+W+1,3+YMenuMax[M],$70);
 Frame(X,1,X+W+1,3+YMenuMax[M],$70,False);
 For Y:=0 to YMenuMax[M]do SubMenuItem(M,Y,Sel);
 { ombre }
 For Y:=2 to 4+YMenuMax[M]do PutC(X+W+2,Y,Chr(Scr[Y*ScrW+X+W+2]and 255),$08);
 For Y:=X+1 to X+W+2 do PutC(Y,4+YMenuMax[M],Chr(Scr[(4+YMenuMax[M])*ScrW+Y]and 255),$08);
End;

Function MenuAtX(X:LongInt):LongInt;
Var
 K,X0:LongInt;
Begin
 MenuAtX:=-1;
 For K:=0 to 8 do Begin
  X0:=MenuTitleX(K);
  If(X>=X0)and(X<X0+Length(MenuName(K))+2)Then MenuAtX:=K;
 End;
End;

Function MenuByLetter(C:Char):LongInt;
Var
 K:LongInt;
Begin
 MenuByLetter:=0;
 For K:=1 to 8 do If MenuAlt[K+1]=C Then MenuByLetter:=K;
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
 Until(ItemName(M,Y)<>'')or(K>30);
 NextItem:=Y;
End;

{ menu ouvert : rend menu * 100 + article, ou 0 }
Function RunMenu(M:LongInt):LongInt;
Var
 Y,R,K,X0,W:LongInt;
 Done:Boolean;
 C:Char;
Begin
 R:=0;Done:=False;
 Y:=0;
 If M<1 Then M:=1;
 PushScr;
 Repeat
  TopScr;
  ShowMenuBar(M);
  ShowSubMenu(M,Y);
  CurOn:=False;
  WaitEvent;
  If EvType=1 Then Begin
   If EvCh=0 Then Begin
    C:=#0;
    If KAlt Then C:=AltLetter;
    If(C<>#0)and(MenuByLetter(C)>0)Then Begin
     M:=MenuByLetter(C);Y:=0;
    End
     Else
    Case EvSc of
     kAltAlone,kF10:Done:=True;
     kLeft:Begin
      If M>1 Then Dec(M)Else M:=8;
      Y:=0;
     End;
     kRight:Begin
      If M<8 Then Inc(M)Else M:=1;
      Y:=0;
     End;
     kUp:Y:=NextItem(M,Y,-1);
     kDown:Y:=NextItem(M,Y,1);
     kHome:Y:=0;
     kEnd:Y:=YMenuMax[M];
     kCheck:Done:=True;
    End;
   End
    Else
   Case EvCh of
    27:Done:=True;
    13:If ItemEnabled(M,Y)Then Begin
     R:=M*100+Y;Done:=True;
    End
     Else
    Beep;
    Else Begin
     C:=UpC(Chr(EvCh));
     For K:=0 to YMenuMax[M]do Begin
      If(HotPos(M,K)>0)and(UpC(ItemName(M,K)[HotPos(M,K)])=C)and ItemEnabled(M,K)Then Begin
       R:=M*100+K;Done:=True;
      End;
     End;
    End;
   End;
  End
   Else
  If(EvType=2)and(EvMk in[1,2,3,6])Then Begin
   X0:=MenuBoxX(M);W:=MenuInnerW(M);
   If EvMy=0 Then Begin
    K:=MenuAtX(EvMx);
    If K=0 Then Begin
     If EvMk in[1,6]Then Begin R:=-1;Done:=True;End;
    End
     Else
    If K>0 Then Begin
     If EvMk in[1,6]Then Begin
      If K=M Then Done:=True Else Begin M:=K;Y:=0;End;
     End
      Else
     If(EvMk=2)and(K<>M)Then Begin M:=K;Y:=0;End;
    End
     Else
    If EvMk in[1,6]Then Done:=True;
   End
    Else
   If(EvMx>X0)and(EvMx<X0+W+1)and(EvMy>=2)and(EvMy<=2+YMenuMax[M])Then Begin
    If ItemName(M,EvMy-2)<>''Then Y:=EvMy-2;
    If(EvMk=3)and ItemEnabled(M,Y)and(ItemName(M,EvMy-2)<>'')Then Begin
     R:=M*100+Y;Done:=True;
    End;
   End
    Else
   If(EvMx>=X0)and(EvMx<=X0+W+1)and(EvMy>=1)and(EvMy<=3+YMenuMax[M])Then Begin
   End
    Else
   If EvMk in[1,6]Then Done:=True;
  End;
 Until Done;
 PopScr;
 RunMenu:=R;
End;

{ ==================================================================== }
{ Boites de dialogue                                                   }
{ ==================================================================== }

Procedure TestCheck(Id:LongInt);Forward;

Procedure DlgInit(Title:String;W,H:LongInt);Begin
 DlgTitle:=Title;
 If W>ScrW-2 Then W:=ScrW-2;
 If H>ScrH-2 Then H:=ScrH-2;
 DlgW:=W;DlgH:=H;
 DlgX:=(ScrW-W)div 2;
 DlgY:=(ScrH-H)div 2;
 NCtl:=0;Focus:=-1;DefBtn:=-1;DlgLinkInput:=-1;
 ListMulti:=False;
End;

Function AddCtl(Kind,X,Y,W:LongInt;Text:String):LongInt;Begin
 AddCtl:=-1;
 If NCtl>=MaxCtl Then Exit;
 CK[NCtl]:=Kind;CX[NCtl]:=X;CY[NCtl]:=Y;CW[NCtl]:=W;CHt[NCtl]:=1;
 CT[NCtl]:=Text;CV[NCtl]:=0;CP[NCtl]:=Length(Text);CS[NCtl]:=0;
 If(Focus<0)and(Kind in[ckInput,ckCheck,ckButton,ckList,ckRadio])Then Focus:=NCtl;
 If(Kind=ckButton)and(DefBtn<0)Then DefBtn:=NCtl;
 AddCtl:=NCtl;
 Inc(NCtl);
End;

{ champ avec son etiquette }
Function AddField(X,Y,LW,W:LongInt;Lbl,V:String):LongInt;Begin
 AddCtl(ckLabel,X,Y,LW,Lbl);
 AddField:=AddCtl(ckInput,X+LW,Y,W,V);
End;

Function AddCheck(X,Y:LongInt;Lbl:String;V:Boolean):LongInt;
Var
 K:LongInt;
Begin
 K:=AddCtl(ckCheck,X,Y,Length(Lbl)+4,Lbl);
 If V Then CV[K]:=1;
 AddCheck:=K;
End;

{ groupe de boutons radio (textes separes par |), Sel : choisi (0..) ;
  rend le premier controle }
Function AddRadios(X,Y,G:LongInt;S:String;Sel:LongInt):LongInt;
Var
 J,N,First:LongInt;
Begin
 N:=0;First:=-1;
 While S<>''do Begin
  J:=Pos('|',S);
  If J=0 Then J:=Length(S)+1;
  I:=AddCtl(ckRadio,X,Y+N,J+3,Copy(S,1,J-1));
  If First<0 Then First:=I;
  CS[I]:=G;
  If N=Sel Then CV[I]:=1;
  Delete(S,1,J);
  Inc(N);
 End;
 AddRadios:=First;
End;

{ numero du bouton radio choisi dans le groupe qui commence a First }
Function RadioVal(First:LongInt):LongInt;
Var
 K:LongInt;
Begin
 RadioVal:=0;
 K:=First;
 While(K<NCtl)and(CK[K]=ckRadio)and(CS[K]=CS[First])do Begin
  If CV[K]<>0 Then RadioVal:=K-First;
  Inc(K);
 End;
End;

Procedure AddGroup(X,Y,W,H:LongInt;Title:String);
Var
 K:LongInt;
Begin
 K:=AddCtl(ckFrame,X,Y,W,Title);
 CHt[K]:=H;
End;

Function ButtonText(K:LongInt):String;Begin
 ButtonText:='< '+CT[K]+' >';
End;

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

Procedure DrawDlg;
Var
 K,J,X,Y,W,L,Top:LongInt;
 S:String;
 A:Byte;
Begin
 TopScr;
 Box(DlgX,DlgY,DlgX+DlgW-1,DlgY+DlgH-1,$70);
 Frame(DlgX,DlgY,DlgX+DlgW-1,DlgY+DlgH-1,$70,True);
 If DlgTitle<>''Then Begin
  S:=' '+DlgTitle+' ';
  PutS(DlgX+(DlgW-Length(S))div 2,DlgY,S,$70);
 End;
 CurOn:=False;
 For K:=0 to NCtl-1 do Begin
  X:=DlgX+CX[K];Y:=DlgY+CY[K];W:=CW[K];
  Case CK[K]of
   ckFrame:Begin
    Frame(X,Y,X+W-1,Y+CHt[K]-1,$70,False);
    If CT[K]<>''Then PutS(X+2,Y,' '+CT[K]+' ',$70);
   End;
   ckLabel:PutS(X,Y,Copy(CT[K],1,W),$70);
   ckInput:Begin
    If CP[K]<CS[K]Then CS[K]:=CP[K];
    If CP[K]>CS[K]+W-1 Then CS[K]:=CP[K]-W+1;
    PutS(X,Y,PadRight(Copy(CT[K],CS[K]+1,W),W),$1F);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+CP[K]-CS[K];CurY:=Y;
    End;
   End;
   ckCheck,ckRadio:Begin
    If CK[K]=ckCheck Then Begin
     If CV[K]<>0 Then S:='[X] ' Else S:='[ ] ';
    End
     Else
    If CV[K]<>0 Then S:='(*) ' Else S:='( ) ';
    If K=Focus Then A:=$7F Else A:=$70;
    PutS(X,Y,S,$70);
    PutS(X+4,Y,CT[K],A);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+1;CurY:=Y;
    End;
   End;
   ckButton:Begin
    If K=Focus Then A:=$2F Else A:=$20;
    PutS(X,Y,ButtonText(K),A);
    PutC(X+Length(ButtonText(K)),Y,#220,$70);
    If K=Focus Then Begin
     CurOn:=True;CurX:=X+2;CurY:=Y;
    End;
   End;
   ckList:Begin
    Frame(X-1,Y-1,X+W,Y+CHt[K],$70,False);
    Top:=CS[K];
    If CV[K]<Top Then Top:=CV[K];
    If CV[K]>=Top+CHt[K]Then Top:=CV[K]-CHt[K]+1;
    If Top<0 Then Top:=0;
    CS[K]:=Top;
    For J:=0 to CHt[K]-1 do Begin
     L:=Top+J;
     If L<NLI Then S:=LI[L] Else S:='';
     If ListMulti and(L<NLI)Then Begin
      If LISel[L]Then S:=#251+S Else S:=' '+S;
     End;
     If(L=CV[K])and(L<NLI)Then Begin
      If K=Focus Then A:=$1F Else A:=$0F;
     End
      Else
     A:=$70;
     PutS(X,Y+J,PadRight(' '+Copy(S,1,W-1),W),A);
    End;
   End;
  End;
 End;
 CurKind:=1;
End;

Function Focusable(K:LongInt):Boolean;Begin
 Focusable:=CK[K]in[ckInput,ckCheck,ckButton,ckList,ckRadio];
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
 If(DlgLinkInput>=0)and(CV[K]>=0)and(CV[K]<NLI)and Not LIDir[CV[K]]and Not ListMulti Then Begin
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

Function CtlAt(X,Y:LongInt):LongInt;
Var
 K,X0,Y0,W:LongInt;
Begin
 CtlAt:=-1;
 For K:=0 to NCtl-1 do If Focusable(K)Then Begin
  X0:=DlgX+CX[K];Y0:=DlgY+CY[K];
  Case CK[K]of
   ckCheck,ckRadio:W:=4+Length(CT[K]);
   ckButton:W:=Length(ButtonText(K));
   Else W:=CW[K];
  End;
  If(Y>=Y0)and(Y<Y0+CHt[K])and(X>=X0)and(X<X0+W)Then CtlAt:=K;
 End;
End;

Procedure DlgMouse(Var R:LongInt;Var Done:Boolean);
Var
 K,J,X0:LongInt;
Begin
 Case EvMk of
  1,6:Begin
   BtnDown:=-1;ListDrag:=-1;
   K:=CtlAt(EvMx,EvMy);
   If K<0 Then Exit;
   Focus:=K;
   X0:=DlgX+CX[K];
   Case CK[K]of
    ckButton:BtnDown:=K;
    ckCheck:CV[K]:=1-CV[K];
    ckRadio:RadioSet(K);
    ckInput:CP[K]:=MinL(Length(CT[K]),CS[K]+EvMx-X0);
    ckList:Begin
     J:=CS[K]+EvMy-DlgY-CY[K];
     If J<NLI Then Begin
      CV[K]:=J;
      If ListMulti and KShift Then LISel[J]:=Not LISel[J];
      ListChanged(K);
      ListDrag:=K;
      If EvMk=6 Then Begin
       R:=DlgList;Done:=True;
      End;
     End;
    End;
   End;
  End;
  3:Begin
   If(BtnDown>=0)and(CtlAt(EvMx,EvMy)=BtnDown)Then Begin
    R:=BtnDown;Done:=True;
   End;
   BtnDown:=-1;ListDrag:=-1;
  End;
  4,5:Begin
   K:=Focus;
   If K>=0 Then If CK[K]=ckList Then Begin
    If EvMk=4 Then CV[K]:=MaxL(0,CV[K]-3)Else CV[K]:=MaxL(0,MinL(NLI-1,CV[K]+3));
    ListChanged(K);
   End;
  End;
 End;
End;

{ rend le numero du bouton, DlgList ou -1 (Echap) }
Function DlgRun:LongInt;
Var
 R,K,J,FocusOld:LongInt;
 Done,Fresh:Boolean;
 C:Char;
Begin
 R:=-1;Done:=False;
 { comme une zone de saisie d'OS/2 : le texte propose est remplace par la
   premiere lettre tapee apres l'arrivee dans la zone }
 Fresh:=True;FocusOld:=Focus;
 BtnDown:=-1;ListDrag:=-1;
 PushScr;
 Repeat
  DrawDlg;
  WaitEvent;
  If Focus<>FocusOld Then Begin Fresh:=True;FocusOld:=Focus;End;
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
      kCtLeft:Begin CT[K]:='';CP[K]:=0;End;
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
     If Fresh Then Begin CT[K]:='';CP[K]:=0;End;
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
    If(EvCh=32)and ListMulti Then Begin
     If(CV[K]>=0)and(CV[K]<NLI)and Not LIDir[CV[K]]Then LISel[CV[K]]:=Not LISel[CV[K]];
     If CV[K]<NLI-1 Then Inc(CV[K]);
    End
     Else
    If EvCh>32 Then Begin
     C:=UpC(Chr(EvCh));
     For J:=NLI-1 downto 0 do If(Length(LI[J])>0)and(UpC(LI[J][1])=C)Then CV[K]:=J;
     ListChanged(K);
    End;
    ckCheck:If EvCh=32 Then CV[K]:=1-CV[K] Else
            If(EvCh=0)and(EvSc in[kUp,kLeft])Then FocusMove(-1)Else
            If(EvCh=0)and(EvSc in[kDown,kRight])Then FocusMove(1);
    ckRadio:If EvCh=32 Then RadioSet(K) Else
            If(EvCh=0)and(EvSc in[kUp,kLeft])Then FocusMove(-1)Else
            If(EvCh=0)and(EvSc in[kDown,kRight])Then FocusMove(1);
    ckButton:If EvCh=32 Then Begin
     R:=K;Done:=True;
    End
     Else
    If(EvCh=0)and(EvSc in[kLeft,kUp])Then FocusMove(-1)Else
    If(EvCh=0)and(EvSc in[kRight,kDown])Then FocusMove(1)Else
    If EvCh>32 Then Begin
     C:=UpC(Chr(EvCh));
     For J:=0 to NCtl-1 do If(CK[J]=ckButton)and(UpC(CT[J][1])=C)Then Begin
      R:=J;Done:=True;
     End;
    End;
   End;
  End
   Else
  If EvType=2 Then DlgMouse(R,Done);
  If(EvType=1)or(EvType=2)Then Fresh:=False;
 Until Done;
 PopScr;
 CurOn:=False;
 DlgRun:=R;
End;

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
 If TestMode Then Begin
  LogCom('  (message : '+L1+' '+L2+')');
  Exit;
 End;
 MsgBox('Zero TeleMate',L1,L2,'OK');
End;

Function YesNo(L1,L2:String):Boolean;Begin
 YesNo:=MsgBox('Zero TeleMate',L1,L2,T('Oui|Non','Yes|No'))=0;
End;

{ question d'une ligne : rend False si Echap }
Function AskStr(Title,Lbl:String;Var S:String;W:LongInt):Boolean;
Var
 K,R:LongInt;
Begin
 AskStr:=False;
 DlgInit(Title,W+Length(Lbl)+8,7);
 K:=AddField(3,2,Length(Lbl)+1,W,Lbl,S);
 AddButtons(4,T('OK|Annuler','OK|Cancel'));
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 S:=CT[K];
 AskStr:=True;
End;

Procedure SortList(A,Z:LongInt);
Var
 J,K:LongInt;
 S:String;
 D:Boolean;
Begin
 For J:=A+1 to Z do Begin
  S:=LI[J];D:=LIDir[J];
  K:=J-1;
  While(K>=A)and(StrUp(LI[K])>StrUp(S))do Begin
   LI[K+1]:=LI[K];LIDir[K+1]:=LIDir[K];
   Dec(K);
  End;
  LI[K+1]:=S;LIDir[K+1]:=D;
 End;
End;

Procedure FillFiles(Dir,Mask:String;AllInfo:Boolean);
Var
 SR:SearchRec;
 N:String;
 FirstDir,FirstFile:LongInt;
 DT:DateTime;
Begin
 NLI:=0;
 Dir:=AddSlash(Dir);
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
   If AllInfo Then Begin
    UnpackTime(SR.Time,DT);
    { taille, temps de transfert a la vitesse courante, date }
    N:=PadRight(N,14)+PadLeft(IStr(SR.Size),10)+'  '+HMS((SR.Size*10000)div MaxL(Baud,300))+'  '+
       DateFmtStr(DT.Year,DT.Month,DT.Day,DateFmt)+' '+Z2(DT.Hour)+':'+Z2(DT.Min);
   End;
   LI[NLI]:=N;LIDir[NLI]:=False;Inc(NLI);
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 SortList(FirstFile,NLI-1);
 FillChar(LISel,SizeOf(LISel),0);
End;

Function ListName(J:LongInt):String;
Var
 S:String;
Begin
 S:=LI[J];
 If Pos(' ',S)>0 Then S:=Copy(S,1,Pos(' ',S)-1);
 ListName:=S;
End;

{ boite des fichiers (Alt+F) : rend le nom complet (ou plusieurs noms
  separes par des espaces si Multi) ; Mask : masque de depart }
Function FileDialog(Title:String;Var Name:String;ForSave,Multi:Boolean;Mask:String):Boolean;
Var
 S,D:String;
 FIn,FList,R,J,KAll:LongInt;
 Ok,AllInfo:Boolean;
Begin
 FileDialog:=False;
 If Mask=''Then Mask:='*.*';
 If ForSave Then S:=BaseName(Name)Else S:=Mask;
 AllInfo:=False;
 Repeat
  D:=CurDir;
  FillFiles(D,Mask,AllInfo);
  DlgInit(Title,70,MinL(21,ScrH-2));
  ListMulti:=Multi;
  FIn:=AddField(2,2,17,48,T('Nom du fichier :','File name:'),S);
  AddCtl(ckLabel,2,3,64,Copy(D,1,64));
  KAll:=AddCheck(2,4,T('Afficher toutes les informations','Display all information'),AllInfo);
  FList:=AddCtl(ckList,3,6,63,'');
  CHt[FList]:=DlgH-10;
  If Not Multi Then DlgLinkInput:=FIn;
  AddButtons(DlgH-2,T('OK|Annuler','OK|Cancel'));
  Focus:=FIn;
  R:=DlgRun;
  If(R<0)or(R=NCtl-1)Then Exit;
  If(CV[KAll]<>0)<>AllInfo Then Begin
   AllInfo:=CV[KAll]<>0;
   S:=CT[FIn];
   Continue;
  End;
  If R=DlgList Then Begin
   If(CV[FList]>=0)and(CV[FList]<NLI)Then Begin
    If LIDir[CV[FList]]Then Begin
     ChangeDir(LI[CV[FList]],Ok);
     S:=Mask;
    End
     Else
    Begin
     Name:=FExpand(ListName(CV[FList]));
     If Multi Then Begin
      Name:='';
      For J:=0 to NLI-1 do If LISel[J]and(Length(Name)<200)Then Name:=Name+FExpand(ListName(J))+' ';
      If Name=''Then Name:=FExpand(ListName(CV[FList]));
     End;
     FileDialog:=True;
     Exit;
    End;
   End;
  End
   Else
  Begin
   S:=TrimSp(CT[FIn]);
   { plusieurs noms tapes, separes par des espaces }
   If Multi and(Pos(' ',S)>0)and Not HasWild(S)Then Begin
    Name:=S;
    FileDialog:=True;
    Exit;
   End;
   If Multi Then Begin
    Name:='';
    For J:=0 to NLI-1 do If LISel[J]and(Length(Name)<200)Then Name:=Name+FExpand(ListName(J))+' ';
    If Name<>''Then Begin
     FileDialog:=True;
     Exit;
    End;
   End;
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
{ Pilote de ligne : UART 16550 scrute ou socket Telnet (un fil)        }
{ ==================================================================== }

Function PortIn(P:LongInt):LongInt;
Var
 V:LongInt;
Begin
 V:=0;
 asm
   mov edx,P
   xor eax,eax
   in al,dx
   mov V,eax
 end;
 PortIn:=V;
End;

Procedure PortOut(P,V:LongInt);Begin
 asm
   mov edx,P
   mov eax,V
   out dx,al
 end;
End;

{ verrou : XCHG est atomique (verrouille par le processeur) }
Function TryLock(P:LongInt):Boolean;
Var
 R:LongInt;
Begin
 asm
   mov edx,P
   mov eax,1
   xchg eax,[edx]
   mov R,eax
 end;
 TryLock:=R=0;
End;

Procedure Lock(Var L:LongInt);Begin
 While Not TryLock(LongInt(@L))do DosSleep(0);
End;

Procedure Unlock(Var L:LongInt);Begin
 L:=0;
End;

Function ComBase(N:LongInt):LongInt;Begin
 Case N of
  1:ComBase:=$3F8;
  2:ComBase:=$2F8;
  3:ComBase:=$3E8;
  4:ComBase:=$2E8;
  Else ComBase:=0;
 End;
End;

Function UartProbe(B:LongInt):Boolean;
Var
 R1,R2:Boolean;
Begin
 PortOut(B+7,$5A);R1:=PortIn(B+7)=$5A;
 PortOut(B+7,$A5);R2:=PortIn(B+7)=$A5;
 UartProbe:=R1 and R2 and(PortIn(B+5)<>$FF);
End;

{ vitesse, bits de donnees, parite (N, E, O, M, S), bits d'arret }
Procedure UartSetup(B:LongInt);
Var
 D,L,N:LongInt;
Begin
 If Baud<50 Then Baud:=2400;
 D:=115200 div Baud;
 If D<1 Then D:=1;
 L:=(DataBits-5)and 3;
 If StopBits=2 Then L:=L or 4;
 Case UpC(Parity[1])of
  'O':L:=L or $08;
  'E':L:=L or $18;
  'M':L:=L or $28;
  'S':L:=L or $38;
 End;
 PortOut(B+1,0);
 PortOut(B+3,$80);
 PortOut(B,D and 255);
 PortOut(B+1,(D shr 8)and 255);
 PortOut(B+3,L);
 PortOut(B+2,$C7);
 PortOut(B+4,3);    { DTR et RTS, pas d'interruption (OUT2 a 0) }
 N:=0;
 While((PortIn(B+5)and 1)<>0)and(N<4096)do Begin
  PortIn(B);
  Inc(N);
 End;
End;

Function RxCount:LongInt;Begin
 RxCount:=(RxHead-RxTail)and(RxSize-1);
End;

Function TxCount:LongInt;Begin
 TxCount:=(TxHead-TxTail)and(TxSize-1);
End;

Procedure RxPush(C:LongInt);
Var
 H:LongInt;
Begin
 H:=(RxHead+1)and(RxSize-1);
 If H=RxTail Then Exit;
 RxBuf[RxHead]:=C;
 RxHead:=H;
 Inc(LnInCount);
End;

{ octet a emettre (n'importe quel fil) ; False si l'anneau est plein }
Function TxTry(C:LongInt):Boolean;
Var
 H:LongInt;
Begin
 TxTry:=False;
 Lock(TxLock);
 H:=(TxHead+1)and(TxSize-1);
 If H<>TxTail Then Begin
  TxRing[TxHead]:=C;
  TxHead:=H;
  TxTry:=True;
 End;
 Unlock(TxLock);
End;

{ ---- options Telnet (RFC 854) ---- }
Procedure TnSend3(A,B,C:LongInt);
Var
 Buf:Array[0..2]of Byte;
Begin
 Buf[0]:=A;Buf[1]:=B;Buf[2]:=C;
 send(LnSock,LongInt(@Buf),3,0);
End;

Procedure TnSendRaw(S:String);Begin
 If S<>''Then send(LnSock,LongInt(@S[1]),Length(S),0);
End;

Procedure TnOption(Cmd,Opt:LongInt);Begin
 Case Cmd of
  251:Begin { WILL }
   If Opt in[0,1,3]Then TnSend3(255,253,Opt)Else TnSend3(255,254,Opt);
  End;
  252:TnSend3(255,254,Opt); { WONT -> DONT }
  253:Begin { DO }
   If Opt in[0,3,24,31]Then Begin
    TnSend3(255,251,Opt);
    If Opt=31 Then TnSendRaw(#255#250#31#0+Chr(TermW)+#0+Chr(TermH)+#255#240);
   End
    Else
   TnSend3(255,252,Opt);
  End;
  254:TnSend3(255,252,Opt);
 End;
End;

Procedure TnSub;Begin
 { SB TERMINAL-TYPE SEND -> IS nom }
 If(Length(TnSbBuf)>=2)and(TnSbBuf[1]=#24)and(TnSbBuf[2]=#1)Then
  TnSendRaw(#255#250#24#0+TermNames[TermType]+#255#240);
End;

Procedure TnByte(C:LongInt);Begin
 Case TnState of
  0:If(C=255)and LnTelnet Then TnState:=1 Else RxPush(C);
  1:Case C of
   255:Begin RxPush(255);TnState:=0;End;
   251..254:Begin TnCmd:=C;TnState:=2;End;
   250:Begin TnSbBuf:='';TnState:=3;End;
   Else TnState:=0;
  End;
  2:Begin TnOption(TnCmd,C);TnState:=0;End;
  3:If C=255 Then TnState:=4 Else If Length(TnSbBuf)<40 Then TnSbBuf:=TnSbBuf+Chr(C);
  4:If C=240 Then Begin TnSub;TnState:=0;End Else TnState:=3;
 End;
End;

Procedure LnDrop;Begin
 If LnKind=2 Then Begin
  If LnSock>=0 Then soclose(LnSock);
  LnSock:=-1;
  LnKind:=0;
  LnDCD:=False;
 End;
End;

Procedure LnConnectTcp;
Var
 A:Array[0..15]of Byte;
 Hb:String;
 IP,R:LongInt;
Begin
 LnErr:=0;
 If sock_init<>0 Then Begin LnErr:=1;Exit;End;
 Hb:=LnHost+#0;
 IP:=inet_addr(LongInt(@Hb[1]));
 If(IP=-1)or(IP=0)Then Begin
  R:=gethostbyname(LongInt(@Hb[1]));
  If R=0 Then Begin LnErr:=2;Exit;End;
  asm
    mov eax,R
    mov eax,[eax+16]
    mov eax,[eax]
    mov eax,[eax]
    mov IP,eax
  end;
 End;
 LnSock:=socket(2,1,0);
 If LnSock=-1 Then Begin LnErr:=3;Exit;End;
 FillChar(A,SizeOf(A),0);
 A[0]:=16;A[1]:=2;A[2]:=(LnPort shr 8)and 255;A[3]:=LnPort and 255;
 Move(IP,A[4],4);
 If connect(LnSock,LongInt(@A),16)<>0 Then Begin
  soclose(LnSock);LnSock:=-1;
  LnErr:=4;
  Exit;
 End;
 TnState:=0;
 LnKind:=2;
 LnDCD:=True;
 If LnTelnet Then Begin
  TnSend3(255,251,24);
  TnSend3(255,251,31);
  TnSend3(255,253,3);
  TnSend3(255,253,1);
 End;
End;

{ commandes de l'interface au pilote }
Procedure LnDoCmd;
Var
 B,T0:LongInt;
Begin
 Case LnCmd of
  1:Begin { ouvrir ou regler le port }
   LnDrop;
   B:=ComBase(ComPort);
   If(B<>0)and UartProbe(B)Then Begin
    LnBase:=B;
    UartSetup(B);
    LnKind:=1;
    LnErr:=0;
   End
    Else
   Begin
    LnKind:=0;LnErr:=5;
   End;
  End;
  2:If LnKind=1 Then Begin { chute de DTR (une seconde) }
   PortOut(LnBase+4,2);
   DosSleep(1000);
   PortOut(LnBase+4,3);
  End
   Else
  LnDrop;
  3:If LnKind=1 Then Begin { Break : 300 ms }
   B:=PortIn(LnBase+3);
   PortOut(LnBase+3,B or $40);
   DosSleep(300);
   PortOut(LnBase+3,B and $BF);
  End
   Else
  If LnKind=2 Then TnSend3(255,243,0);
  4:Begin { connexion TCP }
   LnConnectTcp;
   If LnErr<>0 Then Begin
    { revenir au port serie }
    B:=ComBase(ComPort);
    If(B<>0)and UartProbe(B)Then Begin LnBase:=B;LnKind:=1;End;
   End;
  End;
  5:LnDrop;
  7:Begin LnDrop;LnKind:=0;End; { liberer le port (protocole externe) }
  6:Begin { vider les anneaux }
   T0:=0;
   RxTail:=RxHead;
   If T0=0 Then;
  End;
 End;
 LnCmd:=0;
End;

Function LnUartPoll:LongInt;
Var
 B,L,M,C,K,N:LongInt;
Begin
 B:=LnBase;K:=0;
 M:=PortIn(B+6);
 LnCTS:=(M and $10)<>0;
 LnRI:=(M and $40)<>0;
 LnDCD:=(M and $80)<>0;
 Repeat
  L:=PortIn(B+5);
  If(L and 1)=0 Then Break;
  If((RxHead+1)and(RxSize-1))=RxTail Then Break;
  C:=PortIn(B);
  If FlowXon and Not XfActive and((C=17)or(C=19))Then LnXoff:=C=19
   Else
  RxPush(C);
  Inc(K);
 Until K>=4096;
 { RTS : on retient le correspondant quand l'anneau est presque plein }
 If FlowRts Then Begin
  If RxCount>RxSize-4096 Then PortOut(B+4,1)Else PortOut(B+4,3);
 End;
 If((L and $20)<>0)and(TxHead<>TxTail)and((Not FlowRts)or LnCTS)and Not LnXoff Then Begin
  N:=0;
  While(N<16)and(TxHead<>TxTail)do Begin
   PortOut(B,TxRing[TxTail]);
   TxTail:=(TxTail+1)and(TxSize-1);
   Inc(N);Inc(LnOutCount);
  End;
  K:=K+N;
 End;
 LnUartPoll:=K;
End;

Function LnTcpPoll:LongInt;
Var
 Fs:Array[0..0]of LongInt;
 Buf:Array[0..4095]of Byte;
 Out:Array[0..2047]of Byte;
 R,N,J,K,C:LongInt;
Begin
 K:=0;
 Fs[0]:=LnSock;
 If RxCount<RxSize-8192 Then Begin
  R:=select(LongInt(@Fs),1,0,0,0);
  If R<0 Then Begin LnDrop;LnTcpPoll:=0;Exit;End;
  If R>0 Then Begin
   N:=recv(LnSock,LongInt(@Buf),4096,0);
   If N<=0 Then Begin
    LnDrop;
    LnTcpPoll:=0;
    Exit;
   End;
   For J:=0 to N-1 do TnByte(Buf[J]);
   K:=N;
  End;
 End;
 N:=0;
 While(TxHead<>TxTail)and(N<2040)do Begin
  C:=TxRing[TxTail];
  TxTail:=(TxTail+1)and(TxSize-1);
  Out[N]:=C;Inc(N);
  If LnTelnet and(C=255)Then Begin Out[N]:=255;Inc(N);End;
 End;
 If N>0 Then Begin
  J:=0;
  While J<N do Begin
   R:=send(LnSock,LongInt(@Out[J]),N-J,0);
   If R<=0 Then Begin LnDrop;Break;End;
   J:=J+R;
  End;
  LnOutCount:=LnOutCount+N;
  K:=K+N;
 End;
 LnTcpPoll:=K;
End;

Function LnThread(Arg:LongInt):LongInt;
Var
 Idle,K:LongInt;
Begin
 Idle:=0;
 LnRunning:=True;
 While LnCmd<>9 do Begin
  If LnCmd<>0 Then LnDoCmd;
  K:=0;
  If LnKind=1 Then K:=LnUartPoll Else
  If LnKind=2 Then K:=LnTcpPoll Else
  TxTail:=TxHead;
  If K>0 Then Idle:=0 Else Inc(Idle);
  If Idle>40 Then DosSleep(10)Else DosSleep(0);
 End;
 LnDrop;
 LnRunning:=False;
 LnThread:=0;
End;

{ demande au pilote et attente de son execution }
Procedure LnRequest(C:LongInt);
Var
 T0:LongInt;
Begin
 If Not LnRunning Then Begin
  LnCmd:=C;
  LnDoCmd;
  Exit;
 End;
 LnCmd:=C;
 T0:=KTicks;
 While(LnCmd<>0)and(KTicks-T0<30000)do DosSleep(10);
End;

{ ---- emission depuis l'interface ---- }
Procedure ComPut(C:LongInt);
Var
 T0:LongInt;
Begin
 T0:=KTicks;
 While Not TxTry(C and 255)do Begin
  If KTicks-T0>3000 Then Exit;
  DosSleep(10);
 End;
End;

Procedure ComPutS(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do ComPut(Ord(S[J]));
End;

{ ==================================================================== }
{ Interface des protocoles (fil du transfert)                          }
{ ==================================================================== }

Function XfTicks:LongInt;Begin
 XfTicks:=KTicks;
End;

Procedure XfSleep(Ms:LongInt);Begin
 DosSleep(Ms);
End;

Function XfGet(Ms:LongInt):LongInt;
Var
 T0,N,C:LongInt;
Begin
 N:=0;T0:=KTicks;
 Repeat
  If RxHead<>RxTail Then Begin
   C:=RxBuf[RxTail];
   RxTail:=(RxTail+1)and(RxSize-1);
   XfGet:=C;
   Exit;
  End;
  If XfAbort Then Begin
   XfGet:=-2;
   Exit;
  End;
  If KTicks-T0>=Ms Then Begin
   XfGet:=-1;
   Exit;
  End;
  Inc(N);
  If N<30 Then DosSleep(0)Else DosSleep(10);
 Until False;
End;

Procedure XfPut(B:LongInt);
Var
 N:LongInt;
Begin
 N:=0;
 While Not TxTry(B and 255)do Begin
  If XfAbort and(N>300)Then Exit;
  Inc(N);
  If N<30 Then DosSleep(0)Else DosSleep(10);
 End;
End;

Procedure XfPutBuf(Var B:TXBuf;Ofs,N:LongInt);
Var
 J:LongInt;
Begin
 For J:=Ofs to Ofs+N-1 do XfPut(B[J]);
End;

{ attendre que l'anneau d'emission soit vide (delai selon la vitesse) }
Procedure XfFlushTx;
Var
 T0,Lim,N:LongInt;
Begin
 T0:=KTicks;N:=0;
 Lim:=2000+(TxCount*10000)div MaxL(Baud,300);
 While(TxHead<>TxTail)and(KTicks-T0<Lim)and(LnKind<>0)do Begin
  If XfAbort and(KTicks-T0>500)Then Exit;
  Inc(N);
  If N<30 Then DosSleep(0)Else DosSleep(10);
 End;
End;

Procedure XfSetFile(N:String;S:LongInt);Begin
 XfName:=N;XfSize:=S;XfPos:=0;XfPos0:=0;
 XfFileStart:=KTicks;
 Inc(XfNameSeq);
End;

Procedure XfSetPos(P:LongInt);Begin
 If(XfPos=0)and(P>16384)Then XfPos0:=P;
 XfPos:=P;
End;

Procedure XfNote(S:String);Begin
 XfMsg:=S;
 If LogToCom1 Then LogCom('TM: '+S);
End;

Procedure XfErr(S:String);Begin
 Inc(XfErrors);
 XfMsg:=S;
 If LogToCom1 Then LogCom('TM: erreur : '+S);
End;

Procedure XfSetCheck(S:String);Begin
 XfCheck:=S;
End;

Procedure UsageLine(S:String);Forward;

Procedure XfDone(K:LongInt);
Var
 Cps,Dt:LongInt;
Begin
 If XfSize>0 Then XfBatchDone:=XfBatchDone+XfSize Else XfBatchDone:=XfBatchDone+XfPos;
 Dt:=KTicks-XfFileStart;
 If Dt<1 Then Dt:=1;
 Cps:=((XfPos-XfPos0)*1000)div Dt;
 If XfUpload Then UsageLine(T('Envoi ','Upload ')+XfProtoK+' '+XfName+' '+IStr(XfPos)+' '+IStr(Cps)+' cps')
             Else UsageLine(T('R'#130'ception ','Download ')+XfProtoK+' '+XfName+' '+IStr(XfPos)+' '+IStr(Cps)+' cps');
 If Not XfUpload Then GuessedFile:=XfName;
 If LogToCom1 Then LogCom('TM: fichier '+IStr(K)+' '+XfName+' '+IStr(XfPos)+' octets');
End;

{ ==================================================================== }
{ Protocoles de transfert : XMODEM, XMODEM-1K, XMODEM relache, Telink, }
{ Modem7, YMODEM, YMODEM-G, ZMODEM, Kermit, ASCII                      }
{ (executes par le fil du transfert ; tampons statiques, pas de tas)   }
{ ==================================================================== }

Const
 cSOH=1;cSTX=2;cEOT=4;cACK=6;cNAK=21;cCAN=24;cSUB=26;
 { ZMODEM }
 ZPAD=42;ZDLE=24;ZDLEE=88;ZBIN=65;ZHEX=66;ZBIN32=67;
 ZRQINIT=0;ZRINIT=1;ZSINIT=2;ZACK=3;ZFILE=4;ZSKIP=5;ZNAK=6;ZABORT=7;
 ZFIN=8;ZRPOS=9;ZDATA=10;ZEOF=11;ZFERR=12;ZCRC=13;ZCHALLENGE=14;
 ZCOMPL=15;ZCAN=16;ZFREECNT=17;ZCOMMAND=18;ZSTDERR=19;
 ZCRCE=104;ZCRCG=105;ZCRCQ=106;ZCRCW=107;ZRUB0=108;ZRUB1=109;
 CANFDX=1;CANOVIO=2;CANFC32=32;ESCCTL=64;
 { resultats internes de la lecture ZMODEM }
 zTIMEOUT=-1;zABORTED=-2;zERROR=-3;zCANCEL=-4;zGOTFRAME=256;


Var
 Crc16Tab:Array[0..255]of LongInt;
 Crc32Tab:Array[0..255]of LongInt;
 XBuf,XBuf2:TXBuf;          { tampons du fil du transfert }
 ZHdr:Array[0..4]of LongInt;  { type et ZP0..ZP3 du dernier en-tete recu }
 ZTx32,ZRx32:Boolean;       { CRC-32 a l'emission, en-tete recu en CRC-32 }
 ZCtlEsc:Boolean;           { echapper tous les caracteres de controle }
 ZRxLen:LongInt;            { longueur du dernier sous-paquet recu }
 ZLastSent:LongInt;
 ZRxBufSize:LongInt;        { tampon du recepteur (0 : flux continu) }
 ZCanCount:LongInt;

Procedure CrcInit;
Var
 I,J,C:LongInt;
Begin
 For I:=0 to 255 do Begin
  C:=I shl 8;
  For J:=1 to 8 do
   If(C and $8000)<>0 Then C:=((C shl 1)xor $1021)and $FFFF
                      Else C:=(C shl 1)and $FFFF;
  Crc16Tab[I]:=C;
 End;
 For I:=0 to 255 do Begin
  C:=I;
  For J:=1 to 8 do
   If(C and 1)<>0 Then C:=((C shr 1)and $7FFFFFFF)xor LongInt($EDB88320)
                  Else C:=(C shr 1)and $7FFFFFFF;
  Crc32Tab[I]:=C;
 End;
End;

Function Crc16Upd(Crc,B:LongInt):LongInt;Begin
 Crc16Upd:=(Crc16Tab[((Crc shr 8)xor B)and 255]xor(Crc shl 8))and $FFFF;
End;

Function Crc32Upd(Crc,B:LongInt):LongInt;Begin
 Crc32Upd:=Crc32Tab[(Crc xor B)and 255]xor((Crc shr 8)and $00FFFFFF);
End;

Function Crc16Buf(Var B:TXBuf;Ofs,N:LongInt):LongInt;
Var
 I,C:LongInt;
Begin
 C:=0;
 For I:=Ofs to Ofs+N-1 do C:=Crc16Upd(C,B[I]);
 Crc16Buf:=C;
End;

Function Oct(N:LongInt):String;
Var
 S:String;
Begin
 S:='';
 Repeat
  S:=Chr(48+(N and 7))+S;
  N:=(N shr 3)and $1FFFFFFF;
 Until N=0;
 Oct:=S;
End;

Function DecS(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 DecS:=S;
End;

{ nom sans chemin }
Function XfBase(S:String):String;
Var
 J:LongInt;
Begin
 J:=Length(S);
 While(J>0)and(S[J]<>'\')and(S[J]<>'/')and(S[J]<>':')do Dec(J);
 XfBase:=Copy(S,J+1,255);
End;

{ nom de fichier recu : sans chemin, caracteres interdits remplaces }
Function XfSafeName(S:String):String;
Var
 J:LongInt;
Begin
 S:=XfBase(S);
 For J:=1 to Length(S)do
  If(S[J]<' ')or(S[J]in['*','?','"','<','>','|'])Then S[J]:='_';
 If S=''Then S:='RECU.DAT';
 XfSafeName:=S;
End;

{ fichier recu : repertoire de reception ; si le nom existe deja (sans
  reprise), un nom libre NOM.1, NOM.2... (comme l'original : renommer
  plutot qu'ecraser) }
{ masque * et ? (sans distinction de casse : arguments deja en majuscules) }
Function WildMatch(M,N:String):Boolean;
Var
 PM,PN,SM,SN:LongInt;
Begin
 PM:=1;PN:=1;SM:=0;SN:=0;
 While PN<=Length(N)do Begin
  If(PM<=Length(M))and((M[PM]='?')or(M[PM]=N[PN]))Then Begin Inc(PM);Inc(PN);End
   Else
  If(PM<=Length(M))and(M[PM]='*')Then Begin SM:=PM;SN:=PN;Inc(PM);End
   Else
  If SM>0 Then Begin PM:=SM+1;Inc(SN);PN:=SN;End
   Else
  Begin WildMatch:=False;Exit;End;
 End;
 While(PM<=Length(M))and(M[PM]='*')do Inc(PM);
 WildMatch:=PM>Length(M);
End;

{ repertoire de reception : XfDownDir est une liste separee par des ';',
  dont les entrees "rep\(*.GIF,*.PCX)" recoivent les fichiers de ces
  masques ; les autres vont dans la premiere entree sans masque }
Function XfPickDir(Name:String):String;
Var
 L,E,M,Def,R:String;
 J:LongInt;
Begin
 L:=XfDownDir+';';Def:='';R:='';
 While(L<>'')and(R='')do Begin
  J:=Pos(';',L);E:=Copy(L,1,J-1);Delete(L,1,J);
  J:=Pos('(',E);
  If J=0 Then Begin If Def=''Then Def:=E;End
   Else
  Begin
   M:=Copy(E,J+1,255);E:=Copy(E,1,J-1);
   If(M<>'')and(M[Length(M)]=')')Then M:=Copy(M,1,Length(M)-1);
   M:=M+',';
   While(M<>'')and(R='')do Begin
    J:=Pos(',',M);
    If WildMatch(StrUp(Copy(M,1,J-1)),StrUp(Name))Then R:=E;
    Delete(M,1,J);
   End;
  End;
 End;
 If R=''Then R:=Def;
 XfPickDir:=R;
End;

Function XfDestName(S:String;Rename:Boolean):String;
Var
 D,B,E,N:String;
 J,K:LongInt;
Begin
 D:=XfPickDir(XfSafeName(S));
 If(D<>'')and(D[Length(D)]<>'\')and(D[Length(D)]<>'/')Then D:=D+'\';
 N:=D+XfSafeName(S);
 If Rename and(FxExists(N)>=0)Then Begin
  B:=XfSafeName(S);E:='';
  J:=Length(B);
  While(J>0)and(B[J]<>'.')do Dec(J);
  If J>0 Then Begin
   E:=Copy(B,J,255);B:=Copy(B,1,J-1);
  End;
  K:=1;
  Repeat
   N:=D+B+'.'+Copy(DecS(K),1,3);
   If(K>=10)and(Length(B)>7)Then N:=D+Copy(B,1,7)+'.'+DecS(K);
   Inc(K);
  Until(FxExists(N)<0)or(K>999);
  If E<>''Then;
 End;
 XfDestName:=N;
End;

{ ==================================================================== }
{ Ligne : lectures avec delai                                          }
{ ==================================================================== }

{ octet suivant (attente Ms millisecondes) : -1 delai, -2 abandon }
Function XGet(Ms:LongInt):LongInt;Begin
 If XfAbort Then XGet:=-2 Else XGet:=XfGet(Ms);
End;

Procedure XPurge(Ms:LongInt);Begin
 While XfGet(Ms)>=0 do;
End;

Procedure XSendCan;
Var
 J:LongInt;
Begin
 For J:=1 to 8 do XfPut(cCAN);
 For J:=1 to 8 do XfPut(8);
 XfFlushTx;
End;

{ ==================================================================== }
{ XMODEM, XMODEM-1K, XMODEM relache, Telink, YMODEM, YMODEM-G          }
{ ==================================================================== }

{ envoi d'un bloc : Num, Len (128 ou 1024), donnees dans XBuf[3..] ;
  Crc : CRC-16 sinon somme }
Procedure XmPutBlock(Num,Len:LongInt;Crc:Boolean);
Var
 J,S:LongInt;
Begin
 If Len=1024 Then XBuf[0]:=cSTX Else XBuf[0]:=cSOH;
 XBuf[1]:=Num and 255;
 XBuf[2]:=255-(Num and 255);
 If Crc Then Begin
  S:=Crc16Buf(XBuf,3,Len);
  XBuf[3+Len]:=(S shr 8)and 255;
  XBuf[4+Len]:=S and 255;
  XfPutBuf(XBuf,0,Len+5);
 End
  Else
 Begin
  S:=0;
  For J:=3 to 2+Len do S:=S+XBuf[J];
  XBuf[3+Len]:=S and 255;
  XfPutBuf(XBuf,0,Len+4);
 End;
End;

{ attente du caractere de depart du recepteur : 'C' (CRC), NAK (somme)
  ou 'G' (YMODEM-G) ; rend le caractere ou -1 }
Function XmWaitStart(Secs:LongInt):LongInt;
Var
 C,T0,Cans:LongInt;
Begin
 XmWaitStart:=-1;
 T0:=XfTicks;Cans:=0;
 Repeat
  C:=XGet(1000);
  If C=-2 Then Exit;
  If(C=Ord('C'))or(C=cNAK)or(C=Ord('G'))Then Begin
   XmWaitStart:=C;
   Exit;
  End;
  If C=cCAN Then Begin
   Inc(Cans);
   If Cans>=2 Then Begin
    XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
    Exit;
   End;
  End
   Else
  If C>=0 Then Cans:=0;
 Until XfTicks-T0>Secs*1000;
 XfNote(T('Le correspondant ne r'#130'pond pas','No response from remote'));
End;

{ envoi d'un bloc avec attente de l'ACK (10 essais) ; rend True si accepte }
Function XmSendAck(Num,Len:LongInt;Crc,Relax:Boolean):Boolean;
Var
 Tries,C,Cans,Tmo:LongInt;
Begin
 XmSendAck:=False;
 Tmo:=10000;
 If Relax Then Tmo:=20000;
 For Tries:=1 to 10 do Begin
  XmPutBlock(Num,Len,Crc);
  Cans:=0;
  Repeat
   C:=XGet(Tmo);
   If C=-2 Then Exit;
   If C=cACK Then Begin
    XmSendAck:=True;
    Exit;
   End;
   If C=cCAN Then Begin
    Inc(Cans);
    If Cans>=2 Then Begin
     XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
     Exit;
    End;
   End;
  Until(C=cNAK)or(C=-1)or(C=Ord('C'));
  XfErr(T('Bloc ','Block ')+DecS(Num)+T(' refus'#130,' rejected'));
 End;
End;

{ EOT : jusqu'a 10 fois, jusqu'a l'ACK }
Function XmSendEot:Boolean;
Var
 Tries,C:LongInt;
Begin
 XmSendEot:=False;
 For Tries:=1 to 10 do Begin
  XfPut(cEOT);
  XfFlushTx;
  Repeat
   C:=XGet(5000);
   If C=-2 Then Exit;
   If C=cACK Then Begin
    XmSendEot:=True;
    Exit;
   End;
  Until(C=cNAK)or(C=-1)or(C=cCAN);
  If C=cCAN Then Exit;
 End;
End;

{ YMODEM : bloc 0 (nom, taille, date) ; Name='' : fin du lot }
Procedure YmHeader(Name:String;Size,UDate:LongInt);
Var
 S:String;
 J,P:LongInt;
Begin
 FillChar(XBuf,140,0);
 P:=3;
 If Name<>''Then Begin
  For J:=1 to Length(Name)do Begin
   XBuf[P]:=Ord(Name[J]);Inc(P);
  End;
  Inc(P);   { #0 }
  S:=DecS(Size)+' '+Oct(UDate)+' 100644 0';
  For J:=1 to Length(S)do Begin
   XBuf[P]:=Ord(S[J]);Inc(P);
  End;
 End;
End;

{ envoi d'un fichier par XMODEM (Mode : 0 XMODEM, 1 XMODEM-1K, 2 relache,
  3 Telink, 4 YMODEM (donnees seulement, apres le bloc 0), 5 YMODEM-G) }
Function XmSendFile(Name:String;Mode:LongInt;Crc:Boolean):Boolean;
Var
 H,N,Num,Len,Pos,Size:LongInt;
 Ok,G:Boolean;
Begin
 XmSendFile:=False;
 H:=FxOpenR(Name);
 If H<0 Then Begin
  XfNote(T('Fichier introuvable : ','File not found: ')+Name);
  Exit;
 End;
 Size:=FxSize(H);
 G:=Mode=5;
 Num:=1;Pos:=0;Ok:=True;
 While Ok do Begin
  If(Mode in[1,4,5])and(Size-Pos>768)and Crc Then Len:=1024 Else Len:=128;
  N:=FxRead(H,XBuf,3,Len);
  If N<=0 Then Break;
  While N<Len do Begin
   XBuf[3+N]:=cSUB;Inc(N);
  End;
  If G Then Begin
   XmPutBlock(Num,Len,True);
   If XfAbort Then Ok:=False;
   { YMODEM-G : un CAN du recepteur arrete tout }
   If XfGet(0)=cCAN Then Ok:=False;
  End
   Else
  Ok:=XmSendAck(Num,Len,Crc,Mode=2);
  If Ok Then Begin
   Pos:=Pos+Len;
   If Pos>Size Then Pos:=Size;
   XfSetPos(Pos);
   Num:=(Num+1)and 255;
  End;
 End;
 FxClose(H);
 If Not Ok Then Begin
  XSendCan;
  Exit;
 End;
 If G Then XfFlushTx;
 XmSendFile:=XmSendEot;
End;

{ XMODEM (et variantes) : envoi d'un fichier unique }
Function XmSend(Name:String;Mode:LongInt):Boolean;
Var
 C,J,Size:LongInt;
 Crc:Boolean;
 S:String;
Begin
 XmSend:=False;
 Size:=FxExists(Name);
 XfSetFile(Name,Size);
 C:=XmWaitStart(60);
 If C<0 Then Exit;
 Crc:=C<>cNAK;
 If Crc Then XfSetCheck('CRC-16')Else XfSetCheck(T('Somme','Checksum'));
 If Mode=3 Then Begin
  { Telink : bloc 0 (taille, date et nom de fichier, logiciel) }
  FillChar(XBuf,140,0);
  XBuf[3]:=Size and 255;XBuf[4]:=(Size shr 8)and 255;
  XBuf[5]:=(Size shr 16)and 255;XBuf[6]:=(Size shr 24)and 255;
  S:=XfBase(Name);
  For J:=1 to Length(S)do If J<=16 Then XBuf[10+J]:=Ord(S[J]);
  S:='Zero TeleMate';
  For J:=1 to Length(S)do XBuf[28+J]:=Ord(S[J]);
  XmPutBlock(0,128,False);
  C:=XGet(10000);
  If C<>cACK Then XfErr(T('Bloc Telink refus'#130,'Telink block rejected'));
 End;
 XmSend:=XmSendFile(Name,Mode,Crc);
End;

{ reception d'un bloc ; rend 1..2 (SOH/STX) avec Num et Len, cEOT, -1
  delai, -2 abandon, -3 erreur (CRC, numero), -4 annule }
Function XmGetBlock(Crc:Boolean;Tmo:LongInt;Var Num,Len:LongInt):LongInt;
Var
 C,J,S,N2,Got:LongInt;
Begin
 XmGetBlock:=-1;
 C:=XGet(Tmo);
 If C<0 Then Begin
  XmGetBlock:=C;
  Exit;
 End;
 If C=cEOT Then Begin
  XmGetBlock:=cEOT;
  Exit;
 End;
 If C=cCAN Then Begin
  If XGet(1000)=cCAN Then XmGetBlock:=-4 Else XmGetBlock:=-3;
  Exit;
 End;
 If(C<>cSOH)and(C<>cSTX)Then Begin
  XmGetBlock:=-3;
  Exit;
 End;
 If C=cSTX Then Len:=1024 Else Len:=128;
 Num:=XGet(1000);N2:=XGet(1000);
 If(Num<0)or(N2<0)Then Begin
  XmGetBlock:=-3;
  Exit;
 End;
 Got:=Len+1;
 If Crc Then Got:=Len+2;
 For J:=0 to Got-1 do Begin
  C:=XGet(1000);
  If C<0 Then Begin
   If C=-2 Then XmGetBlock:=-2 Else XmGetBlock:=-3;
   Exit;
  End;
  XBuf[J]:=C;
 End;
 If(Num+N2)<>255 Then Begin
  XmGetBlock:=-3;
  Exit;
 End;
 If Crc Then Begin
  S:=Crc16Buf(XBuf,0,Len);
  If(XBuf[Len]<>((S shr 8)and 255))or(XBuf[Len+1]<>(S and 255))Then Begin
   XmGetBlock:=-3;
   Exit;
  End;
 End
  Else
 Begin
  S:=0;
  For J:=0 to Len-1 do S:=S+XBuf[J];
  If XBuf[Len]<>(S and 255)Then Begin
   XmGetBlock:=-3;
   Exit;
  End;
 End;
 If C=0 Then;
 XmGetBlock:=1;
End;

{ reception d'un fichier par XMODEM/YMODEM (blocs de donnees) dans H :
  Size >= 0 : taille connue (YMODEM, les bourrages sont retires) ; Start :
  caractere de depart a envoyer ('C', NAK ou 'G') sauf si 0 ; rend
  True si EOT recu }
Function XmRecvData(H,Size,Start:LongInt;Var Crc:Boolean;G,Relax:Boolean):Boolean;
Var
 R,Num,Len,Expect,Pos,Errs,N,Tries,Tmo:LongInt;
 Started:Boolean;
Begin
 XmRecvData:=False;
 Expect:=1;Pos:=0;Errs:=0;Started:=False;Tries:=0;
 Tmo:=3000;
 If Relax Then Tmo:=10000;
 If Start<>0 Then XfPut(Start);
 Repeat
  If Started Then R:=XmGetBlock(Crc,10000,Num,Len)
             Else R:=XmGetBlock(Crc,Tmo,Num,Len);
  If R=-2 Then Begin
   XSendCan;Exit;
  End;
  If R=-4 Then Begin
   XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
   Exit;
  End;
  If R=cEOT Then Begin
   XfPut(cACK);XfFlushTx;
   XmRecvData:=True;
   Exit;
  End;
  If R=1 Then Begin
   Started:=True;
   If Num=(Expect and 255)Then Begin
    N:=Len;
    If(Size>=0)and(Pos+N>Size)Then N:=Size-Pos;
    If N<0 Then N:=0;
    If FxWrite(H,XBuf,0,N)<>N Then Begin
     XfNote(T('Erreur d'#39#130'criture (disque plein ?)','Write error (disk full?)'));
     XSendCan;Exit;
    End;
    Pos:=Pos+Len;
    If(Size>=0)and(Pos>Size)Then Pos:=Size;
    XfSetPos(Pos);
    Inc(Expect);Errs:=0;
    If Not G Then XfPut(cACK);
   End
    Else
   If Num=((Expect-1)and 255)Then Begin
    { bloc repete (ACK perdu) }
    If Not G Then XfPut(cACK);
   End
    Else
   Begin
    XfErr(T('Num'#130'ro de bloc inattendu','Unexpected block number'));
    If G Then Begin
     XSendCan;Exit;
    End;
    Inc(Errs);
    XfPut(cNAK);
   End;
  End
   Else
  Begin
   { delai ou erreur }
   If G and Started Then Begin
    XfNote(T('Erreur en YMODEM-G : transfert abandonn'#130,'YMODEM-G error: transfer aborted'));
    XSendCan;Exit;
   End;
   Inc(Errs);
   If Not Started Then Begin
    Inc(Tries);
    { 'C' trois fois, puis NAK (somme) }
    If(Start=Ord('C'))and(Tries>=3)Then Begin
     Crc:=False;Start:=cNAK;
     XfSetCheck(T('Somme','Checksum'));
    End;
    If Start<>0 Then XfPut(Start)Else XfPut(cNAK);
   End
    Else
   Begin
    If R=-3 Then XfErr(T('Erreur de CRC','CRC error'))
            Else XfErr(T('D'#130'lai d'#130'pass'#130,'Timeout'));
    XPurge(200);
    XfPut(cNAK);
   End;
  End;
 Until Errs>=10;
 XfNote(T('Trop d'#39'erreurs','Too many errors'));
 XSendCan;
End;

{ XMODEM : reception dans le fichier Name }
Function XmRecv(Name:String;Mode:LongInt):Boolean;
Var
 H:LongInt;
 Crc,Ok:Boolean;
Begin
 XmRecv:=False;
 Name:=XfDestName(Name,False);
 XfSetFile(Name,-1);
 H:=FxCreate(Name);
 If H<0 Then Begin
  XfNote(T('Cr'#130'ation impossible : ','Cannot create: ')+Name);
  Exit;
 End;
 Crc:=True;
 XfSetCheck('CRC-16');
 Ok:=XmRecvData(H,-1,Ord('C'),Crc,False,Mode=2);
 FxClose(H);
 XmRecv:=Ok;
End;

{ YMODEM : envoi du lot (XfFiles) ; G : YMODEM-G }
Function YmSend(G:Boolean):Boolean;
Var
 K,C,Size,Mode:LongInt;
 Crc:Boolean;
Begin
 YmSend:=False;
 Mode:=4;
 If G Then Mode:=5;
 For K:=1 to XfNFiles do Begin
  Size:=FxExists(XfFiles[K]);
  If Size<0 Then Begin
   XfNote(T('Fichier introuvable : ','File not found: ')+XfFiles[K]);
   Continue;
  End;
  XfFileNo:=K;
  XfSetFile(XfFiles[K],Size);
  C:=XmWaitStart(60);
  If C<0 Then Exit;
  Crc:=C<>cNAK;
  XfSetCheck('CRC-16');
  YmHeader(XfBase(XfFiles[K]),Size,XfFDate[K]);
  If C=Ord('G')Then Begin
   XmPutBlock(0,128,True);
  End
   Else
  If Not XmSendAck(0,128,True,False)Then Begin
   XSendCan;Exit;
  End;
  C:=XmWaitStart(60);
  If C<0 Then Exit;
  If C=Ord('G')Then Mode:=5;
  If Not XmSendFile(XfFiles[K],Mode,Crc)Then Exit;
  XfDone(K);
 End;
 { fin du lot : bloc 0 vide }
 C:=XmWaitStart(30);
 If C<0 Then Exit;
 YmHeader('',0,0);
 If C=Ord('G')Then XmPutBlock(0,128,True)
  Else
 If Not XmSendAck(0,128,True,False)Then Exit;
 XfFlushTx;
 YmSend:=True;
End;

{ YMODEM : reception du lot ; G : YMODEM-G }
Function YmRecv(G:Boolean):Boolean;
Var
 R,Num,Len,Tries,H,Size,UDate,J,P:LongInt;
 Name,S:String;
 Crc,Ok:Boolean;
 Start:LongInt;
Begin
 YmRecv:=False;
 If G Then Start:=Ord('G')Else Start:=Ord('C');
 Repeat
  { bloc 0 }
  Tries:=0;
  Repeat
   XfPut(Start);
   R:=XmGetBlock(True,3000,Num,Len);
   If R=-2 Then Begin
    XSendCan;Exit;
   End;
   If R=-4 Then Exit;
   If(R=1)and(Num<>0)Then R:=-3;
   If R=cEOT Then XfPut(cACK);
   Inc(Tries);
  Until(R=1)or(Tries>=20);
  If R<>1 Then Begin
   XfNote(T('Pas d'#39'en-t'#136'te YMODEM','No YMODEM header'));
   XSendCan;Exit;
  End;
  If Not G Then XfPut(cACK);
  If XBuf[0]=0 Then Begin
   { fin du lot }
   XfFlushTx;
   YmRecv:=True;
   Exit;
  End;
  Name:='';J:=0;
  While(J<Len)and(XBuf[J]<>0)and(Length(Name)<200)do Begin
   Name:=Name+Chr(XBuf[J]);Inc(J);
  End;
  Inc(J);
  S:='';
  While(J<Len)and(XBuf[J]<>0)and(Length(S)<200)do Begin
   S:=S+Chr(XBuf[J]);Inc(J);
  End;
  Size:=-1;UDate:=0;
  P:=1;
  If S<>''Then Begin
   Size:=0;
   While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
    Size:=Size*10+Ord(S[P])-48;Inc(P);
   End;
   While(P<=Length(S))and(S[P]=' ')do Inc(P);
   While(P<=Length(S))and(S[P]in['0'..'7'])do Begin
    UDate:=UDate*8+Ord(S[P])-48;Inc(P);
   End;
  End;
  Name:=XfDestName(Name,True);
  Inc(XfFileNo);
  XfSetFile(Name,Size);
  H:=FxCreate(Name);
  If H<0 Then Begin
   XfNote(T('Cr'#130'ation impossible : ','Cannot create: ')+Name);
   XSendCan;Exit;
  End;
  Crc:=True;
  XfSetCheck('CRC-16');
  Ok:=XmRecvData(H,Size,Start,Crc,G,False);
  If Ok and(UDate>0)Then FxSetDate(H,UDate);
  FxClose(H);
  If Not Ok Then Exit;
  XfDone(XfFileNo);
 Until False;
End;

{ Modem7 : nom de fichier envoye lettre par lettre (11 caracteres, format
  CP/M), chaque lettre acquittee, puis la somme ; ensuite XMODEM }
Function M7SendName(Name:String):Boolean;
Var
 S:String;
 J,C,Sum,Tries:LongInt;
Begin
 M7SendName:=False;
 Name:=StrUp(XfBase(Name));
 J:=Pos('.',Name);
 If J>0 Then S:=Copy(Copy(Name,1,J-1)+'        ',1,8)+Copy(Copy(Name,J+1,3)+'   ',1,3)
        Else S:=Copy(Name+'           ',1,11);
 For Tries:=1 to 5 do Begin
  Repeat
   C:=XGet(10000);
  Until(C=cNAK)or(C<0);
  If C<0 Then Exit;
  XfPut(cACK);
  Sum:=0;
  J:=1;
  While J<=11 do Begin
   XfPut(Ord(S[J]));
   Sum:=Sum+Ord(S[J]);
   C:=XGet(5000);
   If C<>cACK Then J:=99 Else Inc(J);
  End;
  If J=12 Then Begin
   XfPut(cSUB);
   C:=XGet(5000);
   If C=(Sum+cSUB)and 255 Then Begin
    XfPut(cACK);
    M7SendName:=True;
    Exit;
   End;
  End;
  XfErr(T('Nom Modem7 refus'#130,'Modem7 name rejected'));
 End;
End;

Function M7Send:Boolean;
Var
 K:LongInt;
Begin
 M7Send:=False;
 For K:=1 to XfNFiles do Begin
  XfFileNo:=K;
  XfSetFile(XfFiles[K],FxExists(XfFiles[K]));
  If Not M7SendName(XfFiles[K])Then Exit;
  If Not XmSend(XfFiles[K],0)Then Exit;
  XfDone(K);
 End;
 { fin du lot : EOT a la place du nom }
 If XGet(10000)=cNAK Then XfPut(cEOT);
 XfFlushTx;
 M7Send:=True;
End;

Function M7Recv:Boolean;
Var
 S,N:String;
 C,J,Sum:LongInt;
Begin
 M7Recv:=False;
 Repeat
  XfPut(cNAK);
  C:=XGet(10000);
  If C=cEOT Then Begin
   M7Recv:=True;
   Exit;
  End;
  If C<>cACK Then Begin
   XfNote(T('Pas de nom Modem7','No Modem7 name'));
   Exit;
  End;
  S:='';Sum:=0;
  Repeat
   C:=XGet(5000);
   If C<0 Then Exit;
   If C<>cSUB Then Begin
    S:=S+Chr(C);Sum:=Sum+C;XfPut(cACK);
   End;
  Until(C=cSUB)or(Length(S)>11);
  Sum:=(Sum+cSUB)and 255;
  XfPut(Sum);
  If XGet(5000)<>cACK Then Exit;
  N:=TrimSp(Copy(S,1,8));
  If TrimSp(Copy(S,9,3))<>''Then N:=N+'.'+TrimSp(Copy(S,9,3));
  If Not XmRecv(N,0)Then Exit;
  Inc(XfFileNo);
  XfDone(XfFileNo);
 Until False;
End;

{ ==================================================================== }
{ ZMODEM                                                               }
{ ==================================================================== }

Function HexDigit(N:LongInt):LongInt;Begin
 N:=N and 15;
 If N<10 Then HexDigit:=48+N Else HexDigit:=87+N;
End;

{ octet a la ligne avec l'echappement ZDLE }
Procedure ZPutEsc(C:LongInt);Begin
 C:=C and 255;
 Case C of
  ZDLE,$10,$90,$11,$91,$13,$93:Begin
   XfPut(ZDLE);XfPut(C xor $40);
  End;
  $0D,$8D:If(ZLastSent and $7F)=$40 Then Begin
   XfPut(ZDLE);XfPut(C xor $40);
  End
   Else
  XfPut(C);
  $7F:XfPut(C);
  Else If ZCtlEsc and((C and $60)=0)Then Begin
   XfPut(ZDLE);XfPut(C xor $40);
  End
   Else
  XfPut(C);
 End;
 ZLastSent:=C;
End;

Procedure ZPutHex(B:LongInt);Begin
 XfPut(HexDigit(B shr 4));XfPut(HexDigit(B));
End;

{ en-tete hexadecimal }
Procedure ZSendHexHdr(Typ,P0,P1,P2,P3:LongInt);
Var
 C:LongInt;
Begin
 XfPut(ZPAD);XfPut(ZPAD);XfPut(ZDLE);XfPut(ZHEX);
 ZPutHex(Typ);ZPutHex(P0);ZPutHex(P1);ZPutHex(P2);ZPutHex(P3);
 C:=Crc16Upd(0,Typ);C:=Crc16Upd(C,P0);C:=Crc16Upd(C,P1);
 C:=Crc16Upd(C,P2);C:=Crc16Upd(C,P3);
 ZPutHex(C shr 8);ZPutHex(C);
 XfPut(13);XfPut($8A);
 If(Typ<>ZFIN)and(Typ<>ZACK)Then XfPut($11);
 XfFlushTx;
End;

{ en-tete binaire (CRC-16 ou CRC-32 selon ZTx32) }
Procedure ZSendBinHdr(Typ,P0,P1,P2,P3:LongInt);
Var
 C:LongInt;
Begin
 XfPut(ZPAD);XfPut(ZDLE);
 If ZTx32 Then Begin
  XfPut(ZBIN32);
  ZPutEsc(Typ);ZPutEsc(P0);ZPutEsc(P1);ZPutEsc(P2);ZPutEsc(P3);
  C:=-1;
  C:=Crc32Upd(C,Typ);C:=Crc32Upd(C,P0);C:=Crc32Upd(C,P1);
  C:=Crc32Upd(C,P2);C:=Crc32Upd(C,P3);
  C:=Not C;
  ZPutEsc(C);ZPutEsc(C shr 8);ZPutEsc(C shr 16);ZPutEsc(C shr 24);
 End
  Else
 Begin
  XfPut(ZBIN);
  ZPutEsc(Typ);ZPutEsc(P0);ZPutEsc(P1);ZPutEsc(P2);ZPutEsc(P3);
  C:=Crc16Upd(0,Typ);C:=Crc16Upd(C,P0);C:=Crc16Upd(C,P1);
  C:=Crc16Upd(C,P2);C:=Crc16Upd(C,P3);
  ZPutEsc(C shr 8);ZPutEsc(C);
 End;
End;

Procedure ZSendPosHdr(Typ,Pos:LongInt;Bin:Boolean);Begin
 If Bin Then ZSendBinHdr(Typ,Pos and 255,(Pos shr 8)and 255,(Pos shr 16)and 255,(Pos shr 24)and 255)
        Else ZSendHexHdr(Typ,Pos and 255,(Pos shr 8)and 255,(Pos shr 16)and 255,(Pos shr 24)and 255);
End;

{ sous-paquet de donnees : XBuf2[0..N-1], fin Fe (ZCRCE/G/Q/W) }
Procedure ZSendData(N,Fe:LongInt);
Var
 J,C:LongInt;
Begin
 If ZTx32 Then Begin
  C:=-1;
  For J:=0 to N-1 do Begin
   ZPutEsc(XBuf2[J]);
   C:=Crc32Upd(C,XBuf2[J]);
  End;
  XfPut(ZDLE);XfPut(Fe);
  C:=Crc32Upd(C,Fe);
  C:=Not C;
  ZPutEsc(C);ZPutEsc(C shr 8);ZPutEsc(C shr 16);ZPutEsc(C shr 24);
 End
  Else
 Begin
  C:=0;
  For J:=0 to N-1 do Begin
   ZPutEsc(XBuf2[J]);
   C:=Crc16Upd(C,XBuf2[J]);
  End;
  XfPut(ZDLE);XfPut(Fe);
  C:=Crc16Upd(C,Fe);
  ZPutEsc(C shr 8);ZPutEsc(C);
 End;
 If Fe=ZCRCW Then XfPut($11);
End;

{ octet brut sans XON/XOFF ; compte les CAN (5 = annulation) }
Function ZGetRaw(Ms:LongInt):LongInt;
Var
 C:LongInt;
Begin
 Repeat
  C:=XGet(Ms);
 Until(C<0)or((C<>$11)and(C<>$13)and(C<>$91)and(C<>$93));
 ZGetRaw:=C;
End;

{ octet decode (echappements ZDLE) : 0..255, zGOTFRAME+fin de trame,
  zTIMEOUT, zABORTED, zCANCEL, zERROR }
Function ZGetEsc(Ms:LongInt):LongInt;
Var
 C,N:LongInt;
Begin
 C:=ZGetRaw(Ms);
 If C<>ZDLE Then Begin
  ZGetEsc:=C;
  Exit;
 End;
 N:=1;
 Repeat
  C:=ZGetRaw(Ms);
  If C=ZDLE Then Inc(N);
 Until(C<>ZDLE)or(N>=5);
 If N>=5 Then Begin
  ZGetEsc:=zCANCEL;
  Exit;
 End;
 If C<0 Then Begin
  ZGetEsc:=C;
  Exit;
 End;
 Case C of
  ZCRCE,ZCRCG,ZCRCQ,ZCRCW:ZGetEsc:=zGOTFRAME+C;
  ZRUB0:ZGetEsc:=$7F;
  ZRUB1:ZGetEsc:=$FF;
  Else If(C and $60)=$40 Then ZGetEsc:=C xor $40 Else ZGetEsc:=zERROR;
 End;
End;

Function HexVal(C:LongInt):LongInt;Begin
 If(C>=48)and(C<=57)Then HexVal:=C-48 Else
 If(C>=97)and(C<=102)Then HexVal:=C-87 Else
 If(C>=65)and(C<=70)Then HexVal:=C-55 Else HexVal:=-1;
End;

Function ZGetHexByte(Ms:LongInt):LongInt;
Var
 A,B:LongInt;
Begin
 ZGetHexByte:=zERROR;
 A:=ZGetRaw(Ms);
 If A<0 Then Begin ZGetHexByte:=A;Exit;End;
 B:=ZGetRaw(Ms);
 If B<0 Then Begin ZGetHexByte:=B;Exit;End;
 A:=HexVal(A and $7F);B:=HexVal(B and $7F);
 If(A<0)or(B<0)Then Exit;
 ZGetHexByte:=A*16+B;
End;

{ attente d'un en-tete (Secs secondes) : rend le type (ZHdr) ou < 0 ;
  les autres caracteres (texte du correspondant) sont ignores }
Function ZGetHeader(Secs:LongInt):LongInt;
Var
 C,J,Crc,T0,Pads,Garb:LongInt;
 B:Array[0..9]of LongInt;
 Ok:Boolean;
Begin
 ZGetHeader:=zTIMEOUT;
 T0:=XfTicks;Pads:=0;Garb:=0;
 ZCanCount:=0;
 Repeat
  C:=ZGetRaw(1000);
  If C=-2 Then Begin
   ZGetHeader:=zABORTED;
   Exit;
  End;
  If C<0 Then Continue;
  If C=ZPAD Then Begin
   Inc(Pads);
   Continue;
  End;
  If C=cCAN Then Begin
   Inc(ZCanCount);
   If ZCanCount>=5 Then Begin
    ZGetHeader:=zCANCEL;
    Exit;
   End;
   If Pads=0 Then Continue;
  End
   Else
  ZCanCount:=0;
  If(C=ZDLE)and(Pads>0)Then Begin
   Pads:=0;
   C:=ZGetRaw(2000);
   Ok:=True;
   If C=ZHEX Then Begin
    For J:=0 to 6 do Begin
     B[J]:=ZGetHexByte(2000);
     If B[J]<0 Then Ok:=False;
    End;
    If Ok Then Begin
     Crc:=0;
     For J:=0 to 4 do Crc:=Crc16Upd(Crc,B[J]);
     If Crc<>((B[5]shl 8)or B[6])Then Ok:=False;
    End;
    { fin de ligne d'un en-tete hexadecimal (CR LF et XON eventuel) }
    C:=XGet(100);
    If(C and $7F)=13 Then C:=XGet(100);
    ZRx32:=False;
   End
    Else
   If C=ZBIN Then Begin
    For J:=0 to 6 do Begin
     B[J]:=ZGetEsc(2000);
     If(B[J]<0)or(B[J]>255)Then Ok:=False;
    End;
    If Ok Then Begin
     Crc:=0;
     For J:=0 to 4 do Crc:=Crc16Upd(Crc,B[J]);
     If Crc<>((B[5]shl 8)or B[6])Then Ok:=False;
    End;
    ZRx32:=False;
   End
    Else
   If C=ZBIN32 Then Begin
    For J:=0 to 8 do Begin
     B[J]:=ZGetEsc(2000);
     If(B[J]<0)or(B[J]>255)Then Ok:=False;
    End;
    If Ok Then Begin
     Crc:=-1;
     For J:=0 to 4 do Crc:=Crc32Upd(Crc,B[J]);
     Crc:=Not Crc;
     If(Crc and 255<>B[5])or((Crc shr 8)and 255<>B[6])or((Crc shr 16)and 255<>B[7])or((Crc shr 24)and 255<>B[8])Then Ok:=False;
    End;
    ZRx32:=True;
   End
    Else
   Ok:=False;
   If Ok Then Begin
    For J:=0 to 4 do ZHdr[J]:=B[J];
    ZGetHeader:=B[0];
    Exit;
   End;
   XfErr(T('En-t'#136'te ZMODEM incorrect','Bad ZMODEM header'));
  End
   Else
  Begin
   Pads:=0;
   Inc(Garb);
  End;
 Until XfTicks-T0>Secs*1000;
End;

Function ZHdrPos:LongInt;Begin
 ZHdrPos:=ZHdr[1]or(ZHdr[2]shl 8)or(ZHdr[3]shl 16)or(ZHdr[4]shl 24);
End;

{ sous-paquet de donnees dans XBuf2 : rend la fin de trame (ZCRCx) ou
  < 0 (erreur de CRC : zERROR) ; ZRxLen = longueur }
Function ZGetData(Max:LongInt):LongInt;
Var
 C,Crc,J,Fe:LongInt;
 B:Array[0..3]of LongInt;
Begin
 ZRxLen:=0;
 If ZRx32 Then Crc:=-1 Else Crc:=0;
 Repeat
  C:=ZGetEsc(5000);
  If C<0 Then Begin
   ZGetData:=C;
   Exit;
  End;
  If C>=zGOTFRAME Then Begin
   Fe:=C-zGOTFRAME;
   If ZRx32 Then Begin
    Crc:=Crc32Upd(Crc,Fe);
    For J:=0 to 3 do Begin
     B[J]:=ZGetEsc(5000);
     If(B[J]<0)or(B[J]>255)Then Begin
      ZGetData:=zERROR;
      Exit;
     End;
    End;
    Crc:=Not Crc;
    If(Crc and 255<>B[0])or((Crc shr 8)and 255<>B[1])or((Crc shr 16)and 255<>B[2])or((Crc shr 24)and 255<>B[3])Then Begin
     ZGetData:=zERROR;
     Exit;
    End;
   End
    Else
   Begin
    Crc:=Crc16Upd(Crc,Fe);
    For J:=0 to 1 do Begin
     B[J]:=ZGetEsc(5000);
     If(B[J]<0)or(B[J]>255)Then Begin
      ZGetData:=zERROR;
      Exit;
     End;
    End;
    If Crc<>((B[0]shl 8)or B[1])Then Begin
     ZGetData:=zERROR;
     Exit;
    End;
   End;
   ZGetData:=Fe;
   Exit;
  End;
  If ZRxLen>=Max Then Begin
   ZGetData:=zERROR;
   Exit;
  End;
  XBuf2[ZRxLen]:=C;Inc(ZRxLen);
  If ZRx32 Then Crc:=Crc32Upd(Crc,C)Else Crc:=Crc16Upd(Crc,C);
 Until False;
End;

Procedure ZAbortXf;Begin
 XSendCan;
End;

{ ZMODEM : reception du lot }
Function ZmRecv:Boolean;
Var
 R,Tries,H,Size,UDate,Pos,J,P,Fe,Errs,Have:LongInt;
 Name,S:String;
 Done,InFile:Boolean;
Begin
 ZmRecv:=False;
 ZTx32:=False;ZCtlEsc:=False;
 Tries:=0;H:=-1;InFile:=False;Pos:=0;Errs:=0;Size:=0;UDate:=0;
 XfSetCheck('CRC-32');
 Done:=False;
 Repeat
  If Not InFile Then Begin
   ZSendHexHdr(ZRINIT,0,0,0,CANFDX or CANOVIO or CANFC32);
  End;
  R:=ZGetHeader(10);
  Case R of
   ZRQINIT:Tries:=0;
   ZSINIT:Begin
    { chaine d'attention : ignoree }
    If ZGetData(1024)>=0 Then ZSendHexHdr(ZACK,1,0,0,0);
   End;
   ZFILE:Begin
    Fe:=ZGetData(1024);
    If Fe<0 Then Begin
     XfErr(T('Paquet ZFILE incorrect','Bad ZFILE packet'));
     Inc(Tries);
    End
     Else
    Begin
     Name:='';J:=0;
     While(J<ZRxLen)and(XBuf2[J]<>0)and(Length(Name)<200)do Begin
      Name:=Name+Chr(XBuf2[J]);Inc(J);
     End;
     Inc(J);S:='';
     While(J<ZRxLen)and(XBuf2[J]<>0)and(Length(S)<200)do Begin
      S:=S+Chr(XBuf2[J]);Inc(J);
     End;
     Size:=-1;UDate:=0;P:=1;
     If S<>''Then Begin
      Size:=0;
      While(P<=Length(S))and(S[P]in['0'..'9'])do Begin
       Size:=Size*10+Ord(S[P])-48;Inc(P);
      End;
      While(P<=Length(S))and(S[P]=' ')do Inc(P);
      While(P<=Length(S))and(S[P]in['0'..'7'])do Begin
       UDate:=UDate*8+Ord(S[P])-48;Inc(P);
      End;
     End;
     { reprise : fichier partiel de meme nom, plus court }
     Pos:=0;
     S:=XfDestName(Name,False);
     Have:=FxExists(S);
     If ZRecover and(Have>0)and((Size<0)or(Have<Size))Then Begin
      H:=FxOpenW(S);
      If H>=0 Then Begin
       Pos:=Have;
       FxSeek(H,Pos);
       XfNote(T('Reprise '#133' ','Resuming at ')+DecS(Pos));
      End;
     End
      Else
     If ZRecover and(Have>=0)and(Have=Size)Then Begin
      { deja recu en entier : on le saute }
      XfNote(T('D'#130'j'#133' re'#135'u : ','Already received: ')+S);
      ZSendHexHdr(ZSKIP,0,0,0,0);
      Continue;
     End
      Else
     Begin
      S:=XfDestName(Name,True);
      H:=FxCreate(S);
     End;
     If H<0 Then Begin
      XfNote(T('Cr'#130'ation impossible : ','Cannot create: ')+S);
      ZSendHexHdr(ZSKIP,0,0,0,0);
     End
      Else
     Begin
      Inc(XfFileNo);
      XfSetFile(S,Size);
      XfSetPos(Pos);
      InFile:=True;Errs:=0;
      ZSendPosHdr(ZRPOS,Pos,False);
     End;
    End;
   End;
   ZDATA:If InFile Then Begin
    If ZHdrPos<>Pos Then Begin
     XPurge(100);
     ZSendPosHdr(ZRPOS,Pos,False);
    End
     Else
    Begin
     Repeat
      Fe:=ZGetData(8192);
      If Fe>=0 Then Begin
       If FxWrite(H,XBuf2,0,ZRxLen)<>ZRxLen Then Begin
        XfNote(T('Erreur d'#39#130'criture (disque plein ?)','Write error (disk full?)'));
        FxClose(H);ZAbortXf;Exit;
       End;
       Pos:=Pos+ZRxLen;
       XfSetPos(Pos);
       Errs:=0;
       If(Fe=ZCRCQ)or(Fe=ZCRCW)Then ZSendPosHdr(ZACK,Pos,False);
      End;
     Until(Fe<>ZCRCG)and(Fe<>ZCRCQ);
     If Fe=zCANCEL Then Begin
      XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
      FxClose(H);Exit;
     End;
     If Fe=zABORTED Then Begin
      FxClose(H);ZAbortXf;Exit;
     End;
     If Fe<0 Then Begin
      Inc(Errs);
      If Fe=zTIMEOUT Then XfErr(T('D'#130'lai d'#130'pass'#130,'Timeout'))
                     Else XfErr(T('Erreur de CRC '#133' ','CRC error at ')+DecS(Pos));
      If Errs>20 Then Begin
       FxClose(H);ZAbortXf;
       XfNote(T('Trop d'#39'erreurs','Too many errors'));
       Exit;
      End;
      XPurge(100);
      ZSendPosHdr(ZRPOS,Pos,False);
     End;
    End;
   End;
   ZEOF:If InFile and(ZHdrPos=Pos)Then Begin
    If UDate>0 Then FxSetDate(H,UDate);
    FxClose(H);H:=-1;
    InFile:=False;
    XfDone(XfFileNo);
    Tries:=0;
   End;
   ZFIN:Begin
    ZSendHexHdr(ZFIN,0,0,0,0);
    { "OO" du correspondant }
    J:=XGet(1000);
    If J=Ord('O')Then J:=XGet(500);
    ZmRecv:=Not InFile;
    Exit;
   End;
   ZCOMMAND:Begin
    { commandes a distance refusees }
    If ZGetData(1024)>=0 Then;
    ZSendHexHdr(ZCOMPL,0,0,0,0);
   End;
   ZFREECNT:ZSendPosHdr(ZACK,0,False);
   zCANCEL:Begin
    XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
    If H>=0 Then FxClose(H);
    Exit;
   End;
   zABORTED:Begin
    If H>=0 Then FxClose(H);
    ZAbortXf;Exit;
   End;
   Else Begin
    { delai ou en-tete inattendu }
    Inc(Tries);
    If InFile Then Begin
     If R=zTIMEOUT Then XfErr(T('D'#130'lai d'#130'pass'#130,'Timeout'));
     ZSendPosHdr(ZRPOS,Pos,False);
    End;
   End;
  End;
 Until Done or(Tries>=10);
 If H>=0 Then FxClose(H);
 XfNote(T('Le correspondant ne r'#130'pond pas','No response from remote'));
 ZAbortXf;
End;

{ ZMODEM : un en-tete est-il arrive pendant l'envoi ? (sans attendre) }
Function ZPeekHeader:LongInt;
Var
 C:LongInt;
Begin
 ZPeekHeader:=zTIMEOUT;
 C:=XfGet(0);
 While(C>=0)and(C<>ZPAD)and(C<>cCAN)do C:=XfGet(0);
 If C=-2 Then ZPeekHeader:=zABORTED Else
 If C=cCAN Then Begin
  If(XGet(200)=cCAN)and(XGet(200)=cCAN)Then ZPeekHeader:=zCANCEL;
 End
  Else
 If C=ZPAD Then ZPeekHeader:=ZGetHeader(2);
End;

{ ZMODEM : envoi d'un fichier ; rend 1 envoye, 0 saute, -1 erreur }
Function ZmSendFile(K:LongInt):LongInt;
Var
 Name,S:String;
 H,Size,R,Tries,Pos,N,J,Fe,Blk,Sent,LastAck:LongInt;
 Eof:Boolean;
Begin
 ZmSendFile:=-1;
 Name:=XfFiles[K];
 H:=FxOpenR(Name);
 If H<0 Then Begin
  XfNote(T('Fichier introuvable : ','File not found: ')+Name);
  ZmSendFile:=0;
  Exit;
 End;
 Size:=FxSize(H);
 XfFileNo:=K;
 XfSetFile(Name,Size);
 Tries:=0;
 Repeat
  { ZFILE + nom, taille, date }
  ZSendBinHdr(ZFILE,0,0,0,1);    { ZF0 = ZCBIN (binaire) }
  S:=XfBase(Name);
  N:=0;
  For J:=1 to Length(S)do Begin
   XBuf2[N]:=Ord(S[J]);Inc(N);
  End;
  XBuf2[N]:=0;Inc(N);
  S:=DecS(Size)+' '+Oct(XfFDate[K])+' 100644 0 '+DecS(XfNFiles-K+1)+' '+DecS(XfBatchTotal-XfBatchDone);
  For J:=1 to Length(S)do Begin
   XBuf2[N]:=Ord(S[J]);Inc(N);
  End;
  XBuf2[N]:=0;Inc(N);
  ZSendData(N,ZCRCW);
  XfFlushTx;
  R:=ZGetHeader(20);
  Case R of
   ZRPOS:Begin
    Pos:=ZHdrPos;
    Tries:=99;
   End;
   ZSKIP:Begin
    FxClose(H);
    XfNote(T('Fichier saut'#130' par le correspondant','File skipped by remote'));
    ZmSendFile:=0;
    Exit;
   End;
   ZCRC:Begin
    { le recepteur demande le CRC du fichier (reprise) }
    Fe:=-1;
    FxSeek(H,0);
    Repeat
     N:=FxRead(H,XBuf,0,4096);
     For J:=0 to N-1 do Fe:=Crc32Upd(Fe,XBuf[J]);
    Until N<=0;
    Fe:=Not Fe;
    ZSendPosHdr(ZCRC,Fe,False);
    R:=ZGetHeader(20);
    If R=ZRPOS Then Begin
     Pos:=ZHdrPos;Tries:=99;
    End
     Else
    If R=ZSKIP Then Begin
     FxClose(H);ZmSendFile:=0;Exit;
    End;
   End;
   ZRINIT:Inc(Tries);
   zCANCEL,zABORTED,ZABORT,ZFERR:Begin
    FxClose(H);
    If R=zABORTED Then ZAbortXf Else XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
    Exit;
   End;
   Else Inc(Tries);
  End;
 Until Tries>=10;
 If Tries<>99 Then Begin
  FxClose(H);ZAbortXf;
  XfNote(T('Le correspondant ne r'#130'pond pas','No response from remote'));
  Exit;
 End;
 { donnees }
 Tries:=0;
 Repeat
  If Pos>Size Then Pos:=Size;
  FxSeek(H,Pos);
  XfSetPos(Pos);
  If Pos>0 Then XfNote(T('Reprise '#133' ','Resuming at ')+DecS(Pos));
  ZSendPosHdr(ZDATA,Pos,True);
  Eof:=False;Sent:=0;LastAck:=Pos;
  R:=zTIMEOUT;
  Blk:=1024;
  Repeat
   N:=FxRead(H,XBuf2,0,Blk);
   If N<0 Then N:=0;
   Eof:=(N<Blk)or(Pos+N>=Size);
   Pos:=Pos+N;
   Sent:=Sent+N;
   If Eof Then Fe:=ZCRCE Else
   If(ZRxBufSize>0)and(Sent>=ZRxBufSize-Blk)Then Fe:=ZCRCW Else Fe:=ZCRCG;
   ZSendData(N,Fe);
   XfSetPos(Pos);
   If Fe=ZCRCW Then Begin
    { tampon du recepteur plein : attendre son ACK }
    XfFlushTx;
    R:=ZGetHeader(10);
    If R=ZACK Then Begin
     Sent:=0;R:=zTIMEOUT;
     ZSendPosHdr(ZDATA,Pos,True);
    End;
   End
    Else
   R:=ZPeekHeader;
   { ZACK pendant le flux : rien a faire }
   If R=ZACK Then R:=zTIMEOUT;
  Until Eof or(R>=0)or(R=zCANCEL)or(R=zABORTED);
  If(R=zCANCEL)or(R=zABORTED)Then Begin
   FxClose(H);
   If R=zABORTED Then ZAbortXf Else XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
   Exit;
  End;
  If R=ZRPOS Then Begin
   Inc(Tries);
   XfErr(T('Retour '#133' ','Retry from ')+DecS(ZHdrPos));
   Pos:=ZHdrPos;
   XPurge(50);
   Continue;
  End;
  If R=ZSKIP Then Begin
   FxClose(H);ZmSendFile:=0;Exit;
  End;
  If Eof Then Begin
   { ZEOF et attente du ZRINIT }
   XfFlushTx;
   J:=0;
   Repeat
    ZSendPosHdr(ZEOF,Pos,True);
    R:=ZGetHeader(10);
    Inc(J);
   Until(R<>zTIMEOUT)and(R<>ZACK)or(J>=10);
   If R=ZRINIT Then Begin
    FxClose(H);
    ZmSendFile:=1;
    Exit;
   End;
   If R=ZRPOS Then Begin
    Inc(Tries);
    XfErr(T('Retour '#133' ','Retry from ')+DecS(ZHdrPos));
    Pos:=ZHdrPos;
    Continue;
   End;
   If R=ZSKIP Then Begin
    FxClose(H);ZmSendFile:=0;Exit;
   End;
   FxClose(H);
   If R<>zABORTED Then XfNote(T('Pas de r'#130'ponse '#133' ZEOF','No response to ZEOF'));
   ZAbortXf;
   Exit;
  End;
 Until Tries>=20;
 FxClose(H);
 XfNote(T('Trop d'#39'erreurs','Too many errors'));
 ZAbortXf;
End;

{ ZMODEM : envoi du lot }
Function ZmSend:Boolean;
Var
 R,Tries,K,J:LongInt;
Begin
 ZmSend:=False;
 ZTx32:=False;ZCtlEsc:=False;ZLastSent:=0;ZRxBufSize:=0;
 { "rz" + ZRQINIT : declenche la reception automatique chez l'autre }
 XfPut(Ord('r'));XfPut(Ord('z'));XfPut(13);
 Tries:=0;
 Repeat
  ZSendHexHdr(ZRQINIT,0,0,0,0);
  R:=ZGetHeader(10);
  Case R of
   ZRINIT:Begin
    ZTx32:=(ZHdr[4]and CANFC32)<>0;
    ZCtlEsc:=(ZHdr[4]and ESCCTL)<>0;
    ZRxBufSize:=ZHdr[1]or(ZHdr[2]shl 8);
    Tries:=99;
   End;
   ZCHALLENGE:ZSendHexHdr(ZACK,ZHdr[1],ZHdr[2],ZHdr[3],ZHdr[4]);
   zCANCEL,zABORTED:Begin
    If R=zABORTED Then ZAbortXf Else XfNote(T('Annul'#130' par le correspondant','Cancelled by remote'));
    Exit;
   End;
   Else Inc(Tries);
  End;
 Until Tries>=10;
 If Tries<>99 Then Begin
  XfNote(T('Le correspondant ne r'#130'pond pas','No response from remote'));
  ZAbortXf;
  Exit;
 End;
 If ZTx32 Then XfSetCheck('CRC-32')Else XfSetCheck('CRC-16');
 For K:=1 to XfNFiles do Begin
  R:=ZmSendFile(K);
  If R<0 Then Exit;
  If R>0 Then XfDone(K);
 End;
 { fin de session }
 J:=0;
 Repeat
  ZSendHexHdr(ZFIN,0,0,0,0);
  R:=ZGetHeader(5);
  Inc(J);
 Until(R=ZFIN)or(J>=5)or(R=zABORTED);
 XfPut(Ord('O'));XfPut(Ord('O'));
 XfFlushTx;
 ZmSend:=True;
End;

{ ==================================================================== }
{ Kermit (paquets courts, somme de type 1, prefixe # et & du 8e bit)   }
{ ==================================================================== }

Var
 KmSeq,KmMaxL,KmTime:LongInt;
 KmQCtl,KmQBin,KmEol:LongInt;
 KmRType,KmRSeq,KmRLen:LongInt;
 KmRData:Array[0..127]of Byte;
 KmSData:Array[0..127]of Byte;
 KmSLen:LongInt;

Function KChar(N:LongInt):LongInt;Begin KChar:=N+32;End;
Function KUnchar(C:LongInt):LongInt;Begin KUnchar:=C-32;End;
Function KCtl(C:LongInt):LongInt;Begin KCtl:=C xor 64;End;

Procedure KmSendPkt(Typ,Seq:LongInt);
Var
 J,S:LongInt;
Begin
 XfPut(KmMark);
 S:=0;
 XfPut(KChar(KmSLen+3));S:=S+KChar(KmSLen+3);
 XfPut(KChar(Seq and 63));S:=S+KChar(Seq and 63);
 XfPut(Typ);S:=S+Typ;
 For J:=0 to KmSLen-1 do Begin
  XfPut(KmSData[J]);S:=S+KmSData[J];
 End;
 S:=(S+((S and 192)shr 6))and 63;
 XfPut(KChar(S));
 XfPut(KmEol);
 XfFlushTx;
End;

{ paquet recu : rend le type ou -1 (delai), -2 (abandon), -3 (erreur) }
Function KmGetPkt(Secs:LongInt):LongInt;
Var
 C,J,S,T0:LongInt;
Begin
 KmGetPkt:=-1;
 T0:=XfTicks;
 Repeat
  C:=XGet(1000);
  If C=-2 Then Begin
   KmGetPkt:=-2;Exit;
  End;
 Until(C=KmMark)or(XfTicks-T0>Secs*1000);
 If C<>KmMark Then Exit;
 C:=XGet(2000);If C<0 Then Begin KmGetPkt:=-3;Exit;End;
 KmRLen:=KUnchar(C)-3;S:=C;
 If(KmRLen<0)or(KmRLen>94)Then Begin KmGetPkt:=-3;Exit;End;
 C:=XGet(2000);If C<0 Then Begin KmGetPkt:=-3;Exit;End;
 KmRSeq:=KUnchar(C);S:=S+C;
 C:=XGet(2000);If C<0 Then Begin KmGetPkt:=-3;Exit;End;
 KmRType:=C;S:=S+C;
 For J:=0 to KmRLen-1 do Begin
  C:=XGet(2000);If C<0 Then Begin KmGetPkt:=-3;Exit;End;
  KmRData[J]:=C;S:=S+C;
 End;
 C:=XGet(2000);
 S:=(S+((S and 192)shr 6))and 63;
 If KUnchar(C)<>S Then Begin KmGetPkt:=-3;Exit;End;
 KmGetPkt:=KmRType;
End;

{ parametres de Send-Init dans KmSData }
Procedure KmInitParams;Begin
 KmSData[0]:=KChar(94);       { MAXL }
 KmSData[1]:=KChar(10);       { TIME }
 KmSData[2]:=KChar(0);        { NPAD }
 KmSData[3]:=KCtl(0);         { PADC }
 KmSData[4]:=KChar(13);       { EOL }
 KmSData[5]:=Ord('#');        { QCTL }
 KmSData[6]:=Ord('&');        { QBIN }
 KmSData[7]:=Ord('1');        { CHKT }
 KmSData[8]:=Ord(' ');        { REPT : aucun }
 KmSLen:=9;
End;

{ Asked : on a propose '&' (emetteur) ; un 'Y' du correspondant ne vaut
  accord que dans ce cas }
Procedure KmTakeParams(Asked:Boolean);
Var
 Q:LongInt;
Begin
 KmMaxL:=80;KmQBin:=0;KmEol:=13;KmQCtl:=Ord('#');
 XfSetCheck(T('Somme (type 1)','Checksum (type 1)'));
 If KmRLen>=1 Then KmMaxL:=KUnchar(KmRData[0]);
 If(KmMaxL<20)or(KmMaxL>94)Then KmMaxL:=80;
 If KmRLen>=2 Then KmTime:=KUnchar(KmRData[1]);
 If KmRLen>=5 Then KmEol:=KUnchar(KmRData[4]);
 If(KmEol<1)or(KmEol>31)Then KmEol:=13;
 If KmRLen>=6 Then KmQCtl:=KmRData[5];
 If KmRLen>=7 Then Begin
  Q:=KmRData[6];
  If(Q=Ord('Y'))and Asked Then KmQBin:=Ord('&') Else
  If((Q>=33)and(Q<=62))or((Q>=96)and(Q<=126))Then KmQBin:=Q;
 End;
End;

{ envoi d'un paquet avec attente de l'ACK (10 essais) }
Function KmXchg(Typ:LongInt):Boolean;
Var
 Tries,R:LongInt;
Begin
 KmXchg:=False;
 For Tries:=1 to 10 do Begin
  KmSendPkt(Typ,KmSeq);
  R:=KmGetPkt(KmTime+2);
  If R=-2 Then Exit;
  If(R=Ord('Y'))and(KmRSeq=(KmSeq and 63))Then Begin
   KmSeq:=(KmSeq+1)and 63;
   KmXchg:=True;
   Exit;
  End;
  If R=Ord('E')Then Begin
   XfNote(T('Erreur du correspondant Kermit','Kermit remote error'));
   Exit;
  End;
  XfErr(T('Paquet Kermit refus'#130,'Kermit packet rejected'));
 End;
End;

{ encode les octets du fichier dans KmSData (prefixes) ; rend le nombre
  d'octets du fichier consommes depuis XBuf[Ofs] }
Function KmEncode(Ofs,Avail:LongInt):LongInt;
Var
 J,C,C7:LongInt;
Begin
 KmSLen:=0;J:=0;
 While(J<Avail)and(KmSLen<KmMaxL-8)do Begin
  C:=XBuf[Ofs+J];
  If(C>127)and(KmQBin<>0)Then Begin
   KmSData[KmSLen]:=KmQBin;Inc(KmSLen);
   C:=C and 127;
  End;
  C7:=C and 127;
  If(C7<32)or(C7=127)Then Begin
   KmSData[KmSLen]:=KmQCtl;Inc(KmSLen);
   C:=KCtl(C);
  End
   Else
  If(C7=KmQCtl)or((KmQBin<>0)and(C7=KmQBin))Then Begin
   KmSData[KmSLen]:=KmQCtl;Inc(KmSLen);
  End;
  KmSData[KmSLen]:=C;Inc(KmSLen);
  Inc(J);
 End;
 KmEncode:=J;
End;

Function KmSend:Boolean;
Var
 K,H,N,Used,Pos,Size,J:LongInt;
 S:String;
Begin
 KmSend:=False;
 KmSeq:=0;KmTime:=10;KmMaxL:=80;KmEol:=13;KmQCtl:=Ord('#');KmQBin:=0;
 KmInitParams;
 If Not KmXchg(Ord('S'))Then Exit;
 KmTakeParams(True);
 For K:=1 to XfNFiles do Begin
  H:=FxOpenR(XfFiles[K]);
  If H<0 Then Continue;
  Size:=FxSize(H);
  XfFileNo:=K;
  XfSetFile(XfFiles[K],Size);
  S:=StrUp(XfBase(XfFiles[K]));
  KmSLen:=0;
  For J:=1 to Length(S)do Begin
   KmSData[KmSLen]:=Ord(S[J]);Inc(KmSLen);
  End;
  If Not KmXchg(Ord('F'))Then Begin
   FxClose(H);Exit;
  End;
  Pos:=0;
  Repeat
   N:=FxRead(H,XBuf,0,1024);
   If N<=0 Then Break;
   Used:=0;
   While Used<N do Begin
    Used:=Used+KmEncode(Used,N-Used);
    If Not KmXchg(Ord('D'))Then Begin
     FxClose(H);Exit;
    End;
   End;
   Pos:=Pos+N;
   XfSetPos(Pos);
  Until N<1024;
  FxClose(H);
  KmSLen:=0;
  If Not KmXchg(Ord('Z'))Then Exit;
  XfDone(K);
 End;
 KmSLen:=0;
 KmSend:=KmXchg(Ord('B'));
End;

Procedure KmAck(Seq:LongInt);Begin
 KmSLen:=0;
 KmSendPkt(Ord('Y'),Seq);
End;

Function KmRecv:Boolean;
Var
 R,H,Tries,J,C,Pos,N:LongInt;
 Name:String;
Begin
 KmRecv:=False;
 KmSeq:=0;KmTime:=10;KmMaxL:=80;KmEol:=13;KmQCtl:=Ord('#');KmQBin:=0;
 H:=-1;Tries:=0;Pos:=0;
 Repeat
  R:=KmGetPkt(KmTime+5);
  If R=-2 Then Begin
   If H>=0 Then FxClose(H);
   Exit;
  End;
  If R<0 Then Begin
   Inc(Tries);
   If Tries>15 Then Begin
    If H>=0 Then FxClose(H);
    XfNote(T('Le correspondant ne r'#130'pond pas','No response from remote'));
    Exit;
   End;
   KmSLen:=0;
   KmSendPkt(Ord('N'),KmSeq);
   Continue;
  End;
  Tries:=0;
  If(KmRSeq<>(KmSeq and 63))and(R<>Ord('S'))Then Begin
   { paquet repete : ACK de nouveau }
   KmAck(KmRSeq);
   Continue;
  End;
  Case Chr(R)of
   'S':Begin
    KmTakeParams(False);
    KmInitParams;
    KmSData[6]:=Ord('Y');
    KmSendPkt(Ord('Y'),KmRSeq);
    KmSeq:=(KmRSeq+1)and 63;
    If KmQBin=0 Then;
   End;
   'F':Begin
    Name:='';
    For J:=0 to KmRLen-1 do If Length(Name)<200 Then Name:=Name+Chr(KmRData[J]);
    Name:=XfDestName(Name,True);
    H:=FxCreate(Name);
    If H<0 Then Begin
     XfNote(T('Cr'#130'ation impossible : ','Cannot create: ')+Name);
     KmSLen:=0;KmSendPkt(Ord('E'),KmSeq);
     Exit;
    End;
    Inc(XfFileNo);
    XfSetFile(Name,-1);
    Pos:=0;
    KmAck(KmSeq);KmSeq:=(KmSeq+1)and 63;
   End;
   'D':Begin
    N:=0;J:=0;
    While J<KmRLen do Begin
     C:=KmRData[J];Inc(J);
     If(KmQBin<>0)and(C=KmQBin)and(J<KmRLen)Then Begin
      C:=KmRData[J];Inc(J);
      If(C=KmQCtl)and(J<KmRLen)Then Begin
       C:=KmRData[J];Inc(J);
       If((C and 127)<>KmQCtl)and((C and 127)<>KmQBin)Then C:=KCtl(C);
      End;
      C:=C or 128;
     End
      Else
     If(C=KmQCtl)and(J<KmRLen)Then Begin
      C:=KmRData[J];Inc(J);
      If((C and 127)<>KmQCtl)and((KmQBin=0)or((C and 127)<>KmQBin))Then C:=KCtl(C);
     End;
     XBuf[N]:=C and 255;Inc(N);
    End;
    If H>=0 Then FxWrite(H,XBuf,0,N);
    Pos:=Pos+N;
    XfSetPos(Pos);
    KmAck(KmSeq);KmSeq:=(KmSeq+1)and 63;
   End;
   'Z':Begin
    If H>=0 Then FxClose(H);
    H:=-1;
    XfDone(XfFileNo);
    KmAck(KmSeq);KmSeq:=(KmSeq+1)and 63;
   End;
   'B':Begin
    KmAck(KmSeq);
    KmRecv:=True;
    Exit;
   End;
   'E':Begin
    XfNote(T('Erreur du correspondant Kermit','Kermit remote error'));
    If H>=0 Then FxClose(H);
    Exit;
   End;
   Else Begin
    KmAck(KmSeq);KmSeq:=(KmSeq+1)and 63;
   End;
  End;
 Until False;
End;

{ ==================================================================== }
{ ASCII                                                                }
{ ==================================================================== }

{ envoi d'un fichier texte : pacing par caractere et par ligne,
  caractere d'attente, lignes vides elargies, options CR/LF }
Function AsSend(Name:String):Boolean;
Var
 H,N,J,C,Pos,Size,Col,T0:LongInt;
Begin
 AsSend:=False;
 H:=FxOpenR(Name);
 If H<0 Then Begin
  XfNote(T('Fichier introuvable : ','File not found: ')+Name);
  Exit;
 End;
 Size:=FxSize(H);
 XfSetFile(Name,Size);
 XfSetCheck(T('Aucune','None'));
 Pos:=0;Col:=0;
 Repeat
  N:=FxRead(H,XBuf,0,1024);
  If N<=0 Then Break;
  For J:=0 to N-1 do Begin
   If XfAbort Then Begin
    FxClose(H);Exit;
   End;
   C:=XBuf[J];
   If AsUpStrip8 Then C:=C and 127;
   If AsUpXlat Then C:=XlatOut[C];
   If(C=10)and AsUpStripLF Then C:=-1;
   If(C=13)and AsUpStripCR Then C:=-1;
   If C=10 Then Begin
    If AsUpAddCR Then XfPut(13);
    If ExpandBlank and(Col=0)Then XfPut(32);
   End;
   If C=13 Then If ExpandBlank and(Col=0)Then XfPut(32);
   If C>=0 Then Begin
    XfPut(C);
    If(C=13)and AsUpAddLF Then XfPut(10);
    If CharPace>0 Then Begin
     XfFlushTx;XfSleep(CharPace*50);
    End;
    If(C=13)or((C=10)and AsUpStripCR)Then Begin
     Col:=0;
     XfFlushTx;
     If LinePace>0 Then XfSleep(LinePace*50);
     If PaceChar>0 Then Begin
      T0:=XfTicks;
      Repeat
       C:=XfGet(100);
      Until(C=PaceChar)or(C=-2)or(XfTicks-T0>5000);
     End;
    End
     Else
    Inc(Col);
   End;
  End;
  Pos:=Pos+N;
  XfSetPos(Pos);
 Until N<1024;
 FxClose(H);
 XfFlushTx;
 AsSend:=True;
End;

{ reception en texte : tout ce qui arrive va dans le fichier, jusqu'a
  Echap (abandon demande, fichier garde) ou Ctrl+Z recu }
Function AsRecv(Name:String):Boolean;
Var
 H,C,Pos,N:LongInt;
Begin
 AsRecv:=False;
 Name:=XfDestName(Name,False);
 H:=FxCreate(Name);
 If H<0 Then Begin
  XfNote(T('Cr'#130'ation impossible : ','Cannot create: ')+Name);
  Exit;
 End;
 XfSetFile(Name,-1);
 XfSetCheck(T('Aucune','None'));
 XfNote(T('Echap termine la r'#130'ception','Esc ends the capture'));
 Pos:=0;N:=0;
 Repeat
  C:=XfGet(200);
  If C>=0 Then Begin
   If AsDnStrip8 Then C:=C and 127;
   If AsDnXlat Then C:=XlatIn[C];
   If(C=13)and AsDnStripCR Then C:=-1;
   If(C=10)and AsDnStripLF Then C:=-1;
   If C=cSUB Then Break;
   If C>=0 Then Begin
    If(C=10)and AsDnAddCR Then Begin
     XBuf[N]:=13;Inc(N);
    End;
    XBuf[N]:=C;Inc(N);
    If(C=13)and AsDnAddLF Then Begin
     XBuf[N]:=10;Inc(N);
    End;
   End;
  End;
  If(N>=4000)or((C<0)and(N>0))Then Begin
   FxWrite(H,XBuf,0,N);
   Pos:=Pos+N;N:=0;
   XfSetPos(Pos);
  End;
 Until C=-2;
 If N>0 Then FxWrite(H,XBuf,0,N);
 FxClose(H);
 AsRecv:=True;
End;
{ ==================================================================== }
{ Tampons de texte : editeur, visionneuse, arriere, presse-papiers      }
{ ==================================================================== }

Procedure TxtInit(Var T:TText);Begin
 FillChar(T,SizeOf(T),0);
 T.Cap:=0;T.N:=0;T.L:=Nil;
End;

Procedure TxtGrow(Var T:TText;Need:LongInt);
Var
 NL:PLineArr;
 NC:LongInt;
Begin
 If Need<=T.Cap Then Exit;
 NC:=T.Cap*2;
 If NC<64 Then NC:=64;
 While NC<Need do NC:=NC*2;
 GetMem(NL,NC*4);
 If T.N>0 Then Move(T.L^[0],NL^[0],T.N*4);
 If T.Cap>0 Then FreeMem(T.L,T.Cap*4);
 T.L:=NL;T.Cap:=NC;
End;

Function NewLn(S:String):PLine;
Var
 P:PLine;
Begin
 GetMem(P,Length(S)+1);
 Move(S,P^,Length(S)+1);
 NewLn:=P;
End;

Procedure FreeLn(P:PLine);Begin
 If P<>Nil Then FreeMem(P,Length(P^)+1);
End;

Function TxtGet(Var T:TText;I:LongInt):String;Begin
 If(I<0)or(I>=T.N)Then TxtGet:='' Else TxtGet:=T.L^[I]^;
End;

Procedure TxtSet(Var T:TText;I:LongInt;S:String);Begin
 If(I<0)or(I>=T.N)Then Exit;
 FreeLn(T.L^[I]);
 T.L^[I]:=NewLn(S);
 T.Modified:=True;
End;

Procedure TxtIns(Var T:TText;I:LongInt;S:String);Begin
 If I<0 Then I:=0;
 If I>T.N Then I:=T.N;
 TxtGrow(T,T.N+1);
 If I<T.N Then Move(T.L^[I],T.L^[I+1],(T.N-I)*4);
 T.L^[I]:=NewLn(S);
 Inc(T.N);
 T.Modified:=True;
End;

Procedure TxtAdd(Var T:TText;S:String);Begin
 TxtIns(T,T.N,S);
End;

Procedure TxtDel(Var T:TText;I:LongInt);Begin
 If(I<0)or(I>=T.N)Then Exit;
 FreeLn(T.L^[I]);
 If I<T.N-1 Then Move(T.L^[I+1],T.L^[I],(T.N-I-1)*4);
 Dec(T.N);
 T.Modified:=True;
End;

Procedure TxtClear(Var T:TText);Begin
 While T.N>0 do Begin
  FreeLn(T.L^[T.N-1]);
  Dec(T.N);
 End;
 T.Top:=0;T.Left:=0;T.CL:=0;T.CC:=0;T.MarkOn:=False;
 T.Modified:=False;
End;

{ ajout en fin avec une limite (tampon arriere) }
Procedure TxtAddLim(Var T:TText;S:String;Lim:LongInt);Begin
 If Lim<100 Then Lim:=100;
 If T.N>=Lim Then Begin
  TxtDel(T,0);
  If T.Top>0 Then Dec(T.Top);
  If T.CL>0 Then Dec(T.CL);
  If T.ML>0 Then Dec(T.ML);
 End;
 TxtAdd(T,S);
End;

Function ExpandTabs(S:String):String;
Var
 R:String;
 J:LongInt;
Begin
 R:='';
 For J:=1 to Length(S)do
  If S[J]=#9 Then Begin
   Repeat R:=R+' ';Until(Length(R)mod 8=0)or(Length(R)>=MaxLineLen);
  End
   Else
  If Length(R)<MaxLineLen Then R:=R+S[J];
 ExpandTabs:=R;
End;

{ lecture d'un fichier texte (les lignes trop longues sont coupees) }
Function TxtLoad(Var T:TText;Name:String):Boolean;
Var
 H,N,J:LongInt;
 Buf:TXBuf;
 S:String;
 C:Char;
Begin
 TxtLoad:=False;
 H:=FxOpenR(Name);
 If H=-1 Then Exit;
 TxtClear(T);
 S:='';
 Repeat
  N:=FxRead(H,Buf,0,8192);
  If N<=0 Then Break;
  For J:=0 to N-1 do Begin
   C:=Chr(Buf[J]);
   If C=#10 Then Begin
    TxtAdd(T,ExpandTabs(S));S:='';
   End
    Else
   If C=#13 Then
    Else
   If C=#26 Then
    Else
   Begin
    If Length(S)>=250 Then Begin TxtAdd(T,ExpandTabs(S));S:='';End;
    S:=S+C;
   End;
  End;
 Until False;
 If S<>''Then TxtAdd(T,ExpandTabs(S));
 FxClose(H);
 If T.N=0 Then TxtAdd(T,'');
 T.Name:=Name;
 T.Modified:=False;
 TxtLoad:=True;
End;

Function TxtSaveRange(Var T:TText;Name:String;L1,L2:LongInt;Append:Boolean):Boolean;
Var
 H,J:LongInt;
Begin
 TxtSaveRange:=False;
 If Append Then H:=FxAppend(Name)Else H:=FxCreate(Name);
 If H=-1 Then Exit;
 For J:=L1 to L2 do FxWriteStr(H,TxtGet(T,J)+#13#10);
 FxClose(H);
 TxtSaveRange:=True;
End;

{ ---- presse-papiers du systeme ---- }
Procedure ClipSetText(Var T:TText;L1,C1,L2,C2:LongInt);
Var
 Size,Len,J,A,Z,K:LongInt;
 B:PBytes;
 S:String;
Begin
 Size:=16;
 For J:=L1 to L2 do Size:=Size+Length(TxtGet(T,J))+2;
 GetMem(B,Size);
 Len:=0;
 For J:=L1 to L2 do Begin
  S:=TxtGet(T,J);
  If J=L1 Then A:=C1 Else A:=0;
  If J=L2 Then Z:=C2 Else Z:=Length(S);
  If Z>Length(S)Then Z:=Length(S);
  For K:=A+1 to Z do Begin B^[Len]:=S[K];Inc(Len);End;
  If J<L2 Then Begin
   B^[Len]:=#13;Inc(Len);B^[Len]:=#10;Inc(Len);
  End;
 End;
 B^[Len]:=#0;
 KTaskCtl(140,LongInt(B),Len,0);
 FreeMem(B,Size);
End;

Procedure ClipSetStr(S:String);Begin
 KTaskCtl(140,LongInt(@S[1]),Length(S),0);
End;

{ presse-papiers -> tampon Clip (lignes) }
Procedure ClipLoad;
Var
 N,J,Sz:LongInt;
 B:PBytes;
 S:String;
Begin
 TxtClear(Clip);
 Sz:=KTaskCtl(141,0,0,0);
 If Sz>0 Then Begin
  GetMem(B,Sz+8);
  N:=KTaskCtl(141,LongInt(B),Sz+8,0);
  S:='';
  For J:=0 to N-1 do Begin
   If B^[J]=#10 Then Begin TxtAdd(Clip,S);S:='';End Else
   If B^[J]=#13 Then Else
   If B^[J]=#0 Then Else
   Begin
    If Length(S)>=250 Then Begin TxtAdd(Clip,S);S:='';End;
    S:=S+B^[J];
   End;
  End;
  If S<>''Then TxtAdd(Clip,S);
  FreeMem(B,Sz+8);
 End;
 Clip.Modified:=False;
End;

{ ---- marque ---- }
Procedure MarkRange(Var T:TText;Var L1,C1,L2,C2:LongInt);Begin
 If(T.ML<T.CL)or((T.ML=T.CL)and(T.MC<=T.CC))Then Begin
  L1:=T.ML;C1:=T.MC;L2:=T.CL;C2:=T.CC;
 End
  Else
 Begin
  L1:=T.CL;C1:=T.CC;L2:=T.ML;C2:=T.MC;
 End;
End;

Function InMark(Var T:TText;L,C:LongInt):Boolean;
Var
 L1,C1,L2,C2:LongInt;
Begin
 InMark:=False;
 If Not T.MarkOn Then Exit;
 MarkRange(T,L1,C1,L2,C2);
 If(L<L1)or(L>L2)Then Exit;
 If(L=L1)and(C<C1)Then Exit;
 If(L=L2)and(C>=C2)Then Exit;
 InMark:=True;
End;

Procedure MarkCopy(Var T:TText);
Var
 L1,C1,L2,C2:LongInt;
Begin
 If Not T.MarkOn Then Begin
  { sans marque : la ligne courante }
  ClipSetText(T,T.CL,0,T.CL,255);
  Exit;
 End;
 MarkRange(T,L1,C1,L2,C2);
 ClipSetText(T,L1,C1,L2,C2);
End;

Procedure MarkDelete(Var T:TText);
Var
 L1,C1,L2,C2,J:LongInt;
 S:String;
Begin
 If Not T.MarkOn Then Exit;
 MarkRange(T,L1,C1,L2,C2);
 S:=Copy(TxtGet(T,L1),1,C1)+Copy(TxtGet(T,L2),C2+1,255);
 For J:=L2 downto L1+1 do TxtDel(T,J);
 TxtSet(T,L1,S);
 T.CL:=L1;T.CC:=C1;T.MarkOn:=False;
End;

{ insertion du presse-papiers au curseur }
Procedure PasteInto(Var T:TText);
Var
 J:LongInt;
 Head,Tail:String;
Begin
 ClipLoad;
 If Clip.N=0 Then Exit;
 If T.N=0 Then TxtAdd(T,'');
 Head:=Copy(TxtGet(T,T.CL),1,T.CC);
 Tail:=Copy(TxtGet(T,T.CL),T.CC+1,255);
 If Length(Head)<T.CC Then Head:=PadRight(Head,T.CC);
 TxtSet(T,T.CL,Copy(Head+TxtGet(Clip,0),1,MaxLineLen));
 For J:=1 to Clip.N-1 do TxtIns(T,T.CL+J,TxtGet(Clip,J));
 T.CL:=T.CL+Clip.N-1;
 T.CC:=Length(TxtGet(T,T.CL));
 TxtSet(T,T.CL,Copy(TxtGet(T,T.CL)+Tail,1,MaxLineLen));
End;

{ noms de fichiers trouves dans un texte (Etiqueter) }
Function LooksLikeFile(W:String):Boolean;
Var
 P:LongInt;
Begin
 LooksLikeFile:=False;
 While(W<>'')and(W[Length(W)]in[',','.',';',')',':'])do Delete(W,Length(W),1);
 While(W<>'')and(W[1]in['(','"',''''])do Delete(W,1,1);
 P:=Pos('.',W);
 If(P<2)or(P>9)or(Length(W)-P>3)or(Length(W)-P<1)Then Exit;
 For P:=1 to Length(W)do If Not(UpC(W[P])in['A'..'Z','0'..'9','.','_','-','$','!','#','&','@'])Then Exit;
 LooksLikeFile:=True;
End;

Function CleanWord(W:String):String;Begin
 While(W<>'')and(W[Length(W)]in[',','.',';',')',':'])do Delete(W,Length(W),1);
 While(W<>'')and(W[1]in['(','"',''''])do Delete(W,1,1);
 CleanWord:=StrUp(W);
End;

Var
 TagList:String;   { fichiers etiquetes (separes par des espaces) }

Procedure TagFiles(Var T:TText);
Var
 L1,C1,L2,C2,J,N:LongInt;
 S,W:String;
Begin
 If T.MarkOn Then MarkRange(T,L1,C1,L2,C2)Else Begin L1:=T.CL;L2:=T.CL;End;
 N:=0;
 For J:=L1 to L2 do Begin
  S:=TxtGet(T,J)+' ';
  W:='';
  While S<>''do Begin
   If S[1]in[' ',#9,'|']Then Begin
    If LooksLikeFile(W)and(Pos(CleanWord(W)+' ',TagList+' ')=0)and(Length(TagList)<230)Then Begin
     If TagList<>''Then TagList:=TagList+' ';
     TagList:=TagList+CleanWord(W);
     Inc(N);
    End;
    W:='';
   End
    Else
   W:=W+S[1];
   Delete(S,1,1);
  End;
 End;
 If N=0 Then Beep;
 T.MarkOn:=False;
End;

{ ---- recherche ---- }
Function TxtFind(Var T:TText;S:String;FromNext:Boolean):Boolean;
Var
 L,C,P:LongInt;
 Line:String;
Begin
 TxtFind:=False;
 If S=''Then Exit;
 L:=T.CL;C:=T.CC;
 If FromNext Then Inc(C);
 While L<T.N do Begin
  Line:=Copy(TxtGet(T,L),C+1,255);
  P:=PosI(S,Line);
  If P>0 Then Begin
   T.CL:=L;T.CC:=C+P-1;
   T.ML:=L;T.MC:=T.CC+Length(S);
   T.MarkOn:=False;
   TxtFind:=True;
   Exit;
  End;
  Inc(L);C:=0;
 End;
End;

Function TxtReplaceAll(Var T:TText;F,R:String):LongInt;
Var
 L,P,N,C:LongInt;
 S,Done:String;
Begin
 N:=0;
 If F='' Then Begin TxtReplaceAll:=0;Exit;End;
 For L:=0 to T.N-1 do Begin
  S:=TxtGet(T,L);Done:='';
  C:=0;
  Repeat
   P:=PosI(F,S);
   If P=0 Then Break;
   Done:=Done+Copy(S,1,P-1)+R;
   Delete(S,1,P+Length(F)-1);
   Inc(N);Inc(C);
  Until C>100;
  If C>0 Then TxtSet(T,L,Copy(Done+S,1,MaxLineLen));
 End;
 TxtReplaceAll:=N;
End;

{ filtre : retire le 8e bit et les caracteres de controle }
Procedure TxtFilter(Var T:TText);
Var
 L,J:LongInt;
 S,R:String;
Begin
 For L:=0 to T.N-1 do Begin
  S:=TxtGet(T,L);R:='';
  For J:=1 to Length(S)do Begin
   If Ord(S[J])>=128 Then S[J]:=Chr(Ord(S[J])and 127);
   If S[J]>=' ' Then R:=R+S[J];
  End;
  If R<>S Then TxtSet(T,L,R);
 End;
End;

{ reformater le paragraphe courant a la marge }
Procedure TxtReformat(Var T:TText;Margin:LongInt);
Var
 L1,L2,J:LongInt;
 All,W,Cur,Ind:String;
Begin
 If Margin<20 Then Margin:=72;
 L1:=T.CL;
 While(L1>0)and(TrimSp(TxtGet(T,L1-1))<>'')do Dec(L1);
 L2:=T.CL;
 While(L2<T.N-1)and(TrimSp(TxtGet(T,L2+1))<>'')do Inc(L2);
 If TrimSp(TxtGet(T,L1))=''Then Exit;
 Ind:='';
 W:=TxtGet(T,L1);
 While(Length(Ind)<Length(W))and(W[Length(Ind)+1]=' ')do Ind:=Ind+' ';
 { mots du paragraphe, reecrits ligne par ligne }
 Cur:=Ind;
 J:=L1;
 All:='';
 While L1<=L2 do Begin
  All:=TrimSp(TxtGet(T,L1))+' ';
  TxtDel(T,L1);Dec(L2);
  While All<>''do Begin
   W:='';
   While(All<>'')and(All[1]<>' ')do Begin W:=W+All[1];Delete(All,1,1);End;
   While(All<>'')and(All[1]=' ')do Delete(All,1,1);
   If W<>''Then Begin
    If(Length(Cur)+Length(W)+1>Margin)and(TrimSp(Cur)<>'')Then Begin
     TxtIns(T,J,Cur);Inc(J);Inc(L1);Inc(L2);
     Cur:=Ind;
    End;
    If TrimSp(Cur)<>''Then Cur:=Cur+' ';
    Cur:=Cur+W;
   End;
  End;
 End;
 If TrimSp(Cur)<>''Then Begin TxtIns(T,J,Cur);Inc(J);End;
 T.CL:=J;
 If T.CL>=T.N Then T.CL:=T.N-1;
 T.CC:=0;
End;

{ ==================================================================== }
{ Fenetre de texte : dessin et touches communes                        }
{ ==================================================================== }

Procedure TxtClamp(Var T:TText;H,W:LongInt);Begin
 If T.N=0 Then TxtAdd(T,'');
 If T.CL>=T.N Then T.CL:=T.N-1;
 If T.CL<0 Then T.CL:=0;
 If T.CC<0 Then T.CC:=0;
 If T.CC>MaxLineLen Then T.CC:=MaxLineLen;
 If H<1 Then H:=1;
 If W<1 Then W:=1;
 If T.CL<T.Top Then T.Top:=T.CL;
 If T.CL>=T.Top+H Then T.Top:=T.CL-H+1;
 If T.Top<0 Then T.Top:=0;
 If T.CC<T.Left Then T.Left:=T.CC;
 If T.CC>=T.Left+W Then T.Left:=T.CC-W+1;
End;

{ dessin du texte dans le rectangle (X1,Y1)-(X2,Y2) }
Procedure TxtDraw(Var T:TText;X1,Y1,X2,Y2:LongInt;A,AMark:Byte;ShowCur:Boolean);
Var
 Y,X,L,C:LongInt;
 S:String;
 Ch:Char;
Begin
 TxtClamp(T,Y2-Y1+1,X2-X1+1);
 For Y:=Y1 to Y2 do Begin
  L:=T.Top+Y-Y1;
  If L<T.N Then S:=T.L^[L]^ Else S:='';
  For X:=X1 to X2 do Begin
   C:=T.Left+X-X1;
   If C<Length(S)Then Ch:=S[C+1]Else Ch:=' ';
   If(L<T.N)and InMark(T,L,C)Then PutC(X,Y,Ch,AMark)Else PutC(X,Y,Ch,A);
  End;
 End;
 If ShowCur Then Begin
  CurOn:=True;
  CurX:=X1+T.CC-T.Left;CurY:=Y1+T.CL-T.Top;
 End;
End;

Var
 InsMode:Boolean;

{ deplacements (lecture seule ou non) ; Shift etend la marque ; rend True
  si la touche a ete traitee }
Function TxtMove(Var T:TText;H:LongInt;ReadOnly:Boolean):Boolean;
Var
 OL,OC:LongInt;
 Moved:Boolean;
Begin
 TxtMove:=True;
 OL:=T.CL;OC:=T.CC;Moved:=True;
 If EvCh=0 Then Case EvSc of
  kUp:Dec(T.CL);
  kDown:Inc(T.CL);
  kLeft:If T.CC>0 Then Dec(T.CC)Else If T.CL>0 Then Begin Dec(T.CL);T.CC:=Length(TxtGet(T,T.CL));End;
  kRight:Inc(T.CC);
  kHome:T.CC:=0;
  kEnd:T.CC:=Length(TxtGet(T,T.CL));
  kPgUp:Begin T.CL:=T.CL-H+1;T.Top:=T.Top-H+1;End;
  kPgDn:Begin T.CL:=T.CL+H-1;T.Top:=T.Top+H-1;End;
  kCtPgUp:Begin T.CL:=0;T.CC:=0;End;
  kCtPgDn:Begin T.CL:=T.N-1;T.CC:=0;End;
  kCtLeft:Begin
   If T.CC>Length(TxtGet(T,T.CL))Then T.CC:=Length(TxtGet(T,T.CL));
   While(T.CC>0)and(TxtGet(T,T.CL)[T.CC]=' ')do Dec(T.CC);
   While(T.CC>0)and(TxtGet(T,T.CL)[T.CC]<>' ')do Dec(T.CC);
  End;
  kCtRight:Begin
   While(T.CC<Length(TxtGet(T,T.CL)))and(TxtGet(T,T.CL)[T.CC+1]<>' ')do Inc(T.CC);
   While(T.CC<Length(TxtGet(T,T.CL)))and(TxtGet(T,T.CL)[T.CC+1]=' ')do Inc(T.CC);
  End;
  Else Moved:=False;
 End
  Else
 Case EvCh of
  5:Dec(T.CL);   { ^E }
  24:Inc(T.CL);  { ^X }
  19:If T.CC>0 Then Dec(T.CC); { ^S }
  4:Inc(T.CC);   { ^D }
  18:Begin T.CL:=T.CL-H+1;T.Top:=T.Top-H+1;End; { ^R }
  3:Begin T.CL:=T.CL+H-1;T.Top:=T.Top+H-1;End;  { ^C }
  Else Moved:=False;
 End;
 If Not Moved Then Begin
  TxtMove:=False;
  Exit;
 End;
 If T.CL>=T.N Then T.CL:=T.N-1;
 If T.CL<0 Then T.CL:=0;
 If T.Top<0 Then T.Top:=0;
 If ReadOnly and(T.CC>MaxLineLen)Then T.CC:=MaxLineLen;
 If KShift and(EvCh=0)Then Begin
  If Not T.MarkOn Then Begin
   T.MarkOn:=True;T.ML:=OL;T.MC:=OC;
  End;
 End;
End;

{ edition : rend True si la touche a ete traitee }
Function TxtEditKey(Var T:TText):Boolean;
Var
 S,Ind:String;
 J:LongInt;
Begin
 TxtEditKey:=True;
 S:=TxtGet(T,T.CL);
 If EvCh=0 Then Case EvSc of
  kIns:InsMode:=Not InsMode;
  kDel:Begin
   If T.MarkOn Then MarkDelete(T)
    Else
   If T.CC<Length(S)Then Begin
    Delete(S,T.CC+1,1);TxtSet(T,T.CL,S);
   End
    Else
   If T.CL<T.N-1 Then Begin
    S:=PadRight(S,T.CC)+TxtGet(T,T.CL+1);
    TxtSet(T,T.CL,Copy(S,1,MaxLineLen));
    TxtDel(T,T.CL+1);
   End;
  End;
  Else TxtEditKey:=False;
 End
  Else
 Case EvCh of
  8:Begin { retour arriere }
   If T.MarkOn Then MarkDelete(T)
    Else
   If T.CC>0 Then Begin
    If T.CC<=Length(S)Then Begin
     Delete(S,T.CC,1);TxtSet(T,T.CL,S);
    End;
    Dec(T.CC);
   End
    Else
   If T.CL>0 Then Begin
    T.CC:=Length(TxtGet(T,T.CL-1));
    TxtSet(T,T.CL-1,Copy(TxtGet(T,T.CL-1)+S,1,MaxLineLen));
    TxtDel(T,T.CL);
    Dec(T.CL);
   End;
  End;
  13:Begin
   Ind:='';
   If AutoIndent Then While(Length(Ind)<Length(S))and(S[Length(Ind)+1]=' ')do Ind:=Ind+' ';
   If T.CC>Length(S)Then T.CC:=Length(S);
   TxtSet(T,T.CL,Copy(S,1,T.CC));
   TxtIns(T,T.CL+1,Ind+Copy(S,T.CC+1,255));
   Inc(T.CL);T.CC:=Length(Ind);
  End;
  25:Begin { ^Y : effacer la ligne }
   TxtDel(T,T.CL);
   If T.N=0 Then TxtAdd(T,'');
   T.CC:=0;
  End;
  9:Begin
   Repeat
    If T.CC>=Length(S)Then S:=S+' ' Else If InsMode Then Insert(' ',S,T.CC+1);
    Inc(T.CC);
   Until(T.CC mod 8=0)or(Length(S)>=MaxLineLen);
   TxtSet(T,T.CL,S);
  End;
  32..255:Begin
   If T.MarkOn Then Begin MarkDelete(T);S:=TxtGet(T,T.CL);End;
   If T.CC>Length(S)Then S:=PadRight(S,T.CC);
   If InsMode or(T.CC>=Length(S))Then Begin
    If Length(S)>=MaxLineLen Then Begin Beep;Exit;End;
    Insert(Chr(EvCh),S,T.CC+1);
   End
    Else
   S[T.CC+1]:=Chr(EvCh);
   Inc(T.CC);
   { retour automatique a la marge }
   If(EdMargin>10)and(T.CC>EdMargin)and(Pos(' ',S)>0)and(T.CC>=Length(S))Then Begin
    J:=Length(S);
    While(J>1)and(S[J]<>' ')do Dec(J);
    If J>1 Then Begin
     TxtSet(T,T.CL,Copy(S,1,J-1));
     TxtIns(T,T.CL+1,Copy(S,J+1,255));
     Inc(T.CL);T.CC:=Length(S)-J;
     Exit;
    End;
   End;
   TxtSet(T,T.CL,S);
  End;
  Else TxtEditKey:=False;
 End;
End;

{ ==================================================================== }
{ Terminal : TTY, ANSI-BBS, VT102, VT52, AVATAR/0+, PRISM               }
{ ==================================================================== }

Const
 AnsiToPc:Array[0..7]of Byte=(0,4,2,6,1,5,3,7);
 { VT102 : caracteres graphiques de ` a ~ (page de code 437) }
 VtGraph:String[31]=#4#177'????'#248#241'??'#217#191#218#192#197#196#196#196#196#196#195#180#193#194#179#243#242#227#216#156#250;

Procedure LineDone(S:String);Forward;
Procedure StartAutoZmodem;Forward;
Procedure LogChar(C:LongInt);Forward;

Procedure TermAttr;
Var
 F,B:LongInt;
Begin
 F:=TFg;B:=TBg;
 If TRev Then Begin F:=TBg;B:=TFg;End;
 If TBold Then F:=F or 8;
 TAttr:=(F and 15)or((B and 7)shl 4);
 If TBlink Then TAttr:=TAttr or $80;
End;

Procedure TermSetPcAttr(A:LongInt);Begin
 TFg:=A and 7;TBold:=(A and 8)<>0;TBg:=(A shr 4)and 7;TBlink:=(A and $80)<>0;TRev:=False;
 TermAttr;
End;

Procedure TermReset;Begin
 TFg:=7;TBg:=0;TBold:=False;TRev:=False;TBlink:=False;
 TermAttr;
 TTop:=0;TBot:=TermH-1;
 TEsc:=0;TOrigin:=False;TInsert:=False;TWrapPend:=False;TCurVis:=True;
 TAppCur:=False;TAppPad:=False;TG0:=0;TG1:=0;TGL:=0;
End;

Procedure TermClearRange(A,Z:LongInt);
Var
 J:LongInt;
Begin
 If A<0 Then A:=0;
 If Z>TermW*TermH-1 Then Z:=TermW*TermH-1;
 For J:=A to Z do TCell[J]:=32 or(TAttr shl 8);
End;

Procedure TermClear;Begin
 TermClearRange(0,TermW*TermH-1);
 TX:=0;TY:=0;
End;

Function TermRowText(Y:LongInt):String;
Var
 S:String;
 X:LongInt;
Begin
 S:='';
 For X:=0 to TermW-1 do If X<MaxLineLen Then S:=S+Chr(TCell[Y*TermW+X]and 255);
 While(S<>'')and(S[Length(S)]=' ')do Delete(S,Length(S),1);
 TermRowText:=S;
End;

Procedure TermScrollUp(A,Z,N:LongInt);
Var
 J:LongInt;
Begin
 For J:=1 to N do Begin
  If(A=0)and Capture Then TxtAddLim(Bk,TermRowText(0),BackLimit);
  If Z>A Then Move(TCell[(A+1)*TermW],TCell[A*TermW],(Z-A)*TermW*2);
  TermClearRange(Z*TermW,Z*TermW+TermW-1);
 End;
End;

Procedure TermScrollDown(A,Z,N:LongInt);
Var
 J:LongInt;
Begin
 For J:=1 to N do Begin
  If Z>A Then Move(TCell[A*TermW],TCell[(A+1)*TermW],(Z-A)*TermW*2);
  TermClearRange(A*TermW,A*TermW+TermW-1);
 End;
End;

Procedure TermLF;Begin
 If TY=TBot Then TermScrollUp(TTop,TBot,1)Else
 If TY<TermH-1 Then Inc(TY);
End;

Procedure TermRevLF;Begin
 If TY=TTop Then TermScrollDown(TTop,TBot,1)Else
 If TY>0 Then Dec(TY);
End;

Procedure TermPutChar(C:LongInt);
Var
 P:LongInt;
Begin
 If TWrapPend Then Begin
  TWrapPend:=False;
  If AutoWrap Then Begin TX:=0;TermLF;End;
 End;
 If(TGL=1)and(TermType in[tmVT102,tmVT52])and(C>=96)and(C<=126)Then C:=Ord(VtGraph[C-95]);
 P:=TY*TermW+TX;
 If TInsert and(TX<TermW-1)Then Move(TCell[P],TCell[P+1],(TermW-TX-1)*2);
 TCell[P]:=(C and 255)or(TAttr shl 8);
 If TX<TermW-1 Then Inc(TX)Else TWrapPend:=True;
End;

Procedure TermGoto(R,C:LongInt);Begin
 If TOrigin Then R:=R+TTop;
 If R<0 Then R:=0;
 If R>TermH-1 Then R:=TermH-1;
 If C<0 Then C:=0;
 If C>TermW-1 Then C:=TermW-1;
 TY:=R;TX:=C;TWrapPend:=False;
End;

{ reponse au correspondant (DSR, DA, identification) }
Procedure TermReply(S:String);Begin
 If Not XfActive Then ComPutS(S);
End;

{ ---- musique ANSI (fil separe : DosBeep bloque) ---- }
Var
 MusBuf:String;
 MusBusy:Boolean;

Function MusThread(Arg:LongInt):LongInt;
Const
 Semi:Array[0..6]of LongInt=(9,11,0,2,4,5,7);
 Freq:Array[0..11]of LongInt=(262,277,294,311,330,349,370,392,415,440,466,494);
Var
 S:String;
 J,Oc,Ln,Tp,N,F,D,Dots:LongInt;
 C:Char;
 Function Num(Def:LongInt):LongInt;
 Var
  V:LongInt;
  Got:Boolean;
 Begin
  V:=0;Got:=False;
  While(J<=Length(S))and(S[J]in['0'..'9'])do Begin
   V:=V*10+Ord(S[J])-48;Inc(J);Got:=True;
  End;
  If Got Then Num:=V Else Num:=Def;
 End;
Begin
 S:=StrUp(MusBuf);
 Oc:=4;Ln:=4;Tp:=120;J:=1;
 While J<=Length(S)do Begin
  C:=S[J];Inc(J);
  Case C of
   'T':Begin Tp:=Num(120);If Tp<32 Then Tp:=32;End;
   'O':Oc:=Num(4)and 7;
   'L':Begin Ln:=Num(4);If Ln<1 Then Ln:=4;End;
   '<':If Oc>0 Then Dec(Oc);
   '>':If Oc<7 Then Inc(Oc);
   'P':Begin
    N:=Num(Ln);If N<1 Then N:=4;
    DosSleep((240000 div Tp)div N);
   End;
   'A'..'G','N':Begin
    If C='N' Then Begin
     N:=Num(0);
     If N=0 Then Begin DosSleep(50);Continue;End;
     F:=Freq[(N-1)mod 12];N:=(N-1)div 12;
    End
     Else
    Begin
     N:=Semi[Ord(C)-65];
     If(J<=Length(S))and(S[J]in['#','+'])Then Begin Inc(N);Inc(J);End Else
     If(J<=Length(S))and(S[J]='-')Then Begin Dec(N);Inc(J);End;
     If N<0 Then N:=N+12;
     F:=Freq[N mod 12];N:=Oc;
    End;
    While N>4 do Begin F:=F*2;Dec(N);End;
    While N<4 do Begin F:=F div 2;Inc(N);End;
    D:=Num(Ln);If D<1 Then D:=Ln;
    D:=(240000 div Tp)div D;
    Dots:=D;
    While(J<=Length(S))and(S[J]='.')do Begin Dots:=Dots div 2;D:=D+Dots;Inc(J);End;
    If F<37 Then F:=37;
    DosBeep(F,(D*7)div 8);
    DosSleep(D div 8);
   End;
  End;
 End;
 MusBusy:=False;
 MusThread:=0;
End;

Procedure MusicPlay(S:String);
Var
 Tid:LongInt;
Begin
 If Not Music or MusBusy or TestMode Then Exit;
 While(S<>'')and(UpC(S[1])in['F','B','N','L','S'])and(Length(S)>1)and Not(UpC(S[2])in['#','+','-','0'..'9'])do Delete(S,1,1);
 MusBuf:=S;MusBusy:=True;
 If DosCreateThread(LongInt(@Tid),LongInt(@MusThread),0,0,65536)<>0 Then MusBusy:=False;
End;

{ ---- SGR ---- }
Procedure TermSGR;
Var
 J,P:LongInt;
Begin
 If TNParm=0 Then Begin TNParm:=1;TParm[0]:=0;End;
 For J:=0 to TNParm-1 do Begin
  P:=TParm[J];
  Case P of
   0:Begin TFg:=7;TBg:=0;TBold:=False;TRev:=False;TBlink:=False;End;
   1:TBold:=True;
   2,22:TBold:=False;
   4:If TermType=tmVT102 Then TFg:=1;
   5,6:TBlink:=True;
   7:TRev:=True;
   8:TFg:=TBg;
   25:TBlink:=False;
   27:TRev:=False;
   30..37:TFg:=AnsiToPc[P-30];
   39:TFg:=7;
   40..47:TBg:=AnsiToPc[P-40];
   49:TBg:=0;
   90..97:Begin TFg:=AnsiToPc[P-90];TBold:=True;End;
  End;
 End;
 TermAttr;
End;

Function Parm(J,Def:LongInt):LongInt;Begin
 If(J>=TNParm)or(TParm[J]<=0)Then Parm:=Def Else Parm:=TParm[J];
End;

Procedure TermCSI(C:Char);
Var
 J,N,P:LongInt;
Begin
 Case C of
  'A':Begin TY:=TY-Parm(0,1);If TY<TTop Then If TY+Parm(0,1)>=TTop Then TY:=TTop;If TY<0 Then TY:=0;TWrapPend:=False;End;
  'B','e':Begin TY:=TY+Parm(0,1);If TY>TBot Then If TY-Parm(0,1)<=TBot Then TY:=TBot;If TY>TermH-1 Then TY:=TermH-1;TWrapPend:=False;End;
  'C','a':Begin TX:=MinL(TermW-1,TX+Parm(0,1));TWrapPend:=False;End;
  'D':Begin TX:=MaxL(0,TX-Parm(0,1));TWrapPend:=False;End;
  'E':Begin TX:=0;For J:=1 to Parm(0,1)do TermLF;End;
  'F':Begin TX:=0;TY:=MaxL(0,TY-Parm(0,1));End;
  'G','`':TX:=MinL(TermW-1,Parm(0,1)-1);
  'd':TermGoto(Parm(0,1)-1,TX);
  'H','f':TermGoto(Parm(0,1)-1,Parm(1,1)-1);
  'J':Case Parm(0,0)of
   0:TermClearRange(TY*TermW+TX,TermW*TermH-1);
   1:TermClearRange(0,TY*TermW+TX);
   2:Begin
    TermClearRange(0,TermW*TermH-1);
    { ANSI-BBS : ESC[2J replace le curseur en haut }
    If TermType<>tmVT102 Then Begin TX:=0;TY:=0;End;
   End;
  End;
  'K':Case Parm(0,0)of
   0:TermClearRange(TY*TermW+TX,TY*TermW+TermW-1);
   1:TermClearRange(TY*TermW,TY*TermW+TX);
   2:TermClearRange(TY*TermW,TY*TermW+TermW-1);
  End;
  'X':TermClearRange(TY*TermW+TX,TY*TermW+MinL(TermW-1,TX+Parm(0,1)-1));
  'L':If(TY>=TTop)and(TY<=TBot)Then TermScrollDown(TY,TBot,Parm(0,1));
  'M':If(TY>=TTop)and(TY<=TBot)Then Begin
   { pour les BBS, ESC[M est souvent de la musique (traitee avant) }
   N:=Parm(0,1);
   For J:=1 to N do Begin
    If TBot>TY Then Move(TCell[(TY+1)*TermW],TCell[TY*TermW],(TBot-TY)*TermW*2);
    TermClearRange(TBot*TermW,TBot*TermW+TermW-1);
   End;
  End;
  '@':Begin
   N:=MinL(Parm(0,1),TermW-TX);P:=TY*TermW+TX;
   If TermW-TX-N>0 Then Move(TCell[P],TCell[P+N],(TermW-TX-N)*2);
   TermClearRange(P,P+N-1);
  End;
  'P':Begin
   N:=MinL(Parm(0,1),TermW-TX);P:=TY*TermW+TX;
   If TermW-TX-N>0 Then Move(TCell[P+N],TCell[P],(TermW-TX-N)*2);
   TermClearRange(TY*TermW+TermW-N,TY*TermW+TermW-1);
  End;
  'S':TermScrollUp(TTop,TBot,Parm(0,1));
  'T':TermScrollDown(TTop,TBot,Parm(0,1));
  'm':TermSGR;
  's':Begin TSavX:=TX;TSavY:=TY;TSavA:=TAttr;End;
  'u':Begin TX:=TSavX;TY:=TSavY;End;
  'r':Begin
   TTop:=Parm(0,1)-1;TBot:=Parm(1,TermH)-1;
   If TBot>TermH-1 Then TBot:=TermH-1;
   If TTop>=TBot Then Begin TTop:=0;TBot:=TermH-1;End;
   TermGoto(0,0);
  End;
  'n':Case Parm(0,0)of
   5:TermReply(#27'[0n');
   6:TermReply(#27'['+IStr(TY+1)+';'+IStr(TX+1)+'R');
  End;
  'c':If TermType=tmVT102 Then TermReply(#27'[?6c')Else TermReply(#27'[?1;0c');
  'h','l':For J:=0 to TNParm-1 do Begin
   If TPriv='?' Then Case TParm[J]of
    1:TAppCur:=C='h';
    6:Begin TOrigin:=C='h';TermGoto(0,0);End;
    7:AutoWrap:=C='h';
    25:TCurVis:=C='h';
   End
    Else
   If TParm[J]=4 Then TInsert:=C='h';
  End;
 End;
End;

{ AVATAR/0+ : ^V et ses arguments }
Function AvArgs(C:LongInt):LongInt;Begin
 Case C of
  1:AvArgs:=1;     { attribut }
  8:AvArgs:=2;     { aller a }
  10,11:AvArgs:=5; { defilement de zone }
  12:AvArgs:=3;    { effacer une zone }
  13:AvArgs:=4;    { remplir une zone }
  25:AvArgs:=1;    { motif : longueur, puis le motif et le nombre }
  Else AvArgs:=0;
 End;
End;

Procedure AvDo;
Var
 C,N,X,Y,X1,Y1,X2,Y2,J:LongInt;
Begin
 C:=Ord(AvBuf[1]);
 Case C of
  1:Begin TermSetPcAttr(Ord(AvBuf[2])and $7F);End;
  2:Begin TBlink:=True;TermAttr;End;
  3:If TY>0 Then Dec(TY);
  4:If TY<TermH-1 Then Inc(TY);
  5:If TX>0 Then Dec(TX);
  6:If TX<TermW-1 Then Inc(TX);
  7:TermClearRange(TY*TermW+TX,TY*TermW+TermW-1);
  8:TermGoto(Ord(AvBuf[2])-1,Ord(AvBuf[3])-1);
  9:TInsert:=True;
  10,11:Begin
   N:=Ord(AvBuf[2]);Y1:=Ord(AvBuf[3])-1;X1:=Ord(AvBuf[4])-1;Y2:=Ord(AvBuf[5])-1;X2:=Ord(AvBuf[6])-1;
   If X1<0 Then X1:=0;If X2>TermW-1 Then X2:=TermW-1;
   If Y1<0 Then Y1:=0;If Y2>TermH-1 Then Y2:=TermH-1;
   For J:=1 to N do Begin
    If C=10 Then Begin
     For Y:=Y1 to Y2-1 do For X:=X1 to X2 do TCell[Y*TermW+X]:=TCell[(Y+1)*TermW+X];
     For X:=X1 to X2 do TCell[Y2*TermW+X]:=32 or(TAttr shl 8);
    End
     Else
    Begin
     For Y:=Y2 downto Y1+1 do For X:=X1 to X2 do TCell[Y*TermW+X]:=TCell[(Y-1)*TermW+X];
     For X:=X1 to X2 do TCell[Y1*TermW+X]:=32 or(TAttr shl 8);
    End;
   End;
  End;
  12,13:Begin
   If C=12 Then Begin
    TermSetPcAttr(Ord(AvBuf[2]));J:=32;Y2:=Ord(AvBuf[3]);X2:=Ord(AvBuf[4]);
   End
    Else
   Begin
    TermSetPcAttr(Ord(AvBuf[2]));J:=Ord(AvBuf[3]);Y2:=Ord(AvBuf[4]);X2:=Ord(AvBuf[5]);
   End;
   For Y:=TY to MinL(TermH-1,TY+Y2)do For X:=TX to MinL(TermW-1,TX+X2)do TCell[Y*TermW+X]:=J or(TAttr shl 8);
  End;
  14:Begin
   J:=TY*TermW+TX;
   If TX<TermW-1 Then Move(TCell[J+1],TCell[J],(TermW-TX-1)*2);
   TCell[TY*TermW+TermW-1]:=32 or(TAttr shl 8);
  End;
  25:Begin
   { motif : AvBuf[2]=longueur, puis motif, puis nombre }
   N:=Ord(AvBuf[Length(AvBuf)]);
   For J:=1 to N do For X:=3 to Length(AvBuf)-1 do TermPutChar(Ord(AvBuf[X]));
  End;
 End;
 If C<>9 Then TInsert:=False;
End;

Var
 AutoZ:String[8];
 TermLastCR:Boolean;

{ caractere recu (ou local) : emulation }
Procedure TermProcess(C:LongInt);
Var
 N:LongInt;
Begin
 { ZMODEM automatique : **^XB00 }
 If ZAutoDown and Not XfActive Then Begin
  If Length(AutoZ)>=6 Then Delete(AutoZ,1,1);
  AutoZ:=AutoZ+Chr(C);
  If AutoZ='**'#24'B00' Then Begin
   AutoZ:='';
   StartAutoZmodem;
   Exit;
  End;
 End;
 Case TEsc of
  0:Begin
   Case C of
    0:;
    7:If Bell Then Beep;
    8:Begin
     If TX>0 Then Dec(TX);
     TWrapPend:=False;
     If DestBS Then TCell[TY*TermW+TX]:=32 or(TAttr shl 8);
    End;
    9:Begin TX:=MinL(TermW-1,(TX div 8+1)*8);End;
    10,11:Begin
     If AddCR Then TX:=0;
     TermLF;
     If Not TermLastCR Then LineDone(LastLine);
     LastLine:='';
    End;
    12:If TermType=tmAVATAR Then Begin TermSetPcAttr(3);TermClear;End
       Else If TermType<>tmVT102 Then TermClear Else TermLF;
    13:Begin
     TX:=0;TWrapPend:=False;
     If AddLF Then TermLF;
     LineDone(LastLine);
     LastLine:='';
     TermLastCR:=True;
     Exit;
    End;
    14:If TermType=tmVT102 Then TGL:=1;
    15:If TermType=tmVT102 Then TGL:=0;
    22:If TermType=tmAVATAR Then Begin TEsc:=6;AvBuf:='';End Else TermPutChar(C);
    25:If TermType=tmAVATAR Then TEsc:=8 Else TermPutChar(C);
    27:If TermType<>tmTTY Then TEsc:=1 Else TermPutChar(C);
    Else Begin
     TermPutChar(C);
     If Length(LastLine)<80 Then LastLine:=LastLine+Chr(C);
    End;
   End;
   TermLastCR:=False;
  End;
  1:Begin { apres ESC }
   TEsc:=0;
   If TermType=tmVT52 Then Case Chr(C)of
    'A':If TY>0 Then Dec(TY);
    'B':If TY<TermH-1 Then Inc(TY);
    'C':If TX<TermW-1 Then Inc(TX);
    'D':If TX>0 Then Dec(TX);
    'F':TGL:=1;
    'G':TGL:=0;
    'H':Begin TX:=0;TY:=0;End;
    'I':TermRevLF;
    'J':TermClearRange(TY*TermW+TX,TermW*TermH-1);
    'K':TermClearRange(TY*TermW+TX,TY*TermW+TermW-1);
    'Y':TEsc:=4;
    'Z':TermReply(#27'/Z');
    '=':TAppPad:=True;
    '>':TAppPad:=False;
    '<':TermType:=tmVT102;
   End
    Else
   Case Chr(C)of
    '[':Begin TEsc:=2;TNParm:=0;TParm[0]:=0;TPriv:=' ';AvBuf:='';End;
    '(':TEsc:=3;
    ')':TEsc:=5;
    '#':TEsc:=11;
    'D':TermLF;
    'M':TermRevLF;
    'E':Begin TX:=0;TermLF;End;
    '7':Begin TSavX:=TX;TSavY:=TY;TSavA:=TAttr;End;
    '8':Begin TX:=TSavX;TY:=TSavY;TAttr:=TSavA;End;
    'c':Begin TermReset;TermClear;End;
    '=':TAppPad:=True;
    '>':TAppPad:=False;
    'Z':TermReply(#27'[?6c');
   End;
  End;
  2:Begin { CSI }
   If(C>=48)and(C<=57)Then Begin
    If TNParm=0 Then TNParm:=1;
    TParm[TNParm-1]:=TParm[TNParm-1]*10+C-48;
   End
    Else
   If C=59 Then Begin
    If TNParm=0 Then TNParm:=1;
    If TNParm<16 Then Begin Inc(TNParm);TParm[TNParm-1]:=0;End;
   End
    Else
   If(C=Ord('?'))or(C=Ord('='))or(C=Ord('>'))Then TPriv:=Chr(C)
    Else
   If(C=Ord('M'))and(TNParm=0)and(TermType in[tmANSI,tmPRISM,tmAVATAR])Then Begin
    TEsc:=10;MusicS:='';
   End
    Else
   If(C=Ord('N'))and(TNParm=0)and(TermType in[tmANSI,tmPRISM,tmAVATAR])Then Begin
    TEsc:=10;MusicS:='';
   End
    Else
   If C>=64 Then Begin
    TEsc:=0;
    TermCSI(Chr(C));
   End
    Else
   If C<32 Then Begin TEsc:=0;TermProcess(C);End;
  End;
  3:Begin TEsc:=0;If C=Ord('0')Then TG0:=1 Else TG0:=0;TGL:=TG0;End;
  5:Begin TEsc:=0;If C=Ord('0')Then TG1:=1 Else TG1:=0;End;
  4:Begin TParm[0]:=C-32;TEsc:=7;End;
  7:Begin TEsc:=0;TermGoto(TParm[0],C-32);End;
  6:Begin { AVATAR ^V }
   AvBuf:=AvBuf+Chr(C);
   N:=AvArgs(Ord(AvBuf[1]));
   If(Ord(AvBuf[1])=25)and(Length(AvBuf)>=2)Then N:=Ord(AvBuf[2])+2;
   If Length(AvBuf)>N Then Begin
    TEsc:=0;
    AvDo;
   End;
  End;
  8:Begin AvRep:=C;TEsc:=9;End;
  9:Begin
   TEsc:=0;
   For N:=1 to C do TermPutChar(AvRep);
  End;
  10:Begin { musique ANSI jusqu'a ^N }
   If C=14 Then Begin
    TEsc:=0;
    MusicPlay(MusicS);
   End
    Else
   If Length(MusicS)<250 Then MusicS:=MusicS+Chr(C);
  End;
  11:Begin
   TEsc:=0;
   If C=Ord('8')Then For N:=0 to TermW*TermH-1 do TCell[N]:=Ord('E')or(TAttr shl 8);
  End;
 End;
End;

{ texte local (messages, PRINT, echo) }
Procedure TermOut(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do TermProcess(Ord(S[J]));
End;

Procedure TermOutLn(S:String);Begin
 TermOut(S+#13#10);
End;

{ redimensionner (barres affichees ou cachees) }
Procedure TermResize(W,H:LongInt);
Var
 Old:Array[0..MaxCells-1]of Word;
 OW,OH,Y,X,D:LongInt;
Begin
 If W>MaxCols Then W:=MaxCols;
 If H>MaxRows Then H:=MaxRows;
 If(W=TermW)and(H=TermH)Then Exit;
 OW:=TermW;OH:=TermH;
 Move(TCell,Old,SizeOf(Old));
 TermW:=W;TermH:=H;
 TermClearRange(0,W*H-1);
 D:=0;
 If TY>=H Then D:=TY-H+1;
 For Y:=0 to MinL(OH,H)-1 do For X:=0 to MinL(OW,W)-1 do
  If Y+D<OH Then TCell[Y*W+X]:=Old[(Y+D)*OW+X];
 TY:=TY-D;
 If TX>=W Then TX:=W-1;
 TTop:=0;TBot:=H-1;
End;

{ ---- journal ---- }
Procedure LogChar(C:LongInt);
Var
 S:String[2];
Begin
 If(LogH=-1)or LogPaused Then Exit;
 If LogFilter Then Begin
  If C=13 Then Exit;
  If C=10 Then Begin FxWriteStr(LogH,#13#10);Exit;End;
  If(C<32)and(C<>9)Then Exit;
 End;
 S:=Chr(C);
 FxWriteStr(LogH,S);
End;

{ le filtre du journal retire aussi les sequences ANSI }
Var
 LogEsc:LongInt;

Procedure LogRx(C:LongInt);Begin
 If(LogH=-1)or LogPaused Then Exit;
 If LogFilter Then Begin
  If LogEsc=1 Then Begin
   If C=Ord('[')Then LogEsc:=2 Else LogEsc:=0;
   Exit;
  End;
  If LogEsc=2 Then Begin
   If(C>=64)and(C<=126)Then LogEsc:=0;
   Exit;
  End;
  If C=27 Then Begin LogEsc:=1;Exit;End;
 End;
 LogChar(C);
End;

Procedure LogOpen(Name:String);Begin
 If LogH<>-1 Then FxClose(LogH);
 LogH:=FxAppend(Name);
 If LogH<>-1 Then Begin
  LogName:=Name;LogPaused:=False;
  If LogHeading Then FxWriteStr(LogH,#13#10'--- Zero TeleMate : '+TodayStr+' '+NowStr+' '+CurName+' ---'#13#10);
 End;
End;

Procedure LogClose;Begin
 If LogH<>-1 Then FxClose(LogH);
 LogH:=-1;
End;

{ ---- imprimante ---- }
Var
 PrnH:LongInt;

Procedure PrnChar(C:LongInt);
Var
 S:String[1];
Begin
 If(PrnH=-1)or(C=13)Then Exit;
 If C=10 Then FxWriteStr(PrnH,#13#10)Else If C>=32 Then Begin S:=Chr(C);FxWriteStr(PrnH,S);End;
End;

{ ---- texte recu : boucle de l'interface ---- }
Procedure ScRxPush(C:LongInt);
Var
 H:LongInt;
Begin
 H:=(ScRxHead+1)and(ScSize-1);
 If H=ScRxTail Then ScRxTail:=(ScRxTail+1)and(ScSize-1);
 ScRx[ScRxHead]:=C;
 ScRxHead:=H;
End;

Var
 TermDirty:Boolean;

Procedure TermPump;
Var
 N,C:LongInt;
Begin
 N:=0;
 While(RxHead<>RxTail)and Not XfActive and(N<4096)do Begin
  C:=RxBuf[RxTail];
  RxTail:=(RxTail+1)and(RxSize-1);
  If XlatInOn Then C:=XlatIn[C]and 255;
  If Strip8 Then C:=C and 127;
  LnIdleT:=KTicks;
  If ScRunning Then ScRxPush(C);
  LogRx(C);
  If PrnLog Then PrnChar(C);
  If Not ScrollLock Then TermProcess(C);
  TermDirty:=True;
  Inc(N);
 End;
End;

{ touche tapee dans le terminal ; rend False si non traitee }
Procedure MacroSend(S:String);Forward;
Procedure LearnKey(C:LongInt);Forward;

Procedure TermSendChar(C:LongInt);Begin
 If XfActive Then Exit;
 If XlatOutOn Then C:=XlatOut[C and 255];
 ComPut(C);
 If LocalEcho Then Begin
  TermProcess(C);
  If C=13 Then TermProcess(10);
 End;
 If Learning Then LearnKey(C);
 { pile de commandes }
 If C=13 Then Begin
  If TrimSp(TermLine)<>''Then Begin
   If StackN<20 Then Inc(StackN)Else Move(StackLines[1],StackLines[0],19*SizeOf(StackLines[0]));
   StackLines[StackN-1]:=TermLine;
  End;
  TermLine:='';
 End
  Else
 If C=8 Then Begin
  If TermLine<>''Then Delete(TermLine,Length(TermLine),1);
 End
  Else
 If(C>=32)and(Length(TermLine)<80)Then TermLine:=TermLine+Chr(C);
End;

Procedure TermSendStr(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do TermSendChar(Ord(S[J]));
End;

Function TermKey:Boolean;
Var
 S:String;
 K:LongInt;
Begin
 TermKey:=True;
 If Doorway Then Begin
  { mode Doorway : codes de balayage pour les touches etendues }
  If EvCh=0 Then Begin
   If(EvSc=kAltEqual)Then Begin TermKey:=False;Exit;End;
   ComPut(0);ComPut(EvSc);
  End
   Else
  TermSendChar(EvCh);
  Exit;
 End;
 If EvCh<>0 Then Begin
  If ChatMode Then Begin
   { clavardage : ce qu'on tape s'affiche dans la zone du bas }
   If EvCh=13 Then Begin
    If ChatY<5 Then Inc(ChatY)Else Move(ChatLines[1],ChatLines[0],5*SizeOf(ChatLines[0]));
    ChatLines[ChatY]:='';
    ComPut(13);ComPut(10);
   End
    Else
   If EvCh=8 Then Begin
    If ChatLines[ChatY]<>''Then Delete(ChatLines[ChatY],Length(ChatLines[ChatY]),1);
    ComPut(8);ComPut(32);ComPut(8);
   End
    Else
   Begin
    If Length(ChatLines[ChatY])>=78 Then Begin
     If ChatY<5 Then Inc(ChatY)Else Move(ChatLines[1],ChatLines[0],5*SizeOf(ChatLines[0]));
     ChatLines[ChatY]:='';
    End;
    ChatLines[ChatY]:=ChatLines[ChatY]+Chr(EvCh);
    ComPut(EvCh);
   End;
   Exit;
  End;
  If(EvCh=8)and(DestBS)Then TermSendChar(8)Else TermSendChar(EvCh);
  Exit;
 End;
 S:='';
 K:=EvSc;
 Case K of
  kUp,kDown,kRight,kLeft:Begin
   Case K of
    kUp:S:='A';kDown:S:='B';kRight:S:='C';Else S:='D';
   End;
   If TermType=tmVT52 Then S:=#27+S Else
   If(TermType=tmVT102)and TAppCur Then S:=#27'O'+S Else
   If TermType=tmAVATAR Then Begin
    Case K of
     kUp:S:=#22#3;kDown:S:=#22#4;kLeft:S:=#22#5;Else S:=#22#6;
    End;
   End
    Else
   If TermType=tmTTY Then S:='' Else S:=#27'['+S;
  End;
  kHome:If TermType in[tmANSI,tmPRISM,tmAVATAR,tmVT102]Then S:=#27'[H';
  kEnd:If TermType in[tmANSI,tmPRISM,tmAVATAR,tmVT102]Then S:=#27'[K';
  kIns:If TermType in[tmANSI,tmPRISM,tmVT102]Then S:=#27'[@';
  kDel:S:=#127;
  Else Begin
   TermKey:=False;
   Exit;
  End;
 End;
 If S<>''Then TermSendStr(S);
End;

{ ==================================================================== }
{ Macros : file d'emission (pauses ~, DTR ^#, Break ^%...)             }
{ ==================================================================== }

Var
 MacQ:String;          { octets a emettre ; #255 + op : action }
 MacWaitT:LongInt;
 PendDos,PendScript:String;

Procedure MacQAdd(S:String);Begin
 If Length(MacQ)+Length(S)>250 Then Exit;
 MacQ:=MacQ+S;
End;

Procedure ScriptStart(Name:String);Forward;
Procedure DosRun(Cmd:String);Forward;

{ developpement des symboles d'une macro et mise en file }
Procedure MacroSend(S:String);
Var
 J:LongInt;
 C:Char;
 Keys:Boolean;
Begin
 J:=1;Keys:=False;
 While J<=Length(S)do Begin
  C:=S[J];
  If(C='^')and(J<Length(S))Then Begin
   Inc(J);C:=S[J];
   Case C of
    '#':MacQAdd(#255'#');
    '%':MacQAdd(#255'%');
    '$':MacQAdd(CurMemo);
    '&':MacQAdd(CurPass);
    '*':Begin MacroSend(ModemHangup);End;
    '(':Begin MacroSend(ModemInit);End;
    ')':Begin MacroSend(AutoAnswer);End;
    '-':Keys:=Not Keys;
    '=':Begin PendDos:=Copy(S,J+1,255);Exit;End;
    '\':Begin PendScript:=Copy(S,J+1,255);Exit;End;
    '^':MacQAdd('^');
    '~':MacQAdd('~');
    '[':MacQAdd(#27);
    '@'..'Z','a'..'z',']','_':If Keys Then KeyPush(Ord(UpC(C))-64)Else MacQAdd(Chr(Ord(UpC(C))and 31));
    Else MacQAdd('^'+C);
   End;
  End
   Else
  If C='~' Then MacQAdd(#255'~')
   Else
  If Keys Then Begin
   { `xxxx : code de balayage en hexadecimal (les deux premiers chiffres) }
   If(C='`')and(J+4<=Length(S))Then Begin
    KeyPush(256*((Pos(UpC(S[J+1]),'0123456789ABCDEF')-1)*16+Pos(UpC(S[J+2]),'0123456789ABCDEF')-1));
    J:=J+4;
   End
    Else
   KeyPush(Ord(C));
  End
   Else
  Begin
   If C=#255 Then MacQAdd(#255#255)Else MacQAdd(C);
  End;
  Inc(J);
 End;
End;

Procedure MacPump;
Var
 C:Char;
 N:LongInt;
Begin
 N:=0;
 While(MacQ<>'')and(KTicks-MacWaitT>=0)and(N<64)do Begin
  C:=MacQ[1];Delete(MacQ,1,1);
  If(C=#255)and(MacQ<>'')Then Begin
   C:=MacQ[1];Delete(MacQ,1,1);
   Case C of
    '~':MacWaitT:=KTicks+500;
    '#':LnCmd:=2;
    '%':LnCmd:=3;
    #255:ComPut(255);
   End;
  End
   Else
  Begin
   If XlatOutOn Then ComPut(XlatOut[Ord(C)])Else ComPut(Ord(C));
   If LocalEcho Then TermProcess(Ord(C));
   If LinePace>0 Then If C=#13 Then MacWaitT:=KTicks+LinePace*50;
   If CharPace>0 Then MacWaitT:=KTicks+CharPace*50;
  End;
  Inc(N);
 End;
End;

{ ==================================================================== }
{ Repertoire de numerotation (TM.FON)                                  }
{ ==================================================================== }

Procedure FonDefault(Var F:TFon);Begin
 FillChar(F,SizeOf(F),0);
 F.Baud:=0;F.Data:=8;F.Parity:='N';F.Stop:=1;F.Port:=0;F.Prefix:=1;F.Suffix:=1;
 F.Term:=TermType;F.Proto:='Z';
End;

Function FonField(Var S:String):String;
Var
 J:LongInt;
Begin
 J:=Pos('|',S);
 If J=0 Then J:=Length(S)+1;
 FonField:=Copy(S,1,J-1);
 Delete(S,1,J);
End;

Function FonLoad(Name:String):Boolean;
Var
 F:Text;
 S,P:String;
Begin
 FonLoad:=False;
 Assign(F,Name);
 Reset(F);
 If IOResult<>0 Then Exit;
 NFon:=0;
 While Not Eof(F)and(NFon<MaxFon)do Begin
  ReadLn(F,S);
  If(S='')or(S[1]=';')Then Continue;
  Inc(NFon);
  FonDefault(Fon[NFon]);
  With Fon[NFon]do Begin
   Name:=FonField(S);Phone:=FonField(S);Pass:=FonField(S);
   Script:=FonField(S);LogF:=FonField(S);Memo:=FonField(S);Last:=FonField(S);
   Baud:=SVal(FonField(S),0);Data:=SVal(FonField(S),8);
   P:=FonField(S);If P<>''Then Parity:=UpC(P[1]);
   Stop:=SVal(FonField(S),1);Port:=SVal(FonField(S),0);
   Prefix:=SVal(FonField(S),1);Suffix:=SVal(FonField(S),1);
   Term:=SVal(FonField(S),TermType);
   P:=FonField(S);If P<>''Then Proto:=UpC(P[1]);
   Total:=SVal(FonField(S),0);
   Sel:=FonField(S)='1';
   If(Term<0)or(Term>5)Then Term:=TermType;
  End;
 End;
 Close(F);
 IOResult;
 FonName:=Name;
 FonSel:=1;FonTop:=1;
 FonLoad:=True;
End;

Function FonSave(Name:String):Boolean;
Var
 F:Text;
 J:LongInt;
Begin
 FonSave:=False;
 Assign(F,Name);
 Rewrite(F);
 If IOResult<>0 Then Exit;
 WriteLn(F,'; Zero TeleMate - r'#130'pertoire de num'#130'rotation');
 WriteLn(F,'; nom|num'#130'ro|mot de passe|script|journal|m'#130'mo|dernier appel|vitesse|donn'#130'es|parit'#130'|arr'#136't|port|pr'#130'fixe|suffixe|terminal|protocole|total|choisie');
 For J:=1 to NFon do With Fon[J]do
  WriteLn(F,Name,'|',Phone,'|',Pass,'|',Script,'|',LogF,'|',Memo,'|',Last,'|',Baud,'|',Data,'|',Parity,'|',Stop,'|',
          Port,'|',Prefix,'|',Suffix,'|',Term,'|',Proto,'|',Total,'|',Ord(Sel));
 Close(F);
 FonSave:=IOResult=0;
End;

{ fichier de configuration : C:\TM (CD) ou D:\ quand C: est en lecture seule }
Function WritableName(N:String):String;Forward;

Procedure FonSaveAuto;Begin
 If FonName=''Then FonName:=AddSlash(DirTM)+'TM.FON';
 If Not FonSave(FonName)Then Begin
  FonName:=WritableName(BaseName(FonName));
  FonSave(FonName);
 End;
End;

Procedure FonEdit(K:LongInt);
Var
 KN,KP,KW,KS,KL,KM,KB,KD,KPa,KSt,KPo,KPr,KSu,KT,KPt,R,Page:LongInt;
 F:TFon;
Begin
 If(K<1)or(K>NFon)Then Exit;
 F:=Fon[K];
 Page:=0;
 Repeat
  DlgInit(T('Modifier l'#39'entr'#130'e ','Edit entry ')+IStr(K)+' ('+IStr(Page+1)+'/2)',64,17);
  If Page=0 Then Begin
   KN:=AddField(2,2,17,40,T('Nom :','Name:'),F.Name);
   KP:=AddField(2,3,17,40,T('Num'#130'ro :','Number:'),F.Phone);
   KW:=AddField(2,4,17,16,T('Mot de passe :','Password:'),F.Pass);
   KS:=AddField(2,5,17,12,T('Script :','Script:'),F.Script);
   KL:=AddField(2,6,17,12,T('Journal :','Log file:'),F.LogF);
   KM:=AddField(2,7,17,30,T('M'#130'mo :','Memo:'),F.Memo);
   AddCtl(ckLabel,2,9,58,T('TELNET:h'#147'te:port ou TCP:h'#147'te:port pour un BBS sur Internet.','TELNET:host:port or TCP:host:port for an Internet BBS.'));
   AddCtl(ckLabel,2,10,58,T('Dernier appel : ','Last call: ')+F.Last+'   Total : '+IStr(F.Total));
  End
   Else
  Begin
   KB:=AddField(2,2,24,7,T('Vitesse (0 d'#130'faut) :','Baud (0 default):'),IStr(F.Baud));
   KD:=AddField(2,3,24,2,T('Bits de donn'#130'es :','Data bits:'),IStr(F.Data));
   KPa:=AddField(2,4,24,2,T('Parit'#130' (N E O M S) :','Parity (N E O M S):'),F.Parity);
   KSt:=AddField(2,5,24,2,T('Bits d'#39'arr'#136't :','Stop bits:'),IStr(F.Stop));
   KPo:=AddField(2,6,24,2,T('Port (0 d'#130'faut) :','Port (0 default):'),IStr(F.Port));
   KPr:=AddField(2,7,24,2,T('Pr'#130'fixe (1-4) :','Prefix (1-4):'),IStr(F.Prefix));
   KSu:=AddField(2,8,24,2,T('Suffixe (1-4) :','Suffix (1-4):'),IStr(F.Suffix));
   KT:=AddRadios(36,2,1,'ANSI|AVATAR|PRISM|TTY|VT52|VT102',F.Term);
   KPt:=AddField(36,9,12,2,T('Protocole :','Protocol:'),F.Proto);
  End;
  AddButtons(14,T('OK|Page|Annuler','OK|Page|Cancel'));
  R:=DlgRun;
  If(R<0)or(R=NCtl-1)Then Exit;
  If Page=0 Then Begin
   F.Name:=CT[KN];F.Phone:=CT[KP];F.Pass:=CT[KW];F.Script:=CT[KS];F.LogF:=CT[KL];F.Memo:=CT[KM];
  End
   Else
  Begin
   F.Baud:=SVal(CT[KB],0);F.Data:=SVal(CT[KD],8);
   If CT[KPa]<>''Then F.Parity:=UpC(CT[KPa][1]);
   F.Stop:=SVal(CT[KSt],1);F.Port:=SVal(CT[KPo],0);
   F.Prefix:=MaxL(1,MinL(4,SVal(CT[KPr],1)));F.Suffix:=MaxL(1,MinL(4,SVal(CT[KSu],1)));
   F.Term:=RadioVal(KT);
   If CT[KPt]<>''Then F.Proto:=UpC(CT[KPt][1]);
  End;
  If R=NCtl-2 Then Page:=1-Page
   Else
  Begin
   Fon[K]:=F;
   FonSaveAuto;
   Exit;
  End;
 Until False;
End;

{ ==================================================================== }
{ Composition                                                          }
{ ==================================================================== }

Procedure SetOnline(On:Boolean);Begin
 If On=Online Then Exit;
 Online:=On;
 If On Then OnlineT:=KTicks Else OfflineT:=KTicks;
End;

Procedure UsageLine(S:String);
Var
 H:LongInt;
Begin
 If Not UsageLog Then Exit;
 H:=FxAppend(WritableName('TM.USE'));
 If H=-1 Then Exit;
 FxWriteStr(H,TodayStr+' '+Time24+' '+S+#13#10);
 FxClose(H);
End;

Procedure DialMsg(S:String);Begin
 DialResult:=S;
End;

Function IsTcpNumber(P:String;Var H:String;Var Port:LongInt;Var Tn:Boolean):Boolean;
Var
 U:String;
 J:LongInt;
Begin
 IsTcpNumber:=False;
 U:=StrUp(P);
 If Copy(U,1,7)='TELNET:'Then Begin Delete(P,1,7);Tn:=True;Port:=23;End Else
 If Copy(U,1,4)='TCP:'Then Begin Delete(P,1,4);Tn:=False;Port:=23;End Else Exit;
 J:=Pos(':',P);
 If J>0 Then Begin
  Port:=SVal(Copy(P,J+1,10),23);
  P:=Copy(P,1,J-1);
 End;
 H:=TrimSp(P);
 IsTcpNumber:=H<>'';
End;

Procedure ApplyEntryParams(K:LongInt);
Var
 Chg:Boolean;
Begin
 If(K<1)or(K>NFon)Then Exit;
 Chg:=False;
 If Fon[K].Baud>0 Then Begin If Baud<>Fon[K].Baud Then Chg:=True;Baud:=Fon[K].Baud;End;
 If(Fon[K].Data in[7,8])and(DataBits<>Fon[K].Data)Then Begin DataBits:=Fon[K].Data;Chg:=True;End;
 If(Fon[K].Parity<>Parity[1])Then Begin Parity:=Fon[K].Parity;Chg:=True;End;
 If(Fon[K].Stop in[1,2])and(StopBits<>Fon[K].Stop)Then Begin StopBits:=Fon[K].Stop;Chg:=True;End;
 If(Fon[K].Port in[1..4])and(ComPort<>Fon[K].Port)Then Begin ComPort:=Fon[K].Port;Chg:=True;End;
 If Chg and(LnKind=1)Then LnRequest(1);
 TermType:=Fon[K].Term;
 CurPrefix:=Fon[K].Prefix;CurSuffix:=Fon[K].Suffix;
End;

Procedure DialBegin;
Var
 H,Num:String;
 P:LongInt;
 Tn:Boolean;
Begin
 DialRx:='';
 DialT0:=KTicks;
 If DialCur>0 Then Begin
  ApplyEntryParams(DialCur);
  Num:=Fon[DialCur].Phone;
  CurName:=Fon[DialCur].Name;CurMemo:=Fon[DialCur].Memo;CurPass:=Fon[DialCur].Pass;
 End
  Else
 Begin
  Num:=DialManual;
  CurName:=DialManual;CurMemo:='';CurPass:='';
  CurPrefix:=1;CurSuffix:=1;
 End;
 If IsTcpNumber(Num,H,P,Tn)Then Begin
  LnHost:=H;LnPort:=P;LnTelnet:=Tn;
  DialMsg(T('Connexion '#133' ','Connecting to ')+H+':'+IStr(P)+'...');
  LnCmd:=4;
  DialStage:=3;
  Exit;
 End;
 If LnKind<>1 Then Begin
  LnRequest(1);
  If LnKind<>1 Then Begin
   DialMsg(T('Port COM','COM port ')+IStr(ComPort)+T(' absent',' not found'));
   DialStage:=2;DialT0:=KTicks;
   Exit;
  End;
 End;
 RxTail:=RxHead;
 MacroSend(DialPrefix[MaxL(1,MinL(4,CurPrefix))]+Num+DialSuffix[MaxL(1,MinL(4,CurSuffix))]);
 DialStage:=1;
 DialMsg(T('Composition de ','Dialing ')+Num);
End;

Procedure DialStop;Begin
 Dialing:=False;
 DialStage:=0;
End;

Procedure DialNextEntry(Advance:Boolean);Begin
 If Advance Then Inc(DialIdx);
 If DialIdx>=NDial Then Begin
  DialIdx:=0;
  Inc(DialAttempt);
 End;
 If(DialAttempt>RedialAttempt)or(NDial=0)Then Begin
  DialMsg(T('Fin de la composition','Dialing finished'));
  DialStop;
  Exit;
 End;
 DialCur:=DialList[DialIdx];
 DialBegin;
End;

{ composer la liste d'appel (entrees choisies) ou l'entree K }
Procedure DialStart(K:LongInt;UseList:Boolean);
Var
 J:LongInt;
Begin
 NDial:=0;
 If UseList Then For J:=1 to NFon do If Fon[J].Sel Then Begin DialList[NDial]:=J;Inc(NDial);End;
 If NDial=0 Then Begin
  DialList[0]:=K;NDial:=1;
 End;
 DialIdx:=0;DialAttempt:=1;
 Dialing:=True;
 DialLimit:=DialTime;
 DialCur:=DialList[0];
 DialBegin;
End;

Procedure DialManualStart(Num:String);Begin
 DialManual:=Num;
 NDial:=1;DialList[0]:=0;
 DialIdx:=0;DialAttempt:=1;
 Dialing:=True;DialLimit:=DialTime;DialCur:=0;
 DialBegin;
End;

Procedure OpenWin(W:LongInt);Forward;

Procedure Connected(Speed:String);
Var
 J,V:LongInt;
Begin
 SetOnline(True);
 V:=SVal(Speed,0);
 If AutoBaud and(V>0)and(LnKind=1)Then For J:=0 to 8 do If BaudList[J]=V Then Begin
  Baud:=V;LnRequest(1);
 End;
 If DialCur>0 Then Begin
  Inc(Fon[DialCur].Total);
  Fon[DialCur].Last:=TodayStr;
  Fon[DialCur].Sel:=False;
  FonSaveAuto;
  If Fon[DialCur].LogF<>''Then LogOpen(AddSlash(DirLog)+Fon[DialCur].LogF);
  If Fon[DialCur].Script<>''Then PendScript:=Fon[DialCur].Script;
  UsageLine(T('Connexion ','Connect ')+Fon[DialCur].Name+' '+Fon[DialCur].Phone+' '+Speed);
 End
  Else
 UsageLine(T('Connexion ','Connect ')+DialManual+' '+Speed);
 If Dialing Then Begin
  DialStop;
  If Not TestMode Then DosBeep(1200,80);
  OpenWin(wTerm);
 End;
End;

{ ligne recue complete : resultats du modem }
Procedure LineDone(S:String);
Var
 U:String;
 J:LongInt;
Begin
 U:=StrUp(TrimSp(S));
 If U=''Then Exit;
 If Learning Then LearnLine:=S;
 If Pos(StrUp(ConnStr[1]),U)=1 Then Begin
  If Dialing or Not Online Then Begin
   U:=TrimSp(Copy(U,Length(ConnStr[1])+1,40));
   J:=1;
   While(J<=Length(U))and(U[J]in['0'..'9'])do Inc(J);
   Connected(Copy(U,1,J-1));
  End;
  Exit;
 End;
 If Pos('NO CARRIER',U)=1 Then Begin
  If Online Then Begin
   SetOnline(False);
   UsageLine(T('D'#130'connexion','Disconnect'));
  End;
  If Dialing and(DialStage=1)Then Begin
   DialMsg('NO CARRIER');DialStage:=2;DialT0:=KTicks;
  End;
  Exit;
 End;
 If Dialing and(DialStage=1)Then Begin
  If(Pos(StrUp(BusyStr[1]),U)=1)or(Pos('NO DIAL',U)=1)or(Pos('NO ANSWER',U)=1)or(U='ERROR')or(Pos('VOICE',U)=1)Then Begin
   DialMsg(S);
   DialStage:=2;DialT0:=KTicks;
  End;
 End;
End;

{ machine de la composition (appelee par la boucle d'arriere-plan) }
Procedure DialPump;Begin
 If Not Dialing Then Exit;
 Case DialStage of
  1:If KTicks-DialT0>DialLimit*1000 Then Begin
   MacroSend(CancelStr);
   DialMsg(T('D'#130'lai d'#130'pass'#130,'Time out'));
   DialStage:=2;DialT0:=KTicks;
  End;
  2:If KTicks-DialT0>RedialPause*1000 Then Begin
   If AutoRedial or(NDial>1)Then DialNextEntry(True)Else DialStop;
  End;
  3:If LnCmd=0 Then Begin
   If LnErr=0 Then Begin
    TermOutLn(#13#10'CONNECT '+LnHost);
    Connected('');
   End
    Else
   Begin
    Case LnErr of
     1:DialMsg(T('R'#130'seau absent','No network'));
     2:DialMsg(T('H'#147'te inconnu : ','Unknown host: ')+LnHost);
     Else DialMsg(T('Pas de r'#130'ponse de ','No answer from ')+LnHost);
    End;
    DialStage:=2;DialT0:=KTicks;
   End;
  End;
 End;
End;

Procedure HangUp;Begin
 If Dialing Then DialStop;
 If LnKind=2 Then LnCmd:=5
  Else
 Begin
  LnCmd:=2;
  MacroSend(ModemHangup);
 End;
 If Online Then UsageLine(T('Raccroch'#130,'Hang up'));
 SetOnline(False);
 If LogH<>-1 Then If(DialCur>0)and(Fon[DialCur].LogF<>'')Then LogClose;
End;

{ ==================================================================== }
{ Fenetre de commandes (Alt+R) et session CMD.EXE (Alt+J)              }
{ ==================================================================== }

Var
 WDir:String;          { repertoire ou l'on peut ecrire }

Function WritableName(N:String):String;Begin
 WritableName:=AddSlash(WDir)+N;
End;

Procedure Erase_File(N:String);
Var
 F:File;
Begin
 Assign(F,N);
 Erase(F);
 IOResult;
End;

Procedure FindWDir;
Var
 H:LongInt;
 Cands:Array[1..4]of String[80];
 J:LongInt;
Begin
 Cands[1]:=DirTM;Cands[2]:='D:\';Cands[3]:='C:\';Cands[4]:=CurDir;
 For J:=1 to 4 do Begin
  H:=FxCreate(AddSlash(Cands[J])+'TM$$$.TMP');
  If H<>-1 Then Begin
   FxClose(H);
   Erase_File(AddSlash(Cands[J])+'TM$$$.TMP');
   WDir:=Cands[J];
   Exit;
  End;
 End;
 WDir:=DirTM;
End;

Procedure DosOut(S:String);Begin
 { les lignes plus larges que la fenetre sont coupees, pas tronquees }
 While Length(S)>76 do Begin
  TxtAddLim(DosT,Copy(S,1,76),500);
  Delete(S,1,76);
 End;
 TxtAddLim(DosT,S,500);
 DosT.CL:=DosT.N-1;DosT.CC:=0;
End;

Function DosPrompt:String;Begin
 DosPrompt:=CurDir+'>';
End;

Function SizeStr(N:LongInt):String;
Var
 S:String;
 J:LongInt;
Begin
 S:=IStr(N);
 J:=Length(S)-3;
 While J>0 do Begin Insert(' ',S,J+1);J:=J-3;End;
 SizeStr:=S;
End;

Procedure DosDir(Arg:String);
Var
 SR:SearchRec;
 Mask,P,Line:String;
 Wide:Boolean;
 NF,ND,Tot:LongInt;
 DT:DateTime;
Begin
 Wide:=PosI('/W',Arg)>0;
 P:=Arg;
 While Pos('/',P)>0 do Delete(P,Pos('/',P),2);
 Mask:=TrimSp(P);
 If Mask=''Then Mask:='*.*';
 If DirExists(Mask)Then Mask:=AddSlash(Mask)+'*.*';
 If(Length(Mask)=2)and(Mask[2]=':')Then Mask:=Mask+'*.*';
 DosOut(T(' R'#130'pertoire de ',' Directory of ')+FExpand(DirOf(FExpand(Mask))));
 DosOut('');
 NF:=0;ND:=0;Tot:=0;Line:='';
 FindFirst(Mask,AnyFile,SR);
 While DosError=0 do Begin
  If(SR.Attr and $08)=0 Then Begin
   If Wide Then Begin
    If(SR.Attr and Directory)<>0 Then Line:=Line+PadRight('['+SR.Name+']',16)Else Line:=Line+PadRight(SR.Name,16);
    If Length(Line)>=78 Then Begin DosOut(Line);Line:='';End;
   End
    Else
   Begin
    { '..' est rendu sous son nom par la recherche depuis la correction
      du noyau (demande 216) : plus de second '.' a renommer }
    UnpackTime(SR.Time,DT);
    If(SR.Attr and Directory)<>0 Then P:=PadRight('<DIR>',14)Else P:=PadLeft(SizeStr(SR.Size),14);
    DosOut(PadRight(SR.Name,14)+P+'  '+DateFmtStr(DT.Year,DT.Month,DT.Day,DateFmt)+'  '+Z2(DT.Hour)+':'+Z2(DT.Min));
   End;
   If(SR.Attr and Directory)<>0 Then Inc(ND)Else Begin Inc(NF);Tot:=Tot+SR.Size;End;
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 If Line<>''Then DosOut(Line);
 DosOut(PadLeft(IStr(NF),8)+T(' fichier(s) ',' file(s) ')+PadLeft(SizeStr(Tot),14)+T(' octets',' bytes'));
 DosOut(PadLeft(IStr(ND),8)+T(' r'#130'pertoire(s)',' dir(s)'));
 If NF+ND=0 Then DosOut(T('Fichier introuvable','File not found'));
End;

Function CopyFile(Src,Dst:String):Boolean;
Var
 H1,H2,N:LongInt;
 B:TXBuf;
Begin
 CopyFile:=False;
 If DirExists(Dst)Then Dst:=AddSlash(Dst)+BaseName(Src);
 H1:=FxOpenR(Src);
 If H1=-1 Then Exit;
 H2:=FxCreate(Dst);
 If H2=-1 Then Begin FxClose(H1);Exit;End;
 Repeat
  N:=FxRead(H1,B,0,8192);
  If N>0 Then If FxWrite(H2,B,0,N)<>N Then Begin N:=-1;Break;End;
 Until N<=0;
 FxClose(H1);FxClose(H2);
 CopyFile:=N=0;
End;

{ jokers : application de Proc a chaque fichier }
Procedure DosEach(Mask:String;Op:LongInt;Dst:String);
Var
 SR:SearchRec;
 D,N:String;
 Cnt:LongInt;
Begin
 D:=DirOf(FExpand(Mask));
 Cnt:=0;
 FindFirst(Mask,AnyFile and Not Directory,SR);
 While DosError=0 do Begin
  N:=D+SR.Name;
  Case Op of
   1:Begin { copie }
    If CopyFile(N,Dst)Then Begin DosOut('  '+SR.Name);Inc(Cnt);End
    Else DosOut(T('  Copie impossible : ','  Cannot copy: ')+SR.Name);
   End;
   2:Begin Erase_File(N);Inc(Cnt);End;
   3:Begin { deplacement }
    If CopyFile(N,Dst)Then Begin Erase_File(N);DosOut('  '+SR.Name);Inc(Cnt);End;
   End;
  End;
  FindNext(SR);
 End;
 FindClose(SR);
 Case Op of
  1:DosOut(PadLeft(IStr(Cnt),8)+T(' fichier(s) copi'#130'(s)',' file(s) copied'));
  2:DosOut(PadLeft(IStr(Cnt),8)+T(' fichier(s) effac'#130'(s)',' file(s) deleted'));
  3:DosOut(PadLeft(IStr(Cnt),8)+T(' fichier(s) d'#130'plac'#130'(s)',' file(s) moved'));
 End;
End;

{ ---- contenu d'une archive (INS, INSIDE) ---- }
Function RdW(Var B:TXBuf;P:LongInt):LongInt;Begin RdW:=B[P]+B[P+1]*256;End;
Function RdL(Var B:TXBuf;P:LongInt):LongInt;Begin RdL:=RdW(B,P)+RdW(B,P+2)*65536;End;

Procedure InsLine(N:String;Sz,Pk,DD,TT:LongInt);
Var
 R:String;
Begin
 R:='';
 If Sz>0 Then R:=PadLeft(IStr(100-(Pk*100)div Sz),4)+'%' Else R:='     ';
 DosOut(PadRight(Copy(N,1,30),31)+PadLeft(SizeStr(Sz),12)+PadLeft(SizeStr(Pk),12)+R+'  '+
  DateFmtStr(1980+((DD shr 9)and 127),(DD shr 5)and 15,DD and 31,DateFmt)+' '+Z2((TT shr 11)and 31)+':'+Z2((TT shr 5)and 63));
End;

Procedure DosInside(Name:String);
Var
 H,Size,P,N,K,Cnt,NL,Tot:LongInt;
 B:TXBuf;
 S:String;
 U:String;
Begin
 H:=FxOpenR(Name);
 If H=-1 Then Begin DosOut(T('Fichier introuvable','File not found'));Exit;End;
 Size:=FxSize(H);
 U:=StrUp(Name);
 Cnt:=0;Tot:=0;
 DosOut(PadRight(T('Nom','Name'),31)+PadLeft(T('Taille','Size'),12)+PadLeft(T('Compress'#130,'Packed'),12)+T(' Gain','  Pct')+'  Date');
 FxSeek(H,0);N:=FxRead(H,B,0,64);
 If(N>=4)and(B[0]=$50)and(B[1]=$4B)Then Begin
  { ZIP : repertoire central }
  P:=Size-8192;If P<0 Then P:=0;
  FxSeek(H,P);N:=FxRead(H,B,0,8192);
  K:=N-22;
  While(K>=0)and Not((B[K]=$50)and(B[K+1]=$4B)and(B[K+2]=5)and(B[K+3]=6))do Dec(K);
  If K<0 Then Begin DosOut(T('Archive ZIP endommag'#130'e','Damaged ZIP archive'));FxClose(H);Exit;End;
  P:=RdL(B,K+16);
  Repeat
   FxSeek(H,P);N:=FxRead(H,B,0,46+256);
   If(N<46)or(B[0]<>$50)or(B[1]<>$4B)or(B[2]<>1)or(B[3]<>2)Then Break;
   NL:=RdW(B,28);S:='';
   For K:=0 to MinL(NL,250)-1 do S:=S+Chr(B[46+K]);
   InsLine(S,RdL(B,24),RdL(B,20),RdW(B,14),RdW(B,12));
   Inc(Cnt);Tot:=Tot+RdL(B,24);
   P:=P+46+NL+RdW(B,30)+RdW(B,32);
  Until Cnt>2000;
 End
  Else
 If(N>=22)and(B[2]=Ord('-'))and(B[3]=Ord('l'))and(B[6]=Ord('-'))Then Begin
  { LHA, en-tetes de niveau 0 et 1 }
  P:=0;
  Repeat
   FxSeek(H,P);N:=FxRead(H,B,0,280);
   If(N<22)or(B[0]=0)Then Break;
   NL:=B[21];S:='';
   For K:=0 to NL-1 do S:=S+Chr(B[22+K]);
   InsLine(S,RdL(B,11),RdL(B,7),RdW(B,17),RdW(B,15));
   Inc(Cnt);Tot:=Tot+RdL(B,11);
   P:=P+B[0]+2+RdL(B,7);
  Until Cnt>2000;
 End
  Else
 If(N>=4)and(B[0]=$60)and(B[1]=$EA)Then Begin
  { ARJ }
  P:=4+RdW(B,2)+4;
  FxSeek(H,P);N:=FxRead(H,B,0,8);
  While(N>=2)and(RdW(B,0)<>0)do Begin P:=P+2+RdW(B,0)+4;FxSeek(H,P);N:=FxRead(H,B,0,8);End;
  P:=P+2;
  Repeat
   FxSeek(H,P);N:=FxRead(H,B,0,600);
   If(N<4)or(B[0]<>$60)or(B[1]<>$EA)or(RdW(B,2)=0)Then Break;
   K:=4+B[4];S:='';
   While(K<N)and(B[K]<>0)and(Length(S)<250)do Begin S:=S+Chr(B[K]);Inc(K);End;
   InsLine(S,RdL(B,4+16),RdL(B,4+12),RdW(B,4+10),RdW(B,4+8));
   Inc(Cnt);Tot:=Tot+RdL(B,4+16);
   NL:=RdL(B,4+12);
   P:=P+4+RdW(B,2)+4;
   FxSeek(H,P);N:=FxRead(H,B,0,8);
   While(N>=2)and(RdW(B,0)<>0)do Begin P:=P+2+RdW(B,0)+4;FxSeek(H,P);N:=FxRead(H,B,0,8);End;
   P:=P+2+NL;
  Until Cnt>2000;
 End
  Else
 If(N>=32)and(B[0]=Ord('Z'))and(B[1]=Ord('O'))and(B[2]=Ord('O'))Then Begin
  { ZOO }
  P:=RdL(B,24);
  Repeat
   FxSeek(H,P);N:=FxRead(H,B,0,56);
   If(N<51)or(RdL(B,0)<>LongInt($FDC4A7DC))or(RdL(B,6)=0)Then Break;
   S:='';K:=38;
   While(K<51)and(B[K]<>0)do Begin S:=S+Chr(B[K]);Inc(K);End;
   If B[30]=0 Then Begin
    InsLine(S,RdL(B,20),RdL(B,24),RdW(B,14),RdW(B,16));
    Inc(Cnt);Tot:=Tot+RdL(B,20);
   End;
   P:=RdL(B,6);
  Until Cnt>2000;
 End
  Else
 DosOut(T('Format d'#39'archive inconnu (ZIP, ARJ, LZH, ZOO)','Unknown archive format (ZIP, ARJ, LZH, ZOO)'));
 FxClose(H);
 DosOut(PadLeft(IStr(Cnt),8)+T(' fichier(s), ',' file(s), ')+SizeStr(Tot)+T(' octets',' bytes'));
 If U='' Then;
End;

{ ---- commandes externes : CMD.EXE /C, en parallele ---- }
Function ComSpec:String;
Var
 S:String;
Begin
 S:=GetEnv('COMSPEC');
 If S=''Then S:='C:\CMD.EXE';
 ComSpec:=S;
End;

Function ExecAsync(Prog,Args:String;Var Pid:LongInt):LongInt;
Var
 Obj:Array[0..255]of Char;
 PName,PArg:Array[0..511]of Char;
 Res:Array[0..1]of LongInt;
 K:LongInt;
Begin
 For K:=1 to Length(Prog)do PName[K-1]:=Prog[K];
 PName[Length(Prog)]:=#0;
 For K:=1 to Length(Prog)do PArg[K-1]:=Prog[K];
 PArg[Length(Prog)]:=#0;
 For K:=1 to Length(Args)do PArg[Length(Prog)+K]:=Args[K];
 PArg[Length(Prog)+Length(Args)+1]:=#0;
 PArg[Length(Prog)+Length(Args)+2]:=#0;
 Res[0]:=0;Res[1]:=0;
 ExecAsync:=DosExecPgm(LongInt(@Obj),256,2,LongInt(@PArg),0,LongInt(@Res),LongInt(@PName));
 Pid:=Res[0];
End;

Function ChildDone(Pid:LongInt;Var Code:LongInt):Boolean;
Var
 Res:Array[0..1]of LongInt;
 P,R:LongInt;
Begin
 Res[0]:=0;Res[1]:=0;P:=0;
 R:=DosWaitChild(0,1,LongInt(@Res),LongInt(@P),Pid);
 Code:=Res[1];
 ChildDone:=R<>129;
End;

Var
 DosPart:String;

Procedure DosReadOut;
Var
 H,N,J:LongInt;
 B:TXBuf;
Begin
 H:=FxOpenR(DosOutName);
 If H=-1 Then Exit;
 FxSeek(H,DosOutPos);
 Repeat
  N:=FxRead(H,B,0,4096);
  If N<=0 Then Break;
  DosOutPos:=DosOutPos+N;
  For J:=0 to N-1 do Begin
   If B[J]=10 Then Begin DosOut(ExpandTabs(DosPart));DosPart:='';End Else
   If B[J]=13 Then Else
   If B[J]=12 Then Else
   Begin
    If Length(DosPart)>=200 Then Begin DosOut(DosPart);DosPart:='';End;
    DosPart:=DosPart+Chr(B[J]);
   End;
  End;
 Until N<4096;
 FxClose(H);
End;

Procedure DosStartExt(Cmd:String);
Var
 H,R:LongInt;
 Tmp:String;
Begin
 If DosChildPid<>0 Then Begin
  DosOut(T('Une commande est d'#130'j'#133' en cours.','A command is already running.'));
  Exit;
 End;
 DosOutName:=WritableName('TMCMD.OUT');
 H:=KCreateFile(ZName(Tmp,DosOutName),LongInt($C0000000),3,0,2,$80,0);
 DosPart:='';
 If H=-1 Then Begin
  DosOut(T('Fichier temporaire impossible : ','Cannot create temporary file: ')+DosOutName);
  Exit;
 End;
 DosOutPos:=0;
 SetStdHandle(-11,H);
 SetStdHandle(-12,H);
 R:=ExecAsync(ComSpec,'/C '+Cmd,DosChildPid);
 SetStdHandle(-11,0);
 SetStdHandle(-12,0);
 DosChildH:=H;
 If R<>0 Then Begin
  FxClose(H);DosChildH:=-1;DosChildPid:=0;
  DosOut('SYS'+IStr(R)+T(' : commande impossible',' : cannot run command'));
  Exit;
 End;
 DosChildT:=KTicks;
End;

{ suivi de la commande externe (boucle d'arriere-plan) }
Procedure DosPump;
Var
 Code:LongInt;
Begin
 If DosChildPid=0 Then Exit;
 DosReadOut;
 If ChildDone(DosChildPid,Code)Then Begin
  DosReadOut;
  If DosPart<>''Then Begin DosOut(DosPart);DosPart:='';End;
  If DosChildH<>-1 Then FxClose(DosChildH);
  DosChildH:=-1;
  DosChildPid:=0;
  If Code<>0 Then DosOut('['+T('code de retour ','exit code ')+IStr(Code)+']');
  DosOut('');
 End;
End;

Procedure DosHelp;Begin
 DosOut(T('Commandes internes : DIR [/W] CD MD RD CLS COPY DEL ERASE REN MOVE TYPE',
          'Internal commands: DIR [/W] CD MD RD CLS COPY DEL ERASE REN MOVE TYPE'));
 DosOut(T('  INS archive (contenu ZIP, ARJ, LZH, ZOO), X: (unit'#130'), EXIT.',
          '  INS archive (ZIP, ARJ, LZH, ZOO contents), X: (drive), EXIT.'));
 DosOut(T('Les autres commandes passent par CMD.EXE /C, sans arr'#136'ter le transfert.',
          'Other commands go through CMD.EXE /C, without stopping the transfer.'));
End;

Procedure CloseWin(W:LongInt);Forward;

Procedure DosRun(Cmd:String);
Var
 V,A,B:String;
 Ok:Boolean;
 J:LongInt;
 F:File;
Begin
 Cmd:=TrimSp(Cmd);
 If(Cmd<>'')and(Cmd[1]=';')Then Cmd:=TrimSp(Copy(Cmd,2,255));
 DosOut(DosPrompt+Cmd);
 If Cmd=''Then Exit;
 If DosNHist<10 Then Inc(DosNHist)Else Move(DosHist[1],DosHist[0],9*SizeOf(DosHist[0]));
 DosHist[DosNHist-1]:=Cmd;
 DosHistI:=DosNHist;
 J:=1;
 While(J<=Length(Cmd))and Not(Cmd[J]in[' ','/','\'])do Inc(J);
 If(J<=Length(Cmd))and(Cmd[J]='\')and(Copy(StrUp(Cmd),1,2)='CD')Then J:=3;
 V:=StrUp(Copy(Cmd,1,J-1));
 A:=TrimSp(Copy(Cmd,J,255));
 B:='';
 If Pos(' ',A)>0 Then Begin
  B:=TrimSp(Copy(A,Pos(' ',A)+1,255));
  A:=Copy(A,1,Pos(' ',A)-1);
 End;
 If(Length(V)=2)and(V[2]=':')and(A='')Then Begin
  ChangeDir(V,Ok);
  If Not Ok Then DosOut(T('Unit'#130' non valable','Invalid drive'));
 End
  Else
 If V='DIR' Then DosDir(TrimSp(Copy(Cmd,4,255)))Else
 If(V='CD')or(V='CHDIR')Then Begin
  If A=''Then DosOut(CurDir)Else Begin
   ChangeDir(A,Ok);
   If Not Ok Then DosOut(T('R'#130'pertoire introuvable','Path not found'));
  End;
 End
  Else
 If V='CLS' Then TxtClear(DosT)Else
 If(V='MD')or(V='MKDIR')Then Begin MkDir(A);If IOResult<>0 Then DosOut(T('Cr'#130'ation impossible','Cannot create'));End Else
 If(V='RD')or(V='RMDIR')Then Begin RmDir(A);If IOResult<>0 Then DosOut(T('Suppression impossible','Cannot remove'));End Else
 If V='COPY' Then Begin
  If B=''Then B:='.';
  DosEach(A,1,B);
 End
  Else
 If V='MOVE' Then DosEach(A,3,B)Else
 If(V='DEL')or(V='ERASE')Then DosEach(A,2,'')Else
 If(V='REN')or(V='RENAME')Then Begin
  Assign(F,A);
  If Pos('\',B)=0 Then B:=DirOf(FExpand(A))+B;
  Rename(F,B);
  If IOResult<>0 Then DosOut(T('Renommage impossible','Cannot rename'));
 End
  Else
 If V='TYPE' Then Begin
  If TxtLoad(Clip,A)Then Begin
   For J:=0 to Clip.N-1 do DosOut(TxtGet(Clip,J));
   TxtClear(Clip);
  End
   Else
  DosOut(T('Fichier introuvable','File not found'));
 End
  Else
 If(V='INS')or(V='INSIDE')Then DosInside(A)Else
 If(V='HELP')or(V='?')Then DosHelp Else
 If V='EXIT' Then CloseWin(wDos)
  Else
 DosStartExt(Cmd);
End;

{ session CMD.EXE (Alt+J) : l'ecran est rendu a CMD, les fils de la ligne
  et du transfert continuent ; EXIT revient }
Procedure RedrawAll;Forward;

Procedure JumpToDos(Cmd:String);
Var
 Pid,Code,R:LongInt;
Begin
 MouseDone;
 FillR(0,0,ScrW-1,ScrH-1,' ',$07);
 If Cmd='' Then PutS(0,0,T('Tapez EXIT pour revenir '#133' Zero TeleMate.','Type EXIT to return to Zero TeleMate.'),$07);
 CurOn:=True;CurKind:=1;CurX:=0;CurY:=1;
 Flush;
 VioSetCurPos(1,0,0);
 If Cmd=''Then R:=ExecAsync(ComSpec,'',Pid)Else R:=ExecAsync(ComSpec,'/C '+Cmd,Pid);
 If R=0 Then Begin
  Repeat
   DialPump;MacPump;
   DosSleep(50);
  Until ChildDone(Pid,Code);
 End;
 ForgetScreen;
 RedrawAll;
End;

{ ==================================================================== }
{ Transferts : fil du transfert, choix du protocole et des fichiers    }
{ ==================================================================== }

Function XfThread(Arg:LongInt):LongInt;
Var
 R:Boolean;
Begin
 R:=False;
 Case XfProtoK of
  'Z':If XfUpload Then R:=ZmSend Else R:=ZmRecv;
  'Y','B':If XfUpload Then R:=YmSend(False)Else R:=YmRecv(False);
  'G':If XfUpload Then R:=YmSend(True)Else R:=YmRecv(True);
  'X':If XfUpload Then R:=XmSend(XfFiles[1],0)Else R:=XmRecv(XfOneName,0);
  'O':If XfUpload Then R:=XmSend(XfFiles[1],1)Else R:=XmRecv(XfOneName,1);
  'R':If XfUpload Then R:=XmSend(XfFiles[1],2)Else R:=XmRecv(XfOneName,2);
  'T':If XfUpload Then R:=XmSend(XfFiles[1],3)Else R:=XmRecv(XfOneName,0);
  'M':If XfUpload Then R:=M7Send Else R:=M7Recv;
  'K':If XfUpload Then R:=KmSend Else R:=KmRecv;
  'A':If XfUpload Then R:=AsSend(XfFiles[1])Else R:=AsRecv(XfOneName);
 End;
 XfFlushTx;
 If R Then XfState:=2 Else XfState:=3;
 XfEndT:=KTicks;
 XfActive:=False;
 XfThread:=0;
End;

Function ProtoIndex(C:Char):LongInt;Begin
 ProtoIndex:=Pos(UpC(C),ProtoKeys);
End;

Function ProtoTitle(C:Char):String;
Var
 J:LongInt;
Begin
 J:=ProtoIndex(C);
 If(J>0)and(J<=11)Then ProtoTitle:=ProtoName[J]Else ProtoTitle:=C;
End;

{ menu surgissant (Pg.Prec / Pg.Suiv, choix divers) : rend l'indice ou -1 }
Function PopupPick(Title:String;N:LongInt;Sel:LongInt):LongInt;
Var
 X,Y,W,J,R:LongInt;
 Done:Boolean;
 C:Char;
Begin
 W:=Length(Title)+4;
 For J:=0 to N-1 do If Length(LI[J])+4>W Then W:=Length(LI[J])+4;
 X:=(ScrW-W)div 2;Y:=(ScrH-N-2)div 2;
 If Sel<0 Then Sel:=0;
 R:=-1;Done:=False;
 PushScr;
 Repeat
  TopScr;
  Box(X,Y,X+W-1,Y+N+1,$70);
  Frame(X,Y,X+W-1,Y+N+1,$70,True);
  PutS(X+(W-Length(Title)-2)div 2,Y,' '+Title+' ',$70);
  For J:=0 to N-1 do Begin
   If J=Sel Then PutS(X+1,Y+1+J,PadRight(' '+LI[J],W-2),$0F)
    Else
   Begin
    PutS(X+1,Y+1+J,PadRight(' '+LI[J],W-2),$70);
    If LI[J]<>''Then PutC(X+2,Y+1+J,LI[J][1],$74);
   End;
  End;
  CurOn:=False;
  WaitEvent;
  If EvType=1 Then Begin
   If EvCh=27 Then Done:=True Else
   If EvCh=13 Then Begin R:=Sel;Done:=True;End Else
   If EvCh=0 Then Case EvSc of
    kUp:If Sel>0 Then Dec(Sel)Else Sel:=N-1;
    kDown:If Sel<N-1 Then Inc(Sel)Else Sel:=0;
    kHome:Sel:=0;
    kEnd:Sel:=N-1;
    kCheck:Done:=True;
   End
    Else
   Begin
    C:=UpC(Chr(EvCh));
    For J:=0 to N-1 do If(LI[J]<>'')and(UpC(LI[J][1])=C)Then Begin R:=J;Done:=True;End;
   End;
  End
   Else
  If(EvType=2)and(EvMk in[1,3,6])Then Begin
   If(EvMx>X)and(EvMx<X+W-1)and(EvMy>Y)and(EvMy<=Y+N)Then Begin
    Sel:=EvMy-Y-1;
    If EvMk in[3,6]Then Begin R:=Sel;Done:=True;End;
   End
    Else
   If EvMk=1 Then Done:=True;
  End;
 Until Done;
 PopScr;
 PopupPick:=R;
End;

{ choix du protocole : lettre ou '1'..'8' (externe), #0 si Echap }
Function ProtoPick(Up:Boolean):Char;
Var
 N,J,R,Def:LongInt;
 Keys:String;
Begin
 ProtoPick:=#0;
 N:=0;Keys:='';Def:=0;
 For J:=1 to 11 do Begin
  { Telink et Modem7 : seulement en envoi pour Telink }
  LI[N]:=ProtoKeys[J]+'  '+ProtoName[J];
  If ProtoKeys[J]=UpC(DefProto[1])Then Def:=N;
  Keys:=Keys+ProtoKeys[J];
  Inc(N);
 End;
 For J:=1 to 8 do If ExtName[J]<>''Then Begin
  If ExtKey[J]<>''Then LI[N]:=UpC(ExtKey[J][1])+'  '+ExtName[J]+T(' (externe)',' (external)')
                  Else LI[N]:=Chr(48+J)+'  '+ExtName[J]+T(' (externe)',' (external)');
  Keys:=Keys+Chr(48+J);
  Inc(N);
 End;
 If Up Then R:=PopupPick(T('Envoyer','Upload'),N,Def)Else R:=PopupPick(T('Recevoir','Download'),N,Def);
 If R>=0 Then ProtoPick:=Keys[R+1];
End;

{ liste des fichiers a envoyer : noms, jokers, @liste ; repertoires
  d'envoi multiples (DirUp separes par des ;) }
Procedure XfAddList(S:String);Forward;

Procedure XfAddFile(N:String);
Var
 SR:SearchRec;
 D,P,Dirs:String;
 Found:Boolean;
 J:LongInt;
Begin
 If N=''Then Exit;
 If N[1]='@' Then Begin
  { liste de fichiers }
  If TxtLoad(Clip,Copy(N,2,255))Then Begin
   P:='';
   For J:=0 to Clip.N-1 do If Length(P)<240 Then P:=P+TrimSp(TxtGet(Clip,J))+' ';
   TxtClear(Clip);
   XfAddList(P);
  End;
  Exit;
 End;
 Found:=False;
 Dirs:=';'+DirUp;
 While(Dirs<>'')and Not Found do Begin
  { d'abord le nom tel quel, puis chaque repertoire d'envoi }
  P:=Copy(Dirs,1,Pos(';',Dirs+';')-1);
  Delete(Dirs,1,Length(P)+1);
  If(P<>'')and((Pos('\',N)>0)or(Pos(':',N)>0))Then Continue;
  If P<>''Then P:=AddSlash(P)+N Else P:=N;
  D:=DirOf(FExpand(P));
  FindFirst(P,AnyFile and Not Directory and Not $08,SR);
  While(DosError=0)and(XfNFiles<MaxXf)do Begin
   Inc(XfNFiles);
   XfFiles[XfNFiles]:=D+SR.Name;
   XfFDate[XfNFiles]:=DosToUnix(SR.Time);
   XfBatchTotal:=XfBatchTotal+SR.Size;
   Found:=True;
   FindNext(SR);
  End;
  FindClose(SR);
 End;
End;

Procedure XfAddList(S:String);
Var
 W:String;
Begin
 S:=TrimSp(S)+' ';
 While TrimSp(S)<>''do Begin
  S:=TrimSp(S)+' ';
  W:=Copy(S,1,Pos(' ',S)-1);
  Delete(S,1,Pos(' ',S));
  XfAddFile(W);
 End;
End;

Function XfLaunch:Boolean;Begin
 XfLaunch:=False;
 If LnKind=0 Then Begin
  LnRequest(1);
  If LnKind=0 Then Begin
   ErrorBox(T('Aucune ligne ouverte (port ','No line open (port ')+'COM'+IStr(ComPort)+').','');
   Exit;
  End;
 End;
 XfDownDir:=DirDown;
 XfAbort:=False;XfState:=1;XfErrors:=0;XfMsg:='';XfCheck:='';
 XfName:='';XfSize:=0;XfPos:=0;XfFileNo:=0;XfBatchDone:=0;
 XfStart:=KTicks;XfFileStart:=KTicks;XfEndT:=0;
 XfActive:=True;
 OpenWin(wXfer);
 If DosCreateThread(LongInt(@XfTid),LongInt(@XfThread),0,0,262144)<>0 Then Begin
  XfActive:=False;XfState:=3;
  XfMsg:=T('Fil du transfert impossible','Cannot create transfer thread');
  Exit;
 End;
 XfLaunch:=True;
End;

{ nom devine : dernier mot de l'ecran qui ressemble a un nom de fichier }
Function GuessFileName:String;
Var
 Y,J:LongInt;
 S,W:String;
Begin
 GuessFileName:='';
 If Not GuessName Then Exit;
 For Y:=TermH-1 downto MaxL(0,TY-5)do Begin
  S:=TermRowText(Y)+' ';
  W:='';
  For J:=1 to Length(S)do
   If S[J]=' ' Then Begin
    If LooksLikeFile(W)Then GuessFileName:=CleanWord(W);
    W:='';
   End
    Else
   W:=W+S[J];
 End;
End;

Procedure ExtProtoRun(K:LongInt;Up:Boolean;Files:String);Forward;

{ demarrer un transfert ; Files : fichiers (envoi) ou nom (reception) ;
  Ask : demander ce qui manque }
Function StartTransfer(Up:Boolean;P:Char;Files:String;Ask:Boolean):Boolean;
Var
 S:String;
 One:Boolean;
Begin
 StartTransfer:=False;
 If XfActive Then Exit;
 P:=UpC(P);
 If P in['1'..'8']Then Begin
  ExtProtoRun(Ord(P)-48,Up,Files);
  Exit;
 End;
 If ProtoIndex(P)=0 Then Exit;
 XfProtoK:=P;XfUpload:=Up;
 One:=P in['X','O','R','T','A'];
 XfNFiles:=0;XfBatchTotal:=0;
 If Up Then Begin
  If(Files='')and Ask Then Begin
   If TagList<>''Then S:=TagList Else S:='';
   If S=''Then Begin
    If Not FileDialog(T('Fichiers '#133' envoyer (Espace : choisir)','Files to upload (Space: select)'),S,False,Not One,'*.*')Then Exit;
   End
    Else
   If Not AskStr(T('Envoyer : ','Upload: ')+ProtoTitle(P),T('Fichiers :','Files:'),S,50)Then Exit;
   Files:=S;
  End;
  XfAddList(Files);
  If XfNFiles=0 Then Begin
   ErrorBox(T('Aucun fichier '#133' envoyer.','No file to upload.'),Files);
   Exit;
  End;
  If One Then XfNFiles:=1;
  TagList:='';
 End
  Else
 Begin
  XfOneName:=Files;
  If One and(Files='')Then Begin
   S:=GuessFileName;
   If Ask Then Begin
    If Not AskStr(T('Recevoir : ','Download: ')+ProtoTitle(P),T('Nom du fichier :','File name:'),S,40)Then Exit;
   End;
   If S=''Then S:='TM.DAT';
   XfOneName:=S;
  End;
 End;
 StartTransfer:=XfLaunch;
End;

Procedure StartAutoZmodem;Begin
 If XfActive Then Exit;
 StartTransfer(False,'Z','',False);
End;

{ protocole externe : le port est libere pendant le programme }
Procedure ExtProtoRun(K:LongInt;Up:Boolean;Files:String);
Var
 C,S,R:String;
 J:LongInt;
Begin
 If(K<1)or(K>8)Then Exit;
 If Up Then C:=ExtUp[K]Else C:=ExtDn[K];
 If C=''Then Begin
  ErrorBox(T('Protocole externe non d'#130'fini.','External protocol not defined.'),'');
  Exit;
 End;
 If ExtPrompt[K]and(Files='')Then Begin
  If Not AskStr(ExtName[K],T('Fichiers :','Files:'),Files,50)Then Exit;
 End;
 If Up and(Files='')and(TagList<>'')Then Files:=TagList;
 { %1 fichiers, %P port, %B vitesse, %D repertoire de reception }
 R:='';J:=1;
 While J<=Length(C)do Begin
  If(C[J]='%')and(J<Length(C))Then Begin
   Inc(J);
   Case UpC(C[J])of
    '1':R:=R+Files;
    'P':R:=R+IStr(ComPort);
    'B':R:=R+IStr(Baud);
    'D':R:=R+DirDown;
    Else R:=R+'%'+C[J];
   End;
  End
   Else
  R:=R+C[J];
  Inc(J);
 End;
 S:=R;
 LnRequest(7);
 JumpToDos(S);
 LnRequest(1);
End;

{ ---- fenetre du transfert ---- }
Procedure DrawXfer(X1,Y1,X2,Y2:LongInt);
Var
 W,Dt,Cps,Rem,Pct,N,Y:LongInt;
 S:String;
 Procedure Ln2(L1,V1,L2,V2:String);Begin
  If Y>Y2 Then Exit;
  PutS(X1+1,Y,PadRight(L1,11)+PadRight(V1,20),$1F);
  If L2<>''Then PutS(X1+33,Y,PadRight(L2,11)+V2,$1F);
  Inc(Y);
 End;
Begin
 W:=X2-X1+1;
 Box(X1,Y1,X2,Y2,$1F);
 Y:=Y1;
 If XfUpload Then S:=T(' (envoi)',' (upload)')Else S:=T(' (r'#130'ception)',' (download)');
 Ln2(T('Protocole','Protocol'),ProtoTitle(XfProtoK)+S,'','');
 S:=BaseName(XfName);
 If XfNFiles>1 Then S:=S+' ('+IStr(XfFileNo)+'/'+IStr(XfNFiles)+')';
 Ln2(T('Fichier','File'),S,'','');
 If XfSize>=0 Then S:=SizeStr(XfSize)Else S:='?';
 Ln2(T('Taille','Size'),S,T('Octets','Bytes'),SizeStr(XfPos));
 Dt:=KTicks-XfFileStart;
 If Not XfActive and(XfEndT<>0)Then Dt:=XfEndT-XfFileStart;
 If Dt<1 Then Dt:=1;
 Cps:=((XfPos-XfPos0)*1000)div Dt;
 If(Cps>0)and(XfSize>XfPos)Then Rem:=((XfSize-XfPos)div Cps)*1000 Else Rem:=0;
 Ln2(T('Temps','Time'),HMS(Dt),T('Restant','Left'),HMS(Rem));
 Ln2(T('Contr'#147'le','Check'),XfCheck,T('Erreurs','Errors'),IStr(XfErrors));
 If Baud>0 Then N:=(Cps*1000)div MaxL(1,Baud div 10)Else N:=0;
 If N>999 Then N:=999;
 Ln2('CPS',IStr(Cps),T('Efficacit'#130,'Efficiency'),IStr(N div 10)+'%');
 If XfBatchTotal>0 Then Ln2(T('Lot','Batch'),SizeStr((XfBatchDone+XfPos)div 1024)+' / '+SizeStr(XfBatchTotal div 1024)+' Ko','','');
 If XfActive Then S:=XfMsg Else If XfState=2 Then S:=T('Transfert r'#130'ussi','Transfer successful')
  Else S:=T('Transfert abandonn'#130' ','Transfer aborted ')+XfMsg;
 Ln2('Message',Copy(S,1,W-13),'','');
 If Y<=Y2 Then Begin
  If XfSize>0 Then Pct:=MinL(100,(XfPos*100)div MaxL(1,XfSize))Else Pct:=0;
  N:=((W-10)*Pct)div 100;
  PutS(X1+1,Y,'['+Dup(#219,N)+Dup(#176,W-10-N)+'] '+PadLeft(IStr(Pct),3)+'%',$1F);
  Inc(Y);
 End;
 If(Y<=Y2)and XfActive Then PutS(X1+1,Y,T('Echap : abandonner (les autres fen'#136'tres restent utilisables)','Esc: abort (other windows remain usable)'),$1E);
End;

{ ==================================================================== }
{ Options : table des options, fichier TM.CFG, boites des options      }
{ ==================================================================== }

Const
 MaxCfg=140;
 cfStr=0;cfInt=1;cfBool=2;cfEnum=3;
 CfgSecName:Array[1..8]of String[24]=(
  'General setup','Mouse and keyboard','Dial setup','Directory',
  'Terminal','Communication','Protocol setup','External protocol'
 );

Var
 NCfg:LongInt;
 CfgSec,CfgKind:Array[1..MaxCfg]of Byte;
 CfgKey:Array[1..MaxCfg]of String[16];
 CfgLbl:Array[1..MaxCfg]of String[40];
 CfgEnum:Array[1..MaxCfg]of String[60];
 CfgPtr:Array[1..MaxCfg]of Pointer;

Procedure Reg(Sec:Byte;Key,Fr,En:String;Kind:Byte;P:Pointer;En2:String);Begin
 If NCfg>=MaxCfg Then Exit;
 Inc(NCfg);
 CfgSec[NCfg]:=Sec;CfgKey[NCfg]:=Key;CfgKind[NCfg]:=Kind;CfgPtr[NCfg]:=P;CfgEnum[NCfg]:=En2;
 If Language=_English Then CfgLbl[NCfg]:=En Else CfgLbl[NCfg]:=Fr;
End;

Procedure RegAll;
Var
 J:LongInt;
 K:String[2];
Begin
 NCfg:=0;
 { General }
 Reg(1,'MenuBar','Barre de menus','Menu bar',cfBool,@MenuBarOn,'');
 Reg(1,'StatusLine','Ligne d'#39#130'tat','Status line',cfBool,@StatusOn,'');
 Reg(1,'Hour24','Heure sur 24 heures','24 hour clock',cfBool,@Hour24,'');
 Reg(1,'DateFormat','Format de la date','Date format',cfEnum,@DateFmt,'MM-DD-YY|DD-MM-YY|YY-MM-DD|MM/DD/YY|DD/MM/YY|YY/MM/DD|MM.DD.YY|DD.MM.YY|YY.MM.DD');
 Reg(1,'BackLines','Lignes en arri'#138're','Back buffer lines',cfInt,@BackLimit,'');
 Reg(1,'EditMargin','Marge de l'#39#130'diteur','Editor margin',cfInt,@EdMargin,'');
 Reg(1,'AutoIndent','Retrait automatique','Auto indent',cfBool,@AutoIndent,'');
 Reg(1,'Backup','Copie .BAK','Backup source',cfBool,@BackupSrc,'');
 Reg(1,'LogFilter','Filtre du journal','Log filter',cfBool,@LogFilter,'');
 Reg(1,'LogHeading','En-t'#136'te du journal','Log heading',cfBool,@LogHeading,'');
 Reg(1,'UsageLog','Journal d'#39'utilisation (TM.USE)','Usage log (TM.USE)',cfBool,@UsageLog,'');
 Reg(1,'Music','Musique ANSI','ANSI music',cfBool,@Music,'');
 Reg(1,'Bell','Sonnerie (^G)','Bell (^G)',cfBool,@Bell,'');
 Reg(1,'MsgPause','Pause messages (s)','Message pause (s)',cfInt,@MsgPause,'');
 Reg(1,'ScreenSaver','Economiseur (min)','Screen saver (min, 0 off)',cfInt,@SaverMin,'');
 Reg(1,'Language','Langue','Language',cfEnum,@Language,'Francais|English');
 { Souris et clavier }
 Reg(2,'Mouse','Souris','Mouse',cfBool,@MouseOn,'');
 Reg(2,'SwapButtons','Boutons invers'#130's','Swap buttons',cfBool,@SwapButtons,'');
 Reg(2,'Incoming','Traduction en entr'#130'e','Incoming translation',cfBool,@XlatInOn,'');
 Reg(2,'Outgoing','Traduction en sortie','Outgoing translation',cfBool,@XlatOutOn,'');
 { Composition }
 For J:=1 to 4 do Begin
  K:=IStr(J);
  Reg(3,'Prefix'+K,'Pr'#130'fixe '+K,'Dial prefix '+K,cfStr,@DialPrefix[J],'');
 End;
 For J:=1 to 4 do Begin
  K:=IStr(J);
  Reg(3,'Suffix'+K,'Suffixe '+K,'Dial suffix '+K,cfStr,@DialSuffix[J],'');
 End;
 Reg(3,'Connect','Cha'#140'ne de connexion','Connect string',cfStr,@ConnStr[1],'');
 Reg(3,'Busy','Cha'#140'ne occup'#130,'Busy string',cfStr,@BusyStr[1],'');
 Reg(3,'Cancel','Annulation','Cancel string',cfStr,@CancelStr,'');
 Reg(3,'DialTime','Temps maximal (s)','Dial time (s)',cfInt,@DialTime,'');
 Reg(3,'DialPause','Attente rappel (s)','Redial pause (s)',cfInt,@RedialPause,'');
 Reg(3,'DialAttempt','Nombre d'#39'essais','Dial attempts',cfInt,@RedialAttempt,'');
 Reg(3,'AutoRedial','Rappel automatique','Auto redial',cfBool,@AutoRedial,'');
 Reg(3,'AutoBaud','Vitesse de CONNECT','Auto baud detect',cfBool,@AutoBaud,'');
 { Repertoires }
 Reg(4,'Upload','Envoi (r'#130'p1;r'#130'p2)','Upload (dir1;dir2)',cfStr,@DirUp,'');
 Reg(4,'Download','R'#130'ception','Download',cfStr,@DirDown,'');
 Reg(4,'Script','Scripts','Script',cfStr,@DirScript,'');
 Reg(4,'Edit','Edition','Edit',cfStr,@DirEdit,'');
 Reg(4,'View','Visionneuse','View',cfStr,@DirView,'');
 Reg(4,'Write','Ecriture','Write',cfStr,@DirWrite,'');
 Reg(4,'Image','Images d'#39#130'cran','Image',cfStr,@DirImage,'');
 Reg(4,'Log','Journaux','Log',cfStr,@DirLog,'');
 { Terminal }
 Reg(5,'TerminalType','Emulation','Terminal type',cfEnum,@TermType,'ANSI|AVATAR|PRISM|TTY|VT52|VT102');
 Reg(5,'Connection','Connexion','Connection',cfEnum,@Connection,'Modem|Ordinateur');
 Reg(5,'Protocol','Protocole par d'#130'faut','Default protocol',cfStr,@DefProto,'');
 Reg(5,'LocalEcho','Echo local','Local echo',cfBool,@LocalEcho,'');
 Reg(5,'AddLF','Ajouter LF apr'#138's CR','Add LF to CR',cfBool,@AddLF,'');
 Reg(5,'AddCR','Ajouter CR avant LF','Add CR to LF',cfBool,@AddCR,'');
 Reg(5,'AutoWrap','Retour automatique','Auto wrap',cfBool,@AutoWrap,'');
 Reg(5,'DestBS','Retour arri'#138're destructif','Destructive BS',cfBool,@DestBS,'');
 Reg(5,'Strip8','Retirer le 8e bit','Strip 8th bit',cfBool,@Strip8,'');
 Reg(5,'GuessInit','Deviner les initiales','Guess initials',cfBool,@GuessInit,'');
 Reg(5,'QuotePrefix','Pr'#130'fixe de citation','Quote prefix',cfStr,@QuotePrefix,'');
 Reg(5,'ConfirmHangup','Confirmer pour raccrocher','Confirm hang up',cfBool,@ConfirmHang,'');
 Reg(5,'LinePace','D'#130'lai/ligne (1/20 s)','Line pacing (1/20 s)',cfInt,@LinePace,'');
 Reg(5,'CharPace','D'#130'lai/car. (1/20 s)','Char pacing (1/20 s)',cfInt,@CharPace,'');
 Reg(5,'PaceChar','Caract'#138're d'#39'attente','Pace character',cfInt,@PaceChar,'');
 { Communication }
 Reg(6,'Port','Port (COM1 '#133' COM4)','Port (COM1 to COM4)',cfInt,@ComPort,'');
 Reg(6,'Baud','Vitesse','Baud rate',cfInt,@Baud,'');
 Reg(6,'DataBits','Bits de donn'#130'es','Data bits',cfInt,@DataBits,'');
 Reg(6,'Parity','Parit'#130' (N E O M S)','Parity (N E O M S)',cfStr,@Parity,'');
 Reg(6,'StopBits','Bits d'#39'arr'#136't','Stop bits',cfInt,@StopBits,'');
 Reg(6,'RtsCts','Contr'#147'le RTS/CTS','RTS/CTS flow',cfBool,@FlowRts,'');
 Reg(6,'XonXoff','Contr'#147'le XON/XOFF','XON/XOFF flow',cfBool,@FlowXon,'');
 Reg(6,'ModemInit','Init. du modem','Modem init',cfStr,@ModemInit,'');
 Reg(6,'Hangup','Raccrocher','Hang up',cfStr,@ModemHangup,'');
 Reg(6,'Answer','Mode r'#130'ponse','Answer mode',cfStr,@AutoAnswer,'');
 Reg(6,'Originate','Mode d'#39'origine','Originate mode',cfStr,@AnswerBack,'');
 { Protocoles }
 Reg(7,'zAutoDownload','ZMODEM automatique','Zmodem auto download',cfBool,@ZAutoDown,'');
 Reg(7,'zRecover','Reprise ZMODEM','Zmodem recovery',cfBool,@ZRecover,'');
 Reg(7,'GuessName','Deviner le nom','Guess file name',cfBool,@GuessName,'');
 Reg(7,'KermitMark','Kermit : marque','Kermit mark (code)',cfInt,@KmMark,'');
 Reg(7,'ExpandBlank','ASCII : lignes vides','ASCII: expand blank',cfBool,@ExpandBlank,'');
 Reg(7,'UpStripCR','ASCII envoi : retirer CR','ASCII up: strip CR',cfBool,@AsUpStripCR,'');
 Reg(7,'UpStripLF','ASCII envoi : retirer LF','ASCII up: strip LF',cfBool,@AsUpStripLF,'');
 Reg(7,'UpAddLF','ASCII envoi : ajouter LF','ASCII up: add LF',cfBool,@AsUpAddLF,'');
 Reg(7,'UpStrip8','ASCII envoi : 8e bit','ASCII up: strip 8th',cfBool,@AsUpStrip8,'');
 Reg(7,'DnStripCR','ASCII r'#130'c. : retirer CR','ASCII down: strip CR',cfBool,@AsDnStripCR,'');
 Reg(7,'DnStripLF','ASCII r'#130'c. : retirer LF','ASCII down: strip LF',cfBool,@AsDnStripLF,'');
 Reg(7,'DnAddLF','ASCII r'#130'c. : ajouter LF','ASCII down: add LF',cfBool,@AsDnAddLF,'');
 Reg(7,'DnStrip8','ASCII r'#130'c. : 8e bit','ASCII down: strip 8th',cfBool,@AsDnStrip8,'');
 { Protocoles externes }
 For J:=1 to 8 do Begin
  K:=IStr(J);
  Reg(8,'Name'+K,'Nom '+K,'Name '+K,cfStr,@ExtName[J],'');
  Reg(8,'Key'+K,'Touche '+K,'Key '+K,cfStr,@ExtKey[J],'');
  Reg(8,'Upload'+K,'Envoi '+K+' (%1 %P %B)','Upload '+K+' (%1 %P %B)',cfStr,@ExtUp[J],'');
  Reg(8,'Download'+K,'R'#130'ception '+K+' (%D)','Download '+K+' (%D)',cfStr,@ExtDn[J],'');
  Reg(8,'Prompt'+K,'Demander les fichiers '+K,'Prompt files '+K,cfBool,@ExtPrompt[J],'');
 End;
End;

Type
 PStr=^String;
 PLong=^LongInt;
 PBool=^Boolean;
 PByte_=^Byte;

Function CfgGet(K:LongInt):String;
Var
 S:String;
 V:LongInt;
Begin
 Case CfgKind[K]of
  cfStr:CfgGet:=PStr(CfgPtr[K])^;
  cfInt:CfgGet:=IStr(PLong(CfgPtr[K])^);
  cfBool:If PBool(CfgPtr[K])^Then CfgGet:='On' Else CfgGet:='Off';
  cfEnum:Begin
   If CfgKey[K]='Language' Then V:=PByte_(CfgPtr[K])^ Else V:=PLong(CfgPtr[K])^;
   S:=CfgEnum[K]+'|';
   While V>0 do Begin Delete(S,1,Pos('|',S));Dec(V);End;
   CfgGet:=Copy(S,1,Pos('|',S)-1);
  End;
 End;
End;

Function CfgSet(K:LongInt;V:String):Boolean;
Var
 S,W:String;
 N:LongInt;
Begin
 CfgSet:=True;
 Case CfgKind[K]of
  cfStr:PStr(CfgPtr[K])^:=V;
  cfInt:PLong(CfgPtr[K])^:=SVal(V,PLong(CfgPtr[K])^);
  cfBool:Begin
   W:=StrUp(TrimSp(V));
   PBool(CfgPtr[K])^:=(W='ON')or(W='YES')or(W='OUI')or(W='1')or(W='TRUE');
  End;
  cfEnum:Begin
   S:=CfgEnum[K]+'|';N:=0;W:=StrUp(TrimSp(V));
   CfgSet:=False;
   While S<>''do Begin
    If StrUp(Copy(S,1,Pos('|',S)-1))=W Then Begin
     If CfgKey[K]='Language' Then PByte_(CfgPtr[K])^:=N Else PLong(CfgPtr[K])^:=N;
     CfgSet:=True;
     Exit;
    End;
    Delete(S,1,Pos('|',S));
    Inc(N);
   End;
   N:=SVal(W,-1);
   If N>=0 Then Begin
    If CfgKey[K]='Language' Then PByte_(CfgPtr[K])^:=N Else PLong(CfgPtr[K])^:=N;
    CfgSet:=True;
   End;
  End;
 End;
End;

Function CfgFind(Key:String):LongInt;
Var
 J:LongInt;
Begin
 CfgFind:=0;
 For J:=1 to NCfg do If StrUp(CfgKey[J])=StrUp(Key)Then Begin CfgFind:=J;Exit;End;
End;

Function CfgFindSec(Sec:LongInt;Key:String):LongInt;
Var
 J:LongInt;
Begin
 CfgFindSec:=0;
 For J:=1 to NCfg do If(CfgSec[J]=Sec)and(StrUp(CfgKey[J])=StrUp(Key))Then Begin CfgFindSec:=J;Exit;End;
End;

Function Unquote(S:String):String;Begin
 S:=TrimSp(S);
 If(Length(S)>=2)and(S[1]='"')and(S[Length(S)]='"')Then S:=Copy(S,2,Length(S)-2);
 Unquote:=S;
End;

Procedure CfgLoad(Name:String);
Var
 F:Text;
 S,K:String;
 Sec,J:LongInt;
Begin
 Assign(F,Name);
 Reset(F);
 If IOResult<>0 Then Exit;
 Sec:=0;
 While Not Eof(F)do Begin
  ReadLn(F,S);
  S:=TrimSp(S);
  If(S='')or(Copy(S,1,2)='%%')or(S[1]=';')Then Continue;
  If S[1]='%' Then Begin
   K:=StrUp(TrimSp(Copy(S,2,255)));
   Sec:=0;
   For J:=1 to 8 do If StrUp(CfgSecName[J])=K Then Sec:=J;
   If K='MACRO' Then Sec:=20;
   Continue;
  End;
  J:=Pos('=',S);
  If J=0 Then Continue;
  K:=TrimSp(Copy(S,1,J-1));
  S:=Unquote(Copy(S,J+1,255));
  If Sec=20 Then Continue;
  J:=CfgFindSec(Sec,K);
  If J=0 Then J:=CfgFind(K);
  If J>0 Then CfgSet(J,S);
 End;
 Close(F);
 IOResult;
End;

Function CfgSave(Name:String):Boolean;
Var
 F:Text;
 Sec,J:LongInt;
Begin
 CfgSave:=False;
 Assign(F,Name);
 Rewrite(F);
 If IOResult<>0 Then Exit;
 WriteLn(F,'%% Zero TeleMate ',Version,' - options (TM.CFG)');
 For Sec:=1 to 8 do Begin
  WriteLn(F);
  WriteLn(F,'% ',CfgSecName[Sec]);
  For J:=1 to NCfg do If CfgSec[J]=Sec Then Begin
   If CfgKind[J]=cfStr Then WriteLn(F,CfgKey[J],'="',CfgGet(J),'"')
                       Else WriteLn(F,CfgKey[J],'=',CfgGet(J));
  End;
 End;
 WriteLn(F);
 WriteLn(F,'% Window setup');
 For J:=1 to NWin do WriteLn(F,'Win',J,'=',WX1[J],',',WY1[J],',',WX2[J],',',WY2[J]);
 Close(F);
 CfgSave:=IOResult=0;
End;

{ fenetres (section Window setup) }
Procedure CfgLoadWin(Name:String);
Var
 F:Text;
 S:String;
 J,K,N:LongInt;
 V:Array[0..3]of LongInt;
Begin
 Assign(F,Name);
 Reset(F);
 If IOResult<>0 Then Exit;
 While Not Eof(F)do Begin
  ReadLn(F,S);
  If StrUp(Copy(S,1,3))<>'WIN' Then Continue;
  J:=Pos('=',S);
  If J=0 Then Continue;
  K:=SVal(Copy(S,4,J-4),0);
  If(K<1)or(K>NWin)Then Continue;
  S:=Copy(S,J+1,255)+',';
  For N:=0 to 3 do Begin
   V[N]:=SVal(Copy(S,1,Pos(',',S)-1),-1);
   Delete(S,1,Pos(',',S));
  End;
  If(V[0]>=0)and(V[1]>=0)and(V[2]>V[0]+5)and(V[3]>V[1]+2)and(V[2]<ScrW)and(V[3]<ScrH)Then Begin
   WX1[K]:=V[0];WY1[K]:=V[1];WX2[K]:=V[2];WY2[K]:=V[3];
  End;
 End;
 Close(F);
 IOResult;
End;

Function CfgName:String;Begin
 { une copie sauvee ailleurs (C: en lecture seule du CD) passe d'abord }
 If(WDir<>'')and FileExists(AddSlash(WDir)+'TM.CFG')Then CfgName:=AddSlash(WDir)+'TM.CFG'
  Else CfgName:=AddSlash(DirTM)+'TM.CFG';
End;

Procedure SaveOptions;Begin
 If Not CfgSave(CfgName)Then Begin
  If CfgSave(WritableName('TM.CFG'))Then
   ErrorBox(T('Options sauv'#130'es dans ','Options saved in ')+WritableName('TM.CFG'),'')
  Else
   ErrorBox(T('Sauvegarde impossible.','Cannot save options.'),'');
 End;
End;

Procedure ApplyOptions;Forward;

{ boite des options d'une section (deux colonnes, pages) }
Procedure OptionsDialog(Sec:LongInt);
Var
 Idx:Array[0..MaxCfg]of LongInt;
 Ctl:Array[0..MaxCfg]of LongInt;
 N,Page,NP,PerPage,J,K,R,Row,Col,X,LW,FW:LongInt;
 Title:String;
Begin
 N:=0;
 For J:=1 to NCfg do If CfgSec[J]=Sec Then Begin Idx[N]:=J;Inc(N);End;
 If N=0 Then Exit;
 PerPage:=2*14;
 If ScrH<22 Then PerPage:=2*(ScrH-8);
 NP:=(N+PerPage-1)div PerPage;
 Page:=0;
 If Language=_English Then Title:=ItemName(8,Sec-1)Else Title:=ItemName(8,Sec-1);
 Repeat
  DlgInit(Title+' ('+IStr(Page+1)+'/'+IStr(NP)+')',78,MinL(PerPage div 2,N-Page*PerPage+1)+6);
  If DlgH<8 Then DlgH:=8;
  DlgY:=(ScrH-DlgH)div 2;
  For K:=0 to PerPage-1 do Begin
   J:=Page*PerPage+K;
   If J>=N Then Break;
   Row:=K mod(PerPage div 2);Col:=K div(PerPage div 2);
   X:=2+Col*38;LW:=22;FW:=13;
   Case CfgKind[Idx[J]]of
    cfBool:Ctl[J]:=AddCheck(X,2+Row,Copy(CfgLbl[Idx[J]],1,33),PBool(CfgPtr[Idx[J]])^);
    Else Ctl[J]:=AddField(X,2+Row,LW,FW,Copy(CfgLbl[Idx[J]],1,LW-1),CfgGet(Idx[J]));
   End;
  End;
  If NP>1 Then AddButtons(DlgH-2,T('OK|Page|Annuler','OK|Page|Cancel'))
          Else AddButtons(DlgH-2,T('OK|Annuler','OK|Cancel'));
  R:=DlgRun;
  If(R<0)or(R=NCtl-1)Then Exit;
  For K:=0 to PerPage-1 do Begin
   J:=Page*PerPage+K;
   If J>=N Then Break;
   If CfgKind[Idx[J]]=cfBool Then PBool(CfgPtr[Idx[J]])^:=CV[Ctl[J]]<>0
    Else
   If Not CfgSet(Idx[J],CT[Ctl[J]])Then ErrorBox(CfgLbl[Idx[J]]+' :',T('valeurs possibles : ','possible values: ')+CfgEnum[Idx[J]]);
  End;
  If(NP>1)and(R=NCtl-2)Then Page:=(Page+1)mod NP
   Else
  Begin
   ApplyOptions;
   Exit;
  End;
 Until False;
End;

{ ==================================================================== }
{ Macros, pave et traduction du clavier                                }
{ ==================================================================== }

Const
 MacGroupName:Array[0..7]of String[10]=('F','AF','SF','CF','A','P','AP','K');

Var
 MacGroup,MacSel:LongInt;

Function MacGroupSize(G:LongInt):LongInt;Begin
 Case G of
  0..3:MacGroupSize:=12;
  4:MacGroupSize:=10;
  5,6:MacGroupSize:=17;
  Else MacGroupSize:=256;
 End;
End;

Const
 PadNames:Array[1..17]of String[6]=('0','1','2','3','4','5','6','7','8','9','.','+','-','*','/','Entree','NumLk');

Function MacLabel(G,K:LongInt):String;Begin
 Case G of
  0:MacLabel:='F'+IStr(K);
  1:MacLabel:='Alt-F'+IStr(K);
  2:MacLabel:=T('Maj-F','Shift-F')+IStr(K);
  3:MacLabel:='Ctrl-F'+IStr(K);
  4:MacLabel:='Alt-'+IStr(K mod 10);
  5:MacLabel:=T('Pav'#130' ','Pad ')+PadNames[K];
  6:MacLabel:=T('Alt pav'#130' ','Alt pad ')+PadNames[K];
  Else MacLabel:=PadLeft(IStr(K-1),3);
 End;
End;

Function MacValue(G,K:LongInt):String;Begin
 Case G of
  0..4:MacValue:=Mac[G,K];
  5:MacValue:=Pad[K];
  6:MacValue:=PadAlt[K];
  Else MacValue:=IStr(XlatIn[K-1])+' / '+IStr(XlatOut[K-1]);
 End;
End;

Procedure MacSetValue(G,K:LongInt;S:String);Begin
 Case G of
  0..4:Mac[G,K]:=S;
  5:Pad[K]:=S;
  6:PadAlt[K]:=S;
  Else Begin
   If Pos('/',S)>0 Then Begin
    XlatIn[K-1]:=SVal(Copy(S,1,Pos('/',S)-1),K-1)and 255;
    XlatOut[K-1]:=SVal(Copy(S,Pos('/',S)+1,10),K-1)and 255;
   End
    Else
   XlatIn[K-1]:=SVal(S,K-1)and 255;
  End;
 End;
End;

Function MacFileSave(Name:String;What:LongInt):Boolean;
Var
 F:Text;
 G,K:LongInt;
Begin
 MacFileSave:=False;
 Assign(F,Name);
 Rewrite(F);
 If IOResult<>0 Then Exit;
 Case What of
  0:For G:=0 to 4 do For K:=1 to MacGroupSize(G)do If Mac[G,K]<>''Then WriteLn(F,MacGroupName[G],K,'=',Mac[G,K]);
  1:For G:=5 to 6 do For K:=1 to 17 do If MacValue(G,K)<>''Then WriteLn(F,MacGroupName[G],K,'=',MacValue(G,K));
  2:For K:=0 to 255 do If(XlatIn[K]<>K)or(XlatOut[K]<>K)Then WriteLn(F,'K',K,'=',XlatIn[K],',',XlatOut[K]);
 End;
 Close(F);
 MacFileSave:=IOResult=0;
End;

Function MacFileLoad(Name:String;What:LongInt):Boolean;
Var
 F:Text;
 S,P:String;
 G,K,J:LongInt;
Begin
 MacFileLoad:=False;
 Assign(F,Name);
 Reset(F);
 If IOResult<>0 Then Exit;
 If What=2 Then For K:=0 to 255 do Begin XlatIn[K]:=K;XlatOut[K]:=K;End;
 While Not Eof(F)do Begin
  ReadLn(F,S);
  J:=Pos('=',S);
  If(J<2)or(S[1]=';')Then Continue;
  P:=StrUp(Copy(S,1,J-1));Delete(S,1,J);
  K:=1;
  While(K<=Length(P))and Not(P[K]in['0'..'9'])do Inc(K);
  G:=-1;
  For J:=0 to 7 do If MacGroupName[J]=Copy(P,1,K-1)Then G:=J;
  J:=SVal(Copy(P,K,5),0);
  If(G<0)or(J<0)Then Continue;
  If G=7 Then Begin
   If(J>=0)and(J<=255)and(Pos(',',S)>0)Then Begin
    XlatIn[J]:=SVal(Copy(S,1,Pos(',',S)-1),J)and 255;
    XlatOut[J]:=SVal(Copy(S,Pos(',',S)+1,5),J)and 255;
   End;
  End
   Else
  If(J>=1)and(J<=MacGroupSize(G))Then MacSetValue(G,J,S);
 End;
 Close(F);
 IOResult;
 MacFileLoad:=True;
End;

{ macro associee a la touche (EvSc) ; '' sinon }
Function KeyMacro:String;
Var
 Sc:LongInt;
Begin
 KeyMacro:='';
 If EvCh<>0 Then Begin
  { pave numerique (codes de balayage du pave) }
  If(EvSc in[$47..$53])and(Chr(EvCh)in['0'..'9','.'])Then Begin
   If Chr(EvCh)='.' Then KeyMacro:=Pad[11]Else KeyMacro:=Pad[EvCh-47];
  End
   Else
  If(EvSc=$4E)and(EvCh=43)Then KeyMacro:=Pad[12]Else
  If(EvSc=$4A)and(EvCh=45)Then KeyMacro:=Pad[13]Else
  If(EvSc=$37)and(EvCh=42)Then KeyMacro:=Pad[14];
  Exit;
 End;
 Sc:=EvSc;
 Case Sc of
  $3C..$44:KeyMacro:=Mac[0,Sc-$3A];
  $85,$86:KeyMacro:=Mac[0,Sc-$85+11];
  $68..$71:KeyMacro:=Mac[1,Sc-$67];
  $8B,$8C:KeyMacro:=Mac[1,Sc-$8B+11];
  $54..$5D:KeyMacro:=Mac[2,Sc-$53];
  $87,$88:KeyMacro:=Mac[2,Sc-$87+11];
  $5E..$67:KeyMacro:=Mac[3,Sc-$5D];
  $89,$8A:KeyMacro:=Mac[3,Sc-$89+11];
  $78..$81:KeyMacro:=Mac[4,Sc-$77];
 End;
End;

Procedure MacroDefaults;
Var
 K:LongInt;
Begin
 For K:=0 to 255 do Begin XlatIn[K]:=K;XlatOut[K]:=K;End;
 Mac[1,1]:='^&^M';
 Mac[0,2]:='^M';
 Pad[13]:='-';Pad[12]:='+';Pad[14]:='*';
End;

{ ==================================================================== }
{ Langage de script (TMScript) : interprete dans un fil                }
{ ==================================================================== }

Const
 ScMaxLines=2000;
 ScMaxVar=300;
 ScMaxProc=100;
 ScMaxFrame=40;
 tkEnd=0;tkNum=1;tkStr=2;tkId=3;tkOp=4;

Var
 ScLn:Array[0..ScMaxLines-1]of String;
 ScN,ScPc:LongInt;
 VName:Array[0..ScMaxVar-1]of String[8];
 VIsStr:Array[0..ScMaxVar-1]of Boolean;
 VInt,VRef:Array[0..ScMaxVar-1]of LongInt;
 VS:Array[0..ScMaxVar-1]of String;
 NVar:LongInt;
 PName:Array[0..ScMaxProc-1]of String[8];
 ProcLn:Array[0..ScMaxProc-1]of LongInt;
 NProc:LongInt;
 FrRet,FrBase:Array[0..ScMaxFrame-1]of LongInt;
 NFrame:LongInt;
 { analyse de la ligne courante }
 SL:String;
 SP,Tok,TokI:LongInt;
 TokS:String;
 ScErr:String;
 ScSuccess,ScFound:LongInt;
 ScWait:LongInt;          { delai par defaut de WAITFOR (s) }
 ScFileH:LongInt;         { fichier ouvert (un seul a la fois) }
 ScWin:String;            { derniers caracteres recus (WAITFOR) }
 WhenS,WhenR:Array[1..10]of String[80];
 WhenIdleT:LongInt;
 WhenIdleS:String[80];
 ScReqResult:String;
 ScEchoLocal,ScEchoRemote:Boolean;
 ScB:TXBuf;               { tampon du fil du script }
 WStrs:Array[0..15]of String;

Type
 TVal=Record
  IsStr:Boolean;
  I:LongInt;
  S:String;
 End;

{ ---- sorties vers l'interface ---- }
Procedure ScOutByte(C:LongInt);
Var
 H,N:LongInt;
Begin
 N:=0;
 Repeat
  H:=(ScOutHead+1)and(ScSize-1);
  If H<>ScOutTail Then Begin
   ScOut[ScOutHead]:=C;
   ScOutHead:=H;
   Exit;
  End;
  DosSleep(10);Inc(N);
 Until(N>500)or ScStop;
End;

Procedure ScPrint(S:String);
Var
 J:LongInt;
Begin
 For J:=1 to Length(S)do Begin
  If S[J]=#0 Then ScOutByte(32)Else ScOutByte(Ord(S[J]));
 End;
End;

Procedure ScOp(Op:Char;A,B:LongInt);Begin
 ScOutByte(0);ScOutByte(Ord(Op));ScOutByte(A and 255);ScOutByte(B and 255);
End;

{ demande a l'interface et attente }
Procedure ScCall(Code:LongInt;S1,S2:String;Arg:LongInt);
Var
 N:LongInt;
Begin
 ScReqS:=S1;ScReqS2:=S2;ScReqArg:=Arg;
 ScReqDone:=False;
 ScReq:=Code;
 N:=0;
 While(ScReq<>0)and Not ScStop do Begin
  DosSleep(10);
 End;
End;

Procedure ScError(S:String);Begin
 If ScErr=''Then ScErr:=S;
End;

{ ---- analyse lexicale ---- }
Procedure NextTok;
Var
 C:Char;
Begin
 While(SP<=Length(SL))and(SL[SP]in[' ',#9])do Inc(SP);
 TokS:='';TokI:=0;
 If(SP>Length(SL))or(SL[SP]=';')Then Begin Tok:=tkEnd;Exit;End;
 C:=SL[SP];
 If C in['0'..'9']Then Begin
  Tok:=tkNum;
  While(SP<=Length(SL))and(SL[SP]in['0'..'9'])do Begin
   TokI:=TokI*10+Ord(SL[SP])-48;Inc(SP);
  End;
 End
  Else
 If C='"' Then Begin
  Tok:=tkStr;Inc(SP);
  While(SP<=Length(SL))and(SL[SP]<>'"')do Begin TokS:=TokS+SL[SP];Inc(SP);End;
  Inc(SP);
 End
  Else
 If UpC(C)in['A'..'Z','_','#']Then Begin
  Tok:=tkId;
  While(SP<=Length(SL))and(UpC(SL[SP])in['A'..'Z','0'..'9','_','#'])do Begin TokS:=TokS+UpC(SL[SP]);Inc(SP);End;
 End
  Else
 Begin
  Tok:=tkOp;TokS:=C;Inc(SP);
  If(SP<=Length(SL))and(((C='<')and(SL[SP]in['=','>']))or((C='>')and(SL[SP]='='))or((C='!')and(SL[SP]='=')))Then Begin
   TokS:=TokS+SL[SP];Inc(SP);
  End;
 End;
End;

Procedure SetLine(S:String);Begin
 SL:=S;SP:=1;
 NextTok;
End;

Function IsOp(S:String):Boolean;Begin
 IsOp:=(Tok=tkOp)and(TokS=S);
End;

{ ---- variables ---- }
Function VarFind(N:String):LongInt;
Var
 J:LongInt;
Begin
 N:=Copy(N,1,8);
 VarFind:=-1;
 For J:=NVar-1 downto 0 do If VName[J]=N Then Begin
  While(VRef[J]>=0)and(VRef[J]<>J)do J:=VRef[J];
  VarFind:=J;
  Exit;
 End;
End;

Function VarNew(N:String;IsStr:Boolean):LongInt;Begin
 If NVar>=ScMaxVar Then Begin ScError(T('Trop de variables','Too many variables'));VarNew:=0;Exit;End;
 VName[NVar]:=Copy(N,1,8);VIsStr[NVar]:=IsStr;VInt[NVar]:=0;VS[NVar]:='';VRef[NVar]:=-1;
 VarNew:=NVar;
 Inc(NVar);
End;

Function IsPredef(N:String):Boolean;Begin
 IsPredef:=(N='CONNECTED')or(N='FOUND')or(N='SUCCESS')or(N='LOGGING')or(N='WIDTH')or(N='HEIGHT');
End;

Function Predef(N:String):LongInt;Begin
 Predef:=0;
 If N='CONNECTED' Then Begin If Online Then Predef:=1;End Else
 If N='FOUND' Then Predef:=ScFound Else
 If N='SUCCESS' Then Predef:=ScSuccess Else
 If N='LOGGING' Then Begin
  If LogH=-1 Then Predef:=0 Else If LogPaused Then Predef:=2 Else Predef:=1;
 End
  Else
 If N='WIDTH' Then Predef:=TermW Else
 If N='HEIGHT' Then Predef:=TermH;
End;

Procedure VarAssign(N:String;Var V:TVal);
Var
 K:LongInt;
Begin
 If IsPredef(Copy(N,1,9))Then Begin
  If N='SUCCESS' Then ScSuccess:=V.I Else If N='FOUND' Then ScFound:=V.I;
  Exit;
 End;
 K:=VarFind(N);
 If K<0 Then K:=VarNew(N,V.IsStr);
 If VIsStr[K]Then Begin
  If V.IsStr Then VS[K]:=V.S Else VS[K]:=IStr(V.I);
 End
  Else
 Begin
  If V.IsStr Then VInt[K]:=SVal(V.S,0)Else VInt[K]:=V.I;
 End;
End;

Procedure SetStr(N,S:String);
Var
 V:TVal;
Begin
 V.IsStr:=True;V.S:=S;V.I:=0;
 VarAssign(N,V);
End;

Procedure SetInt(N:String;I:LongInt);
Var
 V:TVal;
Begin
 V.IsStr:=False;V.I:=I;V.S:='';
 VarAssign(N,V);
End;

{ ---- expressions ---- }
Procedure Expr(Var V:TVal);Forward;

{ dates MM-DD-YY et heures HH:MM:SS : comparees en YYMMDD et HHMMSS }
Function CmpKey(S:String):String;Begin
 If(Length(S)=8)and(S[3]='-')and(S[6]='-')Then CmpKey:=Copy(S,7,2)+Copy(S,1,2)+Copy(S,4,2)Else
 If(Length(S)=8)and(S[3]=':')and(S[6]=':')Then CmpKey:=Copy(S,1,2)+Copy(S,4,2)+Copy(S,7,2)Else
 CmpKey:=S;
End;

Procedure Primary(Var V:TVal);
Var
 K:LongInt;
Begin
 V.IsStr:=False;V.I:=0;V.S:='';
 Case Tok of
  tkNum:Begin V.I:=TokI;NextTok;End;
  tkStr:Begin V.IsStr:=True;V.S:=TokS;NextTok;End;
  tkId:Begin
   If IsPredef(TokS)Then V.I:=Predef(TokS)
    Else
   If TokS='TRUE' Then V.I:=1 Else
   If TokS='FALSE' Then V.I:=0
    Else
   Begin
    K:=VarFind(TokS);
    If K<0 Then K:=VarNew(TokS,False);
    V.IsStr:=VIsStr[K];V.I:=VInt[K];V.S:=VS[K];
   End;
   NextTok;
  End;
  tkOp:If TokS='(' Then Begin
   NextTok;
   Expr(V);
   If IsOp(')')Then NextTok Else ScError(T('")" attendue','")" expected'));
  End
   Else
  If TokS='-' Then Begin
   NextTok;Primary(V);V.I:=-V.I;
  End
   Else
  ScError(T('Expression attendue','Expression expected'));
  Else ScError(T('Expression attendue','Expression expected'));
 End;
End;

Procedure MulE(Var V:TVal);
Var
 W:TVal;
 Op:String;
Begin
 Primary(V);
 While(Tok=tkOp)and((TokS='*')or(TokS='/')or(TokS='%'))do Begin
  Op:=TokS;NextTok;Primary(W);
  If V.IsStr Then V.I:=SVal(V.S,0);
  If W.IsStr Then W.I:=SVal(W.S,0);
  V.IsStr:=False;
  If Op='*' Then V.I:=V.I*W.I Else
  If W.I=0 Then V.I:=0 Else
  If Op='/' Then V.I:=V.I div W.I Else V.I:=V.I mod W.I;
 End;
End;

Procedure AddE(Var V:TVal);
Var
 W:TVal;
 Op:String;
Begin
 MulE(V);
 While(Tok=tkOp)and((TokS='+')or(TokS='-'))do Begin
  Op:=TokS;NextTok;MulE(W);
  If V.IsStr and(Op='+')Then Begin
   If W.IsStr Then V.S:=V.S+W.S Else V.S:=V.S+IStr(W.I);
  End
   Else
  Begin
   If V.IsStr Then V.I:=SVal(V.S,0);
   If W.IsStr Then W.I:=SVal(W.S,0);
   V.IsStr:=False;
   If Op='+' Then V.I:=V.I+W.I Else V.I:=V.I-W.I;
  End;
 End;
End;

Procedure RelE(Var V:TVal);
Var
 W:TVal;
 Op,A,B:String;
 R:Boolean;
Begin
 AddE(V);
 If(Tok=tkOp)and((TokS='=')or(TokS='<>')or(TokS='!=')or(TokS='<')or(TokS='>')or(TokS='<=')or(TokS='>='))Then Begin
  Op:=TokS;NextTok;AddE(W);
  If V.IsStr or W.IsStr Then Begin
   If V.IsStr Then A:=CmpKey(V.S)Else A:=IStr(V.I);
   If W.IsStr Then B:=CmpKey(W.S)Else B:=IStr(W.I);
   If Op='=' Then R:=A=B Else
   If(Op='<>')or(Op='!=')Then R:=A<>B Else
   If Op='<' Then R:=A<B Else
   If Op='>' Then R:=A>B Else
   If Op='<=' Then R:=A<=B Else R:=A>=B;
  End
   Else
  Begin
   If Op='=' Then R:=V.I=W.I Else
   If(Op='<>')or(Op='!=')Then R:=V.I<>W.I Else
   If Op='<' Then R:=V.I<W.I Else
   If Op='>' Then R:=V.I>W.I Else
   If Op='<=' Then R:=V.I<=W.I Else R:=V.I>=W.I;
  End;
  V.IsStr:=False;
  If R Then V.I:=1 Else V.I:=0;
 End;
End;

Function Truth(Var V:TVal):Boolean;Begin
 If V.IsStr Then Truth:=V.S<>'' Else Truth:=V.I<>0;
End;

Procedure NotE(Var V:TVal);Begin
 If(Tok=tkId)and(TokS='NOT')Then Begin
  NextTok;NotE(V);
  If Truth(V)Then V.I:=0 Else V.I:=1;
  V.IsStr:=False;
 End
  Else
 RelE(V);
End;

Procedure AndE(Var V:TVal);
Var
 W:TVal;
 R:Boolean;
Begin
 NotE(V);
 While(Tok=tkId)and(TokS='AND')do Begin
  NextTok;NotE(W);
  R:=Truth(V)and Truth(W);
  V.IsStr:=False;If R Then V.I:=1 Else V.I:=0;
 End;
End;

Procedure Expr(Var V:TVal);
Var
 W:TVal;
 R:Boolean;
Begin
 AndE(V);
 While(Tok=tkId)and(TokS='OR')do Begin
  NextTok;AndE(W);
  R:=Truth(V)or Truth(W);
  V.IsStr:=False;If R Then V.I:=1 Else V.I:=0;
 End;
End;

Function ExprStr:String;
Var
 V:TVal;
Begin
 Expr(V);
 If V.IsStr Then ExprStr:=V.S Else ExprStr:=IStr(V.I);
End;

Function ExprInt:LongInt;
Var
 V:TVal;
Begin
 Expr(V);
 If V.IsStr Then ExprInt:=SVal(V.S,0)Else ExprInt:=V.I;
End;

Function Comma:Boolean;Begin
 Comma:=IsOp(',');
 If IsOp(',')Then NextTok;
End;

{ nom de la variable de sortie (dernier parametre des procedures) }
Function OutVar:String;Begin
 OutVar:='';
 If Tok=tkId Then Begin OutVar:=TokS;NextTok;End Else ScError(T('Variable attendue','Variable expected'));
End;

{ ---- structure du programme ---- }
Function FirstWord(L:LongInt):String;
Var
 S:String;
 J:LongInt;
Begin
 S:=TrimSp(ScLn[L]);
 J:=1;
 While(J<=Length(S))and(UpC(S[J])in['A'..'Z','0'..'9','_','#'])do Inc(J);
 FirstWord:=StrUp(Copy(S,1,J-1));
End;

{ ligne de la fin du bloc : cherche Ends (separes par |) au meme niveau ;
  Opens : mots qui ouvrent un bloc du meme type }
Function ScanFwd(L:LongInt;Opens,Ends:String):LongInt;
Var
 D:LongInt;
 W:String;
Begin
 D:=0;
 Inc(L);
 While L<ScN do Begin
  W:='|'+FirstWord(L)+'|';
  If(D=0)and(Pos(W,'|'+Ends+'|')>0)Then Begin ScanFwd:=L;Exit;End;
  If Pos(W,'|'+Opens+'|')>0 Then Inc(D);
  If(Pos(W,'|'+Ends+'|')>0)and(D>0)Then Begin
   { une fin ferme un niveau ; ELSE, CASE et OTHERWISE n'en ferment pas }
   If(W<>'|ELSE|')and(W<>'|CASE|')and(W<>'|OTHERWISE|')Then Dec(D);
  End;
  Inc(L);
 End;
 ScanFwd:=ScN;
End;

Function ScanBack(L:LongInt;Open,Close:String):LongInt;
Var
 D:LongInt;
 W:String;
Begin
 D:=0;
 Dec(L);
 While L>=0 do Begin
  W:=FirstWord(L);
  If W=Close Then Inc(D)Else
  If W=Open Then Begin
   If D=0 Then Begin ScanBack:=L;Exit;End;
   Dec(D);
  End;
  Dec(L);
 End;
 ScanBack:=0;
End;

{ ---- texte recu ---- }
Function ScRxGet:LongInt;Begin
 If ScRxHead=ScRxTail Then ScRxGet:=-1
  Else
 Begin
  ScRxGet:=ScRx[ScRxTail];
  ScRxTail:=(ScRxTail+1)and(ScSize-1);
 End;
End;

Function ScKbdGet:LongInt;Begin
 If ScKbdHead=ScKbdTail Then ScKbdGet:=-1
  Else
 Begin
  ScKbdGet:=ScKbd[ScKbdTail];
  ScKbdTail:=(ScKbdTail+1)and 255;
 End;
End;

Procedure ScWaitFor(N,Secs:LongInt);
Var
 T0,C,J:LongInt;
Begin
 ScFound:=0;
 T0:=KTicks;
 Repeat
  C:=ScRxGet;
  If C>=0 Then Begin
   If Length(ScWin)>=200 Then Delete(ScWin,1,100);
   ScWin:=ScWin+Chr(C);
   For J:=0 to N-1 do
    If(WStrs[J]<>'')and(Length(ScWin)>=Length(WStrs[J]))and
      (StrUp(Copy(ScWin,Length(ScWin)-Length(WStrs[J])+1,255))=StrUp(WStrs[J]))Then Begin
     ScFound:=J+1;
     ScWin:='';
     Exit;
    End;
  End
   Else
  DosSleep(10);
 Until ScStop or((Secs>0)and(KTicks-T0>=Secs*1000));
End;

{ ---- fichier du script (un seul ouvert) ---- }
Function ScReadLine(Var S:String):Boolean;
Var
 N:LongInt;
Begin
 S:='';
 ScReadLine:=False;
 If ScFileH=-1 Then Exit;
 Repeat
  N:=FxRead(ScFileH,ScB,0,1);
  If N<>1 Then Begin
   ScReadLine:=S<>'';
   Exit;
  End;
  If ScB[0]=10 Then Begin ScReadLine:=True;Exit;End;
  If(ScB[0]<>13)and(ScB[0]<>26)and(Length(S)<255)Then S:=S+Chr(ScB[0]);
 Until False;
End;

Procedure ScOpen(Name:String;Mode:LongInt);
Var
 Sz:LongInt;
Begin
 If ScFileH<>-1 Then FxClose(ScFileH);
 Case Mode of
  0:ScFileH:=FxOpenW(Name);
  1:ScFileH:=FxCreate(Name);
  Else ScFileH:=FxAppend(Name);
 End;
 ScSuccess:=Ord(ScFileH<>-1);
 { APPEND et OPEN retirent le ^Z de la fin }
 If(ScFileH<>-1)and(Mode<>1)Then Begin
  Sz:=FxSize(ScFileH);
  If Sz>0 Then Begin
   FxSeek(ScFileH,Sz-1);
   If(FxRead(ScFileH,ScB,0,1)=1)and(ScB[0]=26)Then Begin
    FxSeek(ScFileH,Sz-1);
    KSetEndOfFile(ScFileH);
   End;
  End;
  If Mode=0 Then FxSeek(ScFileH,0)Else FxSeek(ScFileH,FxSize(ScFileH));
 End;
End;

{ ---- chargement ---- }
Function ScLoadFile(Name:String;Depth:LongInt):Boolean;
Var
 H,N,J:LongInt;
 S,U:String;
 LB:TXBuf;
Begin
 ScLoadFile:=False;
 If Pos('.',BaseName(Name))=0 Then Name:=Name+'.SCR';
 H:=FxOpenR(Name);
 If(H=-1)and(Pos('\',Name)=0)Then Begin
  Name:=AddSlash(DirScript)+Name;
  H:=FxOpenR(Name);
 End;
 If H=-1 Then Exit;
 S:='';
 Repeat
  N:=FxRead(H,LB,0,4096);
  If N<=0 Then Break;
  For J:=0 to N-1 do Begin
   If LB[J]=10 Then Begin
    U:=StrUp(TrimSp(S));
    If(Copy(U,1,8)='#INCLUDE')and(Depth<4)Then Begin
     U:=TrimSp(Copy(TrimSp(S),9,255));
     If(U<>'')and(U[1]='"')Then U:=Copy(U,2,Pos('"',Copy(U,2,255))-1);
     ScLoadFile(U,Depth+1);
    End
     Else
    If ScN<ScMaxLines Then Begin ScLn[ScN]:=S;Inc(ScN);End;
    S:='';
   End
    Else
   If(LB[J]<>13)and(LB[J]<>26)and(Length(S)<255)Then Begin
    If LB[J]=9 Then S:=S+' ' Else S:=S+Chr(LB[J]);
   End;
  End;
 Until False;
 If S<>''Then If ScN<ScMaxLines Then Begin ScLn[ScN]:=S;Inc(ScN);End;
 FxClose(H);
 ScLoadFile:=True;
End;

Procedure ScIndexProcs;
Var
 L:LongInt;
Begin
 NProc:=0;
 For L:=0 to ScN-1 do If(FirstWord(L)='PROCEDURE')and(NProc<ScMaxProc)Then Begin
  SetLine(ScLn[L]);
  NextTok;
  If Tok=tkId Then Begin
   PName[NProc]:=Copy(TokS,1,8);ProcLn[NProc]:=L;
   Inc(NProc);
  End;
 End;
End;

Function ProcFind(N:String):LongInt;
Var
 J:LongInt;
Begin
 ProcFind:=-1;
 N:=Copy(N,1,8);
 For J:=0 to NProc-1 do If PName[J]=N Then ProcFind:=J;
End;

{ ---- appel d'une procedure : parametres par valeur ou par reference ---- }
Procedure ScCallProc(K:LongInt);
Var
 Args:Array[0..15]of TVal;
 Refs:Array[0..15]of LongInt;
 NA,J,P0,Np,V:LongInt;
 IsStrP:Boolean;
 PL:String;
Begin
 NA:=0;
 While(Tok<>tkEnd)and(NA<16)and(ScErr='')do Begin
  Refs[NA]:=-1;
  { une variable seule (suivie d'une virgule ou de la fin) : par reference }
  If Tok=tkId Then Begin
   P0:=SP;
   While(P0<=Length(SL))and(SL[P0]in[' ',#9])do Inc(P0);
   If(P0>Length(SL))or(SL[P0]in[',',';'])Then Begin
    If Not IsPredef(TokS)Then Begin
     V:=VarFind(TokS);
     If V<0 Then V:=VarNew(TokS,False);
     Refs[NA]:=V;
    End;
   End;
  End;
  Expr(Args[NA]);
  Inc(NA);
  If Not Comma Then Break;
 End;
 If NFrame>=ScMaxFrame Then Begin ScError(T('Trop d'#39'appels imbriqu'#130's','Too deeply nested'));Exit;End;
 FrRet[NFrame]:=ScPc;FrBase[NFrame]:=NVar;
 Inc(NFrame);
 { declaration des parametres : PROCEDURE nom STRING a,b,INTEGER c }
 PL:=ScLn[ProcLn[K]];
 SetLine(PL);
 NextTok;NextTok;
 Np:=0;IsStrP:=False;
 While(Tok<>tkEnd)and(ScErr='')do Begin
  If(Tok=tkId)and(TokS='STRING')Then Begin IsStrP:=True;NextTok;End Else
  If(Tok=tkId)and(TokS='INTEGER')Then Begin IsStrP:=False;NextTok;End;
  If Tok<>tkId Then Break;
  J:=VarNew(TokS,IsStrP);
  If Np<NA Then Begin
   If Refs[Np]>=0 Then VRef[J]:=Refs[Np]
    Else
   If IsStrP Then Begin
    If Args[Np].IsStr Then VS[J]:=Args[Np].S Else VS[J]:=IStr(Args[Np].I);
   End
    Else
   Begin
    If Args[Np].IsStr Then VInt[J]:=SVal(Args[Np].S,0)Else VInt[J]:=Args[Np].I;
   End;
  End;
  Inc(Np);
  NextTok;
  If IsOp(',')Then NextTok;
 End;
 ScPc:=ProcLn[K]+1;
End;

Procedure ScReturn;Begin
 If NFrame=0 Then Begin ScPc:=ScN;Exit;End;
 Dec(NFrame);
 NVar:=FrBase[NFrame];
 ScPc:=FrRet[NFrame];
End;

{ ---- instructions ---- }
Function MacroText(S:String):String;Begin
 MacroText:=S;
End;

Procedure ExecStmt;Forward;

Procedure ExecSwitch(L:LongInt);
Var
 V,W:TVal;
 K:LongInt;
 Hit:Boolean;
 FW:String;
Begin
 Expr(V);
 K:=L;
 Repeat
  K:=ScanFwd(K,'SWITCH','CASE|OTHERWISE|ENDSWITCH');
  If K>=ScN Then Begin ScPc:=ScN;Exit;End;
  FW:=FirstWord(K);
  If FW='ENDSWITCH' Then Begin ScPc:=K+1;Exit;End;
  SetLine(ScLn[K]);
  NextTok;
  Hit:=FW='OTHERWISE';
  If Not Hit Then
   Repeat
    Expr(W);
    If V.IsStr or W.IsStr Then Begin
     If Not V.IsStr Then V.S:=IStr(V.I);
     If Not W.IsStr Then W.S:=IStr(W.I);
     If V.S=W.S Then Hit:=True;
    End
     Else
    If V.I=W.I Then Hit:=True;
   Until Not Comma or(ScErr<>'');
  If Hit Then Begin
   If IsOp(':')Then NextTok;
   ScPc:=K+1;
   If Tok<>tkEnd Then ExecStmt;
   Exit;
  End;
 Until ScErr<>'';
End;

Procedure ExecPrintPut(IsPut:Boolean);
Var
 S:String;
 NoEol:Boolean;
Begin
 S:='';NoEol:=False;
 While Tok<>tkEnd do Begin
  S:=S+ExprStr;
  NoEol:=False;
  If IsOp(',')Then Begin NextTok;NoEol:=True;End Else Break;
 End;
 If IsPut Then Begin
  If Not NoEol Then S:=S+'^M';
  ScCall(21,S,'',0);
 End
  Else
 Begin
  If Not NoEol Then S:=S+#13#10;
  ScPrint(S);
 End;
End;

Procedure ExecWaitFor;
Var
 N,Secs:LongInt;
 V:TVal;
Begin
 N:=0;Secs:=ScWait;
 While(Tok<>tkEnd)and(N<16)do Begin
  Expr(V);
  If V.IsStr Then Begin WStrs[N]:=V.S;Inc(N);End Else Secs:=V.I;
  If Not Comma Then Break;
 End;
 If N=0 Then Begin ScWait:=Secs;Exit;End;
 ScWaitFor(N,Secs);
 ScSuccess:=Ord(ScFound<>0);
End;

{ GET : chaine recue terminee par CR }
Procedure ExecGet(Var S:String;Secs:LongInt;Kbd:Boolean);
Var
 C,T0:LongInt;
Begin
 S:='';T0:=KTicks;
 If Kbd Then ScWantKbd:=True;
 Repeat
  If Kbd Then C:=ScKbdGet Else C:=ScRxGet;
  If C<0 Then DosSleep(10)
   Else
  If C=13 Then Break
   Else
  If C=8 Then Begin
   If S<>''Then Begin
    Delete(S,Length(S),1);
    If Kbd Then ScPrint(#8' '#8);
   End;
  End
   Else
  If(C>=32)and(Length(S)<250)Then Begin
   S:=S+Chr(C);
   If Kbd Then ScPrint(Chr(C));
  End;
 Until ScStop or((Secs>0)and(KTicks-T0>Secs*1000));
 If Kbd Then Begin ScWantKbd:=False;ScPrint(#13#10);End;
End;

Procedure ExecStmt;
Var
 W,S,S2,N1,N2:String;
 V:TVal;
 K,A,B,C,L:LongInt;
Begin
 If Tok=tkEnd Then Exit;
 L:=ScPc-1;
 If Tok<>tkId Then Begin ScError(T('Instruction inconnue','Unknown statement'));Exit;End;
 W:=TokS;
 NextTok;
 { affectation }
 If IsOp('=')Then Begin
  NextTok;
  Expr(V);
  VarAssign(W,V);
  Exit;
 End;
 If(W='INTEGER')or(W='STRING')Then Begin
  While Tok=tkId do Begin
   K:=VarNew(TokS,W='STRING');
   NextTok;
   If Not Comma Then Break;
  End;
  Exit;
 End;
 If W='IF' Then Begin
  Expr(V);
  If Not Truth(V)Then Begin
   K:=ScanFwd(L,'IF','ELSE|ENDIF');
   ScPc:=K+1;
  End;
  Exit;
 End;
 If W='ELSE' Then Begin ScPc:=ScanFwd(L,'IF','ENDIF')+1;Exit;End;
 If(W='ENDIF')or(W='ENDSWITCH')or(W='REPEAT')Then Exit;
 If W='WHILE' Then Begin
  Expr(V);
  If Not Truth(V)Then ScPc:=ScanFwd(L,'WHILE','ENDWHILE')+1;
  Exit;
 End;
 If W='ENDWHILE' Then Begin ScPc:=ScanBack(L,'WHILE','ENDWHILE');Exit;End;
 If W='UNTIL' Then Begin
  Expr(V);
  If Not Truth(V)Then ScPc:=ScanBack(L,'REPEAT','UNTIL')+1;
  Exit;
 End;
 If W='EXIT' Then Begin
  K:=ScanFwd(L,'WHILE|REPEAT','ENDWHILE|UNTIL');
  ScPc:=K+1;
  Exit;
 End;
 If W='SWITCH' Then Begin ExecSwitch(L);Exit;End;
 If(W='CASE')or(W='OTHERWISE')Then Begin ScPc:=ScanFwd(L,'SWITCH','ENDSWITCH')+1;Exit;End;
 If W='PROCEDURE' Then Begin ScPc:=ScanFwd(L,'PROCEDURE','ENDPROC')+1;Exit;End;
 If(W='ENDPROC')or(W='RETURN')Then Begin ScReturn;Exit;End;
 If W='STOP' Then Begin ScPc:=ScN;ScStop:=True;Exit;End;
 If W='PRINT' Then Begin ExecPrintPut(False);Exit;End;
 If W='PUT' Then Begin ExecPrintPut(True);Exit;End;
 If W='SEND' Then Begin
  If Tok=tkEnd Then Exit;
  S:=ExprStr;S2:='';
  If Comma Then S2:=ExprStr;
  If S='' Then S:=DefProto;
  ScCall(14,S,S2,0);
  While XfActive and Not ScStop do DosSleep(50);
  ScSuccess:=Ord(XfState=2);
  Exit;
 End;
 If W='RECEIVE' Then Begin
  S:='';S2:='';
  If Tok<>tkEnd Then S:=ExprStr;
  If Comma Then S2:=ExprStr;
  If S='' Then S:=DefProto;
  ScCall(13,S,S2,0);
  While XfActive and Not ScStop do DosSleep(50);
  ScSuccess:=Ord(XfState=2);
  Exit;
 End;
 If W='WAITFOR' Then Begin ExecWaitFor;Exit;End;
 If W='DELAY' Then Begin
  K:=ExprInt*100;A:=KTicks;
  While(KTicks-A<K)and Not ScStop do DosSleep(10);
  Exit;
 End;
 If W='WAITUNTIL' Then Begin
  S:=CmpKey(ExprStr);
  While(CmpKey(Time24)<>S)and Not ScStop do DosSleep(200);
  Exit;
 End;
 If W='GET' Then Begin
  N1:=OutVar;K:=0;
  If Comma Then K:=ExprInt;
  ExecGet(S,K,False);SetStr(N1,S);
  Exit;
 End;
 If W='INPUT' Then Begin N1:=OutVar;ExecGet(S,0,True);SetStr(N1,S);Exit;End;
 If(W='GETN')or(W='INPUTN')Then Begin
  N1:=OutVar;ExecGet(S,0,W='INPUTN');SetInt(N1,SVal(S,0));Exit;
 End;
 If(W='GETCH')or(W='INPUTCH')Then Begin
  N1:=OutVar;
  If W='GETCH' Then C:=ScRxGet Else Begin ScWantKbd:=True;C:=ScKbdGet;End;
  { sans attente : SUCCESS dit si un caractere est venu ; une boucle
    REPEAT ... UNTIL SUCCESS ne doit pas monopoliser le processeur }
  ScSuccess:=Ord(C>=0);
  If C<0 Then Begin SetStr(N1,'');DosSleep(10);End Else SetStr(N1,Chr(C));
  Exit;
 End;
 If W='CLEAR' Then Begin
  If Tok=tkId Then Begin
   If TokS='COM' Then Begin ScRxTail:=ScRxHead;ScWin:='';End Else
   If TokS='KEY' Then Begin ScKbdTail:=ScKbdHead;ScWantKbd:=False;End Else
   If TokS='TEXT' Then ScOp('C',0,0);
   NextTok;
  End;
  Exit;
 End;
 If W='AT' Then Begin A:=ExprInt;Comma;B:=ExprInt;ScOp('A',A,B);Exit;End;
 If W='WHEREX' Then Begin SetInt(OutVar,TX);Exit;End;
 If W='WHEREY' Then Begin SetInt(OutVar,TY);Exit;End;
 If W='ALARM' Then Begin S:='';If Tok<>tkEnd Then S:=ExprStr;ScCall(23,S,'',0);Exit;End;
 { chaines }
 If W='ATOI' Then Begin S:=ExprStr;Comma;SetInt(OutVar,SVal(S,0));Exit;End;
 If W='ITOA' Then Begin K:=ExprInt;Comma;SetStr(OutVar,IStr(K));Exit;End;
 If W='LENGTH' Then Begin S:=ExprStr;Comma;SetInt(OutVar,Length(S));Exit;End;
 If W='CONCAT' Then Begin
  N1:=OutVar;Comma;S:=ExprStr;
  K:=VarFind(N1);
  If K>=0 Then S2:=VS[K]Else S2:='';
  { ^H dans la source efface le dernier caractere }
  If S='^H' Then Delete(S2,Length(S2),1)Else S2:=S2+S;
  SetStr(N1,S2);
  Exit;
 End;
 If W='STRPOS' Then Begin S:=ExprStr;Comma;S2:=ExprStr;Comma;SetInt(OutVar,Pos(S2,S));Exit;End;
 If W='SUBSTR' Then Begin
  S:=ExprStr;Comma;A:=ExprInt;Comma;B:=ExprInt;Comma;
  SetStr(OutVar,Copy(S,A,B));
  Exit;
 End;
 If W='STRDEL' Then Begin
  N1:=OutVar;Comma;A:=ExprInt;Comma;B:=ExprInt;
  K:=VarFind(N1);
  If K>=0 Then Begin S:=VS[K];Delete(S,A,B);SetStr(N1,S);End;
  Exit;
 End;
 If W='STRINS' Then Begin
  N1:=OutVar;Comma;S2:=ExprStr;Comma;A:=ExprInt;
  K:=VarFind(N1);
  If K>=0 Then Begin
   S:=VS[K];
   If A>Length(S)+1 Then S:=PadRight(S,A-1);
   Insert(S2,S,A);SetStr(N1,S);
  End;
  Exit;
 End;
 If W='STRSET' Then Begin
  N1:=OutVar;Comma;S2:=ExprStr;Comma;A:=ExprInt;Comma;B:=ExprInt;
  K:=VarFind(N1);
  If(K>=0)and(S2<>'')Then Begin
   S:=VS[K];
   If Length(S)<A+B-1 Then S:=PadRight(S,A+B-1);
   For C:=A to A+B-1 do If C>=1 Then S[C]:=S2[1];
   SetStr(N1,S);
  End;
  Exit;
 End;
 If(W='ISALPHA')or(W='ISALNUM')or(W='ISCNTL')or(W='ISDIGIT')Then Begin
  S:=ExprStr;Comma;N1:=OutVar;K:=0;
  If S<>''Then Case W[3]of
   'A':If W='ISALPHA' Then K:=Ord(UpC(S[1])in['A'..'Z'])Else K:=Ord(UpC(S[1])in['A'..'Z','0'..'9']);
   'C':K:=Ord(S[1]<' ');
   'D':K:=Ord(S[1]in['0'..'9']);
  End;
  SetInt(N1,K);
  Exit;
 End;
 If W='DATE' Then Begin SetStr(OutVar,ScDateStr);Exit;End;
 If W='TIME' Then Begin SetStr(OutVar,Time24);Exit;End;
 If W='DIFFTIME' Then Begin
  S:=CmpKey(ExprStr);Comma;S2:=CmpKey(ExprStr);Comma;
  A:=SVal(Copy(S,1,2),0)*3600+SVal(Copy(S,3,2),0)*60+SVal(Copy(S,5,2),0);
  B:=SVal(Copy(S2,1,2),0)*3600+SVal(Copy(S2,3,2),0)*60+SVal(Copy(S2,5,2),0);
  SetInt(OutVar,A-B);
  Exit;
 End;
 { fichiers }
 If W='OPEN' Then Begin ScOpen(ExprStr,0);Exit;End;
 If W='CREATE' Then Begin ScOpen(ExprStr,1);Exit;End;
 If W='APPEND' Then Begin ScOpen(ExprStr,2);Exit;End;
 If W='CLOSE' Then Begin FxClose(ScFileH);ScFileH:=-1;Exit;End;
 If(W='READ')or(W='READN')Then Begin
  N1:=OutVar;
  ScSuccess:=Ord(ScReadLine(S));
  If W='READN' Then SetInt(N1,SVal(S,0))Else SetStr(N1,S);
  Exit;
 End;
 If W='READCH' Then Begin
  N1:=OutVar;
  If(ScFileH<>-1)and(FxRead(ScFileH,ScB,0,1)=1)Then Begin SetStr(N1,Chr(ScB[0]));ScSuccess:=1;End
   Else Begin SetStr(N1,'');ScSuccess:=0;End;
  Exit;
 End;
 If W='WRITE' Then Begin
  S:='';
  While Tok<>tkEnd do Begin S:=S+ExprStr;If Not Comma Then Break;End;
  If ScFileH<>-1 Then FxWriteStr(ScFileH,S+#13#10);
  ScSuccess:=Ord(ScFileH<>-1);
  Exit;
 End;
 If W='SEEK' Then Begin K:=ExprInt;If ScFileH<>-1 Then FxSeek(ScFileH,K);Exit;End;
 If W='TELL' Then Begin
  If ScFileH<>-1 Then SetInt(OutVar,KSetFilePointer(ScFileH,0,0,1))Else SetInt(OutVar,0);
  Exit;
 End;
 If W='FILEEXIST' Then Begin ScSuccess:=Ord(FxExists(ExprStr)>=0);Exit;End;
 If W='FILESIZE' Then Begin S:=ExprStr;Comma;SetInt(OutVar,MaxL(0,FxExists(S)));Exit;End;
 If W='DELETE' Then Begin ScCall(25,ExprStr,'',0);Exit;End;
 If W='RENAME' Then Begin S:=ExprStr;Comma;S2:=ExprStr;ScCall(26,S,S2,0);Exit;End;
 If W='CHDIR' Then Begin ScCall(27,ExprStr,'',0);Exit;End;
 { ligne, journal, divers }
 If W='COMINCOUNT' Then Begin SetInt(OutVar,RxCount);Exit;End;
 If W='COMOUTCOUNT' Then Begin SetInt(OutVar,TxCount);Exit;End;
 If W='HANGUP' Then Begin ScCall(2,'','',0);Exit;End;
 If W='DIAL' Then Begin
  S:='';If Tok<>tkEnd Then S:=ExprStr;
  ScCall(1,S,'',0);
  { attendre la fin de la composition }
  DosSleep(200);
  While Dialing and Not ScStop do DosSleep(50);
  ScSuccess:=Ord(Online);
  Exit;
 End;
 If W='LOGON' Then Begin ScCall(3,ExprStr,'',0);Exit;End;
 If W='LOGOFF' Then Begin ScCall(4,'','',0);Exit;End;
 If W='LOGPAUSE' Then Begin LogPaused:=True;Exit;End;
 If W='LOGRESUME' Then Begin LogPaused:=False;Exit;End;
 If W='IMAGE' Then Begin S:='';If Tok<>tkEnd Then S:=ExprStr;ScCall(7,S,'',0);Exit;End;
 If W='LOADFON' Then Begin ScCall(8,ExprStr,'',0);Exit;End;
 If W='LOADKEY' Then Begin ScCall(9,ExprStr,'',0);Exit;End;
 If W='LOADMAC' Then Begin ScCall(10,ExprStr,'',0);Exit;End;
 If W='LOADPAD' Then Begin ScCall(11,ExprStr,'',0);Exit;End;
 If W='DOS' Then Begin ScCall(12,ExprStr,'',0);Exit;End;
 If W='SET' Then Begin
  If Tok=tkId Then Begin S:=TokS;NextTok;End Else S:=ExprStr;
  Comma;
  If Tok=tkId Then Begin
   K:=VarFind(TokS);
   If(K>=0)and Not IsPredef(TokS)Then Begin
    If VIsStr[K]Then S2:=VS[K]Else S2:=IStr(VInt[K]);
   End
    Else
   S2:=TokS;
   NextTok;
  End
   Else
  S2:=ExprStr;
  ScCall(15,S,S2,0);
  Exit;
 End;
 If W='QUERY' Then Begin
  If Tok=tkId Then Begin S:=TokS;NextTok;End Else S:=ExprStr;
  Comma;N1:=OutVar;
  ScCall(16,S,'',0);
  K:=VarFind(N1);
  If(K>=0)and Not VIsStr[K]Then SetInt(N1,SVal(ScReqResult,0))Else SetStr(N1,ScReqResult);
  Exit;
 End;
 If W='KEYSTROKE' Then Begin ScCall(17,ExprStr,'',0);Exit;End;
 If W='SCRIPT' Then Begin
  S:=ExprStr;
  ScN:=0;NVar:=0;NFrame:=0;
  If ScLoadFile(S,0)Then Begin ScIndexProcs;ScPc:=0;End Else ScPc:=0;
  Exit;
 End;
 If W='EXITTELEMATE' Then Begin
  K:=0;If Tok<>tkEnd Then K:=ExprInt;
  ScCall(19,'','',K);
  ScStop:=True;
  Exit;
 End;
 If W='USAGE' Then Begin ScCall(20,ExprStr,'',0);Exit;End;
 If W='WHEN' Then Begin
  S:=ExprStr;S2:='';If Comma Then S2:=ExprStr;
  A:=0;
  For K:=1 to 10 do If StrUp(WhenS[K])=StrUp(S)Then A:=K;
  If A=0 Then For K:=10 downto 1 do If WhenS[K]=''Then A:=K;
  If A>0 Then Begin
   If S2=''Then WhenS[A]:='' Else Begin WhenR[A]:=S2;WhenS[A]:=S;End;
  End;
  Exit;
 End;
 If W='WHENIDLE' Then Begin
  K:=ExprInt;S:='';If Comma Then S:=ExprStr;
  WhenIdleS:=S;WhenIdleT:=K;
  Exit;
 End;
 { boite a outils }
 If(W='ECHO')or(W='ECHOINT')Then Begin
  S:=ExprStr;
  If ScEchoLocal Then ScPrint(S);
  If ScEchoRemote Then ScCall(21,S,'',0);
  Exit;
 End;
 If W='ECHOTOLOCAL' Then Begin ScEchoLocal:=ExprInt<>0;Exit;End;
 If W='ECHOTOREMOTE' Then Begin ScEchoRemote:=ExprInt<>0;Exit;End;
 If(W='ECHOCOLOR')or(W='ECHOBKCOLOR')or(W='ECHOGOTOXY')or(W='ECHOCLEARSCREEN')or(W='ECHOHILITE')or
   (W='ECHONORMAL')or(W='ECHOREVERSE')or(W='ECHOBLINK')Then Begin
  S:=#27'[';
  If W='ECHOCOLOR' Then S:=S+'3'+IStr(ExprInt and 7)+'m' Else
  If W='ECHOBKCOLOR' Then S:=S+'4'+IStr(ExprInt and 7)+'m' Else
  If W='ECHOGOTOXY' Then Begin A:=ExprInt;Comma;B:=ExprInt;S:=S+IStr(B+1)+';'+IStr(A+1)+'H';End Else
  If W='ECHOCLEARSCREEN' Then S:=S+'2J' Else
  If W='ECHOHILITE' Then S:=S+'1m' Else
  If W='ECHONORMAL' Then S:=S+'0m' Else
  If W='ECHOREVERSE' Then S:=S+'7m' Else S:=S+'5m';
  If ScEchoLocal Then ScPrint(S);
  If ScEchoRemote Then ScCall(21,S+'','',1);
  Exit;
 End;
 If W='PHONESIZE' Then Begin SetInt(OutVar,NFon);Exit;End;
 If W='PHONEREAD' Then Begin
  K:=ExprInt;Comma;N1:=OutVar;Comma;N2:=OutVar;
  If(K>=1)and(K<=NFon)Then Begin SetStr(N1,Fon[K].Name);SetStr(N2,Fon[K].Phone);ScSuccess:=1;End Else ScSuccess:=0;
  Exit;
 End;
 If W='PHONEWRITE' Then Begin
  K:=ExprInt;Comma;S:=ExprStr;Comma;S2:=ExprStr;
  ScCall(28,S,S2,K);
  Exit;
 End;
 If W='PHONEFIND' Then Begin
  S:=ExprStr;Comma;N1:=OutVar;A:=0;
  For K:=NFon downto 1 do If PosI(S,Fon[K].Name)>0 Then A:=K;
  SetInt(N1,A);
  Exit;
 End;
 { procedure du script }
 K:=ProcFind(W);
 If K>=0 Then Begin
  ScCallProc(K);
  Exit;
 End;
 ScError(T('Instruction inconnue : ','Unknown statement: ')+W);
End;

Function ScThread(Arg:LongInt):LongInt;
Var
 L:LongInt;
Begin
 ScErr:='';ScPc:=0;NFrame:=0;
 While(ScPc<ScN)and Not ScStop and(ScErr='')do Begin
  L:=ScPc;
  Inc(ScPc);
  SetLine(ScLn[L]);
  If(Tok=tkOp)and(TokS='#')Then Continue;
  ExecStmt;
  If(ScErr='')and(Tok<>tkEnd)and Not(FirstWord(L)='CASE')and Not(FirstWord(L)='OTHERWISE')and
    (ScPc=L+1)Then ScError(T('Fin de ligne attendue','End of line expected'));
  If ScErr<>''Then Begin
   ScPrint(#13#10+T('Erreur de script, ligne ','Script error, line ')+IStr(L+1)+' : '+ScErr+#13#10);
   If TestMode Then LogCom('  script, ligne '+IStr(L+1)+' : '+ScErr+' ['+ScLn[L]+']');
  End;
 End;
 If ScFileH<>-1 Then FxClose(ScFileH);
 ScFileH:=-1;
 ScWantKbd:=False;
 ScRunning:=False;
 ScThread:=0;
End;

{ ==================================================================== }
{ Fenetres, ligne d'etat, aide, boucle principale                      }
{ ==================================================================== }

Var
 HelpT:TText;
 StatusMsg:String;
 StatusT:LongInt;
 InBg:Boolean;
 PasteLine,PasteWaitT:LongInt;
 PasteOn:Boolean;
 PasteText:TText;
 PrintSrc,PrintDst:LongInt;
 MoveMode:LongInt;          { 0 rien, 1 deplacer, 2 redimensionner (clavier) }
 DragWin,DragMode,DragX,DragY:LongInt;
 SaverOn:Boolean;
 ImageName:String;
 StartTerm,NoInit,StartOnline,StartDial,FullScreen:Boolean;
 StartScript,StartFon:String;
 ExitCode:LongInt;
 S_Alarm:String;

Procedure SetStatus(S:String);Begin
 StatusMsg:=S;StatusT:=KTicks;
End;

Function WinTitle(W:LongInt):String;Begin
 Case W of
  wDial:WinTitle:=T('Dialogue','Dial')+' - '+BaseName(FonName);
  wTerm:WinTitle:='Terminal';
  wEdit:If Ed.Name<>''Then WinTitle:=T('Edition','Edit')+' - '+BaseName(Ed.Name)Else WinTitle:=T('Edition','Edit');
  wView:If Vw.Name<>''Then WinTitle:=T('Vue','View')+' - '+BaseName(Vw.Name)Else WinTitle:=T('Vue','View');
  wBack:WinTitle:=T('Arri'#138're','Back');
  wMacro:WinTitle:=T('Macro','Macro');
  wDos:WinTitle:=T('Commandes','DOS command');
  wXfer:WinTitle:=T('Transfert','Transfer');
  wStack:WinTitle:=T('Pile de commandes','Command stack');
  wHelp:WinTitle:=T('Aide','Help');
  wClip:WinTitle:=T('Presse-papiers','Clipboard');
  Else WinTitle:='';
 End;
End;

Function ActiveWin:LongInt;Begin
 If NZ>0 Then ActiveWin:=ZOrd[NZ]Else ActiveWin:=0;
End;

Procedure WinRect(W:LongInt;Var X1,Y1,X2,Y2:LongInt);Begin
 If(W=wTerm)or WZoom[W]Then Begin
  X1:=0;Y1:=WorkY1;X2:=ScrW-1;Y2:=WorkY2;
  If W<>wTerm Then Exit;
  Exit;
 End;
 X1:=WX1[W];Y1:=WY1[W];X2:=WX2[W];Y2:=WY2[W];
 If Y1<WorkY1 Then Begin Y2:=Y2+WorkY1-Y1;Y1:=WorkY1;End;
 If Y2>WorkY2 Then Y2:=WorkY2;
 If X2>ScrW-1 Then X2:=ScrW-1;
 If Y2<Y1+3 Then Y2:=Y1+3;
End;

Procedure OpenWin(W:LongInt);
Var
 J,K:LongInt;
Begin
 If(W<1)or(W>NWin)Then Exit;
 K:=0;
 For J:=1 to NZ do If ZOrd[J]<>W Then Begin Inc(K);ZOrd[K]:=ZOrd[J];End;
 NZ:=K;
 { le terminal reste toujours au fond }
 If W=wTerm Then Begin
  Move(ZOrd[1],ZOrd[2],NZ*4);
  ZOrd[1]:=wTerm;Inc(NZ);
  { il devient actif : on le met aussi en haut }
  If NZ>1 Then Begin
   Move(ZOrd[2],ZOrd[1],(NZ-1)*4);
   ZOrd[NZ]:=wTerm;
  End;
 End
  Else
 Begin
  Inc(NZ);ZOrd[NZ]:=W;
 End;
 WOpen[W]:=True;
End;

Procedure CloseWin(W:LongInt);
Var
 J,K:LongInt;
Begin
 If W=wTerm Then Exit;
 K:=0;
 For J:=1 to NZ do If ZOrd[J]<>W Then Begin Inc(K);ZOrd[K]:=ZOrd[J];End;
 NZ:=K;
 WOpen[W]:=False;
 If NZ=0 Then OpenWin(wTerm);
 { le terminal au fond s'il n'est pas actif }
End;

{ ---- dessin ---- }
Procedure DrawFrame(W:LongInt;X1,Y1,X2,Y2:LongInt;Act:Boolean;A:Byte);
Var
 S:String;
Begin
 Box(X1,Y1,X2,Y2,A);
 Frame(X1,Y1,X2,Y2,A,Act);
 S:=' '+WinTitle(W)+' ';
 If Length(S)>X2-X1-6 Then S:=Copy(S,1,X2-X1-6);
 PutS(X1+(X2-X1+1-Length(S))div 2,Y1,S,A);
 If Act Then Begin
  PutS(X1+1,Y1,'['+#254+']',A);
  PutS(X2-3,Y1,'['+#24+']',A);
 End;
End;

Procedure DrawTerm(Act:Boolean);
Var
 Y,X,W,H,Y0:LongInt;
Begin
 Y0:=WorkY1;
 H:=MinL(TermH,WorkY2-WorkY1+1);
 W:=MinL(TermW,ScrW);
 For Y:=0 to H-1 do Move(TCell[Y*TermW],Scr[(Y0+Y)*ScrW],W*2);
 If ChatMode Then Begin
  Y:=WorkY2-6;
  Box(0,Y,ScrW-1,WorkY2,$1F);
  Frame(0,Y,ScrW-1,WorkY2,$1F,False);
  PutS(2,Y,T(' Clavardage (Alt+C pour finir) ',' Chat (Alt+C to end) '),$1F);
  For X:=0 to 4 do PutS(1,Y+1+X,Copy(ChatLines[X+MaxL(0,ChatY-4)],1,ScrW-2),$1F);
  If Act Then Begin
   CurOn:=True;CurX:=1+Length(ChatLines[ChatY]);CurY:=Y+1+MinL(4,ChatY);
  End;
  Exit;
 End;
 If Act and TCurVis and(TY<H)Then Begin
  CurOn:=True;CurX:=TX;CurY:=Y0+TY;
 End;
End;

Procedure DrawDial(X1,Y1,X2,Y2:LongInt;Act:Boolean);
Var
 Y,K,H:LongInt;
 S:String;
 A:Byte;
Begin
 H:=Y2-Y1-1;
 If Dialing Then H:=H-4;
 If FonCol=0 Then S:='  No  '+PadRight(T('Nom','Name'),26)+PadRight(T('Num'#130'ro','Number'),22)+PadRight(T('Vitesse','Baud'),8)+'Term   P'
  Else S:='  No  '+PadRight(T('Nom','Name'),22)+PadRight('Script',13)+PadRight(T('Journal','Log'),13)+PadRight('Total',6)+T('Dernier','Last');
 PutS(X1+1,Y1+1,Copy(PadRight(S,X2-X1-1),1,X2-X1-1),$3E);
 If FonSel<1 Then FonSel:=1;
 If FonSel>NFon Then FonSel:=NFon;
 If FonTop>FonSel Then FonTop:=FonSel;
 If FonSel>=FonTop+H Then FonTop:=FonSel-H+1;
 If FonTop<1 Then FonTop:=1;
 For Y:=0 to H-1 do Begin
  K:=FonTop+Y;
  If K>NFon Then S:='' Else With Fon[K]do Begin
   If Sel Then S:=#16 Else S:=' ';
   S:=S+PadLeft(IStr(K),3)+'  ';
   If FonCol=0 Then Begin
    S:=S+PadRight(Copy(Name,1,25),26)+PadRight(Copy(Phone,1,21),22);
    If Baud>0 Then S:=S+PadRight(IStr(Baud),8)Else S:=S+PadRight('-',8);
    S:=S+PadRight(TermNames[Term],7)+Proto;
   End
    Else
   S:=S+PadRight(Copy(Name,1,21),22)+PadRight(Script,13)+PadRight(LogF,13)+PadRight(IStr(Total),6)+Last;
  End;
  If(K=FonSel)and Act Then A:=$70 Else If K=FonSel Then A:=$1E Else A:=$3F;
  PutS(X1+1,Y1+2+Y,Copy(PadRight(S,X2-X1-1),1,X2-X1-1),A);
 End;
 If Dialing Then Begin
  Y:=Y2-4;
  PutS(X1+1,Y,Dup(BoxCh(0,False),X2-X1-1),$3F);
  If DialCur>0 Then S:=Fon[DialCur].Name+'  '+Fon[DialCur].Phone Else S:=DialManual;
  PutS(X1+2,Y+1,Copy(T('Appel : ','Calling: ')+S,1,X2-X1-3),$3F);
  PutS(X1+2,Y+2,T('Essai ','Attempt ')+IStr(DialAttempt)+'   '+T('Temps ','Time ')+HMS(KTicks-DialT0)+' / '+IStr(DialLimit)+' s   '+
       T('Dernier : ','Last: ')+Copy(DialResult,1,24),$3F);
  PutS(X1+2,Y+3,T('Espace : suivant  Entr'#130'e : arr'#136't (voix)  Echap : annuler  + - : temps','Space: next  Enter: stop (voice)  Esc: cancel  + -: time'),$3E);
 End;
End;

Procedure DrawMacro(X1,Y1,X2,Y2:LongInt;Act:Boolean);
Var
 Y,K,N,Top:LongInt;
 A:Byte;
Begin
 N:=MacGroupSize(MacGroup);
 If MacSel>N Then MacSel:=N;
 If MacSel<1 Then MacSel:=1;
 Top:=1;
 If MacSel>Y2-Y1-2 Then Top:=MacSel-(Y2-Y1-2)+1;
 PutS(X1+1,Y1+1,Copy(PadRight(' '+ItemName(7,MinL(MacGroup,7))+T('  (Entr'#130'e : modifier, Pg.Prec/Pg.Suiv : groupe)','  (Enter: edit, PgUp/PgDn: group)'),X2-X1-1),1,X2-X1-1),$3E);
 For Y:=0 to Y2-Y1-3 do Begin
  K:=Top+Y;
  If K>N Then Break;
  If(K=MacSel)and Act Then A:=$70 Else A:=$3F;
  PutS(X1+1,Y1+2+Y,Copy(PadRight(' '+PadRight(MacLabel(MacGroup,K),12)+MacValue(MacGroup,K),X2-X1-1),1,X2-X1-1),A);
 End;
End;

Procedure DrawStack(X1,Y1,X2,Y2:LongInt;Act:Boolean);
Var
 Y:LongInt;
 A:Byte;
Begin
 If StackSel>=StackN Then StackSel:=StackN-1;
 If StackSel<0 Then StackSel:=0;
 If StackN=0 Then PutS(X1+2,Y1+2,T('(vide : les lignes tap'#130'es au terminal)','(empty: lines typed in the terminal)'),$3F);
 For Y:=0 to MinL(StackN,Y2-Y1-1)-1 do Begin
  If(Y=StackSel)and Act Then A:=$70 Else A:=$3F;
  PutS(X1+1,Y1+1+Y,Copy(PadRight(' '+StackLines[Y],X2-X1-1),1,X2-X1-1),A);
 End;
End;

Procedure DrawDos(X1,Y1,X2,Y2:LongInt;Act:Boolean);
Var
 P,S:String;
 W,H,Top,Y:LongInt;
Begin
 H:=Y2-Y1-2;
 Top:=DosT.N-H;
 If DosT.Top>0 Then Top:=DosT.Top;
 If Top<0 Then Top:=0;
 For Y:=0 to H-1 do PutS(X1+1,Y1+1+Y,Copy(PadRight(TxtGet(DosT,Top+Y),X2-X1-1),1,X2-X1-1),$07);
 W:=X2-X1-1;
 If DosChildPid<>0 Then P:=T('[en cours] ','[running] ')Else P:='';
 P:=P+DosPrompt;
 S:=P+DosLine;
 If Length(S)>W-1 Then S:=Copy(S,Length(S)-W+2,255);
 PutS(X1+1,Y2-1,PadRight(S,W),$0F);
 If Act Then Begin
  CurOn:=True;
  CurX:=X1+1+MinL(Length(S),Length(P)+DosPos);CurY:=Y2-1;
  If CurX>X2-1 Then CurX:=X2-1;
 End;
End;

Procedure DrawWin(W:LongInt);
Var
 X1,Y1,X2,Y2:LongInt;
 Act:Boolean;
 A:Byte;
Begin
 Act:=W=ActiveWin;
 If W=wTerm Then Begin DrawTerm(Act);Exit;End;
 WinRect(W,X1,Y1,X2,Y2);
 Case W of
  wDial,wMacro,wStack:A:=$3F;
  wDos:A:=$07;
  wXfer:A:=$1F;
  wHelp:A:=$70;
  Else A:=$1F;
 End;
 DrawFrame(W,X1,Y1,X2,Y2,Act,A);
 Case W of
  wDial:DrawDial(X1,Y1,X2,Y2,Act);
  wEdit:Begin
   TxtDraw(Ed,X1+1,Y1+1,X2-1,Y2-1,$1F,$71,Act);
   If Ed.Modified Then PutS(X1+2,Y2,'*',A);
   PutS(X2-16,Y2,' '+IStr(Ed.CL+1)+':'+IStr(Ed.CC+1)+' ',A);
   If Act Then If InsMode Then CurKind:=1 Else CurKind:=2;
  End;
  wView:TxtDraw(Vw,X1+1,Y1+1,X2-1,Y2-1,$1F,$71,Act);
  wBack:Begin
   TxtDraw(Bk,X1+1,Y1+1,X2-1,Y2-1,$1F,$71,Act);
   If ScrollLock Then PutS(X1+2,Y2,T(' Arr'#136't d'#130'fil. ',' Scroll lock '),A);
   If Not Capture Then PutS(X1+20,Y2,T(' Capture arr'#136't'#130'e ',' Capture off '),A);
   PutS(X2-16,Y2,' '+IStr(Bk.CL+1)+'/'+IStr(Bk.N)+' ',A);
  End;
  wClip:TxtDraw(Clip,X1+1,Y1+1,X2-1,Y2-1,$1F,$71,Act);
  wHelp:TxtDraw(HelpT,X1+1,Y1+1,X2-1,Y2-1,$70,$70,False);
  wMacro:DrawMacro(X1,Y1,X2,Y2,Act);
  wDos:DrawDos(X1,Y1,X2,Y2,Act);
  wXfer:DrawXfer(X1+1,Y1+1,X2-1,Y2-1);
  wStack:DrawStack(X1,Y1,X2,Y2,Act);
 End;
 { ombre }
 If Not WZoom[W]Then Begin
  For A:=0 to 0 do;
 End;
End;

Function OnlineStr:String;Begin
 If Online Then OnlineStr:=T('En ligne ','Online ')+HMS(KTicks-OnlineT)
  Else OnlineStr:=T('Hors ligne','Offline');
End;

Procedure DrawStatus;
Var
 S,P:String;
 Y:LongInt;
Begin
 Y:=ScrH-1;
 Box(0,Y,ScrW-1,Y,$70);
 If(StatusMsg<>'')and(KTicks-StatusT<4000)Then Begin
  PutS(1,Y,Copy(StatusMsg,1,ScrW-2),$74);
  Exit;
 End;
 P:=Parity;If P='' Then P:='N';
 If LnKind=2 Then P:='Telnet '+LnHost Else P:='COM'+IStr(ComPort)+' '+IStr(Baud)+' '+UpC(P[1])+IStr(DataBits)+IStr(StopBits);
 If LnKind=0 Then P:='COM'+IStr(ComPort)+T(' absent',' none');
 S:=' F1 '+T('Aide','Help')+' '#179' '+OnlineStr+' '#179' '+TermNames[TermType]+' '#179' '+P;
 If XfActive Then S:=S+' '#179' '+ProtoTitle(XfProtoK)+' '+IStr(XfPos div 1024)+'K';
 If LogH<>-1 Then S:=S+' '#179' LOG';
 If ScRunning Then S:=S+' '#179' SCR';
 If Learning Then S:=S+' '#179' '+T('APPR','LEARN');
 If PrnLog Then S:=S+' '#179' PRN';
 If Doorway Then S:=S+' '#179' DOOR';
 If CurName<>''Then S:=S+' '#179' '+CurName;
 PutS(0,Y,Copy(S,1,ScrW),$70);
 PutS(1,Y,'F1',$74);
End;

Procedure RedrawAll;
Var
 J:LongInt;
Begin
 If MenuBarOn Then WorkY1:=1 Else WorkY1:=0;
 If StatusOn Then WorkY2:=ScrH-2 Else WorkY2:=ScrH-1;
 TermResize(MinL(ScrW,MaxCols),WorkY2-WorkY1+1);
 CurOn:=False;CurKind:=1;
 FillR(0,WorkY1,ScrW-1,WorkY2,#176,$17);
 For J:=1 to NZ do DrawWin(ZOrd[J]);
 If MenuBarOn Then ShowMenuBar(-1);
 If StatusOn Then DrawStatus;
 If SaverOn Then Begin
  FillR(0,0,ScrW-1,ScrH-1,' ',$07);
  J:=(KTicks div 2000);
  PutS((J*7)mod(ScrW-14),(J*3)mod ScrH,'Zero TeleMate',$08);
  CurOn:=False;
 End;
End;

{ ---- aide (F1) : selon la fenetre, et etat ---- }
Procedure HelpAdd(S:String);Begin TxtAdd(HelpT,S);End;

Procedure ShowHelp;
Var
 W:LongInt;
Begin
 W:=ActiveWin;
 TxtClear(HelpT);
 HelpAdd(' Zero TeleMate '+Version+T(' - communication par modem et Telnet',' - modem and Telnet communication'));
 HelpAdd('');
 Case W of
  wTerm:Begin
   HelpAdd(T(' TERMINAL : ce que vous tapez va au correspondant.',' TERMINAL: what you type goes to the remote.'));
   HelpAdd(T('   Pg.Prec envoyer  Pg.Suiv recevoir  Alt+L journal  Alt+S script',
             '   PgUp upload  PgDn download  Alt+L log  Alt+S script'));
   HelpAdd(T('   Alt+N apprendre  Alt+P coller  Alt+Q citer  Alt+I image  Alt+Y pile',
             '   Alt+N learn  Alt+P paste  Alt+Q quote  Alt+I image  Alt+Y stack'));
   HelpAdd(T('   Alt+C clavardage  Alt+G origine  Alt+A r'#130'ponse  Alt+H raccrocher',
             '   Alt+C chat  Alt+G originate  Alt+A answer  Alt+H hang up'));
   HelpAdd(T('   Alt+= Doorway : les touches vont telles quelles au correspondant',
             '   Alt+= doorway: keys are sent as is to the remote'));
   HelpAdd(T('   Ctrl+D'#130'but effacer  Ctrl+Fin Break  Ctrl+Haut ou 5 : tampon arri'#138're',
             '   Ctrl+Home clear  Ctrl+End break  Ctrl+Up or 5: back buffer'));
  End;
  wDial:Begin
   HelpAdd(T(' DIALOGUE : r'#130'pertoire de num'#130'rotation.',' DIAL: phone directory.'));
   HelpAdd(T('   Espace choisir  Entr'#130'e composer la liste  Ins composer l'#39'entr'#130'e',
             '   Space select  Enter dial list  Ins dial entry'));
   HelpAdd(T('   F2 sauver  F3 charger  F4 chercher  F5 suivant  F6 modifier  F7 aller '#133,
             '   F2 save  F3 load  F4 find  F5 next  F6 edit  F7 goto'));
   HelpAdd(T('   F8 composition manuelle  F9 r'#130'viser le script  F10 ajouter  Suppr retirer',
             '   F8 manual dial  F9 revise script  F10 append  Del remove'));
   HelpAdd(T('   Gauche/Droite : autres colonnes. TELNET:h'#147'te:port pour Internet.',
             '   Left/Right: other columns. TELNET:host:port for Internet.'));
  End;
  wEdit,wView,wBack,wClip:Begin
   HelpAdd(T(' EDITION, VUE, ARRIERE : F10 marquer, Alt+C copier, Alt+U couper,',' EDIT, VIEW, BACK: F10 mark, Alt+C copy, Alt+U cut,'));
   HelpAdd(T('   Alt+G '#130'tiqueter les fichiers, Alt+P coller, Alt+Q citer, Alt+A '#130'crire,',
             '   Alt+G tag files, Alt+P paste, Alt+Q quote, Alt+A write,'));
   HelpAdd(T('   F2 sauver  F3 charger  F4 chercher  F5 suivant  F6 remplacer  F7 aller '#133,
             '   F2 save  F3 load  F4 find  F5 next  F6 replace  F7 goto'));
   HelpAdd(T('   F8 filtre  F9 reformater  ; touches WordStar (^E ^X ^S ^D ^R ^C ^Y).',
             '   F8 filter  F9 reformat ; WordStar keys (^E ^X ^S ^D ^R ^C ^Y).'));
  End;
  wDos:Begin
   HelpAdd(T(' COMMANDES : DIR CD MD RD CLS COPY DEL REN MOVE TYPE INS ;',' DOS COMMAND: DIR CD MD RD CLS COPY DEL REN MOVE TYPE INS ;'));
   HelpAdd(T('   les autres passent par CMD.EXE ; le transfert continue pendant ce temps.',
             '   other commands go to CMD.EXE while the transfer goes on.'));
  End;
  wMacro:HelpAdd(T(' MACRO : ^M ^[ ~ ^# (DTR) ^% (Break) ^$ ^& ^* ^( ^) ^- ^= ^\',
                   ' MACRO: ^M ^[ ~ ^# (DTR) ^% (break) ^$ ^& ^* ^( ^) ^- ^= ^\'));
 End;
 HelpAdd('');
 HelpAdd(T(' Alt+lettre : ouvrir une fen'#136'tre (D T E V B M), une seconde fois son menu ;',
           ' Alt+letter: open a window (D T E V B M), twice for its menu;'));
 HelpAdd(T(' Alt+W fen'#136'tres  Alt+O options  Alt+R commandes  Alt+J DOS  Alt+F fichiers',
           ' Alt+W window  Alt+O options  Alt+R DOS command  Alt+J CMD.EXE  Alt+F files'));
 HelpAdd(T(' Alt+K presse-papiers  Alt+Z agrandir  Alt+- barres  Alt+X sortir',
           ' Alt+K clipboard  Alt+Z zoom  Alt+- bars  Alt+X exit'));
 HelpAdd('');
 HelpAdd(T(' ETAT',' STATUS'));
 HelpAdd(T('   Nom : ','   Name: ')+CurName+T('   M'#130'mo : ','   Memo: ')+CurMemo);
 HelpAdd(T('   Port : ','   Port: ')+'COM'+IStr(ComPort)+' '+IStr(Baud)+' '+Parity+IStr(DataBits)+IStr(StopBits)+
         T('   Ligne : ','   Line: ')+OnlineStr);
 If LogH<>-1 Then HelpAdd(T('   Journal : ','   Log: ')+LogName)Else HelpAdd(T('   Journal : aucun','   Log: none'));
 If ScRunning Then HelpAdd('   Script : '+ScName)Else HelpAdd(T('   Script : aucun','   Script: none'));
 HelpAdd(T('   Imprimante : ','   Printer: ')+Copy(T('non oui','off on '),1+4*Ord(PrnLog),3)+
         T('   Tampon arri'#138're : ','   Back buffer: ')+IStr(Bk.N)+T(' lignes',' lines'));
 If Online Then HelpAdd('   '+TodayStr+'  '+NowStr)
  Else HelpAdd('   '+TodayStr+'  '+NowStr+T('   Hors ligne depuis : ','   Offline since: ')+HMS(KTicks-OfflineT));
 If AlarmMsg<>''Then HelpAdd(T('   Alarme : ','   Alarm: ')+AlarmMsg);
 HelpT.Top:=0;
 OpenWin(wHelp);
End;

{ ---- actions ---- }
Procedure TermClearAll;Begin
 TermReset;TermClear;
End;

Procedure ToggleLog;
Var
 S:String;
Begin
 If LogH<>-1 Then Begin
  LogClose;
  SetStatus(T('Journal ferm'#130,'Log closed'));
  Exit;
 End;
 S:=AddSlash(DirLog)+'TM.LOG';
 If Not AskStr(T('Fichier journal','Log session'),T('Fichier :','File:'),S,40)Then Exit;
 LogOpen(S);
 If LogH=-1 Then ErrorBox(T('Ouverture impossible : ','Cannot open: ')+S,'')Else SetStatus(T('Journal : ','Log: ')+S);
End;

Procedure ScriptStart(Name:String);Begin
 If ScRunning Then Begin
  ScStop:=True;
  I:=KTicks;
  While ScRunning and(KTicks-I<3000)do DosSleep(20);
 End;
 ScN:=0;NVar:=0;NFrame:=0;NProc:=0;
 If Not ScLoadFile(Name,0)Then Begin
  ErrorBox(T('Script introuvable : ','Script not found: ')+Name,'');
  Exit;
 End;
 ScIndexProcs;
 ScName:=Name;
 ScStop:=False;ScSuccess:=0;ScFound:=0;ScWait:=30;ScFileH:=-1;ScWin:='';
 ScEchoLocal:=True;ScEchoRemote:=True;
 For I:=1 to 10 do WhenS[I]:='';
 WhenIdleT:=0;
 ScRxTail:=ScRxHead;
 ScRunning:=True;
 If DosCreateThread(LongInt(@ScTid),LongInt(@ScThread),0,0,1048576)<>0 Then ScRunning:=False;
End;

Procedure AskScript;
Var
 S:String;
 Ok:Boolean;
Begin
 If ScRunning Then Begin
  If YesNo(T('Arr'#136'ter le script ','Stop script ')+ScName+' ?','')Then ScStop:=True;
  Exit;
 End;
 S:=CurDir;
 ChangeDir(DirScript,Ok);
 If FileDialog('Script',S,False,False,'*.SCR')Then ScriptStart(S);
 ChangeDir(S,Ok);
End;

Procedure LearnStart;
Var
 S:String;
Begin
 If Learning Then Begin
  If LearnKeys<>''Then WriteLn(LearnF,'PUT "',LearnKeys,'",');
  Close(LearnF);IOResult;
  Learning:=False;
  SetStatus(T('Script appris : ','Script learned: ')+LearnName);
  Exit;
 End;
 S:=AddSlash(DirScript)+'APPRIS.SCR';
 If Not AskStr(T('Apprendre un script','Learn script'),T('Fichier :','File:'),S,40)Then Exit;
 Assign(LearnF,S);
 Rewrite(LearnF);
 If IOResult<>0 Then Begin
  S:=WritableName(BaseName(S));
  Assign(LearnF,S);Rewrite(LearnF);
  If IOResult<>0 Then Begin ErrorBox(T('Cr'#130'ation impossible','Cannot create'),S);Exit;End;
 End;
 WriteLn(LearnF,'; script appris par Zero TeleMate le ',ScDateStr,' ',Time24);
 LearnName:=S;LearnKeys:='';
 Learning:=True;
 SetStatus(T('Apprentissage : Alt+N pour finir','Learning: Alt+N to stop'));
End;

Procedure LearnKey(C:LongInt);
Var
 W:String;
Begin
 If Not Learning Then Exit;
 If C=13 Then Begin
  W:=LastLine;
  If TrimSp(W)=''Then W:=LearnLine;
  W:=TrimSp(W);
  If Length(W)>20 Then W:=Copy(W,Length(W)-19,20);
  While Pos('"',W)>0 do Delete(W,1,Pos('"',W));
  If W<>''Then WriteLn(LearnF,'WAITFOR "',W,'",30');
  WriteLn(LearnF,'PUT "',LearnKeys,'"');
  LearnKeys:='';
 End
  Else
 If C=8 Then Begin If LearnKeys<>''Then Delete(LearnKeys,Length(LearnKeys),1);End
  Else
 If(C>=32)and(C<>34)and(Length(LearnKeys)<200)Then LearnKeys:=LearnKeys+Chr(C);
End;

Procedure DoImage(Name:String);
Var
 H,Y:LongInt;
Begin
 If Name=''Then Name:=AddSlash(DirImage)+'TM.IMG';
 H:=FxAppend(Name);
 If H=-1 Then H:=FxAppend(WritableName(BaseName(Name)));
 If H=-1 Then Exit;
 FxWriteStr(H,'--- '+TodayStr+' '+NowStr+' ---'#13#10);
 For Y:=0 to TermH-1 do FxWriteStr(H,TermRowText(Y)+#13#10);
 FxClose(H);
 SetStatus(T('Image de l'#39#130'cran ajout'#130'e '#133' ','Screen image appended to ')+Name);
End;

{ initiales de l'auteur du message (lignes From: / De :) }
Function GuessInitials:String;
Var
 J,K:LongInt;
 S,R:String;
Begin
 GuessInitials:='';
 If Not GuessInit Then Exit;
 For J:=Bk.N-1 downto MaxL(0,Bk.N-300)do Begin
  S:=TrimSp(TxtGet(Bk,J));
  K:=0;
  If PosI('FROM:',S)=1 Then K:=6 Else If PosI('DE :',S)=1 Then K:=5 Else If PosI('FM:',S)=1 Then K:=4;
  If K>0 Then Begin
   S:=TrimSp(Copy(S,K,255))+' ';R:='';
   While(S<>'')and(Length(R)<3)do Begin
    If UpC(S[1])in['A'..'Z']Then R:=R+UpC(S[1]);
    Delete(S,1,Pos(' ',S));
    S:=TrimSp(S)+' ';
    If S=' ' Then S:='';
   End;
   GuessInitials:=R;
   Exit;
  End;
 End;
End;

Function QuotePfx:String;
Var
 S:String;
Begin
 S:=QuotePrefix;
 If Pos('@',S)>0 Then Begin
  Insert(GuessInitials,S,Pos('@',S));
  Delete(S,Pos('@',S),1);
 End;
 QuotePfx:=S;
End;

{ coller / citer : lignes envoyees en arriere-plan }
Procedure PasteStart(Var Src:TText;Quote:Boolean;Marked:Boolean);
Var
 L1,C1,L2,C2,J:LongInt;
 P:String;
Begin
 If XfActive Then Exit;
 TxtClear(PasteText);
 If Quote Then P:=QuotePfx Else P:='';
 If Marked and Src.MarkOn Then Begin
  MarkRange(Src,L1,C1,L2,C2);
  For J:=L1 to L2 do TxtAdd(PasteText,P+TxtGet(Src,J));
 End
  Else
 If Marked Then TxtAdd(PasteText,P+TxtGet(Src,Src.CL))
  Else
 For J:=0 to Src.N-1 do TxtAdd(PasteText,P+TxtGet(Src,J));
 Src.MarkOn:=False;
 PasteLine:=0;PasteOn:=PasteText.N>0;PasteWaitT:=KTicks;
End;

Procedure PastePump;
Var
 S:String;
Begin
 If Not PasteOn or XfActive Then Exit;
 If(TxCount>256)or(KTicks-PasteWaitT<0)or(MacQ<>'')Then Exit;
 If PasteLine>=PasteText.N Then Begin PasteOn:=False;TxtClear(PasteText);Exit;End;
 S:=TxtGet(PasteText,PasteLine);
 Inc(PasteLine);
 TermSendStr(S);
 TermSendChar(13);
 PasteWaitT:=KTicks+LinePace*50;
End;

Procedure PrintFile;
Var
 S:String;
Begin
 If PrintSrc<>-1 Then Begin
  If YesNo(T('Arr'#136'ter l'#39'impression ?','Stop printing?'),'')Then Begin
   FxClose(PrintSrc);FxClose(PrintDst);PrintSrc:=-1;PrintDst:=-1;
  End;
  Exit;
 End;
 S:='';
 If Not FileDialog(T('Imprimer un fichier','Print file'),S,False,False,'*.*')Then Exit;
 PrintSrc:=FxOpenR(S);
 If PrintSrc=-1 Then Exit;
 PrintDst:=FxCreate('PRN');
 If PrintDst=-1 Then Begin
  FxClose(PrintSrc);PrintSrc:=-1;
  ErrorBox(T('Imprimante absente (PRN).','No printer (PRN).'),'');
 End;
End;

Procedure PrintPump;
Var
 B:TXBuf;
 N:LongInt;
Begin
 If PrintSrc=-1 Then Exit;
 N:=FxRead(PrintSrc,B,0,512);
 If N>0 Then FxWrite(PrintDst,B,0,N);
 If N<512 Then Begin
  FxClose(PrintSrc);FxClose(PrintDst);PrintSrc:=-1;PrintDst:=-1;
  SetStatus(T('Impression termin'#130'e','Printing done'));
 End;
End;

Procedure TogglePrnLog;Begin
 If PrnLog Then Begin
  FxClose(PrnH);PrnH:=-1;PrnLog:=False;
 End
  Else
 Begin
  PrnH:=FxCreate('PRN');
  PrnLog:=PrnH<>-1;
  If Not PrnLog Then ErrorBox(T('Imprimante absente (PRN).','No printer (PRN).'),'');
 End;
End;

Procedure DoHangup;Begin
 If ConfirmHang and Online and Not TestMode Then
  If Not YesNo(T('Raccrocher ?','Hang up?'),'')Then Exit;
 HangUp;
 SetStatus(T('Raccroch'#130,'Hung up'));
End;

Procedure LoadFonAsk;
Var
 S:String;
Begin
 S:=FonName;
 If FileDialog(T('Charger un r'#130'pertoire','Load directory'),S,False,False,'*.FON')Then
  If Not FonLoad(S)Then ErrorBox(T('Lecture impossible : ','Cannot read: ')+S,'');
End;

Procedure FonFindNext(Next:Boolean);
Var
 K,J:LongInt;
Begin
 If FonFind=''Then Exit;
 K:=FonSel;
 If Next Then Inc(K);
 For J:=K to NFon do If(PosI(FonFind,Fon[J].Name)>0)or(PosI(FonFind,Fon[J].Phone)>0)Then Begin FonSel:=J;Exit;End;
 Beep;
End;

Procedure FonAppend10;
Var
 J:LongInt;
Begin
 For J:=1 to 10 do If NFon<MaxFon Then Begin
  Inc(NFon);
  FonDefault(Fon[NFon]);
 End;
End;

Procedure FonRemove;
Var
 J:LongInt;
Begin
 If(NFon=0)or(FonSel<1)Then Exit;
 If Not YesNo(T('Retirer l'#39'entr'#130'e ','Remove entry ')+IStr(FonSel)+' ?',Fon[FonSel].Name)Then Exit;
 For J:=FonSel to NFon-1 do Fon[J]:=Fon[J+1];
 Dec(NFon);
 FonSaveAuto;
End;

Procedure ManualDial;
Var
 S:String;
Begin
 S:='';
 If AskStr(T('Composition manuelle','Manual dial'),T('Num'#130'ro :','Number:'),S,40)and(TrimSp(S)<>'')Then DialManualStart(TrimSp(S));
End;

Procedure TelnetDial;
Var
 S:String;
Begin
 S:='';
 If AskStr(T('Connexion Telnet','Telnet connection'),T('H'#147'te[:port] :','Host[:port]:'),S,40)and(TrimSp(S)<>'')Then
  DialManualStart('TELNET:'+TrimSp(S));
End;

Procedure ReviseScript;
Var
 S:String;
Begin
 If(FonSel<1)or(FonSel>NFon)Then Exit;
 S:=Fon[FonSel].Script;
 If S=''Then Begin
  S:=Copy(StrUp(Fon[FonSel].Name),1,8);
  For I:=1 to Length(S)do If Not(S[I]in['A'..'Z','0'..'9'])Then S[I]:='_';
  S:=S+'.SCR';
  Fon[FonSel].Script:=S;
  FonSaveAuto;
 End;
 If Pos('.',S)=0 Then S:=S+'.SCR';
 If Pos('\',S)=0 Then S:=AddSlash(DirScript)+S;
 If Not TxtLoad(Ed,S)Then Begin TxtClear(Ed);TxtAdd(Ed,'; script de '+Fon[FonSel].Name);TxtAdd(Ed,'');End;
 Ed.Name:=S;
 OpenWin(wEdit);
End;

Function ChangeExt(S,E:String):String;
Var
 J:LongInt;
Begin
 J:=Length(S);
 While(J>0)and(S[J]<>'.')and(S[J]<>'')do Dec(J);
 If(J>0)and(S[J]='.')Then S:=Copy(S,1,J-1);
 ChangeExt:=S+E;
End;

Procedure EdSave(Var T_:TText);
Var
 S:String;
 F:File;
Begin
 S:=T_.Name;
 If S=''Then Begin
  S:=AddSlash(DirEdit)+'SANSNOM.TXT';
  If Not FileDialog(T('Sauver','Save'),S,True,False,'*.*')Then Exit;
 End;
 If BackupSrc and FileExists(S)Then Begin
  Erase_File(ChangeExt(S,'.BAK'));
  Assign(F,S);Rename(F,ChangeExt(S,'.BAK'));IOResult;
 End;
 If TxtSaveRange(T_,S,0,T_.N-1,False)Then Begin
  T_.Name:=S;T_.Modified:=False;
  SetStatus(T('Sauv'#130': ','Saved: ')+S);
 End
  Else
 ErrorBox(T('Ecriture impossible : ','Cannot write: ')+S,'');
End;

Procedure EdLoad(Var T_:TText;Dir:String);
Var
 S,D:String;
 Ok:Boolean;
Begin
 D:=CurDir;
 If Dir<>''Then ChangeDir(Dir,Ok);
 S:='';
 If FileDialog(T('Charger','Load'),S,False,False,'*.*')Then Begin
  If Not TxtLoad(T_,S)Then ErrorBox(T('Lecture impossible : ','Cannot read: ')+S,'');
 End;
 ChangeDir(D,Ok);
End;

Procedure WriteMarked(Var T_:TText);
Var
 S:String;
 L1,C1,L2,C2:LongInt;
Begin
 S:=AddSlash(DirWrite)+'TM.TXT';
 If Not AskStr(T('Ecrire dans un fichier (ajout)','Write to file (append)'),T('Fichier :','File:'),S,40)Then Exit;
 If T_.MarkOn Then MarkRange(T_,L1,C1,L2,C2)Else Begin L1:=0;L2:=T_.N-1;End;
 If TxtSaveRange(T_,S,L1,L2,True)Then SetStatus(T('Ecrit dans ','Written to ')+S)
  Else ErrorBox(T('Ecriture impossible : ','Cannot write: ')+S,'');
 T_.MarkOn:=False;
End;

Procedure FindAsk(Var T_:TText);Begin
 If AskStr(T('Chercher','Find'),T('Texte :','Text:'),FindStr,40)Then
  If Not TxtFind(T_,FindStr,False)Then SetStatus(T('Introuvable : ','Not found: ')+FindStr);
End;

Procedure ReplaceAsk(Var T_:TText);
Var
 K1,K2,R:LongInt;
Begin
 DlgInit(T('Remplacer','Replace'),56,8);
 K1:=AddField(2,2,13,38,T('Chercher :','Find:'),FindStr);
 K2:=AddField(2,3,13,38,T('Remplacer :','Replace:'),ReplStr);
 AddButtons(5,T('Tout remplacer|Annuler','Replace all|Cancel'));
 R:=DlgRun;
 If(R<0)or(R=NCtl-1)Then Exit;
 FindStr:=CT[K1];ReplStr:=CT[K2];
 SetStatus(IStr(TxtReplaceAll(T_,FindStr,ReplStr))+T(' remplacement(s)',' replacement(s)'));
End;

Procedure GotoAsk(Var T_:TText);
Var
 S:String;
Begin
 S:='';
 If AskStr(T('Aller '#133,'Goto'),T('Ligne :','Line:'),S,8)Then Begin
  T_.CL:=SVal(S,1)-1;T_.CC:=0;
 End;
End;

Procedure FileDirectory;
Var
 S:String;
Begin
 S:='';
 If Not FileDialog(T('R'#130'pertoire de fichiers','File directory'),S,False,False,'*.*')Then Exit;
 LI[0]:=T('Envoyer','Upload');LI[1]:=T('Voir','View');LI[2]:=T('Editer','Edit');
 LI[3]:=T('Etiqueter','Tag');LI[4]:=T('Effacer','Delete');
 Case PopupPick(BaseName(S),5,0)of
  0:Begin TagList:=S;If StartTransfer(True,UpC(DefProto[1]),S,False)Then;End;
  1:If TxtLoad(Vw,S)Then OpenWin(wView);
  2:If TxtLoad(Ed,S)Then OpenWin(wEdit);
  3:If Length(TagList)<200 Then Begin If TagList<>''Then TagList:=TagList+' ';TagList:=TagList+S;End;
  4:If YesNo(T('Effacer ','Delete ')+BaseName(S)+' ?','')Then Erase_File(S);
 End;
End;

Procedure ClipWindow;Begin
 ClipLoad;
 OpenWin(wClip);
End;

{ menu de la fenetre active }
Function MenuOfWin(W:LongInt):LongInt;Begin
 Case W of
  wDial:MenuOfWin:=2;
  wTerm:MenuOfWin:=3;
  wEdit:MenuOfWin:=4;
  wView:MenuOfWin:=5;
  wBack:MenuOfWin:=6;
  wMacro:MenuOfWin:=7;
  Else MenuOfWin:=1;
 End;
End;

Function ItemChecked(M,Y:LongInt):Boolean;Begin
 ItemChecked:=False;
 Case M of
  1:If Y=0 Then ItemChecked:=WZoom[MaxL(1,ActiveWin)];
  3:Case Y of
   2:ItemChecked:=LogH<>-1;
   3:ItemChecked:=ScRunning;
   4:ItemChecked:=Learning;
   11:ItemChecked:=ChatMode;
   12:ItemChecked:=Not AnswerMode;
   13:ItemChecked:=AnswerMode;
   14:ItemChecked:=Doorway;
   19:ItemChecked:=PrnLog;
  End;
  4:Case Y of
   19:ItemChecked:=AutoIndent;
   20:ItemChecked:=BackupSrc;
  End;
  6:Case Y of
   12:ItemChecked:=ScrollLock;
   13:ItemChecked:=Capture;
  End;
  7:If Y<=7 Then ItemChecked:=MacGroup=Y;
  2:If Y=12 Then ItemChecked:=Learning;
 End;
End;

Function ItemEnabled(M,Y:LongInt):Boolean;Begin
 ItemEnabled:=True;
 If(M=3)and(Y in[0,1])Then ItemEnabled:=Not XfActive;
End;

Procedure ApplyOptions;Begin
 If Not MouseOn Then MouseDone;
 If LnKind=1 Then LnRequest(1);
 RegAll;
End;

Procedure DoOption(Y:LongInt);
Var
 S:String;
Begin
 Case Y of
  0..7:OptionsDialog(Y+1);
  9:Begin
   S:=CfgName;
   If FileDialog(T('Charger les options','Load options'),S,False,False,'*.CFG')Then Begin CfgLoad(S);ApplyOptions;End;
  End;
  10,11:SaveOptions;
 End;
End;

Procedure DoMacroMenu(Y:LongInt);
Var
 S:String;
 W:LongInt;
Begin
 Case Y of
  0..7:Begin MacGroup:=Y;MacSel:=1;OpenWin(wMacro);End;
  9..14:Begin
   W:=(Y-9)div 2;
   Case W of 0:S:='TM.MAC';1:S:='TM.PAD';Else S:='TM.KEY';End;
   S:=AddSlash(DirTM)+S;
   If Odd(Y-9)Then Begin
    If AskStr(ItemName(7,Y),T('Fichier :','File:'),S,40)Then
     If Not MacFileSave(S,W)Then If Not MacFileSave(WritableName(BaseName(S)),W)Then ErrorBox(T('Ecriture impossible','Cannot write'),S);
   End
    Else
   Begin
    If FileDialog(ItemName(7,Y),S,False,False,'*'+Copy(S,Length(S)-3,4))Then
     If Not MacFileLoad(S,W)Then ErrorBox(T('Lecture impossible','Cannot read'),S);
   End;
  End;
 End;
End;

Procedure MacroEdit;
Var
 S:String;
Begin
 S:=MacValue(MacGroup,MacSel);
 If MacGroup=7 Then S:=IStr(XlatIn[MacSel-1])+'/'+IStr(XlatOut[MacSel-1]);
 If AskStr(MacLabel(MacGroup,MacSel),T('Valeur :','Value:'),S,60)Then MacSetValue(MacGroup,MacSel,S);
End;

Function TextOfWin(W:LongInt):LongInt;Begin
 TextOfWin:=W;
End;

{ commandes communes aux fenetres de texte }
Procedure TextCmd(Var T_:TText;W,Cmd:LongInt);
{ Cmd : 0 marquer 1 copier 2 couper 3 etiqueter 4 coller 5 citer 6 ecrire
  8 nouveau 9 sauver 10 charger 12 chercher 13 suivant 14 remplacer
  15 aller 16 filtrer 17 reformater }
Begin
 Case Cmd of
  0:If T_.MarkOn Then T_.MarkOn:=False Else Begin T_.MarkOn:=True;T_.ML:=T_.CL;T_.MC:=T_.CC;End;
  1:Begin MarkCopy(T_);T_.MarkOn:=False;SetStatus(T('Copi'#130' dans le presse-papiers','Copied to clipboard'));End;
  2:If W in[wEdit,wBack]Then Begin
   MarkCopy(T_);
   If T_.MarkOn Then MarkDelete(T_)Else TxtDel(T_,T_.CL);
  End;
  3:Begin TagFiles(T_);SetStatus(T('Etiquet'#130's : ','Tagged: ')+TagList);End;
  4:If W=wEdit Then PasteInto(T_);
  5:PasteStart(T_,True,True);
  6:WriteMarked(T_);
  8:If W in[wEdit,wView]Then Begin TxtClear(T_);T_.Name:='';TxtAdd(T_,'');End;
  9:If W=wEdit Then EdSave(T_);
  10:If W=wEdit Then EdLoad(T_,DirEdit)Else EdLoad(T_,DirView);
  12:FindAsk(T_);
  13:If Not TxtFind(T_,FindStr,True)Then SetStatus(T('Introuvable : ','Not found: ')+FindStr);
  14:If W=wEdit Then ReplaceAsk(T_);
  15:GotoAsk(T_);
  16:TxtFilter(T_);
  17:If W=wEdit Then TxtReformat(T_,EdMargin);
 End;
End;

Procedure WinTextCmd(W,Cmd:LongInt);Begin
 Case W of
  wEdit:TextCmd(Ed,W,Cmd);
  wView:TextCmd(Vw,W,Cmd);
  wBack:TextCmd(Bk,W,Cmd);
  wClip:TextCmd(Clip,W,Cmd);
 End;
End;

Procedure SendFile;Begin
 If XfActive Then Exit;
 StartTransfer(True,ProtoPick(True),'',True);
End;

Procedure RecvFile;Begin
 If XfActive Then Exit;
 StartTransfer(False,ProtoPick(False),'',True);
End;

Procedure ToggleZoom;
Var
 W:LongInt;
Begin
 W:=ActiveWin;
 If(W>0)and(W<>wTerm)Then WZoom[W]:=Not WZoom[W];
End;

Procedure ToggleBars;Begin
 MenuBarOn:=Not MenuBarOn;
 StatusOn:=MenuBarOn;
End;

Procedure ConfirmExit;Begin
 If XfActive and Not TestMode Then Begin
  If Not YesNo(T('Un transfert est en cours. Sortir quand m'#136'me ?','A transfer is running. Exit anyway?'),'')Then Exit;
  XfAbort:=True;
 End;
 If Ed.Modified and(Ed.Name<>'')and Not TestMode Then
  If YesNo(T('Sauver ','Save ')+BaseName(Ed.Name)+' ?','')Then EdSave(Ed);
 Terminated:=True;
End;

Procedure DoMenu(R:LongInt);
Var
 M,Y:LongInt;
Begin
 If R=-1 Then Begin ShowHelp;Exit;End;
 If R<=0 Then Exit;
 M:=R div 100;Y:=R mod 100;
 Case M of
  1:Case Y of
   0:ToggleZoom;
   1:MoveMode:=1;
   2:MoveMode:=2;
   4:OpenWin(wDos);
   5:JumpToDos('');
   7:FileDirectory;
   9:ClipWindow;
   10:PrintFile;
   12:ConfirmExit;
  End;
  2:Case Y of
   0:FonSaveAuto;
   1:LoadFonAsk;
   2:If AskStr(T('Chercher','Find'),T('Texte :','Text:'),FonFind,30)Then FonFindNext(False);
   3:FonFindNext(True);
   4:FonEdit(FonSel);
   5:Begin
    FonFind:='';
    If AskStr(T('Aller '#133,'Goto'),T('Entr'#130'e :','Entry:'),FonFind,5)Then FonSel:=MaxL(1,MinL(NFon,SVal(FonFind,FonSel)));
    FonFind:='';
   End;
   6:ManualDial;
   7:ReviseScript;
   8:FonAppend10;
   9:FonRemove;
   11:DoHangup;
   12:LearnStart;
   13:TelnetDial;
  End;
  3:Case Y of
   0:SendFile;
   1:RecvFile;
   2:ToggleLog;
   3:AskScript;
   4:LearnStart;
   6:Begin ClipLoad;PasteStart(Clip,False,False);End;
   7:Begin ClipLoad;PasteStart(Clip,True,False);End;
   8:DoImage(ImageName);
   9:OpenWin(wStack);
   11:Begin ChatMode:=Not ChatMode;ChatY:=0;ChatLines[0]:='';End;
   12:Begin AnswerMode:=False;MacroSend(AnswerBack);SetStatus(T('Mode d'#39'origine','Originate mode'));End;
   13:Begin AnswerMode:=True;MacroSend(AutoAnswer);SetStatus(T('Mode r'#130'ponse','Answer mode'));End;
   14:Doorway:=Not Doorway;
   16:DoHangup;
   17:TermClearAll;
   18:LnCmd:=3;
   19:TogglePrnLog;
  End;
  4:Case Y of
   19:AutoIndent:=Not AutoIndent;
   20:BackupSrc:=Not BackupSrc;
   Else Begin OpenWin(wEdit);TextCmd(Ed,wEdit,Y);End;
  End;
  5:Begin
   OpenWin(wView);
   Case Y of
    0:TextCmd(Vw,wView,0);1:TextCmd(Vw,wView,1);2:TextCmd(Vw,wView,3);3:TextCmd(Vw,wView,5);
    4:TextCmd(Vw,wView,6);6:TextCmd(Vw,wView,8);7:TextCmd(Vw,wView,10);9:TextCmd(Vw,wView,12);
    10:TextCmd(Vw,wView,13);11:TextCmd(Vw,wView,15);12:TextCmd(Vw,wView,16);
   End;
  End;
  6:Begin
   OpenWin(wBack);
   Case Y of
    0..5:TextCmd(Bk,wBack,Y);
    7:TextCmd(Bk,wBack,12);8:TextCmd(Bk,wBack,13);9:TextCmd(Bk,wBack,15);10:TextCmd(Bk,wBack,16);
    12:ScrollLock:=Not ScrollLock;
    13:Capture:=Not Capture;
    14:TxtClear(Bk);
   End;
  End;
  7:DoMacroMenu(Y);
  8:DoOption(Y);
 End;
End;

{ ---- touches ---- }
Procedure AltKey(C:Char);
Var
 W:LongInt;
Begin
 W:=ActiveWin;
 Case C of
  'D','T','E','V','B','M':Begin
   Case C of
    'D':I:=wDial;'T':I:=wTerm;'E':I:=wEdit;'V':I:=wView;'B':I:=wBack;Else I:=wMacro;
   End;
   { ces lettres sont aussi des commandes dans les fenetres de texte }
   If(W=I)Then DoMenu(RunMenu(MenuOfWin(I)))Else OpenWin(I);
  End;
  'W':DoMenu(RunMenu(1));
  'O':DoMenu(RunMenu(8));
  'R':OpenWin(wDos);
  'J':JumpToDos('');
  'F':FileDirectory;
  'K':ClipWindow;
  'X':ConfirmExit;
  'Z':ToggleZoom;
  'H':DoHangup;
  'L':ToggleLog;
  'S':AskScript;
  'Y':OpenWin(wStack);
  'I':DoImage(ImageName);
  'P':If W in[wEdit]Then WinTextCmd(W,4)Else Begin ClipLoad;PasteStart(Clip,False,False);End;
  'Q':If W in[wEdit,wView,wBack,wClip]Then WinTextCmd(W,5)Else Begin ClipLoad;PasteStart(Clip,True,False);End;
  'N':If W=wBack Then TxtClear(Bk)Else If W in[wEdit,wView]Then WinTextCmd(W,8)Else LearnStart;
  'C':If W in[wEdit,wView,wBack,wClip]Then WinTextCmd(W,1)Else DoMenu(311);
  'U':If W in[wEdit,wBack]Then WinTextCmd(W,2);
  'G':If W in[wEdit,wView,wBack,wClip]Then WinTextCmd(W,3)Else DoMenu(312);
  'A':If W in[wEdit,wView,wBack,wClip]Then WinTextCmd(W,6)Else DoMenu(313);
 End;
End;

Procedure DialKey;Begin
 If Dialing and(EvCh<>0)Then Begin
  Case EvCh of
   32:Begin MacroSend(CancelStr);DialNextEntry(True);End;
   13:Begin DialStop;DialMsg(T('Arr'#136't (appel vocal)','Stopped (voice call)'));End;
   27:Begin MacroSend(CancelStr);DialStop;DialMsg(T('Annul'#130,'Cancelled'));End;
   43:DialLimit:=DialLimit+10;
   45:If DialLimit>10 Then DialLimit:=DialLimit-10;
  End;
  Exit;
 End;
 If EvCh=0 Then Case EvSc of
  kUp:Dec(FonSel);
  kDown:Inc(FonSel);
  kPgUp:FonSel:=FonSel-10;
  kPgDn:FonSel:=FonSel+10;
  kHome,kCtPgUp:FonSel:=1;
  kEnd,kCtPgDn:FonSel:=NFon;
  kLeft,kRight:FonCol:=1-FonCol;
  kIns:If(FonSel>=1)and(FonSel<=NFon)Then DialStart(FonSel,False);
  kDel:FonRemove;
  kF2:DoMenu(200);kF3:DoMenu(201);kF4:DoMenu(202);kF5:DoMenu(203);kF6:DoMenu(204);
  kF7:DoMenu(205);kF8:DoMenu(206);kF9:DoMenu(207);kF10:DoMenu(208);
 End
  Else
 Case EvCh of
  32:If(FonSel>=1)and(FonSel<=NFon)Then Begin Fon[FonSel].Sel:=Not Fon[FonSel].Sel;Inc(FonSel);End;
  13:If(FonSel>=1)and(FonSel<=NFon)Then DialStart(FonSel,True);
  27:CloseWin(wDial);
  Else Begin
   { recherche rapide par la premiere lettre du nom }
   For I:=NFon downto 1 do If(Fon[I].Name<>'')and(UpC(Fon[I].Name[1])=UpC(Chr(EvCh)))and(I>FonSel)Then EvSc:=I;
   If(EvSc>FonSel)and(EvSc<=NFon)Then FonSel:=EvSc
    Else
   For I:=NFon downto 1 do If(Fon[I].Name<>'')and(UpC(Fon[I].Name[1])=UpC(Chr(EvCh)))Then FonSel:=I;
  End;
 End;
 If FonSel>NFon Then FonSel:=NFon;
 If FonSel<1 Then FonSel:=1;
End;

Function TextWinH(W:LongInt):LongInt;
Var
 X1,Y1,X2,Y2:LongInt;
Begin
 WinRect(W,X1,Y1,X2,Y2);
 TextWinH:=Y2-Y1-1;
End;

Procedure TextKey(W:LongInt;Var T_:TText;ReadOnly:Boolean);Begin
 If EvCh=0 Then Case EvSc of
  kF2:Begin If W=wEdit Then TextCmd(T_,W,9);Exit;End;
  kF3:Begin If W in[wEdit,wView]Then TextCmd(T_,W,10);Exit;End;
  kF4:Begin TextCmd(T_,W,12);Exit;End;
  kF5:Begin TextCmd(T_,W,13);Exit;End;
  kF6:Begin TextCmd(T_,W,14);Exit;End;
  kF7:Begin TextCmd(T_,W,15);Exit;End;
  kF8:Begin TextCmd(T_,W,16);Exit;End;
  kF9:Begin TextCmd(T_,W,17);Exit;End;
  kF10:Begin TextCmd(T_,W,0);Exit;End;
  kIns:If W=wBack Then Begin Capture:=Not Capture;Exit;End;
 End;
 If EvCh=27 Then Begin
  If T_.MarkOn Then T_.MarkOn:=False Else CloseWin(W);
  Exit;
 End;
 If TxtMove(T_,TextWinH(W),ReadOnly)Then Exit;
 If Not ReadOnly Then Begin
  If TxtEditKey(T_)Then Exit;
 End
  Else
 If(W=wView)and(EvCh>=32)Then Begin
  { visionneuse : les lettres vont au terminal }
  TermSendChar(EvCh);
 End;
End;

Procedure DosKey;Begin
 If EvCh=0 Then Case EvSc of
  kLeft:If DosPos>0 Then Dec(DosPos);
  kRight:If DosPos<Length(DosLine)Then Inc(DosPos);
  kHome:DosPos:=0;
  kEnd:DosPos:=Length(DosLine);
  kDel:Delete(DosLine,DosPos+1,1);
  kUp:If DosHistI>0 Then Begin Dec(DosHistI);DosLine:=DosHist[DosHistI];DosPos:=Length(DosLine);End;
  kDown:If DosHistI<DosNHist-1 Then Begin Inc(DosHistI);DosLine:=DosHist[DosHistI];DosPos:=Length(DosLine);End
        Else Begin DosHistI:=DosNHist;DosLine:='';DosPos:=0;End;
  kPgUp:Begin
   If DosT.Top=0 Then DosT.Top:=MaxL(1,DosT.N-TextWinH(wDos)+1);
   DosT.Top:=MaxL(1,DosT.Top-TextWinH(wDos)+2);
  End;
  kPgDn:Begin
   If DosT.Top>0 Then DosT.Top:=DosT.Top+TextWinH(wDos)-2;
   If DosT.Top>=DosT.N-TextWinH(wDos)+1 Then DosT.Top:=0;
  End;
 End
  Else
 Case EvCh of
  13:Begin DosT.Top:=0;DosRun(DosLine);DosLine:='';DosPos:=0;End;
  8:If DosPos>0 Then Begin Delete(DosLine,DosPos,1);Dec(DosPos);End;
  27:If DosLine<>''Then Begin DosLine:='';DosPos:=0;End Else CloseWin(wDos);
  32..255:If Length(DosLine)<200 Then Begin Insert(Chr(EvCh),DosLine,DosPos+1);Inc(DosPos);End;
 End;
End;

Procedure AbortXfer;Begin
 If Not XfActive Then Exit;
 If TestMode or YesNo(T('Abandonner le transfert ?','Abort the transfer?'),'')Then XfAbort:=True;
End;

Procedure HandleKey;
Var
 W:LongInt;
 C:Char;
 S:String;
Begin
 W:=ActiveWin;
 If SaverOn Then Begin SaverOn:=False;Exit;End;
 { INPUT du script : le clavier du terminal va au script }
 If ScWantKbd and(W=wTerm)and(EvCh<>0)Then Begin
  If((ScKbdHead+1)and 255)<>ScKbdTail Then Begin
   ScKbd[ScKbdHead]:=EvCh;ScKbdHead:=(ScKbdHead+1)and 255;
  End;
  Exit;
 End;
 If MoveMode<>0 Then Begin
  If(W>0)and(W<>wTerm)Then Case EvSc of
   kLeft:If MoveMode=1 Then Begin If WX1[W]>0 Then Begin Dec(WX1[W]);Dec(WX2[W]);End;End Else If WX2[W]>WX1[W]+10 Then Dec(WX2[W]);
   kRight:If MoveMode=1 Then Begin If WX2[W]<ScrW-1 Then Begin Inc(WX1[W]);Inc(WX2[W]);End;End Else If WX2[W]<ScrW-1 Then Inc(WX2[W]);
   kUp:If MoveMode=1 Then Begin If WY1[W]>WorkY1 Then Begin Dec(WY1[W]);Dec(WY2[W]);End;End Else If WY2[W]>WY1[W]+4 Then Dec(WY2[W]);
   kDown:If MoveMode=1 Then Begin If WY2[W]<WorkY2 Then Begin Inc(WY1[W]);Inc(WY2[W]);End;End Else If WY2[W]<WorkY2 Then Inc(WY2[W]);
  End;
  If(EvCh=13)or(EvCh=27)Then MoveMode:=0;
  Exit;
 End;
 If(EvCh=0)and(EvSc=kAltAlone)Then Begin DoMenu(RunMenu(MenuOfWin(W)));Exit;End;
 If(EvCh=0)and KAlt Then Begin
  C:=AltLetter;
  If C<>#0 Then Begin AltKey(C);Exit;End;
 End;
 If EvCh=0 Then Case EvSc of
  kF1:Begin ShowHelp;Exit;End;
  kAltMinus:Begin ToggleBars;Exit;End;
  kAltEqual:Begin Doorway:=Not Doorway;Exit;End;
  kCtUp:If W=wTerm Then Begin OpenWin(wBack);Bk.CL:=Bk.N-1;Exit;End;
  kCenter:If(W=wTerm)and Not Doorway Then Begin OpenWin(wBack);Bk.CL:=Bk.N-1;Exit;End;
 End;
 If XfActive and(EvCh=27)and(W in[wXfer,wTerm])Then Begin AbortXfer;Exit;End;
 Case W of
  wTerm:Begin
   If Doorway Then Begin TermKey;Exit;End;
   If EvCh=0 Then Case EvSc of
    kPgUp:Begin SendFile;Exit;End;
    kPgDn:Begin RecvFile;Exit;End;
    kCtHome:Begin TermClearAll;Exit;End;
    kCtEnd:Begin LnCmd:=3;Exit;End;
    kCtPrtSc:Begin TogglePrnLog;Exit;End;
   End;
   S:=KeyMacro;
   If S<>''Then Begin MacroSend(S);Exit;End;
   TermKey;
  End;
  wDial:DialKey;
  wEdit:TextKey(W,Ed,False);
  wView:TextKey(W,Vw,True);
  wBack:TextKey(W,Bk,True);
  wClip:TextKey(W,Clip,True);
  wHelp:If EvCh=27 Then CloseWin(W)Else TxtMove(HelpT,TextWinH(W),True);
  wDos:DosKey;
  wXfer:If EvCh=27 Then CloseWin(W);
  wStack:Begin
   If EvCh=0 Then Case EvSc of
    kUp:Dec(StackSel);
    kDown:Inc(StackSel);
    kDel:If StackN>0 Then Begin
     For I:=StackSel to StackN-2 do StackLines[I]:=StackLines[I+1];
     Dec(StackN);
    End;
   End
    Else
   If EvCh=13 Then Begin
    If(StackSel>=0)and(StackSel<StackN)Then Begin
     S:=StackLines[StackSel];
     CloseWin(wStack);
     TermSendStr(S);TermSendChar(13);
    End;
   End
    Else
   If EvCh=27 Then CloseWin(W);
  End;
  wMacro:Begin
   If EvCh=0 Then Case EvSc of
    kUp:Dec(MacSel);
    kDown:Inc(MacSel);
    kPgUp:Begin MacGroup:=(MacGroup+7)mod 8;MacSel:=1;End;
    kPgDn:Begin MacGroup:=(MacGroup+1)mod 8;MacSel:=1;End;
    kHome:MacSel:=1;
    kEnd:MacSel:=MacGroupSize(MacGroup);
    kDel:MacSetValue(MacGroup,MacSel,'');
   End
    Else
   If EvCh=13 Then MacroEdit Else
   If EvCh=27 Then CloseWin(W);
  End;
 End;
End;

{ ---- souris ---- }
Function WinAt(X,Y:LongInt):LongInt;
Var
 J,X1,Y1,X2,Y2:LongInt;
Begin
 WinAt:=0;
 For J:=NZ downto 1 do Begin
  If ZOrd[J]=wTerm Then Begin
   If(Y>=WorkY1)and(Y<=WorkY2)Then Begin WinAt:=wTerm;Exit;End;
  End
   Else
  Begin
   WinRect(ZOrd[J],X1,Y1,X2,Y2);
   If(X>=X1)and(X<=X2)and(Y>=Y1)and(Y<=Y2)Then Begin WinAt:=ZOrd[J];Exit;End;
  End;
 End;
End;

Procedure HandleMouse;
Var
 W,X1,Y1,X2,Y2,DX,DY:LongInt;
Begin
 If SaverOn Then Begin SaverOn:=False;Exit;End;
 If EvMk=7 Then Exit;
 If(EvMk=1)or(EvMk=6)Then Begin
  If(EvMy=0)and MenuBarOn Then Begin
   W:=MenuAtX(EvMx);
   If W=0 Then ShowHelp Else If W>0 Then DoMenu(RunMenu(W));
   Exit;
  End;
  If(EvMy=ScrH-1)and StatusOn Then Begin
   If EvMx<6 Then ShowHelp;
   Exit;
  End;
  W:=WinAt(EvMx,EvMy);
  If W=0 Then Exit;
  If W<>ActiveWin Then OpenWin(W);
  DragWin:=0;
  If W=wTerm Then Exit;
  WinRect(W,X1,Y1,X2,Y2);
  If EvMy=Y1 Then Begin
   If(EvMx>=X1+1)and(EvMx<=X1+3)Then Begin CloseWin(W);Exit;End;
   If(EvMx>=X2-3)and(EvMx<=X2-1)Then Begin WZoom[W]:=Not WZoom[W];Exit;End;
   If EvMk=6 Then Begin WZoom[W]:=Not WZoom[W];Exit;End;
   If Not WZoom[W]Then Begin DragWin:=W;DragMode:=1;DragX:=EvMx;DragY:=EvMy;End;
   Exit;
  End;
  If(EvMy=Y2)and(EvMx=X2)and Not WZoom[W]Then Begin DragWin:=W;DragMode:=2;DragX:=EvMx;DragY:=EvMy;Exit;End;
  { clic dans le texte }
  Case W of
   wEdit:Begin Ed.CL:=Ed.Top+EvMy-Y1-1;Ed.CC:=Ed.Left+EvMx-X1-1;If Ed.CL>=Ed.N Then Ed.CL:=Ed.N-1;End;
   wView:Begin Vw.CL:=Vw.Top+EvMy-Y1-1;Vw.CC:=Vw.Left+EvMx-X1-1;If Vw.CL>=Vw.N Then Vw.CL:=Vw.N-1;End;
   wBack:Begin Bk.CL:=Bk.Top+EvMy-Y1-1;Bk.CC:=Bk.Left+EvMx-X1-1;If Bk.CL>=Bk.N Then Bk.CL:=MaxL(0,Bk.N-1);End;
   wDial:If(EvMy>=Y1+2)Then Begin
    FonSel:=FonTop+EvMy-Y1-2;
    If FonSel>NFon Then FonSel:=NFon;
    If(EvMk=6)and(FonSel>=1)Then DialStart(FonSel,False);
   End;
   wMacro:If EvMy>=Y1+2 Then Begin MacSel:=EvMy-Y1-1;If EvMk=6 Then MacroEdit;End;
   wStack:If EvMy>=Y1+1 Then StackSel:=EvMy-Y1-1;
  End;
  Exit;
 End;
 If(EvMk=2)and(DragWin>0)Then Begin
  W:=DragWin;
  DX:=EvMx-DragX;DY:=EvMy-DragY;
  If DragMode=1 Then Begin
   If(WX1[W]+DX>=0)and(WX2[W]+DX<=ScrW-1)Then Begin WX1[W]:=WX1[W]+DX;WX2[W]:=WX2[W]+DX;End;
   If(WY1[W]+DY>=WorkY1)and(WY2[W]+DY<=WorkY2)Then Begin WY1[W]:=WY1[W]+DY;WY2[W]:=WY2[W]+DY;End;
  End
   Else
  Begin
   If(WX2[W]+DX>WX1[W]+10)and(WX2[W]+DX<=ScrW-1)Then WX2[W]:=WX2[W]+DX;
   If(WY2[W]+DY>WY1[W]+3)and(WY2[W]+DY<=WorkY2)Then WY2[W]:=WY2[W]+DY;
  End;
  DragX:=EvMx;DragY:=EvMy;
  Exit;
 End;
 If EvMk=3 Then DragWin:=0;
 If EvMk in[4,5]Then Begin
  W:=ActiveWin;
  If EvMk=4 Then DY:=-3 Else DY:=3;
  Case W of
   wEdit:Ed.CL:=MaxL(0,Ed.CL+DY);
   wView:Vw.CL:=MaxL(0,Vw.CL+DY);
   wBack,wTerm:Begin If W=wTerm Then Begin OpenWin(wBack);Bk.CL:=Bk.N-1;End;Bk.CL:=MaxL(0,Bk.CL+DY);End;
   wHelp:HelpT.CL:=MaxL(0,HelpT.CL+DY);
   wDial:FonSel:=MaxL(1,MinL(NFon,FonSel+DY));
  End;
 End;
End;

{ ---- demandes du script ---- }
Procedure ScSetOpt(O,V:String);
Var
 K,J:LongInt;
Begin
 O:=StrUp(O);
 If O='DIALLIST' Then Begin
  For J:=1 to NFon do Fon[J].Sel:=False;
  V:=V+' ';
  While TrimSp(V)<>''do Begin
   V:=TrimSp(V)+' ';
   J:=SVal(Copy(V,1,Pos(' ',V)-1),0);
   Delete(V,1,Pos(' ',V));
   If(J>=1)and(J<=NFon)Then Fon[J].Sel:=True;
  End;
  Exit;
 End;
 If O='TERMINAL' Then O:='TERMINALTYPE';
 K:=CfgFind(O);
 If K>0 Then Begin
  CfgSet(K,V);
  If(O='BAUD')or(O='PARITY')or(O='DATABITS')or(O='STOPBITS')or(O='PORT')Then If LnKind=1 Then LnRequest(1);
 End;
End;

Function ScQueryOpt(O:String):String;
Var
 K,J:LongInt;
 S:String;
Begin
 O:=StrUp(O);
 S:='';
 If O='BOARD' Then S:=CurName Else
 If O='PASSWORD' Then S:=CurPass Else
 If O='MEMO' Then S:=CurMemo Else
 If O='DIALLIST' Then Begin
  For J:=1 to NFon do If Fon[J].Sel and(Length(S)<240)Then S:=S+IStr(J)+' ';
  S:=TrimSp(S);
 End
  Else
 If O='TERMINAL' Then S:=IStr(TermType)Else
 If O='PARITY' Then Begin
  Case UpC(Parity[1])of 'O':S:='1';'E':S:='2';'S':S:='3';'M':S:='4';Else S:='0';End;
 End
  Else
 Begin
  K:=CfgFind(O);
  If K>0 Then Begin
   S:=CfgGet(K);
   If CfgKind[K]=cfBool Then Begin If S='On' Then S:='1' Else S:='0';End;
   If CfgKind[K]=cfEnum Then Begin
    If CfgKey[K]='Language' Then S:=IStr(Language)Else S:=IStr(PLong(CfgPtr[K])^);
   End;
  End;
 End;
 ScQueryOpt:=S;
End;

Procedure HandleScReq;
Var
 S,S2:String;
 J:LongInt;
 Ok:Boolean;
 F:File;
Begin
 If ScReq=0 Then Exit;
 S:=ScReqS;S2:=ScReqS2;
 Case ScReq of
  1:Begin
   If TrimSp(S)<>''Then ScSetOpt('DIALLIST',S);
   J:=0;
   For I:=NFon downto 1 do If Fon[I].Sel Then J:=I;
   If J>0 Then DialStart(J,True);
  End;
  2:HangUp;
  3:Begin If Pos('\',S)=0 Then S:=AddSlash(DirLog)+S;LogOpen(S);End;
  4:LogClose;
  7:DoImage(S);
  8:Begin If Pos('.',S)=0 Then S:=S+'.FON';If Pos('\',S)=0 Then S:=AddSlash(DirTM)+S;FonLoad(S);End;
  9,10,11:Begin
   Case ScReq of 9:J:=2;10:J:=0;Else J:=1;End;
   If Pos('.',S)=0 Then Case J of 0:S:=S+'.MAC';1:S:=S+'.PAD';Else S:=S+'.KEY';End;
   If Pos('\',S)=0 Then S:=AddSlash(DirTM)+S;
   MacFileLoad(S,J);
  End;
  12:JumpToDos(S);
  13:If S<>''Then StartTransfer(False,S[1],S2,False);
  14:If S<>''Then StartTransfer(True,S[1],S2,False);
  15:ScSetOpt(S,S2);
  16:ScReqResult:=ScQueryOpt(S);
  17:MacroSend('^-'+S);
  19:Begin ExitCode:=ScReqArg;Terminated:=True;End;
  20:UsageLine(S);
  21:If ScReqArg=1 Then ComPutS(S)Else MacroSend(S);
  23:AlarmMsg:=S;
  25:DosEach(S,2,'');
  26:Begin Assign(F,S);Rename(F,S2);IOResult;End;
  27:ChangeDir(S,Ok);
  28:If(ScReqArg>=1)and(ScReqArg<=MaxFon)Then Begin
   While NFon<ScReqArg do Begin Inc(NFon);FonDefault(Fon[NFon]);End;
   Fon[ScReqArg].Name:=S;Fon[ScReqArg].Phone:=S2;
   FonSaveAuto;
  End;
 End;
 ScReq:=0;
End;

{ sorties du script vers le terminal }
Procedure ScOutPump;
Var
 C,A,B,N:LongInt;
Begin
 N:=0;
 While(ScOutHead<>ScOutTail)and(N<2000)do Begin
  C:=ScOut[ScOutTail];
  If C=0 Then Begin
   If((ScOutHead-ScOutTail)and(ScSize-1))<4 Then Exit;
   ScOutTail:=(ScOutTail+1)and(ScSize-1);
   C:=ScOut[ScOutTail];ScOutTail:=(ScOutTail+1)and(ScSize-1);
   A:=ScOut[ScOutTail];ScOutTail:=(ScOutTail+1)and(ScSize-1);
   B:=ScOut[ScOutTail];ScOutTail:=(ScOutTail+1)and(ScSize-1);
   Case Chr(C)of
    'A':TermGoto(B,A);
    'C':TermClearAll;
   End;
  End
   Else
  Begin
   ScOutTail:=(ScOutTail+1)and(ScSize-1);
   TermProcess(C);
  End;
  Inc(N);
 End;
End;

{ WHEN et WHENIDLE : surveilles par l'interface pendant le script }
Var
 WhenWin:String;
 WhenSeenHead:LongInt;
 IdleSentT:LongInt;

Procedure WhenPump;
Var
 C,J:LongInt;
Begin
 If Not ScRunning Then Begin WhenSeenHead:=ScRxHead;Exit;End;
 While WhenSeenHead<>ScRxHead do Begin
  C:=ScRx[WhenSeenHead];
  WhenSeenHead:=(WhenSeenHead+1)and(ScSize-1);
  If Length(WhenWin)>=120 Then Delete(WhenWin,1,40);
  WhenWin:=WhenWin+Chr(C);
  For J:=1 to 10 do If(WhenS[J]<>'')and(Length(WhenWin)>=Length(WhenS[J]))and
   (StrUp(Copy(WhenWin,Length(WhenWin)-Length(WhenS[J])+1,255))=StrUp(WhenS[J]))Then Begin
    MacroSend(WhenR[J]);
    WhenWin:='';
   End;
 End;
 If(WhenIdleT>0)and(KTicks-LnIdleT>WhenIdleT*1000)and(KTicks-IdleSentT>WhenIdleT*1000)Then Begin
  MacroSend(WhenIdleS);
  IdleSentT:=KTicks;
 End;
End;

Var
 LastXfState:LongInt;

Procedure XferEndPump;Begin
 If XfActive or(XfEndT=0)Then Exit;
 If LastXfState<>XfEndT Then Begin
  LastXfState:=XfEndT;
  If Not TestMode Then Begin
   If XfState=2 Then Begin DosBeep(880,80);DosBeep(1320,120);End Else DosBeep(220,300);
  End;
  If XfState=2 Then SetStatus(T('Transfert r'#130'ussi','Transfer successful'))
               Else SetStatus(T('Transfert abandonn'#130' : ','Transfer aborted: ')+XfMsg);
 End;
 If WOpen[wXfer]and(KTicks-XfEndT>MaxL(1,MsgPause)*1000)Then Begin
  CloseWin(wXfer);
  XfEndT:=0;
 End;
End;

Procedure BgPump;Begin
 If InBg Then Exit;
 InBg:=True;
 If(LnKind=1)and LnDCDOld and Not LnDCD and Online Then Begin
  SetOnline(False);
  UsageLine(T('Porteuse perdue','Carrier lost'));
 End;
 If LnKind=2 Then Begin If Online And Not LnDCD Then SetOnline(False);End;
 If(LnKind=0)and Online and(LnHost<>'')and(Connection=0)Then SetOnline(False);
 LnDCDOld:=LnDCD;
 TermPump;
 ScOutPump;
 WhenPump;
 MacPump;
 PastePump;
 PrintPump;
 DialPump;
 DosPump;
 HandleScReq;
 XferEndPump;
 If(SaverMin>0)and Not SaverOn and(KTicks-SaverT>SaverMin*60000)Then SaverOn:=True;
 If(ModalDepth=0)Then RedrawAll;
 InBg:=False;
End;

{ ==================================================================== }
{ Essais automatiques (/TEST), resultats sur COM1                      }
{ ==================================================================== }

Procedure TestRes(Name:String;Ok:Boolean;Info:String);Begin
 If Ok Then Begin Inc(TestOk);LogCom('TEST '+Name+' : OK '+Info);End
  Else Begin Inc(TestFail);LogCom('TEST '+Name+' : ECHEC '+Info);End;
End;

Procedure TestCheck(Id:LongInt);Begin
 LogCom('TEST controle '+IStr(Id));
End;

Function CellCh(X,Y:LongInt):Char;Begin
 CellCh:=Chr(TCell[Y*TermW+X]and 255);
End;

Function CellAt(X,Y:LongInt):LongInt;Begin
 CellAt:=TCell[Y*TermW+X]shr 8;
End;

Procedure RunScriptText(S:String);
Var
 T0:LongInt;
Begin
 ScN:=0;
 While S<>''do Begin
  If Pos('|',S)=0 Then S:=S+'|';
  ScLn[ScN]:=Copy(S,1,Pos('|',S)-1);Inc(ScN);
  Delete(S,1,Pos('|',S));
 End;
 NVar:=0;NFrame:=0;ScIndexProcs;
 ScStop:=False;ScSuccess:=0;ScFound:=0;ScWait:=2;ScFileH:=-1;ScWin:='';
 ScEchoLocal:=True;ScEchoRemote:=False;
 ScRunning:=True;
 DosCreateThread(LongInt(@ScTid),LongInt(@ScThread),0,0,1048576);
 T0:=KTicks;
 While ScRunning and(KTicks-T0<10000)do Begin
  BgPump;
  DosSleep(10);
 End;
End;

Function VarI(N:String):LongInt;
Var
 K:LongInt;
Begin
 K:=VarFind(N);
 If K<0 Then VarI:=-999999 Else VarI:=VInt[K];
End;

Function VarS(N:String):String;
Var
 K:LongInt;
Begin
 K:=VarFind(N);
 If K<0 Then VarS:='?' Else VarS:=VS[K];
End;

Procedure RunTests;
Var
 S:String;
 K,T0,Code,N1,N2:LongInt;
 Ok:Boolean;
 F:TFon;
Begin
 LogCom('TEST Zero TeleMate '+Version+' : debut');
 { 1. CRC }
 K:=0;
 S:='123456789';
 For I:=1 to 9 do K:=Crc16Upd(K,Ord(S[I]));
 TestRes('CRC-16 XMODEM',K=$31C3,IStr(K));
 K:=-1;
 For I:=1 to 9 do K:=Crc32Upd(K,Ord(S[I]));
 K:=Not K;
 TestRes('CRC-32 ZMODEM',K=LongInt($CBF43926),IStr(K));
 { 2. emulation ANSI }
 TermType:=tmANSI;TermReset;TermClear;
 TermOut(#27'[2J'#27'[5;10H'#27'[1;31mABC'#27'[0m');
 TestRes('ANSI position et couleur',(CellCh(9,4)='A')and(CellCh(11,4)='C')and(CellAt(9,4)=$0C),IStr(CellAt(9,4)));
 TermOut(#27'[s'#27'[1;1HX'#27'[uY');
 TestRes('ANSI sauver/restaurer',(CellCh(0,0)='X')and(CellCh(12,4)='Y'),'');
 TermOut(#27'[1;1H'#27'[K');
 TestRes('ANSI effacer la ligne',CellCh(0,0)=' ','');
 { 3. VT102 : zone de defilement, graphiques }
 TermType:=tmVT102;TermReset;TermClear;
 TermOut(#27'(0lqk'#27'(B');
 TestRes('VT102 graphiques',(CellCh(0,0)=#218)and(CellCh(1,0)=#196)and(CellCh(2,0)=#191),'');
 TermOut(#27'[2;3r'#27'[2;1HL2'#13#10'L3'#13#10'L4');
 TestRes('VT102 zone de defilement',(CellCh(0,1)='L')and(CellCh(1,1)='3')and(CellCh(1,2)='4'),'');
 { 4. VT52 }
 TermType:=tmVT52;TermReset;TermClear;
 TermOut(#27'Y'#40#42'Z');
 TestRes('VT52 ESC Y',CellCh(10,8)='Z','');
 { 5. AVATAR }
 TermType:=tmAVATAR;TermReset;TermClear;
 TermOut(#22#8#3#5'Q'#25'*'#4);
 TestRes('AVATAR aller a et repeter',(CellCh(4,2)='Q')and(CellCh(5,2)='*')and(CellCh(8,2)='*')and(CellCh(9,2)<>'*'),'');
 TermOut(#22#1#$1E'R');
 TestRes('AVATAR attribut',CellAt(9,2)=$1E,IStr(CellAt(9,2)));
 TermType:=tmANSI;TermReset;TermClear;
 { 6. macros }
 MacQ:='';
 MacroSend('ATZ^M~AT^[');
 TestRes('Macro ^M ~ ^[',MacQ='ATZ'#13#255'~AT'#27,'');
 MacQ:='';
 { 7. script : expressions, controle, procedures par reference }
 RunScriptText('INTEGER i,f|STRING s|f=1|i=1|WHILE i<=5|f=f*i|i=i+1|ENDWHILE|s="abc"|CONCAT s,"xyz"|STRINS s,"-",4|'+
               'SUBSTR s,2,3,t|IF f=120 AND t="bc-"|ok=1|ELSE|ok=0|ENDIF|PROCEDURE dbl INTEGER v|v=v*2|ENDPROC|n=21|dbl n|'+
               'SWITCH n|CASE 41: k=1|CASE 42: k=2|OTHERWISE: k=3|ENDSWITCH');
 TestRes('Script WHILE et calcul',VarI('F')=120,IStr(VarI('F')));
 TestRes('Script chaines',VarS('S')='abc-xyz',VarS('S'));
 TestRes('Script IF AND',VarI('OK')=1,'');
 TestRes('Script procedure par reference',VarI('K')=2,IStr(VarI('K')));
 RunScriptText('n=5|REPEAT|n=n-1|UNTIL n<1|r=9');
 TestRes('Script REPEAT/UNTIL',(VarI('N')=0)and(VarI('R')=9),IStr(VarI('N'))+' '+IStr(VarI('R')));
 RunScriptText('n=42|SWITCH n|CASE 41: k=1|CASE 42: k=2|OTHERWISE: k=3|ENDSWITCH|r=7');
 TestRes('Script SWITCH/CASE',(VarI('K')=2)and(VarI('R')=7),IStr(VarI('K'))+' '+IStr(VarI('R')));
 RunScriptText('CLEAR TEXT|INPUTCH c|w=SUCCESS|CLEAR KEY|z=5');
 TestRes('Script CLEAR TEXT, INPUTCH sans attente',(VarI('Z')=5)and(VarI('W')=0),IStr(VarI('Z'))+' '+IStr(VarI('W')));
 RunScriptText('s="abcxyz"|STRPOS s,"xy",p');
 TestRes('Script STRPOS',VarI('P')=4,IStr(VarI('P')));
 RunScriptText('d="01-15-91"|e="12-31-90"|IF d>e|r=1|ENDIF|WAITFOR "bonjour",1|fnd=FOUND');
 TestRes('Script dates et WAITFOR (delai)',(VarI('R')=1)and(VarI('FND')=0),'');
 { 8. repertoire de numerotation }
 FonDefault(F);F.Name:='BBS Essai';F.Phone:='TELNET:127.0.0.1:23';F.Total:=3;
 NFon:=1;Fon[1]:=F;
 S:=WritableName('TMTEST.FON');
 Ok:=FonSave(S);
 NFon:=0;
 Ok:=Ok and FonLoad(S);
 TestRes('Repertoire TM.FON',Ok and(NFon=1)and(Fon[1].Phone='TELNET:127.0.0.1:23')and(Fon[1].Total=3),IStr(NFon));
 Erase_File(S);
 { 9. options }
 S:=WritableName('TMTEST.CFG');
 Baud:=9600;Ok:=CfgSave(S);Baud:=300;CfgLoad(S);
 TestRes('Options TM.CFG',Ok and(Baud=9600),IStr(Baud));
 Erase_File(S);
 { 10. fenetre de commandes : DIR interne et commande externe }
 TxtClear(DosT);
 DosRun('DIR C:\*.EXE');
 Ok:=False;
 For K:=0 to DosT.N-1 do If Pos('TM.EXE',TxtGet(DosT,K))>0 Then Ok:=True;
 TestRes('Commande DIR interne',Ok,IStr(DosT.N)+' lignes');
 { DIR d'un sous-repertoire : '.' puis '..', chacun une fois (le noyau rendait
   '..' sous le nom '.' pour un repertoire du CD, demande 216) }
 If DirExists('C:\TM')Then Begin
  TxtClear(DosT);
  DosRun('DIR C:\TM');
  N1:=0;N2:=0;
  For K:=0 to DosT.N-1 do Begin
   S:=TxtGet(DosT,K);
   If Copy(S,1,3)='.  'Then Inc(N1);
   If Copy(S,1,3)='.. 'Then Inc(N2);
  End;
  TestRes('DIR : . et ..',(N1=1)and(N2=1),IStr(N1)+' / '+IStr(N2));
 End;
 TxtClear(DosT);
 DosRun('VER');
 T0:=KTicks;
 While(DosChildPid<>0)and(KTicks-T0<20000)do Begin BgPump;DosSleep(20);End;
 Ok:=False;
 For K:=0 to DosT.N-1 do If DosT.N>1 Then Ok:=True;
 S:='';
 For K:=0 to MinL(DosT.N-1,4)do S:=S+TxtGet(DosT,K)+' / ';
 TestRes('Commande externe par CMD.EXE',Ok and(DosChildPid=0),Copy(S,1,150));
 { 11. archive : listage d'un ZIP fabrique }
 TestRes('Ligne : pilote de ligne actif',LnRunning,'COM'+IStr(ComPort)+' type '+IStr(LnKind));
 Code:=0;
 LogCom('TEST fin : '+IStr(TestOk)+' OK, '+IStr(TestFail)+' ECHEC');
 If Code=0 Then;
End;

{ ==================================================================== }
{ Demarrage                                                            }
{ ==================================================================== }

Procedure SetDefaults;
Var
 J:LongInt;
Begin
 ComPort:=2;Baud:=2400;DataBits:=8;StopBits:=1;Parity:='N';
 ModemInit:='ATZ^M~~AT E1 V1 X4 Q0 S0=0^M~';
 ModemHangup:='~~~+++~~~ATH0^M';
 AutoAnswer:='ATS0=1^M';
 AnswerBack:='ATS0=0^M';
 TermType:=tmANSI;Connection:=0;
 FlowRts:=False;FlowXon:=False;GuessInit:=True;AddLF:=False;AddCR:=False;AutoWrap:=True;
 ConfirmHang:=True;DestBS:=True;LocalEcho:=False;Strip8:=False;
 QuotePrefix:=' @> ';
 MenuBarOn:=True;StatusOn:=True;Hour24:=True;LogFilter:=True;LogHeading:=True;UsageLog:=True;
 Music:=True;Bell:=True;DateFmt:=1;BackLimit:=4000;EdMargin:=72;MsgPause:=3;SaverMin:=0;
 MouseOn:=True;SwapButtons:=False;
 For J:=1 to 4 do Begin DialPrefix[J]:='';DialSuffix[J]:='^M';ConnStr[J]:='';BusyStr[J]:='';End;
 DialPrefix[1]:='ATDT';DialPrefix[2]:='ATDP';DialPrefix[3]:='ATDT1';DialPrefix[4]:='ATDT9,';
 ConnStr[1]:='CONNECT';BusyStr[1]:='BUSY';
 CancelStr:='^M';
 DialTime:=45;RedialPause:=5;RedialAttempt:=10;AutoRedial:=True;AutoBaud:=False;
 DirTM:='C:\TM';
 GuessName:=True;CheckSpace:=True;ZRecover:=True;ZAutoDown:=True;ExpandBlank:=True;
 KmMark:=1;LinePace:=0;CharPace:=0;PaceChar:=0;
 DefProto:='Z';
 AutoIndent:=True;BackupSrc:=True;
 Capture:=True;
 LogH:=-1;PrnH:=-1;PrintSrc:=-1;PrintDst:=-1;ScFileH:=-1;DosChildH:=-1;
 InsMode:=True;
 MacroDefaults;
End;

Procedure SetDirs;Begin
 If Not DirExists(DirTM)Then DirTM:=DirOf(FExpand(ParamStr(0)));
 If(Length(DirTM)>3)and(DirTM[Length(DirTM)]='\')Then DirTM:=Copy(DirTM,1,Length(DirTM)-1);
 If DirUp=''Then DirUp:=DirTM;
 If DirScript=''Then DirScript:=DirTM;
 If DirEdit=''Then DirEdit:=DirTM;
 If DirView=''Then DirView:=DirTM;
 FindWDir;
 If DirDown=''Then DirDown:=WDir;
 If DirWrite=''Then DirWrite:=WDir;
 If DirImage=''Then DirImage:=WDir;
 If DirLog=''Then DirLog:=WDir;
End;

Procedure DefaultWindows;
Var
 H:LongInt;
Begin
 H:=ScrH;
 WX1[wDial]:=1;WY1[wDial]:=2;WX2[wDial]:=ScrW-2;WY2[wDial]:=H-4;
 WX1[wEdit]:=2;WY1[wEdit]:=3;WX2[wEdit]:=ScrW-3;WY2[wEdit]:=H-3;
 WX1[wView]:=3;WY1[wView]:=4;WX2[wView]:=ScrW-4;WY2[wView]:=H-3;
 WX1[wBack]:=0;WY1[wBack]:=2;WX2[wBack]:=ScrW-1;WY2[wBack]:=H-3;
 WX1[wMacro]:=6;WY1[wMacro]:=3;WX2[wMacro]:=ScrW-7;WY2[wMacro]:=H-5;
 WX1[wDos]:=1;WY1[wDos]:=4;WX2[wDos]:=ScrW-2;WY2[wDos]:=H-3;
 WX1[wXfer]:=6;WY1[wXfer]:=4;WX2[wXfer]:=ScrW-7;WY2[wXfer]:=16;
 WX1[wStack]:=18;WY1[wStack]:=5;WX2[wStack]:=ScrW-19;WY2[wStack]:=H-6;
 WX1[wHelp]:=0;WY1[wHelp]:=2;WX2[wHelp]:=ScrW-1;WY2[wHelp]:=H-3;
 WX1[wClip]:=5;WY1[wClip]:=5;WX2[wClip]:=ScrW-6;WY2[wClip]:=H-4;
End;

Procedure ShowUsage;Begin
 WriteLn('TM - Zero TeleMate ',Version,' : communication par modem et Telnet');
 WriteLn;
 WriteLn('Syntaxe : TM [/T] [/O] [/N] [/D] [/F] [/=NOM] [/COMn] [/LOG] [/ASCII128]');
 WriteLn('             [/E] [/TEST] [script]');
 WriteLn;
 WriteLn('  /T         ouvrir le terminal au d'#130'marrage');
 WriteLn('  /O         d'#130'j'#133' en ligne : pas d'#39'initialisation du modem');
 WriteLn('  /N         ne pas initialiser le modem');
 WriteLn('  /D         composer la liste d'#39'appel sauv'#130'e (entr'#130'es choisies)');
 WriteLn('  /F         plein '#130'cran : sans barre de menus ni ligne d'#39#130'tat');
 WriteLn('  /=NOM      charger le r'#130'pertoire NOM.FON');
 WriteLn('  /COMn      port s'#130'rie (COM1 '#133' COM4 ; COM2 par d'#130'faut)');
 WriteLn('  /LOG       r'#130'sultats des transferts aussi sur COM1');
 WriteLn('  /ASCII128  cadres en caract'#138'res ASCII');
 WriteLn('  /E         textes en anglais');
 WriteLn('  /TEST      essais automatiques (r'#130'sultats sur COM1)');
 WriteLn('  script     ex'#130'cuter NOM.SCR au d'#130'marrage');
 WriteLn;
 WriteLn('Fen'#136'tres : Alt+D dialogue, Alt+T terminal, Alt+E '#130'dition, Alt+V vue,');
 WriteLn('Alt+B arri'#138're, Alt+M macro, Alt+O options, Alt+R commandes (DIR... pendant');
 WriteLn('un transfert), F1 aide.');
 WriteLn('Protocoles : ZMODEM, YMODEM, YMODEM-G, XMODEM, XMODEM-1K, Telink, Modem7,');
 WriteLn('Kermit, ASCII.');
End;

Procedure ParseArgs;
Var
 J:LongInt;
 S:String;
Begin
 For J:=1 to ParamCount do Begin
  S:=StrUp(ParamStr(J));
  If(S='/?')or(S='-?')or(S='/H')Then Begin ShowUsage;Halt(0);End Else
  If S='/TEST' Then TestMode:=True Else
  If S='/ASCII128' Then ShowASCII128:=True Else
  If S='/T' Then StartTerm:=True Else
  If S='/O' Then Begin StartOnline:=True;NoInit:=True;End Else
  If S='/N' Then NoInit:=True Else
  If S='/D' Then StartDial:=True Else
  If S='/F' Then FullScreen:=True Else
  If S='/LOG' Then LogToCom1:=True Else
  If Copy(S,1,4)='/COM' Then ComPort:=MaxL(1,MinL(4,SVal(Copy(S,5,1),2)))Else
  If Copy(S,1,2)='/=' Then StartFon:=Copy(ParamStr(J),3,255)Else
  If S='/E' Then Language:=_English Else
  If(S<>'')and(S[1]<>'/')Then StartScript:=ParamStr(J);
 End;
End;

Procedure ScreenInit;
Var
 VM:Array[0..5]of Word;
Begin
 FillChar(VM,SizeOf(VM),0);
 VM[0]:=12;
 If VioGetMode(LongInt(@VM),0)=0 Then Begin
  ScrW:=VM[2];ScrH:=VM[3];
 End;
 If(ScrW<80)or(ScrW>MaxCols)Then ScrW:=80;
 If(ScrH<25)or(ScrH>MaxRows)Then ScrH:=25;
 If TestMode Then Begin ScrW:=80;ScrH:=25;End;
 FillChar(Shown,SizeOf(Shown),$FF);
 ShCurKind:=-1;
End;

Var
 J0:LongInt;
 PortCom:LongInt;

BEGIN
 Language:=_French;
 SetDefaults;
 PortCom:=0;
 { la langue et le port des parametres passent avant TM.CFG }
 ParseArgs;
 PortCom:=ComPort;
 RegAll;
 DirTM:='C:\TM';
 SetDirs;
 CfgLoad(CfgName);
 If PortCom<>2 Then ComPort:=PortCom;
 For J0:=1 to ParamCount do If Copy(StrUp(ParamStr(J0)),1,4)='/COM' Then ComPort:=PortCom;
 For J0:=1 to ParamCount do If StrUp(ParamStr(J0))='/E' Then Language:=_English;
 RegAll;
 SetDirs;
 CrcInit;
 ScreenInit;
 DefaultWindows;
 CfgLoadWin(CfgName);
 MySes:=KSesCtl(1,0,0);
 TxtInit(Ed);TxtInit(Vw);TxtInit(Bk);TxtInit(DosT);TxtInit(Clip);TxtInit(HelpT);TxtInit(PasteText);
 TxtAdd(Ed,'');TxtAdd(Vw,'');
 If FullScreen Then Begin MenuBarOn:=False;StatusOn:=False;End;
 WorkY1:=1;WorkY2:=ScrH-2;
 TermW:=ScrW;TermH:=ScrH-2;
 TermReset;TermClear;
 OfflineT:=KTicks;SaverT:=KTicks;LnIdleT:=KTicks;
 If StartFon<>''Then Begin
  If Pos('.',StartFon)=0 Then StartFon:=StartFon+'.FON';
  If Pos('\',StartFon)=0 Then StartFon:=AddSlash(DirTM)+StartFon;
  FonLoad(StartFon);
 End
  Else
 If Not FonLoad(WritableName('TM.FON'))Then FonLoad(AddSlash(DirTM)+'TM.FON');
 If FonName=''Then FonName:=AddSlash(DirTM)+'TM.FON';
 If NFon=0 Then FonAppend10;
 MacFileLoad(AddSlash(DirTM)+'TM.MAC',0);
 MacFileLoad(AddSlash(DirTM)+'TM.PAD',1);
 MacFileLoad(AddSlash(DirTM)+'TM.KEY',2);
 { pilote de ligne }
 LnCmd:=1;LnDoCmd;
 DosCreateThread(LongInt(@LnTid),LongInt(@LnThread),0,0,65536);
 J0:=KTicks;
 While Not LnRunning and(KTicks-J0<2000)do DosSleep(10);
 OpenWin(wTerm);
 If Not StartTerm Then OpenWin(wDial);
 TermOutLn('Zero TeleMate '+Version+T(' - communication par modem et Telnet',' - modem and Telnet communication'));
 If LnKind=1 Then TermOutLn('COM'+IStr(ComPort)+' '+IStr(Baud)+' '+Parity+IStr(DataBits)+IStr(StopBits))
  Else TermOutLn('COM'+IStr(ComPort)+T(' absent : connexion Telnet seulement (Alt+D, Telnet).',' not found: Telnet only (Alt+D, Telnet).'));
 If StartOnline Then SetOnline(True);
 If(LnKind=1)and Not NoInit and(Connection=0)and Not TestMode Then MacroSend(ModemInit);
 If TestMode Then Begin
  RunTests;
  LnCmd:=9;
  J0:=KTicks;
  While LnRunning and(KTicks-J0<2000)do DosSleep(10);
  Halt(0);
 End;
 If StartDial Then For J0:=1 to NFon do If Fon[J0].Sel Then Begin DialStart(J0,True);Break;End;
 If StartScript<>''Then ScriptStart(StartScript);
 WaitTick:=True;
 Repeat
  WaitEvent;
  If EvType=1 Then HandleKey Else
  If EvType=2 Then HandleMouse;
  If PendDos<>''Then Begin OpenWin(wDos);DosRun(PendDos);PendDos:='';End;
  If PendScript<>''Then Begin ScriptStart(PendScript);PendScript:='';End;
  If AlarmMsg<>''Then Begin
   If Not TestMode Then Begin DosBeep(1000,200);DosBeep(1500,200);End;
   S_Alarm:=AlarmMsg;AlarmMsg:='';
   ErrorBox(T('Alarme','Alarm'),S_Alarm);
  End;
 Until Terminated;
 { fin : fils arretes, journal ferme }
 If ScRunning Then ScStop:=True;
 If XfActive Then XfAbort:=True;
 J0:=KTicks;
 While(XfActive or ScRunning)and(KTicks-J0<3000)do DosSleep(20);
 LogClose;
 If(DosOutName<>'')and(DosChildPid=0)Then Erase_File(DosOutName);
 If Learning Then Begin Close(LearnF);IOResult;End;
 LnCmd:=9;
 J0:=KTicks;
 While LnRunning and(KTicks-J0<2000)do DosSleep(10);
 MouseDone;
 FillR(0,0,ScrW-1,ScrH-1,' ',$07);
 CurOn:=True;CurKind:=1;CurX:=0;CurY:=0;
 Flush;
 Halt(ExitCode);
END.
