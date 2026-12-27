{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2LX)
  @description: LXDEMO - programme LX d'OS/2 (Presentation Manager) dont
                le menu, les touches, la boite de dialogue, les chaines,
                le bitmap, la police et la table des associations viennent
                des ressources liees par RC dans l'executable LX.
}

{ Exemple de la commande RC d'OS2-Zero (C:\RC, demande 276).

  Le programme est un executable LX (format d'OS/2 2.x et Warp) produit
  par OS2PC -COS2LX ; RC ajoute ses ressources a l'executable LX (objet
  de ressources et table des ressources de l'en-tete LX), comme le RC
  d'IBM :
    OS2PC -COS2LX LXDEMO.PAS LXDEMO.EXE   (le programme)
    RC LXDEMO.RC LXDEMO.EXE               (compile LXDEMO.RES et le lie)
  - WinCreateStdWindow avec FCF_MENU et FCF_ACCELTABLE charge le MENU 1
    et l'ACCELTABLE 1 (F1, F3) ;
  - WinLoadString lit le titre et les textes de la STRINGTABLE ;
  - WinDlgBox affiche le DLGTEMPLATE 500 (A propos) ;
  - GpiLoadBitmap charge le BITMAP 10 (un BMP de Windows que RC a
    converti au format d'OS/2 1.x) dessine par GpiWCBitBlt, tel quel
    et agrandi ;
  - DosGetResource lit la FONT 20 (une police .FNT de Windows convertie
    par RC au format des polices d'OS/2) : le programme dessine lui-meme
    les caracteres a partir des images de la police (le GPI d'OS2-Zero
    n'a que la police du systeme) et affiche ses mesures (FOCAMETRICS) ;
  - DosGetResource lit l'ASSOCTABLE 30 (nom, filtre, drapeaux, icone).
  Pour un programme LX, PMWIN appelle les procedures de fenetre avec la
  convention _System d'OS/2 : ClientProc est declaree Cdecl.
  Sans ressources (programme non lie), il affiche un message qui
  explique la commande RC a lancer. }

Program LxDemo;

{$R-,S-,I-}

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MENU = 4; FCF_SIZEBORDER = 8;
  FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20; FCF_TASKLIST = $800;
  FCF_ACCELTABLE = $8000;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_DARKBLUE = 9;
  CLR_DARKGREEN = 12; CLR_DARKRED = 10;
  DT_LEFT = 0; DT_CENTER = $100; DT_VCENTER = $400; DT_TOP = 0;
  ROP_SRCCOPY = $CC; BBO_IGNORE = 2;
  MM_SETITEMATTR = $0192; MIA_CHECKED = $2000;
  FID_MENU = $8005;
  RT_FONT = 7; RT_ASSOCTABLE = 17;
  { numeros de LXDEMO.H }
  ID_LXDEMO = 1;
  IDM_APROPOS = 101; IDM_QUITTER = 102;
  IDM_BITMAP = 111; IDM_POLICE = 112; IDM_ASSOC = 113;
  IDD_APROPOS = 500;
  IDB_IMAGE = 10; IDF_BLOC = 20; IDA_ASSOC = 30;
  IDS_TITRE = 1; IDS_BITMAP = 2; IDS_POLICE = 3; IDS_ASSOC = 4; IDS_AIDE = 5;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinLoadString(Hab, Hmod, Id, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinDlgBox(HPar, HOwn, Proc, Hmod, Id, PCreate : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function GpiLoadBitmap(Hps, Hmod, Id, W, H : LongInt) : LongInt; External 'PMGPI';
Function GpiDeleteBitmap(Hbm : LongInt) : LongInt; External 'PMGPI';
Function GpiWCBitBlt(Hps, Hbm, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiSetPel(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function DosGetResource(Hmod, Typ, Id, PPb : LongInt) : LongInt; External 'DOSCALLS';

Type
  TOctets = Array[0..65535] Of Byte;
  POctets = ^TOctets;

Var
  Hab, Hmq, Frame, Client, Fl, Dummy : LongInt;
  AvecRes, VoirBmp, VoirPolice, VoirAssoc : Boolean;
  Qmsg : Array[0..7] Of LongInt;
  Txt, Txt2 : Array[0..255] Of Char;
  Titre, Aide, LBitmap, LPolice, LAssoc : String;
  Police, Assoc : POctets;

{ chaine Pascal -> chaine terminee par un zero (pour PM) }
Function Z(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt[K - 1] := S[K];
  Txt[Length(S)] := #0;
  Z := LongInt(@Txt);
End;

Function Z2(S : String) : LongInt;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do Txt2[K - 1] := S[K];
  Txt2[Length(S)] := #0;
  Z2 := LongInt(@Txt2);
End;

Function NumStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  NumStr := S;
End;

Function HexW(N : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; K : Integer;
Begin
  S := '';
  For K := 3 DownTo 0 Do S := S + H[((N Shr (K * 4)) And 15) + 1];
  HexW := S;
End;

{ chaine de la STRINGTABLE (vide si absente) }
Function Chaine(Id : LongInt) : String;
Var
  Buf : Array[0..255] Of Char;
  N, K : LongInt;
  S : String;
Begin
  N := WinLoadString(Hab, 0, Id, 255, LongInt(@Buf));
  S := '';
  For K := 0 To N - 1 Do S := S + Buf[K];
  Chaine := S;
End;

Function RdW(P : POctets; O : LongInt) : LongInt;
Begin
  RdW := P^[O] Or (LongInt(P^[O + 1]) Shl 8);
End;

Function RdL(P : POctets; O : LongInt) : LongInt;
Begin
  RdL := RdW(P, O) Or (RdW(P, O + 2) Shl 16);
End;

{ chaine ASCIIZ a la position O (O avance apres le zero) }
Function RdZ(P : POctets; Var O : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (P^[O] <> 0) And (Length(S) < 200) Do
  Begin
    S := S + Chr(P^[O]);
    Inc(O);
  End;
  Inc(O);
  RdZ := S;
End;

{ texte a la position (X, Y) (coin bas gauche de la ligne de 16 pels) }
Procedure Texte(Hps, X, Y, C : LongInt; S : String);
Var R : Array[0..3] Of LongInt;
Begin
  R[0] := X; R[1] := Y; R[2] := X + 8 * Length(S) + 8; R[3] := Y + 16;
  Dummy := WinDrawText(Hps, -1, Z(S), LongInt(@R), C, CLR_WHITE, DT_LEFT Or DT_VCENTER);
End;

{ ----- police de la ressource FONT 20 (format des polices d'OS/2) -----
  FOCASIGNATURE (FFFFFFFEh, taille), FOCAMETRICS (1, taille, famille,
  nom, mesures : premier caractere en +42, dernier relatif en +44 apres
  les deux noms), FONTDEFINITIONHEADER (2, taille, fsFontdef,
  fsChardef, usCellSize, xCellWidth, yCellHeight...), puis un
  FONTCHARDEF par caractere (deplacement de l'image, largeur) ; image :
  colonnes de 8 pels, une ligne par octet, de haut en bas. }
Function PoliceNom : String;
Var S : String; K, M : LongInt;
Begin
  S := '';
  M := RdL(Police, 4);
  For K := 0 To 31 Do
    If (Police^[M + 40 + K] <> 0) And (Length(S) = K) Then S := S + Chr(Police^[M + 40 + K]);
  PoliceNom := S;
End;

{ dessine S avec la police ; rend la largeur en pels }
Function DessinePolice(Hps, X, Y, C : LongInt; S : String) : LongInt;
Var
  M, D, Ch, First, NCh, Cell, Hgt, I, Idx, Img, Wd, Col, Row, B, V, X0 : LongInt;
  Pt : Array[0..1] Of LongInt;
Begin
  M := RdL(Police, 4);
  D := M + RdL(Police, M + 4);
  First := RdW(Police, M + 72 + 42);
  NCh := RdW(Police, M + 72 + 44) + 1;
  Cell := RdW(Police, D + 12);
  Hgt := RdW(Police, D + 16);
  Ch := D + RdL(Police, D + 4);
  Dummy := GpiSetColor(Hps, C);
  X0 := X;
  For I := 1 To Length(S) Do
  Begin
    Idx := Ord(S[I]) - First;
    If (Idx < 0) Or (Idx >= NCh) Then Idx := 0;
    Img := RdL(Police, Ch + Idx * Cell);
    Wd := RdW(Police, Ch + Idx * Cell + 4);
    For Col := 0 To (Wd + 7) Div 8 - 1 Do
      For Row := 0 To Hgt - 1 Do
      Begin
        V := Police^[Img + Col * Hgt + Row];
        If V <> 0 Then
          For B := 0 To 7 Do
            If (V And ($80 Shr B)) <> 0 Then
            Begin
              Pt[0] := X + Col * 8 + B;
              Pt[1] := Y + Hgt - 1 - Row;
              Dummy := GpiSetPel(Hps, LongInt(@Pt));
            End;
      End;
    X := X + Wd;
  End;
  DessinePolice := X - X0;
End;

Procedure Cocher(Id : LongInt; Oui : Boolean);
Var Menu : LongInt;
Begin
  Menu := WinWindowFromID(Frame, FID_MENU);
  If Oui Then Dummy := WinSendMsg(Menu, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(Menu, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure Peindre(H : LongInt);
Var
  Hps, Hbm, Y, O, N, K, M, Fla, Ico : LongInt;
  Rc : Array[0..3] Of LongInt;
  Ap : Array[0..7] Of LongInt;
  S, Nm, Ft : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
  If Not AvecRes Then
  Begin
    Dummy := WinDrawText(Hps, -1, Z('Pas de ressources : lancer RC LXDEMO.RC LXDEMO.EXE'),
                         LongInt(@Rc), CLR_RED, CLR_WHITE, DT_CENTER Or DT_VCENTER);
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  Y := Rc[3] - 22;
  Texte(Hps, 8, Y, CLR_BLACK, Aide);
  Y := Y - 22;
  If VoirBmp Then
  Begin
    Texte(Hps, 8, Y, CLR_DARKBLUE, LBitmap);
    Hbm := GpiLoadBitmap(Hps, 0, IDB_IMAGE, 0, 0);
    If Hbm <> 0 Then
    Begin
      { tel quel : cible (16, Y-72)-(112, Y-8), source (0, 0) }
      Ap[0] := 16; Ap[1] := Y - 72; Ap[2] := 16 + 96; Ap[3] := Y - 8;
      Ap[4] := 0; Ap[5] := 0;
      Dummy := GpiWCBitBlt(Hps, Hbm, 3, LongInt(@Ap), ROP_SRCCOPY, BBO_IGNORE);
      { agrandi deux fois : 4 points (cible puis source) }
      Ap[0] := 128; Ap[1] := Y - 136; Ap[2] := 128 + 192; Ap[3] := Y - 8;
      Ap[4] := 0; Ap[5] := 0; Ap[6] := 96; Ap[7] := 64;
      Dummy := GpiWCBitBlt(Hps, Hbm, 4, LongInt(@Ap), ROP_SRCCOPY, BBO_IGNORE);
      Texte(Hps, 336, Y - 56, CLR_BLACK, '96 x 64, 16 couleurs');
      Texte(Hps, 336, Y - 76, CLR_BLACK, '(tel quel et agrandi');
      Texte(Hps, 336, Y - 96, CLR_BLACK, ' par GpiWCBitBlt)');
      Dummy := GpiDeleteBitmap(Hbm);
    End
    Else
      Texte(Hps, 16, Y - 40, CLR_RED, 'GpiLoadBitmap a echoue');
    Y := Y - 150;
  End;
  If VoirPolice Then
  Begin
    Texte(Hps, 8, Y, CLR_DARKBLUE, LPolice);
    If Police <> Nil Then
    Begin
      M := RdL(Police, 4);
      Nm := PoliceNom;
      K := DessinePolice(Hps, 16, Y - 22, CLR_DARKRED, Nm + ' : ABC xyz 0123 !?');
      Ft := '"' + Nm + '", ' + NumStr(RdW(Police, M + 72 + 50) Div 10) + ' points, ' +
            NumStr(RdW(Police, RdL(Police, 4) + RdL(Police, M + 4) + 16)) + ' pels, caracteres ' +
            NumStr(RdW(Police, M + 72 + 42)) + ' a ' +
            NumStr(RdW(Police, M + 72 + 42) + RdW(Police, M + 72 + 44));
      Texte(Hps, 16, Y - 42, CLR_BLACK, Ft);
    End
    Else
      Texte(Hps, 16, Y - 22, CLR_RED, 'DosGetResource(RT_FONT, 20) a echoue');
    Y := Y - 62;
  End;
  If VoirAssoc Then
  Begin
    Texte(Hps, 8, Y, CLR_DARKBLUE, LAssoc);
    If Assoc <> Nil Then
    Begin
      N := RdW(Assoc, 0);
      O := 2;
      For K := 1 To N Do
      Begin
        Nm := RdZ(Assoc, O);
        S := RdZ(Assoc, O);
        Fla := RdW(Assoc, O);
        Ico := RdW(Assoc, O + 2);
        O := O + 4 + Ico;
        Y := Y - 18;
        Texte(Hps, 16, Y, CLR_BLACK, '"' + Nm + '", "' + S + '", drapeaux ' + HexW(Fla) +
              'h, ic' + #147 + 'ne ' + NumStr(Ico) + ' octets');
      End;
    End
    Else
      Texte(Hps, 16, Y - 18, CLR_RED, 'DosGetResource(RT_ASSOCTABLE, 30) a echoue');
  End;
  Dummy := WinEndPaint(Hps);
End;

{ procedure de fenetre : convention _System pour un programme LX }
Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; Cdecl;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Peindre(H);
    WM_COMMAND :
      Case Mp1 And $FFFF Of
        IDM_APROPOS : Dummy := WinDlgBox(HWND_DESKTOP, Frame, 0, 0, IDD_APROPOS, 0);
        IDM_QUITTER : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
        IDM_BITMAP :
          Begin
            VoirBmp := Not VoirBmp;
            Cocher(IDM_BITMAP, VoirBmp);
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        IDM_POLICE :
          Begin
            VoirPolice := Not VoirPolice;
            Cocher(IDM_POLICE, VoirPolice);
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
        IDM_ASSOC :
          Begin
            VoirAssoc := Not VoirAssoc;
            Cocher(IDM_ASSOC, VoirAssoc);
            Dummy := WinInvalidateRect(H, 0, 0);
          End;
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Var P : LongInt;

Begin
  VoirBmp := True; VoirPolice := True; VoirAssoc := True;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Titre := Chaine(IDS_TITRE);
  AvecRes := Titre <> '';
  If Not AvecRes Then Titre := 'LXDEMO (sans ressources)';
  Aide := Chaine(IDS_AIDE);
  LBitmap := Chaine(IDS_BITMAP);
  LPolice := Chaine(IDS_POLICE);
  LAssoc := Chaine(IDS_ASSOC);
  Police := Nil; Assoc := Nil;
  P := 0;
  If (DosGetResource(0, RT_FONT, IDF_BLOC, LongInt(@P)) = 0) And (P <> 0) Then Police := POctets(P);
  P := 0;
  If (DosGetResource(0, RT_ASSOCTABLE, IDA_ASSOC, LongInt(@P)) = 0) And (P <> 0) Then Assoc := POctets(P);
  Dummy := WinRegisterClass(Hab, Z('LXDEMO'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or
        FCF_TASKLIST;
  If AvecRes Then Fl := Fl Or FCF_MENU Or FCF_ACCELTABLE;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('LXDEMO'), Z2(Titre), 0, 0,
                              ID_LXDEMO, LongInt(@Client));
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 16, 8, 608, 440,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ACTIVATE);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
End.
