{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TELEGRAM - Messagerie Telegram : client Telegram pour
  Presentation Manager (vrai compte, protocole MTProto 2.0) avec la
  camera USB pour les photos et les messages video.
}

{ Messagerie Telegram (TELEGRAM.EXE, dossier Outils reseau)

  Le programme parle directement aux serveurs de Telegram, comme les
  applications officielles, avec le protocole MTProto 2.0. Il se connecte
  a un vrai compte (numero de telephone, code recu, mot de passe de la
  validation en deux etapes) et garde la session chiffree dans
  C:\TELEGRAM\SESSION.DAT.

  api_id et api_hash. Telegram n'accepte que les programmes enregistres :
  l'utilisateur cree sa propre application sur https://my.telegram.org
  (API development tools) et entre api_id et api_hash dans Options,
  Parametres de connexion. Ils sont gardes dans OS2.INI (application
  PM_Telegram) ; aucun identifiant n'est ecrit dans ce source.

  Les parties du programme :

  1. Cryptographie (SHA-1, SHA-256, SHA-512, HMAC, PBKDF2, AES-256 en
     mode IGE, grands nombres avec multiplication de Montgomery ecrite en
     assembleur 386, RSA, Diffie-Hellman). Les longs calculs appellent
     CryptoTick, qui rend le verrou a la fenetre toutes les 40 ms.

  2. Le schema TL : TOOLS/MKTL.PY ecrit dans ce source (bloc entre les
     marques " Schema TL ") les constructeurs et les fonctions de la couche
     de l'API utilises ici, sous une forme compacte (nom, numero, champs et
     leurs genres). Le decodeur generique lit une reponse en un arbre de
     noeuds (DOM) : DF (champ), DI, DL, DS (texte en page 850), DFirst et
     DNext (vecteurs), DCons (constructeur). L'arbre est refait a chaque
     appel (RpcCall).

  3. Le transport et la session : cle d'autorisation (req_pq_multi,
     req_DH_params chiffre en RSA_PAD, set_client_DH_params), messages
     chiffres (msg_key, AES-IGE), conteneurs, acquittements, sel du
     serveur, bad_msg_notification, *_MIGRATE_X. Deux transports : TCP
     (format " intermediate ", port 443) ou HTTPS (POST /apiw1 vers
     pluto, venus, aurora, vesta ou flora.web.telegram.org, par TLS32.DLL),
     avec un mandataire HTTP (CONNECT) facultatif. En mode automatique,
     le programme essaie TCP puis HTTPS.

  4. Telegram : utilisateurs, groupes et canaux (entites), liste des
     conversations (messages.getDialogs), historique (messages.getHistory),
     nouvelles (updates.getDifference toutes les 3 s), envoi de texte, de
     photos et de videos (upload.saveFilePart puis messages.sendMedia),
     photos recues (upload.getFile, au besoin sur un autre centre de
     donnees avec auth.exportAuthorization et importAuthorization), mot de
     passe SRP (account.getPassword, auth.checkPassword).

  5. La camera (CAMERA.DLL, chargee a la demande) : un fil de calcul lit
     les images (MJPEG, YUY2 ou NV12), les decode pour l'apercu, fait les
     photos (encodeur JPEG de base 4:2:0, qualite 85) et les videos :
     H.264 du profil de base en macroblocs I_PCM (sans compression,
     decodable partout) a 8 images par seconde, mis dans un fichier MP4
     (ftyp, moov, mdat). Un message video " rond " de Telegram est une
     video carree (240 x 240) marquee round_message.

  6. L'interface : liste des conversations a gauche, bulles des messages
     (les miens a droite), ligne de saisie et bouton Envoyer, barre d'etat.
     Menus Fichier, Conversation, Camera, Options, Aide. La fenetre de la
     camera montre l'apercu (GpiDrawBits) avec les boutons Photo et Video ;
     une visionneuse affiche les photos recues ; le journal du protocole
     est une liste.

  Fils : la fenetre (PM), la tache reseau (NetThread) et le fil de calcul
  de la camera. La tache reseau tient le verrou (semaphore) sauf pendant
  ses attentes ; la fenetre le prend pour chaque message. Le fil de la
  camera n'utilise pas de chaines.

  Mode d'essai : TELEGRAM /TEST [mandataire [T]] ecrit sur COM1 les essais
  du JPEG, du MP4, du calcul SRP et, avec un mandataire, une connexion a un
  centre de donnees (cle d'autorisation, help.getNearestDc, auth.sendCode).

  Limites : pas d'appels video en direct (protocole VoIP de Telegram) ;
  la camera sert aux photos et aux messages video. Pas de secret
  (chats chiffres de bout en bout), pas d'autocollants animes.
}

Program TELEGRAM;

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
  WM_TGEVENT = WM_USER + 1;            { evenement de la tache reseau }
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WC_ENTRYFIELD = $FFFF0006; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  CBS_DROPDOWNLIST = 4; CBN_LBSELECT = 3;
  SBS_VERT = 1;
  EM_SETTEXTLIMIT = $0143;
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
  PVK_DOWN = $18; PVK_ENTER = $1E; PVK_F1 = $20;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000; ClrTeal = $008080; ClrBlack = 0;
  ClrYellow = $FFFF00; ClrCyan = $00FFFF; ClrLtGray = $C0C0C0;
  ChW = 8; ChH = 16;                   { police 8 x 16 }
  IniApp = 'PM_Telegram';
  AppName = 'Messagerie Telegram';
  AppVer = 'Messagerie Telegram pour OS2-Zero 1.0 (MTProto 2.0)';

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;
  PByt = ^Byte;
  PLng = ^LongInt;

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
Function DosSetFilePtr(H, Ofs, Meth, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
Function DosLoadModule(PErr, CbErr, PName, PH : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord_, PName, PAddr : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PVal : LongInt) : LongInt; External 'DOSCALLS';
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
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, PInfo, N, PPts, Rop, Opt : LongInt) : LongInt; External 'PMGPI';
{ ---- PMMERGE (profils) ---- }
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';

Var
  Dummy0 : LongInt;
  TickOk : Boolean;
  TestMode : Boolean;                  { /TEST : essais sur COM1 }
  LockSem : LongInt;
  LockOn : Boolean;

{ ligne sur le port serie COM1 (mode /TEST) }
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

{ le verrou : la tache reseau le tient sauf pendant les attentes ; la
  fenetre le prend pour chaque message (chaines temporaires communes) }
Procedure BigLock;
Begin
  If Not LockOn Then Exit;
  Dummy0 := DosRequestMutexSem(LockSem, -1);
End;

Procedure BigUnlock;
Begin
  If Not LockOn Then Exit;
  Dummy0 := DosReleaseMutexSem(LockSem);
End;

Var
  NetStop : Boolean;                   { arret demande (calculs longs) }
  TickLast : LongInt;

{ appelee pendant les longs calculs (exponentiation, PBKDF2) : laisse
  respirer la fenetre ; faux si l'arret est demande }
Function CryptoTick(A, B : LongInt) : Boolean;
Begin
  If MsCount - TickLast > 40 Then
  Begin
    BigUnlock;
    Dummy0 := DosSleep(1);
    BigLock;
    TickLast := MsCount;
  End;
  CryptoTick := Not NetStop;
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

Function TrimS(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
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

{ journal du protocole : COM1 en mode /TEST, fenetre Journal sinon }
Procedure ProtoLog(Const S : String); Forward;
{ ==================================================================== }
{ Cryptographie : SHA-1, SHA-256, SHA-512, HMAC, PBKDF2, AES-256 (IGE),  }
{ grands nombres (Montgomery en assembleur 386), RSA, Diffie-Hellman.   }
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
  Sha5K : Array[0..159] Of LongInt = (
    $428A2F98, LongInt($D728AE22), $71374491, $23EF65CD, LongInt($B5C0FBCF), LongInt($EC4D3B2F), LongInt($E9B5DBA5), LongInt($8189DBBC),
    $3956C25B, LongInt($F348B538), $59F111F1, LongInt($B605D019), LongInt($923F82A4), LongInt($AF194F9B), LongInt($AB1C5ED5), LongInt($DA6D8118),
    LongInt($D807AA98), LongInt($A3030242), $12835B01, $45706FBE, $243185BE, $4EE4B28C, $550C7DC3, LongInt($D5FFB4E2),
    $72BE5D74, LongInt($F27B896F), LongInt($80DEB1FE), $3B1696B1, LongInt($9BDC06A7), $25C71235, LongInt($C19BF174), LongInt($CF692694),
    LongInt($E49B69C1), LongInt($9EF14AD2), LongInt($EFBE4786), $384F25E3, $0FC19DC6, LongInt($8B8CD5B5), $240CA1CC, $77AC9C65,
    $2DE92C6F, $592B0275, $4A7484AA, $6EA6E483, $5CB0A9DC, LongInt($BD41FBD4), $76F988DA, LongInt($831153B5),
    LongInt($983E5152), LongInt($EE66DFAB), LongInt($A831C66D), $2DB43210, LongInt($B00327C8), LongInt($98FB213F), LongInt($BF597FC7), LongInt($BEEF0EE4),
    LongInt($C6E00BF3), $3DA88FC2, LongInt($D5A79147), LongInt($930AA725), $06CA6351, $E003826F, $14292967, $0A0E6E70,
    $27B70A85, $46D22FFC, $2E1B2138, $5C26C926, $4D2C6DFC, $5AC42AED, $53380D13, LongInt($9D95B3DF),
    $650A7354, LongInt($8BAF63DE), $766A0ABB, $3C77B2A8, LongInt($81C2C92E), $47EDAEE6, LongInt($92722C85), $1482353B,
    LongInt($A2BFE8A1), $4CF10364, LongInt($A81A664B), LongInt($BC423001), LongInt($C24B8B70), LongInt($D0F89791), LongInt($C76C51A3), $0654BE30,
    LongInt($D192E819), LongInt($D6EF5218), LongInt($D6990624), $5565A910, LongInt($F40E3585), $5771202A, $106AA070, $32BBD1B8,
    $19A4C116, LongInt($B8D2D0C8), $1E376C08, $5141AB53, $2748774C, LongInt($DF8EEB99), $34B0BCB5, LongInt($E19B48A8),
    $391C0CB3, LongInt($C5C95A63), $4ED8AA4A, LongInt($E3418ACB), $5B9CCA4F, $7763E373, $682E6FF3, LongInt($D6B2B8A3),
    $748F82EE, $5DEFB2FC, $78A5636F, $43172F60, LongInt($84C87814), LongInt($A1F0AB72), LongInt($8CC70208), $1A6439EC,
    LongInt($90BEFFFA), $23631E28, LongInt($A4506CEB), LongInt($DE82BDE9), LongInt($BEF9A3F7), LongInt($B2C67915), LongInt($C67178F2), LongInt($E372532B),
    LongInt($CA273ECE), LongInt($EA26619C), LongInt($D186B8C7), $21C0C207, LongInt($EADA7DD6), LongInt($CDE0EB1E), LongInt($F57D4F7F), LongInt($EE6ED178),
    $06F067AA, $72176FBA, $0A637DC5, LongInt($A2C898A6), $113F9804, LongInt($BEF90DAE), $1B710B35, $131C471B,
    $28DB77F5, $23047D84, $32CAAB7B, $40C72493, $3C9EBE0A, $15C9BEBC, $431D67C4, LongInt($9C100D4C),
    $4CC5D4BE, LongInt($CB3E42B6), $597F299C, LongInt($FC657E2A), $5FCB6FAB, $3AD6FAEC, $6C44198C, $4A475817);
  Sha512Iv : Array[0..15] Of LongInt = ($6A09E667, LongInt($F3BCC908), LongInt($BB67AE85), LongInt($84CAA73B), $3C6EF372, LongInt($FE94F82B),
    LongInt($A54FF53A), $5F1D36F1, $510E527F, LongInt($ADE682D1), LongInt($9B05688C), $2B3E6C1F, $1F83D9AB, LongInt($FB41BD6B), $5BE0CD19, $137E2179);
  SBox : Array[0..255] Of Byte = (
    $63, $7C, $77, $7B, $F2, $6B, $6F, $C5, $30, $01, $67, $2B, $FE, $D7, $AB, $76,
    $CA, $82, $C9, $7D, $FA, $59, $47, $F0, $AD, $D4, $A2, $AF, $9C, $A4, $72, $C0,
    $B7, $FD, $93, $26, $36, $3F, $F7, $CC, $34, $A5, $E5, $F1, $71, $D8, $31, $15,
    $04, $C7, $23, $C3, $18, $96, $05, $9A, $07, $12, $80, $E2, $EB, $27, $B2, $75,
    $09, $83, $2C, $1A, $1B, $6E, $5A, $A0, $52, $3B, $D6, $B3, $29, $E3, $2F, $84,
    $53, $D1, $00, $ED, $20, $FC, $B1, $5B, $6A, $CB, $BE, $39, $4A, $4C, $58, $CF,
    $D0, $EF, $AA, $FB, $43, $4D, $33, $85, $45, $F9, $02, $7F, $50, $3C, $9F, $A8,
    $51, $A3, $40, $8F, $92, $9D, $38, $F5, $BC, $B6, $DA, $21, $10, $FF, $F3, $D2,
    $CD, $0C, $13, $EC, $5F, $97, $44, $17, $C4, $A7, $7E, $3D, $64, $5D, $19, $73,
    $60, $81, $4F, $DC, $22, $2A, $90, $88, $46, $EE, $B8, $14, $DE, $5E, $0B, $DB,
    $E0, $32, $3A, $0A, $49, $06, $24, $5C, $C2, $D3, $AC, $62, $91, $95, $E4, $79,
    $E7, $C8, $37, $6D, $8D, $D5, $4E, $A9, $6C, $56, $F4, $EA, $65, $7A, $AE, $08,
    $BA, $78, $25, $2E, $1C, $A6, $B4, $C6, $E8, $DD, $74, $1F, $4B, $BD, $8B, $8A,
    $70, $3E, $B5, $66, $48, $03, $F6, $0E, $61, $35, $57, $B9, $86, $C1, $1D, $9E,
    $E1, $F8, $98, $11, $69, $D9, $8E, $94, $9B, $1E, $87, $E9, $CE, $55, $28, $DF,
    $8C, $A1, $89, $0D, $BF, $E6, $42, $68, $41, $99, $2D, $0F, $B0, $54, $BB, $16);

Type
  TB16 = Array[0..15] Of Byte;
  TB20 = Array[0..19] Of Byte;
  TB32 = Array[0..31] Of Byte;
  TB64 = Array[0..63] Of Byte;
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
  TSha5 = Record
    H : Array[0..15] Of LongInt;
    B : Array[0..127] Of Byte;
    N, T : LongInt;
  End;
  TAesKey = Record
    Ek : Array[0..59] Of LongInt;      { cles des tours (chiffrement) }
    Dk : Array[0..59] Of LongInt;      { cles des tours (dechiffrement) }
  End;

Var
  InvSBox : Array[0..255] Of Byte;
  Te0, Te1, Te2, Te3 : Array[0..255] Of LongInt;
  Td0, Td1, Td2, Td3 : Array[0..255] Of LongInt;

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

Function G32L(P : PBytes; O : LongInt) : LongInt;
Begin
  G32L := P^[O] Or (P^[O + 1] Shl 8) Or (P^[O + 2] Shl 16) Or (P^[O + 3] Shl 24);
End;

Procedure S32L(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := Sr(V, 24);
End;

{ --- SHA-1 (MTProto : auth_key_id, cles temporaires de l'echange) --- }

Procedure Sha1Init(Var C : TSha1);
Begin
  C.H[0] := $67452301; C.H[1] := LongInt($EFCDAB89); C.H[2] := LongInt($98BADCFE);
  C.H[3] := $10325476; C.H[4] := LongInt($C3D2E1F0);
  C.N := 0; C.T := 0;
End;

Procedure Sha1Block(Var C : TSha1);
Var W : Array[0..79] Of LongInt; A, B, Cc, D, E, F, I, Tmp : LongInt;
Begin
  For I := 0 To 15 Do W[I] := G32B(@C.B, I * 4);
  For I := 16 To 79 Do W[I] := Rol(W[I - 3] Xor W[I - 8] Xor W[I - 14] Xor W[I - 16], 1);
  A := C.H[0]; B := C.H[1]; Cc := C.H[2]; D := C.H[3]; E := C.H[4];
  For I := 0 To 79 Do
  Begin
    If I < 20 Then F := ((B And Cc) Or ((Not B) And D)) + $5A827999
    Else If I < 40 Then F := (B Xor Cc Xor D) + $6ED9EBA1
    Else If I < 60 Then F := ((B And Cc) Or (B And D) Or (Cc And D)) + LongInt($8F1BBCDC)
    Else F := (B Xor Cc Xor D) + LongInt($CA62C1D6);
    Tmp := Rol(A, 5) + F + E + W[I];
    E := D; D := Cc; Cc := Rol(B, 30); B := A; A := Tmp;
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
Var L, I : LongInt; Z : Array[0..7] Of Byte;
Begin
  L := C.T;
  Z[0] := $80;
  Sha1Upd(C, @Z, 1);
  Z[0] := 0;
  While C.N <> 56 Do Sha1Upd(C, @Z, 1);
  Z[0] := 0; Z[1] := 0; Z[2] := 0; Z[3] := Sr(L, 29);
  S32B(@Z, 4, L Shl 3);
  Sha1Upd(C, @Z, 8);
  For I := 0 To 4 Do S32B(@Out_, I * 4, C.H[I]);
End;

Procedure Sha1(P : PBytes; N : LongInt; Var Out_ : TB20);
Var C : TSha1;
Begin
  Sha1Init(C); Sha1Upd(C, P, N); Sha1Final(C, Out_);
End;

{ --- SHA-256 (MTProto 2.0 : msg_key, cles des messages, SRP) --- }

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
Var L, I : LongInt; Z : Array[0..7] Of Byte;
Begin
  L := C.T;
  Z[0] := $80;
  Sha2Upd(C, @Z, 1);
  Z[0] := 0;
  While C.N <> 56 Do Sha2Upd(C, @Z, 1);
  Z[0] := 0; Z[1] := 0; Z[2] := 0; Z[3] := Sr(L, 29);
  S32B(@Z, 4, L Shl 3);
  Sha2Upd(C, @Z, 8);
  For I := 0 To 7 Do S32B(@Out_, I * 4, C.H[I]);
End;

Procedure Sha256(P : PBytes; N : LongInt; Var Out_ : TB32);
Var C : TSha2;
Begin
  Sha2Init(C); Sha2Upd(C, P, N); Sha2Final(C, Out_);
End;

{ --- SHA-512 (PBKDF2-HMAC-SHA512 du mot de passe en deux etapes) --- }

Procedure Add64(Var Ah, Al : LongInt; Bh, Bl : LongInt);
Var L : LongInt;
Begin
  L := Al + Bl;
  Ah := Ah + Bh + Sr((Al And Bl) Or ((Al Or Bl) And (Not L)), 31);
  Al := L;
End;

Procedure Ror64(H, L, N : LongInt; Var Rh, Rl : LongInt);
Var T : LongInt;
Begin
  If N >= 32 Then Begin T := H; H := L; L := T; N := N - 32; End;
  If N = 0 Then Begin Rh := H; Rl := L; End
  Else
  Begin
    Rh := Sr(H, N) Or (L Shl (32 - N));
    Rl := Sr(L, N) Or (H Shl (32 - N));
  End;
End;

Procedure Sha5Block(Var C : TSha5);
Var W : Array[0..159] Of LongInt; I, Ah, Al, Bh, Bl, Th, Tl, T2h, T2l, Xh, Xl, Yh, Yl : LongInt;
    V : Array[0..15] Of LongInt;
Begin
  For I := 0 To 15 Do
  Begin
    W[I * 2] := G32B(@C.B, I * 8); W[I * 2 + 1] := G32B(@C.B, I * 8 + 4);
  End;
  For I := 16 To 79 Do
  Begin
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 1, Ah, Al);
    Ror64(W[(I - 15) * 2], W[(I - 15) * 2 + 1], 8, Bh, Bl);
    Xh := Ah Xor Bh Xor Sr(W[(I - 15) * 2], 7);
    Xl := Al Xor Bl Xor (Sr(W[(I - 15) * 2 + 1], 7) Or (W[(I - 15) * 2] Shl 25));
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 19, Ah, Al);
    Ror64(W[(I - 2) * 2], W[(I - 2) * 2 + 1], 61, Bh, Bl);
    Yh := Ah Xor Bh Xor Sr(W[(I - 2) * 2], 6);
    Yl := Al Xor Bl Xor (Sr(W[(I - 2) * 2 + 1], 6) Or (W[(I - 2) * 2] Shl 26));
    Th := W[(I - 16) * 2]; Tl := W[(I - 16) * 2 + 1];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, W[(I - 7) * 2], W[(I - 7) * 2 + 1]);
    Add64(Th, Tl, Yh, Yl);
    W[I * 2] := Th; W[I * 2 + 1] := Tl;
  End;
  For I := 0 To 15 Do V[I] := C.H[I];
  For I := 0 To 79 Do
  Begin
    Ror64(V[8], V[9], 14, Ah, Al);
    Ror64(V[8], V[9], 18, Bh, Bl);
    Xh := Ah Xor Bh; Xl := Al Xor Bl;
    Ror64(V[8], V[9], 41, Ah, Al);
    Xh := Xh Xor Ah; Xl := Xl Xor Al;
    Th := V[14]; Tl := V[15];
    Add64(Th, Tl, Xh, Xl);
    Add64(Th, Tl, (V[8] And V[10]) Xor ((Not V[8]) And V[12]), (V[9] And V[11]) Xor ((Not V[9]) And V[13]));
    Add64(Th, Tl, Sha5K[I * 2], Sha5K[I * 2 + 1]);
    Add64(Th, Tl, W[I * 2], W[I * 2 + 1]);
    Ror64(V[0], V[1], 28, Ah, Al);
    Ror64(V[0], V[1], 34, Bh, Bl);
    T2h := Ah Xor Bh; T2l := Al Xor Bl;
    Ror64(V[0], V[1], 39, Ah, Al);
    T2h := T2h Xor Ah; T2l := T2l Xor Al;
    Add64(T2h, T2l, (V[0] And V[2]) Xor (V[0] And V[4]) Xor (V[2] And V[4]),
                    (V[1] And V[3]) Xor (V[1] And V[5]) Xor (V[3] And V[5]));
    V[14] := V[12]; V[15] := V[13];
    V[12] := V[10]; V[13] := V[11];
    V[10] := V[8]; V[11] := V[9];
    V[8] := V[6]; V[9] := V[7];
    Add64(V[8], V[9], Th, Tl);
    V[6] := V[4]; V[7] := V[5];
    V[4] := V[2]; V[5] := V[3];
    V[2] := V[0]; V[3] := V[1];
    V[0] := Th; V[1] := Tl;
    Add64(V[0], V[1], T2h, T2l);
  End;
  For I := 0 To 7 Do Add64(C.H[I * 2], C.H[I * 2 + 1], V[I * 2], V[I * 2 + 1]);
End;

Procedure Sha5Init(Var C : TSha5);
Var K : LongInt;
Begin
  For K := 0 To 15 Do C.H[K] := Sha512Iv[K];
  C.N := 0; C.T := 0;
End;

Procedure Sha5Upd(Var C : TSha5; P : PBytes; N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To N - 1 Do
  Begin
    C.B[C.N] := P^[K]; Inc(C.N);
    If C.N = 128 Then Begin Sha5Block(C); C.N := 0; End;
  End;
  C.T := C.T + N;
End;

Procedure Sha5Final(Var C : TSha5; Var Out_ : TB64);
Var K, L : LongInt;
Begin
  L := C.T;
  C.B[C.N] := $80; Inc(C.N);
  If C.N > 112 Then
  Begin
    While C.N < 128 Do Begin C.B[C.N] := 0; Inc(C.N); End;
    Sha5Block(C); C.N := 0;
  End;
  While C.N < 128 Do Begin C.B[C.N] := 0; Inc(C.N); End;
  S32B(@C.B, 120, Sr(L, 29)); S32B(@C.B, 124, L Shl 3);
  Sha5Block(C);
  For K := 0 To 15 Do S32B(@Out_, K * 4, C.H[K]);
End;

Procedure Sha512(P : PBytes; N : LongInt; Var Out_ : TB64);
Var C : TSha5;
Begin
  Sha5Init(C); Sha5Upd(C, P, N); Sha5Final(C, Out_);
End;

{ PBKDF2-HMAC-SHA512 : une seule sortie de 64 octets (bloc 1) ; les etats
  interne et externe de la cle sont calcules une fois, chaque iteration
  ne coute alors que deux blocs SHA-512. Prog est appele toutes les 1000
  iterations (avance, abandon). }
Function Pbkdf2Sha512(Pw : PBytes; PwN : LongInt; Salt : PBytes; SaltN, Iter : LongInt;
  Var Out_ : TB64) : Boolean;
Var Kb : Array[0..127] Of Byte; I, J, K : LongInt; Ci, Co, C : TSha5; U, Tt : TB64;
    One : Array[0..3] Of Byte;
Begin
  Pbkdf2Sha512 := False;
  For I := 0 To 127 Do Kb[I] := 0;
  If PwN > 128 Then Sha512(Pw, PwN, U)
  Else For I := 0 To PwN - 1 Do Kb[I] := Pw^[I];
  If PwN > 128 Then For I := 0 To 63 Do Kb[I] := U[I];
  Sha5Init(Ci); Sha5Init(Co);
  For I := 0 To 127 Do U[I And 63] := 0;
  For I := 0 To 127 Do Kb[I] := Kb[I] Xor $36;
  Sha5Upd(Ci, @Kb, 128);
  For I := 0 To 127 Do Kb[I] := Kb[I] Xor ($36 Xor $5C);
  Sha5Upd(Co, @Kb, 128);
  For I := 0 To 127 Do Kb[I] := 0;
  { U1 = HMAC(P, S || INT(1)) }
  C := Ci; Sha5Upd(C, Salt, SaltN);
  One[0] := 0; One[1] := 0; One[2] := 0; One[3] := 1;
  Sha5Upd(C, @One, 4); Sha5Final(C, U);
  C := Co; Sha5Upd(C, @U, 64); Sha5Final(C, U);
  Tt := U;
  For J := 2 To Iter Do
  Begin
    C := Ci; Sha5Upd(C, @U, 64); Sha5Final(C, U);
    C := Co; Sha5Upd(C, @U, 64); Sha5Final(C, U);
    For K := 0 To 63 Do Tt[K] := Tt[K] Xor U[K];
    If (J Mod 500) = 0 Then
    Begin
      If Not CryptoTick(J, Iter) Then Exit;
    End;
  End;
  Out_ := Tt;
  Pbkdf2Sha512 := True;
End;

{ --- AES-256 a tables (chiffrement et dechiffrement), mode IGE --- }

Function XTime(B : LongInt) : LongInt;
Begin
  B := B Shl 1;
  If (B And $100) <> 0 Then B := B Xor $11B;
  XTime := B And 255;
End;

Function GMul(A, B : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := 0;
  While B <> 0 Do
  Begin
    If (B And 1) <> 0 Then R := R Xor A;
    A := XTime(A); B := B Shr 1;
  End;
  GMul := R;
End;

Procedure AesInitTables;
Var I, S, Si, W : LongInt;
Begin
  For I := 0 To 255 Do InvSBox[SBox[I]] := I;
  For I := 0 To 255 Do
  Begin
    S := SBox[I];
    W := (GMul(S, 2) Shl 24) Or (S Shl 16) Or (S Shl 8) Or GMul(S, 3);
    Te0[I] := W; Te1[I] := Ror(W, 8); Te2[I] := Ror(W, 16); Te3[I] := Ror(W, 24);
    Si := InvSBox[I];
    W := (GMul(Si, 14) Shl 24) Or (GMul(Si, 9) Shl 16) Or (GMul(Si, 13) Shl 8) Or GMul(Si, 11);
    Td0[I] := W; Td1[I] := Ror(W, 8); Td2[I] := Ror(W, 16); Td3[I] := Ror(W, 24);
  End;
End;

Procedure AesSetKey(Var K : TAesKey; Key : PBytes);
Var I, T, Rc, J : LongInt;
Begin
  For I := 0 To 7 Do K.Ek[I] := G32B(Key, I * 4);
  Rc := 1;
  For I := 8 To 59 Do
  Begin
    T := K.Ek[I - 1];
    If (I Mod 8) = 0 Then
    Begin
      T := (SBox[(T Shr 16) And 255] Shl 24) Or (SBox[(T Shr 8) And 255] Shl 16) Or
           (SBox[T And 255] Shl 8) Or SBox[Sr(T, 24)];
      T := T Xor (Rc Shl 24);
      Rc := XTime(Rc);
    End
    Else If (I Mod 8) = 4 Then
      T := (SBox[Sr(T, 24)] Shl 24) Or (SBox[(T Shr 16) And 255] Shl 16) Or
           (SBox[(T Shr 8) And 255] Shl 8) Or SBox[T And 255];
    K.Ek[I] := K.Ek[I - 8] Xor T;
  End;
  { cles de dechiffrement : ordre inverse, InvMixColumns sur les tours
    intermediaires }
  For I := 0 To 14 Do
    For J := 0 To 3 Do K.Dk[I * 4 + J] := K.Ek[(14 - I) * 4 + J];
  For I := 4 To 55 Do
  Begin
    T := K.Dk[I];
    K.Dk[I] := Td0[SBox[Sr(T, 24)]] Xor Td1[SBox[(T Shr 16) And 255]] Xor
               Td2[SBox[(T Shr 8) And 255]] Xor Td3[SBox[T And 255]];
  End;
End;

Procedure AesEnc(Var K : TAesKey; Src, Dst : PBytes);
Var S0, S1, S2, S3, T0, T1, T2, T3, R, O : LongInt;
Begin
  S0 := G32B(Src, 0) Xor K.Ek[0]; S1 := G32B(Src, 4) Xor K.Ek[1];
  S2 := G32B(Src, 8) Xor K.Ek[2]; S3 := G32B(Src, 12) Xor K.Ek[3];
  O := 4;
  For R := 1 To 13 Do
  Begin
    T0 := Te0[Sr(S0, 24)] Xor Te1[(S1 Shr 16) And 255] Xor Te2[(S2 Shr 8) And 255] Xor Te3[S3 And 255] Xor K.Ek[O];
    T1 := Te0[Sr(S1, 24)] Xor Te1[(S2 Shr 16) And 255] Xor Te2[(S3 Shr 8) And 255] Xor Te3[S0 And 255] Xor K.Ek[O + 1];
    T2 := Te0[Sr(S2, 24)] Xor Te1[(S3 Shr 16) And 255] Xor Te2[(S0 Shr 8) And 255] Xor Te3[S1 And 255] Xor K.Ek[O + 2];
    T3 := Te0[Sr(S3, 24)] Xor Te1[(S0 Shr 16) And 255] Xor Te2[(S1 Shr 8) And 255] Xor Te3[S2 And 255] Xor K.Ek[O + 3];
    S0 := T0; S1 := T1; S2 := T2; S3 := T3;
    O := O + 4;
  End;
  T0 := (SBox[Sr(S0, 24)] Shl 24) Or (SBox[(S1 Shr 16) And 255] Shl 16) Or (SBox[(S2 Shr 8) And 255] Shl 8) Or SBox[S3 And 255];
  T1 := (SBox[Sr(S1, 24)] Shl 24) Or (SBox[(S2 Shr 16) And 255] Shl 16) Or (SBox[(S3 Shr 8) And 255] Shl 8) Or SBox[S0 And 255];
  T2 := (SBox[Sr(S2, 24)] Shl 24) Or (SBox[(S3 Shr 16) And 255] Shl 16) Or (SBox[(S0 Shr 8) And 255] Shl 8) Or SBox[S1 And 255];
  T3 := (SBox[Sr(S3, 24)] Shl 24) Or (SBox[(S0 Shr 16) And 255] Shl 16) Or (SBox[(S1 Shr 8) And 255] Shl 8) Or SBox[S2 And 255];
  S32B(Dst, 0, T0 Xor K.Ek[56]); S32B(Dst, 4, T1 Xor K.Ek[57]);
  S32B(Dst, 8, T2 Xor K.Ek[58]); S32B(Dst, 12, T3 Xor K.Ek[59]);
End;

Procedure AesDec(Var K : TAesKey; Src, Dst : PBytes);
Var S0, S1, S2, S3, T0, T1, T2, T3, R, O : LongInt;
Begin
  S0 := G32B(Src, 0) Xor K.Dk[0]; S1 := G32B(Src, 4) Xor K.Dk[1];
  S2 := G32B(Src, 8) Xor K.Dk[2]; S3 := G32B(Src, 12) Xor K.Dk[3];
  O := 4;
  For R := 1 To 13 Do
  Begin
    T0 := Td0[Sr(S0, 24)] Xor Td1[(S3 Shr 16) And 255] Xor Td2[(S2 Shr 8) And 255] Xor Td3[S1 And 255] Xor K.Dk[O];
    T1 := Td0[Sr(S1, 24)] Xor Td1[(S0 Shr 16) And 255] Xor Td2[(S3 Shr 8) And 255] Xor Td3[S2 And 255] Xor K.Dk[O + 1];
    T2 := Td0[Sr(S2, 24)] Xor Td1[(S1 Shr 16) And 255] Xor Td2[(S0 Shr 8) And 255] Xor Td3[S3 And 255] Xor K.Dk[O + 2];
    T3 := Td0[Sr(S3, 24)] Xor Td1[(S2 Shr 16) And 255] Xor Td2[(S1 Shr 8) And 255] Xor Td3[S0 And 255] Xor K.Dk[O + 3];
    S0 := T0; S1 := T1; S2 := T2; S3 := T3;
    O := O + 4;
  End;
  T0 := (InvSBox[Sr(S0, 24)] Shl 24) Or (InvSBox[(S3 Shr 16) And 255] Shl 16) Or (InvSBox[(S2 Shr 8) And 255] Shl 8) Or InvSBox[S1 And 255];
  T1 := (InvSBox[Sr(S1, 24)] Shl 24) Or (InvSBox[(S0 Shr 16) And 255] Shl 16) Or (InvSBox[(S3 Shr 8) And 255] Shl 8) Or InvSBox[S2 And 255];
  T2 := (InvSBox[Sr(S2, 24)] Shl 24) Or (InvSBox[(S1 Shr 16) And 255] Shl 16) Or (InvSBox[(S0 Shr 8) And 255] Shl 8) Or InvSBox[S3 And 255];
  T3 := (InvSBox[Sr(S3, 24)] Shl 24) Or (InvSBox[(S2 Shr 16) And 255] Shl 16) Or (InvSBox[(S1 Shr 8) And 255] Shl 8) Or InvSBox[S0 And 255];
  S32B(Dst, 0, T0 Xor K.Dk[56]); S32B(Dst, 4, T1 Xor K.Dk[57]);
  S32B(Dst, 8, T2 Xor K.Dk[58]); S32B(Dst, 12, T3 Xor K.Dk[59]);
End;

{ IGE (Infinite Garble Extension) : Iv[0..15] = c(-1), Iv[16..31] =
  p(-1) ; c(i) = E(p(i) xor c(i-1)) xor p(i-1) ; sur place, N multiple
  de 16 }
Procedure IgeEnc(Var K : TAesKey; Iv, P : PBytes; N : LongInt);
Var Cp, Pp, T, Pc : TB16; I, J : LongInt;
Begin
  For J := 0 To 15 Do Begin Cp[J] := Iv^[J]; Pp[J] := Iv^[16 + J]; End;
  I := 0;
  While I < N Do
  Begin
    For J := 0 To 15 Do Begin Pc[J] := P^[I + J]; T[J] := P^[I + J] Xor Cp[J]; End;
    AesEnc(K, @T, @T);
    For J := 0 To 15 Do Begin T[J] := T[J] Xor Pp[J]; P^[I + J] := T[J]; End;
    Cp := T; Pp := Pc;
    I := I + 16;
  End;
End;

Procedure IgeDec(Var K : TAesKey; Iv, P : PBytes; N : LongInt);
Var Cp, Pp, T, Cc : TB16; I, J : LongInt;
Begin
  For J := 0 To 15 Do Begin Cp[J] := Iv^[J]; Pp[J] := Iv^[16 + J]; End;
  I := 0;
  While I < N Do
  Begin
    For J := 0 To 15 Do Begin Cc[J] := P^[I + J]; T[J] := P^[I + J] Xor Pp[J]; End;
    AesDec(K, @T, @T);
    For J := 0 To 15 Do Begin T[J] := T[J] Xor Cp[J]; P^[I + J] := T[J]; End;
    Pp := T; Cp := Cc;
    I := I + 16;
  End;
End;

{ --- hasard : RDTSC, horloge et compteur melanges par SHA-256 --- }

Var
  RndPool : TB32;
  RndCtr : LongInt;

Function PRdtsc : LongInt;
Var V : LongInt;
Begin
  asm
    db 0Fh, 31h
    mov V,eax
  end;
  PRdtsc := V;
End;

Procedure RndStir;
Var C : TSha2; V, I : LongInt;
Begin
  Sha2Init(C);
  Sha2Upd(C, @RndPool, 32);
  For I := 0 To 15 Do
  Begin
    V := PRdtsc; Sha2Upd(C, @V, 4);
    V := MsCount; Sha2Upd(C, @V, 4);
  End;
  Sha2Final(C, RndPool);
End;

Procedure RndFill(P : PBytes; N : LongInt);
Var C : TSha2; H : TB32; I, K, V : LongInt;
Begin
  I := 0;
  While I < N Do
  Begin
    Inc(RndCtr);
    Sha2Init(C);
    Sha2Upd(C, @RndPool, 32);
    Sha2Upd(C, @RndCtr, 4);
    V := PRdtsc; Sha2Upd(C, @V, 4);
    Sha2Final(C, H);
    For K := 0 To 31 Do
      If I + K < N Then P^[I + K] := H[K];
    I := I + 32;
  End;
  { le reservoir avance (retour en arriere impossible) }
  Sha2Init(C); Sha2Upd(C, @RndPool, 32); Sha2Upd(C, @H, 32); Sha2Final(C, RndPool);
End;

{ --- grands nombres : mots de 32 bits petit-boutistes ; produits par
  MUL du 386 (EDX:EAX) ; reduction de Montgomery --- }

Const
  BigMax = 140;                        { 4480 bits (produits 2048 x 2048) }

Type
  TBig = Record
    N : LongInt;                       { mots utiles }
    D : Array[0..BigMax - 1] Of LongInt;
  End;
  TMont = Record
    M : TBig;                          { module impair }
    K : LongInt;                       { mots du module }
    Ninv : LongInt;                    { -M^-1 mod 2^32 }
    R2 : TBig;                         { R^2 mod M }
    One : TBig;                        { R mod M (1 en representation) }
  End;

{ T[0..N-1] += A[0..N-1] * B, la retenue se propage au-dela de T[N-1] }
Procedure MacRow(T, A, B, N : LongInt);
Begin
  asm
    push esi
    push edi
    push ebx
    mov edi,T
    mov esi,A
    mov ecx,N
    xor ebx,ebx
  @l:
    mov eax,[esi]
    mul dword ptr [ebp+12]
    add eax,ebx
    adc edx,0
    add eax,[edi]
    adc edx,0
    mov [edi],eax
    mov ebx,edx
    add esi,4
    add edi,4
    dec ecx
    jnz @l
  @p:
    add [edi],ebx
    jnc @d
    mov ebx,1
    add edi,4
    jmp @p
  @d:
    pop ebx
    pop edi
    pop esi
  end;
End;

{ R = A + B (N mots) ; rend la retenue }
Function AddRow(R, A, B, N : LongInt) : LongInt;
Var Cy : LongInt;
Begin
  asm
    push esi
    push edi
    push ebx
    mov edi,R
    mov esi,A
    mov ebx,B
    mov ecx,N
    clc
  @l:
    mov eax,[esi]
    adc eax,[ebx]
    mov [edi],eax
    lea esi,[esi+4]
    lea ebx,[ebx+4]
    lea edi,[edi+4]
    dec ecx
    jnz @l
    mov eax,0
    adc eax,0
    mov Cy,eax
    pop ebx
    pop edi
    pop esi
  end;
  AddRow := Cy;
End;

{ R = A - B (N mots) ; rend l'emprunt }
Function SubRow(R, A, B, N : LongInt) : LongInt;
Var Cy : LongInt;
Begin
  asm
    push esi
    push edi
    push ebx
    mov edi,R
    mov esi,A
    mov ebx,B
    mov ecx,N
    clc
  @l:
    mov eax,[esi]
    sbb eax,[ebx]
    mov [edi],eax
    lea esi,[esi+4]
    lea ebx,[ebx+4]
    lea edi,[edi+4]
    dec ecx
    jnz @l
    mov eax,0
    adc eax,0
    mov Cy,eax
    pop ebx
    pop edi
    pop esi
  end;
  SubRow := Cy;
End;

{ comparaison non signee de deux mots }
Function UCmp(A, B : LongInt) : LongInt;
Begin
  If A = B Then UCmp := 0
  Else If (A Xor LongInt($80000000)) < (B Xor LongInt($80000000)) Then UCmp := -1
  Else UCmp := 1;
End;

Procedure BigZero(Var A : TBig);
Var I : LongInt;
Begin
  A.N := 0;
  For I := 0 To BigMax - 1 Do A.D[I] := 0;
End;

Procedure BigNorm(Var A : TBig);
Begin
  While (A.N > 0) And (A.D[A.N - 1] = 0) Do Dec(A.N);
End;

Procedure BigSetInt(Var A : TBig; V : LongInt);
Begin
  BigZero(A);
  A.D[0] := V;
  If V <> 0 Then A.N := 1;
End;

{ octets gros-boutistes -> nombre }
Procedure BigFromBytes(Var A : TBig; P : PBytes; L : LongInt);
Var I, W : LongInt;
Begin
  BigZero(A);
  For I := 0 To L - 1 Do
  Begin
    W := (L - 1 - I) Div 4;
    If W < BigMax Then
      A.D[W] := A.D[W] Or (P^[I] Shl (((L - 1 - I) Mod 4) * 8));
  End;
  A.N := (L + 3) Div 4;
  If A.N > BigMax Then A.N := BigMax;
  BigNorm(A);
End;

{ nombre -> L octets gros-boutistes (zeros a gauche) }
Procedure BigToBytes(Var A : TBig; P : PBytes; L : LongInt);
Var I, W : LongInt;
Begin
  For I := 0 To L - 1 Do
  Begin
    W := (L - 1 - I) Div 4;
    If W < BigMax Then P^[I] := (A.D[W] Shr (((L - 1 - I) Mod 4) * 8)) And 255
    Else P^[I] := 0;
  End;
End;

Function BigCmp(Var A, B : TBig) : LongInt;
Var I, N, C : LongInt;
Begin
  N := A.N;
  If B.N > N Then N := B.N;
  For I := N - 1 DownTo 0 Do
  Begin
    C := UCmp(A.D[I], B.D[I]);
    If C <> 0 Then Begin BigCmp := C; Exit; End;
  End;
  BigCmp := 0;
End;

{ A := A - B (A >= B) }
Procedure BigSubIn(Var A, B : TBig);
Var N, Bw, I : LongInt;
Begin
  N := A.N;
  If B.N > N Then N := B.N;
  If N = 0 Then Exit;
  Bw := SubRow(LongInt(@A.D[0]), LongInt(@A.D[0]), LongInt(@B.D[0]), N);
  A.N := N;
  BigNorm(A);
  I := Bw;
End;

{ A := A + B }
Procedure BigAddIn(Var A, B : TBig);
Var N, Cy : LongInt;
Begin
  N := A.N;
  If B.N > N Then N := B.N;
  If N = 0 Then Exit;
  Cy := AddRow(LongInt(@A.D[0]), LongInt(@A.D[0]), LongInt(@B.D[0]), N);
  If (Cy <> 0) And (N < BigMax) Then Begin A.D[N] := 1; Inc(N); End;
  A.N := N;
End;

{ R := A * B (produit complet) }
Procedure BigMul(Var A, B, R : TBig);
Var T : TBig; I : LongInt;
Begin
  BigZero(T);
  If (A.N > 0) And (B.N > 0) And (A.N + B.N < BigMax) Then
  Begin
    For I := 0 To B.N - 1 Do
      MacRow(LongInt(@T.D[I]), LongInt(@A.D[0]), B.D[I], A.N);
    T.N := A.N + B.N;
    BigNorm(T);
  End;
  R := T;
End;

Procedure BigShr1(Var A : TBig);
Var I : LongInt;
Begin
  For I := 0 To A.N - 1 Do
  Begin
    A.D[I] := Sr(A.D[I], 1);
    If I + 1 < A.N Then A.D[I] := A.D[I] Or (A.D[I + 1] Shl 31);
  End;
  BigNorm(A);
End;

Procedure BigShl1(Var A : TBig);
Var I : LongInt;
Begin
  If (A.N > 0) And (A.D[A.N - 1] < 0) And (A.N < BigMax) Then Inc(A.N);
  For I := A.N - 1 DownTo 0 Do
  Begin
    A.D[I] := A.D[I] Shl 1;
    If I > 0 Then A.D[I] := A.D[I] Or Sr(A.D[I - 1], 31);
  End;
End;

Function BigBits(Var A : TBig) : LongInt;
Var B, W : LongInt;
Begin
  If A.N = 0 Then Begin BigBits := 0; Exit; End;
  W := A.D[A.N - 1]; B := 0;
  While W <> 0 Do Begin W := Sr(W, 1); Inc(B); End;
  BigBits := (A.N - 1) * 32 + B;
End;

Function BigBit(Var A : TBig; I : LongInt) : LongInt;
Begin
  If (I Div 32) >= A.N Then BigBit := 0
  Else BigBit := (A.D[I Div 32] Shr (I Mod 32)) And 1;
End;

{ A := A mod M (reste par decalages, A < 2^BigMax) }
Procedure BigMod(Var A, M : TBig);
Var T : TBig; S : LongInt;
Begin
  If BigCmp(A, M) < 0 Then Exit;
  S := BigBits(A) - BigBits(M);
  T := M;
  While S > 0 Do Begin BigShl1(T); Dec(S); End;
  While True Do
  Begin
    If BigCmp(A, T) >= 0 Then BigSubIn(A, T);
    If BigCmp(T, M) = 0 Then Break;
    BigShr1(T);
  End;
End;

Procedure MontInit(Var C : TMont; Var M : TBig);
Var X, I : LongInt; T : TBig;
Begin
  C.M := M; BigNorm(C.M);
  C.K := C.M.N;
  { inverse de M[0] modulo 2^32 (Newton) }
  X := C.M.D[0];
  For I := 1 To 5 Do X := X * (2 - C.M.D[0] * X);
  C.Ninv := -X;
  { R mod M puis R^2 mod M par doublements }
  BigSetInt(T, 1);
  For I := 1 To 2 * 32 * C.K Do
  Begin
    BigShl1(T);
    If BigCmp(T, C.M) >= 0 Then BigSubIn(T, C.M);
    If I = 32 * C.K Then C.One := T;
  End;
  C.R2 := T;
End;

{ R := A * B * R^-1 mod M (A, B < M) }
Procedure MontMul(Var C : TMont; Var A, B, R : TBig);
Var T : TBig; I, K, U : LongInt;
Begin
  K := C.K;
  For I := 0 To 2 * K + 2 Do T.D[I] := 0;
  For I := 0 To K - 1 Do
  Begin
    MacRow(LongInt(@T.D[I]), LongInt(@A.D[0]), B.D[I], K);
    U := T.D[I] * C.Ninv;
    MacRow(LongInt(@T.D[I]), LongInt(@C.M.D[0]), U, K);
  End;
  BigZero(R);
  For I := 0 To K Do R.D[I] := T.D[K + I];
  R.N := K + 1;
  BigNorm(R);
  If BigCmp(R, C.M) >= 0 Then BigSubIn(R, C.M);
  { mots au-dela de A.N/B.N : A et B doivent avoir des zeros jusqu'a K }
End;

{ R := X^E mod M (X < M) ; fenetre de 4 bits ; CryptoTick laisse
  respirer le systeme }
Procedure ModExp(Var C : TMont; Var X, E, R : TBig);
Var Tb : Array[0..15] Of TBig; A, Xm : TBig; I, J, W, Bits : LongInt;
Begin
  MontMul(C, X, C.R2, Xm);
  Tb[0] := C.One;
  Tb[1] := Xm;
  For I := 2 To 15 Do MontMul(C, Tb[I - 1], Xm, Tb[I]);
  A := C.One;
  Bits := BigBits(E);
  I := ((Bits + 3) Div 4) * 4 - 4;
  While I >= 0 Do
  Begin
    For J := 1 To 4 Do MontMul(C, A, A, A);
    W := BigBit(E, I) Or (BigBit(E, I + 1) Shl 1) Or (BigBit(E, I + 2) Shl 2) Or (BigBit(E, I + 3) Shl 3);
    If W <> 0 Then MontMul(C, A, Tb[W], A);
    If (I Mod 64) = 0 Then TickOk := CryptoTick(Bits - I, Bits);
    I := I - 4;
  End;
  BigSetInt(Xm, 1);
  MontMul(C, A, Xm, R);
End;

{ pgcd binaire }
Procedure BigGcd(Var A0, B0, R : TBig);
Var A, B : TBig; Sh : LongInt;
Begin
  A := A0; B := B0; Sh := 0;
  If A.N = 0 Then Begin R := B; Exit; End;
  If B.N = 0 Then Begin R := A; Exit; End;
  While ((A.D[0] Or B.D[0]) And 1) = 0 Do Begin BigShr1(A); BigShr1(B); Inc(Sh); End;
  While (A.D[0] And 1) = 0 Do BigShr1(A);
  While B.N > 0 Do
  Begin
    While (B.D[0] And 1) = 0 Do BigShr1(B);
    If BigCmp(A, B) > 0 Then Begin R := A; A := B; B := R; End;
    BigSubIn(B, A);
  End;
  While Sh > 0 Do Begin BigShl1(A); Dec(Sh); End;
  R := A;
End;

{ factorisation de pq (64 bits, produit de deux nombres premiers) par
  la methode rho de Pollard (variante de Brent) dans le domaine de
  Montgomery ; P recoit le plus petit facteur }
Function FactorPQ(Var Pq, P, Q : TBig) : Boolean;
Var C : TMont; X, Y, Ys, Cc, Qq, D, Df, T, Rm : TBig; R, I, K, M, Lim, Tries : LongInt;
Begin
  FactorPQ := False;
  If (Pq.N = 0) Or ((Pq.D[0] And 1) = 0) Then Exit;
  MontInit(C, Pq);
  M := 128;
  For Tries := 1 To 20 Do
  Begin
    BigSetInt(Y, (PRdtsc And $FFFF) + 2);
    BigSetInt(Cc, Tries * 7 + 1);
    BigSetInt(Qq, 1); MontMul(C, Qq, C.R2, Qq);
    BigSetInt(D, 1);
    R := 1;
    Lim := 0;
    While (D.N = 1) And (D.D[0] = 1) And (Lim < 2000000) Do
    Begin
      X := Y;
      For I := 1 To R Do
      Begin
        MontMul(C, Y, Y, Y); BigAddIn(Y, Cc);
        If BigCmp(Y, C.M) >= 0 Then BigSubIn(Y, C.M);
      End;
      K := 0;
      While (K < R) And (D.N = 1) And (D.D[0] = 1) Do
      Begin
        Ys := Y;
        I := 0;
        While (I < M) And (I < R - K) Do
        Begin
          MontMul(C, Y, Y, Y); BigAddIn(Y, Cc);
          If BigCmp(Y, C.M) >= 0 Then BigSubIn(Y, C.M);
          If BigCmp(X, Y) >= 0 Then Begin Df := X; BigSubIn(Df, Y); End
          Else Begin Df := Y; BigSubIn(Df, X); End;
          If Df.N > 0 Then MontMul(C, Qq, Df, Qq);
          Inc(I);
        End;
        BigGcd(Qq, Pq, D);
        K := K + M;
        Lim := Lim + M;
      End;
      R := R * 2;
      TickOk := CryptoTick(Lim And $FFFF, 65536);
    End;
    If (D.N = 1) And (D.D[0] = 1) Then Continue;
    If BigCmp(D, Pq) = 0 Then
    Begin
      { retour pas a pas }
      Repeat
        MontMul(C, Ys, Ys, Ys); BigAddIn(Ys, Cc);
        If BigCmp(Ys, C.M) >= 0 Then BigSubIn(Ys, C.M);
        If BigCmp(X, Ys) >= 0 Then Begin Df := X; BigSubIn(Df, Ys); End
        Else Begin Df := Ys; BigSubIn(Df, X); End;
        BigGcd(Df, Pq, D);
      Until Not ((D.N = 1) And (D.D[0] = 1));
      If BigCmp(D, Pq) = 0 Then Continue;
    End;
    { Q = Pq / D par soustractions decalees }
    BigZero(T);
    Rm := Pq;
    K := BigBits(Pq) - BigBits(D);
    Df := D;
    For I := 1 To K Do BigShl1(Df);
    BigZero(Qq);
    For I := K DownTo 0 Do
    Begin
      BigShl1(Qq);
      If BigCmp(Rm, Df) >= 0 Then
      Begin
        BigSubIn(Rm, Df);
        If Qq.N = 0 Then Qq.N := 1;
        Qq.D[0] := Qq.D[0] Or 1;
      End;
      BigShr1(Df);
    End;
    If BigCmp(D, Qq) < 0 Then Begin P := D; Q := Qq; End
    Else Begin P := Qq; Q := D; End;
    FactorPQ := True;
    Exit;
  End;
End;

{ ==================================================================== }
{ Tampons, conversion UTF-8 <-> page 850, base 64, inflate (gzip)       }
{ ==================================================================== }

Type
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;
  TId = Record                         { entier de 64 bits (id, hachage) }
    Lo, Hi : LongInt;
  End;

Procedure BufInit(Var B : TBuf);
Begin
  B.P := Nil; B.N := 0; B.Cap := 0;
End;

Procedure BufNeed(Var B : TBuf; N : LongInt);
Var Q : PBytes; C : LongInt;
Begin
  If N <= B.Cap Then Exit;
  C := B.Cap * 2;
  If C < 4096 Then C := 4096;
  While C < N Do C := C * 2;
  GetMem(Q, C);
  If Q = Nil Then Exit;
  If B.N > 0 Then Move(B.P^[0], Q^[0], B.N);
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  B.P := Q; B.Cap := C;
End;

Procedure BufFree(Var B : TBuf);
Begin
  If B.P <> Nil Then FreeMem(B.P, B.Cap);
  BufInit(B);
End;

Procedure BufAdd(Var B : TBuf; P : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  BufNeed(B, B.N + N);
  If B.N + N > B.Cap Then Exit;
  Move(P^[0], B.P^[B.N], N);
  B.N := B.N + N;
End;

Procedure WI(Var B : TBuf; V : LongInt);
Var T : Array[0..3] Of Byte;
Begin
  S32L(@T, 0, V); BufAdd(B, @T, 4);
End;

Procedure WL(Var B : TBuf; Lo, Hi : LongInt);
Begin
  WI(B, Lo); WI(B, Hi);
End;

Procedure WId(Var B : TBuf; Var V : TId);
Begin
  WI(B, V.Lo); WI(B, V.Hi);
End;

{ chaine TL (octets bruts) : longueur sur 1 ou 4 octets, bourrage a 4 }
Procedure WRaw(Var B : TBuf; P : PBytes; N : LongInt);
Var H : Array[0..3] Of Byte; L : LongInt; Z : Array[0..3] Of Byte;
Begin
  If N < 254 Then
  Begin
    H[0] := N; BufAdd(B, @H, 1); L := 1 + N;
  End
  Else
  Begin
    H[0] := 254; H[1] := N And 255; H[2] := (N Shr 8) And 255; H[3] := (N Shr 16) And 255;
    BufAdd(B, @H, 4); L := 4 + N;
  End;
  BufAdd(B, P, N);
  Z[0] := 0; Z[1] := 0; Z[2] := 0; Z[3] := 0;
  If (L Mod 4) <> 0 Then BufAdd(B, @Z, 4 - (L Mod 4));
End;

Const
  { page 850 (80h a FFh) -> Unicode }
  U850 : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC,
    $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8,
    $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE,
    $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF,
    $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2,
    $25A0, $00A0);
  { Latin-1 (A0h a FFh) -> page 850 }
  L850 : Array[160..255] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238, 248, 241, 253,
    252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168, 183, 181, 182, 199, 142, 143,
    146, 128, 212, 144, 210, 211, 222, 214, 215, 216, 209, 165, 227, 224, 226, 229, 153, 158, 157,
    235, 233, 234, 154, 237, 232, 225, 133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137,
    141, 161, 140, 139, 208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231,
    152);

{ point de code Unicode -> caractere de la page 850 ; -1 : invisible ;
  les emojis et autres symboles deviennent '*' }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then UniTo850 := U
  Else If (U >= 160) And (U <= 255) Then UniTo850 := L850[U]
  Else
  Begin
    UniTo850 := 63;
    If U >= $1F000 Then UniTo850 := 42;
    Case U Of
      $2018, $2019, $201A, $2032 : UniTo850 := 39;
      $201C, $201D, $201E, $2033 : UniTo850 := 34;
      $2010, $2011, $2012, $2013, $2014, $2015, $2212 : UniTo850 := 45;
      $2022, $00B7 : UniTo850 := 250;
      $2026 : UniTo850 := 46;
      $20AC : UniTo850 := 69;
      $00A0, $2002, $2003, $2009, $200A, $202F : UniTo850 := 32;
      $200B, $200C, $200D, $FEFF, $FE0F, $200E, $200F : UniTo850 := -1;
      $2122 : UniTo850 := 84;
      $0152 : UniTo850 := 79;
      $0153 : UniTo850 := 111;
      $0178 : UniTo850 := 89;
      $2764, $2705, $2714, $2600..$26FF : UniTo850 := 42;
    Else
      For K := 128 To 255 Do
        If U850[K] = U Then UniTo850 := K;
    End;
  End;
End;

{ UTF-8 (A, N octets) -> page 850 dans Dst (Max octets) ; rend la longueur }
Function Utf8To850(A : PBytes; N : LongInt; Dst : PBytes; Max : LongInt) : LongInt;
Var I, B, U, Need, L, C : LongInt;
Begin
  L := 0; I := 0;
  While (I < N) And (L < Max) Do
  Begin
    B := A^[I];
    Inc(I);
    If B < $80 Then C := B
    Else
    Begin
      If (B And $E0) = $C0 Then Begin U := B And $1F; Need := 1; End
      Else If (B And $F0) = $E0 Then Begin U := B And $0F; Need := 2; End
      Else If (B And $F8) = $F0 Then Begin U := B And $07; Need := 3; End
      Else Begin U := 63; Need := 0; End;
      While (Need > 0) And (I < N) Do
      Begin
        U := (U Shl 6) Or (A^[I] And $3F);
        Inc(I); Dec(Need);
      End;
      C := UniTo850(U);
    End;
    If C = 10 Then C := 10
    Else If (C >= 0) And (C < 32) Then C := 32;
    If C >= 0 Then
    Begin
      Dst^[L] := C;
      Inc(L);
    End;
  End;
  Utf8To850 := L;
End;

{ page 850 -> UTF-8 ; rend le nombre d'octets ecrits a A }
Function EncodeCh(C : LongInt; A : PBytes) : LongInt;
Var U : LongInt;
Begin
  If C < 128 Then
  Begin
    A^[0] := C; EncodeCh := 1; Exit;
  End;
  U := U850[C];
  If U < $800 Then
  Begin
    A^[0] := $C0 Or (U Shr 6); A^[1] := $80 Or (U And $3F);
    EncodeCh := 2;
  End
  Else
  Begin
    A^[0] := $E0 Or (U Shr 12); A^[1] := $80 Or ((U Shr 6) And $3F);
    A^[2] := $80 Or (U And $3F);
    EncodeCh := 3;
  End;
End;

{ texte en page 850 (P, N) -> chaine TL en UTF-8 }
Procedure WText(Var B : TBuf; P : PBytes; N : LongInt);
Var T : TBuf; I, K : LongInt; E : Array[0..3] Of Byte;
Begin
  BufInit(T);
  BufNeed(T, N * 3 + 4);
  For I := 0 To N - 1 Do
  Begin
    K := EncodeCh(P^[I], @E);
    BufAdd(T, @E, K);
  End;
  If T.P <> Nil Then WRaw(B, T.P, T.N) Else WRaw(B, @E, 0);
  BufFree(T);
End;

Procedure WS(Var B : TBuf; Const S : String);
Var T : String;
Begin
  T := S;
  If Length(T) > 0 Then WText(B, @T[1], Length(T)) Else WRaw(B, @T, 0);
End;

{ chaine ASCII telle quelle (numeros, codes, hachages) }
Procedure WA(Var B : TBuf; Const S : String);
Var T : String;
Begin
  T := S;
  WRaw(B, @T[1], Length(T));
End;

Function B64Val(C : LongInt) : LongInt;
Begin
  If (C >= 65) And (C <= 90) Then B64Val := C - 65
  Else If (C >= 97) And (C <= 122) Then B64Val := C - 71
  Else If (C >= 48) And (C <= 57) Then B64Val := C + 4
  Else If C = 43 Then B64Val := 62
  Else If C = 47 Then B64Val := 63
  Else B64Val := -1;
End;

{ --- inflate (RFC 1951, gzip RFC 1952) en memoire --- }

Type
  THuff = Record
    Cnt : Array[0..15] Of LongInt;
    Sym : Array[0..287] Of LongInt;
  End;

Const
  LenBase : Array[0..28] Of LongInt = (3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17,
    19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258);
  LenExtra : Array[0..28] Of LongInt = (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1,
    2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0);
  DistBase : Array[0..29] Of LongInt = (1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33,
    49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097,
    6145, 8193, 12289, 16385, 24577);
  DistExtra : Array[0..29] Of LongInt = (0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4,
    5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13);
  ClOrder : Array[0..18] Of LongInt = (16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11,
    4, 12, 3, 13, 2, 14, 1, 15);

Var
  ZIn : PBytes;
  ZPos, ZEnd, ZBit, ZBitN : LongInt;
  ZErr : Boolean;
  ZLitW, ZDst, ZFixL, ZFixD : THuff;
  ZFixOk : Boolean;
  ZO : ^TBuf;

Function ZBits(N : LongInt) : LongInt;
Var V : LongInt;
Begin
  While ZBitN < N Do
  Begin
    If ZPos >= ZEnd Then Begin ZErr := True; ZBits := 0; Exit; End;
    ZBit := ZBit Or (ZIn^[ZPos] Shl ZBitN);
    Inc(ZPos);
    ZBitN := ZBitN + 8;
  End;
  V := ZBit And ((1 Shl N) - 1);
  ZBit := ZBit Shr N;
  ZBitN := ZBitN - N;
  ZBits := V;
End;

Procedure HuffBuild(Var H : THuff; Var Lens : Array Of LongInt; N : LongInt);
Var Offs : Array[0..15] Of LongInt; I : LongInt;
Begin
  For I := 0 To 15 Do H.Cnt[I] := 0;
  For I := 0 To N - 1 Do Inc(H.Cnt[Lens[I]]);
  H.Cnt[0] := 0;
  Offs[1] := 0;
  For I := 1 To 14 Do Offs[I + 1] := Offs[I] + H.Cnt[I];
  For I := 0 To N - 1 Do
    If Lens[I] <> 0 Then
    Begin
      H.Sym[Offs[Lens[I]]] := I;
      Inc(Offs[Lens[I]]);
    End;
End;

Function HuffDecode(Var H : THuff) : LongInt;
Var Code, First, Index, Len, C : LongInt;
Begin
  Code := 0; First := 0; Index := 0;
  For Len := 1 To 15 Do
  Begin
    If ZBitN = 0 Then
    Begin
      If ZPos >= ZEnd Then Begin ZErr := True; HuffDecode := -1; Exit; End;
      ZBit := ZIn^[ZPos]; Inc(ZPos); ZBitN := 8;
    End;
    Code := Code Or (ZBit And 1);
    ZBit := ZBit Shr 1;
    Dec(ZBitN);
    C := H.Cnt[Len];
    If Code - C < First Then
    Begin
      HuffDecode := H.Sym[Index + (Code - First)];
      Exit;
    End;
    Index := Index + C;
    First := (First + C) Shl 1;
    Code := Code Shl 1;
  End;
  ZErr := True;
  HuffDecode := -1;
End;

Procedure ZFixed;
Var L : Array[0..287] Of LongInt; I : LongInt;
Begin
  For I := 0 To 143 Do L[I] := 8;
  For I := 144 To 255 Do L[I] := 9;
  For I := 256 To 279 Do L[I] := 7;
  For I := 280 To 287 Do L[I] := 8;
  HuffBuild(ZFixL, L, 288);
  For I := 0 To 29 Do L[I] := 5;
  HuffBuild(ZFixD, L, 30);
  ZFixOk := True;
End;

Procedure ZOut(V : LongInt);
Begin
  If ZO^.N >= ZO^.Cap Then BufNeed(ZO^, ZO^.N + 1);
  If ZO^.N >= ZO^.Cap Then Begin ZErr := True; Exit; End;
  ZO^.P^[ZO^.N] := V; Inc(ZO^.N);
End;

Function ZCodes(Var Lit, Dst : THuff) : Boolean;
Var S, Len, D, I, K : LongInt;
Begin
  ZCodes := False;
  Repeat
    S := HuffDecode(Lit);
    If S < 0 Then Exit;
    If S < 256 Then ZOut(S)
    Else If S > 256 Then
    Begin
      S := S - 257;
      If S > 28 Then Exit;
      Len := LenBase[S] + ZBits(LenExtra[S]);
      D := HuffDecode(Dst);
      If (D < 0) Or (D > 29) Then Exit;
      D := DistBase[D] + ZBits(DistExtra[D]);
      If ZErr Or (D > ZO^.N) Then Exit;
      BufNeed(ZO^, ZO^.N + Len);
      If ZO^.N + Len > ZO^.Cap Then Exit;
      K := ZO^.N - D;
      For I := 0 To Len - 1 Do ZO^.P^[ZO^.N + I] := ZO^.P^[K + I];
      ZO^.N := ZO^.N + Len;
    End;
    If ZErr Then Exit;
  Until S = 256;
  ZCodes := True;
End;

Function ZDynamic : Boolean;
Var L : Array[0..319] Of LongInt; NL, ND, NC, I, S, Prev, R : LongInt;
    CL : THuff;
Begin
  ZDynamic := False;
  NL := ZBits(5) + 257; ND := ZBits(5) + 1; NC := ZBits(4) + 4;
  For I := 0 To 18 Do L[I] := 0;
  For I := 0 To NC - 1 Do L[ClOrder[I]] := ZBits(3);
  HuffBuild(CL, L, 19);
  I := 0;
  While I < NL + ND Do
  Begin
    S := HuffDecode(CL);
    If S < 0 Then Exit;
    If S < 16 Then Begin L[I] := S; Inc(I); End
    Else
    Begin
      Prev := 0;
      If S = 16 Then
      Begin
        If I = 0 Then Exit;
        Prev := L[I - 1]; R := 3 + ZBits(2);
      End
      Else If S = 17 Then R := 3 + ZBits(3)
      Else R := 11 + ZBits(7);
      If I + R > NL + ND Then Exit;
      While R > 0 Do Begin L[I] := Prev; Inc(I); Dec(R); End;
    End;
  End;
  If ZErr Then Exit;
  HuffBuild(ZLitW, L, NL);
  For I := 0 To ND - 1 Do L[I] := L[NL + I];
  HuffBuild(ZDst, L, ND);
  ZDynamic := True;
End;

{ flux gzip (ou zlib) Src[0..N-1] -> O (ajoute) }
Function Gunzip(Src : PBytes; N : LongInt; Var O : TBuf) : Boolean;
Var Fin, Typ, Len, NLen, I, Fl : LongInt;
Begin
  Gunzip := False;
  If N < 10 Then Exit;
  ZIn := Src; ZEnd := N; ZPos := 0;
  ZBit := 0; ZBitN := 0; ZErr := False; ZO := @O;
  If (Src^[0] = $1F) And (Src^[1] = $8B) Then
  Begin
    Fl := Src^[3]; ZPos := 10;
    If (Fl And 4) <> 0 Then ZPos := ZPos + 2 + Src^[ZPos] + Src^[ZPos + 1] * 256;
    If (Fl And 8) <> 0 Then Begin While (ZPos < N) And (Src^[ZPos] <> 0) Do Inc(ZPos); Inc(ZPos); End;
    If (Fl And 16) <> 0 Then Begin While (ZPos < N) And (Src^[ZPos] <> 0) Do Inc(ZPos); Inc(ZPos); End;
    If (Fl And 2) <> 0 Then ZPos := ZPos + 2;
  End
  Else If (Src^[0] And 15) = 8 Then ZPos := 2;
  If Not ZFixOk Then ZFixed;
  Repeat
    Fin := ZBits(1);
    Typ := ZBits(2);
    If ZErr Then Exit;
    Case Typ Of
      0 :
        Begin
          ZBit := 0; ZBitN := 0;
          If ZPos + 4 > ZEnd Then Exit;
          Len := Src^[ZPos] Or (Src^[ZPos + 1] Shl 8);
          NLen := Src^[ZPos + 2] Or (Src^[ZPos + 3] Shl 8);
          ZPos := ZPos + 4;
          If ((Len Xor NLen) And $FFFF) <> $FFFF Then Exit;
          If ZPos + Len > ZEnd Then Exit;
          For I := 0 To Len - 1 Do ZOut(Src^[ZPos + I]);
          ZPos := ZPos + Len;
        End;
      1 : If Not ZCodes(ZFixL, ZFixD) Then Exit;
      2 :
        Begin
          If Not ZDynamic Then Exit;
          If Not ZCodes(ZLitW, ZDst) Then Exit;
        End;
    Else
      Exit;
    End;
  Until Fin = 1;
  Gunzip := Not ZErr;
End;

{ ==================================================================== }
{ Schema TL (ecrit par TOOLS/MKTL.PY) et decodeur generique en arbre    }
{ ==================================================================== }

{ --- Schema TL : debut (bloc ecrit par TOOLS/MKTL.PY, ne pas modifier a la main) --- }
{ couche 237 : 1833 constructeurs, 1988 noms de champs, 34237 octets }
Const
  TlLayer = 237;
  TlNCons = 1833;
  TlNBytes = 34237;
  TlNNames = 1988;
  TlDataN = 185;
  TlNameN = 104;
  TL_resPQ = LongInt($05162463);
  TL_server_DH_params_ok = LongInt($D0E8075C);
  TL_server_DH_params_fail = LongInt($79CB045D);
  TL_server_DH_inner_data = LongInt($B5890DBA);
  TL_dh_gen_ok = LongInt($3BCBF734);
  TL_dh_gen_retry = LongInt($46DC1FB9);
  TL_dh_gen_fail = LongInt($A69DAE02);
  TL_rpc_result = LongInt($F35C6D01);
  TL_rpc_error = LongInt($2144CA19);
  TL_msgs_ack = LongInt($62D6B459);
  TL_bad_server_salt = LongInt($EDAB447B);
  TL_bad_msg_notification = LongInt($A7EFF811);
  TL_new_session_created = LongInt($9EC20908);
  TL_pong = LongInt($347773C5);
  TL_ping = LongInt($7ABE77EC);
  TL_http_wait = LongInt($9299359F);
  TL_msg_detailed_info = LongInt($276D3EC6);
  TL_msg_new_detailed_info = LongInt($809DB6DF);
  TL_future_salts = LongInt($AE500895);
  TL_msgs_state_info = LongInt($04DEB57D);
  TL_msg_resend_req = LongInt($7D861A08);
  TL_msgs_all_info = LongInt($8CC0D131);
  TL_msgs_state_req = LongInt($DA69FB52);
  TL_destroy_session_ok = LongInt($E22045FC);
  TL_destroy_session_none = LongInt($62D350C9);
  TL_req_pq_multi = LongInt($BE7E8EF1);
  TL_req_DH_params = LongInt($D712E4BE);
  TL_set_client_DH_params = LongInt($F5045F1F);
  TL_p_q_inner_data_dc = LongInt($A9F55F95);
  TL_client_DH_inner_data = LongInt($6643B654);
  TL_boolTrue = LongInt($997275B5);
  TL_boolFalse = LongInt($BC799737);
  TL_user = LongInt($B1B8CC83);
  TL_userEmpty = LongInt($D3BC4B7A);
  TL_userStatusOnline = LongInt($EDB93949);
  TL_userStatusOffline = LongInt($008C703F);
  TL_userStatusRecently = LongInt($7B197DC8);
  TL_userStatusLastWeek = LongInt($541A1D1A);
  TL_userStatusLastMonth = LongInt($65899777);
  TL_userStatusEmpty = LongInt($09D05049);
  TL_userProfilePhoto = LongInt($82D1F706);
  TL_chat = LongInt($41CBF256);
  TL_chatForbidden = LongInt($6592A1A7);
  TL_chatEmpty = LongInt($29562865);
  TL_channel = LongInt($7AD15240);
  TL_channelForbidden = LongInt($17D493D5);
  TL_message = LongInt($7600B9D3);
  TL_messageService = LongInt($7A800E0A);
  TL_messageEmpty = LongInt($90A6CA84);
  TL_peerUser = LongInt($59511722);
  TL_peerChat = LongInt($36C6019A);
  TL_peerChannel = LongInt($A2A5371E);
  TL_inputPeerEmpty = LongInt($7F3B18EA);
  TL_inputPeerSelf = LongInt($7DA07EC9);
  TL_inputPeerUser = LongInt($DDE8A54C);
  TL_inputPeerChat = LongInt($35A95CB9);
  TL_inputPeerChannel = LongInt($27BCBBFC);
  TL_inputUser = LongInt($F21158C6);
  TL_inputUserSelf = LongInt($F7C1B13F);
  TL_inputChannel = LongInt($F35AEC28);
  TL_dialog = LongInt($FC89F7F3);
  TL_dialogFolder = LongInt($71BD134C);
  TL_messages_dialogs = LongInt($2DFDD993);
  TL_messages_dialogsSlice = LongInt($D1747044);
  TL_messages_dialogsNotModified = LongInt($F0E3E596);
  TL_messages_messages = LongInt($1D73E7EA);
  TL_messages_messagesSlice = LongInt($5F206716);
  TL_messages_channelMessages = LongInt($C776BA4E);
  TL_messages_messagesNotModified = LongInt($74535F21);
  TL_auth_sentCode = LongInt($5E002502);
  TL_auth_sentCodeSuccess = LongInt($2390FE44);
  TL_auth_authorization = LongInt($2EA2C0D4);
  TL_auth_authorizationSignUpRequired = LongInt($44747E9A);
  TL_auth_sentCodeTypeApp = LongInt($3DBB5986);
  TL_auth_sentCodeTypeSms = LongInt($C000BBA2);
  TL_auth_sentCodeTypeCall = LongInt($5353E5A7);
  TL_auth_sentCodeTypeFlashCall = LongInt($AB03C6D9);
  TL_auth_sentCodeTypeEmailCode = LongInt($F450F59B);
  TL_auth_sentCodeTypeFragmentSms = LongInt($D9565C39);
  TL_auth_sentCodeTypeFirebaseSms = LongInt($009FD736);
  TL_auth_sentCodeTypeSetUpEmailRequired = LongInt($A5491DEA);
  TL_codeSettings = LongInt($AD253D78);
  TL_account_password = LongInt($957B50FB);
  TL_inputCheckPasswordSRP = LongInt($D27FF082);
  TL_inputCheckPasswordEmpty = LongInt($9880F658);
  TL_passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow = LongInt($3A912D4A);
  TL_updates_state = LongInt($A56C2A3E);
  TL_updates_differenceEmpty = LongInt($5D75A138);
  TL_updates_difference = LongInt($B78FCA40);
  TL_updates_differenceSlice = LongInt($07C52F53);
  TL_updates_differenceTooLong = LongInt($4AFE8F6D);
  TL_updateShortMessage = LongInt($313BC7F8);
  TL_updateShortChatMessage = LongInt($4D6DEEA5);
  TL_updateShort = LongInt($78D4DEC1);
  TL_updatesCombined = LongInt($725B04C3);
  TL_updates = LongInt($74AE4240);
  TL_updateShortSentMessage = LongInt($9015E101);
  TL_updatesTooLong = LongInt($E317AF7E);
  TL_updateNewMessage = LongInt($1F2B0AFD);
  TL_updateNewChannelMessage = LongInt($62BA04D9);
  TL_updateMessageID = LongInt($4E90BFD6);
  TL_updateReadHistoryInbox = LongInt($9E84BC99);
  TL_updateReadHistoryOutbox = LongInt($2F2F21BF);
  TL_updateUserStatus = LongInt($E5BDF8DE);
  TL_updateEditMessage = LongInt($E40370A3);
  TL_updateDeleteMessages = LongInt($A20DB0E5);
  TL_updateReadChannelInbox = LongInt($922E6E10);
  TL_updateChannelTooLong = LongInt($0F4E4E5A);
  TL_messageMediaPhoto = LongInt($E216EB63);
  TL_messageMediaDocument = LongInt($52D8CCD9);
  TL_messageMediaEmpty = LongInt($3DED6320);
  TL_messageMediaGeo = LongInt($56E0D474);
  TL_messageMediaContact = LongInt($70322949);
  TL_messageMediaWebPage = LongInt($DDF10C3B);
  TL_messageMediaPoll = LongInt($773F4E66);
  TL_messageMediaVenue = LongInt($2EC0533F);
  TL_messageMediaGeoLive = LongInt($B940C666);
  TL_messageMediaDice = LongInt($08CBEC07);
  TL_messageMediaStory = LongInt($68CB6283);
  TL_photo = LongInt($FB197A65);
  TL_photoEmpty = LongInt($2331B22D);
  TL_photoSize = LongInt($75C78E60);
  TL_photoCachedSize = LongInt($021E1AD6);
  TL_photoStrippedSize = LongInt($E0B0BC2E);
  TL_photoSizeProgressive = LongInt($FA3EFB95);
  TL_photoSizeEmpty = LongInt($0E17E23C);
  TL_document = LongInt($8FD4C4D8);
  TL_documentEmpty = LongInt($36F8C871);
  TL_documentAttributeVideo = LongInt($43C57C48);
  TL_documentAttributeFilename = LongInt($15590068);
  TL_documentAttributeAudio = LongInt($9852F9C6);
  TL_documentAttributeSticker = LongInt($6319D612);
  TL_documentAttributeAnimated = LongInt($11B58939);
  TL_documentAttributeImageSize = LongInt($6C37C15C);
  TL_inputFile = LongInt($F52FF27F);
  TL_inputFileBig = LongInt($FA4F0BB5);
  TL_inputMediaUploadedPhoto = LongInt($7D8375DA);
  TL_inputMediaUploadedDocument = LongInt($037C9330);
  TL_inputPhotoFileLocation = LongInt($40181FFE);
  TL_inputDocumentFileLocation = LongInt($BAD07584);
  TL_upload_file = LongInt($096A18D5);
  TL_upload_fileCdnRedirect = LongInt($F18CDA44);
  TL_auth_exportedAuthorization = LongInt($B434E2B8);
  TL_contacts_contacts = LongInt($EAE87E42);
  TL_contacts_contactsNotModified = LongInt($B74BA9D2);
  TL_contacts_resolvedPeer = LongInt($7F077AD9);
  TL_contact = LongInt($145ADE0B);
  TL_config = LongInt($CC1A241E);
  TL_dcOption = LongInt($18B7A10D);
  TL_nearestDc = LongInt($8E1A1775);
  TL_messageActionChatCreate = LongInt($BD47CBAD);
  TL_messageActionChatAddUser = LongInt($15CEFD00);
  TL_messageActionChatDeleteUser = LongInt($A43F30CC);
  TL_messageActionChatJoinedByLink = LongInt($031224C3);
  TL_messageActionPhoneCall = LongInt($80E11A7F);
  TL_messageActionPinMessage = LongInt($94BD38ED);
  TL_messageActionChatEditTitle = LongInt($B5A1CE5A);
  TL_messageActionChannelCreate = LongInt($95D2AC92);
  TL_messageEntityBold = LongInt($BD610BC9);
  TL_messageReplyHeader = LongInt($DDB5AB75);
  TL_messageFwdHeader = LongInt($4E4DF4BB);
  TL_invokeWithLayer = LongInt($DA9B0D0D);
  TL_initConnection = LongInt($C1CD5EA9);
  TL_help_getConfig = LongInt($C4F9186B);
  TL_help_getNearestDc = LongInt($1FB33026);
  TL_auth_sendCode = LongInt($A677244F);
  TL_auth_signIn = LongInt($8D52A951);
  TL_auth_logOut = LongInt($3E72BA19);
  TL_auth_exportAuthorization = LongInt($E5BFFFCD);
  TL_auth_importAuthorization = LongInt($A57A7DAD);
  TL_account_getPassword = LongInt($548A30F5);
  TL_auth_checkPassword = LongInt($D18B4D16);
  TL_messages_getDialogs = LongInt($A0F4CB4F);
  TL_messages_getHistory = LongInt($4423E6C5);
  TL_messages_sendMessage = LongInt($FEF48F62);
  TL_messages_sendMedia = LongInt($0330E77F);
  TL_messages_readHistory = LongInt($0E306D3A);
  TL_channels_readHistory = LongInt($CC104937);
  TL_updates_getState = LongInt($EDD4882A);
  TL_updates_getDifference = LongInt($19C2F763);
  TL_upload_saveFilePart = LongInt($B304A621);
  TL_upload_saveBigFilePart = LongInt($DE7B673D);
  TL_upload_getFile = LongInt($BE5335BE);
  TL_contacts_getContacts = LongInt($5DD69E12);
  TL_contacts_resolveUsername = LongInt($725AFBBC);
  TL_users_getUsers = LongInt($0D91A548);
  TL_account_updateStatus = LongInt($6628562C);
  TL_messages_setTyping = LongInt($58943EE2);
  TL_sendMessageTypingAction = LongInt($16BF744E);
  TL_help_getCountriesList = LongInt($735787A8);
  TL_help_countriesList = LongInt($87D0759E);
  TL_help_country = LongInt($C3878E23);
  TL_help_countryCode = LongInt($4203C5EF);
  TlData : Array[0..184] Of String[248] = (
    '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',
    'wnXkZAIBAHgCAQCZA8kLYb0CAQB4AgEAmQNgi2+CAgEAeAIBAJkDcQWiKAIBAHgCAQCZA+BLknMDAQB4AgEAmQMEAJoDJ9OmdgMBAHgCAQCZAwQAZABAEXvcAwEAeAIBAJkDAgBAAMlojiADAQB4AgEAmQMJAEAAS+NpmwIBAHgCAQCZAz90TkwCAQB4AgEAmQOLfk6cAgEAeAIBAJkD1JMGvwIBAHgCAQCZA/RqHnYCAQB4AgEAmQMP',
    'lsoyAgEAeAIBAJkD+AXPyAMBAHgCAQCZAwIAmwOsqszxBAAARAAIIJwDAQB4AgEAmQPHx0qQCgAARAAIIJ0DCCGeAwginwMII6ADCCShAwglogMBAHgCAQCZAwEAOgAWcXdxAgEAeAIBAJkDp+XBxgMBAHgCAQCZAwQAowPFwVIGAgEAeAIBAJkDzb+r/QIBAHgCAQCZA4YejO4AKOxa8wICAEIAAgBBAJ1Pk1sDCQBDAAEAIAACAEIA',
    '2XoHfwMJAEMAmgBuApoAiwFTAuMKAgEApAMBAIQC+68RPgQAAEQACCClAwEAIwEBIQ4CgXezFQgAAEQACCClAwEhDgKaIm8CCQCmA5oAcQKaAG4CmgCLAT3hndIJAABEAAggpQMBACMBASEOApoibwKaAN8CmgDhApoAbgKaAIsB5y7UlABX2XfNAwAARAAIIacDmgCoA1ZE1RsFAABEAAIAQAABADoAASDrAAQiMwEaikepBwAARAAI',
    'IKkDAgBAAAIAMgEBADoAASHrAAQiMwHTAeYvBAAARAACAEAACQDVAAQgMwFTu8M0CQAARAAIIKoDCCGZAAIAQAACITIBAgCrAwEAOgAJANUABCIzAZGt8NUHAABEAAggzQAJAEMAAgCsAwEAOgAJAOkABCIzAQbwAxsBCQBDAHk8P94AaYlgtACFSbWjAQQABgBbhtGwAOGlJxQBBAAGAEusVgYBBAAGAI3oarsBBAAGAOtcS+ADAABE',
    'AAQgBgABIRoCr/6wmgQBANMBmgD1AJoAbgKaAIsB6T8X8AAXA7jfAwkArQOaAG4CmgCLARADCngGAABEAAgggQIJAEoABAA+AJoAUAEBIa4DolwC6AANKqCEAgIAewKaAK8DhseAMwUAAEQACCM/AQQATQGaIVABCSJPAYd6zT0GAABEAAggsAMIIz8BBABNAZohUAEJIk8BhZqSlgYAAEQACQBUAAEgbQABIW4AASNvAAkiTwERv3tB',
    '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',
    'A5oAbgKaAIsBBAC+Ag==');
  TlNames : Array[0..103] Of String[248] = (
    'nonce server_nonce pq server_public_key_fingerprints p q new_nonce dc expires_in temp_auth_key_id perm_auth_key_id temp_session_id expires_at new_nonce_hash encrypted_answer g dh_prime g_a server_time retry_id g_b new_nonce_hash1 new_nonce_hash2 ne',
    'w_nonce_hash3 msg_ids bad_msg_id bad_msg_seqno error_code new_server_salt req_msg_id info msg_id answer_msg_id bytes status result error_message seq_no valid_since valid_until salt now salts ping_id session_id first_msg_id unique_id server_salt max',
    '_delay wait_after max_wait ipv4 port secret phone_prefix_rules dc_id ips date expires rules code text chat_id user_id access_hash channel_id peer flags client_id phone first_name last_name note id parts name md5_checksum spoiler live_photo file sti',
    'ckers ttl_seconds video geo_point phone_number vcard nosound_video force_file thumb mime_type attributes video_cover video_timestamp query title address provider venue_id venue_type url description photo invoice payload provider_data start_param ex',
    'tended_media stopped heading period proximity_notification_radius poll correct_answers attached_media solution solution_entities solution_media emoticon force_large_media force_small_media optional stars_amount todo game_hash ton_amount client_seed',
    ' allow_queries shared_widget width height html public_data chat_data widget_id video_start_ts video_emoji_markup lat long accuracy_radius file_reference volume_id local_id thumb_size big photo_id stickerset thumb_version call time_ms scale video_ch',
    'annel video_quality self contact mutual_contact deleted bot bot_chat_history bot_nochats verified restricted min bot_inline_geo support scam apply_min_photo fake bot_attach_menu premium attach_menu_enabled flags2 bot_can_edit close_friend stories_h',
    'idden stories_unavailable contact_require_premium bot_business bot_has_main_app bot_forum_view bot_forum_can_manage_topics bot_can_manage_bots bot_guestchat bot_guard bot_forum_sidebar username bot_info_version restriction_reason bot_inline_placeho',
    'lder lang_code emoji_status usernames stories_max_id color profile_color bot_active_users bot_verification_icon send_paid_messages_stars linked_community_id has_video personal stripped_thumb was_online by_me creator left deactivated call_active cal',
    'l_not_empty noforwards participants_count version migrated_to admin_rights default_banned_rights broadcast megagroup signatures has_link has_geo slowmode_enabled gigagroup join_to_send join_request forum stories_hidden_min signature_profiles autotr',
    'anslation broadcast_messages_allowed monoforum forum_tabs in_news forum_sidebar banned_rights level subscription_until_date linked_monoforum_id pinned_msg_id until_date collapsed_in_dialogs can_set_username has_scheduled translations_disabled has_w',
    'elcome_messages about participants chat_photo notify_settings exported_invite bot_info folder_id ttl_period groupcall_default_join_as theme_emoticon requests_pending recent_requesters available_reactions reactions_limit can_view_participants can_se',
    't_stickers hidden_prehistory can_set_location can_view_stats blocked can_delete_channel antispam participants_hidden stories_pinned_available view_forum_as_messages restricted_sponsored can_view_revenue paid_media_allowed can_view_stars_revenue pai',
    'd_reactions_available stargifts_available paid_messages_available admins_count kicked_count banned_count online_count read_inbox_max_id read_outbox_max_id unread_count migrated_from_chat_id migrated_from_max_id available_min_id linked_chat_id locat',
    'ion slowmode_seconds slowmode_next_send_date stats_dc pts pending_suggestions default_send_as stories wallpaper boosts_applied boosts_unrestrict emojiset bot_verification stargifts_count main_tab guard_bot_id share_theme linked_peers peer_link_requ',
    'ests_pending inviter_id rank self_participant peer_id out mentioned media_unread silent post from_scheduled legacy edit_hide pinned invert_media offline video_processing_pending paid_suggested_post_stars paid_suggested_post_ton from_id from_boosts_',
    'applied from_rank saved_peer_id fwd_from via_bot_id via_business_bot_id guestchat_via_from reply_to message media reply_markup entities views forwards replies edit_date post_author grouped_id reactions quick_reply_shortcut_id effect factcheck repor',
    't_delivery_until_date paid_message_stars suggested_post schedule_repeat_period summary_from_language rich_message reactions_are_possible action geo nopremium round voice document alt_documents manual safe webpage game shipping_address_requested tes',
    't receipt_msg_id currency total_amount results value game_outcome via_mention story only_new_subscribers winners_are_visible channels countries_iso2 prize_description quantity months stars refunded additional_peers_count launch_msg_id winners_count',
    ' unclaimed_count winners completions rtmp_stream is_copy can_query background_query public_data_hash users game_id score recurring_init recurring_used shipping_option_id charge invoice_slug call_id reason duration attach_menu from_request domain ap',
    'p values credentials types to_id distance auto_setting_from schedule_date theme data amount days crypto_currency crypto_amount title_missing icon_color icon_emoji_id closed hidden button_id peers same for_both via_giveaway unclaimed boost_peer slug',
    ' boosts transaction_id giveaway_msg_id name_hidden saved converted upgraded can_upgrade prepaid_upgrade upgrade_separate auction_acquired gift convert_stars upgrade_msg_id upgrade_stars saved_id prepaid_upgrade_hash gift_msg_id gift_num upgrade tra',
    'nsferred assigned from_offer craft can_export_at transfer_stars resale_amount can_transfer_at can_resell_at drop_original_details_stars can_craft_at count missed active other_participants completed incompleted list rejected balance_too_low reject_c',
    'omment price payer_initiated birthday accepted declined expired new_creator_id prev_value new_value answer bot_id community_id comment_encrypted peer_address comment onramp_provider_name topic trace_id dapp_name cancelled settled buyer cancelling o',
    'ffer_id fee_bps offer_address buyer_refund fine unread_mark spam top_message unread_mentions_count unread_reactions_count unread_poll_votes_count draft folder unread_muted_peers_count unread_unmuted_peers_count unread_muted_messages_count unread_un',
    'muted_messages_count has_stickers sizes video_sizes type w h size phone_code_hash next_type timeout authorization store_product support_email_address support_email_subject premium_days setup_password_required otherwise_relogin_days tmp_sessions fut',
    'ure_auth_token user terms_of_service top_msg_id community show_previews mute_until sound stories_muted stories_hide_sender stories_sound ios_sound android_sound other_sound stories_ios_sound stories_android_sound stories_other_sound report_spam add',
    '_contact block_contact share_contact need_contacts_exception report_geo autoarchived invite_members request_chat_broadcast business_bot_paused business_bot_can_reply geo_distance request_chat_title request_chat_date business_bot_id business_bot_man',
    'age_url charge_paid_message_stars registration_month phone_country name_change_date photo_change_date bot_inviter_id bot_owner_id default pattern dark settings phone_calls_available phone_calls_private can_pin_message video_calls_available voice_me',
    'ssages_forbidden blocked_my_stories_from wallpaper_overridden read_dates_private sponsored_enabled bot_can_manage_emoji_status display_gifts_button noforwards_my_enabled noforwards_peer_enabled unofficial_security_risk personal_photo profile_photo ',
    'fallback_photo common_chats_count private_forward_name bot_group_admin_rights bot_broadcast_admin_rights business_work_hours business_location business_greeting_message business_away_message business_intro personal_channel_id personal_channel_messa',
    'ge starref_program disallowed_gifts stars_rating stars_my_pending_rating stars_my_pending_rating_date saved_music bot_manager_id wallet_card bot_profile_widget mutual contacts saved_count imported popular_invites retry_contacts chats topics dialogs',
    ' messages inexact next_rate offset_id_offset search_flood full_chat pts_count offset random_id unconfirmed hash device qts chat max_date dc_options popup inbox_date key max_id still_unread_count last_msg_id last_msg_date is_admin masks emojis order',
    ' query_id peer_type chat_instance game_short_name shipping_address phone_call difference unread poll_id folder_peers sent_messages options positions filter phone_call_id read_max_id broadcast_id broadcast_post live_story actor_id prev_participant n',
    'ew_participant invite via_chatlist presentation params commands button pending transcription_id stealth_mode story_id reaction boost enabled actor old_reactions new_reactions job_id quick_replies quick_reply shortcut_id connection connection_id rep',
    'ly_to_message balance private sent_code sub_chain_id blocks next_offset exception encrypted_message topic_id gift_id state user_state reference_messages confirmed open_external_browser display_close_button delete ids canceled payment_failed restore',
    'd gasless msg_hash transaction available reset_at min_amount relayer_address session session_ids query_type chat_type inline_message_id widget filter_id max_position unread_muted_count seq new_messages new_encrypted_messages other_updates intermedi',
    'ate_state update updates seq_start photos mtime file_token encryption_key encryption_iv file_hashes ipv6 media_only tcpo_only cdn static this_port_only ip_address default_p2p_contacts preload_featured_stickers revoke_pm_inbox blocked_mode force_try',
    '_ipv6 fpnv_allowed test_mode this_dc dc_txt_domain_name chat_size_max megagroup_size_max forwarded_count_max online_update_period_ms offline_blur_timeout_ms offline_idle_timeout_ms online_cloud_timeout_ms notify_cloud_delay_ms notify_default_delay_',
    'ms push_chat_period_ms push_chat_limit edit_time_limit revoke_time_limit revoke_pm_time_limit rating_e_decay stickers_recent_limit channels_read_media_period call_receive_timeout_ms call_ring_timeout_ms call_connect_timeout_ms call_packet_timeout_m',
    's me_url_prefix autoupdate_url_prefix gif_search_username venue_search_username img_search_username static_maps_provider caption_length_max message_length_max webfile_dc_id suggested_lang_code lang_pack_version base_lang_pack_version reactions_defa',
    'ult autologin_token country nearest_dc can_not_skip sticker admin_id participant_id g_a_or_b key_fingerprint history_deleted random thumbs video_thumbs progress interaction can_stop keep_on_stop my_results mask alt mask_coords round_message support',
    's_streaming nosound preload_prefix_size video_codec performer waveform file_name free text_color documents sets has_large_media video_cover_photo display_url site_name embed_url embed_type embed_width embed_height author cached_page cached_page_vie',
    'ws current official_app password_pending encrypted_requests_disabled call_requests_disabled sim_bind_primary device_model platform system_version api_id app_name app_version date_created date_active ip region authorization_ttl_days authorizations h',
    'as_recovery has_secure_values has_password current_algo srp_B srp_id hint email_unconfirmed_pattern new_algo new_secure_algo secure_random pending_reset_date login_email_pattern email secure_settings new_password_hash new_secure_settings email_patt',
    'ern revoked permanent request_needed link start_date expire_date usage_limit usage requested subscription_expired subscription_pricing channel public can_refulfill_subscription subscription_form_id short_name archived official channel_emoji_status ',
    'installed_date thumb_dc_id thumb_document_id set packs keywords ephemeral command has_preview_medias description_photo description_document menu_button privacy_policy_url app_settings verifier_settings style buttons selective single_use placeholder',
    ' resize persistent force_reply rows length language document_id collapsed relative short_time long_time short_date long_date day_of_week old_text min_id final dialog exclude_new_messages ranges via_request can_edit promoted_by kicked_by participant',
    ' min_age_confirm gifs no_webpage content send_message gallery switch_pm switch_webview cache_time saved_out from_name channel_post saved_from_peer saved_from_msg_id saved_from_id saved_from_name saved_date psa_type prefix apple_signin_allowed googl',
    'e_signin_allowed reset_available_period reset_pending_date play_integrity_project_id play_integrity_nonce receipt push_timeout beginning alert has_url native_ui caption owner_id rating category categories ai_style dates cover covers n x y zoom pos ',
    'scores webpage_id texts source published_date items autoplay loop video_id full_width allow_scrolling poster_photo_id author_photo_id audio_id bordered striped compact reversed start open articles align_left align_center align_right label name_requ',
    'ested phone_requested email_requested flexible phone_to_provider email_to_provider recurring prices max_tip_amount suggested_tip_amounts terms_url subscription_period provider_charge_id street_line1 street_line2 city country_iso2 post_code small fi',
    'le_type can_save_credentials password_missing form_id provider_id native_provider native_params additional_methods saved_info saved_credentials shipping_options shipping tip_amount credentials_title has_saved_credentials tmp_password save payment_d',
    'ata payment_token emoji protocol receive_date g_a_hash p2p_allowed conference_supported connections custom_parameters need_rating need_debug tcp peer_tag turn stun password udp_p2p udp_reflector min_layer max_layer library_versions request_token pu',
    'blic_key public_keys zero_value one_value two_value few_value many_value other_value from_version strings rtl beta native_name base_lang_code plural_code strings_count translated_count translations_url prev_photo new_photo prev_message new_message ',
    'prev_stickerset new_stickerset prev_banned_rights new_banned_rights join_muted prev_invite new_invite approved_by prev_topic new_topic prev_rank new_rank events join leave ban unban kick unkick promote demote edit group_call invites send forums sub',
    '_extend edit_rank importers chat_invite urls browser limit file_hash data_hash front_side reverse_side selfie translation files plain_data field required_types errors update_app salt1 salt2 secure_algo secure_secret secure_secret_id A M1 native_nam',
    'es selfie_required translation_required countries_langs time header valign_middle valign_bottom colspan rowspan cells credit checkbox checked num part v2 option added_by public_voters multiple_choice quiz open_answers revoting_disabled shuffle_answ',
    'ers hide_results_until_close subscribers_only question answers close_period close_date chosen correct voters recent_voters has_unread_votes total_voters onlines change_info post_messages edit_messages delete_messages ban_users invite_users pin_mess',
    'ages add_admins anonymous manage_call other manage_topics post_stories edit_stories delete_stories manage_direct_messages manage_ranks manage_linked_peers manage_welcome_messages view_messages send_messages send_media send_stickers send_gifs send_g',
    'ames send_inline embed_links send_polls send_photos send_videos send_roundvideos send_audios send_voices send_docs send_plain send_reactions wallpapers allow_flashcall current_number allow_app_hash allow_missed_call allow_firebase unknown_number lo',
    'gout_tokens token app_sandbox blur motion background_color second_background_color third_background_color fourth_background_color intensity rotation disabled video_preload_large audio_preload_next phonecalls_less_data stories_preload photo_size_max',
    ' video_size_max file_size_max video_upload_maxbitrate small_queue_active_operations_max large_queue_active_operations_max low medium high keyword emoticons autofill_new_broadcasts autofill_public_groups autofill_new_correspondents request_write_acc',
    'ess request_phone_number match_codes_first is_app request_wallet match_codes user_id_hint verified_app_name tc_session_id tc_client_id for_chat installs_count themes sensitive_enabled sensitive_can_change message_colors_animated base_theme accent_c',
    'olor outbox_accent_color message_colors wallpaper_settings icons end_date emoji_id votes open_urls non_contacts groups broadcasts bots exclude_muted exclude_read exclude_archived title_noanimate pinned_peers include_peers exclude_peers has_my_invit',
    'es min_date previous total error json zoom_token followers views_per_post shares_per_post reactions_per_post views_per_story shares_per_story reactions_per_story enabled_notifications growth_graph followers_graph mute_graph top_hours_graph interact',
    'ions_graph iv_interactions_graph views_by_source_graph new_followers_by_source_graph languages_graph reactions_by_emotion_graph story_interactions_graph story_reactions_by_emotion_graph recent_posts_interactions proxy psa_message dismissed_suggesti',
    'ons custom_pending_suggestion background_colors sticker_id avg_chars kicked banned invitations members viewers posters members_graph new_members_by_source_graph messages_graph actions_graph weekdays_graph top_posters top_admins top_inviters archive',
    '_and_mute_new_noncontact_peers keep_archived_unmuted keep_archived_folders hide_read_marks new_noncontact_peers_require_premium noncontact_peers_paid_stars country_code prefixes patterns iso2 default_name country_codes countries reply_to_scheduled ',
    'forum_topic quote reply_to_ephemeral reply_to_msg_id reply_to_peer_id reply_from reply_media reply_to_top_id quote_text quote_entities quote_offset todo_item_id poll_option quote_rich comments replies_pts recent_repliers views_graph can_change_join',
    '_muted join_date_asc schedule_start_subscribed can_start_video record_video_active listeners_hidden conference messages_enabled can_change_messages_enabled stream_dc_id record_start_date unmuted_video_count unmuted_video_limit invite_link muted can',
    '_self_unmute just_joined versioned muted_by_you volume_by_admin video_joined active_date volume raise_hand_rating paid_stars_total participants_next_offset pm group invites_count revoked_invites_count admins confirm_text semantics sources paused en',
    'dpoint source_groups audio_source retry_date theme_settings recommended can_report button_text sponsor_info additional_info min_display_duration max_display_duration posts_between start_delay between_delay first_after_posts min_msg_id max_msg_id pe',
    'riods full_user chosen_order can_see_list reactions_as_tags recent_reactions top_reactors inactive static_icon appear_animation select_animation activate_animation effect_animation around_animation center_icon my last_timestamp_ms icon colors has_s',
    'ettings show_in_attach_menu show_in_side_menu side_menu_disclaimer_needed peer_types fullsize fullscreen same_origin ringtones purpose hide_name include_upgrade keep_original_details stargift ton show_name update_bid bid_amount trial_remains_num tr',
    'ial_remains_until_date status_text status_entities video_sections videos period_options restore additional_peers spend_purpose_peer until collectible_id pattern_document_id center_color edge_color pattern_color statuses allow_custom can_purchase_up',
    'grade bot_url premium_required video_duration editable deletable short order_by_create_date top_icons bot_participant has_username user_admin_rights bot_admin_rights bot_managed suggested_name suggested_username video_max_size users_settings chats_',
    'settings broadcasts_settings exceptions config missing_peers already_peers has_viewers views_count forwards_count reactions_count recent_viewers close_friends live edited selected_contacts media_areas privacy sent_reaction albums music has_more pee',
    'r_stories pinned_to_top monoforum_peer_id active_until_date cooldown_until_date radius coordinates result_id flipped temperature_c max_read_id store_quantity used_date participating preparing_results joined_too_early_date admin_disallowed_chat_id d',
    'isallowed_country winner gift_code_slug stars_prize finish_date activated_count giveaway used_gift_slug multiplier slot my_boosts my_boost current_level_boosts gift_boosts next_level_boosts premium_audience boost_url prepaid_giveaways my_boost_slot',
    's modified from background_emoji_id gift_emoji_id dark_accent_color dark_colors palette_colors bg_colors story_colors color_id channel_min_level group_min_level nopaid_messages_exception tags monthly_sent_sms allow_international recent_sent recent_',
    'since recent_remains total_sent total_since last_gift_slug start_minute end_minute open_now timezone_id weekly_open existing_chats new_chats exclude_selected recipients no_activity_days offline_only schedule utc_offset timezones shortcut rights con',
    'nected_bots tags_enabled filters day month year purchase_date exclude_users contact_id premium_would_allow_invite premium_required_for_pm missing_invitees links messages_notify_from stories_notify_from poll_votes_notify_from static_icon_id effect_s',
    'ticker_id effect_animation_id effects need_check extended refund failed stargift_upgrade business_transfer stargift_resale posts_search stargift_prepaid_upgrade stargift_drop_original_details phonegroup_message stargift_auction_bid offer transactio',
    'n_date transaction_url bot_payload giveaway_post_id floodskip_number starref_commission_permille starref_peer starref_amount paid_messages premium_gift_months ads_proceeds_from_date ads_proceeds_to_date subscriptions subscriptions_next_offset subsc',
    'riptions_missing_balance history street withdrawal_enabled current_balance available_balance overall_revenue next_withdrawal_at revenue_graph usd_rate lang_codes can_refulfill missing_balance bot_canceled pricing chat_invite_hash top yearly_boosts ',
    'per_user_stars limited sold_out require_premium limited_per_user peer_color_available auction new availability_remains availability_total availability_resale first_sale_date last_sale_date resell_min_stars released_by per_user_total per_user_remain',
    's locked_until_date auction_slug gifts_per_round auction_start_date upgrade_variants background resale_ton_only theme_available burned crafted onchain_sale fixed_sale my_sale offer_min_amount owner_name owner_address availability_issued gift_addres',
    's resell_amount value_amount value_currency value_usd_amount theme_peer peer_color host_id offer_min_stars craft_chance_permille gifts placeholder_path background_dark_color header_color header_dark_color commission_permille duration_months daily_r',
    'evenue_per_user revenue suggested_bots nanos can_modify_custom_description company custom_description rarity backdrop_id sender_id recipient_id sample_attributes next_prices unsaved collection_id chat_notifications_enabled reply read_messages delet',
    'e_sent_messages delete_received_messages edit_name edit_bio edit_profile_photo edit_username view_gifts sell_gifts change_gift_settings transfer_and_upgrade_gifts manage_stories disallow_unlimited_stargifts disallow_limited_stargifts disallow_uniqu',
    'e_stargifts disallow_premium_gifts disallow_stargifts_from_channels attribute attributes_hash counters count_remains suggestion others_can_append others_can_complete completed_by current_level_stars next_level_stars gifts_count collections album_id',
    ' icon_photo icon_video query_is_free total_daily remains wait_till last_sale_on_fragment value_is_average initial_sale_date initial_sale_stars initial_sale_price last_sale_price floor_price average_price listed_count fragment_listed_count fragment_',
    'listed_url from_admin total_stars top_donors min_bid_amount bid_levels top_bidders next_round_at last_gift_num gifts_left current_round total_rounds rounds returned bid_date bid_peer acquired_count auctions software_emoji_id last_usage_date passkey',
    's client_data attestation_data authenticator_data signature user_handle raw_id response extend_top extend_window seed stake_ton_amount prev_stake current_streak plays_left permille bg_primary bg_danger bg_success view_id time_in_view_ms active_time',
    '_in_view_ms height_to_viewport_ratio_permille seen_range_ratio_permille recommendation_id recommendation_rank recommendation_role surface event_time webapp_req_id result_text diff_text votes_graph tone custom_prompt prompt author_id example_english',
    ' tones to add_users favicon external_exceptions inapp_exceptions noautolink markdown can_view_history visible requested_by total_count requests welcome_template receiver_id anchor_msg_id creator_chat_ids joined_chat_ids max_quantity username_reques',
    'ted photo_requested fwd_text requires_password same_peer copy_text rate rates payment_method supports_base_currencies supports_limits supports_quote crypto_currencies allowed buy_allowed methods base_currency base_min_amount base_max_amount crypto_',
    'min_amount crypto_max_amount base_amount crypto_price fee_amount extra_fee_amount network_fee_amount expires_date creating backup_enabled can_export_phrase can_enable_backup addresses provider_name own_profile incoming key_change suspected_spam fee',
    ' tx_hash nft transactions dcs timestamp anchor_public_key proof closing dapp_client_id manifest manifest_error challenge event_id body sessions has_balance trait_type collection_address index image image_small content_url lottie extra digital_crede',
    'ntial_payload challenge_answer backdrops nft_address bg_nft_item state_init with_wallet wallet sign_data old_price new_price counterparty_address service_fee refund_amount gasless_available sale_address gasless_messages destination mode init_state ',
    'gasless_message rent_budget execution_allowance forward_amount emojify proofread to_lang languages min_position read_max_position emoji_document_id selected kind duration_ms halted deposits_closed apr staked pending_ton round_closes_at ambiguous su',
    'bscription_id carrier ios_token slot_index sim_state home_mcc_mnc sim_present sim_changed correlation_id trigger network client_date active_subscription_count background_seconds check_duration_ms ui_event local_bound_subscription_id code_entry retr',
    'iever_result retriever_error cached_state_age_seconds last_server_outcome sim bound primary weak required numbers exclude_archive filter_ids open_added expanded_view for_you_translate_to_lang for_you_do_not_translate_langs hidden_at');
{ --- Schema TL : fin --- }

Const
  { genres des champs du schema }
  TK_FLAGS = 0; TK_INT = 1; TK_LONG = 2; TK_DOUBLE = 3; TK_STRING = 4;
  TK_BYTES = 5; TK_I128 = 6; TK_I256 = 7; TK_TRUE = 8; TK_OBJ = 9;
  TK_VEC = 10; TK_BVEC = 11; TK_BARE = 12;
  { genres des noeuds de l'arbre (memes valeurs) + NK_MSG }
  NK_MSG = 13;
  TL_VECTOR = $1CB5C415;
  TL_GZIP = $3072CFA1;
  TL_CONTAINER = $73F1F8DC;
  NodeMax = 60000;
  ConsHash = 8192;
  ArenaMax = 64;

Type
  TNode = Record
    Nm, Kd, Cn : LongInt;              { nom du champ, genre, constructeur }
    V, V2 : LongInt;                   { valeur (int, long, adresse + longueur) }
    Ch, Nx : LongInt;                  { premier enfant, frere suivant }
  End;
  TNodes = Array[0..NodeMax - 1] Of TNode;
  PNodes = ^TNodes;

Var
  SchemaB : PBytes;
  ConsTab : Array[0..ConsHash - 1] Of LongInt;   { decalage dans SchemaB + 1 }
  NameBuf : PBytes;
  NameOff : PLongs;
  NameLen : PLongs;
  Nd : PNodes;
  NdN : LongInt;
  DP : PBytes;                         { donnees decodees }
  DLen : LongInt;
  DErr : Boolean;
  DErrTxt : String[80];
  Arena : Array[0..ArenaMax - 1] Of TBuf;
  ArenaN : LongInt;

Function ConsSlot(Id : LongInt) : LongInt;
Begin
  ConsSlot := ((Id Xor Sr(Id, 13)) And (ConsHash - 1));
End;

Procedure TlInit;
Var I, J, K, V, Bits, Acc, Pos : LongInt; S : String[248]; C : LongInt;
Begin
  GetMem(SchemaB, TlNBytes + 8);
  Pos := 0; Acc := 0; Bits := 0;
  For I := 0 To TlDataN - 1 Do
  Begin
    S := TlData[I];
    For J := 1 To Length(S) Do
    Begin
      V := B64Val(Ord(S[J]));
      If V >= 0 Then
      Begin
        Acc := (Acc Shl 6) Or V; Bits := Bits + 6;
        If Bits >= 8 Then
        Begin
          Bits := Bits - 8;
          If Pos < TlNBytes Then SchemaB^[Pos] := (Acc Shr Bits) And 255;
          Inc(Pos);
        End;
      End;
    End;
  End;
  For I := 0 To ConsHash - 1 Do ConsTab[I] := 0;
  Pos := 0;
  While Pos + 5 <= TlNBytes Do
  Begin
    V := G32L(SchemaB, Pos);
    K := ConsSlot(V);
    While ConsTab[K] <> 0 Do K := (K + 1) And (ConsHash - 1);
    ConsTab[K] := Pos + 1;
    Pos := Pos + 5 + SchemaB^[Pos + 4] * 4;
  End;
  { noms des champs }
  K := 0;
  For I := 0 To TlNameN - 1 Do K := K + Length(TlNames[I]);
  GetMem(NameBuf, K + 8);
  GetMem(NameOff, (TlNNames + 2) * 4);
  GetMem(NameLen, (TlNNames + 2) * 4);
  K := 0;
  For I := 0 To TlNameN - 1 Do
  Begin
    S := TlNames[I];
    For J := 1 To Length(S) Do Begin NameBuf^[K] := Ord(S[J]); Inc(K); End;
  End;
  NameBuf^[K] := 32;
  J := 1; C := 0;
  NameOff^[1] := 0;
  For I := 0 To K Do
    If NameBuf^[I] = 32 Then
    Begin
      If J <= TlNNames Then NameLen^[J] := I - NameOff^[J];
      Inc(J);
      If J <= TlNNames Then NameOff^[J] := I + 1;
    End;
  GetMem(Nd, SizeOf(TNodes));
  NdN := 1;
  ArenaN := 0;
End;

{ numero d'un nom de champ (0 s'il est inconnu) }
Function NameIx(Const S : String) : LongInt;
Var I, J : LongInt; Ok : Boolean;
Begin
  NameIx := 0;
  For I := 1 To TlNNames Do
    If NameLen^[I] = Length(S) Then
    Begin
      Ok := True;
      For J := 1 To Length(S) Do
        If NameBuf^[NameOff^[I] + J - 1] <> Ord(S[J]) Then Ok := False;
      If Ok Then Begin NameIx := I; Exit; End;
    End;
End;

Function ConsFind(Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  ConsFind := -1;
  K := ConsSlot(Id);
  While ConsTab[K] <> 0 Do
  Begin
    If G32L(SchemaB, ConsTab[K] - 1) = Id Then Begin ConsFind := ConsTab[K] - 1; Exit; End;
    K := (K + 1) And (ConsHash - 1);
  End;
End;

Procedure DomReset;
Var I : LongInt;
Begin
  NdN := 1;
  For I := 0 To ArenaN - 1 Do BufFree(Arena[I]);
  ArenaN := 0;
End;

Function DNew(Nm, Kd : LongInt) : LongInt;
Begin
  If NdN >= NodeMax Then
  Begin
    DErr := True; DErrTxt := 'arbre plein'; DNew := 0; Exit;
  End;
  Nd^[NdN].Nm := Nm; Nd^[NdN].Kd := Kd; Nd^[NdN].Cn := 0;
  Nd^[NdN].V := 0; Nd^[NdN].V2 := 0; Nd^[NdN].Ch := 0; Nd^[NdN].Nx := 0;
  DNew := NdN;
  Inc(NdN);
End;

Function RdI(Var Pos : LongInt) : LongInt;
Begin
  If Pos + 4 > DLen Then Begin DErr := True; RdI := 0; Exit; End;
  RdI := G32L(DP, Pos);
  Pos := Pos + 4;
End;

{ chaine TL : rend l'adresse, Len la longueur }
Function RdStr(Var Pos : LongInt; Var Len : LongInt) : LongInt;
Var L, H : LongInt;
Begin
  RdStr := 0; Len := 0;
  If Pos >= DLen Then Begin DErr := True; Exit; End;
  L := DP^[Pos];
  If L < 254 Then H := 1
  Else
  Begin
    If Pos + 4 > DLen Then Begin DErr := True; Exit; End;
    L := DP^[Pos + 1] Or (DP^[Pos + 2] Shl 8) Or (DP^[Pos + 3] Shl 16);
    H := 4;
  End;
  If Pos + H + L > DLen Then Begin DErr := True; Exit; End;
  RdStr := LongInt(@DP^[Pos + H]);
  Len := L;
  Pos := Pos + ((H + L + 3) Div 4) * 4;
End;

Function DecObj(Var Pos : LongInt; Nm : LongInt) : LongInt; Forward;

Procedure AddChild(Par : LongInt; Var Last : LongInt; C : LongInt);
Begin
  If C = 0 Then Exit;
  If Last = 0 Then Nd^[Par].Ch := C Else Nd^[Last].Nx := C;
  Last := C;
End;

{ une valeur d'un genre donne (champs et elements des vecteurs) }
Function DecVal(K, E : LongInt; Var Pos : LongInt; Nm : LongInt) : LongInt;
Var N, I, Cnt, Last, C, L, A : LongInt;
Begin
  DecVal := 0;
  If DErr Then Exit;
  Case K Of
    TK_INT, TK_FLAGS :
      Begin
        N := DNew(Nm, TK_INT); If N = 0 Then Exit;
        Nd^[N].V := RdI(Pos);
      End;
    TK_LONG, TK_DOUBLE :
      Begin
        N := DNew(Nm, K); If N = 0 Then Exit;
        Nd^[N].V := RdI(Pos); Nd^[N].V2 := RdI(Pos);
      End;
    TK_STRING, TK_BYTES :
      Begin
        N := DNew(Nm, K); If N = 0 Then Exit;
        A := RdStr(Pos, L);
        Nd^[N].V := A; Nd^[N].V2 := L;
      End;
    TK_I128, TK_I256 :
      Begin
        N := DNew(Nm, K); If N = 0 Then Exit;
        If K = TK_I128 Then L := 16 Else L := 32;
        If Pos + L > DLen Then Begin DErr := True; Exit; End;
        Nd^[N].V := LongInt(@DP^[Pos]); Nd^[N].V2 := L;
        Pos := Pos + L;
      End;
    TK_OBJ :
      N := DecObj(Pos, Nm);
    TK_VEC, TK_BVEC :
      Begin
        If K = TK_VEC Then
        Begin
          C := RdI(Pos);
          If C <> TL_VECTOR Then
          Begin
            DErr := True; DErrTxt := 'vecteur attendu'; Exit;
          End;
        End;
        Cnt := RdI(Pos);
        If (Cnt < 0) Or (Cnt > 1000000) Then Begin DErr := True; Exit; End;
        N := DNew(Nm, TK_VEC); If N = 0 Then Exit;
        Nd^[N].V := Cnt;
        Last := 0;
        For I := 1 To Cnt Do
        Begin
          C := DecVal(E, 0, Pos, 0);
          If DErr Then Break;
          AddChild(N, Last, C);
        End;
      End;
    TK_TRUE :
      Begin
        N := DNew(Nm, TK_TRUE); If N = 0 Then Exit;
        Nd^[N].V := 1;
      End;
  Else
    Begin
      DErr := True; DErrTxt := 'objet nu non pris en charge'; Exit;
    End;
  End;
  DecVal := N;
End;

{ vecteur dont le type des elements est inconnu (resultat Object) }
Function DecAnyVec(Var Pos : LongInt; Nm : LongInt) : LongInt;
Var N, Cnt, I, Last, C, P0 : LongInt; Objs : Boolean;
Begin
  DecAnyVec := 0;
  Cnt := RdI(Pos);
  If DErr Or (Cnt < 0) Or (Cnt > 1000000) Then Begin DErr := True; Exit; End;
  N := DNew(Nm, TK_VEC); If N = 0 Then Exit;
  Nd^[N].V := Cnt;
  Objs := False;
  If (Cnt > 0) And (Pos + 4 <= DLen) Then Objs := ConsFind(G32L(DP, Pos)) >= 0;
  If (Cnt > 0) And Not Objs Then
    { entiers de 32 ou de 64 bits : 8 octets par element s'ils remplissent
      exactement le reste }
    If DLen - Pos = Cnt * 8 Then Objs := False;
  Last := 0;
  For I := 1 To Cnt Do
  Begin
    If Objs Then C := DecObj(Pos, 0)
    Else If DLen - Pos >= Cnt * 8 Then C := DecVal(TK_LONG, 0, Pos, 0)
    Else C := DecVal(TK_INT, 0, Pos, 0);
    If DErr Then Break;
    AddChild(N, Last, C);
  End;
  P0 := Pos;
  DecAnyVec := N;
End;

Function DecObj(Var Pos : LongInt; Nm : LongInt) : LongInt;
Var Id, So, Nf, I, K, E, Cond, FNm, N, Last, C, Fv, L, A : LongInt;
    Flags : Array[1..3] Of LongInt; Fi : LongInt;
    SDP : PBytes; SLen, SPos : LongInt;
Begin
  DecObj := 0;
  If DErr Then Exit;
  Id := RdI(Pos);
  If DErr Then Exit;
  If Id = TL_VECTOR Then
  Begin
    DecObj := DecAnyVec(Pos, Nm); Exit;
  End;
  If Id = TL_GZIP Then
  Begin
    A := RdStr(Pos, L);
    If DErr Then Exit;
    If ArenaN >= ArenaMax Then Begin DErr := True; DErrTxt := 'trop de blocs gzip'; Exit; End;
    BufInit(Arena[ArenaN]);
    BufNeed(Arena[ArenaN], L * 4 + 1024);
    If Not Gunzip(PBytes(A), L, Arena[ArenaN]) Then
    Begin
      DErr := True; DErrTxt := 'gzip invalide'; Exit;
    End;
    SDP := DP; SLen := DLen;
    DP := Arena[ArenaN].P; DLen := Arena[ArenaN].N;
    Inc(ArenaN);
    SPos := 0;
    DecObj := DecObj(SPos, Nm);
    DP := SDP; DLen := SLen;
    Exit;
  End;
  If Id = TL_CONTAINER Then
  Begin
    K := RdI(Pos);
    N := DNew(Nm, TK_OBJ); If N = 0 Then Exit;
    Nd^[N].Cn := Id;
    Last := 0;
    For I := 1 To K Do
    Begin
      C := DNew(0, NK_MSG); If C = 0 Then Exit;
      Nd^[C].V := RdI(Pos); Nd^[C].V2 := RdI(Pos);
      Nd^[C].Cn := RdI(Pos);           { seqno }
      L := RdI(Pos);                   { longueur }
      If DErr Then Exit;
      E := Pos + L;
      Nd^[C].Ch := DecObj(Pos, 0);
      Pos := E;
      AddChild(N, Last, C);
      If DErr Then Exit;
    End;
    DecObj := N;
    Exit;
  End;
  So := ConsFind(Id);
  If So < 0 Then
  Begin
    DErr := True;
    Str(Id, DErrTxt);
    DErrTxt := 'constructeur inconnu ' + DErrTxt;
    Exit;
  End;
  N := DNew(Nm, TK_OBJ); If N = 0 Then Exit;
  Nd^[N].Cn := Id;
  Nf := SchemaB^[So + 4];
  Flags[1] := 0; Flags[2] := 0; Flags[3] := 0; Fi := 0;
  Last := 0;
  For I := 0 To Nf - 1 Do
  Begin
    K := SchemaB^[So + 5 + I * 4];
    E := K Shr 4; K := K And 15;
    Cond := SchemaB^[So + 6 + I * 4];
    FNm := SchemaB^[So + 7 + I * 4] Or (SchemaB^[So + 8 + I * 4] Shl 8);
    If Cond <> 0 Then
    Begin
      Fv := Flags[(Cond Shr 5) And 3];
      If ((Fv Shr (Cond And 31)) And 1) = 0 Then Continue;
    End;
    If K = TK_FLAGS Then
    Begin
      Inc(Fi);
      C := DecVal(TK_INT, 0, Pos, FNm);
      If (C <> 0) And (Fi <= 3) Then Flags[Fi] := Nd^[C].V;
    End
    Else C := DecVal(K, E, Pos, FNm);
    If DErr Then Exit;
    AddChild(N, Last, C);
  End;
  DecObj := N;
End;

{ decode un objet en boite (P, Len) ; rend la racine (0 si erreur) }
Function DomDecode(P : PBytes; Len : LongInt) : LongInt;
Var Pos : LongInt;
Begin
  DP := P; DLen := Len; DErr := False; DErrTxt := '';
  Pos := 0;
  DomDecode := DecObj(Pos, 0);
  If DErr Then DomDecode := 0;
End;

{ --- acces aux noeuds --- }

Function DF(N, Nm : LongInt) : LongInt;
Var C : LongInt;
Begin
  DF := 0;
  If N <= 0 Then Exit;
  C := Nd^[N].Ch;
  While C <> 0 Do
  Begin
    If Nd^[C].Nm = Nm Then Begin DF := C; Exit; End;
    C := Nd^[C].Nx;
  End;
End;

Function DCons(N : LongInt) : LongInt;
Begin
  If N <= 0 Then DCons := 0 Else DCons := Nd^[N].Cn;
End;

Function DI(N, Nm : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := DF(N, Nm);
  If C = 0 Then DI := 0 Else DI := Nd^[C].V;
End;

Function DHas(N, Nm : LongInt) : Boolean;
Begin
  DHas := DF(N, Nm) <> 0;
End;

Procedure DL(N, Nm : LongInt; Var R : TId);
Var C : LongInt;
Begin
  C := DF(N, Nm);
  If C = 0 Then Begin R.Lo := 0; R.Hi := 0; End
  Else Begin R.Lo := Nd^[C].V; R.Hi := Nd^[C].V2; End;
End;

{ chaine (UTF-8 -> page 850), 255 caracteres au plus }
Function DS(N, Nm : LongInt) : String;
Var C, L : LongInt; S : String;
Begin
  S := '';
  C := DF(N, Nm);
  If (C <> 0) And (Nd^[C].V2 > 0) Then
  Begin
    L := Utf8To850(PBytes(Nd^[C].V), Nd^[C].V2, @S[1], 255);
    S[0] := Chr(L);
  End;
  DS := S;
End;

Function DFirst(N : LongInt) : LongInt;
Begin
  If N <= 0 Then DFirst := 0 Else DFirst := Nd^[N].Ch;
End;

Function DNext(N : LongInt) : LongInt;
Begin
  If N <= 0 Then DNext := 0 Else DNext := Nd^[N].Nx;
End;

Function IdEq(Var A, B : TId) : Boolean;
Begin
  IdEq := (A.Lo = B.Lo) And (A.Hi = B.Hi);
End;

Function IdZero(Var A : TId) : Boolean;
Begin
  IdZero := (A.Lo = 0) And (A.Hi = 0);
End;

{ entier de 64 bits en decimal (identifiants des utilisateurs) }
Function IdStr(Var A : TId) : String;
Var Hi, Lo, R, I, Q : LongInt; S : String; Neg : Boolean; W : Array[0..3] Of LongInt;
Begin
  Hi := A.Hi; Lo := A.Lo; Neg := False;
  If Hi < 0 Then
  Begin
    Neg := True;
    Hi := Not Hi; Lo := Not Lo;
    Lo := Lo + 1;
    If Lo = 0 Then Hi := Hi + 1;
  End;
  { quatre chiffres de 16 bits, divisions par 10 }
  W[0] := Sr(Hi, 16); W[1] := Hi And $FFFF; W[2] := Sr(Lo, 16); W[3] := Lo And $FFFF;
  S := '';
  Repeat
    R := 0;
    For I := 0 To 3 Do
    Begin
      Q := R * 65536 + W[I];
      W[I] := Q Div 10;
      R := Q Mod 10;
    End;
    S := Chr(48 + R) + S;
  Until (W[0] Or W[1] Or W[2] Or W[3]) = 0;
  If Neg Then S := '-' + S;
  IdStr := S;
End;

{ ==================================================================== }
{ Transport : TCP (format intermediaire) ou HTTPS (POST /apiw1)          }
{ ==================================================================== }

Const
  TR_AUTO = 0; TR_TCP = 1; TR_HTTPS = 2;
  DcIpP : Array[1..5] Of String[15] = ('149.154.175.53', '149.154.167.51',
    '149.154.175.100', '149.154.167.91', '91.108.56.130');
  DcIpT : Array[1..5] Of String[15] = ('149.154.175.10', '149.154.167.40',
    '149.154.175.117', '149.154.175.10', '149.154.167.40');
  DcWeb : Array[1..5] Of String[7] = ('pluto', 'venus', 'aurora', 'vesta', 'flora');
  RsaP : Array[0..3] Of String[128] = (
    'e8bb3305c0b52c6cf2afdf7637313489e63e05268e5badb601af417786472e5f93b85438968e20e6729a301c0afc121bf7151f834436f7fda680847a66bf64ac',
    'cec78ee21c0b316f0edafe2f41908da7bd1f4a5107638eeb67040ace472a14f90d9f7c2b7def99688ba3073adb5750bb02964902a359fe745d8170e36876d4fd',
    '8a5d41b2a76cbff9a13267eb9580b2d06d10357448d20d9da2191cb5d8c93982961cdfdeda629e37f1fb09a0722027696032fe61ed663db7a37f6f263d370f69',
    'db53a0dc0a1748bdaaff6209d5645485e6e001d1953255757e4b8e42813347b11da6ab500fd0ace7e6dfa3736199ccaf9397ed0745a427dcfa6cd67bcb1acff3');
  RsaT : Array[0..3] Of String[128] = (
    'c8c11d635691fac091dd9489aedced2932aa8a0bcefef05fa800892d9b52ed03200865c9e97211cb2ee6c7ae96d3fb0e15aeffd66019b44a08a240cfdd2868a8',
    '5e1f54d6fa5deaa041f6941ddf302690d61dc476385c2fa655142353cb4e4b59f6e5b6584db76fe8b1370263246c010c93d011014113ebdf987d093f9d37c2be',
    '48352d69a1683f8f6e6c2167983c761e3ab169fde5daaa12123fa1beab621e4da5935e9c198f82f35eae583a99386d8110ea6bd1abb0f568759f62694419ea5f',
    '69847c43462abef858b4cb5edc84e7b9226cd7bd7e183aa974a712c079dde85b9dc063b8a5c08e8f859c0ee5dcd824c7807f20153361a7f63cfd2a433a1be7f5');

Var
  { reglages }
  OptTest : Boolean;                   { serveurs d'essai de Telegram }
  OptTrans : LongInt;                  { TR_AUTO, TR_TCP, TR_HTTPS }
  OptProxy : String[80];               { mandataire HTTP (CONNECT) }
  ApiId : LongInt;
  ApiHash : String[40];
  { connexion courante }
  CnSock : LongInt;                    { -1 : fermee }
  CnTls : Boolean;
  CnMode : LongInt;                    { TR_TCP ou TR_HTTPS }
  CnDc : LongInt;
  TrMode : LongInt;                    { mode retenu (Auto -> TCP ou HTTPS) }
  NetErr : String;
  NetReady : Boolean;
  NetAbort : Boolean;
  NetZ : Array[0..299] Of Byte;
  HRaw : Array[0..16383] Of Byte;      { lecture brute }
  HRawN, HRawP : LongInt;

Procedure PutZA(A : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PBytes(A)^[K - 1] := Ord(S[K]);
  PBytes(A)^[Length(S)] := 0;
End;

Function MemL4(A : LongInt) : LongInt;
Begin
  MemL4 := PLongs(A)^[0];
End;

Procedure NetLog(Const S : String);
Begin
  ProtoLog(S);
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
  PutZA(LongInt(@NetZ), Host);
  IP := inet_addr(LongInt(@NetZ[0]));
  If (IP = -1) Or (IP = 0) Then
  Begin
    BigUnlock;
    H := gethostbyname(LongInt(@NetZ[0]));
    BigLock;
    If H = 0 Then Begin Resolve := 0; Exit; End;
    IP := MemL4(MemL4(MemL4(H + 16)));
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
  BigUnlock;
  R := connect(S, LongInt(@A[0]), 16);
  BigLock;
  If R <> 0 Then
  Begin
    NetErr := 'connexion impossible : ' + Host;
    Dummy0 := soclose(S); Exit;
  End;
  TcpOpen := S;
End;

Procedure CnClose;
Begin
  If CnSock >= 0 Then
  Begin
    If CnTls Then Dummy0 := TlsClose(1);
    Dummy0 := soclose(CnSock);
  End;
  CnSock := -1; CnTls := False; HRawN := 0; HRawP := 0;
End;

Function CnSendRaw(P : PBytes; N : LongInt) : Boolean;
Var R, K : LongInt;
Begin
  CnSendRaw := False;
  K := 0;
  While K < N Do
  Begin
    BigUnlock;
    If CnTls Then R := TlsSend(1, LongInt(@P^[K]), MinL(N - K, 16384))
    Else R := send(CnSock, LongInt(@P^[K]), MinL(N - K, 16384), 0);
    BigLock;
    If R <= 0 Then Begin NetErr := 'envoi interrompu'; Exit; End;
    K := K + R;
  End;
  CnSendRaw := True;
End;

Function CnSendStr(Const S : String) : Boolean;
Var T : String;
Begin
  T := S;
  CnSendStr := CnSendRaw(@T[1], Length(T));
End;

{ remplit HRaw ; attente Ms au plus ; faux si rien (delai) ou erreur
  (NetErr non vide) }
Function CnFill(Ms : LongInt) : Boolean;
Var Fs : Array[0..1] Of LongInt; R, T0 : LongInt;
Begin
  CnFill := False;
  NetErr := '';
  T0 := MsCount;
  Repeat
    If NetAbort Then Begin NetErr := 'interrompu'; Exit; End;
    If CnTls And (TlsPending(1) > 0) Then R := 1
    Else
    Begin
      Fs[0] := CnSock;
      BigUnlock;
      R := select(LongInt(@Fs[0]), 1, 0, 0, 200);
      BigLock;
    End;
    If R < 0 Then Begin NetErr := 'connexion interrompue'; Exit; End;
    If R > 0 Then
    Begin
      BigUnlock;
      If CnTls Then R := TlsRecv(1, LongInt(@HRaw), SizeOf(HRaw))
      Else R := recv(CnSock, LongInt(@HRaw), SizeOf(HRaw), 0);
      BigLock;
      If R <= 0 Then Begin NetErr := 'connexion fermee par le serveur'; Exit; End;
      HRawN := R; HRawP := 0;
      CnFill := True;
      Exit;
    End;
  Until MsCount - T0 > Ms;
End;

{ lit exactement N octets dans P }
Function CnRead(P : PBytes; N, Ms : LongInt) : Boolean;
Var K, C : LongInt;
Begin
  CnRead := False;
  K := 0;
  While K < N Do
  Begin
    If HRawP >= HRawN Then
      If Not CnFill(Ms) Then
      Begin
        If NetErr = '' Then NetErr := 'delai depasse';
        Exit;
      End;
    C := MinL(N - K, HRawN - HRawP);
    Move(HRaw[HRawP], P^[K], C);
    HRawP := HRawP + C; K := K + C;
  End;
  CnRead := True;
End;

{ ligne d'en-tete HTTP }
Function CnLine(Var S : String; Ms : LongInt) : Boolean;
Var C : Array[0..0] Of Byte;
Begin
  CnLine := False;
  S := '';
  Repeat
    If Not CnRead(@C, 1, Ms) Then Exit;
    If (C[0] <> 13) And (C[0] <> 10) And (Length(S) < 250) Then S := S + Chr(C[0]);
  Until C[0] = 10;
  CnLine := True;
End;

Function DcIp(Dc : LongInt) : String;
Begin
  If (Dc < 1) Or (Dc > 5) Then Dc := 2;
  If OptTest Then DcIp := DcIpT[Dc] Else DcIp := DcIpP[Dc];
End;

Function DcHost(Dc : LongInt) : String;
Begin
  If (Dc < 1) Or (Dc > 5) Then Dc := 2;
  DcHost := DcWeb[Dc] + '.web.telegram.org';
End;

Procedure ProxyOf(Var PHost : String; Var PPort : LongInt);
Var S : String; K, E : LongInt;
Begin
  PHost := ''; PPort := 0;
  S := OptProxy;
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  If S = '' Then Exit;
  K := Pos('://', S);
  If K > 0 Then Delete(S, 1, K + 2);
  K := Pos('/', S);
  If K > 0 Then S := Copy(S, 1, K - 1);
  K := Pos(':', S);
  If K = 0 Then Begin PHost := S; PPort := 8080; End
  Else
  Begin
    PHost := Copy(S, 1, K - 1);
    Val(Copy(S, K + 1, 8), PPort, E);
    If (E <> 0) Or (PPort <= 0) Then PHost := '';
  End;
End;

{ ouvre la connexion vers le centre de donnees Dc selon le mode }
Function CnOpen(Dc, Mode : LongInt) : Boolean;
Var PH, Ln, Host : String; PP, K, Code, E : LongInt; Hb : Array[0..99] Of Byte;
    Eb : Array[0..255] Of Byte; Tag : Array[0..3] Of Byte;
Begin
  CnOpen := False;
  CnClose;
  ProxyOf(PH, PP);
  If Mode = TR_TCP Then Host := DcIp(Dc) Else Host := DcHost(Dc);
  If PH <> '' Then
  Begin
    NetLog('Mandataire ' + PH + ':' + IStr(PP) + ' -> ' + Host + ':443');
    CnSock := TcpOpen(PH, PP);
    If CnSock < 0 Then Exit;
    If Not CnSendStr('CONNECT ' + Host + ':443 HTTP/1.1'#13#10'Host: ' + Host + ':443'#13#10#13#10) Then
    Begin
      CnClose; Exit;
    End;
    If Not CnLine(Ln, 15000) Then Begin CnClose; Exit; End;
    K := Pos(' ', Ln);
    Val(Copy(Ln, K + 1, 3), Code, E);
    Repeat
      If Not CnLine(Ln, 15000) Then Begin CnClose; Exit; End;
    Until Ln = '';
    If Code <> 200 Then
    Begin
      NetErr := 'le mandataire refuse le tunnel (' + IStr(Code) + ')';
      CnClose; Exit;
    End;
  End
  Else
  Begin
    NetLog('Connexion ' + Host + ':443');
    CnSock := TcpOpen(Host, 443);
    If CnSock < 0 Then Exit;
  End;
  If Mode = TR_HTTPS Then
  Begin
    PutZA(LongInt(@Hb), Host);
    BigUnlock;
    K := TlsOpen(CnSock, LongInt(@Hb));
    BigLock;
    If K <> 1 Then
    Begin
      Eb[0] := 0;
      Dummy0 := TlsError(LongInt(@Eb), 250);
      NetErr := 'TLS : ' + GetZ(LongInt(@Eb));
      Dummy0 := soclose(CnSock); CnSock := -1;
      Exit;
    End;
    CnTls := True;
  End
  Else
  Begin
    { format intermediaire : 0xeeeeeeee puis paquets (longueur + donnees) }
    Tag[0] := $EE; Tag[1] := $EE; Tag[2] := $EE; Tag[3] := $EE;
    If Not CnSendRaw(@Tag, 4) Then Begin CnClose; Exit; End;
  End;
  CnMode := Mode; CnDc := Dc;
  CnOpen := True;
End;

{ un echange : envoie le paquet (P, N) et recoit une reponse dans R ;
  HTTPS : POST puis corps de la reponse (vide permis) ; TCP : un paquet
  (attente Ms). Rend faux si la connexion est perdue (NetErr). }
Function TrExchange(Dc : LongInt; P : PBytes; N : LongInt; Var R : TBuf; Ms : LongInt) : Boolean;
Var Try_, Len, K, Code, E : LongInt; Ln, Path : String; L4 : Array[0..3] Of Byte;
    Ok, Chunked : Boolean;
Begin
  TrExchange := False;
  R.N := 0;
  For Try_ := 1 To 2 Do
  Begin
    If (CnSock < 0) Or (CnDc <> Dc) Or (CnMode <> TrMode) Then
      If Not CnOpen(Dc, TrMode) Then Exit;
    If CnMode = TR_TCP Then
    Begin
      Ok := True;
      If N > 0 Then
      Begin
        S32L(@L4, 0, N);
        Ok := CnSendRaw(@L4, 4) And CnSendRaw(P, N);
      End;
      If Ok Then
      Begin
        If Not CnRead(@L4, 4, Ms) Then
        Begin
          If NetErr = 'delai depasse' Then Begin TrExchange := True; Exit; End;
          Ok := False;
        End;
      End;
      If Ok Then
      Begin
        Len := G32L(@L4, 0);
        If (Len < 0) Or (Len > 16 * 1024 * 1024) Then
        Begin
          NetErr := 'paquet invalide'; CnClose; Exit;
        End;
        BufNeed(R, Len + 16);
        If Not CnRead(R.P, Len, 30000) Then Begin CnClose; Exit; End;
        R.N := Len;
        If Len = 4 Then
        Begin
          { code d'erreur du transport (-404 : cle inconnue...) }
          K := G32L(R.P, 0);
          NetErr := 'erreur du transport ' + IStr(K);
          CnClose; Exit;
        End;
        TrExchange := True;
        Exit;
      End;
      CnClose;
      If N = 0 Then Exit;
    End
    Else
    Begin
      If OptTest Then Path := '/apiw_test1' Else Path := '/apiw1';
      Ok := CnSendStr('POST ' + Path + ' HTTP/1.1'#13#10'Host: ' + DcHost(Dc) + #13#10 +
        'Content-Type: application/x-www-form-urlencoded'#13#10'Connection: keep-alive'#13#10 +
        'Content-Length: ' + IStr(N) + #13#10#13#10);
      If Ok Then Ok := CnSendRaw(P, N);
      If Ok Then Ok := CnLine(Ln, Ms + 15000);
      If Ok Then
      Begin
        K := Pos(' ', Ln);
        Val(Copy(Ln, K + 1, 3), Code, E);
        Len := -1; Chunked := False;
        Repeat
          Ok := CnLine(Ln, 15000);
          If Ok And (UpS(Copy(Ln, 1, 15)) = 'CONTENT-LENGTH:') Then
            Val(TrimS(Copy(Ln, 16, 20)), Len, E);
          If Ok And (Pos('CHUNKED', UpS(Ln)) > 0) Then Chunked := True;
        Until (Not Ok) Or (Ln = '');
      End;
      If Ok Then
      Begin
        If Chunked Then
        Begin
          { morceaux : taille en hexadecimal, donnees, CRLF }
          Repeat
            Ok := CnLine(Ln, 15000);
            Len := 0;
            For K := 1 To Length(Ln) Do
              If Ln[K] In ['0'..'9'] Then Len := Len * 16 + Ord(Ln[K]) - 48
              Else If UpCase(Ln[K]) In ['A'..'F'] Then Len := Len * 16 + Ord(UpCase(Ln[K])) - 55
              Else Break;
            If Ok And (Len > 0) Then
            Begin
              BufNeed(R, R.N + Len);
              Ok := CnRead(@R.P^[R.N], Len, 30000);
              R.N := R.N + Len;
              Ok := Ok And CnLine(Ln, 15000);
            End;
          Until (Not Ok) Or (Len = 0);
          If Ok Then Ok := CnLine(Ln, 15000);
        End
        Else If Len > 0 Then
        Begin
          BufNeed(R, Len + 16);
          Ok := CnRead(R.P, Len, 30000);
          If Ok Then R.N := Len;
        End;
      End;
      If Ok Then
      Begin
        If Code = 200 Then Begin TrExchange := True; Exit; End;
        NetErr := 'HTTP ' + IStr(Code);
        If Code = 404 Then NetErr := 'HTTP 404 (cle inconnue du serveur)';
        CnClose; Exit;
      End;
      CnClose;
    End;
  End;
End;

{ ==================================================================== }
{ MTProto 2.0 : session, cle d'autorisation, messages chiffres          }
{ ==================================================================== }

Type
  TSess = Record
    Dc : LongInt;
    HasKey : Boolean;
    Key : Array[0..255] Of Byte;
    KeyId : Array[0..7] Of Byte;
    Salt : Array[0..7] Of Byte;
    Sid : Array[0..7] Of Byte;
    Seq : LongInt;
    LastLo, LastHi : LongInt;
    Inited : Boolean;
  End;

Var
  Ses : TSess;
  TOff : LongInt;                      { heure du serveur - heure locale (s) }
  Acks : Array[0..63] Of TId;
  AckN : LongInt;
  OutB, InB, PlB : TBuf;
  LastReqLo, LastReqHi : LongInt;
  RpcCode : LongInt;
  RpcMsg : String[80];
  RpcRes : LongInt;                    { noeud du resultat }
  UpdHook : Boolean;                   { des mises a jour sont arrivees }

{ secondes depuis 1970 (heure locale, corrigee par TOff) }
Function UnixNow : LongInt;
Var Dt : Array[0..11] Of Byte; Y, M, D, Days, I : LongInt;
Const MD : Array[1..12] Of LongInt = (0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334);
Begin
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  Y := Dt[6] Or (Dt[7] Shl 8); M := Dt[5]; D := Dt[4];
  If (M < 1) Or (M > 12) Then M := 1;
  Days := (Y - 1970) * 365;
  For I := 1970 To Y - 1 Do
    If ((I Mod 4) = 0) And (((I Mod 100) <> 0) Or ((I Mod 400) = 0)) Then Inc(Days);
  Days := Days + MD[M] + D - 1;
  If (M > 2) And ((Y Mod 4) = 0) And (((Y Mod 100) <> 0) Or ((Y Mod 400) = 0)) Then Inc(Days);
  UnixNow := Days * 86400 + Dt[0] * 3600 + Dt[1] * 60 + Dt[2] + TOff;
End;

{ identifiant de message (heure * 2^32, divisible par 4, croissant) }
Procedure NewMsgId(Var Lo, Hi : LongInt);
Var T : LongInt;
Begin
  T := UnixNow;
  Lo := ((MsCount Mod 1000) * 4294967) And Not 3;
  Hi := T;
  If (Hi < Ses.LastHi) Or ((Hi = Ses.LastHi) And (UCmp(Lo, Ses.LastLo) <= 0)) Then
  Begin
    Hi := Ses.LastHi; Lo := Ses.LastLo + 4;
    If (Lo = 0) Or (Lo = 1) Or (Lo = 2) Or (Lo = 3) Then Inc(Hi);
  End;
  Ses.LastLo := Lo; Ses.LastHi := Hi;
End;

Procedure SesNew(Dc : LongInt);
Begin
  Ses.Dc := Dc;
  RndFill(@Ses.Sid, 8);
  Ses.Seq := 0;
  Ses.Inited := False;
End;

{ message en clair (echange de cles) : rend la reponse sans l'en-tete }
Function PlainCall(Var Body : TBuf; Var R : TBuf) : Boolean;
Var Lo, Hi : LongInt;
Begin
  PlainCall := False;
  PlB.N := 0;
  WI(PlB, 0); WI(PlB, 0);
  NewMsgId(Lo, Hi);
  WI(PlB, Lo); WI(PlB, Hi); WI(PlB, Body.N);
  BufAdd(PlB, Body.P, Body.N);
  If Not TrExchange(Ses.Dc, PlB.P, PlB.N, InB, 20000) Then Exit;
  If InB.N < 20 Then
  Begin
    NetErr := 'reponse en clair trop courte (' + IStr(InB.N) + ')'; Exit;
  End;
  R.N := 0;
  BufAdd(R, @InB.P^[20], InB.N - 20);
  PlainCall := True;
End;

Function BigFromHex4(Var A : TBig; Var H : Array Of String) : Boolean;
Var B : Array[0..255] Of Byte; I, J, V, N : LongInt; S : String; C : Char;
Begin
  N := 0;
  For I := 0 To 3 Do
  Begin
    S := H[I];
    For J := 1 To Length(S) Div 2 Do
    Begin
      C := S[J * 2 - 1]; If C <= '9' Then V := Ord(C) - 48 Else V := Ord(C) - 87;
      C := S[J * 2]; If C <= '9' Then V := V * 16 + Ord(C) - 48 Else V := V * 16 + Ord(C) - 87;
      If N < 256 Then B[N] := V;
      Inc(N);
    End;
  End;
  BigFromBytes(A, @B, 256);
  BigFromHex4 := N = 256;
End;

{ empreinte de la cle RSA : 64 bits de poids faible de SHA1(n, e) en TL }
Procedure RsaFp(Var N : TBig; Var Fp : TId);
Var T : TBuf; B : Array[0..255] Of Byte; H : TB20;
Begin
  BufInit(T);
  BigToBytes(N, @B, 256);
  WRaw(T, @B, 256);
  B[0] := 1; B[1] := 0; B[2] := 1;
  WRaw(T, @B, 3);
  Sha1(T.P, T.N, H);
  Fp.Lo := G32L(@H, 12); Fp.Hi := G32L(@H, 16);
  BufFree(T);
End;

Var
  AkStep : String[60];                 { etape de l'echange (journal) }

{ cree la cle d'autorisation du centre de donnees Ses.Dc }
Function CreateAuthKey : Boolean;
Var Req, R : TBuf; Nonce, SNonce : TB16; NNonce : TB32; I, K, L, A, Cnt, Pos, G, STime : LongInt;
    Pq, Pp, Qq, N, E, M, Rr, Gb, Ga, Prime, Bb, Ak : TBig; Mc : TMont;
    Fp, F : TId; Found : Boolean;
    Pb, Qb, PqB : Array[0..15] Of Byte; PbN, QbN, PqN : LongInt;
    Inner : TBuf; Dwp : Array[0..255] Of Byte; Tk, Hh : TB32; Kae : Array[0..255] Of Byte;
    Ak2 : TAesKey; Zero : TB32; TKey, TIv : TB32; H1, H2, H3 : TB20; Ans : TBuf;
    Cdh : TBuf; Aux : TB20; Sh : TSha1; One : Array[0..0] Of Byte;
    KeyB : Array[0..255] Of Byte; Rv : Array[0..191] Of Byte;
Begin
  CreateAuthKey := False;
  BufInit(Req); BufInit(R); BufInit(Inner); BufInit(Ans); BufInit(Cdh);
  DomReset;
  { 1. req_pq_multi }
  AkStep := 'req_pq_multi';
  RndFill(@Nonce, 16);
  WI(Req, TL_req_pq_multi); BufAdd(Req, @Nonce, 16);
  If Not PlainCall(Req, R) Then Exit;
  If (R.N < 40) Or (G32L(R.P, 0) <> TL_resPQ) Then
  Begin
    NetErr := 'resPQ attendu'; Exit;
  End;
  For I := 0 To 15 Do
    If R.P^[4 + I] <> Nonce[I] Then Begin NetErr := 'nonce different'; Exit; End;
  Move(R.P^[20], SNonce, 16);
  DP := R.P; DLen := R.N; DErr := False;
  Pos := 36;
  A := RdStr(Pos, L);
  If DErr Or (L > 16) Then Begin NetErr := 'pq invalide'; Exit; End;
  Move(PBytes(A)^[0], PqB, L); PqN := L;
  If RdI(Pos) <> TL_VECTOR Then Begin NetErr := 'empreintes attendues'; Exit; End;
  Cnt := RdI(Pos);
  If OptTest Then Found := BigFromHex4(N, RsaT) Else Found := BigFromHex4(N, RsaP);
  BigSetInt(E, 65537);
  RsaFp(N, Fp);
  Found := False;
  For I := 1 To Cnt Do
  Begin
    F.Lo := RdI(Pos); F.Hi := RdI(Pos);
    If IdEq(F, Fp) Then Found := True;
  End;
  If Not Found Then Begin NetErr := 'cle RSA du serveur inconnue'; Exit; End;
  { 2. factorisation de pq }
  AkStep := 'factorisation de pq';
  BigFromBytes(Pq, @PqB, PqN);
  If Not FactorPQ(Pq, Pp, Qq) Then Begin NetErr := 'pq non factorise'; Exit; End;
  PbN := (BigBits(Pp) + 7) Div 8; QbN := (BigBits(Qq) + 7) Div 8;
  BigToBytes(Pp, @Pb, PbN); BigToBytes(Qq, @Qb, QbN);
  { 3. p_q_inner_data_dc chiffre par RSA_PAD }
  AkStep := 'req_DH_params';
  RndFill(@NNonce, 32);
  WI(Inner, TL_p_q_inner_data_dc);
  WRaw(Inner, @PqB, PqN); WRaw(Inner, @Pb, PbN); WRaw(Inner, @Qb, QbN);
  BufAdd(Inner, @Nonce, 16); BufAdd(Inner, @SNonce, 16); BufAdd(Inner, @NNonce, 32);
  If OptTest Then WI(Inner, 10000 + Ses.Dc) Else WI(Inner, Ses.Dc);
  If Inner.N > 144 Then Begin NetErr := 'donnees internes trop longues'; Exit; End;
  For I := 0 To 31 Do Zero[I] := 0;
  Repeat
    Move(Inner.P^[0], Dwp, Inner.N);
    RndFill(@Dwp[Inner.N], 192 - Inner.N);
    For I := 0 To 191 Do Rv[I] := Dwp[191 - I];
    RndFill(@Tk, 32);
    { data_with_hash = inverse(data_pad) + SHA256(temp_key + data_pad) }
    Ans.N := 0; BufAdd(Ans, @Tk, 32); BufAdd(Ans, @Dwp, 192);
    Sha256(Ans.P, Ans.N, Hh);
    Move(Rv, Kae[32], 192);
    Move(Hh, Kae[224], 32);
    AesSetKey(Ak2, @Tk);
    IgeEnc(Ak2, @Zero, @Kae[32], 224);
    Sha256(@Kae[32], 224, Hh);
    For I := 0 To 31 Do Kae[I] := Tk[I] Xor Hh[I];
    BigFromBytes(M, @Kae, 256);
  Until BigCmp(M, N) < 0;
  MontInit(Mc, N);
  ModExp(Mc, M, E, Rr);
  BigToBytes(Rr, @Kae, 256);
  Req.N := 0;
  WI(Req, TL_req_DH_params);
  BufAdd(Req, @Nonce, 16); BufAdd(Req, @SNonce, 16);
  WRaw(Req, @Pb, PbN); WRaw(Req, @Qb, QbN);
  WId(Req, Fp);
  WRaw(Req, @Kae, 256);
  If Not PlainCall(Req, R) Then Exit;
  If (R.N < 40) Or (G32L(R.P, 0) <> TL_server_DH_params_ok) Then
  Begin
    NetErr := 'server_DH_params_ok attendu'; Exit;
  End;
  DP := R.P; DLen := R.N; DErr := False;
  Pos := 36;
  A := RdStr(Pos, L);
  If DErr Or (L Mod 16 <> 0) Or (L < 64) Then Begin NetErr := 'reponse DH invalide'; Exit; End;
  { cle temporaire : SHA1(nn+sn) + SHA1(sn+nn)[0:12] ; iv : SHA1(sn+nn)[12:20]
    + SHA1(nn+nn) + nn[0:4] }
  Ans.N := 0; BufAdd(Ans, @NNonce, 32); BufAdd(Ans, @SNonce, 16); Sha1(Ans.P, Ans.N, H1);
  Ans.N := 0; BufAdd(Ans, @SNonce, 16); BufAdd(Ans, @NNonce, 32); Sha1(Ans.P, Ans.N, H2);
  Ans.N := 0; BufAdd(Ans, @NNonce, 32); BufAdd(Ans, @NNonce, 32); Sha1(Ans.P, Ans.N, H3);
  Move(H1, TKey[0], 20); Move(H2, TKey[20], 12);
  Move(H2[12], TIv[0], 8); Move(H3, TIv[8], 20); Move(NNonce, TIv[28], 4);
  Ans.N := 0; BufAdd(Ans, PBytes(A), L);
  AesSetKey(Ak2, @TKey);
  IgeDec(Ak2, @TIv, Ans.P, Ans.N);
  { SHA1 (20 octets) + server_DH_inner_data }
  If G32L(Ans.P, 20) <> TL_server_DH_inner_data Then Begin NetErr := 'server_DH_inner_data attendu'; Exit; End;
  DP := Ans.P; DLen := Ans.N; DErr := False;
  Pos := 56;
  G := RdI(Pos);
  A := RdStr(Pos, L);
  If DErr Or (L <> 256) Then Begin NetErr := 'nombre premier DH invalide'; Exit; End;
  BigFromBytes(Prime, PBytes(A), 256);
  A := RdStr(Pos, L);
  If DErr Or (L > 256) Then Begin NetErr := 'g_a invalide'; Exit; End;
  BigFromBytes(Ga, PBytes(A), L);
  STime := RdI(Pos);
  TOff := TOff + (STime - UnixNow);
  NetLog('Heure du serveur : decalage ' + IStr(TOff) + ' s');
  If (G < 2) Or (G > 7) Or (BigCmp(Ga, Prime) >= 0) Then Begin NetErr := 'parametres DH refuses'; Exit; End;
  { 4. b, g_b, cle = g_a^b }
  AkStep := 'set_client_DH_params';
  RndFill(@KeyB, 256);
  BigFromBytes(Bb, @KeyB, 256);
  MontInit(Mc, Prime);
  BigSetInt(M, G);
  ModExp(Mc, M, Bb, Gb);
  ModExp(Mc, Ga, Bb, Ak);
  BigToBytes(Gb, @KeyB, 256);
  Cdh.N := 0;
  WI(Cdh, TL_client_DH_inner_data);
  BufAdd(Cdh, @Nonce, 16); BufAdd(Cdh, @SNonce, 16);
  WI(Cdh, 0); WI(Cdh, 0);
  WRaw(Cdh, @KeyB, 256);
  Sha1(Cdh.P, Cdh.N, H1);
  Ans.N := 0; BufAdd(Ans, @H1, 20); BufAdd(Ans, Cdh.P, Cdh.N);
  K := (16 - (Ans.N Mod 16)) Mod 16;
  BufNeed(Ans, Ans.N + K);
  RndFill(@Ans.P^[Ans.N], K); Ans.N := Ans.N + K;
  IgeEnc(Ak2, @TIv, Ans.P, Ans.N);
  Req.N := 0;
  WI(Req, TL_set_client_DH_params);
  BufAdd(Req, @Nonce, 16); BufAdd(Req, @SNonce, 16);
  WRaw(Req, Ans.P, Ans.N);
  If Not PlainCall(Req, R) Then Exit;
  If (R.N < 52) Or (G32L(R.P, 0) <> TL_dh_gen_ok) Then
  Begin
    NetErr := 'dh_gen_ok attendu (' + IStr(G32L(R.P, 0)) + ')'; Exit;
  End;
  BigToBytes(Ak, @Ses.Key, 256);
  Sha1(@Ses.Key, 256, H1);
  Move(H1[12], Ses.KeyId, 8);
  { verification : new_nonce_hash1 = SHA1(nn + 1 + aux)[4:20] }
  Sh.N := 0;
  Sha1Init(Sh);
  Sha1Upd(Sh, @NNonce, 32);
  One[0] := 1; Sha1Upd(Sh, @One, 1);
  Sha1Upd(Sh, @H1, 8);
  Sha1Final(Sh, Aux);
  For I := 0 To 15 Do
    If R.P^[36 + I] <> Aux[4 + I] Then Begin NetErr := 'new_nonce_hash1 different'; Exit; End;
  For I := 0 To 7 Do Ses.Salt[I] := NNonce[I] Xor SNonce[I];
  Ses.HasKey := True;
  SesNew(Ses.Dc);
  BufFree(Req); BufFree(R); BufFree(Inner); BufFree(Ans); BufFree(Cdh);
  For I := 0 To 255 Do KeyB[I] := 0;
  CreateAuthKey := True;
End;

{ cles de message : x = 0 (client -> serveur) ou 8 }
Procedure MsgKeys(MsgKey : PBytes; X : LongInt; Var K, Iv : TB32);
Var C : TSha2; A, B : TB32;
Begin
  Sha2Init(C); Sha2Upd(C, MsgKey, 16); Sha2Upd(C, @Ses.Key[X], 36); Sha2Final(C, A);
  Sha2Init(C); Sha2Upd(C, @Ses.Key[40 + X], 36); Sha2Upd(C, MsgKey, 16); Sha2Final(C, B);
  Move(A[0], K[0], 8); Move(B[8], K[8], 16); Move(A[24], K[24], 8);
  Move(B[0], Iv[0], 8); Move(A[8], Iv[8], 16); Move(B[24], Iv[24], 8);
End;

{ chiffre Body (contenu si Content) dans OutB ; rend l'identifiant }
Procedure MtEncrypt(Var Body : TBuf; Content : Boolean; Var MLo, MHi : LongInt);
Var P : TBuf; Pad, Sq : LongInt; C : TSha2; H : TB32; K, Iv : TB32; Ak : TAesKey;
Begin
  BufInit(P);
  NewMsgId(MLo, MHi);
  If Content Then Begin Sq := Ses.Seq * 2 + 1; Inc(Ses.Seq); End Else Sq := Ses.Seq * 2;
  BufAdd(P, @Ses.Salt, 8); BufAdd(P, @Ses.Sid, 8);
  WI(P, MLo); WI(P, MHi); WI(P, Sq); WI(P, Body.N);
  BufAdd(P, Body.P, Body.N);
  Pad := 12 + ((16 - ((P.N + 12) Mod 16)) Mod 16);
  BufNeed(P, P.N + Pad);
  RndFill(@P.P^[P.N], Pad); P.N := P.N + Pad;
  Sha2Init(C); Sha2Upd(C, @Ses.Key[88], 32); Sha2Upd(C, P.P, P.N); Sha2Final(C, H);
  MsgKeys(@H[8], 0, K, Iv);
  AesSetKey(Ak, @K);
  IgeEnc(Ak, @Iv, P.P, P.N);
  OutB.N := 0;
  BufAdd(OutB, @Ses.KeyId, 8);
  BufAdd(OutB, @H[8], 16);
  BufAdd(OutB, P.P, P.N);
  BufFree(P);
End;

{ dechiffre InB ; rend le debut du corps dans InB (Ofs, Len) }
Function MtDecrypt(Var Ofs, Len : LongInt; Var SLo, SHi, SSeq : LongInt) : Boolean;
Var K, Iv : TB32; Ak : TAesKey; C : TSha2; H : TB32; I : LongInt;
Begin
  MtDecrypt := False;
  If InB.N < 24 + 32 Then
  Begin
    NetErr := 'message chiffre trop court'; Exit;
  End;
  For I := 0 To 7 Do
    If InB.P^[I] <> Ses.KeyId[I] Then Begin NetErr := 'auth_key_id inconnu'; Exit; End;
  If ((InB.N - 24) Mod 16) <> 0 Then Begin NetErr := 'longueur invalide'; Exit; End;
  MsgKeys(@InB.P^[8], 8, K, Iv);
  AesSetKey(Ak, @K);
  IgeDec(Ak, @Iv, @InB.P^[24], InB.N - 24);
  Sha2Init(C); Sha2Upd(C, @Ses.Key[96], 32); Sha2Upd(C, @InB.P^[24], InB.N - 24); Sha2Final(C, H);
  For I := 0 To 15 Do
    If H[8 + I] <> InB.P^[8 + I] Then Begin NetErr := 'msg_key invalide'; Exit; End;
  For I := 0 To 7 Do
    If InB.P^[32 + I] <> Ses.Sid[I] Then Begin NetErr := 'session differente'; Exit; End;
  SLo := G32L(InB.P, 40); SHi := G32L(InB.P, 44);
  SSeq := G32L(InB.P, 48);
  Len := G32L(InB.P, 52);
  Ofs := 56;
  If (Len < 0) Or (Ofs + Len > InB.N) Then Begin NetErr := 'longueur du corps invalide'; Exit; End;
  MtDecrypt := True;
End;

Procedure AckAdd(Lo, Hi : LongInt);
Begin
  If AckN < 64 Then
  Begin
    Acks[AckN].Lo := Lo; Acks[AckN].Hi := Hi; Inc(AckN);
  End;
End;

{ ajoute msgs_ack au conteneur }
Procedure AckBody(Var B : TBuf);
Var I : LongInt;
Begin
  WI(B, TL_msgs_ack); WI(B, TL_VECTOR); WI(B, AckN);
  For I := 0 To AckN - 1 Do WId(B, Acks[I]);
End;

Procedure UpdatesArrived(N : LongInt); Forward;

Var
  NmReqMsgId, NmResult, NmErrCode, NmErrMsg, NmNewSalt, NmServerSalt,
  NmBadMsgId, NmErrorCode2, NmBadSeq : LongInt;
  NeedResend : Boolean;
  ResendWhy : String[40];

{ traite un message du serveur (noeud N, identifiant SLo/SHi) }
Procedure MtHandle(N, SLo, SHi, SSeq : LongInt);
Var C, X : LongInt; Id : TId; T : TBuf;
Begin
  If N = 0 Then Exit;
  If (SSeq And 1) <> 0 Then AckAdd(SLo, SHi);
  C := Nd^[N].Cn;
  If C = TL_CONTAINER Then
  Begin
    X := DFirst(N);
    While X <> 0 Do
    Begin
      MtHandle(Nd^[X].Ch, Nd^[X].V, Nd^[X].V2, Nd^[X].Cn);
      X := DNext(X);
    End;
  End
  Else If C = TL_rpc_result Then
  Begin
    DL(N, NmReqMsgId, Id);
    If (Id.Lo = LastReqLo) And (Id.Hi = LastReqHi) Then
    Begin
      X := DF(N, NmResult);
      RpcRes := X;
      If DCons(X) = TL_rpc_error Then
      Begin
        RpcCode := DI(X, NmErrCode);
        RpcMsg := DS(X, NmErrMsg);
        If RpcCode = 0 Then RpcCode := -1;
      End
      Else RpcCode := 0;
    End;
  End
  Else If C = TL_bad_server_salt Then
  Begin
    DL(N, NmNewSalt, Id);
    S32L(@Ses.Salt, 0, Id.Lo); S32L(@Ses.Salt, 4, Id.Hi);
    DL(N, NmBadMsgId, Id);
    If (Id.Lo = LastReqLo) And (Id.Hi = LastReqHi) Then
    Begin
      NeedResend := True; ResendWhy := 'sel';
    End;
  End
  Else If C = TL_bad_msg_notification Then
  Begin
    DL(N, NmBadMsgId, Id);
    X := DI(N, NmErrorCode2);
    NetLog('bad_msg_notification ' + IStr(X));
    If (X = 16) Or (X = 17) Then
    Begin
      TOff := TOff + (SHi - UnixNow);
      Ses.LastHi := 0; Ses.LastLo := 0;
    End
    Else If (X = 32) Or (X = 33) Or (X = 34) Or (X = 35) Then SesNew(Ses.Dc);
    If (Id.Lo = LastReqLo) And (Id.Hi = LastReqHi) Then
    Begin
      NeedResend := True; ResendWhy := 'notification ' + IStr(X);
    End;
  End
  Else If C = TL_new_session_created Then
  Begin
    DL(N, NmServerSalt, Id);
    S32L(@Ses.Salt, 0, Id.Lo); S32L(@Ses.Salt, 4, Id.Hi);
  End
  Else If (C = TL_msgs_ack) Or (C = TL_pong) Or (C = TL_future_salts) Or
          (C = TL_msg_detailed_info) Or (C = TL_msg_new_detailed_info) Then
  Begin
  End
  Else If (C = TL_updates) Or (C = TL_updatesCombined) Or (C = TL_updateShort) Or
          (C = TL_updateShortMessage) Or (C = TL_updateShortChatMessage) Or
          (C = TL_updatesTooLong) Or (C = TL_updateShortSentMessage) Then
    UpdatesArrived(N);
End;

{ appel d'une fonction de l'API : Req (deja enveloppee) ; rend 0 si le
  resultat est arrive (RpcRes), le code d'erreur RPC (RpcCode, RpcMsg),
  ou -1 si le reseau a echoue (NetErr) }
Function RpcCall(Var Req : TBuf) : LongInt;
Var Body, Wrap : TBuf; Attempt, Ofs, Len, SLo, SHi, SSeq, Root, T0, Polls : LongInt;
    Content : Boolean; MLo, MHi, CLo, CHi : LongInt; Ok : Boolean;
Begin
  RpcCall := -1;
  RpcRes := 0; RpcCode := -2; RpcMsg := '';
  BufInit(Body); BufInit(Wrap);
  DomReset;
  For Attempt := 1 To 4 Do
  Begin
    NeedResend := False;
    { enveloppe : invokeWithLayer(initConnection(...)) au debut d'une session }
    Wrap.N := 0;
    If Not Ses.Inited Then
    Begin
      WI(Wrap, TL_invokeWithLayer); WI(Wrap, TlLayer);
      WI(Wrap, TL_initConnection); WI(Wrap, 0); WI(Wrap, ApiId);
      WA(Wrap, 'PC OS2-Zero'); WA(Wrap, 'OS/2 Warp (OS2-Zero)'); WA(Wrap, '1.0');
      WA(Wrap, 'fr'); WA(Wrap, ''); WA(Wrap, 'fr');
    End;
    BufAdd(Wrap, Req.P, Req.N);
    { conteneur si des accuses de reception attendent }
    If AckN > 0 Then
    Begin
      { conteneur : [accuses (non contenu), requete (contenu)] }
      Body.N := 0;
      WI(Body, TL_CONTAINER); WI(Body, 2);
      NewMsgId(MLo, MHi);
      WI(Body, MLo); WI(Body, MHi); WI(Body, Ses.Seq * 2); WI(Body, 12 + AckN * 8);
      AckBody(Body);
      AckN := 0;
      NewMsgId(MLo, MHi);
      WI(Body, MLo); WI(Body, MHi); WI(Body, Ses.Seq * 2 + 1); WI(Body, Wrap.N);
      Inc(Ses.Seq);
      BufAdd(Body, Wrap.P, Wrap.N);
      LastReqLo := MLo; LastReqHi := MHi;
      MtEncrypt(Body, False, CLo, CHi);
    End
    Else
    Begin
      MtEncrypt(Wrap, True, MLo, MHi);
      LastReqLo := MLo; LastReqHi := MHi;
    End;
    T0 := MsCount; Polls := 0;
    Ok := TrExchange(Ses.Dc, OutB.P, OutB.N, InB, 15000);
    While Ok Do
    Begin
      If InB.N >= 56 Then
      Begin
        If MtDecrypt(Ofs, Len, SLo, SHi, SSeq) Then
        Begin
          Root := DomDecode(@InB.P^[Ofs], Len);
          If Root = 0 Then NetLog('Decodage : ' + DErrTxt)
          Else
          Begin
            { l'arbre reste valable : le tampon est garde dans une arene }
            If ArenaN < ArenaMax Then
            Begin
              Arena[ArenaN] := InB; Inc(ArenaN); BufInit(InB);
            End;
            MtHandle(Root, SLo, SHi, SSeq);
          End;
        End
        Else NetLog('Dechiffrement : ' + NetErr);
      End;
      If (RpcCode <> -2) Or NeedResend Then Break;
      If MsCount - T0 > 45000 Then
      Begin
        NetErr := 'pas de reponse du serveur'; Ok := False; Break;
      End;
      { attendre la suite : HTTPS -> http_wait (avec les accuses) ; TCP ->
        paquet suivant }
      If CnMode = TR_HTTPS Then
      Begin
        Body.N := 0;
        If AckN > 0 Then
        Begin
          WI(Body, TL_CONTAINER); WI(Body, 2);
          NewMsgId(CLo, CHi);
          WI(Body, CLo); WI(Body, CHi); WI(Body, Ses.Seq * 2); WI(Body, 12 + AckN * 8);
          AckBody(Body); AckN := 0;
          NewMsgId(CLo, CHi);
          WI(Body, CLo); WI(Body, CHi); WI(Body, Ses.Seq * 2); WI(Body, 16);
        End;
        WI(Body, TL_http_wait); WI(Body, 0); WI(Body, 0); WI(Body, 3000);
        MtEncrypt(Body, False, CLo, CHi);
        Ok := TrExchange(Ses.Dc, OutB.P, OutB.N, InB, 15000);
      End
      Else Ok := TrExchange(Ses.Dc, Nil, 0, InB, 15000);
      Inc(Polls);
    End;
    If Not Ok Then
    Begin
      CnClose;
      If Attempt >= 2 Then Begin BufFree(Body); BufFree(Wrap); Exit; End;
      Continue;
    End;
    If NeedResend Then
    Begin
      NetLog('Nouvel envoi (' + ResendWhy + ')');
      RpcCode := -2;
      Continue;
    End;
    If RpcCode = 0 Then Ses.Inited := True;
    Break;
  End;
  BufFree(Body); BufFree(Wrap);
  If RpcCode = -2 Then Exit;
  RpcCall := RpcCode;
End;

{ numero du centre de donnees d'une erreur ..._MIGRATE_X (0 sinon) }
Function MigrateDc : LongInt;
Var K, V, E : LongInt;
Begin
  MigrateDc := 0;
  If RpcCode <> 303 Then Exit;
  K := Pos('_MIGRATE_', RpcMsg);
  If K = 0 Then Exit;
  Val(Copy(RpcMsg, K + 9, 3), V, E);
  If E = 0 Then MigrateDc := V;
End;

{ ==================================================================== }
{ Telegram : utilisateurs, conversations, messages (tache reseau)       }
{ ==================================================================== }

Const
  EK_USER = 1; EK_CHAT = 2; EK_CHANNEL = 3;
  MaxEnt = 3000; MaxDlg = 200; MaxMsg = 400; TxtMax = 600000;
  { etats de la session }
  ST_OFF = 0; ST_CONNECT = 1; ST_PHONE = 2; ST_CODE = 3; ST_PASS = 4; ST_READY = 5;
  { evenements vers la fenetre (WM_TGEVENT, Mp1) }
  EV_STATE = 1; EV_DIALOGS = 2; EV_HISTORY = 3; EV_ERROR = 4; EV_LOG = 5; EV_PROGRESS = 6;
  EV_PHOTO = 7; EV_NEWMSG = 8; EV_SENT = 9;
  { operations demandees a la tache reseau }
  OP_START = 1; OP_PHONE = 2; OP_CODE = 3; OP_PASS = 4; OP_DIALOGS = 5; OP_OPEN = 6;
  OP_SEND = 7; OP_PHOTO = 8; OP_VIDEO = 9; OP_LOGOUT = 10; OP_GETPHOTO = 11; OP_OLDER = 12;
  OP_READ = 13;
  { genres de media }
  MK_NONE = 0; MK_PHOTO = 1; MK_VIDEO = 2; MK_ROUND = 3; MK_VOICE = 4; MK_DOC = 5;
  MK_STICKER = 6; MK_OTHER = 7; MK_SERVICE = 8;

Type
  TEnt = Record
    K : Byte;                          { EK_USER, EK_CHAT, EK_CHANNEL }
    Bot, Me, Min, Bcast : Boolean;
    Id, Hash : TId;
    Name : String[48];
    UName : String[32];
  End;
  TEnts = Array[0..MaxEnt - 1] Of TEnt;
  PEnts = ^TEnts;
  TDlg = Record
    E : LongInt;                       { entite (Ents^) }
    Top, Unread, Date, ReadIn : LongInt;
    Last : String[72];
  End;
  TMsg = Record
    Id, Date, From : LongInt;          { From : entite de l'auteur (-1 : inconnu) }
    TOfs, TLen : LongInt;              { texte (page 850) dans Txt }
    Out : Boolean;
    MK : LongInt;                      { MK_* }
    MInfo : String[48];                { genre de media, nom du fichier... }
    PhId, PhHash : TId;                { photo : emplacement du fichier }
    PhRef, PhRefN, PhDc : LongInt;     { reference du fichier (dans Txt) }
    PhType : String[3];
    Rnd : TId;                         { identifiant aleatoire (envoi en cours) }
  End;
  TMsgs = Array[0..MaxMsg - 1] Of TMsg;
  PMsgs = ^TMsgs;

Var
  MainWnd : LongInt;                   { fenetre des evenements }
  Ents : PEnts;
  EntN : LongInt;
  Dlgs : Array[0..MaxDlg - 1] Of TDlg;
  DlgN : LongInt;
  Msgs : PMsgs;
  MsgN : LongInt;
  Txt : PBytes;
  TxtN : LongInt;
  CurDlg : LongInt;                    { conversation ouverte (-1 : aucune) }
  HistBusy, HistMore : Boolean;
  NState : LongInt;
  StatTxt : String[80];                { etat en clair (barre d'etat) }
  ErrText : String;
  ErrTitle : String[60];
  InfoText : String;                   { renseignement (code envoye par...) }
  Phone : String[32];
  PhoneHash : String[64];
  SelfE : LongInt;
  SelfId : TId;
  LoggedIn : Boolean;
  UPts, UQts, UDate : LongInt;
  HaveUState, NeedDiff, NeedRead, NeedDialogs : Boolean;
  LastPoll, LastChanPoll, LastDlgPoll : LongInt;
  NetAlive, NetQuit : Boolean;
  AutoFixed : Boolean;
  { operations en file }
  CmdOp, CmdI : Array[0..15] Of LongInt;
  CmdS : Array[0..15] Of String;
  CmdN : LongInt;
  { 2FA (SRP) : parametres lus par account.getPassword }
  PwSalt1, PwSalt2, PwP, PwB : TBuf;
  PwG : LongInt;
  PwSrpId : TId;
  PwHint : String[64];
  { envoi de fichiers }
  UpBuf : TBuf;                        { photo JPEG ou video MP4 a envoyer }
  UpW, UpH, UpDur10 : LongInt;
  UpRound : Boolean;
  UpCaption : String;
  Progress : LongInt;                  { 0..100, -1 : rien }
  ProgTxt : String[60];
  { photo telechargee }
  DlBuf : TBuf;
  DlMsg : LongInt;
  DlOk : Boolean;
  { sessions des autres centres (fichiers) }
  HomeSes : TSess;
  MediaSes : Array[1..5] Of TSess;
  MediaAuth : Array[1..5] Of Boolean;
  SoundOn : Boolean;
  { noms des champs }
  NmId, NmHash, NmFirst, NmLast, NmUser, NmTitle, NmSelf, NmBot, NmMin, NmDeleted,
  NmBroadcast, NmUsers, NmChats, NmMessages, NmDialogs, NmPeer, NmPeerId, NmFromId,
  NmUserId, NmChatId, NmChannelId, NmTop, NmUnread, NmReadIn, NmDate, NmMessage,
  NmOut : LongInt;
  NmMedia, NmPhoto, NmDocument, NmSizes, NmType, NmFileRef, NmDcId, NmAttrs,
  NmRound, NmFileName, NmVoice, NmAction, NmUpdates, NmUpdate, NmPts, NmQts,
  NmState, NmIState, NmNewMessages, NmOther, NmPhoneHash, NmTimeout, NmNextType,
  NmLength, NmBytes, NmCurAlgo, NmSalt1, NmSalt2, NmG, NmP, NmSrpB, NmSrpId,
  NmHint, NmMime, NmCountry, NmThisDc, NmUserField : LongInt;
  NmDuration, NmW, NmH, NmTitleF, NmPattern : LongInt;

Procedure NmInit;
Begin
  NmReqMsgId := NameIx('req_msg_id'); NmResult := NameIx('result');
  NmErrCode := NameIx('error_code'); NmErrMsg := NameIx('error_message');
  NmNewSalt := NameIx('new_server_salt'); NmServerSalt := NameIx('server_salt');
  NmBadMsgId := NameIx('bad_msg_id'); NmErrorCode2 := NmErrCode;
  NmId := NameIx('id'); NmHash := NameIx('access_hash'); NmFirst := NameIx('first_name');
  NmLast := NameIx('last_name'); NmUser := NameIx('username'); NmTitle := NameIx('title');
  NmSelf := NameIx('self'); NmBot := NameIx('bot'); NmMin := NameIx('min');
  NmDeleted := NameIx('deleted'); NmBroadcast := NameIx('broadcast');
  NmUsers := NameIx('users'); NmChats := NameIx('chats'); NmMessages := NameIx('messages');
  NmDialogs := NameIx('dialogs'); NmPeer := NameIx('peer'); NmPeerId := NameIx('peer_id');
  NmFromId := NameIx('from_id'); NmUserId := NameIx('user_id'); NmChatId := NameIx('chat_id');
  NmChannelId := NameIx('channel_id'); NmTop := NameIx('top_message');
  NmUnread := NameIx('unread_count'); NmReadIn := NameIx('read_inbox_max_id');
  NmDate := NameIx('date'); NmMessage := NameIx('message'); NmOut := NameIx('out');
  NmMedia := NameIx('media'); NmPhoto := NameIx('photo'); NmDocument := NameIx('document');
  NmSizes := NameIx('sizes'); NmType := NameIx('type'); NmFileRef := NameIx('file_reference');
  NmDcId := NameIx('dc_id'); NmAttrs := NameIx('attributes'); NmRound := NameIx('round_message');
  NmFileName := NameIx('file_name'); NmVoice := NameIx('voice'); NmAction := NameIx('action');
  NmUpdates := NameIx('updates'); NmUpdate := NameIx('update'); NmPts := NameIx('pts');
  NmQts := NameIx('qts'); NmState := NameIx('state'); NmIState := NameIx('intermediate_state');
  NmNewMessages := NameIx('new_messages'); NmOther := NameIx('other_updates');
  NmPhoneHash := NameIx('phone_code_hash'); NmTimeout := NameIx('timeout');
  NmNextType := NameIx('next_type'); NmLength := NameIx('length'); NmBytes := NameIx('bytes');
  NmCurAlgo := NameIx('current_algo'); NmSalt1 := NameIx('salt1'); NmSalt2 := NameIx('salt2');
  NmG := NameIx('g'); NmP := NameIx('p'); NmSrpB := NameIx('srp_B'); NmSrpId := NameIx('srp_id');
  NmHint := NameIx('hint'); NmMime := NameIx('mime_type'); NmCountry := NameIx('country');
  NmThisDc := NameIx('this_dc'); NmUserField := NameIx('user'); NmDuration := NameIx('duration');
  NmW := NameIx('w'); NmH := NameIx('h'); NmTitleF := NameIx('title');
  NmPattern := NameIx('pattern');
End;

{ ---- evenements vers la fenetre ---- }

Procedure Ev(K : LongInt);
Begin
  If (MainWnd <> 0) And Not TestMode Then Dummy0 := WinPostMsg(MainWnd, WM_TGEVENT, K, 0);
End;

Procedure SetState(S : LongInt; Const T : String);
Begin
  NState := S; StatTxt := T;
  ProtoLog('[etat] ' + T);
  Ev(EV_STATE);
End;

Procedure SetStat(Const T : String);
Begin
  StatTxt := T;
  Ev(EV_STATE);
End;

Procedure Fail(Const Title, T : String);
Begin
  ErrTitle := Title; ErrText := T;
  ProtoLog('[erreur] ' + Title + ' : ' + T);
  Ev(EV_ERROR);
End;

{ ---- entites (utilisateurs, groupes, canaux) ---- }

Function EntFind(K : LongInt; Var Id : TId) : LongInt;
Var I : LongInt;
Begin
  EntFind := -1;
  For I := 0 To EntN - 1 Do
    If (Ents^[I].Id.Lo = Id.Lo) And (Ents^[I].Id.Hi = Id.Hi) And (Ents^[I].K = K) Then
    Begin
      EntFind := I; Exit;
    End;
End;

{ ajoute ou met a jour une entite d'apres un noeud user, chat, channel }
Function EntPut(N : LongInt) : LongInt;
Var C, K, E : LongInt; Id, H : TId; Nm, Un : String; Mn : Boolean;
Begin
  EntPut := -1;
  If N = 0 Then Exit;
  C := DCons(N);
  If (C = TL_user) Or (C = TL_userEmpty) Then K := EK_USER
  Else If (C = TL_chat) Or (C = TL_chatForbidden) Or (C = TL_chatEmpty) Then K := EK_CHAT
  Else If (C = TL_channel) Or (C = TL_channelForbidden) Then K := EK_CHANNEL
  Else Exit;
  DL(N, NmId, Id);
  DL(N, NmHash, H);
  Mn := DHas(N, NmMin);
  If K = EK_USER Then
  Begin
    Nm := TrimS(DS(N, NmFirst) + ' ' + DS(N, NmLast));
    If DHas(N, NmDeleted) Then Nm := 'Compte supprim'#130;
  End
  Else Nm := DS(N, NmTitle);
  Un := DS(N, NmUser);
  E := EntFind(K, Id);
  If E < 0 Then
  Begin
    If EntN >= MaxEnt Then Exit;
    E := EntN; Inc(EntN);
    FillChar(Ents^[E], SizeOf(TEnt), 0);
    Ents^[E].K := K; Ents^[E].Id := Id;
  End;
  If Not IdZero(H) Then
    If (Not Mn) Or IdZero(Ents^[E].Hash) Then Ents^[E].Hash := H;
  If (Nm <> '') Or (Ents^[E].Name = '') Then Ents^[E].Name := Copy(Nm, 1, 48);
  If Ents^[E].Name = '' Then Ents^[E].Name := '(sans nom)';
  If Un <> '' Then Ents^[E].UName := Copy(Un, 1, 32);
  If DHas(N, NmBot) Then Ents^[E].Bot := True;
  If DHas(N, NmBroadcast) Then Ents^[E].Bcast := True;
  If DHas(N, NmSelf) Then
  Begin
    Ents^[E].Me := True;
    SelfE := E; SelfId := Id;
  End;
  EntPut := E;
End;

{ toutes les entites d'un vecteur (users, chats) }
Procedure EntsOf(V : LongInt);
Var X : LongInt;
Begin
  X := DFirst(V);
  While X <> 0 Do
  Begin
    Dummy0 := EntPut(X);
    X := DNext(X);
  End;
End;

{ entite d'un noeud Peer (peerUser, peerChat, peerChannel) }
Function PeerEnt(P : LongInt) : LongInt;
Var C : LongInt; Id : TId;
Begin
  PeerEnt := -1;
  If P = 0 Then Exit;
  C := DCons(P);
  If C = TL_peerUser Then Begin DL(P, NmUserId, Id); PeerEnt := EntFind(EK_USER, Id); End
  Else If C = TL_peerChat Then Begin DL(P, NmChatId, Id); PeerEnt := EntFind(EK_CHAT, Id); End
  Else If C = TL_peerChannel Then Begin DL(P, NmChannelId, Id); PeerEnt := EntFind(EK_CHANNEL, Id); End;
End;

{ InputPeer de l'entite E }
Procedure WPeer(Var B : TBuf; E : LongInt);
Begin
  If (E < 0) Or (E >= EntN) Then Begin WI(B, TL_inputPeerEmpty); Exit; End;
  If Ents^[E].Me Then WI(B, TL_inputPeerSelf)
  Else If Ents^[E].K = EK_USER Then
  Begin
    WI(B, TL_inputPeerUser); WId(B, Ents^[E].Id); WId(B, Ents^[E].Hash);
  End
  Else If Ents^[E].K = EK_CHAT Then
  Begin
    WI(B, TL_inputPeerChat); WId(B, Ents^[E].Id);
  End
  Else
  Begin
    WI(B, TL_inputPeerChannel); WId(B, Ents^[E].Id); WId(B, Ents^[E].Hash);
  End;
End;

Function EntLabel(E : LongInt) : String;
Begin
  If (E < 0) Or (E >= EntN) Then EntLabel := '?'
  Else If Ents^[E].Me Then EntLabel := 'Moi'
  Else EntLabel := Ents^[E].Name;
End;

{ ---- texte des messages ---- }

{ copie un texte UTF-8 (noeud chaine) dans Txt ; rend la longueur }
Function TxtPut(P : PBytes; N : LongInt; Var Ofs : LongInt) : LongInt;
Var L : LongInt;
Begin
  Ofs := TxtN; TxtPut := 0;
  If (P = Nil) Or (N <= 0) Then Exit;
  If TxtN + N + 16 > TxtMax Then Exit;
  L := Utf8To850(P, N, @Txt^[TxtN], N);
  TxtN := TxtN + L;
  TxtPut := L;
End;

Function TxtPutS(Const S : String; Var Ofs : LongInt) : LongInt;
Var I : LongInt;
Begin
  Ofs := TxtN; TxtPutS := 0;
  If TxtN + Length(S) + 16 > TxtMax Then Exit;
  For I := 1 To Length(S) Do Txt^[TxtN + I - 1] := Ord(S[I]);
  TxtN := TxtN + Length(S);
  TxtPutS := Length(S);
End;

Function TxtStr(Ofs, L : LongInt) : String;
Var S : String; I : LongInt;
Begin
  If L > 255 Then L := 255;
  S[0] := Chr(L);
  For I := 1 To L Do S[I] := Chr(Txt^[Ofs + I - 1]);
  TxtStr := S;
End;

{ une ligne : retours a la ligne remplaces par des espaces }
Function OneLine(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do If S[I] < ' ' Then S[I] := ' ';
  OneLine := S;
End;

{ libelle d'une action de service }
Function ActionText(A : LongInt) : String;
Var C : LongInt;
Begin
  C := DCons(A);
  If C = TL_messageActionChatCreate Then ActionText := 'a cr'#130#130' le groupe'
  Else If C = TL_messageActionChannelCreate Then ActionText := 'a cr'#130#130' le canal'
  Else If C = TL_messageActionChatAddUser Then ActionText := 'a ajout'#130' un membre'
  Else If C = TL_messageActionChatDeleteUser Then ActionText := 'a quitt'#130' le groupe'
  Else If C = TL_messageActionChatJoinedByLink Then ActionText := 'a rejoint le groupe par un lien'
  Else If C = TL_messageActionPinMessage Then ActionText := 'a '#130'pingl'#130' un message'
  Else If C = TL_messageActionChatEditTitle Then ActionText := 'a chang'#130' le nom : ' + DS(A, NmTitleF)
  Else If C = TL_messageActionPhoneCall Then ActionText := 'Appel t'#130'l'#130'phonique'
  Else ActionText := 'Message de service';
End;

{ media d'un message : genre, libelle, emplacement de la photo }
Procedure MediaOf(M : LongInt; Var R : TMsg);
Var Md, C, Ph, X, A, Sz, Best, BestW, W, Doc, I : LongInt; T : String;
Begin
  R.MK := MK_NONE; R.MInfo := '';
  Md := DF(M, NmMedia);
  If Md = 0 Then Exit;
  C := DCons(Md);
  If C = TL_messageMediaEmpty Then Exit;
  If C = TL_messageMediaPhoto Then
  Begin
    R.MK := MK_PHOTO; R.MInfo := 'Photo';
    Ph := DF(Md, NmPhoto);
    If DCons(Ph) = TL_photo Then
    Begin
      DL(Ph, NmId, R.PhId); DL(Ph, NmHash, R.PhHash);
      R.PhDc := DI(Ph, NmDcId);
      X := DF(Ph, NmFileRef);
      R.PhRefN := 0;
      If (X <> 0) And (Nd^[X].V2 > 0) And (Nd^[X].V2 < 256) And (TxtN + Nd^[X].V2 < TxtMax) Then
      Begin
        R.PhRef := TxtN;
        Move(PBytes(Nd^[X].V)^, Txt^[TxtN], Nd^[X].V2);
        TxtN := TxtN + Nd^[X].V2;
        R.PhRefN := Nd^[X].V2;
      End;
      { la plus grande image ordinaire (pas progressive) d'au plus 800 points }
      Best := 0; BestW := 0;
      Sz := DFirst(DF(Ph, NmSizes));
      While Sz <> 0 Do
      Begin
        If DCons(Sz) = TL_photoSize Then
        Begin
          W := DI(Sz, NmW);
          If (W <= 800) And (W > BestW) Then Begin Best := Sz; BestW := W; End;
          If Best = 0 Then Begin Best := Sz; BestW := W; End;
        End;
        Sz := DNext(Sz);
      End;
      R.PhType := '';
      If Best <> 0 Then
      Begin
        R.PhType := Copy(DS(Best, NmType), 1, 3);
        R.MInfo := 'Photo ' + IStr(DI(Best, NmW)) + ' x ' + IStr(DI(Best, NmH));
      End;
    End
    Else R.MK := MK_OTHER;
  End
  Else If C = TL_messageMediaDocument Then
  Begin
    R.MK := MK_DOC; R.MInfo := 'Fichier';
    Doc := DF(Md, NmDocument);
    If DCons(Doc) = TL_document Then
    Begin
      T := DS(Doc, NmMime);
      If Copy(T, 1, 6) = 'video/' Then Begin R.MK := MK_VIDEO; R.MInfo := 'Vid'#130'o'; End
      Else If Copy(T, 1, 6) = 'audio/' Then Begin R.MK := MK_VOICE; R.MInfo := 'Audio'; End
      Else If Copy(T, 1, 6) = 'image/' Then Begin R.MK := MK_DOC; R.MInfo := 'Image'; End;
      A := DFirst(DF(Doc, NmAttrs));
      While A <> 0 Do
      Begin
        C := DCons(A);
        If C = TL_documentAttributeVideo Then
        Begin
          If DHas(A, NmRound) Then Begin R.MK := MK_ROUND; R.MInfo := 'Message vid'#130'o'; End
          Else Begin R.MK := MK_VIDEO; R.MInfo := 'Vid'#130'o'; End;
          I := DI(A, NmW);
          If I > 0 Then R.MInfo := R.MInfo + ' ' + IStr(I) + ' x ' + IStr(DI(A, NmH));
        End
        Else If C = TL_documentAttributeAudio Then
        Begin
          If DHas(A, NmVoice) Then Begin R.MK := MK_VOICE; R.MInfo := 'Message vocal'; End;
        End
        Else If C = TL_documentAttributeSticker Then
        Begin
          R.MK := MK_STICKER; R.MInfo := 'Autocollant';
        End
        Else If C = TL_documentAttributeAnimated Then
        Begin
          R.MK := MK_VIDEO; R.MInfo := 'Animation';
        End
        Else If (C = TL_documentAttributeFilename) And (R.MK = MK_DOC) Then
          R.MInfo := 'Fichier ' + Copy(DS(A, NmFileName), 1, 38);
        A := DNext(A);
      End;
    End;
  End
  Else If (C = TL_messageMediaGeo) Or (C = TL_messageMediaGeoLive) Or (C = TL_messageMediaVenue) Then
  Begin
    R.MK := MK_OTHER; R.MInfo := 'Position';
  End
  Else If C = TL_messageMediaContact Then Begin R.MK := MK_OTHER; R.MInfo := 'Contact'; End
  Else If C = TL_messageMediaWebPage Then Begin R.MK := MK_NONE; R.MInfo := ''; End
  Else If C = TL_messageMediaPoll Then Begin R.MK := MK_OTHER; R.MInfo := 'Sondage'; End
  Else If C = TL_messageMediaDice Then Begin R.MK := MK_OTHER; R.MInfo := 'D'#130; End
  Else If C = TL_messageMediaStory Then Begin R.MK := MK_OTHER; R.MInfo := 'Story'; End
  Else Begin R.MK := MK_OTHER; R.MInfo := 'Contenu'; End;
End;

{ resume d'un message pour la liste des conversations }
Function Summary(Var R : TMsg) : String;
Var S : String;
Begin
  S := OneLine(TxtStr(R.TOfs, R.TLen));
  If R.MInfo <> '' Then
  Begin
    If S <> '' Then S := '[' + R.MInfo + '] ' + S Else S := '[' + R.MInfo + ']';
  End;
  If R.Out Then S := 'Vous : ' + S;
  Summary := Copy(S, 1, 72);
End;

Function DlgOfEnt(E : LongInt) : LongInt;
Var I : LongInt;
Begin
  DlgOfEnt := -1;
  If E < 0 Then Exit;
  For I := 0 To DlgN - 1 Do
    If Dlgs[I].E = E Then Begin DlgOfEnt := I; Exit; End;
End;

{ fait remonter la conversation I en tete (ordre des dates) }
Procedure DlgToTop(I : LongInt);
Var T : TDlg; K : LongInt;
Begin
  If I <= 0 Then Exit;
  T := Dlgs[I];
  For K := I DownTo 1 Do Dlgs[K] := Dlgs[K - 1];
  Dlgs[0] := T;
  If CurDlg = I Then CurDlg := 0
  Else If (CurDlg >= 0) And (CurDlg < I) Then Inc(CurDlg);
End;

Function MsgFind(Id : LongInt) : LongInt;
Var I : LongInt;
Begin
  MsgFind := -1;
  For I := MsgN - 1 DownTo 0 Do
    If Msgs^[I].Id = Id Then Begin MsgFind := I; Exit; End;
End;

{ place libre pour un message : les plus anciens partent si besoin, et le
  texte est recompacte quand Txt est plein }
Procedure MsgRoom;
Var I, K, O, L : LongInt; Nt : PBytes; Keep : LongInt;
Begin
  If (MsgN < MaxMsg) And (TxtN < TxtMax - 8000) Then Exit;
  Keep := MaxMsg Div 2;
  If Keep > MsgN Then Keep := MsgN;
  K := MsgN - Keep;
  For I := 0 To Keep - 1 Do Msgs^[I] := Msgs^[I + K];
  MsgN := Keep;
  { recompacter le texte }
  Nt := Nil;
  If DosAllocMem(LongInt(@Nt), TxtMax, $13) <> 0 Then Exit;
  O := 0;
  For I := 0 To MsgN - 1 Do
  Begin
    L := Msgs^[I].TLen;
    Move(Txt^[Msgs^[I].TOfs], Nt^[O], L);
    Msgs^[I].TOfs := O; O := O + L;
    L := Msgs^[I].PhRefN;
    If L > 0 Then
    Begin
      Move(Txt^[Msgs^[I].PhRef], Nt^[O], L);
      Msgs^[I].PhRef := O; O := O + L;
    End;
  End;
  Dummy0 := DosFreeMem(LongInt(Txt));
  Txt := Nt; TxtN := O;
  HistMore := True;
End;

{ lit un noeud message dans R ; faux si ce n'est pas un message }
Function MsgRead(M : LongInt; Var R : TMsg) : Boolean;
Var C, X : LongInt;
Begin
  MsgRead := False;
  C := DCons(M);
  If (C <> TL_message) And (C <> TL_messageService) Then Exit;
  FillChar(R, SizeOf(TMsg), 0);
  R.Id := DI(M, NmId); R.Date := DI(M, NmDate);
  R.Out := DHas(M, NmOut);
  R.From := PeerEnt(DF(M, NmFromId));
  If R.From < 0 Then
  Begin
    If R.Out Then R.From := SelfE Else R.From := PeerEnt(DF(M, NmPeerId));
  End;
  If C = TL_message Then
  Begin
    X := DF(M, NmMessage);
    If X <> 0 Then R.TLen := TxtPut(PBytes(Nd^[X].V), Nd^[X].V2, R.TOfs);
    MediaOf(M, R);
  End
  Else
  Begin
    R.MK := MK_SERVICE;
    R.TLen := TxtPutS(ActionText(DF(M, NmAction)), R.TOfs);
  End;
  MsgRead := True;
End;

{ ajoute R a la conversation ouverte (en ordre des identifiants) }
Procedure MsgAdd(Var R : TMsg);
Var I, K : LongInt;
Begin
  If MsgFind(R.Id) >= 0 Then Exit;
  MsgRoom;
  I := MsgN;
  While (I > 0) And (Msgs^[I - 1].Id > R.Id) And (Msgs^[I - 1].Id <> 0) Do Dec(I);
  For K := MsgN DownTo I + 1 Do Msgs^[K] := Msgs^[K - 1];
  Msgs^[I] := R;
  Inc(MsgN);
End;

{ un nouveau message (mise a jour) : liste des conversations et
  conversation ouverte }
Procedure NewMessage(M : LongInt);
Var R : TMsg; E, D, C : LongInt; Id : TId; Known : Boolean;
Begin
  C := DCons(M);
  If (C <> TL_message) And (C <> TL_messageService) Then Exit;
  E := PeerEnt(DF(M, NmPeerId));
  If E < 0 Then Begin NeedDialogs := True; Exit; End;
  D := DlgOfEnt(E);
  If D < 0 Then
  Begin
    If DlgN >= MaxDlg Then Exit;
    D := DlgN; Inc(DlgN);
    FillChar(Dlgs[D], SizeOf(TDlg), 0);
    Dlgs[D].E := E;
  End;
  If (CurDlg = D) Then
  Begin
    If Not MsgRead(M, R) Then Exit;
    Known := MsgFind(R.Id) >= 0;
    MsgAdd(R);
    If Not Known Then Ev(EV_HISTORY);
    NeedRead := Not R.Out;
  End
  Else
  Begin
    { texte provisoire (pour le resume seulement) }
    If Not MsgRead(M, R) Then Exit;
    Known := False;
  End;
  If R.Id > Dlgs[D].Top Then
  Begin
    Dlgs[D].Top := R.Id; Dlgs[D].Date := R.Date;
    Dlgs[D].Last := Summary(R);
    If (Not R.Out) And (CurDlg <> D) Then
    Begin
      Inc(Dlgs[D].Unread);
      Ev(EV_NEWMSG);
    End;
    DlgToTop(D);
    Ev(EV_DIALOGS);
  End;
  { le texte provisoire n'est garde que dans la conversation ouverte }
  If (CurDlg < 0) Or (Dlgs[CurDlg].E <> E) Then TxtN := R.TOfs;
End;

{ message court (updateShortMessage / updateShortChatMessage) }
Procedure ShortMessage(N : LongInt; Chat : Boolean);
Var R : TMsg; E, D, X : LongInt; Id : TId;
Begin
  If Chat Then Begin DL(N, NmChatId, Id); E := EntFind(EK_CHAT, Id); End
  Else Begin DL(N, NmUserId, Id); E := EntFind(EK_USER, Id); End;
  If E < 0 Then Begin NeedDiff := True; Exit; End;
  D := DlgOfEnt(E);
  If D < 0 Then Begin NeedDialogs := True; Exit; End;
  FillChar(R, SizeOf(TMsg), 0);
  R.Id := DI(N, NmId); R.Date := DI(N, NmDate); R.Out := DHas(N, NmOut);
  If R.Out Then R.From := SelfE
  Else If Chat Then Begin DL(N, NmFromId, Id); R.From := EntFind(EK_USER, Id); End
  Else R.From := E;
  X := DF(N, NmMessage);
  If X <> 0 Then R.TLen := TxtPut(PBytes(Nd^[X].V), Nd^[X].V2, R.TOfs);
  If CurDlg = D Then
  Begin
    If MsgFind(R.Id) < 0 Then Begin MsgAdd(R); Ev(EV_HISTORY); End;
    NeedRead := Not R.Out;
  End;
  If R.Id > Dlgs[D].Top Then
  Begin
    Dlgs[D].Top := R.Id; Dlgs[D].Date := R.Date; Dlgs[D].Last := Summary(R);
    If (Not R.Out) And (CurDlg <> D) Then Begin Inc(Dlgs[D].Unread); Ev(EV_NEWMSG); End;
    DlgToTop(D);
    Ev(EV_DIALOGS);
  End;
  If CurDlg <> D Then TxtN := R.TOfs;
End;

Procedure ProcUpdate(U : LongInt);
Var C : LongInt;
Begin
  C := DCons(U);
  If (C = TL_updateNewMessage) Or (C = TL_updateNewChannelMessage) Then NewMessage(DF(U, NmMessage))
  Else If C = TL_updateChannelTooLong Then NeedDialogs := True;
End;

{ objet Updates (resultat d'un envoi ou mise a jour poussee) }
Procedure ProcUpdates(N : LongInt);
Var C, X : LongInt;
Begin
  If N = 0 Then Exit;
  C := DCons(N);
  If (C = TL_updates) Or (C = TL_updatesCombined) Then
  Begin
    EntsOf(DF(N, NmUsers)); EntsOf(DF(N, NmChats));
    X := DFirst(DF(N, NmUpdates));
    While X <> 0 Do Begin ProcUpdate(X); X := DNext(X); End;
  End
  Else If C = TL_updateShort Then ProcUpdate(DF(N, NmUpdate))
  Else If C = TL_updateShortMessage Then ShortMessage(N, False)
  Else If C = TL_updateShortChatMessage Then ShortMessage(N, True)
  Else If C = TL_updatesTooLong Then NeedDiff := True;
End;

{ appelee par MtHandle pour les mises a jour poussees par le serveur }
Procedure UpdatesArrived(N : LongInt);
Begin
  UpdHook := True;
  If LoggedIn Then ProcUpdates(N);
  NeedDiff := True;
End;

{ ==================================================================== }
{ Fichier de session (cle d'autorisation, centre, compte)               }
{ ==================================================================== }

Const
  SesDir = 'C:\TELEGRAM';

Function SesFile : String;
Begin
  If OptTest Then SesFile := SesDir + '\SESSTEST.DAT' Else SesFile := SesDir + '\SESSION.DAT';
End;

Function FileExists(Const P : String) : Boolean;
Var F : File;
Begin
  Assign(F, P);
  Reset(F, 1);
  If IOResult = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then;
    FileExists := True;
  End
  Else FileExists := False;
End;

Procedure MakeDir(Const D : String);
Begin
  Dummy0 := DosCreateDir(Z(D), 0);
End;

Procedure SaveSession;
Var F : File; B : Array[0..399] Of Byte; Got : LongInt;
Begin
  FillChar(B, SizeOf(B), 0);
  B[0] := Ord('T'); B[1] := Ord('G'); B[2] := Ord('S'); B[3] := Ord('1');
  S32L(@B, 4, Ses.Dc);
  If Ses.HasKey Then B[8] := 1;
  If LoggedIn Then B[9] := 1;
  Move(Ses.Key, B[16], 256);
  Move(Ses.KeyId, B[272], 8);
  Move(Ses.Salt, B[280], 8);
  S32L(@B, 288, SelfId.Lo); S32L(@B, 292, SelfId.Hi);
  S32L(@B, 296, TOff);
  S32L(@B, 300, UPts); S32L(@B, 304, UQts); S32L(@B, 308, UDate);
  If HaveUState Then B[10] := 1;
  MakeDir(SesDir);
  Assign(F, SesFile);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  BlockWrite(F, B, 320, Got);
  Close(F);
  If IOResult <> 0 Then;
  FillChar(B, SizeOf(B), 0);
End;

Function LoadSession : Boolean;
Var F : File; B : Array[0..399] Of Byte; Got : LongInt;
Begin
  LoadSession := False;
  Assign(F, SesFile);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  Got := 0;
  BlockRead(F, B, 320, Got);
  Close(F);
  If IOResult <> 0 Then;
  If (Got < 320) Or (B[0] <> Ord('T')) Or (B[1] <> Ord('G')) Or (B[2] <> Ord('S')) Or (B[3] <> Ord('1')) Then Exit;
  SesNew(G32L(@B, 4));
  If (Ses.Dc < 1) Or (Ses.Dc > 5) Then Ses.Dc := 2;
  Ses.HasKey := B[8] = 1;
  LoggedIn := B[9] = 1;
  Move(B[16], Ses.Key, 256);
  Move(B[272], Ses.KeyId, 8);
  Move(B[280], Ses.Salt, 8);
  SelfId.Lo := G32L(@B, 288); SelfId.Hi := G32L(@B, 292);
  TOff := G32L(@B, 296);
  UPts := G32L(@B, 300); UQts := G32L(@B, 304); UDate := G32L(@B, 308);
  HaveUState := B[10] = 1;
  FillChar(B, SizeOf(B), 0);
  LoadSession := True;
End;

Procedure DropSession;
Begin
  Dummy0 := DosDelete(Z(SesFile));
  Ses.HasKey := False; LoggedIn := False; HaveUState := False;
  FillChar(Ses.Key, 256, 0);
End;

{ ==================================================================== }
{ Appels (transport automatique, cle, centre de donnees)                }
{ ==================================================================== }

Function TrName(M : LongInt) : String;
Begin
  If M = TR_TCP Then TrName := 'TCP' Else TrName := 'HTTPS';
End;

{ cle d'autorisation du centre courant ; en mode automatique, l'autre
  transport est essaye si le premier ne passe pas }
Function EnsureKey : Boolean;
Var Ok : Boolean;
Begin
  EnsureKey := True;
  If Ses.HasKey Then Exit;
  SetStat('Cr'#130'ation de la cl'#130' (centre ' + IStr(Ses.Dc) + ', ' + TrName(TrMode) + ')...');
  Ok := CreateAuthKey;
  If (Not Ok) And (OptTrans = TR_AUTO) And (Not AutoFixed) And Not NetStop Then
  Begin
    ProtoLog('Echec en ' + TrName(TrMode) + ' (' + NetErr + ') : essai en ' + TrName(3 - TrMode));
    TrMode := 3 - TrMode;
    SetStat('Cr'#130'ation de la cl'#130' (centre ' + IStr(Ses.Dc) + ', ' + TrName(TrMode) + ')...');
    Ok := CreateAuthKey;
  End;
  If Ok Then
  Begin
    AutoFixed := True;
    SaveSession;
  End;
  EnsureKey := Ok;
End;

Function Call(Var Req : TBuf) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If EnsureKey Then
  Begin
    R := RpcCall(Req);
    If (R = -1) And (OptTrans = TR_AUTO) And (Not AutoFixed) And Not NetStop Then
    Begin
      ProtoLog('Echec en ' + TrName(TrMode) + ' : essai en ' + TrName(3 - TrMode));
      TrMode := 3 - TrMode;
      R := RpcCall(Req);
    End;
    If R <> -1 Then AutoFixed := True;
  End;
  If (R = 420) And (Copy(RpcMsg, 1, 11) = 'FLOOD_WAIT_') Then
    RpcMsg := 'Trop de demandes : attendre ' + Copy(RpcMsg, 12, 8) + ' s';
  Call := R;
End;

{ change de centre de donnees (..._MIGRATE_X) : nouvelle cle }
Procedure SwitchDc(Dc : LongInt);
Begin
  ProtoLog('Changement de centre : ' + IStr(Ses.Dc) + ' -> ' + IStr(Dc));
  CnClose;
  SesNew(Dc);
  Ses.HasKey := False;
  SaveSession;
End;

Function ErrMsgOf(R : LongInt) : String;
Begin
  If R = -1 Then ErrMsgOf := 'R'#130'seau : ' + NetErr
  Else ErrMsgOf := 'Erreur ' + IStr(R) + ' : ' + RpcMsg;
End;

{ erreur d'appel : session perdue ? }
Procedure CallFailed(Const Title : String; R : LongInt);
Begin
  If (R = 401) And ((Pos('AUTH_KEY', RpcMsg) > 0) Or (Pos('SESSION_REVOKED', RpcMsg) > 0) Or
     (Pos('USER_DEACTIVATED', RpcMsg) > 0)) Then
  Begin
    LoggedIn := False;
    If Pos('UNREGISTERED', RpcMsg) = 0 Then DropSession;
    SaveSession;
    SetState(ST_PHONE, 'Session ferm'#130'e : reconnectez-vous');
    Fail(Title, 'La session n''est plus valable (' + RpcMsg + ') : reconnectez-vous (Fichier, Connexion).');
    Exit;
  End;
  Fail(Title, ErrMsgOf(R));
End;

{ ==================================================================== }
{ Connexion au compte                                                   }
{ ==================================================================== }

Procedure GetUState; Forward;
Procedure LoadDialogs; Forward;

Procedure SignedIn(Auth : LongInt);
Var U : LongInt;
Begin
  U := DF(Auth, NmUserField);
  SelfE := EntPut(U);
  If SelfE >= 0 Then Ents^[SelfE].Me := True;
  LoggedIn := True;
  SaveSession;
  ProtoLog('Connect'#130' : ' + EntLabel(SelfE));
  SetState(ST_READY, 'Connect'#130' (' + EntLabel(SelfE) + ')');
  GetUState;
  LoadDialogs;
End;

Procedure OpStart;
Var Req : TBuf; R : LongInt;
Begin
  BufInit(Req);
  SetState(ST_CONNECT, 'Connexion...');
  If (ApiId = 0) Or (ApiHash = '') Then
  Begin
    SetState(ST_OFF, 'api_id et api_hash manquants (Options, Param'#138'tres)');
    Fail('Param'#138'tres', 'Il faut d''abord l''api_id et l''api_hash de votre application Telegram ' +
      '(https://my.telegram.org, API development tools) : Options, Param'#138'tres de connexion.');
    Exit;
  End;
  If Not LoadSession Then
  Begin
    SesNew(2);
    Ses.HasKey := False; LoggedIn := False;
  End;
  If OptTrans = TR_AUTO Then TrMode := TR_TCP Else TrMode := OptTrans;
  AutoFixed := OptTrans <> TR_AUTO;
  If LoggedIn Then
  Begin
    { compte deja connecte : verifier la session }
    Req.N := 0;
    WI(Req, TL_users_getUsers); WI(Req, TL_VECTOR); WI(Req, 1); WI(Req, TL_inputUserSelf);
    R := Call(Req);
    If R = 0 Then
    Begin
      SelfE := EntPut(DFirst(RpcRes));
      If SelfE >= 0 Then Ents^[SelfE].Me := True;
      SetState(ST_READY, 'Connect'#130' (' + EntLabel(SelfE) + ')');
      If Not HaveUState Then GetUState;
      LoadDialogs;
      BufFree(Req);
      Exit;
    End;
    If R = -1 Then
    Begin
      SetState(ST_OFF, 'Hors ligne : ' + NetErr);
      Fail('Connexion', ErrMsgOf(R));
      BufFree(Req); Exit;
    End;
    CallFailed('Connexion', R);
    BufFree(Req);
    Exit;
  End;
  If Not EnsureKey Then
  Begin
    SetState(ST_OFF, 'Hors ligne : ' + NetErr);
    Fail('Connexion', 'Les serveurs de Telegram ne r'#130'pondent pas (' + NetErr + ').');
    BufFree(Req); Exit;
  End;
  SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
  BufFree(Req);
End;

Function CodeTypeName(T : LongInt) : String;
Var C : LongInt;
Begin
  C := DCons(T);
  If C = TL_auth_sentCodeTypeApp Then CodeTypeName := 'dans l''application Telegram d''un autre appareil'
  Else If C = TL_auth_sentCodeTypeSms Then CodeTypeName := 'par SMS'
  Else If C = TL_auth_sentCodeTypeCall Then CodeTypeName := 'par un appel t'#130'l'#130'phonique'
  Else If C = TL_auth_sentCodeTypeFlashCall Then CodeTypeName := 'par un appel manqu'#130
  Else If C = TL_auth_sentCodeTypeEmailCode Then CodeTypeName := 'par courriel (' + DS(T, NmPattern) + ')'
  Else If C = TL_auth_sentCodeTypeFragmentSms Then CodeTypeName := 'par SMS (Fragment)'
  Else If C = TL_auth_sentCodeTypeFirebaseSms Then CodeTypeName := 'par SMS'
  Else CodeTypeName := 'par un moyen que ce programme ne conna'#140't pas';
End;

Procedure OpPhone(Const Ph : String);
Var Req : TBuf; R, Try_, Dc, N : LongInt; S : String;
Begin
  BufInit(Req);
  Phone := '';
  For N := 1 To Length(Ph) Do
    If Ph[N] In ['0'..'9'] Then Phone := Phone + Ph[N];
  SetState(ST_CONNECT, 'Envoi du code au +' + Phone + '...');
  For Try_ := 1 To 3 Do
  Begin
    Req.N := 0;
    WI(Req, TL_auth_sendCode); WA(Req, Phone); WI(Req, ApiId); WA(Req, ApiHash);
    WI(Req, TL_codeSettings); WI(Req, 0);
    R := Call(Req);
    Dc := MigrateDc;
    If Dc = 0 Then Break;
    SwitchDc(Dc);
  End;
  If R = 0 Then
  Begin
    If DCons(RpcRes) = TL_auth_sentCodeSuccess Then
    Begin
      SignedIn(DF(RpcRes, NameIx('authorization')));
      BufFree(Req); Exit;
    End;
    PhoneHash := DS(RpcRes, NmPhoneHash);
    S := 'Le code de connexion a '#130't'#130' envoy'#130' ' + CodeTypeName(DF(RpcRes, NmType)) + '.';
    InfoText := S;
    SetState(ST_CODE, 'Code de connexion attendu');
  End
  Else
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    If RpcMsg = 'API_ID_INVALID' Then
      Fail('Connexion', 'Telegram refuse l''api_id ou l''api_hash (API_ID_INVALID) : v'#130'rifiez-les ' +
        'dans Options, Param'#138'tres de connexion (https://my.telegram.org).')
    Else If RpcMsg = 'PHONE_NUMBER_INVALID' Then
      Fail('Connexion', 'Num'#130'ro de t'#130'l'#130'phone invalide : indiquez-le au format international ' +
        '(ex. +33 6 12 34 56 78 ou +1 514 555 0123).')
    Else If RpcMsg = 'PHONE_NUMBER_BANNED' Then
      Fail('Connexion', 'Ce num'#130'ro est banni par Telegram (PHONE_NUMBER_BANNED).')
    Else Fail('Connexion', ErrMsgOf(R));
  End;
  BufFree(Req);
End;

Procedure GetPassword;
Var Req : TBuf; R, A, X : LongInt;
Begin
  BufInit(Req);
  WI(Req, TL_account_getPassword);
  R := Call(Req);
  If R <> 0 Then
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    Fail('Mot de passe', ErrMsgOf(R));
    BufFree(Req); Exit;
  End;
  A := DF(RpcRes, NmCurAlgo);
  If DCons(A) <> TL_passwordKdfAlgoSHA256SHA256PBKDF2HMACSHA512iter100000SHA256ModPow Then
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    Fail('Mot de passe', 'Algorithme du mot de passe inconnu de ce programme.');
    BufFree(Req); Exit;
  End;
  PwSalt1.N := 0; X := DF(A, NmSalt1); BufAdd(PwSalt1, PBytes(Nd^[X].V), Nd^[X].V2);
  PwSalt2.N := 0; X := DF(A, NmSalt2); BufAdd(PwSalt2, PBytes(Nd^[X].V), Nd^[X].V2);
  PwP.N := 0; X := DF(A, NmP); BufAdd(PwP, PBytes(Nd^[X].V), Nd^[X].V2);
  PwB.N := 0; X := DF(RpcRes, NmSrpB); BufAdd(PwB, PBytes(Nd^[X].V), Nd^[X].V2);
  PwG := DI(A, NmG);
  DL(RpcRes, NmSrpId, PwSrpId);
  PwHint := DS(RpcRes, NmHint);
  InfoText := 'Ce compte est prot'#130'g'#130' par un mot de passe (validation en deux '#130'tapes).';
  If PwHint <> '' Then InfoText := InfoText + ' Indice : ' + PwHint;
  SetState(ST_PASS, 'Mot de passe attendu');
  BufFree(Req);
End;

Procedure OpCode(Const Code : String);
Var Req : TBuf; R : LongInt;
Begin
  BufInit(Req);
  SetState(ST_CONNECT, 'V'#130'rification du code...');
  WI(Req, TL_auth_signIn); WI(Req, 1); WA(Req, Phone); WA(Req, PhoneHash); WA(Req, TrimS(Code));
  R := Call(Req);
  If R = 0 Then
  Begin
    If DCons(RpcRes) = TL_auth_authorizationSignUpRequired Then
    Begin
      SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
      Fail('Connexion', 'Ce num'#130'ro n''a pas encore de compte Telegram : cr'#130'ez-le d''abord avec ' +
        'l''application Telegram d''un t'#130'l'#130'phone, puis connectez-vous ici.');
    End
    Else SignedIn(RpcRes);
  End
  Else If RpcMsg = 'SESSION_PASSWORD_NEEDED' Then GetPassword
  Else If (RpcMsg = 'PHONE_CODE_INVALID') Or (RpcMsg = 'PHONE_CODE_EMPTY') Then
  Begin
    SetState(ST_CODE, 'Code de connexion attendu');
    Fail('Connexion', 'Code invalide : recommencez.');
  End
  Else
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    If RpcMsg = 'PHONE_CODE_EXPIRED' Then Fail('Connexion', 'Le code a expir'#130' : demandez-en un autre.')
    Else Fail('Connexion', ErrMsgOf(R));
  End;
  BufFree(Req);
End;

{ ---- SRP (mot de passe du compte, validation en deux etapes) ---- }

{ SHA256(Salt + Data + Salt) }
Procedure SaltHash(D : PBytes; DN : LongInt; Var Salt : TBuf; Var Out_ : TB32);
Var C : TSha2;
Begin
  Sha2Init(C);
  Sha2Upd(C, Salt.P, Salt.N); Sha2Upd(C, D, DN); Sha2Upd(C, Salt.P, Salt.N);
  Sha2Final(C, Out_);
End;

Var SrpWhy : LongInt;                  { motif d'un echec de SrpCompute }

{ calcule A (256 octets) et M1 (32 octets) ; ARnd : a (256 octets) }
Function SrpCompute(Const Pw : String; ARnd : PBytes; A, M1 : PBytes) : Boolean;
Var PwTxt : TBuf; I, K : LongInt; E : Array[0..3] Of Byte;
    H1, H2, X32, Hp, Hg, Hs1, Hs2, Ka, U32, K32 : TB32; Dk : TB64;
    Bp, Bg, Bx, Bv, Bk, Bkv, Bt, Bb, Ba, Bu, Bga, Be, Bs, Bt2 : TBig; Mc : TMont;
    Gp, Bpad, Sp : Array[0..255] Of Byte; C : TSha2;
Begin
  SrpCompute := False;
  SrpWhy := 1;
  If (PwP.N <> 256) Or (PwB.N = 0) Or (PwB.N > 256) Then Exit;
  SrpWhy := 2;
  BufInit(PwTxt);
  For I := 1 To Length(Pw) Do
  Begin
    K := EncodeCh(Ord(Pw[I]), @E);
    BufAdd(PwTxt, @E, K);
  End;
  If PwTxt.P = Nil Then BufAdd(PwTxt, @E, 0);
  { x = SH(PBKDF2(SH(SH(pw, s1), s2), s1, 100000), s2) }
  SaltHash(PwTxt.P, PwTxt.N, PwSalt1, H1);
  SaltHash(@H1, 32, PwSalt2, H2);
  If Not Pbkdf2Sha512(@H2, 32, PwSalt1.P, PwSalt1.N, 100000, Dk) Then Begin BufFree(PwTxt); Exit; End;
  SaltHash(@Dk, 64, PwSalt2, X32);
  BufFree(PwTxt);
  SrpWhy := 3;
  BigFromBytes(Bp, PwP.P, 256);
  BigSetInt(Bg, PwG);
  FillChar(Gp, 256, 0); S32B(@Gp, 252, PwG);
  FillChar(Bpad, 256, 0); Move(PwB.P^, Bpad[256 - PwB.N], PwB.N);
  BigFromBytes(Bb, @Bpad, 256);
  If (Bb.N = 0) Or (BigCmp(Bb, Bp) >= 0) Then Exit;
  SrpWhy := 0;
  MontInit(Mc, Bp);
  { k = H(p | g) }
  Sha2Init(C); Sha2Upd(C, PwP.P, 256); Sha2Upd(C, @Gp, 256); Sha2Final(C, K32);
  BigFromBytes(Bk, @K32, 32);
  { g_a = g^a mod p }
  BigFromBytes(Ba, ARnd, 256);
  BigMod(Ba, Bp);
  ModExp(Mc, Bg, Ba, Bga);
  BigToBytes(Bga, A, 256);
  { u = H(g_a | g_b) }
  Sha2Init(C); Sha2Upd(C, A, 256); Sha2Upd(C, @Bpad, 256); Sha2Final(C, U32);
  BigFromBytes(Bu, @U32, 32);
  { v = g^x mod p ; k_v = k * v mod p }
  BigFromBytes(Bx, @X32, 32);
  ModExp(Mc, Bg, Bx, Bv);
  BigMul(Bk, Bv, Bkv);
  BigMod(Bkv, Bp);
  { t = (g_b - k_v) mod p }
  Bt := Bb;
  If BigCmp(Bt, Bkv) < 0 Then BigAddIn(Bt, Bp);
  BigSubIn(Bt, Bkv);
  BigMod(Bt, Bp);
  { s_a = t^(a + u * x) mod p }
  BigMul(Bu, Bx, Be);
  BigAddIn(Be, Ba);
  ModExp(Mc, Bt, Be, Bs);
  BigToBytes(Bs, @Sp, 256);
  Sha256(@Sp, 256, Ka);
  { M1 = H(H(p) xor H(g) | H(s1) | H(s2) | g_a | g_b | k_a) }
  Sha256(PwP.P, 256, Hp);
  Sha256(@Gp, 256, Hg);
  For I := 0 To 31 Do Hp[I] := Hp[I] Xor Hg[I];
  Sha256(PwSalt1.P, PwSalt1.N, Hs1);
  Sha256(PwSalt2.P, PwSalt2.N, Hs2);
  Sha2Init(C);
  Sha2Upd(C, @Hp, 32); Sha2Upd(C, @Hs1, 32); Sha2Upd(C, @Hs2, 32);
  Sha2Upd(C, A, 256); Sha2Upd(C, @Bpad, 256); Sha2Upd(C, @Ka, 32);
  Sha2Final(C, H1);
  Move(H1, M1^, 32);
  FillChar(X32, 32, 0); FillChar(Dk, 64, 0); FillChar(Sp, 256, 0);
  SrpCompute := True;
End;

Procedure OpPass(Const Pw : String);
Var Req : TBuf; R : LongInt; Ar, A : Array[0..255] Of Byte; M1 : TB32;
Begin
  BufInit(Req);
  SetState(ST_CONNECT, 'V'#130'rification du mot de passe (calcul SRP)...');
  RndFill(@Ar, 256);
  If Not SrpCompute(Pw, @Ar, @A, @M1) Then
  Begin
    SetState(ST_PASS, 'Mot de passe attendu');
    Fail('Mot de passe', 'Param'#138'tres du mot de passe invalides.');
    BufFree(Req); Exit;
  End;
  FillChar(Ar, 256, 0);
  WI(Req, TL_auth_checkPassword); WI(Req, TL_inputCheckPasswordSRP); WId(Req, PwSrpId);
  WRaw(Req, @A, 256); WRaw(Req, @M1, 32);
  R := Call(Req);
  If R = 0 Then SignedIn(RpcRes)
  Else If RpcMsg = 'PASSWORD_HASH_INVALID' Then
  Begin
    SetState(ST_PASS, 'Mot de passe attendu');
    Fail('Mot de passe', 'Mot de passe incorrect.');
  End
  Else If RpcMsg = 'SRP_ID_INVALID' Then GetPassword
  Else
  Begin
    SetState(ST_PASS, 'Mot de passe attendu');
    Fail('Mot de passe', ErrMsgOf(R));
  End;
  BufFree(Req);
End;

Procedure OpLogout;
Var Req : TBuf; R : LongInt;
Begin
  BufInit(Req);
  If LoggedIn Then
  Begin
    SetStat('D'#130'connexion du compte...');
    WI(Req, TL_auth_logOut);
    R := Call(Req);
  End;
  DropSession;
  CnClose;
  DlgN := 0; MsgN := 0; TxtN := 0; CurDlg := -1; EntN := 0; SelfE := -1;
  Ev(EV_DIALOGS); Ev(EV_HISTORY);
  SetState(ST_PHONE, 'D'#130'connect'#130' : num'#130'ro de t'#130'l'#130'phone attendu');
  BufFree(Req);
End;

{ ==================================================================== }
{ Conversations, historique, envoi                                     }
{ ==================================================================== }

Procedure GetUState;
Var Req : TBuf; R : LongInt;
Begin
  BufInit(Req);
  WI(Req, TL_updates_getState);
  R := Call(Req);
  If R = 0 Then
  Begin
    UPts := DI(RpcRes, NmPts); UQts := DI(RpcRes, NmQts); UDate := DI(RpcRes, NmDate);
    HaveUState := True;
    SaveSession;
  End;
  BufFree(Req);
End;

Procedure LoadDialogs;
Var Req : TBuf; R, X, M, E, D, Top, I : LongInt; Mr : TMsg; OldE, T0 : LongInt;
Begin
  BufInit(Req);
  SetStat('Lecture des conversations...');
  WI(Req, TL_messages_getDialogs); WI(Req, 0); WI(Req, 0); WI(Req, 0); WI(Req, TL_inputPeerEmpty);
  WI(Req, 100); WI(Req, 0); WI(Req, 0);
  R := Call(Req);
  LastDlgPoll := MsCount;
  NeedDialogs := False;
  If R <> 0 Then
  Begin
    CallFailed('Conversations', R);
    BufFree(Req); Exit;
  End;
  If DCons(RpcRes) = TL_messages_dialogsNotModified Then Begin BufFree(Req); Exit; End;
  EntsOf(DF(RpcRes, NmUsers)); EntsOf(DF(RpcRes, NmChats));
  OldE := -1;
  If CurDlg >= 0 Then OldE := Dlgs[CurDlg].E;
  DlgN := 0;
  T0 := TxtN;
  X := DFirst(DF(RpcRes, NmDialogs));
  While (X <> 0) And (DlgN < MaxDlg) Do
  Begin
    If DCons(X) = TL_dialog Then
    Begin
      E := PeerEnt(DF(X, NmPeer));
      If E >= 0 Then
      Begin
        D := DlgN; Inc(DlgN);
        FillChar(Dlgs[D], SizeOf(TDlg), 0);
        Dlgs[D].E := E;
        Top := DI(X, NmTop);
        Dlgs[D].Top := Top;
        Dlgs[D].Unread := DI(X, NmUnread);
        Dlgs[D].ReadIn := DI(X, NmReadIn);
        { dernier message }
        M := DFirst(DF(RpcRes, NmMessages));
        While M <> 0 Do
        Begin
          If (DI(M, NmId) = Top) And (PeerEnt(DF(M, NmPeerId)) = E) Then
          Begin
            If MsgRead(M, Mr) Then
            Begin
              Dlgs[D].Date := Mr.Date;
              Dlgs[D].Last := Summary(Mr);
            End;
            Break;
          End;
          M := DNext(M);
        End;
        TxtN := T0;
      End;
    End;
    X := DNext(X);
  End;
  CurDlg := -1;
  If OldE >= 0 Then CurDlg := DlgOfEnt(OldE);
  If (OldE >= 0) And (CurDlg < 0) Then
  Begin
    { la conversation ouverte n'est plus dans les 100 premieres }
    If DlgN < MaxDlg Then
    Begin
      CurDlg := DlgN; Inc(DlgN);
      FillChar(Dlgs[CurDlg], SizeOf(TDlg), 0);
      Dlgs[CurDlg].E := OldE;
    End;
  End;
  SetStat('Connect'#130' (' + EntLabel(SelfE) + ') : ' + IStr(DlgN) + ' conversations');
  Ev(EV_DIALOGS);
  BufFree(Req);
End;

{ marque la conversation ouverte comme lue }
Procedure MarkRead;
Var Req : TBuf; R, E, Mx : LongInt;
Begin
  NeedRead := False;
  If (CurDlg < 0) Or (CurDlg >= DlgN) Then Exit;
  E := Dlgs[CurDlg].E;
  Mx := Dlgs[CurDlg].Top;
  If MsgN > 0 Then If Msgs^[MsgN - 1].Id > Mx Then Mx := Msgs^[MsgN - 1].Id;
  If Mx <= Dlgs[CurDlg].ReadIn Then Begin Dlgs[CurDlg].Unread := 0; Exit; End;
  BufInit(Req);
  If Ents^[E].K = EK_CHANNEL Then
  Begin
    WI(Req, TL_channels_readHistory); WI(Req, TL_inputChannel);
    WId(Req, Ents^[E].Id); WId(Req, Ents^[E].Hash); WI(Req, Mx);
  End
  Else
  Begin
    WI(Req, TL_messages_readHistory); WPeer(Req, E); WI(Req, Mx);
  End;
  R := Call(Req);
  If (R = 0) And (CurDlg >= 0) Then
  Begin
    Dlgs[CurDlg].ReadIn := Mx;
    Dlgs[CurDlg].Unread := 0;
    Ev(EV_DIALOGS);
  End;
  BufFree(Req);
End;

{ historique : Older = messages plus anciens que le premier affiche ;
  MinId > 0 : seulement les nouveaux (canaux ouverts) }
Procedure LoadHistory(Older : Boolean; MinId : LongInt);
Var Req : TBuf; R, E, X, N, OffId, Lim, I, K, Cnt : LongInt; Mr : TMsg; Ids : Array[0..99] Of LongInt;
Begin
  If (CurDlg < 0) Or (CurDlg >= DlgN) Then Exit;
  E := Dlgs[CurDlg].E;
  BufInit(Req);
  OffId := 0; Lim := 50;
  If Older And (MsgN > 0) Then OffId := Msgs^[0].Id;
  If MinId > 0 Then Lim := 30;
  HistBusy := True;
  WI(Req, TL_messages_getHistory); WPeer(Req, E);
  WI(Req, OffId); WI(Req, 0); WI(Req, 0); WI(Req, Lim); WI(Req, 0); WI(Req, MinId); WI(Req, 0); WI(Req, 0);
  R := Call(Req);
  HistBusy := False;
  If R <> 0 Then
  Begin
    If MinId = 0 Then CallFailed('Historique', R);
    BufFree(Req); Exit;
  End;
  { la conversation a pu changer pendant l'appel }
  If (CurDlg < 0) Or (CurDlg >= DlgN) Then Begin BufFree(Req); Exit; End;
  If Dlgs[CurDlg].E <> E Then Begin BufFree(Req); Exit; End;
  EntsOf(DF(RpcRes, NmUsers)); EntsOf(DF(RpcRes, NmChats));
  X := DF(RpcRes, NmMessages);
  Cnt := 0;
  N := DFirst(X);
  While N <> 0 Do
  Begin
    If MsgRead(N, Mr) Then
    Begin
      If MsgFind(Mr.Id) < 0 Then
      Begin
        MsgAdd(Mr); Inc(Cnt);
        If Mr.Id > Dlgs[CurDlg].Top Then
        Begin
          Dlgs[CurDlg].Top := Mr.Id; Dlgs[CurDlg].Date := Mr.Date; Dlgs[CurDlg].Last := Summary(Mr);
        End;
      End;
    End;
    N := DNext(N);
  End;
  If Older Or (MinId = 0) Then HistMore := Cnt >= Lim - 5;
  If Cnt > 0 Then
  Begin
    Ev(EV_HISTORY);
    If MinId > 0 Then NeedRead := True;
  End;
  BufFree(Req);
End;

Procedure OpOpen(D : LongInt);
Begin
  If (D < 0) Or (D >= DlgN) Then Exit;
  CurDlg := D;
  MsgN := 0; TxtN := 0; HistMore := False;
  Ev(EV_HISTORY);
  LoadHistory(False, 0);
  LastChanPoll := MsCount;
  If (CurDlg >= 0) And (Dlgs[CurDlg].Unread > 0) Then MarkRead
  Else NeedRead := False;
  If CurDlg >= 0 Then Dlgs[CurDlg].Unread := 0;
  Ev(EV_DIALOGS);
End;

{ message local en attente (envoi en cours) }
Function AddPending(Const S : String; MK : LongInt; Const Info : String) : LongInt;
Var R : TMsg;
Begin
  FillChar(R, SizeOf(TMsg), 0);
  R.Id := 0; R.Date := UnixNow; R.Out := True; R.From := SelfE;
  R.TLen := TxtPutS(S, R.TOfs);
  R.MK := MK; R.MInfo := Info;
  RndFill(@R.Rnd, 8);
  MsgRoom;
  Msgs^[MsgN] := R; Inc(MsgN);
  AddPending := MsgN - 1;
  Ev(EV_HISTORY);
End;

Function PendFind(Var Rnd : TId) : LongInt;
Var I : LongInt;
Begin
  PendFind := -1;
  For I := MsgN - 1 DownTo 0 Do
    If (Msgs^[I].Id = 0) And IdEq(Msgs^[I].Rnd, Rnd) Then Begin PendFind := I; Exit; End;
End;

Procedure PendDel(I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= MsgN) Then Exit;
  For K := I To MsgN - 2 Do Msgs^[K] := Msgs^[K + 1];
  Dec(MsgN);
End;

{ resultat d'un envoi : le message local prend son identifiant }
Procedure SendDone(Var Rnd : TId; Const S : String; E : LongInt);
Var P, D : LongInt; R : TMsg;
Begin
  P := PendFind(Rnd);
  If DCons(RpcRes) = TL_updateShortSentMessage Then
  Begin
    If P >= 0 Then
    Begin
      Msgs^[P].Id := DI(RpcRes, NmId); Msgs^[P].Date := DI(RpcRes, NmDate);
      R := Msgs^[P];
      PendDel(P); MsgAdd(R);
    End;
    D := DlgOfEnt(E);
    If D >= 0 Then
    Begin
      Dlgs[D].Top := DI(RpcRes, NmId); Dlgs[D].Date := DI(RpcRes, NmDate);
      Dlgs[D].Last := Copy('Vous : ' + OneLine(S), 1, 72);
      DlgToTop(D);
    End;
  End
  Else
  Begin
    PendDel(P);
    ProcUpdates(RpcRes);
  End;
  Ev(EV_HISTORY); Ev(EV_DIALOGS);
End;

Procedure OpSend(D : LongInt; Const S : String);
Var Req : TBuf; R, E, P : LongInt; Rnd : TId;
Begin
  If (D < 0) Or (D >= DlgN) Then Exit;
  E := Dlgs[D].E;
  P := -1;
  If D = CurDlg Then P := AddPending(S, MK_NONE, '');
  If P >= 0 Then Rnd := Msgs^[P].Rnd Else RndFill(@Rnd, 8);
  BufInit(Req);
  WI(Req, TL_messages_sendMessage); WI(Req, 0); WPeer(Req, E); WS(Req, S); WId(Req, Rnd);
  R := Call(Req);
  If R = 0 Then SendDone(Rnd, S, E)
  Else
  Begin
    P := PendFind(Rnd);
    If P >= 0 Then Msgs^[P].MInfo := Copy('non envoy'#130' : ' + RpcMsg, 1, 48);
    Ev(EV_HISTORY);
    CallFailed('Envoi', R);
  End;
  BufFree(Req);
End;

{ envoie UpBuf par morceaux ; rend l'identifiant du fichier et le nombre
  de morceaux }
Function Upload(Var FId : TId; Var Parts : LongInt; Var Big : Boolean) : Boolean;
Const PartSz = 131072;
Var Req : TBuf; R, I, N, Try_ : LongInt;
Begin
  Upload := False;
  BufInit(Req);
  RndFill(@FId, 8);
  Parts := (UpBuf.N + PartSz - 1) Div PartSz;
  Big := UpBuf.N > 10 * 1024 * 1024;
  For I := 0 To Parts - 1 Do
  Begin
    N := UpBuf.N - I * PartSz;
    If N > PartSz Then N := PartSz;
    Progress := (I * 100) Div Parts;
    ProgTxt := 'Envoi ' + IStr(Progress) + ' % (' + IStr((I * PartSz) Div 1024) + ' / ' +
      IStr(UpBuf.N Div 1024) + ' Ko)';
    Ev(EV_PROGRESS);
    For Try_ := 1 To 3 Do
    Begin
      Req.N := 0;
      If Big Then
      Begin
        WI(Req, TL_upload_saveBigFilePart); WId(Req, FId); WI(Req, I); WI(Req, Parts);
      End
      Else
      Begin
        WI(Req, TL_upload_saveFilePart); WId(Req, FId); WI(Req, I);
      End;
      WRaw(Req, @UpBuf.P^[I * PartSz], N);
      R := Call(Req);
      If R = 0 Then Break;
      If NetStop Then Break;
    End;
    If R <> 0 Then
    Begin
      Progress := -1; Ev(EV_PROGRESS);
      CallFailed('Envoi du fichier', R);
      BufFree(Req); Exit;
    End;
  End;
  Progress := 100; ProgTxt := 'Envoi termin'#130; Ev(EV_PROGRESS);
  BufFree(Req);
  Upload := True;
End;

{ photo (UpBuf : JPEG) ou video (UpBuf : MP4) }
Procedure OpMedia(D : LongInt; Video : Boolean);
Var Req : TBuf; R, E, P, Parts, Fl : LongInt; FId, Rnd : TId; Big : Boolean; Dur : Double;
    Info : String;
Begin
  If (D < 0) Or (D >= DlgN) Or (UpBuf.N = 0) Then Exit;
  E := Dlgs[D].E;
  P := -1;
  If Video Then
  Begin
    If UpRound Then Info := 'Message vid'#130'o' Else Info := 'Vid'#130'o';
    Info := Info + ' ' + IStr(UpW) + ' x ' + IStr(UpH);
  End
  Else Info := 'Photo';
  If D = CurDlg Then P := AddPending(UpCaption, MK_PHOTO, Info + ' (envoi...)');
  If P >= 0 Then Rnd := Msgs^[P].Rnd Else RndFill(@Rnd, 8);
  If Not Upload(FId, Parts, Big) Then
  Begin
    P := PendFind(Rnd);
    If P >= 0 Then Msgs^[P].MInfo := Info + ' (non envoy'#130')';
    Ev(EV_HISTORY);
    Exit;
  End;
  BufInit(Req);
  WI(Req, TL_messages_sendMedia); WI(Req, 0); WPeer(Req, E);
  If Video Then
  Begin
    WI(Req, TL_inputMediaUploadedDocument); WI(Req, 0);
  End
  Else
  Begin
    WI(Req, TL_inputMediaUploadedPhoto); WI(Req, 0);
  End;
  If Big Then
  Begin
    WI(Req, TL_inputFileBig); WId(Req, FId); WI(Req, Parts);
    If Video Then WA(Req, 'video.mp4') Else WA(Req, 'photo.jpg');
  End
  Else
  Begin
    WI(Req, TL_inputFile); WId(Req, FId); WI(Req, Parts);
    If Video Then WA(Req, 'video.mp4') Else WA(Req, 'photo.jpg');
    WA(Req, '');
  End;
  If Video Then
  Begin
    WA(Req, 'video/mp4');
    WI(Req, TL_VECTOR); WI(Req, 2);
    Fl := 2;                           { supports_streaming }
    If UpRound Then Fl := Fl Or 1;     { round_message }
    WI(Req, TL_documentAttributeVideo); WI(Req, Fl);
    Dur := UpDur10 / 10.0;
    BufAdd(Req, @Dur, 8);
    WI(Req, UpW); WI(Req, UpH);
    WI(Req, TL_documentAttributeFilename); WA(Req, 'video.mp4');
  End;
  WS(Req, UpCaption);
  WId(Req, Rnd);
  R := Call(Req);
  Progress := -1; Ev(EV_PROGRESS);
  If R = 0 Then SendDone(Rnd, '[' + Info + '] ' + UpCaption, E)
  Else
  Begin
    P := PendFind(Rnd);
    If P >= 0 Then Msgs^[P].MInfo := Copy(Info + ' (refus'#130' : ' + RpcMsg + ')', 1, 48);
    Ev(EV_HISTORY);
    CallFailed('Envoi', R);
  End;
  BufFree(Req);
  BufFree(UpBuf);
End;

{ ---- fichiers d'un autre centre de donnees ---- }

{ passe sur le centre Dc (cle et autorisation importee) ; faux si echec }
Function UseDc(Dc : LongInt) : Boolean;
Var Req : TBuf; R : LongInt; XId : TId; XB : TBuf; X : LongInt;
Begin
  UseDc := True;
  If Dc = Ses.Dc Then Exit;
  UseDc := False;
  If (Dc < 1) Or (Dc > 5) Then Exit;
  BufInit(Req); BufInit(XB);
  If Not MediaAuth[Dc] Then
  Begin
    WI(Req, TL_auth_exportAuthorization); WI(Req, Dc);
    R := Call(Req);
    If R <> 0 Then Begin BufFree(Req); Exit; End;
    DL(RpcRes, NmId, XId);
    X := DF(RpcRes, NmBytes);
    If X <> 0 Then BufAdd(XB, PBytes(Nd^[X].V), Nd^[X].V2);
  End;
  HomeSes := Ses;
  CnClose;
  If MediaSes[Dc].HasKey Then Ses := MediaSes[Dc]
  Else
  Begin
    SesNew(Dc); Ses.HasKey := False;
    SetStat('Cl'#130' du centre ' + IStr(Dc) + ' (fichiers)...');
    If Not CreateAuthKey Then
    Begin
      Ses := HomeSes; CnClose;
      BufFree(Req); BufFree(XB); Exit;
    End;
  End;
  If Not MediaAuth[Dc] Then
  Begin
    Req.N := 0;
    WI(Req, TL_auth_importAuthorization); WId(Req, XId);
    If XB.P <> Nil Then WRaw(Req, XB.P, XB.N) Else WRaw(Req, Nil, 0);
    R := RpcCall(Req);
    If R <> 0 Then
    Begin
      MediaSes[Dc] := Ses;
      Ses := HomeSes; CnClose;
      BufFree(Req); BufFree(XB); Exit;
    End;
    MediaAuth[Dc] := True;
  End;
  BufFree(Req); BufFree(XB);
  UseDc := True;
End;

Procedure BackHome(Dc : LongInt);
Begin
  If Dc = HomeSes.Dc Then Exit;
  If Ses.Dc = HomeSes.Dc Then Exit;
  MediaSes[Ses.Dc] := Ses;
  CnClose;
  Ses := HomeSes;
End;

Procedure OpGetPhoto(I : LongInt);
Const Lim = 131072;
Var Req : TBuf; R, X, Ofs, Dc, Home, Try_ : LongInt; M : TMsg; Moved : Boolean;
Begin
  If (I < 0) Or (I >= MsgN) Then Exit;
  M := Msgs^[I];
  If (M.MK <> MK_PHOTO) Or IdZero(M.PhId) Then Exit;
  DlBuf.N := 0; DlOk := False; DlMsg := M.Id;
  BufInit(Req);
  Home := Ses.Dc;
  HomeSes := Ses;
  Dc := M.PhDc;
  If Dc = 0 Then Dc := Home;
  Moved := False;
  For Try_ := 1 To 2 Do
  Begin
    If Dc <> Ses.Dc Then
    Begin
      If Not UseDc(Dc) Then
      Begin
        Fail('Photo', 'Le centre de donn'#130'es ' + IStr(Dc) + ' de la photo ne r'#130'pond pas : ' + NetErr);
        BufFree(Req); Exit;
      End;
      Moved := True;
    End;
    Ofs := 0;
    R := 0;
    Repeat
      Progress := 0; ProgTxt := 'T'#130'l'#130'chargement de la photo : ' + IStr(DlBuf.N Div 1024) + ' Ko';
      Ev(EV_PROGRESS);
      Req.N := 0;
      WI(Req, TL_upload_getFile); WI(Req, 0);
      WI(Req, TL_inputPhotoFileLocation); WId(Req, M.PhId); WId(Req, M.PhHash);
      If M.PhRefN > 0 Then WRaw(Req, @Txt^[M.PhRef], M.PhRefN) Else WRaw(Req, Nil, 0);
      WA(Req, M.PhType);
      WI(Req, Ofs); WI(Req, 0); WI(Req, Lim);
      R := RpcCall(Req);
      If R <> 0 Then Break;
      X := DF(RpcRes, NmBytes);
      If (X = 0) Or (Nd^[X].V2 = 0) Then Break;
      BufAdd(DlBuf, PBytes(Nd^[X].V), Nd^[X].V2);
      Ofs := Ofs + Nd^[X].V2;
      If Nd^[X].V2 < Lim Then Break;
    Until DlBuf.N > 8 * 1024 * 1024;
    If (R = 303) And (Pos('FILE_MIGRATE_', RpcMsg) > 0) And (Try_ = 1) Then
    Begin
      Val(Copy(RpcMsg, 14, 3), Dc, X);
      If Moved Then BackHome(Home);
      DlBuf.N := 0;
      Continue;
    End;
    Break;
  End;
  If Moved Then BackHome(Home);
  Progress := -1; Ev(EV_PROGRESS);
  If (R <> 0) Or (DlBuf.N = 0) Then
  Begin
    If R = 0 Then Fail('Photo', 'Photo vide') Else Fail('Photo', ErrMsgOf(R));
  End
  Else
  Begin
    DlOk := True;
    Ev(EV_PHOTO);
  End;
  BufFree(Req);
End;

{ ---- mises a jour (updates.getDifference) ---- }

Procedure PollDiff;
Var Req : TBuf; R, X, C, Loops, St : LongInt;
Begin
  If Not HaveUState Then Begin GetUState; Exit; End;
  BufInit(Req);
  NeedDiff := False;
  Loops := 0;
  Repeat
    Inc(Loops);
    Req.N := 0;
    WI(Req, TL_updates_getDifference); WI(Req, 0); WI(Req, UPts); WI(Req, UDate); WI(Req, UQts);
    R := Call(Req);
    If R <> 0 Then
    Begin
      If R <> -1 Then CallFailed('Mises '#133' jour', R);
      Break;
    End;
    C := DCons(RpcRes);
    If C = TL_updates_differenceEmpty Then
    Begin
      UDate := DI(RpcRes, NmDate);
      Break;
    End;
    If C = TL_updates_differenceTooLong Then
    Begin
      UPts := DI(RpcRes, NmPts);
      NeedDialogs := True;
      Break;
    End;
    EntsOf(DF(RpcRes, NmUsers)); EntsOf(DF(RpcRes, NmChats));
    X := DFirst(DF(RpcRes, NmNewMessages));
    While X <> 0 Do Begin NewMessage(X); X := DNext(X); End;
    X := DFirst(DF(RpcRes, NmOther));
    While X <> 0 Do Begin ProcUpdate(X); X := DNext(X); End;
    If C = TL_updates_difference Then St := DF(RpcRes, NmState) Else St := DF(RpcRes, NmIState);
    If St <> 0 Then
    Begin
      UPts := DI(St, NmPts); UQts := DI(St, NmQts); UDate := DI(St, NmDate);
    End;
    If C <> TL_updates_differenceSlice Then Break;
  Until Loops >= 5;
  SaveSession;
  BufFree(Req);
End;

{ ==================================================================== }
{ Tache reseau                                                          }
{ ==================================================================== }

Procedure CmdPush(Op : LongInt; Const S : String; I : LongInt);
Var K : LongInt;
Begin
  If CmdN >= 16 Then Exit;
  { une seule demande de liste ou d'ouverture en attente }
  If (Op = OP_DIALOGS) Or (Op = OP_OPEN) Or (Op = OP_OLDER) Then
    For K := 0 To CmdN - 1 Do
      If CmdOp[K] = Op Then
      Begin
        CmdI[K] := I; Exit;
      End;
  CmdOp[CmdN] := Op; CmdS[CmdN] := S; CmdI[CmdN] := I;
  Inc(CmdN);
End;

Function CmdPop(Var Op, I : LongInt; Var S : String) : Boolean;
Var K : LongInt;
Begin
  CmdPop := False;
  If CmdN = 0 Then Exit;
  Op := CmdOp[0]; I := CmdI[0]; S := CmdS[0];
  For K := 0 To CmdN - 2 Do
  Begin
    CmdOp[K] := CmdOp[K + 1]; CmdI[K] := CmdI[K + 1]; CmdS[K] := CmdS[K + 1];
  End;
  Dec(CmdN);
  CmdPop := True;
End;

Procedure NetStep;
Var Op, I, T : LongInt; S : String;
Begin
  If CmdPop(Op, I, S) Then
  Begin
    Case Op Of
      OP_START : OpStart;
      OP_PHONE : OpPhone(S);
      OP_CODE : OpCode(S);
      OP_PASS : OpPass(S);
      OP_DIALOGS : If LoggedIn Then LoadDialogs;
      { I : entite de la conversation (les positions changent) }
      OP_OPEN : If LoggedIn Then OpOpen(DlgOfEnt(I));
      OP_OLDER : If LoggedIn And (CurDlg >= 0) Then LoadHistory(True, 0);
      OP_SEND : If LoggedIn Then OpSend(DlgOfEnt(I), S);
      OP_PHOTO, OP_VIDEO :
        Begin
          If LoggedIn Then OpMedia(DlgOfEnt(I), Op = OP_VIDEO);
          BufFree(UpBuf);
          Progress := -1; Ev(EV_PROGRESS);
        End;
      OP_LOGOUT : OpLogout;
      { I : identifiant du message }
      OP_GETPHOTO : If LoggedIn Then OpGetPhoto(MsgFind(I));
      OP_READ : If LoggedIn Then MarkRead;
    End;
    S := '';
    Exit;
  End;
  If (NState <> ST_READY) Or Not LoggedIn Then Exit;
  T := MsCount;
  If NeedRead And (CurDlg >= 0) Then Begin MarkRead; Exit; End;
  If NeedDialogs Or (T - LastDlgPoll > 120000) Then Begin LoadDialogs; Exit; End;
  { nouvelles : getDifference (comptes et groupes) toutes les 3 s ;
    les canaux ouverts sont relus toutes les 6 s }
  If NeedDiff Or (T - LastPoll > 3000) Then
  Begin
    LastPoll := T;
    PollDiff;
    Exit;
  End;
  If (CurDlg >= 0) And (CurDlg < DlgN) And (T - LastChanPoll > 6000) Then
  Begin
    LastChanPoll := T;
    If Ents^[Dlgs[CurDlg].E].K = EK_CHANNEL Then
    Begin
      If MsgN > 0 Then LoadHistory(False, Msgs^[MsgN - 1].Id);
    End;
  End;
End;

Function NetThread(P : LongInt) : LongInt;
Begin
  NetThread := 0;
  BigLock;
  NetAlive := True;
  While Not NetQuit Do
  Begin
    NetStep;
    BigUnlock;
    Dummy0 := DosSleep(40);
    BigLock;
  End;
  CnClose;
  NetAlive := False;
  BigUnlock;
End;

{ ==================================================================== }
{ Camera (CAMERA.DLL), photo JPEG, video H.264 (I_PCM) dans un MP4      }
{ ==================================================================== }

Const
  FT_MJPEG = 1; FT_YUY2 = 2; FT_NV12 = 3;
  PrvMaxW = 640; PrvMaxH = 480;
  VidMaxFr = 120;                      { 15 s a 8 images/s }
  VidFps = 8;

Var
  { CAMERA.DLL }
  CamH, CamState, CamOpenRc : LongInt; { CamState : 0 absente, 1 incomplete, 2 prete }
  FOpen, FScan, FInfo, FModeCount, FMode, FStart, FStop, FPoll, FGetFrame : LongInt;
  NCams, CurCam, NModes : LongInt;
  ModeI : Array[0..63, 0..15] Of LongInt;
  CamRunning : Boolean;
  CamErr : LongInt;
  { fil de calcul (camera, JPEG, video) }
  WkQuit, WkDone, WkRun, WkCam, WkYieldT : LongInt;
  RawBuf, RawCap, RawLen, RawFmt, RawW, RawH : LongInt;
  FrI : Array[0..7] Of LongInt;
  BgrBuf, BgrW, BgrH : Array[0..1] Of LongInt;
  Front, FrameSeq : LongInt;
  { demandes au fil de calcul }
  PhotoReq, PhotoDone, PhotoRc : LongInt;
  PhotoJpg : TBuf;
  ViewReq, ViewDone, ViewRc, ViewW, ViewH, ViewBgr : LongInt;
  ViewSrc : TBuf;
  BmpReq, BmpDone, BmpRc : LongInt;
  BmpSrc : TBuf;
  { enregistrement video }
  VidRec, VidDone, VidRound : Boolean;
  VidW, VidH, VidN, VidT0, VidLast, VidMaxMs : LongInt;
  VidData, VidCap, VidLen : LongInt;   { echantillons H.264 (longueur + NAL) }
  VidSize : Array[0..VidMaxFr - 1] Of LongInt;
  VidYuv : Array[0..320 * 240 * 3 Div 2 - 1] Of Byte;
  Mp4 : TBuf;

Function MsNow : LongInt;
Begin
  MsNow := MsCount;
End;

{ appel d'une exportation de CAMERA.DLL (4 parametres au plus) }
Function CC(F, P1, P2, P3, P4 : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If F <> 0 Then
    asm
      push ebx
      push esi
      push edi
      mov ebx,esp
      mov eax,P4
      push eax
      mov eax,P3
      push eax
      mov eax,P2
      push eax
      mov eax,P1
      push eax
      mov eax,F
      call eax
      mov esp,ebx
      pop edi
      pop esi
      pop ebx
      mov R,eax
    end;
  CC := R;
End;

Function CamFn(Const N : String) : LongInt;
Var F : LongInt;
Begin
  F := 0;
  If DosQueryProcAddr(CamH, 0, Z(N), LongInt(@F)) <> 0 Then F := 0;
  If F = 0 Then CamState := 1;
  CamFn := F;
End;

Procedure CamLoad;
Var Fb : Array[0..63] Of Byte;
Begin
  If CamState <> 0 Then Exit;
  CamH := 0;
  If DosLoadModule(LongInt(@Fb), 64, Z('CAMERA'), LongInt(@CamH)) <> 0 Then
  Begin
    CamH := 0; Exit;
  End;
  CamState := 2;
  FOpen := CamFn('CAMOPEN'); FScan := CamFn('CAMSCAN'); FInfo := CamFn('CAMINFO');
  FModeCount := CamFn('CAMMODECOUNT'); FMode := CamFn('CAMMODE');
  FStart := CamFn('CAMSTART'); FStop := CamFn('CAMSTOP');
  FPoll := CamFn('CAMPOLL'); FGetFrame := CamFn('CAMGETFRAME');
  CamOpenRc := -1;
  If CamState = 2 Then CamOpenRc := CC(FOpen, 0, 0, 0, 0);
End;

{ cede le processeur pendant les longs calculs (decodeur JPEG) }
Procedure JpgYield;
Var T : LongInt;
Begin
  T := MsNow;
  If (T - WkYieldT < 12) And (T >= WkYieldT) Then Exit;
  If (WkRun <> 0) And (WkCam >= 0) Then Dummy0 := CC(FPoll, WkCam, 0, 0, 0);
  Dummy0 := DosSleep(0);
  WkYieldT := MsNow;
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

Procedure Yuy2ToBgr(Src, W, H, SrcStride, Dst, DstStride, Scale, Flags : LongInt);
Var Ow, Oh, X, Y, S, D, Yy, U, V, Rr, Gg, Bb, St : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := W And (Not 1);
  If (Src = 0) Or (Dst = 0) Or (W < 2) Or (H < 1) Or (SrcStride < 2 * W) Or (DstStride < 3) Then Exit;
  If (Scale <> 2) And (Scale <> 4) And (Scale <> 8) Then Scale := 1;
  Ow := (W + Scale - 1) Div Scale;
  Oh := (H + Scale - 1) Div Scale;
  If Ow > DstStride Div 3 Then Ow := DstStride Div 3;
  St := Scale * 2;
  For Y := 0 To Oh - 1 Do
  Begin
    If (Y And 15) = 15 Then JpgYield;
    S := Src + Y * Scale * SrcStride;
    If (Flags And JPG_FL_BOTTOMUP) <> 0 Then D := Dst + (Oh - 1 - Y) * DstStride
    Else D := Dst + Y * DstStride;
    If Scale = 1 Then
    Begin
      X := 0;
      While X < Ow Do
      Begin
        U := JpgPB(S + 1)^;
        V := JpgPB(S + 3)^;
        Rr := JpgVRv[V];
        Gg := JpgVGu[U] + JpgVGv[V];
        Bb := JpgVBu[U];
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + Bb) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + Gg) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + Rr) shr 8];
        If X + 1 < Ow Then
        Begin
          Yy := JpgVY[JpgPB(S + 2)^];
          JpgPB(D + 3)^ := JpgClip[(Yy + Bb) shr 8];
          JpgPB(D + 4)^ := JpgClip[(Yy + Gg) shr 8];
          JpgPB(D + 5)^ := JpgClip[(Yy + Rr) shr 8];
        End;
        S := S + 4;
        D := D + 6;
        X := X + 2;
      End;
    End
    Else
      For X := 0 To Ow - 1 Do
      Begin
        U := JpgPB(S + 1)^;
        V := JpgPB(S + 3)^;
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + JpgVBu[U]) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + JpgVGu[U] + JpgVGv[V]) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + JpgVRv[V]) shr 8];
        S := S + St;
        D := D + 3;
      End;
  End;
End;

Procedure Nv12ToBgr(Src, W, H, Dst, DstStride, Scale, Flags : LongInt);
Var Ow, Oh, X, Y, Sy, S, C, D, Yy, U, V, Rr, Gg, Bb : LongInt;
Begin
  If JpgInitOk = 0 Then JpgInitTables;
  W := W And (Not 1);
  H := H And (Not 1);
  If (Src = 0) Or (Dst = 0) Or (W < 2) Or (H < 2) Or (DstStride < 3) Then Exit;
  If (Scale <> 2) And (Scale <> 4) And (Scale <> 8) Then Scale := 1;
  Ow := (W + Scale - 1) Div Scale;
  Oh := (H + Scale - 1) Div Scale;
  If Ow > DstStride Div 3 Then Ow := DstStride Div 3;
  For Y := 0 To Oh - 1 Do
  Begin
    If (Y And 15) = 15 Then JpgYield;
    Sy := Y * Scale;
    S := Src + Sy * W;
    C := Src + W * H + (Sy shr 1) * W;
    If (Flags And JPG_FL_BOTTOMUP) <> 0 Then D := Dst + (Oh - 1 - Y) * DstStride
    Else D := Dst + Y * DstStride;
    If Scale = 1 Then
    Begin
      X := 0;
      While X < Ow Do
      Begin
        U := JpgPB(C)^;
        V := JpgPB(C + 1)^;
        Rr := JpgVRv[V];
        Gg := JpgVGu[U] + JpgVGv[V];
        Bb := JpgVBu[U];
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + Bb) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + Gg) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + Rr) shr 8];
        If X + 1 < Ow Then
        Begin
          Yy := JpgVY[JpgPB(S + 1)^];
          JpgPB(D + 3)^ := JpgClip[(Yy + Bb) shr 8];
          JpgPB(D + 4)^ := JpgClip[(Yy + Gg) shr 8];
          JpgPB(D + 5)^ := JpgClip[(Yy + Rr) shr 8];
        End;
        S := S + 2;
        C := C + 2;
        D := D + 6;
        X := X + 2;
      End;
    End
    Else
      For X := 0 To Ow - 1 Do
      Begin
        U := JpgPB(C)^;
        V := JpgPB(C + 1)^;
        Yy := JpgVY[JpgPB(S)^];
        JpgPB(D)^ := JpgClip[(Yy + JpgVBu[U]) shr 8];
        JpgPB(D + 1)^ := JpgClip[(Yy + JpgVGu[U] + JpgVGv[V]) shr 8];
        JpgPB(D + 2)^ := JpgClip[(Yy + JpgVRv[V]) shr 8];
        S := S + Scale;
        C := C + Scale;
        D := D + 3;
      End;
  End;
End;

{ ==== JPEG : fin ==== }


{ ---- recherche et flux de la camera ---- }

{ format prefere : MJPEG 640 x 480, sinon le plus grand MJPEG d'au plus
  640 points, sinon YUY2 ou NV12 }
Function PrefMode : LongInt;
Var K, B : LongInt;
Begin
  B := -1;
  For K := 0 To NModes - 1 Do
    If (ModeI[K][0] = FT_MJPEG) And (ModeI[K][3] = 640) And (ModeI[K][4] = 480) And (B < 0) Then B := K;
  If B < 0 Then
    For K := 0 To NModes - 1 Do
      If (ModeI[K][0] = FT_MJPEG) And (ModeI[K][3] <= 640) Then
        If (B < 0) Or (ModeI[K][3] * ModeI[K][4] > ModeI[B][3] * ModeI[B][4]) Then B := K;
  If B < 0 Then
    For K := 0 To NModes - 1 Do
      If ((ModeI[K][0] = FT_YUY2) Or (ModeI[K][0] = FT_NV12)) And (ModeI[K][3] <= 640) And (B < 0) Then B := K;
  PrefMode := B;
End;

{ demarre la premiere camera ; rend 0 ou un code d'erreur }
Function CamStartRun : LongInt;
Var K, M, R : LongInt;
Begin
  CamStartRun := -20;
  CamLoad;
  If (CamState <> 2) Or (CamOpenRc < 0) Then Exit;
  NCams := CC(FScan, 0, 0, 0, 0);
  If NCams <= 0 Then Begin NCams := 0; Exit; End;
  CurCam := 0;
  NModes := CC(FModeCount, CurCam, 0, 0, 0);
  If NModes > 64 Then NModes := 64;
  If NModes < 0 Then NModes := 0;
  For K := 0 To NModes - 1 Do Dummy0 := CC(FMode, CurCam, K, LongInt(@ModeI[K]), 0);
  M := PrefMode;
  If M < 0 Then Begin CamStartRun := -21; Exit; End;
  R := CC(FStart, CurCam, M, 0, 0);
  If R < 0 Then Begin CamStartRun := R; Exit; End;
  CamRunning := True;
  BgrW[0] := 0; BgrW[1] := 0; RawLen := 0;
  WkCam := CurCam; WkRun := 1;
  CamStartRun := 0;
End;

Procedure CamStopRun;
Begin
  If Not CamRunning Then Exit;
  WkRun := 0; WkCam := -1;
  Dummy0 := CC(FStop, CurCam, 0, 0, 0);
  CamRunning := False;
  VidRec := False;
End;

Function GrowRaw(N : LongInt) : Boolean;
Var A : LongInt;
Begin
  GrowRaw := False;
  N := (N + 65535) And Not 65535;
  A := 0;
  If DosAllocMem(LongInt(@A), N, $13) <> 0 Then A := 0;
  If A = 0 Then Exit;
  If RawBuf <> 0 Then Dummy0 := DosFreeMem(RawBuf);
  RawBuf := A; RawCap := N; RawLen := 0;
  GrowRaw := True;
End;

Procedure RealSize(Var W, H : LongInt);
Var JW, JH, Cp, Sp : LongInt;
Begin
  W := RawW; H := RawH;
  If RawFmt = FT_MJPEG Then
    If JpgInfo(RawBuf, RawLen, JW, JH, Cp, Sp) = 0 Then
      If (JW > 0) And (JH > 0) Then Begin W := JW; H := JH; End;
End;

{ image brute -> BGR 24 bits (de bas en haut) dans Dst }
Function Convert(Dst, W, H, Sc, MaxW, MaxH : LongInt) : LongInt;
Var Str, Hc, R : LongInt;
Begin
  Str := (MaxW * 3 + 3) And Not 3;
  R := -100;
  If RawFmt = FT_MJPEG Then R := JpgDecode(RawBuf, RawLen, Dst, Str, MaxW, MaxH, Sc, JPG_FL_BOTTOMUP)
  Else If RawFmt = FT_YUY2 Then
  Begin
    Hc := MaxH * Sc;
    If Hc > H Then Hc := H;
    If RawLen >= W * Hc * 2 Then
    Begin
      Yuy2ToBgr(RawBuf, W, Hc, W * 2, Dst, Str, Sc, JPG_FL_BOTTOMUP);
      R := 0;
    End;
  End
  Else If RawFmt = FT_NV12 Then
  Begin
    If ((H + Sc - 1) Div Sc <= MaxH) And (RawLen >= W * H + W * H Div 2) Then
    Begin
      Nv12ToBgr(RawBuf, W, H, Dst, Str, Sc, JPG_FL_BOTTOMUP);
      R := 0;
    End;
  End;
  Convert := R;
End;

{ ==================================================================== }
{ Encodeur JPEG (de base, 4:2:0, tables de la norme, qualite 85)        }
{ ==================================================================== }

Var
  JeQt : Array[0..127] Of LongInt;     { 2 tables, ordre naturel }
  JeCos : Array[0..63] Of LongInt;     { C(u) cos((2x+1)u pi/16) * 4096 }
  JeHc, JeHl : Array[0..1023] Of LongInt;  { 4 tables x 256 : code, longueur }
  JeInit : Boolean;
  JeOut : ^TBuf;
  JeAcc, JeBits : LongInt;
  JeDc : Array[0..2] Of LongInt;
  JeBlk : Array[0..63] Of LongInt;

Const
  JeStdL : Array[0..63] Of Byte = (16, 11, 10, 16, 24, 40, 51, 61, 12, 12, 14, 19, 26, 58, 60, 55,
    14, 13, 16, 24, 40, 57, 69, 56, 14, 17, 22, 29, 51, 87, 80, 62, 18, 22, 37, 56, 68, 109, 103, 77,
    24, 35, 55, 64, 81, 104, 113, 92, 49, 64, 78, 87, 103, 121, 120, 101, 72, 92, 95, 98, 112, 100, 103, 99);
  JeStdC : Array[0..63] Of Byte = (17, 18, 24, 47, 99, 99, 99, 99, 18, 21, 26, 66, 99, 99, 99, 99,
    24, 26, 56, 99, 99, 99, 99, 99, 47, 66, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99,
    99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99, 99);

{ codes de Huffman canoniques d'une table (Bits, Vals) dans la table T }
Procedure JeHuff(T : LongInt; Bits, Vals : PBytes; NV : LongInt);
Var L, I, K, Code : LongInt;
Begin
  Code := 0; K := 0;
  For L := 1 To 16 Do
  Begin
    For I := 1 To Bits^[L - 1] Do
    Begin
      If K < NV Then
      Begin
        JeHc[T * 256 + Vals^[K]] := Code;
        JeHl[T * 256 + Vals^[K]] := L;
      End;
      Inc(K); Inc(Code);
    End;
    Code := Code Shl 1;
  End;
End;

Procedure JeInitTables;
Var I, U, X, Q : LongInt; C : Double; DcV : Array[0..11] Of Byte;
Begin
  If JeInit Then Exit;
  For U := 0 To 7 Do
    For X := 0 To 7 Do
    Begin
      C := Cos((2 * X + 1) * U * Pi / 16) / 2;
      If U = 0 Then C := C / Sqrt(2);
      JeCos[U * 8 + X] := Round(C * 4096);
    End;
  For I := 0 To 63 Do
  Begin
    Q := (JeStdL[I] * 30 + 50) Div 100;
    If Q < 1 Then Q := 1;
    If Q > 255 Then Q := 255;
    JeQt[I] := Q;
    Q := (JeStdC[I] * 30 + 50) Div 100;
    If Q < 1 Then Q := 1;
    If Q > 255 Then Q := 255;
    JeQt[64 + I] := Q;
  End;
  For I := 0 To 11 Do DcV[I] := I;
  For I := 0 To 1023 Do Begin JeHc[I] := 0; JeHl[I] := 0; End;
  JeHuff(0, @JpgDcLBits, @DcV, 12);
  JeHuff(1, @JpgAcLBits, @JpgAcLVal, 162);
  JeHuff(2, @JpgDcCBits, @DcV, 12);
  JeHuff(3, @JpgAcCBits, @JpgAcCVal, 162);
  JeInit := True;
End;

Procedure JeByte(V : LongInt);
Var B : Array[0..0] Of Byte;
Begin
  B[0] := V And 255;
  BufAdd(JeOut^, @B, 1);
End;

Procedure JeW16(V : LongInt);
Begin
  JeByte(V Shr 8); JeByte(V);
End;

{ bits (avec octet de bourrage apres FF) }
Procedure JeBitsOut(Code, Len : LongInt);
Var B : LongInt;
Begin
  If Len <= 0 Then Exit;
  JeAcc := (JeAcc Shl Len) Or (Code And ((1 Shl Len) - 1));
  JeBits := JeBits + Len;
  While JeBits >= 8 Do
  Begin
    B := (JeAcc Shr (JeBits - 8)) And 255;
    JeByte(B);
    If B = 255 Then JeByte(0);
    JeBits := JeBits - 8;
  End;
  JeAcc := JeAcc And ((1 Shl JeBits) - 1);
End;

Procedure JeFlush;
Begin
  If JeBits > 0 Then JeBitsOut($7F, 8 - JeBits);
End;

Function JeCat(V : LongInt) : LongInt;
Var N : LongInt;
Begin
  If V < 0 Then V := -V;
  N := 0;
  While V > 0 Do Begin V := V Shr 1; Inc(N); End;
  JeCat := N;
End;

{ transformee, quantification et codage d'un bloc (JeBlk : -128..127) }
Procedure JeBlock(Comp : LongInt);
Var T : Array[0..63] Of LongInt; U, V, X, Y, S, Q, Qt, Ht, Run, K, C, N, Z : LongInt;
    F : Array[0..63] Of LongInt;
Begin
  { lignes }
  For Y := 0 To 7 Do
    For U := 0 To 7 Do
    Begin
      S := 0;
      For X := 0 To 7 Do S := S + JeBlk[Y * 8 + X] * JeCos[U * 8 + X];
      T[Y * 8 + U] := S;                { echelle 4096 }
    End;
  { colonnes }
  For V := 0 To 7 Do
    For U := 0 To 7 Do
    Begin
      S := 0;
      For Y := 0 To 7 Do S := S + (T[Y * 8 + U] Div 64) * JeCos[V * 8 + Y];
      F[V * 8 + U] := S;                { echelle 4096 * 64 }
    End;
  If Comp = 0 Then Qt := 0 Else Qt := 64;
  For K := 0 To 63 Do
  Begin
    Z := JpgZz[K];
    Q := JeQt[Qt + Z] * 262144;
    S := F[Z];
    If S >= 0 Then T[K] := (S + Q Div 2) Div Q Else T[K] := -((-S + Q Div 2) Div Q);
  End;
  If Comp = 0 Then Ht := 0 Else Ht := 2;
  { DC }
  V := T[0] - JeDc[Comp];
  JeDc[Comp] := T[0];
  N := JeCat(V);
  JeBitsOut(JeHc[Ht * 256 + N], JeHl[Ht * 256 + N]);
  If N > 0 Then
  Begin
    If V < 0 Then V := V - 1;
    JeBitsOut(V, N);
  End;
  { AC }
  Run := 0;
  For K := 1 To 63 Do
  Begin
    V := T[K];
    If V = 0 Then Inc(Run)
    Else
    Begin
      While Run > 15 Do
      Begin
        JeBitsOut(JeHc[(Ht + 1) * 256 + $F0], JeHl[(Ht + 1) * 256 + $F0]);
        Run := Run - 16;
      End;
      N := JeCat(V);
      If N > 10 Then N := 10;
      C := (Run Shl 4) Or N;
      JeBitsOut(JeHc[(Ht + 1) * 256 + C], JeHl[(Ht + 1) * 256 + C]);
      If V < 0 Then V := V - 1;
      JeBitsOut(V, N);
      Run := 0;
    End;
  End;
  If Run > 0 Then JeBitsOut(JeHc[(Ht + 1) * 256], JeHl[(Ht + 1) * 256]);
End;

{ image BGR (lignes de bas en haut, Str octets par ligne) -> JPEG dans O }
Procedure JpegEncode(Src, W, H, Str : LongInt; Var O : TBuf);
Var Mx, My, X, Y, I, J, Px, Py, R, G, B, P, Bi, Sx, Sy : LongInt; Sb : PBytes;
    Yb : Array[0..255] Of LongInt; Cb, Cr : Array[0..255] Of LongInt;
Begin
  JeInitTables;
  JeOut := @O;
  O.N := 0;
  JeAcc := 0; JeBits := 0; JeDc[0] := 0; JeDc[1] := 0; JeDc[2] := 0;
  Sb := PBytes(Src);
  { SOI, APP0 (JFIF) }
  JeW16($FFD8);
  JeW16($FFE0); JeW16(16); JeByte(Ord('J')); JeByte(Ord('F')); JeByte(Ord('I')); JeByte(Ord('F')); JeByte(0);
  JeW16($0101); JeByte(0); JeW16(1); JeW16(1); JeByte(0); JeByte(0);
  { DQT }
  For I := 0 To 1 Do
  Begin
    JeW16($FFDB); JeW16(67); JeByte(I);
    For J := 0 To 63 Do JeByte(JeQt[I * 64 + JpgZz[J]]);
  End;
  { SOF0 }
  JeW16($FFC0); JeW16(17); JeByte(8); JeW16(H); JeW16(W); JeByte(3);
  JeByte(1); JeByte($22); JeByte(0);
  JeByte(2); JeByte($11); JeByte(1);
  JeByte(3); JeByte($11); JeByte(1);
  { DHT }
  JeW16($FFC4); JeW16(31); JeByte($00);
  For I := 0 To 15 Do JeByte(JpgDcLBits[I]);
  For I := 0 To 11 Do JeByte(I);
  JeW16($FFC4); JeW16(181); JeByte($10);
  For I := 0 To 15 Do JeByte(JpgAcLBits[I]);
  For I := 0 To 161 Do JeByte(JpgAcLVal[I]);
  JeW16($FFC4); JeW16(31); JeByte($01);
  For I := 0 To 15 Do JeByte(JpgDcCBits[I]);
  For I := 0 To 11 Do JeByte(I);
  JeW16($FFC4); JeW16(181); JeByte($11);
  For I := 0 To 15 Do JeByte(JpgAcCBits[I]);
  For I := 0 To 161 Do JeByte(JpgAcCVal[I]);
  { SOS }
  JeW16($FFDA); JeW16(12); JeByte(3);
  JeByte(1); JeByte($00); JeByte(2); JeByte($11); JeByte(3); JeByte($11);
  JeByte(0); JeByte(63); JeByte(0);
  For My := 0 To (H + 15) Div 16 - 1 Do
  Begin
    For Mx := 0 To (W + 15) Div 16 - 1 Do
    Begin
      { 16 x 16 points : Y, et Cb/Cr (moyennes 2 x 2 plus loin) }
      For Y := 0 To 15 Do
      Begin
        Py := My * 16 + Y;
        If Py >= H Then Py := H - 1;
        For X := 0 To 15 Do
        Begin
          Px := Mx * 16 + X;
          If Px >= W Then Px := W - 1;
          P := (H - 1 - Py) * Str + Px * 3;
          B := Sb^[P]; G := Sb^[P + 1]; R := Sb^[P + 2];
          Yb[Y * 16 + X] := (77 * R + 150 * G + 29 * B + 128) Div 256;
          Cb[Y * 16 + X] := (-43 * R - 85 * G + 128 * B + 32896) Div 256;
          Cr[Y * 16 + X] := (128 * R - 107 * G - 21 * B + 32896) Div 256;
        End;
      End;
      For Bi := 0 To 3 Do
      Begin
        Sx := (Bi And 1) * 8; Sy := (Bi Shr 1) * 8;
        For Y := 0 To 7 Do
          For X := 0 To 7 Do JeBlk[Y * 8 + X] := Yb[(Sy + Y) * 16 + Sx + X] - 128;
        JeBlock(0);
      End;
      For Y := 0 To 7 Do
        For X := 0 To 7 Do
        Begin
          I := (2 * Y) * 16 + 2 * X;
          JeBlk[Y * 8 + X] := (Cb[I] + Cb[I + 1] + Cb[I + 16] + Cb[I + 17] + 2) Div 4 - 128;
        End;
      JeBlock(1);
      For Y := 0 To 7 Do
        For X := 0 To 7 Do
        Begin
          I := (2 * Y) * 16 + 2 * X;
          JeBlk[Y * 8 + X] := (Cr[I] + Cr[I + 1] + Cr[I + 16] + Cr[I + 17] + 2) Div 4 - 128;
        End;
      JeBlock(2);
    End;
    JpgYield;
  End;
  JeFlush;
  JeW16($FFD9);
End;

{ ==================================================================== }
{ Video : H.264 (profil de base, macroblocs I_PCM) et conteneur MP4     }
{ ==================================================================== }

Var
  HbB : Array[0..127] Of Byte;         { RBSP d'en-tete (SPS, PPS) }
  HbN, HbAcc, HbBits : LongInt;
  HbOut : PBytes;                      { tranche en cours (VidData) }
  HbPos : LongInt;
  Sps, Pps : Array[0..31] Of Byte;
  SpsN, PpsN : LongInt;

{ ecrivain de bits : dans HbOut a HbPos }
Procedure HbPut(V, N : LongInt);
Var I : LongInt;
Begin
  For I := N - 1 DownTo 0 Do
  Begin
    HbAcc := (HbAcc Shl 1) Or ((V Shr I) And 1);
    Inc(HbBits);
    If HbBits = 8 Then
    Begin
      HbOut^[HbPos] := HbAcc And 255; Inc(HbPos);
      HbAcc := 0; HbBits := 0;
    End;
  End;
End;

Procedure HbUe(V : LongInt);
Var N, T : LongInt;
Begin
  T := V + 1; N := 0;
  While (T Shr N) > 1 Do Inc(N);
  HbPut(0, N);
  HbPut(V + 1, N + 1);
End;

Procedure HbTrail;
Begin
  HbPut(1, 1);
  While HbBits <> 0 Do HbPut(0, 1);
End;

{ copie un NAL (en-tete H, RBSP) dans D avec les octets anti-emulation ;
  rend la longueur ecrite }
Function NalCopy(H : LongInt; Src : PBytes; N : LongInt; D : PBytes) : LongInt;
Var I, O, Z : LongInt;
Begin
  D^[0] := H; O := 1; Z := 0;
  For I := 0 To N - 1 Do
  Begin
    If (Z >= 2) And (Src^[I] <= 3) Then
    Begin
      D^[O] := 3; Inc(O); Z := 0;
    End;
    D^[O] := Src^[I]; Inc(O);
    If Src^[I] = 0 Then Inc(Z) Else Z := 0;
  End;
  NalCopy := O;
End;

Procedure MakeSpsPps(W, H : LongInt);
Var Tmp : Array[0..63] Of Byte;
Begin
  HbOut := @Tmp; HbPos := 0; HbAcc := 0; HbBits := 0;
  HbPut(66, 8); HbPut($C0, 8); HbPut(31, 8);
  HbUe(0); HbUe(0); HbUe(2); HbUe(1); HbPut(0, 1);
  HbUe(W Div 16 - 1); HbUe(H Div 16 - 1);
  HbPut(1, 1); HbPut(1, 1); HbPut(0, 1); HbPut(0, 1);
  HbTrail;
  SpsN := NalCopy($67, @Tmp, HbPos, @Sps);
  HbOut := @Tmp; HbPos := 0; HbAcc := 0; HbBits := 0;
  HbUe(0); HbUe(0); HbPut(0, 1); HbPut(0, 1); HbUe(0); HbUe(0); HbUe(0);
  HbPut(0, 1); HbPut(0, 2);
  HbPut(1, 1); HbPut(1, 1); HbPut(1, 1);    { se(0) x 3 }
  HbPut(1, 1); HbPut(0, 1); HbPut(0, 1);
  HbTrail;
  PpsN := NalCopy($68, @Tmp, HbPos, @Pps);
End;

{ une image (VidYuv : Y puis U puis V, 4:2:0) -> echantillon dans VidData }
Procedure VidAddFrame;
Var W, H, Mx, My, X, Y, Need, St, Rb, N : LongInt; Q : PBytes;
Begin
  W := VidW; H := VidH;
  If VidN >= VidMaxFr Then Exit;
  Need := (W Div 16) * (H Div 16) * 400 + 256;
  If VidLen + 2 * Need > VidCap Then Exit;
  { RBSP de la tranche en fin de tampon, puis copie avec anti-emulation }
  Rb := VidCap - Need;
  HbOut := PBytes(VidData + Rb); HbPos := 0; HbAcc := 0; HbBits := 0;
  HbUe(0); HbUe(7); HbUe(0); HbPut(0, 4); HbUe(VidN And 1);
  HbPut(0, 1); HbPut(0, 1);            { no_output_of_prior_pics, long_term_reference }
  HbPut(1, 1);                         { slice_qp_delta se(0) }
  HbUe(1);                             { disable_deblocking_filter_idc }
  For My := 0 To H Div 16 - 1 Do
    For Mx := 0 To W Div 16 - 1 Do
    Begin
      HbUe(25);                        { mb_type I_PCM }
      While HbBits <> 0 Do HbPut(0, 1);
      Q := HbOut;
      For Y := 0 To 15 Do
        For X := 0 To 15 Do
        Begin
          Q^[HbPos] := VidYuv[(My * 16 + Y) * W + Mx * 16 + X]; Inc(HbPos);
        End;
      For Y := 0 To 7 Do
        For X := 0 To 7 Do
        Begin
          Q^[HbPos] := VidYuv[W * H + (My * 8 + Y) * (W Div 2) + Mx * 8 + X]; Inc(HbPos);
        End;
      For Y := 0 To 7 Do
        For X := 0 To 7 Do
        Begin
          Q^[HbPos] := VidYuv[W * H + (W * H) Div 4 + (My * 8 + Y) * (W Div 2) + Mx * 8 + X]; Inc(HbPos);
        End;
    End;
  HbTrail;
  N := NalCopy($65, HbOut, HbPos, PBytes(VidData + VidLen + 4));
  S32B(PBytes(VidData), VidLen, N);
  VidSize[VidN] := N + 4;
  VidLen := VidLen + N + 4;
  Inc(VidN);
End;

{ image de l'apercu (BGR) -> VidYuv (BT.601, 16..235), recadree au
  centre aux proportions de VidW x VidH }
Procedure FrameToYuv(Src, SW, SH : LongInt);
Var Str, X, Y, Sx, Sy, Cw, Ch, X0, Y0, P, R, G, B, W, H, I, J, Su, Sv : LongInt; Sb : PBytes;
Begin
  W := VidW; H := VidH;
  Str := (SW * 3 + 3) And Not 3;
  Sb := PBytes(Src);
  { zone source aux proportions de la video }
  Cw := SW; Ch := SW * H Div W;
  If Ch > SH Then Begin Ch := SH; Cw := SH * W Div H; End;
  X0 := (SW - Cw) Div 2; Y0 := (SH - Ch) Div 2;
  For Y := 0 To H - 1 Do
  Begin
    Sy := Y0 + Y * Ch Div H;
    For X := 0 To W - 1 Do
    Begin
      Sx := X0 + X * Cw Div W;
      P := (SH - 1 - Sy) * Str + Sx * 3;
      B := Sb^[P]; G := Sb^[P + 1]; R := Sb^[P + 2];
      VidYuv[Y * W + X] := 16 + (66 * R + 129 * G + 25 * B + 128) Div 256;
    End;
  End;
  For Y := 0 To H Div 2 - 1 Do
    For X := 0 To W Div 2 - 1 Do
    Begin
      Su := 0; Sv := 0;
      For J := 0 To 1 Do
        For I := 0 To 1 Do
        Begin
          Sy := Y0 + (2 * Y + J) * Ch Div H; Sx := X0 + (2 * X + I) * Cw Div W;
          P := (SH - 1 - Sy) * Str + Sx * 3;
          B := Sb^[P]; G := Sb^[P + 1]; R := Sb^[P + 2];
          Su := Su + (-38 * R - 74 * G + 112 * B + 32768 + 128) Div 256;
          Sv := Sv + (112 * R - 94 * G - 18 * B + 32768 + 128) Div 256;
        End;
      VidYuv[W * H + Y * (W Div 2) + X] := Su Div 4;
      VidYuv[W * H + (W * H) Div 4 + Y * (W Div 2) + X] := Sv Div 4;
    End;
End;

{ demarre l'enregistrement (le fil de calcul ajoute les images) }
Function VidStart(Round_ : Boolean; MaxMs : LongInt) : Boolean;
Var N : LongInt;
Begin
  VidStart := False;
  If Not CamRunning Then Exit;
  VidRound := Round_;
  If Round_ Then Begin VidW := 240; VidH := 240; End Else Begin VidW := 320; VidH := 240; End;
  N := VidMaxFr * ((VidW Div 16) * (VidH Div 16) * 400 + 300) + 2 * 1024 * 1024;
  If (VidData = 0) Or (VidCap < N) Then
  Begin
    If VidData <> 0 Then Dummy0 := DosFreeMem(VidData);
    VidData := 0;
    If DosAllocMem(LongInt(@VidData), N, $13) <> 0 Then VidData := 0;
    If VidData = 0 Then Exit;
    VidCap := N;
  End;
  MakeSpsPps(VidW, VidH);
  VidN := 0; VidLen := 0; VidDone := False;
  VidMaxMs := MaxMs;
  VidT0 := MsNow; VidLast := VidT0 - 1000;
  VidRec := True;
  VidStart := True;
End;

{ ---- conteneur MP4 ---- }

Procedure BW32(Var B : TBuf; V : LongInt);
Var T : Array[0..3] Of Byte;
Begin
  S32B(@T, 0, V); BufAdd(B, @T, 4);
End;

Procedure BW16(Var B : TBuf; V : LongInt);
Var T : Array[0..1] Of Byte;
Begin
  T[0] := (V Shr 8) And 255; T[1] := V And 255; BufAdd(B, @T, 2);
End;

Procedure BW8(Var B : TBuf; V : LongInt);
Var T : Array[0..0] Of Byte;
Begin
  T[0] := V And 255; BufAdd(B, @T, 1);
End;

Procedure BZero(Var B : TBuf; N : LongInt);
Var I : LongInt;
Begin
  For I := 1 To N Do BW8(B, 0);
End;

Function BoxOpen(Var B : TBuf; Const T : String) : LongInt;
Var I : LongInt;
Begin
  BoxOpen := B.N;
  BW32(B, 0);
  For I := 1 To 4 Do BW8(B, Ord(T[I]));
End;

Procedure BoxClose(Var B : TBuf; O : LongInt);
Begin
  S32B(B.P, O, B.N - O);
End;

Procedure Matrix(Var B : TBuf);
Begin
  BW32(B, $00010000); BW32(B, 0); BW32(B, 0);
  BW32(B, 0); BW32(B, $00010000); BW32(B, 0);
  BW32(B, 0); BW32(B, 0); BW32(B, $40000000);
End;

{ fichier MP4 complet (moov avant mdat) des images enregistrees ; Dur :
  duree en millisecondes }
Procedure Mp4Build(Var B : TBuf; Var Dur : LongInt);
Var Moov, Trak, Mdia, Minf, Stbl, Stsd, Avc1, AvcC, O, I, Delta, Stco, Dref : LongInt; Hn : String[16];
Begin
  Hn := 'VideoHandler';
  B.N := 0;
  Delta := 1000 Div VidFps;
  Dur := VidN * Delta;
  O := BoxOpen(B, 'ftyp');
  BW32(B, $69736F6D); BW32(B, 512);                       { isom }
  BW32(B, $69736F6D); BW32(B, $69736F32); BW32(B, $61766331); BW32(B, $6D703431);
  BoxClose(B, O);
  Moov := BoxOpen(B, 'moov');
  O := BoxOpen(B, 'mvhd');
  BW32(B, 0); BW32(B, 0); BW32(B, 0); BW32(B, 1000); BW32(B, Dur);
  BW32(B, $00010000); BW16(B, $0100); BZero(B, 10);
  Matrix(B);
  BZero(B, 24);
  BW32(B, 2);
  BoxClose(B, O);
  Trak := BoxOpen(B, 'trak');
  O := BoxOpen(B, 'tkhd');
  BW32(B, 3); BW32(B, 0); BW32(B, 0); BW32(B, 1); BW32(B, 0); BW32(B, Dur);
  BZero(B, 8); BW16(B, 0); BW16(B, 0); BW16(B, 0); BW16(B, 0);
  Matrix(B);
  BW32(B, VidW Shl 16); BW32(B, VidH Shl 16);
  BoxClose(B, O);
  Mdia := BoxOpen(B, 'mdia');
  O := BoxOpen(B, 'mdhd');
  BW32(B, 0); BW32(B, 0); BW32(B, 0); BW32(B, 1000); BW32(B, Dur); BW16(B, $55C4); BW16(B, 0);
  BoxClose(B, O);
  O := BoxOpen(B, 'hdlr');
  BW32(B, 0); BW32(B, 0); BW32(B, $76696465); BZero(B, 12);
  For I := 1 To Length(Hn) Do BW8(B, Ord(Hn[I]));
  BW8(B, 0);
  BoxClose(B, O);
  Minf := BoxOpen(B, 'minf');
  O := BoxOpen(B, 'vmhd');
  BW32(B, 1); BW16(B, 0); BW16(B, 0); BW16(B, 0); BW16(B, 0);
  BoxClose(B, O);
  O := BoxOpen(B, 'dinf');
  Dref := BoxOpen(B, 'dref');
  BW32(B, 0); BW32(B, 1);
  I := BoxOpen(B, 'url '); BW32(B, 1); BoxClose(B, I);
  BoxClose(B, Dref);
  BoxClose(B, O);
  Stbl := BoxOpen(B, 'stbl');
  Stsd := BoxOpen(B, 'stsd');
  BW32(B, 0); BW32(B, 1);
  Avc1 := BoxOpen(B, 'avc1');
  BZero(B, 6); BW16(B, 1); BZero(B, 16);
  BW16(B, VidW); BW16(B, VidH);
  BW32(B, $00480000); BW32(B, $00480000); BW32(B, 0); BW16(B, 1);
  BZero(B, 32);
  BW16(B, $0018); BW16(B, $FFFF);
  AvcC := BoxOpen(B, 'avcC');
  BW8(B, 1); BW8(B, 66); BW8(B, $C0); BW8(B, 31); BW8(B, $FF); BW8(B, $E1);
  BW16(B, SpsN); BufAdd(B, @Sps, SpsN);
  BW8(B, 1); BW16(B, PpsN); BufAdd(B, @Pps, PpsN);
  BoxClose(B, AvcC);
  BoxClose(B, Avc1);
  BoxClose(B, Stsd);
  O := BoxOpen(B, 'stts');
  BW32(B, 0); BW32(B, 1); BW32(B, VidN); BW32(B, Delta);
  BoxClose(B, O);
  O := BoxOpen(B, 'stsc');
  BW32(B, 0); BW32(B, 1); BW32(B, 1); BW32(B, VidN); BW32(B, 1);
  BoxClose(B, O);
  O := BoxOpen(B, 'stsz');
  BW32(B, 0); BW32(B, 0); BW32(B, VidN);
  For I := 0 To VidN - 1 Do BW32(B, VidSize[I]);
  BoxClose(B, O);
  O := BoxOpen(B, 'stco');
  BW32(B, 0); BW32(B, 1);
  Stco := B.N;
  BW32(B, 0);
  BoxClose(B, O);
  BoxClose(B, Stbl);
  BoxClose(B, Minf);
  BoxClose(B, Mdia);
  BoxClose(B, Trak);
  BoxClose(B, Moov);
  { mdat }
  BW32(B, VidLen + 8);
  BW8(B, Ord('m')); BW8(B, Ord('d')); BW8(B, Ord('a')); BW8(B, Ord('t'));
  S32B(B.P, Stco, B.N);
  BufAdd(B, PBytes(VidData), VidLen);
End;

{ ==================================================================== }
{ Fil de calcul : flux de la camera, decodage, photo, video, visionneuse }
{ ==================================================================== }

Procedure DecodeFrame;
Var B, Sc, W, H, W2, H2, R : LongInt;
Begin
  B := 1 - Front;
  If BgrBuf[B] = 0 Then Exit;
  RealSize(W, H);
  Sc := 1;
  While ((W + Sc - 1) Div Sc > PrvMaxW) And (Sc < 8) Do Sc := Sc * 2;
  W2 := (W + Sc - 1) Div Sc; H2 := (H + Sc - 1) Div Sc;
  If W2 > PrvMaxW Then W2 := PrvMaxW;
  If H2 > PrvMaxH Then H2 := PrvMaxH;
  If (W2 < 1) Or (H2 < 1) Then Exit;
  R := Convert(BgrBuf[B], W, H, Sc, W2, H2);
  If R >= 0 Then
  Begin
    BgrW[B] := W2; BgrH[B] := H2;
    Front := B;
    Inc(FrameSeq);
  End;
End;

{ photo : image en taille reelle -> JPEG (PhotoJpg) }
Procedure DoPhoto;
Var W, H, St, A, R : LongInt;
Begin
  PhotoRc := -1;
  If (RawLen > 0) And (RawBuf <> 0) Then
  Begin
    RealSize(W, H);
    If (W > 0) And (H > 0) And (W <= 2048) And (H <= 2048) Then
    Begin
      St := (W * 3 + 3) And Not 3;
      A := 0;
      If DosAllocMem(LongInt(@A), St * H, $13) <> 0 Then A := 0;
      If A <> 0 Then
      Begin
        FillChar(PBytes(A)^, St * H, 0);
        R := Convert(A, W, H, 1, W, H);
        If R >= 0 Then
        Begin
          JpegEncode(A, W, H, St, PhotoJpg);
          PhotoRc := 0;
        End
        Else PhotoRc := -4;
        Dummy0 := DosFreeMem(A);
      End
      Else PhotoRc := -7;
    End;
  End;
  PhotoReq := 0;
  PhotoDone := 1;
End;

{ visionneuse : JPEG (ViewSrc) -> BGR reduit pour tenir dans 600 x 400 }
Procedure DoView;
Var W, H, Cp, Sp, Sc, W2, H2, St, R : LongInt;
Begin
  ViewRc := JpgInfo(LongInt(ViewSrc.P), ViewSrc.N, W, H, Cp, Sp);
  If ViewRc = 0 Then
  Begin
    Sc := 1;
    While (((W + Sc - 1) Div Sc > 600) Or ((H + Sc - 1) Div Sc > 400)) And (Sc < 8) Do Sc := Sc * 2;
    W2 := (W + Sc - 1) Div Sc; H2 := (H + Sc - 1) Div Sc;
    If W2 > 600 Then W2 := 600;
    If H2 > 400 Then H2 := 400;
    St := (W2 * 3 + 3) And Not 3;
    If ViewBgr <> 0 Then Dummy0 := DosFreeMem(ViewBgr);
    ViewBgr := 0;
    If DosAllocMem(LongInt(@ViewBgr), St * H2 + 16, $13) <> 0 Then ViewBgr := 0;
    If ViewBgr = 0 Then ViewRc := -7
    Else
    Begin
      FillChar(PBytes(ViewBgr)^, St * H2, 0);
      R := JpgDecode(LongInt(ViewSrc.P), ViewSrc.N, ViewBgr, St, W2, H2, Sc, JPG_FL_BOTTOMUP);
      If R < 0 Then ViewRc := R Else Begin ViewW := W2; ViewH := H2; End;
    End;
  End;
  ViewReq := 0;
  ViewDone := 1;
End;

{ image BMP 24 bits (BmpSrc) -> JPEG (PhotoJpg) }
Procedure DoBmp;
Var W, H, Off, St, Bpp : LongInt; P : PBytes;
Begin
  BmpRc := -1;
  P := BmpSrc.P;
  If (BmpSrc.N > 54) And (P^[0] = Ord('B')) And (P^[1] = Ord('M')) Then
  Begin
    Off := G32L(P, 10); W := G32L(P, 18); H := G32L(P, 22);
    Bpp := P^[28] Or (P^[29] Shl 8);
    St := (W * 3 + 3) And Not 3;
    If (Bpp = 24) And (W > 0) And (H > 0) And (W <= 4096) And (H <= 4096) And (Off + St * H <= BmpSrc.N) Then
    Begin
      JpegEncode(LongInt(@P^[Off]), W, H, St, PhotoJpg);
      BmpRc := 0;
    End
    Else BmpRc := -2;
  End;
  BmpReq := 0;
  BmpDone := 1;
End;

Procedure WkStep;
Var C, R, N, T, B : LongInt;
Begin
  If PhotoReq <> 0 Then DoPhoto;
  If ViewReq <> 0 Then DoView;
  If BmpReq <> 0 Then DoBmp;
  If (WkRun = 0) Or (WkCam < 0) Then Exit;
  C := WkCam;
  R := CC(FPoll, C, 0, 0, 0);
  If R < 0 Then
  Begin
    CamErr := R; WkRun := 0;
    Exit;
  End;
  If R = 0 Then Exit;
  N := CC(FGetFrame, C, RawBuf, RawCap, LongInt(@FrI));
  If N < 0 Then
  Begin
    If Not GrowRaw(-N + 65536) Then Exit;
    N := CC(FGetFrame, C, RawBuf, RawCap, LongInt(@FrI));
  End;
  If N <= 0 Then Exit;
  RawLen := N; RawFmt := FrI[1]; RawW := FrI[2]; RawH := FrI[3];
  DecodeFrame;
  { video : une image tous les 1000 / VidFps ms }
  If VidRec Then
  Begin
    T := MsNow;
    If T - VidLast >= 1000 Div VidFps Then
    Begin
      VidLast := T;
      B := Front;
      If (BgrW[B] > 0) And (BgrH[B] > 0) Then
      Begin
        FrameToYuv(BgrBuf[B], BgrW[B], BgrH[B]);
        VidAddFrame;
      End;
    End;
    If (VidN >= VidMaxFr) Or (T - VidT0 >= VidMaxMs) Then
    Begin
      VidRec := False; VidDone := True;
    End;
  End;
End;

Function WkThread(Arg : LongInt) : LongInt;
Begin
  WkThread := 0;
  While WkQuit = 0 Do
  Begin
    WkStep;
    If WkRun <> 0 Then Dummy0 := DosSleep(4) Else Dummy0 := DosSleep(30);
  End;
  WkDone := 1;
End;

Procedure WkInit;
Var WTid, K : LongInt;
Begin
  JpgInitTables;
  JeInitTables;
  For K := 0 To 1 Do
  Begin
    BgrBuf[K] := 0;
    If DosAllocMem(LongInt(@BgrBuf[K]), PrvMaxW * PrvMaxH * 3 + 4096, $13) <> 0 Then BgrBuf[K] := 0;
    BgrW[K] := 0; BgrH[K] := 0;
  End;
  Dummy0 := GrowRaw(1024 * 1024);
  BufInit(PhotoJpg); BufInit(ViewSrc); BufInit(BmpSrc); BufInit(Mp4);
  WkCam := -1; WkRun := 0;
  WTid := 0;
  Dummy0 := DosCreateThread(LongInt(@WTid), LongInt(@WkThread), 0, 0, 65536);
End;

{ ==================================================================== }
{ Interface de Presentation Manager                                     }
{ ==================================================================== }

Const
  WC_LISTBOX = $FFFF0007;
  LM_QUERYITEMCOUNT = $0160; LM_SETTOPINDEX = $0162;
  EM_QUERYSEL = $0141; EM_SETSEL = $0142;
  CS_SIZEREDRAW = 4;
  ClrDGray = $606060; ClrChat = $B8CCD8; ClrOutB = $DCF8C6; ClrLink = $0050A0;
  ClrSel = $000080; ClrHead = $E8E8E8;
  { commandes (menus) }
  CM_CONNECT = 101; CM_LOGOUT = 102; CM_SAVECONV = 103; CM_QUIT = 104; CM_SAVEPHOTO = 105;
  CM_REFRESH = 121; CM_OLDER = 122; CM_READ = 123; CM_SENDFILE = 124; CM_FIND = 125;
  CM_NEXTDLG = 126; CM_PREVDLG = 127; CM_OPENSEL = 128; CM_VIEWPHOTO = 129;
  CM_CAMERA = 141; CM_SNAP = 142; CM_VIDMSG = 143;
  CM_SETTINGS = 161; CM_SOUND = 162; CM_LOGWIN = 163;
  CM_HELPAPI = 181; CM_HELPUSE = 182; CM_ABOUT = 183;
  SM_FILE = 90; SM_CONV = 91; SM_CAM = 92; SM_OPT = 93; SM_HELP = 94;
  { controles }
  ID_INPUT = 20; ID_SEND = 21; ID_LISTSB = 22; ID_MSGSB = 23;
  ID_CPHOTO = 301; ID_CVIDEO = 302; ID_CCLOSE = 303; ID_CROUND = 304;
  { boites }
  DK_INPUT = 1; DK_SETTINGS = 2; DK_TEXT = 3;
  { lignes de la conversation }
  MaxRows = 8000;
  RK_DATE = 1; RK_HEAD = 2; RK_TEXT = 3; RK_MEDIA = 4; RK_MORE = 5; RK_SVC = 6;
  RF_FIRST = 1; RF_LAST = 2; RF_OUT = 4;
  { dimensions }
  StH = 22; InH = 34; HdH = 30; SbW = 16; ItH = 40;

Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Var
  Hab, Hmq : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Frame, Inp, SendBtn, ListSb, MsgSb, MenuBar, PopH : LongInt;
  SubH : Array[0..4] Of LongInt;
  CW, CH, PaintH, LW : LongInt;
  TxtBuf : Array[0..299] Of Byte;
  UiDepth : LongInt;
  InModal : Boolean;
  { liste des conversations }
  ListTop, ListSel : LongInt;
  { lignes de la conversation }
  RowK, RowM, RowO, RowL, RowY, RowH, RowBX, RowBW, RowFl : Array[0..MaxRows - 1] Of LongInt;
  RowN, TotH, ScrollY, BuiltW : LongInt;
  LastDlgShown : LongInt;
  PendMenu : LongInt;
  { journal }
  LogL : Array[0..399] Of String[120];
  LogTotal, LogShown : LongInt;
  LogFrame, LogWnd, LogLb : LongInt;
  { camera }
  CamFrame, CamWnd, CamPhotoBtn, CamVidBtn, CamRoundChk, CamCloseBtn : LongInt;
  CamSeen, CamWait : LongInt;          { CamWait : 1 photo, 2 video }
  CamRecS : LongInt;                   { secondes affichees (REC) }
  CamMsg : String[80];
  CamBmi, ViewBmi : Array[0..3] Of LongInt;
  { visionneuse }
  ViewFrame, ViewWnd, ViewWait : LongInt;
  ViewTitle : String[80];
  { envoi d'un fichier BMP }
  BmpWait : Boolean;
  BmpCaption : String;
  BmpEnt : LongInt;
  { boites }
  DlgFrm, DlgWnd, DlgKind, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..15] Of LongInt;
  DVal : Array[0..15] Of String;
  DChk : Array[0..15] Of Boolean;
  DSel : Array[0..15] Of LongInt;
  DIsEdit, DIsChk, DIsCombo : Array[0..15] Of Boolean;
  DFocus : LongInt;
  DText : Array[0..23] Of String[90];
  DTextN : LongInt;

{ ---- verrou de la fenetre (le fil reseau le prend hors des attentes) ---- }

Procedure UiEnter;
Begin
  If UiDepth = 0 Then BigLock;
  Inc(UiDepth);
End;

Procedure UiLeave;
Begin
  Dec(UiDepth);
  If UiDepth <= 0 Then
  Begin
    UiDepth := 0;
    BigUnlock;
  End;
End;

{ boucle modale : le verrou est rendu pendant l'attente }
Function UiFree : LongInt;
Begin
  UiFree := UiDepth;
  If UiDepth > 0 Then BigUnlock;
  UiDepth := 0;
End;

Procedure UiBack(D : LongInt);
Begin
  If D > 0 Then BigLock;
  UiDepth := D;
End;

{ ---- utilitaires ---- }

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

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or (B Shl 16);
End;

Function Two(V : LongInt) : String;
Begin
  If V < 10 Then Two := '0' + IStr(V) Else Two := IStr(V);
End;

Function SInt(S : String; Df : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(TrimS(S), V, E);
  If E <> 0 Then V := Df;
  SInt := V;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
End;

{ ---- dates (heure locale : date du serveur - TOff) ---- }

Procedure CivilOf(T : LongInt; Var Y, M, D : LongInt);
Var Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z_ := T Div 86400;
  If (T < 0) And (T Mod 86400 <> 0) Then Dec(Z_);
  Z_ := Z_ + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

Function LocalT(T : LongInt) : LongInt;
Begin
  LocalT := T - TOff;
End;

Function HourOf(T : LongInt) : String;
Var S : LongInt;
Begin
  S := LocalT(T) Mod 86400;
  If S < 0 Then S := S + 86400;
  HourOf := Two(S Div 3600) + ':' + Two((S Div 60) Mod 60);
End;

Const
  MonthN : Array[1..12] Of String[10] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');

Function DayText(T : LongInt) : String;
Var Y, M, D, Ty, Tm, Td : LongInt;
Begin
  CivilOf(LocalT(T), Y, M, D);
  CivilOf(LocalT(UnixNow), Ty, Tm, Td);
  If (Y = Ty) And (M = Tm) And (D = Td) Then DayText := 'Aujourd''hui'
  Else If Y = Ty Then DayText := IStr(D) + ' ' + MonthN[M]
  Else DayText := IStr(D) + ' ' + MonthN[M] + ' ' + IStr(Y);
End;

{ date courte de la liste : heure aujourd'hui, sinon jj/mm }
Function ShortDate(T : LongInt) : String;
Var Y, M, D, Ty, Tm, Td : LongInt;
Begin
  If T <= 0 Then Begin ShortDate := ''; Exit; End;
  CivilOf(LocalT(T), Y, M, D);
  CivilOf(LocalT(UnixNow), Ty, Tm, Td);
  If (Y = Ty) And (M = Tm) And (D = Td) Then ShortDate := HourOf(T)
  Else If Y = Ty Then ShortDate := Two(D) + '/' + Two(M)
  Else ShortDate := Two(D) + '/' + Two(M) + '/' + Two(Y Mod 100);
End;

Function DayNum(T : LongInt) : LongInt;
Var L : LongInt;
Begin
  L := LocalT(T);
  If L < 0 Then L := 0;
  DayNum := L Div 86400;
End;

{ ---- fichiers ---- }

Function WriteFile(Const Name : String; P : PBytes; N : LongInt) : Boolean;
Var F : File; Got : LongInt;
Begin
  WriteFile := False;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  Got := 0;
  If N > 0 Then BlockWrite(F, P^, N, Got);
  Close(F);
  If IOResult <> 0 Then;
  WriteFile := Got = N;
End;

Function ReadFile(Const Name : String; Var B : TBuf) : Boolean;
Var F : File; Got, Sz : LongInt;
Begin
  ReadFile := False;
  B.N := 0;
  Assign(F, Name);
  Reset(F, 1);
  If IOResult <> 0 Then Exit;
  Sz := FileSize(F);
  If (Sz <= 0) Or (Sz > 40 * 1024 * 1024) Then
  Begin
    Close(F); If IOResult <> 0 Then; Exit;
  End;
  BufNeed(B, Sz);
  If B.Cap < Sz Then
  Begin
    Close(F); If IOResult <> 0 Then; Exit;
  End;
  Got := 0;
  BlockRead(F, B.P^, Sz, Got);
  Close(F);
  If IOResult <> 0 Then;
  B.N := Got;
  ReadFile := Got = Sz;
End;

{ premier nom libre C:\TELEGRAM\<Base>nnn.<Ext> }
Function FreeName(Const Base, Ext : String) : String;
Var I : LongInt; S : String;
Begin
  MakeDir(SesDir);
  S := '';
  For I := 1 To 999 Do
  Begin
    S := SesDir + '\' + Base + Copy(IStr(1000 + I), 2, 3) + '.' + Ext;
    If Not FileExists(S) Then Break;
  End;
  FreeName := S;
End;

{ largeur et hauteur d'un JPEG (marqueurs SOFn) ; faux si ce n'en est pas un }
Function JpegDims(P : PBytes; N : LongInt; Var W, H : LongInt) : Boolean;
Var I, M, L : LongInt;
Begin
  JpegDims := False;
  W := 0; H := 0;
  If (N < 4) Or (P^[0] <> $FF) Or (P^[1] <> $D8) Then Exit;
  I := 2;
  While I + 9 < N Do
  Begin
    If P^[I] <> $FF Then Exit;
    M := P^[I + 1];
    If M = $FF Then Begin Inc(I); Continue; End;
    L := (P^[I + 2] Shl 8) Or P^[I + 3];
    If (M >= $C0) And (M <= $CF) And (M <> $C4) And (M <> $C8) And (M <> $CC) Then
    Begin
      H := (P^[I + 5] Shl 8) Or P^[I + 6];
      W := (P^[I + 7] Shl 8) Or P^[I + 8];
      JpegDims := (W > 0) And (H > 0);
      Exit;
    End;
    I := I + 2 + L;
  End;
End;

{ ---- journal du protocole ---- }

Procedure ProtoLog(Const S : String);
Var Dt : Array[0..11] Of Byte;
Begin
  If TestMode Then Log(S);
  Dummy0 := DosGetDateTime(LongInt(@Dt));
  LogL[LogTotal Mod 400] := Copy(Two(Dt[0]) + ':' + Two(Dt[1]) + ':' + Two(Dt[2]) + '  ' + S, 1, 120);
  Inc(LogTotal);
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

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

Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := ClrHi; B := ClrShadow; End Else Begin A := ClrShadow; B := ClrHi; End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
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

{ couleur d'un correspondant (d'apres son identifiant) }
Function PeerClr(E : LongInt) : LongInt;
Const Pal : Array[0..6] Of LongInt = ($C03030, $D07000, $8040B0, $208020, $2070C0, $C02080, $008080);
Var V : LongInt;
Begin
  If (E < 0) Or (E >= EntN) Then Begin PeerClr := ClrShadow; Exit; End;
  V := Ents^[E].Id.Lo And $7FFFFFFF;
  PeerClr := Pal[V Mod 7];
End;

Function Initial(E : LongInt) : String;
Var S : String;
Begin
  S := EntLabel(E);
  If S = '' Then S := '?';
  Initial := UpCase(S[1]);
End;

{ avatar : carre arrondi de couleur avec l'initiale }
Procedure Avatar(Hps, X, Y, Sz, E : LongInt);
Var C : LongInt;
Begin
  C := PeerClr(E);
  Bar(Hps, X + 1, Y, X + Sz - 1, Y + Sz, C);
  Bar(Hps, X, Y + 1, X + Sz, Y + Sz - 1, C);
  DrawTxt(Hps, X + (Sz - ChW) Div 2, Y + (Sz - 16) Div 2 + 1, Initial(E), ClrWhite);
End;

{ ---- disposition ---- }

Function ChatX0 : LongInt;
Begin
  ChatX0 := LW + 3;
End;

Function ChatX1 : LongInt;
Begin
  ChatX1 := CW - SbW;
End;

Function ChatTop : LongInt;
Begin
  ChatTop := HdH;
End;

Function ChatBot : LongInt;
Begin
  ChatBot := CH - StH - InH;
End;

Function ListRows : LongInt;
Begin
  ListRows := MaxL(1, (CH - StH - HdH) Div ItH);
End;

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; X, Y : LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy0 := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  If CW >= 760 Then LW := 250 Else LW := 206;
  If Inp = 0 Then Exit;
  { saisie et bouton (coordonnees de PM : vers le haut) }
  X := ChatX0 + 4; Y := StH + 6;
  Dummy0 := WinSetWindowPos(Inp, 0, X, Y, MaxL(40, CW - X - 104), 22, SWP_MOVE Or SWP_SIZE);
  Dummy0 := WinSetWindowPos(SendBtn, 0, CW - 96, Y - 2, 90, 26, SWP_MOVE Or SWP_SIZE);
  Dummy0 := WinSetWindowPos(ListSb, 0, LW - SbW, StH, SbW, CH - StH - HdH, SWP_MOVE Or SWP_SIZE);
  Dummy0 := WinSetWindowPos(MsgSb, 0, CW - SbW, StH + InH, SbW, CH - StH - InH - HdH, SWP_MOVE Or SWP_SIZE);
End;

{ ==================================================================== }
{ Lignes de la conversation                                             }
{ ==================================================================== }

Function CurIsGroup : Boolean;
Begin
  CurIsGroup := False;
  If (CurDlg < 0) Or (CurDlg >= DlgN) Then Exit;
  CurIsGroup := Ents^[Dlgs[CurDlg].E].K <> EK_USER;
End;

Function CurIsBcast : Boolean;
Begin
  CurIsBcast := False;
  If (CurDlg < 0) Or (CurDlg >= DlgN) Then Exit;
  CurIsBcast := (Ents^[Dlgs[CurDlg].E].K = EK_CHANNEL) And Ents^[Dlgs[CurDlg].E].Bcast;
End;

Procedure RowAdd(K, M, O, L, H : LongInt; Var Y : LongInt);
Begin
  If RowN >= MaxRows Then Exit;
  RowK[RowN] := K; RowM[RowN] := M; RowO[RowN] := O; RowL[RowN] := L;
  RowY[RowN] := Y; RowH[RowN] := H; RowBX[RowN] := 0; RowBW[RowN] := 0; RowFl[RowN] := 0;
  Y := Y + H;
  Inc(RowN);
End;

Function MediaLine(Var R : TMsg) : String;
Var S : String;
Begin
  S := R.MInfo;
  If R.MK = MK_PHOTO Then
  Begin
    If R.Id <> 0 Then S := S + ' - double-clic pour l''afficher';
  End
  Else If (R.MK = MK_VIDEO) Or (R.MK = MK_ROUND) Or (R.MK = MK_VOICE) Then
    S := S + ' (lecture non prise en charge)';
  MediaLine := '[' + S + ']';
End;

Function TimeLabel(Var R : TMsg) : String;
Begin
  If R.Id = 0 Then TimeLabel := 'envoi'
  Else TimeLabel := HourOf(R.Date);
End;

{ decoupe le texte et place les bulles ; W : largeur de la zone }
Procedure BuildRows;
Var I, Y, MaxC, Day, LastDay, PrevFrom, PrevDate, Start, O, Rem, L, K, Brk, MaxLen, LastLen,
    Bw, Pw, TlW, J : LongInt;
    Named : Boolean; S : String;
Begin
  RowN := 0; Y := 8;
  Pw := ChatX1 - ChatX0;
  BuiltW := Pw;
  MaxC := (Pw * 3 Div 4 - 20) Div ChW;
  If MaxC < 12 Then MaxC := 12;
  If (CurDlg < 0) Or (Not LoggedIn) Then Begin TotH := 0; Exit; End;
  If HistMore Then RowAdd(RK_MORE, -1, 0, 0, 26, Y);
  LastDay := -1; PrevFrom := -2; PrevDate := 0;
  For I := 0 To MsgN - 1 Do
  Begin
    If RowN >= MaxRows - 40 Then Break;
    Day := DayNum(Msgs^[I].Date);
    If Day <> LastDay Then
    Begin
      RowAdd(RK_DATE, I, 0, 0, 28, Y);
      LastDay := Day; PrevFrom := -2;
    End;
    If Msgs^[I].MK = MK_SERVICE Then
    Begin
      RowAdd(RK_SVC, I, Msgs^[I].TOfs, MinL(Msgs^[I].TLen, 90), 22, Y);
      PrevFrom := -2;
      Continue;
    End;
    Start := RowN;
    Named := (Not Msgs^[I].Out) And CurIsGroup And Not CurIsBcast And
      ((Msgs^[I].From <> PrevFrom) Or (Msgs^[I].Date - PrevDate > 600));
    If CurIsBcast And (Msgs^[I].From <> PrevFrom) Then Named := True;
    MaxLen := 0;
    If Named Then
    Begin
      RowAdd(RK_HEAD, I, 0, 0, 16, Y);
      MaxLen := MinL(Length(EntLabel(Msgs^[I].From)), MaxC);
    End;
    { texte : coupe aux retours a la ligne et aux espaces }
    O := Msgs^[I].TOfs; Rem := Msgs^[I].TLen;
    LastLen := 0;
    While Rem > 0 Do
    Begin
      L := 0; Brk := -1;
      While (L < Rem) And (L < MaxC) And (Txt^[O + L] <> 10) Do
      Begin
        If Txt^[O + L] = 32 Then Brk := L;
        Inc(L);
      End;
      K := L;
      If (L < Rem) And (L = MaxC) And (Txt^[O + L] <> 10) And (Brk > 0) Then K := Brk + 1;
      J := K;
      While (J > 0) And ((Txt^[O + J - 1] = 32) Or (Txt^[O + J - 1] = 13)) Do Dec(J);
      RowAdd(RK_TEXT, I, O, J, 16, Y);
      If J > MaxLen Then MaxLen := J;
      LastLen := J;
      O := O + K; Rem := Rem - K;
      If (Rem > 0) And (Txt^[O] = 10) Then Begin Inc(O); Dec(Rem); End;
      If RowN >= MaxRows - 40 Then Break;
    End;
    If (Msgs^[I].MInfo <> '') Or ((Msgs^[I].MK <> MK_NONE) And (Msgs^[I].MK <> MK_SERVICE)) Then
    Begin
      S := MediaLine(Msgs^[I]);
      L := MinL(Length(S), MaxC);
      RowAdd(RK_MEDIA, I, 0, L, 16, Y);
      If L > MaxLen Then MaxLen := L;
      LastLen := L;
    End;
    If RowN = Start + Ord(Named) Then
    Begin
      RowAdd(RK_TEXT, I, Msgs^[I].TOfs, 0, 16, Y);
      LastLen := 0;
    End;
    { l'heure a droite de la derniere ligne, sinon sur une ligne de plus }
    TlW := Length(TimeLabel(Msgs^[I])) + 2;
    If LastLen + TlW > MaxC Then
    Begin
      RowAdd(RK_TEXT, I, Msgs^[I].TOfs, 0, 16, Y);
      LastLen := 0;
    End;
    If LastLen + TlW > MaxLen Then MaxLen := LastLen + TlW;
    Bw := MaxLen * ChW + 16;
    For J := Start To RowN - 1 Do
    Begin
      If Msgs^[I].Out Then RowBX[J] := Pw - 14 - Bw Else RowBX[J] := 12;
      RowBW[J] := Bw;
      RowY[J] := RowY[J] + 4;
      If Msgs^[I].Out Then RowFl[J] := RowFl[J] Or RF_OUT;
    End;
    If RowN > Start Then
    Begin
      RowFl[Start] := RowFl[Start] Or RF_FIRST;
      RowFl[RowN - 1] := RowFl[RowN - 1] Or RF_LAST;
    End;
    Y := Y + 8 + 6;
    PrevFrom := Msgs^[I].From; PrevDate := Msgs^[I].Date;
  End;
  TotH := Y + 4;
End;

Function PaneH : LongInt;
Begin
  PaneH := MaxL(1, ChatBot - ChatTop);
End;

Function MaxScrollY : LongInt;
Begin
  MaxScrollY := MaxL(0, TotH - PaneH);
End;

Procedure SyncScroll;
Var M, V : LongInt;
Begin
  If MsgSb = 0 Then Exit;
  M := MaxScrollY;
  If ScrollY > M Then ScrollY := M;
  If ScrollY < 0 Then ScrollY := 0;
  { la barre compte en lignes de 16 points, le haut en premier }
  V := M Div 16;
  Dummy0 := WinSendMsg(MsgSb, SBM_SETSCROLLBAR, (M - ScrollY) Div 16, Mk2(0, V));
  Dummy0 := WinSendMsg(MsgSb, SBM_SETTHUMBSIZE, Mk2(MaxL(1, PaneH Div 16), MaxL(1, TotH Div 16)), 0);
  M := MaxL(0, DlgN - ListRows);
  If ListTop > M Then ListTop := M;
  If ListTop < 0 Then ListTop := 0;
  Dummy0 := WinSendMsg(ListSb, SBM_SETSCROLLBAR, ListTop, Mk2(0, M));
  Dummy0 := WinSendMsg(ListSb, SBM_SETTHUMBSIZE, Mk2(ListRows, MaxL(1, DlgN)), 0);
End;

Procedure InvalidateAll;
Begin
  If MainWnd <> 0 Then Dummy0 := WinInvalidateRect(MainWnd, 0, 0);
End;

{ ---- peinture ---- }

Procedure PaintList(Hps : LongInt);
Var I, Y, E, X, C, Tc, Gc, Sub : LongInt; S, D : String;
Begin
  Bar(Hps, 0, HdH, LW - SbW, CH - StH, ClrWhite);
  For I := ListTop To DlgN - 1 Do
  Begin
    Y := HdH + (I - ListTop) * ItH;
    If Y >= CH - StH Then Break;
    E := Dlgs[I].E;
    If I = CurDlg Then
    Begin
      Bar(Hps, 0, Y, LW - SbW, Y + ItH, ClrSel);
      Tc := ClrWhite; Gc := ClrLtGray;
    End
    Else
    Begin
      Tc := ClrBlack; Gc := ClrDGray;
    End;
    Avatar(Hps, 5, Y + 5, 30, E);
    X := 42;
    D := ShortDate(Dlgs[I].Date);
    Sub := Length(D) * ChW + 6;
    S := EntLabel(E);
    If Ents^[E].K = EK_CHANNEL Then
    Begin
      If Ents^[E].Bcast Then S := '# ' + S Else S := '@ ' + S;
    End
    Else If Ents^[E].K = EK_CHAT Then S := '@ ' + S;
    DrawTxt(Hps, X, Y + 3, Fit(S, LW - SbW - X - Sub - 4), Tc);
    DrawTxt(Hps, LW - SbW - Sub, Y + 3, D, Gc);
    S := Dlgs[I].Last;
    C := 0;
    If Dlgs[I].Unread > 0 Then
    Begin
      D := IStr(MinL(Dlgs[I].Unread, 9999));
      C := Length(D) * ChW + 10;
      Bar(Hps, LW - SbW - C - 4, Y + 21, LW - SbW - 4, Y + 37, $3070D0);
      DrawTxt(Hps, LW - SbW - C + 1, Y + 21, D, ClrWhite);
    End;
    DrawTxt(Hps, X, Y + 21, Fit(S, LW - SbW - X - C - 8), Gc);
    If I <> CurDlg Then Line(Hps, X, Y + ItH - 1, LW - SbW - 1, Y + ItH - 1, ClrLtGray);
  End;
  If DlgN = 0 Then
  Begin
    If LoggedIn Then DrawTxt(Hps, 10, HdH + 10, 'Chargement...', ClrDGray)
    Else DrawTxt(Hps, 10, HdH + 10, 'Non connect'#130, ClrDGray);
  End;
End;

Procedure PaintRow(Hps, R, Base : LongInt);
Var Y, X0, Bx, Bw, M, Y1, Y2, C : LongInt; S : String;
Begin
  M := RowM[R];
  Y := Base + RowY[R];
  X0 := ChatX0;
  Case RowK[R] Of
    RK_MORE :
      Begin
        S := 'Messages plus anciens...';
        Bx := X0 + (BuiltW - Length(S) * ChW) Div 2;
        DrawTxt(Hps, Bx, Y + 4, S, ClrLink);
        Line(Hps, Bx, Y + 19, Bx + Length(S) * ChW, Y + 19, ClrLink);
      End;
    RK_DATE :
      Begin
        S := DayText(Msgs^[M].Date);
        Bw := Length(S) * ChW + 20;
        Bx := X0 + (BuiltW - Bw) Div 2;
        Bar(Hps, Bx, Y + 5, Bx + Bw, Y + 23, $7890A0);
        DrawTxt(Hps, Bx + 10, Y + 6, S, ClrWhite);
      End;
    RK_SVC :
      Begin
        S := OneLine(TxtStr(RowO[R], RowL[R]));
        If Msgs^[M].From >= 0 Then S := EntLabel(Msgs^[M].From) + ' ' + S;
        S := Fit(S, BuiltW - 40);
        Bw := Length(S) * ChW + 16;
        Bx := X0 + (BuiltW - Bw) Div 2;
        Bar(Hps, Bx, Y + 2, Bx + Bw, Y + 20, $90A8B8);
        DrawTxt(Hps, Bx + 8, Y + 3, S, ClrWhite);
      End;
    RK_HEAD, RK_TEXT, RK_MEDIA :
      Begin
        Bx := X0 + RowBX[R]; Bw := RowBW[R];
        If (RowFl[R] And RF_OUT) <> 0 Then C := ClrOutB Else C := ClrWhite;
        Y1 := Y; Y2 := Y + RowH[R];
        If (RowFl[R] And RF_FIRST) <> 0 Then Y1 := Y1 - 4;
        If (RowFl[R] And RF_LAST) <> 0 Then Y2 := Y2 + 4;
        Bar(Hps, Bx, Y1, Bx + Bw, Y2, C);
        Line(Hps, Bx - 1, Y1 + 1, Bx - 1, Y2 - 2, $90A0A8);
        Line(Hps, Bx + Bw, Y1 + 1, Bx + Bw, Y2 - 2, $708088);
        If (RowFl[R] And RF_FIRST) <> 0 Then Line(Hps, Bx, Y1, Bx + Bw - 1, Y1, $90A0A8);
        If (RowFl[R] And RF_LAST) <> 0 Then Line(Hps, Bx, Y2, Bx + Bw - 1, Y2, $708088);
        If RowK[R] = RK_HEAD Then
          DrawTxt(Hps, Bx + 8, Y, Fit(EntLabel(Msgs^[M].From), Bw - 16), PeerClr(Msgs^[M].From))
        Else If RowK[R] = RK_TEXT Then
          DrawTxt(Hps, Bx + 8, Y, TxtStr(RowO[R], RowL[R]), ClrBlack)
        Else
        Begin
          S := Copy(MediaLine(Msgs^[M]), 1, RowL[R]);
          If Msgs^[M].MK = MK_PHOTO Then C := ClrLink Else C := ClrDGray;
          DrawTxt(Hps, Bx + 8, Y, S, C);
        End;
        If (RowFl[R] And RF_LAST) <> 0 Then
        Begin
          S := TimeLabel(Msgs^[M]);
          If Copy(Msgs^[M].MInfo, 1, 4) = 'non ' Then S := '(!) ' + S;
          DrawTxt(Hps, Bx + Bw - 8 - Length(S) * ChW, Y, S, $508050);
        End;
      End;
  End;
End;

Var WlDry : Boolean;                   { vrai : mesure seulement }

{ une ligne du panneau d'accueil, coupee aux espaces si elle depasse ; la
  suite garde le retrait du debut de la ligne }
Procedure WelcomeLine(Hps : LongInt; Var Y : LongInt; Const S : String; C : LongInt);
Var N, Ind, K : LongInt; R, Pre : String;
Begin
  N := (ChatX1 - ChatX0 - 60) Div ChW;
  If N < 8 Then N := 8;
  Ind := 0;
  While (Ind < Length(S)) And (S[Ind + 1] = ' ') Do Inc(Ind);
  If (Length(S) > 2) And (S[1] In ['1'..'9']) And (S[2] = '.') Then Ind := 3;
  If Ind > N Div 2 Then Ind := 0;
  R := S; Pre := '';
  Repeat
    R := Pre + R;
    If Length(R) <= N Then K := Length(R)
    Else
    Begin
      K := N;
      While (K > Length(Pre) + 1) And (R[K + 1] <> ' ') Do Dec(K);
      If K <= Length(Pre) + 1 Then K := N;
    End;
    If Not WlDry Then DrawTxt(Hps, ChatX0 + 30, Y, Copy(R, 1, K), C);
    Y := Y + 18;
    R := Copy(R, K + 1, 255);
    While (R <> '') And (R[1] = ' ') Do Delete(R, 1, 1);
    Pre := Copy('            ', 1, Ind);
  Until R = '';
End;

Procedure WelcomeText(Hps : LongInt; Var Y : LongInt);
Begin
  WelcomeLine(Hps, Y, AppName, ClrNavy);
  Y := Y + 6;
  If LoggedIn Then
  Begin
    WelcomeLine(Hps, Y, 'Choisissez une conversation dans la liste de gauche.', ClrBlack);
    WelcomeLine(Hps, Y, 'Cam'#130'ra : photos et messages vid'#130'o '#133' envoyer.', ClrBlack);
    Exit;
  End;
  Case NState Of
    ST_CONNECT : WelcomeLine(Hps, Y, 'Connexion aux serveurs de Telegram...', ClrBlack);
    ST_PHONE : WelcomeLine(Hps, Y, 'Fichier, Connexion : num'#130'ro de t'#130'l'#130'phone du compte.', ClrBlack);
    ST_CODE : WelcomeLine(Hps, Y, 'Entrez le code re'#135'u (Fichier, Connexion).', ClrBlack);
    ST_PASS : WelcomeLine(Hps, Y, 'Entrez le mot de passe du compte (Fichier, Connexion).', ClrBlack);
  Else
    Begin
      WelcomeLine(Hps, Y, 'Pour vous connecter '#133' un vrai compte Telegram :', ClrBlack);
      WelcomeLine(Hps, Y, '1. https://my.telegram.org, API development tools : cr'#130'ez une application, notez api_id et api_hash ;', ClrBlack);
      WelcomeLine(Hps, Y, '2. Options, Param'#138'tres de connexion : entrez-les ;', ClrBlack);
      WelcomeLine(Hps, Y, '3. Fichier, Connexion : num'#130'ro de t'#130'l'#130'phone, puis le code envoy'#130' par Telegram.', ClrBlack);
      WelcomeLine(Hps, Y, 'Aide, Obtenir un api_id : marche '#133' suivre d'#130'taill'#130'e.', ClrDGray);
    End;
  End;
End;

Procedure PaintWelcome(Hps : LongInt);
Var Y, H : LongInt;
Begin
  Y := ChatTop + 30;
  WlDry := True; WelcomeText(Hps, Y); WlDry := False;
  H := Y - (ChatTop + 30) + 14;
  Y := ChatTop + 30;
  Bar(Hps, ChatX0 + 20, Y - 10, ChatX1 - 20, Y + H, ClrWhite);
  Bevel(Hps, ChatX0 + 20, Y - 10, ChatX1 - 20, Y + H, False);
  WelcomeText(Hps, Y);
End;

Procedure PaintChat(Hps : LongInt);
Var R, Base, VTop : LongInt;
Begin
  Bar(Hps, ChatX0, ChatTop, ChatX1, ChatBot, ClrChat);
  If (CurDlg < 0) Or Not LoggedIn Then
  Begin
    PaintWelcome(Hps);
    Exit;
  End;
  If BuiltW <> ChatX1 - ChatX0 Then BuildRows;
  { ScrollY : distance depuis le bas ; contenu colle en bas s'il est court }
  VTop := TotH - ScrollY - PaneH;
  Base := ChatTop - VTop;
  For R := 0 To RowN - 1 Do
    If (Base + RowY[R] + RowH[R] + 6 > ChatTop) And (Base + RowY[R] - 6 < ChatBot) Then PaintRow(Hps, R, Base);
  If (MsgN = 0) And Not HistMore Then
  Begin
    If HistBusy Then DrawTxt(Hps, ChatX0 + 20, ChatTop + 20, 'Chargement des messages...', ClrBlack)
    Else DrawTxt(Hps, ChatX0 + 20, ChatTop + 20, 'Aucun message.', ClrBlack);
  End;
End;

Procedure PaintHeaders(Hps : LongInt);
Var E : LongInt; S : String;
Begin
  { liste }
  Bar(Hps, 0, 0, LW, HdH, ClrFace);
  DrawTxt(Hps, 8, 7, 'Conversations (' + IStr(DlgN) + ')', ClrBlack);
  Bevel(Hps, 0, 0, LW, HdH, True);
  { separation }
  Bar(Hps, LW, 0, LW + 3, CH - StH, ClrFace);
  Line(Hps, LW + 2, 0, LW + 2, CH - StH, ClrShadow);
  { en-tete de la conversation }
  Bar(Hps, ChatX0, 0, CW, HdH, ClrHead);
  Line(Hps, ChatX0, HdH - 1, CW, HdH - 1, ClrShadow);
  If (CurDlg >= 0) And (CurDlg < DlgN) And LoggedIn Then
  Begin
    E := Dlgs[CurDlg].E;
    Avatar(Hps, ChatX0 + 4, 3, 24, E);
    DrawTxt(Hps, ChatX0 + 34, 7, Fit(EntLabel(E), (CW - ChatX0 - 34) Div 2), ClrBlack);
    If Ents^[E].K = EK_USER Then
    Begin
      If Ents^[E].Bot Then S := 'robot' Else S := 'utilisateur';
    End
    Else If Ents^[E].K = EK_CHAT Then S := 'groupe'
    Else If Ents^[E].Bcast Then S := 'canal'
    Else S := 'supergroupe';
    If Ents^[E].UName <> '' Then S := S + ' - @' + Ents^[E].UName;
    DrawTxt(Hps, CW - 8 - Length(Fit(S, (CW - ChatX0) Div 2 - 20)) * ChW, 7, Fit(S, (CW - ChatX0) Div 2 - 20), ClrDGray);
  End
  Else DrawTxt(Hps, ChatX0 + 10, 7, 'Messagerie Telegram', ClrDGray);
  { saisie }
  Bar(Hps, ChatX0, ChatBot, CW, CH - StH, ClrFace);
  Line(Hps, ChatX0, ChatBot, CW, ChatBot, ClrHi);
End;

Procedure PaintStatus(Hps : LongInt);
Var S, R : String;
Begin
  Bar(Hps, 0, CH - StH, CW, CH, ClrFace);
  Line(Hps, 0, CH - StH, CW, CH - StH, ClrHi);
  Bevel(Hps, 2, CH - StH + 2, CW - 220, CH - 2, False);
  Bevel(Hps, CW - 216, CH - StH + 2, CW - 2, CH - 2, False);
  S := StatTxt;
  If (Progress >= 0) And (ProgTxt <> '') Then S := ProgTxt;
  DrawTxt(Hps, 6, CH - StH + 4, Fit(S, CW - 230), ClrBlack);
  R := 'DC' + IStr(Ses.Dc) + ' ' + TrName(TrMode);
  If OptTest Then R := R + ' (essai)';
  If CamRunning Then R := R + ' - cam'#130'ra';
  DrawTxt(Hps, CW - 210, CH - StH + 4, Fit(R, 200), ClrBlack);
End;

Procedure PaintAll(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  PaintChat(Hps);
  PaintList(Hps);
  PaintHeaders(Hps);
  PaintStatus(Hps);
  Dummy0 := WinEndPaint(Hps);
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
  MItem(CM_CONNECT, '~Connexion...');
  MItem(CM_LOGOUT, '~D'#130'connexion du compte...');
  MSep;
  MItem(CM_SAVECONV, '~Enregistrer la conversation');
  MItem(CM_SAVEPHOTO, 'Enregistrer la ~photo affich'#130'e');
  MSep;
  MItem(CM_QUIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_CONV, '~Conversation');
  MItem(CM_REFRESH, '~Actualiser la liste'#9'F5');
  MItem(CM_FIND, '~Rechercher une conversation...');
  MItem(CM_NEXTDLG, 'Conversation ~suivante'#9'Ctrl+Bas');
  MItem(CM_PREVDLG, 'Conversation ~pr'#130'c'#130'dente'#9'Ctrl+Haut');
  MSep;
  MItem(CM_OLDER, 'Messages plus ~anciens');
  MItem(CM_READ, '~Marquer comme lue');
  MSep;
  MItem(CM_SENDFILE, 'Envoyer une ~image (JPEG ou BMP)...');
  MSubEnd;
  MSubBegin(SM_CAM, 'C~am'#130'ra');
  MItem(CM_CAMERA, '~Ouvrir la cam'#130'ra...');
  MItem(CM_SNAP, 'Prendre une ~photo et l''envoyer');
  MItem(CM_VIDMSG, 'Enregistrer un message ~vid'#130'o');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_SETTINGS, '~Param'#138'tres de connexion...');
  MItem(CM_SOUND, '~Sons');
  MSep;
  MItem(CM_LOGWIN, '~Journal du protocole');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPAPI, '~Obtenir un api_id...');
  MItem(CM_HELPUSE, '~Utilisation'#9'F1');
  MSep;
  MItem(CM_ABOUT, '~A propos de la Messagerie Telegram');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 4 Do
  Begin
    It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
    SubH[K] := 0;
    If WinSendMsg(MenuBar, $0182, Mk2(SM_FILE + K, 1), LongInt(@It[0])) <> 0 Then SubH[K] := It[2];
  End;
End;

Function SubOf(Id : LongInt) : LongInt;
Begin
  If Id < 120 Then SubOf := SubH[0]
  Else If Id < 140 Then SubOf := SubH[1]
  Else If Id < 160 Then SubOf := SubH[2]
  Else If Id < 180 Then SubOf := SubH[3]
  Else SubOf := SubH[4];
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var H, V : LongInt;
Begin
  H := SubOf(Id);
  If H = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy0 := WinSendMsg(H, MM_SETITEMATTR, Id, Mask Or (V Shl 16));
End;

Procedure MEnable(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_DISABLED, Not On);
End;

Procedure UpdateMenus;
Var Op : Boolean;
Begin
  Op := LoggedIn And (CurDlg >= 0);
  MEnable(CM_CONNECT, Not LoggedIn);
  MEnable(CM_LOGOUT, LoggedIn);
  MEnable(CM_SAVECONV, Op);
  MEnable(CM_SAVEPHOTO, (ViewFrame <> 0) And (ViewSrc.N > 0));
  MEnable(CM_REFRESH, LoggedIn);
  MEnable(CM_FIND, DlgN > 0);
  MEnable(CM_OLDER, Op And HistMore);
  MEnable(CM_READ, Op);
  MEnable(CM_SENDFILE, Op);
  MEnable(CM_SNAP, Op);
  MEnable(CM_VIDMSG, Op);
  MAttr(CM_SOUND, MIA_CHECKED, SoundOn);
  MAttr(CM_LOGWIN, MIA_CHECKED, LogFrame <> 0);
  If SendBtn <> 0 Then Dummy0 := WinEnableWindow(SendBtn, Ord(Op));
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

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
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy0 := WinSetWindowText(H, Z(S));
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Var D : LongInt; M : Boolean;
Begin
  M := InModal; InModal := True;
  D := UiFree;
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  UiBack(D);
  InModal := M;
End;

Function DlgCreate(Kind : LongInt; Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgKind := Kind; DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H;
  DFocus := 0; DTextN := 0;
  For K := 0 To 15 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DSel[K] := -1;
    DIsEdit[K] := False; DIsChk[K] := False; DIsCombo[K] := False;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('TgDlg'), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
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

Procedure DButtons(OkText : String; Cancel : Boolean);
Begin
  If Cancel Then
  Begin
    Dummy0 := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
    Dummy0 := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
  End
  Else Dummy0 := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 100, DlgH - 36, 90, 28, 1);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To 15 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0
      Else If DIsCombo[K] Then DSel[K] := WinSendMsg(DCtl[K], LM_QUERYSELECTION, -1, 0);
    End;
End;

Procedure ModalLoop;
Var Q, M : Boolean; D : LongInt;
Begin
  M := InModal; InModal := True;
  Dummy0 := WinEnableWindow(Frame, 0);
  Q := False;
  If DCtl[DFocus] <> 0 Then
  Begin
    Dummy0 := WinSetFocus(HWND_DESKTOP, DCtl[DFocus]);
    If DIsEdit[DFocus] Then Dummy0 := WinSendMsg(DCtl[DFocus], EM_SETSEL, Mk2(0, 255), 0);
  End;
  D := UiFree;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy0 := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  UiBack(D);
  Dummy0 := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy0 := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy0 := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy0 := WinSetFocus(HWND_DESKTOP, Inp);
  InModal := M;
  If Q Then Dummy0 := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Function DlgProc2(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc2 := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy0 := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          For K := 0 To DTextN - 1 Do DrawTxt(Hps, 12, 10 + K * 17, DText[K], ClrBlack);
          Line(Hps, 8, Rc[3] - 46, Rc[2] - 9, Rc[3] - 46, ClrShadow);
          Line(Hps, 8, Rc[3] - 45, Rc[2] - 9, Rc[3] - 45, ClrHi);
          Dummy0 := WinEndPaint(Hps);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc2 := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 : Begin DlgCollect; DlgRes := 1; DlgDone := True; End;
        2 : Begin DlgRes := 2; DlgDone := True; End;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc2 := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then
          Dummy0 := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy0 := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Begin DlgRes := 2; DlgDone := True; End;
  Else
    DlgProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  UiEnter;
  DlgProc := DlgProc2(H, Msg, Mp1, Mp2);
  UiLeave;
End;

{ texte de la boite : lignes coupees a W points }
Procedure DAddText(S : String; W : LongInt);
Var N, K : LongInt;
Begin
  N := W Div ChW;
  While (S <> '') And (DTextN < 24) Do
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

{ saisie d'une ligne avec explication ; faux si Annuler }
Function InputBox(Title, Explain, Prompt : String; Var S : String; Pw : Boolean) : Boolean;
Var Y, H : LongInt;
Begin
  InputBox := False;
  DTextN := 0;
  DAddText(Explain, 440);
  H := 124 + DTextN * 17;
  If Not DlgCreate(DK_INPUT, Title, 460, H) Then Exit;
  DAddText(Explain, 440);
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
End;

{ texte d'information (aide) }
Procedure TextBox(Title : String; Const L1, L2, L3, L4, L5, L6 : String);
Var H : LongInt;
Begin
  DTextN := 0;
  DAddText(L1, 520); DAddText(L2, 520); DAddText(L3, 520);
  DAddText(L4, 520); DAddText(L5, 520); DAddText(L6, 520);
  H := DTextN * 17 + 70;
  DTextN := 0;
  If Not DlgCreate(DK_TEXT, Title, 540, H) Then Exit;
  DAddText(L1, 520); DAddText(L2, 520); DAddText(L3, 520);
  DAddText(L4, 520); DAddText(L5, 520); DAddText(L6, 520);
  DButtons('OK', False);
  ModalLoop;
End;

{ ---- reglages ---- }

Function IniRead(Key, Df : String) : String;
Var B : Array[0..299] Of Byte; S : String;
Begin
  B[0] := 0;
  Dummy0 := PrfQueryProfileString(-1, Z(IniApp), Z2(Key), 0, LongInt(@B), 290);
  S := GetZ(LongInt(@B));
  If S = '' Then S := Df;
  IniRead := S;
End;

Procedure IniWrite(Key, V : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), V);
  Dummy0 := PrfWriteProfileString(-1, Z(IniApp), Z2(Key), LongInt(@B));
End;

Procedure LoadOptions;
Begin
  ApiId := SInt(IniRead('ApiId', '0'), 0);
  ApiHash := Copy(IniRead('ApiHash', ''), 1, 40);
  OptTrans := SInt(IniRead('Transport', '0'), 0);
  If (OptTrans < 0) Or (OptTrans > 2) Then OptTrans := TR_AUTO;
  OptProxy := Copy(IniRead('Proxy', ''), 1, 80);
  OptTest := IniRead('TestDC', '0') = '1';
  SoundOn := IniRead('Sons', '1') = '1';
End;

Procedure SaveOptions;
Begin
  IniWrite('ApiId', IStr(ApiId));
  IniWrite('ApiHash', ApiHash);
  IniWrite('Transport', IStr(OptTrans));
  IniWrite('Proxy', OptProxy);
  If OptTest Then IniWrite('TestDC', '1') Else IniWrite('TestDC', '0');
  If SoundOn Then IniWrite('Sons', '1') Else IniWrite('Sons', '0');
End;

Procedure SettingsDialog;
Var Y, K, OldId : LongInt; OldHash : String; OldTest : Boolean;
Begin
  DTextN := 0;
  If Not DlgCreate(DK_SETTINGS, 'Param'#138'tres de connexion', 500, 346) Then Exit;
  DAddText('api_id et api_hash : ceux de VOTRE application, cr'#130#130'e sur https://my.telegram.org ' +
    '(API development tools). Ils restent sur ce poste (OS2.INI).', 476);
  Y := 10 + DTextN * 17 + 6;
  DLabel('api_id :', 12, Y, 150);
  If ApiId <> 0 Then DEdit(0, IStr(ApiId), 170, Y, 120, False) Else DEdit(0, '', 170, Y, 120, False);
  Y := Y + 30;
  DLabel('api_hash :', 12, Y, 150);
  DEdit(1, ApiHash, 170, Y, 318, False);
  Y := Y + 30;
  DLabel('Transport :', 12, Y, 150);
  DCtl[2] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, 170, Y, 318, 22, 102);
  DIsCombo[2] := True;
  Dummy0 := WinSendMsg(DCtl[2], LM_INSERTITEM, -1, Z('Automatique (TCP, sinon HTTPS)'));
  Dummy0 := WinSendMsg(DCtl[2], LM_INSERTITEM, -1, Z('TCP (port 443)'));
  Dummy0 := WinSendMsg(DCtl[2], LM_INSERTITEM, -1, Z('HTTPS (web.telegram.org)'));
  Dummy0 := WinSendMsg(DCtl[2], LM_SELECTITEM, OptTrans, 1);
  Y := Y + 30;
  DLabel('Mandataire HTTP :', 12, Y, 150);
  DEdit(3, OptProxy, 170, Y, 318, False);
  Y := Y + 24;
  DLabel('(h'#147'te:port, vide : connexion directe)', 170, Y, 318);
  Y := Y + 30;
  DCheck(4, 'Serveurs d''essai de Telegram (comptes de test)', 12, Y, 470, OptTest);
  Y := Y + 26;
  DCheck(5, 'Sons '#133' l''arriv'#130'e d''un message', 12, Y, 470, SoundOn);
  DButtons('OK', True);
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  OldId := ApiId; OldHash := ApiHash; OldTest := OptTest;
  ApiId := SInt(DVal[0], 0);
  ApiHash := Copy(TrimS(DVal[1]), 1, 40);
  K := DSel[2];
  If (K >= 0) And (K <= 2) Then OptTrans := K;
  OptProxy := Copy(TrimS(DVal[3]), 1, 80);
  OptTest := DChk[4];
  SoundOn := DChk[5];
  SaveOptions;
  UpdateMenus;
  If (Not LoggedIn) And (ApiId <> 0) And (ApiHash <> '') And
     ((NState = ST_OFF) Or (OldId <> ApiId) Or (OldHash <> ApiHash) Or (OldTest <> OptTest)) Then
    CmdPush(OP_START, '', 0);
End;

{ ---- connexion au compte ---- }

Procedure PhoneDialog;
Var S : String;
Begin
  S := Phone;
  If Not InputBox('Connexion '#133' Telegram',
    'Telegram va envoyer un code de connexion '#133' ce num'#130'ro (dans l''application Telegram ' +
    'de vos autres appareils, sinon par SMS).',
    'Num'#130'ro (format international, ex. +33 6 12 34 56 78) :', S, False) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  CmdPush(OP_PHONE, S, 0);
End;

Procedure CodeDialog;
Var S : String;
Begin
  S := '';
  If Not InputBox('Code de connexion', InfoText, 'Code re'#135'u :', S, False) Then
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    Exit;
  End;
  CmdPush(OP_CODE, S, 0);
End;

Procedure PassDialog;
Var S : String;
Begin
  S := '';
  If Not InputBox('Mot de passe du compte', InfoText, 'Mot de passe :', S, True) Then
  Begin
    SetState(ST_PHONE, 'Num'#130'ro de t'#130'l'#130'phone attendu');
    Exit;
  End;
  CmdPush(OP_PASS, S, 0);
  FillChar(S, SizeOf(S), 0);
End;

Procedure ConnectCmd;
Begin
  If (ApiId = 0) Or (ApiHash = '') Then
  Begin
    SettingsDialog;
    Exit;
  End;
  Case NState Of
    ST_PHONE : PhoneDialog;
    ST_CODE : CodeDialog;
    ST_PASS : PassDialog;
    ST_CONNECT : ;
  Else
    CmdPush(OP_START, '', 0);
  End;
End;

{ ==================================================================== }
{ Envois : texte, image, photo et video de la camera                    }
{ ==================================================================== }

Function CurEnt : LongInt;
Begin
  If (CurDlg >= 0) And (CurDlg < DlgN) Then CurEnt := Dlgs[CurDlg].E Else CurEnt := -1;
End;

Procedure SendText;
Var S : String;
Begin
  S := CtlText(Inp);
  If TrimS(S) = '' Then Exit;
  If Not LoggedIn Or (CurEnt < 0) Then
  Begin
    Dummy0 := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  CmdPush(OP_SEND, S, CurEnt);
  SetText(Inp, '');
  ScrollY := 0;
End;

{ envoi d'un JPEG (B) a l'entite E }
Procedure SendJpeg(Var B : TBuf; E : LongInt; Const Caption : String);
Var W, H : LongInt;
Begin
  If E < 0 Then Exit;
  If UpBuf.N <> 0 Then
  Begin
    Dummy0 := Ask('Un envoi est d'#130'j'#133' en cours : attendez qu''il soit termin'#130'.', AppName,
      MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If Not JpegDims(B.P, B.N, W, H) Then
  Begin
    Dummy0 := Ask('Ce fichier n''est pas une image JPEG.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  BufAdd(UpBuf, B.P, B.N);
  UpW := W; UpH := H; UpRound := False; UpDur10 := 0;
  UpCaption := Caption;
  CmdPush(OP_PHOTO, '', E);
  ScrollY := 0;
End;

Procedure SendFileCmd;
Var S, Cap : String; B : TBuf;
Begin
  If CurEnt < 0 Then Exit;
  S := '';
  If Not InputBox('Envoyer une image', 'Image JPEG (.JPG) ou bitmap 24 bits (.BMP) ; les bitmaps sont ' +
    'converties en JPEG avant l''envoi.', 'Fichier (ex. C:\IMAGES\PHOTO.JPG) :', S, False) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  BufInit(B);
  If Not ReadFile(S, B) Then
  Begin
    Dummy0 := Ask('Impossible de lire ' + S + '.', AppName, MB_OK Or MB_ICONWARNING);
    BufFree(B); Exit;
  End;
  Cap := '';
  If Not InputBox('L'#130'gende', '', 'L'#130'gende de l''image (facultative) :', Cap, False) Then
  Begin
    BufFree(B); Exit;
  End;
  If (B.N > 2) And (B.P^[0] = $FF) And (B.P^[1] = $D8) Then SendJpeg(B, CurEnt, Cap)
  Else If (B.N > 54) And (B.P^[0] = Ord('B')) And (B.P^[1] = Ord('M')) Then
  Begin
    If BmpWait Or (PhotoReq <> 0) Then Begin BufFree(B); Exit; End;
    BmpSrc.N := 0;
    BufAdd(BmpSrc, B.P, B.N);
    BmpCaption := Cap; BmpEnt := CurEnt;
    BmpDone := 0; BmpWait := True;
    SetStat('Conversion de l''image en JPEG...');
    BmpReq := 1;
  End
  Else Dummy0 := Ask('Format non reconnu : il faut une image JPEG ou BMP.', AppName, MB_OK Or MB_ICONWARNING);
  BufFree(B);
End;

{ ---- fenetre de la camera ---- }

Procedure CamStatus(Const S : String);
Begin
  CamMsg := S;
  If CamWnd <> 0 Then Dummy0 := WinInvalidateRect(CamWnd, 0, 1);
End;

Procedure CamPaintVideo(H : LongInt);
Var B, W, Hh, DW, DH, X, Y, Rcy : LongInt; P : Array[0..7] Of LongInt;
Begin
  B := Front;
  W := BgrW[B]; Hh := BgrH[B];
  If (W <= 0) Or (Hh <= 0) Or (BgrBuf[B] = 0) Then Exit;
  DW := 320; DH := 320 * Hh Div W;
  If DH > 240 Then Begin DH := 240; DW := 240 * W Div Hh; End;
  X := 10 + (320 - DW) Div 2; Y := 10 + (240 - DH) Div 2;
  Rcy := 330;
  CamBmi[0] := 16; CamBmi[1] := W; CamBmi[2] := Hh; CamBmi[3] := 1 Or (24 Shl 16);
  P[0] := X; P[1] := Rcy - (Y + DH); P[2] := X + DW; P[3] := Rcy - Y;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := Hh;
  Dummy0 := GpiDrawBits(H, BgrBuf[B], LongInt(@CamBmi), 4, LongInt(@P), $CC, 2);
End;

{ apercu (et marques d'enregistrement) ; appele par CamPaint et, a chaque
  nouvelle image, par la minuterie avec un PS pris directement : la fenetre
  n'est pas invalidee, ce qui recouvrirait ses boutons }
Procedure CamPaintPreview(Hps : LongInt);
Begin
  PaintH := 330;
  If CamRunning Then CamPaintVideo(Hps)
  Else DrawTxt(Hps, 30, 120, 'Aucune image de la cam'#130'ra', ClrWhite);
  PaintH := CH;
End;

{ ligne d'etat de la fenetre de la camera ; pendant un enregistrement, un
  carre rouge et le nombre de secondes (dessines dans la zone grise : le
  dessin par-dessus l'image de GpiDrawBits n'est pas garanti) }
Procedure CamPaintMsg(Hps : LongInt);
Var T : String; X : LongInt;
Begin
  PaintH := 330;
  Bar(Hps, 10, 304, 331, 322, ClrFace);
  X := 10;
  If VidRec Then
  Begin
    Bar(Hps, 10, 307, 20, 317, ClrRed);
    T := 'REC ' + IStr((MsNow - VidT0) Div 1000) + ' s / 10 s';
    If VidRound Then T := T + ' - rond 240 x 240';
    DrawTxt(Hps, 26, 306, Fit(T, 300), ClrBlack);
  End
  Else
  Begin
    T := CamMsg;
    DrawTxt(Hps, X, 306, Fit(T, 320), ClrBlack);
  End;
  PaintH := CH;
End;

Procedure CamDirectMsg;
Var Hps : LongInt;
Begin
  If CamWnd = 0 Then Exit;
  Hps := WinGetPS(CamWnd);
  If Hps = 0 Then Exit;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  CamPaintMsg(Hps);
  Dummy0 := WinReleasePS(Hps);
End;

Procedure CamDirect;
Var Hps : LongInt;
Begin
  If CamWnd = 0 Then Exit;
  Hps := WinGetPS(CamWnd);
  If Hps = 0 Then Exit;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  CamPaintPreview(Hps);
  Dummy0 := WinReleasePS(Hps);
End;

Procedure CamPaint(H : LongInt);
Var Hps : LongInt; T : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  PaintH := 330;
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Bar(Hps, 0, 0, 340, 330, ClrFace);
  Bar(Hps, 10, 10, 330, 250, ClrBlack);
  Bevel(Hps, 9, 9, 331, 251, False);
  CamPaintMsg(Hps);
  CamPaintPreview(Hps);
  Dummy0 := WinEndPaint(Hps);
  PaintH := CH;
End;

Procedure CamClose;
Begin
  If VidRec Then Begin VidRec := False; VidDone := False; End;
  CamStopRun;
  If CamFrame <> 0 Then Dummy0 := WinDestroyWindow(CamFrame);
  CamFrame := 0; CamWnd := 0;
  InvalidateAll;
End;

Procedure CamPhoto;
Begin
  If Not CamRunning Or (CamWait <> 0) Or VidRec Then Exit;
  If RawLen <= 0 Then Begin CamStatus('Pas encore d''image.'); Exit; End;
  PhotoDone := 0; CamWait := 1;
  PhotoReq := 1;
  CamStatus('Photo : compression JPEG...');
End;

Procedure CamVideo;
Var Rnd : Boolean;
Begin
  If Not CamRunning Or (CamWait = 1) Then Exit;
  If VidRec Then
  Begin
    VidRec := False; VidDone := True;
    Exit;
  End;
  Rnd := WinSendMsg(CamRoundChk, BM_QUERYCHECK, 0, 0) <> 0;
  If Not VidStart(Rnd, 10000) Then
  Begin
    CamStatus('M'#130'moire insuffisante pour la vid'#130'o.');
    Exit;
  End;
  CamWait := 2;
  CamRecS := -1;
  SetText(CamVidBtn, 'Arr'#136'ter');
  CamStatus('Enregistrement (10 s au plus)...');
End;

{ clavier de la fenetre de la camera : P photo, V video (ou arret),
  R message video rond, Echap fermer }
Function CamKey(Fl, Ch, Vk : LongInt) : Boolean;
Var C : Char;
Begin
  CamKey := True;
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = PVK_ESC) Then Begin CamClose; Exit; End;
  If ((Fl And KC_CHAR) <> 0) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) And (Ch > 32) And (Ch < 256) Then
  Begin
    C := UpCase(Chr(Ch));
    If C = 'P' Then Begin CamPhoto; Exit; End;
    If C = 'V' Then Begin CamVideo; Exit; End;
    If (C = 'R') And Not VidRec Then
    Begin
      Dummy0 := WinSendMsg(CamRoundChk, BM_SETCHECK, 1 - WinSendMsg(CamRoundChk, BM_QUERYCHECK, 0, 0), 0);
      Exit;
    End;
  End;
  CamKey := False;
End;

Function CamProc2(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  CamProc2 := 0;
  Case Msg Of
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And CamKey(Lo16(Mp1), Lo16(Mp2), Hi16(Mp2)) Then CamProc2 := 1
      Else CamProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_PAINT : CamPaint(H);
    WM_ERASEBACKGROUND : CamProc2 := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_CPHOTO : CamPhoto;
        ID_CVIDEO : CamVideo;
        ID_CCLOSE : CamClose;
      End;
    WM_CONTROL : ;
    WM_CLOSE : CamClose;
  Else
    CamProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function CamProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  UiEnter;
  CamProc := CamProc2(H, Msg, Mp1, Mp2);
  UiLeave;
End;

Procedure CamOpenWin(Action : LongInt);
Var Fl, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If CamFrame = 0 Then
  Begin
    R := CamStartRun;
    If R <> 0 Then
    Begin
      If CamState = 0 Then
        Dummy0 := Ask('CAMERA.DLL est introuvable : la cam'#130'ra n''est pas disponible.', AppName,
          MB_OK Or MB_ICONWARNING)
      Else If NCams = 0 Then
        Dummy0 := Ask('Aucune cam'#130'ra USB (UVC) n''est branch'#130'e.', AppName, MB_OK Or MB_ICONWARNING)
      Else
        Dummy0 := Ask('La cam'#130'ra ne d'#130'marre pas (erreur ' + IStr(R) + ').', AppName,
          MB_OK Or MB_ICONWARNING);
      Exit;
    End;
    Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_MINBUTTON;
    CamWnd := 0;
    CamFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('TgCam'), Z('Cam'#130'ra - ' + AppName),
      WS_CLIPCHILDREN, 0, 0, LongInt(@CamWnd));
    If CamFrame = 0 Then Begin CamStopRun; Exit; End;
    Rc[0] := 0; Rc[1] := 0; Rc[2] := 340; Rc[3] := 330;
    Dummy0 := WinCalcFrameRect(CamFrame, LongInt(@Rc), 0);
    Dummy0 := WinSetWindowPos(CamFrame, HWND_TOP, 40, 40, Rc[2] - Rc[0], Rc[3] - Rc[1],
      SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
    { boutons (coordonnees de PM) }
    CamPhotoBtn := WinCreateWindow(CamWnd, WC_BUTTON, Z('~Photo'), WS_VISIBLE Or BS_PUSHBUTTON Or WS_TABSTOP,
      10, 30, 100, 28, CamWnd, HWND_TOP, ID_CPHOTO, 0, 0);
    CamVidBtn := WinCreateWindow(CamWnd, WC_BUTTON, Z('~Vid'#130'o'), WS_VISIBLE Or BS_PUSHBUTTON Or WS_TABSTOP,
      120, 30, 100, 28, CamWnd, HWND_TOP, ID_CVIDEO, 0, 0);
    CamCloseBtn := WinCreateWindow(CamWnd, WC_BUTTON, Z('~Fermer'), WS_VISIBLE Or BS_PUSHBUTTON Or WS_TABSTOP,
      230, 30, 100, 28, CamWnd, HWND_TOP, ID_CCLOSE, 0, 0);
    CamRoundChk := WinCreateWindow(CamWnd, WC_BUTTON, Z('Message vid'#130'o ~rond (240 x 240)'),
      WS_VISIBLE Or BS_AUTOCHECKBOX Or WS_TABSTOP, 10, 62, 320, 20, CamWnd, HWND_TOP, ID_CROUND, 0, 0);
    Gray(CamRoundChk);
    Dummy0 := WinSetFocus(HWND_DESKTOP, CamWnd);
    CamWait := 0; CamSeen := FrameSeq;
    If CurEnt >= 0 Then CamStatus('Envoi vers : ' + EntLabel(CurEnt))
    Else CamStatus('Choisissez une conversation pour envoyer.');
  End;
  If Action = 1 Then CamPhoto
  Else If Action = 2 Then
  Begin
    Dummy0 := WinSendMsg(CamRoundChk, BM_SETCHECK, 1, 0);
    CamVideo;
  End;
  InvalidateAll;
End;

{ photo prise : enregistree, puis envoyee si on le confirme }
Procedure CamPhotoReady;
Var Fn, Cap : String; E : LongInt;
Begin
  CamWait := 0;
  If PhotoRc <> 0 Then
  Begin
    CamStatus('La photo a '#130'chou'#130' (' + IStr(PhotoRc) + ').');
    Exit;
  End;
  Fn := FreeName('PHOTO', 'JPG');
  If WriteFile(Fn, PhotoJpg.P, PhotoJpg.N) Then
    CamStatus('Photo enregistr'#130'e : ' + Fn + ' (' + IStr(PhotoJpg.N Div 1024) + ' Ko)')
  Else CamStatus('Photo prise (' + IStr(PhotoJpg.N Div 1024) + ' Ko)');
  E := CurEnt;
  If (E < 0) Or Not LoggedIn Then Exit;
  If Ask('Envoyer cette photo '#133' ' + EntLabel(E) + ' ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  Cap := '';
  If Not InputBox('L'#130'gende', '', 'L'#130'gende de la photo (facultative) :', Cap, False) Then Exit;
  SendJpeg(PhotoJpg, E, Cap);
End;

Procedure CamVideoReady;
Var Fn : String; Dur, E : LongInt;
Begin
  CamWait := 0;
  VidDone := False;
  If CamVidBtn <> 0 Then SetText(CamVidBtn, '~Vid'#130'o');
  If VidN < 2 Then
  Begin
    CamStatus('Vid'#130'o trop courte.');
    Exit;
  End;
  Mp4Build(Mp4, Dur);
  Fn := FreeName('VIDEO', 'MP4');
  If WriteFile(Fn, Mp4.P, Mp4.N) Then CamStatus('Vid'#130'o enregistr'#130'e : ' + Fn)
  Else CamStatus('Vid'#130'o de ' + IStr(Dur Div 1000) + ' s');
  E := CurEnt;
  If (E < 0) Or Not LoggedIn Then Exit;
  If Ask('Envoyer cette vid'#130'o (' + IStr((Dur + 500) Div 1000) + ' s, ' + IStr(Mp4.N Div 1024) + ' Ko) '#133' ' +
    EntLabel(E) + ' ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  If UpBuf.N <> 0 Then
  Begin
    Dummy0 := Ask('Un envoi est d'#130'j'#133' en cours.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  BufAdd(UpBuf, Mp4.P, Mp4.N);
  UpW := VidW; UpH := VidH; UpRound := VidRound; UpDur10 := (Dur + 50) Div 100;
  UpCaption := '';
  CmdPush(OP_VIDEO, '', E);
  ScrollY := 0;
End;

{ ---- visionneuse de photos ---- }

Procedure ViewPaint(H : LongInt);
Var Hps : LongInt; P : Array[0..7] Of LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  If Hps = 0 Then Exit;
  Rc[2] := 0; Rc[3] := 0;
  Dummy0 := WinQueryWindowRect(H, LongInt(@Rc));
  PaintH := Rc[3];
  Dummy0 := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Bar(Hps, 0, 0, Rc[2], Rc[3], ClrShadow);
  If (ViewBgr <> 0) And (ViewW > 0) And (ViewDone = 1) And (ViewRc = 0) Then
  Begin
    ViewBmi[0] := 16; ViewBmi[1] := ViewW; ViewBmi[2] := ViewH; ViewBmi[3] := 1 Or (24 Shl 16);
    P[0] := 0; P[1] := Rc[3] - ViewH; P[2] := ViewW; P[3] := Rc[3];
    P[4] := 0; P[5] := 0; P[6] := ViewW; P[7] := ViewH;
    Dummy0 := GpiDrawBits(Hps, ViewBgr, LongInt(@ViewBmi), 4, LongInt(@P), $CC, 2);
  End
  Else DrawTxt(Hps, 10, 10, 'Chargement de la photo...', ClrWhite);
  Dummy0 := WinEndPaint(Hps);
  PaintH := CH;
End;

Procedure SavePhotoCmd;
Var Fn : String;
Begin
  If ViewSrc.N = 0 Then Exit;
  Fn := FreeName('RECU', 'JPG');
  If WriteFile(Fn, ViewSrc.P, ViewSrc.N) Then
    Dummy0 := Ask('Photo enregistr'#130'e : ' + Fn, AppName, MB_OK Or MB_ICONINFO)
  Else Dummy0 := Ask('Impossible d''enregistrer ' + Fn, AppName, MB_OK Or MB_ICONWARNING);
End;

Procedure ViewClose;
Begin
  If ViewFrame <> 0 Then Dummy0 := WinDestroyWindow(ViewFrame);
  ViewFrame := 0; ViewWnd := 0;
  UpdateMenus;
End;

Function ViewProc2(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P : Array[0..1] Of LongInt;
Begin
  ViewProc2 := 0;
  Case Msg Of
    WM_PAINT : ViewPaint(H);
    WM_ERASEBACKGROUND : ViewProc2 := 0;
    WM_BUTTON2DOWN :
      Begin
        MStart;
        MItem(CM_SAVEPHOTO, '~Enregistrer la photo');
        If PopH <> 0 Then Dummy0 := WinDestroyWindow(PopH);
        PopH := MDone(HWND_DESKTOP);
        P[0] := S16(Mp1); P[1] := S16(Mp1 Shr 16);
        Dummy0 := WinMapWindowPoints(H, HWND_DESKTOP, LongInt(@P[0]), 1);
        If PopH <> 0 Then Dummy0 := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
        ViewProc2 := 1;
      End;
    WM_CLOSE : ViewClose;
  Else
    ViewProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function ViewProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  UiEnter;
  ViewProc := ViewProc2(H, Msg, Mp1, Mp2);
  UiLeave;
End;

Procedure ViewShow;
Var Fl, W, H : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  W := 320; H := 240;
  If (ViewRc = 0) And (ViewW > 0) Then Begin W := MaxL(160, ViewW); H := MaxL(60, ViewH); End;
  If ViewFrame = 0 Then
  Begin
    Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_MINBUTTON;
    ViewWnd := 0;
    ViewFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('TgView'), Z(ViewTitle), 0, 0, 0,
      LongInt(@ViewWnd));
    If ViewFrame = 0 Then Exit;
  End
  Else SetText(ViewFrame, ViewTitle);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy0 := WinCalcFrameRect(ViewFrame, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Dummy0 := WinSetWindowPos(ViewFrame, HWND_TOP,
    MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2),
    MaxL(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2),
    W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy0 := WinInvalidateRect(ViewWnd, 0, 0);
  UpdateMenus;
End;

{ demande la photo du message M (ligne de la conversation) }
Procedure OpenPhoto(M : LongInt);
Begin
  If (M < 0) Or (M >= MsgN) Then Exit;
  If (Msgs^[M].MK <> MK_PHOTO) Or (Msgs^[M].Id = 0) Then Exit;
  ViewTitle := 'Photo de ' + EntLabel(Msgs^[M].From) + ' (' + DayText(Msgs^[M].Date) + ', ' + HourOf(Msgs^[M].Date) + ')';
  ViewWait := 1;
  SetStat('T'#130'l'#130'chargement de la photo...');
  CmdPush(OP_GETPHOTO, '', Msgs^[M].Id);
End;

{ ---- journal ---- }

Function LogProc2(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt;
Begin
  LogProc2 := 0;
  Case Msg Of
    WM_SIZE :
      If LogLb <> 0 Then
      Begin
        Rc[2] := 0; Rc[3] := 0;
        Dummy0 := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy0 := WinSetWindowPos(LogLb, 0, 0, 0, Rc[2], Rc[3], SWP_MOVE Or SWP_SIZE);
      End;
    WM_CLOSE :
      Begin
        Dummy0 := WinDestroyWindow(LogFrame);
        LogFrame := 0; LogWnd := 0; LogLb := 0;
        UpdateMenus;
      End;
  Else
    LogProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function LogProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  UiEnter;
  LogProc := LogProc2(H, Msg, Mp1, Mp2);
  UiLeave;
End;

Procedure LogFlush;
Var N : LongInt;
Begin
  If LogLb = 0 Then Exit;
  If LogTotal - LogShown > 400 Then LogShown := LogTotal - 400;
  N := 0;
  While LogShown < LogTotal Do
  Begin
    Dummy0 := WinSendMsg(LogLb, LM_INSERTITEM, -1, Z(LogL[LogShown Mod 400]));
    Inc(LogShown); Inc(N);
  End;
  If N > 0 Then
  Begin
    N := WinSendMsg(LogLb, LM_QUERYITEMCOUNT, 0, 0);
    If N > 1500 Then
    Begin
      Dummy0 := WinSendMsg(LogLb, LM_DELETEALL, 0, 0);
      N := 0;
    End;
    Dummy0 := WinSendMsg(LogLb, LM_SETTOPINDEX, MaxL(0, N - 20), 0);
  End;
End;

Procedure LogToggle;
Var Fl : LongInt;
Begin
  If LogFrame <> 0 Then
  Begin
    Dummy0 := WinDestroyWindow(LogFrame);
    LogFrame := 0; LogWnd := 0; LogLb := 0;
    UpdateMenus;
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON;
  LogWnd := 0;
  LogFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('TgLog'),
    Z('Journal du protocole - ' + AppName), WS_CLIPCHILDREN, 0, 0, LongInt(@LogWnd));
  If LogFrame = 0 Then Exit;
  LogLb := WinCreateWindow(LogWnd, WC_LISTBOX, 0, WS_VISIBLE, 0, 0, 500, 300, LogWnd, HWND_TOP, 1, 0, 0);
  Dummy0 := WinSetWindowPos(LogFrame, HWND_TOP, 20, 20, 600, 300,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  LogShown := MaxL(0, LogTotal - 400);
  LogFlush;
  UpdateMenus;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure OpenDlg(D : LongInt);
Begin
  If (D < 0) Or (D >= DlgN) Or Not LoggedIn Then Exit;
  ListSel := D;
  { la tache reseau ouvre la conversation ; affichage immediat }
  CmdPush(OP_OPEN, '', Dlgs[D].E);
  If ListSel < ListTop Then ListTop := ListSel;
  If ListSel >= ListTop + ListRows Then ListTop := ListSel - ListRows + 1;
  SyncScroll;
  InvalidateAll;
End;

Procedure SaveConv;
Var Fn, S : String; F : Text; I : LongInt; E : LongInt;
Begin
  If CurEnt < 0 Then Exit;
  Fn := FreeName('CONV', 'TXT');
  Assign(F, Fn);
  Rewrite(F);
  If IOResult <> 0 Then
  Begin
    Dummy0 := Ask('Impossible de cr'#130'er ' + Fn, AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  E := CurEnt;
  WriteLn(F, 'Conversation : ', EntLabel(E));
  WriteLn(F);
  For I := 0 To MsgN - 1 Do
  Begin
    S := DayText(Msgs^[I].Date) + ' ' + HourOf(Msgs^[I].Date) + ' ';
    If Msgs^[I].Out Then S := S + 'Moi' Else S := S + EntLabel(Msgs^[I].From);
    WriteLn(F, S, ' :');
    If Msgs^[I].MInfo <> '' Then WriteLn(F, '  [', Msgs^[I].MInfo, ']');
    If Msgs^[I].TLen > 0 Then WriteLn(F, '  ', TxtStr(Msgs^[I].TOfs, Msgs^[I].TLen));
  End;
  Close(F);
  If IOResult <> 0 Then;
  Dummy0 := Ask('Conversation enregistr'#130'e : ' + Fn, AppName, MB_OK Or MB_ICONINFO);
End;

Procedure FindDlg;
Var S : String; I, St : LongInt;
Begin
  S := '';
  If Not InputBox('Rechercher', '', 'Nom (ou partie du nom) de la conversation :', S, False) Then Exit;
  S := UpS(TrimS(S));
  If S = '' Then Exit;
  St := MaxL(0, CurDlg + 1);
  For I := 0 To DlgN - 1 Do
    If Pos(S, UpS(EntLabel(Dlgs[(St + I) Mod DlgN].E))) > 0 Then
    Begin
      OpenDlg((St + I) Mod DlgN);
      Exit;
    End;
  Dummy0 := Ask('Aucune conversation ne contient ' + S + '.', AppName, MB_OK Or MB_ICONINFO);
End;

Procedure HelpApi;
Begin
  TextBox('Obtenir un api_id',
    'Telegram n''accepte que les programmes enregistr'#130's : chaque utilisateur d''un client non officiel ' +
    'doit cr'#130'er sa propre application (gratuite).',
    '1. Ouvrez https://my.telegram.org dans un navigateur et connectez-vous avec votre num'#130'ro de ' +
    't'#130'l'#130'phone (le code arrive dans l''application Telegram).',
    '2. Choisissez API development tools et remplissez le formulaire (titre et nom court au choix, ' +
    'plateforme Desktop).',
    '3. Notez api_id (un nombre) et api_hash (32 caract'#138'res hexad'#130'cimaux).',
    '4. Ici : Options, Param'#138'tres de connexion ; entrez-les puis Fichier, Connexion.',
    'Ne communiquez jamais api_hash ni le code de connexion '#133' quelqu''un d''autre.');
End;

Procedure HelpUse;
Begin
  TextBox('Utilisation',
    'Liste de gauche : vos conversations (# canal, @ groupe). Clic : ouvrir ; bouton 2 : menu. ' +
    'Ctrl+Haut/Bas : conversation pr'#130'c'#130'dente ou suivante ; F5 : actualiser.',
    'Ligne du bas : tapez le message puis Entr'#130'e ou Envoyer. Page pr'#130'c./suiv. et la molette font ' +
    'd'#130'filer les messages ; Messages plus anciens en haut de la conversation.',
    'Photos re'#135'ues : double-clic sur [Photo] pour l''afficher (bouton 2 : l''enregistrer).',
    'Cam'#130'ra : Photo prend une image et propose de l''envoyer ; Vid'#130'o enregistre 10 s au plus ' +
    '(message vid'#130'o rond si coch'#130') puis propose de l''envoyer.',
    'Fichiers : C:\TELEGRAM (session chiffr'#130'e SESSION.DAT, photos, vid'#130'os, conversations).',
    'Options, Journal du protocole : '#130'changes MTProto avec les serveurs de Telegram.');
End;

Procedure About;
Begin
  TextBox('A propos de la Messagerie Telegram',
    AppVer,
    'Client Telegram pour OS2-Zero, '#130'crit en Pascal : protocole MTProto 2.0 (cl'#130' Diffie-Hellman, ' +
    'AES-256-IGE, SHA-256), couche ' + IStr(TlLayer) + ' du sch'#130'ma TL, transports TCP et HTTPS, ' +
    'mot de passe SRP (validation en deux '#130'tapes).',
    'Cam'#130'ra USB (CAMERA.DLL) : photos JPEG et messages vid'#130'o H.264 / MP4.',
    'Telegram est une marque de ses propri'#130'taires ; ce programme n''est pas un client officiel.',
    '(c) 2026 Sylvain Maltais - https://www.gladir.com/os2-0',
    '');
End;

Procedure DoMenu(Id : LongInt);
Begin
  Case Id Of
    CM_CONNECT : ConnectCmd;
    CM_LOGOUT :
      If Ask('Se d'#130'connecter du compte Telegram ? La session enregistr'#130'e sur ce poste sera effac'#130'e.',
        AppName, MB_YESNO Or MB_ICONQUESTION) = MBID_YES Then CmdPush(OP_LOGOUT, '', 0);
    CM_SAVECONV : SaveConv;
    CM_SAVEPHOTO : SavePhotoCmd;
    CM_QUIT : Dummy0 := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_REFRESH : If LoggedIn Then CmdPush(OP_DIALOGS, '', 0);
    CM_FIND : FindDlg;
    CM_NEXTDLG : If CurDlg < DlgN - 1 Then OpenDlg(CurDlg + 1);
    CM_PREVDLG : If CurDlg > 0 Then OpenDlg(CurDlg - 1);
    CM_OPENSEL : OpenDlg(ListSel);
    CM_OLDER : If LoggedIn And HistMore Then CmdPush(OP_OLDER, '', 0);
    CM_READ : If LoggedIn And (CurDlg >= 0) Then CmdPush(OP_READ, '', 0);
    CM_SENDFILE : SendFileCmd;
    CM_CAMERA : CamOpenWin(0);
    CM_SNAP : CamOpenWin(1);
    CM_VIDMSG : CamOpenWin(2);
    CM_SETTINGS : SettingsDialog;
    CM_SOUND :
      Begin
        SoundOn := Not SoundOn;
        SaveOptions;
      End;
    CM_LOGWIN : LogToggle;
    CM_HELPAPI : HelpApi;
    CM_HELPUSE : HelpUse;
    CM_ABOUT : About;
  End;
  UpdateMenus;
End;

{ ==================================================================== }
{ Souris, clavier, minuterie                                            }
{ ==================================================================== }

Var
  LastMX : LongInt;

Function ListAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  ListAt := -1;
  If (X < 0) Or (X >= LW - SbW) Or (Y < HdH) Or (Y >= CH - StH) Then Exit;
  K := ListTop + (Y - HdH) Div ItH;
  If (K >= 0) And (K < DlgN) Then ListAt := K;
End;

Function RowAt(X, Y : LongInt) : LongInt;
Var R, Base : LongInt;
Begin
  RowAt := -1;
  If (X < ChatX0) Or (X >= ChatX1) Or (Y < ChatTop) Or (Y >= ChatBot) Then Exit;
  If (CurDlg < 0) Or Not LoggedIn Then Exit;
  Base := ChatTop - (TotH - ScrollY - PaneH);
  For R := 0 To RowN - 1 Do
    If (Y >= Base + RowY[R]) And (Y < Base + RowY[R] + RowH[R]) Then
    Begin
      RowAt := R; Exit;
    End;
End;

Procedure Popup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If PopH <> 0 Then Dummy0 := WinDestroyWindow(PopH);
  PopH := MDone(HWND_DESKTOP);
  P[0] := X; P[1] := CH - 1 - Y;
  Dummy0 := WinMapWindowPoints(MainWnd, HWND_DESKTOP, LongInt(@P[0]), 1);
  If PopH <> 0 Then Dummy0 := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
End;

Procedure MouseDown(X, Y, Btn : LongInt);
Var K, R : LongInt;
Begin
  K := ListAt(X, Y);
  If K >= 0 Then
  Begin
    If Btn = 1 Then
    Begin
      If K <> CurDlg Then OpenDlg(K);
    End
    Else
    Begin
      ListSel := K;
      MStart;
      MItem(CM_OPENSEL, '~Ouvrir');
      MItem(CM_REFRESH, '~Actualiser la liste');
      If K = CurDlg Then MItem(CM_READ, '~Marquer comme lue');
      Popup(X, Y);
    End;
    Exit;
  End;
  R := RowAt(X, Y);
  If (R >= 0) And (Btn = 1) And (RowK[R] = RK_MORE) Then
  Begin
    DoMenu(CM_OLDER);
    Exit;
  End;
  If (Btn = 2) And (X >= ChatX0) And (Y >= ChatTop) And (Y < ChatBot) And LoggedIn And (CurDlg >= 0) Then
  Begin
    MStart;
    If (R >= 0) And (RowK[R] = RK_MEDIA) And (Msgs^[RowM[R]].MK = MK_PHOTO) Then
    Begin
      PendMenu := RowM[R];
      MItem(CM_VIEWPHOTO, '~Afficher la photo');
      MSep;
    End;
    MItem(CM_OLDER, 'Messages plus ~anciens');
    MItem(CM_SAVECONV, '~Enregistrer la conversation');
    MSep;
    MItem(CM_SENDFILE, 'Envoyer une ~image...');
    MItem(CM_SNAP, 'Prendre une ~photo et l''envoyer');
    MItem(CM_VIDMSG, 'Enregistrer un message ~vid'#130'o');
    Popup(X, Y);
  End;
End;

Procedure MouseDbl(X, Y : LongInt);
Var R : LongInt;
Begin
  R := RowAt(X, Y);
  If R < 0 Then Exit;
  If (RowM[R] >= 0) And (RowM[R] < MsgN) And (Msgs^[RowM[R]].MK = MK_PHOTO) Then OpenPhoto(RowM[R]);
End;

Procedure ScrollChat(D : LongInt);
Begin
  ScrollY := ScrollY + D;
  SyncScroll;
  InvalidateAll;
  { en haut : messages plus anciens }
  If (ScrollY >= MaxScrollY) And HistMore And Not HistBusy And (D > 0) Then CmdPush(OP_OLDER, '', 0);
End;

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Begin
  KeyDown := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then Begin SendText; Exit; End;
    If Vk = PVK_PAGEUP Then Begin ScrollChat(PaneH - 32); Exit; End;
    If Vk = PVK_PAGEDOWN Then Begin ScrollChat(-(PaneH - 32)); Exit; End;
    If ((Fl And KC_CTRL) <> 0) And (Vk = PVK_DOWN) Then Begin DoMenu(CM_NEXTDLG); Exit; End;
    If ((Fl And KC_CTRL) <> 0) And (Vk = PVK_UP) Then Begin DoMenu(CM_PREVDLG); Exit; End;
    If ((Fl And KC_CTRL) <> 0) And (Vk = PVK_END) Then Begin ScrollY := 0; SyncScroll; InvalidateAll; Exit; End;
    If Vk = PVK_F1 Then Begin DoMenu(CM_HELPUSE); Exit; End;
    If Vk = PVK_F1 + 2 Then Begin DoMenu(CM_QUIT); Exit; End;
    If Vk = PVK_F1 + 4 Then Begin DoMenu(CM_REFRESH); Exit; End;
  End;
  KeyDown := False;
End;

{ evenement de la tache reseau }
Procedure OnEvent(K : LongInt);
Var AtBottom : Boolean; T, Ti : String;
Begin
  Case K Of
    EV_STATE :
      Begin
        UpdateMenus;
        InvalidateAll;
        If Not InModal Then
          Case NState Of
            ST_PHONE : If (ApiId <> 0) And Not LoggedIn Then Dummy0 := WinPostMsg(MainWnd, WM_USER + 10, ST_PHONE, 0);
            ST_CODE : Dummy0 := WinPostMsg(MainWnd, WM_USER + 10, ST_CODE, 0);
            ST_PASS : Dummy0 := WinPostMsg(MainWnd, WM_USER + 10, ST_PASS, 0);
          End;
      End;
    EV_DIALOGS :
      Begin
        If CurDlg <> LastDlgShown Then
        Begin
          LastDlgShown := CurDlg; ScrollY := 0;
        End;
        If CurDlg >= 0 Then ListSel := CurDlg;
        BuildRows;
        SyncScroll;
        UpdateMenus;
        InvalidateAll;
      End;
    EV_HISTORY :
      Begin
        AtBottom := ScrollY < 24;
        T := '';
        If CurDlg <> LastDlgShown Then
        Begin
          LastDlgShown := CurDlg; AtBottom := True;
        End;
        { garder la meme vue si on etait remonte (messages plus anciens) }
        K := TotH;
        BuildRows;
        If AtBottom Then ScrollY := 0;
        SyncScroll;
        UpdateMenus;
        InvalidateAll;
      End;
    EV_ERROR :
      Begin
        T := ErrText; Ti := ErrTitle;
        If ViewWait <> 0 Then ViewWait := 0;
        Dummy0 := Ask(T, Ti + ' - ' + AppName, MB_OK Or MB_ICONWARNING);
      End;
    EV_PROGRESS : InvalidateAll;
    EV_PHOTO :
      If ViewWait = 1 Then
      Begin
        If DlOk And (DlBuf.N > 0) Then
        Begin
          ViewSrc.N := 0;
          BufAdd(ViewSrc, DlBuf.P, DlBuf.N);
          ViewDone := 0; ViewWait := 2;
          ViewReq := 1;
          ViewShow;
        End
        Else ViewWait := 0;
      End;
    EV_NEWMSG :
      If SoundOn Then Dummy0 := WinAlarm(HWND_DESKTOP, 0);
    EV_SENT : ;
  End;
End;

Procedure OnTimer;
Var Bmp : TBuf;
Begin
  LogFlush;
  If CamWnd <> 0 Then
  Begin
    If CamSeen <> FrameSeq Then
    Begin
      CamSeen := FrameSeq;
      CamDirect;
    End;
    If VidRec And ((MsNow - VidT0) Div 1000 <> CamRecS) Then
    Begin
      CamRecS := (MsNow - VidT0) Div 1000;
      CamDirectMsg;
    End;
    If CamErr < 0 Then
    Begin
      CamStatus('La cam'#130'ra s''est arr'#136't'#130'e (' + IStr(CamErr) + ').');
      CamErr := 0;
    End;
  End;
  If InModal Then Exit;
  If (CamWait = 1) And (PhotoDone = 1) Then CamPhotoReady
  Else If (CamWait = 2) And VidDone Then CamVideoReady;
  If (ViewWait = 2) And (ViewDone = 1) Then
  Begin
    ViewWait := 0;
    If ViewRc <> 0 Then SetStat('Photo illisible (' + IStr(ViewRc) + ')')
    Else SetStat('Photo ' + IStr(ViewW) + ' x ' + IStr(ViewH));
    ViewShow;
  End;
  If BmpWait And (BmpDone = 1) Then
  Begin
    BmpWait := False;
    If BmpRc = 0 Then SendJpeg(PhotoJpg, BmpEnt, BmpCaption)
    Else Dummy0 := Ask('Seules les images BMP 24 bits non compress'#130'es sont accept'#130'es.', AppName,
      MB_OK Or MB_ICONWARNING);
    BmpSrc.N := 0;
  End;
End;

Function MainProc2(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Id, Cmd, Pos0 : LongInt;
Begin
  MainProc2 := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc2 := 0;
    WM_SIZE :
      Begin
        Layout;
        BuildRows;
        SyncScroll;
        InvalidateAll;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_SEND Then SendText
      Else If Lo16(Mp1) = CM_VIEWPHOTO Then OpenPhoto(PendMenu)
      Else DoMenu(Lo16(Mp1));
    WM_CONTROL : ;
    WM_TIMER : OnTimer;
    WM_TGEVENT : OnEvent(Mp1);
    WM_USER + 10 :
      If Not InModal Then
        Case Mp1 Of
          ST_PHONE : If NState = ST_PHONE Then PhoneDialog;
          ST_CODE : If NState = ST_CODE Then CodeDialog;
          ST_PASS : If NState = ST_PASS Then PassDialog;
        End;
    WM_VSCROLL :
      Begin
        Id := Lo16(Mp1); Cmd := Hi16(Mp2); Pos0 := S16(Mp2);
        If (Id = 0) And (LastMX < LW) Then Id := ID_LISTSB;
        If Id = ID_LISTSB Then
        Begin
          Case Cmd Of
            SB_LINEUP : Dec(ListTop);
            SB_LINEDOWN : Inc(ListTop);
            SB_PAGEUP : Dec(ListTop, ListRows);
            SB_PAGEDOWN : Inc(ListTop, ListRows);
            SB_SLIDERTRACK, SB_SLIDERPOSITION : ListTop := Pos0;
          End;
          SyncScroll;
          InvalidateAll;
        End
        Else
          Case Cmd Of
            SB_LINEUP : ScrollChat(48);
            SB_LINEDOWN : ScrollChat(-48);
            SB_PAGEUP : ScrollChat(PaneH - 32);
            SB_PAGEDOWN : ScrollChat(-(PaneH - 32));
            SB_SLIDERTRACK, SB_SLIDERPOSITION :
              Begin
                ScrollY := MaxScrollY - Pos0 * 16;
                SyncScroll;
                InvalidateAll;
              End;
          End;
      End;
    WM_BUTTON1DOWN, WM_BUTTON2DOWN :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If Msg = WM_BUTTON1DOWN Then MouseDown(X, Y, 1) Else MouseDown(X, Y, 2);
        Dummy0 := WinSetFocus(HWND_DESKTOP, Inp);
        MainProc2 := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseDbl(X, Y);
        MainProc2 := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        LastMX := S16(Mp1);
        MainProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And KeyDown(Lo16(Mp1), Lo16(Mp2), Hi16(Mp2)) Then MainProc2 := 1
      Else MainProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_SETFOCUS :
      If (Mp2 <> 0) And (Inp <> 0) Then Dummy0 := WinPostMsg(H, WM_USER + 9, 0, 0);
    WM_USER + 9 : If DlgFrm = 0 Then Dummy0 := WinSetFocus(HWND_DESKTOP, Inp);
    WM_CLOSE : Dummy0 := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    MainProc2 := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  UiEnter;
  MainProc := MainProc2(H, Msg, Mp1, Mp2);
  UiLeave;
End;

{ ==================================================================== }
{ Mode /TEST (COM1) : chiffrement, SRP, connexion a un centre           }
{ ==================================================================== }

Function Hx(P : PBytes; N : LongInt) : String;
Const H : String[16] = '0123456789abcdef';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 0 To N - 1 Do
    If Length(S) < 250 Then S := S + H[(P^[I] Shr 4) + 1] + H[(P^[I] And 15) + 1];
  Hx := S;
End;

Function HexIn(S : String; P : PBytes) : LongInt;
Var I, V, N : LongInt; C : Char;
Begin
  N := 0;
  For I := 1 To Length(S) Div 2 Do
  Begin
    V := 0;
    C := S[I * 2 - 1]; If C <= '9' Then V := Ord(C) - 48 Else V := (Ord(C) Or 32) - 87;
    C := S[I * 2]; If C <= '9' Then V := V * 16 + Ord(C) - 48 Else V := V * 16 + (Ord(C) Or 32) - 87;
    P^[N] := V; Inc(N);
  End;
  HexIn := N;
End;

Const
  { groupe MODP de 2048 bits (RFC 3526), pour l'essai du calcul SRP }
  TP1 = 'FFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A67CC74020BBEA63B139B22514A08798E3404DDEF9519B3CD3A431B302B0A6DF25F1437';
  TP2 = '4FE1356D6D51C245E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B7EDEE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3DC2007CB8A163BF05';
  TP3 = '98DA48361C55D39A69163FA8FD24CF5F83655D23DCA3AD961C62F356208552BB9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3B';
  TP4 = 'E39E772C180E86039B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183995497CEA956AE515D2261898FA051015728E5A8AACAA68FFFFFFFFFFFFFFFF';

{ contenu d'un tampon sur COM1 (lignes Tag + 64 octets en hexadecimal) }
Procedure HexDump(Const Tag : String; P : PBytes; N : LongInt);
Var I : LongInt;
Begin
  I := 0;
  While I < N Do
  Begin
    Log(Tag + Hx(@P^[I], MinL(64, N - I)));
    I := I + 64;
  End;
End;

Procedure SrpSelfTest;
Var Pb : Array[0..255] Of Byte; Ar, Br, A, Bb : Array[0..255] Of Byte; M1 : TB32;
    Bp, Bg, Bx, Bv : TBig; Mc : TMont; I, T0 : LongInt;
Begin
  HexIn(TP1, @Pb[0]); HexIn(TP2, @Pb[64]); HexIn(TP3, @Pb[128]); HexIn(TP4, @Pb[192]);
  PwP.N := 0; BufAdd(PwP, @Pb, 256);
  PwG := 3;
  PwSalt1.N := 0; PwSalt2.N := 0;
  For I := 0 To 31 Do Begin Ar[I] := I + 1; Br[I] := 200 - I; End;
  BufAdd(PwSalt1, @Ar, 32); BufAdd(PwSalt2, @Br, 16);
  { B = g^b mod p, b = 0x22 x 256 }
  FillChar(Br, 256, $22);
  BigFromBytes(Bp, @Pb, 256);
  BigSetInt(Bg, 3);
  MontInit(Mc, Bp);
  BigFromBytes(Bx, @Br, 256);
  BigMod(Bx, Bp);
  ModExp(Mc, Bg, Bx, Bv);
  BigToBytes(Bv, @Bb, 256);
  PwB.N := 0; BufAdd(PwB, @Bb, 256);
  FillChar(Ar, 256, $11);
  T0 := MsCount;
  If SrpCompute('Mot de passe 2026', @Ar, @A, @M1) Then
  Begin
    Log('SRP en ' + IStr(MsCount - T0) + ' ms');
    Log('SRP B  ' + Hx(@Bb, 32));
    Log('SRP A  ' + Hx(@A, 32) + '...' + Hx(@A[224], 32));
    Log('SRP M1 ' + Hx(@M1, 32));
  End
  Else Log('SRP echec ' + IStr(SrpWhy) + ' p=' + IStr(PwP.N) + ' b=' + IStr(PwB.N) + ' ' + Hx(@Bb, 16));
End;

Procedure RunTest;
Var Req : TBuf; R, T0, X : LongInt; Ok : Boolean; S : String; Jb : TBuf; W, H : LongInt;
    Img : Array[0..64 * 48 * 3 - 1] Of Byte;
Begin
  Log('TELEGRAM /TEST');
  T0 := MsCount;
  Log('Schema : couche ' + IStr(TlLayer));
  { JPEG : mire 64 x 48 }
  For H := 0 To 47 Do
    For W := 0 To 63 Do
    Begin
      Img[(H * 64 + W) * 3] := W * 4; Img[(H * 64 + W) * 3 + 1] := H * 5; Img[(H * 64 + W) * 3 + 2] := 128;
    End;
  BufInit(Jb);
  JpegEncode(LongInt(@Img), 64, 48, 192, Jb);
  Ok := JpegDims(Jb.P, Jb.N, W, H);
  Log('JPEG ' + IStr(Jb.N) + ' octets ' + IStr(W) + 'x' + IStr(H) + ' ' + Hx(Jb.P, 16));
  HexDump('JH:', Jb.P, Jb.N);
  { video : 3 images de la mire }
  BgrW[0] := 0;
  VidW := 64; VidH := 48;
  VidCap := 4 * 1024 * 1024;
  If DosAllocMem(LongInt(@VidData), VidCap, $13) = 0 Then
  Begin
    MakeSpsPps(64, 48);
    VidN := 0; VidLen := 0; VidRound := False;
    For X := 0 To 2 Do
    Begin
      FrameToYuv(LongInt(@Img), 64, 48);
      VidAddFrame;
    End;
    BufInit(Mp4);
    Mp4Build(Mp4, R);
    Log('MP4 ' + IStr(Mp4.N) + ' octets, ' + IStr(VidN) + ' images, SPS ' + Hx(@Sps, SpsN));
    HexDump('MH:', Mp4.P, Mp4.N);
  End;
  SrpSelfTest;
  If ParamStr(2) <> '' Then
  Begin
    CnSock := -1;
    OptProxy := ParamStr(2);
    OptTest := ParamStr(3) = 'T';
    TrMode := TR_HTTPS;
    If ApiId = 0 Then
    Begin
      ApiId := 1; ApiHash := '0123456789abcdef0123456789abcdef';
    End;
    SesNew(2);
    T0 := MsCount;
    Ok := CreateAuthKey;
    If Not Ok Then Log('Echec cle (' + AkStep + ') : ' + NetErr)
    Else Log('Cle creee en ' + IStr(MsCount - T0) + ' ms');
    If Ok Then
    Begin
      BufInit(Req);
      WI(Req, TL_help_getNearestDc);
      R := RpcCall(Req);
      Log('help.getNearestDc -> ' + IStr(R) + ' pays=' + DS(RpcRes, NmCountry) + ' dc=' +
        IStr(DI(RpcRes, NameIx('nearest_dc'))));
      Req.N := 0;
      WI(Req, TL_auth_sendCode); WA(Req, '15145550123'); WI(Req, ApiId); WA(Req, ApiHash);
      WI(Req, TL_codeSettings); WI(Req, 0);
      R := RpcCall(Req);
      Log('auth.sendCode -> ' + IStr(R) + ' ' + RpcMsg + ' ' + NetErr);
    End;
  End;
  Log('TELEGRAM fin');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, T, NetTid : LongInt;

BEGIN
  TestMode := UpS(ParamStr(1)) = '/TEST';
  LockSem := 0;
  Dummy0 := DosCreateMutexSem(0, LongInt(@LockSem), 0, 0);
  LockOn := LockSem <> 0;
  Ents := Nil; Msgs := Nil; Txt := Nil;
  Dummy0 := DosAllocMem(LongInt(@Ents), SizeOf(TEnts), $13);
  Dummy0 := DosAllocMem(LongInt(@Msgs), SizeOf(TMsgs), $13);
  Dummy0 := DosAllocMem(LongInt(@Txt), TxtMax, $13);
  If (Ents = Nil) Or (Msgs = Nil) Or (Txt = Nil) Then Dummy0 := DosExit(1, 8);
  EntN := 0; DlgN := 0; MsgN := 0; TxtN := 0; CurDlg := -1; SelfE := -1;
  CnSock := -1;
  BufInit(OutB); BufInit(InB); BufInit(PlB);
  BufInit(PwSalt1); BufInit(PwSalt2); BufInit(PwP); BufInit(PwB);
  BufInit(UpBuf); BufInit(DlBuf);
  Progress := -1; LastDlgShown := -2;
  AesInitTables;
  RndStir;
  TlInit;
  NmInit;
  NState := ST_OFF; StatTxt := 'Hors ligne';
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadOptions;
  WkInit;
  If TestMode Then
  Begin
    RunTest;
    WkQuit := 1;
    Dummy0 := DosSleep(100);
    Dummy0 := DosExit(1, 0);
  End;
  Frame := 0; MainWnd := 0; Inp := 0; MenuBar := 0; PopH := 0;
  CamFrame := 0; CamWnd := 0; ViewFrame := 0; LogFrame := 0; LogLb := 0;
  Dummy0 := WinRegisterClass(Hab, Z('TgMain'), LongInt(@MainProc), CS_SIZEREDRAW, 0);
  Dummy0 := WinRegisterClass(Hab, Z('TgDlg'), LongInt(@DlgProc), 0, 0);
  Dummy0 := WinRegisterClass(Hab, Z('TgCam'), LongInt(@CamProc), 0, 0);
  Dummy0 := WinRegisterClass(Hab, Z('TgView'), LongInt(@ViewProc), 0, 0);
  Dummy0 := WinRegisterClass(Hab, Z('TgLog'), LongInt(@LogProc), CS_SIZEREDRAW, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z2('TgMain'), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy0 := DosExit(1, 1);
  UiEnter;
  Inp := WinCreateWindow(MainWnd, WC_ENTRYFIELD, Z(''), WS_VISIBLE Or ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP,
                         4, 22, 300, 22, MainWnd, HWND_TOP, ID_INPUT, 0, 0);
  Dummy0 := WinSendMsg(Inp, EM_SETTEXTLIMIT, 250, 0);
  SendBtn := WinCreateWindow(MainWnd, WC_BUTTON, Z('~Envoyer'), WS_VISIBLE Or BS_PUSHBUTTON Or WS_TABSTOP,
                             0, 0, 90, 26, MainWnd, HWND_TOP, ID_SEND, 0, 0);
  ListSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                            ID_LISTSB, 0, 0);
  MsgSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           ID_MSGSB, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinL(Sw, 820); Fh := MinL(Sh, 600);
  If Sw > 640 Then Fh := MinL(Sh - 40, 600);
  Dummy0 := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxL(0, (Sh - Fh) Div 2), Fw, Fh,
                            SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  SyncScroll;
  UpdateMenus;
  { tache reseau }
  NetQuit := False;
  NetTid := 0;
  Dummy0 := DosCreateThread(LongInt(@NetTid), LongInt(@NetThread), 0, 0, 1048576);
  If (ApiId <> 0) And (ApiHash <> '') Then CmdPush(OP_START, '', 0)
  Else SetState(ST_OFF, 'api_id et api_hash manquants : Options, Param'#138'tres de connexion');
  Dummy0 := WinStartTimer(Hab, MainWnd, 1, 100);
  Dummy0 := WinSetFocus(HWND_DESKTOP, Inp);
  UiLeave;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy0 := WinDispatchMsg(Hab, LongInt(@Qmsg));
  { fin : la tache reseau termine son appel en cours (3 s au plus) }
  BigLock;
  NetQuit := True; NetStop := True;
  BigUnlock;
  CamStopRun;
  WkQuit := 1;
  T := 0;
  While NetAlive And (T < 150) Do
  Begin
    Dummy0 := DosSleep(20);
    Inc(T);
  End;
  Dummy0 := WinDestroyWindow(Frame);
  Dummy0 := WinDestroyMsgQueue(Hmq);
  Dummy0 := WinTerminate(Hab);
  Dummy0 := DosExit(1, 0);
END.
