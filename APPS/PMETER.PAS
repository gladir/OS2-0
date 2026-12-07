{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PMETER - Test de charge : tests de charge et de mesure des
   performances a la maniere d'Apache JMeter, avec une interface
   Presentation Manager (plan de test, proprietes, recepteurs).
}

{ Origine
  -------
  Portage pour OS2-Zero de PMETER.PAS (version 2.00) du depot DEV-COOLS de
  l'auteur (clone de JMeter en Pascal pour DOS, Windows et Linux, avec une
  interface faite a l'unite Graph). Le moteur est repris tel quel ; les
  appels systeme (Winsock, WinInet, libc, OpenSSL) et l'interface Graph
  sont remplaces par les services d'OS2-Zero.

  Ce que fait le programme
  ------------------------
  Un plan de test (fichier .PMT en texte, ou .JMX d'Apache JMeter) decrit
  des groupes d'unites (utilisateurs virtuels) ; chaque unite execute les
  echantillonneurs de son groupe (requete HTTP ou HTTPS, TCP, DNS, acces a
  un fichier, execution d'un programme, pause), organises par des
  controleurs logiques (transaction, boucle, Si, Tant que, une seule fois,
  simple). Les elements de configuration (en-tetes, temoins, valeurs HTTP
  par defaut, variables, source CSV), les minuteries, les assertions et
  les extracteurs completent le plan ; les variables et les fonctions
  (numero de l'unite, nombre aleatoire, UUID, horodatage...), ecrites
  avec un dollar et des accolades, sont remplacees a l'execution. Les resultats donnent le rapport de synthese, le rapport
  agrege (mediane, 90, 95 et 99 centiles), l'arbre de resultats, six
  graphiques, un fichier JTL (CSV de JMeter), un rapport CSV et un tableau
  de bord HTML avec APDEX.

  Moteur
  ------
  Le moteur est une boucle d'evenements a un seul fil : chaque unite
  virtuelle est un automate (attente, minuterie, connexion, envoi,
  reception) et la boucle attend l'activite des sockets non bloquantes par
  le select d'OS/2 de TCPIP32.DLL (tableau de sockets, lectures puis
  ecritures, delai en millisecondes). Particularites d'OS2-Zero :
   - connect de TCPIP32 est toujours bloquant : la connexion est faite,
     puis la socket passe en mode non bloquant (FIONBIO) ;
   - TCPIP32 offre 96 sockets pour tout le systeme : 48 unites au plus ;
   - HTTPS passe par TLS32.DLL, qui ne gere qu'une connexion a la fois et
     de facon bloquante : une requete HTTPS est faite d'un bloc (connexion,
     tunnel CONNECT du mandataire si besoin, poignee de main TLS avec SNI,
     envoi, reception), l'une apres l'autre et sans connexion persistante ;
   - l'heure vient de GetTickCount (100 Hz), affinee entre deux
     impulsions par le compteur de cycles du processeur (RDTSC) etalonne
     sur l'horloge du systeme ; la date de GetDate et GetTime ;
   - les programmes de Presentation Manager ne sont pas preemptes : le
     moteur cede le processeur (DosSleep) au moins toutes les 20 ms ;
   - la virgule flottante du runtime d'OS2PC laisse les exceptions
     visibles : les calculs du moteur sont gardes comme dans l'original.
  Les messages du moteur (console de l'original) vont dans la variable
  texte Cons, ouverte sur le journal PMETER.LOG du repertoire temporaire.

  Interface Presentation Manager
  ------------------------------
  La fenetre principale (style OS/2 Warp 3, 640 x 480 en 16 couleurs)
  montre a gauche l'arbre du plan et a droite le panneau des proprietes
  de l'element choisi : champs de saisie, cases a cocher, listes
  deroulantes et boutons de PM (WC_ENTRYFIELD, WC_BUTTON, WC_COMBOBOX,
  WC_LISTBOX ; les cles repetees, comme les en-tetes ou les variables, ont
  une liste et des boutons Ajouter, Modifier, Retirer). Pour un recepteur,
  la vue (rapport de synthese, rapport agrege, arbre de resultats avec les
  onglets Resultat, Requete et Reponse, graphique) occupe le bas du
  panneau. L'arbre, les vues, les etiquettes et la barre d'etat sont
  dessines dans une image en memoire de 8 bits (palette de 16 couleurs,
  police 8 x 16 du VGA lue par VioGetFont) recopiee par GpiDrawBits ; les
  graphiques reprennent le trace du moteur (DrawChart). Menus : Fichier,
  Edition, Executer, Options, Aide ; clic droit sur l'arbre : menu
  contextuel. Les boites Ouvrir et Enregistrer sont propres au programme
  (WinFileDlg n'existe pas dans OS2-Zero).

  Le test tourne dans un fil cree par DosCreateThread : la fenetre lit
  l'etat du moteur (compteurs, statistiques, echantillons) a chaque
  minuterie WM_TIMER (250 ms) et redessine la barre d'etat et la vue du
  recepteur ; le moteur cede le processeur regulierement, la souris et le
  bureau restent libres. Arreter (Echap) demande la fin des echantillons
  en cours ; une seconde fois interrompt aussitot le test. Le plan edite
  est ecrit au format PMT dans le repertoire temporaire, puis relu par
  LoadPlanPMT (comme dans l'original) avant chaque execution.

  Ligne de commande
  -----------------
   PMETER                    fenetre avec un plan vide
   PMETER plan.pmt           ouvre un plan (.PMT ou .JMX)
   PMETER /TEST plan.pmt     execute le plan sans fenetre ; le journal et
                             le resume sont recopies sur COM1
   PMETER /TEST /URL:http://hote/ /THREADS:5 /COUNT:10 [options]
                             test rapide d'une adresse (options du PMETER
                             d'origine : /JTL, /HTML, /CSV, /DURATION...)
  Le CD-ROM (C:) est en lecture seule : le programme se place dans le
  repertoire temporaire (TEMP ou TMP, sinon D:) ; les fichiers de
  resultats indiques sans chemin y sont ecrits.

  Non repris de l'original
  ------------------------
  Le menu interactif en mode texte et l'assistant de creation, les
  annuler/retablir, la recherche et le remplacement dans l'arbre, le
  glisser-deposer, le presse-papiers du systeme (le copier-coller des
  elements reste interne), les fichiers recents et les preferences, les
  graphiques plein ecran et l'ouverture du rapport dans un navigateur.
}

Program PMeter;

{$R-,S-,I-}

Uses DOS;

Var
 Cons:Text;   { Sortie du moteur (console de l'original) }



Const
 PMeterVersion='2.00';
 MaxVU=48;           { TCPIP32 : 96 sockets pour tout le systeme }
 MaxSteps=200;
 MaxGroups=16;
 MaxLabels=100;
 MaxBlocks=512;      { 512 x 1024 echantillons conserves au plus }
 BodyCap=65536;
 HdrCap=16384;
 MaxErrTypes=60;
 MaxVars=64;
 BlockSize=1024;
 MaxSeries=6;
 MaxPts=150;
 HistSize=3601;
 MaxDnsCache=64;
 RecvTmpSize=16384;

  { Types d'elements (TItem.Kind) }
 ikHeader=1;
 ikParam=2;
 akBodyContains=10;
 akBodyNotContains=11;
 akBodyEquals=12;
 akBodyNotEquals=13;
 akHeaderContains=14;
 akHeaderNotContains=15;
 akCodeIs=16;
 akCodeIsNot=17;
 akMaxDuration=18;
 akMinSize=19;
 akMaxSize=20;
 xkBoundary=30;
 xkJson=31;
 xkHeader=32;
  { Recepteurs (Listeners) }
 lkSummary=40;
 lkAggregate=41;
 lkTree=42;
 lkGraph=43;
 lkWriter=44;
 lkHtml=45;
 lkFirst=40;
 lkLast=45;

  { Politique en cas d'erreur d'un echantillon }
 oeContinue=0;
 oeStopThread=1;
 oeStopTest=2;
 oeNextLoop=3;

  { Minuteries }
 tkNone=0;
 tkConstant=1;
 tkUniform=2;
 tkGaussian=3;
 tkOff=$80;        { Bit indiquant une minuterie desactivee }

  { Modes de corps de reponse HTTP }
 bmNone=0;
 bmLength=1;
 bmChunked=2;
 bmClose=3;

  { Etats du decodage par morceaux (chunked) }
 csSize=0;
 csData=1;
 csDataEnd=2;
 csTrailer=3;

  { Couleurs (palette a 16 couleurs de type VGA) }
 clBlack=0;
 clGrid=7;
 clAxis=8;
 clWhite=15;

  { Moteurs de rendu graphique }
 gbText=0;
 gbSvg=1;
 gbBgi=2;      { Unite Graph (interface graphique) }

  { Types de graphiques }
 gkRespTime=1;
 gkThroughput=2;
 gkThreads=3;
 gkPercentiles=4;
 gkDistribution=5;
 gkBytes=6;
 gkLast=6;

Type
  TSock=LongInt;
 PStr=^String;
  TByteArr=Array[0..65519] of Byte;
 PByteArr=^TByteArr;

 TStepKind=(skHttp,skTcp,skFile,skExec,skPause,skTxBegin,skTxEnd,skDns,
            skOnce,skIf,skLoop,skWhile,skSimple,skCtlEnd);

 PItem=^TItem;
 TItem=Record
  Kind:Byte;
  A,B,C,D:PStr;
  N:LongInt;
  Off:Boolean;       { Element desactive }
  Next:PItem;
 End;

 PStep=^TStep;
 TStep=Record
  Kind:TStepKind;
  Group:Integer;
  Name:String[80];
  Method:String[12];
  Url:PStr;          { HTTP : URL ; TCP : hote:port ; FILE : chemin ;
                       EXEC : programme ; DNS : hote }
  Params:PStr;       { EXEC : parametres ; TCP : donnees a envoyer }
  Body:PStr;         { HTTP : corps de la requete }
  BodyFile:PStr;     { HTTP : fichier contenant le corps }
  BodyData:PByteArr; { Contenu de BodyFile charge en memoire }
  BodyLen:LongInt;
  Expect:PStr;       { TCP : texte attendu ; FILE : mode }
  Cond:PStr;         { Condition d'execution (If Controller) }
  Headers:PItem;
  ParamList:PItem;
  Asserts:PItem;
  Extracts:PItem;
  Timeout:LongInt;
  ConnTimeout:LongInt;
  Think:LongInt;     { Pause apres l'echantillon (ms) }
  TimerKind:Byte;    { Minuterie propre a l'echantillon }
  TimerDelay,TimerRange:LongInt;
  Size:LongInt;      { FILE WRITE : taille ; PAUSE : duree }
  ExitCode:LongInt;  { EXEC : code de sortie attendu (-1 = tous) }
  Follow:Boolean;
  KeepAlive:Boolean;
  Once:Boolean;
  ReadResp:Boolean;
  NeedBody:Boolean;
  LabelIdx:Integer;  { -1 = nom dynamique }
  TxMatch:Integer;   { Index de l'element correspondant (debut/fin de bloc) }
  Disabled:Boolean;  { Element desactive par l'utilisateur }
  Skip:Boolean;      { Desactive, directement ou par un controleur parent }
  Depth:Byte;        { Controleur de boucle : niveau d'imbrication }
 End;

 PGroup=^TGroup;
 TGroup=Record
  Name:String[80];
  Threads:LongInt;
  RampUp:LongInt;      { Secondes }
  Loops:LongInt;       { -1 = infini }
  Duration:LongInt;    { Secondes, 0 = sans limite }
  Delay:LongInt;       { Delai de demarrage en secondes }
  OnError:Byte;
  TimerKind:Byte;
  TimerDelay,TimerRange:LongInt;
  Throughput:Real;     { Echantillons/minute pour le groupe, 0 = illimite }
  FirstStep,LastStep:Integer;
  Disabled:Boolean;
  Headers:PItem;
  Asserts:PItem;
   { Execution }
  Activated:Boolean;
  ActivateAt:Real;
  NextPace:Real;
  Started,Finished:LongInt;
 End;

 PCsv=^TCsv;
 TCsv=Record
  FileName:String;
  Names:String;
  Delim:Char;
  Recycle,StopThread:Boolean;
  Disabled:Boolean;
  Group:Integer;       { 0 = tous les groupes }
  F:Text;
  IsOpen,AtEnd:Boolean;
  Next:PCsv;
 End;

 TSample=Record
  TS,Elapsed,Latency,Connect,Bytes,Sent:LongInt;
  Code:Word;
  Lbl:Word;
  Thread:Word;
  Active:Word;
  Ok:Boolean;
 End;
 PSampleBlock=^TSampleBlock;
 TSampleBlock=Array[0..BlockSize-1] of TSample;

 TLabelStat=Record
  Name:String[80];
  IsTx:Boolean;
  Count,Errors:LongInt;
  SumElapsed,SumSq,SumBytes,SumSent,SumLatency,SumConnect:Real;
  MinE,MaxE:LongInt;
  FirstTS,LastEnd:LongInt;
 End;

 TErrStat=Record
  Lbl:Integer;
  Code:String[60];
  Msg:String[100];
  Count:LongInt;
 End;

 THist=Array[0..HistSize-1] of LongInt;
 PHist=^THist;

 TVUState=(vsWaitStart,vsReady,vsTimer,vsConnect,vsProxy,vsTls,vsSend,
           vsRecv,vsWorker,vsDone);

 PVU=^TVU;
 TVU=Record
  Num:LongInt;
  GNum:LongInt;
  Group:Integer;
  State:TVUState;
  StepIdx:Integer;
  Iter:LongInt;
  WakeAt:Real;
  StopAt:Real;
  TimerDone:Boolean;
  Vars:Array[1..MaxVars] of PStr;
  Cookies:PStr;
   { Transaction en cours }
  TxActive:Boolean;
  TxIdx:Integer;
  TxStart:Real;
  TxOk:Boolean;
  TxBytes,TxSent:LongInt;
  TxMsg:String[100];
   { Connexion }
  Sock:TSock;
  Connected:Boolean;
  ConnHost:String[100];
  ConnPort:Word;
  ConnTls:Boolean;
  Ssl:Pointer;
  Reused,Retried:Boolean;
  PollEv:Byte;
  ProxyPhase:Byte;
   { Requete en cours }
  Url:String;
  Host:String[100];
  Port:Word;
  Path:String;
  Tls:Boolean;
  Method:String[12];
  ReqBuf:PByteArr;
  ReqCap,ReqLen,ReqPos:LongInt;
  HdrBuf:PByteArr;
  HdrLen:LongInt;
  HdrDone:Boolean;
  BodyBuf:PByteArr;
  BodyLen:LongInt;
  Status:Word;
  StatusMsg:String[60];
  ContentLen:LongInt;
  Chunked:Boolean;
  BodyMode:Byte;
  Remain:LongInt;
  ChunkState:Byte;
  ChunkLine:String[20];
  ConnClose:Boolean;
  RecvBytes,SentBytes:LongInt;
  Location:String;
  Redirects:Integer;
  T0,TConn,TFirst,Deadline:Real;
  ConnMs:Real;
  LabelName:String[80];
  LabelIdx:Integer;
  ErrCode:String[60];
  ErrMsg:String[100];
  ReqHdrStart,ReqBodyStart:LongInt;
  FormBody:String;
  SendBody:Boolean;
  Http10,KeepAliveHdr:Boolean;
  TConnStart:Real;
  ProxyReq:String;
  ProxyPos:Integer;
  IsTcp:Boolean;
  UseWorker:Boolean;
  WinAccum,WinLat:Real;
  TxCount,TxFail:LongInt;
  TxLabel:Integer;
  StopNow:Boolean;
  WasStarted:Boolean;
  RelWake,RelStop:Real;
  WReq:Pointer;      { Requete WinInet en cours (Windows, HTTPS) }
  LoopCnt:Array[0..7] of LongInt;  { Compteurs des controleurs de boucle }
  LastOk,Back:Boolean;
 End;



Var
  { Plan de test }
 PlanName:String;
 PlanComment:String;
 PlanFile:String;
 Steps:Array[1..MaxSteps] of PStep;
 StepCount:Integer;
 Groups:Array[1..MaxGroups] of PGroup;
 GroupCount:Integer;
 CsvList:PCsv;
 GlobalHeaders:PItem;
 Listeners:PItem;     { Recepteurs : rapports, arbre de resultats, ecriture }
 LastItem:PItem;      { Dernier element cree par AddItem }
 ProxyHost:String;
 ProxyPort:Word;
 UseCookies,UseKeepAlive,SerialGroups:Boolean;
 DefTimeout,DefConnTimeout:LongInt;
 UserAgent:String[100];
 BaseUrl:String;
 ApdexT,ApdexF:LongInt;
 VarCount:Integer;
 VarNames:Array[1..MaxVars] of String[32];
 VarDefs:Array[1..MaxVars] of PStr;
 VarUser:Array[1..MaxVars] of Boolean;  { Variable definie dans le plan }
 PlanLoaded:Boolean;
 IgnoreTimers:Boolean;  { Execution sans pauses (minuteries ignorees) }
 ForceBody:Boolean;     { Conserver le corps des reponses (arbre de resultats) }
  { Surcharges de la ligne de commande }
 OvThreads,OvLoops,OvRampUp,OvDuration:LongInt;
  { Execution }
 VUs:Array[1..MaxVU] of PVU;
 VUCount:LongInt;
 ActiveVU,StartedVU,FinishedVU:LongInt;
 StopSignal:LongInt;
 StopRequested,AbortTest:Boolean;
 GlobalCounter:LongInt;
 TestStartMs,TestEndMs:Real;
 EpochSec,EpochMs:LongInt;
 StartDateStr,EndDateStr:String[20];
 TimerBase:Real;
  { Resultats }
 Labels:Array[1..MaxLabels] of TLabelStat;
 LabelCount:Integer;
 Total:TLabelStat;
 Errs:Array[1..MaxErrTypes] of TErrStat;
 ErrCount:Integer;
 ErrOther:LongInt;
 Blocks:Array[0..MaxBlocks-1] of PSampleBlock;
 SampleCount:LongInt;
 SamplesLost:LongInt;
 Hist:PHist;
 HaveResults:Boolean;
 ResultSource:String;
 MaxThreadsSeen:LongInt;
  { Resume periodique (summariser) }
 IntCount,IntErr:LongInt;
 IntSum:Real;
 IntMin,IntMax:LongInt;
 LastSummary:Real;
 SummaryInterval:LongInt;
  { Sorties }
 JtlName,LogName,HtmlName,CsvName:String;
 JtlFile,LogFile:Text;
 JtlOpen,LogOpen:Boolean;
 Verbose,Quiet,NoChart,ShowGraph,OpenReport:Boolean;
 MaxErrPct,MaxAvgMs:Real;
 RecvTmp:PByteArr;
 GuiCapture:Boolean;   { Conserver le detail des echantillons (arbre de resultats) }
 GuiActive:Boolean;    { L'interface graphique est en cours d'execution }
  { Graphiques }
 GrBackend:Byte;
 GrCW,GrCH:LongInt;
 ChTitle:String[80];
 ChYUnit:String[20];
 ChNS,ChN:Integer;
 ChData:Array[1..MaxSeries,0..MaxPts] of Real;
 ChXv:Array[0..MaxPts] of Real;
 ChSName:Array[1..MaxSeries] of String[40];
 ChColor:Array[1..MaxSeries] of Byte;
 ChBars:Boolean;
 ChXKind:Byte;
 ChBucket:LongInt;
 TextCanvas:Array[0..23] of String[80];
 SvgOut:^Text;
  NetReady:Boolean;
  DnsName:Array[1..MaxDnsCache] of String[100];
  DnsAddr:Array[1..MaxDnsCache] of LongWord;
  DnsCount:Integer;

{ ====================================================================
  Utilitaires de chaines de caracteres
  ==================================================================== }

Function UpStr(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 UpStr:=S;
End;

Function LoStr(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do If S[I] in['A'..'Z']Then S[I]:=Chr(Ord(S[I])+32);
 LoStr:=S;
End;

Function Trim(S:String):String;
Begin
 While(Length(S)>0)and(S[1]in[' ',#9,#13,#10])do Delete(S,1,1);
 While(Length(S)>0)and(S[Length(S)]in[' ',#9,#13,#10])do Delete(S,Length(S),1);
 Trim:=S;
End;

Function IStr(L:LongInt):String;
Var
 S:String;
Begin
 Str(L,S);
 IStr:=S;
End;

Function RStr(R:Real;Decimals:Integer):String;
Var
 S:String;
Begin
 Str(R:0:Decimals,S);
 RStr:=S;
End;

Function PadL(S:String;N:Integer):String;
Begin
 While Length(S)<N do S:=' '+S;
 PadL:=S;
End;

Function Dashes(N:Integer):String;
Var
 S:String;
Begin
 If N>255 Then N:=255;
 If N<0 Then N:=0;
 FillChar(S[1],N,'-');
 S[0]:=Chr(N);
 Dashes:=S;
End;

Function PadR(S:String;N:Integer):String;
Begin
 While Length(S)<N do S:=S+' ';
 PadR:=S;
End;

Function Pad0(L:LongInt;N:Integer):String;
Var
 S:String;
Begin
 S:=IStr(L);
 While Length(S)<N do S:='0'+S;
 Pad0:=S;
End;

Function StrToLong(S:String;Def:LongInt):LongInt;
Var
 L:LongInt;
 Err:Integer;
Begin
 S:=Trim(S);
 Val(S,L,Err);
 If(Err<>0)or(S='')Then StrToLong:=Def
                   Else StrToLong:=L;
End;

Function StrToRealDef(S:String;Def:Real):Real;
Var
 R:Real;
 Err:Integer;
Begin
 S:=Trim(S);
 Val(S,R,Err);
 If(Err<>0)or(S='')Then StrToRealDef:=Def
                   Else StrToRealDef:=R;
End;

Function StrToBool(S:String;Def:Boolean):Boolean;
Begin
 S:=UpStr(Trim(S));
 If(S='YES')or(S='Y')or(S='TRUE')or(S='1')or(S='OUI')or(S='O')or(S='ON')Then StrToBool:=True Else
 If(S='NO')or(S='N')or(S='FALSE')or(S='0')or(S='NON')or(S='OFF')Then StrToBool:=False
  Else StrToBool:=Def;
End;

Function BoolStr(B:Boolean):String;
Begin
 If B Then BoolStr:='true'
      Else BoolStr:='false';
End;

Function StartsWith(Const S,Prefix:String):Boolean;
Begin
 StartsWith:=Copy(S,1,Length(Prefix))=Prefix;
End;

Function MinL(A,B:LongInt):LongInt;
Begin
 If A<B Then MinL:=A
        Else MinL:=B;
End;

Function MaxL(A,B:LongInt):LongInt;
Begin
 If A>B Then MaxL:=A
        Else MaxL:=B;
End;

Function MaxR(A,B:Real):Real;
Begin
 If A>B Then MaxR:=A
        Else MaxR:=B;
End;

Function HexVal(C:Char):Integer;
Begin
 Case C of
  '0'..'9':HexVal:=Ord(C)-48;
  'a'..'f':HexVal:=Ord(C)-87;
  'A'..'F':HexVal:=Ord(C)-55;
  Else HexVal:=-1;
 End;
End;

Function HexStr(L:LongInt;Digits:Integer):String;
Const
 HexDigits:String[16]='0123456789abcdef';
Var
 S:String;
 I:Integer;
Begin
 S:='';
 For I:=1 to Digits do Begin
  S:=HexDigits[(L and 15)+1]+S;
  L:=L shr 4;
 End;
 HexStr:=S;
End;

 { Remplace toutes les occurrences de Old par New dans S }
Function ReplaceStr(S:String;Const Old,New:String):String;
Var
 P:Integer;
 R:String;
Begin
 R:='';
 If Old=''Then Begin
  ReplaceStr:=S;
  Exit;
 End;
 P:=Pos(Old,S);
 While P>0 do Begin
  R:=R+Copy(S,1,P-1)+New;
  Delete(S,1,P+Length(Old)-1);
  P:=Pos(Old,S);
 End;
 ReplaceStr:=R+S;
End;

 { Traitement des sequences d'echappement \n \r \t \\ \xHH }
Function Unescape(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:='';
 I:=1;
 While I<=Length(S)do Begin
  If(S[I]='\')and(I<Length(S))Then Begin
   Inc(I);
   Case S[I]of
    'n':R:=R+#10;
    'r':R:=R+#13;
    't':R:=R+#9;
    '0':R:=R+#0;
    '\':R:=R+'\';
    'x','X':If(I+2<=Length(S))and(HexVal(S[I+1])>=0)and(HexVal(S[I+2])>=0)Then Begin
     R:=R+Chr(HexVal(S[I+1])*16+HexVal(S[I+2]));
     Inc(I,2);
    End
     Else
    R:=R+'\'+S[I];
    Else R:=R+'\'+S[I];
   End;
  End
   Else
  R:=R+S[I];
  Inc(I);
 End;
 Unescape:=R;
End;

Function UrlEncode(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:='';
 For I:=1 to Length(S)do Begin
  If S[I]in['A'..'Z','a'..'z','0'..'9','-','_','.','~']Then R:=R+S[I] Else
  If S[I]=' 'Then R:=R+'+'
             Else R:=R+'%'+UpStr(HexStr(Ord(S[I]),2));
 End;
 UrlEncode:=R;
End;

Function HtmlEsc(Const S:String):String;
Var
 I:Integer;
 R:String;
Begin
 R:='';
 For I:=1 to Length(S)do Case S[I]of
  '<':R:=R+'&lt;';
  '>':R:=R+'&gt;';
  '&':R:=R+'&amp;';
  '"':R:=R+'&quot;';
  #0..#8,#11,#12,#14..#31:R:=R+' ';
  Else R:=R+S[I];
 End;
 HtmlEsc:=R;
End;

Function HtmlAccents(S:String):String;
Begin
 S:=ReplaceStr(S,'reponse','r&#233;ponse');
 S:=ReplaceStr(S,'Unites','Unit&#233;s');
 S:=ReplaceStr(S,'unites','unit&#233;s');
 S:=ReplaceStr(S,'Debit','D&#233;bit');
 S:=ReplaceStr(S,'Recus','Re&#231;us');
 S:=ReplaceStr(S,'Envoyes','Envoy&#233;s');
 S:=ReplaceStr(S,'Succes','Succ&#232;s');
 S:=ReplaceStr(S,'reseau','r&#233;seau');
 S:=ReplaceStr(S,'(echantillons','(&#233;chantillons');
 HtmlAccents:=S;
End;

Function CsvQ(Const S:String):String;
Var
 I:Integer;
 R:String;
 NeedQ:Boolean;
Begin
 NeedQ:=False;
 For I:=1 to Length(S)do If S[I]in[',','"',#13,#10]Then NeedQ:=True;
 If Not NeedQ Then Begin
  CsvQ:=S;
  Exit;
 End;
 R:='"';
 For I:=1 to Length(S)do Begin
  If S[I]='"'Then R:=R+'""' Else
  If S[I]in[#13,#10]Then R:=R+' '
                    Else R:=R+S[I];
 End;
 CsvQ:=R+'"';
End;

 { Duree en millisecondes vers HH:MM:SS }
Function FmtDuration(Ms:Real):String;
Var
 T:LongInt;
Begin
 If Ms<0 Then Ms:=0;
 T:=Trunc(Ms/1000);
 FmtDuration:=Pad0(T div 3600,2)+':'+Pad0((T div 60)mod 60,2)+':'+Pad0(T mod 60,2);
End;

 { Valeur numerique compacte pour les axes des graphiques }
Function FmtAxis(V:Real):String;
Begin
 If V>=1000000.0 Then FmtAxis:=RStr(V/1000000.0,1)+'M' Else
 If V>=10000.0 Then FmtAxis:=RStr(V/1000.0,0)+'k' Else
 If V>=1000.0 Then FmtAxis:=RStr(V/1000.0,1)+'k' Else
 If(V<10)and(Frac(V)<>0)Then FmtAxis:=RStr(V,2) Else
 If Frac(V)<>0 Then FmtAxis:=RStr(V,1)
               Else FmtAxis:=RStr(V,0);
End;

{ ====================================================================
  Chaines allouees dynamiquement et listes d'elements
  ==================================================================== }

Function NewPStr(Const S:String):PStr;
Var
 P:PStr;
Begin
 GetMem(P,Length(S)+1);
 Move(S,P^,Length(S)+1);
 NewPStr:=P;
End;

Procedure FreePStr(Var P:PStr);
Begin
 If P<>NIL Then FreeMem(P,Length(P^)+1);
 P:=NIL;
End;

Procedure SetPStr(Var P:PStr;Const S:String);
Begin
 FreePStr(P);
 P:=NewPStr(S);
End;

Function PS(P:PStr):String;
Begin
 If P=NIL Then PS:=''
          Else PS:=P^;
End;

Function AddItem(Var List:PItem;Kind:Byte;Const A,B,C,D:String;N:LongInt):PItem;
Var
 P,Q:PItem;
Begin
 New(P);
 P^.Kind:=Kind;
 P^.A:=NewPStr(A);
 P^.B:=NewPStr(B);
 P^.C:=NewPStr(C);
 P^.D:=NewPStr(D);
 P^.N:=N;
 P^.Off:=False;
 P^.Next:=NIL;
 LastItem:=P;
 If List=NIL Then List:=P
  Else
 Begin
  Q:=List;
  While Q^.Next<>NIL do Q:=Q^.Next;
  Q^.Next:=P;
 End;
 AddItem:=P;
End;

Procedure FreeItems(Var List:PItem);
Var
 P:PItem;
Begin
 While List<>NIL do Begin
  P:=List;
  List:=List^.Next;
  FreePStr(P^.A);
  FreePStr(P^.B);
  FreePStr(P^.C);
  FreePStr(P^.D);
  Dispose(P);
 End;
End;

 { Separe "gauche|droite" selon un separateur }
Function SplitAt(Const S:String;Sep:Char;Var Left,Right:String):Boolean;
Var
 P:Integer;
Begin
 P:=Pos(Sep,S);
 If P=0 Then Begin
  Left:=S;
  Right:='';
  SplitAt:=False;
 End
  Else
 Begin
  Left:=Copy(S,1,P-1);
  Right:=Copy(S,P+1,255);
  SplitAt:=True;
 End;
End;

 { Retourne le N-ieme champ (1..) d'une chaine separee par Sep }
Function FieldOf(Const S:String;Sep:Char;N:Integer):String;
Var
 I,Cur:Integer;
 R:String;
Begin
 R:='';
 Cur:=1;
 For I:=1 to Length(S)do Begin
  If S[I]=Sep Then Begin
   If Cur=N Then Begin
    FieldOf:=R;
    Exit;
   End;
   Inc(Cur);
   R:='';
  End
   Else
  R:=R+S[I];
 End;
 If Cur=N Then FieldOf:=R
          Else FieldOf:='';
End;

Function FieldCount(Const S:String;Sep:Char):Integer;
Var
 I,N:Integer;
Begin
 N:=1;
 For I:=1 to Length(S)do If S[I]=Sep Then Inc(N);
 FieldCount:=N;
End;

 { Recherche d'un motif dans un tampon memoire }
Function MemPos(Buf:PByteArr;Len:LongInt;Const Pat:String):LongInt;
Var
 I,J:LongInt;
 Ok:Boolean;
Begin
 MemPos:=-1;
 If(Buf=NIL)or(Length(Pat)=0)Then Exit;
 For I:=0 to Len-Length(Pat)do Begin
  If Buf^[I]=Ord(Pat[1])Then Begin
   Ok:=True;
   For J:=2 to Length(Pat)do If Buf^[I+J-1]<>Ord(Pat[J])Then Begin
    Ok:=False;
    Break;
   End;
   If Ok Then Begin
    MemPos:=I;
    Exit;
   End;
  End;
 End;
End;

 { Recherche sans tenir compte de la casse (en-tetes) }
Function MemPosCI(Buf:PByteArr;Len:LongInt;Const Pat:String):LongInt;
Var
 I,J:LongInt;
 Ok:Boolean;
 P:String;
 C:Char;
Begin
 MemPosCI:=-1;
 If(Buf=NIL)or(Length(Pat)=0)Then Exit;
 P:=UpStr(Pat);
 For I:=0 to Len-Length(P)do Begin
  Ok:=True;
  For J:=1 to Length(P)do Begin
   C:=UpCase(Chr(Buf^[I+J-1]));
   If C<>P[J]Then Begin
    Ok:=False;
    Break;
   End;
  End;
  If Ok Then Begin
   MemPosCI:=I;
   Exit;
  End;
 End;
End;

Function MemStr(Buf:PByteArr;Start,Len:LongInt):String;
Var
 S:String;
 I:LongInt;
Begin
 If Len>255 Then Len:=255;
 If Len<0 Then Len:=0;
 S:='';
 For I:=0 to Len-1 do S:=S+Chr(Buf^[Start+I]);
 MemStr:=S;
End;

{ ====================================================================
  Mesure du temps : GetTickCount du noyau (millisecondes, pas de 10 ms
  a 100 Hz), affine entre deux impulsions de l'horloge par le compteur
  de cycles du processeur (RDTSC), etalonne sur l'horloge du systeme.
  ==================================================================== }

Function KTicks:LongInt;External 'DOSCALLS' Name 'GetTickCount';
Function DosSleep(Ms:LongInt):LongInt;External 'DOSCALLS';

Var
 TkLast:LongInt;          { Derniere valeur de GetTickCount vue }
 TkTsc:Real;              { Cycles au changement de cette valeur }
 TkFirst:LongInt;         { Premier changement observe (etalonnage) }
 TkFirstTsc:Real;
 TkRate:Real;             { Cycles par milliseconde (0 = inconnu) }
 TkOut:Real;              { Derniere valeur rendue (jamais en recul) }
 TkInit:Boolean;
 YieldAt:LongInt;         { Derniere cession du processeur par le moteur }

Function ReadTsc:Real;
Var
 Lo_,Hi_:LongInt;
 R:Real;
Begin
 Lo_:=0;
 Hi_:=0;
 asm
  db 0Fh,31h
  mov Lo_,eax
  mov Hi_,edx
 end;
 R:=Hi_*4294967296.0;
 If Lo_<0 Then R:=R+Lo_+4294967296.0
          Else R:=R+Lo_;
 ReadTsc:=R;
End;

Function RawMs:Real;
Var
 T:LongInt;
 C,F:Real;
Begin
 T:=KTicks;
 C:=ReadTsc;
 If Not TkInit Then Begin
  TkInit:=True;
  TkLast:=T;
  TkTsc:=C;
  TkFirst:=-1;
  TkRate:=0;
  TkOut:=T;
 End;
 If T<>TkLast Then Begin
  If TkFirst<0 Then Begin
   TkFirst:=T;
   TkFirstTsc:=C;
  End
   Else
  If(T-TkFirst>=200)and(C>TkFirstTsc)Then TkRate:=(C-TkFirstTsc)/(T-TkFirst);
  TkLast:=T;
  TkTsc:=C;
 End;
 F:=0;
 If(TkRate>0)and(C>TkTsc)Then Begin
  F:=(C-TkTsc)/TkRate;
  If F>9.9 Then F:=9.9;
 End;
 F:=TkLast+F;
 If F<TkOut Then F:=TkOut;
 TkOut:=F;
 RawMs:=F;
End;

Function NowMs:Real;
Begin
 NowMs:=RawMs-TimerBase;
End;

 { Le moteur cede le processeur au moins toutes les 20 ms (les programmes
   de Presentation Manager ne sont pas preemptes) }
Procedure EngineYield;
Var
 T:LongInt;
Begin
 T:=KTicks;
 If(T-YieldAt>=20)or(T<YieldAt)Then Begin
  DosSleep(0);
  YieldAt:=KTicks;
 End;
End;

Function DaysFromCivil(Y,M,D:LongInt):LongInt;
Var
 Era,Yoe,Doy,Doe,Mp:LongInt;
Begin
 If M<=2 Then Dec(Y);
 Era:=Y div 400;
 Yoe:=Y-Era*400;
 If M>2 Then Mp:=M-3
        Else Mp:=M+9;
 Doy:=(153*Mp+2)div 5+D-1;
 Doe:=Yoe*365+Yoe div 4-Yoe div 100+Doy;
 DaysFromCivil:=Era*146097+Doe-719468;
End;

 { Heure courante depuis le 1er janvier 1970 (secondes + millisecondes) }
Procedure EpochNow(Var Sec,Ms:LongInt);
Var
 Y,Mo,D,DW,H,Mi,S,S100:Word;
Begin
 GetDate(Y,Mo,D,DW);
 GetTime(H,Mi,S,S100);
 Sec:=DaysFromCivil(Y,Mo,D)*86400+LongInt(H)*3600+LongInt(Mi)*60+S;
 Ms:=S100*10;
End;

 { Horodatage JMeter (millisecondes depuis 1970) d'un decalage relatif
   au debut du test }
Function EpochStr(Off:LongInt):String;
Var
 T,S:LongInt;
Begin
 T:=EpochMs+Off;
 S:=EpochSec+T div 1000;
 EpochStr:=IStr(S)+Pad0(T mod 1000,3);
End;

Function DateTimeStr:String;
Var
 Y,Mo,D,DW,H,Mi,S,S100:Word;
Begin
 GetDate(Y,Mo,D,DW);
 GetTime(H,Mi,S,S100);
 DateTimeStr:=IStr(Y)+'-'+Pad0(Mo,2)+'-'+Pad0(D,2)+' '+
              Pad0(H,2)+':'+Pad0(Mi,2)+':'+Pad0(S,2);
End;

Function TimeStr:String;
Var
 H,Mi,S,S100:Word;
Begin
 GetTime(H,Mi,S,S100);
 TimeStr:=Pad0(H,2)+':'+Pad0(Mi,2)+':'+Pad0(S,2);
End;

 { L'arret du test vient de l'interface (menu Executer -> Arreter) }
Procedure PollKeyboard;
Begin
End;

Procedure SleepMs(Ms:LongInt);
Var
 T0,R:LongInt;
Begin
 If Ms<=0 Then Begin
  EngineYield;
  Exit;
 End;
 T0:=KTicks;
 Repeat
  R:=Ms-(KTicks-T0);
  If R<=0 Then Break;
  If R>20 Then R:=20;
  DosSleep(R);
  YieldAt:=KTicks;
 Until StopSignal>0;
End;

{ ====================================================================
  Interruption du test (menu Executer -> Arreter de l'interface)
  ==================================================================== }

Procedure InstallStopHandler;
Begin
End;

Procedure RemoveStopHandler;
Begin
End;

(* ====================================================================
  Variables (User Defined Variables) et fonctions ${...}
  ==================================================================== *)

Function VarFind(Const N:String):Integer;
Var
 I:Integer;
 U:String;
Begin
 VarFind:=0;
 U:=UpStr(N);
 For I:=1 to VarCount do If UpStr(VarNames[I])=U Then Begin
  VarFind:=I;
  Exit;
 End;
End;

Function VarAdd(Const N:String):Integer;
Var
 I:Integer;
Begin
 I:=VarFind(N);
 If(I=0)and(VarCount<MaxVars)and(Trim(N)<>'')Then Begin
  Inc(VarCount);
  VarNames[VarCount]:=Trim(N);
  VarDefs[VarCount]:=NIL;
  VarUser[VarCount]:=False;
  I:=VarCount;
 End;
 VarAdd:=I;
End;

Procedure SetGlobalVar(Const N,Value:String);
Var
 I:Integer;
Begin
 I:=VarAdd(N);
 If I>0 Then Begin
  SetPStr(VarDefs[I],Value);
  VarUser[I]:=True;
 End;
End;

Function GetVar(V:PVU;Idx:Integer):String;
Begin
 GetVar:='';
 If(Idx<1)or(Idx>VarCount)Then Exit;
 If(V<>NIL)and(V^.Vars[Idx]<>NIL)Then GetVar:=V^.Vars[Idx]^
                                  Else GetVar:=PS(VarDefs[Idx]);
End;

Procedure SetVUVar(V:PVU;Const N,Value:String);
Var
 I:Integer;
Begin
 I:=VarAdd(N);
 If I=0 Then Exit;
 If V=NIL Then SetPStr(VarDefs[I],Value)
          Else SetPStr(V^.Vars[I],Value);
End;

Function RandomStr(N:Integer;Const Chars:String):String;
Var
 R:String;
 I:Integer;
Begin
 R:='';
 If N>255 Then N:=255;
 For I:=1 to N do Begin
  If Chars=''Then R:=R+Chr(Ord('a')+Random(26))
             Else R:=R+Chars[Random(Length(Chars))+1];
 End;
 RandomStr:=R;
End;

Function UUIDStr:String;
Var
 R:String;
 I:Integer;
Begin
 R:='';
 For I:=1 to 16 do Begin
  If I=7 Then R:=R+HexStr($40+Random(16),2) Else
  If I=9 Then R:=R+HexStr($80+Random(64),2)
         Else R:=R+HexStr(Random(256),2);
  If I in[4,6,8,10]Then R:=R+'-';
 End;
 UUIDStr:=R;
End;

Function Subst(V:PVU;Const S:String):String;Forward;

 { Separe les arguments d'une fonction (virgules hors parentheses) }
Function FuncArg(Const Args:String;N:Integer):String;
Var
 I,Depth,Cur:Integer;
 R:String;
Begin
 R:='';
 Cur:=1;
 Depth:=0;
 For I:=1 to Length(Args)do Begin
  If Args[I]in['(','{']Then Inc(Depth);
  If Args[I]in[')','}']Then Dec(Depth);
  If(Args[I]=',')and(Depth=0)Then Begin
   If Cur=N Then Begin
    FuncArg:=R;
    Exit;
   End;
   Inc(Cur);
   R:='';
  End
   Else
  R:=R+Args[I];
 End;
 If Cur=N Then FuncArg:=R
          Else FuncArg:='';
End;

Function EvalVarExpr(V:PVU;Const Expr:String;Var Found:Boolean):String;
Var
 FName,Args,A1,A2,A3:String;
 P,Idx:Integer;
 L1,L2,Sec,Ms:LongInt;
Begin
 EvalVarExpr:='';
 Found:=True;
 If Copy(Expr,1,2)='__'Then Begin
  P:=Pos('(',Expr);
  If P>0 Then Begin
   FName:=UpStr(Copy(Expr,3,P-3));
   Args:=Copy(Expr,P+1,255);
   If(Args<>'')and(Args[Length(Args)]=')')Then Delete(Args,Length(Args),1);
  End
   Else
  Begin
   FName:=UpStr(Copy(Expr,3,255));
   Args:='';
  End;
  A1:=Subst(V,FuncArg(Args,1));
  A2:=Subst(V,FuncArg(Args,2));
  A3:=FuncArg(Args,3);
  If FName='THREADNUM'Then Begin
   If V<>NIL Then EvalVarExpr:=IStr(V^.GNum)
             Else EvalVarExpr:='1';
  End
   Else
  If FName='ITERATION'Then Begin
   If V<>NIL Then EvalVarExpr:=IStr(V^.Iter)
             Else EvalVarExpr:='1';
  End
   Else
  If(FName='GROUPNAME')or(FName='THREADGROUPNAME')Then Begin
   If(V<>NIL)and(V^.Group>0)Then EvalVarExpr:=Groups[V^.Group]^.Name;
  End
   Else
  If FName='TIME'Then Begin
   EpochNow(Sec,Ms);
   EvalVarExpr:=IStr(Sec)+Pad0(Ms,3);
  End
   Else
  If FName='RANDOM'Then Begin
   L1:=StrToLong(A1,0);
   L2:=StrToLong(A2,L1+100);
   If L2<L1 Then L2:=L1;
   A1:=IStr(L1+Trunc(Random*(L2-L1+1.0)));
   If Trim(A3)<>''Then SetVUVar(V,Trim(A3),A1);
   EvalVarExpr:=A1;
  End
   Else
  If FName='RANDOMSTRING'Then Begin
   A1:=RandomStr(StrToLong(A1,8),A2);
   If Trim(A3)<>''Then SetVUVar(V,Trim(A3),A1);
   EvalVarExpr:=A1;
  End
   Else
  If FName='COUNTER'Then Begin
   Inc(GlobalCounter);
   EvalVarExpr:=IStr(GlobalCounter);
  End
   Else
  If FName='UUID'Then EvalVarExpr:=UUIDStr Else
  If FName='ENV'Then Begin
   A3:=GetEnv(A1);
   If A3=''Then A3:=A2;
   EvalVarExpr:=A3;
  End
   Else
  If(FName='P')or(FName='PROPERTY')Then Begin
   Idx:=VarFind(A1);
   If(Idx>0)and(GetVar(V,Idx)<>'')Then EvalVarExpr:=GetVar(V,Idx)
                                  Else EvalVarExpr:=A2;
  End
   Else
  If FName='URLENCODE'Then EvalVarExpr:=UrlEncode(A1) Else
  If FName='INTSUM'Then EvalVarExpr:=IStr(StrToLong(A1,0)+StrToLong(A2,0))
   Else
  Found:=False;
 End
  Else
 Begin
  Idx:=VarFind(Expr);
  If Idx>0 Then EvalVarExpr:=GetVar(V,Idx)
           Else Found:=False;
 End;
End;

Function Subst(V:PVU;Const S:String):String;
Var
 R,Name,Value:String;
 I,J,Depth:Integer;
 Found:Boolean;
Begin
 If Pos('${',S)=0 Then Begin
  Subst:=S;
  Exit;
 End;
 R:='';
 I:=1;
 While I<=Length(S)do Begin
  If(S[I]='$')and(I<Length(S))and(S[I+1]='{')Then Begin
   J:=I+2;
   Depth:=0;
   While(J<=Length(S))and Not((S[J]='}')and(Depth=0))do Begin
    If S[J]in['(','{']Then Inc(Depth);
    If S[J]in[')']Then Dec(Depth);
    If(S[J]='}')and(Depth>0)Then Dec(Depth);
    Inc(J);
   End;
   If J>Length(S)Then Begin
    R:=R+Copy(S,I,255);
    I:=Length(S)+1;
   End
    Else
   Begin
    Name:=Copy(S,I+2,J-I-2);
    Value:=EvalVarExpr(V,Name,Found);
    If Found Then R:=R+Value
             Else R:=R+'${'+Name+'}';
    I:=J+1;
   End;
  End
   Else
  Begin
   R:=R+S[I];
   Inc(I);
  End;
 End;
 Subst:=R;
End;

 { Evaluation d'une condition simple : a==b, a!=b, a<>b, a<b, a>b ou
   valeur non vide differente de false/0 }
Function EvalCond(V:PVU;Const C:String):Boolean;
Var
 S,L,R:String;
 P:Integer;
 Op:String[2];
 NL,NR:Real;
 Err1,Err2:Integer;
Begin
 S:=Trim(Subst(V,C));
 Op:='';
 P:=Pos('==',S);
 If P>0 Then Op:='==' Else Begin
  P:=Pos('!=',S);
  If P>0 Then Op:='!=' Else Begin
   P:=Pos('<>',S);
   If P>0 Then Op:='!=' Else Begin
    P:=Pos('>=',S);
    If P>0 Then Op:='>=' Else Begin
     P:=Pos('<=',S);
     If P>0 Then Op:='<=' Else Begin
      P:=Pos('>',S);
      If P>0 Then Op:='>' Else Begin
       P:=Pos('<',S);
       If P>0 Then Op:='<';
      End;
     End;
    End;
   End;
  End;
 End;
 If Op=''Then Begin
  S:=LoStr(S);
  EvalCond:=(S<>'')and(S<>'false')and(S<>'0')and(S<>'non')and(S<>'no');
  Exit;
 End;
 L:=Trim(Copy(S,1,P-1));
 If(Op='==')or(Op='!=')or(Op='>=')or(Op='<=')Then R:=Trim(Copy(S,P+2,255))
                                             Else R:=Trim(Copy(S,P+1,255));
 If(Length(L)>=2)and(L[1]in['"',''''])Then L:=Copy(L,2,Length(L)-2);
 If(Length(R)>=2)and(R[1]in['"',''''])Then R:=Copy(R,2,Length(R)-2);
 Val(L,NL,Err1);
 Val(R,NR,Err2);
 If(Err1=0)and(Err2=0)Then Begin
  If Op='=='Then EvalCond:=NL=NR Else
  If Op='!='Then EvalCond:=NL<>NR Else
  If Op='>='Then EvalCond:=NL>=NR Else
  If Op='<='Then EvalCond:=NL<=NR Else
  If Op='>'Then EvalCond:=NL>NR
           Else EvalCond:=NL<NR;
 End
  Else
 Begin
  If Op='=='Then EvalCond:=L=R Else
  If Op='!='Then EvalCond:=L<>R Else
  If Op='>='Then EvalCond:=L>=R Else
  If Op='<='Then EvalCond:=L<=R Else
  If Op='>'Then EvalCond:=L>R
           Else EvalCond:=L<R;
 End;
End;

{ ====================================================================
  Resultats : etiquettes, statistiques, echantillons, erreurs
  ==================================================================== }

Procedure InitStat(Var L:TLabelStat;Const N:String);
Begin
 L.Name:=N;
 L.IsTx:=False;
 L.Count:=0;
 L.Errors:=0;
 L.SumElapsed:=0;
 L.SumSq:=0;
 L.SumBytes:=0;
 L.SumSent:=0;
 L.SumLatency:=0;
 L.SumConnect:=0;
 L.MinE:=MaxLongInt;
 L.MaxE:=0;
 L.FirstTS:=MaxLongInt;
 L.LastEnd:=0;
End;

Function LabelFind(Const N:String):Integer;
Var
 I:Integer;
Begin
 LabelFind:=0;
 For I:=1 to LabelCount do If Labels[I].Name=N Then Begin
  LabelFind:=I;
  Exit;
 End;
End;

Function LabelGet(Const N:String;IsTx:Boolean):Integer;
Var
 I:Integer;
Begin
 I:=LabelFind(N);
 If I=0 Then Begin
  If LabelCount>=MaxLabels-1 Then Begin
   I:=LabelFind('(autres echantillons)');
   If I=0 Then Begin
    Inc(LabelCount);
    InitStat(Labels[LabelCount],'(autres echantillons)');
    I:=LabelCount;
   End;
  End
   Else
  Begin
   Inc(LabelCount);
   InitStat(Labels[LabelCount],N);
   Labels[LabelCount].IsTx:=IsTx;
   I:=LabelCount;
  End;
 End;
 LabelGet:=I;
End;

Procedure UpdateStat(Var L:TLabelStat;TS,Elapsed,Latency,Connect,Bytes,Sent:LongInt;Ok:Boolean);
Begin
 Inc(L.Count);
 If Not Ok Then Inc(L.Errors);
 L.SumElapsed:=L.SumElapsed+Elapsed;
 L.SumSq:=L.SumSq+1.0*Elapsed*Elapsed;
 L.SumBytes:=L.SumBytes+Bytes;
 L.SumSent:=L.SumSent+Sent;
 L.SumLatency:=L.SumLatency+Latency;
 L.SumConnect:=L.SumConnect+Connect;
 If Elapsed<L.MinE Then L.MinE:=Elapsed;
 If Elapsed>L.MaxE Then L.MaxE:=Elapsed;
 If TS<L.FirstTS Then L.FirstTS:=TS;
 If TS+Elapsed>L.LastEnd Then L.LastEnd:=TS+Elapsed;
End;

Procedure AddError(Lbl:Integer;Const Code,Msg:String);
Var
 I:Integer;
Begin
 For I:=1 to ErrCount do If(Errs[I].Lbl=Lbl)and(Errs[I].Code=Code)and(Errs[I].Msg=Msg)Then Begin
  Inc(Errs[I].Count);
  Exit;
 End;
 If ErrCount<MaxErrTypes Then Begin
  Inc(ErrCount);
  Errs[ErrCount].Lbl:=Lbl;
  Errs[ErrCount].Code:=Code;
  Errs[ErrCount].Msg:=Msg;
  Errs[ErrCount].Count:=1;
 End
  Else
 Inc(ErrOther);
End;

Procedure StoreSample(Var S:TSample);
Var
 B:LongInt;
Begin
 B:=SampleCount div BlockSize;
 If B>=MaxBlocks Then Begin
  Inc(SamplesLost);
  Exit;
 End;
 If Blocks[B]=NIL Then Begin
   If MaxAvail<SizeOf(TSampleBlock)+32768 Then Begin
    Inc(SamplesLost);
    Exit;
   End;
  New(Blocks[B]);
 End;
 Blocks[B]^[SampleCount mod BlockSize]:=S;
 Inc(SampleCount);
End;

Procedure GetSample(I:LongInt;Var S:TSample);
Begin
 S:=Blocks[I div BlockSize]^[I mod BlockSize];
End;

Procedure ClearResults;
Var
 I:LongInt;
Begin
 For I:=0 to MaxBlocks-1 do If Blocks[I]<>NIL Then Begin
  Dispose(Blocks[I]);
  Blocks[I]:=NIL;
 End;
 SampleCount:=0;
 SamplesLost:=0;
 LabelCount:=0;
 ErrCount:=0;
 ErrOther:=0;
 InitStat(Total,'TOTAL');
 HaveResults:=False;
 MaxThreadsSeen:=0;
 IntCount:=0;
 IntErr:=0;
 IntSum:=0;
 IntMin:=MaxLongInt;
 IntMax:=0;
 TestStartMs:=0;
 TestEndMs:=0;
 ResultSource:='';
End;

Function ThreadName(V:PVU):String;
Begin
 If(V=NIL)or(V^.Group<1)Then ThreadName:='Thread 1-1'
  Else ThreadName:=Groups[V^.Group]^.Name+' '+IStr(V^.Group)+'-'+IStr(V^.GNum);
End;

Procedure OpenOutputs;
Begin
 JtlOpen:=False;
 LogOpen:=False;
 If JtlName<>''Then Begin
  Assign(JtlFile,JtlName);
  {$I-}Rewrite(JtlFile);{$I+}
  If IOResult<>0 Then WriteLn(Cons,'Impossible de creer le fichier de resultats ',JtlName)
   Else
  Begin
   JtlOpen:=True;
   WriteLn(JtlFile,'timeStamp,elapsed,label,responseCode,responseMessage,threadName,',
           'dataType,success,failureMessage,bytes,sentBytes,grpThreads,allThreads,',
           'URL,Latency,IdleTime,Connect');
  End;
 End;
 If LogName<>''Then Begin
  Assign(LogFile,LogName);
  {$I-}Rewrite(LogFile);{$I+}
  If IOResult<>0 Then WriteLn(Cons,'Impossible de creer le fichier de journal des operations !')
   Else
  Begin
   LogOpen:=True;
   WriteLn(LogFile,'PMETER ',PMeterVersion,' - Journal des operations');
   WriteLn(LogFile,'Plan : ',PlanName);
   WriteLn(LogFile,'Debut : ',DateTimeStr);
   WriteLn(LogFile);
  End;
 End;
End;

Procedure CloseOutputs;
Begin
 If JtlOpen Then Close(JtlFile);
 If LogOpen Then Begin
  WriteLn(LogFile);
  WriteLn(LogFile,'Fin : ',DateTimeStr);
  Close(LogFile);
 End;
 JtlOpen:=False;
 LogOpen:=False;
End;

Procedure RecordSample(V:PVU;Lbl:Integer;TS,Elapsed,Latency,Connect,Bytes,Sent:LongInt;
                       Code:Word;Const CodeStr,Msg:String;Ok:Boolean;
                       Const FailMsg,Url:String);
Var
 S:TSample;
 GrpThreads:LongInt;
 ErrText:String;
Begin
 If(Lbl<1)or(Lbl>LabelCount)Then Exit;
 If Elapsed<0 Then Elapsed:=0;
 If TS<0 Then TS:=0;
 UpdateStat(Labels[Lbl],TS,Elapsed,Latency,Connect,Bytes,Sent,Ok);
 If Not Labels[Lbl].IsTx Then Begin
  UpdateStat(Total,TS,Elapsed,Latency,Connect,Bytes,Sent,Ok);
  Inc(IntCount);
  If Not Ok Then Inc(IntErr);
  IntSum:=IntSum+Elapsed;
  If Elapsed<IntMin Then IntMin:=Elapsed;
  If Elapsed>IntMax Then IntMax:=Elapsed;
 End;
 If ActiveVU>MaxThreadsSeen Then MaxThreadsSeen:=ActiveVU;
 S.TS:=TS;
 S.Elapsed:=Elapsed;
 S.Latency:=Latency;
 S.Connect:=Connect;
 S.Bytes:=Bytes;
 S.Sent:=Sent;
 S.Code:=Code;
 S.Lbl:=Lbl;
 If V<>NIL Then S.Thread:=V^.Num
           Else S.Thread:=0;
 S.Active:=ActiveVU;
 S.Ok:=Ok;
 StoreSample(S);
 ErrText:=FailMsg;
 If(ErrText='')and Not Ok Then ErrText:=Msg;
 If Not Ok Then AddError(Lbl,CodeStr,ErrText);
 If(V<>NIL)and(V^.Group>0)Then GrpThreads:=Groups[V^.Group]^.Started-Groups[V^.Group]^.Finished
                          Else GrpThreads:=ActiveVU;
 If JtlOpen Then Begin
  Write(JtlFile,EpochStr(TS),',',Elapsed,',',CsvQ(Labels[Lbl].Name),',',CsvQ(CodeStr),',',
        CsvQ(Msg),',',CsvQ(ThreadName(V)),',text,',BoolStr(Ok),',',CsvQ(FailMsg),',');
  WriteLn(JtlFile,Bytes,',',Sent,',',GrpThreads,',',ActiveVU,',',CsvQ(Url),',',
          Latency,',0,',Connect);
 End;
 If LogOpen Then Begin
  Write(LogFile,PadL(IStr(TS),9),' ms : ',Labels[Lbl].Name,' [',ThreadName(V),'] ',
        Elapsed,' ms, code ',CodeStr,', ',Bytes,' octets');
  If Ok Then WriteLn(LogFile,', succes')
        Else WriteLn(LogFile,', ECHEC : ',ErrText);
 End;
 If Verbose Then Begin
  Write(Cons,TimeStr,' ',PadR(Copy(ThreadName(V),1,20),20),' ',PadR(Copy(Labels[Lbl].Name,1,28),28),
        ' ',PadL(IStr(Elapsed),6),' ms ',PadL(CodeStr,4),' ',PadL(IStr(Bytes),8),' o');
  If Ok Then WriteLn(Cons,' OK')
        Else WriteLn(Cons,' ECHEC : ',Copy(ErrText,1,60));
 End;
End;

{ ====================================================================
  Resume periodique a la maniere du "summariser" de JMeter
  ==================================================================== }

Procedure SummaryLine(Const Prefix:String;Count:LongInt;DurMs,Sum:Real;Mn,Mx,Er:LongInt);
Var
 Rate,Avg,Pct:Real;
Begin
 If DurMs<1 Then DurMs:=1;
 Rate:=Count*1000.0/DurMs;
 If Count>0 Then Begin
  Avg:=Sum/Count;
  Pct:=Er*100.0/Count;
 End
  Else
 Begin
  Avg:=0;
  Pct:=0;
  Mn:=0;
 End;
 Write(Cons,Prefix,PadL(IStr(Count),8),' in ',FmtDuration(DurMs),' = ',PadL(RStr(Rate,1),7),
       '/s Avg: ',PadL(RStr(Avg,0),6),' Min: ',PadL(IStr(Mn),6),' Max: ',PadL(IStr(Mx),6),
       ' Err: ',PadL(IStr(Er),6),' (',RStr(Pct,2),'%)');
 If Prefix='summary + 'Then WriteLn(Cons,' Active: ',ActiveVU,' Started: ',StartedVU,
                                    ' Finished: ',FinishedVU)
                       Else WriteLn(Cons);
End;

Procedure SummaryTick(Force:Boolean);
Var
 N:Real;
Begin
 If Quiet Then Exit;
 N:=NowMs;
 If Not Force Then Begin
  If SummaryInterval<=0 Then Exit;
  If N-LastSummary<SummaryInterval*1000.0 Then Exit;
 End;
 If IntCount>0 Then SummaryLine('summary + ',IntCount,N-LastSummary,IntSum,IntMin,IntMax,IntErr);
 If Total.Count>0 Then
  SummaryLine('summary = ',Total.Count,N,Total.SumElapsed,Total.MinE,Total.MaxE,Total.Errors);
 IntCount:=0;
 IntErr:=0;
 IntSum:=0;
 IntMin:=MaxLongInt;
 IntMax:=0;
 LastSummary:=N;
End;

{ ====================================================================
  Histogramme des temps de reponse (centiles)
  Resolution : 1 ms jusqu'a 1 s, 10 ms jusqu'a 10 s, 100 ms jusqu'a
  100 s, 1 s jusqu'a 1000 s.
  ==================================================================== }

Function HistBucket(Ms:LongInt):Integer;
Begin
 If Ms<0 Then HistBucket:=0 Else
 If Ms<1000 Then HistBucket:=Ms Else
 If Ms<10000 Then HistBucket:=1000+(Ms-1000)div 10 Else
 If Ms<100000 Then HistBucket:=1900+(Ms-10000)div 100 Else
 If Ms<1000000 Then HistBucket:=2800+(Ms-100000)div 1000
               Else HistBucket:=HistSize-1;
End;

Function HistValue(B:Integer):LongInt;
Begin
 If B<1000 Then HistValue:=B Else
 If B<1900 Then HistValue:=1000+LongInt(B-1000)*10 Else
 If B<2800 Then HistValue:=10000+LongInt(B-1900)*100 Else
 If B<3600 Then HistValue:=100000+LongInt(B-2800)*1000
           Else HistValue:=1000000;
End;

 { Construit l'histogramme d'une etiquette (0 = tous les echantillons
   hors transactions). Retourne le nombre d'echantillons. }
Function HistBuild(Lbl:Integer):LongInt;
Var
 I,N:LongInt;
 S:TSample;
Begin
 If Hist=NIL Then New(Hist);
 FillChar(Hist^,SizeOf(THist),0);
 N:=0;
 For I:=0 to SampleCount-1 do Begin
  GetSample(I,S);
  If((Lbl=0)and Not Labels[S.Lbl].IsTx)or(S.Lbl=Lbl)Then Begin
   Inc(Hist^[HistBucket(S.Elapsed)]);
   Inc(N);
  End;
 End;
 HistBuild:=N;
End;

Function HistPct(N:LongInt;P:Real):LongInt;
Var
 Rank,Cum:LongInt;
 I:Integer;
Begin
 HistPct:=0;
 If N<=0 Then Exit;
 Rank:=Trunc(P/100.0*N+0.999999);
 If Rank<1 Then Rank:=1;
 If Rank>N Then Rank:=N;
 Cum:=0;
 For I:=0 to HistSize-1 do Begin
  Inc(Cum,Hist^[I]);
  If Cum>=Rank Then Begin
   HistPct:=HistValue(I);
   Exit;
  End;
 End;
End;

{ ====================================================================
  Plan de test : creation, destruction, valeurs par defaut
  ==================================================================== }

Procedure ResetPlanDefaults;
Begin
 PlanName:='Plan de test';
 PlanComment:='';
 PlanFile:='';
 UseCookies:=True;
 UseKeepAlive:=True;
 SerialGroups:=False;
 DefTimeout:=30000;
 DefConnTimeout:=10000;
 UserAgent:='PMETER/'+PMeterVersion;
 BaseUrl:='';
 ProxyHost:='';
 ProxyPort:=0;
 ApdexT:=500;
 ApdexF:=1500;
End;

Procedure ClearPlan;
Var
 I:Integer;
 C:PCsv;
Begin
 For I:=1 to StepCount do If Steps[I]<>NIL Then Begin
  FreePStr(Steps[I]^.Url);
  FreePStr(Steps[I]^.Params);
  FreePStr(Steps[I]^.Body);
  FreePStr(Steps[I]^.BodyFile);
  FreePStr(Steps[I]^.Expect);
  FreePStr(Steps[I]^.Cond);
  FreeItems(Steps[I]^.Headers);
  FreeItems(Steps[I]^.ParamList);
  FreeItems(Steps[I]^.Asserts);
  FreeItems(Steps[I]^.Extracts);
  If Steps[I]^.BodyData<>NIL Then FreeMem(Steps[I]^.BodyData,Steps[I]^.BodyLen+1);
  Dispose(Steps[I]);
  Steps[I]:=NIL;
 End;
 StepCount:=0;
 For I:=1 to GroupCount do If Groups[I]<>NIL Then Begin
  FreeItems(Groups[I]^.Headers);
  FreeItems(Groups[I]^.Asserts);
  Dispose(Groups[I]);
  Groups[I]:=NIL;
 End;
 GroupCount:=0;
 While CsvList<>NIL do Begin
  C:=CsvList;
  CsvList:=C^.Next;
  If C^.IsOpen Then Close(C^.F);
  Dispose(C);
 End;
 FreeItems(GlobalHeaders);
 FreeItems(Listeners);
 For I:=1 to VarCount do FreePStr(VarDefs[I]);
 VarCount:=0;
 PlanLoaded:=False;
 ResetPlanDefaults;
End;

Function NewGroup(Const Name:String):Integer;
Var
 G:PGroup;
Begin
 NewGroup:=0;
 If GroupCount>=MaxGroups Then Begin
  WriteLn(Cons,'Trop de groupes d''unites (maximum ',MaxGroups,')');
  Exit;
 End;
 New(G);
 FillChar(G^,SizeOf(TGroup),0);
 G^.Name:=Name;
 G^.Threads:=1;
 G^.RampUp:=0;
 G^.Loops:=1;
 G^.Duration:=0;
 G^.Delay:=0;
 G^.OnError:=oeContinue;
 G^.TimerKind:=tkNone;
 G^.Throughput:=0;
 G^.FirstStep:=StepCount+1;
 G^.LastStep:=StepCount;
 G^.Headers:=NIL;
 G^.Asserts:=NIL;
 Inc(GroupCount);
 Groups[GroupCount]:=G;
 NewGroup:=GroupCount;
End;

Function NewStep(Kind:TStepKind):PStep;
Var
 S:PStep;
Begin
 NewStep:=NIL;
 If GroupCount=0 Then If NewGroup('Groupe d''unites')=0 Then Exit;
 If StepCount>=MaxSteps Then Begin
  WriteLn(Cons,'Trop d''elements dans le plan (maximum ',MaxSteps,')');
  Exit;
 End;
 New(S);
 FillChar(S^,SizeOf(TStep),0);
 S^.Kind:=Kind;
 S^.Group:=GroupCount;
 S^.Method:='GET';
 S^.Follow:=True;
 S^.KeepAlive:=True;
 S^.ReadResp:=True;
 S^.ExitCode:=0;
 S^.LabelIdx:=-1;
 Case Kind of
  skHttp:S^.Name:='Requete HTTP';
  skTcp:S^.Name:='Requete TCP';
  skFile:S^.Name:='Fichier';
  skExec:S^.Name:='Execution';
  skPause:S^.Name:='Pause';
  skTxBegin:S^.Name:='Transaction';
  skTxEnd:S^.Name:='Fin de transaction';
  skDns:S^.Name:='Resolution DNS';
  skOnce:S^.Name:='Controleur Une seule fois';
  skIf:S^.Name:='Controleur Si';
  skLoop:Begin
   S^.Name:='Controleur de boucle';
   S^.Size:=1;
  End;
  skWhile:S^.Name:='Controleur Tant que';
  skSimple:S^.Name:='Controleur simple';
  skCtlEnd:S^.Name:='Fin de controleur';
 End;
 Inc(StepCount);
 Steps[StepCount]:=S;
 Groups[GroupCount]^.LastStep:=StepCount;
 NewStep:=S;
End;

Function StepKindName(K:TStepKind):String;
Begin
 Case K of
  skHttp:StepKindName:='HTTP';
  skTcp:StepKindName:='TCP';
  skFile:StepKindName:='FILE';
  skExec:StepKindName:='EXEC';
  skPause:StepKindName:='PAUSE';
  skTxBegin:StepKindName:='TRANSACTION';
  skTxEnd:StepKindName:='ENDTRANSACTION';
  skDns:StepKindName:='DNS';
  skOnce:StepKindName:='ONCE';
  skIf:StepKindName:='IF';
  skLoop:StepKindName:='LOOP';
  skWhile:StepKindName:='WHILE';
  skSimple:StepKindName:='SIMPLE';
  skCtlEnd:StepKindName:='END';
  Else StepKindName:='?';
 End;
End;

 { Debut d'un bloc (transaction ou controleur logique) }
Function IsBlockBegin(K:TStepKind):Boolean;
Begin
 IsBlockBegin:=K in[skTxBegin,skOnce,skIf,skLoop,skWhile,skSimple];
End;

Function IsBlockEnd(K:TStepKind):Boolean;
Begin
 IsBlockEnd:=K in[skTxEnd,skCtlEnd];
End;

 { Est-ce un echantillonneur (produit un resultat) ? }
Function IsSampler(K:TStepKind):Boolean;
Begin
 IsSampler:=K in[skHttp,skTcp,skFile,skExec,skDns,skPause];
End;

 { Nom de section PMT de fin de bloc selon le debut correspondant }
Function EndSectionName(K:TStepKind):String;
Begin
 Case K of
  skTxBegin:EndSectionName:='ENDTRANSACTION';
  skOnce:EndSectionName:='ENDONCE';
  skIf:EndSectionName:='ENDIF';
  skLoop:EndSectionName:='ENDLOOP';
  skWhile:EndSectionName:='ENDWHILE';
  Else EndSectionName:='ENDSIMPLE';
 End;
End;

Function ListenerTypeName(K:Byte):String;
Begin
 Case K of
  lkAggregate:ListenerTypeName:='AGGREGATE';
  lkTree:ListenerTypeName:='TREE';
  lkGraph:ListenerTypeName:='GRAPH';
  lkWriter:ListenerTypeName:='WRITER';
  lkHtml:ListenerTypeName:='HTML';
  Else ListenerTypeName:='SUMMARY';
 End;
End;

Function ParseListenerType(Const V:String):Byte;
Var
 A:String;
Begin
 A:=UpStr(V);
 If(A='AGGREGATE')or(A='AGREGE')Then ParseListenerType:=lkAggregate Else
 If(A='TREE')or(A='ARBRE')or(A='RESULTSTREE')Then ParseListenerType:=lkTree Else
 If(A='GRAPH')or(A='GRAPHIQUE')Then ParseListenerType:=lkGraph Else
 If(A='WRITER')or(A='FILE')or(A='JTL')Then ParseListenerType:=lkWriter Else
 If(A='HTML')or(A='DASHBOARD')Then ParseListenerType:=lkHtml
                               Else ParseListenerType:=lkSummary;
End;

Function ListenerKindDesc(K:Byte):String;
Begin
 Case K of
  lkAggregate:ListenerKindDesc:='Rapport agrege';
  lkTree:ListenerKindDesc:='Arbre de resultats';
  lkGraph:ListenerKindDesc:='Graphique de resultats';
  lkWriter:ListenerKindDesc:='Ecriture des resultats (JTL)';
  lkHtml:ListenerKindDesc:='Tableau de bord HTML';
  Else ListenerKindDesc:='Rapport de synthese';
 End;
End;

 { Fichier du premier recepteur actif d'un type donne }
Function ListenerFile(K:Byte):String;
Var
 P:PItem;
Begin
 ListenerFile:='';
 P:=Listeners;
 While P<>NIL do Begin
  If(P^.Kind=K)and Not P^.Off and(PS(P^.B)<>'')Then Begin
   ListenerFile:=PS(P^.B);
   Exit;
  End;
  P:=P^.Next;
 End;
End;

Function HasListener(K:Byte):Boolean;
Var
 P:PItem;
Begin
 HasListener:=False;
 P:=Listeners;
 While P<>NIL do Begin
  If(P^.Kind=K)and Not P^.Off Then HasListener:=True;
  P:=P^.Next;
 End;
End;

 { Associe les debuts et fins de blocs d'un groupe (TxMatch), calcule les
   elements a ignorer (desactives ou dans un controleur desactive) et le
   niveau d'imbrication des boucles. Retourne le nombre d'erreurs. }
Function MatchBlocks(G:Integer;Verbose_:Boolean):Integer;
Var
 I,Depth,Err,LoopD,OffD:Integer;
 Stack:Array[1..32] of Integer;
 S,B:PStep;
Begin
 FillChar(Stack,SizeOf(Stack),0);
 Err:=0;
 Depth:=0;
 LoopD:=0;
 OffD:=0;
 For I:=Groups[G]^.FirstStep to Groups[G]^.LastStep do Begin
  S:=Steps[I];
  S^.Skip:=S^.Disabled or(OffD>0)or Groups[G]^.Disabled;
  If IsBlockEnd(S^.Kind)Then Begin
   If Depth=0 Then Begin
    If Verbose_ Then WriteLn(Cons,'Erreur : fin de bloc sans debut dans "',Groups[G]^.Name,'".');
    Inc(Err);
    S^.TxMatch:=0;
   End
    Else
   Begin
    B:=Steps[Stack[Depth]];
    S^.TxMatch:=Stack[Depth];
    B^.TxMatch:=I;
    If B^.Kind=skTxBegin Then S^.Kind:=skTxEnd
                         Else S^.Kind:=skCtlEnd;
    S^.Name:=B^.Name;
    S^.Skip:=B^.Skip;
    If B^.Disabled and(OffD>0)Then Dec(OffD);
    If B^.Kind=skLoop Then Dec(LoopD);
    Dec(Depth);
   End;
  End
   Else
  If IsBlockBegin(S^.Kind)Then Begin
   S^.TxMatch:=0;
   If Depth<32 Then Begin
    Inc(Depth);
    Stack[Depth]:=I;
   End;
   If S^.Disabled Then Inc(OffD);
   If S^.Kind=skLoop Then Begin
    If LoopD<0 Then LoopD:=0;
    If LoopD>7 Then S^.Depth:=7
               Else S^.Depth:=LoopD;
    Inc(LoopD);
   End;
  End;
 End;
 If Depth>0 Then Begin
  If Verbose_ Then WriteLn(Cons,'Erreur : bloc (transaction ou controleur) non termine dans "',Groups[G]^.Name,'".');
  Inc(Err);
 End;
 MatchBlocks:=Err;
End;

 { Conversion d'une expression reguliere simple de la forme
   gauche(.+?)droite en bornes gauche/droite }
Procedure RegexToBoundary(Re:String;Var L,R:String);
Var
 I,P1,P2,Depth:Integer;

 Function UnRe(Const S:String):String;
 Var
  J:Integer;
  T:String;
 Begin
  T:='';
  J:=1;
  While J<=Length(S)do Begin
   If(S[J]='\')and(J<Length(S))Then Begin
    Inc(J);
    Case S[J]of
     'n':T:=T+#10;
     'r':T:=T+#13;
     't':T:=T+#9;
     's':T:=T+' ';
     Else T:=T+S[J];
    End;
   End
    Else
   If Not(S[J]in['^','$'])Then T:=T+S[J];
   Inc(J);
  End;
  UnRe:=T;
 End;

Begin
 P1:=0;
 P2:=0;
 I:=1;
 While I<=Length(Re)do Begin
  If Re[I]='\'Then Inc(I) Else
  If Re[I]='('Then Begin
   P1:=I;
   Break;
  End;
  Inc(I);
 End;
 If P1=0 Then Begin
  L:=UnRe(Re);
  R:='';
  Exit;
 End;
 Depth:=0;
 I:=P1;
 While I<=Length(Re)do Begin
  If Re[I]='\'Then Inc(I) Else
  If Re[I]='('Then Inc(Depth) Else
  If Re[I]=')'Then Begin
   Dec(Depth);
   If Depth=0 Then Begin
    P2:=I;
    Break;
   End;
  End;
  Inc(I);
 End;
 L:=UnRe(Copy(Re,1,P1-1));
 If P2>0 Then R:=UnRe(Copy(Re,P2+1,255))
         Else R:='';
End;

 { Cles communes a tous les echantillonneurs (assertions, extracteurs,
   controleurs). Retourne False si la cle n'est pas reconnue. }
Function ApplyCommonKey(S:PStep;Const Key,Value:String):Boolean;
Var
 A,B,C,D,E:String;
Begin
 ApplyCommonKey:=True;
 If(Key='NAME')or(Key='LABEL')or(Key='NOM')Then S^.Name:=Copy(Value,1,80) Else
 If Key='ONCE'Then S^.Once:=StrToBool(Value,False) Else
 If(Key='IF')or(Key='CONDITION')Then SetPStr(S^.Cond,Value) Else
 If(Key='THINK')or(Key='THINKTIME')Then S^.Think:=StrToLong(Value,0) Else
 If Key='TIMEOUT'Then S^.Timeout:=StrToLong(Value,0) Else
 If Key='TIMER'Then Begin
  A:=UpStr(Value);
  If(A='CONSTANT')or(A='CONSTANTE')Then S^.TimerKind:=tkConstant Else
  If(A='UNIFORM')or(A='UNIFORME')or(A='RANDOM')Then S^.TimerKind:=tkUniform Else
  If(A='GAUSSIAN')or(A='GAUSSIEN')Then S^.TimerKind:=tkGaussian
                                  Else S^.TimerKind:=tkNone;
 End
  Else
 If Key='TIMERDELAY'Then Begin
  S^.TimerDelay:=StrToLong(Value,0);
  If S^.TimerKind=tkNone Then S^.TimerKind:=tkConstant;
 End
  Else
 If Key='TIMERRANGE'Then S^.TimerRange:=StrToLong(Value,0) Else
 If(Key='ASSERT_CODE')or(Key='ASSERT_RESPONSECODE')Then AddItem(S^.Asserts,akCodeIs,Value,'','','',0) Else
 If Key='ASSERT_NOTCODE'Then AddItem(S^.Asserts,akCodeIsNot,Value,'','','',0) Else
 If(Key='ASSERT_CONTAINS')or(Key='ASSERT_TEXT')Then AddItem(S^.Asserts,akBodyContains,Value,'','','',0) Else
 If Key='ASSERT_NOTCONTAINS'Then AddItem(S^.Asserts,akBodyNotContains,Value,'','','',0) Else
 If Key='ASSERT_EQUALS'Then AddItem(S^.Asserts,akBodyEquals,Value,'','','',0) Else
 If Key='ASSERT_NOTEQUALS'Then AddItem(S^.Asserts,akBodyNotEquals,Value,'','','',0) Else
 If Key='ASSERT_HEADER'Then AddItem(S^.Asserts,akHeaderContains,Value,'','','',0) Else
 If Key='ASSERT_NOTHEADER'Then AddItem(S^.Asserts,akHeaderNotContains,Value,'','','',0) Else
 If(Key='ASSERT_DURATION')or(Key='ASSERT_MAXTIME')Then
  AddItem(S^.Asserts,akMaxDuration,'','','','',StrToLong(Value,0)) Else
 If(Key='ASSERT_SIZE')or(Key='ASSERT_MINSIZE')Then
  AddItem(S^.Asserts,akMinSize,'','','','',StrToLong(Value,0)) Else
 If Key='ASSERT_MAXSIZE'Then AddItem(S^.Asserts,akMaxSize,'','','','',StrToLong(Value,0)) Else
 If(Key='EXTRACT')or(Key='EXTRACT_BOUNDARY')Then Begin
  A:=FieldOf(Value,'|',1);
  B:=FieldOf(Value,'|',2);
  C:=FieldOf(Value,'|',3);
  D:=FieldOf(Value,'|',4);
  E:=FieldOf(Value,'|',5);
  AddItem(S^.Extracts,xkBoundary,A,B,C,E,StrToLong(D,1));
 End
  Else
 If Key='EXTRACT_REGEX'Then Begin
  A:=FieldOf(Value,'|',1);
  RegexToBoundary(FieldOf(Value,'|',2),B,C);
  D:=FieldOf(Value,'|',3);
  E:=FieldOf(Value,'|',4);
  AddItem(S^.Extracts,xkBoundary,A,B,C,E,StrToLong(D,1));
 End
  Else
 If Key='EXTRACT_JSON'Then Begin
  A:=FieldOf(Value,'|',1);
  B:=FieldOf(Value,'|',2);
  While(B<>'')and(B[1]in['$','.'])do Delete(B,1,1);
  While Pos('.',B)>0 do Delete(B,1,Pos('.',B));
  AddItem(S^.Extracts,xkJson,A,B,'',FieldOf(Value,'|',3),1);
 End
  Else
 If Key='EXTRACT_HEADER'Then
  AddItem(S^.Extracts,xkHeader,FieldOf(Value,'|',1),FieldOf(Value,'|',2),'',
          FieldOf(Value,'|',3),1)
  Else
 ApplyCommonKey:=False;
End;

Function ApplyStepKey(S:PStep;Const Key,Value:String):Boolean;
Var
 A,B:String;
Begin
 ApplyStepKey:=True;
 If ApplyCommonKey(S,Key,Value)Then Exit;
 Case S^.Kind of
  skHttp:Begin
   If Key='METHOD'Then S^.Method:=UpStr(Copy(Value,1,12)) Else
   If(Key='URL')or(Key='PATH')Then SetPStr(S^.Url,Value) Else
   If Key='HEADER'Then AddItem(S^.Headers,ikHeader,Value,'','','',0) Else
   If Key='BODY'Then SetPStr(S^.Body,Value) Else
   If Key='BODYFILE'Then SetPStr(S^.BodyFile,Value) Else
   If Key='PARAM'Then Begin
    SplitAt(Value,'=',A,B);
    AddItem(S^.ParamList,ikParam,A,B,'','',0);
   End
    Else
   If Key='CONNECTTIMEOUT'Then S^.ConnTimeout:=StrToLong(Value,0) Else
   If(Key='FOLLOW')or(Key='FOLLOWREDIRECTS')Then S^.Follow:=StrToBool(Value,True) Else
   If Key='KEEPALIVE'Then S^.KeepAlive:=StrToBool(Value,True)
    Else ApplyStepKey:=False;
  End;
  skTcp:Begin
   If(Key='HOST')or(Key='SERVER')Then SetPStr(S^.Url,Value) Else
   If Key='PORT'Then SetPStr(S^.Url,PS(S^.Url)+':'+Value) Else
   If(Key='SEND')or(Key='REQUEST')or(Key='DATA')Then SetPStr(S^.Params,Value) Else
   If Key='EXPECT'Then SetPStr(S^.Expect,Value) Else
   If Key='READ'Then S^.ReadResp:=StrToBool(Value,True) Else
   If Key='CONNECTTIMEOUT'Then S^.ConnTimeout:=StrToLong(Value,0)
    Else ApplyStepKey:=False;
  End;
  skFile:Begin
   If(Key='PATH')or(Key='FILE')or(Key='FICHIER')Then SetPStr(S^.Url,Value) Else
   If Key='MODE'Then SetPStr(S^.Expect,UpStr(Value)) Else
   If(Key='SIZE')or(Key='TAILLE')Then S^.Size:=StrToLong(Value,0)
    Else ApplyStepKey:=False;
  End;
  skExec:Begin
   If(Key='PROGRAM')or(Key='COMMAND')or(Key='PROGRAMME')Then SetPStr(S^.Url,Value) Else
   If(Key='PARAMS')or(Key='ARGS')or(Key='ARGUMENTS')Then SetPStr(S^.Params,Value) Else
   If(Key='EXITCODE')or(Key='RETURNCODE')Then Begin
    If UpStr(Value)='ANY'Then S^.ExitCode:=-1
                         Else S^.ExitCode:=StrToLong(Value,0);
   End
    Else ApplyStepKey:=False;
  End;
  skDns:Begin
   If(Key='HOST')or(Key='SERVER')Then SetPStr(S^.Url,Value)
                                 Else ApplyStepKey:=False;
  End;
  skPause:Begin
   If(Key='DURATION')or(Key='DELAY')or(Key='DUREE')Then S^.Size:=StrToLong(Value,0)
                                                   Else ApplyStepKey:=False;
  End;
  skLoop:Begin
   If(Key='COUNT')or(Key='LOOPS')or(Key='ITERATIONS')Then Begin
    If(UpStr(Value)='INFINITE')or(UpStr(Value)='FOREVER')Then S^.Size:=-1
                                                         Else S^.Size:=StrToLong(Value,1);
   End
    Else ApplyStepKey:=False;
  End;
  Else ApplyStepKey:=False;
 End;
End;

Function ParseTimerKind(Const V:String):Byte;
Var
 A:String;
Begin
 A:=UpStr(V);
 If(A='CONSTANT')or(A='CONSTANTE')Then ParseTimerKind:=tkConstant Else
 If(A='UNIFORM')or(A='UNIFORME')or(A='RANDOM')Then ParseTimerKind:=tkUniform Else
 If(A='GAUSSIAN')or(A='GAUSSIEN')Then ParseTimerKind:=tkGaussian
                                 Else ParseTimerKind:=tkNone;
End;

Function ApplyGroupKey(G:PGroup;Const Key,Value:String):Boolean;
Var
 A:String;
Begin
 ApplyGroupKey:=True;
 If(Key='NAME')or(Key='NOM')Then G^.Name:=Copy(Value,1,80) Else
 If(Key='THREADS')or(Key='USERS')or(Key='UNITES')Then G^.Threads:=StrToLong(Value,1) Else
 If(Key='RAMPUP')or(Key='RAMP')Then G^.RampUp:=StrToLong(Value,0) Else
 If(Key='LOOPS')or(Key='COUNT')or(Key='ITERATIONS')Then Begin
  If(UpStr(Value)='INFINITE')or(UpStr(Value)='FOREVER')Then G^.Loops:=-1
                                                       Else G^.Loops:=StrToLong(Value,1);
 End
  Else
 If(Key='DURATION')or(Key='DUREE')Then G^.Duration:=StrToLong(Value,0) Else
 If(Key='DELAY')or(Key='DELAI')Then G^.Delay:=StrToLong(Value,0) Else
 If Key='ONERROR'Then Begin
  A:=UpStr(Value);
  If(A='STOPTHREAD')or(A='STOP_THREAD')Then G^.OnError:=oeStopThread Else
  If(A='STOPTEST')or(A='STOP_TEST')or(A='STOPTESTNOW')Then G^.OnError:=oeStopTest Else
  If(A='NEXTLOOP')or(A='STARTNEXTLOOP')Then G^.OnError:=oeNextLoop
                                       Else G^.OnError:=oeContinue;
 End
  Else
 If Key='TIMER'Then G^.TimerKind:=ParseTimerKind(Value) Else
 If(Key='TIMERDELAY')or(Key='THINKTIME')Then Begin
  G^.TimerDelay:=StrToLong(Value,0);
  If G^.TimerKind=tkNone Then G^.TimerKind:=tkConstant;
 End
  Else
 If Key='TIMERRANGE'Then G^.TimerRange:=StrToLong(Value,0) Else
 If Key='THROUGHPUT'Then G^.Throughput:=StrToRealDef(Value,0) Else
 If Key='HEADER'Then AddItem(G^.Headers,ikHeader,Value,'','','',0) Else
 If(Key='ASSERT_CODE')or(Key='ASSERT_RESPONSECODE')Then AddItem(G^.Asserts,akCodeIs,Value,'','','',0) Else
 If Key='ASSERT_NOTCODE'Then AddItem(G^.Asserts,akCodeIsNot,Value,'','','',0) Else
 If(Key='ASSERT_CONTAINS')or(Key='ASSERT_TEXT')Then AddItem(G^.Asserts,akBodyContains,Value,'','','',0) Else
 If Key='ASSERT_NOTCONTAINS'Then AddItem(G^.Asserts,akBodyNotContains,Value,'','','',0) Else
 If Key='ASSERT_EQUALS'Then AddItem(G^.Asserts,akBodyEquals,Value,'','','',0) Else
 If Key='ASSERT_NOTEQUALS'Then AddItem(G^.Asserts,akBodyNotEquals,Value,'','','',0) Else
 If Key='ASSERT_HEADER'Then AddItem(G^.Asserts,akHeaderContains,Value,'','','',0) Else
 If Key='ASSERT_NOTHEADER'Then AddItem(G^.Asserts,akHeaderNotContains,Value,'','','',0) Else
 If(Key='ASSERT_DURATION')or(Key='ASSERT_MAXTIME')Then
  AddItem(G^.Asserts,akMaxDuration,'','','','',StrToLong(Value,0)) Else
 If(Key='ASSERT_SIZE')or(Key='ASSERT_MINSIZE')Then
  AddItem(G^.Asserts,akMinSize,'','','','',StrToLong(Value,0)) Else
 If Key='ASSERT_MAXSIZE'Then AddItem(G^.Asserts,akMaxSize,'','','','',StrToLong(Value,0))
  Else ApplyGroupKey:=False;
End;

Procedure ParseHostPort(Const S:String;Var Host:String;Var Port:Word;DefPort:Word);
Var
 P:Integer;
Begin
 P:=Pos(':',S);
 If P>0 Then Begin
  Host:=Copy(S,1,P-1);
  Port:=StrToLong(Copy(S,P+1,255),DefPort);
 End
  Else
 Begin
  Host:=S;
  Port:=DefPort;
 End;
End;

Function ApplyPlanKey(Const Key,Value:String):Boolean;
Var
 A,B:String;
Begin
 ApplyPlanKey:=True;
 If(Key='NAME')or(Key='NOM')Then PlanName:=Value Else
 If(Key='COMMENT')or(Key='DESCRIPTION')Then PlanComment:=Value Else
 If(Key='VAR')or(Key='VARIABLE')Then Begin
  SplitAt(Value,'=',A,B);
  SetGlobalVar(Trim(A),B);
 End
  Else
 If Key='HEADER'Then AddItem(GlobalHeaders,ikHeader,Value,'','','',0) Else
 If Key='PROXY'Then ParseHostPort(Value,ProxyHost,ProxyPort,8080) Else
 If Key='COOKIES'Then UseCookies:=StrToBool(Value,True) Else
 If Key='KEEPALIVE'Then UseKeepAlive:=StrToBool(Value,True) Else
 If Key='TIMEOUT'Then DefTimeout:=StrToLong(Value,30000) Else
 If Key='CONNECTTIMEOUT'Then DefConnTimeout:=StrToLong(Value,10000) Else
 If Key='USERAGENT'Then UserAgent:=Copy(Value,1,100) Else
 If(Key='BASEURL')or(Key='DEFAULTURL')Then BaseUrl:=Value Else
 If(Key='SERIAL')or(Key='CONSECUTIVE')Then SerialGroups:=StrToBool(Value,False) Else
 If(Key='APDEX_T')or(Key='APDEX_SATISFIED')Then ApdexT:=StrToLong(Value,500) Else
 If(Key='APDEX_F')or(Key='APDEX_TOLERATED')Then ApdexF:=StrToLong(Value,1500)
  Else ApplyPlanKey:=False;
End;

Function ApplyCsvKey(C:PCsv;Const Key,Value:String):Boolean;
Begin
 ApplyCsvKey:=True;
 If(Key='FILE')or(Key='FILENAME')or(Key='FICHIER')Then C^.FileName:=Value Else
 If(Key='VARS')or(Key='VARIABLES')or(Key='NAMES')Then C^.Names:=Value Else
 If(Key='DELIMITER')or(Key='DELIM')Then Begin
  If UpStr(Value)='\T'Then C^.Delim:=#9 Else
  If Value<>''Then C^.Delim:=Value[1];
 End
  Else
 If Key='RECYCLE'Then C^.Recycle:=StrToBool(Value,True) Else
 If Key='STOPTHREAD'Then C^.StopThread:=StrToBool(Value,False)
  Else ApplyCsvKey:=False;
End;

Function NewCsv:PCsv;
Var
 C,Q:PCsv;
Begin
 New(C);
 FillChar(C^,SizeOf(TCsv),0);
 C^.Delim:=',';
 C^.Recycle:=True;
 C^.StopThread:=False;
 C^.Group:=GroupCount;
 C^.IsOpen:=False;
 C^.Next:=NIL;
 If CsvList=NIL Then CsvList:=C
  Else
 Begin
  Q:=CsvList;
  While Q^.Next<>NIL do Q:=Q^.Next;
  Q^.Next:=C;
 End;
 NewCsv:=C;
End;

{ ====================================================================
  Lecture d'un plan de test au format PMT
  ==================================================================== }

Function LoadPlanPMT(Const FileName:String):Boolean;
Var
 F:Text;
 Line,Sec,Key,Value:String;
 LineNo,P,Warn:LongInt;
 CurStep:PStep;
 CurCsv:PCsv;
 CurLst:PItem;
 Ok,Off,KeyOff:Boolean;
Begin
 LoadPlanPMT:=False;
 Assign(F,FileName);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible d''ouvrir le plan de test ',FileName);
  Exit;
 End;
 Sec:='PLAN';
 CurStep:=NIL;
 CurCsv:=NIL;
 LineNo:=0;
 Warn:=0;
 While Not EOF(F)do Begin
  ReadLn(F,Line);
  Inc(LineNo);
  Line:=Trim(Line);
  If(Line='')or(Line[1]in[';','#'])or(Copy(Line,1,2)='//')Then Continue;
  If Line[1]='['Then Begin
   P:=Pos(']',Line);
   If P=0 Then P:=Length(Line)+1;
   Sec:=UpStr(Trim(Copy(Line,2,P-2)));
   CurStep:=NIL;
   CurCsv:=NIL;
   CurLst:=NIL;
    { [-SECTION] : element desactive }
   Off:=(Sec<>'')and(Sec[1]='-');
   If Off Then Sec:=Trim(Copy(Sec,2,255));
   If(Sec='PLAN')or(Sec='TESTPLAN')Then Sec:='PLAN' Else
   If(Sec='VARIABLES')or(Sec='VARS')Then Sec:='VARS' Else
   If(Sec='THREADGROUP')or(Sec='GROUP')or(Sec='GROUPE')Then Begin
    If NewGroup('Groupe d''unites '+IStr(GroupCount+1))=0 Then Break;
    Groups[GroupCount]^.Disabled:=Off;
    Sec:='GROUP';
   End
    Else
   If(Sec='HTTP')or(Sec='REQUEST')or(Sec='HTTPREQUEST')Then CurStep:=NewStep(skHttp) Else
   If Sec='TCP'Then CurStep:=NewStep(skTcp) Else
   If(Sec='FILE')or(Sec='FICHIER')Then CurStep:=NewStep(skFile) Else
   If(Sec='EXEC')or(Sec='PROCESS')Then CurStep:=NewStep(skExec) Else
   If Sec='DNS'Then CurStep:=NewStep(skDns) Else
   If Sec='PAUSE'Then CurStep:=NewStep(skPause) Else
   If Sec='TRANSACTION'Then CurStep:=NewStep(skTxBegin) Else
   If(Sec='ONCE')or(Sec='ONCEONLY')Then CurStep:=NewStep(skOnce) Else
   If(Sec='IF')or(Sec='SI')Then CurStep:=NewStep(skIf) Else
   If(Sec='LOOP')or(Sec='BOUCLE')Then CurStep:=NewStep(skLoop) Else
   If(Sec='WHILE')or(Sec='TANTQUE')Then CurStep:=NewStep(skWhile) Else
   If(Sec='SIMPLE')or(Sec='CONTROLLER')Then CurStep:=NewStep(skSimple) Else
   If(Sec='ENDTRANSACTION')or(Sec='/TRANSACTION')Then CurStep:=NewStep(skTxEnd) Else
   If(Sec='END')or(Sec='ENDONCE')or(Sec='ENDIF')or(Sec='ENDLOOP')or(Sec='ENDWHILE')or
     (Sec='ENDSIMPLE')or(Sec='ENDCONTROLLER')Then CurStep:=NewStep(skCtlEnd) Else
   If(Sec='CSV')or(Sec='CSVDATASET')Then CurCsv:=NewCsv Else
   If(Sec='LISTENER')or(Sec='RECEPTEUR')Then CurLst:=AddItem(Listeners,lkSummary,'Rapport de synthese','','','',0)
    Else
   Begin
    WriteLn(Cons,FileName,'(',LineNo,') : section inconnue [',Sec,']');
    Inc(Warn);
   End;
   If Off Then Begin
    If CurStep<>NIL Then CurStep^.Disabled:=True;
    If CurCsv<>NIL Then CurCsv^.Disabled:=True;
    If CurLst<>NIL Then CurLst^.Off:=True;
   End;
   Continue;
  End;
  P:=Pos('=',Line);
  If P=0 Then Begin
   WriteLn(Cons,FileName,'(',LineNo,') : ligne ignoree (cle=valeur attendu)');
   Inc(Warn);
   Continue;
  End;
  Key:=UpStr(Trim(Copy(Line,1,P-1)));
  Value:=Trim(Copy(Line,P+1,255));
  If(Length(Value)>=2)and(Value[1]='"')and(Value[Length(Value)]='"')Then
   Value:=Copy(Value,2,Length(Value)-2);
  Ok:=True;
   { -CLE=valeur : element (en-tete, assertion, minuterie...) desactive }
  KeyOff:=(Key<>'')and(Key[1]='-');
  If KeyOff Then Key:=Copy(Key,2,255);
  LastItem:=NIL;
   { Cle desactivee du plan (valeurs par defaut, variables...) : ignoree }
  If KeyOff and(Sec='PLAN')and(Key<>'HEADER')Then Begin
   If Key='COOKIES'Then UseCookies:=False;
   Continue;
  End;
  If Sec='VARS'Then SetGlobalVar(Key,Value) Else
  If Sec='PLAN'Then Ok:=ApplyPlanKey(Key,Value) Else
  If Sec='GROUP'Then Ok:=ApplyGroupKey(Groups[GroupCount],Key,Value) Else
  If CurCsv<>NIL Then Ok:=ApplyCsvKey(CurCsv,Key,Value) Else
  If CurLst<>NIL Then Begin
   If(Key='NAME')or(Key='NOM')Then SetPStr(CurLst^.A,Value) Else
   If Key='TYPE'Then CurLst^.Kind:=ParseListenerType(Value) Else
   If(Key='FILE')or(Key='FICHIER')Then SetPStr(CurLst^.B,Value)
                                  Else Ok:=False;
  End
   Else
  If CurStep<>NIL Then Ok:=ApplyStepKey(CurStep,Key,Value)
                  Else Ok:=False;
  If Ok and KeyOff Then Begin
   If LastItem<>NIL Then LastItem^.Off:=True Else
   If Key='TIMER'Then Begin
    If Sec='GROUP'Then Groups[GroupCount]^.TimerKind:=Groups[GroupCount]^.TimerKind or tkOff Else
    If CurStep<>NIL Then CurStep^.TimerKind:=CurStep^.TimerKind or tkOff;
   End
    Else
   If(Key='THROUGHPUT')and(Sec='GROUP')Then
    Groups[GroupCount]^.Throughput:=-Abs(Groups[GroupCount]^.Throughput);
  End;
  If Not Ok Then Begin
   WriteLn(Cons,FileName,'(',LineNo,') : cle inconnue ',Key);
   Inc(Warn);
  End;
 End;
 Close(F);
 PlanFile:=FileName;
 PlanLoaded:=True;
 LoadPlanPMT:=True;
End;

{ ====================================================================
  Validation et preparation du plan
  ==================================================================== }

Function HasBodyAssert(L:PItem):Boolean;
Begin
 HasBodyAssert:=False;
 While L<>NIL do Begin
  If(L^.Kind in[akBodyContains,akBodyNotContains,akBodyEquals,akBodyNotEquals,
                xkBoundary,xkJson])and Not L^.Off Then Begin
   HasBodyAssert:=True;
   Exit;
  End;
  L:=L^.Next;
 End;
End;

Function LoadBodyFile(S:PStep):Boolean;
Var
 F:File;
 Size:LongInt;
 Got:Word;
Begin
 LoadBodyFile:=False;
 Assign(F,PS(S^.BodyFile));
 {$I-}Reset(F,1);{$I+}
 If IOResult<>0 Then Exit;
 Size:=FileSize(F);
  If Size>60000 Then Size:=60000;
 GetMem(S^.BodyData,Size+1);
 BlockRead(F,S^.BodyData^,Size,Got);
 S^.BodyLen:=Got;
 Close(F);
 LoadBodyFile:=True;
End;

 { Verifie le plan et prepare les correspondances de transactions.
   Retourne le nombre d'erreurs. }
Function ValidatePlan:Integer;
Var
 G,I,Err,Active,Samplers:Integer;
 S:PStep;
Begin
 Err:=0;
 If GroupCount=0 Then Begin
  WriteLn(Cons,'Erreur : le plan ne contient aucun groupe d''unites.');
  ValidatePlan:=1;
  Exit;
 End;
 Active:=0;
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  If Threads<1 Then Threads:=1;
  If Threads>MaxVU Then Begin
   WriteLn(Cons,'Groupe "',Name,'" : nombre d''unites limite a ',MaxVU);
   Threads:=MaxVU;
  End;
  Inc(Err,MatchBlocks(G,True));
  If Disabled Then Continue;
  Inc(Active);
  If(Loops<0)and(Duration<=0)Then
   WriteLn(Cons,'Avertissement : le groupe "',Name,'" boucle indefiniment (arret manuel requis).');
  Samplers:=0;
  For I:=FirstStep to LastStep do Begin
   S:=Steps[I];
   If S^.Kind=skOnce Then S^.Once:=True;
   If S^.Skip Then Continue;
   If S^.Kind in[skHttp,skTcp,skFile,skExec,skDns,skPause]Then Inc(Samplers);
   If(S^.Kind in[skHttp,skTcp,skFile,skExec,skDns])and(PS(S^.Url)='')Then Begin
    WriteLn(Cons,'Erreur : l''element "',S^.Name,'" (',StepKindName(S^.Kind),') n''a pas de cible.');
    Inc(Err);
   End;
   S^.NeedBody:=HasBodyAssert(S^.Asserts)or HasBodyAssert(S^.Extracts)or
                HasBodyAssert(Groups[G]^.Asserts)or(S^.Kind=skTcp)or ForceBody;
   If(S^.Kind=skHttp)and(PS(S^.BodyFile)<>'')and(S^.BodyData=NIL)Then Begin
    If Not LoadBodyFile(S)Then Begin
     WriteLn(Cons,'Erreur : impossible de lire le fichier de corps ',PS(S^.BodyFile));
     Inc(Err);
    End;
   End;
  End;
  If Samplers=0 Then Begin
   WriteLn(Cons,'Erreur : le groupe "',Name,'" ne contient aucun echantillonneur actif.');
   Inc(Err);
  End;
 End;
 If Active=0 Then Begin
  WriteLn(Cons,'Erreur : tous les groupes d''unites sont desactives.');
  Inc(Err);
 End;
 ValidatePlan:=Err;
End;

{ ====================================================================
  Affichage du plan de test
  ==================================================================== }

Function TimerDesc(K:Byte;D,R:LongInt):String;
Var
 T:String;
Begin
 Case K and $7F of
  tkConstant:T:='constante '+IStr(D)+' ms';
  tkUniform:T:='aleatoire uniforme '+IStr(D)+' ms + 0..'+IStr(R)+' ms';
  tkGaussian:T:='gaussienne '+IStr(D)+' ms, ecart '+IStr(R)+' ms';
  Else T:='aucune';
 End;
 If(K and tkOff)<>0 Then T:=T+' (desactivee)';
 TimerDesc:=T;
End;

Function AssertDesc(P:PItem):String;
Begin
 Case P^.Kind of
  akBodyContains:AssertDesc:='le corps contient "'+PS(P^.A)+'"';
  akBodyNotContains:AssertDesc:='le corps ne contient pas "'+PS(P^.A)+'"';
  akBodyEquals:AssertDesc:='le corps egale "'+PS(P^.A)+'"';
  akBodyNotEquals:AssertDesc:='le corps differe de "'+PS(P^.A)+'"';
  akHeaderContains:AssertDesc:='les en-tetes contiennent "'+PS(P^.A)+'"';
  akHeaderNotContains:AssertDesc:='les en-tetes ne contiennent pas "'+PS(P^.A)+'"';
  akCodeIs:AssertDesc:='code de reponse = '+PS(P^.A);
  akCodeIsNot:AssertDesc:='code de reponse <> '+PS(P^.A);
  akMaxDuration:AssertDesc:='duree <= '+IStr(P^.N)+' ms';
  akMinSize:AssertDesc:='taille >= '+IStr(P^.N)+' octets';
  akMaxSize:AssertDesc:='taille <= '+IStr(P^.N)+' octets';
  xkBoundary:AssertDesc:='extraire ${'+PS(P^.A)+'} entre "'+PS(P^.B)+'" et "'+PS(P^.C)+'"';
  xkJson:AssertDesc:='extraire ${'+PS(P^.A)+'} du champ JSON "'+PS(P^.B)+'"';
  xkHeader:AssertDesc:='extraire ${'+PS(P^.A)+'} de l''en-tete "'+PS(P^.B)+'"';
  Else AssertDesc:='?';
 End;
End;

Procedure PrintPlan;
Var
 G,I,Indent:Integer;
 S:PStep;
 P:PItem;
 C:PCsv;
 Pad,Pfx:String;
Begin
 WriteLn(Cons,'Plan de test : ',PlanName);
 If PlanComment<>''Then WriteLn(Cons,'  ',PlanComment);
 If PlanFile<>''Then WriteLn(Cons,'  Fichier : ',PlanFile);
 If BaseUrl<>''Then WriteLn(Cons,'  URL par defaut : ',BaseUrl);
 If ProxyHost<>''Then WriteLn(Cons,'  Mandataire : ',ProxyHost,':',ProxyPort);
 WriteLn(Cons,'  Temoins : ',BoolStr(UseCookies),'  Keep-alive : ',BoolStr(UseKeepAlive),
         '  Delai : ',DefTimeout,' ms  Groupes consecutifs : ',BoolStr(SerialGroups));
 For I:=1 to VarCount do If VarUser[I]Then WriteLn(Cons,'  Variable ${',VarNames[I],'} = ',PS(VarDefs[I]));
 P:=GlobalHeaders;
 While P<>NIL do Begin
  WriteLn(Cons,'  En-tete : ',PS(P^.A));
  P:=P^.Next;
 End;
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  WriteLn(Cons);
  Write(Cons,'  Groupe ',G,' : ',Name,' - ',Threads,' unite(s), montee ',RampUp,' s, ');
  If Loops<0 Then Write(Cons,'iterations infinies')
             Else Write(Cons,Loops,' iteration(s)');
  If Duration>0 Then Write(Cons,', duree ',Duration,' s');
  If Delay>0 Then Write(Cons,', delai ',Delay,' s');
  If Disabled Then Write(Cons,' (desactive)');
  WriteLn(Cons);
  If TimerKind<>tkNone Then WriteLn(Cons,'    Minuterie : ',TimerDesc(TimerKind,TimerDelay,TimerRange));
  If Throughput>0 Then WriteLn(Cons,'    Debit constant : ',RStr(Throughput,1),' echantillons/minute');
  Case OnError of
   oeStopThread:WriteLn(Cons,'    En cas d''erreur : arreter l''unite');
   oeStopTest:WriteLn(Cons,'    En cas d''erreur : arreter le test');
   oeNextLoop:WriteLn(Cons,'    En cas d''erreur : iteration suivante');
  End;
  P:=Headers;
  While P<>NIL do Begin
   WriteLn(Cons,'    En-tete : ',PS(P^.A));
   P:=P^.Next;
  End;
  P:=Asserts;
  While P<>NIL do Begin
   WriteLn(Cons,'    Assertion : ',AssertDesc(P));
   P:=P^.Next;
  End;
  C:=CsvList;
  While C<>NIL do Begin
   If(C^.Group=0)or(C^.Group=G)Then
    WriteLn(Cons,'    Donnees CSV : ',C^.FileName,' -> ',C^.Names);
   C:=C^.Next;
  End;
  Indent:=4;
  MatchBlocks(G,False);
  For I:=FirstStep to LastStep do Begin
   S:=Steps[I];
   If IsBlockEnd(S^.Kind)Then Begin
    Dec(Indent,2);
    If Indent<4 Then Indent:=4;
   End;
   Pad:=PadR('',Indent);
   Pfx:=Pad;
   If S^.Disabled Then Pfx:=Pad+'(desactive) ';
   Case S^.Kind of
    skHttp:WriteLn(Cons,Pfx,'[HTTP] ',S^.Name,' : ',S^.Method,' ',PS(S^.Url));
    skTcp:WriteLn(Cons,Pfx,'[TCP] ',S^.Name,' : ',PS(S^.Url));
    skFile:WriteLn(Cons,Pfx,'[FILE] ',S^.Name,' : ',PS(S^.Expect),' ',PS(S^.Url));
    skExec:WriteLn(Cons,Pfx,'[EXEC] ',S^.Name,' : ',PS(S^.Url),' ',PS(S^.Params));
    skDns:WriteLn(Cons,Pfx,'[DNS] ',S^.Name,' : ',PS(S^.Url));
    skPause:WriteLn(Cons,Pfx,'[PAUSE] ',S^.Size,' ms');
    skTxBegin:WriteLn(Cons,Pfx,'[TRANSACTION] ',S^.Name);
    skTxEnd,skCtlEnd:WriteLn(Cons,Pfx,'[FIN] ',S^.Name);
    skOnce:WriteLn(Cons,Pfx,'[UNE SEULE FOIS] ',S^.Name);
    skIf:WriteLn(Cons,Pfx,'[SI] ',S^.Name,' : ',PS(S^.Cond));
    skLoop:If S^.Size<0 Then WriteLn(Cons,Pfx,'[BOUCLE] ',S^.Name,' : infinie')
                        Else WriteLn(Cons,Pfx,'[BOUCLE] ',S^.Name,' : ',S^.Size,' fois');
    skWhile:WriteLn(Cons,Pfx,'[TANT QUE] ',S^.Name,' : ',PS(S^.Cond));
    skSimple:WriteLn(Cons,Pfx,'[CONTROLEUR] ',S^.Name);
   End;
   If IsBlockBegin(S^.Kind)Then Inc(Indent,2);
   If S^.Once and(S^.Kind<>skOnce)Then WriteLn(Cons,Pad,'    (une seule fois par unite)');
   If(PS(S^.Cond)<>'')and Not(S^.Kind in[skIf,skWhile])Then WriteLn(Cons,Pad,'    Condition : ',PS(S^.Cond));
   If S^.TimerKind<>tkNone Then
    WriteLn(Cons,Pad,'    Minuterie : ',TimerDesc(S^.TimerKind,S^.TimerDelay,S^.TimerRange));
   P:=S^.Headers;
   While P<>NIL do Begin
    WriteLn(Cons,Pad,'    En-tete : ',PS(P^.A));
    P:=P^.Next;
   End;
   P:=S^.ParamList;
   While P<>NIL do Begin
    WriteLn(Cons,Pad,'    Parametre : ',PS(P^.A),'=',PS(P^.B));
    P:=P^.Next;
   End;
   If PS(S^.Body)<>''Then WriteLn(Cons,Pad,'    Corps : ',PS(S^.Body));
   If PS(S^.BodyFile)<>''Then WriteLn(Cons,Pad,'    Corps : fichier ',PS(S^.BodyFile));
   If(S^.Kind=skTcp)and(PS(S^.Params)<>'')Then WriteLn(Cons,Pad,'    Envoi : ',PS(S^.Params));
   P:=S^.Asserts;
   While P<>NIL do Begin
    WriteLn(Cons,Pad,'    Assertion : ',AssertDesc(P));
    P:=P^.Next;
   End;
   P:=S^.Extracts;
   While P<>NIL do Begin
    WriteLn(Cons,Pad,'    Extracteur : ',AssertDesc(P));
    P:=P^.Next;
   End;
   If S^.Think>0 Then WriteLn(Cons,Pad,'    Reflexion apres : ',S^.Think,' ms');
  End;
 End;
 P:=Listeners;
 If P<>NIL Then WriteLn(Cons);
 While P<>NIL do Begin
  Write(Cons,'  Recepteur : ',ListenerKindDesc(P^.Kind),' "',PS(P^.A),'"');
  If PS(P^.B)<>''Then Write(Cons,' -> ',PS(P^.B));
  If P^.Off Then Write(Cons,' (desactive)');
  WriteLn(Cons);
  P:=P^.Next;
 End;
End;

{ ====================================================================
  Enregistrement du plan au format PMT
  ==================================================================== }

Procedure WriteItemsPMT(Var F:Text;P:PItem);
Begin
 While P<>NIL do Begin
  If P^.Off Then Write(F,'-');
  Case P^.Kind of
   ikHeader:WriteLn(F,'HEADER=',PS(P^.A));
   ikParam:WriteLn(F,'PARAM=',PS(P^.A),'=',PS(P^.B));
   akBodyContains:WriteLn(F,'ASSERT_CONTAINS=',PS(P^.A));
   akBodyNotContains:WriteLn(F,'ASSERT_NOTCONTAINS=',PS(P^.A));
   akBodyEquals:WriteLn(F,'ASSERT_EQUALS=',PS(P^.A));
   akBodyNotEquals:WriteLn(F,'ASSERT_NOTEQUALS=',PS(P^.A));
   akHeaderContains:WriteLn(F,'ASSERT_HEADER=',PS(P^.A));
   akHeaderNotContains:WriteLn(F,'ASSERT_NOTHEADER=',PS(P^.A));
   akCodeIs:WriteLn(F,'ASSERT_CODE=',PS(P^.A));
   akCodeIsNot:WriteLn(F,'ASSERT_NOTCODE=',PS(P^.A));
   akMaxDuration:WriteLn(F,'ASSERT_DURATION=',P^.N);
   akMinSize:WriteLn(F,'ASSERT_MINSIZE=',P^.N);
   akMaxSize:WriteLn(F,'ASSERT_MAXSIZE=',P^.N);
   xkBoundary:WriteLn(F,'EXTRACT=',PS(P^.A),'|',PS(P^.B),'|',PS(P^.C),'|',P^.N,'|',PS(P^.D));
   xkJson:WriteLn(F,'EXTRACT_JSON=',PS(P^.A),'|',PS(P^.B),'|',PS(P^.D));
   xkHeader:WriteLn(F,'EXTRACT_HEADER=',PS(P^.A),'|',PS(P^.B),'|',PS(P^.D));
  End;
  P:=P^.Next;
 End;
End;

Function TimerKindName(K:Byte):String;
Begin
 Case K and $7F of
  tkConstant:TimerKindName:='CONSTANT';
  tkUniform:TimerKindName:='UNIFORM';
  tkGaussian:TimerKindName:='GAUSSIAN';
  Else TimerKindName:='NONE';
 End;
End;

Var
 SpF:Text; { global : OS2PC ecrit mal un Text local lu dans une routine imbriquee }

Function SavePlanPMT(Const FileName:String):Boolean;
Var
 G,I:Integer;
 S:PStep;
 C:PCsv;
 P:PItem;

 Procedure WriteCsv(Grp:Integer);
 Begin
  C:=CsvList;
  While C<>NIL do Begin
   If C^.Group=Grp Then Begin
    WriteLn(SpF);
    If C^.Disabled Then WriteLn(SpF,'[-CSV]')
                   Else WriteLn(SpF,'[CSV]');
    WriteLn(SpF,'FILE=',C^.FileName);
    WriteLn(SpF,'VARS=',C^.Names);
    If C^.Delim=#9 Then WriteLn(SpF,'DELIMITER=\t')
                   Else WriteLn(SpF,'DELIMITER=',C^.Delim);
    WriteLn(SpF,'RECYCLE=',BoolStr(C^.Recycle));
    WriteLn(SpF,'STOPTHREAD=',BoolStr(C^.StopThread));
   End;
   C:=C^.Next;
  End;
 End;

Begin
 SavePlanPMT:=False;
 Assign(SpF,FileName);
 {$I-}Rewrite(SpF);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible de creer ',FileName);
  Exit;
 End;
 WriteLn(SpF,'; Plan de test PMETER ',PMeterVersion,' - genere le ',DateTimeStr);
 WriteLn(SpF);
 WriteLn(SpF,'[PLAN]');
 WriteLn(SpF,'NAME=',PlanName);
 If PlanComment<>''Then WriteLn(SpF,'COMMENT=',PlanComment);
 If BaseUrl<>''Then WriteLn(SpF,'BASEURL=',BaseUrl);
 If ProxyHost<>''Then WriteLn(SpF,'PROXY=',ProxyHost,':',ProxyPort);
 WriteLn(SpF,'COOKIES=',BoolStr(UseCookies));
 WriteLn(SpF,'KEEPALIVE=',BoolStr(UseKeepAlive));
 WriteLn(SpF,'TIMEOUT=',DefTimeout);
 WriteLn(SpF,'CONNECTTIMEOUT=',DefConnTimeout);
 WriteLn(SpF,'SERIAL=',BoolStr(SerialGroups));
 WriteLn(SpF,'APDEX_T=',ApdexT);
 WriteLn(SpF,'APDEX_F=',ApdexF);
 For I:=1 to VarCount do If VarUser[I]Then WriteLn(SpF,'VAR=',VarNames[I],'=',PS(VarDefs[I]));
 WriteItemsPMT(SpF,GlobalHeaders);
 WriteCsv(0);
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  MatchBlocks(G,False);
  WriteLn(SpF);
  If Disabled Then WriteLn(SpF,'[-THREADGROUP]')
              Else WriteLn(SpF,'[THREADGROUP]');
  WriteLn(SpF,'NAME=',Name);
  WriteLn(SpF,'THREADS=',Threads);
  WriteLn(SpF,'RAMPUP=',RampUp);
  If Loops<0 Then WriteLn(SpF,'LOOPS=INFINITE')
             Else WriteLn(SpF,'LOOPS=',Loops);
  If Duration>0 Then WriteLn(SpF,'DURATION=',Duration);
  If Delay>0 Then WriteLn(SpF,'DELAY=',Delay);
  Case OnError of
   oeStopThread:WriteLn(SpF,'ONERROR=STOPTHREAD');
   oeStopTest:WriteLn(SpF,'ONERROR=STOPTEST');
   oeNextLoop:WriteLn(SpF,'ONERROR=NEXTLOOP');
  End;
  If TimerKind<>tkNone Then Begin
   If(TimerKind and tkOff)<>0 Then Write(SpF,'-');
   WriteLn(SpF,'TIMER=',TimerKindName(TimerKind));
   WriteLn(SpF,'TIMERDELAY=',TimerDelay);
   WriteLn(SpF,'TIMERRANGE=',TimerRange);
  End;
  If Throughput>0 Then WriteLn(SpF,'THROUGHPUT=',RStr(Throughput,2)) Else
  If Throughput<0 Then WriteLn(SpF,'-THROUGHPUT=',RStr(-Throughput,2));
  WriteItemsPMT(SpF,Headers);
  WriteItemsPMT(SpF,Asserts);
  WriteCsv(G);
  For I:=FirstStep to LastStep do Begin
   S:=Steps[I];
   WriteLn(SpF);
   Write(SpF,'[');
   If S^.Disabled Then Write(SpF,'-');
   If IsBlockEnd(S^.Kind)Then Begin
    If S^.TxMatch>0 Then WriteLn(SpF,EndSectionName(Steps[S^.TxMatch]^.Kind),']')
                    Else WriteLn(SpF,'END]');
    Continue;
   End;
   WriteLn(SpF,StepKindName(S^.Kind),']');
   WriteLn(SpF,'NAME=',S^.Name);
   Case S^.Kind of
    skHttp:Begin
     WriteLn(SpF,'METHOD=',S^.Method);
     WriteLn(SpF,'URL=',PS(S^.Url));
     If PS(S^.Body)<>''Then WriteLn(SpF,'BODY=',PS(S^.Body));
     If PS(S^.BodyFile)<>''Then WriteLn(SpF,'BODYFILE=',PS(S^.BodyFile));
     If Not S^.Follow Then WriteLn(SpF,'FOLLOW=false');
     If Not S^.KeepAlive Then WriteLn(SpF,'KEEPALIVE=false');
     If S^.ConnTimeout>0 Then WriteLn(SpF,'CONNECTTIMEOUT=',S^.ConnTimeout);
    End;
    skTcp:Begin
     WriteLn(SpF,'HOST=',PS(S^.Url));
     If PS(S^.Params)<>''Then WriteLn(SpF,'SEND=',PS(S^.Params));
     If PS(S^.Expect)<>''Then WriteLn(SpF,'EXPECT=',PS(S^.Expect));
     If Not S^.ReadResp Then WriteLn(SpF,'READ=false');
    End;
    skFile:Begin
     WriteLn(SpF,'PATH=',PS(S^.Url));
     If PS(S^.Expect)<>''Then WriteLn(SpF,'MODE=',PS(S^.Expect));
     If S^.Size>0 Then WriteLn(SpF,'SIZE=',S^.Size);
    End;
    skExec:Begin
     WriteLn(SpF,'PROGRAM=',PS(S^.Url));
     If PS(S^.Params)<>''Then WriteLn(SpF,'PARAMS=',PS(S^.Params));
     If S^.ExitCode<0 Then WriteLn(SpF,'EXITCODE=ANY')
                      Else WriteLn(SpF,'EXITCODE=',S^.ExitCode);
    End;
    skDns:WriteLn(SpF,'HOST=',PS(S^.Url));
    skPause:WriteLn(SpF,'DURATION=',S^.Size);
    skLoop:If S^.Size<0 Then WriteLn(SpF,'COUNT=INFINITE')
                        Else WriteLn(SpF,'COUNT=',S^.Size);
   End;
   If S^.Timeout>0 Then WriteLn(SpF,'TIMEOUT=',S^.Timeout);
   If S^.Once and(S^.Kind<>skOnce)Then WriteLn(SpF,'ONCE=true');
   If PS(S^.Cond)<>''Then Begin
    If S^.Kind in[skIf,skWhile]Then WriteLn(SpF,'CONDITION=',PS(S^.Cond))
                               Else WriteLn(SpF,'IF=',PS(S^.Cond));
   End;
   If S^.TimerKind<>tkNone Then Begin
    If(S^.TimerKind and tkOff)<>0 Then Write(SpF,'-');
    WriteLn(SpF,'TIMER=',TimerKindName(S^.TimerKind));
    WriteLn(SpF,'TIMERDELAY=',S^.TimerDelay);
    WriteLn(SpF,'TIMERRANGE=',S^.TimerRange);
   End;
   If S^.Think>0 Then WriteLn(SpF,'THINK=',S^.Think);
   WriteItemsPMT(SpF,S^.Headers);
   WriteItemsPMT(SpF,S^.ParamList);
   WriteItemsPMT(SpF,S^.Asserts);
   WriteItemsPMT(SpF,S^.Extracts);
  End;
 End;
 P:=Listeners;
 While P<>NIL do Begin
  WriteLn(SpF);
  If P^.Off Then WriteLn(SpF,'[-LISTENER]')
            Else WriteLn(SpF,'[LISTENER]');
  WriteLn(SpF,'NAME=',PS(P^.A));
  WriteLn(SpF,'TYPE=',ListenerTypeName(P^.Kind));
  If PS(P^.B)<>''Then WriteLn(SpF,'FILE=',PS(P^.B));
  P:=P^.Next;
 End;
 Close(SpF);
 SavePlanPMT:=True;
End;

 { Ecrit un plan d'exemple documente }
Function WriteSamplePlan(Const FileName:String):Boolean;
Var
 F:Text;
Begin
 WriteSamplePlan:=False;
 Assign(F,FileName);
 {$I-}Rewrite(F);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(F,'; ================================================================');
 WriteLn(F,'; Plan de test d''exemple pour PMETER ',PMeterVersion);
 WriteLn(F,'; Execution : PMETER /PLAN:',FileName,' /JTL:resultats.jtl /HTML:rapport.html');
 WriteLn(F,'; ================================================================');
 WriteLn(F);
 WriteLn(F,'[PLAN]');
 WriteLn(F,'NAME=Exemple de test de charge');
 WriteLn(F,'COMMENT=Site de demonstration');
 WriteLn(F,'; Variables globales, utilisables avec ${nom}');
 WriteLn(F,'VAR=host=localhost');
 WriteLn(F,'VAR=port=8080');
 WriteLn(F,'; URL par defaut pour les chemins relatifs (HTTP Request Defaults)');
 WriteLn(F,'BASEURL=http://${host}:${port}');
 WriteLn(F,'HEADER=Accept-Language: fr-CA');
 WriteLn(F,'COOKIES=true');
 WriteLn(F,'KEEPALIVE=true');
 WriteLn(F,'TIMEOUT=30000');
 WriteLn(F,'; Seuils APDEX en millisecondes (satisfaisant / tolerable)');
 WriteLn(F,'APDEX_T=500');
 WriteLn(F,'APDEX_F=1500');
 WriteLn(F,'; PROXY=mandataire:3128');
 WriteLn(F);
 WriteLn(F,'[THREADGROUP]');
 WriteLn(F,'NAME=Visiteurs');
 WriteLn(F,'THREADS=10');
 WriteLn(F,'; Montee en charge en secondes');
 WriteLn(F,'RAMPUP=5');
 WriteLn(F,'; Nombre d''iterations (INFINITE avec DURATION)');
 WriteLn(F,'LOOPS=20');
 WriteLn(F,'; DURATION=60');
 WriteLn(F,'; CONTINUE, NEXTLOOP, STOPTHREAD ou STOPTEST');
 WriteLn(F,'ONERROR=CONTINUE');
 WriteLn(F,'; Minuterie appliquee avant chaque echantillon');
 WriteLn(F,'TIMER=UNIFORM');
 WriteLn(F,'TIMERDELAY=200');
 WriteLn(F,'TIMERRANGE=300');
 WriteLn(F,'; THROUGHPUT=600  (echantillons par minute pour le groupe)');
 WriteLn(F);
 WriteLn(F,'; Donnees de test lues a chaque iteration');
 WriteLn(F,'; [CSV]');
 WriteLn(F,'; FILE=utilisateurs.csv');
 WriteLn(F,'; VARS=user,password');
 WriteLn(F,'; RECYCLE=true');
 WriteLn(F);
 WriteLn(F,'[HTTP]');
 WriteLn(F,'NAME=Page d''accueil');
 WriteLn(F,'METHOD=GET');
 WriteLn(F,'URL=/');
 WriteLn(F,'ASSERT_CODE=200');
 WriteLn(F,'ASSERT_DURATION=2000');
 WriteLn(F);
 WriteLn(F,'[TRANSACTION]');
 WriteLn(F,'NAME=Recherche complete');
 WriteLn(F);
 WriteLn(F,'[HTTP]');
 WriteLn(F,'NAME=Recherche');
 WriteLn(F,'URL=/search');
 WriteLn(F,'PARAM=q=article ${__Random(1,500)}');
 WriteLn(F,'PARAM=page=1');
 WriteLn(F,'ASSERT_CODE=200');
 WriteLn(F,'; Extraction entre deux bornes : variable|gauche|droite|occurrence|defaut');
 WriteLn(F,'EXTRACT=lien|href="|"|1|/');
 WriteLn(F);
 WriteLn(F,'[HTTP]');
 WriteLn(F,'NAME=Detail');
 WriteLn(F,'URL=${lien}');
 WriteLn(F,'ASSERT_NOTCONTAINS=Exception');
 WriteLn(F);
 WriteLn(F,'[ENDTRANSACTION]');
 WriteLn(F);
 WriteLn(F,'[HTTP]');
 WriteLn(F,'NAME=API connexion');
 WriteLn(F,'METHOD=POST');
 WriteLn(F,'URL=/api/login');
 WriteLn(F,'HEADER=Content-Type: application/json');
 WriteLn(F,'BODY={"user":"demo${__threadNum}","password":"secret"}');
 WriteLn(F,'ONCE=true');
 WriteLn(F,'EXTRACT_JSON=jeton|$.token|AUCUN');
 WriteLn(F);
 WriteLn(F,'[HTTP]');
 WriteLn(F,'NAME=API profil');
 WriteLn(F,'URL=/api/profile');
 WriteLn(F,'HEADER=Authorization: Bearer ${jeton}');
 WriteLn(F,'IF=${jeton}!=AUCUN');
 WriteLn(F,'THINK=500');
 WriteLn(F);
 WriteLn(F,'; Autres echantillonneurs :');
 WriteLn(F,'; [TCP]   HOST=serveur:port  SEND=texte\r\n  EXPECT=OK');
 WriteLn(F,'; [DNS]   HOST=www.exemple.com');
 WriteLn(F,'; [FILE]  PATH=donnees.dat  MODE=READ|OPEN|WRITE  SIZE=65536');
 WriteLn(F,'; [EXEC]  PROGRAM=programme  PARAMS=arguments  EXITCODE=0|ANY');
 WriteLn(F,'; [PAUSE] DURATION=1000');
 Close(F);
 WriteSamplePlan:=True;
End;

{ ====================================================================
  Importation d'un plan Apache JMeter (.JMX)
  Lecteur XML minimal (balises, attributs, texte, entites, CDATA).
  ==================================================================== }

Const
 okNone=0;
 okPlan=1;
 okGroup=2;
 okSampler=3;
 okTx=4;
 okOnce=5;
 okOther=6;
 okConfig=7;
 MaxJFrames=64;
 MaxJArgs=32;

Type
 TJFrame=Record
  Tag:String[40];
  IsHash:Boolean;
  Owner:Byte;
  Skip:Boolean;
 End;

Var
 XF:File;
 XBuf:Array[0..2047] of Char;
 XPos,XLen:Integer;
 XEof:Boolean;
 XAttrN:Array[1..10] of String[40];
 XAttrV:Array[1..10] of String;
 XAttrCount:Integer;
 JFrames:Array[1..MaxJFrames] of TJFrame;
 JDepth:Integer;
 JPendOwner:Byte;
 JPendSkip:Boolean;
  { Element de test courant }
 JElem:String[40];
 JElemOwner:Byte;
 JElemSkip:Boolean;
 JElemOff:Boolean;      { Element desactive (enabled="false") }
 JLst:PItem;            { Recepteur en cours }
 JStep:PStep;
 JTargetStep:PStep;
 JTargetLevel:Byte;     { okSampler, okGroup, okPlan }
 JPropName:String[80];
 JElemType:String[40];
 JColl:String[60];
 JDoubleName:String[80];
  { Valeurs temporaires }
 JDomain,JPort,JProto,JPath:String;
 JBodyRaw,JSched:Boolean;
 JDuration:LongInt;
 JArgName,JArgValue:String;
 JArgN,JArgV:Array[1..MaxJArgs] of PStr;
 JArgCount:Integer;
 JAStr:Array[1..8] of String;
 JAStrCount:Integer;
 JAField:String[60];
 JAType:LongInt;
 JRefName,JLeft,JRight,JDefault:String;
 JMatch:LongInt;
 JTimerDelay,JTimerRange:LongInt;
 JThroughput:Real;
 JSizeOp:LongInt;
 JSize:LongInt;
 JCsv:PCsv;
 JWarnList:String;
 JUseHeaders:Boolean;

Function XGetChar(Var C:Char):Boolean;
Var
 Got:Word;
Begin
 XGetChar:=False;
 If XPos>=XLen Then Begin
  If XEof Then Exit;
  BlockRead(XF,XBuf,SizeOf(XBuf),Got);
  XLen:=Got;
  XPos:=0;
  If Got=0 Then Begin
   XEof:=True;
   Exit;
  End;
 End;
 C:=XBuf[XPos];
 Inc(XPos);
 XGetChar:=True;
End;

Function XmlDecode(Const S:String):String;
Var
 R,E:String;
 I,P:Integer;
 N:LongInt;
Begin
 If Pos('&',S)=0 Then Begin
  XmlDecode:=S;
  Exit;
 End;
 R:='';
 I:=1;
 While I<=Length(S)do Begin
  If S[I]='&'Then Begin
   P:=I+1;
   While(P<=Length(S))and(S[P]<>';')and(P-I<10)do Inc(P);
   If(P<=Length(S))and(S[P]=';')Then Begin
    E:=Copy(S,I+1,P-I-1);
    If E='lt'Then R:=R+'<' Else
    If E='gt'Then R:=R+'>' Else
    If E='amp'Then R:=R+'&' Else
    If E='quot'Then R:=R+'"' Else
    If E='apos'Then R:=R+'''' Else
    If(E<>'')and(E[1]='#')Then Begin
     If(Length(E)>1)and(E[2]in['x','X'])Then Begin
      N:=0;
      For P:=3 to Length(E)do If HexVal(E[P])>=0 Then N:=N*16+HexVal(E[P]);
     End
      Else
     N:=StrToLong(Copy(E,2,10),32);
     If N=10 Then R:=R+#10 Else
     If N=13 Then R:=R+#13 Else
     If N=9 Then R:=R+#9 Else
     If(N>=32)and(N<256)Then R:=R+Chr(N)
                        Else R:=R+'?';
    End
     Else
    R:=R+'&'+E+';';
    I:=P+1;
    Continue;
   End;
  End;
  R:=R+S[I];
  Inc(I);
 End;
 XmlDecode:=R;
End;

Function XAttr(Const N:String):String;
Var
 I:Integer;
Begin
 XAttr:='';
 For I:=1 to XAttrCount do If XAttrN[I]=N Then Begin
  XAttr:=XmlDecode(XAttrV[I]);
  Exit;
 End;
End;

Procedure JWarn(Const S:String);
Begin
 If Pos(' '+S+',',JWarnList)=0 Then Begin
  If Length(JWarnList)+Length(S)<250 Then JWarnList:=JWarnList+' '+S+',';
 End;
End;

Function JInSkip:Boolean;
Var
 I:Integer;
Begin
 JInSkip:=False;
 For I:=1 to JDepth do If JFrames[I].Skip Then Begin
  JInSkip:=True;
  Exit;
 End;
End;

 { Proprietaire du hashTree englobant le plus proche }
Function JContext:Byte;
Var
 I:Integer;
Begin
 JContext:=okNone;
 For I:=JDepth downto 1 do If JFrames[I].IsHash and(JFrames[I].Owner<>okOther)and
                              (JFrames[I].Owner<>okNone)Then Begin
  JContext:=JFrames[I].Owner;
  Exit;
 End;
End;

Function JInOnce:Boolean;
Var
 I:Integer;
Begin
 JInOnce:=False;
 For I:=1 to JDepth do If JFrames[I].IsHash and(JFrames[I].Owner=okOnce)Then JInOnce:=True;
End;

Procedure JResetTemp;
Var
 I:Integer;
Begin
 JDomain:='';
 JPort:='';
 JProto:='';
 JPath:='';
 JBodyRaw:=False;
 JSched:=False;
 JDuration:=0;
 For I:=1 to JArgCount do FreePStr(JArgN[I]);
 For I:=1 to JArgCount do FreePStr(JArgV[I]);
 JArgCount:=0;
 JAStrCount:=0;
 JAField:='';
 JAType:=0;
 JRefName:='';
 JLeft:='';
 JRight:='';
 JDefault:='';
 JMatch:=1;
 JTimerDelay:=0;
 JTimerRange:=0;
 JThroughput:=0;
 JSizeOp:=0;
 JSize:=0;
 JCsv:=NIL;
 JUseHeaders:=False;
End;

Procedure JAddAssert(Kind:Byte;Const A:String;N:LongInt);
Begin
 LastItem:=NIL;
 If JTargetLevel=okSampler Then AddItem(JTargetStep^.Asserts,Kind,A,'','','',N) Else
 If(JTargetLevel=okGroup)and(GroupCount>0)Then AddItem(Groups[GroupCount]^.Asserts,Kind,A,'','','',N)
  Else JWarn('assertion globale');
 If JElemOff and(LastItem<>NIL)Then LastItem^.Off:=True;
End;

Procedure JAddExtract(Kind:Byte;Const A,B,C,D:String;N:LongInt);
Begin
 LastItem:=NIL;
 If JTargetLevel=okSampler Then AddItem(JTargetStep^.Extracts,Kind,A,B,C,D,N)
                           Else JWarn('extracteur hors echantillonneur');
 If JElemOff and(LastItem<>NIL)Then LastItem^.Off:=True;
End;

Procedure JStartElement(Const Tag:String);
Var
 Ctx:Byte;
 TestName:String;
 G:Integer;
Begin
 JElem:=Tag;
 JElemOff:=XAttr('enabled')='false';
 JElemSkip:=False;
 JLst:=NIL;
 JElemOwner:=okOther;
 JStep:=NIL;
 JResetTemp;
 If JElemSkip Then Exit;
 TestName:=XAttr('testname');
 Ctx:=JContext;
 JTargetStep:=NIL;
 JTargetLevel:=okPlan;
 If Ctx=okSampler Then Begin
  If StepCount>0 Then JTargetStep:=Steps[StepCount];
  JTargetLevel:=okSampler;
 End
  Else
 If Ctx in[okGroup,okTx,okOnce]Then JTargetLevel:=okGroup;
 If Tag='TestPlan'Then Begin
  JElemOwner:=okPlan;
  If TestName<>''Then PlanName:=TestName;
 End
  Else
 If(Tag='ThreadGroup')or(Tag='SetupThreadGroup')or(Tag='PostThreadGroup')Then Begin
  JElemOwner:=okGroup;
  G:=NewGroup(TestName);
  If G>0 Then Begin
   Groups[G]^.Loops:=1;
   Groups[G]^.Disabled:=JElemOff;
  End;
 End
  Else
 If(Tag='HTTPSamplerProxy')or(Tag='HTTPSampler')or(Tag='HTTPSampler2')Then Begin
  JElemOwner:=okSampler;
  JStep:=NewStep(skHttp);
 End
  Else
 If Tag='TCPSampler'Then Begin
  JElemOwner:=okSampler;
  JStep:=NewStep(skTcp);
 End
  Else
 If Tag='SystemSampler'Then Begin
  JElemOwner:=okSampler;
  JStep:=NewStep(skExec);
 End
  Else
 If(Tag='TestAction')or(Tag='DebugSampler')Then Begin
  JElemOwner:=okSampler;
  JStep:=NewStep(skPause);
 End
  Else
 If Tag='TransactionController'Then Begin
  JElemOwner:=okTx;
  JStep:=NewStep(skTxBegin);
 End
  Else
 If(Tag='OnceOnlyController')or(Tag='IfController')or(Tag='LoopController')or
   (Tag='WhileController')or(Tag='GenericController')Then Begin
  JElemOwner:=okTx;
  If Tag='OnceOnlyController'Then JStep:=NewStep(skOnce) Else
  If Tag='IfController'Then JStep:=NewStep(skIf) Else
  If Tag='LoopController'Then JStep:=NewStep(skLoop) Else
  If Tag='WhileController'Then JStep:=NewStep(skWhile)
                          Else JStep:=NewStep(skSimple);
 End
  Else
 If(Tag='HeaderManager')or(Tag='CookieManager')or(Tag='ConfigTestElement')or
   (Tag='Arguments')or(Tag='CSVDataSet')or(Tag='ConstantTimer')or
   (Tag='UniformRandomTimer')or(Tag='GaussianRandomTimer')or
   (Tag='ConstantThroughputTimer')or(Tag='ResponseAssertion')or
   (Tag='DurationAssertion')or(Tag='SizeAssertion')or(Tag='BoundaryExtractor')or
   (Tag='RegexExtractor')or(Tag='JSONPostProcessor')Then Begin
  JElemOwner:=okConfig;
  If(Tag='CookieManager')and Not JElemOff Then UseCookies:=True;
  If Tag='CSVDataSet'Then Begin
   JCsv:=NewCsv;
   JCsv^.Disabled:=JElemOff;
   If JTargetLevel=okPlan Then JCsv^.Group:=0;
  End;
 End
  Else
 If Tag='ResultCollector'Then Begin
  JElemOwner:=okConfig;
  TestName:=XAttr('guiclass');
  If TestName='StatVisualizer'Then G:=lkAggregate Else
  If TestName='ViewResultsFullVisualizer'Then G:=lkTree Else
  If(TestName='GraphVisualizer')or(TestName='RespTimeGraphVisualizer')Then G:=lkGraph Else
  If TestName='SimpleDataWriter'Then G:=lkWriter
                                Else G:=lkSummary;
  JLst:=AddItem(Listeners,G,XAttr('testname'),'','','',0);
  JLst^.Off:=JElemOff;
  TestName:='';
 End
  Else
 If(Tag='Summariser')or(Tag='BackendListener')or
   (Tag='CacheManager')or(Tag='AuthManager')or(Tag='DNSCacheManager')Then JElemOwner:=okOther
  Else
 Begin
  JWarn(Tag);
  JElemOwner:=okOther;
 End;
 If(JStep<>NIL)Then Begin
  If TestName<>''Then JStep^.Name:=Copy(TestName,1,80);
  JStep^.Disabled:=JElemOff;
 End;
End;

Procedure JProp(Const PN,Value:String);
Var
 V:String;
Begin
 If JElemSkip Then Exit;
 V:=Value;
  { Arguments des echantillonneurs, en-tetes, variables }
 If(PN='Argument.name')or(PN='Header.name')Then Begin
  JArgName:=V;
  Exit;
 End;
 If(PN='Argument.value')or(PN='Header.value')Then Begin
  JArgValue:=V;
  Exit;
 End;
 If(JColl='Asserion.test_strings')or(JColl='Assertion.test_strings')Then Begin
  If JAStrCount<8 Then Begin
   Inc(JAStrCount);
   JAStr[JAStrCount]:=V;
  End;
  Exit;
 End;
 If JElem='TestPlan'Then Begin
  If PN='TestPlan.serialize_threadgroups'Then SerialGroups:=StrToBool(V,False) Else
  If PN='TestPlan.comments'Then PlanComment:=V;
 End
  Else
 If JElem='ResultCollector'Then Begin
  If JLst<>NIL Then Begin
   If PN='filename'Then SetPStr(JLst^.B,V) Else
   If(PN='TestPlan.comments')and(V='PMETER|HTML')Then JLst^.Kind:=lkHtml;
  End;
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind in[skIf,skWhile,skLoop,skOnce,skSimple,skTxBegin])Then Begin
  If(PN='IfController.condition')or(PN='WhileController.condition')Then SetPStr(JStep^.Cond,V) Else
  If PN='LoopController.loops'Then JStep^.Size:=StrToLong(V,1) Else
  If PN='LoopController.continue_forever'Then Begin
   If StrToBool(V,False)and(JStep^.Size<=0)Then JStep^.Size:=-1;
  End;
 End
  Else
 If(JElemOwner=okGroup)and(GroupCount>0)Then With Groups[GroupCount]^ do Begin
  If PN='ThreadGroup.num_threads'Then Threads:=StrToLong(V,1) Else
  If PN='ThreadGroup.ramp_time'Then RampUp:=StrToLong(V,0) Else
  If PN='LoopController.loops'Then Begin
   Loops:=StrToLong(V,1);
   If Loops<0 Then Loops:=-1;
  End
   Else
  If PN='LoopController.continue_forever'Then Begin
   If StrToBool(V,False)and(Loops=0)Then Loops:=-1;
  End
   Else
  If PN='ThreadGroup.scheduler'Then JSched:=StrToBool(V,False) Else
  If PN='ThreadGroup.duration'Then JDuration:=StrToLong(V,0) Else
  If PN='ThreadGroup.delay'Then Delay:=StrToLong(V,0) Else
  If PN='ThreadGroup.on_sample_error'Then Begin
   If V='stopthread'Then OnError:=oeStopThread Else
   If(V='stoptest')or(V='stoptestnow')Then OnError:=oeStopTest Else
   If V='startnextloop'Then OnError:=oeNextLoop
                       Else OnError:=oeContinue;
  End;
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind=skHttp)Then Begin
  If PN='HTTPSampler.domain'Then JDomain:=V Else
  If PN='HTTPSampler.port'Then JPort:=V Else
  If PN='HTTPSampler.protocol'Then JProto:=V Else
  If PN='HTTPSampler.path'Then JPath:=V Else
  If PN='HTTPSampler.method'Then JStep^.Method:=UpStr(Copy(V,1,12)) Else
  If PN='HTTPSampler.follow_redirects'Then JStep^.Follow:=StrToBool(V,True) Else
  If PN='HTTPSampler.auto_redirects'Then Begin
   If StrToBool(V,False)Then JStep^.Follow:=True;
  End
   Else
  If PN='HTTPSampler.use_keepalive'Then JStep^.KeepAlive:=StrToBool(V,True) Else
  If PN='HTTPSampler.connect_timeout'Then JStep^.ConnTimeout:=StrToLong(V,0) Else
  If PN='HTTPSampler.response_timeout'Then JStep^.Timeout:=StrToLong(V,0) Else
  If PN='HTTPSampler.postBodyRaw'Then JBodyRaw:=StrToBool(V,False);
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind=skTcp)Then Begin
  If PN='TCPSampler.server'Then JDomain:=V Else
  If PN='TCPSampler.port'Then JPort:=V Else
  If PN='TCPSampler.request'Then SetPStr(JStep^.Params,V) Else
  If(PN='TestPlan.comments')and(FieldOf(V,'|',1)='PMETER')and(FieldOf(V,'|',2)='EXPECT')Then
   SetPStr(JStep^.Expect,Copy(V,15,255)) Else
  If PN='TCPSampler.timeout'Then JStep^.Timeout:=StrToLong(V,0);
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind=skExec)Then Begin
  If PN='SystemSampler.command'Then SetPStr(JStep^.Url,V) Else
  If PN='SystemSampler.expectedReturnCode'Then JStep^.ExitCode:=StrToLong(V,0) Else
  If PN='SystemSampler.checkReturnCode'Then Begin
   If Not StrToBool(V,False)Then JStep^.ExitCode:=-1;
  End;
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind=skPause)Then Begin
  If PN='ActionProcessor.duration'Then JStep^.Size:=StrToLong(V,0) Else
  If(PN='TestPlan.comments')and(FieldOf(V,'|',1)='PMETER')Then Begin
   If FieldOf(V,'|',2)='DNS'Then Begin
    JStep^.Kind:=skDns;
    SetPStr(JStep^.Url,Copy(V,12,255));
   End
    Else
   If FieldOf(V,'|',2)='FILE'Then Begin
    JStep^.Kind:=skFile;
    SetPStr(JStep^.Expect,FieldOf(V,'|',3));
    JStep^.Size:=StrToLong(FieldOf(V,'|',4),0);
    SetPStr(JStep^.Url,FieldOf(V,'|',5));
   End;
  End;
 End
  Else
 If JElem='ConfigTestElement'Then Begin
  If PN='HTTPSampler.domain'Then JDomain:=V Else
  If PN='HTTPSampler.port'Then JPort:=V Else
  If PN='HTTPSampler.protocol'Then JProto:=V Else
  If PN='HTTPSampler.connect_timeout'Then DefConnTimeout:=StrToLong(V,DefConnTimeout) Else
  If PN='HTTPSampler.response_timeout'Then DefTimeout:=StrToLong(V,DefTimeout);
 End
  Else
 If(JElem='CSVDataSet')and(JCsv<>NIL)Then Begin
  If PN='filename'Then JCsv^.FileName:=V Else
  If PN='variableNames'Then JCsv^.Names:=V Else
  If PN='delimiter'Then Begin
   If V='\t'Then JCsv^.Delim:=#9 Else
   If V<>''Then JCsv^.Delim:=V[1];
  End
   Else
  If PN='recycle'Then JCsv^.Recycle:=StrToBool(V,True) Else
  If PN='stopThread'Then JCsv^.StopThread:=StrToBool(V,False);
 End
  Else
 If PN='ConstantTimer.delay'Then JTimerDelay:=StrToLong(V,0) Else
 If PN='RandomTimer.range'Then JTimerRange:=Trunc(StrToRealDef(V,0)) Else
 If PN='throughput'Then JThroughput:=StrToRealDef(V,0) Else
 If PN='Assertion.test_field'Then JAField:=V Else
 If PN='Assertion.test_type'Then JAType:=StrToLong(V,2) Else
 If PN='DurationAssertion.duration'Then JSize:=StrToLong(V,0) Else
 If PN='SizeAssertion.size'Then JSize:=StrToLong(V,0) Else
 If PN='SizeAssertion.operator'Then JSizeOp:=StrToLong(V,1) Else
 If(PN='BoundaryExtractor.refname')or(PN='RegexExtractor.refname')or
   (PN='JSONPostProcessor.referenceNames')Then JRefName:=FieldOf(V,';',1) Else
 If PN='BoundaryExtractor.lboundary'Then JLeft:=V Else
 If PN='BoundaryExtractor.rboundary'Then JRight:=V Else
 If PN='RegexExtractor.regex'Then RegexToBoundary(V,JLeft,JRight) Else
 If PN='JSONPostProcessor.jsonPathExprs'Then Begin
  JLeft:=FieldOf(V,';',1);
  While(JLeft<>'')and(JLeft[1]in['$','.'])do Delete(JLeft,1,1);
  While Pos('.',JLeft)>0 do Delete(JLeft,1,Pos('.',JLeft));
 End
  Else
 If(PN='BoundaryExtractor.match_number')or(PN='RegexExtractor.match_number')or
   (PN='JSONPostProcessor.match_numbers')Then JMatch:=StrToLong(FieldOf(V,';',1),1) Else
 If(PN='BoundaryExtractor.default')or(PN='RegexExtractor.default')or
   (PN='JSONPostProcessor.defaultValues')Then JDefault:=FieldOf(V,';',1) Else
 If(PN='RegexExtractor.useHeaders')or(PN='BoundaryExtractor.useHeaders')Then
  JUseHeaders:=(V='true');
End;

 { Fin d'un elementProp : arguments, en-tetes, variables }
Procedure JEndElementProp;
Begin
 If JElemSkip Then Exit;
 If(JElemType='Header')Then Begin
  If JTargetLevel=okSampler Then AddItem(JTargetStep^.Headers,ikHeader,JArgName+': '+JArgValue,'','','',0) Else
  If(JTargetLevel=okGroup)and(GroupCount>0)Then
   AddItem(Groups[GroupCount]^.Headers,ikHeader,JArgName+': '+JArgValue,'','','',0)
  Else AddItem(GlobalHeaders,ikHeader,JArgName+': '+JArgValue,'','','',0);
  If JElemOff Then LastItem^.Off:=True;
 End
  Else
 If(JElemType='HTTPArgument')or(JElemType='Argument')Then Begin
  If(JStep<>NIL)and(JStep^.Kind=skHttp)Then Begin
   If JArgCount<MaxJArgs Then Begin
    Inc(JArgCount);
    JArgN[JArgCount]:=NewPStr(JArgName);
    JArgV[JArgCount]:=NewPStr(JArgValue);
   End;
  End
   Else
  If(JStep<>NIL)and(JStep^.Kind=skExec)Then Begin
   If PS(JStep^.Params)=''Then SetPStr(JStep^.Params,JArgValue)
                         Else SetPStr(JStep^.Params,PS(JStep^.Params)+' '+JArgValue);
  End
   Else
  If(JElem='TestPlan')or(JElem='Arguments')Then Begin
   If JArgName<>''Then SetGlobalVar(JArgName,JArgValue);
  End;
 End;
 JArgName:='';
 JArgValue:='';
End;

Function JUrlOf(Const Proto,Domain,Port,Path:String):String;
Var
 U,P:String;
Begin
 P:=Proto;
 If P=''Then P:='http';
 If Domain=''Then U:=Path
  Else
 Begin
  U:=P+'://'+Domain;
  If(Port<>'')and Not((P='http')and(Port='80'))and Not((P='https')and(Port='443'))Then
   U:=U+':'+Port;
  If(Path<>'')and(Path[1]<>'/')Then U:=U+'/';
  U:=U+Path;
 End;
 If U=''Then U:='/';
 JUrlOf:=U;
End;

Procedure JEndTestElement;
Var
 I:Integer;
 K:Byte;
 Neg:Boolean;
Begin
 If JElemSkip Then Begin
  JPendOwner:=okOther;
  JPendSkip:=True;
  Exit;
 End;
 JPendOwner:=JElemOwner;
 JPendSkip:=False;
 If(JStep<>NIL)and(JStep^.Kind=skHttp)Then Begin
  SetPStr(JStep^.Url,JUrlOf(JProto,JDomain,JPort,JPath));
  If JBodyRaw and(JArgCount>0)Then SetPStr(JStep^.Body,PS(JArgV[1]))
   Else
  For I:=1 to JArgCount do AddItem(JStep^.ParamList,ikParam,PS(JArgN[I]),PS(JArgV[I]),'','',0);
 End
  Else
 If(JStep<>NIL)and(JStep^.Kind=skTcp)Then Begin
  If JPort<>''Then SetPStr(JStep^.Url,JDomain+':'+JPort)
              Else SetPStr(JStep^.Url,JDomain);
 End
  Else
 If(JElemOwner=okGroup)and(GroupCount>0)Then Begin
  If JSched Then Groups[GroupCount]^.Duration:=JDuration
            Else Groups[GroupCount]^.Duration:=0;
  If(Groups[GroupCount]^.Loops=-1)and(Groups[GroupCount]^.Duration=0)Then
   WriteLn(Cons,'Avertissement : groupe "',Groups[GroupCount]^.Name,'" en boucle infinie.');
 End
  Else
 If(JElem='ConfigTestElement')and Not JElemOff Then Begin
  If JDomain<>''Then BaseUrl:=JUrlOf(JProto,JDomain,JPort,'');
  If(BaseUrl<>'')and(BaseUrl[Length(BaseUrl)]='/')Then Delete(BaseUrl,Length(BaseUrl),1);
 End
  Else
 If(JElem='ConstantTimer')or(JElem='UniformRandomTimer')or(JElem='GaussianRandomTimer')Then Begin
  If JElem='ConstantTimer'Then K:=tkConstant Else
  If JElem='UniformRandomTimer'Then K:=tkUniform
                               Else K:=tkGaussian;
  If JElemOff Then K:=K or tkOff;
  If JTargetLevel=okSampler Then Begin
   JTargetStep^.TimerKind:=K;
   JTargetStep^.TimerDelay:=JTimerDelay;
   JTargetStep^.TimerRange:=JTimerRange;
  End
   Else
  If GroupCount>0 Then Begin
   Groups[GroupCount]^.TimerKind:=K;
   Groups[GroupCount]^.TimerDelay:=JTimerDelay;
   Groups[GroupCount]^.TimerRange:=JTimerRange;
  End;
 End
  Else
 If JElem='ConstantThroughputTimer'Then Begin
  If GroupCount>0 Then Begin
   Groups[GroupCount]^.Throughput:=JThroughput;
   If JElemOff Then Groups[GroupCount]^.Throughput:=-Abs(JThroughput);
  End;
 End
  Else
 If JElem='ResponseAssertion'Then Begin
  Neg:=(JAType and 4)<>0;
  For I:=1 to JAStrCount do Begin
   If(JAField='Assertion.response_code')Then Begin
    If Neg Then JAddAssert(akCodeIsNot,JAStr[I],0)
           Else JAddAssert(akCodeIs,JAStr[I],0);
   End
    Else
   If(JAField='Assertion.response_headers')Then Begin
    If Neg Then JAddAssert(akHeaderNotContains,JAStr[I],0)
           Else JAddAssert(akHeaderContains,JAStr[I],0);
   End
    Else
   If(JAType and 8)<>0 Then Begin
    If Neg Then JAddAssert(akBodyNotEquals,JAStr[I],0)
           Else JAddAssert(akBodyEquals,JAStr[I],0);
   End
    Else
   Begin
    If Neg Then JAddAssert(akBodyNotContains,JAStr[I],0)
           Else JAddAssert(akBodyContains,JAStr[I],0);
   End;
  End;
 End
  Else
 If JElem='DurationAssertion'Then JAddAssert(akMaxDuration,'',JSize) Else
 If JElem='SizeAssertion'Then Begin
  If JSizeOp in[3,5]Then JAddAssert(akMinSize,'',JSize) Else
  If JSizeOp in[4,6]Then JAddAssert(akMaxSize,'',JSize) Else
  If JSizeOp=1 Then Begin
   JAddAssert(akMinSize,'',JSize);
   JAddAssert(akMaxSize,'',JSize);
  End;
 End
  Else
 If(JElem='BoundaryExtractor')or(JElem='RegexExtractor')Then Begin
  If JUseHeaders Then JAddExtract(xkBoundary,JRefName,JLeft,JRight,JDefault,JMatch)
                 Else JAddExtract(xkBoundary,JRefName,JLeft,JRight,JDefault,JMatch);
 End
  Else
 If JElem='JSONPostProcessor'Then JAddExtract(xkJson,JRefName,JLeft,'',JDefault,1);
 JResetTemp;
 JElem:='';
 JStep:=NIL;
End;

Procedure JOnStart(Const Tag:String);
Var
 F:TJFrame;
Begin
 F.Tag:=Copy(Tag,1,40);
 F.IsHash:=Tag='hashTree';
 F.Owner:=okNone;
 F.Skip:=False;
 If F.IsHash Then Begin
  F.Owner:=JPendOwner;
  F.Skip:=JPendSkip;
  JPendOwner:=okNone;
  JPendSkip:=False;
 End
  Else
 If Tag='elementProp'Then Begin
  JElemType:=XAttr('elementType');
  JArgName:='';
  JArgValue:='';
  If(JElemType='LoopController')and(JElem<>'')Then JElemType:='';
 End
  Else
 If Tag='collectionProp'Then JColl:=XAttr('name') Else
 If(Tag='stringProp')or(Tag='intProp')or(Tag='longProp')or(Tag='boolProp')Then
  JPropName:=XAttr('name')
  Else
 If(Tag='doubleProp')or(Tag='floatProp')Then JDoubleName:='' Else
 If(Tag='name')or(Tag='value')or(Tag='savedValue')Then Begin
 End
  Else
 If(XAttr('testclass')<>'')and(Tag<>'jmeterTestPlan')Then JStartElement(Tag);
 If JDepth<MaxJFrames Then Begin
  Inc(JDepth);
  JFrames[JDepth]:=F;
 End;
End;

Procedure JOnEnd(Const Tag,Text:String);
Var
 T:String;
Begin
 T:=XmlDecode(Text);
 If JDepth>0 Then Begin
  If JFrames[JDepth].IsHash and(JFrames[JDepth].Owner=okTx)and Not JFrames[JDepth].Skip and
     Not JInSkip Then NewStep(skTxEnd);
  Dec(JDepth);
 End;
 If(Tag='stringProp')or(Tag='intProp')or(Tag='longProp')or(Tag='boolProp')Then JProp(JPropName,T) Else
 If(Tag='name')Then JDoubleName:=T Else
 If(Tag='value')and(JDoubleName<>'')Then JProp(JDoubleName,T) Else
 If Tag='elementProp'Then Begin
  JEndElementProp;
  JElemType:='';
 End
  Else
 If Tag='collectionProp'Then JColl:='' Else
 If(Tag=JElem)and(JElem<>'')Then JEndTestElement;
End;

Function LoadPlanJMX(Const FileName:String):Boolean;
Var
 C:Char;
 Text,Name,AN,AV:String;
 Quote:Char;
 SelfClose:Boolean;
 Prev1,Prev2:Char;
Begin
 LoadPlanJMX:=False;
 Assign(XF,FileName);
 {$I-}Reset(XF,1);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible d''ouvrir le plan JMeter ',FileName);
  Exit;
 End;
 XPos:=0;
 XLen:=0;
 XEof:=False;
 JDepth:=0;
 JPendOwner:=okNone;
 JPendSkip:=False;
 JElem:='';
 JElemType:='';
 JColl:='';
 JStep:=NIL;
 JArgCount:=0;
 JWarnList:='';
 UseCookies:=False;
 JResetTemp;
 Text:='';
 While XGetChar(C)do Begin
  If C<>'<'Then Begin
   If Length(Text)<255 Then Text:=Text+C;
   Continue;
  End;
  If Not XGetChar(C)Then Break;
  If C='?'Then Begin
   Prev1:=' ';
   While XGetChar(C)do Begin
    If(Prev1='?')and(C='>')Then Break;
    Prev1:=C;
   End;
  End
   Else
  If C='!'Then Begin
   Name:='';
   While(Length(Name)<7)and XGetChar(C)do Begin
    Name:=Name+C;
    If(Name='--')or(Name='[CDATA[')Then Break;
   End;
   Prev1:=' ';
   Prev2:=' ';
   If Name='[CDATA['Then Begin
    While XGetChar(C)do Begin
     If(Prev2=']')and(Prev1=']')and(C='>')Then Break;
     If(Prev2=']')and(Length(Text)<255)Then Text:=Text+Prev2;
     Prev2:=Prev1;
     Prev1:=C;
    End;
   End
    Else
   If Name='--'Then Begin
    While XGetChar(C)do Begin
     If(Prev2='-')and(Prev1='-')and(C='>')Then Break;
     Prev2:=Prev1;
     Prev1:=C;
    End;
   End
    Else
   While(C<>'>')and XGetChar(C)do;
  End
   Else
  If C='/'Then Begin
   Name:='';
   While XGetChar(C)and(C<>'>')do If C>' 'Then Name:=Name+C;
   JOnEnd(Name,Text);
   Text:='';
  End
   Else
  Begin
   Name:=C;
   SelfClose:=False;
   XAttrCount:=0;
   While XGetChar(C)and Not(C in[' ',#9,#13,#10,'/','>'])do Name:=Name+C;
    { Attributs }
   While Not(C='>')do Begin
    If C='/'Then SelfClose:=True Else
    If Not(C in[' ',#9,#13,#10])Then Begin
     AN:=C;
     While XGetChar(C)and Not(C in['=',' ','>','/'])do AN:=AN+C;
     While C=' 'do If Not XGetChar(C)Then Break;
     AV:='';
     If C='='Then Begin
      If Not XGetChar(C)Then Break;
      While C in[' ',#9]do If Not XGetChar(C)Then Break;
      If C in['"','''']Then Begin
       Quote:=C;
       While XGetChar(C)and(C<>Quote)do If Length(AV)<255 Then AV:=AV+C;
      End;
      If XAttrCount<10 Then Begin
       Inc(XAttrCount);
       XAttrN[XAttrCount]:=Copy(AN,1,40);
       XAttrV[XAttrCount]:=AV;
      End;
     End
      Else
     If C='>'Then Break
      Else
     If C='/'Then Begin
      SelfClose:=True;
     End;
    End;
    If C='>'Then Break;
    If Not XGetChar(C)Then Break;
   End;
   JOnStart(Name);
   Text:='';
   If SelfClose Then JOnEnd(Name,'');
  End;
 End;
 Close(XF);
 JResetTemp;
 If JWarnList<>''Then
  WriteLn(Cons,'Avertissement : elements JMeter non pris en charge (ignores) :',JWarnList);
 PlanFile:=FileName;
 PlanLoaded:=True;
 LoadPlanJMX:=True;
End;

Function LoadPlan(Const FileName:String):Boolean;
Var
 Ext:String;
 P:Integer;
Begin
 ClearPlan;
 Ext:='';
 P:=Length(FileName);
 While(P>0)and(FileName[P]<>'.')and(FileName[P]<>'\')and(FileName[P]<>'/')do Dec(P);
 If(P>0)and(FileName[P]='.')Then Ext:=UpStr(Copy(FileName,P,10));
 If Ext='.JMX'Then LoadPlan:=LoadPlanJMX(FileName)
              Else LoadPlan:=LoadPlanPMT(FileName);
End;

{ ====================================================================
  Exportation du plan vers Apache JMeter (.JMX)
  ==================================================================== }

Procedure SplitUrlText(Const U:String;Var Proto,Host,Port,Path:String);
Var
 S:String;
 P:Integer;
Begin
 Proto:='';
 Host:='';
 Port:='';
 Path:=U;
 P:=Pos('://',U);
 If P=0 Then Exit;
 Proto:=LoStr(Copy(U,1,P-1));
 S:=Copy(U,P+3,255);
 P:=Pos('/',S);
 If P>0 Then Begin
  Path:=Copy(S,P,255);
  S:=Copy(S,1,P-1);
 End
  Else
 Path:='/';
 P:=Pos(':',S);
 If P>0 Then Begin
  Host:=Copy(S,1,P-1);
  Port:=Copy(S,P+1,255);
 End
  Else
 Host:=S;
End;

Var
 JxF:Text; { global : OS2PC ecrit mal un Text local lu dans une routine imbriquee }

Function ExportJMX(Const FileName:String):Boolean;
Var
 G,I,Lvl,Wrap:Integer;
 S:PStep;
 P:PItem;
 C:PCsv;
 Proto,Host,Port,Path,A,B:String;
 ExpOff:Boolean;

 Procedure Ln(Const T:String);
 Begin
  WriteLn(JxF,PadR('',Lvl*2),T);
 End;

  { Element de test : ajoute l'attribut enabled }
 Function Tc(Const T:String):String;
 Var
  K:Integer;
  E:String;
 Begin
  If(Copy(T,1,12)<>'<elementProp')and(Pos(' testname="',T)>0)and(Copy(T,Length(T),1)='>')Then Begin
   If ExpOff Then E:=' enabled="false"'
             Else E:=' enabled="true"';
   If Copy(T,Length(T)-1,2)='/>'Then K:=Length(T)-1
                                Else K:=Length(T);
   Tc:=Copy(T,1,K-1)+E+Copy(T,K,2);
  End
   Else
  Tc:=T;
 End;

 Procedure SProp(Const N,V:String);
 Begin
  Ln('<stringProp name="'+N+'">'+HtmlEsc(V)+'</stringProp>');
 End;

 Procedure BProp(Const N:String;V:Boolean);
 Begin
  Ln('<boolProp name="'+N+'">'+BoolStr(V)+'</boolProp>');
 End;

 Procedure Open(Const T:String);
 Begin
  Ln(Tc(T));
  Inc(Lvl);
 End;

 Procedure Close_(Const T:String);
 Begin
  Dec(Lvl);
  Ln(T);
 End;

 Procedure HeaderMgr(L:PItem);
 Var
  Q:PItem;
 Begin
  If L=NIL Then Exit;
  ExpOff:=True;
  Q:=L;
  While Q<>NIL do Begin
   If Not Q^.Off Then ExpOff:=False;
   Q:=Q^.Next;
  End;
  Open('<HeaderManager guiclass="HeaderPanel" testclass="HeaderManager" testname="Gestionnaire d''en-tetes">');
  Open('<collectionProp name="HeaderManager.headers">');
  Q:=L;
  While Q<>NIL do Begin
   SplitAt(PS(Q^.A),':',A,B);
   Open('<elementProp name="" elementType="Header">');
   SProp('Header.name',Trim(A));
   SProp('Header.value',Trim(B));
   Close_('</elementProp>');
   Q:=Q^.Next;
  End;
  Close_('</collectionProp>');
  Close_('</HeaderManager>');
  Ln('<hashTree/>');
  ExpOff:=False;
 End;

 Procedure Timer(K:Byte;D,R:LongInt);
 Begin
  ExpOff:=(K and tkOff)<>0;
  K:=K and $7F;
  Case K of
   tkConstant:Begin
    Open('<ConstantTimer guiclass="ConstantTimerGui" testclass="ConstantTimer" testname="Minuterie constante">');
    SProp('ConstantTimer.delay',IStr(D));
    Close_('</ConstantTimer>');
    Ln('<hashTree/>');
   End;
   tkUniform,tkGaussian:Begin
    If K=tkUniform Then
     Open('<UniformRandomTimer guiclass="UniformRandomTimerGui" testclass="UniformRandomTimer" testname="Minuterie aleatoire uniforme">')
    Else
     Open('<GaussianRandomTimer guiclass="GaussianRandomTimerGui" testclass="GaussianRandomTimer" testname="Minuterie aleatoire gaussienne">');
    SProp('ConstantTimer.delay',IStr(D));
    SProp('RandomTimer.range',IStr(R));
    If K=tkUniform Then Close_('</UniformRandomTimer>')
                   Else Close_('</GaussianRandomTimer>');
    Ln('<hashTree/>');
   End;
  End;
  ExpOff:=False;
 End;

 Procedure WriteAsserts(L:PItem);
 Var
  Q:PItem;
  Field:String;
  Typ:Integer;
 Begin
  Q:=L;
  While Q<>NIL do Begin
   ExpOff:=Q^.Off;
   If Q^.Kind in[akBodyContains,akBodyNotContains,akBodyEquals,akBodyNotEquals,
                 akHeaderContains,akHeaderNotContains,akCodeIs,akCodeIsNot]Then Begin
    Field:='Assertion.response_data';
    Typ:=16;
    Case Q^.Kind of
     akBodyNotContains:Typ:=20;
     akBodyEquals:Typ:=8;
     akBodyNotEquals:Typ:=12;
     akHeaderContains:Field:='Assertion.response_headers';
     akHeaderNotContains:Begin
      Field:='Assertion.response_headers';
      Typ:=20;
     End;
     akCodeIs:Typ:=8;
     akCodeIsNot:Typ:=12;
    End;
    If Q^.Kind in[akCodeIs,akCodeIsNot]Then Field:='Assertion.response_code';
    Open('<ResponseAssertion guiclass="AssertionGui" testclass="ResponseAssertion" testname="Assertion de reponse">');
    Open('<collectionProp name="Asserion.test_strings">');
    SProp('0',PS(Q^.A));
    Close_('</collectionProp>');
    SProp('Assertion.custom_message','');
    SProp('Assertion.test_field',Field);
    BProp('Assertion.assume_success',False);
    Ln('<intProp name="Assertion.test_type">'+IStr(Typ)+'</intProp>');
    Close_('</ResponseAssertion>');
    Ln('<hashTree/>');
   End
    Else
   If Q^.Kind=akMaxDuration Then Begin
    Open('<DurationAssertion guiclass="DurationAssertionGui" testclass="DurationAssertion" testname="Assertion de duree">');
    SProp('DurationAssertion.duration',IStr(Q^.N));
    Close_('</DurationAssertion>');
    Ln('<hashTree/>');
   End
    Else
   If Q^.Kind in[akMinSize,akMaxSize]Then Begin
    Open('<SizeAssertion guiclass="SizeAssertionGui" testclass="SizeAssertion" testname="Assertion de taille">');
    SProp('Assertion.test_field','SizeAssertion.response_network_size');
    SProp('SizeAssertion.size',IStr(Q^.N));
    If Q^.Kind=akMinSize Then Ln('<intProp name="SizeAssertion.operator">5</intProp>')
                         Else Ln('<intProp name="SizeAssertion.operator">6</intProp>');
    Close_('</SizeAssertion>');
    Ln('<hashTree/>');
   End
    Else
   If Q^.Kind=xkBoundary Then Begin
    Open('<BoundaryExtractor guiclass="BoundaryExtractorGui" testclass="BoundaryExtractor" testname="Extracteur">');
    SProp('BoundaryExtractor.useHeaders','false');
    SProp('BoundaryExtractor.refname',PS(Q^.A));
    SProp('BoundaryExtractor.lboundary',PS(Q^.B));
    SProp('BoundaryExtractor.rboundary',PS(Q^.C));
    SProp('BoundaryExtractor.default',PS(Q^.D));
    SProp('BoundaryExtractor.match_number',IStr(Q^.N));
    Close_('</BoundaryExtractor>');
    Ln('<hashTree/>');
   End
    Else
   If Q^.Kind=xkJson Then Begin
    Open('<JSONPostProcessor guiclass="JSONPostProcessorGui" testclass="JSONPostProcessor" testname="Extracteur JSON">');
    SProp('JSONPostProcessor.referenceNames',PS(Q^.A));
    SProp('JSONPostProcessor.jsonPathExprs','$..'+PS(Q^.B));
    SProp('JSONPostProcessor.match_numbers','1');
    SProp('JSONPostProcessor.defaultValues',PS(Q^.D));
    Close_('</JSONPostProcessor>');
    Ln('<hashTree/>');
   End
    Else
   If Q^.Kind=xkHeader Then Begin
    Open('<RegexExtractor guiclass="RegexExtractorGui" testclass="RegexExtractor" testname="Extracteur d''en-tete">');
    SProp('RegexExtractor.useHeaders','true');
    SProp('RegexExtractor.refname',PS(Q^.A));
    SProp('RegexExtractor.regex',PS(Q^.B)+': (.+)');
    SProp('RegexExtractor.template','$1$');
    SProp('RegexExtractor.default',PS(Q^.D));
    SProp('RegexExtractor.match_number','1');
    Close_('</RegexExtractor>');
    Ln('<hashTree/>');
   End;
   Q:=Q^.Next;
  End;
  ExpOff:=False;
 End;

 Procedure CsvConfigs(Grp:Integer);
 Begin
  C:=CsvList;
  While C<>NIL do Begin
   If C^.Group=Grp Then Begin
    ExpOff:=C^.Disabled;
    Open('<CSVDataSet guiclass="TestBeanGUI" testclass="CSVDataSet" testname="Donnees CSV">');
    SProp('filename',C^.FileName);
    SProp('fileEncoding','');
    SProp('variableNames',C^.Names);
    BProp('ignoreFirstLine',False);
    If C^.Delim=#9 Then SProp('delimiter','\t')
                   Else SProp('delimiter',C^.Delim);
    BProp('quotedData',False);
    BProp('recycle',C^.Recycle);
    BProp('stopThread',C^.StopThread);
    SProp('shareMode','shareMode.all');
    Close_('</CSVDataSet>');
    Ln('<hashTree/>');
    ExpOff:=False;
   End;
   C:=C^.Next;
  End;
 End;

Begin
 ExportJMX:=False;
 Assign(JxF,FileName);
 {$I-}Rewrite(JxF);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible de creer ',FileName);
  Exit;
 End;
 Lvl:=0;
 ExpOff:=False;
 Ln('<?xml version="1.0" encoding="UTF-8"?>');
 Open('<jmeterTestPlan version="1.2" properties="5.0" jmeter="5.6.3">');
 Open('<hashTree>');
 Open('<TestPlan guiclass="TestPlanGui" testclass="TestPlan" testname="'+HtmlEsc(PlanName)+'">');
 SProp('TestPlan.comments',PlanComment);
 BProp('TestPlan.functional_mode',False);
 BProp('TestPlan.serialize_threadgroups',SerialGroups);
 Open('<elementProp name="TestPlan.user_defined_variables" elementType="Arguments" guiclass="ArgumentsPanel" testclass="Arguments" testname="Variables">');
 Open('<collectionProp name="Arguments.arguments">');
 For I:=1 to VarCount do If VarUser[I]Then Begin
  Open('<elementProp name="'+HtmlEsc(VarNames[I])+'" elementType="Argument">');
  SProp('Argument.name',VarNames[I]);
  SProp('Argument.value',PS(VarDefs[I]));
  SProp('Argument.metadata','=');
  Close_('</elementProp>');
 End;
 Close_('</collectionProp>');
 Close_('</elementProp>');
 Close_('</TestPlan>');
 Open('<hashTree>');
 HeaderMgr(GlobalHeaders);
 If UseCookies Then Begin
  Open('<CookieManager guiclass="CookiePanel" testclass="CookieManager" testname="Gestionnaire de temoins">');
  Ln('<collectionProp name="CookieManager.cookies"/>');
  BProp('CookieManager.clearEachIteration',False);
  Close_('</CookieManager>');
  Ln('<hashTree/>');
 End;
 If BaseUrl<>''Then Begin
  SplitUrlText(BaseUrl,Proto,Host,Port,Path);
  Open('<ConfigTestElement guiclass="HttpDefaultsGui" testclass="ConfigTestElement" testname="Valeurs par defaut HTTP">');
  Open('<elementProp name="HTTPsampler.Arguments" elementType="Arguments" guiclass="HTTPArgumentsPanel" testclass="Arguments" testname="Variables">');
  Ln('<collectionProp name="Arguments.arguments"/>');
  Close_('</elementProp>');
  SProp('HTTPSampler.domain',Host);
  SProp('HTTPSampler.port',Port);
  SProp('HTTPSampler.protocol',Proto);
  SProp('HTTPSampler.connect_timeout',IStr(DefConnTimeout));
  SProp('HTTPSampler.response_timeout',IStr(DefTimeout));
  Close_('</ConfigTestElement>');
  Ln('<hashTree/>');
 End;
 CsvConfigs(0);
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  MatchBlocks(G,False);
  ExpOff:=Disabled;
  Open('<ThreadGroup guiclass="ThreadGroupGui" testclass="ThreadGroup" testname="'+HtmlEsc(Name)+'">');
  Case OnError of
   oeStopThread:SProp('ThreadGroup.on_sample_error','stopthread');
   oeStopTest:SProp('ThreadGroup.on_sample_error','stoptest');
   oeNextLoop:SProp('ThreadGroup.on_sample_error','startnextloop');
   Else SProp('ThreadGroup.on_sample_error','continue');
  End;
  Open('<elementProp name="ThreadGroup.main_controller" elementType="LoopController" guiclass="LoopControlPanel" testclass="LoopController" testname="Boucle">');
  BProp('LoopController.continue_forever',False);
  SProp('LoopController.loops',IStr(Loops));
  Close_('</elementProp>');
  SProp('ThreadGroup.num_threads',IStr(Threads));
  SProp('ThreadGroup.ramp_time',IStr(RampUp));
  BProp('ThreadGroup.scheduler',Duration>0);
  If Duration>0 Then SProp('ThreadGroup.duration',IStr(Duration))
                Else SProp('ThreadGroup.duration','');
  If Delay>0 Then SProp('ThreadGroup.delay',IStr(Delay))
             Else SProp('ThreadGroup.delay','');
  Close_('</ThreadGroup>');
  ExpOff:=False;
  Open('<hashTree>');
  HeaderMgr(Headers);
  Timer(TimerKind,TimerDelay,TimerRange);
  If Throughput<>0 Then Begin
   ExpOff:=Throughput<0;
   Open('<ConstantThroughputTimer guiclass="TestBeanGUI" testclass="ConstantThroughputTimer" testname="Debit constant">');
   Ln('<intProp name="calcMode">2</intProp>');
   Open('<doubleProp>');
   Ln('<name>throughput</name>');
   Ln('<value>'+RStr(Abs(Throughput),1)+'</value>');
   Ln('<savedValue>0.0</savedValue>');
   Close_('</doubleProp>');
   Close_('</ConstantThroughputTimer>');
   Ln('<hashTree/>');
   ExpOff:=False;
  End;
  WriteAsserts(Asserts);
  CsvConfigs(G);
  For I:=FirstStep to LastStep do Begin
   S:=Steps[I];
   ExpOff:=S^.Disabled;
   If IsBlockEnd(S^.Kind)Then Begin
    Close_('</hashTree>');
    Continue;
   End;
   If IsBlockBegin(S^.Kind)Then Begin
    Case S^.Kind of
     skTxBegin:Begin
      Open('<TransactionController guiclass="TransactionControllerGui" testclass="TransactionController" testname="'+
           HtmlEsc(S^.Name)+'">');
      BProp('TransactionController.includeTimers',False);
      Close_('</TransactionController>');
     End;
     skOnce:Begin
      Open('<OnceOnlyController guiclass="OnceOnlyControllerGui" testclass="OnceOnlyController" testname="'+
           HtmlEsc(S^.Name)+'"/>');
      Dec(Lvl);
     End;
     skIf:Begin
      Open('<IfController guiclass="IfControllerPanel" testclass="IfController" testname="'+HtmlEsc(S^.Name)+'">');
      SProp('IfController.condition',PS(S^.Cond));
      BProp('IfController.evaluateAll',False);
      BProp('IfController.useExpression',False);
      Close_('</IfController>');
     End;
     skLoop:Begin
      Open('<LoopController guiclass="LoopControlPanel" testclass="LoopController" testname="'+HtmlEsc(S^.Name)+'">');
      BProp('LoopController.continue_forever',S^.Size<0);
      SProp('LoopController.loops',IStr(S^.Size));
      Close_('</LoopController>');
     End;
     skWhile:Begin
      Open('<WhileController guiclass="WhileControllerGui" testclass="WhileController" testname="'+HtmlEsc(S^.Name)+'">');
      SProp('WhileController.condition',PS(S^.Cond));
      Close_('</WhileController>');
     End;
     Else Begin
      Open('<GenericController guiclass="LogicControllerGui" testclass="GenericController" testname="'+
           HtmlEsc(S^.Name)+'"/>');
      Dec(Lvl);
     End;
    End;
    ExpOff:=False;
    Open('<hashTree>');
    Continue;
   End;
    { Echantillonneur execute une seule fois ou sous condition : il est
      place dans un controleur Une seule fois ou Si }
   Wrap:=0;
   If S^.Once Then Begin
    ExpOff:=False;
    Open('<OnceOnlyController guiclass="OnceOnlyControllerGui" testclass="OnceOnlyController" testname="Une seule fois"/>');
    Dec(Lvl);
    Open('<hashTree>');
    Inc(Wrap);
   End;
   If PS(S^.Cond)<>''Then Begin
    ExpOff:=False;
    Open('<IfController guiclass="IfControllerPanel" testclass="IfController" testname="Si">');
    SProp('IfController.condition',PS(S^.Cond));
    BProp('IfController.evaluateAll',False);
    Close_('</IfController>');
    Open('<hashTree>');
    Inc(Wrap);
   End;
   ExpOff:=S^.Disabled;
   Case S^.Kind of
    skHttp:Begin
     SplitUrlText(PS(S^.Url),Proto,Host,Port,Path);
     Open('<HTTPSamplerProxy guiclass="HttpTestSampleGui" testclass="HTTPSamplerProxy" testname="'+
          HtmlEsc(S^.Name)+'">');
     If PS(S^.Body)<>''Then Begin
      BProp('HTTPSampler.postBodyRaw',True);
      Open('<elementProp name="HTTPsampler.Arguments" elementType="Arguments">');
      Open('<collectionProp name="Arguments.arguments">');
      Open('<elementProp name="" elementType="HTTPArgument">');
      BProp('HTTPArgument.always_encode',False);
      SProp('Argument.value',PS(S^.Body));
      SProp('Argument.metadata','=');
      Close_('</elementProp>');
      Close_('</collectionProp>');
      Close_('</elementProp>');
     End
      Else
     Begin
      Open('<elementProp name="HTTPsampler.Arguments" elementType="Arguments" guiclass="HTTPArgumentsPanel" testclass="Arguments" testname="Variables">');
      Open('<collectionProp name="Arguments.arguments">');
      P:=S^.ParamList;
      While P<>NIL do Begin
       Open('<elementProp name="'+HtmlEsc(PS(P^.A))+'" elementType="HTTPArgument">');
       BProp('HTTPArgument.always_encode',True);
       SProp('Argument.value',PS(P^.B));
       SProp('Argument.metadata','=');
       BProp('HTTPArgument.use_equals',True);
       SProp('Argument.name',PS(P^.A));
       Close_('</elementProp>');
       P:=P^.Next;
      End;
      Close_('</collectionProp>');
      Close_('</elementProp>');
     End;
     SProp('HTTPSampler.domain',Host);
     SProp('HTTPSampler.port',Port);
     SProp('HTTPSampler.protocol',Proto);
     SProp('HTTPSampler.path',Path);
     SProp('HTTPSampler.method',S^.Method);
     BProp('HTTPSampler.follow_redirects',S^.Follow);
     BProp('HTTPSampler.auto_redirects',False);
     BProp('HTTPSampler.use_keepalive',S^.KeepAlive);
     BProp('HTTPSampler.DO_MULTIPART_POST',False);
     If S^.ConnTimeout>0 Then SProp('HTTPSampler.connect_timeout',IStr(S^.ConnTimeout))
                         Else SProp('HTTPSampler.connect_timeout','');
     If S^.Timeout>0 Then SProp('HTTPSampler.response_timeout',IStr(S^.Timeout))
                     Else SProp('HTTPSampler.response_timeout','');
     Close_('</HTTPSamplerProxy>');
    End;
    skTcp:Begin
     SplitAt(PS(S^.Url),':',Host,Port);
     Open('<TCPSampler guiclass="TCPSamplerGui" testclass="TCPSampler" testname="'+HtmlEsc(S^.Name)+'">');
     SProp('TCPSampler.server',Host);
     BProp('TCPSampler.reUseConnection',False);
     SProp('TCPSampler.port',Port);
     BProp('TCPSampler.nodelay',True);
     SProp('TCPSampler.timeout',IStr(S^.Timeout));
     SProp('TCPSampler.request',PS(S^.Params));
     BProp('TCPSampler.closeConnection',True);
     If PS(S^.Expect)<>''Then SProp('TestPlan.comments','PMETER|EXPECT|'+PS(S^.Expect));
     Close_('</TCPSampler>');
    End;
    skExec:Begin
     Open('<SystemSampler guiclass="SystemSamplerGui" testclass="SystemSampler" testname="'+HtmlEsc(S^.Name)+'">');
     BProp('SystemSampler.checkReturnCode',S^.ExitCode>=0);
     SProp('SystemSampler.expectedReturnCode',IStr(MaxL(S^.ExitCode,0)));
     SProp('SystemSampler.command',PS(S^.Url));
     Open('<elementProp name="SystemSampler.arguments" elementType="Arguments" guiclass="ArgumentsPanel" testclass="Arguments" testname="Variables">');
     Open('<collectionProp name="Arguments.arguments">');
     If PS(S^.Params)<>''Then Begin
      Open('<elementProp name="" elementType="Argument">');
      SProp('Argument.name','');
      SProp('Argument.value',PS(S^.Params));
      SProp('Argument.metadata','=');
      Close_('</elementProp>');
     End;
     Close_('</collectionProp>');
     Close_('</elementProp>');
     Close_('</SystemSampler>');
    End;
    skPause:Begin
     Open('<TestAction guiclass="TestActionGui" testclass="TestAction" testname="Pause">');
     Ln('<intProp name="ActionProcessor.action">1</intProp>');
     Ln('<intProp name="ActionProcessor.target">0</intProp>');
     SProp('ActionProcessor.duration',IStr(S^.Size));
     Close_('</TestAction>');
    End;
    Else Begin
      { Pas d'equivalent natif dans JMeter : echantillonneur de debogage
        dont le commentaire permet a PMETER de reconstruire l'element }
     Open('<DebugSampler guiclass="TestBeanGUI" testclass="DebugSampler" testname="'+HtmlEsc(S^.Name)+'">');
     BProp('displayJMeterProperties',False);
     BProp('displayJMeterVariables',True);
     BProp('displaySystemProperties',False);
     If S^.Kind=skDns Then SProp('TestPlan.comments','PMETER|DNS|'+PS(S^.Url)) Else
     If S^.Kind=skFile Then SProp('TestPlan.comments','PMETER|FILE|'+PS(S^.Expect)+'|'+IStr(S^.Size)+'|'+PS(S^.Url));
     Close_('</DebugSampler>');
    End;
   End;
   ExpOff:=False;
   Open('<hashTree>');
   HeaderMgr(S^.Headers);
   Timer(S^.TimerKind,S^.TimerDelay,S^.TimerRange);
   WriteAsserts(S^.Asserts);
   WriteAsserts(S^.Extracts);
   Close_('</hashTree>');
   While Wrap>0 do Begin
    Close_('</hashTree>');
    Dec(Wrap);
   End;
  End;
  Close_('</hashTree>');
 End;
  { Recepteurs }
 P:=Listeners;
 While P<>NIL do Begin
  ExpOff:=P^.Off;
  Case P^.Kind of
   lkAggregate:A:='StatVisualizer';
   lkTree:A:='ViewResultsFullVisualizer';
   lkGraph:A:='GraphVisualizer';
   lkWriter:A:='SimpleDataWriter';
   Else A:='SummaryReport';
  End;
  Open('<ResultCollector guiclass="'+A+'" testclass="ResultCollector" testname="'+HtmlEsc(PS(P^.A))+'">');
  BProp('ResultCollector.error_logging',False);
  Open('<objProp>');
  Ln('<name>saveConfig</name>');
  Open('<value class="SampleSaveConfiguration">');
  Ln('<time>true</time>');
  Ln('<latency>true</latency>');
  Ln('<timestamp>true</timestamp>');
  Ln('<success>true</success>');
  Ln('<label>true</label>');
  Ln('<code>true</code>');
  Ln('<message>true</message>');
  Ln('<threadName>true</threadName>');
  Ln('<dataType>true</dataType>');
  Ln('<encoding>false</encoding>');
  Ln('<assertions>true</assertions>');
  Ln('<subresults>true</subresults>');
  Ln('<responseData>false</responseData>');
  Ln('<samplerData>false</samplerData>');
  Ln('<xml>false</xml>');
  Ln('<fieldNames>true</fieldNames>');
  Ln('<responseHeaders>false</responseHeaders>');
  Ln('<requestHeaders>false</requestHeaders>');
  Ln('<responseDataOnError>false</responseDataOnError>');
  Ln('<saveAssertionResultsFailureMessage>true</saveAssertionResultsFailureMessage>');
  Ln('<assertionsResultsToSave>0</assertionsResultsToSave>');
  Ln('<bytes>true</bytes>');
  Ln('<sentBytes>true</sentBytes>');
  Ln('<url>true</url>');
  Ln('<threadCounts>true</threadCounts>');
  Ln('<idleTime>true</idleTime>');
  Ln('<connectTime>true</connectTime>');
  Close_('</value>');
  Close_('</objProp>');
  SProp('filename',PS(P^.B));
  If P^.Kind=lkHtml Then SProp('TestPlan.comments','PMETER|HTML');
  Close_('</ResultCollector>');
  Ln('<hashTree/>');
  P:=P^.Next;
 End;
 ExpOff:=False;
 Close_('</hashTree>');
 Close_('</hashTree>');
 Close_('</jmeterTestPlan>');
 System.Close(JxF);
 ExportJMX:=True;
End;

{ ====================================================================
  Couche reseau : sockets TCP de TCPIP32.DLL (pile TCP/IP d'OS2-Zero),
  non bloquants (ioctl FIONBIO) et scrutes par select (select d'OS/2,
  ordinal 12 : tableau de sockets, delai en millisecondes), cache DNS
  (gethostbyname), TLS par TLS32.DLL (HTTPS, une connexion a la fois).
  Remarque : connect de TCPIP32 est toujours bloquant (il cede le
  processeur par DosSleep pendant l'attente) ; une connexion en cours
  retient donc les autres unites virtuelles jusqu'a son etablissement.
  ==================================================================== }

Const
 SOCEWOULDBLOCK=10035;

Function SockSockInit:LongInt;External 'TCPIP32' Name 'sock_init';
Function SockSocket(D,T,P:LongInt):LongInt;External 'TCPIP32' Name 'socket';
Function SockConnect(S,A,L:LongInt):LongInt;External 'TCPIP32' Name 'connect';
Function SockSend(S,B,L,F:LongInt):LongInt;External 'TCPIP32' Name 'send';
Function SockRecv(S,B,L,F:LongInt):LongInt;External 'TCPIP32' Name 'recv';
Function SockClose(S:LongInt):LongInt;External 'TCPIP32' Name 'soclose';
Function SockIoctl(S,C,A,L:LongInt):LongInt;External 'TCPIP32' Name 'ioctl';
Function SockErrno:LongInt;External 'TCPIP32' Name 'sock_errno';
Function SockSelect(PS,NR,NW,NE,Tmo:LongInt):LongInt;External 'TCPIP32' Name 'select';
Function SockGetHost(P:LongInt):LongInt;External 'TCPIP32' Name 'gethostbyname';
Function TlsOpen(S,PHost:LongInt):LongInt;External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H,B,L:LongInt):LongInt;External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H,B,L:LongInt):LongInt;External 'TLS32' Name 'TLSRECV';
Function TlsClose(H:LongInt):LongInt;External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B,Cb:LongInt):LongInt;External 'TLS32' Name 'TLSERROR';

Var
 PollS:Array[1..MaxVU+16] of TSock;
 PollE:Array[1..MaxVU+16] of Byte;    { 1 = lecture, 2 = ecriture }
 PollR:Array[1..MaxVU+16] of Byte;    { 1 = lecture, 2 = ecriture, 4 = erreur }
 PollV:Array[1..MaxVU+16] of LongInt; { Index de l'unite virtuelle }
 PollN:LongInt;
 PollArr:Array[0..2*(MaxVU+16)] of LongInt;  { Tableau de select }
 NetLastErr:LongInt;
 NetZ:Array[0..259] of Byte;

Function NetInit:Boolean;
Begin
 If NetReady Then Begin
  NetInit:=True;
  Exit;
 End;
 NetInit:=False;
 If SockSockInit<>0 Then Exit;
 NetReady:=True;
 DnsCount:=0;
 NetInit:=True;
End;

Function NetGetError:LongInt;
Begin
 NetGetError:=SockErrno;
End;

 { Nom d'exception a la maniere de JMeter et message en francais
   (codes SOCBASEERR + code BSD de TCPIP32) }
Procedure NetErrDesc(E:LongInt;Var Cls,Msg:String);
Begin
 Cls:='SocketException';
 Msg:='Erreur de communication (code '+IStr(E)+')';
 Case E of
  10061:Begin Cls:='ConnectException'; Msg:='Connexion refusee'; End;
  10060:Begin Cls:='ConnectException'; Msg:='Delai de connexion depasse'; End;
  10065,10051:Begin Cls:='NoRouteToHostException'; Msg:='Hote ou reseau inaccessible'; End;
  10054:Begin Cls:='SocketException'; Msg:='Connexion reinitialisee par le serveur'; End;
  10057:Begin Cls:='SocketException'; Msg:='Connexion fermee par le serveur'; End;
  10050:Begin Cls:='SocketException'; Msg:='Reseau non disponible (pilote ou adresse)'; End;
  10024,10055:Begin Cls:='SocketException'; Msg:='Trop de sockets ouverts (TCPIP32)'; End;
 End;
End;

Function IsDottedIP(Const S:String):Boolean;
Var
 I,Dots:Integer;
Begin
 Dots:=0;
 IsDottedIP:=False;
 If S=''Then Exit;
 For I:=1 to Length(S)do Begin
  If S[I]='.'Then Inc(Dots) Else
  If Not(S[I]in['0'..'9'])Then Exit;
 End;
 IsDottedIP:=Dots=3;
End;

Function NetPeekB(A:LongInt):LongInt;
Var
 P:^Byte;
Begin
 P:=Pointer(A);
 NetPeekB:=P^;
End;

Function NetPeekL(A:LongInt):LongInt;
Begin
 NetPeekL:=NetPeekB(A)or(NetPeekB(A+1)shl 8)or(NetPeekB(A+2)shl 16)or(NetPeekB(A+3)shl 24);
End;

 { Resolution DNS avec cache (UseCache=False pour l'echantillonneur DNS).
   Addr : les 4 octets de l'adresse dans l'ordre du reseau. }
Function NetResolve(Const Host:String;Var Addr:LongWord;UseCache:Boolean):Boolean;
Var
 I,K,N,H,L,A:LongInt;
 B:Array[0..3] of Byte;
 T:String;
Begin
 NetResolve:=False;
 If UseCache Then For I:=1 to DnsCount do If DnsName[I]=Host Then Begin
  Addr:=DnsAddr[I];
  NetResolve:=True;
  Exit;
 End;
 If IsDottedIP(Host)Then Begin
  T:=Host+'.';
  K:=0;
  N:=0;
  For I:=1 to Length(T)do If T[I]='.'Then Begin
   If K<4 Then B[K]:=N and 255;
   Inc(K);
   N:=0;
  End
   Else
  N:=N*10+Ord(T[I])-48;
 End
  Else
 Begin
  If LoStr(Host)='localhost'Then Begin
   B[0]:=127;B[1]:=0;B[2]:=0;B[3]:=1;
  End
   Else
  Begin
   If Not NetInit Then Exit;
   For I:=1 to Length(Host)do NetZ[I-1]:=Ord(Host[I]);
   NetZ[Length(Host)]:=0;
   H:=SockGetHost(LongInt(@NetZ));
   If H=0 Then Exit;
   L:=NetPeekL(H+16);          { h_addr_list }
   If L=0 Then Exit;
   A:=NetPeekL(L);
   If A=0 Then Exit;
   For I:=0 to 3 do B[I]:=NetPeekB(A+I);
  End;
 End;
 Move(B,Addr,4);
 If UseCache Then Begin
  If DnsCount<MaxDnsCache Then Inc(DnsCount);
  DnsName[DnsCount]:=Host;
  DnsAddr[DnsCount]:=Addr;
 End;
 NetResolve:=True;
End;

 { Ouverture d'un socket et connexion (bloquante dans TCPIP32), puis
   passage en mode non bloquant.
   Retourne 1 si connecte, 0 si en cours, -1 en cas d'erreur. }
Function NetOpen(Addr:LongWord;Port:Word;Var S:TSock):Integer;
Var
 SA:Array[0..15] of Byte;
 R,One:LongInt;
Begin
 NetOpen:=-1;
 FillChar(SA,SizeOf(SA),0);
 SA[0]:=16;
 SA[1]:=2;
 SA[2]:=Hi(Port);
 SA[3]:=Lo(Port);
 Move(Addr,SA[4],4);
 S:=SockSocket(2,1,0);
 If S<0 Then Begin
  NetLastErr:=NetGetError;
  S:=-1;
  Exit;
 End;
 R:=SockConnect(S,LongInt(@SA),16);
 If R<>0 Then Begin
  NetLastErr:=NetGetError;
  SockClose(S);
  S:=-1;
  Exit;
 End;
 One:=1;
 SockIoctl(S,$8004667E,LongInt(@One),4);
 NetOpen:=1;
End;

 { Resultat d'une connexion (connect de TCPIP32 est synchrone : 0) }
Function NetSockError(S:TSock):LongInt;
Begin
 NetSockError:=0;
End;

 { >=0 : octets envoyes ; -1 : reessayer ; -2 : erreur }
Function NetSend(S:TSock;Buf:Pointer;Len:LongInt):LongInt;
Var
 R:LongInt;
Begin
 R:=SockSend(S,LongInt(Buf),Len,0);
 If R<0 Then Begin
  NetLastErr:=NetGetError;
  If NetLastErr=SOCEWOULDBLOCK Then R:=-1
                               Else R:=-2;
 End;
 NetSend:=R;
End;

 { >0 : octets recus ; 0 : connexion fermee ; -1 : reessayer ; -2 : erreur }
Function NetRecv(S:TSock;Buf:Pointer;Len:LongInt):LongInt;
Var
 R:LongInt;
Begin
 R:=SockRecv(S,LongInt(Buf),Len,0);
 If R<0 Then Begin
  NetLastErr:=NetGetError;
  If NetLastErr=SOCEWOULDBLOCK Then R:=-1
                               Else R:=-2;
 End;
 NetRecv:=R;
End;

Procedure NetClose(Var S:TSock);
Begin
 If S=-1 Then Exit;
 SockClose(S);
 S:=-1;
End;

Procedure PollClear;
Begin
 PollN:=0;
End;

Procedure PollAdd(S:TSock;Ev:Byte;VIdx:LongInt);
Begin
 If PollN>=MaxVU+16 Then Exit;
 Inc(PollN);
 PollS[PollN]:=S;
 PollE[PollN]:=Ev;
 PollR[PollN]:=0;
 PollV[PollN]:=VIdx;
End;

 { Attente d'evenements sur les sockets inscrits (select d'OS/2 : les
   sockets a lire, puis ceux a ecrire ; ceux qui ne sont pas prets sont
   remplaces par -1). Le delai est coupe en tranches de 20 ms au plus
   pour que l'arret demande par l'interface soit vu rapidement. }
Function NetPoll(TimeoutMs:LongInt):LongInt;
Var
 I,NR,NW,R:LongInt;
Begin
 NetPoll:=0;
 If TimeoutMs<0 Then TimeoutMs:=0;
 If PollN=0 Then Begin
  SleepMs(TimeoutMs);
  Exit;
 End;
 NR:=0;
 For I:=1 to PollN do If(PollE[I]and 1)<>0 Then Begin
  PollArr[NR]:=PollS[I];
  Inc(NR);
 End;
 NW:=0;
 For I:=1 to PollN do If(PollE[I]and 2)<>0 Then Begin
  PollArr[NR+NW]:=PollS[I];
  Inc(NW);
 End;
 If TimeoutMs>20 Then TimeoutMs:=20;
 R:=SockSelect(LongInt(@PollArr),NR,NW,0,TimeoutMs);
 If TimeoutMs=0 Then EngineYield;
 If R<=0 Then Exit;
 NR:=0;
 For I:=1 to PollN do If(PollE[I]and 1)<>0 Then Begin
  If PollArr[NR]<>-1 Then PollR[I]:=PollR[I]or 1;
  Inc(NR);
 End;
 NW:=0;
 For I:=1 to PollN do If(PollE[I]and 2)<>0 Then Begin
  If PollArr[NR+NW]<>-1 Then PollR[I]:=PollR[I]or 2;
  Inc(NW);
 End;
 NetPoll:=R;
End;

{ ====================================================================
  Moteur d'execution : echantillonneurs, assertions, extracteurs et
  ordonnanceur des unites virtuelles (threads JMeter).
  ==================================================================== }

Function MemPosFrom(Buf:PByteArr;Len,Start:LongInt;Const Pat:String):LongInt;
Var
 I,J:LongInt;
 Ok:Boolean;
Begin
 MemPosFrom:=-1;
 If(Buf=NIL)or(Length(Pat)=0)Then Exit;
 If Start<0 Then Start:=0;
 For I:=Start to Len-Length(Pat)do Begin
  If Buf^[I]=Ord(Pat[1])Then Begin
   Ok:=True;
   For J:=2 to Length(Pat)do If Buf^[I+J-1]<>Ord(Pat[J])Then Begin
    Ok:=False;
    Break;
   End;
   If Ok Then Begin
    MemPosFrom:=I;
    Exit;
   End;
  End;
 End;
End;

Procedure EnsureHdr(V:PVU);
Begin
 If V^.HdrBuf=NIL Then GetMem(V^.HdrBuf,HdrCap);
End;

Procedure EnsureBody(V:PVU);
Begin
 If V^.BodyBuf=NIL Then GetMem(V^.BodyBuf,BodyCap);
End;

Procedure FreeBuffers(V:PVU);
Begin
 If V^.ReqBuf<>NIL Then FreeMem(V^.ReqBuf,V^.ReqCap);
 V^.ReqBuf:=NIL;
 V^.ReqCap:=0;
 If V^.HdrBuf<>NIL Then FreeMem(V^.HdrBuf,HdrCap);
 V^.HdrBuf:=NIL;
 If V^.BodyBuf<>NIL Then FreeMem(V^.BodyBuf,BodyCap);
 V^.BodyBuf:=NIL;
End;

Procedure StoreBody(V:PVU;P:PByteArr;Len:LongInt);
Var
 N:LongInt;
Begin
 If Len<=0 Then Exit;
 If Not Steps[V^.StepIdx]^.NeedBody Then Exit;
 EnsureBody(V);
 N:=Len;
 If V^.BodyLen+N>BodyCap Then N:=BodyCap-V^.BodyLen;
 If N>0 Then Begin
  Move(P^,V^.BodyBuf^[V^.BodyLen],N);
  Inc(V^.BodyLen,N);
 End;
End;

Procedure CloseConn(V:PVU);
Begin
  NetClose(V^.Sock);
 V^.Sock:=-1;
 V^.Connected:=False;
 V^.ConnHost:='';
End;

{ -------------------------------------------------------------------
  Assertions et extracteurs
  ------------------------------------------------------------------- }

Function CodeMatch(Code:Word;Const Pat:String):Boolean;
Var
 C,T:String;
 I,J:Integer;
 Ok:Boolean;
Begin
 CodeMatch:=False;
 C:=IStr(Code);
 T:='';
 For I:=1 to Length(Pat)+1 do Begin
  If(I>Length(Pat))or(Pat[I]in[',',';',' ','|'])Then Begin
   If T<>''Then Begin
    If Length(T)=Length(C)Then Begin
     Ok:=True;
     For J:=1 to Length(T)do If Not(UpCase(T[J])='X')and(T[J]<>C[J])Then Ok:=False;
     If Ok Then Begin
      CodeMatch:=True;
      Exit;
     End;
    End;
    T:='';
   End;
  End
   Else
  T:=T+Pat[I];
 End;
End;

Function CheckAsserts(V:PVU;L:PItem;Code:Word;Elapsed,Size:LongInt;
                      Var Fail:String;Var HasCode:Boolean):Boolean;
Var
 T:String;
 Ok,Res:Boolean;
 Msg:String;
Begin
 Res:=True;
 While L<>NIL do Begin
  If L^.Off Then Begin
   L:=L^.Next;
   Continue;
  End;
  Ok:=True;
  Msg:='';
  T:=Subst(V,PS(L^.A));
  Case L^.Kind of
   akCodeIs:Begin
    HasCode:=True;
    If Not CodeMatch(Code,T)Then Begin
     Ok:=False;
     Msg:='Le code de reponse '+IStr(Code)+' ne correspond pas a ['+T+']';
    End;
   End;
   akCodeIsNot:Begin
    HasCode:=True;
    If CodeMatch(Code,T)Then Begin
     Ok:=False;
     Msg:='Le code de reponse '+IStr(Code)+' est interdit ['+T+']';
    End;
   End;
   akBodyContains:If MemPos(V^.BodyBuf,V^.BodyLen,T)<0 Then Begin
    Ok:=False;
    Msg:='Texte attendu introuvable : '+T;
   End;
   akBodyNotContains:If MemPos(V^.BodyBuf,V^.BodyLen,T)>=0 Then Begin
    Ok:=False;
    Msg:='Texte interdit present : '+T;
   End;
   akBodyEquals:If(V^.BodyLen<>Length(T))or((Length(T)>0)and(MemPos(V^.BodyBuf,V^.BodyLen,T)<>0))Then Begin
    Ok:=False;
    Msg:='La reponse differe de : '+T;
   End;
   akBodyNotEquals:If(V^.BodyLen=Length(T))and((Length(T)=0)or(MemPos(V^.BodyBuf,V^.BodyLen,T)=0))Then Begin
    Ok:=False;
    Msg:='La reponse ne doit pas egaler : '+T;
   End;
   akHeaderContains:If MemPosCI(V^.HdrBuf,V^.HdrLen,T)<0 Then Begin
    Ok:=False;
    Msg:='En-tete attendu introuvable : '+T;
   End;
   akHeaderNotContains:If MemPosCI(V^.HdrBuf,V^.HdrLen,T)>=0 Then Begin
    Ok:=False;
    Msg:='En-tete interdit present : '+T;
   End;
   akMaxDuration:If Elapsed>L^.N Then Begin
    Ok:=False;
    Msg:='Duree de '+IStr(Elapsed)+' ms superieure a '+IStr(L^.N)+' ms';
   End;
   akMinSize:If Size<L^.N Then Begin
    Ok:=False;
    Msg:='Taille de '+IStr(Size)+' octets inferieure a '+IStr(L^.N);
   End;
   akMaxSize:If Size>L^.N Then Begin
    Ok:=False;
    Msg:='Taille de '+IStr(Size)+' octets superieure a '+IStr(L^.N);
   End;
  End;
  If Not Ok Then Begin
   If Res and(Fail='')Then Fail:=Msg;
   Res:=False;
  End;
  L:=L^.Next;
 End;
 CheckAsserts:=Res;
End;

 { Extraction entre deux bornes (Boundary Extractor) }
Function ExtractBoundary(Buf:PByteArr;Len:LongInt;Const Left,Right:String;
                         Nth:LongInt;Var Value:String):Boolean;
Var
 P,Q,E,Count:LongInt;
Begin
 ExtractBoundary:=False;
 Value:='';
 If(Buf=NIL)or(Len=0)Then Exit;
 If Nth<1 Then Nth:=1;
 Count:=0;
 P:=0;
 While True do Begin
  If Left=''Then Q:=P
            Else Q:=MemPosFrom(Buf,Len,P,Left);
  If Q<0 Then Exit;
  Q:=Q+Length(Left);
  If Right=''Then Begin
   E:=Q;
   While(E<Len)and Not(Buf^[E]in[10,13])do Inc(E);
  End
   Else
  Begin
   E:=MemPosFrom(Buf,Len,Q,Right);
   If E<0 Then Exit;
  End;
  Inc(Count);
  If Count=Nth Then Begin
   Value:=MemStr(Buf,Q,E-Q);
   ExtractBoundary:=True;
   Exit;
  End;
  P:=E+Length(Right);
  If(Left='')or(P>=Len)Then Exit;
 End;
End;

 { Extraction simple d'un champ JSON par son nom }
Function ExtractJson(Buf:PByteArr;Len:LongInt;Const Key:String;Var Value:String):Boolean;
Var
 P:LongInt;
 C:Char;
 Esc:Boolean;
Begin
 ExtractJson:=False;
 Value:='';
 If(Buf=NIL)or(Key='')Then Exit;
 P:=MemPos(Buf,Len,'"'+Key+'"');
 If P<0 Then Exit;
 P:=P+Length(Key)+2;
 While(P<Len)and(Chr(Buf^[P])in[' ',#9,#13,#10])do Inc(P);
 If(P>=Len)or(Chr(Buf^[P])<>':')Then Exit;
 Inc(P);
 While(P<Len)and(Chr(Buf^[P])in[' ',#9,#13,#10])do Inc(P);
 If P>=Len Then Exit;
 If Chr(Buf^[P])='"'Then Begin
  Inc(P);
  Esc:=False;
  While(P<Len)and(Length(Value)<255)do Begin
   C:=Chr(Buf^[P]);
   If Esc Then Begin
    Case C of
     'n':Value:=Value+#10;
     'r':Value:=Value+#13;
     't':Value:=Value+#9;
     Else Value:=Value+C;
    End;
    Esc:=False;
   End
    Else
   If C='\'Then Esc:=True Else
   If C='"'Then Break
           Else Value:=Value+C;
   Inc(P);
  End;
 End
  Else
 Begin
  While(P<Len)and Not(Chr(Buf^[P])in[',','}',']',' ',#13,#10,#9])and(Length(Value)<255)do Begin
   Value:=Value+Chr(Buf^[P]);
   Inc(P);
  End;
 End;
 ExtractJson:=True;
End;

Function ExtractHeader(V:PVU;Const Name:String;Var Value:String):Boolean;
Var
 P,E:LongInt;
Begin
 ExtractHeader:=False;
 Value:='';
 P:=MemPosCI(V^.HdrBuf,V^.HdrLen,#10+Name+':');
 If P<0 Then Exit;
 P:=P+Length(Name)+2;
 E:=P;
 While(E<V^.HdrLen)and Not(V^.HdrBuf^[E]in[10,13])do Inc(E);
 Value:=Trim(MemStr(V^.HdrBuf,P,E-P));
 ExtractHeader:=True;
End;

Procedure RunExtractors(V:PVU;L:PItem);
Var
 Value:String;
 Found:Boolean;
Begin
 While L<>NIL do Begin
  If L^.Off Then Begin
   L:=L^.Next;
   Continue;
  End;
  Case L^.Kind of
   xkBoundary:Found:=ExtractBoundary(V^.BodyBuf,V^.BodyLen,Subst(V,PS(L^.B)),Subst(V,PS(L^.C)),L^.N,Value);
   xkJson:Found:=ExtractJson(V^.BodyBuf,V^.BodyLen,PS(L^.B),Value);
   xkHeader:Found:=ExtractHeader(V,PS(L^.B),Value);
   Else Found:=True;
  End;
  If Not Found Then Value:=Subst(V,PS(L^.D));
  If L^.Kind in[xkBoundary,xkJson,xkHeader]Then SetVUVar(V,PS(L^.A),Value);
  L:=L^.Next;
 End;
End;

{ -------------------------------------------------------------------
  Gestion des temoins (Cookie Manager)
  ------------------------------------------------------------------- }

Procedure CookieSet(V:PVU;Const SetCookie:String);
Var
 Pair,Name,Cur,Item,NewList,IName:String;
 P:Integer;
Begin
 P:=Pos(';',SetCookie);
 If P>0 Then Pair:=Trim(Copy(SetCookie,1,P-1))
        Else Pair:=Trim(SetCookie);
 P:=Pos('=',Pair);
 If P=0 Then Exit;
 Name:=Trim(Copy(Pair,1,P-1));
 Cur:=PS(V^.Cookies);
 NewList:='';
 While Cur<>''do Begin
  P:=Pos(';',Cur);
  If P>0 Then Begin
   Item:=Trim(Copy(Cur,1,P-1));
   Delete(Cur,1,P);
  End
   Else
  Begin
   Item:=Trim(Cur);
   Cur:='';
  End;
  IName:=Copy(Item,1,Pos('=',Item)-1);
  If(Item<>'')and(IName<>Name)Then Begin
   If NewList<>''Then NewList:=NewList+'; ';
   NewList:=NewList+Item;
  End;
 End;
 If(Copy(Pair,P+1,255)<>'')and(Pos('MAX-AGE=0',UpStr(SetCookie))=0)Then Begin
  If NewList<>''Then NewList:=NewList+'; ';
  NewList:=NewList+Pair;
 End;
 SetPStr(V^.Cookies,NewList);
End;

{ -------------------------------------------------------------------
  Construction des requetes HTTP
  ------------------------------------------------------------------- }

Function ParseUrl(U:String;Var Tls:Boolean;Var Host:String;Var Port:Word;Var Path:String):Boolean;
Var
 P,Q:Integer;
 HP,L:String;
Begin
 ParseUrl:=False;
 U:=Trim(U);
 P:=Pos('#',U);
 If P>0 Then U:=Copy(U,1,P-1);
 L:=LoStr(Copy(U,1,8));
 Tls:=False;
 If StartsWith(L,'https://')Then Begin
  Tls:=True;
  Delete(U,1,8);
 End
  Else
 If StartsWith(L,'http://')Then Delete(U,1,7) Else
 If Pos('://',U)>0 Then Exit;
 P:=Pos('/',U);
 Q:=Pos('?',U);
 If(Q>0)and((P=0)or(Q<P))Then P:=Q;
 If P>0 Then Begin
  HP:=Copy(U,1,P-1);
  Path:=Copy(U,P,255);
  If Path[1]='?'Then Path:='/'+Path;
 End
  Else
 Begin
  HP:=U;
  Path:='/';
 End;
 P:=Pos('@',HP);
 If P>0 Then Delete(HP,1,P);
 P:=Pos(':',HP);
 If P>0 Then Begin
  Host:=Copy(HP,1,P-1);
  Port:=StrToLong(Copy(HP,P+1,10),0);
  If Port=0 Then Exit;
 End
  Else
 Begin
  Host:=HP;
  If Tls Then Port:=443
         Else Port:=80;
 End;
 For P:=1 to Length(Path)do If Path[P]=' 'Then Path[P]:='+';
 ParseUrl:=Host<>'';
End;

Function IsBodyMethod(Const M:String):Boolean;
Begin
 IsBodyMethod:=(M='POST')or(M='PUT')or(M='PATCH');
End;

 { URL complete d'un echantillonneur HTTP (avec URL par defaut et
   parametres). Les parametres vont dans le corps pour POST/PUT/PATCH. }
Function StepUrl(V:PVU;S:PStep;Var Form:String):String;
Var
 U,B,Q:String;
 P:PItem;
Begin
 U:=Subst(V,PS(S^.Url));
 If Pos('://',U)=0 Then Begin
  B:=Subst(V,BaseUrl);
  If B<>''Then Begin
   While(B<>'')and(B[Length(B)]='/')do Delete(B,Length(B),1);
   If(U='')or(U[1]<>'/')Then U:='/'+U;
   U:=B+U;
  End
   Else
  U:='http://'+U;
 End;
 Q:='';
 P:=S^.ParamList;
 While P<>NIL do Begin
  If Q<>''Then Q:=Q+'&';
  Q:=Q+UrlEncode(Subst(V,PS(P^.A)))+'='+UrlEncode(Subst(V,PS(P^.B)));
  P:=P^.Next;
 End;
 Form:='';
 If Q<>''Then Begin
  If IsBodyMethod(S^.Method)and(PS(S^.Body)='')and(PS(S^.BodyFile)='')Then Form:=Q
   Else
  Begin
   If Pos('?',U)>0 Then U:=U+'&'+Q
                   Else U:=U+'?'+Q;
  End;
 End;
 StepUrl:=U;
End;

Function ResolveLocation(V:PVU;Const Loc:String):String;
Var
 Base,Dir:String;
 P:Integer;
Begin
 If Pos('://',Loc)>0 Then ResolveLocation:=Loc Else Begin
  If V^.Tls Then Base:='https://'
            Else Base:='http://';
  If Copy(Loc,1,2)='//'Then Begin
   ResolveLocation:=Copy(Base,1,Length(Base)-2)+Loc;
   Exit;
  End;
  Base:=Base+V^.Host;
  If Not((V^.Tls and(V^.Port=443))or(Not V^.Tls and(V^.Port=80)))Then Base:=Base+':'+IStr(V^.Port);
  If(Loc<>'')and(Loc[1]='/')Then ResolveLocation:=Base+Loc
   Else
  Begin
   Dir:=V^.Path;
   P:=Pos('?',Dir);
   If P>0 Then Dir:=Copy(Dir,1,P-1);
   P:=Length(Dir);
   While(P>0)and(Dir[P]<>'/')do Dec(P);
   Dir:=Copy(Dir,1,P);
   If Dir=''Then Dir:='/';
   ResolveLocation:=Base+Dir+Loc;
  End;
 End;
End;

Procedure ReqAdd(V:PVU;Const S:String);
Begin
 If V^.ReqLen+Length(S)>V^.ReqCap Then Exit;
 Move(S[1],V^.ReqBuf^[V^.ReqLen],Length(S));
 Inc(V^.ReqLen,Length(S));
End;

Function ItemsHave(L:PItem;Const Name:String):Boolean;
Var
 U:String;
Begin
 ItemsHave:=False;
 U:=UpStr(Name)+':';
 While L<>NIL do Begin
  If StartsWith(UpStr(Trim(PS(L^.A))),U)and Not L^.Off Then Begin
   ItemsHave:=True;
   Exit;
  End;
  L:=L^.Next;
 End;
End;

Function CountItems(L:PItem):Integer;
Var
 N:Integer;
Begin
 N:=0;
 While L<>NIL do Begin
  Inc(N);
  L:=L^.Next;
 End;
 CountItems:=N;
End;

Procedure ReqAddHeaders(V:PVU;L:PItem);
Begin
 While L<>NIL do Begin
  If Not L^.Off Then Begin
   ReqAdd(V,Subst(V,PS(L^.A)));
   ReqAdd(V,#13#10);
  End;
  L:=L^.Next;
 End;
End;

Function HasUserHeader(S:PStep;G:PGroup;Const Name:String):Boolean;
Begin
 HasUserHeader:=ItemsHave(S^.Headers,Name)or ItemsHave(G^.Headers,Name)or
                ItemsHave(GlobalHeaders,Name);
End;

Procedure BuildRequest(V:PVU;S:PStep);
Var
 G:PGroup;
 Body,HostHdr,Target:String;
 BodyLen,Cap:LongInt;
 UseFile,KA:Boolean;
Begin
 G:=Groups[V^.Group];
 Body:='';
 UseFile:=False;
 If V^.SendBody Then Begin
  If S^.BodyData<>NIL Then UseFile:=True Else
  If PS(S^.Body)<>''Then Body:=Subst(V,PS(S^.Body))
                    Else Body:=V^.FormBody;
 End;
 If UseFile Then BodyLen:=S^.BodyLen
            Else BodyLen:=Length(Body);
 Cap:=2048+Length(V^.Path)+LongInt(260)*(CountItems(S^.Headers)+CountItems(G^.Headers)+
      CountItems(GlobalHeaders))+Length(PS(V^.Cookies))+BodyLen;
 If V^.ReqBuf<>NIL Then FreeMem(V^.ReqBuf,V^.ReqCap);
 GetMem(V^.ReqBuf,Cap);
 V^.ReqCap:=Cap;
 V^.ReqLen:=0;
 V^.ReqPos:=0;
 HostHdr:=V^.Host;
 If Not((V^.Tls and(V^.Port=443))or(Not V^.Tls and(V^.Port=80)))Then HostHdr:=HostHdr+':'+IStr(V^.Port);
 If(ProxyHost<>'')and Not V^.Tls Then Begin
  Target:='http://'+HostHdr+V^.Path;
 End
  Else
 Target:=V^.Path;
 ReqAdd(V,V^.Method+' '+Target+' HTTP/1.1'#13#10);
 ReqAdd(V,'Host: '+HostHdr+#13#10);
 KA:=UseKeepAlive and S^.KeepAlive;
 If KA Then ReqAdd(V,'Connection: keep-alive'#13#10)
       Else ReqAdd(V,'Connection: close'#13#10);
 V^.ReqHdrStart:=V^.ReqLen;
 If Not HasUserHeader(S,G,'User-Agent')Then ReqAdd(V,'User-Agent: '+UserAgent+#13#10);
 If Not HasUserHeader(S,G,'Accept')Then ReqAdd(V,'Accept: */*'#13#10);
 ReqAddHeaders(V,GlobalHeaders);
 ReqAddHeaders(V,G^.Headers);
 ReqAddHeaders(V,S^.Headers);
 If UseCookies and(PS(V^.Cookies)<>'')Then ReqAdd(V,'Cookie: '+PS(V^.Cookies)+#13#10);
 If(BodyLen>0)and Not HasUserHeader(S,G,'Content-Type')Then Begin
  If(Body=V^.FormBody)and(Body<>'')Then ReqAdd(V,'Content-Type: application/x-www-form-urlencoded'#13#10) Else
  If(Body<>'')and(Body[1]in['{','['])Then ReqAdd(V,'Content-Type: application/json'#13#10)
                                     Else ReqAdd(V,'Content-Type: text/plain; charset=UTF-8'#13#10);
 End;
 If(BodyLen>0)or IsBodyMethod(V^.Method)Then ReqAdd(V,'Content-Length: '+IStr(BodyLen)+#13#10);
 ReqAdd(V,#13#10);
 V^.ReqBodyStart:=V^.ReqLen;
 If UseFile Then Begin
  If V^.ReqLen+BodyLen<=V^.ReqCap Then Begin
   Move(S^.BodyData^,V^.ReqBuf^[V^.ReqLen],BodyLen);
   Inc(V^.ReqLen,BodyLen);
  End;
 End
  Else
 ReqAdd(V,Body);
End;

{ -------------------------------------------------------------------
  Analyse des reponses HTTP
  ------------------------------------------------------------------- }

Procedure ParseRespHeaders(V:PVU);
Var
 I,Start:LongInt;
 L,N,Val:String;
 First:Boolean;
 P:Integer;
Begin
 V^.Status:=0;
 V^.StatusMsg:='';
 V^.ContentLen:=-1;
 V^.Chunked:=False;
 V^.ConnClose:=False;
 V^.KeepAliveHdr:=False;
 V^.Http10:=False;
 V^.Location:='';
 First:=True;
 Start:=0;
 For I:=0 to V^.HdrLen-1 do If V^.HdrBuf^[I]=10 Then Begin
  L:=MemStr(V^.HdrBuf,Start,I-Start);
  If(L<>'')and(L[Length(L)]=#13)Then Delete(L,Length(L),1);
  Start:=I+1;
  If L=''Then Continue;
  If First Then Begin
   First:=False;
   V^.Http10:=Copy(L,1,8)='HTTP/1.0';
   P:=Pos(' ',L);
   If P>0 Then Begin
    V^.Status:=StrToLong(Copy(L,P+1,3),0);
    V^.StatusMsg:=Copy(L,P+5,60);
   End;
  End
   Else
  Begin
   P:=Pos(':',L);
   If P>0 Then Begin
    N:=UpStr(Trim(Copy(L,1,P-1)));
    Val:=Trim(Copy(L,P+1,255));
    If N='CONTENT-LENGTH'Then V^.ContentLen:=StrToLong(Val,-1) Else
    If N='TRANSFER-ENCODING'Then Begin
     If Pos('CHUNKED',UpStr(Val))>0 Then V^.Chunked:=True;
    End
     Else
    If(N='CONNECTION')or(N='PROXY-CONNECTION')Then Begin
     If UpStr(Val)='CLOSE'Then V^.ConnClose:=True;
     If UpStr(Val)='KEEP-ALIVE'Then V^.KeepAliveHdr:=True;
    End
     Else
    If N='LOCATION'Then V^.Location:=Val Else
    If(N='SET-COOKIE')and UseCookies Then CookieSet(V,Val);
   End;
  End;
 End;
 If V^.Http10 and Not V^.KeepAliveHdr Then V^.ConnClose:=True;
End;

 { Alimente l'analyseur de reponse. Retourne 1 si la reponse est
   complete, 0 s'il faut d'autres donnees, -1 en cas d'erreur. }
Function FeedResponse(V:PVU;Buf:PByteArr;Len:LongInt):Integer;
Var
 I,N,Size:LongInt;
 C:Byte;
 J,D:Integer;
 H:String;
Begin
 FeedResponse:=0;
 I:=0;
 While I<Len do Begin
  If Not V^.HdrDone Then Begin
   EnsureHdr(V);
   C:=Buf^[I];
   Inc(I);
   If V^.HdrLen>=HdrCap Then Begin
    V^.ErrMsg:='En-tetes de reponse trop volumineux';
    FeedResponse:=-1;
    Exit;
   End;
   V^.HdrBuf^[V^.HdrLen]:=C;
   Inc(V^.HdrLen);
   If(C=10)and(V^.HdrLen>=2)and((V^.HdrBuf^[V^.HdrLen-2]=10)or
     ((V^.HdrLen>=3)and(V^.HdrBuf^[V^.HdrLen-2]=13)and(V^.HdrBuf^[V^.HdrLen-3]=10)))Then Begin
    ParseRespHeaders(V);
    If(V^.Status>=100)and(V^.Status<200)and(V^.Status<>101)Then Begin
     V^.HdrLen:=0;
     Continue;
    End;
    V^.HdrDone:=True;
    If(V^.Method='HEAD')or(V^.Status=204)or(V^.Status=304)or(V^.Status<200)Then V^.BodyMode:=bmNone Else
    If V^.Chunked Then Begin
     V^.BodyMode:=bmChunked;
     V^.ChunkState:=csSize;
     V^.ChunkLine:='';
    End
     Else
    If V^.ContentLen>=0 Then Begin
     V^.BodyMode:=bmLength;
     V^.Remain:=V^.ContentLen;
    End
     Else
    Begin
     V^.BodyMode:=bmClose;
     V^.ConnClose:=True;
    End;
    If(V^.BodyMode=bmNone)or((V^.BodyMode=bmLength)and(V^.Remain=0))Then Begin
     FeedResponse:=1;
     Exit;
    End;
   End;
  End
   Else
  Case V^.BodyMode of
   bmLength:Begin
    N:=Len-I;
    If N>V^.Remain Then N:=V^.Remain;
    StoreBody(V,@Buf^[I],N);
    Inc(I,N);
    Dec(V^.Remain,N);
    If V^.Remain<=0 Then Begin
     FeedResponse:=1;
     Exit;
    End;
   End;
   bmClose:Begin
    StoreBody(V,@Buf^[I],Len-I);
    I:=Len;
   End;
   bmChunked:Case V^.ChunkState of
    csSize:Begin
     C:=Buf^[I];
     Inc(I);
     If C=10 Then Begin
      H:=V^.ChunkLine;
      J:=Pos(';',H);
      If J>0 Then H:=Copy(H,1,J-1);
      H:=Trim(H);
      If H=''Then Begin
       V^.ErrMsg:='Taille de morceau (chunk) invalide';
       FeedResponse:=-1;
       Exit;
      End;
      Size:=0;
      For J:=1 to Length(H)do Begin
       D:=HexVal(H[J]);
       If D<0 Then Begin
        V^.ErrMsg:='Taille de morceau (chunk) invalide';
        FeedResponse:=-1;
        Exit;
       End;
       Size:=Size*16+D;
      End;
      V^.ChunkLine:='';
      If Size=0 Then Begin
       V^.ChunkState:=csTrailer;
       V^.Remain:=0;
      End
       Else
      Begin
       V^.Remain:=Size;
       V^.ChunkState:=csData;
      End;
     End
      Else
     If(C<>13)and(Length(V^.ChunkLine)<20)Then V^.ChunkLine:=V^.ChunkLine+Chr(C);
    End;
    csData:Begin
     N:=Len-I;
     If N>V^.Remain Then N:=V^.Remain;
     StoreBody(V,@Buf^[I],N);
     Inc(I,N);
     Dec(V^.Remain,N);
     If V^.Remain<=0 Then V^.ChunkState:=csDataEnd;
    End;
    csDataEnd:Begin
     C:=Buf^[I];
     Inc(I);
     If C=10 Then V^.ChunkState:=csSize;
    End;
    csTrailer:Begin
     C:=Buf^[I];
     Inc(I);
     If C=10 Then Begin
      If V^.Remain=0 Then Begin
       FeedResponse:=1;
       Exit;
      End;
      V^.Remain:=0;
     End
      Else
     If C<>13 Then Inc(V^.Remain);
    End;
   End;
   Else I:=Len;
  End;
 End;
End;

{ -------------------------------------------------------------------
  Fin d'un echantillon
  ------------------------------------------------------------------- }

Procedure VUFinish(V:PVU);Forward;

Procedure GuiCaptureSample(V:PVU;S:PStep;Ok:Boolean;Code:Word;Const CodeStr,Msg,Fail,Target:String;
                           El,Lat,Con:LongInt);Forward;
Procedure GuiPump;Forward;

Procedure CloseTransaction(V:PVU);
Var
 El:LongInt;
 Code:String;
Begin
 If Not V^.TxActive Then Exit;
 V^.TxActive:=False;
 El:=Round(NowMs-V^.TxStart);
 If V^.TxOk Then Code:='200'
            Else Code:='500';
 RecordSample(V,V^.TxLabel,Round(V^.TxStart),El,El,0,V^.TxBytes,V^.TxSent,StrToLong(Code,0),Code,
              'Number of samples in transaction : '+IStr(V^.TxCount)+
              ', number of failing samples : '+IStr(V^.TxFail),
              V^.TxOk,V^.TxMsg,'');
End;

Procedure CompleteSample(V:PVU;TOk:Boolean;Code:Word;Const CodeStr,Msg,Fail:String);
Var
 S:PStep;
 G:PGroup;
 Ok,HasCode:Boolean;
 F,Target:String;
 El,Lat,Con:LongInt;
Begin
 S:=Steps[V^.StepIdx];
 G:=Groups[V^.Group];
 If V^.UseWorker Then Begin
  El:=Round(V^.WinAccum);
  Lat:=Round(V^.WinLat);
 End
  Else
 Begin
  El:=Round(NowMs-V^.T0);
  If V^.TFirst>0 Then Lat:=Round(V^.TFirst-V^.T0) Else
  If S^.Kind in[skHttp,skTcp]Then Lat:=El
                             Else Lat:=0;
 End;
 If Lat>El Then Lat:=El;
 Con:=Round(V^.ConnMs);
 If Con>El Then Con:=El;
 F:=Fail;
 Ok:=TOk;
 If TOk Then Begin
  HasCode:=False;
  If Not CheckAsserts(V,G^.Asserts,Code,El,V^.RecvBytes,F,HasCode)Then Ok:=False;
  If Not CheckAsserts(V,S^.Asserts,Code,El,V^.RecvBytes,F,HasCode)Then Ok:=False;
  If(S^.Kind=skHttp)and Not HasCode and(Code>=400)Then Begin
   Ok:=False;
   If F=''Then F:='Code de reponse HTTP '+IStr(Code)+' '+V^.StatusMsg;
  End;
  RunExtractors(V,S^.Extracts);
 End
  Else
 If F=''Then F:=Msg;
 If S^.Kind=skHttp Then Target:=V^.Url
                   Else Target:=Subst(V,PS(S^.Url));
 RecordSample(V,V^.LabelIdx,Round(V^.T0),El,Lat,Con,V^.RecvBytes,V^.SentBytes,
              Code,CodeStr,Msg,Ok,F,Target);
 V^.LastOk:=Ok;
  If GuiCapture Then GuiCaptureSample(V,S,Ok,Code,CodeStr,Msg,F,Target,El,Lat,Con);
 If V^.TxActive Then Begin
  Inc(V^.TxCount);
  Inc(V^.TxBytes,V^.RecvBytes);
  Inc(V^.TxSent,V^.SentBytes);
  If Not Ok Then Begin
   V^.TxOk:=False;
   Inc(V^.TxFail);
   If V^.TxMsg=''Then V^.TxMsg:=Copy(F,1,100);
  End;
 End;
 FreeBuffers(V);
 V^.UseWorker:=False;
 Inc(V^.StepIdx);
 V^.State:=vsReady;
 V^.TimerDone:=False;
 If Not Ok Then Case G^.OnError of
  oeStopThread:V^.StopNow:=True;
  oeStopTest:Begin
   If Not StopRequested Then WriteLn(Cons,'Erreur sur "',Labels[V^.LabelIdx].Name,'" : arret du test demande.');
   StopRequested:=True;
  End;
  oeNextLoop:Begin
   CloseTransaction(V);
   V^.StepIdx:=G^.LastStep+1;
  End;
 End;
 If(S^.Think>0)and(V^.State=vsReady)and Not V^.StopNow and Not IgnoreTimers Then Begin
  V^.State:=vsTimer;
  V^.WakeAt:=NowMs+S^.Think;
 End;
End;

 { Echec de transport (connexion, delai, protocole) }
Procedure SampleFail(V:PVU;Const Cls,Msg:String);
Begin
 CloseConn(V);
 CompleteSample(V,False,0,'Non HTTP response code: '+Cls,'Non HTTP response message: '+Msg,Msg);
End;

{ -------------------------------------------------------------------
  Echantillonneurs synchrones : fichier, programme, DNS
  ------------------------------------------------------------------- }

Procedure RunFile(V:PVU;S:PStep);
Var
 F:File;
 Mode,Path:String;
 R:Integer;
 N:LongInt;
 Got:Word;
Begin
 Path:=Subst(V,PS(S^.Url));
 Mode:=UpStr(PS(S^.Expect));
 If RecvTmp=NIL Then GetMem(RecvTmp,RecvTmpSize);
 Assign(F,Path);
 If Mode='WRITE'Then Begin
  {$I-}Rewrite(F,1);{$I+}
  R:=IOResult;
  If R=0 Then Begin
   FillChar(RecvTmp^,RecvTmpSize,Ord('P'));
   N:=S^.Size;
   If N<=0 Then N:=1024;
   While(N>0)and(R=0)do Begin
    {$I-}BlockWrite(F,RecvTmp^,MinL(N,RecvTmpSize));{$I+}
    R:=IOResult;
    Inc(V^.SentBytes,MinL(N,RecvTmpSize));
    Dec(N,MinL(N,RecvTmpSize));
   End;
   {$I-}Close(F);{$I+}
   If IOResult<>0 Then;
  End;
 End
  Else
 Begin
  {$I-}Reset(F,1);{$I+}
  R:=IOResult;
  If(R=0)and(Mode='READ')Then Begin
   Repeat
    {$I-}BlockRead(F,RecvTmp^,RecvTmpSize,Got);{$I+}
    If IOResult<>0 Then Got:=0;
    Inc(V^.RecvBytes,Got);
    StoreBody(V,RecvTmp,Got);
   Until Got=0;
  End;
  If R=0 Then Begin
   {$I-}Close(F);{$I+}
   If IOResult<>0 Then;
  End;
 End;
 If R=0 Then CompleteSample(V,True,200,'200','OK','')
        Else CompleteSample(V,False,R,IStr(R),'Erreur d''entree/sortie '+IStr(R)+' sur '+Path,
                            'Erreur d''entree/sortie '+IStr(R)+' sur '+Path);
End;

Procedure RunExec(V:PVU;S:PStep);
Var
 Prog,Params:String;
 E,X:Integer;
Begin
 Prog:=Subst(V,PS(S^.Url));
 Params:=Subst(V,PS(S^.Params));
 SwapVectors;
 Exec(Prog,Params);
 SwapVectors;
 E:=DosError;
 X:=DosExitCode;
 If E<>0 Then
  CompleteSample(V,False,E,IStr(E),'Erreur DOS '+IStr(E)+' a l''execution de '+Prog,
                 'Erreur DOS '+IStr(E)+' a l''execution de '+Prog)
  Else
 If(S^.ExitCode>=0)and(X<>S^.ExitCode)Then
  CompleteSample(V,False,X,IStr(X),'Code de sortie '+IStr(X),
                 'Code de sortie '+IStr(X)+' au lieu de '+IStr(S^.ExitCode))
  Else
 CompleteSample(V,True,X,IStr(X),'Code de sortie '+IStr(X),'');
End;

Procedure RunDns(V:PVU;S:PStep);
Var
 Host,Ip:String;
 Addr:LongWord;
 B:Array[0..3] of Byte absolute Addr;
Begin
  NetInit;
  Host:=Subst(V,PS(S^.Url));
  If NetResolve(Host,Addr,False)Then Begin
   Ip:=IStr(B[0])+'.'+IStr(B[1])+'.'+IStr(B[2])+'.'+IStr(B[3]);
   If S^.NeedBody Then Begin
    EnsureBody(V);
    Move(Ip[1],V^.BodyBuf^[0],Length(Ip));
    V^.BodyLen:=Length(Ip);
   End;
   V^.RecvBytes:=Length(Ip);
   CompleteSample(V,True,200,'200',Ip,'');
  End
   Else
  CompleteSample(V,False,0,'Non HTTP response code: UnknownHostException',
                 'Non HTTP response message: '+Host,'Hote inconnu : '+Host);
End;

{ -------------------------------------------------------------------
  Echantillonneurs reseau (HTTP, TCP) : machine a etats non bloquante
  ------------------------------------------------------------------- }


Function ConnKey(V:PVU):String;
Begin
 If ProxyHost<>''Then Begin
  If V^.Tls Then ConnKey:='T:'+V^.Host+':'+IStr(V^.Port)
            Else ConnKey:='P:'+ProxyHost+':'+IStr(ProxyPort);
 End
  Else
 Begin
  If V^.Tls Then ConnKey:='S:'+V^.Host+':'+IStr(V^.Port)
            Else ConnKey:='H:'+V^.Host+':'+IStr(V^.Port);
 End;
End;

Function StepTimeout(S:PStep):LongInt;
Begin
 If S^.Timeout>0 Then StepTimeout:=S^.Timeout
                 Else StepTimeout:=DefTimeout;
End;

Function StepConnTimeout(S:PStep):LongInt;
Begin
 If S^.ConnTimeout>0 Then StepConnTimeout:=S^.ConnTimeout
                     Else StepConnTimeout:=DefConnTimeout;
End;

Procedure NetFail(V:PVU;E:LongInt);
Var
 Cls,Msg:String;
Begin
 NetErrDesc(E,Cls,Msg);
 SampleFail(V,Cls,Msg);
End;

Procedure HttpDone(V:PVU);Forward;
Procedure HttpConnect(V:PVU);Forward;

 { Nouvelle tentative sur une connexion persistante fermee par le serveur }
Function TryRetry(V:PVU):Boolean;
Begin
 TryRetry:=False;
 If V^.Reused and Not V^.Retried and(V^.RecvBytes=0)Then Begin
  CloseConn(V);
  V^.Retried:=True;
  V^.Reused:=False;
  V^.ReqPos:=0;
  V^.SentBytes:=0;
  V^.HdrLen:=0;
  V^.HdrDone:=False;
  HttpConnect(V);
  TryRetry:=True;
 End;
End;

Procedure StartRecv(V:PVU);
Begin
 V^.State:=vsRecv;
 V^.PollEv:=1;
 V^.HdrLen:=0;
 V^.HdrDone:=False;
 V^.BodyLen:=0;
 V^.BodyMode:=bmClose;
 V^.Deadline:=NowMs+StepTimeout(Steps[V^.StepIdx]);
End;

Procedure DoSend(V:PVU);
Var
 N:LongInt;
Begin
 While V^.ReqPos<V^.ReqLen do Begin
  Begin
   N:=NetSend(V^.Sock,@V^.ReqBuf^[V^.ReqPos],V^.ReqLen-V^.ReqPos);
   If N=-1 Then Begin
    V^.PollEv:=2;
    Exit;
   End;
   If N<0 Then Begin
    If Not TryRetry(V)Then NetFail(V,NetLastErr);
    Exit;
   End;
  End;
  Inc(V^.ReqPos,N);
  Inc(V^.SentBytes,N);
 End;
 If V^.IsTcp and Not Steps[V^.StepIdx]^.ReadResp Then Begin
  CloseConn(V);
  CompleteSample(V,True,200,'200','Donnees envoyees','');
  Exit;
 End;
 StartRecv(V);
End;

 { Fin d'un echantillon TCP }
Procedure TcpDone(V:PVU;Closed,TimedOut:Boolean);
Var
 Expect:String;
Begin
 CloseConn(V);
 Expect:=Unescape(Subst(V,PS(Steps[V^.StepIdx]^.Expect)));
 If(Expect<>'')and(MemPos(V^.BodyBuf,V^.BodyLen,Expect)<0)Then Begin
  If TimedOut Then CompleteSample(V,False,0,'Non HTTP response code: SocketTimeoutException',
                                  'Non HTTP response message: Read timed out',
                                  'Delai depasse en attente de : '+Expect)
              Else CompleteSample(V,False,0,'Non HTTP response code: SocketException',
                                  'Non HTTP response message: connexion fermee',
                                  'Connexion fermee avant de recevoir : '+Expect);
 End
  Else
 If TimedOut and(V^.RecvBytes=0)Then
  CompleteSample(V,False,0,'Non HTTP response code: SocketTimeoutException',
                 'Non HTTP response message: Read timed out','Aucune donnee recue')
  Else
 CompleteSample(V,True,200,'200','OK','');
End;

Procedure DoRecv(V:PVU);
Var
 N:LongInt;
 R,Loops:Integer;
 Expect:String;
Begin
 Loops:=0;
 While Loops<64 do Begin
  Inc(Loops);
  N:=NetRecv(V^.Sock,RecvTmp,RecvTmpSize);
  If N>0 Then Begin
   If V^.TFirst=0 Then V^.TFirst:=NowMs;
   Inc(V^.RecvBytes,N);
   If V^.IsTcp Then Begin
    StoreBody(V,RecvTmp,N);
    Expect:=Unescape(Subst(V,PS(Steps[V^.StepIdx]^.Expect)));
    If(Expect<>'')and(MemPos(V^.BodyBuf,V^.BodyLen,Expect)>=0)Then Begin
     TcpDone(V,False,False);
     Exit;
    End;
   End
    Else
   Begin
    R:=FeedResponse(V,RecvTmp,N);
    If R=1 Then Begin
     HttpDone(V);
     Exit;
    End;
    If R<0 Then Begin
     SampleFail(V,'ProtocolException',V^.ErrMsg);
     Exit;
    End;
   End;
  End
   Else
  If N=0 Then Begin
   If V^.IsTcp Then TcpDone(V,True,False) Else
   If V^.HdrDone and(V^.BodyMode=bmClose)Then Begin
    V^.ConnClose:=True;
    HttpDone(V);
   End
    Else
   If Not TryRetry(V)Then Begin
    If V^.RecvBytes=0 Then SampleFail(V,'NoHttpResponseException','Le serveur n''a pas repondu')
                      Else SampleFail(V,'ConnectionClosedException','Connexion fermee avant la fin de la reponse');
   End;
   Exit;
  End
   Else
  If N=-1 Then Begin
   V^.PollEv:=1;
   Exit;
  End
   Else
  Begin
   If Not TryRetry(V)Then NetFail(V,NetLastErr);
   Exit;
  End;
 End;
End;


Procedure OnConnected(V:PVU);
Begin
 V^.ConnMs:=V^.ConnMs+(NowMs-V^.TConnStart);
 V^.Connected:=True;
 V^.Deadline:=NowMs+StepTimeout(Steps[V^.StepIdx]);
 V^.State:=vsSend;
 V^.PollEv:=2;
 DoSend(V);
End;

Procedure HttpConnect(V:PVU);
Var
 H:String;
 P:Word;
 Addr:LongWord;
 R:Integer;
Begin
 If(ProxyHost<>'')and Not V^.IsTcp Then Begin
  H:=ProxyHost;
  P:=ProxyPort;
 End
  Else
 Begin
  H:=V^.Host;
  P:=V^.Port;
 End;
 If Not NetResolve(H,Addr,True)Then Begin
  SampleFail(V,'UnknownHostException','Hote inconnu : '+H);
  Exit;
 End;
 V^.TConnStart:=NowMs;
 R:=NetOpen(Addr,P,V^.Sock);
 If R<0 Then Begin
  NetFail(V,NetLastErr);
  Exit;
 End;
 V^.ConnHost:=ConnKey(V);
 V^.Connected:=False;
 V^.State:=vsConnect;
 V^.PollEv:=2;
 V^.Deadline:=NowMs+StepConnTimeout(Steps[V^.StepIdx]);
 If R=1 Then OnConnected(V);
End;


 { Echantillon HTTPS : TLS32.DLL ne mene qu'une connexion a la fois, avec
   des appels bloquants (poignee de main, envoi, reception) ; la requete
   HTTPS est donc faite d'un seul tenant (connexion, tunnel CONNECT par le
   mandataire, poignee de main TLS, envoi, reception de toute la reponse,
   fermeture), pendant que les autres unites virtuelles attendent. Pas de
   connexion persistante en HTTPS. }
Procedure HttpsSync(V:PVU);
Var
 H,L:String;
 P:Word;
 Addr:LongWord;
 SA:Array[0..15] of Byte;
 Sk,N,R,I:LongInt;
 Z:Array[0..127] of Byte;
 E:Array[0..199] of Byte;

 Procedure Fail(Const Cls,Msg:String);
 Begin
  If Sk<>-1 Then SockClose(Sk);
  V^.Sock:=-1;
  V^.Connected:=False;
  SampleFail(V,Cls,Msg);
 End;

Begin
 Sk:=-1;
 If V^.Connected or(V^.Sock<>-1)Then CloseConn(V);
 V^.Reused:=False;
 If ProxyHost<>''Then Begin
  H:=ProxyHost;
  P:=ProxyPort;
 End
  Else
 Begin
  H:=V^.Host;
  P:=V^.Port;
 End;
 If Not NetResolve(H,Addr,True)Then Begin
  Fail('UnknownHostException','Hote inconnu : '+H);
  Exit;
 End;
 V^.TConnStart:=NowMs;
 FillChar(SA,SizeOf(SA),0);
 SA[0]:=16;
 SA[1]:=2;
 SA[2]:=Hi(P);
 SA[3]:=Lo(P);
 Move(Addr,SA[4],4);
 Sk:=SockSocket(2,1,0);
 If Sk<0 Then Begin
  Sk:=-1;
  NetFail(V,NetGetError);
  Exit;
 End;
 If SockConnect(Sk,LongInt(@SA),16)<>0 Then Begin
  R:=NetGetError;
  SockClose(Sk);
  NetFail(V,R);
  Exit;
 End;
 V^.Sock:=Sk;
  { Tunnel CONNECT au travers du mandataire }
 If ProxyHost<>''Then Begin
  L:='CONNECT '+V^.Host+':'+IStr(V^.Port)+' HTTP/1.1'#13#10'Host: '+
     V^.Host+':'+IStr(V^.Port)+#13#10#13#10;
  If SockSend(Sk,LongInt(@L[1]),Length(L),0)<>Length(L)Then Begin
   Fail('ConnectException','Envoi au mandataire impossible');
   Exit;
  End;
  EnsureHdr(V);
  V^.HdrLen:=0;
  Repeat
   N:=SockRecv(Sk,LongInt(RecvTmp),1,0);
   If N<=0 Then Begin
    Fail('ConnectException','Le mandataire a ferme la connexion');
    Exit;
   End;
   If V^.HdrLen<HdrCap Then Begin
    V^.HdrBuf^[V^.HdrLen]:=RecvTmp^[0];
    Inc(V^.HdrLen);
   End;
  Until MemPos(V^.HdrBuf,V^.HdrLen,#13#10#13#10)>=0;
  L:=MemStr(V^.HdrBuf,0,V^.HdrLen);
  V^.HdrLen:=0;
  If Pos(' 200',L)=0 Then Begin
   Fail('ConnectException','Le mandataire a refuse le tunnel : '+Copy(L,1,40));
   Exit;
  End;
 End;
  { Poignee de main TLS (nom du serveur pour SNI) }
 For I:=1 to Length(V^.Host)do Z[I-1]:=Ord(V^.Host[I]);
 Z[Length(V^.Host)]:=0;
 If TlsOpen(Sk,LongInt(@Z))<0 Then Begin
  FillChar(E,SizeOf(E),0);
  TlsError(LongInt(@E),SizeOf(E)-1);
  L:='';
  I:=0;
  While(I<199)and(E[I]<>0)do Begin
   L:=L+Chr(E[I]);
   Inc(I);
  End;
  Fail('SSLHandshakeException','Echec de la negociation TLS : '+L);
  Exit;
 End;
 V^.ConnMs:=V^.ConnMs+(NowMs-V^.TConnStart);
 V^.Connected:=True;
 V^.ConnHost:=ConnKey(V);
  { Requete }
 If TlsSend(1,LongInt(V^.ReqBuf),V^.ReqLen)<>V^.ReqLen Then Begin
  TlsClose(1);
  Fail('SSLException','Erreur d''ecriture TLS');
  Exit;
 End;
 V^.ReqPos:=V^.ReqLen;
 Inc(V^.SentBytes,V^.ReqLen);
  { Reponse }
 StartRecv(V);
 Repeat
  N:=TlsRecv(1,LongInt(RecvTmp),RecvTmpSize);
  If N>0 Then Begin
   If V^.TFirst=0 Then V^.TFirst:=NowMs;
   Inc(V^.RecvBytes,N);
   R:=FeedResponse(V,RecvTmp,N);
   If R=1 Then Break;
   If R<0 Then Begin
    TlsClose(1);
    Fail('ProtocolException',V^.ErrMsg);
    Exit;
   End;
  End
   Else
  If N=0 Then Begin
   If V^.HdrDone and(V^.BodyMode=bmClose)Then Break;
   TlsClose(1);
   If V^.RecvBytes=0 Then Fail('NoHttpResponseException','Le serveur n''a pas repondu')
                     Else Fail('ConnectionClosedException','Connexion fermee avant la fin de la reponse');
   Exit;
  End
   Else
  Begin
   TlsClose(1);
   Fail('SSLException','Erreur de lecture TLS');
   Exit;
  End;
  If NowMs>=V^.Deadline Then Begin
   TlsClose(1);
   Fail('SocketTimeoutException','Delai de reponse depasse (Read timed out)');
   Exit;
  End;
  EngineYield;
 Until False;
 TlsClose(1);
 V^.ConnClose:=True;
 HttpDone(V);
End;

 { Demarre (ou poursuit apres une redirection) une requete HTTP }
Procedure HttpGo(V:PVU;Const U:String);
Var
 S:PStep;
Begin
 S:=Steps[V^.StepIdx];
 If Not ParseUrl(U,V^.Tls,V^.Host,V^.Port,V^.Path)Then Begin
  V^.Url:=U;
  SampleFail(V,'MalformedURLException','URL invalide : '+U);
  Exit;
 End;
 V^.Url:=U;
 If Not NetInit Then Begin
  SampleFail(V,'SocketException','Initialisation du reseau impossible');
  Exit;
 End;
 If RecvTmp=NIL Then GetMem(RecvTmp,RecvTmpSize);
 BuildRequest(V,S);
 If V^.Tls Then Begin
  HttpsSync(V);
  Exit;
 End;
 V^.HdrLen:=0;
 V^.HdrDone:=False;
 If V^.Connected and(V^.ConnHost=ConnKey(V))and UseKeepAlive and S^.KeepAlive Then Begin
  V^.Reused:=True;
  V^.Deadline:=NowMs+StepTimeout(S);
  V^.State:=vsSend;
  V^.PollEv:=2;
  DoSend(V);
 End
  Else
 Begin
  If V^.Connected or(V^.Sock<>-1)Then CloseConn(V);
  V^.Reused:=False;
  HttpConnect(V);
 End;
End;

Procedure HttpDone(V:PVU);
Var
 S:PStep;
Begin
 S:=Steps[V^.StepIdx];
 If V^.ConnClose or Not UseKeepAlive or Not S^.KeepAlive Then CloseConn(V);
 If S^.Follow and((V^.Status=301)or(V^.Status=302)or(V^.Status=303)or(V^.Status=307)or(V^.Status=308))and(V^.Location<>'')and(V^.Redirects<10)Then Begin
  Inc(V^.Redirects);
  If(V^.Status=303)or(((V^.Status=301)or(V^.Status=302))and(V^.Method<>'GET')and(V^.Method<>'HEAD'))Then Begin
   V^.Method:='GET';
   V^.SendBody:=False;
  End;
  V^.Retried:=False;
  HttpGo(V,ResolveLocation(V,V^.Location));
  Exit;
 End;
 CompleteSample(V,True,V^.Status,IStr(V^.Status),V^.StatusMsg,'');
End;

Procedure StartHttp(V:PVU;S:PStep);
Var
 U,Form:String;
Begin
 U:=StepUrl(V,S,Form);
 V^.FormBody:=Form;
 V^.Method:=S^.Method;
 V^.SendBody:=True;
 V^.Redirects:=0;
 V^.Retried:=False;
 HttpGo(V,U);
End;

Procedure StartTcp(V:PVU;S:PStep);
Var
 Data:String;
 HP:String;
Begin
 V^.IsTcp:=True;
 V^.Tls:=False;
 HP:=Subst(V,PS(S^.Url));
 ParseHostPort(HP,V^.Host,V^.Port,23);
 V^.Url:='tcp://'+V^.Host+':'+IStr(V^.Port);
 If Not NetInit Then Begin
  SampleFail(V,'SocketException','Initialisation du reseau impossible');
  Exit;
 End;
 If RecvTmp=NIL Then GetMem(RecvTmp,RecvTmpSize);
 Data:=Unescape(Subst(V,PS(S^.Params)));
 If V^.ReqBuf<>NIL Then FreeMem(V^.ReqBuf,V^.ReqCap);
 V^.ReqCap:=Length(Data)+16;
 GetMem(V^.ReqBuf,V^.ReqCap);
 V^.ReqLen:=0;
 V^.ReqPos:=0;
 ReqAdd(V,Data);
 CloseConn(V);
 HttpConnect(V);
End;

 { Traitement d'un evenement reseau pour une unite virtuelle }
Procedure VUOnIO(V:PVU;Ev:Byte);
Var
 E:LongInt;
Begin
 Case V^.State of
  vsConnect:If(Ev and 6)<>0 Then Begin
   E:=NetSockError(V^.Sock);
   If E<>0 Then NetFail(V,E)
           Else OnConnected(V);
  End;
  vsSend:DoSend(V);
  vsRecv:DoRecv(V);
 End;
End;

 { Depassement de delai }
Procedure VUTimeout(V:PVU);
Begin
 If V^.IsTcp and(V^.State=vsRecv)Then Begin
  TcpDone(V,False,True);
  Exit;
 End;
 If V^.State=vsConnect Then SampleFail(V,'ConnectTimeoutException','Delai de connexion depasse')
                       Else SampleFail(V,'SocketTimeoutException','Delai de reponse depasse (Read timed out)');
End;

{ -------------------------------------------------------------------
  Lecture des donnees CSV (CSV Data Set Config)
  ------------------------------------------------------------------- }

 { Retourne False si l'unite doit s'arreter (fin de fichier) }
Function ReadCsvFor(V:PVU):Boolean;
Var
 C:PCsv;
 Line,Name,Value:String;
 I,N:Integer;
 Eof_:Boolean;
Begin
 ReadCsvFor:=True;
 C:=CsvList;
 While C<>NIL do Begin
  If((C^.Group=0)or(C^.Group=V^.Group))and Not C^.Disabled Then Begin
   If Not C^.IsOpen and Not C^.AtEnd Then Begin
    Assign(C^.F,C^.FileName);
    {$I-}Reset(C^.F);{$I+}
    If IOResult<>0 Then Begin
     WriteLn(Cons,'Avertissement : fichier CSV introuvable ',C^.FileName);
     C^.AtEnd:=True;
    End
     Else
    Begin
     C^.IsOpen:=True;
     If(Trim(C^.Names)='')and Not EOF(C^.F)Then ReadLn(C^.F,C^.Names);
    End;
   End;
   If C^.IsOpen Then Begin
    Eof_:=EOF(C^.F);
    If Eof_ and C^.Recycle Then Begin
     Close(C^.F);
     Reset(C^.F);
     Eof_:=EOF(C^.F);
    End;
    If Eof_ Then Begin
     If C^.StopThread Then Begin
      ReadCsvFor:=False;
      Exit;
     End;
     Line:='';
     N:=FieldCount(C^.Names,',');
     For I:=1 to N do SetVUVar(V,Trim(FieldOf(C^.Names,',',I)),'<EOF>');
    End
     Else
    Begin
     ReadLn(C^.F,Line);
     N:=FieldCount(C^.Names,',');
     For I:=1 to N do Begin
      Name:=Trim(FieldOf(C^.Names,',',I));
      Value:=FieldOf(Line,C^.Delim,I);
      If(Length(Value)>=2)and(Value[1]='"')and(Value[Length(Value)]='"')Then
       Value:=Copy(Value,2,Length(Value)-2);
      If Name<>''Then SetVUVar(V,Name,Value);
     End;
    End;
   End;
  End;
  C:=C^.Next;
 End;
End;

{ -------------------------------------------------------------------
  Minuteries
  ------------------------------------------------------------------- }

Function TimerValue(K:Byte;D,R:LongInt):Real;
Var
 U1,U2,Z:Real;
Begin
 Case K of
  tkConstant:TimerValue:=D;
  tkUniform:TimerValue:=D+Random*R;
  tkGaussian:Begin
   U1:=Random;
   If U1<1E-9 Then U1:=1E-9;
   U2:=Random;
   Z:=Sqrt(-2.0*Ln(U1))*Cos(2.0*Pi*U2);
   TimerValue:=MaxR(0,D+Z*R);
  End;
  Else TimerValue:=0;
 End;
End;

Function ComputeDelay(V:PVU;S:PStep):Real;
Var
 G:PGroup;
 D,N,Start,Interval:Real;
Begin
 G:=Groups[V^.Group];
 If IgnoreTimers Then Begin
  ComputeDelay:=0;
  Exit;
 End;
 D:=TimerValue(G^.TimerKind,G^.TimerDelay,G^.TimerRange)+
    TimerValue(S^.TimerKind,S^.TimerDelay,S^.TimerRange);
 If G^.Throughput>0 Then Begin
  Interval:=60000.0/G^.Throughput;
  N:=NowMs;
  Start:=MaxR(N+D,G^.NextPace);
  D:=Start-N;
  G^.NextPace:=Start+Interval;
 End;
 ComputeDelay:=D;
End;

{ -------------------------------------------------------------------
  Cycle de vie des unites virtuelles
  ------------------------------------------------------------------- }

Procedure VUFinish(V:PVU);
Var
 G:PGroup;
Begin
 If V^.State=vsDone Then Exit;
 G:=Groups[V^.Group];
 CloseTransaction(V);
 CloseConn(V);
 FreeBuffers(V);
 If V^.WasStarted Then Begin
  Dec(ActiveVU);
  Inc(FinishedVU);
 End;
 Inc(G^.Finished);
 V^.State:=vsDone;
End;

Procedure VUStartRun(V:PVU);
Var
 G:PGroup;
Begin
 G:=Groups[V^.Group];
 V^.WasStarted:=True;
 Inc(ActiveVU);
 Inc(StartedVU);
 Inc(G^.Started);
 V^.Iter:=1;
 V^.StepIdx:=G^.FirstStep;
 V^.State:=vsReady;
 V^.TimerDone:=False;
 If Not ReadCsvFor(V)Then V^.StopNow:=True;
End;

Function VUNewIteration(V:PVU):Boolean;
Var
 G:PGroup;
Begin
 G:=Groups[V^.Group];
 VUNewIteration:=False;
 CloseTransaction(V);
 Inc(V^.Iter);
 If(G^.Loops>0)and(V^.Iter>G^.Loops)Then Exit;
 V^.StepIdx:=G^.FirstStep;
 If Not ReadCsvFor(V)Then Exit;
 VUNewIteration:=True;
End;

Procedure StartSampler(V:PVU;S:PStep);
Begin
 If S^.LabelIdx>0 Then V^.LabelIdx:=S^.LabelIdx
                  Else V^.LabelIdx:=LabelGet(Subst(V,S^.Name),False);
 V^.T0:=NowMs;
 V^.TFirst:=0;
 V^.ConnMs:=0;
 V^.RecvBytes:=0;
 V^.SentBytes:=0;
 V^.Status:=0;
 V^.StatusMsg:='';
 V^.HdrLen:=0;
 V^.HdrDone:=False;
 V^.BodyLen:=0;
 V^.ErrMsg:='';
 V^.IsTcp:=False;
 V^.UseWorker:=False;
 V^.WinAccum:=0;
 V^.WinLat:=-1;
 V^.Url:='';
 Case S^.Kind of
  skFile:RunFile(V,S);
  skExec:RunExec(V,S);
  skDns:RunDns(V,S);
  skHttp:StartHttp(V,S);
  skTcp:StartTcp(V,S);
 End;
End;

 { Execute les elements du plan jusqu'au prochain echantillonneur }
Procedure VUAdvance(V:PVU);
Var
 S,B:PStep;
 G:PGroup;
 D:Real;
 Guard:Integer;
 Sk:Boolean;
Begin
 G:=Groups[V^.Group];
 Guard:=0;
 While V^.State=vsReady do Begin
  Inc(Guard);
  If Guard>StepCount*2+20 Then Begin
   V^.State:=vsTimer;
   V^.WakeAt:=NowMs+1;
   Exit;
  End;
  If StopRequested or V^.StopNow or((V^.StopAt>0)and(NowMs>=V^.StopAt))Then Begin
   VUFinish(V);
   Exit;
  End;
  If V^.StepIdx>G^.LastStep Then Begin
   If Not VUNewIteration(V)Then Begin
    VUFinish(V);
    Exit;
   End;
   Continue;
  End;
  S:=Steps[V^.StepIdx];
   { Element desactive : il est ignore avec tout son contenu }
  If S^.Skip Then Begin
   If IsBlockBegin(S^.Kind)and(S^.TxMatch>0)Then V^.StepIdx:=S^.TxMatch+1
                                            Else Inc(V^.StepIdx);
   Continue;
  End;
  If S^.Kind=skTxEnd Then Begin
   CloseTransaction(V);
   Inc(V^.StepIdx);
   Continue;
  End;
   { Fin d'un controleur logique }
  If S^.Kind=skCtlEnd Then Begin
   B:=NIL;
   If S^.TxMatch>0 Then B:=Steps[S^.TxMatch];
   If B=NIL Then Inc(V^.StepIdx) Else
   If B^.Kind=skLoop Then Begin
    Inc(V^.LoopCnt[B^.Depth]);
    If(B^.Size<0)or(V^.LoopCnt[B^.Depth]<B^.Size)Then V^.StepIdx:=S^.TxMatch+1
                                                 Else Inc(V^.StepIdx);
   End
    Else
   If B^.Kind=skWhile Then Begin
    V^.Back:=True;
    V^.StepIdx:=S^.TxMatch;
   End
    Else
   Inc(V^.StepIdx);
   Continue;
  End;
  Sk:=(S^.Once and(V^.Iter>1))or((PS(S^.Cond)<>'')and Not EvalCond(V,PS(S^.Cond)));
  Case S^.Kind of
   skOnce:Sk:=V^.Iter>1;
   skLoop:Sk:=Sk or(S^.Size=0);
   skWhile:If PS(S^.Cond)=''Then Sk:=V^.Back and Not V^.LastOk;
  End;
  If S^.Kind=skWhile Then V^.Back:=False;
  If Sk Then Begin
   If IsBlockBegin(S^.Kind)and(S^.TxMatch>0)Then V^.StepIdx:=S^.TxMatch+1
                                            Else Inc(V^.StepIdx);
   Continue;
  End;
  If S^.Kind in[skOnce,skIf,skLoop,skWhile,skSimple]Then Begin
   If S^.Kind=skLoop Then V^.LoopCnt[S^.Depth]:=0;
   Inc(V^.StepIdx);
   Continue;
  End;
  If S^.Kind=skTxBegin Then Begin
   CloseTransaction(V);
   V^.TxActive:=True;
   V^.TxStart:=NowMs;
   V^.TxOk:=True;
   V^.TxBytes:=0;
   V^.TxSent:=0;
   V^.TxCount:=0;
   V^.TxFail:=0;
   V^.TxMsg:='';
   If S^.LabelIdx>0 Then V^.TxLabel:=S^.LabelIdx
                    Else V^.TxLabel:=LabelGet(Subst(V,S^.Name),True);
   Inc(V^.StepIdx);
   Continue;
  End;
  If S^.Kind=skPause Then Begin
   If Not V^.TimerDone Then Begin
    V^.TimerDone:=True;
    V^.State:=vsTimer;
    V^.WakeAt:=NowMs+S^.Size;
    Exit;
   End;
   V^.TimerDone:=False;
   Inc(V^.StepIdx);
   Continue;
  End;
  If Not V^.TimerDone Then Begin
   D:=ComputeDelay(V,S);
   If D>=1 Then Begin
    V^.TimerDone:=True;
    V^.State:=vsTimer;
    V^.WakeAt:=NowMs+D;
    Exit;
   End;
  End;
  V^.TimerDone:=False;
  StartSampler(V,S);
  Exit;
 End;
End;

{ -------------------------------------------------------------------
  Execution du test
  ------------------------------------------------------------------- }

Procedure FreeVUs;
Var
 I,J:LongInt;
Begin
 For I:=1 to VUCount do If VUs[I]<>NIL Then Begin
  CloseConn(VUs[I]);
  FreeBuffers(VUs[I]);
  For J:=1 to MaxVars do FreePStr(VUs[I]^.Vars[J]);
  FreePStr(VUs[I]^.Cookies);
  Dispose(VUs[I]);
  VUs[I]:=NIL;
 End;
 VUCount:=0;
End;

Procedure ActivateGroup(G:Integer;Now:Real);
Var
 I:LongInt;
Begin
 Groups[G]^.Activated:=True;
 Groups[G]^.ActivateAt:=Now;
 Groups[G]^.NextPace:=Now;
 For I:=1 to VUCount do If VUs[I]^.Group=G Then Begin
  VUs[I]^.WakeAt:=Now+VUs[I]^.RelWake;
  If VUs[I]^.RelStop>0 Then VUs[I]^.StopAt:=Now+VUs[I]^.RelStop
                       Else VUs[I]^.StopAt:=0;
 End;
End;

Function PrepareRun:Boolean;
Var
 G,I:Integer;
 T:LongInt;
 V:PVU;
 C:PCsv;
Begin
 PrepareRun:=False;
 If Not PlanLoaded Then Begin
  WriteLn(Cons,'Aucun plan de test charge.');
  Exit;
 End;
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  If OvThreads>0 Then Threads:=OvThreads;
  If OvLoops<>0 Then Loops:=OvLoops;
  If OvRampUp>=0 Then RampUp:=OvRampUp;
  If OvDuration>0 Then Begin
   Duration:=OvDuration;
   If OvLoops=0 Then Loops:=-1;
  End;
 End;
 If ValidatePlan>0 Then Begin
  WriteLn(Cons,'Le plan de test contient des erreurs : execution annulee.');
  Exit;
 End;
 ClearResults;
 FreeVUs;
 C:=CsvList;
 While C<>NIL do Begin
  If C^.IsOpen Then Close(C^.F);
  C^.IsOpen:=False;
  C^.AtEnd:=False;
  C:=C^.Next;
 End;
 For I:=1 to StepCount do With Steps[I]^ do Begin
  LabelIdx:=-1;
  If(Kind in[skHttp,skTcp,skFile,skExec,skDns,skTxBegin])and(Pos('${',Name)=0)and Not Skip Then
   LabelIdx:=LabelGet(Name,Kind=skTxBegin);
 End;
 ActiveVU:=0;
 StartedVU:=0;
 FinishedVU:=0;
 For G:=1 to GroupCount do With Groups[G]^ do Begin
  Started:=0;
  Finished:=0;
  Activated:=False;
  NextPace:=0;
  If Not Disabled Then For T:=1 to Threads do Begin
   If VUCount>=MaxVU Then Begin
    WriteLn(Cons,'Nombre maximal d''unites virtuelles atteint (',MaxVU,').');
    Threads:=T-1;
    Break;
   End;
   New(V);
   FillChar(V^,SizeOf(TVU),0);
   Inc(VUCount);
   VUs[VUCount]:=V;
   V^.Num:=VUCount;
   V^.GNum:=T;
   V^.Group:=G;
   V^.State:=vsWaitStart;
   V^.Sock:=-1;
   V^.LabelIdx:=1;
   V^.RelWake:=Delay*1000.0+RampUp*1000.0*(T-1)/Threads;
   If Duration>0 Then V^.RelStop:=Delay*1000.0+Duration*1000.0
                 Else V^.RelStop:=0;
   V^.WakeAt:=1E30;
  End;
 End;
 PrepareRun:=True;
End;

Function RunTest:Boolean;
Var
 SaveJtlName:String;
 I,K:LongInt;
 G:Integer;
 V:PVU;
 Now,NextWake:Real;
 AllDone,AnyReady,Prev:Boolean;
Begin
 RunTest:=False;
 If Not PrepareRun Then Exit;
 StopSignal:=0;
 StopRequested:=False;
 AbortTest:=False;
 GlobalCounter:=0;
 SaveJtlName:=JtlName;
 If JtlName=''Then JtlName:=ListenerFile(lkWriter);
 OpenOutputs;
 EpochNow(EpochSec,EpochMs);
 StartDateStr:=DateTimeStr;
 TimerBase:=RawMs;
 LastSummary:=0;
 If Not Quiet Then Begin
  WriteLn(Cons,'Debut du test "',PlanName,'" le ',StartDateStr,' : ',VUCount,' unite(s) virtuelle(s), ',
          GroupCount,' groupe(s).');
   If Not GuiActive Then WriteLn(Cons,'Le test s''arrete de lui-meme a la fin du plan (ou de /DURATION).');
 End;
 InstallStopHandler;
 For G:=1 to GroupCount do If Not SerialGroups or(G=1)Then ActivateGroup(G,0);
 Repeat
  Now:=NowMs;
  If(StopSignal>0)and Not StopRequested Then Begin
   StopRequested:=True;
   If Not Quiet Then WriteLn(Cons,'Arret demande : fin des echantillons en cours...');
  End;
  If(StopSignal>1)and Not AbortTest Then Begin
   AbortTest:=True;
   If Not Quiet Then WriteLn(Cons,'Interruption immediate du test.');
  End;
  AllDone:=True;
  AnyReady:=False;
  NextWake:=Now+100;
   PollClear;
  For I:=1 to VUCount do Begin
   V:=VUs[I];
   If V^.State=vsDone Then Continue;
   AllDone:=False;
   Case V^.State of
    vsWaitStart:Begin
     If StopRequested Then VUFinish(V) Else
     If Now>=V^.WakeAt Then VUStartRun(V) Else
     If V^.WakeAt<NextWake Then NextWake:=V^.WakeAt;
    End;
    vsTimer:Begin
     If StopRequested or(Now>=V^.WakeAt)or((V^.StopAt>0)and(Now>=V^.StopAt))Then V^.State:=vsReady
      Else
     If V^.WakeAt<NextWake Then NextWake:=V^.WakeAt;
    End;
    vsWorker:Begin
    End;
    vsConnect,vsProxy,vsTls,vsSend,vsRecv:Begin
      If AbortTest Then SampleFail(V,'InterruptedException','Test interrompu') Else
      If Now>=V^.Deadline Then VUTimeout(V)
       Else
      Begin
       PollAdd(V^.Sock,V^.PollEv,I);
       If V^.Deadline<NextWake Then NextWake:=V^.Deadline;
      End;
    End;
   End;
   If V^.State=vsReady Then Begin
    VUAdvance(V);
    If V^.State=vsReady Then AnyReady:=True;
    If V^.State in[vsConnect,vsProxy,vsTls,vsSend,vsRecv]Then Begin
     PollAdd(V^.Sock,V^.PollEv,I);
     If V^.Deadline<NextWake Then NextWake:=V^.Deadline;
    End;
    If(V^.State=vsTimer)and(V^.WakeAt<NextWake)Then NextWake:=V^.WakeAt;
    If V^.State=vsWorker Then NextWake:=Now;
   End;
  End;
  If AllDone Then Break;
   { Groupes consecutifs }
  If SerialGroups Then For G:=2 to GroupCount do If Not Groups[G]^.Activated Then Begin
   Prev:=Groups[G-1]^.Activated and(Groups[G-1]^.Disabled or
         (Groups[G-1]^.Finished>=Groups[G-1]^.Threads));
   If Prev Then ActivateGroup(G,NowMs);
   Break;
  End;
  K:=Round(NextWake-NowMs);
  If AnyReady or(K<0)Then K:=0;
  If K>100 Then K:=100;
   If NetPoll(K)>0 Then Begin
    For I:=1 to PollN do If PollR[I]<>0 Then Begin
     V:=VUs[PollV[I]];
     If V^.Sock=PollS[I]Then VUOnIO(V,PollR[I]);
    End;
   End;
  PollKeyboard;
  SummaryTick(False);
   If GuiActive Then GuiPump;
 Until False;
 TestEndMs:=NowMs;
 EndDateStr:=DateTimeStr;
 RemoveStopHandler;
 SummaryTick(True);
 FreeVUs;
 CloseOutputs;
 JtlName:=SaveJtlName;
 HaveResults:=True;
 ResultSource:='Test "'+PlanName+'" du '+StartDateStr;
 If Not Quiet Then Begin
  WriteLn(Cons,'Fin du test le ',EndDateStr,' (duree ',FmtDuration(TestEndMs),').');
  If SamplesLost>0 Then WriteLn(Cons,'Avertissement : ',SamplesLost,
    ' echantillon(s) non conserve(s) en memoire (statistiques globales exactes, centiles approximatifs).');
 End;
 RunTest:=True;
End;

{ ====================================================================
  Rapports : statistiques agregees, APDEX, graphiques (console, SVG,
  GDI sous Windows, VGA sous DOS) et tableau de bord HTML.
  ==================================================================== }

Const
 SeriesColors:Array[1..MaxSeries] of Byte=(9,12,10,13,6,3);
 RGBHex:Array[0..15] of String[7]=(
  '#222222','#1f3a93','#2e7d32','#00838f','#c62828','#6a1b9a','#ef6c00','#dcdcdc',
  '#757575','#1e88e5','#43a047','#26c6da','#e53935','#8e24aa','#fdd835','#ffffff');

Var
 ChCnt:Array[1..MaxSeries,0..MaxPts] of LongInt;
 ChLbl:Array[1..MaxSeries] of Integer;
 GrPolyX,GrPolyY:LongInt;
 GrPolyFirst:Boolean;
 GrPolyColor:Byte;

{ -------------------------------------------------------------------
  Statistiques derivees
  ------------------------------------------------------------------- }

Function StatAvg(Var L:TLabelStat):Real;
Begin
 If L.Count>0 Then StatAvg:=L.SumElapsed/L.Count
              Else StatAvg:=0;
End;

Function StatErrPct(Var L:TLabelStat):Real;
Begin
 If L.Count>0 Then StatErrPct:=L.Errors*100.0/L.Count
              Else StatErrPct:=0;
End;

Function StatSpanSec(Var L:TLabelStat):Real;
Var
 S:Real;
Begin
 If L.Count=0 Then S:=1
              Else S:=(L.LastEnd-L.FirstTS)/1000.0;
 If S<0.001 Then S:=0.001;
 StatSpanSec:=S;
End;

Function StatRate(Var L:TLabelStat):Real;
Begin
 StatRate:=L.Count/StatSpanSec(L);
End;

Function StatStdDev(Var L:TLabelStat):Real;
Var
 A,V:Real;
Begin
 If L.Count<2 Then StatStdDev:=0
  Else
 Begin
  A:=L.SumElapsed/L.Count;
  V:=L.SumSq/L.Count-A*A;
  If V<0 Then V:=0;
  StatStdDev:=Sqrt(V);
 End;
End;

 { APDEX d'une etiquette (0 = toutes hors transactions) }
Function Apdex(Lbl:Integer):Real;
Var
 I,N:LongInt;
 Sat,Tol:Real;
 S:TSample;
Begin
 N:=0;
 Sat:=0;
 Tol:=0;
 For I:=0 to SampleCount-1 do Begin
  GetSample(I,S);
  If((Lbl=0)and Not Labels[S.Lbl].IsTx)or(S.Lbl=Lbl)Then Begin
   Inc(N);
   If S.Ok Then Begin
    If S.Elapsed<=ApdexT Then Sat:=Sat+1 Else
    If S.Elapsed<=ApdexF Then Tol:=Tol+1;
   End;
  End;
 End;
 If N=0 Then Apdex:=0
        Else Apdex:=(Sat+Tol/2)/N;
End;

Function ApdexRating(A:Real):String;
Begin
 If A>=0.94 Then ApdexRating:='Excellent' Else
 If A>=0.85 Then ApdexRating:='Bon' Else
 If A>=0.70 Then ApdexRating:='Passable' Else
 If A>=0.50 Then ApdexRating:='Mediocre'
            Else ApdexRating:='Inacceptable';
End;

Function MaxEndTS:LongInt;
Var
 I:Integer;
 M:LongInt;
Begin
 M:=Total.LastEnd;
 For I:=1 to LabelCount do If Labels[I].LastEnd>M Then M:=Labels[I].LastEnd;
 MaxEndTS:=M;
End;

{ -------------------------------------------------------------------
  Rapport agrege en mode console (Aggregate Report)
  ------------------------------------------------------------------- }

Procedure PrintStatRow(Var L:TLabelStat;Lbl:Integer);
Var
 N:LongInt;
Begin
 N:=HistBuild(Lbl);
 If L.Count=0 Then L.MinE:=0;
 WriteLn(Cons,PadR(Copy(L.Name,1,22),22),PadL(IStr(L.Count),8),PadL(RStr(StatAvg(L),0),7),
         PadL(IStr(HistPct(N,50)),7),PadL(IStr(HistPct(N,90)),7),PadL(IStr(HistPct(N,95)),7),
         PadL(IStr(HistPct(N,99)),7),PadL(IStr(L.MinE),6),PadL(IStr(L.MaxE),7),
         PadL(RStr(StatErrPct(L),2)+'%',8),PadL(RStr(StatRate(L),1),9),
         PadL(RStr(L.SumBytes/1024.0/StatSpanSec(L),1),8));
End;

Procedure PrintAggregate;
Var
 I:Integer;
 A:Real;
Begin
 WriteLn(Cons);
 WriteLn(Cons,'RAPPORT AGREGE (temps en millisecondes)');
 WriteLn(Cons,PadR('Etiquette',22),PadL('Echant.',8),PadL('Moy.',7),PadL('Med.',7),PadL('90%',7),
         PadL('95%',7),PadL('99%',7),PadL('Min',6),PadL('Max',7),PadL('Erreur',8),
         PadL('Debit/s',9),PadL('Ko/s',8));
 WriteLn(Cons,Dashes(103));
 For I:=1 to LabelCount do If Labels[I].Count>0 Then PrintStatRow(Labels[I],I);
 WriteLn(Cons,Dashes(103));
 PrintStatRow(Total,0);
 If Total.Count>0 Then Begin
  A:=Apdex(0);
  WriteLn(Cons);
  WriteLn(Cons,'APDEX (T=',ApdexT,' ms, F=',ApdexF,' ms) : ',RStr(A,3),' - ',ApdexRating(A));
  WriteLn(Cons,'Ecart type : ',RStr(StatStdDev(Total),1),' ms   Latence moyenne : ',
          RStr(Total.SumLatency/Total.Count,1),' ms   Connexion moyenne : ',
          RStr(Total.SumConnect/Total.Count,1),' ms');
  WriteLn(Cons,'Octets recus : ',RStr(Total.SumBytes,0),'   Octets envoyes : ',RStr(Total.SumSent,0),
          '   Unites actives max : ',MaxThreadsSeen);
 End;
 If ErrCount>0 Then Begin
  WriteLn(Cons);
  WriteLn(Cons,'ERREURS');
  For I:=1 to ErrCount do If I<=15 Then
   WriteLn(Cons,PadL(IStr(Errs[I].Count),7),'  ',Copy(Labels[Errs[I].Lbl].Name,1,24),' : ',
           Copy(Errs[I].Code,1,60),' ',Copy(Errs[I].Msg,1,70));
  If ErrCount>15 Then WriteLn(Cons,'  ... ',ErrCount-15,' autre(s) type(s) d''erreur');
  If ErrOther>0 Then WriteLn(Cons,'  ... ',ErrOther,' autre(s) erreur(s) non classee(s)');
 End;
End;

Var
 AcF:Text; { global : OS2PC ecrit mal un Text local lu dans une routine imbriquee }

Function WriteAggregateCsv(Const FileName:String):Boolean;
Var
 I:Integer;

 Procedure Row(Var L:TLabelStat;Lbl:Integer);
 Var
  N:LongInt;
 Begin
  N:=HistBuild(Lbl);
  If L.Count=0 Then L.MinE:=0;
  WriteLn(AcF,CsvQ(L.Name),',',L.Count,',',Round(StatAvg(L)),',',HistPct(N,50),',',HistPct(N,90),',',
          HistPct(N,95),',',HistPct(N,99),',',L.MinE,',',L.MaxE,',',RStr(StatErrPct(L),3),'%,',
          RStr(StatRate(L),3),',',RStr(L.SumBytes/1024.0/StatSpanSec(L),2),',',
          RStr(L.SumSent/1024.0/StatSpanSec(L),2));
 End;

Begin
 WriteAggregateCsv:=False;
 Assign(AcF,FileName);
 {$I-}Rewrite(AcF);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(AcF,'Label,# Samples,Average,Median,90% Line,95% Line,99% Line,Min,Max,Error %,',
         'Throughput,Received KB/sec,Sent KB/sec');
 For I:=1 to LabelCount do If Labels[I].Count>0 Then Row(Labels[I],I);
 Row(Total,0);
 Close(AcF);
 WriteAggregateCsv:=True;
End;

{ -------------------------------------------------------------------
  Preparation des donnees des graphiques
  ------------------------------------------------------------------- }

Function NiceBucket(Span:LongInt;MaxPoints:Integer):LongInt;
Const
 Steps:Array[1..17] of LongInt=(200,500,1000,2000,5000,10000,15000,30000,60000,120000,
                                300000,600000,900000,1800000,3600000,7200000,14400000);
Var
 I:Integer;
Begin
 For I:=1 to 17 do If Span div Steps[I]<MaxPoints Then Begin
  NiceBucket:=Steps[I];
  Exit;
 End;
 NiceBucket:=Span div MaxPoints+1;
End;

Procedure ChReset(Const Title,YUnit:String;XKind:Byte;Bars:Boolean);
Var
 S,I:Integer;
Begin
 ChTitle:=Title;
 ChYUnit:=YUnit;
 ChXKind:=XKind;
 ChBucket:=0;
 ChBars:=Bars;
 ChNS:=0;
 ChN:=0;
 For S:=1 to MaxSeries do Begin
  ChSName[S]:='';
  ChColor[S]:=SeriesColors[S];
  ChLbl[S]:=0;
  For I:=0 to MaxPts do Begin
   ChData[S,I]:=0;
   ChCnt[S,I]:=0;
  End;
 End;
End;

 { Choisit les etiquettes les plus frequentes (hors transactions) }
Procedure PickTopLabels(MaxN:Integer;First:Integer);
Var
 I,J,K:Integer;
 Used:Boolean;
Begin
 For J:=First to First+MaxN-1 do If J<=MaxSeries Then Begin
  ChLbl[J]:=0;
  For I:=1 to LabelCount do If Not Labels[I].IsTx and(Labels[I].Count>0)Then Begin
   Used:=False;
   For K:=1 to J-1 do If ChLbl[K]=I Then Used:=True;
   If Not Used and((ChLbl[J]=0)or(Labels[I].Count>Labels[ChLbl[J]].Count))Then ChLbl[J]:=I;
  End;
  If ChLbl[J]=0 Then Exit;
  ChNS:=J;
  ChSName[J]:=Copy(Labels[ChLbl[J]].Name,1,40);
 End;
End;

Procedure PrepTimeSeries(Kind:Byte;MaxPoints:Integer;Detail:Boolean);
Var
 Span,B,I,Idx:LongInt;
 S:TSample;
 K:Integer;
 Sec:Real;
Begin
 If MaxPoints>MaxPts Then MaxPoints:=MaxPts;
 If MaxPoints<2 Then MaxPoints:=2;
 Span:=MaxEndTS;
 If Span<1000 Then Span:=1000;
 B:=NiceBucket(Span,MaxPoints);
 Case Kind of
  gkRespTime:ChReset('Temps de reponse dans le temps','ms',0,Not Detail);
  gkThroughput:ChReset('Transactions par seconde','tps',0,Not Detail);
  gkThreads:ChReset('Unites virtuelles actives','unites',0,Not Detail);
  gkBytes:ChReset('Debit reseau','Ko/s',0,Not Detail);
 End;
 ChBucket:=B;
 ChN:=Span div B+1;
 If ChN>MaxPoints Then ChN:=MaxPoints;
 For I:=0 to ChN-1 do ChXv[I]:=1.0*I*B;
 Case Kind of
  gkRespTime:Begin
   ChNS:=1;
   ChSName[1]:='Ensemble';
   ChLbl[1]:=0;
   If Detail Then PickTopLabels(5,2);
  End;
  gkThroughput:Begin
   ChNS:=2;
   ChSName[1]:='Succes';
   ChSName[2]:='Erreurs';
   ChColor[1]:=10;
   ChColor[2]:=12;
  End;
  gkThreads:Begin
   ChNS:=1;
   ChSName[1]:='Unites actives';
  End;
  gkBytes:Begin
   ChNS:=2;
   ChSName[1]:='Recus';
   ChSName[2]:='Envoyes';
  End;
 End;
 For I:=0 to SampleCount-1 do Begin
  GetSample(I,S);
  Idx:=S.TS div B;
  If Idx<0 Then Idx:=0;
  If Idx>=ChN Then Idx:=ChN-1;
  Case Kind of
   gkRespTime:Begin
    If Not Labels[S.Lbl].IsTx Then Begin
     ChData[1,Idx]:=ChData[1,Idx]+S.Elapsed;
     Inc(ChCnt[1,Idx]);
    End;
    For K:=2 to ChNS do If ChLbl[K]=S.Lbl Then Begin
     ChData[K,Idx]:=ChData[K,Idx]+S.Elapsed;
     Inc(ChCnt[K,Idx]);
    End;
   End;
   gkThroughput:If Not Labels[S.Lbl].IsTx Then Begin
    Idx:=(S.TS+S.Elapsed)div B;
    If Idx>=ChN Then Idx:=ChN-1;
    If S.Ok Then ChData[1,Idx]:=ChData[1,Idx]+1
            Else ChData[2,Idx]:=ChData[2,Idx]+1;
   End;
   gkThreads:Begin
    If S.Active>ChData[1,Idx]Then ChData[1,Idx]:=S.Active;
   End;
   gkBytes:If Not Labels[S.Lbl].IsTx Then Begin
    ChData[1,Idx]:=ChData[1,Idx]+S.Bytes;
    ChData[2,Idx]:=ChData[2,Idx]+S.Sent;
   End;
  End;
 End;
 For I:=0 to ChN-1 do Begin
  Sec:=B/1000.0;
   { Le dernier intervalle est souvent incomplet : debit sur sa duree reelle }
  If(I=ChN-1)and(Span-1.0*I*B>0)and(Span-1.0*I*B<B)Then Sec:=(Span-1.0*I*B)/1000.0;
  If Sec<0.05 Then Sec:=0.05;
  Case Kind of
  gkRespTime:For K:=1 to ChNS do Begin
   If ChCnt[K,I]>0 Then ChData[K,I]:=ChData[K,I]/ChCnt[K,I]
                   Else ChData[K,I]:=-1;
  End;
  gkThroughput:Begin
   ChData[1,I]:=ChData[1,I]/Sec;
   ChData[2,I]:=ChData[2,I]/Sec;
  End;
  gkBytes:Begin
   ChData[1,I]:=ChData[1,I]/1024.0/Sec;
   ChData[2,I]:=ChData[2,I]/1024.0/Sec;
  End;
  End;
 End;
 If Not Detail and(Kind in[gkThroughput,gkBytes])Then ChNS:=1;
End;

Procedure PrepPercentiles(MaxPoints:Integer;Detail:Boolean);
Var
 N:LongInt;
 I,K,StepP:Integer;
Begin
 ChReset('Centiles des temps de reponse','ms',1,False);
 If MaxPoints>=101 Then StepP:=1 Else
 If MaxPoints>=51 Then StepP:=2 Else
 If MaxPoints>=21 Then StepP:=5
                  Else StepP:=10;
 ChN:=100 div StepP+1;
 For I:=0 to ChN-1 do ChXv[I]:=I*StepP;
 ChNS:=1;
 ChSName[1]:='Ensemble';
 ChLbl[1]:=0;
 If Detail Then PickTopLabels(4,2);
 For K:=1 to ChNS do Begin
  If K=1 Then N:=HistBuild(0)
         Else N:=HistBuild(ChLbl[K]);
  For I:=0 to ChN-1 do Begin
   If I=0 Then ChData[K,I]:=HistPct(N,0.0001)
          Else ChData[K,I]:=HistPct(N,I*StepP);
  End;
 End;
End;

Procedure PrepDistribution(MaxPoints:Integer);
Var
 N,I,W,Mx,Idx:LongInt;
 S:TSample;
 Bins:Integer;
Begin
 ChReset('Distribution des temps de reponse','echantillons',2,True);
 N:=HistBuild(0);
 Mx:=HistPct(N,99.5);
 If Mx<1 Then Mx:=1;
 Bins:=20;
 If MaxPoints<Bins Then Bins:=MaxPoints;
 W:=(Mx+Bins-1)div Bins;
 If W<1 Then W:=1;
 If W>10 Then W:=((W+4)div 5)*5;
 If W>100 Then W:=((W+49)div 50)*50;
 ChN:=Bins+1;
 ChNS:=1;
 ChSName[1]:='Echantillons';
 For I:=0 to ChN-1 do ChXv[I]:=1.0*I*W;
 For I:=0 to SampleCount-1 do Begin
  GetSample(I,S);
  If Not Labels[S.Lbl].IsTx Then Begin
   Idx:=S.Elapsed div W;
   If Idx>=ChN Then Idx:=ChN-1;
   ChData[1,Idx]:=ChData[1,Idx]+1;
  End;
 End;
End;

Procedure PrepChart(Kind:Byte;MaxPoints:Integer;Detail:Boolean);
Begin
 Case Kind of
  gkRespTime,gkThroughput,gkThreads,gkBytes:PrepTimeSeries(Kind,MaxPoints,Detail);
  gkPercentiles:PrepPercentiles(MaxPoints,Detail);
  gkDistribution:PrepDistribution(MaxPoints);
 End;
End;

{ -------------------------------------------------------------------
  Image en memoire de la fenetre (8 bits, palette de 16 couleurs) :
  l'arbre, les tableaux, l'arbre de resultats et les graphiques sont
  dessines ici, puis recopies dans la fenetre par GpiDrawBits. Les
  coordonnees sont celles de l'ecran (Y vers le bas) ; les lignes de
  l'image sont rangees de bas en haut, comme le veut GpiDrawBits.
  ------------------------------------------------------------------- }

Type
 TFbBytes=Array[0..16777215] of Byte;
 PFbBytes=^TFbBytes;

Var
 Fb:PFbBytes;
 FbW,FbH:LongInt;
 FbCX1,FbCY1,FbCX2,FbCY2:LongInt;   { Decoupage (X2, Y2 inclus) }
 FontBuf:Array[0..4095] of Byte;
 FontH:LongInt;

Procedure FbClip(X1,Y1,X2,Y2:LongInt);
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 FbCX1:=X1;
 FbCY1:=Y1;
 FbCX2:=X2;
 FbCY2:=Y2;
End;

Procedure FbNoClip;
Begin
 FbClip(0,0,FbW-1,FbH-1);
End;

Procedure FbPix(X,Y:LongInt;C:Byte);
Begin
 If(X<FbCX1)or(X>FbCX2)or(Y<FbCY1)or(Y>FbCY2)Then Exit;
 Fb^[(FbH-1-Y)*FbW+X]:=C;
End;

 { Rectangle plein, X2 et Y2 inclus }
Procedure FbBar(X1,Y1,X2,Y2:LongInt;C:Byte);
Var
 Y:LongInt;
Begin
 If X2<X1 Then Begin Y:=X1; X1:=X2; X2:=Y; End;
 If Y2<Y1 Then Begin Y:=Y1; Y1:=Y2; Y2:=Y; End;
 If X1<FbCX1 Then X1:=FbCX1;
 If Y1<FbCY1 Then Y1:=FbCY1;
 If X2>FbCX2 Then X2:=FbCX2;
 If Y2>FbCY2 Then Y2:=FbCY2;
 If(X2<X1)or(Y2<Y1)Then Exit;
 For Y:=Y1 to Y2 do FillChar(Fb^[(FbH-1-Y)*FbW+X1],X2-X1+1,C);
End;

Procedure FbHLine(X1,X2,Y:LongInt;C:Byte);
Begin
 FbBar(X1,Y,X2,Y,C);
End;

Procedure FbVLine(X,Y1,Y2:LongInt;C:Byte);
Begin
 FbBar(X,Y1,X,Y2,C);
End;

Procedure FbRect(X1,Y1,X2,Y2:LongInt;C:Byte);
Begin
 FbHLine(X1,X2,Y1,C);
 FbHLine(X1,X2,Y2,C);
 FbVLine(X1,Y1,Y2,C);
 FbVLine(X2,Y1,Y2,C);
End;

 { Trait de Bresenham ; Dot : un point sur deux (quadrillage) }
Procedure FbLine(X1,Y1,X2,Y2:LongInt;C:Byte;Dot:Boolean);
Var
 DX,DY,SX,SY,Err,E2,N:LongInt;
Begin
 DX:=Abs(X2-X1);
 DY:=-Abs(Y2-Y1);
 If X1<X2 Then SX:=1 Else SX:=-1;
 If Y1<Y2 Then SY:=1 Else SY:=-1;
 Err:=DX+DY;
 N:=0;
 While True do Begin
  If Not Dot or((N and 3)<2)Then FbPix(X1,Y1,C);
  Inc(N);
  If(X1=X2)and(Y1=Y2)Then Break;
  E2:=2*Err;
  If E2>=DY Then Begin
   Inc(Err,DY);
   Inc(X1,SX);
  End;
  If E2<=DX Then Begin
   Inc(Err,DX);
   Inc(Y1,SY);
  End;
 End;
End;

 { Texte en police 8 x 16 du VGA ; Y = haut de la cellule }
Procedure FbText(X,Y:LongInt;Const S:String;C:Byte);
Var
 I,R,B,Bits,Ch:LongInt;
 Row:PFbBytes;
Begin
 If FontH=0 Then Exit;
 For I:=1 to Length(S)do Begin
  Ch:=Ord(S[I]);
  If(X+7>=FbCX1)and(X<=FbCX2)Then
  For R:=0 to FontH-1 do Begin
   If(Y+R>=FbCY1)and(Y+R<=FbCY2)Then Begin
    Bits:=FontBuf[Ch*FontH+R];
    If Bits<>0 Then Begin
     Row:=@Fb^[(FbH-1-(Y+R))*FbW];
     For B:=0 to 7 do
      If(Bits and($80 shr B))<>0 Then
       If(X+B>=FbCX1)and(X+B<=FbCX2)Then Row^[X+B]:=C;
    End;
   End;
  End;
  Inc(X,8);
 End;
End;

 { Texte tronque a W points (avec ...) }
Procedure FbTextFit(X,Y,W:LongInt;Const S:String;C:Byte);
Var
 N:LongInt;
Begin
 N:=W div 8;
 If N<=0 Then Exit;
 If Length(S)<=N Then FbText(X,Y,S,C) Else
 If N>3 Then FbText(X,Y,Copy(S,1,N-2)+'..',C)
        Else FbText(X,Y,Copy(S,1,N),C);
End;

{ -------------------------------------------------------------------
  Primitives graphiques (texte, SVG, unite Graph)
  ------------------------------------------------------------------- }

Procedure TextPlot(X,Y:LongInt;Ch:Char);
Begin
 If(X<0)or(X>79)or(Y<0)or(Y>23)Then Exit;
 While Length(TextCanvas[Y])<=X do TextCanvas[Y]:=TextCanvas[Y]+' ';
 TextCanvas[Y][X+1]:=Ch;
End;

Procedure GrLine(X1,Y1,X2,Y2:LongInt;C:Byte);
Var
 DX,DY,SX,SY,Err,E2:LongInt;
 Ch:Char;
Begin
 Case GrBackend of
  gbSvg:Begin
   Write(SvgOut^,'<line x1="',X1,'" y1="',Y1,'" x2="',X2,'" y2="',Y2,'" stroke="',RGBHex[C],'"');
   If C in[clGrid]Then Write(SvgOut^,' stroke-dasharray="3,3"');
   If Not(C in[clGrid,clAxis,clBlack])Then Write(SvgOut^,' stroke-width="2"');
   WriteLn(SvgOut^,'/>');
  End;
  gbBgi:Begin
   FbLine(X1,Y1,X2,Y2,C,C=clGrid);
   If Not(C in[clGrid,clAxis,clBlack])Then Begin
    If Abs(X2-X1)>=Abs(Y2-Y1)Then FbLine(X1,Y1+1,X2,Y2+1,C,False)
                             Else FbLine(X1+1,Y1,X2+1,Y2,C,False);
   End;
  End;
  Else Begin
   If GrBackend=gbText Then Begin
    If Y1=Y2 Then Ch:='-' Else
    If X1=X2 Then Ch:='|'
             Else Ch:='*';
    If C=clGrid Then Exit;
   End
    Else
   Ch:=' ';
   DX:=Abs(X2-X1);
   DY:=-Abs(Y2-Y1);
   If X1<X2 Then SX:=1 Else SX:=-1;
   If Y1<Y2 Then SY:=1 Else SY:=-1;
   Err:=DX+DY;
   While True do Begin
    If GrBackend=gbText Then TextPlot(X1,Y1,Ch);
    If(X1=X2)and(Y1=Y2)Then Break;
    E2:=2*Err;
    If E2>=DY Then Begin
     Inc(Err,DY);
     Inc(X1,SX);
    End;
    If E2<=DX Then Begin
     Inc(Err,DX);
     Inc(Y1,SY);
    End;
   End;
  End;
 End;
End;

Procedure GrFill(X1,Y1,X2,Y2:LongInt;C:Byte);
Var
 X,Y:LongInt;
Begin
 If X2<X1 Then Begin X:=X1; X1:=X2; X2:=X; End;
 If Y2<Y1 Then Begin Y:=Y1; Y1:=Y2; Y2:=Y; End;
 Case GrBackend of
  gbSvg:WriteLn(SvgOut^,'<rect x="',X1,'" y="',Y1,'" width="',X2-X1+1,'" height="',Y2-Y1+1,
                '" fill="',RGBHex[C],'"/>');
  gbBgi:FbBar(X1,Y1,X2,Y2,C);
  gbText:Begin
   If C=clWhite Then Exit;
   For Y:=Y1 to Y2 do For X:=X1 to X2 do Begin
     TextPlot(X,Y,#219);
   End;
  End;
 End;
End;

Function GrTextW(Const S:String):LongInt;
Begin
 GrTextW:=Length(S)*GrCW;
End;

 { Align : 0 = gauche, 1 = centre, 2 = droite ; Y = haut du texte }
Procedure GrText(X,Y:LongInt;Const S:String;C:Byte;Align:Byte);
Var
 W,I:LongInt;
Begin
 W:=GrTextW(S);
 If Align=1 Then X:=X-W div 2 Else
 If Align=2 Then X:=X-W;
 Case GrBackend of
  gbSvg:Begin
   Write(SvgOut^,'<text x="',X,'" y="',Y+GrCH-3,'" fill="',RGBHex[C],'"');
   If C=clBlack Then Write(SvgOut^,' font-weight="bold"');
   WriteLn(SvgOut^,'>',HtmlAccents(HtmlEsc(S)),'</text>');
  End;
  gbBgi:FbText(X,Y+(GrCH-16)div 2,S,C);
  gbText:For I:=1 to Length(S)do TextPlot(X+I-1,Y,S[I]);
 End;
End;

Procedure GrPolyBegin(C:Byte);
Begin
 GrPolyFirst:=True;
 GrPolyColor:=C;
 If GrBackend=gbSvg Then
  Write(SvgOut^,'<polyline fill="none" stroke="',RGBHex[C],'" stroke-width="2" points="');
End;

Procedure GrPolyPoint(X,Y:LongInt);
Begin
 If GrBackend=gbSvg Then Write(SvgOut^,X,',',Y,' ') Else
 If GrPolyFirst Then Begin
  If GrBackend=gbText Then TextPlot(X,Y,'*');
 End
  Else
 GrLine(GrPolyX,GrPolyY,X,Y,GrPolyColor);
 GrPolyX:=X;
 GrPolyY:=Y;
 GrPolyFirst:=False;
End;

Procedure GrPolyEnd;
Begin
 If GrBackend=gbSvg Then WriteLn(SvgOut^,'"/>');
End;

{ -------------------------------------------------------------------
  Dessin d'un graphique complet
  ------------------------------------------------------------------- }

Function NiceStep(V:Real):Real;
Var
 P,F:Real;
Begin
 If V<=0 Then Begin
  NiceStep:=1;
  Exit;
 End;
 P:=1;
 While V>=10*P do P:=P*10;
 While V<P do P:=P/10;
 F:=V/P;
 If F<=1 Then NiceStep:=P Else
 If F<=2 Then NiceStep:=2*P Else
 If F<=2.5 Then NiceStep:=2.5*P Else
 If F<=5 Then NiceStep:=5*P
         Else NiceStep:=10*P;
End;

Function FmtXLabel(V:Real):String;
Var
 T:LongInt;
Begin
 Case ChXKind of
  0:If(ChBucket>0)and(ChBucket<1000)Then FmtXLabel:=RStr(V/1000,1)+'s' Else Begin
   T:=Round(V/1000);
   If T>=3600 Then FmtXLabel:=IStr(T div 3600)+'h'+Pad0((T div 60)mod 60,2)
              Else FmtXLabel:=Pad0(T div 60,2)+':'+Pad0(T mod 60,2);
  End;
  1:FmtXLabel:=RStr(V,0)+'%';
  Else FmtXLabel:=FmtAxis(V);
 End;
End;

Procedure DrawChart(X,Y,W,H:LongInt);
Var
 YMax,YStep,YTop,V:Real;
 S,I,NT,K,LabelEvery:Integer;
 PX1,PY1,PX2,PY2,XX,YY,BW,LegendH,TitleH,LX:LongInt;
 Valid:Boolean;
 TS:String;

 Function MapX(I:Integer):LongInt;
 Begin
  If ChBars Then MapX:=PX1+Round((PX2-PX1)*(I+0.5)/ChN) Else
  If ChN<=1 Then MapX:=PX1
            Else MapX:=PX1+Round((PX2-PX1)*1.0*I/(ChN-1));
 End;

 Function MapY(V:Real):LongInt;
 Begin
  If V>YTop Then V:=YTop;
  If V<0 Then V:=0;
  MapY:=PY2-Round((PY2-PY1)*V/YTop);
 End;

Begin
 YMax:=0;
 For S:=1 to ChNS do For I:=0 to ChN-1 do If ChData[S,I]>YMax Then YMax:=ChData[S,I];
 If YMax<=0 Then YMax:=1;
 YStep:=NiceStep(YMax/5);
 NT:=Trunc(YMax/YStep+0.999999);
 If NT<1 Then NT:=1;
 YTop:=YStep*NT;
 If GrBackend<>gbText Then GrFill(X,Y,X+W-1,Y+H-1,clWhite);
 TitleH:=GrCH+GrCH div 2;
 If GrBackend=gbText Then TitleH:=1;
 If(ChNS>1)and(GrBackend<>gbText)Then LegendH:=GrCH+6
                                 Else LegendH:=0;
 PX1:=X+GrTextW('0000.0k')+GrCW;
 PX2:=X+W-GrCW*2;
 PY1:=Y+TitleH+GrCH div 2;
 If GrBackend=gbText Then PY1:=Y+TitleH+1;
 If GrBackend=gbText Then PY2:=Y+H-2
                     Else PY2:=Y+H-LegendH-GrCH*2;
 TS:=ChTitle+' ('+ChYUnit+')';
 If GrTextW(TS)>W-4 Then Begin
  While(Length(TS)>4)and(GrTextW(TS+'..')>W-4)do Dec(TS[0]);
  TS:=TS+'..';
 End;
 GrText(X+W div 2,Y+1,TS,clBlack,1);
  { Grille et graduations }
 For K:=0 to NT do Begin
  YY:=PY2-Round((PY2-PY1)*1.0*K/NT);
  If(K>0)and(GrBackend<>gbText)Then GrLine(PX1,YY,PX2,YY,clGrid);
  If GrBackend=gbText Then GrText(PX1-1,YY,FmtAxis(YStep*K),clAxis,2)
                      Else GrText(PX1-GrCW div 2,YY-GrCH div 2,FmtAxis(YStep*K),clAxis,2);
 End;
  { Barres ou courbes }
 If ChBars Then Begin
  BW:=(PX2-PX1)div MaxL(ChN,1);
  For I:=0 to ChN-1 do Begin
   V:=ChData[1,I];
   If V>0 Then Begin
    XX:=PX1+Round((PX2-PX1)*1.0*I/ChN);
    If GrBackend=gbText Then GrFill(XX,MapY(V),XX+MaxL(BW-1,0),PY2-1,ChColor[1])
                        Else GrFill(XX+1,MapY(V),XX+MaxL(BW-2,1),PY2,ChColor[1]);
   End;
  End;
 End;
 For S:=1 to ChNS do If Not(ChBars and(S=1))Then Begin
  Valid:=False;
  For I:=0 to ChN-1 do Begin
   V:=ChData[S,I];
   If V<0 Then Begin
    If Valid Then GrPolyEnd;
    Valid:=False;
   End
    Else
   Begin
    If Not Valid Then GrPolyBegin(ChColor[S]);
    Valid:=True;
    GrPolyPoint(MapX(I),MapY(V));
   End;
  End;
  If Valid Then GrPolyEnd;
 End;
  { Axes }
 GrLine(PX1,PY1,PX1,PY2,clAxis);
 GrLine(PX1,PY2,PX2,PY2,clAxis);
  { Etiquettes de l'axe X }
 LabelEvery:=1;
 While(ChN div LabelEvery)*(GrTextW('00:00')+GrCW*2)>(PX2-PX1)do Inc(LabelEvery);
 I:=0;
 While I<ChN do Begin
  If GrBackend=gbText Then GrText(MapX(I),PY2+1,FmtXLabel(ChXv[I]),clAxis,1)
                      Else GrText(MapX(I),PY2+3,FmtXLabel(ChXv[I]),clAxis,1);
  Inc(I,LabelEvery);
 End;
  { Legende }
 If LegendH>0 Then Begin
  LX:=PX1;
  For S:=1 to ChNS do Begin
   GrFill(LX,Y+H-LegendH+2,LX+9,Y+H-LegendH+11,ChColor[S]);
   GrText(LX+14,Y+H-LegendH,ChSName[S],clAxis,0);
   LX:=LX+14+GrTextW(ChSName[S])+GrCW*2;
  End;
 End;
End;

 { Graphiques en mode texte dans la console }
Procedure PrintTextChart(Kind:Byte);
Var
 I:Integer;
Begin
 For I:=0 to 23 do TextCanvas[I]:='';
 GrBackend:=gbText;
 GrCW:=1;
 GrCH:=1;
 PrepChart(Kind,66,False);
 DrawChart(0,0,78,17);
 WriteLn(Cons);
 For I:=0 to 16 do WriteLn(Cons,TextCanvas[I]);
End;

Procedure PrintConsoleCharts;
Begin
 If SampleCount=0 Then Exit;
 PrintTextChart(gkRespTime);
 PrintTextChart(gkThroughput);
 PrintTextChart(gkPercentiles);
 PrintTextChart(gkDistribution);
End;

Procedure ShowReport;
Begin
 If Not HaveResults or(Total.Count+LabelCount=0)Then Begin
  WriteLn(Cons,'Aucun resultat disponible.');
  Exit;
 End;
 PrintAggregate;
 If Not NoChart Then PrintConsoleCharts;
End;

{ -------------------------------------------------------------------
  Tableau de bord HTML (inspire du rapport HTML de JMeter)
  ------------------------------------------------------------------- }

Var
 HrF:Text; { global : OS2PC ecrit mal un Text local lu dans une routine imbriquee }

Function HtmlReport(Const FileName:String):Boolean;
Var
 I,J,K:Integer;
 N:LongInt;
 A,R:Real;
 Kind:Byte;
 Cls:String;
 Done:Array[1..MaxErrTypes] of Boolean;
 Cnt,ErrSum:LongInt;

 Procedure Card(Const Title,Value,Sub,Css:String);
 Begin
  WriteLn(HrF,'<div class="card ',Css,'"><div class="ct">',Title,'</div><div class="cv">',Value,
          '</div><div class="cs">',Sub,'</div></div>');
 End;

 Procedure StatRow(Var L:TLabelStat;Lbl:Integer;Bold:Boolean);
 Begin
  N:=HistBuild(Lbl);
  If L.Count=0 Then L.MinE:=0;
  If Bold Then Write(HrF,'<tr class="tot">')
          Else Write(HrF,'<tr>');
  Write(HrF,'<td class="l">',HtmlEsc(L.Name));
  If L.IsTx Then Write(HrF,' <span class="tx">transaction</span>');
  Write(HrF,'</td><td>',L.Count,'</td><td>',L.Errors,'</td>');
  If L.Errors>0 Then Write(HrF,'<td class="bad">')
                Else Write(HrF,'<td>');
  Write(HrF,RStr(StatErrPct(L),2),'%</td><td>',RStr(StatAvg(L),2),'</td><td>',L.MinE,'</td><td>',
        L.MaxE,'</td>');
  Write(HrF,'<td>',HistPct(N,50),'</td><td>',HistPct(N,90),'</td><td>',HistPct(N,95),'</td><td>',
        HistPct(N,99),'</td>');
  WriteLn(HrF,'<td>',RStr(StatRate(L),2),'</td><td>',RStr(L.SumBytes/1024.0/StatSpanSec(L),2),
          '</td><td>',RStr(L.SumSent/1024.0/StatSpanSec(L),2),'</td></tr>');
 End;

 Procedure ApdexRow(Lbl:Integer;Const Name:String);
 Begin
  A:=Apdex(Lbl);
  If A>=0.94 Then Cls:='good' Else
  If A>=0.70 Then Cls:='warn'
             Else Cls:='bad';
  WriteLn(HrF,'<tr><td class="',Cls,'">',RStr(A,3),'</td><td>',ApdexT,' ms</td><td>',ApdexF,
          ' ms</td><td class="l">',HtmlEsc(Name),'</td><td>',ApdexRating(A),'</td></tr>');
 End;

Begin
 HtmlReport:=False;
 Assign(HrF,FileName);
 {$I-}Rewrite(HrF);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible de creer le rapport ',FileName);
  Exit;
 End;
 WriteLn(HrF,'<!DOCTYPE html>');
 WriteLn(HrF,'<html lang="fr"><head><meta charset="windows-1252">');
 WriteLn(HrF,'<meta name="viewport" content="width=device-width, initial-scale=1">');
 WriteLn(HrF,'<title>PMETER - Rapport de test de charge - ',HtmlEsc(PlanName),'</title>');
 WriteLn(HrF,'<style>');
 WriteLn(HrF,'body{font-family:Segoe UI,Arial,Helvetica,sans-serif;margin:0;background:#f3f5f8;color:#222}');
 WriteLn(HrF,'header{background:#1f3a93;color:#fff;padding:18px 28px}');
 WriteLn(HrF,'header h1{margin:0;font-size:24px}header p{margin:4px 0 0;opacity:.85}');
 WriteLn(HrF,'main{padding:20px 28px;max-width:1400px;margin:auto}');
 WriteLn(HrF,'h2{font-size:18px;border-bottom:2px solid #1f3a93;padding-bottom:4px;margin-top:32px}');
 WriteLn(HrF,'.cards{display:flex;flex-wrap:wrap;gap:14px}');
 WriteLn(HrF,'.card{background:#fff;border-radius:8px;padding:14px 18px;min-width:170px;flex:1;');
 WriteLn(HrF,'box-shadow:0 1px 3px rgba(0,0,0,.12);border-top:4px solid #1e88e5}');
 WriteLn(HrF,'.card.bad{border-top-color:#e53935}.card.good{border-top-color:#43a047}');
 WriteLn(HrF,'.card.warn{border-top-color:#ef6c00}');
 WriteLn(HrF,'.ct{font-size:12px;text-transform:uppercase;color:#666}.cv{font-size:26px;font-weight:600;margin:4px 0}');
 WriteLn(HrF,'.cs{font-size:12px;color:#888}');
 WriteLn(HrF,'table{border-collapse:collapse;width:100%;background:#fff;font-size:13px;');
 WriteLn(HrF,'box-shadow:0 1px 3px rgba(0,0,0,.12)}');
 WriteLn(HrF,'th{background:#e8edf5;padding:7px;text-align:right;white-space:nowrap}');
 WriteLn(HrF,'td{padding:6px 7px;border-top:1px solid #eee;text-align:right}');
 WriteLn(HrF,'th.l,td.l{text-align:left}tr.tot td{font-weight:700;background:#f7f9fc}');
 WriteLn(HrF,'td.bad{color:#c62828;font-weight:600}td.good{color:#2e7d32;font-weight:600}td.warn{color:#ef6c00;font-weight:600}');
 WriteLn(HrF,'.tx{font-size:10px;background:#8e24aa;color:#fff;border-radius:3px;padding:1px 4px}');
 WriteLn(HrF,'.charts{display:grid;grid-template-columns:repeat(auto-fit,minmax(560px,1fr));gap:16px}');
 WriteLn(HrF,'.chart{background:#fff;border-radius:8px;box-shadow:0 1px 3px rgba(0,0,0,.12);padding:6px}');
 WriteLn(HrF,'svg{width:100%;height:auto;font-family:Segoe UI,Arial,sans-serif;font-size:11px}');
 WriteLn(HrF,'.bar{display:flex;height:26px;border-radius:6px;overflow:hidden;background:#eee}');
 WriteLn(HrF,'.bar div{color:#fff;font-size:12px;line-height:26px;text-align:center;white-space:nowrap}');
 WriteLn(HrF,'footer{text-align:center;color:#888;font-size:12px;padding:24px}');
 WriteLn(HrF,'</style></head><body>');
 WriteLn(HrF,'<header><h1>Rapport de test de charge &ndash; ',HtmlEsc(PlanName),'</h1>');
 WriteLn(HrF,'<p>',HtmlEsc(ResultSource),'</p>');
 WriteLn(HrF,'<p>D&eacute;but : ',StartDateStr,' &nbsp; Fin : ',EndDateStr,' &nbsp; Dur&eacute;e : ',
         FmtDuration(MaxEndTS),'</p></header><main>');
  { Indicateurs }
 WriteLn(HrF,'<h2>Synth&egrave;se</h2><div class="cards">');
 Card('&Eacute;chantillons',IStr(Total.Count),IStr(LabelCount)+' &eacute;tiquette(s)','');
 If Total.Errors>0 Then Cls:='bad'
                   Else Cls:='good';
 Card('Erreurs',RStr(StatErrPct(Total),2)+'%',IStr(Total.Errors)+' &eacute;chec(s)',Cls);
 Card('Temps moyen',RStr(StatAvg(Total),0)+' ms','&eacute;cart type '+RStr(StatStdDev(Total),0)+' ms','');
 N:=HistBuild(0);
 Card('90e centile',IStr(HistPct(N,90))+' ms','m&eacute;diane '+IStr(HistPct(N,50))+' ms','');
 Card('D&eacute;bit',RStr(StatRate(Total),2)+'/s',RStr(StatRate(Total)*60,0)+' par minute','');
 Card('Re&ccedil;u',RStr(Total.SumBytes/1024.0/StatSpanSec(Total),1)+' Ko/s',
      RStr(Total.SumBytes/1048576.0,2)+' Mo au total','');
 A:=Apdex(0);
 If A>=0.94 Then Cls:='good' Else
 If A>=0.70 Then Cls:='warn'
            Else Cls:='bad';
 Card('APDEX',RStr(A,3),ApdexRating(A),Cls);
 Card('Unit&eacute;s',IStr(MaxThreadsSeen),'unit&eacute;s actives au maximum','');
 WriteLn(HrF,'</div>');
  { Succes / erreurs }
 WriteLn(HrF,'<h2>R&eacute;sum&eacute; des requ&ecirc;tes</h2><div class="bar">');
 If Total.Count>0 Then Begin
  R:=100.0-StatErrPct(Total);
  If R>0 Then WriteLn(HrF,'<div style="width:',RStr(R,2),'%;background:#43a047">R&eacute;ussite ',RStr(R,2),'%</div>');
  If Total.Errors>0 Then
   WriteLn(HrF,'<div style="width:',RStr(100-R,2),'%;background:#e53935">&Eacute;chec ',RStr(100-R,2),'%</div>');
 End;
 WriteLn(HrF,'</div>');
  { APDEX }
 WriteLn(HrF,'<h2>APDEX (Application Performance Index)</h2><table>');
 WriteLn(HrF,'<tr><th>APDEX</th><th>T (satisfaisant)</th><th>F (tol&eacute;rable)</th>',
         '<th class="l">&Eacute;tiquette</th><th>&Eacute;valuation</th></tr>');
 ApdexRow(0,'Total');
 For I:=1 to LabelCount do If Labels[I].Count>0 Then ApdexRow(I,Labels[I].Name);
 WriteLn(HrF,'</table>');
  { Statistiques }
 WriteLn(HrF,'<h2>Statistiques</h2><table>');
 WriteLn(HrF,'<tr><th class="l">&Eacute;tiquette</th><th>&Eacute;chant.</th><th>KO</th><th>Erreur %</th>',
         '<th>Moyenne</th><th>Min</th><th>Max</th><th>M&eacute;diane</th><th>90e</th><th>95e</th>',
         '<th>99e</th><th>Trans./s</th><th>Re&ccedil;u Ko/s</th><th>Envoy&eacute; Ko/s</th></tr>');
 StatRow(Total,0,True);
 For I:=1 to LabelCount do If Labels[I].Count>0 Then StatRow(Labels[I],I,False);
 WriteLn(HrF,'</table>');
 WriteLn(HrF,'<p style="font-size:12px;color:#666">Temps en millisecondes. Les transactions ne sont pas ',
         'incluses dans la ligne Total.</p>');
  { Erreurs }
 WriteLn(HrF,'<h2>Erreurs</h2>');
 If ErrCount=0 Then WriteLn(HrF,'<p>Aucune erreur.</p>')
  Else
 Begin
  WriteLn(HrF,'<table><tr><th class="l">Type d''erreur</th><th>Nombre</th><th>% des erreurs</th>',
          '<th>% de tous les &eacute;chantillons</th></tr>');
  ErrSum:=ErrOther;
  For I:=1 to ErrCount do Begin
   Done[I]:=False;
   Inc(ErrSum,Errs[I].Count);
  End;
  For I:=1 to ErrCount do If Not Done[I]Then Begin
   Cnt:=0;
   For J:=I to ErrCount do If Not Done[J]and(Errs[J].Code=Errs[I].Code)and(Errs[J].Msg=Errs[I].Msg)Then Begin
    Inc(Cnt,Errs[J].Count);
    Done[J]:=True;
   End;
   WriteLn(HrF,'<tr><td class="l">',HtmlEsc(Errs[I].Code),' / ',HtmlEsc(Errs[I].Msg),'</td><td>',Cnt,
           '</td><td>',RStr(Cnt*100.0/MaxL(ErrSum,1),2),'%</td><td>',
           RStr(Cnt*100.0/MaxL(Total.Count,1),2),'%</td></tr>');
  End;
  WriteLn(HrF,'</table>');
  WriteLn(HrF,'<h2>Erreurs par &eacute;chantillonneur</h2><table><tr><th class="l">&Eacute;tiquette</th>',
          '<th>&Eacute;chant.</th><th>Erreurs</th><th class="l">Erreur</th><th>Nombre</th></tr>');
  For I:=1 to LabelCount do If Labels[I].Errors>0 Then Begin
   K:=0;
   For J:=1 to ErrCount do If(Errs[J].Lbl=I)and(K<5)Then Begin
    Inc(K);
    If K=1 Then WriteLn(HrF,'<tr><td class="l">',HtmlEsc(Labels[I].Name),'</td><td>',Labels[I].Count,'</td><td>',
                        Labels[I].Errors,'</td>')
           Else WriteLn(HrF,'<tr><td></td><td></td><td></td>');
    WriteLn(HrF,'<td class="l">',HtmlEsc(Errs[J].Code),' / ',HtmlEsc(Errs[J].Msg),'</td><td>',
            Errs[J].Count,'</td></tr>');
   End;
  End;
  WriteLn(HrF,'</table>');
 End;
  { Graphiques }
 WriteLn(HrF,'<h2>Graphiques</h2><div class="charts">');
 GrBackend:=gbSvg;
 GrCW:=7;
 GrCH:=14;
 SvgOut:=@HrF;
 For Kind:=1 to gkLast do Begin
  WriteLn(HrF,'<div class="chart"><svg viewBox="0 0 640 320" xmlns="http://www.w3.org/2000/svg">');
  PrepChart(Kind,100,True);
  DrawChart(0,0,640,320);
  WriteLn(HrF,'</svg></div>');
 End;
 WriteLn(HrF,'</div>');
 If SamplesLost>0 Then
  WriteLn(HrF,'<p style="color:#c62828">',SamplesLost,' &eacute;chantillon(s) non conserv&eacute;(s) en m&eacute;moire : ',
          'graphiques et centiles calcul&eacute;s sur un sous-ensemble.</p>');
 WriteLn(HrF,'</main><footer>G&eacute;n&eacute;r&eacute; par PMETER ',PMeterVersion,
         ' le ',DateTimeStr,' &ndash; www.gladir.com/dev-cools</footer></body></html>');
 Close(HrF);
 HtmlReport:=True;
End;

Procedure GuiShowCharts;Forward;

Procedure ShowGraphs;
Begin
 If Not HaveResults or(SampleCount=0)Then Begin
  WriteLn(Cons,'Aucun resultat a afficher.');
  Exit;
 End;
  GuiShowCharts;
End;

Procedure OpenInBrowser(Const FileName:String);
Begin
   WriteLn(Cons,'Ouvrez le fichier ',FileName,' dans un navigateur Web.');
End;

{ -------------------------------------------------------------------
  Lecture d'un fichier de resultats JTL (CSV JMeter)
  ------------------------------------------------------------------- }

Var
 JtlF:Array[1..24] of String;
 JtlN:Integer;

Function ReadJtlRecord(Var F:Text):Boolean;
Var
 Chunk,Cur:String;
 I:Integer;
 InQ,QP:Boolean;
 C:Char;

 Procedure Push;
 Begin
  If JtlN<24 Then Begin
   Inc(JtlN);
   JtlF[JtlN]:=Cur;
  End;
  Cur:='';
 End;

Begin
 ReadJtlRecord:=False;
 JtlN:=0;
 If EOF(F)Then Exit;
 Cur:='';
 InQ:=False;
 QP:=False;
 Repeat
  Read(F,Chunk);
  For I:=1 to Length(Chunk)do Begin
   C:=Chunk[I];
   If QP Then Begin
    QP:=False;
    If C='"'Then Begin
     If Length(Cur)<255 Then Cur:=Cur+'"';
     Continue;
    End;
    InQ:=False;
   End;
   If InQ Then Begin
    If C='"'Then QP:=True
            Else If Length(Cur)<255 Then Cur:=Cur+C;
   End
    Else
   If C='"'Then InQ:=True Else
   If C=','Then Push
           Else If Length(Cur)<255 Then Cur:=Cur+C;
  End;
 Until Eoln(F)or EOF(F);
 ReadLn(F);
 Push;
 ReadJtlRecord:=True;
End;

Function LoadJtl(Const FileName:String):Boolean;
Var
 F:Text;
 ColTS,ColEl,ColLbl,ColCode,ColMsg,ColOk,ColFail,ColBytes,ColSent,ColAll,ColLat,ColCon,ColUrl:Integer;
 I,Pass:Integer;
 BaseSec,BaseMs,Sec,Ms,Rel,MaxEnd,Lines,Bad:LongInt;
 TS,Lbl:String;
 HaveBase,HasHeader,Ok,SaveJ,SaveL,SaveV:Boolean;
 Idx:Integer;
 Days,Rem:LongInt;

 Function Col(N:Integer):String;
 Begin
  If(N>0)and(N<=JtlN)Then Col:=JtlF[N]
                     Else Col:='';
 End;

 Function SplitTS(Const S:String;Var Sc,M:LongInt):Boolean;
 Var
  J:Integer;
 Begin
  SplitTS:=False;
  If(Length(S)<4)or(Length(S)>16)Then Exit;
  For J:=1 to Length(S)do If Not(S[J]in['0'..'9'])Then Exit;
  Sc:=StrToLong(Copy(S,1,Length(S)-3),0);
  M:=StrToLong(Copy(S,Length(S)-2,3),0);
  SplitTS:=True;
 End;

 Function EpochToStr(Sc:LongInt):String;
 Var
  Z,Era,Doe,Yoe,Y,Doy,Mp,D,M:LongInt;
 Begin
  Z:=Sc div 86400+719468;
  Rem:=Sc mod 86400;
  Era:=Z div 146097;
  Doe:=Z-Era*146097;
  Yoe:=(Doe-Doe div 1460+Doe div 36524-Doe div 146096)div 365;
  Y:=Yoe+Era*400;
  Doy:=Doe-(365*Yoe+Yoe div 4-Yoe div 100);
  Mp:=(5*Doy+2)div 153;
  D:=Doy-(153*Mp+2)div 5+1;
  If Mp<10 Then M:=Mp+3
           Else M:=Mp-9;
  If M<=2 Then Inc(Y);
  EpochToStr:=IStr(Y)+'-'+Pad0(M,2)+'-'+Pad0(D,2)+' '+Pad0(Rem div 3600,2)+':'+
              Pad0((Rem div 60)mod 60,2)+':'+Pad0(Rem mod 60,2)+' UTC';
 End;

Begin
 LoadJtl:=False;
 Assign(F,FileName);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Begin
  WriteLn(Cons,'Impossible d''ouvrir le fichier de resultats ',FileName);
  Exit;
 End;
 ClearResults;
 ColTS:=1; ColEl:=2; ColLbl:=3; ColCode:=4; ColMsg:=5; ColOk:=8; ColFail:=9; ColBytes:=10;
 ColSent:=11; ColAll:=13; ColUrl:=14; ColLat:=15; ColCon:=17;
 HasHeader:=False;
 HaveBase:=False;
 BaseSec:=0;
 BaseMs:=0;
 MaxEnd:=0;
 Lines:=0;
 Bad:=0;
 SaveJ:=JtlOpen;
 SaveL:=LogOpen;
 SaveV:=Verbose;
 JtlOpen:=False;
 LogOpen:=False;
 Verbose:=False;
 For Pass:=1 to 2 do Begin
  If Pass=2 Then Begin
   Close(F);
   Reset(F);
  End;
  If ReadJtlRecord(F)Then Begin
   If JtlF[1]='timeStamp'Then Begin
    HasHeader:=True;
    ColTS:=0; ColEl:=0; ColLbl:=0; ColCode:=0; ColMsg:=0; ColOk:=0; ColFail:=0; ColBytes:=0;
    ColSent:=0; ColAll:=0; ColUrl:=0; ColLat:=0; ColCon:=0;
    For I:=1 to JtlN do Begin
     If JtlF[I]='timeStamp'Then ColTS:=I Else
     If JtlF[I]='elapsed'Then ColEl:=I Else
     If JtlF[I]='label'Then ColLbl:=I Else
     If JtlF[I]='responseCode'Then ColCode:=I Else
     If JtlF[I]='responseMessage'Then ColMsg:=I Else
     If JtlF[I]='success'Then ColOk:=I Else
     If JtlF[I]='failureMessage'Then ColFail:=I Else
     If JtlF[I]='bytes'Then ColBytes:=I Else
     If JtlF[I]='sentBytes'Then ColSent:=I Else
     If JtlF[I]='allThreads'Then ColAll:=I Else
     If JtlF[I]='URL'Then ColUrl:=I Else
     If JtlF[I]='Latency'Then ColLat:=I Else
     If JtlF[I]='Connect'Then ColCon:=I;
    End;
    If Not ReadJtlRecord(F)Then JtlN:=0;
   End;
  End;
  While JtlN>0 do Begin
   TS:=Col(ColTS);
   If SplitTS(TS,Sec,Ms)Then Begin
    If Pass=1 Then Begin
     If Not HaveBase or(Sec<BaseSec)or((Sec=BaseSec)and(Ms<BaseMs))Then Begin
      BaseSec:=Sec;
      BaseMs:=Ms;
      HaveBase:=True;
     End;
    End
     Else
    Begin
     Rel:=(Sec-BaseSec)*1000+(Ms-BaseMs);
     Lbl:=Col(ColLbl);
     Idx:=LabelFind(Lbl);
     If Idx=0 Then Idx:=LabelGet(Lbl,Pos('Number of samples in transaction',Col(ColMsg))=1);
     ActiveVU:=StrToLong(Col(ColAll),0);
     Ok:=LoStr(Col(ColOk))='true';
     RecordSample(NIL,Idx,Rel,StrToLong(Col(ColEl),0),StrToLong(Col(ColLat),0),
                  StrToLong(Col(ColCon),0),StrToLong(Col(ColBytes),0),StrToLong(Col(ColSent),0),
                  StrToLong(Col(ColCode),0),Col(ColCode),Col(ColMsg),Ok,Col(ColFail),Col(ColUrl));
     If Rel+StrToLong(Col(ColEl),0)>MaxEnd Then MaxEnd:=Rel+StrToLong(Col(ColEl),0);
     Inc(Lines);
    End;
   End
    Else
   If Pass=2 Then Inc(Bad);
   If Not ReadJtlRecord(F)Then JtlN:=0;
  End;
 End;
 Close(F);
 JtlOpen:=SaveJ;
 LogOpen:=SaveL;
 Verbose:=SaveV;
 ActiveVU:=0;
 If Lines=0 Then Begin
  WriteLn(Cons,'Aucun echantillon lisible dans ',FileName,
          ' (format CSV JMeter avec horodatage en millisecondes attendu).');
  Exit;
 End;
 If Bad>0 Then WriteLn(Cons,Bad,' ligne(s) ignoree(s) dans ',FileName);
 EpochSec:=BaseSec;
 EpochMs:=BaseMs;
 StartDateStr:=EpochToStr(BaseSec);
 EndDateStr:=EpochToStr(BaseSec+(BaseMs+MaxEnd)div 1000);
 TestStartMs:=0;
 TestEndMs:=MaxEnd;
 If PlanName='Plan de test'Then PlanName:=FileName;
 ResultSource:='Resultats charges depuis '+FileName+' ('+IStr(Lines)+' echantillons)';
 HaveResults:=True;
 LoadJtl:=True;
End;

{ ====================================================================
  Ligne de commande, tests rapides et menu interactif
  ==================================================================== }

Var
 QThreads,QCount,QRampUp,QDuration,QThink,QTimeout:LongInt;
 QMethod:String[12];
 QData:String;
 QAssert,QContains:String;
 QHeaders:PItem;
 QTargets:PItem;      { Kind : 1 = URL, 2 = FILE, 3 = EXEC }
 QExecParams:String;
 VarOverrides:PItem;

Procedure ShowHelp;
Begin
 WriteLn(Cons,'PMETER ',PMeterVersion,' : Outil de test de charge et de mesure de performances (style JMeter).');
 WriteLn(Cons);
 WriteLn(Cons,'Syntaxe : PMETER /TEST /PLAN:plan.pmt|plan.jmx [options]');
 WriteLn(Cons,'          PMETER /URL:adresse [/URL:adresse...] [/THREADS:n] [/COUNT:n] [options]');
 WriteLn(Cons,'          PMETER /FILE:fichier /COUNT:nombre [/LOG:fichier]');
 WriteLn(Cons,'          PMETER /EXEC:programme /COUNT:nombre [/LOG:fichier]');
 WriteLn(Cons,'          PMETER /REPORT:resultats.jtl [/HTML:rapport.html]');
 WriteLn(Cons,'          PMETER -n -t plan.jmx -l resultats.jtl -e -o rapport.html  (style JMeter)');
 WriteLn(Cons,'          PMETER [plan.pmt|plan.jmx]  (interface Presentation Manager)');
 WriteLn(Cons,'          PMETER /TEST [options]    (sans fenetre, resume sur COM1)');
 WriteLn(Cons);
 WriteLn(Cons,'Plan et charge :');
 WriteLn(Cons,' /PLAN:fichier     Plan de test PMETER (.PMT) ou Apache JMeter (.JMX)');
 WriteLn(Cons,' /URL:adresse      Adresse HTTP ou HTTPS a tester (option repetable)');
 WriteLn(Cons,' /FILE:fichier     Ouverture repetee d''un fichier');
 WriteLn(Cons,' /EXEC:programme   Execution repetee d''un programme (/PARAMS:arguments)');
 WriteLn(Cons,' /THREADS:n        Nombre d''utilisateurs virtuels (unites concurrentes)');
 WriteLn(Cons,' /COUNT:n          Nombre d''iterations par unite (/LOOPS:n)');
 WriteLn(Cons,' /RAMPUP:s         Duree de la montee en charge en secondes');
 WriteLn(Cons,' /DURATION:s       Duree maximale du test en secondes');
 WriteLn(Cons,' /THINK:ms         Temps de reflexion apres chaque requete');
 WriteLn(Cons,' /METHOD:verbe     Methode HTTP (GET, POST, PUT, DELETE, HEAD, PATCH, OPTIONS)');
 WriteLn(Cons,' /DATA:corps       Corps de la requete HTTP');
 WriteLn(Cons,' /HEADER:"N: v"    En-tete HTTP supplementaire (option repetable)');
 WriteLn(Cons,' /ASSERT:codes     Codes de reponse attendus (ex. 200,2xx)');
 WriteLn(Cons,' /CONTAINS:texte   Texte attendu dans la reponse');
 WriteLn(Cons,' /TIMEOUT:ms       Delai de reponse maximal');
 WriteLn(Cons,' /PROXY:hote:port  Mandataire HTTP');
 WriteLn(Cons,' /VAR:nom=valeur   Definit ou remplace une variable ${nom}');
 WriteLn(Cons,' /NOKEEPALIVE      Desactive les connexions persistantes');
 WriteLn(Cons,' /SEED:n           Germe du generateur aleatoire');
 WriteLn(Cons);
 WriteLn(Cons,'Resultats :');
 WriteLn(Cons,' /JTL:fichier      Resultats detailles au format CSV de JMeter');
 WriteLn(Cons,' /LOG:fichier      Journal texte des operations');
 WriteLn(Cons,' /HTML:fichier     Tableau de bord HTML avec graphiques');
 WriteLn(Cons,' /CSV:fichier      Rapport agrege au format CSV');
 WriteLn(Cons,' /SUMMARY:s        Intervalle du resume periodique (0 = aucun, 5 par defaut)');
 WriteLn(Cons,' /VERBOSE          Affiche chaque echantillon');
 WriteLn(Cons,' /QUIET            Mode silencieux');
 WriteLn(Cons,' /NOCHART          Aucun graphique dans la console');
 WriteLn(Cons,' /MAXERROR:pct     Code de sortie 2 si le taux d''erreur depasse pct');
 WriteLn(Cons,' /MAXAVG:ms        Code de sortie 2 si le temps moyen depasse ms');
 WriteLn(Cons);
 WriteLn(Cons,'Outils :');
 WriteLn(Cons,' /CHECK            Verifie et affiche le plan sans l''executer');
 WriteLn(Cons,' /SAVE:fichier     Enregistre le plan au format PMT');
 WriteLn(Cons,' /EXPORT:fichier   Exporte le plan au format Apache JMeter (.JMX)');
 WriteLn(Cons,' /SAMPLE:fichier   Ecrit un plan de test d''exemple commente');
 WriteLn(Cons,' /APDEX:t,f        Seuils APDEX en ms (500,1500 par defaut)');
End;

Procedure BuildQuickPlan;
Var
 P,H:PItem;
 S:PStep;
 G,Tmp:Integer;
 Lbl,Host,Path:String;
 Tls:Boolean;
 Port:Word;
Begin
 ClearPlan;
 G:=NewGroup('Utilisateurs');
 With Groups[G]^ do Begin
  Threads:=QThreads;
  RampUp:=QRampUp;
  If QDuration>0 Then Begin
   Duration:=QDuration;
   If QCount<=0 Then Loops:=-1
                Else Loops:=QCount;
  End
   Else
  If QCount>0 Then Loops:=QCount
              Else Loops:=1;
 End;
 P:=QTargets;
 Tmp:=0;
 While P<>NIL do Begin
  Inc(Tmp);
  Case P^.Kind of
   1:Begin
    S:=NewStep(skHttp);
    SetPStr(S^.Url,PS(P^.A));
    S^.Method:=QMethod;
    If QData<>''Then SetPStr(S^.Body,QData);
    H:=QHeaders;
    While H<>NIL do Begin
     AddItem(S^.Headers,ikHeader,PS(H^.A),'','','',0);
     H:=H^.Next;
    End;
    If QAssert<>''Then AddItem(S^.Asserts,akCodeIs,QAssert,'','','',0);
    If QContains<>''Then AddItem(S^.Asserts,akBodyContains,QContains,'','','',0);
    If ParseUrl(PS(P^.A),Tls,Host,Port,Path)Then Lbl:=QMethod+' '+Host+Path
                                          Else Lbl:=QMethod+' '+PS(P^.A);
    S^.Name:=Copy(Lbl,1,80);
    If PlanName='Plan de test'Then PlanName:='Test rapide de '+Copy(PS(P^.A),1,100);
   End;
   2:Begin
    S:=NewStep(skFile);
    SetPStr(S^.Url,PS(P^.A));
    SetPStr(S^.Expect,'OPEN');
    S^.Name:=Copy('Ouverture de '+PS(P^.A),1,80);
    PlanName:='Test d''ouverture de fichier';
   End;
   3:Begin
    S:=NewStep(skExec);
    SetPStr(S^.Url,PS(P^.A));
    SetPStr(S^.Params,QExecParams);
    S^.ExitCode:=-1;
    S^.Name:=Copy('Execution de '+PS(P^.A),1,80);
    PlanName:='Test d''execution de programme';
   End;
  End;
  If S<>NIL Then Begin
   S^.Think:=QThink;
   S^.Timeout:=QTimeout;
  End;
  P:=P^.Next;
 End;
 PlanLoaded:=Tmp>0;
End;

Procedure ApplyVarOverrides;
Var
 P:PItem;
Begin
 P:=VarOverrides;
 While P<>NIL do Begin
  SetGlobalVar(PS(P^.A),PS(P^.B));
  P:=P^.Next;
 End;
End;

Procedure CheckCriteria(Var Code:Integer);
Begin
 If Not HaveResults Then Exit;
 If(MaxErrPct>=0)and(StatErrPct(Total)>MaxErrPct)Then Begin
  WriteLn(Cons,'ECHEC : taux d''erreur de ',RStr(StatErrPct(Total),2),'% superieur a ',RStr(MaxErrPct,2),'%');
  Code:=2;
 End;
 If(MaxAvgMs>=0)and(StatAvg(Total)>MaxAvgMs)Then Begin
  WriteLn(Cons,'ECHEC : temps moyen de ',RStr(StatAvg(Total),0),' ms superieur a ',RStr(MaxAvgMs,0),' ms');
  Code:=2;
 End;
End;

Procedure ProduceOutputs;
Begin
 If Not HaveResults Then Exit;
 If HtmlName=''Then HtmlName:=ListenerFile(lkHtml);
 If Not Quiet Then ShowReport;
 If HtmlName<>''Then Begin
  If HtmlReport(HtmlName)Then Begin
   If Not Quiet Then WriteLn(Cons,'Rapport HTML : ',HtmlName);
   If OpenReport Then OpenInBrowser(HtmlName);
  End;
 End;
 If CsvName<>''Then Begin
  If WriteAggregateCsv(CsvName)Then Begin
   If Not Quiet Then WriteLn(Cons,'Rapport agrege CSV : ',CsvName);
  End
   Else
  WriteLn(Cons,'Impossible de creer ',CsvName);
 End;
 If(JtlName<>'')and Not Quiet and(Pos('/REPORT',ResultSource)=0)and(Copy(ResultSource,1,9)<>'Resultats')Then
  WriteLn(Cons,'Resultats JTL : ',JtlName);
 If ShowGraph Then ShowGraphs;
End;



{ -------------------------------------------------------------------
  Interface graphique : arbre du plan de test (modele d'edition)
  Chaque noeud correspond a un element de JMeter et conserve ses
  proprietes sous la forme de paires CLE=valeur du format PMT. Le
  plan execute est produit en ecrivant l'arbre au format PMT, puis
  en le relisant avec LoadPlanPMT.
  ------------------------------------------------------------------- }

Const
 nkPlan=1;
 nkGroup=2;
 nkHttp=10;
 nkTcp=11;
 nkFile=12;
 nkExec=13;
 nkDns=14;
 nkPause=15;
 nkTx=20;
 nkOnce=21;
 nkIf=22;
 nkLoop=23;
 nkWhile=24;
 nkSimple=25;
 nkHeaders=30;
 nkCookies=31;
 nkDefaults=32;
 nkVars=33;
 nkCsv=34;
 nkTimer=40;
 nkTput=41;
 nkAssert=50;
 nkExtract=51;
 nkListener=60;
 nkDialog=99;

 MaxTpl=39;
 TplKind:Array[1..MaxTpl] of Byte=(
  nkGroup,nkHttp,nkTcp,nkDns,nkFile,nkExec,nkPause,
  nkTx,nkSimple,nkLoop,nkIf,nkWhile,nkOnce,
  nkHeaders,nkCookies,nkDefaults,nkVars,nkCsv,
  nkTimer,nkTimer,nkTimer,nkTput,
  nkAssert,nkAssert,nkAssert,nkAssert,nkAssert,nkAssert,nkAssert,
  nkExtract,nkExtract,nkExtract,nkExtract,
  nkListener,nkListener,nkListener,nkListener,nkListener,nkListener);
 TplText:Array[1..MaxTpl] of String[44]=(
  'Groupe d''unite~s (Thread Group)','Reque^te HTTP','Reque^te TCP','Re~solution DNS',
  'Acce`s fichier','Exe~cution de programme','Pause (Flow Control Action)',
  'Contro^leur de transaction','Contro^leur simple','Contro^leur de boucle',
  'Contro^leur Si (If)','Contro^leur Tant que (While)','Contro^leur Une seule fois',
  'Gestionnaire d''en-te^tes HTTP','Gestionnaire de te~moins (cookies)',
  'Valeurs HTTP par de~faut','Variables de~finies par l''utilisateur','Source de donne~es CSV',
  'Minuterie constante','Minuterie ale~atoire uniforme','Minuterie ale~atoire gaussienne',
  'Minuterie de de~bit constant',
  'Assertion de re~ponse (contient)','Assertion de re~ponse (ne contient pas)',
  'Assertion de re~ponse (e~gale)','Assertion de code de re~ponse','Assertion d''en-te^te',
  'Assertion de dure~e','Assertion de taille',
  'Extracteur par bornes','Extracteur d''expression re~gulie`re','Extracteur JSON',
  'Extracteur d''en-te^te',
  'Rapport de synthe`se','Rapport agre~ge~','Arbre de re~sultats','Graphique de re~sultats',
  'E~criture des re~sultats (JTL)','Tableau de bord HTML');
 TplProps:Array[1..MaxTpl] of String[90]=(
  'NAME=Groupe d''unites|THREADS=1|RAMPUP=1|LOOPS=1',
  'NAME=Requete HTTP|METHOD=GET|URL=http://localhost/',
  'NAME=Requete TCP|HOST=localhost:80|SEND=GET / HTTP/1.0\r\n\r\n',
  'NAME=Resolution DNS|HOST=localhost',
  'NAME=Fichier|PATH=donnees.txt|MODE=READ',
  'NAME=Execution|PROGRAM=|EXITCODE=0',
  'NAME=Pause|DURATION=1000',
  'NAME=Transaction','NAME=Controleur simple','NAME=Controleur de boucle|COUNT=2',
  'NAME=Controleur Si|CONDITION=${variable}==valeur',
  'NAME=Controleur Tant que|CONDITION=${continuer}!=non',
  'NAME=Une seule fois',
  'HEADER=Accept: */*','',
  'BASEURL=http://localhost|TIMEOUT=30000|CONNECTTIMEOUT=10000',
  'VAR=hote=localhost',
  'FILE=donnees.csv|VARS=utilisateur,motdepasse|DELIMITER=,|RECYCLE=true|STOPTHREAD=false',
  'TIMER=CONSTANT|TIMERDELAY=300|TIMERRANGE=0',
  'TIMER=UNIFORM|TIMERDELAY=100|TIMERRANGE=500',
  'TIMER=GAUSSIAN|TIMERDELAY=300|TIMERRANGE=100',
  'THROUGHPUT=60',
  'TYPE=CONTAINS|VALUE=texte','TYPE=NOTCONTAINS|VALUE=erreur','TYPE=EQUALS|VALUE=OK',
  'TYPE=CODE|VALUE=200','TYPE=HEADER|VALUE=Content-Type','TYPE=DURATION|VALUE=1000',
  'TYPE=MINSIZE|VALUE=100',
  'TYPE=BOUNDARY|VAR=titre|LEFT=<title>|RIGHT=</title>|MATCH=1',
  'TYPE=REGEX|VAR=valeur|REGEX=name="(.+?)"|MATCH=1',
  'TYPE=JSON|VAR=jeton|PATH=$.token',
  'TYPE=HEADER|VAR=session|HEADER=Set-Cookie',
  'NAME=Rapport de synthese|TYPE=SUMMARY','NAME=Rapport agrege|TYPE=AGGREGATE',
  'NAME=Arbre de resultats|TYPE=TREE','NAME=Graphique de resultats|TYPE=GRAPH',
  'NAME=Ecriture des resultats|TYPE=WRITER|FILE=resultats.jtl',
  'NAME=Tableau de bord HTML|TYPE=HTML|FILE=rapport.html');

Type
 PGNode=^TGNode;
 TGNode=Record
  Kind:Byte;
  Off:Boolean;       { Element desactive }
  Open:Boolean;      { Deplie dans l'arbre }
  Mark:Boolean;      { Trouve par la recherche }
  Props:PItem;       { A = cle, B = valeur, Off = ligne desactivee }
  Parent,First,Next:PGNode;
 End;

Var
 GRoot:PGNode;

Function GIsSampler(K:Byte):Boolean;
Begin
 GIsSampler:=(K>=nkHttp)and(K<=nkPause);
End;

Function GIsCtl(K:Byte):Boolean;
Begin
 GIsCtl:=(K>=nkTx)and(K<=nkSimple);
End;

Function GIsStep(K:Byte):Boolean;
Begin
 GIsStep:=GIsSampler(K)or GIsCtl(K);
End;

Function GIsItem(K:Byte):Boolean;
Begin
 GIsItem:=K in[nkHeaders,nkCookies,nkDefaults,nkVars,nkTimer,nkTput,nkAssert,nkExtract];
End;

Function GNew(Kind:Byte):PGNode;
Var
 N:PGNode;
Begin
 New(N);
 N^.Kind:=Kind;
 N^.Off:=False;
 N^.Open:=Kind in[nkPlan,nkGroup];
 N^.Mark:=False;
 N^.Props:=NIL;
 N^.Parent:=NIL;
 N^.First:=NIL;
 N^.Next:=NIL;
 GNew:=N;
End;

Procedure GFree(Var N:PGNode);
Var
 C,D:PGNode;
Begin
 If N=NIL Then Exit;
 C:=N^.First;
 While C<>NIL do Begin
  D:=C^.Next;
  GFree(C);
  C:=D;
 End;
 FreeItems(N^.Props);
 Dispose(N);
 N:=NIL;
End;

Function GFindProp(N:PGNode;Const Key:String):PItem;
Var
 P:PItem;
Begin
 GFindProp:=NIL;
 If N=NIL Then Exit;
 P:=N^.Props;
 While P<>NIL do Begin
  If PS(P^.A)=Key Then Begin
   GFindProp:=P;
   Exit;
  End;
  P:=P^.Next;
 End;
End;

Function GGet(N:PGNode;Const Key:String):String;
Var
 P:PItem;
Begin
 P:=GFindProp(N,Key);
 If P=NIL Then GGet:=''
          Else GGet:=PS(P^.B);
End;

Function GHas(N:PGNode;Const Key:String):Boolean;
Begin
 GHas:=GFindProp(N,Key)<>NIL;
End;

Procedure GAddProp(N:PGNode;Const Key,Value:String;Off:Boolean);
Begin
 AddItem(N^.Props,0,Key,Value,'','',0);
 LastItem^.Off:=Off;
End;

Procedure GSet(N:PGNode;Const Key,Value:String);
Var
 P:PItem;
Begin
 P:=GFindProp(N,Key);
 If P=NIL Then GAddProp(N,Key,Value,False)
          Else SetPStr(P^.B,Value);
End;

Procedure GDelKey(N:PGNode;Const Key:String);
Var
 P,Q,Prev:PItem;
Begin
 Prev:=NIL;
 P:=N^.Props;
 While P<>NIL do Begin
  Q:=P^.Next;
  If PS(P^.A)=Key Then Begin
   If Prev=NIL Then N^.Props:=Q
               Else Prev^.Next:=Q;
   P^.Next:=NIL;
   FreeItems(P);
  End
   Else
  Prev:=P;
  P:=Q;
 End;
End;

Function GCountKey(N:PGNode;Const Key:String):Integer;
Var
 P:PItem;
 C:Integer;
Begin
 C:=0;
 P:=N^.Props;
 While P<>NIL do Begin
  If PS(P^.A)=Key Then Inc(C);
  P:=P^.Next;
 End;
 GCountKey:=C;
End;

 { Proprietes sous la forme CLE=valeur|CLE=valeur }
Procedure GSetProps(N:PGNode;Const S:String);
Var
 I:Integer;
 T,K,V:String;
Begin
 I:=1;
 While I<=FieldCount(S,'|')do Begin
  T:=FieldOf(S,'|',I);
  If SplitAt(T,'=',K,V)Then Begin
   If K='VAR'Then GAddProp(N,K,V,False)
             Else GSet(N,K,V);
  End
   Else
  If T<>''Then GSet(N,T,'');
  Inc(I);
 End;
End;

Function GLastChild(P:PGNode):PGNode;
Var
 C:PGNode;
Begin
 C:=P^.First;
 If C<>NIL Then While C^.Next<>NIL do C:=C^.Next;
 GLastChild:=C;
End;

Function GPrev(N:PGNode):PGNode;
Var
 C:PGNode;
Begin
 GPrev:=NIL;
 If(N=NIL)or(N^.Parent=NIL)Then Exit;
 C:=N^.Parent^.First;
 If C=N Then Exit;
 While(C<>NIL)and(C^.Next<>N)do C:=C^.Next;
 GPrev:=C;
End;

Procedure GAppend(P,C:PGNode);
Var
 L:PGNode;
Begin
 C^.Parent:=P;
 C^.Next:=NIL;
 L:=GLastChild(P);
 If L=NIL Then P^.First:=C
          Else L^.Next:=C;
End;

Procedure GInsertAfter(Ref,C:PGNode);
Begin
 C^.Parent:=Ref^.Parent;
 C^.Next:=Ref^.Next;
 Ref^.Next:=C;
End;

Procedure GInsertBefore(Ref,C:PGNode);
Var
 P:PGNode;
Begin
 P:=GPrev(Ref);
 C^.Parent:=Ref^.Parent;
 C^.Next:=Ref;
 If P=NIL Then Ref^.Parent^.First:=C
          Else P^.Next:=C;
End;

Procedure GUnlink(N:PGNode);
Var
 P:PGNode;
Begin
 If N^.Parent=NIL Then Exit;
 P:=GPrev(N);
 If P=NIL Then N^.Parent^.First:=N^.Next
          Else P^.Next:=N^.Next;
 N^.Next:=NIL;
 N^.Parent:=NIL;
End;

Function GClone(N:PGNode):PGNode;
Var
 R,C:PGNode;
 P:PItem;
Begin
 R:=GNew(N^.Kind);
 R^.Off:=N^.Off;
 R^.Open:=N^.Open;
 P:=N^.Props;
 While P<>NIL do Begin
  GAddProp(R,PS(P^.A),PS(P^.B),P^.Off);
  P:=P^.Next;
 End;
 C:=N^.First;
 While C<>NIL do Begin
  GAppend(R,GClone(C));
  C:=C^.Next;
 End;
 GClone:=R;
End;

Function GIsAncestor(A,N:PGNode):Boolean;
Begin
 GIsAncestor:=False;
 While N<>NIL do Begin
  If N=A Then Begin
   GIsAncestor:=True;
   Exit;
  End;
  N:=N^.Parent;
 End;
End;

Function GHasChildKind(P:PGNode;K:Byte):Boolean;
Var
 C:PGNode;
Begin
 GHasChildKind:=False;
 C:=P^.First;
 While C<>NIL do Begin
  If C^.Kind=K Then GHasChildKind:=True;
  C:=C^.Next;
 End;
End;

Function GChildKind(P:PGNode;K:Byte):PGNode;
Var
 C:PGNode;
Begin
 GChildKind:=NIL;
 C:=P^.First;
 While C<>NIL do Begin
  If C^.Kind=K Then Begin
   GChildKind:=C;
   Exit;
  End;
  C:=C^.Next;
 End;
End;

 { Regles d'imbrication des elements (comme dans JMeter) }
Function GCanContain(P:PGNode;K:Byte;Ignore:PGNode):Boolean;
Var
 R:Boolean;
 C:PGNode;
Begin
 R:=False;
 If P<>NIL Then Case P^.Kind of
  nkPlan:R:=K in[nkGroup,nkHeaders,nkCookies,nkDefaults,nkVars,nkCsv,nkListener];
  nkGroup:R:=GIsStep(K)or(K in[nkHeaders,nkCsv,nkTimer,nkTput,nkAssert]);
  nkTx,nkOnce,nkIf,nkLoop,nkWhile,nkSimple:R:=GIsStep(K);
  nkHttp:R:=K in[nkHeaders,nkAssert,nkExtract,nkTimer];
  nkTcp,nkFile,nkExec,nkDns:R:=K in[nkAssert,nkExtract,nkTimer];
 End;
  { Un seul element de ce type par parent }
 If R and(K in[nkCookies,nkDefaults,nkTimer,nkTput])Then Begin
  C:=P^.First;
  While C<>NIL do Begin
   If(C^.Kind=K)and(C<>Ignore)Then R:=False;
   C:=C^.Next;
  End;
 End;
 GCanContain:=R;
End;

Function GKindName(K:Byte):String;
Begin
 Case K of
  nkPlan:GKindName:='Plan de test';
  nkGroup:GKindName:='Groupe d''unite~s';
  nkHttp:GKindName:='Reque^te HTTP';
  nkTcp:GKindName:='Reque^te TCP';
  nkFile:GKindName:='Acce`s fichier';
  nkExec:GKindName:='Exe~cution de programme';
  nkDns:GKindName:='Re~solution DNS';
  nkPause:GKindName:='Pause (Flow Control Action)';
  nkTx:GKindName:='Contro^leur de transaction';
  nkOnce:GKindName:='Contro^leur Une seule fois';
  nkIf:GKindName:='Contro^leur Si (If)';
  nkLoop:GKindName:='Contro^leur de boucle';
  nkWhile:GKindName:='Contro^leur Tant que (While)';
  nkSimple:GKindName:='Contro^leur simple';
  nkHeaders:GKindName:='Gestionnaire d''en-te^tes HTTP';
  nkCookies:GKindName:='Gestionnaire de te~moins HTTP';
  nkDefaults:GKindName:='Valeurs HTTP par de~faut';
  nkVars:GKindName:='Variables de~finies par l''utilisateur';
  nkCsv:GKindName:='Source de donne~es CSV';
  nkTimer:GKindName:='Minuterie';
  nkTput:GKindName:='Minuterie de de~bit constant';
  nkAssert:GKindName:='Assertion de re~ponse';
  nkExtract:GKindName:='Extracteur';
  nkListener:GKindName:='Re~cepteur';
  Else GKindName:='';
 End;
End;

Function GSecName(K:Byte):String;
Begin
 Case K of
  nkHttp:GSecName:='HTTP';
  nkTcp:GSecName:='TCP';
  nkFile:GSecName:='FILE';
  nkExec:GSecName:='EXEC';
  nkDns:GSecName:='DNS';
  nkPause:GSecName:='PAUSE';
  nkTx:GSecName:='TRANSACTION';
  nkOnce:GSecName:='ONCE';
  nkIf:GSecName:='IF';
  nkLoop:GSecName:='LOOP';
  nkWhile:GSecName:='WHILE';
  nkSimple:GSecName:='SIMPLE';
  Else GSecName:='';
 End;
End;

Function GEndName(K:Byte):String;
Begin
 Case K of
  nkTx:GEndName:='ENDTRANSACTION';
  nkOnce:GEndName:='ENDONCE';
  nkIf:GEndName:='ENDIF';
  nkLoop:GEndName:='ENDLOOP';
  nkWhile:GEndName:='ENDWHILE';
  Else GEndName:='ENDSIMPLE';
 End;
End;

Function GAssertDesc(N:PGNode):String;
Var
 T,V:String;
Begin
 T:=GGet(N,'TYPE');
 V:=GGet(N,'VALUE');
 If T='CODE'Then GAssertDesc:='Assertion : code = '+V Else
 If T='NOTCODE'Then GAssertDesc:='Assertion : code <> '+V Else
 If T='NOTCONTAINS'Then GAssertDesc:='Assertion : ne contient pas "'+V+'"' Else
 If T='EQUALS'Then GAssertDesc:='Assertion : e~gale "'+V+'"' Else
 If T='NOTEQUALS'Then GAssertDesc:='Assertion : diffe~rente de "'+V+'"' Else
 If T='HEADER'Then GAssertDesc:='Assertion d''en-te^te : "'+V+'"' Else
 If T='NOTHEADER'Then GAssertDesc:='Assertion d''en-te^te : sans "'+V+'"' Else
 If T='DURATION'Then GAssertDesc:='Assertion de dure~e : <= '+V+' ms' Else
 If T='MINSIZE'Then GAssertDesc:='Assertion de taille : >= '+V+' octets' Else
 If T='MAXSIZE'Then GAssertDesc:='Assertion de taille : <= '+V+' octets'
               Else GAssertDesc:='Assertion : contient "'+V+'"';
End;

 { Texte affiche dans l'arbre }
Function GLabel(N:PGNode):String;
Var
 S,T:String;
Begin
 S:='';
 Case N^.Kind of
  nkHeaders:S:='Gestionnaire d''en-te^tes HTTP ('+IStr(GCountKey(N,'HEADER'))+')';
  nkCookies:S:='Gestionnaire de te~moins HTTP';
  nkDefaults:S:='Valeurs HTTP par de~faut';
  nkVars:S:='Variables de~finies par l''utilisateur ('+IStr(GCountKey(N,'VAR'))+')';
  nkCsv:S:='Source CSV : '+GGet(N,'FILE');
  nkTimer:Begin
   T:=GGet(N,'TIMER');
   If T='UNIFORM'Then S:='Minuterie ale~atoire uniforme ('+GGet(N,'TIMERDELAY')+' + 0..'+
                       GGet(N,'TIMERRANGE')+' ms)' Else
   If T='GAUSSIAN'Then S:='Minuterie gaussienne ('+GGet(N,'TIMERDELAY')+' ms, e~cart '+
                        GGet(N,'TIMERRANGE')+')'
                  Else S:='Minuterie constante ('+GGet(N,'TIMERDELAY')+' ms)';
  End;
  nkTput:S:='Minuterie de de~bit constant ('+GGet(N,'THROUGHPUT')+'/min)';
  nkAssert:S:=GAssertDesc(N);
  nkExtract:Begin
   T:=GGet(N,'TYPE');
   If T='JSON'Then S:='Extracteur JSON : '+GGet(N,'VAR')+' = '+GGet(N,'PATH') Else
   If T='HEADER'Then S:='Extracteur d''en-te^te : '+GGet(N,'VAR')+' = '+GGet(N,'HEADER') Else
   If T='REGEX'Then S:='Extracteur d''expression re~gulie`re : '+GGet(N,'VAR')
               Else S:='Extracteur par bornes : '+GGet(N,'VAR');
  End;
  Else Begin
   S:=GGet(N,'NAME');
   If S=''Then S:=GKindName(N^.Kind);
  End;
 End;
 GLabel:=S;
End;

{ --- Ecriture de l'arbre au format PMT ------------------------------- }

Procedure GWriteKV(Var F:Text;Off:Boolean;Const Key,Value:String);
Begin
 If Off Then Write(F,'-');
 WriteLn(F,Key,'=',Value);
End;

Procedure GWriteProps(Var F:Text;N:PGNode;Off:Boolean);
Var
 P:PItem;
Begin
 P:=N^.Props;
 While P<>NIL do Begin
  If PS(P^.B)<>''Then GWriteKV(F,Off or P^.Off,PS(P^.A),PS(P^.B));
  P:=P^.Next;
 End;
End;

 { Elements rattaches a une section (en-tetes, minuteries, assertions...) }
Procedure GWriteItem(Var F:Text;C:PGNode);
Var
 T:String;
Begin
 Case C^.Kind of
  nkHeaders,nkVars,nkDefaults:GWriteProps(F,C,C^.Off);
  nkCookies:GWriteKV(F,C^.Off,'COOKIES','true');
  nkTimer:Begin
   T:=GGet(C,'TIMER');
   If T=''Then T:='CONSTANT';
   GWriteKV(F,C^.Off,'TIMER',T);
   WriteLn(F,'TIMERDELAY=',StrToLong(GGet(C,'TIMERDELAY'),0));
   WriteLn(F,'TIMERRANGE=',StrToLong(GGet(C,'TIMERRANGE'),0));
  End;
  nkTput:GWriteKV(F,C^.Off,'THROUGHPUT',GGet(C,'THROUGHPUT'));
  nkAssert:Begin
   T:=GGet(C,'TYPE');
   If T=''Then T:='CONTAINS';
   GWriteKV(F,C^.Off,'ASSERT_'+T,GGet(C,'VALUE'));
  End;
  nkExtract:Begin
   T:=GGet(C,'TYPE');
   If T='JSON'Then GWriteKV(F,C^.Off,'EXTRACT_JSON',GGet(C,'VAR')+'|'+GGet(C,'PATH')+'|'+GGet(C,'DEFAULT')) Else
   If T='HEADER'Then GWriteKV(F,C^.Off,'EXTRACT_HEADER',GGet(C,'VAR')+'|'+GGet(C,'HEADER')+'|'+
                              GGet(C,'DEFAULT')) Else
   If T='REGEX'Then GWriteKV(F,C^.Off,'EXTRACT_REGEX',GGet(C,'VAR')+'|'+GGet(C,'REGEX')+'|'+
                             IStr(StrToLong(GGet(C,'MATCH'),1))+'|'+GGet(C,'DEFAULT'))
    Else GWriteKV(F,C^.Off,'EXTRACT',GGet(C,'VAR')+'|'+GGet(C,'LEFT')+'|'+GGet(C,'RIGHT')+'|'+
                  IStr(StrToLong(GGet(C,'MATCH'),1))+'|'+GGet(C,'DEFAULT'));
  End;
 End;
End;

Procedure GWriteItems(Var F:Text;N:PGNode);
Var
 C:PGNode;
Begin
 C:=N^.First;
 While C<>NIL do Begin
  If GIsItem(C^.Kind)Then GWriteItem(F,C);
  C:=C^.Next;
 End;
End;

Procedure GWriteSection(Var F:Text;N:PGNode;Const Sec:String);
Begin
 WriteLn(F);
 If N^.Off Then WriteLn(F,'[-',Sec,']')
           Else WriteLn(F,'[',Sec,']');
 GWriteProps(F,N,False);
End;

Procedure GWriteCsvs(Var F:Text;N:PGNode);
Var
 C:PGNode;
Begin
 C:=N^.First;
 While C<>NIL do Begin
  If C^.Kind=nkCsv Then GWriteSection(F,C,'CSV');
  C:=C^.Next;
 End;
End;

Procedure GWriteStep(Var F:Text;N:PGNode);
Var
 C:PGNode;
Begin
 GWriteSection(F,N,GSecName(N^.Kind));
 GWriteItems(F,N);
 If GIsCtl(N^.Kind)Then Begin
  C:=N^.First;
  While C<>NIL do Begin
   If GIsStep(C^.Kind)Then GWriteStep(F,C);
   C:=C^.Next;
  End;
  WriteLn(F);
  WriteLn(F,'[',GEndName(N^.Kind),']');
 End;
End;

Function GWriteFile(Const FileName:String;Root:PGNode):Boolean;
Var
 F:Text;
 C,D:PGNode;
Begin
 GWriteFile:=False;
 Assign(F,FileName);
 {$I-}Rewrite(F);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(F,'; Plan de test PMETER ',PMeterVersion,' - ',DateTimeStr);
 WriteLn(F);
 WriteLn(F,'[PLAN]');
 GWriteProps(F,Root,False);
 If Not GHasChildKind(Root,nkCookies)Then WriteLn(F,'COOKIES=false');
 GWriteItems(F,Root);
 GWriteCsvs(F,Root);
 C:=Root^.First;
 While C<>NIL do Begin
  If C^.Kind=nkGroup Then Begin
   GWriteSection(F,C,'THREADGROUP');
   GWriteItems(F,C);
   GWriteCsvs(F,C);
   D:=C^.First;
   While D<>NIL do Begin
    If GIsStep(D^.Kind)Then GWriteStep(F,D);
    D:=D^.Next;
   End;
  End;
  C:=C^.Next;
 End;
 C:=Root^.First;
 While C<>NIL do Begin
  If C^.Kind=nkListener Then GWriteSection(F,C,'LISTENER');
  C:=C^.Next;
 End;
 {$I-}Close(F);{$I+}
 GWriteFile:=IOResult=0;
End;

{ --- Lecture d'un fichier PMT dans l'arbre --------------------------- }

Function GChildOrNew(P:PGNode;K:Byte):PGNode;
Var
 C:PGNode;
Begin
 C:=GChildKind(P,K);
 If C=NIL Then Begin
  C:=GNew(K);
  GAppend(P,C);
 End;
 GChildOrNew:=C;
End;

 { Cle d'element (en-tete, minuterie, assertion, extracteur) : ajoute
   l'enfant correspondant. Retourne False si la cle n'en est pas une. }
Function GReadItemKey(P:PGNode;Const Key,Value:String;Off:Boolean):Boolean;
Var
 C:PGNode;
 T:String;
Begin
 GReadItemKey:=True;
 If Key='HEADER'Then Begin
  C:=GChildOrNew(P,nkHeaders);
  GAddProp(C,'HEADER',Value,Off);
 End
  Else
 If(Key='TIMER')or(Key='TIMERDELAY')or(Key='TIMERRANGE')or((Key='THINK')and(P^.Kind=nkGroup))Then Begin
  C:=GChildOrNew(P,nkTimer);
  If Key='TIMER'Then Begin
   T:=UpStr(Value);
   If(T='UNIFORM')or(T='UNIFORME')or(T='RANDOM')Then T:='UNIFORM' Else
   If(T='GAUSSIAN')or(T='GAUSSIEN')Then T:='GAUSSIAN'
                                   Else T:='CONSTANT';
   GSet(C,'TIMER',T);
   If Off Then C^.Off:=True;
  End
   Else
  If Key='TIMERRANGE'Then GSet(C,'TIMERRANGE',Value)
   Else
  Begin
   GSet(C,'TIMERDELAY',Value);
   If Not GHas(C,'TIMER')Then GSet(C,'TIMER','CONSTANT');
  End;
 End
  Else
 If(Key='THROUGHPUT')and(P^.Kind=nkGroup)Then Begin
  C:=GChildOrNew(P,nkTput);
  GSet(C,'THROUGHPUT',Value);
  C^.Off:=Off;
 End
  Else
 If Copy(Key,1,7)='ASSERT_'Then Begin
  T:=Copy(Key,8,255);
  If T='RESPONSECODE'Then T:='CODE' Else
  If T='TEXT'Then T:='CONTAINS' Else
  If T='MAXTIME'Then T:='DURATION' Else
  If T='SIZE'Then T:='MINSIZE';
  C:=GNew(nkAssert);
  GSet(C,'TYPE',T);
  GSet(C,'VALUE',Value);
  C^.Off:=Off;
  GAppend(P,C);
 End
  Else
 If Copy(Key,1,7)='EXTRACT'Then Begin
  C:=GNew(nkExtract);
  C^.Off:=Off;
  GAppend(P,C);
  GSet(C,'VAR',FieldOf(Value,'|',1));
  If Key='EXTRACT_JSON'Then Begin
   GSet(C,'TYPE','JSON');
   GSet(C,'PATH',FieldOf(Value,'|',2));
   GSet(C,'DEFAULT',FieldOf(Value,'|',3));
  End
   Else
  If Key='EXTRACT_HEADER'Then Begin
   GSet(C,'TYPE','HEADER');
   GSet(C,'HEADER',FieldOf(Value,'|',2));
   GSet(C,'DEFAULT',FieldOf(Value,'|',3));
  End
   Else
  If Key='EXTRACT_REGEX'Then Begin
   GSet(C,'TYPE','REGEX');
   GSet(C,'REGEX',FieldOf(Value,'|',2));
   GSet(C,'MATCH',FieldOf(Value,'|',3));
   GSet(C,'DEFAULT',FieldOf(Value,'|',4));
  End
   Else
  Begin
   GSet(C,'TYPE','BOUNDARY');
   GSet(C,'LEFT',FieldOf(Value,'|',2));
   GSet(C,'RIGHT',FieldOf(Value,'|',3));
   GSet(C,'MATCH',FieldOf(Value,'|',4));
   GSet(C,'DEFAULT',FieldOf(Value,'|',5));
  End;
 End
  Else
 GReadItemKey:=False;
End;

 { Normalisation des synonymes de cles }
Function GNormKey(K:Byte;Const Key:String):String;
Var
 R:String;
Begin
 R:=Key;
 If(R='LABEL')or(R='NOM')Then R:='NAME' Else
 If R='THINKTIME'Then R:='THINK';
 Case K of
  nkPlan:If R='CONSECUTIVE'Then R:='SERIAL' Else
         If R='APDEX_SATISFIED'Then R:='APDEX_T' Else
         If R='APDEX_TOLERATED'Then R:='APDEX_F' Else
         If R='DESCRIPTION'Then R:='COMMENT' Else
         If R='DEFAULTURL'Then R:='BASEURL' Else
         If R='VARIABLE'Then R:='VAR';
  nkGroup:If(R='USERS')or(R='UNITES')Then R:='THREADS' Else
          If R='RAMP'Then R:='RAMPUP' Else
          If(R='COUNT')or(R='ITERATIONS')Then R:='LOOPS' Else
          If R='DUREE'Then R:='DURATION' Else
          If R='DELAI'Then R:='DELAY';
  nkHttp:If R='PATH'Then R:='URL' Else
         If R='FOLLOWREDIRECTS'Then R:='FOLLOW';
  nkTcp:If R='SERVER'Then R:='HOST' Else
        If(R='REQUEST')or(R='DATA')Then R:='SEND';
  nkDns:If R='SERVER'Then R:='HOST';
  nkFile:If(R='FILE')or(R='FICHIER')Then R:='PATH' Else
         If R='TAILLE'Then R:='SIZE';
  nkExec:If(R='COMMAND')or(R='PROGRAMME')Then R:='PROGRAM' Else
         If(R='ARGS')or(R='ARGUMENTS')Then R:='PARAMS' Else
         If R='RETURNCODE'Then R:='EXITCODE';
  nkPause:If(R='DELAY')or(R='DUREE')Then R:='DURATION';
  nkLoop:If(R='LOOPS')or(R='ITERATIONS')Then R:='COUNT';
  nkIf,nkWhile:If R='IF'Then R:='CONDITION';
  nkCsv:If(R='FILENAME')or(R='FICHIER')Then R:='FILE' Else
        If(R='VARIABLES')or(R='NAMES')Then R:='VARS' Else
        If R='DELIM'Then R:='DELIMITER';
  nkListener:If R='FICHIER'Then R:='FILE';
 End;
 GNormKey:=R;
End;

Function GReadFile(Const FileName:String):PGNode;
Var
 F:Text;
 Line,Sec,Key,Value:String;
 Root,Cur,Grp,N:PGNode;
 Stack:Array[1..32] of PGNode;
 Depth,P:Integer;
 Off,KeyOff,CookieSeen:Boolean;
 K:Byte;
Begin
 GReadFile:=NIL;
 Assign(F,FileName);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Exit;
 Root:=GNew(nkPlan);
 GSet(Root,'NAME','Plan de test');
 Cur:=Root;
 Grp:=NIL;
 Depth:=0;
 CookieSeen:=False;
 While Not EOF(F)do Begin
  ReadLn(F,Line);
  Line:=Trim(Line);
  If(Line='')or(Line[1]in[';','#'])or(Copy(Line,1,2)='//')Then Continue;
  If Line[1]='['Then Begin
   P:=Pos(']',Line);
   If P=0 Then P:=Length(Line)+1;
   Sec:=UpStr(Trim(Copy(Line,2,P-2)));
   Off:=(Sec<>'')and(Sec[1]='-');
   If Off Then Sec:=Trim(Copy(Sec,2,255));
   K:=0;
   If(Sec='PLAN')or(Sec='TESTPLAN')Then Begin
    Cur:=Root;
    Continue;
   End;
   If(Sec='VARIABLES')or(Sec='VARS')Then Begin
    Cur:=GNew(nkVars);
    Cur^.Off:=Off;
    GAppend(Root,Cur);
    Continue;
   End;
   If(Sec='THREADGROUP')or(Sec='GROUP')or(Sec='GROUPE')Then Begin
    Grp:=GNew(nkGroup);
    Grp^.Off:=Off;
    GSet(Grp,'NAME','Groupe d''unites');
    GAppend(Root,Grp);
    Depth:=1;
    Stack[1]:=Grp;
    Cur:=Grp;
    Continue;
   End;
   If(Sec='HTTP')or(Sec='REQUEST')or(Sec='HTTPREQUEST')Then K:=nkHttp Else
   If Sec='TCP'Then K:=nkTcp Else
   If(Sec='FILE')or(Sec='FICHIER')Then K:=nkFile Else
   If(Sec='EXEC')or(Sec='PROCESS')Then K:=nkExec Else
   If Sec='DNS'Then K:=nkDns Else
   If Sec='PAUSE'Then K:=nkPause Else
   If Sec='TRANSACTION'Then K:=nkTx Else
   If(Sec='ONCE')or(Sec='ONCEONLY')Then K:=nkOnce Else
   If(Sec='IF')or(Sec='SI')Then K:=nkIf Else
   If(Sec='LOOP')or(Sec='BOUCLE')Then K:=nkLoop Else
   If(Sec='WHILE')or(Sec='TANTQUE')Then K:=nkWhile Else
   If(Sec='SIMPLE')or(Sec='CONTROLLER')Then K:=nkSimple;
   If K<>0 Then Begin
    If Grp=NIL Then Begin
     Grp:=GNew(nkGroup);
     GSet(Grp,'NAME','Groupe d''unites');
     GAppend(Root,Grp);
     Depth:=1;
     Stack[1]:=Grp;
    End;
    N:=GNew(K);
    N^.Off:=Off;
    GAppend(Stack[Depth],N);
    If GIsCtl(K)and(Depth<32)Then Begin
     Inc(Depth);
     Stack[Depth]:=N;
     N^.Open:=True;
    End;
    Cur:=N;
    Continue;
   End;
   If(Copy(Sec,1,3)='END')or(Sec='/TRANSACTION')Then Begin
    If Depth>1 Then Dec(Depth);
    Cur:=NIL;
    Continue;
   End;
   If(Sec='CSV')or(Sec='CSVDATASET')Then Begin
    Cur:=GNew(nkCsv);
    Cur^.Off:=Off;
    If Grp=NIL Then GAppend(Root,Cur)
               Else GAppend(Grp,Cur);
    Continue;
   End;
   If(Sec='LISTENER')or(Sec='RECEPTEUR')Then Begin
    Cur:=GNew(nkListener);
    Cur^.Off:=Off;
    GSet(Cur,'NAME','Rapport de synthese');
    GSet(Cur,'TYPE','SUMMARY');
    GAppend(Root,Cur);
    Continue;
   End;
   Cur:=NIL;
   Continue;
  End;
  If Cur=NIL Then Continue;
  P:=Pos('=',Line);
  If P=0 Then Continue;
  Key:=UpStr(Trim(Copy(Line,1,P-1)));
  Value:=Trim(Copy(Line,P+1,255));
  If(Length(Value)>=2)and(Value[1]='"')and(Value[Length(Value)]='"')Then
   Value:=Copy(Value,2,Length(Value)-2);
  KeyOff:=(Key<>'')and(Key[1]='-');
  If KeyOff Then Key:=Copy(Key,2,255);
  Key:=GNormKey(Cur^.Kind,Key);
  Case Cur^.Kind of
   nkPlan:Begin
    If(Key='BASEURL')or(Key='PROXY')or(Key='KEEPALIVE')or(Key='TIMEOUT')or
      (Key='CONNECTTIMEOUT')or(Key='USERAGENT')Then Begin
     N:=GChildOrNew(Root,nkDefaults);
     GSet(N,Key,Value);
     If KeyOff Then N^.Off:=True;
    End
     Else
    If Key='COOKIES'Then Begin
     CookieSeen:=True;
     If StrToBool(Value,True)or KeyOff Then Begin
      N:=GChildOrNew(Root,nkCookies);
      N^.Off:=KeyOff;
     End;
    End
     Else
    If Key='VAR'Then GAddProp(GChildOrNew(Root,nkVars),'VAR',Value,KeyOff) Else
    If Key='HEADER'Then GAddProp(GChildOrNew(Root,nkHeaders),'HEADER',Value,KeyOff)
     Else GSet(Root,Key,Value);
   End;
   nkVars:GAddProp(Cur,'VAR',Key+'='+Value,KeyOff);
   nkCsv:Begin
    If Key='DELIMITER'Then Begin
     If Value=''Then Value:=',';
    End;
    GSet(Cur,Key,Value);
   End;
   nkListener:Begin
    If Key='TYPE'Then Value:=ListenerTypeName(ParseListenerType(Value));
    GSet(Cur,Key,Value);
   End;
   Else Begin
    If Not GReadItemKey(Cur,Key,Value,KeyOff)Then Begin
     If Key='PARAM'Then GAddProp(Cur,Key,Value,KeyOff) Else
     If(Key='PORT')and(Cur^.Kind=nkTcp)Then GSet(Cur,'HOST',GGet(Cur,'HOST')+':'+Value) Else
     If Key='ONERROR'Then GSet(Cur,Key,UpStr(Value)) Else
     If Key='METHOD'Then GSet(Cur,Key,UpStr(Value)) Else
     If Key='MODE'Then GSet(Cur,Key,UpStr(Value))
                  Else GSet(Cur,Key,Value);
    End;
   End;
  End;
 End;
 Close(F);
 If Not CookieSeen Then GChildOrNew(Root,nkCookies);
 GReadFile:=Root;
End;

 { Nouveau noeud a partir d'un modele du menu Ajouter }
Function GFromTpl(T:Integer):PGNode;
Var
 N:PGNode;
Begin
 N:=GNew(TplKind[T]);
 GSetProps(N,TplProps[T]);
 GFromTpl:=N;
End;



{ ====================================================================
  Interface Presentation Manager d'OS2-Zero
  ==================================================================== }

 { Texte francais code a la maniere du PMETER d'origine (lettre suivie
   de ~ aigu, ` grave, ^ circonflexe, % cedille) -> page de code 850 }
Function Fr(Const S:String):String;
Var
 I:Integer;
 R:String;
 C,M,T:Char;
Begin
 R:='';
 I:=1;
 While I<=Length(S)do Begin
  C:=S[I];
  If I<Length(S)Then M:=S[I+1]
                Else M:=#0;
  T:=#0;
  Case M of
   '~':Case C of
    'e':T:=#130;
    'E':T:=#144;
    'a':T:=#160;
    'i':T:=#161;
    'o':T:=#162;
    'u':T:=#163;
   End;
   '`':Case C of
    'e':T:=#138;
    'a':T:=#133;
    'u':T:=#151;
    'A','E':T:=C;
   End;
   '^':Case C of
    'e':T:=#136;
    'a':T:=#131;
    'i':T:=#140;
    'o':T:=#147;
    'u':T:=#150;
    'E':T:='E';
   End;
   '%':Case C of
    'c':T:=#135;
    'C':T:=#128;
   End;
  End;
  If T<>#0 Then Begin
   R:=R+T;
   Inc(I,2);
  End
   Else
  Begin
   R:=R+C;
   Inc(I);
  End;
 End;
 Fr:=R;
End;

Const
 WM_CREATE=$0001;
 WM_SIZE=$0007;
 WM_COMMAND=$0020;
 WM_PAINT=$0023;
 WM_TIMER=$0024;
 WM_CLOSE=$0029;
 WM_QUIT=$002A;
 WM_CONTROL=$0030;
 WM_VSCROLL=$0031;
 WM_MOUSEMOVE=$0070;
 WM_BUTTON1DOWN=$0071;
 WM_BUTTON1UP=$0072;
 WM_BUTTON1DBLCLK=$0073;
 WM_BUTTON2DOWN=$0074;
 WM_CHAR=$007A;
 WM_USER=$1000;
 WM_REBUILD=$1001;      { Reconstruire le formulaire (type change) }
 FCF_TITLEBAR=1;
 FCF_SYSMENU=2;
 FCF_MINBUTTON=$10;
 FCF_DLGBORDER=$100;
 FCF_TASKLIST=$800;
 HWND_DESKTOP=1;
 HWND_TOP=3;
 SWP_SIZE=1;
 SWP_MOVE=2;
 SWP_ZORDER=4;
 SWP_SHOW=8;
 SWP_ACTIVATE=$80;
 SV_CXSCREEN=20;
 SV_CYSCREEN=21;
 MIS_TEXT=1;
 MIS_SEPARATOR=4;
 MIS_SUBMENU=$10;
 MIA_CHECKED=$2000;
 MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 MB_OK=0;
 MB_YESNO=4;
 MB_YESNOCANCEL=5;
 MB_QUERY=$10;
 MB_WARNING=$20;
 MB_INFORMATION=$30;
 MB_ERROR=$40;
 MB_MOVEABLE=$4000;
 MBID_YES=6;
 MBID_NO=7;
 MBID_CANCEL=2;
 KC_CHAR=1;
 KC_VIRTUALKEY=2;
 KC_SHIFT=8;
 KC_CTRL=$10;
 KC_ALT=$20;
 KC_KEYUP=$40;
 VK_TAB=$06;
 VK_BACKTAB=$07;
 VK_NEWLINE=$08;
 VK_ESC=$0F;
 VK_PAGEUP=$11;
 VK_PAGEDOWN=$12;
 VK_END=$13;
 VK_HOME=$14;
 VK_LEFT=$15;
 VK_UP=$16;
 VK_RIGHT=$17;
 VK_DOWN=$18;
 VK_INSERT=$1A;
 VK_DELETE=$1B;
 VK_ENTER=$1E;
 VK_F1=$20;
 VK_F2=$21;
 VK_F3=$22;
 VK_F5=$24;
 CLR_WHITE=-2;
 CLR_BLACK=-1;
 CLR_PALEGRAY=15;
 WC_COMBOBOX=$FFFF0002;
 WC_BUTTON=$FFFF0003;
 WC_ENTRYFIELD=$FFFF0006;
 WC_LISTBOX=$FFFF0007;
 WS_VISIBLE=$80000000;
 WS_TABSTOP=$00020000;
 WS_GROUP=$00010000;
 BS_PUSHBUTTON=0;
 BS_AUTOCHECKBOX=2;
 BS_DEFAULT=$0400;
 CBS_DROPDOWNLIST=4;
 ES_AUTOSCROLL=4;
 ES_MARGIN=8;
 EM_SETTEXTLIMIT=$0143;
 BM_QUERYCHECK=$0124;
 BM_SETCHECK=$0125;
 BN_CLICKED=1;
 EN_CHANGE=4;
 LM_INSERTITEM=$0161;
 LM_SELECTITEM=$0164;
 LM_QUERYSELECTION=$0165;
 LM_DELETEALL=$016E;
 LN_SELECT=1;
 LN_ENTER=5;
 CBN_LBSELECT=3;

Function WinInitialize(Fl:LongInt):LongInt;External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt;External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt;External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt;External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt;External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt;External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt;External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt;External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt;External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt;External 'PMWIN';
Function WinFillRect(Hps,P,C:LongInt):LongInt;External 'PMWIN';
Function WinDrawText(Hps,Cch,P,PR,Fg,Bg,Fl:LongInt):LongInt;External 'PMWIN';
Function WinInvalidateRect(H,P,Inc:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt;External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt;External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt;External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt;External 'PMWIN';
Function WinPostMsg(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt;External 'PMWIN';
Function WinPopupMenu(HPar,HOwn,HMenu,X,Y,Id,Fs:LongInt):LongInt;External 'PMWIN';
Function WinStartTimer(Hab,H,Id,Dt:LongInt):LongInt;External 'PMWIN';
Function WinStopTimer(Hab,H,Id:LongInt):LongInt;External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinQueryFocus(HD:LongInt):LongInt;External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt;External 'PMWIN';
Function WinAlarm(HD,Typ:LongInt):LongInt;External 'PMWIN';
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt;External 'PMWIN';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt;External 'PMGPI';
Function VioGetFont(PInfo,H:LongInt):LongInt;External 'VIOCALLS' Name 'VioGetFont';
Function DosCreateThread(PTid,PFn,Param,Flags,CbStack:LongInt):LongInt;External 'DOSCALLS';
Function DosFindFirst(PSpec,PHDir,Attr,PBuf,CbBuf,PCount,Level:LongInt):LongInt;External 'DOSCALLS';
Function DosFindNext(HDir,PBuf,CbBuf,PCount:LongInt):LongInt;External 'DOSCALLS';
Function DosFindClose(HDir:LongInt):LongInt;External 'DOSCALLS';
Function DosScanEnv(PName,PPValue:LongInt):LongInt;External 'DOSCALLS';

Const
  { Zone cliente de la fenetre principale (Y vers le bas) }
 CW=632;
 CH=424;
 RowH=16;
  { Arbre }
 TX1=4;
 TY1=4;
 TX2=203;
 TY2=CH-27;
  { Panneau des proprietes }
 PX1=212;
 PX2=CW-5;
  { Barre d'etat }
 SY1=CH-22;
  { Couleurs de l'image (palette de 16 couleurs) }
 cBlack=0;
 cNavy=1;
 cGreen=2;
 cTeal=3;
 cMaroon=4;
 cPurple=5;
 cOlive=6;
 cGray=7;      { Gris clair des boites de dialogue }
 cDark=8;
 cBlue=9;
 cLime=10;
 cCyan=11;
 cRed=12;
 cMagenta=13;
 cYellow=14;
 cWhite=15;

Type
 TBytes=Array[0..65535] of Byte;
 PBytes=^TBytes;

Var
 Hab,Hmq,Frame,Client,MenuH,Dummy:LongInt;
 NameZ,NameZ2:Array[0..1023] of Byte;
 TxtBuf:Array[0..300] of Byte;
 MsgBuf:Array[0..4095] of Byte;
 MsgLen:LongInt;
 Bmi:Array[0..16+256*4-1] of Byte;
 Qmsg:Array[0..7] of LongInt;
 MouseX,MouseY:LongInt;     { Derniere position de la souris (Y vers le bas) }

Procedure PutZ(A:LongInt;Const S:String);
Var
 K:LongInt;
 P:PBytes;
Begin
 P:=Pointer(A);
 For K:=1 to Length(S)do P^[K-1]:=Ord(S[K]);
 P^[Length(S)]:=0;
End;

Function Z(Const S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ),S);
 Z:=LongInt(@NameZ);
End;

Function Z2(Const S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ2),S);
 Z2:=LongInt(@NameZ2);
End;

Function Lo16(V:LongInt):LongInt;
Begin
 Lo16:=V and $FFFF;
End;

Function Hi16(V:LongInt):LongInt;
Begin
 Hi16:=(V shr 16)and $FFFF;
End;

Function SLo(V:LongInt):LongInt;
Begin
 SLo:=V and $FFFF;
 If(V and $8000)<>0 Then SLo:=(V and $FFFF)-65536;
End;

Function SHi(V:LongInt):LongInt;
Begin
 SHi:=SLo(V shr 16);
End;

Procedure S16(P:PBytes;O,V:LongInt);
Begin
 P^[O]:=V and 255;
 P^[O+1]:=(V shr 8)and 255;
End;

Procedure S32(P:PBytes;O,V:LongInt);
Begin
 P^[O]:=V and 255;
 P^[O+1]:=(V shr 8)and 255;
 P^[O+2]:=(V shr 16)and 255;
 P^[O+3]:=(V shr 24)and 255;
End;

 { Texte d'une fenetre (champ de saisie...) }
Function WinText(H:LongInt):String;
Var
 S:String;
 K:LongInt;
Begin
 S:='';
 TxtBuf[0]:=0;
 If H<>0 Then Dummy:=WinQueryWindowText(H,256,LongInt(@TxtBuf));
 K:=0;
 While(TxtBuf[K]<>0)and(K<255)do Begin
  S:=S+Chr(TxtBuf[K]);
  Inc(K);
 End;
 WinText:=S;
End;

Procedure SetText(H:LongInt;Const S:String);
Begin
 If H<>0 Then Dummy:=WinSetWindowText(H,Z(S));
End;

 { Variable d'environnement }
Function GetEnvS(Const N:String):String;
Var
 P:LongInt;
 S:String;
 Q:PBytes;
Begin
 S:='';
 P:=0;
 If DosScanEnv(Z(N),LongInt(@P))=0 Then
  If P<>0 Then Begin
   Q:=Pointer(P);
   While(Q^[Length(S)]<>0)and(Length(S)<200)do S:=S+Chr(Q^[Length(S)]);
  End;
 GetEnvS:=S;
End;

{ --- Boites de message (texte de plus de 255 caracteres) ------------- }

Procedure MClr;
Begin
 MsgLen:=0;
End;

Procedure MAddS(Const S:String);
Var
 K:LongInt;
Begin
 For K:=1 to Length(S)do If MsgLen<4000 Then Begin
  MsgBuf[MsgLen]:=Ord(S[K]);
  Inc(MsgLen);
 End;
End;

Function MShow(Const Cap:String;Fl:LongInt):LongInt;
Begin
 MsgBuf[MsgLen]:=0;
 MShow:=WinMessageBox(HWND_DESKTOP,Frame,LongInt(@MsgBuf),Z2(Cap),0,Fl or MB_MOVEABLE);
End;

Procedure GInfo(Const S:String);
Begin
 MClr;
 MAddS(S);
 MShow(Fr('Test de charge'),MB_OK or MB_INFORMATION);
End;

Procedure GError(Const S:String);
Begin
 MClr;
 MAddS(S);
 MShow(Fr('Test de charge'),MB_OK or MB_ERROR);
End;

Function GAsk(Const S:String):Boolean;
Begin
 MClr;
 MAddS(S);
 GAsk:=MShow(Fr('Test de charge'),MB_YESNO or MB_QUERY)=MBID_YES;
End;

{ --- Image en memoire : palette et police ----------------------------- }

Procedure SetPal(I,C:LongInt);
Begin
 Bmi[16+I*4]:=C and 255;
 Bmi[17+I*4]:=(C shr 8)and 255;
 Bmi[18+I*4]:=(C shr 16)and 255;
End;

Function InitImage:Boolean;
Var
 K:LongInt;
 Inf:Array[0..15] of Byte;
 P:PBytes;
Begin
 InitImage:=False;
 FbW:=CW;
 FbH:=CH;
 GetMem(Fb,FbW*FbH);
 If Fb=NIL Then Exit;
 FillChar(Fb^,FbW*FbH,cGray);
 FbNoClip;
 FillChar(Bmi,SizeOf(Bmi),0);
 S32(@Bmi,0,16);
 S32(@Bmi,4,FbW);
 S32(@Bmi,8,FbH);
 S16(@Bmi,12,1);
 S16(@Bmi,14,8);
 SetPal(cBlack,$000000);
 SetPal(cNavy,$000080);
 SetPal(cGreen,$008000);
 SetPal(cTeal,$008080);
 SetPal(cMaroon,$800000);
 SetPal(cPurple,$800080);
 SetPal(cOlive,$808000);
 SetPal(cGray,$CCCCCC);
 SetPal(cDark,$808080);
 SetPal(cBlue,$0000FF);
 SetPal(cLime,$00C000);
 SetPal(cCyan,$00FFFF);
 SetPal(cRed,$FF0000);
 SetPal(cMagenta,$FF00FF);
 SetPal(cYellow,$FFFF00);
 SetPal(cWhite,$FFFFFF);
  { Police 8 x 16 du VGA (VIOCALLS) }
 FontH:=0;
 For K:=0 to 15 do Inf[K]:=0;
 S16(@Inf,0,14);
 S16(@Inf,2,1);
 If VioGetFont(LongInt(@Inf),0)=0 Then Begin
  P:=Pointer(Inf[8]or(Inf[9]shl 8)or(Inf[10]shl 16)or(Inf[11]shl 24));
  K:=Inf[6]or(Inf[7]shl 8);
  If(P<>NIL)and(K>=8)and(K<=16)Then Begin
   Move(P^[0],FontBuf,256*K);
   FontH:=K;
  End;
 End;
 InitImage:=True;
End;

 { Recopie d'une partie de l'image (zone mise a jour par PM) }
Procedure PaintClient(H:LongInt);
Var
 Hps:LongInt;
 P:Array[0..7] of LongInt;
 Rc:Array[0..3] of LongInt;
Begin
 Rc[0]:=0;
 Rc[1]:=0;
 Rc[2]:=FbW;
 Rc[3]:=FbH;
 Hps:=WinBeginPaint(H,0,LongInt(@Rc));
 If Rc[0]<0 Then Rc[0]:=0;
 If Rc[1]<0 Then Rc[1]:=0;
 If Rc[2]>FbW Then Rc[2]:=FbW;
 If Rc[3]>FbH Then Rc[3]:=FbH;
 If(Rc[2]<=Rc[0])or(Rc[3]<=Rc[1])Then Begin
  Rc[0]:=0;
  Rc[1]:=0;
  Rc[2]:=FbW;
  Rc[3]:=FbH;
 End;
  { Seule la zone a mettre a jour est recopiee }
 P[0]:=Rc[0];
 P[1]:=Rc[1];
 P[2]:=Rc[2];
 P[3]:=Rc[3];
 P[4]:=Rc[0];
 P[5]:=Rc[1];
 P[6]:=Rc[2];
 P[7]:=Rc[3];
 Dummy:=GpiDrawBits(Hps,LongInt(@Fb^),LongInt(@Bmi),4,LongInt(@P),$CC,0);
 Dummy:=WinEndPaint(Hps);
End;

 { Demande de mise a jour d'un rectangle (coordonnees Y vers le bas) }
Procedure Inval(X1,Y1,X2,Y2:LongInt);
Var
 Rc:Array[0..3] of LongInt;
Begin
 If Client=0 Then Exit;
 Rc[0]:=X1;
 Rc[1]:=CH-1-Y2;
 Rc[2]:=X2+1;
 Rc[3]:=CH-Y1;
 Dummy:=WinInvalidateRect(Client,LongInt(@Rc),0);
End;

{ --- Elements dessines (style OS/2 Warp 3) ---------------------------- }

 { Relief : Up = en saillie (bouton), sinon en creux (champ) }
Procedure FbBevel(X1,Y1,X2,Y2:LongInt;Up:Boolean);
Var
 L,D:Byte;
Begin
 If Up Then Begin
  L:=cWhite;
  D:=cDark;
 End
  Else
 Begin
  L:=cDark;
  D:=cWhite;
 End;
 FbHLine(X1,X2,Y1,L);
 FbVLine(X1,Y1,Y2,L);
 FbHLine(X1,X2,Y2,D);
 FbVLine(X2,Y1,Y2,D);
End;

 { Champ blanc en creux }
Procedure FbField(X1,Y1,X2,Y2:LongInt);
Begin
 FbBar(X1,Y1,X2,Y2,cWhite);
 FbBevel(X1,Y1,X2,Y2,False);
 FbHLine(X1+1,X2-1,Y1+1,cBlack);
 FbVLine(X1+1,Y1+1,Y2-1,cBlack);
End;

 { Fleche (Dir : 0 haut, 1 bas, 2 gauche, 3 droite) centree en CX, CY }
Procedure FbArrow(CX,CY,Dir:LongInt;C:Byte);
Var
 I:LongInt;
Begin
 For I:=0 to 3 do Case Dir of
  0:FbHLine(CX-I,CX+I,CY-2+I,C);
  1:FbHLine(CX-I,CX+I,CY+2-I,C);
  2:FbVLine(CX-2+I,CY-I,CY+I,C);
  3:FbVLine(CX+2-I,CY-I,CY+I,C);
 End;
End;

Procedure FbButton(X1,Y1,X2,Y2:LongInt);
Begin
 FbBar(X1,Y1,X2,Y2,cGray);
 FbBevel(X1,Y1,X2,Y2,True);
End;

 { Barre de defilement verticale dessinee (16 points de large) }
Procedure FbVScroll(X1,Y1,X2,Y2,Pos,Page,Total:LongInt);
Var
 TH,TY,Room:LongInt;
Begin
 FbBar(X1,Y1,X2,Y2,cGray);
 FbVLine(X1,Y1,Y2,cDark);
 FbButton(X1+1,Y1,X2,Y1+15);
 FbArrow((X1+X2+1)div 2,Y1+7,0,cBlack);
 FbButton(X1+1,Y2-15,X2,Y2);
 FbArrow((X1+X2+1)div 2,Y2-8,1,cBlack);
 Room:=Y2-Y1-32;
 If(Total>Page)and(Room>8)Then Begin
  TH:=Room*Page div Total;
  If TH<10 Then TH:=10;
  TY:=Y1+16+(Room-TH)*Pos div MaxL(Total-Page,1);
  FbButton(X1+1,TY,X2,TY+TH-1);
 End;
End;

 { Barre horizontale (16 points de haut) }
Procedure FbHScroll(X1,Y1,X2,Y2,Pos,Page,Total:LongInt);
Var
 TW,TX,Room:LongInt;
Begin
 FbBar(X1,Y1,X2,Y2,cGray);
 FbHLine(X1,X2,Y1,cDark);
 FbButton(X1,Y1+1,X1+15,Y2);
 FbArrow(X1+7,(Y1+Y2+1)div 2,2,cBlack);
 FbButton(X2-15,Y1+1,X2,Y2);
 FbArrow(X2-8,(Y1+Y2+1)div 2,3,cBlack);
 Room:=X2-X1-32;
 If(Total>Page)and(Room>8)Then Begin
  TW:=Room*Page div Total;
  If TW<10 Then TW:=10;
  TX:=X1+16+(Room-TW)*Pos div MaxL(Total-Page,1);
  FbButton(TX,Y1+1,TX+TW-1,Y2);
 End;
End;

 { Clic dans une barre verticale : -1 ligne vers le haut, 1 vers le bas,
   -2 page vers le haut, 2 page vers le bas, 0 rien }
Function ScrollHit(Y1,Y2,Y,Pos,Page,Total:LongInt):LongInt;
Var
 TH,TY,Room:LongInt;
Begin
 ScrollHit:=0;
 If Y<=Y1+15 Then ScrollHit:=-1 Else
 If Y>=Y2-15 Then ScrollHit:=1
  Else
 Begin
  Room:=Y2-Y1-32;
  If(Total<=Page)or(Room<=8)Then Exit;
  TH:=Room*Page div Total;
  If TH<10 Then TH:=10;
  TY:=Y1+16+(Room-TH)*Pos div MaxL(Total-Page,1);
  If Y<TY Then ScrollHit:=-2 Else
  If Y>=TY+TH Then ScrollHit:=2;
 End;
End;

 { Coupe un texte en lignes de W caracteres au plus (aux espaces) }
Function WrapCut(Var S:String;W:Integer):String;
Var
 I:Integer;
Begin
 If Length(S)<=W Then Begin
  WrapCut:=S;
  S:='';
  Exit;
 End;
 I:=W+1;
 While(I>1)and(S[I]<>' ')do Dec(I);
 If I<=1 Then Begin
  WrapCut:=Copy(S,1,W);
  Delete(S,1,W);
  Exit;
 End;
 WrapCut:=Copy(S,1,I-1);
 Delete(S,1,I);
End;


{ --- Menus : gabarit de PM construit en memoire (sous-menus imbriques) -- }

Const
  { Commandes }
 cmNew=100;
 cmTplUrl=101;
 cmTplWeb=102;
 cmTplApi=103;
 cmOpen=104;
 cmSave=105;
 cmSaveAs=106;
 cmImport=107;
 cmExport=108;
 cmLoadJtl=109;
 cmHtml=110;
 cmQuit=111;
 cmViewLog=112;
 cmViewPlan=113;
 cmAddBase=200;    { + numero du modele (1..MaxTpl) }
 cmDelete=300;
 cmDup=301;
 cmUp=302;
 cmDown=303;
 cmToggle=304;
 cmExpand=305;
 cmCollapse=306;
 cmCut=307;
 cmCopy=308;
 cmPaste=309;
 cmRun=400;
 cmRunNoPause=401;
 cmValidate=402;
 cmStop=403;
 cmClear=404;
 cmCheck=405;
 cmOptBody=500;
 cmOptNoTimers=501;
 cmOptSerial=502;
 cmHelp=600;
 cmFuncs=601;
 cmKeys=602;
 cmCmdLine=603;
 cmAbout=604;
 cmSubBase=700;    { Identificateurs des sous-menus }
  { Boutons des recepteurs }
 cmLstClear=800;
 cmLstCsv=801;
 cmLstView=802;
 cmLstHtml=803;

Var
 MnTpl:Array[0..16383] of Byte;
 MnLen,MnLvl,MnSub:LongInt;
 MnCnt,MnHdr:Array[0..7] of LongInt;

Procedure MStart;
Begin
 MnLen:=6;
 MnLvl:=0;
 MnCnt[0]:=0;
 MnHdr[0]:=0;
End;

Procedure MAdd(Id:LongInt;Const S:String);
Begin
 If MnLen>16000 Then Exit;
 If Id=0 Then S16(@MnTpl,MnLen,MIS_SEPARATOR)
         Else S16(@MnTpl,MnLen,MIS_TEXT);
 S16(@MnTpl,MnLen+2,0);
 S16(@MnTpl,MnLen+4,Id);
 MnLen:=MnLen+6;
 If Id<>0 Then Begin
  PutZ(LongInt(@MnTpl)+MnLen,S);
  MnLen:=MnLen+Length(S)+1;
 End;
 Inc(MnCnt[MnLvl]);
End;

Procedure MSubBegin(Const S:String);
Begin
 Inc(MnSub);
 S16(@MnTpl,MnLen,MIS_TEXT or MIS_SUBMENU);
 S16(@MnTpl,MnLen+2,0);
 S16(@MnTpl,MnLen+4,cmSubBase+MnSub);
 MnLen:=MnLen+6;
 PutZ(LongInt(@MnTpl)+MnLen,S);
 MnLen:=MnLen+Length(S)+1;
 Inc(MnCnt[MnLvl]);
 Inc(MnLvl);
 MnHdr[MnLvl]:=MnLen;
 MnCnt[MnLvl]:=0;
 MnLen:=MnLen+6;
End;

Procedure MSubEnd;
Begin
 S16(@MnTpl,MnHdr[MnLvl],MnLen-MnHdr[MnLvl]);
 S16(@MnTpl,MnHdr[MnLvl]+2,0);
 S16(@MnTpl,MnHdr[MnLvl]+4,MnCnt[MnLvl]);
 Dec(MnLvl);
End;

Procedure MFinish;
Begin
 S16(@MnTpl,0,MnLen);
 S16(@MnTpl,2,0);
 S16(@MnTpl,4,MnCnt[0]);
End;

Procedure MenuCheck(M,Id:LongInt;On:Boolean);
Begin
 If M=0 Then Exit;
 If On Then Dummy:=WinSendMsg(M,MM_SETITEMATTR,Id or $10000,MIA_CHECKED or(MIA_CHECKED shl 16))
       Else Dummy:=WinSendMsg(M,MM_SETITEMATTR,Id or $10000,MIA_CHECKED);
End;

Procedure MenuEnable(M,Id:LongInt;On:Boolean);
Begin
 If M=0 Then Exit;
 If On Then Dummy:=WinSendMsg(M,MM_SETITEMATTR,Id or $10000,MIA_DISABLED)
       Else Dummy:=WinSendMsg(M,MM_SETITEMATTR,Id or $10000,MIA_DISABLED or(MIA_DISABLED shl 16));
End;

{ --- Boites de dialogue modales (fenetres de PM grises) ---------------- }

Const
 dkFile=1;
 dkView=2;
 dkInput=3;
 IdDlgOk=1;
 IdDlgCancel=2;
 IdDlgList=10;
 IdDlgEdit=11;
 MaxDlgLbl=8;

Var
 DgFrame,DgClient,DgKind,DgW,DgH:LongInt;
 DgDone,DgOk,DgReg:Boolean;
 DgLblN:LongInt;
 DgLblX,DgLblY:Array[0..MaxDlgLbl-1] of LongInt;
 DgLblS:Array[0..MaxDlgLbl-1] of String[80];
 DgList,DgEdit:LongInt;
 DgRes:String;

Procedure GrayBack(H:LongInt);
Var
 C:LongInt;
Begin
 C:=CLR_PALEGRAY;
 Dummy:=WinSetPresParam(H,4,4,LongInt(@C));
End;

Function FdChoose(S:String):Boolean;Forward;
Procedure FdSelect;Forward;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 P,Fl,Vk,K:LongInt;
 Rc,Tr:Array[0..3] of LongInt;
Begin
 DlgProc:=0;
 Case Msg of
  WM_PAINT:Begin
   P:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dummy:=WinFillRect(P,LongInt(@Rc),CLR_PALEGRAY);
   For K:=0 to DgLblN-1 do If DgLblS[K]<>''Then Begin
    PutZ(LongInt(@TxtBuf),DgLblS[K]);
    Tr[0]:=DgLblX[K];
    Tr[1]:=DgH-DgLblY[K]-16;
    Tr[2]:=DgLblX[K]+Length(DgLblS[K])*8;
    Tr[3]:=DgH-DgLblY[K];
    Dummy:=WinDrawText(P,Length(DgLblS[K]),LongInt(@TxtBuf),LongInt(@Tr),CLR_BLACK,CLR_PALEGRAY,0);
   End;
   Dummy:=WinEndPaint(P);
  End;
  WM_COMMAND:Begin
   K:=Lo16(Mp1);
   If K=IdDlgOk Then Begin
    Case DgKind of
     dkFile:If FdChoose(WinText(DgEdit))Then Begin
      DgOk:=True;
      DgDone:=True;
     End;
     dkInput:Begin
      DgRes:=WinText(DgEdit);
      DgOk:=True;
      DgDone:=True;
     End;
     Else Begin
      DgOk:=True;
      DgDone:=True;
     End;
    End;
   End
    Else
   If K=IdDlgCancel Then DgDone:=True;
  End;
  WM_CONTROL:Begin
   If(Lo16(Mp1)=IdDlgList)and(DgKind=dkFile)Then Begin
    If Hi16(Mp1)=LN_SELECT Then FdSelect Else
    If Hi16(Mp1)=LN_ENTER Then Begin
     K:=WinSendMsg(DgList,LM_QUERYSELECTION,-1,0);
     If K>=0 Then Begin
      FdSelect;
      Dummy:=WinPostMsg(H,WM_COMMAND,IdDlgOk,0);
     End;
    End;
   End;
  End;
  WM_CHAR:Begin
   Fl:=Lo16(Mp1);
   Vk:=Hi16(Mp2);
   If((Fl and KC_KEYUP)=0)and((Fl and KC_VIRTUALKEY)<>0)and((Vk=VK_ENTER)or(Vk=VK_NEWLINE))Then
    Dummy:=WinPostMsg(H,WM_COMMAND,IdDlgOk,0)
    Else
   If((Fl and KC_KEYUP)=0)and((Fl and KC_VIRTUALKEY)<>0)and(Vk=VK_ESC)Then DgDone:=True
    Else
   DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:DgDone:=True;
  Else DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

 { Cree la boite (zone cliente W x H) ; les controles suivent }
Function DlgBegin(Const Title:String;Kind,W,H:LongInt):Boolean;
Var
 Fl:LongInt;
Begin
 DlgBegin:=False;
 If Not DgReg Then Begin
  Dummy:=WinRegisterClass(Hab,Z('PMeterDlg'),LongInt(@DlgProc),0,0);
  DgReg:=True;
 End;
 DgKind:=Kind;
 DgW:=W;
 DgH:=H;
 DgLblN:=0;
 DgList:=0;
 DgEdit:=0;
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_DLGBORDER;
 DgClient:=0;
 DgFrame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),Z('PMeterDlg'),Z2(Title),0,0,0,LongInt(@DgClient));
 DlgBegin:=DgFrame<>0;
End;

Procedure DlgLabel(X,Y:LongInt;Const S:String);
Begin
 If DgLblN>=MaxDlgLbl Then Exit;
 DgLblX[DgLblN]:=X;
 DgLblY[DgLblN]:=Y;
 DgLblS[DgLblN]:=S;
 Inc(DgLblN);
End;

 { Controle de la boite (Y vers le bas) }
Function DlgCtl(Cls:LongInt;Const Txt:String;Style,X,Y,W,H,Id:LongInt):LongInt;
Var
 R:LongInt;
Begin
 R:=WinCreateWindow(DgClient,Cls,Z(Txt),WS_VISIBLE or Style,X,DgH-Y-H,W,H,DgClient,HWND_TOP,Id,0,0);
 If(Cls=WC_BUTTON)and(R<>0)Then GrayBack(R);
 DlgCtl:=R;
End;

 { Affiche la boite au centre de l'ecran et attend sa fermeture }
Function DlgRun(Focus:LongInt):Boolean;
Var
 Rc:Array[0..3] of LongInt;
 Fw,Fh,Sw,Sh,X,Y:LongInt;
 Q:Array[0..7] of LongInt;
Begin
 Rc[0]:=0;
 Rc[1]:=0;
 Rc[2]:=DgW;
 Rc[3]:=DgH;
 Dummy:=WinCalcFrameRect(DgFrame,LongInt(@Rc),0);
 Fw:=Rc[2]-Rc[0];
 Fh:=Rc[3]-Rc[1];
 Sw:=WinQuerySysValue(HWND_DESKTOP,SV_CXSCREEN);
 Sh:=WinQuerySysValue(HWND_DESKTOP,SV_CYSCREEN);
 X:=(Sw-Fw)div 2;
 Y:=(Sh-Fh)div 2;
 If X<0 Then X:=0;
 If Y<0 Then Y:=0;
 Dummy:=WinSetWindowPos(DgFrame,HWND_TOP,X,Y,Fw,Fh,SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
 Dummy:=WinSetActiveWindow(HWND_DESKTOP,DgFrame);
 If Focus<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Focus);
 Dummy:=WinEnableWindow(Frame,0);
 DgDone:=False;
 DgOk:=False;
 While Not DgDone do Begin
  If WinGetMsg(Hab,LongInt(@Q),0,0,0)=0 Then Begin
   DgDone:=True;
   Dummy:=WinPostMsg(Client,WM_CLOSE,0,0);
  End
   Else
  Dummy:=WinDispatchMsg(Hab,LongInt(@Q));
 End;
 Dummy:=WinEnableWindow(Frame,1);
 Dummy:=WinDestroyWindow(DgFrame);
 DgFrame:=0;
 Dummy:=WinSetActiveWindow(HWND_DESKTOP,Frame);
 Dummy:=WinSetFocus(HWND_DESKTOP,Client);
 DlgRun:=DgOk;
End;

{ --- Visionneuse de texte (liste de lignes) ---------------------------- }

Const
 { Un article de liste de PMWIN garde 63 caracteres au plus, et PMWIN n'a que
   1024 articles pour toutes les listes et tous les menus du systeme }
 MaxView=500;
 ViewCols=63;

Var
 VwL:Array[1..MaxView] of PStr;
 VwN:LongInt;
 VwCarry:String;
 VwCut:Boolean;

Procedure ViewClear;
Var
 I:LongInt;
Begin
 For I:=1 to VwN do FreePStr(VwL[I]);
 VwN:=0;
 VwCarry:='';
 VwCut:=False;
End;

Procedure ViewLine(Const T:String);
Begin
 If VwN>=MaxView Then Begin
  VwCut:=True;
  Exit;
 End;
 Inc(VwN);
 VwL[VwN]:=NewPStr(T);
End;

 { Ajoute une ligne (coupee a la largeur de la liste) }
Procedure ViewAdd(S:String);
Var
 T:String;
 I:Integer;
Begin
 For I:=1 to Length(S)do If S[I]=#9 Then S[I]:=' ';
 Repeat
  T:=WrapCut(S,ViewCols);
  ViewLine(T);
 Until(S='')or VwCut;
End;

 { Paragraphe en plusieurs morceaux (une chaine fait 255 caracteres au
   plus) : ViewP ajoute un morceau, ViewEndP termine le paragraphe }
Procedure ViewP(Const S:String);
Var
 T:String;
Begin
 VwCarry:=VwCarry+S;
 While Length(VwCarry)>ViewCols do Begin
  T:=WrapCut(VwCarry,ViewCols);
  ViewLine(T);
 End;
End;

Procedure ViewEndP;
Begin
 If VwCarry<>''Then ViewLine(VwCarry);
 VwCarry:='';
End;

Function ViewFile(Const FileName:String):Boolean;
Var
 F:Text;
 S:String;
Begin
 ViewFile:=False;
 Assign(F,FileName);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Exit;
 While Not EOF(F)and(VwN<MaxView)do Begin
  ReadLn(F,S);
  ViewAdd(S);
 End;
 Close(F);
 ViewFile:=True;
End;

Procedure ViewShow(Const Title:String);
Const
 W=612;
 H=372;
Var
 I:LongInt;
Begin
 If Not DlgBegin(Title,dkView,W,H)Then Exit;
 DgList:=DlgCtl(WC_LISTBOX,'',WS_TABSTOP,8,8,W-16,H-52,IdDlgList);
 Dummy:=DlgCtl(WC_BUTTON,'Fermer',WS_TABSTOP or BS_PUSHBUTTON or BS_DEFAULT,W-104,H-36,96,26,IdDlgOk);
 ViewEndP;
 If VwN=0 Then ViewAdd(Fr('(vide)'));
 If VwCut Then Begin
  VwCut:=False;
  FreePStr(VwL[VwN]);
  Dec(VwN);
  ViewAdd(Fr('(... texte tronque~ : ')+IStr(MaxView)+Fr(' lignes au plus)'));
 End;
 For I:=1 to VwN do Dummy:=WinSendMsg(DgList,LM_INSERTITEM,-1,Z(PS(VwL[I])));
 DlgRun(DgList);
 ViewClear;
End;

{ --- Boite Ouvrir / Enregistrer (WinFileDlg n'existe pas dans OS2-Zero) -- }

Const
 MaxFd=400;

Var
 FdDir,FdMask,FdRes:String;
 FdN:LongInt;
 FdItem:Array[0..MaxFd-1] of String[64];
 FindBuf:Array[0..4095] of Byte;

Function FdMatch1(N,M:String):Boolean;
Var
 I,J,SI,SJ:LongInt;
Begin
 N:=UpStr(N);
 M:=UpStr(M);
 I:=1;
 J:=1;
 SI:=0;
 SJ:=0;
 While I<=Length(N)do Begin
  If(J<=Length(M))and((M[J]='?')or(M[J]=N[I]))Then Begin
   Inc(I);
   Inc(J);
  End
   Else
  If(J<=Length(M))and(M[J]='*')Then Begin
   SJ:=J;
   SI:=I;
   Inc(J);
  End
   Else
  If SJ>0 Then Begin
   J:=SJ+1;
   Inc(SI);
   I:=SI;
  End
   Else
  Begin
   FdMatch1:=False;
   Exit;
  End;
 End;
 While(J<=Length(M))and(M[J]='*')do Inc(J);
 FdMatch1:=J>Length(M);
End;

 { Masques separes par ; }
Function FdMatch(Const N,M:String):Boolean;
Var
 I:Integer;
Begin
 FdMatch:=True;
 For I:=1 to FieldCount(M,';')do If FdMatch1(N,Trim(FieldOf(M,';',I)))Then Exit;
 FdMatch:=False;
End;

Procedure FdAdd(Const S:String);
Begin
 If FdN>=MaxFd Then Exit;
 FdItem[FdN]:=S;
 Inc(FdN);
 Dummy:=WinSendMsg(DgList,LM_INSERTITEM,-1,Z(S));
End;

 { Unites, dossiers puis fichiers du masque (DosFindFirst, niveau 1) }
Procedure FdFill;
Var
 H,N,Rc,Off,A,K,Pass:LongInt;
 S:String;
Begin
 Dummy:=WinSendMsg(DgList,LM_DELETEALL,0,0);
 FdN:=0;
 If Length(FdDir)>3 Then FdAdd('[..]');
 For Pass:=1 to 2 do Begin
  H:=-1;
  N:=1;
  Rc:=DosFindFirst(Z(FdDir+'*.*'),LongInt(@H),$37,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1);
  While(Rc=0)and(N>0)do Begin
   Off:=0;
   While N>0 do Begin
    A:=FindBuf[Off+24];
    S:='';
    For K:=0 to FindBuf[Off+28]-1 do S:=S+Chr(FindBuf[Off+29+K]);
    If(S<>'.')and(S<>'..')Then Begin
     If Pass=1 Then Begin
      If(A and $10)<>0 Then FdAdd('['+S+']');
     End
      Else
     If((A and $10)=0)and FdMatch(S,FdMask)Then FdAdd(S);
    End;
    Dec(N);
    K:=FindBuf[Off]or(FindBuf[Off+1]shl 8);
    If K=0 Then N:=0 Else Off:=Off+K;
   End;
   N:=1;
   Rc:=DosFindNext(H,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N));
  End;
  If H<>-1 Then Dummy:=DosFindClose(H);
 End;
 FdAdd('[-C-]');
 FdAdd('[-D-]');
 If DgLblN>1 Then DgLblS[1]:=Fr('Dossier : ')+FdDir+FdMask;
 Dummy:=WinInvalidateRect(DgClient,0,0);
End;

Procedure FdEnter(Const D:String);
Var
 K:LongInt;
Begin
 If(Length(D)=3)and(D[1]='-')and(D[3]='-')Then FdDir:=D[2]+':\' Else
 If D='..'Then Begin
  K:=Length(FdDir)-1;
  While(K>0)and(FdDir[K]<>'\')do Dec(K);
  If K>0 Then FdDir:=Copy(FdDir,1,K);
 End
  Else
 FdDir:=FdDir+D+'\';
 FdFill;
End;

 { Choix du nom S (champ ou liste) : vrai si la boite est terminee }
Function FdChoose(S:String):Boolean;
Var
 H,N,A:LongInt;
Begin
 FdChoose:=False;
 S:=Trim(S);
 If S=''Then Exit;
 If(S[1]='[')and(S[Length(S)]=']')Then Begin
  FdEnter(Copy(S,2,Length(S)-2));
  SetText(DgEdit,'');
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
  FdDir:=UpStr(S);
  FdFill;
  Exit;
 End;
  { Dossier existant : on y entre }
 H:=-1;
 N:=1;
 If DosFindFirst(Z(S),LongInt(@H),$37,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1)=0 Then Begin
  A:=FindBuf[24];
  Dummy:=DosFindClose(H);
  If(A and $10)<>0 Then Begin
   FdDir:=S+'\';
   FdFill;
   Exit;
  End;
 End;
 FdRes:=S;
 FdChoose:=True;
End;

 { Un clic sur un fichier le place dans le champ du nom }
Procedure FdSelect;
Var
 I:LongInt;
Begin
 I:=WinSendMsg(DgList,LM_QUERYSELECTION,-1,0);
 If(I<0)or(I>=FdN)Then Exit;
 SetText(DgEdit,FdItem[I]);
End;

Function FileExistsP(Const S:String):Boolean;
Var
 H,N:LongInt;
Begin
 H:=-1;
 N:=1;
 FileExistsP:=False;
 If DosFindFirst(Z(S),LongInt(@H),$27,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1)=0 Then Begin
  Dummy:=DosFindClose(H);
  FileExistsP:=True;
 End;
End;

 { Boite Ouvrir (Save faux) ou Enregistrer sous ; Mask : *.PMT;*.JMX ;
   Path : nom propose, recoit le nom complet choisi }
Function FileDlg(Save:Boolean;Const Title,Mask:String;Var Path:String):Boolean;
Const
 W=440;
 H=316;
Var
 I:LongInt;
 S:String;
Begin
 FileDlg:=False;
 FdMask:=Mask;
 If FdMask=''Then FdMask:='*.*';
 I:=Length(Path);
 While(I>0)and(Path[I]<>'\')do Dec(I);
 FdDir:=UpStr(Copy(Path,1,I));
 If FdDir=''Then FdDir:='D:\';
 S:=Copy(Path,I+1,255);
 If Not DlgBegin(Title,dkFile,W,H)Then Exit;
 DlgLabel(10,8,Fr('Nom du fichier :'));
 DlgLabel(10,54,'');
 DgEdit:=DlgCtl(WC_ENTRYFIELD,S,WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,10,26,W-20,20,IdDlgEdit);
 Dummy:=WinSendMsg(DgEdit,EM_SETTEXTLIMIT,200,0);
 DgList:=DlgCtl(WC_LISTBOX,'',WS_TABSTOP,10,74,W-20,H-74-44,IdDlgList);
 If Save Then S:='Enregistrer'
         Else S:='Ouvrir';
 Dummy:=DlgCtl(WC_BUTTON,S,WS_TABSTOP or BS_PUSHBUTTON or BS_DEFAULT,W-212,H-36,100,26,IdDlgOk);
 Dummy:=DlgCtl(WC_BUTTON,'Annuler',WS_TABSTOP or BS_PUSHBUTTON,W-106,H-36,96,26,IdDlgCancel);
 FdFill;
 FdRes:='';
 If DlgRun(DgEdit)and(FdRes<>'')Then Begin
  Path:=FdRes;
  FileDlg:=True;
 End;
End;

 { Petite boite de saisie d'une valeur }
Function InputBox(Const Title,Prompt:String;Var S:String):Boolean;
Const
 W=420;
 H=96;
Begin
 InputBox:=False;
 If Not DlgBegin(Title,dkInput,W,H)Then Exit;
 DlgLabel(10,8,Prompt);
 DgEdit:=DlgCtl(WC_ENTRYFIELD,S,WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,10,28,W-20,20,IdDlgEdit);
 Dummy:=WinSendMsg(DgEdit,EM_SETTEXTLIMIT,250,0);
 Dummy:=DlgCtl(WC_BUTTON,'OK',WS_TABSTOP or BS_PUSHBUTTON or BS_DEFAULT,W-212,H-34,100,26,IdDlgOk);
 Dummy:=DlgCtl(WC_BUTTON,'Annuler',WS_TABSTOP or BS_PUSHBUTTON,W-106,H-34,96,26,IdDlgCancel);
 If DlgRun(DgEdit)Then Begin
  S:=DgRes;
  InputBox:=True;
 End;
End;


{ --- Etat de l'interface ----------------------------------------------- }

Const
 MaxVis=1000;
 PY0=30;              { Haut du premier champ du panneau }

Var
 GSel:PGNode;
 GVis:Array[1..MaxVis] of PGNode;
 GVisD:Array[1..MaxVis] of Byte;
 GVisN,GTreeTop:LongInt;
 GModified:Boolean;
 GFileName:String;
 GStatus:String;
 GClipNode:PGNode;
 GTempDir:String;
 GLogPath,GCapPath:String;
  { Execution du test dans un fil separe }
 Running:Boolean;
 RunState:LongInt;    { 0 : rien, 1 : en cours, 2 : termine (a conclure) }
 RunOk:Boolean;
 RunMode:LongInt;
 RunTid:LongInt;
 RunT0:LongInt;
 TickN:LongInt;
 OptKeepBody,OptNoTimers:Boolean;
  { Vue du recepteur }
 VX1,VY1,VX2,VY2:LongInt;
 TblTop,TblCol:LongInt;
 ChartKind:LongInt;
 ResSel,ResTop,ResTab,ResTxtTop:LongInt;

{ --- Arbre du plan ------------------------------------------------------ }

Procedure BuildVis;

 Procedure Walk(N:PGNode;D:Integer);
 Var
  C:PGNode;
 Begin
  If GVisN>=MaxVis Then Exit;
  Inc(GVisN);
  GVis[GVisN]:=N;
  GVisD[GVisN]:=D;
  If N^.Open Then Begin
   C:=N^.First;
   While C<>NIL do Begin
    Walk(C,D+1);
    C:=C^.Next;
   End;
  End;
 End;

Begin
 GVisN:=0;
 If GRoot<>NIL Then Walk(GRoot,0);
End;

Function TreeRows:LongInt;
Begin
 TreeRows:=(TY2-TY1-3)div RowH;
End;

Function VisIndex(N:PGNode):LongInt;
Var
 I:LongInt;
Begin
 VisIndex:=0;
 For I:=1 to GVisN do If GVis[I]=N Then Begin
  VisIndex:=I;
  Exit;
 End;
End;

Procedure EnsureSelVisible;
Var
 I,R:LongInt;
Begin
 BuildVis;
 I:=VisIndex(GSel);
 R:=TreeRows;
 If I>0 Then Begin
  If I<GTreeTop Then GTreeTop:=I;
  If I>GTreeTop+R-1 Then GTreeTop:=I-R+1;
 End;
 If GTreeTop>GVisN-R+1 Then GTreeTop:=GVisN-R+1;
 If GTreeTop<1 Then GTreeTop:=1;
End;

 { Petite icone de 11 x 11 points selon la famille de l'element }
Procedure DrawIcon(N:PGNode;X,Y:LongInt);
Var
 K:Byte;
 C:Byte;
Begin
 K:=N^.Kind;
 If N^.Off Then C:=cDark Else C:=cBlack;
 Case K of
  nkPlan:Begin
   FbBar(X,Y+1,X+10,Y+10,cYellow);
   FbRect(X,Y+1,X+10,Y+10,C);
   FbHLine(X+2,X+8,Y+4,C);
   FbHLine(X+2,X+8,Y+7,C);
  End;
  nkGroup:Begin
   FbBar(X+1,Y+1,X+4,Y+4,cTeal);
   FbBar(X+6,Y+1,X+9,Y+4,cTeal);
   FbBar(X,Y+6,X+5,Y+10,cTeal);
   FbBar(X+5,Y+6,X+10,Y+10,cCyan);
   FbRect(X,Y+6,X+10,Y+10,C);
  End;
  nkHttp,nkTcp,nkFile,nkExec,nkDns,nkPause:Begin
   If N^.Off Then FbBar(X,Y+1,X+10,Y+10,cGray)
             Else FbBar(X,Y+1,X+10,Y+10,cBlue);
   FbRect(X,Y+1,X+10,Y+10,C);
   FbHLine(X+2,X+7,Y+5,cWhite);
   FbHLine(X+2,X+7,Y+6,cWhite);
   FbVLine(X+7,Y+3,Y+8,cWhite);
   FbVLine(X+8,Y+4,Y+7,cWhite);
  End;
  nkTx,nkOnce,nkIf,nkLoop,nkWhile,nkSimple:Begin
   FbBar(X+3,Y+1,X+7,Y+10,cMagenta);
   FbBar(X,Y+4,X+10,Y+7,cMagenta);
   FbRect(X+3,Y+1,X+7,Y+10,C);
  End;
  nkHeaders,nkCookies,nkDefaults,nkVars,nkCsv:Begin
   FbBar(X,Y+1,X+10,Y+10,cWhite);
   FbRect(X,Y+1,X+10,Y+10,C);
   FbBar(X+2,Y+3,X+8,Y+4,cGreen);
   FbBar(X+2,Y+6,X+8,Y+7,cGreen);
  End;
  nkTimer,nkTput:Begin
   FbBar(X+1,Y+1,X+9,Y+10,cWhite);
   FbRect(X+1,Y+1,X+9,Y+10,C);
   FbVLine(X+5,Y+3,Y+6,cRed);
   FbHLine(X+5,X+7,Y+6,cRed);
  End;
  nkAssert:Begin
   FbBar(X,Y+1,X+10,Y+10,cWhite);
   FbRect(X,Y+1,X+10,Y+10,C);
   FbLine(X+2,Y+5,X+4,Y+8,cGreen,False);
   FbLine(X+4,Y+8,X+8,Y+3,cGreen,False);
  End;
  nkExtract:Begin
   FbHLine(X,X+10,Y+2,cTeal);
   FbHLine(X+1,X+9,Y+3,cTeal);
   FbHLine(X+2,X+8,Y+4,cTeal);
   FbHLine(X+3,X+7,Y+5,cTeal);
   FbBar(X+4,Y+6,X+6,Y+10,cTeal);
  End;
  nkListener:Begin
   FbBar(X,Y+1,X+10,Y+10,cWhite);
   FbRect(X,Y+1,X+10,Y+10,C);
   FbBar(X+2,Y+6,X+3,Y+9,cRed);
   FbBar(X+5,Y+3,X+6,Y+9,cBlue);
   FbBar(X+8,Y+5,X+9,Y+9,cGreen);
  End;
 End;
End;

Procedure DrawTree;
Var
 I,R,Y,X,D,BX:LongInt;
 N:PGNode;
 S:String;
 Fg:Byte;
Begin
 BuildVis;
 R:=TreeRows;
 If GTreeTop>GVisN-R+1 Then GTreeTop:=GVisN-R+1;
 If GTreeTop<1 Then GTreeTop:=1;
 FbField(TX1,TY1,TX2,TY2);
 FbClip(TX1+2,TY1+2,TX2-17,TY2-1);
 For I:=0 to R-1 do Begin
  If GTreeTop+I>GVisN Then Break;
  N:=GVis[GTreeTop+I];
  D:=GVisD[GTreeTop+I];
  Y:=TY1+2+I*RowH;
  X:=TX1+4+D*12;
   { Bouton de depliage }
  If N^.First<>NIL Then Begin
   BX:=X;
   FbBar(BX,Y+4,BX+8,Y+12,cWhite);
   FbRect(BX,Y+4,BX+8,Y+12,cDark);
   FbHLine(BX+2,BX+6,Y+8,cBlack);
   If Not N^.Open Then FbVLine(BX+4,Y+6,Y+10,cBlack);
  End
   Else
  If D>0 Then FbHLine(X+2,X+8,Y+8,cDark);
  DrawIcon(N,X+11,Y+2);
  S:=Fr(GLabel(N));
  If N^.Off Then Fg:=cDark Else Fg:=cBlack;
  If N=GSel Then Begin
   FbBar(X+25,Y,MinL(X+27+Length(S)*8,TX2-17),Y+RowH-1,cNavy);
   Fg:=cWhite;
  End;
  FbTextFit(X+26,Y,TX2-17-(X+26),S,Fg);
 End;
 FbNoClip;
 FbVScroll(TX2-16,TY1+1,TX2-1,TY2-1,GTreeTop-1,R,MaxL(GVisN,1));
End;

Procedure ShowTree;
Begin
 DrawTree;
 Inval(TX1,TY1,TX2,TY2);
End;

{ --- Barre d'etat -------------------------------------------------------- }

Function MinSec(Ms:LongInt):String;
Var
 S:LongInt;
 A,B:String;
Begin
 S:=Ms div 1000;
 A:=IStr(S div 60);
 B:=IStr(S mod 60);
 If Length(A)<2 Then A:='0'+A;
 If Length(B)<2 Then B:='0'+B;
 MinSec:=A+':'+B;
End;

Procedure DrawStatus;
Var
 S:String;
Begin
 FbBar(0,SY1,CW-1,CH-1,cGray);
 FbBevel(4,SY1+2,CW-5,CH-3,False);
 If Running Then Begin
  S:=Fr('Test en cours ')+MinSec(KTicks-RunT0)+Fr(' - unite~s actives : ')+IStr(ActiveVU)+'/'+IStr(VUCount)+
     Fr(' - e~ch. : ')+IStr(Total.Count)+' - erreurs : '+IStr(Total.Errors);
  If StopSignal>0 Then S:=S+Fr(' - arre^t demande~');
 End
  Else
 If GStatus<>''Then S:=GStatus
  Else
 Begin
  If GFileName<>''Then S:=GFileName
                  Else S:=Fr('(plan sans nom)');
  If GModified Then S:=S+Fr(' - modifie~');
  If HaveResults Then S:=S+' - '+IStr(Total.Count)+Fr(' e~chantillon(s), ')+IStr(Total.Errors)+' erreur(s)';
 End;
 FbTextFit(10,SY1+3,CW-20,S,cBlack);
End;

Procedure ShowStatus;
Begin
 DrawStatus;
 Inval(0,SY1,CW-1,CH-1);
End;

Procedure SetStatus(Const S:String);
Begin
 GStatus:=S;
 ShowStatus;
End;

Procedure SetModified;
Begin
 If Not GModified Then Begin
  GModified:=True;
  ShowStatus;
 End;
End;

{ --- Formulaire des proprietes (controles de PM) ------------------------ }

Const
 fkText=1;
 fkNum=2;
 fkCheck=3;
 fkCombo=4;
 fkMemo=5;
 fkFile=6;
 fkNote=7;
 fkButton=8;
 fkInf=9;
 MaxFld=20;
 MaxOpt=12;
 FldIdBase=1000;

Type
 TFld=Record
  Kind:Byte;
  Lbl:String[60];
  Key:String[16];
  Opts:String;
  NOpt:Integer;
  OptV:Array[1..MaxOpt] of String[16];
  OptL:Array[1..MaxOpt] of String[40];
  FY:LongInt;
  HMain,HEdit:LongInt;
 End;

Var
 Flds:Array[1..MaxFld] of TFld;
 FldN:Integer;
 FormNode:PGNode;
 FormLW,FormBottom:LongInt;
 FormHdr:String;
 Filling:Boolean;
 FormCtl:Array[1..64] of LongInt;  { Tous les controles crees }
 FormCtlN:LongInt;
 MemoL:Array[1..250] of String[255];
 MemoN:LongInt;

Procedure AddOpts(Const OptStr:String);
Var
 I:Integer;
 A,B,T:String;
Begin
 If FldN=0 Then Exit;
 With Flds[FldN] do
 For I:=1 to FieldCount(OptStr,'|')do If NOpt<MaxOpt Then Begin
  T:=FieldOf(OptStr,'|',I);
  Inc(NOpt);
  If SplitAt(T,'=',A,B)Then Begin
   OptV[NOpt]:=A;
   OptL[NOpt]:=Fr(B);
  End
   Else
  Begin
   OptV[NOpt]:=T;
   OptL[NOpt]:=T;
  End;
 End;
End;

Procedure AddField(Kind:Byte;Const Lbl,Key,Opts:String);
Begin
 If FldN>=MaxFld Then Exit;
 Inc(FldN);
 Flds[FldN].Kind:=Kind;
 Flds[FldN].Lbl:=Fr(Lbl);
 Flds[FldN].Key:=Key;
 Flds[FldN].NOpt:=0;
 Flds[FldN].HMain:=0;
 Flds[FldN].HEdit:=0;
 If Kind=fkCombo Then Begin
  Flds[FldN].Opts:='';
  AddOpts(Opts);
 End
  Else
 If Kind=fkNote Then Flds[FldN].Opts:=Fr(Opts)
                Else Flds[FldN].Opts:=Opts;
End;

Procedure CommonStepFields(Timeout:Boolean);
Begin
 If Timeout Then AddField(fkNum,'De~lai de re~ponse (ms)','TIMEOUT','');
 AddField(fkNum,'Pause apre`s (ms)','THINK','');
 AddField(fkText,'Condition d''exe~cution','IF','');
 AddField(fkCheck,'Une seule fois par unite~ (1re ite~ration)','ONCE','0');
End;

Function LstType(N:PGNode):Byte;
Begin
 LstType:=ParseListenerType(GGet(N,'TYPE'));
End;

 { Champs de l'element (repris de GBuildForm du PMETER d'origine) }
Procedure BuildForm(N:PGNode);
Var
 T:String;
Begin
 FldN:=0;
 FormNode:=N;
 If N=NIL Then Exit;
 FormHdr:=Fr(GKindName(N^.Kind));
 Case N^.Kind of
  nkPlan:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Commentaires','COMMENT','');
   AddField(fkCheck,'Exe~cuter les groupes l''un apre`s l''autre','SERIAL','0');
   AddField(fkNum,'APDEX : satisfaisant (ms)','APDEX_T','');
   AddField(fkNum,'APDEX : tole~re~ (ms)','APDEX_F','');
   AddField(fkNote,'','','Le plan contient les groupes d''unite~s, les e~le~ments de configuration '+
    'communs et les re~cepteurs. Clic droit sur l''arbre : ajouter, couper, copier, coller, '+
    'de~sactiver.');
  End;
  nkGroup:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkCombo,'Apre`s une erreur','ONERROR',
    'CONTINUE=Continuer|NEXTLOOP=Passer a` l''ite~ration suivante|STOPTHREAD=Arre^ter l''unite~|'+
    'STOPTEST=Arre^ter le test');
   AddField(fkNum,'Nombre d''unite~s','THREADS','');
   AddField(fkNum,'Monte~e en charge (s)','RAMPUP','');
   AddField(fkText,'Nombre d''ite~rations','LOOPS','');
   AddField(fkInf,'Infini','LOOPS','');
   AddField(fkNum,'Dure~e (s, 0 = aucune)','DURATION','');
   AddField(fkNum,'De~lai de de~marrage (s)','DELAY','');
   AddField(fkNote,'','','Chaque unite~ virtuelle exe~cute les e~chantillonneurs du groupe dans '+
    'l''ordre ; les unite~s de~marrent peu a` peu pendant la monte~e en charge.');
  End;
  nkHttp:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkCombo,'Me~thode','METHOD','GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS');
   AddField(fkText,'URL (ou chemin)','URL','');
   AddField(fkMemo,'Parame`tres (nom=valeur)','PARAM','3');
   AddField(fkText,'Corps de la reque^te','BODY','');
   AddField(fkFile,'Fichier du corps','BODYFILE','*.*');
   AddField(fkCheck,'Suivre les redirections','FOLLOW','1');
   AddField(fkCheck,'Connexion persistante (keep-alive)','KEEPALIVE','1');
   AddField(fkNum,'De~lai de connexion (ms)','CONNECTTIMEOUT','');
   CommonStepFields(True);
  End;
  nkTcp:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Ho^te:port','HOST','');
   AddField(fkText,'Donne~es a` envoyer','SEND','');
   AddField(fkText,'Texte attendu','EXPECT','');
   AddField(fkCheck,'Lire la re~ponse','READ','1');
   AddField(fkNum,'De~lai de connexion (ms)','CONNECTTIMEOUT','');
   CommonStepFields(True);
   AddField(fkNote,'','','Les se~quences \r, \n et \t sont accepte~es dans les donne~es.');
  End;
  nkFile:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkFile,'Chemin du fichier','PATH','*.*');
   AddField(fkCombo,'Ope~ration','MODE','OPEN=Ouvrir et fermer|READ=Lire le contenu|WRITE=E~crire (cre~er)');
   AddField(fkNum,'Taille a` e~crire (octets)','SIZE','');
   CommonStepFields(False);
  End;
  nkExec:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkFile,'Programme','PROGRAM','*.EXE;*.COM;*.CMD');
   AddField(fkText,'Parame`tres','PARAMS','');
   AddField(fkText,'Code de sortie (ANY=tous)','EXITCODE','');
   CommonStepFields(True);
  End;
  nkDns:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Nom d''ho^te','HOST','');
   CommonStepFields(True);
  End;
  nkPause:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkNum,'Dure~e (ms)','DURATION','');
   AddField(fkNote,'','','Suspend l''unite~ virtuelle pendant la dure~e indique~e (Flow Control Action).');
  End;
  nkTx:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkNote,'','','Produit un e~chantillon de plus qui mesure le temps total des e~chantillonneurs '+
    'enfants. La transaction e~choue si l''un d''eux e~choue.');
  End;
  nkOnce:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkNote,'','','Les e~le~ments enfants ne sont exe~cute~s qu''a` la premie`re ite~ration de chaque unite~.');
  End;
  nkIf:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Condition','CONDITION','');
   AddField(fkNote,'','','Exemples : ${var}==valeur | ${code}!=200 | ${n}>5 | true. Les enfants ne sont '+
    'exe~cute~s que si la condition est vraie.');
  End;
  nkLoop:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Nombre de boucles','COUNT','');
   AddField(fkInf,'Infini','COUNT','');
   AddField(fkNote,'','','Re~pe`te les e~le~ments enfants le nombre de fois indique~.');
  End;
  nkWhile:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkText,'Condition','CONDITION','');
   AddField(fkNote,'','','Re~pe`te les e~le~ments enfants tant que la condition est vraie.');
  End;
  nkSimple:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkNote,'','','Regroupe des e~le~ments sans modifier leur exe~cution.');
  End;
  nkHeaders:Begin
   AddField(fkMemo,'En-te^tes (Nom: valeur)','HEADER','12');
   AddField(fkNote,'','','Une ligne par en-te^te, par exemple Accept: application/json. Pre~fixez une '+
    'ligne par - pour la de~sactiver.');
  End;
  nkCookies:AddField(fkNote,'','',
   'Les te~moins (cookies) rec%us sont conserve~s par chaque unite~ virtuelle et renvoye~s '+
   'automatiquement. Supprimez ou de~sactivez cet e~le~ment pour ne pas les ge~rer.');
  nkDefaults:Begin
   AddField(fkText,'URL de base','BASEURL','');
   AddField(fkText,'Mandataire (ho^te:port)','PROXY','');
   AddField(fkCheck,'Connexions persistantes (keep-alive)','KEEPALIVE','1');
   AddField(fkNum,'De~lai de re~ponse (ms)','TIMEOUT','');
   AddField(fkNum,'De~lai de connexion (ms)','CONNECTTIMEOUT','');
   AddField(fkText,'Agent (User-Agent)','USERAGENT','');
   AddField(fkNote,'','','Les chemins relatifs des reque^tes HTTP sont comple~te~s par l''URL de base.');
  End;
  nkVars:Begin
   AddField(fkMemo,'Variables (nom=valeur)','VAR','12');
   AddField(fkNote,'','','Utilisez ${nom} dans les autres e~le~ments. Une ligne par variable.');
  End;
  nkCsv:Begin
   AddField(fkFile,'Fichier','FILE','*.CSV;*.TXT');
   AddField(fkText,'Variables (se~pare~es par ,)','VARS','');
   AddField(fkText,'De~limiteur (\t = tab.)','DELIMITER','');
   AddField(fkCheck,'Recommencer a` la fin du fichier','RECYCLE','1');
   AddField(fkCheck,'Arre^ter l''unite~ a` la fin du fichier','STOPTHREAD','0');
   AddField(fkNote,'','','Chaque ite~ration lit une ligne du fichier et de~finit les variables.');
  End;
  nkTimer:Begin
   AddField(fkCombo,'Type','TIMER','CONSTANT=Constante|UNIFORM=Ale~atoire uniforme|GAUSSIAN=Ale~atoire gaussienne');
   AddField(fkNum,'De~lai (ms)','TIMERDELAY','');
   AddField(fkNum,'E~cart ou plage (ms)','TIMERRANGE','');
   AddField(fkNote,'','','La pause est applique~e avant chaque e~chantillonneur de la porte~e.');
  End;
  nkTput:Begin
   AddField(fkText,'De~bit (e~ch. par minute)','THROUGHPUT','');
   AddField(fkNote,'','','Limite le de~bit de l''ensemble du groupe d''unite~s.');
  End;
  nkAssert:Begin
   AddField(fkCombo,'Type','TYPE',
    'CONTAINS=Corps contient|NOTCONTAINS=Corps ne contient pas|EQUALS=Corps e~gal a`|'+
    'NOTEQUALS=Corps diffe~rent de|CODE=Code de re~ponse|NOTCODE=Code diffe~rent de');
   AddOpts('HEADER=En-te^tes contiennent|NOTHEADER=En-te^tes sans|DURATION=Dure~e max. (ms)|'+
    'MINSIZE=Taille min.|MAXSIZE=Taille max.');
   AddField(fkText,'Valeur','VALUE','');
   AddField(fkNote,'','','Codes : liste se~pare~e par des virgules, 2xx accepte~. Les tailles sont en octets.');
  End;
  nkExtract:Begin
   T:=GGet(N,'TYPE');
   AddField(fkCombo,'Type','TYPE','BOUNDARY=Bornes gauche et droite|REGEX=Expression re~gulie`re|'+
             'JSON=Chemin JSON|HEADER=En-te^te de re~ponse');
   AddField(fkText,'Nom de la variable','VAR','');
   If T='JSON'Then AddField(fkText,'Chemin (ex. $.data.token)','PATH','') Else
   If T='HEADER'Then AddField(fkText,'Nom de l''en-te^te','HEADER','') Else
   If T='REGEX'Then Begin
    AddField(fkText,'Expression (avec groupe)','REGEX','');
    AddField(fkNum,'Occurrence (1 = premie`re)','MATCH','');
   End
    Else
   Begin
    AddField(fkText,'Borne gauche','LEFT','');
    AddField(fkText,'Borne droite','RIGHT','');
    AddField(fkNum,'Occurrence (1 = premie`re)','MATCH','');
   End;
   AddField(fkText,'Valeur par de~faut','DEFAULT','');
   AddField(fkNote,'','','La valeur extraite est disponible dans ${nom} pour les e~le~ments suivants.');
  End;
  nkListener:Begin
   AddField(fkText,'Nom','NAME','');
   AddField(fkCombo,'Type','TYPE','SUMMARY=Rapport de synthe`se|AGGREGATE=Rapport agre~ge~|'+
    'TREE=Arbre de re~sultats|GRAPH=Graphique de re~sultats|WRITER=E~criture des re~sultats (JTL)|'+
    'HTML=Tableau de bord HTML');
   Case LstType(N)of
    lkSummary,lkAggregate:Begin
     AddField(fkButton,'Effacer','',IStr(cmClear));
     AddField(fkButton,'Enregistrer (CSV)...','',IStr(cmLstCsv));
    End;
    lkTree:Begin
     AddField(fkButton,'Effacer','',IStr(cmClear));
     AddField(fkCheck,'Conserver le corps des re~ponses','',IStr(cmOptBody));
    End;
    lkGraph:AddField(fkCombo,'Graphique','*CHART','1=Temps de re~ponse|2=De~bit (e~ch./s)|'+
     '3=Unite~s actives|4=Centiles|5=Distribution|6=Octets rec%us');
    lkWriter:Begin
     AddField(fkFile,'Fichier JTL','FILE','*.JTL;*.CSV');
     AddField(fkButton,'Afficher le fichier','',IStr(cmLstView));
     AddField(fkNote,'','','Les re~sultats sont e~crits au format CSV de JMeter pendant le test.');
    End;
    lkHtml:Begin
     AddField(fkFile,'Fichier HTML','FILE','*.HTM;*.HTML');
     AddField(fkButton,'Ge~ne~rer le rapport','',IStr(cmLstHtml));
     AddField(fkNote,'','','Le tableau de bord est aussi produit automatiquement a` la fin de chaque test.');
    End;
   End;
  End;
 End;
End;

Function FIsInf(Const V:String):Boolean;
Var
 A:String;
Begin
 A:=UpStr(Trim(V));
 FIsInf:=(A='INFINITE')or(A='FOREVER')or(A='-1');
End;

 { Valeur affichee d'un champ }
Function FChecked(I:Integer):Boolean;
Var
 V:String;
Begin
 If Flds[I].Key=''Then Begin
  FChecked:=OptKeepBody;
  Exit;
 End;
 V:=GGet(FormNode,Flds[I].Key);
 If Flds[I].Kind=fkInf Then FChecked:=FIsInf(V) Else
 If V=''Then FChecked:=Flds[I].Opts='1'
        Else FChecked:=StrToBool(V,Flds[I].Opts='1');
End;


{ --- Controles du panneau ------------------------------------------------ }

Function Ctl(Cls:LongInt;Const Txt:String;Style,X,Y,W,H,Id:LongInt):LongInt;
Var
 R:LongInt;
Begin
 R:=WinCreateWindow(Client,Cls,Z(Txt),WS_VISIBLE or Style,X,CH-Y-H,W,H,Client,HWND_TOP,Id,0,0);
 If(R<>0)and(FormCtlN<64)Then Begin
  Inc(FormCtlN);
  FormCtl[FormCtlN]:=R;
 End;
 If(Cls=WC_BUTTON)and(R<>0)Then GrayBack(R);
 Ctl:=R;
End;

Procedure DestroyForm;
Var
 I:LongInt;
Begin
 For I:=1 to FormCtlN do Dummy:=WinDestroyWindow(FormCtl[I]);
 FormCtlN:=0;
 For I:=1 to FldN do Begin
  Flds[I].HMain:=0;
  Flds[I].HEdit:=0;
 End;
End;

 { Lignes d'un champ multiligne (cle repetee) lues dans le noeud }
Procedure MemoLoad(I:Integer);
Var
 P:PItem;
Begin
 MemoN:=0;
 If FormNode=NIL Then Exit;
 P:=FormNode^.Props;
 While(P<>NIL)and(MemoN<250)do Begin
  If PS(P^.A)=Flds[I].Key Then Begin
   Inc(MemoN);
   If P^.Off Then MemoL[MemoN]:='-'+PS(P^.B)
             Else MemoL[MemoN]:=PS(P^.B);
  End;
  P:=P^.Next;
 End;
End;

Procedure MemoStore(I:Integer);
Var
 J:Integer;
 S:String;
Begin
 GDelKey(FormNode,Flds[I].Key);
 For J:=1 to MemoN do Begin
  S:=MemoL[J];
  If Trim(S)<>''Then Begin
   If S[1]='-'Then GAddProp(FormNode,Flds[I].Key,Copy(S,2,255),True)
              Else GAddProp(FormNode,Flds[I].Key,S,False);
  End;
 End;
End;

Procedure MemoFill(I:Integer);
Var
 J:Integer;
Begin
 MemoLoad(I);
 Dummy:=WinSendMsg(Flds[I].HMain,LM_DELETEALL,0,0);
 For J:=1 to MemoN do Dummy:=WinSendMsg(Flds[I].HMain,LM_INSERTITEM,-1,Z(MemoL[J]));
End;

 { Valeurs du noeud -> controles }
Procedure FillField(I:Integer);
Var
 V:String;
 K,J:Integer;
Begin
 Filling:=True;
 With Flds[I] do Case Kind of
  fkText,fkNum,fkFile:SetText(HMain,GGet(FormNode,Key));
  fkCheck,fkInf:If FChecked(I)Then Dummy:=WinSendMsg(HMain,BM_SETCHECK,1,0)
                              Else Dummy:=WinSendMsg(HMain,BM_SETCHECK,0,0);
  fkCombo:Begin
   Dummy:=WinSendMsg(HMain,LM_DELETEALL,0,0);
   If Key='*CHART'Then V:=IStr(ChartKind)
                  Else V:=GGet(FormNode,Key);
   K:=0;
   For J:=1 to NOpt do If UpStr(OptV[J])=UpStr(V)Then K:=J;
   If(K=0)and(V<>'')and(NOpt<MaxOpt)Then Begin
    Inc(NOpt);
    OptV[NOpt]:=V;
    OptL[NOpt]:=V;
    K:=NOpt;
   End;
   For J:=1 to NOpt do Dummy:=WinSendMsg(HMain,LM_INSERTITEM,-1,Z(OptL[J]));
   If K=0 Then K:=1;
   Dummy:=WinSendMsg(HMain,LM_SELECTITEM,K-1,1);
  End;
  fkMemo:MemoFill(I);
 End;
 Filling:=False;
End;

 { Place les controles (Make faux : mesure seulement) ; rend le bas de la
   zone occupee. Step : pas des lignes (24, ou 22 si le panneau deborde) }
Function PlaceForm(Make:Boolean;Step:LongInt):LongInt;
Var
 I,Y,W,LW,Rows,Id,BX,L:LongInt;
 InRow:Boolean;
Begin
 LW:=80;
 For I:=1 to FldN do If Flds[I].Kind in[fkText,fkNum,fkCombo,fkFile]Then Begin
  L:=Length(Flds[I].Lbl)*8+12;
  If L>LW Then LW:=L;
 End;
 If LW>212 Then LW:=212;
 FormLW:=LW;
 Y:=PY0;
 InRow:=False;
 BX:=PX1;
 Rows:=3;
 For I:=1 to FldN do With Flds[I] do Begin
  Id:=FldIdBase+I*8;
  If(Kind<>fkButton)and InRow Then Begin
   Y:=Y+32;
   InRow:=False;
  End;
  Flds[I].FY:=Y;
  Case Kind of
   fkText,fkNum:Begin
    If Make Then Begin
     HMain:=Ctl(WC_ENTRYFIELD,'',WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,PX1+LW,Y,PX2-PX1-LW+1,20,Id);
     Dummy:=WinSendMsg(HMain,EM_SETTEXTLIMIT,250,0);
    End;
    Y:=Y+Step;
   End;
   fkFile:Begin
    If Make Then Begin
     HMain:=Ctl(WC_ENTRYFIELD,'',WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,PX1+LW,Y,PX2-PX1-LW-31,20,Id);
     Dummy:=WinSendMsg(HMain,EM_SETTEXTLIMIT,250,0);
     HEdit:=Ctl(WC_BUTTON,'...',WS_TABSTOP or BS_PUSHBUTTON,PX2-27,Y-1,28,22,Id+5);
    End;
    Y:=Y+Step;
   End;
   fkCombo:Begin
    If Make Then HMain:=Ctl(WC_COMBOBOX,'',WS_TABSTOP or CBS_DROPDOWNLIST,PX1+LW,Y,PX2-PX1-LW+1,20,Id);
    Y:=Y+Step;
   End;
   fkCheck:Begin
    If Make Then HMain:=Ctl(WC_BUTTON,Lbl,WS_TABSTOP or BS_AUTOCHECKBOX,PX1,Y,PX2-PX1+1,20,Id);
    Y:=Y+Step;
   End;
   fkInf:Begin
    If Make Then HMain:=Ctl(WC_BUTTON,Lbl,WS_TABSTOP or BS_AUTOCHECKBOX,PX1+LW,Y-2,PX2-PX1-LW+1,20,Id);
    Y:=Y+Step-2;
   End;
   fkMemo:Begin
    Y:=Y+18;
    If Opts='12'Then Rows:=8 Else Rows:=3;
    If Make Then HMain:=Ctl(WC_LISTBOX,'',WS_TABSTOP,PX1,Y,PX2-PX1+1,Rows*16+4,Id);
    Y:=Y+Rows*16+8;
    W:=PX2-PX1+1-3*76;
    If Make Then Begin
     HEdit:=Ctl(WC_ENTRYFIELD,'',WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,PX1,Y+1,W-6,20,Id+1);
     Dummy:=WinSendMsg(HEdit,EM_SETTEXTLIMIT,250,0);
     Dummy:=Ctl(WC_BUTTON,'Ajouter',WS_TABSTOP or BS_PUSHBUTTON,PX1+W,Y,72,22,Id+2);
     Dummy:=Ctl(WC_BUTTON,'Modifier',WS_TABSTOP or BS_PUSHBUTTON,PX1+W+76,Y,72,22,Id+3);
     Dummy:=Ctl(WC_BUTTON,'Retirer',WS_TABSTOP or BS_PUSHBUTTON,PX1+W+152,Y,72,22,Id+4);
    End;
    Y:=Y+Step+4;
   End;
   fkButton:Begin
    If Not InRow Then Begin
     BX:=PX1;
     InRow:=True;
     Y:=Y+2;
    End;
    W:=Length(Lbl)*8+24;
    If Make Then HMain:=Ctl(WC_BUTTON,Lbl,WS_TABSTOP or BS_PUSHBUTTON,BX,Y,W,24,Id);
    BX:=BX+W+6;
   End;
  End;
 End;
 If InRow Then Y:=Y+32;
 PlaceForm:=Y;
End;

Procedure CreateForm;
Var
 J,Step:LongInt;
Begin
 DestroyForm;
 Step:=24;
 If PlaceForm(False,24)>TY2+4 Then Step:=22;
 FormBottom:=PlaceForm(True,Step);
 For J:=1 to FldN do If Flds[J].HMain<>0 Then FillField(J);
End;

{ --- Panneau dessine (fond, titres, etiquettes, notes) ------------------- }

Procedure DrawView;Forward;

Procedure DrawPanel;
Var
 I,Y,N:LongInt;
 S,T:String;
Begin
 FbBar(TX2+1,0,CW-1,SY1-1,cGray);
 FbBar(0,0,TX2,TY1-1,cGray);
 FbBar(0,TY2+1,TX2,SY1-1,cGray);
 FbBar(0,0,TX1-1,SY1-1,cGray);
 If FormNode=NIL Then Exit;
 S:=FormHdr;
 If FormNode^.Off Then S:=S+Fr(' (de~sactive~)');
 FbText(PX1,6,S,cNavy);
 FbHLine(PX1,PX2,24,cDark);
 FbHLine(PX1,PX2,25,cWhite);
 VY1:=0;
 For I:=1 to FldN do With Flds[I] do Case Kind of
  fkText,fkNum,fkCombo,fkFile:FbTextFit(PX1,FY+2,FormLW-8,Lbl,cBlack);
  fkMemo:FbText(PX1,FY+1,Lbl,cBlack);
 End;
  { Notes : texte replie sous les controles }
 Y:=FormBottom+4;
 If FormNode^.Kind=nkListener Then Begin
  Case LstType(FormNode)of
   lkSummary,lkAggregate,lkTree,lkGraph:Begin
    VX1:=PX1;
    VY1:=FormBottom+2;
    VX2:=PX2;
    VY2:=TY2;
    DrawView;
    Exit;
   End;
  End;
 End;
 For I:=1 to FldN do If Flds[I].Kind=fkNote Then Begin
  S:=Flds[I].Opts;
  N:=(PX2-PX1)div 8;
  While(S<>'')and(Y+16<=TY2)do Begin
   T:=WrapCut(S,N);
   FbText(PX1,Y,T,cDark);
   Y:=Y+16;
  End;
  Y:=Y+6;
 End;
End;

Procedure ShowPanel;
Begin
 DrawPanel;
 Inval(TX2+1,0,CW-1,SY1-1);
End;

 { Nouvel element affiche dans le panneau }
Procedure ShowForm(N:PGNode);
Begin
 DestroyForm;
 BuildForm(N);
 CreateForm;
 DrawPanel;
 Dummy:=WinInvalidateRect(Client,0,1);
End;


{ --- Capture des echantillons (arbre de resultats) ----------------------- }

Const
 MaxCap=200;
 CapReqMax=2048;
 CapHdrMax=2048;
 CapBodyMax=8192;
 MaxResLn=400;

Type
 PCap=^TCap;
 TCap=Record
  Lbl:String[80];
  Ok:Boolean;
  CodeS:String[16];
  Msg:String[80];
  Fail:String[160];
  Target:String;
  Thr:String[60];
  TS,El,Lat,Con,Bytes,Sent:LongInt;
  Data:PByteArr;
  ReqL,HdrL,BodyL:LongInt;
 End;

Var
 Caps:Array[1..MaxCap] of PCap;
 CapN:LongInt;
 ResLn:Array[1..MaxResLn] of PStr;
 ResLnN:LongInt;
 ResFor:PCap;
 ResForTab:LongInt;

Procedure CapFree(Var C:PCap);
Begin
 If C=NIL Then Exit;
 If C^.Data<>NIL Then FreeMem(C^.Data,C^.ReqL+C^.HdrL+C^.BodyL+1);
 Dispose(C);
 C:=NIL;
End;

Procedure CapClear;
Var
 I:LongInt;
Begin
 For I:=1 to CapN do CapFree(Caps[I]);
 CapN:=0;
 ResSel:=0;
 ResTop:=1;
 ResTxtTop:=1;
 ResFor:=NIL;
End;

 { Appelee par le moteur (fil du test) pour chaque echantillon }
Procedure GuiCaptureSample(V:PVU;S:PStep;Ok:Boolean;Code:Word;Const CodeStr,Msg,Fail,Target:String;
                           El,Lat,Con:LongInt);
Var
 C:PCap;
 I:LongInt;
 RL,HL,BL:LongInt;
Begin
 If CapN>=MaxCap Then Begin
  CapFree(Caps[1]);
  For I:=1 to CapN-1 do Caps[I]:=Caps[I+1];
  Dec(CapN);
  If ResSel>0 Then Dec(ResSel);
  If ResTop>1 Then Dec(ResTop);
  ResFor:=NIL;
 End;
 New(C);
 If(V^.LabelIdx>0)and(V^.LabelIdx<=LabelCount)Then C^.Lbl:=Labels[V^.LabelIdx].Name
                                              Else C^.Lbl:=S^.Name;
 C^.Ok:=Ok;
 C^.CodeS:=Copy(CodeStr,1,16);
 C^.Msg:=Copy(Msg,1,80);
 C^.Fail:=Copy(Fail,1,160);
 C^.Target:=Target;
 C^.Thr:=Copy(ThreadName(V),1,60);
 C^.TS:=Round(V^.T0);
 C^.El:=El;
 C^.Lat:=Lat;
 C^.Con:=Con;
 C^.Bytes:=V^.RecvBytes;
 C^.Sent:=V^.SentBytes;
 RL:=0;
 HL:=0;
 BL:=0;
 If V^.ReqBuf<>NIL Then RL:=MinL(V^.ReqLen,CapReqMax);
 If V^.HdrBuf<>NIL Then HL:=MinL(V^.HdrLen,CapHdrMax);
 If V^.BodyBuf<>NIL Then BL:=MinL(V^.BodyLen,CapBodyMax);
 If RL<0 Then RL:=0;
 If HL<0 Then HL:=0;
 If BL<0 Then BL:=0;
 C^.ReqL:=RL;
 C^.HdrL:=HL;
 C^.BodyL:=BL;
 GetMem(C^.Data,RL+HL+BL+1);
 If RL>0 Then Move(V^.ReqBuf^,C^.Data^[0],RL);
 If HL>0 Then Move(V^.HdrBuf^,C^.Data^[RL],HL);
 If BL>0 Then Move(V^.BodyBuf^,C^.Data^[RL+HL],BL);
 Inc(CapN);
 Caps[CapN]:=C;
End;

Procedure GuiPump;
Begin
 EngineYield;
End;

Procedure GuiShowCharts;
Begin
End;

Procedure ResFree;
Var
 I:LongInt;
Begin
 For I:=1 to ResLnN do FreePStr(ResLn[I]);
 ResLnN:=0;
End;

Procedure ResAdd(S:String;Width:LongInt);
Begin
 If Width<10 Then Width:=10;
 Repeat
  If ResLnN>=MaxResLn Then Exit;
  Inc(ResLnN);
  ResLn[ResLnN]:=NewPStr(Copy(S,1,Width));
  Delete(S,1,Width);
 Until S='';
End;

Procedure ResAddBytes(P:PByteArr;Start,Len,Width:LongInt);
Var
 I:LongInt;
 S:String;
 B:Byte;
Begin
 S:='';
 For I:=Start to Start+Len-1 do Begin
  B:=P^[I];
  If B=10 Then Begin
   ResAdd(S,Width);
   S:='';
  End
   Else
  If B<>13 Then Begin
   If B=9 Then S:=S+'  ' Else
   If B<32 Then S:=S+'.'
           Else S:=S+Chr(B);
   If Length(S)>=250 Then Begin
    ResAdd(S,Width);
    S:='';
   End;
  End;
  If ResLnN>=MaxResLn Then Exit;
 End;
 If S<>''Then ResAdd(S,Width);
End;

Procedure ResBuild(C:PCap;Width:LongInt);
Begin
 ResFree;
 ResFor:=C;
 ResForTab:=ResTab;
 If C=NIL Then Exit;
 Case ResTab of
  2:Begin
   If C^.ReqL=0 Then ResAdd(Fr('(Aucune donne~e de reque^te conserve~e)'),Width)
                Else ResAddBytes(C^.Data,0,C^.ReqL,Width);
  End;
  3:Begin
   If C^.HdrL+C^.BodyL=0 Then ResAdd(Fr('(Aucune donne~e de re~ponse conserve~e)'),Width);
   If C^.HdrL>0 Then ResAddBytes(C^.Data,C^.ReqL,C^.HdrL,Width);
   If(C^.HdrL>0)and(C^.BodyL>0)Then ResAdd('',Width);
   If C^.BodyL>0 Then ResAddBytes(C^.Data,C^.ReqL+C^.HdrL,C^.BodyL,Width);
  End;
  Else Begin
   ResAdd(Fr('Libelle~ : ')+C^.Lbl,Width);
   ResAdd(Fr('Unite~ : ')+C^.Thr,Width);
   ResAdd(Fr('Cible : ')+C^.Target,Width);
   If C^.Ok Then ResAdd(Fr('Succe`s : oui'),Width)
            Else ResAdd(Fr('Succe`s : NON'),Width);
   ResAdd(Fr('Code de re~ponse : ')+C^.CodeS+'  '+C^.Msg,Width);
   If C^.Fail<>''Then ResAdd(Fr('E~chec : ')+C^.Fail,Width);
   ResAdd(Fr('Dure~e : ')+IStr(C^.El)+' ms   latence : '+IStr(C^.Lat)+' ms   connexion : '+IStr(C^.Con)+' ms',Width);
   ResAdd(Fr('Octets rec%us : ')+IStr(C^.Bytes)+Fr('   envoye~s : ')+IStr(C^.Sent),Width);
   ResAdd(Fr('De~but : +')+IStr(C^.TS)+' ms',Width);
  End;
 End;
End;

{ --- Vues des recepteurs (dessinees dans l'image) ------------------------ }

Const
 TblLW=120;    { Largeur de la colonne des libelles }
 TblCW=70;     { Largeur des autres colonnes }

Type
 TRowVals=Array[0..11] of String[40];

Function TblCols(Agg:Boolean):LongInt;
Begin
 If Agg Then TblCols:=12
        Else TblCols:=11;
End;

Function TblHead(Agg:Boolean;C:LongInt):String;
Const
 HS:Array[1..11] of String[10]=('Libelle~','E~ch.','Moyenne','Min','Max','E~c.type','Err.%',
                                 'De~bit/s','Ko/s rec%.','Ko/s env.','Octets moy');
 HA:Array[1..12] of String[10]=('Libelle~','E~ch.','Moyenne','Me~diane','90%','95%','99%',
                                 'Min','Max','Err.%','De~bit/s','Ko/s');
Begin
 If Agg Then TblHead:=Fr(HA[C])
        Else TblHead:=Fr(HS[C]);
End;

Procedure TblRow(Agg:Boolean;Var L:TLabelStat;Lbl:LongInt;Var V:TRowVals);
Var
 N:LongInt;
 Sp:Real;
Begin
 Sp:=StatSpanSec(L);
 If Sp<=0 Then Sp:=1;
 V[0]:=L.Name;
 V[1]:=IStr(L.Count);
 V[2]:=RStr(StatAvg(L),0);
 If Agg Then Begin
  N:=HistBuild(Lbl);
  V[3]:=IStr(HistPct(N,50));
  V[4]:=IStr(HistPct(N,90));
  V[5]:=IStr(HistPct(N,95));
  V[6]:=IStr(HistPct(N,99));
  If L.Count>0 Then V[7]:=IStr(L.MinE)
               Else V[7]:='0';
  V[8]:=IStr(L.MaxE);
  V[9]:=RStr(StatErrPct(L),2)+'%';
  V[10]:=RStr(StatRate(L),2);
  V[11]:=RStr(L.SumBytes/1024.0/Sp,2);
 End
  Else
 Begin
  If L.Count>0 Then V[3]:=IStr(L.MinE)
               Else V[3]:='0';
  V[4]:=IStr(L.MaxE);
  V[5]:=RStr(StatStdDev(L),1);
  V[6]:=RStr(StatErrPct(L),2)+'%';
  V[7]:=RStr(StatRate(L),2);
  V[8]:=RStr(L.SumBytes/1024.0/Sp,2);
  V[9]:=RStr(L.SumSent/1024.0/Sp,2);
  If L.Count>0 Then V[10]:=RStr(L.SumBytes/L.Count,0)
               Else V[10]:='0';
 End;
End;

Function TblVisCols:LongInt;
Begin
 TblVisCols:=(VX2-VX1-18-TblLW)div TblCW;
End;

Function TblRows:LongInt;
Begin
 TblRows:=(VY2-VY1-4-18-17)div RowH;
End;

Procedure DrawTable(Agg:Boolean);
Var
 NC,VC,C,I,R,Rows,Y,X,Total_:LongInt;
 V:TRowVals;
 Bg,Fg:Byte;
 S:String;
Begin
 FbField(VX1,VY1,VX2,VY2);
 NC:=TblCols(Agg)-1;
 VC:=TblVisCols;
 If TblCol>NC-VC Then TblCol:=NC-VC;
 If TblCol<0 Then TblCol:=0;
 Rows:=TblRows;
 Total_:=LabelCount+1;
 If TblTop>Total_-Rows+1 Then TblTop:=Total_-Rows+1;
 If TblTop<1 Then TblTop:=1;
 FbClip(VX1+2,VY1+2,VX2-17,VY2-18);
  { En-tete }
 Y:=VY1+2;
 FbButton(VX1+2,Y,VX1+1+TblLW,Y+17);
 FbText(VX1+6,Y+1,TblHead(Agg,1),cBlack);
 For C:=1 to VC do If TblCol+C<=NC Then Begin
  X:=VX1+2+TblLW+(C-1)*TblCW;
  FbButton(X,Y,X+TblCW-1,Y+17);
  S:=TblHead(Agg,TblCol+C+1);
  FbText(X+TblCW-4-Length(S)*8,Y+1,S,cBlack);
 End;
 If Not HaveResults and Not Running Then
  FbText(VX1+8,Y+26,Fr('Aucun re~sultat : de~marrez le test (F5).'),cDark)
  Else
 For R:=0 to Rows-1 do Begin
  I:=TblTop+R;
  If I>Total_ Then Break;
  Y:=VY1+21+R*RowH;
  If I<=LabelCount Then TblRow(Agg,Labels[I],I,V)
                   Else Begin
   TblRow(Agg,Total,0,V);
   V[0]:='TOTAL';
  End;
  Fg:=cBlack;
  If I>LabelCount Then Bg:=cGray Else Bg:=cWhite;
  If(I<=LabelCount)and(Labels[I].Errors>0)Then Fg:=cRed;
  FbBar(VX1+2,Y,VX2-17,Y+RowH-1,Bg);
  FbTextFit(VX1+5,Y,TblLW-6,V[0],Fg);
  For C:=1 to VC do If TblCol+C<=NC Then Begin
   S:=V[TblCol+C];
   X:=VX1+2+TblLW+C*TblCW-4-Length(S)*8;
   FbText(X,Y,S,Fg);
  End;
 End;
 FbNoClip;
 FbVScroll(VX2-16,VY1+1,VX2-1,VY2-18,TblTop-1,Rows,MaxL(Total_,1));
 FbHScroll(VX1+1,VY2-17,VX2-17,VY2-1,TblCol,VC,NC);
 FbBar(VX2-16,VY2-17,VX2-1,VY2-1,cGray);
End;

 { Arbre de resultats : liste des echantillons en haut, detail en bas }
Function ResListRows:LongInt;
Begin
 ResListRows:=6;
End;

Function ResTabY:LongInt;
Begin
 ResTabY:=VY1+ResListRows*RowH+6;
End;

Function ResTxtRows:LongInt;
Begin
 ResTxtRows:=(VY2-(ResTabY+22)-4)div RowH;
End;

Procedure DrawResults;
Var
 Rows,R,I,Y,X,W,TY:LongInt;
 C:PCap;
 Fg:Byte;
 S:String;
 Tabs:Array[1..3] of String[16];
Begin
 FbBar(VX1,VY1,VX2,VY2,cGray);
  { Liste des echantillons }
 Y:=VY1+ResListRows*RowH+3;
 FbField(VX1,VY1,VX2,Y);
 Rows:=ResListRows;
 If ResTop>CapN-Rows+1 Then ResTop:=CapN-Rows+1;
 If ResTop<1 Then ResTop:=1;
 FbClip(VX1+2,VY1+2,VX2-17,Y-1);
 If CapN=0 Then FbText(VX1+6,VY1+2,Fr('Aucun e~chantillon.'),cDark);
 For R:=0 to Rows-1 do Begin
  I:=ResTop+R;
  If I>CapN Then Break;
  C:=Caps[I];
  Y:=VY1+2+R*RowH;
  Fg:=cBlack;
  If I=ResSel Then Begin
   FbBar(VX1+2,Y,VX2-17,Y+RowH-1,cNavy);
   Fg:=cWhite;
  End;
  If C^.Ok Then FbBar(VX1+5,Y+4,VX1+12,Y+11,cLime)
           Else Begin
   FbBar(VX1+5,Y+4,VX1+12,Y+11,cRed);
   If I<>ResSel Then Fg:=cRed;
  End;
  FbRect(VX1+5,Y+4,VX1+12,Y+11,cBlack);
  S:=IStr(C^.El)+' ms '+C^.CodeS;
  FbTextFit(VX1+18,Y,VX2-17-(VX1+18)-Length(S)*8-8,C^.Lbl,Fg);
  FbText(VX2-20-Length(S)*8,Y,S,Fg);
 End;
 FbNoClip;
 FbVScroll(VX2-16,VY1+1,VX2-1,VY1+ResListRows*RowH+2,ResTop-1,Rows,MaxL(CapN,1));
  { Onglets }
 Tabs[1]:=Fr('Re~sultat');
 Tabs[2]:=Fr('Reque^te');
 Tabs[3]:=Fr('Re~ponse');
 TY:=ResTabY;
 X:=VX1;
 For I:=1 to 3 do Begin
  W:=Length(Tabs[I])*8+16;
  If I=ResTab Then Begin
   FbBar(X,TY,X+W,TY+21,cWhite);
   FbHLine(X,X+W,TY,cWhite);
   FbVLine(X,TY,TY+21,cWhite);
   FbVLine(X+W,TY,TY+21,cDark);
   FbText(X+8,TY+3,Tabs[I],cBlack);
  End
   Else
  Begin
   FbBar(X,TY+3,X+W,TY+20,cGray);
   FbBevel(X,TY+3,X+W,TY+21,True);
   FbText(X+8,TY+4,Tabs[I],cBlack);
  End;
  X:=X+W+2;
 End;
  { Detail }
 Y:=TY+22;
 FbField(VX1,Y,VX2,VY2);
 If(ResSel>0)and(ResSel<=CapN)Then Begin
  If(ResFor<>Caps[ResSel])or(ResForTab<>ResTab)Then Begin
   ResBuild(Caps[ResSel],(VX2-VX1-24)div 8);
   ResTxtTop:=1;
  End;
  Rows:=ResTxtRows;
  If ResTxtTop>ResLnN-Rows+1 Then ResTxtTop:=ResLnN-Rows+1;
  If ResTxtTop<1 Then ResTxtTop:=1;
  FbClip(VX1+2,Y+2,VX2-17,VY2-2);
  For R:=0 to Rows-1 do Begin
   I:=ResTxtTop+R;
   If I>ResLnN Then Break;
   FbText(VX1+4,Y+2+R*RowH,PS(ResLn[I]),cBlack);
  End;
  FbNoClip;
  FbVScroll(VX2-16,Y+1,VX2-1,VY2-1,ResTxtTop-1,Rows,MaxL(ResLnN,1));
 End
  Else
 FbText(VX1+6,Y+4,Fr('Se~lectionnez un e~chantillon dans la liste.'),cDark);
End;

Procedure DrawChartView;
Begin
 FbField(VX1,VY1,VX2,VY2);
 If(HaveResults or Running)and(SampleCount>0)Then Begin
  GrBackend:=gbBgi;
  GrCW:=8;
  GrCH:=16;
  If(ChartKind<1)or(ChartKind>gkLast)Then ChartKind:=1;
  PrepChart(ChartKind,MaxL((VX2-VX1)div 8,10),True);
  FbClip(VX1+2,VY1+2,VX2-2,VY2-2);
  DrawChart(VX1+2,VY1+2,VX2-VX1-3,VY2-VY1-3);
  FbNoClip;
 End
  Else
 FbText(VX1+8,VY1+8,Fr('Aucun re~sultat : de~marrez le test (F5).'),cDark);
End;

Procedure DrawView;
Begin
 If(FormNode=NIL)or(FormNode^.Kind<>nkListener)or(VY1=0)Then Exit;
 If VY2-VY1<60 Then Exit;
 Case LstType(FormNode)of
  lkSummary:DrawTable(False);
  lkAggregate:DrawTable(True);
  lkTree:DrawResults;
  lkGraph:DrawChartView;
 End;
End;

Function ViewShown:Boolean;
Begin
 ViewShown:=(FormNode<>NIL)and(FormNode^.Kind<>nkListener)=False;
 ViewShown:=(FormNode<>NIL)and(FormNode^.Kind=nkListener)and(VY1>0)and
            (LstType(FormNode)in[lkSummary,lkAggregate,lkTree,lkGraph]);
End;

Procedure ShowView;
Begin
 If Not ViewShown Then Exit;
 DrawView;
 Inval(VX1,VY1,VX2,VY2);
End;

 { Clic dans la vue }
Procedure ViewClick(X,Y:LongInt;Dbl:Boolean);
Var
 H,I,W,TX:LongInt;
Begin
 If Not ViewShown Then Exit;
 If(X<VX1)or(X>VX2)or(Y<VY1)or(Y>VY2)Then Exit;
 Case LstType(FormNode)of
  lkSummary,lkAggregate:Begin
   If X>=VX2-16 Then Begin
    H:=ScrollHit(VY1+1,VY2-18,Y,TblTop-1,TblRows,LabelCount+1);
    If Abs(H)=1 Then TblTop:=TblTop+H Else
    If Abs(H)=2 Then TblTop:=TblTop+(H div 2)*TblRows;
   End
    Else
   If Y>=VY2-17 Then Begin
    If X<=VX1+16 Then Dec(TblCol) Else
    If X>=VX2-33 Then Inc(TblCol) Else
    If X<(VX1+VX2)div 2 Then TblCol:=TblCol-TblVisCols
                        Else TblCol:=TblCol+TblVisCols;
   End;
  End;
  lkTree:Begin
   If Y<=VY1+ResListRows*RowH+3 Then Begin
    If X>=VX2-16 Then Begin
     H:=ScrollHit(VY1+1,VY1+ResListRows*RowH+2,Y,ResTop-1,ResListRows,CapN);
     If Abs(H)=1 Then ResTop:=ResTop+H Else
     If Abs(H)=2 Then ResTop:=ResTop+(H div 2)*ResListRows;
    End
     Else
    Begin
     I:=ResTop+(Y-VY1-2)div RowH;
     If(I>=1)and(I<=CapN)Then ResSel:=I;
    End;
   End
    Else
   If Y<ResTabY+22 Then Begin
    TX:=VX1;
    For I:=1 to 3 do Begin
     Case I of
      1:W:=Length(Fr('Re~sultat'))*8+16;
      2:W:=Length(Fr('Reque^te'))*8+16;
      Else W:=Length(Fr('Re~ponse'))*8+16;
     End;
     If(X>=TX)and(X<=TX+W)Then ResTab:=I;
     TX:=TX+W+2;
    End;
   End
    Else
   If X>=VX2-16 Then Begin
    H:=ScrollHit(ResTabY+23,VY2-1,Y,ResTxtTop-1,ResTxtRows,ResLnN);
    If Abs(H)=1 Then ResTxtTop:=ResTxtTop+H Else
    If Abs(H)=2 Then ResTxtTop:=ResTxtTop+(H div 2)*ResTxtRows;
   End;
  End;
 End;
 ShowView;
End;

 { Molette ou fleches : defilement de la zone sous la souris }
Procedure ViewScroll(D:LongInt);
Begin
 If Not ViewShown Then Exit;
 Case LstType(FormNode)of
  lkSummary,lkAggregate:TblTop:=TblTop+D;
  lkTree:If MouseY<=VY1+ResListRows*RowH+3 Then ResTop:=ResTop+D
                                          Else ResTxtTop:=ResTxtTop+D;
 End;
 ShowView;
End;


{ --- Selection et modification de l'arbre ------------------------------- }

Procedure UpdateMenus;Forward;
Procedure UpdateTitle;Forward;

Procedure SelectNode(N:PGNode);
Begin
 If N=NIL Then N:=GRoot;
 GSel:=N;
 EnsureSelVisible;
 DrawTree;
 ShowForm(N);
 UpdateMenus;
End;

Procedure SetRoot(N:PGNode);
Begin
 DestroyForm;
 FormNode:=NIL;
 FldN:=0;
 If GRoot<>NIL Then GFree(GRoot);
 GRoot:=N;
 GSel:=NIL;
 GTreeTop:=1;
 GModified:=False;
 SelectNode(GRoot);
End;

Function AddParent(K:Byte):PGNode;
Var
 P:PGNode;
Begin
 AddParent:=NIL;
 P:=GSel;
 While P<>NIL do Begin
  If GCanContain(P,K,NIL)Then Begin
   AddParent:=P;
   Exit;
  End;
  P:=P^.Parent;
 End;
End;

Procedure InsertNode(N:PGNode);
Var
 P:PGNode;
Begin
 P:=AddParent(N^.Kind);
 If P=NIL Then Begin
  GFree(N);
  GError(Fr('Cet e~le~ment ne peut pas e^tre ajoute~ a` cet endroit.'));
  Exit;
 End;
 If(GSel<>P)and(GSel^.Parent=P)Then GInsertAfter(GSel,N)
                                Else GAppend(P,N);
 P^.Open:=True;
 SetModified;
 SelectNode(N);
End;

Procedure DeleteNode(Ask:Boolean);
Var
 N,S:PGNode;
Begin
 N:=GSel;
 If(N=NIL)or(N=GRoot)Then Exit;
 If Ask Then
  If Not GAsk(Fr('Supprimer l''e~le~ment "')+Fr(GLabel(N))+'"'+Copy(' et ses enfants',1,
              16*Ord(N^.First<>NIL))+' ?')Then Exit;
 DestroyForm;
 FormNode:=NIL;
 FldN:=0;
 S:=N^.Next;
 If S=NIL Then S:=GPrev(N);
 If S=NIL Then S:=N^.Parent;
 GUnlink(N);
 GFree(N);
 GSel:=NIL;
 SetModified;
 SelectNode(S);
End;

Procedure CopyNode;
Begin
 If GSel=NIL Then Exit;
 If GClipNode<>NIL Then GFree(GClipNode);
 GClipNode:=GClone(GSel);
 SetStatus(Fr('Copie~ : ')+Fr(GLabel(GSel)));
End;

Procedure DupNode;
Var
 N:PGNode;
Begin
 If(GSel=NIL)or(GSel=GRoot)Then Exit;
 If Not GCanContain(GSel^.Parent,GSel^.Kind,NIL)Then Exit;
 N:=GClone(GSel);
 GInsertAfter(GSel,N);
 SetModified;
 SelectNode(N);
End;

Procedure ToggleNode;
Begin
 If(GSel=NIL)or(GSel=GRoot)Then Exit;
 GSel^.Off:=Not GSel^.Off;
 SetModified;
 ShowTree;
 ShowPanel;
 UpdateMenus;
End;

Procedure MoveNode(Dir:Integer);
Var
 N,P:PGNode;
Begin
 N:=GSel;
 If(N=NIL)or(N=GRoot)Then Exit;
 If Dir<0 Then Begin
  P:=GPrev(N);
  If P=NIL Then Exit;
  GUnlink(N);
  GInsertBefore(P,N);
 End
  Else
 Begin
  P:=N^.Next;
  If P=NIL Then Exit;
  GUnlink(N);
  GInsertAfter(P,N);
 End;
 SetModified;
 EnsureSelVisible;
 ShowTree;
 UpdateMenus;
End;

Procedure ExpandAll(Open:Boolean);

 Procedure Walk(P:PGNode);
 Var
  C:PGNode;
 Begin
  P^.Open:=Open or(P=GRoot);
  C:=P^.First;
  While C<>NIL do Begin
   Walk(C);
   C:=C^.Next;
  End;
 End;

Begin
 If GRoot=NIL Then Exit;
 Walk(GRoot);
 If Not Open Then GSel:=GRoot;
 EnsureSelVisible;
 ShowTree;
End;

{ --- Modeles de plans (repris du PMETER d'origine) ----------------------- }

Function GT(P:PGNode;T:Integer;Const Props:String):PGNode;
Var
 N:PGNode;
Begin
 N:=GFromTpl(T);
 If Props<>''Then GSetProps(N,Props);
 If P<>NIL Then GAppend(P,N);
 GT:=N;
End;

Function GNewPlan(Const Name:String):PGNode;
Var
 R:PGNode;
Begin
 R:=GNew(nkPlan);
 GSet(R,'NAME',Name);
 GAppend(R,GNew(nkCookies));
 GNewPlan:=R;
End;

Procedure GStdListeners(R:PGNode);
Begin
 GT(R,34,'');
 GT(R,35,'');
 GT(R,36,'');
 GT(R,37,'');
End;

Function GTplPlan(K:Integer):PGNode;
Var
 R,G,H,X:PGNode;
 S:String;
Begin
 Case K of
  1:Begin
   R:=GNewPlan('Test d''une URL');
   G:=GT(R,1,'NAME=Utilisateurs|THREADS=10|RAMPUP=10|LOOPS=10');
   H:=GT(G,2,'NAME=Page d''accueil|URL=http://localhost/');
   GT(H,26,'');
   GT(G,19,'TIMERDELAY=500');
   GStdListeners(R);
  End;
  2:Begin
   R:=GNewPlan('Test d''un site Web');
   GT(R,16,'BASEURL=http://localhost|TIMEOUT=30000|CONNECTTIMEOUT=10000');
   GT(R,14,'');
   G:=GT(R,1,'NAME=Visiteurs|THREADS=20|RAMPUP=20|LOOPS=5');
   X:=GT(G,8,'NAME=Parcours du site');
   H:=GT(X,2,'NAME=Accueil|URL=/');
   GT(H,26,'');
   H:=GT(X,2,'NAME=Produits|URL=/produits');
   GT(H,26,'');
   H:=GT(X,2,'NAME=Contact|URL=/contact');
   GT(H,26,'');
   GT(G,20,'TIMERDELAY=500|TIMERRANGE=1500');
   GStdListeners(R);
   GT(R,39,'');
  End;
  3:Begin
   R:=GNewPlan('Test d''une API REST');
   GT(R,16,'BASEURL=http://localhost:8080|TIMEOUT=10000|CONNECTTIMEOUT=5000');
   X:=GT(R,14,'');
   GDelKey(X,'HEADER');
   GAddProp(X,'HEADER','Accept: application/json',False);
   GAddProp(X,'HEADER','Content-Type: application/json',False);
   X:=GT(R,17,'');
   GDelKey(X,'VAR');
   GAddProp(X,'VAR','utilisateur=demo',False);
   GAddProp(X,'VAR','motdepasse=secret',False);
   G:=GT(R,1,'NAME=Clients de l''API|THREADS=5|RAMPUP=5|LOOPS=20');
   X:=GT(G,13,'NAME=Authentification');
   S:='{"user":"${utilisateur}","password":"${motdepasse}"}';
   H:=GT(X,2,'NAME=Connexion|METHOD=POST|URL=/api/login');
   GSet(H,'BODY',S);
   GT(H,26,'');
   GT(H,32,'');
   H:=GT(G,2,'NAME=Liste des elements|URL=/api/items');
   X:=GNew(nkHeaders);
   GAddProp(X,'HEADER','Authorization: Bearer ${jeton}',False);
   GAppend(H,X);
   GT(H,26,'');
   GT(H,28,'VALUE=500');
   GT(G,19,'TIMERDELAY=200');
   GStdListeners(R);
  End;
  Else Begin
   R:=GNewPlan('Plan de test');
   GT(R,34,'');
  End;
 End;
 GTplPlan:=R;
End;

{ --- Fichiers ------------------------------------------------------------ }

Function ExtOf(Const Path:String):String;
Var
 I:Integer;
Begin
 ExtOf:='';
 I:=Length(Path);
 While(I>0)and Not(Path[I]in['.','\',':'])do Dec(I);
 If(I>0)and(Path[I]='.')Then ExtOf:=UpStr(Copy(Path,I+1,10));
End;

 { Le fichier peut-il etre relu (le CD accepte l'ecriture sans rien
   ecrire) ? }
Function FileReadable(Const Name:String):Boolean;
Var
 F:Text;
 S:String;
Begin
 FileReadable:=False;
 Assign(F,Name);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Exit;
 S:='';
 If Not EOF(F)Then ReadLn(F,S);
 Close(F);
 FileReadable:=S<>'';
End;

Function DirWritable(Const D:String):Boolean;
Var
 F:Text;
Begin
 DirWritable:=False;
 Assign(F,D+'PMETER.TMP');
 {$I-}Rewrite(F);{$I+}
 If IOResult<>0 Then Exit;
 WriteLn(F,'PMETER');
 {$I-}Close(F);{$I+}
 If IOResult<>0 Then Exit;
 DirWritable:=FileReadable(D+'PMETER.TMP');
 Assign(F,D+'PMETER.TMP');
 {$I-}Erase(F);{$I+}
 If IOResult<>0 Then;
End;

Function FindTemp:String;
Var
 S:String;
Begin
 S:=GetEnvS('TEMP');
 If S=''Then S:=GetEnvS('TMP');
 If(S<>'')and(S[Length(S)]<>'\')Then S:=S+'\';
 If(S<>'')and DirWritable(S)Then Begin
  FindTemp:=UpStr(S);
  Exit;
 End;
 If DirWritable('D:\')Then FindTemp:='D:\' Else
 If DirWritable('C:\')Then FindTemp:='C:\'
                      Else FindTemp:='D:\';
End;

Procedure ConsTo(Const Name:String;Add:Boolean);
Begin
 {$I-}Close(Cons);{$I+}
 If IOResult<>0 Then;
 Assign(Cons,Name);
 If Add Then Begin
  {$I-}Append(Cons);{$I+}
  If IOResult=0 Then Exit;
 End;
 {$I-}Rewrite(Cons);{$I+}
 If IOResult<>0 Then;
End;

Procedure CapBegin;
Begin
 ConsTo(GCapPath,False);
End;

Procedure CapEnd;
Begin
 ConsTo(GLogPath,True);
End;

Procedure CapShow(Const Title:String);
Begin
 ViewClear;
 ViewFile(GCapPath);
 ViewShow(Title);
End;

 { Arbre -> plan du moteur (PMT temporaire relu par LoadPlanPMT) }
Function GCompile(Root:PGNode;ShowAll:Boolean):Boolean;
Var
 Tmp:String;
 Ok:Boolean;
 Err:Integer;
Begin
 GCompile:=False;
 Tmp:=GTempDir+'PMGUI.PMT';
 If Not GWriteFile(Tmp,Root)Then Begin
  GError(Fr('Impossible d''e~crire le fichier temporaire ')+Tmp);
  Exit;
 End;
 CapBegin;
 ClearPlan;
 Ok:=LoadPlanPMT(Tmp);
 Err:=0;
 If Ok Then Begin
  ApplyVarOverrides;
  Err:=ValidatePlan;
  If GFileName<>''Then PlanFile:=GFileName;
  If ShowAll Then Begin
   WriteLn(Cons);
   PrintPlan;
   WriteLn(Cons);
   If Err=0 Then WriteLn(Cons,'Le plan ne contient aucune erreur.')
            Else WriteLn(Cons,Err,' erreur(s) dans le plan.');
  End;
 End;
 CapEnd;
 If Not Ok or(Err>0)Then Begin
  CapShow('Erreurs dans le plan de test');
  Exit;
 End;
 If ShowAll Then CapShow(Fr('Ve~rification du plan de test'));
 GCompile:=True;
End;

Function SaveTo(Const Name:String):Boolean;
Begin
 SaveTo:=False;
 If ExtOf(Name)='JMX'Then Begin
  If Not GCompile(GRoot,False)Then Exit;
  If Not ExportJMX(Name)or Not FileReadable(Name)Then Begin
   GError(Fr('Impossible d''exporter le plan vers ')+Name);
   Exit;
  End;
  SetStatus(Fr('Plan exporte~ au format JMeter : ')+Name);
  SaveTo:=True;
  Exit;
 End;
 If Not GWriteFile(Name,GRoot)or Not FileReadable(Name)Then Begin
  GError(Fr('Impossible d''enregistrer le fichier ')+Name+
         Fr(' (le CD-ROM C: est en lecture seule : choisissez par exemple D:).'));
  Exit;
 End;
 GFileName:=Name;
 GModified:=False;
 UpdateTitle;
 SetStatus(Fr('Plan enregistre~ : ')+Name);
 SaveTo:=True;
End;

Function Save(AsNew:Boolean):Boolean;
Var
 S:String;
Begin
 Save:=False;
 S:=GFileName;
 If AsNew or(S='')Then Begin
  If S=''Then S:=GTempDir+'PLAN.PMT';
  If Not FileDlg(True,Fr('Enregistrer le plan de test'),'*.PMT',S)Then Exit;
  If ExtOf(S)=''Then S:=S+'.PMT';
 End;
 Save:=SaveTo(S);
End;

Function ConfirmSave:Boolean;
Var
 R:LongInt;
Begin
 ConfirmSave:=True;
 If Not GModified Then Exit;
 MClr;
 MAddS(Fr('Le plan de test a e~te~ modifie~. Voulez-vous enregistrer les modifications ?'));
 R:=MShow(Fr('Test de charge'),MB_YESNOCANCEL or MB_QUERY);
 If R=MBID_YES Then ConfirmSave:=Save(False) Else
 If R<>MBID_NO Then ConfirmSave:=False;
End;

Function LoadTree(Const Name:String):PGNode;
Var
 Tmp:String;
 Ok:Boolean;
Begin
 LoadTree:=NIL;
 If Not FileExistsP(Name)Then Begin
  GError('Fichier introuvable : '+Name);
  Exit;
 End;
 If ExtOf(Name)='JMX'Then Begin
  Tmp:=GTempDir+'PMIMPORT.PMT';
  CapBegin;
  ClearPlan;
  Ok:=LoadPlan(Name);
  If Ok Then Ok:=SavePlanPMT(Tmp);
  CapEnd;
  If Not Ok Then Begin
   CapShow('Importation du fichier JMeter');
   Exit;
  End;
  LoadTree:=GReadFile(Tmp);
 End
  Else
 LoadTree:=GReadFile(Name);
End;

Procedure OpenFile(Const Name:String);
Var
 N:PGNode;
Begin
 N:=LoadTree(Name);
 If N=NIL Then Exit;
 SetRoot(N);
 If ExtOf(Name)='JMX'Then Begin
  GFileName:=Copy(Name,1,Length(Name)-3)+'PMT';
  GModified:=True;
  GStatus:=Fr('Plan JMeter importe~ : ')+Name;
 End
  Else
 Begin
  GFileName:=Name;
  GStatus:=Fr('Plan ouvert : ')+Name;
 End;
 UpdateTitle;
 ShowStatus;
End;

{ --- Execution du test (fil separe) -------------------------------------- }

Function Worker(Arg:LongInt):LongInt;
Begin
 Worker:=0;
 RunOk:=RunTest;
 RunState:=2;
End;

Procedure GRun(Mode:Integer);
Var
 R:LongInt;
Begin
 If Running Then Exit;
 If Not GCompile(GRoot,False)Then Exit;
 OvThreads:=0;
 OvLoops:=0;
 OvRampUp:=-1;
 OvDuration:=0;
 IgnoreTimers:=OptNoTimers or(Mode in[1,2]);
 If Mode=2 Then Begin
  OvThreads:=1;
  OvLoops:=1;
  OvRampUp:=0;
 End;
 GuiCapture:=HasListener(lkTree)or(Mode=2);
 ForceBody:=GuiCapture and OptKeepBody;
 CapClear;
 ResFree;
 WriteLn(Cons);
 Flush(Cons);
 RunMode:=Mode;
 StopSignal:=0;
 RunState:=1;
 Running:=True;
 RunT0:=KTicks;
 GStatus:='';
 R:=DosCreateThread(LongInt(@RunTid),LongInt(@Worker),0,0,1048576);
 If R<>0 Then Begin
  Running:=False;
  RunState:=0;
  GError(Fr('Impossible de cre~er le fil d''exe~cution du test (erreur ')+IStr(R)+').');
  Exit;
 End;
 UpdateMenus;
 ShowStatus;
 ShowPanel;
End;

Procedure GStop;
Begin
 If Not Running Then Exit;
 If StopSignal<2 Then Inc(StopSignal);
 ShowStatus;
End;

Procedure RunFinish;
Var
 H:String;
Begin
 RunState:=0;
 Running:=False;
 OvThreads:=0;
 OvLoops:=0;
 OvRampUp:=-1;
 OvDuration:=0;
 IgnoreTimers:=False;
 If Not RunOk Then Begin
  Flush(Cons);
  GStatus:=Fr('Le test n''a pas pu de~marrer (voir le journal).');
  UpdateMenus;
  ShowStatus;
  ShowPanel;
  ViewClear;
  ViewFile(GLogPath);
  ViewShow(Fr('Journal d''exe~cution'));
  Exit;
 End;
 H:=ListenerFile(lkHtml);
 If H<>''Then If HtmlReport(H)Then WriteLn(Cons,'Rapport HTML : ',H);
 Flush(Cons);
 GStatus:=Fr('Test termine~ : ')+IStr(Total.Count)+Fr(' e~chantillon(s), ')+RStr(StatErrPct(Total),2)+
          Fr(' % d''erreurs, dure~e ')+FmtDuration(TestEndMs);
 If RunMode=2 Then GStatus:=Fr('Validation termine~e : ')+IStr(Total.Count)+Fr(' e~chantillon(s), ')+
                            IStr(Total.Errors)+' erreur(s)';
 UpdateMenus;
 ShowStatus;
 ShowPanel;
End;

Procedure TimerTick;
Begin
 Inc(TickN);
 If RunState=1 Then Begin
  If TickN mod 2=0 Then ShowStatus;
  If ViewShown Then Begin
   If LstType(FormNode)=lkGraph Then Begin
    If TickN mod 8=0 Then ShowView;
   End
    Else
   If TickN mod 4=0 Then ShowView;
  End;
 End
  Else
 If RunState=2 Then RunFinish;
End;

Procedure ClearRes;
Begin
 If Running Then Exit;
 ClearResults;
 CapClear;
 ResFree;
 GStatus:=Fr('Re~sultats efface~s.');
 ShowStatus;
 ShowPanel;
End;


{ --- Menus de la fenetre ------------------------------------------------- }

Const
 MaxFuncs=12;
 FuncText:Array[1..MaxFuncs] of String[40]=(
  '${__threadNum}','${__iteration}','${__Random(1,100)}','${__RandomString(8)}',
  '${__time}','${__counter}','${__UUID}','${__env(NOM)}','${__P(nom,defaut)}',
  '${__groupName}','${__threadNum}-${__iteration}','${variable}');
 FuncDesc:Array[1..MaxFuncs] of String[46]=(
  'Nume~ro de l''unite~','Nume~ro de l''ite~ration','Nombre ale~atoire',
  'Chai^ne ale~atoire','Horodatage (ms)','Compteur global','Identifiant unique (UUID)',
  'Variable d''environnement','Proprie~te~ avec de~faut','Nom du groupe','Unite~-ite~ration',
  'Re~fe~rence a` une variable');
  { Familles du sous-menu Ajouter : premier et dernier modele }
 CatN=8;
 CatFirst:Array[1..CatN] of Byte=(1,2,8,14,19,23,30,34);
 CatLast:Array[1..CatN] of Byte=(1,7,13,18,22,29,33,39);
 CatName:Array[1..CatN] of String[32]=(
  '~Groupe d''unite~s','E~~chantillonneurs','~Contro^leurs logiques','Con~figuration',
  '~Minuteries','~Assertions','Ex~tracteurs','~Re~cepteurs');

 { Elements du sous-menu Ajouter (All : tous, sinon ceux qui sont permis) }
Procedure AddMenuItems(All:Boolean);
Var
 C,T,N:Integer;
Begin
 For C:=1 to CatN do Begin
  N:=0;
  For T:=CatFirst[C]to CatLast[C]do If All or(AddParent(TplKind[T])<>NIL)Then Inc(N);
  If N>0 Then Begin
   MSubBegin(Fr(CatName[C]));
   For T:=CatFirst[C]to CatLast[C]do
    If All or(AddParent(TplKind[T])<>NIL)Then MAdd(cmAddBase+T,Fr(TplText[T]));
   MSubEnd;
  End;
 End;
End;

Procedure BuildMenu;
Begin
 MnSub:=0;
 MStart;
 MSubBegin('~Fichier');
 MAdd(cmNew,'~Nouveau');
 MSubBegin(Fr('Nouveau d''apre`s un ~mode`le'));
 MAdd(cmTplUrl,'Test d''une ~URL');
 MAdd(cmTplWeb,'Test d''un ~site Web');
 MAdd(cmTplApi,'Test d''une ~API REST');
 MSubEnd;
 MAdd(cmOpen,'~Ouvrir...'#9'Ctrl+O');
 MAdd(cmSave,'~Enregistrer'#9'Ctrl+S');
 MAdd(cmSaveAs,'Enregistrer ~sous...');
 MAdd(0,'');
 MAdd(cmImport,'~Importer un plan JMeter (JMX)...');
 MAdd(cmExport,'E~xporter au format JMeter (JMX)...');
 MAdd(0,'');
 MAdd(cmLoadJtl,Fr('Charger des re~sultats ~JTL...'));
 MAdd(cmHtml,Fr('~Rapport HTML des re~sultats...'));
 MAdd(cmViewLog,Fr('~Journal d''exe~cution'));
 MAdd(0,'');
 MAdd(cmQuit,'~Quitter'#9'F3');
 MSubEnd;
 MSubBegin('~'#144'dition');
 MSubBegin('~Ajouter');
 AddMenuItems(True);
 MSubEnd;
 MAdd(0,'');
 MAdd(cmCut,'~Couper'#9'Ctrl+X');
 MAdd(cmCopy,'C~opier'#9'Ctrl+C');
 MAdd(cmPaste,'Co~ller'#9'Ctrl+V');
 MAdd(cmDup,'~Dupliquer'#9'Ctrl+D');
 MAdd(cmDelete,'~Supprimer'#9'Suppr');
 MAdd(0,'');
 MAdd(cmUp,'~Monter'#9'Ctrl+Haut');
 MAdd(cmDown,'Desc~endre'#9'Ctrl+Bas');
 MAdd(cmToggle,Fr('Ac~tiver ou de~sactiver'#9'Ctrl+T'));
 MAdd(0,'');
 MAdd(cmExpand,Fr('Tout ~de~plier'));
 MAdd(cmCollapse,'Tout ~replier');
 MSubEnd;
 MSubBegin('~Ex'#130'cuter');
 MAdd(cmRun,Fr('~De~marrer'#9'F5'));
 MAdd(cmRunNoPause,Fr('De~marrer ~sans pauses'));
 MAdd(cmValidate,Fr('~Valider (1 unite~, 1 ite~ration)'));
 MAdd(cmStop,Fr('~Arre^ter'#9'E~chap'));
 MAdd(0,'');
 MAdd(cmClear,Fr('~Effacer les re~sultats'));
 MAdd(0,'');
 MAdd(cmCheck,Fr('~Ve~rifier le plan'));
 MSubEnd;
 MSubBegin('~Options');
 MAdd(cmOptBody,Fr('~Conserver le corps des re~ponses'));
 MAdd(cmOptNoTimers,'~Ignorer les minuteries');
 MSubEnd;
 MSubBegin('~Aide');
 MAdd(cmHelp,Fr('~Aide ge~ne~rale'#9'F1'));
 MAdd(cmFuncs,'~Fonctions et variables');
 MAdd(cmKeys,'~Touches');
 MAdd(cmCmdLine,'~Ligne de commande');
 MAdd(0,'');
 MAdd(cmAbout,'~Informations sur le produit');
 MSubEnd;
 MFinish;
 MenuH:=WinCreateMenu(Frame,LongInt(@MnTpl));
End;

Var
 CtxMenu:LongInt;

 { Menu contextuel de l'arbre }
Procedure TreeMenu(X,Y:LongInt);
Begin
 If Running Then Exit;
 MnSub:=40;
 MStart;
 MSubBegin('~Ajouter');
 AddMenuItems(False);
 MSubEnd;
 MAdd(0,'');
 If GSel<>GRoot Then Begin
  MAdd(cmCut,'~Couper');
  MAdd(cmCopy,'C~opier');
 End;
 If(GClipNode<>NIL)and(AddParent(GClipNode^.Kind)<>NIL)Then MAdd(cmPaste,'Co~ller');
 If GSel<>GRoot Then Begin
  MAdd(cmDup,'~Dupliquer');
  MAdd(cmDelete,'~Supprimer');
  MAdd(0,'');
  If GPrev(GSel)<>NIL Then MAdd(cmUp,'~Monter');
  If GSel^.Next<>NIL Then MAdd(cmDown,'Desc~endre');
  If GSel^.Off Then MAdd(cmToggle,'Ac~tiver')
               Else MAdd(cmToggle,Fr('De~sac~tiver'));
  MAdd(0,'');
 End;
 MAdd(cmRun,Fr('~De~marrer le test'));
 MFinish;
 If CtxMenu<>0 Then Dummy:=WinDestroyWindow(CtxMenu);
 CtxMenu:=WinCreateMenu(HWND_DESKTOP,LongInt(@MnTpl));
 If CtxMenu<>0 Then Dummy:=WinPopupMenu(Client,Client,CtxMenu,X,CH-1-Y,cmRun,0);
End;

Procedure UpdateTitle;
Var
 S:String;
 I:Integer;
Begin
 S:=GFileName;
 I:=Length(S);
 While(I>0)and(S[I]<>'\')do Dec(I);
 S:=Copy(S,I+1,255);
 If S=''Then S:='(sans nom)';
 SetText(Frame,'Test de charge - '+S);
End;

Procedure UpdateMenus;
Var
 T:Integer;
 Idle,Ed:Boolean;
Begin
 Idle:=Not Running;
 Ed:=Idle and(GSel<>NIL)and(GSel<>GRoot);
 MenuEnable(MenuH,cmNew,Idle);
 MenuEnable(MenuH,cmTplUrl,Idle);
 MenuEnable(MenuH,cmTplWeb,Idle);
 MenuEnable(MenuH,cmTplApi,Idle);
 MenuEnable(MenuH,cmOpen,Idle);
 MenuEnable(MenuH,cmImport,Idle);
 MenuEnable(MenuH,cmExport,Idle);
 MenuEnable(MenuH,cmLoadJtl,Idle);
 MenuEnable(MenuH,cmHtml,Idle and HaveResults);
 MenuEnable(MenuH,cmRun,Idle);
 MenuEnable(MenuH,cmRunNoPause,Idle);
 MenuEnable(MenuH,cmValidate,Idle);
 MenuEnable(MenuH,cmCheck,Idle);
 MenuEnable(MenuH,cmClear,Idle and HaveResults);
 MenuEnable(MenuH,cmStop,Running);
 MenuEnable(MenuH,cmCut,Ed);
 MenuEnable(MenuH,cmCopy,Idle and(GSel<>NIL));
 MenuEnable(MenuH,cmPaste,Idle and(GClipNode<>NIL)and(AddParent(GClipNode^.Kind)<>NIL));
 MenuEnable(MenuH,cmDup,Ed and GCanContain(GSel^.Parent,GSel^.Kind,NIL));
 MenuEnable(MenuH,cmDelete,Ed);
 MenuEnable(MenuH,cmUp,Ed and(GPrev(GSel)<>NIL));
 MenuEnable(MenuH,cmDown,Ed and(GSel^.Next<>NIL));
 MenuEnable(MenuH,cmToggle,Ed);
 For T:=1 to MaxTpl do MenuEnable(MenuH,cmAddBase+T,Idle and(AddParent(TplKind[T])<>NIL));
 MenuCheck(MenuH,cmOptBody,OptKeepBody);
 MenuCheck(MenuH,cmOptNoTimers,OptNoTimers);
End;

{ --- Aide ---------------------------------------------------------------- }

Procedure HelpGeneral;
Begin
 ViewClear;
 ViewAdd(Fr('TEST DE CHARGE (PMETER '+PMeterVersion+' pour OS2-Zero)'));
 ViewAdd('');
 ViewP(Fr('La fene^tre pre~sente a` gauche l''arbre du plan de test et a` droite les proprie~te~s de '));
 ViewP(Fr('l''e~le~ment choisi. Comme dans Apache JMeter, le plan contient des groupes d''unite~s '));
 ViewP(Fr('(utilisateurs virtuels) qui exe~cutent des e~chantillonneurs : reque^tes HTTP ou HTTPS, TCP, DNS, '));
 ViewP(Fr('acce`s a` un fichier, exe~cution d''un programme, pauses.'));
 ViewEndP;
 ViewP(Fr('Les contro^leurs logiques (transaction, boucle, Si, Tant que, une seule fois, simple) '));
 ViewP(Fr('organisent les e~chantillonneurs. Les e~le~ments de configuration (en-te^tes, te~moins, valeurs '));
 ViewP(Fr('par de~faut, variables, source CSV), les minuteries, les assertions et les extracteurs '));
 ViewP(Fr('comple`tent le plan.'));
 ViewEndP;
 ViewAdd('');
 ViewP(Fr('Ajouter un e~le~ment : menu E~dition > Ajouter, ou clic droit sur l''arbre. Seuls les '));
 ViewP(Fr('e~le~ments permis a` l''endroit choisi sont propose~s (par exemple une assertion dans une '));
 ViewP(Fr('reque^te). Couper, copier, coller, dupliquer, monter, descendre, activer ou de~sactiver : '));
 ViewP(Fr('menu E~dition ou clic droit.'));
 ViewEndP;
 ViewAdd('');
 ViewP(Fr('Exe~cution : F5 (menu Exe~cuter > De~marrer). Le test tourne dans un fil se~pare~ : '));
 ViewP(Fr('la souris et le bureau restent libres. Les re~cepteurs (rapport de synthe`se, rapport '));
 ViewP(Fr('agre~ge~, arbre de re~sultats, graphique) se mettent a` jour pendant le test. E~chap '));
 ViewP(Fr('arre^te le test ; une seconde fois, l''interrompt aussito^t.'));
 ViewEndP;
 ViewAdd('');
 ViewP(Fr('Fichiers : les plans sont enregistre~s au format texte PMT ; les plans JMeter (.JMX) '));
 ViewP(Fr('peuvent e^tre importe~s ou exporte~s. Le CD-ROM (C:) est en lecture seule : enregistrez '));
 ViewP(Fr('les plans et les re~sultats sur un disque inscriptible (D: par exemple). Les fichiers '));
 ViewP(Fr('indique~s sans chemin vont dans le re~pertoire temporaire ('+GTempDir+').'));
 ViewEndP;
 ViewAdd('');
 ViewP(Fr('Re~seau : TCPIP32.DLL (sockets non bloquantes, connexion bloquante, 48 unite~s au plus, 96 sockets pour '));
 ViewP(Fr('tout le syste`me). HTTPS passe par TLS32.DLL, qui ne ge`re qu''une connexion a` la fois : '));
 ViewP(Fr('les reque^tes HTTPS sont faites l''une apre`s l''autre, sans connexion persistante.'));
 ViewEndP;
 ViewAdd('');
 ViewP(Fr('Ligne de commande : PMETER plan.pmt ouvre un plan ; PMETER /TEST plan.pmt '));
 ViewP(Fr('(ou /TEST /URL:adresse /THREADS:n /COUNT:n) exe~cute le test sans fene^tre et e~crit le '));
 ViewP(Fr('re~sume~ sur le port se~rie COM1. Voir Aide > Ligne de commande.'));
 ViewEndP;
 ViewShow(Fr('Aide ge~ne~rale'));
End;

Procedure HelpFuncs;
Var
 I:Integer;
 S:String;
Begin
 ViewClear;
 ViewAdd(Fr('Les fonctions et variables ${...} sont remplace~es a` l''exe~cution dans les URL, '+
  'les corps, les en-te^tes, les conditions et les noms.'));
 ViewAdd('');
 For I:=1 to MaxFuncs do If I<>11 Then Begin
  S:=FuncText[I];
  While Length(S)<26 do S:=S+' ';
  ViewAdd(S+Fr(FuncDesc[I]));
 End;
 ViewAdd('');
 ViewAdd(Fr('Les extracteurs (bornes, expression re~gulie`re, JSON, en-te^te) de~finissent des '+
  'variables reprises ensuite par ${nom}. Les sources CSV de~finissent une variable par colonne.'));
 ViewShow('Fonctions et variables');
End;

Procedure HelpKeys;
Begin
 ViewClear;
 ViewAdd(Fr('TOUCHES'));
 ViewAdd('');
 ViewAdd(Fr('F1                 Aide ge~ne~rale'));
 ViewAdd(Fr('F3                 Quitter'));
 ViewAdd(Fr('F5                 De~marrer le test'));
 ViewAdd(Fr('E~chap              Arre^ter le test (deux fois : interrompre)'));
 ViewAdd(Fr('Ctrl+N, O, S       Nouveau, ouvrir, enregistrer'));
 ViewAdd(Fr('Ctrl+X, C, V, D    Couper, copier, coller, dupliquer (arbre)'));
 ViewAdd(Fr('Ctrl+T             Activer ou de~sactiver l''e~le~ment'));
 ViewAdd(Fr('Ctrl+Haut/Bas      Monter ou descendre l''e~le~ment'));
 ViewAdd(Fr('Suppr              Supprimer l''e~le~ment'));
 ViewAdd(Fr('Haut, Bas, Pg.Pre~c., Pg.Suiv., Origine, Fin : choisir dans l''arbre'));
 ViewAdd(Fr('Gauche, Droite     Replier ou de~plier'));
 ViewAdd(Fr('Clic droit         Menu contextuel de l''arbre'));
 ViewAdd(Fr('Molette            De~filer l''arbre ou la vue sous la souris'));
 ViewShow('Touches');
End;

Procedure HelpCmdLine;
Begin
 CapBegin;
 ShowHelp;
 CapEnd;
 CapShow('Ligne de commande');
End;

Procedure About;
Begin
 MClr;
 MAddS(Fr('Test de charge (PMETER ')+PMeterVersion+Fr(') pour OS2-Zero')+#10#10);
 MAddS(Fr('Tests de charge et de performance a` la manie`re d''Apache JMeter : plans PMT et JMX, '+
  'reque^tes HTTP/HTTPS, TCP, DNS, fichiers et programmes, assertions, extracteurs, rapports '+
  'et tableau de bord HTML.')+#10#10);
 MAddS(Fr('Portage pour Presentation Manager du PMETER de DEV-COOLS.')+#10);
 MAddS('Gladir.com - www.gladir.com/os2-0'+#10#10);
 MAddS(Fr('Re~sultats en me~moire : ')+IStr(Total.Count)+Fr(' e~chantillon(s).'));
 MShow(Fr('Informations sur le produit'),MB_OK or MB_INFORMATION);
End;

{ --- Commandes ------------------------------------------------------------ }

Procedure NewPlan(K:Integer);
Begin
 If Running Then Exit;
 If Not ConfirmSave Then Exit;
 SetRoot(GTplPlan(K));
 ExpandAll(True);
 GFileName:='';
 GStatus:='';
 UpdateTitle;
 ShowStatus;
End;

Procedure ListenerCsv;
Var
 S:String;
Begin
 If Not HaveResults Then Exit;
 S:=GTempDir+'AGREGE.CSV';
 If Not FileDlg(True,Fr('Enregistrer le rapport (CSV)'),'*.CSV',S)Then Exit;
 If WriteAggregateCsv(S)and FileReadable(S)Then SetStatus(Fr('Rapport enregistre~ : ')+S)
                                         Else GError(Fr('Impossible d''e~crire ')+S);
End;

Procedure Command(Id:LongInt);
Var
 S:String;
Begin
 If(Id>cmAddBase)and(Id<=cmAddBase+MaxTpl)Then Begin
  If Not Running Then InsertNode(GFromTpl(Id-cmAddBase));
  Exit;
 End;
 Case Id of
  cmNew:NewPlan(0);
  cmTplUrl:NewPlan(1);
  cmTplWeb:NewPlan(2);
  cmTplApi:NewPlan(3);
  cmOpen,cmImport:If Not Running and ConfirmSave Then Begin
   If GFileName<>''Then S:=GFileName
                   Else S:=GTempDir;
   If Id=cmImport Then Begin
    If FileDlg(False,Fr('Importer un plan JMeter'),'*.JMX',S)Then OpenFile(S);
   End
    Else
   If FileDlg(False,Fr('Ouvrir un plan de test'),'*.PMT;*.JMX',S)Then OpenFile(S);
  End;
  cmSave:Save(False);
  cmSaveAs:Save(True);
  cmExport:If Not Running Then Begin
   S:=GFileName;
   If S=''Then S:=GTempDir+'PLAN.JMX'
          Else If ExtOf(S)='PMT'Then S:=Copy(S,1,Length(S)-3)+'JMX';
   If FileDlg(True,Fr('Exporter au format JMeter'),'*.JMX',S)Then Begin
    If ExtOf(S)<>'JMX'Then S:=S+'.JMX';
    SaveTo(S);
   End;
  End;
  cmLoadJtl:If Not Running Then Begin
   S:=GTempDir;
   If FileDlg(False,Fr('Charger des re~sultats JTL'),'*.JTL;*.CSV',S)Then Begin
    CapBegin;
    If LoadJtl(S)Then Begin
     CapEnd;
     SetStatus(Fr('Re~sultats charge~s : ')+S);
     UpdateMenus;
     ShowPanel;
    End
     Else
    Begin
     CapEnd;
     CapShow(Fr('Chargement des re~sultats'));
    End;
   End;
  End;
  cmHtml,cmLstHtml:If Not Running and HaveResults Then Begin
   S:='';
   If(Id=cmLstHtml)and(FormNode<>NIL)Then S:=GGet(FormNode,'FILE');
   If S=''Then Begin
    S:=GTempDir+'RAPPORT.HTM';
    If Not FileDlg(True,Fr('Rapport HTML'),'*.HTM;*.HTML',S)Then Exit;
   End;
   If HtmlReport(S)and FileReadable(S)Then GInfo(Fr('Tableau de bord HTML e~crit dans ')+S+'.')
                                      Else GError(Fr('Impossible d''e~crire ')+S);
  End
   Else
  If Not HaveResults Then GInfo(Fr('Aucun re~sultat : de~marrez d''abord le test.'));
  cmViewLog:Begin
   Flush(Cons);
   ViewClear;
   ViewFile(GLogPath);
   ViewShow(Fr('Journal d''exe~cution'));
  End;
  cmQuit:Dummy:=WinPostMsg(Client,WM_CLOSE,0,0);
  cmCut:If Not Running and(GSel<>GRoot)Then Begin
   CopyNode;
   DeleteNode(False);
  End;
  cmCopy:CopyNode;
  cmPaste:If Not Running and(GClipNode<>NIL)Then InsertNode(GClone(GClipNode));
  cmDup:If Not Running Then DupNode;
  cmDelete:If Not Running Then DeleteNode(True);
  cmUp:If Not Running Then MoveNode(-1);
  cmDown:If Not Running Then MoveNode(1);
  cmToggle:If Not Running Then ToggleNode;
  cmExpand:ExpandAll(True);
  cmCollapse:ExpandAll(False);
  cmRun:GRun(0);
  cmRunNoPause:GRun(1);
  cmValidate:GRun(2);
  cmStop:GStop;
  cmClear:ClearRes;
  cmCheck:If Not Running Then GCompile(GRoot,True);
  cmOptBody:Begin
   OptKeepBody:=Not OptKeepBody;
   UpdateMenus;
   If FormNode<>NIL Then ShowForm(FormNode);
  End;
  cmOptNoTimers:Begin
   OptNoTimers:=Not OptNoTimers;
   UpdateMenus;
  End;
  cmHelp:HelpGeneral;
  cmFuncs:HelpFuncs;
  cmKeys:HelpKeys;
  cmCmdLine:HelpCmdLine;
  cmAbout:About;
  cmLstCsv:ListenerCsv;
  cmLstView:If FormNode<>NIL Then Begin
   S:=GGet(FormNode,'FILE');
   ViewClear;
   If(S='')or Not ViewFile(S)Then GError('Fichier introuvable : '+S)
                             Else ViewShow(S);
  End;
 End;
End;

{ --- Changements dans les controles du panneau ---------------------------- }

Procedure FieldSet(I:Integer;Const V:String);
Begin
 If FormNode=NIL Then Exit;
 If GHas(FormNode,Flds[I].Key)and(GGet(FormNode,Flds[I].Key)=V)Then Exit;
 GSet(FormNode,Flds[I].Key,V);
 SetModified;
 ShowTree;
End;

 { Retrouve l'element de la liste multiligne choisi }
Function MemoSel(I:Integer):LongInt;
Begin
 MemoSel:=WinSendMsg(Flds[I].HMain,LM_QUERYSELECTION,-1,0);
End;

Procedure MemoCmd(I,Sub:Integer);
Var
 S:String;
 K,J:LongInt;
Begin
 S:=Trim(WinText(Flds[I].HEdit));
 MemoLoad(I);
 K:=MemoSel(I);
 Case Sub of
  2:Begin
   If(S='')or(MemoN>=250)Then Exit;
   Inc(MemoN);
   MemoL[MemoN]:=S;
   K:=MemoN-1;
  End;
  3:Begin
   If(K<0)or(K>=MemoN)or(S='')Then Exit;
   MemoL[K+1]:=S;
  End;
  4:Begin
   If(K<0)or(K>=MemoN)Then Exit;
   For J:=K+1 to MemoN-1 do MemoL[J]:=MemoL[J+1];
   Dec(MemoN);
   If K>=MemoN Then K:=MemoN-1;
  End;
 End;
 MemoStore(I);
 Filling:=True;
 MemoFill(I);
 If K>=0 Then Dummy:=WinSendMsg(Flds[I].HMain,LM_SELECTITEM,K,1);
 If Sub<>3 Then SetText(Flds[I].HEdit,'');
 Filling:=False;
 SetModified;
 ShowTree;
End;

Procedure FieldControl(Id,Code:LongInt);
Var
 I,Sub,K:LongInt;
 V:String;
Begin
 If Filling or(FormNode=NIL)Then Exit;
 I:=(Id-FldIdBase)div 8;
 Sub:=(Id-FldIdBase)mod 8;
 If(I<1)or(I>FldN)Then Exit;
 With Flds[I] do Case Kind of
  fkText,fkNum,fkFile:If(Sub=0)and(Code=EN_CHANGE)Then FieldSet(I,WinText(HMain));
  fkCheck:If(Sub=0)and(Code=BN_CLICKED)Then Begin
   If Key=''Then Begin
    OptKeepBody:=WinSendMsg(HMain,BM_QUERYCHECK,0,0)<>0;
    UpdateMenus;
   End
    Else
   FieldSet(I,BoolStr(WinSendMsg(HMain,BM_QUERYCHECK,0,0)<>0));
  End;
  fkInf:If(Sub=0)and(Code=BN_CLICKED)Then Begin
   If WinSendMsg(HMain,BM_QUERYCHECK,0,0)<>0 Then FieldSet(I,'INFINITE')
                                             Else FieldSet(I,'1');
    { Le champ de saisie de la meme cle suit }
   For K:=1 to FldN do If(K<>I)and(Flds[K].Key=Key)and(Flds[K].HMain<>0)Then FillField(K);
  End;
  fkCombo:If(Sub=0)and(Code=CBN_LBSELECT)Then Begin
   K:=WinSendMsg(HMain,LM_QUERYSELECTION,-1,0);
   If(K>=0)and(K<NOpt)Then Begin
    V:=OptV[K+1];
    If Key='*CHART'Then Begin
     ChartKind:=StrToLong(V,1);
     ShowView;
    End
     Else
    Begin
     FieldSet(I,V);
     If(Key='TYPE')or(Key='TIMER')Then Dummy:=WinPostMsg(Client,WM_REBUILD,0,0);
    End;
   End;
  End;
  fkMemo:If(Sub=0)and((Code=LN_SELECT)or(Code=LN_ENTER))Then Begin
   K:=MemoSel(I);
   MemoLoad(I);
   If(K>=0)and(K<MemoN)Then SetText(HEdit,MemoL[K+1]);
  End;
 End;
End;

 { Bouton d'un champ (WM_COMMAND) }
Procedure FieldButton(Id:LongInt);
Var
 I,Sub:LongInt;
 S:String;
Begin
 I:=(Id-FldIdBase)div 8;
 Sub:=(Id-FldIdBase)mod 8;
 If(I<1)or(I>FldN)Then Exit;
 With Flds[I] do Case Kind of
  fkButton:Command(StrToLong(Opts,0));
  fkMemo:If Not Running and(Sub in[2,3,4])Then MemoCmd(I,Sub);
  fkFile:If Sub=5 Then Begin
   S:=GGet(FormNode,Key);
   If(S='')or(Pos('\',S)=0)Then S:=GTempDir+S;
   If FileDlg(FormNode^.Kind=nkListener,Lbl,Opts,S)Then Begin
    SetText(HMain,S);
    FieldSet(I,S);
   End;
  End;
 End;
End;

{ --- Souris et clavier dans l'arbre --------------------------------------- }

Function TreeHitRow(Y:LongInt):LongInt;
Begin
 TreeHitRow:=GTreeTop+(Y-TY1-2)div RowH;
End;

Procedure TreeScroll(D:LongInt);
Begin
 GTreeTop:=GTreeTop+D;
 ShowTree;
End;

Procedure TreeClick(X,Y:LongInt;Dbl:Boolean);
Var
 I,H,BX:LongInt;
 N:PGNode;
Begin
 If X>=TX2-16 Then Begin
  H:=ScrollHit(TY1+1,TY2-1,Y,GTreeTop-1,TreeRows,GVisN);
  If Abs(H)=1 Then TreeScroll(H) Else
  If Abs(H)=2 Then TreeScroll((H div 2)*TreeRows);
  Exit;
 End;
 I:=TreeHitRow(Y);
 If(I<1)or(I>GVisN)Then Exit;
 N:=GVis[I];
 BX:=TX1+4+GVisD[I]*12;
 If(N^.First<>NIL)and((Dbl)or((X>=BX-1)and(X<=BX+9)))Then Begin
  N^.Open:=Not N^.Open;
  If N<>GSel Then SelectNode(N)
             Else ShowTree;
  Exit;
 End;
 If N<>GSel Then SelectNode(N);
End;

Procedure TreeKey(Vk:LongInt);
Var
 I:LongInt;
Begin
 BuildVis;
 I:=VisIndex(GSel);
 Case Vk of
  VK_UP:Dec(I);
  VK_DOWN:Inc(I);
  VK_PAGEUP:I:=I-TreeRows+1;
  VK_PAGEDOWN:I:=I+TreeRows-1;
  VK_HOME:I:=1;
  VK_END:I:=GVisN;
  VK_LEFT:If(GSel<>NIL)and GSel^.Open and(GSel^.First<>NIL)Then Begin
   GSel^.Open:=False;
   ShowTree;
   Exit;
  End
   Else
  If(GSel<>NIL)and(GSel^.Parent<>NIL)Then I:=VisIndex(GSel^.Parent);
  VK_RIGHT:If(GSel<>NIL)and Not GSel^.Open and(GSel^.First<>NIL)Then Begin
   GSel^.Open:=True;
   ShowTree;
   Exit;
  End;
 End;
 If I<1 Then I:=1;
 If I>GVisN Then I:=GVisN;
 If(I>=1)and(GVis[I]<>GSel)Then SelectNode(GVis[I]);
End;

Function KeyChar(Mp1,Mp2:LongInt):Boolean;
Var
 Fl,Vk,Ch:LongInt;
Begin
 KeyChar:=True;
 Fl:=Lo16(Mp1);
 Vk:=Hi16(Mp2);
 Ch:=Lo16(Mp2);
 If(Fl and KC_KEYUP)<>0 Then Begin
  KeyChar:=False;
  Exit;
 End;
 If(Fl and KC_VIRTUALKEY)<>0 Then Begin
  Case Vk of
   VK_ESC:Begin
    GStop;
    Exit;
   End;
   VK_F1:Begin
    HelpGeneral;
    Exit;
   End;
   VK_F3:Begin
    Dummy:=WinPostMsg(Client,WM_CLOSE,0,0);
    Exit;
   End;
   VK_F5:Begin
    GRun(0);
    Exit;
   End;
   VK_DELETE:Begin
    Command(cmDelete);
    Exit;
   End;
   VK_UP,VK_DOWN:If(Fl and KC_CTRL)<>0 Then Begin
    If Vk=VK_UP Then Command(cmUp)
                Else Command(cmDown);
    Exit;
   End;
  End;
  If Vk in[VK_UP,VK_DOWN,VK_PAGEUP,VK_PAGEDOWN,VK_HOME,VK_END,VK_LEFT,VK_RIGHT]Then Begin
   TreeKey(Vk);
   Exit;
  End;
 End;
 If((Fl and KC_CTRL)<>0)and(Ch>0)Then Begin
  Ch:=Ch and 255;
  If(Ch>=1)and(Ch<=26)Then Ch:=Ch+64;
  Case UpCase(Chr(Ch))of
   'N':Command(cmNew);
   'O':Command(cmOpen);
   'S':Command(cmSave);
   'X':Command(cmCut);
   'C':Command(cmCopy);
   'V':Command(cmPaste);
   'D':Command(cmDup);
   'T':Command(cmToggle);
   Else KeyChar:=False;
  End;
  Exit;
 End;
 KeyChar:=False;
End;

{ --- Procedure de la fenetre principale ---------------------------------- }

Procedure CloseMain;
Var
 K:LongInt;
Begin
 If Running Then Begin
  If Not GAsk(Fr('Un test est en cours. L''arre^ter et quitter ?'))Then Exit;
  StopSignal:=2;
  K:=0;
  While(RunState=1)and(K<200)do Begin
   DosSleep(50);
   Inc(K);
  End;
  Running:=False;
 End;
 If Not ConfirmSave Then Exit;
 Dummy:=WinPostMsg(Client,WM_QUIT,0,0);
End;

Function MainProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 X,Y,Id:LongInt;
Begin
 MainProc:=0;
 Case Msg of
  WM_PAINT:PaintClient(H);
  WM_TIMER:If Lo16(Mp1)=1 Then TimerTick;
  WM_COMMAND:Begin
   Id:=Lo16(Mp1);
   If Id>=FldIdBase Then FieldButton(Id)
                    Else Command(Id);
  End;
  WM_CONTROL:FieldControl(Lo16(Mp1),Hi16(Mp1));
  WM_REBUILD:If FormNode<>NIL Then Begin
   ShowForm(FormNode);
   ShowTree;
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK:Begin
   X:=SLo(Mp1);
   Y:=CH-1-SHi(Mp1);
   MouseX:=X;
   MouseY:=Y;
   If(X>=TX1)and(X<=TX2)and(Y>=TY1)and(Y<=TY2)Then Begin
    Dummy:=WinSetFocus(HWND_DESKTOP,Client);
    TreeClick(X,Y,Msg=WM_BUTTON1DBLCLK);
   End
    Else
   ViewClick(X,Y,Msg=WM_BUTTON1DBLCLK);
   MainProc:=1;
  End;
  WM_BUTTON2DOWN:Begin
   X:=SLo(Mp1);
   Y:=CH-1-SHi(Mp1);
   If(X>=TX1)and(X<TX2-16)and(Y>=TY1)and(Y<=TY2)Then Begin
    Dummy:=WinSetFocus(HWND_DESKTOP,Client);
    Id:=TreeHitRow(Y);
    If(Id>=1)and(Id<=GVisN)and(GVis[Id]<>GSel)Then SelectNode(GVis[Id]);
    TreeMenu(X,Y);
   End;
   MainProc:=1;
  End;
  WM_MOUSEMOVE:Begin
   MouseX:=SLo(Mp1);
   MouseY:=CH-1-SHi(Mp1);
   MainProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_VSCROLL:Begin
   Case Hi16(Mp2)of
    1:Id:=-1;
    2:Id:=1;
    3:Id:=-5;
    4:Id:=5;
    Else Id:=0;
   End;
   If Id<>0 Then Begin
    If(MouseX>=TX1)and(MouseX<=TX2)Then TreeScroll(Id)
                                   Else ViewScroll(Id);
   End;
  End;
  WM_CHAR:If Not KeyChar(Mp1,Mp2)Then MainProc:=WinDefWindowProc(H,Msg,Mp1,Mp2)
                                 Else MainProc:=1;
  WM_CLOSE:CloseMain;
  Else MainProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

 { Interface graphique }
Procedure GuiMain(Const FileName:String);
Var
 Fl,Fw,Fh,Sw,Sh:LongInt;
 Rc:Array[0..3] of LongInt;
Begin
 GuiActive:=True;
 ChartKind:=1;
 ResTab:=1;
 TblTop:=1;
 TblCol:=0;
 Hab:=WinInitialize(0);
 Hmq:=WinCreateMsgQueue(Hab,64);
 If Not InitImage Then Exit;
 Dummy:=WinRegisterClass(Hab,Z('PMeterMain'),LongInt(@MainProc),0,0);
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_MINBUTTON or FCF_DLGBORDER or FCF_TASKLIST;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),Z('PMeterMain'),Z2('Test de charge'),0,0,0,
                           LongInt(@Client));
 If Frame=0 Then Exit;
 BuildMenu;
 Rc[0]:=0;
 Rc[1]:=0;
 Rc[2]:=CW;
 Rc[3]:=CH;
 Dummy:=WinCalcFrameRect(Frame,LongInt(@Rc),0);
 Fw:=Rc[2]-Rc[0];
 Fh:=Rc[3]-Rc[1];
 Sw:=WinQuerySysValue(HWND_DESKTOP,SV_CXSCREEN);
 Sh:=WinQuerySysValue(HWND_DESKTOP,SV_CYSCREEN);
 Rc[0]:=(Sw-Fw)div 2;
 Rc[1]:=(Sh-Fh)div 2;
 If Rc[0]<0 Then Rc[0]:=0;
 If Rc[1]<0 Then Rc[1]:=Sh-Fh;
 Dummy:=WinSetWindowPos(Frame,HWND_TOP,Rc[0],Rc[1],Fw,Fh,SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or
                        SWP_ACTIVATE);
 FbBar(0,0,CW-1,CH-1,cGray);
 GRoot:=NIL;
 If FileName<>''Then OpenFile(FileName);
 If GRoot=NIL Then Begin
  SetRoot(GTplPlan(0));
  GFileName:='';
 End;
 UpdateTitle;
 DrawTree;
 DrawStatus;
 Dummy:=WinInvalidateRect(Client,0,1);
 Dummy:=WinStartTimer(Hab,Client,1,250);
 Dummy:=WinSetFocus(HWND_DESKTOP,Client);
 While WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)<>0 do Dummy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
 Dummy:=WinDestroyWindow(Frame);
End;


{ ====================================================================
  Mode /TEST : execution sans fenetre (ligne de commande du PMETER
  d'origine), sortie recopiee sur le port serie COM1
  ==================================================================== }

Procedure ComPut(C:LongInt);
Begin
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

Procedure ComLine(Const S:String);
Var
 I:Integer;
Begin
 For I:=1 to Length(S)do ComPut(Ord(S[I]));
 ComPut(13);
 ComPut(10);
End;

 { Recopie un fichier texte sur COM1 }
Procedure ComFile(Const Name:String);
Var
 F:Text;
 S:String;
Begin
 Assign(F,Name);
 {$I-}Reset(F);{$I+}
 If IOResult<>0 Then Begin
  ComLine('PMETER : journal illisible ('+Name+')');
  Exit;
 End;
 While Not EOF(F)do Begin
  ReadLn(F,S);
  ComLine(S);
 End;
 Close(F);
End;

Var
 CliI:Integer;
 CliValue:String;
 MainDir:String;

 { Nom de fichier relatif au repertoire de depart (le programme se place
   ensuite dans le repertoire temporaire) }
Function AbsPath(Const S:String):String;
Begin
 If(S<>'')and(Pos(':',S)=0)and(S[1]<>'')Then AbsPath:=UpStr(MainDir+S)
                                          Else AbsPath:=S;
End;

Function NextValue:String;
Begin
 If CliValue<>''Then NextValue:=CliValue
  Else
 Begin
  Inc(CliI);
  NextValue:=ParamStr(CliI);
 End;
End;

 { Programme principal du PMETER d'origine (sans interface) ; rend le
   code de sortie }
Function CliMain:Integer;
Var
 ExitCode_:Integer;
 Param,Key,Value,PlanArg,ReportArg,SaveArg,ExportArg,SampleArg:String;
 CheckOnly,WantHtml,BadParam,Dash:Boolean;
 P:Integer;
Begin
 CliMain:=1;
 PlanArg:='';
 ReportArg:='';
 SaveArg:='';
 ExportArg:='';
 SampleArg:='';
 CheckOnly:=False;
 WantHtml:=False;
 BadParam:=False;
 ExitCode_:=0;
 CliI:=1;
 While CliI<=ParamCount do Begin
  Param:=ParamStr(CliI);
  If UpStr(Param)='/TEST'Then Begin
   Inc(CliI);
   Continue;
  End;
  If(Length(Param)>1)and(Param[1]in['/','-'])Then Begin
   Dash:=(Param[1]='-')and(Param[2]<>'-');
   Delete(Param,1,1);
   If(Param<>'')and(Param[1]='-')Then Delete(Param,1,1);
   P:=Pos(':',Param);
   If(Pos('=',Param)>0)and((P=0)or(Pos('=',Param)<P))Then P:=Pos('=',Param);
   If P>0 Then Begin
    Key:=Copy(Param,1,P-1);
    Value:=Copy(Param,P+1,255);
   End
    Else
   Begin
    Key:=Param;
    Value:='';
   End;
   CliValue:=Value;
   If Dash and(Key='n')Then Begin End Else
   If Dash and(Key='t')Then PlanArg:=AbsPath(NextValue) Else
   If Dash and(Key='l')Then JtlName:=NextValue Else
   If Dash and(Key='j')Then LogName:=NextValue Else
   If Dash and(Key='e')Then WantHtml:=True Else
   If Dash and(Key='o')Then HtmlName:=NextValue Else
   If Dash and(Key='g')Then ReportArg:=NextValue Else
   If Dash and(Copy(Key,1,1)='J')and(Length(Key)>1)Then
    AddItem(VarOverrides,0,Copy(Key,2,255),Value,'','',0)
    Else
   Begin
    Key:=UpStr(Key);
    If(Key='?')or(Key='HELP')Then Begin
     ShowHelp;
     CliMain:=0;
     Exit;
    End
     Else
    If(Key='PLAN')or(Key='TESTPLAN')Then PlanArg:=AbsPath(NextValue) Else
    If Key='URL'Then AddItem(QTargets,1,NextValue,'','','',0) Else
    If(Key='FILE')or(Key='FICHIER')Then AddItem(QTargets,2,NextValue,'','','',0) Else
    If Key='EXEC'Then AddItem(QTargets,3,NextValue,'','','',0) Else
    If(Key='PARAMS')or(Key='ARGS')Then QExecParams:=NextValue Else
    If(Key='COUNT')or(Key='LOOPS')Then Begin
     QCount:=StrToLong(NextValue,-1);
     If QCount<=0 Then Begin
      WriteLn(Cons,'La valeur du compteur doit etre superieure a 0.');
      Exit;
     End;
     OvLoops:=QCount;
    End
     Else
    If(Key='THREADS')or(Key='USERS')Then Begin
     QThreads:=StrToLong(NextValue,1);
     If QThreads<1 Then QThreads:=1;
     OvThreads:=QThreads;
    End
     Else
    If Key='RAMPUP'Then Begin
     QRampUp:=StrToLong(NextValue,0);
     OvRampUp:=QRampUp;
    End
     Else
    If Key='DURATION'Then Begin
     QDuration:=StrToLong(NextValue,0);
     OvDuration:=QDuration;
    End
     Else
    If Key='THINK'Then QThink:=StrToLong(NextValue,0) Else
    If Key='METHOD'Then QMethod:=UpStr(Copy(NextValue,1,12)) Else
    If(Key='DATA')or(Key='BODY')Then QData:=NextValue Else
    If Key='HEADER'Then AddItem(QHeaders,ikHeader,NextValue,'','','',0) Else
    If Key='ASSERT'Then QAssert:=NextValue Else
    If Key='CONTAINS'Then QContains:=NextValue Else
    If Key='TIMEOUT'Then Begin
     QTimeout:=StrToLong(NextValue,0);
     If QTimeout>0 Then DefTimeout:=QTimeout;
    End
     Else
    If Key='PROXY'Then ParseHostPort(NextValue,ProxyHost,ProxyPort,8080) Else
    If Key='VAR'Then Begin
     SplitAt(NextValue,'=',Key,Value);
     AddItem(VarOverrides,0,Trim(Key),Value,'','',0);
    End
     Else
    If Key='NOKEEPALIVE'Then UseKeepAlive:=False Else
    If Key='SEED'Then RandSeed:=StrToLong(NextValue,0) Else
    If Key='JTL'Then JtlName:=NextValue Else
    If Key='LOG'Then LogName:=NextValue Else
    If Key='HTML'Then HtmlName:=NextValue Else
    If Key='CSV'Then CsvName:=NextValue Else
    If Key='SUMMARY'Then SummaryInterval:=StrToLong(NextValue,5) Else
    If Key='VERBOSE'Then Verbose:=True Else
    If Key='QUIET'Then Quiet:=True Else
    If Key='NOCHART'Then NoChart:=True Else
    If Key='MAXERROR'Then MaxErrPct:=StrToRealDef(NextValue,-1) Else
    If Key='MAXAVG'Then MaxAvgMs:=StrToRealDef(NextValue,-1) Else
    If Key='CHECK'Then CheckOnly:=True Else
    If Key='SAVE'Then SaveArg:=NextValue Else
    If Key='EXPORT'Then ExportArg:=NextValue Else
    If Key='SAMPLE'Then SampleArg:=NextValue Else
    If Key='REPORT'Then ReportArg:=AbsPath(NextValue) Else
    If Key='APDEX'Then Begin
     Value:=NextValue;
     ApdexT:=StrToLong(FieldOf(Value,',',1),500);
     ApdexF:=StrToLong(FieldOf(Value,',',2),ApdexT*3);
    End
     Else
    Begin
     WriteLn(Cons,'Parametre inconnu : ',ParamStr(CliI));
     BadParam:=True;
    End;
   End;
  End
   Else
  If(PlanArg='')and((UpStr(Copy(Param,Length(Param)-3,4))='.PMT')or
                    (UpStr(Copy(Param,Length(Param)-3,4))='.JMX'))Then PlanArg:=AbsPath(Param)
   Else
  Begin
   WriteLn(Cons,'Parametre inconnu : ',Param);
   BadParam:=True;
  End;
  Inc(CliI);
 End;
 If BadParam Then Begin
  WriteLn(Cons,'Utilisez PMETER /TEST /? pour obtenir de l''aide.');
  Exit;
 End;
 If WantHtml and(HtmlName='')Then HtmlName:='rapport.htm';
 If SampleArg<>''Then Begin
  If WriteSamplePlan(SampleArg)Then WriteLn(Cons,'Plan d''exemple ecrit dans ',SampleArg)
                               Else WriteLn(Cons,'Impossible de creer ',SampleArg);
  If(PlanArg='')and(QTargets=NIL)and(ReportArg='')Then Begin
   CliMain:=0;
   Exit;
  End;
 End;
  { Rapport a partir d'un fichier JTL existant }
 If ReportArg<>''Then Begin
  JtlName:='';
  If Not LoadJtl(ReportArg)Then Exit;
  ProduceOutputs;
  CheckCriteria(ExitCode_);
  CliMain:=ExitCode_;
  Exit;
 End;
  { Construction du plan }
 If PlanArg<>''Then Begin
  If Not LoadPlan(PlanArg)Then Exit;
 End
  Else
 If QTargets<>NIL Then Begin
  OvThreads:=0;
  OvLoops:=0;
  OvRampUp:=-1;
  OvDuration:=0;
  If(QCount<=0)and(QDuration=0)Then Begin
   If QTargets^.Kind in[2,3]Then Begin
    WriteLn(Cons,'Le parametre /COUNT est requis.');
    Exit;
   End;
   QCount:=1;
  End;
  BuildQuickPlan;
 End
  Else
 Begin
  WriteLn(Cons,'Parametre requis : plan.pmt, /PLAN, /URL, /FILE, /EXEC ou /REPORT (PMETER /TEST /? pour l''aide).');
  Exit;
 End;
 ApplyVarOverrides;
 If CheckOnly Then Begin
  PrintPlan;
  WriteLn(Cons);
  If ValidatePlan=0 Then WriteLn(Cons,'Le plan de test est valide.')
                    Else ExitCode_:=1;
 End;
 If SaveArg<>''Then Begin
  If SavePlanPMT(SaveArg)Then WriteLn(Cons,'Plan enregistre dans ',SaveArg);
 End;
 If ExportArg<>''Then Begin
  If ExportJMX(ExportArg)Then WriteLn(Cons,'Plan exporte au format JMeter dans ',ExportArg);
 End;
 If CheckOnly or(((SaveArg<>'')or(ExportArg<>''))and(JtlName='')and(HtmlName=''))Then Begin
  CliMain:=ExitCode_;
  Exit;
 End;
 If Not RunTest Then Exit;
 ProduceOutputs;
 CheckCriteria(ExitCode_);
 CliMain:=ExitCode_;
End;

{ ====================================================================
  Programme principal
  ==================================================================== }

Var
 MainI,MainCode:Integer;
 TestMode:Boolean;
 MainPlan:String;

BEGIN
 StepCount:=0;
 GroupCount:=0;
 CsvList:=NIL;
 GlobalHeaders:=NIL;
 Listeners:=NIL;
 LastItem:=NIL;
 IgnoreTimers:=False;
 ForceBody:=False;
 VarCount:=0;
 PlanLoaded:=False;
 VUCount:=0;
 FillChar(Blocks,SizeOf(Blocks),0);
 FillChar(VUs,SizeOf(VUs),0);
 Hist:=NIL;
 RecvTmp:=NIL;
 SampleCount:=0;
 StopSignal:=0;
 GlobalCounter:=0;
 TimerBase:=0;
 NetReady:=False;
 DnsCount:=0;
 GuiActive:=False;
 GuiCapture:=False;
 ResetPlanDefaults;
 ClearResults;
 Randomize;
 JtlName:='';
 LogName:='';
 HtmlName:='';
 CsvName:='';
 Verbose:=False;
 Quiet:=False;
 NoChart:=False;
 ShowGraph:=False;
 OpenReport:=False;
 SummaryInterval:=5;
 MaxErrPct:=-1;
 MaxAvgMs:=-1;
 OvThreads:=0;
 OvLoops:=0;
 OvRampUp:=-1;
 OvDuration:=0;
 QThreads:=1;
 QCount:=0;
 QRampUp:=0;
 QDuration:=0;
 QThink:=0;
 QTimeout:=0;
 QMethod:='GET';
 QData:='';
 QAssert:='';
 QContains:='';
 QHeaders:=NIL;
 QTargets:=NIL;
 QExecParams:='';
 VarOverrides:=NIL;
 GRoot:=NIL;
 GSel:=NIL;
 GClipNode:=NIL;
 GModified:=False;
 GFileName:='';
 GStatus:='';
 Running:=False;
 RunState:=0;
 OptKeepBody:=True;
 OptNoTimers:=False;
 CapN:=0;
 ResLnN:=0;
 VwN:=0;
 FldN:=0;
 FormCtlN:=0;
 FormNode:=NIL;
 CtxMenu:=0;
 MenuH:=0;
 Client:=0;
 Frame:=0;
 DgReg:=False;
 Filling:=False;
 TestMode:=False;
 MainPlan:='';
 For MainI:=1 to ParamCount do Begin
  If UpStr(ParamStr(MainI))='/TEST'Then TestMode:=True Else
  If(MainPlan='')and(ParamStr(MainI)[1]<>'/')and(ParamStr(MainI)[1]<>'-')Then MainPlan:=ParamStr(MainI);
 End;
  { Plan donne sans chemin : relatif au repertoire courant }
 {$I-}GetDir(0,MainDir);{$I+}
 If IOResult<>0 Then MainDir:='C:\';
 If(MainDir<>'')and(MainDir[Length(MainDir)]<>'\')Then MainDir:=MainDir+'\';
 MainPlan:=AbsPath(MainPlan);
  { Repertoire de travail inscriptible (le CD-ROM ne l'est pas) }
 GTempDir:=FindTemp;
 GLogPath:=GTempDir+'PMETER.LOG';
 GCapPath:=GTempDir+'PMCAPT.TXT';
 {$I-}ChDir(Copy(GTempDir,1,Length(GTempDir)-1));{$I+}
 If IOResult<>0 Then Begin
  {$I-}ChDir(GTempDir);{$I+}
  If IOResult<>0 Then;
 End;
 If TestMode Then Begin
  ConsTo(GLogPath,False);
  WriteLn(Cons,'PMETER ',PMeterVersion,' (Test de charge, OS2-Zero) - mode /TEST le ',DateTimeStr);
  MainCode:=CliMain;
  WriteLn(Cons,'Code de sortie : ',MainCode);
  {$I-}Close(Cons);{$I+}
  If IOResult<>0 Then;
  ComLine('=== PMETER /TEST ===');
  ComFile(GLogPath);
  ComLine('=== FIN PMETER /TEST ('+IStr(MainCode)+') ===');
  Halt(MainCode);
 End;
 ConsTo(GLogPath,False);
 WriteLn(Cons,'PMETER ',PMeterVersion,' - journal de l''interface Presentation Manager du ',DateTimeStr);
 Flush(Cons);
 GuiMain(MainPlan);
 {$I-}Close(Cons);{$I+}
 If IOResult<>0 Then;
END.
