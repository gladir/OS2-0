{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/ciment-0)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CEMGEMS - Clone de l'application CemGEMS (modelisation
                thermodynamique des materiaux cimentaires : hydratation,
                melange, lixiviation, carbonatation, penetration de sels)
                pour le Presentation Manager d'OS2-Zero (dossier
                Technologie).

  CemGEMS calcule l'equilibre thermodynamique (minimisation de l'energie
  libre de Gibbs, moteur GEMS3K, bases Cemdata18 et PSI/Nagra) d'une
  recette cimentaire : ciment, ajouts cimentaires (cendres volantes,
  laitier, fumee de silice, calcaire, argile calcinee), eau, sels. Ce clone
  fournit un moteur de minimisation de Gibbs simplifie mais reel :

    - Systeme chimique reduit : H2O, H+, Ca, Si, Al, Fe, S, K, Na, Mg, C, Cl
    - Phase aqueuse : 33 especes, coefficients d'activite de Truesdell-Jones
      (Debye-Hueckel etendu), activite de l'eau, force ionique ; deux sites
      fixes sur le C-S-H pour la fixation des alcalis (K+, Na+)
    - Phases solides de type Cemdata18 : C-S-H (solution solide ideale a 4
      poles), portlandite, ettringite, monosulfate, mono- et hemicarbonate,
      sel de Friedel, stratlingite, hydrogrenats, hydrotalcite, brucite,
      gypse, calcite, gibbsite, silice amorphe, ferrihydrite
    - Resolution : methode de points interieurs (fonction barriere a
      maximiser, Newton amorti, mu divise par 10 a chaque palier) puis
      polissage de Newton sur l'ensemble actif de phases (entree de la
      phase la plus sursaturee, sortie par test du ratio) ; iteration
      externe sur la force ionique, l'activite de l'eau, la masse d'eau
      libre et la masse de C-S-H (fixation des alcalis)
    - Cinetique d'hydratation : modele de Parrot-Killoh (C3S, C2S, C3A,
      C4AF), lois exponentielles pour les ajouts cimentaires, periclase
    - Processus : equilibre unique, hydratation (ages croissants, echelle
      logarithmique), melange (balayage de E/L ou du taux d'un ajout),
      lixiviation (la solution est remplacee par de l'eau pure a chaque
      pas), carbonatation (CO2 ajoute au systeme ferme), penetration de
      sels (solution saline externe)
    - Resultats : assemblage de phases (g et cm3 pour 100 g de liant),
      solution interstitielle (pH, force ionique, concentrations,
      especes), porosite, chaleur, eau liee, Ca/Si du C-S-H, tableau des
      etapes, bilan d'oxydes, graphiques (courbes et aires empilees),
      exports CSV / BMP
    - Outils : calculateur de Bogue, verification du moteur (portlandite
      dans l'eau pure), base de donnees des phases et des especes

  Ligne de commande :
    CEMGEMS [recette.CGM]
    CEMGEMS /B [recette.CGM] [sortie.CSV]   (mode lot : sans interface)
    CEMGEMS /TEST [recette.CGM]             (essai automatique sur COM1)

  Fichier de recette .CGM : texte, premiere ligne "CEMGEMS-RECETTE 1.00"
  puis une ligne cle=valeur par parametre (ciment, ajouts, formulation,
  cinetique, dernier processus et ses parametres). Exemples fournis :
  CEMI, CENDRES, LAITIER, LC3 (hydratation), BALAYAGE (melange), LIXIVIAT
  (lixiviation), CARBONAT (carbonatation), CHLORURE et SULFATES (sels).

  Aucune dependance externe : tout le code est dans ce fichier. Les
  constantes thermodynamiques sont des valeurs indicatives inspirees de
  Cemdata18 ; ce programme est pedagogique et ne remplace pas GEMS.

  Portage vers OS2-Zero de CEMGEMS.PAS du depot CIMENT-0 : le moteur
  (base de donnees, solveur de Gibbs, cinetique, processus) est repris
  tel quel et donne les memes resultats ; les recettes .CGM, les exports
  CSV et BMP et le mode lot /B sont identiques. Pour OS/2 :
    - fenetre de Presentation Manager de 640 x 431 points (tient dans un
      ecran de 640 x 480) ; barre de menus d'OS/2 construite en memoire a
      partir des huit menus d'origine (WinCreateMenu, mnemoniques ~,
      coches et choix grises mis a jour a l'ouverture d'un menu par
      MM_SETITEMATTR) ; F10 ouvre la barre de menus ;
    - la barre d'outils, le graphique empile, le panneau de la recette,
      la liste des phases et la barre d'etat sont dessines dans une image
      en memoire en 16 couleurs montree par GpiDrawBits (couche Graph,
      Crt et souris emulees sur la file de messages de PM, reprise de
      VCCTL.PAS) ;
    - boites de dialogue natives de PM, grises, dans le style d'OS/2 :
      messages et questions (WinMessageBox), saisie (champ de saisie),
      parametres (champs de saisie, listes deroulantes, cases a cocher,
      verification des valeurs a OK), boites Ouvrir et Enregistrer
      (repertoires, fichiers et tailles, masque, case Tous les fichiers),
      visionneuse de texte et listes avec barre de defilement de PM,
      graphiques dans une fenetre a part avec de vrais boutons ;
    - les longs calculs rendent la main a PM regulierement (Yield dans
      les boucles du solveur) : le bureau reste utilisable, Echap
      interrompt le calcul, les menus sont grises pendant le calcul ;
    - les tableaux de resultats et de cinetique sont alloues par
      DosAllocMem ;
    - les gardes de virgule flottante evitent les exceptions (le mot de
      controle x87 d'OS2PC laisse le debordement, la division par zero et
      l'operation invalide non masques) : elles n'agissent que dans les
      cas limites et ne changent pas les resultats ;
    - /TEST : charge une recette (CEMI.CGM par defaut), execute son
      processus et ecrit les resultats (meme format que le CSV) sur COM1,
      puis l'auto-test du moteur.
}

Program CemGEMS;

{$R-,S-,I-}

{ --------------------------------------------------------------------- }
{ Constantes generales                                                  }
{ --------------------------------------------------------------------- }

Const
 PROG_TITLE      = 'CEMGEMS Clone 1.00';
 PROG_VERSION    = '1.00';

 MENUBAR_H       = 0;           { barre de menus de PM, hors de l'image }
 TOOLBAR_H       = 24;
 STATUS_H        = 18;

 NUM_MENUS       = 8;
 MAX_MENU_ITEMS  = 16;
 MENU_FILE       = 0;
 MENU_REC        = 1;
 MENU_PROC       = 2;
 MENU_RES        = 3;
 MENU_VIEW       = 4;
 MENU_DB         = 5;
 MENU_TOOLS      = 6;
 MENU_HELP       = 7;

 LN10            = 2.302585093;

{ --------------------------------------------------------------------- }
{ Utilitaires                                                           }
{ --------------------------------------------------------------------- }

Function UpStr(Const S: String): String;
Var I: Integer; R: String;
Begin
 R := S;
 For I := 1 To Length(R) Do
  If (R[I] >= 'a') And (R[I] <= 'z') Then R[I] := Chr(Ord(R[I]) - 32);
 UpStr := R;
End;

Function TrimStr(Const S: String): String;
Var A, B: Integer;
Begin
 A := 1; B := Length(S);
 While (A <= B) And (S[A] <= ' ') Do Inc(A);
 While (B >= A) And (S[B] <= ' ') Do Dec(B);
 TrimStr := Copy(S, A, B - A + 1);
End;

Function IStr(V: LongInt): String;
Var S: String;
Begin
 Str(V, S);
 IStr := S;
End;

Function RStr(V: Real; Dec: Integer): String;
Var S: String;
Begin
 If Abs(V) >= 1E9 Then Begin Str(V:0:0, S); RStr := S; Exit; End;
 Str(V:0:Dec, S);
 RStr := S;
End;

{ Nombre reel sans zeros inutiles }
Function RTrim(V: Real; Dec: Integer): String;
Var S: String;
Begin
 S := RStr(V, Dec);
 If Pos('.', S) > 0 Then Begin
  While (Length(S) > 1) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
  If (Length(S) > 1) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
 End;
 RTrim := S;
End;

Function PadR(Const S: String; W: Integer): String;
Var R: String;
Begin
 R := S;
 While Length(R) < W Do R := R + ' ';
 PadR := Copy(R, 1, W);
End;

Function PadL(Const S: String; W: Integer): String;
Var R: String;
Begin
 R := S;
 While Length(R) < W Do R := ' ' + R;
 PadL := R;
End;

Function ParseReal(Const S: String; Var V: Real): Boolean;
Var Code: Integer; R: Real; T: String; I: Integer;
Begin
 T := TrimStr(S);
 For I := 1 To Length(T) Do If T[I] = ',' Then T[I] := '.';
 If T = '' Then Begin ParseReal := False; Exit; End;
 Val(T, R, Code);
 If Code = 0 Then Begin V := R; ParseReal := True; End
 Else ParseReal := False;
End;

Function ExtractExt(Const FN: String): String;
Var I: Integer;
Begin
 I := Length(FN);
 While (I > 0) And (FN[I] <> '.') And (FN[I] <> '\') And (FN[I] <> '/') Do Dec(I);
 If (I > 0) And (FN[I] = '.') Then ExtractExt := UpStr(Copy(FN, I, 255))
 Else ExtractExt := '';
End;

Function ChangeExt(Const FN, Ext: String): String;
Var I: Integer;
Begin
 I := Length(FN);
 While (I > 0) And (FN[I] <> '.') And (FN[I] <> '\') And (FN[I] <> '/') Do Dec(I);
 If (I > 0) And (FN[I] = '.') Then ChangeExt := Copy(FN, 1, I - 1) + Ext
 Else ChangeExt := FN + Ext;
End;

Function BaseName(Const FN: String): String;
Var I: Integer;
Begin
 I := Length(FN);
 While (I > 0) And (FN[I] <> '\') And (FN[I] <> '/') Do Dec(I);
 BaseName := Copy(FN, I + 1, 255);
End;

Function FileOK(Const FN: String): Boolean;
Var F: File;
Begin
 {$I-}
 Assign(F, FN);
 Reset(F, 1);
 {$I+}
 If IOResult = 0 Then Begin
  Close(F);
  FileOK := True;
 End
 Else FileOK := False;
End;

Function RMin(A, B: Real): Real;
Begin
 If A < B Then RMin := A Else RMin := B;
End;

Function RMax(A, B: Real): Real;
Begin
 If A > B Then RMax := A Else RMax := B;
End;

Function IMin(A, B: LongInt): LongInt;
Begin
 If A < B Then IMin := A Else IMin := B;
End;

Function IMax(A, B: LongInt): LongInt;
Begin
 If A > B Then IMax := A Else IMax := B;
End;

{ exponentielle protegee contre le depassement (reels 6 octets de TP) }
Function SExp(X: Real): Real;
Begin
 If X > 80 Then SExp := Exp(80)
 Else If X < -80 Then SExp := 0
 Else SExp := Exp(X);
End;

Function Pw(X, Y: Real): Real;
Begin
 If X <= 0 Then Pw := 0 Else Pw := SExp(Y * Ln(X));
End;
{ Horloge en millisecondes (compteur du noyau, modulo un jour comme
  l'horloge depuis minuit de l'original) }
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Function NowMs: LongInt;
Begin
 NowMs := KTicks Mod 86400000;
End;

{ --------------------------------------------------------------------- }
{ Gestion de la souris                                                  }
{ --------------------------------------------------------------------- }

Var
 MouseX, MouseY, MouseButtons : Integer;
 OldMouseX, OldMouseY, OldMouseButtons : Integer;
 MouseAvailable : Boolean;

{ ================================================================== }
{ OS2-ZERO : PRESENTATION MANAGER, GRAPH ET CRT EMULES                }
{ ================================================================== }
{ La version DOS dessine avec l'unite Graph du BGI (640 x 480, 16     }
{ couleurs) et lit le clavier et la souris dans sa propre boucle.     }
{ Ici (meme couche que VCCTL.PAS et CHEMDRAW.PAS) :                   }
{  - le dessin va dans une image en memoire de 640 x 431 (un octet    }
{    par point), montree dans la zone client d'une fenetre de PM par  }
{    GpiDrawBits (seules les zones modifiees sont recopiees) ;        }
{  - la barre de menus dessinee par la version DOS (lignes 0 a 19)    }
{    est remplacee par la barre de menus de PM, construite a partir   }
{    des tables de menus d'origine : l'image commence a la barre      }
{    d'outils ;                                                       }
{  - les routines de Graph utilisees (Line, Rectangle, Bar,           }
{    FillEllipse, OutTextXY, styles de trait et de remplissage,       }
{    SetViewPort) sont ecrites ici ;                                  }
{  - la file de messages de PM (WinPeekMsg) est videe dans des files  }
{    d'evenements : touches (WM_CHAR, en codes du BIOS de la version  }
{    DOS), clics (WM_BUTTON1DOWN), commandes des menus (WM_COMMAND) ; }
{  - les messages et les questions passent par WinMessageBox ;        }
{  - pendant qu'un graphique est montre dans sa propre fenetre (il est }
{    dessine dans l'image), la fenetre principale montre une copie de  }
{    l'image (FbSave).                                                 }

Const
 CanvasTop = 0;
 CanvasBot = 430;

Const
 NormalPut = 0;
 ClipOn = True; ClipOff = False;
 WM_SIZE = $0007; WM_COMMAND = $0020; WM_SYSCOMMAND = $0021; WM_PAINT = $0023;
 WM_CLOSE = $0029; WM_MENUEND = $0035; WM_QUIT = $002A; WM_INITMENU = $0033; WM_MOUSEMOVE = $0070;
 WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
 WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIA_CHECKED = $2000;
 MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20;
 MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
 KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
 VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A;
 VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
 SC_APPMENU = $8006; CMDSRC_ACCELERATOR = 3;
 PM_REMOVE = 1;
 FbW = 640; FbH = CanvasBot + 1;
 { commande de fermeture (WM_CLOSE) dans la file des commandes }
 CMD_CLOSE = 9999;

Type
 PointType = Record
  X, Y : Integer;
 End;
 FillPatternType = Array[1..8] Of Byte;
 TFbArr = Array[0..FbW * FbH - 1] Of Byte;
 PFbArr = ^TFbArr;

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinPeekMsg(Hab, P, HF, First, Last, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSysClassProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinSubclassWindow(H, Proc : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Procedure DosFreeMem(P : LongInt); External 'DOSCALLS';

{ police 8 x 8 (256 caracteres, page de codes 437) : police du BGI }
Const
  Font8 : Array[0..2047] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$7E,$81,$A5,$81,$BD,$99,$81,$7E,
    $7E,$FF,$DB,$FF,$C3,$E7,$FF,$7E,$6C,$FE,$FE,$FE,$7C,$38,$10,$00,
    $10,$38,$7C,$FE,$7C,$38,$10,$00,$38,$7C,$38,$FE,$FE,$7C,$38,$7C,
    $10,$10,$38,$7C,$FE,$7C,$38,$7C,$00,$00,$18,$3C,$3C,$18,$00,$00,
    $FF,$FF,$E7,$C3,$C3,$E7,$FF,$FF,$00,$3C,$66,$42,$42,$66,$3C,$00,
    $FF,$C3,$99,$BD,$BD,$99,$C3,$FF,$0F,$07,$0F,$7D,$CC,$CC,$CC,$78,
    $3C,$66,$66,$66,$3C,$18,$7E,$18,$3F,$33,$3F,$30,$30,$70,$F0,$E0,
    $7F,$63,$7F,$63,$63,$67,$E6,$C0,$99,$5A,$3C,$E7,$E7,$3C,$5A,$99,
    $80,$E0,$F8,$FE,$F8,$E0,$80,$00,$02,$0E,$3E,$FE,$3E,$0E,$02,$00,
    $18,$3C,$7E,$18,$18,$7E,$3C,$18,$66,$66,$66,$66,$66,$00,$66,$00,
    $7F,$DB,$DB,$7B,$1B,$1B,$1B,$00,$3E,$63,$38,$6C,$6C,$38,$CC,$78,
    $00,$00,$00,$00,$7E,$7E,$7E,$00,$18,$3C,$7E,$18,$7E,$3C,$18,$FF,
    $18,$3C,$7E,$18,$18,$18,$18,$00,$18,$18,$18,$18,$7E,$3C,$18,$00,
    $00,$18,$0C,$FE,$0C,$18,$00,$00,$00,$30,$60,$FE,$60,$30,$00,$00,
    $00,$00,$C0,$C0,$C0,$FE,$00,$00,$00,$24,$66,$FF,$66,$24,$00,$00,
    $00,$18,$3C,$7E,$FF,$FF,$00,$00,$00,$FF,$FF,$7E,$3C,$18,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$30,$78,$78,$78,$30,$00,$30,$00,
    $6C,$6C,$6C,$00,$00,$00,$00,$00,$6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
    $30,$7C,$C0,$78,$0C,$F8,$30,$00,$00,$C6,$CC,$18,$30,$66,$C6,$00,
    $38,$6C,$38,$76,$DC,$CC,$76,$00,$60,$60,$C0,$00,$00,$00,$00,$00,
    $18,$30,$60,$60,$60,$30,$18,$00,$60,$30,$18,$18,$18,$30,$60,$00,
    $00,$66,$3C,$FF,$3C,$66,$00,$00,$00,$30,$30,$FC,$30,$30,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$60,$00,$00,$00,$FC,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$00,$06,$0C,$18,$30,$60,$C0,$80,$00,
    $7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,$30,$70,$30,$30,$30,$30,$FC,$00,
    $78,$CC,$0C,$38,$60,$CC,$FC,$00,$78,$CC,$0C,$38,$0C,$CC,$78,$00,
    $1C,$3C,$6C,$CC,$FE,$0C,$1E,$00,$FC,$C0,$F8,$0C,$0C,$CC,$78,$00,
    $38,$60,$C0,$F8,$CC,$CC,$78,$00,$FC,$CC,$0C,$18,$30,$30,$30,$00,
    $78,$CC,$CC,$78,$CC,$CC,$78,$00,$78,$CC,$CC,$7C,$0C,$18,$70,$00,
    $00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$60,
    $18,$30,$60,$C0,$60,$30,$18,$00,$00,$00,$FC,$00,$00,$FC,$00,$00,
    $60,$30,$18,$0C,$18,$30,$60,$00,$78,$CC,$0C,$18,$30,$00,$30,$00,
    $7C,$C6,$DE,$DE,$DE,$C0,$78,$00,$38,$6C,$C6,$C6,$FE,$C6,$C6,$00,
    $FC,$C6,$C6,$FC,$C6,$C6,$FC,$00,$7C,$C6,$C6,$C0,$C0,$C6,$7C,$00,
    $F8,$CC,$C6,$C6,$C6,$CC,$F8,$00,$FE,$C0,$C0,$FC,$C0,$C0,$FE,$00,
    $FE,$C0,$C0,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C0,$CE,$C6,$C6,$7E,$00,
    $C6,$C6,$C6,$FE,$C6,$C6,$C6,$00,$78,$30,$30,$30,$30,$30,$78,$00,
    $1E,$06,$06,$06,$C6,$C6,$7C,$00,$C6,$CC,$D8,$F0,$D8,$CC,$C6,$00,
    $C0,$C0,$C0,$C0,$C0,$C0,$FE,$00,$C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
    $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $FC,$C6,$C6,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$06,
    $FC,$C6,$C6,$FC,$C6,$C6,$C6,$00,$78,$CC,$60,$30,$18,$CC,$78,$00,
    $FC,$30,$30,$30,$30,$30,$30,$00,$C6,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $C6,$C6,$C6,$C6,$C6,$6C,$38,$00,$C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
    $C6,$C6,$6C,$38,$6C,$C6,$C6,$00,$C3,$C3,$66,$3C,$18,$18,$18,$00,
    $FE,$0C,$18,$30,$60,$C0,$FE,$00,$3C,$30,$30,$30,$30,$30,$3C,$00,
    $C0,$60,$30,$18,$0C,$06,$03,$00,$3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
    $00,$38,$6C,$C6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $30,$30,$18,$00,$00,$00,$00,$00,$00,$00,$7C,$06,$7E,$C6,$7E,$00,
    $C0,$C0,$FC,$C6,$C6,$E6,$DC,$00,$00,$00,$7C,$C6,$C0,$C0,$7E,$00,
    $06,$06,$7E,$C6,$C6,$CE,$76,$00,$00,$00,$7C,$C6,$FE,$C0,$7E,$00,
    $1E,$30,$7C,$30,$30,$30,$30,$00,$00,$00,$7E,$C6,$CE,$76,$06,$7C,
    $C0,$C0,$FC,$C6,$C6,$C6,$C6,$00,$18,$00,$38,$18,$18,$18,$3C,$00,
    $18,$00,$38,$18,$18,$18,$18,$F0,$C0,$C0,$CC,$D8,$F0,$D8,$CC,$00,
    $38,$18,$18,$18,$18,$18,$3C,$00,$00,$00,$CC,$FE,$D6,$C6,$C6,$00,
    $00,$00,$FC,$C6,$C6,$C6,$C6,$00,$00,$00,$7C,$C6,$C6,$C6,$7C,$00,
    $00,$00,$FC,$C6,$C6,$E6,$DC,$C0,$00,$00,$7E,$C6,$C6,$CE,$76,$06,
    $00,$00,$6E,$70,$60,$60,$60,$00,$00,$00,$7C,$C0,$7C,$06,$FC,$00,
    $30,$30,$7C,$30,$30,$30,$1C,$00,$00,$00,$C6,$C6,$C6,$C6,$7E,$00,
    $00,$00,$C6,$C6,$C6,$6C,$38,$00,$00,$00,$C6,$C6,$D6,$FE,$6C,$00,
    $00,$00,$C6,$6C,$38,$6C,$C6,$00,$00,$00,$C6,$C6,$CE,$76,$06,$7C,
    $00,$00,$FC,$18,$30,$60,$FC,$00,$1C,$30,$30,$E0,$30,$30,$1C,$00,
    $18,$18,$18,$00,$18,$18,$18,$00,$E0,$30,$30,$1C,$30,$30,$E0,$00,
    $76,$DC,$00,$00,$00,$00,$00,$00,$00,$10,$38,$6C,$C6,$C6,$FE,$00,
    $78,$CC,$C0,$CC,$78,$18,$0C,$78,$00,$CC,$00,$CC,$CC,$CC,$7E,$00,
    $1C,$00,$78,$CC,$FC,$C0,$78,$00,$7E,$C3,$3C,$06,$3E,$66,$3F,$00,
    $CC,$00,$78,$0C,$7C,$CC,$7E,$00,$E0,$00,$78,$0C,$7C,$CC,$7E,$00,
    $30,$30,$78,$0C,$7C,$CC,$7E,$00,$00,$00,$78,$C0,$C0,$78,$0C,$38,
    $7E,$C3,$3C,$66,$7E,$60,$3C,$00,$CC,$00,$78,$CC,$FC,$C0,$78,$00,
    $E0,$00,$78,$CC,$FC,$C0,$78,$00,$CC,$00,$70,$30,$30,$30,$78,$00,
    $7C,$C6,$38,$18,$18,$18,$3C,$00,$E0,$00,$70,$30,$30,$30,$78,$00,
    $C6,$38,$6C,$C6,$FE,$C6,$C6,$00,$30,$30,$00,$78,$CC,$FC,$CC,$00,
    $1C,$00,$FC,$60,$78,$60,$FC,$00,$00,$00,$7F,$0C,$7F,$CC,$7F,$00,
    $3E,$6C,$CC,$FE,$CC,$CC,$CE,$00,$78,$CC,$00,$78,$CC,$CC,$78,$00,
    $00,$CC,$00,$78,$CC,$CC,$78,$00,$00,$E0,$00,$78,$CC,$CC,$78,$00,
    $78,$CC,$00,$CC,$CC,$CC,$7E,$00,$00,$E0,$00,$CC,$CC,$CC,$7E,$00,
    $00,$CC,$00,$CC,$CC,$7C,$0C,$F8,$C3,$18,$3C,$66,$66,$3C,$18,$00,
    $CC,$00,$CC,$CC,$CC,$CC,$78,$00,$18,$18,$7E,$C0,$C0,$7E,$18,$18,
    $38,$6C,$64,$F0,$60,$E6,$FC,$00,$CC,$CC,$78,$FC,$30,$FC,$30,$30,
    $F8,$CC,$CC,$FA,$C6,$CF,$C6,$C7,$0E,$1B,$18,$3C,$18,$18,$D8,$70,
    $1C,$00,$78,$0C,$7C,$CC,$7E,$00,$38,$00,$70,$30,$30,$30,$78,$00,
    $00,$1C,$00,$78,$CC,$CC,$78,$00,$00,$1C,$00,$CC,$CC,$CC,$7E,$00,
    $00,$F8,$00,$F8,$CC,$CC,$CC,$00,$FC,$00,$CC,$EC,$FC,$DC,$CC,$00,
    $3C,$6C,$6C,$3E,$00,$7E,$00,$00,$38,$6C,$6C,$38,$00,$7C,$00,$00,
    $30,$00,$30,$60,$C0,$CC,$78,$00,$00,$00,$00,$FC,$C0,$C0,$00,$00,
    $00,$00,$00,$FC,$0C,$0C,$00,$00,$C3,$C6,$CC,$DE,$33,$66,$CC,$0F,
    $C3,$C6,$CC,$DB,$37,$6F,$CF,$03,$18,$18,$00,$18,$18,$18,$18,$00,
    $00,$33,$66,$CC,$66,$33,$00,$00,$00,$CC,$66,$33,$66,$CC,$00,$00,
    $22,$88,$22,$88,$22,$88,$22,$88,$55,$AA,$55,$AA,$55,$AA,$55,$AA,
    $DB,$77,$DB,$EE,$DB,$77,$DB,$EE,$18,$18,$18,$18,$18,$18,$18,$18,
    $18,$18,$18,$18,$F8,$18,$18,$18,$18,$18,$F8,$18,$F8,$18,$18,$18,
    $36,$36,$36,$36,$F6,$36,$36,$36,$00,$00,$00,$00,$FE,$36,$36,$36,
    $00,$00,$F8,$18,$F8,$18,$18,$18,$36,$36,$F6,$06,$F6,$36,$36,$36,
    $36,$36,$36,$36,$36,$36,$36,$36,$00,$00,$FE,$06,$F6,$36,$36,$36,
    $36,$36,$F6,$06,$FE,$00,$00,$00,$36,$36,$36,$36,$FE,$00,$00,$00,
    $18,$18,$F8,$18,$F8,$00,$00,$00,$00,$00,$00,$00,$F8,$18,$18,$18,
    $18,$18,$18,$18,$1F,$00,$00,$00,$18,$18,$18,$18,$FF,$00,$00,$00,
    $00,$00,$00,$00,$FF,$18,$18,$18,$18,$18,$18,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$FF,$00,$00,$00,$18,$18,$18,$18,$FF,$18,$18,$18,
    $18,$18,$1F,$18,$1F,$18,$18,$18,$36,$36,$36,$36,$37,$36,$36,$36,
    $36,$36,$37,$30,$3F,$00,$00,$00,$00,$00,$3F,$30,$37,$36,$36,$36,
    $36,$36,$F7,$00,$FF,$00,$00,$00,$00,$00,$FF,$00,$F7,$36,$36,$36,
    $36,$36,$37,$30,$37,$36,$36,$36,$00,$00,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$F7,$00,$F7,$36,$36,$36,$18,$18,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$36,$36,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$18,$18,$18,
    $00,$00,$00,$00,$FF,$36,$36,$36,$36,$36,$36,$36,$3F,$00,$00,$00,
    $18,$18,$1F,$18,$1F,$00,$00,$00,$00,$00,$1F,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$3F,$36,$36,$36,$36,$36,$36,$36,$FF,$36,$36,$36,
    $18,$18,$FF,$18,$FF,$18,$18,$18,$18,$18,$18,$18,$F8,$00,$00,$00,
    $00,$00,$00,$00,$1F,$18,$18,$18,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,
    $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$FF,$FF,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$76,$DC,$C8,$DC,$76,$00,$00,$78,$CC,$F8,$CC,$F8,$C0,$C0,
    $00,$FC,$CC,$C0,$C0,$C0,$C0,$00,$00,$FE,$6C,$6C,$6C,$6C,$6C,$00,
    $FC,$CC,$60,$30,$60,$CC,$FC,$00,$00,$00,$7E,$D8,$D8,$D8,$70,$00,
    $00,$66,$66,$66,$66,$7C,$60,$C0,$00,$76,$DC,$18,$18,$18,$18,$00,
    $FC,$30,$78,$CC,$CC,$78,$30,$FC,$38,$6C,$C6,$FE,$C6,$6C,$38,$00,
    $38,$6C,$C6,$C6,$6C,$6C,$EE,$00,$1C,$30,$18,$7C,$CC,$CC,$78,$00,
    $00,$00,$7E,$DB,$DB,$7E,$00,$00,$06,$0C,$7E,$DB,$DB,$7E,$60,$C0,
    $38,$60,$C0,$F8,$C0,$60,$38,$00,$78,$CC,$CC,$CC,$CC,$CC,$CC,$00,
    $00,$FC,$00,$FC,$00,$FC,$00,$00,$30,$30,$FC,$30,$30,$00,$FC,$00,
    $60,$30,$18,$30,$60,$00,$FC,$00,$18,$30,$60,$30,$18,$00,$FC,$00,
    $0E,$1B,$1B,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$D8,$D8,$70,
    $30,$30,$00,$FC,$00,$30,$30,$00,$00,$76,$DC,$00,$76,$DC,$00,$00,
    $38,$6C,$6C,$38,$00,$00,$00,$00,$00,$00,$00,$18,$18,$00,$00,$00,
    $00,$00,$00,$00,$18,$00,$00,$00,$0F,$0C,$0C,$0C,$EC,$6C,$3C,$1C,
    $78,$6C,$6C,$6C,$6C,$00,$00,$00,$70,$18,$30,$60,$78,$00,$00,$00,
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);

Var
 OsHab, OsHmq, OsFrame, OsClient, Dummy, OsMenu : LongInt;
 Fb : Array[0..FbW * FbH - 1] Of Byte;     { image, lignes de bas en haut }
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;   { BITMAPINFO2 et palette }
 DirtyX1, DirtyY1, DirtyX2, DirtyY2 : LongInt;
 GColor, GBk, GFillStyle, GFillColor, GLineStyle, GThick, GWrite : LongInt;
 GLinePat, GTextSz, GJustH, GJustV : LongInt;
 EvMX, EvMY : LongInt;
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..4095] Of Byte;
 MenuT : Array[0..16383] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 OsTitle : String;
 MnemoKeys : String;                         { lettres des titres de menus }
 { fenetre de Graph (SetViewPort) : origine et rectangle de decoupe }
 VOX, VOY, ClipX1, ClipY1, ClipX2, ClipY2 : LongInt;
 GFillPat : Array[1..8] Of Byte;
 { Crt emule : touches (codes du BIOS), commandes des menus, souris }
 KeyQ : Array[0..127] Of LongInt;
 KeyH, KeyT, PendScan : LongInt;
 CmdQ : Array[0..31] Of LongInt;
 CmdH, CmdT : LongInt;
 MBtn, MLatch : LongInt;
 MenuUp, MenuStale, WasActive : LongInt;
 { copie de l'image pendant qu'un graphique occupe l'image (PicUp) }
 FbSave : PFbArr;
 PicUp : Boolean;
 { calcul en cours (menus grises) et interruption demandee }
 Busy : Boolean;
 UserAbort : Boolean;
 { boites modales de PM : fenetre qui recoit la saisie, profondeur }
 PmTopFr : LongInt;
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;          { 0 : ouverte, 1 : OK, 2 : annulee }

{ --- utilitaires --- }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
 Q := Pointer(A);
 Q^ := V;
End;

Procedure WrW(A, V : LongInt);
Begin
 WrB(A, V And 255);
 WrB(A + 1, (V Shr 8) And 255);
End;

Procedure WrL(A, V : LongInt);
Begin
 WrW(A, V And $FFFF);
 WrW(A + 2, (V Shr 16) And $FFFF);
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
 For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
 WrB(A + Length(S), 0);
End;

Function OsZ(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ), S);
 OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
 PutZ(LongInt(@NameZ2), S);
 OsZ2 := LongInt(@NameZ2);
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

Function Min2(A, B : LongInt) : LongInt;
Begin
 If A < B Then Min2 := A Else Min2 := B;
End;

Function Max2(A, B : LongInt) : LongInt;
Begin
 If A > B Then Max2 := A Else Max2 := B;
End;

{ --- image et zones modifiees --- }

Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If DirtyX1 < 0 Then
 Begin
  DirtyX1 := X1; DirtyY1 := Y1; DirtyX2 := X2; DirtyY2 := Y2;
 End
 Else
 Begin
  If X1 < DirtyX1 Then DirtyX1 := X1;
  If Y1 < DirtyY1 Then DirtyY1 := Y1;
  If X2 > DirtyX2 Then DirtyX2 := X2;
  If Y2 > DirtyY2 Then DirtyY2 := Y2;
 End;
End;

Procedure Plot(X, Y, C : LongInt);
Var A : LongInt;
Begin
 If (X < ClipX1) Or (Y < ClipY1) Or (X > ClipX2) Or (Y > ClipY2) Then Exit;
 A := (FbH - 1 - Y) * FbW + X;
 If GWrite = XORPut Then Fb[A] := (Fb[A] Xor C) And 255 Else Fb[A] := C And 255;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Var A, X : LongInt;
Begin
 If (Y < ClipY1) Or (Y > ClipY2) Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If X2 < X1 Then Exit;
 A := (FbH - 1 - Y) * FbW;
 If GWrite = XORPut Then
  For X := X1 To X2 Do Fb[A + X] := (Fb[A + X] Xor C) And 255
 Else
  For X := X1 To X2 Do Fb[A + X] := C And 255;
End;

{ motif de remplissage : bit du point (X, Y) }
Function FillBit(X, Y : LongInt) : Boolean;
Var B : LongInt;
Begin
 Case GFillStyle Of
  EmptyFill : B := 0;
  SolidFill : B := $FF;
  LineFill : If (Y And 7) < 2 Then B := $FF Else B := 0;
  LtSlashFill, SlashFill : B := $80 Shr ((X + Y) And 7);
  BkSlashFill, LtBkSlashFill : B := $01 Shl ((X + Y) And 7);
  HatchFill : If (Y And 7) = 0 Then B := $FF Else B := $80;
  XHatchFill : B := ($80 Shr ((X + Y) And 7)) Or ($01 Shl ((X + Y) And 7));
  InterleaveFill : If (Y And 1) = 0 Then B := $CC Else B := $33;
  WideDotFill : If (Y And 7) = 0 Then B := $80 Else B := 0;
  CloseDotFill : If (Y And 1) = 0 Then B := $88 Else B := 0;
  UserFill : B := GFillPat[(Y And 7) + 1];
 Else
  B := $FF;
 End;
 FillBit := (B And ($80 Shr (X And 7))) <> 0;
End;

{ ligne horizontale remplie selon le motif (bits a 0 : couleur de fond) }
Procedure FillSpan(X1, X2, Y : LongInt);
Var X : LongInt;
Begin
 If GFillStyle = SolidFill Then
 Begin
  HSpan(X1, X2, Y, GFillColor);
  Exit;
 End;
 For X := X1 To X2 Do
  If FillBit(X, Y) Then Plot(X, Y, GFillColor) Else Plot(X, Y, GBk);
End;

{ --- Graph : etat --- }

Procedure SetColor(C : Integer);
Begin
 C := C And 255;
 GColor := C;
End;

Function GetColor : Integer;
Begin
 GetColor := GColor;
End;

Procedure SetLineStyle(Style : Integer; Pattern : Word; Thick : Integer);
Begin
 GLineStyle := Style;
 Case Style Of
  DottedLn : GLinePat := $CCCC;
  CenterLn : GLinePat := $FC78;
  DashedLn : GLinePat := $F8F8;
  UserBitLn : GLinePat := Pattern;
 Else
  GLinePat := $FFFF;
 End;
 If Thick >= 3 Then GThick := 3 Else GThick := 1;
End;

Procedure SetFillStyle(Pattern : Integer; Color : Integer);
Begin
 GFillStyle := Pattern;
 GFillColor := Color And 255;
End;

Procedure SetTextStyle(Font, Dir, Size : Integer);
Begin
 If Size < 1 Then Size := 1;
 If Size > 10 Then Size := 10;
 GTextSz := Size;
End;

Procedure SetTextJustify(H, V : Integer);
Begin
 GJustH := H;
 GJustV := V;
End;

{ --- Graph : traits --- }

Procedure LineThin(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  If (GLinePat And ($8000 Shr (N And 15))) <> 0 Then Plot(X1, Y1, GColor);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
  E2 := 2 * E;
  If E2 >= Dy Then
  Begin
   E := E + Dy; X1 := X1 + Sx;
  End;
  If E2 <= Dx Then
  Begin
   E := E + Dx; Y1 := Y1 + Sy;
  End;
 End;
End;

Procedure LineA(X1, Y1, X2, Y2 : Integer);
Begin
 GTouch(Min2(X1, X2) - 1, Min2(Y1, Y2) - 1, Max2(X1, X2) + 1, Max2(Y1, Y2) + 1);
 If GThick = 3 Then
 Begin
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then
  Begin
   LineThin(X1, Y1 - 1, X2, Y2 - 1); LineThin(X1, Y1, X2, Y2); LineThin(X1, Y1 + 1, X2, Y2 + 1);
  End
  Else
  Begin
   LineThin(X1 - 1, Y1, X2 - 1, Y2); LineThin(X1, Y1, X2, Y2); LineThin(X1 + 1, Y1, X2 + 1, Y2);
  End;
 End
 Else LineThin(X1, Y1, X2, Y2);
End;

Procedure RectangleA(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1, Y1, X2, Y1); LineA(X2, Y1, X2, Y2);
 LineA(X2, Y2, X1, Y2); LineA(X1, Y2, X1, Y1);
End;

Procedure BarA(X1, Y1, X2, Y2 : Integer);
Var Y, T : LongInt;
Begin
 If X1 > X2 Then
 Begin
  T := X1; X1 := X2; X2 := T;
 End;
 If Y1 > Y2 Then
 Begin
  T := Y1; Y1 := Y2; Y2 := T;
 End;
 GTouch(X1, Y1, X2, Y2);
 For Y := Y1 To Y2 Do FillSpan(X1, X2, Y);
End;

Procedure PutPixelA(X, Y : Integer; C : Word);
Begin
 GTouch(X, Y, X, Y);
 Plot(X, Y, C);
End;

Function GetPixelA(X, Y : Integer) : Word;
Begin
 If (X < 0) Or (Y < 0) Or (X >= FbW) Or (Y >= FbH) Then GetPixelA := 0
 Else GetPixelA := Fb[(FbH - 1 - Y) * FbW + X];
End;

{ --- Graph : ellipses (angles en degres, sens trigonometrique) --- }

Procedure EllipseA(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Var A, A2, Steps, K, Px, Py, Qx, Qy : LongInt; T : Double;
Begin
 If (XR = 0) And (YR = 0) Then
 Begin
  PutPixelA(X, Y, GColor);
  Exit;
 End;
 A := StAngle; A2 := EndAngle;
 If A2 <= A Then A2 := A2 + 360;
 If (StAngle = 0) And (EndAngle = 360) Then A2 := 360;
 Steps := ((A2 - A) * (XR + YR)) Div 60 + 8;
 If Steps > 720 Then Steps := 720;
 GTouch(X - XR - 2, Y - YR - 2, X + XR + 2, Y + YR + 2);
 T := A * Pi / 180;
 Px := X + Round(XR * Cos(T)); Py := Y - Round(YR * Sin(T));
 For K := 1 To Steps Do
 Begin
  T := (A + (A2 - A) * K / Steps) * Pi / 180;
  Qx := X + Round(XR * Cos(T)); Qy := Y - Round(YR * Sin(T));
  If (Qx <> Px) Or (Qy <> Py) Then
  Begin
   If GThick = 3 Then LineA(Px, Py, Qx, Qy) Else LineThin(Px, Py, Qx, Qy);
   Px := Qx; Py := Qy;
  End;
 End;
End;

Procedure FillEllipseA(X, Y : Integer; XR, YR : Word);
Var Dy, W : LongInt; T : Double;
Begin
 GTouch(X - XR - 1, Y - YR - 1, X + XR + 1, Y + YR + 1);
 For Dy := -YR To YR Do
 Begin
  If YR = 0 Then W := XR
  Else
  Begin
   T := 1 - (Dy * Dy) / (YR * 1.0 * YR);
   If T < 0 Then T := 0;
   W := Round(XR * Sqrt(T));
  End;
  FillSpan(X - W, X + W, Y + Dy);
 End;
 EllipseA(X, Y, 0, 360, XR, YR);
End;

Procedure ArcA(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 EllipseA(X, Y, StAngle, EndAngle, Radius, Radius);
End;

Procedure CircleA(X, Y : Integer; Radius : Word);
Begin
 EllipseA(X, Y, 0, 360, Radius, Radius);
End;

{ --- Graph : texte (police 8 x 8 agrandie GTextSz fois, fond transparent) --- }

Procedure OutTextXYA(X, Y : Integer; S : String);
Var I, R, K, B, C, Sz, W, Cx, R0 : LongInt; Hat : Boolean;
Begin
 If S = '' Then Exit;
 Sz := GTextSz;
 W := Length(S) * 8 * Sz;
 If GJustH = CenterText Then X := X - W Div 2
 Else If GJustH = RightText Then X := X - W;
 If GJustV = CenterText Then Y := Y - 4 * Sz
 Else If GJustV = BottomText Then Y := Y - 8 * Sz;
 GTouch(X, Y - Sz, X + W - 1, Y + 8 * Sz - 1);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  { a, e, i, o, u circonflexes : dans la police 8 x 8, l'accent colle a
    la lettre ; on dessine la lettre de base puis l'accent au-dessus }
  Hat := True;
  Case C Of
   131 : C := Ord('a');
   136 : C := Ord('e');
   140 : C := Ord('i');
   147 : C := Ord('o');
   150 : C := Ord('u');
  Else Hat := False;
  End;
  If Hat Then R0 := 2 Else R0 := 0;
  Cx := X + (I - 1) * 8 * Sz;
  For R := R0 To 7 Do
  Begin
   B := Font8[C * 8 + R];
   If B <> 0 Then
    For K := 0 To 7 Do
     If (B And ($80 Shr K)) <> 0 Then
     Begin
      If Sz = 1 Then Plot(Cx + K, Y + R, GColor)
      Else For W := 0 To Sz - 1 Do
       HSpan(Cx + K * Sz, Cx + (K + 1) * Sz - 1, Y + R * Sz + W, GColor);
     End;
  End;
  If Hat Then
   For W := 0 To Sz - 1 Do
   Begin
    HSpan(Cx + 3 * Sz, Cx + 5 * Sz - 1, Y - Sz + W, GColor);
    HSpan(Cx + 2 * Sz, Cx + 3 * Sz - 1, Y + W, GColor);
    HSpan(Cx + 5 * Sz, Cx + 6 * Sz - 1, Y + W, GColor);
   End;
 End;
End;

Procedure ClearDevice;
Var K : LongInt;
Begin
 For K := 0 To FbW * FbH - 1 Do Fb[K] := GBk;
 GTouch(0, 0, FbW - 1, FbH - 1);
End;

{ --- Graph : fenetre (SetViewPort), fonctions publiques (coordonnees
  relatives a la fenetre courante) --- }

Procedure SetViewPort(X1, Y1, X2, Y2 : Integer; Clip : Boolean);
Begin
 VOX := X1; VOY := Y1;
 If Clip Then
 Begin
  ClipX1 := Max2(X1, 0); ClipY1 := Max2(Y1, 0);
  ClipX2 := Min2(X2, FbW - 1); ClipY2 := Min2(Y2, FbH - 1);
 End
 Else
 Begin
  ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 End;
End;

Procedure ClearViewPort;
Var Y : LongInt;
Begin
 GTouch(ClipX1, ClipY1, ClipX2, ClipY2);
 For Y := ClipY1 To ClipY2 Do HSpan(ClipX1, ClipX2, Y, GBk);
End;

Function GetMaxX : Integer;
Begin
 GetMaxX := FbW - 1;
End;

Function GetMaxY : Integer;
Begin
 GetMaxY := CanvasBot;
End;

Function GraphResult : Integer;
Begin
 GraphResult := 0;
End;

Procedure SetBkColor(C : Integer);
Begin
 GBk := C And 255;
End;

Procedure SetWriteMode(M : Integer);
Begin
 If M = XORPut Then GWrite := XORPut Else GWrite := NormalPut;
End;

Procedure SetFillPattern(Pat : FillPatternType; Color : Integer);
Var I : Integer;
Begin
 For I := 1 To 8 Do GFillPat[I] := Pat[I];
 GFillStyle := UserFill;
 GFillColor := Color And 255;
End;

Function TextWidth(S : String) : Integer;
Begin
 TextWidth := Length(S) * 8 * GTextSz;
End;

Function TextHeight(S : String) : Integer;
Begin
 TextHeight := 8 * GTextSz;
End;

Procedure Line(X1, Y1, X2, Y2 : Integer);
Begin
 LineA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure Rectangle(X1, Y1, X2, Y2 : Integer);
Begin
 RectangleA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure Bar(X1, Y1, X2, Y2 : Integer);
Begin
 BarA(X1 + VOX, Y1 + VOY, X2 + VOX, Y2 + VOY);
End;

Procedure PutPixel(X, Y : Integer; C : Word);
Begin
 PutPixelA(X + VOX, Y + VOY, C);
End;

Function GetPixel(X, Y : Integer) : Word;
Begin
 GetPixel := GetPixelA(X + VOX, Y + VOY);
End;

Procedure Ellipse(X, Y : Integer; StAngle, EndAngle : Word; XR, YR : Word);
Begin
 EllipseA(X + VOX, Y + VOY, StAngle, EndAngle, XR, YR);
End;

Procedure FillEllipse(X, Y : Integer; XR, YR : Word);
Begin
 FillEllipseA(X + VOX, Y + VOY, XR, YR);
End;

Procedure Arc(X, Y : Integer; StAngle, EndAngle, Radius : Word);
Begin
 ArcA(X + VOX, Y + VOY, StAngle, EndAngle, Radius);
End;

Procedure Circle(X, Y : Integer; Radius : Word);
Begin
 CircleA(X + VOX, Y + VOY, Radius);
End;

Procedure OutTextXY(X, Y : Integer; S : String);
Begin
 OutTextXYA(X + VOX, Y + VOY, S);
End;

{ --- palette de l'image (BITMAPINFO2 de 8 bits) --- }

Procedure InitBmi;
Const
 Pal : Array[0..15] Of LongInt = (
  $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
  $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, FbW);
 WrL(LongInt(@Bmi) + 8, FbH);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, Pal[I] And 255);
  WrB(A + 1, (Pal[I] Shr 8) And 255);
  WrB(A + 2, (Pal[I] Shr 16) And 255);
 End;
 GColor := White; GBk := Black; GFillStyle := SolidFill; GFillColor := White;
 GLineStyle := SolidLn; GLinePat := $FFFF; GThick := 1; GWrite := NormalPut;
 GTextSz := 1; GJustH := LeftText; GJustV := TopText;
 VOX := 0; VOY := 0; ClipX1 := 0; ClipY1 := 0; ClipX2 := FbW - 1; ClipY2 := FbH - 1;
 KeyH := 0; KeyT := 0; PendScan := -1; MenuUp := 0; MenuStale := 0; WasActive := 1;
 CmdH := 0; CmdT := 0; MBtn := 0; MLatch := 0;
 DirtyX1 := -1;
End;

{ --- affichage dans la zone client --- }

{ montrer la zone X1..X2, Y1..Y2 de l'image Src (Y vers le bas) dans une
  zone client de Hc points de haut : la ligne Y de l'image est la ligne
  Hc - 1 - Y du client }
Procedure BlitTo(Hps, Hc, X1, Y1, X2, Y2, Src : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 If Y1 < 0 Then Y1 := 0;
 If Y2 > FbH - 1 Then Y2 := FbH - 1;
 If X1 < 0 Then X1 := 0;
 If X2 > FbW - 1 Then X2 := FbW - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 P[0] := X1; P[1] := Hc - 1 - Y2; P[2] := X2 + 1; P[3] := Hc - Y1;
 P[4] := X1; P[5] := FbH - 1 - Y2; P[6] := X2 + 1; P[7] := FbH - Y1;
 Dummy := GpiDrawBits(Hps, Src, LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ zone de l'image dans la fenetre principale (la copie FbSave pendant
  qu'un graphique occupe l'image) }
Procedure Blit(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
 If Y1 < CanvasTop Then Y1 := CanvasTop;
 If Y2 > CanvasBot Then Y2 := CanvasBot;
 If PicUp And (FbSave <> Nil) Then
  BlitTo(Hps, CanvasBot + 1, X1, Y1, X2, Y2, LongInt(FbSave))
 Else
  BlitTo(Hps, CanvasBot + 1, X1, Y1, X2, Y2, LongInt(@Fb));
End;

{ envoyer a l'ecran ce qui a change depuis le dernier appel }
Procedure FlushScreen;
Var Hps, Cap : LongInt;
Begin
 If OsClient = 0 Then Exit;
 { l'image contient un graphique (fenetre a part) : rien a montrer ici }
 If PicUp Then Exit;
 { PM ne decoupe pas le dessin par les fenetres qui recouvrent celle-ci :
   rien n'est montre hors de WM_PAINT quand un menu est ouvert ou que la
   fenetre n'est pas active ; tout est remontre au retour }
 Cap := WinQueryCapture(HWND_DESKTOP);
 If (MenuUp <> 0) And (Cap = 0) Then
 Begin
  Inc(MenuStale);
  If MenuStale > 5 Then MenuUp := 0;
 End
 Else MenuStale := 0;
 If (MenuUp <> 0) Or ((Cap <> 0) And (Cap <> OsClient)) Or
    (WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame) Then
 Begin
  WasActive := 0;
  Exit;
 End;
 If WasActive = 0 Then
 Begin
  GTouch(0, 0, FbW - 1, FbH - 1);
  WasActive := 1;
 End;
 If DirtyX1 < 0 Then Exit;
 Hps := WinGetPS(OsClient);
 If Hps <> 0 Then
 Begin
  Blit(Hps, DirtyX1, DirtyY1, DirtyX2, DirtyY2);
  Dummy := WinReleasePS(Hps);
 End;
 DirtyX1 := -1;
End;

{ Alt + lettre -> code de balayage du clavier du PC }
Function AltScan(C : Char) : LongInt;
Const
 R1 : String[10] = 'QWERTYUIOP';
 R2 : String[9] = 'ASDFGHJKL';
 R3 : String[7] = 'ZXCVBNM';
Begin
 AltScan := 0;
 C := UpCase(C);
 If Pos(C, R1) > 0 Then AltScan := 15 + Pos(C, R1);
 If Pos(C, R2) > 0 Then AltScan := 29 + Pos(C, R2);
 If Pos(C, R3) > 0 Then AltScan := 43 + Pos(C, R3);
End;

{ touche de PM (WM_CHAR) -> code de la version DOS : caractere = Ord,
  touche etendue = 256 + code de balayage du BIOS }
Function KeyCode(Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Ch, Vk, K : LongInt;
Begin
 KeyCode := -1;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Exit;
 K := -1;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_ESC : K := 27;
   VK_NEWLINE, VK_ENTER : K := 13;
   VK_BACKSPACE : K := 8;
   VK_TAB : If (Fl And KC_SHIFT) <> 0 Then K := 271 Else K := 9;
   VK_BACKTAB : K := 271;
   VK_UP : K := 328;
   VK_DOWN : K := 336;
   VK_LEFT : If (Fl And KC_CTRL) <> 0 Then K := 371 Else K := 331;
   VK_RIGHT : If (Fl And KC_CTRL) <> 0 Then K := 372 Else K := 333;
   VK_HOME : If (Fl And KC_CTRL) <> 0 Then K := 375 Else K := 327;
   VK_END : If (Fl And KC_CTRL) <> 0 Then K := 373 Else K := 335;
   VK_PAGEUP : If (Fl And KC_CTRL) <> 0 Then K := 388 Else K := 329;
   VK_PAGEDOWN : If (Fl And KC_CTRL) <> 0 Then K := 374 Else K := 337;
   VK_INSERT : K := 338;
   VK_DELETE : K := 339;
  End;
  If (Vk >= VK_F1) And (Vk <= VK_F1 + 8) And ((Fl And (KC_ALT Or KC_CTRL Or KC_SHIFT)) = 0) Then
   K := 315 + Vk - VK_F1;
 End;
 If (K < 0) And ((Fl And KC_ALT) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  { Alt + lettre d'un titre de menu : laissee a la barre de menus de PM }
  If (AltScan(Chr(Ch)) > 0) And (Pos(UpCase(Chr(Ch)), MnemoKeys) = 0) Then
   K := 256 + AltScan(Chr(Ch));
 End
 Else If (K < 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 0) And (Ch < 256) Then
 Begin
  K := Ch;
  If ((Fl And KC_CTRL) <> 0) And (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then
   K := Ord(UpCase(Chr(Ch))) - 64;
 End;
 { Ctrl + lettre sans KC_CHAR }
 If (K < 0) And ((Fl And KC_CTRL) <> 0) And ((Fl And KC_ALT) = 0) And (Ch > 0) And (Ch < 256) Then
  If (UpCase(Chr(Ch)) >= 'A') And (UpCase(Chr(Ch)) <= 'Z') Then K := Ord(UpCase(Chr(Ch))) - 64;
 KeyCode := K;
End;

Procedure MenuInit(M : LongInt); Forward;
Procedure BuildMenuBar; Forward;

Procedure KeyPush(K : LongInt);
Var N : LongInt;
Begin
 N := (KeyT + 1) And 127;
 If N = KeyH Then Exit;
 KeyQ[KeyT] := K;
 KeyT := N;
End;

Procedure CmdPush(C : LongInt);
Var N : LongInt;
Begin
 N := (CmdT + 1) And 31;
 If N = CmdH Then Exit;
 CmdQ[CmdT] := C;
 CmdT := N;
End;

{ procedure de la zone client : touches (file des touches, codes du BIOS),
  souris (position, boutons ; un clic bref reste vu une fois par
  GetMouseState) et commandes des menus (file des commandes) }
Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, LongInt(@Rc));
    Blit(Hps, 0, CanvasTop, FbW - 1, CanvasBot);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K >= 0 Then
    Begin
     KeyPush(K);
     ClientProc := 1;
    End
    Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_MOUSEMOVE :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, $0076 :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    Dummy := WinSetCapture(HWND_DESKTOP, H);
    If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then K := 1 Else K := 2;
    MBtn := MBtn Or K; MLatch := MLatch Or K;
    ClientProc := 1;
   End;
  WM_BUTTON1UP, $0075 :
   Begin
    EvMX := S16(Mp1); EvMY := CanvasBot - S16(Mp1 Shr 16);
    If Msg = WM_BUTTON1UP Then MBtn := MBtn And Not 1 Else MBtn := MBtn And Not 2;
    If MBtn = 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
    ClientProc := 1;
   End;
  WM_COMMAND : CmdPush(Lo16(Mp1));
  WM_INITMENU : Begin MenuUp := 1; MenuInit(Lo16(Mp1)); End;
  WM_MENUEND : MenuUp := 0;
  WM_CLOSE : Begin If Busy Then UserAbort := True; CmdPush(CMD_CLOSE); End;
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure PumpMessages;
Begin
 If OsHab = 0 Then Exit;
 While WinPeekMsg(OsHab, LongInt(@Qmsg), 0, 0, 0, PM_REMOVE) <> 0 Do
 Begin
  If Qmsg[1] = WM_QUIT Then CmdPush(CMD_CLOSE)
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
End;

{ --- Crt et souris emules --- }

Function KeyPressed : Boolean;
Begin
 FlushScreen;
 PumpMessages;
 If (KeyH = KeyT) And (PendScan < 0) Then Dummy := DosSleep(1);
 KeyPressed := (KeyH <> KeyT) Or (PendScan >= 0);
End;

{ touche etendue (code >= 256) : #0 puis le code de balayage }
Function ReadKey : Char;
Var K : LongInt;
Begin
 If PendScan >= 0 Then
 Begin
  ReadKey := Chr(PendScan);
  PendScan := -1;
  Exit;
 End;
 While KeyH = KeyT Do
 Begin
  FlushScreen;
  PumpMessages;
  If KeyH = KeyT Then Dummy := DosSleep(10);
 End;
 K := KeyQ[KeyH];
 KeyH := (KeyH + 1) And 127;
 If K >= 256 Then
 Begin
  PendScan := K - 256;
  ReadKey := #0;
 End
 Else ReadKey := Chr(K);
End;

Procedure Delay(Ms : Word);
Begin
 FlushScreen;
 PumpMessages;
 Dummy := DosSleep(Ms);
End;

Procedure GetMouseState(Var X, Y, Button : LongInt);
Begin
 FlushScreen;
 PumpMessages;
 X := EvMX; Y := EvMY;
 Button := MBtn Or MLatch;
 MLatch := 0;
End;

{ commande de la barre de menus en attente (CMD_CLOSE : fermeture) }
Function PollCmd(Var C : LongInt) : Boolean;
Begin
 PumpMessages;
 PollCmd := CmdH <> CmdT;
 If CmdH <> CmdT Then
 Begin
  C := CmdQ[CmdH];
  CmdH := (CmdH + 1) And 31;
 End;
End;

{ Les longs calculs (equilibres successifs, iterations du solveur)
  rendent la main a PM toutes les 50 ms environ : les messages sont
  distribues (les touches et les commandes attendent dans les files) et
  DosSleep laisse travailler les autres programmes du bureau, que PM ne
  preempte pas. }
Var YieldT : LongInt;

Procedure Yield;
Var T : LongInt;
Begin
 If OsClient = 0 Then Exit;
 T := KTicks;
 If (T - YieldT < 50) And (T >= YieldT) Then Exit;
 FlushScreen;
 PumpMessages;
 Dummy := DosSleep(1);
 YieldT := KTicks;
End;

{ --- gabarit de la barre de menus (MENUTEMPLATE) --- }

Procedure MnB(V : LongInt);
Begin
 MenuT[MenuLen] := V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
 MnB(V And 255);
 MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
 MnOpen := MenuLen;
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
 WrW(LongInt(@MenuT) + H, MenuLen - H);
 WrW(LongInt(@MenuT) + H + 4, Count);
End;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

{ --- boites de message d'OS/2 --- }

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Var Own : LongInt;
Begin
 FlushScreen;
 PutZ(LongInt(@TxtBuf), Txt);
 If PmTopFr <> 0 Then Own := PmTopFr Else Own := OsFrame;
 PmBox := WinMessageBox(HWND_DESKTOP, Own, LongInt(@TxtBuf), OsZ(Title), 0, Fl Or MB_MOVEABLE);
End;

{ titre de la fenetre (change seulement s'il differe) }
Procedure SetTitle(S : String);
Begin
 If (S = OsTitle) Or (OsFrame = 0) Then Exit;
 OsTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ fenetre principale : zone client de 640 x (CanvasBot + 1 - CanvasTop) }
Procedure OpenWindow(Cls, Title : String);
Var Fl, W, H, X, Y, Sw, Sh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ(Cls), LongInt(@ClientProc), 0, 0);
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsClient := 0;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls),
   OsZ2(Title), 0, 0, 0, LongInt(@OsClient));
 OsTitle := Title;
 BuildMenuBar;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := FbW; Rc[3] := CanvasBot + 1 - CanvasTop;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
 W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
 If X < 0 Then X := 0;
 { ecran trop petit : barre de titre en haut de l'ecran }
 If Y < 0 Then Y := Sh - H;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, W, H,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
End;

{ --- elements d'interface dessines dans le style d'OS/2 --- }

{ relief : clair en haut a gauche, sombre en bas a droite (ou l'inverse) }
Procedure Bevel(X1, Y1, X2, Y2 : Integer; Sunken : Boolean);
Begin
 If Sunken Then SetColor(DarkGray) Else SetColor(White);
 Line(X1, Y1, X2, Y1);
 Line(X1, Y1, X1, Y2);
 If Sunken Then SetColor(White) Else SetColor(DarkGray);
 Line(X1, Y2, X2, Y2);
 Line(X2, Y1, X2, Y2);
End;

{ souris de PM (couche OS/2) ; le pointeur est celui du systeme }
Procedure InitMouseDriver;
Begin
 MouseAvailable := True;
End;

Procedure ShowMouseCursor;
Begin
End;

Procedure HideMouseCursor;
Begin
End;

Procedure GetMouseLocal(Var X, Y, Buttons: Integer);
Var LX, LY, LB: LongInt;
Begin
 GetMouseState(LX, LY, LB);
 X := LX; Y := LY; Buttons := LB;
End;

{ --------------------------------------------------------------------- }
{ Base de donnees thermodynamique                                       }
{ --------------------------------------------------------------------- }

Const
 NM      = 12;     { composants : H2O H+ Ca Si Al Fe S K Na Mg C Cl }
 MAXSP   = 36;     { especes aqueuses }
 MAXEM   = 28;     { pole de solides }
 MAXPH   = 24;     { phases solides }
 MAXUN   = 36;     { inconnues du polissage }
 NPHASES = 20;

 C_W = 0;  C_H = 1;  C_CA = 2;  C_SI = 3;  C_AL = 4;  C_FE = 5;
 C_S = 6;  C_K = 7;  C_NA = 8;  C_MG = 9;  C_C = 10;  C_CL = 11;

 PH_CSH = 0;  PH_CH  = 1;  PH_AFT = 2;  PH_FAFT = 3; PH_MS  = 4;
 PH_MC  = 5;  PH_HC  = 6;  PH_FR  = 7;  PH_STR  = 8; PH_HG  = 9;
 PH_FHG = 10; PH_HT  = 11; PH_BRU = 12; PH_GYP  = 13; PH_HEM = 14;
 PH_ANH = 15; PH_CAL = 16; PH_AH3 = 17; PH_SIO2 = 18; PH_FH  = 19;

 R_GAS   = 8.314;
 MW_WATER = 18.015;
 N_WATER  = 55.508;        { mol d'eau par kg }

Type
 TVec = Array[0..NM-1] Of Real;

Var
 MName   : Array[0..NM-1] Of String[8];
 MMass   : TVec;
 MChg    : Array[0..NM-1] Of Integer;

 NSp     : Integer;
 SpName  : Array[0..MAXSP-1] Of String[12];
 SpZ     : Array[0..MAXSP-1] Of Integer;
 SpN     : Array[0..MAXSP-1] Of Byte;
 SpIdx   : Array[0..MAXSP-1, 0..2] Of Byte;
 SpNu    : Array[0..MAXSP-1, 0..2] Of Real;
 SpLK25  : Array[0..MAXSP-1] Of Real;
 SpDH    : Array[0..MAXSP-1] Of Real;
 SpLK    : Array[0..MAXSP-1] Of Real;      { ln K a la temperature }

 NEm     : Integer;
 NPh     : Integer;
 EmName  : Array[0..MAXEM-1] Of String[16];
 EmPh    : Array[0..MAXEM-1] Of Integer;
 EmNu    : Array[0..MAXEM-1, 0..NM-1] Of Real;
 EmLK25  : Array[0..MAXEM-1] Of Real;
 EmDH    : Array[0..MAXEM-1] Of Real;
 EmLK    : Array[0..MAXEM-1] Of Real;
 EmV     : Array[0..MAXEM-1] Of Real;      { cm3/mol }
 EmMW    : Array[0..MAXEM-1] Of Real;      { g/mol }
 PhName  : Array[0..MAXPH-1] Of String[16];
 PhFirst : Array[0..MAXPH-1] Of Integer;
 PhCount : Array[0..MAXPH-1] Of Integer;
 PhCls   : Array[0..MAXPH-1] Of Integer;

 DbTemp  : Real;
 MuStart : Real;
 NSpReal : Integer;                 { especes reelles ; les suivantes sont des sites fixes }
 AdsK, AdsNa : Real;                { fixation des alcalis sur le C-S-H (L/kg) }
 MCsh    : Real;                    { masse de C-S-H (kg pour 100 g de liant) }
 CsCa    : Real;                    { Ca/Si du C-S-H }
 DHA, DHB : Real;

Procedure DefSp(Const Nme: String; Z: Integer; LK, DH: Real;
                C1: Integer; N1: Real; C2: Integer; N2: Real; C3: Integer; N3: Real);
Var K: Integer;
Begin
 SpName[NSp] := Nme; SpZ[NSp] := Z; SpLK25[NSp] := LK * LN10; SpDH[NSp] := DH;
 K := 0;
 If C1 >= 0 Then Begin SpIdx[NSp, K] := C1; SpNu[NSp, K] := N1; Inc(K); End;
 If C2 >= 0 Then Begin SpIdx[NSp, K] := C2; SpNu[NSp, K] := N2; Inc(K); End;
 If C3 >= 0 Then Begin SpIdx[NSp, K] := C3; SpNu[NSp, K] := N3; Inc(K); End;
 SpN[NSp] := K;
 Inc(NSp);
End;

Procedure DefPh(Const Nme: String; Cls: Integer);
Begin
 PhName[NPh] := Nme; PhFirst[NPh] := NEm; PhCount[NPh] := 0; PhCls[NPh] := Cls;
 Inc(NPh);
End;

{ pole de phase : formule de dissolution (OH = nombre de OH-, H2O libere),
  logKsp sous la forme Cemdata (avec OH-), DH en kJ/mol (forme OH-) }
Procedure DefEm(Const Nme: String; Ca, Si, Al, Fe, S, K, Na, Mg, C, Cl, OH, H2O,
                LK, DH, V: Real);
Var I: Integer;
Begin
 EmName[NEm] := Nme; EmPh[NEm] := NPh - 1;
 For I := 0 To NM - 1 Do EmNu[NEm, I] := 0;
 EmNu[NEm, C_CA] := Ca; EmNu[NEm, C_SI] := Si; EmNu[NEm, C_AL] := Al;
 EmNu[NEm, C_FE] := Fe; EmNu[NEm, C_S] := S; EmNu[NEm, C_K] := K;
 EmNu[NEm, C_NA] := Na; EmNu[NEm, C_MG] := Mg; EmNu[NEm, C_C] := C;
 EmNu[NEm, C_CL] := Cl;
 EmNu[NEm, C_H] := -OH;
 EmNu[NEm, C_W] := OH + H2O;
 EmLK25[NEm] := (LK + 14.0 * OH) * LN10;
 EmDH[NEm] := DH - 55.8 * OH;
 EmMW[NEm] := 0;
 For I := 0 To NM - 1 Do EmMW[NEm] := EmMW[NEm] + EmNu[NEm, I] * MMass[I];
 If V > 0 Then EmV[NEm] := V Else EmV[NEm] := EmMW[NEm] / 2.25;
 Inc(PhCount[NPh - 1]);
 Inc(NEm);
End;

Procedure InitDatabase;
Var I: Integer;

 Procedure M(Ix: Integer; Const Nme: String; Mass: Real; Z: Integer);
 Begin MName[Ix] := Nme; MMass[Ix] := Mass; MChg[Ix] := Z; End;

 Procedure Mst(Ix: Integer);
 Begin DefSp(MName[Ix], MChg[Ix], 0, 0, Ix, 1, -1, 0, -1, 0); End;

Begin
 M(0, 'H2O', 18.015, 0);   M(1, 'H+', 1.008, 1);     M(2, 'Ca+2', 40.078, 2);
 M(3, 'H4SiO4', 96.113, 0); M(4, 'AlOH4-', 95.012, -1); M(5, 'FeOH4-', 123.873, -1);
 M(6, 'SO4-2', 96.06, -2);  M(7, 'K+', 39.098, 1);   M(8, 'Na+', 22.99, 1);
 M(9, 'Mg+2', 24.305, 2);   M(10, 'CO3-2', 60.009, -2); M(11, 'Cl-', 35.453, -1);
 NSp := 0; NEm := 0; NPh := 0;
 { especes : composants puis complexes }
 For I := 1 To NM - 1 Do Mst(I);
 DefSp('OH-', -1, -14.0, 55.8, C_W, 1, C_H, -1, -1, 0);
 DefSp('H3SiO4-', -1, -9.84, 0, C_SI, 1, C_H, -1, -1, 0);
 DefSp('H2SiO4-2', -2, -23.14, 0, C_SI, 1, C_H, -2, -1, 0);
 DefSp('CaOH+', 1, -12.78, 0, C_CA, 1, C_W, 1, C_H, -1);
 DefSp('CaSO4', 0, 2.36, 0, C_CA, 1, C_S, 1, -1, 0);
 DefSp('HCO3-', -1, 10.33, -14.7, C_C, 1, C_H, 1, -1, 0);
 DefSp('H2CO3', 0, 16.68, 0, C_C, 1, C_H, 2, -1, 0);
 DefSp('CaCO3', 0, 3.22, 0, C_CA, 1, C_C, 1, -1, 0);
 DefSp('CaHCO3+', 1, 11.44, 0, C_CA, 1, C_C, 1, C_H, 1);
 DefSp('CaH3SiO4+', 1, -8.64, 0, C_CA, 1, C_SI, 1, C_H, -1);
 DefSp('CaH2SiO4', 0, -18.54, 0, C_CA, 1, C_SI, 1, C_H, -2);
 DefSp('KOH', 0, -14.46, 0, C_K, 1, C_W, 1, C_H, -1);
 DefSp('KSO4-', -1, 0.85, 0, C_K, 1, C_S, 1, -1, 0);
 DefSp('NaOH', 0, -14.18, 0, C_NA, 1, C_W, 1, C_H, -1);
 DefSp('NaSO4-', -1, 0.7, 0, C_NA, 1, C_S, 1, -1, 0);
 DefSp('NaCO3-', -1, 1.27, 0, C_NA, 1, C_C, 1, -1, 0);
 DefSp('NaHCO3', 0, 10.08, 0, C_NA, 1, C_C, 1, C_H, 1);
 DefSp('MgOH+', 1, -11.44, 0, C_MG, 1, C_W, 1, C_H, -1);
 DefSp('MgSO4', 0, 2.37, 0, C_MG, 1, C_S, 1, -1, 0);
 DefSp('MgCO3', 0, 2.98, 0, C_MG, 1, C_C, 1, -1, 0);
 DefSp('MgHCO3+', 1, 11.4, 0, C_MG, 1, C_C, 1, C_H, 1);
 DefSp('HSO4-', -1, 1.98, 0, C_S, 1, C_H, 1, -1, 0);
 NSpReal := NSp;
 { sites fixes : echange K+ / H+ ou Na+ / H+ sur le C-S-H (neutres), Rd a pH 13,5 }
 DefSp('K+(ads)', 0, -13.5, 0, C_K, 1, C_H, -1, -1, 0);
 DefSp('Na+(ads)', 0, -13.5, 0, C_NA, 1, C_H, -1, -1, 0);
 AdsK := 0.4; AdsNa := 0.4; MCsh := 0; CsCa := 1.6;
 { phases solides : Ca Si Al Fe S K Na Mg C Cl OH H2O logK dH V }
 DefPh('C-S-H', 0);
 DefEm('TobH',  0.6667, 1,      0, 0, 0, 0, 0, 0, 0, 0, 1.3333, -1.1667, -9.22, 0, 55.4);
 DefEm('TobD',  0.8333, 1,      0, 0, 0, 0, 0, 0, 0, 0, 1.6667, -1.0,    -11.81, 0, 62.2);
 DefEm('JenH',  1.3333, 1,      0, 0, 0, 0, 0, 0, 0, 0, 2.6667, -1.1667, -15.52, 0, 77.3);
 DefEm('JenD',  1.5,    0.6667, 0, 0, 0, 0, 0, 0, 0, 0, 3.0,    -0.3333, -13.32, 0, 75.2);
 DefPh('Portlandite', 1);
 DefEm('Portlandite', 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, -5.19, -16.7, 33.06);
 DefPh('Ettringite', 2);
 DefEm('Ettringite', 6, 0, 2, 0, 3, 0, 0, 0, 0, 0, 4, 26, -44.9, 0, 707.0);
 DefPh('Fe-ettringite', 2);
 DefEm('Fe-ettringite', 6, 0, 0, 2, 3, 0, 0, 0, 0, 0, 4, 26, -44.0, 0, 717.0);
 DefPh('Monosulfate', 3);
 DefEm('Monosulfate', 4, 0, 2, 0, 1, 0, 0, 0, 0, 0, 4, 6, -29.26, 0, 309.0);
 DefPh('Monocarbonate', 3);
 DefEm('Monocarbonate', 4, 0, 2, 0, 0, 0, 0, 0, 1, 0, 4, 5, -31.47, 0, 262.0);
 DefPh('Hemicarbonate', 3);
 DefEm('Hemicarbonate', 4, 0, 2, 0, 0, 0, 0, 0, 0.5, 0, 5, 5.5, -29.13, 0, 285.0);
 DefPh('Sel de Friedel', 3);
 DefEm('Sel de Friedel', 4, 0, 2, 0, 0, 0, 0, 0, 0, 2, 4, 4, -27.1, 0, 272.0);
 DefPh('Stratlingite', 4);
 DefEm('Stratlingite', 2, 1, 2, 0, 0, 0, 0, 0, 0, 0, 2, 1, -23.86, 0, 216.0);
 DefPh('Hydrogrenat', 4);
 DefEm('Hydrogrenat', 3, 0, 2, 0, 0, 0, 0, 0, 0, 0, 4, 0, -20.84, 0, 150.0);
 DefPh('Hydrogrenat-Fe', 4);
 DefEm('Hydrogrenat-Fe', 3, 0, 0, 2, 0, 0, 0, 0, 0, 0, 4, 0, -26.3, 0, 156.0);
 DefPh('Hydrotalcite', 5);
 DefEm('Hydrotalcite', 0, 0, 2, 0, 0, 0, 0, 4, 0, 0, 6, 3, -49.7, 0, 220.0);
 DefPh('Brucite', 5);
 DefEm('Brucite', 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 2, 0, -11.16, 0, 24.63);
 DefPh('Gypse', 7);
 DefEm('Gypse', 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, -4.58, 0, 74.3);
 DefPh('Hemihydrate', 7);
 DefEm('Hemihydrate', 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0.5, -3.59, 0, 52.9);
 DefPh('Anhydrite', 7);
 DefEm('Anhydrite', 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, -4.36, 0, 45.94);
 DefPh('Calcite', 6);
 DefEm('Calcite', 1, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, -8.48, -10.6, 36.93);
 DefPh('Gibbsite AH3', 8);
 DefEm('Gibbsite AH3', 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, -1, 0, 0.7, 0, 32.0);
 DefPh('Silice amorphe', 8);
 DefEm('Silice amorphe', 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, -2, -2.71, 0, 29.0);
 DefPh('Ferrihydrite', 8);
 DefEm('Ferrihydrite', 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, -1, 0, -7.5, 0, 34.3);
 DbTemp := -999;
 MuStart := 0.3;
End;

{ constantes a la temperature (C) : van't Hoff, Debye-Hueckel }
Procedure SetTemperature(TC: Real);
Var I: Integer; F: Real;
Begin
 If Abs(TC - DbTemp) < 1E-6 Then Exit;
 DbTemp := TC;
 F := 1000.0 / R_GAS * (1.0 / (TC + 273.15) - 1.0 / 298.15);
 For I := 0 To NSp - 1 Do SpLK[I] := SpLK25[I] - SpDH[I] * F;
 For I := 0 To NEm - 1 Do EmLK[I] := EmLK25[I] - EmDH[I] * F;
 DHA := 0.4918 + 6.6E-4 * TC + 3.4E-6 * TC * TC;
 DHB := 0.3248 + 1.4E-4 * TC;
End;

{ verification de la neutralite des formules (utile au test) }
Function CheckDatabase: String;
Var I, K, C: Integer; Q: Real; Msg: String;
Begin
 Msg := '';
 For I := 0 To NSp - 1 Do Begin
  Q := 0;
  For K := 0 To SpN[I] - 1 Do Q := Q + SpNu[I, K] * MChg[SpIdx[I, K]];
  If Abs(Q - SpZ[I]) > 1E-6 Then Msg := Msg + ' esp:' + SpName[I];
 End;
 For I := 0 To NEm - 1 Do Begin
  Q := 0;
  For C := 0 To NM - 1 Do Q := Q + EmNu[I, C] * MChg[C];
  If Abs(Q) > 1E-3 Then Msg := Msg + ' sol:' + EmName[I];
 End;
 CheckDatabase := Msg;
End;

{ --------------------------------------------------------------------- }
{ Solveur d'equilibre (minimisation de Gibbs)                            }
{ --------------------------------------------------------------------- }

Var
 Tt      : TVec;                       { totaux de composants (mol) }
 Xs      : TVec;                       { ln a ; Xs[0] = ln a(H2O) }
 XsCold  : TVec;
 WKg     : Real;                       { eau libre (kg) }
 IonS    : Real;                       { force ionique }
 GamL    : Array[0..MAXSP-1] Of Real;  { ln gamma }
 Mol     : Array[0..MAXSP-1] Of Real;  { molalites }
 SIe     : Array[0..MAXEM-1] Of Real;
 PhS     : Array[0..MAXPH-1] Of Real;
 NEmol   : Array[0..MAXEM-1] Of Real;
 EmW     : Array[0..MAXEM-1] Of Real;
 PhU     : Array[0..MAXPH-1] Of Real;
 PhOm    : Array[0..MAXPH-1] Of Real;   { poids de la barriere par phase }
 NpP     : Array[0..MAXPH-1] Of Real;
 ActP    : Array[0..MAXPH-1] Of Boolean;
 DropCnt : Array[0..MAXPH-1] Of Integer;
 AqT     : TVec;                       { composants dissous (mol/kg d'eau) }
 AqW     : TVec;                       { composants en solution + fixes (mol) }
 SpWt    : Array[0..MAXSP-1] Of Real;  { poids des especes (kg d'eau ou de C-S-H) }
 ScC     : TVec;
 JM      : Array[0..MAXUN-1, 0..MAXUN] Of Real;
 ActE    : Array[0..MAXUN-1] Of Integer;
 NAct    : Integer;
 Vv      : Array[0..MAXEM-1] Of Real;
 Rv, Dv  : Array[0..MAXUN-1] Of Real;
 XsSv    : TVec;
 VvSv    : Array[0..MAXEM-1] Of Real;
 HaveWarm: Boolean;
 EqStatus: String[40];
 EqIter  : Integer;
 EqDry   : Boolean;

{ ln gamma des especes (Truesdell-Jones, b = 0.123, a = 3.31 A) }
Procedure UpdateGamma;
Var I: Integer; Sq, G: Real;
Begin
 Sq := Sqrt(IonS);
 For I := 0 To NSp - 1 Do Begin
  If SpZ[I] = 0 Then G := 0.1 * IonS
  Else G := -DHA * Sqr(SpZ[I]) * Sq / (1 + DHB * 3.31 * Sq) + 0.123 * IonS;
  GamL[I] := G * LN10;
 End;
End;

{ molalites des especes pour les ln a courants X ; faux si depassement }
Function EvalSpec(Const X: TVec): Boolean;
Var I, K: Integer; L: Real;
Begin
 EvalSpec := True;
 For I := 0 To NSp - 1 Do Begin
  L := SpLK[I] - GamL[I];
  For K := 0 To SpN[I] - 1 Do L := L + SpNu[I, K] * X[SpIdx[I, K]];
  If L > 40 Then Begin EvalSpec := False; L := 40; End;
  Mol[I] := SExp(L);
 End;
End;

{ indices de saturation des poles et des phases (log-somme-exp) }
Procedure EvalSI(Const X: TVec);
Var E, C: Integer; L: Real;
Begin
 For E := 0 To NEm - 1 Do Begin
  L := -EmLK[E];
  For C := 0 To NM - 1 Do
   If EmNu[E, C] <> 0 Then L := L + EmNu[E, C] * X[C];
  SIe[E] := L;
 End;
End;

Procedure EvalPhases;
Var P, E: Integer; Mx, S: Real;
Begin
 For P := 0 To NPh - 1 Do Begin
  If PhCount[P] = 1 Then PhS[P] := SIe[PhFirst[P]]
  Else Begin
   Mx := SIe[PhFirst[P]];
   For E := PhFirst[P] + 1 To PhFirst[P] + PhCount[P] - 1 Do
    If SIe[E] > Mx Then Mx := SIe[E];
   S := 0;
   For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do S := S + SExp(SIe[E] - Mx);
   PhS[P] := Mx + Ln(S);
  End;
 End;
End;

Function SolveN(N: Integer): Boolean;
Var I, J, K, P: Integer; Mx, F, Tmp: Real;
Begin
 SolveN := False;
 For K := 0 To N - 1 Do Begin
  P := K; Mx := Abs(JM[K, K]);
  For I := K + 1 To N - 1 Do
   If Abs(JM[I, K]) > Mx Then Begin Mx := Abs(JM[I, K]); P := I; End;
  If Mx < 1E-30 Then Exit;
  If P <> K Then
   For J := K To N Do Begin Tmp := JM[K, J]; JM[K, J] := JM[P, J]; JM[P, J] := Tmp; End;
  For I := K + 1 To N - 1 Do Begin
   F := JM[I, K] / JM[K, K];
   If F <> 0 Then
    For J := K To N Do JM[I, J] := JM[I, J] - F * JM[K, J];
  End;
 End;
 For I := N - 1 Downto 0 Do Begin
  Tmp := JM[I, N];
  For J := I + 1 To N - 1 Do Tmp := Tmp - JM[I, J] * JM[J, N];
  JM[I, N] := Tmp / JM[I, I];
 End;
 SolveN := True;
End;

{ fonction barriere (a maximiser) ; -1E30 si hors du domaine }
Function Psi(Const X: TVec; Mu: Real): Real;
Var C, I, P: Integer; S, Sm: Real;
Begin
 Psi := -1E30;
 If Not EvalSpec(X) Then Exit;
 EvalSI(X);
 EvalPhases;
 S := 0;
 For P := 0 To NPh - 1 Do Begin
  If PhS[P] >= -1E-13 Then Exit;
  S := S + Mu * PhOm[P] * Ln(-PhS[P]);
 End;
 Sm := 0;
 For I := 0 To NSp - 1 Do Sm := Sm + SpWt[I] * Mol[I];
 S := S - Sm;
 For C := 1 To NM - 1 Do S := S + Tt[C] * X[C];
 Psi := S;
End;

{ composants dans la phase aqueuse }
Procedure AqueousTotals;
Var I, K, C: Integer;
Begin
 For C := 0 To NM - 1 Do Begin AqT[C] := 0; AqW[C] := 0; End;
 For I := 0 To NSp - 1 Do
  For K := 0 To SpN[I] - 1 Do Begin
   AqW[SpIdx[I, K]] := AqW[SpIdx[I, K]] + SpWt[I] * SpNu[I, K] * Mol[I];
   If I < NSpReal Then AqT[SpIdx[I, K]] := AqT[SpIdx[I, K]] + SpNu[I, K] * Mol[I];
  End;
End;

{ echelles des residus }
Procedure ComputeScales;
Var I, K, C, E: Integer;
Begin
 For C := 1 To NM - 1 Do ScC[C] := Abs(Tt[C]) + 1E-9;
 For I := 0 To NSp - 1 Do
  For K := 0 To SpN[I] - 1 Do
   ScC[SpIdx[I, K]] := ScC[SpIdx[I, K]] + SpWt[I] * Abs(SpNu[I, K]) * Mol[I];
 For E := 0 To NEm - 1 Do
  For C := 1 To NM - 1 Do
   If EmNu[E, C] <> 0 Then ScC[C] := ScC[C] + Abs(EmNu[E, C]) * NEmol[E];
End;

{ une etape de Newton sur le probleme barriere ; renvoie le residu relatif max }
Function BarrierNewton(Mu: Real; Var Stalled: Boolean): Real;
Var
 C, K, I, E, P, A, B, N, Cnt: Integer;
 Np, U, Mx, Cv, G0, Alpha, P0, P1, DS, AMax, Conv, Dg: Real;
 Nb, F: TVec;
 X0: TVec;
 Sc: TVec;
Begin
 Stalled := False;
 If Not EvalSpec(Xs) Then Begin BarrierNewton := 1E30; Stalled := True; Exit; End;
 EvalSI(Xs); EvalPhases;
 For P := 0 To NPh - 1 Do Begin
  U := -PhS[P];
  { OS2-ZERO : division par zero non masquee (cas limite seulement) }
  If (U < 1E-300) And (U > -1E-300) Then U := 1E-300;
  PhU[P] := U; Np := Mu * PhOm[P] / U; NpP[P] := Np;
  For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do Begin
   EmW[E] := SExp(SIe[E] - PhS[P]);
   NEmol[E] := Np * EmW[E];
  End;
 End;
 AqueousTotals;
 ComputeScales;
 Conv := 0;
 For C := 1 To NM - 1 Do Begin
  Cv := Tt[C] - AqW[C];
  For E := 0 To NEm - 1 Do Cv := Cv - EmNu[E, C] * NEmol[E];
  F[C] := Cv;
  If Abs(Cv) / ScC[C] > Conv Then Conv := Abs(Cv) / ScC[C];
 End;
 BarrierNewton := Conv;
 { matrice -Hessien }
 N := NM - 1;
 For A := 0 To N - 1 Do For B := 0 To N Do JM[A, B] := 0;
 For I := 0 To NSp - 1 Do
  For A := 0 To SpN[I] - 1 Do
   For B := 0 To SpN[I] - 1 Do
    If (SpIdx[I, A] > 0) And (SpIdx[I, B] > 0) Then
     JM[SpIdx[I, A] - 1, SpIdx[I, B] - 1] := JM[SpIdx[I, A] - 1, SpIdx[I, B] - 1] +
       SpWt[I] * SpNu[I, A] * SpNu[I, B] * Mol[I];
 For P := 0 To NPh - 1 Do Begin
  For C := 1 To NM - 1 Do Nb[C] := 0;
  For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do Begin
   For C := 1 To NM - 1 Do Begin
    If EmNu[E, C] <> 0 Then Begin
     Nb[C] := Nb[C] + EmW[E] * EmNu[E, C];
     If PhCount[P] > 1 Then
      For K := 1 To NM - 1 Do
       If EmNu[E, K] <> 0 Then
        JM[C - 1, K - 1] := JM[C - 1, K - 1] + NpP[P] * EmW[E] * EmNu[E, C] * EmNu[E, K];
    End;
   End;
  End;
  If PhCount[P] = 1 Then Begin
   E := PhFirst[P];
   For C := 1 To NM - 1 Do Nb[C] := EmNu[E, C];
   Dg := NpP[P] / PhU[P];
  End
  Else Dg := NpP[P] * (1.0 / PhU[P] - 1.0);
  For C := 1 To NM - 1 Do
   If Nb[C] <> 0 Then
    For K := 1 To NM - 1 Do
     If Nb[K] <> 0 Then
      JM[C - 1, K - 1] := JM[C - 1, K - 1] + Dg * Nb[C] * Nb[K];
 End;
 { mise a l'echelle diagonale }
 For C := 1 To NM - 1 Do Begin
  Sc[C] := JM[C - 1, C - 1];
  If Sc[C] < 1E-30 Then Sc[C] := 1;
  Sc[C] := 1.0 / Sqrt(Sc[C]);
 End;
 For A := 0 To N - 1 Do Begin
  For B := 0 To N - 1 Do JM[A, B] := JM[A, B] * Sc[A + 1] * Sc[B + 1];
  JM[A, N] := F[A + 1] * Sc[A + 1];
 End;
 If Not SolveN(N) Then Begin Stalled := True; Exit; End;
 Mx := 0;
 For A := 0 To N - 1 Do Begin
  Dv[A] := JM[A, N] * Sc[A + 1];
  If Abs(Dv[A]) > Mx Then Mx := Abs(Dv[A]);
 End;
 If Mx > 12 Then For A := 0 To N - 1 Do Dv[A] := Dv[A] * 12 / Mx;
 { limite lineaire de faisabilite }
 AMax := 1;
 For P := 0 To NPh - 1 Do Begin
  DS := 0;
  For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do
   For C := 1 To NM - 1 Do DS := DS + EmW[E] * EmNu[E, C] * Dv[C - 1];
  If DS > 1E-30 Then If 0.95 * PhU[P] / DS < AMax Then AMax := 0.95 * PhU[P] / DS;
 End;
 G0 := 0;
 For A := 0 To N - 1 Do G0 := G0 + F[A + 1] * Dv[A];
 X0 := Xs;
 P0 := Psi(X0, Mu);
 Alpha := AMax;
 Cnt := 0;
 While Cnt < 40 Do Begin
  For A := 0 To N - 1 Do Xs[A + 1] := X0[A + 1] + Alpha * Dv[A];
  P1 := Psi(Xs, Mu);
  If (P1 > -1E29) And (P1 >= P0 + 1E-4 * Alpha * G0 - 1E-12 * Abs(P0)) Then Break;
  Alpha := Alpha * 0.5;
  Inc(Cnt);
 End;
 If Cnt >= 40 Then Begin Xs := X0; Stalled := True; End;
End;

{ faisabilite stricte : tous les PhS < 0 ; sinon rapproche du point froid }
Procedure MakeFeasible;
Var Lam: Real; I, K: Integer; X: TVec; Ok: Boolean; Lams: Array[0..5] Of Real;
Begin
 Lams[0] := 0; Lams[1] := 0.02; Lams[2] := 0.06; Lams[3] := 0.2; Lams[4] := 0.5; Lams[5] := 1;
 X := Xs;
 For K := 0 To 5 Do Begin
  Lam := Lams[K];
  For I := 1 To NM - 1 Do Xs[I] := (1 - Lam) * X[I] + Lam * XsCold[I];
  EvalSI(Xs); EvalPhases;
  Ok := EvalSpec(Xs);
  For I := 0 To NPh - 1 Do If PhS[I] >= -1E-6 Then Ok := False;
  If Ok Then Exit;
 End;
End;

Procedure ColdStart;
Var I: Integer;
Begin
 XsCold[1] := Ln(1E-7);
 For I := 2 To NM - 1 Do XsCold[I] := Ln(1E-12);
 XsCold[C_AL] := Ln(1E-16);
 XsCold[C_FE] := Ln(1E-30);
 For I := 1 To NM - 1 Do Xs[I] := XsCold[I];
End;

{ ---- polissage : Newton sur l'ensemble actif ---- }

Procedure BuildAct;
Var P, E: Integer;
Begin
 NAct := 0;
 For P := 0 To NPh - 1 Do
  If ActP[P] Then
   For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do Begin
    ActE[NAct] := E; Inc(NAct);
   End;
End;

{ residu du systeme actif ; renvoie la somme des carres, remplit Rv }
Function PolRes: Real;
Var C, K, E, P: Integer; S, Cv: Real;
Begin
 PolRes := 1E30;
 If Not EvalSpec(Xs) Then Exit;
 EvalSI(Xs);
 For P := 0 To NPh - 1 Do NpP[P] := 0;
 For E := 0 To NEm - 1 Do NEmol[E] := 0;
 For K := 0 To NAct - 1 Do Begin
  E := ActE[K];
  NEmol[E] := SExp(Vv[E]);
  NpP[EmPh[E]] := NpP[EmPh[E]] + NEmol[E];
 End;
 AqueousTotals;
 S := 0;
 For C := 1 To NM - 1 Do Begin
  Cv := Tt[C] - AqW[C];
  For K := 0 To NAct - 1 Do Cv := Cv - EmNu[ActE[K], C] * NEmol[ActE[K]];
  Rv[C - 1] := Cv / ScC[C];
  S := S + Sqr(Rv[C - 1]);
 End;
 For K := 0 To NAct - 1 Do Begin
  E := ActE[K];
  { OS2-ZERO : Ln(0) leve une exception (x87 non masque) ; le cas ne se
    presente que si l'amplitude de la phase est nulle }
  If NpP[EmPh[E]] > 0 Then
   Rv[NM - 1 + K] := Vv[E] - Ln(NpP[EmPh[E]]) - SIe[E]
  Else Rv[NM - 1 + K] := Vv[E] + 690.8 - SIe[E];
  S := S + Sqr(Rv[NM - 1 + K]);
 End;
 PolRes := S;
End;

{ 0 = converge, 1 = singulier, 2 = pas de convergence }
Function PolishNewton: Integer;
Var It, N, C, K, I, A, B, R, E, F, Cnt: Integer;
    M0, M1, Alpha, Mx: Real;
Begin
 N := NM - 1 + NAct;
 PolishNewton := 2;
 M0 := PolRes;
 For It := 1 To 40 Do Begin
  If M0 < 1E-20 Then Begin PolishNewton := 0; Exit; End;
  For A := 0 To N - 1 Do For B := 0 To N Do JM[A, B] := 0;
  For I := 0 To NSp - 1 Do
   For A := 0 To SpN[I] - 1 Do
    For B := 0 To SpN[I] - 1 Do
     If (SpIdx[I, A] > 0) And (SpIdx[I, B] > 0) Then
      JM[SpIdx[I, A] - 1, SpIdx[I, B] - 1] := JM[SpIdx[I, A] - 1, SpIdx[I, B] - 1] -
        SpWt[I] * SpNu[I, A] * SpNu[I, B] * Mol[I] / ScC[SpIdx[I, A]];
  For K := 0 To NAct - 1 Do Begin
   E := ActE[K];
   For C := 1 To NM - 1 Do Begin
    JM[C - 1, NM - 1 + K] := -EmNu[E, C] * NEmol[E] / ScC[C];
    JM[NM - 1 + K, C - 1] := -EmNu[E, C];
   End;
   For R := 0 To NAct - 1 Do Begin
    F := ActE[R];
    If R = K Then JM[NM - 1 + K, NM - 1 + R] := 1;
    If EmPh[F] = EmPh[E] Then
     JM[NM - 1 + K, NM - 1 + R] := JM[NM - 1 + K, NM - 1 + R] - NEmol[F] / NpP[EmPh[E]];
   End;
  End;
  For A := 0 To N - 1 Do JM[A, N] := -Rv[A];
  If Not SolveN(N) Then Begin PolishNewton := 1; Exit; End;
  Mx := 0;
  For A := 0 To N - 1 Do Begin
   Dv[A] := JM[A, N];
   If Abs(Dv[A]) > Mx Then Mx := Abs(Dv[A]);
  End;
  If Mx > 6 Then For A := 0 To N - 1 Do Dv[A] := Dv[A] * 6 / Mx;
  XsSv := Xs;
  For K := 0 To NAct - 1 Do VvSv[ActE[K]] := Vv[ActE[K]];
  Alpha := 1; Cnt := 0;
  While Cnt < 30 Do Begin
   For A := 1 To NM - 1 Do Xs[A] := XsSv[A] + Alpha * Dv[A - 1];
   For K := 0 To NAct - 1 Do Vv[ActE[K]] := VvSv[ActE[K]] + Alpha * Dv[NM - 1 + K];
   M1 := PolRes;
   If M1 < M0 Then Break;
   Alpha := Alpha * 0.5;
   Inc(Cnt);
  End;
  If Cnt >= 30 Then Begin
   Xs := XsSv;
   For K := 0 To NAct - 1 Do Vv[ActE[K]] := VvSv[ActE[K]];
   M0 := PolRes;
   Exit;
  End;
  M0 := M1;
 End;
 If M0 < 1E-14 Then PolishNewton := 0;
End;

{ ligne nu-barre (composants 1..NM-1) d'une phase avec les poids courants }
Procedure PhaseRow(P: Integer; Var Rw: TVec);
Var E, C: Integer; W, N: Real;
Begin
 For C := 0 To NM - 1 Do Rw[C] := 0;
 N := 0;
 For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do N := N + NEmol[E];
 If N <= 0 Then N := 1;
 For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do Begin
  If PhCount[P] = 1 Then W := 1 Else W := NEmol[E] / N;
  For C := 1 To NM - 1 Do Rw[C] := Rw[C] + W * EmNu[E, C];
 End;
End;

{ test du ratio : phase a retirer quand P entre dans l'ensemble actif ;
  -1 si aucune, -2 si P n'est pas lineairement dependante des phases actives }
Function RatioLeave(P: Integer): Integer;
Var Q, R, C, NA, Who: Integer; Rows: Array[0..MAXPH-1] Of TVec; Idx: Array[0..MAXPH-1] Of Integer;
    Rp: TVec; Lam: Array[0..MAXPH-1] Of Real; S, Mx, Best, Rt: Real;
Begin
 RatioLeave := -2;
 NA := 0;
 For Q := 0 To NPh - 1 Do
  If ActP[Q] And (Q <> P) Then Begin Idx[NA] := Q; PhaseRow(Q, Rows[NA]); Inc(NA); End;
 If NA = 0 Then Exit;
 PhaseRow(P, Rp);
 For Q := 0 To NA - 1 Do Begin
  For R := 0 To NA - 1 Do Begin
   S := 0;
   For C := 1 To NM - 1 Do S := S + Rows[Q][C] * Rows[R][C];
   JM[Q, R] := S;
  End;
  JM[Q, Q] := JM[Q, Q] * (1 + 1E-12) + 1E-14;
  S := 0;
  For C := 1 To NM - 1 Do S := S + Rows[Q][C] * Rp[C];
  JM[Q, NA] := S;
 End;
 If Not SolveN(NA) Then Exit;
 For Q := 0 To NA - 1 Do Lam[Q] := JM[Q, NA];
 Mx := 0;
 For C := 1 To NM - 1 Do Begin
  S := Rp[C];
  For Q := 0 To NA - 1 Do S := S - Lam[Q] * Rows[Q][C];
  If Abs(S) > Mx Then Mx := Abs(S);
 End;
 If Mx > 1E-6 Then Exit;
 Who := -1; Best := 1E30;
 For Q := 0 To NA - 1 Do
  If Lam[Q] > 1E-9 Then Begin
   Rt := NpP[Idx[Q]] / Lam[Q];
   If Rt < Best Then Begin Best := Rt; Who := Idx[Q]; End;
  End;
 RatioLeave := Who;
End;

Function PolishAll(Mu: Real): Boolean;
Var Loop, P, E, Who, Lk, Swaps: Integer; Changed, Viol: Boolean; Mn, Mx: Real; R: Integer;
    XOk: TVec; VOk: Array[0..MAXEM-1] Of Real; AOk: Array[0..MAXPH-1] Of Boolean; NOk: Array[0..MAXPH-1] Of Real;
    LastAdd: Integer; HaveOk: Boolean;

 Procedure SaveOk;
 Var I: Integer;
 Begin
  XOk := Xs;
  For I := 0 To NEm - 1 Do VOk[I] := Vv[I];
  For I := 0 To NPh - 1 Do Begin AOk[I] := ActP[I]; NOk[I] := NpP[I]; End;
  HaveOk := True;
 End;

 Procedure RestoreOk;
 Var I: Integer;
 Begin
  Xs := XOk;
  For I := 0 To NEm - 1 Do Vv[I] := VOk[I];
  For I := 0 To NPh - 1 Do Begin ActP[I] := AOk[I]; NpP[I] := NOk[I]; End;
 End;

 Procedure InitPhase(Pp: Integer);
 Var Ee: Integer;
 Begin
  EvalSI(Xs); EvalPhases;
  ActP[Pp] := True;
  For Ee := PhFirst[Pp] To PhFirst[Pp] + PhCount[Pp] - 1 Do
   Vv[Ee] := Ln(1E-7) + SIe[Ee] - PhS[Pp];
 End;

Begin
 PolishAll := False;
 ComputeScales;
 For P := 0 To NPh - 1 Do Begin
  ActP[P] := NpP[P] > 5 * Mu * PhOm[P];
  DropCnt[P] := 0;
 End;
 For E := 0 To NEm - 1 Do Vv[E] := Ln(RMax(NEmol[E], 1E-30));
 LastAdd := -1; HaveOk := False; Swaps := 0;
 For Loop := 1 To 60 Do Begin
  Yield;
  BuildAct;
  If NM - 1 + NAct > MAXUN Then Exit;
  R := PolishNewton;
  If R <> 0 Then Begin
   If (LastAdd >= 0) And HaveOk Then Begin
    RestoreOk;
    Who := RatioLeave(LastAdd);
    If (Who >= 0) And (Swaps < 30) Then Begin
     Inc(Swaps);
     ActP[Who] := False;
     InitPhase(LastAdd);
     LastAdd := -1;
     Continue;
    End;
    ActP[LastAdd] := False; Inc(DropCnt[LastAdd]);
    LastAdd := -1;
    Continue;
   End;
   Who := -1; Mn := 1E30;
   For P := 0 To NPh - 1 Do
    If ActP[P] Then Begin
     If NpP[P] < Mn Then Begin Mn := NpP[P]; Who := P; End;
    End;
   If Who < 0 Then Exit;
   ActP[Who] := False; Inc(DropCnt[Who]);
   Continue;
  End;
  SaveOk;
  LastAdd := -1;
  Changed := False;
  Who := -1; Mn := 1E30;
  For P := 0 To NPh - 1 Do
   If ActP[P] And (NpP[P] < 1E-8) Then
    If NpP[P] < Mn Then Begin Mn := NpP[P]; Who := P; End;
  If Who >= 0 Then Begin
   ActP[Who] := False; DropCnt[Who] := 99; Changed := True;
  End;
  If Not Changed Then Begin
   EvalSI(Xs); EvalPhases;
   Who := -1; Mx := 1E-9;
   Viol := False;
   For P := 0 To NPh - 1 Do
    If Not ActP[P] And (PhS[P] > 1E-9) And (DropCnt[P] < 99) Then Begin
     Viol := True;
     Lk := DropCnt[P];
     If PhS[P] > Mx * Pw(1000, Lk) Then Begin Mx := PhS[P] / Pw(1000, Lk); Who := P; End;
    End;
   If Who >= 0 Then Begin
    InitPhase(Who);
    LastAdd := Who; Changed := True;
   End
   Else If Viol Then Begin PolishAll := False; Exit; End;
  End;
  If Not Changed Then Begin PolishAll := True; Exit; End;
 End;
End;

{ poids de barriere : quantite disponible du composant le plus rare de la phase }
Procedure SetBarrierWeights;
Var P, E, C: Integer; Om, V: Real;
Begin
 For P := 0 To NPh - 1 Do Begin
  Om := 1;
  For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do
   For C := 2 To NM - 1 Do
    If EmNu[E, C] > 0 Then Begin
     V := Tt[C] / EmNu[E, C];
     If V < Om Then Om := V;
    End;
  If Om < 1E-9 Then Om := 1E-9;
  PhOm[P] := Om;
 End;
End;

{ equilibre a W, gamma et a(H2O) fixes ; Cold = True : point de depart froid }
Function InnerSolve(Cold: Boolean): Boolean;
Var K, It, MaxIt: Integer; Mu, Conv, Tol: Real; Stalled, Last: Boolean;
Begin
 If Cold Then ColdStart Else MakeFeasible;
 EvalSI(Xs); EvalPhases;
 For K := 0 To NPh - 1 Do If PhS[K] >= 0 Then Begin ColdStart; Break; End;
 Mu := MuStart;
 Repeat
  Last := Mu < 4E-6;
  If Last Then Tol := 1E-6 Else Tol := 1E-3;
  If Last Then MaxIt := 100 Else MaxIt := 150;
  For It := 1 To MaxIt Do Begin
   Conv := BarrierNewton(Mu, Stalled);
   Yield;
   Inc(EqIter);
   If Conv < Tol Then Break;
   If Stalled Then Break;
  End;
  If Not Last Then Mu := Mu / 10;
 Until Last;
 { amplitudes finales de la barriere }
 Conv := BarrierNewton(Mu, Stalled);
 InnerSolve := True;
 If PolishAll(Mu) Then Begin
  EvalSpec(Xs); AqueousTotals;
 End
 Else Begin
  { repli : resultat de la barriere }
  EqStatus := 'approche';
  EvalSpec(Xs);
  EvalSI(Xs); EvalPhases;
  For K := 0 To NPh - 1 Do Begin
   NpP[K] := Mu * PhOm[K] / RMax(-PhS[K], 1E-30);
  End;
  AqueousTotals;
 End;
End;

{ poids des especes : eau libre pour les especes dissoutes, C-S-H pour les sites fixes }
Procedure UpdateWeights;
Var I: Integer; F: Real;
Begin
 For I := 0 To NSpReal - 1 Do SpWt[I] := WKg;
 F := SExp(-3.0 * (CsCa - 1.0));
 SpWt[NSpReal] := AdsK * MCsh * F;
 SpWt[NSpReal + 1] := AdsNa * MCsh * F;
End;

{ masse de C-S-H (kg pour 100 g de liant) a partir des amplitudes courantes }
Function CshKg: Real;
Var E: Integer; M: Real;
Begin
 M := 0;
 For E := PhFirst[PH_CSH] To PhFirst[PH_CSH] + PhCount[PH_CSH] - 1 Do M := M + NEmol[E] * EmMW[E];
 CshKg := M / 1000.0;
End;

{ rapport Ca/Si du C-S-H a partir des amplitudes courantes }
Function CshCaSi: Real;
Var E: Integer; Ca, Si: Real;
Begin
 Ca := 0; Si := 0;
 For E := PhFirst[PH_CSH] To PhFirst[PH_CSH] + PhCount[PH_CSH] - 1 Do Begin
  Ca := Ca + NEmol[E] * EmNu[E, C_CA];
  Si := Si + NEmol[E] * EmNu[E, C_SI];
 End;
 If Si > 1E-9 Then CshCaSi := Ca / Si Else CshCaSi := CsCa;
End;

{ equilibre complet (iteration externe : gamma, a(H2O), masse d'eau libre) }
Function Equilibrate(Const T: TVec; TC: Real; Warm: Boolean): Boolean;
Var Out, E, I, C: Integer; WNew, SmM, SumNuW, Cur, ISave, Dw, Di, Lnaw, Rl: Real; Cold, Conv: Boolean;
    Tol: Real;
Begin
 SetTemperature(TC);
 Tt := T;
 { traces pour les composants absents (oxydes neutres) }
 If Tt[C_CA] < 1E-8 Then Begin Tt[C_CA] := Tt[C_CA] + 1E-8; Tt[C_W] := Tt[C_W] + 1E-8; Tt[C_H] := Tt[C_H] - 2E-8; End;
 If Tt[C_SI] < 1E-8 Then Begin Tt[C_SI] := Tt[C_SI] + 1E-8; Tt[C_W] := Tt[C_W] - 2E-8; End;
 If Tt[C_AL] < 1E-8 Then Begin Tt[C_AL] := Tt[C_AL] + 1E-8; Tt[C_W] := Tt[C_W] - 2.5E-8; Tt[C_H] := Tt[C_H] + 1E-8; End;
 If Tt[C_FE] < 1E-8 Then Begin Tt[C_FE] := Tt[C_FE] + 1E-8; Tt[C_W] := Tt[C_W] - 2.5E-8; Tt[C_H] := Tt[C_H] + 1E-8; End;
 If Tt[C_S] < 1E-8 Then Begin Tt[C_S] := Tt[C_S] + 1E-8; Tt[C_W] := Tt[C_W] - 1E-8; Tt[C_H] := Tt[C_H] + 2E-8; End;
 If Tt[C_K] < 1E-8 Then Begin Tt[C_K] := Tt[C_K] + 1E-8; Tt[C_W] := Tt[C_W] + 0.5E-8; Tt[C_H] := Tt[C_H] - 1E-8; End;
 If Tt[C_NA] < 1E-8 Then Begin Tt[C_NA] := Tt[C_NA] + 1E-8; Tt[C_W] := Tt[C_W] + 0.5E-8; Tt[C_H] := Tt[C_H] - 1E-8; End;
 If Tt[C_MG] < 1E-8 Then Begin Tt[C_MG] := Tt[C_MG] + 1E-8; Tt[C_W] := Tt[C_W] + 1E-8; Tt[C_H] := Tt[C_H] - 2E-8; End;
 If Tt[C_C] < 1E-8 Then Begin Tt[C_C] := Tt[C_C] + 1E-8; Tt[C_W] := Tt[C_W] - 1E-8; Tt[C_H] := Tt[C_H] + 2E-8; End;
 If Tt[C_CL] < 1E-8 Then Begin Tt[C_CL] := Tt[C_CL] + 1E-8; Tt[C_H] := Tt[C_H] + 1E-8; End;
 SetBarrierWeights;
 EqStatus := 'ok'; EqIter := 0; EqDry := False;
 Cold := Not (Warm And HaveWarm);
 WKg := Tt[C_W] / N_WATER;
 If WKg < 1E-5 Then WKg := 1E-5;
 If Cold Then Begin IonS := 0.3; MCsh := 0; CsCa := 1.6; End;
 Lnaw := 0;
 Tol := 1E-7;
 Conv := False;
 For Out := 1 To 30 Do Begin
  Yield;     { OS2-ZERO : PM et le bureau restent servis }
  UpdateGamma;
  UpdateWeights;
  Xs[C_W] := Lnaw;
  XsCold[C_W] := Lnaw;
  InnerSolve(Cold And (Out = 1));
  { nouvelle force ionique, a(H2O), eau libre }
  ISave := IonS;
  IonS := 0; SmM := 0;
  For I := 0 To NSpReal - 1 Do Begin
   IonS := IonS + 0.5 * Sqr(SpZ[I]) * Mol[I];
   SmM := SmM + Mol[I];
  End;
  SumNuW := 0;
  For I := 0 To NSpReal - 1 Do
   For C := 0 To SpN[I] - 1 Do
    If SpIdx[I, C] = C_W Then SumNuW := SumNuW + SpNu[I, C] * Mol[I];
  Cur := Tt[C_W];
  For E := 0 To NEm - 1 Do Cur := Cur - EmNu[E, C_W] * NEmol[E];
  WNew := Cur / (N_WATER + SumNuW);
  If WNew < 1E-6 Then Begin WNew := 1E-6; EqDry := True; End
  Else EqDry := False;
  Dw := Abs(WNew - WKg) / WKg;
  Di := Abs(IonS - ISave) + Abs(CshKg - MCsh) / (CshKg + 1E-4) + Abs(CshCaSi - CsCa) * 1E-2;
  Lnaw := -MW_WATER / 1000.0 * SmM;
  If (Dw < Tol) And (Di < 1E-6 + 1E-6 * IonS) And (Out > 1) Then Begin
   Conv := True;
   Break;
  End;
  Rl := 1.0;
  If Out > 5 Then Rl := 0.7;
  If Out > 12 Then Rl := 0.4;
  WKg := WKg + Rl * (WNew - WKg);
  MCsh := MCsh + Rl * (CshKg - MCsh);
  CsCa := CsCa + Rl * (CshCaSi - CsCa);
  IonS := ISave + Rl * (IonS - ISave);
 End;
 If Not Conv Then Begin
  { dernier equilibre avec les parametres retenus }
  UpdateGamma;
  UpdateWeights;
  Xs[C_W] := Lnaw;
  XsCold[C_W] := Lnaw;
  InnerSolve(False);
  If EqStatus = 'ok' Then EqStatus := 'approche';
 End;
 UpdateGamma;
 Xs[C_W] := Lnaw;
 HaveWarm := True;
 Equilibrate := True;
End;

{ --------------------------------------------------------------------- }
{ Recette : ciment, ajouts cimentaires, eau                             }
{ --------------------------------------------------------------------- }

Procedure ShowProgress(Const Msg: String; Pct: Integer); Forward;

Const
 NCP    = 14;           { phases du ciment }
 NSC    = 5;            { ajouts cimentaires }
 NOX    = 9;            { oxydes : CaO SiO2 Al2O3 Fe2O3 MgO SO3 K2O Na2O CO2 }
 NPK    = 4;            { phases cinetiques : C3S C2S C3A C4AF }
 MAXSTEP = 60;
 NITEM  = 96;           { colonnes de resultats }
 NKIN   = 330;

 { indices des phases du ciment }
 CP_C3S = 0; CP_C2S = 1; CP_C3A = 2; CP_C4AF = 3; CP_LIME = 4; CP_MGO = 5;
 CP_GYP = 6; CP_HEM = 7; CP_ANH = 8; CP_CAL = 9; CP_ARC = 10; CP_THE = 11;
 CP_K2O = 12; CP_NA2O = 13;

 { colonnes de resultats }
 RI_M   = 0;            { 20 phases (g / 100 g de liant) }
 RI_UM  = 20;           { 10 non reagis (g) : alite belite aluminate ferrite 5 ajouts autres }
 RI_V   = 30;           { 20 phases (cm3) }
 RI_UV  = 50;           { 10 non reagis (cm3) }
 RI_PH  = 60;
 RI_ION = 61;
 RI_WF  = 62;           { eau libre (g) }
 RI_EL  = 63;           { 10 elements dissous : Ca Si Al Fe S K Na Mg C Cl (mmol/kg) }
 RI_POR = 73;
 RI_VS  = 74;
 RI_VW  = 75;
 RI_VT  = 76;
 RI_COND = 77;
 RI_HEAT = 78;
 RI_AL  = 79;           { 4 + 5 degres de reaction }
 RI_CS  = 88;           { Ca/Si du C-S-H }
 RI_BW  = 89;           { eau liee (g) }

 PR_EQ = 0; PR_HYD = 1; PR_MIX = 2; PR_LEACH = 3; PR_CARB = 4; PR_SALT = 5;

 CPNames : Array[0..NCP-1] Of String[18] = (
  'Alite (C3S)', 'B'#130'lite (C2S)', 'Aluminate (C3A)', 'Ferrite (C4AF)',
  'Chaux libre', 'P'#130'riclase (MgO)', 'Gypse', 'H'#130'mihydrate', 'Anhydrite',
  'Calcite', 'Arcanite K2SO4', 'Th'#130'nardite Na2SO4', 'K2O soluble', 'Na2O soluble');

 CPMass : Array[0..NCP-1] Of Real = (
  228.32, 172.24, 270.19, 485.96, 56.08, 40.30, 172.17, 145.15, 136.14,
  100.09, 174.26, 142.04, 94.20, 61.98);

 CPDens : Array[0..NCP-1] Of Real = (
  3.15, 3.28, 3.03, 3.73, 3.34, 3.58, 2.32, 2.74, 2.96, 2.71, 2.66, 2.66, 2.7, 2.7);

 CPHeat : Array[0..5] Of Real = (517, 262, 1672, 418, 1166, 842);

 { oxydes par mole de phase : CaO SiO2 Al2O3 Fe2O3 MgO SO3 K2O Na2O CO2 H2O }
 CPOx : Array[0..NCP-1, 0..9] Of Real = (
  (3, 1, 0, 0, 0, 0, 0, 0, 0, 0),
  (2, 1, 0, 0, 0, 0, 0, 0, 0, 0),
  (3, 0, 1, 0, 0, 0, 0, 0, 0, 0),
  (4, 0, 1, 1, 0, 0, 0, 0, 0, 0),
  (1, 0, 0, 0, 0, 0, 0, 0, 0, 0),
  (0, 0, 0, 0, 1, 0, 0, 0, 0, 0),
  (1, 0, 0, 0, 0, 1, 0, 0, 0, 2),
  (1, 0, 0, 0, 0, 1, 0, 0, 0, 0.5),
  (1, 0, 0, 0, 0, 1, 0, 0, 0, 0),
  (1, 0, 0, 0, 0, 0, 0, 0, 1, 0),
  (0, 0, 0, 0, 0, 1, 1, 0, 0, 0),
  (0, 0, 0, 0, 0, 1, 0, 1, 0, 0),
  (0, 0, 0, 0, 0, 0, 1, 0, 0, 0),
  (0, 0, 0, 0, 0, 0, 0, 1, 0, 0));

 OXMass : Array[0..NOX-1] Of Real = (
  56.077, 60.084, 101.961, 159.69, 40.304, 80.06, 94.196, 61.979, 44.01);

 OXNames : Array[0..NOX-1] Of String[6] = (
  'CaO', 'SiO2', 'Al2O3', 'Fe2O3', 'MgO', 'SO3', 'K2O', 'Na2O', 'CO2');

 SCNames : Array[0..NSC-1] Of String[18] = (
  'Cendres volantes', 'Laitier', 'Fum'#130'e de silice', 'Calcaire', 'Argile calcin'#130'e');

 PKNames : Array[0..NPK-1] Of String[16] = (
  'Alite C3S', 'B'#130'lite C2S', 'Aluminate C3A', 'Ferrite C4AF');

Type
 TAlph = Array[0..10] Of Real;
 TCement = Record
  Name : String[30];
  P    : Array[0..NCP-1] Of Real;      { % massiques du ciment }
 End;

 TScm = Record
  Name : String[30];
  Ox   : Array[0..NOX-1] Of Real;      { % massiques }
  Rho, AMax, Tau, Nexp, Ea : Real;
 End;

 TRow = Array[0..NITEM-1] Of Real;
 TResArr = Array[0..MAXSTEP-1] Of TRow;
 PResArr = ^TResArr;
 TSpcRow = Array[0..MAXSP-1] Of Real;
 TSpcArr = Array[0..MAXSTEP-1] Of TSpcRow;
 PSpcArr = ^TSpcArr;
 TKinT = Array[0..NKIN-1] Of Real;
 TKinA = Array[0..NKIN-1, 0..NPK-1] Of Real;
 PKinT = ^TKinT;
 PKinA = ^TKinA;

Var
 Cem     : TCement;
 Scm     : Array[0..NSC-1] Of TScm;
 SFrac   : Array[0..NSC-1] Of Real;      { % du liant }
 WB      : Real;                         { eau / liant }
 TempC   : Real;
 AgeD    : Real;                         { age (jours) }
 PK      : Array[0..NPK-1, 0..6] Of Real; { K1 N1 K2 K3 N3 H Ea(J/mol) }
 MgTau   : Real;
 { dialogue de processus }
 HydN    : Integer;
 HydT0, HydT1 : Real;
 MixVar  : Integer;
 MixV0, MixV1 : Real;
 MixN    : Integer;
 ExtVol  : Real;                         { g de solution externe par pas }
 ExtN    : Integer;
 ExtSalt : Array[0..6] Of Real;          { mmol/L : NaCl Na2SO4 MgSO4 MgCl2 CaCl2 Na2CO3 NaOH }
 CarbMax : Real;                         { g de CO2 pour 100 g de liant }
 CarbN   : Integer;

 { cinetique }
 KinT    : PKinT;
 KinA    : PKinA;
 KinN    : Integer;
 KinValid: Boolean;

 { resultats }
 Res     : PResArr;
 Spc     : PSpcArr;
 ResX    : Array[0..MAXSTEP-1] Of Real;
 ResStat : Array[0..MAXSTEP-1] Of Byte;     { 0 ok, 1 approche, 2 eau epuisee }
 NRes    : Integer;
 ResKind : Integer;
 ResXLab : String[40];
 ResTitle: String[60];
 ResLogX : Boolean;
 CurStep : Integer;
 { UserAbort : declare avec la couche de PM }
 { etat des solides (processus de renouvellement) }
 UnrM    : Array[0..9] Of Real;
 UnrV    : Array[0..9] Of Real;
 AlphaCur: Array[0..8] Of Real;
 HeatCur : Real;
 Water0  : Real;
 AlphaScale : Real;                 { reduction des reactions si l'eau manque }

Procedure DefaultCement(K: Integer);
Const
 CD : Array[0..4, 0..13] Of Real = (
  (58, 14, 7.5, 9, 0.5, 1.5, 2.5, 1.2, 1.0, 3.0, 0.5, 0.05, 0.1, 0.05),
  (64, 10, 9, 8, 0.8, 1.2, 1.5, 1.0, 1.5, 0.5, 0.4, 0.05, 0.1, 0.05),
  (58, 18, 1.5, 14, 0.3, 1.4, 2.5, 0.5, 0.5, 0.8, 0.3, 0.05, 0.1, 0.05),
  (63, 20, 9, 0.7, 0.5, 0.5, 2.0, 1.0, 0.5, 1.0, 0.25, 0.05, 0.05, 0.05),
  (54, 17, 8, 9, 0.6, 1.8, 2.0, 1.0, 1.0, 1.5, 1.0, 0.2, 0.3, 0.1));
 CN : Array[0..4] Of String[30] = (
  'CEM I 42.5 N (type)', 'CEM I 52.5 R', 'CEM I 42.5 HS (C3A bas)',
  'Ciment blanc', 'CEM I 42.5 R alcalin');
Var I: Integer;
Begin
 If (K < 0) Or (K > 4) Then K := 0;
 Cem.Name := CN[K];
 For I := 0 To NCP - 1 Do Cem.P[I] := CD[K, I];
End;

Procedure DefaultScm(K, V: Integer);
Const
 SD : Array[0..5, 0..13] Of Real = (
  (5, 52, 25, 8, 1.5, 0.7, 1.9, 0.5, 0, 2.35, 0.45, 90, 0.5, 40),
  (41, 35, 12, 0.5, 8, 0.2, 0.5, 0.3, 0, 2.9, 0.8, 40, 0.7, 45),
  (0.4, 94, 0.5, 0.5, 0.6, 0, 1.0, 0.3, 0, 2.2, 1.0, 10, 0.6, 30),
  (53.8, 0, 0, 0, 0, 0, 0, 0, 42.2, 2.71, 1.0, 1, 1, 0),
  (0.5, 54, 40, 1, 0.2, 0, 0.5, 0.1, 0, 2.5, 0.9, 10, 0.7, 40),
  (25, 37, 18, 6, 5, 2.5, 0.5, 1.5, 0, 2.6, 0.7, 60, 0.5, 40));
 SN : Array[0..5] Of String[30] = (
  'Cendre volante (classe F)', 'Laitier granule', 'Fumee de silice',
  'Calcaire', 'Argile calcinee (MK)', 'Cendre volante (classe C)');
Var I, J: Integer;
Begin
 J := K;
 If V = 1 Then J := 5;
 Scm[K].Name := SN[J];
 For I := 0 To NOX - 1 Do Scm[K].Ox[I] := SD[J, I];
 Scm[K].Rho := SD[J, 9]; Scm[K].AMax := SD[J, 10]; Scm[K].Tau := SD[J, 11];
 Scm[K].Nexp := SD[J, 12]; Scm[K].Ea := SD[J, 13];
End;

Procedure DefaultAll;
Var I, J: Integer;
 Const PKD : Array[0..3, 0..6] Of Real = (
  (1.5, 0.7, 0.05, 1.1, 3.3, 1.8, 41570),
  (0.95, 0.5, 0.26, 0.5, 5.0, 1.35, 20670),
  (0.082, 0.87, 0.0, 0.04, 5.0, 1.6, 54000),
  (0.165, 3.7, 0.0, 0.12, 5.0, 1.85, 34000));
Begin
 DefaultCement(0);
 DefaultScm(0, 0); DefaultScm(1, 0); DefaultScm(2, 0); DefaultScm(3, 0); DefaultScm(4, 0);
 For I := 0 To NSC - 1 Do SFrac[I] := 0;
 WB := 0.40; TempC := 20; AgeD := 28;
 For I := 0 To NPK - 1 Do For J := 0 To 6 Do PK[I, J] := PKD[I, J];
 MgTau := 365;
 AdsK := 0.4; AdsNa := 0.4; MCsh := 0; CsCa := 1.6;
 HydN := 24; HydT0 := 0.05; HydT1 := 365;
 MixVar := 0; MixV0 := 0.25; MixV1 := 0.7; MixN := 12;
 ExtVol := 500; ExtN := 45;
 For I := 0 To 6 Do ExtSalt[I] := 0;
 CarbMax := 35; CarbN := 24;
 KinValid := False;
 AlphaScale := 1.0;
 NRes := 0; CurStep := 0;
End;

{ ajoute N moles d'oxyde Ox (0..8, 9 = H2O) au vecteur de composants }
Procedure AddOx(Var T: TVec; Ox: Integer; N: Real);
Begin
 Case Ox Of
  0: Begin T[C_CA] := T[C_CA] + N; T[C_W] := T[C_W] + N; T[C_H] := T[C_H] - 2 * N; End;
  1: Begin T[C_SI] := T[C_SI] + N; T[C_W] := T[C_W] - 2 * N; End;
  2: Begin T[C_AL] := T[C_AL] + 2 * N; T[C_W] := T[C_W] - 5 * N; T[C_H] := T[C_H] + 2 * N; End;
  3: Begin T[C_FE] := T[C_FE] + 2 * N; T[C_W] := T[C_W] - 5 * N; T[C_H] := T[C_H] + 2 * N; End;
  4: Begin T[C_MG] := T[C_MG] + N; T[C_W] := T[C_W] + N; T[C_H] := T[C_H] - 2 * N; End;
  5: Begin T[C_S] := T[C_S] + N; T[C_W] := T[C_W] - N; T[C_H] := T[C_H] + 2 * N; End;
  6: Begin T[C_K] := T[C_K] + 2 * N; T[C_W] := T[C_W] + N; T[C_H] := T[C_H] - 2 * N; End;
  7: Begin T[C_NA] := T[C_NA] + 2 * N; T[C_W] := T[C_W] + N; T[C_H] := T[C_H] - 2 * N; End;
  8: Begin T[C_C] := T[C_C] + N; T[C_W] := T[C_W] - N; T[C_H] := T[C_H] + 2 * N; End;
 Else T[C_W] := T[C_W] + N;
 End;
End;

Function CementFrac: Real;
Var I: Integer; S: Real;
Begin
 S := 0;
 For I := 0 To NSC - 1 Do S := S + SFrac[I];
 CementFrac := 100.0 - S;
End;

{ --------------------------------------------------------------------- }
{ Cinetique d'hydratation (Parrot-Killoh)                                }
{ --------------------------------------------------------------------- }

Function KTemp(Ea, TC: Real): Real;
Begin
 KTemp := SExp(-Ea / R_GAS * (1.0 / (TC + 273.15) - 1.0 / 293.15));
End;

Function PKRate(K: Integer; A, WC: Real): Real;
Var Om, L, R1, R2, R3, R, F, B: Real;
Begin
 Om := 1.0 - A;
 If Om < 1E-9 Then Begin PKRate := 0; Exit; End;
 If A < 1E-9 Then A := 1E-9;
 L := -Ln(Om);
 If L < 1E-9 Then L := 1E-9;
 R1 := PK[K, 0] / PK[K, 1] * Om * Pw(L, 1.0 - PK[K, 1]);
 R := R1;
 If PK[K, 2] > 0 Then Begin
  R2 := PK[K, 2] * Pw(Om, 2.0 / 3.0) / (1.0 - Pw(Om, 1.0 / 3.0));
  If R2 < R Then R := R2;
 End;
 R3 := PK[K, 3] * Pw(Om, PK[K, 4]);
 If R3 < R Then R := R3;
 If A > PK[K, 5] * WC Then Begin
  B := 1.0 + 3.333 * (PK[K, 5] * WC - A);
  If B <= 0 Then F := 0 Else F := Sqr(Sqr(B));
  R := R * F;
 End;
 PKRate := R;
End;

Procedure FreeKin;
Begin
 If KinT <> Nil Then DosFreeMem(LongInt(KinT));
 If KinA <> Nil Then DosFreeMem(LongInt(KinA));
 KinT := Nil; KinA := Nil;
End;

{ integre les degres de reaction des 4 phases du clinker jusqu'a 1E4 jours }
Procedure BuildKin(WBv, TC: Real);
Var
 K, J: Integer; T, Dt, TNext, WC, F: Real; A: Array[0..NPK-1] Of Real;
 KT: Array[0..NPK-1] Of Real; Step: Real;
Begin
 If KinT = Nil Then If DosAllocMem(LongInt(@KinT), SizeOf(TKinT), $13) <> 0 Then KinT := Nil;
 If KinA = Nil Then If DosAllocMem(LongInt(@KinA), SizeOf(TKinA), $13) <> 0 Then KinA := Nil;
 F := CementFrac / 100.0;
 If F < 0.01 Then F := 0.01;
 WC := WBv / F;
 For K := 0 To NPK - 1 Do Begin
  A[K] := 1E-6;
  KT[K] := KTemp(PK[K, 6], TC);
 End;
 T := 1E-3; J := 0;
 Step := Exp(Ln(10.0) / 40.0);
 TNext := T;
 KinN := 0;
 While (J < NKIN) And (T < 1.0E4) Do Begin
  KinT^[J] := T;
  For K := 0 To NPK - 1 Do KinA^[J, K] := A[K];
  Inc(J);
  TNext := T * Step;
  While T < TNext Do Begin
   Dt := 0.01 * T + 1E-5;
   If T + Dt > TNext Then Dt := TNext - T;
   For K := 0 To NPK - 1 Do Begin
    A[K] := A[K] + Dt * KT[K] * PKRate(K, A[K], WC);
    If A[K] > 0.999999 Then A[K] := 0.999999;
   End;
   T := T + Dt;
  End;
 End;
 KinN := J;
 KinValid := True;
End;

{ degres de reaction a l'age TD (jours) : 0..3 PK, 4 chaux, 5 MgO, puis 5 ajouts }
Procedure AlphaAt(TD: Real; Var Al: TAlph);
Var K, J: Integer; F, U: Real;
Begin
 If Not KinValid Then BuildKin(WB, TempC);
 If TD <= KinT^[0] Then Begin
  For K := 0 To NPK - 1 Do Al[K] := 0;
 End
 Else If TD >= KinT^[KinN - 1] Then Begin
  For K := 0 To NPK - 1 Do Al[K] := KinA^[KinN - 1, K];
 End
 Else Begin
  J := Trunc(Ln(TD / 1E-3) / Ln(10.0) * 40.0);
  If J < 0 Then J := 0;
  If J > KinN - 2 Then J := KinN - 2;
  While (J < KinN - 2) And (KinT^[J + 1] < TD) Do Inc(J);
  While (J > 0) And (KinT^[J] > TD) Do Dec(J);
  F := (Ln(TD) - Ln(KinT^[J])) / (Ln(KinT^[J + 1]) - Ln(KinT^[J]));
  For K := 0 To NPK - 1 Do Al[K] := KinA^[J, K] + F * (KinA^[J + 1, K] - KinA^[J, K]);
 End;
 Al[4] := 1.0;
 Al[5] := 1.0 - Exp(-TD / MgTau);
 For K := 0 To NSC - 1 Do Begin
  If Scm[K].Tau <= 0 Then Al[6 + K] := 1
  Else Begin
   U := TD * KTemp(Scm[K].Ea * 1000.0, TempC) / Scm[K].Tau;
   Al[6 + K] := Scm[K].AMax * (1.0 - SExp(-Pw(U, Scm[K].Nexp)));
  End;
  If K = 3 Then Al[6 + K] := 1.0;
 End;
End;

{ --------------------------------------------------------------------- }
{ Totaux de composants pour une recette a l'age TD                        }
{ --------------------------------------------------------------------- }

Procedure BuildTotals(TD: Real; Var T: TVec);
Var
 I, J, K: Integer; MC, MS, Mr, N, Sx: Real; Al: TAlph;
Begin
 AlphaAt(TD, Al);
 For K := 0 To NPK - 1 Do Al[K] := Al[K] * AlphaScale;
 For K := 0 To NSC - 1 Do If K <> 3 Then Al[6 + K] := Al[6 + K] * AlphaScale;
 For I := 0 To NM - 1 Do T[I] := 0;
 For I := 0 To 9 Do Begin UnrM[I] := 0; UnrV[I] := 0; End;
 MC := CementFrac;
 HeatCur := 0;
 Sx := 0;
 For K := 0 To NCP - 1 Do Begin
  Mr := MC * Cem.P[K] / 100.0;
  Sx := Sx + Mr;
  If K < 6 Then Begin
   N := Al[K] * Mr / CPMass[K];
   HeatCur := HeatCur + Al[K] * Mr * CPHeat[K] / 100.0;
  End
  Else N := Mr / CPMass[K];
  For J := 0 To 9 Do If CPOx[K, J] <> 0 Then AddOx(T, J, N * CPOx[K, J]);
  If K < 4 Then Begin
   UnrM[K] := (1.0 - Al[K]) * MC * Cem.P[K] / 100.0;
   UnrV[K] := UnrM[K] / CPDens[K];
  End
  Else If K < 6 Then Begin
   UnrM[9] := UnrM[9] + (1.0 - Al[K]) * MC * Cem.P[K] / 100.0;
   UnrV[9] := UnrV[9] + (1.0 - Al[K]) * MC * Cem.P[K] / 100.0 / CPDens[K];
  End;
 End;
 UnrM[9] := UnrM[9] + (MC - Sx);
 UnrV[9] := UnrV[9] + (MC - Sx) / 2.7;
 For K := 0 To NSC - 1 Do Begin
  MS := SFrac[K];
  Mr := 0;
  For J := 0 To NOX - 1 Do Begin
   Mr := Mr + Scm[K].Ox[J] / 100.0 * MS;
   N := Al[6 + K] * Scm[K].Ox[J] / 100.0 * MS / OXMass[J];
   If N <> 0 Then AddOx(T, J, N);
  End;
  UnrM[4 + K] := MS - Al[6 + K] * Mr;
  If UnrM[4 + K] < 0 Then UnrM[4 + K] := 0;
  If Scm[K].Rho > 0 Then UnrV[4 + K] := UnrM[4 + K] / Scm[K].Rho;
 End;
 AddOx(T, 9, WB * 100.0 / MW_WATER);
 Water0 := WB * 100.0;
 For I := 0 To 3 Do AlphaCur[I] := Al[I];
 For K := 0 To NSC - 1 Do AlphaCur[4 + K] := Al[6 + K];
End;

{ --------------------------------------------------------------------- }
{ Resultats                                                              }
{ --------------------------------------------------------------------- }

Procedure AllocResults;
Begin
 { OS2-ZERO : tableaux des resultats alloues par DosAllocMem }
 If Res = Nil Then If DosAllocMem(LongInt(@Res), SizeOf(TResArr), $13) <> 0 Then Res := Nil;

End;

Function PhaseMass(P: Integer): Real;
Var E: Integer; S: Real;
Begin
 S := 0;
 For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do S := S + NEmol[E] * EmMW[E];
 PhaseMass := S;
End;

Function PhaseVol(P: Integer): Real;
Var E: Integer; S: Real;
Begin
 S := 0;
 For E := PhFirst[P] To PhFirst[P] + PhCount[P] - 1 Do S := S + NEmol[E] * EmV[E];
 PhaseVol := S;
End;

Function Conductivity: Real;
Const
 Lam : Array[0..11] Of Real = (349.8, 119.0, 0, 0, 50, 0, 160, 73.5, 50.1, 106, 138.6, 76.3);
Var I: Integer; S, L: Real;
Begin
 S := 0;
 For I := 0 To NSpReal - 1 Do Begin
  L := 0;
  If (SpN[I] = 1) And (SpNu[I, 0] = 1) And (Lam[SpIdx[I, 0]] > 0) Then L := Lam[SpIdx[I, 0]]
  Else If SpName[I] = 'OH-' Then L := 198
  Else If SpName[I] = 'HCO3-' Then L := 44.5
  Else If SpName[I] = 'H3SiO4-' Then L := 35
  Else If SpName[I] = 'CaOH+' Then L := 60
  Else If SpName[I] = 'KSO4-' Then L := 70
  Else If SpName[I] = 'NaSO4-' Then L := 60;
  S := S + L * Mol[I];
 End;
 Conductivity := 0.1 * S / (1.0 + 0.45 * Sqrt(IonS));
End;

{ remplit la ligne St des resultats a partir de l'equilibre courant }
Procedure FillRow(St: Integer; X: Real);
Var
 P, E, I, K: Integer; V, Vs, CaN, SiN: Real; Row: ^TRow;
Begin
 AllocResults;
 Row := @Res^[St];
 FillChar(Row^, SizeOf(TRow), 0);
 Vs := 0;
 For P := 0 To NPHASES - 1 Do Begin
  Row^[RI_M + P] := PhaseMass(P);
  V := PhaseVol(P);
  Row^[RI_V + P] := V;
  Vs := Vs + V;
 End;
 For I := 0 To 9 Do Begin
  Row^[RI_UM + I] := UnrM[I];
  Row^[RI_UV + I] := UnrV[I];
  Vs := Vs + UnrV[I];
 End;
 Row^[RI_PH] := -Xs[C_H] / LN10;
 Row^[RI_ION] := IonS;
 Row^[RI_WF] := WKg * 1000.0;
 For K := 0 To 9 Do Row^[RI_EL + K] := AqT[C_CA + K] * 1000.0;
 Row^[RI_VS] := Vs;
 Row^[RI_VW] := WKg * 1000.0;
 Row^[RI_VT] := Vs + WKg * 1000.0;
 If Row^[RI_VT] > 0 Then Row^[RI_POR] := 100.0 * Row^[RI_VW] / Row^[RI_VT];
 Row^[RI_COND] := Conductivity;
 Row^[RI_HEAT] := HeatCur;
 For I := 0 To 3 Do Row^[RI_AL + I] := AlphaCur[I];
 For I := 0 To NSC - 1 Do Row^[RI_AL + 4 + I] := AlphaCur[4 + I];
 CaN := 0; SiN := 0;
 For E := PhFirst[PH_CSH] To PhFirst[PH_CSH] + PhCount[PH_CSH] - 1 Do Begin
  CaN := CaN + NEmol[E] * EmNu[E, C_CA];
  SiN := SiN + NEmol[E] * EmNu[E, C_SI];
 End;
 If SiN > 1E-9 Then Row^[RI_CS] := CaN / SiN;
 Row^[RI_BW] := RMax(0, Water0 - WKg * 1000.0);
 For I := 0 To NSpReal - 1 Do Spc^[St][I] := Mol[I] * 1000.0;
 For I := NSpReal To NSp - 1 Do Spc^[St][I] := SpWt[I] * Mol[I] * 1000.0;
 ResX[St] := X;
 If EqDry Then ResStat[St] := 2
 Else If EqStatus <> 'ok' Then ResStat[St] := 1
 Else ResStat[St] := 0;
End;

{ --------------------------------------------------------------------- }
{ Processus                                                              }
{ --------------------------------------------------------------------- }

Procedure SolidsOf(Var S: TVec);
Var C, E: Integer;
Begin
 For C := 0 To NM - 1 Do Begin
  S[C] := 0;
  For E := 0 To NEm - 1 Do S[C] := S[C] + EmNu[E, C] * NEmol[E];
 End;
End;

Procedure ResetResults(Kind: Integer; Const Title, XLab: String; LogX: Boolean);
Begin
 AllocResults;
 NRes := 0; CurStep := 0; ResKind := Kind; ResTitle := Title; ResXLab := XLab;
 ResLogX := LogX;
 UserAbort := False;
End;

Procedure EquilibriumAt(TD: Real; St: Integer; X: Real; Warm: Boolean);
Var T: TVec; It: Integer; Lim: Boolean;
Begin
 AlphaScale := 1.0; Lim := False;
 For It := 1 To 40 Do Begin
  BuildTotals(TD, T);
  Equilibrate(T, TempC, Warm);
  If (Not EqDry) And (WKg * 1000.0 >= 1.0) Then Break;
  AlphaScale := AlphaScale * 0.9;
  Lim := True;
 End;
 FillRow(St, X);
 If Lim Then ResStat[St] := 3;
 AlphaScale := 1.0;
End;

Procedure RunEquilibrium;
Begin
 ResetResults(PR_EQ, 'Equilibre '#133' ' + RTrim(AgeD, 1) + ' jours', 'Age (j)', False);
 KinValid := False;
 HaveWarm := False;
 EquilibriumAt(AgeD, 0, AgeD, False);
 NRes := 1;
End;

Procedure RunHydration;
Var I: Integer; T: Real;
Begin
 ResetResults(PR_HYD, 'Hydratation : ' + Cem.Name, 'Age (jours)', True);
 If HydN > MAXSTEP Then HydN := MAXSTEP;
 If HydN < 2 Then HydN := 2;
 KinValid := False;
 HaveWarm := False;
 For I := 0 To HydN - 1 Do Begin
  T := HydT0 * Exp(Ln(HydT1 / HydT0) * I / (HydN - 1));
  ShowProgress('Hydratation t = ' + RTrim(T, 2) + ' j', (I * 100) Div HydN);
  If UserAbort Then Break;
  EquilibriumAt(T, I, T, True);
  NRes := I + 1;
 End;
 ShowProgress('Hydratation termin'#130'e', 100);
End;

{ balayage de recette : 0 E/L, 1..5 fraction de l'ajout (%) }
Procedure RunMix;
Var I: Integer; V: Real; SaveWB: Real; SaveF: Array[0..NSC-1] Of Real; K: Integer;
 Lab: String;
Begin
 SaveWB := WB;
 For K := 0 To NSC - 1 Do SaveF[K] := SFrac[K];
 If MixVar = 0 Then Lab := 'Eau / liant' Else Lab := SCNames[MixVar - 1] + ' (%)';
 ResetResults(PR_MIX, 'M'#130'lange : balayage ' + Lab, Lab, False);
 If MixN > MAXSTEP Then MixN := MAXSTEP;
 If MixN < 2 Then MixN := 2;
 HaveWarm := False;
 For I := 0 To MixN - 1 Do Begin
  V := MixV0 + (MixV1 - MixV0) * I / (MixN - 1);
  ShowProgress('M'#130'lange ' + Lab + ' = ' + RTrim(V, 3), (I * 100) Div MixN);
  If UserAbort Then Break;
  If MixVar = 0 Then WB := V Else SFrac[MixVar - 1] := V;
  KinValid := False;
  EquilibriumAt(AgeD, I, V, True);
  NRes := I + 1;
 End;
 WB := SaveWB;
 For K := 0 To NSC - 1 Do SFrac[K] := SaveF[K];
 KinValid := False;
 ShowProgress('Balayage termin'#130, 100);
End;

{ solution externe : ajoute DM grammes d'eau et les sels a T }
Procedure AddExternal(Var T: TVec; DM: Real);
Var L: Real;
Begin
 L := DM / 1000.0;      { litres (= kg) }
 T[C_W] := T[C_W] + DM / MW_WATER;
 T[C_NA] := T[C_NA] + L * (ExtSalt[0] + 2 * ExtSalt[1] + 2 * ExtSalt[5] + ExtSalt[6]) / 1000.0;
 T[C_CL] := T[C_CL] + L * (ExtSalt[0] + 2 * ExtSalt[3] + 2 * ExtSalt[4]) / 1000.0;
 T[C_S] := T[C_S] + L * (ExtSalt[1] + ExtSalt[2]) / 1000.0;
 T[C_MG] := T[C_MG] + L * (ExtSalt[2] + ExtSalt[3]) / 1000.0;
 T[C_CA] := T[C_CA] + L * ExtSalt[4] / 1000.0;
 T[C_C] := T[C_C] + L * ExtSalt[5] / 1000.0;
 { NaOH : Na+ + OH- = Na+ + H2O - H+ }
 T[C_W] := T[C_W] + L * ExtSalt[6] / 1000.0;
 T[C_H] := T[C_H] - L * ExtSalt[6] / 1000.0;
End;

{ renouvellement de la solution interstitielle (lixiviation, sels) }
Procedure RunRenewal(Kind: Integer);
Var I: Integer; T, S: TVec; Cum: Real; Lab: String;
Begin
 If Kind = PR_LEACH Then Lab := 'Lixiviation' Else Lab := 'P'#130'n'#130'tration de sels';
 ResetResults(Kind, Lab + ' : ' + Cem.Name, 'Solution ajout'#130'e (g/100 g liant)', False);
 If ExtN > MAXSTEP - 1 Then ExtN := MAXSTEP - 1;
 KinValid := False;
 HaveWarm := False;
 EquilibriumAt(AgeD, 0, 0, False);
 NRes := 1;
 Cum := 0;
 For I := 1 To ExtN Do Begin
  ShowProgress(Lab + ' pas ' + IStr(I), (I * 100) Div ExtN);
  If UserAbort Then Break;
  SolidsOf(S);
  T := S;
  AddExternal(T, ExtVol);
  Cum := Cum + ExtVol;
  Equilibrate(T, TempC, True);
  FillRow(I, Cum);
  NRes := I + 1;
 End;
 ShowProgress(Lab + ' termin'#130'e', 100);
End;

Procedure RunCarbonation;
Var I: Integer; T, T0: TVec; Cum, D: Real;
Begin
 ResetResults(PR_CARB, 'Carbonatation : ' + Cem.Name, 'CO2 ajout'#130' (g/100 g liant)', False);
 If CarbN > MAXSTEP - 1 Then CarbN := MAXSTEP - 1;
 KinValid := False;
 HaveWarm := False;
 BuildTotals(AgeD, T0);
 Equilibrate(T0, TempC, False);
 FillRow(0, 0);
 NRes := 1;
 D := CarbMax / CarbN / 44.01;
 For I := 1 To CarbN Do Begin
  ShowProgress('Carbonatation pas ' + IStr(I), (I * 100) Div CarbN);
  If UserAbort Then Break;
  T := T0;
  AddOx(T, 8, D * I);
  Cum := D * I * 44.01;
  Equilibrate(T, TempC, True);
  FillRow(I, Cum);
  NRes := I + 1;
 End;
 ShowProgress('Carbonatation termin'#130'e', 100);
End;

{ --------------------------------------------------------------------- }
{ Interface : types et variables globales                                }
{ --------------------------------------------------------------------- }

Const
 MAX_ROWS = 26;

Type
 TMenuItem = Record
  Caption   : String[40];
  Shortcut  : String[12];
  Enabled   : Boolean;
  Checked   : Boolean;
  Separator : Boolean;
 End;

 TMenu = Record
  Title     : String[16];
  Items     : Array[0..MAX_MENU_ITEMS-1] Of TMenuItem;
  ItemCount : Byte;
 End;

Var
 StatusMsg  : String;
 NeedRedraw : Boolean;
 ProjName   : String;
 Modified   : Boolean;
 BatchMode  : Boolean;
 Running    : Boolean;
 ProgPct    : Integer;
 LastShowT  : LongInt;
 ScreenWidth, ScreenHeight : Integer;
 Menus      : Array[0..NUM_MENUS-1] Of TMenu;

Function PtInRect(MX, MY, X1, Y1, X2, Y2: Integer): Boolean;
Begin
 PtInRect := (MX >= X1) And (MX <= X2) And (MY >= Y1) And (MY <= Y2);
End;

{ OS2-ZERO : la barre de menus dessinee de l'original (LayoutMenuBar,
  DrawMenuBar, DrawMenuPopup, MenuBarHitTest, MenuItemHitTest,
  MenuNextItem) est remplacee par la barre de menus de PM (BuildMenuBar,
  MenuInit) ; les boites dessinees (DrawButton, DrawDialogBox, DlgBegin,
  DlgPoll, DlgEnd) par de vraies fenetres de PM (ci-dessous). }

Function WordLine(Const S: String; N: Integer): String;
{ N-ieme segment (base 1) d'une chaine separee par '|' }
Var I, K, St: Integer;
Begin
 K := 1; St := 1;
 For I := 1 To Length(S) + 1 Do Begin
  If (I > Length(S)) Or (S[I] = '|') Then Begin
   If K = N Then Begin WordLine := Copy(S, St, I - St); Exit; End;
   Inc(K); St := I + 1;
  End;
 End;
 WordLine := '';
End;

Function CountLines(Const S: String): Integer;
Var I, N: Integer;
Begin
 N := 1;
 For I := 1 To Length(S) Do If S[I] = '|' Then Inc(N);
 CountLines := N;
End;

{ ================================================================== }
{ OS2-ZERO : BOITES DE DIALOGUE NATIVES DE PRESENTATION MANAGER       }
{ ================================================================== }
{ La version DOS dessinait elle-meme ses boites (cadre, champs,       }
{ boutons, listes, barres de defilement) et lisait clavier et souris  }
{ dans sa propre boucle. Ici ce sont de vraies fenetres de PM, grises }
{ comme les boites d'OS/2 :                                           }
{  - messages et questions : WinMessageBox ;                          }
{  - saisie : champ de saisie (WC_ENTRYFIELD), boutons OK / Annuler ; }
{  - parametres : une ligne par parametre (champ de saisie, liste     }
{    deroulante WC_COMBOBOX, case a cocher), titres de groupe en bleu ;}
{  - Ouvrir / Enregistrer : listes des repertoires et des fichiers    }
{    (WC_LISTBOX), case Tous les fichiers ;                           }
{  - texte et listes : zone de texte peinte (police 8 x 16, 72        }
{    colonnes) avec la barre de defilement de PM (WC_SCROLLBAR) ;     }
{  - graphiques : l'image du graphique dans une fenetre a part, avec  }
{    de vrais boutons et l'information sous le pointeur.              }
{ Pendant une boite modale, la fenetre qui l'a ouverte est desactivee }
{ (WinEnableWindow) et les messages sont distribues par WinGetMsg.    }

Const
 WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
 WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
 SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8; CBS_DROPDOWNLIST = 4;
 SBS_HORZ = 0; SBS_VERT = 1;
 EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
 BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
 SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
 LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162;
 LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYTOPINDEX = $016D;
 LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
 WM_CREATE = $0001; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032;
 SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
 SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_PALEGRAY = 15;
 ID_POK = 1; ID_PCANCEL = 2; ID_PEF = 20; ID_PVSB = 21;
 ID_FDIRS = 30; ID_FFILES = 31; ID_FPATH = 32; ID_FALL = 33;
 ID_PEXP = 40; ID_PMASS = 41; ID_PAREA = 42;
 ID_PROW = 100;
 PmChW = 8; PmChH = 16;

Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';

Var
 { boite de saisie }
 InFr, InCl, InEf : LongInt;
 InP1, InP2, InVal : String;
 InMax : LongInt;
 InClsDone : Boolean;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ rectangle plein X, Y (haut), W x H dans une zone de Hh points de haut }
Procedure PmRect(Hps, Hh, X, Y, W, H, Clr : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 Rc[0] := X; Rc[1] := Hh - Y - H; Rc[2] := X + W; Rc[3] := Hh - Y;
 Dummy := WinFillRect(Hps, LongInt(@Rc), Clr);
End;

{ texte d'un controle }
Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
 N := WinQueryWindowText(H, 250, LongInt(@Buf));
 S := ''; K := 0;
 While (K < N) And (K < 250) And (Buf[K] <> 0) Do Begin S := S + Chr(Buf[K]); Inc(K); End;
 CtlText := S;
End;

{ bouton poussoir de PM (X, Y : coin en bas a gauche) }
Function PmButton(H, X, Y, W : LongInt; S : String; Id : LongInt; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
 St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 If Def Then St := St Or BS_DEFAULT;
 PmButton := WinCreateWindow(H, WC_BUTTON, OsZ(S), St, X, Y, W, 26, H, HWND_TOP, Id, 0, 0);
End;

{ cadre de fenetre de dialogue de la taille de zone client W x H, centre
  sur l'ecran }
Function PmOpenBox(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl := 0;
 Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
 If Fr <> 0 Then
 Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
 End;
 PmOpenBox := Fr;
End;

{ boucle modale : la fenetre Fr recoit la saisie jusqu'a PmEnd[niveau] ;
  Ef : champ de saisie dont le texte est lu (InVal) avant la destruction }
Function PmModal(Fr, Focus, Ef : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
 FlushScreen;
 If PmTopFr = 0 Then PmTopFr := OsFrame;
 Prev := PmTopFr;
 Inc(PmLevel); Lv := PmLevel;
 PmEnd[Lv] := 0;
 { la fenetre qui avait la souris (clic en cours) la rend }
 Dummy := WinSetCapture(HWND_DESKTOP, 0);
 MBtn := 0; MLatch := 0;
 Dummy := WinEnableWindow(Prev, 0);
 PmTopFr := Fr;
 If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
 While PmEnd[Lv] = 0 Do
 Begin
  If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
  Begin
   CmdPush(CMD_CLOSE);
   PmEnd[Lv] := 2;
  End
  Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 End;
 PmModal := PmEnd[Lv];
 If (Ef <> 0) And (PmEnd[Lv] = 1) Then InVal := CtlText(Ef);
 Dec(PmLevel);
 Dummy := WinEnableWindow(Prev, 1);
 PmTopFr := Prev;
 { la fenetre d'origine redevient active avant que la boite disparaisse }
 Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
 If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinDestroyWindow(Fr);
 MBtn := 0; MLatch := 0;
End;

Procedure PmDone(V : LongInt);
Begin
 If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

Function IsKey(Mp1, Mp2, Vk : LongInt) : Boolean;
Begin
 IsKey := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = Vk);
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
 PmDlgKey := 1;
 If IsKey(Mp1, Mp2, VK_ENTER) Or IsKey(Mp1, Mp2, VK_NEWLINE) Then PmDone(1)
 Else If IsKey(Mp1, Mp2, VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ --- boite de saisie --- }

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 InputProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 12, 8, InP1, CLR_PMBLACK, CLR_PALEGRAY);
    If InP2 <> '' Then PmText(Hps, Rc[3], 12, 8 + PmChH, InP2, CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then PmDone(1) Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : InputProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ coupe un texte trop long en deux lignes (a un espace) }
Procedure PmSplit(S : String; Max : LongInt; Var A, B : String);
Var K : LongInt;
Begin
 A := S; B := '';
 If Length(S) <= Max Then Exit;
 K := Max;
 While (K > 1) And (S[K] <> ' ') Do Dec(K);
 If K <= 1 Then K := Max;
 A := Copy(S, 1, K);
 B := Copy(S, K + 1, 255);
 While (B <> '') And (B[1] = ' ') Do Delete(B, 1, 1);
 If Length(B) > Max Then B := Copy(B, 1, Max);
End;

Function PmInput(Title, Prompt : String; Var S : String; MaxLen : LongInt) : Boolean;
Var W, H, L, R : LongInt;
Begin
 PmInput := False;
 If OsClient = 0 Then Exit;
 If Not InClsDone Then Begin
  InClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CEMGEMSIN'), LongInt(@InputProc), 0, 0);
 End;
 PmSplit(Prompt, 70, InP1, InP2);
 L := Length(InP1);
 If Length(InP2) > L Then L := Length(InP2);
 W := L * PmChW + 24;
 If W < 380 Then W := 380;
 If W < Length(Title) * PmChW + 80 Then W := Length(Title) * PmChW + 80;
 If W > 600 Then W := 600;
 H := 96;
 If InP2 <> '' Then H := H + PmChH;
 If MaxLen < 1 Then MaxLen := 1;
 If MaxLen > 250 Then MaxLen := 250;
 InMax := MaxLen;
 InFr := PmOpenBox('CEMGEMSIN', Title, W, H, InCl);
 If InFr = 0 Then Exit;
 InEf := WinCreateWindow(InCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12, 44, W - 24, 20, InCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, InMax, 0);
 Dummy := PmButton(InCl, W - 196, 8, 88, 'OK', ID_POK, True);
 Dummy := PmButton(InCl, W - 100, 8, 88, 'Annuler', ID_PCANCEL, False);
 Dummy := WinSetWindowText(InEf, OsZ(S));
 Dummy := WinSendMsg(InEf, EM_SETSEL, Length(S) Shl 16, 0);
 R := PmModal(InFr, InEf, InEf);
 If R = 1 Then S := InVal;
 PmInput := R = 1;
End;

Procedure ShowMessage(Const Title, Msg: String);
{ boite de message de PM ; '|' separe les lignes }
Var T : String; I : Integer;
Begin
 T := Msg;
 If BatchMode Or (OsClient = 0) Then Begin
  { mode lot ou essais : pas de fenetre, message sur la sortie }
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := ' ';
  WriteLn(Title, ' : ', T);
  Exit;
 End;
 For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := #10;
 Dummy := PmBox(Title, T, MB_OK Or MB_INFORMATION);
End;

Function ConfirmBox(Const Title, Msg: String): Boolean;
Var I: Integer; T: String;
Begin
 ConfirmBox := False;
 If BatchMode Or (OsClient = 0) Then Exit;
 T := Msg;
 For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := #10;
 ConfirmBox := PmBox(Title, T, MB_YESNO Or MB_ICONQUESTION) = MBID_YES;
 MBtn := 0; MLatch := 0;
 NeedRedraw := True;
End;

Function InputString(Const Title, Prompt: String; Var Value: String): Boolean;
{ boite de saisie de PM : champ de saisie, boutons OK et Annuler }
Begin
 InputString := PmInput(Title, Prompt, Value, 250);
 NeedRedraw := True;
End;

{ --------------------------------------------------------------------- }
{ Lignes de texte : visionneuse et liste (ListDialog, TView)            }
{ --------------------------------------------------------------------- }
{ Les listes de PM d'OS2-Zero limitent un article a 63 caracteres ; les }
{ tableaux de CEMGEMS ont 72 colonnes : la zone de texte est donc       }
{ peinte (police du systeme 8 x 16) et defile avec une barre de         }
{ defilement de PM. En liste, un clic choisit une ligne, un double clic }
{ ou Entree la valide.                                                  }

Const
 MAX_TL = 200;
 TV_MAXROWS = 22;

Var
 TLines   : Array[0..MAX_TL - 1] Of String[72];
 NTL      : Integer;
 TvFr, TvCl, TvSb, TvTop, TvSel, TvRows, TvW, TvH, TvTxH : LongInt;
 TvList, TvClsDone : Boolean;

Procedure TClear;
Begin
 NTL := 0;
End;

Procedure TAdd(Const S: String);
Begin
 If NTL < MAX_TL Then Begin
  TLines[NTL] := Copy(S, 1, 72);
  Inc(NTL);
 End;
End;

Procedure TvBars;
Var M : LongInt;
Begin
 M := NTL - TvRows; If M < 0 Then M := 0;
 If TvTop > M Then TvTop := M;
 If TvTop < 0 Then TvTop := 0;
 Dummy := WinSendMsg(TvSb, SBM_SETTHUMBSIZE, TvRows Or (LongInt(NTL) Shl 16), 0);
 Dummy := WinSendMsg(TvSb, SBM_SETSCROLLBAR, TvTop, M Shl 16);
 Dummy := WinEnableWindow(TvSb, Ord(M > 0));
End;

Procedure TvScroll(D : LongInt);
Begin
 TvTop := TvTop + D;
 TvBars;
 Dummy := WinInvalidateRect(TvCl, 0, 0);
End;

{ ligne choisie N, rendue visible }
Procedure TvSelect(N : LongInt);
Begin
 If NTL < 1 Then Exit;
 If N < 0 Then N := 0;
 If N > NTL - 1 Then N := NTL - 1;
 TvSel := N;
 If TvSel < TvTop Then TvTop := TvSel;
 If TvSel >= TvTop + TvRows Then TvTop := TvSel - TvRows + 1;
 TvBars;
 Dummy := WinInvalidateRect(TvCl, 0, 0);
End;

{ ligne de texte sous le point Y (depuis le haut de la zone client) }
Function TvRowAt(Y : LongInt) : LongInt;
Begin
 TvRowAt := -1;
 If (Y < 10) Or (Y >= 10 + TvRows * PmChH) Then Exit;
 TvRowAt := TvTop + (Y - 10) Div PmChH;
End;

Function TvProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I, K, X, Y, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
 TvProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    { zone de texte blanche, cadre en creux }
    PmRect(Hps, TvH, 7, 7, TvW - 14 - 16, TvTxH + 2, CLR_DARKGRAY);
    PmRect(Hps, TvH, 8, 8, TvW - 16 - 16, TvTxH, CLR_PMWHITE);
    For I := 0 To TvRows - 1 Do Begin
     K := TvTop + I;
     If K < NTL Then Begin
      S := TLines[K];
      Y := 10 + I * PmChH;
      If TvList And (K = TvSel) Then Begin
       PmRect(Hps, TvH, 8, Y, TvW - 16 - 16, PmChH, CLR_DARKBLUE);
       PmText(Hps, TvH, 12, Y, S, CLR_PMWHITE, CLR_DARKBLUE);
      End
      Else PmText(Hps, TvH, 12, Y, S, CLR_PMBLACK, CLR_PMWHITE);
     End;
    End;
    Dummy := WinEndPaint(Hps);
   End;
  WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    X := S16(Mp1); Y := TvH - 1 - S16(Mp1 Shr 16);
    If TvList And (X >= 8) And (X < TvW - 24) Then Begin
     K := TvRowAt(Y);
     If (K >= 0) And (K < NTL) Then Begin
      TvSelect(K);
      If Msg = WM_BUTTON1DBLCLK Then PmDone(1);
     End;
    End;
    TvProc := 1;
   End;
  WM_VSCROLL :
   Case Hi16(Mp2) Of
    SB_LINEUP : TvScroll(-1);
    SB_LINEDOWN : TvScroll(1);
    SB_PAGEUP : TvScroll(-(TvRows - 1));
    SB_PAGEDOWN : TvScroll(TvRows - 1);
    SB_SLIDERTRACK, SB_SLIDERPOSITION : TvScroll(S16(Mp2) - TvTop);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then PmDone(1) Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR :
   Begin
    Fl := Lo16(Mp1); Vk := Hi16(Mp2);
    TvProc := 1;
    If (Fl And KC_KEYUP) <> 0 Then Exit;
    If (Fl And KC_VIRTUALKEY) <> 0 Then Begin
     If TvList Then
      Case Vk Of
       VK_UP : TvSelect(TvSel - 1);
       VK_DOWN : TvSelect(TvSel + 1);
       VK_PAGEUP : TvSelect(TvSel - (TvRows - 1));
       VK_PAGEDOWN : TvSelect(TvSel + (TvRows - 1));
       VK_HOME : TvSelect(0);
       VK_END : TvSelect(NTL - 1);
       VK_ENTER, VK_NEWLINE : PmDone(1);
       VK_ESC : PmDone(2);
      Else
       TvProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End
     Else
      Case Vk Of
       VK_UP : TvScroll(-1);
       VK_DOWN : TvScroll(1);
       VK_PAGEUP : TvScroll(-(TvRows - 1));
       VK_PAGEDOWN : TvScroll(TvRows - 1);
       VK_HOME : TvScroll(-TvTop);
       VK_END : TvScroll(NTL);
       VK_ENTER, VK_NEWLINE, VK_ESC : PmDone(1);
      Else
       TvProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    End
    Else If ((Fl And KC_CHAR) <> 0) And (Lo16(Mp2) = 32) And Not TvList Then PmDone(1)
    Else TvProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  TvProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ Liste / visionneuse de texte dans TLines[0..NTL-1] ; renvoie l'indice
  choisi (liste) ou -1 }
Function ListDialog(Const Title: String; Selectable: Boolean): Integer;
Var L, K, R : LongInt;
Begin
 ListDialog := -1;
 If (OsClient = 0) Or (NTL < 1) Then Exit;
 If Not TvClsDone Then Begin
  TvClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CEMGEMSTV'), LongInt(@TvProc), 0, 0);
 End;
 TvList := Selectable;
 L := Length(Title) + 4;
 For K := 0 To NTL - 1 Do If Length(TLines[K]) > L Then L := Length(TLines[K]);
 If L > 72 Then L := 72;
 TvW := L * PmChW + 8 + 4 + 4 + 16 + 8 + 8;
 If TvW < 360 Then TvW := 360;
 TvRows := NTL;
 If TvRows > TV_MAXROWS Then TvRows := TV_MAXROWS;
 If TvRows < 3 Then TvRows := 3;
 TvTxH := TvRows * PmChH + 4;
 TvH := 8 + TvTxH + 8 + 36;
 TvTop := 0; TvSel := 0;
 TvFr := PmOpenBox('CEMGEMSTV', Title, TvW, TvH, TvCl);
 If TvFr = 0 Then Exit;
 TvSb := WinCreateWindow(TvCl, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT,
   TvW - 8 - 16, TvH - 8 - TvTxH, 16, TvTxH, TvCl, HWND_TOP, ID_PVSB, 0, 0);
 If Selectable Then Begin
  Dummy := PmButton(TvCl, TvW - 200, 8, 92, 'OK', ID_POK, True);
  Dummy := PmButton(TvCl, TvW - 100, 8, 92, 'Annuler', ID_PCANCEL, False);
 End
 Else Dummy := PmButton(TvCl, TvW - 108, 8, 100, 'Fermer', ID_PCANCEL, True);
 TvBars;
 R := PmModal(TvFr, TvCl, 0);
 If Selectable And (R = 1) And (TvSel >= 0) And (TvSel < NTL) Then ListDialog := TvSel;
 NeedRedraw := True;
End;

Procedure TView(Const Title: String);
Var R: Integer;
Begin
 R := ListDialog(Title, False);
End;

{ --------------------------------------------------------------------- }
{ Boites Ouvrir et Enregistrer                                          }
{ --------------------------------------------------------------------- }
{ Champ du nom, repertoire courant, liste des repertoires (a gauche),   }
{ liste des fichiers du masque avec leur taille (a droite), case Tous   }
{ les fichiers (*.*), boutons Ouvrir (ou Enregistrer) et Annuler.       }
{ Double clic (ou Entree) sur un repertoire : on y entre ; sur un       }
{ fichier : il est choisi. Un nom avec * ou ? change le masque ; un nom }
{ de repertoire y entre. Plusieurs masques se separent par ';'.         }

Const
 FD_MAXENT = 256;

Var
 FdFr, FdCl, FdEf, FdLbD, FdLbF, FdPath, FdChk : LongInt;
 FdDir, FdMask, FdRes : String;
 FdShowAll, FdClsDone, FdSaving : Boolean;
 FdNDirs, FdNFiles : LongInt;
 FdDirs, FdFiles : Array[0..FD_MAXENT - 1] Of String[64];
 FdSizes : Array[0..FD_MAXENT - 1] Of LongInt;

{ le nom N correspond-il au masque M (* et ?) }
Function FdMatch(N, M: String): Boolean;
Var I, J, SI, SJ: LongInt;
Begin
 N := UpStr(N); M := UpStr(M);
 I := 1; J := 1; SI := 0; SJ := 0;
 While I <= Length(N) Do Begin
  If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
  Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
  Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
  Else Begin FdMatch := False; Exit; End;
 End;
 While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
 FdMatch := J > Length(M);
End;

Function FdMaskOk(N: String): Boolean;
Var M: String; P: Integer;
Begin
 FdMaskOk := True;
 If FdShowAll Or (FdMask = '*.*') Or (FdMask = '*') Then Exit;
 M := FdMask;
 Repeat
  P := Pos(';', M);
  If P > 0 Then Begin
   If FdMatch(N, Copy(M, 1, P - 1)) Then Exit;
   Delete(M, 1, P);
  End
  Else Begin
   If FdMatch(N, M) Then Exit;
   M := '';
  End;
 Until M = '';
 FdMaskOk := False;
End;

{ tri par insertion (ordre alphabetique) : repertoires, puis fichiers
  avec leur taille }
Procedure FdSortLists;
Var I, J, Ts: LongInt; T: String[64];
Begin
 For I := 1 To FdNDirs - 1 Do Begin
  T := FdDirs[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdDirs[J]) > UpStr(T)) Do Begin
   FdDirs[J + 1] := FdDirs[J];
   Dec(J);
  End;
  FdDirs[J + 1] := T;
 End;
 For I := 1 To FdNFiles - 1 Do Begin
  T := FdFiles[I]; Ts := FdSizes[I];
  J := I - 1;
  While (J >= 0) And (UpStr(FdFiles[J]) > UpStr(T)) Do Begin
   FdFiles[J + 1] := FdFiles[J];
   FdSizes[J + 1] := FdSizes[J];
   Dec(J);
  End;
  FdFiles[J + 1] := T;
  FdSizes[J + 1] := Ts;
 End;
End;

Procedure FdFill;
Var SR: SearchRec; N, S, Z: String; K: LongInt;
Begin
 FdNDirs := 0; FdNFiles := 0;
 FindFirst(FdDir + '*.*', AnyFile, SR);
 While DosError = 0 Do Begin
  N := SR.Name;
  If (N <> '.') And (N <> '..') And (N <> '') Then Begin
   If (SR.Attr And Directory) <> 0 Then Begin
    If FdNDirs < FD_MAXENT Then Begin FdDirs[FdNDirs] := N; Inc(FdNDirs); End;
   End
   Else If ((SR.Attr And VolumeID) = 0) And FdMaskOk(N) Then Begin
    If FdNFiles < FD_MAXENT Then Begin
     FdFiles[FdNFiles] := N; FdSizes[FdNFiles] := SR.Size; Inc(FdNFiles);
    End;
   End;
  End;
  FindNext(SR);
 End;
 FdSortLists;
 Dummy := WinSendMsg(FdLbD, LM_DELETEALL, 0, 0);
 Dummy := WinSendMsg(FdLbF, LM_DELETEALL, 0, 0);
 If Length(FdDir) > 3 Then Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
 For K := 0 To FdNDirs - 1 Do
  Dummy := WinSendMsg(FdLbD, LM_INSERTITEM, -1, OsZ('[' + FdDirs[K] + ']'));
 For K := 0 To FdNFiles - 1 Do Begin
  S := FdFiles[K];
  While Length(S) < 13 Do S := S + ' ';
  Str(FdSizes[K]:8, Z);
  Dummy := WinSendMsg(FdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
 End;
 If FdShowAll Then S := '*.*' Else S := FdMask;
 Dummy := WinSetWindowText(FdPath, OsZ(FdDir + S));
End;

Procedure FdEnter(D: String);
Var K: LongInt;
Begin
 If D = '..' Then Begin
  K := Length(FdDir) - 1;
  While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
  If K > 0 Then FdDir := Copy(FdDir, 1, K);
 End Else FdDir := FdDir + D + '\';
 FdFill;
End;

{ choix du nom S : True si la boite est finie (FdRes : nom complet) }
Function FdChoose(S: String): Boolean;
Var SR: SearchRec; K: LongInt;
Begin
 FdChoose := False;
 S := TrimStr(S);
 If S = '' Then Exit;
 If (S[1] = '[') And (S[Length(S)] = ']') Then Begin
  FdEnter(Copy(S, 2, Length(S) - 2)); Exit;
 End;
 If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then Begin
  FdMask := UpStr(S); FdShowAll := False;
  Dummy := WinSendMsg(FdChk, BM_SETCHECK, 0, 0);
  FdFill; Exit;
 End;
 For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
 If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
 If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
 Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
 If S[Length(S)] = '\' Then Begin FdDir := S; FdFill; Exit; End;
 FindFirst(S, Directory, SR);
 If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then Begin
  FdDir := S + '\'; FdFill; Exit;
 End;
 { Enregistrer : un fichier existant n'est remplace qu'apres confirmation }
 If FdSaving And FileOK(S) Then
  If Not ConfirmBox('Enregistrer', 'Le fichier ' + S + ' existe d'#130'j'#133'.|Le remplacer ?') Then Exit;
 FdRes := S;
 FdChoose := True;
End;

Function FdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 FdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 56, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 10, 80, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
    PmText(Hps, Rc[3], 200, 80, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_CONTROL :
   Begin
    If Lo16(Mp1) = ID_FDIRS Then Begin
     I := WinSendMsg(FdLbD, LM_QUERYSELECTION, -1, 0);
     If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then Begin
      If Length(FdDir) > 3 Then Begin
       If I = 0 Then FdEnter('..')
       Else If I - 1 < FdNDirs Then FdEnter(FdDirs[I - 1]);
      End
      Else If I < FdNDirs Then FdEnter(FdDirs[I]);
     End;
    End
    Else If Lo16(Mp1) = ID_FFILES Then Begin
     I := WinSendMsg(FdLbF, LM_QUERYSELECTION, -1, 0);
     If (I >= 0) And (I < FdNFiles) Then Begin
      If Hi16(Mp1) = LN_ENTER Then Begin
       If FdChoose(FdFiles[I]) Then PmDone(1);
      End
      Else If Hi16(Mp1) = LN_SELECT Then
       Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[I]));
     End;
    End
    Else If (Lo16(Mp1) = ID_FALL) And (Hi16(Mp1) = BN_CLICKED) Then Begin
     FdShowAll := WinSendMsg(FdChk, BM_QUERYCHECK, 0, 0) <> 0;
     FdFill;
    End;
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If FdChoose(CtlText(FdEf)) Then PmDone(1);
   End Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    If IsKey(Mp1, Mp2, VK_ENTER) Or IsKey(Mp1, Mp2, VK_NEWLINE) Then Begin
     If FdChoose(CtlText(FdEf)) Then PmDone(1);
     FdProc := 1;
    End Else FdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  FdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ boite commune : Saving = False pour Ouvrir, True pour Enregistrer }
Function FdRun(Const Title: String; Var FileName: String; Const Mask: String;
               Saving: Boolean): Boolean;
Var W, H, K, R: LongInt; Nm, Bt: String;
Begin
 FdRun := False;
 If OsClient = 0 Then Exit;
 If Not FdClsDone Then Begin
  FdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CEMGEMSFD'), LongInt(@FdProc), 0, 0);
 End;
 If FdDir = '' Then Begin
  GetDir(0, FdDir);
  If (FdDir = '') Or (FdDir[Length(FdDir)] <> '\') Then FdDir := FdDir + '\';
 End;
 FdSaving := Saving;
 FdMask := UpStr(Mask);
 If FdMask = '' Then FdMask := '*.*';
 { nom propose : son repertoire devient le repertoire courant de la boite }
 Nm := FileName;
 K := Length(Nm);
 While (K > 0) And (Nm[K] <> '\') And (Nm[K] <> '/') Do Dec(K);
 If K > 0 Then Begin
  FdDir := Copy(Nm, 1, K);
  Nm := Copy(Nm, K + 1, 255);
 End;
 W := 464; H := 318;
 FdFr := PmOpenBox('CEMGEMSFD', Title, W, H, FdCl);
 If FdFr = 0 Then Exit;
 FdEf := WinCreateWindow(FdCl, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   10, H - 50, W - 20, 20, FdCl, HWND_TOP, ID_PEF, 0, 0);
 Dummy := WinSendMsg(FdEf, EM_SETTEXTLIMIT, 250, 0);
 FdPath := WinCreateWindow(FdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
   110, H - 72, W - 120, 16, FdCl, HWND_TOP, ID_FPATH, 0, 0);
 K := CLR_PALEGRAY;
 Dummy := WinSetPresParam(FdPath, 4, 4, LongInt(@K));
 FdLbD := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   10, 70, 180, H - 70 - 98, FdCl, HWND_TOP, ID_FDIRS, 0, 0);
 FdLbF := WinCreateWindow(FdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
   200, 70, W - 210, H - 70 - 98, FdCl, HWND_TOP, ID_FFILES, 0, 0);
 FdChk := WinCreateWindow(FdCl, WC_BUTTON, OsZ('Tous les fichiers (*.*)'),
   WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
   10, 42, 220, 20, FdCl, HWND_TOP, ID_FALL, 0, 0);
 Dummy := WinSetPresParam(FdChk, 4, 4, LongInt(@K));
 FdShowAll := False;
 If Saving Then Bt := 'Enregistrer' Else Bt := 'Ouvrir';
 Dummy := PmButton(FdCl, W - 230, 8, 118, Bt, ID_POK, True);
 Dummy := PmButton(FdCl, W - 104, 8, 96, 'Annuler', ID_PCANCEL, False);
 FdFill;
 If Saving Or (Nm <> '') Then Begin
  Dummy := WinSetWindowText(FdEf, OsZ(Nm));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(Nm) Shl 16, 0);
 End
 Else If FdNFiles > 0 Then Begin
  Dummy := WinSendMsg(FdLbF, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(FdEf, OsZ(FdFiles[0]));
  Dummy := WinSendMsg(FdEf, EM_SETSEL, Length(FdFiles[0]) Shl 16, 0);
 End;
 FdRes := '';
 R := PmModal(FdFr, FdEf, 0);
 NeedRedraw := True;
 If (R = 1) And (FdRes <> '') Then Begin
  FileName := FdRes;
  FdRun := True;
 End;
End;

Function FileOpenDialog(Const Title: String; Var FileName: String;
                        Const InitialMask: String): Boolean;
Begin
 FileOpenDialog := FdRun(Title, FileName, InitialMask, False);
End;

{ l'original demandait le nom par InputString ; ici une vraie boite
  Enregistrer sous (masque tire de l'extension du nom propose) }
Function FileSaveDialog(Const Title: String; Var FileName: String): Boolean;
Var E: String;
Begin
 E := ExtractExt(FileName);
 If E = '' Then E := '.*';
 FileSaveDialog := FdRun(Title, FileName, '*' + E, True);
End;

{ --------------------------------------------------------------------- }
{ Boite de parametres generique                                         }
{ --------------------------------------------------------------------- }
{ OS2-ZERO : la boite dessinee de l'original (une ligne choisie, Entree }
{ pour modifier la valeur dans une boite de saisie : PEdit) devient une }
{ boite de PM : une ligne par parametre avec un champ de saisie (reels, }
{ entiers), une liste deroulante (choix), une case a cocher (oui/non),  }
{ un texte (valeur affichee) ou un titre de groupe (bleu fonce). A OK,  }
{ chaque valeur est verifiee (nombre valide, bornes) comme le faisait   }
{ PEdit ; une valeur refusee laisse la boite ouverte sur le champ.      }
{ Tab et Maj+Tab passent d'un champ a l'autre, Entree vaut OK, Echap    }
{ Annuler. Une valeur que l'on n'a pas retouchee garde toute sa         }
{ precision (le champ ne montre que PDec decimales).                    }

Const
 PD_RH = 21;                     { hauteur d'une ligne }
 PD_FH = 19;                     { hauteur d'un champ }

Var
 PN     : Integer;
 PLabel : Array[0..MAX_ROWS-1] Of String[60];
 PVal   : Array[0..MAX_ROWS-1] Of Real;
 PMin   : Array[0..MAX_ROWS-1] Of Real;
 PMax   : Array[0..MAX_ROWS-1] Of Real;
 PKind  : Array[0..MAX_ROWS-1] Of Byte;   { 0 reel, 1 entier, 2 choix, 3 oui/non, 4 titre, 5 texte }
 PDec   : Array[0..MAX_ROWS-1] Of Byte;
 PEnum  : Array[0..MAX_ROWS-1] Of String[200];
 { boite de PM }
 PdFr, PdCl, PdW, PdH, PdLabW, PdFldX, PdFldW : LongInt;
 PdCtl  : Array[0..MAX_ROWS-1] Of LongInt;
 PdInit : Array[0..MAX_ROWS-1] Of String[40];
 PdNew  : Array[0..MAX_ROWS-1] Of Real;
 PdHint : String;
 PdClsDone : Boolean;

Procedure PReset;
Begin
 PN := 0;
End;

Procedure PAdd(Const L: String; K: Byte; V, Mn, Mx: Real; Dc: Byte; Const E: String);
Begin
 If PN >= MAX_ROWS Then Exit;
 PLabel[PN] := L; PKind[PN] := K; PVal[PN] := V; PMin[PN] := Mn; PMax[PN] := Mx;
 PDec[PN] := Dc; PEnum[PN] := E;
 Inc(PN);
End;

Procedure PAddR(Const L: String; V, Mn, Mx: Real; Dc: Integer);
Begin PAdd(L, 0, V, Mn, Mx, Dc, ''); End;

Procedure PAddI(Const L: String; V, Mn, Mx: LongInt);
Begin PAdd(L, 1, V, Mn, Mx, 0, ''); End;

Procedure PAddE(Const L: String; V: Integer; Const E: String);
Begin PAdd(L, 2, V, 0, 0, 0, E); End;

Procedure PAddB(Const L: String; V: Boolean);
Begin If V Then PAdd(L, 3, 1, 0, 1, 0, '') Else PAdd(L, 3, 0, 0, 1, 0, ''); End;

Procedure PAddH(Const L: String);
Begin PAdd(L, 4, 0, 0, 0, 0, ''); End;

Procedure PAddT(Const L, Txt: String);
Begin PAdd(L, 5, 0, 0, 0, 0, Txt); End;

Function PValStr(I: Integer): String;
Begin
 Case PKind[I] Of
  0: PValStr := RTrim(PVal[I], PDec[I]);
  1: PValStr := IStr(Round(PVal[I]));
  2: PValStr := WordLine(PEnum[I], Round(PVal[I]) + 1);
  3: If PVal[I] > 0.5 Then PValStr := 'Oui' Else PValStr := 'Non';
  5: PValStr := PEnum[I];
 Else PValStr := '';
 End;
End;

Function PBool(I: Integer): Boolean;
Begin PBool := PVal[I] > 0.5; End;

Function PInt(I: Integer): LongInt;
Begin PInt := Round(PVal[I]); End;

{ haut de la ligne I (depuis le haut de la zone client) }
Function PdRowY(I: Integer): LongInt;
Begin
 PdRowY := 6 + I * PD_RH;
End;

{ lit et verifie les valeurs (equivalent de PEdit) ; True si tout est bon }
Function PdValidate: Boolean;
Var I: Integer; S: String; V: Real; K: LongInt;
Begin
 PdValidate := False;
 For I := 0 To PN - 1 Do Begin
  PdNew[I] := PVal[I];
  Case PKind[I] Of
   0, 1: Begin
    S := TrimStr(CtlText(PdCtl[I]));
    If S <> PdInit[I] Then Begin
     If Not ParseReal(S, V) Then Begin
      ShowMessage('Valeur refus'#130'e', PLabel[I] + ' :|ce n''est pas un nombre valide.');
      Dummy := WinSetFocus(HWND_DESKTOP, PdCtl[I]);
      Exit;
     End;
     If (PMax[I] > PMin[I]) And ((V < PMin[I]) Or (V > PMax[I])) Then Begin
      ShowMessage('Valeur refus'#130'e', PLabel[I] + ' :|la valeur doit '#136'tre comprise entre ' +
                  RTrim(PMin[I], 4) + ' et ' + RTrim(PMax[I], 4) + '.');
      Dummy := WinSetFocus(HWND_DESKTOP, PdCtl[I]);
      Exit;
     End;
     If PKind[I] = 1 Then V := Round(V);
     PdNew[I] := V;
    End;
   End;
   2: Begin
    K := WinSendMsg(PdCtl[I], LM_QUERYSELECTION, $FFFF, 0);
    If (K < 0) Or (K >= CountLines(PEnum[I])) Then K := Round(PVal[I]);
    PdNew[I] := K;
   End;
   3: If (WinSendMsg(PdCtl[I], BM_QUERYCHECK, 0, 0) And 1) <> 0 Then PdNew[I] := 1 Else PdNew[I] := 0;
  End;
 End;
 For I := 0 To PN - 1 Do PVal[I] := PdNew[I];
 PdValidate := True;
End;

Function PdProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, I, Y, F, X, Fl, Vk: LongInt; Rc: Array[0..3] Of LongInt;
Begin
 PdProc := 0;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For I := 0 To PN - 1 Do Begin
     Y := PdRowY(I);
     Case PKind[I] Of
      4: Begin
       PmText(Hps, PdH, 12, Y + 2, PLabel[I], CLR_DARKBLUE, CLR_PALEGRAY);
       PmRect(Hps, PdH, 12 + Length(PLabel[I]) * PmChW + 6, Y + 10,
              PdW - 24 - Length(PLabel[I]) * PmChW - 6, 1, CLR_DARKGRAY);
      End;
      0, 1, 2: PmText(Hps, PdH, 12, Y + 2, PLabel[I], CLR_PMBLACK, CLR_PALEGRAY);
      5: Begin
       PmText(Hps, PdH, 12, Y + 2, PLabel[I], CLR_PMBLACK, CLR_PALEGRAY);
       PmText(Hps, PdH, PdFldX + 4, Y + 2, PEnum[I], CLR_DARKBLUE, CLR_PALEGRAY);
      End;
     End;
    End;
    If PdHint <> '' Then
     PmText(Hps, PdH, 12, PdH - 8 - 26 - 4 - PmChH, Copy(PdHint, 1, (PdW - 24) Div PmChW),
            CLR_DARKGRAY, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   If Lo16(Mp1) = ID_POK Then Begin
    If PdValidate Then PmDone(1);
   End
   Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
  WM_CHAR : Begin
    Fl := Lo16(Mp1); Vk := Hi16(Mp2);
    If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
       ((Vk = VK_TAB) Or (Vk = VK_BACKTAB)) Then Begin
     { Tab / Maj+Tab : champ suivant ou precedent }
     F := WinQueryFocus(HWND_DESKTOP);
     X := -1;
     For I := 0 To PN - 1 Do If (PdCtl[I] <> 0) And (PdCtl[I] = F) Then X := I;
     For I := 1 To PN Do Begin
      If (Vk = VK_BACKTAB) Or ((Fl And KC_SHIFT) <> 0) Then Dec(X) Else Inc(X);
      If X < 0 Then X := PN - 1;
      If X >= PN Then X := 0;
      If PdCtl[X] <> 0 Then Begin
       Dummy := WinSetFocus(HWND_DESKTOP, PdCtl[X]);
       Break;
      End;
     End;
     PdProc := 1;
    End
    Else If IsKey(Mp1, Mp2, VK_ENTER) Or IsKey(Mp1, Mp2, VK_NEWLINE) Then Begin
     Dummy := WinPostMsg(H, WM_COMMAND, ID_POK, 0);
     PdProc := 1;
    End
    Else PdProc := PmDlgKey(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(2);
 Else
  PdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Function ParamDialog(Const Title, Hint: String): Boolean;
Var I, J, N, L, Y, St, Focus: LongInt; S: String;
Begin
 ParamDialog := False;
 If (OsClient = 0) Or (PN < 1) Then Exit;
 If Not PdClsDone Then Begin
  PdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CEMGEMSPD'), LongInt(@PdProc), 0, 0);
 End;
 PdHint := Hint;
 { largeurs : libelles, champs (listes deroulantes : le plus long choix) }
 PdLabW := 120; PdFldW := 112;
 For I := 0 To PN - 1 Do Begin
  L := Length(PLabel[I]) * PmChW;
  Case PKind[I] Of
   0, 1: If L + 8 > PdLabW Then PdLabW := L + 8;
   2: Begin
    If L + 8 > PdLabW Then PdLabW := L + 8;
    N := CountLines(PEnum[I]);
    For J := 1 To N Do
     If Length(WordLine(PEnum[I], J)) * PmChW + 30 > PdFldW Then
      PdFldW := Length(WordLine(PEnum[I], J)) * PmChW + 30;
   End;
   5: Begin
    If L + 8 > PdLabW Then PdLabW := L + 8;
    If Length(PEnum[I]) * PmChW + 8 > PdFldW Then PdFldW := Length(PEnum[I]) * PmChW + 8;
   End;
  End;
 End;
 If PdFldW > 300 Then PdFldW := 300;
 PdW := 12 + PdLabW + 8 + PdFldW + 12;
 For I := 0 To PN - 1 Do
  If (PKind[I] = 3) Or (PKind[I] = 4) Then
   If Length(PLabel[I]) * PmChW + 60 > PdW Then PdW := Length(PLabel[I]) * PmChW + 60;
 If Length(Hint) * PmChW + 24 > PdW Then PdW := Length(Hint) * PmChW + 24;
 If Length(Title) * PmChW + 80 > PdW Then PdW := Length(Title) * PmChW + 80;
 If PdW < 360 Then PdW := 360;
 If PdW > 630 Then PdW := 630;
 PdFldX := PdW - 12 - PdFldW;
 PdH := 6 + PN * PD_RH + 8 + 26 + 8;
 If Hint <> '' Then PdH := PdH + PmChH + 4;
 PdFr := PmOpenBox('CEMGEMSPD', Title, PdW, PdH, PdCl);
 If PdFr = 0 Then Exit;
 Focus := 0;
 For I := 0 To PN - 1 Do Begin
  PdCtl[I] := 0; PdInit[I] := '';
  Y := PdH - PdRowY(I) - PD_FH - (PD_RH - PD_FH) Div 2;
  Case PKind[I] Of
   0, 1: Begin
    S := PValStr(I);
    PdInit[I] := S;
    PdCtl[I] := WinCreateWindow(PdCl, WC_ENTRYFIELD, OsZ(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
      PdFldX, Y, PdFldW, PD_FH, PdCl, HWND_TOP, ID_PROW + I, 0, 0);
    Dummy := WinSendMsg(PdCtl[I], EM_SETTEXTLIMIT, 30, 0);
    Dummy := WinSendMsg(PdCtl[I], EM_SETSEL, Length(S) Shl 16, 0);
   End;
   2: Begin
    PdCtl[I] := WinCreateWindow(PdCl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or CBS_DROPDOWNLIST,
      PdFldX, Y, PdFldW, PD_FH + 1, PdCl, HWND_TOP, ID_PROW + I, 0, 0);
    N := CountLines(PEnum[I]);
    For J := 1 To N Do
     Dummy := WinSendMsg(PdCtl[I], LM_INSERTITEM, $FFFF, OsZ(WordLine(PEnum[I], J)));
    Dummy := WinSendMsg(PdCtl[I], LM_SELECTITEM, Round(PVal[I]), 1);
   End;
   3: Begin
    PdCtl[I] := WinCreateWindow(PdCl, WC_BUTTON, OsZ(PLabel[I]), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
      12, Y, PdW - 24, PD_FH + 1, PdCl, HWND_TOP, ID_PROW + I, 0, 0);
    St := CLR_PALEGRAY;
    Dummy := WinSetPresParam(PdCtl[I], 4, 4, LongInt(@St));
    If PVal[I] > 0.5 Then Dummy := WinSendMsg(PdCtl[I], BM_SETCHECK, 1, 0);
   End;
  End;
  If (Focus = 0) And (PdCtl[I] <> 0) Then Focus := PdCtl[I];
 End;
 Dummy := PmButton(PdCl, PdW - 200, 8, 92, 'OK', ID_POK, True);
 Dummy := PmButton(PdCl, PdW - 100, 8, 92, 'Annuler', ID_PCANCEL, False);
 ParamDialog := PmModal(PdFr, Focus, 0) = 1;
 NeedRedraw := True;
End;

{ --------------------------------------------------------------------- }
{ Graphiques : fenetre d'image de PM                                    }
{ --------------------------------------------------------------------- }
{ Le graphique est dessine (couche Graph) dans le coin en haut a gauche }
{ de l'image ; une fenetre de PM a part le montre (GpiDrawBits) avec    }
{ une barre de boutons natifs en bas, ou s'affiche aussi l'information  }
{ sous le pointeur. Pendant ce temps la fenetre principale montre la    }
{ copie de l'image (FbSave), remise en place a la fermeture.            }

Const
 PIC_BAR = 44;                   { barre des boutons }

Var
 PicFr, PicCl, PicW, PicImgH, PicKind, PicBtnX : LongInt;
 PicInfo : String;
 PicClsDone : Boolean;

Procedure PicBegin(W, H: LongInt);
Begin
 If FbSave = Nil Then
  If DosAllocMem(LongInt(@FbSave), SizeOf(TFbArr), $13) <> 0 Then FbSave := Nil;
 If FbSave <> Nil Then Move(Fb, FbSave^, SizeOf(TFbArr));
 PicUp := True;
 PicW := W; PicImgH := H;
 PicInfo := '';
 SetViewPort(0, 0, FbW - 1, FbH - 1, True);
 SetFillStyle(SolidFill, LightGray);
 Bar(0, 0, W - 1, H - 1);
End;

Procedure PicEnd;
Begin
 If FbSave <> Nil Then Move(FbSave^, Fb, SizeOf(TFbArr));
 PicUp := False;
 GTouch(0, 0, FbW - 1, FbH - 1);
 NeedRedraw := True;
End;

Procedure PicInvalidateBar;
Var Rc: Array[0..3] Of LongInt;
Begin
 If PicCl = 0 Then Exit;
 Rc[0] := 0; Rc[1] := 0; Rc[2] := PicW; Rc[3] := PIC_BAR;
 Dummy := WinInvalidateRect(PicCl, LongInt(@Rc), 0);
End;

Function ChHover(MX, MY: Integer): String; Forward;
Procedure SaToggle(Which: Integer); Forward;
Procedure ChartExport; Forward;

Function PicProc(H, Msg, Mp1, Mp2: LongInt): LongInt;
Var Hps, Hc, X, Y, C: LongInt; Rc: Array[0..3] Of LongInt; S: String;
Begin
 PicProc := 0;
 Hc := PicImgH + PIC_BAR;
 Case Msg Of
  WM_PAINT : Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitTo(Hps, Hc, 0, 0, PicW - 1, PicImgH - 1, LongInt(@Fb));
    Rc[0] := 0; Rc[1] := 0; Rc[2] := PicW; Rc[3] := PIC_BAR;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    Rc[0] := 0; Rc[1] := PIC_BAR - 1; Rc[2] := PicW; Rc[3] := PIC_BAR;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
    PmText(Hps, Hc, 10, PicImgH + 14, Copy(PicInfo, 1, (PicBtnX - 20) Div PmChW), CLR_DARKBLUE, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_MOUSEMOVE : Begin
    X := S16(Mp1); Y := Hc - 1 - S16(Mp1 Shr 16);
    If PicKind = 0 Then Begin
     S := ChHover(X, Y);
     If S <> PicInfo Then Begin PicInfo := S; PicInvalidateBar; End;
    End;
    PicProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_BUTTON1DOWN : Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    PicProc := 1;
   End;
  WM_COMMAND :
   Case Lo16(Mp1) Of
    ID_PCANCEL : PmDone(1);
    ID_PEXP : Begin ChartExport; Dummy := WinSetFocus(HWND_DESKTOP, PicCl); End;
    ID_PMASS : Begin SaToggle(0); Dummy := WinSetFocus(HWND_DESKTOP, PicCl); End;
    ID_PAREA : Begin SaToggle(1); Dummy := WinSetFocus(HWND_DESKTOP, PicCl); End;
   End;
  WM_CHAR : Begin
    PicProc := 1;
    If (Lo16(Mp1) And KC_KEYUP) <> 0 Then Exit;
    If IsKey(Mp1, Mp2, VK_ENTER) Or IsKey(Mp1, Mp2, VK_NEWLINE) Or IsKey(Mp1, Mp2, VK_ESC) Then PmDone(1)
    Else If ((Lo16(Mp1) And KC_CHAR) <> 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) = 0) Then Begin
     C := Lo16(Mp2);
     If C = 32 Then PmDone(1)
     Else If (PicKind = 1) And ((C = Ord('m')) Or (C = Ord('M'))) Then SaToggle(0)
     Else If (PicKind = 1) And ((C = Ord('a')) Or (C = Ord('A'))) Then SaToggle(1)
     Else PicProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End
    Else PicProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
   End;
  WM_CLOSE : PmDone(1);
 Else
  PicProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ montre l'image (PicW x PicImgH) dans une boite modale ; Kind 0 :
  graphique (Exporter CSV, Fermer), 1 : aires empilees (Masse/Volume,
  Aires/Contours, Fermer) }
Procedure PicShow(Kind: LongInt; Const Title: String);
Var Hc: LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not PicClsDone Then Begin
  PicClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('CEMGEMSPIC'), LongInt(@PicProc), 0, 0);
 End;
 PicKind := Kind;
 Hc := PicImgH + PIC_BAR;
 PicCl := 0;
 PicFr := PmOpenBox('CEMGEMSPIC', Title, PicW, Hc, PicCl);
 If PicFr = 0 Then Exit;
 If Kind = 0 Then Begin
  PicBtnX := PicW - 8 - 96 - 8 - 132;
  Dummy := PmButton(PicCl, PicBtnX, 9, 132, 'Exporter CSV...', ID_PEXP, False);
  Dummy := PmButton(PicCl, PicW - 8 - 96, 9, 96, 'Fermer', ID_PCANCEL, True);
 End
 Else Begin
  PicBtnX := PicW - 8 - 96 - 8 - 136 - 8 - 124;
  Dummy := PmButton(PicCl, PicBtnX, 9, 124, 'Masse/Volume', ID_PMASS, False);
  Dummy := PmButton(PicCl, PicW - 8 - 96 - 8 - 136, 9, 136, 'Aires/Contours', ID_PAREA, False);
  Dummy := PmButton(PicCl, PicW - 8 - 96, 9, 96, 'Fermer', ID_PCANCEL, True);
 End;
 Dummy := PmModal(PicFr, PicCl, 0);
 PicCl := 0; PicFr := 0;
End;

{ --------------------------------------------------------------------- }
{ Graphiques (courbes)                                                  }
{ --------------------------------------------------------------------- }

Const
 MAXSER = 12;
 MAXPT  = 60;
 SerColors : Array[0..MAXSER-1] Of Byte = (9, 4, 2, 5, 6, 1, 12, 10, 13, 3, 14, 8);
 CH_W = 600;                     { image du graphique }
 CH_H = 378;

Var
 ChNS    : Integer;
 ChN     : Array[0..MAXSER-1] Of Integer;
 ChX, ChY : Array[0..MAXSER-1, 0..MAXPT-1] Of Real;
 ChName  : Array[0..MAXSER-1] Of String[32];
 ChMark  : Array[0..MAXSER-1] Of Boolean;
 ChTitle, ChXL, ChYL : String[64];
 ChLogX  : Boolean;
 ChFixY0 : Boolean;
 ChLogMin : Real;
 { echelles du graphique montre }
 CgPX1, CgPY1, CgPX2, CgPY2 : Integer;
 CgXLo, CgXHi, CgYLo, CgYHi, CgXSt, CgYSt : Real;

Procedure ChartReset(Const T, XL, YL: String; LogX: Boolean);
Var I: Integer;
Begin
 ChNS := 0; ChTitle := T; ChXL := XL; ChYL := YL; ChLogX := LogX;
 ChFixY0 := True;
 If LogX Then ChLogMin := 0.1 Else ChLogMin := 0;
 For I := 0 To MAXSER - 1 Do Begin ChN[I] := 0; ChMark[I] := False; ChName[I] := ''; End;
End;

Function ChartAddSeries(Const Name: String; Mark: Boolean): Integer;
Begin
 If ChNS >= MAXSER Then Begin ChartAddSeries := MAXSER - 1; Exit; End;
 ChName[ChNS] := Name; ChMark[ChNS] := Mark; ChN[ChNS] := 0;
 ChartAddSeries := ChNS;
 Inc(ChNS);
End;

Procedure ChartPoint(S: Integer; X, Y: Real);
Begin
 If (S < 0) Or (S >= MAXSER) Or (ChN[S] >= MAXPT) Then Exit;
 If ChLogX And (X < ChLogMin) Then Exit;
 ChX[S, ChN[S]] := X; ChY[S, ChN[S]] := Y;
 Inc(ChN[S]);
End;

Procedure NiceRange(Lo, Hi: Real; Var NLo, NHi, Step: Real);
Var Raw, Mag, R: Real;
Begin
 If Hi - Lo < 1E-12 Then Begin Hi := Lo + 1; End;
 Raw := (Hi - Lo) / 6;
 { OS2-ZERO : bornes degenerees (exceptions x87 non masquees) }
 If (Raw <= 1E-200) Or (Raw > 1E200) Then Begin
  NLo := Lo; NHi := Lo + 1; Step := 0.2;
  If (Lo > 1E200) Or (Lo < -1E200) Then Begin NLo := 0; NHi := 1; End;
  Exit;
 End;
 Mag := 1;
 While Raw >= 10 * Mag Do Mag := Mag * 10;
 While Raw < Mag Do Mag := Mag / 10;
 R := Raw / Mag;
 If R < 1.5 Then Step := Mag
 Else If R < 3 Then Step := 2 * Mag
 Else If R < 7 Then Step := 5 * Mag
 Else Step := 10 * Mag;
 NLo := Int(Lo / Step) * Step;
 If NLo > Lo + 1E-12 Then NLo := NLo - Step;
 NHi := Int(Hi / Step) * Step;
 If NHi < Hi - 1E-12 Then NHi := NHi + Step;
End;

{ OS2-ZERO : coordonnee bornee avant Round (debordement non masque) }
Function ClampPix(V: Real): Integer;
Begin
 If V > 30000 Then V := 30000;
 If V < -30000 Then V := -30000;
 ClampPix := Round(V);
End;

Function SXp(V: Real): Integer;
Begin
 If ChLogX Then Begin
  If V <= 0 Then V := CgXLo;
  SXp := CgPX1 + ClampPix((Ln(V) - Ln(CgXLo)) / (Ln(CgXHi) - Ln(CgXLo)) * (CgPX2 - CgPX1));
 End
 Else SXp := CgPX1 + ClampPix((V - CgXLo) / (CgXHi - CgXLo) * (CgPX2 - CgPX1));
End;

Function SYp(V: Real): Integer;
Begin
 SYp := CgPY2 - ClampPix((V - CgYLo) / (CgYHi - CgYLo) * (CgPY2 - CgPY1));
End;

Procedure ChartExport;
Var F: Text; FN: String; S, I: Integer;
Begin
 FN := 'GRAPHE.CSV';
 If Not FileSaveDialog('Exporter le graphique (CSV)', FN) Then Exit;
 If FN = '' Then Exit;
 {$I-}
 Assign(F, FN); Rewrite(F);
 {$I+}
 If IOResult <> 0 Then Begin ShowMessage('Erreur', 'Impossible d'''#130'crire ' + FN); Exit; End;
 WriteLn(F, ChTitle);
 For S := 0 To ChNS - 1 Do Begin
  WriteLn(F, ChName[S]);
  WriteLn(F, ChXL, ';', ChYL);
  For I := 0 To ChN[S] - 1 Do WriteLn(F, ChX[S, I]:0:6, ';', ChY[S, I]:0:6);
 End;
 Close(F);
 PicInfo := 'Graphique export'#130' : ' + FN;
 PicInvalidateBar;
End;

{ dessin du graphique dans l'image (0..CH_W-1, 0..CH_H-1) }
Procedure ChDraw;
Var
 S, I, XP, YP, XP0, YP0 : Integer;
 V, XMin, XMax, YMin, YMax : Real;
 Any : Boolean;
Begin
 CgPX1 := 62; CgPX2 := CH_W - 18; CgPY1 := 24; CgPY2 := CH_H - 82;
 { bornes }
 Any := False; XMin := 1E30; XMax := -1E30; YMin := 1E30; YMax := -1E30;
 For S := 0 To ChNS - 1 Do
  For I := 0 To ChN[S] - 1 Do Begin
   Any := True;
   If ChLogX And (ChX[S, I] <= 0) Then Continue;
   If ChX[S, I] < XMin Then XMin := ChX[S, I];
   If ChX[S, I] > XMax Then XMax := ChX[S, I];
   If ChY[S, I] < YMin Then YMin := ChY[S, I];
   If ChY[S, I] > YMax Then YMax := ChY[S, I];
  End;
 If Not Any Then Begin XMin := 0; XMax := 1; YMin := 0; YMax := 1; End;
 If ChFixY0 And (YMin > 0) Then YMin := 0;
 If YMax <= YMin Then YMax := YMin + 1;
 NiceRange(YMin, YMax, CgYLo, CgYHi, CgYSt);
 If ChLogX Then Begin
  { OS2-ZERO : axe logarithmique sans valeur positive }
  If (XMin <= 0) Or (XMin > 1E200) Then XMin := 1;
  If XMax < XMin Then XMax := XMin;
  CgXLo := 1; While CgXLo > XMin Do CgXLo := CgXLo / 10;
  While CgXLo * 10 <= XMin Do CgXLo := CgXLo * 10;
  CgXHi := CgXLo;
  While CgXHi < XMax Do CgXHi := CgXHi * 10;
  If CgXHi <= CgXLo Then CgXHi := CgXLo * 10;
  CgXSt := 10;
 End
 Else Begin
  If XMax <= XMin Then XMax := XMin + 1;
  NiceRange(XMin, XMax, CgXLo, CgXHi, CgXSt);
 End;
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetFillStyle(SolidFill, White);
 Bar(CgPX1, CgPY1, CgPX2, CgPY2);
 { grille et graduations }
 SetColor(Black);
 V := CgYLo;
 While V <= CgYHi + CgYSt * 0.001 Do Begin
  YP := SYp(V);
  SetColor(LightGray); Line(CgPX1, YP, CgPX2, YP);
  SetColor(Black); Line(CgPX1 - 3, YP, CgPX1, YP);
  OutTextXY(CgPX1 - 6 - 8 * Length(RTrim(V, 3)), YP - 3, RTrim(V, 3));
  V := V + CgYSt;
 End;
 If ChLogX Then Begin
  V := CgXLo;
  While V <= CgXHi * 1.001 Do Begin
   XP := SXp(V);
   SetColor(LightGray); Line(XP, CgPY1, XP, CgPY2);
   SetColor(Black); Line(XP, CgPY2, XP, CgPY2 + 3);
   OutTextXY(XP - 4 * Length(RTrim(V, 3)), CgPY2 + 6, RTrim(V, 3));
   V := V * 10;
  End;
 End
 Else Begin
  V := CgXLo;
  While V <= CgXHi + CgXSt * 0.001 Do Begin
   XP := SXp(V);
   SetColor(LightGray); Line(XP, CgPY1, XP, CgPY2);
   SetColor(Black); Line(XP, CgPY2, XP, CgPY2 + 3);
   OutTextXY(XP - 4 * Length(RTrim(V, 3)), CgPY2 + 6, RTrim(V, 3));
   V := V + CgXSt;
  End;
 End;
 SetColor(Black);
 Rectangle(CgPX1, CgPY1, CgPX2, CgPY2);
 OutTextXY((CgPX1 + CgPX2) Div 2 - 4 * Length(ChXL), CgPY2 + 20, ChXL);
 OutTextXY(CgPX1 - 54, CgPY1 - 14, ChYL);
 { courbes }
 SetViewPort(CgPX1 + 1, CgPY1 + 1, CgPX2 - 1, CgPY2 - 1, True);
 XP0 := 0; YP0 := 0;
 For S := 0 To ChNS - 1 Do Begin
  SetColor(SerColors[S]);
  For I := 0 To ChN[S] - 1 Do Begin
   XP := SXp(ChX[S, I]) - CgPX1 - 1; YP := SYp(ChY[S, I]) - CgPY1 - 1;
   If ChMark[S] Then Begin
    Rectangle(XP - 2, YP - 2, XP + 2, YP + 2);
   End
   Else If I > 0 Then
    Line(XP0, YP0, XP, YP);
   XP0 := XP; YP0 := YP;
  End;
 End;
 SetViewPort(0, 0, FbW - 1, FbH - 1, True);
 { legende }
 For S := 0 To ChNS - 1 Do Begin
  SetFillStyle(SolidFill, SerColors[S]);
  Bar(14 + (S Mod 3) * 196, CgPY2 + 32 + (S Div 3) * 12, 26 + (S Mod 3) * 196, CgPY2 + 38 + (S Div 3) * 12);
  SetColor(Black);
  OutTextXY(32 + (S Mod 3) * 196, CgPY2 + 32 + (S Div 3) * 12, Copy(ChName[S], 1, 21));
 End;
End;

{ point le plus proche du pointeur (moins de 30 points) }
Function ChHover(MX, MY: Integer): String;
Var S, I, BS, BI: Integer; BestD, D: Real;
Begin
 ChHover := '';
 If Not PtInRect(MX, MY, CgPX1, CgPY1, CgPX2, CgPY2) Then Exit;
 BestD := 1E30; BS := -1; BI := -1;
 For S := 0 To ChNS - 1 Do
  For I := 0 To ChN[S] - 1 Do Begin
   D := Sqr(1.0 * (SXp(ChX[S, I]) - MX)) + Sqr(1.0 * (SYp(ChY[S, I]) - MY));
   If D < BestD Then Begin BestD := D; BS := S; BI := I; End;
  End;
 If (BS >= 0) And (BestD < 900) Then
  ChHover := ChName[BS] + ' : ' + RTrim(ChX[BS, BI], 4) + ' ; ' + RTrim(ChY[BS, BI], 4);
End;

Procedure ChartDialog;
Begin
 PicBegin(CH_W, CH_H);
 ChDraw;
 PicShow(0, ChTitle);
 PicEnd;
End;

{ --------------------------------------------------------------------- }
{ Noms, classes et couleurs des phases                                   }
{ --------------------------------------------------------------------- }

Const
 NIT = 30;                 { phases (20) + non reagis (10) }
 ClsCol : Array[0..11] Of Byte = (10, 12, 9, 3, 5, 6, 15, 14, 13, 8, 7, 1);
 UnrNames : Array[0..9] Of String[16] = (
  'Alite nr', 'Belite nr', 'Aluminate nr', 'Ferrite nr', 'Cendres nr',
  'Laitier nr', 'Fumee nr', 'Calcaire nr', 'Argile cal. nr', 'Autres inertes');

 VX0 = 214;
 VY0 = 28;                 { OS2-ZERO : barre de menus de PM hors de l'image }
 VX1 = 635;
 VY1 = 264;
 LPX = 4;
 LPW = 204;

 TB_FORM = 1;  TB_CEM = 2;   TB_EQ = 3;    TB_HYD = 4;   TB_MIX = 5;
 TB_LEA = 6;   TB_CARB = 7;  TB_SALT = 8;  TB_PHA = 10;  TB_SOL = 11;
 TB_AREA = 9; TB_GRA = 12;  TB_UNIT = 13; TB_PREV = 14; TB_NEXT = 15; TB_HELP = 16;
 MAX_TB = 18;

Var
 MassMode  : Boolean;               { empilement en masse (True) ou volume }
 NTB       : Integer;
 TBId      : Array[0..MAX_TB-1] Of Integer;
 TBX1, TBX2 : Array[0..MAX_TB-1] Of Integer;
 TBCap     : Array[0..MAX_TB-1] Of String[6];
 TBHint    : Array[0..MAX_TB-1] Of String[60];
 ProcSel   : Integer;               { dernier processus lance }
 StackX0, StackX1, StackY0, StackY1 : Integer;
 NBar      : Integer;

Function ItemName(I: Integer): String;
Begin
 If I < NPHASES Then ItemName := PhName[I]
 Else ItemName := UnrNames[I - NPHASES];
End;

Function ItemClass(I: Integer): Integer;
Begin
 If I < NPHASES Then ItemClass := PhCls[I]
 Else If I < NPHASES + 4 Then ItemClass := 9
 Else If I < NPHASES + 9 Then ItemClass := 10
 Else ItemClass := 9;
End;

{ valeur d'un element (masse ou volume) a l'etape St }
Function ItemVal(St, I: Integer; Mass: Boolean): Real;
Begin
 If Res = Nil Then Begin ItemVal := 0; Exit; End;
 If I < NPHASES Then Begin
  If Mass Then ItemVal := Res^[St][RI_M + I] Else ItemVal := Res^[St][RI_V + I];
 End
 Else Begin
  If Mass Then ItemVal := Res^[St][RI_UM + I - NPHASES]
  Else ItemVal := Res^[St][RI_UV + I - NPHASES];
 End;
End;

{ --------------------------------------------------------------------- }
{ Barre d'outils                                                         }
{ --------------------------------------------------------------------- }

Procedure AddTB(Id: Integer; Const Cap, Hint: String; Var X: Integer);
Var W: Integer;
Begin
 W := 8 * Length(Cap) + 8;
 If W < 22 Then W := 22;
 TBId[NTB] := Id; TBCap[NTB] := Cap; TBHint[NTB] := Hint;
 TBX1[NTB] := X; TBX2[NTB] := X + W - 1;
 X := X + W + 1;
 Inc(NTB);
End;

Procedure InitToolbar;
Var X: Integer;
Begin
 NTB := 0; X := 3;
 AddTB(TB_FORM, 'Form.', 'Formulation : eau/liant, temp'#130'rature, '#131'ge, ajouts', X);
 AddTB(TB_CEM, 'Cim.', 'Composition du ciment', X);
 X := X + 5;
 AddTB(TB_EQ, 'Equil', 'Equilibre thermodynamique '#133' l'''#131'ge donn'#130, X);
 AddTB(TB_HYD, 'Hydr', 'Hydratation : equilibre en fonction du temps', X);
 AddTB(TB_MIX, 'M'#130'l', 'M'#130'lange : balayage de la recette', X);
 AddTB(TB_LEA, 'Lix', 'Lixiviation par de l''eau pure', X);
 AddTB(TB_CARB, 'Carb', 'Carbonatation (ajout de CO2)', X);
 AddTB(TB_SALT, 'Sels', 'P'#130'n'#130'tration de sels (solution externe)', X);
 X := X + 5;
 AddTB(TB_AREA, 'Aires', 'Aires empil'#130'es des phases (F8)', X);
 AddTB(TB_PHA, 'Phas', 'Assemblage de phases de l'''#130'tape courante', X);
 AddTB(TB_SOL, 'Soln', 'Solution interstitielle de l'''#130'tape courante', X);
 AddTB(TB_GRA, 'Graph', 'Graphiques des r'#130'sultats', X);
 AddTB(TB_UNIT, 'g/cm3', 'Empilement en masse ou en volume', X);
 X := X + 5;
 AddTB(TB_PREV, '<', 'Etape pr'#130'c'#130'dente (fl'#138'che gauche)', X);
 AddTB(TB_NEXT, '>', 'Etape suivante (fl'#138'che droite)', X);
 AddTB(TB_HELP, '?', 'Aide', X);
End;

Function ToolbarHit(MX, MY: Integer): Integer;
Var I: Integer;
Begin
 ToolbarHit := -1;
 If (MY < MENUBAR_H) Or (MY >= MENUBAR_H + TOOLBAR_H) Then Exit;
 For I := 0 To NTB - 1 Do
  If (MX >= TBX1[I]) And (MX <= TBX2[I]) Then Begin ToolbarHit := I; Exit; End;
End;

Function TBEnabled(Id: Integer): Boolean;
Begin
 Case Id Of
  TB_AREA, TB_PHA, TB_SOL, TB_GRA, TB_UNIT, TB_PREV, TB_NEXT: TBEnabled := NRes > 0;
 Else TBEnabled := True;
 End;
End;

Procedure DrawToolbar;
Var I, Y1, Y2: Integer; Pr: Boolean;
Begin
 Y1 := MENUBAR_H; Y2 := MENUBAR_H + TOOLBAR_H - 1;
 SetFillStyle(SolidFill, LightGray);
 Bar(0, Y1, ScreenWidth - 1, Y2);
 SetColor(DarkGray);
 Line(0, Y2, ScreenWidth - 1, Y2);
 SetTextStyle(DefaultFont, HorizDir, 1);
 For I := 0 To NTB - 1 Do Begin
  Pr := (TBId[I] = TB_UNIT) And Not MassMode;
  If Pr Then SetFillStyle(SolidFill, LightCyan) Else SetFillStyle(SolidFill, LightGray);
  Bar(TBX1[I], Y1 + 2, TBX2[I], Y2 - 2);
  Bevel(TBX1[I], Y1 + 2, TBX2[I], Y2 - 2, Pr);
  If TBEnabled(TBId[I]) Then SetColor(Black) Else SetColor(DarkGray);
  OutTextXY(TBX1[I] + 4, Y1 + 8, TBCap[I]);
 End;
End;

{ --------------------------------------------------------------------- }
{ Graphique principal : assemblage de phases empile                       }
{ --------------------------------------------------------------------- }

Function ProcName(K: Integer): String;
Begin
 Case K Of
  PR_EQ: ProcName := 'Equilibre';
  PR_HYD: ProcName := 'Hydratation';
  PR_MIX: ProcName := 'M'#130'lange';
  PR_LEACH: ProcName := 'Lixiviation';
  PR_CARB: ProcName := 'Carbonatation';
  PR_SALT: ProcName := 'Sels';
 Else ProcName := '';
 End;
End;

{ l'eau libre n'est pas tracee quand la solution est renouvelee a chaque pas }
Function WaterShown: Boolean;
Begin
 WaterShown := (ResKind <> PR_LEACH) And (ResKind <> PR_SALT);
End;

Function BarX(I: Integer): Integer;
Begin
 If NBar <= 1 Then BarX := StackX0
 Else BarX := StackX0 + (I * (StackX1 - StackX0 + 1)) Div NBar;
End;

Procedure DrawStack;
Var
 I, K, C, X1, X2, Y, YA, YB: Integer; Tot, Mx, YLo, YHi, YSt, Acc: Real;
 Cl : Array[0..11] Of Real;
 S, Lab: String;

 Function YP(Vv: Real): Integer;
 Begin
  YP := StackY1 - Round((Vv - YLo) / (YHi - YLo) * (StackY1 - StackY0));
 End;

Begin
 SetFillStyle(SolidFill, White);
 Bar(VX0, VY0, VX1, VY1);
 Bevel(VX0 - 1, VY0 - 1, VX1 + 1, VY1 + 1, True);
 SetTextStyle(DefaultFont, HorizDir, 1);
 If NRes < 1 Then Begin
  SetColor(Blue);
  OutTextXY(VX0 + 14, VY0 + 14, 'CEMGEMS - mod'#130'lisation thermodynamique');
  OutTextXY(VX0 + 14, VY0 + 26, 'des mat'#130'riaux cimentaires (clone)');
  SetColor(DarkGray);
  Line(VX0 + 14, VY0 + 40, VX1 - 14, VY0 + 40);
  SetColor(Black);
  OutTextXY(VX0 + 14, VY0 + 54, 'Marche '#133' suivre :');
  OutTextXY(VX0 + 14, VY0 + 70, ' 1. Recette > Formulation, Ciment, Ajouts');
  OutTextXY(VX0 + 14, VY0 + 82, ' 2. Processus > Hydratation (F6) ou Equilibre');
  OutTextXY(VX0 + 14, VY0 + 94, '    (F5), Lixiviation, Carbonatation, Sels');
  OutTextXY(VX0 + 14, VY0 + 106, ' 3. R'#130'sultats > Phases, Solution, Graphiques');
  SetColor(DarkGray);
  OutTextXY(VX0 + 14, VY0 + 130, 'Raccourcis :');
  OutTextXY(VX0 + 14, VY0 + 142, ' F2 formulation  F5 '#130'quilibre  F6 hydratation');
  OutTextXY(VX0 + 14, VY0 + 154, ' F3 phases  F4 solution  F7 graphiques');
  OutTextXY(VX0 + 14, VY0 + 166, ' Gauche/Droite  '#130'tape pr'#130'c'#130'dente / suivante');
  OutTextXY(VX0 + 14, VY0 + 178, ' F10 menus   F1 aide   Alt+X quitter');
  SetColor(Blue);
  OutTextXY(VX0 + 14, VY1 - 22, 'Moteur : minimisation de l'''#130'nergie libre de');
  OutTextXY(VX0 + 14, VY1 - 12, 'Gibbs (points int'#130'rieurs), base type Cemdata18');
  Exit;
 End;
 NBar := NRes;
 StackX0 := VX0 + 50; StackX1 := VX1 - 8;
 StackY0 := VY0 + 22; StackY1 := VY1 - 28;
 { hauteurs }
 Mx := 0;
 For I := 0 To NRes - 1 Do Begin
  Tot := 0;
  For K := 0 To NIT - 1 Do Tot := Tot + ItemVal(I, K, MassMode);
  If WaterShown Then Begin
   If MassMode Then Tot := Tot + Res^[I][RI_WF] Else Tot := Tot + Res^[I][RI_VW];
  End;
  If Tot > Mx Then Mx := Tot;
 End;
 If Mx <= 0 Then Mx := 1;
 NiceRange(0, Mx, YLo, YHi, YSt);
 If YHi <= YLo Then YHi := YLo + 1;
 SetColor(Black);
 If MassMode Then Lab := 'g / 100 g' Else Lab := 'cm3 / 100 g';
 OutTextXY(VX0 + 6, VY0 + 5, Copy(ResTitle, 1, 36) + ' - ' + Lab);
 { echelle verticale }
 Acc := YLo;
 While Acc <= YHi + YSt * 0.001 Do Begin
  Y := YP(Acc);
  SetColor(LightGray); Line(StackX0, Y, StackX1, Y);
  SetColor(Black); Line(StackX0 - 3, Y, StackX0, Y);
  S := RTrim(Acc, 2);
  OutTextXY(StackX0 - 6 - 8 * Length(S), Y - 3, S);
  Acc := Acc + YSt;
 End;
 { barres }
 For I := 0 To NRes - 1 Do Begin
  X1 := BarX(I);
  If NBar <= 1 Then X2 := StackX1 Else X2 := BarX(I + 1) - 2;
  If X2 < X1 Then X2 := X1;
  For C := 0 To 11 Do Cl[C] := 0;
  For K := 0 To NIT - 1 Do Cl[ItemClass(K)] := Cl[ItemClass(K)] + ItemVal(I, K, MassMode);
  If Not WaterShown Then Cl[11] := 0
  Else If MassMode Then Cl[11] := Res^[I][RI_WF] Else Cl[11] := Res^[I][RI_VW];
  Acc := 0;
  For C := 0 To 11 Do Begin
   If Cl[C] > 0 Then Begin
    YA := YP(Acc + Cl[C]); YB := YP(Acc);
    If YB - YA >= 1 Then Begin
     SetFillStyle(SolidFill, ClsCol[C]);
     Bar(X1, YA, X2, YB - 1);
    End;
    Acc := Acc + Cl[C];
   End;
  End;
  If I = CurStep Then Begin
   SetColor(Black);
   Rectangle(X1 - 1, YP(Acc) - 1, X2 + 1, StackY1 + 1);
   SetColor(Red);
   Line(X1, StackY1 + 5, X2, StackY1 + 5);
  End;
 End;
 SetColor(Black);
 Rectangle(StackX0, StackY0, StackX1, StackY1);
 { echelle horizontale }
 S := RTrim(ResX[0], 3);
 OutTextXY(StackX0, StackY1 + 8, S);
 If NRes > 2 Then Begin
  S := RTrim(ResX[NRes Div 2], 3);
  OutTextXY((StackX0 + StackX1) Div 2 - 4 * Length(S), StackY1 + 8, S);
 End;
 If NRes > 1 Then Begin
  S := RTrim(ResX[NRes - 1], 3);
  OutTextXY(StackX1 - 8 * Length(S), StackY1 + 8, S);
 End;
 SetColor(Blue);
 S := Copy(ResXLab, 1, 30);
 OutTextXY((StackX0 + StackX1) Div 2 - 4 * Length(S), StackY1 + 18, S);
End;

{ --------------------------------------------------------------------- }
{ Panneau de gauche : recette et solution interstitielle                 }
{ --------------------------------------------------------------------- }

Procedure DrawLeftPanel;
Var Y, I: Integer; Cp: Real; Row: ^TRow;

 Procedure PLn(Const A, B: String);
 Begin
  SetColor(DarkGray); OutTextXY(LPX + 6, Y, A);
  SetColor(Black); OutTextXY(LPX + 6 + 8 * 12, Y, Copy(B, 1, 12));
  Y := Y + 10;
 End;

 Procedure Title(Const T: String);
 Begin
  SetFillStyle(SolidFill, Blue);
  Bar(LPX, Y, LPX + LPW - 2, Y + 11);
  SetColor(White);
  OutTextXY(LPX + 4, Y + 2, T);
  Y := Y + 15;
 End;

Begin
 SetFillStyle(SolidFill, White);
 Bar(LPX, VY0, LPX + LPW - 2, ScreenHeight - STATUS_H - 8);
 Bevel(LPX - 1, VY0 - 1, LPX + LPW - 1, ScreenHeight - STATUS_H - 7, True);
 SetTextStyle(DefaultFont, HorizDir, 1);
 Y := VY0;
 Title('Recette');
 PLn('Ciment', Copy(Cem.Name, 1, 12));
 Cp := CementFrac;
 PLn('  part', RStr(Cp, 1) + ' %');
 For I := 0 To NSC - 1 Do
  If SFrac[I] > 0 Then PLn(Copy(SCNames[I], 1, 10), RStr(SFrac[I], 1) + ' %');
 PLn('Eau/liant', RStr(WB, 3));
 PLn('Temp'#130'rature', RStr(TempC, 1) + ' C');
 PLn('Age', RTrim(AgeD, 1) + ' j');
 Y := Y + 3;
 Title('Processus');
 If NRes > 0 Then Begin
  PLn('Type', ProcName(ResKind));
  PLn('Etapes', IStr(NRes));
  If CurStep >= NRes Then CurStep := NRes - 1;
  PLn('Etape', IStr(CurStep + 1) + ' / ' + IStr(NRes));
  PLn('x', RTrim(ResX[CurStep], 3));
  If ResStat[CurStep] = 1 Then PLn('Etat', 'approche')
  Else If ResStat[CurStep] = 2 Then PLn('Etat', 'eau '#130'puis'#130'e')
  Else If ResStat[CurStep] = 3 Then PLn('Etat', 'eau limite')
  Else PLn('Etat', 'converg'#130);
  Y := Y + 3;
  Title('Solution interstitielle');
  Row := @Res^[CurStep];
  PLn('pH', RStr(Row^[RI_PH], 2));
  PLn('Force ion.', RStr(Row^[RI_ION], 3) + ' M');
  PLn('Eau libre', RStr(Row^[RI_WF], 1) + ' g');
  PLn('Porosit'#130, RStr(Row^[RI_POR], 1) + ' %');
  PLn('Conduct.', RStr(Row^[RI_COND], 2) + ' S/m');
  PLn('Ca (mM)', RStr(Row^[RI_EL + 0], 2));
  PLn('Si (mM)', RStr(Row^[RI_EL + 1], 3));
  PLn('Al (mM)', RStr(Row^[RI_EL + 2], 3));
  PLn('S (mM)', RStr(Row^[RI_EL + 4], 2));
  PLn('K (mM)', RStr(Row^[RI_EL + 5], 1));
  PLn('Na (mM)', RStr(Row^[RI_EL + 6], 1));
  PLn('C (mM)', RStr(Row^[RI_EL + 8], 3));
  PLn('Cl (mM)', RStr(Row^[RI_EL + 9], 1));
  If Row^[RI_CS] > 0 Then PLn('Ca/Si CSH', RStr(Row^[RI_CS], 2));
  If ResKind = PR_HYD Then PLn('Chaleur', RStr(Row^[RI_HEAT], 0) + ' J/g');
 End
 Else Begin
  SetColor(DarkGray);
  OutTextXY(LPX + 6, Y, 'Aucun r'#130'sultat.'); Y := Y + 10;
  OutTextXY(LPX + 6, Y, 'Lancer un processus.');
 End;
End;

{ --------------------------------------------------------------------- }
{ Liste des phases de l'etape courante                                   }
{ --------------------------------------------------------------------- }

Procedure DrawPhaseList;
Var X0, Y0, K, C, N, Col, Row: Integer; V: Real; S: String;
Begin
 X0 := VX0; Y0 := VY1 + 6;
 SetFillStyle(SolidFill, White);
 Bar(VX0, Y0, VX1, ScreenHeight - STATUS_H - 8);
 Bevel(VX0 - 1, Y0 - 1, VX1 + 1, ScreenHeight - STATUS_H - 7, True);
 SetFillStyle(SolidFill, Blue);
 Bar(VX0, Y0, VX1, Y0 + 11);
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetColor(White);
 If NRes < 1 Then Begin
  OutTextXY(VX0 + 4, Y0 + 2, 'Assemblage de phases');
  Exit;
 End;
 If MassMode Then S := 'g/100 g liant' Else S := 'cm3/100 g liant';
 OutTextXY(VX0 + 4, Y0 + 2, 'Assemblage de phases (' + S + ') - '#130'tape ' + IStr(CurStep + 1));
 N := 0;
 For K := 0 To NIT - 1 Do Begin
  V := ItemVal(CurStep, K, MassMode);
  If V >= 0.005 Then Begin
   Col := N Div 12; Row := N Mod 12;  { OS2-ZERO : 12 lignes (image de 431 points) }
   If Col < 2 Then Begin
    C := ItemClass(K);
    SetFillStyle(SolidFill, ClsCol[C]);
    Bar(X0 + 4 + Col * 210, Y0 + 15 + Row * 10, X0 + 12 + Col * 210, Y0 + 22 + Row * 10);
    SetColor(Black);
    Rectangle(X0 + 4 + Col * 210, Y0 + 15 + Row * 10, X0 + 12 + Col * 210, Y0 + 22 + Row * 10);
    OutTextXY(X0 + 16 + Col * 210, Y0 + 15 + Row * 10, PadR(ItemName(K), 16));
    OutTextXY(X0 + 16 + Col * 210 + 8 * 16, Y0 + 15 + Row * 10, PadL(RStr(V, 2), 7));
   End;
   Inc(N);
  End;
 End;
End;

{ --------------------------------------------------------------------- }
{ Barre d'etat                                                           }
{ --------------------------------------------------------------------- }

Procedure DrawStatusBar;
Var Y, W, MaxC: Integer; S, PN: String;
Begin
 Y := ScreenHeight - STATUS_H;
 SetFillStyle(SolidFill, LightGray);
 Bar(0, Y, ScreenWidth - 1, ScreenHeight - 1);
 SetColor(DarkGray);
 Line(0, Y, ScreenWidth - 1, Y);
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetColor(Black);
 PN := BaseName(ProjName);
 If PN = '' Then PN := '(sans nom)';
 If Modified Then PN := PN + ' *';
 S := StatusMsg;
 If ProgPct >= 0 Then MaxC := (ScreenWidth - 170) Div 8
 Else MaxC := (ScreenWidth - 8 * Length(PN) - 24) Div 8;
 OutTextXY(6, Y + 5, Copy(S, 1, MaxC));
 If ProgPct >= 0 Then Begin
  W := 150;
  SetFillStyle(SolidFill, White);
  Bar(ScreenWidth - W - 8, Y + 4, ScreenWidth - 8, Y + STATUS_H - 4);
  SetFillStyle(SolidFill, Blue);
  If ProgPct > 100 Then ProgPct := 100;
  Bar(ScreenWidth - W - 8, Y + 4, ScreenWidth - W - 8 + (W * ProgPct) Div 100, Y + STATUS_H - 4);
  SetColor(Black);
  Rectangle(ScreenWidth - W - 8, Y + 4, ScreenWidth - 8, Y + STATUS_H - 4);
 End
 Else Begin
  SetColor(Blue);
  OutTextXY(ScreenWidth - 8 * Length(PN) - 8, Y + 5, PN);
 End;
End;

{ OS2-ZERO : pendant un calcul, ShowProgress rend la main a PM (Yield :
  le bureau reste utilisable), lit les touches recues (Echap interrompt
  le calcul, les autres sont ignorees comme dans l'original) et montre
  l'avancement dans la barre d'etat. }
Procedure ShowProgress(Const Msg: String; Pct: Integer);
Var K: Char; T: LongInt;
Begin
 If BatchMode Then Exit;
 Yield;
 While (KeyH <> KeyT) Or (PendScan >= 0) Do Begin
  K := ReadKey;
  If K = #27 Then UserAbort := True;
 End;
 T := NowMs;
 If (Pct < 100) And (Abs(T - LastShowT) < 60) Then Exit;
 LastShowT := T;
 StatusMsg := Msg;
 ProgPct := Pct;
 HideMouseCursor;
 DrawStatusBar;
 ShowMouseCursor;
 FlushScreen;
End;

{ OS2-ZERO : la barre de menus et ses menus deroulants sont ceux de PM
  (plus de DrawMenuBar ni de DrawMenuPopup) ; le titre de la fenetre
  porte le nom de la recette. }
Procedure RedrawAll;
Var T: String;
Begin
 HideMouseCursor;
 SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
 SetFillStyle(SolidFill, LightGray);
 Bar(0, MENUBAR_H + TOOLBAR_H, ScreenWidth - 1, ScreenHeight - 1);
 DrawLeftPanel;
 DrawStack;
 DrawPhaseList;
 DrawToolbar;
 DrawStatusBar;
 ShowMouseCursor;
 If ProjName = '' Then T := 'CEMGEMS - Mod'#130'lisation thermodynamique des ciments'
 Else T := 'CEMGEMS - ' + BaseName(ProjName);
 SetTitle(T);
 FlushScreen;
 NeedRedraw := False;
End;

{ --------------------------------------------------------------------- }
{ Dialogues : recette                                                    }
{ --------------------------------------------------------------------- }

Procedure CementDialog;
Var I, Sel: Integer; Sum: Real; Done: Boolean;
Begin
 Done := False;
 While Not Done Do Begin
  Sum := 0;
  For I := 0 To NCP - 1 Do Sum := Sum + Cem.P[I];
  PReset;
  PAddE('Mod'#138'le de la biblioth'#138'que', 0, '(valeurs actuelles)|CEM I 42.5 N (type)|CEM I 52.5 R|' +
        'CEM I 42.5 HS (C3A bas)|Ciment blanc|CEM I 42.5 R alcalin');
  PAddH('Composition (% massique)');
  For I := 0 To NCP - 1 Do PAddR(CPNames[I], Cem.P[I], 0, 100, 2);
  PAddT('Somme (reste = inerte)', RStr(Sum, 2) + ' %');
  If Not ParamDialog('Recette : ciment - ' + Cem.Name, 'Choisir un mod'#138'le puis OK pour le charger') Then Exit;
  Sel := PInt(0);
  If Sel > 0 Then Begin
   DefaultCement(Sel - 1);
   StatusMsg := 'Ciment charg'#130' : ' + Cem.Name;
   Modified := True; KinValid := False;
  End
  Else Begin
   Sum := 0;
   For I := 0 To NCP - 1 Do Begin Cem.P[I] := PVal[2 + I]; Sum := Sum + Cem.P[I]; End;
   If Sum > 100 Then
    For I := 0 To NCP - 1 Do Cem.P[I] := Cem.P[I] * 100 / Sum;
   Cem.Name := 'Ciment personnalise';
   Modified := True; KinValid := False;
   Done := True;
  End;
 End;
End;

Procedure ScmDialog(K: Integer);
Var Sel, J: Integer; Done: Boolean; S: Real; Enm: String;
Begin
 Done := False;
 While Not Done Do Begin
  S := 0;
  For J := 0 To NOX - 1 Do S := S + Scm[K].Ox[J];
  PReset;
  If K = 0 Then Enm := '(valeurs actuelles)|Cendre volante classe F|Cendre volante classe C'
  Else Enm := '(valeurs actuelles)|Mod'#138'le standard';
  PAddE('Mod'#138'le de la biblioth'#138'que', 0, Enm);
  PAddH('Composition (% massique)');
  For J := 0 To NOX - 1 Do PAddR(OXNames[J], Scm[K].Ox[J], 0, 100, 2);
  PAddH('Reaction');
  PAddR('Masse volumique (g/cm3)', Scm[K].Rho, 1, 5, 3);
  PAddR('Degr'#130' de r'#130'action maximal', Scm[K].AMax, 0, 1, 2);
  PAddR('Temps caract'#130'ristique (j)', Scm[K].Tau, 0.1, 5000, 1);
  PAddR('Exposant n (loi exponentielle)', Scm[K].Nexp, 0.1, 3, 2);
  PAddR('Energie d''activation (kJ/mol)', Scm[K].Ea, 0, 100, 1);
  PAddT('Somme des oxydes', RStr(S, 2) + ' %');
  If Not ParamDialog('Recette : ' + SCNames[K] + ' - ' + Scm[K].Name,
                     'alpha(t) = amax (1 - exp(-(t / tau)^n))') Then Exit;
  Sel := PInt(0);
  If Sel > 0 Then Begin
   DefaultScm(K, Sel - 1);
   Modified := True; KinValid := False;
  End
  Else Begin
   For J := 0 To NOX - 1 Do Scm[K].Ox[J] := PVal[2 + J];
   Scm[K].Rho := PVal[12]; Scm[K].AMax := PVal[13]; Scm[K].Tau := PVal[14];
   Scm[K].Nexp := PVal[15]; Scm[K].Ea := PVal[16];
   Modified := True; KinValid := False;
   Done := True;
  End;
 End;
End;

Procedure FormDialog;
Var I: Integer; S: Real;
Begin
 PReset;
 PAddR('Rapport eau / liant (E/L)', WB, 0.15, 3, 3);
 PAddR('Temp'#130'rature (C)', TempC, 0, 80, 1);
 PAddR('Age du mat'#130'riau (jours)', AgeD, 0.01, 10000, 2);
 PAddH('Ajouts cimentaires (% massique du liant)');
 For I := 0 To NSC - 1 Do PAddR(SCNames[I], SFrac[I], 0, 95, 1);
 PAddH('Fixation des alcalis (Rd '#133' Ca/Si = 1, pH 13,5, L/kg)');
 PAddR('Potassium', AdsK, 0, 5, 3);
 PAddR('Sodium', AdsNa, 0, 5, 3);
 If ParamDialog('Recette : formulation', 'Le reste du liant est du ciment') Then Begin
  WB := PVal[0]; TempC := PVal[1]; AgeD := PVal[2];
  S := 0;
  For I := 0 To NSC - 1 Do S := S + PVal[4 + I];
  If S > 95 Then Begin
   ShowMessage('Formulation', 'Les ajouts ne peuvent pas d'#130'passer 95 %.|Valeurs inchang'#130'es.');
   Exit;
  End;
  For I := 0 To NSC - 1 Do SFrac[I] := PVal[4 + I];
  AdsK := PVal[10]; AdsNa := PVal[11];
  Modified := True; KinValid := False;
  StatusMsg := 'Formulation mise '#133' jour';
 End;
End;

Procedure PKDialog;
Var Sel, J: Integer;
Begin
 TClear;
 For J := 0 To NPK - 1 Do TAdd(PKNames[J]);
 TAdd('P'#130'riclase (MgO) : temps caract'#130'ristique');
 Sel := ListDialog('Cin'#130'tique de Parrot-Killoh', True);
 If Sel < 0 Then Exit;
 If Sel = NPK Then Begin
  PReset;
  PAddR('Temps caract'#130'ristique de MgO (j)', MgTau, 1, 10000, 1);
  If ParamDialog('P'#130'riclase', 'alpha = 1 - exp(-t / tau)') Then Begin
   MgTau := PVal[0]; Modified := True; KinValid := False;
  End;
  Exit;
 End;
 PReset;
 PAddR('K1 (nucl'#130'ation-croissance, 1/j)', PK[Sel, 0], 0.001, 10, 4);
 PAddR('N1', PK[Sel, 1], 0.1, 5, 3);
 PAddR('K2 (diffusion, 0 = inactif)', PK[Sel, 2], 0, 5, 4);
 PAddR('K3 ('#130'paisseur de gel, 1/j)', PK[Sel, 3], 0.0001, 10, 4);
 PAddR('N3', PK[Sel, 4], 0.5, 10, 2);
 PAddR('H (eau / ciment de r'#130'action totale)', PK[Sel, 5], 0.5, 3, 2);
 PAddR('Ea (kJ/mol)', PK[Sel, 6] / 1000.0, 0, 100, 2);
 If ParamDialog('Parrot-Killoh : ' + PKNames[Sel],
                'R = min(R1 nucleation, R2 diffusion, R3 gel) x f(E/C) x Arrhenius') Then Begin
  PK[Sel, 0] := PVal[0]; PK[Sel, 1] := PVal[1]; PK[Sel, 2] := PVal[2];
  PK[Sel, 3] := PVal[3]; PK[Sel, 4] := PVal[4]; PK[Sel, 5] := PVal[5];
  PK[Sel, 6] := PVal[6] * 1000.0;
  Modified := True; KinValid := False;
 End;
End;

{ --------------------------------------------------------------------- }
{ Lancement des processus                                                 }
{ --------------------------------------------------------------------- }

Procedure AfterRun;
Begin
 ProgPct := -1;
 If NRes > 0 Then CurStep := NRes - 1 Else CurStep := 0;
 If UserAbort Then StatusMsg := 'Calcul interrompu apr'#138's ' + IStr(NRes) + ' '#130'tapes'
 Else StatusMsg := ProcName(ResKind) + ' : ' + IStr(NRes) + ' '#130'tape(s) calcul'#130'e(s)';
 { OS2-ZERO : fin du calcul : menus et barre d'outils de nouveau actifs ;
   les touches et les clics recus pendant le calcul sont oublies }
 Busy := False;
 KeyH := KeyT; PendScan := -1; MLatch := 0;
 NeedRedraw := True;
End;

Procedure DoEquilibrium;
Begin
 ProcSel := PR_EQ;
 StatusMsg := 'Calcul de l'''#130'quilibre...';
 Busy := True;
 RunEquilibrium;
 AfterRun;
End;

Procedure DoHydration;
Begin
 PReset;
 PAddI('Nombre d'''#130'tapes', HydN, 2, MAXSTEP);
 PAddR('Age initial (jours)', HydT0, 0.01, 100, 2);
 PAddR('Age final (jours)', HydT1, 0.1, 10000, 1);
 If Not ParamDialog('Processus : hydratation', 'Equilibre '#133' chaque '#131'ge (Parrot-Killoh)') Then Exit;
 HydN := PInt(0); HydT0 := PVal[1]; HydT1 := PVal[2];
 If HydT1 <= HydT0 * 1.5 Then HydT1 := HydT0 * 2;
 ProcSel := PR_HYD;
 Busy := True;
 RunHydration;
 AfterRun;
End;

Procedure DoMix;
Var Enm: String; I: Integer;
Begin
 Enm := 'Rapport eau / liant';
 For I := 0 To NSC - 1 Do Enm := Enm + '|' + SCNames[I] + ' (%)';
 PReset;
 PAddE('Variable balay'#130'e', MixVar, Enm);
 PAddR('Valeur initiale', MixV0, 0, 95, 3);
 PAddR('Valeur finale', MixV1, 0, 95, 3);
 PAddI('Nombre d'''#130'tapes', MixN, 2, MAXSTEP);
 If Not ParamDialog('Processus : m'#130'lange (balayage)', 'Equilibre '#133' l'''#131'ge de la formulation') Then Exit;
 MixVar := PInt(0); MixV0 := PVal[1]; MixV1 := PVal[2]; MixN := PInt(3);
 If (MixVar = 0) And ((MixV0 < 0.15) Or (MixV1 < 0.15)) Then Begin
  ShowMessage('M'#130'lange', 'Le rapport eau / liant doit '#136'tre >= 0,15.'); Exit;
 End;
 ProcSel := PR_MIX;
 Busy := True;
 RunMix;
 AfterRun;
End;

Procedure DoRenewal(Kind: Integer);
Var I: Integer; Sv: Array[0..6] Of Real;
Begin
 PReset;
 PAddR('Solution ajout'#130'e par '#130'tape (g/100 g liant)', ExtVol, 10, 5000, 0);
 PAddI('Nombre d'''#130'tapes', ExtN, 2, MAXSTEP - 1);
 If Kind = PR_SALT Then Begin
  PAddH('Solution externe (mmol/L)');
  PAddR('NaCl', ExtSalt[0], 0, 5000, 1);
  PAddR('Na2SO4', ExtSalt[1], 0, 2000, 1);
  PAddR('MgSO4', ExtSalt[2], 0, 2000, 1);
  PAddR('MgCl2', ExtSalt[3], 0, 2000, 1);
  PAddR('CaCl2', ExtSalt[4], 0, 2000, 1);
  PAddR('Na2CO3', ExtSalt[5], 0, 2000, 1);
  PAddR('NaOH', ExtSalt[6], 0, 5000, 1);
  If Not ParamDialog('Processus : p'#130'n'#130'tration de sels', 'Renouvellement par une solution saline') Then Exit;
 End
 Else If Not ParamDialog('Processus : lixiviation', 'Renouvellement de la solution par de l''eau pure') Then Exit;
 ExtVol := PVal[0]; ExtN := PInt(1);
 For I := 0 To 6 Do Sv[I] := ExtSalt[I];
 If Kind = PR_SALT Then Begin
  For I := 0 To 6 Do ExtSalt[I] := PVal[3 + I];
  For I := 0 To 6 Do Sv[I] := ExtSalt[I];
 End
 Else For I := 0 To 6 Do ExtSalt[I] := 0;
 ProcSel := Kind;
 Busy := True;
 RunRenewal(Kind);
 For I := 0 To 6 Do ExtSalt[I] := Sv[I];
 AfterRun;
End;

Procedure DoCarbonation;
Begin
 PReset;
 PAddR('CO2 total ajout'#130' (g / 100 g liant)', CarbMax, 1, 100, 1);
 PAddI('Nombre d'''#130'tapes', CarbN, 2, MAXSTEP - 1);
 If Not ParamDialog('Processus : carbonatation', 'Ajout progressif de CO2 au syst'#138'me ferm'#130) Then Exit;
 CarbMax := PVal[0]; CarbN := PInt(1);
 ProcSel := PR_CARB;
 Busy := True;
 RunCarbonation;
 AfterRun;
End;

Procedure RunSelected;
Begin
 Case ProcSel Of
  PR_EQ: DoEquilibrium;
  PR_MIX: DoMix;
  PR_LEACH, PR_SALT: DoRenewal(ProcSel);
  PR_CARB: DoCarbonation;
 Else DoHydration;
 End;
End;

{ --------------------------------------------------------------------- }
{ Tableaux                                                                }
{ --------------------------------------------------------------------- }

Function NeedResults: Boolean;
Begin
 NeedResults := NRes > 0;
 If NRes <= 0 Then ShowMessage('R'#130'sultats', 'Aucun r'#130'sultat : lancer d''abord un processus|(menu Processus).');
End;

Procedure ShowPhaseTable;
Var K: Integer; V, M, Vt, Mt: Real; Row: ^TRow; S: String;
Begin
 If Not NeedResults Then Exit;
 Row := @Res^[CurStep];
 TClear;
 TAdd(ProcName(ResKind) + ' : '#130'tape ' + IStr(CurStep + 1) + ' / ' + IStr(NRes) + '   x = ' + RTrim(ResX[CurStep], 3));
 TAdd('(quantit'#130's pour 100 g de liant anhydre)');
 TAdd('');
 TAdd('Phase                   Masse (g)  Volume (cm3)  Vol. (%)');
 TAdd('--------------------------------------------------------');
 Vt := Row^[RI_VT]; Mt := 0;
 For K := 0 To NIT - 1 Do Begin
  M := ItemVal(CurStep, K, True); V := ItemVal(CurStep, K, False);
  If (M >= 0.0005) Or (V >= 0.0005) Then Begin
   Mt := Mt + M;
   If Vt > 0 Then S := RStr(100.0 * V / Vt, 2) Else S := '0';
   TAdd(PadR(ItemName(K), 22) + PadL(RStr(M, 3), 10) + PadL(RStr(V, 3), 13) + PadL(S, 10));
  End;
 End;
 TAdd('--------------------------------------------------------');
 TAdd(PadR('Eau libre (solution)', 22) + PadL(RStr(Row^[RI_WF], 3), 10) + PadL(RStr(Row^[RI_VW], 3), 13) +
      PadL(RStr(100.0 * Row^[RI_VW] / RMax(Vt, 1E-9), 2), 10));
 TAdd(PadR('Volume total', 22) + PadL('', 10) + PadL(RStr(Vt, 3), 13));
 TAdd('');
 TAdd('Porosit'#130' (eau libre)    : ' + RStr(Row^[RI_POR], 2) + ' %');
 If Row^[RI_CS] > 0 Then TAdd('Ca/Si du C-S-H         : ' + RStr(Row^[RI_CS], 3));
 If ResKind = PR_HYD Then Begin
  TAdd('Chaleur du clinker      : ' + RStr(Row^[RI_HEAT], 1) + ' J/g de liant');
  TAdd('Degr'#130's de r'#130'action      : C3S ' + RStr(Row^[RI_AL], 2) + '  C2S ' + RStr(Row^[RI_AL + 1], 2) +
       '  C3A ' + RStr(Row^[RI_AL + 2], 2) + '  C4AF ' + RStr(Row^[RI_AL + 3], 2));
 End;
 TView('Assemblage de phases');
End;

Procedure ShowSolution;
Var I, K: Integer; Row: ^TRow; V: Real;
Begin
 If Not NeedResults Then Exit;
 Row := @Res^[CurStep];
 TClear;
 TAdd('Solution interstitielle - '#130'tape ' + IStr(CurStep + 1) + ' / ' + IStr(NRes) + '   x = ' + RTrim(ResX[CurStep], 3));
 TAdd('');
 TAdd('pH                         ' + RStr(Row^[RI_PH], 3));
 TAdd('Force ionique              ' + RStr(Row^[RI_ION], 4) + ' mol/kg');
 TAdd('Eau libre                  ' + RStr(Row^[RI_WF], 3) + ' g / 100 g de liant');
 TAdd('Conductivit'#130' estim'#130'e       ' + RStr(Row^[RI_COND], 3) + ' S/m');
 TAdd('');
 TAdd('Concentrations totales (mmol/kg d''eau)');
 TAdd('------------------------------------------');
 For K := 0 To 9 Do
  TAdd(PadR(MName[C_CA + K], 10) + PadL(RStr(Row^[RI_EL + K], 5), 14));
 TAdd('');
 TAdd('Esp'#138'ces aqueuses (mmol/kg d''eau)');
 TAdd('------------------------------------------');
 For I := 0 To NSpReal - 1 Do Begin
  V := Spc^[CurStep][I];
  If V >= 0.00001 Then TAdd(PadR(SpName[I], 12) + PadL(RStr(V, 6), 16));
 End;
 TAdd('');
 TAdd('Alcalis fix'#130's sur le C-S-H (mmol / 100 g de liant)');
 TAdd('------------------------------------------');
 TAdd(PadR('K+', 12) + PadL(RStr(Spc^[CurStep][NSpReal], 4), 16));
 TAdd(PadR('Na+', 12) + PadL(RStr(Spc^[CurStep][NSpReal + 1], 4), 16));
 TView('Solution interstitielle');
End;

Procedure ShowStepsTable;
Var I: Integer; Row: ^TRow;
Begin
 If Not NeedResults Then Exit;
 TClear;
 TAdd(ResTitle);
 TAdd('');
 TAdd('  x         pH    I(M)   Por%  CSH    CH    AFt   AFm   Cal   Eau');
 TAdd('---------------------------------------------------------------------');
 For I := 0 To NRes - 1 Do Begin
  Row := @Res^[I];
  TAdd(PadL(RTrim(ResX[I], 2), 8) + PadL(RStr(Row^[RI_PH], 2), 7) + PadL(RStr(Row^[RI_ION], 3), 7) +
       PadL(RStr(Row^[RI_POR], 1), 6) + PadL(RStr(Row^[RI_M + PH_CSH], 1), 6) +
       PadL(RStr(Row^[RI_M + PH_CH], 1), 6) +
       PadL(RStr(Row^[RI_M + PH_AFT] + Row^[RI_M + PH_FAFT], 1), 6) +
       PadL(RStr(Row^[RI_M + PH_MS] + Row^[RI_M + PH_MC] + Row^[RI_M + PH_HC] + Row^[RI_M + PH_FR], 1), 6) +
       PadL(RStr(Row^[RI_M + PH_CAL], 1), 6) + PadL(RStr(Row^[RI_WF], 1), 6));
 End;
 TAdd('');
 TAdd('Masses en g pour 100 g de liant ; AFm = mono/h'#130'micarbonate,');
 TAdd('monosulfate, sel de Friedel.');
 TView('Tableau des '#130'tapes');
End;

Procedure ShowOxides;
Var J, K, I: Integer; Ct, St: Array[0..NOX-1] Of Real; MC, Mr: Real;
Begin
 For J := 0 To NOX - 1 Do Begin Ct[J] := 0; St[J] := 0; End;
 MC := CementFrac;
 For K := 0 To NCP - 1 Do Begin
  Mr := MC * Cem.P[K] / 100.0;
  For J := 0 To NOX - 1 Do Ct[J] := Ct[J] + Mr / CPMass[K] * CPOx[K, J] * OXMass[J];
 End;
 For I := 0 To NSC - 1 Do
  For J := 0 To NOX - 1 Do St[J] := St[J] + Scm[I].Ox[J] / 100.0 * SFrac[I];
 TClear;
 TAdd('Bilan d''oxydes de la recette (g pour 100 g de liant anhydre)');
 TAdd('');
 TAdd('Oxyde     Ciment    Ajouts     Total');
 TAdd('---------------------------------------');
 For J := 0 To NOX - 1 Do
  TAdd(PadR(OXNames[J], 8) + PadL(RStr(Ct[J], 2), 9) + PadL(RStr(St[J], 2), 10) + PadL(RStr(Ct[J] + St[J], 2), 10));
 TAdd('');
 TAdd('Eau : ' + RStr(WB * 100, 1) + ' g   (E/L = ' + RStr(WB, 3) + ')');
 TAdd('Ciment : ' + Cem.Name + ' (' + RStr(MC, 1) + ' %)');
 TAdd('');
 TAdd('K2O + Na2O dans le ciment : seuls les alcalis facilement solubles');
 TAdd('(sulfates alcalins, K2O et Na2O libres) sont pris en compte.');
 TView('Bilan d''oxydes');
End;

Procedure ShowPhaseDB;
Var E: Integer;
Begin
 TClear;
 TAdd('Phases solides (25 C, forme Cemdata : Ca2+, OH-, H4SiO4, Al(OH)4-...)');
 TAdd('');
 TAdd('P'#147'le                  logKsp   M (g/mol)  V (cm3/mol)');
 TAdd('-----------------------------------------------------');
 For E := 0 To NEm - 1 Do
  TAdd(PadR(EmName[E], 18) + PadL(RStr(EmLK25[E] / LN10 + 14.0 * EmNu[E, C_H], 2), 9) +
       PadL(RStr(EmMW[E], 1), 11) + PadL(RStr(EmV[E], 1), 12));
 TAdd('');
 TAdd('Le C-S-H est une solution solide id'#130'ale de quatre p'#147'les (type CSHQ).');
 TView('Base de donn'#130'es : phases');
End;

Procedure ShowSpeciesDB;
Var I: Integer;
Begin
 TClear;
 TAdd('Composants : ' + MName[0] + ' ' + MName[1] + ' ' + MName[2] + ' ' + MName[3] + ' ' + MName[4]);
 TAdd('             ' + MName[5] + ' ' + MName[6] + ' ' + MName[7] + ' ' + MName[8] + ' ' + MName[9] + ' ' +
      MName[10] + ' ' + MName[11]);
 TAdd('');
 TAdd('Esp'#138'ces aqueuses (formation '#133' partir des composants, 25 C)');
 TAdd('Esp'#138'ce        Charge   logK');
 TAdd('--------------------------------');
 For I := 0 To NSp - 1 Do
  TAdd(PadR(SpName[I], 14) + PadL(IStr(SpZ[I]), 4) + PadL(RStr(SpLK25[I] / LN10, 2), 10));
 TAdd('');
 TAdd('Activit'#130's : Truesdell-Jones (a = 3,31 A, b = 0,123), a(H2O) par la');
 TAdd('molalit'#130' totale, esp'#138'ces neutres : log gamma = 0,1 I.');
 TView('Base de donn'#130'es : esp'#138'ces aqueuses');
End;

{ --------------------------------------------------------------------- }
{ Graphiques                                                              }
{ --------------------------------------------------------------------- }

Procedure GraphItems(Mass: Boolean);
Var I, K, S, B: Integer; Mx: Array[0..NIT-1] Of Real; Used: Array[0..NIT-1] Of Boolean; Best: Real;
Begin
 If Mass Then
  ChartReset('Assemblage de phases', ResXLab, 'g pour 100 g de liant', ResLogX)
 Else ChartReset('Assemblage de phases', ResXLab, 'cm3 pour 100 g de liant', ResLogX);
 If ResLogX Then ChLogMin := 0.001;
 For K := 0 To NIT - 1 Do Begin
  Mx[K] := 0; Used[K] := False;
  For I := 0 To NRes - 1 Do If ItemVal(I, K, Mass) > Mx[K] Then Mx[K] := ItemVal(I, K, Mass);
 End;
 For S := 0 To MAXSER - 1 Do Begin
  Best := 0.005; B := -1;
  For K := 0 To NIT - 1 Do If (Not Used[K]) And (Mx[K] > Best) Then Begin Best := Mx[K]; B := K; End;
  If B < 0 Then Break;
  Used[B] := True;
  K := ChartAddSeries(ItemName(B), NRes < 4);
  For I := 0 To NRes - 1 Do ChartPoint(K, ResX[I], ItemVal(I, B, Mass));
 End;
End;

Procedure GraphColumns(Const T, YL: String; First, Cnt: Integer; Const Names: String; Scale: Real);
Var I, K, S: Integer; Mx: Real;
Begin
 ChartReset(T, ResXLab, YL, ResLogX);
 If ResLogX Then ChLogMin := 0.001;
 For K := 0 To Cnt - 1 Do Begin
  Mx := 0;
  For I := 0 To NRes - 1 Do If Abs(Res^[I][First + K]) * Scale > Mx Then Mx := Abs(Res^[I][First + K]) * Scale;
  If (Mx > 1E-6) And (ChNS < MAXSER) Then Begin
   S := ChartAddSeries(WordLine(Names, K + 1), NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][First + K] * Scale);
  End;
 End;
End;

{ --------------------------------------------------------------------- }
{ Aires empilees par phase (type GEMS-Guis)                              }
{ --------------------------------------------------------------------- }

Const
 ItemCol : Array[0..NIT-1] Of Byte = (
  10, 9, 12, 4, 11, 3, 1, 5, 13, 13, 5, 6, 6, 14, 14, 14, 15, 2, 2, 4,
  8, 2, 1, 6, 7, 3, 8, 15, 13, 7);
 StkOrder : Array[0..NIT-1] Of Byte = (
  22, 23, 21, 20, 24, 25, 26, 27, 28, 29,
  0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19);


{ OS2-ZERO : la boite dessinee de l'original devient une fenetre de PM a
  part (PicShow) : l'image des aires empilees (620 x 380) avec trois
  vrais boutons (Masse/Volume, Aires/Contours, Fermer) ; les touches m
  et a de l'original sont gardees. Le dessin (Draw, ValAt, XPix et YP,
  imbriques dans l'original) devient SaDraw et ses fonctions, avec des
  variables globales, pour etre refait depuis la fenetre (boutons). }

Const
 SA_W = 620;                     { image des aires empilees }
 SA_H = 380;

Var
 SaMass, SaAreas : Boolean;
 SaPX1, SaPY1, SaPX2, SaPY2, SaLX : Integer;
 SaXLo, SaXHi, SaYLo, SaYHi : Real;
 SaSegI : Array[0..639] Of Integer;
 SaSegF : Array[0..639] Of Real;

Function SaValAt(It, I0: Integer; Fr: Real): Real;
Var V0, V1: Real;
Begin
 If It = NIT Then Begin
  If SaMass Then V0 := Res^[I0][RI_WF] Else V0 := Res^[I0][RI_VW];
 End
 Else V0 := ItemVal(I0, It, SaMass);
 V1 := V0;
 If (Fr <> 0) And (I0 + 1 < NRes) Then Begin
  If It = NIT Then Begin
   If SaMass Then V1 := Res^[I0 + 1][RI_WF] Else V1 := Res^[I0 + 1][RI_VW];
  End
  Else V1 := ItemVal(I0 + 1, It, SaMass);
 End;
 SaValAt := V0 + Fr * (V1 - V0);
End;

Function SaXPix(Xv: Real): Integer;
Begin
 If ResLogX Then Begin
  If Xv <= 0 Then Xv := SaXLo;
  SaXPix := SaPX1 + ClampPix((Ln(Xv) - Ln(SaXLo)) / (Ln(SaXHi) - Ln(SaXLo)) * (SaPX2 - SaPX1));
 End
 Else SaXPix := SaPX1 + ClampPix((Xv - SaXLo) / (SaXHi - SaXLo) * (SaPX2 - SaPX1));
End;

Function SaYP(Vv: Real): Integer;
Begin
 SaYP := SaPY2 - ClampPix((Vv - SaYLo) / (SaYHi - SaYLo) * (SaPY2 - SaPY1));
End;

Procedure SaDraw;
Var
 Q, It, Sg, Tcol, I, K, C, Px, X, Y, YA, YB, LegY, N: Integer;
 Vx, Mxv, Tot, V, Bot, YSt, XLoD, XHiD, F, Lv, Ac, T: Real;
 Lst: Array[0..NIT] Of Integer;
 BestA: Array[0..NIT] Of Integer;
 BestY: Array[0..NIT] Of Integer;
 S, Nm: String;
Begin
 HideMouseCursor;
 SetViewPort(0, 0, FbW - 1, FbH - 1, True);
 SetFillStyle(SolidFill, LightGray);
 Bar(0, 0, SA_W - 1, SA_H - 1);
 SetTextStyle(DefaultFont, HorizDir, 1);
 SetFillStyle(SolidFill, White);
 Bar(SaPX1, SaPY1, SaPX2, SaPY2);
 { phases presentes }
 N := 0;
 For Q := 0 To NIT - 1 Do Begin
  It := StkOrder[Q];
  Mxv := 0;
  For I := 0 To NRes - 1 Do If ItemVal(I, It, SaMass) > Mxv Then Mxv := ItemVal(I, It, SaMass);
  If Mxv >= 0.005 Then Begin Lst[N] := It; Inc(N); End;
 End;
 If WaterShown Then Begin Lst[N] := NIT; Inc(N); End;
 { echelles }
 Mxv := 0;
 For I := 0 To NRes - 1 Do Begin
  Tot := 0;
  For Q := 0 To N - 1 Do Tot := Tot + SaValAt(Lst[Q], I, 0);
  If Tot > Mxv Then Mxv := Tot;
 End;
 If Mxv <= 0 Then Mxv := 1;
 NiceRange(0, Mxv * 1.02, SaYLo, SaYHi, YSt);
 SaXLo := ResX[0]; SaXHi := ResX[0];
 For I := 0 To NRes - 1 Do Begin
  If ResX[I] < SaXLo Then SaXLo := ResX[I];
  If ResX[I] > SaXHi Then SaXHi := ResX[I];
 End;
 XLoD := SaXLo; XHiD := SaXHi;
 If ResLogX Then Begin
  If SaXLo <= 0 Then SaXLo := 0.01;
  SaXLo := Exp(Ln(10.0) * Int(Ln(SaXLo) / Ln(10.0) + 0.0001 - 1 + 1));
  If SaXLo > ResX[0] * 1.0001 Then SaXLo := SaXLo / 10;
  T := SaXLo;
  While T < SaXHi * 0.9999 Do T := T * 10;
  SaXHi := T;
  If SaXHi <= SaXLo Then SaXHi := SaXLo * 10;
 End
 Else If SaXHi <= SaXLo Then SaXHi := SaXLo + 1;
 { colonnes }
 For Px := SaPX1 To SaPX2 Do Begin
  If ResLogX Then Vx := Exp(Ln(SaXLo) + (Ln(SaXHi) - Ln(SaXLo)) * (Px - SaPX1) / (SaPX2 - SaPX1))
  Else Vx := SaXLo + (SaXHi - SaXLo) * (Px - SaPX1) / (SaPX2 - SaPX1);
  SaSegI[Px] := -1; SaSegF[Px] := 0;
  If NRes = 1 Then Begin SaSegI[Px] := 0; SaSegF[Px] := 0; End
  Else For I := 0 To NRes - 2 Do
   If ((Vx >= ResX[I]) And (Vx <= ResX[I + 1])) Or ((Vx <= ResX[I]) And (Vx >= ResX[I + 1])) Then Begin
    SaSegI[Px] := I;
    If ResX[I + 1] = ResX[I] Then SaSegF[Px] := 0
    Else If ResLogX And (ResX[I] > 0) And (ResX[I + 1] > 0) Then
     SaSegF[Px] := (Ln(Vx) - Ln(ResX[I])) / (Ln(ResX[I + 1]) - Ln(ResX[I]))
    Else SaSegF[Px] := (Vx - ResX[I]) / (ResX[I + 1] - ResX[I]);
    Break;
   End;
 End;
 For Q := 0 To N Do Begin BestA[Q] := 0; BestY[Q] := 0; End;
 { remplissage }
 For Px := SaPX1 To SaPX2 Do Begin
  Sg := SaSegI[Px];
  If Sg >= 0 Then Begin
   Bot := 0;
   For Q := 0 To N - 1 Do Begin
    It := Lst[Q];
    If NRes = 1 Then Begin
     If It = NIT Then Begin If SaMass Then V := Res^[0][RI_WF] Else V := Res^[0][RI_VW]; End
     Else V := ItemVal(0, It, SaMass);
    End
    Else V := SaValAt(It, Sg, SaSegF[Px]);
    YA := SaYP(Bot + V); YB := SaYP(Bot);
    If YB - YA >= 1 Then Begin
     If SaAreas Then Begin
      If It = NIT Then SetColor(LightCyan) Else SetColor(ItemCol[It]);
      Line(Px, YB, Px, YA);
     End;
     SetColor(Black);
     PutPixel(Px, YA, Black);
     If YB - YA > BestA[Q] Then Begin BestA[Q] := YB - YA; BestY[Q] := Px; End;
    End;
    Bot := Bot + V;
   End;
  End;
 End;
 { etiquettes dans les aires }
 If SaAreas Then
  For Q := 0 To N - 1 Do
   If BestA[Q] >= 10 Then Begin
    It := Lst[Q];
    If It = NIT Then Nm := 'Eau libre' Else Nm := ItemName(It);
    Px := BestY[Q];
    { milieu vertical de la couche a cette colonne }
    Sg := SaSegI[Px]; Bot := 0;
    For C := 0 To Q - 1 Do Begin
     If NRes = 1 Then Begin
      If Lst[C] = NIT Then Begin If SaMass Then V := Res^[0][RI_WF] Else V := Res^[0][RI_VW]; End
      Else V := ItemVal(0, Lst[C], SaMass);
     End
     Else V := SaValAt(Lst[C], Sg, SaSegF[Px]);
     Bot := Bot + V;
    End;
    If NRes = 1 Then Begin
     If It = NIT Then Begin If SaMass Then V := Res^[0][RI_WF] Else V := Res^[0][RI_VW]; End
     Else V := ItemVal(0, It, SaMass);
    End
    Else V := SaValAt(It, Sg, SaSegF[Px]);
    Y := (SaYP(Bot) + SaYP(Bot + V)) Div 2 - 3;
    X := Px - 4 * Length(Nm);
    If X + 8 * Length(Nm) > SaXPix(XHiD) - 2 Then X := SaXPix(XHiD) - 2 - 8 * Length(Nm);
    If X < SaXPix(XLoD) + 2 Then X := SaXPix(XLoD) + 2;
    If It = NIT Then Tcol := Black
    Else If ItemCol[It] In [0, 1, 2, 4, 5, 6, 8] Then Tcol := White
    Else Tcol := Black;
    SetColor(Tcol);
    OutTextXY(X, Y, Nm);
   End;
 { cadre et graduations }
 SetColor(Black);
 Rectangle(SaPX1, SaPY1, SaPX2, SaPY2);
 T := SaYLo;
 While T <= SaYHi + YSt * 0.001 Do Begin
  Y := SaYP(T);
  Line(SaPX1 - 3, Y, SaPX1, Y);
  S := RTrim(T, 2);
  OutTextXY(SaPX1 - 6 - 8 * Length(S), Y - 3, S);
  T := T + YSt;
 End;
 If ResLogX Then Begin
  T := SaXLo;
  While T <= SaXHi * 1.0001 Do Begin
   Px := SaXPix(T);
   Line(Px, SaPY2, Px, SaPY2 + 4);
   S := RTrim(T, 3);
   OutTextXY(Px - 4 * Length(S), SaPY2 + 7, S);
   For K := 2 To 9 Do
    If T * K < SaXHi * 1.0001 Then Line(SaXPix(T * K), SaPY2, SaXPix(T * K), SaPY2 + 2);
   T := T * 10;
  End;
 End
 Else Begin
  NiceRange(SaXLo, SaXHi, Ac, Lv, F);
  T := Ac;
  While T <= SaXHi + F * 0.001 Do Begin
   If T >= SaXLo - F * 0.001 Then Begin
    Px := SaXPix(T);
    Line(Px, SaPY2, Px, SaPY2 + 4);
    S := RTrim(T, 3);
    OutTextXY(Px - 4 * Length(S), SaPY2 + 7, S);
   End;
   T := T + F;
  End;
 End;
 S := ResXLab;
 OutTextXY((SaPX1 + SaPX2) Div 2 - 4 * Length(S), SaPY2 + 20, S);
 If SaMass Then S := 'Masse [ g pour 100 g de liant ]' Else S := 'Volume [ cm3 pour 100 g de liant ]';
 SetColor(Blue);
 OutTextXY(SaPX1, SaPY1 - 12, S);
 { legende (de haut en bas) }
 LegY := SaPY1;
 For Q := N - 1 Downto 0 Do Begin
  It := Lst[Q];
  If It = NIT Then Begin SetFillStyle(SolidFill, LightCyan); Nm := 'Eau libre'; End
  Else Begin SetFillStyle(SolidFill, ItemCol[It]); Nm := ItemName(It); End;
  If LegY < SaPY2 - 2 Then Begin
   Bar(SaLX, LegY, SaLX + 10, LegY + 7);
   SetColor(Black);
   Rectangle(SaLX, LegY, SaLX + 10, LegY + 7);
   OutTextXY(SaLX + 14, LegY, Copy(Nm, 1, 17));
  End;
  LegY := LegY + 10;
 End;
 ShowMouseCursor;
End;

{ bouton ou touche de la fenetre : 0 masse / volume, 1 aires / contours }
Procedure SaToggle(Which: Integer);
Begin
 If PicKind <> 1 Then Exit;
 If Which = 0 Then SaMass := Not SaMass Else SaAreas := Not SaAreas;
 SaDraw;
 If PicCl <> 0 Then Dummy := WinInvalidateRect(PicCl, 0, 0);
End;

Procedure StackedAreaDialog;
Begin
 If NRes < 1 Then Exit;
 PicBegin(SA_W, SA_H);
 SaPX1 := 44; SaPX2 := SA_W - 160; SaPY1 := 24; SaPY2 := SA_H - 44;
 SaLX := SaPX2 + 10;
 SaMass := MassMode; SaAreas := True;
 SaDraw;
 PicInfo := 'Touches : m, a, Echap';
 PicShow(1, 'Aires empil'#130'es : ' + Copy(ResTitle, 1, 40));
 PicEnd;
End;

Procedure GraphMenu;
Var Sel, I, S: Integer;
Begin
 If Not NeedResults Then Exit;
 TClear;
 TAdd('Aires empil'#130'es des phases (volume ou masse)');
 TAdd('Phases solides : masse (g / 100 g de liant)');
 TAdd('Phases solides : volume (cm3 / 100 g de liant)');
 TAdd('pH de la solution interstitielle');
 TAdd('Force ionique (mol/kg)');
 TAdd('Concentrations dissoutes (mmol/kg)');
 TAdd('Porosit'#130' (%) et eau libre (g)');
 TAdd('Degr'#130's de r'#130'action');
 TAdd('Chaleur d''hydratation (J/g)');
 TAdd('Conductivit'#130' estim'#130'e (S/m)');
 TAdd('Rapport Ca/Si du C-S-H');
 Sel := ListDialog('Graphiques', True);
 If Sel < 0 Then Exit;
 If Sel = 0 Then Begin StackedAreaDialog; Exit; End;
 Dec(Sel);
 Case Sel Of
  0: GraphItems(True);
  1: GraphItems(False);
  2: Begin
   ChartReset('pH de la solution interstitielle', ResXLab, 'pH', ResLogX);
   If ResLogX Then ChLogMin := 0.001;
   ChFixY0 := False;
   S := ChartAddSeries('pH', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_PH]);
  End;
  3: Begin
   ChartReset('Force ionique', ResXLab, 'mol/kg', ResLogX);
   If ResLogX Then ChLogMin := 0.001;
   S := ChartAddSeries('I', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_ION]);
  End;
  4: GraphColumns('Concentrations dissoutes', 'mmol/kg d''eau', RI_EL, 10,
                  'Ca|Si|Al|Fe|S|K|Na|Mg|C|Cl', 1.0);
  5: Begin
   ChartReset('Porosit'#130' et eau libre', ResXLab, '% et g/100 g', ResLogX);
   If ResLogX Then ChLogMin := 0.001;
   S := ChartAddSeries('Porosit'#130' (%)', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_POR]);
   S := ChartAddSeries('Eau libre (g)', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_WF]);
   S := ChartAddSeries('Eau li'#130'e (g)', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_BW]);
  End;
  6: GraphColumns('Degr'#130's de r'#130'action', 'alpha', RI_AL, 9,
                  'C3S|C2S|C3A|C4AF|Cendres|Laitier|Fum'#130'e|Calcaire|Argile cal.', 1.0);
  7: Begin
   ChartReset('Chaleur d''hydratation du clinker', ResXLab, 'J/g de liant', ResLogX);
   If ResLogX Then ChLogMin := 0.001;
   S := ChartAddSeries('Chaleur', NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_HEAT]);
  End;
  8: Begin
   ChartReset('Conductivit'#130' de la solution', ResXLab, 'S/m', ResLogX);
   If ResLogX Then ChLogMin := 0.001;
   S := ChartAddSeries('Conductivit'#130, NRes < 4);
   For I := 0 To NRes - 1 Do ChartPoint(S, ResX[I], Res^[I][RI_COND]);
  End;
 Else Begin
  ChartReset('Rapport Ca/Si du C-S-H', ResXLab, 'Ca/Si', ResLogX);
  If ResLogX Then ChLogMin := 0.001;
  ChFixY0 := False;
  S := ChartAddSeries('Ca/Si', NRes < 4);
  For I := 0 To NRes - 1 Do If Res^[I][RI_CS] > 0 Then ChartPoint(S, ResX[I], Res^[I][RI_CS]);
 End;
 End;
 If ChNS = 0 Then Begin ShowMessage('Graphique', 'Aucune donn'#130'e '#133' tracer.'); Exit; End;
 ChartDialog;
End;

{ --------------------------------------------------------------------- }
{ Outils : Bogue, auto-test                                               }
{ --------------------------------------------------------------------- }

Procedure BogueDialog;
Var C, S, A, F, M, SO3, FL, K2, N2, C3S, C2S, C3A, C4F, Arc, Rem: Real;
Begin
 PReset;
 PAddR('CaO (%)', 64.5, 0, 100, 2);
 PAddR('SiO2 (%)', 21.0, 0, 100, 2);
 PAddR('Al2O3 (%)', 5.2, 0, 100, 2);
 PAddR('Fe2O3 (%)', 3.0, 0, 100, 2);
 PAddR('MgO (%)', 1.8, 0, 100, 2);
 PAddR('SO3 (%)', 3.0, 0, 100, 2);
 PAddR('CaO libre (%)', 0.8, 0, 100, 2);
 PAddR('K2O (%)', 0.7, 0, 100, 2);
 PAddR('Na2O (%)', 0.2, 0, 100, 2);
 If Not ParamDialog('Calculateur de Bogue', 'Analyse d''oxydes du ciment -> phases du clinker') Then Exit;
 C := PVal[0] - PVal[6]; S := PVal[1]; A := PVal[2]; F := PVal[3]; M := PVal[4];
 SO3 := PVal[5]; FL := PVal[6]; K2 := PVal[7]; N2 := PVal[8];
 If (F > 0) And (A / F < 0.64) Then Begin
  C3A := 0; C4F := 2.1 * A + 1.702 * F;
  C3S := 4.071 * C - 7.6 * S - 4.479 * A - 2.859 * F - 2.852 * SO3;
 End
 Else Begin
  C3S := 4.071 * C - 7.6 * S - 6.718 * A - 1.43 * F - 2.852 * SO3;
  C3A := 2.65 * A - 1.692 * F;
  C4F := 3.043 * F;
 End;
 C2S := 2.867 * S - 0.7544 * C3S;
 If C3S < 0 Then C3S := 0;
 If C2S < 0 Then C2S := 0;
 If C3A < 0 Then C3A := 0;
 TClear;
 TAdd('Phases du clinker (formules de Bogue, % massique)');
 TAdd('');
 TAdd('Alite C3S        ' + PadL(RStr(C3S, 2), 8));
 TAdd('B'#130'lite C2S       ' + PadL(RStr(C2S, 2), 8));
 TAdd('Aluminate C3A    ' + PadL(RStr(C3A, 2), 8));
 TAdd('Ferrite C4AF     ' + PadL(RStr(C4F, 2), 8));
 TAdd('Chaux libre      ' + PadL(RStr(FL, 2), 8));
 TAdd('P'#130'riclase MgO    ' + PadL(RStr(M, 2), 8));
 TAdd('Somme            ' + PadL(RStr(C3S + C2S + C3A + C4F + FL + M, 2), 8));
 TAdd('');
 TAdd('Les sulfates (SO3) sont r'#130'partis entre gypse, h'#130'mihydrate, anhydrite');
 TAdd('et arcanite ; les alcalis restants sont consid'#130'r'#130's comme solubles.');
 TView('Calculateur de Bogue');
 If ConfirmBox('Calculateur de Bogue', 'Appliquer ces phases au ciment courant ?') Then Begin
  Cem.P[CP_C3S] := C3S; Cem.P[CP_C2S] := C2S; Cem.P[CP_C3A] := C3A; Cem.P[CP_C4AF] := C4F;
  Cem.P[CP_LIME] := FL; Cem.P[CP_MGO] := M;
  Arc := 0.5 * K2 * 174.26 / 94.2;
  If Arc * 80.06 / 174.26 > SO3 Then Arc := SO3 * 174.26 / 80.06;
  Cem.P[CP_ARC] := Arc;
  Rem := SO3 - Arc * 80.06 / 174.26;
  If Rem < 0 Then Rem := 0;
  Cem.P[CP_GYP] := Rem / 3.0 * 172.17 / 80.06;
  Cem.P[CP_HEM] := Rem / 3.0 * 145.15 / 80.06;
  Cem.P[CP_ANH] := Rem / 3.0 * 136.14 / 80.06;
  Cem.P[CP_CAL] := 0;
  Cem.P[CP_THE] := 0.5 * N2 * 142.04 / 61.98;
  Cem.P[CP_K2O] := 0.5 * K2;
  Cem.P[CP_NA2O] := 0.5 * N2;
  Cem.Name := 'Ciment (Bogue)';
  Modified := True; KinValid := False;
 End;
End;

Procedure SelfTest;
Var T: TVec; Msg: String; K: Integer;
Begin
 Msg := CheckDatabase;
 For K := 0 To NM - 1 Do T[K] := 0;
 AddOx(T, 0, 0.0135);
 AddOx(T, 9, 100.0 / MW_WATER);
 HaveWarm := False;
 Equilibrate(T, 25, False);
 TClear;
 TAdd('Auto-test du moteur thermodynamique (25 C)');
 TAdd('');
 If Msg = '' Then TAdd('Base de donn'#130'es : formules neutres, OK')
 Else TAdd('Base de donn'#130'es : anomalies :' + Msg);
 TAdd('');
 TAdd('Portlandite dans 100 g d''eau pure :');
 TAdd('  pH                  ' + RStr(-Xs[C_H] / LN10, 3) + '   (attendu env. 12,4 - 12,5)');
 TAdd('  Ca total            ' + RStr(AqT[C_CA] * 1000, 2) + ' mmol/kg   (attendu env. 20 - 22)');
 TAdd('  Force ionique       ' + RStr(IonS, 4) + ' mol/kg');
 TAdd('  Etat du solveur     ' + EqStatus + ', ' + IStr(EqIter) + ' it'#130'rations');
 TView('V'#130'rification de la base de donn'#130'es');
End;

{ --------------------------------------------------------------------- }
{ Fichiers : recette, exports                                             }
{ --------------------------------------------------------------------- }

Var IOErr: Boolean;

Procedure ErrBox(Const Title, Msg: String);
Begin
 If BatchMode Then WriteLn(Title, ' : ', Msg) Else ShowMessage(Title, Msg);
End;

Procedure IOR(Var F: Text; Wrt: Boolean; Const Key: String; Var V: Real);
Var L: String; P: Integer; R: Real;
Begin
 If Wrt Then WriteLn(F, Key, '=', V:0:8)
 Else Begin
  If Eof(F) Then Begin IOErr := True; Exit; End;
  ReadLn(F, L);
  P := Pos('=', L);
  If (P = 0) Or Not ParseReal(Copy(L, P + 1, 255), R) Then IOErr := True Else V := R;
 End;
End;

Procedure IOI(Var F: Text; Wrt: Boolean; Const Key: String; Var V: Integer);
Var R: Real;
Begin
 R := V;
 IOR(F, Wrt, Key, R);
 If Not Wrt Then V := Round(R);
End;

Procedure IOS(Var F: Text; Wrt: Boolean; Const Key: String; Var V: String);
Var L: String; P: Integer;
Begin
 If Wrt Then WriteLn(F, Key, '=', V)
 Else Begin
  If Eof(F) Then Begin IOErr := True; Exit; End;
  ReadLn(F, L);
  P := Pos('=', L);
  If P = 0 Then IOErr := True Else V := Copy(L, P + 1, 255);
 End;
End;

Procedure RecipeIO(Var F: Text; Wrt: Boolean);
Var I, J: Integer; NMs: String;
Begin
 NMs := Cem.Name;
 IOS(F, Wrt, 'ciment.nom', NMs); Cem.Name := Copy(NMs, 1, 30);
 For I := 0 To NCP - 1 Do IOR(F, Wrt, 'ciment.phase' + IStr(I), Cem.P[I]);
 For I := 0 To NSC - 1 Do Begin
  NMs := Scm[I].Name;
  IOS(F, Wrt, 'ajout' + IStr(I) + '.nom', NMs); Scm[I].Name := Copy(NMs, 1, 30);
  For J := 0 To NOX - 1 Do IOR(F, Wrt, 'ajout' + IStr(I) + '.' + OXNames[J], Scm[I].Ox[J]);
  IOR(F, Wrt, 'ajout' + IStr(I) + '.rho', Scm[I].Rho);
  IOR(F, Wrt, 'ajout' + IStr(I) + '.amax', Scm[I].AMax);
  IOR(F, Wrt, 'ajout' + IStr(I) + '.tau', Scm[I].Tau);
  IOR(F, Wrt, 'ajout' + IStr(I) + '.n', Scm[I].Nexp);
  IOR(F, Wrt, 'ajout' + IStr(I) + '.ea', Scm[I].Ea);
  IOR(F, Wrt, 'liant.ajout' + IStr(I), SFrac[I]);
 End;
 IOR(F, Wrt, 'melange.el', WB);
 IOR(F, Wrt, 'melange.temperature', TempC);
 IOR(F, Wrt, 'melange.age', AgeD);
 For I := 0 To NPK - 1 Do For J := 0 To 6 Do IOR(F, Wrt, 'pk' + IStr(I) + '.' + IStr(J), PK[I, J]);
 IOR(F, Wrt, 'pk.mgtau', MgTau);
 IOI(F, Wrt, 'proc.type', ProcSel);
 IOI(F, Wrt, 'hydr.n', HydN); IOR(F, Wrt, 'hydr.t0', HydT0); IOR(F, Wrt, 'hydr.t1', HydT1);
 IOI(F, Wrt, 'mel.var', MixVar); IOR(F, Wrt, 'mel.v0', MixV0); IOR(F, Wrt, 'mel.v1', MixV1);
 IOI(F, Wrt, 'mel.n', MixN);
 IOR(F, Wrt, 'ext.vol', ExtVol); IOI(F, Wrt, 'ext.n', ExtN);
 For I := 0 To 6 Do IOR(F, Wrt, 'ext.sel' + IStr(I), ExtSalt[I]);
 IOR(F, Wrt, 'carb.co2', CarbMax); IOI(F, Wrt, 'carb.n', CarbN);
 IOR(F, Wrt, 'ads.k', AdsK); IOR(F, Wrt, 'ads.na', AdsNa);
End;

Function SaveRecipe(Const FN: String): Boolean;
Var F: Text;
Begin
 SaveRecipe := False;
 {$I-}
 Assign(F, FN); Rewrite(F);
 {$I+}
 If IOResult <> 0 Then Begin ShowMessage('Erreur', 'Impossible d'''#130'crire ' + FN); Exit; End;
 WriteLn(F, 'CEMGEMS-RECETTE ', PROG_VERSION);
 IOErr := False;
 RecipeIO(F, True);
 Close(F);
 ProjName := FN; Modified := False;
 StatusMsg := 'Recette enregistr'#130'e : ' + FN;
 SaveRecipe := True;
End;

Function LoadRecipe(Const FN: String; Quiet: Boolean): Boolean;
Var F: Text; L: String;
Begin
 LoadRecipe := False;
 {$I-}
 Assign(F, FN); Reset(F);
 {$I+}
 If IOResult <> 0 Then Begin
  If Not Quiet Then ErrBox('Erreur', 'Impossible de lire ' + FN);
  Exit;
 End;
 ReadLn(F, L);
 If Copy(L, 1, 15) <> 'CEMGEMS-RECETTE' Then Begin
  Close(F);
  If Not Quiet Then ShowMessage('Erreur', 'Ce fichier n''est pas une recette CEMGEMS.');
  Exit;
 End;
 IOErr := False;
 RecipeIO(F, False);
 Close(F);
 If (IOErr) And Not Quiet Then ShowMessage('Recette', 'Fichier incomplet : certaines valeurs sont inchang'#130'es.');
 If HydN > MAXSTEP Then HydN := MAXSTEP;
 If MixN > MAXSTEP Then MixN := MAXSTEP;
 If ExtN > MAXSTEP - 1 Then ExtN := MAXSTEP - 1;
 If CarbN > MAXSTEP - 1 Then CarbN := MAXSTEP - 1;
 If (ProcSel < 0) Or (ProcSel > PR_SALT) Then ProcSel := PR_HYD;
 KinValid := False;
 NRes := 0; CurStep := 0;
 ProjName := FN; Modified := False;
 StatusMsg := 'Recette charg'#130'e : ' + FN;
 LoadRecipe := True;
End;

{ OS2-ZERO : OS2PC coupe le resultat d'une concatenation de chaines
  courtes a 254 caracteres (Turbo Pascal et Free Pascal : 255) ; l'en-tete
  du CSV depasse 255 caracteres et l'original le coupe a 255 : il est
  donc allonge caractere par caractere pour donner le meme fichier. }
Procedure SAdd(Var S: String; Const P: String);
Var I: Integer;
Begin
 For I := 1 To Length(P) Do
  If Length(S) < 255 Then Begin
   S[0] := Chr(Length(S) + 1);
   S[Length(S)] := P[I];
  End;
End;

Procedure ExportResultsCSV(Const FN: String);
Var F: Text; I, K: Integer; Row: ^TRow; S: String;
Begin
 If NRes < 1 Then Begin ErrBox('Resultats', 'Aucun resultat a exporter.'); Exit; End;
 {$I-}
 Assign(F, FN); Rewrite(F);
 {$I+}
 If IOResult <> 0 Then Begin ErrBox('Erreur', 'Impossible d''ecrire ' + FN); Exit; End;
 S := 'x;pH;force_ionique;eau_libre_g;porosite_pct;volume_total_cm3;chaleur_J_g;Ca_SiCSH';
 For K := 0 To NIT - 1 Do SAdd(S, ';' + ItemName(K) + '_g');
 For K := 0 To 9 Do SAdd(S, ';' + MName[C_CA + K] + '_mmol_kg');
 WriteLn(F, S);
 For I := 0 To NRes - 1 Do Begin
  Row := @Res^[I];
  Write(F, ResX[I]:0:5, ';', Row^[RI_PH]:0:4, ';', Row^[RI_ION]:0:5, ';', Row^[RI_WF]:0:4, ';',
        Row^[RI_POR]:0:3, ';', Row^[RI_VT]:0:3, ';', Row^[RI_HEAT]:0:2, ';', Row^[RI_CS]:0:3);
  For K := 0 To NIT - 1 Do Write(F, ';', ItemVal(I, K, True):0:4);
  For K := 0 To 9 Do Write(F, ';', Row^[RI_EL + K]:0:5);
  WriteLn(F);
 End;
 Close(F);
 StatusMsg := 'R'#130'sultats export'#130's : ' + FN;
End;

Const
 VgaRGB : Array[0..15, 0..2] Of Byte = (
  (0, 0, 0), (0, 0, 170), (0, 170, 0), (0, 170, 170), (170, 0, 0), (170, 0, 170),
  (170, 85, 0), (170, 170, 170), (85, 85, 85), (85, 85, 255), (85, 255, 85),
  (85, 255, 255), (255, 85, 85), (255, 85, 255), (255, 255, 85), (255, 255, 255));

{ exporte la zone du graphique principal en BMP 24 bits }
Procedure ExportChartBMP(Const FN: String);
Var
 F: File; W, H, RowBytes, X, Y: Integer; Row: Array[0..1299] Of Byte;
 Hd: Array[0..53] Of Byte; Sz: LongInt; C: Word;
 Procedure PutL(Off: Integer; V: LongInt);
 Begin Hd[Off] := V And 255; Hd[Off + 1] := (V Shr 8) And 255; Hd[Off + 2] := (V Shr 16) And 255; Hd[Off + 3] := (V Shr 24) And 255; End;
Begin
 W := VX1 - VX0 + 1; H := VY1 - VY0 + 1;
 RowBytes := ((W * 3 + 3) Div 4) * 4;
 {$I-}
 Assign(F, FN); Rewrite(F, 1);
 {$I+}
 If IOResult <> 0 Then Begin ShowMessage('Erreur', 'Impossible d'''#130'crire ' + FN); Exit; End;
 FillChar(Hd, SizeOf(Hd), 0);
 Hd[0] := Ord('B'); Hd[1] := Ord('M');
 Sz := 54 + LongInt(RowBytes) * H;
 PutL(2, Sz); PutL(10, 54); PutL(14, 40); PutL(18, W); PutL(22, H);
 Hd[26] := 1; Hd[28] := 24; PutL(34, LongInt(RowBytes) * H);
 BlockWrite(F, Hd, 54);
 HideMouseCursor;
 For Y := VY1 Downto VY0 Do Begin
  FillChar(Row, SizeOf(Row), 0);
  For X := 0 To W - 1 Do Begin
   C := GetPixel(VX0 + X, Y) And 15;
   Row[X * 3] := VgaRGB[C, 2]; Row[X * 3 + 1] := VgaRGB[C, 1]; Row[X * 3 + 2] := VgaRGB[C, 0];
  End;
  BlockWrite(F, Row, RowBytes);
 End;
 ShowMouseCursor;
 Close(F);
 StatusMsg := 'Graphique export'#130' : ' + FN;
End;

{ --------------------------------------------------------------------- }
{ Aide                                                                    }
{ --------------------------------------------------------------------- }

Procedure ShowHelp;
Begin
 TClear;
 TAdd('CEMGEMS Clone - mod'#130'lisation thermodynamique des mat'#130'riaux cimentaires');
 TAdd('');
 TAdd('Marche '#133' suivre');
 TAdd(' 1. Recette : choisir le ciment, les ajouts cimentaires (cendres');
 TAdd('    volantes, laitier, fum'#130'e de silice, calcaire, argile calcin'#130'e),');
 TAdd('    le rapport eau/liant, la temp'#130'rature et l'''#131'ge.');
 TAdd(' 2. Processus : lancer un calcul. Chaque '#130'tape est un '#130'quilibre');
 TAdd('    complet (minimisation de l'''#130'nergie libre de Gibbs, 12 composants).');
 TAdd(' 3. R'#130'sultats : assemblage de phases, solution interstitielle,');
 TAdd('    graphiques.');
 TAdd('');
 TAdd('Processus');
 TAdd(' Equilibre     un seul '#130'quilibre '#133' l'''#131'ge donn'#130' (Parrot-Killoh).');
 TAdd(' Hydratation   '#130'quilibre '#133' des '#131'ges croissants ; degr'#130's de');
 TAdd('               r'#130'action du clinker (Parrot-Killoh) et des ajouts');
 TAdd('               (lois exponentielles).');
 TAdd(' M'#130'lange       balayage de E/L ou du taux d''un ajout.');
 TAdd(' Lixiviation   la solution est renouvel'#130'e par de l''eau pure '#133);
 TAdd('               chaque pas : dissolution des alcalis, de la');
 TAdd('               portlandite puis du C-S-H.');
 TAdd(' Carbonatation du CO2 est ajout'#130' au syst'#138'me ferm'#130' : portlandite,');
 TAdd('               C-S-H, AFm sont carbonat'#130's (calcite, gel de silice,');
 TAdd('               gibbsite).');
 TAdd(' Sels          renouvellement par une solution saline (NaCl, Na2SO4,');
 TAdd('               MgSO4, MgCl2, CaCl2, Na2CO3, NaOH) : sel de Friedel,');
 TAdd('               ettringite, gypse.');
 TAdd('');
 TAdd('Mod'#138'le');
 TAdd(' Composants : H2O, H+, Ca, Si, Al, Fe, S, K, Na, Mg, C, Cl. Phase');
 TAdd(' aqueuse de 33 esp'#138'ces avec coefficients d''activit'#130' de');
 TAdd(' Truesdell-Jones. Phases solides : C-S-H (solution solide '#133' 4 p'#147'les),');
 TAdd(' portlandite, ettringite, monosulfate, mono/h'#130'micarbonate, sel de');
 TAdd(' Friedel, stratlingite, hydrogrenats, hydrotalcite, brucite, gypse,');
 TAdd(' calcite, gibbsite, silice, ferrihydrite.');
 TAdd(' Les constantes sont des valeurs indicatives inspir'#130'es de Cemdata18 ;');
 TAdd(' le C-S-H est calibr'#130' sur sa courbe de solubilit'#130'. Les alcalis sont');
 TAdd(' fix'#130's sur le C-S-H par un coefficient de distribution');
 TAdd(' Rd = Rd1 exp(-3 (Ca/Si - 1)).');
 TAdd(' Mod'#138'le p'#130'dagogique : ne remplace pas GEMS.');
 TAdd('');
 TAdd('Raccourcis');
 TAdd(' F1 aide  F2 formulation  F3 phases  F4 solution  F5 '#130'quilibre');
 TAdd(' F6 hydratation  F7 graphiques  F8 aires empil'#130'es  F10 menus');
 TAdd(' Gauche/Droite : '#130'tape pr'#130'c'#130'dente ou suivante ; D'#130'but/Fin');
 TAdd(' Espace : masse ou volume ; Ctrl+N nouvelle, Ctrl+O ouvrir,');
 TAdd(' Ctrl+S enregistrer ; Alt+X quitter ; Echap interrompt un calcul');
 TAdd('');
 TAdd('Sous OS2-Zero, les calculs rendent la main au Presentation Manager :');
 TAdd('le bureau reste utilisable et les menus sont gris'#130's pendant le');
 TAdd('calcul. Un clic sur une barre du graphique choisit l'''#130'tape montr'#130'e.');
 TAdd('');
 TAdd('Mode lot : CEMGEMS /B [recette.CGM] [sortie.CSV]');
 TAdd('Essai    : CEMGEMS /TEST [recette.CGM]  (r'#130'sultats sur COM1)');
 TView('Aide de CEMGEMS');
End;

Procedure ShowAbout;
Begin
 ShowMessage('A propos de CEMGEMS', 'CEMGEMS Clone ' + PROG_VERSION + '|Clone de CemGEMS (cemgems.org)|' +
   'Mod'#130'lisation thermodynamique des ciments|Sylvain Maltais - www.gladir.com/ciment-0|' +
   'Version pour OS2-Zero (Presentation Manager)');
End;

{ --------------------------------------------------------------------- }
{ Definition des menus                                                   }
{ --------------------------------------------------------------------- }

Procedure ZeroMenu(Var M: TMenu);
Var I: Integer;
Begin
 For I := 0 To MAX_MENU_ITEMS - 1 Do Begin
  M.Items[I].Caption := '';
  M.Items[I].Shortcut := '';
  M.Items[I].Enabled := True;
  M.Items[I].Checked := False;
  M.Items[I].Separator := False;
 End;
End;

Procedure MI(Var Mn: TMenu; Idx: Integer; Const Cap, Sc: String);
Begin
 Mn.Items[Idx].Caption := Cap;
 Mn.Items[Idx].Shortcut := Sc;
End;

Procedure MS(Var Mn: TMenu; Idx: Integer);
Begin
 Mn.Items[Idx].Separator := True;
End;

Procedure InitMenus;
Var I: Integer;
Begin
 { Fichier }
 ZeroMenu(Menus[MENU_FILE]);
 Menus[MENU_FILE].Title := 'Fichier';
 Menus[MENU_FILE].ItemCount := 9;
 MI(Menus[MENU_FILE], 0, 'Nouvelle recette', 'Ctrl+N');
 MI(Menus[MENU_FILE], 1, 'Ouvrir une recette...', 'Ctrl+O');
 MI(Menus[MENU_FILE], 2, 'Enregistrer la recette', 'Ctrl+S');
 MI(Menus[MENU_FILE], 3, 'Enregistrer sous...', '');
 MS(Menus[MENU_FILE], 4);
 MI(Menus[MENU_FILE], 5, 'Exporter les r'#130'sultats (CSV)...', '');
 MI(Menus[MENU_FILE], 6, 'Exporter le graphique (BMP)...', '');
 MS(Menus[MENU_FILE], 7);
 MI(Menus[MENU_FILE], 8, 'Quitter', 'Alt+X');
 { Recette }
 ZeroMenu(Menus[MENU_REC]);
 Menus[MENU_REC].Title := 'Recette';
 Menus[MENU_REC].ItemCount := 11;
 MI(Menus[MENU_REC], 0, 'Formulation (E/L, T, '#131'ge)...', 'F2');
 MI(Menus[MENU_REC], 1, 'Ciment...', '');
 For I := 0 To NSC - 1 Do MI(Menus[MENU_REC], 2 + I, SCNames[I] + '...', '');
 MS(Menus[MENU_REC], 7);
 MI(Menus[MENU_REC], 8, 'Cin'#130'tique de r'#130'action...', '');
 MS(Menus[MENU_REC], 9);
 MI(Menus[MENU_REC], 10, 'Bilan d''oxydes de la recette', '');
 { Processus }
 ZeroMenu(Menus[MENU_PROC]);
 Menus[MENU_PROC].Title := 'Processus';
 Menus[MENU_PROC].ItemCount := 6;
 MI(Menus[MENU_PROC], 0, 'Equilibre '#133' l'''#131'ge donn'#130, 'F5');
 MI(Menus[MENU_PROC], 1, 'Hydratation...', 'F6');
 MI(Menus[MENU_PROC], 2, 'M'#130'lange (balayage)...', '');
 MI(Menus[MENU_PROC], 3, 'Lixiviation...', '');
 MI(Menus[MENU_PROC], 4, 'Carbonatation...', '');
 MI(Menus[MENU_PROC], 5, 'P'#130'n'#130'tration de sels...', '');
 { Resultats }
 ZeroMenu(Menus[MENU_RES]);
 Menus[MENU_RES].Title := 'R'#130'sultats';
 Menus[MENU_RES].ItemCount := 6;
 MI(Menus[MENU_RES], 0, 'Assemblage de phases', 'F3');
 MI(Menus[MENU_RES], 1, 'Solution interstitielle', 'F4');
 MI(Menus[MENU_RES], 2, 'Tableau des '#130'tapes', '');
 MS(Menus[MENU_RES], 3);
 MI(Menus[MENU_RES], 4, 'Graphiques...', 'F7');
 MI(Menus[MENU_RES], 5, 'Aires empil'#130'es des phases', 'F8');
 { Vue }
 ZeroMenu(Menus[MENU_VIEW]);
 Menus[MENU_VIEW].Title := 'Vue';
 Menus[MENU_VIEW].ItemCount := 7;
 MI(Menus[MENU_VIEW], 0, 'Etape suivante', 'Droite');
 MI(Menus[MENU_VIEW], 1, 'Etape pr'#130'c'#130'dente', 'Gauche');
 MI(Menus[MENU_VIEW], 2, 'Premi'#138're '#130'tape', 'D'#130'but');
 MI(Menus[MENU_VIEW], 3, 'Derni'#138're '#130'tape', 'Fin');
 MS(Menus[MENU_VIEW], 4);
 MI(Menus[MENU_VIEW], 5, 'Empilement en masse (g)', '');
 MI(Menus[MENU_VIEW], 6, 'Empilement en volume (cm3)', '');
 { Base de donnees }
 ZeroMenu(Menus[MENU_DB]);
 Menus[MENU_DB].Title := 'Base donn'#130'es';
 Menus[MENU_DB].ItemCount := 2;
 MI(Menus[MENU_DB], 0, 'Phases solides', '');
 MI(Menus[MENU_DB], 1, 'Esp'#138'ces aqueuses', '');
 { Outils }
 ZeroMenu(Menus[MENU_TOOLS]);
 Menus[MENU_TOOLS].Title := 'Outils';
 Menus[MENU_TOOLS].ItemCount := 3;
 MI(Menus[MENU_TOOLS], 0, 'Calculateur de Bogue...', '');
 MI(Menus[MENU_TOOLS], 1, 'Valeurs par d'#130'faut', '');
 MI(Menus[MENU_TOOLS], 2, 'V'#130'rification du moteur', '');
 { Aide }
 ZeroMenu(Menus[MENU_HELP]);
 Menus[MENU_HELP].Title := 'Aide';
 Menus[MENU_HELP].ItemCount := 3;
 MI(Menus[MENU_HELP], 0, 'Aide', 'F1');
 MI(Menus[MENU_HELP], 1, 'Mode lot (ligne de commande)', '');
 MI(Menus[MENU_HELP], 2, 'A propos de CEMGEMS', '');
End;

Procedure UpdateMenuChecks;
Var I: Integer;
Begin
 Menus[MENU_VIEW].Items[5].Checked := MassMode;
 Menus[MENU_VIEW].Items[6].Checked := Not MassMode;
 For I := 0 To 3 Do Menus[MENU_VIEW].Items[I].Enabled := NRes > 0;
 For I := 0 To 2 Do Menus[MENU_RES].Items[I].Enabled := NRes > 0;
 Menus[MENU_RES].Items[4].Enabled := NRes > 0;
 Menus[MENU_RES].Items[5].Enabled := NRes > 0;
 Menus[MENU_FILE].Items[5].Enabled := NRes > 0;
 Menus[MENU_FILE].Items[6].Enabled := NRes > 0;
End;

{ OS2-ZERO : barre de menus de PM construite a partir des menus d'origine ;
  choix I du menu M = commande 100 + 32 * M + I, sous-menu = 900 + M ;
  mnemonique = premiere lettre du titre qui n'est pas deja prise
  (Fichier, Recette, Processus, Resultats -> s, Vue, Base, Outils, Aide :
  Alt+X reste libre pour Quitter) }
Procedure BuildMenuBar;
Var M, I, K, H0, H1 : Integer; S, Lb : String; Mn : Boolean;
Begin
 MenuLen := 0; MnemoKeys := ''; H0 := MnOpen;
 For M := 0 To NUM_MENUS - 1 Do Begin
  S := Menus[M].Title; Lb := ''; Mn := False;
  For K := 1 To Length(S) Do Begin
   If (Not Mn) And (UpCase(S[K]) >= 'A') And (UpCase(S[K]) <= 'Z') And
      (Pos(UpCase(S[K]), MnemoKeys) = 0) Then Begin
    Lb := Lb + '~'; MnemoKeys := MnemoKeys + UpCase(S[K]); Mn := True; End;
   Lb := Lb + S[K];
  End;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 900 + M, Lb);
  H1 := MnOpen;
  For I := 0 To Menus[M].ItemCount - 1 Do
   If Menus[M].Items[I].Separator Then MnItem(MIS_SEPARATOR, 0, 100 + 32 * M + I, '')
   Else Begin
    S := Menus[M].Items[I].Caption;
    If Menus[M].Items[I].Shortcut <> '' Then S := S + #9 + Menus[M].Items[I].Shortcut;
    MnItem(MIS_TEXT, 0, 100 + 32 * M + I, S);
   End;
  MnClose(H1, Menus[M].ItemCount);
 End;
 MnClose(H0, NUM_MENUS);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

{ WM_INITMENU : coches et choix grises mis a jour a l'ouverture du menu ;
  pendant un calcul (Busy), tous les choix sont grises (Echap ou la
  fermeture de la fenetre interrompent le calcul) }
Procedure MenuInit(M : LongInt);
Var I : Integer;
Begin
 M := M - 900;
 If (M < 0) Or (M >= NUM_MENUS) Then Exit;
 UpdateMenuChecks;
 For I := 0 To Menus[M].ItemCount - 1 Do
  If Not Menus[M].Items[I].Separator Then Begin
   MnAttr(100 + 32 * M + I, MIA_CHECKED, Menus[M].Items[I].Checked);
   MnAttr(100 + 32 * M + I, MIA_DISABLED, Busy Or Not Menus[M].Items[I].Enabled);
  End;
End;

{ --------------------------------------------------------------------- }
{ Commandes                                                              }
{ --------------------------------------------------------------------- }

Function ConfirmDiscard: Boolean;
Begin
 ConfirmDiscard := True;
 If Modified Then
  ConfirmDiscard := ConfirmBox('Recette modifi'#130'e', 'Les modifications non enregistr'#130'es seront|perdues. Continuer ?');
End;

Procedure DoNew;
Begin
 If Not ConfirmDiscard Then Exit;
 DefaultAll;
 ProjName := ''; Modified := False; ProcSel := PR_HYD;
 StatusMsg := 'Nouvelle recette';
 NeedRedraw := True;
End;

Procedure DoOpen;
Var FN: String;
Begin
 If Not ConfirmDiscard Then Exit;
 FN := '';
 If FileOpenDialog('Ouvrir une recette', FN, '*.CGM') Then
  If LoadRecipe(FN, False) Then ;
 NeedRedraw := True;
End;

Procedure DoSaveAs;
Var FN: String;
Begin
 FN := ProjName;
 If FN = '' Then FN := 'RECETTE.CGM';
 If FileSaveDialog('Enregistrer la recette', FN) Then Begin
  If ExtractExt(FN) = '' Then FN := FN + '.CGM';
  If SaveRecipe(FN) Then ;
 End;
End;

Procedure DoSave;
Begin
 If ProjName = '' Then DoSaveAs
 Else If SaveRecipe(ProjName) Then ;
End;

Procedure DoExportCSV;
Var FN: String;
Begin
 If NRes < 1 Then Exit;
 FN := 'RESULTAT.CSV';
 If FileSaveDialog('Exporter les r'#130'sultats (CSV)', FN) Then Begin
  If ExtractExt(FN) = '' Then FN := FN + '.CSV';
  ExportResultsCSV(FN);
 End;
End;

Procedure DoExportBMP;
Var FN: String;
Begin
 If NRes < 1 Then Exit;
 FN := 'GRAPHE.BMP';
 If FileSaveDialog('Exporter le graphique (BMP)', FN) Then Begin
  If ExtractExt(FN) = '' Then FN := FN + '.BMP';
  ExportChartBMP(FN);
 End;
End;

Procedure StepTo(N: Integer);
Begin
 If NRes < 1 Then Exit;
 If N < 0 Then N := 0;
 If N > NRes - 1 Then N := NRes - 1;
 CurStep := N;
 NeedRedraw := True;
End;

Procedure ToggleUnit;
Begin
 MassMode := Not MassMode;
 NeedRedraw := True;
End;

Procedure DispatchMenu(M, I: Integer);
Begin
 If Busy Then Exit;                { OS2-ZERO : pas de commande pendant un calcul }
 UpdateMenuChecks;
 RedrawAll;
 NeedRedraw := True;
 Case M Of
  MENU_FILE: Case I Of
   0: DoNew;
   1: DoOpen;
   2: DoSave;
   3: DoSaveAs;
   5: DoExportCSV;
   6: DoExportBMP;
   8: If ConfirmDiscard Then Running := False;
  End;
  MENU_REC: Case I Of
   0: FormDialog;
   1: CementDialog;
   2, 3, 4, 5, 6: ScmDialog(I - 2);
   8: PKDialog;
   10: ShowOxides;
  End;
  MENU_PROC: Case I Of
   0: DoEquilibrium;
   1: DoHydration;
   2: DoMix;
   3: DoRenewal(PR_LEACH);
   4: DoCarbonation;
   5: DoRenewal(PR_SALT);
  End;
  MENU_RES: Case I Of
   0: ShowPhaseTable;
   1: ShowSolution;
   2: ShowStepsTable;
   4: GraphMenu;
   5: StackedAreaDialog;
  End;
  MENU_VIEW: Case I Of
   0: StepTo(CurStep + 1);
   1: StepTo(CurStep - 1);
   2: StepTo(0);
   3: StepTo(NRes - 1);
   5: Begin MassMode := True; NeedRedraw := True; End;
   6: Begin MassMode := False; NeedRedraw := True; End;
  End;
  MENU_DB: Case I Of
   0: ShowPhaseDB;
   1: ShowSpeciesDB;
  End;
  MENU_TOOLS: Case I Of
   0: BogueDialog;
   1: If ConfirmBox('Valeurs par d'#130'faut', 'Restaurer tous les param'#138'tres par d'#130'faut ?|(les r'#130'sultats sont effac'#130's)') Then Begin
     DefaultAll; ProcSel := PR_HYD; Modified := True;
    End;
   2: SelfTest;
  End;
  MENU_HELP: Case I Of
   0: ShowHelp;
   1: Begin
    TClear;
    TAdd('Mode lot (sans interface) :');
    TAdd('');
    TAdd('   CEMGEMS /B [recette.CGM] [sortie.CSV]');
    TAdd('');
    TAdd('Charge la recette (ou les valeurs par d'#130'faut), ex'#130'cute le dernier');
    TAdd('processus enregistr'#130' dans la recette (hydratation par d'#130'faut) et');
    TAdd(''#130'crit les r'#130'sultats au format CSV.');
    TAdd('');
    TAdd('   CEMGEMS /TEST [recette.CGM]');
    TAdd('');
    TAdd('Essai automatique (OS2-Zero) : calcule la recette (CEMI.CGM par');
    TAdd('d'#130'faut) et '#130'crit les r'#130'sultats (format du CSV), l''assemblage');
    TAdd('de phases et l''auto-test du moteur sur le port s'#130'rie COM1.');
    TView('Mode lot');
   End;
   2: ShowAbout;
  End;
 End;
End;

Procedure DoToolbar(Id: Integer);
Begin
 Case Id Of
  TB_FORM: FormDialog;
  TB_CEM: CementDialog;
  TB_EQ: DoEquilibrium;
  TB_HYD: DoHydration;
  TB_MIX: DoMix;
  TB_LEA: DoRenewal(PR_LEACH);
  TB_CARB: DoCarbonation;
  TB_SALT: DoRenewal(PR_SALT);
  TB_PHA: ShowPhaseTable;
  TB_SOL: ShowSolution;
  TB_GRA: GraphMenu;
  TB_AREA: StackedAreaDialog;
  TB_UNIT: ToggleUnit;
  TB_PREV: StepTo(CurStep - 1);
  TB_NEXT: StepTo(CurStep + 1);
  TB_HELP: ShowHelp;
 End;
End;

{ --------------------------------------------------------------------- }
{ Clavier et souris                                                      }
{ --------------------------------------------------------------------- }

{ OS2-ZERO : la barre de menus est celle de PM (F10, Alt + lettre,
  souris) : HandleKey ne traite plus que les raccourcis de l'original. }
Procedure HandleKey;
Var K: Char;
Begin
 K := ReadKey;
 If K = #0 Then Begin
  K := ReadKey;
  Case K Of
   #59: ShowHelp;
   #60: FormDialog;
   #61: ShowPhaseTable;
   #62: ShowSolution;
   #63: DoEquilibrium;
   #64: DoHydration;
   #65: GraphMenu;
   #66: If NRes > 0 Then StackedAreaDialog;
   #45: Begin If ConfirmDiscard Then Running := False; End;
   #75, #73: StepTo(CurStep - 1);
   #77, #81: StepTo(CurStep + 1);
   #71: StepTo(0);
   #79: StepTo(NRes - 1);
  End;
  NeedRedraw := True;
  Exit;
 End;
 Case K Of
  #14: DoNew;
  #15: DoOpen;
  #19: DoSave;
  #17: Begin If ConfirmDiscard Then Running := False; End;
  ' ': ToggleUnit;
 End;
 NeedRedraw := True;
End;

Procedure HoverInfo;
Var I, X1, X2: Integer;
Begin
 If NRes < 1 Then Exit;
 If (MouseX < StackX0) Or (MouseX > StackX1) Or (MouseY < VY0) Or (MouseY > VY1) Then Exit;
 For I := 0 To NBar - 1 Do Begin
  X1 := BarX(I);
  If NBar <= 1 Then X2 := StackX1 Else X2 := BarX(I + 1) - 2;
  If (MouseX >= X1) And (MouseX <= X2 + 1) Then Begin
   StatusMsg := 'Etape ' + IStr(I + 1) + ' : x = ' + RTrim(ResX[I], 3) + '   pH ' + RStr(Res^[I][RI_PH], 2) +
                '   (clic : s'#130'lectionner)';
   HideMouseCursor; DrawStatusBar; ShowMouseCursor;
   Exit;
  End;
 End;
End;

Procedure ClickChart;
Var I, X1, X2: Integer;
Begin
 If NRes < 1 Then Exit;
 For I := 0 To NBar - 1 Do Begin
  X1 := BarX(I);
  If NBar <= 1 Then X2 := StackX1 Else X2 := BarX(I + 1) - 2;
  If (MouseX >= X1) And (MouseX <= X2 + 1) Then Begin StepTo(I); Exit; End;
 End;
End;

{ OS2-ZERO : plus de menus dessines a suivre a la souris ; restent l'aide
  de la barre d'outils et des barres du graphique (barre d'etat) et les
  clics sur la barre d'outils et sur le graphique }
Procedure HandleMouse;
Var
 T : Integer;
 LeftDown, OldLeft, Moved : Boolean;
Begin
 GetMouseLocal(MouseX, MouseY, MouseButtons);
 LeftDown := (MouseButtons And 1) <> 0;
 OldLeft := (OldMouseButtons And 1) <> 0;
 Moved := (MouseX <> OldMouseX) Or (MouseY <> OldMouseY);
 If Moved Then Begin
  T := ToolbarHit(MouseX, MouseY);
  If T >= 0 Then Begin
   If StatusMsg <> TBHint[T] Then Begin StatusMsg := TBHint[T]; HideMouseCursor; DrawStatusBar; ShowMouseCursor; End;
  End
  Else HoverInfo;
 End;
 If LeftDown And Not OldLeft Then Begin
  If (MouseY >= MENUBAR_H) And (MouseY < MENUBAR_H + TOOLBAR_H) Then Begin
   T := ToolbarHit(MouseX, MouseY);
   If (T >= 0) And TBEnabled(TBId[T]) Then Begin
    DoToolbar(TBId[T]);
    NeedRedraw := True;
   End;
  End
  Else If (MouseX >= VX0) And (MouseX <= VX1) And (MouseY >= VY0) And (MouseY <= VY1) Then ClickChart;
 End;
 OldMouseButtons := MouseButtons;
 OldMouseX := MouseX; OldMouseY := MouseY;
End;

{ --------------------------------------------------------------------- }
{ Repertoire des exemples (recettes .CGM) : C:\CEMGEMS, sur le lecteur du programme.
  Les exemples ne sont plus a la racine du disque : lance sans fichier
  (bureau), le programme se place dans ce repertoire, et la boite Ouvrir
  montre directement ses fichiers ; en mode /TEST ou en ligne de
  commande, un nom de fichier relatif absent du repertoire courant est
  cherche dans ce repertoire (SmpFile).                                 }
{ --------------------------------------------------------------------- }
{$I-}                    { SmpFile et SmpGo lisent IOResult }
Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\CEMGEMS';
End;

Function SmpFile(N : String) : String;
Var F : File;
Begin
 SmpFile := N;
 If (N = '') Or (Pos('\', N) > 0) Or (Pos('/', N) > 0) Or (Pos(':', N) > 0) Then Exit;
 Assign(F, N);
 Reset(F, 1);
 If IOResult = 0 Then Close(F) Else SmpFile := SmpDir + '\' + N;
End;

Procedure SmpGo;
Begin
 ChDir(SmpDir);
 If IOResult <> 0 Then ;
End;
{$I+}

{ --------------------------------------------------------------------- }
{ Mode lot                                                               }
{ --------------------------------------------------------------------- }

Procedure BatchRun;
Var Prj, Outf: String;
Begin
 BatchMode := True;
 Prj := ''; Outf := 'CEMGEMS.CSV';
 If ParamCount >= 2 Then Prj := ParamStr(2);
 If ParamCount >= 3 Then Outf := ParamStr(3);
 If (Prj <> '') And (UpStr(ExtractExt(Prj)) = '.CSV') Then Begin Outf := Prj; Prj := ''; End;
 If Prj <> '' Then Begin
  If Not FileOK(SmpFile(Prj)) Then Begin WriteLn('Recette introuvable : ', Prj); Halt(1); End;
  If Not LoadRecipe(SmpFile(Prj), True) Then Begin WriteLn('Recette invalide : ', Prj); Halt(1); End;
  If ParamCount < 3 Then Outf := ChangeExt(Prj, '.CSV');
 End;
 WriteLn('CEMGEMS - mode lot');
 WriteLn('Ciment : ', Cem.Name, '  E/L = ', WB:0:3, '  T = ', TempC:0:1, ' C  age = ', AgeD:0:1, ' j');
 Case ProcSel Of
  PR_EQ: RunEquilibrium;
  PR_MIX: RunMix;
  PR_LEACH, PR_SALT: RunRenewal(ProcSel);
  PR_CARB: RunCarbonation;
 Else RunHydration;
 End;
 WriteLn('Processus : ', ProcName(ResKind), ', ', NRes, ' etape(s)');
 If NRes > 0 Then
  WriteLn('Dernier equilibre : pH = ', Res^[NRes - 1][RI_PH]:0:2, '  porosite = ', Res^[NRes - 1][RI_POR]:0:1, ' %');
 ExportResultsCSV(Outf);
 WriteLn('Resultats : ', Outf);
End;

{ --------------------------------------------------------------------- }
{ OS2-ZERO : essai automatique (CEMGEMS /TEST), resultats sur COM1      }
{ --------------------------------------------------------------------- }
{ Charge une recette (CEMI.CGM par defaut), execute son processus comme }
{ le mode lot et ecrit sur le port serie COM1 :                         }
{  - les lignes du fichier CSV des resultats (meme en-tete, memes       }
{    nombres, meme format que ExportResultsCSV) : "H " pour l'en-tete,  }
{    "R " pour une etape ; une ligne trop longue continue sur des       }
{    lignes "+ " (les recoller donne la ligne du CSV) ;                 }
{  - l'assemblage de phases de la derniere etape ;                      }
{  - l'auto-test du moteur (portlandite dans l'eau pure) ;              }
{  - la duree.                                                          }
{ On peut ainsi comparer avec le CSV de l'original (CEMGEMS /B).        }

Procedure TLog(S : String);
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

Function FStr(V: Real; D: Integer): String;
Var P: String;
Begin
 Str(V:0:D, P);
 FStr := P;
End;

{ ajoute P a la ligne S ; ligne pleine : envoyee, la suite sur "+ " }
Procedure TPut(Var S: String; Const P: String);
Begin
 If Length(S) + Length(P) > 200 Then Begin TLog(S); S := '+ '; End;
 S := S + P;
End;

Procedure RunTests;
Var
 Prj, S, Msg : String; T0 : LongInt; I, K : Integer; Row : ^TRow; T : TVec;
Begin
 BatchMode := True;
 T0 := NowMs;
 TLog('CEMGEMS /TEST : debut');
 Prj := 'CEMI.CGM';
 If ParamCount >= 2 Then Prj := ParamStr(2);
 If FileOK(SmpFile(Prj)) And LoadRecipe(SmpFile(Prj), True) Then
  TLog('recette ' + Prj + ' chargee : ' + Cem.Name + ' ; E/L = ' + RStr(WB, 3) +
       ' ; T = ' + RStr(TempC, 1) + ' C ; processus ' + IStr(ProcSel))
 Else TLog('recette ' + Prj + ' absente ou invalide : valeurs par defaut');
 Case ProcSel Of
  PR_EQ: RunEquilibrium;
  PR_MIX: RunMix;
  PR_LEACH, PR_SALT: RunRenewal(ProcSel);
  PR_CARB: RunCarbonation;
 Else RunHydration;
 End;
 TLog('processus ' + IStr(ResKind) + ' : ' + IStr(NRes) + ' etape(s) en ' + IStr(NowMs - T0) + ' ms');
 { en-tete et lignes du CSV ; l'en-tete est construit comme dans
   ExportResultsCSV (SAdd : coupe a 255 caracteres, comme le fichier de
   l'original) }
 S := 'x;pH;force_ionique;eau_libre_g;porosite_pct;volume_total_cm3;chaleur_J_g;Ca_SiCSH';
 For K := 0 To NIT - 1 Do SAdd(S, ';' + ItemName(K) + '_g');
 For K := 0 To 9 Do SAdd(S, ';' + MName[C_CA + K] + '_mmol_kg');
 TLog('H ' + Copy(S, 1, 150));
 If Length(S) > 150 Then TLog('+ ' + Copy(S, 151, 150));
 For I := 0 To NRes - 1 Do Begin
  Row := @Res^[I];
  S := 'R ';
  TPut(S, FStr(ResX[I], 5)); TPut(S, ';' + FStr(Row^[RI_PH], 4));
  TPut(S, ';' + FStr(Row^[RI_ION], 5)); TPut(S, ';' + FStr(Row^[RI_WF], 4));
  TPut(S, ';' + FStr(Row^[RI_POR], 3)); TPut(S, ';' + FStr(Row^[RI_VT], 3));
  TPut(S, ';' + FStr(Row^[RI_HEAT], 2)); TPut(S, ';' + FStr(Row^[RI_CS], 3));
  For K := 0 To NIT - 1 Do TPut(S, ';' + FStr(ItemVal(I, K, True), 4));
  For K := 0 To 9 Do TPut(S, ';' + FStr(Row^[RI_EL + K], 5));
  TLog(S);
 End;
 { assemblage de phases de la derniere etape }
 If NRes > 0 Then Begin
  TLog('derniere etape : pH = ' + FStr(Res^[NRes - 1][RI_PH], 2) + ' ; porosite = ' +
       FStr(Res^[NRes - 1][RI_POR], 1) + ' % ; etat ' + IStr(ResStat[NRes - 1]));
  S := 'phases (g/100 g) :';
  For K := 0 To NIT - 1 Do
   If ItemVal(NRes - 1, K, True) >= 0.005 Then Begin
    If Length(S) > 60 Then Begin TLog(S); S := ' '; End;
    S := S + ' ' + ItemName(K) + '=' + FStr(ItemVal(NRes - 1, K, True), 2);
   End;
  TLog(S);
 End;
 { auto-test du moteur (comme Outils -> Verification du moteur) }
 Msg := CheckDatabase;
 For K := 0 To NM - 1 Do T[K] := 0;
 AddOx(T, 0, 0.0135);
 AddOx(T, 9, 100.0 / MW_WATER);
 HaveWarm := False;
 Equilibrate(T, 25, False);
 If Msg = '' Then TLog('auto-test : base de donnees OK') Else TLog('auto-test : anomalies' + Msg);
 TLog('auto-test : portlandite pH = ' + FStr(-Xs[C_H] / LN10, 3) + ' ; Ca = ' + FStr(AqT[C_CA] * 1000, 2) +
      ' mmol/kg ; I = ' + FStr(IonS, 4) + ' ; ' + EqStatus + ', ' + IStr(EqIter) + ' iterations');
 TLog('duree : ' + IStr(NowMs - T0) + ' ms');
 TLog('CEMGEMS /TEST : fin');
End;

{ --------------------------------------------------------------------- }
{ Initialisation et boucle principale                                    }
{ --------------------------------------------------------------------- }

Procedure InitializeGraphics;
Begin
 InitMenus;                    { barre de menus de PM (OpenWindow) }
 InitBmi;
 OsFrame := 0; OsClient := 0;
 OpenWindow('CEMGEMS', 'CEMGEMS - Mod'#130'lisation thermodynamique des ciments');
 SetColor(White);
 SetLineStyle(0, 0, 1);
 ScreenWidth := GetMaxX + 1;
 ScreenHeight := GetMaxY + 1;
End;

Procedure InitializeAll;
Begin
 InitMenus;
 InitToolbar;
 OldMouseButtons := 0; OldMouseX := -1; OldMouseY := -1;
 ProgPct := -1;
 InitMouseDriver;
 Running := True;
 NeedRedraw := True;
End;

Procedure MainLoop;
Var C: LongInt;
Begin
 RedrawAll;
 While Running Do Begin
  If KeyPressed Then HandleKey;
  { barre de menus de PM }
  While Running And PollCmd(C) Do Begin
   If C = CMD_CLOSE Then DispatchMenu(MENU_FILE, 8)
   Else If (C >= 100) And (C < 100 + 32 * NUM_MENUS) Then
    DispatchMenu((C - 100) Div 32, (C - 100) Mod 32);
   NeedRedraw := True;
  End;
  If Not Running Then Break;
  HandleMouse;
  If NeedRedraw Then RedrawAll;
  Delay(8);
 End;
End;

{ ===================================================================== }
{ Programme principal                                                   }
{ ===================================================================== }

BEGIN
 Res := Nil; Spc := Nil; KinT := Nil; KinA := Nil;
 FbSave := Nil; PicUp := False; Busy := False; UserAbort := False;
 PmTopFr := 0; PmLevel := 0;
 InitDatabase;
 MassMode := False; ProcSel := PR_HYD;
 StatusMsg := ''; ProjName := ''; Modified := False; BatchMode := False;
 NeedRedraw := True; ProgPct := -1; LastShowT := 0;
 DefaultAll;
 AllocResults;
 If (ParamStr(1) = '/?') Or (ParamStr(1) = '--help') Or (ParamStr(1) = '-h') Then Begin
  WriteLn('CEMGEMS - Cette commande permet de modeliser l''equilibre thermodynamique des ciments.');
  WriteLn;
  WriteLn('Syntaxe : CEMGEMS [recette.CGM]');
  WriteLn('          CEMGEMS /B [recette.CGM] [sortie.CSV]');
  WriteLn('          CEMGEMS /TEST [recette.CGM]');
  WriteLn;
  WriteLn(' recette.CGM  Recette a ouvrir');
  WriteLn(' /B           Mode lot : calcule le processus de la recette et ecrit le CSV');
  WriteLn(' /TEST        Essai automatique (CEMI.CGM par defaut), resultats sur COM1');
  Halt;
 End;
 If (UpStr(ParamStr(1)) = '/B') Or (UpStr(ParamStr(1)) = '-B') Then Begin
  BatchRun;
  Halt;
 End;
 If UpStr(ParamStr(1)) = '/TEST' Then Begin
  RunTests;
  Halt;
 End;
 InitializeGraphics;
 InitializeAll;
 SetViewPort(0, 0, ScreenWidth - 1, ScreenHeight - 1, True);
 If ParamCount = 0 Then SmpGo;              { la boite Ouvrir montre C:\CEMGEMS }
 If ParamCount >= 1 Then Begin
  If FileOK(SmpFile(ParamStr(1))) Then Begin
   If LoadRecipe(SmpFile(ParamStr(1)), False) Then ;
  End
  Else StatusMsg := 'Fichier introuvable : ' + ParamStr(1);
 End;
 Modified := False;
 MainLoop;
 Dummy := WinDestroyWindow(OsFrame);
END.
