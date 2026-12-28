{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WATCHIUM - Cameras de surveillance (dossier Outils reseau) :
  comptes Amazon Blink (API non officielle, OAuth 2.0 avec PKCE, d'apres
  BlinkPy) et cameras IP Reolink, TP-Link Tapo, Amcrest/Dahua, Axis ou
  generiques (JPEG, MJPEG, RTSP, ONVIF), dans une fenetre de Presentation
  Manager a l'apparence d'OS/2 Warp 3.
}

{ Watchium (WATCHIUM.EXE, dossier Outils reseau)
  ==============================================

  Origine
  -------
  Programme propre a OS2-Zero. Le protocole d'Amazon Blink n'est pas
  publie : son fonctionnement a ete releve dans BlinkPy
  (https://github.com/fronzbot/blinkpy, bibliotheque Python sous licence
  MIT, de Kevin Fronczak et ses contributeurs). Aucune ligne de Python n'est
  reprise : seules la suite des requetes, les adresses, les parametres et
  les en-tetes sont suivis, et la logique est ecrite ici en Pascal.
  Le decodeur JPEG est celui de la Camera USB d'OS2-Zero (WEBCAM.PAS,
  bloc " JPEG : debut " ... " JPEG : fin ", recopie sans changement sauf
  les conversions YUY2/NV12 retirees) ; SHA-256 et SHA-1 viennent de la
  Messagerie Telegram (APPS/TELEGRAM.PAS), MD5 du Client SVN
  (APPS/SVNCLI.PAS).

  Ce que fait le programme
  ------------------------
  Fenetre principale : menus Fichier, Comptes, Cameras, Affichage, Clips,
  Options et Aide (mnemoniques ~), barre d'outils, arbre a gauche, vue a
  droite, barre d'etat.
   - Arbre : chaque compte Amazon Blink, ses systemes (" networks ", arme
     ou desarme) et leurs cameras (en ligne, hors ligne, detection de
     mouvement) ; chaque site (dossier) de cameras IP et ses cameras ;
     icones dessinees. Menu contextuel (bouton 2) : Ajouter, Proprietes,
     Actualiser, Supprimer, Armer, Desarmer, Prendre un apercu.
   - Vue de droite : pour un compte, un systeme ou un site, la mosaique des
     vignettes (dernier apercu de chaque camera, nom, etat) ; pour une
     camera, la grande image (vue en direct ou dernier apercu), ses boutons
     et la liste de ses clips (date, duree, evenement, telecharge ou non).
   - Clips : la liste vient du serveur (Blink : liste des medias du
     compte ; Reolink : recherche des enregistrements de la journee) ; un
     clip est telecharge dans X:\RESEAU\WATCHIUM\CLIPS puis joue par la
     Visionneuse video d'OS2-Zero (VIDPLAY.EXE, lancee avec le fichier) qui
     sait deja lire le MP4 H.264 et le son AAC des cameras. Les clips du
     mode demonstration sont joues dans la fenetre meme.
   - Vue en direct : images JPEG successives (instantanes a intervalle
     regle) ou flux MJPEG (multipart/x-mixed-replace) lu sans arret.
     Une camera qui n'a que RTSP (TP-Link Tapo...) peut enregistrer un
     extrait de 10 secondes (RTSP sur TCP, RTP H.264 remis dans un fichier
     MP4) que la Visionneuse video joue ensuite.
   - Configuration : boites de dialogue grises pour un compte Blink
     (libelle, courriel, mot de passe masque, puis le code de verification
     recu par courriel ou SMS) et pour une camera IP (type, nom, site,
     hote, port, utilisateur, mot de passe masque, canal, HTTP ou HTTPS,
     flux principal ou secondaire, mode de la vue en direct, URL propres
     aux cameras generiques, ports RTSP et ONVIF). Nombre de comptes et de
     cameras sans limite pratique (32 comptes, 256 cameras IP).
   - Mode demonstration : sans aucun compte (et par le menu Options), un
     compte " Demonstration " avec deux systemes, cinq cameras et un site de
     deux cameras IP : scenes originales dessinees par le programme (entree,
     cour arriere, salon, allee, bureau, quai la nuit en infrarouge),
     mouvement simule et date incrustee comme sur une vraie camera, et des
     clips joues dans la fenetre.

  Amazon Blink (API non officielle, d'apres BlinkPy)
  ---------------------------------------------------
  Connexion (OAuth 2.0, code d'autorisation avec PKCE, RFC 7636) :
   1. code_verifier : 32 octets aleatoires en Base64url sans '=' ;
      code_challenge = Base64url(SHA-256(code_verifier)), methode S256 ;
      hardware_id : UUID en majuscules garde avec le compte.
   2. GET https://api.oauth.blink.com/oauth/v2/authorize ?app_brand=blink
      &app_version=50.1&client_id=ios&code_challenge=...
      &code_challenge_method=S256&device_brand=Apple
      &device_model=iPhone16,1&device_os_version=26.1&hardware_id=...
      &redirect_uri=immedia-blink://applinks.blink.com/signin/callback
      &response_type=code&scope=client (temoins de session gardes).
   3. GET /oauth/v2/signin : jeton CSRF lu dans le script JSON
      id="oauth-args" (champ csrf-token).
   4. POST /oauth/v2/signin (formulaire username, password, csrf-token,
      sans suivre la redirection) : 3xx = connecte ; 412, ou 202 avec
      tsv_state / tsv_methods / next_time_in_secs = code demande.
   5. Code : POST /oauth/v2/2fa/verify (2fa_code, csrf-token,
      remember_me=false) ; 201 et status " auth-completed " = accepte.
   6. GET /oauth/v2/authorize (sans parametres, memes temoins) : la
      redirection (Location) porte code=...
   7. POST https://api.oauth.blink.com/oauth/token : app_brand=blink,
      client_id=ios, code, code_verifier, grant_type=authorization_code,
      hardware_id, redirect_uri, scope=client -> access_token,
      refresh_token, expires_in.
   8. GET https://rest-prod.immedia-semi.com/api/v1/users/tier_info
      (Bearer) : tier (region, ex. u011) et account_id ; les appels
      suivants vont a https://rest-<tier>.immedia-semi.com.
  Renouvellement : POST /oauth/token grant_type=refresh_token,
  refresh_token, client_id=ios, scope=client, hardware_id (60 s avant
  l'expiration, ou apres un refus 401).
  Agents (User-Agent) : ceux de BlinkPy (navigateur d'iPhone pour les pages
  OAuth, " Blink/... CFNetwork " pour /oauth/token).
  Appels (Authorization: Bearer, Content-Type: application/json) :
   - GET /api/v3/accounts/<compte>/homescreen : systemes (networks, armed),
     sync_modules, cameras, owls (Mini), doorbells (sonnettes) ;
   - vignette : GET <thumbnail>.jpg (ancienne forme) ou
     /api/v3/media/accounts/<c>/networks/<n>/<type>/<camera>/thumbnail/
     thumbnail.jpg?ts=<t>&ext= (forme recente, quand homescreen ne donne
     que l'instant) ;
   - nouvel apercu : POST /network/<n>/camera/<c>/thumbnail (Mini :
     /api/v1/accounts/<a>/networks/<n>/owls/<c>/thumbnail ; sonnette :
     .../doorbells/<c>/thumbnail), puis attente de la commande
     (GET /network/<n>/command/<id> jusqu'a complete) et homescreen ;
   - armer / desarmer : POST /api/v1/accounts/<a>/networks/<n>/state/arm
     (ou disarm), attente de la commande ;
   - detection de mouvement d'une camera : POST
     /network/<n>/camera/<c>/enable (ou disable) ; Mini : POST .../owls/<c>/
     config (champ enabled vrai ou faux) ; sonnette : .../doorbells/<c>/enable ;
   - clips : POST /api/v4/accounts/<a>/media?start_time=... (pages par
     pagination_key) ; chaque entree : id, created_at, device_name,
     source, media (MP4), thumbnail ; MP4 telecharge par GET.
  Vue en direct de Blink : le serveur repond par une adresse immis://
  (protocole proprietaire, non publie) : elle n'est pas prise en charge ;
  " Nouvel apercu " (et l'actualisation automatique, reglable) en tient
  lieu.

  Cameras IP (acces direct par le reseau local)
  ---------------------------------------------
   - Reolink : API HTTP JSON /cgi-bin/api.cgi?cmd=Login (jeton de 3600 s),
     cmd=Snap&channel=n&token=... (JPEG), cmd=Search (enregistrements de
     la journee) et cmd=Download ; RTSP /h264Preview_0n_main|sub.
   - TP-Link Tapo : compte de camera local ; ONVIF (port 2020) :
     GetCapabilities, GetProfiles, GetSnapshotUri (si la camera le donne) ;
     RTSP /stream1 (principal) et /stream2 (secondaire), port 554.
   - Amcrest / Dahua : /cgi-bin/snapshot.cgi?channel=n,
     /cgi-bin/mjpg/video.cgi?channel=n&subtype=1, authentification HTTP
     Digest (MD5, qop=auth, RFC 2617) ; RTSP
     /cam/realmonitor?channel=n&subtype=0|1.
   - Axis : VAPIX /axis-cgi/jpg/image.cgi, /axis-cgi/mjpg/video.cgi,
     Digest ; RTSP /axis-media/media.amp.
   - Generique : URL d'une image JPEG, URL d'un flux MJPEG, URL RTSP,
     ONVIF ; authentification Basic ou Digest selon la reponse 401.
  ONVIF : enveloppes SOAP 1.2 avec WS-Security UsernameToken
  (PasswordDigest = Base64(SHA-1(nonce + created + mot de passe))).
  La recherche WS-Discovery (multidiffusion UDP) n'est pas offerte :
  TCPIP32.DLL n'envoie pas de multidiffusion.

  Fils (Presentation Manager n'est jamais gele)
  ---------------------------------------------
  Le fil de la fenetre ne fait qu'afficher. Un fil de travail
  (DosCreateThread, preempte comme un programme ordinaire par
  KrnTaskCtl 37) execute les demandes d'une file (connexion Blink,
  homescreen, vignettes, clips, armement, instantanes, Reolink, ONVIF,
  RTSP), decode les JPEG et lit les flux MJPEG. Un verrou (semaphore
  d'exclusion mutuelle) protege les deux files et les jetons ; le fil de
  travail ne touche jamais aux fenetres : la minuterie de la fenetre
  (100 ms) recoit ses resultats. TLS32.DLL ne tient qu'une connexion a la
  fois : toutes les connexions HTTPS passent par ce seul fil.

  Securite
  --------
   - Le mot de passe Blink n'est JAMAIS enregistre : il sert a la
     connexion puis est efface ; seuls les jetons OAuth (access_token,
     refresh_token, expiration) et le hardware_id sont gardes.
   - Les mots de passe des cameras IP doivent etre gardes pour que la
     camera reponde. Ils sont, comme les jetons, chiffres par un flot
     SHA-256 (cle aleatoire de 32 octets dans WATCHIUM.CLE, a cote de
     WATCHIUM.INI, nonce propre a chaque valeur) : rien n'est lisible en
     clair dans le fichier de configuration, mais quiconque copie les deux
     fichiers peut les dechiffrer. Ce n'est pas un coffre-fort.
   - Aucun mot de passe, jeton, code de verification ou code
     d'autorisation n'est ecrit dans le journal des echanges ni sur COM1 :
     le journal ne montre que la methode, l'hote, le chemin (sans les
     parametres) et le code de reponse.
   - HTTPS par TLS32.DLL : la connexion est chiffree mais la chaine de
     certificats du serveur n'est pas verifiee (TLS32.DLL n'a pas de
     magasin d'autorites) : un intermediaire actif sur le reseau ne serait
     pas detecte.

  Fichiers
  --------
  X:\RESEAU\WATCHIUM.INI (configuration), X:\RESEAU\WATCHIUM.CLE (cle),
  X:\RESEAU\WATCHIUM\ (clips telecharges, images enregistrees, extraits
  RTSP) ; X = C:, ou D: quand C: est en lecture seule (CD en direct), comme
  les autres programmes du dossier Outils reseau.
  SET WATCHIUM_BLINK=http://hote:port vise un simulateur des serveurs de
  Blink (essais) au lieu de ceux d'Amazon ; dans la boite d'un compte,
  la liste Serveurs (demande 320) choisit entre " Amazon Blink
  (officiels, automatique) ", par defaut, et " Serveur d'essai
  (simulateur) " avec son adresse (champ Simulateur) : une adresse
  officielle de Blink tapee la vaut " officiels ", une adresse sans
  http:// ni https:// est refusee.

  Essais
  ------
  WATCHIUM /TEST ecrit sur COM1 les essais de SHA-256, SHA-1, MD5,
  Base64url, PKCE (vecteur de la RFC 7636), Digest (vecteur de la RFC
  2617), WS-Security, l'analyse JSON d'un homescreen de Blink et d'une
  liste de medias, des reponses Reolink, d'un en-tete multipart, d'une
  image JPEG, du chiffrement des secrets et de la configuration (ecrite
  puis relue, aucun mot de passe en clair) ; derniere ligne
  " WATCHIUM /TEST : n essais, n OK, 0 ECHEC ".
}

Program WATCHIUM;

{$R-,S-,I-}

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A; WM_USER = $1000;
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  CS_SIZEREDRAW = 4;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WC_ENTRYFIELD = $FFFF0006; WC_SCROLLBAR = $FFFF0008; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $40; ES_UNREADABLE = $80;
  CBS_DROPDOWN = 2; CBS_DROPDOWNLIST = 4; CBN_LBSELECT = 3;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LM_DELETEALL = $016E;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
  KC_ALT = $20; KC_KEYUP = $40;
  PVK_BACKSPACE = $05; PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08;
  PVK_ESC = $0F; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13;
  PVK_HOME = $14; PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17;
  PVK_DOWN = $18; PVK_DELETE = $1B; PVK_ENTER = $1E; PVK_F1 = $20;
  PVK_F2 = $21; PVK_F3 = $22; PVK_F5 = $24; PVK_F6 = $25;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000; ClrTeal = $008080; ClrBlack = 0;
  ClrYellow = $FFFF00; ClrCyan = $00FFFF; ClrLtGray = $C0C0C0; ClrOlive = $808000;
  ClrLime = $00FF00; ClrPurple = $800080;
  ChW = 8; ChH = 16;                   { police 8 x 16 }
  AppName = 'Watchium';
  AppVer = 'Watchium pour OS2-Zero 1.0';

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PByt = ^Byte;
  PLng = ^LongInt;
  TB16 = Array[0..15] Of Byte;
  TB20 = Array[0..19] Of Byte;
  TB32 = Array[0..31] Of Byte;
  TSha1 = Record
    H : Array[0..4] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  TSha2 = Record
    H : Array[0..7] Of LongInt;
    B : Array[0..63] Of Byte;
    N, T : LongInt;
  End;
  { tampon d'octets extensible (DosAllocMem) }
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;
  { jeton (peut depasser 255 caracteres) }
  TTok = Record
    N : LongInt;
    B : Array[0..2047] Of Byte;
  End;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PVal : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Lvl, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ord_, Lvl, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function KrnTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
{ ---- TCPIP32 et TLS32 ---- }
Function sock_init : LongInt; External 'TCPIP32' Name 'sock_init';
Function socket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function soclose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function gethostbyname(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function inet_addr(P : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function select(PS, NR, NW, NE, Tm : LongInt) : LongInt; External 'TCPIP32' Name 'select';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
Function TlsPending(H : LongInt) : LongInt; External 'TLS32' Name 'TLSPENDING';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Sh : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, PInfo, N, PPts, Rop, Opt : LongInt) : LongInt; External 'PMGPI';

Var
  Dummy0 : LongInt;
  TestMode : Boolean;                  { /TEST : essais sur COM1 }
  LockSem : LongInt;
  LockOn : Boolean;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

{ ligne sur le port serie COM1 (mode /TEST seulement) }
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

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If DosQuerySysInfo(14, 14, LongInt(@V), 4) <> 0 Then V := 0;
  MsCount := V;
End;

{ verrou commun aux deux fils (files, jetons) }
Procedure Lock;
Begin
  If LockOn Then Dummy0 := DosRequestMutexSem(LockSem, -1);
End;

Procedure Unlock;
Begin
  If LockOn Then Dummy0 := DosReleaseMutexSem(LockSem);
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S); IStr := S;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function LoS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9) Or (S[Length(S)] = #13)) Do
    Delete(S, Length(S), 1);
  TrimS := S;
End;

Function SInt(S : String; Df : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(TrimS(S), V, E);
  If E <> 0 Then V := Df;
  SInt := V;
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PByt;
Begin
  S := '';
  If A <> 0 Then
  Begin
    P := PByt(A);
    While (P^ <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(P^); Inc(A); P := PByt(A);
    End;
  End;
  GetZ := S;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
End;

Var
  ZBuf1, ZBuf2 : Array[0..299] Of Byte;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf1[K - 1] := Ord(S[K]);
  ZBuf1[Length(S)] := 0;
  Z := LongInt(@ZBuf1);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ZBuf2[K - 1] := Ord(S[K]);
  ZBuf2[Length(S)] := 0;
  Z2 := LongInt(@ZBuf2);
End;

Function HexB(V : LongInt) : String;
Const H : String[16] = '0123456789abcdef';
Begin
  HexB := H[((V Shr 4) And 15) + 1] + H[(V And 15) + 1];
End;

Function HexVal(C : Char) : LongInt;
Begin
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (C >= 'a') And (C <= 'f') Then HexVal := Ord(C) - 87
  Else If (C >= 'A') And (C <= 'F') Then HexVal := Ord(C) - 55
  Else HexVal := -1;
End;

Function HexOf(P : PBytes; N : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To N - 1 Do
    If Length(S) < 254 Then S := S + HexB(P^[I]);
  HexOf := S;
End;

{ variable d'environnement }
Function GetEnvS(Name : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(Name), LongInt(@P)) <> 0 Then GetEnvS := '' Else GetEnvS := GetZ(P);
End;

{ ---- tampons d'octets ---- }

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then Dummy0 := DosFreeMem(LongInt(B.P));
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Function BufNeed(Var B : TBuf; N : LongInt) : Boolean;
Var Q : PBytes; C : LongInt;
Begin
  BufNeed := True;
  If B.N + N <= B.Cap Then Exit;
  C := B.Cap * 2;
  If C < 4096 Then C := 4096;
  While C < B.N + N Do C := C * 2;
  Q := Nil;
  If DosAllocMem(LongInt(@Q), C, $13) <> 0 Then Begin BufNeed := False; Exit; End;
  If B.N > 0 Then Move(B.P^[0], Q^[0], B.N);
  If B.P <> Nil Then Dummy0 := DosFreeMem(LongInt(B.P));
  B.P := Q; B.Cap := C;
End;

Procedure BufAdd(Var B : TBuf; P : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  If Not BufNeed(B, N) Then Exit;
  Move(P^[0], B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure BufStr(Var B : TBuf; Const S : String);
Var T : String;
Begin
  T := S;
  If Length(T) > 0 Then BufAdd(B, @T[1], Length(T));
End;

Procedure BufByte(Var B : TBuf; V : LongInt);
Var X : Array[0..0] Of Byte;
Begin
  X[0] := V And 255;
  BufAdd(B, @X, 1);
End;

Procedure BufTok(Var B : TBuf; Var T : TTok);
Begin
  BufAdd(B, @T.B, T.N);
End;

Procedure TokClear(Var T : TTok);
Begin
  FillChar(T.B, SizeOf(T.B), 0);
  T.N := 0;
End;

Procedure TokSetS(Var T : TTok; Const S : String);
Var K : LongInt;
Begin
  TokClear(T);
  For K := 1 To Length(S) Do T.B[K - 1] := Ord(S[K]);
  T.N := Length(S);
End;

{ ==================================================================== }
{ Cryptographie : SHA-1, SHA-256 (TELEGRAM.PAS), MD5 (SVNCLI.PAS),      }
{ Base64, hasard                                                        }
{ ==================================================================== }

Const
  ShK : Array[0..63] Of LongInt = (
    $428A2F98, $71374491, LongInt($B5C0FBCF), LongInt($E9B5DBA5), $3956C25B, $59F111F1, LongInt($923F82A4), LongInt($AB1C5ED5),
    LongInt($D807AA98), $12835B01, $243185BE, $550C7DC3, $72BE5D74, LongInt($80DEB1FE), LongInt($9BDC06A7), LongInt($C19BF174),
    LongInt($E49B69C1), LongInt($EFBE4786), $0FC19DC6, $240CA1CC, $2DE92C6F, $4A7484AA, $5CB0A9DC, $76F988DA,
    LongInt($983E5152), LongInt($A831C66D), LongInt($B00327C8), LongInt($BF597FC7), LongInt($C6E00BF3), LongInt($D5A79147), $06CA6351, $14292967,
    $27B70A85, $2E1B2138, $4D2C6DFC, $53380D13, $650A7354, $766A0ABB, LongInt($81C2C92E), LongInt($92722C85),
    LongInt($A2BFE8A1), LongInt($A81A664B), LongInt($C24B8B70), LongInt($C76C51A3), LongInt($D192E819), LongInt($D6990624), LongInt($F40E3585), $106AA070,
    $19A4C116, $1E376C08, $2748774C, $34B0BCB5, $391C0CB3, $4ED8AA4A, $5B9CCA4F, $682E6FF3,
    $748F82EE, $78A5636F, LongInt($84C87814), LongInt($8CC70208), LongInt($90BEFFFA), LongInt($A4506CEB), LongInt($BEF9A3F7), LongInt($C67178F2));
  Md5KC : Array[0..63] Of LongInt = (
    LongInt($D76AA478), LongInt($E8C7B756), $242070DB, LongInt($C1BDCEEE), LongInt($F57C0FAF), $4787C62A,
    LongInt($A8304613), LongInt($FD469501), $698098D8, LongInt($8B44F7AF), LongInt($FFFF5BB1), LongInt($895CD7BE),
    $6B901122, LongInt($FD987193), LongInt($A679438E), $49B40821, LongInt($F61E2562), LongInt($C040B340),
    $265E5A51, LongInt($E9B6C7AA), LongInt($D62F105D), $02441453, LongInt($D8A1E681), LongInt($E7D3FBC8),
    $21E1CDE6, LongInt($C33707D6), LongInt($F4D50D87), $455A14ED, LongInt($A9E3E905), LongInt($FCEFA3F8),
    $676F02D9, LongInt($8D2A4C8A), LongInt($FFFA3942), LongInt($8771F681), $6D9D6122, LongInt($FDE5380C),
    LongInt($A4BEEA44), $4BDECFA9, LongInt($F6BB4B60), LongInt($BEBFBC70), $289B7EC6, LongInt($EAA127FA),
    LongInt($D4EF3085), $04881D05, LongInt($D9D4D039), LongInt($E6DB99E5), $1FA27CF8, LongInt($C4AC5665),
    LongInt($F4292244), $432AFF97, LongInt($AB9423A7), LongInt($FC93A039), $655B59C3, LongInt($8F0CCC92),
    LongInt($FFEFF47D), LongInt($85845DD1), $6FA87E4F, LongInt($FE2CE6E0), LongInt($A3014314), $4E0811A1,
    LongInt($F7537E82), LongInt($BD3AF235), $2AD7D2BB, LongInt($EB86D391));
  Md5S : Array[0..63] Of Byte = (
    7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
    5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20,
    4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
    6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21);

{ decalage logique a droite (1 <= N <= 31) }
Function Sr(X, N : LongInt) : LongInt;
Begin
  Sr := (X Shr N) And ($7FFFFFFF Shr (N - 1));
End;

Function Ror(X, N : LongInt) : LongInt;
Begin
  Ror := Sr(X, N) Or (X Shl (32 - N));
End;

Function Rol(X, N : LongInt) : LongInt;
Begin
  Rol := (X Shl N) Or Sr(X, 32 - N);
End;

Function G32B(P : PBytes; O : LongInt) : LongInt;
Begin
  G32B := (P^[O] Shl 24) Or (P^[O + 1] Shl 16) Or (P^[O + 2] Shl 8) Or P^[O + 3];
End;

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := Sr(V, 24); P^[O + 1] := (V Shr 16) And 255;
  P^[O + 2] := (V Shr 8) And 255; P^[O + 3] := V And 255;
End;

{ --- SHA-1 (ONVIF : WS-Security PasswordDigest) --- }

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE);
  C.H[3] := $10325476; C.H[4] := LongInt($C3D2E1F0);
  C.N := 0; C.T := 0;
End;

Procedure Sha1Block(Var C : TSha1);
Var W : Array[0..79] Of LongInt; A, B, Cc, D, E, F, K, T, I : LongInt;
Begin
  For I := 0 To 15 Do W[I] := G32B(@C.B, I * 4);
  For I := 16 To 79 Do W[I] := Rol(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3]; E := C.H[4];
  For I := 0 To 79 Do
  Begin
    If I < 20 Then Begin F := (B And Cc) Or ((Not B) And D); K := $5A827999; End
    Else If I < 40 Then Begin F := B Xor Cc Xor D; K := $6ED9EBA1; End
    Else If I < 60 Then Begin F := (B And Cc) Or (B And D) Or (Cc And D); K := LongInt($8F1BBCDC); End
    Else Begin F := B Xor Cc Xor D; K := LongInt($CA62C1D6); End;
    T := Rol(A, 5) + F + E + K + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := T;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc;
  C.H[3] := C.H[3] + D; C.H[4] := C.H[4] + E;
End;

Procedure Sha1Upd(Var C : TSha1; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K]; Inc(C.N);
    If C.N = 64 Then Begin Sha1Block(C); C.N := 0; End;
  End;
  C.T := C.T + N;
End;

Procedure Sha1Final(Var C : TSha1; Var Out_ : TB20);
Var L, I : LongInt; Zb : Array[0..7] Of Byte;
Begin
  L := C.T;
  Zb[0] := $80;
  Sha1Upd(C, @Zb, 1);
  Zb[0] := 0;
  While C.N <> 56 Do Sha1Upd(C, @Zb, 1);
  Zb[0] := 0; Zb[1] := 0; Zb[2] := 0; Zb[3] := Sr(L, 29);
  S32B(@Zb, 4, L Shl 3);
  Sha1Upd(C, @Zb, 8);
  For I := 0 To 4 Do S32B(@Out_, I * 4, C.H[I]);
End;

{ --- SHA-256 (PKCE, chiffrement des secrets, hasard) --- }

Procedure Sha2Init(Var C : TSha2);
Begin
  C.H[0] := $6A09E667; C.H[1] := LongInt($BB67AE85); C.H[2] := $3C6EF372;
  C.H[3] := LongInt($A54FF53A); C.H[4] := $510E527F; C.H[5] := LongInt($9B05688C);
  C.H[6] := $1F83D9AB; C.H[7] := $5BE0CD19;
  C.N := 0; C.T := 0;
End;

Procedure Sha2Block(Var C : TSha2);
Var W : Array[0..63] Of LongInt;
    A, B, Cc, D, E, F, G, H, T1, T2, I, X : LongInt;
Begin
  For I := 0 To 15 Do W[I] := G32B(@C.B, I * 4);
  For I := 16 To 63 Do
  Begin
    X := W[I - 15];
    T1 := Ror(X, 7) Xor Ror(X, 18) Xor Sr(X, 3);
    X := W[I - 2];
    T2 := Ror(X, 17) Xor Ror(X, 19) Xor Sr(X, 10);
    W[I] := W[I - 16] + T1 + W[I - 7] + T2;
  End;
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3];
  E := C.H[4]; F := C.H[5]; G := C.H[6]; H := C.H[7];
  For I := 0 To 63 Do
  Begin
    T1 := H + (Ror(E, 6) Xor Ror(E, 11) Xor Ror(E, 25)) + ((E And F) Xor ((Not E) And G)) + ShK[I] + W[I];
    T2 := (Ror(A, 2) Xor Ror(A, 13) Xor Ror(A, 22)) + ((A And B) Xor (A And Cc) Xor (B And Cc));
    H := G; G := F; F := E; E := D + T1;
    D := Cc; Cc := B; B := A; A := T1 + T2;
  End;
  C.H[0] := C.H[0] + A; C.H[1] := C.H[1] + B; C.H[2] := C.H[2] + Cc; C.H[3] := C.H[3] + D;
  C.H[4] := C.H[4] + E; C.H[5] := C.H[5] + F; C.H[6] := C.H[6] + G; C.H[7] := C.H[7] + H;
End;

Procedure Sha2Upd(Var C : TSha2; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K]; Inc(C.N);
    If C.N = 64 Then Begin Sha2Block(C); C.N := 0; End;
  End;
  C.T := C.T + N;
End;

Procedure Sha2Final(Var C : TSha2; Var Out_ : TB32);
Var L, I : LongInt; Zb : Array[0..7] Of Byte;
Begin
  L := C.T;
  Zb[0] := $80;
  Sha2Upd(C, @Zb, 1);
  Zb[0] := 0;
  While C.N <> 56 Do Sha2Upd(C, @Zb, 1);
  Zb[0] := 0; Zb[1] := 0; Zb[2] := 0; Zb[3] := Sr(L, 29);
  S32B(@Zb, 4, L Shl 3);
  Sha2Upd(C, @Zb, 8);
  For I := 0 To 7 Do S32B(@Out_, I * 4, C.H[I]);
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha2;
Begin
  Sha2Init(C); Sha2Upd(C, P, N); Sha2Final(C, Out_);
End;

{ --- MD5 (authentification HTTP Digest) --- }

Type
  TMd5 = Record
    A, B, C, D : LongInt;
    Blk : Array[0..63] Of Byte;
    BN, Len : LongInt;
  End;

Procedure Md5Init(Var C : TMd5);
Begin
  C.A := $67452301; C.B := LongInt($EFCDAB89);
  C.C := LongInt($98BADCFE); C.D := $10325476;
  C.BN := 0; C.Len := 0;
End;

Procedure Md5Run(Var C : TMd5; P : PBytes; O : LongInt);
Var X : Array[0..15] Of LongInt; I, A, B, Cc, D, F, G, T, S : LongInt;
Begin
  For I := 0 To 15 Do
    X[I] := P^[O + I * 4] Or (P^[O + I * 4 + 1] Shl 8) Or
      (P^[O + I * 4 + 2] Shl 16) Or (P^[O + I * 4 + 3] Shl 24);
  A := C.A; B := C.B; Cc := C.C; D := C.D;
  For I := 0 To 63 Do
  Begin
    If I < 16 Then
    Begin
      F := (B And Cc) Or ((Not B) And D); G := I;
    End
    Else If I < 32 Then
    Begin
      F := (D And B) Or ((Not D) And Cc); G := (5 * I + 1) And 15;
    End
    Else If I < 48 Then
    Begin
      F := B Xor Cc Xor D; G := (3 * I + 5) And 15;
    End
    Else
    Begin
      F := Cc Xor (B Or (Not D)); G := (7 * I) And 15;
    End;
    T := D; D := Cc; Cc := B;
    F := F + A + Md5KC[I] + X[G];
    S := Md5S[I];
    B := B + Rol(F, S);
    A := T;
  End;
  C.A := C.A + A; C.B := C.B + B; C.C := C.C + Cc; C.D := C.D + D;
End;

Procedure Md5Ptr(Var C : TMd5; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  I := 0;
  While I < N Do
  Begin
    If (C.BN = 0) And (N - I >= 64) Then
    Begin
      Md5Run(C, P, I);
      I := I + 64;
    End
    Else
    Begin
      C.Blk[C.BN] := P^[I];
      Inc(C.BN); Inc(I);
      If C.BN = 64 Then
      Begin
        Md5Run(C, PBytes(@C.Blk), 0);
        C.BN := 0;
      End;
    End;
  End;
  C.Len := C.Len + N;
End;

Procedure Md5Final(Var C : TMd5; Var D : TB16);
Var Pad : Array[0..71] Of Byte; N, I, L : LongInt;
Begin
  L := C.Len;
  For I := 0 To 71 Do Pad[I] := 0;
  Pad[0] := $80;
  If C.BN < 56 Then N := 56 - C.BN Else N := 120 - C.BN;
  Pad[N] := (L Shl 3) And 255; Pad[N + 1] := (L Shr 5) And 255;
  Pad[N + 2] := (L Shr 13) And 255; Pad[N + 3] := (L Shr 21) And 255;
  Pad[N + 4] := (L Shr 29) And 7;
  Md5Ptr(C, PBytes(@Pad), N + 8);
  For I := 0 To 3 Do
  Begin
    D[I] := (C.A Shr (I * 8)) And 255;
    D[I + 4] := (C.B Shr (I * 8)) And 255;
    D[I + 8] := (C.C Shr (I * 8)) And 255;
    D[I + 12] := (C.D Shr (I * 8)) And 255;
  End;
End;

{ empreinte MD5 d'une chaine, en hexadecimal minuscule }
Function Md5Hex(Const S : String) : String;
Var C : TMd5; D : TB16; T : String;
Begin
  T := S;
  Md5Init(C);
  If Length(T) > 0 Then Md5Ptr(C, @T[1], Length(T));
  Md5Final(C, D);
  Md5Hex := HexOf(@D, 16);
End;

{ --- Base64 (RFC 4648) et Base64url sans '=' (PKCE) --- }

Function B64Enc(P : PBytes; N : LongInt; Url : Boolean) : String;
Const A : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
Var S : String; I, V, K : LongInt; Ch : Char;
Begin
  S := '';
  I := 0;
  While (I < N) And (Length(S) < 250) Do
  Begin
    V := P^[I] Shl 16;
    If I + 1 < N Then V := V Or (P^[I + 1] Shl 8);
    If I + 2 < N Then V := V Or P^[I + 2];
    For K := 0 To 3 Do
    Begin
      If (K >= 2) And (I + K - 1 >= N) Then
      Begin
        If Not Url Then S := S + '=';
      End
      Else
      Begin
        Ch := A[((V Shr (18 - K * 6)) And 63) + 1];
        If Url Then
        Begin
          If Ch = '+' Then Ch := '-' Else If Ch = '/' Then Ch := '_';
        End;
        S := S + Ch;
      End;
    End;
    I := I + 3;
  End;
  B64Enc := S;
End;

Function B64EncS(Const S : String) : String;
Var T : String;
Begin
  T := S;
  If T = '' Then B64EncS := '' Else B64EncS := B64Enc(@T[1], Length(T), False);
End;

Function B64Val(C : Char) : LongInt;
Begin
  If (C >= 'A') And (C <= 'Z') Then B64Val := Ord(C) - 65
  Else If (C >= 'a') And (C <= 'z') Then B64Val := Ord(C) - 71
  Else If (C >= '0') And (C <= '9') Then B64Val := Ord(C) + 4
  Else If (C = '+') Or (C = '-') Then B64Val := 62
  Else If (C = '/') Or (C = '_') Then B64Val := 63
  Else B64Val := -1;
End;

{ decode S (Base64 ou Base64url) dans P ; rend le nombre d'octets }
Function B64Dec(Const S : String; P : PBytes; Max : LongInt) : LongInt;
Var I, V, Nb, N, X : LongInt;
Begin
  V := 0; Nb := 0; N := 0;
  For I := 1 To Length(S) Do
  Begin
    X := B64Val(S[I]);
    If X >= 0 Then
    Begin
      V := (V Shl 6) Or X; Nb := Nb + 6;
      If Nb >= 8 Then
      Begin
        Nb := Nb - 8;
        If N < Max Then P^[N] := (V Shr Nb) And 255;
        Inc(N);
      End;
    End;
  End;
  B64Dec := N;
End;

{ --- hasard : RDTSC, horloge et compteur melanges par SHA-256 --- }

Var
  RndPool : TB32;
  RndCtr : LongInt;

Function PRdtsc : LongInt;
Var V : LongInt;
Begin
  V := 0;
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  PRdtsc := V;
End;

Procedure RndStir;
Var C : TSha2; X : Array[0..3] Of LongInt; Dt : Array[0..11] Of Byte;
Begin
  Sha2Init(C);
  Sha2Upd(C, @RndPool, 32);
  X[0] := PRdtsc; X[1] := MsCount; X[2] := RndCtr; X[3] := LongInt(@C);
  Sha2Upd(C, @X, 16);
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  Sha2Upd(C, @Dt, 12);
  Sha2Final(C, RndPool);
  Inc(RndCtr);
End;

Procedure RndFill(P : PBytes; N : LongInt);
Var C : TSha2; O : TB32; K, M, X : LongInt;
Begin
  K := 0;
  While K < N Do
  Begin
    RndStir;
    Sha2Init(C);
    Sha2Upd(C, @RndPool, 32);
    X := PRdtsc;
    Sha2Upd(C, @X, 4);
    Sha2Final(C, O);
    M := MinL(16, N - K);
    Move(O, P^[K], M);
    K := K + M;
  End;
End;

{ UUID aleatoire (version 4) en majuscules : hardware_id de Blink }
Function NewUuid : String;
Var B : TB16; S : String; I : LongInt;
Begin
  RndFill(@B, 16);
  B[6] := (B[6] And $0F) Or $40;
  B[8] := (B[8] And $3F) Or $80;
  S := '';
  For I := 0 To 15 Do
  Begin
    S := S + HexB(B[I]);
    If (I = 3) Or (I = 5) Or (I = 7) Or (I = 9) Then S := S + '-';
  End;
  NewUuid := UpS(S);
End;

{ PKCE (RFC 7636) : code_challenge = Base64url(SHA-256(code_verifier)) }
Function PkceChallenge(Const Verifier : String) : String;
Var D : TB32; T : String;
Begin
  T := Verifier;
  Sha256(@T[1], Length(T), D);
  PkceChallenge := B64Enc(@D, 32, True);
End;

Function PkceVerifier : String;
Var B : TB32;
Begin
  RndFill(@B, 32);
  PkceVerifier := B64Enc(@B, 32, True);
End;

{ ---- encodage d'URL (application/x-www-form-urlencoded) ---- }

Function UrlEnc(Const S : String) : String;
Var R : String; I : LongInt; C : Char;
Begin
  R := '';
  For I := 1 To Length(S) Do
  Begin
    C := S[I];
    If ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
       (C = '-') Or (C = '_') Or (C = '.') Or (C = '~') Then R := R + C
    Else R := R + '%' + UpS(HexB(Ord(C)));
    If Length(R) > 250 Then Break;
  End;
  UrlEnc := R;
End;

{ ajoute au tampon la valeur d'un jeton encodee pour un formulaire }
Procedure BufUrlTok(Var B : TBuf; Var T : TTok);
Var I : LongInt; C : Char;
Begin
  For I := 0 To T.N - 1 Do
  Begin
    C := Chr(T.B[I]);
    If ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
       (C = '-') Or (C = '_') Or (C = '.') Or (C = '~') Then BufByte(B, Ord(C))
    Else BufStr(B, '%' + UpS(HexB(Ord(C))));
  End;
End;

{ ==================================================================== }
{ JSON : analyseur en arbre (un par fil : TJson)                        }
{ ==================================================================== }

Const
  JK_NONE = 0; JK_OBJ = 1; JK_ARR = 2; JK_STR = 3; JK_NUM = 4; JK_TRUE = 5;
  JK_FALSE = 6; JK_NULL = 7;
  JMax = 6000;
  { Latin-1 (A0h..FFh) -> page de codes 850 }
  Lat850 : Array[0..95] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238,
    248, 241, 253, 252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168,
    183, 181, 182, 199, 142, 143, 146, 128, 212, 144, 210, 211, 222, 214, 215, 216,
    209, 165, 227, 224, 226, 229, 153, 158, 157, 235, 233, 234, 154, 237, 232, 225,
    133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137, 141, 161, 140, 139,
    208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231, 152);

Type
  TJNode = Record
    Kind, S, L, KS, KL, Child, Next : LongInt;
  End;
  TJson = Record
    P : PBytes;
    N, Pos, Cnt : LongInt;
    Nd : Array[0..JMax - 1] Of TJNode;
  End;
  PJson = ^TJson;

Function UniTo850(U : LongInt) : LongInt;
Begin
  If U < 128 Then UniTo850 := U
  Else If (U >= 160) And (U <= 255) Then UniTo850 := Lat850[U - 160]
  Else If (U = $2018) Or (U = $2019) Then UniTo850 := 39
  Else If (U = $201C) Or (U = $201D) Then UniTo850 := 34
  Else If (U = $2013) Or (U = $2014) Then UniTo850 := 45
  Else UniTo850 := 63;
End;

Procedure JSkip(Var J : TJson);
Begin
  While (J.Pos < J.N) And (J.P^[J.Pos] In [9, 10, 13, 32]) Do Inc(J.Pos);
End;

Function JNew(Var J : TJson; K : LongInt) : LongInt;
Begin
  If J.Cnt >= JMax Then Begin JNew := -1; Exit; End;
  J.Nd[J.Cnt].Kind := K; J.Nd[J.Cnt].S := J.Pos; J.Nd[J.Cnt].L := 0;
  J.Nd[J.Cnt].KS := -1; J.Nd[J.Cnt].KL := 0;
  J.Nd[J.Cnt].Child := -1; J.Nd[J.Cnt].Next := -1;
  JNew := J.Cnt;
  Inc(J.Cnt);
End;

{ chaine : J.Pos sur le guillemet ; rend debut et longueur sans guillemets }
Function JStrSpan(Var J : TJson; Var S, L : LongInt) : Boolean;
Begin
  JStrSpan := False;
  If (J.Pos >= J.N) Or (J.P^[J.Pos] <> 34) Then Exit;
  Inc(J.Pos);
  S := J.Pos;
  While (J.Pos < J.N) And (J.P^[J.Pos] <> 34) Do
  Begin
    If J.P^[J.Pos] = 92 Then Inc(J.Pos);
    Inc(J.Pos);
  End;
  If J.Pos >= J.N Then Exit;
  L := J.Pos - S;
  Inc(J.Pos);
  JStrSpan := True;
End;

Function JValue(Var J : TJson; Depth : LongInt) : LongInt;
Var Nd, C, Last, KS, KL, St : LongInt; Ch : Byte;
Begin
  JValue := -1;
  JSkip(J);
  If (J.Pos >= J.N) Or (Depth > 40) Then Exit;
  Ch := J.P^[J.Pos];
  If Ch = 123 Then
  Begin
    Nd := JNew(J, JK_OBJ);
    If Nd < 0 Then Exit;
    Inc(J.Pos);
    Last := -1;
    JSkip(J);
    If (J.Pos < J.N) And (J.P^[J.Pos] = 125) Then Begin Inc(J.Pos); JValue := Nd; Exit; End;
    Repeat
      JSkip(J);
      If Not JStrSpan(J, KS, KL) Then Exit;
      JSkip(J);
      If (J.Pos >= J.N) Or (J.P^[J.Pos] <> 58) Then Exit;
      Inc(J.Pos);
      C := JValue(J, Depth + 1);
      If C < 0 Then Exit;
      J.Nd[C].KS := KS; J.Nd[C].KL := KL;
      If Last < 0 Then J.Nd[Nd].Child := C Else J.Nd[Last].Next := C;
      Last := C;
      JSkip(J);
      If J.Pos >= J.N Then Exit;
      Ch := J.P^[J.Pos];
      Inc(J.Pos);
    Until Ch <> 44;
    If Ch <> 125 Then Exit;
    J.Nd[Nd].L := J.Pos - J.Nd[Nd].S;
    JValue := Nd;
  End
  Else If Ch = 91 Then
  Begin
    Nd := JNew(J, JK_ARR);
    If Nd < 0 Then Exit;
    Inc(J.Pos);
    Last := -1;
    JSkip(J);
    If (J.Pos < J.N) And (J.P^[J.Pos] = 93) Then Begin Inc(J.Pos); JValue := Nd; Exit; End;
    Repeat
      C := JValue(J, Depth + 1);
      If C < 0 Then Exit;
      If Last < 0 Then J.Nd[Nd].Child := C Else J.Nd[Last].Next := C;
      Last := C;
      JSkip(J);
      If J.Pos >= J.N Then Exit;
      Ch := J.P^[J.Pos];
      Inc(J.Pos);
    Until Ch <> 44;
    If Ch <> 93 Then Exit;
    J.Nd[Nd].L := J.Pos - J.Nd[Nd].S;
    JValue := Nd;
  End
  Else If Ch = 34 Then
  Begin
    Nd := JNew(J, JK_STR);
    If Nd < 0 Then Exit;
    If Not JStrSpan(J, KS, KL) Then Exit;
    J.Nd[Nd].S := KS; J.Nd[Nd].L := KL;
    JValue := Nd;
  End
  Else
  Begin
    St := J.Pos;
    While (J.Pos < J.N) And Not (J.P^[J.Pos] In [9, 10, 13, 32, 44, 93, 125]) Do Inc(J.Pos);
    If J.Pos = St Then Exit;
    If Ch = 116 Then Nd := JNew(J, JK_TRUE)
    Else If Ch = 102 Then Nd := JNew(J, JK_FALSE)
    Else If Ch = 110 Then Nd := JNew(J, JK_NULL)
    Else Nd := JNew(J, JK_NUM);
    If Nd < 0 Then Exit;
    J.Nd[Nd].S := St; J.Nd[Nd].L := J.Pos - St;
    JValue := Nd;
  End;
End;

{ analyse P^[0..N-1] ; rend la racine ou -1 }
Function JParse(Var J : TJson; P : PBytes; N : LongInt) : LongInt;
Begin
  J.P := P; J.N := N; J.Pos := 0; J.Cnt := 0;
  If (P = Nil) Or (N <= 0) Then Begin JParse := -1; Exit; End;
  { marque d'ordre UTF-8 }
  If (N >= 3) And (P^[0] = $EF) And (P^[1] = $BB) And (P^[2] = $BF) Then J.Pos := 3;
  JParse := JValue(J, 0);
End;

Function JKeyIs(Var J : TJson; Nd : LongInt; Const K : String) : Boolean;
Var I : LongInt;
Begin
  JKeyIs := False;
  If (Nd < 0) Or (J.Nd[Nd].KS < 0) Or (J.Nd[Nd].KL <> Length(K)) Then Exit;
  For I := 1 To Length(K) Do
    If J.P^[J.Nd[Nd].KS + I - 1] <> Ord(K[I]) Then Exit;
  JKeyIs := True;
End;

Function JGet(Var J : TJson; Nd : LongInt; Const K : String) : LongInt;
Var C : LongInt;
Begin
  JGet := -1;
  If (Nd < 0) Or (J.Nd[Nd].Kind <> JK_OBJ) Then Exit;
  C := J.Nd[Nd].Child;
  While C >= 0 Do
  Begin
    If JKeyIs(J, C, K) Then Begin JGet := C; Exit; End;
    C := J.Nd[C].Next;
  End;
End;

Function JFirst(Var J : TJson; Nd : LongInt) : LongInt;
Begin
  If (Nd < 0) Or Not (J.Nd[Nd].Kind In [JK_OBJ, JK_ARR]) Then JFirst := -1 Else JFirst := J.Nd[Nd].Child;
End;

Function JNext(Var J : TJson; Nd : LongInt) : LongInt;
Begin
  If Nd < 0 Then JNext := -1 Else JNext := J.Nd[Nd].Next;
End;

Function JKind(Var J : TJson; Nd : LongInt) : LongInt;
Begin
  If Nd < 0 Then JKind := JK_NONE Else JKind := J.Nd[Nd].Kind;
End;

Function JCount(Var J : TJson; Nd : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  C := JFirst(J, Nd);
  While C >= 0 Do Begin Inc(N); C := J.Nd[C].Next; End;
  JCount := N;
End;

Function JItem(Var J : TJson; Nd, Ix : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := JFirst(J, Nd);
  While (C >= 0) And (Ix > 0) Do Begin C := J.Nd[C].Next; Dec(Ix); End;
  JItem := C;
End;

{ decode une chaine JSON (echappements, UTF-8) vers la page 850 ; si T
  n'est pas nil, la valeur brute (octets) y est aussi recopiee }
Function JDecode(Var J : TJson; Nd : LongInt; T : Pointer; Ascii : Boolean) : String;
Var R : String; I, E, U, C, K, B2 : LongInt; Tk : ^TTok;
Begin
  R := '';
  Tk := T;
  If Tk <> Nil Then TokClear(Tk^);
  JDecode := '';
  If Nd < 0 Then Exit;
  I := J.Nd[Nd].S; E := I + J.Nd[Nd].L;
  If J.Nd[Nd].Kind <> JK_STR Then
  Begin
    While (I < E) And (Length(R) < 255) Do Begin R := R + Chr(J.P^[I]); Inc(I); End;
    If Tk <> Nil Then
      For K := 1 To Length(R) Do Begin Tk^.B[K - 1] := Ord(R[K]); Tk^.N := K; End;
    JDecode := R;
    Exit;
  End;
  While I < E Do
  Begin
    C := J.P^[I]; Inc(I);
    U := C;
    If C = 92 Then
    Begin
      If I >= E Then Break;
      C := J.P^[I]; Inc(I);
      Case C Of
        110 : U := 10;
        116 : U := 9;
        114 : U := 13;
        98 : U := 8;
        102 : U := 12;
        117 :
          Begin
            U := 0;
            For K := 1 To 4 Do
              If I < E Then
              Begin
                B2 := HexVal(Chr(J.P^[I]));
                If B2 >= 0 Then U := U * 16 + B2;
                Inc(I);
              End;
          End;
      Else
        U := C;
      End;
    End
    Else If (C >= $C0) And (C < $E0) And (I < E) Then
    Begin
      U := ((C And $1F) Shl 6) Or (J.P^[I] And $3F); Inc(I);
    End
    Else If (C >= $E0) And (C < $F0) And (I + 1 < E) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((J.P^[I] And $3F) Shl 6) Or (J.P^[I + 1] And $3F); I := I + 2;
    End
    Else If C >= $F0 Then
    Begin
      U := 63;
      While (I < E) And ((J.P^[I] And $C0) = $80) Do Inc(I);
    End;
    If Tk <> Nil Then
      If (Tk^.N < SizeOf(Tk^.B)) And (U < 128) Then
      Begin
        Tk^.B[Tk^.N] := U; Inc(Tk^.N);
      End;
    If Length(R) < 255 Then
    Begin
      If Ascii Then
      Begin
        If U < 128 Then R := R + Chr(U) Else R := R + '?';
      End
      Else R := R + Chr(UniTo850(U));
    End;
  End;
  JDecode := R;
End;

Function JStr(Var J : TJson; Nd : LongInt) : String;
Begin
  JStr := JDecode(J, Nd, Nil, False);
End;

Function JStrK(Var J : TJson; Nd : LongInt; Const K : String) : String;
Begin
  JStrK := JDecode(J, JGet(J, Nd, K), Nil, False);
End;

{ valeur en ASCII (identifiants, adresses, jetons courts) }
Function JAsc(Var J : TJson; Nd : LongInt; Const K : String) : String;
Begin
  JAsc := JDecode(J, JGet(J, Nd, K), Nil, True);
End;

Procedure JTokK(Var J : TJson; Nd : LongInt; Const K : String; Var T : TTok);
Var S : String;
Begin
  S := JDecode(J, JGet(J, Nd, K), @T, True);
End;

Function JIntK(Var J : TJson; Nd : LongInt; Const K : String; Df : LongInt) : LongInt;
Var C : LongInt; S : String; P : LongInt;
Begin
  C := JGet(J, Nd, K);
  If (C < 0) Or Not (J.Nd[C].Kind In [JK_NUM, JK_STR]) Then Begin JIntK := Df; Exit; End;
  S := JDecode(J, C, Nil, True);
  P := Pos('.', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  JIntK := SInt(S, Df);
End;

Function JBoolK(Var J : TJson; Nd : LongInt; Const K : String; Df : Boolean) : Boolean;
Var C : LongInt;
Begin
  C := JGet(J, Nd, K);
  If C < 0 Then JBoolK := Df
  Else If J.Nd[C].Kind = JK_TRUE Then JBoolK := True
  Else If J.Nd[C].Kind = JK_FALSE Then JBoolK := False
  Else If J.Nd[C].Kind = JK_NUM Then JBoolK := JDecode(J, C, Nil, True) <> '0'
  Else If J.Nd[C].Kind = JK_STR Then JBoolK := LoS(JDecode(J, C, Nil, True)) = 'true'
  Else JBoolK := Df;
End;

{ ==================================================================== }
{ Dates                                                                 }
{ ==================================================================== }

{ jours depuis le 1er janvier 1970 (calendrier gregorien) }
Function DaysFrom(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Y := Y - 1;
  If Y >= 0 Then Era := Y Div 400 Else Era := (Y - 399) Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Doy := (153 * (M - 3) + 2) Div 5 + D - 1 Else Doy := (153 * (M + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysFrom := Era * 146097 + Doe - 719468;
End;

Procedure CivilOf(T : LongInt; Var Y, M, D : LongInt);
Var Zd, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Zd := T + 719468;
  If Zd >= 0 Then Era := Zd Div 146097 Else Era := (Zd - 146096) Div 146097;
  Doe := Zd - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

{ heure locale en secondes depuis 1970 }
Function NowSec : LongInt;
Var Dt : Array[0..11] Of Byte;
Begin
  FillChar(Dt, SizeOf(Dt), 0);
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  { DATETIME : heures, minutes, secondes, centiemes, jour, mois, annee (16) }
  NowSec := DaysFrom(Dt[6] + Dt[7] * 256, Dt[5], Dt[4]) * 86400 + Dt[0] * 3600 + Dt[1] * 60 + Dt[2];
End;

{ "AAAA-MM-JJ HH:MM:SS" }
Function SecText(T : LongInt) : String;
Var Y, M, D, S : LongInt;
Begin
  CivilOf(T Div 86400, Y, M, D);
  S := T Mod 86400;
  SecText := IStr(Y) + '-' + Two(M) + '-' + Two(D) + ' ' + Two(S Div 3600) + ':' + Two((S Div 60) Mod 60) + ':' + Two(S Mod 60);
End;

{ "2026-12-27T14:03:22+00:00" ou "...Z" -> secondes (le decalage est ignore) }
Function IsoSec(Const S : String) : LongInt;
Var Y, M, D, H, Mi, Se : LongInt;
Begin
  IsoSec := 0;
  If Length(S) < 10 Then Exit;
  Y := SInt(Copy(S, 1, 4), 0); M := SInt(Copy(S, 6, 2), 0); D := SInt(Copy(S, 9, 2), 0);
  H := 0; Mi := 0; Se := 0;
  If Length(S) >= 19 Then
  Begin
    H := SInt(Copy(S, 12, 2), 0); Mi := SInt(Copy(S, 15, 2), 0); Se := SInt(Copy(S, 18, 2), 0);
  End;
  If (Y < 1970) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Exit;
  IsoSec := DaysFrom(Y, M, D) * 86400 + H * 3600 + Mi * 60 + Se;
End;

{ "2026-12-27T14:03:22+0000" (format de start_time de BlinkPy) }
Function IsoOf(T : LongInt) : String;
Var Y, M, D, S : LongInt;
Begin
  CivilOf(T Div 86400, Y, M, D);
  S := T Mod 86400;
  IsoOf := IStr(Y) + '-' + Two(M) + '-' + Two(D) + 'T' + Two(S Div 3600) + ':' + Two((S Div 60) Mod 60) + ':' +
    Two(S Mod 60) + '+0000';
End;

{ le decodeur JPEG appelle JpgYield entre les rangees de blocs : le fil de
  travail est preemptible (KrnTaskCtl 37), rien a faire }
Procedure JpgYield;
Begin
End;
{ ==== JPEG : debut ==== }

{ ------------------------------------------------------------------------
  Decodeur JPEG de base (ISO 10918-1, processus sequentiel DCT, Huffman,
  8 bits) pour les trames MJPEG des cameras USB (UVC).

  Interface (tous les parametres sont des LongInt ; les adresses aussi) :

    Procedure JpgInitTables;
      Calcule les tables (saturation, YCbCr -> RGB, Huffman par defaut a la
      premiere trame). A appeler une fois au chargement de la DLL ; les
      fonctions ci-dessous l'appellent elles-memes si on l'a oubliee.

    Function JpgInfo(Src, Len : LongInt; Var W, H, Comp, Samp : LongInt)
      : LongInt;
      Lit les en-tetes jusqu'au SOF. W, H : dimensions ; Comp : 1 (gris)
      ou 3 (YCbCr) ; Samp : facteurs de la luminance (H shl 4) Or V, soit
      $11 = 4:4:4 (ou gris), $21 = 4:2:2, $22 = 4:2:0, $12 = 4:4:0.
      Resultat 0 ou un code d'erreur JPG_ERR_* (<0). Pour un JPEG
      progressif ou arithmetique, W, H, Comp sont remplis et le resultat
      est JPG_ERR_UNSUP.

    Function JpgDecode(Src, Len, Dst, Stride, MaxW, MaxH, Scale, Flags
      : LongInt) : LongInt;
      Decode la trame Src (Len octets) dans Dst en BGR 24 bits (octets B,
      G, R ; Stride octets par ligne). Scale = 1, 2, 4 ou 8 : image reduite
      d'autant (IDCT 8x8, 4x4, 2x2 ou DC seul) ; l'image produite fait
      ((W+Scale-1) div Scale) x ((H+Scale-1) div Scale) points, coupee a
      MaxW x MaxH et a Stride div 3 points par ligne : rien n'est jamais
      ecrit hors de ce rectangle. Flags bit 0 (JPG_FL_BOTTOMUP) : lignes de
      bas en haut (la premiere ligne de l'image va dans la derniere ligne
      du rectangle, comme les bitmaps de GpiDrawBits).
      Resultat : 0 = image complete ; >0 = image partielle (trame tronquee
      ou corrompue), nombre de MCU decodes et dessines ; <0 = erreur
      JPG_ERR_*, rien d'utile n'a ete dessine.

    Procedure Yuy2ToBgr(Src, W, H, SrcStride, Dst, DstStride, Scale,
      Flags : LongInt);
      Trame YUYV 4:2:2 (Y0 U Y1 V) -> BGR 24 bits ; W est arrondi au pair.
    Procedure Nv12ToBgr(Src, W, H, Dst, DstStride, Scale, Flags : LongInt);
      Trame NV12 (plan Y de W x H octets puis plan UV entrelace de
      W x H/2 octets) -> BGR 24 bits ; W et H sont arrondis au pair.
      Ces deux formats viennent de la video (BT.601, Y de 16 a 235) ;
      Scale et Flags comme pour JpgDecode (sous-echantillonnage simple),
      l'appelant fournit un Dst de ((H+Scale-1) div Scale) lignes.

  Fonctionnement :

  - En-tetes : SOI, puis segments jusqu'au SOS. SOF0 et SOF1 (8 bits, 1 ou
    3 composantes, facteurs 1 ou 2) sont acceptes ; SOF2 (progressif),
    SOF3 (sans perte), les SOF arithmetiques et DAC renvoient
    JPG_ERR_UNSUP. DQT (8 ou 16 bits), DHT, DRI ; APPn et COM sont sautes.
    Chaque lecture est bornee par la longueur du segment, elle-meme bornee
    par Len.
  - Huffman : 8 tables (DC 0..3, AC 0..3). Une table dont le segment DHT
    manque dans la trame (format "AVI1" des webcams) est remplacee par la
    table par defaut de la norme (annexe K.3). Une DHT identique a celle de
    la trame precedente n'est pas reconstruite (comparaison des octets).
    Decodage par table de 9 bits (longueur + symbole), puis recherche par
    longueur (codes de 10 a 16 bits). Pour les AC, une seconde table de 9
    bits donne directement saut + valeur + nombre de bits pour les codes
    courts suivis de leur valeur (cas le plus frequent).
  - Lecture des bits : tampon de 32 bits cadre a gauche (JpgBB) rempli par
    octets ; FF00 donne FF ; un marqueur (FF suivi d'autre chose que 00)
    ou la fin des donnees arretent la lecture et fournissent des zeros
    "fictifs" (JpgBF les compte) : apres chaque MCU, si des bits fictifs
    ont ete consommes, les donnees etaient tronquees ou corrompues et le
    MCU n'est pas dessine.
  - Redemarrage (DRI / RSTn) : a la fin de chaque intervalle, on cherche le
    marqueur RSTn suivant (en sautant les octets parasites). Si son numero
    ne suit pas, des intervalles ont ete perdus (paquets USB manquants) :
    on les saute et on reprend au bon MCU. Une erreur dans un intervalle
    fait de meme. Sans DRI, une erreur arrete le decodage (image
    partielle).
  - IDCT : entiere, celle de la bibliotheque de l'IJG ("jidctint", LLM,
    13 bits de constantes, 2 bits de plus au premier passage), sans
    multiplication pour les colonnes et lignes nulles ; les blocs reduits
    a leur seul coefficient DC (tres frequents) sont remplis directement.
    Reductions : 4x4 et 2x2 de "jidctred" (IJG), DC seul pour 1/8.
    Le decalage arithmetique vers la droite (shr est logique) se fait en
    ajoutant un biais de 2^30 avant shr ; le resultat final est masque sur
    10 bits puis sature par une table : meme des coefficients absurdes ne
    peuvent pas faire sortir un index de sa table.
  - Couleur : formules JFIF de l'IJG en entiers (tables de 256 entrees
    precalculees, saturation par table JpgClip de 2048 entrees centree sur
    1024). Chrominance sous-echantillonnee : repetition du point (pas de
    lissage). Sortie directe dans Dst, MCU par MCU.
  - Limites : 1 ou 3 composantes, une seule passe entrelacee, facteurs
    d'echantillonnage 1 ou 2, precision 8 bits, valeurs de quantification
    ramenees a 2047 au plus, DNL non gere (hauteur 0 refusee).
  ------------------------------------------------------------------------ }

Const
  JPG_OK          =  0;
  JPG_ERR_PARAM   = -1;  { parametre invalide }
  JPG_ERR_NOJPEG  = -2;  { pas de SOI : pas un JPEG }
  JPG_ERR_TRUNC   = -3;  { en-tetes tronques }
  JPG_ERR_UNSUP   = -4;  { progressif, arithmetique, 12 bits, CMYK... }
  JPG_ERR_FORMAT  = -5;  { en-tete incoherent }
  JPG_ERR_TABLE   = -6;  { table de Huffman ou de quantification invalide }
  JPG_ERR_DATA    = -7;  { donnees corrompues des le premier MCU }

  JPG_FL_BOTTOMUP = 1;

  { constantes de l'IDCT (FIX(x) = x * 8192 arrondi) }
  JPG_F0298 = 2446;   JPG_F0390 = 3196;   JPG_F0541 = 4433;
  JPG_F0765 = 6270;   JPG_F0899 = 7373;   JPG_F1175 = 9633;
  JPG_F1501 = 12299;  JPG_F1847 = 15137;  JPG_F1961 = 16069;
  JPG_F2053 = 16819;  JPG_F2562 = 20995;  JPG_F3072 = 25172;
  JPG_F0211 = 1730;   JPG_F0509 = 4176;   JPG_F0601 = 4926;
  JPG_F0720 = 5906;   JPG_F0850 = 6967;   JPG_F1061 = 8697;
  JPG_F1272 = 10426;  JPG_F1451 = 11893;  JPG_F2172 = 17799;
  JPG_F3624 = 29692;
  { biais du decalage arithmetique : 2^30 + arrondi ; a soustraire apres }
  JPG_B11  = 1073742848;  JPG_B11S = 524288;   { 1er passage 8x8 : 11 bits }
  JPG_B12  = 1073743872;  JPG_B12S = 262144;   { 1er passage 4x4 : 12 bits }
  JPG_B13  = 1073745920;  JPG_B13S = 131072;   { 1er passage 2x2 : 13 bits }
  { arrondi + 128 (centrage) du second passage, avant shr puis And 1023 }
  JPG_R18  = 33685504;    { 2^17 + 128 * 2^18 }
  JPG_R19  = 67371008;    { 2^18 + 128 * 2^19 }
  JPG_R20  = 134742016;   { 2^19 + 128 * 2^20 }
  JPG_R5   = 4112;        { 2^4  + 128 * 2^5  (ligne reduite au DC) }
  JPG_R3   = 1028;        { 2^2  + 128 * 2^3  (bloc reduit au DC)   }

  { ordre zigzag -> ordre naturel ; 64..79 : garde pour un saut trop long }
  JpgZz : Array[0..79] of Byte = (
     0, 1, 8,16, 9, 2, 3,10,17,24,32,25,18,11, 4, 5,
    12,19,26,33,40,48,41,34,27,20,13, 6, 7,14,21,28,
    35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,
    58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63,
    63,63,63,63,63,63,63,63,63,63,63,63,63,63,63,63);

  { tables de Huffman par defaut (norme, annexe K.3) }
  JpgDcLBits : Array[0..15] of Byte = (
    $00,$01,$05,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00);
  JpgDcCBits : Array[0..15] of Byte = (
    $00,$03,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00);
  JpgAcLBits : Array[0..15] of Byte = (
    $00,$02,$01,$03,$03,$02,$04,$03,$05,$05,$04,$04,$00,$00,$01,$7D);
  JpgAcLVal : Array[0..161] of Byte = (
    $01,$02,$03,$00,$04,$11,$05,$12,$21,$31,$41,$06,$13,$51,$61,$07,
    $22,$71,$14,$32,$81,$91,$A1,$08,$23,$42,$B1,$C1,$15,$52,$D1,$F0,
    $24,$33,$62,$72,$82,$09,$0A,$16,$17,$18,$19,$1A,$25,$26,$27,$28,
    $29,$2A,$34,$35,$36,$37,$38,$39,$3A,$43,$44,$45,$46,$47,$48,$49,
    $4A,$53,$54,$55,$56,$57,$58,$59,$5A,$63,$64,$65,$66,$67,$68,$69,
    $6A,$73,$74,$75,$76,$77,$78,$79,$7A,$83,$84,$85,$86,$87,$88,$89,
    $8A,$92,$93,$94,$95,$96,$97,$98,$99,$9A,$A2,$A3,$A4,$A5,$A6,$A7,
    $A8,$A9,$AA,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$C2,$C3,$C4,$C5,
    $C6,$C7,$C8,$C9,$CA,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9,$DA,$E1,$E2,
    $E3,$E4,$E5,$E6,$E7,$E8,$E9,$EA,$F1,$F2,$F3,$F4,$F5,$F6,$F7,$F8,
    $F9,$FA);
  JpgAcCBits : Array[0..15] of Byte = (
    $00,$02,$01,$02,$04,$04,$03,$04,$07,$05,$04,$04,$00,$01,$02,$77);
  JpgAcCVal : Array[0..161] of Byte = (
    $00,$01,$02,$03,$11,$04,$05,$21,$31,$06,$12,$41,$51,$07,$61,$71,
    $13,$22,$32,$81,$08,$14,$42,$91,$A1,$B1,$C1,$09,$23,$33,$52,$F0,
    $15,$62,$72,$D1,$0A,$16,$24,$34,$E1,$25,$F1,$17,$18,$19,$1A,$26,
    $27,$28,$29,$2A,$35,$36,$37,$38,$39,$3A,$43,$44,$45,$46,$47,$48,
    $49,$4A,$53,$54,$55,$56,$57,$58,$59,$5A,$63,$64,$65,$66,$67,$68,
    $69,$6A,$73,$74,$75,$76,$77,$78,$79,$7A,$82,$83,$84,$85,$86,$87,
    $88,$89,$8A,$92,$93,$94,$95,$96,$97,$98,$99,$9A,$A2,$A3,$A4,$A5,
    $A6,$A7,$A8,$A9,$AA,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$C2,$C3,
    $C4,$C5,$C6,$C7,$C8,$C9,$CA,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$D9,$DA,
    $E2,$E3,$E4,$E5,$E6,$E7,$E8,$E9,$EA,$F2,$F3,$F4,$F5,$F6,$F7,$F8,
    $F9,$FA);

Type
  JpgPB = ^Byte;
  JpgPL = ^LongInt;

Var
  JpgInitOk : LongInt;
  JpgClip   : Array[0..2047] of Byte;    { JpgClip[I] = sature(I - 1024) }
  JpgRl     : Array[0..1023] of Byte;    { sortie IDCT (+128) masquee }
  JpgRl4    : Array[0..1023] of LongInt; { idem, 4 octets identiques }
  JpgZm     : Array[0..63] of LongInt;   { masques colonne / lignes   }
  JpgACf, JpgAWs, JpgASm, JpgAClip, JpgANz : LongInt;  { adresses }
  JpgCrR, JpgCbB, JpgCbG, JpgCrG : Array[0..255] of LongInt;   { JFIF }
  JpgVY, JpgVRv, JpgVGu, JpgVGv, JpgVBu : Array[0..255] of LongInt; { video }
  JpgExtT, JpgExtO : Array[0..16] of LongInt;  { extension de signe }
  { quantification : 4 tables de 64 valeurs, ordre zigzag }
  JpgQt     : Array[0..255] of LongInt;
  JpgQOk    : Array[0..3] of LongInt;
  { Huffman : tables 0..3 = DC, 4..7 = AC }
  JpgHLk    : Array[0..4095] of LongInt;  { 8 x 512 : (long shl 8) Or symb }
  JpgHFa    : Array[0..2047] of LongInt;  { 4 x 512 : AC rapide }
  JpgHMx    : Array[0..143] of LongInt;   { 8 x 18 : plus grand code }
  JpgHVo    : Array[0..143] of LongInt;   { 8 x 18 : decalage des valeurs }
  JpgHVl    : Array[0..2047] of Byte;     { 8 x 256 : symboles }
  JpgHSt    : Array[0..7] of LongInt;     { 0 rien, 1 defaut, 2 DHT, 3 DHT ancienne }
  JpgHRw    : Array[0..2175] of Byte;     { 8 x 272 : DHT brute (cache) }
  JpgHRn    : Array[0..7] of LongInt;
  JpgHBt    : Array[0..16] of LongInt;
  { trame }
  JpgW, JpgH, JpgNc, JpgPrec, JpgHmax, JpgVmax, JpgDri, JpgSof : LongInt;
  JpgCId, JpgCH, JpgCV, JpgCTq, JpgCTd, JpgCTa, JpgPred : Array[0..3] of LongInt;
  JpgSNs    : LongInt;
  JpgSC     : Array[0..3] of LongInt;
  JpgEnt    : LongInt;
  { lecteur de bits }
  JpgBP, JpgBE, JpgBB, JpgBN, JpgBF, JpgBM, JpgBErr : LongInt;
  { MCU : au plus 12 blocs }
  JpgNb     : LongInt;
  JpgPlC, JpgPlO, JpgPlD, JpgPlA, JpgPlQ, JpgPlS, JpgPlZ : Array[0..11] of LongInt;
  JpgCf     : Array[0..767] of LongInt;   { coefficients (ordre naturel) }
  JpgNz     : Array[0..767] of Byte;      { positions non nulles par bloc }
  JpgNzN    : Array[0..11] of LongInt;
  JpgBMk, JpgBSa : Array[0..11] of LongInt;   { masques, somme des |coef| }
  JpgWs     : Array[0..63] of LongInt;
  JpgSm     : Array[0..767] of Byte;      { echantillons : 3 x 16 x 16 }
  { sortie }
  JpgODst, JpgOStr, JpgOEh, JpgOFl, JpgCvM, JpgShY : LongInt;
  JpgSx, JpgSy, JpgCz : Array[0..3] of LongInt;

Procedure JpgInitTables;
Var I, X : LongInt;
Begin
  For I := 0 To 2047 Do
    If I < 1024 Then JpgClip[I] := 0
    Else If I > 1279 Then JpgClip[I] := 255
    Else JpgClip[I] := I - 1024;
  For I := 0 To 1023 Do
    If I < 256 Then JpgRl[I] := I
    Else If I < 512 Then JpgRl[I] := 255
    Else JpgRl[I] := 0;
  JpgACf := LongInt(@JpgCf[0]);
  JpgAWs := LongInt(@JpgWs[0]);
  JpgASm := LongInt(@JpgSm[0]);
  JpgANz := LongInt(@JpgNz[0]);
  JpgAClip := LongInt(@JpgClip[0]);
  For I := 0 To 1023 Do
  Begin
    X := LongInt(@JpgRl4[I]);
    JpgPB(X)^ := JpgRl[I];
    JpgPB(X + 1)^ := JpgRl[I];
    JpgPB(X + 2)^ := JpgRl[I];
    JpgPB(X + 3)^ := JpgRl[I];
  End;
  { JpgZm[z] : bit de la colonne de z dans l'octet 0 ; et, selon la ligne
    de z, dans l'octet 1 (ligne >= 1), 2 (ligne >= 2), 3 (ligne >= 4) }
  For I := 0 To 63 Do
  Begin
    X := 1 shl (I And 7);
    JpgZm[I] := X;
    If I >= 8 Then JpgZm[I] := JpgZm[I] Or (X shl 8);
    If I >= 16 Then JpgZm[I] := JpgZm[I] Or (X shl 16);
    If I >= 32 Then JpgZm[I] := JpgZm[I] Or (X shl 24);
  End;
  For I := 0 To 255 Do
  Begin
    X := I - 128;
    { (1024 shl 16) : biais qui rend la somme positive avant shr 16 ;
      JpgCrR et JpgCbB donnent directement l'adresse dans JpgClip }
    JpgCrR[I] := JpgAClip + ((91881 * X + 32768 + 67108864) shr 16);
    JpgCbB[I] := JpgAClip + ((116130 * X + 32768 + 67108864) shr 16);
    JpgCbG[I] := 67108864 - 22554 * X;
    JpgCrG[I] := 32768 - 46802 * X;
    JpgVY[I]  := 298 * (I - 16) + 128 + 262144;
    JpgVRv[I] := 409 * X;
    JpgVGu[I] := -100 * X;
    JpgVGv[I] := -208 * X;
    JpgVBu[I] := 516 * X;
  End;
  JpgExtT[0] := 0;
  JpgExtO[0] := 0;
  For I := 1 To 16 Do
  Begin
    JpgExtT[I] := 1 shl (I - 1);
    JpgExtO[I] := 1 - (1 shl I);
  End;
  For I := 0 To 7 Do
  Begin
    JpgHSt[I] := 0;
    JpgHRn[I] := 0;
  End;
  For I := 0 To 3 Do JpgQOk[I] := 0;
  For I := 0 To 767 Do JpgCf[I] := 0;
  For I := 0 To 11 Do JpgNzN[I] := 0;
  JpgInitOk := 1;
End;

{ ---- tables de Huffman ---- }

{ construit la table T a partir de JpgHBt[1..16] et de JpgHVl[T*256..] }
Function JpgHBuild(T : LongInt) : LongInt;
Var L, I, J, Cd, K, N, Lb, Mb, E, F, R, S, V : LongInt;
Begin
  JpgHBuild := JPG_ERR_TABLE;
  JpgHSt[T] := 0;
  Lb := T shl 9;
  Mb := T * 18;
  For I := 0 To 511 Do JpgHLk[Lb + I] := 0;
  Cd := 0;
  K := 0;
  For L := 1 To 16 Do
  Begin
    N := JpgHBt[L];
    JpgHVo[Mb + L] := K - Cd;
    If N > 0 Then
    Begin
      If Cd + N > (1 shl L) Then Exit;
      For I := 0 To N - 1 Do
      Begin
        If L <= 9 Then
        Begin
          F := Lb + (Cd shl (9 - L));
          E := (L shl 8) Or JpgHVl[(T shl 8) + K];
          For J := 0 To (1 shl (9 - L)) - 1 Do JpgHLk[F + J] := E;
        End;
        Cd := Cd + 1;
        K := K + 1;
      End;
      JpgHMx[Mb + L] := Cd - 1;
    End
    Else JpgHMx[Mb + L] := -1;
    Cd := Cd shl 1;
  End;
  JpgHMx[Mb + 17] := -1;
  If T >= 4 Then
  Begin
    F := (T - 4) shl 9;
    For I := 0 To 511 Do
    Begin
      E := JpgHLk[Lb + I];
      V := 0;
      If E <> 0 Then
      Begin
        L := E shr 8;
        R := (E shr 4) And 15;
        S := E And 15;
        If (S > 0) And (L + S <= 9) Then
        Begin
          V := (I shr (9 - L - S)) And ((1 shl S) - 1);
          If V < JpgExtT[S] Then V := V + JpgExtO[S];
          V := ((V + 256) shl 8) Or (R shl 4) Or (L + S);
        End;
      End;
      JpgHFa[F + I] := V;
    End;
  End;
  JpgHBuild := JPG_OK;
End;

{ table par defaut (annexe K.3) dans l'emplacement T }
Function JpgHDefault(T : LongInt) : LongInt;
Var I, B, R : LongInt;
Begin
  B := T shl 8;
  If T < 4 Then
  Begin
    For I := 1 To 16 Do
      If (T And 1) = 0 Then JpgHBt[I] := JpgDcLBits[I - 1]
      Else JpgHBt[I] := JpgDcCBits[I - 1];
    For I := 0 To 11 Do JpgHVl[B + I] := I;
  End
  Else
  Begin
    For I := 1 To 16 Do
      If (T And 1) = 0 Then JpgHBt[I] := JpgAcLBits[I - 1]
      Else JpgHBt[I] := JpgAcCBits[I - 1];
    For I := 0 To 161 Do
      If (T And 1) = 0 Then JpgHVl[B + I] := JpgAcLVal[I]
      Else JpgHVl[B + I] := JpgAcCVal[I];
  End;
  R := JpgHBuild(T);
  JpgHRn[T] := 0;
  If R = JPG_OK Then JpgHSt[T] := 1;
  JpgHDefault := R;
End;

{ ---- segments ---- }

Function JpgSofSeg(Q, Se : LongInt) : LongInt;
Var I, C, V : LongInt;
Begin
  JpgSofSeg := JPG_ERR_FORMAT;
  If Q + 6 > Se Then Exit;
  JpgPrec := JpgPB(Q)^;
  JpgH := (JpgPB(Q + 1)^ shl 8) Or JpgPB(Q + 2)^;
  JpgW := (JpgPB(Q + 3)^ shl 8) Or JpgPB(Q + 4)^;
  JpgNc := JpgPB(Q + 5)^;
  JpgSof := 1;
  If JpgNc < 1 Then Exit;
  If (JpgNc <> 1) And (JpgNc <> 3) Then
  Begin
    JpgSofSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  If Q + 6 + 3 * JpgNc > Se Then Exit;
  JpgHmax := 1;
  JpgVmax := 1;
  For I := 0 To JpgNc - 1 Do
  Begin
    C := Q + 6 + I * 3;
    JpgCId[I] := JpgPB(C)^;
    V := JpgPB(C + 1)^;
    JpgCH[I] := V shr 4;
    JpgCV[I] := V And 15;
    JpgCTq[I] := JpgPB(C + 2)^;
    If (JpgCH[I] < 1) Or (JpgCV[I] < 1) Or (JpgCTq[I] > 3) Then Exit;
    If JpgCH[I] > JpgHmax Then JpgHmax := JpgCH[I];
    If JpgCV[I] > JpgVmax Then JpgVmax := JpgCV[I];
  End;
  If JpgNc = 1 Then
  Begin
    JpgCH[0] := 1;
    JpgCV[0] := 1;
    JpgHmax := 1;
    JpgVmax := 1;
  End;
  JpgSofSeg := JPG_ERR_UNSUP;
  If (JpgPrec <> 8) Or (JpgW = 0) Or (JpgH = 0) Then Exit;
  If (JpgHmax > 2) Or (JpgVmax > 2) Then Exit;
  JpgSofSeg := JPG_OK;
End;

Function JpgDqtSeg(Q, Se : LongInt) : LongInt;
Var V, T, K, B : LongInt;
Begin
  JpgDqtSeg := JPG_ERR_TABLE;
  While Q < Se Do
  Begin
    V := JpgPB(Q)^;
    T := V And 15;
    If T > 3 Then Exit;
    B := T shl 6;
    If (V shr 4) = 0 Then
    Begin
      If Q + 65 > Se Then Exit;
      For K := 0 To 63 Do JpgQt[B + K] := JpgPB(Q + 1 + K)^;
      Q := Q + 65;
    End
    Else If (V shr 4) = 1 Then
    Begin
      If Q + 129 > Se Then Exit;
      For K := 0 To 63 Do
      Begin
        V := (JpgPB(Q + 1 + K * 2)^ shl 8) Or JpgPB(Q + 2 + K * 2)^;
        If V > 2047 Then V := 2047;
        JpgQt[B + K] := V;
      End;
      Q := Q + 129;
    End
    Else Exit;
    JpgQOk[T] := 1;
  End;
  JpgDqtSeg := JPG_OK;
End;

Function JpgDhtSeg(Q, Se : LongInt) : LongInt;
Var V, T, K, Cnt, Rb, Same : LongInt;
Begin
  JpgDhtSeg := JPG_ERR_TABLE;
  While Q < Se Do
  Begin
    If Q + 17 > Se Then Exit;
    V := JpgPB(Q)^;
    If ((V shr 4) > 1) Or ((V And 15) > 3) Then Exit;
    T := ((V shr 4) shl 2) + (V And 15);
    Cnt := 0;
    For K := 1 To 16 Do
    Begin
      JpgHBt[K] := JpgPB(Q + K)^;
      Cnt := Cnt + JpgHBt[K];
    End;
    If (Cnt > 256) Or (Q + 17 + Cnt > Se) Then Exit;
    { meme table que dans une trame precedente : rien a reconstruire }
    Rb := T * 272;
    Same := 0;
    If (JpgHSt[T] >= 2) And (JpgHRn[T] = 16 + Cnt) Then
    Begin
      Same := 1;
      K := 0;
      While K < 16 + Cnt Do
      Begin
        If JpgHRw[Rb + K] <> JpgPB(Q + 1 + K)^ Then
        Begin
          Same := 0;
          Break;
        End;
        K := K + 1;
      End;
    End;
    If Same = 0 Then
    Begin
      For K := 0 To Cnt - 1 Do JpgHVl[(T shl 8) + K] := JpgPB(Q + 17 + K)^;
      If JpgHBuild(T) <> JPG_OK Then Exit;
      For K := 0 To 15 + Cnt Do JpgHRw[Rb + K] := JpgPB(Q + 1 + K)^;
      JpgHRn[T] := 16 + Cnt;
    End;
    JpgHSt[T] := 2;
    Q := Q + 17 + Cnt;
  End;
  JpgDhtSeg := JPG_OK;
End;

{ verifie (ou charge par defaut) la table de Huffman T avant le decodage }
Function JpgHReady(T : LongInt) : LongInt;
Begin
  JpgHReady := JPG_OK;
  If (JpgHSt[T] = 2) Or (JpgHSt[T] = 1) Then Exit;
  If (T And 3) <= 1 Then
  Begin
    JpgHReady := JpgHDefault(T);
    Exit;
  End;
  If JpgHSt[T] = 3 Then Exit;
  JpgHReady := JPG_ERR_TABLE;
End;

Function JpgSosSeg(Q, Se : LongInt) : LongInt;
Var Ns, I, J, C, Cs, V, Used, R : LongInt;
Begin
  JpgSosSeg := JPG_ERR_FORMAT;
  If JpgSof = 0 Then Exit;
  If Q + 1 > Se Then Exit;
  Ns := JpgPB(Q)^;
  If (Ns < 1) Or (Ns > 4) Or (Q + 4 + 2 * Ns > Se) Then Exit;
  If Ns <> JpgNc Then
  Begin
    JpgSosSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  Used := 0;
  For I := 0 To Ns - 1 Do
  Begin
    Cs := JpgPB(Q + 1 + 2 * I)^;
    V := JpgPB(Q + 2 + 2 * I)^;
    C := -1;
    For J := 0 To JpgNc - 1 Do
      If (C < 0) And (JpgCId[J] = Cs) And ((Used And (1 shl J)) = 0) Then C := J;
    If C < 0 Then
      If (Used And (1 shl I)) = 0 Then C := I Else Exit;
    Used := Used Or (1 shl C);
    JpgSC[I] := C;
    JpgCTd[C] := V shr 4;
    JpgCTa[C] := V And 15;
    If (JpgCTd[C] > 3) Or (JpgCTa[C] > 3) Then Exit;
  End;
  JpgSNs := Ns;
  { Ss doit valoir 0 pour un JPEG sequentiel }
  If JpgPB(Q + 1 + 2 * Ns)^ <> 0 Then
  Begin
    JpgSosSeg := JPG_ERR_UNSUP;
    Exit;
  End;
  For I := 0 To JpgNc - 1 Do
  Begin
    If JpgQOk[JpgCTq[I]] = 0 Then
    Begin
      JpgSosSeg := JPG_ERR_TABLE;
      Exit;
    End;
    R := JpgHReady(JpgCTd[I]);
    If R = JPG_OK Then R := JpgHReady(4 + JpgCTa[I]);
    If R <> JPG_OK Then
    Begin
      JpgSosSeg := R;
      Exit;
    End;
  End;
  JpgSosSeg := JPG_OK;
End;

{ lit les en-tetes ; Mode 0 : s'arrete au SOF ; Mode 1 : jusqu'au SOS }
Function JpgParse(Src, Len, Mode : LongInt) : LongInt;
Var P, E, M, L, Q, Se, I, R : LongInt;
Begin
  JpgParse := JPG_ERR_NOJPEG;
  JpgSof := 0;
  JpgDri := 0;
  JpgW := 0;
  JpgH := 0;
  JpgNc := 0;
  JpgSNs := 0;
  If (Src = 0) Or (Len < 4) Then Exit;
  E := Src + Len;
  { SOI, eventuellement apres quelques octets parasites }
  P := Src;
  Q := Src + 256;
  If Q > E - 1 Then Q := E - 1;
  R := 0;
  While P < Q Do
  Begin
    If JpgPB(P)^ = $FF Then
      If JpgPB(P + 1)^ = $D8 Then
      Begin
        R := 1;
        Break;
      End;
    P := P + 1;
  End;
  If R = 0 Then Exit;
  P := P + 2;
  For I := 0 To 7 Do If JpgHSt[I] = 2 Then JpgHSt[I] := 3;
  JpgParse := JPG_ERR_TRUNC;
  While P < E Do
  Begin
    If JpgPB(P)^ <> $FF Then
    Begin
      P := P + 1;
      Continue;
    End;
    If P + 1 >= E Then Exit;
    M := JpgPB(P + 1)^;
    If M = $FF Then
    Begin
      P := P + 1;
      Continue;
    End;
    P := P + 2;
    If (M = 0) Or (M = 1) Or (M = $D8) Or ((M >= $D0) And (M <= $D7)) Then Continue;
    If M = $D9 Then
    Begin
      JpgParse := JPG_ERR_FORMAT;
      Exit;
    End;
    If P + 2 > E Then Exit;
    L := (JpgPB(P)^ shl 8) Or JpgPB(P + 1)^;
    If L < 2 Then
    Begin
      JpgParse := JPG_ERR_FORMAT;
      Exit;
    End;
    If P + L > E Then Exit;
    Q := P + 2;
    Se := P + L;
    R := JPG_OK;
    Case M Of
      $C0, $C1 :
        Begin
          R := JpgSofSeg(Q, Se);
          If (R = JPG_OK) And (Mode = 0) Then
          Begin
            JpgParse := JPG_OK;
            Exit;
          End;
        End;
      $C2, $C3, $C5, $C6, $C7, $C9, $CA, $CB, $CD, $CE, $CF :
        Begin
          R := JpgSofSeg(Q, Se);
          R := JPG_ERR_UNSUP;
        End;
      $C4 : R := JpgDhtSeg(Q, Se);
      $CC : R := JPG_ERR_UNSUP;
      $DB : R := JpgDqtSeg(Q, Se);
      $DD : If L >= 4 Then JpgDri := (JpgPB(Q)^ shl 8) Or JpgPB(Q + 1)^;
      $DA :
        Begin
          If Mode = 0 Then R := JPG_ERR_FORMAT
          Else
          Begin
            R := JpgSosSeg(Q, Se);
            If R = JPG_OK Then
            Begin
              JpgEnt := Se;
              JpgParse := JPG_OK;
              Exit;
            End;
          End;
        End;
    End;
    If R <> JPG_OK Then
    Begin
      JpgParse := R;
      Exit;
    End;
    P := Se;
  End;
End;

Function JpgInfo(Src, Len : LongInt; Var W, H, Comp, Samp : LongInt) : LongInt;
Var R : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := 0;
  H := 0;
  Comp := 0;
  Samp := 0;
  R := JpgParse(Src, Len, 0);
  If JpgSof <> 0 Then
  Begin
    W := JpgW;
    H := JpgH;
    Comp := JpgNc;
    If JpgNc = 3 Then Samp := (JpgCH[0] shl 4) Or JpgCV[0] Else Samp := $11;
  End;
  JpgInfo := R;
End;

{ ---- lecture des bits ---- }

{ complete JpgBB a plus de 24 bits ; apres un marqueur ou la fin : zeros }
Procedure JpgFill;
Var B : LongInt;
Begin
  While JpgBN <= 24 Do
  Begin
    B := 0;
    If JpgBM = 0 Then
    Begin
      If JpgBP < JpgBE Then
      Begin
        B := JpgPB(JpgBP)^;
        If B <> $FF Then JpgBP := JpgBP + 1
        Else If JpgBP + 1 >= JpgBE Then
        Begin
          B := 0;
          JpgBM := 1;
        End
        Else If JpgPB(JpgBP + 1)^ = 0 Then JpgBP := JpgBP + 2
        Else
        Begin
          B := 0;
          JpgBM := 1;
        End;
      End
      Else JpgBM := 1;
    End;
    If JpgBM <> 0 Then JpgBF := JpgBF + 8;
    JpgBB := JpgBB Or (B shl (24 - JpgBN));
    JpgBN := JpgBN + 8;
  End;
End;

{ code de Huffman de 10 a 16 bits (JpgBN >= 16) }
Function JpgHSlow(T : LongInt) : LongInt;
Var L, C, B : LongInt;
Begin
  B := T * 18;
  For L := 10 To 16 Do
  Begin
    C := JpgBB shr (32 - L);
    If C <= JpgHMx[B + L] Then
    Begin
      JpgBB := JpgBB shl L;
      JpgBN := JpgBN - L;
      JpgHSlow := JpgHVl[(T shl 8) + ((C + JpgHVo[B + L]) And 255)];
      Exit;
    End;
  End;
  JpgBErr := 1;
  JpgBB := JpgBB shl 16;
  JpgBN := JpgBN - 16;
  JpgHSlow := 0;
End;

{ decode un bloc : coefficients dequantifies dans JpgCf[Bk*64..] ;
  Dt, At : tables DC (0..3) et AC (4..7) ; Qb : base de quantification ;
  C : composante (predicteur DC) ; DcO <> 0 : AC lus mais pas ranges.
  Note aussi les positions non nulles (JpgNz), les masques de colonnes et
  de lignes (JpgBMk) et la somme des valeurs absolues (JpgBSa). Une
  categorie de plus de 11 bits (DC) ou 10 bits (AC) n'existe pas en 8 bits :
  donnees corrompues. }
Procedure JpgDecBlk(Bk, Dt, At, Qb, C, DcO : LongInt);
Var Cf, Pc, E, S, K, V, N, Ab, Lb, Z, Mk, Sa : LongInt;
Begin
  Cf := Bk shl 6;
  Pc := JpgACf + (Cf shl 2);
  If JpgBN < 16 Then JpgFill;
  E := JpgHLk[(Dt shl 9) + (JpgBB shr 23)];
  If E <> 0 Then
  Begin
    S := E shr 8;
    JpgBB := JpgBB shl S;
    JpgBN := JpgBN - S;
    S := E And 15;
  End
  Else S := JpgHSlow(Dt) And 15;
  V := 0;
  If S <> 0 Then
  Begin
    If S > 11 Then
    Begin
      JpgBErr := 1;
      S := 11;
    End;
    If JpgBN < S Then JpgFill;
    V := JpgBB shr (32 - S);
    JpgBB := JpgBB shl S;
    JpgBN := JpgBN - S;
    If V < JpgExtT[S] Then V := V + JpgExtO[S];
  End;
  V := V + JpgPred[C];
  If V > 2047 Then V := 2047
  Else If V < -2048 Then V := -2048;
  JpgPred[C] := V;
  V := V * JpgQt[Qb];
  JpgPL(Pc)^ := V;
  If V < 0 Then Sa := -V Else Sa := V;
  Mk := 1;
  N := 0;
  Ab := (At - 4) shl 9;
  Lb := At shl 9;
  K := 1;
  While K < 64 Do
  Begin
    If JpgBN < 16 Then JpgFill;
    Z := JpgBB shr 23;
    E := JpgHFa[Ab + Z];
    If E <> 0 Then
    Begin
      { code court + valeur : tout est dans la table rapide }
      S := E And 15;
      JpgBB := JpgBB shl S;
      JpgBN := JpgBN - S;
      K := K + ((E shr 4) And 15);
      If K > 63 Then
      Begin
        JpgBErr := 1;
        Break;
      End;
      If DcO = 0 Then
      Begin
        Z := JpgZz[K];
        V := ((E shr 8) - 256) * JpgQt[Qb + K];
        JpgPL(Pc + (Z shl 2))^ := V;
        JpgNz[Cf + N] := Z;
        N := N + 1;
        Mk := Mk Or JpgZm[Z];
        If V < 0 Then Sa := Sa - V Else Sa := Sa + V;
      End;
      K := K + 1;
    End
    Else
    Begin
      E := JpgHLk[Lb + Z];
      If E <> 0 Then
      Begin
        S := E shr 8;
        JpgBB := JpgBB shl S;
        JpgBN := JpgBN - S;
        E := E And 255;
      End
      Else E := JpgHSlow(At);
      S := E And 15;
      If S = 0 Then
      Begin
        If E <> $F0 Then Break;    { EOB }
        K := K + 16;               { ZRL : 16 zeros }
      End
      Else
      Begin
        K := K + (E shr 4);
        If (K > 63) Or (S > 10) Then
        Begin
          JpgBErr := 1;
          Break;
        End;
        If JpgBN < S Then JpgFill;
        V := JpgBB shr (32 - S);
        JpgBB := JpgBB shl S;
        JpgBN := JpgBN - S;
        If DcO = 0 Then
        Begin
          If V < JpgExtT[S] Then V := V + JpgExtO[S];
          Z := JpgZz[K];
          V := V * JpgQt[Qb + K];
          JpgPL(Pc + (Z shl 2))^ := V;
          JpgNz[Cf + N] := Z;
          N := N + 1;
          Mk := Mk Or JpgZm[Z];
          If V < 0 Then Sa := Sa - V Else Sa := Sa + V;
        End;
        K := K + 1;
      End;
    End;
  End;
  JpgNzN[Bk] := N;
  JpgBMk[Bk] := Mk;
  JpgBSa[Bk] := Sa;
End;

{ remet a zero les coefficients du bloc Bk }
Procedure JpgClrBlk(Bk : LongInt);
Var I, Cf : LongInt;
Begin
  Cf := Bk shl 6;
  JpgCf[Cf] := 0;
  For I := 0 To JpgNzN[Bk] - 1 Do JpgCf[Cf + JpgNz[Cf + I]] := 0;
  JpgNzN[Bk] := 0;
End;

{ garde contre les debordements : si la somme des valeurs absolues des
  coefficients d'un bloc (JpgBSa) depasse 11000, un calcul des IDCT
  pourrait deborder de 32 bits (pire cas calcule pour 8x8, 4x4 et 2x2) ;
  ce bloc (tres contraste, ou corrompu) passe alors par JpgBig et
  JpgWsClamp, qui bornent coefficients et resultats intermediaires a des
  valeurs qu'un JPEG valide ne depasse jamais. }

{ voie sure : coefficients bornes a +-2047 }
Procedure JpgBig(Bk : LongInt);
Var I, Cf, Z : LongInt;
Begin
  Cf := Bk shl 6;
  If JpgCf[Cf] > 2047 Then JpgCf[Cf] := 2047
  Else If JpgCf[Cf] < -2047 Then JpgCf[Cf] := -2047;
  For I := 0 To JpgNzN[Bk] - 1 Do
  Begin
    Z := Cf + JpgNz[Cf + I];
    If JpgCf[Z] > 2047 Then JpgCf[Z] := 2047
    Else If JpgCf[Z] < -2047 Then JpgCf[Z] := -2047;
  End;
End;

{ voie sure : resultats du premier passage bornes a +-16383 }
Procedure JpgWsClamp;
Var I : LongInt;
Begin
  For I := 0 To 63 Do
    If JpgWs[I] > 16383 Then JpgWs[I] := 16383
    Else If JpgWs[I] < -16383 Then JpgWs[I] := -16383;
End;

{ IDCT 8x8 entiere (IJG jidctint) du bloc Bk vers JpgSm[O..] (pas 16).
  Les calculs avant chaque decalage sont exacts (entiers) : on peut donc
  regrouper les termes quand des entrees sont nulles sans changer un seul
  bit du resultat. Colonnes : seulement le DC, lignes 0-1, lignes 0-3, ou
  complete ; lignes : selon les colonnes non nulles (1, 2, 4 ou 8). }
Procedure JpgIdct8(Bk, O : LongInt);
Var P, Q, W, I, M, Ma, Mc, M2, M4, Bt, V, Kc, Big : LongInt;
    X0, X1, X2, X3, T0, T1, T2, T3, T10, T11, T12, T13, Z1, Z2, Z3, Z4, Z5 : LongInt;
Begin
  P := JpgACf + (Bk shl 8);
  Q := JpgASm + O;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl4[((JpgPL(P)^ + JPG_R3) shr 3) And 1023];
    For I := 1 To 8 Do
    Begin
      JpgPL(Q)^ := V;
      JpgPL(Q + 4)^ := V;
      Q := Q + 16;
    End;
    Exit;
  End;
  M := JpgBMk[Bk];
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  Ma := M And 255;
  Mc := (M shr 8) And 255;
  M2 := (M shr 16) And 255;
  M4 := (M shr 24) And 255;
  If Ma = 1 Then Kc := 1
  Else If (Ma And $FC) = 0 Then Kc := 2
  Else If (Ma And $F0) = 0 Then Kc := 4
  Else Kc := 8;
  { passage 1 : colonnes (les Kc premieres, seules lues au passage 2) }
  W := JpgAWs;
  Bt := 1;
  For I := 1 To Kc Do
  Begin
    If (Ma And Bt) = 0 Then
    Begin
      JpgPL(W)^ := 0;       JpgPL(W + 32)^ := 0;  JpgPL(W + 64)^ := 0;  JpgPL(W + 96)^ := 0;
      JpgPL(W + 128)^ := 0; JpgPL(W + 160)^ := 0; JpgPL(W + 192)^ := 0; JpgPL(W + 224)^ := 0;
    End
    Else If (Mc And Bt) = 0 Then
    Begin
      V := JpgPL(P)^ shl 2;
      JpgPL(W)^ := V;       JpgPL(W + 32)^ := V;  JpgPL(W + 64)^ := V;  JpgPL(W + 96)^ := V;
      JpgPL(W + 128)^ := V; JpgPL(W + 160)^ := V; JpgPL(W + 192)^ := V; JpgPL(W + 224)^ := V;
    End
    Else If (M2 And Bt) = 0 Then
    Begin
      { lignes 0 et 1 seulement }
      T0 := (JpgPL(P)^ shl 13) + JPG_B11;
      X1 := JpgPL(P + 32)^;
      T3 := X1 * 11363;
      T2 := X1 * JPG_F1175;
      T1 := X1 * 6437;
      X0 := X1 * 2260;
      JpgPL(W)^       := ((T0 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T0 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T0 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T0 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T0 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T0 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T0 + X0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T0 - X0) shr 11) - JPG_B11S;
    End
    Else If (M4 And Bt) = 0 Then
    Begin
      { lignes 0 a 3 seulement }
      T0 := (JpgPL(P)^ shl 13) + JPG_B11;
      X1 := JpgPL(P + 32)^;
      X2 := JpgPL(P + 64)^;
      X3 := JpgPL(P + 96)^;
      Z1 := X2 * JPG_F0541;
      Z2 := X2 * 10703;
      T10 := T0 + Z2;
      T13 := T0 - Z2;
      T11 := T0 + Z1;
      T12 := T0 - Z1;
      Z5 := (X1 + X3) * JPG_F1175;
      T3 := Z5 + X1 * JPG_F0211;
      T2 := Z5 - X3 * 11892;
      T1 := Z5 - X1 * JPG_F0390 - X3 * JPG_F2562;
      T0 := Z5 - X1 * JPG_F0899 - X3 * JPG_F1961;
      JpgPL(W)^       := ((T10 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T10 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T11 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T11 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T12 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T12 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T13 + T0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T13 - T0) shr 11) - JPG_B11S;
    End
    Else
    Begin
      Z2 := JpgPL(P + 64)^;
      Z3 := JpgPL(P + 192)^;
      Z1 := (Z2 + Z3) * JPG_F0541;
      T2 := Z1 - Z3 * JPG_F1847;
      T3 := Z1 + Z2 * JPG_F0765;
      Z2 := JpgPL(P)^;
      Z3 := JpgPL(P + 128)^;
      T0 := ((Z2 + Z3) shl 13) + JPG_B11;
      T1 := ((Z2 - Z3) shl 13) + JPG_B11;
      T10 := T0 + T3;
      T13 := T0 - T3;
      T11 := T1 + T2;
      T12 := T1 - T2;
      T0 := JpgPL(P + 224)^;
      T1 := JpgPL(P + 160)^;
      T2 := JpgPL(P + 96)^;
      T3 := JpgPL(P + 32)^;
      Z1 := T0 + T3;
      Z2 := T1 + T2;
      Z3 := T0 + T2;
      Z4 := T1 + T3;
      Z5 := (Z3 + Z4) * JPG_F1175;
      T0 := T0 * JPG_F0298;
      T1 := T1 * JPG_F2053;
      T2 := T2 * JPG_F3072;
      T3 := T3 * JPG_F1501;
      Z1 := -Z1 * JPG_F0899;
      Z2 := -Z2 * JPG_F2562;
      Z3 := Z5 - Z3 * JPG_F1961;
      Z4 := Z5 - Z4 * JPG_F0390;
      T0 := T0 + Z1 + Z3;
      T1 := T1 + Z2 + Z4;
      T2 := T2 + Z2 + Z3;
      T3 := T3 + Z1 + Z4;
      JpgPL(W)^       := ((T10 + T3) shr 11) - JPG_B11S;
      JpgPL(W + 224)^ := ((T10 - T3) shr 11) - JPG_B11S;
      JpgPL(W + 32)^  := ((T11 + T2) shr 11) - JPG_B11S;
      JpgPL(W + 192)^ := ((T11 - T2) shr 11) - JPG_B11S;
      JpgPL(W + 64)^  := ((T12 + T1) shr 11) - JPG_B11S;
      JpgPL(W + 160)^ := ((T12 - T1) shr 11) - JPG_B11S;
      JpgPL(W + 96)^  := ((T13 + T0) shr 11) - JPG_B11S;
      JpgPL(W + 128)^ := ((T13 - T0) shr 11) - JPG_B11S;
    End;
    P := P + 4;
    W := W + 4;
    Bt := Bt shl 1;
  End;
  If Big <> 0 Then JpgWsClamp;
  { passage 2 : lignes }
  W := JpgAWs;
  Case Kc Of
    1 :
      For I := 1 To 8 Do
      Begin
        V := JpgRl4[((JpgPL(W)^ + JPG_R5) shr 5) And 1023];
        JpgPL(Q)^ := V;
        JpgPL(Q + 4)^ := V;
        W := W + 32;
        Q := Q + 16;
      End;
    2 :
      For I := 1 To 8 Do
      Begin
        T0 := (JpgPL(W)^ shl 13) + JPG_R18;
        X1 := JpgPL(W + 4)^;
        T3 := X1 * 11363;
        T2 := X1 * JPG_F1175;
        T1 := X1 * 6437;
        X0 := X1 * 2260;
        JpgPB(Q)^     := JpgRl[((T0 + T3) shr 18) And 1023];
        JpgPB(Q + 7)^ := JpgRl[((T0 - T3) shr 18) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T0 + T2) shr 18) And 1023];
        JpgPB(Q + 6)^ := JpgRl[((T0 - T2) shr 18) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T0 + T1) shr 18) And 1023];
        JpgPB(Q + 5)^ := JpgRl[((T0 - T1) shr 18) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T0 + X0) shr 18) And 1023];
        JpgPB(Q + 4)^ := JpgRl[((T0 - X0) shr 18) And 1023];
        W := W + 32;
        Q := Q + 16;
      End;
    4 :
      For I := 1 To 8 Do
      Begin
        T0 := (JpgPL(W)^ shl 13) + JPG_R18;
        X1 := JpgPL(W + 4)^;
        X2 := JpgPL(W + 8)^;
        X3 := JpgPL(W + 12)^;
        Z1 := X2 * JPG_F0541;
        Z2 := X2 * 10703;
        T10 := T0 + Z2;
        T13 := T0 - Z2;
        T11 := T0 + Z1;
        T12 := T0 - Z1;
        Z5 := (X1 + X3) * JPG_F1175;
        T3 := Z5 + X1 * JPG_F0211;
        T2 := Z5 - X3 * 11892;
        T1 := Z5 - X1 * JPG_F0390 - X3 * JPG_F2562;
        T0 := Z5 - X1 * JPG_F0899 - X3 * JPG_F1961;
        JpgPB(Q)^     := JpgRl[((T10 + T3) shr 18) And 1023];
        JpgPB(Q + 7)^ := JpgRl[((T10 - T3) shr 18) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T11 + T2) shr 18) And 1023];
        JpgPB(Q + 6)^ := JpgRl[((T11 - T2) shr 18) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T12 + T1) shr 18) And 1023];
        JpgPB(Q + 5)^ := JpgRl[((T12 - T1) shr 18) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T13 + T0) shr 18) And 1023];
        JpgPB(Q + 4)^ := JpgRl[((T13 - T0) shr 18) And 1023];
        W := W + 32;
        Q := Q + 16;
      End;
  Else
    For I := 1 To 8 Do
    Begin
      Z2 := JpgPL(W + 8)^;
      Z3 := JpgPL(W + 24)^;
      Z1 := (Z2 + Z3) * JPG_F0541;
      T2 := Z1 - Z3 * JPG_F1847;
      T3 := Z1 + Z2 * JPG_F0765;
      Z2 := JpgPL(W)^;
      Z3 := JpgPL(W + 16)^;
      T0 := ((Z2 + Z3) shl 13) + JPG_R18;
      T1 := ((Z2 - Z3) shl 13) + JPG_R18;
      T10 := T0 + T3;
      T13 := T0 - T3;
      T11 := T1 + T2;
      T12 := T1 - T2;
      T0 := JpgPL(W + 28)^;
      T1 := JpgPL(W + 20)^;
      T2 := JpgPL(W + 12)^;
      T3 := JpgPL(W + 4)^;
      Z1 := T0 + T3;
      Z2 := T1 + T2;
      Z3 := T0 + T2;
      Z4 := T1 + T3;
      Z5 := (Z3 + Z4) * JPG_F1175;
      T0 := T0 * JPG_F0298;
      T1 := T1 * JPG_F2053;
      T2 := T2 * JPG_F3072;
      T3 := T3 * JPG_F1501;
      Z1 := -Z1 * JPG_F0899;
      Z2 := -Z2 * JPG_F2562;
      Z3 := Z5 - Z3 * JPG_F1961;
      Z4 := Z5 - Z4 * JPG_F0390;
      T0 := T0 + Z1 + Z3;
      T1 := T1 + Z2 + Z4;
      T2 := T2 + Z2 + Z3;
      T3 := T3 + Z1 + Z4;
      JpgPB(Q)^     := JpgRl[((T10 + T3) shr 18) And 1023];
      JpgPB(Q + 7)^ := JpgRl[((T10 - T3) shr 18) And 1023];
      JpgPB(Q + 1)^ := JpgRl[((T11 + T2) shr 18) And 1023];
      JpgPB(Q + 6)^ := JpgRl[((T11 - T2) shr 18) And 1023];
      JpgPB(Q + 2)^ := JpgRl[((T12 + T1) shr 18) And 1023];
      JpgPB(Q + 5)^ := JpgRl[((T12 - T1) shr 18) And 1023];
      JpgPB(Q + 3)^ := JpgRl[((T13 + T0) shr 18) And 1023];
      JpgPB(Q + 4)^ := JpgRl[((T13 - T0) shr 18) And 1023];
      W := W + 32;
      Q := Q + 16;
    End;
  End;
End;

{ IDCT reduite 4x4 (IJG jidctred) : image au 1/2. Comme pour JpgIdct8,
  les cas ou des entrees sont nulles sont regroupes sans changer le
  resultat. La colonne 4 n'est jamais lue. }
Procedure JpgIdct4(Bk, O : LongInt);
Var P, Q, W, I, M, Ma, Mc, M2, M4, Bt, V, Kc, Big : LongInt;
    X1, X2, X3, T0, T2, T10, T12, Z1, Z2, Z3, Z4 : LongInt;
Begin
  P := JpgACf + (Bk shl 8);
  Q := JpgASm + O;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl4[((JpgPL(P)^ + JPG_R3) shr 3) And 1023];
    JpgPL(Q)^ := V;
    JpgPL(Q + 16)^ := V;
    JpgPL(Q + 32)^ := V;
    JpgPL(Q + 48)^ := V;
    Exit;
  End;
  M := JpgBMk[Bk];
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  Ma := M And $EF;          { colonne 4 ignoree }
  Mc := (M shr 8) And 255;
  M2 := (M shr 16) And 255;
  M4 := (M shr 24) And 255;
  If Ma = 1 Then Kc := 1
  Else If (Ma And $FC) = 0 Then Kc := 2
  Else If (Ma And $F0) = 0 Then Kc := 4
  Else Kc := 8;
  W := JpgAWs;
  Bt := 1;
  For I := 1 To Kc Do
  Begin
    If Bt = 16 Then
    Else If (Ma And Bt) = 0 Then
    Begin
      JpgPL(W)^ := 0; JpgPL(W + 32)^ := 0; JpgPL(W + 64)^ := 0; JpgPL(W + 96)^ := 0;
    End
    Else If (Mc And Bt) = 0 Then
    Begin
      V := JpgPL(P)^ shl 2;
      JpgPL(W)^ := V; JpgPL(W + 32)^ := V; JpgPL(W + 64)^ := V; JpgPL(W + 96)^ := V;
    End
    Else If (M2 And Bt) = 0 Then
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      X1 := JpgPL(P + 32)^;
      Z1 := X1 * JPG_F2562;
      Z2 := X1 * JPG_F1061;
      JpgPL(W)^      := ((T0 + Z1) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T0 - Z1) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T0 + Z2) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T0 - Z2) shr 12) - JPG_B12S;
    End
    Else If (M4 And Bt) = 0 Then
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      X1 := JpgPL(P + 32)^;
      X2 := JpgPL(P + 64)^;
      X3 := JpgPL(P + 96)^;
      T2 := X2 * JPG_F1847;
      T10 := T0 + T2;
      T12 := T0 - T2;
      T0 := X1 * JPG_F1061 - X3 * JPG_F2172;
      T2 := X3 * JPG_F0899 + X1 * JPG_F2562;
      JpgPL(W)^      := ((T10 + T2) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T10 - T2) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T12 + T0) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T12 - T0) shr 12) - JPG_B12S;
    End
    Else
    Begin
      T0 := (JpgPL(P)^ shl 14) + JPG_B12;
      T2 := JpgPL(P + 64)^ * JPG_F1847 - JpgPL(P + 192)^ * JPG_F0765;
      T10 := T0 + T2;
      T12 := T0 - T2;
      Z1 := JpgPL(P + 224)^;
      Z2 := JpgPL(P + 160)^;
      Z3 := JpgPL(P + 96)^;
      Z4 := JpgPL(P + 32)^;
      T0 := Z2 * JPG_F1451 + Z4 * JPG_F1061 - Z1 * JPG_F0211 - Z3 * JPG_F2172;
      T2 := Z3 * JPG_F0899 + Z4 * JPG_F2562 - Z1 * JPG_F0509 - Z2 * JPG_F0601;
      JpgPL(W)^      := ((T10 + T2) shr 12) - JPG_B12S;
      JpgPL(W + 96)^ := ((T10 - T2) shr 12) - JPG_B12S;
      JpgPL(W + 32)^ := ((T12 + T0) shr 12) - JPG_B12S;
      JpgPL(W + 64)^ := ((T12 - T0) shr 12) - JPG_B12S;
    End;
    P := P + 4;
    W := W + 4;
    Bt := Bt shl 1;
  End;
  If Big <> 0 Then JpgWsClamp;
  W := JpgAWs;
  For I := 1 To 4 Do
  Begin
    Case Kc Of
      1 :
        JpgPL(Q)^ := JpgRl4[((JpgPL(W)^ + JPG_R5) shr 5) And 1023];
      2 :
        Begin
          T0 := (JpgPL(W)^ shl 14) + JPG_R19;
          X1 := JpgPL(W + 4)^;
          Z1 := X1 * JPG_F2562;
          Z2 := X1 * JPG_F1061;
          JpgPB(Q)^     := JpgRl[((T0 + Z1) shr 19) And 1023];
          JpgPB(Q + 3)^ := JpgRl[((T0 - Z1) shr 19) And 1023];
          JpgPB(Q + 1)^ := JpgRl[((T0 + Z2) shr 19) And 1023];
          JpgPB(Q + 2)^ := JpgRl[((T0 - Z2) shr 19) And 1023];
        End;
      4 :
        Begin
          T0 := (JpgPL(W)^ shl 14) + JPG_R19;
          X1 := JpgPL(W + 4)^;
          X3 := JpgPL(W + 12)^;
          T2 := JpgPL(W + 8)^ * JPG_F1847;
          T10 := T0 + T2;
          T12 := T0 - T2;
          T0 := X1 * JPG_F1061 - X3 * JPG_F2172;
          T2 := X3 * JPG_F0899 + X1 * JPG_F2562;
          JpgPB(Q)^     := JpgRl[((T10 + T2) shr 19) And 1023];
          JpgPB(Q + 3)^ := JpgRl[((T10 - T2) shr 19) And 1023];
          JpgPB(Q + 1)^ := JpgRl[((T12 + T0) shr 19) And 1023];
          JpgPB(Q + 2)^ := JpgRl[((T12 - T0) shr 19) And 1023];
        End;
    Else
      Begin
        T0 := (JpgPL(W)^ shl 14) + JPG_R19;
        T2 := JpgPL(W + 8)^ * JPG_F1847 - JpgPL(W + 24)^ * JPG_F0765;
        T10 := T0 + T2;
        T12 := T0 - T2;
        Z1 := JpgPL(W + 28)^;
        Z2 := JpgPL(W + 20)^;
        Z3 := JpgPL(W + 12)^;
        Z4 := JpgPL(W + 4)^;
        T0 := Z2 * JPG_F1451 + Z4 * JPG_F1061 - Z1 * JPG_F0211 - Z3 * JPG_F2172;
        T2 := Z3 * JPG_F0899 + Z4 * JPG_F2562 - Z1 * JPG_F0509 - Z2 * JPG_F0601;
        JpgPB(Q)^     := JpgRl[((T10 + T2) shr 19) And 1023];
        JpgPB(Q + 3)^ := JpgRl[((T10 - T2) shr 19) And 1023];
        JpgPB(Q + 1)^ := JpgRl[((T12 + T0) shr 19) And 1023];
        JpgPB(Q + 2)^ := JpgRl[((T12 - T0) shr 19) And 1023];
      End;
    End;
    W := W + 32;
    Q := Q + 16;
  End;
End;

{ IDCT reduite 2x2 (IJG jidctred) : image au 1/4 }
Procedure JpgIdct2(Bk, O : LongInt);
Var Cf, I, P, W, Ma, Mc, V, T0, T10, Big : LongInt;
Begin
  Cf := Bk shl 6;
  If JpgNzN[Bk] = 0 Then
  Begin
    V := JpgRl[((JpgCf[Cf] + JPG_R3) shr 3) And 1023];
    JpgSm[O] := V; JpgSm[O + 1] := V; JpgSm[O + 16] := V; JpgSm[O + 17] := V;
    Exit;
  End;
  Ma := JpgBMk[Bk] And 255;
  Mc := (JpgBMk[Bk] shr 8) And 255;
  Big := 0;
  If JpgBSa[Bk] > 11000 Then
  Begin
    Big := 1;
    JpgBig(Bk);
  End;
  For I := 0 To 7 Do
  Begin
    If (I = 2) Or (I = 4) Or (I = 6) Then Continue;
    P := Cf + I;
    If (Ma And (1 shl I)) = 0 Then
    Begin
      JpgWs[I] := 0;
      JpgWs[I + 8] := 0;
    End
    Else If (Mc And (1 shl I)) = 0 Then
    Begin
      V := JpgCf[P] shl 2;
      JpgWs[I] := V;
      JpgWs[I + 8] := V;
    End
    Else
    Begin
      T10 := JpgCf[P] shl 15;
      T0 := JpgCf[P + 56] * (-JPG_F0720) + JpgCf[P + 40] * JPG_F0850
          - JpgCf[P + 24] * JPG_F1272 + JpgCf[P + 8] * JPG_F3624;
      JpgWs[I]     := ((T10 + T0 + JPG_B13) shr 13) - JPG_B13S;
      JpgWs[I + 8] := ((T10 - T0 + JPG_B13) shr 13) - JPG_B13S;
    End;
  End;
  If Big <> 0 Then JpgWsClamp;
  W := 0;
  For I := 0 To 1 Do
  Begin
    T10 := JpgWs[W] shl 15;
    T0 := JpgWs[W + 7] * (-JPG_F0720) + JpgWs[W + 5] * JPG_F0850
        - JpgWs[W + 3] * JPG_F1272 + JpgWs[W + 1] * JPG_F3624;
    JpgSm[O]     := JpgRl[((T10 + T0 + JPG_R20) shr 20) And 1023];
    JpgSm[O + 1] := JpgRl[((T10 - T0 + JPG_R20) shr 20) And 1023];
    W := W + 8;
    O := O + 16;
  End;
End;

{ ecrit le MCU (JpgSm) en BGR : X0, Y0 en points de sortie, Wd x Ht.
  JpgCbB[Cb] et JpgCrR[Cr] sont des adresses dans JpgClip : le point vaut
  JpgPB(adresse + Y)^, sans autre calcul. }
Procedure JpgPutMcu(X0, Y0, Wd, Ht : LongInt);
Var J, I, D, Ys, Cs, Y, Cb, Cr, Pr, Pg, Pb, Np, Ac : LongInt;
Begin
  Ac := JpgAClip;
  Np := Wd shr 1;
  For J := 0 To Ht - 1 Do
  Begin
    If (JpgOFl And JPG_FL_BOTTOMUP) <> 0 Then
      D := JpgODst + (JpgOEh - 1 - Y0 - J) * JpgOStr + X0 * 3
    Else
      D := JpgODst + (Y0 + J) * JpgOStr + X0 * 3;
    Ys := JpgASm + (J shl 4);
    Case JpgCvM Of
      0 : { gris }
        For I := 1 To Wd Do
        Begin
          Y := JpgPB(Ys)^;
          JpgPB(D)^ := Y;
          JpgPB(D + 1)^ := Y;
          JpgPB(D + 2)^ := Y;
          D := D + 3;
          Ys := Ys + 1;
        End;
      1 : { chrominance a demi-largeur (4:2:2, 4:2:0) : par paires }
        Begin
          Cs := JpgASm + 256 + ((J shr JpgShY) shl 4);
          For I := 1 To Np Do
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Pb := JpgCbB[Cb];
            Pg := ((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac;
            Pr := JpgCrR[Cr];
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(Pb + Y)^;
            JpgPB(D + 1)^ := JpgPB(Pg + Y)^;
            JpgPB(D + 2)^ := JpgPB(Pr + Y)^;
            Y := JpgPB(Ys + 1)^;
            JpgPB(D + 3)^ := JpgPB(Pb + Y)^;
            JpgPB(D + 4)^ := JpgPB(Pg + Y)^;
            JpgPB(D + 5)^ := JpgPB(Pr + Y)^;
            D := D + 6;
            Ys := Ys + 2;
            Cs := Cs + 1;
          End;
          If (Wd And 1) <> 0 Then
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
            JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
            JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
          End;
        End;
      2 : { chrominance pleine largeur (4:4:4, 4:4:0) }
        Begin
          Cs := JpgASm + 256 + ((J shr JpgShY) shl 4);
          For I := 1 To Wd Do
          Begin
            Cb := JpgPB(Cs)^;
            Cr := JpgPB(Cs + 256)^;
            Y := JpgPB(Ys)^;
            JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
            JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
            JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
            D := D + 3;
            Ys := Ys + 1;
            Cs := Cs + 1;
          End;
        End;
    Else
      { cas general : chaque composante a ses facteurs }
      For I := 0 To Wd - 1 Do
      Begin
        Y := JpgSm[((J shr JpgSy[0]) shl 4) + (I shr JpgSx[0])];
        Cb := JpgSm[256 + ((J shr JpgSy[1]) shl 4) + (I shr JpgSx[1])];
        Cr := JpgSm[512 + ((J shr JpgSy[2]) shl 4) + (I shr JpgSx[2])];
        JpgPB(D)^ := JpgPB(JpgCbB[Cb] + Y)^;
        JpgPB(D + 1)^ := JpgPB(((JpgCbG[Cb] + JpgCrG[Cr]) shr 16) + Ac + Y)^;
        JpgPB(D + 2)^ := JpgPB(JpgCrR[Cr] + Y)^;
        D := D + 3;
      End;
    End;
  End;
End;

{ fin d'intervalle : cherche le RSTn suivant ; resultat n ou -1 }
Function JpgNextRst : LongInt;
Var P, M : LongInt;
Begin
  JpgBB := 0;
  JpgBN := 0;
  JpgBF := 0;
  JpgBM := 0;
  JpgBErr := 0;
  JpgPred[0] := 0;
  JpgPred[1] := 0;
  JpgPred[2] := 0;
  JpgPred[3] := 0;
  JpgNextRst := -1;
  P := JpgBP;
  While P + 1 < JpgBE Do
  Begin
    If JpgPB(P)^ = $FF Then
    Begin
      M := JpgPB(P + 1)^;
      If (M >= $D0) And (M <= $D7) Then
      Begin
        JpgBP := P + 2;
        JpgNextRst := M - $D0;
        Exit;
      End;
      If M = $D9 Then Break;
    End;
    P := P + 1;
  End;
  JpgBP := P;
End;

Function JpgDecode(Src, Len, Dst, Stride, MaxW, MaxH, Scale, Flags : LongInt) : LongInt;
Var R, Bs, Mw, Mh, Mx, My, Ew, Eh, Need, N, Mxx, Myy, Good, Bad : LongInt;
    Ri, RCnt, Intv, J, B, C, S, Bx, By, X0, Y0, Wd, Ht : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  JpgDecode := JPG_ERR_PARAM;
  If (Src = 0) Or (Len < 4) Or (Dst = 0) Or (Stride < 3) Or (MaxW < 1) Or (MaxH < 1) Then Exit;
  Case Scale Of
    1 : Bs := 8;
    2 : Bs := 4;
    4 : Bs := 2;
    8 : Bs := 1;
  Else
    Exit;
  End;
  R := JpgParse(Src, Len, 1);
  If R <> JPG_OK Then
  Begin
    JpgDecode := R;
    Exit;
  End;
  { disposition du MCU }
  Mw := JpgHmax * Bs;
  Mh := JpgVmax * Bs;
  Mx := (JpgW + JpgHmax * 8 - 1) Div (JpgHmax * 8);
  My := (JpgH + JpgVmax * 8 - 1) Div (JpgVmax * 8);
  Ew := (JpgW + Scale - 1) Div Scale;
  Eh := (JpgH + Scale - 1) Div Scale;
  If Ew > MaxW Then Ew := MaxW;
  If Ew > Stride Div 3 Then Ew := Stride Div 3;
  If Eh > MaxH Then Eh := MaxH;
  Need := (Eh + Mh - 1) Div Mh;
  If Need > My Then Need := My;
  Need := Need * Mx;
  { facteurs de repetition de chaque composante ; en image reduite, une
    chrominance sous-echantillonnee dans les deux sens (4:2:0) passe par
    une IDCT deux fois plus grande au lieu d'etre repetee (comme l'IJG) }
  For C := 0 To 3 Do
  Begin
    JpgSx[C] := 0;
    JpgSy[C] := 0;
    JpgCz[C] := Bs;
  End;
  For C := 0 To JpgNc - 1 Do
  Begin
    If JpgCH[C] < JpgHmax Then JpgSx[C] := 1;
    If JpgCV[C] < JpgVmax Then JpgSy[C] := 1;
    If (Bs < 8) And (JpgSx[C] = 1) And (JpgSy[C] = 1) Then
    Begin
      JpgSx[C] := 0;
      JpgSy[C] := 0;
      JpgCz[C] := Bs * 2;
    End;
  End;
  B := 0;
  For S := 0 To JpgSNs - 1 Do
  Begin
    C := JpgSC[S];
    For By := 0 To JpgCV[C] - 1 Do
      For Bx := 0 To JpgCH[C] - 1 Do
        If B < 12 Then
        Begin
          JpgPlC[B] := C;
          JpgPlS[B] := JpgCz[C];
          If JpgCz[C] = 1 Then JpgPlZ[B] := 1 Else JpgPlZ[B] := 0;
          JpgPlO[B] := (C shl 8) + ((By * JpgCz[C]) shl 4) + Bx * JpgCz[C];
          JpgPlD[B] := JpgCTd[C];
          JpgPlA[B] := 4 + JpgCTa[C];
          JpgPlQ[B] := JpgCTq[C] shl 6;
          B := B + 1;
        End;
  End;
  JpgNb := B;
  { conversion des couleurs }
  If JpgNc = 1 Then JpgCvM := 0
  Else If (JpgSx[0] = 0) And (JpgSy[0] = 0) And (JpgSx[1] = JpgSx[2]) And (JpgSy[1] = JpgSy[2]) Then
  Begin
    JpgCvM := 2 - JpgSx[1];
    JpgShY := JpgSy[1];
  End
  Else JpgCvM := 3;
  JpgODst := Dst;
  JpgOStr := Stride;
  JpgOEh := Eh;
  JpgOFl := Flags;
  { donnees compressees }
  JpgBP := JpgEnt;
  JpgBE := Src + Len;
  JpgBB := 0;
  JpgBN := 0;
  JpgBF := 0;
  JpgBM := 0;
  JpgBErr := 0;
  For C := 0 To 3 Do JpgPred[C] := 0;
  Ri := JpgDri;
  RCnt := Ri;
  Intv := 0;
  N := 0;
  Mxx := 0;
  Myy := 0;
  Good := 0;
  Bad := 0;
  While N < Need Do
  Begin
    For B := 0 To JpgNb - 1 Do
      JpgDecBlk(B, JpgPlD[B], JpgPlA[B], JpgPlQ[B], JpgPlC[B], JpgPlZ[B]);
    If (JpgBErr = 0) And (JpgBN >= JpgBF) Then
    Begin
      X0 := Mxx * Mw;
      If X0 < Ew Then
      Begin
        For B := 0 To JpgNb - 1 Do
        Begin
          Case JpgPlS[B] Of
            8 : JpgIdct8(B, JpgPlO[B]);
            4 : JpgIdct4(B, JpgPlO[B]);
            2 : JpgIdct2(B, JpgPlO[B]);
          Else
            JpgSm[JpgPlO[B]] := JpgRl[((JpgCf[B shl 6] + JPG_R3) shr 3) And 1023];
          End;
          JpgClrBlk(B);
        End;
        Wd := Ew - X0;
        If Wd > Mw Then Wd := Mw;
        Y0 := Myy * Mh;
        Ht := Eh - Y0;
        If Ht > Mh Then Ht := Mh;
        JpgPutMcu(X0, Y0, Wd, Ht);
      End
      Else
        For B := 0 To JpgNb - 1 Do JpgClrBlk(B);
      Good := Good + 1;
    End
    Else
    Begin
      For B := 0 To JpgNb - 1 Do JpgClrBlk(B);
      Bad := 1;
      If Ri = 0 Then Break;
      { on abandonne la fin de l'intervalle courant }
      N := (Intv + 1) * Ri - 1;
      RCnt := 1;
    End;
    N := N + 1;
    Mxx := Mxx + 1;
    If Mxx >= Mx Then
    Begin
      Mxx := 0;
      Myy := Myy + 1;
      JpgYield;
    End;
    If Ri > 0 Then
    Begin
      RCnt := RCnt - 1;
      If (RCnt <= 0) And (N < Need) Then
      Begin
        J := JpgNextRst;
        If J < 0 Then
        Begin
          Bad := 1;
          Break;
        End;
        { RSTn suit l'intervalle n (modulo 8) : intervalles perdus ? }
        J := Intv + 1 + ((J - Intv) And 7);
        If J <> Intv + 1 Then Bad := 1;
        Intv := J;
        N := J * Ri;
        RCnt := Ri;
        Mxx := N Mod Mx;
        Myy := N Div Mx;
      End;
    End;
  End;
  If Bad = 0 Then JpgDecode := JPG_OK
  Else If Good > 0 Then JpgDecode := Good
  Else JpgDecode := JPG_ERR_DATA;
End;

{ ---- trames non compressees (video BT.601, Y de 16 a 235) ---- }

{ ==== JPEG : fin ==== }

{ ==================================================================== }
{ Images (BGR 24 bits, lignes de bas en haut, comme GpiDrawBits)        }
{ ==================================================================== }

Type
  TImg = Record
    P : PBytes;
    W, H, Stride, Cap : LongInt;
  End;

Const
  FontChars : String[46] = ' 0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ:-/.%()+*';
  Font57 : Array[0..321] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 14, 17, 19, 21, 25, 17, 14, 4, 12, 4, 4, 4, 4, 14,
    14, 17, 1, 2, 4, 8, 31, 31, 2, 4, 2, 1, 17, 14, 2, 6, 10, 18, 31, 2, 2,
    31, 16, 30, 1, 1, 17, 14, 6, 8, 16, 30, 17, 17, 14, 31, 1, 2, 4, 8, 8, 8,
    14, 17, 17, 14, 17, 17, 14, 14, 17, 17, 15, 1, 2, 12, 14, 17, 17, 31, 17, 17, 17,
    30, 17, 17, 30, 17, 17, 30, 14, 17, 16, 16, 16, 17, 14, 28, 18, 17, 17, 17, 18, 28,
    31, 16, 16, 30, 16, 16, 31, 31, 16, 16, 30, 16, 16, 16, 14, 17, 16, 23, 17, 17, 15,
    17, 17, 17, 31, 17, 17, 17, 14, 4, 4, 4, 4, 4, 14, 7, 2, 2, 2, 2, 18, 12,
    17, 18, 20, 24, 20, 18, 17, 16, 16, 16, 16, 16, 16, 31, 17, 27, 21, 21, 17, 17, 17,
    17, 17, 25, 21, 19, 17, 17, 14, 17, 17, 17, 17, 17, 14, 30, 17, 17, 30, 16, 16, 16,
    14, 17, 17, 17, 21, 18, 13, 30, 17, 17, 30, 20, 18, 17, 15, 16, 16, 14, 1, 1, 30,
    31, 4, 4, 4, 4, 4, 4, 17, 17, 17, 17, 17, 17, 14, 17, 17, 17, 17, 17, 10, 4,
    17, 17, 17, 21, 21, 21, 10, 17, 17, 10, 4, 10, 17, 17, 17, 17, 10, 4, 4, 4, 4,
    31, 1, 2, 4, 8, 16, 31, 0, 4, 4, 0, 4, 4, 0, 0, 0, 0, 14, 0, 0, 0,
    1, 1, 2, 4, 8, 16, 16, 0, 0, 0, 0, 0, 12, 12, 24, 25, 2, 4, 8, 19, 3,
    2, 4, 8, 8, 8, 4, 2, 8, 4, 2, 2, 2, 4, 8, 0, 4, 4, 31, 4, 4, 0,
    12, 18, 18, 12, 0, 0, 0);

Var
  SinTab : Array[0..63] Of LongInt;      { sinus * 256, 64 pas par tour }

Procedure ImgInit(Var I : TImg);
Begin
  I.P := Nil; I.W := 0; I.H := 0; I.Stride := 0; I.Cap := 0;
End;

Procedure ImgFree(Var I : TImg);
Begin
  If I.P <> Nil Then Dummy0 := DosFreeMem(LongInt(I.P));
  ImgInit(I);
End;

Function ImgAlloc(Var I : TImg; W, H : LongInt) : Boolean;
Var St, N : LongInt; Q : PBytes;
Begin
  ImgAlloc := False;
  If (W < 1) Or (H < 1) Or (W > 2048) Or (H > 2048) Then Exit;
  St := (W * 3 + 3) And (Not 3);
  N := St * H;
  If N > I.Cap Then
  Begin
    Q := Nil;
    If DosAllocMem(LongInt(@Q), N, $13) <> 0 Then Exit;
    If I.P <> Nil Then Dummy0 := DosFreeMem(LongInt(I.P));
    I.P := Q; I.Cap := N;
  End;
  I.W := W; I.H := H; I.Stride := St;
  ImgAlloc := True;
End;

{ adresse du point (X, Y), Y compte depuis le haut }
Function ImgAt(Var I : TImg; X, Y : LongInt) : LongInt;
Begin
  ImgAt := LongInt(I.P) + (I.H - 1 - Y) * I.Stride + X * 3;
End;

Procedure PixSet(Var I : TImg; X, Y, C : LongInt);
Var A : LongInt;
Begin
  If (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then Exit;
  A := ImgAt(I, X, Y);
  PByt(A)^ := C And 255; PByt(A + 1)^ := (C Shr 8) And 255; PByt(A + 2)^ := (C Shr 16) And 255;
End;

{ rectangle plein [X1, X2[ x [Y1, Y2[ ; C = $RRGGBB }
Procedure FillR(Var I : TImg; X1, Y1, X2, Y2, C : LongInt);
Var X, Y, A, R, G, B : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > I.W Then X2 := I.W;
  If Y2 > I.H Then Y2 := I.H;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
  For Y := Y1 To Y2 - 1 Do
  Begin
    A := ImgAt(I, X1, Y);
    For X := X1 To X2 - 1 Do
    Begin
      PByt(A)^ := B; PByt(A + 1)^ := G; PByt(A + 2)^ := R;
      A := A + 3;
    End;
  End;
End;

Function Mix(C1, C2, K, N : LongInt) : LongInt;
Var R, G, B : LongInt;
Begin
  If N <= 0 Then Begin Mix := C1; Exit; End;
  R := (((C1 Shr 16) And 255) * (N - K) + ((C2 Shr 16) And 255) * K) Div N;
  G := (((C1 Shr 8) And 255) * (N - K) + ((C2 Shr 8) And 255) * K) Div N;
  B := ((C1 And 255) * (N - K) + (C2 And 255) * K) Div N;
  Mix := (R Shl 16) Or (G Shl 8) Or B;
End;

{ degrade vertical de C1 (haut) a C2 (bas) }
Procedure FillGrad(Var I : TImg; X1, Y1, X2, Y2, C1, C2 : LongInt);
Var Y : LongInt;
Begin
  For Y := Y1 To Y2 - 1 Do FillR(I, X1, Y, X2, Y + 1, Mix(C1, C2, Y - Y1, MaxL(1, Y2 - Y1 - 1)));
End;

Function ISqrt(V : LongInt) : LongInt;
Var R : LongInt;
Begin
  If V <= 0 Then Begin ISqrt := 0; Exit; End;
  R := 1;
  While R * R <= V Do Inc(R);
  ISqrt := R - 1;
End;

{ ellipse pleine de centre (Cx, Cy), demi-axes Rx, Ry }
Procedure Ellipse(Var I : TImg; Cx, Cy, Rx, Ry, C : LongInt);
Var Dy, Dx : LongInt;
Begin
  If (Rx <= 0) Or (Ry <= 0) Then Exit;
  For Dy := -Ry To Ry Do
  Begin
    Dx := Rx * ISqrt(Ry * Ry - Dy * Dy) Div Ry;
    FillR(I, Cx - Dx, Cy + Dy, Cx + Dx + 1, Cy + Dy + 1, C);
  End;
End;

{ trapeze plein : en haut [Xa1, Xa2[ a la ligne Y1, en bas [Xb1, Xb2[ a Y2 }
Procedure Trap(Var I : TImg; Y1, Xa1, Xa2, Y2, Xb1, Xb2, C : LongInt);
Var Y, N : LongInt;
Begin
  N := MaxL(1, Y2 - Y1);
  For Y := Y1 To Y2 Do
    FillR(I, Xa1 + (Xb1 - Xa1) * (Y - Y1) Div N, Y, Xa2 + (Xb2 - Xa2) * (Y - Y1) Div N, Y + 1, C);
End;

Procedure LineI(Var I : TImg; X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  Repeat
    PixSet(I, X1, Y1, C);
    If (X1 = X2) And (Y1 = Y2) Then Break;
    E2 := 2 * E;
    If E2 >= Dy Then Begin E := E + Dy; X1 := X1 + Sx; End;
    If E2 <= Dx Then Begin E := E + Dx; Y1 := Y1 + Sy; End;
  Until False;
End;

{ texte 5 x 7 (majuscules, chiffres, ponctuation) agrandi Sc fois }
Procedure Text57(Var I : TImg; X, Y : LongInt; S : String; C, Sc : LongInt);
Var K, R, Bt, Ix : LongInt; Ch : Char;
Begin
  For K := 1 To Length(S) Do
  Begin
    Ch := UpCase(S[K]);
    Case Ord(Ch) Of
      130, 136, 137, 138, 144, 210, 211, 212 : Ch := 'E';
      131, 132, 133, 134, 160, 142, 143, 181, 182, 183 : Ch := 'A';
      135, 128 : Ch := 'C';
      139, 140, 141, 161 : Ch := 'I';
      147, 148, 149, 162, 153 : Ch := 'O';
      129, 150, 151, 163, 154 : Ch := 'U';
      248 : Ch := '*';
    End;
    Ix := Pos(Ch, FontChars);
    If Ix <= 0 Then Ix := 1;
    For R := 0 To 6 Do
      For Bt := 0 To 4 Do
        If (Font57[(Ix - 1) * 7 + R] And (16 Shr Bt)) <> 0 Then
          FillR(I, X + Bt * Sc, Y + R * Sc, X + (Bt + 1) * Sc, Y + (R + 1) * Sc, C);
    X := X + 6 * Sc;
  End;
End;

{ texte blanc avec ombre noire (incrustation d'une camera) }
Procedure TextOsd(Var I : TImg; X, Y : LongInt; Const S : String; Sc : LongInt);
Begin
  Text57(I, X + 1, Y + 1, S, 0, Sc);
  Text57(I, X, Y, S, $FFFFFF, Sc);
End;

{ copie Src dans Dst ramenee a Dw x Dh (point le plus proche) }
Procedure ImgScale(Var Src, Dst : TImg; Dw, Dh : LongInt);
Var X, Y, Sx, Sy, A, B : LongInt;
Begin
  If (Src.P = Nil) Or (Src.W < 1) Or (Src.H < 1) Then Exit;
  If Not ImgAlloc(Dst, Dw, Dh) Then Exit;
  For Y := 0 To Dh - 1 Do
  Begin
    Sy := Y * Src.H Div Dh;
    A := ImgAt(Dst, 0, Y);
    For X := 0 To Dw - 1 Do
    Begin
      Sx := X * Src.W Div Dw;
      B := ImgAt(Src, Sx, Sy);
      PByt(A)^ := PByt(B)^; PByt(A + 1)^ := PByt(B + 1)^; PByt(A + 2)^ := PByt(B + 2)^;
      A := A + 3;
    End;
  End;
End;

{ ramene l'image a au plus MaxW x MaxH en gardant ses proportions }
Procedure ImgFitInto(Var Src, Dst : TImg; MaxW, MaxH : LongInt);
Var W, H : LongInt;
Begin
  W := Src.W; H := Src.H;
  If W > MaxW Then Begin H := H * MaxW Div W; W := MaxW; End;
  If H > MaxH Then Begin W := W * MaxH Div H; H := MaxH; End;
  If W < 1 Then W := 1;
  If H < 1 Then H := 1;
  ImgScale(Src, Dst, W, H);
End;

Procedure ImgCopy(Var Src, Dst : TImg);
Begin
  If (Src.P = Nil) Or Not ImgAlloc(Dst, Src.W, Src.H) Then Exit;
  Move(Src.P^[0], Dst.P^[0], Src.Stride * Src.H);
End;

{ niveaux de gris teintes (vision de nuit infrarouge) }
Procedure ImgNight(Var I : TImg);
Var X, Y, A, V : LongInt;
Begin
  For Y := 0 To I.H - 1 Do
  Begin
    A := ImgAt(I, 0, Y);
    For X := 0 To I.W - 1 Do
    Begin
      V := (PByt(A)^ * 29 + PByt(A + 1)^ * 150 + PByt(A + 2)^ * 77) Shr 8;
      V := 20 + V * 3 Div 4 + ((X * 7 + Y * 13 + X * Y) And 7);
      If V > 255 Then V := 255;
      PByt(A)^ := V; PByt(A + 1)^ := V; PByt(A + 2)^ := V;
      A := A + 3;
    End;
  End;
End;

{ ==================================================================== }
{ Scenes du mode demonstration (dessins originaux)                      }
{ ==================================================================== }

Const
  SC_ENTREE = 0; SC_COUR = 1; SC_SALON = 2; SC_GARAGE = 3; SC_QUAI = 4;
  SC_ALLEE = 5; SC_BUREAU = 6;
  DemoW = 320; DemoH = 180;

Function SinI(A : LongInt) : LongInt;
Begin
  SinI := SinTab[A And 63];
End;

{ personnage vu de face ou de cote ; Ph : pas (marche), H : taille }
Procedure Person(Var I : TImg; X, Y, H, Ph, Shirt : LongInt);
Var Hd, Bw, Lg, Sw : LongInt;
Begin
  Hd := H Div 7;
  Bw := H Div 4;
  Lg := H * 2 Div 5;
  Sw := SinI(Ph) * (Bw Div 2) Div 256;
  { jambes }
  FillR(I, X - Bw Div 2 + Sw Div 2, Y - Lg, X - Bw Div 2 + Sw Div 2 + Bw Div 3 + 1, Y, $303050);
  FillR(I, X + Bw Div 6 - Sw Div 2, Y - Lg, X + Bw Div 6 - Sw Div 2 + Bw Div 3 + 1, Y, $28284A);
  FillR(I, X - Bw Div 2 + Sw Div 2 - 1, Y - 2, X - Bw Div 2 + Sw Div 2 + Bw Div 3 + 2, Y, $202020);
  FillR(I, X + Bw Div 6 - Sw Div 2 - 1, Y - 2, X + Bw Div 6 - Sw Div 2 + Bw Div 3 + 2, Y, $202020);
  { corps et bras }
  FillR(I, X - Bw Div 2, Y - Lg - H * 2 Div 5, X + Bw Div 2 + 1, Y - Lg + 1, Shirt);
  FillR(I, X - Bw Div 2 - 3 - Sw Div 3, Y - Lg - H * 2 Div 5 + 2, X - Bw Div 2, Y - Lg - 2, Mix(Shirt, 0, 1, 4));
  FillR(I, X + Bw Div 2 + 1, Y - Lg - H * 2 Div 5 + 2, X + Bw Div 2 + 4 + Sw Div 3, Y - Lg - 2, Mix(Shirt, 0, 1, 4));
  { tete et cheveux }
  Ellipse(I, X, Y - Lg - H * 2 Div 5 - Hd, Hd - 1, Hd, $E8B890);
  FillR(I, X - Hd + 1, Y - Lg - H * 2 Div 5 - Hd * 2, X + Hd, Y - Lg - H * 2 Div 5 - Hd - Hd Div 2, $503018);
End;

{ chien ou chat (de profil) }
Procedure Animal(Var I : TImg; X, Y, Sz, Ph, C : LongInt; Dir : LongInt);
Var Lg : LongInt;
Begin
  Lg := Sz Div 2;
  Ellipse(I, X, Y - Lg - Sz Div 3, Sz, Sz Div 3, C);
  Ellipse(I, X + Dir * Sz, Y - Lg - Sz Div 2, Sz Div 3, Sz Div 3, C);
  FillR(I, X + Dir * Sz - 1, Y - Lg - Sz + 2, X + Dir * Sz + 2, Y - Lg - Sz Div 2, Mix(C, 0, 1, 3));
  FillR(I, X - Sz + 2 + SinI(Ph) Div 64, Y - Lg, X - Sz + 4 + SinI(Ph) Div 64, Y, C);
  FillR(I, X + Sz - 4 - SinI(Ph) Div 64, Y - Lg, X + Sz - 2 - SinI(Ph) Div 64, Y, C);
  LineI(I, X - Dir * Sz, Y - Lg - Sz Div 3, X - Dir * (Sz + Sz Div 2), Y - Lg - Sz + SinI(Ph * 2) Div 128, C);
End;

Procedure Osd(Var I : TImg; Const Name : String; T : LongInt; Night : Boolean);
Begin
  TextOsd(I, 6, 5, SecText(T), 1);
  TextOsd(I, 6, I.H - 12, UpS(Name), 1);
  If Night Then TextOsd(I, I.W - 30, 5, 'IR', 1);
End;

{ dessine la scene Sc a l'instant T (secondes) plus Ms (millisecondes,
  pour le mouvement) ; Act : mouvement (personne, animal...) present }
Procedure DrawScene(Var I : TImg; Sc, T, Ms : LongInt; Act : Boolean; Const Name : String);
Var Ph, X, Y, K, Sw, C, Hr, Day : LongInt;
Begin
  If Not ImgAlloc(I, DemoW, DemoH) Then Exit;
  Ph := (Ms Div 60) And 63;
  Hr := (T Mod 86400) Div 3600;
  Day := Ord((Hr >= 7) And (Hr < 19));
  Case Sc Of
    SC_ENTREE :
      Begin
        FillGrad(I, 0, 0, 320, 40, $7FB2E0, $C8DFF0);
        FillR(I, 0, 40, 320, 150, $D8C8A0);
        For K := 0 To 10 Do FillR(I, 0, 44 + K * 10, 320, 45 + K * 10, $C0B088);
        FillR(I, 0, 30, 320, 42, $704030);
        { porte, poignee, fenetre, lampe }
        FillR(I, 130, 62, 190, 150, $7A4420);
        FillR(I, 136, 68, 184, 100, $8C5430);
        FillR(I, 136, 106, 184, 144, $8C5430);
        Ellipse(I, 178, 110, 3, 3, $E0C040);
        FillR(I, 214, 66, 290, 116, $FFFFFF);
        FillR(I, 218, 70, 286, 112, $90B8D8);
        FillR(I, 250, 70, 254, 112, $FFFFFF);
        FillR(I, 218, 89, 286, 93, $FFFFFF);
        FillR(I, 112, 70, 120, 84, $303030);
        If Day = 1 Then Ellipse(I, 116, 82, 4, 4, $F0E8A0) Else Ellipse(I, 116, 82, 5, 5, $FFFF80);
        { marches, pot de fleurs, boite aux lettres }
        FillR(I, 110, 150, 210, 160, $A0A0A0);
        FillR(I, 100, 160, 220, 170, $909090);
        FillR(I, 0, 170, 320, 180, $607050);
        FillR(I, 30, 128, 58, 150, $B05030);
        Ellipse(I, 44, 118, 18, 14, $3C8030);
        FillR(I, 60, 96, 82, 112, $404048);
        FillR(I, 69, 112, 73, 150, $404048);
        If Act Then
        Begin
          K := (Ms Div 100) Mod 200;
          If K < 100 Then X := -20 + K * 17 Div 10 Else X := 150 - (K - 100) * 17 Div 10;
          If (K >= 85) And (K < 115) Then X := 150 - Abs(K - 100) Div 4;
          Person(I, X, 168, 96, Ph * 3, $C03030);
        End;
      End;
    SC_COUR :
      Begin
        FillGrad(I, 0, 0, 320, 70, $6CA8E8, $D0E4F4);
        For K := 0 To 6 Do Ellipse(I, K * 52 + 20, 72, 34, 22, Mix($2E6A30, $3C7C3C, K And 1, 1));
        FillGrad(I, 0, 80, 320, 180, $6CB048, $3E8028);
        For K := 0 To 31 Do
        Begin
          FillR(I, K * 10, 66, K * 10 + 8, 102, $B08858);
          FillR(I, K * 10, 66, K * 10 + 8, 68, $C09868);
        End;
        FillR(I, 0, 76, 320, 79, $8C6838);
        FillR(I, 0, 94, 320, 97, $8C6838);
        { arbre et balancoire }
        FillR(I, 236, 40, 250, 150, $6A4424);
        Ellipse(I, 243, 34, 44, 30, $2C7228);
        Ellipse(I, 220, 48, 24, 18, $34802E);
        FillR(I, 196, 72, 236, 76, $6A4424);
        Sw := SinI(Ms Div 90) Div 20;
        LineI(I, 204, 76, 204 + Sw, 124, $404040);
        LineI(I, 222, 76, 222 + Sw, 124, $404040);
        FillR(I, 200 + Sw, 124, 227 + Sw, 128, $C04030);
        If Act Then
        Begin
          K := (Ms Div 40) Mod 400;
          If K < 200 Then Begin X := -20 + K * 18 Div 10; C := 1; End
          Else Begin X := 340 - (K - 200) * 18 Div 10; C := -1; End;
          Animal(I, X, 160, 14, Ph * 4, $8A5A2A, C);
        End;
      End;
    SC_SALON :
      Begin
        FillR(I, 0, 0, 320, 120, $E8DCC0);
        FillR(I, 0, 116, 320, 120, $B09070);
        FillGrad(I, 0, 120, 320, 180, $A87850, $805838);
        For K := 0 To 7 Do FillR(I, K * 42, 120, K * 42 + 1, 180, $704828);
        { fenetre }
        FillR(I, 20, 20, 110, 90, $F0F0F0);
        If Day = 1 Then FillGrad(I, 24, 24, 106, 86, $80B8F0, $D0E8F8) Else FillGrad(I, 24, 24, 106, 86, $101838, $283058);
        FillR(I, 63, 24, 67, 86, $F0F0F0);
        FillR(I, 14, 16, 30, 96, $B03030);
        FillR(I, 100, 16, 116, 96, $B03030);
        { canape, coussins, lampe, tapis, televiseur }
        FillR(I, 120, 92, 250, 142, $3050A0);
        FillR(I, 112, 106, 128, 146, $28448C);
        FillR(I, 242, 106, 258, 146, $28448C);
        FillR(I, 136, 100, 160, 120, $E0C050);
        FillR(I, 212, 100, 236, 120, $E0C050);
        Ellipse(I, 185, 160, 70, 12, $C06040);
        FillR(I, 282, 50, 286, 146, $404040);
        Trap(I, 30, 274, 294, 50, 266, 302, $F0E0A0);
        FillR(I, 262, 70, 314, 102, $181818);
        C := Mix($3040C0, $40C060, (Ms Div 300) Mod 8, 8);
        FillR(I, 265, 73, 311, 99, C);
        If Act Then
        Begin
          K := (Ms Div 60) Mod 360;
          X := -30 + K;
          Animal(I, X, 176, 10, Ph * 3, $303030, 1);
        End;
      End;
    SC_QUAI :
      Begin
        FillGrad(I, 0, 0, 320, 70, $0A1020, $1A2440);
        For K := 0 To 40 Do PixSet(I, (K * 97) Mod 320, (K * 53) Mod 60, $C0C0C0);
        FillGrad(I, 0, 70, 320, 180, $102030, $203850);
        For K := 0 To 14 Do
        Begin
          X := (K * 71 + Ms Div 50) Mod 340 - 10;
          FillR(I, X, 80 + K * 7, X + 24, 81 + K * 7, $5070A0);
        End;
        Trap(I, 100, 120, 200, 180, 60, 260, $705030);
        For K := 0 To 8 Do FillR(I, 60, 104 + K * 9, 260, 105 + K * 9, $503820);
        FillR(I, 104, 60, 110, 112, $403020);
        Ellipse(I, 107, 58, 6, 6, $FFF0A0);
        Y := SinI(Ms Div 70) Div 64;
        Trap(I, 120 + Y, 220, 300, 138 + Y, 230, 290, $D0D0D0);
        FillR(I, 248, 104 + Y, 262, 120 + Y, $B0B0B0);
        If Act Then Person(I, 160 + SinI(Ms Div 200) Div 16, 172, 70, Ph * 2, $6080A0);
      End;
    SC_ALLEE :
      Begin
        FillGrad(I, 0, 0, 320, 50, $78B0E8, $D8E8F8);
        FillR(I, 0, 50, 320, 180, $58A040);
        FillR(I, 170, 26, 320, 96, $C8B8A0);
        Trap(I, 14, 160, 330, 30, 170, 320, $803020);
        FillR(I, 190, 46, 300, 96, $E8E8E8);
        For K := 0 To 4 Do FillR(I, 190, 50 + K * 10, 300, 51 + K * 10, $C0C0C0);
        Trap(I, 96, 186, 304, 180, 20, 320, $606068);
        For K := 0 To 5 Do FillR(I, 0, 150 + K * 6, 40 - K * 3, 152 + K * 6, $F0F0F0);
        If Act Then
        Begin
          K := (Ms Div 50) Mod 300;
          If K < 120 Then X := -90 + K * 2 Else If K < 180 Then X := 150 Else X := 150 - (K - 180) * 2;
          FillR(I, X, 128, X + 92, 156, $2050B0);
          FillR(I, X + 16, 112, X + 72, 130, $2050B0);
          FillR(I, X + 22, 116, X + 44, 128, $A0C8E8);
          FillR(I, X + 48, 116, X + 68, 128, $A0C8E8);
          Ellipse(I, X + 20, 158, 9, 9, $181818);
          Ellipse(I, X + 72, 158, 9, 9, $181818);
          FillR(I, X + 86, 134, X + 92, 140, $FFF080);
        End;
      End;
    SC_BUREAU :
      Begin
        FillR(I, 0, 0, 320, 130, $D0D8C8);
        FillR(I, 0, 130, 320, 180, $706860);
        { bibliotheque }
        FillR(I, 10, 20, 90, 130, $6A4A2A);
        For K := 0 To 3 Do
        Begin
          FillR(I, 14, 24 + K * 26, 86, 46 + K * 26, $3A2814);
          For X := 0 To 8 Do FillR(I, 16 + X * 8, 28 + K * 26 + (X And 1) * 3, 22 + X * 8, 46 + K * 26,
            Mix($B03020, $2040A0, (X * 3 + K) Mod 5, 4));
        End;
        { horloge : aiguilles selon l'heure }
        Ellipse(I, 160, 34, 18, 18, $FFFFFF);
        Ellipse(I, 160, 34, 16, 16, $F8F8F0);
        K := (T Mod 3600) * 64 Div 3600;
        LineI(I, 160, 34, 160 + SinI(K) * 14 Div 256, 34 - SinI(K + 16) * 14 Div 256, $000000);
        K := (T Mod 43200) * 64 Div 43200;
        LineI(I, 160, 34, 160 + SinI(K) * 9 Div 256, 34 - SinI(K + 16) * 9 Div 256, $000000);
        { bureau, ecran, chaise }
        FillR(I, 110, 110, 310, 120, $8A6038);
        FillR(I, 120, 120, 128, 170, $6A4828);
        FillR(I, 292, 120, 300, 170, $6A4828);
        FillR(I, 180, 60, 260, 108, $202020);
        FillR(I, 184, 64, 256, 104, Mix($2060C0, $40A0E0, (Ms Div 500) Mod 4, 4));
        FillR(I, 214, 104, 226, 110, $303030);
        FillR(I, 190, 106, 250, 110, $404040);
        If Act Then Person(I, 220 + SinI(Ms Div 150) Div 32, 176, 64, 0, $40A060)
        Else
        Begin
          FillR(I, 196, 122, 244, 160, $202830);
          FillR(I, 216, 160, 224, 176, $202020);
        End;
      End;
  Else
    Begin
      FillR(I, 0, 0, 320, 180, $404040);
      TextOsd(I, 110, 82, 'HORS LIGNE', 2);
      Exit;
    End;
  End;
  If (Sc = SC_QUAI) Or ((Day = 0) And (Sc <> SC_SALON) And (Sc <> SC_BUREAU)) Then
  Begin
    ImgNight(I);
    Osd(I, Name, T, True);
  End
  Else Osd(I, Name, T, False);
End;

{ ==================================================================== }
{ Fichiers (DosOpen : utilisables par les deux fils)                    }
{ ==================================================================== }

Function FOpenW(Const P : String) : LongInt;
Var H, Act : LongInt; Nm : Array[0..299] Of Byte;
Begin
  H := 0; Act := 0;
  PutZ(LongInt(@Nm), P);
  If DosOpen(LongInt(@Nm), LongInt(@H), LongInt(@Act), 0, 0, $12, $41, 0) <> 0 Then H := 0;
  FOpenW := H;
End;

Function FOpenR(Const P : String) : LongInt;
Var H, Act : LongInt; Nm : Array[0..299] Of Byte;
Begin
  H := 0; Act := 0;
  PutZ(LongInt(@Nm), P);
  If DosOpen(LongInt(@Nm), LongInt(@H), LongInt(@Act), 0, 0, 1, $40, 0) <> 0 Then H := 0;
  FOpenR := H;
End;

Function FWrite(H : LongInt; P : PBytes; N : LongInt) : Boolean;
Var A : LongInt;
Begin
  A := 0;
  If N <= 0 Then Begin FWrite := True; Exit; End;
  FWrite := (DosWrite(H, LongInt(P), N, LongInt(@A)) = 0) And (A = N);
End;

Procedure FLine(H : LongInt; Const S : String);
Var T : String;
Begin
  T := S + #13#10;
  Dummy0 := Ord(FWrite(H, @T[1], Length(T)));
End;

Function FExists(Const P : String) : Boolean;
Var B : Array[0..63] Of Byte; Nm : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@Nm), P);
  FExists := DosQueryPathInfo(LongInt(@Nm), 1, LongInt(@B), 24) = 0;
End;

Function FSize(Const P : String) : LongInt;
Var B : Array[0..63] Of Byte; Nm : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@Nm), P);
  FillChar(B, SizeOf(B), 0);
  If DosQueryPathInfo(LongInt(@Nm), 1, LongInt(@B), 24) <> 0 Then FSize := -1
  Else FSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Procedure MkDir2(Const D : String);
Var Nm : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@Nm), D);
  Dummy0 := DosCreateDir(LongInt(@Nm), 0);
End;

Function FDelete(Const P : String) : Boolean;
Var Nm : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@Nm), P);
  FDelete := DosDelete(LongInt(@Nm)) = 0;
End;

{ lit tout le fichier dans B (au plus Max octets) }
Function FReadAll(Const P : String; Var B : TBuf; Max : LongInt) : Boolean;
Var H, A, N : LongInt; Tmp : Array[0..4095] Of Byte;
Begin
  FReadAll := False;
  B.N := 0;
  H := FOpenR(P);
  If H = 0 Then Exit;
  Repeat
    A := 0;
    If DosRead(H, LongInt(@Tmp), SizeOf(Tmp), LongInt(@A)) <> 0 Then A := 0;
    If A > 0 Then
    Begin
      N := MinL(A, Max - B.N);
      If N > 0 Then BufAdd(B, @Tmp, N);
    End;
  Until (A <= 0) Or (B.N >= Max);
  Dummy0 := DosClose(H);
  FReadAll := True;
End;

Function FWriteAll(Const P : String; Src : PBytes; N : LongInt) : Boolean;
Var H : LongInt;
Begin
  FWriteAll := False;
  H := FOpenW(P);
  If H = 0 Then Exit;
  FWriteAll := FWrite(H, Src, N);
  Dummy0 := DosClose(H);
End;

{ ==================================================================== }
{ Modele : comptes, systemes, cameras, sites, images, clips             }
{ ==================================================================== }

Const
  MaxAcct = 32; MaxNet = 128; MaxBCam = 256; MaxIpCam = 256; MaxFold = 64;
  MaxClip = 300; MaxSlot = MaxBCam + MaxIpCam;
  { marques des cameras IP }
  BR_REOLINK = 0; BR_TAPO = 1; BR_AMCREST = 2; BR_AXIS = 3; BR_GENERIC = 4;
  NBrand = 5;
  BrandName : Array[0..4] Of String[20] = ('Reolink', 'TP-Link Tapo', 'Amcrest / Dahua', 'Axis', 'G'#130'n'#130'rique');
  BrandKey : Array[0..4] Of String[8] = ('REOLINK', 'TAPO', 'AMCREST', 'AXIS', 'GENERIC');
  { etats d'un compte Blink }
  AS_OFF = 0; AS_BUSY = 1; AS_OK = 2; AS_2FA = 3; AS_ERR = 4;
  { vue en direct d'une camera IP }
  LV_AUTO = 0; LV_SNAP = 1; LV_MJPEG = 2; LV_NONE = 3;
  { genres de cameras Blink (forme des adresses) }
  BK_DEFAULT = 0; BK_MINI = 1; BK_DOORBELL = 2;

Type
  TAcct = Record
    Used, Demo : Boolean;
    Name : String[60];
    Email : String[80];
    Server : String[120];              { '' : serveurs d'Amazon }
    HwId : String[40];
    Region : String[24];
    AcctId : String[24];
    Expire : LongInt;
    TokA, TokR : TTok;
    State : LongInt;
    Err : String[120];
    Open : Boolean;
    LastHome : LongInt;
  End;
  TNet = Record
    Used : Boolean;
    Acct : LongInt;
    Id : String[24];
    Name : String[60];
    Armed, Open : Boolean;
  End;
  TBCam = Record
    Used : Boolean;
    Acct, Net : LongInt;
    Id, NetId : String[24];
    Name : String[60];
    Kind : LongInt;
    PType : String[24];
    Online, Motion : Boolean;
    Thumb, ThumbGot : String[220];
    Battery : String[16];
    Temp, Wifi : LongInt;
    Serial, Fw : String[32];
    Scene : LongInt;
  End;
  TFold = Record
    Used, Demo, Open : Boolean;
    Name : String[60];
  End;
  TIpCam = Record
    Used, Demo : Boolean;
    Brand, Fold : LongInt;
    Name : String[60];
    Host : String[80];
    Port, Chan, Proto, Stream, Live, Interval, OnvifPort, RtspPort : LongInt;
    User : String[40];
    Pass : String[64];
    SnapUrl, MjpegUrl, RtspUrl : String[180];
    Scene, State : LongInt;            { State : 0 inconnu, 1 repond, 2 erreur }
    Err : String[120];
  End;
  TClip = Record
    Id : String[40];
    At, Dur, Size : LongInt;
    Src : String[30];
    Url, Thumb : String[220];
    Watched : Boolean;
    Local : String[120];
    Cam : String[24];                  { camera (identifiant Blink ou numero) }
    CamName : String[40];
  End;

Var
  Acc : Array[0..MaxAcct - 1] Of TAcct;
  Nets : Array[0..MaxNet - 1] Of TNet;
  BCams : Array[0..MaxBCam - 1] Of TBCam;
  Folds : Array[0..MaxFold - 1] Of TFold;
  IpCams : Array[0..MaxIpCam - 1] Of TIpCam;
  Slots : Array[0..MaxSlot - 1] Of TImg;
  SlotAt : Array[0..MaxSlot - 1] Of LongInt;      { instant de l'image }
  SlotLive : Array[0..MaxSlot - 1] Of Boolean;
  Clips : Array[0..MaxClip - 1] Of TClip;
  ClipN, ClipSel, ClipTop : LongInt;
  ClipOwnerKind, ClipOwner : LongInt;             { camera dont la liste est affichee }
  { chemins }
  AppDir, DataDir, ClipDir, IniPath, KeyPath : String;
  SecKey : TB32;
  SecKeyOk : Boolean;
  { options }
  OptAutoMin : LongInt;                { actualisation des comptes Blink (min, 0 = jamais) }
  OptSnapMs : LongInt;                 { intervalle des instantanes (vue en direct) }
  OptTileSz : LongInt;                 { 0 petites, 1 moyennes, 2 grandes vignettes }
  OptToolbar, OptStatus : Boolean;
  OptVidPlay : String;
  OptDemo : Boolean;                   { mode demonstration (compte fictif) }
  EnvBlink : String;                   { SET WATCHIUM_BLINK }
  ConfigDirty : Boolean;

Function BrandOf(Const S : String) : LongInt;
Var K : LongInt;
Begin
  BrandOf := BR_GENERIC;
  For K := 0 To NBrand - 1 Do
    If UpS(S) = BrandKey[K] Then BrandOf := K;
End;

Function NewAcct : LongInt;
Var K : LongInt;
Begin
  NewAcct := -1;
  For K := 0 To MaxAcct - 1 Do
    If Not Acc[K].Used Then
    Begin
      FillChar(Acc[K], SizeOf(TAcct), 0);
      Acc[K].Used := True; Acc[K].Open := True;
      NewAcct := K;
      Exit;
    End;
End;

Function NewFold(Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  NewFold := -1;
  For K := 0 To MaxFold - 1 Do
    If Folds[K].Used And (UpS(Folds[K].Name) = UpS(Nm)) Then Begin NewFold := K; Exit; End;
  For K := 0 To MaxFold - 1 Do
    If Not Folds[K].Used Then
    Begin
      FillChar(Folds[K], SizeOf(TFold), 0);
      Folds[K].Used := True; Folds[K].Open := True; Folds[K].Name := Nm;
      NewFold := K;
      Exit;
    End;
End;

Function NewIpCam : LongInt;
Var K : LongInt;
Begin
  NewIpCam := -1;
  For K := 0 To MaxIpCam - 1 Do
    If Not IpCams[K].Used Then
    Begin
      FillChar(IpCams[K], SizeOf(TIpCam), 0);
      IpCams[K].Used := True; IpCams[K].Port := 80; IpCams[K].Chan := 1;
      IpCams[K].Interval := 1000; IpCams[K].OnvifPort := 0; IpCams[K].RtspPort := 554;
      IpCams[K].Stream := 1;
      NewIpCam := K;
      Exit;
    End;
End;

Function NetFind(A : LongInt; Const Id : String) : LongInt;
Var K : LongInt;
Begin
  NetFind := -1;
  For K := 0 To MaxNet - 1 Do
    If Nets[K].Used And (Nets[K].Acct = A) And (Nets[K].Id = Id) Then Begin NetFind := K; Exit; End;
End;

Function NetAdd(A : LongInt; Const Id : String) : LongInt;
Var K : LongInt;
Begin
  K := NetFind(A, Id);
  If K < 0 Then
  Begin
    For K := 0 To MaxNet - 1 Do
      If Not Nets[K].Used Then
      Begin
        FillChar(Nets[K], SizeOf(TNet), 0);
        Nets[K].Used := True; Nets[K].Acct := A; Nets[K].Id := Id; Nets[K].Open := True;
        NetAdd := K;
        Exit;
      End;
    K := -1;
  End;
  NetAdd := K;
End;

Function BCamFind(A : LongInt; Const Id : String) : LongInt;
Var K : LongInt;
Begin
  BCamFind := -1;
  For K := 0 To MaxBCam - 1 Do
    If BCams[K].Used And (BCams[K].Acct = A) And (BCams[K].Id = Id) Then Begin BCamFind := K; Exit; End;
End;

Function BCamAdd(A : LongInt; Const Id : String) : LongInt;
Var K : LongInt;
Begin
  K := BCamFind(A, Id);
  If K < 0 Then
  Begin
    For K := 0 To MaxBCam - 1 Do
      If Not BCams[K].Used Then
      Begin
        FillChar(BCams[K], SizeOf(TBCam), 0);
        BCams[K].Used := True; BCams[K].Acct := A; BCams[K].Id := Id; BCams[K].Online := True;
        BCamAdd := K;
        Exit;
      End;
    K := -1;
  End;
  BCamAdd := K;
End;

{ oublie les systemes et cameras d'un compte }
Procedure AcctClear(A : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxNet - 1 Do
    If Nets[K].Used And (Nets[K].Acct = A) Then Nets[K].Used := False;
  For K := 0 To MaxBCam - 1 Do
    If BCams[K].Used And (BCams[K].Acct = A) Then
    Begin
      BCams[K].Used := False;
      ImgFree(Slots[K]);
      SlotAt[K] := 0;
    End;
End;

{ ==================================================================== }
{ Secrets : flot SHA-256 avec une cle locale (WATCHIUM.CLE)              }
{ ==================================================================== }

{ forme ecrite : '~' + nonce (8 octets) + controle (4) + chiffre, en hexa }
Procedure SecStream(Var Nonce : TB16; P : PBytes; N : LongInt);
Var C : TSha2; O : TB32; K, I, Blk : LongInt; Ctr : Array[0..3] Of Byte;
Begin
  K := 0; Blk := 0;
  While K < N Do
  Begin
    Sha2Init(C);
    Sha2Upd(C, @SecKey, 32);
    Sha2Upd(C, @Nonce, 8);
    S32B(@Ctr, 0, Blk);
    Sha2Upd(C, @Ctr, 4);
    Sha2Final(C, O);
    For I := 0 To 31 Do
      If K + I < N Then P^[K + I] := P^[K + I] Xor O[I];
    K := K + 32; Inc(Blk);
  End;
End;

Procedure SecCheck(P : PBytes; N : LongInt; Var Ck : TB32);
Var C : TSha2;
Begin
  Sha2Init(C);
  Sha2Upd(C, @SecKey, 32);
  Sha2Upd(C, P, N);
  Sha2Final(C, Ck);
End;

{ chiffre P^[0..N-1] et ecrit la forme hexadecimale dans B }
Procedure SecSeal(P : PBytes; N : LongInt; Var B : TBuf);
Var Nonce : TB16; Ck : TB32; Tmp : Array[0..2047] Of Byte; I : LongInt;
Begin
  If N > SizeOf(Tmp) Then N := SizeOf(Tmp);
  If N <= 0 Then Exit;
  RndFill(@Nonce, 8);
  SecCheck(P, N, Ck);
  Move(P^[0], Tmp[0], N);
  SecStream(Nonce, @Tmp, N);
  BufStr(B, '~');
  For I := 0 To 7 Do BufStr(B, HexB(Nonce[I]));
  For I := 0 To 3 Do BufStr(B, HexB(Ck[I]));
  For I := 0 To N - 1 Do BufStr(B, HexB(Tmp[I]));
  FillChar(Tmp, SizeOf(Tmp), 0);
End;

{ dechiffre la forme hexadecimale Src^[0..L-1] vers T ; faux si la cle ne
  correspond pas (fichier copie sans sa cle) }
Function SecOpen(Src : PBytes; L : LongInt; Var T : TTok) : Boolean;
Var Nonce : TB16; Ck, Ck2 : TB32; I, N, A, B2 : LongInt;
Begin
  SecOpen := False;
  TokClear(T);
  If (L < 25) Or (Src^[0] <> Ord('~')) Then Exit;
  N := (L - 25) Div 2;
  If N > SizeOf(T.B) Then Exit;
  For I := 0 To 11 Do
  Begin
    A := HexVal(Chr(Src^[1 + I * 2])); B2 := HexVal(Chr(Src^[2 + I * 2]));
    If (A < 0) Or (B2 < 0) Then Exit;
    If I < 8 Then Nonce[I] := A * 16 + B2 Else Ck[I - 8] := A * 16 + B2;
  End;
  For I := 0 To N - 1 Do
  Begin
    A := HexVal(Chr(Src^[25 + I * 2])); B2 := HexVal(Chr(Src^[26 + I * 2]));
    If (A < 0) Or (B2 < 0) Then Exit;
    T.B[I] := A * 16 + B2;
  End;
  SecStream(Nonce, @T.B, N);
  SecCheck(@T.B, N, Ck2);
  For I := 0 To 3 Do
    If Ck2[I] <> Ck[I] Then Begin TokClear(T); Exit; End;
  T.N := N;
  SecOpen := True;
End;

Function TokStr(Var T : TTok) : String;
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To MinL(T.N, 255) - 1 Do S := S + Chr(T.B[I]);
  TokStr := S;
End;

Procedure LoadKey;
Var B : TBuf;
Begin
  SecKeyOk := False;
  BufInit(B);
  If FReadAll(KeyPath, B, 64) And (B.N = 32) Then
  Begin
    Move(B.P^[0], SecKey, 32);
    SecKeyOk := True;
  End;
  BufFree(B);
  If SecKeyOk Then Exit;
  RndFill(@SecKey, 32);
  SecKeyOk := FWriteAll(KeyPath, @SecKey, 32);
End;

{ ==================================================================== }
{ Configuration (WATCHIUM.INI)                                          }
{ ==================================================================== }

{ lecteur d'un lecteur en ecriture (pas un CD) }
Function DrvWritable(D : Char) : Boolean;
Var B : Array[0..63] Of Byte; Cb, N : LongInt; Fs : String; Nm : Array[0..7] Of Byte;
Begin
  DrvWritable := False;
  Cb := 64;
  PutZ(LongInt(@Nm), D + ':');
  If DosQueryFSAttach(LongInt(@Nm), 0, 1, LongInt(@B), LongInt(@Cb)) <> 0 Then Exit;
  N := B[2] Or (B[3] Shl 8);
  Fs := UpS(GetZ(LongInt(@B) + 8 + N + 1));
  DrvWritable := (Fs <> 'CDFS') And (Fs <> 'ISO9660') And (Fs <> 'UDF');
End;

{ C:\RESEAU\, ou D:\RESEAU\ quand C: est en lecture seule (comme le Client
  FTP, le Client SSH et le Client GitHub) }
Procedure FindDirs;
Var D : Char;
Begin
  D := 'C';
  If Not DrvWritable('C') Then D := 'D';
  AppDir := D + ':\RESEAU\';
  MkDir2(D + ':\RESEAU');
  If Not FExists(D + ':\RESEAU') Then
  Begin
    D := 'D';
    AppDir := 'D:\RESEAU\';
    MkDir2('D:\RESEAU');
  End;
  DataDir := AppDir + 'WATCHIUM\';
  ClipDir := DataDir + 'CLIPS\';
  MkDir2(AppDir + 'WATCHIUM');
  MkDir2(AppDir + 'WATCHIUM\CLIPS');
  IniPath := AppDir + 'WATCHIUM.INI';
  KeyPath := AppDir + 'WATCHIUM.CLE';
End;

Procedure IniSecret(H : LongInt; Const K : String; P : PBytes; N : LongInt);
Var B : TBuf;
Begin
  If N <= 0 Then Exit;
  BufInit(B);
  BufStr(B, K + '=');
  SecSeal(P, N, B);
  BufStr(B, #13#10);
  Dummy0 := Ord(FWrite(H, B.P, B.N));
  FillChar(B.P^[0], B.N, 0);
  BufFree(B);
End;

Function SaveConfig : Boolean;
Var H, K : LongInt; T : String;
Begin
  SaveConfig := False;
  If Not SecKeyOk Then LoadKey;
  H := FOpenW(IniPath);
  If H = 0 Then Exit;
  FLine(H, '; Watchium : configuration (mots de passe et jetons chiffres, voir WATCHIUM.CLE)');
  FLine(H, '[WATCHIUM]');
  FLine(H, 'VERSION=1');
  FLine(H, 'ACTUALISATION=' + IStr(OptAutoMin));
  FLine(H, 'INSTANTANES=' + IStr(OptSnapMs));
  FLine(H, 'VIGNETTES=' + IStr(OptTileSz));
  FLine(H, 'BARREOUTILS=' + IStr(Ord(OptToolbar)));
  FLine(H, 'BARREETAT=' + IStr(Ord(OptStatus)));
  FLine(H, 'DEMONSTRATION=' + IStr(Ord(OptDemo)));
  FLine(H, 'VISIONNEUSE=' + OptVidPlay);
  For K := 0 To MaxAcct - 1 Do
    If Acc[K].Used And Not Acc[K].Demo Then
    Begin
      FLine(H, '');
      FLine(H, '[COMPTE]');
      FLine(H, 'TYPE=BLINK');
      FLine(H, 'NOM=' + Acc[K].Name);
      FLine(H, 'COURRIEL=' + Acc[K].Email);
      FLine(H, 'SERVEUR=' + Acc[K].Server);
      FLine(H, 'MATERIEL=' + Acc[K].HwId);
      FLine(H, 'REGION=' + Acc[K].Region);
      FLine(H, 'IDCOMPTE=' + Acc[K].AcctId);
      FLine(H, 'EXPIRATION=' + IStr(Acc[K].Expire));
      FLine(H, 'OUVERT=' + IStr(Ord(Acc[K].Open)));
      Lock;
      IniSecret(H, 'JETON', @Acc[K].TokA.B, Acc[K].TokA.N);
      IniSecret(H, 'RENOUVELLEMENT', @Acc[K].TokR.B, Acc[K].TokR.N);
      Unlock;
    End;
  For K := 0 To MaxFold - 1 Do
    If Folds[K].Used And Not Folds[K].Demo Then
    Begin
      FLine(H, '');
      FLine(H, '[SITE]');
      FLine(H, 'NUMERO=' + IStr(K));
      FLine(H, 'NOM=' + Folds[K].Name);
      FLine(H, 'OUVERT=' + IStr(Ord(Folds[K].Open)));
    End;
  For K := 0 To MaxIpCam - 1 Do
    If IpCams[K].Used And Not IpCams[K].Demo Then
    Begin
      FLine(H, '');
      FLine(H, '[CAMERA]');
      FLine(H, 'TYPE=' + BrandKey[IpCams[K].Brand]);
      FLine(H, 'NOM=' + IpCams[K].Name);
      FLine(H, 'SITE=' + IStr(IpCams[K].Fold));
      FLine(H, 'HOTE=' + IpCams[K].Host);
      FLine(H, 'PORT=' + IStr(IpCams[K].Port));
      FLine(H, 'UTILISATEUR=' + IpCams[K].User);
      T := IpCams[K].Pass;
      If T <> '' Then IniSecret(H, 'MOTDEPASSE', @T[1], Length(T));
      FillChar(T, SizeOf(T), 0);
      FLine(H, 'CANAL=' + IStr(IpCams[K].Chan));
      FLine(H, 'HTTPS=' + IStr(IpCams[K].Proto));
      FLine(H, 'FLUX=' + IStr(IpCams[K].Stream));
      FLine(H, 'DIRECT=' + IStr(IpCams[K].Live));
      FLine(H, 'INTERVALLE=' + IStr(IpCams[K].Interval));
      FLine(H, 'PORTONVIF=' + IStr(IpCams[K].OnvifPort));
      FLine(H, 'PORTRTSP=' + IStr(IpCams[K].RtspPort));
      FLine(H, 'URLIMAGE=' + IpCams[K].SnapUrl);
      FLine(H, 'URLMJPEG=' + IpCams[K].MjpegUrl);
      FLine(H, 'URLRTSP=' + IpCams[K].RtspUrl);
    End;
  Dummy0 := DosClose(H);
  ConfigDirty := False;
  SaveConfig := True;
End;

Procedure LoadConfig;
Var B : TBuf; I, Ls, Le, Eq, Sect, Cur, K : LongInt; Key, V : String; T : TTok;
    FoldMap : Array[0..MaxFold - 1] Of LongInt;
Begin
  BufInit(B);
  For K := 0 To MaxFold - 1 Do FoldMap[K] := -1;
  If Not SecKeyOk Then LoadKey;
  If Not FReadAll(IniPath, B, 4 * 1024 * 1024) Then Begin BufFree(B); Exit; End;
  Sect := 0; Cur := -1;
  I := 0;
  While I < B.N Do
  Begin
    Ls := I;
    While (I < B.N) And (B.P^[I] <> 10) Do Inc(I);
    Le := I;
    Inc(I);
    While (Le > Ls) And (B.P^[Le - 1] In [13, 32, 9]) Do Dec(Le);
    While (Ls < Le) And (B.P^[Ls] In [32, 9]) Do Inc(Ls);
    If (Le <= Ls) Or (B.P^[Ls] = Ord(';')) Then Continue;
    If B.P^[Ls] = Ord('[') Then
    Begin
      Key := '';
      K := Ls + 1;
      While (K < Le) And (B.P^[K] <> Ord(']')) And (Length(Key) < 40) Do Begin Key := Key + Chr(B.P^[K]); Inc(K); End;
      Key := UpS(Key);
      Cur := -1; Sect := 0;
      If Key = 'WATCHIUM' Then Sect := 1
      Else If Key = 'COMPTE' Then Begin Sect := 2; Cur := NewAcct; End
      Else If Key = 'SITE' Then Begin Sect := 3; Cur := -1; End
      Else If Key = 'CAMERA' Then Begin Sect := 4; Cur := NewIpCam; End;
      If (Sect = 3) Then
      Begin
        For K := 0 To MaxFold - 1 Do
          If Not Folds[K].Used Then
          Begin
            FillChar(Folds[K], SizeOf(TFold), 0);
            Folds[K].Used := True; Folds[K].Open := True; Folds[K].Name := 'Site';
            Cur := K;
            Break;
          End;
      End;
      Continue;
    End;
    Eq := Ls;
    While (Eq < Le) And (B.P^[Eq] <> Ord('=')) Do Inc(Eq);
    If Eq >= Le Then Continue;
    Key := '';
    For K := Ls To Eq - 1 Do If Length(Key) < 40 Then Key := Key + Chr(B.P^[K]);
    Key := UpS(TrimS(Key));
    V := '';
    For K := Eq + 1 To Le - 1 Do If Length(V) < 255 Then V := V + Chr(B.P^[K]);
    Case Sect Of
      1 :
        If Key = 'ACTUALISATION' Then OptAutoMin := MaxL(0, MinL(1440, SInt(V, 5)))
        Else If Key = 'INSTANTANES' Then OptSnapMs := MaxL(200, MinL(60000, SInt(V, 1000)))
        Else If Key = 'VIGNETTES' Then OptTileSz := MaxL(0, MinL(2, SInt(V, 1)))
        Else If Key = 'BARREOUTILS' Then OptToolbar := V <> '0'
        Else If Key = 'BARREETAT' Then OptStatus := V <> '0'
        Else If Key = 'DEMONSTRATION' Then OptDemo := V <> '0'
        Else If Key = 'VISIONNEUSE' Then Begin If V <> '' Then OptVidPlay := V; End;
      2 :
        If Cur >= 0 Then
          If Key = 'NOM' Then Acc[Cur].Name := V
          Else If Key = 'COURRIEL' Then Acc[Cur].Email := V
          Else If Key = 'SERVEUR' Then Acc[Cur].Server := V
          Else If Key = 'MATERIEL' Then Acc[Cur].HwId := V
          Else If Key = 'REGION' Then Acc[Cur].Region := V
          Else If Key = 'IDCOMPTE' Then Acc[Cur].AcctId := V
          Else If Key = 'EXPIRATION' Then Acc[Cur].Expire := SInt(V, 0)
          Else If Key = 'OUVERT' Then Acc[Cur].Open := V <> '0'
          Else If Key = 'JETON' Then Begin If SecOpen(@B.P^[Eq + 1], Le - Eq - 1, T) Then Acc[Cur].TokA := T; End
          Else If Key = 'RENOUVELLEMENT' Then Begin If SecOpen(@B.P^[Eq + 1], Le - Eq - 1, T) Then Acc[Cur].TokR := T; End;
      3 :
        If Cur >= 0 Then
          If Key = 'NUMERO' Then Begin K := SInt(V, -1); If (K >= 0) And (K < MaxFold) Then FoldMap[K] := Cur; End
          Else If Key = 'NOM' Then Folds[Cur].Name := V
          Else If Key = 'OUVERT' Then Folds[Cur].Open := V <> '0';
      4 :
        If Cur >= 0 Then
          If Key = 'TYPE' Then IpCams[Cur].Brand := BrandOf(V)
          Else If Key = 'NOM' Then IpCams[Cur].Name := V
          Else If Key = 'SITE' Then IpCams[Cur].Fold := SInt(V, 0)
          Else If Key = 'HOTE' Then IpCams[Cur].Host := V
          Else If Key = 'PORT' Then IpCams[Cur].Port := SInt(V, 80)
          Else If Key = 'UTILISATEUR' Then IpCams[Cur].User := V
          Else If Key = 'MOTDEPASSE' Then
          Begin
            If SecOpen(@B.P^[Eq + 1], Le - Eq - 1, T) Then IpCams[Cur].Pass := TokStr(T);
          End
          Else If Key = 'CANAL' Then IpCams[Cur].Chan := SInt(V, 1)
          Else If Key = 'HTTPS' Then IpCams[Cur].Proto := SInt(V, 0)
          Else If Key = 'FLUX' Then IpCams[Cur].Stream := SInt(V, 1)
          Else If Key = 'DIRECT' Then IpCams[Cur].Live := SInt(V, 0)
          Else If Key = 'INTERVALLE' Then IpCams[Cur].Interval := MaxL(200, SInt(V, 1000))
          Else If Key = 'PORTONVIF' Then IpCams[Cur].OnvifPort := SInt(V, 0)
          Else If Key = 'PORTRTSP' Then IpCams[Cur].RtspPort := SInt(V, 554)
          Else If Key = 'URLIMAGE' Then IpCams[Cur].SnapUrl := V
          Else If Key = 'URLMJPEG' Then IpCams[Cur].MjpegUrl := V
          Else If Key = 'URLRTSP' Then IpCams[Cur].RtspUrl := V;
    End;
  End;
  FillChar(B.P^[0], B.N, 0);
  BufFree(B);
  FillChar(T, SizeOf(T), 0);
  { numeros des sites relus -> cases ; les comptes sans jeton sont a
    reconnecter }
  For K := 0 To MaxIpCam - 1 Do
    If IpCams[K].Used Then
    Begin
      If (IpCams[K].Fold >= 0) And (IpCams[K].Fold < MaxFold) And (FoldMap[IpCams[K].Fold] >= 0) Then
        IpCams[K].Fold := FoldMap[IpCams[K].Fold]
      Else IpCams[K].Fold := NewFold('Cam'#130'ras IP');
      If IpCams[K].Name = '' Then IpCams[K].Name := 'Cam'#130'ra';
    End;
  For K := 0 To MaxAcct - 1 Do
    If Acc[K].Used Then
    Begin
      If Acc[K].HwId = '' Then Acc[K].HwId := NewUuid;
      If Acc[K].Name = '' Then Acc[K].Name := Acc[K].Email;
      If Acc[K].TokR.N > 0 Then Acc[K].State := AS_BUSY Else Acc[K].State := AS_OFF;
    End;
End;

{ ==================================================================== }
{ Fil de travail : files des demandes et des resultats                  }
{ ==================================================================== }

Const
  { demandes (et genres des resultats) }
  J_BLOGIN = 1; J_B2FA = 2; J_BHOME = 3; J_BTHUMB = 4; J_BSNAP = 5; J_BARM = 6;
  J_BMOTION = 7; J_BMEDIA = 8; J_BCLIP = 9; J_BTOKENS = 10; J_BCLIPTHUMB = 11;
  J_IPSNAP = 20; J_IPCLIPS = 21; J_IPCLIP = 22; J_IPTEST = 23; J_RTSPREC = 24;
  J_LIVE = 30;
  MaxJobs = 64; MaxRes = 24; MaxLog = 300;
  { cibles d'une demande }
  CK_BCAM = 1; CK_IPCAM = 2;

Type
  TJob = Record
    Kind, Acct, Cam, Gen, I1, I2 : LongInt;
    S1, S2, S3, S4 : String[220];
    Ip : TIpCam;
  End;
  TRes = Record
    Kind, Acct, Cam, Gen, Http, I1 : LongInt;
    Ok : Boolean;
    Msg : String;
    S1 : String[220];
    Body : TBuf;
    Img : TImg;
  End;

Var
  Jobs : Array[0..MaxJobs - 1] Of TJob;
  JobHead, JobCnt : LongInt;
  Ress : Array[0..MaxRes - 1] Of TRes;
  ResHead, ResCnt : LongInt;
  WkQuit, WkAlive, WkAbort : Boolean;
  WkBusy : Boolean;
  WkStatus : String;
  WkProgCur, WkProgTot : LongInt;
  LogL : Array[0..MaxLog - 1] Of String[120];
  LogHead, LogCnt, LogSeq : LongInt;
  { vue en direct demandee par la fenetre }
  LvOn : Boolean;
  LvCam, LvGen, LvMode, LvMs : LongInt;
  LvIp : TIpCam;
  LvFree : Boolean;                    { la fenetre a pris l'image precedente }
  LvErr : String;

{ journal des echanges (jamais de secret) }
Procedure WLog(Const S : String);
Var K : LongInt;
Begin
  Lock;
  K := (LogHead + LogCnt) Mod MaxLog;
  If LogCnt = MaxLog Then LogHead := (LogHead + 1) Mod MaxLog Else Inc(LogCnt);
  LogL[K] := Copy(SecText(NowSec), 12, 8) + ' ' + Copy(S, 1, 110);
  Inc(LogSeq);
  Unlock;
End;

Procedure WStat(Const S : String);
Begin
  Lock;
  WkStatus := S;
  Unlock;
End;

{ ajoute une demande ; les doubles (meme genre, meme cible) sont ignores }
Function JobPush(Var J : TJob) : Boolean;
Var K, I : LongInt;
Begin
  JobPush := False;
  Lock;
  For K := 0 To JobCnt - 1 Do
  Begin
    I := (JobHead + K) Mod MaxJobs;
    If (Jobs[I].Kind = J.Kind) And (Jobs[I].Acct = J.Acct) And (Jobs[I].Cam = J.Cam) And
       (Jobs[I].S1 = J.S1) And (J.Kind <> J_BLOGIN) And (J.Kind <> J_B2FA) Then
    Begin
      Unlock;
      JobPush := True;
      Exit;
    End;
  End;
  If JobCnt < MaxJobs Then
  Begin
    Jobs[(JobHead + JobCnt) Mod MaxJobs] := J;
    Inc(JobCnt);
    JobPush := True;
  End;
  Unlock;
End;

Function JobPop(Var J : TJob) : Boolean;
Begin
  JobPop := False;
  Lock;
  If JobCnt > 0 Then
  Begin
    J := Jobs[JobHead];
    FillChar(Jobs[JobHead], SizeOf(TJob), 0);
    JobHead := (JobHead + 1) Mod MaxJobs;
    Dec(JobCnt);
    JobPop := True;
  End;
  Unlock;
End;

Function JobsWaiting : LongInt;
Begin
  Lock;
  JobsWaiting := JobCnt;
  Unlock;
End;

Procedure JobInit(Var J : TJob; K, A, C : LongInt);
Begin
  FillChar(J, SizeOf(TJob), 0);
  J.Kind := K; J.Acct := A; J.Cam := C;
End;

{ depose un resultat (attend une place) ; la fenetre en devient proprietaire }
Procedure ResPost(Var R : TRes);
Var Done : Boolean;
Begin
  Done := False;
  Repeat
    Lock;
    If ResCnt < MaxRes Then
    Begin
      Ress[(ResHead + ResCnt) Mod MaxRes] := R;
      Inc(ResCnt);
      Done := True;
    End;
    Unlock;
    If Not Done Then
    Begin
      If WkQuit Then
      Begin
        BufFree(R.Body); ImgFree(R.Img);
        Exit;
      End;
      Dummy0 := DosSleep(20);
    End;
  Until Done;
End;

Function ResPop(Var R : TRes) : Boolean;
Begin
  ResPop := False;
  Lock;
  If ResCnt > 0 Then
  Begin
    R := Ress[ResHead];
    FillChar(Ress[ResHead], SizeOf(TRes), 0);
    ResHead := (ResHead + 1) Mod MaxRes;
    Dec(ResCnt);
    ResPop := True;
  End;
  Unlock;
End;

Procedure ResInit(Var R : TRes; Var J : TJob);
Begin
  FillChar(R, SizeOf(TRes), 0);
  R.Kind := J.Kind; R.Acct := J.Acct; R.Cam := J.Cam; R.Gen := J.Gen;
  BufInit(R.Body); ImgInit(R.Img);
End;

{ ==================================================================== }
{ Client HTTP (et HTTPS par TLS32) du fil de travail                    }
{ ==================================================================== }

Type
  TUrl = Record
    Tls : Boolean;
    Host : String[120];
    Port : LongInt;
    Path : String;
  End;
  TDigest = Record
    Valid, Basic : Boolean;
    Realm, Nonce, Opaque, Qop, Alg : String[160];
    Nc : LongInt;
  End;

Var
  HSock : LongInt;
  HTls : Boolean;
  HRaw : Array[0..16383] Of Byte;
  HRawN, HRawP : LongInt;
  NetReady : Boolean;
  NetErr : String;
  RspCode : LongInt;
  RspHdr, RspBody : TBuf;
  RspChunked : Boolean;
  RspLen : LongInt;
  { temoins (cookies) de la connexion OAuth }
  CkName : Array[0..15] Of String[80];
  CkVal : Array[0..15] Of TTok;
  CkN : LongInt;
  UseCookies : Boolean;
  HKeep : Boolean;                     { garder la connexion apres les en-tetes (flux) }
  WZ : Array[0..299] Of Byte;

Function WkMem4(A : LongInt) : LongInt;
Begin
  WkMem4 := PLongs(A)^[0];
End;

{ adresse IPv4 (ordre du reseau) d'un nom ou d'une adresse ; 0 si inconnue }
Function Resolve(Const Host : String) : LongInt;
Var IP, H : LongInt;
Begin
  If Not NetReady Then
  Begin
    Dummy0 := sock_init;
    NetReady := True;
  End;
  PutZ(LongInt(@WZ), Host);
  IP := inet_addr(LongInt(@WZ[0]));
  If (IP = -1) Or (IP = 0) Then
  Begin
    H := gethostbyname(LongInt(@WZ[0]));
    If H = 0 Then Begin Resolve := 0; Exit; End;
    IP := WkMem4(WkMem4(WkMem4(H + 16)));
  End;
  Resolve := IP;
End;

Function TcpOpen(Const Host : String; Port : LongInt) : LongInt;
Var A : Array[0..15] Of Byte; S, IP, I, R : LongInt;
Begin
  TcpOpen := -1;
  IP := Resolve(Host);
  If IP = 0 Then
  Begin
    NetErr := 'ordinateur introuvable : ' + Host; Exit;
  End;
  S := socket(2, 1, 6);
  If S = -1 Then Begin NetErr := 'socket impossible'; Exit; End;
  For I := 0 To 15 Do A[I] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  A[4] := IP And 255; A[5] := (IP Shr 8) And 255;
  A[6] := (IP Shr 16) And 255; A[7] := Sr(IP, 24);
  R := connect(S, LongInt(@A[0]), 16);
  If R <> 0 Then
  Begin
    NetErr := 'connexion impossible : ' + Host + ':' + IStr(Port);
    Dummy0 := soclose(S); Exit;
  End;
  TcpOpen := S;
End;

Procedure HClose;
Begin
  If HSock >= 0 Then
  Begin
    If HTls Then Dummy0 := TlsClose(1);
    Dummy0 := soclose(HSock);
  End;
  HSock := -1; HTls := False; HRawN := 0; HRawP := 0;
End;

Function HOpen(Var U : TUrl) : Boolean;
Var E : Array[0..199] Of Byte;
Begin
  HOpen := False;
  HClose;
  NetErr := '';
  HSock := TcpOpen(U.Host, U.Port);
  If HSock < 0 Then Exit;
  If U.Tls Then
  Begin
    PutZ(LongInt(@WZ), U.Host);
    If TlsOpen(HSock, LongInt(@WZ)) <> 1 Then
    Begin
      FillChar(E, SizeOf(E), 0);
      Dummy0 := TlsError(LongInt(@E), 190);
      NetErr := 'TLS : ' + GetZ(LongInt(@E));
      Dummy0 := soclose(HSock);
      HSock := -1;
      Exit;
    End;
    HTls := True;
  End;
  HOpen := True;
End;

Function HSendRaw(P : PBytes; N : LongInt) : Boolean;
Var R, K : LongInt;
Begin
  HSendRaw := False;
  K := 0;
  While K < N Do
  Begin
    If HTls Then R := TlsSend(1, LongInt(@P^[K]), MinL(N - K, 16384))
    Else R := send(HSock, LongInt(@P^[K]), MinL(N - K, 16384), 0);
    If R <= 0 Then Begin NetErr := 'envoi interrompu'; Exit; End;
    K := K + R;
  End;
  HSendRaw := True;
End;

{ remplit HRaw ; faux si rien avant Ms (delai) ou erreur (NetErr) }
Function HFill(Ms : LongInt) : Boolean;
Var Fs : Array[0..1] Of LongInt; R, T0 : LongInt;
Begin
  HFill := False;
  NetErr := '';
  T0 := MsCount;
  Repeat
    If WkAbort Or WkQuit Then Begin NetErr := 'interrompu'; Exit; End;
    If HTls And (TlsPending(1) > 0) Then R := 1
    Else
    Begin
      Fs[0] := HSock;
      R := select(LongInt(@Fs[0]), 1, 0, 0, 100);
    End;
    If R < 0 Then Begin NetErr := 'connexion interrompue'; Exit; End;
    If R > 0 Then
    Begin
      If HTls Then R := TlsRecv(1, LongInt(@HRaw), SizeOf(HRaw))
      Else R := recv(HSock, LongInt(@HRaw), SizeOf(HRaw), 0);
      If R <= 0 Then Begin NetErr := 'fin'; Exit; End;
      HRawN := R; HRawP := 0;
      HFill := True;
      Exit;
    End;
  Until MsCount - T0 > Ms;
  NetErr := 'd'#130'lai d'#130'pass'#130;
End;

Function HByte(Var C : Byte; Ms : LongInt) : Boolean;
Begin
  HByte := False;
  If HRawP >= HRawN Then
    If Not HFill(Ms) Then Exit;
  C := HRaw[HRawP]; Inc(HRawP);
  HByte := True;
End;

{ ligne terminee par LF (CR retire) ; les lignes trop longues sont gardees
  entieres dans RspHdr par l'appelant }
Function HLine(Var B : TBuf; Ms : LongInt) : Boolean;
Var C : Byte;
Begin
  HLine := False;
  B.N := 0;
  Repeat
    If Not HByte(C, Ms) Then Exit;
    If (C <> 10) And (C <> 13) And (B.N < 65536) Then BufByte(B, C);
  Until C = 10;
  HLine := True;
End;

Procedure UrlParse(Const S : String; Var U : TUrl);
Var R : String; P : LongInt;
Begin
  R := S;
  U.Tls := False; U.Port := 80; U.Host := ''; U.Path := '/';
  If LoS(Copy(R, 1, 8)) = 'https://' Then Begin U.Tls := True; U.Port := 443; Delete(R, 1, 8); End
  Else If LoS(Copy(R, 1, 7)) = 'http://' Then Delete(R, 1, 7);
  P := Pos('/', R);
  If P > 0 Then Begin U.Path := Copy(R, P, 255); R := Copy(R, 1, P - 1); End;
  P := Pos(':', R);
  If P > 0 Then Begin U.Port := SInt(Copy(R, P + 1, 10), U.Port); R := Copy(R, 1, P - 1); End;
  U.Host := R;
End;

{ valeur d'un en-tete de la reponse (premier trouve) }
Function HdrGet(Const Name : String) : String;
Var I, Ls, K, L : LongInt; S, N : String; Ok : Boolean;
Begin
  HdrGet := '';
  N := LoS(Name);
  L := Length(N);
  I := 0;
  While I < RspHdr.N Do
  Begin
    Ls := I;
    While (I < RspHdr.N) And (RspHdr.P^[I] <> 10) Do Inc(I);
    Ok := (I - Ls > L) And (RspHdr.P^[Ls + L] = Ord(':'));
    If Ok Then
      For K := 1 To L Do
        If LoS(Chr(RspHdr.P^[Ls + K - 1])) <> N[K] Then Ok := False;
    If Ok Then
    Begin
      S := '';
      K := Ls + L + 1;
      While (K < I) And (RspHdr.P^[K] = 32) Do Inc(K);
      While (K < I) And (Length(S) < 255) Do Begin S := S + Chr(RspHdr.P^[K]); Inc(K); End;
      HdrGet := S;
      Exit;
    End;
    Inc(I);
  End;
End;

{ valeur d'un parametre "nom=valeur" dans l'en-tete Location (code OAuth) }
Function LocationParam(Const Name : String; Var T : TTok) : Boolean;
Var I, Ls, K, L : LongInt; N : String;
Begin
  LocationParam := False;
  TokClear(T);
  N := 'location:';
  I := 0;
  While I < RspHdr.N Do
  Begin
    Ls := I;
    While (I < RspHdr.N) And (RspHdr.P^[I] <> 10) Do Inc(I);
    L := 0;
    If I - Ls > 9 Then
    Begin
      L := 1;
      For K := 1 To 9 Do If LoS(Chr(RspHdr.P^[Ls + K - 1])) <> N[K] Then L := 0;
    End;
    If L = 1 Then
    Begin
      K := Ls + 9;
      While K < I Do
      Begin
        If ((RspHdr.P^[K] = Ord('?')) Or (RspHdr.P^[K] = Ord('&'))) And (K + Length(Name) + 1 < I) Then
        Begin
          L := 1;
          For Ls := 1 To Length(Name) Do
            If RspHdr.P^[K + Ls] <> Ord(Name[Ls]) Then L := 0;
          If (L = 1) And (RspHdr.P^[K + Length(Name) + 1] = Ord('=')) Then
          Begin
            K := K + Length(Name) + 2;
            While (K < I) And (RspHdr.P^[K] <> Ord('&')) And (RspHdr.P^[K] <> Ord('#')) And
                  (RspHdr.P^[K] > 32) And (T.N < SizeOf(T.B)) Do
            Begin
              T.B[T.N] := RspHdr.P^[K]; Inc(T.N); Inc(K);
            End;
            LocationParam := T.N > 0;
            Exit;
          End;
        End;
        Inc(K);
      End;
      Exit;
    End;
    Inc(I);
  End;
End;

{ temoins : Set-Cookie de la reponse -> jarre ; en-tete Cookie de la demande }
Procedure CookiesTake;
Var I, Ls, K, E, J : LongInt; Nm, Sc : String; Ok : Boolean;
Begin
  Sc := 'set-cookie:';
  I := 0;
  While I < RspHdr.N Do
  Begin
    Ls := I;
    While (I < RspHdr.N) And (RspHdr.P^[I] <> 10) Do Inc(I);
    Ok := I - Ls > 11;
    If Ok Then
      For K := 1 To 11 Do
        If LoS(Chr(RspHdr.P^[Ls + K - 1])) <> Sc[K] Then Ok := False;
    If Ok Then
    Begin
      K := Ls + 11;
      While (K < I) And (RspHdr.P^[K] = 32) Do Inc(K);
      Nm := '';
      While (K < I) And (RspHdr.P^[K] <> Ord('=')) And (Length(Nm) < 80) Do Begin Nm := Nm + Chr(RspHdr.P^[K]); Inc(K); End;
      Inc(K);
      E := K;
      While (E < I) And (RspHdr.P^[E] <> Ord(';')) Do Inc(E);
      J := 0;
      While (J < CkN) And (CkName[J] <> Nm) Do Inc(J);
      If (J = CkN) And (CkN < 16) Then Begin Inc(CkN); CkName[J] := Nm; End;
      If J < CkN Then
      Begin
        TokClear(CkVal[J]);
        While (K < E) And (CkVal[J].N < SizeOf(CkVal[J].B)) Do
        Begin
          CkVal[J].B[CkVal[J].N] := RspHdr.P^[K]; Inc(CkVal[J].N); Inc(K);
        End;
      End;
    End;
    Inc(I);
  End;
End;

Procedure CookiesClear;
Var K : LongInt;
Begin
  For K := 0 To 15 Do TokClear(CkVal[K]);
  CkN := 0;
End;

{ demande HTTP complete. Path : chemin et parametres (tampon : peut
  depasser 255 caracteres). Hdr : en-tetes supplementaires (lignes CRLF).
  OutH <> 0 : le corps va dans ce fichier. Rend le code HTTP, -1 si echec. }
Function HttpDo(Const Method : String; Var U : TUrl; Var Path : TBuf; Var Hdr : TBuf;
                Body : PBytes; BodyN, OutH, Ms : LongInt) : LongInt;
Var Rq, Ln : TBuf; S, Lg : String; K, Got, Need, Cl, N : LongInt; C : Byte; Chunk, Ok : Boolean;
Begin
  HttpDo := -1;
  RspCode := -1;
  RspHdr.N := 0; RspBody.N := 0;
  BufInit(Rq); BufInit(Ln);
  If Not HOpen(U) Then
  Begin
    WLog(Method + ' ' + U.Host + ' : ' + NetErr);
    Exit;
  End;
  BufStr(Rq, Method + ' ');
  BufAdd(Rq, Path.P, Path.N);
  BufStr(Rq, ' HTTP/1.1'#13#10'Host: ' + U.Host);
  If ((Not U.Tls) And (U.Port <> 80)) Or (U.Tls And (U.Port <> 443)) Then BufStr(Rq, ':' + IStr(U.Port));
  BufStr(Rq, #13#10'Connection: close'#13#10);
  BufAdd(Rq, Hdr.P, Hdr.N);
  If UseCookies And (CkN > 0) Then
  Begin
    BufStr(Rq, 'Cookie: ');
    For K := 0 To CkN - 1 Do
    Begin
      If K > 0 Then BufStr(Rq, '; ');
      BufStr(Rq, CkName[K] + '=');
      BufTok(Rq, CkVal[K]);
    End;
    BufStr(Rq, #13#10);
  End;
  If (BodyN > 0) Or (Method = 'POST') Or (Method = 'PUT') Then BufStr(Rq, 'Content-Length: ' + IStr(BodyN) + #13#10);
  BufStr(Rq, #13#10);
  Ok := HSendRaw(Rq.P, Rq.N);
  If Ok And (BodyN > 0) Then Ok := HSendRaw(Body, BodyN);
  { la demande contient des jetons ou des mots de passe : effacee }
  FillChar(Rq.P^[0], Rq.N, 0);
  BufFree(Rq);
  { journal : methode, hote, chemin sans parametres }
  Lg := '';
  K := 0;
  While (K < Path.N) And (Path.P^[K] <> Ord('?')) And (Length(Lg) < 70) Do Begin Lg := Lg + Chr(Path.P^[K]); Inc(K); End;
  Lg := Method + ' ' + U.Host + Lg;
  If Not Ok Then
  Begin
    WLog(Lg + ' : ' + NetErr);
    HClose; Exit;
  End;
  { ligne d'etat et en-tetes }
  If Not HLine(Ln, Ms) Then
  Begin
    WLog(Lg + ' : pas de r'#130'ponse (' + NetErr + ')');
    HClose; BufFree(Ln); Exit;
  End;
  S := '';
  For K := 0 To MinL(Ln.N, 60) - 1 Do S := S + Chr(Ln.P^[K]);
  RspCode := SInt(Copy(S, 10, 3), -1);
  Repeat
    If Not HLine(Ln, Ms) Then Begin HClose; BufFree(Ln); WLog(Lg + ' : en-t'#136'tes tronqu'#130's'); Exit; End;
    If Ln.N > 0 Then
    Begin
      BufAdd(RspHdr, Ln.P, Ln.N);
      BufByte(RspHdr, 10);
    End;
  Until Ln.N = 0;
  If (RspCode = 100) Then
  Begin
    RspHdr.N := 0;
    If HLine(Ln, Ms) Then
    Begin
      S := '';
      For K := 0 To MinL(Ln.N, 60) - 1 Do S := S + Chr(Ln.P^[K]);
      RspCode := SInt(Copy(S, 10, 3), -1);
      Repeat
        If Not HLine(Ln, Ms) Then Break;
        If Ln.N > 0 Then Begin BufAdd(RspHdr, Ln.P, Ln.N); BufByte(RspHdr, 10); End;
      Until Ln.N = 0;
    End;
  End;
  If UseCookies Then CookiesTake;
  If HKeep Then
  Begin
    BufFree(Ln);
    WLog(Lg + ' -> ' + IStr(RspCode) + ' (flux)');
    HttpDo := RspCode;
    Exit;
  End;
  Chunk := Pos('chunked', LoS(HdrGet('Transfer-Encoding'))) > 0;
  S := HdrGet('Content-Length');
  If S <> '' Then Cl := SInt(S, -1) Else Cl := -1;
  If (Method = 'HEAD') Or (RspCode = 204) Or (RspCode = 304) Then Cl := 0;
  WkProgCur := 0; WkProgTot := MaxL(0, Cl);
  { corps }
  If Chunk Then
  Begin
    Repeat
      If Not HLine(Ln, Ms) Then Break;
      S := '';
      For K := 0 To MinL(Ln.N, 20) - 1 Do S := S + Chr(Ln.P^[K]);
      Need := 0;
      K := 1;
      While (K <= Length(S)) And (HexVal(S[K]) >= 0) Do Begin Need := Need * 16 + HexVal(S[K]); Inc(K); End;
      If Need <= 0 Then Break;
      While Need > 0 Do
      Begin
        If HRawP >= HRawN Then If Not HFill(Ms) Then Break;
        N := MinL(Need, HRawN - HRawP);
        If OutH <> 0 Then Dummy0 := Ord(FWrite(OutH, @HRaw[HRawP], N)) Else BufAdd(RspBody, @HRaw[HRawP], N);
        HRawP := HRawP + N; Need := Need - N;
        WkProgCur := WkProgCur + N;
      End;
      If Need > 0 Then Break;
      If Not HLine(Ln, Ms) Then Break;
    Until False;
  End
  Else
  Begin
    Got := 0;
    While (Cl < 0) Or (Got < Cl) Do
    Begin
      If HRawP >= HRawN Then
        If Not HFill(Ms) Then Break;
      N := HRawN - HRawP;
      If (Cl >= 0) And (N > Cl - Got) Then N := Cl - Got;
      If OutH <> 0 Then Dummy0 := Ord(FWrite(OutH, @HRaw[HRawP], N)) Else BufAdd(RspBody, @HRaw[HRawP], N);
      HRawP := HRawP + N; Got := Got + N;
      WkProgCur := Got;
    End;
  End;
  HClose;
  BufFree(Ln);
  If OutH <> 0 Then N := WkProgCur Else N := RspBody.N;
  WLog(Lg + ' -> ' + IStr(RspCode) + ' (' + IStr(N) + ' octets)');
  HttpDo := RspCode;
End;

{ forme courte : adresse complete en chaine }
Function HttpS(Const Method, Url : String; Var Hdr : TBuf; Body : PBytes; BodyN : LongInt) : LongInt;
Var U : TUrl; P : TBuf;
Begin
  UrlParse(Url, U);
  BufInit(P);
  BufStr(P, U.Path);
  HttpS := HttpDo(Method, U, P, Hdr, Body, BodyN, 0, 20000);
  BufFree(P);
End;

{ ---- authentification Basic et Digest (RFC 2617, MD5) ---- }

{ valeur d'un parametre de WWW-Authenticate : nom="valeur" ou nom=valeur }
Function AuthParam(Const H, Name : String) : String;
Var P, K : LongInt; S, L : String;
Begin
  AuthParam := '';
  L := LoS(H);
  P := Pos(LoS(Name) + '=', L);
  While (P > 1) And Not (L[P - 1] In [' ', ',']) Do
  Begin
    K := Pos(LoS(Name) + '=', Copy(L, P + 1, 255));
    If K = 0 Then Begin P := 0; Break; End;
    P := P + K;
  End;
  If P = 0 Then Exit;
  P := P + Length(Name) + 1;
  S := '';
  If (P <= Length(H)) And (H[P] = '"') Then
  Begin
    Inc(P);
    While (P <= Length(H)) And (H[P] <> '"') Do Begin S := S + H[P]; Inc(P); End;
  End
  Else
    While (P <= Length(H)) And (H[P] <> ',') And (H[P] <> ' ') Do Begin S := S + H[P]; Inc(P); End;
  AuthParam := S;
End;

{ lit le defi de la reponse 401 ; faux si aucun schema connu }
Function DigestTake(Var D : TDigest) : Boolean;
Var H : String;
Begin
  DigestTake := False;
  H := HdrGet('WWW-Authenticate');
  If H = '' Then Exit;
  FillChar(D, SizeOf(D), 0);
  If LoS(Copy(H, 1, 6)) = 'digest' Then
  Begin
    D.Realm := AuthParam(H, 'realm');
    D.Nonce := AuthParam(H, 'nonce');
    D.Opaque := AuthParam(H, 'opaque');
    D.Qop := AuthParam(H, 'qop');
    D.Alg := AuthParam(H, 'algorithm');
    If Pos('auth', LoS(D.Qop)) > 0 Then D.Qop := 'auth' Else D.Qop := '';
    D.Valid := True;
    DigestTake := True;
  End
  Else If LoS(Copy(H, 1, 5)) = 'basic' Then
  Begin
    D.Basic := True; D.Valid := True;
    DigestTake := True;
  End;
End;

{ reponse Digest (sans qop si le serveur n'en donne pas) }
Function DigestResp(Var D : TDigest; Const Method, Uri, User, Pass, CNonce, NcS : String) : String;
Var Ha1, Ha2 : String;
Begin
  Ha1 := Md5Hex(User + ':' + D.Realm + ':' + Pass);
  If LoS(D.Alg) = 'md5-sess' Then Ha1 := Md5Hex(Ha1 + ':' + D.Nonce + ':' + CNonce);
  Ha2 := Md5Hex(Method + ':' + Uri);
  If D.Qop <> '' Then DigestResp := Md5Hex(Ha1 + ':' + D.Nonce + ':' + NcS + ':' + CNonce + ':' + D.Qop + ':' + Ha2)
  Else DigestResp := Md5Hex(Ha1 + ':' + D.Nonce + ':' + Ha2);
End;

{ en-tete Authorization pour Uri (Basic ou Digest) ajoute a Hdr }
Procedure AuthHeader(Var D : TDigest; Var Hdr : TBuf; Const Method, Uri, User, Pass : String);
Var Cn, NcS, Rsp : String; B : TB16; T : String;
Begin
  If Not D.Valid Then Exit;
  If D.Basic Then
  Begin
    T := User + ':' + Pass;
    BufStr(Hdr, 'Authorization: Basic ' + B64EncS(T) + #13#10);
    FillChar(T, SizeOf(T), 0);
    Exit;
  End;
  Inc(D.Nc);
  NcS := Copy(IStr(100000000 + D.Nc), 2, 8);
  RndFill(@B, 8);
  Cn := HexOf(@B, 8);
  Rsp := DigestResp(D, Method, Uri, User, Pass, Cn, NcS);
  BufStr(Hdr, 'Authorization: Digest username="' + User + '", realm="' + D.Realm + '", nonce="' + D.Nonce + '", uri="');
  BufStr(Hdr, Uri + '", ');
  If D.Alg <> '' Then BufStr(Hdr, 'algorithm=' + D.Alg + ', ');
  If D.Qop <> '' Then BufStr(Hdr, 'qop=' + D.Qop + ', nc=' + NcS + ', cnonce="' + Cn + '", ');
  BufStr(Hdr, 'response="' + Rsp + '"');
  If D.Opaque <> '' Then BufStr(Hdr, ', opaque="' + D.Opaque + '"');
  BufStr(Hdr, #13#10);
End;

{ ==================================================================== }
{ Decodage JPEG du fil de travail                                       }
{ ==================================================================== }

Var
  WkTmp : TImg;                        { image decodee a pleine taille }
  WJ : TJson;                          { analyseur JSON du fil de travail }

{ decode le JPEG P^[0..N-1] et le ramene dans Img (au plus 480 x 360) ;
  rend 0, sinon un code JPG_ERR_* (<0) }
Function DecodeJpeg(P : PBytes; N : LongInt; Var Img : TImg) : LongInt;
Var W, H, Comp, Samp, Sc, R : LongInt;
Begin
  DecodeJpeg := JPG_ERR_NOJPEG;
  If (P = Nil) Or (N < 4) Or (P^[0] <> $FF) Or (P^[1] <> $D8) Then Exit;
  R := JpgInfo(LongInt(P), N, W, H, Comp, Samp);
  If R <> 0 Then Begin DecodeJpeg := R; Exit; End;
  If (W < 1) Or (H < 1) Then Begin DecodeJpeg := JPG_ERR_FORMAT; Exit; End;
  Sc := 1;
  While ((W + Sc - 1) Div Sc > 800) And (Sc < 8) Do Sc := Sc * 2;
  If Not ImgAlloc(WkTmp, (W + Sc - 1) Div Sc, (H + Sc - 1) Div Sc) Then Begin DecodeJpeg := JPG_ERR_PARAM; Exit; End;
  FillChar(WkTmp.P^[0], WkTmp.Stride * WkTmp.H, 0);
  R := JpgDecode(LongInt(P), N, LongInt(WkTmp.P), WkTmp.Stride, WkTmp.W, WkTmp.H, Sc, JPG_FL_BOTTOMUP);
  If R < 0 Then Begin DecodeJpeg := R; Exit; End;
  ImgFitInto(WkTmp, Img, 480, 360);
  DecodeJpeg := 0;
End;

Function JpgErrText(R : LongInt) : String;
Begin
  Case R Of
    JPG_ERR_NOJPEG : JpgErrText := 'la r'#130'ponse n''est pas une image JPEG';
    JPG_ERR_TRUNC : JpgErrText := 'image JPEG tronqu'#130'e';
    JPG_ERR_UNSUP : JpgErrText := 'JPEG progressif ou arithm'#130'tique non pris en charge';
    JPG_ERR_FORMAT, JPG_ERR_TABLE : JpgErrText := 'en-t'#136'te JPEG invalide';
    JPG_ERR_DATA : JpgErrText := 'donn'#130'es JPEG corrompues';
  Else
    JpgErrText := 'image illisible (' + IStr(R) + ')';
  End;
End;

{ ==================================================================== }
{ Amazon Blink : OAuth 2.0 + PKCE et API (d'apres BlinkPy)              }
{ ==================================================================== }

Const
  UA_OAUTH = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1';
  UA_TOKEN = 'Blink/2511191620 CFNetwork/3860.200.71 Darwin/25.1.0';
  UA_APP = '27.0ANDROID_28373244';
  OAUTH_REDIRECT = 'immedia-blink://applinks.blink.com/signin/callback';

Var
  BA : TAcct;                          { copie du compte en cours }
  BAIx : LongInt;
  PendAcct : LongInt;                  { connexion en attente du code }
  PendCsrf : TTok;
  PendVer : String[80];
  BErr : String;

Function TrimSlash(Const S : String) : String;
Var T : String;
Begin
  T := S;
  While (Length(T) > 0) And (T[Length(T)] = '/') Do Delete(T, Length(T), 1);
  TrimSlash := T;
End;

Function BOauth : String;
Begin
  If BA.Server <> '' Then BOauth := TrimSlash(BA.Server) Else BOauth := 'https://api.oauth.blink.com';
End;

Function BRest : String;
Begin
  If BA.Server <> '' Then BRest := TrimSlash(BA.Server)
  Else If BA.Region <> '' Then BRest := 'https://rest-' + BA.Region + '.immedia-semi.com'
  Else BRest := 'https://rest-prod.immedia-semi.com';
End;

Procedure BufForm(Var B : TBuf; Const K, V : String);
Begin
  If B.N > 0 Then BufStr(B, '&');
  BufStr(B, K + '=' + UrlEnc(V));
End;

Procedure BufFormTok(Var B : TBuf; Const K : String; Var T : TTok);
Begin
  If B.N > 0 Then BufStr(B, '&');
  BufStr(B, K + '=');
  BufUrlTok(B, T);
End;

Procedure HdrBearer(Var H : TBuf);
Begin
  BufStr(H, 'Authorization: Bearer ');
  BufTok(H, BA.TokA);
  BufStr(H, #13#10);
End;

{ demande vers l'hote OAuth ; Path et Body sont des tampons }
Function BOauthDo(Const Method : String; Var Path, Hdr, Body : TBuf) : LongInt;
Var U : TUrl;
Begin
  UrlParse(BOauth + '/', U);
  UseCookies := True;
  BOauthDo := HttpDo(Method, U, Path, Hdr, Body.P, Body.N, 0, 25000);
  UseCookies := False;
End;

{ jetons de la reponse de /oauth/token }
Function BTakeTokens : Boolean;
Var Rt, E : LongInt; T : TTok;
Begin
  BTakeTokens := False;
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  If Rt < 0 Then Begin BErr := 'r'#130'ponse des jetons illisible'; Exit; End;
  JTokK(WJ, Rt, 'access_token', T);
  If T.N = 0 Then Begin BErr := 'aucun access_token dans la r'#130'ponse'; Exit; End;
  BA.TokA := T;
  JTokK(WJ, Rt, 'refresh_token', T);
  If T.N > 0 Then BA.TokR := T;
  E := JIntK(WJ, Rt, 'expires_in', 3600);
  If (E < 60) Or (E > 10000000) Then E := 3600;
  BA.Expire := NowSec + E;
  FillChar(T, SizeOf(T), 0);
  FillChar(RspBody.P^[0], RspBody.N, 0);
  BTakeTokens := True;
End;

{ region (tier) et numero de compte : /api/v1/users/tier_info }
Function BTier : Boolean;
Var H : TBuf; U : TUrl; P, E : TBuf; Rt : LongInt; Base : String;
Begin
  BTier := False;
  BufInit(H); BufInit(P); BufInit(E);
  If BA.Server <> '' Then Base := TrimSlash(BA.Server) Else Base := 'https://rest-prod.immedia-semi.com';
  UrlParse(Base + '/api/v1/users/tier_info', U);
  BufStr(P, U.Path);
  BufStr(H, 'Content-Type: application/x-www-form-urlencoded'#13#10'User-Agent: ' + UA_APP + #13#10);
  HdrBearer(H);
  Rt := HttpDo('GET', U, P, H, Nil, 0, 0, 20000);
  FillChar(H.P^[0], H.N, 0);
  BufFree(H); BufFree(P); BufFree(E);
  If Rt <> 200 Then Begin BErr := 'tier_info : r'#130'ponse ' + IStr(Rt); Exit; End;
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  BA.Region := JAsc(WJ, Rt, 'tier');
  BA.AcctId := JAsc(WJ, Rt, 'account_id');
  If (BA.Region = '') Or (BA.AcctId = '') Then Begin BErr := 'tier_info incomplet'; Exit; End;
  BTier := True;
End;

{ recopie les jetons dans le compte (sous le verrou) }
Procedure BStore;
Begin
  Lock;
  If (BAIx >= 0) And (BAIx < MaxAcct) And Acc[BAIx].Used And (Acc[BAIx].HwId = BA.HwId) Then
  Begin
    Acc[BAIx].TokA := BA.TokA; Acc[BAIx].TokR := BA.TokR; Acc[BAIx].Expire := BA.Expire;
    Acc[BAIx].Region := BA.Region; Acc[BAIx].AcctId := BA.AcctId;
  End;
  Unlock;
End;

{ renouvellement du jeton (grant_type=refresh_token) }
Function BRefresh : Boolean;
Var P, H, B : TBuf; Rc : LongInt;
Begin
  BRefresh := False;
  If BA.TokR.N = 0 Then Begin BErr := 'non connect'#130; Exit; End;
  BufInit(P); BufInit(H); BufInit(B);
  BufStr(P, '/oauth/token');
  BufStr(H, 'User-Agent: ' + UA_TOKEN + #13#10'Content-Type: application/x-www-form-urlencoded'#13#10'Accept: */*'#13#10);
  BufForm(B, 'grant_type', 'refresh_token');
  BufFormTok(B, 'refresh_token', BA.TokR);
  BufForm(B, 'client_id', 'ios');
  BufForm(B, 'scope', 'client');
  BufForm(B, 'hardware_id', BA.HwId);
  WStat('Blink : renouvellement du jeton...');
  Rc := BOauthDo('POST', P, H, B);
  FillChar(B.P^[0], B.N, 0);
  BufFree(P); BufFree(H); BufFree(B);
  If Rc <> 200 Then
  Begin
    If Rc = 401 Then BErr := 'jeton refus'#130' : reconnectez le compte' Else BErr := 'renouvellement : r'#130'ponse ' + IStr(Rc);
    Exit;
  End;
  If Not BTakeTokens Then Exit;
  If (BA.Region = '') Or (BA.AcctId = '') Then If Not BTier Then Exit;
  BStore;
  BRefresh := True;
End;

{ jeton valide (renouvele 60 s avant l'expiration) }
Function BEnsure(Var Changed : Boolean) : Boolean;
Begin
  BEnsure := False;
  Changed := False;
  If BA.TokA.N = 0 Then
  Begin
    If BA.TokR.N = 0 Then Begin BErr := 'compte non connect'#130; Exit; End;
    If Not BRefresh Then Exit;
    Changed := True;
  End
  Else If BA.Expire - NowSec < 60 Then
  Begin
    If Not BRefresh Then Exit;
    Changed := True;
  End
  Else If (BA.Region = '') Or (BA.AcctId = '') Then
  Begin
    If Not BTier Then Exit;
    BStore;
    Changed := True;
  End;
  BEnsure := True;
End;

{ appel de l'API REST (Bearer, JSON) ; un refus 401 renouvelle le jeton et
  recommence une fois ; OutH : corps vers un fichier }
Function BApi(Const Method, Path, Body : String; OutH : LongInt; Var Changed : Boolean) : LongInt;
Var U : TUrl; P, H : TBuf; Rc, Try_ : LongInt; T : String;
Begin
  BApi := -1;
  If Not BEnsure(Changed) Then Exit;
  For Try_ := 1 To 2 Do
  Begin
    BufInit(P); BufInit(H);
    UrlParse(BRest + '/', U);
    BufStr(P, Path);
    HdrBearer(H);
    BufStr(H, 'Content-Type: application/json'#13#10'User-Agent: ' + UA_APP + #13#10);
    T := Body;
    If T <> '' Then Rc := HttpDo(Method, U, P, H, @T[1], Length(T), OutH, 30000)
    Else Rc := HttpDo(Method, U, P, H, Nil, 0, OutH, 30000);
    FillChar(H.P^[0], H.N, 0);
    BufFree(P); BufFree(H);
    If (Rc <> 401) Or (Try_ = 2) Or (OutH <> 0) Then Break;
    If Not BRefresh Then Begin Rc := 401; Break; End;
    Changed := True;
  End;
  If Rc = 401 Then BErr := 'acc'#138's refus'#130' (401) : reconnectez le compte'
  Else If Rc < 0 Then BErr := NetErr
  Else If (Rc < 200) Or (Rc >= 300) Then BErr := 'r'#130'ponse ' + IStr(Rc);
  BApi := Rc;
End;

{ etapes 6 a 8 : code d'autorisation, jetons, region }
Function BFinish : Boolean;
Var P, H, B : TBuf; Rc : LongInt; Code : TTok;
Begin
  BFinish := False;
  BufInit(P); BufInit(H); BufInit(B);
  WStat('Blink : code d''autorisation...');
  BufStr(P, '/oauth/v2/authorize');
  BufStr(H, 'User-Agent: ' + UA_OAUTH + #13#10'Accept: */*'#13#10'Referer: ' + BOauth + '/oauth/v2/signin'#13#10);
  Rc := BOauthDo('GET', P, H, B);
  If (Rc < 300) Or (Rc > 308) Or Not LocationParam('code', Code) Then
  Begin
    BErr := 'pas de code d''autorisation (r'#130'ponse ' + IStr(Rc) + ')';
    BufFree(P); BufFree(H); BufFree(B);
    Exit;
  End;
  WStat('Blink : '#130'change du code contre les jetons...');
  P.N := 0; H.N := 0; B.N := 0;
  BufStr(P, '/oauth/token');
  BufStr(H, 'User-Agent: ' + UA_TOKEN + #13#10'Content-Type: application/x-www-form-urlencoded'#13#10'Accept: */*'#13#10);
  BufForm(B, 'app_brand', 'blink');
  BufForm(B, 'client_id', 'ios');
  BufFormTok(B, 'code', Code);
  BufForm(B, 'code_verifier', PendVer);
  BufForm(B, 'grant_type', 'authorization_code');
  BufForm(B, 'hardware_id', BA.HwId);
  BufForm(B, 'redirect_uri', OAUTH_REDIRECT);
  BufForm(B, 'scope', 'client');
  Rc := BOauthDo('POST', P, H, B);
  FillChar(B.P^[0], B.N, 0);
  FillChar(Code, SizeOf(Code), 0);
  BufFree(P); BufFree(H); BufFree(B);
  If Rc <> 200 Then Begin BErr := 'jetons refus'#130's (r'#130'ponse ' + IStr(Rc) + ')'; Exit; End;
  If Not BTakeTokens Then Exit;
  WStat('Blink : r'#130'gion du compte (tier_info)...');
  BA.Region := ''; BA.AcctId := '';
  If Not BTier Then Exit;
  BStore;
  PendAcct := -1;
  TokClear(PendCsrf);
  PendVer := '';
  CookiesClear;
  BFinish := True;
End;

{ connexion (etapes 1 a 5) ; rend 1 connecte, 2 code demande, 0 echec }
Function BLogin(Const Email : String; Var Pass : String) : LongInt;
Var P, H, B : TBuf; Rc, Rt, I, K : LongInt; Ch : String; Ok : Boolean;
Begin
  BLogin := 0;
  CookiesClear;
  PendAcct := -1;
  PendVer := PkceVerifier;
  Ch := PkceChallenge(PendVer);
  BufInit(P); BufInit(H); BufInit(B);
  { 1-2. demande d'autorisation (PKCE S256) }
  WStat('Blink : demande d''autorisation (PKCE)...');
  BufStr(P, '/oauth/v2/authorize?');
  BufForm(B, 'app_brand', 'blink');
  BufForm(B, 'app_version', '50.1');
  BufForm(B, 'client_id', 'ios');
  BufForm(B, 'code_challenge', Ch);
  BufForm(B, 'code_challenge_method', 'S256');
  BufForm(B, 'device_brand', 'Apple');
  BufForm(B, 'device_model', 'iPhone16,1');
  BufForm(B, 'device_os_version', '26.1');
  BufForm(B, 'hardware_id', BA.HwId);
  BufForm(B, 'redirect_uri', OAUTH_REDIRECT);
  BufForm(B, 'response_type', 'code');
  BufForm(B, 'scope', 'client');
  BufAdd(P, B.P, B.N);
  B.N := 0;
  BufStr(H, 'User-Agent: ' + UA_OAUTH + #13#10'Accept: text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8'#13#10);
  BufStr(H, 'Accept-Language: en-US,en;q=0.9'#13#10);
  Rc := BOauthDo('GET', P, H, B);
  If (Rc <> 200) And ((Rc < 300) Or (Rc > 308)) Then
  Begin
    If Rc < 0 Then BErr := NetErr Else BErr := 'autorisation refus'#130'e (r'#130'ponse ' + IStr(Rc) + ')';
    BufFree(P); BufFree(H); BufFree(B); Exit;
  End;
  { 3. page de connexion : jeton CSRF (script id="oauth-args") }
  WStat('Blink : page de connexion...');
  P.N := 0;
  BufStr(P, '/oauth/v2/signin');
  Rc := BOauthDo('GET', P, H, B);
  TokClear(PendCsrf);
  If Rc = 200 Then
  Begin
    I := 0; Ok := False;
    While (I + 10 < RspBody.N) And Not Ok Do
    Begin
      If (RspBody.P^[I] = Ord('o')) And (RspBody.P^[I + 1] = Ord('a')) And (RspBody.P^[I + 5] = Ord('-')) And
         (RspBody.P^[I + 6] = Ord('a')) And (RspBody.P^[I + 9] = Ord('s')) Then Ok := True
      Else Inc(I);
    End;
    { "csrf-token" : "valeur" }
    While (I + 12 < RspBody.N) And (PendCsrf.N = 0) Do
    Begin
      If (RspBody.P^[I] = 34) And (RspBody.P^[I + 1] = Ord('c')) And (RspBody.P^[I + 2] = Ord('s')) And
         (RspBody.P^[I + 3] = Ord('r')) And (RspBody.P^[I + 4] = Ord('f')) And (RspBody.P^[I + 5] = Ord('-')) And
         (RspBody.P^[I + 11] = 34) Then
      Begin
        K := I + 12;
        While (K < RspBody.N) And (RspBody.P^[K] <> 34) Do Inc(K);
        Inc(K);
        While (K < RspBody.N) And (RspBody.P^[K] <> 34) And (PendCsrf.N < 512) Do
        Begin
          PendCsrf.B[PendCsrf.N] := RspBody.P^[K]; Inc(PendCsrf.N); Inc(K);
        End;
        Break;
      End;
      Inc(I);
    End;
  End;
  If PendCsrf.N = 0 Then
  Begin
    BErr := 'jeton CSRF introuvable (r'#130'ponse ' + IStr(Rc) + ')';
    BufFree(P); BufFree(H); BufFree(B); Exit;
  End;
  { 4. courriel et mot de passe }
  WStat('Blink : connexion du compte...');
  P.N := 0; H.N := 0; B.N := 0;
  BufStr(P, '/oauth/v2/signin');
  BufStr(H, 'User-Agent: ' + UA_OAUTH + #13#10'Accept: */*'#13#10'Content-Type: application/x-www-form-urlencoded'#13#10);
  BufStr(H, 'Origin: ' + BOauth + #13#10'Referer: ' + BOauth + '/oauth/v2/signin'#13#10);
  BufForm(B, 'username', Email);
  BufForm(B, 'password', Pass);
  BufFormTok(B, 'csrf-token', PendCsrf);
  FillChar(Pass, SizeOf(Pass), 0);
  Rc := BOauthDo('POST', P, H, B);
  FillChar(B.P^[0], B.N, 0);
  BufFree(P); BufFree(H); BufFree(B);
  If Rc = 412 Then Begin PendAcct := BAIx; BLogin := 2; Exit; End;
  If Rc = 202 Then
  Begin
    Rt := JParse(WJ, RspBody.P, RspBody.N);
    If (JGet(WJ, Rt, 'tsv_state') >= 0) Or (JGet(WJ, Rt, 'tsv_methods') >= 0) Or (JGet(WJ, Rt, 'next_time_in_secs') >= 0) Then
    Begin
      PendAcct := BAIx; BLogin := 2; Exit;
    End;
  End;
  If (Rc >= 300) And (Rc <= 308) Then
  Begin
    If BFinish Then BLogin := 1;
    Exit;
  End;
  If (Rc = 401) Or (Rc = 400) Or (Rc = 403) Then BErr := 'courriel ou mot de passe refus'#130' (r'#130'ponse ' + IStr(Rc) + ')'
  Else If Rc < 0 Then BErr := NetErr
  Else BErr := 'connexion refus'#130'e (r'#130'ponse ' + IStr(Rc) + ')';
End;

{ etape 5 : code de verification (courriel ou SMS) }
Function B2fa(Var Code : String) : Boolean;
Var P, H, B : TBuf; Rc, Rt : LongInt;
Begin
  B2fa := False;
  If PendAcct <> BAIx Then Begin BErr := 'aucune connexion en attente : recommencez'; Exit; End;
  BufInit(P); BufInit(H); BufInit(B);
  WStat('Blink : v'#130'rification du code...');
  BufStr(P, '/oauth/v2/2fa/verify');
  BufStr(H, 'User-Agent: ' + UA_OAUTH + #13#10'Accept: */*'#13#10'Content-Type: application/x-www-form-urlencoded'#13#10);
  BufStr(H, 'Origin: ' + BOauth + #13#10'Referer: ' + BOauth + '/oauth/v2/signin'#13#10);
  BufForm(B, '2fa_code', TrimS(Code));
  BufFormTok(B, 'csrf-token', PendCsrf);
  BufForm(B, 'remember_me', 'false');
  FillChar(Code, SizeOf(Code), 0);
  Rc := BOauthDo('POST', P, H, B);
  FillChar(B.P^[0], B.N, 0);
  BufFree(P); BufFree(H); BufFree(B);
  If Rc = 201 Then
  Begin
    Rt := JParse(WJ, RspBody.P, RspBody.N);
    If JAsc(WJ, Rt, 'status') = 'auth-completed' Then
    Begin
      B2fa := BFinish;
      Exit;
    End;
  End;
  BErr := 'code refus'#130' (r'#130'ponse ' + IStr(Rc) + ')';
End;

{ attend la fin d'une commande (armement, apercu...) : id et network_id }
Procedure BWaitCommand(Var Changed : Boolean);
Var Rt, K, Rc : LongInt; Id, Nid : String;
Begin
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  Id := JAsc(WJ, Rt, 'id');
  Nid := JAsc(WJ, Rt, 'network_id');
  If (Id = '') Or (Nid = '') Then Exit;
  For K := 1 To 30 Do
  Begin
    If WkQuit Then Exit;
    Dummy0 := DosSleep(1000);
    Rc := BApi('GET', '/network/' + Nid + '/command/' + Id, '', 0, Changed);
    If Rc <> 200 Then Exit;
    Rt := JParse(WJ, RspBody.P, RspBody.N);
    If JBoolK(WJ, Rt, 'complete', False) Then Exit;
    If (JIntK(WJ, Rt, 'status_code', 908) <> 908) And (JIntK(WJ, Rt, 'status_code', 908) <> 0) Then Exit;
  End;
End;

{ chemin d'une action sur une camera (forme selon le genre) }
Function BCamPath(Var J : TJob; Const Act : String) : String;
Begin
  Case J.I2 Of
    BK_MINI : BCamPath := '/api/v1/accounts/' + BA.AcctId + '/networks/' + J.S2 + '/owls/' + J.S3 + '/' + Act;
    BK_DOORBELL : BCamPath := '/api/v1/accounts/' + BA.AcctId + '/networks/' + J.S2 + '/doorbells/' + J.S3 + '/' + Act;
  Else
    BCamPath := '/network/' + J.S2 + '/camera/' + J.S3 + '/' + Act;
  End;
End;

{ ne garde que le chemin d'une adresse de media (jamais un autre hote) }
Function StripHost(Const S : String) : String;
Var T : String; P : LongInt;
Begin
  T := S;
  If (LoS(Copy(T, 1, 7)) = 'http://') Or (LoS(Copy(T, 1, 8)) = 'https://') Or (Copy(T, 1, 2) = '//') Then
  Begin
    P := Pos('//', T);
    Delete(T, 1, P + 1);
    P := Pos('/', T);
    If P > 0 Then T := Copy(T, P, 255) Else T := '';
  End;
  If (T <> '') And (T[1] <> '/') Then T := '';
  StripHost := T;
End;

Function NoBar(Const S : String) : String;
Var T : String; K : LongInt;
Begin
  T := S;
  For K := 1 To Length(T) Do If (T[K] = '|') Or (T[K] < ' ') Then T[K] := '/';
  NoBar := T;
End;

{ liste des clips (POST /api/v4/accounts/<a>/media, pages) -> lignes
  id|instant|camera|nom|source|media|vignette|vu|duree }
Function BMedia(Var Out_ : TBuf; Var Changed : Boolean) : Boolean;
Var Rc, Rt, M, E, Pg, N : LongInt; Key, Path, Mu : String;
Begin
  BMedia := False;
  Key := '';
  N := 0;
  For Pg := 1 To 5 Do
  Begin
    Path := '/api/v4/accounts/' + BA.AcctId + '/media?start_time=' + UrlEnc(IsoOf(NowSec - 60 * 86400));
    If Key <> '' Then Path := Path + '&pagination_key=' + UrlEnc(Key);
    Rc := BApi('POST', Path, '', 0, Changed);
    If Rc <> 200 Then Begin If Pg = 1 Then Exit; Break; End;
    Rt := JParse(WJ, RspBody.P, RspBody.N);
    M := JGet(WJ, Rt, 'media');
    If JKind(WJ, M) <> JK_ARR Then Break;
    E := JFirst(WJ, M);
    While E >= 0 Do
    Begin
      Mu := StripHost(JAsc(WJ, E, 'media'));
      If (Mu <> '') And Not JBoolK(WJ, E, 'deleted', False) And (N < MaxClip) Then
      Begin
        BufStr(Out_, NoBar(JAsc(WJ, E, 'id')) + '|' + NoBar(JAsc(WJ, E, 'created_at')) + '|' +
          NoBar(JAsc(WJ, E, 'device_id')) + '|');
        BufStr(Out_, NoBar(JStrK(WJ, E, 'device_name')) + '|' + NoBar(JAsc(WJ, E, 'source')) + '|');
        BufStr(Out_, NoBar(Mu) + '|');
        BufStr(Out_, NoBar(StripHost(JAsc(WJ, E, 'thumbnail'))) + '|' + IStr(Ord(JBoolK(WJ, E, 'watched', False))) + '|' +
          IStr(JIntK(WJ, E, 'duration', 0)) + #10);
        Inc(N);
      End;
      E := JNext(WJ, E);
    End;
    Key := JAsc(WJ, Rt, 'pagination_key');
    If (Key = '') Or (Key = 'null') Then Break;
  End;
  BMedia := True;
End;

Procedure BPostTokens(Var J : TJob);
Var R : TRes;
Begin
  ResInit(R, J);
  R.Kind := J_BTOKENS; R.Ok := True;
  ResPost(R);
End;

{ execute une demande Blink }
Procedure RunBlink(Var J : TJob);
Var R : TRes; Rc, H : LongInt; Changed : Boolean; Pw : String;
Begin
  ResInit(R, J);
  BErr := '';
  Changed := False;
  Lock;
  BA := Acc[J.Acct];
  BAIx := J.Acct;
  Unlock;
  If Not BA.Used Then Exit;
  Case J.Kind Of
    J_BLOGIN :
      Begin
        Pw := J.S1;
        FillChar(J.S1, SizeOf(J.S1), 0);
        Rc := BLogin(BA.Email, Pw);
        FillChar(Pw, SizeOf(Pw), 0);
        R.I1 := Rc;
        R.Ok := Rc > 0;
        If Rc = 2 Then R.Msg := 'Code de v'#130'rification demand'#130
        Else If Rc = 1 Then R.Msg := 'Connect'#130
        Else R.Msg := BErr;
      End;
    J_B2FA :
      Begin
        Pw := J.S1;
        FillChar(J.S1, SizeOf(J.S1), 0);
        R.Ok := B2fa(Pw);
        FillChar(Pw, SizeOf(Pw), 0);
        If R.Ok Then R.Msg := 'Connect'#130 Else R.Msg := BErr;
      End;
    J_BHOME, J_BSNAP, J_BARM, J_BMOTION :
      Begin
        Rc := 200;
        WStat('Blink : ' + BA.Name + '...');
        If J.Kind = J_BSNAP Then
        Begin
          Rc := BApi('POST', BCamPath(J, 'thumbnail'), '', 0, Changed);
          If (Rc >= 200) And (Rc < 300) Then BWaitCommand(Changed);
          R.Msg := 'Nouvel aper'#135'u : ' + J.S4;
        End
        Else If J.Kind = J_BARM Then
        Begin
          If J.I1 = 1 Then Rc := BApi('POST', '/api/v1/accounts/' + BA.AcctId + '/networks/' + J.S2 + '/state/arm', '', 0, Changed)
          Else Rc := BApi('POST', '/api/v1/accounts/' + BA.AcctId + '/networks/' + J.S2 + '/state/disarm', '', 0, Changed);
          If (Rc >= 200) And (Rc < 300) Then BWaitCommand(Changed);
          If J.I1 = 1 Then R.Msg := 'Syst'#138'me arm'#130' : ' + J.S4 Else R.Msg := 'Syst'#138'me d'#130'sarm'#130' : ' + J.S4;
        End
        Else If J.Kind = J_BMOTION Then
        Begin
          If J.I2 = BK_MINI Then
          Begin
            If J.I1 = 1 Then Rc := BApi('POST', BCamPath(J, 'config'), '{"enabled":true}', 0, Changed)
            Else Rc := BApi('POST', BCamPath(J, 'config'), '{"enabled":false}', 0, Changed);
          End
          Else If J.I1 = 1 Then Rc := BApi('POST', BCamPath(J, 'enable'), '', 0, Changed)
          Else Rc := BApi('POST', BCamPath(J, 'disable'), '', 0, Changed);
          If (Rc >= 200) And (Rc < 300) Then BWaitCommand(Changed);
          If J.I1 = 1 Then R.Msg := 'D'#130'tection de mouvement activ'#130'e : ' + J.S4
          Else R.Msg := 'D'#130'tection de mouvement d'#130'sactiv'#130'e : ' + J.S4;
        End;
        If (Rc >= 200) And (Rc < 300) Then
        Begin
          Rc := BApi('GET', '/api/v3/accounts/' + BA.AcctId + '/homescreen', '', 0, Changed);
          If Rc = 200 Then
          Begin
            BufAdd(R.Body, RspBody.P, RspBody.N);
            R.Ok := True;
            R.Kind := J_BHOME;
            R.I1 := J.Kind;
          End;
        End;
        If Not R.Ok Then R.Msg := BErr;
      End;
    J_BTHUMB, J_BCLIPTHUMB :
      Begin
        Rc := BApi('GET', J.S1, '', 0, Changed);
        If Rc = 200 Then
        Begin
          Rc := DecodeJpeg(RspBody.P, RspBody.N, R.Img);
          R.Ok := Rc = 0;
          If Not R.Ok Then R.Msg := JpgErrText(Rc);
          R.S1 := J.S1;
        End
        Else R.Msg := BErr;
      End;
    J_BMEDIA :
      Begin
        WStat('Blink : liste des clips...');
        R.Ok := BMedia(R.Body, Changed);
        If Not R.Ok Then R.Msg := BErr;
      End;
    J_BCLIP :
      Begin
        WStat('Blink : t'#130'l'#130'chargement du clip...');
        H := FOpenW(J.S2);
        If H = 0 Then R.Msg := 'impossible de cr'#130'er ' + J.S2
        Else
        Begin
          Rc := BApi('GET', J.S1, '', H, Changed);
          Dummy0 := DosClose(H);
          R.Ok := Rc = 200;
          If R.Ok Then R.S1 := J.S2
          Else
          Begin
            R.Msg := BErr;
            Dummy0 := Ord(FDelete(J.S2));
          End;
        End;
      End;
  End;
  If Changed Then BPostTokens(J);
  R.Http := RspCode;
  WStat('');
  ResPost(R);
End;

{ ==================================================================== }
{ Cameras IP : Reolink, Tapo (ONVIF), Amcrest/Dahua, Axis, generique    }
{ ==================================================================== }

Var
  WkDig : Array[0..MaxIpCam - 1] Of TDigest;
  WkRlTok : Array[0..MaxIpCam - 1] Of String[80];
  WkRlExp : Array[0..MaxIpCam - 1] Of LongInt;
  WkOnvSnap : Array[0..MaxIpCam - 1] Of String[220];
  IpErr : String;

Function IpBase(Var C : TIpCam) : String;
Var S : String;
Begin
  If C.Proto = 1 Then S := 'https://' Else S := 'http://';
  S := S + C.Host;
  If ((C.Proto = 1) And (C.Port <> 443) And (C.Port > 0)) Or ((C.Proto <> 1) And (C.Port <> 80) And (C.Port > 0)) Then
    S := S + ':' + IStr(C.Port);
  IpBase := S;
End;

{ adresse RTSP (sans compte : l'authentification se fait par RTSP) }
Function RtspOf(Var C : TIpCam) : String;
Var S, H : String;
Begin
  H := 'rtsp://' + C.Host;
  If (C.RtspPort > 0) And (C.RtspPort <> 554) Then H := H + ':' + IStr(C.RtspPort);
  Case C.Brand Of
    BR_REOLINK :
      If C.Stream = 0 Then S := H + '/h264Preview_' + Two(MaxL(1, C.Chan)) + '_main'
      Else S := H + '/h264Preview_' + Two(MaxL(1, C.Chan)) + '_sub';
    BR_TAPO :
      If C.Stream = 0 Then S := H + '/stream1' Else S := H + '/stream2';
    BR_AMCREST : S := H + '/cam/realmonitor?channel=' + IStr(MaxL(1, C.Chan)) + '&subtype=' + IStr(C.Stream);
    BR_AXIS :
      If C.Chan > 1 Then S := H + '/axis-media/media.amp?camera=' + IStr(C.Chan) Else S := H + '/axis-media/media.amp';
  Else
    S := C.RtspUrl;
  End;
  RtspOf := S;
End;

{ adresse du flux MJPEG ('' si la camera n'en a pas) }
Function MjpegOf(Var C : TIpCam) : String;
Begin
  Case C.Brand Of
    BR_AMCREST : MjpegOf := IpBase(C) + '/cgi-bin/mjpg/video.cgi?channel=' + IStr(MaxL(1, C.Chan)) + '&subtype=1';
    BR_AXIS :
      If C.Chan > 1 Then MjpegOf := IpBase(C) + '/axis-cgi/mjpg/video.cgi?camera=' + IStr(C.Chan)
      Else MjpegOf := IpBase(C) + '/axis-cgi/mjpg/video.cgi';
    BR_GENERIC : MjpegOf := C.MjpegUrl;
  Else
    MjpegOf := '';
  End;
End;

{ adresse de l'image fixe ('' : calculee a la demande, Reolink et ONVIF) }
Function SnapOf(Var C : TIpCam) : String;
Begin
  Case C.Brand Of
    BR_AMCREST : SnapOf := IpBase(C) + '/cgi-bin/snapshot.cgi?channel=' + IStr(MaxL(1, C.Chan));
    BR_AXIS :
      If C.Chan > 1 Then SnapOf := IpBase(C) + '/axis-cgi/jpg/image.cgi?camera=' + IStr(C.Chan)
      Else SnapOf := IpBase(C) + '/axis-cgi/jpg/image.cgi';
    BR_GENERIC : SnapOf := C.SnapUrl;
  Else
    SnapOf := '';
  End;
End;

{ mode effectif de la vue en direct }
Function LiveModeOf(Var C : TIpCam) : LongInt;
Begin
  If C.Live = LV_SNAP Then LiveModeOf := LV_SNAP
  Else If C.Live = LV_MJPEG Then LiveModeOf := LV_MJPEG
  Else If MjpegOf(C) <> '' Then LiveModeOf := LV_MJPEG
  Else LiveModeOf := LV_SNAP;
End;

{ demande avec l'authentification de la camera (Basic ou Digest, apres un
  premier refus 401) ; Url complete }
Function IpReq(Var C : TIpCam; Ix : LongInt; Const Method, Url : String; Var Body : TBuf;
               Const CType : String; OutH : LongInt) : LongInt;
Var U : TUrl; P, H : TBuf; Rc, Try_ : LongInt;
Begin
  UrlParse(Url, U);
  Rc := -1;
  For Try_ := 1 To 2 Do
  Begin
    BufInit(P); BufInit(H);
    BufStr(P, U.Path);
    BufStr(H, 'User-Agent: Watchium/1.0 (OS2-Zero)'#13#10'Accept: */*'#13#10);
    If CType <> '' Then BufStr(H, 'Content-Type: ' + CType + #13#10);
    If (C.User <> '') And (Ix >= 0) Then AuthHeader(WkDig[Ix], H, Method, U.Path, C.User, C.Pass);
    Rc := HttpDo(Method, U, P, H, Body.P, Body.N, OutH, 20000);
    FillChar(H.P^[0], H.N, 0);
    BufFree(P); BufFree(H);
    If (Rc <> 401) Or (Try_ = 2) Or (C.User = '') Or (Ix < 0) Then Break;
    If Not DigestTake(WkDig[Ix]) Then Break;
  End;
  If Rc = 401 Then IpErr := 'utilisateur ou mot de passe refus'#130' (401)'
  Else If Rc < 0 Then IpErr := NetErr
  Else If (Rc < 200) Or (Rc >= 300) Then IpErr := 'r'#130'ponse ' + IStr(Rc);
  IpReq := Rc;
End;

{ ---- Reolink : API JSON ---- }

Function RlLogin(Var C : TIpCam; Ix : LongInt) : Boolean;
Var B : TBuf; Rc, Rt, E : LongInt;
Begin
  RlLogin := False;
  BufInit(B);
  BufStr(B, '[{"cmd":"Login","param":{"User":{"Version":"0","userName":"' + C.User + '","password":"');
  BufStr(B, C.Pass + '"}}}]');
  Rc := IpReq(C, -1, 'POST', IpBase(C) + '/cgi-bin/api.cgi?cmd=Login', B, 'application/json', 0);
  FillChar(B.P^[0], B.N, 0);
  BufFree(B);
  If Rc <> 200 Then Exit;
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  E := JItem(WJ, Rt, 0);
  If JIntK(WJ, E, 'code', -1) <> 0 Then
  Begin
    IpErr := 'Reolink : connexion refus'#130'e (' + JStrK(WJ, JGet(WJ, E, 'error'), 'detail') + ')';
    Exit;
  End;
  WkRlTok[Ix] := JAsc(WJ, JGet(WJ, JGet(WJ, E, 'value'), 'Token'), 'name');
  WkRlExp[Ix] := MsCount + (JIntK(WJ, JGet(WJ, JGet(WJ, E, 'value'), 'Token'), 'leaseTime', 3600) - 60) * 1000;
  RlLogin := WkRlTok[Ix] <> '';
  If WkRlTok[Ix] = '' Then IpErr := 'Reolink : pas de jeton';
End;

Function RlToken(Var C : TIpCam; Ix : LongInt) : Boolean;
Begin
  If (WkRlTok[Ix] <> '') And (MsCount < WkRlExp[Ix]) Then RlToken := True Else RlToken := RlLogin(C, Ix);
End;

{ reponse JSON d'erreur de Reolink (jeton perime : rspCode -6) }
Function RlIsTokenErr : Boolean;
Var Rt, E : LongInt;
Begin
  RlIsTokenErr := False;
  If (RspBody.N < 2) Or (RspBody.P^[0] = $FF) Then Exit;
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  E := JItem(WJ, Rt, 0);
  If E < 0 Then Exit;
  IpErr := 'Reolink : ' + JStrK(WJ, JGet(WJ, E, 'error'), 'detail');
  RlIsTokenErr := JIntK(WJ, JGet(WJ, E, 'error'), 'rspCode', 0) = -6;
End;

{ ---- ONVIF : WS-Security et GetSnapshotUri ---- }

Function WsDigest(Var Nonce : TB16; Const Created, Pass : String) : String;
Var C : TSha1; D : TB20; T : String;
Begin
  Sha1Init(C);
  Sha1Upd(C, @Nonce, 16);
  T := Created;
  Sha1Upd(C, @T[1], Length(T));
  T := Pass;
  If T <> '' Then Sha1Upd(C, @T[1], Length(T));
  Sha1Final(C, D);
  WsDigest := B64Enc(@D, 20, False);
End;

Procedure SoapEnv(Var B : TBuf; Var C : TIpCam; Const Body : String);
Var Nonce : TB16; Cr, S : String;
Begin
  RndFill(@Nonce, 16);
  S := SecText(NowSec);
  Cr := Copy(S, 1, 10) + 'T' + Copy(S, 12, 8) + 'Z';
  BufStr(B, '<?xml version="1.0" encoding="UTF-8"?><s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope">');
  If C.User <> '' Then
  Begin
    BufStr(B, '<s:Header><Security s:mustUnderstand="1" xmlns="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd">');
    BufStr(B, '<UsernameToken><Username>' + C.User + '</Username>');
    BufStr(B, '<Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordDigest">');
    BufStr(B, WsDigest(Nonce, Cr, C.Pass) + '</Password>');
    BufStr(B, '<Nonce EncodingType="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-soap-message-security-1.0#Base64Binary">');
    BufStr(B, B64Enc(@Nonce, 16, False) + '</Nonce>');
    BufStr(B, '<Created xmlns="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd">' + Cr + '</Created>');
    BufStr(B, '</UsernameToken></Security></s:Header>');
  End;
  BufStr(B, '<s:Body xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema">');
  BufStr(B, Body + '</s:Body></s:Envelope>');
End;

{ contenu du premier element de nom local Name (prefixe ignore) ; At :
  attribut voulu ('' : le texte de l'element) }
Function XmlGet(Var B : TBuf; Const Name, At : String) : String;
Var I, K, E : LongInt; Nm, S, A : String;
Begin
  XmlGet := '';
  I := 0;
  While I < B.N Do
  Begin
    If (B.P^[I] = Ord('<')) And (I + 1 < B.N) And (B.P^[I + 1] <> Ord('/')) And (B.P^[I + 1] <> Ord('?')) Then
    Begin
      K := I + 1; Nm := '';
      While (K < B.N) And Not (B.P^[K] In [32, 9, 10, 13, Ord('>'), Ord('/')]) And (Length(Nm) < 80) Do
      Begin
        If B.P^[K] = Ord(':') Then Nm := '' Else Nm := Nm + Chr(B.P^[K]);
        Inc(K);
      End;
      If Nm = Name Then
      Begin
        E := K;
        While (E < B.N) And (B.P^[E] <> Ord('>')) Do Inc(E);
        If At <> '' Then
        Begin
          S := '';
          While (K < E) And (Length(S) < 250) Do Begin S := S + Chr(B.P^[K]); Inc(K); End;
          K := Pos(At + '="', S);
          If K > 0 Then
          Begin
            A := Copy(S, K + Length(At) + 2, 255);
            K := Pos('"', A);
            If K > 0 Then A := Copy(A, 1, K - 1);
            XmlGet := A;
          End;
          Exit;
        End;
        K := E + 1; S := '';
        While (K < B.N) And (B.P^[K] <> Ord('<')) And (Length(S) < 250) Do Begin S := S + Chr(B.P^[K]); Inc(K); End;
        K := Pos('&amp;', S);
        While K > 0 Do Begin Delete(S, K + 1, 4); K := Pos('&amp;', S); End;
        XmlGet := TrimS(S);
        Exit;
      End;
    End;
    Inc(I);
  End;
End;

Function OnvifCall(Var C : TIpCam; Const Url, Body : String) : Boolean;
Var B : TBuf; Rc : LongInt;
Begin
  BufInit(B);
  SoapEnv(B, C, Body);
  Rc := IpReq(C, -1, 'POST', Url, B, 'application/soap+xml; charset=utf-8', 0);
  FillChar(B.P^[0], B.N, 0);
  BufFree(B);
  OnvifCall := Rc = 200;
  If (Rc <> 200) And (Rc > 0) Then IpErr := 'ONVIF : r'#130'ponse ' + IStr(Rc);
End;

{ adresse de l'image fixe donnee par ONVIF (GetCapabilities, GetProfiles,
  GetSnapshotUri) }
Function OnvifSnapUri(Var C : TIpCam; Ix : LongInt) : String;
Var Base, Media, Tok, Uri : String; Port : LongInt;
Begin
  OnvifSnapUri := '';
  If WkOnvSnap[Ix] <> '' Then Begin OnvifSnapUri := WkOnvSnap[Ix]; Exit; End;
  Port := C.OnvifPort;
  If Port <= 0 Then If C.Brand = BR_TAPO Then Port := 2020 Else Port := 80;
  Base := 'http://' + C.Host + ':' + IStr(Port);
  If Not OnvifCall(C, Base + '/onvif/device_service',
    '<GetCapabilities xmlns="http://www.onvif.org/ver10/device/wsdl"><Category>Media</Category></GetCapabilities>') Then Exit;
  Media := XmlGet(RspBody, 'Media', '');
  Media := XmlGet(RspBody, 'XAddr', '');
  If Pos('media', LoS(Media)) = 0 Then
  Begin
    Media := '';
    { la deuxieme XAddr est celle de Media dans la plupart des reponses }
  End;
  If Media = '' Then Media := Base + '/onvif/media_service';
  If Not OnvifCall(C, Media, '<GetProfiles xmlns="http://www.onvif.org/ver10/media/wsdl"/>') Then Exit;
  Tok := XmlGet(RspBody, 'Profiles', 'token');
  If Tok = '' Then Begin IpErr := 'ONVIF : aucun profil'; Exit; End;
  If C.Stream = 1 Then
  Begin
    { second profil (flux secondaire) s'il existe : non cherche ici }
  End;
  If Not OnvifCall(C, Media, '<GetSnapshotUri xmlns="http://www.onvif.org/ver10/media/wsdl"><ProfileToken>' + Tok +
    '</ProfileToken></GetSnapshotUri>') Then
  Begin
    IpErr := 'ONVIF : la cam'#130'ra ne donne pas d''image fixe (GetSnapshotUri)';
    Exit;
  End;
  Uri := XmlGet(RspBody, 'Uri', '');
  If Uri = '' Then Begin IpErr := 'ONVIF : aucune adresse d''image'; Exit; End;
  WkOnvSnap[Ix] := Uri;
  OnvifSnapUri := Uri;
End;

{ image fixe d'une camera IP -> R.Img ; vrai si une image a ete decodee }
Function IpSnap(Var C : TIpCam; Ix : LongInt; Var Img : TImg) : Boolean;
Var Url : String; Rc, Try_ : LongInt; B : TBuf;
Begin
  IpSnap := False;
  IpErr := '';
  BufInit(B);
  If C.Host = '' Then
    If (C.Brand <> BR_GENERIC) Or (C.SnapUrl = '') Then Begin IpErr := 'h'#147'te non indiqu'#130; Exit; End;
  Rc := -1;
  Case C.Brand Of
    BR_REOLINK :
      For Try_ := 1 To 2 Do
      Begin
        If Not RlToken(C, Ix) Then Exit;
        Url := IpBase(C) + '/cgi-bin/api.cgi?cmd=Snap&channel=' + IStr(MaxL(1, C.Chan) - 1) + '&rs=wtch' +
          IStr(MsCount And $FFFF) + '&token=' + WkRlTok[Ix];
        Rc := IpReq(C, -1, 'GET', Url, B, '', 0);
        If (Rc = 200) And (RspBody.N > 2) And (RspBody.P^[0] = $FF) Then Break;
        If (Rc = 200) And RlIsTokenErr Then WkRlTok[Ix] := '' Else Break;
      End;
    BR_TAPO :
      Begin
        Url := OnvifSnapUri(C, Ix);
        If Url = '' Then
        Begin
          If IpErr = '' Then IpErr := 'aucune image fixe';
          IpErr := IpErr + ' ; la vue se fait par RTSP (extrait de 10 s)';
          Exit;
        End;
        Rc := IpReq(C, Ix, 'GET', Url, B, '', 0);
      End;
  Else
    Begin
      Url := SnapOf(C);
      If (Url = '') And (C.OnvifPort > 0) Then Url := OnvifSnapUri(C, Ix);
      If Url = '' Then Begin If IpErr = '' Then IpErr := 'aucune adresse d''image'; Exit; End;
      Rc := IpReq(C, Ix, 'GET', Url, B, '', 0);
    End;
  End;
  If Rc <> 200 Then Exit;
  If (RspBody.N < 4) Or (RspBody.P^[0] <> $FF) Then
  Begin
    If IpErr = '' Then IpErr := 'la r'#130'ponse n''est pas une image JPEG';
    Exit;
  End;
  Rc := DecodeJpeg(RspBody.P, RspBody.N, Img);
  If Rc <> 0 Then Begin IpErr := JpgErrText(Rc); Exit; End;
  IpSnap := True;
End;

{ enregistrements Reolink de la journee (J.I1 : jours en arriere) -> lignes
  nom|instant|camera|nom|source|nom|vide|0|duree|taille }
Function RlSearch(Var C : TIpCam; Ix, Back : LongInt; Var Out_ : TBuf) : Boolean;
Var B : TBuf; Rc, Rt, E, F, Y, M, D, T0, T1, N : LongInt; S, Nm : String;
Begin
  RlSearch := False;
  If Not RlToken(C, Ix) Then Exit;
  CivilOf(NowSec Div 86400 - Back, Y, M, D);
  BufInit(B);
  S := '"year":' + IStr(Y) + ',"mon":' + IStr(M) + ',"day":' + IStr(D);
  BufStr(B, '[{"cmd":"Search","action":0,"param":{"Search":{"channel":' + IStr(MaxL(1, C.Chan) - 1) +
    ',"onlyStatus":0,"streamType":"main","StartTime":{' + S + ',"hour":0,"min":0,"sec":0},"EndTime":{' + S +
    ',"hour":23,"min":59,"sec":59}}}}]');
  Rc := IpReq(C, -1, 'POST', IpBase(C) + '/cgi-bin/api.cgi?cmd=Search&token=' + WkRlTok[Ix], B, 'application/json', 0);
  BufFree(B);
  If Rc <> 200 Then Exit;
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  E := JItem(WJ, Rt, 0);
  If JIntK(WJ, E, 'code', -1) <> 0 Then
  Begin
    IpErr := 'Reolink : recherche refus'#130'e';
    Exit;
  End;
  F := JFirst(WJ, JGet(WJ, JGet(WJ, JGet(WJ, E, 'value'), 'SearchResult'), 'File'));
  N := 0;
  While (F >= 0) And (N < MaxClip) Do
  Begin
    Nm := JAsc(WJ, F, 'name');
    E := JGet(WJ, F, 'StartTime');
    T0 := DaysFrom(JIntK(WJ, E, 'year', 1970), JIntK(WJ, E, 'mon', 1), JIntK(WJ, E, 'day', 1)) * 86400 +
      JIntK(WJ, E, 'hour', 0) * 3600 + JIntK(WJ, E, 'min', 0) * 60 + JIntK(WJ, E, 'sec', 0);
    E := JGet(WJ, F, 'EndTime');
    T1 := DaysFrom(JIntK(WJ, E, 'year', 1970), JIntK(WJ, E, 'mon', 1), JIntK(WJ, E, 'day', 1)) * 86400 +
      JIntK(WJ, E, 'hour', 0) * 3600 + JIntK(WJ, E, 'min', 0) * 60 + JIntK(WJ, E, 'sec', 0);
    If Nm <> '' Then
    Begin
      BufStr(Out_, NoBar(Nm) + '|' + IsoOf(T0) + '|' + IStr(Ix) + '|' + NoBar(C.Name) + '|enregistrement|' + NoBar(Nm) +
        '||0|' + IStr(MaxL(0, T1 - T0)) + '|' + IStr(JIntK(WJ, F, 'size', 0)) + #10);
      Inc(N);
    End;
    F := JNext(WJ, F);
  End;
  RlSearch := True;
End;

{ execute une demande pour une camera IP }
Procedure RtspRecord(Var J : TJob; Var R : TRes); Forward;

Procedure RunIp(Var J : TJob);
Var R : TRes; H, Rc, K : LongInt; B : TBuf; Ok : Boolean;
Begin
  ResInit(R, J);
  BufInit(B);
  IpErr := '';
  Case J.Kind Of
    J_IPSNAP, J_IPTEST :
      Begin
        If J.Kind = J_IPTEST Then
        Begin
          WkDig[J.Cam].Valid := False; WkRlTok[J.Cam] := ''; WkOnvSnap[J.Cam] := '';
        End;
        WStat('Image de ' + J.Ip.Name + '...');
        R.Ok := IpSnap(J.Ip, J.Cam, R.Img);
        If Not R.Ok Then R.Msg := IpErr;
      End;
    J_IPCLIPS :
      Begin
        WStat('Enregistrements de ' + J.Ip.Name + '...');
        If J.Ip.Brand = BR_REOLINK Then
        Begin
          Ok := False;
          For K := 0 To MaxL(0, MinL(6, J.I1)) Do
            If RlSearch(J.Ip, J.Cam, K, R.Body) Then Ok := True;
          R.Ok := Ok;
          If Not Ok Then R.Msg := IpErr;
        End
        Else
        Begin
          R.Ok := True;
          R.Msg := 'Liste des enregistrements offerte pour Reolink seulement';
        End;
      End;
    J_IPCLIP :
      Begin
        WStat('T'#130'l'#130'chargement de l''enregistrement...');
        If RlToken(J.Ip, J.Cam) Then
        Begin
          H := FOpenW(J.S2);
          If H = 0 Then R.Msg := 'impossible de cr'#130'er ' + J.S2
          Else
          Begin
            Rc := IpReq(J.Ip, -1, 'GET', IpBase(J.Ip) + '/cgi-bin/api.cgi?cmd=Download&source=' + UrlEnc(J.S1) +
              '&output=' + UrlEnc(J.S1) + '&token=' + WkRlTok[J.Cam], B, '', H);
            Dummy0 := DosClose(H);
            R.Ok := (Rc = 200) And (FSize(J.S2) > 1000);
            If R.Ok Then R.S1 := J.S2
            Else
            Begin
              If IpErr = '' Then IpErr := 'fichier vide';
              R.Msg := IpErr;
              Dummy0 := Ord(FDelete(J.S2));
            End;
          End;
        End
        Else R.Msg := IpErr;
      End;
    J_RTSPREC : RtspRecord(J, R);
  End;
  FillChar(J.Ip.Pass, SizeOf(J.Ip.Pass), 0);
  R.Http := RspCode;
  WStat('');
  BufFree(B);
  ResPost(R);
End;

{ ==================================================================== }
{ Vue en direct : flux MJPEG (multipart/x-mixed-replace) ou instantanes }
{ ==================================================================== }

Var
  MjOpen : Boolean;
  MjBound : String[80];
  MjFrame : TBuf;
  MjCam, MjGen : LongInt;
  LvLast : LongInt;
  LvFrames : LongInt;

Procedure MjClose;
Begin
  If MjOpen Then HClose;
  MjOpen := False;
End;

{ separateur des parties d'un en-tete multipart/x-mixed-replace }
Function BoundaryOf(Const Ct : String) : String;
Var K : LongInt; B : String;
Begin
  B := '';
  K := Pos('boundary=', LoS(Ct));
  If K > 0 Then
  Begin
    B := Copy(Ct, K + 9, 80);
    K := Pos(';', B);
    If K > 0 Then B := Copy(B, 1, K - 1);
    B := TrimS(B);
    If (Length(B) > 1) And (B[1] = '"') Then B := Copy(B, 2, Length(B) - 2);
    If Copy(B, 1, 2) = '--' Then Delete(B, 1, 2);
  End;
  BoundaryOf := B;
End;

{ ouvre le flux MJPEG de la camera (authentification apres un 401) }
Function MjStart(Var C : TIpCam; Ix : LongInt) : Boolean;
Var U : TUrl; P, H, E : TBuf; Rc, Try_ : LongInt; Ct : String;
Begin
  MjStart := False;
  MjClose;
  UrlParse(MjpegOf(C), U);
  If U.Host = '' Then Begin LvErr := 'aucune adresse de flux MJPEG'; Exit; End;
  BufInit(E);
  For Try_ := 1 To 2 Do
  Begin
    BufInit(P); BufInit(H);
    BufStr(P, U.Path);
    BufStr(H, 'User-Agent: Watchium/1.0 (OS2-Zero)'#13#10'Accept: */*'#13#10);
    If C.User <> '' Then AuthHeader(WkDig[Ix], H, 'GET', U.Path, C.User, C.Pass);
    HKeep := True;
    Rc := HttpDo('GET', U, P, H, Nil, 0, 0, 10000);
    HKeep := False;
    FillChar(H.P^[0], H.N, 0);
    BufFree(P); BufFree(H);
    If Rc = 200 Then Break;
    HClose;
    If (Rc <> 401) Or (Try_ = 2) Or (C.User = '') Or Not DigestTake(WkDig[Ix]) Then Break;
  End;
  If Rc <> 200 Then
  Begin
    If Rc = 401 Then LvErr := 'utilisateur ou mot de passe refus'#130' (401)'
    Else If Rc < 0 Then LvErr := NetErr
    Else LvErr := 'flux MJPEG : r'#130'ponse ' + IStr(Rc);
    Exit;
  End;
  Ct := HdrGet('Content-Type');
  MjBound := BoundaryOf(Ct);
  MjOpen := True;
  MjStart := True;
End;

{ lit l'image suivante du flux dans MjFrame ; faux si le flux s'arrete }
Function MjNext : Boolean;
Var Ln : TBuf; S : String; Cl, K, N, Ms : LongInt; C : Byte; InPart : Boolean;
Begin
  MjNext := False;
  BufInit(Ln);
  MjFrame.N := 0;
  Cl := -1;
  InPart := False;
  Ms := 8000;
  { en-tetes de la partie }
  Repeat
    If Not HLine(Ln, Ms) Then Begin BufFree(Ln); LvErr := 'flux interrompu (' + NetErr + ')'; Exit; End;
    S := '';
    For K := 0 To MinL(Ln.N, 200) - 1 Do S := S + Chr(Ln.P^[K]);
    If (Ln.N > 0) And (LoS(Copy(S, 1, 15)) = 'content-length:') Then Begin Cl := SInt(TrimS(Copy(S, 16, 20)), -1); InPart := True; End
    Else If (Ln.N > 0) And (LoS(Copy(S, 1, 13)) = 'content-type:') Then InPart := True
    Else If (Ln.N > 2) And (Copy(S, 1, 2) = '--') Then InPart := True
    Else If (Ln.N >= 2) And (Ln.P^[0] = $FF) And (Ln.P^[1] = $D8) Then
    Begin
      { image sans en-tete de partie : on a deja consomme une ligne }
      BufAdd(MjFrame, Ln.P, Ln.N); BufByte(MjFrame, 10);
      Break;
    End;
  Until (Ln.N = 0) And InPart;
  BufFree(Ln);
  If Cl > 0 Then
  Begin
    While MjFrame.N < Cl Do
    Begin
      If HRawP >= HRawN Then If Not HFill(Ms) Then Begin LvErr := 'flux interrompu'; Exit; End;
      N := MinL(Cl - MjFrame.N, HRawN - HRawP);
      BufAdd(MjFrame, @HRaw[HRawP], N);
      HRawP := HRawP + N;
    End;
  End
  Else
  Begin
    { jusqu'a la fin de l'image JPEG (FF D9) }
    Repeat
      If Not HByte(C, Ms) Then Begin LvErr := 'flux interrompu'; Exit; End;
      BufByte(MjFrame, C);
      If MjFrame.N > 4000000 Then Begin LvErr := 'image trop grande'; Exit; End;
    Until (MjFrame.N > 2) And (C = $D9) And (MjFrame.P^[MjFrame.N - 2] = $FF);
  End;
  MjNext := True;
End;

Function LiveWanted(Var C : TIpCam; Var Ix, Gen, Mode, Ms : LongInt) : Boolean;
Begin
  Lock;
  LiveWanted := LvOn And (LvCam >= 0);
  C := LvIp; Ix := LvCam; Gen := LvGen; Mode := LvMode; Ms := LvMs;
  Unlock;
End;

Procedure LivePost(Ix, Gen : LongInt; Var Img : TImg; Ok : Boolean; Const Msg : String);
Var R : TRes;
Begin
  FillChar(R, SizeOf(TRes), 0);
  R.Kind := J_LIVE; R.Cam := Ix; R.Gen := Gen; R.Ok := Ok; R.Msg := Msg;
  BufInit(R.Body);
  R.Img := Img;
  ImgInit(Img);
  Lock;
  LvFree := False;
  Unlock;
  ResPost(R);
End;

Function LiveCanPost : Boolean;
Begin
  Lock;
  LiveCanPost := LvFree;
  Unlock;
End;

{ un pas de la vue en direct (appele quand aucune demande n'attend) }
Procedure LiveStep;
Var C : TIpCam; Ix, Gen, Mode, Ms, Rc : LongInt; Img : TImg;
Begin
  If Not LiveWanted(C, Ix, Gen, Mode, Ms) Then
  Begin
    MjClose;
    FillChar(C.Pass, SizeOf(C.Pass), 0);
    Dummy0 := DosSleep(40);
    Exit;
  End;
  ImgInit(Img);
  If Mode = LV_MJPEG Then
  Begin
    If MjOpen And ((MjCam <> Ix) Or (MjGen <> Gen)) Then MjClose;
    If Not MjOpen Then
    Begin
      WStat('Flux MJPEG de ' + C.Name + '...');
      If Not MjStart(C, Ix) Then
      Begin
        LivePost(Ix, Gen, Img, False, LvErr);
        WStat('');
        { attend avant de recommencer }
        Ms := 0;
        While (Ms < 3000) And (JobsWaiting = 0) And Not WkQuit Do
        Begin
          Dummy0 := DosSleep(100); Ms := Ms + 100;
          If Not LiveWanted(C, Ix, Rc, Mode, Ms) Or (Rc <> Gen) Then Break;
        End;
        FillChar(C.Pass, SizeOf(C.Pass), 0);
        Exit;
      End;
      MjCam := Ix; MjGen := Gen;
      WStat('');
    End;
    If Not MjNext Then
    Begin
      MjClose;
      LivePost(Ix, Gen, Img, False, LvErr);
      Dummy0 := DosSleep(500);
    End
    Else If LiveCanPost Then
    Begin
      Rc := DecodeJpeg(MjFrame.P, MjFrame.N, Img);
      Inc(LvFrames);
      If Rc = 0 Then LivePost(Ix, Gen, Img, True, '') Else LivePost(Ix, Gen, Img, False, JpgErrText(Rc));
    End;
  End
  Else
  Begin
    MjClose;
    If (MsCount - LvLast < MaxL(200, Ms)) Or Not LiveCanPost Then
    Begin
      Dummy0 := DosSleep(40);
      FillChar(C.Pass, SizeOf(C.Pass), 0);
      Exit;
    End;
    LvLast := MsCount;
    If IpSnap(C, Ix, Img) Then LivePost(Ix, Gen, Img, True, '')
    Else LivePost(Ix, Gen, Img, False, IpErr);
  End;
  FillChar(C.Pass, SizeOf(C.Pass), 0);
End;

{ ==================================================================== }
{ RTSP (RTP sur TCP entrelace) -> fichier MP4 (H.264), lu par VIDPLAY   }
{ ==================================================================== }

Var
  RtSeq : LongInt;
  RtSession : String[100];
  RtBody : TBuf;
  RtSps, RtPps : TBuf;
  RtAu : TBuf;                         { unite d'acces en cours (AVCC) }
  RtAuKey : Boolean;
  RtAuTs : LongInt;
  RtData : TBuf;                       { echantillons (contenu de mdat) }
  RtSize, RtTs : TBuf;                 { tailles et instants (4 octets chacun) }
  RtKeys : TBuf;
  RtN : LongInt;
  RtFu : TBuf;

Procedure W32B(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, Sr(V, 24)); BufByte(B, (V Shr 16) And 255); BufByte(B, (V Shr 8) And 255); BufByte(B, V And 255);
End;

Procedure W16B(Var B : TBuf; V : LongInt);
Begin
  BufByte(B, (V Shr 8) And 255); BufByte(B, V And 255);
End;

Procedure P32B(Var B : TBuf; At, V : LongInt);
Begin
  B.P^[At] := Sr(V, 24); B.P^[At + 1] := (V Shr 16) And 255; B.P^[At + 2] := (V Shr 8) And 255; B.P^[At + 3] := V And 255;
End;

Function R32B(Var B : TBuf; At : LongInt) : LongInt;
Begin
  R32B := (B.P^[At] Shl 24) Or (B.P^[At + 1] Shl 16) Or (B.P^[At + 2] Shl 8) Or B.P^[At + 3];
End;

Function BoxOpen(Var B : TBuf; Const T : String) : LongInt;
Begin
  BoxOpen := B.N;
  W32B(B, 0);
  BufStr(B, T);
End;

Procedure BoxClose(Var B : TBuf; At : LongInt);
Begin
  P32B(B, At, B.N - At);
End;

Procedure WZeros(Var B : TBuf; N : LongInt);
Var K : LongInt;
Begin
  For K := 1 To N Do BufByte(B, 0);
End;

{ largeur et hauteur d'une SPS H.264 }
Var
  SpsBits : TBuf;
  SpsPos : LongInt;

Function SpsBit : LongInt;
Begin
  If SpsPos Shr 3 >= SpsBits.N Then Begin SpsBit := 0; Exit; End;
  SpsBit := (SpsBits.P^[SpsPos Shr 3] Shr (7 - (SpsPos And 7))) And 1;
  Inc(SpsPos);
End;

Function SpsU(N : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := 1 To N Do V := (V Shl 1) Or SpsBit;
  SpsU := V;
End;

Function SpsUe : LongInt;
Var Z : LongInt;
Begin
  Z := 0;
  While (SpsBit = 0) And (Z < 31) Do Inc(Z);
  SpsUe := (1 Shl Z) - 1 + SpsU(Z);
End;

Function SpsSe : LongInt;
Var V : LongInt;
Begin
  V := SpsUe;
  If V And 1 = 1 Then SpsSe := (V + 1) Div 2 Else SpsSe := -(V Div 2);
End;

Procedure SpsSize(Var Sps : TBuf; Var W, H : LongInt);
Var K, Prof, Cf, Poc, Mbw, Mbh, Fmo, Cl, Cr, Ct, Cb, Sz, Last, Nx : LongInt;
Begin
  W := 640; H := 480;
  If Sps.N < 4 Then Exit;
  BufInit(SpsBits);
  K := 1;
  While K < Sps.N Do
  Begin
    If (K + 2 < Sps.N) And (Sps.P^[K] = 0) And (Sps.P^[K + 1] = 0) And (Sps.P^[K + 2] = 3) Then
    Begin
      BufByte(SpsBits, 0); BufByte(SpsBits, 0); K := K + 3;
    End
    Else Begin BufByte(SpsBits, Sps.P^[K]); Inc(K); End;
  End;
  SpsPos := 0;
  Prof := SpsU(8);
  Dummy0 := SpsU(16);
  Dummy0 := SpsUe;
  Cf := 1;
  If Prof In [100, 110, 122, 244, 44, 83, 86, 118, 128, 138, 139, 134, 135] Then
  Begin
    Cf := SpsUe;
    If Cf = 3 Then Dummy0 := SpsBit;
    Dummy0 := SpsUe; Dummy0 := SpsUe; Dummy0 := SpsBit;
    If SpsBit = 1 Then
    Begin
      If Cf <> 3 Then Nx := 8 Else Nx := 12;
      For K := 0 To Nx - 1 Do
        If SpsBit = 1 Then
        Begin
          If K < 6 Then Sz := 16 Else Sz := 64;
          Last := 8; Ct := 8;
          While Sz > 0 Do
          Begin
            If Ct <> 0 Then Ct := (Last + SpsSe + 256) Mod 256;
            If Ct <> 0 Then Last := Ct;
            Dec(Sz);
          End;
        End;
    End;
  End;
  Dummy0 := SpsUe;
  Poc := SpsUe;
  If Poc = 0 Then Dummy0 := SpsUe
  Else If Poc = 1 Then
  Begin
    Dummy0 := SpsBit; Dummy0 := SpsSe; Dummy0 := SpsSe;
    Nx := SpsUe;
    For K := 1 To MinL(Nx, 255) Do Dummy0 := SpsSe;
  End;
  Dummy0 := SpsUe; Dummy0 := SpsBit;
  Mbw := SpsUe + 1; Mbh := SpsUe + 1;
  Fmo := SpsBit;
  If Fmo = 0 Then Dummy0 := SpsBit;
  Dummy0 := SpsBit;
  Cl := 0; Cr := 0; Ct := 0; Cb := 0;
  If SpsBit = 1 Then Begin Cl := SpsUe; Cr := SpsUe; Ct := SpsUe; Cb := SpsUe; End;
  W := Mbw * 16 - (Cl + Cr) * 2;
  H := (2 - Fmo) * Mbh * 16 - (Ct + Cb) * 2 * (2 - Fmo);
  If (W < 16) Or (W > 8192) Or (H < 16) Or (H > 8192) Then Begin W := 640; H := 480; End;
  BufFree(SpsBits);
End;

{ fin d'une unite d'acces : devient un echantillon }
Procedure RtFlush;
Begin
  If RtAu.N = 0 Then Exit;
  If (RtN > 0) Or RtAuKey Then
  Begin
    If (RtN = 0) And ((RtSps.N = 0) Or (RtPps.N = 0)) Then
    Begin
      RtAu.N := 0; RtAuKey := False; Exit;
    End;
    BufAdd(RtData, RtAu.P, RtAu.N);
    W32B(RtSize, RtAu.N);
    W32B(RtTs, RtAuTs);
    If RtAuKey Then W32B(RtKeys, RtN + 1);
    Inc(RtN);
  End;
  RtAu.N := 0;
  RtAuKey := False;
End;

{ une unite NAL complete }
Procedure RtNal(P : PBytes; N : LongInt);
Var T : LongInt;
Begin
  If N < 1 Then Exit;
  T := P^[0] And 31;
  If T = 7 Then Begin If RtSps.N = 0 Then BufAdd(RtSps, P, N); Exit; End;
  If T = 8 Then Begin If RtPps.N = 0 Then BufAdd(RtPps, P, N); Exit; End;
  If T = 9 Then Exit;
  If T = 5 Then RtAuKey := True;
  W32B(RtAu, N);
  BufAdd(RtAu, P, N);
End;

{ un paquet RTP (canal 0) }
Procedure RtPacket(P : PBytes; N : LongInt);
Var Cc, Hl, Ts, T, K, L, Ext : LongInt; Mk : Boolean; Hd : Byte;
Begin
  If (N < 13) Or ((P^[0] Shr 6) <> 2) Then Exit;
  Cc := P^[0] And 15;
  Hl := 12 + Cc * 4;
  If (P^[0] And 16) <> 0 Then
  Begin
    If Hl + 4 > N Then Exit;
    Ext := (P^[Hl + 2] Shl 8) Or P^[Hl + 3];
    Hl := Hl + 4 + Ext * 4;
  End;
  If (P^[0] And 32) <> 0 Then N := N - P^[N - 1];
  If Hl >= N Then Exit;
  Mk := (P^[1] And 128) <> 0;
  Ts := (P^[4] Shl 24) Or (P^[5] Shl 16) Or (P^[6] Shl 8) Or P^[7];
  If (RtAu.N > 0) And (Ts <> RtAuTs) Then RtFlush;
  RtAuTs := Ts;
  T := P^[Hl] And 31;
  If (T >= 1) And (T <= 23) Then RtNal(@P^[Hl], N - Hl)
  Else If T = 24 Then
  Begin
    K := Hl + 1;
    While K + 2 <= N Do
    Begin
      L := (P^[K] Shl 8) Or P^[K + 1];
      K := K + 2;
      If K + L > N Then Break;
      RtNal(@P^[K], L);
      K := K + L;
    End;
  End
  Else If (T = 28) And (N - Hl > 2) Then
  Begin
    Hd := P^[Hl + 1];
    If (Hd And 128) <> 0 Then
    Begin
      RtFu.N := 0;
      BufByte(RtFu, (P^[Hl] And $E0) Or (Hd And 31));
    End;
    If RtFu.N > 0 Then BufAdd(RtFu, @P^[Hl + 2], N - Hl - 2);
    If ((Hd And 64) <> 0) And (RtFu.N > 0) Then
    Begin
      RtNal(RtFu.P, RtFu.N);
      RtFu.N := 0;
    End;
  End;
  If Mk Then RtFlush;
End;

{ demande RTSP ; rend le code (corps dans RtBody) }
Function RtspReq(Var C : TIpCam; Var D : TDigest; Const Method, Url, Extra : String) : LongInt;
Var Rq : TBuf; Ln : TBuf; S : String; K, Cl, Rc, Try_ : LongInt; Ch : Byte;
Begin
  RtspReq := -1;
  BufInit(Rq); BufInit(Ln);
  For Try_ := 1 To 2 Do
  Begin
    Rq.N := 0;
    Inc(RtSeq);
    BufStr(Rq, Method + ' ' + Url + ' RTSP/1.0'#13#10'CSeq: ' + IStr(RtSeq) + #13#10'User-Agent: Watchium/1.0 (OS2-Zero)'#13#10);
    If RtSession <> '' Then BufStr(Rq, 'Session: ' + RtSession + #13#10);
    If Extra <> '' Then BufStr(Rq, Extra);
    If C.User <> '' Then AuthHeader(D, Rq, Method, Url, C.User, C.Pass);
    BufStr(Rq, #13#10);
    If Not HSendRaw(Rq.P, Rq.N) Then Break;
    FillChar(Rq.P^[0], Rq.N, 0);
    { reponse (les paquets entrelaces qui la precedent sont sautes) }
    Repeat
      If Not HByte(Ch, 8000) Then Begin BufFree(Rq); BufFree(Ln); Exit; End;
      If Ch = Ord('$') Then
      Begin
        If Not HByte(Ch, 8000) Then Exit;
        If Not HByte(Ch, 8000) Then Exit;
        Cl := Ch Shl 8;
        If Not HByte(Ch, 8000) Then Exit;
        Cl := Cl Or Ch;
        For K := 1 To Cl Do If Not HByte(Ch, 8000) Then Exit;
      End;
    Until Ch = Ord('R');
    Ln.N := 0;
    BufByte(Ln, Ord('R'));
    Repeat
      If Not HByte(Ch, 8000) Then Exit;
      If (Ch <> 10) And (Ch <> 13) Then BufByte(Ln, Ch);
    Until Ch = 10;
    S := '';
    For K := 0 To MinL(Ln.N, 60) - 1 Do S := S + Chr(Ln.P^[K]);
    Rc := SInt(Copy(S, 10, 3), -1);
    RspHdr.N := 0;
    Repeat
      If Not HLine(Ln, 8000) Then Exit;
      If Ln.N > 0 Then Begin BufAdd(RspHdr, Ln.P, Ln.N); BufByte(RspHdr, 10); End;
    Until Ln.N = 0;
    Cl := SInt(HdrGet('Content-Length'), 0);
    RtBody.N := 0;
    For K := 1 To Cl Do
    Begin
      If Not HByte(Ch, 8000) Then Break;
      BufByte(RtBody, Ch);
    End;
    WLog('RTSP ' + Method + ' ' + C.Host + ' -> ' + IStr(Rc));
    If (Rc <> 401) Or (Try_ = 2) Or (C.User = '') Or Not DigestTake(D) Then Break;
  End;
  BufFree(Rq); BufFree(Ln);
  RtspReq := Rc;
End;

{ ligne d'attribut de la description SDP (section video) }
Function SdpGet(Const Key : String) : String;
Var I, Ls : LongInt; S : String; InV : Boolean;
Begin
  SdpGet := '';
  I := 0; InV := False;
  While I < RtBody.N Do
  Begin
    Ls := I; S := '';
    While (I < RtBody.N) And (RtBody.P^[I] <> 10) Do
    Begin
      If (RtBody.P^[I] <> 13) And (Length(S) < 255) Then S := S + Chr(RtBody.P^[I]);
      Inc(I);
    End;
    Inc(I);
    If Copy(S, 1, 2) = 'm=' Then InV := Copy(S, 1, 7) = 'm=video';
    If InV And (Copy(S, 1, Length(Key)) = Key) Then Begin SdpGet := Copy(S, Length(Key) + 1, 255); Exit; End;
  End;
End;

{ ecrit le fichier MP4 (ftyp, mdat, moov) }
Function RtWriteMp4(Const Path : String) : Boolean;
Var B : TBuf; W, H, K, Dur, D, Run, RunD, Pv, Mt, Tk, Md, Mi, St, Sd, Av, At, Cnt, Hf : LongInt; Ok : Boolean;
Begin
  RtWriteMp4 := False;
  If RtN < 2 Then Exit;
  SpsSize(RtSps, W, H);
  BufInit(B);
  { ftyp }
  At := BoxOpen(B, 'ftyp'); BufStr(B, 'isom'); W32B(B, 512); BufStr(B, 'isomiso2avc1mp41'); BoxClose(B, At);
  { duree (90 kHz) : du premier au dernier echantillon, plus un intervalle }
  Dur := R32B(RtTs, (RtN - 1) * 4) - R32B(RtTs, 0);
  D := Dur Div MaxL(1, RtN - 1);
  If D <= 0 Then D := 3000;
  Dur := Dur + D;
  { mdat : en-tete puis donnees }
  W32B(B, RtData.N + 8); BufStr(B, 'mdat');
  Hf := FOpenW(Path);
  If Hf = 0 Then Begin BufFree(B); Exit; End;
  Ok := FWrite(Hf, B.P, B.N) And FWrite(Hf, RtData.P, RtData.N);
  B.N := 0;
  If Not Ok Then Begin Dummy0 := DosClose(Hf); BufFree(B); Exit; End;
  { moov }
  Mt := BoxOpen(B, 'moov');
  At := BoxOpen(B, 'mvhd'); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, 1000); W32B(B, Dur Div 90);
  W32B(B, $10000); W16B(B, $100); WZeros(B, 10);
  W32B(B, $10000); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, $10000); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, $40000000);
  WZeros(B, 24); W32B(B, 2); BoxClose(B, At);
  Tk := BoxOpen(B, 'trak');
  At := BoxOpen(B, 'tkhd'); W32B(B, 3); W32B(B, 0); W32B(B, 0); W32B(B, 1); W32B(B, 0); W32B(B, Dur Div 90);
  WZeros(B, 8); W16B(B, 0); W16B(B, 0); W16B(B, 0); W16B(B, 0);
  W32B(B, $10000); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, $10000); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, $40000000);
  W32B(B, W Shl 16); W32B(B, H Shl 16); BoxClose(B, At);
  Md := BoxOpen(B, 'mdia');
  At := BoxOpen(B, 'mdhd'); W32B(B, 0); W32B(B, 0); W32B(B, 0); W32B(B, 90000); W32B(B, Dur); W16B(B, $55C4); W16B(B, 0); BoxClose(B, At);
  At := BoxOpen(B, 'hdlr'); W32B(B, 0); W32B(B, 0); BufStr(B, 'vide'); WZeros(B, 12); BufStr(B, 'Watchium'); BufByte(B, 0); BoxClose(B, At);
  Mi := BoxOpen(B, 'minf');
  At := BoxOpen(B, 'vmhd'); W32B(B, 1); WZeros(B, 8); BoxClose(B, At);
  K := BoxOpen(B, 'dinf'); At := BoxOpen(B, 'dref'); W32B(B, 0); W32B(B, 1); W32B(B, 12); BufStr(B, 'url '); W32B(B, 1);
  BoxClose(B, At); BoxClose(B, K);
  St := BoxOpen(B, 'stbl');
  Sd := BoxOpen(B, 'stsd'); W32B(B, 0); W32B(B, 1);
  Av := BoxOpen(B, 'avc1'); WZeros(B, 6); W16B(B, 1); WZeros(B, 16); W16B(B, W); W16B(B, H);
  W32B(B, $480000); W32B(B, $480000); W32B(B, 0); W16B(B, 1);
  BufByte(B, 8); BufStr(B, 'Watchium'); WZeros(B, 23); W16B(B, 24); W16B(B, $FFFF);
  At := BoxOpen(B, 'avcC'); BufByte(B, 1); BufByte(B, RtSps.P^[1]); BufByte(B, RtSps.P^[2]); BufByte(B, RtSps.P^[3]);
  BufByte(B, $FF); BufByte(B, $E1); W16B(B, RtSps.N); BufAdd(B, RtSps.P, RtSps.N);
  BufByte(B, 1); W16B(B, RtPps.N); BufAdd(B, RtPps.P, RtPps.N); BoxClose(B, At);
  BoxClose(B, Av); BoxClose(B, Sd);
  { stts : intervalles, regroupes }
  At := BoxOpen(B, 'stts'); W32B(B, 0); Cnt := B.N; W32B(B, 0);
  K := 0; Run := 0; RunD := -1;
  For Pv := 0 To RtN - 1 Do
  Begin
    If Pv < RtN - 1 Then D := R32B(RtTs, (Pv + 1) * 4) - R32B(RtTs, Pv * 4);
    If D <= 0 Then D := 1;
    If D = RunD Then Inc(Run)
    Else
    Begin
      If Run > 0 Then Begin W32B(B, Run); W32B(B, RunD); Inc(K); End;
      Run := 1; RunD := D;
    End;
  End;
  If Run > 0 Then Begin W32B(B, Run); W32B(B, RunD); Inc(K); End;
  P32B(B, Cnt, K);
  BoxClose(B, At);
  At := BoxOpen(B, 'stss'); W32B(B, 0); W32B(B, RtKeys.N Div 4); BufAdd(B, RtKeys.P, RtKeys.N); BoxClose(B, At);
  At := BoxOpen(B, 'stsc'); W32B(B, 0); W32B(B, 1); W32B(B, 1); W32B(B, RtN); W32B(B, 1); BoxClose(B, At);
  At := BoxOpen(B, 'stsz'); W32B(B, 0); W32B(B, 0); W32B(B, RtN); BufAdd(B, RtSize.P, RtSize.N); BoxClose(B, At);
  At := BoxOpen(B, 'stco'); W32B(B, 0); W32B(B, 1); W32B(B, 32 + 8); BoxClose(B, At);
  BoxClose(B, St); BoxClose(B, Mi); BoxClose(B, Md); BoxClose(B, Tk); BoxClose(B, Mt);
  Ok := FWrite(Hf, B.P, B.N);
  Dummy0 := DosClose(Hf);
  RtWriteMp4 := Ok;
  BufFree(B);
End;

Procedure RtFreeAll;
Begin
  BufFree(RtBody); BufFree(RtSps); BufFree(RtPps); BufFree(RtAu); BufFree(RtData);
  BufFree(RtSize); BufFree(RtTs); BufFree(RtKeys); BufFree(RtFu);
End;

{ enregistre J.I1 secondes du flux RTSP de J.Ip dans le fichier J.S2 }
Procedure RtspRecord(Var J : TJob; Var R : TRes);
Var U, Ctl, Base, Sp, T : String; D : TDigest; Rc, K, L, T0, Ch, Secs, Ln : LongInt; C : Byte;
    Pk : Array[0..65535] Of Byte; Url : TUrl; Tb : Array[0..255] Of Byte;
Begin
  RtSeq := 0; RtSession := ''; RtN := 0; RtAuKey := False;
  BufInit(RtBody); BufInit(RtSps); BufInit(RtPps); BufInit(RtAu); BufInit(RtData);
  BufInit(RtSize); BufInit(RtTs); BufInit(RtKeys); BufInit(RtFu);
  FillChar(D, SizeOf(D), 0);
  U := RtspOf(J.Ip);
  If (U = '') Or (LoS(Copy(U, 1, 7)) <> 'rtsp://') Then Begin R.Msg := 'aucune adresse RTSP'; Exit; End;
  Secs := MaxL(3, MinL(60, J.I1));
  { hote et port de l'adresse }
  T := Copy(U, 8, 255);
  K := Pos('/', T);
  If K > 0 Then T := Copy(T, 1, K - 1);
  K := Pos('@', T);
  If K > 0 Then Delete(T, 1, K);
  Url.Tls := False; Url.Port := 554; Url.Path := '/';
  K := Pos(':', T);
  If K > 0 Then Begin Url.Port := SInt(Copy(T, K + 1, 6), 554); T := Copy(T, 1, K - 1); End;
  Url.Host := T;
  WStat('RTSP : connexion ' + Url.Host + '...');
  If Not HOpen(Url) Then Begin R.Msg := NetErr; RtFreeAll; Exit; End;
  Rc := RtspReq(J.Ip, D, 'DESCRIBE', U, 'Accept: application/sdp'#13#10);
  If Rc <> 200 Then
  Begin
    If Rc = 401 Then R.Msg := 'RTSP : utilisateur ou mot de passe refus'#130
    Else If Rc < 0 Then R.Msg := 'RTSP : pas de r'#130'ponse'
    Else R.Msg := 'RTSP DESCRIBE : r'#130'ponse ' + IStr(Rc);
    HClose; RtFreeAll; Exit;
  End;
  Base := HdrGet('Content-Base');
  If Base = '' Then Base := U;
  If Pos('H264', UpS(SdpGet('a=rtpmap:'))) = 0 Then
  Begin
    R.Msg := 'RTSP : le flux n''est pas en H.264 (' + SdpGet('a=rtpmap:') + ')';
    HClose; RtFreeAll; Exit;
  End;
  { SPS et PPS de la description (sprop-parameter-sets) }
  Sp := SdpGet('a=fmtp:');
  K := Pos('sprop-parameter-sets=', Sp);
  If K > 0 Then
  Begin
    Sp := Copy(Sp, K + 21, 255);
    K := Pos(';', Sp);
    If K > 0 Then Sp := Copy(Sp, 1, K - 1);
    K := Pos(',', Sp);
    If K > 0 Then
    Begin
      L := B64Dec(Copy(Sp, 1, K - 1), @Tb, 256);
      If L > 0 Then BufAdd(RtSps, @Tb, L);
      L := B64Dec(Copy(Sp, K + 1, 255), @Tb, 256);
      If L > 0 Then BufAdd(RtPps, @Tb, L);
    End;
  End;
  Ctl := SdpGet('a=control:');
  If (Ctl = '') Or (Ctl = '*') Then Ctl := Base
  Else If LoS(Copy(Ctl, 1, 7)) <> 'rtsp://' Then
  Begin
    If (Length(Base) > 0) And (Base[Length(Base)] <> '/') Then Ctl := Base + '/' + Ctl Else Ctl := Base + Ctl;
  End;
  Rc := RtspReq(J.Ip, D, 'SETUP', Ctl, 'Transport: RTP/AVP/TCP;unicast;interleaved=0-1'#13#10);
  If Rc <> 200 Then
  Begin
    R.Msg := 'RTSP SETUP : r'#130'ponse ' + IStr(Rc);
    HClose; RtFreeAll; Exit;
  End;
  RtSession := HdrGet('Session');
  K := Pos(';', RtSession);
  If K > 0 Then RtSession := Copy(RtSession, 1, K - 1);
  Rc := RtspReq(J.Ip, D, 'PLAY', Base, 'Range: npt=0.000-'#13#10);
  If Rc <> 200 Then
  Begin
    R.Msg := 'RTSP PLAY : r'#130'ponse ' + IStr(Rc);
    HClose; RtFreeAll; Exit;
  End;
  { reception }
  T0 := 0;
  WStat('RTSP : enregistrement de ' + IStr(Secs) + ' s...');
  K := MsCount;
  Repeat
    If Not HByte(C, 8000) Then Break;
    If C = Ord('$') Then
    Begin
      If Not HByte(C, 8000) Then Break;
      Ch := C;
      If Not HByte(C, 8000) Then Break;
      Ln := C Shl 8;
      If Not HByte(C, 8000) Then Break;
      Ln := Ln Or C;
      L := 0;
      While L < Ln Do
      Begin
        If HRawP >= HRawN Then If Not HFill(8000) Then Break;
        Rc := MinL(Ln - L, HRawN - HRawP);
        Move(HRaw[HRawP], Pk[L], Rc);
        HRawP := HRawP + Rc; L := L + Rc;
      End;
      If L < Ln Then Break;
      If Ch = 0 Then RtPacket(@Pk, Ln);
      If (RtN > 0) And (T0 = 0) Then T0 := MsCount;
      { avancement : temps ecoule sur la duree demandee (pas en octets) }
      Lock;
      If T0 <> 0 Then WkProgCur := MinL(MsCount - T0, Secs * 1000) Else WkProgCur := 0;
      WkProgTot := Secs * 1000;
      Unlock;
    End;
    If MsCount - K > (Secs + 15) * 1000 Then Break;
    If RtData.N > 24000000 Then Break;
  Until ((T0 <> 0) And (MsCount - T0 > Secs * 1000)) Or WkQuit Or WkAbort;
  RtFlush;
  Dummy0 := RtspReq(J.Ip, D, 'TEARDOWN', Base, '');
  HClose;
  If RtN < 2 Then
  Begin
    If RtSps.N = 0 Then R.Msg := 'RTSP : aucune image H.264 re'#135'ue (SPS manquant)'
    Else R.Msg := 'RTSP : aucune image cl'#130' re'#135'ue';
  End
  Else If RtWriteMp4(J.S2) Then
  Begin
    R.Ok := True;
    R.S1 := J.S2;
    R.I1 := RtN;
    R.Msg := 'Extrait RTSP enregistr'#130' : ' + IStr(RtN) + ' images';
  End
  Else R.Msg := 'impossible d'''#130'crire ' + J.S2;
  RtFreeAll;
End;

{ ==================================================================== }
{ Boucle du fil de travail                                              }
{ ==================================================================== }

Var
  WkTid : LongInt;

Function WkThread(P : LongInt) : LongInt;
Var J : TJob;
Begin
  WkThread := 0;
  Dummy0 := KrnTaskCtl(37, 1, 0, 0);
  WkAlive := True;
  BufInit(RspHdr); BufInit(RspBody); BufInit(MjFrame);
  HSock := -1;
  PendAcct := -1;
  While Not WkQuit Do
  Begin
    If JobPop(J) Then
    Begin
      MjClose;
      Lock; WkBusy := True; WkAbort := False; Unlock;
      If (J.Kind >= J_BLOGIN) And (J.Kind <= J_BCLIPTHUMB) Then RunBlink(J)
      Else RunIp(J);
      FillChar(J, SizeOf(J), 0);
      Lock; WkBusy := False; Unlock;
      WkProgCur := 0; WkProgTot := 0;
    End
    Else LiveStep;
  End;
  MjClose;
  HClose;
  WkAlive := False;
End;

{ ==================================================================== }
{ Interface : fenetre principale                                        }
{ ==================================================================== }

Const
  { menus }
  SM_FILE = 100; SM_ACCT = 101; SM_CAM = 102; SM_VIEW = 103; SM_CLIP = 104; SM_OPT = 105; SM_HELP = 106;
  CM_NEWACCT = 110; CM_NEWCAM = 111; CM_SAVE = 112; CM_LOGWIN = 113; CM_QUIT = 114; CM_NEWSITE = 115;
  CM_CONNECT = 120; CM_CODE = 121; CM_REFRESH = 122; CM_ARM = 123; CM_DISARM = 124; CM_ACCTPROP = 125;
  CM_ACCTDEL = 126; CM_LOGOUT = 127;
  CM_LIVE = 130; CM_SNAP = 131; CM_REC = 132; CM_MOTION = 133; CM_CAMTEST = 134; CM_CAMPROP = 135;
  CM_CAMDEL = 136; CM_CAMINFO = 137; CM_RTSPURL = 138;
  CM_MOSAIC = 140; CM_TILE0 = 141; CM_TILE1 = 142; CM_TILE2 = 143; CM_TOOLBAR = 144; CM_STATUS = 145;
  CM_EXPAND = 146; CM_COLLAPSE = 147;
  CM_CLIPS = 150; CM_PLAY = 151; CM_DOWNLOAD = 152; CM_CLIPINFO = 153;
  CM_OPTIONS = 160; CM_DEMO = 161;
  CM_HELP = 170; CM_SERVICES = 171; CM_SECURITY = 172; CM_ABOUT = 173;
  { noeuds de l'arbre }
  NK_NONE = 0; NK_ACCT = 1; NK_NET = 2; NK_BCAM = 3; NK_FOLD = 4; NK_IPCAM = 5;
  { vues de droite }
  VM_WELCOME = 0; VM_MOSAIC = 1; VM_CAMERA = 2;
  { boutons de la barre d'outils et de la vue d'une camera }
  NTool = 10;
  ToolCmd : Array[0..NTool - 1] Of LongInt = (CM_NEWACCT, CM_NEWCAM, CM_REFRESH, CM_MOSAIC, CM_LIVE, CM_SNAP,
    CM_PLAY, CM_REC, CM_ARM, CM_DISARM);
  ToolTip : Array[0..NTool - 1] Of String[50] = ('Ajouter un compte Amazon Blink', 'Ajouter une cam'#130'ra IP',
    'Actualiser', 'Mosa'#139'que du compte ou du site', 'Vue en direct', 'Nouvel aper'#135'u',
    'Lire le clip choisi', 'Enregistrer un extrait RTSP de 10 s', 'Armer le syst'#138'me',
    'D'#130'sarmer le syst'#138'me');
  TreeW = 200; SbW = 16; RowH = 18; TbHt = 30; StHt = 20;
  NCamBtn = 6;
  ID_TREESB = 901; ID_RIGHTSB = 902;
  WM_ASKCODE = WM_USER + 1; WM_SHOWERR = WM_USER + 2;
  MaxRow = 900;

Type
  TRow = Record
    Kind, Ix, Lvl : LongInt;
  End;

Var
  Hab, Hmq, Frame, MainWnd, MenuBar, PopH, TreeSb, RightSb : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  CW, CH, PaintH : LongInt;
  TxtBuf : Array[0..299] Of Byte;
  SubH : Array[0..6] Of LongInt;
  TbH, StH : LongInt;
  Rows : Array[0..MaxRow - 1] Of TRow;
  RowN, TreeTop : LongInt;
  SelKind, SelIx : LongInt;
  ViewMode : LongInt;
  MosKind, MosIx : Array[0..299] Of LongInt;
  MosN, MosTop, MosCols, TileW, TileH : LongInt;
  ClipView : Array[0..MaxClip - 1] Of LongInt;
  ClipVN : LongInt;
  ClipAcct : LongInt;                  { compte Blink des clips charges, -1 }
  ClipIp : LongInt;                    { camera IP des clips charges, -1 }
  ClipBusy : Boolean;
  ViewImg : TImg;                      { image de la vue d'une camera }
  ViewWhat : String[80];               { ce que montre l'image }
  LiveOn : Boolean;
  UiGen : LongInt;
  PlayOn : Boolean;                    { lecture d'un clip de demonstration }
  PlayClip, PlayT0, PlayDur, PlayScene : LongInt;
  DemoLast, MosLast, AutoLast, LvShown : LongInt;
  StatMsg, StatShown : String;
  StatAt : LongInt;
  IpPend : Array[0..MaxIpCam - 1] Of Boolean;
  IpLastSnap : Array[0..MaxIpCam - 1] Of LongInt;
  ThumbPend : Array[0..MaxBCam - 1] Of Boolean;
  InModal : Boolean;
  HoverTool : LongInt;
  UJ : TJson;
  CodeAcct : LongInt;
  ErrText : String;
  LogFrame, LogWnd, LogSeen, LogTop : LongInt;
  { geometrie (calculee par Layout) }
  RX, RY, RW, RH : LongInt;            { volet de droite }
  ImX, ImY, ImW, ImH : LongInt;        { image de la vue d'une camera }
  BtY : LongInt;
  BtX : Array[0..NCamBtn - 1] Of LongInt;
  BtCmd : Array[0..NCamBtn - 1] Of LongInt;
  BtTxt : Array[0..NCamBtn - 1] Of String[20];
  BtN : LongInt;
  ClY, ClRows : LongInt;

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or (B Shl 16);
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

{ ---- dessin (coordonnees depuis le haut) ---- }

Procedure Bar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy0 := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - Y2;
  Dummy0 := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2 - 1; P[1] := PaintH - Y1 - 1;
  Dummy0 := GpiBox(Hps, 3, LongInt(@P[0]), 0, 0);
End;

Procedure Line(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy0 := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - 1 - Y1;
  Dummy0 := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := PaintH - 1 - Y2;
  Dummy0 := GpiLine(Hps, LongInt(@P[0]));
End;

Procedure Frame3(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := ClrHi; B := ClrShadow; End Else Begin A := ClrShadow; B := ClrHi; End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Rect(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  Line(Hps, X1, Y1, X2 - 1, Y1, C);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, C);
  Line(Hps, X1, Y1, X1, Y2 - 1, C);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, C);
End;

Procedure DrawTxt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy0 := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy0 := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div ChW;
  If N < 1 Then N := 1;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 2) + '..' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

{ image (BGR 24 bits) etiree dans le rectangle X, Y, W, H (depuis le haut) }
Procedure DrawImg(Hps : LongInt; Var I : TImg; X, Y, W, H : LongInt);
Var Bi : Array[0..3] Of LongInt; P : Array[0..7] Of LongInt;
Begin
  If (I.P = Nil) Or (I.W < 1) Or (W < 2) Or (H < 2) Then Exit;
  Bi[0] := 16; Bi[1] := I.W; Bi[2] := I.H; Bi[3] := 1 Or (24 Shl 16);
  P[0] := X; P[1] := PaintH - Y - H; P[2] := X + W - 1; P[3] := PaintH - Y - 1;
  P[4] := 0; P[5] := 0; P[6] := I.W; P[7] := I.H;
  Dummy0 := GpiDrawBits(Hps, LongInt(I.P), LongInt(@Bi[0]), 4, LongInt(@P[0]), $CC, 2);
End;

{ ---- petites icones dessinees (16 x 16) ---- }

Const
  IK_BLINK = 0; IK_NET = 1; IK_CAM = 2; IK_SITE = 3; IK_IPCAM = 4; IK_MINI = 5; IK_BELL = 6;

Procedure Icon(Hps, X, Y, K : LongInt; Alt : Boolean);
Begin
  Case K Of
    IK_BLINK :
      Begin
        { nuage stylise : compte en ligne }
        Bar(Hps, X + 2, Y + 7, X + 14, Y + 13, ClrNavy);
        Bar(Hps, X + 4, Y + 4, X + 9, Y + 8, ClrNavy);
        Bar(Hps, X + 8, Y + 3, X + 13, Y + 8, ClrNavy);
        Bar(Hps, X + 4, Y + 8, X + 12, Y + 11, ClrWhite);
        If Alt Then Bar(Hps, X + 10, Y + 10, X + 16, Y + 16, ClrGreen)
        Else Bar(Hps, X + 10, Y + 10, X + 16, Y + 16, ClrShadow);
      End;
    IK_NET :
      Begin
        { maison ; bouclier rouge si arme }
        Bar(Hps, X + 3, Y + 8, X + 13, Y + 15, ClrOlive);
        Line(Hps, X + 1, Y + 8, X + 8, Y + 1, ClrMaroon);
        Line(Hps, X + 8, Y + 1, X + 15, Y + 8, ClrMaroon);
        Line(Hps, X + 2, Y + 8, X + 8, Y + 2, ClrMaroon);
        Line(Hps, X + 8, Y + 2, X + 14, Y + 8, ClrMaroon);
        Bar(Hps, X + 7, Y + 11, X + 10, Y + 15, ClrWhite);
        If Alt Then Bar(Hps, X + 11, Y + 1, X + 16, Y + 7, ClrRed);
      End;
    IK_CAM, IK_IPCAM, IK_MINI :
      Begin
        If K = IK_IPCAM Then
        Begin
          Bar(Hps, X + 1, Y + 4, X + 12, Y + 10, ClrLtGray);
          Rect(Hps, X + 1, Y + 4, X + 12, Y + 10, ClrBlack);
          Bar(Hps, X + 12, Y + 5, X + 15, Y + 9, ClrShadow);
          Bar(Hps, X + 5, Y + 10, X + 7, Y + 14, ClrShadow);
          Bar(Hps, X + 2, Y + 14, X + 11, Y + 16, ClrShadow);
        End
        Else
        Begin
          Bar(Hps, X + 2, Y + 2, X + 14, Y + 14, ClrWhite);
          Rect(Hps, X + 2, Y + 2, X + 14, Y + 14, ClrBlack);
          Bar(Hps, X + 5, Y + 5, X + 11, Y + 11, ClrBlack);
          Bar(Hps, X + 7, Y + 7, X + 9, Y + 9, ClrBlue);
          If K = IK_MINI Then Bar(Hps, X + 4, Y + 14, X + 12, Y + 16, ClrShadow);
        End;
        If Alt Then Bar(Hps, X + 12, Y + 1, X + 16, Y + 5, ClrRed);
      End;
    IK_BELL :
      Begin
        Bar(Hps, X + 4, Y + 1, X + 12, Y + 15, ClrLtGray);
        Rect(Hps, X + 4, Y + 1, X + 12, Y + 15, ClrBlack);
        Bar(Hps, X + 6, Y + 3, X + 10, Y + 7, ClrBlack);
        Bar(Hps, X + 6, Y + 10, X + 10, Y + 13, ClrTeal);
      End;
    IK_SITE :
      Begin
        Bar(Hps, X + 1, Y + 4, X + 15, Y + 14, ClrYellow);
        Bar(Hps, X + 1, Y + 2, X + 7, Y + 5, ClrYellow);
        Rect(Hps, X + 1, Y + 4, X + 15, Y + 14, ClrOlive);
      End;
  End;
End;

{ icone de la barre d'outils (22 x 22) }
Procedure ToolIcon(Hps, X, Y, C : LongInt);
Begin
  Case C Of
    CM_NEWACCT :
      Begin
        Icon(Hps, X + 2, Y + 3, IK_BLINK, True);
        Bar(Hps, X + 14, Y + 13, X + 22, Y + 15, ClrGreen); Bar(Hps, X + 17, Y + 10, X + 19, Y + 18, ClrGreen);
      End;
    CM_NEWCAM :
      Begin
        Icon(Hps, X + 2, Y + 3, IK_IPCAM, False);
        Bar(Hps, X + 14, Y + 13, X + 22, Y + 15, ClrGreen); Bar(Hps, X + 17, Y + 10, X + 19, Y + 18, ClrGreen);
      End;
    CM_REFRESH :
      Begin
        Rect(Hps, X + 5, Y + 5, X + 17, Y + 17, ClrGreen);
        Rect(Hps, X + 6, Y + 6, X + 16, Y + 16, ClrGreen);
        Bar(Hps, X + 13, Y + 3, X + 19, Y + 9, ClrFace);
        Bar(Hps, X + 14, Y + 2, X + 20, Y + 4, ClrGreen); Bar(Hps, X + 18, Y + 2, X + 20, Y + 8, ClrGreen);
      End;
    CM_MOSAIC :
      Begin
        Bar(Hps, X + 3, Y + 4, X + 10, Y + 10, ClrNavy); Bar(Hps, X + 12, Y + 4, X + 19, Y + 10, ClrTeal);
        Bar(Hps, X + 3, Y + 12, X + 10, Y + 18, ClrTeal); Bar(Hps, X + 12, Y + 12, X + 19, Y + 18, ClrNavy);
      End;
    CM_LIVE :
      Begin
        Bar(Hps, X + 2, Y + 5, X + 20, Y + 17, ClrBlack);
        Bar(Hps, X + 4, Y + 7, X + 18, Y + 15, ClrTeal);
        Bar(Hps, X + 14, Y + 8, X + 17, Y + 11, ClrRed);
      End;
    CM_SNAP :
      Begin
        Bar(Hps, X + 3, Y + 7, X + 19, Y + 18, ClrShadow);
        Bar(Hps, X + 7, Y + 4, X + 14, Y + 7, ClrShadow);
        Bar(Hps, X + 8, Y + 9, X + 14, Y + 16, ClrBlack);
        Bar(Hps, X + 10, Y + 11, X + 12, Y + 14, ClrCyan);
      End;
    CM_PLAY :
      Begin
        Line(Hps, X + 7, Y + 4, X + 7, Y + 18, ClrGreen);
        Line(Hps, X + 7, Y + 4, X + 17, Y + 11, ClrGreen);
        Line(Hps, X + 7, Y + 18, X + 17, Y + 11, ClrGreen);
        Bar(Hps, X + 8, Y + 7, X + 11, Y + 16, ClrGreen); Bar(Hps, X + 11, Y + 9, X + 14, Y + 14, ClrGreen);
      End;
    CM_REC :
      Begin
        Bar(Hps, X + 6, Y + 6, X + 16, Y + 16, ClrRed);
        Bar(Hps, X + 5, Y + 8, X + 17, Y + 14, ClrRed); Bar(Hps, X + 8, Y + 5, X + 14, Y + 17, ClrRed);
      End;
    CM_ARM, CM_DISARM :
      Begin
        Bar(Hps, X + 5, Y + 10, X + 17, Y + 19, ClrOlive);
        Rect(Hps, X + 7, Y + 3, X + 15, Y + 11, ClrShadow);
        Rect(Hps, X + 8, Y + 4, X + 14, Y + 11, ClrShadow);
        If C = CM_DISARM Then Bar(Hps, X + 12, Y + 6, X + 16, Y + 10, ClrFace);
        Bar(Hps, X + 10, Y + 13, X + 12, Y + 17, ClrBlack);
      End;
  End;
End;

{ ---- modele : aides ---- }

Function SlotOf(K, Ix : LongInt) : LongInt;
Begin
  If K = NK_BCAM Then SlotOf := Ix Else SlotOf := MaxBCam + Ix;
End;

Function AcctLabel(A : LongInt) : String;
Var S : String;
Begin
  S := Acc[A].Name;
  If S = '' Then S := Acc[A].Email;
  AcctLabel := S;
End;

Function StateText(A : LongInt) : String;
Begin
  Case Acc[A].State Of
    AS_OFF : StateText := 'non connect'#130;
    AS_BUSY : StateText := 'connexion...';
    AS_OK : StateText := 'connect'#130;
    AS_2FA : StateText := 'code de v'#130'rification demand'#130;
  Else
    StateText := 'erreur : ' + Acc[A].Err;
  End;
End;

Function BCamIcon(K : LongInt) : LongInt;
Begin
  Case BCams[K].Kind Of
    BK_MINI : BCamIcon := IK_MINI;
    BK_DOORBELL : BCamIcon := IK_BELL;
  Else
    BCamIcon := IK_CAM;
  End;
End;

Function CamName(Kind, Ix : LongInt) : String;
Begin
  If Kind = NK_BCAM Then CamName := BCams[Ix].Name Else CamName := IpCams[Ix].Name;
End;

Function IsDemoCam(Kind, Ix : LongInt) : Boolean;
Begin
  If Kind = NK_BCAM Then IsDemoCam := Acc[BCams[Ix].Acct].Demo Else IsDemoCam := IpCams[Ix].Demo;
End;

Function SceneOf(Kind, Ix : LongInt) : LongInt;
Begin
  If Kind = NK_BCAM Then SceneOf := BCams[Ix].Scene Else SceneOf := IpCams[Ix].Scene;
End;

{ mouvement des scenes de demonstration : par periodes de 20 s }
Function DemoAct(Sc, T : LongInt) : Boolean;
Begin
  DemoAct := ((T Div 20 + Sc * 7) Mod 3) = 0;
End;

Procedure DemoFrame(Kind, Ix : LongInt; Var I : TImg; Ms : LongInt);
Var Sc : LongInt;
Begin
  Sc := SceneOf(Kind, Ix);
  If (Kind = NK_BCAM) And Not BCams[Ix].Online Then Sc := SC_GARAGE;
  DrawScene(I, Sc, NowSec, Ms, DemoAct(Sc, NowSec), CamName(Kind, Ix));
End;

{ ---- arbre ---- }

Procedure AddRow(K, Ix, L : LongInt);
Begin
  If RowN >= MaxRow Then Exit;
  Rows[RowN].Kind := K; Rows[RowN].Ix := Ix; Rows[RowN].Lvl := L;
  Inc(RowN);
End;

Procedure TreeBuild;
Var A, N, C, F : LongInt;
Begin
  RowN := 0;
  For A := 0 To MaxAcct - 1 Do
    If Acc[A].Used Then
    Begin
      AddRow(NK_ACCT, A, 0);
      If Acc[A].Open Then
      Begin
        For N := 0 To MaxNet - 1 Do
          If Nets[N].Used And (Nets[N].Acct = A) Then
          Begin
            AddRow(NK_NET, N, 1);
            If Nets[N].Open Then
              For C := 0 To MaxBCam - 1 Do
                If BCams[C].Used And (BCams[C].Acct = A) And (BCams[C].Net = N) Then AddRow(NK_BCAM, C, 2);
          End;
        For C := 0 To MaxBCam - 1 Do
          If BCams[C].Used And (BCams[C].Acct = A) And (BCams[C].Net < 0) Then AddRow(NK_BCAM, C, 1);
      End;
    End;
  For F := 0 To MaxFold - 1 Do
    If Folds[F].Used Then
    Begin
      AddRow(NK_FOLD, F, 0);
      If Folds[F].Open Then
        For C := 0 To MaxIpCam - 1 Do
          If IpCams[C].Used And (IpCams[C].Fold = F) Then AddRow(NK_IPCAM, C, 1);
    End;
  If TreeTop > RowN - 1 Then TreeTop := MaxL(0, RowN - 1);
End;

Function RowText(K : LongInt) : String;
Var S : String;
Begin
  Case Rows[K].Kind Of
    NK_ACCT : S := 'Blink : ' + AcctLabel(Rows[K].Ix);
    NK_NET :
      If Nets[Rows[K].Ix].Armed Then S := Nets[Rows[K].Ix].Name + ' (arm'#130')'
      Else S := Nets[Rows[K].Ix].Name + ' (d'#130'sarm'#130')';
    NK_BCAM : S := BCams[Rows[K].Ix].Name;
    NK_FOLD : S := Folds[Rows[K].Ix].Name;
    NK_IPCAM : S := IpCams[Rows[K].Ix].Name;
  Else
    S := '';
  End;
  RowText := S;
End;

Function HasKids(K : LongInt) : Boolean;
Var I : LongInt;
Begin
  HasKids := False;
  Case Rows[K].Kind Of
    NK_ACCT :
      For I := 0 To MaxNet - 1 Do If Nets[I].Used And (Nets[I].Acct = Rows[K].Ix) Then Begin HasKids := True; Exit; End;
    NK_NET :
      For I := 0 To MaxBCam - 1 Do If BCams[I].Used And (BCams[I].Net = Rows[K].Ix) Then Begin HasKids := True; Exit; End;
    NK_FOLD :
      For I := 0 To MaxIpCam - 1 Do If IpCams[I].Used And (IpCams[I].Fold = Rows[K].Ix) Then Begin HasKids := True; Exit; End;
  End;
End;

Function IsOpen(K : LongInt) : Boolean;
Begin
  Case Rows[K].Kind Of
    NK_ACCT : IsOpen := Acc[Rows[K].Ix].Open;
    NK_NET : IsOpen := Nets[Rows[K].Ix].Open;
    NK_FOLD : IsOpen := Folds[Rows[K].Ix].Open;
  Else
    IsOpen := False;
  End;
End;

Procedure Toggle(K : LongInt);
Begin
  Case Rows[K].Kind Of
    NK_ACCT : Acc[Rows[K].Ix].Open := Not Acc[Rows[K].Ix].Open;
    NK_NET : Nets[Rows[K].Ix].Open := Not Nets[Rows[K].Ix].Open;
    NK_FOLD : Folds[Rows[K].Ix].Open := Not Folds[Rows[K].Ix].Open;
  End;
  ConfigDirty := True;
End;

Function TreeRows : LongInt;
Begin
  TreeRows := MaxL(1, (CH - TbH - StH - 4) Div RowH);
End;

Procedure PaintTree(Hps : LongInt);
Var K, Y, X, Ic, Y0, Y1, Tw, C : LongInt; Alt, Sel : Boolean;
Begin
  Y0 := TbH; Y1 := CH - StH;
  Tw := TreeW - SbW;
  Bar(Hps, 0, Y0, Tw, Y1, ClrWhite);
  Frame3(Hps, 0, Y0, Tw, Y1, False);
  If RowN = 0 Then
  Begin
    DrawTxt(Hps, 8, Y0 + 8, 'Aucun compte', ClrShadow);
    DrawTxt(Hps, 8, Y0 + 26, 'ni cam'#130'ra.', ClrShadow);
    DrawTxt(Hps, 8, Y0 + 52, 'Fichier,', ClrShadow);
    DrawTxt(Hps, 8, Y0 + 70, 'Nouveau compte...', ClrShadow);
    Exit;
  End;
  Y := Y0 + 2;
  K := TreeTop;
  While (K < RowN) And (Y + RowH <= Y1) Do
  Begin
    X := 4 + Rows[K].Lvl * 14;
    If HasKids(K) Then
    Begin
      Bar(Hps, X, Y + 4, X + 9, Y + 13, ClrWhite);
      Rect(Hps, X, Y + 4, X + 9, Y + 13, ClrShadow);
      Line(Hps, X + 2, Y + 8, X + 6, Y + 8, ClrBlack);
      If Not IsOpen(K) Then Line(Hps, X + 4, Y + 6, X + 4, Y + 10, ClrBlack);
    End;
    X := X + 12;
    Alt := False;
    Case Rows[K].Kind Of
      NK_ACCT : Begin Ic := IK_BLINK; Alt := Acc[Rows[K].Ix].State = AS_OK; End;
      NK_NET : Begin Ic := IK_NET; Alt := Nets[Rows[K].Ix].Armed; End;
      NK_BCAM : Begin Ic := BCamIcon(Rows[K].Ix); Alt := Not BCams[Rows[K].Ix].Online; End;
      NK_FOLD : Ic := IK_SITE;
    Else
      Begin Ic := IK_IPCAM; Alt := IpCams[Rows[K].Ix].State = 2; End;
    End;
    Icon(Hps, X, Y + 1, Ic, Alt);
    X := X + 19;
    Sel := (Rows[K].Kind = SelKind) And (Rows[K].Ix = SelIx);
    C := ClrBlack;
    If Sel Then
    Begin
      Bar(Hps, X - 2, Y, MinL(Tw - 2, X + Length(Fit(RowText(K), Tw - X - 4)) * ChW + 3), Y + RowH, ClrNavy);
      C := ClrWhite;
    End;
    DrawTxt(Hps, X, Y + 1, Fit(RowText(K), Tw - X - 4), C);
    Y := Y + RowH;
    Inc(K);
  End;
End;

Function TreeHit(X, Y : LongInt; Var OnBox : Boolean) : LongInt;
Var K, Bx : LongInt;
Begin
  TreeHit := -1;
  OnBox := False;
  If (X >= TreeW - SbW) Or (Y < TbH + 2) Or (Y >= CH - StH) Then Exit;
  K := TreeTop + (Y - TbH - 2) Div RowH;
  If (K < 0) Or (K >= RowN) Then Exit;
  Bx := 4 + Rows[K].Lvl * 14;
  OnBox := (X >= Bx - 2) And (X < Bx + 11) And HasKids(K);
  TreeHit := K;
End;

{ ---- volet de droite ---- }

Function NetCamCount(N : LongInt) : LongInt;
Var C, K : LongInt;
Begin
  C := 0;
  For K := 0 To MaxBCam - 1 Do If BCams[K].Used And (BCams[K].Net = N) Then Inc(C);
  NetCamCount := C;
End;

Procedure MosBuild;
Var K : LongInt;
Begin
  MosN := 0;
  Case SelKind Of
    NK_ACCT :
      For K := 0 To MaxBCam - 1 Do
        If BCams[K].Used And (BCams[K].Acct = SelIx) And (MosN < 300) Then
        Begin MosKind[MosN] := NK_BCAM; MosIx[MosN] := K; Inc(MosN); End;
    NK_NET :
      For K := 0 To MaxBCam - 1 Do
        If BCams[K].Used And (BCams[K].Net = SelIx) And (MosN < 300) Then
        Begin MosKind[MosN] := NK_BCAM; MosIx[MosN] := K; Inc(MosN); End;
    NK_FOLD :
      For K := 0 To MaxIpCam - 1 Do
        If IpCams[K].Used And (IpCams[K].Fold = SelIx) And (MosN < 300) Then
        Begin MosKind[MosN] := NK_IPCAM; MosIx[MosN] := K; Inc(MosN); End;
  End;
End;

Procedure Layout;
Var K, X, Bw : LongInt;
Begin
  If OptToolbar Then TbH := TbHt Else TbH := 0;
  If OptStatus Then StH := StHt Else StH := 0;
  RX := TreeW + 4; RY := TbH + 4; RW := CW - SbW - RX - 4; RH := CH - TbH - StH - 8;
  If RW < 40 Then RW := 40;
  If RH < 40 Then RH := 40;
  If TreeSb <> 0 Then
    Dummy0 := WinSetWindowPos(TreeSb, 0, TreeW - SbW, StH, SbW, MaxL(10, CH - TbH - StH), SWP_SIZE Or SWP_MOVE);
  If RightSb <> 0 Then
    Dummy0 := WinSetWindowPos(RightSb, 0, CW - SbW, StH, SbW, MaxL(10, CH - TbH - StH), SWP_SIZE Or SWP_MOVE);
  Case OptTileSz Of
    0 : Begin TileW := 144; TileH := 81; End;
    2 : Begin TileW := 256; TileH := 144; End;
  Else
    Begin TileW := 192; TileH := 108; End;
  End;
  MosCols := MaxL(1, (RW + 8) Div (TileW + 10));
  { vue d'une camera }
  ImX := RX + 4; ImY := RY + 24;
  ImW := MinL(RW - 8, 640);
  ImH := ImW * 9 Div 16;
  K := RH - 24 - 34 - 20 - 4 * RowH;
  If ImH > K Then Begin ImH := MaxL(60, K); ImW := ImH * 16 Div 9; End;
  BtY := ImY + ImH + 6;
  Bw := MinL(100, (RW - 8) Div MaxL(1, BtN) - 4);
  X := RX + 4;
  For K := 0 To NCamBtn - 1 Do Begin BtX[K] := X; X := X + Bw + 4; End;
  ClY := BtY + 32;
  ClRows := MaxL(1, (RY + RH - ClY - 20) Div RowH);
End;

Function BtW : LongInt;
Begin
  BtW := MinL(100, (RW - 8) Div MaxL(1, BtN) - 4);
End;

Procedure CamButtons;
Begin
  BtN := 0;
  If ViewMode <> VM_CAMERA Then Exit;
  If SelKind = NK_BCAM Then
  Begin
    BtCmd[0] := CM_SNAP; BtTxt[0] := 'Aper'#135'u';
    BtCmd[1] := CM_PLAY; BtTxt[1] := 'Lire';
    BtCmd[2] := CM_CLIPS; BtTxt[2] := 'Clips';
    BtCmd[3] := CM_MOTION; BtTxt[3] := 'Mouvement';
    BtCmd[4] := CM_CAMINFO; BtTxt[4] := 'Infos';
    BtN := 5;
  End
  Else
  Begin
    BtCmd[0] := CM_LIVE; BtTxt[0] := 'Direct';
    BtCmd[1] := CM_SNAP; BtTxt[1] := 'Image';
    BtCmd[2] := CM_PLAY; BtTxt[2] := 'Lire';
    BtCmd[3] := CM_REC; BtTxt[3] := 'Extrait 10 s';
    BtCmd[4] := CM_CLIPS; BtTxt[4] := 'Clips';
    BtCmd[5] := CM_CAMINFO; BtTxt[5] := 'Infos';
    BtN := 6;
  End;
End;

Function ClipLine(K : LongInt) : String;
Var S, D : String;
Begin
  S := Copy(SecText(Clips[K].At), 1, 16);
  If Clips[K].Dur > 0 Then D := IStr(Clips[K].Dur Div 60) + ':' + Two(Clips[K].Dur Mod 60) Else D := ' -- ';
  While Length(D) < 5 Do D := ' ' + D;
  S := S + '  ' + D + '  ';
  If Clips[K].Local <> '' Then S := S + '* ' Else S := S + '  ';
  S := S + Clips[K].Src;
  If (SelKind = NK_ACCT) Or (SelKind = NK_NET) Then S := S + ' - ' + Clips[K].CamName;
  ClipLine := S;
End;

Procedure PaintCamera(Hps : LongInt);
Var K, Y, X, C, W : LongInt; S, T : String; Dem : Boolean;
Begin
  Dem := IsDemoCam(SelKind, SelIx);
  { en-tete }
  If SelKind = NK_BCAM Then
  Begin
    S := BCams[SelIx].Name;
    If Not BCams[SelIx].Online Then S := S + ' (hors ligne)';
    If BCams[SelIx].Motion Then T := 'mouvement : oui' Else T := 'mouvement : non';
    If BCams[SelIx].Battery <> '' Then T := T + ', piles : ' + BCams[SelIx].Battery;
    If BCams[SelIx].Temp <> 0 Then T := T + ', ' + IStr(BCams[SelIx].Temp) + #248'F';
  End
  Else
  Begin
    S := IpCams[SelIx].Name + ' (' + BrandName[IpCams[SelIx].Brand] + ')';
    If Dem Then T := 'd'#130'monstration' Else T := IpCams[SelIx].Host;
    If IpCams[SelIx].State = 2 Then T := T + ' : ' + IpCams[SelIx].Err;
  End;
  DrawTxt(Hps, RX + 4, RY + 2, Fit(S, RW Div 2), ClrNavy);
  DrawTxt(Hps, RX + 4 + Length(Fit(S, RW Div 2)) * ChW + 16, RY + 2, Fit(T, RW - Length(Fit(S, RW Div 2)) * ChW - 24), ClrShadow);
  { image }
  Bar(Hps, ImX - 2, ImY - 2, ImX + ImW + 2, ImY + ImH + 2, ClrBlack);
  Frame3(Hps, ImX - 3, ImY - 3, ImX + ImW + 3, ImY + ImH + 3, False);
  If ViewImg.P <> Nil Then DrawImg(Hps, ViewImg, ImX, ImY, ImW, ImH)
  Else
  Begin
    If ViewWhat <> '' Then S := ViewWhat Else S := 'Aucune image';
    DrawTxt(Hps, ImX + (ImW - Length(S) * ChW) Div 2, ImY + ImH Div 2 - 8, S, ClrLtGray);
  End;
  { boutons }
  W := BtW;
  For K := 0 To BtN - 1 Do
  Begin
    Bar(Hps, BtX[K], BtY, BtX[K] + W, BtY + 26, ClrFace);
    Frame3(Hps, BtX[K], BtY, BtX[K] + W, BtY + 26, Not ((BtCmd[K] = CM_LIVE) And LiveOn));
    Rect(Hps, BtX[K] - 1, BtY - 1, BtX[K] + W + 1, BtY + 27, ClrShadow);
    C := ClrBlack;
    If (BtCmd[K] = CM_PLAY) And ((ClipSel < 0) Or (ClipSel >= ClipVN)) Then C := ClrShadow;
    If (BtCmd[K] = CM_MOTION) And (SelKind = NK_BCAM) Then
    Begin
      If BCams[SelIx].Motion Then S := 'Mouv. : oui' Else S := 'Mouv. : non';
    End
    Else S := BtTxt[K];
    S := Fit(S, W - 6);
    DrawTxt(Hps, BtX[K] + (W - Length(S) * ChW) Div 2, BtY + 6, S, C);
  End;
  { liste des clips }
  Y := ClY;
  If ClipBusy Then S := 'Clips : chargement...'
  Else S := 'Clips (' + IStr(ClipVN) + ')';
  If (SelKind = NK_IPCAM) And (IpCams[SelIx].Brand <> BR_REOLINK) And Not Dem Then
    S := S + ' - extraits RTSP enregistr'#130's';
  DrawTxt(Hps, RX + 4, Y - 2, Fit(S, RW - 8), ClrNavy);
  Y := Y + 16;
  Bar(Hps, RX + 2, Y, RX + RW, MinL(RY + RH, Y + ClRows * RowH + 4), ClrWhite);
  Frame3(Hps, RX + 2, Y, RX + RW, MinL(RY + RH, Y + ClRows * RowH + 4), False);
  If ClipVN = 0 Then
    DrawTxt(Hps, RX + 8, Y + 3, Fit('Aucun clip', RW - 16), ClrShadow);
  For K := 0 To ClRows - 1 Do
  Begin
    If ClipTop + K >= ClipVN Then Break;
    X := ClipView[ClipTop + K];
    C := ClrBlack;
    If ClipTop + K = ClipSel Then
    Begin
      Bar(Hps, RX + 4, Y + 2 + K * RowH, RX + RW - 2, Y + 2 + (K + 1) * RowH, ClrNavy);
      C := ClrWhite;
    End
    Else If Not Clips[X].Watched Then C := ClrNavy;
    DrawTxt(Hps, RX + 8, Y + 3 + K * RowH, Fit(ClipLine(X), RW - 14), C);
  End;
End;

Procedure PaintMosaic(Hps : LongInt);
Var K, X, Y, C, R, Sl, Cnt : LongInt; S, T : String;
Begin
  Case SelKind Of
    NK_ACCT :
      Begin
        S := 'Compte Blink : ' + AcctLabel(SelIx);
        T := StateText(SelIx);
        If Acc[SelIx].Region <> '' Then T := T + ', r'#130'gion ' + Acc[SelIx].Region;
      End;
    NK_NET :
      Begin
        S := 'Syst'#138'me : ' + Nets[SelIx].Name;
        If Nets[SelIx].Armed Then T := 'arm'#130 Else T := 'd'#130'sarm'#130;
        T := T + ', ' + IStr(NetCamCount(SelIx)) + ' cam'#130'ra(s)';
      End;
  Else
    Begin
      S := 'Site : ' + Folds[SelIx].Name;
      T := IStr(MosN) + ' cam'#130'ra(s)';
    End;
  End;
  { DrawTilesNow repeint sans effacer : vider d'abord les zones de texte }
  Bar(Hps, RX, RY, RX + RW, RY + 38, ClrFace);
  DrawTxt(Hps, RX + 4, RY + 2, Fit(S, RW - 8), ClrNavy);
  DrawTxt(Hps, RX + 4, RY + 20, Fit(T, RW - 8), ClrShadow);
  If MosN = 0 Then
  Begin
    If SelKind = NK_FOLD Then S := 'Aucune cam'#130'ra dans ce site (Fichier, Nouvelle cam'#130'ra IP).'
    Else If Acc[SelIx].State <> AS_OK Then S := 'Connectez le compte (Comptes, Connecter) pour voir ses cam'#130'ras.'
    Else S := 'Aucune cam'#130'ra dans ce compte.';
    DrawTxt(Hps, RX + 4, RY + 50, Fit(S, RW - 8), ClrBlack);
    Exit;
  End;
  Cnt := 0;
  For K := MosTop * MosCols To MosN - 1 Do
  Begin
    R := K Div MosCols - MosTop;
    C := K Mod MosCols;
    X := RX + 4 + C * (TileW + 10);
    Y := RY + 44 + R * (TileH + 26);
    If Y + TileH + 20 > RY + RH Then Break;
    Inc(Cnt);
    Sl := SlotOf(MosKind[K], MosIx[K]);
    Bar(Hps, X - 2, Y - 2, X + TileW + 2, Y + TileH + 2, ClrBlack);
    Frame3(Hps, X - 3, Y - 3, X + TileW + 3, Y + TileH + 3, False);
    If Slots[Sl].P <> Nil Then DrawImg(Hps, Slots[Sl], X, Y, TileW, TileH)
    Else DrawTxt(Hps, X + (TileW - 12 * ChW) Div 2, Y + TileH Div 2 - 8, 'Aucune image', ClrLtGray);
    S := CamName(MosKind[K], MosIx[K]);
    If (MosKind[K] = NK_BCAM) And Not BCams[MosIx[K]].Online Then S := S + ' (hors ligne)';
    If (MosKind[K] = NK_IPCAM) And (IpCams[MosIx[K]].State = 2) Then S := S + ' (erreur)';
    Bar(Hps, X - 3, Y + TileH + 4, X + TileW + 3, Y + TileH + 22, ClrFace);
    If SlotAt[Sl] > 0 Then DrawTxt(Hps, X, Y + TileH + 4, Fit(S, TileW - 6 * ChW), ClrBlack)
    Else DrawTxt(Hps, X, Y + TileH + 4, Fit(S, TileW), ClrBlack);
    If SlotAt[Sl] > 0 Then
    Begin
      T := Copy(SecText(SlotAt[Sl]), 12, 5);
      DrawTxt(Hps, X + TileW - Length(T) * ChW, Y + TileH + 4, T, ClrShadow);
    End;
  End;
End;

Procedure PaintWelcome(Hps : LongInt);
Var Y : LongInt;
Begin
  Y := RY + 10;
  DrawTxt(Hps, RX + 8, Y, AppVer, ClrNavy); Y := Y + 28;
  DrawTxt(Hps, RX + 8, Y, Fit('Cam'#130'ras de surveillance : Amazon Blink, Reolink,', RW - 16), ClrBlack); Y := Y + 18;
  DrawTxt(Hps, RX + 8, Y, Fit('TP-Link Tapo, Amcrest / Dahua, Axis et cam'#130'ras', RW - 16), ClrBlack); Y := Y + 18;
  DrawTxt(Hps, RX + 8, Y, Fit('g'#130'n'#130'riques (JPEG, MJPEG, RTSP, ONVIF).', RW - 16), ClrBlack); Y := Y + 30;
  DrawTxt(Hps, RX + 8, Y, Fit('Choisissez un compte, un site ou une cam'#130'ra', RW - 16), ClrBlack); Y := Y + 18;
  DrawTxt(Hps, RX + 8, Y, Fit('dans l''arbre de gauche.', RW - 16), ClrBlack); Y := Y + 30;
  DrawTxt(Hps, RX + 8, Y, Fit('Fichier, Nouveau compte Blink : ajouter un compte.', RW - 16), ClrShadow); Y := Y + 18;
  DrawTxt(Hps, RX + 8, Y, Fit('Fichier, Nouvelle cam'#130'ra IP : ajouter une cam'#130'ra.', RW - 16), ClrShadow); Y := Y + 18;
  DrawTxt(Hps, RX + 8, Y, Fit('Options, Mode d'#130'monstration : comptes fictifs.', RW - 16), ClrShadow);
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X : LongInt;
Begin
  If TbH = 0 Then Exit;
  Bar(Hps, 0, 0, CW, TbH, ClrFace);
  Line(Hps, 0, TbH - 1, CW, TbH - 1, ClrShadow);
  X := 4;
  For K := 0 To NTool - 1 Do
  Begin
    If (K = 2) Or (K = 4) Or (K = 8) Then X := X + 8;
    If K = HoverTool Then Frame3(Hps, X, 3, X + 25, 27, True);
    ToolIcon(Hps, X + 2, 4, ToolCmd[K]);
    X := X + 27;
  End;
End;

Function ToolHit(Xm, Ym : LongInt) : LongInt;
Var K, X : LongInt;
Begin
  ToolHit := -1;
  If (TbH = 0) Or (Ym < 3) Or (Ym > 27) Then Exit;
  X := 4;
  For K := 0 To NTool - 1 Do
  Begin
    If (K = 2) Or (K = 4) Or (K = 8) Then X := X + 8;
    If (Xm >= X) And (Xm < X + 25) Then Begin ToolHit := K; Exit; End;
    X := X + 27;
  End;
End;

Function StatusText : String;
Var S : String; P, T : LongInt;
Begin
  Lock;
  S := WkStatus; P := WkProgCur; T := WkProgTot;
  Unlock;
  If S <> '' Then
  Begin
    If T > 0 Then S := S + ' ' + IStr(P * 100 Div T) + ' %'
    Else If P > 0 Then S := S + ' ' + IStr(P Div 1024) + ' Ko';
  End
  Else If (HoverTool >= 0) Then S := ToolTip[HoverTool]
  Else S := StatMsg;
  StatusText := S;
End;

Procedure PaintStatus(Hps : LongInt);
Begin
  If StH = 0 Then Exit;
  Bar(Hps, 0, CH - StH, CW, CH, ClrFace);
  Line(Hps, 0, CH - StH, CW, CH - StH, ClrHi);
  Frame3(Hps, 3, CH - StH + 2, CW - 3, CH - 2, False);
  StatShown := StatusText;
  DrawTxt(Hps, 8, CH - StH + 2, Fit(StatShown, CW - 16), ClrBlack);
End;

Procedure PaintRight(Hps : LongInt);
Begin
  Bar(Hps, TreeW, TbH, CW - SbW, CH - StH, ClrFace);
  Case ViewMode Of
    VM_MOSAIC : PaintMosaic(Hps);
    VM_CAMERA : PaintCamera(Hps);
  Else
    PaintWelcome(Hps);
  End;
End;

Procedure PaintAll(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  PaintToolbar(Hps);
  PaintTree(Hps);
  PaintRight(Hps);
  PaintStatus(Hps);
  Dummy0 := WinEndPaint(Hps);
End;

{ redessin partiel sans effacer (image en direct, barre d'etat) }
Procedure DrawLiveNow;
Var Hps : LongInt;
Begin
  If (ViewMode <> VM_CAMERA) Or (ViewImg.P = Nil) Or (MainWnd = 0) Then Exit;
  Hps := WinGetPS(MainWnd);
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  DrawImg(Hps, ViewImg, ImX, ImY, ImW, ImH);
  Dummy0 := WinReleasePS(Hps);
End;

Procedure DrawStatusNow;
Var Hps : LongInt;
Begin
  If (StH = 0) Or (MainWnd = 0) Then Exit;
  Hps := WinGetPS(MainWnd);
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  PaintStatus(Hps);
  Dummy0 := WinReleasePS(Hps);
End;

Procedure DrawTilesNow;
Var Hps : LongInt;
Begin
  If (ViewMode <> VM_MOSAIC) Or (MainWnd = 0) Then Exit;
  Hps := WinGetPS(MainWnd);
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  PaintMosaic(Hps);
  Dummy0 := WinReleasePS(Hps);
End;

Procedure Redraw;
Begin
  If MainWnd <> 0 Then Dummy0 := WinInvalidateRect(MainWnd, 0, 0);
End;

Procedure SetStatus(Const S : String);
Begin
  StatMsg := S;
  StatAt := MsCount;
  DrawStatusNow;
End;

Procedure SyncScroll;
Var N, V, Top : LongInt;
Begin
  If TreeSb <> 0 Then
  Begin
    N := MaxL(0, RowN - TreeRows);
    If TreeTop > N Then TreeTop := N;
    Dummy0 := WinSendMsg(TreeSb, SBM_SETSCROLLBAR, TreeTop, Mk2(0, N));
    Dummy0 := WinSendMsg(TreeSb, SBM_SETTHUMBSIZE, Mk2(TreeRows, RowN), 0);
  End;
  If RightSb <> 0 Then
  Begin
    If ViewMode = VM_MOSAIC Then
    Begin
      V := MaxL(1, (RH - 44) Div (TileH + 26));
      N := MaxL(0, (MosN + MosCols - 1) Div MosCols - V);
      If MosTop > N Then MosTop := N;
      Top := MosTop;
    End
    Else If ViewMode = VM_CAMERA Then
    Begin
      V := ClRows;
      N := MaxL(0, ClipVN - V);
      If ClipTop > N Then ClipTop := N;
      Top := ClipTop;
    End
    Else Begin V := 1; N := 0; Top := 0; End;
    Dummy0 := WinSendMsg(RightSb, SBM_SETSCROLLBAR, Top, Mk2(0, N));
    Dummy0 := WinSendMsg(RightSb, SBM_SETTHUMBSIZE, Mk2(V, N + V), 0);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnOuter, MnHdr : Array[0..3] Of LongInt;

Procedure PutW(A, V : LongInt);
Begin
  PByt(A)^ := V And 255; PByt(A + 1)^ := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MItemA(Id : LongInt; S : String; Attr : LongInt);
Begin
  If MnLen > 8000 Then Exit;
  If Id = 0 Then PutW(LongInt(@MnTpl) + MnLen, MIS_SEPARATOR) Else PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT);
  PutW(LongInt(@MnTpl) + MnLen + 2, Attr);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MItem(Id : LongInt; S : String);
Begin
  MItemA(Id, S, 0);
End;

Procedure MSep;
Begin
  MItemA(0, '', 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT Or MIS_SUBMENU);
  PutW(LongInt(@MnTpl) + MnLen + 2, 0);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 2, 0);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
End;

Function MDone(Owner : LongInt) : LongInt;
Begin
  PutW(LongInt(@MnTpl), MnLen); PutW(LongInt(@MnTpl) + 2, 0); PutW(LongInt(@MnTpl) + 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure BuildMenuBar;
Var It : Array[0..3] Of LongInt; K : LongInt;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_NEWACCT, '~Nouveau compte Amazon Blink...');
  MItem(CM_NEWCAM, 'Nouvelle ~cam'#130'ra IP...');
  MSep;
  MItem(CM_SAVE, '~Enregistrer la configuration');
  MItem(CM_LOGWIN, '~Journal des '#130'changes...');
  MSep;
  MItem(CM_QUIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_ACCT, '~Comptes');
  MItem(CM_CONNECT, '~Connecter...');
  MItem(CM_CODE, 'Code de ~v'#130'rification...');
  MItem(CM_REFRESH, '~Actualiser'#9'F5');
  MSep;
  MItem(CM_ARM, 'A~rmer le syst'#138'me');
  MItem(CM_DISARM, '~D'#130'sarmer le syst'#138'me');
  MSep;
  MItem(CM_ACCTPROP, '~Propri'#130't'#130's...');
  MItem(CM_LOGOUT, '~Se d'#130'connecter');
  MItem(CM_ACCTDEL, 'S~upprimer le compte');
  MSubEnd;
  MSubBegin(SM_CAM, 'C~am'#130'ras');
  MItem(CM_LIVE, '~Vue en direct'#9'F6');
  MItem(CM_SNAP, '~Nouvel aper'#135'u'#9'F2');
  MItem(CM_REC, '~Extrait RTSP de 10 s');
  MItem(CM_MOTION, 'D'#130'tection de ~mouvement');
  MSep;
  MItem(CM_CAMINFO, '~Informations...');
  MItem(CM_CAMTEST, '~Tester la connexion');
  MItem(CM_CAMPROP, '~Propri'#130't'#130's...');
  MItem(CM_CAMDEL, 'S~upprimer la cam'#130'ra');
  MSubEnd;
  MSubBegin(SM_VIEW, 'Affic~hage');
  MItem(CM_MOSAIC, '~Mosa'#139'que du compte ou du site');
  MSep;
  MItem(CM_TILE0, '~Petites vignettes');
  MItem(CM_TILE1, 'Vignettes ~moyennes');
  MItem(CM_TILE2, '~Grandes vignettes');
  MSep;
  MItem(CM_TOOLBAR, 'Barre d''~outils');
  MItem(CM_STATUS, 'Barre d'''#130'~tat');
  MSep;
  MItem(CM_EXPAND, 'Tout ~d'#130'velopper');
  MItem(CM_COLLAPSE, 'Tout ~r'#130'duire');
  MSubEnd;
  MSubBegin(SM_CLIP, 'C~lips');
  MItem(CM_CLIPS, '~Actualiser la liste');
  MItem(CM_PLAY, '~Lire le clip'#9'Entr'#130'e');
  MItem(CM_DOWNLOAD, '~T'#130'l'#130'charger le clip');
  MItem(CM_CLIPINFO, '~Informations sur le clip...');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_OPTIONS, '~Pr'#130'f'#130'rences...');
  MItem(CM_DEMO, 'Mode ~d'#130'monstration');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELP, '~Utilisation'#9'F1');
  MItem(CM_SERVICES, '~Services pris en charge');
  MItem(CM_SECURITY, 'S'#130'~curit'#130' des comptes');
  MSep;
  MItem(CM_ABOUT, '~Informations sur le produit');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 6 Do
  Begin
    It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
    SubH[K] := 0;
    If WinSendMsg(MenuBar, $0182, Mk2(SM_FILE + K, 1), LongInt(@It[0])) <> 0 Then SubH[K] := It[2];
  End;
End;

Function SubOf(Id : LongInt) : LongInt;
Begin
  SubOf := SubH[MaxL(0, MinL(6, Id Div 10 - 11))];
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var H, V : LongInt;
Begin
  H := SubOf(Id);
  If H = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy0 := WinSendMsg(H, MM_SETITEMATTR, Mk2(Id, 1), Mk2(Mask, V));
End;

Procedure MEnable(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_DISABLED, Not On);
End;

{ compte du noeud choisi (-1) }
Function SelAcct : LongInt;
Begin
  Case SelKind Of
    NK_ACCT : SelAcct := SelIx;
    NK_NET : SelAcct := Nets[SelIx].Acct;
    NK_BCAM : SelAcct := BCams[SelIx].Acct;
  Else
    SelAcct := -1;
  End;
End;

{ systeme (reseau Blink) du noeud choisi (-1) }
Function SelNet : LongInt;
Var K : LongInt;
Begin
  SelNet := -1;
  Case SelKind Of
    NK_NET : SelNet := SelIx;
    NK_BCAM : SelNet := BCams[SelIx].Net;
    NK_ACCT :
      For K := 0 To MaxNet - 1 Do
        If Nets[K].Used And (Nets[K].Acct = SelIx) Then Begin SelNet := K; Exit; End;
  End;
End;

Procedure UpdateMenus;
Var A, N : LongInt; Cam, Ip, Bc, Real : Boolean;
Begin
  A := SelAcct; N := SelNet;
  Cam := (SelKind = NK_BCAM) Or (SelKind = NK_IPCAM);
  Ip := SelKind = NK_IPCAM;
  Bc := SelKind = NK_BCAM;
  Real := (A >= 0) And Not Acc[MaxL(0, A)].Demo;
  MEnable(CM_CONNECT, Real);
  MEnable(CM_CODE, Real And (Acc[MaxL(0, A)].State = AS_2FA));
  MEnable(CM_REFRESH, SelKind <> NK_NONE);
  MEnable(CM_ARM, N >= 0);
  MEnable(CM_DISARM, N >= 0);
  MEnable(CM_ACCTPROP, Real);
  MEnable(CM_LOGOUT, Real And (Acc[MaxL(0, A)].TokR.N > 0));
  MEnable(CM_ACCTDEL, A >= 0);
  MEnable(CM_LIVE, Cam);
  MEnable(CM_SNAP, Cam);
  MEnable(CM_REC, Ip);
  MEnable(CM_MOTION, Bc);
  MEnable(CM_CAMINFO, Cam);
  MEnable(CM_CAMTEST, Ip And Not IpCams[MaxL(0, SelIx)].Demo);
  MEnable(CM_CAMPROP, Ip And Not IpCams[MaxL(0, SelIx)].Demo);
  MEnable(CM_CAMDEL, Ip);
  MEnable(CM_MOSAIC, Cam);
  MAttr(CM_LIVE, MIA_CHECKED, LiveOn);
  MAttr(CM_MOTION, MIA_CHECKED, Bc And BCams[MaxL(0, SelIx)].Motion);
  MAttr(CM_TILE0, MIA_CHECKED, OptTileSz = 0);
  MAttr(CM_TILE1, MIA_CHECKED, OptTileSz = 1);
  MAttr(CM_TILE2, MIA_CHECKED, OptTileSz = 2);
  MAttr(CM_TOOLBAR, MIA_CHECKED, OptToolbar);
  MAttr(CM_STATUS, MIA_CHECKED, OptStatus);
  MAttr(CM_DEMO, MIA_CHECKED, OptDemo);
  MEnable(CM_CLIPS, Cam);
  MEnable(CM_PLAY, Cam And (ClipSel >= 0) And (ClipSel < ClipVN));
  MEnable(CM_DOWNLOAD, Cam And (ClipSel >= 0) And (ClipSel < ClipVN) And Not IsDemoCam(SelKind, MaxL(0, SelIx)));
  MEnable(CM_CLIPINFO, Cam And (ClipSel >= 0) And (ClipSel < ClipVN));
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

Const
  MaxCtl = 20;

Var
  DlgFrm, DlgWnd, DlgW, DlgH, DlgRes, DFocus, DTextN : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..MaxCtl - 1] Of LongInt;
  DVal : Array[0..MaxCtl - 1] Of String;
  DChk : Array[0..MaxCtl - 1] Of Boolean;
  DSel : Array[0..MaxCtl - 1] Of LongInt;
  DIsEdit, DIsChk, DIsCombo : Array[0..MaxCtl - 1] Of Boolean;
  DText : Array[0..29] Of String[80];
  DListH : LongInt;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy0 := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  FillChar(TxtBuf, 260, 0);
  Dummy0 := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
  FillChar(TxtBuf, 260, 0);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy0 := WinSetWindowText(H, Z(S));
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var M : Boolean;
Begin
  M := InModal; InModal := True;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  InModal := M;
End;

Procedure Info(Const S : String);
Begin
  Dummy0 := Ask(S, AppName, MB_OK Or MB_ICONINFO);
End;

Procedure Err(Const S : String);
Begin
  Dummy0 := Ask(S, AppName, MB_OK Or MB_ICONERROR);
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H;
  DFocus := 0; DListH := 0;
  For K := 0 To MaxCtl - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DSel[K] := -1;
    DIsEdit[K] := False; DIsChk[K] := False; DIsCombo[K] := False;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('WtDlg'), Z(Title), 0, 0, 0, LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy0 := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy0 := WinSetWindowPos(DlgFrm, HWND_TOP,
                            MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                            MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                            Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Procedure DLabel(T : String; X, Y, W : LongInt);
Begin
  Gray(DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W : LongInt; Pw : Boolean);
Var St : LongInt;
Begin
  St := ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP;
  If Pw Then St := St Or ES_UNREADABLE;
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', St, X, Y, W, 22, 100 + Ix);
  Dummy0 := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, 250, 0);
  SetText(DCtl[Ix], T);
  DIsEdit[Ix] := True;
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy0 := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DIsChk[Ix] := True;
End;

{ liste deroulante ; Items separes par '|' }
Procedure DCombo(Ix : LongInt; Items : String; X, Y, W, Sel : LongInt);
Var K : LongInt; S : String;
Begin
  DCtl[Ix] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
  DIsCombo[Ix] := True;
  Items := Items + '|';
  While Items <> '' Do
  Begin
    K := Pos('|', Items);
    S := Copy(Items, 1, K - 1);
    Delete(Items, 1, K);
    Dummy0 := WinSendMsg(DCtl[Ix], LM_INSERTITEM, -1, Z(S));
  End;
  Dummy0 := WinSendMsg(DCtl[Ix], LM_SELECTITEM, Sel, 1);
End;

Procedure DButtons(OkText : String; Cancel : Boolean);
Begin
  If Cancel Then
  Begin
    Dummy0 := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 212, DlgH - 36, 112, 28, 1);
    Dummy0 := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
  End
  Else Dummy0 := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 100, DlgH - 36, 90, 28, 1);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxCtl - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0
      Else If DIsCombo[K] Then DSel[K] := WinSendMsg(DCtl[K], LM_QUERYSELECTION, -1, 0);
    End;
End;

{ efface les valeurs saisies (mots de passe) }
Procedure DlgWipe;
Var K : LongInt;
Begin
  For K := 0 To MaxCtl - 1 Do FillChar(DVal[K], SizeOf(DVal[K]), 0);
End;

Procedure ModalLoop;
Var Q, M : Boolean;
Begin
  M := InModal; InModal := True;
  Dummy0 := WinEnableWindow(Frame, 0);
  Q := False;
  If DCtl[DFocus] <> 0 Then
  Begin
    Dummy0 := WinSetFocus(HWND_DESKTOP, DCtl[DFocus]);
    If DIsEdit[DFocus] Then Dummy0 := WinSendMsg(DCtl[DFocus], EM_SETSEL, Mk2(0, 255), 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy0 := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy0 := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy0 := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy0 := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy0 := WinSetFocus(HWND_DESKTOP, MainWnd);
  InModal := M;
  If Q Then Dummy0 := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk, K, Sv : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy0 := WinQueryWindowRect(H, LongInt(@Rc));
          Sv := PaintH;
          PaintH := Rc[3];
          Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          For K := 0 To DTextN - 1 Do DrawTxt(Hps, 12, 10 + K * 17, DText[K], ClrBlack);
          Line(Hps, 8, Rc[3] - 46, Rc[2] - 9, Rc[3] - 46, ClrShadow);
          Line(Hps, 8, Rc[3] - 45, Rc[2] - 9, Rc[3] - 45, ClrHi);
          Dummy0 := WinEndPaint(Hps);
          PaintH := Sv;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : Begin DlgCollect; DlgRes := 1; DlgDone := True; End;
        2 : Begin DlgRes := 2; DlgDone := True; End;
        3 : Begin DlgCollect; DlgRes := 3; DlgDone := True; End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then
          Dummy0 := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy0 := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Begin DlgRes := 2; DlgDone := True; End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ texte de la boite : lignes coupees a W points }
Procedure DAddText(S : String; W : LongInt);
Var N, K : LongInt;
Begin
  N := W Div ChW;
  While (S <> '') And (DTextN < 30) Do
  Begin
    If Length(S) <= N Then
    Begin
      DText[DTextN] := S; Inc(DTextN); S := '';
    End
    Else
    Begin
      K := N;
      While (K > 1) And (S[K] <> ' ') Do Dec(K);
      If K <= 1 Then K := N;
      DText[DTextN] := Copy(S, 1, K); Inc(DTextN);
      Delete(S, 1, K);
    End;
  End;
End;

Function InputBox(Title, Explain, Prompt : String; Var S : String; Pw : Boolean) : Boolean;
Var Y, H : LongInt;
Begin
  InputBox := False;
  DTextN := 0;
  DAddText(Explain, 440);
  H := 124 + DTextN * 17;
  If Not DlgCreate(Title, 460, H) Then Exit;
  Y := 10 + DTextN * 17;
  If DTextN > 0 Then Y := Y + 4;
  DLabel(Prompt, 12, Y, 436);
  DEdit(0, S, 12, Y + 26, 436, Pw);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DVal[0];
    InputBox := True;
  End;
  DlgWipe;
  DTextN := 0;
End;

Procedure TextBox(Title : String; Const L1, L2, L3, L4, L5, L6 : String);
Var H : LongInt;
Begin
  DTextN := 0;
  DAddText(L1, 520); DAddText(L2, 520); DAddText(L3, 520);
  DAddText(L4, 520); DAddText(L5, 520); DAddText(L6, 520);
  H := DTextN * 17 + 70;
  If Not DlgCreate(Title, 540, H) Then Exit;
  DButtons('OK', False);
  ModalLoop;
  DTextN := 0;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure LiveStop;
Begin
  Lock;
  LvOn := False;
  Inc(LvGen);
  FillChar(LvIp.Pass, SizeOf(LvIp.Pass), 0);
  LvFree := True;
  Unlock;
  LiveOn := False;
End;

Procedure LiveStart;
Begin
  LiveOn := True;
  PlayOn := False;
  If (SelKind <> NK_IPCAM) Or IpCams[SelIx].Demo Then Exit;
  Lock;
  LvOn := True;
  LvCam := SelIx;
  Inc(LvGen);
  LvMode := LiveModeOf(IpCams[SelIx]);
  LvMs := MaxL(200, IpCams[SelIx].Interval);
  LvIp := IpCams[SelIx];
  LvFree := True;
  Unlock;
  If LvMode = LV_MJPEG Then SetStatus('Vue en direct (MJPEG) : ' + IpCams[SelIx].Name)
  Else SetStatus('Vue en direct (instantan'#130's toutes les ' + IStr(LvMs) + ' ms) : ' + IpCams[SelIx].Name);
End;

Procedure BJob(Var J : TJob; K, C : LongInt);
Begin
  JobInit(J, K, BCams[C].Acct, C);
  J.S2 := BCams[C].NetId; J.S3 := BCams[C].Id; J.I2 := BCams[C].Kind; J.S4 := BCams[C].Name;
End;

Procedure QueueHome(A : LongInt);
Var J : TJob;
Begin
  If (A < 0) Or Not Acc[A].Used Or Acc[A].Demo Then Exit;
  If (Acc[A].TokR.N = 0) And (Acc[A].TokA.N = 0) Then Exit;
  JobInit(J, J_BHOME, A, -1);
  Acc[A].LastHome := MsCount;
  If Acc[A].State <> AS_OK Then Acc[A].State := AS_BUSY;
  Dummy0 := Ord(JobPush(J));
End;

Procedure QueueThumb(C : LongInt);
Var J : TJob;
Begin
  If (BCams[C].Thumb = '') Or (BCams[C].Thumb = BCams[C].ThumbGot) Or ThumbPend[C] Then Exit;
  BJob(J, J_BTHUMB, C);
  J.S1 := BCams[C].Thumb;
  If JobPush(J) Then ThumbPend[C] := True;
End;

Procedure QueueIpSnap(C : LongInt; Test : Boolean);
Var J : TJob;
Begin
  If IpCams[C].Demo Or (IpPend[C] And Not Test) Then Exit;
  If Test Then JobInit(J, J_IPTEST, -1, C) Else JobInit(J, J_IPSNAP, -1, C);
  J.Ip := IpCams[C];
  If JobPush(J) Then IpPend[C] := True;
  IpLastSnap[C] := MsCount;
  FillChar(J.Ip.Pass, SizeOf(J.Ip.Pass), 0);
End;

Function ClipFile(K : LongInt; Const Pre : String) : String;
Begin
  ClipFile := ClipDir + Pre + Copy(Md5Hex(Pre + Clips[K].Cam + '/' + Clips[K].Id), 1, 7) + '.MP4';
End;

{ liste visible : clips de la camera choisie (ou de tout le compte) }
Procedure ClipFilter;
Var K : LongInt; Ok : Boolean;
Begin
  ClipVN := 0;
  For K := 0 To ClipN - 1 Do
  Begin
    Ok := False;
    Case SelKind Of
      NK_BCAM : Ok := (ClipAcct = BCams[SelIx].Acct) And (Clips[K].Cam = BCams[SelIx].Id);
      NK_IPCAM : Ok := ClipIp = SelIx;
    End;
    If Ok Then Begin ClipView[ClipVN] := K; Inc(ClipVN); End;
  End;
  If ClipSel >= ClipVN Then ClipSel := -1;
End;

{ clips de demonstration (originaux, regeneres pour la camera) }
Procedure DemoClips;
Var K, N, T, Sc : LongInt;
Begin
  ClipN := 0;
  Sc := SceneOf(SelKind, SelIx);
  T := (NowSec Div 60) * 60;
  N := 6 + Sc Mod 5;
  For K := 0 To N - 1 Do
  Begin
    T := T - 1800 - ((K * 7919 + Sc * 104729) Mod 14400);
    FillChar(Clips[ClipN], SizeOf(TClip), 0);
    Clips[ClipN].Id := 'demo' + IStr(K);
    Clips[ClipN].At := T;
    Clips[ClipN].Dur := 10 + (K * 13 + Sc * 3) Mod 21;
    If K Mod 4 = 3 Then Clips[ClipN].Src := 'Aper'#135'u' Else Clips[ClipN].Src := 'Mouvement';
    Clips[ClipN].Watched := K > 2;
    If SelKind = NK_BCAM Then Clips[ClipN].Cam := BCams[SelIx].Id Else Clips[ClipN].Cam := IStr(SelIx);
    Clips[ClipN].CamName := CamName(SelKind, SelIx);
    Inc(ClipN);
  End;
  If SelKind = NK_BCAM Then Begin ClipAcct := BCams[SelIx].Acct; ClipIp := -1; End
  Else Begin ClipIp := SelIx; ClipAcct := -1; End;
End;

Procedure LoadClips(Force : Boolean);
Var J : TJob; A : LongInt;
Begin
  If (SelKind <> NK_BCAM) And (SelKind <> NK_IPCAM) Then Exit;
  If IsDemoCam(SelKind, SelIx) Then
  Begin
    DemoClips;
    ClipFilter;
    Exit;
  End;
  If SelKind = NK_BCAM Then
  Begin
    A := BCams[SelIx].Acct;
    If (ClipAcct = A) And Not Force Then Begin ClipFilter; Exit; End;
    If ClipAcct <> A Then ClipN := 0;
    ClipAcct := A; ClipIp := -1;
    JobInit(J, J_BMEDIA, A, -1);
    If JobPush(J) Then ClipBusy := True;
  End
  Else
  Begin
    If (ClipIp = SelIx) And Not Force Then Begin ClipFilter; Exit; End;
    If ClipIp <> SelIx Then ClipN := 0;
    ClipIp := SelIx; ClipAcct := -1;
    If IpCams[SelIx].Brand = BR_REOLINK Then
    Begin
      JobInit(J, J_IPCLIPS, -1, SelIx);
      J.I1 := 2;
      J.Ip := IpCams[SelIx];
      If JobPush(J) Then ClipBusy := True;
      FillChar(J.Ip.Pass, SizeOf(J.Ip.Pass), 0);
    End;
  End;
  ClipFilter;
End;

Procedure ShowSlot;
Var Sl : LongInt;
Begin
  Sl := SlotOf(SelKind, SelIx);
  If Slots[Sl].P <> Nil Then ImgCopy(Slots[Sl], ViewImg) Else ImgFree(ViewImg);
  ViewWhat := '';
End;

Procedure SelNode(K, Ix : LongInt);
Var I : LongInt;
Begin
  If (K = SelKind) And (Ix = SelIx) Then Exit;
  LiveStop;
  PlayOn := False;
  Inc(UiGen);
  SelKind := K; SelIx := Ix;
  ClipSel := -1; ClipTop := 0; MosTop := 0;
  ImgFree(ViewImg);
  ViewWhat := '';
  Case K Of
    NK_ACCT, NK_NET, NK_FOLD :
      Begin
        ViewMode := VM_MOSAIC;
        MosBuild;
        For I := 0 To MosN - 1 Do
          If MosKind[I] = NK_BCAM Then QueueThumb(MosIx[I])
          Else If Slots[SlotOf(NK_IPCAM, MosIx[I])].P = Nil Then QueueIpSnap(MosIx[I], False);
      End;
    NK_BCAM, NK_IPCAM :
      Begin
        ViewMode := VM_CAMERA;
        ShowSlot;
        If K = NK_IPCAM Then
        Begin
          If IpCams[Ix].Demo Or (IpCams[Ix].Live <> LV_NONE) Then LiveStart
          Else If Slots[SlotOf(K, Ix)].P = Nil Then QueueIpSnap(Ix, False);
        End
        Else
        Begin
          If IsDemoCam(K, Ix) Then LiveOn := True
          Else QueueThumb(Ix);
          If ViewImg.P = Nil Then ViewWhat := 'Aucun aper'#135'u (bouton Aper'#135'u)';
        End;
        LoadClips(False);
      End;
  Else
    ViewMode := VM_WELCOME;
  End;
  CamButtons;
  Layout;
  SyncScroll;
  UpdateMenus;
  Redraw;
End;

{ choisit a nouveau apres une modification de l'arbre }
Procedure Reselect;
Var K, Ix : LongInt;
Begin
  K := SelKind; Ix := SelIx;
  SelKind := -1;
  SelNode(K, Ix);
End;

Procedure RunVidplay(Const Path : String);
Var Res : Array[0..1] Of LongInt; Fail, Args : Array[0..299] Of Byte; Exe : String; Rc, N : LongInt;
Begin
  Exe := OptVidPlay;
  If Exe = '' Then Exe := 'C:\VIDPLAY.EXE';
  If Not FExists(Exe) Then
  Begin
    Err('Le lecteur vid'#130'o ' + Exe + ' est introuvable (Options, Pr'#130'f'#130'rences). Fichier : ' + Path);
    Exit;
  End;
  FillChar(Args, SizeOf(Args), 0);
  PutZ(LongInt(@Args), Exe);
  N := Length(Exe) + 1;
  PutZ(LongInt(@Args) + N, Path);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@Fail), 64, 4, LongInt(@Args), 0, LongInt(@Res), Z(Exe));
  If Rc <> 0 Then Err('Impossible de lancer ' + Exe + ' (erreur ' + IStr(Rc) + ').')
  Else SetStatus('Lecture dans le lecteur vid'#130'o : ' + Path);
End;

{ ---- mode demonstration ---- }

Procedure DemoAdd;
Var A, N1, N2, F, C : LongInt;

  Procedure Cam(Net : LongInt; Const Id, Nm : String; Sc, Kd : LongInt; Onl, Mot : Boolean);
  Var K : LongInt;
  Begin
    K := BCamAdd(A, Id);
    If K < 0 Then Exit;
    BCams[K].Net := Net; BCams[K].NetId := Nets[Net].Id; BCams[K].Name := Nm; BCams[K].Scene := Sc;
    BCams[K].Kind := Kd; BCams[K].Online := Onl; BCams[K].Motion := Mot;
    BCams[K].Battery := 'ok'; BCams[K].Temp := 68 - Sc; BCams[K].Wifi := 4 - Sc Mod 3;
    BCams[K].Serial := 'DEMO-000' + IStr(Sc); BCams[K].Fw := '10.62';
    If Kd = BK_MINI Then BCams[K].PType := 'owl' Else BCams[K].PType := 'catalina';
  End;

Begin
  For A := 0 To MaxAcct - 1 Do If Acc[A].Used And Acc[A].Demo Then Exit;
  A := NewAcct;
  If A < 0 Then Exit;
  Acc[A].Demo := True;
  Acc[A].Name := 'D'#130'monstration';
  Acc[A].Email := 'demo@exemple.org';
  Acc[A].State := AS_OK;
  Acc[A].Region := 'demo';
  N1 := NetAdd(A, '1001'); Nets[N1].Name := 'Maison'; Nets[N1].Armed := True;
  N2 := NetAdd(A, '1002'); Nets[N2].Name := 'Chalet'; Nets[N2].Armed := False;
  Cam(N1, '2001', 'Entr'#130'e', SC_ENTREE, BK_DEFAULT, True, True);
  Cam(N1, '2002', 'Cour arri'#138're', SC_COUR, BK_DEFAULT, True, True);
  Cam(N1, '2003', 'Salon', SC_SALON, BK_MINI, True, False);
  Cam(N2, '2004', 'Garage', SC_GARAGE, BK_DEFAULT, False, True);
  Cam(N2, '2005', 'Quai', SC_QUAI, BK_DEFAULT, True, True);
  F := NewFold('Site de d'#130'monstration');
  If F < 0 Then Exit;
  Folds[F].Demo := True;
  C := NewIpCam;
  If C >= 0 Then
  Begin
    IpCams[C].Demo := True; IpCams[C].Fold := F; IpCams[C].Brand := BR_REOLINK; IpCams[C].Name := 'All'#130'e';
    IpCams[C].Host := 'demo'; IpCams[C].Scene := SC_ALLEE;
  End;
  C := NewIpCam;
  If C >= 0 Then
  Begin
    IpCams[C].Demo := True; IpCams[C].Fold := F; IpCams[C].Brand := BR_TAPO; IpCams[C].Name := 'Bureau';
    IpCams[C].Host := 'demo'; IpCams[C].Scene := SC_BUREAU;
  End;
End;

Procedure DemoRemove;
Var K : LongInt;
Begin
  For K := 0 To MaxAcct - 1 Do
    If Acc[K].Used And Acc[K].Demo Then
    Begin
      AcctClear(K);
      Acc[K].Used := False;
    End;
  For K := 0 To MaxIpCam - 1 Do
    If IpCams[K].Used And IpCams[K].Demo Then
    Begin
      IpCams[K].Used := False;
      ImgFree(Slots[MaxBCam + K]);
      SlotAt[MaxBCam + K] := 0;
    End;
  For K := 0 To MaxFold - 1 Do
    If Folds[K].Used And Folds[K].Demo Then Folds[K].Used := False;
End;

Procedure SetDemo(On : Boolean);
Begin
  OptDemo := On;
  LiveStop;
  If On Then DemoAdd Else DemoRemove;
  SelKind := NK_NONE; SelIx := -1; ViewMode := VM_WELCOME;
  ClipAcct := -1; ClipIp := -1; ClipN := 0; ClipVN := 0;
  TreeBuild;
  ConfigDirty := True;
  If On And (RowN > 0) Then SelNode(Rows[0].Kind, Rows[0].Ix)
  Else Begin CamButtons; Layout; SyncScroll; UpdateMenus; Redraw; End;
End;

{ ---- homescreen de Blink ---- }

{ adresse d'une vignette (regles de BlinkPy) }
Function ThumbFix(Const T, A, N, Ty, C : String) : String;
Var S : String; K : LongInt; Num : Boolean;
Begin
  S := StripHost(T);
  If T = '' Then Begin ThumbFix := ''; Exit; End;
  Num := True;
  For K := 1 To Length(T) Do If Not (T[K] In ['0'..'9']) Then Num := False;
  If Num Then
    S := '/api/v3/media/accounts/' + A + '/networks/' + N + '/' + Ty + '/' + C + '/thumbnail/thumbnail.jpg?ts=' + T + '&ext='
  Else If S = '' Then S := ''
  Else If (Pos('?ts=', S) = 0) And (Copy(S, Length(S) - 4, 5) <> '&ext=') And (LoS(Copy(S, Length(S) - 3, 4)) <> '.jpg') Then
    S := S + '.jpg';
  ThumbFix := S;
End;

Procedure ParseHome(A : LongInt; Var B : TBuf);
Var Rt, Arr, E, N, C, K, Pass, Kd : LongInt; Seen : Array[0..MaxBCam - 1] Of Boolean; S, Ty, Id, Nid : String;
Begin
  Rt := JParse(UJ, B.P, B.N);
  If Rt < 0 Then Exit;
  For K := 0 To MaxBCam - 1 Do Seen[K] := False;
  Arr := JGet(UJ, Rt, 'networks');
  E := JFirst(UJ, Arr);
  While E >= 0 Do
  Begin
    N := NetAdd(A, JAsc(UJ, E, 'id'));
    If N >= 0 Then
    Begin
      Nets[N].Name := JStrK(UJ, E, 'name');
      Nets[N].Armed := JBoolK(UJ, E, 'armed', False);
    End;
    E := JNext(UJ, E);
  End;
  For Pass := 0 To 2 Do
  Begin
    Case Pass Of
      0 : Begin Arr := JGet(UJ, Rt, 'cameras'); Kd := BK_DEFAULT; End;
      1 : Begin Arr := JGet(UJ, Rt, 'owls'); Kd := BK_MINI; End;
    Else
      Begin Arr := JGet(UJ, Rt, 'doorbells'); Kd := BK_DOORBELL; End;
    End;
    E := JFirst(UJ, Arr);
    While E >= 0 Do
    Begin
      Id := JAsc(UJ, E, 'id');
      C := BCamAdd(A, Id);
      If C >= 0 Then
      Begin
        Seen[C] := True;
        Nid := JAsc(UJ, E, 'network_id');
        BCams[C].NetId := Nid;
        BCams[C].Net := NetFind(A, Nid);
        BCams[C].Name := JStrK(UJ, E, 'name');
        BCams[C].Kind := Kd;
        Ty := JAsc(UJ, E, 'type');
        If Ty = '' Then
          Case Kd Of
            BK_MINI : Ty := 'owl';
            BK_DOORBELL : Ty := 'lotus';
          Else
            Ty := 'catalina';
          End;
        BCams[C].PType := Copy(Ty, 1, 24);
        S := LoS(JAsc(UJ, E, 'status'));
        BCams[C].Online := (S <> 'offline') And (S <> 'unavailable');
        BCams[C].Motion := JBoolK(UJ, E, 'enabled', False);
        BCams[C].Battery := Copy(JAsc(UJ, E, 'battery'), 1, 16);
        If BCams[C].Battery = 'null' Then BCams[C].Battery := '';
        K := JGet(UJ, E, 'signals');
        BCams[C].Temp := JIntK(UJ, K, 'temp', 0);
        BCams[C].Wifi := JIntK(UJ, K, 'wifi', 0);
        BCams[C].Serial := Copy(JAsc(UJ, E, 'serial'), 1, 32);
        BCams[C].Fw := Copy(JAsc(UJ, E, 'fw_version'), 1, 32);
        BCams[C].Thumb := ThumbFix(JAsc(UJ, E, 'thumbnail'), Acc[A].AcctId, Nid, Ty, Id);
        QueueThumb(C);
      End;
      E := JNext(UJ, E);
    End;
  End;
  For K := 0 To MaxBCam - 1 Do
    If BCams[K].Used And (BCams[K].Acct = A) And Not Seen[K] Then
    Begin
      BCams[K].Used := False;
      ImgFree(Slots[K]); SlotAt[K] := 0;
    End;
  For K := 0 To MaxNet - 1 Do
    If Nets[K].Used And (Nets[K].Acct = A) And (NetCamCount(K) = 0) And Not Nets[K].Armed And (Nets[K].Name = '') Then
      Nets[K].Used := False;
End;

{ lignes de clips du fil de travail -> Clips }
Procedure ParseClips(Var B : TBuf; IpCam : LongInt);
Var I, F, K : LongInt; S : String; P : Array[0..9] Of String[220]; Tc : TClip;
Begin
  ClipN := 0;
  I := 0;
  While (I < B.N) And (ClipN < MaxClip) Do
  Begin
    S := '';
    For F := 0 To 9 Do P[F] := '';
    F := 0;
    While (I < B.N) And (B.P^[I] <> 10) Do
    Begin
      If B.P^[I] = Ord('|') Then Begin If F < 9 Then Inc(F); End
      Else If Length(P[F]) < 220 Then P[F] := P[F] + Chr(B.P^[I]);
      Inc(I);
    End;
    Inc(I);
    If P[0] = '' Then Continue;
    K := ClipN;
    FillChar(Clips[K], SizeOf(TClip), 0);
    Clips[K].Id := Copy(P[0], 1, 40);
    Clips[K].At := IsoSec(P[1]);
    Clips[K].Cam := Copy(P[2], 1, 24);
    Clips[K].CamName := Copy(P[3], 1, 40);
    S := LoS(P[4]);
    If (S = 'pir') Or (S = 'motion') Then Clips[K].Src := 'Mouvement'
    Else If S = 'snapshot' Then Clips[K].Src := 'Aper'#135'u'
    Else If (S = 'liveview') Or (S = 'live_view') Then Clips[K].Src := 'Direct'
    Else If S = 'enregistrement' Then Clips[K].Src := 'Enregistrement'
    Else Clips[K].Src := Copy(P[4], 1, 30);
    Clips[K].Url := P[5];
    Clips[K].Thumb := ThumbFix(P[6], '', '', '', '');
    Clips[K].Watched := P[7] = '1';
    Clips[K].Dur := SInt(P[8], 0);
    Clips[K].Size := SInt(P[9], 0);
    If IpCam >= 0 Then
    Begin
      If FExists(ClipFile(K, 'R')) Then Clips[K].Local := ClipFile(K, 'R');
    End
    Else If FExists(ClipFile(K, 'B')) Then Clips[K].Local := ClipFile(K, 'B');
    Inc(ClipN);
  End;
  { les plus recents d'abord }
  For I := 1 To ClipN - 1 Do
  Begin
    F := I;
    While (F > 0) And (Clips[F - 1].At < Clips[F].At) Do
    Begin
      Tc := Clips[F]; Clips[F] := Clips[F - 1]; Clips[F - 1] := Tc;
      Dec(F);
    End;
  End;
End;

{ ==================================================================== }
{ Boites : compte Blink, camera IP, preferences                         }
{ ==================================================================== }

Procedure SaveNow;
Begin
  If Not SaveConfig Then SetStatus('Impossible d'''#130'crire ' + IniPath)
  Else ConfigDirty := False;
End;

{ lance la connexion d'un compte (le mot de passe part au fil de travail
  puis est efface ; il n'est jamais enregistre) }
Procedure StartLogin(A : LongInt; Var Pw : String);
Var J : TJob;
Begin
  JobInit(J, J_BLOGIN, A, -1);
  J.S1 := Pw;
  FillChar(Pw, SizeOf(Pw), 0);
  Acc[A].State := AS_BUSY;
  Acc[A].Err := '';
  Dummy0 := Ord(JobPush(J));
  FillChar(J, SizeOf(J), 0);
  SetStatus('Connexion du compte ' + AcctLabel(A) + '...');
End;

{ demande 320 : une adresse officielle de Blink tapee dans le champ du
  serveur d'essai (api.oauth.blink.com, rest-xxx.immedia-semi.com...) veut
  dire « serveurs officiels » : Watchium les choisit lui-meme (OAuth puis
  la region donnee par tier_info), le champ doit donc rester vide }
Function OfficialBlink(Const S : String) : Boolean;
Var L : String;
Begin
  L := LoS(S);
  OfficialBlink := (Pos('blink.com', L) > 0) Or (Pos('immedia-semi.com', L) > 0)
    Or (Pos('amazon.', L) > 0);
End;

Procedure AcctDialog(A : LongInt);
Var Y, H, K, Sel : LongInt; New_ : Boolean; Pw, Srv, Tst : String;
Begin
  New_ := A < 0;
  DTextN := 0;
  DAddText('Watchium se connecte comme l''application Blink : OAuth 2.0 avec PKCE (SHA-256), puis code de v'#130'rification ' +
    'envoy'#130' par courriel ou SMS si Amazon le demande.', 460);
  DAddText('Le mot de passe n''est jamais enregistr'#130' : seuls les jetons (chiffr'#130's) sont gard'#130's.', 460);
  DAddText('Serveurs : pour un vrai compte, choisir Amazon Blink (officiels) ; les adresses sont trouv'#130'es ' +
    'automatiquement. Le serveur d''essai ne sert qu''au simulateur.', 460);
  H := 10 + DTextN * 17 + 5 * 30 + 64;
  If New_ Then
  Begin
    If Not DlgCreate('Nouveau compte Amazon Blink', 480, H) Then Exit;
  End
  Else If Not DlgCreate('Compte Blink : ' + AcctLabel(A), 480, H) Then Exit;
  Y := 14 + DTextN * 17;
  DLabel('Libell'#130' :', 12, Y, 120);
  If New_ Then DEdit(0, 'Maison', 136, Y, 330, False) Else DEdit(0, Acc[A].Name, 136, Y, 330, False);
  Y := Y + 30;
  DLabel('Courriel :', 12, Y, 120);
  If New_ Then DEdit(1, '', 136, Y, 330, False) Else DEdit(1, Acc[A].Email, 136, Y, 330, False);
  Y := Y + 30;
  DLabel('Mot de passe :', 12, Y, 120);
  DEdit(2, '', 136, Y, 330, True);
  Y := Y + 30;
  { demande 320 : choix des serveurs au lieu d'une adresse a deviner }
  If New_ Then Srv := EnvBlink Else Srv := Acc[A].Server;
  If OfficialBlink(Srv) Then Srv := '';
  If Srv = '' Then Begin Sel := 0; Tst := 'http://10.0.2.2:8081'; End
  Else Begin Sel := 1; Tst := Srv; End;
  DLabel('Serveurs :', 12, Y, 120);
  DCombo(3, 'Amazon Blink (officiels, automatique)|Serveur d''essai (simulateur)', 136, Y, 330, Sel);
  Y := Y + 30;
  DLabel('Simulateur :', 12, Y, 120);
  DEdit(4, Tst, 136, Y, 330, False);
  If New_ Then DFocus := 1 Else DFocus := 2;
  DButtons('~Connecter', True);
  ModalLoop;
  DTextN := 0;
  If DlgRes <> 1 Then Begin DlgWipe; Exit; End;
  If TrimS(DVal[1]) = '' Then Begin DlgWipe; Err('Le courriel du compte est obligatoire.'); Exit; End;
  If DSel[3] = 1 Then
  Begin
    Srv := TrimS(DVal[4]);
    If OfficialBlink(Srv) Then Srv := ''
    Else If (LoS(Copy(Srv, 1, 7)) <> 'http://') And (LoS(Copy(Srv, 1, 8)) <> 'https://') Then
    Begin
      DlgWipe;
      Err('Adresse d''essai invalide : elle doit commencer par http:// ou https:// (ex. http://10.0.2.2:8081). ' +
        'Pour un vrai compte, choisir Amazon Blink (officiels).');
      Exit;
    End;
  End
  Else Srv := '';
  If New_ Then
  Begin
    A := NewAcct;
    If A < 0 Then Begin DlgWipe; Err('Trop de comptes.'); Exit; End;
    Acc[A].HwId := NewUuid;
  End
  Else If LoS(TrimS(DVal[1])) <> LoS(Acc[A].Email) Then
  Begin
    { autre courriel : les jetons de l'ancien ne valent plus }
    TokClear(Acc[A].TokA); TokClear(Acc[A].TokR);
    Acc[A].Region := ''; Acc[A].AcctId := ''; Acc[A].State := AS_OFF;
    AcctClear(A);
  End;
  Acc[A].Name := TrimS(DVal[0]);
  Acc[A].Email := TrimS(DVal[1]);
  If Srv <> Acc[A].Server Then
  Begin
    TokClear(Acc[A].TokA); TokClear(Acc[A].TokR); Acc[A].Region := ''; Acc[A].AcctId := '';
    If Acc[A].State = AS_OK Then Acc[A].State := AS_OFF;
  End;
  Acc[A].Server := Srv;
  Pw := DVal[2];
  DlgWipe;
  If Pw <> '' Then StartLogin(A, Pw)
  Else If Acc[A].TokR.N > 0 Then QueueHome(A);
  FillChar(Pw, SizeOf(Pw), 0);
  SaveNow;
  TreeBuild;
  K := A;
  SelKind := -1;
  SelNode(NK_ACCT, K);
End;

Procedure CamDialog(C : LongInt);
Var Y, F, K, L : LongInt; New_ : Boolean; Cm : TIpCam; S : String;
Const
  Lw = 104; Ew = 172; X2 = 300;
Begin
  New_ := C < 0;
  If New_ Then
  Begin
    FillChar(Cm, SizeOf(Cm), 0);
    Cm.Port := 80; Cm.Chan := 1; Cm.Interval := MaxL(200, OptSnapMs); Cm.RtspPort := 554; Cm.Stream := 1;
    Cm.Name := 'Cam'#130'ra';
    If SelKind = NK_FOLD Then F := SelIx
    Else If SelKind = NK_IPCAM Then F := IpCams[SelIx].Fold
    Else F := -1;
    If (F >= 0) And Folds[F].Used And Not Folds[F].Demo Then S := Folds[F].Name Else S := 'Mes cam'#130'ras';
  End
  Else
  Begin
    Cm := IpCams[C];
    S := Folds[MaxL(0, Cm.Fold)].Name;
  End;
  DTextN := 0;
  If Not DlgCreate('Cam'#130'ra IP', 600, 412) Then Exit;
  Y := 12;
  DLabel('Type :', 12, Y, Lw);
  DCombo(0, 'Reolink|TP-Link Tapo|Amcrest / Dahua|Axis|G'#130'n'#130'rique (JPEG, MJPEG, RTSP, ONVIF)', 12 + Lw, Y, Ew, Cm.Brand);
  DLabel('Nom :', X2, Y, Lw); DEdit(1, Cm.Name, X2 + Lw, Y, Ew + 10, False);
  Y := Y + 30;
  DLabel('Site :', 12, Y, Lw); DEdit(2, S, 12 + Lw, Y, Ew, False);
  DLabel('H'#147'te (adresse) :', X2, Y, Lw); DEdit(3, Cm.Host, X2 + Lw, Y, Ew + 10, False);
  Y := Y + 30;
  DLabel('Port HTTP :', 12, Y, Lw); DEdit(4, IStr(Cm.Port), 12 + Lw, Y, 70, False);
  DLabel('Canal :', X2, Y, Lw); DEdit(7, IStr(Cm.Chan), X2 + Lw, Y, 70, False);
  Y := Y + 30;
  DLabel('Utilisateur :', 12, Y, Lw); DEdit(5, Cm.User, 12 + Lw, Y, Ew, False);
  DLabel('Mot de passe :', X2, Y, Lw); DEdit(6, '', X2 + Lw, Y, Ew + 10, True);
  Y := Y + 30;
  DCheck(8, 'HTTPS (TLS)', 12, Y, 200, Cm.Proto = 1);
  DCheck(9, 'Flux secondaire (sous-flux)', X2, Y, 280, Cm.Stream = 1);
  Y := Y + 30;
  DLabel('Vue en direct :', 12, Y, Lw);
  DCombo(10, 'Automatique|Instantan'#130's JPEG|Flux MJPEG|Aucune', 12 + Lw, Y, Ew, Cm.Live);
  DLabel('Intervalle (ms) :', X2, Y, Lw); DEdit(11, IStr(Cm.Interval), X2 + Lw, Y, 70, False);
  Y := Y + 30;
  DLabel('Port ONVIF :', 12, Y, Lw); DEdit(12, IStr(Cm.OnvifPort), 12 + Lw, Y, 70, False);
  DLabel('Port RTSP :', X2, Y, Lw); DEdit(13, IStr(Cm.RtspPort), X2 + Lw, Y, 70, False);
  Y := Y + 30;
  DLabel('URL image :', 12, Y, Lw); DEdit(14, Cm.SnapUrl, 12 + Lw, Y, 470, False);
  Y := Y + 30;
  DLabel('URL MJPEG :', 12, Y, Lw); DEdit(15, Cm.MjpegUrl, 12 + Lw, Y, 470, False);
  Y := Y + 30;
  DLabel('URL RTSP :', 12, Y, Lw); DEdit(16, Cm.RtspUrl, 12 + Lw, Y, 470, False);
  Y := Y + 26;
  If New_ Then DLabel('(URL : type G'#130'n'#130'rique ; port ONVIF 0 : Tapo 2020, sinon non utilis'#130')', 12, Y, 576)
  Else DLabel('(mot de passe vide : inchang'#130' ; URL : type G'#130'n'#130'rique seulement)', 12, Y, 576);
  DFocus := 3;
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Begin DlgWipe; Exit; End;
  If (TrimS(DVal[3]) = '') And ((DSel[0] <> BR_GENERIC) Or (TrimS(DVal[14] + DVal[15] + DVal[16]) = '')) Then
  Begin
    DlgWipe;
    Err('Indiquez l''adresse (h'#147'te) de la cam'#130'ra.');
    Exit;
  End;
  If New_ Then
  Begin
    C := NewIpCam;
    If C < 0 Then Begin DlgWipe; Err('Trop de cam'#130'ras.'); Exit; End;
  End;
  IpCams[C].Brand := MaxL(0, MinL(NBrand - 1, DSel[0]));
  IpCams[C].Name := Copy(TrimS(DVal[1]), 1, 60);
  If IpCams[C].Name = '' Then IpCams[C].Name := TrimS(DVal[3]);
  S := TrimS(DVal[2]);
  If S = '' Then S := 'Mes cam'#130'ras';
  F := NewFold(Copy(S, 1, 60));
  If F < 0 Then F := 0;
  IpCams[C].Fold := F;
  IpCams[C].Host := Copy(TrimS(DVal[3]), 1, 80);
  L := Pos('://', IpCams[C].Host);
  If L > 0 Then Delete(IpCams[C].Host, 1, L + 2);
  L := Pos('/', IpCams[C].Host);
  If L > 0 Then IpCams[C].Host := Copy(IpCams[C].Host, 1, L - 1);
  IpCams[C].Proto := Ord(DChk[8]);
  K := SInt(TrimS(DVal[4]), 0);
  If (K <= 0) Or (K > 65535) Then If DChk[8] Then K := 443 Else K := 80;
  IpCams[C].Port := K;
  IpCams[C].User := Copy(TrimS(DVal[5]), 1, 40);
  If DVal[6] <> '' Then IpCams[C].Pass := Copy(DVal[6], 1, 64);
  IpCams[C].Chan := MaxL(1, SInt(TrimS(DVal[7]), 1));
  IpCams[C].Stream := Ord(DChk[9]);
  IpCams[C].Live := MaxL(0, MinL(3, DSel[10]));
  IpCams[C].Interval := MaxL(200, MinL(60000, SInt(TrimS(DVal[11]), 1000)));
  IpCams[C].OnvifPort := MaxL(0, MinL(65535, SInt(TrimS(DVal[12]), 0)));
  IpCams[C].RtspPort := SInt(TrimS(DVal[13]), 554);
  If (IpCams[C].RtspPort <= 0) Or (IpCams[C].RtspPort > 65535) Then IpCams[C].RtspPort := 554;
  IpCams[C].SnapUrl := Copy(TrimS(DVal[14]), 1, 180);
  IpCams[C].MjpegUrl := Copy(TrimS(DVal[15]), 1, 180);
  IpCams[C].RtspUrl := Copy(TrimS(DVal[16]), 1, 180);
  IpCams[C].State := 0; IpCams[C].Err := '';
  DlgWipe;
  WkDig[C].Valid := False; WkRlTok[C] := ''; WkOnvSnap[C] := '';
  IpPend[C] := False;
  For K := 0 To MaxFold - 1 Do
    If Folds[K].Used And Not Folds[K].Demo Then
    Begin
      L := 0;
      For Y := 0 To MaxIpCam - 1 Do If IpCams[Y].Used And (IpCams[Y].Fold = K) Then Inc(L);
      If L = 0 Then Folds[K].Used := False;
    End;
  SaveNow;
  TreeBuild;
  SelKind := -1;
  SelNode(NK_IPCAM, C);
  QueueIpSnap(C, True);
End;

Procedure OptDialog;
Begin
  DTextN := 0;
  If Not DlgCreate('Pr'#130'f'#130'rences de Watchium', 500, 236) Then Exit;
  DLabel('Actualiser les comptes Blink toutes les (min, 0 : jamais) :', 12, 12, 380);
  DEdit(0, IStr(OptAutoMin), 400, 12, 80, False);
  DLabel('Intervalle des instantan'#130's des nouvelles cam'#130'ras (ms) :', 12, 44, 380);
  DEdit(1, IStr(OptSnapMs), 400, 44, 80, False);
  DLabel('Lecteur vid'#130'o (clips MP4) :', 12, 76, 200);
  DEdit(2, OptVidPlay, 220, 76, 260, False);
  DCheck(3, 'Mode d'#130'monstration (compte et cam'#130'ras fictifs)', 12, 110, 470, OptDemo);
  DCheck(4, 'Barre d''outils', 12, 136, 230, OptToolbar);
  DCheck(5, 'Barre d'''#130'tat', 250, 136, 230, OptStatus);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  OptAutoMin := MaxL(0, MinL(1440, SInt(TrimS(DVal[0]), 15)));
  OptSnapMs := MaxL(200, MinL(60000, SInt(TrimS(DVal[1]), 1000)));
  OptVidPlay := TrimS(DVal[2]);
  OptToolbar := DChk[4];
  OptStatus := DChk[5];
  If DChk[3] <> OptDemo Then SetDemo(DChk[3]);
  Layout;
  SyncScroll;
  UpdateMenus;
  Redraw;
  SaveNow;
End;

{ journal des echanges : boite avec une liste }
Procedure LogDialog;
Var K, Lb, N : LongInt;
Begin
  DTextN := 0;
  If Not DlgCreate('Journal des '#130'changes (sans mot de passe ni jeton)', 600, 380) Then Exit;
  Lb := DMake(WC_LISTBOX, '', WS_TABSTOP, 10, 10, 580, 314, 120);
  Lock;
  N := LogCnt;
  For K := 0 To N - 1 Do
    Dummy0 := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(LogL[(LogHead + K) Mod MaxLog]));
  Unlock;
  If N > 0 Then Dummy0 := WinSendMsg(Lb, LM_SELECTITEM, N - 1, 1);
  DCtl[0] := Lb;
  DButtons('Fermer', False);
  ModalLoop;
End;

{ ==================================================================== }
{ Textes d'aide                                                         }
{ ==================================================================== }

Procedure HelpUse;
Begin
  TextBox('Utilisation de Watchium',
    'L''arbre de gauche montre les comptes Amazon Blink (avec leurs syst'#138'mes et leurs cam'#130'ras) et les sites de ' +
    'cam'#130'ras IP. Un compte, un syst'#138'me ou un site affiche la mosa'#139'que de ses cam'#130'ras ; une cam'#130'ra ' +
    'affiche son image et la liste de ses clips.',
    'Double-clic sur une vignette : vue de la cam'#130'ra. Clic droit dans l''arbre : menu contextuel (ajouter, propri'#130't'#130's, ' +
    'actualiser, supprimer, armer, aper'#135'u).',
    'Cam'#130'ra IP : Direct montre le flux MJPEG ou des instantan'#130's JPEG ; Extrait 10 s enregistre le flux RTSP ' +
    '(H.264) dans un fichier MP4 lu par le lecteur vid'#130'o.',
    'Clips : Entr'#130'e ou double-clic t'#130'l'#130'charge le clip MP4 dans le dossier CLIPS puis l''ouvre dans le lecteur ' +
    'vid'#130'o (VIDPLAY.EXE).',
    'Touches : F2 aper'#135'u, F5 actualiser, F6 vue en direct, Haut/Bas dans l''arbre, Gauche/Droite r'#130'duire/d'#130'velopper, ' +
    'Suppr supprimer, F3 quitter.',
    'Configuration : ' + IniPath + ' ; clips : ' + ClipDir);
End;

Procedure HelpServices;
Begin
  TextBox('Services pris en charge',
    'Amazon Blink (API non officielle, comme BlinkPy) : connexion OAuth 2.0 + PKCE et code de v'#130'rification, ' +
    'syst'#138'mes armer/d'#130'sarmer, cam'#130'ras, Mini et sonnettes, vignettes, nouvel aper'#135'u, d'#130'tection de mouvement, ' +
    'liste et t'#130'l'#130'chargement des clips MP4. La vue en direct de Blink (protocole immis) n''est pas prise en charge.',
    'Reolink : API JSON (Login, Snap, Search, Download) et RTSP /h264Preview_01_main ou _sub.',
    'TP-Link Tapo : RTSP /stream1 et /stream2 (port 554), ONVIF (port 2020) pour l''image fixe quand la cam'#130'ra la donne.',
    'Amcrest / Dahua : snapshot.cgi, mjpg/video.cgi et RTSP /cam/realmonitor (authentification Digest). Axis : VAPIX ' +
    'jpg/image.cgi, mjpg/video.cgi, RTSP axis-media.',
    'G'#130'n'#130'rique : adresse d''une image JPEG, d''un flux MJPEG ou RTSP, ou ONVIF (GetSnapshotUri). La d'#130'couverte ' +
    'WS-Discovery n''est pas offerte (pas de multidiffusion dans TCPIP32).',
    'Watchium a '#130't'#130' essay'#130' avec des simulateurs de ces services, pas avec de vrais comptes ni de vraies cam'#130'ras.');
End;

Procedure HelpSecurity;
Begin
  TextBox('S'#130'curit'#130' des comptes',
    'Le mot de passe Blink sert une seule fois '#133' la connexion et n''est jamais enregistr'#130'. Watchium garde le jeton ' +
    'd''acc'#138's, le jeton de renouvellement et leur '#130'ch'#130'ance, chiffr'#130's.',
    'Les mots de passe des cam'#130'ras IP sont chiffr'#130's dans WATCHIUM.INI (flux SHA-256 avec une cl'#130' al'#130'atoire de ' +
    '32 octets dans WATCHIUM.CLE). Qui lit les deux fichiers peut les retrouver : prot'#130'gez le disque.',
    'Aucun mot de passe, jeton ni code n''est '#130'crit dans le journal ni sur COM1 ; le journal ne garde que la m'#130'thode, ' +
    'l''h'#147'te, le chemin et le code de r'#130'ponse.',
    'HTTPS passe par TLS32 ; TLS32 ne v'#130'rifie pas la cha'#140'ne de certificats du serveur.',
    'Cam'#130'ras IP en HTTP : Digest (MD5) n''envoie pas le mot de passe, Basic l''envoie en clair ; images et vid'#130'os ' +
    'circulent en clair sur le r'#130'seau local.',
    '');
End;

Procedure HelpAbout;
Begin
  TextBox('Informations sur le produit',
    AppVer,
    'Cam'#130'ras de surveillance pour OS2-Zero, '#130'crit en Pascal et compil'#130' par OS2PC.',
    'Logique de l''API Blink d''apr'#138's BlinkPy (licence MIT).',
    'Amazon Blink, Reolink, TP-Link Tapo, Amcrest, Dahua et Axis sont des marques de leurs propri'#130'taires ; Watchium ' +
    'n''est li'#130' '#133' aucun d''eux.',
    'Sylvain Maltais - www.gladir.com/os2-0', '');
End;

{ ==================================================================== }
{ Resultats du fil de travail                                           }
{ ==================================================================== }

Procedure TakeImg(Sl : LongInt; Var Img : TImg);
Begin
  If Img.P = Nil Then Exit;
  ImgCopy(Img, Slots[Sl]);
  SlotAt[Sl] := NowSec;
  ImgFree(Img);
End;

Procedure ApplyResult(Var R : TRes);
Var A, K, Sl : LongInt; Vis : Boolean;
Begin
  A := R.Acct;
  Case R.Kind Of
    J_BLOGIN, J_B2FA :
      If (A >= 0) And Acc[A].Used Then
      Begin
        If R.Ok And (R.I1 = 2) Then
        Begin
          Acc[A].State := AS_2FA;
          SetStatus('Amazon Blink demande un code de v'#130'rification');
          Dummy0 := WinPostMsg(MainWnd, WM_ASKCODE, A, 0);
        End
        Else If R.Ok Then
        Begin
          Acc[A].State := AS_OK; Acc[A].Err := '';
          SaveNow;
          SetStatus('Compte connect'#130' : ' + AcctLabel(A));
          QueueHome(A);
        End
        Else
        Begin
          If R.Kind = J_B2FA Then Acc[A].State := AS_2FA Else Acc[A].State := AS_ERR;
          Acc[A].Err := Copy(R.Msg, 1, 120);
          ErrText := 'Compte ' + AcctLabel(A) + ' : ' + R.Msg;
          If R.Kind = J_B2FA Then ErrText := ErrText + ' (Comptes, Code de v'#130'rification pour recommencer)';
          Dummy0 := WinPostMsg(MainWnd, WM_SHOWERR, 0, 0);
        End;
        TreeBuild;
        Redraw;
      End;
    J_BTOKENS : ConfigDirty := True;
    J_BHOME :
      If (A >= 0) And Acc[A].Used Then
      Begin
        If R.Ok Then
        Begin
          Acc[A].State := AS_OK; Acc[A].Err := '';
          ParseHome(A, R.Body);
          If R.Msg <> '' Then SetStatus(R.Msg) Else SetStatus('Compte actualis'#130' : ' + AcctLabel(A));
          { un nouvel apercu : la vignette a change }
        End
        Else
        Begin
          Acc[A].State := AS_ERR;
          Acc[A].Err := Copy(R.Msg, 1, 120);
          SetStatus(AcctLabel(A) + ' : ' + R.Msg);
        End;
        TreeBuild;
        If ((SelKind = NK_BCAM) And Not BCams[MaxL(0, SelIx)].Used) Or ((SelKind = NK_NET) And Not Nets[MaxL(0, SelIx)].Used) Then
        Begin
          SelKind := NK_NONE; SelIx := -1; ViewMode := VM_WELCOME;
        End;
        If ViewMode = VM_MOSAIC Then MosBuild;
        CamButtons; Layout; SyncScroll; UpdateMenus;
        Redraw;
      End;
    J_BTHUMB :
      Begin
        K := R.Cam;
        If (K >= 0) And (K < MaxBCam) Then
        Begin
          ThumbPend[K] := False;
          If R.Ok And BCams[K].Used And (BCams[K].Acct = A) Then
          Begin
            TakeImg(K, R.Img);
            BCams[K].ThumbGot := R.S1;
            If (SelKind = NK_BCAM) And (SelIx = K) And (ClipSel < 0) Then
            Begin
              ShowSlot;
              DrawLiveNow;
            End
            Else If ViewMode = VM_MOSAIC Then DrawTilesNow;
          End
          Else If Not R.Ok Then
          Begin
            BCams[K].ThumbGot := BCams[K].Thumb;
            SetStatus('Vignette de ' + BCams[K].Name + ' : ' + R.Msg);
          End;
        End;
      End;
    J_BCLIPTHUMB :
      If R.Ok And (ViewMode = VM_CAMERA) And (R.Gen = UiGen) And (ClipSel >= 0) And (ClipSel < ClipVN) And
         (ClipView[ClipSel] = R.Cam) Then
      Begin
        ImgCopy(R.Img, ViewImg);
        ViewWhat := '';
        DrawLiveNow;
      End;
    J_BMEDIA, J_IPCLIPS :
      Begin
        ClipBusy := False;
        If R.Ok Then
        Begin
          If (R.Kind = J_BMEDIA) And (ClipAcct = A) Then ParseClips(R.Body, -1)
          Else If (R.Kind = J_IPCLIPS) And (ClipIp = R.Cam) Then ParseClips(R.Body, R.Cam);
          If R.Msg <> '' Then SetStatus(R.Msg) Else SetStatus(IStr(ClipN) + ' clip(s)');
        End
        Else SetStatus('Clips : ' + R.Msg);
        ClipFilter;
        SyncScroll; UpdateMenus;
        Redraw;
      End;
    J_BCLIP, J_IPCLIP, J_RTSPREC :
      Begin
        If R.Ok Then
        Begin
          If R.Kind = J_RTSPREC Then
          Begin
            If (ClipIp = R.Cam) And (ClipN < MaxClip - 1) Then
            Begin
              For K := ClipN Downto 1 Do Clips[K] := Clips[K - 1];
              FillChar(Clips[0], SizeOf(TClip), 0);
              Clips[0].Id := Copy(R.S1, Length(R.S1) - 11, 12);
              Clips[0].At := NowSec - 10; Clips[0].Dur := 10;
              Clips[0].Src := 'Extrait RTSP';
              Clips[0].Local := R.S1;
              Clips[0].Cam := IStr(R.Cam);
              Clips[0].CamName := IpCams[R.Cam].Name;
              Inc(ClipN);
              ClipFilter;
            End;
            SetStatus(R.Msg + ' : ' + R.S1);
          End
          Else
          Begin
            For K := 0 To ClipN - 1 Do
              If (ClipFile(K, 'B') = R.S1) Or (ClipFile(K, 'R') = R.S1) Then Clips[K].Local := R.S1;
            SetStatus('Clip t'#130'l'#130'charg'#130' : ' + R.S1);
          End;
          Redraw;
          If (R.Gen = 1) Or (R.Kind = J_RTSPREC) Then RunVidplay(R.S1);
        End
        Else
        Begin
          ErrText := R.Msg;
          Dummy0 := WinPostMsg(MainWnd, WM_SHOWERR, 0, 0);
        End;
      End;
    J_IPSNAP, J_IPTEST :
      Begin
        K := R.Cam;
        If (K >= 0) And (K < MaxIpCam) And IpCams[K].Used Then
        Begin
          IpPend[K] := False;
          Sl := MaxBCam + K;
          If R.Ok Then
          Begin
            TakeImg(Sl, R.Img);
            IpCams[K].State := 1; IpCams[K].Err := '';
          End
          Else
          Begin
            IpCams[K].State := 2; IpCams[K].Err := Copy(R.Msg, 1, 120);
          End;
          Vis := (SelKind = NK_IPCAM) And (SelIx = K);
          If Vis And R.Ok And Not LiveOn Then Begin ShowSlot; DrawLiveNow; End;
          If R.Kind = J_IPTEST Then
          Begin
            If R.Ok Then SetStatus(IpCams[K].Name + ' : la cam'#130'ra r'#130'pond (image re'#135'ue)')
            Else
            Begin
              ErrText := IpCams[K].Name + ' : ' + R.Msg;
              Dummy0 := WinPostMsg(MainWnd, WM_SHOWERR, 0, 0);
            End;
            Redraw;
          End
          Else If Not R.Ok Then
          Begin
            SetStatus(IpCams[K].Name + ' : ' + R.Msg);
            If ViewMode = VM_MOSAIC Then DrawTilesNow Else If Vis Then Redraw;
          End
          Else If ViewMode = VM_MOSAIC Then DrawTilesNow;
        End;
      End;
    J_LIVE :
      Begin
        Lock; Vis := (R.Gen = LvGen) And LvOn; Unlock;
        If Vis And (SelKind = NK_IPCAM) And (SelIx = R.Cam) Then
        Begin
          If R.Ok Then
          Begin
            TakeImg(MaxBCam + R.Cam, R.Img);
            If IpCams[R.Cam].State <> 1 Then Begin IpCams[R.Cam].State := 1; IpCams[R.Cam].Err := ''; Redraw; End;
            ShowSlot;
            DrawLiveNow;
          End
          Else
          Begin
            If IpCams[R.Cam].Err <> Copy(R.Msg, 1, 120) Then
            Begin
              IpCams[R.Cam].State := 2; IpCams[R.Cam].Err := Copy(R.Msg, 1, 120);
              Redraw;
            End;
            SetStatus(IpCams[R.Cam].Name + ' : ' + R.Msg);
          End;
        End;
        Lock; LvFree := True; Unlock;
      End;
  End;
  ImgFree(R.Img);
  BufFree(R.Body);
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure DoCmd(C : LongInt); Forward;

Procedure AskCode(A : LongInt);
Var S : String; J : TJob;
Begin
  If (A < 0) Or Not Acc[A].Used Then Exit;
  S := '';
  If Not InputBox('Code de v'#130'rification - ' + AcctLabel(A),
    'Amazon Blink a envoy'#130' un code de v'#130'rification par courriel ou par SMS. Entrez-le pour terminer la connexion.',
    'Code :', S, False) Then
  Begin
    SetStatus('Connexion en attente du code (Comptes, Code de v'#130'rification)');
    Exit;
  End;
  If TrimS(S) = '' Then Exit;
  JobInit(J, J_B2FA, A, -1);
  J.S1 := TrimS(S);
  FillChar(S, SizeOf(S), 0);
  Acc[A].State := AS_BUSY;
  Dummy0 := Ord(JobPush(J));
  FillChar(J, SizeOf(J), 0);
  SetStatus('V'#130'rification du code...');
  Redraw;
End;

Procedure CamInfo;
Var S1, S2, S3, S4, S5, S6 : String; C : LongInt;
Begin
  If SelKind = NK_BCAM Then
  Begin
    C := SelIx;
    S1 := 'Cam'#130'ra Blink : ' + BCams[C].Name + ' (genre ' + BCams[C].PType + ', identifiant ' + BCams[C].Id + ')';
    S2 := 'Syst'#138'me : ' + Nets[MaxL(0, BCams[C].Net)].Name + ', compte ' + AcctLabel(BCams[C].Acct);
    If BCams[C].Online Then S3 := 'En ligne' Else S3 := 'Hors ligne';
    If BCams[C].Motion Then S3 := S3 + ', d'#130'tection de mouvement active' Else S3 := S3 + ', d'#130'tection de mouvement inactive';
    S4 := 'Piles : ' + BCams[C].Battery + ', temp'#130'rature : ' + IStr(BCams[C].Temp) + #248'F, signal Wi-Fi : ' +
      IStr(BCams[C].Wifi) + '/5';
    S5 := 'Num'#130'ro de s'#130'rie : ' + BCams[C].Serial + ', micrologiciel : ' + BCams[C].Fw;
    If SlotAt[C] > 0 Then S6 := 'Derni'#138're vignette : ' + SecText(SlotAt[C]) Else S6 := 'Aucune vignette';
  End
  Else If SelKind = NK_IPCAM Then
  Begin
    C := SelIx;
    S1 := 'Cam'#130'ra ' + BrandName[IpCams[C].Brand] + ' : ' + IpCams[C].Name + ', site ' + Folds[MaxL(0, IpCams[C].Fold)].Name;
    S2 := 'Adresse : ' + IpBase(IpCams[C]) + ', canal ' + IStr(IpCams[C].Chan);
    If IpCams[C].User <> '' Then S2 := S2 + ', utilisateur ' + IpCams[C].User + ' (mot de passe chiffr'#130')';
    S3 := 'Image fixe : ' + SnapOf(IpCams[C]);
    If (IpCams[C].Brand = BR_REOLINK) Then S3 := 'Image fixe : ' + IpBase(IpCams[C]) + '/cgi-bin/api.cgi?cmd=Snap (jeton de Login)'
    Else If (IpCams[C].Brand = BR_TAPO) Or (SnapOf(IpCams[C]) = '') Then S3 := 'Image fixe : ONVIF GetSnapshotUri';
    If MjpegOf(IpCams[C]) <> '' Then S4 := 'Flux MJPEG : ' + MjpegOf(IpCams[C]) Else S4 := 'Flux MJPEG : aucun';
    S5 := 'Flux RTSP : ' + RtspOf(IpCams[C]);
    If IpCams[C].State = 2 Then S6 := 'Derni'#138're erreur : ' + IpCams[C].Err
    Else If SlotAt[MaxBCam + C] > 0 Then S6 := 'Derni'#138're image : ' + SecText(SlotAt[MaxBCam + C])
    Else S6 := '';
  End
  Else Exit;
  If IsDemoCam(SelKind, SelIx) Then S6 := 'Cam'#130'ra de d'#130'monstration : images dessin'#130'es par Watchium.';
  TextBox('Informations', S1, S2, S3, S4, S5, S6);
End;

Procedure ClipInfo;
Var K : LongInt; S : String;
Begin
  If (ClipSel < 0) Or (ClipSel >= ClipVN) Then Exit;
  K := ClipView[ClipSel];
  If Clips[K].Local <> '' Then S := 'Fichier local : ' + Clips[K].Local Else S := 'Pas encore t'#130'l'#130'charg'#130;
  TextBox('Clip', 'Cam'#130'ra : ' + Clips[K].CamName, 'Date : ' + SecText(Clips[K].At),
    'Dur'#130'e : ' + IStr(Clips[K].Dur) + ' s, origine : ' + Clips[K].Src, 'Identifiant : ' + Clips[K].Id, S, '');
End;

{ lecture ou telechargement du clip choisi }
Procedure PlayClipSel(Play : Boolean);
Var K : LongInt; J : TJob;
Begin
  If (ClipSel < 0) Or (ClipSel >= ClipVN) Then Exit;
  K := ClipView[ClipSel];
  Clips[K].Watched := True;
  If IsDemoCam(SelKind, SelIx) Then
  Begin
    LiveOn := False;
    PlayOn := True; PlayClip := K; PlayT0 := MsCount; PlayDur := MaxL(5, Clips[K].Dur);
    PlayScene := SceneOf(SelKind, SelIx);
    SetStatus('Lecture du clip de d'#130'monstration du ' + SecText(Clips[K].At));
    Redraw;
    Exit;
  End;
  If (Clips[K].Local <> '') And FExists(Clips[K].Local) Then
  Begin
    If Play Then RunVidplay(Clips[K].Local) Else SetStatus('D'#130'j'#133' t'#130'l'#130'charg'#130' : ' + Clips[K].Local);
    Exit;
  End;
  If SelKind = NK_BCAM Then
  Begin
    BJob(J, J_BCLIP, SelIx);
    J.S1 := Clips[K].Url;
    J.S2 := ClipFile(K, 'B');
  End
  Else
  Begin
    If Clips[K].Url = '' Then Exit;
    JobInit(J, J_IPCLIP, -1, SelIx);
    J.Ip := IpCams[SelIx];
    J.S1 := Clips[K].Url;
    J.S2 := ClipFile(K, 'R');
  End;
  J.Gen := Ord(Play);
  If JobPush(J) Then SetStatus('T'#130'l'#130'chargement du clip du ' + SecText(Clips[K].At) + '...');
  FillChar(J.Ip.Pass, SizeOf(J.Ip.Pass), 0);
End;

{ choix d'un clip : apercu (vignette du clip) }
Procedure ClipPick(N : LongInt);
Var K : LongInt; J : TJob;
Begin
  If (N < 0) Or (N >= ClipVN) Then Exit;
  ClipSel := N;
  If ClipSel < ClipTop Then ClipTop := ClipSel;
  If ClipSel >= ClipTop + ClRows Then ClipTop := ClipSel - ClRows + 1;
  K := ClipView[N];
  If IsDemoCam(SelKind, SelIx) Then
  Begin
    LiveOn := False; PlayOn := False;
    DrawScene(ViewImg, SceneOf(SelKind, SelIx), Clips[K].At, 0, True, CamName(SelKind, SelIx));
    ViewWhat := '';
  End
  Else If (SelKind = NK_BCAM) And (Clips[K].Thumb <> '') Then
  Begin
    BJob(J, J_BCLIPTHUMB, SelIx);
    J.Cam := K;
    J.S1 := Clips[K].Thumb;
    J.Gen := UiGen;
    Dummy0 := Ord(JobPush(J));
  End;
  SyncScroll;
  UpdateMenus;
  Redraw;
End;

Procedure DeleteSel;
Var K, A : LongInt;
Begin
  Case SelKind Of
    NK_ACCT, NK_NET, NK_BCAM :
      Begin
        A := SelAcct;
        If Ask('Supprimer le compte ' + AcctLabel(A) + ' de Watchium ? Ses jetons sont effac'#130's.', AppName,
           MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        LiveStop;
        If Acc[A].Demo Then Begin SetDemo(False); SaveNow; Exit; End;
        AcctClear(A);
        FillChar(Acc[A], SizeOf(TAcct), 0);
        If ClipAcct = A Then Begin ClipAcct := -1; ClipN := 0; End;
      End;
    NK_IPCAM :
      Begin
        K := SelIx;
        If Ask('Supprimer la cam'#130'ra ' + IpCams[K].Name + ' ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        LiveStop;
        A := IpCams[K].Fold;
        FillChar(IpCams[K], SizeOf(TIpCam), 0);
        ImgFree(Slots[MaxBCam + K]); SlotAt[MaxBCam + K] := 0;
        If ClipIp = K Then Begin ClipIp := -1; ClipN := 0; End;
        If (A >= 0) And Folds[A].Used Then
        Begin
          Folds[A].Used := False;
          For K := 0 To MaxIpCam - 1 Do If IpCams[K].Used And (IpCams[K].Fold = A) Then Folds[A].Used := True;
        End;
      End;
    NK_FOLD :
      Begin
        If Ask('Supprimer le site ' + Folds[SelIx].Name + ' et ses cam'#130'ras ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        LiveStop;
        If Folds[SelIx].Demo Then Begin SetDemo(False); SaveNow; Exit; End;
        For K := 0 To MaxIpCam - 1 Do
          If IpCams[K].Used And (IpCams[K].Fold = SelIx) Then
          Begin
            FillChar(IpCams[K], SizeOf(TIpCam), 0);
            ImgFree(Slots[MaxBCam + K]); SlotAt[MaxBCam + K] := 0;
          End;
        Folds[SelIx].Used := False;
      End;
  Else
    Exit;
  End;
  SaveNow;
  TreeBuild;
  SelKind := NK_NONE; SelIx := -1;
  If RowN > 0 Then SelNode(Rows[0].Kind, Rows[0].Ix)
  Else Begin ViewMode := VM_WELCOME; CamButtons; Layout; SyncScroll; UpdateMenus; Redraw; End;
End;

Procedure ArmSel(On : Boolean);
Var N, A : LongInt; J : TJob;
Begin
  N := SelNet;
  If N < 0 Then Exit;
  A := Nets[N].Acct;
  If Acc[A].Demo Then
  Begin
    Nets[N].Armed := On;
    If On Then SetStatus('Syst'#138'me arm'#130' : ' + Nets[N].Name) Else SetStatus('Syst'#138'me d'#130'sarm'#130' : ' + Nets[N].Name);
    Redraw;
    Exit;
  End;
  JobInit(J, J_BARM, A, -1);
  J.I1 := Ord(On); J.S2 := Nets[N].Id; J.S4 := Nets[N].Name;
  If JobPush(J) Then
    If On Then SetStatus('Armement de ' + Nets[N].Name + '...') Else SetStatus('D'#130'sarmement de ' + Nets[N].Name + '...');
End;

Procedure SnapSel;
Var J : TJob; Sl : LongInt;
Begin
  If (SelKind <> NK_BCAM) And (SelKind <> NK_IPCAM) Then Exit;
  Sl := SlotOf(SelKind, SelIx);
  If IsDemoCam(SelKind, SelIx) Then
  Begin
    DemoFrame(SelKind, SelIx, Slots[Sl], MsCount);
    SlotAt[Sl] := NowSec;
    ClipSel := -1; PlayOn := False;
    ShowSlot;
    SetStatus('Nouvel aper'#135'u : ' + CamName(SelKind, SelIx));
    Redraw;
    Exit;
  End;
  ClipSel := -1;
  If SelKind = NK_BCAM Then
  Begin
    If Not BCams[SelIx].Online Then Begin Err('La cam'#130'ra est hors ligne.'); Exit; End;
    BJob(J, J_BSNAP, SelIx);
    If JobPush(J) Then SetStatus('Demande d''un nouvel aper'#135'u '#133' ' + BCams[SelIx].Name + '...');
  End
  Else
  Begin
    IpPend[SelIx] := False;
    QueueIpSnap(SelIx, False);
    SetStatus('Image de ' + IpCams[SelIx].Name + '...');
  End;
  Redraw;
End;

Procedure LiveToggle;
Begin
  If SelKind = NK_BCAM Then
  Begin
    If IsDemoCam(SelKind, SelIx) Then
    Begin
      LiveOn := Not LiveOn; PlayOn := False; ClipSel := -1;
      If Not LiveOn Then ShowSlot;
      Redraw; UpdateMenus;
      Exit;
    End;
    Info('La vue en direct de Blink passe par le protocole propri'#130'taire immis, que Watchium ne prend pas en charge. ' +
      'Utilisez Nouvel aper'#135'u (F2) pour une image r'#130'cente, ou les clips.');
    Exit;
  End;
  If SelKind <> NK_IPCAM Then Exit;
  If LiveOn Then Begin LiveStop; SetStatus('Vue en direct arr'#136't'#130'e'); End
  Else
  Begin
    ClipSel := -1;
    LiveStart;
  End;
  Redraw;
  UpdateMenus;
End;

Procedure RecSel;
Var J : TJob; K : LongInt;
Begin
  If SelKind <> NK_IPCAM Then Exit;
  If IpCams[SelIx].Demo Then
  Begin
    If (ClipIp = SelIx) And (ClipN < MaxClip - 1) Then
    Begin
      For K := ClipN Downto 1 Do Clips[K] := Clips[K - 1];
      FillChar(Clips[0], SizeOf(TClip), 0);
      Clips[0].Id := 'extrait' + IStr(MsCount And $FFFF);
      Clips[0].At := NowSec; Clips[0].Dur := 10; Clips[0].Src := 'Extrait';
      Clips[0].Cam := IStr(SelIx); Clips[0].CamName := IpCams[SelIx].Name;
      Inc(ClipN);
      ClipFilter;
      SyncScroll;
      Redraw;
    End;
    SetStatus('Extrait de d'#130'monstration ajout'#130' '#133' la liste');
    Exit;
  End;
  If RtspOf(IpCams[SelIx]) = '' Then Begin Err('Aucune adresse RTSP pour cette cam'#130'ra.'); Exit; End;
  JobInit(J, J_RTSPREC, -1, SelIx);
  J.Ip := IpCams[SelIx];
  J.I1 := 10;
  J.S2 := ClipDir + 'R' + Copy(Md5Hex(IpCams[SelIx].Name + IStr(NowSec)), 1, 7) + '.MP4';
  If JobPush(J) Then SetStatus('Extrait RTSP de 10 s : ' + IpCams[SelIx].Name + '...');
  FillChar(J.Ip.Pass, SizeOf(J.Ip.Pass), 0);
End;

Procedure MotionSel;
Var J : TJob;
Begin
  If SelKind <> NK_BCAM Then Exit;
  If IsDemoCam(SelKind, SelIx) Then
  Begin
    BCams[SelIx].Motion := Not BCams[SelIx].Motion;
    Redraw; UpdateMenus;
    Exit;
  End;
  BJob(J, J_BMOTION, SelIx);
  J.I1 := Ord(Not BCams[SelIx].Motion);
  If JobPush(J) Then SetStatus('D'#130'tection de mouvement : ' + BCams[SelIx].Name + '...');
End;

Procedure RefreshSel;
Var K : LongInt;
Begin
  Case SelKind Of
    NK_ACCT, NK_NET, NK_BCAM :
      Begin
        K := SelAcct;
        If Acc[K].Demo Then
        Begin
          For K := 0 To MaxBCam - 1 Do
            If BCams[K].Used And Acc[BCams[K].Acct].Demo Then
            Begin
              DemoFrame(NK_BCAM, K, Slots[K], MsCount); SlotAt[K] := NowSec;
            End;
          If SelKind = NK_BCAM Then ShowSlot;
        End
        Else
        Begin
          If Acc[K].TokR.N = 0 Then Begin AcctDialog(K); Exit; End;
          QueueHome(K);
          If SelKind = NK_BCAM Then LoadClips(True);
        End;
      End;
    NK_FOLD :
      For K := 0 To MaxIpCam - 1 Do
        If IpCams[K].Used And (IpCams[K].Fold = SelIx) Then QueueIpSnap(K, False);
    NK_IPCAM :
      Begin
        If Not LiveOn Then QueueIpSnap(SelIx, False);
        LoadClips(True);
      End;
  End;
  SetStatus('Actualisation...');
  Redraw;
End;

Procedure ExpandAll(On : Boolean);
Var K : LongInt;
Begin
  For K := 0 To MaxAcct - 1 Do Acc[K].Open := On;
  For K := 0 To MaxNet - 1 Do Nets[K].Open := On;
  For K := 0 To MaxFold - 1 Do Folds[K].Open := On;
  ConfigDirty := True;
  TreeBuild; SyncScroll; Redraw;
End;

Procedure ParentSel;
Begin
  If SelKind = NK_BCAM Then
  Begin
    If BCams[SelIx].Net >= 0 Then SelNode(NK_NET, BCams[SelIx].Net) Else SelNode(NK_ACCT, BCams[SelIx].Acct);
  End
  Else If SelKind = NK_IPCAM Then SelNode(NK_FOLD, IpCams[SelIx].Fold);
End;

Procedure DoCmd(C : LongInt);
Var A : LongInt;
Begin
  Case C Of
    CM_NEWACCT : AcctDialog(-1);
    CM_NEWCAM : CamDialog(-1);
    CM_SAVE : Begin SaveNow; SetStatus('Configuration enregistr'#130'e : ' + IniPath); End;
    CM_LOGWIN : LogDialog;
    CM_QUIT : Dummy0 := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_CONNECT, CM_ACCTPROP :
      Begin
        A := SelAcct;
        If (A >= 0) And Not Acc[A].Demo Then AcctDialog(A);
      End;
    CM_CODE : AskCode(SelAcct);
    CM_LOGOUT :
      Begin
        A := SelAcct;
        If (A >= 0) And Not Acc[A].Demo Then
        Begin
          TokClear(Acc[A].TokA); TokClear(Acc[A].TokR); Acc[A].Expire := 0;
          Acc[A].State := AS_OFF;
          AcctClear(A);
          SaveNow;
          TreeBuild;
          Reselect;
          SetStatus('Compte d'#130'connect'#130' (jetons effac'#130's) : ' + AcctLabel(A));
        End;
      End;
    CM_ACCTDEL, CM_CAMDEL : DeleteSel;
    CM_REFRESH : RefreshSel;
    CM_ARM : ArmSel(True);
    CM_DISARM : ArmSel(False);
    CM_LIVE : LiveToggle;
    CM_SNAP : SnapSel;
    CM_REC : RecSel;
    CM_MOTION : MotionSel;
    CM_CAMINFO : CamInfo;
    CM_CAMTEST :
      If (SelKind = NK_IPCAM) And Not IpCams[SelIx].Demo Then
      Begin
        QueueIpSnap(SelIx, True);
        SetStatus('Essai de ' + IpCams[SelIx].Name + '...');
      End;
    CM_CAMPROP : If (SelKind = NK_IPCAM) And Not IpCams[SelIx].Demo Then CamDialog(SelIx);
    CM_MOSAIC : ParentSel;
    CM_TILE0, CM_TILE1, CM_TILE2 :
      Begin
        OptTileSz := C - CM_TILE0;
        Layout; SyncScroll; UpdateMenus; Redraw;
        ConfigDirty := True;
      End;
    CM_TOOLBAR, CM_STATUS :
      Begin
        If C = CM_TOOLBAR Then OptToolbar := Not OptToolbar Else OptStatus := Not OptStatus;
        Layout; SyncScroll; UpdateMenus; Redraw;
        ConfigDirty := True;
      End;
    CM_EXPAND : ExpandAll(True);
    CM_COLLAPSE : ExpandAll(False);
    CM_CLIPS : Begin LoadClips(True); SyncScroll; Redraw; End;
    CM_PLAY : PlayClipSel(True);
    CM_DOWNLOAD : PlayClipSel(False);
    CM_CLIPINFO : ClipInfo;
    CM_OPTIONS : OptDialog;
    CM_DEMO : Begin SetDemo(Not OptDemo); SaveNow; End;
    CM_HELP : HelpUse;
    CM_SERVICES : HelpServices;
    CM_SECURITY : HelpSecurity;
    CM_ABOUT : HelpAbout;
  End;
  UpdateMenus;
End;

{ ==================================================================== }
{ Minuterie                                                             }
{ ==================================================================== }

Var
  SaveLast : LongInt;

Procedure DemoTick;
Var T, K, Sl, El : LongInt; S : String; Any : Boolean;
Begin
  T := MsCount;
  { vue d'une camera de demonstration : 5 images par seconde }
  If (ViewMode = VM_CAMERA) And IsDemoCam(SelKind, SelIx) And (LiveOn Or PlayOn) And (T - DemoLast >= 200) Then
  Begin
    DemoLast := T;
    If PlayOn Then
    Begin
      El := (T - PlayT0) Div 1000;
      If El >= PlayDur Then
      Begin
        PlayOn := False;
        SetStatus('Fin du clip');
        DrawScene(ViewImg, PlayScene, Clips[PlayClip].At + PlayDur, PlayDur * 1000, True, CamName(SelKind, SelIx));
      End
      Else
      Begin
        DrawScene(ViewImg, PlayScene, Clips[PlayClip].At + El, T - PlayT0, True, CamName(SelKind, SelIx));
        S := 'LECTURE ' + IStr(El Div 60) + ':' + Two(El Mod 60) + ' / ' + IStr(PlayDur Div 60) + ':' + Two(PlayDur Mod 60);
        TextOsd(ViewImg, ViewImg.W - Length(S) * 6 - 6, ViewImg.H - 12, S, 1);
        FillR(ViewImg, 0, ViewImg.H - 3, ViewImg.W * (T - PlayT0) Div (PlayDur * 1000), ViewImg.H, $E02020);
      End;
    End
    Else
    Begin
      Sl := SlotOf(SelKind, SelIx);
      DemoFrame(SelKind, SelIx, Slots[Sl], T);
      SlotAt[Sl] := NowSec;
      If DemoAct(SceneOf(SelKind, SelIx), NowSec) And ((SelKind <> NK_BCAM) Or BCams[SelIx].Online) Then
        TextOsd(Slots[Sl], Slots[Sl].W - 60, 16, 'MOUVEMENT', 1);
      ImgCopy(Slots[Sl], ViewImg);
    End;
    ViewWhat := '';
    DrawLiveNow;
  End;
  { mosaique : une image par seconde (demo), instantanes (cameras IP) }
  If (ViewMode = VM_MOSAIC) And (T - MosLast >= 1000) Then
  Begin
    MosLast := T;
    Any := False;
    For K := 0 To MosN - 1 Do
      If IsDemoCam(MosKind[K], MosIx[K]) Then
      Begin
        Sl := SlotOf(MosKind[K], MosIx[K]);
        DemoFrame(MosKind[K], MosIx[K], Slots[Sl], T);
        SlotAt[Sl] := NowSec;
        Any := True;
      End
      Else If (MosKind[K] = NK_IPCAM) And (T - IpLastSnap[MosIx[K]] > MaxL(5000, IpCams[MosIx[K]].Interval * 5)) And
              (JobsWaiting < 6) Then QueueIpSnap(MosIx[K], False);
    If Any Then DrawTilesNow;
  End;
End;

Procedure OnTimer;
Var R : TRes; K, N : LongInt;
Begin
  If InModal Then Exit;
  N := 0;
  While (N < 8) And ResPop(R) Do
  Begin
    ApplyResult(R);
    Inc(N);
    If InModal Then Exit;
  End;
  DemoTick;
  { actualisation automatique des comptes Blink }
  If (OptAutoMin > 0) And (MsCount - AutoLast > 10000) Then
  Begin
    AutoLast := MsCount;
    For K := 0 To MaxAcct - 1 Do
      If Acc[K].Used And Not Acc[K].Demo And (Acc[K].State = AS_OK) And
         (MsCount - Acc[K].LastHome > OptAutoMin * 60000) Then QueueHome(K);
  End;
  If ConfigDirty And (MsCount - SaveLast > 3000) Then
  Begin
    SaveLast := MsCount;
    SaveNow;
  End;
  If (StatMsg <> '') And (MsCount - StatAt > 15000) Then StatMsg := '';
  If StatusText <> StatShown Then DrawStatusNow;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Procedure Popup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If PopH <> 0 Then Dummy0 := WinDestroyWindow(PopH);
  PopH := MDone(HWND_DESKTOP);
  P[0] := X; P[1] := CH - 1 - Y;
  Dummy0 := WinMapWindowPoints(MainWnd, HWND_DESKTOP, LongInt(@P[0]), 1);
  { PMWIN compte 16 points par article alors qu'il les dessine plus hauts :
    remonter le menu pour qu'il ne deborde pas sous le bas de l'ecran }
  If P[1] < MnCnt * 20 + 8 Then P[1] := MnCnt * 20 + 8;
  If PopH <> 0 Then Dummy0 := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
End;

Procedure TreePopup(X, Y : LongInt);
Var Real : Boolean;
Begin
  MStart;
  Case SelKind Of
    NK_ACCT, NK_NET, NK_BCAM :
      Begin
        Real := Not Acc[SelAcct].Demo;
        If SelKind = NK_BCAM Then
        Begin
          MItem(CM_SNAP, 'Prendre un ~aper'#135'u');
          MItem(CM_CLIPS, '~Clips');
          MItem(CM_MOTION, 'D'#130'tection de ~mouvement');
          MItem(CM_CAMINFO, '~Informations...');
          MSep;
        End;
        If SelKind = NK_NET Then
        Begin
          MItem(CM_ARM, 'A~rmer');
          MItem(CM_DISARM, '~D'#130'sarmer');
          MSep;
        End;
        MItem(CM_REFRESH, 'Ac~tualiser');
        If Real And (SelKind = NK_ACCT) Then
        Begin
          MItem(CM_CONNECT, '~Connecter...');
          MItem(CM_ACCTPROP, '~Propri'#130't'#130's...');
        End;
        MSep;
        MItem(CM_NEWACCT, 'A~jouter un compte...');
        If SelKind = NK_ACCT Then MItem(CM_ACCTDEL, '~Supprimer');
      End;
    NK_FOLD :
      Begin
        MItem(CM_NEWCAM, 'A~jouter une cam'#130'ra...');
        MItem(CM_REFRESH, 'Ac~tualiser');
        MSep;
        MItem(CM_ACCTDEL, '~Supprimer le site');
      End;
    NK_IPCAM :
      Begin
        MItem(CM_LIVE, '~Vue en direct');
        MItem(CM_SNAP, 'Prendre un ~aper'#135'u');
        MItem(CM_REC, '~Extrait RTSP de 10 s');
        MItem(CM_CLIPS, '~Clips');
        MSep;
        MItem(CM_CAMINFO, '~Informations...');
        If Not IpCams[SelIx].Demo Then
        Begin
          MItem(CM_CAMTEST, '~Tester la connexion');
          MItem(CM_CAMPROP, '~Propri'#130't'#130's...');
        End;
        MItem(CM_NEWCAM, 'A~jouter une cam'#130'ra...');
        MItem(CM_CAMDEL, '~Supprimer');
      End;
  Else
    Begin
      MItem(CM_NEWACCT, 'Nouveau compte ~Amazon Blink...');
      MItem(CM_NEWCAM, 'Nouvelle ~cam'#130'ra IP...');
      MItem(CM_DEMO, 'Mode ~d'#130'monstration');
    End;
  End;
  Popup(X, Y);
End;

Function TileHit(X, Y : LongInt) : LongInt;
Var K, Tx, Ty, R, C : LongInt;
Begin
  TileHit := -1;
  If ViewMode <> VM_MOSAIC Then Exit;
  For K := MosTop * MosCols To MosN - 1 Do
  Begin
    R := K Div MosCols - MosTop; C := K Mod MosCols;
    Tx := RX + 4 + C * (TileW + 10); Ty := RY + 44 + R * (TileH + 26);
    If Ty + TileH + 20 > RY + RH Then Exit;
    If (X >= Tx) And (X < Tx + TileW) And (Y >= Ty) And (Y < Ty + TileH + 20) Then Begin TileHit := K; Exit; End;
  End;
End;

Function ClipHit(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  ClipHit := -1;
  If (ViewMode <> VM_CAMERA) Or (X < RX + 2) Or (X >= RX + RW) Then Exit;
  K := (Y - (ClY + 18)) Div RowH;
  If (Y < ClY + 18) Or (K >= ClRows) Then Exit;
  K := ClipTop + K;
  If K < ClipVN Then ClipHit := K;
End;

Function BtnHit(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  BtnHit := -1;
  If (ViewMode <> VM_CAMERA) Or (Y < BtY) Or (Y >= BtY + 26) Then Exit;
  For K := 0 To BtN - 1 Do
    If (X >= BtX[K]) And (X < BtX[K] + BtW) Then Begin BtnHit := K; Exit; End;
End;

Procedure Mouse(X, Y, Btn : LongInt; Dbl : Boolean);
Var K : LongInt; OnBox : Boolean;
Begin
  K := ToolHit(X, Y);
  If (K >= 0) And (Btn = 1) Then Begin DoCmd(ToolCmd[K]); Exit; End;
  K := TreeHit(X, Y, OnBox);
  If K >= 0 Then
  Begin
    If OnBox And (Btn = 1) Then
    Begin
      Toggle(K); TreeBuild; SyncScroll; Redraw;
      Exit;
    End;
    SelNode(Rows[K].Kind, Rows[K].Ix);
    If Btn = 2 Then TreePopup(X, Y)
    Else If Dbl And HasKids(K) Then Begin Toggle(K); TreeBuild; SyncScroll; Redraw; End;
    Exit;
  End;
  If (X < TreeW) And (Y >= TbH) And (Btn = 2) Then
  Begin
    TreePopup(X, Y);
    Exit;
  End;
  K := TileHit(X, Y);
  If K >= 0 Then
  Begin
    If Dbl Or (Btn = 1) Then SelNode(MosKind[K], MosIx[K]);
    If Btn = 2 Then TreePopup(X, Y);
    Exit;
  End;
  K := BtnHit(X, Y);
  If (K >= 0) And (Btn = 1) Then Begin DoCmd(BtCmd[K]); Exit; End;
  K := ClipHit(X, Y);
  If K >= 0 Then
  Begin
    If K <> ClipSel Then ClipPick(K);
    If Dbl Then PlayClipSel(True)
    Else If Btn = 2 Then
    Begin
      MStart;
      MItem(CM_PLAY, '~Lire');
      If Not IsDemoCam(SelKind, SelIx) Then MItem(CM_DOWNLOAD, '~T'#130'l'#130'charger');
      MItem(CM_CLIPINFO, '~Informations...');
      Popup(X, Y);
    End;
    Exit;
  End;
  If (Btn = 1) And (ViewMode = VM_CAMERA) And (X >= ImX) And (X < ImX + ImW) And (Y >= ImY) And (Y < ImY + ImH) And Dbl Then
    DoCmd(CM_LIVE);
End;

Function TreePos : LongInt;
Var K : LongInt;
Begin
  TreePos := -1;
  For K := 0 To RowN - 1 Do
    If (Rows[K].Kind = SelKind) And (Rows[K].Ix = SelIx) Then Begin TreePos := K; Exit; End;
End;

Procedure TreeGo(K : LongInt);
Begin
  If RowN = 0 Then Exit;
  K := MaxL(0, MinL(RowN - 1, K));
  If K < TreeTop Then TreeTop := K;
  If K >= TreeTop + TreeRows Then TreeTop := K - TreeRows + 1;
  SelNode(Rows[K].Kind, Rows[K].Ix);
  SyncScroll;
  Redraw;
End;

Function KeyDown(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, K : LongInt;
Begin
  KeyDown := False;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then Exit;
  KeyDown := True;
  K := TreePos;
  Case Vk Of
    PVK_UP : TreeGo(K - 1);
    PVK_DOWN : TreeGo(K + 1);
    PVK_HOME : TreeGo(0);
    PVK_END : TreeGo(RowN - 1);
    PVK_LEFT, PVK_RIGHT :
      If (K >= 0) And HasKids(K) And (IsOpen(K) = (Vk = PVK_LEFT)) Then
      Begin
        Toggle(K); TreeBuild; SyncScroll; Redraw;
      End;
    PVK_PAGEUP : If ViewMode = VM_CAMERA Then ClipPick(MaxL(0, ClipSel - ClRows));
    PVK_PAGEDOWN : If ViewMode = VM_CAMERA Then ClipPick(MinL(ClipVN - 1, ClipSel + ClRows));
    PVK_NEWLINE, PVK_ENTER :
      If (ViewMode = VM_CAMERA) And (ClipSel >= 0) Then PlayClipSel(True)
      Else If (K >= 0) And HasKids(K) Then Begin Toggle(K); TreeBuild; SyncScroll; Redraw; End;
    PVK_DELETE : DeleteSel;
    PVK_F1 : DoCmd(CM_HELP);
    PVK_F2 : DoCmd(CM_SNAP);
    PVK_F3 : DoCmd(CM_QUIT);
    PVK_F5 : DoCmd(CM_REFRESH);
    PVK_F6 : DoCmd(CM_LIVE);
  Else
    KeyDown := False;
  End;
End;

Procedure Scroll(Id, Code, Pos_ : LongInt);
Var V, Mx : LongInt;
Begin
  If Id = ID_TREESB Then
  Begin
    Mx := MaxL(0, RowN - TreeRows);
    V := TreeTop;
    Case Code Of
      SB_LINEUP : Dec(V);
      SB_LINEDOWN : Inc(V);
      SB_PAGEUP : V := V - TreeRows;
      SB_PAGEDOWN : V := V + TreeRows;
      SB_SLIDERTRACK, SB_SLIDERPOSITION : V := Pos_;
    End;
    TreeTop := MaxL(0, MinL(Mx, V));
  End
  Else If ViewMode = VM_MOSAIC Then
  Begin
    V := MosTop;
    Case Code Of
      SB_LINEUP, SB_PAGEUP : Dec(V);
      SB_LINEDOWN, SB_PAGEDOWN : Inc(V);
      SB_SLIDERTRACK, SB_SLIDERPOSITION : V := Pos_;
    End;
    MosTop := MaxL(0, MinL((MosN + MosCols - 1) Div MosCols - 1, V));
  End
  Else If ViewMode = VM_CAMERA Then
  Begin
    V := ClipTop;
    Case Code Of
      SB_LINEUP : Dec(V);
      SB_LINEDOWN : Inc(V);
      SB_PAGEUP : V := V - ClRows;
      SB_PAGEDOWN : V := V + ClRows;
      SB_SLIDERTRACK, SB_SLIDERPOSITION : V := Pos_;
    End;
    ClipTop := MaxL(0, MinL(MaxL(0, ClipVN - ClRows), V));
  End;
  SyncScroll;
  Redraw;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, K : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      Begin
        CW := Lo16(Mp2); CH := Hi16(Mp2);
        Layout;
        SyncScroll;
      End;
    WM_COMMAND : DoCmd(Lo16(Mp1));
    WM_TIMER : OnTimer;
    WM_VSCROLL : Scroll(Lo16(Mp1), Hi16(Mp2), S16(Mp2));
    WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy0 := WinSetFocus(HWND_DESKTOP, H);
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If Msg = WM_BUTTON2DOWN Then Mouse(X, Y, 2, False)
        Else Mouse(X, Y, 1, Msg = WM_BUTTON1DBLCLK);
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        K := ToolHit(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        If K <> HoverTool Then
        Begin
          HoverTool := K;
          If (MainWnd <> 0) And (TbH > 0) Then
          Begin
            X := WinGetPS(MainWnd);
            If X <> 0 Then
            Begin
              PaintH := CH;
              Dummy0 := GpiCreateLogColorTable(X, 0, 3, 0, 0, 0);
              PaintToolbar(X);
              PaintStatus(X);
              Dummy0 := WinReleasePS(X);
            End;
          End;
        End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      If KeyDown(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_ASKCODE : AskCode(Mp1);
    WM_SHOWERR : If ErrText <> '' Then Begin Err(ErrText); ErrText := ''; End;
    WM_CLOSE : Dummy0 := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Essais (/TEST, sortie sur COM1)                                       }
{ ==================================================================== }

Const
  TestJpg : Array[0..659] Of Byte = (
    255, 216, 255, 224, 0, 16, 74, 70, 73, 70, 0, 1, 1, 0, 0, 1, 0, 1, 0, 0, 255, 219, 0, 67, 0, 3, 2,
    2, 2, 2, 2, 3, 2, 2, 2, 3, 3, 3, 3, 4, 6, 4, 4, 4, 4, 4, 8, 6, 6, 5, 6, 9, 8, 10, 10, 9, 8, 9, 9,
    10, 12, 15, 12, 10, 11, 14, 11, 9, 9, 13, 17, 13, 14, 15, 16, 16, 17, 16, 10, 12, 18, 19, 18, 16,
    19, 15, 16, 16, 16, 255, 219, 0, 67, 1, 3, 3, 3, 4, 3, 4, 8, 4, 4, 8, 16, 11, 9, 11, 16, 16, 16, 16,
    16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16,
    16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 255, 192, 0, 17,
    8, 0, 16, 0, 16, 3, 1, 34, 0, 2, 17, 1, 3, 17, 1, 255, 196, 0, 31, 0, 0, 1, 5, 1, 1, 1, 1, 1, 1, 0,
    0, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 255, 196, 0, 181, 16, 0, 2, 1, 3, 3, 2, 4,
    3, 5, 5, 4, 4, 0, 0, 1, 125, 1, 2, 3, 0, 4, 17, 5, 18, 33, 49, 65, 6, 19, 81, 97, 7, 34, 113, 20,
    50, 129, 145, 161, 8, 35, 66, 177, 193, 21, 82, 209, 240, 36, 51, 98, 114, 130, 9, 10, 22, 23, 24,
    25, 26, 37, 38, 39, 40, 41, 42, 52, 53, 54, 55, 56, 57, 58, 67, 68, 69, 70, 71, 72, 73, 74, 83, 84,
    85, 86, 87, 88, 89, 90, 99, 100, 101, 102, 103, 104, 105, 106, 115, 116, 117, 118, 119, 120, 121,
    122, 131, 132, 133, 134, 135, 136, 137, 138, 146, 147, 148, 149, 150, 151, 152, 153, 154, 162, 163,
    164, 165, 166, 167, 168, 169, 170, 178, 179, 180, 181, 182, 183, 184, 185, 186, 194, 195, 196, 197,
    198, 199, 200, 201, 202, 210, 211, 212, 213, 214, 215, 216, 217, 218, 225, 226, 227, 228, 229, 230,
    231, 232, 233, 234, 241, 242, 243, 244, 245, 246, 247, 248, 249, 250, 255, 196, 0, 31, 1, 0, 3, 1,
    1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 255, 196, 0, 181, 17,
    0, 2, 1, 2, 4, 4, 3, 4, 7, 5, 4, 4, 0, 1, 2, 119, 0, 1, 2, 3, 17, 4, 5, 33, 49, 6, 18, 65, 81, 7,
    97, 113, 19, 34, 50, 129, 8, 20, 66, 145, 161, 177, 193, 9, 35, 51, 82, 240, 21, 98, 114, 209, 10,
    22, 36, 52, 225, 37, 241, 23, 24, 25, 26, 38, 39, 40, 41, 42, 53, 54, 55, 56, 57, 58, 67, 68, 69,
    70, 71, 72, 73, 74, 83, 84, 85, 86, 87, 88, 89, 90, 99, 100, 101, 102, 103, 104, 105, 106, 115, 116,
    117, 118, 119, 120, 121, 122, 130, 131, 132, 133, 134, 135, 136, 137, 138, 146, 147, 148, 149, 150,
    151, 152, 153, 154, 162, 163, 164, 165, 166, 167, 168, 169, 170, 178, 179, 180, 181, 182, 183, 184,
    185, 186, 194, 195, 196, 197, 198, 199, 200, 201, 202, 210, 211, 212, 213, 214, 215, 216, 217, 218,
    226, 227, 228, 229, 230, 231, 232, 233, 234, 242, 243, 244, 245, 246, 247, 248, 249, 250, 255, 218,
    0, 12, 3, 1, 0, 2, 17, 3, 17, 0, 63, 0, 241, 74, 242, 42, 245, 218, 242, 42, 253, 71, 232, 233, 255,
    0, 51, 47, 251, 131, 255, 0, 185, 79, 215, 126, 145, 255, 0, 243, 44, 255, 0, 184, 223, 251, 136,
    255, 217);
  { SPS H.264 (x264) : 320 x 240 profil High, 1920 x 1080 profil Main (rognage) }
  TestSps1 : Array[0..24] Of Byte = ($67, $64, $00, $0C, $AC, $D9, $41, $41, $FB, $01, $10, $00, $00, $03, $00, $10,
    $00, $00, $03, $01, $40, $F1, $42, $99, $60);
  TestSps2 : Array[0..25] Of Byte = ($67, $4D, $40, $28, $EC, $A0, $3C, $01, $13, $F2, $E0, $22, $00, $00, $03, $00,
    $02, $00, $00, $03, $00, $28, $1E, $30, $63, $2C);

Var
  TstN, TstOk : LongInt;

Procedure Check(Const Name : String; Ok : Boolean);
Begin
  Inc(TstN);
  If Ok Then Begin Inc(TstOk); Log('OK     ' + Name); End
  Else Log('ECHEC  ' + Name);
End;

Function Sha256Hex(Const S : String) : String;
Var D : TB32; T : String;
Begin
  T := S;
  If T = '' Then Sha256(@T, 0, D) Else Sha256(@T[1], Length(T), D);
  Sha256Hex := HexOf(@D, 32);
End;

Function Sha1Hex(Const S : String) : String;
Var C : TSha1; D : TB20; T : String;
Begin
  T := S;
  Sha1Init(C);
  If T <> '' Then Sha1Upd(C, @T[1], Length(T));
  Sha1Final(C, D);
  Sha1Hex := HexOf(@D, 20);
End;

Procedure BufSet(Var B : TBuf; Const S : String);
Begin
  B.N := 0;
  BufStr(B, S);
End;

Procedure RunTest;
Var S, T : String; B, B2 : TBuf; D : TDigest; Nonce : TB16; Rt, E, K, W, H, A, C, F : LongInt;
    Tk : TTok; Img : TImg; Ok : Boolean; Bb : Array[0..63] Of Byte;
Begin
  Log('WATCHIUM /TEST : debut (' + AppVer + ')');
  TstN := 0; TstOk := 0;
  BufInit(B); BufInit(B2); ImgInit(Img);
  { condensats }
  Check('SHA-256 "abc"', Sha256Hex('abc') = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  Check('SHA-256 56 octets', Sha256Hex('abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq') =
    '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
  Check('SHA-1 "abc"', Sha1Hex('abc') = 'a9993e364706816aba3e25717850c26c9cd0d89d');
  Check('MD5 ""', Md5Hex('') = 'd41d8cd98f00b204e9800998ecf8427e');
  Check('MD5 "abc"', Md5Hex('abc') = '900150983cd24fb0d6963f7d28e17f72');
  Check('MD5 80 chiffres', Md5Hex('12345678901234567890123456789012345678901234567890123456789012345678901234567890') =
    '57edf4a22be3c955ac49da2e2107b67a');
  { Base64 et Base64url }
  Bb[0] := $FB; Bb[1] := $FF; Bb[2] := $BF;
  Check('Base64 standard', B64Enc(@Bb, 2, False) = '+/8=');
  Check('Base64url sans remplissage', (B64Enc(@Bb, 2, True) = '-_8') And (B64Enc(@Bb, 3, True) = '-_-_'));
  K := B64Dec('SGVsbG8gT1MyLVplcm8=', @Bb, 64);
  S := '';
  For E := 0 To K - 1 Do S := S + Chr(Bb[E]);
  Check('Base64 decodage', S = 'Hello OS2-Zero');
  K := B64Dec('-_-_', @Bb, 64);
  Check('Base64url decodage', (K = 3) And (Bb[0] = $FB) And (Bb[1] = $FF) And (Bb[2] = $BF));
  { PKCE (RFC 7636, annexe B) }
  Check('PKCE S256 (RFC 7636)', PkceChallenge('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk') =
    'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
  S := PkceVerifier;
  Ok := (Length(S) >= 43) And (Length(S) <= 128);
  For K := 1 To Length(S) Do If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~']) Then Ok := False;
  Check('PKCE code_verifier (43 caracteres, alphabet)', Ok And (S <> PkceVerifier));
  S := NewUuid;
  Check('UUID du materiel', (Length(S) = 36) And (S[9] = '-') And (S[15] = '4') And (S = UpS(S)));
  Check('Encodage de formulaire', UrlEnc('a b&c=d/e~') = 'a%20b%26c%3Dd%2Fe~');
  { Digest (RFC 2617, section 3.5) }
  FillChar(D, SizeOf(D), 0);
  D.Realm := 'testrealm@host.com'; D.Nonce := 'dcd98b7102dd2f0e8b11d0f600bfb0c093'; D.Qop := 'auth';
  D.Opaque := '5ccc069c403ebaf9f0171e9517f40e41'; D.Valid := True;
  Check('Digest MD5 (RFC 2617)', DigestResp(D, 'GET', '/dir/index.html', 'Mufasa', 'Circle Of Life', '0a4f113b', '00000001') =
    '6629fae49393a05397450978507c4ef1');
  RspHdr.N := 0;
  BufSet(RspHdr, 'Content-Type: text/html'#10'WWW-Authenticate: Digest realm="testrealm@host.com", qop="auth,auth-int", ' +
    'nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093", opaque="5ccc069c403ebaf9f0171e9517f40e41"'#10);
  Ok := DigestTake(D);
  Check('Defi WWW-Authenticate', Ok And (D.Realm = 'testrealm@host.com') And (D.Qop = 'auth') And
    (D.Nonce = 'dcd98b7102dd2f0e8b11d0f600bfb0c093') And (D.Opaque = '5ccc069c403ebaf9f0171e9517f40e41'));
  B.N := 0;
  D.Nc := 0;
  AuthHeader(D, B, 'GET', '/cgi-bin/snapshot.cgi', 'admin', 'secret');
  S := '';
  For K := 0 To MinL(B.N, 255) - 1 Do S := S + Chr(B.P^[K]);
  Check('En-tete Authorization Digest', (Pos('Authorization: Digest username="admin"', S) = 1) And (Pos('nc=00000001', S) > 0)
    And (Pos('secret', S) = 0));
  BufSet(RspHdr, 'WWW-Authenticate: Basic realm="AXIS"'#10);
  Ok := DigestTake(D);
  B.N := 0;
  AuthHeader(D, B, 'GET', '/', 'root', 'pass');
  S := '';
  For K := 0 To MinL(B.N, 255) - 1 Do S := S + Chr(B.P^[K]);
  Check('Authentification Basic', Ok And D.Basic And (S = 'Authorization: Basic cm9vdDpwYXNz'#13#10));
  { WS-Security (guide ONVIF) }
  K := B64Dec('LKqI6G/AikKCQrN0zqZFlg==', @Nonce, 16);
  Check('WS-Security PasswordDigest (ONVIF)', (K = 16) And
    (WsDigest(Nonce, '2010-09-16T07:50:45Z', 'userpassword') = 'tuOSpGlFlIXsozq4HFNeeGeFLEI='));
  { en-tetes HTTP }
  BufSet(RspHdr, 'Content-Length: 12'#10'Location: immedia-blink://applinks.blink.com/signin/callback?state=x&code=AbC-123_x&z=1'#10 +
    'Set-Cookie: session=s3ss10n; Path=/; HttpOnly'#10'Set-Cookie: csrf=zz; Secure'#10);
  Ok := LocationParam('code', Tk);
  Check('Code OAuth de Location', Ok And (TokStr(Tk) = 'AbC-123_x'));
  Check('Lecture d''un en-tete', HdrGet('content-length') = '12');
  CookiesClear;
  CookiesTake;
  Check('Temoins (Set-Cookie)', (CkN = 2) And (CkName[0] = 'session') And (TokStr(CkVal[0]) = 's3ss10n') And
    (TokStr(CkVal[1]) = 'zz'));
  CookiesClear;
  Check('Multipart : separateur', (BoundaryOf('multipart/x-mixed-replace; boundary=--myboundary') = 'myboundary') And
    (BoundaryOf('multipart/x-mixed-replace;boundary="ipcam"') = 'ipcam'));
  { dates }
  Check('Date ISO 8601', (IsoSec('2026-12-24T18:30:05+00:00') = DaysFrom(2026, 12, 24) * 86400 + 18 * 3600 + 30 * 60 + 5) And
    (IsoOf(IsoSec('2026-12-24T18:30:05+00:00')) = '2026-12-24T18:30:05+0000'));
  { reponse des jetons OAuth }
  BufSet(RspBody, '{"access_token":"eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJ0ZXN0In0.c2lnbmF0dXJl","refresh_token":"rt-0123456789",' +
    '"expires_in":14400,"token_type":"Bearer","scope":"client"}');
  FillChar(BA, SizeOf(BA), 0);
  Ok := BTakeTokens;
  Check('Jetons OAuth (access, refresh, expires_in)', Ok And (TokStr(BA.TokR) = 'rt-0123456789') And
    (BA.TokA.N = 53) And (BA.Expire - NowSec > 14000));
  BufSet(RspBody, '{"tier":"u011","account_id":123456}');
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  Check('tier_info : region et compte', (JAsc(WJ, Rt, 'tier') = 'u011') And (JAsc(WJ, Rt, 'account_id') = '123456'));
  BA.Region := 'u011'; BA.Server := '';
  Check('Adresse REST de la region', BRest = 'https://rest-u011.immedia-semi.com');
  BA.Server := 'http://10.0.2.2:8081/';
  Check('Serveur d''essai (WATCHIUM_BLINK)', (BRest = 'http://10.0.2.2:8081') And (BOauth = 'http://10.0.2.2:8081'));
  { homescreen }
  A := NewAcct;
  Acc[A].AcctId := '123456';
  BufSet(B, '{"account":{"id":123456},"networks":[{"id":2001,"name":"Maison","armed":true},{"id":2002,"name":"Chalet",');
  BufStr(B, '"armed":false}],"sync_modules":[{"id":1,"network_id":2001}],"cameras":[{"id":3001,"name":"Entr\u00e9e",');
  BufStr(B, '"network_id":2001,"thumbnail":"/api/v3/media/accounts/123456/networks/2001/catalina/3001/thumbnail/');
  BufStr(B, 'thumbnail.jpg?ts=1766800000&ext=","enabled":true,"status":"done","battery":"ok","type":"catalina",');
  BufStr(B, '"signals":{"temp":70,"wifi":4,"battery":3},"serial":"G8T1-0001","fw_version":"10.62"},{"id":3002,');
  BufStr(B, '"name":"Cour","network_id":2002,"thumbnail":"/media/production/account/123456/network/2002/camera/3002/');
  BufStr(B, 'clip_abc","enabled":false,"status":"offline","battery":"low"}],"owls":[{"id":4001,"name":"Salon",');
  BufStr(B, '"network_id":2001,"thumbnail":"1766800100","enabled":true,"status":"online"}],"doorbells":[]}');
  ParseHome(A, B);
  E := BCamFind(A, '3001'); C := BCamFind(A, '3002'); F := BCamFind(A, '4001');
  Check('Homescreen : systemes', (NetFind(A, '2001') >= 0) And Nets[NetFind(A, '2001')].Armed And
    Not Nets[NetFind(A, '2002')].Armed And (Nets[NetFind(A, '2002')].Name = 'Chalet'));
  Check('Homescreen : cameras et Mini', (E >= 0) And (C >= 0) And (F >= 0) And (BCams[E].Name = 'Entr'#130'e') And
    BCams[E].Motion And Not BCams[C].Online And (BCams[F].Kind = BK_MINI) And (BCams[E].Temp = 70) And
    (BCams[E].Net = NetFind(A, '2001')));
  Check('Homescreen : adresses des vignettes', (E >= 0) And (C >= 0) And (F >= 0) And
    (BCams[E].Thumb = '/api/v3/media/accounts/123456/networks/2001/catalina/3001/thumbnail/thumbnail.jpg?ts=1766800000&ext=') And
    (BCams[C].Thumb = '/media/production/account/123456/network/2002/camera/3002/clip_abc.jpg') And
    (BCams[F].Thumb = '/api/v3/media/accounts/123456/networks/2001/owl/4001/thumbnail/thumbnail.jpg?ts=1766800100&ext='));
  { liste des medias (v4) }
  BufSet(B, '{"limit":25,"pagination_key":null,"media":[{"id":9001,"created_at":"2026-12-26T14:05:10+00:00","deleted":false,');
  BufStr(B, '"device_id":3001,"device_name":"Entr\u00e9e","network_id":2001,"source":"pir","watched":false,');
  BufStr(B, '"media":"/api/v2/accounts/123456/media/clip/9001.mp4","thumbnail":"/api/v2/accounts/123456/media/thumb/9001",');
  BufStr(B, '"duration":30},{"id":9002,"created_at":"2026-12-26T15:00:00+00:00","deleted":true,"media":"/x.mp4"}]}');
  Rt := JParse(WJ, B.P, B.N);
  E := JFirst(WJ, JGet(WJ, Rt, 'media'));
  Check('Medias : champs d''un clip', (JCount(WJ, JGet(WJ, Rt, 'media')) = 2) And (JAsc(WJ, E, 'id') = '9001') And
    (StripHost(JAsc(WJ, E, 'media')) = '/api/v2/accounts/123456/media/clip/9001.mp4') And (JStrK(WJ, E, 'device_name') = 'Entr'#130'e')
    And (JIntK(WJ, E, 'duration', 0) = 30) And JBoolK(WJ, JNext(WJ, E), 'deleted', False) And (JAsc(WJ, Rt, 'pagination_key') = 'null'));
  Check('Medias : aucun autre hote', (StripHost('https://evil.example/clip.mp4') = '/clip.mp4') And (StripHost('clip.mp4') = ''));
  BufSet(B2, '9001|2026-12-26T14:05:10+00:00|3001|Entr'#130'e|pir|/api/v2/accounts/123456/media/clip/9001.mp4|/t/9001|0|30'#10 +
    '9003|2026-12-26T16:00:00+00:00|3001|Entr'#130'e|snapshot|/c/9003.mp4||1|0'#10);
  ParseClips(B2, -1);
  Check('Liste des clips (tri, origine)', (ClipN = 2) And (Clips[0].Id = '9003') And (Clips[1].Src = 'Mouvement') And
    (Clips[1].Dur = 30) And (Clips[1].Thumb = '/t/9001.jpg') And (Clips[0].Watched));
  ClipN := 0;
  AcctClear(A);
  Acc[A].Used := False;
  { Reolink }
  BufSet(RspBody, '[{"cmd":"Login","code":0,"value":{"Token":{"leaseTime":3600,"name":"a1b2c3d4e5f6"}}}]');
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  E := JItem(WJ, Rt, 0);
  Check('Reolink : jeton de Login', (JIntK(WJ, E, 'code', -1) = 0) And
    (JAsc(WJ, JGet(WJ, JGet(WJ, E, 'value'), 'Token'), 'name') = 'a1b2c3d4e5f6'));
  BufSet(RspBody, '[{"cmd":"Snap","code":1,"error":{"detail":"please login first","rspCode":-6}}]');
  Check('Reolink : jeton perime (rspCode -6)', RlIsTokenErr And (Pos('please login first', IpErr) > 0));
  BufSet(RspBody, '[{"cmd":"Search","code":0,"value":{"SearchResult":{"channel":0,"File":[{"name":"Mp4Record/2026-12-26/');
  BufStr(RspBody, 'RecM01_20261226_101500_101530.mp4","size":4194304,"StartTime":{"year":2026,"mon":12,"day":26,"hour":10,');
  BufStr(RspBody, '"min":15,"sec":0},"EndTime":{"year":2026,"mon":12,"day":26,"hour":10,"min":15,"sec":30}}]}}}]');
  Rt := JParse(WJ, RspBody.P, RspBody.N);
  E := JFirst(WJ, JGet(WJ, JGet(WJ, JGet(WJ, JItem(WJ, Rt, 0), 'value'), 'SearchResult'), 'File'));
  Check('Reolink : resultat de Search', (E >= 0) And (JIntK(WJ, E, 'size', 0) = 4194304) And
    (JIntK(WJ, JGet(WJ, E, 'EndTime'), 'sec', 0) = 30) And (Pos('RecM01', JAsc(WJ, E, 'name')) > 0));
  { adresses des cameras IP }
  K := NewIpCam;
  IpCams[K].Host := '192.168.1.20'; IpCams[K].Brand := BR_REOLINK; IpCams[K].Stream := 0;
  S := RtspOf(IpCams[K]);
  IpCams[K].Brand := BR_TAPO; IpCams[K].Stream := 1;
  T := RtspOf(IpCams[K]);
  Check('RTSP Reolink et Tapo', (S = 'rtsp://192.168.1.20/h264Preview_01_main') And (T = 'rtsp://192.168.1.20/stream2'));
  IpCams[K].Brand := BR_AMCREST; IpCams[K].Stream := 0; IpCams[K].Port := 8080;
  Check('Amcrest : image, MJPEG, RTSP', (SnapOf(IpCams[K]) = 'http://192.168.1.20:8080/cgi-bin/snapshot.cgi?channel=1') And
    (MjpegOf(IpCams[K]) = 'http://192.168.1.20:8080/cgi-bin/mjpg/video.cgi?channel=1&subtype=1') And
    (RtspOf(IpCams[K]) = 'rtsp://192.168.1.20/cam/realmonitor?channel=1&subtype=0') And (LiveModeOf(IpCams[K]) = LV_MJPEG));
  IpCams[K].Brand := BR_AXIS; IpCams[K].Port := 443; IpCams[K].Proto := 1;
  Check('Axis (VAPIX, HTTPS)', SnapOf(IpCams[K]) = 'https://192.168.1.20/axis-cgi/jpg/image.cgi');
  IpCams[K].Used := False;
  { reponse ONVIF }
  BufSet(B, '<?xml version="1.0"?><env:Envelope><env:Body><trt:GetProfilesResponse><trt:Profiles fixed="true" token="Profile_1">');
  BufStr(B, '<tt:Name>main</tt:Name></trt:Profiles></trt:GetProfilesResponse><trt:GetSnapshotUriResponse><trt:MediaUri>');
  BufStr(B, '<tt:Uri>http://192.168.1.30/snap.jpg?a=1&amp;b=2</tt:Uri></trt:MediaUri></trt:GetSnapshotUriResponse></env:Body></env:Envelope>');
  Check('ONVIF : profil et GetSnapshotUri', (XmlGet(B, 'Profiles', 'token') = 'Profile_1') And
    (XmlGet(B, 'Uri', '') = 'http://192.168.1.30/snap.jpg?a=1&b=2'));
  { JPEG }
  K := DecodeJpeg(@TestJpg, SizeOf(TestJpg), Img);
  Ok := (K = 0) And (Img.W = 16) And (Img.H = 16);
  If Ok Then
  Begin
    E := ImgAt(Img, 2, 8); C := ImgAt(Img, 13, 8);
    Ok := (PByt(E + 2)^ > 180) And (PByt(E)^ < 90) And (PByt(C)^ > 170) And (PByt(C + 2)^ < 80);
  End;
  Check('Decodage JPEG (16 x 16, rouge et bleu)', Ok);
  K := DecodeJpeg(@TestJpg, 300, Img);
  Check('JPEG tronque detecte', K < 0);
  { SPS H.264 et fichier MP4 }
  BufInit(RtSps);
  BufAdd(RtSps, @TestSps1, SizeOf(TestSps1));
  SpsSize(RtSps, W, H);
  Check('SPS H.264 : 320 x 240', (W = 320) And (H = 240));
  RtSps.N := 0;
  BufAdd(RtSps, @TestSps2, SizeOf(TestSps2));
  SpsSize(RtSps, W, H);
  Check('SPS H.264 : 1920 x 1080 (rognage)', (W = 1920) And (H = 1080));
  { depaquetage RTP (FU-A) et ecriture d'un MP4 }
  BufInit(RtPps); BufInit(RtAu); BufInit(RtData); BufInit(RtSize); BufInit(RtTs); BufInit(RtKeys); BufInit(RtFu);
  RtN := 0; RtAuKey := False;
  Bb[0] := $68; Bb[1] := $EE; Bb[2] := $3C; Bb[3] := $80;
  BufAdd(RtPps, @Bb, 4);
  For K := 0 To 3 Do
  Begin
    { paquet RTP : en-tete 12 octets, FU-A debut et fin }
    FillChar(Bb, SizeOf(Bb), 0);
    Bb[0] := $80; Bb[1] := 96; Bb[3] := K * 2;
    Bb[4] := 0; Bb[5] := 0; Bb[6] := (K * 3000) Shr 8; Bb[7] := (K * 3000) And 255;
    If K = 0 Then Bb[12] := $7C Else Bb[12] := $5C;
    If K = 0 Then Bb[13] := $85 Else Bb[13] := $81;
    Bb[14] := $11; Bb[15] := $22;
    RtPacket(@Bb, 16);
    Bb[1] := 96 Or 128; Bb[3] := K * 2 + 1;
    Bb[13] := Bb[13] And $1F Or $40;
    Bb[14] := $33; Bb[15] := $44;
    RtPacket(@Bb, 16);
  End;
  Check('RTP H.264 : FU-A -> 4 images (1 cle)', (RtN = 4) And (RtKeys.N = 4) And (R32B(RtSize, 0) = 9) And
    (RtData.P^[4] = $65) And (RtData.P^[13] = $41));
  S := DataDir + 'TESTRTSP.MP4';
  Ok := RtWriteMp4(S);
  BufInit(B);
  Ok := Ok And FReadAll(S, B, 100000);
  Check('Fichier MP4 (ftyp, mdat, moov, avcC)', Ok And (B.N > 600) And (B.P^[4] = Ord('f')) And (B.P^[36] = Ord('m')) And
    (B.P^[37] = Ord('d')) And (B.P^[40 + RtData.N + 4] = Ord('m')) And (B.P^[40 + RtData.N + 5] = Ord('o')));
  Dummy0 := Ord(FDelete(S));
  RtFreeAll;
  { secrets et configuration }
  B.N := 0;
  S := 'Circle Of Life';
  SecSeal(@S[1], Length(S), B);
  T := '';
  For K := 0 To MinL(B.N, 255) - 1 Do T := T + Chr(B.P^[K]);
  Ok := SecOpen(B.P, B.N, Tk);
  Check('Secret chiffre puis relu', (T[1] = '~') And (Pos('Circle', T) = 0) And Ok And (TokStr(Tk) = S));
  B.P^[B.N - 1] := Ord('0') + (B.P^[B.N - 1] + 1) Mod 10;
  Check('Secret altere refuse', Not SecOpen(B.P, B.N, Tk));
  { configuration : ecrite puis relue }
  T := IniPath;
  IniPath := DataDir + 'WTEST.INI';
  A := NewAcct;
  Acc[A].Name := 'Essai'; Acc[A].Email := 'essai@exemple.org'; Acc[A].HwId := NewUuid; Acc[A].Region := 'u011';
  Acc[A].AcctId := '42'; Acc[A].Expire := NowSec + 3600;
  TokSetS(Acc[A].TokA, 'jeton-acces-XYZZY-0123456789');
  TokSetS(Acc[A].TokR, 'jeton-renouvellement-PLUGH-9876543210');
  F := NewFold('Garage');
  C := NewIpCam;
  IpCams[C].Name := 'Porte'; IpCams[C].Brand := BR_AMCREST; IpCams[C].Fold := F; IpCams[C].Host := '10.0.2.2';
  IpCams[C].Port := 8082; IpCams[C].User := 'admin'; IpCams[C].Pass := 'MotDePasse!42';
  Ok := SaveConfig;
  BufFree(B); BufInit(B);
  Ok := Ok And FReadAll(IniPath, B, 200000);
  S := '';
  E := 0;
  For K := 0 To B.N - 14 Do
  Begin
    If (B.P^[K] = Ord('M')) And (B.P^[K + 1] = Ord('o')) And (B.P^[K + 2] = Ord('t')) And (B.P^[K + 3] = Ord('D')) Then E := 1;
    If (B.P^[K] = Ord('X')) And (B.P^[K + 1] = Ord('Y')) And (B.P^[K + 2] = Ord('Z')) And (B.P^[K + 3] = Ord('Z')) Then E := 1;
    If (B.P^[K] = Ord('P')) And (B.P^[K + 1] = Ord('L')) And (B.P^[K + 2] = Ord('U')) And (B.P^[K + 3] = Ord('G')) Then E := 1;
  End;
  Check('Configuration ecrite sans secret en clair', Ok And (B.N > 100) And (E = 0));
  For K := 0 To MaxAcct - 1 Do FillChar(Acc[K], SizeOf(TAcct), 0);
  For K := 0 To MaxIpCam - 1 Do FillChar(IpCams[K], SizeOf(TIpCam), 0);
  For K := 0 To MaxFold - 1 Do FillChar(Folds[K], SizeOf(TFold), 0);
  LoadConfig;
  A := -1; C := -1;
  For K := 0 To MaxAcct - 1 Do If Acc[K].Used Then A := K;
  For K := 0 To MaxIpCam - 1 Do If IpCams[K].Used Then C := K;
  Check('Configuration relue (compte et jetons)', (A >= 0) And (Acc[MaxL(0, A)].Email = 'essai@exemple.org') And
    (TokStr(Acc[MaxL(0, A)].TokR) = 'jeton-renouvellement-PLUGH-9876543210') And (Acc[MaxL(0, A)].Region = 'u011') And
    (Acc[MaxL(0, A)].State = AS_BUSY));
  Check('Configuration relue (camera et mot de passe)', (C >= 0) And (IpCams[MaxL(0, C)].Pass = 'MotDePasse!42') And
    (IpCams[MaxL(0, C)].Port = 8082) And (IpCams[MaxL(0, C)].Brand = BR_AMCREST) And
    (Folds[MaxL(0, IpCams[MaxL(0, C)].Fold)].Name = 'Garage'));
  Dummy0 := Ord(FDelete(IniPath));
  IniPath := T;
  { scene de demonstration }
  DrawScene(Img, SC_ENTREE, 12 * 3600, 5000, True, 'Entree');
  Check('Scene de demonstration (320 x 180)', (Img.W = DemoW) And (Img.H = DemoH));
  ImgFree(Img);
  BufFree(B); BufFree(B2);
  Log('WATCHIUM /TEST : ' + IStr(TstN) + ' essais, ' + IStr(TstOk) + ' OK, ' + IStr(TstN - TstOk) + ' ECHEC');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, T, K : LongInt;
  AnyReal : Boolean;

BEGIN
  TestMode := UpS(ParamStr(1)) = '/TEST';
  LockSem := 0;
  Dummy0 := DosCreateMutexSem(0, LongInt(@LockSem), 0, 0);
  LockOn := LockSem <> 0;
  For K := 0 To 63 Do SinTab[K] := Round(Sin(K * 2.0 * Pi / 64.0) * 256.0);
  HSock := -1;
  BufInit(RspHdr); BufInit(RspBody); BufInit(MjFrame);
  For K := 0 To MaxSlot - 1 Do Begin ImgInit(Slots[K]); SlotAt[K] := 0; End;
  ImgInit(ViewImg); ImgInit(WkTmp);
  ClipAcct := -1; ClipIp := -1; ClipSel := -1; ClipN := 0; ClipVN := 0;
  SelKind := NK_NONE; SelIx := -1; ViewMode := VM_WELCOME; HoverTool := -1;
  LvFree := True; LvOn := False; PendAcct := -1;
  OptAutoMin := 15; OptSnapMs := 1000; OptTileSz := 1; OptToolbar := True; OptStatus := True;
  OptVidPlay := 'C:\VIDPLAY.EXE'; OptDemo := False;
  RndStir;
  EnvBlink := GetEnvS('WATCHIUM_BLINK');
  FindDirs;
  LoadKey;
  If TestMode Then
  Begin
    RunTest;
    Dummy0 := DosExit(1, 0);
  End;
  LoadConfig;
  AnyReal := False;
  For K := 0 To MaxAcct - 1 Do If Acc[K].Used Then AnyReal := True;
  For K := 0 To MaxIpCam - 1 Do If IpCams[K].Used Then AnyReal := True;
  If Not AnyReal Then OptDemo := True;
  If OptDemo Then DemoAdd;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; TreeSb := 0; RightSb := 0;
  Dummy0 := WinRegisterClass(Hab, Z('WtMain'), LongInt(@MainProc), CS_SIZEREDRAW, 0);
  Dummy0 := WinRegisterClass(Hab, Z('WtDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('WtMain'), Z(AppName + ' - cam'#130'ras de surveillance'),
                              WS_CLIPCHILDREN, 0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy0 := DosExit(1, 1);
  TreeSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                            ID_TREESB, 0, 0);
  RightSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                             ID_RIGHTSB, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinL(Sw, 800); Fh := MinL(Sh, 600);
  If Sh <= 480 Then Fh := Sh;
  Dummy0 := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                            SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  TreeBuild;
  Layout;
  If RowN > 0 Then SelNode(Rows[0].Kind, Rows[0].Ix);
  SyncScroll;
  UpdateMenus;
  { fil de travail (reseau, decodage) }
  WkQuit := False;
  WkTid := 0;
  Dummy0 := DosCreateThread(LongInt(@WkTid), LongInt(@WkThread), 0, 0, 1048576);
  For K := 0 To MaxAcct - 1 Do
    If Acc[K].Used And Not Acc[K].Demo And (Acc[K].TokR.N > 0) Then QueueHome(K);
  If EnvBlink <> '' Then SetStatus('Serveur Blink d''essai (WATCHIUM_BLINK) : ' + EnvBlink)
  Else If OptDemo And Not AnyReal Then SetStatus('Mode d'#130'monstration : ajoutez un compte Blink ou une cam'#130'ra IP (menu Fichier)');
  Dummy0 := WinStartTimer(Hab, MainWnd, 1, 100);
  Dummy0 := WinSetFocus(HWND_DESKTOP, MainWnd);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy0 := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy0 := WinStopTimer(Hab, MainWnd, 1);
  If ConfigDirty Then Dummy0 := Ord(SaveConfig);
  LiveStop;
  Lock;
  WkQuit := True; WkAbort := True;
  Unlock;
  T := 0;
  While WkAlive And (T < 150) Do
  Begin
    Dummy0 := DosSleep(20);
    Inc(T);
  End;
  Dummy0 := WinDestroyWindow(Frame);
  Dummy0 := WinDestroyMsgQueue(Hmq);
  Dummy0 := WinTerminate(Hab);
  Dummy0 := DosExit(1, 0);
END.
