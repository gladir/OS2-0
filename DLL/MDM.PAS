{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Bibliotheque OS/2 MDM.DLL de OS/2-0 (multimedia, MMPM/2 :
                interface de controle des medias MCI, son numerique).
}

Library MDM;

{$IMAGEBASE $00800000}
{$R-,S-,I-}

{ Compilation : OS2PC MDM.PAS   (produit MDM.DLL)

  MDM.DLL est le "Media Device Manager" de MMPM/2 (Multimedia
  Presentation Manager/2, les extensions multimedia d'OS/2 Warp) : il
  recoit les commandes MCI des programmes et fait jouer ou enregistrer le
  son numerique par la carte son.

  Pilotes : un pilote de carte son est une DLL qui a un point d'entree
  AUDIOSTRATEGY (ordinal 1, paquet de requete : voir SBAUDIO.PAS). Le
  pilote est celui de la variable AUDIODRIVER de CONFIG.SYS
  (SET AUDIODRIVER=SBAUDIO, ICHAUDIO, ESAUDIO ou NONE) ; sans elle, MDM
  essaie ICHAUDIO.DLL (Intel AC'97), ESAUDIO.DLL (Ensoniq AudioPCI) puis
  SBAUDIO.DLL (Sound Blaster ; la variable BLASTER donne ses ressources)
  et garde le premier qui trouve sa carte. Si le pilote de AUDIODRIVER
  ne trouve pas sa carte, les autres sont essayes. Un echec n'est pas
  definitif : la detection est refaite (au plus 6 fois, a 10 s d'ecart),
  MDMAUDIOINFO rend la raison de l'echec de chaque pilote, et MDMDETECT
  (ordinal 111, Gestionnaire de peripheriques) refait la detection.

  Flux : la carte lit (ou ecrit) en boucle un tampon circulaire ; un fil
  d'execution de MDM le remplit toutes les 10 ms environ en convertissant
  le son du programme au format de la carte (8 ou 16 bits, mono ou
  stereo, changement de frequence) et en appliquant le volume.
  Flux en anneau (MDMSTREAM) : MDM copie dans la carte tout le son que
  le programme a deja annonce (MDMFEED), mais quand il n'a rien, il
  n'ajoute du silence que pour garder une petite avance (40 ms, 60 ms
  avec la Sound Blaster ; SET AUDIOLEAD=ms dans CONFIG.SYS, de 10 a
  300) au lieu de remplir tout l'anneau de la carte (0,37 s) : le
  retard d'un son est celui que le programme choisit (son avance). Le
  son joue est efface derriere la carte ; si le fil de MDM passe trop
  tard, la carte joue ce silence et l'ecriture repart de sa position.
  La position rendue compte exactement le silence ajoute ; une position
  de la carte qui recule (lecture de deux registres a cheval sur un
  bloc) est ecartee (demande 167).

  Interface de chaines MCI (mciSendString), appareil "waveaudio" :
    open <fichier.WAV | waveaudio | new> [type waveaudio] [alias <nom>]
         [shareable] [wait]                 (rend le numero de l'appareil)
    play <a> [from n] [to n] [wait] [notify]
    record <a> [from n] [to n] [insert | overwrite] [wait] [notify]
    stop <a>   pause <a>   resume <a>   seek <a> to start | end | n
    status <a> length | position | mode | ready | volume | time format |
           number of channels | samples per second | bits per sample
    set <a> time format milliseconds | ms | samples | bytes
    set <a> audio volume n   set <a> channels | samplespersec |
           bitspersample n (appareil vide)
    save <a> [fichier]   close <a> | all   info <a> product | file
    capability <a> can play | can record | can save | has audio |
           device type | uses files
    sysinfo waveaudio quantity | name 1 | installname
  Les positions sont en millisecondes (par defaut), en echantillons ou
  en octets. "notify" poste MM_MCINOTIFY (0500h) a la fenetre donnee :
  mp1 = code (1 reussi, 2 remplace, 4 interrompu) + parametre utilisateur
  (mot haut), mp2 = numero de l'appareil + commande (mot haut).
  Codes d'erreur : 0 reussi, MCIERR_BASE (5000) + n (mciGetErrorString
  donne le texte).

  Points d'entree internes d'OS/2-0 (ordinaux 100 a 110), utilises par
  Audio numerique et le Lecteur MP3 : MDMAUDIOINFO, MDMPLAY, MDMRECORD,
  MDMSTOP, MDMPAUSE, MDMPOSITION, MDMSTATE, MDMVOLUME, MDMCARDFORMAT,
  MDMSTREAM (flux en anneau alimente par le programme pendant la
  lecture), MDMFEED, MDMDETECT (111) et MDMINPUT (112 : source de
  l'enregistrement, micro ou entree ligne, commande 8 ENTREE du pilote ;
  Compteur de decibels).

  Melangeur du systeme (demande 174 : objet Son de la Configuration du
  systeme, SOUND.EXE) : les donnees d'une DLL d'OS2-Zero sont globales
  (memoire partagee, DLL residente) : l'etat du melangeur est donc celui
  de tout le systeme, y compris des programmes deja lances. MDMMIXER
  (113) lit et change les reglages (Mix[]) : volume general, balance,
  coupure du son, volumes du son numerique, du synthe (MIDI/FM), du CD
  audio, de l'entree ligne et du micro, egaliseur (10 bandes, 31 Hz a
  16 kHz, +-12 dB, preamplification), sons du systeme (marche, volume).
  Ils sont gardes dans OS2.INI (application MMPM2_Son, cle MELANGEUR :
  nombres separes par des espaces), lus au premier appel de MDM et
  ecrits par MDMMIXER 2 (PrfQueryProfileString et PrfWriteProfileString
  de PMMERGE.DLL, appeles par leur adresse).
    - Son numerique (tout ce que MDM joue) : volume logiciel applique a
      chaque trame de la carte (PutDev) : volume du programme (MDMVOLUME,
      lineaire) x general x son numerique (loi en carre : 50 = -12 dB)
      x balance, coupure ; puis l'egaliseur, puis l'ecretage. Le reglage
      s'entend donc des que la trame suivante est ecrite (avance du flux,
      40 ms environ), sur toutes les cartes de la meme facon.
    - Sources analogiques (synthe FM, CD, ligne, micro) : melangeur de la
      carte, commande 9 MELANGEUR du pilote (voie, gauche, droite, coupe) ;
      general x source x balance ; la coupure du son coupe aussi la voie
      generale de la carte. Un pilote sans melangeur rend l'etat 3.
    - Egaliseur graphique : cascade de filtres en cloche (biquads de
      R. Bristow-Johnson, Q = 1,41 : une octave) en arithmetique entiere
      (coefficients en virgule fixe 4.28, echantillons x 256, produits
      sur 64 bits par IMUL, EqRun en assembleur) : pas de virgule
      flottante dans le fil du flux. Les bandes a 0 dB ne coutent rien.
      Les coefficients sont calcules (en flottant, une fois) a chaque
      changement et a l'ouverture de la carte (frequence de la carte).
      MDMMIXER 6 et 7 rendent la part du processeur (pour mille) prise
      par l'egaliseur et par tout le remplissage de la carte (RDTSC).
  Sons du systeme : MDMSYSSOUND (114) joue le son d'un evenement
  (0 demarrage, 1 arret, 2 avertissement, 3 information, 4 erreur,
  5 question, 6 ouverture et 7 fermeture d'une fenetre, 8 reduction,
  9 agrandissement, 10 debut d'un glisser, 11 depot, 12 suppression),
  le fichier WAV etant dans OS2.INI (application MMPM2_AlarmSounds, cle
  = numero, comme MMPM.INI de Warp ; sans cle : son par defaut C:\SYS*.WAV,
  chaine vide : aucun son) ; MDMSOUNDFILE (115) lit et change ce fichier.
  Le son est charge dans un tampon de MDM (128 Ko, memoire globale) :
  sans flux en cours, MDM le joue comme un flux (fil de MDM) ; pendant
  la lecture d'un programme, il est mele a son son (superposition) au
  lieu de l'interrompre ; et quand un programme commence a jouer pendant
  un son du systeme, la fin de celui-ci passe en superposition. Rend 0
  (joue), 1 (sons coupes ou pas de son pour cet evenement), 2 (carte
  occupee : enregistrement ou pause) ou MCIERR_NO_CARD (PMWIN fait alors
  le bip du haut-parleur). }

Const
  MAXDEV = 8;
  MCIERR_BASE = 5000;
  MCIERR_INVALID_DEVICE_ID = 5001;
  MCIERR_MISSING_COMMAND_STRING = 5003;
  MCIERR_UNRECOGNIZED_KEYWORD = 5005;
  MCIERR_UNRECOGNIZED_COMMAND = 5006;
  MCIERR_HARDWARE = 5007;
  MCIERR_INVALID_DEVICE_NAME = 5008;
  MCIERR_OUT_OF_MEMORY = 5009;
  MCIERR_DEVICE_OPEN = 5010;
  MCIERR_FILE_NOT_FOUND = 5012;
  MCIERR_OUTOFRANGE = 5013;
  MCIERR_MISSING_PARAMETER = 5016;
  MCIERR_INVALID_FILE = 5018;
  MCIERR_FILE_NOT_SAVED = 5019;
  MCIERR_DUPLICATE_ALIAS = 5048;
  MCIERR_DEVICE_LOCKED = 5050;
  MCIERR_NO_CARD = 5053;
  MM_MCINOTIFY = $0500;
  MCI_PLAY = 4; MCI_RECORD = 14;
  NEWCAP = 4194304;                 { capacite d'un appareil vide (4 Mo) }
  { melangeur du systeme (demande 174) : indices de Mix[] }
  MX_MASTER = 0; MX_BAL = 1; MX_MUTE = 2; MX_WAVE = 3; MX_SYNTH = 4; MX_CD = 5;
  MX_LINE = 6; MX_MIC = 7; MX_EQON = 8; MX_PREAMP = 9; MX_EQ0 = 10; MX_SYSON = 20;
  MX_SYSVOL = 21; MX_N = 22;
  MixDef : Array[0..MX_N - 1] Of LongInt = (
    80, 50, 0, 100, 80, 80, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 80);
  MixLo : Array[0..MX_N - 1] Of LongInt = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, -12, -12, -12, -12, -12, -12, -12, -12, -12, -12, -12, 0, 0);
  MixHi : Array[0..MX_N - 1] Of LongInt = (
    100, 100, 1, 100, 100, 100, 100, 100, 1, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 1, 100);
  { frequences des bandes de l'egaliseur (Hz) }
  EqFreq : Array[0..9] Of LongInt = (31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000);
  EQMAX = 11;                       { etages : preamplification + 10 bandes }
  NSYSEV = 13;                      { evenements des sons du systeme }
  SysDefFile : Array[0..NSYSEV - 1] Of String[12] = (
    'SYSDEMAR.WAV', 'SYSARRET.WAV', 'SYSAVERT.WAV', 'SYSINFO.WAV', 'SYSERREU.WAV', 'SYSQUEST.WAV',
    '', '', '', '', '', 'SYSDEPOS.WAV', 'SYSSUPPR.WAV');
  SYSMAX = 131072;                  { tampon des sons du systeme (octets) }

Var
  { pilote }
  DrvTried, DrvFn, DrvH, DrvCaps : LongInt;
  DrvName, CardName : String;
  { detection : raison du dernier echec (pour le Gestionnaire de
    peripheriques), nombre d'essais et moment du dernier essai }
  DrvWhy : String;
  DrvTries, DrvLast : LongInt;
  Req : Array[0..15] Of LongInt;
  { flux en cours }
  State, Paused, StopReq, ThreadOn, Done, Tid, Stall, Failed : LongInt;
  SrcAddr, SrcBytes, SrcRate, SrcBits, SrcCh, SrcFB, SrcFrames : LongInt;
  StartFrame, EndFrame, SrcIdx, SrcFrac, PausePos : LongInt;
  DevRate, DevBits, DevCh, DevFB, RingA, RingSz : LongInt;
  Filled, LastHw, WritePos, DevDone, NeedDev : LongInt;
  RecPos, RecMax, RecAcc : LongInt;
  Volume : LongInt;
  InputSrc : LongInt;                  { source de l'enregistrement : -1 celle de la carte, 0 micro, 1 ligne }
  { flux en anneau (MDMSTREAM, MDMFEED) : le programme ecrit le son dans un
    anneau de StrRing trames ; StrFed trames y ont ete ecrites depuis le
    debut ; StrEnd : plus rien ne viendra. Sans son a jouer, la carte
    joue du silence (UnderDev trames) sans avancer. }
  StrOn, StrRing, StrFed, StrEnd, UnderDev, DevWritten, EndDev : LongInt;
  { avance du flux dans la carte (demande 167) : MDM y ecrit tout le son
    deja fourni par le programme (au plus StrRoom octets), mais n'ajoute
    du silence que pour garder StrPad octets d'avance (marge du pilote,
    environ 40 ms) au lieu de remplir tout l'anneau (0,37 s). Le son
    deja joue est efface (DevSil) : si le fil de MDM ne passe pas a
    temps, la carte joue du silence et non un vieux morceau, et
    l'ecriture repart a la position de la carte. LastTick : moment de la
    derniere position lue (une position qui recule est ecartee). }
  StrPad, StrRoom, DevSil, LastTick, PadMs : LongInt;
  { silences ajoutes au flux pas encore joues : file de 16 plages
    (trame de la carte, nombre de trames) ; UnderDev ne compte que le
    silence deja joue (position exacte pour le programme) }
  SqAt, SqLen : Array[0..15] Of LongInt;
  SqHead, SqN : LongInt;
  { notification de fin }
  NotHwnd, NotUser, NotDev, NotCmd, PostFn : LongInt;
  { appareils MCI waveaudio }
  DUse, DData, DCap, DBytes, DRate, DBits, DCh, DPos, DTime, DMine : Array[0..MAXDEV - 1] Of LongInt;
  DAlias, DFile : Array[0..MAXDEV - 1] Of String[79];
  NameZ, FailBuf : Array[0..259] Of Byte;
  Hdr : Array[0..63] Of Byte;
  Dummy : LongInt;
  { melangeur du systeme (demande 174) : reglages, lus dans OS2.INI au
    premier appel (MixDone) ; gains du son numerique en virgule fixe
    (16384 = 1) : GainL/GainR pour le son des programmes (avec leur
    volume, MDMVOLUME), SysGL/SysGR pour les sons du systeme ; HwMask :
    voies que le melangeur de la carte sait regler (commande 9) ;
    HwFixed : voies generale et numerique deja mises a 0 dB }
  Mix : Array[0..31] Of LongInt;
  MixDone, GainL, GainR, SysGL, SysGR, HwMask, HwFixed : LongInt;
  PrfQ, PrfW, PmmH : LongInt;
  IniBuf : Array[0..299] Of Byte;
  IniApp, IniKey, IniDat : Array[0..63] Of Byte;
  { egaliseur : EqN etages actifs, 5 coefficients chacun (b0, b1, b2,
    -a1, -a2 en virgule fixe 4.28), etat de chaque canal (x1, x2, y1, y2
    en echantillons x 256) ; EqRate : frequence des coefficients }
  EqCo : Array[0..EQMAX * 5 - 1] Of LongInt;
  EqStL, EqStR : Array[0..EQMAX * 4 - 1] Of LongInt;
  EqN, EqRate : LongInt;
  { mesure du cout (RDTSC) : cycles passes dans l'egaliseur et dans le
    remplissage de la carte, depuis CycT0 }
  CycEq, CycFill, CycT0 : Int64;
  { sons du systeme : tampon global (format SysRate, SysBits, SysCh),
    SysFrames trames ; SysPlay : le flux en cours est un son du systeme ;
    superposition : OvOn, trame OvIdx, OvFrac (changement de frequence) }
  SysBuf : Array[0..SYSMAX - 1] Of Byte;
  SysRate, SysBits, SysCh, SysFB, SysFrames, SysPlay : LongInt;
  OvOn, OvIdx, OvFrac, OvL, OvR : LongInt;
  SysName : String[79];
  { fichier de chaque evenement, garde en memoire (SysKnown) : PMWIN.DLL
    demande un son a chaque fenetre ouverte ou fermee ; OS2.INI n'est lu
    qu'une fois par evenement (MDMSOUNDFILE et MDMMIXER 3 l'oublient) }
  SysKnown : Array[0..NSYSEV - 1] Of Byte;
  { hote des sons du systeme (MDMMIXER 11) : le son est joue par un fil
    de lecture, qui appartient au processus qui l'a lance ; un programme
    qui se termine juste apres sa boite de message emporterait ce fil
    (la carte rejouerait son anneau en boucle). Un son qui demande un fil
    est donc envoye a l'hote (le bureau, PMSHELL, toujours present) par
    un message : SysReq = fichier, mp1 = -1 ; l'hote rappelle
    MDMSYSSOUND(999, 0). Superposition au son d'un programme : sur place }
  SysHost, SysHostMsg : LongInt;
  SysReq : String[79];
  SysCache : Array[0..NSYSEV - 1] Of String[79];

Function DosLoadModule(PObj, Cb, PName, PH : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeModule(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(Pb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAction, Cb, Attr, Flags, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, Buf, Cb, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function KGetTickCount : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB = ^Byte;
Var Q : PB;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Function RdW(A : LongInt) : LongInt;
Begin
  RdW := RdB(A) Or (RdB(A + 1) Shl 8);
End;

Function RdSW(A : LongInt) : LongInt;
Var V : LongInt;
Begin
  V := RdB(A) Or (RdB(A + 1) Shl 8);
  If V >= 32768 Then V := V - 65536;
  RdSW := V;
End;

Procedure WrW(A, V : LongInt);
Begin
  WrB(A, V And 255);
  WrB(A + 1, (V Shr 8) And 255);
End;

Function RdL(A : LongInt) : LongInt;
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure WrL(A, V : LongInt);
Type PL = ^LongInt;
Var Q : PL;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    K := 0;
    While (K < 255) And (RdB(A + K) <> 0) Do
    Begin
      S := S + Chr(RdB(A + K));
      Inc(K);
    End;
  End;
  GetZ := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Env(Name : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(Name), LongInt(@P)) = 0 Then Env := GetZ(P) Else Env := '';
End;

{ A * B / C sans depasser 32 bits (A, B, C positifs).
  Corrige (demande 305) : le reste (A Mod C) * B se calculait sur 32
  bits ; il deborde des que B et C depassent 46 340 (46 341^2 > 2^31).
  Une carte AC'97 a frequence variable (VRA) joue le son a 48 000 Hz :
  pour un flux a 48 000 Hz, la position (PlayPos) reculait d'environ
  1,86 s pendant 7 % de chaque seconde (reste > 44 739), et le
  Televiseur, qui ne garde que 0,7 s d'avance, jetait son son et le
  rendait muet. La Sound Blaster 16 (44 100 Hz au plus) restait juste
  sous la limite. Le reste se calcule maintenant sur 64 bits (IMUL donne
  EDX:EAX, IDIV le divise ; le quotient est plus petit que B : pas de
  debordement de la division). }
Function MulDiv(A, B, C : LongInt) : LongInt;
Var M, R : LongInt;
Begin
  If C <= 0 Then
  Begin
    MulDiv := 0;
    Exit;
  End;
  M := A Mod C;
  R := 0;
  asm
    mov eax,M
    mov ecx,B
    imul ecx
    mov ecx,C
    idiv ecx
    mov R,eax
  end;
  MulDiv := (A Div C) * B + R;
End;

{ appel d'une fonction par son adresse (un parametre) }
Function CallPtr1(F, A1 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,4
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  CallPtr1 := R;
End;

{ appel d'une fonction exportee par une DLL d'OS2PC, a quatre parametres
  (l'adresse rendue par DosQueryProcAddr est celle de l'entree exportee :
  le premier parametre en [ebp+8], donc empile en dernier ; pile
  nettoyee par l'appelant). Demande 174 : l'ordre etait inverse (A1
  empile en premier) ; vu au desassemblage des entrees de PMMERGE et
  de MDM : push [ebp+8], push [ebp+0Ch]... puis appel de la fonction }
Function CallPas4(F, A1, A2, A3, A4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A4
    push eax
    mov eax,A3
    push eax
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,16
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  CallPas4 := R;
End;

{ meme chose a six parametres (PrfQueryProfileString de PMMERGE) }
Function CallPas6(F, A1, A2, A3, A4, A5, A6 : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov eax,A6
    push eax
    mov eax,A5
    push eax
    mov eax,A4
    push eax
    mov eax,A3
    push eax
    mov eax,A2
    push eax
    mov eax,A1
    push eax
    mov eax,F
    call eax
    add esp,24
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  CallPas6 := R;
End;

{ compteur de cycles du processeur (32 bits faibles) }
Function Tsc : LongInt;
Var R : LongInt;
Begin
  asm
    push edx
    db $0F, $31
    mov R,eax
    pop edx
  end;
  Tsc := R;
End;

Function Tsc64 : Int64;
Var Lo, Hi : LongInt;
Begin
  asm
    push edx
    db $0F, $31
    mov Lo,eax
    mov Hi,edx
    pop edx
  end;
  Tsc64 := (Int64(Hi) Shl 32) Or (Int64(Lo) And $FFFFFFFF);
End;

{ ==================================================================== }
{ Pilote de la carte son                                                }
{ ==================================================================== }

Function CallDrv(Cmd : LongInt) : LongInt;
Begin
  Req[0] := Cmd; Req[1] := 0;
  If DrvFn = 0 Then
  Begin
    CallDrv := 19;
    Exit;
  End;
  CallDrv := CallPtr1(DrvFn, LongInt(@Req));
End;

{ raison d'un echec de detection, ajoutee a DrvWhy (au plus 255) }
Procedure AddWhy(S : String);
Begin
  If DrvWhy <> '' Then S := ' ; ' + S;
  If Length(DrvWhy) + Length(S) > 255 Then S := Copy(S, 1, 255 - Length(DrvWhy));
  DrvWhy := DrvWhy + S;
End;

{ ==================================================================== }
{ Melangeur du systeme (demande 174)                                    }
{ ==================================================================== }

{ PMMERGE.DLL (profils, OS2.INI) : adresses de PrfQueryProfileString et
  PrfWriteProfileString (DLL residente : deja chargee par le bureau) }
Function PrfReady : Boolean;
Var H, F : LongInt;
Begin
  If PmmH = 0 Then
  Begin
    PmmH := -1;
    H := 0;
    If DosLoadModule(LongInt(@FailBuf), 128, Z('PMMERGE'), LongInt(@H)) = 0 Then
    Begin
      F := 0;
      If DosQueryProcAddr(H, 0, Z('PrfQueryProfileString'), LongInt(@F)) = 0 Then PrfQ := F;
      F := 0;
      If DosQueryProcAddr(H, 0, Z('PrfWriteProfileString'), LongInt(@F)) = 0 Then PrfW := F;
      If (PrfQ <> 0) And (PrfW <> 0) Then PmmH := H;
    End;
  End;
  PrfReady := PmmH > 0;
End;

{ OS2.INI (profil de l'utilisateur, HINI_USERPROFILE = -1) : valeur de la
  cle Key de l'application App, Def si elle n'existe pas }
Function IniGet(App, Key, Def : String) : String;
Begin
  IniGet := Def;
  If Not PrfReady Then Exit;
  PutZ(LongInt(@IniApp), App); PutZ(LongInt(@IniKey), Key); PutZ(LongInt(@IniDat), Def);
  IniBuf[0] := 0;
  If CallPas6(PrfQ, -1, LongInt(@IniApp), LongInt(@IniKey), LongInt(@IniDat), LongInt(@IniBuf), 256) > 0 Then
    IniGet := GetZ(LongInt(@IniBuf));
End;

Procedure IniPut(App, Key, V : String);
Begin
  If Not PrfReady Then Exit;
  PutZ(LongInt(@IniApp), App); PutZ(LongInt(@IniKey), Key); PutZ(LongInt(@IniBuf), V);
  Dummy := CallPas4(PrfW, -1, LongInt(@IniApp), LongInt(@IniKey), LongInt(@IniBuf));
End;

Function MixClamp(K, V : LongInt) : LongInt;
Begin
  If V < MixLo[K] Then V := MixLo[K];
  If V > MixHi[K] Then V := MixHi[K];
  MixClamp := V;
End;

{ reglages lus dans OS2.INI (MMPM2_Son, MELANGEUR), sinon par defaut }
Procedure MixLoad;
Var S, W : String; K, V, E : LongInt;
Begin
  For K := 0 To MX_N - 1 Do Mix[K] := MixDef[K];
  S := IniGet('MMPM2_Son', 'MELANGEUR', '');
  K := 0;
  While (K < MX_N) And (S <> '') Do
  Begin
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    If S = '' Then Exit;
    If Pos(' ', S) > 0 Then
    Begin
      W := Copy(S, 1, Pos(' ', S) - 1);
      Delete(S, 1, Pos(' ', S));
    End
    Else
    Begin
      W := S;
      S := '';
    End;
    Val(W, V, E);
    If E = 0 Then Mix[K] := MixClamp(K, V);
    Inc(K);
  End;
End;

Procedure MixSave;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 0 To MX_N - 1 Do
  Begin
    If K > 0 Then S := S + ' ';
    S := S + IStr(Mix[K]);
  End;
  IniPut('MMPM2_Son', 'MELANGEUR', S);
End;

{ gains du son numerique (16384 = 1) : volume du programme (lineaire) x
  general x son numerique (en carre) x balance ; coupure }
Procedure MixGains;
Var G, BL, BR, S : LongInt;
Begin
  BL := (100 - Mix[MX_BAL]) * 2;
  If BL > 100 Then BL := 100;
  BR := Mix[MX_BAL] * 2;
  If BR > 100 Then BR := 100;
  If Mix[MX_MUTE] <> 0 Then G := 0
  Else
  Begin
    G := (16384 * Mix[MX_MASTER] * Mix[MX_MASTER]) Div 10000;
    G := (G * Mix[MX_WAVE] * Mix[MX_WAVE]) Div 10000;
  End;
  GainL := (((G * Volume) Div 100) * BL) Div 100;
  GainR := (((G * Volume) Div 100) * BR) Div 100;
  S := (G * Mix[MX_SYSVOL] * Mix[MX_SYSVOL]) Div 10000;
  SysGL := (S * BL) Div 100;
  SysGR := (S * BR) Div 100;
End;

{ coefficients d'un etage (virgule fixe 4.28) }
Procedure EqSet(N : LongInt; B0, B1, B2, NA1, NA2 : Double);
Begin
  EqCo[N * 5] := Round(B0 * 268435456.0);
  EqCo[N * 5 + 1] := Round(B1 * 268435456.0);
  EqCo[N * 5 + 2] := Round(B2 * 268435456.0);
  EqCo[N * 5 + 3] := Round(NA1 * 268435456.0);
  EqCo[N * 5 + 4] := Round(NA2 * 268435456.0);
End;

{ egaliseur : etages actifs pour la frequence de la carte (DevRate, ou
  48 000 Hz avant la premiere ouverture) : preamplification (gain pur),
  puis un filtre en cloche par bande qui n'est pas a 0 dB (et dont la
  frequence est sous 0,45 fois celle de la carte). Calcul en flottant :
  seulement ici, jamais dans le fil du flux. }
Procedure EqBuild;
Var K, N, Rate : LongInt; A, W, Al, Cw, A0 : Double;
Begin
  N := 0;
  Rate := DevRate;
  If Rate <= 0 Then Rate := 48000;
  If Mix[MX_EQON] <> 0 Then
  Begin
    If Mix[MX_PREAMP] <> 0 Then
    Begin
      A := Exp(Mix[MX_PREAMP] * Ln(10.0) / 20.0);
      EqSet(N, A, 0.0, 0.0, 0.0, 0.0);
      Inc(N);
    End;
    For K := 0 To 9 Do
      If (Mix[MX_EQ0 + K] <> 0) And (EqFreq[K] * 100 < Rate * 45) Then
      Begin
        A := Exp(Mix[MX_EQ0 + K] * Ln(10.0) / 40.0);
        W := 2.0 * Pi * EqFreq[K] / Rate;
        Cw := Cos(W);
        Al := Sin(W) / (2.0 * 1.41);
        A0 := 1.0 + Al / A;
        EqSet(N, (1.0 + Al * A) / A0, (-2.0 * Cw) / A0, (1.0 - Al * A) / A0, (2.0 * Cw) / A0, -(1.0 - Al / A) / A0);
        Inc(N);
      End;
  End;
  For K := 0 To EQMAX * 4 - 1 Do
  Begin
    EqStL[K] := 0; EqStR[K] := 0;
  End;
  EqRate := Rate;
  EqN := N;
End;

{ un echantillon X (x 256) a travers les N etages de coefficients PCo,
  etat PSt : y = (b0 x + b1 x1 + b2 x2 - a1 y1 - a2 y2) / 2^28, sommes
  sur 64 bits (IMUL : EDX:EAX, accumulees sur la pile), arrondi ; la
  sortie d'un etage est l'entree du suivant }
Function EqRun(X, PSt, PCo, N : LongInt) : LongInt;
Var R : LongInt;
Begin
  asm
    push ebx
    push esi
    push edi
    mov esi,PCo
    mov edi,PSt
    mov ecx,N
    mov eax,X
  @et:
    push ecx
    push eax
    xor edx,edx
    push edx
    mov edx,$08000000
    push edx
    mov ecx,[esi]
    imul ecx
    add [esp],eax
    adc [esp+4],edx
    mov eax,[edi]
    mov ecx,[esi+4]
    imul ecx
    add [esp],eax
    adc [esp+4],edx
    mov eax,[edi+4]
    mov ecx,[esi+8]
    imul ecx
    add [esp],eax
    adc [esp+4],edx
    mov eax,[edi+8]
    mov ecx,[esi+12]
    imul ecx
    add [esp],eax
    adc [esp+4],edx
    mov eax,[edi+12]
    mov ecx,[esi+16]
    imul ecx
    add [esp],eax
    adc [esp+4],edx
    pop ebx
    pop ecx
    shr ebx,28
    shl ecx,4
    or ebx,ecx
    mov eax,[edi]
    mov [edi+4],eax
    pop eax
    mov [edi],eax
    mov eax,[edi+8]
    mov [edi+12],eax
    mov [edi+8],ebx
    mov eax,ebx
    add esi,20
    add edi,16
    pop ecx
    dec ecx
    jnz @et
    mov R,eax
    pop edi
    pop esi
    pop ebx
  end;
  EqRun := R;
End;

{ melangeur de la carte : commande 9 MELANGEUR du pilote (voie, gauche,
  droite 0 a 100, coupe) }
Procedure HwSet(Voie, L, R, Mute : LongInt);
Begin
  Req[2] := Voie; Req[3] := L; Req[4] := R; Req[5] := Mute;
  Dummy := CallDrv(9);
End;

{ voies que le melangeur de la carte sait regler (bit n : voie n) }
Procedure HwQuery;
Begin
  HwMask := 0; HwFixed := 0;
  If DrvFn = 0 Then Exit;
  Req[2] := -1; Req[3] := 0;
  If (CallDrv(9) = 0) And (Req[1] = 0) Then HwMask := Req[3];
End;

{ le son numerique est regle par MDM (voies generale et numerique de la
  carte mises a 0 dB une seule fois, a l'ouverture du pilote : la coupure
  du son numerique est faite par MDM) ; les sources analogiques (2 synthe,
  3 CD, 4 ligne, 5 micro) par la carte : source x general x balance.
  Ne pas reecrire les voies 0 et 1 pendant le son : l'AC'97 de QEMU lit
  le registre PCM 18h comme une attenuation de 0 a 31 pas (08h, 0 dB
  pour la norme AC'97, y donne -2,6 dB) et ne l'applique qu'a une
  ecriture faite pendant que la voie de sortie est ouverte (mesure) }
Procedure MixHw;
Var BL, BR, K, V, L, R, M : LongInt;
Begin
  If (DrvFn = 0) Or (HwMask = 0) Then Exit;
  BL := (100 - Mix[MX_BAL]) * 2;
  If BL > 100 Then BL := 100;
  BR := Mix[MX_BAL] * 2;
  If BR > 100 Then BR := 100;
  M := Mix[MX_MUTE];
  If HwFixed = 0 Then
  Begin
    HwFixed := 1;
    If (HwMask And 1) <> 0 Then HwSet(0, 100, 100, 0);
    If (HwMask And 2) <> 0 Then HwSet(1, 100, 100, 0);
  End;
  For K := 2 To 5 Do
    If (HwMask And (1 Shl K)) <> 0 Then
    Begin
      V := Mix[MX_SYNTH + K - 2];
      L := (((V * Mix[MX_MASTER]) Div 100) * BL) Div 100;
      R := (((V * Mix[MX_MASTER]) Div 100) * BR) Div 100;
      If (V = 0) Or (M <> 0) Or (Mix[MX_MASTER] = 0) Then HwSet(K, L, R, 1) Else HwSet(K, L, R, 0);
    End;
End;

Procedure MixApply;
Begin
  MixGains;
  EqBuild;
  MixHw;
End;

{ premier appel : reglages de OS2.INI }
Procedure MixInit;
Begin
  If MixDone <> 0 Then Exit;
  MixDone := 1;
  MixLoad;
  MixApply;
End;

Function TryDriver(N : String) : Boolean;
Var H, F, B, Rc : LongInt; W : String;
Begin
  TryDriver := False;
  H := 0; F := 0;
  Rc := DosLoadModule(LongInt(@FailBuf), 128, Z(N), LongInt(@H));
  If Rc <> 0 Then
  Begin
    Str(Rc, W);
    AddWhy(N + '.DLL non charge (erreur ' + W + ')');
    Exit;
  End;
  If (DosQueryProcAddr(H, 1, 0, LongInt(@F)) <> 0) Or (F = 0) Then
  Begin
    AddWhy(N + '.DLL sans AUDIOSTRATEGY');
    Dummy := DosFreeModule(H);
    Exit;
  End;
  DrvFn := F;
  B := 0;
  If DosScanEnv(Z('BLASTER'), LongInt(@B)) <> 0 Then B := 0;
  Req[2] := B;
  Req[3] := 0; Req[4] := 0;
  If (CallDrv(1) = 0) And (Req[1] = 0) Then
  Begin
    DrvH := H; DrvCaps := Req[3];
    CardName := GetZ(Req[4]);
    DrvName := UpStr(N);
    TryDriver := True;
    { melangeur de la carte : voies reglables, reglages du systeme }
    HwQuery;
    MixHw;
  End
  Else
  Begin
    { le pilote peut rendre en +16 la raison de l'echec }
    If Req[4] <> 0 Then AddWhy(N + ' : ' + GetZ(Req[4])) Else AddWhy(N + ' : carte absente');
    DrvFn := 0;
    Dummy := DosFreeModule(H);
  End;
End;

{ Detection du pilote : AUDIODRIVER (SBAUDIO, ICHAUDIO, ESAUDIO, NONE),
  sinon les cartes PCI puis la Sound Blaster (ISA). Un echec n'est pas
  definitif : la detection est refaite au plus 6 fois, a 10 s d'ecart
  (carte reglee apres coup), et MDMDETECT la refait sur demande. }
Procedure Detect;
Var S : String;
Begin
  DrvTried := 1;
  Inc(DrvTries);
  DrvLast := KGetTickCount;
  DrvWhy := '';
  S := UpStr(Env('AUDIODRIVER'));
  If (Pos('.', S) > 0) Then S := Copy(S, 1, Pos('.', S) - 1);
  While (Pos('\', S) > 0) Do S := Copy(S, Pos('\', S) + 1, 255);
  If S = 'NONE' Then AddWhy('SET AUDIODRIVER=NONE dans CONFIG.SYS')
  Else If S <> '' Then
  Begin
    { pilote impose : s'il echoue, les autres sont essayes ensuite }
    If Not TryDriver(S) Then
      If (S = 'SBAUDIO') Or Not TryDriver('SBAUDIO') Then
        If (S = 'ICHAUDIO') Or Not TryDriver('ICHAUDIO') Then
          If S <> 'ESAUDIO' Then Dummy := Ord(TryDriver('ESAUDIO'));
  End
  Else If Not TryDriver('ICHAUDIO') Then
    If Not TryDriver('ESAUDIO') Then Dummy := Ord(TryDriver('SBAUDIO'));
End;

Function DriverReady : Boolean;
Begin
  MixInit;
  If DrvTried = 0 Then Detect
  Else If (DrvFn = 0) And (DrvTries < 6) And (KGetTickCount - DrvLast >= 10000) Then Detect;
  DriverReady := DrvFn <> 0;
End;

{ ==================================================================== }
{ Conversion des echantillons                                           }
{ ==================================================================== }

Var
  SmpL, SmpR : LongInt;

{ trame I du son du programme -> SmpL, SmpR (16 bits signes) }
Procedure GetSrc(I : LongInt);
Var A : LongInt;
Begin
  If StrOn <> 0 Then A := SrcAddr + (I Mod StrRing) * SrcFB
  Else A := SrcAddr + I * SrcFB;
  If SrcBits = 8 Then
  Begin
    SmpL := (RdB(A) - 128) * 256;
    If SrcCh = 2 Then SmpR := (RdB(A + 1) - 128) * 256 Else SmpR := SmpL;
  End
  Else
  Begin
    SmpL := RdSW(A);
    If SrcCh = 2 Then SmpR := RdSW(A + 2) Else SmpR := SmpL;
  End;
End;

Function Clip(V : LongInt) : LongInt;
Begin
  If V > 32767 Then V := 32767;
  If V < -32768 Then V := -32768;
  Clip := V;
End;

{ trame OvIdx du son du systeme en superposition -> OvL, OvR, puis
  trame suivante (a la frequence de la carte) }
Procedure OvGet;
Var A : LongInt;
Begin
  If OvIdx >= SysFrames Then
  Begin
    OvOn := 0; OvL := 0; OvR := 0;
    Exit;
  End;
  A := LongInt(@SysBuf) + OvIdx * SysFB;
  If SysBits = 8 Then
  Begin
    OvL := (RdB(A) - 128) * 256;
    If SysCh = 2 Then OvR := (RdB(A + 1) - 128) * 256 Else OvR := OvL;
  End
  Else
  Begin
    OvL := RdSW(A);
    If SysCh = 2 Then OvR := RdSW(A + 2) Else OvR := OvL;
  End;
  OvFrac := OvFrac + SysRate;
  While OvFrac >= DevRate Do
  Begin
    OvFrac := OvFrac - DevRate;
    Inc(OvIdx);
  End;
End;

{ SmpL, SmpR -> une trame de la carte a l'adresse A : gains du melangeur
  (son d'un programme ou du systeme), son du systeme en superposition,
  egaliseur, ecretage }
Procedure PutDev(A : LongInt);
Var L, R, T : LongInt;
Begin
  If SysPlay <> 0 Then
  Begin
    L := (SmpL * SysGL) Div 16384; R := (SmpR * SysGR) Div 16384;
  End
  Else
  Begin
    L := (SmpL * GainL) Div 16384; R := (SmpR * GainR) Div 16384;
  End;
  If OvOn <> 0 Then
  Begin
    OvGet;
    L := L + (OvL * SysGL) Div 16384; R := R + (OvR * SysGR) Div 16384;
  End;
  If DevCh = 1 Then L := (L + R) Div 2;
  If EqN > 0 Then
  Begin
    T := Tsc;
    L := EqRun(L * 256, LongInt(@EqStL), LongInt(@EqCo), EqN) Div 256;
    If DevCh = 2 Then R := EqRun(R * 256, LongInt(@EqStR), LongInt(@EqCo), EqN) Div 256;
    CycEq := CycEq + (Tsc - T);
  End;
  L := Clip(L); R := Clip(R);
  If DevCh = 1 Then
  Begin
    If DevBits = 8 Then WrB(A, (L + 32768) Shr 8) Else WrW(A, L);
  End
  Else If DevBits = 8 Then
  Begin
    WrB(A, (L + 32768) Shr 8); WrB(A + 1, (R + 32768) Shr 8);
  End
  Else
  Begin
    WrW(A, L); WrW(A + 2, R);
  End;
End;

{ trame de la carte a l'adresse A -> SmpL, SmpR }
Procedure GetDev(A : LongInt);
Begin
  If DevBits = 8 Then
  Begin
    SmpL := (RdB(A) - 128) * 256;
    If DevCh = 2 Then SmpR := (RdB(A + 1) - 128) * 256 Else SmpR := SmpL;
  End
  Else
  Begin
    SmpL := RdSW(A);
    If DevCh = 2 Then SmpR := RdSW(A + 2) Else SmpR := SmpL;
  End;
End;

{ SmpL, SmpR -> trame du programme a l'adresse A }
Procedure PutSrc(A : LongInt);
Var L : LongInt;
Begin
  If SrcCh = 1 Then
  Begin
    L := (SmpL + SmpR) Div 2;
    If SrcBits = 8 Then WrB(A, (L + 32768) Shr 8) Else WrW(A, L);
  End
  Else If SrcBits = 8 Then
  Begin
    WrB(A, (SmpL + 32768) Shr 8); WrB(A + 1, (SmpR + 32768) Shr 8);
  End
  Else
  Begin
    WrW(A, SmpL); WrW(A + 2, SmpR);
  End;
End;

{ silence dans l'anneau de la carte : N octets a partir de l'octet Pos }
Procedure ZeroDev(Pos, N : LongInt);
Type PB = ^Byte;
Var K : LongInt; Q : PB;
Begin
  While N > 0 Do
  Begin
    If Pos >= RingSz Then Pos := Pos - RingSz;
    K := RingSz - Pos;
    If K > N Then K := N;
    Q := Pointer(RingA + Pos);
    FillChar(Q^, K, DevSil);
    Pos := Pos + K;
    N := N - K;
  End;
End;

{ N trames de silence ajoutees au flux a partir de la trame At de la
  carte (le programme n'a pas fourni la suite a temps) }
Procedure SilAdd(At, N : LongInt);
Var K : LongInt;
Begin
  If (N <= 0) Or (StrEnd <> 0) Then Exit;
  If SqN > 0 Then
  Begin
    K := (SqHead + SqN - 1) And 15;
    If (SqAt[K] + SqLen[K] = At) Or (SqN = 16) Then
    Begin
      { a la suite de la derniere plage (ou file pleine : approximation) }
      SqLen[K] := At + N - SqAt[K];
      Exit;
    End;
  End;
  K := (SqHead + SqN) And 15;
  SqAt[K] := At; SqLen[K] := N;
  Inc(SqN);
End;

{ silence joue jusqu'a la trame DevDone de la carte : les plages finies
  passent dans UnderDev (appele sous le verrou, par PollPlay) }
Procedure SilPop;
Begin
  While (SqN > 0) And (SqAt[SqHead] + SqLen[SqHead] <= DevDone) Do
  Begin
    UnderDev := UnderDev + SqLen[SqHead];
    SqHead := (SqHead + 1) And 15;
    Dec(SqN);
  End;
End;

{ silence deja joue : UnderDev et la part jouee de la plage en cours }
Function SilPlayed : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If (SqN > 0) And (DevDone > SqAt[SqHead]) Then P := DevDone - SqAt[SqHead];
  If (SqN > 0) And (P > SqLen[SqHead]) Then P := SqLen[SqHead];
  SilPlayed := UnderDev + P;
End;

{ flux : ecrire dans la carte tout le son fourni par le programme (sans
  depasser StrRoom octets d'avance), puis, s'il manque, du silence
  jusqu'a StrPad octets d'avance seulement }
Procedure FillStream;
Var N, K : LongInt;
Begin
  While (SrcIdx < StrFed) And (Filled + DevFB <= StrRoom) Do
  Begin
    Inc(DevWritten);
    GetSrc(SrcIdx);
    PutDev(RingA + WritePos);
    WritePos := WritePos + DevFB;
    If WritePos >= RingSz Then WritePos := 0;
    Filled := Filled + DevFB;
    SrcFrac := SrcFrac + SrcRate;
    While SrcFrac >= DevRate Do
    Begin
      SrcFrac := SrcFrac - DevRate;
      Inc(SrcIdx);
    End;
  End;
  { fin du flux : la derniere trame du son est la }
  If (SrcIdx >= StrFed) And (StrEnd <> 0) And (EndDev < 0) Then EndDev := DevWritten;
  If (SrcIdx >= StrFed) And (Filled + DevFB <= StrPad) Then
  Begin
    N := (StrPad - Filled) Div DevFB;
    If OvOn <> 0 Then
    Begin
      { son du systeme en superposition : il se joue aussi dans le
        silence ajoute au flux }
      For K := 0 To N - 1 Do
      Begin
        SmpL := 0; SmpR := 0;
        PutDev(RingA + (WritePos + K * DevFB) Mod RingSz);
      End;
    End
    Else ZeroDev(WritePos, N * DevFB);
    SilAdd(DevWritten, N);
    DevWritten := DevWritten + N;
    WritePos := (WritePos + N * DevFB) Mod RingSz;
    Filled := Filled + N * DevFB;
  End;
End;

{ remplir N octets du tampon circulaire (lecture) }
Procedure FillRing0(N : LongInt);
Begin
  If StrOn <> 0 Then
  Begin
    FillStream;
    Exit;
  End;
  While N >= DevFB Do
  Begin
    Inc(DevWritten);
    If SrcIdx < EndFrame Then GetSrc(SrcIdx)
    Else
    Begin
      SmpL := 0; SmpR := 0;
    End;
    PutDev(RingA + WritePos);
    WritePos := WritePos + DevFB;
    If WritePos >= RingSz Then WritePos := 0;
    Filled := Filled + DevFB;
    N := N - DevFB;
    SrcFrac := SrcFrac + SrcRate;
    While SrcFrac >= DevRate Do
    Begin
      SrcFrac := SrcFrac - DevRate;
      Inc(SrcIdx);
    End;
  End;
End;

{ remplissage mesure (MDMMIXER 7 : part du processeur) }
Procedure FillRing(N : LongInt);
Var T : LongInt;
Begin
  T := Tsc;
  FillRing0(N);
  CycFill := CycFill + (Tsc - T);
End;

{ ==================================================================== }
{ Fil du flux                                                           }
{ ==================================================================== }

Function PlayPos : LongInt;
Var P : LongInt;
Begin
  If Paused <> 0 Then P := PausePos
  Else If StrOn <> 0 Then
  Begin
    { flux : le silence des manques ne compte pas ; jamais au-dela de
      ce qui a ete lu de l'anneau }
    P := StartFrame + MulDiv(DevDone - SilPlayed, SrcRate, DevRate);
    If P > SrcIdx Then P := SrcIdx;
    If P < StartFrame Then P := StartFrame;
  End
  Else P := StartFrame + MulDiv(DevDone, SrcRate, DevRate);
  { la carte peut avoir lu le silence apres la fin : jamais au-dela }
  If P > EndFrame Then P := EndFrame;
  PlayPos := P;
End;

Procedure PollPlay;
Var Hw, Delta, Now, Ms, Most, Ov : LongInt;
Begin
  If CallDrv(4) <> 0 Then Exit;
  Hw := Req[2];
  Hw := Hw - Hw Mod DevFB;
  If (Hw < 0) Or (Hw >= RingSz) Then Exit;
  Delta := (Hw - LastHw + RingSz) Mod RingSz;
  { une position qui recule un peu (lecture de deux registres de la
    carte a cheval sur un changement de bloc) donnerait presque un tour
    d'anneau : plus des 7/8 de l'anneau d'un coup, alors que la carte
    n'a pas pu en jouer autant depuis la derniere lecture (horloge du
    systeme, + 0,1 s), la position est ecartee. L'horloge ne sert qu'a
    ce cas : la minuterie peut retarder sur la carte (machine virtuelle
    chargee). }
  Now := KGetTickCount;
  Ms := Now - LastTick;
  If (Ms < 0) Or (Ms > 100000) Then Ms := 100000;
  Most := MulDiv(Ms + 100, DevRate, 1000) * DevFB;
  If (Delta > RingSz - RingSz Div 8) And (Delta > Most) Then Exit;
  LastTick := Now;
  LastHw := Hw;
  { carte arretee (aucune progression pendant 3 s) : fin en erreur }
  If Delta = 0 Then Inc(Stall) Else Stall := 0;
  If Stall > 300 Then
  Begin
    Failed := 1; Done := 1;
    Exit;
  End;
  If StrOn <> 0 Then
  Begin
    { flux : la carte a joue Delta octets, qu'on efface derriere elle ;
      si elle a depasse l'ecriture (fil de MDM en retard), elle a joue du
      silence et l'ecriture repart de sa position }
    ZeroDev((Hw - Delta + RingSz) Mod RingSz, Delta);
    If Delta > Filled Then
    Begin
      Ov := (Delta - Filled) Div DevFB;
      SilAdd(DevWritten, Ov);
      DevWritten := DevWritten + Ov;
      WritePos := Hw;
      Filled := Delta;
    End;
  End;
  Filled := Filled - Delta;
  If Filled < 0 Then Filled := 0;
  DevDone := DevDone + Delta Div DevFB;
  If StrOn <> 0 Then SilPop;
  { flux termine : fin quand la carte a joue la derniere trame ecrite }
  If (StrOn <> 0) And (StrEnd <> 0) And (SrcIdx >= StrFed) Then
  Begin
    If EndDev < 0 Then EndDev := DevWritten;
    If DevDone >= EndDev Then
    Begin
      Done := 1;
      Exit;
    End;
  End;
  If DevDone >= NeedDev Then
  Begin
    Done := 1;
    Exit;
  End;
  FillRing(RingSz - Filled);
End;

Procedure PollRecord;
Var Hw, Avail : LongInt;
Begin
  If CallDrv(4) <> 0 Then Exit;
  Hw := Req[2];
  Avail := (Hw - LastHw + RingSz) Mod RingSz;
  If Avail = 0 Then Inc(Stall) Else Stall := 0;
  If Stall > 300 Then
  Begin
    Failed := 1; Done := 1;
    Exit;
  End;
  While Avail >= DevFB Do
  Begin
    GetDev(RingA + LastHw);
    LastHw := LastHw + DevFB;
    If LastHw >= RingSz Then LastHw := 0;
    Avail := Avail - DevFB;
    RecAcc := RecAcc + SrcRate;
    While RecAcc >= DevRate Do
    Begin
      RecAcc := RecAcc - DevRate;
      If RecPos + SrcFB <= RecMax Then
      Begin
        PutSrc(SrcAddr + RecPos);
        RecPos := RecPos + SrcFB;
      End
      Else Done := 1;
    End;
  End;
End;

{ WinPostMsg de PMWIN (charge une fois) }
Function PostReady : Boolean;
Var H : LongInt;
Begin
  If PostFn = 0 Then
  Begin
    H := 0;
    If DosLoadModule(LongInt(@FailBuf), 128, Z('PMWIN'), LongInt(@H)) = 0 Then
      If DosQueryProcAddr(H, 0, Z('WinPostMsg'), LongInt(@PostFn)) <> 0 Then PostFn := 0;
  End;
  PostReady := PostFn <> 0;
End;

Procedure Notify(Code : LongInt);
Begin
  If NotHwnd = 0 Then Exit;
  If PostReady Then
    Dummy := CallPas4(PostFn, NotHwnd, MM_MCINOTIFY, Code Or (NotUser Shl 16), NotDev Or (NotCmd Shl 16));
  NotHwnd := 0;
End;

{ le flux est alimente par deux fils : le fil du flux (AudioThread) et
  celui du programme qui demande la position (Service). PollPlay et
  PollRecord ne doivent jamais s'executer en meme temps (WritePos, Filled,
  SrcIdx : ecriture hors de l'anneau de la carte) : verrou par XCHG }
Var
  PollLock : LongInt;

Function PollTry : Boolean;
Var P, R : LongInt;
Begin
  P := LongInt(@PollLock);
  asm
    push edx
    mov edx,P
    mov eax,1
    xchg eax,[edx]
    mov R,eax
    pop edx
  end;
  PollTry := R = 0;
End;

Procedure PollStep;
Begin
  If PollTry Then
  Begin
    If State = 1 Then PollPlay Else If State = 2 Then PollRecord;
    PollLock := 0;
  End;
End;

Function AudioThread(Param : LongInt) : LongInt;
Begin
  While (StopReq = 0) And (Done = 0) Do
  Begin
    If Paused = 0 Then PollStep;
    If Done = 0 Then Dummy := DosSleep(10);
  End;
  Dummy := CallDrv(5);
  If Failed <> 0 Then Notify($100)
  Else If (Done <> 0) And (StopReq = 0) Then Notify(1)
  Else If NotHwnd <> 0 Then Notify(4);
  State := 0; Paused := 0;
  OvOn := 0; SysPlay := 0;
  ThreadOn := 0;
  AudioThread := 0;
End;

{ arreter le flux en cours (attendre la fin du fil) }
Procedure StopStream;
Var K : LongInt;
Begin
  If ThreadOn = 0 Then
  Begin
    State := 0; Paused := 0;
    Exit;
  End;
  StopReq := 1;
  K := 0;
  While (ThreadOn <> 0) And (K < 300) Do
  Begin
    Dummy := DosSleep(10);
    Inc(K);
  End;
  If ThreadOn <> 0 Then
  Begin
    Dummy := CallDrv(5);
    ThreadOn := 0; State := 0;
  End;
  Paused := 0;
  OvOn := 0; SysPlay := 0;
End;

{ ouvrir la carte au format du son et demarrer (lecture : depuis la
  trame StartFrame) }
Function StartDev(Dir : LongInt) : LongInt;
Begin
  StartDev := MCIERR_NO_CARD;
  { lecture : la carte en stereo meme pour un son mono, pour que la
    balance du melangeur (demande 174) s'entende ; si la carte devait
    pour cela baisser sa frequence (Sound Blaster Pro : 22 050 Hz en
    stereo), elle est rouverte en mono }
  Req[2] := Dir; Req[3] := SrcRate; Req[4] := SrcBits; Req[5] := SrcCh;
  If Dir = 0 Then Req[5] := 2;
  If (CallDrv(2) <> 0) Or (Req[1] <> 0) Then Exit;
  If (Dir = 0) And (SrcCh = 1) And (Req[8] = 2) And (Req[6] < SrcRate) And (Req[6] < 44100) Then
  Begin
    Req[2] := Dir; Req[3] := SrcRate; Req[4] := SrcBits; Req[5] := 1;
    If (CallDrv(2) <> 0) Or (Req[1] <> 0) Then Exit;
  End;
  DevRate := Req[6]; DevBits := Req[7]; DevCh := Req[8]; RingA := Req[9]; RingSz := Req[10];
  If (DevRate <= 0) Or (RingA = 0) Or (RingSz <= 0) Then Exit;
  DevFB := (DevBits Div 8) * DevCh;
  { egaliseur : coefficients pour la frequence de la carte }
  MixInit;
  If DevRate <> EqRate Then EqBuild;
  RingSz := RingSz - RingSz Mod DevFB;
  LastHw := 0; WritePos := 0; Filled := 0; DevDone := 0; RecAcc := 0;
  DevWritten := 0; UnderDev := 0; EndDev := -1; SqHead := 0; SqN := 0;
  If DevBits = 8 Then DevSil := $80 Else DevSil := 0;
  { flux : marge de silence (StrPad) et place laissee derriere la carte }
  StrPad := MulDiv(PadMs, DevRate, 1000) * DevFB;
  If StrPad < 4 * DevFB Then StrPad := 4 * DevFB;
  StrRoom := RingSz - RingSz Div 8;
  StrRoom := StrRoom - StrRoom Mod DevFB;
  If StrPad > StrRoom Then StrPad := StrRoom;
  If Dir = 0 Then
  Begin
    SrcIdx := StartFrame; SrcFrac := 0;
    If StrOn <> 0 Then
    Begin
      NeedDev := $7FFFFFFF;
      ZeroDev(0, RingSz);
    End
    Else NeedDev := MulDiv(EndFrame - StartFrame, DevRate, SrcRate) + 1;
    FillRing(RingSz);
  End;
  LastTick := KGetTickCount;
  If CallDrv(3) <> 0 Then Exit;
  StartDev := 0;
End;

Function Launch(St : LongInt) : LongInt;
Var R : LongInt;
Begin
  StopReq := 0; Done := 0; Paused := 0; Stall := 0; Failed := 0;
  R := StartDev(St - 1);
  If R <> 0 Then
  Begin
    Launch := R;
    Exit;
  End;
  State := St;
  ThreadOn := 1;
  If DosCreateThread(LongInt(@Tid), LongInt(@AudioThread), 0, 0, 16384) <> 0 Then
  Begin
    ThreadOn := 0; State := 0;
    Dummy := CallDrv(5);
    Launch := MCIERR_HARDWARE;
    Exit;
  End;
  Launch := 0;
End;

Procedure SetFormat(Addr, Bytes, Rate, Bits, Ch : LongInt);
Begin
  If (Bits <> 8) And (Bits <> 16) Then Bits := 16;
  If (Ch <> 1) And (Ch <> 2) Then Ch := 1;
  If Rate < 1000 Then Rate := 1000;
  If Rate > 96000 Then Rate := 96000;
  SrcAddr := Addr; SrcBytes := Bytes; SrcRate := Rate; SrcBits := Bits; SrcCh := Ch;
  SrcFB := (Bits Div 8) * Ch;
  SrcFrames := Bytes Div SrcFB;
End;

{ ==================================================================== }
{ Points d'entree internes (Audio numerique)                            }
{ ==================================================================== }

{ nom de la carte (et du pilote) ; rend les possibilites (0 : aucune
  carte, 1 lecture, 2 enregistrement) }
Function MdmAudioInfo(PBuf, Len : LongInt) : LongInt;
Var S : String;
Begin
  If DriverReady Then S := CardName + ' (' + DrvName + '.DLL)'
  Else
  Begin
    S := 'Aucune carte son';
    If DrvWhy <> '' Then S := S + ' (' + DrvWhy + ')';
  End;
  If (PBuf <> 0) And (Len > 0) Then
  Begin
    If Length(S) > Len - 1 Then S := Copy(S, 1, Len - 1);
    PutZ(PBuf, S);
  End;
  If DriverReady Then MdmAudioInfo := DrvCaps Or 1 Else MdmAudioInfo := 0;
End;

{ refaire la detection (Gestionnaire de peripheriques : carte ajoutee ou
  reglee apres coup) ; rend comme MDMAUDIOINFO }
Function MdmDetect(PBuf, Len : LongInt) : LongInt;
Begin
  If (DrvFn = 0) And (State = 0) Then
  Begin
    DrvTries := 0;
    Detect;
  End;
  MdmDetect := MdmAudioInfo(PBuf, Len);
End;

{ jouer Bytes octets du son en PData (format Rate, Bits, Ch) }
Function MdmPlay(PData, Bytes, Rate, Bits, Ch : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := SysKeep;
  StopStream;
  If Not DriverReady Then
  Begin
    MdmPlay := MCIERR_NO_CARD;
    Exit;
  End;
  StrOn := 0;
  SetFormat(PData, Bytes, Rate, Bits, Ch);
  StartFrame := 0; EndFrame := SrcFrames;
  NotHwnd := 0;
  MdmPlay := Launch(1);
  SysResume(K);
End;

{ jouer un flux : le programme ecrit le son (format Rate, Bits, Ch) dans
  l'anneau PRing de RingBytes octets, a la suite (l'octet n du flux est a
  n mod RingBytes), et annonce par MdmFeed ce qu'il a ecrit. Il ne doit
  pas recouvrir ce qui n'a pas encore ete joue (MdmPosition, MdmFeed). }
Function MdmStream(PRing, RingBytes, Rate, Bits, Ch : LongInt) : LongInt;
Var S : String; V, E, K : LongInt;
Begin
  K := SysKeep;
  StopStream;
  If Not DriverReady Then
  Begin
    MdmStream := MCIERR_NO_CARD;
    Exit;
  End;
  SetFormat(PRing, RingBytes, Rate, Bits, Ch);
  If SrcFrames <= 0 Then
  Begin
    MdmStream := MCIERR_OUTOFRANGE;
    Exit;
  End;
  StrOn := 1; StrRing := SrcFrames; StrFed := 0; StrEnd := 0;
  StartFrame := 0; EndFrame := $7FFFFFFF;
  { marge de silence du flux : SET AUDIOLEAD=ms (10 a 300) dans
    CONFIG.SYS, sinon un defaut prudent par pilote (demande 167) : la
    Sound Blaster avance par blocs de son DMA, on lui laisse plus de
    marge qu'aux cartes PCI (bus maitre) }
  If DrvName = 'SBAUDIO' Then PadMs := 60 Else PadMs := 40;
  S := Env('AUDIOLEAD');
  If S <> '' Then
  Begin
    Val(S, V, E);
    If (E = 0) And (V >= 10) And (V <= 300) Then PadMs := V;
  End;
  NotHwnd := 0;
  MdmStream := Launch(1);
  SysResume(K);
End;

{ flux : TotalBytes octets ecrits depuis le debut ; EndFlag <> 0 : fin du
  flux (la lecture s'arrete apres le dernier octet). Rend la position
  jouee (octets du flux). }
Function MdmFeed(TotalBytes, EndFlag : LongInt) : LongInt;
Begin
  If StrOn <> 0 Then
  Begin
    StrFed := TotalBytes Div SrcFB;
    If EndFlag <> 0 Then StrEnd := 1 Else StrEnd := 0;
  End;
  Service;
  If (StrOn <> 0) And (State = 1) Then MdmFeed := PlayPos * SrcFB
  Else MdmFeed := -1;
End;

{ enregistrer au plus MaxBytes octets en PData }
Function MdmRecord(PData, MaxBytes, Rate, Bits, Ch : LongInt) : LongInt;
Begin
  StopStream;
  OvOn := 0; SysPlay := 0;
  If Not DriverReady Then
  Begin
    MdmRecord := MCIERR_NO_CARD;
    Exit;
  End;
  StrOn := 0;
  SetFormat(PData, MaxBytes, Rate, Bits, Ch);
  RecPos := 0; RecMax := MaxBytes - MaxBytes Mod SrcFB;
  NotHwnd := 0;
  MdmRecord := Launch(2);
End;

Function MdmStop : LongInt;
Begin
  StopStream;
  MdmStop := 0;
End;

{ 1 : pause, 0 : reprise }
Function MdmPause(On : LongInt) : LongInt;
Begin
  MdmPause := 0;
  If State = 0 Then Exit;
  If (On <> 0) And (Paused = 0) Then
  Begin
    If State = 1 Then PausePos := PlayPos;
    Paused := 1;
    Dummy := CallDrv(5);
  End
  Else If (On = 0) And (Paused <> 0) Then
  Begin
    If State = 1 Then StartFrame := PausePos;
    Paused := 0; Stall := 0;
    MdmPause := StartDev(State - 1);
  End;
End;

{ le programme qui interroge le flux l'alimente aussi : un programme de
  PM n'est pas preempte, et son fil principal peut priver le fil du flux
  du processeur }
Procedure Service;
Begin
  If (ThreadOn <> 0) And (Paused = 0) And (Done = 0) And (StopReq = 0) Then PollStep;
End;

{ position (octets du son) : lecture, enregistrement }
Function MdmPosition : LongInt;
Begin
  Service;
  If State = 1 Then MdmPosition := PlayPos * SrcFB
  Else If State = 2 Then MdmPosition := RecPos
  Else MdmPosition := -1;
End;

{ 0 arret, 1 lecture, 2 enregistrement ; + 2 en pause }
Function MdmState : LongInt;
Begin
  Service;
  If (State <> 0) And (Paused <> 0) Then MdmState := State + 2 Else MdmState := State;
End;

{ volume 0 a 100 (-1 : le demander) }
Function MdmVolume(V : LongInt) : LongInt;
Begin
  If V >= 0 Then
  Begin
    If V > 100 Then V := 100;
    Volume := V;
    MixGains;
  End;
  MdmVolume := Volume;
End;

{ source de l'enregistrement : Src 0 micro, 1 entree ligne, -1 demander ;
  rend la source choisie, ou -1 si la carte (son pilote) ne sait pas la
  choisir ou s'il n'y a pas de carte. Le pilote la garde pour les
  enregistrements suivants (commande 8 ENTREE). }
Function MdmInput(Src : LongInt) : LongInt;
Begin
  MdmInput := -1;
  If Not DriverReady Then Exit;
  If (Src = 0) Or (Src = 1) Then
  Begin
    Req[2] := Src;
    If (CallDrv(8) <> 0) Or (Req[1] <> 0) Then Exit;
    InputSrc := Src;
  End;
  MdmInput := InputSrc;
End;

{ format de la carte pendant le flux : frequence, bits, canaux }
Function MdmCardFormat(PRate, PBits, PCh : LongInt) : LongInt;
Begin
  If PRate <> 0 Then WrL(PRate, DevRate);
  If PBits <> 0 Then WrL(PBits, DevBits);
  If PCh <> 0 Then WrL(PCh, DevCh);
  MdmCardFormat := State;
End;

{ ==================================================================== }
{ Melangeur et sons du systeme : points d'entree (demande 174)          }
{ ==================================================================== }

{ MDMMIXER(Cmd, Idx, Val) :
    0 lire le reglage Idx (MX_*, 0 a 21)
    1 le changer (Val, borne) : s'applique tout de suite a tout le
      systeme (gains, egaliseur, melangeur de la carte), sans l'ecrire
    2 ecrire les reglages dans OS2.INI     3 les relire d'OS2.INI
    4 voies du melangeur de la carte (bit n : voie n du pilote ; 0 :
      pas de carte ou pas de melangeur : tout est logiciel)
    5 reglages par defaut (non ecrits)
    6 part du processeur prise par l'egaliseur, pour mille, depuis la
      derniere remise a zero (cycles RDTSC)
    7 meme chose pour tout le remplissage de la carte (conversion,
      melange, egaliseur)        8 remise a zero des mesures 6 et 7
    9 etages actifs de l'egaliseur  10 frequence des coefficients
    11 hote des sons du systeme : fenetre Idx (0 : aucun), message Val
      (PMSHELL.EXE, fenetre du bureau) }
Function MdmMixer(Cmd, Idx, Val : LongInt) : LongInt;
Var K : LongInt; W : Int64;
Begin
  MixInit;
  MdmMixer := 0;
  Case Cmd Of
    0 : If (Idx >= 0) And (Idx < MX_N) Then MdmMixer := Mix[Idx] Else MdmMixer := -1;
    1 :
      If (Idx >= 0) And (Idx < MX_N) Then
      Begin
        Mix[Idx] := MixClamp(Idx, Val);
        MixGains;
        If (Idx >= MX_EQON) And (Idx <= MX_EQ0 + 9) Then EqBuild Else MixHw;
        MdmMixer := Mix[Idx];
      End
      Else MdmMixer := -1;
    2 : MixSave;
    3 :
      Begin
        MixLoad;
        MixApply;
        For K := 0 To NSYSEV - 1 Do SysKnown[K] := 0;
      End;
    4 :
      Begin
        If DrvFn <> 0 Then MdmMixer := HwMask;
      End;
    5 :
      Begin
        For K := 0 To MX_N - 1 Do Mix[K] := MixDef[K];
        MixApply;
      End;
    6, 7 :
      Begin
        W := Tsc64 - CycT0;
        If W > 0 Then
        Begin
          If Cmd = 6 Then MdmMixer := LongInt((CycEq * 1000) Div W)
          Else MdmMixer := LongInt((CycFill * 1000) Div W);
        End;
      End;
    8 :
      Begin
        CycEq := 0; CycFill := 0; CycT0 := Tsc64;
      End;
    9 : MdmMixer := EqN;
    10 : MdmMixer := EqRate;
    11 :
      Begin
        SysHost := Idx; SysHostMsg := Val;
      End;
  Else
    MdmMixer := -1;
  End;
End;

{ fichier WAV d'un evenement (OS2.INI, MMPM2_AlarmSounds ; sans cle : son
  par defaut C:\SYS*.WAV ; chaine vide : aucun) }
Function SysFile(Ev : LongInt) : String;
Var S : String;
Begin
  SysFile := '';
  If (Ev < 0) Or (Ev >= NSYSEV) Then Exit;
  If SysKnown[Ev] <> 0 Then
  Begin
    SysFile := SysCache[Ev];
    Exit;
  End;
  S := IniGet('MMPM2_AlarmSounds', IStr(Ev), '*');
  If S = '*' Then
  Begin
    If SysDefFile[Ev] <> '' Then S := 'C:\' + SysDefFile[Ev] Else S := '';
  End;
  SysCache[Ev] := Copy(S, 1, 79); SysKnown[Ev] := 1;
  SysFile := S;
End;

{ charger un WAV (PCM 8 ou 16 bits, mono ou stereo) dans le tampon des
  sons du systeme (tronque a SYSMAX octets) }
Function SysLoad(F : String) : LongInt;
Var H, A, N, Id, Sz, Pos0, Fmt, Got, Rate, Bits, Ch : LongInt; HaveFmt : Boolean;
Begin
  SysLoad := MCIERR_FILE_NOT_FOUND;
  SysName := ''; SysFrames := 0;
  H := 0; A := 0;
  If DosOpen(Z(F), LongInt(@H), LongInt(@A), 0, 0, $01, $40, 0) <> 0 Then Exit;
  SysLoad := MCIERR_INVALID_FILE;
  N := 0;
  If (DosRead(H, LongInt(@Hdr), 12, LongInt(@N)) <> 0) Or (N <> 12) Or (RdL(LongInt(@Hdr)) <> $46464952) Or
     (RdL(LongInt(@Hdr) + 8) <> $45564157) Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  Pos0 := 12; HaveFmt := False; Rate := 0; Bits := 0; Ch := 0; Id := 0;
  Repeat
    N := 0;
    If (DosRead(H, LongInt(@Hdr), 8, LongInt(@N)) <> 0) Or (N <> 8) Then
    Begin
      Dummy := DosClose(H);
      Exit;
    End;
    Id := RdL(LongInt(@Hdr)); Sz := RdL(LongInt(@Hdr) + 4);
    Pos0 := Pos0 + 8;
    If Id = $20746D66 Then
    Begin
      N := 0;
      Dummy := DosRead(H, LongInt(@Hdr) + 8, 16, LongInt(@N));
      Fmt := RdW(LongInt(@Hdr) + 8);
      Ch := RdW(LongInt(@Hdr) + 10);
      Rate := RdL(LongInt(@Hdr) + 12);
      Bits := RdW(LongInt(@Hdr) + 22);
      If (Fmt <> 1) Or ((Bits <> 8) And (Bits <> 16)) Or (Ch < 1) Or (Ch > 2) Or (Rate < 1000) Then
      Begin
        Dummy := DosClose(H);
        Exit;
      End;
      HaveFmt := True;
    End;
    If Id <> $61746164 Then
    Begin
      Pos0 := Pos0 + ((Sz + 1) And Not 1);
      Dummy := DosSetFilePtr(H, Pos0, 0, LongInt(@N));
    End;
  Until Id = $61746164;
  If Not HaveFmt Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  If (Sz < 0) Or (Sz > SYSMAX) Then Sz := SYSMAX;
  Got := 0;
  Dummy := DosRead(H, LongInt(@SysBuf), Sz, LongInt(@Got));
  Dummy := DosClose(H);
  SysRate := Rate; SysBits := Bits; SysCh := Ch;
  SysFB := (Bits Div 8) * Ch;
  SysFrames := Got Div SysFB;
  If SysFrames <= 0 Then Exit;
  SysName := UpStr(F);
  SysLoad := 0;
End;

{ un programme commence a jouer : la fin du son du systeme en cours
  (joue comme un flux) continuera en superposition ; rend sa trame, -1 }
Function SysKeep : LongInt;
Begin
  SysKeep := -1;
  If (SysPlay <> 0) And (State = 1) And (Done = 0) And (SrcIdx < SysFrames) Then SysKeep := SrcIdx
  Else If (OvOn <> 0) And (State = 1) Then SysKeep := OvIdx;
End;

Procedure SysResume(K : LongInt);
Begin
  If (K >= 0) And (State = 1) Then
  Begin
    OvIdx := K; OvFrac := 0; OvOn := 1;
  End;
End;

{ jouer le tampon des sons du systeme comme un flux (pas de son en cours) }
Function SysStart : LongInt;
Var R : LongInt;
Begin
  StrOn := 1;
  SetFormat(LongInt(@SysBuf), SysFrames * SysFB, SysRate, SysBits, SysCh);
  StrRing := SrcFrames; StrFed := SrcFrames; StrEnd := 1;
  StartFrame := 0; EndFrame := $7FFFFFFF;
  If DrvName = 'SBAUDIO' Then PadMs := 60 Else PadMs := 40;
  NotHwnd := 0;
  OvOn := 0;
  SysPlay := 1;
  R := Launch(1);
  If R <> 0 Then SysPlay := 0;
  SysStart := R;
End;

{ MDMSYSSOUND(Ev, PFile) : jouer le son de l'evenement Ev (0 a 12) ou,
  Ev = -1, le fichier WAV PFile (Ecouter de l'objet Son) ; 1000 + Ev :
  appel de l'hote (joue ici, sans le renvoyer), 999 : fichier SysReq }
Function MdmSysSound(Ev, PFile : LongInt) : LongInt;
Var F : String; R : LongInt; Direct : Boolean;
Begin
  MixInit;
  MdmSysSound := 1;
  Direct := Ev >= 999;
  If Ev = 999 Then F := SysReq
  Else
  Begin
    If Direct Then Ev := Ev - 1000;
    If Ev >= 0 Then
    Begin
      If (Ev >= NSYSEV) Or (Mix[MX_SYSON] = 0) Then Exit;
      F := SysFile(Ev);
    End
    Else If PFile <> 0 Then F := GetZ(PFile)
    Else F := '';
  End;
  If F = '' Then Exit;
  If Not DriverReady Then
  Begin
    MdmSysSound := MCIERR_NO_CARD;
    Exit;
  End;
  { carte occupee par un enregistrement ou un son en pause }
  If (State <> 0) And (SysPlay = 0) And ((State <> 1) Or (Paused <> 0)) Then
  Begin
    MdmSysSound := 2;
    Exit;
  End;
  { un fil de lecture est necessaire : l'hote s'en charge }
  If (Not Direct) And (SysHost <> 0) And Not ((State = 1) And (SysPlay = 0)) Then
  Begin
    SysReq := Copy(F, 1, 79);
    If PostReady Then
      If CallPas4(PostFn, SysHost, SysHostMsg, -1, 0) <> 0 Then
      Begin
        MdmSysSound := 0;
        Exit;
      End;
    SysHost := 0;
  End;
  If (UpStr(F) <> SysName) Or (SysFrames = 0) Then
  Begin
    OvOn := 0;
    R := SysLoad(F);
    If R <> 0 Then
    Begin
      MdmSysSound := R;
      Exit;
    End;
  End;
  MdmSysSound := 0;
  If (State = 1) And (SysPlay = 0) Then
  Begin
    { un programme joue : superposition }
    OvIdx := 0; OvFrac := 0; OvOn := 1;
    Exit;
  End;
  If (State = 1) And (SysPlay <> 0) And (Done = 0) And (StopReq = 0) And (ThreadOn <> 0) Then
  Begin
    { un son du systeme joue deja : il est remplace (le fil continue) }
    SetFormat(LongInt(@SysBuf), SysFrames * SysFB, SysRate, SysBits, SysCh);
    StrRing := SrcFrames; StrFed := SrcFrames; StrEnd := 1;
    SrcIdx := 0; SrcFrac := 0; EndDev := -1;
    Exit;
  End;
  StopStream;
  MdmSysSound := SysStart;
End;

{ MDMSOUNDFILE(Ev, PBuf, Len, SetIt) : fichier WAV de l'evenement Ev
  (SetIt = 0 : copie dans PBuf ; 1 : PBuf devient le fichier, ecrit
  dans OS2.INI ; chaine vide : aucun son ; 2 : son par defaut). Rend la
  longueur du nom, -1 si Ev est invalide. }
Function MdmSoundFile(Ev, PBuf, Len, SetIt : LongInt) : LongInt;
Var S : String;
Begin
  MdmSoundFile := -1;
  If (Ev < 0) Or (Ev >= NSYSEV) Then Exit;
  If SetIt <> 0 Then SysKnown[Ev] := 0;
  If SetIt = 1 Then IniPut('MMPM2_AlarmSounds', IStr(Ev), GetZ(PBuf))
  Else If (SetIt = 2) And PrfReady Then
  Begin
    PutZ(LongInt(@IniApp), 'MMPM2_AlarmSounds'); PutZ(LongInt(@IniKey), IStr(Ev));
    Dummy := CallPas4(PrfW, -1, LongInt(@IniApp), LongInt(@IniKey), 0);
  End;
  S := SysFile(Ev);
  If (SetIt = 0) And (PBuf <> 0) And (Len > 0) Then
  Begin
    If Length(S) > Len - 1 Then S := Copy(S, 1, Len - 1);
    PutZ(PBuf, S);
  End;
  MdmSoundFile := Length(S);
End;

{ ==================================================================== }
{ Fichiers WAV                                                          }
{ ==================================================================== }

{ charger un fichier RIFF WAVE (PCM) dans l'appareil D }
Function LoadWav(D : LongInt; F : String) : LongInt;
Var H, A, N, Id, Sz, Pos0, Fmt, Got, Blk : LongInt; HaveFmt : Boolean;
Begin
  LoadWav := MCIERR_FILE_NOT_FOUND;
  H := 0; A := 0;
  If DosOpen(Z(F), LongInt(@H), LongInt(@A), 0, 0, $01, $40, 0) <> 0 Then Exit;
  LoadWav := MCIERR_INVALID_FILE;
  N := 0;
  If (DosRead(H, LongInt(@Hdr), 12, LongInt(@N)) <> 0) Or (N <> 12) Or (RdL(LongInt(@Hdr)) <> $46464952) Or
     (RdL(LongInt(@Hdr) + 8) <> $45564157) Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  Pos0 := 12; HaveFmt := False;
  Repeat
    N := 0;
    If (DosRead(H, LongInt(@Hdr), 8, LongInt(@N)) <> 0) Or (N <> 8) Then
    Begin
      Dummy := DosClose(H);
      Exit;
    End;
    Id := RdL(LongInt(@Hdr)); Sz := RdL(LongInt(@Hdr) + 4);
    Pos0 := Pos0 + 8;
    If Id = $20746D66 Then
    Begin
      { 'fmt ' : format PCM }
      N := 0;
      Dummy := DosRead(H, LongInt(@Hdr) + 8, 16, LongInt(@N));
      Fmt := RdW(LongInt(@Hdr) + 8);
      DCh[D] := RdW(LongInt(@Hdr) + 10);
      DRate[D] := RdL(LongInt(@Hdr) + 12);
      DBits[D] := RdW(LongInt(@Hdr) + 22);
      If (Fmt <> 1) Or ((DBits[D] <> 8) And (DBits[D] <> 16)) Or (DCh[D] < 1) Or (DCh[D] > 2) Then
      Begin
        Dummy := DosClose(H);
        Exit;
      End;
      HaveFmt := True;
      Pos0 := Pos0 + ((Sz + 1) And Not 1);
      Dummy := DosSetFilePtr(H, Pos0, 0, LongInt(@N));
    End
    Else If Id <> $61746164 Then
    Begin
      Pos0 := Pos0 + ((Sz + 1) And Not 1);
      Dummy := DosSetFilePtr(H, Pos0, 0, LongInt(@N));
    End;
  Until Id = $61746164;
  If Not HaveFmt Then
  Begin
    Dummy := DosClose(H);
    Exit;
  End;
  { 'data' : le son }
  Blk := 0;
  If DosAllocMem(LongInt(@Blk), Sz + 4096, $13) <> 0 Then
  Begin
    Dummy := DosClose(H);
    LoadWav := MCIERR_OUT_OF_MEMORY;
    Exit;
  End;
  Got := 0;
  Dummy := DosRead(H, Blk, Sz, LongInt(@Got));
  Dummy := DosClose(H);
  DData[D] := Blk; DCap[D] := Sz + 4096; DBytes[D] := Got;
  LoadWav := 0;
End;

Function SaveWav(D : LongInt; F : String) : LongInt;
Var H, A, N, FB : LongInt;
Begin
  SaveWav := MCIERR_FILE_NOT_SAVED;
  H := 0; A := 0;
  If DosOpen(Z(F), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then Exit;
  FB := (DBits[D] Div 8) * DCh[D];
  WrL(LongInt(@Hdr), $46464952); WrL(LongInt(@Hdr) + 4, 36 + DBytes[D]);
  WrL(LongInt(@Hdr) + 8, $45564157); WrL(LongInt(@Hdr) + 12, $20746D66);
  WrL(LongInt(@Hdr) + 16, 16); WrW(LongInt(@Hdr) + 20, 1); WrW(LongInt(@Hdr) + 22, DCh[D]);
  WrL(LongInt(@Hdr) + 24, DRate[D]); WrL(LongInt(@Hdr) + 28, DRate[D] * FB);
  WrW(LongInt(@Hdr) + 32, FB); WrW(LongInt(@Hdr) + 34, DBits[D]);
  WrL(LongInt(@Hdr) + 36, $61746164); WrL(LongInt(@Hdr) + 40, DBytes[D]);
  N := 0;
  Dummy := DosWrite(H, LongInt(@Hdr), 44, LongInt(@N));
  If DBytes[D] > 0 Then Dummy := DosWrite(H, DData[D], DBytes[D], LongInt(@N));
  Dummy := DosClose(H);
  SaveWav := 0;
End;

{ ==================================================================== }
{ Interface de chaines MCI                                              }
{ ==================================================================== }

Var
  Tok : Array[0..23] Of String[79];
  NTok : LongInt;
  RetS : String;

Procedure Tokenize(S : String);
Var K : LongInt; T : String; Q : Boolean;
Begin
  NTok := 0;
  K := 1;
  While (K <= Length(S)) And (NTok < 24) Do
  Begin
    While (K <= Length(S)) And (S[K] <= ' ') Do Inc(K);
    If K > Length(S) Then Break;
    T := '';
    Q := S[K] = '"';
    If Q Then
    Begin
      Inc(K);
      While (K <= Length(S)) And (S[K] <> '"') Do
      Begin
        T := T + S[K];
        Inc(K);
      End;
      Inc(K);
    End
    Else
      While (K <= Length(S)) And (S[K] > ' ') Do
      Begin
        T := T + S[K];
        Inc(K);
      End;
    Tok[NTok] := T;
    Inc(NTok);
  End;
End;

Function TokU(I : LongInt) : String;
Begin
  If I < NTok Then TokU := UpStr(Tok[I]) Else TokU := '';
End;

{ appareil d'apres son alias ou son numero }
Function FindDev(S : String) : LongInt;
Var K, V, C : LongInt;
Begin
  FindDev := -1;
  S := UpStr(S);
  Val(S, V, C);
  If (C = 0) And (V >= 1) And (V <= MAXDEV) And (DUse[V - 1] <> 0) Then
  Begin
    FindDev := V - 1;
    Exit;
  End;
  For K := 0 To MAXDEV - 1 Do
    If (DUse[K] <> 0) And (DAlias[K] = S) Then FindDev := K;
End;

Function DevFB0(D : LongInt) : LongInt;
Begin
  DevFB0 := (DBits[D] Div 8) * DCh[D];
End;

{ position (en trames) -> unite de l'appareil, et l'inverse }
Function ToUnits(D, Fr : LongInt) : LongInt;
Begin
  Case DTime[D] Of
    1 : ToUnits := Fr;
    2 : ToUnits := Fr * DevFB0(D);
  Else
    ToUnits := MulDiv(Fr, 1000, DRate[D]);
  End;
End;

Function FromUnits(D, U : LongInt) : LongInt;
Begin
  Case DTime[D] Of
    1 : FromUnits := U;
    2 : FromUnits := U Div DevFB0(D);
  Else
    FromUnits := MulDiv(U, DRate[D], 1000);
  End;
End;

{ l'appareil D est-il celui du flux en cours ? }
Function Streaming(D : LongInt) : Boolean;
Begin
  Streaming := (State <> 0) And (NotDev = D + 1) And (SrcAddr = DData[D]);
End;

Procedure SyncPos(D : LongInt);
Begin
  If Streaming(D) Then
  Begin
    If State = 1 Then DPos[D] := PlayPos
    Else DPos[D] := DPos[D] + 0;
  End;
End;

Function NumArg(K : LongInt; Var V : LongInt) : Boolean;
Var C : LongInt;
Begin
  Val(Tok[K], V, C);
  NumArg := (K < NTok) And (C = 0);
End;

Function CmdOpen(PRet : LongInt) : LongInt;
Var D, K : LongInt; Elem, Alias, T : String;
Begin
  CmdOpen := MCIERR_MISSING_PARAMETER;
  If NTok < 2 Then Exit;
  Elem := Tok[1]; Alias := '';
  K := 2;
  While K < NTok Do
  Begin
    T := TokU(K);
    If (T = 'ALIAS') And (K + 1 < NTok) Then
    Begin
      Alias := UpStr(Tok[K + 1]);
      Inc(K);
    End
    Else If (T = 'TYPE') And (K + 1 < NTok) Then
    Begin
      If TokU(K + 1) <> 'WAVEAUDIO' Then
      Begin
        CmdOpen := MCIERR_INVALID_DEVICE_NAME;
        Exit;
      End;
      Inc(K);
    End
    Else If (T <> 'SHAREABLE') And (T <> 'WAIT') And (T <> 'NOTIFY') And (T <> 'READONLY') Then
    Begin
      CmdOpen := MCIERR_UNRECOGNIZED_KEYWORD;
      Exit;
    End;
    Inc(K);
  End;
  If (Alias <> '') And (FindDev(Alias) >= 0) Then
  Begin
    CmdOpen := MCIERR_DUPLICATE_ALIAS;
    Exit;
  End;
  D := -1;
  For K := MAXDEV - 1 DownTo 0 Do
    If DUse[K] = 0 Then D := K;
  If D < 0 Then
  Begin
    CmdOpen := MCIERR_DEVICE_LOCKED;
    Exit;
  End;
  DData[D] := 0; DCap[D] := 0; DBytes[D] := 0; DPos[D] := 0; DTime[D] := 0;
  DRate[D] := 11025; DBits[D] := 8; DCh[D] := 1; DFile[D] := '';
  T := UpStr(Elem);
  If (T = 'WAVEAUDIO') Or (T = 'NEW') Then
  Begin
    K := 0;
    If DosAllocMem(LongInt(@K), NEWCAP, $13) <> 0 Then
    Begin
      CmdOpen := MCIERR_OUT_OF_MEMORY;
      Exit;
    End;
    DData[D] := K; DCap[D] := NEWCAP;
  End
  Else
  Begin
    K := LoadWav(D, Elem);
    If K <> 0 Then
    Begin
      CmdOpen := K;
      Exit;
    End;
    DFile[D] := Elem;
  End;
  If Alias = '' Then Alias := IStr(D + 1);
  DAlias[D] := Alias;
  DUse[D] := 1;
  RetS := IStr(D + 1);
  CmdOpen := 0;
End;

Procedure CloseDev(D : LongInt);
Begin
  If Streaming(D) Then StopStream;
  If DData[D] <> 0 Then Dummy := DosFreeMem(DData[D]);
  DData[D] := 0; DUse[D] := 0;
End;

{ jouer ou enregistrer (Rec) : from, to, wait, notify }
Function CmdPlayRec(D : LongInt; Rec : Boolean; Hwnd, User : LongInt) : LongInt;
Var K, V, Fr, ToF : LongInt; T : String; Wait, Nfy : Boolean;
Begin
  CmdPlayRec := 0;
  SyncPos(D);
  Fr := DPos[D];
  If Rec Then ToF := DCap[D] Div DevFB0(D) Else ToF := DBytes[D] Div DevFB0(D);
  Wait := False; Nfy := False;
  K := 2;
  While K < NTok Do
  Begin
    T := TokU(K);
    If (T = 'FROM') And NumArg(K + 1, V) Then
    Begin
      Fr := FromUnits(D, V);
      Inc(K);
    End
    Else If (T = 'TO') And NumArg(K + 1, V) Then
    Begin
      ToF := FromUnits(D, V);
      Inc(K);
    End
    Else If T = 'WAIT' Then Wait := True
    Else If T = 'NOTIFY' Then Nfy := True
    Else If (T <> 'INSERT') And (T <> 'OVERWRITE') Then
    Begin
      CmdPlayRec := MCIERR_UNRECOGNIZED_KEYWORD;
      Exit;
    End;
    Inc(K);
  End;
  If Not DriverReady Then
  Begin
    CmdPlayRec := MCIERR_NO_CARD;
    Exit;
  End;
  StopStream;
  If Rec Then
  Begin
    If ToF > DCap[D] Div DevFB0(D) Then ToF := DCap[D] Div DevFB0(D);
    If (Fr < 0) Or (Fr >= ToF) Then
    Begin
      CmdPlayRec := MCIERR_OUTOFRANGE;
      Exit;
    End;
    SetFormat(DData[D] + Fr * DevFB0(D), (ToF - Fr) * DevFB0(D), DRate[D], DBits[D], DCh[D]);
    RecPos := 0; RecMax := SrcBytes;
    NotDev := D + 1; NotCmd := MCI_RECORD;
  End
  Else
  Begin
    If ToF > DBytes[D] Div DevFB0(D) Then ToF := DBytes[D] Div DevFB0(D);
    If (Fr < 0) Or (Fr > ToF) Then
    Begin
      CmdPlayRec := MCIERR_OUTOFRANGE;
      Exit;
    End;
    SetFormat(DData[D], DBytes[D], DRate[D], DBits[D], DCh[D]);
    StartFrame := Fr; EndFrame := ToF;
    NotDev := D + 1; NotCmd := MCI_PLAY;
  End;
  If Nfy Then
  Begin
    NotHwnd := Hwnd; NotUser := User;
  End
  Else NotHwnd := 0;
  If Rec Then V := Launch(2) Else V := Launch(1);
  If V <> 0 Then
  Begin
    CmdPlayRec := V;
    Exit;
  End;
  If Rec Then DMine[D] := Fr;
  If Wait Then
  Begin
    While ThreadOn <> 0 Do Dummy := DosSleep(20);
    If Failed <> 0 Then CmdPlayRec := MCIERR_HARDWARE;
    If Rec Then
    Begin
      DPos[D] := Fr + RecPos Div DevFB0(D);
      If DPos[D] * DevFB0(D) > DBytes[D] Then DBytes[D] := DPos[D] * DevFB0(D);
    End
    Else DPos[D] := ToF;
  End;
End;

{ fin d'un enregistrement : la taille du son suit ce qui a ete enregistre }
Procedure EndRecord(D : LongInt);
Begin
  If Streaming(D) And (State = 2) Then
  Begin
    DPos[D] := DMine[D] + RecPos Div DevFB0(D);
    StopStream;
    If DPos[D] * DevFB0(D) > DBytes[D] Then DBytes[D] := DPos[D] * DevFB0(D);
  End;
End;

Function CmdStatus(D : LongInt) : LongInt;
Var T : String;
Begin
  CmdStatus := 0;
  T := '';
  For Dummy := 2 To NTok - 1 Do
  Begin
    If T <> '' Then T := T + ' ';
    T := T + TokU(Dummy);
  End;
  If (State = 0) Or Not Streaming(D) Then
  Else If State = 1 Then DPos[D] := PlayPos
  Else DPos[D] := DMine[D] + RecPos Div DevFB0(D);
  If T = 'LENGTH' Then RetS := IStr(ToUnits(D, DBytes[D] Div DevFB0(D)))
  Else If T = 'POSITION' Then RetS := IStr(ToUnits(D, DPos[D]))
  Else If T = 'MODE' Then
  Begin
    If Not Streaming(D) Then RetS := 'stopped'
    Else If Paused <> 0 Then RetS := 'paused'
    Else If State = 1 Then RetS := 'playing'
    Else RetS := 'recording';
  End
  Else If T = 'READY' Then
  Begin
    If DriverReady Then RetS := 'TRUE' Else RetS := 'FALSE';
  End
  Else If T = 'VOLUME' Then RetS := IStr(Volume) + ':' + IStr(Volume)
  Else If T = 'NUMBER OF CHANNELS' Then RetS := IStr(DCh[D])
  Else If (T = 'SAMPLES PER SECOND') Or (T = 'SAMPLESPERSEC') Then RetS := IStr(DRate[D])
  Else If (T = 'BITS PER SAMPLE') Or (T = 'BITSPERSAMPLE') Then RetS := IStr(DBits[D])
  Else If T = 'TIME FORMAT' Then
  Begin
    Case DTime[D] Of
      1 : RetS := 'samples';
      2 : RetS := 'bytes';
    Else
      RetS := 'milliseconds';
    End;
  End
  Else If T = 'MEDIA PRESENT' Then RetS := 'TRUE'
  Else CmdStatus := MCIERR_UNRECOGNIZED_KEYWORD;
End;

Function CmdSet(D : LongInt) : LongInt;
Var K, V : LongInt; T : String;
Begin
  CmdSet := 0;
  K := 2;
  While K < NTok Do
  Begin
    T := TokU(K);
    If (T = 'TIME') And (TokU(K + 1) = 'FORMAT') Then
    Begin
      T := TokU(K + 2);
      If (T = 'MILLISECONDS') Or (T = 'MS') Then DTime[D] := 0
      Else If T = 'SAMPLES' Then DTime[D] := 1
      Else If T = 'BYTES' Then DTime[D] := 2
      Else
      Begin
        CmdSet := MCIERR_UNRECOGNIZED_KEYWORD;
        Exit;
      End;
      K := K + 3;
    End
    Else If (T = 'AUDIO') And (TokU(K + 1) = 'VOLUME') And NumArg(K + 2, V) Then
    Begin
      Dummy := MdmVolume(V);
      K := K + 3;
    End
    Else If ((T = 'CHANNELS') Or (T = 'SAMPLESPERSEC') Or (T = 'BITSPERSAMPLE')) And NumArg(K + 1, V) Then
    Begin
      If DBytes[D] <> 0 Then
      Begin
        CmdSet := MCIERR_OUTOFRANGE;
        Exit;
      End;
      If (T = 'CHANNELS') And ((V = 1) Or (V = 2)) Then DCh[D] := V
      Else If (T = 'SAMPLESPERSEC') And (V >= 4000) And (V <= 48000) Then DRate[D] := V
      Else If (T = 'BITSPERSAMPLE') And ((V = 8) Or (V = 16)) Then DBits[D] := V
      Else
      Begin
        CmdSet := MCIERR_OUTOFRANGE;
        Exit;
      End;
      K := K + 2;
    End
    Else If (T = 'WAIT') Or (T = 'NOTIFY') Then Inc(K)
    Else
    Begin
      CmdSet := MCIERR_UNRECOGNIZED_KEYWORD;
      Exit;
    End;
  End;
End;

Function MciSendString(PCmd, PRet, RetLen, Hwnd, User : LongInt) : LongInt;
Var Cmd, T : String; D, R, K, V : LongInt;
Begin
  RetS := '';
  R := 0;
  Tokenize(GetZ(PCmd));
  If NTok = 0 Then R := MCIERR_MISSING_COMMAND_STRING
  Else
  Begin
    Cmd := TokU(0);
    If Cmd = 'OPEN' Then R := CmdOpen(PRet)
    Else If Cmd = 'SYSINFO' Then
    Begin
      T := TokU(2);
      If T = 'QUANTITY' Then RetS := '1'
      Else If (T = 'NAME') Or (T = 'INSTALLNAME') Then RetS := 'waveaudio01'
      Else R := MCIERR_UNRECOGNIZED_KEYWORD;
    End
    Else If (Cmd = 'CLOSE') And (TokU(1) = 'ALL') Then
    Begin
      For K := 0 To MAXDEV - 1 Do
        If DUse[K] <> 0 Then CloseDev(K);
    End
    Else If Pos(' ' + Cmd + ' ', ' CLOSE PLAY RECORD STOP PAUSE RESUME SEEK STATUS SET SAVE INFO CAPABILITY ') = 0 Then
      R := MCIERR_UNRECOGNIZED_COMMAND
    Else
    Begin
      If NTok < 2 Then D := -1 Else D := FindDev(Tok[1]);
      If D < 0 Then R := MCIERR_INVALID_DEVICE_ID
      Else If Cmd = 'CLOSE' Then CloseDev(D)
      Else If Cmd = 'PLAY' Then
      Begin
        EndRecord(D);
        R := CmdPlayRec(D, False, Hwnd, User);
      End
      Else If Cmd = 'RECORD' Then R := CmdPlayRec(D, True, Hwnd, User)
      Else If Cmd = 'STOP' Then
      Begin
        If Streaming(D) And (State = 1) Then
        Begin
          DPos[D] := PlayPos;
          StopStream;
        End
        Else EndRecord(D);
      End
      Else If Cmd = 'PAUSE' Then
      Begin
        If Streaming(D) Then Dummy := MdmPause(1);
      End
      Else If Cmd = 'RESUME' Then
      Begin
        If Streaming(D) Then R := MdmPause(0);
      End
      Else If Cmd = 'SEEK' Then
      Begin
        If Streaming(D) Then
        Begin
          EndRecord(D);
          StopStream;
        End;
        T := TokU(3);
        If TokU(2) <> 'TO' Then R := MCIERR_MISSING_PARAMETER
        Else If T = 'START' Then DPos[D] := 0
        Else If T = 'END' Then DPos[D] := DBytes[D] Div DevFB0(D)
        Else If NumArg(3, V) Then
        Begin
          V := FromUnits(D, V);
          If (V < 0) Or (V > DBytes[D] Div DevFB0(D)) Then R := MCIERR_OUTOFRANGE Else DPos[D] := V;
        End
        Else R := MCIERR_MISSING_PARAMETER;
      End
      Else If Cmd = 'STATUS' Then R := CmdStatus(D)
      Else If Cmd = 'SET' Then R := CmdSet(D)
      Else If Cmd = 'SAVE' Then
      Begin
        EndRecord(D);
        If NTok >= 3 Then
        Begin
          T := Tok[2];
          If UpStr(T) = 'WAIT' Then T := DFile[D];
        End
        Else T := DFile[D];
        If T = '' Then R := MCIERR_MISSING_PARAMETER
        Else
        Begin
          R := SaveWav(D, T);
          If R = 0 Then DFile[D] := T;
        End;
      End
      Else If Cmd = 'INFO' Then
      Begin
        T := TokU(2);
        If T = 'PRODUCT' Then
        Begin
          If DriverReady Then RetS := CardName Else RetS := 'Audio numerique (aucune carte)';
        End
        Else If T = 'FILE' Then RetS := DFile[D]
        Else R := MCIERR_UNRECOGNIZED_KEYWORD;
      End
      Else If Cmd = 'CAPABILITY' Then
      Begin
        T := TokU(2) + ' ' + TokU(3);
        If T = 'DEVICE TYPE' Then RetS := 'waveaudio'
        Else If (T = 'CAN PLAY') Or (T = 'HAS AUDIO') Or (T = 'CAN SAVE') Or (T = 'USES FILES') Or
                (T = 'CAN RECORD') Then
        Begin
          If (T = 'CAN RECORD') And ((Not DriverReady) Or ((DrvCaps And 2) = 0)) Then RetS := 'FALSE'
          Else If (T = 'CAN PLAY') And Not DriverReady Then RetS := 'FALSE'
          Else RetS := 'TRUE';
        End
        Else R := MCIERR_UNRECOGNIZED_KEYWORD;
      End
      Else R := MCIERR_UNRECOGNIZED_COMMAND;
    End;
  End;
  If (PRet <> 0) And (RetLen > 0) Then
  Begin
    If Length(RetS) > RetLen - 1 Then RetS := Copy(RetS, 1, RetLen - 1);
    PutZ(PRet, RetS);
  End;
  MciSendString := R;
End;

Function MciGetErrorString(Err, PBuf, Len : LongInt) : LongInt;
Var S : String;
Begin
  Case Err Of
    0 : S := 'Commande reussie.';
    MCIERR_INVALID_DEVICE_ID : S := 'Appareil inconnu (numero ou alias).';
    MCIERR_MISSING_COMMAND_STRING : S := 'Commande vide.';
    MCIERR_UNRECOGNIZED_KEYWORD : S := 'Mot cle inconnu dans la commande.';
    MCIERR_UNRECOGNIZED_COMMAND : S := 'Commande inconnue.';
    MCIERR_HARDWARE : S := 'Erreur de la carte son.';
    MCIERR_INVALID_DEVICE_NAME : S := 'Type d''appareil inconnu (seul waveaudio est pris en charge).';
    MCIERR_OUT_OF_MEMORY : S := 'Memoire insuffisante.';
    MCIERR_FILE_NOT_FOUND : S := 'Fichier introuvable.';
    MCIERR_OUTOFRANGE : S := 'Valeur hors limites.';
    MCIERR_MISSING_PARAMETER : S := 'Parametre manquant.';
    MCIERR_INVALID_FILE : S := 'Ce n''est pas un fichier WAV (PCM 8 ou 16 bits) valable.';
    MCIERR_FILE_NOT_SAVED : S := 'Le fichier n''a pas pu etre enregistre.';
    MCIERR_DUPLICATE_ALIAS : S := 'Cet alias est deja utilise.';
    MCIERR_DEVICE_LOCKED : S := 'Trop d''appareils ouverts.';
    MCIERR_NO_CARD : S := 'Aucune carte son n''a ete trouvee (Sound Blaster, AC''97, AudioPCI).';
  Else
    S := 'Erreur MCI ' + IStr(Err) + '.';
  End;
  If (PBuf <> 0) And (Len > 0) Then
  Begin
    If Length(S) > Len - 1 Then S := Copy(S, 1, Len - 1);
    PutZ(PBuf, S);
  End;
  If (Err = 0) Or ((Err > MCIERR_BASE) And (Err < MCIERR_BASE + 100)) Then MciGetErrorString := 0
  Else MciGetErrorString := MCIERR_OUTOFRANGE;
End;

Exports
  MciSendString Index 2 Name 'mciSendString',
  MciGetErrorString Index 3 Name 'mciGetErrorString',
  MdmAudioInfo Index 100 Name 'MDMAUDIOINFO',
  MdmPlay Index 101 Name 'MDMPLAY',
  MdmRecord Index 102 Name 'MDMRECORD',
  MdmStop Index 103 Name 'MDMSTOP',
  MdmPause Index 104 Name 'MDMPAUSE',
  MdmPosition Index 105 Name 'MDMPOSITION',
  MdmState Index 106 Name 'MDMSTATE',
  MdmVolume Index 107 Name 'MDMVOLUME',
  MdmCardFormat Index 108 Name 'MDMCARDFORMAT',
  MdmStream Index 109 Name 'MDMSTREAM',
  MdmFeed Index 110 Name 'MDMFEED',
  MdmDetect Index 111 Name 'MDMDETECT',
  MdmInput Index 112 Name 'MDMINPUT',
  MdmMixer Index 113 Name 'MDMMIXER',
  MdmSysSound Index 114 Name 'MDMSYSSOUND',
  MdmSoundFile Index 115 Name 'MDMSOUNDFILE';

Var
  InitK : LongInt;

BEGIN
  DrvTried := 0; DrvFn := 0; DrvH := 0; DrvCaps := 0; DrvName := ''; CardName := '';
  DrvWhy := ''; DrvTries := 0; DrvLast := 0;
  State := 0; Paused := 0; StopReq := 0; ThreadOn := 0; Done := 0; PollLock := 0;
  Volume := 80; NotHwnd := 0; PostFn := 0; StrOn := 0; InputSrc := -1; PadMs := 40;
  { melangeur du systeme : reglages lus au premier appel (MixInit) }
  MixDone := 0; PmmH := 0; PrfQ := 0; PrfW := 0; HwMask := 0; HwFixed := 0; SysHost := 0; SysHostMsg := 0; SysReq := ''; EqN := 0; EqRate := 0;
  For InitK := 0 To NSYSEV - 1 Do SysKnown[InitK] := 0;
  SysPlay := 0; OvOn := 0; SysFrames := 0; SysName := '';
  CycEq := 0; CycFill := 0; CycT0 := 0;
  For InitK := 0 To MX_N - 1 Do Mix[InitK] := MixDef[InitK];
  MixGains;
  For InitK := 0 To MAXDEV - 1 Do
  Begin
    DUse[InitK] := 0; DData[InitK] := 0;
  End;
END.
