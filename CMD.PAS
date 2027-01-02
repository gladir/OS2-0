{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Turbo Pascal, Free Pascal)
}

Program CMD;

{$M 16384,0,0}
{ demande 236 : sans verification des bornes ni de la pile (comme les
  autres programmes du depot et comme Turbo Pascal par defaut) : OS2PC
  met sinon une garde a chaque indice de chaine ou de tableau et a chaque
  affectation d'un octet }
{$R-,S-}
{ demande 236 : optimiseur d'OS2PC (variables locales et parametres de
  32 bits dans ESI, EDI ou EBX, optimisations a lucarne ; voir RvFlush
  dans TOOLS/OS2PC.PAS) ; Free Pascal ne voit pas la directive }
{$IFDEF OS2PC}
{$OPTIMIZATION REGVAR,PEEPHOLE}
{$ENDIF}

Uses Crt,DOS;

{ Commandes internes propres a OS/2 (ajoutees en fin de liste) :
   CODEPAGE    pages de codes preparees (comme CODEPAGE= de CONFIG.SYS)
   DETACH      lancer un programme detache (sans fenetre ni attente)
   DPATH       chemins de recherche des fichiers de donnees
   DUMPPROCESS unite du vidage des processus (comme DUMPPROCESS= de
               CONFIG.SYS)
   ENDLOCAL    rendre l'environnement et le repertoire sauves par SETLOCAL
   EXTPROC     (premiere ligne d'un .CMD) autre interpreteur de commandes
   SETLOCAL    sauver l'environnement et le repertoire courant
   GOTO        aller a une etiquette (:nom) du fichier de commandes
   LIBPATH     repertoires de recherche des DLL (comme LIBPATH= de
               CONFIG.SYS, jusqu'au redemarrage ; KrnTaskCtl 92/93)
   LH          abreviation de LOADHIGH
   ALIAS       alias de commande, comme 4DOS (demande 233 ; EXCEL=EXCELSIO
               predefini ; demande 354 : PHP=WEBSRV /PSP ; demande 364 :
               PYTHON=PYTHON3 ; demande 387 : TPC=OS2PC -tp7 -CD, le
               compilateur Turbo Pascal 7 en ligne de commande, programme
               MS-DOS ; TPC /? et HELP TPC : aide courte ; un vrai
               TPC.EXE/.COM/.CMD/.BAT du repertoire courant ou du PATH
               passe avant l'alias, voir TpcExternal) ; voir
               AliasExpand et RunSeg
   UNALIAS     supprimer des alias
   HISTORY     historique des commandes (fleches haut et bas), comme 4DOS
               (demande 234) : /A, /F, /P, /R
   DESCRIBE    description des fichiers (DESCRIPT.ION), comme 4DOS
               (demande 294) ; DIR l'affiche a droite de la date
   COLOR       couleurs du texte et du fond, comme 4DOS (demande 295) ;
               aussi COLOR 1F (style de Windows)
   BEEP        son du haut-parleur du PC, comme 4DOS (demande 296)
   CTTY        console de l'interpreteur sur COM1 (CTTY COM1) ou retour a
               l'ecran (CTTY CON) (demande 297)
   HISTORY EDIT l'historique dans l'editeur EDIT (demande 307)
   REBOOT      redemarrer l'ordinateur, a chaud ou a froid (/C), toujours
               apres confirmation, comme 4DOS (demande 308)
   PUSHD       empiler l'unite et le repertoire courants (et en changer),
               comme 4DOS (demande 309)
   POPD        revenir au repertoire du sommet de la pile ; POPD * la vide
               (demande 310) ; DIRS affiche la pile
   FREE        espace total, utilise et libre des unites, comme 4DOS
               (demande 311)
  FOR %%v IN (groupe) DO commande : le groupe est une liste de mots
  (separes par des espaces, des virgules ou des points-virgules) ; un mot
  avec * ou ? donne les fichiers qui lui correspondent (avec le chemin
  ecrit). %%v dans un fichier de commandes, %v sur la ligne de commande.
  IF [NOT] ERRORLEVEL n | [NOT] chaine1==chaine2 | [NOT] EXIST fichier
  commande : ERRORLEVEL est vrai si le code de retour du dernier
  programme est superieur ou egal a n ; EXIST accepte * et ?.
  GOTO etiquette : la lecture du fichier reprend apres la ligne
  ":etiquette" (recherche depuis le debut, majuscules et minuscules
  confondues, 8 caracteres significatifs comme sous DOS et OS/2).
  LOADHIGH (LH) [/L:region[,taille][;...]] [/S] programme : les sessions
  OS/2 n'ont pas de memoire superieure ; les options sont lues et le
  programme est lance normalement (de meme dans les sessions DOS).
  CALL appelle un fichier de commandes comme un sous-programme (avec ses
  parametres %0 a %9 et SHIFT) ; un fichier de commandes lance sans CALL
  depuis un autre le remplace (l'appelant ne reprend pas), comme dans
  CMD.EXE d'OS/2.
  Commandes enchainees sur une ligne (comme CMD.EXE d'OS/2) : A & B
  execute A puis B ; A && B n'execute B que si A reussit (ERRORLEVEL 0) ;
  A || B n'execute B que si A echoue (une commande interne comme ECHO
  reussit toujours). Les guillemets protegent & et |, et ^& donne un &
  ecrit tel quel. Pascal Developer s'en sert pour lancer un
  programme console puis afficher sa fin et attendre une touche.
  %ERRORLEVEL% (s'il n'y a pas de variable de ce nom) est le code de
  retour du dernier programme, lu au moment ou la commande s'execute. }
Const
 CommandList:Array[0..59]of String[11]=(
  'BREAK','CALL','CD','CHCP','CHDIR','CLS','COPY','CTTY','DEL','DELETE',
  'DIR','ECHO','ERA','ERASE','EXIT','FOR','HELP','IF','LOADHIGH','MD','MKDIR',
  'PATH','PAUSE','PROMPT','RD','REM','REN','RENAME','RMDIR','SET',
  'SHIFT','TIME','TRUENAME','TYPE','VER','VERIFY','VOL','DATE',
  'CODEPAGE','DETACH','DPATH','DUMPPROCESS','ENDLOCAL','EXTPROC','SETLOCAL',
  'GOTO','LIBPATH','LH','TRACE',
  'ALIAS','UNALIAS','HISTORY',
  'DESCRIBE','COLOR','BEEP',
  { demandes 308 a 311 }
  'REBOOT','PUSHD','POPD','DIRS','FREE'
 );

{ Demande 236 : ensembles de caracteres en constantes typees. OS2PC
  construit un ensemble ecrit dans une expression (C in ['A'..'Z'...]) a
  chaque evaluation, element par element (REP STOSD puis _TPRT_SETRANGE,
  qui appelle _TPRT_SETINCL pour chacun des 26 caracteres de 'A'..'Z') ;
  une constante typee est un ensemble tout fait (un seul _TPRT_SETIN).
  C'etait le premier poste du temps de CMD (releve de l'adresse
  d'execution dans QEMU pendant un long fichier de commandes) : StrToUpper,
  ExtractCommand et ExtractParam testaient chaque caractere ainsi. }
Type
 TCharSet=Set Of Char;
Const
 CsBlank:TCharSet=[' ',#9];
 CsDigit:TCharSet=['0'..'9'];
 CsBlankSl:TCharSet=[' ',#9,'/'];
 CsUpper:TCharSet=['A'..'Z'];
 CsLower:TCharSet=['a'..'z'];
 CsSep:TCharSet=[' ',',',';',#9];
 CsLblEnd:TCharSet=[' ',#9,'+','=',',',';'];
 CsNameDot:TCharSet=['A'..'Z','a'..'z','_','-','0'..'9','.'];
 CsPathEnd:TCharSet=[' ','/','|','>','<',',',';','='];
 CsName:TCharSet=['A'..'Z','a'..'z','_','-','0'..'9'];
 CsBlankRedir:TCharSet=[' ',#9,'<','>','|'];
 CsDirSep:TCharSet=['\',':'];
 CsEnvNo:TCharSet=['%','0'..'9',' '];
 CsAliasBad:TCharSet=[' ',#9,'=','<','>','|','"','/','&','%','^','`'];
 CsBlankEq:TCharSet=[' ',#9,'='];
 CsComment:TCharSet=[';','#'];
 CsAliasEnd:TCharSet=[' ',#9,'/','<','>','|','"'];
 CsRedir:TCharSet=['<','>','|'];
 CsAmpStar:TCharSet=['&','*'];
 CsStarAt:TCharSet=['*','@'];
 CsLetter:TCharSet=['A'..'Z','a'..'z'];
 MaxBat=20;      { fichiers de commandes imbriques }
 MaxLocal=8;     { SETLOCAL imbriques }

Var
 Language:(_French,_English,_Germany,_Italian,_Spain);
 TmpLanguage:String;
 Pipe,PipeToCommand:Boolean;
 PipeFile:Text;
 RedirOn:Boolean;      { sortie standard redirigee (>, >> ou |) }
 RedirLevel:Byte;      { niveau de traitement par lots de la redirection }
 RedirFile:Text;
 ErrRedirOn:Boolean;   { sortie d'erreur redirigee (2>, 2>>, 2>&1) }
 ErrRedirFile:Text;
 ErrRedirOpen:Boolean; { ErrRedirFile ouvert (pas pour 2>&1) }
 ErrTarget:String;     { 2> de la commande : fichier ou '&1' }
 ErrAdd:Boolean;       { 2>> : ajout a la fin }
 InCmd:Byte;
 Option:(optNone,optCommand,optKeep);
 KeepOpen:Boolean;     { CMD /K : l'invite reste ouverte apres la commande }
 Echo:Boolean;
 CommandFound,Terminated:Boolean;
 CmdStr:String;
 CurrCommand,ParamList,PipeCommand:String;
 PipeIn:String;        { fichier du tube a lire par la commande suivante }
 PipeOut:String;       { fichier du tube ecrit par la commande courante }
 InRedir:String;       { fichier de la redirection d'entree < de la commande }
 I,J:Byte;
  { fichiers de commandes : %0 (nom) puis les parametres, decalage de
    SHIFT, arret (fichier remplace par un autre), niveau SETLOCAL a
    l'entree }
 BatArgs:Array[1..MaxBat]of String;
 BatShift:Array[1..MaxBat]of Byte;
 BatStop:Array[1..MaxBat]of Boolean;
 BatLocal:Array[1..MaxBat]of Byte;
  { SETLOCAL : copie de l'environnement (chaines Pascal a la suite) et
    repertoire courant }
 LocalN:Byte;
 LocalEnv:Array[1..MaxLocal]of Pointer;
 LocalSize:Array[1..MaxLocal]of LongInt;
 LocalDir:Array[1..MaxLocal]of String;
  { code de retour du dernier programme (IF ERRORLEVEL), GOTO en attente
    (etiquette, niveau du fichier de commandes), appels imbriques de
    RunCommand (IF, FOR, LOADHIGH : pas de ligne vide en plus) }
 ErrorLevel:Word;
  { nombre de fois ou ErrorLevel a ete fixe (&& et || : la commande
    precedente a-t-elle fixe un code de retour ?) }
 LevelSet:LongInt;
 PendingGoto:String;
 GotoLevel:Byte;
 Nested:Byte;
 ForN:Integer;
 ForList:Array[1..200]of String[79];
 TabPrev:LongInt;      { completion par Tab : etat d'avant (KrnTaskCtl 124) }
 CmdRows:Byte;         { lignes de l'ecran (Hi(WindMax)+1 au depart) : bas de la
                        fenetre de defilement ; Hi(WindMax) apres Window() est
                        numerote a partir de 0 et ne doit pas servir de Y2 }
 CmdAttr:Byte;         { demande 295 : couleur choisie par COLOR (attribut du
                        texte, $07 gris sur noir au depart) ; remise par
                        HomeMessage, HelpLine et l'invite }

Function PadRight(S:String;Space:Byte):String;
Var
 N:LongInt;
Begin
  { demande 236 : les espaces d'un coup (FillChar), et non un par un }
 N:=Length(S);
 If N<Space Then Begin
  FillChar(S[N+1],Space-N,' ');
  S[0]:=Chr(Space);
 End;
 PadRight:=S;
End;

Function PadZeroLeft(Value:Integer;Space:Byte):String;
Var
 S:String;
Begin
 Str(Value,S);
 While Length(S)<Space do S:='0'+S;
 PadZeroLeft:=S;
End;

{ demande 236 : compteurs de 32 bits (LongInt) dans les petites routines
  appelees pour chaque commande : l'optimiseur d'OS2PC (REGVAR) ne garde
  dans un registre que les variables de 32 bits }
Function TrimL(S:String):String;
Var
 I:LongInt;
Begin
 For I:=1to Length(S)do Begin
  If S[I]<>' 'Then Begin
   TrimL:=Copy(S,I,255);
   Exit;
  End;
 End;
 TrimL:=S;
End;

Function StrToUpper(S:String):String;
Var
 I:LongInt;
Begin
 For I:=1 to Length(S)do Begin
  If(S[I]>='a')and(S[I]<='z')Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

Function GetCurrentDisk:Char;
Var
 CurrentDir:String;
Begin
 GetDir(0,CurrentDir);
 GetCurrentDisk:=CurrentDir[1];
End;

Function FileExist(Name:String):Boolean;
Var
 Rec:SearchRec;
Begin
 FindFirst(Name,AnyFile,Rec);
 FileExist:=DosError=0;
End;

Function Path2Drive(Path:String):Char;Begin
 Path:=FExpand(Path);
 Path2Drive:=Path[1];
End;

{$IFDEF OS2PC}
Function DosQueryFSInfoL(Disk,Level,PBuf,Cb:LongInt):LongInt; External 'DOSCALLS' Name 'DosQueryFSInfo';
{$ENDIF}

{ nom de volume : DosQueryFSInfo niveau 2 (le systeme de fichiers de
  l'unite, HPFS, FAT32, NTFS... : le nom ecrit par LABEL), sinon l'entree
  VolumeID de la racine (FAT) }
Function GetDiskLabel(Dsk:Byte):String;
Var
 Info:SearchRec;
 CurrentDir:String;
 {$IFDEF OS2PC}
 Buf:Array[0..63]of Byte;
 J:Integer;
 {$ENDIF}
Begin
 {$IFDEF OS2PC}
 For J:=0 to 63 do Buf[J]:=0;
 If DosQueryFSInfoL(Dsk,2,LongInt(@Buf),64)=0Then Begin
  CurrentDir:='';
  For J:=1 to Buf[4]do If(J<=11)and(Buf[4+J]<>0)Then CurrentDir:=CurrentDir+Chr(Buf[4+J]);
  GetDiskLabel:=CurrentDir;
  Exit;
 End;
 {$ENDIF}
 If Dsk=0Then GetDir(0,CurrentDir)
         Else CurrentDir:=Char(Dsk+64);
 FindFirst(CurrentDir[1]+':\*.*',VolumeID,Info);
 While DosError=0do Begin
  If(Info.Attr = VolumeID)Then Begin
   GetDiskLabel:=Info.Name;
   Exit;
  End;
  FindNext(Info);
 End;
 GetDiskLabel:=''
End;

Function GetErrorMessage(Code:Word):String;Forward;

{ copie d'un fichier ; les erreurs de creation et d'ecriture de la cible
  sont signalees (sur le CD en direct, COPY annoncait " 1 fichier copie "
  quand l'ecriture etait refusee) }
{ demande 236 : tampon de 16 Ko sur le tas (1000 octets sur la pile avant) :
  16 fois moins d'appels de lecture et d'ecriture au noyau ; la
  progression (COPY /V...) garde un point par 1000 octets }
Const
 CopyBufSize=16000;
Type
 TCopyBuf=Array[1..CopyBufSize]of Byte;

Function CopyFile(Source,Target:String;ShowProgression:Boolean):Boolean;
Var
 SourceFile,TargetFile:File;
 RecordsRead,Written,E,K:Integer;
 Buffer:^TCopyBuf;
Begin
 CopyFile:=False;
 Assign(SourceFile,Source);
 {$I-}Reset(SourceFile,1);{$I+}
 If IOResult<>0Then Begin
  WriteLn('Fichier source introuvable ',Source);
  Exit;
 End;
 Assign(TargetFile,Target);
 {$I-}Rewrite(TargetFile,1);{$I+}
 E:=IOResult;
 If E<>0Then Begin
  WriteLn('Impossible de cr'#130'er ',Target,' : ',GetErrorMessage(E));
  {$I-}Close(SourceFile);{$I+}
  If IOResult<>0Then;
  Exit;
 End;
 If(ShowProgression)Then WriteLn('. = 1000 octets de copies');
 GetMem(Buffer,CopyBufSize);
 {$I-}
 BlockRead(SourceFile,Buffer^,CopyBufSize,RecordsRead);
 E:=IOResult;
 While(E=0)and(RecordsRead>0)do Begin
  If(ShowProgression)Then For K:=1 to(RecordsRead+999)Div 1000 do Write('.');
  BlockWrite(TargetFile,Buffer^,RecordsRead,Written);
  E:=IOResult;
  If(E=0)and(Written<>RecordsRead)Then E:=101;
  If E<>0Then Break;
  BlockRead(SourceFile,Buffer^,CopyBufSize,RecordsRead);
  E:=IOResult;
 End;
 FreeMem(Buffer,CopyBufSize);
 If(ShowProgression)Then WriteLn;
 Close(SourceFile);
 If IOResult<>0Then;
 Close(TargetFile);
 If E=0Then E:=IOResult
       Else If IOResult<>0Then;
 {$I+}
 If E<>0Then Begin
  WriteLn('Erreur d'''#130'criture dans ',Target,' : ',GetErrorMessage(E));
  Exit;
 End;
 CopyFile:=True;
End;

Function GetErrorMessage(Code:Word):String;Begin
 Case Code of
  0:GetErrorMessage:='';
  2:GetErrorMessage:='Fichier introuvable';
  3:GetErrorMessage:='Chemin introuvable';
  4:GetErrorMessage:='Trop de fichiers ouvert';
  5:GetErrorMessage:='Acces refuse';
  6:GetErrorMessage:='Handle de fichier invalide';
  12:GetErrorMessage:='Mode d''acces sur disque invalide';
  15:GetErrorMessage:='NumÇro de disque invalide';
  16:GetErrorMessage:='Impossible de supprimer le rÇpertoire';
  17:GetErrorMessage:='Impossible de renommer sur plusieurs volumes';
  19:GetErrorMessage:='Disque prot'#130'g'#130' en '#130'criture';
  100:GetErrorMessage:='Erreur de lecture Ö partir du disque';
  101:GetErrorMessage:='Erreur d''ecriture sur le disque';
  102:GetErrorMessage:='Fichier non attribue';
  103:GetErrorMessage:='Le fichier n''est pas ouvert';
  104:GetErrorMessage:='Le fichier n''est pas ouvert Ö l''entree';
  105:GetErrorMessage:='Le fichier n''est pas ouvert Ö la sortie';
  106:GetErrorMessage:='Numero invalide';
  150:GetErrorMessage:='Disque protege en ecriture';
  151:GetErrorMessage:='Peripherique est inconnu';
  152:GetErrorMessage:='Disque pas pret';
  153:GetErrorMessage:='Commande inconnue';
  154:GetErrorMessage:='Echec de verification CRC';
  155:GetErrorMessage:='Disque invalide';
  156:GetErrorMessage:='Erreur de recherche sur disque';
  157:GetErrorMessage:='Type de media invalide';
  158:GetErrorMessage:='Secteur introuvable';
  159:GetErrorMessage:='L''imprimante n''a plus de papier';
  160:GetErrorMessage:='Erreur d''ecriture sur le peripherique';
  161:GetErrorMessage:='Erreur de lecture sur le peripherique';
  162:GetErrorMessage:='Defaillance materielle';
  Else GetErrorMessage:='Erreur inconnue';
 End;
End;

{$IFDEF OS2PC}
Function SetStdHandle(N,H:LongInt):LongInt; External 'DOSCALLS';
Function VioGetMode(P,H:LongInt):LongInt; External 'VIOCALLS';
Function VioSetMode(P,H:LongInt):LongInt; External 'VIOCALLS';
Function SetEnvironmentVariableA(N,V:LongInt):LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj,CbObj,Flags,PArg,PEnv,PRes,PName:LongInt):LongInt; External 'DOSCALLS';
Function DosQueryCp(Cb,PCp,PcbActual:LongInt):LongInt; External 'DOSCALLS';
Function DosSetProcessCp(Cp:LongInt):LongInt; External 'DOSCALLS';
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KKbdCtl(Op,V:LongInt):LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KSesCtl(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KGetCmdLine:LongInt; External 'DOSCALLS' Name 'GetCommandLineA';

{ Ctrl+C ou Ctrl+Break pendant une longue sortie (DIR, TYPE) : le noyau
  note l'appui pour la session (KrnKbdCtl 11) sans consommer les touches
  tapees d'avance ; on vide alors le tampon du clavier (le ^C lui-meme)
  et on affiche ^C comme CMD.EXE d'OS/2 }
Function UserBreak:Boolean;
Begin
 UserBreak:=False;
 If KKbdCtl(11,0)<>0 Then Begin
  KKbdCtl(3,0);
  WriteLn('^C');
  UserBreak:=True;
 End;
End;

{ Un programme (Presentation Manager, graphiques) a laisse l'ecran en
  mode graphique : revenir au mode texte 80 x 25 }
Procedure TextModeBack;
Var
 M:Array[0..39]of Byte;
 I:Integer;
Begin
 For I:=0 to 39 do M[I]:=0;
 M[0]:=12;
 If VioGetMode(LongInt(@M),0)=0Then If(M[2]and 2)<>0Then Begin
  For I:=0 to 39 do M[I]:=0;
  M[0]:=8;M[2]:=1;M[3]:=4;M[4]:=80;M[6]:=25;
  VioSetMode(LongInt(@M),0);
 End;
End;
{$ELSE}
Function SetEnvironmentVariableA(N,V:LongInt):LongInt;Begin SetEnvironmentVariableA:=0;End;
Function DosExecPgm(PObj,CbObj,Flags,PArg,PEnv,PRes,PName:LongInt):LongInt;Begin DosExecPgm:=1;End;
Function DosQueryCp(Cb,PCp,PcbActual:LongInt):LongInt;Begin DosQueryCp:=1;End;
Function DosSetProcessCp(Cp:LongInt):LongInt;Begin DosSetProcessCp:=1;End;
Function KTaskCtl(Op,P1,P2,P3:LongInt):LongInt;Begin KTaskCtl:=0;End;
 { demande 236 : version Free Pascal (essais sous Linux) : sans noyau
   d'OS2-Zero, pas de Ctrl+C note par la session ni de terminal }
Function KKbdCtl(Op,V:LongInt):LongInt;Begin KKbdCtl:=0;End;
Function KSesCtl(Op,P1,P2:LongInt):LongInt;Begin KSesCtl:=0;End;
Function KGetCmdLine:LongInt;Begin KGetCmdLine:=0;End;
Function UserBreak:Boolean;Begin UserBreak:=False;End;
Procedure TextModeBack;Begin End;
{$ENDIF}

Procedure PutEnv(Name,Value:String);Forward;
Procedure PathVar(Name:String);Forward;
Procedure RunBatch(Name,Args:String);Forward;
Procedure RunCommand;Forward;
Procedure RunSeg(S:String;Subst:Boolean);Forward;
Function BatchName(S:String):String;Forward;
Function BatArg(N:Integer):String;Forward;

Function TrimR(S:String):String;
Var
 K:LongInt;
Begin
  { demande 236 : une seule copie (et non une par espace enleve) }
 K:=Length(S);
 While(K>0)and((S[K]=' ')or(S[K]=#9))do Dec(K);
 If K<Length(S)Then TrimR:=Copy(S,1,K)
               Else TrimR:=S;
End;

 { Rediriger la sortie standard vers le fichier ou le peripherique Name
   (Add : ajout a la fin, >>). Sous OS/2-0, le noyau redirige la sortie
   standard du processus (SetStdHandle) : les commandes internes et les
   programmes lances y ecrivent ; ailleurs, Output est reassigne.
   Corrige (demandes 233 et 234) : dans une fenetre OS/2 et en plein
   ecran, la fenetre de Crt (lignes 2 a la fin, sous la ligne d'aide) est
   plus petite que l'ecran ; le runtime d'OS2PC y pose alors le texte
   cellule par cellule sur la console, sans passer par la sortie standard,
   et rien n'allait dans le fichier ni dans le tube (SET | FIND "PATH",
   HISTORY > F) : seule la console serie (fenetre de tout l'ecran)
   redirigeait. Pendant la redirection, la fenetre de Crt est mise a tout
   l'ecran (WindMin/WindMax, sans deplacer le curseur) : Write passe par
   WriteFile, que le noyau envoie au fichier ; StopRedir la remet. }
{$IFDEF OS2PC}
Var
 RedirWMin,RedirWMax:Word;
{$ENDIF}

Procedure StartRedir(Name:String;Add:Boolean);
Var
 Err:Integer;
 {$IFDEF OS2PC}
 PL:^LongInt;
 R:LongInt;
 {$ENDIF}
Begin
 If(RedirOn)or(Name='')Then Exit;
 Assign(RedirFile,Name);
 {$I-}
 If(Add)Then Begin
  Append(RedirFile);
  If IoResult<>0 Then Rewrite(RedirFile);
 End
  Else
 Rewrite(RedirFile);
 Err:=IoResult;
 {$I+}
 If Err<>0Then Begin
  WriteLn('Redirection impossible vers ',Name,' : ',GetErrorMessage(Err));
  Exit;
 End;
 {$IFDEF OS2PC}
  PL:=@RedirFile;
  R:=SetStdHandle(-11,PL^);
  RedirWMin:=WindMin;RedirWMax:=WindMax;
  WindMin:=0;WindMax:=$184F;
 {$ELSE}
  Close(RedirFile);
  Assign(Output,Name);
  Append(Output);
 {$ENDIF}
 RedirOn:=True;
 RedirLevel:=InCmd;
End;

 { Retour de la sortie standard a la console }
Procedure StopRedir;
{$IFDEF OS2PC}
Var
 R:LongInt;
{$ENDIF}
Begin
 If Not(RedirOn)Then Exit;
 {$IFDEF OS2PC}
   { WhereX vide d'abord le tampon de sortie du runtime (texte ecrit sans
     fin de ligne, ex. DIR /W) : il va encore au fichier }
  R:=WhereX;
  R:=SetStdHandle(-11,0);
  Close(RedirFile);
  WindMin:=RedirWMin;WindMax:=RedirWMax;
 {$ELSE}
  Close(Output);
  AssignCrt(Output);
  Rewrite(Output);
 {$ENDIF}
 RedirOn:=False;
End;

 { Demande 302 : 2> fichier, 2>> fichier, 2>&1 : la sortie d'erreur des
   programmes lances (WriteFile sur STD_ERROR_HANDLE, DosWrite(2)) va dans
   le fichier, ou suit la sortie standard du moment (2>&1, apres > ou |) :
   SetStdHandle(-12) du noyau, herite par les programmes lances. Les
   messages de CMD.EXE lui-meme vont toujours a la sortie standard. }
Procedure StartErrRedir(Name:String;Add:Boolean);
Var
 Err:Integer;
 {$IFDEF OS2PC}
 PL:^LongInt;
 R:LongInt;
 {$ENDIF}
Begin
 If(ErrRedirOn)or(Name='')Then Exit;
 {$IFDEF OS2PC}
  If Name='&1'Then Begin
    { $11 : sortie standard du noyau = la suivre }
   R:=SetStdHandle(-12,$11);
   ErrRedirOpen:=False;
   ErrRedirOn:=True;
   Exit;
  End;
  Assign(ErrRedirFile,Name);
  {$I-}
  If(Add)Then Begin
   Append(ErrRedirFile);
   If IoResult<>0Then Rewrite(ErrRedirFile);
  End
   Else
  Rewrite(ErrRedirFile);
  Err:=IoResult;
  {$I+}
  If Err<>0Then Begin
   WriteLn('Redirection impossible vers ',Name,' : ',GetErrorMessage(Err));
   Exit;
  End;
  PL:=@ErrRedirFile;
  R:=SetStdHandle(-12,PL^);
  ErrRedirOpen:=True;
  ErrRedirOn:=True;
 {$ENDIF}
End;

 { Retour de la sortie d'erreur a la console }
Procedure StopErrRedir;
{$IFDEF OS2PC}
Var
 R:LongInt;
{$ENDIF}
Begin
 If Not(ErrRedirOn)Then Exit;
 {$IFDEF OS2PC}
  R:=SetStdHandle(-12,0);
  If(ErrRedirOpen)Then Close(ErrRedirFile);
 {$ENDIF}
 ErrRedirOpen:=False;
 ErrRedirOn:=False;
End;

{ Nom du fichier temporaire N (1 ou 2) d'un tube : dans TEMP ou TMP si
  definis, sinon a la racine de C: sous OS2-Zero (le repertoire courant
  peut etre le CD), sinon dans le repertoire courant. Deux fichiers
  alternent pour les chaines A | B | C (B lit l'un et ecrit l'autre). }
Function PipeName(N:Byte):String;
Var
 D:String;
Begin
 D:=GetEnv('TEMP');
 If D=''Then D:=GetEnv('TMP');
 {$IFDEF OS2PC}
  If D=''Then D:='C:';
 {$ENDIF}
 If(D<>'')and(D[Length(D)]<>'')Then D:=D+'';
 If N=1Then PipeName:=D+'COMMAND.TMP'
       Else PipeName:=D+'COMMAND2.TMP';
End;

 { Entree standard de la commande lue depuis le fichier Name (cote droit
   d'un tube) : sous OS2-Zero, SetStdHandle(-10) ; le noyau la fait
   heriter aux programmes lances, qui la lisent ligne par ligne. Si le
   fichier manque, NUL : la commande voit une fin de fichier. }
Procedure StdInOpen(Const Name:String;Var F:File;Var Opened:Boolean);
{$IFDEF OS2PC}
Var
 PL:^LongInt;
 R:LongInt;
 Err:Integer;
{$ENDIF}
Begin
 Opened:=False;
 {$IFDEF OS2PC}
  Assign(F,Name);
  FileMode:=0;
  {$I-}Reset(F,1);{$I+}
  Err:=IoResult;
  If Err<>0Then Begin
   Assign(F,'NUL');
   {$I-}Reset(F,1);{$I+}
   Err:=IoResult;
  End;
  FileMode:=2;
  If Err<>0Then Exit;
  PL:=@F;
  R:=SetStdHandle(-10,PL^);
  Opened:=True;
 {$ENDIF}
End;

 { Retour de l'entree standard au clavier et suppression du fichier du
   tube Name }
Procedure StdInClose(Const Name:String;Var F:File;Var Opened:Boolean);
{$IFDEF OS2PC}
Var
 R:LongInt;
{$ENDIF}
Begin
 If(Opened)Then Begin
  {$IFDEF OS2PC}
   R:=SetStdHandle(-10,0);
  {$ENDIF}
  Close(F);
  Opened:=False;
 End;
 If Name<>''Then Begin
  Assign(F,Name);
  {$I-}Erase(F);{$I+}
  If IoResult<>0Then;
 End;
End;

Procedure ExtractCommand;
Var
 I,J:LongInt;          { demande 236 : 32 bits (registres d'OS2PC) }
 Target:String;
 Add,Path:Boolean;
 P1,P2,P3:Integer;
 Q:Boolean;
 BQ:Boolean;           { ALIAS : `...` protege aussi | < > }
Begin
 InRedir:='';
 ErrTarget:='';ErrAdd:=False;
 { nom de programme entre guillemets ("PROG.EXE" arguments) : retirer
   les guillemets (un nom sans espace) }
 If(Length(CmdStr)>2)and(CmdStr[1]='"')Then Begin
  J:=2;
  While(J<=Length(CmdStr))and(CmdStr[J]<>'"')do Inc(J);
  If(J<=Length(CmdStr))and(Pos(' ',Copy(CmdStr,2,J-2))=0)Then
   CmdStr:=Copy(CmdStr,2,J-2)+Copy(CmdStr,J+1,255);
 End;
 { chemin explicite (C:\REP\PROG, D:PROG.EXE) : le nom va jusqu'a
   l'espace ou au premier caractere special }
 Path:=(Length(CmdStr)>2)and(CmdStr[2]=':')and(CmdStr[3]<>' ');
 For I:=1 to Length(CmdStr)do Begin
  { PROG.EXE, PROG.COM, PROG.CMD, PROG.BAT : l'extension fait partie du nom
    (CD.. et ECHO. restent des commandes suivies de leur parametre) }
  If(Not Path)and(I>1)and(CmdStr[I]='.')and
    ((StrToUpper(Copy(CmdStr,I,4))='.EXE')or(StrToUpper(Copy(CmdStr,I,4))='.COM')or
     (StrToUpper(Copy(CmdStr,I,4))='.CMD')or(StrToUpper(Copy(CmdStr,I,4))='.BAT'))and
    ((I+4>Length(CmdStr))or Not(CmdStr[I+4]in CsNameDot))Then
   Continue;
  If(Path and(CmdStr[I]in CsPathEnd))or
    (Not Path and Not(CmdStr[I]in CsName))Then Begin
   CurrCommand:=StrToUpper(Copy(CmdStr,1,I-1));
   ParamList:=TrimL(Copy(CmdStr,I,255));
    { < fichier : l'entree standard de la commande est lue dans ce
      fichier ; seulement avant le premier | (au-dela, c'est la commande
      suivante du tube), hors des guillemets ; < peut preceder ou suivre
      > (SORT < A.TXT > B.TXT, SORT > B.TXT < A.TXT) }
   P1:=1;Q:=False;
   BQ:=CurrCommand='ALIAS';
   While P1<=Length(ParamList)do Begin
    If(ParamList[P1]='"')or((BQ)and(ParamList[P1]='`'))Then Q:=Not Q;
    If Not(Q)Then Begin
     If ParamList[P1]='|'Then Break;
     If ParamList[P1]='<'Then Begin
      P2:=P1+1;
      While(P2<=Length(ParamList))and(ParamList[P2]in CsBlank)do Inc(P2);
      If(P2<=Length(ParamList))and(ParamList[P2]='"')Then Begin
        { nom entre guillemets (avec des espaces) }
       P3:=P2+1;
       While(P3<=Length(ParamList))and(ParamList[P3]<>'"')do Inc(P3);
       InRedir:=Copy(ParamList,P2+1,P3-P2-1);
       If P3<=Length(ParamList)Then Inc(P3);
      End
       Else
      Begin
       P3:=P2;
       While(P3<=Length(ParamList))and Not(ParamList[P3]in CsBlankRedir)do Inc(P3);
       InRedir:=Copy(ParamList,P2,P3-P2);
      End;
      Delete(ParamList,P1,P3-P1);
      Continue;
     End;
      { demande 302 : 2> fichier, 2>> fichier, 2>&1 (2 en debut de mot) }
     If(ParamList[P1]='2')and(P1<Length(ParamList))and(ParamList[P1+1]='>')and
       ((P1=1)or(ParamList[P1-1]in CsBlank))Then Begin
      P2:=P1+2;
      ErrAdd:=False;
      If(P2<=Length(ParamList))and(ParamList[P2]='>')Then Begin
       ErrAdd:=True;
       Inc(P2);
      End;
      If Copy(ParamList,P2,2)='&1'Then Begin
       ErrTarget:='&1';
       P3:=P2+2;
      End
       Else
      Begin
       While(P2<=Length(ParamList))and(ParamList[P2]in CsBlank)do Inc(P2);
       If(P2<=Length(ParamList))and(ParamList[P2]='"')Then Begin
        P3:=P2+1;
        While(P3<=Length(ParamList))and(ParamList[P3]<>'"')do Inc(P3);
        ErrTarget:=Copy(ParamList,P2+1,P3-P2-1);
        If P3<=Length(ParamList)Then Inc(P3);
       End
        Else
       Begin
        P3:=P2;
        While(P3<=Length(ParamList))and Not(ParamList[P3]in CsBlankRedir)do Inc(P3);
        ErrTarget:=Copy(ParamList,P2,P3-P2);
       End;
      End;
      Delete(ParamList,P1,P3-P1);
      Continue;
     End;
    End;
    Inc(P1);
   End;
   ParamList:=TrimR(TrimL(ParamList));
    { | et > entre guillemets font partie du parametre
      (GREP -E "^(Begin|End)", FIND "a>b") }
   Q:=False;
   For J:=1 to Length(ParamList)do Begin
    If(ParamList[J]='"')or((BQ)and(ParamList[J]='`'))Then Q:=Not Q;
    If Not(Q)Then
    Case ParamList[J]of
     '|':Begin
       { la sortie de la commande va dans un fichier temporaire, lu
         ensuite comme entree standard par la commande de droite (MORE
         interne, SORT, FIND, WC... ) ; deux fichiers alternent }
      If PipeOut=PipeName(1)Then PipeOut:=PipeName(2)
                            Else PipeOut:=PipeName(1);
      StartRedir(PipeOut,False);
      PipeToCommand:=True;
      PipeCommand:=TrimL(Copy(ParamList,J+1,255));
      If J=1 Then ParamList:=''
             Else ParamList:=TrimR(Copy(ParamList,1,J-1));
      Break;
     End;
     '>':Begin
       { > fichier : remplacer ; >> fichier : ajouter a la fin }
      Target:=Copy(ParamList,J+1,255);
      Add:=False;
      If(Length(Target)>0)and(Target[1]='>')Then Begin
       Add:=True;
       Target:=Copy(Target,2,255);
      End;
      StartRedir(TrimR(TrimL(Target)),Add);
      If J=1 Then ParamList:=''
             Else ParamList:=TrimR(Copy(ParamList,1,J-1));
      Break;
     End;
    End;
   End;
    { 2> apres > et | : 2>&1 suit la sortie deja redirigee }
   If ErrTarget<>''Then StartErrRedir(ErrTarget,ErrAdd);
   Exit;
  End;
 End;
 CurrCommand:=StrToUpper(CmdStr);
 ParamList:='';
End;

{ Parametre numero Index de ParamList (separes par des espaces). Un texte
  entre guillemets fait partie d'un seul parametre, espaces compris, et
  les guillemets sont enleves : CD "Mon dossier", DIR "C:\Mes textes\*.TXT"
  (la completion par Tab met entre guillemets les noms avec espaces). }
Function ExtractParam(Index:Byte):String;
Var
 Count:LongInt;        { demande 236 : 32 bits (registres d'OS2PC) }
 LocalIndex:LongInt;
 Temp:String;
 InQ:Boolean;
Begin
 Temp:='';Count:=1;LocalIndex:=1;
 While Count<=Length(ParamList)do Begin
  If Not(ParamList[Count] in CsBlank)then Begin
   InQ:=False;
   While(Count<=Length(ParamList))and((InQ)or Not(ParamList[Count] in CsBlank))do Begin
    If ParamList[Count]='"'Then InQ:=Not(InQ)
     Else
    If(LocalIndex=Index)and(Length(Temp)<255)Then Temp:=Temp+ParamList[Count];
    Inc(Count);
   End;
   If LocalIndex=Index Then Begin
    ExtractParam:=Temp;
    Exit;
   End;
   Inc(LocalIndex);
  End;
  Inc(Count);
 End;
 ExtractParam:=Temp;
End;

{ Premiere ligne de la fenetre de defilement : 2 (la ligne d'aide du haut
  reste fixe). Demande 166 : dans un terminal (SSH, console serie COM1),
  1 : le texte ecrit dans une fenetre de Crt plus petite que l'ecran est
  pose cellule par cellule (FillConsoleOutputCharacter), sans passer par
  le terminal ; l'invite [C:\], les messages et la sortie des commandes
  n'arrivaient donc pas au client SSH. En plein ecran entier, Write passe
  par WriteFile, que le noyau renvoie au terminal (KrnSesCtl 30 : la
  session a-t-elle un terminal ?). }
Function ScrollTop:Byte;Begin
 ScrollTop:=2;
 {$IFDEF OS2PC}
  If KSesCtl(30,0,0)=1 Then ScrollTop:=1;
 {$ENDIF}
End;

{ demande 295 : attribut A pour le texte ecrit ensuite et l'effacement
  (ClrScr, ClrEol). TextColor et TextBackground d'OS2PC ne gardent pas
  le bit 7 (clignotement ou fond intense) : TextAttr est pose en entier,
  puis TextColor le passe a la console (SetConsoleTextAttribute ; le
  noyau envoie la sequence ANSI au terminal, console serie ou SSH). }
Procedure ApplyAttr(A:Byte);Begin
 TextAttr:=A;
 {$IFDEF OS2PC}
  TextColor(A and 15);
 {$ENDIF}
End;

Procedure HomeMessage;Begin
 Window(1,1,Lo(WindMax)+1,CmdRows);
 TextBackground(0);
 TextColor(7);
 ClrScr;
 TextBackground(1);
 TextColor(15);
 Write('  OS/2');
 ClrEol;
 GotoXY(63,1);
 Write('Type HELP = aide');
 Window(1,ScrollTop,Lo(WindMax)+1,CmdRows);
 ApplyAttr(CmdAttr);
 WriteLn;
 WriteLn('Operating System/2 Command Interpreter');
 WriteLn;
End;

{ Ligne d'aide du haut de l'ecran (code $I de PROMPT) }
Procedure HelpLine;
Var
 X,Y,R:Byte;
Begin
 X:=WhereX;Y:=WhereY;
 R:=CmdRows;
 Window(1,1,Lo(WindMax)+1,R);
 GotoXY(1,1);
 TextBackground(1);
 TextColor(15);
 Write('  OS/2');
 ClrEol;
 GotoXY(63,1);
 Write('Type HELP = aide');
 Window(1,ScrollTop,Lo(WindMax)+1,R);
 ApplyAttr(CmdAttr);
 GotoXY(X,Y);
End;

{ Invite de commande : variable PROMPT (par defaut [$P]) ; codes $$ $A $B
  $C $D $E $F $G $H $I $L $N $P $Q $R $S $T $V $_ comme dans CMD.EXE
  d'OS/2 }
Procedure ShowPrompt;
Var
 P,S,T:String;
 K:Integer;
 Y,M,D,W,H,Mi,Sc,Cs:Word;
Begin
 If Not(Echo)Then Exit;
  { demande 295 : un programme lance a pu changer la couleur de la console }
 If CmdAttr<>$07 Then ApplyAttr(CmdAttr);
 P:=GetEnv('PROMPT');
 If P=''Then P:='[$P]';
 S:='';
 K:=1;
 While K<=Length(P)do Begin
  If(P[K]='$')and(K<Length(P))Then Begin
   Inc(K);
   Case UpCase(P[K])of
    '$':S:=S+'$';
    'A':S:=S+'&';
    'B':S:=S+'|';
    'C':S:=S+'(';
    'F':S:=S+')';
    'G':S:=S+'>';
    'L':S:=S+'<';
    'Q':S:=S+'=';
    'S':S:=S+' ';
    'E':S:=S+#27;
    'H':If S<>''Then S:=Copy(S,1,Length(S)-1);
    '_':Begin
     WriteLn(S);
     S:='';
    End;
    'D':Begin
     GetDate(Y,M,D,W);
     Str(Y,T);
     S:=S+Chr(48+D Div 10)+Chr(48+D Mod 10)+'-'+Chr(48+M Div 10)+Chr(48+M Mod 10)+'-'+T;
    End;
    'T':Begin
     GetTime(H,Mi,Sc,Cs);
     S:=S+Chr(48+H Div 10)+Chr(48+H Mod 10)+':'+Chr(48+Mi Div 10)+Chr(48+Mi Mod 10)+':'+
          Chr(48+Sc Div 10)+Chr(48+Sc Mod 10)+','+Chr(48+Cs Div 10)+Chr(48+Cs Mod 10);
    End;
    'N':Begin
     GetDir(0,T);
     S:=S+T[1];
    End;
    'P':Begin
     GetDir(0,T);
     S:=S+T;
    End;
    'R':Begin
     Str(ErrorLevel,T);
     S:=S+T;
    End;
    'V':S:=S+'OS2-Zero Version 3.00';
    'I':Begin
     Write(S);
     S:='';
     HelpLine;
    End;
   End;
  End
   Else
  S:=S+P[K];
  Inc(K);
 End;
 Write(S);
End;

Procedure InvalidParam(P:Byte);Begin
 WriteLn('Le parametre suivant est invalide : ',ExtractParam(P));
End;

Procedure BreakCommand;
Var
 FirstParam:String;
 X:Boolean;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display, enable, or disable Ctrl-C and Ctrl-Break checking.');
    WriteLn;
    WriteLn('Format:  BREAK [/?] [OFF|ON]');
   End;
   Else Begin
    WriteLn('BREAK   Cette commande permet de fixer ou de demander l''Çtat du Ctrl+Break.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('BREAK [/?] [OFF|ON]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn('  OFF   Ce paramätre permet de dÇsactiver le Ctrl+C ou Ctrl+Break.');
    WriteLn('  ON    Ce paramätre permet d''activer le Ctrl+C ou Ctrl+Break.');
   End;
  End;
 End
  Else
 If StrToUpper(ParamList)='OFF'Then SetCBreak(False) Else
 If StrToUpper(ParamList)='ON'Then SetCBreak(True)
  Else
 Begin
  GetCBreak(X);
  If(Pipe)Then Begin
   Write(PipeFile,'BREAK = ');
   If(X)Then WriteLn(PipeFile,'on')
        Else WriteLn(PipeFile,'off');
  End
   Else
  Begin
   Write('BREAK = ');
   If(X)Then WriteLn('on')
        Else WriteLn('off');
  End;
 End;
End;

{ CALL fichier [parametres] : executer un fichier de commandes comme un
  sous-programme, puis revenir a la ligne suivante de l'appelant (un
  fichier de commandes nomme sans CALL remplace l'appelant) }
Procedure CallCommand;
Var
 Name,Args,B:String;
 K:Integer;
Begin
 Name:=ExtractParam(1);
 If(Name='')or(Name='/?')Then Begin
  WriteLn('CALL   Cette commande permet d''appeler un fichier de commandes comme un');
  WriteLn('       sous-programme : le fichier appelant reprend '#133' la ligne suivante.');
  WriteLn;
  WriteLn('Syntaxe : CALL [unit'#130':][chemin]fichier [param'#138'tres]');
  WriteLn;
  WriteLn('  fichier      Fichier de commandes (.CMD ou .BAT) ou programme.');
  WriteLn('  param'#138'tres  Re'#135'us par le fichier dans %1 '#133' %9 (SHIFT pour les suivants).');
  WriteLn('               %* : tous les param'#138'tres, tels qu''ils ont '#130't'#130' pass'#130's.');
  Exit;
 End;
 Args:=TrimL(ParamList);
 K:=Pos(Name,Args);
 If K=1Then Args:=TrimL(Copy(Args,Length(Name)+1,255));
 B:=BatchName(Name);
 If B<>''Then RunBatch(B,Args)
  Else
 Begin
  CmdStr:=ParamList;
  RunCommand;
 End;
End;

Procedure ChDirCommand;
Var
 Drive:Char;
 Error:Word;
 FirstParam,Dir,CurrPath:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display or change the current directory.');
    WriteLn;
    WriteLn('Format:   CD [path | -]');
    WriteLn(' ':14,'or');
    WriteLn(' ':10,'CHDIR [path | -]');
   End;
   Else Begin
    WriteLn('CHDIR   Cette commande permet de fixer ou de demander le rÇpertoire courant.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('CD [/?] chemin');
    WriteLn('CHDIR [/?] chemin');
    WriteLn;
    WriteLn('  /?     Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn(' chemin  Ce paramätre permet d''indiquer le chemin du rep,rtoire.');
   End;
  End;
 End
  Else
 If Length(FirstParam)>0Then Begin
  GetDir(0,CurrPath);
  Drive:=GetCurrentDisk;
  {$I-} ChDir(FirstParam);{$I+}
  Error:=IoResult;
  If Error<>0Then WriteLn(GetErrorMessage(Error));
  If Drive<>GetCurrentDisk Then ChDir(CurrPath);
 End
  Else
 Begin
  GetDir(0,Dir);
  WriteLn(Dir);
 End;
End;

{ CHCP [page] : page de codes du processus (une des pages preparees par
  CODEPAGE= dans CONFIG.SYS) }
Procedure CHCPCommand;
Var
 Err:Word;
 N,R,Got,K:LongInt;
 Tab:Array[0..7]of LongInt;
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  WriteLn('CHCP   Cette commande permet de fixer ou de demander la page de codes.');
  WriteLn;
  WriteLn('Syntaxe:');
  WriteLn;
  WriteLn('CHCP [/?] [code]');
  WriteLn;
  WriteLn('  /?     Ce parametre permet d''afficher l''aide sur cette commande');
  WriteLn(' code    Ce parametre permet d''indiquer la page de code (une page');
  WriteLn('         pr'#130'par'#130'e par CODEPAGE= dans CONFIG.SYS)');
 End
  Else
 If FirstParam<>''Then Begin
  Val(FirstParam,N,Err);
  If Err=0Then Begin
   R:=DosSetProcessCp(N);
   If R<>0Then
    WriteLn('SYS1023: La page de codes ',N,' n''est pas pr'#130'par'#130'e pour le syst'#138'me.');
  End
   Else
  WriteLn('SYS1003: Code de page invalide.');
 End
  Else
 Begin
  Got:=0;
  For K:=0 to 7 do Tab[K]:=0;
  If DosQueryCp(SizeOf(Tab),LongInt(@Tab),LongInt(@Got))<>0Then
   WriteLn('Page de code active inconnue')
  Else
   WriteLn('Page de codes active : ',Tab[0]);
 End;
End;

Procedure CLSCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Clear the video display and move the cursor to the upper left');
    WriteLn;
    WriteLn('Format:   CLS [/?]');
   End;
   Else Begin
    WriteLn('CLS   Cette commande permet d''effacer l''Çcran.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('CLS [/?]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  ClrScr;
 End;
End;

{ Le chemin designe-t-il un repertoire existant (racine comprise) ? }
Function IsDirPath(S:String):Boolean;
Var
 Info:SearchRec;
Begin
 IsDirPath:=False;
 If S=''Then Exit;
 If(Pos('*',S)>0)or(Pos('?',S)>0)Then Exit;
 If(S[Length(S)]='\')or((Length(S)=2)and(S[2]=':'))Then Begin
  IsDirPath:=True;
  Exit;
 End;
 FindFirst(S,AnyFile,Info);
 If DosError=0Then IsDirPath:=(Info.Attr and Directory)=Directory;
End;

{ Repertoire d'un chemin (avec la barre finale) }
Function DirPart(S:String):String;
Var
 I:Integer;
Begin
 DirPart:='';
 For I:=Length(S)downto 1do If(S[I]='\')or(S[I]=':')Then Begin
  DirPart:=Copy(S,1,I);
  Exit;
 End;
End;

{ ---------------------------------------------------------------------
  Descriptions des fichiers (demande 294 : DESCRIBE de 4DOS)
  Comme 4DOS, la description d'un fichier est gardee dans le fichier
  cache DESCRIPT.ION de son repertoire, une ligne par fichier :
  "NOM description" (le nom entre guillemets s'il contient des espaces).
  DESCRIBE les cree, les change et les supprime ; DIR les affiche a
  droite de la date ; COPY recopie la description avec le fichier, REN
  la fait suivre au nouveau nom et DEL (ERASE) la retire. Quand la
  derniere description d'un repertoire est retiree, DESCRIPT.ION est
  efface. Les lignes d'un DESCRIPT.ION sont lues sur le tas (DescL, une
  chaine par ligne, majuscules et minuscules confondues pour les noms) ;
  une seule liste a la fois, celle du repertoire DescDir. Ces routines
  n'appellent pas FindFirst : elles peuvent servir pendant une recherche
  (le runtime d'OS2PC n'en fait qu'une a la fois).
  --------------------------------------------------------------------- }
Const
 DescMax=1024;         { lignes d'un DESCRIPT.ION gardees }
 DescLen=200;          { longueur maximale d'une description }
 DescFName='DESCRIPT.ION';
Type
 PDescLine=^String;
Var
 DescN:LongInt;
 DescL:Array[1..DescMax]of PDescLine;
 DescDir:String;       { repertoire de la liste (complet, \ final, majuscules) }
 DescDirty:Boolean;    { liste changee depuis la lecture }

Procedure DescFree;
Var
 K:LongInt;
Begin
 For K:=1 to DescN do FreeMem(DescL[K],Length(DescL[K]^)+1);
 DescN:=0;DescDir:='';DescDirty:=False;
End;

{ repertoire complet du fichier Path (avec \ final, en majuscules) }
Function DescDirOf(Const Path:String):String;Begin
 DescDirOf:=StrToUpper(DirPart(FExpand(Path)));
End;

{ nom du fichier de Path (sans le repertoire) }
Function DescBase(Const Path:String):String;Begin
 DescBase:=Copy(Path,Length(DirPart(Path))+1,255);
End;

{ nom d'une ligne de DESCRIPT.ION (entre guillemets ou jusqu'a l'espace)
  et, dans Rest, sa description }
Function DescLineName(Const L:String;Var Rest:String):String;
Var
 K:LongInt;
Begin
 K:=1;
 If(L<>'')and(L[1]='"')Then Begin
  K:=2;
  While(K<=Length(L))and(L[K]<>'"')do Inc(K);
  DescLineName:=Copy(L,2,K-2);
  Inc(K);
 End
  Else
 Begin
  While(K<=Length(L))and Not(L[K]in CsBlank)do Inc(K);
  DescLineName:=Copy(L,1,K-1);
 End;
 While(K<=Length(L))and(L[K]in CsBlank)do Inc(K);
 Rest:=Copy(L,K,255);
End;

{ lire le DESCRIPT.ION du repertoire Dir (forme de DescDirOf) ; liste
  vide s'il n'existe pas }
Procedure DescLoad(Const Dir:String);
Var
 F:Text;
 L:String;
 E:Integer;
Begin
 DescFree;
 DescDir:=Dir;
 Assign(F,Dir+DescFName);
 {$I-}Reset(F);{$I+}
 E:=IoResult;
 If E<>0Then Exit;
 {$I-}
 While Not EOF(F)and(DescN<DescMax)do Begin
  ReadLn(F,L);
  If IoResult<>0Then Break;
  L:=TrimR(L);
  If L<>''Then Begin
   Inc(DescN);
   GetMem(DescL[DescN],Length(L)+1);
   DescL[DescN]^:=L;
  End;
 End;
 Close(F);
 {$I+}
 If IoResult<>0Then;
End;

{ ligne du fichier Name dans la liste (0 : aucune) }
Function DescFind(Const Name:String):LongInt;
Var
 K:LongInt;
 U,R:String;
Begin
 DescFind:=0;
 U:=StrToUpper(Name);
 For K:=1 to DescN do
  If StrToUpper(DescLineName(DescL[K]^,R))=U Then Begin
   DescFind:=K;
   Exit;
  End;
End;

Function DescGet(Const Name:String):String;
Var
 K:LongInt;
 R:String;
Begin
 DescGet:='';
 K:=DescFind(Name);
 If K>0Then Begin
  DescLineName(DescL[K]^,R);
  DescGet:=R;
 End;
End;

{ description Text du fichier Name dans la liste (Text vide : retiree) }
Procedure DescPut(Const Name,Text:String);
Var
 K,I:LongInt;
 L:String;
Begin
 K:=DescFind(Name);
 If Text=''Then Begin
  If K>0Then Begin
   FreeMem(DescL[K],Length(DescL[K]^)+1);
   For I:=K to DescN-1 do DescL[I]:=DescL[I+1];
   Dec(DescN);
   DescDirty:=True;
  End;
  Exit;
 End;
 If Pos(' ',Name)>0Then L:='"'+Name+'" '
                   Else L:=Name+' ';
 L:=L+Copy(Text,1,DescLen);
 If K>0Then FreeMem(DescL[K],Length(DescL[K]^)+1)
  Else
 Begin
  If DescN>=DescMax Then Exit;
  Inc(DescN);
  K:=DescN;
 End;
 GetMem(DescL[K],Length(L)+1);
 DescL[K]^:=L;
 DescDirty:=True;
End;

{ ecrire la liste dans le DESCRIPT.ION de DescDir (cache) ; liste vide :
  le fichier est efface. Rend le code d'erreur (0 : reussi). }
Function DescSave:Integer;
Var
 F:Text;
 K:LongInt;
 E:Integer;
Begin
 DescSave:=0;
 If DescDir=''Then Exit;
 Assign(F,DescDir+DescFName);
  { un fichier cache ou en lecture seule ne se remplace pas partout }
 SetFAttr(F,0);
 If DescN=0Then Begin
  {$I-}Erase(F);{$I+}
  E:=IoResult;
  If(E=2)or(E=3)Then E:=0;
  DescSave:=E;
  DescDirty:=False;
  Exit;
 End;
 {$I-}Rewrite(F);{$I+}
 E:=IoResult;
  { la disquette A: (lecture seule) refuse la creation par "fichier
    introuvable" : le message dit alors que le disque est protege }
 If E=2Then E:=19;
 If E<>0Then Begin
  DescSave:=E;
  Exit;
 End;
 {$I-}
 For K:=1 to DescN do If E=0Then Begin
  WriteLn(F,DescL[K]^);
  E:=IoResult;
 End;
 Close(F);
 If E=0Then E:=IoResult
       Else If IoResult<>0Then;
 {$I+}
 SetFAttr(F,Hidden);
 DescSave:=E;
 DescDirty:=False;
End;

{ description du fichier Path ('' : aucune) }
Function DescOfFile(Const Path:String):String;Begin
 DescLoad(DescDirOf(Path));
 DescOfFile:=DescGet(DescBase(Path));
End;

{ changer (Text vide : retirer) la description du fichier Path ; rend le
  code d'erreur de l'ecriture de DESCRIPT.ION (0 : reussi ou rien a
  changer) }
Function DescSetFile(Const Path,Text:String):Integer;Begin
 DescLoad(DescDirOf(Path));
 DescPut(DescBase(Path),Text);
 If DescDirty Then DescSetFile:=DescSave
              Else DescSetFile:=0;
End;

{ COPY et REN : la description de Src va a Dst (Move : retiree de Src) ;
  les erreurs sont ignorees (volume en lecture seule...) }
Procedure DescFollow(Const Src,Dst:String;Move:Boolean);
Var
 D:String;
Begin
 D:=DescOfFile(Src);
 If D=''Then Exit;
 If(Move)Then If DescSetFile(Src,'')<>0Then;
 If DescSetFile(Dst,D)<>0Then;
End;

Procedure CopyCommand;
Var
 P:Byte;
 ShowProgression:Boolean;
 F:File;
 CurrParam,Source,Target,T:String;
 Info:SearchRec;
 N:Integer;
 TDir:Boolean;
Begin
 P:=0;
 ShowProgression:=False;
 Source:='';
 Target:='';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Copy data between disks, directories or files.');
     WriteLn;
     WriteLn('Format:   COPY [/?] [/P] source destination');
     Exit;
    End;
    Else Begin
     WriteLn('COPY   Cette commande permet d''effacer la copie de fichier vers un autre emplacement.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('COPY [/?] [/P] source destination');
     WriteLn;
     WriteLn('    /?       Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('    /P       Ce parametre permet d''afficher la progression de la copie');
     WriteLn('source       Ce parametre permet d''indiquer le fichier source');
     WriteLn('destination  Ce parametre permet d''indiquer le fichier destination');
     Exit;
    End;
   End;
  End
   Else
  If(CurrParam='/P')or(CurrParam='/p')Then ShowProgression:=True
   Else
  If CurrParam<>''Then
  Begin
   If Source=''Then Source:=CurrParam
               Else Target:=CurrParam;
  End;
  If P>9Then Break;
 Until CurrParam='';
 If(Source='')or(Target='')Then Begin
  WriteLn('La source et la destination sont requises');
 End
  Else
 Begin
  { source avec jokers : chaque fichier ; destination repertoire : meme nom }
  If(Pos('*',Source)>0)or(Pos('?',Source)>0)Then Begin
   N:=0;
   { avant la recherche : FindFirst n'a qu'une recherche a la fois }
   TDir:=IsDirPath(Target);
   FindFirst(Source,ReadOnly+Archive+Hidden+SysFile,Info);
   While DosError=0do Begin
     { demande 294 : DESCRIPT.ION n'est pas copie en bloc : la description
       de chaque fichier copie le suit (DescFollow) }
    If((Info.Attr and Directory)=0)and(StrToUpper(Info.Name)<>DescFName)Then Begin
     If TDir Then Begin
      If Target[Length(Target)]='\'Then T:=Target+Info.Name
                                    Else T:=Target+'\'+Info.Name;
     End
      Else
     T:=Target;
     WriteLn(DirPart(Source)+Info.Name);
     If CopyFile(DirPart(Source)+Info.Name,T,ShowProgression)Then Begin
      Inc(N);
      DescFollow(DirPart(Source)+Info.Name,T,False);
     End;
    End;
    FindNext(Info);
   End;
   WriteLn(N,' fichier(s) copie(s)');
  End
   Else
  Begin
   If IsDirPath(Target)Then Begin
    T:=Source;
    While(Pos('\',T)>0)do T:=Copy(T,Pos('\',T)+1,255);
    If Pos(':',T)>0Then T:=Copy(T,Pos(':',T)+1,255);
    If Target[Length(Target)]='\'Then Target:=Target+T
                                  Else Target:=Target+'\'+T;
   End;
   If CopyFile(Source,Target,ShowProgression)Then Begin
    DescFollow(Source,Target,False);
    WriteLn('1 fichier copie');
   End
    Else
   WriteLn('Echec de copie de fichier');
  End;
 End;
End;

Procedure CTTYCommand;Forward;   { demande 297 : plus bas, avec DESCRIBE }

Procedure DateCommand;
Var
 FirstParam:String;
 Year,Month,Day,DayOfMonth:Word;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display and optionnally change the system date.');
    WriteLn;
    WriteLn('Format:   DATE [/?]');
   End;
   Else Begin
    WriteLn('DATE   Cette commande permet de fixer ou de demander la date du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('DATE [/?]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  GetDate(Year,Month,Day,DayOfMonth);
  If(Pipe)Then WriteLn(PipeFile,'La date du jour est ',Year:4,'-',PadZeroLeft(Month,2),'-',PadZeroLeft(Day,2))
          Else WriteLn('La date du jour est ',Year:4,'-',PadZeroLeft(Month,2),'-',PadZeroLeft(Day,2));
 End;
End;

{ DEL et ERASE : un fichier, ou un masque avec * et ? : tous les fichiers
  qui y correspondent (pas les repertoires), selon les regles d'OS/2 du
  systeme de fichiers ("*." et "A*." : noms sans extension, "*.*" : tout,
  "?" : un caractere ou aucun en fin de nom). "*.*" (ou "*") demande
  confirmation, comme CMD.EXE d'OS/2. Les fichiers sont supprimes un par
  un en recommencant la recherche (une suppression peut changer l'ordre
  des entrees) ; un fichier qui ne peut pas l'etre (lecture seule) est
  passe la fois suivante (Skip). }
Procedure EraseParam(CurrParam:String);
Var
 F:File;
 Info:SearchRec;
 Err:Word;
 N,Skip,K:Integer;
 Name:String;
 C:Char;
 Found:Boolean;
Begin
 If(Pos('*',CurrParam)=0)and(Pos('?',CurrParam)=0)Then Begin
  {$I-}Assign(F,CurrParam);
  Erase(F);
  {$I+}
  Err:=IoResult;
  If Err=0Then Begin
    { demande 294 : la description du fichier est retiree }
   If DescSetFile(CurrParam,'')<>0Then;
   WriteLn('1 fichier de supprime');
  End
   Else
  WriteLn(GetErrorMessage(Err));
  Exit;
 End;
 Name:=Copy(CurrParam,Length(DirPart(CurrParam))+1,255);
 If(Name='*.*')or(Name='*')Then Begin
  Write('Tous les fichiers du r'#130'pertoire seront supprim'#130's. Continuer (O/N) ? ');
  C:=UpCase(ReadKey);
  WriteLn(C);
  If(C<>'O')and(C<>'Y')Then Exit;
 End;
 N:=0;Skip:=0;
 Repeat
  Found:=False;
  K:=0;
  FindFirst(CurrParam,ReadOnly+Archive+Hidden+SysFile,Info);
  While(DosError=0)and Not(Found)do Begin
    { demande 294 : DESCRIPT.ION reste ; les descriptions des fichiers
      supprimes en sont retirees (efface quand il n'en reste aucune) }
   If((Info.Attr and(Directory or VolumeID))=0)and(StrToUpper(Info.Name)<>DescFName)Then Begin
    If K>=Skip Then Found:=True
               Else Inc(K);
   End;
   If Not(Found)Then FindNext(Info);
  End;
  If(Found)Then Begin
   Name:=DirPart(CurrParam)+Info.Name;
   {$I-}Assign(F,Name);
   Erase(F);
   {$I+}
   Err:=IoResult;
   If Err=0Then Begin
    Inc(N);
    If DescSetFile(Name,'')<>0Then;
   End
    Else
   Begin
    WriteLn(Name,' : ',GetErrorMessage(Err));
    Inc(Skip);
   End;
  End;
 Until Not(Found)or(Skip>200);
 If(N=0)and(Skip=0)Then WriteLn('Fichier introuvable : ',CurrParam)
                   Else WriteLn(N,' fichier(s) supprim'#130'(s)');
End;

Procedure DeleteCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Erase one file');
     WriteLn;
     WriteLn('Format:   DEL [/?] file');
     Exit;
    End;
    Else Begin
     WriteLn('DEL   Cette commande permet d''effectuer la suppression de fichier sur un unitÇ de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('DEL [/?] fichier');
     WriteLn;
     WriteLn('    /?    Ce paramätre permet d''afficher l''aide sur cette commande');
     WriteLn(' fichier  Ce paramätre permet d''indiquer le nom du fichier a supprimer.');
     Exit;
    End;
   End;
  End;
  EraseParam(CurrParam);
  If P>9Then Break;
 Until CurrParam='';
End;

{ DIR (demande 236, corrige) : /W et /2 terminent chaque rangee de noms
  (WriteLn apres la derniere colonne, et apres une derniere rangee
  incomplete : l'invite ou la sortie suivante ne se colle plus a la fin ;
  les espaces d'une colonne ne sont ecrits qu'avant la colonne suivante :
  pas d'espaces en fin de ligne, une rangee ne fait jamais 80 caracteres
  et ne donne pas de ligne vide en plus dans une fenetre de 80 colonnes ;
  dans un fichier (DIR /W > F), une ligne par rangee au lieu d'une seule
  ligne) ; le resume compte toutes les entrees, mais n'additionne plus
  la taille des repertoires ; un parametre /x inconnu (/A, /O, /N... du
  CMD.EXE d'OS/2) est ignore au lieu d'etre pris pour un nom de fichier ;
  /B n'ecrit que les noms, un par
  ligne, sans . ni .., sans en-tete ni resume (comme le CMD.EXE d'OS/2),
  et avec /S le chemin complet de chaque fichier ; /S parcourt aussi les
  sous-repertoires (un titre " Repertoire de ..." par repertoire qui a
  des fichiers, totaux a la fin) ; /L ecrit les noms en minuscules ; /P
  compte les lignes ecrites (et non plus les noms) et ne s'arrete pas
  quand la sortie va dans un fichier ou un tube. }
Const
 DirW=16;              { largeur d'une colonne de DIR /W (5 colonnes) }
 DirNW=5;
 Dir2W=40;             { DIR /2 : 2 colonnes de 40 caracteres }

Var
 DirBrief,DirSub,DirLower,DirPause,DirWide,DirTwo:Boolean;
 DirAll:Boolean;       { /A : DESCRIPT.ION (cache) aussi montre (demande 294) }
 DirRows:LongInt;      { lignes ecrites depuis la derniere pause (/P) }
 DirStop:Boolean;      { Echap a la pause ou Ctrl+C : fin de DIR }
 DirCol:LongInt;       { colonne courante de /W ou /2 (0 : debut de rangee) }
 DirPadN:LongInt;      { espaces a ecrire avant la colonne suivante }
 DirFiles,DirBytes:LongInt;
 DirMask:String;       { masque des fichiers (*.*, *.PAS...) }

{ fin d'une ligne de DIR, avec la pause de /P (fenetre seulement) }
Procedure DirEol;
Var
 C:Char;
Begin
 WriteLn;
 If(DirPause)and Not(RedirOn)Then Begin
  Inc(DirRows);
  If DirRows>=Hi(WindMax)-Hi(WindMin)Then Begin
   Write('Presse une touche pour continuer...');
   C:=ReadKey;
   If C=#0Then C:=ReadKey;
   Write(#13,'':36,#13);
   DirRows:=0;
   If C=#27Then DirStop:=True;
  End;
 End;
End;

{ rangee de /W ou /2 commencee : la terminer }
Procedure DirFlushRow;Begin
 If DirCol>0Then Begin
  DirCol:=0;
  DirEol;
 End;
End;

Function DirName(Const N:String):String;
Var
 S:String;
 I:Integer;
Begin
 S:=N;
 If DirLower Then For I:=1 to Length(S)do
  If S[I]in CsUpper Then S[I]:=Chr(Ord(S[I])+32);
 DirName:=S;
End;

{ date et heure d'un fichier : AAAA-MM-JJ HH:MM (heure sans zero en tete),
  chiffres poses directement dans la chaine (sans Str ni concatenation) }
Function DirDate(L:LongInt):String;
Var
 T:DateTime;
 S:String;
 Y:LongInt;
Begin
 UnpackTime(L,T);
 S:='0000-00-00 00:00';
 Y:=T.Year;
 S[1]:=Chr(48+(Y Div 1000)Mod 10);S[2]:=Chr(48+(Y Div 100)Mod 10);
 S[3]:=Chr(48+(Y Div 10)Mod 10);S[4]:=Chr(48+Y Mod 10);
 S[6]:=Chr(48+(T.Month Div 10)Mod 10);S[7]:=Chr(48+T.Month Mod 10);
 S[9]:=Chr(48+(T.Day Div 10)Mod 10);S[10]:=Chr(48+T.Day Mod 10);
 If T.Hour>=10 Then S[12]:=Chr(48+(T.Hour Div 10)Mod 10) Else S[12]:=' ';
 S[13]:=Chr(48+T.Hour Mod 10);
 S[15]:=Chr(48+(T.Min Div 10)Mod 10);S[16]:=Chr(48+T.Min Mod 10);
 DirDate:=S;
End;

{ un fichier ou un repertoire trouve dans Dir (Dir finit par \ ou est vide) }
Procedure DirEntry(Const Dir:String;Var Info:SearchRec);
Var
 S:String;
 IsDir:Boolean;
 W:LongInt;
Begin
 IsDir:=(Info.Attr and Directory)=Directory;
  { demande 294 : le fichier des descriptions est cache, comme sous 4DOS }
 If Not(DirAll)and Not(IsDir)and(StrToUpper(Info.Name)=DescFName)Then Exit;
 If DirBrief Then Begin
  If IsDir and((Info.Name='.')or(Info.Name='..'))Then Exit;
  If DirSub Then Write(DirName(Dir+Info.Name))
            Else Write(DirName(Info.Name));
  DirEol;
  Exit;
 End;
 If DirWide or DirTwo Then Begin
  If DirWide Then S:=DirName(Info.Name)
   Else
  Begin
   If IsDir Then S:=PadRight('<DIR>',9)
            Else Str(Info.Size:9,S);
   S:=PadRight(DirName(Info.Name),13)+S+' '+DirDate(Info.Time);
  End;
   { les espaces de la colonne precedente seulement avant le nom suivant :
     pas d'espaces en fin de ligne }
  If DirCol>0Then Write('':DirPadN);
  Write(S);
  If DirWide Then DirPadN:=DirW-Length(S)
             Else DirPadN:=Dir2W-Length(S);
  If DirPadN<1Then DirPadN:=1;
  Inc(DirCol);
  If((DirWide)and(DirCol>=DirNW))or((DirTwo)and(DirCol>=2))Then Begin
   DirCol:=0;
   DirEol;
  End;
  Exit;
 End;
 If IsDir Then S:=PadRight('<DIR>',15)
          Else Str(Info.Size:15,S);
 Write(PadRight(DirName(Info.Name),13),S,' ',DirDate(Info.Time));
  { demande 294 : la description (DESCRIBE) a droite de la date, coupee a
    la largeur de la fenetre (comme 4DOS) }
 If DescN>0Then Begin
  S:=DescGet(Info.Name);
  If S<>''Then Begin
   W:=Lo(WindMax)-Lo(WindMin)-46;
   If W>=8Then Write(' ',Copy(S,1,W));
  End;
 End;
 DirEol;
End;

{ sous-repertoires en attente de /S : une pile de noms sur le tas (le
  runtime d'OS2PC ne fait qu'une recherche FindFirst a la fois : les noms
  d'un repertoire sont releves avant de descendre dans le premier) }
Type
 PDirName=^String;
Var
 DirStk:Array[1..1024]of PDirName;
 DirTop:Integer;

Procedure DirPush(Const N:String);Begin
 If DirTop>=1024 Then Exit;
 Inc(DirTop);
 GetMem(DirStk[DirTop],Length(N)+1);
 DirStk[DirTop]^:=N;
End;

Function DirPop:String;Begin
 DirPop:=DirStk[DirTop]^;
 FreeMem(DirStk[DirTop],Length(DirStk[DirTop]^)+1);
 Dec(DirTop);
End;

{ titre d'un repertoire de /S : sans la barre finale (sauf a la racine) }
Function DirTitle(Const Dir:String):String;Begin
 If(Length(Dir)>3)and(Dir[Length(Dir)]='\')Then DirTitle:=Copy(Dir,1,Length(Dir)-1)
                                           Else DirTitle:=Dir;
End;

{ les fichiers de Dir (avec \ a la fin, ou vide) qui vont avec DirMask,
  puis, avec /S, ses sous-repertoires }
Procedure DirScan(Const Dir:String);
Var
 Info:SearchRec;
 N,Base,K:LongInt;
 Sub:String;
 Tmp:PDirName;
Begin
 N:=0;
  { demande 294 : descriptions du repertoire, lues avant la recherche }
 If Not(DirBrief or DirWide or DirTwo)Then DescLoad(DescDirOf(Dir+'X'))
                                     Else DescFree;
 FindFirst(Dir+DirMask,AnyFile,Info);
 While(DosError=0)and Not(DirStop)do Begin
  If UserBreak Then Begin
   DirStop:=True;
   Break;
  End;
   { demande 294 : DESCRIPT.ION (cache) ni montre ni compte, sauf /A }
  If Not(DirAll)and((Info.Attr and Directory)=0)and(StrToUpper(Info.Name)=DescFName)Then Begin
   FindNext(Info);
   Continue;
  End;
   { /S sans /B : titre du repertoire avant son premier fichier }
  If(N=0)and(DirSub)and Not(DirBrief)Then Begin
   Write(' R'#130'pertoire de ',DirTitle(Dir));
   DirEol;
   If Not DirStop Then DirEol;
  End;
  Inc(N);
  DirEntry(Dir,Info);
   { toutes les entrees sont comptees (comme avant) ; la taille d'un
     repertoire (etendue du repertoire du CD) n'est plus ajoutee }
  Inc(DirFiles);
  If(Info.Attr and Directory)=0Then Inc(DirBytes,Info.Size);
  FindNext(Info);
 End;
 FindClose(Info);
 If(N>0)and Not(DirStop)Then Begin
  If DirWide or DirTwo Then DirFlushRow;
  If(DirSub)and Not(DirBrief)and Not(DirStop)Then DirEol;
 End;
 If Not(DirSub)or(DirStop)Then Exit;
 Base:=DirTop;
 FindFirst(Dir+'*.*',Directory,Info);
 While DosError=0 do Begin
  If((Info.Attr and Directory)=Directory)and(Info.Name<>'.')and(Info.Name<>'..')and(Info.Name<>'')Then
   DirPush(Info.Name);
  FindNext(Info);
 End;
 FindClose(Info);
  { dans l'ordre trouve : la pile est lue a l'envers, d'ou l'echange }
 K:=Base+1;N:=DirTop;
 While K<N do Begin
  Tmp:=DirStk[K];DirStk[K]:=DirStk[N];DirStk[N]:=Tmp;
  Inc(K);Dec(N);
 End;
 While DirTop>Base do Begin
  Sub:=Dir+DirPop+'\';
  If Not DirStop Then DirScan(Sub);
 End;
End;

Procedure DirCommand;
Var
 P:Byte;
 CurrParam,ShowDir,CurrLabel,Dir:String;
 CurrDrive:Char;
 DirFsb:Array[0..7]of LongInt;
Begin
 DirBrief:=False;DirSub:=False;DirLower:=False;DirPause:=False;
 DirWide:=False;DirTwo:=False;DirAll:=False;
 P:=0;
 ShowDir:='*.*';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If Length(CurrParam)=0Then Break;
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Display information about files and subdirectories.');
     WriteLn;
     WriteLn('Format:   DIR [/?] [/2|/W] [/A] [/B] [/L] [/P] [/S] [path]');
     Exit;
    End;
    Else Begin
     WriteLn('DIR   Cette commande permet d''afficher le contenu d''un r'#130'pertoire dans l''unit'#130' de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('DIR [/?] [/2|/W] [/A] [/B] [/L] [/P] [/S] [chemin]');
     WriteLn;
     WriteLn(' /?   Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn(' /2   Ce parametre permet d''afficher sur 2 colonnes');
     WriteLn(' /A   Ce parametre montre aussi DESCRIPT.ION (descriptions de DESCRIBE)');
     WriteLn(' /B   Ce parametre n''affiche que les noms, un par ligne (sans en-t'#136'te ni r'#130'sum'#130')');
     WriteLn(' /L   Ce parametre affiche les noms en minuscules');
     WriteLN(' /P   Ce parametre affiche une pause apres l''affichage d''une page pleine');
     WriteLn(' /S   Ce parametre parcourt aussi les sous-r'#130'pertoires (/B /S : chemins complets)');
     WriteLn(' /W   Ce parametre affiche seulement les fichiers sur plein de colonnes');
     Exit;
    End;
   End;
  End
   Else
  If CurrParam='/2'Then DirTwo:=True Else
  If(CurrParam='/B')or(CurrParam='/b')Then DirBrief:=True Else
  If(CurrParam='/L')or(CurrParam='/l')Then DirLower:=True Else
  If(CurrParam='/P')or(CurrParam='/p')Then DirPause:=True Else
  If(CurrParam='/S')or(CurrParam='/s')Then DirSub:=True Else
  If(CurrParam='/W')or(CurrParam='/w')Then DirWide:=True Else
  If(Copy(CurrParam,1,2)='/A')or(Copy(CurrParam,1,2)='/a')Then DirAll:=True Else
   { une option inconnue (/A, /O... du CMD.EXE d'OS/2) est ignoree }
  If CurrParam[1]<>'/'Then ShowDir:=CurrParam;
  If P>99Then Break;
 Until CurrParam='';
  { /B l'emporte sur /W et /2 (comme CMD.EXE) ; /W sur /2 }
 If DirBrief Then Begin DirWide:=False;DirTwo:=False;End;
 If DirWide Then DirTwo:=False;
 { repertoire sans masque : son contenu }
 If IsDirPath(ShowDir)Then Begin
  If ShowDir[Length(ShowDir)]='\'Then ShowDir:=ShowDir+'*.*'
                                  Else ShowDir:=ShowDir+'\*.*';
 End;
 Dir:=DirPart(ShowDir);
 DirMask:=Copy(ShowDir,Length(Dir)+1,255);
 If DirMask=''Then DirMask:='*.*';
  { /S : chemins complets (titres et /B /S) }
 If DirSub Then Begin
  Dir:=FExpand(Dir+'X');
  Dir:=DirPart(Dir);
 End;
 CurrDrive:=Path2Drive(ShowDir);
 {$IFDEF OS2PC}
  { Corrige : unite presente mais pas prete (lecteur A: sans disquette,
    CD sans disque) : DIR affichait un volume vide, 0 fichier et
    -1 octet(s) de libre. DosQueryFSInfo niveau 1 rend maintenant
    ERROR_NOT_READY (21) ; message d'OS/2 et ERRORLEVEL 1. }
 For P:=0 to 7 do DirFsb[P]:=0;
 If DosQueryFSInfoL(Byte(CurrDrive)-64,1,LongInt(@DirFsb),18)=21Then Begin
  WriteLn('SYS0021: L''unit'#130' '+CurrDrive+': n''est pas pr'#136'te.');
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 {$ENDIF}
 DirRows:=0;DirStop:=False;DirCol:=0;DirFiles:=0;DirBytes:=0;DirTop:=0;
 KKbdCtl(11,1);
 If Not(DirBrief or DirWide or DirTwo)Then Begin
  CurrLabel:=GetDiskLabel(Byte(CurrDrive)-64);
  Write('Le volume de l''unite '+CurrDrive+' est '+CurrLabel);
  DirEol;
  If Not DirStop Then DirEol;
 End;
 If Not DirStop Then DirScan(Dir);
 While DirTop>0 do DirPop;
 DescFree;
 If DirStop Then Exit;
 If Not(DirBrief or DirWide or DirTwo)Then Begin
  If DirSub Then WriteLn(' Total des fichiers :');
  WriteLn(' Les ',DirFiles,' fichier(s) utilisent ',DirBytes,' octet(s)');
  WriteLn(DiskFree(Byte(CurrDrive)-64):10,' octet(s) de libre');
 End;
End;


Procedure EchoCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display a message, enable or disable batch file or command-line');
    WriteLn(' ':10,'echoing, or display the echo status.');
    WriteLn;
    WriteLn('Format:   ECHO [ON | OFF | message]');
   End;
   Else Begin
    WriteLn('ECHO   Cette commande permet d''activer ou desactiver le prompt de commande ',
            'ou d''afficher un message sur le console du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('ECHO [/?] message');
    WriteLn('ECHO [OFF|ON]');
    WriteLn;
    WriteLn('       /?  Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn('  message  Ce parametre permet d''afficher un message');
    WriteLn('      OFF  Ce parametre permet de desactiver le prompt.');
    WriteLn('       ON  Ce parametre permet d''activer le prompt.');
   End;
  End;
 End
  Else
 If ParamList='.'Then WriteLn Else
 If StrToUpper(ParamList)='OFF'Then Echo:=False Else
 If StrToUpper(ParamList)='ON'Then Echo:=True
                              Else WriteLn(ParamList);
End;

Procedure EraseCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Erase one file');
     WriteLn;
     WriteLn('Format:   ERASE [/?] file');
     Exit;
    End;
    Else Begin
     WriteLn('ERASE   Cette commande permet d''effectuer la suppression de fichier sur un unitÇ de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('ERASE [/?] fichier');
     WriteLn;
     WriteLn('      /?    Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('  fichier   Ce parametre permet d''indiquer le nom du fichier a supprimer.');
     Exit;
    End;
   End;
  End;
  EraseParam(CurrParam);
  If P>9Then Break;
 Until CurrParam='';
End;

Function ExitCommand:Boolean;
Var
 FirstParam:String;
 N,Err:Integer;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Return from CMD.');
    WriteLn;
    WriteLn('Format:   EXIT [value]');
   End;
   Else Begin
    WriteLn('EXIT  Cette commande permet de quitter l''interpreteur de commande.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('EXIT [/?] [CodeSortie]');
    WriteLn;
    WriteLn(' CodeSortie   Ce parametre permet d''indiquer le code de sortie a ',
                           'retourner a l''application parent');
    WriteLn('        /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
  ExitCommand:=False;
 End
  Else
 If Length(FirstParam)>0Then Begin
  Val(FirstParam,N,Err);
  Halt(N);
  ExitCommand:=True;
 End
  Else
 ExitCommand:=True;
End;

{ Executer une commande depuis IF, FOR ou LOADHIGH }
Procedure RunNested(S:String);
Begin
 Inc(Nested);
  { demande 233 : un alias est remplace par sa valeur (IF ... EXCEL) }
 RunSeg(S,False);
 Dec(Nested);
End;

{ un fichier (ou un repertoire) correspond-il a Name (* et ? acceptes) }
Function ExistMatch(Name:String):Boolean;
Var
 Info:SearchRec;
Begin
 ExistMatch:=False;
 If Name=''Then Exit;
 FindFirst(Name,AnyFile,Info);
 While DosError=0 do Begin
  If(Info.Name<>'.')and(Info.Name<>'..')Then Begin
   ExistMatch:=True;
   Exit;
  End;
  FindNext(Info);
 End;
End;

Procedure SyntaxError;Begin
 WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
End;

{ FOR %%v IN (groupe) DO commande ; %%v est devenu %v (BatSubst) dans un
  fichier de commandes, %v sur la ligne de commande }
Procedure ForCommand;
Var
 S,U,V,SetS,Cmd,W,Dir,L:String;
 I,K,P:Integer;
 Info:SearchRec;
Begin
 S:=TrimL(ParamList);
 If S='/?'Then Begin
  WriteLn('FOR       Cette commande permet d''ex'#130'cuter une commande pour chaque '#130'l'#130'ment');
  WriteLn('          d''un groupe (fichiers avec * et ?).');
  WriteLn;
  WriteLn('Syntaxe : FOR %%variable IN (groupe) DO commande [param'#138'tres]');
  WriteLn('          FOR %variable IN (groupe) DO commande [param'#138'tres]');
  WriteLn;
  WriteLn('  %%variable   dans un fichier de commandes (une lettre)');
  WriteLn('  %variable    sur la ligne de commande');
  WriteLn('  (groupe)     mots s'#130'par'#130's par des espaces, des virgules ou des');
  WriteLn('               points-virgules ; *.TXT donne les fichiers .TXT');
  WriteLn('Exemple : FOR %F IN (*.CMD *.BAT) DO TYPE %F');
  Exit;
 End;
 { variable : %x ou %%x (la forme %% tapee sur la ligne de commande) }
 If(Length(S)>=2)and(S[1]='%')and(S[2]='%')Then Delete(S,1,1);
 If(Length(S)<3)or(S[1]<>'%')or(S[3]<>' ')Then Begin
  SyntaxError;
  Exit;
 End;
 V:=Copy(S,1,2);
 S:=TrimL(Copy(S,4,255));
 U:=StrToUpper(S);
 If(Copy(U,1,2)<>'IN')Then Begin
  SyntaxError;
  Exit;
 End;
 S:=TrimL(Copy(S,3,255));
 If(S='')or(S[1]<>'(')or(Pos(')',S)=0)Then Begin
  SyntaxError;
  Exit;
 End;
 P:=Pos(')',S);
 SetS:=Copy(S,2,P-2);
 S:=TrimL(Copy(S,P+1,255));
 U:=StrToUpper(S);
 If(Copy(U,1,3)<>'DO ')Then Begin
  SyntaxError;
  Exit;
 End;
 Cmd:=TrimL(Copy(S,4,255));
 If Cmd=''Then Begin
  SyntaxError;
  Exit;
 End;
 { elements du groupe : les fichiers sont trouves avant d'executer }
 ForN:=0;
 While SetS<>''do Begin
  While(SetS<>'')and(SetS[1]in CsSep)do Delete(SetS,1,1);
  If SetS=''Then Break;
  W:='';
  While(SetS<>'')and Not(SetS[1]in CsSep)do Begin
   W:=W+SetS[1];
   Delete(SetS,1,1);
  End;
  If(Pos('*',W)>0)or(Pos('?',W)>0)Then Begin
   Dir:='';
   For K:=1 to Length(W)do If W[K]in CsDirSep Then Dir:=Copy(W,1,K);
   FindFirst(W,AnyFile,Info);
   While(DosError=0)and(ForN<200)do Begin
    If(Info.Attr and(Directory or VolumeID))=0Then Begin
     Inc(ForN);
     ForList[ForN]:=Dir+Info.Name;
    End;
    FindNext(Info);
   End;
  End
   Else
  If ForN<200Then Begin
   Inc(ForN);
   ForList[ForN]:=W;
  End;
 End;
 I:=1;
 While I<=ForN do Begin
  { %v remplace par l'element (la lettre telle qu'ecrite) }
  L:='';K:=1;
  While K<=Length(Cmd)do Begin
   If(K<Length(Cmd))and(Cmd[K]='%')and(Cmd[K+1]=V[2])Then Begin
    L:=L+ForList[I];
    Inc(K,2);
   End
    Else
   Begin
    L:=L+Cmd[K];
    Inc(K);
   End;
  End;
   { pas d'echo de la commande dans le fichier d'une redirection de la
     ligne FOR (FOR ... DO ECHO %v >> F : seulement les ECHO dans F) }
  If((InCmd=0)or(Echo))and Not(RedirOn)Then WriteLn(L);
  RunNested(L);
  If Terminated or(PendingGoto<>'')Then Break;
  If(InCmd>0)Then If BatStop[InCmd]Then Break;
  Inc(I);
 End;
End;

{ IF [NOT] ERRORLEVEL n | [NOT] chaine1==chaine2 | [NOT] EXIST fichier
  commande }
Procedure IfCommand;
Var
 S,U,W,S1,S2:String;
 Neg,Cond,Ok:Boolean;
 N,Err,P:Integer;
Begin
 S:=TrimL(ParamList);
 If S='/?'Then Begin
  WriteLn('IF        Cette commande permet d''ex'#130'cuter une commande selon une condition.');
  WriteLn;
  WriteLn('Syntaxe : IF [NOT] ERRORLEVEL nombre commande');
  WriteLn('          IF [NOT] cha'#140'ne1==cha'#140'ne2 commande');
  WriteLn('          IF [NOT] EXIST fichier commande');
  WriteLn;
  WriteLn('  ERRORLEVEL nombre    vrai si le code de retour du dernier programme est');
  WriteLn('                       sup'#130'rieur ou '#130'gal au nombre');
  WriteLn('  cha'#140'ne1==cha'#140'ne2    vrai si les deux cha'#140'nes sont identiques');
  WriteLn('  EXIST fichier        vrai si le fichier existe (* et ? accept'#130's)');
  WriteLn('  NOT                  inverse la condition');
  Exit;
 End;
 Neg:=False;
 U:=StrToUpper(S);
 If Copy(U,1,4)='NOT 'Then Begin
  Neg:=True;
  S:=TrimL(Copy(S,5,255));
  U:=StrToUpper(S);
 End;
 Ok:=False;Cond:=False;
 If Copy(U,1,11)='ERRORLEVEL 'Then Begin
  S:=TrimL(Copy(S,12,255));
  W:='';
  While(S<>'')and(S[1]in CsDigit)do Begin
   W:=W+S[1];
   Delete(S,1,1);
  End;
  Val(W,N,Err);
  If(W<>'')and(Err=0)Then Begin
   Ok:=True;
   Cond:=ErrorLevel>=N;
  End;
 End
  Else
 If Copy(U,1,6)='EXIST 'Then Begin
  S:=TrimL(Copy(S,7,255));
  W:='';
  While(S<>'')and(S[1]<>' ')do Begin
   W:=W+S[1];
   Delete(S,1,1);
  End;
  Ok:=W<>'';
  Cond:=ExistMatch(W);
 End
  Else
 Begin
  P:=Pos('==',S);
  If P>1Then Begin
   S1:=TrimR(Copy(S,1,P-1));
   S:=TrimL(Copy(S,P+2,255));
   S2:='';
   If(S<>'')and(S[1]='"')Then Begin
    S2:='"';
    Delete(S,1,1);
    While(S<>'')and(S[1]<>'"')do Begin
     S2:=S2+S[1];
     Delete(S,1,1);
    End;
    If S<>''Then Begin
     S2:=S2+'"';
     Delete(S,1,1);
    End;
   End
    Else
   While(S<>'')and(S[1]<>' ')do Begin
    S2:=S2+S[1];
    Delete(S,1,1);
   End;
   Ok:=True;
   Cond:=S1=S2;
  End;
 End;
 S:=TrimL(S);
 If Not(Ok)or(S='')Then Begin
  SyntaxError;
  Exit;
 End;
 If Neg Then Cond:=Not Cond;
 If(Cond)Then RunNested(S);
End;

{ LOADHIGH (LH) [/L:region[,taille][;...]] [/S] programme [parametres] :
  pas de memoire superieure dans une session OS/2 ; le programme est
  lance normalement }
Procedure LoadHighCommand;
Var
 S:String;
 P:Integer;
Begin
 S:=TrimL(ParamList);
 If(S='')or(S='/?')Then Begin
  WriteLn('LOADHIGH  Cette commande permet de charger un programme en m'#130'moire sup'#130'rieure.');
  WriteLn;
  WriteLn('Syntaxe : LOADHIGH [lecteur:][chemin]fichier [param'#138'tres]');
  WriteLn('          LOADHIGH [/L:r'#130'gion1[,taillemin1][;r'#130'gion2[,taillemin2]...] [/S]]');
  WriteLn('                   [lecteur:][chemin]fichier [param'#138'tres]');
  WriteLn;
  WriteLn('  /L:r'#130'gion  r'#130'gions de m'#130'moire sup'#130'rieure (et taille minimale)');
  WriteLn('  /S         r'#130'duire la r'#130'gion '#133' la taille minimale');
  WriteLn('Une session OS/2 n''a pas de m'#130'moire sup'#130'rieure : le programme est');
  WriteLn('lanc'#130' normalement (dans une session DOS : en m'#130'moire conventionnelle).');
  Exit;
 End;
 While(Length(S)>1)and(S[1]='/')do Begin
  P:=Pos(' ',S);
  If P=0Then S:=''Else S:=TrimL(Copy(S,P+1,255));
 End;
 If S=''Then Begin
  SyntaxError;
  Exit;
 End;
 RunNested(S);
End;

{ GOTO etiquette : RunBatch reprend apres la ligne :etiquette }
Procedure GotoCommand;
Var
 S:String;
 K:Integer;
Begin
 S:=TrimL(ParamList);
 If S='/?'Then Begin
  WriteLn('GOTO      Cette commande permet de poursuivre un fichier de commandes '#133' une '#130'tiquette.');
  WriteLn;
  WriteLn('Syntaxe : GOTO '#130'tiquette');
  WriteLn;
  WriteLn('L'''#130'tiquette est une ligne du fichier qui commence par deux-points (:FIN).');
  Exit;
 End;
 If InCmd=0Then Exit;
 While(S<>'')and(S[1]=':')do Delete(S,1,1);
 K:=1;
 While(K<=Length(S))and Not(S[K]in CsLblEnd)do Inc(K);
 S:=StrToUpper(Copy(S,1,K-1));
 If S=''Then Begin
  SyntaxError;
  Exit;
 End;
 PendingGoto:=S;
 GotoLevel:=InCmd;
End;

{ LIBPATH [=] [chemin[;...]] : repertoires des DLL, gardes par le noyau
  (LIBPATH= de CONFIG.SYS au demarrage) ; LIBPATH ; : vider }
Procedure LibPathCommand;
Var
 S:String;
 B:Array[0..259]of Char;
 K:Integer;
 R:LongInt;
Begin
 S:=TrimR(TrimL(ParamList));
 If(S<>'')and(S[1]='=')Then S:=TrimL(Copy(S,2,255));
 If S='/?'Then Begin
  WriteLn('LIBPATH   Cette commande permet d''indiquer les r'#130'pertoires de recherche des');
  WriteLn('          biblioth'#138'ques de liens dynamiques (DLL).');
  WriteLn;
  WriteLn('Syntaxe : LIBPATH [=] [unit'#130':]chemin[;[unit'#130':]chemin...]');
  WriteLn('          LIBPATH ;');
  WriteLn;
  WriteLn('Sans param'#138'tre, la liste actuelle est affich'#130'e. Le changement vaut');
  WriteLn('jusqu''au red'#130'marrage (LIBPATH= de CONFIG.SYS au d'#130'marrage). Les DLL');
  WriteLn('sont aussi cherch'#130'es dans C:\, C:\DLL et les r'#130'pertoires de PATH.');
  Exit;
 End;
 If S=''Then Begin
  For K:=0 to 259 do B[K]:=#0;
  R:=KTaskCtl(92,LongInt(@B),256,0);
  S:='';K:=0;
  While(K<255)and(B[K]<>#0)do Begin
   S:=S+B[K];
   Inc(K);
  End;
  WriteLn('LIBPATH=',S);
  Exit;
 End;
 If S=';'Then S:='';
 For K:=1 to Length(S)do B[K-1]:=S[K];
 B[Length(S)]:=#0;
 R:=KTaskCtl(93,LongInt(@B),0,0);
End;


Procedure MkDirCommand;Var
 P:Byte;
 Err:Word;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Create a subdirectory.');
     WriteLn;
     WriteLn('MKDIR [/?] path');
    End;
    Else Begin
     WriteLn('MKDIR   Cette commande permet de creer un repertoire.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('MKDIR [/?] nomrepertoire');
     WriteLn;
     WriteLn('  nomrepertoire   Ce parametre permet d''indiquer le nom du repertoire');
     WriteLn('            /?    Ce parametre permet d''afficher l''aide sur cette commande');
    End;
   End;
   Exit;
  End;
  {$I-}MkDir(CurrParam);{$I+}
  Err:=IoResult;
  If Err<>0Then WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure PathCommand;Begin
 PathVar('PATH');
End;

Procedure PauseCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Suspend batch file or alias extension.');
    WriteLn;
    WriteLn('PAUSE [text]');
   End;
   Else Begin
    WriteLn('PAUSE   Cette commande permet d''afficher un message de pause et une ',
            'attente d''une action utilisateur pour poursuivre.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('PAUSE [/?] [texte]');
    WriteLn;
    WriteLn('   /?    Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn(' texte   Ce paramätre permet d''indiquer le message de remplacement.');
   End;
  End;
 End
  Else
 If FirstParam<>''Then Begin
  WriteLn(ParamList);
  ReadKey;
 End
  Else
 Begin
  WriteLn('Presse une touche pour continuer...');
  ReadKey;
 End;
End;

{ PROMPT [texte] : definir l'invite (variable PROMPT) ; sans texte,
  revenir a l'invite par defaut [$P] }
Procedure PromptCommand;
Var
 S:String;
Begin
 S:=ParamList;
 If(S<>'')and(S[1]='=')Then S:=Copy(S,2,255);
 If TrimR(TrimL(S))='/?'Then Begin
  If Language=_English Then Begin
   WriteLn('Purpose:  Changes the command prompt.');
   WriteLn;
   WriteLn('Format:   PROMPT [text]');
   WriteLn;
   WriteLn('  $$ $    $A &    $B |    $C (    $D date   $E Esc  $F )    $G >');
   WriteLn('  $H BS   $I help line    $L <    $N drive  $P path $Q =    $R rc');
   WriteLn('  $S space $T time  $V version  $_ new line');
  End
   Else
  Begin
   WriteLn('PROMPT  Cette commande permet de changer l''invite de commande.');
   WriteLn;
   WriteLn('Syntaxe : PROMPT [texte]');
   WriteLn;
   WriteLn('  Sans texte, l''invite revient '#133' [$P]. Codes du texte :');
   WriteLn('  $$ le caract'#138're $      $A &              $B |              $C (');
   WriteLn('  $D date             $E '#130'chappement ($E[ : ANSI)                $F )');
   WriteLn('  $G >                $H recule d''un caract'#138're $I ligne d''aide   $L <');
   WriteLn('  $N unit'#130'          $P unit'#130' et r'#130'pertoire courants      $Q =');
   WriteLn('  $R code de retour   $S espace         $T heure          $V version');
   WriteLn('  $_ retour '#133' la ligne');
  End;
  Exit;
 End;
 PutEnv('PROMPT',TrimR(S));
End;

Procedure RmDirCommand;Var
 P:Byte;
 Err:Word;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Remove one or more subdirectories.');
     WriteLn;
     WriteLn('Format:   RMDIR path');
    End;
    Else Begin
     WriteLn('RMDIR   Cette commande permet de supprimer un repertoire vide.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('RMDIR [/?] nomrepertoire');
     WriteLn;
     WriteLn('  /?           Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('nomrepertoire  Ce parametre permet d''indiquer le nom du repertoire');
    End;
   End;
   Exit;
  End;
  {$I-}RmDir(CurrParam);{$I+}
  Err:=IoResult;
  If Err<>0Then WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure RemCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  WriteLn('REM   Cette commande permet d''indiquer une remarque.');
  WriteLn;
  WriteLn('Syntaxe:');
  WriteLn;
  WriteLn('REM [/?] commentaires');
  WriteLn;
  WriteLn('  /?           Ce parametre permet d''afficher l''aide sur cette commande');
  WriteLn('commentaires   Ce parametre permet d''indiquer une remarque');
 End;
End;

Procedure RenameCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam,Source,Target:String;
Begin
 P:=0;
 Source:='';
 Target:='';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Rename files.');
     WriteLn;
     WriteLn('Format:   REN old_name new_name');
    End;
    Else Begin
     WriteLn('RENAME   Cette commande permet de renommer un fichier.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('RENAME [/?] anciennom nouveaunom');
     WriteLn;
     WriteLn(' /?         Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('anciennom   Ce parametre permet d''indiquer l''ancien nom');
     WriteLn('nouveaunom  Ce parametre permet d''indiquer le nouveau nom');
    End;
   End;
   Exit;
  End
   Else
  If CurrParam<>''Then
  Begin
   If Source=''Then Source:=CurrParam
               Else Target:=CurrParam;
  End;
  If P>9Then Break;
 Until CurrParam='';
 If(Source='')or(Target='')Then Begin
  WriteLn('La source et la destination sont requises');
 End
  Else
 Begin
  { le nouveau nom est dans le dossier de la source (comme REN d'OS/2) }
  If(Pos('\',Target)=0)and(Pos(':',Target)=0)Then Begin
   P:=Length(Source);
   While(P>0)and(Source[P]<>'\')and(Source[P]<>':')do Dec(P);
   Target:=Copy(Source,1,P)+Target;
  End;
  {$I-}Assign(F,Source);
  Rename(F,Target);
  {$I+}
  Err:=IoResult;
  If Err=0Then Begin
    { demande 294 : la description suit le fichier }
   DescFollow(Source,Target,True);
   WriteLn('1 fichier de renomme');
  End
   Else
  WriteLn(GetErrorMessage(Err));
 End;
End;

Procedure SetCommand;
Var
 Pause:Boolean;
 I,P:Integer;
 FirstParam:String;
Begin
 Pause:=False;
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display, create, modify, or delete environment variables.');
    WriteLn;
    WriteLn('Format:   SET [/?] [/P]');
   End;
   Else Begin
    WriteLn('SET   Cette commande permet de fixer ou demander le contenu des ',
            'variables d''environnement du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('SET [/?] [/P]');
    WriteLn('SET nom=[valeur]');
    WriteLn;
    WriteLn(' nom=valeur  Fixe la variable (sans valeur : la supprime)');
    WriteLn(' /?   Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' /P   Ce parametre permet d''effectuer une pause entre chaque page');
   End;
  End;
  Exit;
 End
  Else
 If(FirstParam='/P')or(FirstParam='/p')Then Pause:=True
  Else
 If Pos('=',ParamList)>1Then Begin
  { SET NOM=valeur : fixer ; SET NOM= : supprimer }
  P:=Pos('=',ParamList);
  PutEnv(StrToUpper(TrimR(TrimL(Copy(ParamList,1,P-1)))),Copy(ParamList,P+1,255));
  Exit;
 End
  Else
 If FirstParam<>''Then Begin
  { SET NOM : afficher les variables qui commencent par NOM }
  For I:=1 to EnvCount do
   If Copy(StrToUpper(EnvStr(I)),1,Length(FirstParam))=StrToUpper(FirstParam)Then WriteLn(EnvStr(I));
  Exit;
 End;
 P:=0;
 For I:=1to EnvCount do Begin
  WriteLn(EnvStr(I));
  If(Pause)Then Begin
   Inc(P);
   If P=Hi(WindMax)Then Begin
    Write('Presse une touche pour continuer...');
    ReadKey;
    WriteLn;
    P:=0;
   End;
  End;
 End;
End;

{ SHIFT : %1 devient %0, %2 devient %1... }
Procedure ShiftCommand;Begin
 If ParamList='/?'Then Begin
  WriteLn('SHIFT   Cette commande permet de d'#130'caler les param'#138'tres d''un fichier de');
  WriteLn('        commandes : %1 devient %0, %2 devient %1, etc.');
  WriteLn;
  WriteLn('Syntaxe : SHIFT');
  Exit;
 End;
 If(InCmd>0)and(BatShift[InCmd]<250)Then Inc(BatShift[InCmd]);
End;

Procedure TimeCommand;
Var
 FirstParam:String;
 Hour,Minute,Second,CentSec:Word;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display or set the current system time.');
    WriteLn;
    WriteLn('Format:   TIME [/?]');
   End;
   Else Begin
    WriteLn('TIME   Cette commande permet de fixer ou de demander l''heure du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('TIME [/?]');
    WriteLn;
    WriteLn('  /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  GetTime(Hour,Minute,Second,CentSec);
   { demande 236 : centiemes sur deux chiffres (16:32:19,08 et non 19,8) }
  WriteLn('L''heure actuelle est ',Hour:2,':',PadZeroLeft(Minute,2),':',PadZeroLeft(Second,2),',',PadZeroLeft(CentSec,2));
 End;
End;

Procedure TrueNameCommand;
Var
 P:Byte;
 CurrParam:String;
 CurrDirectory:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    GetDir(0,CurrDirectory);
    WriteLn(CurrDirectory);
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Find the full, true path and file name for a file.');
     WriteLn;
     WriteLn('Format:   TRUENAME file');
    End;
    Else Begin
     WriteLn('TRUENAME   Cette commande permet d''afficher le nom complet d''un unite, repertoire ou d''un nom de fichier');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('TRUENAME [/?] [chemin]');
     WriteLn;
     WriteLn(' /?     Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('chemin  Ce parametre permet d''indiquer le nom du chemin a analyser');
    End;
   End;
   Exit;
  End;
  WriteLn(FExpand(CurrParam));
  If P>9Then Break;
 Until CurrParam='';
End;

{ demande 236 : TYPE lit le fichier par blocs de 8 Ko (BlockRead) et les
  ecrit par morceaux de 255 caracteres, au lieu d'une ligne a la fois
  (ReadLn lisait caractere par caractere, puis WriteLn et le test de
  Ctrl+C a chaque ligne) ; une ligne de plus de 254 caracteres n'est plus
  coupee ; la lecture s'arrete a Ctrl+Z (fin de texte, comme avant) }
Const
 TypeBufSize=8192;
Type
 TTypeBuf=Array[0..TypeBufSize-1]of Char;

Procedure TypeCommand;
Var
 P:Byte;
 Err:Word;
 Handle:File;
 CurrParam,Chunk:String;
 Buf:^TTypeBuf;
 N,I,L,Got:LongInt;
 Stop:Boolean;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If(Length(CurrParam)=0)and(P=1)Then Begin
   WriteLn('La syntaxe est incorrecte');
   Exit;
  End;
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Display the contents of the specified file(s).');
     WriteLn;
     WriteLn('TYPE [/?] [file]');
     Exit;
    End;
    Else Begin
     WriteLn('TYPE   Cette commande permet d''afficher le contenu d''un fichier');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('TYPE [/?] [fichier]');
     WriteLn;
     WriteLn('  /?     Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('fichier  Ce parametre permet d''indiquer le nom du fichier a afficher');
     Exit;
    End;
   End;
  End;
  If CurrParam<>''Then Begin
   Assign(Handle,CurrParam);
   {$I-}Reset(Handle,1);{$I+}
   Err:=IOResult;
   If Err<>0Then Begin
    WriteLn('Nom du fichier : "',CurrParam,'"');
    WriteLn(GetErrorMessage(Err));
    Exit;
   End;
   KKbdCtl(11,1);
   GetMem(Buf,TypeBufSize);
   Stop:=False;
   Repeat
    If UserBreak Then Break;
    {$I-}BlockRead(Handle,Buf^,TypeBufSize,Got);{$I+}
    If IOResult<>0Then Got:=0;
    N:=Got;
    For I:=0 to N-1 do If Buf^[I]=#26 Then Begin
     N:=I;
     Stop:=True;
     Break;
    End;
    I:=0;
    While I<N do Begin
     L:=N-I;
     If L>250 Then L:=250;
     Chunk[0]:=Chr(L);
     Move(Buf^[I],Chunk[1],L);
     Write(Chunk);
     Inc(I,L);
    End;
   Until(Got<TypeBufSize)or(Stop);
   FreeMem(Buf,TypeBufSize);
   Close(Handle);
  End;
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure VerCommand;
Var
 Ver:Word;
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display the current command processor and operating system');
    WriteLn(' ':10,'versions.');
    WriteLn;
    WriteLn('Format:   VER [/?]');
   End;
   Else Begin
    WriteLn('VER   Cette commande permet de demander la version du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VER [/?]');
    WriteLn;
    WriteLn(' /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  Ver:=DosVersion;
  WriteLn('DOS version ',Lo(Ver),'.',Hi(Ver));
 End;
End;

Procedure VerifyCommand;Var
 FirstParam:String;
 X:Boolean;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Enable or disable disk write verification or display the');
    WriteLn(' ':10,'verification state.');
    WriteLn;
    WriteLn('Format:   VERIFY [ON | OFF]');
   End;
   Else Begin
    WriteLn('VERIFY   Cette commande permet de fixer ou de demander l''etat du ',
            'drapeau de verification de lecture de secteur d''unite d''allocation du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VERIFY [/?] [OFF|ON]');
    WriteLn;
    WriteLn('  /?    Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' OFF    Ce parametre permet d''activer la verification');
    WriteLn(' ON     Ce parametre permet de desactiver la verification');
   End;
  End;
 End
  Else
 If StrToUpper(ParamList)='OFF'Then SetVerify(False) Else
 If StrToUpper(ParamList)='ON'Then SetVerify(True)
  Else
 Begin
  GetVerify(X);
  Write('VERIFY = ');
  If(X)Then WriteLn('on')
       Else WriteLn('off');
 End;
End;

Procedure VolCommand;
Var
 FirstParam,Volume:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display disk volume label(s).');
    WriteLn;
    WriteLn('Format:   VOL [d:] ...');
   End;
   Else Begin
    WriteLn('VOL   Cette commande permet d''afficher le nom du volume d''une unite de disque.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VOL [/?] [unite:]');
    WriteLn;
    WriteLn(' /?      Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' unite:  Ce paramtre permet d''indiquer la lettre d''unite de disque');
   End;
  End;
 End
  Else
 If(Length(FirstParam)=2) and (FirstParam[2]=':')Then Begin
  If FirstParam[2]=':'Then Begin
   Write('Le volume de l''unite ',UpCase(FirstParam[1]));
   Volume:=GetDiskLabel(Byte(UpCase(FirstParam[1]))-64);
   If Length(Volume)=0Then WriteLn(' n''a pas d''etiquette')
                      Else WriteLn(' est ',Volume);
  End
   Else
  InvalidParam(1);
 End
  Else
 If Length(FirstParam)>0Then Begin
  InvalidParam(1);
 End
  Else
 Begin
   Write('Le volume de l''unite ',GetCurrentDisk);
   Volume:=GetDiskLabel(0);
   If Length(Volume)=0Then WriteLn(' n''a pas d''etiquette')
                      Else WriteLn(' est ',Volume);
 End;
End;

{ ------------------------------------------------------------------ }
{ Environnement, pages de codes et commandes propres a OS/2           }
{ ------------------------------------------------------------------ }

{ Variable d'environnement (environnement du systeme : les programmes
  lances ensuite la recoivent) ; Value = '' : la supprimer }
Procedure PutEnv(Name,Value:String);
Var
 N,V:Array[0..255]of Char;
 K:Integer;
Begin
 For K:=1 to Length(Name)do N[K-1]:=Name[K];
 N[Length(Name)]:=#0;
 For K:=1 to Length(Value)do V[K-1]:=Value[K];
 V[Length(Value)]:=#0;
 If Value=''Then SetEnvironmentVariableA(LongInt(@N),0)
            Else SetEnvironmentVariableA(LongInt(@N),LongInt(@V));
End;

{ Nom d'une entree NOM=VALEUR }
Function EnvName(S:String):String;Begin
 If Pos('=',S)>0Then EnvName:=StrToUpper(Copy(S,1,Pos('=',S)-1))
                Else EnvName:=StrToUpper(S);
End;

{ PATH et DPATH : afficher, fixer (chemins) ou vider (;) }
Procedure PathVar(Name:String);
Var
 S:String;
Begin
 S:=ParamList;
 If(S<>'')and(S[1]='=')Then S:=Copy(S,2,255);
 S:=TrimR(TrimL(S));
 If S='/?'Then Begin
  If Name='DPATH'Then Begin
   WriteLn('DPATH   Cette commande permet d''indiquer les r'#130'pertoires de recherche des');
   WriteLn('        fichiers de donn'#130'es des applications OS/2.');
  End
   Else
  WriteLn('PATH    Cette commande permet d''indiquer les r'#130'pertoires de recherche des programmes.');
  WriteLn;
  WriteLn('Syntaxe : ',Name,' [[unit'#130':]chemin[;[unit'#130':]chemin...]]');
  WriteLn('          ',Name,' ;');
  WriteLn;
  WriteLn('  ;   Ce param'#138'tre seul permet de vider la liste de recherche.');
  Exit;
 End;
 If S=''Then Begin
  If GetEnv(Name)=''Then WriteLn(Name,' : aucun chemin')
                    Else WriteLn(Name,'=',GetEnv(Name));
 End
  Else
 If S=';'Then PutEnv(Name,'')
         Else PutEnv(Name,StrToUpper(S));
End;

Procedure DPathCommand;Begin
 PathVar('DPATH');
End;

{ Pages de codes admises par CODEPAGE= (OS/2 Warp) }
Function CpValid(N:LongInt):Boolean;Begin
 CpValid:=(N=437)or(N=850)or(N=852)or(N=860)or(N=861)or(N=862)or(N=863)or
          (N=864)or(N=865)or(N=936)or(N=942)or(N=944)or(N=948);
End;

Function CpName(N:LongInt):String;Begin
 Case N of
  437:CpName:='Etats-Unis';
  850:CpName:='Multilingue (Latin 1)';
  852:CpName:='Slave (Latin 2)';
  860:CpName:='Portugais';
  861:CpName:='Islandais';
  862:CpName:='H'#130'breu (Isra'#139'l)';
  863:CpName:='Fran'#135'ais canadien (Qu'#130'bec)';
  864:CpName:='Arabe';
  865:CpName:='Nordique';
  936:CpName:='Chinois (Chine)';
  942:CpName:='Japonais';
  944:CpName:='Cor'#130'en (Cor'#130'e du Sud)';
  948:CpName:='Chinois (Taiwan)';
  Else CpName:='';
 End;
End;

{ CODEPAGE[=]xxx[,yyy] : pages de codes preparees ; sans parametre :
  affiche les pages preparees et la page active }
Procedure CodePageCommand;
Var
 S,W,L:String;
 P,Cnt:Integer;
 N:LongInt;
 Err:Word;
 Ok:Boolean;
 Tab:Array[0..7]of LongInt;
 Got:LongInt;
Begin
 S:=ParamList;
 If(S<>'')and(S[1]='=')Then S:=Copy(S,2,255);
 S:=TrimR(TrimL(S));
 If S='/?'Then Begin
  WriteLn('CODEPAGE   Cette commande permet de fixer ou de demander les pages de codes');
  WriteLn('           pr'#130'par'#130'es du syst'#138'me (comme CODEPAGE= de CONFIG.SYS).');
  WriteLn;
  WriteLn('Syntaxe : CODEPAGE [=] xxx[,yyy]');
  WriteLn;
  WriteLn('  xxx   Premi'#138're page de codes (page par d'#130'faut des nouveaux processus)');
  WriteLn('  yyy   Deuxi'#138'me page de codes');
  WriteLn;
  WriteLn('  Pages : 437 850 852 860 861 862 863 864 865 936 942 944 948');
  Exit;
 End;
 If S=''Then Begin
  For P:=0 to 7 do Tab[P]:=0;
  Got:=0;
  If DosQueryCp(32,LongInt(@Tab),LongInt(@Got))<>0Then Begin
   WriteLn('Impossible de lire les pages de codes.');
   Exit;
  End;
  WriteLn('Page de codes active : ',Tab[0],'  ',CpName(Tab[0]));
  Write('Pages pr'#130'par'#130'es     :');
  For P:=1 to Got div 4-1 do Write(' ',Tab[P]);
  WriteLn;
  If GetEnv('CODEPAGE')=''Then
   WriteLn('(aucune ligne CODEPAGE= dans CONFIG.SYS : pages par d'#130'faut)');
  Exit;
 End;
 { verifier la liste : une ou deux pages connues }
 L:='';Cnt:=0;Ok:=True;W:=S+',';
 While(W<>'')and Ok do Begin
  P:=Pos(',',W);
  Val(TrimR(TrimL(Copy(W,1,P-1))),N,Err);
  W:=Copy(W,P+1,255);
  If(Err<>0)or Not CpValid(N)Then Ok:=False
   Else
  Begin
   Inc(Cnt);
   Str(N,S);
   If L<>''Then L:=L+',';
   L:=L+S;
  End;
 End;
 If Not Ok or(Cnt>2)Then Begin
  WriteLn('SYS1721: La page de codes indiqu'#130'e n''est pas valable.');
  WriteLn('Pages : 437 850 852 860 861 862 863 864 865 936 942 944 948 (deux au plus)');
  Exit;
 End;
 PutEnv('CODEPAGE',L);
 WriteLn('Pages de codes pr'#130'par'#130'es : ',L);
 WriteLn('(pour les garder au prochain d'#130'marrage : CODEPAGE=',L,' dans C:\CONFIG.SYS)');
End;

{ DUMPPROCESS[=]unite : vidage des processus arretes par une exception
  (unite:\PDUMP.nnn) ; OFF : desactive ; sans parametre : etat }
Procedure DumpProcessCommand;
Var
 S:String;
Begin
 S:=ParamList;
 If(S<>'')and(S[1]='=')Then S:=Copy(S,2,255);
 S:=StrToUpper(TrimR(TrimL(S)));
 If S='/?'Then Begin
  WriteLn('DUMPPROCESS   Cette commande permet d''activer le vidage des processus : un');
  WriteLn('              programme arr'#136't'#130' par une exception (SYS3175) est d'#130'crit dans');
  WriteLn('              unit'#130':\PDUMP.nnn (rapport lisible : registres, code, pile).');
  WriteLn;
  WriteLn('Syntaxe : DUMPPROCESS [=] unit'#130'[:]');
  WriteLn('          DUMPPROCESS [=] OFF');
  Exit;
 End;
 If S=''Then Begin
  If GetEnv('DUMPPROCESS')=''Then WriteLn('DUMPPROCESS : d'#130'sactiv'#130)
                             Else WriteLn('DUMPPROCESS=',GetEnv('DUMPPROCESS'));
 End
  Else
 If S='OFF'Then PutEnv('DUMPPROCESS','')
  Else
 If(S[1]in CsUpper)and((Length(S)=1)or((Length(S)=2)and(S[2]=':')))Then
  PutEnv('DUMPPROCESS',S[1])
 Else WriteLn('SYS1721: Unit'#130' non valable : ',S);
End;

{ DETACH commande : programme lance en arriere-plan, sans fenetre, sans
  attendre sa fin ; affiche son numero de processus }
Procedure DetachCommand;
Var
 Prog,Args:String;
 Obj:Array[0..255]of Char;
 PName,PArg:Array[0..511]of Char;
 Res:Array[0..1]of LongInt;
 K,R:LongInt;
Begin
 If(ParamList='')or(ParamList='/?')Then Begin
  WriteLn('DETACH   Cette commande permet de lancer un programme d'#130'tach'#130' : il s''ex'#130'cute');
  WriteLn('         en arri'#138're-plan, sans fen'#136'tre, et l''invite revient tout de suite.');
  WriteLn;
  WriteLn('Syntaxe : DETACH commande [param'#138'tres]');
  Exit;
 End;
 Prog:=ExtractParam(1);
 Args:=TrimL(Copy(ParamList,Pos(Prog,ParamList)+Length(Prog),255));
 If(Pos('.',Prog)=0)Then Prog:=Prog+'.EXE';
 For K:=1 to Length(Prog)do PName[K-1]:=Prog[K];
 PName[Length(Prog)]:=#0;
 { arguments : "programme#0arguments#0#0" }
 For K:=1 to Length(Prog)do PArg[K-1]:=Prog[K];
 PArg[Length(Prog)]:=#0;
 For K:=1 to Length(Args)do PArg[Length(Prog)+K]:=Args[K];
 PArg[Length(Prog)+Length(Args)+1]:=#0;
 PArg[Length(Prog)+Length(Args)+2]:=#0;
 Res[0]:=0;Res[1]:=0;
 R:=DosExecPgm(LongInt(@Obj),256,4,LongInt(@PArg),0,LongInt(@Res),LongInt(@PName));
 If R<>0Then Begin
  If(R=2)or(R=3)Then WriteLn('SYS1041: Le nom indiqu'#130' n''est pas reconnu comme commande ',
                             'interne ou externe, programme ou fichier de commandes.')
                Else WriteLn('SYS',R,': Impossible de d'#130'tacher ',Prog,'.');
 End
  Else
 WriteLn('L''identificateur du processus est ',Res[0],'.');
End;

{ Parametre N (0 = nom du fichier) du fichier de commandes courant,
  apres les SHIFT }
Function BatArg(N:Integer):String;
Var
 S,W:String;
 K:Integer;
 Q:Boolean;
Begin
 BatArg:='';
 If InCmd=0Then Exit;
 S:=BatArgs[InCmd];
 N:=N+BatShift[InCmd];
 K:=0;
 While S<>'' do Begin
  S:=TrimL(S);
  If S=''Then Exit;
  W:='';
   { demande 318 : un parametre entre guillemets ("b c") compte pour un
     seul, guillemets compris, comme dans CMD.EXE de Windows ; avant,
     %2 de T "b c" valait '"b' }
  Q:=False;
  While(S<>'')and(Q or(S[1]<>' '))do Begin
   If S[1]='"'Then Q:=Not Q;
   W:=W+S[1];
   Delete(S,1,1);
  End;
  If K=N Then Begin
   BatArg:=W;
   Exit;
  End;
  Inc(K);
 End;
End;

{ demande 318 : %* d'un fichier de commandes = tous les parametres
  tels qu'ils ont ete passes (guillemets compris), sans le nom du
  fichier ; comme dans CMD.EXE de Windows, SHIFT ne change pas %* }
Function BatAllArgs:String;
Var
 S:String;
Begin
 BatAllArgs:='';
 If InCmd=0Then Exit;
 S:=TrimL(BatArgs[InCmd]);
 While(S<>'')and(S[1]<>' ')do Delete(S,1,1);
 BatAllArgs:=TrimL(S);
End;

{ %0 a %9, %*, %% et %VARIABLE% d'une ligne de fichier de commandes }
Function BatSubst(L:String):String;
Var
 R,V:String;
 I,K:Integer;
Begin
 R:='';I:=1;
 While I<=Length(L)do Begin
   { demande 236 : le texte sans % est recopie d'un bloc (et non
     caractere par caractere) }
  If L[I]<>'%'Then Begin
   K:=I;
   While(K<=Length(L))and(L[K]<>'%')do Inc(K);
   R:=R+Copy(L,I,K-I);
   I:=K;
   Continue;
  End;
  If(L[I]='%')and(I<Length(L))Then Begin
   If L[I+1]='%'Then Begin
    R:=R+'%';
    Inc(I,2);
    Continue;
   End;
   If L[I+1]in CsDigit Then Begin
    R:=R+BatArg(Ord(L[I+1])-48);
    Inc(I,2);
    Continue;
   End;
   If L[I+1]='*'Then Begin
    R:=R+BatAllArgs;
    Inc(I,2);
    Continue;
   End;
   K:=I+1;
   While(K<=Length(L))and(L[K]<>'%')and(L[K]<>' ')do Inc(K);
   If(K<=Length(L))and(L[K]='%')and(K>I+1)Then Begin
    V:=GetEnv(Copy(L,I+1,K-I-1));
     { demande 252 : %ERRORLEVEL% dans un fichier de commandes (comme a
       l'invite, voir EnvSubst) : code de retour du dernier programme,
       s'il n'y a pas de variable de ce nom ; il etait remplace par une
       chaine vide }
    If(V='')and(StrToUpper(Copy(L,I+1,K-I-1))='ERRORLEVEL')Then Str(ErrorLevel,V);
    R:=R+V;
    I:=K+1;
    Continue;
   End;
  End;
  R:=R+L[I];
  Inc(I);
 End;
 BatSubst:=R;
End;

{ %VARIABLE% d'une ligne tapee a l'invite ou donnee par CMD /C (comme le
  CMD.EXE d'OS/2 et de Windows) : une variable absente ou vide reste
  ecrite telle quelle ; %% et %0 a %9 ne sont pas touches (ils ne servent
  que dans les fichiers de commandes et dans FOR). Les scripts de npm
  (echo %npm_package_name%) passent par CMD /C. }
Function EnvSubst(L:String):String;
Var
 R,V:String;
 I,K:Integer;
Begin
  { demande 236 : sans % (presque toujours), la ligne telle quelle }
 If Pos('%',L)=0Then Begin
  EnvSubst:=L;
  Exit;
 End;
 R:='';I:=1;
 While I<=Length(L)do Begin
  If(L[I]='%')and(I<Length(L))and Not(L[I+1]in CsEnvNo)Then Begin
   K:=I+1;
   While(K<=Length(L))and(L[K]<>'%')and(L[K]<>' ')do Inc(K);
   If(K<=Length(L))and(L[K]='%')Then Begin
    V:=GetEnv(Copy(L,I+1,K-I-1));
     { %ERRORLEVEL% : code de retour du dernier programme }
    If(V='')and(StrToUpper(Copy(L,I+1,K-I-1))='ERRORLEVEL')Then Str(ErrorLevel,V);
    If V<>''Then Begin
     R:=R+V;
     I:=K+1;
     Continue;
    End;
   End;
  End;
  R:=R+L[I];
  Inc(I);
 End;
 EnvSubst:=R;
End;

{ ==================================================================== }
{ Demandes 233 et 234 : ALIAS, UNALIAS et HISTORY (facon 4DOS)         }
{ ==================================================================== }
{ ALIAS [/P] [/R fichier...] [nom[=][valeur]] : un alias est un raccourci
  de commande. Quand le premier mot d'une commande (a l'invite, dans un
  fichier de commandes, apres &, && ou ||, apres IF ou FOR, a droite
  d'un |) est le nom d'un alias (majuscules et minuscules confondues), il
  est remplace par la valeur de l'alias avant l'execution :
   - %1 a %9 dans la valeur : parametres de la commande (%0 : le nom de
     l'alias) ; les parametres jusqu'au plus grand %n utilise sont
     consommes, les suivants sont ajoutes a la fin (comme 4DOS) ;
   - %& ou %* : tous les parametres ; %n& : le parametre n et les
     suivants (rien n'est alors ajoute a la fin) ; %% : un % ;
   - sans %, les parametres suivent la valeur ;
   - les redirections et les tubes de la commande (< > >> |) restent a
     la fin de la commande obtenue ;
   - une valeur peut contenir plusieurs commandes separees par &, && ou
     || ; pour les taper avec ALIAS, mettre la valeur entre accents
     graves (ALIAS X=`CLS & DIR /W`) ou ecrire ^& ;
   - un alias peut en appeler un autre, mais pas lui-meme : le nom d'un
     alias deja en cours de remplacement n'est plus remplace (ALIAS
     DIR=DIR /P donne la commande interne DIR /P), 8 niveaux au plus ;
   - *NOM : la commande NOM sans remplacement d'alias (*DIR).
  Au demarrage, CMD definit les alias predefinis (EXCEL=EXCELSIO...),
  puis lit le fichier nomme par la variable ALIASFILE, sinon C:\ALIAS.LST
  s'il existe (lignes nom=valeur ; lignes vides et commentaires ; # REM ::
  ignores) : ALIAS > C:\ALIAS.LST garde les alias de la session. Les
  alias valent pour l'interpreteur courant ; un CMD enfant repart des
  alias predefinis et du fichier.
  UNALIAS [/Q] [/R fichier...] nom... | * : supprimer des alias.
  Demande 236 : alias de touches (comme 4DOS). Un nom qui commence par @
  est une touche de fonction de l'invite : @F1 a @F12, @Alt-F5,
  @Ctrl-F5, @Shift-F5 (aussi ecrits Alt+F5, Maj-F5...). ALIAS @F5=texte :
  la touche insere le texte au curseur, comme s'il etait tape ; ALIAS
  @@F5=commande : la touche execute la commande tout de suite (sans
  Entree), puis la ligne qui etait tapee revient. Les noms sont ranges
  sous une forme unique (@F5, @@Alt-F5...) ; @F5 et @@F5 sont la meme
  touche (definir l'un retire l'autre). L'editeur de ligne est celui du
  noyau (ReadLine, en Fenetre OS/2 comme en plein ecran) : KeySync lui
  passe les touches par KrnTaskCtl 125 apres chaque ALIAS, UNALIAS et au
  demarrage ; elles ne valent qu'a l'invite de ce CMD (completion par
  Tab, KrnTaskCtl 124), pas dans les programmes qu'il lance.
  HISTORY [/A commande] [/F] [/P] [/R fichier] : l'historique est celui de
  l'editeur de ligne du noyau (fleches haut et bas, 64 lignes, une ligne
  egale a la precedente n'est gardee qu'une fois), lu, complete et vide
  par KrnTaskCtl 98 (P1 >= 0 : ligne P1 ; -2 : ajouter ; -3 : vider). }
Const
 MaxAlias=128;
 MaxAliasDepth=8;
 { demande 387 : alias predefini TPC (le compilateur Turbo Pascal 7 en
   ligne de commande) = OS2PC -tp7 -CD (OS2PC en mode Turbo Pascal 7,
   executable MS-DOS 16 bits) }
 TpcAliasVal='OS2PC -tp7 -CD';

Var
 AliasN:Integer;
 AliasName:Array[1..MaxAlias]of String[40];
 AliasVal:Array[1..MaxAlias]of String;
 AliasDepth:Integer;
 AliasStk:Array[1..MaxAliasDepth]of String[40];
 PgRows:Integer;       { lignes ecrites depuis la derniere pause (/P) }
 PgStop:Boolean;       { Echap a la pause : fin de la liste }

Procedure RunLine(L:String;Subst:Boolean);Forward;

{ une ligne d'une liste ; avec /P (et sans redirection), pause a chaque
  page pleine (Echap ou Q : fin de la liste) }
Procedure PageLn(S:String;Pause:Boolean);
Var
 C:Char;
 Lim:Integer;
Begin
 If PgStop Then Exit;
 If(Pause)and Not(RedirOn)Then Begin
   { lignes de la fenetre, moins la ligne de la commande et celle de la
     pause : la ligne tapee reste visible en haut de la premiere page }
  Lim:=Hi(WindMax)-Hi(WindMin)-1;
  If Lim<5 Then Lim:=5;
  If PgRows>=Lim Then Begin
   Write('Presse une touche pour continuer (Echap : fin)...');
   C:=ReadKey;
   If C=#0 Then C:=ReadKey;
   Write(#13,'':50,#13);
   PgRows:=0;
   If(C=#27)or(C='q')or(C='Q')Then Begin
    PgStop:=True;
    Exit;
   End;
  End;
  Inc(PgRows,1+Length(S)Div 80);
 End;
 WriteLn(S);
End;

{ demande 236 : nom d'alias de touche (@F5, @@F5, @Alt-F5, @Ctrl-F5,
  @Shift-F5...) -> numero de la touche pour le noyau (1 a 12 : F1 a F12,
  +12 Maj, +24 Ctrl, +36 Alt ; +256 : @@, executer tout de suite) et
  forme unique du nom dans Canon ; 0 si ce n'est pas une touche connue }
Function KeyAliasCode(N:String;Var Canon:String):Integer;
Var
 R,MS:String;
 Ex:Boolean;
 M,F,E:Integer;
Begin
 KeyAliasCode:=0;
 Canon:=N;
 If(N='')or(N[1]<>'@')Then Exit;
 R:=StrToUpper(Copy(N,2,255));
 Ex:=(R<>'')and(R[1]='@');
 If Ex Then Delete(R,1,1);
 M:=0;MS:='';
 If(Copy(R,1,4)='ALT-')or(Copy(R,1,4)='ALT+')Then Begin M:=3;MS:='Alt-';Delete(R,1,4);End Else
 If(Copy(R,1,5)='CTRL-')or(Copy(R,1,5)='CTRL+')Then Begin M:=2;MS:='Ctrl-';Delete(R,1,5);End Else
 If(Copy(R,1,4)='CTL-')or(Copy(R,1,4)='CTL+')Then Begin M:=2;MS:='Ctrl-';Delete(R,1,4);End Else
 If(Copy(R,1,6)='SHIFT-')or(Copy(R,1,6)='SHIFT+')Then Begin M:=1;MS:='Shift-';Delete(R,1,6);End Else
 If(Copy(R,1,4)='MAJ-')or(Copy(R,1,4)='MAJ+')Then Begin M:=1;MS:='Shift-';Delete(R,1,4);End;
 If(Length(R)<2)or(Length(R)>3)or(R[1]<>'F')Then Exit;
 Val(Copy(R,2,2),F,E);
 If(E<>0)or(F<1)or(F>12)Then Exit;
 Canon:='@'+MS+'F'+Copy(R,2,2);
 If Ex Then Canon:='@'+Canon;
 F:=F+12*M;
 If Ex Then F:=F+256;
 KeyAliasCode:=F;
End;

Function AliasFind(N:String):Integer;
Var
 I:Integer;
 C:String;
Begin
 AliasFind:=0;
 If(N<>'')and(N[1]='@')and(KeyAliasCode(N,C)<>0)Then N:=C;
 N:=StrToUpper(N);
 For I:=1 to AliasN do If StrToUpper(AliasName[I])=N Then Begin
  AliasFind:=I;
  Exit;
 End;
End;

{ nom d'alias acceptable : ni vide, ni trop long, sans espace ni
  caractere special de la ligne de commande, pas de * en tete }
Function AliasNameOk(N:String):Boolean;
Var
 I:Integer;
Begin
 AliasNameOk:=False;
 If(N='')or(Length(N)>40)or(N[1]='*')Then Exit;
 For I:=1 to Length(N)do
  If N[I]in CsAliasBad Then Exit;
 AliasNameOk:=True;
End;

Function AliasDel(N:String):Boolean;
Var
 I,K:Integer;
Begin
 K:=AliasFind(N);
 AliasDel:=K>0;
 If K=0 Then Exit;
 For I:=K to AliasN-1 do Begin
  AliasName[I]:=AliasName[I+1];
  AliasVal[I]:=AliasVal[I+1];
 End;
 Dec(AliasN);
End;

{ definir (ou redefinir) un alias ; la liste reste triee par nom }
Function AliasSet(N,V:String):Boolean;
Var
 I,K:Integer;
 C:String;
Begin
 AliasSet:=False;
 If Not AliasNameOk(N)Then Begin
  WriteLn('Nom d''alias invalide : ',N);
  Exit;
 End;
  { demande 236 : alias de touche ; @F5 et @@F5 sont la meme touche }
 If N[1]='@'Then Begin
  If KeyAliasCode(N,C)=0Then Begin
   WriteLn('Touche inconnue : ',N,' (@F1 '#133' @F12, @Alt-F1, @Ctrl-F1, @Shift-F1)');
   Exit;
  End;
  N:=C;
  If Copy(C,1,2)='@@'Then AliasDel(Copy(C,2,255))
                     Else AliasDel('@'+C);
 End;
 K:=AliasFind(N);
 If K>0 Then Begin
  AliasName[K]:=N;
  AliasVal[K]:=V;
  AliasSet:=True;
  Exit;
 End;
 If AliasN>=MaxAlias Then Begin
  WriteLn('Trop d''alias (',MaxAlias,' au plus) : ',N);
  Exit;
 End;
 K:=AliasN+1;
 While(K>1)and(StrToUpper(AliasName[K-1])>StrToUpper(N))do Begin
  AliasName[K]:=AliasName[K-1];
  AliasVal[K]:=AliasVal[K-1];
  Dec(K);
 End;
 AliasName[K]:=N;
 AliasVal[K]:=V;
 Inc(AliasN);
 AliasSet:=True;
End;

{ nom[=][valeur] : le nom va jusqu'au premier espace ou =, puis = est
  facultatif ; une valeur entre accents graves les perd }
Procedure AliasParse(L:String;Var N,V:String;Var HasEq:Boolean);
Var
 K:Integer;
Begin
 L:=TrimR(TrimL(L));
 K:=1;
 While(K<=Length(L))and Not(L[K]in CsBlankEq)do Inc(K);
 N:=Copy(L,1,K-1);
 L:=TrimL(Copy(L,K,255));
 HasEq:=False;
 If(L<>'')and(L[1]='=')Then Begin
  HasEq:=True;
  L:=TrimL(Copy(L,2,255));
 End;
 If(Length(L)>=2)and(L[1]='`')and(L[Length(L)]='`')Then L:=Copy(L,2,Length(L)-2);
 V:=L;
End;

{ ligne de commentaire d'un fichier d'alias ou d'historique }
Function ListComment(L:String):Boolean;Begin
 ListComment:=(L='')or(L[1]in CsComment)or(Copy(L,1,2)='::')or
              (StrToUpper(L)='REM')or(StrToUpper(Copy(L,1,4))='REM ');
End;

{ ALIAS /R (Remove=False) ou UNALIAS /R (Remove=True) : lignes nom=valeur }
Function AliasLoad(F:String;Remove,Quiet:Boolean):Boolean;
Var
 T:Text;
 L,N,V:String;
 HasEq:Boolean;
Begin
 AliasLoad:=False;
 Assign(T,F);
 {$I-}Reset(T);{$I+}
 If IoResult<>0Then Begin
  If Not Quiet Then WriteLn('Fichier introuvable : ',F);
  Exit;
 End;
 While Not EOF(T)do Begin
  ReadLn(T,L);
  L:=TrimR(TrimL(L));
  If ListComment(L)Then Continue;
  If StrToUpper(Copy(L,1,6))='ALIAS 'Then L:=TrimL(Copy(L,7,255));
  AliasParse(L,N,V,HasEq);
  If Remove Then AliasDel(N) Else
  If(HasEq)and(V<>'')Then AliasSet(N,V);
 End;
 Close(T);
 AliasLoad:=True;
End;

{ demande 236 : passer les alias de touches a l'editeur de ligne du noyau
  (KrnTaskCtl 125 ; -1 : retirer ceux de ce processus) }
Procedure KeySync;
Var
 I,K:Integer;
 C,T:String;
Begin
 KTaskCtl(125,-1,0,0);
 For I:=1 to AliasN do If(AliasName[I]<>'')and(AliasName[I][1]='@')Then Begin
  K:=KeyAliasCode(AliasName[I],C);
  If K=0Then Continue;
  T:=AliasVal[I]+#0;
  If KTaskCtl(125,K and 255,LongInt(@T[1]),Ord(K>255))=0Then
   WriteLn('Trop d''alias de touches : ',AliasName[I]);
 End;
End;

{ demande 387 : un programme TPC (TPC.EXE, TPC.COM, TPC.CMD ou TPC.BAT)
  existe-t-il dans le repertoire courant ou dans un repertoire du PATH ?
  Si oui, l'alias predefini TPC s'efface devant lui : un Turbo Pascal 7
  installe (C:\TP\BIN dans le PATH) ou un TPC.CMD de l'utilisateur
  marche comme avant (*TPC le lance aussi). Un alias TPC redefini par
  l'utilisateur (autre valeur) n'est pas concerne. }
Function TpcExternal:Boolean;
Var
 P,D:String;
 K:Integer;
Function InDir(D:String):Boolean;Begin
 If(D<>'')and Not(D[Length(D)]in['\',':'])Then D:=D+'\';
 InDir:=FileExist(D+'TPC.EXE')or FileExist(D+'TPC.COM')or
        FileExist(D+'TPC.CMD')or FileExist(D+'TPC.BAT');
End;
Begin
 TpcExternal:=True;
 If InDir('')Then Exit;
 P:=GetEnv('PATH');
 While P<>''do Begin
  K:=Pos(';',P);
  If K=0Then K:=Length(P)+1;
  D:=TrimR(TrimL(Copy(P,1,K-1)));
  Delete(P,1,K);
  If(D<>'')and InDir(D)Then Exit;
 End;
 TpcExternal:=False;
End;

{ l'alias TPC a-t-il sa valeur predefinie (OS2PC -tp7 -CD) ? }
Function TpcIsAlias(N:String):Boolean;
Var
 I:Integer;
Begin
 TpcIsAlias:=False;
 If StrToUpper(N)<>'TPC'Then Exit;
 I:=AliasFind('TPC');
 If I=0Then Exit;
 TpcIsAlias:=StrToUpper(AliasVal[I])=StrToUpper(TpcAliasVal);
End;

{ TPC /? et HELP TPC : aide courte de l'alias (OS2PC /? : toutes les
  options du compilateur) }
Procedure TpcHelp;Begin
 WriteLn('TPC   Alias pr'#130'd'#130'fini de CMD.EXE : le compilateur Turbo Pascal 7 en ligne de');
 WriteLn('      commande, assur'#130' par le compilateur d''OS2-Zero (OS2PC).');
 WriteLn;
 WriteLn('Syntaxe : TPC [options] fichier.PAS [sortie.EXE]');
 WriteLn;
 WriteLn('TPC ex'#130'cute OS2PC -tp7 -CD suivi des param'#138'tres : OS2PC compile le source');
 WriteLn('en mode Turbo Pascal 7 (-tp7) et produit un ex'#130'cutable MS-DOS 16 bits (-CD),');
 WriteLn('qui tourne dans une session DOS ou dans la Fen'#136'tre OS/2 (machine DOS).');
 WriteLn('Le code de retour d''OS2PC (0, ou 1 en cas d''erreur) va dans ERRORLEVEL.');
 WriteLn;
 WriteLn('OS2PC /? donne toutes les options du compilateur. Un TPC.EXE, TPC.COM, TPC.CMD');
 WriteLn('ou TPC.BAT du r'#130'pertoire courant ou du PATH passe avant l''alias ; *TPC lance');
 WriteLn('toujours le programme TPC ; UNALIAS TPC supprime l''alias.');
End;

{ alias predefinis (chaque cible est un programme du CD ; aucun ne masque
  une commande) puis fichier d'alias de l'utilisateur }
Procedure AliasInit;
Var
 F:String;
Begin
 AliasN:=0;AliasDepth:=0;
 AliasSet('EXCEL','EXCELSIO');
 AliasSet('WORD','WORDIUM');
 { demande 354 : PHP fichier.php parametres = WEBSRV /PSP fichier.php
   parametres (le PHP du Serveur Web en ligne de commande) }
 AliasSet('PHP','WEBSRV /PSP');
 { demande 364 : PYTHON = PYTHON3 (l'interpreteur Python 3 d'OS2-Zero
   s'appelle PYTHON3.EXE ; il n'y a pas de PYTHON.EXE, seulement le
   repertoire d'exemples C:\PYTHON, que CD PYTHON atteint toujours) }
 AliasSet('PYTHON','PYTHON3');
 { demande 387 : TPC fichier.PAS = OS2PC -tp7 -CD fichier.PAS (comme si
   l'on lancait TPC.EXE de Turbo Pascal 7 : programme MS-DOS) ; un vrai
   TPC.EXE, TPC.COM, TPC.CMD ou TPC.BAT (repertoire courant ou PATH)
   passe avant l'alias, voir TpcExternal }
 AliasSet('TPC',TpcAliasVal);
 AliasSet('..','CD ..');
 AliasSet('...','CD ..\..');
 F:=GetEnv('ALIASFILE');
 If F=''Then F:='C:\ALIAS.LST';
 If FileExist(F)Then AliasLoad(F,False,True);
 KeySync;
End;

{ S commence-t-il par un alias ? E : la commande obtenue, N : le nom }
Function AliasExpand(S:String;Var E,N:String):Boolean;
Var
 T,Rest,Args,Tail,V,R,W:String;
 K,I,D,NT,MaxU:Integer;
 Q,All:Boolean;
 Tok:Array[0..20]of String;
Begin
 AliasExpand:=False;
 E:='';N:='';
 T:=TrimL(S);
 If(T='')or(AliasN=0)Then Exit;
 K:=1;
 While(K<=Length(T))and Not(T[K]in CsAliasEnd)do Inc(K);
 N:=Copy(T,1,K-1);
 If(N='')or(N[1]='@')Then Exit;
 I:=AliasFind(N);
 If I=0Then Exit;
  { pas de remplacement d'un alias dans sa propre valeur }
 For D:=1 to AliasDepth do If StrToUpper(AliasStk[D])=StrToUpper(N)Then Exit;
  { demande 387 : un vrai programme TPC passe avant l'alias predefini }
 If TpcIsAlias(N)and TpcExternal Then Exit;
 V:=AliasVal[I];
 Rest:=Copy(T,K,255);
  { redirections et tube : gardes a la fin }
 Q:=False;K:=1;
 While K<=Length(Rest)do Begin
  If Rest[K]='"'Then Q:=Not Q Else
  If Not(Q)and(Rest[K]in CsRedir)Then Break;
  Inc(K);
 End;
 Args:=Copy(Rest,1,K-1);
 Tail:=Copy(Rest,K,255);
 Tok[0]:=N;NT:=0;K:=1;
 While K<=Length(Args)do Begin
  While(K<=Length(Args))and(Args[K]in CsBlank)do Inc(K);
  If K>Length(Args)Then Break;
  W:='';Q:=False;
  While(K<=Length(Args))and((Q)or Not(Args[K]in CsBlank))do Begin
   If Args[K]='"'Then Q:=Not Q;
   W:=W+Args[K];
   Inc(K);
  End;
  If NT<20 Then Begin
   Inc(NT);
   Tok[NT]:=W;
  End;
 End;
 R:='';MaxU:=0;All:=False;K:=1;
 While K<=Length(V)do Begin
  If(V[K]='%')and(K<Length(V))Then Begin
   If V[K+1]='%'Then Begin
    R:=R+'%';
    Inc(K,2);
    Continue;
   End;
   If V[K+1]in CsAmpStar Then Begin
    For I:=1 to NT do Begin
     If I>1 Then R:=R+' ';
     R:=R+Tok[I];
    End;
    All:=True;
    Inc(K,2);
    Continue;
   End;
   If V[K+1]in CsDigit Then Begin
    D:=Ord(V[K+1])-48;
    If(K+2<=Length(V))and(V[K+2]='&')Then Begin
     For I:=D to NT do Begin
      If I>D Then R:=R+' ';
      R:=R+Tok[I];
     End;
     All:=True;
     Inc(K,3);
     Continue;
    End;
    If D<=NT Then R:=R+Tok[D];
    If D>MaxU Then MaxU:=D;
    Inc(K,2);
    Continue;
   End;
  End;
  R:=R+V[K];
  Inc(K);
 End;
 If Not(All)Then For I:=MaxU+1 to NT do R:=R+' '+Tok[I];
 If Tail<>''Then R:=R+' '+Tail;
 E:=R;
 AliasExpand:=True;
End;

{ cote droit d'un tube (A | ALIAS) : une seule commande }
Function AliasPipe(S:String):String;
Var
 E,N:String;
Begin
 S:=TrimL(S);
 AliasPipe:=S;
 If(S<>'')and(S[1]='*')Then AliasPipe:=Copy(S,2,255) Else
 If AliasExpand(S,E,N)Then AliasPipe:=E;
End;

{ la ligne est-elle une commande ALIAS ? (les accents graves y protegent
  &, && et || comme les guillemets) }
Function AliasLine(L:String):Boolean;Begin
 L:=TrimL(L);
 If(L<>'')and(L[1]in CsStarAt)Then L:=Copy(L,2,255);
 AliasLine:=(StrToUpper(Copy(L,1,5))='ALIAS')and((Length(L)=5)or(L[6]in CsBlankSl));
End;

{ une commande d'une ligne (entre &, && et ||) : un alias en tete est
  remplace par sa valeur, executee comme une ligne (elle peut contenir
  plusieurs commandes) ; *NOM : sans alias }
Procedure RunSeg(S:String;Subst:Boolean);
Var
 E,N:String;
Begin
 S:=TrimL(S);
 If(S<>'')and(S[1]='*')Then Delete(S,1,1) Else
 If(AliasDepth<MaxAliasDepth)and AliasExpand(S,E,N)Then Begin
   { demande 387 : TPC /? (alias predefini) : aide courte de l'alias }
  If TpcIsAlias(N)and(TrimR(TrimL(Copy(TrimR(S),Length(N)+1,255)))='/?')Then Begin
   TpcHelp;
   ErrorLevel:=0;Inc(LevelSet);
   If((InCmd=0)or(Echo))and(Nested=0)Then WriteLn;
   Exit;
  End;
  Inc(AliasDepth);
  AliasStk[AliasDepth]:=N;
  RunLine(E,True);
  Dec(AliasDepth);
  Exit;
 End;
 If Subst Then CmdStr:=EnvSubst(S) Else CmdStr:=S;
 RunCommand;
End;

Procedure AliasCommand0;
Var
 P,N,V:String;
 Pause,Loaded,HasEq:Boolean;
 C:Char;
 I,K:Integer;
Begin
 P:=TrimL(ParamList);
 If P='/?'Then Begin
  WriteLn('ALIAS   Cette commande permet de d'#130'finir un alias (un raccourci) de commande.');
  WriteLn;
  WriteLn('Syntaxe : ALIAS [/P] [/R fichier [...]] [nom[=][valeur]]');
  WriteLn;
  WriteLn('  /P       Pause apr'#138's chaque page de la liste des alias.');
  WriteLn('  /R       Charger les alias des fichiers indiqu'#130's (lignes nom=valeur).');
  WriteLn('  nom      Nom de l''alias (sans ALIAS ni valeur : la liste tri'#130'e).');
  WriteLn('  valeur   Commande ex'#130'cut'#130'e quand le nom est tap'#130' ; %1 '#133' %9 : param'#138'tres,');
  WriteLn('           %& ou %* : tous les param'#138'tres ; `A & B` : plusieurs commandes.');
  WriteLn;
  WriteLn('ALIAS nom affiche la valeur ; ALIAS nom= ou UNALIAS nom supprime l''alias ;');
  WriteLn('*nom ex'#130'cute la commande nom sans alias. Alias pr'#130'd'#130'finis : EXCEL=EXCELSIO,');
  WriteLn('WORD=WORDIUM, PHP=WEBSRV /PSP, PYTHON=PYTHON3, TPC=OS2PC -tp7 -CD,');
  WriteLn('..=CD .., ...=CD ..\.. ;');
  WriteLn('fichier lu au d'#130'marrage : %ALIASFILE%,');
  WriteLn('sinon C:\ALIAS.LST (ALIAS > C:\ALIAS.LST garde les alias de la session).');
  WriteLn('Alias de touches : ALIAS @F5=texte ins'#138're le texte '#133' l''invite, ALIAS @@F5=commande');
  WriteLn('l''ex'#130'cute sans Entr'#130'e (@F1 '#133' @F12, @Alt-F5, @Ctrl-F5, @Shift-F5).');
  Exit;
 End;
 Pause:=False;Loaded:=False;
 While(Length(P)>=2)and(P[1]='/')do Begin
  C:=UpCase(P[2]);
  If(Length(P)>2)and Not(P[3]in CsBlankSl)Then C:='-';
  Case C of
   'P':Begin
    Pause:=True;
    P:=TrimL(Copy(P,3,255));
   End;
   'R':Begin
     { /R fichier [fichier...] : le reste de la ligne }
    P:=TrimL(Copy(P,3,255));
    If P=''Then Begin
     WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
     ErrorLevel:=1;Inc(LevelSet);
     Exit;
    End;
    ParamList:=P;
    I:=1;
    Repeat
     N:=ExtractParam(I);
     If N=''Then Break;
     If Not AliasLoad(N,False,False)Then Begin
      ErrorLevel:=1;Inc(LevelSet);
     End;
     Inc(I);
    Until False;
    Loaded:=True;
    P:='';
   End;
   Else Begin
    K:=1;
    While(K<=Length(P))and Not(P[K]in CsBlank)do Inc(K);
    WriteLn('Le parametre suivant est invalide : ',Copy(P,1,K-1));
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
  End;
 End;
 If P=''Then Begin
  If Loaded Then Exit;
  PgRows:=0;PgStop:=False;
  If(AliasN=0)and Not(RedirOn)Then WriteLn('Aucun alias n''est d'#130'fini.');
  For I:=1 to AliasN do PageLn(AliasName[I]+'='+AliasVal[I],Pause);
  Exit;
 End;
 AliasParse(P,N,V,HasEq);
 If V=''Then Begin
  If HasEq Then Begin
    { ALIAS nom= : supprimer }
   If Not AliasDel(N)Then Begin
    WriteLn('Alias introuvable : ',N);
    ErrorLevel:=1;Inc(LevelSet);
   End;
  End
   Else
  Begin
   K:=AliasFind(N);
   If K>0 Then WriteLn(AliasVal[K])
    Else
   Begin
    WriteLn('Alias introuvable : ',N);
    ErrorLevel:=1;Inc(LevelSet);
   End;
  End;
  Exit;
 End;
 If Not AliasSet(N,V)Then Begin
  ErrorLevel:=1;Inc(LevelSet);
 End;
End;

Procedure UnaliasCommand0;
Var
 P,N:String;
 Quiet,Done:Boolean;
 C:Char;
 I,K:Integer;
Begin
 P:=TrimL(ParamList);
 If P='/?'Then Begin
  WriteLn('UNALIAS Cette commande permet de supprimer des alias.');
  WriteLn;
  WriteLn('Syntaxe : UNALIAS [/Q] [/R fichier [...]] nom [...] | *');
  WriteLn;
  WriteLn('  /Q       Pas de message pour un alias introuvable.');
  WriteLn('  /R       Supprimer les alias nomm'#130's dans les fichiers (lignes nom=valeur).');
  WriteLn('  nom      Nom de l''alias '#133' supprimer.');
  WriteLn('  *        Supprimer tous les alias (les pr'#130'd'#130'finis aussi).');
  Exit;
 End;
 Quiet:=False;Done:=False;
 While(Length(P)>=2)and(P[1]='/')do Begin
  C:=UpCase(P[2]);
  If(Length(P)>2)and Not(P[3]in CsBlankSl)Then C:='-';
  Case C of
   'Q':Begin
    Quiet:=True;
    P:=TrimL(Copy(P,3,255));
   End;
   'R':Begin
    P:=TrimL(Copy(P,3,255));
    ParamList:=P;
    I:=1;
    Repeat
     N:=ExtractParam(I);
     If N=''Then Break;
     If Not AliasLoad(N,True,Quiet)Then Begin
      ErrorLevel:=1;Inc(LevelSet);
     End;
     Inc(I);
    Until False;
    Done:=True;
    P:='';
   End;
   Else Begin
    K:=1;
    While(K<=Length(P))and Not(P[K]in CsBlank)do Inc(K);
    WriteLn('Le parametre suivant est invalide : ',Copy(P,1,K-1));
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
  End;
 End;
 If P=''Then Begin
  If Not Done Then Begin
   WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
   ErrorLevel:=1;Inc(LevelSet);
  End;
  Exit;
 End;
 If P='*'Then Begin
  AliasN:=0;
  Exit;
 End;
 ParamList:=P;
 I:=1;
 Repeat
  N:=ExtractParam(I);
  If N=''Then Break;
  If Not AliasDel(N)Then Begin
   If Not Quiet Then WriteLn('Alias introuvable : ',N);
   ErrorLevel:=1;Inc(LevelSet);
  End;
  Inc(I);
 Until False;
End;

{ demande 236 : apres ALIAS et UNALIAS, les alias de touches sont passes
  au noyau }
Procedure AliasCommand;Begin
 AliasCommand0;
 KeySync;
End;

Procedure UnaliasCommand;Begin
 UnaliasCommand0;
 KeySync;
End;

{ ligne I (0 = la plus ancienne) de l'historique du noyau }
Function HistLine(I:LongInt):String;
Var
 B:Array[0..259]of Char;
 S:String;
 K:Integer;
Begin
 For K:=0 to 259 do B[K]:=#0;
 KTaskCtl(98,I,LongInt(@B),256);
 S:='';K:=0;
 While(K<255)and(B[K]<>#0)do Begin
  S:=S+B[K];
  Inc(K);
 End;
 HistLine:=S;
End;

{ ajouter une ligne a l'historique du noyau (comme une ligne tapee) }
Procedure HistPut(S:String);
Var
 B:Array[0..259]of Char;
 K:Integer;
Begin
 S:=TrimR(S);
 If S=''Then Exit;
 For K:=1 to Length(S)do B[K-1]:=S[K];
 B[Length(S)]:=#0;
 KTaskCtl(98,-2,LongInt(@B),0);
End;

{ demande 307 : HISTORY EDIT, plus bas (avec les commandes de 4DOS) }
Procedure HistEditCommand;Forward;

Procedure HistoryCommand;
Var
 P,F,L:String;
 Pause,Act:Boolean;
 C:Char;
 I,N:LongInt;
 K:Integer;
 T:Text;
Begin
 P:=TrimL(ParamList);
 If P='/?'Then Begin
  WriteLn('HISTORY Cette commande permet d''afficher ou de modifier l''historique des');
  WriteLn('        commandes (celui des fl'#138'ches haut et bas, 64 lignes).');
  WriteLn;
  WriteLn('Syntaxe : HISTORY [/A commande] [/F] [/P] [/R fichier]');
  WriteLn('          HISTORY EDIT');
  WriteLn;
  WriteLn('  /A commande  Ajouter la commande '#133' l''historique.');
  WriteLn('  /F           Effacer l''historique.');
  WriteLn('  /P           Pause apr'#138's chaque page de la liste.');
  WriteLn('  /R fichier   Ajouter les commandes du fichier (une par ligne).');
  WriteLn('  EDIT         Ouvrir l''historique dans l'''#130'diteur EDIT (document sans nom).');
  WriteLn;
  WriteLn('Sans /A, /F ni /R, la liste est affich'#130'e (la plus ancienne en premier) ;');
  WriteLn('HISTORY > fichier la garde, HISTORY /R fichier la reprend.');
  Exit;
 End;
  { demande 307 : HISTORY EDIT }
 If StrToUpper(TrimR(P))='EDIT'Then Begin
  HistEditCommand;
  Exit;
 End;
 Pause:=False;Act:=False;
 While(Length(P)>=2)and(P[1]='/')do Begin
  C:=UpCase(P[2]);
  If(Length(P)>2)and Not(P[3]in CsBlankSl)Then C:='-';
  Case C of
   'P':Begin
    Pause:=True;
    P:=TrimL(Copy(P,3,255));
   End;
   'F':Begin
    KTaskCtl(98,-3,0,0);
    Act:=True;
    P:=TrimL(Copy(P,3,255));
   End;
   'A':Begin
     { /A commande : tout le reste de la ligne }
    P:=TrimL(Copy(P,3,255));
    If P=''Then Begin
     WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
     ErrorLevel:=1;Inc(LevelSet);
     Exit;
    End;
    HistPut(P);
    Act:=True;
    P:='';
   End;
   'R':Begin
    P:=TrimL(Copy(P,3,255));
    ParamList:=P;
    F:=ExtractParam(1);
    If F=''Then Begin
     WriteLn('SYS1003: La syntaxe de la commande n''est pas correcte.');
     ErrorLevel:=1;Inc(LevelSet);
     Exit;
    End;
     { la suite de la ligne apres le nom du fichier }
    K:=1;
    If P[1]='"'Then Begin
     K:=2;
     While(K<=Length(P))and(P[K]<>'"')do Inc(K);
     Inc(K);
    End
     Else
    While(K<=Length(P))and Not(P[K]in CsBlank)do Inc(K);
    P:=TrimL(Copy(P,K,255));
    Assign(T,F);
    {$I-}Reset(T);{$I+}
    If IoResult<>0Then Begin
     WriteLn('Fichier introuvable : ',F);
     ErrorLevel:=1;Inc(LevelSet);
     Exit;
    End;
    While Not EOF(T)do Begin
     ReadLn(T,L);
     L:=TrimR(L);
     If TrimL(L)<>''Then HistPut(L);
    End;
    Close(T);
    Act:=True;
   End;
   Else Begin
    K:=1;
    While(K<=Length(P))and Not(P[K]in CsBlank)do Inc(K);
    WriteLn('Le parametre suivant est invalide : ',Copy(P,1,K-1));
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
  End;
 End;
 If P<>''Then Begin
  WriteLn('Le parametre suivant est invalide : ',P);
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 If Act Then Exit;
 PgRows:=0;PgStop:=False;
 N:=KTaskCtl(98,-1,0,0);
 For I:=0 to N-1 do PageLn(HistLine(I),Pause);
End;

{ Ligne de commandes enchainees : A & B (B apres A), A && B (B si A a
  reussi, ERRORLEVEL 0), A || B (B si A a echoue) ; les guillemets
  protegent & et |, ^& ecrit un & tel quel. && et || regardent si la
  commande precedente a reussi : code de retour 0 pour un programme (ou
  une commande introuvable : 1), toujours pour une commande interne qui
  ne fixe pas de code (ECHO, CD...). Sans separateur, la
  ligne est executee comme avant (une seule commande). Subst : remplacer
  les %variables% de chaque commande au moment de l'executer (%ERRORLEVEL%
  est alors celui de la commande precedente). }
Procedure RunLine(L:String;Subst:Boolean);
Var
 I:Integer;
 Q,Any:Boolean;
 Seg:String;
 Op,NextOp:Byte;
 N0:LongInt;
 LastOk:Boolean;
 BQ:Boolean;           { ALIAS : les accents graves protegent aussi }
Begin
 BQ:=AliasLine(L);
  { y a-t-il un separateur (ou un ^&) hors des guillemets ? }
 Any:=False;Q:=False;I:=1;
 While I<=Length(L)do Begin
  If(L[I]='"')or((BQ)and(L[I]='`'))Then Q:=Not Q Else
  If(BQ)and(L[I]='%')and(I<Length(L))and(L[I+1]='&')Then Inc(I) Else
  If(BQ)and(L[I]='%')and(I+1<Length(L))and(L[I+1]in CsDigit)and(L[I+2]='&')Then Inc(I,2) Else
  If(Not Q)and(L[I]='^')and(I<Length(L))and(L[I+1]='&')Then Begin
    { ^& : a ecrire tel quel (sans le ^) }
   Any:=True;
   Inc(I);
  End
   Else
  If(Not Q)and(((L[I]='&')and Not((I>1)and(L[I-1]='>')))or((L[I]='|')and(I<Length(L))and(L[I+1]='|')))Then Any:=True;
  Inc(I);
 End;
 If Not Any Then Begin
   { demande 233 : RunSeg remplace un alias par sa valeur }
  RunSeg(L,Subst);
  Exit;
 End;
 Op:=0;Seg:='';Q:=False;I:=1;LastOk:=True;
 While I<=Length(L)+1 do Begin
  NextOp:=255;
  If I>Length(L)Then NextOp:=0 Else
  If(L[I]='"')or((BQ)and(L[I]='`'))Then Begin
   Q:=Not Q;
   Seg:=Seg+L[I];
  End
   Else
   { ALIAS : %& et %n& (parametres de l'alias) ne separent rien }
  If(BQ)and(L[I]='%')and(I<Length(L))and(L[I+1]='&')Then Begin
   Seg:=Seg+'%&';
   Inc(I);
  End
   Else
  If(BQ)and(L[I]='%')and(I+1<Length(L))and(L[I+1]in CsDigit)and(L[I+2]='&')Then Begin
   Seg:=Seg+Copy(L,I,3);
   Inc(I,2);
  End
   Else
  If(Not Q)and(L[I]='^')and(I<Length(L))and(L[I+1]='&')Then Begin
   Seg:=Seg+L[I+1];
   Inc(I);
  End
   Else
   { demande 302 : le & de 2>&1 ne separe pas deux commandes }
  If(Not Q)and(L[I]='&')and Not((I>1)and(L[I-1]='>'))Then Begin
   NextOp:=0;
   If(I<Length(L))and(L[I+1]='&')Then Begin NextOp:=1;Inc(I);End;
  End
   Else
  If(Not Q)and(L[I]='|')and(I<Length(L))and(L[I+1]='|')Then Begin
   NextOp:=2;
   Inc(I);
  End
   Else
  Seg:=Seg+L[I];
  If NextOp<>255 Then Begin
    { fin d'une commande : l'executer selon la condition qui la precede }
   Seg:=TrimR(TrimL(Seg));
   If(Seg<>'')and((Op=0)or((Op=1)and LastOk)or((Op=2)and Not LastOk))Then Begin
    N0:=LevelSet;
     { pas de ligne vide entre les commandes enchainees : seulement apres
       la derniere, comme pour une commande seule }
    If I<=Length(L)Then Inc(Nested);
    RunSeg(Seg,Subst);
    If I<=Length(L)Then Dec(Nested);
     { reussite de cette commande : son code de retour si elle en a fixe
       un (programme, commande introuvable...), sinon reussie (ECHO...) }
    If LevelSet<>N0 Then LastOk:=ErrorLevel=0 Else LastOk:=True;
   End;
   If(Terminated)or(PendingGoto<>'')Then Exit;
   Op:=NextOp;
   Seg:='';
  End;
  Inc(I);
 End;
End;

{ SETLOCAL : sauver l'environnement et le repertoire courant. La copie
  est faite d'entrees ASCIIZ a la suite (un 0 de plus a la fin), copiees
  octet par octet : Move sur une variable String ne passe pas par l'octet
  de longueur sous OS2PC. }
Procedure SetLocalCommand;
Var
 N,K,I:Integer;
 Size,Ofs:LongInt;
 S:String;
 P:^Byte;
Begin
 If ParamList='/?'Then Begin
  WriteLn('SETLOCAL   Cette commande permet de sauver les variables d''environnement et');
  WriteLn('           le r'#130'pertoire courant ; ENDLOCAL les rend (et la fin du fichier');
  WriteLn('           de commandes aussi).');
  WriteLn;
  WriteLn('Syntaxe : SETLOCAL');
  Exit;
 End;
 If LocalN>=MaxLocal Then Begin
  WriteLn('SYS1063: Trop de SETLOCAL imbriqu'#130's (',MaxLocal,' au plus).');
  Exit;
 End;
 N:=EnvCount;
 Size:=1;
 For K:=1 to N do Begin
  S:=EnvStr(K);
  Size:=Size+Length(S)+1;
 End;
 Inc(LocalN);
 GetMem(LocalEnv[LocalN],Size);
 LocalSize[LocalN]:=Size;
 Ofs:=0;
 For K:=1 to N do Begin
  S:=EnvStr(K);
  For I:=1 to Length(S)do Begin
   If Ofs<Size-1 Then Begin
    P:=Pointer(LongInt(LocalEnv[LocalN])+Ofs);
    P^:=Ord(S[I]);
    Inc(Ofs);
   End;
  End;
  If Ofs<Size-1 Then Begin
   P:=Pointer(LongInt(LocalEnv[LocalN])+Ofs);
   P^:=0;
   Inc(Ofs);
  End;
 End;
 P:=Pointer(LongInt(LocalEnv[LocalN])+Ofs);
 P^:=0;
 {$I-}GetDir(0,LocalDir[LocalN]);{$I+}
 If IoResult<>0Then LocalDir[LocalN]:='';
End;

{ Entree ASCIIZ a la position Ofs de la derniere copie SETLOCAL ; Ofs
  avance apres l'entree ; '' a la fin }
Function LocalItem(Var Ofs:LongInt):String;
Var
 S:String;
 P:^Byte;
Begin
 S:='';
 While Ofs<LocalSize[LocalN]do Begin
  P:=Pointer(LongInt(LocalEnv[LocalN])+Ofs);
  Inc(Ofs);
  If P^=0Then Break;
  If Length(S)<255Then S:=S+Chr(P^);
 End;
 LocalItem:=S;
End;

{ La variable Name est-elle dans la copie du dernier SETLOCAL ? }
Function LocalHas(Name:String):Boolean;
Var
 Ofs:LongInt;
 S:String;
Begin
 LocalHas:=False;
 Ofs:=0;
 Repeat
  S:=LocalItem(Ofs);
  If S=''Then Exit;
  If EnvName(S)=Name Then Begin
   LocalHas:=True;
   Exit;
  End;
 Until Ofs>=LocalSize[LocalN];
End;

{ Rendre l'environnement et le repertoire du dernier SETLOCAL }
Procedure EndLocalPop;
Var
 K,N:Integer;
 Ofs:LongInt;
 S,V:String;
 Found:Boolean;
Begin
 If LocalN=0Then Exit;
 { variables creees depuis SETLOCAL : supprimees }
 Repeat
  Found:=False;
  N:=EnvCount;
  For K:=1 to N do Begin
   S:=EnvStr(K);
   If(S<>'')and Not LocalHas(EnvName(S))Then Begin
    PutEnv(EnvName(S),'');
    Found:=True;
    Break;
   End;
  End;
 Until Not Found;
 { variables sauvees : remises a leur valeur }
 Ofs:=0;
 Repeat
  S:=LocalItem(Ofs);
  If S=''Then Break;
  If Pos('=',S)>0Then Begin
   V:=Copy(S,Pos('=',S)+1,255);
   If GetEnv(EnvName(S))<>V Then PutEnv(EnvName(S),V);
  End;
 Until Ofs>=LocalSize[LocalN];
 If LocalDir[LocalN]<>''Then Begin
  {$I-}ChDir(LocalDir[LocalN]);{$I+}
  If IoResult<>0Then;
 End;
 FreeMem(LocalEnv[LocalN],LocalSize[LocalN]);
 Dec(LocalN);
End;

Procedure EndLocalCommand;Begin
 If ParamList='/?'Then Begin
  WriteLn('ENDLOCAL   Cette commande permet de rendre les variables d''environnement et');
  WriteLn('           le r'#130'pertoire courant sauv'#130's par le dernier SETLOCAL.');
  WriteLn;
  WriteLn('Syntaxe : ENDLOCAL');
  Exit;
 End;
 If(LocalN=0)or((InCmd>0)and(LocalN<=BatLocal[InCmd]))Then Begin
  WriteLn('SYS1064: ENDLOCAL sans SETLOCAL dans ce fichier de commandes.');
  Exit;
 End;
 EndLocalPop;
End;

{ EXTPROC : valable seulement en premiere ligne d'un fichier .CMD (voir
  RunBatch) }
Procedure ExtProcCommand;Begin
 WriteLn('EXTPROC   Cette directive, en premi'#138're ligne d''un fichier de commandes,');
 WriteLn('          d'#130'signe l''interpr'#130'teur qui l''ex'#130'cute '#133' la place de CMD.EXE :');
 WriteLn('          il est lanc'#130' avec ses arguments, le nom du fichier de commandes');
 WriteLn('          puis les param'#138'tres de celui-ci.');
 WriteLn;
 WriteLn('Syntaxe : EXTPROC [unit'#130':][chemin]nomfich [arguments]');
 If ParamList<>'/?'Then Begin
  WriteLn;
  WriteLn('SYS1003: EXTPROC n''est accept'#130' qu''en premi'#138're ligne d''un fichier de commandes.');
 End;
End;

{ TRACE ON|OFF [codes] [/P:pid] [/S] [/R] [/C] : tracage du systeme
  (noyau, KrnTaskCtl 109) ; TRACE seul : etat (KrnTaskCtl 110) ; les
  evenements se lisent avec TRACEFMT }
Procedure TraceCommand;
Const
 Names:Array[1..9]of String[7]=('PROC','THREAD','MODULE','FILE','SESSION','EXCEPT','VDM','MEM','LOG');
Var
 B:Array[0..255]of Char;
 St:Array[0..15]of LongInt;
 S,T:String;
 K,R,N:Integer;
 U:String;
Begin
 S:=TrimR(TrimL(ParamList));
 If S='/?'Then Begin
  WriteLn('TRACE   Cette commande permet d''activer ou d''arr'#136'ter le tra'#135'age du syst'#138'me.');
  WriteLn;
  WriteLn('Syntaxe : TRACE OFF|ON [code[,code...]] [/P:pid|/P:ALL] [/S] [/R] [/C]');
  WriteLn;
  WriteLn('  ON|OFF  Activer ou arr'#136'ter (sans code : tous les codes).');
  WriteLn('  code    Code majeur (1 '#133' 255, ou majeur.mineur) ou nom : PROC, THREAD,');
  WriteLn('          MODULE, FILE, SESSION, EXCEPT, VDM, MEM, LOG, ALL.');
  WriteLn('  /P:pid  Ne tracer que le processus pid (/P:ALL : tous).');
  WriteLn('  /S      Suspendre (les d'#130'finitions sont gard'#130'es).    /R  Reprendre.');
  WriteLn('  /C      Vider le tampon (TRACEBUF= de CONFIG.SYS).');
  WriteLn;
  WriteLn('Les '#130'v'#130'nements se lisent avec TRACEFMT (du plus r'#130'cent au plus ancien).');
  Exit;
 End;
 If S=''Then Begin
  KTaskCtl(110,LongInt(@St),0,0);
  If St[0]=0Then WriteLn('TRACE : inactif')
   Else If St[14]<>0Then WriteLn('TRACE : suspendu (/R pour reprendre)')
   Else WriteLn('TRACE : actif');
  If St[1]=0Then WriteLn('  Processus : tous')
            Else WriteLn('  Processus : ',St[1]);
  T:='';
  For K:=1 to 9 do
   If(St[6+K Shr 5]And(1 Shl(K And 31)))<>0Then T:=T+' '+Names[K];
  { codes numeriques 10 a 255 (aucun point de tracage du noyau) : tous
    d'un coup, ou leur liste }
  N:=0;
  For K:=10 to 255 do
   If(St[6+K Shr 5]And(1 Shl(K And 31)))<>0Then Inc(N);
  If N=246Then T:=T+' 10-255'
  Else If N>0Then
   For K:=10 to 255 do
    If((St[6+K Shr 5]And(1 Shl(K And 31)))<>0)and(Length(T)<200)Then Begin
     Str(K,U);
     T:=T+' '+U;
    End;
  If T=''Then T:=' aucun';
  WriteLn('  Codes     :',T);
  WriteLn('  Tampon    : ',St[5]*4,' Ko (',St[2],' '#130'v'#130'nements), ',St[3],' gard'#130's, ',St[4],' en tout');
  Exit;
 End;
 For K:=1 to Length(S)do B[K-1]:=S[K];
 B[Length(S)]:=#0;
 R:=KTaskCtl(109,LongInt(@B),0,0);
 If R<>0Then Begin
  WriteLn('SYS0087: Le param'#138'tre ',S,' n''est pas valable.');
  ErrorLevel:=1;Inc(LevelSet);
 End;
End;

{ =====================================================================
  Commandes de 4DOS : DESCRIBE, COLOR, BEEP et CTTY (demandes 294 a 297)
  ===================================================================== }
{$IFDEF OS2PC}
Function DosBeep(F,D:LongInt):LongInt; External 'DOSCALLS';
Function VioSetState(P,H:LongInt):LongInt; External 'VIOCALLS';
{$ELSE}
Function DosBeep(F,D:LongInt):LongInt;Begin Delay(D);DosBeep:=0;End;
Function VioSetState(P,H:LongInt):LongInt;Begin VioSetState:=1;End;
{$ENDIF}

{ --- DESCRIBE fichier ["description"] ... (demande 294) ---
  Chaque description entre guillemets s'applique aux fichiers nommes
  avant elle (jokers acceptes, repertoires compris) ; un texte entre
  guillemets sans fichier avant lui est un nom de fichier (nom long avec
  des espaces). Un fichier sans description : la description est
  demandee, la ligne d'edition du noyau commence avec l'ancienne
  (DescStuff : ses caracteres sont mis dans le clavier de la session,
  KrnSesCtl 19, 60 au plus) ; une description vide la supprime (Echap
  efface la ligne) ; en plein ecran, Ctrl+C puis Entree arrete sans rien
  changer (le noyau ne note Ctrl+C que pour le clavier de la session au
  premier plan, KrnKbdCtl 11). Les descriptions vont dans le
  DESCRIPT.ION du repertoire de chaque fichier (DescSetFile) ; un volume
  en lecture seule donne un message et ERRORLEVEL 1. }
Const
 DscMaxTok=32;
 DscMaxHit=512;
Var
 DscN:LongInt;
 DscTok:Array[1..DscMaxTok]of String;
 DscQ:Array[1..DscMaxTok]of Boolean;   { parametre entre guillemets }
 DscHit:Array[1..DscMaxHit]of PDescLine;
 DscHitN:LongInt;
 DscErr,DscStop:Boolean;

Procedure DscFreeHits;
Var
 K:LongInt;
Begin
 For K:=1 to DscHitN do FreeMem(DscHit[K],Length(DscHit[K]^)+1);
 DscHitN:=0;
End;

{ les noms qui vont avec Spec, releves avant tout traitement (une seule
  recherche FindFirst a la fois) }
Procedure DscCollect(Const Spec:String);
Var
 Info:SearchRec;
Begin
 DscFreeHits;
 FindFirst(Spec,AnyFile,Info);
 While DosError=0do Begin
  If((Info.Attr and VolumeID)=0)and(Info.Name<>'.')and(Info.Name<>'..')and
    (Info.Name<>'')and(StrToUpper(Info.Name)<>DescFName)and(DscHitN<DscMaxHit)Then Begin
   Inc(DscHitN);
   GetMem(DscHit[DscHitN],Length(Info.Name)+1);
   DscHit[DscHitN]^:=Info.Name;
  End;
  FindNext(Info);
 End;
 FindClose(Info);
End;

{ ligne d'edition du noyau commencee avec S (ancienne description) }
Procedure DescStuff(Const S:String);
{$IFDEF OS2PC}
Var
 Kv:Array[0..1]of LongInt;
 Ses,K:LongInt;
{$ENDIF}
Begin
 {$IFDEF OS2PC}
  Ses:=KSesCtl(1,0,0);
  For K:=1 to Length(S)do Begin
   If K>60 Then Break;
   Kv[0]:=Ord(S[K]);Kv[1]:=0;
   If KSesCtl(19,Ses,LongInt(@Kv))=0Then Break;
  End;
 {$ENDIF}
End;

Procedure DscApply(Const Spec,Desc:String;Ask:Boolean);
Var
 K:LongInt;
 Path,Old,NewD:String;
 E:Integer;
Begin
 DscCollect(Spec);
 If DscHitN=0Then Begin
  WriteLn('Fichier introuvable : ',Spec);
  ErrorLevel:=2;Inc(LevelSet);
  Exit;
 End;
 For K:=1 to DscHitN do Begin
  If(DscErr)or(DscStop)Then Break;
  Path:=DirPart(Spec)+DscHit[K]^;
  If(Ask)Then Begin
   Old:=DescOfFile(Path);
   Write('Description de ',DscHit[K]^,' : ');
   KKbdCtl(11,1);
   DescStuff(Old);
   ReadLn(NewD);
   If KKbdCtl(11,0)<>0Then Begin
    KKbdCtl(3,0);
    WriteLn('^C');
    DscStop:=True;
    Break;
   End;
   NewD:=TrimR(TrimL(NewD));
  End
   Else
  NewD:=TrimR(TrimL(Desc));
  E:=DescSetFile(Path,NewD);
  If E<>0Then Begin
   WriteLn('DESCRIBE : impossible d'''#130'crire ',DescDir,DescFName,' : ',GetErrorMessage(E));
   ErrorLevel:=1;Inc(LevelSet);
   DscErr:=True;
  End;
 End;
End;

{ parametres de DESCRIBE, avec leurs guillemets (ExtractParam les retire) }
Procedure DscSplit;
Var
 K:LongInt;
 T:String;
 Q:Boolean;
Begin
 DscN:=0;K:=1;
 While K<=Length(ParamList)do Begin
  While(K<=Length(ParamList))and(ParamList[K]in CsBlank)do Inc(K);
  If K>Length(ParamList)Then Break;
  T:='';Q:=False;
  If ParamList[K]='"'Then Begin
   Q:=True;
   Inc(K);
   While(K<=Length(ParamList))and(ParamList[K]<>'"')do Begin
    T:=T+ParamList[K];
    Inc(K);
   End;
   Inc(K);
  End
   Else
  While(K<=Length(ParamList))and Not(ParamList[K]in CsBlank)do Begin
   T:=T+ParamList[K];
   Inc(K);
  End;
  If DscN<DscMaxTok Then Begin
   Inc(DscN);
   DscTok[DscN]:=T;
   DscQ[DscN]:=Q;
  End;
 End;
End;

Procedure DescribeCommand;
Var
 K,M,First:LongInt;
Begin
 DscSplit;
 If(DscN=0)or((DscTok[1]='/?')and Not DscQ[1])Then Begin
  WriteLn('DESCRIBE   Cette commande permet de cr'#130'er, de modifier ou de supprimer la');
  WriteLn('           description d''un fichier (affich'#130'e par DIR), comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : DESCRIBE fichier ["description"] ...');
  WriteLn;
  WriteLn('  fichier      Fichier(s) ou r'#130'pertoire(s) (* et ? accept'#130's ; nom avec des');
  WriteLn('               espaces entre guillemets).');
  WriteLn('  description  Description (entre guillemets) des fichiers nomm'#130's avant elle ;');
  WriteLn('               "" la supprime. Sans description, elle est demand'#130'e (ligne');
  WriteLn('               d'''#130'dition avec l''ancienne ; vide : supprim'#130'e).');
  WriteLn;
  WriteLn('Les descriptions sont gard'#130'es dans le fichier cach'#130' DESCRIPT.ION du');
  WriteLn('r'#130'pertoire ; COPY, REN et DEL les font suivre. Exemples :');
  WriteLn('  DESCRIBE LISEZMOI.TXT "Notes de la version"');
  WriteLn('  DESCRIBE *.CMD "Fichier de commandes" A.TXT "Premier essai"');
  If DscN=0Then Begin
   ErrorLevel:=1;Inc(LevelSet);
  End;
  Exit;
 End;
 DscErr:=False;DscStop:=False;
 First:=1;
 For K:=1 to DscN do
  If(DscQ[K])and(K>First)Then Begin
   For M:=First to K-1 do If Not(DscErr or DscStop)Then DscApply(DscTok[M],DscTok[K],False);
   First:=K+1;
  End;
 For M:=First to DscN do If Not(DscErr or DscStop)Then DscApply(DscTok[M],'',True);
 DscFreeHits;
 DescFree;
End;

{ --- COLOR [[BRIght] [BLInk] texte ON fond] [BORder bordure] (demande 295) ---
  Noms de couleurs de 4DOS (Black, Blue, Green, Cyan, Red, Magenta,
  Yellow, White ; Brown, Gray et Grey en plus) ou en francais (Noir,
  Bleu, Vert, Cyan, Rouge, Magenta, Jaune, Brun, Blanc, Gris), trois
  lettres au moins ; BRIght (BRIllant) : texte intense ; BLInk
  (CLIgnotant), ou BRIght devant le fond : bit 7 de l'attribut (en plein
  ecran, OS2-Zero est en mode "fond intense" : le fond devient clair au
  lieu de clignoter ; sans effet dans une fenetre OS/2 et dans un
  terminal, ou le noyau n'envoie pas le bit 7) ; ON (ou SUR) entre le texte et le fond ; BORder
  (BORdure) : couleur du cadre de l'ecran (VioSetState type 1, en plein
  ecran au premier plan seulement ; ignoree dans une fenetre OS/2 ou un
  terminal). COLOR 1F (style de Windows : fond puis texte en hexadecimal)
  est aussi accepte. Sans parametre : la couleur courante. }
Const
 ColNameN=19;
 ColName:Array[1..ColNameN]of String[7]=('BLACK','BLUE','GREEN','CYAN','RED','MAGENTA',
  'YELLOW','WHITE','BROWN','GRAY','GREY','NOIR','BLEU','VERT','ROUGE','JAUNE','BRUN',
  'BLANC','GRIS');
 ColVal:Array[1..ColNameN]of Byte=(0,1,2,3,4,5,6,7,6,7,7,0,1,2,4,6,6,7,7);
 ColShow:Array[0..7]of String[7]=('Black','Blue','Green','Cyan','Red','Magenta','Yellow','White');

Function ColorOf(W:String;Var C:Byte):Boolean;
Var
 K:LongInt;
Begin
 ColorOf:=False;
 If Length(W)<3Then Exit;
 For K:=1 to ColNameN do
  If W=Copy(ColName[K],1,Length(W))Then Begin
   C:=ColVal[K];
   ColorOf:=True;
   Exit;
  End;
End;

{ W est-il une abreviation (3 lettres au moins) de Key ? }
Function ColKey(Const W,Key:String):Boolean;Begin
 ColKey:=(Length(W)>=3)and(W=Copy(Key,1,Length(W)));
End;

Procedure ColorCommand;
Var
 T:Array[1..12]of String[20];
 N,K,State,V:LongInt;
 Fg,Bg,Bc,C:Byte;
 Bright,Blink,BgBright,HasFg,HasBc,Ok:Boolean;
 S:String;
 St:Array[0..2]of Word;
Begin
 N:=0;
 Repeat
  S:=ExtractParam(N+1);
  If S<>''Then Begin
   Inc(N);
   T[N]:=StrToUpper(S);
  End;
 Until(S='')or(N>=12);
 If(N>0)and(T[1]='/?')Then Begin
  WriteLn('COLOR   Cette commande permet de d'#130'finir la couleur du texte et de son');
  WriteLn('        arri'#138're-plan (et du cadre de l'''#130'cran), comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]');
  WriteLn('          COLOR fond_texte   (style de Windows, ex. COLOR 1F)');
  WriteLn;
  WriteLn('  texte, fond, cadre  Black, Blue, Green, Cyan, Red, Magenta, Yellow (Brown),');
  WriteLn('                      White (Gray) ; ou Noir, Bleu, Vert, Rouge, Jaune, Blanc...');
  WriteLn('  BRIght  Texte en surbrillance (BRIght devant le fond : fond intense).');
  WriteLn('  BLInk   Texte clignotant (bit 7 ; en plein '#130'cran OS2-Zero : fond intense).');
  WriteLn('  BORder  Couleur du cadre de l'''#130'cran (plein '#130'cran seulement).');
  WriteLn;
  WriteLn('Sans param'#138'tre : la couleur courante. Exemple : COLOR BRI WHI ON BLU');
  Exit;
 End;
 If N=0Then Begin
  S:='COLOR ';
  If(CmdAttr and 8)<>0Then S:=S+'BRIGHT ';
  If(CmdAttr and $80)<>0Then S:=S+'BLINK ';
  WriteLn(S,ColShow[CmdAttr and 7],' ON ',ColShow[(CmdAttr shr 4)and 7]);
  Exit;
 End;
  { style de Windows : un ou deux chiffres hexadecimaux (fond, texte) }
 If(N=1)and(Length(T[1])<=2)Then Begin
  Ok:=True;V:=0;
  For K:=1 to Length(T[1])do
   If T[1][K]in CsDigit Then V:=V*16+Ord(T[1][K])-48 Else
   If(T[1][K]>='A')and(T[1][K]<='F')Then V:=V*16+Ord(T[1][K])-55
                                    Else Ok:=False;
  If(Ok)Then Begin
   If(V shr 4)=(V and 15)Then Begin
    WriteLn('COLOR : le texte et le fond ont la m'#136'me couleur.');
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
   CmdAttr:=V;
   ApplyAttr(CmdAttr);
   Exit;
  End;
 End;
  { syntaxe de 4DOS : etat 0 avant le texte, 1 attend ON, 2 attend le
    fond, 3 apres le fond (seul BORder peut suivre) }
 State:=0;Fg:=7;Bg:=0;Bc:=0;
 Bright:=False;Blink:=False;BgBright:=False;HasFg:=False;HasBc:=False;
 K:=1;
 While K<=N do Begin
  S:=T[K];
  If((State=0)or(State=3))and(ColKey(S,'BORDER')or ColKey(S,'BORDURE'))Then Begin
   Inc(K);
   If(K>N)or Not ColorOf(T[K],Bc)Then Begin
    If K>N Then WriteLn('COLOR : couleur du cadre manquante.')
           Else WriteLn('COLOR : couleur inconnue : ',T[K]);
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
   HasBc:=True;
  End
   Else
  If(State=0)and(ColKey(S,'BRIGHT')or ColKey(S,'BRILLANT'))Then Bright:=True Else
  If(State=0)and(ColKey(S,'BLINK')or ColKey(S,'CLIGNOTANT'))Then Blink:=True Else
  If(State=2)and(ColKey(S,'BRIGHT')or ColKey(S,'BRILLANT'))Then BgBright:=True Else
  If(State=1)and((S='ON')or(S='SUR'))Then State:=2 Else
  If((State=0)or(State=2))and ColorOf(S,C)Then Begin
   If State=0Then Begin
    Fg:=C;HasFg:=True;State:=1;
   End
    Else
   Begin
    Bg:=C;State:=3;
   End;
  End
   Else
  Begin
   If(State=0)or(State=2)Then WriteLn('COLOR : couleur inconnue : ',S)
                         Else WriteLn('COLOR : param'#138'tre inattendu : ',S);
   WriteLn('Syntaxe : COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]');
   ErrorLevel:=1;Inc(LevelSet);
   Exit;
  End;
  Inc(K);
 End;
 If(State=1)or(State=2)or((State=0)and Not(HasBc))Then Begin
  WriteLn('Syntaxe : COLOR [[BRIght] [BLInk] texte ON fond] [BORder cadre]');
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 If(HasFg)Then Begin
  CmdAttr:=Fg or(Bg shl 4);
  If(Bright)Then CmdAttr:=CmdAttr or 8;
  If(Blink)or(BgBright)Then CmdAttr:=CmdAttr or $80;
  ApplyAttr(CmdAttr);
 End;
 If(HasBc)Then Begin
  {$IFDEF OS2PC}
    { cadre (overscan) : seulement en plein ecran au premier plan (dans une
      fenetre OS/2, l'ecran est celui de Presentation Manager) }
   If(KSesCtl(30,0,0)=0)and(KSesCtl(0,0,0)=KSesCtl(1,0,0))Then Begin
    St[0]:=6;St[1]:=1;St[2]:=Bc;
    VioSetState(LongInt(@St),0);
   End;
  {$ENDIF}
 End;
End;

{ --- BEEP [frequence duree ...] (demande 296) ---
  Sans parametre : le bip habituel (440 Hz pendant 2/18 s ; dans un
  terminal, le caractere BEL, que le terminal fait sonner). Sinon, des
  paires frequence (Hz) / duree (en 1/18 s, comme 4DOS) jouees dans
  l'ordre sur le haut-parleur du PC (DosBeep) ; une frequence de 0 (ou
  inferieure a 37 Hz, le minimum de DosBeep) donne un silence de la
  duree ; une frequence seule a la fin dure 2/18 s. Ctrl+C arrete. }
Procedure BeepCommand;
Const
 BeepMax=64;
Var
 S:String;
 Vals:Array[1..BeepMax]of LongInt;
 N,K,F,D,Ms:LongInt;
 E:Integer;
Begin
 S:=ExtractParam(1);
 If S='/?'Then Begin
  WriteLn('BEEP   Cette commande permet d'''#130'mettre un son par le haut-parleur du PC,');
  WriteLn('       comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : BEEP [fr'#130'quence dur'#130'e ...]');
  WriteLn;
  WriteLn('  fr'#130'quence  Fr'#130'quence en Hertz (37 '#133' 32767 ; 0 : silence).');
  WriteLn('  dur'#130'e      Dur'#130'e en 1/18 de seconde (2 si absente).');
  WriteLn;
  WriteLn('Sans param'#138'tre : le bip habituel. Les paires sont jou'#130'es dans l''ordre ;');
  WriteLn('Ctrl+C arr'#136'te. Exemple : BEEP 262 4 330 4 392 4 523 8');
  Exit;
 End;
 If S=''Then Begin
  {$IFDEF OS2PC}
   If KSesCtl(30,0,0)=1Then Write(#7)
                       Else DosBeep(440,111);
  {$ELSE}
   Write(#7);
  {$ENDIF}
  Exit;
 End;
 N:=0;
 Repeat
  S:=ExtractParam(N+1);
  If S<>''Then Begin
   Val(S,F,E);
   If(E<>0)or(F<0)or(F>32767)Then Begin
    WriteLn('BEEP : param'#138'tre invalide : ',S);
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
   Inc(N);
   Vals[N]:=F;
  End;
 Until(S='')or(N>=BeepMax);
 KKbdCtl(11,1);
 K:=1;
 While K<=N do Begin
  F:=Vals[K];
  If K<N Then D:=Vals[K+1] Else D:=2;
  Ms:=(D*1000+9)Div 18;
  If Ms>0Then Begin
   If F>=37Then DosBeep(F,Ms)
           Else Delay(Ms);
  End;
  If UserBreak Then Break;
  Inc(K,2);
 End;
End;

{ --- CTTY peripherique (demande 297) ---
  CTTY COM1 (ou AUX) : la console serie du noyau (COM1, 115200 bauds)
  devient celle de la session de CMD.EXE (KrnSesCtl 40) : les sorties de
  CMD et des programmes qu'il lance vont aussi sur le port, les touches
  recues par COM1 vont a CMD ; l'ecran de la session (plein ecran ou
  fenetre OS/2) continue d'afficher et son clavier de servir. CTTY CON
  (tape sur COM1 ou sur la session) rend le port : la console serie est
  fermee, la prochaine touche recue par COM1 en ouvre une autre (session
  CMD.EXE neuve). COM1 deja console d'une autre session (une touche
  recue sur le port a ouvert la console serie), port absent, SET
  SERIALCONSOLE=NON ou session SSH : message, ERRORLEVEL 1. COM2 a COM4
  ne sont pas des terminaux du systeme (les programmes les pilotent
  eux-memes, ex. TM) : refuses. }
Procedure CttyRewin;
Var
 Y,T:LongInt;
Begin
  { fenetre de defilement : tout l'ecran avec un terminal (sinon le texte
    pose cellule par cellule n'irait pas au port), lignes 2 a la fin sans }
 Y:=WhereY+Hi(WindMin);
 T:=ScrollTop;
 Window(1,T,Lo(WindMax)+1,CmdRows);
 Y:=Y-T+1;
 If Y<1Then Y:=1;
 GotoXY(1,Y);
 If T=2Then HelpLine;
End;

Procedure CTTYCommand;
Var
 S:String;
 R,Ses:LongInt;
Begin
 S:=StrToUpper(ExtractParam(1));
 If S='/?'Then Begin
  WriteLn('CTTY   Cette commande permet de changer le p'#130'riph'#130'rique d''entr'#130'e et de sortie');
  WriteLn('       de l''interpr'#130'teur de commandes.');
  WriteLn;
  WriteLn('Syntaxe : CTTY [COM1 | AUX | CON]');
  WriteLn;
  WriteLn('  COM1, AUX  La console s'#130'rie (COM1, 115200 bauds) devient celle de cette');
  WriteLn('             session : CMD y lit les commandes et y '#130'crit (l'''#130'cran continue');
  WriteLn('             d''afficher).');
  WriteLn('  CON        Rendre le port s'#130'rie : la console revient au clavier et '#133' l'''#130'cran.');
  WriteLn;
  WriteLn('Sans param'#138'tre : la console courante. COM2 '#133' COM4 ne sont pas des terminaux');
  WriteLn('du syst'#138'me.');
  Exit;
 End;
 If(S<>'')and(S[Length(S)]=':')Then Delete(S,Length(S),1);
 {$IFDEF OS2PC}
 If S=''Then Begin
  If KSesCtl(40,0,0)=1Then
   WriteLn('CTTY : la console de l''interpr'#130'teur est COM1 (CTTY CON pour la rendre).')
  Else If KSesCtl(30,0,0)=1Then
   WriteLn('CTTY : la console de l''interpr'#130'teur est un terminal SSH.')
  Else
   WriteLn('CTTY : la console de l''interpr'#130'teur est CON (clavier et '#130'cran).');
  Exit;
 End;
 If(S='COM1')or(S='AUX')Then Begin
  Ses:=-1;
  R:=KSesCtl(40,1,LongInt(@Ses));
  Case R of
   1:Begin
    CttyRewin;
    WriteLn('CTTY : console de l''interpr'#130'teur sur COM1 (CTTY CON pour revenir).');
   End;
   2:WriteLn('CTTY : COM1 est d'#130'j'#133' la console de cette session.');
   -1:WriteLn('CTTY : pas de port s'#130'rie COM1.');
   -2:WriteLn('CTTY : COM1 est r'#130'serv'#130' au journal du noyau (SET SERIALCONSOLE=NON).');
   -3:WriteLn('CTTY : la session a d'#130'j'#133' un terminal (SSH) ; CTTY COM1 n''y est pas permis.');
   -4:WriteLn('CTTY : COM1 sert d'#130'j'#133' de console '#133' la session ',Ses,
              ' (EXIT ou CTTY CON sur COM1).');
   Else WriteLn('CTTY : ce noyau ne permet pas CTTY.');
  End;
  If R<=0Then Begin
   ErrorLevel:=1;Inc(LevelSet);
  End;
 End
  Else
 If S='CON'Then Begin
  R:=KSesCtl(40,2,0);
  If R=1Then Begin
   CttyRewin;
   WriteLn('CTTY : la console de l''interpr'#130'teur est revenue au clavier et '#133' l'''#130'cran.');
  End
  Else If KSesCtl(30,0,0)=1Then
   WriteLn('CTTY : la session est un terminal SSH ; CTTY CON ne rend que la console s'#130'rie COM1.')
  Else
   WriteLn('CTTY : la console de l''interpr'#130'teur est d'#130'j'#133' CON.');
 End
  Else
 Begin
  If(S='COM2')or(S='COM3')or(S='COM4')Then
   WriteLn('CTTY : ',S,' n''est pas un terminal du syst'#138'me (seul COM1, la console s'#130'rie du noyau).')
  Else
   WriteLn('CTTY : p'#130'riph'#130'rique inconnu : ',S,' (COM1, AUX ou CON)');
  ErrorLevel:=1;Inc(LevelSet);
 End;
 {$ELSE}
 WriteLn('CTTY : seulement sous OS2-Zero.');
 {$ENDIF}
End;

Procedure UnknownCommand;Forward;

{ =====================================================================
  Demandes 307 a 311 : HISTORY EDIT, et les commandes REBOOT, PUSHD,
  POPD (avec DIRS) et FREE de 4DOS
  ===================================================================== }
{$IFDEF OS2PC}
Function DosShutdown(Reserved:LongInt):LongInt; External 'DOSCALLS';
Function KDiskCtl(Op,P1,P2:LongInt):LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';
Function GetDiskFreeSpaceA(PRoot,PSpc,PBps,PFree,PTotal:LongInt):LongInt; External 'DOSCALLS';
{$ELSE}
Function DosShutdown(Reserved:LongInt):LongInt;Begin DosShutdown:=0;End;
Function KDiskCtl(Op,P1,P2:LongInt):LongInt;Begin KDiskCtl:=0;End;
{$ENDIF}

{ texte selon la langue (SET LANGUAGE=EN : anglais ; francais sinon) }
Function Tr2(Const Fr,En:String):String;Begin
 If Language=_English Then Tr2:=En
                      Else Tr2:=Fr;
End;

{ --- HISTORY EDIT (demande 307) ---
  L'historique de l'editeur de ligne du noyau (KrnTaskCtl 98, celui que
  HISTORY affiche) est ecrit dans un fichier temporaire, HISTEDIT.TMP du
  repertoire de %TEMP% (sinon %TMP%, sinon C:\, comme les fichiers des
  tubes), qui devient l'entree standard d'EDIT (StdInOpen :
  SetStdHandle(-10), heritee par le programme lance). EDIT, lance sans
  nom de fichier avec l'entree standard redirigee, ouvre le texte dans un
  document sans nom (SANSNOM1, demande 293 : c'est le chemin deja essaye
  de HISTORY | EDIT, sans fichier de tube partage avec une autre
  commande). Le clavier et la souris restent ceux de la session : EDIT
  les lit par KBDCALLS et MOUCALLS, pas par l'entree standard ; il
  s'ouvre donc en plein ecran dans une session plein ecran, dans la
  fenetre dans une Fenetre OS/2, et dans le terminal (console serie COM1,
  SSH), ou le noyau traduit l'ecran de la session en sequences ANSI. A la
  sortie d'EDIT, l'entree standard revient au clavier et le fichier
  temporaire est supprime (StdInClose) ; le texte modifie se garde par
  Fichier -> Sauvegarde sous (un nom est demande). }
Procedure HistEditCommand;
Var
 Tmp:String;
 T:Text;
 F:File;
 Opened:Boolean;
 I,N:LongInt;
 E:Integer;
Begin
  { meme repertoire que les fichiers des tubes (PipeName) }
 Tmp:=PipeName(1);
 Tmp:=Copy(Tmp,1,Length(Tmp)-Length('COMMAND.TMP'))+'HISTEDIT.TMP';
 Assign(T,Tmp);
 {$I-}Rewrite(T);{$I+}
 E:=IoResult;
 If E<>0Then Begin
  WriteLn('HISTORY EDIT : impossible de cr'#130'er ',Tmp,' : ',GetErrorMessage(E));
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 N:=KTaskCtl(98,-1,0,0);
 For I:=0 to N-1 do WriteLn(T,HistLine(I));
 {$I-}Close(T);{$I+}
 E:=IoResult;
 If E<>0Then Begin
  WriteLn('HISTORY EDIT : erreur d'''#130'criture dans ',Tmp,' : ',GetErrorMessage(E));
  {$I-}Erase(T);{$I+}
  If IoResult<>0Then;
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 StdInOpen(Tmp,F,Opened);
 CurrCommand:='EDIT';
 ParamList:='';
 UnknownCommand;
 StdInClose(Tmp,F,Opened);
End;

{ --- REBOOT [/C] [/V] [/M] [/S] (demande 308) ---
  Redemarre l'ordinateur, comme REBOOT de 4DOS, mais demande TOUJOURS
  confirmation (O/N ; Y aussi, pour l'anglais), avec ou sans /V : toute
  autre reponse (N, Echap, Entree...) annule, retour a l'invite avec
  ERRORLEVEL 1. La reponse est une touche du clavier de la session (ou
  du terminal : console serie, SSH), jamais lue dans l'entree standard
  redirigee (ECHO O | REBOOT ne redemarre pas sans qu'on reponde).
  Apres l'accord, le meme chemin que SHUTDOWN /R et le bouton Arret du
  bureau : DosShutdown(0) ecrit les fichiers ouverts du processus,
  KrnDiskCtl 8 vide les tampons de tous les volumes (caches des FSD),
  puis KrnDiskCtl 9 (vide encore, attend la fin de la sortie serie, puis
  impulsion de remise a zero du controleur du clavier, commande FEh, et
  en dernier recours remise a zero du processeur par une IDT vide).
   - a chaud (par defaut) : comme 4DOS, le mot 1234h est ecrit a
     0040h:0072h (drapeau de redemarrage du BIOS) : le BIOS saute le test
     de la memoire ;
   - a froid (/C) : le drapeau est mis a 0 : le BIOS refait tout son
     autotest (POST). Sous QEMU, les deux donnent une remise a zero
     complete de la machine.
  /V : confirmation (toujours faite dans OS2-Zero ; accepte pour les
  fichiers de commandes de 4DOS). /M (4DOS 7.96 : desactiver la
  surveillance) : OS2-Zero n'a pas de surveillance materielle (chien de
  garde) a arreter avant de redemarrer : accepte et sans effet. /S
  (4DOS 7.96 : suspendre l'alimentation) : OS2-Zero n'a pas de mise en
  veille (pas d'APM ni d'etat ACPI S3, voir POWER) : message, ERRORLEVEL
  1, rien n'est redemarre (SHUTDOWN /S ou POWER ADV:OFF eteignent). }
Procedure RebootCommand;
Var
 S,U:String;
 K,I:LongInt;
 Cold,Suspend,Watch,Bad:Boolean;
 C:Char;
Begin
 Cold:=False;Suspend:=False;Watch:=False;Bad:=False;
 K:=1;
 Repeat
  S:=ExtractParam(K);
  If S<>''Then Begin
   U:=StrToUpper(S);
   If U='/?'Then Begin
    WriteLn('REBOOT   Cette commande permet d''effectuer un red'#130'marrage de l''ordinateur');
    WriteLn('         '#133' chaud ou '#133' froid, comme 4DOS.');
    WriteLn;
    WriteLn('Syntaxe : REBOOT [/C] [/V] [/M] [/S]');
    WriteLn;
    WriteLn('  /C  Red'#130'marrage '#133' froid (le BIOS refait son autotest) ; '#133' chaud par d'#130'faut.');
    WriteLn('  /V  Demander confirmation (OS2-Zero la demande toujours).');
    WriteLn('  /M  D'#130'sactiver la surveillance (sans effet : OS2-Zero n''en a pas).');
    WriteLn('  /S  Suspendre l''alimentation (non disponible : pas de mise en veille).');
    WriteLn;
    WriteLn('Une confirmation (O/N) est toujours demand'#130'e ; les fichiers et les tampons');
    WriteLn('des disques sont '#130'crits avant le red'#130'marrage. Autre r'#130'ponse que O : annul'#130'.');
    Exit;
   End;
    { /C/V : plusieurs options collees }
   I:=1;
   While I<=Length(U)do Begin
    If(U[I]='/')and(I<Length(U))Then Begin
     Case U[I+1]of
      'C':Cold:=True;
      'V':;
      'M':Watch:=True;
      'S':Suspend:=True;
      Else Bad:=True;
     End;
     Inc(I,2);
    End
     Else
    Begin
     Bad:=True;
     Inc(I);
    End;
   End;
   If(Bad)Then Begin
    WriteLn('REBOOT : param'#138'tre invalide : ',S);
    WriteLn('Syntaxe : REBOOT [/C] [/V] [/M] [/S]');
    ErrorLevel:=1;Inc(LevelSet);
    Exit;
   End;
   Inc(K);
  End;
 Until S='';
 If(Suspend)Then Begin
  WriteLn(Tr2('REBOOT /S : OS2-Zero ne sait pas suspendre l''alimentation (pas de mise en',
              'REBOOT /S: OS2-Zero cannot suspend the power (no sleep mode: no APM'));
  WriteLn(Tr2('veille : ni APM ni '#130'tat ACPI S3). SHUTDOWN /S ou POWER ADV:OFF '#130'teignent.',
              'nor ACPI S3 state). SHUTDOWN /S or POWER ADV:OFF turn the computer off.'));
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 If(Cold)Then Write(Tr2('Confirmer le red'#130'marrage '#133' froid du syst'#138'me (O/N) ? ',
                        'Confirm system cold reboot (Y/N)? '))
         Else Write(Tr2('Confirmer le red'#130'marrage du syst'#138'me (O/N) ? ',
                        'Confirm system reboot (Y/N)? '));
 C:=ReadKey;
 If C=#0Then Begin
  C:=ReadKey;
  C:='N';
 End;
 If C>=' 'Then WriteLn(C)
          Else WriteLn;
 If Not((C='O')or(C='o')or(C='Y')or(C='y'))Then Begin
  WriteLn(Tr2('Red'#130'marrage annul'#130'.','Reboot cancelled.'));
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 If(Watch)Then WriteLn(Tr2('/M : aucune surveillance '#133' d'#130'sactiver.','/M: no monitoring to disable.'));
 WriteLn(Tr2(#144'criture des fichiers sur les disques...','Writing files to the disks...'));
 DosShutdown(0);
 KDiskCtl(8,0,0);
 {$IFDEF OS2PC}
   { drapeau de redemarrage du BIOS (0040h:0072h) : 1234h a chaud, 0 a
     froid ; la premiere page de 4 Mo est en identite dans tous les
     processus (le noyau y lit lui-meme 0040h:0000h) }
  If(Cold)Then MemW[0:$472]:=0
          Else MemW[0:$472]:=$1234;
 {$ENDIF}
 If(Cold)Then WriteLn(Tr2('Red'#130'marrage '#133' froid...','Cold reboot...'))
         Else WriteLn(Tr2('Red'#130'marrage...','Rebooting...'));
 Delay(300);
 KDiskCtl(9,0,0);
  { ne revient pas, sauf noyau sans KrnDiskCtl 9 }
 WriteLn(Tr2('REBOOT : le red'#130'marrage a '#130'chou'#130' ; appuyez sur Ctrl+Alt+Suppr.',
             'REBOOT: the reboot failed; press Ctrl+Alt+Del.'));
 ErrorLevel:=1;Inc(LevelSet);
End;

{ --- PUSHD [chemin], POPD [*], DIRS (demandes 309 et 310) ---
  Pile des repertoires de l'interpreteur (comme 4DOS : propre a ce
  CMD.EXE, 32 entrees ; un CMD enfant a la sienne) ; chaque entree est
  l'unite et le repertoire complets (GetDir).
   - PUSHD : empile l'unite et le repertoire courants ; avec un chemin
     (C:\REP, D:, ..), change aussi d'unite et de repertoire ; chemin
     introuvable : message, ERRORLEVEL 1, rien n'est empile.
   - POPD : retourne a l'unite et au repertoire du sommet de la pile et
     le retire ; pile vide : message, ERRORLEVEL 1 ; repertoire disparu :
     message, ERRORLEVEL 1 (l'entree est retiree). POPD * vide la pile
     sans changer de repertoire.
   - DIRS : la pile, le sommet (le prochain POPD) en premier. }
Const
 MaxPdStk=32;
Var
 PdStkN:LongInt;
 PdStk:Array[1..MaxPdStk]of String;

{ aller a l'unite et au repertoire P (D: seul : le repertoire courant de
  l'unite D) ; 0 ou le code d'erreur }
Function GoDrvDir(P:String):Word;
Var
 D:String;
 E:Word;
Begin
 If(Length(P)=2)and(P[2]=':')and(P[1]in CsLetter)Then Begin
  {$I-}GetDir(Ord(UpCase(P[1]))-64,D);{$I+}
  E:=IoResult;
  If(E<>0)or(D='')Then D:=P+'\';
  P:=D;
 End;
 {$I-}ChDir(P);{$I+}
 GoDrvDir:=IoResult;
End;

Procedure PushdCommand;
Var
 S,Cur:String;
 E:Word;
Begin
 S:=ExtractParam(1);
 If S='/?'Then Begin
  WriteLn('PUSHD   Cette commande permet de sauvegarder dans la pile l''unit'#130' de disque et');
  WriteLn('        le r'#130'pertoire courants, pour y revenir ensuite avec POPD, comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : PUSHD [chemin]');
  WriteLn;
  WriteLn('  chemin  Nouvelle unit'#130' de disque et nouveau r'#130'pertoire o'#151' aller (facultatif).');
  WriteLn;
  WriteLn('La pile garde 32 r'#130'pertoires ; DIRS l''affiche. Exemple :');
  WriteLn('  PUSHD D:\OUTILS   (puis POPD pour revenir)');
  Exit;
 End;
 If PdStkN>=MaxPdStk Then Begin
  WriteLn(Tr2('PUSHD : la pile des r'#130'pertoires est pleine (32).',
              'PUSHD: directory stack full (32).'));
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 GetDir(0,Cur);
 If S<>''Then Begin
  E:=GoDrvDir(S);
  If E<>0Then Begin
   WriteLn('PUSHD : ',S,' : ',GetErrorMessage(E));
   {$I-}ChDir(Cur);{$I+}
   If IoResult<>0Then;
   ErrorLevel:=1;Inc(LevelSet);
   Exit;
  End;
 End;
 Inc(PdStkN);
 PdStk[PdStkN]:=Cur;
End;

Procedure PopdCommand;
Var
 S,P:String;
 E:Word;
Begin
 S:=ExtractParam(1);
 If S='/?'Then Begin
  WriteLn('POPD   Cette commande permet de restituer l''unit'#130' de disque et le r'#130'pertoire');
  WriteLn('       courants sauvegard'#130's dans la pile par PUSHD, comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : POPD [*]');
  WriteLn;
  WriteLn('  *   Vider compl'#138'tement la pile des r'#130'pertoires sans changer de r'#130'pertoire.');
  WriteLn;
  WriteLn('Pile vide : message et ERRORLEVEL 1. DIRS affiche la pile.');
  Exit;
 End;
 If S='*'Then Begin
  PdStkN:=0;
  Exit;
 End;
 If S<>''Then Begin
  WriteLn('POPD : param'#138'tre invalide : ',S);
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 If PdStkN<=0Then Begin
  WriteLn(Tr2('POPD : la pile des r'#130'pertoires est vide.','POPD: directory stack empty.'));
  ErrorLevel:=1;Inc(LevelSet);
  Exit;
 End;
 P:=PdStk[PdStkN];
 Dec(PdStkN);
 E:=GoDrvDir(P);
 If E<>0Then Begin
  WriteLn('POPD : ',P,' : ',GetErrorMessage(E));
  ErrorLevel:=1;Inc(LevelSet);
 End;
End;

Procedure DirsCommand;
Var
 K:LongInt;
Begin
 If ExtractParam(1)='/?'Then Begin
  WriteLn('DIRS   Cette commande permet d''afficher la pile des r'#130'pertoires de PUSHD,');
  WriteLn('       comme 4DOS (le prochain r'#130'pertoire de POPD en premier).');
  WriteLn;
  WriteLn('Syntaxe : DIRS');
  Exit;
 End;
 If PdStkN<=0Then WriteLn(Tr2('La pile des r'#130'pertoires est vide.','Directory stack empty.'));
 For K:=PdStkN downto 1 do WriteLn(PdStk[K]);
End;

{ --- FREE [unite: ...] (demande 311) ---
  Pour chaque unite (l'unite courante sans parametre), comme FREE de
  4DOS : le nom du volume et son numero de serie (DosQueryFSInfo niveau
  2), puis l'espace total, l'espace utilise et l'espace libre en octets
  (niveau 1 : unites d'allocation totales et libres, secteurs par unite,
  octets par secteur), avec des separateurs de milliers (espace en
  francais, virgule en anglais). Les octets sont calcules en base 1000
  (TBig) : un disque de plus de 2 Go depasse un LongInt. Unite absente ou
  pas prete (disquette, CD sans disque) : message, ERRORLEVEL 1 (les
  autres unites sont quand meme affichees). Les nombres viennent de
  GetDiskFreeSpaceA du noyau, dont le resultat dit si l'unite est prete :
  DosQueryFSInfo niveau 1 de DOSCALLS ne le regardait pas et rendait 0
  (fait) avec des valeurs au hasard pour une disquette absente (lecteur
  A: de QEMU sans disquette) ; corrige depuis (ERROR_NOT_READY, 21), le
  second essai reste comme garde. DosQueryFSInfo sert a reconnaitre une lettre sans
  unite (ERROR_INVALID_DRIVE, 15) et a lire le nom et le numero de serie. }
Type
 TBig=Array[0..5]of LongInt;   { base 1000, [0] : les unites }

Procedure BigMul(Var B:TBig;F:LongInt);
Var
 K,C,X:LongInt;
Begin
  { F <= 2000000 : B[K]*F+C reste sous 2^31 }
 While(F>2000000)and((F and 1)=0)do Begin
  BigMul(B,2);
  F:=F shr 1;
 End;
 C:=0;
 For K:=0 to 5 do Begin
  X:=B[K]*F+C;
  B[K]:=X mod 1000;
  C:=X div 1000;
 End;
End;

{ Units unites d'allocation de Spc secteurs de Bps octets, en texte }
Function BigBytes(Units,Spc,Bps:LongInt):String;
Var
 B:TBig;
 K,Top:LongInt;
 S,G:String;
 Sep:Char;
Begin
 If Units<0Then Units:=0;
 For K:=0 to 5 do B[K]:=0;
 B[0]:=Units mod 1000;
 B[1]:=(Units div 1000)mod 1000;
 B[2]:=(Units div 1000000)mod 1000;
 B[3]:=Units div 1000000000;
 If Spc>0Then BigMul(B,Spc);
 If Bps>0Then BigMul(B,Bps);
 If Language=_English Then Sep:=','
                      Else Sep:=' ';
 Top:=0;
 For K:=5 downto 0 do If(Top=0)and(B[K]<>0)Then Top:=K;
 Str(B[Top],S);
 For K:=Top-1 downto 0 do Begin
  Str(B[K],G);
  While Length(G)<3 do G:='0'+G;
  S:=S+Sep+G;
 End;
 BigBytes:=S;
End;

Function Hex4(W:LongInt):String;
Const
 HexD:Array[0..15]of Char='0123456789ABCDEF';
Begin
 Hex4:=HexD[(W shr 12)and 15]+HexD[(W shr 8)and 15]+HexD[(W shr 4)and 15]+HexD[W and 15];
End;

{ False : unite absente ou pas prete (message deja ecrit) }
Function FreeDrive(D:Char):Boolean;
Var
 A:Array[0..7]of LongInt;
 L:Array[0..63]of Byte;
 R,K,Serial,Spc,Bps:LongInt;
 Lbl,ST,SU,SF:String;
 W:Integer;
 Root:Array[0..3]of Char;
Begin
 FreeDrive:=False;
 For K:=0 to 7 do A[K]:=0;
 {$IFDEF OS2PC}
 R:=DosQueryFSInfoL(Ord(D)-64,1,LongInt(@A),32);
  { unite prete ? (A[1] secteurs par unite, A[4] octets par secteur, A[3]
    unites libres, A[2] unites en tout, comme FSALLOCATE) }
 If R=0Then Begin
  Root[0]:=D;Root[1]:=':';Root[2]:='\';Root[3]:=#0;
  For K:=0 to 7 do A[K]:=0;
  If GetDiskFreeSpaceA(LongInt(@Root),LongInt(@A[1]),LongInt(@A[4]),LongInt(@A[3]),LongInt(@A[2]))=0Then R:=21;
 End;
 {$ELSE}
 R:=15;
 {$ENDIF}
 If R<>0Then Begin
  If R=15Then WriteLn(Tr2('FREE : l''unit'#130' '+D+': n''existe pas.','FREE: invalid drive '+D+':'))
         Else WriteLn(Tr2('FREE : l''unit'#130' '+D+': n''est pas pr'#136'te.','FREE: drive '+D+': not ready.'));
  Exit;
 End;
 Spc:=A[1];
 Bps:=A[4]and $FFFF;
 Serial:=0;Lbl:='';
 For K:=0 to 63 do L[K]:=0;
 {$IFDEF OS2PC}
 If DosQueryFSInfoL(Ord(D)-64,2,LongInt(@L),64)=0Then Begin
  Serial:=L[0]or(L[1]shl 8)or(L[2]shl 16)or(L[3]shl 24);
  For K:=1 to L[4]do If(K<=11)and(L[4+K]<>0)Then Lbl:=Lbl+Chr(L[4+K]);
 End;
 {$ENDIF}
 Lbl:=TrimR(Lbl);
 If Lbl=''Then Write(Tr2(' Le volume de l''unit'#130' '+D+': n''a pas d'''#130'tiquette',
                         ' Volume in drive '+D+': is unlabeled'))
          Else Write(Tr2(' Le volume de l''unit'#130' '+D+': est '+Lbl,
                         ' Volume in drive '+D+': is '+Lbl));
 If Serial<>0Then Write(Tr2('   Num'#130'ro de s'#130'rie : ','   Serial number is '),
                        Hex4(Serial shr 16),'-',Hex4(Serial and $FFFF));
 WriteLn;
 ST:=BigBytes(A[2],Spc,Bps);
 SU:=BigBytes(A[2]-A[3],Spc,Bps);
 SF:=BigBytes(A[3],Spc,Bps);
 W:=Length(ST);
 If W<13Then W:=13;
 WriteLn(ST:W+2,Tr2(' octets d''espace disque total',' bytes total disk space'));
 WriteLn(SU:W+2,Tr2(' octets utilis'#130's',' bytes used'));
 WriteLn(SF:W+2,Tr2(' octets libres sur l''unit'#130' '+D+':',' bytes free on drive '+D+':'));
 FreeDrive:=True;
End;

Procedure FreeCommand;
Var
 K,N:LongInt;
 S:String;
 D:Char;
 Err:Boolean;
Begin
 S:=ExtractParam(1);
 If S='/?'Then Begin
  WriteLn('FREE   Cette commande permet d''afficher l''espace disque total, l''espace disque');
  WriteLn('       utilis'#130' et l''espace libre sur l''unit'#130' de disque sp'#130'cifi'#130'e, comme 4DOS.');
  WriteLn;
  WriteLn('Syntaxe : FREE [unit'#130': ...]');
  WriteLn;
  WriteLn('  unit'#130':  Unit'#130'(s) de disque '#133' analyser (l''unit'#130' courante si absente).');
  WriteLn;
  WriteLn('Exemple : FREE C: D:');
  Exit;
 End;
 Err:=False;
 If S=''Then Begin
  If Not FreeDrive(UpCase(GetCurrentDisk))Then Err:=True;
 End
  Else
 Begin
  K:=1;N:=0;
  Repeat
   S:=ExtractParam(K);
   If S<>''Then Begin
    If N>0Then WriteLn;
    D:=UpCase(S[1]);
    If(D in CsUpper)and((Length(S)=1)or((S[2]=':')and((Length(S)=2)or((Length(S)=3)and(S[3]='\')))))Then Begin
     If Not FreeDrive(D)Then Err:=True;
    End
     Else
    Begin
     WriteLn('FREE : unit'#130' invalide : ',S);
     Err:=True;
    End;
    Inc(N);
    Inc(K);
   End;
  Until S='';
 End;
 If(Err)Then Begin
  ErrorLevel:=1;Inc(LevelSet);
 End;
End;

{ Commandes externes (programmes en mode texte du CD) montrees par HELP
  quand leur fichier est present (repertoire C:\ ou celui de CMD.EXE) }
Const
 NExtCmd=145;
 ExtCmdName:Array[1..NExtCmd]of String[8]=(
'123','ACALC','ADAC','APPEND','ARC','ARJ','ASM430','ASM6502','ASM68','ASM8080','ASM89','ASMARM','ASMPCODE','ASMZ80','ASMZ8000','ASSIGN','ATTRIB','BACKUP','BASH','BP','CACHE','CHKDSK','CMD','COBOLC','COMMAND','COMP','CONDA','CPAN','CPPC','CREATEDD','CSC','CSCRIPT','CURL','CV','CVS','DBASE','DEBUG','DIS6502','DIS6809','DIS8080','DISCRAY1','DISDCU','DISEXE','DISKCOMP','DISKCOPY','DISKPC','DISNT','DISOBJ','DISOVL','DISPAK','DISPCODE','DISPRG','DISSYS','DISZ80','DOSKEY','EDIT','EDLIN','ELFRUN','EXE2BIN','F77C','FDISK','FIND','FORMAT','FSACCESS','FTP','GIT','GRAFTABL','GREP','HC','HG','HOST','HTOP','IFCONFIG','IPCONFIG','JAVA','JAVAC','JOIN','JOVIALC','KEYB','KEYS','LABEL','LAZYGIT','LHICE','LINK','MACHORUN','MAKEINI','MASM','MEM','ML','MODE','MODULA2C','MORE','MOVE','NET','NODE','NPM','NPX','OBERONC','OS2PC','OS9ASM','PASCAL4','PATCH','PERL','PING','PIP','PL1C','PMSHELL','POWER','PSCRIPT','PYTHON3','QP','RAR','RC','REPLACE','RESTORE','RUBYC','RUSTC','SASS','SETVER','SHARE','SHUTDOWN','SORT','SOUND','SQLCMD','ST','SUBST','SYS','TAR','TC','TD','TM','TREE','TSC','TURBO','UNDELETE','UNDISKPC','UNPACK','UNZIP','UPTIME','VMDISK','WC','WEBSRV','WGET','XCOPY','XDFCOPY');
 ExtCmdDesc:Array[1..NExtCmd]of String[80]=(
  'Zero 1-2-3 : tableur fa'#135'on Lotus 1-2-3 (fichiers .WK1, .WKS, .WK3, .WK4)',
  'Calculatrice arithm'#130'tique : entiers et r'#130'els, bases 2, 8, 16',
  'Compilateur Ada (OS/2, Windows et DOS)',
  'Ouvrir des fichiers de r'#130'pertoires indiqu'#130's comme s''ils '#130'taient ici',
  'Cr'#130'er, lire et extraire des archives ARC (SEA, m'#130'thodes 1 '#133' 9)',
  'Cr'#130'er, lire et extraire des archives ARJ',
  'Assembleur du MSP430 de Texas Instruments',
  'Assembleur du MOS 6502',
  'Assembleur du Motorola 68000 (S-Record)',
  'Assembleur de l''Intel 8080 (programmes CP/M)',
  'Assembleur de l''Intel 8089',
  'Assembleur ARM 32 bits et Thumb (BIN, ELF)',
  'Assembleur du p-code UCSD Pascal',
  'Assembleur du Zilog Z80 (programmes CP/M)',
  'Assembleur du Zilog Z8000',
  'Rediriger une lettre d''unit'#130' vers une autre',
  'Afficher ou changer les attributs des fichiers',
  'Sauvegarder des fichiers sur disquettes ou disque dur',
  'Interpr'#130'teur de commandes bash d''Unix',
  'Bor'#130'al Pascal : EDI texte fa'#135'on Borland Pascal 7 (OS2PC)',
  'R'#130'gler l''ant'#130'm'#130'moire du syst'#138'me de fichiers HPFS',
  'V'#130'rifier un disque et corriger ses erreurs (/F)',
  'Lancer un autre interpr'#130'teur de commandes OS/2',
  'Compilateur COBOL (OS/2, Windows et DOS)',
  'Interpr'#130'teur de commandes de DOS (COMMAND.COM)',
  'Comparer deux fichiers',
  'Gestionnaire d''environnements et de paquets Python fa'#135'on conda',
  'Zero CPAN : installer des modules Perl du CPAN (clone de la commande cpan)',
  'Compilateur C++ (OS/2, Windows et DOS)',
  'Pr'#130'parer une disquette de vidage du syst'#138'me',
  'Zero C# : compilateur C# (LX, PE, MS-DOS)',
  'H'#147'te de script VBScript en mode console (fichiers .VBS)',
  'Transf'#130'rer une adresse URL (HTTP, HTTPS)',
  'Zero CodeView : d'#130'bogueur en mode texte des programmes',
  'Zero CVS : gestion de versions CVS (checkout, update, commit, pserver)',
  'Zero dBASE : bases de donn'#130'es fa'#135'on dBASE III Plus (.DBF, .NDX, .PRG)',
  'D'#130'boguer un programme',
  { desassembleurs DIS* du depot DEV-COOLS : leurs descriptions manquaient, ce
    qui decalait celles des commandes suivantes dans HELP }
  'D'#130'sassembleur du MOS 6502',
  'D'#130'sassembleur du Motorola 6809',
  'D'#130'sassembleur de l''Intel 8080 et 8085',
  'D'#130'sassembleur du Cray-1',
  'D'#130'compilateur d''unit'#130's Delphi compil'#130'es (.DCU)',
  'D'#130'sassembleur de programmes .EXE (MZ 16 bits, PE 32 bits) en source MASM',
  'Comparer deux disquettes ou images de disquette',
  'Copier une disquette ou une image de disquette',
  'Copier des fichiers dans une image de disque FAT',
  'Analyseur et d'#130'sassembleur d''images PE/COFF de Windows NT',
  'Analyser et d'#130'sassembler un fichier objet .OBJ',
  'D'#130'sassembleur d''overlays DOS (.OVL)',
  'D'#130'sassembleur de cartouches .PAK du TRS-80 Color Computer 3',
  'D'#130'sassembleur de p-code UCSD p-System',
  'D'#130'sassembleur des programmes .PRG de l''Atari ST',
  'D'#130'sassembleur de noyaux et pilotes DOS (MSDOS.SYS, IO.SYS, .SYS)',
  'D'#130'sassembleur du Zilog Z80',
  'Rappel et '#130'dition des commandes tap'#130'es',
  #144'diteur de texte plein '#130'cran (mode texte, menus, souris)',
  #144'diteur de texte en ligne de commande',
  'Couche Linux : ex'#130'cuter un programme Linux (ELF x86-64 ou i386)',
  'Convertir un fichier EXE en binaire (COM)',
  'Compilateur Fortran 77 (OS/2, Windows et DOS)',
  'G'#130'rer les partitions d''un disque dur ou d''une image',
  'Chercher une cha'#140'ne de caract'#138'res dans des fichiers',
  'Formater un disque (FAT12, FAT16, FAT32, HPFS, NTFS)',
  'Choisir les unit'#130's d''OS/2 que voient les sessions DOS',
  'Transf'#130'rer des fichiers par FTP (clone de la commande ftp)',
  'Gestion de versions git (Zero Git : clone, commit, push, log...)',
  'Charger la table des caract'#138'res des modes graphiques',
  'Chercher des motifs (expressions r'#130'guli'#138'res) dans des fichiers',
  'Compilateur d''aide WinHelp (.HPJ et .RTF -> .HLP)',
  'Zero Hg : gestion de versions Mercurial (clone, commit, log, pull, push)',
  'Adresse IP d''un nom (DNS)',
  'Processus, processeur et m'#130'moire en direct (fa'#135'on htop ; SSH)',
  #144'tat et configuration de l''interface r'#130'seau',
  'Afficher la configuration IP (/ALL, /RENEW)',
  'Machine virtuelle Java (classes .class et archives .jar ; aussi JVM)',
  'Compilateur Java (.class, ou ex'#130'cutables OS/2, Windows et DOS)',
  'Unit'#130' virtuelle dont la racine est un r'#130'pertoire',
  'Compilateur Jovial 73 (OS/2, Windows et DOS)',
  'Choisir la disposition du clavier',
  'Rappel des commandes d'#130'j'#133' tap'#130'es (ON, OFF, LIST)',
  'Afficher ou changer le nom d''un volume',
  'Zero Lazygit : interface texte de git en panneaux (aussi en session SSH)',
  'Cr'#130'er, lire et extraire des archives LHarc/ICE',
  #144'diteur de liens (MS-DOS, OS/2 1.x et 2.x, Windows)',
  'Couche macOS : ex'#130'cuter un programme macOS (Mach-O x86-64 ou arm64)',
  'Recr'#130'er OS2.INI et OS2SYS.INI',
  'Macro assembleur 8086 (compatible MASM 5.x)',
  'Afficher l''utilisation de la m'#130'moire',
  'Assembleur 80386 compatible MASM 6 (ex'#130'cutable PE32)',
  'R'#130'gler les p'#130'riph'#130'riques (COM, LPT, CON, '#130'cran)',
  'Compilateur Modula-2 (OS/2, Windows et DOS)',
  'Afficher un '#130'cran '#133' la fois',
  'D'#130'placer des fichiers',
  'Lecteurs r'#130'seau (NET USE)',
  'Ex'#130'cuter du JavaScript (Zero Node.js, compatible Node.js)',
  'G'#130'rer les paquets Node.js (compatible npm)',
  'Ex'#130'cuter une commande d''un paquet npm (compatible npx)',
  'Compilateur Oberon (OS/2, Windows et DOS)',
  'Compilateur Pascal d''OS2-Zero',
  'Assembleur du 6809 pour OS-9 (Microware)',
  'Pascal/4 : Pascal '#130'tendu aux instructions d''ABAP/4',
  'Appliquer des correctifs (octets) '#133' un fichier',
  'Zero Perl : interpr'#138'te Perl 5 (-e, -n, -p, -i, -c, -w, modules en Perl pur)',
  #144'cho ICMP vers un h'#147'te',
  'Installer des paquets Python (clone de pip : PyPI ou index local C:\PIPPKG)',
  'Compilateur PL/I (PL/1) : OS/2, Windows et DOS',
  'Bureau de Presentation Manager (Workplace Shell)',
  'Gestion de l''alimentation (ADV:MAX, MIN, REG, STD, OFF)',
  'Interpr'#130'teur de PascalScript (fichiers .PSC)',
  'Interpr'#130'teur Python 3',
  'Zero QuickPascal : EDI texte, compile avec OS2PC --quickpascal',
  'Cr'#130'er, lire et extraire des archives RAR (format RAR 5.0)',
  'Compilateur de ressources d''OS/2 et de Windows (.RC -> .RES)',
  'Remplacer des fichiers',
  'Restaurer les fichiers sauvegard'#130's par BACKUP',
  'Compilateur Ruby (ex'#130'cutables OS/2, Windows et DOS)',
  'Compilateur Rust (OS/2, Windows et DOS)',
  'Compilateur SCSS (Sass) vers CSS : feuilles de style pour le Web',
  'Table des versions de DOS rendues aux programmes',
  'Contr'#147'le du partage des fichiers',
  'Fermer l''ordinateur : arr'#136't, red'#130'marrage, d'#130'lai (/S /R /T)',
  'Trier les lignes d''un fichier texte',
  'Son : volume, balance, '#130'galiseur et sons du syst'#138'me (ou carnet Son)',
  'SQL Server en ligne de commande (fichiers .MDF)',
  'Zero Scream Tracker : lecteur et '#130'diteur de modules .STM et .MOD',
  'Associer une lettre d''unit'#130' '#133' un r'#130'pertoire',
  'Transf'#130'rer les fichiers syst'#138'me sur un disque',
  'Archives tar : clone de GNU tar (gzip, bzip2, xz, compress)',
  'Zero Turbo C++ : EDI texte fa'#135'on Turbo C++ 3.0 (CPPC, DOS/Windows/OS2)',
  'Zero Turbo Debugger : d'#130'bogueur texte (CPU, points d''arr'#136't)',
  'Zero TeleMate : modem et Telnet (ZMODEM, YMODEM, XMODEM, Kermit, scripts)',
  'Afficher l''arbre des r'#130'pertoires',
  'Compilateur TypeScript (JavaScript, ex'#130'cutables OS/2, Windows et DOS)',
  'Zero Turbo Pascal : EDI texte (compilateur OS2PC)',
  'R'#130'cup'#130'rer des fichiers effac'#130's (DELDIR)',
  'Extraire les fichiers d''une image de disque FAT',
  'Extraire les fichiers d''une archive PAK',
  'Lister, tester et extraire des archives ZIP',
  'Temps '#130'coul'#130' depuis le d'#130'marrage du syst'#138'me (clone de uptime)',
  'Copier une disquette dans un fichier image',
  'Compter les lignes, les mots et les octets',
  'Serveur Web (HTTP, HTTPS, PSP, ASP, PHP) : /START, /STOP, /STATUS...',
  'T'#130'l'#130'charger un fichier par HTTP ou HTTPS',
  'Copier des fichiers et des sous-r'#130'pertoires',
  'Copier une disquette par un fichier image');

Var
 HelpRows:Integer;
 HelpStop:Boolean;

{ une ligne de HELP ; pause a chaque ecran plein quand la sortie n'est
  pas redirigee (Echap ou Q arrete la liste) }
Procedure HelpLn(S:String);
Var
 C:Char;
 K:Integer;
Begin
 If HelpStop Then Exit;
 { ligne trop longue : coupee entre deux mots, la suite en retrait sous
   la description }
 While Length(S)>79 do Begin
  K:=80;
  While(K>11)and(S[K]<>' ')do Dec(K);
  If K<=11 Then K:=80;
  HelpLn(Copy(S,1,K-1));
  If HelpStop Then Exit;
  S:='          '+Copy(S,K+1,255);
 End;
 If Not RedirOn Then Begin
  If HelpRows+1>23 Then Begin
   Write('Presse une touche pour continuer (Echap : fin)...');
   C:=ReadKey;
   If C=#0 Then C:=ReadKey;
   Write(#13,'':50,#13);
   HelpRows:=0;
   If(C=#27)or(C='q')or(C='Q')Then Begin
    HelpStop:=True;
    Exit;
   End;
  End;
  Inc(HelpRows);
 End;
 WriteLn(S);
End;

{ fichier d'une commande externe : C:\NOM.EXE (ou .COM), sinon dans le
  repertoire de CMD.EXE ; '' si absent }
Function ExtCmdFile(N:String):String;
Var
 D:String;
 K:Integer;
Begin
 ExtCmdFile:='';
 D:=ParamStr(0);
 K:=Length(D);
 While(K>0)and(D[K]<>'\')and(D[K]<>':')do Dec(K);
 D:=Copy(D,1,K);
 If FileExist('C:\'+N+'.EXE')Then ExtCmdFile:='C:\'+N+'.EXE' Else
 If FileExist('C:\'+N+'.COM')Then ExtCmdFile:='C:\'+N+'.COM' Else
 If(D<>'')and FileExist(D+N+'.EXE')Then ExtCmdFile:=D+N+'.EXE' Else
 If(D<>'')and FileExist(D+N+'.COM')Then ExtCmdFile:=D+N+'.COM';
End;

Procedure HelpCommand;Begin
 { demande 387 : HELP TPC (alias predefini) }
 If TpcIsAlias(TrimR(TrimL(ParamList)))and Not TpcExternal Then Begin
  TpcHelp;
  Exit;
 End;
 If ParamList<>''Then Begin
  For J:=Low(CommandList) to High(CommandList) do Begin
   If StrToUpper(ParamList)=CommandList[J]Then Begin
    CurrCommand:=ParamList;
    ParamList:='/?';
    Case(J)of
     0:BreakCommand;
     1:CallCommand;
     2:ChDirCommand;
     3:CHCPCommand;
     4:ChDirCommand;
     5:CLSCommand;
     6:CopyCommand;
     7:CTTYCommand;
     8:DeleteCommand;
     9:DeleteCommand;
     10:DirCommand;
     11:EchoCommand;
     12:EraseCommand;
     13:EraseCommand;
     14:Terminated:=ExitCommand;
     15:ForCommand;
     16:HelpCommand;
     17:IfCommand;
     18:LoadHighCommand;
     19:MkDirCommand;
     20:MkDirCommand;
     21:PathCommand;
     22:PauseCommand;
     23:PromptCommand;
     24:RmDirCommand;
     25:RemCommand;
     26:RenameCommand;
     27:RenameCommand;
     28:RmDirCommand;
     29:SetCommand;
     30:ShiftCommand;
     31:TimeCommand;
     32:TrueNameCommand;
     33:TypeCommand;
     34:VerCommand;
     35:VerifyCommand;
     36:VolCommand;
     37:DateCommand;
     38:CodePageCommand;
     39:DetachCommand;
     40:DPathCommand;
     41:DumpProcessCommand;
     42:EndLocalCommand;
     43:ExtProcCommand;
     44:SetLocalCommand;
     45:GotoCommand;
     46:LibPathCommand;
     47:LoadHighCommand;
     48:TraceCommand;
     49:AliasCommand;
     50:UnaliasCommand;
     51:HistoryCommand;
     52:DescribeCommand;
     53:ColorCommand;
     54:BeepCommand;
     { demandes 308 a 311 }
     55:RebootCommand;
     56:PushdCommand;
     57:PopdCommand;
     58:DirsCommand;
     59:FreeCommand;
    End;
    Exit;
   End;
  End;
  { commande externe de la liste : son aide (commande /?) }
  For J:=1 to NExtCmd do
   If(StrToUpper(ParamList)=ExtCmdName[J])and(ExtCmdFile(ExtCmdName[J])<>'')Then Begin
    CurrCommand:=ExtCmdName[J];
    ParamList:='/?';
    UnknownCommand;
    Exit;
   End;
 End;
 HelpRows:=0;
 HelpStop:=False;
 HelpLn('Commandes internes de CMD.EXE :');
 HelpLn('');
 HelpLn('ALIAS     Cette commande permet de d'#130'finir un alias (raccourci) de commande.');
 HelpLn('BEEP      Cette commande permet d'''#130'mettre un son par le haut-parleur du PC (4DOS).');
 HelpLn('BREAK     Cette commande permet de fixer ou de demander l''etat du Ctrl+Break.');
 HelpLn('CALL      Cette commande permet d''appeler une sous-routine');
 HelpLn('CD        Cette commande permet de fixer ou de demander le repertoire courant.');
 HelpLn('CHCP      Cette commande permet de changer le page de code');
 HelpLn('CHDIR     Cette commande permet de fixer ou de demander le repertoire courant.');
 HelpLn('CLS       Cette commande permet d''effacer l''ecran.');
 HelpLn('CODEPAGE  Cette commande permet de preparer les pages de codes du systeme.');
 HelpLn('COLOR     Cette commande permet de d'#130'finir la couleur du texte et du fond (4DOS).');
 HelpLn('COPY      Cette commande permet d''effacer la copie de fichier vers un autre '+
  'emplacement.');
 HelpLn('CTTY      Cette commande permet de changer le p'#130'riph'#130'rique de la console de '+
  'l''interpr'#130'teur (CTTY COM1, CTTY CON).');
 HelpLn('DATE      Cette commande permet de fixer ou de demander la date du systeme d''exploitation');
 HelpLn('DETACH    Cette commande permet de lancer un programme en arriere-plan, sans fenetre.');
 HelpLn('DPATH     Cette commande permet d''indiquer les repertoires des fichiers de donnees.');
 HelpLn('DUMPPROCESS Cette commande permet d''ecrire un vidage des processus en erreur.');
 HelpLn('DEL       Cette commande permet d''effectuer la suppression de fichier sur un '+
  'unite de disque.');
 HelpLn('DELETE    Cette commande permet d''effectuer la suppression de fichier sur un '+
  'unite de disque.');
 HelpLn('DESCRIBE  Cette commande permet de cr'#130'er, modifier ou supprimer la description '+
  'd''un fichier (4DOS).');
 HelpLn('DIR       Cette commande permet d''afficher le contenu d''un repertoire dans '+
  'l''unite de disque.');
 HelpLn('DIRS      Cette commande permet d''afficher la pile des r'#130'pertoires de PUSHD (4DOS).');
 HelpLn('ECHO      Cette commande permet d''activer ou desactiver le prompt de commande '+
  'ou d''afficher un message sur le console du systeme d''exploitation.');
 HelpLn('ENDLOCAL  Cette commande permet de rendre l''environnement sauve par SETLOCAL.');
 HelpLn('ERA       Cette commande permet d''effectuer la suppression de fichier sur un unite de disque.');
 HelpLn('ERASE     Cette commande permet d''effectuer la suppression de fichier sur un unite de disque.');
 HelpLn('EXIT      Cette commande permet de quitter l''interpreteur de commande.');
 HelpLn('EXTPROC   Cette directive designe l''interpreteur d''un fichier de commandes.');
 HelpLn('FOR       Cette commande permet d''effectuer le traitement d''un groupe de '+
  'fichier a une commande.');
 HelpLn('FREE      Cette commande permet d''afficher l''espace total, utilis'#130' et libre des '+
  'unit'#130's de disque (4DOS).');
 HelpLn('HELP      Cette commande permet d''afficher la liste des commandes');
 HelpLn('HISTORY   Cette commande permet d''afficher ou de modifier l''historique des commandes '+
  '(HISTORY EDIT : dans l'''#130'diteur).');
 HelpLn('GOTO      Cette commande permet d''aller '#133' une '#130'tiquette d''un fichier de commandes.');
 HelpLn('IF        Cette commande permet d''effectuer une commande conditionnelle.');
 HelpLn('LH        Cette commande est l''abr'#130'viation de LOADHIGH.');
 HelpLn('LIBPATH   Cette commande permet d''indiquer les r'#130'pertoires de recherche des DLL.');
 HelpLn('LOADHIGH  Cette commande permet d''effectuer le chargement d''un programme dans la mÇmoire '+
  'supÇrieur (entre le 640 Ko et 1 Mo).');
 HelpLn('MD        Cette commande permet de creer un repertoire.');
 HelpLn('MKDIR     Cette commande permet de creer un repertoire.');
 HelpLn('PATH      Cette commande permet de fixer ou de demander les chemins de recherche par dÇfaut pour '+
  'trouver les exÇcutables dans le systäme d''exploitation.');
 HelpLn('PAUSE     Cette commande permet d''afficher un message de pause et une '+
  'attente d''une action utilisateur pour poursuivre.');
 HelpLn('POPD      Cette commande permet de revenir au r'#130'pertoire sauvegard'#130' par PUSHD (4DOS).');
 HelpLn('PROMPT    Cette commande permet de fixer ou de demander le prompt affichÇ par l''interprÇteur '+
  'de commande du systäme d''exploitation.');
 HelpLn('PUSHD     Cette commande permet d''empiler l''unit'#130' et le r'#130'pertoire courants (4DOS).');
 HelpLn('RD        Cette commande permet de supprimer un repertoire vide.');
 HelpLn('REBOOT    Cette commande permet de red'#130'marrer l''ordinateur, apr'#138's confirmation (4DOS).');
 HelpLn('REM       Cette commande permet d''indiquer une remarque.');
 HelpLn('REN       Cette commande permet de renommer un fichier.');
 HelpLn('RENAME    Cette commande permet de renommer un fichier.');
 HelpLn('RMDIR     Cette commande permet de supprimer un repertoire vide.');
 HelpLn('SET       Cette commande permet de fixer ou demander le contenu des '+
  'variables d''environnement du systeme d''exploitation');
 HelpLn('SETLOCAL  Cette commande permet de sauver l''environnement et le repertoire courant.');
 HelpLn('SHIFT     Cette commande permet de changer la position d''un paramätre '+
  'de fichier de traitement par lots (Batch).');
 HelpLn('TIME      Cette commande permet de fixer ou l''heure du systeme '+
  'd''exploitation');
 HelpLn('TPC       Alias pr'#130'd'#130'fini : compilateur Turbo Pascal 7 (OS2PC -tp7 -CD, '+
  'programme MS-DOS ; HELP TPC).');
 HelpLn('TRACE     Cette commande permet d''activer ou d''arr'#136'ter le tra'#135'age du syst'#138'me (TRACEFMT).');
 HelpLn('TRUENAME  Cette commande permet d''afficher le nom complet d''un unite, repertoire ou d''un nom de fichier');
 HelpLn('TYPE      Cette commande permet d''afficher le contenu d''un fichier');
 HelpLn('UNALIAS   Cette commande permet de supprimer des alias.');
 HelpLn('VER       Cette commande permet de demander la version du systeme d''exploitation.');
 HelpLn('VERIFY    Cette commande permet de fixer ou de demander l''etat du '+
  'drapeau de verification de lecture de secteur d''unite '+
  'd''allocation du systeme d''exploitation.');
 HelpLn('VOL       Cette commande permet d''afficher le nom du volume d''une unite de disque.');
 HelpLn('');
 HelpLn('Commandes externes (HELP commande ou commande /? : aide de la commande) :');
 HelpLn('');
 For J:=1 to NExtCmd do
  If ExtCmdFile(ExtCmdName[J])<>''Then
   HelpLn(ExtCmdName[J]+Copy('          ',1,10-Length(ExtCmdName[J]))+ExtCmdDesc[J]);
End;

Procedure UnknownCommand;
Var
 Err:Word;
Begin
 Exec(CurrCommand,ParamList);
 Err:=DosError;
 If Err=0Then ErrorLevel:=DosExitCode Else ErrorLevel:=1;Inc(LevelSet);
 {$IFDEF OS2PC}
  TextModeBack;
 {$ENDIF}
  { les messages qui suivent vont a la console }
 If(RedirOn)and(RedirLevel=InCmd)Then StopRedir;
 Case Err of
  0:;
  2:WriteLn('Commande ou nom de fichier non reconnu');
  Else Write(GetErrorMessage(Err));
 End;
 If(((InCmd=0)or(Echo))and(Nested=0))or(Err<>0)Then WriteLn;
End;

{ Fichier de commandes : NOM.CMD (OS/2) ou NOM.BAT, ou le nom donne avec
  son extension ; '' sinon }
Function BatchName(S:String):String;
Var
 U:String;
 K:Integer;
Begin
 BatchName:='';
 U:=StrToUpper(S);
 If((Copy(U,Length(U)-3,4)='.CMD')or(Copy(U,Length(U)-3,4)='.BAT'))and FileExist(S)Then BatchName:=S Else
 Begin
  { un nom qui a deja une extension (C:\ZEROXDER.EXE) n'est pas un
    fichier de commandes : sans ce test, NOM.EXE.CMD etait cherche et le
    CD (noms 8.3) le trouvait, d'ou "Probleme de lecture du fichier de
    traitement par lot ZEROXDER.EXE.CMD" }
  K:=Length(U);
  While(K>0)and(U[K]<>'')and(U[K]<>'/')and(U[K]<>':')and(U[K]<>'.')do Dec(K);
  If(K>0)and(U[K]='.')Then Exit;
  If FileExist(S+'.CMD')Then BatchName:=S+'.CMD' Else
  If FileExist(S+'.BAT')Then BatchName:=S+'.BAT';
 End;
End;

{ Executer le fichier de commandes Name avec les parametres Args.
  EXTPROC en premiere ligne : l'interpreteur designe recoit le nom du
  fichier et les parametres. Les lignes vides et les etiquettes sont
  sautees ; @ en tete : la ligne n'est pas affichee. A la fin, les
  SETLOCAL restes ouverts sont rendus. }
Procedure RunBatch(Name,Args:String);
Var
 FileBat:Text;
 LastEcho,First,Found:Boolean;
 L,U:String;
 Err:Word;
 K:Integer;
Begin
 If InCmd>=MaxBat Then Begin
  WriteLn('Limite de ',MaxBat,' fichiers de commandes imbriqu'#130's.');
  Exit;
 End;
 Assign(FileBat,Name);
 {$I-}Reset(FileBat);{$I+}
 Err:=IoResult;
 If Err<>0Then Begin
  WriteLn('Probleme de lecture du fichier de traitement par lot ',Name);
  Exit;
 End;
 Inc(InCmd);
 BatArgs[InCmd]:=Name;
 If Args<>''Then BatArgs[InCmd]:=Name+' '+Args;
 BatShift[InCmd]:=0;
 BatStop[InCmd]:=False;
 BatLocal[InCmd]:=LocalN;
 LastEcho:=Echo;
 First:=True;
 While Not EOF(FileBat)and Not BatStop[InCmd]and Not Terminated do Begin
  ReadLn(FileBat,L);
  L:=TrimL(L);
  U:=StrToUpper(L);
  If(First)and(Copy(U,1,8)='EXTPROC ')Then Begin
   { interpreteur externe : il traite tout le fichier }
   L:=TrimR(TrimL(Copy(L,9,255)));
   CmdStr:=L+' '+Name;
   If Args<>''Then CmdStr:=CmdStr+' '+Args;
   RunCommand;
   Break;
  End;
  First:=False;
  If(L='')or(L[1]=':')Then Continue;
  If L[1]='@'Then Begin
   L:=TrimL(Copy(L,2,255));
   If L=''Then Continue;
  End
   Else
  If(Echo)Then WriteLn(L);
  RunLine(BatSubst(L),False);
  If(PendingGoto<>'')and(GotoLevel=InCmd)Then Begin
   { GOTO : relire le fichier depuis le debut jusqu'a :etiquette }
   U:=PendingGoto;
   PendingGoto:='';
   Close(FileBat);
   Reset(FileBat);
   First:=False;
   Found:=False;
   While Not EOF(FileBat)do Begin
    ReadLn(FileBat,L);
    L:=TrimL(L);
    If(L<>'')and(L[1]=':')Then Begin
     L:=TrimL(Copy(L,2,255));
     K:=1;
     While(K<=Length(L))and Not(L[K]in CsLblEnd)do Inc(K);
     If Copy(StrToUpper(Copy(L,1,K-1)),1,8)=Copy(U,1,8)Then Begin
      Found:=True;
      Break;
     End;
    End;
   End;
   If Not(Found)Then Begin
    WriteLn('SYS1739: Le syst'#138'me ne trouve pas l'''#130'tiquette indiqu'#130'e - ',U,'.');
    Break;
   End;
  End;
 End;
 Close(FileBat);
 While LocalN>BatLocal[InCmd]do EndLocalPop;
 If Not Terminated Then Echo:=LastEcho;
 Dec(InCmd);
End;

{ demande 236 : rang de la commande interne C dans CommandList (-1 : ce
  n'en est pas une) ; la longueur et la premiere lettre ecartent presque
  toutes les entrees sans comparer les chaines }
Function CmdIndex(Const C:String):LongInt;
Var
 I:LongInt;
Begin
 CmdIndex:=-1;
 If(C='')or(Length(C)>11)Then Exit;
 For I:=Low(CommandList) to High(CommandList) do
  If(Length(CommandList[I])=Length(C))and(CommandList[I][1]=C[1])Then
   If CommandList[I]=C Then Begin
    CmdIndex:=I;
    Exit;
   End;
End;

Procedure RunCommand;
Label
 Restart;
Var
 CmdK:LongInt;         { rang de la commande interne (CmdIndex) }
 LastEcho:Boolean;
 FileBat:Text;
 OY:Byte;
 Error:Word;
 PipeS:String;
 WasRedir:Boolean;
 CurIn:String;         { tube lu par cette commande (cote droit) }
 InF:File;
 InOpen:Boolean;
 MyPipe:Boolean;       { cette commande ecrit dans un tube (A | B) }
 MyPipeCmd,MyOut:String;
 MyIn:String;          { redirection d'entree < de cette commande }
 CurErase:String;      { fichier a effacer apres la commande (tube) }
 WasErr:Boolean;       { 2> deja en place (commande imbriquee) }
Begin
 WasRedir:=RedirOn;
 WasErr:=ErrRedirOn;
 CurIn:='';CurErase:='';InOpen:=False;MyPipe:=False;
  { ligne vide : rien a faire (sans cela, l'ancien nom de commande
    restait et donnait "Programme introuvable") }
 If TrimR(TrimL(CmdStr))=''Then Exit;
  { Change d'unit, de disque A:, B:, C:, D:,... }
 If(Length(CmdStr)=2)and(CmdStr[2]=':')and(CmdStr[1]in CsLetter)Then Begin
  {$I-}GetDir(Ord(UpCase(CmdStr[1]))-64,PipeS);
  If PipeS<>''Then ChDir(PipeS)
              Else ChDir(CmdStr+'\');{$I+}
  Error:=IoResult;
  If Error<>0Then WriteLn(GetErrorMessage(Error));
  Exit;
 End;
  { Recherche une commande interne }
Restart:
  { cote droit d'un tube : l'entree standard vient du fichier ecrit par la
    commande de gauche (PipeIn) ; les variables du tube sont gardees en
    local (une commande imbriquee, ex. un fichier .CMD, les reutilise) }
 CurIn:=PipeIn;
 PipeIn:='';
 PipeToCommand:=False;
 ExtractCommand;
 MyPipe:=PipeToCommand;
 MyPipeCmd:=PipeCommand;
 MyOut:=PipeOut;
 MyIn:=InRedir;
 InRedir:='';
 PipeToCommand:=False;
 CurErase:=CurIn;
  { < fichier : remplace le tube eventuel (A | B < F) ; le fichier de
    l'utilisateur n'est pas efface apres la commande }
  { < CON : le clavier (rien a rediriger) ; < NUL : fin de fichier }
 If StrToUpper(MyIn)='CON'Then MyIn:='';
 If MyIn<>''Then Begin
  If(StrToUpper(MyIn)<>'NUL')and Not FileExist(MyIn)Then Begin
    { la sortie > ou | est deja ouverte : le message va a l'ecran }
   If Not(WasRedir)Then StopRedir;
   If Not(WasErr)Then StopErrRedir;
   WriteLn('Fichier introuvable : ',MyIn);
   ErrorLevel:=1;Inc(LevelSet);
   If CurIn<>''Then StdInClose(CurIn,InF,InOpen);
   If(MyPipe)Then StdInClose(MyOut,InF,InOpen);
   Exit;
  End;
  If CurIn<>''Then StdInClose(CurIn,InF,InOpen);
  CurIn:=MyIn;
  CurErase:='';
 End;
 If(CurIn<>'')and(StrToUpper(CurrCommand)<>'MORE')Then StdInOpen(CurIn,InF,InOpen);
 CommandFound:=False;
 CmdK:=CmdIndex(CurrCommand);
 For J:=Low(CommandList) to High(CommandList) do Begin
  If(CurIn<>'')and(StrToUpper(CurrCommand)='MORE')Then Begin
    { MORE interne : affiche le tube page par page }
   Assign(PipeFile,CurIn);
   {$I-}Reset(PipeFile);{$I+}
   If IoResult=0Then Begin
    OY:=1;
    While Not EOF(PipeFile)do Begin
     ReadLn(PipeFile,PipeS);
     WriteLn(PipeS);
     Inc(OY);
     If OY=25 Then Begin
      Write('Presse ESC pour quitter ou une autre touche pour continuer...');
      If ReadKey=#27 Then Begin
       WriteLn;
       Break;
      End;
      OY:=1;
     End;
    End;
    Close(PipeFile);
   End;
   StdInClose(CurErase,InF,InOpen);
   CurIn:='';
   Pipe:=False;
   CommandFound:=True;
   Break;
  End
   Else
  If J=CmdK Then Begin
   Case(J)of
    0:BreakCommand;
    1:CallCommand;
    2:ChDirCommand;
    3:CHCPCommand;
    4:ChDirCommand;
    5:CLSCommand;
    6:CopyCommand;
    7:CTTYCommand;
    8:DeleteCommand;
    9:DeleteCommand;
    10:DirCommand;
    11:EchoCommand;
    12:EraseCommand;
    13:EraseCommand;
    14:Terminated:=ExitCommand;
    15:ForCommand;
    16:HelpCommand;
    17:IfCommand;
    18:LoadHighCommand;
    19:MkDirCommand;
    20:MkDirCommand;
    21:PathCommand;
    22:PauseCommand;
    23:PromptCommand;
    24:RmDirCommand;
    25:RemCommand;
    26:RenameCommand;
    27:RenameCommand;
    28:RmDirCommand;
    29:SetCommand;
    30:ShiftCommand;
    31:TimeCommand;
    32:TrueNameCommand;
    33:TypeCommand;
    34:VerCommand;
    35:VerifyCommand;
    36:VolCommand;
    37:DateCommand;
    38:CodePageCommand;
    39:DetachCommand;
    40:DPathCommand;
    41:DumpProcessCommand;
    42:EndLocalCommand;
    43:ExtProcCommand;
    44:SetLocalCommand;
    45:GotoCommand;
    46:LibPathCommand;
    47:LoadHighCommand;
    48:TraceCommand;
    49:AliasCommand;
    50:UnaliasCommand;
    51:HistoryCommand;
    52:DescribeCommand;
    53:ColorCommand;
    54:BeepCommand;
    { demandes 308 a 311 }
    55:RebootCommand;
    56:PushdCommand;
    57:PopdCommand;
    58:DirsCommand;
    59:FreeCommand;
   End;
   { J (globale) peut avoir change dans un appel imbrique (CALL) }
   CommandFound:=True;
   Break;
  End;
 End;
  { un programme externe ecrit lui aussi dans la redirection (heritee) }
 If Not(CommandFound)and(MyPipe)Then Begin
  UnknownCommand;
  CommandFound:=True;
 End;
 If(MyPipe)Then Begin
   { la commande de gauche est finie : la suivante lit son fichier }
  If Not(WasRedir)Then StopRedir;
  If Not(WasErr)Then StopErrRedir;
  If CurIn<>''Then StdInClose(CurErase,InF,InOpen);
  CurIn:='';
  PipeIn:=MyOut;
   { demande 233 : alias a droite du tube }
  CmdStr:=AliasPipe(MyPipeCmd);
  PipeCommand:='';
  MyPipe:=False;
  If CmdStr=''Then Begin
   StdInClose(PipeIn,InF,InOpen);
   PipeIn:='';
   Exit;
  End;
  Goto Restart;
 End;
 If(CommandFound)Then Begin
  If Not(WasRedir)Then StopRedir;
   { pas de ligne vide entre les commandes d'un fichier en ECHO OFF, ni
     apres une commande lancee par IF, FOR ou LOADHIGH }
  If((InCmd=0)or(Echo))and(Nested=0)Then WriteLn;
 End;
 If Not(CommandFound)Then Begin
  If CmdStr='?'Then Begin
   For I:=Low(CommandList) to High(CommandList) do Write(PadRight(CommandList[I],12));
   WriteLn;
   WriteLn;
  End
   Else
  If BatchName(CurrCommand)<>''Then Begin
   { sans CALL : le fichier nomme remplace le fichier courant }
   LastEcho:=False;
   If InCmd>0Then LastEcho:=True;
   RunBatch(BatchName(CurrCommand),ParamList);
   If(LastEcho)and(InCmd>0)Then BatStop[InCmd]:=True;
  End
  Else
  UnknownCommand;
  If Not(WasRedir)Then StopRedir;
 End;
  { fin du cote droit d'un tube : clavier et fichier supprime }
 If CurIn<>''Then StdInClose(CurErase,InF,InOpen);
  { fin du 2> de la commande (demande 302) }
 If Not(WasErr)Then StopErrRedir;
End;


{ CMD /C commande, CMD /K commande : la suite de la ligne de commande
  brute (GetCommandLineA du noyau) apres le premier /C ou /K hors des
  guillemets, telle qu'elle a ete tapee. ParamStr retire les guillemets :
  refaire la commande avec ParamStr changeait CMD /C ECHO "a & b" en deux
  commandes (demande 251). False : ligne absente ou sans /C ni /K. }
Function RawCmdTail(Var S:String):Boolean;
Type TZ=Array[0..1023]of Char;
Var P:LongInt; Z:^TZ; L,T:String; K,N:Integer; InQ:Boolean;
Begin
 RawCmdTail:=False;
 P:=KGetCmdLine;
 If P=0Then Exit;
 Z:=Pointer(P);
 L:='';N:=0;
 While(N<1000)and(Z^[N]<>#0)and(Length(L)<255)do Begin
  L:=L+Z^[N];Inc(N);
 End;
 { sauter le nom du programme (entre guillemets ou jusqu'a l'espace) }
 K:=1;
 While(K<=Length(L))and(L[K]=' ')do Inc(K);
 If(K<=Length(L))and(L[K]='"')Then Begin
  Inc(K);
  While(K<=Length(L))and(L[K]<>'"')do Inc(K);
  Inc(K);
 End
 Else While(K<=Length(L))and(L[K]<>' ')do Inc(K);
 InQ:=False;
 While K<=Length(L)do Begin
  If L[K]='"'Then InQ:=Not InQ
  Else If(Not InQ)and(L[K]='/')and(K<Length(L))and(L[K-1]=' ')and
         ((UpCase(L[K+1])='C')or(UpCase(L[K+1])='K'))and
         ((K+2>Length(L))or(L[K+2]=' '))Then Begin
   T:=Copy(L,K+2,255);
   While(Length(T)>0)and(T[1]=' ')do Delete(T,1,1);
   While(Length(T)>0)and(T[Length(T)]=' ')do Delete(T,Length(T),1);
   { CMD /C "commande & suite" : des guillemets qui entourent toute la
     commande (et seulement ces deux-la) sont retires, comme CMD.EXE }
   If(Length(T)>=2)and(T[1]='"')and(T[Length(T)]='"')and(Pos('"',Copy(T,2,Length(T)-2))=0)Then
    T:=Copy(T,2,Length(T)-2);
   If T=''Then Exit;
   S:=T;
   RawCmdTail:=True;
   Exit;
  End;
  Inc(K);
 End;
End;

BEGIN
 {$IFDEF FPC}
  {$IFDEF WINDOWS}
   {$IFNDEF OS2PC}
    SetUseACP(False);
   {$ENDIF}
  {$ENDIF}
 {$ENDIF}
 CmdRows:=Hi(WindMax)+1;
 CmdAttr:=$07;
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English Else
  If StrToUpper(Copy(TmpLanguage,1,2))='GR'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='IT'Then Language:=_Italian Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='SP')or(StrToUpper(Copy(TmpLanguage,1,2))='ES')Then Language:=_Spain;
 End;
 Echo:=True;Pipe:=False;PipeToCommand:=False;RedirOn:=False;
 ErrRedirOn:=False;ErrRedirOpen:=False;ErrTarget:='';
 PipeIn:='';PipeOut:='';PipeCommand:='';InRedir:='';
 InCmd:=0;LocalN:=0;Terminated:=False;
 ErrorLevel:=0;LevelSet:=0;PendingGoto:='';GotoLevel:=0;Nested:=0;ForN:=0;
  { demandes 309 et 310 : pile de PUSHD et POPD vide }
 PdStkN:=0;
  { demande 233 : alias predefinis et fichier d'alias }
 AliasInit;
 If(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')Then Begin
  Case Language of
   _English:Begin
    WriteLn('CMD : Start a new copy of the DOS Command Interpreter.');
    WriteLn;
    WriteLn('Syntax :  CMD [/C command] [/K command]');
    WriteLn;
    WriteLn('  /C  Runs the command, then ends.');
    WriteLn('  /K  Runs the command, then keeps the prompt open (EXIT to quit).');
   End;
   Else Begin
    WriteLn('CMD : Cette commande permet de lancer l''interpreteur de commande.');
    WriteLn;
    WriteLn('Syntaxe : CMD [/C commande] [/K commande]');
    WriteLn;
    WriteLn('  /C  Execute la commande puis se termine.');
    WriteLn('  /K  Execute la commande puis garde l''invite ouverte (EXIT pour quitter).');
   End;
  End;
 End
  Else
 Begin
 KeepOpen:=False;
 If ParamCount>1Then Begin
  Option:=optNone;
  For I:=1 to ParamCount do Begin
   If(Option=optCommand)or(Option=optKeep)Then Begin
    { CMD /C commande parametres... : tout ce qui suit /C est la commande ;
      CMD /K commande... : de meme, puis l'invite reste ouverte (comme
      CMD.EXE d'OS/2 ; l'Explorateur s'en sert pour Git clone, SVN
      Checkout et Analyser le disque) }
    KeepOpen:=Option=optKeep;
    { /K : la banniere avant la commande, pour que sa sortie reste visible }
    If KeepOpen Then HomeMessage;
    { la commande telle qu'elle a ete tapee (guillemets compris, demande
      251) ; ParamStr les retire : CMD /C ECHO "a=6&b=7" coupait au & }
    If Not RawCmdTail(CmdStr)Then Begin
     CmdStr:=ParamStr(I);
     For J:=I+1 to ParamCount do CmdStr:=CmdStr+' '+ParamStr(J);
    End;
     { A & B, A && B, A || B : commandes enchainees }
    RunLine(CmdStr,True);
    Option:=optNone;
    Break;
   End
    Else
   If StrToUpper(ParamStr(I))='/C'Then Option:=optCommand
    Else
   If StrToUpper(ParamStr(I))='/K'Then Option:=optKeep
    Else
   Begin
    WriteLn('Parametre non reconnu : ',ParamStr(I));
   End;
  End;
 End;
 If(ParamCount<=1)or(KeepOpen)Then
 Begin
  Terminated:=False;
  If Not KeepOpen Then HomeMessage;
   { completion des noms par Tab dans l'editeur de ligne du noyau
     (KrnTaskCtl 124) : Tab complete le dernier mot (fichier ou
     repertoire, chemin relatif ou absolu, avec l'unite), les Tab
     suivants font defiler les noms (Maj+Tab : en arriere) ; seulement
     pour l'invite de CMD, pas pour les programmes qu'il lance }
  TabPrev:=KTaskCtl(124,1,0,0);
  Repeat
   ShowPrompt;
   ReadLn(CmdStr);
   RunLine(CmdStr,True);
  Until Terminated;
 End;
 { CMD /C commande : le code de retour de la commande devient celui de
   CMD.EXE, comme sous OS/2 (CMD /C PROG puis %ERRORLEVEL% ; demande 251) }
 If(ParamCount>1)and Not KeepOpen Then Halt(ErrorLevel);
 End;
END.