{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/clonedraw)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CORELDRW - CorailDRAW, logiciel de dessin vectoriel (clone de
                CorelDRAW) pour le Presentation Manager d'OS2-Zero (dossier
                Productivite du bureau).
}

{ Portage vers OS2-Zero (OS2PC -COS2) de CORELDRW.PAS du depot CloneDRAW :
  tout le dessin vectoriel est conserve (objets, courbes de Bezier, outils
  de formes, remplissages, calques, pages, reperes, annuler/retablir) ainsi
  que les formats de fichiers (CDR natif, CorelDRAW 5 a 9, WPG, SVG, PDF,
  EPS, DXF, WMF, EMF, BMP, PCX, PNG, GIF, TIFF, JPEG). Pour OS/2, l'interface
  dessinee par la version DOS est remplacee par les composants de
  Presentation Manager :
   - fenetre de PM avec barre de titre, bordure de redimensionnement et la
     barre de menus de PM (Fichier, Edition, Vue, Page, Organiser, Effets,
     Texte, Outils, Formes, Aide), menu contextuel de PM sur la page ;
   - barre d'icones et boite a outils faites de boutons poussoirs de PM,
     barre de proprietes avec des champs de saisie (X, Y, largeur, hauteur,
     nombre de cotes) et des boutons ;
   - barres de defilement de PM, palette de couleurs, barre d'etat ;
   - boites de dialogue de PM : messages et questions (WinMessageBox),
     saisie, listes de choix, couleurs, fichiers (liste des repertoires et
     des fichiers, types de fichier), gestionnaire de calques, A propos.
  La page et les regles sont dessinees par le moteur de rendu de la version
  DOS dans une image en memoire, montree par GpiDrawBits.

  Parametres : CORELDRW [fichier.cdr|fichier.wpg|...]
               CORELDRW /SAMPLES                 genere les exemples SAMPLES\CORELDRAW
               CORELDRW /CONVERT entree sortie   conversion sans interface
               CORELDRW /TEST                    essais automatiques (resultats sur COM1)

  En-tete de la version d'origine : }


{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/clonedraw)
  @abstract(Target: Turbo Pascal 7, Free Pascal
  @description: Clone de l'application CorelDraw

  Fonctionnalites :
   - Dessin vectoriel : ligne, polyligne, courbe de Bezier, rectangle,
     ellipse, polygone, etoile et texte artistique
   - Outil Pointeur (deplacement, redimensionnement, selection par cadre),
     outil Forme (edition des noeuds), Zoom et Main
   - Remplissage uniforme, degrade, motifs ; contour (couleur, epaisseur,
     style) ; ombre portee et extrusion ; mode Filaments
   - Organisation : ordre, groupes, alignement, distribution, rotation,
     miroirs, conversion en courbes
   - Regles, grille, magnetisme, apercu plein ecran, annuler/retablir
   - Fichiers : CDR/CDT de CorelDRAW 5, 6, 7, 8 et 9 (lecture, y compris les
     fichiers xxx.CD_ compresses KWAJ des disquettes d'installation de la 5) : courbes, formes,
     remplissages unis et degrades, contours, groupes, transformations),
     CDR natif de ce clone (RIFF "CDR4", lecture/ecriture sans perte),
     CorelDRAW 9 (RIFF "CDR9", ecriture), WPG (lecture), SVG (ecriture)

  Notes :
   - Le format "CDR4" ecrit par Enregistrer est propre a ce clone ; il n'est
     pas lisible par CorelDraw. Pour echanger avec CorelDRAW 9, utiliser
     Enregistrer sous... avec le type "CDR 9" ou Fichier > Exporter CorelDRAW 9.
   - Les objets sont dans une liste doublement chainee du tas : leur nombre
     n'est limite que par la memoire (chaque objet garde au plus 7999 noeuds).
   - Lecture CorelDRAW : les courbes composees (plusieurs sous-chemins, avec
     trous, remplissage pair/impair), les degrades radiaux, les bitmaps
     (RVB 24 bits, RVBA 32 bits, 8 bits a palette, 1 bit ; reduits a 400
     points au plus et affiches avec un cube de 144 couleurs tramees) et les
     motifs/textures en couleurs (bitmap en cache pave sur l'objet) sont
     relus ; les motifs a deux couleurs sont remplaces par une trame ; le
     texte est reconstruit de facon approximative (police 8x8, taille
     estimee) ; les angles de degrades, les degrades a plus de deux couleurs
     et certaines lentilles/transparences ne sont pas relus. Les images sont
     conservees par le format CDR natif. Necessite Free Pascal (l'affichage
     des images aussi : en Turbo Pascal 7 un bitmap est un cadre gris).
     Les images occupent les couleurs 112 a 255 de la palette : un document
     qui en contient garde au plus 64 couleurs personnalisees.
   - Un fichier CorelDRAW ouvert n'est jamais ecrase par Enregistrer.

  Ligne de commande :
   CORELDRW [fichier.cdr|fichier.wpg]
   CORELDRW /SAMPLES                 genere les exemples SAMPLES\CORELDRAW
   CORELDRW /CONVERT entree sortie   conversion sans interface (CDR/SVG)
}

Program CORELDRW;

{$R-,S-,I-}
{$IFDEF FPC}
 {$MODE TP}
 {$Q-}
 {$R-}
{$ENDIF}


Const
 { Types d'objets }
 K_LINE=1; K_RECT=2; K_ELLIPSE=3; K_POLY=4; K_POLYLINE=5; K_BEZIER=6; K_TEXT=7; K_BITMAP=8;
 { Types de remplissage }
 FK_NONE=0; FK_SOLID=1; FK_GRADV=2; FK_GRADH=3; FK_PATTERN=4; FK_RADIAL=5; FK_IMAGE=6;
 FK_CONIC=7; FK_SQUARE=8;
 { Outils }
 T_PICK=0; T_SHAPE=1; T_ZOOM=2; T_HAND=3; T_LINE=4; T_POLYLINE=5; T_CURVE=6;
 T_RECT=7; T_ELLIPSE=8; T_POLYGON=9; T_STAR=10; T_TEXT=11; T_BEZIER=12; T_FILLI=13;
 TOOL_COUNT=14;

 MAXPOLY=4000;
 UNDO_MAX=8;
 PAL_COUNT=48;

 { Gabarit de l'interface }
 MENUBAR_H=18;
 ICONBAR_TOP=18; ICONBAR_H=24;
 PROPBAR_TOP=42; PROPBAR_H=20;
 TOOLBOX_W=40;
 RULER_SIZE=12;
 SCROLL_W=12;
 PALETTE_H=20;
 STATUS_H=16;
 MENU_COUNT=10;

 CDR_VERSION=400;

 { Images : maximum, cote maximal conserve (les bitmaps plus grands sont reduits)
   et premier indice du cube de 144 couleurs reserve a leur affichage }
 IMG_MAX=4000;
 IMG_SIDE=400;
 IMG_BASE=112;

 { Marque de rupture : une courbe composee place, entre deux sous-chemins, deux
   noeuds dont X vaut BRK ; le sous-chemin suivant reprend alors sur un
   indice multiple de 3 }
 BRK=-2000000000;

 { Calques, pages, reperes }
 LAYER_N=6;
 PAGE_MAX=20;
 GUIDE_MAX=32;

Type
 TPt=Record X,Y:LongInt; End;
 TPtArr=Array[0..7999] of TPt;
 PPtArr=^TPtArr;
 PObj=^TObj;
 TObj=Record
  Kind:Byte;
  Sel,Closed,Shadow,Extrude:Boolean;
  Group:Integer;
  OutCol,FillCol,FillCol2:Integer;
  FillKind,Pattern,LineStyle:Byte;
  GradX,GradY:ShortInt;   { decalage du centre du degrade radial, en % }
  Img:Integer;            { bitmap (K_BITMAP) ou motif (FK_IMAGE) : indice dans Imgs }
  TileW,TileH:Integer;    { taille du motif, en 1/10 mm }
  Layer,Page:Byte;        { calque (1..LAYER_N) ; page (0 = page maitresse) }
  GradAng:SmallInt;       { angle du degrade lineaire, en degres (sens trigonometrique) }
  Font:Byte;              { texte : 0 police bitmap ; sinon famille (1 Arial, 2 Times, 3 Courier) + 16 gras + 32 italique }
  OutW,TextSize:LongInt;
  N,Cap:Integer;
  Pts:PPtArr;
  Txt:String[60];
  Next,Prev:PObj;
 End;
 PSnap=^TSnap;
 TSnap=Record
  N:LongInt;
  PW,PH:LongInt;
  Head,Tail:PObj;
 End;

Type
 {$IFDEF FPC}
 TImgBuf=Array[0..99999999] of Byte;
 {$ELSE}
 TImgBuf=Array[0..65520] of Byte;
 {$ENDIF}
 PImgBuf=^TImgBuf;
 { Image en couleurs vraies, reduite a IMG_SIDE points au plus ; la ligne du
   haut vient en premier }
 TImage=Record
  W,H:Integer;
  Alpha:Boolean;
  Pix:PImgBuf;          { 3 octets par point : R,V,B }
  A:PImgBuf;            { opacite, 1 octet par point (si Alpha) }
  AR,AG,AB:Byte;        { couleur moyenne }
 End;
 PImage=^TImage;

Var
 Imgs:Array[1..IMG_MAX] of PImage;
 ImgCount:Integer;
 PalTop:Integer;        { premier indice de palette interdit aux couleurs du document }
 ImgPalOn:Boolean;

Var
 { Document }
 ObjHead,ObjTail,CurPtr:PObj;
 ObjCount,CurIdx:LongInt;
 PageW,PageH:LongInt;
 GridSize:LongInt;
 DocName:String;
 Modified:Boolean;
 GroupSeq:Integer;
 UndoList,RedoList:Array[0..UNDO_MAX-1] of PSnap;
 UndoCnt,RedoCnt:Integer;
 ClipSnap:PSnap;

 { Calques, pages, reperes }
 CurPage,PageCnt:Integer;
 EditMaster:Boolean;
 ActLayer:Integer;
 LayerVis,LayerLock,LayerPrn:Array[1..LAYER_N] of Boolean;
 LayerName:Array[1..LAYER_N] of String[16];
 GuideN:Integer;
 GuideHor:Array[0..GUIDE_MAX-1] of Boolean;
 GuidePos:Array[0..GUIDE_MAX-1] of LongInt;
 ShowGuides,SnapGuides:Boolean;
 NodeObj,NodeIdx:Integer;
 RotMode,WasSel:Boolean;
 BzN:Integer;
 BzP,BzI,BzO:Array[0..99] of TPt;

 { Vue }
 Zoom,OrgX,OrgY:LongInt;
 ShowGrid,ShowRulers,SnapGrid,WireMode,FullPreview:Boolean;

 { Styles par defaut }
 DefOut,DefFill,DefFill2:Integer;
 DefOutW:LongInt;
 DefLineStyle,DefFillKind,DefPattern:Byte;
 DefTextSize:LongInt;
 DefFont:Byte;
 PolySides:Integer;
 CurTool:Integer;

 { Tampon de polygone ecran }
 PX,PY:Array[0..MAXPOLY-1] of LongInt;
 PN:Integer;
 PClosed:Boolean;
 { Contours du tampon : debut de chacun (courbes composees) }
 PCS:Array[0..63] of Integer;
 PCN:Integer;

 { Tables trigonometriques de l'ellipse (x1000) }
 ECos,ESin:Array[0..47] of LongInt;

 { Dimensions de la zone de dessin }
 CanvasX,CanvasY,CanvasW,CanvasH:Integer;
 ScreenW,ScreenH:Integer;
 GfxReady:Boolean;
 MaxScreen:Boolean;

 PalR,PalG,PalB:Array[0..255] of Byte;
 PalUsed:Integer;
 PalDirty:Boolean;
 C9Info:String;
 FromCorel:Boolean;

{ ------------------------------------------------------------------ }
{ Utilitaires                                                        }
{ ------------------------------------------------------------------ }

Function IStr(L:LongInt):String;
Var S:String;
Begin
 Str(L,S);
 IStr:=S;
End;

Function MMStr(V:LongInt):String;
Var S:String;
Begin
 S:='';
 If V<0 Then Begin S:='-'; V:=-V; End;
 MMStr:=S+IStr(V Div 10)+'.'+IStr(V Mod 10);
End;

Function UpStr(S:String):String;
Var I:Integer;
Begin
 For I:=1 To Length(S) Do
  If(S[I]>='a')and(S[I]<='z')Then S[I]:=Chr(Ord(S[I])-32);
 UpStr:=S;
End;

Function Min(A,B:LongInt):LongInt;
Begin
 If A<B Then Min:=A Else Min:=B;
End;

Function Max(A,B:LongInt):LongInt;
Begin
 If A>B Then Max:=A Else Max:=B;
End;

Function Clamp(V,A,B:LongInt):LongInt;
Begin
 If V<A Then V:=A;
 If V>B Then V:=B;
 Clamp:=V;
End;

Function CL(V:LongInt):Integer;
Begin
 If V<-30000 Then V:=-30000;
 If V>30000 Then V:=30000;
 CL:=V;
End;

Function FileExists(Const S:String):Boolean;
Var F:File;
    Old:Byte;
Begin
 Old:=FileMode;
 FileMode:=0;
 Assign(F,S);
 {$I-}Reset(F,1);{$I+}
 FileMode:=Old;
 If IOResult=0 Then Begin
  Close(F);
  FileExists:=True;
 End
  Else
 FileExists:=False;
End;

Function ExtOf(Const S:String):String;
Var I:Integer;
Begin
 ExtOf:='';
 I:=Length(S);
 While I>0 Do Begin
  If S[I]='.' Then Begin
   ExtOf:=UpStr(Copy(S,I,255));
   Exit;
  End;
  If(S[I]='\')or(S[I]='/')Then Exit;
  Dec(I);
 End;
End;

Function BaseOf(Const S:String):String;
Var I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'\')and(S[I]<>'/')and(S[I]<>':')Do Dec(I);
 BaseOf:=Copy(S,I+1,255);
End;

Function ForceExt(Const S,Ext:String):String;
Var I:Integer;
Begin
 I:=Length(S);
 While(I>0)and(S[I]<>'.')and(S[I]<>'\')and(S[I]<>'/')Do Dec(I);
 If(I>0)and(S[I]='.')Then ForceExt:=Copy(S,1,I-1)+Ext
                     Else ForceExt:=S+Ext;
End;

{ Convertit les accents UTF-8 de la source vers la page de codes 437
  utilisee par la police BGI par defaut. }
Function Conv(Const S:String):String;
Var R:String;
    I:Integer;
    C:Byte;
Begin
 R:='';
 I:=1;
 While I<=Length(S) Do Begin
  C:=Ord(S[I]);
  If(C=195)and(I<Length(S))Then Begin
   Inc(I);
   Case Ord(S[I]) Of
    $A9:R:=R+#130; $A8:R:=R+#138; $AA:R:=R+#136; $AB:R:=R+#137;
    $A0:R:=R+#133; $A2:R:=R+#131; $A4:R:=R+#132;
    $A7:R:=R+#135; $AE:R:=R+#140; $AF:R:=R+#139;
    $B4:R:=R+#147; $B6:R:=R+#148; $B9:R:=R+#151; $BB:R:=R+#150;
    $BC:R:=R+#129; $89:R:=R+#144; $87:R:=R+#128;
    $80,$82:R:=R+'A'; $88,$8A:R:=R+'E'; $94:R:=R+'O'; $99,$9B:R:=R+'U';
   Else R:=R+'?';
   End;
  End
   Else
  If(C=194)and(I<Length(S))Then Begin
   Inc(I);
   If Ord(S[I])=$B0 Then R:=R+#248 Else R:=R+' ';
  End
   Else
  R:=R+S[I];
  Inc(I);
 End;
 Conv:=R;
End;

Function Ticks:LongInt;
Var H,M,S,S100:Word;
Begin
 GetTime(H,M,S,S100);
 Ticks:=((LongInt(H)*60+M)*60+S)*100+S100;
End;

{ ------------------------------------------------------------------ }
{ Palette                                                            }
{ ------------------------------------------------------------------ }

Procedure SetPal(I,R,G,B:Integer);
Begin
 PalR[I]:=R; PalG[I]:=G; PalB[I]:=B;
End;

Procedure InitPaletteTable;
Begin
 SetPal(0,0,0,0);       SetPal(1,0,0,170);     SetPal(2,0,170,0);
 SetPal(3,0,170,170);   SetPal(4,170,0,0);     SetPal(5,170,0,170);
 SetPal(6,170,85,0);    SetPal(7,170,170,170); SetPal(8,85,85,85);
 SetPal(9,85,85,255);   SetPal(10,85,255,85);  SetPal(11,85,255,255);
 SetPal(12,255,85,85);  SetPal(13,255,85,255); SetPal(14,255,255,85);
 SetPal(15,255,255,255);
 SetPal(16,255,140,0);  SetPal(17,255,170,200);SetPal(18,255,200,0);
 SetPal(19,100,50,20);  SetPal(20,0,0,100);    SetPal(21,0,120,120);
 SetPal(22,120,0,160);  SetPal(23,110,110,0);  SetPal(24,120,0,0);
 SetPal(25,120,190,255);SetPal(26,170,230,0);  SetPal(27,250,128,114);
 SetPal(28,210,180,140);SetPal(29,245,235,200);SetPal(30,20,100,40);
 SetPal(31,180,120,255);
 SetPal(32,24,24,24);   SetPal(33,40,40,40);   SetPal(34,60,60,60);
 SetPal(35,110,110,110);SetPal(36,135,135,135);SetPal(37,200,200,200);
 SetPal(38,220,220,220);SetPal(39,238,238,238);
 SetPal(40,255,220,180);SetPal(41,178,34,34);  SetPal(42,70,130,180);
 SetPal(43,64,224,208); SetPal(44,255,20,147); SetPal(45,139,69,19);
 SetPal(46,46,139,87);  SetPal(47,75,0,130);
 PalUsed:=PAL_COUNT;
 PalTop:=255;
 ImgPalOn:=False;
 PalDirty:=False;
End;

Function NearestColor(R,G,B:Integer):Integer;
Var I,Best:Integer;
    D,BestD:LongInt;
Begin
 Best:=0;
 BestD:=MaxLongInt;
 For I:=0 To PalUsed-1 Do Begin
  D:=Sqr(LongInt(R)-PalR[I])+Sqr(LongInt(G)-PalG[I])+Sqr(LongInt(B)-PalB[I]);
  If D<BestD Then Begin
   BestD:=D;
   Best:=I;
  End;
 End;
 NearestColor:=Best;
End;

{ Ajoute (ou retrouve) une couleur personnalisee de la palette du document }
Function AddPalColor(R,G,B:Integer):Integer;
Var I,Best:Integer;
    D,BestD:LongInt;
Begin
 Best:=0;
 BestD:=MaxLongInt;
 For I:=0 To PalUsed-1 Do Begin
  D:=Sqr(LongInt(R)-PalR[I])+Sqr(LongInt(G)-PalG[I])+Sqr(LongInt(B)-PalB[I]);
  If D<BestD Then Begin
   BestD:=D;
   Best:=I;
  End;
 End;
 If BestD<=20 Then Begin
  AddPalColor:=Best;
  Exit;
 End;
 If PalUsed<PalTop Then Begin
  SetPal(PalUsed,R,G,B);
  AddPalColor:=PalUsed;
  Inc(PalUsed);
  PalDirty:=True;
 End
  Else AddPalColor:=Best;
End;

Function NearestColor16(R,G,B:Integer):Integer;
Var I,Best:Integer;
    D,BestD:LongInt;
Begin
 Best:=0;
 BestD:=MaxLongInt;
 For I:=0 To 15 Do Begin
  D:=Sqr(LongInt(R)-PalR[I])+Sqr(LongInt(G)-PalG[I])+Sqr(LongInt(B)-PalB[I]);
  If D<BestD Then Begin
   BestD:=D;
   Best:=I;
  End;
 End;
 NearestColor16:=Best;
End;

{ Reserve le cube 6x6x4 des images aux indices IMG_BASE..255 }
Procedure ImgPalSetup;
Var R,G,B:Integer;
Begin
 If ImgPalOn Then Exit;
 If PalUsed>IMG_BASE Then PalUsed:=IMG_BASE;
 For R:=0 To 5 Do
  For G:=0 To 5 Do
   For B:=0 To 3 Do
    SetPal(IMG_BASE+(R*6+G)*4+B,R*51,G*51,B*85);
 PalTop:=IMG_BASE;
 ImgPalOn:=True;
 PalDirty:=True;
End;

Function ImgNew(W,H:Integer;Alpha:Boolean):Integer;
Var P:PImage;
Begin
 ImgNew:=0;
 {$IFDEF FPC}
 If(ImgCount>=IMG_MAX)or(W<1)or(H<1)Then Exit;
 New(P);
 P^.W:=W;
 P^.H:=H;
 P^.Alpha:=Alpha;
 P^.A:=NIL;
 P^.AR:=128; P^.AG:=128; P^.AB:=128;
 GetMem(P^.Pix,LongInt(W)*H*3);
 If Alpha Then GetMem(P^.A,LongInt(W)*H);
 Inc(ImgCount);
 Imgs[ImgCount]:=P;
 ImgNew:=ImgCount;
 {$ENDIF}
End;

Procedure ImgFreeAll;
Var I:Integer;
Begin
 For I:=1 To ImgCount Do
  If Imgs[I]<>NIL Then Begin
   FreeMem(Imgs[I]^.Pix,LongInt(Imgs[I]^.W)*Imgs[I]^.H*3);
   If Imgs[I]^.A<>NIL Then FreeMem(Imgs[I]^.A,LongInt(Imgs[I]^.W)*Imgs[I]^.H);
   Dispose(Imgs[I]);
   Imgs[I]:=NIL;
  End;
 ImgCount:=0;
End;

{ Couleur moyenne des points opaques de l'image I }
Procedure ImgAverage(I:Integer);
Var P:PImage;
    N,SR,SG,SB,K:LongInt;
Begin
 If(I<1)or(I>ImgCount)Then Exit;
 {$IFDEF FPC}
 P:=Imgs[I];
 SR:=0; SG:=0; SB:=0; N:=0;
 K:=0;
 While K<LongInt(P^.W)*P^.H Do Begin
  If(P^.A=NIL)or(P^.A^[K]>=128)Then Begin
   Inc(SR,P^.Pix^[K*3]);
   Inc(SG,P^.Pix^[K*3+1]);
   Inc(SB,P^.Pix^[K*3+2]);
   Inc(N);
  End;
  Inc(K,3);
 End;
 If N>0 Then Begin
  P^.AR:=SR Div N;
  P^.AG:=SG Div N;
  P^.AB:=SB Div N;
 End;
 {$ELSE}
 P:=Imgs[I];
 N:=0;
 {$ENDIF}
End;

Function HexByte(B:Integer):String;
Const Hx:String='0123456789ABCDEF';
Begin
 HexByte:=Hx[(B Shr 4)+1]+Hx[(B And 15)+1];
End;

Function ColorHex(C:Integer):String;
Begin
 If(C<0)or(C>=PalUsed)Then ColorHex:='#000000'
  Else ColorHex:='#'+HexByte(PalR[C])+HexByte(PalG[C])+HexByte(PalB[C]);
End;

{ ------------------------------------------------------------------ }
{ Objets                                                             }
{ ------------------------------------------------------------------ }

Function NewObj(Kind:Byte;N:Integer):PObj;
Var O:PObj;
Begin
 New(O);
 FillChar(O^,SizeOf(O^),0);
 O^.Kind:=Kind;
 O^.OutCol:=DefOut;
 O^.OutW:=DefOutW;
 O^.LineStyle:=DefLineStyle;
 O^.FillCol:=DefFill;
 O^.FillCol2:=DefFill2;
 O^.FillKind:=DefFillKind;
 O^.Pattern:=DefPattern;
 O^.TextSize:=DefTextSize;
 O^.Layer:=ActLayer;
 If EditMaster Then O^.Page:=0 Else O^.Page:=CurPage;
 If Kind=K_TEXT Then O^.Font:=DefFont;
 If(Kind=K_LINE)or(Kind=K_POLYLINE)or(Kind=K_BEZIER)Then Begin
  O^.FillKind:=FK_NONE;
  O^.FillCol:=-1;
 End
  Else
 If(DefFillKind<>FK_NONE)and(DefFill<0)Then Begin
  O^.FillKind:=FK_NONE;
 End;
 If N<1 Then N:=1;
 O^.N:=N;
 O^.Cap:=N;
 GetMem(O^.Pts,N*SizeOf(TPt));
 FillChar(O^.Pts^,N*SizeOf(TPt),0);
 NewObj:=O;
End;

Procedure FreeObj(O:PObj);
Begin
 If O=NIL Then Exit;
 If O^.Pts<>NIL Then FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
 Dispose(O);
End;

Function CloneObj(O:PObj):PObj;
Var C:PObj;
Begin
 New(C);
 C^:=O^;
 C^.Next:=NIL;
 C^.Prev:=NIL;
 GetMem(C^.Pts,O^.Cap*SizeOf(TPt));
 Move(O^.Pts^,C^.Pts^,O^.Cap*SizeOf(TPt));
 CloneObj:=C;
End;

Procedure ObjSetN(O:PObj;N:Integer);
Var P:PPtArr;
    K:Integer;
Begin
 If N<1 Then N:=1;
 If N<=O^.Cap Then Begin
  O^.N:=N;
  Exit;
 End;
 GetMem(P,N*SizeOf(TPt));
 FillChar(P^,N*SizeOf(TPt),0);
 K:=O^.N;
 If K>N Then K:=N;
 Move(O^.Pts^,P^,K*SizeOf(TPt));
 FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
 O^.Pts:=P;
 O^.Cap:=N;
 O^.N:=N;
End;

{ Liste doublement chainee des objets (tas) : le dernier est le premier plan }
Procedure ListUnlink(O:PObj);
Begin
 If O^.Prev<>NIL Then O^.Prev^.Next:=O^.Next Else ObjHead:=O^.Next;
 If O^.Next<>NIL Then O^.Next^.Prev:=O^.Prev Else ObjTail:=O^.Prev;
 O^.Next:=NIL;
 O^.Prev:=NIL;
 Dec(ObjCount);
 CurPtr:=NIL;
End;

Procedure ListAppend(O:PObj);
Begin
 O^.Next:=NIL;
 O^.Prev:=ObjTail;
 If ObjTail<>NIL Then ObjTail^.Next:=O Else ObjHead:=O;
 ObjTail:=O;
 Inc(ObjCount);
End;

Procedure ListPrepend(O:PObj);
Begin
 O^.Prev:=NIL;
 O^.Next:=ObjHead;
 If ObjHead<>NIL Then ObjHead^.Prev:=O Else ObjTail:=O;
 ObjHead:=O;
 Inc(ObjCount);
 CurPtr:=NIL;
End;

{ Echange P et son suivant }
Procedure ListSwapNext(P:PObj);
Var Q,A,B:PObj;
Begin
 Q:=P^.Next;
 If Q=NIL Then Exit;
 A:=P^.Prev;
 B:=Q^.Next;
 If A<>NIL Then A^.Next:=Q Else ObjHead:=Q;
 Q^.Prev:=A;
 Q^.Next:=P;
 P^.Prev:=Q;
 P^.Next:=B;
 If B<>NIL Then B^.Prev:=P Else ObjTail:=P;
 CurPtr:=NIL;
End;

Procedure ListReverse;
Var P,Nx,T:PObj;
Begin
 P:=ObjHead;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  P^.Next:=P^.Prev;
  P^.Prev:=Nx;
  P:=Nx;
 End;
 T:=ObjHead;
 ObjHead:=ObjTail;
 ObjTail:=T;
 CurPtr:=NIL;
End;

{ Acces par rang (0 = arriere-plan) ; un curseur rend les balayages O(1) }
Function ObjAt(I:LongInt):PObj;
Var P:PObj;
    K,DC,DH,DT:LongInt;
Begin
 ObjAt:=NIL;
 If(I<0)or(I>=ObjCount)Then Exit;
 DH:=I;
 DT:=ObjCount-1-I;
 If CurPtr<>NIL Then DC:=Abs(I-CurIdx) Else DC:=MaxLongInt;
 If(DC<=DH)and(DC<=DT)Then Begin
  P:=CurPtr;
  K:=CurIdx;
 End
  Else
 If DH<=DT Then Begin
  P:=ObjHead;
  K:=0;
 End
  Else Begin
   P:=ObjTail;
   K:=ObjCount-1;
  End;
 While K<I Do Begin
  P:=P^.Next;
  Inc(K);
 End;
 While K>I Do Begin
  P:=P^.Prev;
  Dec(K);
 End;
 CurPtr:=P;
 CurIdx:=I;
 ObjAt:=P;
End;

Procedure ClearDoc;
Var P,Nx:PObj;
Begin
 P:=ObjHead;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  FreeObj(P);
  P:=Nx;
 End;
 ObjHead:=NIL;
 ObjTail:=NIL;
 ObjCount:=0;
 CurPtr:=NIL;
End;

Function AddObj(O:PObj):Boolean;
Begin
 ListAppend(O);
 Modified:=True;
 AddObj:=True;
End;

Procedure DeleteObj(O:PObj);
Begin
 ListUnlink(O);
 FreeObj(O);
End;

Procedure DeleteObjAt(I:LongInt);
Var P:PObj;
Begin
 P:=ObjAt(I);
 If P<>NIL Then DeleteObj(P);
End;

{ Vrai si la courbe est composee de plusieurs sous-chemins }
Function HasBrk(O:PObj):Boolean;
Var I:Integer;
Begin
 HasBrk:=False;
 If O^.Kind<>K_BEZIER Then Exit;
 I:=1;
 While I<O^.N Do Begin
  If O^.Pts^[I].X=BRK Then Begin HasBrk:=True; Exit; End;
  Inc(I,3);
 End;
End;

{ ------------------------------------------------------------------ }
{ Polices vectorielles : lecture des contours TrueType (Arial, Times,  }
{ Courier de Windows) ; le texte devient des courbes de Bezier          }
{ ------------------------------------------------------------------ }

{$IFDEF FPC}
Type
 TFBuf=Array[0..99999999] of Byte;
 PFBuf=^TFBuf;
 TGlyph=Record
  N:Integer;
  Pts:PPtArr;
 End;
 PGlyph=^TGlyph;
 TTFont=Record
  Tried,Ok:Boolean;
  D:PFBuf;
  Len:LongInt;
  Upem,Asc,Desc,NHM,NGl,LocFmt:Integer;
  Loca,Glyf,Hmtx,Cmap:LongInt;
  Adv:Array[0..255] of Integer;
  Cache:Array[0..255] of PGlyph;
  Built:Array[0..255] of Boolean;
 End;

Const
 Cp437Uni:Array[128..255] of Word=(
  $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,$00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
  $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,$00FF,$00D6,$00DC,$00A2,$00A3,$00A5,$20A7,$0192,
  $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,$00BF,$2310,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
  0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
  0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
  0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,
  $03B1,$00DF,$0393,$03C0,$03A3,$03C3,$00B5,$03C4,$03A6,$0398,$03A9,$03B4,$221E,$03C6,$03B5,$2229,
  $2261,$00B1,$2265,$2264,$2320,$2321,$00F7,$2248,$00B0,$2219,$00B7,$221A,$207F,$00B2,$25A0,$00A0);

Var
 TTFonts:Array[0..11] of TTFont;
 TmpGlyph:PObj;
 GPX,GPY:Array[0..2999] of LongInt;
 GPOn:Array[0..2999] of Boolean;
 GPE:Array[0..127] of Integer;
 GPN,GPC:Integer;
 GB:Array[0..3999] of TPt;
 GBN:Integer;

Function FontSlot(Fv:Byte):Integer;
Begin
 If(Fv And 3)=0 Then FontSlot:=-1
  Else FontSlot:=((Fv And 3)-1)*4+((Fv Shr 4) And 3);
End;

Function FtB(Var F:TTFont;O:LongInt):Integer;
Begin
 If(O<0)or(O>=F.Len)Then FtB:=0 Else FtB:=F.D^[O];
End;

Function FtW(Var F:TTFont;O:LongInt):LongInt;
Begin
 FtW:=FtB(F,O)*256+FtB(F,O+1);
End;

Function FtS(Var F:TTFont;O:LongInt):LongInt;
Var V:LongInt;
Begin
 V:=FtW(F,O);
 If V>=32768 Then V:=V-65536;
 FtS:=V;
End;

Function FtL(Var F:TTFont;O:LongInt):LongInt;
Begin
 FtL:=(FtW(F,O) Shl 16)+FtW(F,O+2);
End;

Function LoadTT(Slot:Integer):Boolean;
Const Fam:Array[0..2] of String[5]=('arial','times','cour');
      Sty:Array[0..3] of String[2]=('','bd','i','bi');
Var Dir,Nm:String;
    FF2:File;
    I,Nt,Cm:LongInt;
    Tag:String[4];
    Head,Maxp,Hhea:LongInt;
    Old:Byte;
Begin
 With TTFonts[Slot] Do Begin
  If Tried Then Begin LoadTT:=Ok; Exit; End;
  Tried:=True;
  Ok:=False;
  Dir:=GetEnv('WINDIR');
  If Dir='' Then Dir:='C:\Windows';
  Nm:=Dir+'\Fonts\'+Fam[Slot Div 4]+Sty[Slot Mod 4]+'.ttf';
  Old:=FileMode;
  FileMode:=0;
  Assign(FF2,Nm);
  {$I-}Reset(FF2,1);{$I+}
  FileMode:=Old;
  If IOResult<>0 Then Begin LoadTT:=False; Exit; End;
  Len:=FileSize(FF2);
  If(Len<1000)or(Len>40000000)Then Begin Close(FF2); LoadTT:=False; Exit; End;
  GetMem(D,Len+8);
  BlockRead(FF2,D^,Len);
  Close(FF2);
  Head:=0; Maxp:=0; Hhea:=0; Loca:=0; Glyf:=0; Hmtx:=0; Cm:=0;
  Nt:=FtW(TTFonts[Slot],4);
  For I:=0 To Nt-1 Do Begin
   Tag:=Chr(FtB(TTFonts[Slot],12+I*16))+Chr(FtB(TTFonts[Slot],13+I*16))+
        Chr(FtB(TTFonts[Slot],14+I*16))+Chr(FtB(TTFonts[Slot],15+I*16));
   If Tag='head' Then Head:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='maxp' Then Maxp:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='hhea' Then Hhea:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='hmtx' Then Hmtx:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='loca' Then Loca:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='glyf' Then Glyf:=FtL(TTFonts[Slot],12+I*16+8);
   If Tag='cmap' Then Cm:=FtL(TTFonts[Slot],12+I*16+8);
  End;
  If(Head=0)or(Maxp=0)or(Hhea=0)or(Hmtx=0)or(Loca=0)or(Glyf=0)or(Cm=0)Then Begin LoadTT:=False; Exit; End;
  Upem:=FtW(TTFonts[Slot],Head+18);
  LocFmt:=FtS(TTFonts[Slot],Head+50);
  NGl:=FtW(TTFonts[Slot],Maxp+4);
  Asc:=FtS(TTFonts[Slot],Hhea+4);
  Desc:=FtS(TTFonts[Slot],Hhea+6);
  NHM:=FtW(TTFonts[Slot],Hhea+34);
  Cmap:=0;
  For I:=0 To FtW(TTFonts[Slot],Cm+2)-1 Do
   If(FtW(TTFonts[Slot],Cm+4+I*8)=3)and(FtW(TTFonts[Slot],Cm+6+I*8)=1)Then
    Cmap:=Cm+FtL(TTFonts[Slot],Cm+8+I*8);
  If(Cmap=0)or(FtW(TTFonts[Slot],Cmap)<>4)or(Upem<16)or(NHM<1)Then Begin LoadTT:=False; Exit; End;
  For I:=0 To 255 Do Begin Adv[I]:=-1; Cache[I]:=NIL; Built[I]:=False; End;
  Ok:=True;
  LoadTT:=True;
 End;
End;

Function FontReady(Fv:Byte):Boolean;
Var S:Integer;
Begin
 S:=FontSlot(Fv);
 If S<0 Then FontReady:=False Else FontReady:=LoadTT(S);
End;

{ Indice de glyphe d'un code Unicode (table cmap de format 4) }
Function GlyphIdx(Slot:Integer;Code:LongInt):Integer;
Var Sub,SegX2,I,Seg,Sc,Ec,Delta,RO,G:LongInt;
Begin
 GlyphIdx:=0;
 With TTFonts[Slot] Do Begin
  Sub:=Cmap;
  SegX2:=FtW(TTFonts[Slot],Sub+6);
  For Seg:=0 To SegX2 Div 2-1 Do Begin
   Ec:=FtW(TTFonts[Slot],Sub+14+Seg*2);
   If Ec>=Code Then Begin
    Sc:=FtW(TTFonts[Slot],Sub+16+SegX2+Seg*2);
    If Sc>Code Then Exit;
    Delta:=FtW(TTFonts[Slot],Sub+16+2*SegX2+Seg*2);
    RO:=FtW(TTFonts[Slot],Sub+16+3*SegX2+Seg*2);
    If RO=0 Then G:=(Code+Delta) And $FFFF
     Else Begin
      G:=FtW(TTFonts[Slot],Sub+16+3*SegX2+Seg*2+RO+2*(Code-Sc));
      If G<>0 Then G:=(G+Delta) And $FFFF;
     End;
    GlyphIdx:=G;
    Exit;
   End;
  End;
  I:=0;
 End;
End;

Function UniOf(Code:Byte):LongInt;
Begin
 If Code<128 Then UniOf:=Code Else UniOf:=Cp437Uni[Code];
End;

Function GlyphAdv(Slot,G:LongInt):Integer;
Begin
 With TTFonts[Slot] Do Begin
  If G<NHM Then GlyphAdv:=FtW(TTFonts[Slot],Hmtx+G*4)
   Else GlyphAdv:=FtW(TTFonts[Slot],Hmtx+(NHM-1)*4);
 End;
End;

Function AdvOf(Slot:Integer;Code:Byte):Integer;
Var G:LongInt;
Begin
 With TTFonts[Slot] Do Begin
  If Adv[Code]<0 Then Begin
   If UniOf(Code)=0 Then Adv[Code]:=Upem Div 2
    Else Begin
     G:=GlyphIdx(Slot,UniOf(Code));
     Adv[Code]:=GlyphAdv(Slot,G);
    End;
  End;
  AdvOf:=Adv[Code];
 End;
End;

{ Charge les points du glyphe G (transformation A B C D, decalage Dx Dy) }
Procedure LoadGP(Slot,G:LongInt;A,B,C,D,Dx,Dy:Double;Depth:Integer);
Var Off,Nxt,P,Nc,I,K,NP,Base,Fl,Rep,Gi,A1,A2,Fc,V,NG,LcA,GfA,LcF:LongInt;
    Flags:Array[0..2999] of Byte;
    Xs,Ys:Array[0..2999] of LongInt;
    Ma,Mb,Mc,Md,F1,F2:Double;
 Function Loc(Gx:LongInt):LongInt;
 Begin
  If LcF=0 Then Loc:=FtW(TTFonts[Slot],LcA+Gx*2)*2 Else Loc:=FtL(TTFonts[Slot],LcA+Gx*4);
 End;
Begin
 NG:=TTFonts[Slot].NGl;
 LcA:=TTFonts[Slot].Loca;
 GfA:=TTFonts[Slot].Glyf;
 LcF:=TTFonts[Slot].LocFmt;
 Begin
  If(G<0)or(G>=NG)or(Depth>3)Then Exit;
  Off:=Loc(G);
  Nxt:=Loc(G+1);
  If Nxt<=Off Then Exit;
  Off:=GfA+Off;
  Nc:=FtS(TTFonts[Slot],Off);
  If Nc>=0 Then Begin
   If(Nc=0)or(Nc>100)Then Exit;
   NP:=FtW(TTFonts[Slot],Off+10+(Nc-1)*2)+1;
   If(NP>2900)or(GPN+NP>2999)Then Exit;
   P:=Off+10+Nc*2;
   P:=P+2+FtW(TTFonts[Slot],P);
   K:=0;
   While K<NP Do Begin
    Fl:=FtB(TTFonts[Slot],P);
    Inc(P);
    Flags[K]:=Fl;
    Inc(K);
    If(Fl And 8)<>0 Then Begin
     Rep:=FtB(TTFonts[Slot],P);
     Inc(P);
     While(Rep>0)and(K<NP)Do Begin
      Flags[K]:=Fl;
      Inc(K);
      Dec(Rep);
     End;
    End;
   End;
   V:=0;
   For K:=0 To NP-1 Do Begin
    If(Flags[K] And 2)<>0 Then Begin
     If(Flags[K] And 16)<>0 Then V:=V+FtB(TTFonts[Slot],P) Else V:=V-FtB(TTFonts[Slot],P);
     Inc(P);
    End
     Else If(Flags[K] And 16)=0 Then Begin
      V:=V+FtS(TTFonts[Slot],P);
      Inc(P,2);
     End;
    Xs[K]:=V;
   End;
   V:=0;
   For K:=0 To NP-1 Do Begin
    If(Flags[K] And 4)<>0 Then Begin
     If(Flags[K] And 32)<>0 Then V:=V+FtB(TTFonts[Slot],P) Else V:=V-FtB(TTFonts[Slot],P);
     Inc(P);
    End
     Else If(Flags[K] And 32)=0 Then Begin
      V:=V+FtS(TTFonts[Slot],P);
      Inc(P,2);
     End;
    Ys[K]:=V;
   End;
   Base:=GPN;
   For K:=0 To NP-1 Do Begin
    GPX[Base+K]:=Round(A*Xs[K]+C*Ys[K]+Dx);
    GPY[Base+K]:=Round(B*Xs[K]+D*Ys[K]+Dy);
    GPOn[Base+K]:=(Flags[K] And 1)<>0;
   End;
   For I:=0 To Nc-1 Do
    If GPC<127 Then Begin
     GPE[GPC]:=Base+FtW(TTFonts[Slot],Off+10+I*2);
     Inc(GPC);
    End;
   Inc(GPN,NP);
  End
   Else Begin
    { glyphe compose : composants avec translation / echelle }
    P:=Off+10;
    Repeat
     Fc:=FtW(TTFonts[Slot],P);
     Gi:=FtW(TTFonts[Slot],P+2);
     Inc(P,4);
     If(Fc And 1)<>0 Then Begin
      A1:=FtS(TTFonts[Slot],P); A2:=FtS(TTFonts[Slot],P+2);
      Inc(P,4);
     End
      Else Begin
       A1:=FtB(TTFonts[Slot],P); A2:=FtB(TTFonts[Slot],P+1);
       If A1>127 Then A1:=A1-256;
       If A2>127 Then A2:=A2-256;
       Inc(P,2);
      End;
     If(Fc And 2)=0 Then Begin A1:=0; A2:=0; End;
     Ma:=1; Mb:=0; Mc:=0; Md:=1;
     If(Fc And 8)<>0 Then Begin
      Ma:=FtS(TTFonts[Slot],P)/16384; Md:=Ma; Inc(P,2);
     End
      Else If(Fc And $40)<>0 Then Begin
       Ma:=FtS(TTFonts[Slot],P)/16384; Md:=FtS(TTFonts[Slot],P+2)/16384; Inc(P,4);
      End
      Else If(Fc And $80)<>0 Then Begin
       Ma:=FtS(TTFonts[Slot],P)/16384; Mb:=FtS(TTFonts[Slot],P+2)/16384;
       Mc:=FtS(TTFonts[Slot],P+4)/16384; Md:=FtS(TTFonts[Slot],P+6)/16384;
       Inc(P,8);
      End;
     F1:=A*Ma+C*Mb;
     F2:=B*Ma+D*Mb;
     LoadGP(Slot,Gi,F1,F2,A*Mc+C*Md,B*Mc+D*Md,A*A1+C*A2+Dx,B*A1+D*A2+Dy,Depth+1);
    Until(Fc And $20)=0;
   End;
 End;
End;

Procedure GAdd(X,Y:Double);
Begin
 If GBN<3999 Then Begin
  GB[GBN].X:=Round(X);
  GB[GBN].Y:=Round(Y);
  Inc(GBN);
 End;
End;

{ Contours quadratiques -> noeuds cubiques (format des courbes composees) }
Function BuildGlyph(Slot:Integer;Code:Byte):PGlyph;
Var G,S,E,M,C,J,St,I,N:Integer;
    Gl:PGlyph;
    Px,Py:Array[0..2999] of Double;
    Seq:Array[0..2999] of Integer;
    SX,SY,CX,CY,X2,Y2:Double;
    FirstC:Boolean;
 Function Idx(K:Integer):Integer;
 Begin
  Idx:=S+(K Mod M);
 End;
 Procedure Quad(OX,OY,EX,EY:Double);
 Begin
  GAdd(CX+2/3*(OX-CX),CY+2/3*(OY-CY));
  GAdd(EX+2/3*(OX-EX),EY+2/3*(OY-EY));
  GAdd(EX,EY);
  CX:=EX; CY:=EY;
 End;
 Procedure Line2(EX,EY:Double);
 Begin
  GAdd(CX+(EX-CX)/3,CY+(EY-CY)/3);
  GAdd(CX+2*(EX-CX)/3,CY+2*(EY-CY)/3);
  GAdd(EX,EY);
  CX:=EX; CY:=EY;
 End;
Begin
 BuildGlyph:=NIL;
 New(Gl);
 Gl^.N:=0;
 Gl^.Pts:=NIL;
 If UniOf(Code)<>0 Then Begin
  G:=GlyphIdx(Slot,UniOf(Code));
  GPN:=0; GPC:=0; GBN:=0;
  LoadGP(Slot,G,1,0,0,1,0,0,0);
  FirstC:=True;
  S:=0;
  For C:=0 To GPC-1 Do Begin
   E:=GPE[C];
   M:=E-S+1;
   If M>=2 Then Begin
    If Not FirstC Then Begin
     GB[GBN].X:=BRK; GB[GBN].Y:=0; If GBN<3999 Then Inc(GBN);
     GB[GBN].X:=BRK; GB[GBN].Y:=0; If GBN<3999 Then Inc(GBN);
    End;
    FirstC:=False;
    For I:=0 To M-1 Do Begin Px[I]:=GPX[S+I]; Py[I]:=GPY[S+I]; End;
    { point de depart sur la courbe }
    If GPOn[S] Then Begin St:=0; SX:=Px[0]; SY:=Py[0]; N:=0; For J:=1 To M-1 Do Begin Seq[N]:=J; Inc(N); End; End
     Else If GPOn[E] Then Begin SX:=Px[M-1]; SY:=Py[M-1]; N:=0; For J:=0 To M-2 Do Begin Seq[N]:=J; Inc(N); End; End
     Else Begin
      SX:=(Px[0]+Px[M-1])/2; SY:=(Py[0]+Py[M-1])/2;
      N:=0; For J:=0 To M-1 Do Begin Seq[N]:=J; Inc(N); End;
     End;
    GAdd(SX,SY);
    CX:=SX; CY:=SY;
    I:=0;
    While I<N Do Begin
     J:=Seq[I];
     If GPOn[S+J]Then Begin Line2(Px[J],Py[J]); Inc(I); End
      Else Begin
       If I+1<N Then Begin
        If GPOn[S+Seq[I+1]]Then Begin
         Quad(Px[J],Py[J],Px[Seq[I+1]],Py[Seq[I+1]]);
         Inc(I,2);
        End
         Else Begin
          X2:=(Px[J]+Px[Seq[I+1]])/2; Y2:=(Py[J]+Py[Seq[I+1]])/2;
          Quad(Px[J],Py[J],X2,Y2);
          Inc(I);
         End;
       End
        Else Begin
         Quad(Px[J],Py[J],SX,SY);
         Inc(I);
        End;
      End;
    End;
    If(Abs(CX-SX)>0.5)or(Abs(CY-SY)>0.5)Then Line2(SX,SY);
   End;
   S:=E+1;
  End;
  If GBN>=4 Then Begin
   GetMem(Gl^.Pts,GBN*SizeOf(TPt));
   Move(GB,Gl^.Pts^,GBN*SizeOf(TPt));
   Gl^.N:=GBN;
  End;
 End;
 BuildGlyph:=Gl;
 St:=0;
End;

Function GlyphOf(Slot:Integer;Code:Byte):PGlyph;
Begin
 With TTFonts[Slot] Do Begin
  If Not Built[Code]Then Begin
   Cache[Code]:=BuildGlyph(Slot,Code);
   Built[Code]:=True;
  End;
  GlyphOf:=Cache[Code];
 End;
End;

Function TextCode(O:PObj;I:Integer):Byte;
Begin
 TextCode:=Ord(O^.Txt[I]);
End;

{ Largeur, ligne de base et hauteur d'un texte vectoriel (1/10 mm) }
Function VecW(O:PObj):LongInt;
Var Sl,I:Integer;
    Tot:Double;
    T:String;
Begin
 Sl:=FontSlot(O^.Font);
 T:=Conv(O^.Txt);
 Tot:=0;
 For I:=1 To Length(T) Do Tot:=Tot+AdvOf(Sl,Ord(T[I]));
 VecW:=Round(Tot*O^.TextSize/TTFonts[Sl].Upem);
End;

Function VecBase(O:PObj):LongInt;
Var Sl:Integer;
Begin
 Sl:=FontSlot(O^.Font);
 VecBase:=Round(TTFonts[Sl].Asc*O^.TextSize/TTFonts[Sl].Upem);
End;

Function VecH(O:PObj):LongInt;
Var Sl:Integer;
Begin
 Sl:=FontSlot(O^.Font);
 VecH:=Round((TTFonts[Sl].Asc-TTFonts[Sl].Desc)*O^.TextSize/TTFonts[Sl].Upem);
End;

Function IsVec(O:PObj):Boolean;
Begin
 IsVec:=(O^.Kind=K_TEXT)and FontReady(O^.Font);
End;

Function TextW(O:PObj):LongInt;
Begin
 If IsVec(O)Then TextW:=VecW(O) Else TextW:=Length(O^.Txt)*O^.TextSize;
End;

Function TextH(O:PObj):LongInt;
Begin
 If IsVec(O)Then TextH:=VecH(O) Else TextH:=O^.TextSize;
End;

Function TextBase(O:PObj):LongInt;
Begin
 If IsVec(O)Then TextBase:=VecBase(O) Else TextBase:=O^.TextSize-O^.TextSize Div 8;
End;

{ Contour du I-eme caractere du texte O (courbe composee en coordonnees
  document) dans TmpGlyph ; Pen = avance cumulee en unites document.
  Retourne faux si le caractere n'a pas de contour. }
Function MakeGlyph(O:PObj;T:String;I:Integer;Pen:Double):Boolean;
Var Sl,K:Integer;
    Gl:PGlyph;
    Sc:Double;
    Bx,By:Double;
Begin
 MakeGlyph:=False;
 Sl:=FontSlot(O^.Font);
 Gl:=GlyphOf(Sl,Ord(T[I]));
 If(Gl=NIL)or(Gl^.N<4)Then Exit;
 If TmpGlyph=NIL Then TmpGlyph:=NewObj(K_BEZIER,4000);
 Sc:=O^.TextSize/TTFonts[Sl].Upem;
 Bx:=O^.Pts^[0].X+Pen;
 By:=O^.Pts^[0].Y+TTFonts[Sl].Asc*Sc;
 For K:=0 To Gl^.N-1 Do
  If Gl^.Pts^[K].X=BRK Then Begin
   TmpGlyph^.Pts^[K].X:=BRK;
   TmpGlyph^.Pts^[K].Y:=0;
  End
   Else Begin
    TmpGlyph^.Pts^[K].X:=Round(Bx+Gl^.Pts^[K].X*Sc);
    TmpGlyph^.Pts^[K].Y:=Round(By-Gl^.Pts^[K].Y*Sc);
   End;
 TmpGlyph^.N:=Gl^.N;
 TmpGlyph^.Closed:=True;
 TmpGlyph^.Kind:=K_BEZIER;
 MakeGlyph:=True;
End;

Function PenAfter(O:PObj;T:String;I:Integer):Double;
Begin
 PenAfter:=AdvOf(FontSlot(O^.Font),Ord(T[I]))*O^.TextSize/TTFonts[FontSlot(O^.Font)].Upem;
End;
{$ELSE}
Function IsVec(O:PObj):Boolean;
Begin
 IsVec:=False;
End;
Function FontReady(Fv:Byte):Boolean;
Begin
 FontReady:=False;
End;
Function TextW(O:PObj):LongInt;
Begin
 TextW:=Length(O^.Txt)*O^.TextSize;
End;
Function TextH(O:PObj):LongInt;
Begin
 TextH:=O^.TextSize;
End;
Function TextBase(O:PObj):LongInt;
Begin
 TextBase:=O^.TextSize-O^.TextSize Div 8;
End;
{$ENDIF}

Procedure ObjBBox(O:PObj;Var X1,Y1,X2,Y2:LongInt);
Var I:Integer;
Begin
 X1:=O^.Pts^[0].X; Y1:=O^.Pts^[0].Y;
 If O^.Kind=K_TEXT Then Begin
  X2:=X1+TextW(O);
  Y2:=Y1+TextH(O);
  Exit;
 End;
 X2:=X1; Y2:=Y1;
 For I:=1 To O^.N-1 Do Begin
  If O^.Pts^[I].X=BRK Then Continue;
  If O^.Pts^[I].X<X1 Then X1:=O^.Pts^[I].X;
  If O^.Pts^[I].X>X2 Then X2:=O^.Pts^[I].X;
  If O^.Pts^[I].Y<Y1 Then Y1:=O^.Pts^[I].Y;
  If O^.Pts^[I].Y>Y2 Then Y2:=O^.Pts^[I].Y;
 End;
End;

Procedure ObjMove(O:PObj;DX,DY:LongInt);
Var I:Integer;
Begin
 For I:=0 To O^.N-1 Do
  If O^.Pts^[I].X<>BRK Then Begin
   Inc(O^.Pts^[I].X,DX);
   Inc(O^.Pts^[I].Y,DY);
  End;
End;

{ Mise a l'echelle par rapport au point (AX,AY) }
Procedure ObjScale(O:PObj;AX,AY,NX,DX,NY,DY:LongInt);
Var I:Integer;
Begin
 If(DX=0)or(DY=0)Then Exit;
 For I:=0 To O^.N-1 Do
  If O^.Pts^[I].X<>BRK Then Begin
   O^.Pts^[I].X:=AX+((O^.Pts^[I].X-AX)*NX) Div DX;
   O^.Pts^[I].Y:=AY+((O^.Pts^[I].Y-AY)*NY) Div DY;
  End;
 If O^.Kind=K_TEXT Then Begin
  O^.TextSize:=(O^.TextSize*NY) Div DY;
  If O^.TextSize<20 Then O^.TextSize:=20;
 End;
End;

Procedure ObjNormalize2(O:PObj);
Var T:LongInt;
Begin
 If O^.N<2 Then Exit;
 If O^.Pts^[0].X>O^.Pts^[1].X Then Begin
  T:=O^.Pts^[0].X; O^.Pts^[0].X:=O^.Pts^[1].X; O^.Pts^[1].X:=T;
 End;
 If O^.Pts^[0].Y>O^.Pts^[1].Y Then Begin
  T:=O^.Pts^[0].Y; O^.Pts^[0].Y:=O^.Pts^[1].Y; O^.Pts^[1].Y:=T;
 End;
End;

{ ------------------------------------------------------------------ }
{ Annuler / Retablir / Presse-papiers                                }
{ ------------------------------------------------------------------ }

Function TakeSnap(OnlySel:Boolean):PSnap;
Var S:PSnap;
    P,C:PObj;
Begin
 New(S);
 S^.N:=0;
 S^.PW:=PageW;
 S^.PH:=PageH;
 S^.Head:=NIL;
 S^.Tail:=NIL;
 P:=ObjHead;
 While P<>NIL Do Begin
  If(Not OnlySel)or P^.Sel Then Begin
   C:=CloneObj(P);
   C^.Prev:=S^.Tail;
   If S^.Tail<>NIL Then S^.Tail^.Next:=C Else S^.Head:=C;
   S^.Tail:=C;
   Inc(S^.N);
  End;
  P:=P^.Next;
 End;
 TakeSnap:=S;
End;

Procedure FreeSnap(Var S:PSnap);
Var P,Nx:PObj;
Begin
 If S=NIL Then Exit;
 P:=S^.Head;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  FreeObj(P);
  P:=Nx;
 End;
 Dispose(S);
 S:=NIL;
End;

{ Remplace le document par le contenu de l'instantane (qui est consomme) }
Procedure RestoreSnap(Var S:PSnap);
Begin
 ClearDoc;
 ObjHead:=S^.Head;
 ObjTail:=S^.Tail;
 ObjCount:=S^.N;
 PageW:=S^.PW;
 PageH:=S^.PH;
 Dispose(S);
 S:=NIL;
End;

Procedure PushList(Var L:Array of PSnap;Var Cnt:Integer;S:PSnap);
Var I:Integer;
Begin
 If Cnt>=UNDO_MAX Then Begin
  FreeSnap(L[0]);
  For I:=0 To UNDO_MAX-2 Do L[I]:=L[I+1];
  Cnt:=UNDO_MAX-1;
 End;
 L[Cnt]:=S;
 Inc(Cnt);
End;

Procedure ClearList(Var L:Array of PSnap;Var Cnt:Integer);
Var I:Integer;
Begin
 For I:=0 To Cnt-1 Do FreeSnap(L[I]);
 Cnt:=0;
End;

Procedure PushUndo;
Begin
 PushList(UndoList,UndoCnt,TakeSnap(False));
 ClearList(RedoList,RedoCnt);
 Modified:=True;
End;

Procedure DoUndo;
Var S:PSnap;
Begin
 If UndoCnt=0 Then Exit;
 PushList(RedoList,RedoCnt,TakeSnap(False));
 Dec(UndoCnt);
 S:=UndoList[UndoCnt];
 UndoList[UndoCnt]:=NIL;
 RestoreSnap(S);
 Modified:=True;
End;

Procedure DoRedo;
Var S:PSnap;
Begin
 If RedoCnt=0 Then Exit;
 PushList(UndoList,UndoCnt,TakeSnap(False));
 Dec(RedoCnt);
 S:=RedoList[RedoCnt];
 RedoList[RedoCnt]:=NIL;
 RestoreSnap(S);
 Modified:=True;
End;

{ ------------------------------------------------------------------ }
{ Selection et organisation                                          }
{ ------------------------------------------------------------------ }

Function SelCount:LongInt;
Var P:PObj;
    C:LongInt;
Begin
 C:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel Then Inc(C);
  P:=P^.Next;
 End;
 SelCount:=C;
End;

Procedure DeselectAll;
Var P:PObj;
Begin
 P:=ObjHead;
 While P<>NIL Do Begin
  P^.Sel:=False;
  P:=P^.Next;
 End;
End;

Procedure SelectIndex(I:LongInt);
Var P,Q:PObj;
    G:Integer;
Begin
 P:=ObjAt(I);
 If P=NIL Then Exit;
 P^.Sel:=True;
 G:=P^.Group;
 If G<>0 Then Begin
  Q:=ObjHead;
  While Q<>NIL Do Begin
   If Q^.Group=G Then Q^.Sel:=True;
   Q:=Q^.Next;
  End;
 End;
End;

Function SelBBox(Var X1,Y1,X2,Y2:LongInt):Boolean;
Var P:PObj;
    A,B,C,D:LongInt;
    First:Boolean;
Begin
 First:=True;
 X1:=0; Y1:=0; X2:=0; Y2:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel Then Begin
   ObjBBox(P,A,B,C,D);
   If First Then Begin
    X1:=A; Y1:=B; X2:=C; Y2:=D;
    First:=False;
   End
    Else
   Begin
    If A<X1 Then X1:=A;
    If B<Y1 Then Y1:=B;
    If C>X2 Then X2:=C;
    If D>Y2 Then Y2:=D;
   End;
  End;
  P:=P^.Next;
 End;
 SelBBox:=Not First;
End;

Procedure DeleteSelection;
Var P,Nx:PObj;
Begin
 P:=ObjHead;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  If P^.Sel Then DeleteObj(P);
  P:=Nx;
 End;
End;

{ Les objets selectionnes passent au premier plan en gardant leur ordre }
Procedure ToFront;
Var P,Nx,Last:PObj;
Begin
 If ObjTail=NIL Then Exit;
 Last:=ObjTail;
 P:=ObjHead;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  If P^.Sel Then Begin
   ListUnlink(P);
   ListAppend(P);
  End;
  If P=Last Then Break;
  P:=Nx;
 End;
End;

Procedure ToBack;
Var P,Pv,First:PObj;
Begin
 If ObjHead=NIL Then Exit;
 First:=ObjHead;
 P:=ObjTail;
 While P<>NIL Do Begin
  Pv:=P^.Prev;
  If P^.Sel Then Begin
   ListUnlink(P);
   ListPrepend(P);
  End;
  If P=First Then Break;
  P:=Pv;
 End;
End;

Procedure OneForward;
Var P,Pv:PObj;
Begin
 If ObjTail=NIL Then Exit;
 P:=ObjTail^.Prev;
 While P<>NIL Do Begin
  Pv:=P^.Prev;
  If P^.Sel and(P^.Next<>NIL)and Not P^.Next^.Sel Then ListSwapNext(P);
  P:=Pv;
 End;
End;

Procedure OneBackward;
Var P,Nx:PObj;
Begin
 If ObjHead=NIL Then Exit;
 P:=ObjHead^.Next;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  If P^.Sel and(P^.Prev<>NIL)and Not P^.Prev^.Sel Then ListSwapNext(P^.Prev);
  P:=Nx;
 End;
End;

Procedure GroupSel;
Var I:LongInt;
Begin
 If SelCount<2 Then Exit;
 Inc(GroupSeq);
 For I:=0 To ObjCount-1 Do If ObjAt(I)^.Sel Then ObjAt(I)^.Group:=GroupSeq;
End;

Procedure UngroupSel;
Var I:LongInt;
Begin
 For I:=0 To ObjCount-1 Do If ObjAt(I)^.Sel Then ObjAt(I)^.Group:=0;
End;

{ Alignement : Mode 0..5 = gauche, centre, droite, haut, milieu, bas }
Procedure AlignSel(Mode:Integer);
Var I:LongInt;
    SX1,SY1,SX2,SY2,A,B,C,D,DX,DY:LongInt;
Begin
 If SelCount<2 Then Exit;
 SelBBox(SX1,SY1,SX2,SY2);
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then Begin
   ObjBBox(ObjAt(I),A,B,C,D);
   DX:=0; DY:=0;
   Case Mode Of
    0:DX:=SX1-A;
    1:DX:=((SX1+SX2) Div 2)-((A+C) Div 2);
    2:DX:=SX2-C;
    3:DY:=SY1-B;
    4:DY:=((SY1+SY2) Div 2)-((B+D) Div 2);
    5:DY:=SY2-D;
   End;
   ObjMove(ObjAt(I),DX,DY);
  End;
End;

{ Distribution : Horiz=True repartit les centres a intervalles reguliers }
Procedure DistributeSel(Horiz:Boolean);
Type
 TPObjs=Array[0..16777215] of PObj;
 TCtrs=Array[0..16777215] of LongInt;
Var Idx:^TPObjs;
    Ctr:^TCtrs;
    N,I,J,Gap:LongInt;
    P,TP:PObj;
    A,B,C,D,First,Last,Target,TC:LongInt;
Begin
 N:=SelCount;
 If N<3 Then Exit;
 GetMem(Idx,N*SizeOf(PObj));
 GetMem(Ctr,N*SizeOf(LongInt));
 N:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel Then Begin
   ObjBBox(P,A,B,C,D);
   Idx^[N]:=P;
   If Horiz Then Ctr^[N]:=(A+C) Div 2 Else Ctr^[N]:=(B+D) Div 2;
   Inc(N);
  End;
  P:=P^.Next;
 End;
 Gap:=N Div 2;
 While Gap>0 Do Begin
  For I:=Gap To N-1 Do Begin
   TP:=Idx^[I];
   TC:=Ctr^[I];
   J:=I;
   While(J>=Gap)and(Ctr^[J-Gap]>TC)Do Begin
    Idx^[J]:=Idx^[J-Gap];
    Ctr^[J]:=Ctr^[J-Gap];
    J:=J-Gap;
   End;
   Idx^[J]:=TP;
   Ctr^[J]:=TC;
  End;
  Gap:=Gap Div 2;
 End;
 First:=Ctr^[0];
 Last:=Ctr^[N-1];
 For I:=1 To N-2 Do Begin
  Target:=First+((Last-First)*I) Div (N-1);
  If Horiz Then ObjMove(Idx^[I],Target-Ctr^[I],0)
           Else ObjMove(Idx^[I],0,Target-Ctr^[I]);
 End;
 FreeMem(Idx,N*SizeOf(PObj));
 FreeMem(Ctr,N*SizeOf(LongInt));
End;

{ Rotation de 90 degres (sens horaire a l'ecran) ou miroirs }
Procedure TransformSel(Mode:Integer);
Var I,K:LongInt;
    X1,Y1,X2,Y2,CX,CY,NX,NY,OX,OY:LongInt;
    O:PObj;
Begin
 If Not SelBBox(X1,Y1,X2,Y2)Then Exit;
 CX:=(X1+X2) Div 2;
 CY:=(Y1+Y2) Div 2;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then Begin
   O:=ObjAt(I);
   If O^.Kind=K_TEXT Then Begin
    OX:=O^.Pts^[0].X+TextW(O) Div 2;
    OY:=O^.Pts^[0].Y+TextH(O) Div 2;
    Case Mode Of
     0:Begin NX:=CX-(OY-CY); NY:=CY+(OX-CX); End;
     1:Begin NX:=2*CX-OX; NY:=OY; End;
    Else Begin NX:=OX; NY:=2*CY-OY; End;
    End;
    O^.Pts^[0].X:=NX-TextW(O) Div 2;
    O^.Pts^[0].Y:=NY-TextH(O) Div 2;
   End
    Else
   Begin
    For K:=0 To O^.N-1 Do If O^.Pts^[K].X<>BRK Then Begin
     OX:=O^.Pts^[K].X;
     OY:=O^.Pts^[K].Y;
     Case Mode Of
      0:Begin O^.Pts^[K].X:=CX-(OY-CY); O^.Pts^[K].Y:=CY+(OX-CX); End;
      1:O^.Pts^[K].X:=2*CX-OX;
     Else O^.Pts^[K].Y:=2*CY-OY;
     End;
    End;
    If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)or(O^.Kind=K_BITMAP)Then ObjNormalize2(O);
   End;
  End;
End;

{ Conversion en courbes : rectangle -> polygone, ellipse -> Bezier }
Procedure ConvertToCurves;
Var I:LongInt;
    O,P:PObj;
    X1,Y1,X2,Y2,CX,CY,RX,RY,KX,KY:LongInt;
    Q:Array[0..12] of TPt;
Begin
 For I:=0 To ObjCount-1 Do Begin
  O:=ObjAt(I);
  If Not O^.Sel Then Continue;
  If O^.Kind=K_RECT Then Begin
   X1:=O^.Pts^[0].X; Y1:=O^.Pts^[0].Y; X2:=O^.Pts^[1].X; Y2:=O^.Pts^[1].Y;
   ObjSetN(O,4);
   O^.Kind:=K_POLY;
   O^.Closed:=True;
   O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
   O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y1;
   O^.Pts^[2].X:=X2; O^.Pts^[2].Y:=Y2;
   O^.Pts^[3].X:=X1; O^.Pts^[3].Y:=Y2;
  End
   Else
  If O^.Kind=K_ELLIPSE Then Begin
   X1:=O^.Pts^[0].X; Y1:=O^.Pts^[0].Y; X2:=O^.Pts^[1].X; Y2:=O^.Pts^[1].Y;
   CX:=(X1+X2) Div 2; CY:=(Y1+Y2) Div 2;
   RX:=(X2-X1) Div 2; RY:=(Y2-Y1) Div 2;
   KX:=(RX*5523) Div 10000; KY:=(RY*5523) Div 10000;
   Q[0].X:=CX+RX;  Q[0].Y:=CY;
   Q[1].X:=CX+RX;  Q[1].Y:=CY+KY;
   Q[2].X:=CX+KX;  Q[2].Y:=CY+RY;
   Q[3].X:=CX;     Q[3].Y:=CY+RY;
   Q[4].X:=CX-KX;  Q[4].Y:=CY+RY;
   Q[5].X:=CX-RX;  Q[5].Y:=CY+KY;
   Q[6].X:=CX-RX;  Q[6].Y:=CY;
   Q[7].X:=CX-RX;  Q[7].Y:=CY-KY;
   Q[8].X:=CX-KX;  Q[8].Y:=CY-RY;
   Q[9].X:=CX;     Q[9].Y:=CY-RY;
   Q[10].X:=CX+KX; Q[10].Y:=CY-RY;
   Q[11].X:=CX+RX; Q[11].Y:=CY-KY;
   Q[12].X:=CX+RX; Q[12].Y:=CY;
   ObjSetN(O,13);
   Move(Q,O^.Pts^,SizeOf(Q));
   O^.Kind:=K_BEZIER;
   O^.Closed:=True;
  End
   Else
  If O^.Kind=K_LINE Then O^.Kind:=K_POLYLINE;
 End;
 P:=NIL;
End;

{ ------------------------------------------------------------------ }
{ Edition avancee : calques, operations booleennes, transformations,   }
{ noeuds, melange, contour, cotes                                      }
{ ------------------------------------------------------------------ }

{ Un objet est-il affiche / selectionnable / imprimable dans la vue courante ? }
Function ObjShown(O:PObj):Boolean;
Begin
 ObjShown:=False;
 If(O^.Layer>=1)and(O^.Layer<=LAYER_N)Then
  If Not LayerVis[O^.Layer]Then Exit;
 If EditMaster Then ObjShown:=O^.Page=0
  Else ObjShown:=(O^.Page=0)or(O^.Page=CurPage);
End;

Function ObjPickable(O:PObj):Boolean;
Begin
 ObjPickable:=False;
 If Not ObjShown(O)Then Exit;
 If(O^.Layer>=1)and(O^.Layer<=LAYER_N)Then
  If LayerLock[O^.Layer]Then Exit;
 If(O^.Page=0)and Not EditMaster Then Exit;
 ObjPickable:=True;
End;

Function ObjPrintable(O:PObj):Boolean;
Begin
 ObjPrintable:=False;
 If(O^.Layer>=1)and(O^.Layer<=LAYER_N)Then
  If Not(LayerVis[O^.Layer]and LayerPrn[O^.Layer])Then Exit;
 ObjPrintable:=(O^.Page=0)or(O^.Page=CurPage);
End;

{ Insere O apres P (P=NIL : en tete de liste) }
Procedure ListInsertAfter(P,O:PObj);
Begin
 If P=NIL Then Begin
  ListPrepend(O);
  Exit;
 End;
 O^.Prev:=P;
 O^.Next:=P^.Next;
 If P^.Next<>NIL Then P^.Next^.Prev:=O Else ObjTail:=O;
 P^.Next:=O;
 Inc(ObjCount);
 CurPtr:=NIL;
End;

{ Copie les attributs graphiques (pas la geometrie) }
Procedure CopyStyle(D,S:PObj);
Begin
 D^.OutCol:=S^.OutCol;
 D^.FillCol:=S^.FillCol;
 D^.FillCol2:=S^.FillCol2;
 D^.FillKind:=S^.FillKind;
 D^.Pattern:=S^.Pattern;
 D^.LineStyle:=S^.LineStyle;
 D^.GradX:=S^.GradX;
 D^.GradY:=S^.GradY;
 D^.Img:=S^.Img;
 D^.TileW:=S^.TileW;
 D^.TileH:=S^.TileH;
 D^.OutW:=S^.OutW;
 D^.Shadow:=S^.Shadow;
 D^.Extrude:=S^.Extrude;
 D^.Layer:=S^.Layer;
 D^.Page:=S^.Page;
End;

Type
 TSelArr=Array[0..199] of PObj;

{ Objets selectionnes, de l'arriere vers l'avant }
Function CollectSel(Var A:TSelArr):Integer;
Var P:PObj;
    N:Integer;
Begin
 N:=0;
 P:=ObjHead;
 While(P<>NIL)and(N<200)Do Begin
  If P^.Sel Then Begin
   A[N]:=P;
   Inc(N);
  End;
  P:=P^.Next;
 End;
 CollectSel:=N;
End;

Var
 EditMsg:String;

{ Remplace la geometrie de O par les points L[0..N-1] relies par des segments
  droits ; Closed : le dernier noeud reboucle sur le premier }
Procedure LinesToBez(O:PObj;Var L:Array of TPt;N:Integer;Closed:Boolean);
Var I,M:Integer;
    P:PPtArr;
    A,B:TPt;
Begin
 M:=N;
 If Closed Then Inc(M);
 If M<2 Then Exit;
 GetMem(P,(3*(M-1)+1)*SizeOf(TPt));
 For I:=0 To M-2 Do Begin
  A:=L[I];
  B:=L[(I+1) Mod N];
  P^[3*I]:=A;
  P^[3*I+1].X:=A.X+(B.X-A.X) Div 3;
  P^[3*I+1].Y:=A.Y+(B.Y-A.Y) Div 3;
  P^[3*I+2].X:=A.X+(2*(B.X-A.X)) Div 3;
  P^[3*I+2].Y:=A.Y+(2*(B.Y-A.Y)) Div 3;
 End;
 P^[3*(M-1)]:=L[(M-1) Mod N];
 FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
 O^.Pts:=P;
 O^.N:=3*(M-1)+1;
 O^.Cap:=O^.N;
 O^.Kind:=K_BEZIER;
 O^.Closed:=Closed;
End;

{ Convertit un rectangle, une ellipse, un polygone ou une ligne en courbe }
Procedure ToBezier(O:PObj);
Var L:Array[0..3] of TPt;
    X1,Y1,X2,Y2,CX,CY,RX,RY,KX,KY:LongInt;
    Q:Array[0..7999] of TPt;
    E:Array[0..12] of TPt;
    I:Integer;
Begin
 Case O^.Kind Of
  K_RECT:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   L[0].X:=X1; L[0].Y:=Y1; L[1].X:=X2; L[1].Y:=Y1;
   L[2].X:=X2; L[2].Y:=Y2; L[3].X:=X1; L[3].Y:=Y2;
   LinesToBez(O,L,4,True);
  End;
  K_ELLIPSE:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   CX:=(X1+X2) Div 2; CY:=(Y1+Y2) Div 2;
   RX:=(X2-X1) Div 2; RY:=(Y2-Y1) Div 2;
   KX:=(RX*5523) Div 10000; KY:=(RY*5523) Div 10000;
   E[0].X:=CX+RX;  E[0].Y:=CY;
   E[1].X:=CX+RX;  E[1].Y:=CY+KY;
   E[2].X:=CX+KX;  E[2].Y:=CY+RY;
   E[3].X:=CX;     E[3].Y:=CY+RY;
   E[4].X:=CX-KX;  E[4].Y:=CY+RY;
   E[5].X:=CX-RX;  E[5].Y:=CY+KY;
   E[6].X:=CX-RX;  E[6].Y:=CY;
   E[7].X:=CX-RX;  E[7].Y:=CY-KY;
   E[8].X:=CX-KX;  E[8].Y:=CY-RY;
   E[9].X:=CX;     E[9].Y:=CY-RY;
   E[10].X:=CX+KX; E[10].Y:=CY-RY;
   E[11].X:=CX+RX; E[11].Y:=CY-KY;
   E[12].X:=CX+RX; E[12].Y:=CY;
   ObjSetN(O,13);
   Move(E,O^.Pts^,SizeOf(E));
   O^.Kind:=K_BEZIER;
   O^.Closed:=True;
  End;
  K_LINE,K_POLYLINE,K_POLY:Begin
   If O^.N<2 Then Exit;
   For I:=0 To O^.N-1 Do Q[I]:=O^.Pts^[I];
   LinesToBez(O,Q,O^.N,O^.Kind=K_POLY);
  End;
 End;
End;

{$IFDEF FPC}

Const
 FL_MAX=8000;
 EDGE_MAX=6000;
 SPL_MAX=30000;
 OUT_MAX=14000;

Type
 TFlat=Record
  N,CN:LongInt;
  CS:Array[0..63] of LongInt;
  P:PPtArr;
 End;
 TEdge=Record
  X1,Y1,X2,Y2:LongInt;
  Own:Byte;
  Head:LongInt;
 End;
 TEdgeArr=Array[0..EDGE_MAX-1] of TEdge;
 PEdgeArr=^TEdgeArr;
 TSplit=Record
  T:Double;
  X,Y:LongInt;
  Next:LongInt;
 End;
 TSplitArr=Array[0..SPL_MAX-1] of TSplit;
 PSplitArr=^TSplitArr;
 TOutSeg=Record
  X1,Y1,X2,Y2:LongInt;
  Used:Boolean;
 End;
 TOutArr=Array[0..OUT_MAX-1] of TOutSeg;
 POutArr=^TOutArr;

Procedure FlatNew(Var F:TFlat);
Begin
 GetMem(F.P,FL_MAX*SizeOf(TPt));
 F.N:=0;
 F.CN:=1;
 F.CS[0]:=0;
End;

Procedure FlatFree(Var F:TFlat);
Begin
 If F.P<>NIL Then FreeMem(F.P,FL_MAX*SizeOf(TPt));
 F.P:=NIL;
 F.N:=0;
 F.CN:=0;
End;

Procedure FlatClear(Var F:TFlat);
Begin
 F.N:=0;
 F.CN:=1;
 F.CS[0]:=0;
End;

Procedure FlatAdd(Var F:TFlat;X,Y:Double);
Begin
 If F.N<FL_MAX Then Begin
  F.P^[F.N].X:=Round(X);
  F.P^[F.N].Y:=Round(Y);
  Inc(F.N);
 End;
End;

Procedure FlatBreak(Var F:TFlat);
Begin
 If(F.CN<64)and(F.N>F.CS[F.CN-1])Then Begin
  F.CS[F.CN]:=F.N;
  Inc(F.CN);
 End;
End;

Function FlatEnd(Var F:TFlat;C:Integer):LongInt;
Begin
 If C+1<F.CN Then FlatEnd:=F.CS[C+1]-1 Else FlatEnd:=F.N-1;
End;

{ Aplatit O en coordonnees document ; Closed : l'objet est ferme }
Procedure FlatObj(O:PObj;Var F:TFlat;Steps:Integer;Var Closed:Boolean);
Var I,J,T:Integer;
    X1,Y1,X2,Y2,CX,CY,RX,RY:LongInt;
    U,V,A,B,C,D:Double;
    P:Array[0..3] of TPt;
Begin
 FlatClear(F);
 Closed:=False;
 Case O^.Kind Of
  K_LINE,K_POLYLINE,K_POLY:Begin
   For I:=0 To O^.N-1 Do FlatAdd(F,O^.Pts^[I].X,O^.Pts^[I].Y);
   Closed:=O^.Kind=K_POLY;
  End;
  K_RECT,K_TEXT,K_BITMAP:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   FlatAdd(F,X1,Y1); FlatAdd(F,X2,Y1); FlatAdd(F,X2,Y2); FlatAdd(F,X1,Y2);
   Closed:=True;
  End;
  K_ELLIPSE:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   CX:=(X1+X2) Div 2; CY:=(Y1+Y2) Div 2;
   RX:=(X2-X1) Div 2; RY:=(Y2-Y1) Div 2;
   For I:=0 To 47 Do
    FlatAdd(F,CX+(RX*ECos[I]) Div 1000,CY+(RY*ESin[I]) Div 1000);
   Closed:=True;
  End;
  K_BEZIER:Begin
   FlatAdd(F,O^.Pts^[0].X,O^.Pts^[0].Y);
   I:=0;
   While I+3<=O^.N-1 Do Begin
    If O^.Pts^[I+1].X=BRK Then Begin
     FlatBreak(F);
     FlatAdd(F,O^.Pts^[I+3].X,O^.Pts^[I+3].Y);
     Inc(I,3);
     Continue;
    End;
    For J:=0 To 3 Do P[J]:=O^.Pts^[I+J];
    For T:=1 To Steps Do Begin
     U:=T/Steps;
     V:=1-U;
     A:=V*V*V; B:=3*V*V*U; C:=3*V*U*U; D:=U*U*U;
     FlatAdd(F,A*P[0].X+B*P[1].X+C*P[2].X+D*P[3].X,
               A*P[0].Y+B*P[1].Y+C*P[2].Y+D*P[3].Y);
    End;
    Inc(I,3);
   End;
   Closed:=O^.Closed;
  End;
 End;
End;

{ Remplace la geometrie de O par les contours de F (polygone, polyligne ou
  courbe composee de segments droits) }
Procedure FlatToObj(O:PObj;Var F:TFlat;Closed:Boolean);
Var C,I,S,E,Tot,K,M,Cn:LongInt;
    P:PPtArr;
    A,B:TPt;
Begin
 If F.N<2 Then Exit;
 If F.CN=1 Then Begin
  FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
  GetMem(O^.Pts,F.N*SizeOf(TPt));
  Move(F.P^,O^.Pts^,F.N*SizeOf(TPt));
  O^.N:=F.N;
  O^.Cap:=F.N;
  If Closed Then O^.Kind:=K_POLY Else O^.Kind:=K_POLYLINE;
  If(O^.Kind=K_POLYLINE)and(F.N=2)Then O^.Kind:=K_LINE;
  O^.Closed:=Closed;
  Exit;
 End;
 Tot:=0;
 For C:=0 To F.CN-1 Do Begin
  S:=F.CS[C]; E:=FlatEnd(F,C);
  M:=E-S+1;
  If Closed Then Inc(M);
  Inc(Tot,3*(M-1)+1);
  If C>0 Then Inc(Tot,2);
 End;
 If Tot>7990 Then Exit;
 GetMem(P,Tot*SizeOf(TPt));
 K:=0;
 For C:=0 To F.CN-1 Do Begin
  S:=F.CS[C]; E:=FlatEnd(F,C);
  Cn:=E-S+1;
  If C>0 Then Begin
   P^[K].X:=BRK; P^[K].Y:=0;
   P^[K+1].X:=BRK; P^[K+1].Y:=0;
   Inc(K,2);
  End;
  M:=Cn;
  If Closed Then Inc(M);
  For I:=0 To M-2 Do Begin
   A:=F.P^[S+I];
   B:=F.P^[S+(I+1) Mod Cn];
   P^[K]:=A;
   P^[K+1].X:=A.X+(B.X-A.X) Div 3;
   P^[K+1].Y:=A.Y+(B.Y-A.Y) Div 3;
   P^[K+2].X:=A.X+(2*(B.X-A.X)) Div 3;
   P^[K+2].Y:=A.Y+(2*(B.Y-A.Y)) Div 3;
   Inc(K,3);
  End;
  P^[K]:=F.P^[S+(M-1) Mod Cn];
  Inc(K);
 End;
 FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
 O^.Pts:=P;
 O^.N:=Tot;
 O^.Cap:=Tot;
 O^.Kind:=K_BEZIER;
 O^.Closed:=Closed;
End;

Var
 BEdge:PEdgeArr;
 BSplit:PSplitArr;
 BOut:POutArr;
 BEdgeN,BSplitN,BOutN:LongInt;

Procedure BAddSplit(E:LongInt;T:Double;X,Y:LongInt);
Var K,Prv,Cur:LongInt;
Begin
 If BSplitN>=SPL_MAX Then Exit;
 K:=BSplitN;
 Inc(BSplitN);
 BSplit^[K].T:=T;
 BSplit^[K].X:=X;
 BSplit^[K].Y:=Y;
 Prv:=-1;
 Cur:=BEdge^[E].Head;
 While(Cur>=0)and(BSplit^[Cur].T<T)Do Begin
  Prv:=Cur;
  Cur:=BSplit^[Cur].Next;
 End;
 BSplit^[K].Next:=Cur;
 If Prv<0 Then BEdge^[E].Head:=K Else BSplit^[Prv].Next:=K;
End;

{ Les deux aretes se coupent-elles ? Ajoute alors le point de coupure aux deux }
Procedure BCross(I,J:LongInt);
Const Eps=1e-9;
Var DX1,DY1,DX2,DY2,Den,T,U,L1,L2:Double;
    PX0,PY0,QX0,QY0,IX,IY:LongInt;
    Hit:Boolean;
Begin
 PX0:=BEdge^[I].X1; PY0:=BEdge^[I].Y1;
 QX0:=BEdge^[J].X1; QY0:=BEdge^[J].Y1;
 DX1:=BEdge^[I].X2-PX0; DY1:=BEdge^[I].Y2-PY0;
 DX2:=BEdge^[J].X2-QX0; DY2:=BEdge^[J].Y2-QY0;
 Den:=DX1*DY2-DY1*DX2;
 If Den=0 Then Begin
  { paralleles : recouvrement colineaire ? }
  If((QX0-PX0)*DY1-(QY0-PY0)*DX1)<>0 Then Exit;
  L1:=DX1*DX1+DY1*DY1;
  L2:=DX2*DX2+DY2*DY2;
  If(L1=0)or(L2=0)Then Exit;
  T:=((QX0-PX0)*DX1+(QY0-PY0)*DY1)/L1;
  If(T>Eps)and(T<1-Eps)Then BAddSplit(I,T,QX0,QY0);
  T:=((BEdge^[J].X2-PX0)*DX1+(BEdge^[J].Y2-PY0)*DY1)/L1;
  If(T>Eps)and(T<1-Eps)Then BAddSplit(I,T,BEdge^[J].X2,BEdge^[J].Y2);
  U:=((PX0-QX0)*DX2+(PY0-QY0)*DY2)/L2;
  If(U>Eps)and(U<1-Eps)Then BAddSplit(J,U,PX0,PY0);
  U:=((BEdge^[I].X2-QX0)*DX2+(BEdge^[I].Y2-QY0)*DY2)/L2;
  If(U>Eps)and(U<1-Eps)Then BAddSplit(J,U,BEdge^[I].X2,BEdge^[I].Y2);
  Exit;
 End;
 T:=((QX0-PX0)*DY2-(QY0-PY0)*DX2)/Den;
 U:=((QX0-PX0)*DY1-(QY0-PY0)*DX1)/Den;
 Hit:=(T>=-Eps)and(T<=1+Eps)and(U>=-Eps)and(U<=1+Eps);
 If Not Hit Then Exit;
 If T<=Eps Then Begin IX:=PX0; IY:=PY0; End
  Else If T>=1-Eps Then Begin IX:=BEdge^[I].X2; IY:=BEdge^[I].Y2; End
  Else If U<=Eps Then Begin IX:=QX0; IY:=QY0; End
  Else If U>=1-Eps Then Begin IX:=BEdge^[J].X2; IY:=BEdge^[J].Y2; End
  Else Begin
   IX:=Round(PX0+T*DX1);
   IY:=Round(PY0+T*DY1);
  End;
 If(T>Eps)and(T<1-Eps)Then BAddSplit(I,T,IX,IY);
 If(U>Eps)and(U<1-Eps)Then BAddSplit(J,U,IX,IY);
End;

{ Point (X,Y) a l'interieur de l'ensemble de contours de proprietaire Own
  (regle pair-impair) }
Function BInside(Own:Byte;X,Y:Double):Boolean;
Var I:LongInt;
    Ins:Boolean;
    YA,YB,XA,XB:Double;
Begin
 Ins:=False;
 For I:=0 To BEdgeN-1 Do
  If BEdge^[I].Own=Own Then Begin
   XA:=BEdge^[I].X1; YA:=BEdge^[I].Y1;
   XB:=BEdge^[I].X2; YB:=BEdge^[I].Y2;
   If(YA>Y)<>(YB>Y)Then
    If X<XA+(Y-YA)*(XB-XA)/(YB-YA) Then Ins:=Not Ins;
  End;
 BInside:=Ins;
End;

Function BRes(Op:Integer;A,B:Boolean):Boolean;
Begin
 Case Op Of
  0:BRes:=A or B;
  1:BRes:=A and B;
 Else BRes:=A and Not B;
 End;
End;

Procedure BEmit(X1,Y1,X2,Y2:LongInt);
Begin
 If(BOutN<OUT_MAX)and((X1<>X2)or(Y1<>Y2))Then Begin
  BOut^[BOutN].X1:=X1; BOut^[BOutN].Y1:=Y1;
  BOut^[BOutN].X2:=X2; BOut^[BOutN].Y2:=Y2;
  BOut^[BOutN].Used:=False;
  Inc(BOutN);
 End;
End;

{ Ajoute les contours de F comme aretes de proprietaire Own }
Procedure BAddEdges(Var F:TFlat;Own:Byte);
Var C,I,S,E,J:LongInt;
Begin
 For C:=0 To F.CN-1 Do Begin
  S:=F.CS[C];
  E:=FlatEnd(F,C);
  If E-S<2 Then Continue;
  For I:=S To E Do Begin
   J:=I+1;
   If J>E Then J:=S;
   If((F.P^[I].X<>F.P^[J].X)or(F.P^[I].Y<>F.P^[J].Y))and(BEdgeN<EDGE_MAX)Then Begin
    BEdge^[BEdgeN].X1:=F.P^[I].X; BEdge^[BEdgeN].Y1:=F.P^[I].Y;
    BEdge^[BEdgeN].X2:=F.P^[J].X; BEdge^[BEdgeN].Y2:=F.P^[J].Y;
    BEdge^[BEdgeN].Own:=Own;
    BEdge^[BEdgeN].Head:=-1;
    Inc(BEdgeN);
   End;
  End;
 End;
End;

{ Operation booleenne sur deux ensembles de contours fermes :
  Op 0 union, 1 intersection, 2 A moins B. R recoit les contours du resultat ;
  retourne False si le resultat est vide }
Function BoolFlat(Op:Integer;Var A,B,R:TFlat):Boolean;
Var I,J,K,Cur,N0,N1:LongInt;
    SX,SY,PX0,PY0,CX,CY,NXp,NYp:LongInt;
    MX0,MY0,DX,DY,Len,NX,NY,Area:Double;
    AL,AR,BL,BR2,Found:Boolean;
    Own:Byte;
    Cnt,Q:LongInt;
    LoopX,LoopY:Array[0..3999] of LongInt;
 Procedure SubEdge(Ow:Byte;X1,Y1,X2,Y2:LongInt);
 Begin
  If(X1=X2)and(Y1=Y2)Then Exit;
  MX0:=(X1+X2)/2;
  MY0:=(Y1+Y2)/2;
  DX:=X2-X1;
  DY:=Y2-Y1;
  Len:=Sqrt(DX*DX+DY*DY);
  NX:=-DY/Len*0.6;
  NY:=DX/Len*0.6;
  AL:=BInside(0,MX0+NX,MY0+NY);
  AR:=BInside(0,MX0-NX,MY0-NY);
  BL:=BInside(1,MX0+NX,MY0+NY);
  BR2:=BInside(1,MX0-NX,MY0-NY);
  If Ow=1 Then
   If AL<>AR Then Exit;
  If BRes(Op,AL,BL)<>BRes(Op,AR,BR2)Then BEmit(X1,Y1,X2,Y2);
 End;
Begin
 BoolFlat:=False;
 FlatClear(R);
 GetMem(BEdge,EDGE_MAX*SizeOf(TEdge));
 GetMem(BSplit,SPL_MAX*SizeOf(TSplit));
 GetMem(BOut,OUT_MAX*SizeOf(TOutSeg));
 BEdgeN:=0; BSplitN:=0; BOutN:=0;
 BAddEdges(A,0);
 N0:=BEdgeN;
 BAddEdges(B,1);
 For I:=0 To N0-1 Do
  For J:=N0 To BEdgeN-1 Do BCross(I,J);
 For I:=0 To BEdgeN-1 Do Begin
  SX:=BEdge^[I].X1; SY:=BEdge^[I].Y1;
  Own:=BEdge^[I].Own;
  Cur:=BEdge^[I].Head;
  While Cur>=0 Do Begin
   SubEdge(Own,SX,SY,BSplit^[Cur].X,BSplit^[Cur].Y);
   SX:=BSplit^[Cur].X; SY:=BSplit^[Cur].Y;
   Cur:=BSplit^[Cur].Next;
  End;
  SubEdge(Own,SX,SY,BEdge^[I].X2,BEdge^[I].Y2);
 End;
 { chainage des segments retenus en contours fermes }
 For I:=0 To BOutN-1 Do
  If Not BOut^[I].Used Then Begin
   PX0:=BOut^[I].X1; PY0:=BOut^[I].Y1;
   LoopX[0]:=PX0; LoopY[0]:=PY0;
   Cnt:=1;
   BOut^[I].Used:=True;
   CX:=BOut^[I].X2; CY:=BOut^[I].Y2;
   Found:=True;
   While Found and((CX<>PX0)or(CY<>PY0))Do Begin
    If Cnt>=4000 Then Begin Found:=False; Break; End;
    LoopX[Cnt]:=CX; LoopY[Cnt]:=CY;
    Inc(Cnt);
    Found:=False;
    For K:=0 To BOutN-1 Do
     If Not BOut^[K].Used Then Begin
      If(BOut^[K].X1=CX)and(BOut^[K].Y1=CY)Then Begin
       NXp:=BOut^[K].X2; NYp:=BOut^[K].Y2;
       Found:=True;
      End
       Else If(BOut^[K].X2=CX)and(BOut^[K].Y2=CY)Then Begin
        NXp:=BOut^[K].X1; NYp:=BOut^[K].Y1;
        Found:=True;
       End;
      If Found Then Begin
       BOut^[K].Used:=True;
       CX:=NXp; CY:=NYp;
       Break;
      End;
     End;
   End;
   If Not Found Then Continue;
   { elimination des points alignes ou doubles }
   Q:=Cnt;
   K:=0;
   While(K<Q)and(Q>=3)Do Begin
    J:=(K+Q-1) Mod Q;
    DX:=LoopX[(K+1) Mod Q]-LoopX[K];
    DY:=LoopY[(K+1) Mod Q]-LoopY[K];
    Area:=(LoopX[K]-LoopX[J])*DY-(LoopY[K]-LoopY[J])*DX;
    If(Area=0)or((LoopX[K]=LoopX[J])and(LoopY[K]=LoopY[J]))Then Begin
     For N1:=K To Q-2 Do Begin
      LoopX[N1]:=LoopX[N1+1];
      LoopY[N1]:=LoopY[N1+1];
     End;
     Dec(Q);
     If K>0 Then Dec(K);
    End
     Else Inc(K);
   End;
   If Q<3 Then Continue;
   If(R.N+Q>FL_MAX)or(R.CN>=64)Then Continue;
   FlatBreak(R);
   For K:=0 To Q-1 Do Begin
    R.P^[R.N].X:=LoopX[K];
    R.P^[R.N].Y:=LoopY[K];
    Inc(R.N);
   End;
  End;
 FreeMem(BEdge,EDGE_MAX*SizeOf(TEdge));
 FreeMem(BSplit,SPL_MAX*SizeOf(TSplit));
 FreeMem(BOut,OUT_MAX*SizeOf(TOutSeg));
 BoolFlat:=R.N>=3;
End;

{ L'objet peut-il servir d'operande (forme fermee) ? }
Function BoolOK(O:PObj):Boolean;
Begin
 BoolOK:=(O^.Kind=K_POLY)or(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)or
         ((O^.Kind=K_BEZIER)and O^.Closed);
End;

Procedure FlatCopy(Var D,S:TFlat);
Begin
 Move(S.P^,D.P^,S.N*SizeOf(TPt));
 D.N:=S.N;
 D.CN:=S.CN;
 Move(S.CS,D.CS,SizeOf(S.CS));
End;

{ Soudure (0), intersection (1), avant moins arriere (2), arriere moins
  avant (3) sur les objets selectionnes }
Procedure BoolSel(Op:Integer);
Var Sl:TSelArr;
    N,I,Tgt,OpC:Integer;
    Acc,Nx,Rs:TFlat;
    Cl,Ok:Boolean;
    Tp,Pr,O:PObj;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 If N<2 Then Begin
  EditMsg:='S'#130'lectionnez au moins deux objets.';
  Exit;
 End;
 For I:=0 To N-1 Do
  If Not BoolOK(Sl[I])Then Begin
   EditMsg:='Seules les formes ferm'#130'es sont accept'#130'es.';
   Exit;
  End;
 { cible : objet dont le resultat reprend les attributs }
 If Op=2 Then Tgt:=N-1 Else Tgt:=0;
 Tp:=Sl[Tgt];
 FlatNew(Acc); FlatNew(Nx); FlatNew(Rs);
 FlatObj(Tp,Acc,12,Cl);
 Ok:=True;
 If Op<2 Then OpC:=Op Else OpC:=2;
 For I:=0 To N-1 Do
  If(I<>Tgt)and Ok Then Begin
   FlatObj(Sl[I],Nx,12,Cl);
   If BoolFlat(OpC,Acc,Nx,Rs)Then FlatCopy(Acc,Rs)
    Else Ok:=False;
  End;
 If Ok Then Begin
  PushUndo;
  Pr:=Sl[0]^.Prev;
  O:=NewObj(K_POLY,3);
  CopyStyle(O,Tp);
  FlatToObj(O,Acc,True);
  For I:=0 To N-1 Do DeleteObj(Sl[I]);
  ListInsertAfter(Pr,O);
  O^.Sel:=True;
  Modified:=True;
 End
  Else EditMsg:='Le r'#130'sultat est vide.';
 FlatFree(Acc); FlatFree(Nx); FlatFree(Rs);
End;

{ Decoupe une forme fermee selon une ligne (couteau) : la forme et une ligne
  doivent etre selectionnees }
Procedure KnifeSel;
Var Sl:TSelArr;
    N,I,Sh,Ln,Side,Pieces:Integer;
    F,H,R:TFlat;
    Cl:Boolean;
    Big,DX,DY,Len,UX,UY:Double;
    X1,Y1,X2,Y2:LongInt;
    O,Pr:PObj;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 Sh:=-1; Ln:=-1;
 For I:=0 To N-1 Do Begin
  If BoolOK(Sl[I])and(Sh<0)Then Sh:=I
   Else If((Sl[I]^.Kind=K_LINE)or(Sl[I]^.Kind=K_POLYLINE))and(Ln<0)Then Ln:=I;
 End;
 If(Sh<0)or(Ln<0)or(N<>2)Then Begin
  EditMsg:='S'#130'lectionnez une forme ferm'#130'e et une ligne.';
  Exit;
 End;
 X1:=Sl[Ln]^.Pts^[0].X; Y1:=Sl[Ln]^.Pts^[0].Y;
 X2:=Sl[Ln]^.Pts^[Sl[Ln]^.N-1].X; Y2:=Sl[Ln]^.Pts^[Sl[Ln]^.N-1].Y;
 DX:=X2-X1; DY:=Y2-Y1;
 Len:=Sqrt(DX*DX+DY*DY);
 If Len<1 Then Exit;
 UX:=DX/Len; UY:=DY/Len;
 Big:=400000;
 FlatNew(F); FlatNew(H); FlatNew(R);
 FlatObj(Sl[Sh],F,12,Cl);
 PushUndo;
 Pr:=Sl[Sh]^.Prev;
 If Pr=Sl[Ln] Then Pr:=Pr^.Prev;
 Pieces:=0;
 For Side:=0 To 1 Do Begin
  FlatClear(H);
  If Side=0 Then Begin
   FlatAdd(H,X1-UX*Big,Y1-UY*Big);
   FlatAdd(H,X1+UX*Big,Y1+UY*Big);
   FlatAdd(H,X1+UX*Big-UY*Big,Y1+UY*Big+UX*Big);
   FlatAdd(H,X1-UX*Big-UY*Big,Y1-UY*Big+UX*Big);
  End
   Else Begin
    FlatAdd(H,X1-UX*Big,Y1-UY*Big);
    FlatAdd(H,X1-UX*Big+UY*Big,Y1-UY*Big-UX*Big);
    FlatAdd(H,X1+UX*Big+UY*Big,Y1+UY*Big-UX*Big);
    FlatAdd(H,X1+UX*Big,Y1+UY*Big);
   End;
  If BoolFlat(1,F,H,R)Then Begin
   O:=NewObj(K_POLY,3);
   CopyStyle(O,Sl[Sh]);
   FlatToObj(O,R,True);
   ListInsertAfter(Pr,O);
   Pr:=O;
   O^.Sel:=True;
   Inc(Pieces);
  End;
 End;
 FlatFree(F); FlatFree(H); FlatFree(R);
 If Pieces>0 Then Begin
  DeleteObj(Sl[Sh]);
  DeleteObj(Sl[Ln]);
  Modified:=True;
 End
  Else EditMsg:='La ligne ne coupe pas la forme.';
End;

{ Rend O en polygone dense (les courbes deviennent des segments courts) }
Procedure Densify(O:PObj);
Var F,G:TFlat;
    Cl:Boolean;
    C,S,E,I,J,K,Cn:LongInt;
    Tot,Step,Len:Double;
    X1,Y1,X2,Y2:Double;
Begin
 If(O^.Kind=K_TEXT)or(O^.Kind=K_BITMAP)Then Exit;
 FlatNew(F); FlatNew(G);
 FlatObj(O,F,16,Cl);
 Tot:=0;
 For I:=0 To F.N-2 Do
  Tot:=Tot+Sqrt(Sqr(1.0*F.P^[I+1].X-F.P^[I].X)+Sqr(1.0*F.P^[I+1].Y-F.P^[I].Y));
 Step:=Tot/3000;
 If Step<60 Then Step:=60;
 For C:=0 To F.CN-1 Do Begin
  S:=F.CS[C]; E:=FlatEnd(F,C);
  Cn:=E-S+1;
  If C>0 Then FlatBreak(G);
  For I:=S To E Do Begin
   X1:=F.P^[I].X; Y1:=F.P^[I].Y;
   FlatAdd(G,X1,Y1);
   If Cl or(I<E)Then Begin
    J:=S+((I-S+1) Mod Cn);
    X2:=F.P^[J].X; Y2:=F.P^[J].Y;
    Len:=Sqrt(Sqr(X2-X1)+Sqr(Y2-Y1));
    K:=Trunc(Len/Step);
    For J:=1 To K Do
     FlatAdd(G,X1+(X2-X1)*J/(K+1),Y1+(Y2-Y1)*J/(K+1));
   End;
  End;
 End;
 FlatToObj(O,G,Cl);
 FlatFree(F); FlatFree(G);
End;

{ Contours paralleles : N copies a la distance Dist (1/10 mm ; positif = vers
  l'exterieur, negatif = vers l'interieur) }
Procedure ContourSel(Steps:Integer;Dist:LongInt);
Var Sl:TSelArr;
    N,K,S:Integer;
    F,G:TFlat;
    Cl:Boolean;
    C,C2,I,P0,P1,Cn,St,En,Cross,Depth:LongInt;
    Area,D,E1X,E1Y,E2X,E2Y,L1,L2,N1X,N1Y,N2X,N2Y,Dot,MX,MY,ML,Sg,Px,Py:Double;
    Ax,Ay,Bx,By:LongInt;
    O,Pr:PObj;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 If N=0 Then Begin
  EditMsg:='S'#130'lectionnez un objet.';
  Exit;
 End;
 PushUndo;
 FlatNew(F); FlatNew(G);
 For K:=0 To N-1 Do Begin
  If Not BoolOK(Sl[K])Then Continue;
  FlatObj(Sl[K],F,12,Cl);
  If F.N<3 Then Continue;
  If Dist>=0 Then Pr:=Sl[K]^.Prev Else Pr:=Sl[K];
  For S:=1 To Steps Do Begin
   D:=Dist*S;
   FlatClear(G);
   For C:=0 To F.CN-1 Do Begin
    St:=F.CS[C]; En:=FlatEnd(F,C);
    Cn:=En-St+1;
    If Cn<3 Then Continue;
    Area:=0;
    For I:=0 To Cn-1 Do Begin
     P0:=St+I; P1:=St+((I+1) Mod Cn);
     Area:=Area+1.0*F.P^[P0].X*F.P^[P1].Y-1.0*F.P^[P1].X*F.P^[P0].Y;
    End;
    { profondeur d'emboitement : un trou se decale en sens inverse }
    Depth:=0;
    Px:=F.P^[St].X; Py:=F.P^[St].Y;
    For C2:=0 To F.CN-1 Do
     If C2<>C Then Begin
      Cross:=0;
      For I:=F.CS[C2] To FlatEnd(F,C2) Do Begin
       P0:=I;
       If I=FlatEnd(F,C2) Then P1:=F.CS[C2] Else P1:=I+1;
       Ax:=F.P^[P0].X; Ay:=F.P^[P0].Y; Bx:=F.P^[P1].X; By:=F.P^[P1].Y;
       If(Ay>Py)<>(By>Py)Then
        If Px<Ax+(Py-Ay)*(Bx-Ax)/(By-Ay) Then Inc(Cross);
      End;
      If Odd(Cross)Then Inc(Depth);
     End;
    Sg:=1;
    If Area<0 Then Sg:=-1;
    If Odd(Depth)Then Sg:=-Sg;
    If C>0 Then FlatBreak(G);
    For I:=0 To Cn-1 Do Begin
     P0:=St+((I+Cn-1) Mod Cn); P1:=St+((I+1) Mod Cn);
     E1X:=F.P^[St+I].X-F.P^[P0].X; E1Y:=F.P^[St+I].Y-F.P^[P0].Y;
     E2X:=F.P^[P1].X-F.P^[St+I].X; E2Y:=F.P^[P1].Y-F.P^[St+I].Y;
     L1:=Sqrt(E1X*E1X+E1Y*E1Y); L2:=Sqrt(E2X*E2X+E2Y*E2Y);
     If L1=0 Then L1:=1;
     If L2=0 Then L2:=1;
     N1X:=Sg*E1Y/L1; N1Y:=-Sg*E1X/L1;
     N2X:=Sg*E2Y/L2; N2Y:=-Sg*E2X/L2;
     Dot:=N1X*N2X+N1Y*N2Y;
     MX:=N1X+N2X; MY:=N1Y+N2Y;
     If 1+Dot<0.1 Then Begin
      ML:=Sqrt(MX*MX+MY*MY);
      If ML>0 Then Begin MX:=MX/ML*2; MY:=MY/ML*2; End;
     End
      Else Begin MX:=MX/(1+Dot); MY:=MY/(1+Dot); End;
     FlatAdd(G,F.P^[St+I].X+MX*D,F.P^[St+I].Y+MY*D);
    End;
   End;
   If G.N>=3 Then Begin
    O:=NewObj(K_POLY,3);
    CopyStyle(O,Sl[K]);
    O^.Shadow:=False;
    O^.Extrude:=False;
    FlatToObj(O,G,True);
    ListInsertAfter(Pr,O);
    If Dist<0 Then Pr:=O;
    Modified:=True;
   End;
  End;
 End;
 FlatFree(F); FlatFree(G);
End;

{ Deforme les objets selectionnes : effilement (perspective) ou enveloppe.
  Mode 0 haut, 1 bas, 2 gauche, 3 droite plus etroits ; 4 arc horizontal ;
  5 arc vertical ; 6 vague. Pct : amplitude en pour cent }
Procedure WarpSel(Mode,Pct:Integer);
Var Sl:TSelArr;
    N,K,I:Integer;
    X1,Y1,X2,Y2:LongInt;
    W,H,P,U,V,F,CX,CY,X,Y:Double;
    O:PObj;
Begin
 EditMsg:='';
 If Not SelBBox(X1,Y1,X2,Y2)Then Exit;
 W:=X2-X1; H:=Y2-Y1;
 If(W<=0)or(H<=0)Then Begin
  EditMsg:='La s'#130'lection est trop plate.';
  Exit;
 End;
 CX:=(X1+X2)/2; CY:=(Y1+Y2)/2;
 P:=Pct/100;
 N:=CollectSel(Sl);
 PushUndo;
 For K:=0 To N-1 Do Begin
  O:=Sl[K];
  If(O^.Kind=K_TEXT)or(O^.Kind=K_BITMAP)Then Continue;
  If Mode>=4 Then Densify(O)
   Else If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)Then ToBezier(O);
  For I:=0 To O^.N-1 Do
   If O^.Pts^[I].X<>BRK Then Begin
    X:=O^.Pts^[I].X; Y:=O^.Pts^[I].Y;
    U:=(X-X1)/W; V:=(Y-Y1)/H;
    Case Mode Of
     0:Begin F:=1-P*(1-V); X:=CX+(X-CX)*F; End;
     1:Begin F:=1-P*V; X:=CX+(X-CX)*F; End;
     2:Begin F:=1-P*(1-U); Y:=CY+(Y-CY)*F; End;
     3:Begin F:=1-P*U; Y:=CY+(Y-CY)*F; End;
     4:Y:=Y-P*H*Sin(Pi*U);
     5:X:=X+P*W*Sin(Pi*V);
    Else Y:=Y+P*H*0.5*Sin(2*Pi*U);
    End;
    O^.Pts^[I].X:=Round(X);
    O^.Pts^[I].Y:=Round(Y);
   End;
 End;
 Modified:=True;
End;

{ Fusionne les objets selectionnes en une seule courbe composee }
Procedure CombineSel;
Var Sl:TSelArr;
    N,I,K,M:Integer;
    Tot:LongInt;
    P:PPtArr;
    O,Pr:PObj;
    AllClosed:Boolean;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 If N<2 Then Begin
  EditMsg:='S'#130'lectionnez au moins deux objets.';
  Exit;
 End;
 Tot:=0;
 AllClosed:=True;
 For I:=0 To N-1 Do Begin
  If(Sl[I]^.Kind=K_TEXT)or(Sl[I]^.Kind=K_BITMAP)Then Begin
   EditMsg:='Le texte et les bitmaps ne se combinent pas.';
   Exit;
  End;
 End;
 PushUndo;
 For I:=0 To N-1 Do Begin
  ToBezier(Sl[I]);
  Inc(Tot,Sl[I]^.N);
  If I>0 Then Inc(Tot,2);
  If Not Sl[I]^.Closed Then AllClosed:=False;
 End;
 If Tot>7990 Then Begin
  EditMsg:='Trop de noeuds.';
  Exit;
 End;
 GetMem(P,Tot*SizeOf(TPt));
 K:=0;
 For I:=0 To N-1 Do Begin
  If I>0 Then Begin
   P^[K].X:=BRK; P^[K].Y:=0;
   P^[K+1].X:=BRK; P^[K+1].Y:=0;
   Inc(K,2);
  End;
  For M:=0 To Sl[I]^.N-1 Do Begin
   P^[K]:=Sl[I]^.Pts^[M];
   Inc(K);
  End;
 End;
 O:=NewObj(K_BEZIER,3);
 CopyStyle(O,Sl[0]);
 FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
 O^.Pts:=P;
 O^.N:=Tot;
 O^.Cap:=Tot;
 O^.Closed:=AllClosed;
 If Not AllClosed Then Begin
  O^.FillKind:=FK_NONE;
  O^.FillCol:=-1;
 End;
 Pr:=Sl[0]^.Prev;
 For I:=0 To N-1 Do DeleteObj(Sl[I]);
 ListInsertAfter(Pr,O);
 O^.Sel:=True;
 Modified:=True;
End;

{ Separe une courbe composee en objets independants }
Procedure BreakApartSel;
Var Sl:TSelArr;
    N,K:Integer;
    I,S,M:Integer;
    O,Pr,Q:PObj;
    Any:Boolean;
 Procedure Piece(A,B:Integer);
 Var J:Integer;
 Begin
  If B-A<3 Then Exit;
  Q:=NewObj(K_BEZIER,B-A+1);
  CopyStyle(Q,O);
  For J:=A To B Do Q^.Pts^[J-A]:=O^.Pts^[J];
  Q^.Closed:=O^.Closed;
  Q^.Group:=O^.Group;
  ListInsertAfter(Pr,Q);
  Pr:=Q;
  Q^.Sel:=True;
 End;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 Any:=False;
 For K:=0 To N-1 Do
  If HasBrk(Sl[K])Then Any:=True;
 If Not Any Then Begin
  EditMsg:='Aucune courbe compos'#130'e s'#130'lectionn'#130'e.';
  Exit;
 End;
 PushUndo;
 For K:=0 To N-1 Do Begin
  O:=Sl[K];
  If Not HasBrk(O)Then Continue;
  Pr:=O^.Prev;
  S:=0;
  I:=0;
  While I+3<=O^.N-1 Do Begin
   If O^.Pts^[I+1].X=BRK Then Begin
    Piece(S,I);
    S:=I+3;
   End;
   Inc(I,3);
  End;
  Piece(S,O^.N-1);
  M:=0;
  DeleteObj(O);
 End;
 Modified:=True;
End;

{ ------------------------------------------------------------------ }
{ Transformations numeriques                                          }
{ ------------------------------------------------------------------ }

Procedure XformObj(O:PObj;A,B,C,D,CX,CY:Double);
Var I:Integer;
    X1,Y1,X2,Y2:LongInt;
    Q:Array[0..3] of TPt;
    Sc:Double;
    LX,LY,HX,HY:LongInt;
 Procedure Map(Var P:TPt);
 Var DX,DY:Double;
 Begin
  DX:=P.X-CX;
  DY:=P.Y-CY;
  P.X:=Round(CX+A*DX+C*DY);
  P.Y:=Round(CY+B*DX+D*DY);
 End;
Begin
 If O^.Kind=K_TEXT Then Begin
  Q[0].X:=O^.Pts^[0].X+TextW(O) Div 2;
  Q[0].Y:=O^.Pts^[0].Y+TextH(O) Div 2;
  Map(Q[0]);
  Sc:=Sqrt(Abs(A*D-B*C));
  O^.TextSize:=Clamp(Round(O^.TextSize*Sc),20,2000);
  O^.Pts^[0].X:=Q[0].X-TextW(O) Div 2;
  O^.Pts^[0].Y:=Q[0].Y-TextH(O) Div 2;
  Exit;
 End;
 If(O^.Kind=K_BITMAP)or(((O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE))and(B=0)and(C=0))Then Begin
  ObjBBox(O,X1,Y1,X2,Y2);
  Q[0].X:=X1; Q[0].Y:=Y1; Q[1].X:=X2; Q[1].Y:=Y1;
  Q[2].X:=X2; Q[2].Y:=Y2; Q[3].X:=X1; Q[3].Y:=Y2;
  For I:=0 To 3 Do Map(Q[I]);
  LX:=Q[0].X; HX:=Q[0].X; LY:=Q[0].Y; HY:=Q[0].Y;
  For I:=1 To 3 Do Begin
   If Q[I].X<LX Then LX:=Q[I].X;
   If Q[I].X>HX Then HX:=Q[I].X;
   If Q[I].Y<LY Then LY:=Q[I].Y;
   If Q[I].Y>HY Then HY:=Q[I].Y;
  End;
  O^.Pts^[0].X:=LX; O^.Pts^[0].Y:=LY;
  O^.Pts^[1].X:=HX; O^.Pts^[1].Y:=HY;
  Exit;
 End;
 If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)Then ToBezier(O);
 For I:=0 To O^.N-1 Do
  If O^.Pts^[I].X<>BRK Then Map(O^.Pts^[I]);
End;

{ Matrice 2x2 appliquee autour du centre de la selection }
Procedure AffineSel(A,B,C,D:Double);
Var X1,Y1,X2,Y2:LongInt;
    P:PObj;
Begin
 If Not SelBBox(X1,Y1,X2,Y2)Then Exit;
 PushUndo;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel Then XformObj(P,A,B,C,D,(X1+X2)/2,(Y1+Y2)/2);
  P:=P^.Next;
 End;
 Modified:=True;
End;

Procedure RotateSel(Deg:Double);
Var A:Double;
Begin
 A:=Deg*Pi/180;
 AffineSel(Cos(A),-Sin(A),Sin(A),Cos(A));
End;

Procedure SkewSel(HDeg,VDeg:Double);
Begin
 AffineSel(1,-Sin(VDeg*Pi/180)/Cos(VDeg*Pi/180),-Sin(HDeg*Pi/180)/Cos(HDeg*Pi/180),1);
End;

{ ------------------------------------------------------------------ }
{ Melange                                                             }
{ ------------------------------------------------------------------ }

Function LerpCol(C1,C2:Integer;T:Double):Integer;
Var R,G,B:Integer;
Begin
 If(C1<0)or(C2<0)Then Begin
  LerpCol:=C1;
  Exit;
 End;
 R:=Round(PalR[C1]+(PalR[C2]-PalR[C1])*T);
 G:=Round(PalG[C1]+(PalG[C2]-PalG[C1])*T);
 B:=Round(PalB[C1]+(PalB[C2]-PalB[C1])*T);
 LerpCol:=NearestColor(R,G,B);
End;

{ Etapes intermediaires entre les deux premiers objets selectionnes }
Procedure BlendSel(Steps:Integer;Rot:Double);
Var Sl:TSelArr;
    CX,CY:LongInt;
    Ang:Double;
    N,I,J:Integer;
    A,B,CA,CB,O,Pr:PObj;
    T:Double;
    Same:Boolean;
    AX1,AY1,AX2,AY2,BX1,BY1,BX2,BY2,NX1,NY1,NX2,NY2:LongInt;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 If N<>2 Then Begin
  EditMsg:='S'#130'lectionnez exactement deux objets.';
  Exit;
 End;
 A:=Sl[0]; B:=Sl[1];
 If(A^.Kind=K_TEXT)or(B^.Kind=K_TEXT)or(A^.Kind=K_BITMAP)or(B^.Kind=K_BITMAP)Then Begin
  EditMsg:='Le m'#130'lange concerne les formes.';
  Exit;
 End;
 PushUndo;
 CA:=CloneObj(A);
 CB:=CloneObj(B);
 ToBezier(CA);
 ToBezier(CB);
 Same:=(CA^.Kind=K_BEZIER)and(CB^.Kind=K_BEZIER)and(CA^.N=CB^.N)and
       Not HasBrk(CA)and Not HasBrk(CB);
 ObjBBox(A,AX1,AY1,AX2,AY2);
 ObjBBox(B,BX1,BY1,BX2,BY2);
 Inc(GroupSeq);
 A^.Group:=GroupSeq;
 B^.Group:=GroupSeq;
 Pr:=A;
 For I:=1 To Steps Do Begin
  T:=I/(Steps+1);
  If Same Then Begin
   O:=CloneObj(CA);
   For J:=0 To O^.N-1 Do Begin
    O^.Pts^[J].X:=Round(CA^.Pts^[J].X+(CB^.Pts^[J].X-CA^.Pts^[J].X)*T);
    O^.Pts^[J].Y:=Round(CA^.Pts^[J].Y+(CB^.Pts^[J].Y-CA^.Pts^[J].Y)*T);
   End;
  End
   Else Begin
    O:=CloneObj(A);
    NX1:=Round(AX1+(BX1-AX1)*T); NY1:=Round(AY1+(BY1-AY1)*T);
    NX2:=Round(AX2+(BX2-AX2)*T); NY2:=Round(AY2+(BY2-AY2)*T);
    If(AX2>AX1)and(AY2>AY1)Then
     ObjScale(O,AX1,AY1,Max(1,NX2-NX1),AX2-AX1,Max(1,NY2-NY1),AY2-AY1);
    ObjMove(O,NX1-AX1,NY1-AY1);
   End;
  O^.Sel:=False;
  O^.Group:=GroupSeq;
  O^.FillCol:=LerpCol(A^.FillCol,B^.FillCol,T);
  O^.FillCol2:=LerpCol(A^.FillCol2,B^.FillCol2,T);
  O^.OutCol:=LerpCol(A^.OutCol,B^.OutCol,T);
  O^.OutW:=Round(A^.OutW+(B^.OutW-A^.OutW)*T);
  O^.Shadow:=False;
  If Rot<>0 Then Begin
   Ang:=Rot*T*Pi/180;
   ObjBBox(O,AX1,AY1,AX2,AY2);
   CX:=(AX1+AX2) Div 2;
   CY:=(AY1+AY2) Div 2;
   XformObj(O,Cos(Ang),-Sin(Ang),Sin(Ang),Cos(Ang),CX,CY);
  End;
  ListInsertAfter(Pr,O);
  Pr:=O;
 End;
 FreeObj(CA);
 FreeObj(CB);
 Modified:=True;
End;

{ ------------------------------------------------------------------ }
{ Cotes et connecteurs                                                }
{ ------------------------------------------------------------------ }

Function NewLine(X1,Y1,X2,Y2:LongInt):PObj;
Var O:PObj;
Begin
 O:=NewObj(K_LINE,2);
 O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
 O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
 O^.OutCol:=0;
 O^.OutW:=3;
 O^.FillKind:=FK_NONE;
 O^.FillCol:=-1;
 O^.LineStyle:=0;
 NewLine:=O;
End;

{ Ligne de cote horizontale ou verticale sous / a droite de la selection }
Procedure DimensionSel(Vertical:Boolean);
Var X1,Y1,X2,Y2,V:LongInt;
    S:String;
    O,T:PObj;
    Gp:Integer;
Begin
 EditMsg:='';
 If Not SelBBox(X1,Y1,X2,Y2)Then Begin
  EditMsg:='S'#130'lectionnez un objet.';
  Exit;
 End;
 PushUndo;
 Inc(GroupSeq);
 Gp:=GroupSeq;
 If Vertical Then Begin
  V:=X2+200;
  S:=MMStr(Y2-Y1)+' mm';
  O:=NewLine(V,Y1,V,Y2); O^.Group:=Gp; AddObj(O);
  O:=NewLine(X2+60,Y1,V+60,Y1); O^.Group:=Gp; AddObj(O);
  O:=NewLine(X2+60,Y2,V+60,Y2); O^.Group:=Gp; AddObj(O);
  O:=NewLine(V-40,Y1+60,V+40,Y1-20); O^.Group:=Gp; AddObj(O);
  O:=NewLine(V-40,Y2+20,V+40,Y2-60); O^.Group:=Gp; AddObj(O);
  T:=NewObj(K_TEXT,1);
  T^.Pts^[0].X:=V+90;
  T^.Pts^[0].Y:=(Y1+Y2) Div 2-60;
 End
  Else Begin
   V:=Y2+200;
   S:=MMStr(X2-X1)+' mm';
   O:=NewLine(X1,V,X2,V); O^.Group:=Gp; AddObj(O);
   O:=NewLine(X1,Y2+60,X1,V+60); O^.Group:=Gp; AddObj(O);
   O:=NewLine(X2,Y2+60,X2,V+60); O^.Group:=Gp; AddObj(O);
   O:=NewLine(X1+60,V-40,X1-20,V+40); O^.Group:=Gp; AddObj(O);
   O:=NewLine(X2-60,V+40,X2+20,V-40); O^.Group:=Gp; AddObj(O);
   T:=NewObj(K_TEXT,1);
   T^.Pts^[0].X:=(X1+X2) Div 2-(Length(S)*120) Div 2;
   T^.Pts^[0].Y:=V+90;
  End;
 T^.Txt:=S;
 T^.TextSize:=120;
 T^.FillCol:=0;
 T^.FillKind:=FK_SOLID;
 T^.OutCol:=-1;
 T^.Group:=Gp;
 AddObj(T);
 Modified:=True;
End;

{ Connecteur coude entre les deux objets selectionnes (trace fixe) }
Procedure ConnectSel;
Var Sl:TSelArr;
    N:Integer;
    AX1,AY1,AX2,AY2,BX1,BY1,BX2,BY2,MX,MY:LongInt;
    O:PObj;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 If N<>2 Then Begin
  EditMsg:='S'#130'lectionnez exactement deux objets.';
  Exit;
 End;
 ObjBBox(Sl[0],AX1,AY1,AX2,AY2);
 ObjBBox(Sl[1],BX1,BY1,BX2,BY2);
 PushUndo;
 O:=NewObj(K_POLYLINE,4);
 O^.FillKind:=FK_NONE;
 O^.FillCol:=-1;
 If Abs((AX1+AX2)-(BX1+BX2))>=Abs((AY1+AY2)-(BY1+BY2))Then Begin
  { liaison horizontale }
  If(AX1+AX2)<(BX1+BX2)Then Begin
   O^.Pts^[0].X:=AX2; O^.Pts^[3].X:=BX1;
  End
   Else Begin
    O^.Pts^[0].X:=AX1; O^.Pts^[3].X:=BX2;
   End;
  O^.Pts^[0].Y:=(AY1+AY2) Div 2;
  O^.Pts^[3].Y:=(BY1+BY2) Div 2;
  MX:=(O^.Pts^[0].X+O^.Pts^[3].X) Div 2;
  O^.Pts^[1].X:=MX; O^.Pts^[1].Y:=O^.Pts^[0].Y;
  O^.Pts^[2].X:=MX; O^.Pts^[2].Y:=O^.Pts^[3].Y;
 End
  Else Begin
   If(AY1+AY2)<(BY1+BY2)Then Begin
    O^.Pts^[0].Y:=AY2; O^.Pts^[3].Y:=BY1;
   End
    Else Begin
     O^.Pts^[0].Y:=AY1; O^.Pts^[3].Y:=BY2;
    End;
   O^.Pts^[0].X:=(AX1+AX2) Div 2;
   O^.Pts^[3].X:=(BX1+BX2) Div 2;
   MY:=(O^.Pts^[0].Y+O^.Pts^[3].Y) Div 2;
   O^.Pts^[1].Y:=MY; O^.Pts^[1].X:=O^.Pts^[0].X;
   O^.Pts^[2].Y:=MY; O^.Pts^[2].X:=O^.Pts^[3].X;
  End;
 AddObj(O);
 Modified:=True;
End;

{ ------------------------------------------------------------------ }
{ Noeuds                                                              }
{ ------------------------------------------------------------------ }

{ Operations sur le noeud (NodeObj,NodeIdx) de l'outil Forme :
  1 segment en ligne, 2 segment en courbe, 3 noeud lisse, 4 noeud symetrique,
  5 noeud anguleux, 6 casser le chemin, 7 fermer le chemin }
Procedure NodeOp(Op:Integer);
Var O,Q,Pr:PObj;
    A,S,I,J,M,Pre,Nxt:Integer;
    P:PPtArr;
    DX,DY,LI,LO,L1,L2:Double;
    VX,VY:Double;
    Sl:TSelArr;
    N,K:Integer;
 Function NodeSet:Boolean;
 Begin
  NodeSet:=(NodeObj>=0)and(NodeObj<ObjCount)and(NodeIdx>=0);
 End;
Begin
 EditMsg:='';
 If Op=7 Then Begin
  N:=CollectSel(Sl);
  PushUndo;
  For K:=0 To N-1 Do Begin
   O:=Sl[K];
   If(O^.Kind=K_POLYLINE)and(O^.N>=3)Then Begin
    O^.Kind:=K_POLY;
    O^.Closed:=True;
   End
    Else If(O^.Kind=K_BEZIER)and Not O^.Closed and Not HasBrk(O)Then Begin
     If(O^.Pts^[0].X<>O^.Pts^[O^.N-1].X)or(O^.Pts^[0].Y<>O^.Pts^[O^.N-1].Y)Then Begin
      M:=O^.N;
      If M+3>7990 Then Continue;
      ObjSetN(O,M+3);
      DX:=O^.Pts^[0].X-O^.Pts^[M-1].X;
      DY:=O^.Pts^[0].Y-O^.Pts^[M-1].Y;
      O^.Pts^[M].X:=O^.Pts^[M-1].X+Round(DX/3);
      O^.Pts^[M].Y:=O^.Pts^[M-1].Y+Round(DY/3);
      O^.Pts^[M+1].X:=O^.Pts^[M-1].X+Round(2*DX/3);
      O^.Pts^[M+1].Y:=O^.Pts^[M-1].Y+Round(2*DY/3);
      O^.Pts^[M+2]:=O^.Pts^[0];
     End;
     O^.Closed:=True;
    End;
  End;
  Modified:=True;
  Exit;
 End;
 If Not NodeSet Then Begin
  EditMsg:='S'#130'lectionnez un noeud avec l''outil Forme.';
  Exit;
 End;
 O:=ObjAt(NodeObj);
 If(O=NIL)or(O^.Kind=K_TEXT)or(O^.Kind=K_BITMAP)Then Exit;
 PushUndo;
 O:=ObjAt(NodeObj);
 If(O^.Kind=K_LINE)or(O^.Kind=K_POLYLINE)or(O^.Kind=K_POLY)Then Begin
  NodeIdx:=NodeIdx*3;
  ToBezier(O);
 End
  Else If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)Then Begin
   ToBezier(O);
   NodeIdx:=-1;
   EditMsg:='Forme convertie en courbe : res'#130'lectionnez le noeud.';
   Exit;
  End;
 If(O^.Kind<>K_BEZIER)or(NodeIdx>=O^.N)Then Exit;
 A:=NodeIdx;
 Case Op Of
  1,2:Begin
   Case A Mod 3 Of
    0:Begin
       If(A+3<=O^.N-1)and(O^.Pts^[A+1].X<>BRK)Then S:=A Else S:=A-3;
      End;
    1:S:=A-1;
   Else S:=A-2;
   End;
   If(S<0)or(S+3>O^.N-1)Then Exit;
   DX:=O^.Pts^[S+3].X-O^.Pts^[S].X;
   DY:=O^.Pts^[S+3].Y-O^.Pts^[S].Y;
   If Op=1 Then Begin
    O^.Pts^[S+1].X:=O^.Pts^[S].X+Round(DX/3);
    O^.Pts^[S+1].Y:=O^.Pts^[S].Y+Round(DY/3);
    O^.Pts^[S+2].X:=O^.Pts^[S].X+Round(2*DX/3);
    O^.Pts^[S+2].Y:=O^.Pts^[S].Y+Round(2*DY/3);
   End
    Else Begin
     O^.Pts^[S+1].X:=O^.Pts^[S].X+Round(DX/3-DY/4);
     O^.Pts^[S+1].Y:=O^.Pts^[S].Y+Round(DY/3+DX/4);
     O^.Pts^[S+2].X:=O^.Pts^[S].X+Round(2*DX/3-DY/4);
     O^.Pts^[S+2].Y:=O^.Pts^[S].Y+Round(2*DY/3+DX/4);
    End;
  End;
  3,4,5:Begin
   If Op=5 Then Begin
    EditMsg:='Noeud anguleux : les poign'#130'es sont ind'#130'pendantes.';
    Exit;
   End;
   Case A Mod 3 Of
    1:A:=A-1;
    2:A:=A+1;
   End;
   If A>O^.N-1 Then Exit;
   Pre:=A-1;
   Nxt:=A+1;
   If O^.Closed and Not HasBrk(O)and((A=0)or(A=O^.N-1))Then Begin
    A:=0;
    Pre:=O^.N-2;
    Nxt:=1;
   End;
   If(Pre<0)or(Nxt>O^.N-1)Then Exit;
   If(O^.Pts^[Pre].X=BRK)or(O^.Pts^[Nxt].X=BRK)Then Exit;
   VX:=O^.Pts^[A].X-O^.Pts^[Pre].X;
   VY:=O^.Pts^[A].Y-O^.Pts^[Pre].Y;
   LI:=Sqrt(VX*VX+VY*VY);
   DX:=O^.Pts^[Nxt].X-O^.Pts^[A].X;
   DY:=O^.Pts^[Nxt].Y-O^.Pts^[A].Y;
   LO:=Sqrt(DX*DX+DY*DY);
   If(LI<1)and(LO<1)Then Exit;
   If LI<1 Then Begin
    { poignee entrante repliee : on aligne sur la sortante }
    VX:=-DX; VY:=-DY; LI:=LO;
   End;
   If Op=4 Then Begin
    LO:=(LI+LO)/2;
    LI:=LO;
   End;
   O^.Pts^[Nxt].X:=O^.Pts^[A].X+Round(VX/Sqrt(VX*VX+VY*VY)*LO);
   O^.Pts^[Nxt].Y:=O^.Pts^[A].Y+Round(VY/Sqrt(VX*VX+VY*VY)*LO);
   If Op=4 Then Begin
    O^.Pts^[Pre].X:=O^.Pts^[A].X-Round(VX/Sqrt(VX*VX+VY*VY)*LI);
    O^.Pts^[Pre].Y:=O^.Pts^[A].Y-Round(VY/Sqrt(VX*VX+VY*VY)*LI);
   End;
   If O^.Closed and(A=0)Then Begin
    O^.Pts^[O^.N-1]:=O^.Pts^[0];
   End;
  End;
  6:Begin
   Case A Mod 3 Of
    1:A:=A-1;
    2:A:=A+1;
   End;
   If HasBrk(O)Then Begin
    EditMsg:='S'#130'parez d''abord la courbe compos'#130'e.';
    Exit;
   End;
   If O^.Closed Then Begin
    If(A=0)or(A=O^.N-1)Then Begin
     O^.Closed:=False;
     O^.FillKind:=FK_NONE;
     O^.FillCol:=-1;
     Exit;
    End;
    M:=O^.N;
    GetMem(P,M*SizeOf(TPt));
    J:=0;
    For I:=A To M-1 Do Begin P^[J]:=O^.Pts^[I]; Inc(J); End;
    For I:=1 To A Do Begin P^[J]:=O^.Pts^[I]; Inc(J); End;
    FreeMem(O^.Pts,O^.Cap*SizeOf(TPt));
    O^.Pts:=P;
    O^.Cap:=M;
    O^.N:=M;
    O^.Closed:=False;
    O^.FillKind:=FK_NONE;
    O^.FillCol:=-1;
    NodeIdx:=-1;
   End
    Else Begin
     If(A<=0)or(A>=O^.N-1)Then Exit;
     Pr:=O;
     Q:=NewObj(K_BEZIER,O^.N-A);
     CopyStyle(Q,O);
     For I:=A To O^.N-1 Do Q^.Pts^[I-A]:=O^.Pts^[I];
     Q^.Group:=O^.Group;
     Q^.Closed:=False;
     O^.N:=A+1;
     ListInsertAfter(Pr,Q);
     NodeIdx:=-1;
    End;
  End;
 End;
 Modified:=True;
End;

{ ------------------------------------------------------------------ }
{ Recherche et remplacement                                           }
{ ------------------------------------------------------------------ }

{ Selectionne les objets qui ressemblent au premier objet selectionne :
  Mode 0 meme remplissage, 1 meme contour, 2 meme type }
Procedure SelectSame(Mode:Integer);
Var Ref,P:PObj;
    Hit:Boolean;
    Cnt:Integer;
Begin
 EditMsg:='';
 Ref:=NIL;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel Then Begin Ref:=P; Break; End;
  P:=P^.Next;
 End;
 If Ref=NIL Then Begin
  EditMsg:='S'#130'lectionnez d''abord un objet de r'#130'f'#130'rence.';
  Exit;
 End;
 Cnt:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If ObjPickable(P)Then Begin
   Case Mode Of
    0:Hit:=(P^.FillCol=Ref^.FillCol)and(P^.FillKind=Ref^.FillKind);
    1:Hit:=(P^.OutCol=Ref^.OutCol)and(P^.OutW=Ref^.OutW);
   Else Hit:=P^.Kind=Ref^.Kind;
   End;
   If Hit Then Begin
    P^.Sel:=True;
    Inc(Cnt);
   End;
  End;
  P:=P^.Next;
 End;
 EditMsg:=IStr(Cnt)+' objet(s) s'#130'lectionn'#130'(s).';
End;

{ Remplace une couleur par une autre dans tout le dessin (remplissage ou
  contour) ; retourne le nombre d'objets modifies }
Function ReplaceColor(C1,C2:Integer;Fill,Outline:Boolean):Integer;
Var P:PObj;
    Cnt:Integer;
Begin
 Cnt:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If ObjPickable(P)Then Begin
   If Fill and(P^.FillCol=C1)and(P^.FillKind<>FK_NONE)Then Begin P^.FillCol:=C2; Inc(Cnt); End;
   If Fill and(P^.FillCol2=C1)and(P^.FillKind>=FK_GRADV)and(P^.FillKind<>FK_IMAGE)Then P^.FillCol2:=C2;
   If Outline and(P^.OutCol=C1)Then Begin P^.OutCol:=C2; Inc(Cnt); End;
  End;
  P:=P^.Next;
 End;
 ReplaceColor:=Cnt;
End;

{ Texte vectoriel -> courbes : un objet par caractere, groupes }
Procedure TextsToCurves;
Var Sl:TSelArr;
    N,K,I:Integer;
    O,G,Pr:PObj;
    T:String;
    Pen:Double;
Begin
 N:=CollectSel(Sl);
 For K:=0 To N-1 Do Begin
  O:=Sl[K];
  If Not IsVec(O)Then Continue;
  Inc(GroupSeq);
  Pr:=O;
  T:=Conv(O^.Txt);
  Pen:=0;
  For I:=1 To Length(T) Do Begin
   If MakeGlyph(O,T,I,Pen)Then Begin
    G:=NewObj(K_BEZIER,TmpGlyph^.N);
    Move(TmpGlyph^.Pts^,G^.Pts^,TmpGlyph^.N*SizeOf(TPt));
    G^.Closed:=True;
    G^.FillKind:=FK_SOLID;
    If O^.FillCol>=0 Then G^.FillCol:=O^.FillCol Else G^.FillCol:=O^.OutCol;
    If G^.FillCol<0 Then G^.FillCol:=0;
    G^.OutCol:=-1;
    G^.Group:=GroupSeq;
    G^.Layer:=O^.Layer;
    G^.Page:=O^.Page;
    G^.Sel:=True;
    ListInsertAfter(Pr,G);
    Pr:=G;
   End;
   Pen:=Pen+PenAfter(O,T,I);
  End;
  DeleteObj(O);
  Modified:=True;
 End;
End;

{ Texte sur un chemin : un texte vectoriel et une forme sont selectionnes }
Procedure TextOnPath;
Var Sl:TSelArr;
    N,I,K,J,Ti,Pi,Sl2,Nc:Integer;
    F:TFlat;
    Cl:Boolean;
    Cum:Array[0..3999] of Double;
    Tot,Pen,Adv,D,Tx,Ty,Cx,Cy,Sc,Lx,Ly,Fr:Double;
    T:String;
    Gl:PGlyph;
    G,Pr,Tobj:PObj;
Begin
 EditMsg:='';
 N:=CollectSel(Sl);
 Ti:=-1; Pi:=-1;
 For I:=0 To N-1 Do Begin
  If IsVec(Sl[I])and(Ti<0)Then Ti:=I Else If(Sl[I]^.Kind<>K_TEXT)and(Pi<0)Then Pi:=I;
 End;
 If(N<>2)or(Ti<0)or(Pi<0)Then Begin
  EditMsg:='S'#130'lectionnez un texte (police vectorielle) et un chemin.';
  Exit;
 End;
 Tobj:=Sl[Ti];
 FlatNew(F);
 FlatObj(Sl[Pi],F,16,Cl);
 Nc:=FlatEnd(F,0)+1;
 If Cl and(Nc>=2)and(Nc<3999)Then Begin
  F.P^[Nc]:=F.P^[0];
  Inc(Nc);
 End;
 If Nc<2 Then Begin FlatFree(F); EditMsg:='Chemin trop court.'; Exit; End;
 Cum[0]:=0;
 For I:=1 To Nc-1 Do
  Cum[I]:=Cum[I-1]+Sqrt(Sqr(1.0*F.P^[I].X-F.P^[I-1].X)+Sqr(1.0*F.P^[I].Y-F.P^[I-1].Y));
 Tot:=Cum[Nc-1];
 PushUndo;
 Sl2:=FontSlot(Tobj^.Font);
 Sc:=Tobj^.TextSize/TTFonts[Sl2].Upem;
 T:=Conv(Tobj^.Txt);
 Pen:=0;
 Inc(GroupSeq);
 Pr:=Tobj;
 For I:=1 To Length(T) Do Begin
  Adv:=AdvOf(Sl2,Ord(T[I]))*Sc;
  D:=Pen+Adv/2;
  If D>Tot Then Break;
  { segment contenant la distance D }
  J:=1;
  While(J<Nc-1)and(Cum[J]<D)Do Inc(J);
  Tx:=F.P^[J].X-F.P^[J-1].X;
  Ty:=F.P^[J].Y-F.P^[J-1].Y;
  Fr:=Sqrt(Tx*Tx+Ty*Ty);
  If Fr<0.001 Then Begin Pen:=Pen+Adv; Continue; End;
  Tx:=Tx/Fr; Ty:=Ty/Fr;
  If Cum[J]>Cum[J-1]Then Fr:=(D-Cum[J-1])/(Cum[J]-Cum[J-1]) Else Fr:=0;
  Cx:=F.P^[J-1].X+(F.P^[J].X-F.P^[J-1].X)*Fr;
  Cy:=F.P^[J-1].Y+(F.P^[J].Y-F.P^[J-1].Y)*Fr;
  Gl:=GlyphOf(Sl2,Ord(T[I]));
  If(Gl<>NIL)and(Gl^.N>=4)Then Begin
   G:=NewObj(K_BEZIER,Gl^.N);
   For K:=0 To Gl^.N-1 Do
    If Gl^.Pts^[K].X=BRK Then Begin
     G^.Pts^[K].X:=BRK; G^.Pts^[K].Y:=0;
    End
     Else Begin
      Lx:=(Gl^.Pts^[K].X-AdvOf(Sl2,Ord(T[I]))/2)*Sc;
      Ly:=Gl^.Pts^[K].Y*Sc;
      G^.Pts^[K].X:=Round(Cx+Tx*Lx+Ty*Ly);
      G^.Pts^[K].Y:=Round(Cy+Ty*Lx-Tx*Ly);
     End;
   G^.Closed:=True;
   G^.FillKind:=FK_SOLID;
   If Tobj^.FillCol>=0 Then G^.FillCol:=Tobj^.FillCol Else G^.FillCol:=Tobj^.OutCol;
   If G^.FillCol<0 Then G^.FillCol:=0;
   G^.OutCol:=-1;
   G^.Group:=GroupSeq;
   G^.Layer:=Tobj^.Layer;
   G^.Page:=Tobj^.Page;
   ListInsertAfter(Pr,G);
   Pr:=G;
  End;
  Pen:=Pen+Adv;
 End;
 DeleteObj(Tobj);
 FlatFree(F);
 Modified:=True;
End;

{$ELSE}
Procedure TextsToCurves;
Begin
End;
Procedure TextOnPath;
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure BoolSel(Op:Integer);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure KnifeSel;
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure ContourSel(Steps:Integer;Dist:LongInt);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure WarpSel(Mode,Pct:Integer);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure CombineSel;
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure BreakApartSel;
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure RotateSel(Deg:Double);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure SkewSel(HDeg,VDeg:Double);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure AffineSel(A,B,C,D:Double);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure BlendSel(Steps:Integer;Rot:Double);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure DimensionSel(Vertical:Boolean);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure ConnectSel;
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure NodeOp(Op:Integer);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Procedure SelectSame(Mode:Integer);
Begin
 EditMsg:='Non disponible dans cette version.';
End;
Function ReplaceColor(C1,C2:Integer;Fill,Outline:Boolean):Integer;
Begin
 ReplaceColor:=0;
End;
{$ENDIF}

{ ------------------------------------------------------------------ }
{ Formes regulieres, courbes                                         }
{ ------------------------------------------------------------------ }

Function MakeRegular(CX,CY,RX,RY:LongInt;Sides:Integer;Star:Boolean):PObj;
Var O:PObj;
    N,I:Integer;
    A,F:Real;
Begin
 If Sides<3 Then Sides:=3;
 If Star Then N:=Sides*2 Else N:=Sides;
 O:=NewObj(K_POLY,N);
 O^.Closed:=True;
 For I:=0 To N-1 Do Begin
  A:=-Pi/2+I*2*Pi/N;
  F:=1;
  If Star and Odd(I) Then F:=0.42;
  O^.Pts^[I].X:=CX+Round(RX*F*Cos(A));
  O^.Pts^[I].Y:=CY+Round(RY*F*Sin(A));
 End;
 MakeRegular:=O;
End;

{ Convertit une suite d'ancres en courbe de Bezier (Catmull-Rom) }
Function MakeSmoothCurve(Var P:Array of TPt;M:Integer):PObj;
Var O:PObj;
    I,A,B:Integer;
    P0,P1,P2,P3:TPt;
Begin
 If M<3 Then Begin
  O:=NewObj(K_POLYLINE,M);
  For I:=0 To M-1 Do O^.Pts^[I]:=P[I];
  MakeSmoothCurve:=O;
  Exit;
 End;
 O:=NewObj(K_BEZIER,3*(M-1)+1);
 O^.Pts^[0]:=P[0];
 For I:=0 To M-2 Do Begin
  A:=I-1; If A<0 Then A:=0;
  B:=I+2; If B>M-1 Then B:=M-1;
  P0:=P[A]; P1:=P[I]; P2:=P[I+1]; P3:=P[B];
  O^.Pts^[3*I+1].X:=P1.X+(P2.X-P0.X) Div 6;
  O^.Pts^[3*I+1].Y:=P1.Y+(P2.Y-P0.Y) Div 6;
  O^.Pts^[3*I+2].X:=P2.X-(P3.X-P1.X) Div 6;
  O^.Pts^[3*I+2].Y:=P2.Y-(P3.Y-P1.Y) Div 6;
  O^.Pts^[3*I+3]:=P2;
 End;
 MakeSmoothCurve:=O;
End;

Procedure InitTrig;
Var I:Integer;
    A:Real;
Begin
 For I:=0 To 47 Do Begin
  A:=I*2*Pi/48;
  ECos[I]:=Round(Cos(A)*1000);
  ESin[I]:=Round(Sin(A)*1000);
 End;
End;

Procedure ResetDefaults;
Begin
 DefOut:=0;
 DefFill:=-1;
 DefFill2:=15;
 DefOutW:=1;
 DefLineStyle:=0;
 DefFillKind:=FK_SOLID;
 DefPattern:=1;
 DefTextSize:=140;
 PolySides:=5;
 If FontReady(1)Then DefFont:=1 Else DefFont:=0;
End;

{ Calques, pages et reperes : etat initial d'un document }
Procedure ResetLayers;
Var I:Integer;
Begin
 For I:=1 To LAYER_N Do Begin
  LayerVis[I]:=True;
  LayerLock[I]:=False;
  LayerPrn[I]:=True;
  LayerName[I]:='Calque '+IStr(I);
 End;
 ActLayer:=1;
 CurPage:=1;
 PageCnt:=1;
 EditMaster:=False;
 GuideN:=0;
 NodeObj:=-1;
 NodeIdx:=-1;
End;

Procedure NewDocument;
Begin
 ClearDoc;
 ClearList(UndoList,UndoCnt);
 ClearList(RedoList,RedoCnt);
 ImgFreeAll;
 PageW:=2100;
 PageH:=2970;
 GridSize:=50;
 DocName:='';
 Modified:=False;
 GroupSeq:=0;
 ResetLayers;
End;

{ ------------------------------------------------------------------ }
{ Fichiers : CDR (RIFF), WPG (lecture), SVG (ecriture)              }
{ ------------------------------------------------------------------ }

Var
 FF:File;
 IOBad:Boolean;
 ChunkPos:Array[0..7] of LongInt;
 ChunkSP:Integer;

Procedure WrB(B:Byte);
Begin
 {$I-}BlockWrite(FF,B,1);{$I+}
 If IOResult<>0 Then IOBad:=True;
End;

Procedure WrW(W:Word);
Begin
 WrB(W And $FF);
 WrB(W Shr 8);
End;

Procedure WrL(L:LongInt);
Begin
 WrW(Word(L And $FFFF));
 WrW(Word((L Shr 16) And $FFFF));
End;

Procedure WrID(Const S:String);
Var I:Integer;
Begin
 For I:=1 To 4 Do WrB(Ord(S[I]));
End;

Procedure BeginChunk(Const Id,ListType:String);
Begin
 WrID(Id);
 ChunkPos[ChunkSP]:=FilePos(FF);
 Inc(ChunkSP);
 WrL(0);
 If ListType<>'' Then WrID(ListType);
End;

Procedure EndChunk;
Var Start,Stop,Size:LongInt;
Begin
 Dec(ChunkSP);
 Start:=ChunkPos[ChunkSP];
 Stop:=FilePos(FF);
 Size:=Stop-Start-4;
 If Odd(Size)Then Begin
  WrB(0);
  Stop:=Stop+1;
 End;
 {$I-}
 Seek(FF,Start);
 {$I+}
 WrL(Size);
 {$I-}
 Seek(FF,Stop);
 {$I+}
 If IOResult<>0 Then IOBad:=True;
End;

Function RdB:Byte;
Var B:Byte;
Begin
 B:=0;
 If Eof(FF)Then IOBad:=True
  Else Begin
   {$I-}BlockRead(FF,B,1);{$I+}
   If IOResult<>0 Then IOBad:=True;
  End;
 RdB:=B;
End;

Function RdW:Word;
Var L:Word;
Begin
 L:=RdB;
 RdW:=L Or (Word(RdB) Shl 8);
End;

Function RdL:LongInt;
Var L:LongInt;
Begin
 L:=RdW;
 RdL:=L Or (LongInt(RdW) Shl 16);
End;

Function RdID:String;
Var S:String;
    I:Integer;
Begin
 S:='';
 For I:=1 To 4 Do S:=S+Chr(RdB);
 RdID:=S;
End;

{ Ecrit un bloc d'octets dans le fichier en cours }
Procedure WrBlock(Var Buf;Len:LongInt);
Begin
 {$I-}BlockWrite(FF,Buf,Len);{$I+}
 If IOResult<>0 Then IOBad:=True;
End;

Function SaveCDR(Const Name:String):Boolean;
Var I,K:LongInt;
    O:PObj;
    Fl:Byte;
Begin
 SaveCDR:=False;
 IOBad:=False;
 ChunkSP:=0;
 Assign(FF,Name);
 {$I-}Rewrite(FF,1);{$I+}
 If IOResult<>0 Then Exit;
 BeginChunk('RIFF','CDR4');
 BeginChunk('vrsn','');
 WrW(CDR_VERSION);
 EndChunk;
 BeginChunk('DOCI','');
 WrL(PageW);
 WrL(PageH);
 WrL(GridSize);
 WrW(GroupSeq);
 EndChunk;
 BeginChunk('EXTR','');
 WrW(PageCnt);
 WrW(CurPage);
 WrW(ActLayer);
 For I:=1 To LAYER_N Do Begin
  Fl:=0;
  If LayerVis[I] Then Fl:=Fl Or 1;
  If LayerLock[I] Then Fl:=Fl Or 2;
  If LayerPrn[I] Then Fl:=Fl Or 4;
  WrB(Fl);
  WrB(Length(LayerName[I]));
  For K:=1 To Length(LayerName[I]) Do WrB(Ord(LayerName[I][K]));
 End;
 WrW(GuideN);
 For I:=0 To GuideN-1 Do Begin
  If GuideHor[I] Then WrB(1) Else WrB(0);
  WrL(GuidePos[I]);
 End;
 EndChunk;
 If PalUsed>PAL_COUNT Then Begin
  BeginChunk('PALT','');
  WrW(PalUsed-PAL_COUNT);
  For I:=PAL_COUNT To PalUsed-1 Do Begin
   WrB(PalR[I]);
   WrB(PalG[I]);
   WrB(PalB[I]);
  End;
  EndChunk;
 End;
 If ImgCount>0 Then Begin
  BeginChunk('LIST','imgs');
  For I:=1 To ImgCount Do Begin
   BeginChunk('img ','');
   WrW(Imgs[I]^.W);
   WrW(Imgs[I]^.H);
   If Imgs[I]^.Alpha Then WrB(1) Else WrB(0);
   WrBlock(Imgs[I]^.Pix^,LongInt(Imgs[I]^.W)*Imgs[I]^.H*3);
   If Imgs[I]^.Alpha Then WrBlock(Imgs[I]^.A^,LongInt(Imgs[I]^.W)*Imgs[I]^.H);
   EndChunk;
  End;
  EndChunk;
 End;
 BeginChunk('LIST','objs');
 For I:=0 To ObjCount-1 Do Begin
  O:=ObjAt(I);
  BeginChunk('obj ','');
  WrB(O^.Kind);
  Fl:=0;
  If O^.Closed Then Fl:=Fl Or 1;
  If O^.Shadow Then Fl:=Fl Or 2;
  If O^.Extrude Then Fl:=Fl Or 4;
  WrB(Fl);
  WrW(O^.Group);
  WrW(O^.OutCol+1);
  WrW(O^.FillCol+1);
  WrW(O^.FillCol2+1);
  WrB(O^.FillKind);
  WrB(O^.Pattern);
  WrB(O^.LineStyle);
  WrL(O^.OutW);
  WrL(O^.TextSize);
  WrW(O^.N);
  For K:=0 To O^.N-1 Do Begin
   WrL(O^.Pts^[K].X);
   WrL(O^.Pts^[K].Y);
  End;
  WrB(Length(O^.Txt));
  For K:=1 To Length(O^.Txt) Do WrB(Ord(O^.Txt[K]));
  WrB(Byte(O^.GradX));
  WrB(Byte(O^.GradY));
  WrW(O^.Img);
  WrW(O^.TileW);
  WrW(O^.TileH);
  WrB(O^.Layer);
  WrB(O^.Page);
  WrB(O^.Font);
  WrW(Word(O^.GradAng));
  EndChunk;
 End;
 EndChunk;
 EndChunk;
 {$I-}Close(FF);{$I+}
 If IOResult<>0 Then IOBad:=True;
 SaveCDR:=Not IOBad;
End;

Function LoadCDR9(Const Name:String):Boolean;Forward;

Function LoadCDR(Const Name:String):Boolean;
Var Id,Form:String;
    Size,Pos,Data,Total:LongInt;
    O:PObj;
    I,K,N:Integer;
    Kind,Fl:Byte;
    Old:Byte;
    Tmp:TObj;
    L:Byte;
    Own:Boolean;
    Bw,Bh:Word;
    Ba:Boolean;
Begin
 LoadCDR:=False;
 IOBad:=False;
 Old:=FileMode;
 FileMode:=0;
 Assign(FF,Name);
 {$I-}Reset(FF,1);{$I+}
 FileMode:=Old;
 If IOResult<>0 Then Exit;
 Total:=FileSize(FF);
 Id:=RdID;
 Size:=RdL;
 Form:=RdID;
 Form:=UpStr(Form);
 If Id='KWAJ' Then Begin
  Close(FF);
  LoadCDR:=LoadCDR9(Name);
  Exit;
 End;
 If(Id<>'RIFF')or((Copy(Form,1,3)<>'CDR')and(Copy(Form,1,3)<>'CDT'))or IOBad Then Begin
  Close(FF);
  Exit;
 End;
 { le format du clone est un 'CDR4' dont le premier chunk est 'DOCI' }
 If Form<>'CDR4' Then Own:=False
  Else Begin
   {$I-}Seek(FF,22);{$I+}
   Own:=(IOResult=0)and(RdID='DOCI');
  End;
 If Not Own Then Begin
  Close(FF);
  LoadCDR:=LoadCDR9(Name);
  Exit;
 End;
 NewDocument;
 Pos:=12;
 While(Pos+8<=Total)and Not IOBad Do Begin
  {$I-}Seek(FF,Pos);{$I+}
  If IOResult<>0 Then Break;
  Id:=RdID;
  Size:=RdL;
  Data:=Pos+8;
  If(Size<0)or(Data+Size>Total+1)Then Break;
  If Id='LIST' Then Pos:=Data+4
  Else Begin
   If Id='DOCI' Then Begin
    PageW:=RdL;
    PageH:=RdL;
    GridSize:=RdL;
    GroupSeq:=RdW;
    If PageW<100 Then PageW:=2100;
    If PageH<100 Then PageH:=2970;
    If GridSize<1 Then GridSize:=50;
   End
    Else
   If Id='EXTR' Then Begin
    PageCnt:=Clamp(RdW,1,PAGE_MAX);
    CurPage:=Clamp(RdW,1,PageCnt);
    ActLayer:=Clamp(RdW,1,LAYER_N);
    For K:=1 To LAYER_N Do Begin
     Fl:=RdB;
     LayerVis[K]:=(Fl And 1)<>0;
     LayerLock[K]:=(Fl And 2)<>0;
     LayerPrn[K]:=(Fl And 4)<>0;
     L:=RdB;
     LayerName[K]:='';
     For N:=1 To L Do Begin
      If N<=16 Then LayerName[K]:=LayerName[K]+Chr(RdB) Else RdB;
     End;
    End;
    GuideN:=Clamp(RdW,0,GUIDE_MAX);
    For K:=0 To GuideN-1 Do Begin
     GuideHor[K]:=RdB<>0;
     GuidePos[K]:=RdL;
    End;
   End
    Else
   If Id='PALT' Then Begin
    N:=RdW;
    For K:=0 To N-1 Do Begin
     If PAL_COUNT+K<256 Then Begin
      PalR[PAL_COUNT+K]:=RdB;
      PalG[PAL_COUNT+K]:=RdB;
      PalB[PAL_COUNT+K]:=RdB;
     End;
    End;
    If PAL_COUNT+N>PalUsed Then PalUsed:=Min(256,PAL_COUNT+N);
    PalDirty:=True;
   End
    Else
   If Id='img ' Then Begin
    Bw:=RdW;
    Bh:=RdW;
    If RdB<>0 Then Ba:=True Else Ba:=False;
    K:=ImgNew(Bw,Bh,Ba);
    If K>0 Then Begin
     ImgPalSetup;
     {$I-}BlockRead(FF,Imgs[K]^.Pix^,LongInt(Bw)*Bh*3);{$I+}
     If Ba Then Begin {$I-}BlockRead(FF,Imgs[K]^.A^,LongInt(Bw)*Bh);{$I+} End;
     If IOResult<>0 Then IOBad:=True;
     ImgAverage(K);
    End;
   End
    Else
   If Id='obj ' Then Begin
    Kind:=RdB;
    Fl:=RdB;
    FillChar(Tmp,SizeOf(Tmp),0);
    Tmp.Kind:=Kind;
    Tmp.Layer:=1;
    Tmp.Page:=1;
    Tmp.Closed:=(Fl And 1)<>0;
    Tmp.Shadow:=(Fl And 2)<>0;
    Tmp.Extrude:=(Fl And 4)<>0;
    Tmp.Group:=RdW;
    Tmp.OutCol:=Integer(RdW)-1;
    Tmp.FillCol:=Integer(RdW)-1;
    Tmp.FillCol2:=Integer(RdW)-1;
    Tmp.FillKind:=RdB;
    Tmp.Pattern:=RdB;
    Tmp.LineStyle:=RdB;
    Tmp.OutW:=RdL;
    Tmp.TextSize:=RdL;
    N:=RdW;
    If(Kind>=1)and(Kind<=8)and(N>=1)and(N<=7999)and(N*8<=Size)And Not IOBad Then Begin
     O:=NewObj(Kind,N);
     Tmp.N:=O^.N;
     Tmp.Cap:=O^.Cap;
     Tmp.Pts:=O^.Pts;
     O^:=Tmp;
     For K:=0 To N-1 Do Begin
      O^.Pts^[K].X:=RdL;
      O^.Pts^[K].Y:=RdL;
     End;
     L:=RdB;
     If L>60 Then L:=60;
     O^.Txt:='';
     For K:=1 To L Do O^.Txt:=O^.Txt+Chr(RdB);
     If FilePos(FF)+2<=Data+Size Then Begin
      O^.GradX:=ShortInt(RdB);
      O^.GradY:=ShortInt(RdB);
     End;
     If FilePos(FF)+6<=Data+Size Then Begin
      O^.Img:=Integer(RdW);
      O^.TileW:=Integer(RdW);
      O^.TileH:=Integer(RdW);
     End;
     If FilePos(FF)+2<=Data+Size Then Begin
      O^.Layer:=RdB;
      O^.Page:=RdB;
     End;
     If FilePos(FF)+1<=Data+Size Then O^.Font:=RdB;
     If FilePos(FF)+2<=Data+Size Then O^.GradAng:=SmallInt(RdW);
     If(O^.Layer<1)or(O^.Layer>LAYER_N)Then O^.Layer:=1;
     If(O^.Img<0)or(O^.Img>ImgCount)Then O^.Img:=0;
     If Not AddObj(O)Then Break;
    End;
   End;
   Pos:=Data+Size+(Size And 1);
  End;
 End;
 Close(FF);
 Modified:=False;
 I:=0;
 LoadCDR:=Not IOBad;
End;

{ ---------------------------- SVG ---------------------------------- }

Function XmlEsc(Const S:String):String;
Var R:String;
    I:Integer;
Begin
 R:='';
 For I:=1 To Length(S) Do
  Case S[I] Of
   '&':R:=R+'&amp;';
   '<':R:=R+'&lt;';
   '>':R:=R+'&gt;';
   '"':R:=R+'&quot;';
  Else R:=R+S[I];
  End;
 XmlEsc:=R;
End;

Function FN2s(V:Double):String;
Var S:String;
Begin
 Str(V:0:3,S);
 FN2s:=S;
End;

Function SaveSVG(Const Name:String):Boolean;
Var T:Text;
    I,K:LongInt;
    O:PObj;
    S,Fill,Stroke:String;
    X1,Y1,X2,Y2:LongInt;
    Pass:Integer;
    DX:LongInt;
    GradN:Integer;
 Function PointsStr:String;
 Var R:String;
     J:LongInt;
 Begin
  R:='';
  For J:=0 To O^.N-1 Do Begin
   R:=R+IStr(O^.Pts^[J].X+DX)+','+IStr(O^.Pts^[J].Y+DX);
   If J<O^.N-1 Then R:=R+' ';
  End;
  PointsStr:=R;
 End;
Begin
 SaveSVG:=False;
 Assign(T,Name);
 {$I-}Rewrite(T);{$I+}
 If IOResult<>0 Then Exit;
 GradN:=0;
 WriteLn(T,'<?xml version="1.0" encoding="UTF-8"?>');
 WriteLn(T,'<svg xmlns="http://www.w3.org/2000/svg" width="',PageW Div 10,'mm" height="',
         PageH Div 10,'mm" viewBox="0 0 ',PageW,' ',PageH,'">');
 WriteLn(T,' <title>',XmlEsc(BaseOf(DocName)),'</title>');
 WriteLn(T,' <rect x="0" y="0" width="',PageW,'" height="',PageH,'" fill="#FFFFFF"/>');
 For I:=0 To ObjCount-1 Do Begin
  O:=ObjAt(I);
  For Pass:=0 To 1 Do Begin
   If(Pass=0)and Not O^.Shadow Then Continue;
   If Pass=0 Then DX:=60 Else DX:=0;
   If Pass=0 Then Begin
    Fill:='fill="#555555"';
    Stroke:='stroke="none"';
   End
    Else
   Begin
    Fill:='fill="none"';
    If(O^.FillKind=FK_SOLID)or(O^.FillKind=FK_IMAGE)Then Begin
     If O^.FillCol>=0 Then Fill:='fill="'+ColorHex(O^.FillCol)+'"';
    End
     Else
    If(O^.FillKind=FK_RADIAL)or(O^.FillKind=FK_CONIC)or(O^.FillKind=FK_SQUARE)Then Begin
     If O^.FillCol>=0 Then Begin
      Inc(GradN);
      WriteLn(T,' <defs><radialGradient id="g',GradN,'" cx="',50+O^.GradX,'%" cy="',50-O^.GradY,
              '%" r="70%"><stop offset="0" stop-color="',ColorHex(O^.FillCol),
              '"/><stop offset="1" stop-color="',ColorHex(O^.FillCol2),'"/></radialGradient></defs>');
      Fill:='fill="url(#g'+IStr(GradN)+')"';
     End;
    End
     Else
    If(O^.FillKind=FK_GRADV)or(O^.FillKind=FK_GRADH)Then Begin
     If O^.FillCol>=0 Then Begin
      Inc(GradN);
      Write(T,' <defs><linearGradient id="g',GradN,'" x1="0" y1="0" x2="');
      If O^.GradAng<>0 Then Begin
       Write(T,FN2s(0.5-0.5*Cos((O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180)),'" y1="',
             FN2s(0.5+0.5*Sin((O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180)),'" x2="',
             FN2s(0.5+0.5*Cos((O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180)),'" y2="',
             FN2s(0.5-0.5*Sin((O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180)),'"');
      End
       Else
      If O^.FillKind=FK_GRADV Then Write(T,'0" y2="1"') Else Write(T,'1" y2="0"');
      WriteLn(T,'><stop offset="0" stop-color="',ColorHex(O^.FillCol),
              '"/><stop offset="1" stop-color="',ColorHex(O^.FillCol2),'"/></linearGradient></defs>');
      Fill:='fill="url(#g'+IStr(GradN)+')"';
     End;
    End
     Else
    If O^.FillKind=FK_PATTERN Then Begin
     If O^.FillCol>=0 Then Fill:='fill="'+ColorHex(O^.FillCol)+'" fill-opacity="0.5"';
    End;
    If(O^.Kind=K_TEXT)Then Begin
     If O^.FillCol>=0 Then Fill:='fill="'+ColorHex(O^.FillCol)+'"'
                      Else Fill:='fill="'+ColorHex(O^.OutCol)+'"';
     Stroke:='stroke="none"';
    End
     Else
    If O^.OutCol>=0 Then Begin
     Stroke:='stroke="'+ColorHex(O^.OutCol)+'" stroke-width="'+IStr(Max(1,O^.OutW))+'"';
     If O^.LineStyle=1 Then Stroke:=Stroke+' stroke-dasharray="10 10"';
     If O^.LineStyle=2 Then Stroke:=Stroke+' stroke-dasharray="40 20"';
    End
     Else
    Stroke:='stroke="none"';
   End;
   If(O^.Kind=K_LINE)or(O^.Kind=K_POLYLINE)Then Fill:='fill="none"';
   If(O^.Kind=K_BEZIER)and Not O^.Closed Then Fill:='fill="none"';
   Case O^.Kind Of
    K_LINE:WriteLn(T,' <line x1="',O^.Pts^[0].X+DX,'" y1="',O^.Pts^[0].Y+DX,'" x2="',
                   O^.Pts^[1].X+DX,'" y2="',O^.Pts^[1].Y+DX,'" ',Stroke,'/>');
    K_RECT,K_BITMAP:Begin
     ObjBBox(O,X1,Y1,X2,Y2);
     WriteLn(T,' <rect x="',X1+DX,'" y="',Y1+DX,'" width="',X2-X1,'" height="',Y2-Y1,'" ',
             Fill,' ',Stroke,'/>');
    End;
    K_ELLIPSE:Begin
     ObjBBox(O,X1,Y1,X2,Y2);
     WriteLn(T,' <ellipse cx="',(X1+X2) Div 2+DX,'" cy="',(Y1+Y2) Div 2+DX,'" rx="',(X2-X1) Div 2,
             '" ry="',(Y2-Y1) Div 2,'" ',Fill,' ',Stroke,'/>');
    End;
    K_POLY,K_POLYLINE:Begin
     If O^.Kind=K_POLY Then Write(T,' <polygon points="') Else Write(T,' <polyline points="');
     For K:=0 To O^.N-1 Do Begin
      Write(T,O^.Pts^[K].X+DX,',',O^.Pts^[K].Y+DX);
      If K<O^.N-1 Then Write(T,' ');
     End;
     WriteLn(T,'" ',Fill,' ',Stroke,'/>');
    End;
    K_BEZIER:Begin
     If HasBrk(O)Then Fill:=Fill+' fill-rule="evenodd"';
     Write(T,' <path d="M',O^.Pts^[0].X+DX,' ',O^.Pts^[0].Y+DX);
     K:=1;
     While K+2<O^.N Do Begin
      If O^.Pts^[K].X=BRK Then Begin
       If O^.Closed Then Write(T,' Z');
       Write(T,' M',O^.Pts^[K+2].X+DX,' ',O^.Pts^[K+2].Y+DX);
      End
       Else
      Write(T,' C',O^.Pts^[K].X+DX,' ',O^.Pts^[K].Y+DX,' ',
            O^.Pts^[K+1].X+DX,' ',O^.Pts^[K+1].Y+DX,' ',
            O^.Pts^[K+2].X+DX,' ',O^.Pts^[K+2].Y+DX);
      Inc(K,3);
     End;
     If O^.Closed Then Write(T,' Z');
     WriteLn(T,'" ',Fill,' ',Stroke,'/>');
    End;
    K_TEXT:Begin
     If IsVec(O)Then Begin
      Case O^.Font And 3 Of
       1:Write(T,' <text font-family="Arial, sans-serif"');
       2:Write(T,' <text font-family="Times New Roman, serif"');
      Else Write(T,' <text font-family="Courier New, monospace"');
      End;
      If(O^.Font And 16)<>0 Then Write(T,' font-weight="bold"');
      If(O^.Font And 32)<>0 Then Write(T,' font-style="italic"');
      WriteLn(T,' x="',O^.Pts^[0].X+DX,'" y="',O^.Pts^[0].Y+TextBase(O)+DX,
              '" font-size="',O^.TextSize,'" ',Fill,'>',XmlEsc(O^.Txt),'</text>');
     End
      Else
     WriteLn(T,' <text x="',O^.Pts^[0].X+DX,'" y="',O^.Pts^[0].Y+O^.TextSize-O^.TextSize Div 8+DX,
             '" font-family="monospace" font-size="',O^.TextSize,'" ',Fill,'>',XmlEsc(O^.Txt),'</text>');
    End;
   End;
  End;
 End;
 WriteLn(T,'</svg>');
 {$I-}Close(T);{$I+}
 SaveSVG:=IOResult=0;
End;

{ ---------------------------- WPG ---------------------------------- }

Function LoadWPG(Const Name:String;AppendToDoc:Boolean):Boolean;
Var
 Map:Array[0..255] of Integer;
 Old:Byte;
 Total,Pos,Data,Len,StartPos:LongInt;
 T,B:Byte;
 W:Word;
 I,K,Cnt,Step,Kept,Pass:LongInt;
 CurFillT,CurLineT:Byte;
 CurFill,CurLine:Integer;
 CurW:LongInt;
 X1,Y1,X2,Y2,BW,BH,TW,TH,OX,OY,RX1,RY1,RX2,RY2,TX,TY:LongInt;
 Sc:Real;
 First,Any:Boolean;
 O:PObj;

 Function SW:LongInt;
 Begin
  SW:=SmallInt(RdW);
 End;

 { Etendue (passe 1) }
 Procedure Upd(X,Y:LongInt);
 Begin
  If First Then Begin
   X1:=X; X2:=X; Y1:=Y; Y2:=Y;
   First:=False;
  End
   Else Begin
    If X<X1 Then X1:=X;
    If X>X2 Then X2:=X;
    If Y<Y1 Then Y1:=Y;
    If Y>Y2 Then Y2:=Y;
   End;
 End;

 Function MapX(X:LongInt):LongInt;
 Begin
  MapX:=OX+Round((X-X1)*Sc);
 End;

 Function MapY(Y:LongInt):LongInt;
 Begin
  MapY:=OY+Round((Y2-Y)*Sc);
 End;

 { Cree l'objet avec les attributs courants (passe 2) }
 Function Make(Kind:Byte;N:Integer;Closed:Boolean):PObj;
 Var Q:PObj;
 Begin
  Q:=NewObj(Kind,N);
  Q^.Closed:=Closed;
  If CurLineT=0 Then Q^.OutCol:=-1 Else Q^.OutCol:=Map[CurLine And 255];
  Q^.OutW:=Max(1,Round(CurW*Sc));
  If(Kind=K_LINE)or(Kind=K_POLYLINE)Then Begin
   Q^.FillKind:=FK_NONE;
   Q^.FillCol:=-1;
  End
   Else
  If CurFillT=0 Then Begin
   Q^.FillKind:=FK_NONE;
   Q^.FillCol:=-1;
  End
   Else Begin
    Q^.FillKind:=FK_SOLID;
    Q^.FillCol:=Map[CurFill And 255];
    If CurFillT>1 Then Begin
     Q^.FillKind:=FK_PATTERN;
     Q^.Pattern:=(CurFillT-2) Mod 8+1;
     Q^.FillCol2:=-1;
    End;
   End;
  Make:=Q;
 End;

 { Lit tous les enregistrements ; Pass=1 : etendue, Pass=2 : creation }
 Procedure Scan;
 Var I,K:LongInt;
 Begin
  Pos:=StartPos;
  For I:=0 To 255 Do Map[I]:=I And 15;
  CurFillT:=1; CurLineT:=1; CurFill:=0; CurLine:=0; CurW:=1;
  While(Pos+2<=Total)and Not IOBad Do Begin
   {$I-}Seek(FF,Pos);{$I+}
   T:=RdB;
   B:=RdB;
   Len:=B;
   If B=$FF Then Begin
    W:=RdW;
    If W>=$8000 Then Len:=(LongInt(W And $7FFF) Shl 16) Or RdW
                Else Len:=W;
   End;
   Data:=FilePos(FF);
   If(Len<0)or(Data+Len>Total)Then Break;
   Case T Of
    0:Break;
    1:Begin
     CurFillT:=RdB;
     CurFill:=RdB;
    End;
    2:Begin
     CurLineT:=RdB;
     CurLine:=RdB;
     CurW:=RdW;
    End;
    5:Begin
     RX1:=SW; RY1:=SW; RX2:=SW; RY2:=SW;
     If Pass=1 Then Begin
      Upd(RX1,RY1);
      Upd(RX2,RY2);
     End
      Else Begin
       O:=Make(K_LINE,2,False);
       O^.Pts^[0].X:=MapX(RX1); O^.Pts^[0].Y:=MapY(RY1);
       O^.Pts^[1].X:=MapX(RX2); O^.Pts^[1].Y:=MapY(RY2);
       AddObj(O);
      End;
    End;
    6,8:Begin
     Cnt:=RdW;
     If Cnt*4>Len Then Cnt:=Len Div 4-1;
     If Cnt>=2 Then Begin
      If Pass=1 Then Begin
       For K:=0 To Cnt-1 Do Begin
        TX:=SW;
        TY:=SW;
        Upd(TX,TY);
       End;
      End
       Else Begin
        { au plus 7900 noeuds par objet }
        Step:=1;
        While((Cnt-1) Div Step+2)>7900 Do Inc(Step);
        Kept:=(Cnt-1) Div Step+1;
        If(Cnt-1) Mod Step<>0 Then Inc(Kept);
        O:=Make(K_POLYLINE,Kept,T=8);
        If T=8 Then O^.Kind:=K_POLY;
        Kept:=0;
        For K:=0 To Cnt-1 Do Begin
         TX:=SW;
         TY:=SW;
         If((K Mod Step)=0)or(K=Cnt-1)Then Begin
          O^.Pts^[Kept].X:=MapX(TX);
          O^.Pts^[Kept].Y:=MapY(TY);
          Inc(Kept);
         End;
        End;
        AddObj(O);
       End;
     End;
    End;
    7:Begin
     RX1:=SW; RY1:=SW; RX2:=SW; RY2:=SW;
     If Pass=1 Then Begin
      Upd(RX1,RY1);
      Upd(RX1+RX2,RY1+RY2);
     End
      Else Begin
       O:=Make(K_RECT,2,True);
       O^.Pts^[0].X:=MapX(RX1); O^.Pts^[0].Y:=MapY(RY1);
       O^.Pts^[1].X:=MapX(RX1+RX2); O^.Pts^[1].Y:=MapY(RY1+RY2);
       ObjNormalize2(O);
       AddObj(O);
      End;
    End;
    9:Begin
     RX1:=SW; RY1:=SW; RX2:=SW; RY2:=SW;
     If Pass=1 Then Begin
      Upd(RX1-RX2,RY1-RY2);
      Upd(RX1+RX2,RY1+RY2);
     End
      Else Begin
       O:=Make(K_ELLIPSE,2,True);
       O^.Pts^[0].X:=MapX(RX1-RX2); O^.Pts^[0].Y:=MapY(RY1-RY2);
       O^.Pts^[1].X:=MapX(RX1+RX2); O^.Pts^[1].Y:=MapY(RY1+RY2);
       ObjNormalize2(O);
       AddObj(O);
      End;
    End;
    14:Begin
     RX1:=RdW;
     Cnt:=RdW;
     For K:=0 To Cnt-1 Do Begin
      TW:=RdB; TH:=RdB; BW:=RdB;
      If(RX1+K>=0)and(RX1+K<=255)Then Map[RX1+K]:=NearestColor(TW,TH,BW);
     End;
    End;
   End;
   Pos:=Data+Len;
  End;
 End;

Begin
 LoadWPG:=False;
 IOBad:=False;
 Old:=FileMode;
 FileMode:=0;
 Assign(FF,Name);
 {$I-}Reset(FF,1);{$I+}
 FileMode:=Old;
 If IOResult<>0 Then Exit;
 Total:=FileSize(FF);
 If(RdB<>$FF)or(RdB<>Ord('W'))or(RdB<>Ord('P'))or(RdB<>Ord('C'))Then Begin
  Close(FF);
  Exit;
 End;
 StartPos:=RdL;
 If(StartPos<16)or(StartPos>=Total)Then StartPos:=16;
 First:=True;
 X1:=0; Y1:=0; X2:=0; Y2:=0;
 Pass:=1;
 Scan;
 If First Then Begin
  Close(FF);
  Exit;
 End;
 BW:=X2-X1;
 BH:=Y2-Y1;
 If BW<1 Then BW:=1;
 If BH<1 Then BH:=1;
 If Not AppendToDoc Then Begin
  NewDocument;
  If BW>BH Then Begin
   PageW:=2970;
   PageH:=2100;
  End;
 End;
 TW:=PageW-400;
 TH:=PageH-400;
 Sc:=TW/BW;
 If TH/BH<Sc Then Sc:=TH/BH;
 OX:=(PageW-Round(BW*Sc)) Div 2;
 OY:=(PageH-Round(BH*Sc)) Div 2;
 Pass:=2;
 Scan;
 Close(FF);
 Any:=ObjCount>0;
 Modified:=False;
 LoadWPG:=Any;
End;

{ ------------------------------------------------------------------ }
{ Chargement / enregistrement selon l'extension                      }
{ ------------------------------------------------------------------ }

{$IFDEF FPC}
Function LoadForeign(Const Name:String;Append:Boolean):Boolean;Forward;
{$ENDIF}

{ Formats importes par LoadForeign }
Function IsForeignExt(Const E:String):Boolean;
Begin
 IsForeignExt:=(E='.DXF')or(E='.EPS')or(E='.PS')or(E='.AI')or(E='.PDF')or(E='.WMF')or
               (E='.BMP')or(E='.PCX')or(E='.PNG')or(E='.GIF')or(E='.TIF')or(E='.TIFF')or
               (E='.JPG')or(E='.JPEG')or(E='.EMF');
End;

Function LoadAny(Const Name:String):Boolean;
Var E:String;
Begin
 C9Info:='';
 FromCorel:=False;
 E:=ExtOf(Name);
 If E='.WPG' Then LoadAny:=LoadWPG(Name,False)
  {$IFDEF FPC}
  Else If IsForeignExt(E)Then LoadAny:=LoadForeign(Name,False)
  {$ENDIF}
  Else LoadAny:=LoadCDR(Name);
End;

{ ------------------------------------------------------------------ }
{ Exportation CorelDRAW 9 natif (RIFF "CDR9")                       }
{ Les formes sont ecrites en courbes ; le texte est converti en     }
{ courbes a partir de la police 8x8 (necessite le mode graphique).   }
{ Remplissages uniformes et couleurs de contour uniquement.          }
{ ------------------------------------------------------------------ }

Var
 GlyphRows:Array[0..255,0..7] of Byte;
 GlyphsReady:Boolean;

Function SaveCDR9(Const Name:String):Boolean;
Const
 Kappa=0.552284749830793;
Var F:File;
    Good:Boolean;
    Code,CloseCode,J,NC:Integer;
    I:LongInt;
    RootPos,DocPos,TablePos,EntryPos,PagePos,GroupPos,LayerPos:LongInt;
    NumPoints:LongInt;
    Mode,FillIndex,LineIndex:Integer;
    O:PObj;
    BL,BT,BR,BB:Real;
    Settings:Array[0..211] of LongInt;

 Procedure Bytes(Var Data;Count:Word);
 Var Got:Word;
     Error:Integer;
 Begin
  If Not Good Then Exit;
  {$I-}BlockWrite(F,Data,Count,Got);Error:=IOResult;{$I+}
  Good:=(Error=0)and(Got=Count);
 End;

 Procedure ByteValue(V:Byte);
 Begin
  Bytes(V,1);
 End;

 Procedure WordValue(V:Word);
 Var B:Array[0..1] of Byte;
 Begin
  B[0]:=V And 255;
  B[1]:=V Shr 8;
  Bytes(B,2);
 End;

 Procedure LongValue(V:LongInt);
 Var B:Array[0..3] of Byte;
     K:LongInt;
 Begin
  For K:=0 To 3 Do B[K]:=(V Shr (K*8)) And 255;
  Bytes(B,4);
 End;

 Procedure StringBytes(S:String);
 Begin
  If S<>'' Then Bytes(S[1],Length(S));
 End;

 Function Position:LongInt;
 Var P:LongInt;
     Error:Integer;
 Begin
  P:=0;
  If Good Then Begin
   {$I-}P:=FilePos(F);Error:=IOResult;{$I+}
   Good:=Error=0;
  End;
  Position:=P;
 End;

 Procedure SeekTo(P:LongInt);
 Var Error:Integer;
 Begin
  If Not Good Then Exit;
  {$I-}Seek(F,P);Error:=IOResult;{$I+}
  Good:=Error=0;
 End;

 Function Chunk(Tag:String):LongInt;
 Begin
  Chunk:=Position;
  StringBytes(Tag);
  LongValue(0);
 End;

 Function List(Kind:String):LongInt;
 Begin
  List:=Chunk('LIST');
  StringBytes(Kind);
 End;

 Procedure EndChunk(P:LongInt);
 Var Last,Size:LongInt;
 Begin
  If Not Good Then Exit;
  Last:=Position;
  Size:=Last-P-8;
  SeekTo(P+4);
  LongValue(Size);
  SeekTo(Last);
  If Odd(Size)Then ByteValue(0);
 End;

 Procedure NumberChunk(Tag:String;V:LongInt);
 Var P:LongInt;
 Begin
  P:=Chunk(Tag);
  LongValue(V);
  EndChunk(P);
 End;

 Procedure ColorValue(Index:Integer);
 Var C:LongInt;
 Begin
  C:=0;
  If Index<NC Then C:=(LongInt(PalR[Index]) Shl 16) Or (LongInt(PalG[Index]) Shl 8) Or PalB[Index];
  WordValue(5);
  WordValue(5);
  LongValue(0);
  LongValue(C);
 End;

 Procedure IdentityTransform;
 Var P,T,D:LongInt;
     K:LongInt;
 Begin
  P:=List('trfl');
  T:=Chunk('trfd');
  LongValue(80); LongValue(1); LongValue(16); LongValue(65535);
  LongValue(24); LongValue(80); WordValue(8);
  WordValue(0); LongValue(0);
  For K:=0 To 5 Do Begin
   LongValue(0);
   If(K=0)or(K=4)Then D:=$3FF00000 Else D:=0;
   LongValue(D);
  End;
  EndChunk(T);
  EndChunk(P);
 End;

 { 254000 unites/pouce, origine au centre de la page, Y vers le haut }
 Procedure Point(X,Y:Real);
 Begin
  LongValue(Round((X-PageW/2)*1000));
  LongValue(Round((PageH/2-Y)*1000));
 End;

 Procedure BoundingBox(Tag:String;L,T,R,B:Real;Twice:Boolean);
 Var P:LongInt;
     K,Count:LongInt;
 Begin
  P:=Chunk(Tag);
  If Twice Then Count:=2 Else Count:=1;
  For K:=1 To Count Do Begin
   Point(L,T);
   Point(R,B);
  End;
  EndChunk(P);
 End;

 Procedure Node(X,Y:Real;Kind:Byte);
 Begin
  If Mode=1 Then Point(X,Y)
   Else
  If Mode=2 Then ByteValue(Kind)
   Else Begin
    If NumPoints=0 Then Begin
     BL:=X; BR:=X; BT:=Y; BB:=Y;
    End
     Else Begin
      If X<BL Then BL:=X;
      If X>BR Then BR:=X;
      If Y<BT Then BT:=Y;
      If Y>BB Then BB:=Y;
     End;
    Inc(NumPoints);
   End;
 End;

 Procedure RectanglePath(X,Y,W,H:Real);
 Begin
  Node(X,Y,12);
  Node(X+W,Y,68);
  Node(X+W,Y+H,68);
  Node(X,Y+H,68);
  Node(X,Y,72);
 End;

 Procedure Cubic(X1,Y1,X2,Y2,X3,Y3:Real;Last:Boolean);
 Begin
  Node(X1,Y1,196);
  Node(X2,Y2,196);
  If Last Then Node(X3,Y3,136) Else Node(X3,Y3,132);
 End;

 Procedure Geometry;
 Var K,Row,Column,Start,Ch:LongInt;
     X,Y,RX,RY,CX,CY,Cell:Real;
     X1,Y1,X2,Y2:LongInt;
     T:String;
 Begin
  Case O^.Kind Of
   K_RECT,K_BITMAP:Begin
    ObjBBox(O,X1,Y1,X2,Y2);
    RectanglePath(X1,Y1,X2-X1,Y2-Y1);
   End;
   K_ELLIPSE:Begin
    ObjBBox(O,X1,Y1,X2,Y2);
    CX:=(X1+X2)/2; CY:=(Y1+Y2)/2;
    RX:=(X2-X1)/2; RY:=(Y2-Y1)/2;
    X:=RX*Kappa;
    Y:=RY*Kappa;
    Node(CX+RX,CY,12);
    Cubic(CX+RX,CY+Y,CX+X,CY+RY,CX,CY+RY,False);
    Cubic(CX-X,CY+RY,CX-RX,CY+Y,CX-RX,CY,False);
    Cubic(CX-RX,CY-Y,CX-X,CY-RY,CX,CY-RY,False);
    Cubic(CX+X,CY-RY,CX+RX,CY-Y,CX+RX,CY,True);
   End;
   K_LINE,K_POLYLINE,K_POLY:Begin
    If O^.Kind=K_POLY Then Node(O^.Pts^[0].X,O^.Pts^[0].Y,12)
                      Else Node(O^.Pts^[0].X,O^.Pts^[0].Y,4);
    For K:=1 To O^.N-1 Do Node(O^.Pts^[K].X,O^.Pts^[K].Y,68);
    If O^.Kind=K_POLY Then Node(O^.Pts^[0].X,O^.Pts^[0].Y,72);
   End;
   K_BEZIER:Begin
    If O^.Closed Then Node(O^.Pts^[0].X,O^.Pts^[0].Y,12)
                 Else Node(O^.Pts^[0].X,O^.Pts^[0].Y,4);
    K:=1;
    While K+2<=O^.N-1 Do Begin
     If O^.Pts^[K].X=BRK Then Begin
      If O^.Closed Then Node(O^.Pts^[K+2].X,O^.Pts^[K+2].Y,12) Else Node(O^.Pts^[K+2].X,O^.Pts^[K+2].Y,4);
     End
      Else Begin
       Node(O^.Pts^[K].X,O^.Pts^[K].Y,196);
       Node(O^.Pts^[K+1].X,O^.Pts^[K+1].Y,196);
       If O^.Closed and(K+2=O^.N-1)Then Node(O^.Pts^[K+2].X,O^.Pts^[K+2].Y,136)
                                    Else Node(O^.Pts^[K+2].X,O^.Pts^[K+2].Y,132);
      End;
     Inc(K,3);
    End;
   End;
   K_TEXT:Begin
    Cell:=O^.TextSize/8;
    T:=Conv(O^.Txt);
    For K:=1 To Length(T) Do Begin
     Ch:=Ord(T[K]);
     For Row:=0 To 7 Do Begin
      Column:=0;
      While Column<8 Do Begin
       If(GlyphRows[Ch,Row] And(1 Shl Column))<>0 Then Begin
        Start:=Column;
        Repeat
         Inc(Column);
        Until(Column=8)or((GlyphRows[Ch,Row] And(1 Shl Column))=0);
        RectanglePath(O^.Pts^[0].X+((K-1)*8+Start)*Cell,O^.Pts^[0].Y+Row*Cell,
                      (Column-Start)*Cell,Cell);
       End
        Else Inc(Column);
      End;
     End;
    End;
   End;
  End;
 End;

 Procedure ObjectColors;
 Begin
  FillIndex:=NC;
  LineIndex:=NC;
  If O^.OutCol>=0 Then LineIndex:=O^.OutCol;
  If O^.Kind=K_TEXT Then Begin
   LineIndex:=NC;
   If O^.FillCol>=0 Then FillIndex:=O^.FillCol
    Else If O^.OutCol>=0 Then FillIndex:=O^.OutCol;
  End
   Else
  If(O^.FillKind<>FK_NONE)and(O^.FillCol>=0)and
    ((O^.Kind=K_RECT)or(O^.Kind=K_BITMAP)or(O^.Kind=K_ELLIPSE)or(O^.Kind=K_POLY)or
     ((O^.Kind=K_BEZIER)and O^.Closed))Then FillIndex:=O^.FillCol;
 End;

 Procedure StyleRecord(Id,Parent:LongInt;Fill,Line:Integer;Default:Boolean);
 Begin
  LongValue(1);
  LongValue(Id);
  LongValue(Parent);
  If Default Then Begin
   LongValue(1); LongValue(1); LongValue(16);
   StringBytes('Default Graphic'+#0);
  End
   Else Begin
    LongValue(0); LongValue(0); LongValue(1); ByteValue(0);
   End;
  LongValue(1000+Fill);
  LongValue(2000+Line);
 End;

 Procedure LayerHeader(Kind:Integer;Flags:LongInt;Name:String);
 Var G,L:LongInt;
     N,Size:LongInt;
 Begin
  NumberChunk('flgs',Flags);
  G:=List('lgob');
  L:=Chunk('loda');
  N:=1;
  Size:=44;
  If Name<>'' Then Begin
   N:=2;
   Size:=53+Length(Name);
  End;
  LongValue(Size); LongValue(N); LongValue(20); LongValue(24+N*4);
  LongValue(Kind);
  If N=2 Then Begin
   LongValue(40); LongValue(52); LongValue(Size); LongValue(1000); LongValue(2000);
  End
   Else Begin
    LongValue(32); LongValue(44); LongValue(2000);
   End;
  ColorValue(0);
  If Name<>'' Then StringBytes(Name+#0);
  EndChunk(L);
  EndChunk(G);
 End;

 Procedure EmptyLayer(Kind:Integer;Flags:LongInt;Name:String);
 Var P:LongInt;
 Begin
  P:=List('layr');
  LayerHeader(Kind,Flags,Name);
  EndChunk(P);
 End;

 Procedure WriteObject(Index:LongInt);
 Var P,G,L,Size:LongInt;
 Begin
  O:=ObjAt(Index);
  Mode:=0;
  NumPoints:=0;
  Geometry;
  If NumPoints=0 Then Exit;
  If NumPoints>65535 Then Begin
   Good:=False;
   Exit;
  End;
  P:=List('obj ');
  NumberChunk('flgs',$08000A00);
  BoundingBox('bbox',BL,BT,BR,BB,False);
  BoundingBox('obbx',BL,BT,BR,BB,True);
  NumberChunk('usdn',Index+5);
  G:=List('lgob');
  L:=Chunk('loda');
  Size:=80+12+NumPoints*9;
  LongValue(Size); LongValue(5); LongValue(20); LongValue(44); LongValue(3);
  LongValue(64); LongValue(68); LongValue(72); LongValue(76); LongValue(80);
  LongValue(Size);
  LongValue(30); LongValue(100); LongValue(200); LongValue(12000); LongValue(12030);
  LongValue(0); LongValue(0); LongValue(3100+Index); LongValue(Index+5);
  WordValue(Word(NumPoints));
  WordValue(0);
  Mode:=1; Geometry;
  Mode:=2; Geometry;
  LongValue(0);
  LongValue(0);
  EndChunk(L);
  IdentityTransform;
  EndChunk(G);
  EndChunk(P);
 End;

Begin
 SaveCDR9:=False;
 NC:=PalUsed;
 Assign(F,Name);
 {$I-}Rewrite(F,1);Code:=IOResult;{$I+}
 If Code<>0 Then Exit;
 Good:=True;
 RootPos:=Chunk('RIFF');
 StringBytes('CDR9');
 EntryPos:=Chunk('vrsn');
 WordValue(900);
 EndChunk(EntryPos);
 DocPos:=List('doc ');
 EntryPos:=Chunk('mcfg');
 FillChar(Settings,SizeOf(Settings),0);
 Settings[0]:=8;
 Settings[1]:=PageW*1000;
 Settings[2]:=PageH*1000;
 Settings[3]:=3; Settings[4]:=1; Settings[7]:=1; Settings[8]:=1;
 For I:=0 To 211 Do LongValue(Settings[I]);
 EndChunk(EntryPos);
 TablePos:=List('filt');
 For I:=0 To NC Do Begin
  GroupPos:=List('filc');
  EntryPos:=Chunk('fild');
  LongValue(I+1);
  If I=NC Then Begin
   WordValue(0);
   WordValue(0);
  End
   Else Begin
    WordValue(1);
    WordValue(0);
    ColorValue(I);
    For J:=1 To 4 Do LongValue(0);
   End;
  EndChunk(EntryPos);
  EndChunk(GroupPos);
 End;
 EndChunk(TablePos);
 TablePos:=List('otlt');
 For I:=0 To NC Do Begin
  EntryPos:=Chunk('outl');
  LongValue(I+1);
  If I=NC Then WordValue(1) Else WordValue(2);
  WordValue(0); WordValue(0); WordValue(0);
  LongValue(2540);
  WordValue(100);
  WordValue(0);
  LongValue(0);
  For J:=1 To 13 Do
   If(J=3)or(J=11)Then LongValue($3FF00000) Else LongValue(0);
  If I=NC Then ColorValue(0) Else ColorValue(I);
  For J:=1 To 13 Do LongValue(0);
  EndChunk(EntryPos);
 End;
 EndChunk(TablePos);
 TablePos:=List('stlt');
 LongValue(ObjCount+2);
 LongValue(NC+1);
 For I:=0 To NC Do Begin
  LongValue(1000+I); LongValue(0); LongValue(I+1);
 End;
 LongValue(NC+1);
 For I:=0 To NC Do Begin
  LongValue(2000+I); LongValue(0); LongValue(I+1);
 End;
 For I:=1 To 10 Do LongValue(0);
 StyleRecord(3000,0,NC,0,True);
 StyleRecord(3001,3000,NC,0,False);
 For I:=0 To ObjCount-1 Do Begin
  O:=ObjAt(I);
  ObjectColors;
  StyleRecord(3100+I,3000,FillIndex,LineIndex,False);
 End;
 EndChunk(TablePos);
 EndChunk(DocPos);
 PagePos:=List('page');
 NumberChunk('flgs',LongInt($90010000));
 BoundingBox('bbox',PageW/2,PageH/2,PageW/2,PageH/2,False);
 GroupPos:=List('gobj');
 EmptyLayer(12,LongInt($9801000A),'Guides');
 EmptyLayer(17,LongInt($98010008),'Desktop');
 EmptyLayer(0,LongInt($98000000),'Layer 1');
 EmptyLayer(11,LongInt($9801011A),'Grid');
 EndChunk(GroupPos);
 EndChunk(PagePos);
 PagePos:=List('page');
 NumberChunk('flgs',LongInt($90000000));
 BoundingBox('bbox',0,0,PageW,PageH,False);
 BoundingBox('obbx',0,0,PageW,PageH,True);
 GroupPos:=List('gobj');
 EmptyLayer(12,LongInt($9801000A),'');
 EmptyLayer(17,LongInt($98010008),'');
 LayerPos:=List('layr');
 LayerHeader(0,LongInt($98000000),'');
 { Les objets CDR sont stockes du premier plan vers l'arriere-plan }
 For I:=ObjCount-1 DownTo 0 Do
  If Good Then WriteObject(I);
 EndChunk(LayerPos);
 EmptyLayer(11,LongInt($9801011A),'');
 EndChunk(GroupPos);
 GroupPos:=List('lgob');
 EntryPos:=Chunk('loda');
 LongValue(48); LongValue(2); LongValue(20); LongValue(32); LongValue(0);
 LongValue(40); LongValue(44); LongValue(48); LongValue(100); LongValue(12000);
 LongValue(0); LongValue(ObjCount+5);
 EndChunk(EntryPos);
 IdentityTransform;
 EndChunk(GroupPos);
 EndChunk(PagePos);
 EndChunk(RootPos);
 {$I-}Close(F);CloseCode:=IOResult;{$I+}
 SaveCDR9:=Good and(CloseCode=0);
End;

Var ExpMode:Integer;
 ExpCrop:Boolean;

{ ------------------------------------------------------------------ }
{ Exportations : PDF, EPS, DXF, WMF, BMP, PNG                          }
{ Mode de couleur : 0 RVB, 1 CMJN, 2..5 plaque C, M, J, N (separation)  }
{ ------------------------------------------------------------------ }

{$IFDEF FPC}

{ L'objet figure-t-il sur la page P (page maitresse comprise) ? }
Function ObjOnPage(O:PObj;P:Integer):Boolean;
Begin
 ObjOnPage:=False;
 If(O^.Layer>=1)and(O^.Layer<=LAYER_N)Then
  If Not(LayerVis[O^.Layer]and LayerPrn[O^.Layer])Then Exit;
 ObjOnPage:=(O^.Page=0)or(O^.Page=P);
End;

Function FN2(V:Double):String;
Var S:String;
Begin
 Str(V:0:2,S);
 FN2:=S;
End;

Procedure RGB01(C:Integer;Var R,G,B:Double);
Begin
 If(C<0)or(C>=PalUsed)Then Begin
  R:=0; G:=0; B:=0;
 End
  Else Begin
   R:=PalR[C]/255;
   G:=PalG[C]/255;
   B:=PalB[C]/255;
  End;
End;

Var
 XF:Text;
 XPdf:Boolean;
 XMode:Integer;
 XPH:LongInt;
 XPage:Integer;

Var
 XCrop:Boolean;
 XOX,XOY:LongInt;
 XImgNum:Array[1..IMG_MAX] of Integer;

Function XPx(X:Double):String;
Begin
 XPx:=FN2((X+XOX)*72/254);
End;

Function XPy(Y:Double):String;
Begin
 XPy:=FN2((XPH-Y+XOY)*72/254);
End;

{ Couleur courante (remplissage ou contour) selon le mode }
Procedure XColRGB(R,G,B:Double;Stroke:Boolean);
Var K,Cy,M,Y,V:Double;
Begin
 If XMode=0 Then Begin
  Write(XF,FN2(R),' ',FN2(G),' ',FN2(B),' ');
  If XPdf Then Begin
   If Stroke Then WriteLn(XF,'RG') Else WriteLn(XF,'rg');
  End
   Else WriteLn(XF,'setrgbcolor');
  Exit;
 End;
 K:=R;
 If G>K Then K:=G;
 If B>K Then K:=B;
 K:=1-K;
 If K>=1 Then Begin Cy:=0; M:=0; Y:=0; End
  Else Begin
   Cy:=(1-R-K)/(1-K);
   M:=(1-G-K)/(1-K);
   Y:=(1-B-K)/(1-K);
  End;
 If XMode=1 Then Begin
  Write(XF,FN2(Cy),' ',FN2(M),' ',FN2(Y),' ',FN2(K),' ');
  If XPdf Then Begin
   If Stroke Then WriteLn(XF,'K') Else WriteLn(XF,'k');
  End
   Else WriteLn(XF,'setcmykcolor');
 End
  Else Begin
   Case XMode Of
    2:V:=Cy;
    3:V:=M;
    4:V:=Y;
   Else V:=K;
   End;
   Write(XF,FN2(1-V),' ');
   If XPdf Then Begin
    If Stroke Then WriteLn(XF,'G') Else WriteLn(XF,'g');
   End
    Else WriteLn(XF,'setgray');
  End;
End;

Procedure XCol(C:Integer;Stroke:Boolean);
Var R,G,B:Double;
Begin
 RGB01(C,R,G,B);
 XColRGB(R,G,B,Stroke);
End;

Procedure XPathOf(O:PObj;DX:LongInt);
Var K:Integer;
    Mv,Cv,Cl:String;
Begin
 If XPdf Then Begin Mv:='m'; Cv:='c'; Cl:='h'; End
  Else Begin Mv:='moveto'; Cv:='curveto'; Cl:='closepath'; End;
 WriteLn(XF,XPx(O^.Pts^[0].X+DX),' ',XPy(O^.Pts^[0].Y+DX),' ',Mv);
 K:=1;
 While K+2<O^.N Do Begin
  If O^.Pts^[K].X=BRK Then Begin
   If O^.Closed Then WriteLn(XF,Cl);
   WriteLn(XF,XPx(O^.Pts^[K+2].X+DX),' ',XPy(O^.Pts^[K+2].Y+DX),' ',Mv);
  End
   Else
  WriteLn(XF,XPx(O^.Pts^[K].X+DX),' ',XPy(O^.Pts^[K].Y+DX),' ',
          XPx(O^.Pts^[K+1].X+DX),' ',XPy(O^.Pts^[K+1].Y+DX),' ',
          XPx(O^.Pts^[K+2].X+DX),' ',XPy(O^.Pts^[K+2].Y+DX),' ',Cv);
  Inc(K,3);
 End;
 If O^.Closed Then WriteLn(XF,Cl);
End;

Function PsEsc(Const S:String):String;
Var I:Integer;
    R:String;
Begin
 R:='';
 For I:=1 To Length(S) Do Begin
  If(S[I]='(')or(S[I]=')')or(S[I]='\')Then R:=R+'\';
  R:=R+S[I];
 End;
 PsEsc:=R;
End;

Procedure XRectFill(X1,Y1,X2,Y2:Double);
Begin
 If XPdf Then
  WriteLn(XF,XPx(X1),' ',XPy(Y1),' m ',XPx(X2),' ',XPy(Y1),' l ',XPx(X2),' ',XPy(Y2),' l ',
          XPx(X1),' ',XPy(Y2),' l h f')
 Else
  WriteLn(XF,'newpath ',XPx(X1),' ',XPy(Y1),' moveto ',XPx(X2),' ',XPy(Y1),' lineto ',
          XPx(X2),' ',XPy(Y2),' lineto ',XPx(X1),' ',XPy(Y2),' lineto closepath fill');
End;

Procedure XEllFill(CX,CY,RX,RY:Double);
Const K=0.5523;
Var Mv,Cv,Cl,Fl:String;
Begin
 If XPdf Then Begin Mv:='m'; Cv:='c'; Cl:='h'; Fl:='f'; End
  Else Begin Mv:='moveto'; Cv:='curveto'; Cl:='closepath'; Fl:='fill'; End;
 If Not XPdf Then WriteLn(XF,'newpath');
 WriteLn(XF,XPx(CX+RX),' ',XPy(CY),' ',Mv);
 WriteLn(XF,XPx(CX+RX),' ',XPy(CY+K*RY),' ',XPx(CX+K*RX),' ',XPy(CY+RY),' ',XPx(CX),' ',XPy(CY+RY),' ',Cv);
 WriteLn(XF,XPx(CX-K*RX),' ',XPy(CY+RY),' ',XPx(CX-RX),' ',XPy(CY+K*RY),' ',XPx(CX-RX),' ',XPy(CY),' ',Cv);
 WriteLn(XF,XPx(CX-RX),' ',XPy(CY-K*RY),' ',XPx(CX-K*RX),' ',XPy(CY-RY),' ',XPx(CX),' ',XPy(CY-RY),' ',Cv);
 WriteLn(XF,XPx(CX+K*RX),' ',XPy(CY-RY),' ',XPx(CX+RX),' ',XPy(CY-K*RY),' ',XPx(CX+RX),' ',XPy(CY),' ',Cv);
 WriteLn(XF,Cl,' ',Fl);
End;

Procedure XQuad(X1,Y1,X2,Y2,X3,Y3,X4,Y4:Double);
Begin
 If XPdf Then
  WriteLn(XF,XPx(X1),' ',XPy(Y1),' m ',XPx(X2),' ',XPy(Y2),' l ',XPx(X3),' ',XPy(Y3),' l ',
          XPx(X4),' ',XPy(Y4),' l h f')
 Else
  WriteLn(XF,'newpath ',XPx(X1),' ',XPy(Y1),' moveto ',XPx(X2),' ',XPy(Y2),' lineto ',
          XPx(X3),' ',XPy(Y3),' lineto ',XPx(X4),' ',XPy(Y4),' lineto closepath fill');
End;

{ Degrade : decoupe selon le contour (clip) puis bandes ou anneaux de couleur }
Procedure XGradFill(O:PObj);
Const NS=28;
Var X1,Y1,X2,Y2:LongInt;
    I:Integer;
    R1,G1,B1,R2,G2,B2,T,W,H,CX,CY,Rd,Ang,Ux,Uy,Hf:Double;
Begin
 ObjBBox(O,X1,Y1,X2,Y2);
 W:=X2-X1; H:=Y2-Y1;
 RGB01(O^.FillCol,R1,G1,B1);
 RGB01(O^.FillCol2,R2,G2,B2);
 If XPdf Then Begin
  WriteLn(XF,'q');
  XPathOf(O,0);
  If HasBrk(O)Then WriteLn(XF,'W* n') Else WriteLn(XF,'W n');
 End
  Else Begin
   WriteLn(XF,'gsave newpath');
   XPathOf(O,0);
   If HasBrk(O)Then WriteLn(XF,'eoclip newpath') Else WriteLn(XF,'clip newpath');
  End;
 If((O^.FillKind=FK_GRADV)or(O^.FillKind=FK_GRADH))and(O^.GradAng<>0)Then Begin
  Ang:=(O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180;
  Ux:=Cos(Ang); Uy:=-Sin(Ang);
  CX:=(X1+X2)/2+W*O^.GradX/100;
  CY:=(Y1+Y2)/2-H*O^.GradY/100;
  Hf:=W/2*Abs(Ux)+H/2*Abs(Uy)+1;
  Rd:=Sqrt(W*W+H*H)+1;
  For I:=0 To NS-1 Do Begin
   T:=(I+0.5)/NS;
   XColRGB(R1+(R2-R1)*T,G1+(G2-G1)*T,B1+(B2-B1)*T,False);
   XQuad(CX+Ux*(-Hf+2*Hf*I/NS)-Uy*Rd,CY+Uy*(-Hf+2*Hf*I/NS)+Ux*Rd,
         CX+Ux*(-Hf+2*Hf*I/NS)+Uy*Rd,CY+Uy*(-Hf+2*Hf*I/NS)-Ux*Rd,
         CX+Ux*(-Hf+2*Hf*(I+1)/NS+1)+Uy*Rd,CY+Uy*(-Hf+2*Hf*(I+1)/NS+1)-Ux*Rd,
         CX+Ux*(-Hf+2*Hf*(I+1)/NS+1)-Uy*Rd,CY+Uy*(-Hf+2*Hf*(I+1)/NS+1)+Ux*Rd);
  End;
 End
  Else If(O^.FillKind=FK_GRADV)or(O^.FillKind=FK_GRADH)Then Begin
  For I:=0 To NS-1 Do Begin
   T:=(I+0.5)/NS;
   XColRGB(R1+(R2-R1)*T,G1+(G2-G1)*T,B1+(B2-B1)*T,False);
   If O^.FillKind=FK_GRADV Then
    XRectFill(X1-5,Y1+H*I/NS,X2+5,Y1+H*(I+1)/NS+1)
   Else
    XRectFill(X1+W*I/NS,Y1-5,X1+W*(I+1)/NS+1,Y2+5);
  End;
 End
  Else Begin
   CX:=(X1+X2)/2+W*O^.GradX/100;
   CY:=(Y1+Y2)/2-H*O^.GradY/100;
   Rd:=Sqrt(W*W+H*H)/2+Sqrt(Sqr(W*O^.GradX/100)+Sqr(H*O^.GradY/100))+1;
   For I:=0 To NS-1 Do Begin
    T:=1-(I+0.5)/NS;
    XColRGB(R1+(R2-R1)*T,G1+(G2-G1)*T,B1+(B2-B1)*T,False);
    XEllFill(CX,CY,Rd*(1-I/NS),Rd*(1-I/NS));
   End;
  End;
 If XPdf Then WriteLn(XF,'Q') Else WriteLn(XF,'grestore');
End;

{ Bitmap : image RVB en hexadecimal (PDF : objet externe ; EPS : colorimage) }
Procedure XImage(O:PObj);
Var X1,Y1,X2,Y2:LongInt;
    Im:PImage;
    I,N:LongInt;
    Hx:String;
Begin
 Im:=Imgs[O^.Img];
 ObjBBox(O,X1,Y1,X2,Y2);
 If XPdf Then Begin
  WriteLn(XF,'q ',FN2((X2-X1)*72/254),' 0 0 ',FN2((Y2-Y1)*72/254),' ',XPx(X1),' ',XPy(Y2),
          ' cm /Im',O^.Img,' Do Q');
  Exit;
 End;
 WriteLn(XF,'gsave ',XPx(X1),' ',XPy(Y2),' translate ',FN2((X2-X1)*72/254),' ',
         FN2((Y2-Y1)*72/254),' scale');
 WriteLn(XF,'/pic ',Im^.W*3,' string def');
 WriteLn(XF,Im^.W,' ',Im^.H,' 8 [',Im^.W,' 0 0 -',Im^.H,' 0 ',Im^.H,']');
 WriteLn(XF,'{currentfile pic readhexstring pop} false 3 colorimage');
 N:=LongInt(Im^.W)*Im^.H*3;
 Hx:='';
 For I:=0 To N-1 Do Begin
  Hx:=Hx+HexByte(Im^.Pix^[I]);
  If Length(Hx)>=64 Then Begin WriteLn(XF,Hx); Hx:=''; End;
 End;
 If Hx<>'' Then WriteLn(XF,Hx);
 WriteLn(XF,'grestore');
End;

Procedure XSeg(X1,Y1,X2,Y2:Double);
Begin
 If XPdf Then WriteLn(XF,XPx(X1),' ',XPy(Y1),' m ',XPx(X2),' ',XPy(Y2),' l S')
  Else WriteLn(XF,'newpath ',XPx(X1),' ',XPy(Y1),' moveto ',XPx(X2),' ',XPy(Y2),' lineto stroke');
End;

{ Reperes de coupe aux quatre coins de la page }
Procedure XMarks;
Var W,H:Double;
Begin
 W:=PageW; H:=PageH;
 XCol(0,True);
 If XPdf Then WriteLn(XF,'0.5 w') Else WriteLn(XF,'0.5 setlinewidth');
 XSeg(-130,0,-30,0);       XSeg(0,-130,0,-30);
 XSeg(W+30,0,W+130,0);     XSeg(W,-130,W,-30);
 XSeg(-130,H,-30,H);       XSeg(0,H+30,0,H+130);
 XSeg(W+30,H,W+130,H);     XSeg(W,H+30,W,H+130);
End;

Procedure XDrawObj(O:PObj;Shadow:Boolean);
Var C:PObj;
    T:String;
    I:Integer;
    Pen:Double;
    DX:LongInt;
    Fill,Strk,EO,Grad:Boolean;
    FC:Integer;
    W:Double;
    D1,D2:LongInt;
Begin
 If Shadow Then DX:=60 Else DX:=0;
 If(O^.Kind=K_BITMAP)and(O^.Img>=1)and(O^.Img<=ImgCount)and(Not XPdf or(XImgNum[O^.Img]>0))Then Begin
  If Not Shadow Then XImage(O);
  Exit;
 End;
 If O^.Kind=K_TEXT Then Begin
  If Shadow Then Exit;
  If O^.FillCol>=0 Then FC:=O^.FillCol Else FC:=O^.OutCol;
  If FC<0 Then FC:=0;
  XCol(FC,False);
  If IsVec(O)Then Begin
   T:=Conv(O^.Txt);
   Pen:=0;
   For I:=1 To Length(T) Do Begin
    If MakeGlyph(O,T,I,Pen)Then Begin
     If Not XPdf Then WriteLn(XF,'newpath');
     XPathOf(TmpGlyph,0);
     If XPdf Then WriteLn(XF,'f*') Else WriteLn(XF,'eofill');
    End;
    Pen:=Pen+PenAfter(O,T,I);
   End;
   Exit;
  End;
  If XPdf Then
   WriteLn(XF,'BT /F1 ',FN2(O^.TextSize*72/254),' Tf ',XPx(O^.Pts^[0].X),' ',
           XPy(O^.Pts^[0].Y+O^.TextSize-O^.TextSize Div 8),' Td (',PsEsc(O^.Txt),') Tj ET')
   Else
  Begin
   WriteLn(XF,'/Courier findfont ',FN2(O^.TextSize*72/254),' scalefont setfont');
   WriteLn(XF,XPx(O^.Pts^[0].X),' ',XPy(O^.Pts^[0].Y+O^.TextSize-O^.TextSize Div 8),
           ' moveto (',PsEsc(O^.Txt),') show');
  End;
  Exit;
 End;
 C:=CloneObj(O);
 If C^.Kind=K_BITMAP Then Begin
  C^.Kind:=K_RECT;
  C^.FillKind:=FK_SOLID;
  If(C^.Img>=1)and(C^.Img<=ImgCount)Then
   C^.FillCol:=NearestColor(Imgs[C^.Img]^.AR,Imgs[C^.Img]^.AG,Imgs[C^.Img]^.AB);
  C^.OutCol:=-1;
 End;
 ToBezier(C);
 If C^.Kind<>K_BEZIER Then Begin
  FreeObj(C);
  Exit;
 End;
 Fill:=C^.Closed and(C^.FillKind<>FK_NONE)and(C^.FillCol>=0);
 EO:=HasBrk(C);
 If Shadow Then Begin
  If Not Fill Then Begin FreeObj(C); Exit; End;
  FC:=8;
  Strk:=False;
 End
  Else Begin
   FC:=C^.FillCol;
   Strk:=C^.OutCol>=0;
   If Not Fill and Not Strk Then Strk:=True;
  End;
 Grad:=Fill and Not Shadow and(C^.FillCol2>=0)and
       (C^.FillKind in [FK_GRADV,FK_GRADH,FK_RADIAL,FK_CONIC,FK_SQUARE]);
 If Grad Then Begin
  XGradFill(C);
  Fill:=False;
  If Not Strk Then Begin FreeObj(C); Exit; End;
 End;
 W:=C^.OutW;
 If W<1 Then W:=1;
 W:=W*72/254;
 D1:=0; D2:=0;
 If C^.LineStyle=1 Then Begin D1:=10; D2:=10; End;
 If C^.LineStyle=2 Then Begin D1:=40; D2:=20; End;
 If XPdf Then Begin
  If Fill Then XCol(FC,False);
  If Strk Then Begin
   If C^.OutCol>=0 Then XCol(C^.OutCol,True) Else XCol(0,True);
   WriteLn(XF,FN2(W),' w');
   If D1>0 Then WriteLn(XF,'[',FN2(D1*72/254),' ',FN2(D2*72/254),'] 0 d')
    Else WriteLn(XF,'[] 0 d');
  End;
  XPathOf(C,DX);
  If Fill and Strk Then Begin
   If EO Then WriteLn(XF,'B*') Else WriteLn(XF,'B');
  End
   Else If Fill Then Begin
    If EO Then WriteLn(XF,'f*') Else WriteLn(XF,'f');
   End
   Else WriteLn(XF,'S');
 End
  Else Begin
   WriteLn(XF,'newpath');
   XPathOf(C,DX);
   If Fill Then Begin
    WriteLn(XF,'gsave');
    XCol(FC,False);
    If EO Then WriteLn(XF,'eofill') Else WriteLn(XF,'fill');
    WriteLn(XF,'grestore');
   End;
   If Strk Then Begin
    If C^.OutCol>=0 Then XCol(C^.OutCol,True) Else XCol(0,True);
    WriteLn(XF,FN2(W),' setlinewidth');
    If D1>0 Then WriteLn(XF,'[',FN2(D1*72/254),' ',FN2(D2*72/254),'] 0 setdash')
     Else WriteLn(XF,'[] 0 setdash');
    WriteLn(XF,'stroke');
   End;
  End;
 FreeObj(C);
End;

Procedure XPageBody(P:Integer);
Var O:PObj;
Begin
 O:=ObjHead;
 While O<>NIL Do Begin
  If ObjOnPage(O,P)Then Begin
   If O^.Shadow Then XDrawObj(O,True);
   XDrawObj(O,False);
  End;
  O:=O^.Next;
 End;
 If XCrop Then XMarks;
End;

{ ---------------------------- EPS ----------------------------------- }

Function SaveEPS(Const Name:String;Mode:Integer):Boolean;
Begin
 SaveEPS:=False;
 Assign(XF,Name);
 {$I-}Rewrite(XF);{$I+}
 If IOResult<>0 Then Exit;
 XPdf:=False;
 XMode:=Mode;
 XPH:=PageH;
 XOX:=0; XOY:=0;
 If ExpCrop Then Begin XOX:=150; XOY:=150; End;
 XCrop:=ExpCrop;
 WriteLn(XF,'%!PS-Adobe-3.0 EPSF-3.0');
 WriteLn(XF,'%%BoundingBox: 0 0 ',Round((PageW+2*XOX)*72/254+0.5),' ',Round((PageH+2*XOY)*72/254+0.5));
 WriteLn(XF,'%%Creator: CORELDRW');
 WriteLn(XF,'%%Title: ',BaseOf(DocName));
 WriteLn(XF,'%%EndComments');
 WriteLn(XF,'1 setlinejoin');
 XPageBody(CurPage);
 WriteLn(XF,'showpage');
 WriteLn(XF,'%%EOF');
 {$I-}Close(XF);{$I+}
 SaveEPS:=IOResult=0;
End;

{ ---------------------------- PDF ----------------------------------- }

Var
 PF:File;
 PPos:LongInt;

Procedure PW(Const S:String);
Begin
 If S<>'' Then BlockWrite(PF,S[1],Length(S));
 Inc(PPos,Length(S));
End;

Function SavePDF(Const Name:String;Mode:Integer):Boolean;
Var Offs:Array[0..160] of LongInt;
    Pg,N,I,NImg,K:Integer;
    ImgList:Array[0..59] of Integer;
    Res,Hx:String;
    O:PObj;
    J,JI:LongInt;
    Tmp:String;
    TF:File;
    Buf:Array[0..4095] of Byte;
    L,Got,XrefAt:LongInt;
    MW,MH:String;
    Ok:Boolean;
Begin
 SavePDF:=False;
 Assign(PF,Name);
 {$I-}Rewrite(PF,1);{$I+}
 If IOResult<>0 Then Exit;
 PPos:=0;
 Tmp:=Name+'.tmp';
 XOX:=0; XOY:=0;
 If ExpCrop Then Begin XOX:=150; XOY:=150; End;
 XCrop:=ExpCrop;
 MW:=FN2((PageW+2*XOX)*72/254);
 MH:=FN2((PageH+2*XOY)*72/254);
 XPdf:=True;
 XMode:=Mode;
 XPH:=PageH;
 { bitmaps employes : un objet image par bitmap (60 au plus) }
 FillChar(XImgNum,SizeOf(XImgNum),0);
 NImg:=0;
 O:=ObjHead;
 While O<>NIL Do Begin
  If(O^.Kind=K_BITMAP)and(O^.Img>=1)and(O^.Img<=ImgCount)and(XImgNum[O^.Img]=0)and(NImg<60)Then Begin
   ImgList[NImg]:=O^.Img;
   XImgNum[O^.Img]:=4+2*PageCnt+NImg;
   Inc(NImg);
  End;
  O:=O^.Next;
 End;
 Res:='';
 For I:=0 To NImg-1 Do Res:=Res+' /Im'+IStr(ImgList[I])+' '+IStr(XImgNum[ImgList[I]])+' 0 R';
 PW('%PDF-1.4'#10);
 Offs[1]:=PPos;
 PW('1 0 obj'#10'<< /Type /Catalog /Pages 2 0 R >>'#10'endobj'#10);
 Offs[2]:=PPos;
 PW('2 0 obj'#10'<< /Type /Pages /Count '+IStr(PageCnt)+' /Kids [');
 For Pg:=1 To PageCnt Do PW(' '+IStr(4+2*(Pg-1))+' 0 R');
 PW(' ] >>'#10'endobj'#10);
 Offs[3]:=PPos;
 PW('3 0 obj'#10'<< /Type /Font /Subtype /Type1 /BaseFont /Courier >>'#10'endobj'#10);
 Ok:=True;
 For Pg:=1 To PageCnt Do Begin
  Assign(XF,Tmp);
  {$I-}Rewrite(XF);{$I+}
  If IOResult<>0 Then Begin Ok:=False; Break; End;
  XPageBody(Pg);
  {$I-}Close(XF);{$I+}
  Assign(TF,Tmp);
  {$I-}Reset(TF,1);{$I+}
  If IOResult<>0 Then Begin Ok:=False; Break; End;
  L:=FileSize(TF);
  N:=4+2*(Pg-1);
  Offs[N]:=PPos;
  PW(IStr(N)+' 0 obj'#10'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 '+MW+' '+MH+
     '] /Contents '+IStr(N+1)+' 0 R /Resources << /Font << /F1 3 0 R >> /XObject <<'+Res+' >> >> >>'#10'endobj'#10);
  Offs[N+1]:=PPos;
  PW(IStr(N+1)+' 0 obj'#10'<< /Length '+IStr(L)+' >>'#10'stream'#10);
  Repeat
   BlockRead(TF,Buf,SizeOf(Buf),Got);
   If Got>0 Then Begin
    BlockWrite(PF,Buf,Got);
    Inc(PPos,Got);
   End;
  Until Got=0;
  Close(TF);
  Erase(TF);
  PW(#10'endstream'#10'endobj'#10);
 End;
 For K:=0 To NImg-1 Do Begin
  N:=XImgNum[ImgList[K]];
  Offs[N]:=PPos;
  J:=LongInt(Imgs[ImgList[K]]^.W)*Imgs[ImgList[K]]^.H*3;
  PW(IStr(N)+' 0 obj'#10'<< /Type /XObject /Subtype /Image /Width '+IStr(Imgs[ImgList[K]]^.W)+
     ' /Height '+IStr(Imgs[ImgList[K]]^.H)+' /ColorSpace /DeviceRGB /BitsPerComponent 8'+
     ' /Filter /ASCIIHexDecode /Length '+IStr(J*2+1)+' >>'#10'stream'#10);
  Hx:='';
  For JI:=0 To J-1 Do Begin
   Hx:=Hx+HexByte(Imgs[ImgList[K]]^.Pix^[JI]);
   If Length(Hx)>=200 Then Begin PW(Hx); Hx:=''; End;
  End;
  PW(Hx+'>'#10'endstream'#10'endobj'#10);
 End;
 N:=3+2*PageCnt+NImg;
 XrefAt:=PPos;
 PW('xref'#10'0 '+IStr(N+1)+#10'0000000000 65535 f '#10);
 For I:=1 To N Do Begin
  Tmp:=IStr(Offs[I]);
  While Length(Tmp)<10 Do Tmp:='0'+Tmp;
  PW(Tmp+' 00000 n '#10);
 End;
 PW('trailer'#10'<< /Size '+IStr(N+1)+' /Root 1 0 R >>'#10'startxref'#10+IStr(XrefAt)+#10'%%EOF'#10);
 {$I-}Close(PF);{$I+}
 SavePDF:=Ok and(IOResult=0);
End;

{ ---------------------------- DXF ----------------------------------- }

Function AciOf(C:Integer):Integer;
Const
 Tab:Array[0..8,0..3] of Integer=((1,255,0,0),(2,255,255,0),(3,0,255,0),(4,0,255,255),
      (5,0,0,255),(6,255,0,255),(7,0,0,0),(8,128,128,128),(9,192,192,192));
Var I,Best:Integer;
    D,BD:LongInt;
Begin
 If(C<0)or(C>=PalUsed)Then Begin AciOf:=7; Exit; End;
 BD:=MaxLongInt;
 Best:=7;
 For I:=0 To 8 Do Begin
  D:=Sqr(LongInt(PalR[C])-Tab[I,1])+Sqr(LongInt(PalG[C])-Tab[I,2])+Sqr(LongInt(PalB[C])-Tab[I,3]);
  If D<BD Then Begin BD:=D; Best:=Tab[I,0]; End;
 End;
 AciOf:=Best;
End;

Function DxfNum(V:Double):String;
Var S:String;
Begin
 Str(V:0:3,S);
 DxfNum:=S;
End;

Function SaveDXF(Const Name:String):Boolean;
Var O:PObj;
    F:TFlat;
    Cl:Boolean;
    I,C,S,E,Col:LongInt;
    Ly:String;
    Used:Array[1..LAYER_N] of Boolean;
    L:Integer;
 Procedure G(Code:Integer;Const V:String);
 Begin
  WriteLn(XF,Code);
  WriteLn(XF,V);
 End;
Begin
 SaveDXF:=False;
 Assign(XF,Name);
 {$I-}Rewrite(XF);{$I+}
 If IOResult<>0 Then Exit;
 For L:=1 To LAYER_N Do Used[L]:=False;
 O:=ObjHead;
 While O<>NIL Do Begin
  If ObjOnPage(O,CurPage)and(O^.Layer>=1)and(O^.Layer<=LAYER_N)Then Used[O^.Layer]:=True;
  O:=O^.Next;
 End;
 G(0,'SECTION'); G(2,'HEADER'); G(9,'$ACADVER'); G(1,'AC1009'); G(0,'ENDSEC');
 G(0,'SECTION'); G(2,'TABLES'); G(0,'TABLE'); G(2,'LAYER'); G(70,'7');
 For L:=1 To LAYER_N Do
  If Used[L]Then Begin
   G(0,'LAYER'); G(2,'CALQUE'+IStr(L)); G(70,'0'); G(62,'7'); G(6,'CONTINUOUS');
  End;
 G(0,'ENDTAB'); G(0,'ENDSEC');
 G(0,'SECTION'); G(2,'ENTITIES');
 FlatNew(F);
 O:=ObjHead;
 While O<>NIL Do Begin
  If ObjOnPage(O,CurPage)Then Begin
   Ly:='CALQUE'+IStr(O^.Layer);
   If(O^.Layer<1)or(O^.Layer>LAYER_N)Then Ly:='0';
   If O^.FillCol>=0 Then Col:=AciOf(O^.FillCol) Else Col:=AciOf(O^.OutCol);
   If O^.OutCol>=0 Then Col:=AciOf(O^.OutCol);
   If O^.Kind=K_TEXT Then Begin
    G(0,'TEXT'); G(8,Ly); G(62,IStr(Col));
    G(10,DxfNum(O^.Pts^[0].X/10)); G(20,DxfNum((PageH-O^.Pts^[0].Y-O^.TextSize)/10)); G(30,'0.0');
    G(40,DxfNum(O^.TextSize/10)); G(1,O^.Txt);
   End
    Else Begin
     FlatObj(O,F,12,Cl);
     For C:=0 To F.CN-1 Do Begin
      S:=F.CS[C]; E:=FlatEnd(F,C);
      If E-S<1 Then Continue;
      If(E-S=1)and Not Cl Then Begin
       G(0,'LINE'); G(8,Ly); G(62,IStr(Col));
       G(10,DxfNum(F.P^[S].X/10)); G(20,DxfNum((PageH-F.P^[S].Y)/10)); G(30,'0.0');
       G(11,DxfNum(F.P^[E].X/10)); G(21,DxfNum((PageH-F.P^[E].Y)/10)); G(31,'0.0');
      End
       Else Begin
        G(0,'POLYLINE'); G(8,Ly); G(62,IStr(Col)); G(66,'1');
        If Cl Then G(70,'1') Else G(70,'0');
        For I:=S To E Do Begin
         G(0,'VERTEX'); G(8,Ly);
         G(10,DxfNum(F.P^[I].X/10)); G(20,DxfNum((PageH-F.P^[I].Y)/10)); G(30,'0.0');
        End;
        G(0,'SEQEND'); G(8,Ly);
       End;
     End;
    End;
  End;
  O:=O^.Next;
 End;
 FlatFree(F);
 G(0,'ENDSEC'); G(0,'EOF');
 {$I-}Close(XF);{$I+}
 SaveDXF:=IOResult=0;
End;

{ ---------------------------- WMF ----------------------------------- }

Var
 WF:File;
 WMax:LongInt;
 WSize:LongInt;

Procedure WW(V:LongInt);
Var W:Word;
Begin
 W:=Word(V And $FFFF);
 BlockWrite(WF,W,2);
 Inc(WSize,2);
End;

Procedure WL(V:LongInt);
Begin
 WW(V And $FFFF);
 WW((V Shr 16) And $FFFF);
End;

{ En-tete d'un enregistrement : taille en mots (parametres + 3), fonction }
Procedure WRec(ParamWords:LongInt;Func:Word);
Begin
 WL(ParamWords+3);
 WW(Func);
 If ParamWords+3>WMax Then WMax:=ParamWords+3;
End;

Function ColRef(C:Integer):LongInt;
Begin
 If(C<0)or(C>=PalUsed)Then ColRef:=0
  Else ColRef:=PalR[C]+(LongInt(PalG[C]) Shl 8)+(LongInt(PalB[C]) Shl 16);
End;

Procedure WmfPenBrush(PenStyle:Integer;PenW:LongInt;PenCol:LongInt;Fill:Boolean;FillCol:LongInt);
Begin
 WRec(5,$02FA);
 WW(PenStyle); WW(PenW); WW(0); WL(PenCol);
 WRec(4,$02FC);
 If Fill Then WW(0) Else WW(1);
 WL(FillCol); WW(0);
 WRec(1,$012D); WW(0);
 WRec(1,$012D); WW(1);
End;

Procedure WmfFree;
Begin
 WRec(1,$01F0); WW(0);
 WRec(1,$01F0); WW(1);
End;

Function SaveWMF(Const Name:String):Boolean;
Var O,C:PObj;
    F:TFlat;
    Cl,Fill,Strk:Boolean;
    I,K,N,S,E:LongInt;
    Ck:Word;
    Hd:Array[0..10] of Word;
    FC:Integer;
    T:String;
    Pad:Word;
Begin
 SaveWMF:=False;
 Assign(WF,Name);
 {$I-}Rewrite(WF,1);{$I+}
 If IOResult<>0 Then Exit;
 WMax:=0;
 WSize:=0;
 { en-tete "placeable" : cle, handle, boite, unites par pouce, reserve, somme }
 Hd[0]:=$CDD7; Hd[1]:=$9AC6; Hd[2]:=0;
 Hd[3]:=0; Hd[4]:=0; Hd[5]:=Word(PageW); Hd[6]:=Word(PageH); Hd[7]:=254; Hd[8]:=0; Hd[9]:=0;
 Ck:=0;
 For I:=0 To 9 Do Ck:=Ck Xor Hd[I];
 Hd[10]:=Ck;
 For I:=0 To 10 Do WW(Hd[I]);
 WW(1); WW(9); WW($0300); WL(0); WW(2); WL(0); WW(0);
 WRec(1,$0103); WW(8);
 WRec(2,$020B); WW(0); WW(0);
 WRec(2,$020C); WW(PageH); WW(PageW);
 FlatNew(F);
 O:=ObjHead;
 While O<>NIL Do Begin
  If ObjOnPage(O,CurPage)Then Begin
   If O^.Kind=K_TEXT Then Begin
    FC:=O^.FillCol;
    If FC<0 Then FC:=O^.OutCol;
    WRec(2,$0209); WL(ColRef(FC));
    WRec(25,$02FB);
    WW(-O^.TextSize); WW(0); WW(0); WW(0); WW(400);
    WW(0); WW(0); WW(0); WW(0);
    For I:=0 To 15 Do WW(0);
    T:=O^.Txt;
    WRec(1,$012D); WW(0);
    K:=(Length(T)+1) Div 2;
    WRec(K+3,$0521);
    WW(Length(T));
    For I:=0 To K-1 Do Begin
     N:=0;
     If 2*I+1<=Length(T)Then N:=Ord(T[2*I+1]);
     If 2*I+2<=Length(T)Then N:=N+Ord(T[2*I+2])*256;
     WW(N);
    End;
    WW(O^.Pts^[0].Y); WW(O^.Pts^[0].X);
    WRec(1,$01F0); WW(0);
   End
    Else Begin
     C:=CloneObj(O);
     If C^.Kind=K_BITMAP Then Begin
      C^.Kind:=K_RECT;
      C^.FillKind:=FK_SOLID;
      If(C^.Img>=1)and(C^.Img<=ImgCount)Then
       C^.FillCol:=NearestColor(Imgs[C^.Img]^.AR,Imgs[C^.Img]^.AG,Imgs[C^.Img]^.AB);
      C^.OutCol:=-1;
     End;
     FlatObj(C,F,10,Cl);
     Fill:=Cl and(C^.FillKind<>FK_NONE)and(C^.FillCol>=0);
     Strk:=C^.OutCol>=0;
     If Not Fill and Not Strk Then Strk:=True;
     If Strk Then Begin
      If C^.OutCol>=0 Then K:=ColRef(C^.OutCol) Else K:=0;
      WmfPenBrush(0,Max(1,C^.OutW),K,Fill,ColRef(C^.FillCol));
     End
      Else WmfPenBrush(5,1,0,Fill,ColRef(C^.FillCol));
     If F.N>=2 Then Begin
      If Cl and(F.CN=1)Then Begin
       WRec(1+2*F.N,$0324);
       WW(F.N);
       For I:=0 To F.N-1 Do Begin WW(F.P^[I].X); WW(F.P^[I].Y); End;
      End
       Else If Cl Then Begin
        WRec(1+F.CN+2*F.N,$0538);
        WW(F.CN);
        For K:=0 To F.CN-1 Do WW(FlatEnd(F,K)-F.CS[K]+1);
        For I:=0 To F.N-1 Do Begin WW(F.P^[I].X); WW(F.P^[I].Y); End;
       End
        Else Begin
         For K:=0 To F.CN-1 Do Begin
          S:=F.CS[K]; E:=FlatEnd(F,K);
          If E-S<1 Then Continue;
          N:=E-S+1;
          WRec(1+2*N,$0325);
          WW(N);
          For I:=S To E Do Begin WW(F.P^[I].X); WW(F.P^[I].Y); End;
         End;
        End;
     End;
     WmfFree;
     FreeObj(C);
    End;
  End;
  O:=O^.Next;
 End;
 FlatFree(F);
 WRec(0,$0000);
 { taille et plus grand enregistrement dans l'en-tete standard }
 Seek(WF,22+6);
 K:=(WSize-22) Div 2;
 WL(K);
 WW(2);
 WL(WMax);
 {$I-}Close(WF);{$I+}
 SaveWMF:=IOResult=0;
End;

{ ------------------- Images (BMP / PNG) : trame RVB ------------------ }

Type
 TRB=Array[0..199999999] of Byte;
 PRB=^TRB;

Var
 RW,RH:LongInt;
 RBuf:PRB;
 RDpi:Integer;

Procedure RPut(X,Y:LongInt;R,G,B:Byte);
Var P:LongInt;
Begin
 If(X<0)or(Y<0)or(X>=RW)or(Y>=RH)Then Exit;
 P:=(Y*RW+X)*3;
 RBuf^[P]:=R;
 RBuf^[P+1]:=G;
 RBuf^[P+2]:=B;
End;

Procedure RDisk(X,Y,Rad:LongInt;R,G,B:Byte);
Var I,J:LongInt;
Begin
 If Rad<=0 Then Begin RPut(X,Y,R,G,B); Exit; End;
 For J:=-Rad To Rad Do
  For I:=-Rad To Rad Do
   If I*I+J*J<=Rad*Rad+Rad Then RPut(X+I,Y+J,R,G,B);
End;

Procedure RLine(X1,Y1,X2,Y2,Rad:LongInt;R,G,B:Byte);
Var DX,DY,N,I:LongInt;
Begin
 DX:=X2-X1; DY:=Y2-Y1;
 N:=Abs(DX);
 If Abs(DY)>N Then N:=Abs(DY);
 If N=0 Then Begin RDisk(X1,Y1,Rad,R,G,B); Exit; End;
 For I:=0 To N Do RDisk(X1+(DX*I) Div N,Y1+(DY*I) Div N,Rad,R,G,B);
End;

{ Pixels par unite document (1/10 mm) : RDpi / 254 }
Function RPx(V:LongInt):LongInt;
Begin
 RPx:=(V*RDpi) Div 254;
End;

Procedure RFill(Var F:TFlat;R,G,B:Byte);
Var Y,C,I,J,S,E,N,K,T:LongInt;
    Xs:Array[0..1999] of LongInt;
    X1,Y1,X2,Y2,Ya,Yb,MinY,MaxY:LongInt;
Begin
 MinY:=MaxLongInt; MaxY:=-MaxLongInt;
 For I:=0 To F.N-1 Do Begin
  If RPx(F.P^[I].Y)<MinY Then MinY:=RPx(F.P^[I].Y);
  If RPx(F.P^[I].Y)>MaxY Then MaxY:=RPx(F.P^[I].Y);
 End;
 If MinY<0 Then MinY:=0;
 If MaxY>RH-1 Then MaxY:=RH-1;
 For Y:=MinY To MaxY Do Begin
  N:=0;
  For C:=0 To F.CN-1 Do Begin
   S:=F.CS[C]; E:=FlatEnd(F,C);
   For I:=S To E Do Begin
    If I=E Then J:=S Else J:=I+1;
    Y1:=RPx(F.P^[I].Y); Y2:=RPx(F.P^[J].Y);
    X1:=RPx(F.P^[I].X); X2:=RPx(F.P^[J].X);
    If(Y1>Y)<>(Y2>Y)Then
     If N<2000 Then Begin
      Xs[N]:=X1+((Y-Y1)*(X2-X1)) Div (Y2-Y1);
      Inc(N);
     End;
   End;
  End;
  For I:=1 To N-1 Do Begin
   T:=Xs[I];
   K:=I-1;
   While(K>=0)and(Xs[K]>T)Do Begin Xs[K+1]:=Xs[K]; Dec(K); End;
   Xs[K+1]:=T;
  End;
  I:=0;
  While I+1<N Do Begin
   For K:=Xs[I] To Xs[I+1] Do RPut(K,Y,R,G,B);
   Inc(I,2);
  End;
 End;
 Ya:=0; Yb:=0;
End;

Procedure RenderPage(P:Integer);
Var O,C:PObj;
    Tx:String;
    Pn:Double;
    F:TFlat;
    Cl:Boolean;
    I,K,S,E,Rad,X1,Y1,X2,Y2,X,Y,IX,IY:LongInt;
    Im:PImage;
    A:Byte;
Begin
 FillChar(RBuf^,RW*RH*3,255);
 FlatNew(F);
 O:=ObjHead;
 While O<>NIL Do Begin
  If ObjOnPage(O,P)and(O^.Kind=K_TEXT)and IsVec(O)Then Begin
   Tx:=Conv(O^.Txt);
   Pn:=0;
   If O^.FillCol>=0 Then K:=O^.FillCol Else K:=O^.OutCol;
   If K<0 Then K:=0;
   For I:=1 To Length(Tx) Do Begin
    If MakeGlyph(O,Tx,I,Pn)Then Begin
     C:=CloneObj(TmpGlyph);
     FlatObj(C,F,10,Cl);
     RFill(F,PalR[K],PalG[K],PalB[K]);
     FreeObj(C);
    End;
    Pn:=Pn+PenAfter(O,Tx,I);
   End;
  End
   Else
  If ObjOnPage(O,P)and(O^.Kind<>K_TEXT)Then Begin
   If(O^.Kind=K_BITMAP)and(O^.Img>=1)and(O^.Img<=ImgCount)Then Begin
    Im:=Imgs[O^.Img];
    ObjBBox(O,X1,Y1,X2,Y2);
    X1:=RPx(X1); X2:=RPx(X2); Y1:=RPx(Y1); Y2:=RPx(Y2);
    If(X2>X1)and(Y2>Y1)Then
     For Y:=Y1 To Y2 Do
      For X:=X1 To X2 Do Begin
       IX:=((X-X1)*Im^.W) Div (X2-X1+1);
       IY:=((Y-Y1)*Im^.H) Div (Y2-Y1+1);
       K:=(IY*Im^.W+IX);
       If(Im^.A=NIL)or(Im^.A^[K]>=128)Then
        RPut(X,Y,Im^.Pix^[K*3],Im^.Pix^[K*3+1],Im^.Pix^[K*3+2]);
      End;
   End
    Else Begin
     C:=CloneObj(O);
     If C^.Kind=K_BITMAP Then C^.Kind:=K_RECT;
     FlatObj(C,F,12,Cl);
     If Cl and(C^.FillKind<>FK_NONE)and(C^.FillCol>=0)and(C^.Kind<>K_BITMAP)Then
      RFill(F,PalR[C^.FillCol],PalG[C^.FillCol],PalB[C^.FillCol]);
     If(C^.OutCol>=0)or Not Cl Then Begin
      Rad:=RPx(Max(1,C^.OutW)) Div 2;
      If C^.OutCol>=0 Then K:=C^.OutCol Else K:=0;
      For I:=0 To F.CN-1 Do Begin
       S:=F.CS[I]; E:=FlatEnd(F,I);
       For Y:=S To E-1 Do
        RLine(RPx(F.P^[Y].X),RPx(F.P^[Y].Y),RPx(F.P^[Y+1].X),RPx(F.P^[Y+1].Y),Rad,PalR[K],PalG[K],PalB[K]);
       If Cl and(E>S)Then
        RLine(RPx(F.P^[E].X),RPx(F.P^[E].Y),RPx(F.P^[S].X),RPx(F.P^[S].Y),Rad,PalR[K],PalG[K],PalB[K]);
      End;
     End;
     FreeObj(C);
    End;
  End;
  O:=O^.Next;
 End;
 FlatFree(F);
 A:=0;
End;

Procedure RasterBegin;
Begin
 RDpi:=96;
 RW:=(PageW*RDpi) Div 254;
 RH:=(PageH*RDpi) Div 254;
 If RW<1 Then RW:=1;
 If RH<1 Then RH:=1;
 GetMem(RBuf,RW*RH*3);
End;

Procedure RasterEnd;
Begin
 FreeMem(RBuf,RW*RH*3);
End;

Function SaveBMP(Const Name:String):Boolean;
Var F:File;
    Row:Array[0..19999] of Byte;
    RB,Y,X,Sz,V:LongInt;
    Hd:Array[0..53] of Byte;
 Procedure L4(Pos,Val:LongInt);
 Begin
  Hd[Pos]:=Val And 255;
  Hd[Pos+1]:=(Val Shr 8) And 255;
  Hd[Pos+2]:=(Val Shr 16) And 255;
  Hd[Pos+3]:=(Val Shr 24) And 255;
 End;
Begin
 SaveBMP:=False;
 RasterBegin;
 If RW>6000 Then Begin RasterEnd; Exit; End;
 RenderPage(CurPage);
 Assign(F,Name);
 {$I-}Rewrite(F,1);{$I+}
 If IOResult<>0 Then Begin RasterEnd; Exit; End;
 RB:=((RW*3+3) Div 4)*4;
 Sz:=54+RB*RH;
 FillChar(Hd,SizeOf(Hd),0);
 Hd[0]:=Ord('B'); Hd[1]:=Ord('M');
 L4(2,Sz); L4(10,54); L4(14,40); L4(18,RW); L4(22,RH);
 Hd[26]:=1; Hd[28]:=24;
 L4(34,RB*RH); L4(38,3780); L4(42,3780);
 BlockWrite(F,Hd,54);
 For Y:=RH-1 DownTo 0 Do Begin
  FillChar(Row,RB,0);
  For X:=0 To RW-1 Do Begin
   V:=(Y*RW+X)*3;
   Row[X*3]:=RBuf^[V+2];
   Row[X*3+1]:=RBuf^[V+1];
   Row[X*3+2]:=RBuf^[V];
  End;
  BlockWrite(F,Row,RB);
 End;
 {$I-}Close(F);{$I+}
 SaveBMP:=IOResult=0;
 RasterEnd;
End;

Var
 CrcTab:Array[0..255] of LongInt;
 CrcReady:Boolean;

Procedure CrcInit;
Var N,K:Integer;
    C:LongInt;
Begin
 For N:=0 To 255 Do Begin
  C:=N;
  For K:=1 To 8 Do
   If(C And 1)<>0 Then C:=LongInt($EDB88320) Xor((C Shr 1) And $7FFFFFFF)
    Else C:=(C Shr 1) And $7FFFFFFF;
  CrcTab[N]:=C;
 End;
 CrcReady:=True;
End;

Function SavePNG(Const Name:String):Boolean;
Var F:File;
    Raw:PRB;
    RawLen,Pos,Y,X,Blk,N,I:LongInt;
    A,B:LongInt;
    Crc:LongInt;
    Idat:PRB;
    IdLen:LongInt;
 Procedure B4(V:LongInt);
 Var T:Array[0..3] of Byte;
 Begin
  T[0]:=(V Shr 24) And 255; T[1]:=(V Shr 16) And 255; T[2]:=(V Shr 8) And 255; T[3]:=V And 255;
  BlockWrite(F,T,4);
 End;
 Procedure CrcAdd(Var Data;Len:LongInt);
 Var P:PRB;
     K:LongInt;
 Begin
  P:=PRB(@Data);
  For K:=0 To Len-1 Do
   Crc:=CrcTab[(Crc Xor P^[K]) And 255] Xor((Crc Shr 8) And $FFFFFF);
 End;
 Procedure Chunk(Const Tag:String;Var Data;Len:LongInt);
 Var T:Array[0..3] of Byte;
     K:Integer;
 Begin
  B4(Len);
  For K:=0 To 3 Do T[K]:=Ord(Tag[K+1]);
  BlockWrite(F,T,4);
  Crc:=LongInt($FFFFFFFF);
  CrcAdd(T,4);
  If Len>0 Then Begin
   BlockWrite(F,Data,Len);
   CrcAdd(Data,Len);
  End;
  B4(Crc Xor LongInt($FFFFFFFF));
 End;
Var Sig:Array[0..7] of Byte;
    Ihdr:Array[0..12] of Byte;
    Z:Array[0..1] of Byte;
Begin
 SavePNG:=False;
 If Not CrcReady Then CrcInit;
 RasterBegin;
 If RW>4000 Then Begin RasterEnd; Exit; End;
 RenderPage(CurPage);
 { donnees brutes : un octet de filtre (0) par ligne }
 RawLen:=RH*(RW*3+1);
 GetMem(Raw,RawLen);
 Pos:=0;
 For Y:=0 To RH-1 Do Begin
  Raw^[Pos]:=0;
  Inc(Pos);
  Move(RBuf^[Y*RW*3],Raw^[Pos],RW*3);
  Inc(Pos,RW*3);
 End;
 { flux zlib en blocs "stockes" }
 IdLen:=2+((RawLen+65534) Div 65535)*5+RawLen+4;
 GetMem(Idat,IdLen);
 Idat^[0]:=$78; Idat^[1]:=$01;
 N:=2;
 Pos:=0;
 While Pos<RawLen Do Begin
  Blk:=RawLen-Pos;
  If Blk>65535 Then Blk:=65535;
  If Pos+Blk>=RawLen Then Idat^[N]:=1 Else Idat^[N]:=0;
  Idat^[N+1]:=Blk And 255; Idat^[N+2]:=(Blk Shr 8) And 255;
  Idat^[N+3]:=(Not Blk) And 255; Idat^[N+4]:=((Not Blk) Shr 8) And 255;
  Inc(N,5);
  Move(Raw^[Pos],Idat^[N],Blk);
  Inc(N,Blk);
  Inc(Pos,Blk);
 End;
 A:=1; B:=0;
 For I:=0 To RawLen-1 Do Begin
  A:=(A+Raw^[I]) Mod 65521;
  B:=(B+A) Mod 65521;
 End;
 Idat^[N]:=(B Shr 8) And 255; Idat^[N+1]:=B And 255;
 Idat^[N+2]:=(A Shr 8) And 255; Idat^[N+3]:=A And 255;
 Inc(N,4);
 Assign(F,Name);
 {$I-}Rewrite(F,1);{$I+}
 If IOResult<>0 Then Begin
  FreeMem(Raw,RawLen); FreeMem(Idat,IdLen); RasterEnd;
  Exit;
 End;
 Sig[0]:=137; Sig[1]:=80; Sig[2]:=78; Sig[3]:=71; Sig[4]:=13; Sig[5]:=10; Sig[6]:=26; Sig[7]:=10;
 BlockWrite(F,Sig,8);
 Ihdr[0]:=(RW Shr 24) And 255; Ihdr[1]:=(RW Shr 16) And 255; Ihdr[2]:=(RW Shr 8) And 255; Ihdr[3]:=RW And 255;
 Ihdr[4]:=(RH Shr 24) And 255; Ihdr[5]:=(RH Shr 16) And 255; Ihdr[6]:=(RH Shr 8) And 255; Ihdr[7]:=RH And 255;
 Ihdr[8]:=8; Ihdr[9]:=2; Ihdr[10]:=0; Ihdr[11]:=0; Ihdr[12]:=0;
 Chunk('IHDR',Ihdr,13);
 Chunk('IDAT',Idat^,N);
 Chunk('IEND',Z,0);
 {$I-}Close(F);{$I+}
 SavePNG:=IOResult=0;
 FreeMem(Raw,RawLen);
 FreeMem(Idat,IdLen);
 RasterEnd;
 X:=0;
End;

{ Exporte selon l'extension ; Mode : couleur (0 RVB, 1 CMJN, 6 separations) }
Function SaveVector(Const Name:String;Mode:Integer):Boolean;
Var E,B:String;
    I:Integer;
    Ok:Boolean;
    Pl:String;
Begin
 E:=ExtOf(Name);
 SaveVector:=False;
 If E='.DXF' Then Begin SaveVector:=SaveDXF(Name); Exit; End;
 If E='.WMF' Then Begin SaveVector:=SaveWMF(Name); Exit; End;
 If E='.BMP' Then Begin SaveVector:=SaveBMP(Name); Exit; End;
 If E='.PNG' Then Begin SaveVector:=SavePNG(Name); Exit; End;
 If Mode=6 Then Begin
  Ok:=True;
  B:=Copy(Name,1,Length(Name)-Length(E));
  For I:=2 To 5 Do Begin
   Pl:=Copy('CMJN',I-1,1);
   If E='.PDF' Then Ok:=Ok and SavePDF(B+'_'+Pl+E,I)
    Else Ok:=Ok and SaveEPS(B+'_'+Pl+E,I);
  End;
  SaveVector:=Ok;
  Exit;
 End;
 If E='.PDF' Then SaveVector:=SavePDF(Name,Mode)
  Else SaveVector:=SaveEPS(Name,Mode);
End;

{$ELSE}
Function SaveVector(Const Name:String;Mode:Integer):Boolean;
Begin
 SaveVector:=False;
End;
{$ENDIF}

{ Exporte sans les objets non imprimables ni ceux des autres pages }
Function SaveFiltered(Const Name:String;Svg:Boolean):Boolean;
Var P,Nx:PObj;
    Any:Boolean;
    Snap:PSnap;
Begin
 Any:=False;
 P:=ObjHead;
 While P<>NIL Do Begin
  If Not ObjPrintable(P)Then Any:=True;
  P:=P^.Next;
 End;
 Snap:=NIL;
 If Any Then Begin
  Snap:=TakeSnap(False);
  P:=ObjHead;
  While P<>NIL Do Begin
   Nx:=P^.Next;
   If Not ObjPrintable(P)Then DeleteObj(P);
   P:=Nx;
  End;
 End;
 If Svg Then SaveFiltered:=SaveSVG(Name) Else SaveFiltered:=SaveCDR9(Name);
 If Any Then RestoreSnap(Snap);
End;

Function SaveAny(Const Name:String):Boolean;
Var E:String;
Begin
 E:=ExtOf(Name);
 If E='.SVG' Then SaveAny:=SaveFiltered(Name,True)
  Else If E='.CD9' Then SaveAny:=SaveFiltered(Name,False)
  Else If(E='.PDF')or(E='.EPS')or(E='.PS')or(E='.DXF')or(E='.WMF')or(E='.BMP')or(E='.PNG')Then
   SaveAny:=SaveVector(Name,ExpMode)
  Else SaveAny:=SaveCDR(Name);
End;

{ ------------------------------------------------------------------ }
{ Lecture des fichiers CorelDRAW 5/6/7/8/9 (conteneur RIFF)         }
{                                                                    }
{ Structure observee dans les fichiers de CorelDRAW 9 :              }
{  RIFF "CDR8"/"CDR9"                                                }
{   vrsn, DISP (apercu DIB), LIST INFO                               }
{   LIST cmpr : en-tete (taille comprimee, taille decomprimee,       }
{     taille du bloc d'index, taille de l'index decomprime), puis    }
{     "CPng",1,4 + flux zlib des donnees, puis "CPng",1,4 + flux     }
{     zlib de la table des tailles de blocs (tableau de LongInt).    }
{   Les donnees decomprimees sont une suite de chunks RIFF dont le   }
{   champ "taille" est un INDEX dans la table des blocs.             }
{   doc : mcfg (dimensions de page), filt/fild (remplissages),       }
{         otlt/outl (contours), stlt (styles)                        }
{   page > gobj > layr > lgob > loda ; obj > lgob > loda + trfl/trfd }
{   loda : en-tete (taille, nb d'arguments, table des offsets, table }
{          des types, type d'objet) puis les arguments ; la liste de }
{          points est ( n:Word; 0:Word; (x,y:LongInt)*n; types:n )   }
{   Unites : 1/254000 de pouce, origine au centre, Y vers le haut.   }
{ CorelDRAW 5 ('CDR5', unite = 1/1000 pouce) : meme arbre de chunks,   }
{ mais en-tetes loda/trfd en 16 bits, points en entiers 16 bits,      }
{ enregistrements de texte de 8 octets (avance, FFFF, caractere, 9).  }
{ CorelDRAW 6 ('cdr6') : meme structure sans compression, tags 'fill'  }
{ (au lieu de 'fild'), dimensions de page en +28/+32 de 'mcfg'.       }
{ Seuls les objets vectoriels sont importes (le texte, les bitmaps   }
{ et les effets ne sont pas relus).                                  }
{ ------------------------------------------------------------------ }

{$IFNDEF FPC}
Function LoadCDR9(Const Name:String):Boolean;
Begin
 C9Info:='Lecture CorelDRAW 9 : Free Pascal requis';
 LoadCDR9:=False;
End;
{$ELSE}

Const
 HASH_N=8191;
 LBase:Array[0..28] of Integer=(3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258);
 LExt:Array[0..28] of Integer=(0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0);
 DBase:Array[0..29] of Integer=(1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
 DExt:Array[0..29] of Integer=(0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13);
 CLOrder:Array[0..18] of Integer=(16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15);

Type
 TBig=Array[0..1999999999] of Byte;
 PBig=^TBig;
 TLongs=Array[0..16777215] of LongInt;
 PLongs=^TLongs;
 THuff=Record
  Cnt:Array[0..15] of LongInt;
  Sym:Array[0..287] of Integer;
 End;
 TLens=Array[0..319] of Integer;
 TFillRec=Record
  Id:LongInt;
  Kind:Byte;
  Special:Boolean;
  C1,C2:Integer;
  GX,GY:ShortInt;
  Bmp,TW,TH:LongInt;
 End;
 TOutlRec=Record
  Id:LongInt;
  W:LongInt;
  C:Integer;
 End;
 PFillTab=^TFillTab;
 TFillTab=Array[0..HASH_N-1] of TFillRec;
 POutlTab=^TOutlTab;
 TOutlTab=Array[0..HASH_N-1] of TOutlRec;

Var
 { Etat de l'inflateur }
 InfIn,InfOut:PBig;
 InfInLen,InfInPos,InfOutLen,InfOutPos,InfBuf:LongInt;
 InfCnt:Integer;
 InfBad:Boolean;
 FixedLit,FixedDist:THuff;
 FixedReady:Boolean;
 { Donnees du document }
 FileBuf,Dat:PBig;
 DatLen,BlkN:LongInt;
 Blk:PLongs;
 FillTab:PFillTab;
 OutlTab:POutlTab;
 SKeyF,SValF,SKeyO,SValO:Array[0..1023] of LongInt;
 SNF,SNO:Integer;
 StyOff,StyLen:LongInt;
 { Etat de l'analyse }
 CurGroup:Integer;
 PagesDone:Integer;
 CurPageSkip,SkipLayer,C9Full:Boolean;
 PendBody,PendSz:LongInt;
 PendValid,HaveTrf,OwnExport:Boolean;
 C9Ver:Integer;
 C9Old:Boolean;
 CoordK:Double;
 Trf:Array[0..5] of Double;
 SkipText,SkipBmp,SkipOther,SkipFx:Integer;
 { Sous-chemin en cours de construction }
 SubP:Array[0..7999] of TPt;
 SubN:Integer;
 SubAllLines,SubClosed:Boolean;
 { Courbe composee en cours : sous-chemins deja termines de l'objet }
 CompP:Array[0..7999] of TPt;
 CompN,CompCnt:Integer;
 CompLines,CompClosed:Boolean;
 PendC:Array[0..1] of TPt;
 PendCnt:Integer;
 tFillKind:Byte;
 tGX,tGY:ShortInt;
 tImg:Integer;
 tTW,tTH:LongInt;
 tF1,tF2,tOut:Integer;
 tW:LongInt;
 tGroup:Integer;

{ ---------------------------- Inflate ------------------------------ }

Function InfBits(Need:Integer):LongInt;
Var V:LongInt;
Begin
 V:=InfBuf;
 While InfCnt<Need Do Begin
  If InfInPos>=InfInLen Then Begin
   InfBad:=True;
   InfBits:=0;
   Exit;
  End;
  V:=V Or (LongInt(InfIn^[InfInPos]) Shl InfCnt);
  Inc(InfInPos);
  Inc(InfCnt,8);
 End;
 InfBuf:=V Shr Need;
 Dec(InfCnt,Need);
 InfBits:=V And ((LongInt(1) Shl Need)-1);
End;

Function InfBuild(Var H:THuff;Var L:TLens;Off,N:Integer):LongInt;
Var S,Len:Integer;
    Left:LongInt;
    Offs:Array[0..15] of Integer;
Begin
 For Len:=0 To 15 Do H.Cnt[Len]:=0;
 For S:=0 To N-1 Do Inc(H.Cnt[L[Off+S]]);
 If H.Cnt[0]=N Then Begin
  InfBuild:=0;
  Exit;
 End;
 Left:=1;
 For Len:=1 To 15 Do Begin
  Left:=Left Shl 1;
  Left:=Left-H.Cnt[Len];
  If Left<0 Then Begin
   InfBuild:=Left;
   Exit;
  End;
 End;
 Offs[1]:=0;
 For Len:=1 To 14 Do Offs[Len+1]:=Offs[Len]+H.Cnt[Len];
 For S:=0 To N-1 Do
  If L[Off+S]<>0 Then Begin
   H.Sym[Offs[L[Off+S]]]:=S;
   Inc(Offs[L[Off+S]]);
  End;
 InfBuild:=Left;
End;

Function InfDecode(Var H:THuff):Integer;
Var Code,First,Index,Count:LongInt;
    Len:Integer;
Begin
 Code:=0; First:=0; Index:=0;
 For Len:=1 To 15 Do Begin
  Code:=Code Or InfBits(1);
  If InfBad Then Break;
  Count:=H.Cnt[Len];
  If Code-Count<First Then Begin
   InfDecode:=H.Sym[Index+(Code-First)];
   Exit;
  End;
  Index:=Index+Count;
  First:=(First+Count) Shl 1;
  Code:=Code Shl 1;
 End;
 InfBad:=True;
 InfDecode:=-1;
End;

Procedure InfCodes(Var Lc,Dc:THuff);
Var Sym,Len,Dist:LongInt;
Begin
 Repeat
  Sym:=InfDecode(Lc);
  If InfBad Then Exit;
  If Sym<256 Then Begin
   If InfOutPos>=InfOutLen Then Begin InfBad:=True; Exit; End;
   InfOut^[InfOutPos]:=Sym;
   Inc(InfOutPos);
  End
   Else
  If Sym>256 Then Begin
   Sym:=Sym-257;
   If Sym>=29 Then Begin InfBad:=True; Exit; End;
   Len:=LBase[Sym]+InfBits(LExt[Sym]);
   Sym:=InfDecode(Dc);
   If InfBad or(Sym<0)or(Sym>=30)Then Begin InfBad:=True; Exit; End;
   Dist:=DBase[Sym]+InfBits(DExt[Sym]);
   If InfBad or(Dist>InfOutPos)or(InfOutPos+Len>InfOutLen)Then Begin InfBad:=True; Exit; End;
   While Len>0 Do Begin
    InfOut^[InfOutPos]:=InfOut^[InfOutPos-Dist];
    Inc(InfOutPos);
    Dec(Len);
   End;
  End;
 Until Sym=256;
End;

Procedure InfStored;
Var Len,Nlen:LongInt;
Begin
 InfBuf:=0;
 InfCnt:=0;
 If InfInPos+4>InfInLen Then Begin InfBad:=True; Exit; End;
 Len:=InfIn^[InfInPos]+256*InfIn^[InfInPos+1];
 Nlen:=InfIn^[InfInPos+2]+256*InfIn^[InfInPos+3];
 Inc(InfInPos,4);
 If(Len<>(Not Nlen)And $FFFF)or(InfInPos+Len>InfInLen)or(InfOutPos+Len>InfOutLen)Then Begin
  InfBad:=True;
  Exit;
 End;
 Move(InfIn^[InfInPos],InfOut^[InfOutPos],Len);
 Inc(InfInPos,Len);
 Inc(InfOutPos,Len);
End;

Procedure InfFixed;
Var L:TLens;
    S:Integer;
Begin
 If Not FixedReady Then Begin
  For S:=0 To 143 Do L[S]:=8;
  For S:=144 To 255 Do L[S]:=9;
  For S:=256 To 279 Do L[S]:=7;
  For S:=280 To 287 Do L[S]:=8;
  InfBuild(FixedLit,L,0,288);
  For S:=0 To 29 Do L[S]:=5;
  InfBuild(FixedDist,L,0,30);
  FixedReady:=True;
 End;
 InfCodes(FixedLit,FixedDist);
End;

Procedure InfDynamic;
Var Nlen,Ndist,Ncode,Idx,Sym,Rep,Prev,I:Integer;
    L:TLens;
    Lc,Dc:THuff;
    Err:LongInt;
Begin
 Nlen:=InfBits(5)+257;
 Ndist:=InfBits(5)+1;
 Ncode:=InfBits(4)+4;
 If InfBad or(Nlen>286)or(Ndist>30)Then Begin InfBad:=True; Exit; End;
 FillChar(L,SizeOf(L),0);
 For Idx:=0 To Ncode-1 Do L[CLOrder[Idx]]:=InfBits(3);
 Err:=InfBuild(Lc,L,0,19);
 If InfBad or(Err<>0)Then Begin InfBad:=True; Exit; End;
 Idx:=0;
 FillChar(L,SizeOf(L),0);
 While Idx<Nlen+Ndist Do Begin
  Sym:=InfDecode(Lc);
  If InfBad Then Exit;
  If Sym<16 Then Begin
   L[Idx]:=Sym;
   Inc(Idx);
  End
   Else Begin
    Prev:=0;
    If Sym=16 Then Begin
     If Idx=0 Then Begin InfBad:=True; Exit; End;
     Prev:=L[Idx-1];
     Rep:=3+InfBits(2);
    End
     Else
    If Sym=17 Then Rep:=3+InfBits(3)
     Else Rep:=11+InfBits(7);
    If Idx+Rep>Nlen+Ndist Then Begin InfBad:=True; Exit; End;
    For I:=1 To Rep Do Begin
     L[Idx]:=Prev;
     Inc(Idx);
    End;
   End;
 End;
 Err:=InfBuild(Lc,L,0,Nlen);
 If(Err<0)or((Err>0)and(Nlen-Lc.Cnt[0]<>1))Then Begin InfBad:=True; Exit; End;
 Err:=InfBuild(Dc,L,Nlen,Ndist);
 If(Err<0)or((Err>0)and(Ndist-Dc.Cnt[0]<>1))Then Begin InfBad:=True; Exit; End;
 InfCodes(Lc,Dc);
End;

{ Decompresse un flux zlib (2 octets d'en-tete + deflate) }
Function Inflate(Src:PBig;SrcLen:LongInt;Dst:PBig;DstLen:LongInt):Boolean;
Var Last,Typ:LongInt;
Begin
 InfIn:=Src;
 InfInLen:=SrcLen;
 InfInPos:=2;
 InfOut:=Dst;
 InfOutLen:=DstLen;
 InfOutPos:=0;
 InfBuf:=0;
 InfCnt:=0;
 InfBad:=False;
 If SrcLen<3 Then Begin
  Inflate:=False;
  Exit;
 End;
 Repeat
  Last:=InfBits(1);
  Typ:=InfBits(2);
  If InfBad Then Break;
  Case Typ Of
   0:InfStored;
   1:InfFixed;
   2:InfDynamic;
  Else InfBad:=True;
  End;
 Until(Last=1)or InfBad;
 Inflate:=Not InfBad;
End;

{ ------------------------------------------------------------------ }
{ Importations : DXF, EPS/PS, PDF, WMF, BMP, PCX, PNG                  }
{ ------------------------------------------------------------------ }

Var
 IBuf:PBig;
 ILen:LongInt;
 INew:LongInt;     { premier rang des objets importes }
 INewDoc:Boolean;

Function ReadWhole(Const Name:String):Boolean;
Var F:File;
    Old:Byte;
Begin
 ReadWhole:=False;
 IBuf:=NIL;
 ILen:=0;
 Old:=FileMode;
 FileMode:=0;
 Assign(F,Name);
 {$I-}Reset(F,1);{$I+}
 FileMode:=Old;
 If IOResult<>0 Then Exit;
 ILen:=FileSize(F);
 If(ILen<4)or(ILen>80000000)Then Begin
  Close(F);
  Exit;
 End;
 GetMem(IBuf,ILen+8);
 FillChar(IBuf^,ILen+8,0);
 BlockRead(F,IBuf^,ILen);
 Close(F);
 ReadWhole:=True;
End;

Procedure FreeWhole;
Begin
 If IBuf<>NIL Then FreeMem(IBuf,ILen+8);
 IBuf:=NIL;
End;

Function IB(O:LongInt):LongInt;
Begin
 If(O<0)or(O>=ILen)Then IB:=0 Else IB:=IBuf^[O];
End;

Function IW(O:LongInt):LongInt;
Begin
 IW:=IB(O)+IB(O+1)*256;
End;

Function IWs(O:LongInt):LongInt;
Var V:LongInt;
Begin
 V:=IW(O);
 If V>=32768 Then V:=V-65536;
 IWs:=V;
End;

Function IL(O:LongInt):LongInt;
Begin
 IL:=IW(O)+(IW(O+2) Shl 16);
End;

{ Echelle et recentrage des objets importes depuis le rang INew : aucune
  mise a l'echelle si Fit est faux, sinon reduction pour tenir dans la page }
Procedure NormalizeNew(Sc:Double;Fit:Boolean);
Var I:LongInt;
    O:PObj;
    X1,Y1,X2,Y2,A,B,C,D:LongInt;
    First:Boolean;
    F,W,H:Double;
    K:Integer;
Begin
 If ObjCount<=INew Then Exit;
 First:=True;
 X1:=0; Y1:=0; X2:=0; Y2:=0;
 For I:=INew To ObjCount-1 Do Begin
  O:=ObjAt(I);
  ObjBBox(O,A,B,C,D);
  If First Then Begin X1:=A; Y1:=B; X2:=C; Y2:=D; First:=False; End
   Else Begin
    If A<X1 Then X1:=A;
    If B<Y1 Then Y1:=B;
    If C>X2 Then X2:=C;
    If D>Y2 Then Y2:=D;
   End;
 End;
 F:=Sc;
 If Fit Then Begin
  W:=(X2-X1)*F;
  If W>PageW-400 Then F:=F*(PageW-400)/W;
  H:=(Y2-Y1)*F;
  If H>PageH-400 Then F:=F*(PageH-400)/H;
 End;
 For I:=INew To ObjCount-1 Do Begin
  O:=ObjAt(I);
  For K:=0 To O^.N-1 Do
   If O^.Pts^[K].X<>BRK Then Begin
    O^.Pts^[K].X:=Round((O^.Pts^[K].X-X1)*F)+200;
    O^.Pts^[K].Y:=Round((O^.Pts^[K].Y-Y1)*F)+200;
   End;
  If O^.Kind=K_TEXT Then O^.TextSize:=Clamp(Round(O^.TextSize*F),20,2000);
  If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)Then ObjNormalize2(O);
 End;
 { dessin plus grand que la page d'un nouveau document : on agrandit la page }
 If INewDoc and Not Fit Then Begin
  For I:=INew To ObjCount-1 Do Begin
   ObjBBox(ObjAt(I),A,B,C,D);
   If C+200>PageW Then PageW:=Min(C+200,9000);
   If D+200>PageH Then PageH:=Min(D+200,9000);
  End;
 End;
End;

Function ImpColor(R,G,B:LongInt):Integer;
Begin
 ImpColor:=AddPalColor(Clamp(R,0,255),Clamp(G,0,255),Clamp(B,0,255));
End;

{ ------------------------- images ----------------------------------- }

{ Ajoute un bitmap de W x H points (RVB, ligne du haut en premier) }
Function AddImageBuf(W,H:LongInt;Pix,Alp:PBig):Boolean;
Var DW,DH,X,Y,SX,SY,K,N:LongInt;
    I:Integer;
    O:PObj;
    WU,HU:LongInt;
    F:Double;
Begin
 AddImageBuf:=False;
 DW:=W; DH:=H;
 If(DW>IMG_SIDE)or(DH>IMG_SIDE)Then Begin
  If DW>=DH Then Begin DH:=(DH*IMG_SIDE) Div DW; DW:=IMG_SIDE; End
   Else Begin DW:=(DW*IMG_SIDE) Div DH; DH:=IMG_SIDE; End;
 End;
 If DW<1 Then DW:=1;
 If DH<1 Then DH:=1;
 ImgPalSetup;
 I:=ImgNew(DW,DH,Alp<>NIL);
 If I=0 Then Exit;
 For Y:=0 To DH-1 Do Begin
  SY:=(Y*H) Div DH;
  For X:=0 To DW-1 Do Begin
   SX:=(X*W) Div DW;
   K:=SY*W+SX;
   N:=Y*DW+X;
   Imgs[I]^.Pix^[N*3]:=Pix^[K*3];
   Imgs[I]^.Pix^[N*3+1]:=Pix^[K*3+1];
   Imgs[I]^.Pix^[N*3+2]:=Pix^[K*3+2];
   If Alp<>NIL Then Imgs[I]^.A^[N]:=Alp^[K];
  End;
 End;
 ImgAverage(I);
 WU:=(W*254) Div 96;
 HU:=(H*254) Div 96;
 F:=1;
 If WU>PageW-400 Then F:=(PageW-400)/WU;
 If HU*F>PageH-400 Then F:=(PageH-400)/HU;
 WU:=Round(WU*F); HU:=Round(HU*F);
 If WU<10 Then WU:=10;
 If HU<10 Then HU:=10;
 O:=NewObj(K_BITMAP,2);
 O^.Closed:=True;
 O^.Pts^[0].X:=200; O^.Pts^[0].Y:=200;
 O^.Pts^[1].X:=200+WU; O^.Pts^[1].Y:=200+HU;
 O^.Img:=I;
 O^.FillKind:=FK_SOLID;
 O^.FillCol:=NearestColor(Imgs[I]^.AR,Imgs[I]^.AG,Imgs[I]^.AB);
 O^.OutCol:=-1;
 O^.OutW:=1;
 AddObj(O);
 AddImageBuf:=True;
End;

Function LoadBMPFile:Boolean;
Var Off,Hs,W,H,Bpp,Comp,NC,Pal,RB,X,Y,Row,P,V,Idx:LongInt;
    Pix:PBig;
    Top:Boolean;
Begin
 LoadBMPFile:=False;
 If(IB(0)<>Ord('B'))or(IB(1)<>Ord('M'))Then Exit;
 Off:=IL(10);
 Hs:=IL(14);
 If Hs<40 Then Exit;
 W:=IL(18);
 H:=IL(22);
 Top:=H<0;
 If Top Then H:=-H;
 Bpp:=IW(28);
 Comp:=IL(30);
 NC:=IL(46);
 If(W<1)or(H<1)or(W>20000)or(H>20000)Then Exit;
 If(Comp<>0)and Not((Comp=3)and((Bpp=32)or(Bpp=16)))Then Exit;
 If Not(Bpp in [1,4,8,24,32])Then Exit;
 Pal:=14+Hs;
 If(Bpp<=8)and(NC=0)Then NC:=1 Shl Bpp;
 RB:=((W*Bpp+31) Div 32)*4;
 If Off+RB*H>ILen+3 Then Exit;
 GetMem(Pix,W*H*3);
 For Y:=0 To H-1 Do Begin
  If Top Then Row:=Y Else Row:=H-1-Y;
  P:=Off+Row*RB;
  For X:=0 To W-1 Do Begin
   Case Bpp Of
    24:Begin
     Pix^[(Y*W+X)*3]:=IB(P+X*3+2);
     Pix^[(Y*W+X)*3+1]:=IB(P+X*3+1);
     Pix^[(Y*W+X)*3+2]:=IB(P+X*3);
    End;
    32:Begin
     Pix^[(Y*W+X)*3]:=IB(P+X*4+2);
     Pix^[(Y*W+X)*3+1]:=IB(P+X*4+1);
     Pix^[(Y*W+X)*3+2]:=IB(P+X*4);
    End;
   Else Begin
    Case Bpp Of
     8:Idx:=IB(P+X);
     4:Begin V:=IB(P+X Div 2); If Odd(X)Then Idx:=V And 15 Else Idx:=V Shr 4; End;
    Else Begin V:=IB(P+X Div 8); Idx:=(V Shr (7-(X And 7))) And 1; End;
    End;
    Pix^[(Y*W+X)*3]:=IB(Pal+Idx*4+2);
    Pix^[(Y*W+X)*3+1]:=IB(Pal+Idx*4+1);
    Pix^[(Y*W+X)*3+2]:=IB(Pal+Idx*4);
   End;
   End;
  End;
 End;
 LoadBMPFile:=AddImageBuf(W,H,Pix,NIL);
 FreeMem(Pix,W*H*3);
End;

Function LoadPCXFile:Boolean;
Var W,H,Planes,Bpl,Bpp,X,Y,P,N,C,K,L:LongInt;
    Pix,Ln:PBig;
    PalAt:LongInt;
Begin
 LoadPCXFile:=False;
 If(IB(0)<>10)or(IB(2)<>1)Then Exit;
 Bpp:=IB(3);
 W:=IW(8)-IW(4)+1;
 H:=IW(10)-IW(6)+1;
 Planes:=IB(65);
 Bpl:=IW(66);
 If(W<1)or(H<1)or(W>20000)or(H>20000)Then Exit;
 If Not(((Bpp=8)and((Planes=1)or(Planes=3)))or((Bpp=1)and(Planes=1)))Then Exit;
 GetMem(Pix,W*H*3);
 GetMem(Ln,Bpl*Planes+260);
 P:=128;
 PalAt:=ILen-769;
 For Y:=0 To H-1 Do Begin
  N:=0;
  While N<Bpl*Planes Do Begin
   C:=IB(P);
   Inc(P);
   If(C And $C0)=$C0 Then Begin
    K:=C And $3F;
    C:=IB(P);
    Inc(P);
   End
    Else K:=1;
   While(K>0)and(N<Bpl*Planes+250)Do Begin
    Ln^[N]:=C;
    Inc(N);
    Dec(K);
   End;
   If P>ILen Then Break;
  End;
  For X:=0 To W-1 Do Begin
   If Planes=3 Then Begin
    Pix^[(Y*W+X)*3]:=Ln^[X];
    Pix^[(Y*W+X)*3+1]:=Ln^[Bpl+X];
    Pix^[(Y*W+X)*3+2]:=Ln^[2*Bpl+X];
   End
    Else If Bpp=8 Then Begin
     If IB(PalAt)=12 Then L:=PalAt+1+Ln^[X]*3 Else L:=-1;
     If L>=0 Then Begin
      Pix^[(Y*W+X)*3]:=IB(L); Pix^[(Y*W+X)*3+1]:=IB(L+1); Pix^[(Y*W+X)*3+2]:=IB(L+2);
     End
      Else Begin
       Pix^[(Y*W+X)*3]:=Ln^[X]; Pix^[(Y*W+X)*3+1]:=Ln^[X]; Pix^[(Y*W+X)*3+2]:=Ln^[X];
      End;
    End
     Else Begin
      If((Ln^[X Div 8] Shr (7-(X And 7))) And 1)=0 Then L:=0 Else L:=255;
      Pix^[(Y*W+X)*3]:=L; Pix^[(Y*W+X)*3+1]:=L; Pix^[(Y*W+X)*3+2]:=L;
     End;
  End;
 End;
 LoadPCXFile:=AddImageBuf(W,H,Pix,NIL);
 FreeMem(Pix,W*H*3);
 FreeMem(Ln,Bpl*Planes+260);
End;

Function LoadPNGFile:Boolean;
Var Pos,Len,W,H,Depth,CT,Chans,Bpp,RB,Cnt,Y,X,I,K,Cap,A,B,C,Pa,PB,PC,Pp:LongInt;
    Tag:String;
    Comp,Raw,Pix,Alp:PBig;
    Pl:Array[0..767] of Byte;
    Tr:Array[0..255] of Byte;
    NPl,NTr:LongInt;
    HasA:Boolean;
    V:LongInt;
    Ok:Boolean;
    PrevRow:LongInt;
 Function Sample(Row,Col,Ch:LongInt):LongInt;
 Var O,Bits:LongInt;
 Begin
  If Depth=8 Then Sample:=Raw^[Row*(RB+1)+1+Col*Chans+Ch]
  Else If Depth=16 Then Sample:=Raw^[Row*(RB+1)+1+(Col*Chans+Ch)*2]
  Else Begin
   Bits:=Col*Depth;
   O:=Raw^[Row*(RB+1)+1+(Bits Shr 3)];
   Sample:=(O Shr (8-Depth-(Bits And 7))) And ((1 Shl Depth)-1);
  End;
 End;
Begin
 LoadPNGFile:=False;
 If(IB(0)<>137)or(IB(1)<>80)or(IB(2)<>78)or(IB(3)<>71)Then Exit;
 Pos:=8;
 W:=0; H:=0; NPl:=0; NTr:=0; Cnt:=0;
 GetMem(Comp,ILen+8);
 FillChar(Tr,SizeOf(Tr),255);
 While Pos+8<=ILen Do Begin
  Len:=(IB(Pos) Shl 24)+(IB(Pos+1) Shl 16)+(IB(Pos+2) Shl 8)+IB(Pos+3);
  Tag:=Chr(IB(Pos+4))+Chr(IB(Pos+5))+Chr(IB(Pos+6))+Chr(IB(Pos+7));
  If(Len<0)or(Pos+12+Len>ILen+4)Then Break;
  If Tag='IHDR' Then Begin
   W:=(IB(Pos+8) Shl 24)+(IB(Pos+9) Shl 16)+(IB(Pos+10) Shl 8)+IB(Pos+11);
   H:=(IB(Pos+12) Shl 24)+(IB(Pos+13) Shl 16)+(IB(Pos+14) Shl 8)+IB(Pos+15);
   Depth:=IB(Pos+16);
   CT:=IB(Pos+17);
   If IB(Pos+20)<>0 Then Begin FreeMem(Comp,ILen+8); Exit; End;
  End
   Else If Tag='PLTE' Then Begin
    NPl:=Len Div 3;
    If NPl>256 Then NPl:=256;
    For I:=0 To NPl*3-1 Do Pl[I]:=IB(Pos+8+I);
   End
   Else If Tag='tRNS' Then Begin
    NTr:=Len;
    If NTr>256 Then NTr:=256;
    For I:=0 To NTr-1 Do Tr[I]:=IB(Pos+8+I);
   End
   Else If Tag='IDAT' Then Begin
    Move(IBuf^[Pos+8],Comp^[Cnt],Len);
    Inc(Cnt,Len);
   End
   Else If Tag='IEND' Then Break;
  Pos:=Pos+12+Len;
 End;
 If(W<1)or(H<1)or(W>20000)or(H>20000)or(Cnt<8)Then Begin FreeMem(Comp,ILen+8); Exit; End;
 Case CT Of
  0:Chans:=1;
  2:Chans:=3;
  3:Chans:=1;
  4:Chans:=2;
  6:Chans:=4;
 Else Begin FreeMem(Comp,ILen+8); Exit; End;
 End;
 If Not(Depth in [1,2,4,8,16])Then Begin FreeMem(Comp,ILen+8); Exit; End;
 RB:=(W*Chans*Depth+7) Div 8;
 Bpp:=(Chans*Depth+7) Div 8;
 Cap:=H*(RB+1);
 GetMem(Raw,Cap+8);
 Ok:=Inflate(Comp,Cnt,Raw,Cap);
 FreeMem(Comp,ILen+8);
 If(Not Ok)and(InfOutPos<Cap)Then Begin FreeMem(Raw,Cap+8); Exit; End;
 { filtres }
 For Y:=0 To H-1 Do Begin
  K:=Raw^[Y*(RB+1)];
  For X:=0 To RB-1 Do Begin
   I:=Y*(RB+1)+1+X;
   If X>=Bpp Then A:=Raw^[I-Bpp] Else A:=0;
   If Y>0 Then B:=Raw^[I-(RB+1)] Else B:=0;
   If(Y>0)and(X>=Bpp)Then C:=Raw^[I-(RB+1)-Bpp] Else C:=0;
   Case K Of
    1:Raw^[I]:=(Raw^[I]+A) And 255;
    2:Raw^[I]:=(Raw^[I]+B) And 255;
    3:Raw^[I]:=(Raw^[I]+((A+B) Shr 1)) And 255;
    4:Begin
     Pp:=A+B-C;
     Pa:=Abs(Pp-A); PB:=Abs(Pp-B); PC:=Abs(Pp-C);
     If(Pa<=PB)and(Pa<=PC)Then V:=A Else If PB<=PC Then V:=B Else V:=C;
     Raw^[I]:=(Raw^[I]+V) And 255;
    End;
   End;
  End;
 End;
 HasA:=(CT=4)or(CT=6)or((CT=3)and(NTr>0));
 GetMem(Pix,W*H*3);
 Alp:=NIL;
 If HasA Then GetMem(Alp,W*H);
 For Y:=0 To H-1 Do
  For X:=0 To W-1 Do Begin
   I:=(Y*W+X)*3;
   Case CT Of
    0:Begin
     V:=Sample(Y,X,0);
     If Depth<8 Then V:=V*255 Div ((1 Shl Depth)-1);
     Pix^[I]:=V; Pix^[I+1]:=V; Pix^[I+2]:=V;
    End;
    2,6:Begin
     Pix^[I]:=Sample(Y,X,0); Pix^[I+1]:=Sample(Y,X,1); Pix^[I+2]:=Sample(Y,X,2);
     If CT=6 Then Alp^[Y*W+X]:=Sample(Y,X,3);
    End;
    3:Begin
     V:=Sample(Y,X,0);
     If V>=NPl Then V:=0;
     Pix^[I]:=Pl[V*3]; Pix^[I+1]:=Pl[V*3+1]; Pix^[I+2]:=Pl[V*3+2];
     If HasA Then Alp^[Y*W+X]:=Tr[V];
    End;
   Else Begin
    V:=Sample(Y,X,0);
    If Depth<8 Then V:=V*255 Div ((1 Shl Depth)-1);
    Pix^[I]:=V; Pix^[I+1]:=V; Pix^[I+2]:=V;
    Alp^[Y*W+X]:=Sample(Y,X,1);
   End;
   End;
  End;
 FreeMem(Raw,Cap+8);
 LoadPNGFile:=AddImageBuf(W,H,Pix,Alp);
 FreeMem(Pix,W*H*3);
 If Alp<>NIL Then FreeMem(Alp,W*H);
 PrevRow:=0;
End;

{ ------------------------------ DXF --------------------------------- }

Function AciToPal(C:Integer):Integer;
Begin
 Case C Of
  1:AciToPal:=ImpColor(255,0,0);
  2:AciToPal:=ImpColor(255,255,0);
  3:AciToPal:=ImpColor(0,255,0);
  4:AciToPal:=ImpColor(0,255,255);
  5:AciToPal:=ImpColor(0,0,255);
  6:AciToPal:=ImpColor(255,0,255);
  8:AciToPal:=ImpColor(128,128,128);
  9:AciToPal:=ImpColor(192,192,192);
 Else AciToPal:=0;
 End;
End;

Function Raw1000(V:Double):LongInt;
Begin
 If V>1000000 Then V:=1000000;
 If V<-1000000 Then V:=-1000000;
 Raw1000:=Round(V*1000);
End;

Function LoadDXFFile(Const Name:String):Boolean;
Const MV=3000;
Var T:Text;
    L1,L2:String;
    Code,Cd,I:Integer;
    Sec,Cur,Lay,Txt:String;
    InEnt,InPoly:Boolean;
    VX,VY:Array[0..MV-1] of Double;
    PVX,PVY:Array[0..MV-1] of Double;
    VN,PVN,PFlags,Flags,Col,PCol:Integer;
    X2,Y2,Rad,A1,A2,Hgt,Ratio,V:Double;
    LN:Integer;
    LyN:Array[1..LAYER_N] of String[16];
 Function LayerIdx(Const S:String):Integer;
 Var K:Integer;
 Begin
  For K:=1 To LN Do If LyN[K]=S Then Begin LayerIdx:=K; Exit; End;
  If LN<LAYER_N Then Begin
   Inc(LN);
   LyN[LN]:=Copy(S,1,16);
   LayerName[LN]:=LyN[LN];
   LayerIdx:=LN;
  End
   Else LayerIdx:=LAYER_N;
 End;
 Procedure Fin(O:PObj;C:Integer;Closed:Boolean);
 Begin
  O^.OutCol:=AciToPal(C);
  O^.OutW:=3;
  O^.FillKind:=FK_NONE;
  O^.FillCol:=-1;
  O^.Closed:=Closed;
  O^.Layer:=LayerIdx(Lay);
  AddObj(O);
 End;
 Procedure Poly(Const XS,YS:Array of Double;N:Integer;Closed:Boolean;C:Integer);
 Var O:PObj;
     K:Integer;
 Begin
  If N<2 Then Exit;
  If Closed and(N>=3)Then O:=NewObj(K_POLY,N)
   Else If N=2 Then O:=NewObj(K_LINE,2)
   Else O:=NewObj(K_POLYLINE,N);
  For K:=0 To N-1 Do Begin
   O^.Pts^[K].X:=Raw1000(XS[K]);
   O^.Pts^[K].Y:=Raw1000(-YS[K]);
  End;
  Fin(O,C,O^.Kind=K_POLY);
 End;
 Procedure Flush;
 Var O:PObj;
     K,M:Integer;
     CX,CY,Ang,Sw,E:Double;
     AX,AY:Array[0..199] of Double;
 Begin
  If Cur='VERTEX' Then Begin
   If(PVN<MV)and InPoly and(VN>0)Then Begin
    PVX[PVN]:=VX[0]; PVY[PVN]:=VY[0];
    Inc(PVN);
   End;
   Exit;
  End;
  If Cur='SEQEND' Then Begin
   If InPoly Then Poly(PVX,PVY,PVN,(PFlags And 1)<>0,PCol);
   InPoly:=False;
   Exit;
  End;
  If Cur='POLYLINE' Then Begin
   InPoly:=True; PVN:=0; PFlags:=Flags; PCol:=Col;
   Exit;
  End;
  If Not InEnt Then Exit;
  If Cur='LINE' Then Begin
   If VN>=1 Then Begin
    VX[1]:=X2; VY[1]:=Y2;
    Poly(VX,VY,2,False,Col);
   End;
  End
   Else If Cur='LWPOLYLINE' Then Poly(VX,VY,VN,(Flags And 1)<>0,Col)
   Else If(Cur='CIRCLE')and(VN>=1)Then Begin
    O:=NewObj(K_ELLIPSE,2);
    O^.Pts^[0].X:=Raw1000(VX[0]-Rad); O^.Pts^[0].Y:=Raw1000(-VY[0]-Rad);
    O^.Pts^[1].X:=Raw1000(VX[0]+Rad); O^.Pts^[1].Y:=Raw1000(-VY[0]+Rad);
    Fin(O,Col,True);
   End
   Else If(Cur='ARC')and(VN>=1)Then Begin
    If A2<=A1 Then A2:=A2+360;
    M:=Trunc((A2-A1)/6)+2;
    If M>199 Then M:=199;
    For K:=0 To M-1 Do Begin
     Ang:=(A1+(A2-A1)*K/(M-1))*Pi/180;
     AX[K]:=VX[0]+Rad*Cos(Ang);
     AY[K]:=VY[0]+Rad*Sin(Ang);
    End;
    Poly(AX,AY,M,False,Col);
   End
   Else If(Cur='ELLIPSE')and(VN>=1)Then Begin
    For K:=0 To 47 Do Begin
     Ang:=K*2*Pi/48;
     AX[K]:=VX[0]+X2*Cos(Ang)-Ratio*Y2*Sin(Ang);
     AY[K]:=VY[0]+Y2*Cos(Ang)+Ratio*X2*Sin(Ang);
    End;
    Poly(AX,AY,48,True,Col);
   End
   Else If((Cur='TEXT')or(Cur='MTEXT'))and(VN>=1)and(Txt<>'')Then Begin
    O:=NewObj(K_TEXT,1);
    If Hgt<=0 Then Hgt:=2.5;
    O^.Pts^[0].X:=Raw1000(VX[0]);
    O^.Pts^[0].Y:=Raw1000(-VY[0]-Hgt);
    O^.TextSize:=Raw1000(Hgt);
    O^.Txt:=Copy(Txt,1,60);
    O^.FillCol:=AciToPal(Col);
    O^.FillKind:=FK_SOLID;
    O^.OutCol:=-1;
    O^.Layer:=LayerIdx(Lay);
    AddObj(O);
   End;
  E:=0; Sw:=0; CX:=0; CY:=0;
 End;
Begin
 LoadDXFFile:=False;
 Assign(T,Name);
 {$I-}Reset(T);{$I+}
 If IOResult<>0 Then Exit;
 LN:=0;
 Sec:=''; Cur:=''; InEnt:=False; InPoly:=False;
 VN:=0; PVN:=0; Lay:='0'; Txt:=''; Col:=256; Flags:=0; PFlags:=0; PCol:=256;
 X2:=0; Y2:=0; Rad:=0; A1:=0; A2:=0; Hgt:=0; Ratio:=1;
 INew:=ObjCount;
 While Not Eof(T) Do Begin
  ReadLn(T,L1);
  If Eof(T)Then Break;
  ReadLn(T,L2);
  While(L1<>'')and(L1[1]=' ')Do Delete(L1,1,1);
  While(L2<>'')and(L2[Length(L2)] in [' ',#13])Do Delete(L2,Length(L2),1);
  Val(L1,Code,Cd);
  If Cd<>0 Then Continue;
  Case Code Of
   0:Begin
    Flush;
    Cur:=UpStr(L2);
    If Cur='ENDSEC' Then InEnt:=False;
    VN:=0; X2:=0; Y2:=0; Rad:=0; A1:=0; A2:=0; Hgt:=0; Ratio:=1; Txt:=''; Flags:=0;
    Col:=256; Lay:='0';
   End;
   1:Txt:=L2;
   2:If Cur='SECTION' Then Begin
      Sec:=UpStr(L2);
      InEnt:=Sec='ENTITIES';
     End;
   8:Lay:=L2;
   62:Begin Val(L2,I,Cd); If Cd=0 Then Col:=I; End;
   70:Begin Val(L2,I,Cd); If Cd=0 Then Flags:=I; End;
   10:If VN<MV Then Begin
       Val(L2,V,Cd);
       VX[VN]:=V; VY[VN]:=0;
       Inc(VN);
      End;
   20:If VN>0 Then Begin Val(L2,V,Cd); VY[VN-1]:=V; End;
   11:Begin Val(L2,V,Cd); X2:=V; End;
   21:Begin Val(L2,V,Cd); Y2:=V; End;
   40:Begin
       Val(L2,V,Cd);
       If Cur='ELLIPSE' Then Ratio:=V Else Begin Rad:=V; Hgt:=V; End;
      End;
   50:Begin Val(L2,V,Cd); A1:=V; End;
   51:Begin Val(L2,V,Cd); A2:=V; End;
  End;
 End;
 Flush;
 Close(T);
 If ObjCount<=INew Then Exit;
 { les unites sont supposees en mm : 1000 points internes = 1 mm = 10 }
 NormalizeNew(0.01,True);
 LoadDXFFile:=True;
End;

{ ------------------------ PostScript / PDF -------------------------- }

Var
 TP,TEnd:LongInt;
 TBuf:PBig;
 DbgTrace:Boolean;
 DbgF:Text;
 SNum:Array[0..63] of Double;
 SN:Integer;
 SStr,TJAcc:String;
 InArr:Boolean;
 CA,CB,CC,CD,CE,CF:Double;
 GStack:Array[0..31] of Record
  A,B,C,D,E,F,LW,FS:Double;
  FC,SC:Integer;
 End;
 GSP:Integer;
 FillC,StrC:Integer;
 LWd,FontSz,Leading:Double;
 TMa,TMb,TMc,TMd,TMe,TMf,TLa,TLb,TLc,TLd,TLe,TLf:Double;
 PPts:Array[0..7999] of TPt;
 PPN:Integer;
 PSub:Array[0..63] of Integer;
 PCl:Array[0..63] of Boolean;
 PSubN:Integer;
 CurX,CurY,StX,StY:Double;
 OffX,TopY:Double;
 IsPdf:Boolean;
 PSMade:LongInt;

Function NextTok(Var Tok:String):Integer;
Var C:Integer;
    D,N:LongInt;
    V:Double;
    Cd:Integer;
    H:Integer;
 Function Delim(Ch:Integer):Boolean;
 Begin
  Delim:=(Ch<=32)or(Ch=Ord('('))or(Ch=Ord(')'))or(Ch=Ord('<'))or(Ch=Ord('>'))or
         (Ch=Ord('['))or(Ch=Ord(']'))or(Ch=Ord('{'))or(Ch=Ord('}'))or(Ch=Ord('/'))or(Ch=Ord('%'));
 End;
 Function HexV(Ch:Integer):Integer;
 Begin
  If(Ch>=48)and(Ch<=57)Then HexV:=Ch-48
   Else If(Ch>=65)and(Ch<=70)Then HexV:=Ch-55
   Else If(Ch>=97)and(Ch<=102)Then HexV:=Ch-87
   Else HexV:=-1;
 End;
Begin
 Tok:='';
 NextTok:=0;
 While TP<TEnd Do Begin
  C:=TBuf^[TP];
  If C<=32 Then Begin Inc(TP); Continue; End;
  If C=Ord('%')Then Begin
   While(TP<TEnd)and(TBuf^[TP]<>10)and(TBuf^[TP]<>13)Do Inc(TP);
   Continue;
  End;
  If C=Ord('(')Then Begin
   Inc(TP);
   D:=1;
   While(TP<TEnd)and(D>0)Do Begin
    C:=TBuf^[TP];
    Inc(TP);
    If C=Ord('\')Then Begin
     C:=TBuf^[TP];
     Inc(TP);
     If C=Ord('n')Then C:=10
      Else If C=Ord('r')Then C:=13
      Else If C=Ord('t')Then C:=9
      Else If(C>=48)and(C<=55)Then Begin
       N:=C-48;
       H:=0;
       While(H<2)and(TBuf^[TP]>=48)and(TBuf^[TP]<=55)Do Begin
        N:=N*8+TBuf^[TP]-48; Inc(TP); Inc(H);
       End;
       C:=N And 255;
      End;
     If Length(Tok)<255 Then Tok:=Tok+Chr(C);
    End
     Else Begin
      If C=Ord('(')Then Inc(D);
      If C=Ord(')')Then Dec(D);
      If(D>0)and(Length(Tok)<255)Then Tok:=Tok+Chr(C);
     End;
   End;
   NextTok:=3;
   Exit;
  End;
  If C=Ord('<')Then Begin
   If TBuf^[TP+1]=Ord('<')Then Begin
    { dictionnaire : ignore son contenu }
    D:=0;
    While TP<TEnd Do Begin
     If(TBuf^[TP]=Ord('<'))and(TBuf^[TP+1]=Ord('<'))Then Begin Inc(D); Inc(TP,2); End
      Else If(TBuf^[TP]=Ord('>'))and(TBuf^[TP+1]=Ord('>'))Then Begin Dec(D); Inc(TP,2); If D<=0 Then Break; End
      Else Inc(TP);
    End;
    Continue;
   End;
   Inc(TP);
   H:=-1;
   While(TP<TEnd)and(TBuf^[TP]<>Ord('>'))Do Begin
    N:=HexV(TBuf^[TP]);
    If N>=0 Then Begin
     If H<0 Then H:=N Else Begin
      If Length(Tok)<255 Then Tok:=Tok+Chr(H*16+N);
      H:=-1;
     End;
    End;
    Inc(TP);
   End;
   Inc(TP);
   NextTok:=3;
   Exit;
  End;
  If(C=Ord('['))or(C=Ord(']'))Then Begin
   Tok:=Chr(C);
   Inc(TP);
   NextTok:=4;
   Exit;
  End;
  If(C=Ord('{'))or(C=Ord('}'))or(C=Ord(')'))or(C=Ord('>'))Then Begin
   Inc(TP);
   Continue;
  End;
  If C=Ord('/')Then Begin
   Inc(TP);
   While(TP<TEnd)and Not Delim(TBuf^[TP])Do Inc(TP);
   NextTok:=6;
   Exit;
  End;
  While(TP<TEnd)and Not Delim(TBuf^[TP])Do Begin
   If Length(Tok)<40 Then Tok:=Tok+Chr(TBuf^[TP]);
   Inc(TP);
  End;
  If Tok='' Then Begin Inc(TP); Continue; End;
  { nombre ? }
  If(Tok[1]='.')Then Tok:='0'+Tok;
  If(Length(Tok)>1)and(Tok[1]='-')and(Tok[2]='.')Then Tok:='-0'+Copy(Tok,2,40);
  If(Tok[1] in ['0'..'9','-','+'])Then Begin
   Val(Tok,V,Cd);
   If Cd=0 Then Begin NextTok:=1; Exit; End;
  End;
  NextTok:=2;
  Exit;
 End;
End;

Procedure DocPt(X,Y:Double;Var P:TPt);
Var XP,YP,A,B:Double;
Begin
 XP:=CA*X+CC*Y+CE;
 YP:=CB*X+CD*Y+CF;
 A:=(XP-OffX)*254/72;
 B:=(TopY-YP)*254/72;
 If A>1000000 Then A:=1000000;
 If A<-1000000 Then A:=-1000000;
 If B>1000000 Then B:=1000000;
 If B<-1000000 Then B:=-1000000;
 P.X:=Round(A);
 P.Y:=Round(B);
End;

Procedure Concat(MA,MB,MC,MD,ME,MF:Double);
Var A,B,C,D,E,F:Double;
Begin
 A:=MA*CA+MB*CC;
 B:=MA*CB+MB*CD;
 C:=MC*CA+MD*CC;
 D:=MC*CB+MD*CD;
 E:=ME*CA+MF*CC+CE;
 F:=ME*CB+MF*CD+CF;
 CA:=A; CB:=B; CC:=C; CD:=D; CE:=E; CF:=F;
End;

Procedure PMove(X,Y:Double);
Begin
 If(PSubN<64)and(PPN<7900)Then Begin
  PSub[PSubN]:=PPN;
  PCl[PSubN]:=False;
  Inc(PSubN);
  DocPt(X,Y,PPts[PPN]);
  Inc(PPN);
 End;
 CurX:=X; CurY:=Y; StX:=X; StY:=Y;
End;

Procedure PCurve(X1,Y1,X2,Y2,X3,Y3:Double);
Begin
 If PSubN=0 Then PMove(X1,Y1);
 If PPN+3<7990 Then Begin
  DocPt(X1,Y1,PPts[PPN]);
  DocPt(X2,Y2,PPts[PPN+1]);
  DocPt(X3,Y3,PPts[PPN+2]);
  Inc(PPN,3);
 End;
 CurX:=X3; CurY:=Y3;
End;

Procedure PLine(X,Y:Double);
Var P,A:TPt;
Begin
 If PSubN=0 Then Begin PMove(X,Y); Exit; End;
 If PPN+3<7990 Then Begin
  A:=PPts[PPN-1];
  DocPt(X,Y,P);
  PPts[PPN].X:=A.X+(P.X-A.X) Div 3;
  PPts[PPN].Y:=A.Y+(P.Y-A.Y) Div 3;
  PPts[PPN+1].X:=A.X+(2*(P.X-A.X)) Div 3;
  PPts[PPN+1].Y:=A.Y+(2*(P.Y-A.Y)) Div 3;
  PPts[PPN+2]:=P;
  Inc(PPN,3);
 End;
 CurX:=X; CurY:=Y;
End;

Procedure PClose;
Begin
 If PSubN=0 Then Exit;
 If(CurX<>StX)or(CurY<>StY)Then PLine(StX,StY);
 PCl[PSubN-1]:=True;
 CurX:=StX; CurY:=StY;
End;

Procedure PClear;
Begin
 PPN:=0;
 PSubN:=0;
End;

Procedure Paint(Fill,Strk:Boolean);
Var O:PObj;
    I,K,Tot,S,E,N:Integer;
    AnyCl:Boolean;
Begin
 If(PSubN=0)or(PSMade>6000)Then Exit;
 Tot:=0;
 N:=0;
 For I:=0 To PSubN-1 Do Begin
  S:=PSub[I];
  If I+1<PSubN Then E:=PSub[I+1]-1 Else E:=PPN-1;
  If E-S>=3 Then Begin
   Inc(Tot,E-S+1);
   If N>0 Then Inc(Tot,2);
   Inc(N);
  End;
 End;
 If(N=0)or(Tot>7990)Then Exit;
 O:=NewObj(K_BEZIER,Tot);
 K:=0;
 N:=0;
 AnyCl:=False;
 For I:=0 To PSubN-1 Do Begin
  S:=PSub[I];
  If I+1<PSubN Then E:=PSub[I+1]-1 Else E:=PPN-1;
  If E-S>=3 Then Begin
   If N>0 Then Begin
    O^.Pts^[K].X:=BRK; O^.Pts^[K].Y:=0;
    O^.Pts^[K+1].X:=BRK; O^.Pts^[K+1].Y:=0;
    Inc(K,2);
   End;
   Move(PPts[S],O^.Pts^[K],(E-S+1)*SizeOf(TPt));
   Inc(K,E-S+1);
   Inc(N);
   If PCl[I]Then AnyCl:=True;
  End;
 End;
 O^.Closed:=Fill or AnyCl;
 If Fill Then Begin
  O^.FillKind:=FK_SOLID;
  O^.FillCol:=FillC;
 End
  Else Begin
   O^.FillKind:=FK_NONE;
   O^.FillCol:=-1;
  End;
 If Strk Then Begin
  O^.OutCol:=StrC;
  O^.OutW:=Round(LWd*Sqrt(Abs(CA*CD-CB*CC))*254/72);
  If O^.OutW<1 Then O^.OutW:=1;
 End
  Else O^.OutCol:=-1;
 AddObj(O);
 Inc(PSMade);
End;

Procedure ShowText(Const S:String);
Var O:PObj;
    P:TPt;
    Sz:Double;
    T:String;
Begin
 If(S='')or(PSMade>6000)Then Exit;
 T:=S;
 If Length(T)>60 Then T:=Copy(T,1,60);
 DocPt(TMe,TMf,P);
 Sz:=FontSz*Sqrt(Abs(TMa*TMd-TMb*TMc))*Sqrt(Abs(CA*CD-CB*CC))*254/72;
 If Sz<20 Then Sz:=20;
 If Sz>2000 Then Sz:=2000;
 O:=NewObj(K_TEXT,1);
 O^.Txt:=T;
 O^.TextSize:=Round(Sz);
 O^.Pts^[0].X:=P.X;
 O^.Pts^[0].Y:=P.Y-Round(Sz)+Round(Sz) Div 8;
 O^.FillKind:=FK_SOLID;
 O^.FillCol:=FillC;
 O^.OutCol:=-1;
 AddObj(O);
 Inc(PSMade);
 TMe:=TMe+Length(S)*FontSz*0.6*TMa;
 TMf:=TMf+Length(S)*FontSz*0.6*TMb;
 CurX:=CurX+Length(S)*FontSz*0.6;
End;

Procedure GSave;
Begin
 If GSP<32 Then Begin
  GStack[GSP].A:=CA; GStack[GSP].B:=CB; GStack[GSP].C:=CC; GStack[GSP].D:=CD;
  GStack[GSP].E:=CE; GStack[GSP].F:=CF; GStack[GSP].LW:=LWd; GStack[GSP].FS:=FontSz;
  GStack[GSP].FC:=FillC; GStack[GSP].SC:=StrC;
  Inc(GSP);
 End;
End;

Procedure GRestore;
Begin
 If GSP>0 Then Begin
  Dec(GSP);
  CA:=GStack[GSP].A; CB:=GStack[GSP].B; CC:=GStack[GSP].C; CD:=GStack[GSP].D;
  CE:=GStack[GSP].E; CF:=GStack[GSP].F; LWd:=GStack[GSP].LW; FontSz:=GStack[GSP].FS;
  FillC:=GStack[GSP].FC; StrC:=GStack[GSP].SC;
 End;
End;

Function Arg(I:Integer):Double;
Begin
 If SN-I>=0 Then Arg:=SNum[SN-I] Else Arg:=0;
End;

Function CmykCol(C,M,Y,K:Double):Integer;
Begin
 CmykCol:=ImpColor(Round(255*(1-C)*(1-K)),Round(255*(1-M)*(1-K)),Round(255*(1-Y)*(1-K)));
End;

{ Interprete le flux de TP a TEnd (operateurs PostScript et PDF) }
Procedure RunStream;
Var Tok:String;
    K,I:Integer;
    NoClear:Boolean;
Begin
 SN:=0;
 InArr:=False;
 While TP<TEnd Do Begin
  K:=NextTok(Tok);
  If K=0 Then Break;
  If K=1 Then Begin
   If SN<64 Then Begin
    Val(Tok,SNum[SN],I);
    Inc(SN);
   End;
   Continue;
  End;
  If K=3 Then Begin
   SStr:=Tok;
   If InArr Then TJAcc:=TJAcc+Tok;
   Continue;
  End;
  If K=4 Then Begin
   If Tok='[' Then Begin InArr:=True; TJAcc:=''; End Else InArr:=False;
   Continue;
  End;
  If K=6 Then Continue;
  { operateurs }
  If DbgTrace Then WriteLn(DbgF,'op ',Tok,' n=',SN,' a1=',Arg(1):0:2,' a4=',Arg(4):0:2);
  If(Tok='m')or(Tok='moveto')Then PMove(Arg(2),Arg(1))
  Else If(Tok='l')or(Tok='lineto')Then PLine(Arg(2),Arg(1))
  Else If Tok='rmoveto' Then PMove(CurX+Arg(2),CurY+Arg(1))
  Else If Tok='rlineto' Then PLine(CurX+Arg(2),CurY+Arg(1))
  Else If(Tok='c')or(Tok='curveto')Then PCurve(Arg(6),Arg(5),Arg(4),Arg(3),Arg(2),Arg(1))
  Else If Tok='rcurveto' Then
   PCurve(CurX+Arg(6),CurY+Arg(5),CurX+Arg(4),CurY+Arg(3),CurX+Arg(2),CurY+Arg(1))
  Else If Tok='v' Then PCurve(CurX,CurY,Arg(4),Arg(3),Arg(2),Arg(1))
  Else If Tok='y' Then PCurve(Arg(4),Arg(3),Arg(2),Arg(1),Arg(2),Arg(1))
  Else If(Tok='h')or(Tok='closepath')Then PClose
  Else If Tok='re' Then Begin
   PMove(Arg(4),Arg(3));
   PLine(Arg(4)+Arg(2),Arg(3));
   PLine(Arg(4)+Arg(2),Arg(3)+Arg(1));
   PLine(Arg(4),Arg(3)+Arg(1));
   PClose;
  End
  Else If(Tok='n')or(Tok='newpath')Then PClear
  Else If(Tok='f')or(Tok='F')or(Tok='f*')or(Tok='fill')or(Tok='eofill')Then Begin
   Paint(True,False);
   If IsPdf or(GSP=0)Then PClear;
  End
  Else If(Tok='S')or(Tok='stroke')Then Begin
   Paint(False,True);
   If IsPdf or(GSP=0)Then PClear;
  End
  Else If Tok='s' Then Begin PClose; Paint(False,True); PClear; End
  Else If(Tok='B')or(Tok='B*')Then Begin Paint(True,True); PClear; End
  Else If(Tok='b')or(Tok='b*')Then Begin PClose; Paint(True,True); PClear; End
  Else If Tok='rg' Then FillC:=ImpColor(Round(Arg(3)*255),Round(Arg(2)*255),Round(Arg(1)*255))
  Else If Tok='RG' Then StrC:=ImpColor(Round(Arg(3)*255),Round(Arg(2)*255),Round(Arg(1)*255))
  Else If Tok='g' Then FillC:=ImpColor(Round(Arg(1)*255),Round(Arg(1)*255),Round(Arg(1)*255))
  Else If Tok='G' Then StrC:=ImpColor(Round(Arg(1)*255),Round(Arg(1)*255),Round(Arg(1)*255))
  Else If(Tok='scn')or(Tok='sc')or(Tok='SCN')or(Tok='SC')Then Begin
   If SN>=4 Then K:=CmykCol(Arg(4),Arg(3),Arg(2),Arg(1))
   Else If SN=3 Then K:=ImpColor(Round(Arg(3)*255),Round(Arg(2)*255),Round(Arg(1)*255))
   Else If SN=1 Then K:=ImpColor(Round(Arg(1)*255),Round(Arg(1)*255),Round(Arg(1)*255))
   Else K:=-1;
   If K>=0 Then Begin
    If(Tok='scn')or(Tok='sc')Then FillC:=K Else StrC:=K;
   End;
  End
  Else If Tok='k' Then FillC:=CmykCol(Arg(4),Arg(3),Arg(2),Arg(1))
  Else If Tok='K' Then StrC:=CmykCol(Arg(4),Arg(3),Arg(2),Arg(1))
  Else If Tok='setrgbcolor' Then Begin
   FillC:=ImpColor(Round(Arg(3)*255),Round(Arg(2)*255),Round(Arg(1)*255));
   StrC:=FillC;
  End
  Else If Tok='setgray' Then Begin
   FillC:=ImpColor(Round(Arg(1)*255),Round(Arg(1)*255),Round(Arg(1)*255));
   StrC:=FillC;
  End
  Else If Tok='setcmykcolor' Then Begin
   FillC:=CmykCol(Arg(4),Arg(3),Arg(2),Arg(1));
   StrC:=FillC;
  End
  Else If(Tok='w')or(Tok='setlinewidth')Then LWd:=Arg(1)
  Else If Tok='cm' Then Concat(Arg(6),Arg(5),Arg(4),Arg(3),Arg(2),Arg(1))
  Else If Tok='translate' Then Concat(1,0,0,1,Arg(2),Arg(1))
  Else If Tok='scale' Then Concat(Arg(2),0,0,Arg(1),0,0)
  Else If Tok='rotate' Then Concat(Cos(Arg(1)*Pi/180),Sin(Arg(1)*Pi/180),-Sin(Arg(1)*Pi/180),Cos(Arg(1)*Pi/180),0,0)
  Else If Tok='concat' Then Concat(Arg(6),Arg(5),Arg(4),Arg(3),Arg(2),Arg(1))
  Else If(Tok='q')or(Tok='gsave')Then GSave
  Else If(Tok='Q')or(Tok='grestore')Then GRestore
  Else If Tok='BT' Then Begin
   TMa:=1; TMb:=0; TMc:=0; TMd:=1; TMe:=0; TMf:=0;
   TLa:=1; TLb:=0; TLc:=0; TLd:=1; TLe:=0; TLf:=0;
  End
  Else If Tok='Tf' Then FontSz:=Arg(1)
  Else If Tok='scalefont' Then FontSz:=Arg(1)
  Else If Tok='TL' Then Leading:=Arg(1)
  Else If Tok='Tm' Then Begin
   TMa:=Arg(6); TMb:=Arg(5); TMc:=Arg(4); TMd:=Arg(3); TMe:=Arg(2); TMf:=Arg(1);
   TLa:=TMa; TLb:=TMb; TLc:=TMc; TLd:=TMd; TLe:=TMe; TLf:=TMf;
  End
  Else If(Tok='Td')or(Tok='TD')Then Begin
   TLe:=Arg(2)*TLa+Arg(1)*TLc+TLe;
   TLf:=Arg(2)*TLb+Arg(1)*TLd+TLf;
   If Tok='TD' Then Leading:=-Arg(1);
   TMa:=TLa; TMb:=TLb; TMc:=TLc; TMd:=TLd; TMe:=TLe; TMf:=TLf;
  End
  Else If Tok='T*' Then Begin
   TLe:=-Leading*TLc+TLe;
   TLf:=-Leading*TLd+TLf;
   TMe:=TLe; TMf:=TLf;
  End
  Else If(Tok='Tj')or(Tok='''')Then ShowText(SStr)
  Else If Tok='TJ' Then ShowText(TJAcc)
  Else If Tok='show' Then Begin
   TMa:=1; TMb:=0; TMc:=0; TMd:=1; TMe:=CurX; TMf:=CurY;
   ShowText(SStr);
  End
  Else If Tok='BI' Then Begin
   { image en ligne : on saute jusqu'a EI }
   While(TP<TEnd-2)and Not((TBuf^[TP]<=32)and(TBuf^[TP+1]=Ord('E'))and(TBuf^[TP+2]=Ord('I')))Do Inc(TP);
   Inc(TP,3);
  End;
  SN:=0;
  NoClear:=False;
 End;
End;

Procedure InitGState;
Begin
 CA:=1; CB:=0; CC:=0; CD:=1; CE:=0; CF:=0;
 GSP:=0;
 FillC:=0; StrC:=0;
 LWd:=1; FontSz:=12; Leading:=12;
 PClear;
 TMa:=1; TMb:=0; TMc:=0; TMd:=1; TMe:=0; TMf:=0;
 TLa:=1; TLb:=0; TLc:=0; TLd:=1; TLe:=0; TLf:=0;
 CurX:=0; CurY:=0; StX:=0; StY:=0;
End;

Function ParseNums(Const S:String;Var V:Array of Double;N:Integer):Integer;
Var I,K,Cd:Integer;
    T:String;
Begin
 K:=0;
 I:=1;
 While(I<=Length(S))and(K<N)Do Begin
  While(I<=Length(S))and Not(S[I] in ['0'..'9','-','.','+'])Do Inc(I);
  T:='';
  While(I<=Length(S))and(S[I] in ['0'..'9','-','.','+','e','E'])Do Begin T:=T+S[I]; Inc(I); End;
  If T<>'' Then Begin
   If T[1]='.' Then T:='0'+T;
   Val(T,V[K],Cd);
   If Cd=0 Then Inc(K);
  End;
 End;
 ParseNums:=K;
End;

{ Le flux ressemble-t-il a du texte (et non a des donnees binaires) ? }
Function LooksText(B:PBig;Len:LongInt):Boolean;
Var I,N,Bad:LongInt;
Begin
 N:=Len;
 If N>400 Then N:=400;
 Bad:=0;
 For I:=0 To N-1 Do
  If(B^[I]<9)or((B^[I]>13)and(B^[I]<32))or(B^[I]>126)Then Inc(Bad);
 LooksText:=Bad*20<=N;
End;

Function FindStr(Const Pat:String;From:LongInt):LongInt;
Var I,J:LongInt;
    Ok:Boolean;
Begin
 FindStr:=-1;
 For I:=From To ILen-Length(Pat) Do Begin
  Ok:=True;
  For J:=1 To Length(Pat) Do
   If IBuf^[I+J-1]<>Ord(Pat[J])Then Begin Ok:=False; Break; End;
  If Ok Then Begin FindStr:=I; Exit; End;
 End;
End;

Function LoadPSFile:Boolean;
Var P,Q:LongInt;
    S:String;
    V:Array[0..3] of Double;
    N,I:Integer;
Begin
 LoadPSFile:=False;
 IsPdf:=False;
 P:=0;
 { EPS binaire (en-tete DOS) }
 If(IB(0)=$C5)and(IB(1)=$D0)and(IB(2)=$D3)and(IB(3)=$C6)Then Begin
  P:=IL(4);
  If(P<0)or(P>=ILen)Then P:=0;
 End;
 V[0]:=0; V[1]:=0; V[2]:=595; V[3]:=842;
 Q:=FindStr('%%BoundingBox:',P);
 If(Q>=0)Then Begin
  S:='';
  I:=Q+14;
  While(I<ILen)and(IBuf^[I]<>10)and(IBuf^[I]<>13)and(Length(S)<100)Do Begin
   S:=S+Chr(IBuf^[I]);
   Inc(I);
  End;
  N:=ParseNums(S,V,4);
  If N<4 Then Begin V[0]:=0; V[1]:=0; V[2]:=595; V[3]:=842; End;
 End;
 If(V[2]-V[0]<1)or(V[3]-V[1]<1)Then Exit;
 If INewDoc Then Begin
  PageW:=Clamp(Round((V[2]-V[0])*254/72),500,9000);
  PageH:=Clamp(Round((V[3]-V[1])*254/72),500,9000);
 End;
 OffX:=V[0];
 TopY:=V[3];
 InitGState;
 PSMade:=0;
 TBuf:=IBuf;
 TP:=P;
 TEnd:=ILen;
 RunStream;
 LoadPSFile:=ObjCount>INew;
End;

Function LoadPDFFile:Boolean;
Var P,Q,Ds,E,L,OutLen,Cap:LongInt;
    Dict:String;
    V:Array[0..3] of Double;
    N:Integer;
    I:LongInt;
    Dst:PBig;
    Flate,Skip,Ok:Boolean;
    Pages:Integer;
    N0:LongInt;
    S:String;
Begin
 LoadPDFFile:=False;
 IsPdf:=True;
 V[0]:=0; V[1]:=0; V[2]:=595; V[3]:=842;
 Q:=FindStr('/MediaBox',0);
 If Q>=0 Then Begin
  S:='';
  I:=Q+9;
  While(I<ILen)and(IBuf^[I]<>Ord(']'))and(Length(S)<100)Do Begin
   S:=S+Chr(IBuf^[I]);
   Inc(I);
  End;
  N:=ParseNums(S,V,4);
  If N<4 Then Begin V[0]:=0; V[1]:=0; V[2]:=595; V[3]:=842; End;
 End;
 If(V[2]-V[0]<1)or(V[3]-V[1]<1)Then Exit;
 If INewDoc Then Begin
  PageW:=Clamp(Round((V[2]-V[0])*254/72),500,9000);
  PageH:=Clamp(Round((V[3]-V[1])*254/72),500,9000);
 End;
 OffX:=V[0];
 TopY:=V[3];
 PSMade:=0;
 Pages:=0;
 P:=0;
 N0:=ObjCount;
 While P<ILen Do Begin
  Q:=FindStr('stream',P);
  If Q<0 Then Break;
  { evite "endstream" }
  If(Q>=3)and(IBuf^[Q-1]=Ord('d'))and(IBuf^[Q-2]=Ord('n'))and(IBuf^[Q-3]=Ord('e'))Then Begin
   P:=Q+6;
   Continue;
  End;
  { le mot-cle est precede de ">>" et suivi d'une fin de ligne }
  Ds:=Q-1;
  While(Ds>0)and(IBuf^[Ds]<=32)Do Dec(Ds);
  If Not((IBuf^[Ds]=Ord('>'))and(IBuf^[Q+6]<=32))Then Begin
   P:=Q+6;
   Continue;
  End;
  Dict:='';
  I:=Q-1;
  While(I>=0)and(Q-I<600)and Not((IBuf^[I]=Ord('o'))and(IBuf^[I+1]=Ord('b'))and(IBuf^[I+2]=Ord('j')))Do Dec(I);
  For L:=I+3 To Q-1 Do If Length(Dict)<250 Then Dict:=Dict+Chr(IBuf^[L]);
  Q:=Q+6;
  If IBuf^[Q]=13 Then Inc(Q);
  If IBuf^[Q]=10 Then Inc(Q);
  E:=FindStr('endstream',Q);
  If E<0 Then Break;
  P:=E+9;
  Flate:=Pos('FlateDecode',Dict)>0;
  Skip:=(Pos('/XRef',Dict)>0)or(Pos('/ObjStm',Dict)>0)or(Pos('/Image',Dict)>0)or
        (Pos('/Length1',Dict)>0)or(Pos('/Font',Dict)>0)or(Pos('/Metadata',Dict)>0)or
        (Pos('DCTDecode',Dict)>0)or(Pos('LZWDecode',Dict)>0)or(Pos('/ICC',Dict)>0)or(Pos('/N ',Dict)>0);
  If DbgTrace Then WriteLn(DbgF,'stream ',Q,' len ',E-Q,' flate ',Flate,' skip ',Skip,' dict ',Copy(Dict,1,70));
  If Skip Then Continue;
  If E-Q<4 Then Continue;
  Ds:=ObjCount;
  If Flate Then Begin
   Cap:=(E-Q)*30+4096;
   If Cap>40000000 Then Cap:=40000000;
   GetMem(Dst,Cap+8);
   FillChar(Dst^,16,0);
   Ok:=Inflate(PBig(@IBuf^[Q]),E-Q,Dst,Cap);
   OutLen:=InfOutPos;
   If DbgTrace Then WriteLn(DbgF,'  inflate ',Ok,' out ',OutLen);
   If(OutLen>0)and LooksText(Dst,OutLen)Then Begin
    TBuf:=Dst;
    TP:=0;
    TEnd:=OutLen;
    InitGState;
    RunStream;
    TBuf:=IBuf;
   End;
   FreeMem(Dst,Cap+8);
  End
   Else If LooksText(@IBuf^[Q],E-Q)Then Begin
    TBuf:=IBuf;
    InitGState;
    TP:=Q;
    TEnd:=E;
    RunStream;
   End;
  If ObjCount>Ds Then Begin
   Inc(Pages);
   If Pages>1 Then Begin
    If PageCnt<PAGE_MAX Then Inc(PageCnt);
    CurPage:=PageCnt;
    { les objets de ce flux appartiennent a la nouvelle page }
    For I:=Ds To ObjCount-1 Do ObjAt(I)^.Page:=CurPage;
   End;
  End;
 End;
 LoadPDFFile:=ObjCount>N0;
End;

{ ------------------------------ WMF --------------------------------- }

Function LoadWMFFile:Boolean;
Type
 TWObj=Record
  Kind:Byte;
  PStyle,PW:Integer;
  PCol,BCol:LongInt;
  BStyle:Integer;
 End;
Var Pos,Sz,Func,Inch,P:LongInt;
    Tab:Array[0..127] of TWObj;
    CurPen,CurBrush:Integer;
    OrgX,OrgY,I,K,N,J,FontH:LongInt;
    O:PObj;
    Sc:Double;
    TCol:LongInt;
    MoveX,MoveY:LongInt;
    Pl:Boolean;
    PX0,PY0:Array[0..3999] of LongInt;
    Counts:Array[0..99] of LongInt;
    Pen,Brs:TWObj;
    HavePen,HaveBrs:Boolean;
 Function Slot:Integer;
 Var Q:Integer;
 Begin
  For Q:=0 To 127 Do If Tab[Q].Kind=0 Then Begin Slot:=Q; Exit; End;
  Slot:=127;
 End;
 Function Cx(V:LongInt):LongInt;
 Begin
  Cx:=Round((V-OrgX)*Sc);
 End;
 Function Cy(V:LongInt):LongInt;
 Begin
  Cy:=Round((V-OrgY)*Sc);
 End;
 Procedure Style(O:PObj;Closed:Boolean);
 Begin
  If HavePen and(Pen.PStyle<>5)Then Begin
   O^.OutCol:=ImpColor(Pen.PCol And 255,(Pen.PCol Shr 8) And 255,(Pen.PCol Shr 16) And 255);
   O^.OutW:=Max(1,Round(Pen.PW*Sc));
  End
   Else O^.OutCol:=-1;
  If Closed and HaveBrs and(Brs.BStyle<>1)Then Begin
   O^.FillKind:=FK_SOLID;
   O^.FillCol:=ImpColor(Brs.BCol And 255,(Brs.BCol Shr 8) And 255,(Brs.BCol Shr 16) And 255);
  End
   Else Begin
    O^.FillKind:=FK_NONE;
    O^.FillCol:=-1;
   End;
  If(O^.OutCol<0)and(O^.FillKind=FK_NONE)Then O^.OutCol:=0;
  O^.Closed:=Closed;
  AddObj(O);
 End;
 Procedure AddPoly(Cnt,At:LongInt;Closed:Boolean);
 Var O:PObj;
     Q:LongInt;
 Begin
  If(Cnt<2)or(Cnt>4000)Then Exit;
  If Closed and(Cnt>=3)Then O:=NewObj(K_POLY,Cnt)
   Else If Cnt=2 Then O:=NewObj(K_LINE,2)
   Else O:=NewObj(K_POLYLINE,Cnt);
  For Q:=0 To Cnt-1 Do Begin
   O^.Pts^[Q].X:=Cx(IWs(At+Q*4));
   O^.Pts^[Q].Y:=Cy(IWs(At+Q*4+2));
  End;
  Style(O,O^.Kind=K_POLY);
 End;
 Procedure AddRect(L,T,R,B:LongInt;Ell:Boolean);
 Var O:PObj;
 Begin
  If Ell Then O:=NewObj(K_ELLIPSE,2) Else O:=NewObj(K_RECT,2);
  O^.Pts^[0].X:=Cx(L); O^.Pts^[0].Y:=Cy(T);
  O^.Pts^[1].X:=Cx(R); O^.Pts^[1].Y:=Cy(B);
  ObjNormalize2(O);
  Style(O,True);
 End;
 Procedure AddText(S,X,Y:LongInt;Len:LongInt);
 Var O:PObj;
     T:String;
     Q:LongInt;
 Begin
  If Len<=0 Then Exit;
  T:='';
  For Q:=0 To Len-1 Do If Length(T)<60 Then T:=T+Chr(IB(S+Q));
  O:=NewObj(K_TEXT,1);
  O^.Txt:=T;
  O^.TextSize:=Clamp(Round(Abs(FontH)*Sc),20,2000);
  O^.Pts^[0].X:=Cx(X);
  O^.Pts^[0].Y:=Cy(Y);
  O^.FillKind:=FK_SOLID;
  O^.FillCol:=ImpColor(TCol And 255,(TCol Shr 8) And 255,(TCol Shr 16) And 255);
  O^.OutCol:=-1;
  AddObj(O);
 End;
Begin
 LoadWMFFile:=False;
 FillChar(Tab,SizeOf(Tab),0);
 Pos:=0;
 Inch:=0;
 If IL(0)=LongInt($9AC6CDD7)Then Begin
  Inch:=IW(14);
  Pos:=22;
 End;
 If(IW(Pos+2)<>9)Then Exit;
 Pos:=Pos+IW(Pos+2)*2;
 If Inch>0 Then Sc:=254/Inch Else Sc:=1;
 If Inch>0 Then Pl:=True Else Pl:=False;
 OrgX:=0; OrgY:=0;
 HavePen:=False; HaveBrs:=False;
 TCol:=0; MoveX:=0; MoveY:=0; FontH:=200;
 INew:=ObjCount;
 While Pos+6<=ILen Do Begin
  Sz:=IL(Pos);
  Func:=IW(Pos+4);
  If(Sz<3)or(Func=0)Then Break;
  P:=Pos+6;
  Case Func Of
   $020B:Begin OrgY:=IWs(P); OrgX:=IWs(P+2); End;
   $0209:TCol:=IL(P);
   $02FA:Begin
     K:=Slot;
     Tab[K].Kind:=1; Tab[K].PStyle:=IW(P); Tab[K].PW:=IWs(P+2); Tab[K].PCol:=IL(P+6);
    End;
   $02FC:Begin
     K:=Slot;
     Tab[K].Kind:=2; Tab[K].BStyle:=IW(P); Tab[K].BCol:=IL(P+2);
    End;
   $02FB:Begin
     K:=Slot;
     Tab[K].Kind:=3; Tab[K].PW:=IWs(P);
    End;
   $012D:Begin
     K:=IW(P);
     If K<=127 Then Begin
      If Tab[K].Kind=1 Then Begin Pen:=Tab[K]; HavePen:=True; End
       Else If Tab[K].Kind=2 Then Begin Brs:=Tab[K]; HaveBrs:=True; End
       Else If Tab[K].Kind=3 Then FontH:=Tab[K].PW;
     End;
    End;
   $01F0:Begin
     K:=IW(P);
     If K<=127 Then Tab[K].Kind:=0;
    End;
   $0324:AddPoly(IW(P),P+2,True);
   $0325:AddPoly(IW(P),P+2,False);
   $0538:Begin
     N:=IW(P);
     If(N>0)and(N<=100)Then Begin
      J:=P+2+N*2;
      For K:=0 To N-1 Do Begin
       AddPoly(IW(P+2+K*2),J,True);
       J:=J+IW(P+2+K*2)*4;
      End;
     End;
    End;
   $041B:AddRect(IWs(P+6),IWs(P+4),IWs(P+2),IWs(P),False);
   $061C:AddRect(IWs(P+10),IWs(P+8),IWs(P+6),IWs(P+4),False);
   $0418:AddRect(IWs(P+6),IWs(P+4),IWs(P+2),IWs(P),True);
   $0214:Begin MoveY:=IWs(P); MoveX:=IWs(P+2); End;
   $0213:Begin
     K:=IWs(P);
     N:=IWs(P+2);
     O:=NewObj(K_LINE,2);
     O^.Pts^[0].X:=Cx(MoveX); O^.Pts^[0].Y:=Cy(MoveY);
     O^.Pts^[1].X:=Cx(N); O^.Pts^[1].Y:=Cy(K);
     Style(O,False);
     MoveX:=N; MoveY:=K;
    End;
   $0521:AddText(P+2,IWs(P+2+((IW(P)+1) Div 2)*2+2),IWs(P+2+((IW(P)+1) Div 2)*2),IW(P));
   $0A32:Begin
     K:=IW(P+4);
     N:=6;
     If(IW(P+6) And 6)<>0 Then N:=14;
     AddText(P+N,IWs(P+2),IWs(P),K);
    End;
  End;
  Pos:=Pos+Sz*2;
 End;
 If ObjCount<=INew Then Exit;
 NormalizeNew(1,Not Pl);
 LoadWMFFile:=True;
End;

{ ------------------------- point d'entree --------------------------- }

{ ------------------------------ GIF --------------------------------- }

Function LoadGIFFile:Boolean;
Var W,H,P,NCol,Tr,Mn,I,X,Y,Rw,Pass,Step,C,Prev,Code,Sz,Nx,Clr,Eoi,Cnt,Sp,First,Lf,NL:LongInt;
    Pal:Array[0..767] of Byte;
    Pre:Array[0..4095] of Integer;
    Suf:Array[0..4095] of Byte;
    Stk:Array[0..4096] of Byte;
    D,Idx,Pix,Alp:PBig;
    DN,Pos,Bits,Acc,Out:LongInt;
    Ilace,Ok:Boolean;
    LocalPal:Boolean;
Begin
 LoadGIFFile:=False;
 If(IB(0)<>Ord('G'))or(IB(1)<>Ord('I'))or(IB(2)<>Ord('F'))Then Exit;
 P:=10;
 NCol:=0;
 FillChar(Pal,SizeOf(Pal),0);
 If(IB(P) And $80)<>0 Then Begin
  NCol:=2 Shl (IB(P) And 7);
  For I:=0 To NCol*3-1 Do Pal[I]:=IB(13+I);
  P:=13+NCol*3;
 End
  Else P:=13;
 Tr:=-1;
 While P<ILen Do Begin
  C:=IB(P);
  If C=$21 Then Begin
   If(IB(P+1)=$F9)and((IB(P+3) And 1)<>0)Then Tr:=IB(P+6);
   Inc(P,2);
   While(P<ILen)and(IB(P)<>0)Do Inc(P,IB(P)+1);
   Inc(P);
   Continue;
  End;
  If C<>$2C Then Exit;
  W:=IW(P+5);
  H:=IW(P+7);
  Lf:=IB(P+9);
  Inc(P,10);
  If(W<1)or(H<1)or(W>10000)or(H>10000)Then Exit;
  If(Lf And $80)<>0 Then Begin
   NL:=2 Shl (Lf And 7);
   For I:=0 To NL*3-1 Do Pal[I]:=IB(P+I);
   Inc(P,NL*3);
  End;
  Ilace:=(Lf And $40)<>0;
  Mn:=IB(P);
  Inc(P);
  If(Mn<2)or(Mn>11)Then Exit;
  { regroupe les sous-blocs }
  GetMem(D,ILen+8);
  DN:=0;
  While(P<ILen)and(IB(P)<>0)Do Begin
   Sz:=IB(P);
   Move(IBuf^[P+1],D^[DN],Sz);
   Inc(DN,Sz);
   Inc(P,Sz+1);
  End;
  GetMem(Idx,W*H+8);
  FillChar(Idx^,W*H,0);
  Clr:=1 Shl Mn;
  Eoi:=Clr+1;
  Nx:=Clr+2;
  Sz:=Mn+1;
  Prev:=-1;
  Out:=0;
  Pos:=0; Bits:=0; Acc:=0;
  For I:=0 To Clr-1 Do Begin Pre[I]:=-1; Suf[I]:=I; End;
  While Out<W*H Do Begin
   While(Bits<Sz)and(Pos<DN)Do Begin
    Acc:=Acc Or(LongInt(D^[Pos]) Shl Bits);
    Inc(Pos);
    Inc(Bits,8);
   End;
   If Bits<Sz Then Break;
   Code:=Acc And((1 Shl Sz)-1);
   Acc:=Acc Shr Sz;
   Dec(Bits,Sz);
   If Code=Clr Then Begin
    Nx:=Clr+2; Sz:=Mn+1; Prev:=-1;
    Continue;
   End;
   If Code=Eoi Then Break;
   Sp:=0;
   If Code<Nx Then C:=Code
    Else Begin
     If Prev<0 Then Break;
     C:=Prev;
    End;
   While C>=0 Do Begin
    If Sp>4095 Then Break;
    Stk[Sp]:=Suf[C];
    Inc(Sp);
    C:=Pre[C];
   End;
   First:=Stk[Sp-1];
   If Code>=Nx Then Begin
    { cas KwKwK : on ajoute le premier caractere }
    Move(Stk[0],Stk[1],Sp);
    Stk[0]:=First;
    Inc(Sp);
    First:=Stk[Sp-1];
   End;
   While(Sp>0)and(Out<W*H)Do Begin
    Dec(Sp);
    Idx^[Out]:=Stk[Sp];
    Inc(Out);
   End;
   If(Prev>=0)and(Nx<4096)Then Begin
    Pre[Nx]:=Prev;
    Suf[Nx]:=First;
    Inc(Nx);
    If(Nx=(1 Shl Sz))and(Sz<12)Then Inc(Sz);
   End;
   Prev:=Code;
  End;
  FreeMem(D,ILen+8);
  GetMem(Pix,W*H*3);
  Alp:=NIL;
  If Tr>=0 Then Begin GetMem(Alp,W*H); End;
  { desentrelacement }
  Rw:=0;
  For Y:=0 To H-1 Do Begin
   If Ilace Then Begin
    { ordre des passes : 0,8,.. puis 4,12,.. puis 2,6,.. puis 1,3,.. }
    If Y<(H+7) Div 8 Then Rw:=Y*8
     Else If Y<(H+7) Div 8+(H+3) Div 8 Then Rw:=(Y-(H+7) Div 8)*8+4
     Else If Y<(H+7) Div 8+(H+3) Div 8+(H+1) Div 4 Then Rw:=(Y-(H+7) Div 8-(H+3) Div 8)*4+2
     Else Rw:=(Y-(H+7) Div 8-(H+3) Div 8-(H+1) Div 4)*2+1;
   End
    Else Rw:=Y;
   If Rw>=H Then Rw:=H-1;
   For X:=0 To W-1 Do Begin
    C:=Idx^[Y*W+X];
    Pix^[(Rw*W+X)*3]:=Pal[C*3];
    Pix^[(Rw*W+X)*3+1]:=Pal[C*3+1];
    Pix^[(Rw*W+X)*3+2]:=Pal[C*3+2];
    If Alp<>NIL Then Begin
     If C=Tr Then Alp^[Rw*W+X]:=0 Else Alp^[Rw*W+X]:=255;
    End;
   End;
  End;
  FreeMem(Idx,W*H+8);
  Ok:=AddImageBuf(W,H,Pix,Alp);
  FreeMem(Pix,W*H*3);
  If Alp<>NIL Then FreeMem(Alp,W*H);
  LoadGIFFile:=Ok;
  Exit;
 End;
End;

{ ------------------------------ TIFF -------------------------------- }

Var TifLE:Boolean;

Function T16(O:LongInt):LongInt;
Begin
 If TifLE Then T16:=IW(O) Else T16:=IB(O)*256+IB(O+1);
End;

Function T32(O:LongInt):LongInt;
Begin
 If TifLE Then T32:=IL(O) Else T32:=(T16(O) Shl 16)+T16(O+2);
End;

Function LoadTIFFFile:Boolean;
Var Ifd,N,I,Tag,Typ,Cnt,VOff,W,H,Bits,Comp,Phot,Spp,Rps,NStrips,SOff,SCnt,K,J,RB,Pos,Y,X,Cx:LongInt;
    SOffs,SCnts:Array[0..4095] of LongInt;
    CmapOff:LongInt;
    Raw,Pix:PBig;
    Ok:Boolean;
    V:LongInt;
 Function Val1(E:LongInt):LongInt;
 Begin
  If T16(E+2)=3 Then Val1:=T16(E+8) Else Val1:=T32(E+8);
 End;
 Function ArrAt(E,Idx:LongInt):LongInt;
 Var Tp,Base,Sz2:LongInt;
 Begin
  Tp:=T16(E+2);
  If Tp=3 Then Sz2:=2 Else Sz2:=4;
  If T32(E+4)*Sz2<=4 Then Base:=E+8 Else Base:=T32(E+8);
  If Tp=3 Then ArrAt:=T16(Base+Idx*2) Else ArrAt:=T32(Base+Idx*4);
 End;
Begin
 LoadTIFFFile:=False;
 If(IB(0)=Ord('I'))and(IB(1)=Ord('I'))Then TifLE:=True
  Else If(IB(0)=Ord('M'))and(IB(1)=Ord('M'))Then TifLE:=False
  Else Exit;
 If T16(2)<>42 Then Exit;
 Ifd:=T32(4);
 N:=T16(Ifd);
 W:=0; H:=0; Bits:=1; Comp:=1; Phot:=1; Spp:=1; Rps:=0; NStrips:=0; CmapOff:=0;
 For I:=0 To N-1 Do Begin
  Tag:=T16(Ifd+2+I*12);
  VOff:=Ifd+2+I*12;
  Case Tag Of
   256:W:=Val1(VOff);
   257:H:=Val1(VOff);
   258:Bits:=ArrAt(VOff,0);
   259:Comp:=Val1(VOff);
   262:Phot:=Val1(VOff);
   277:Spp:=Val1(VOff);
   278:Rps:=Val1(VOff);
   273:Begin
     NStrips:=T32(VOff+4);
     If NStrips>4096 Then NStrips:=4096;
     For K:=0 To NStrips-1 Do SOffs[K]:=ArrAt(VOff,K);
    End;
   279:Begin
     Cnt:=T32(VOff+4);
     If Cnt>4096 Then Cnt:=4096;
     For K:=0 To Cnt-1 Do SCnts[K]:=ArrAt(VOff,K);
    End;
   320:CmapOff:=T32(VOff+8);
  End;
 End;
 If(W<1)or(H<1)or(W>20000)or(H>20000)or(NStrips<1)Then Exit;
 If(Comp<>1)and(Comp<>32773)Then Exit;
 If Not(((Bits=8)and((Spp=1)or(Spp=3)or(Spp=4)))or((Bits=1)and(Spp=1)))Then Exit;
 If(Phot=3)and(Bits<>8)Then Exit;
 RB:=(W*Spp*Bits+7) Div 8;
 If RB*H>200000000 Then Exit;
 GetMem(Raw,RB*H+16);
 FillChar(Raw^,RB*H,0);
 Pos:=0;
 For K:=0 To NStrips-1 Do Begin
  SOff:=SOffs[K];
  SCnt:=SCnts[K];
  If SOff+SCnt>ILen Then SCnt:=ILen-SOff;
  If Comp=1 Then Begin
   If Pos+SCnt>RB*H Then SCnt:=RB*H-Pos;
   If SCnt>0 Then Move(IBuf^[SOff],Raw^[Pos],SCnt);
   Inc(Pos,SCnt);
  End
   Else Begin
    J:=0;
    While(J<SCnt)and(Pos<RB*H)Do Begin
     V:=IB(SOff+J);
     Inc(J);
     If V>=128 Then V:=V-256;
     If V>=0 Then Begin
      For Cx:=0 To V Do Begin
       If Pos<RB*H Then Begin Raw^[Pos]:=IB(SOff+J); Inc(Pos); End;
       Inc(J);
      End;
     End
      Else If V<>-128 Then Begin
       For Cx:=0 To -V Do Begin
        If Pos<RB*H Then Begin Raw^[Pos]:=IB(SOff+J); Inc(Pos); End;
       End;
       Inc(J);
      End;
    End;
   End;
 End;
 GetMem(Pix,W*H*3);
 For Y:=0 To H-1 Do
  For X:=0 To W-1 Do Begin
   I:=(Y*W+X)*3;
   If Spp>=3 Then Begin
    Pix^[I]:=Raw^[Y*RB+X*Spp];
    Pix^[I+1]:=Raw^[Y*RB+X*Spp+1];
    Pix^[I+2]:=Raw^[Y*RB+X*Spp+2];
   End
    Else If Bits=1 Then Begin
     V:=(Raw^[Y*RB+X Div 8] Shr (7-(X And 7))) And 1;
     If Phot=0 Then V:=1-V;
     V:=V*255;
     Pix^[I]:=V; Pix^[I+1]:=V; Pix^[I+2]:=V;
    End
    Else Begin
     V:=Raw^[Y*RB+X];
     If Phot=3 Then Begin
      Pix^[I]:=T16(CmapOff+V*2) Shr 8;
      Pix^[I+1]:=T16(CmapOff+(256+V)*2) Shr 8;
      Pix^[I+2]:=T16(CmapOff+(512+V)*2) Shr 8;
     End
      Else Begin
       If Phot=0 Then V:=255-V;
       Pix^[I]:=V; Pix^[I+1]:=V; Pix^[I+2]:=V;
      End;
    End;
  End;
 FreeMem(Raw,RB*H+16);
 Ok:=AddImageBuf(W,H,Pix,NIL);
 FreeMem(Pix,W*H*3);
 Rps:=0;
 LoadTIFFFile:=Ok;
End;

{ ------------------------------ JPEG -------------------------------- }

Const
 ZigZag:Array[0..63] of Byte=(0,1,8,16,9,2,3,10,17,24,32,25,18,11,4,5,12,19,26,33,40,48,41,34,27,20,13,6,
  7,14,21,28,35,42,49,56,57,50,43,36,29,22,15,23,30,37,44,51,58,59,52,45,38,31,39,46,53,60,61,54,47,55,62,63);

Type
 TJHuff=Record
  Cnt:Array[1..16] of Integer;
  Sym:Array[0..255] of Byte;
  Ok:Boolean;
 End;
 TJComp=Record
  Id,H,V,Tq,Td,Ta:Integer;
  Pred:LongInt;
  PW,PH:LongInt;
  Plane:PBig;
 End;

Var
 JP:LongInt;       { position de lecture }
 JBits,JAcc:LongInt;
 JBad:Boolean;

Function JBit:Integer;
Var B:LongInt;
Begin
 If JBits=0 Then Begin
  If JP>=ILen Then Begin JBad:=True; JBit:=0; Exit; End;
  B:=IB(JP);
  Inc(JP);
  If B=$FF Then Begin
   If IB(JP)=0 Then Inc(JP)
    Else Begin Dec(JP); JBad:=True; JBit:=0; Exit; End;
  End;
  JAcc:=B;
  JBits:=8;
 End;
 Dec(JBits);
 JBit:=(JAcc Shr JBits) And 1;
End;

Function JRecv(N:Integer):LongInt;
Var V:LongInt;
    I:Integer;
Begin
 V:=0;
 For I:=1 To N Do V:=(V Shl 1)+JBit;
 JRecv:=V;
End;

Function JExt(V:LongInt;N:Integer):LongInt;
Begin
 If(N>0)and(V<(1 Shl (N-1)))Then JExt:=V-(1 Shl N)+1 Else JExt:=V;
End;

Function JDec(Var H:TJHuff):Integer;
Var Code,First,Index,Count:LongInt;
    L:Integer;
Begin
 Code:=0; First:=0; Index:=0;
 For L:=1 To 16 Do Begin
  Code:=(Code Shl 1)+JBit;
  If JBad Then Begin JDec:=0; Exit; End;
  Count:=H.Cnt[L];
  If Code-Count<First Then Begin
   JDec:=H.Sym[Index+(Code-First)];
   Exit;
  End;
  Inc(Index,Count);
  First:=(First+Count) Shl 1;
 End;
 JBad:=True;
 JDec:=0;
End;

Var
 JCos:Array[0..7,0..7] of Double;
 JCosReady:Boolean;

Procedure JIdct(Var Cf:Array of Double;Out:PBig;Stride:LongInt);
Var T:Array[0..63] of Double;
    X,Y,U,V:Integer;
    S:Double;
    R:LongInt;
Begin
 If Not JCosReady Then Begin
  For X:=0 To 7 Do
   For U:=0 To 7 Do Begin
    JCos[X,U]:=Cos((2*X+1)*U*Pi/16);
    If U=0 Then JCos[X,U]:=JCos[X,U]*Sqrt(0.5);
   End;
  JCosReady:=True;
 End;
 For Y:=0 To 7 Do
  For X:=0 To 7 Do Begin
   S:=0;
   For U:=0 To 7 Do S:=S+Cf[Y*8+U]*JCos[X,U];
   T[Y*8+X]:=S/2;
  End;
 For X:=0 To 7 Do
  For Y:=0 To 7 Do Begin
   S:=0;
   For V:=0 To 7 Do S:=S+T[V*8+X]*JCos[Y,V];
   R:=Round(S/2+128);
   If R<0 Then R:=0;
   If R>255 Then R:=255;
   Out^[Y*Stride+X]:=R;
  End;
End;

Function LoadJPEGFile:Boolean;
Var P,M,Len,I,J,K,Ri,W,H,Nc,Hm,Vm,McuX,McuY,Mx,My,C,Bx,By,Rst,Cnt,SX,SY,T,Run,Sz:LongInt;
    Q:Array[0..3,0..63] of Integer;
    Hdc,Hac:Array[0..3] of TJHuff;
    Cm:Array[0..2] of TJComp;
    Cf:Array[0..63] of Double;
    Pix:PBig;
    Ok:Boolean;
    Dc,Rs:Integer;
    Yv,Cb,Cr,Rr,Gg,Bb:Double;
    ScanDone:Boolean;
 Procedure Block(Var Cp:TJComp;Bxx,Byy:LongInt);
 Var Kk:Integer;
     Tt,Ss,Rr2:Integer;
     Diff:LongInt;
 Begin
  FillChar(Cf,SizeOf(Cf),0);
  Tt:=JDec(Hdc[Cp.Td]);
  Diff:=JExt(JRecv(Tt),Tt);
  Inc(Cp.Pred,Diff);
  Cf[0]:=Cp.Pred*Q[Cp.Tq,0];
  Kk:=1;
  While Kk<64 Do Begin
   Rs:=JDec(Hac[Cp.Ta]);
   If JBad Then Exit;
   Rr2:=Rs Shr 4;
   Ss:=Rs And 15;
   If Ss=0 Then Begin
    If Rr2=15 Then Begin Inc(Kk,16); Continue; End;
    Break;
   End;
   Inc(Kk,Rr2);
   If Kk>63 Then Break;
   Cf[ZigZag[Kk]]:=JExt(JRecv(Ss),Ss)*Q[Cp.Tq,ZigZag[Kk]];
   Inc(Kk);
  End;
  JIdct(Cf,PBig(@Cp.Plane^[Byy*8*Cp.PW+Bxx*8]),Cp.PW);
 End;
Begin
 LoadJPEGFile:=False;
 If(IB(0)<>$FF)or(IB(1)<>$D8)Then Exit;
 FillChar(Q,SizeOf(Q),0);
 FillChar(Hdc,SizeOf(Hdc),0);
 FillChar(Hac,SizeOf(Hac),0);
 FillChar(Cm,SizeOf(Cm),0);
 P:=2;
 Ri:=0; W:=0; H:=0; Nc:=0;
 ScanDone:=False;
 While(P+4<ILen)and Not ScanDone Do Begin
  If IB(P)<>$FF Then Begin Inc(P); Continue; End;
  M:=IB(P+1);
  If(M=$FF)or(M=0)or((M>=$D0)and(M<=$D8))Then Begin Inc(P); Continue; End;
  Len:=(IB(P+2) Shl 8)+IB(P+3);
  Case M Of
   $DB:Begin
     I:=P+4;
     While I<P+2+Len Do Begin
      T:=IB(I);
      Inc(I);
      For K:=0 To 63 Do Begin
       If(T Shr 4)=0 Then Begin Q[T And 3,ZigZag[K]]:=IB(I); Inc(I); End
        Else Begin Q[T And 3,ZigZag[K]]:=(IB(I) Shl 8)+IB(I+1); Inc(I,2); End;
      End;
     End;
    End;
   $C0,$C1:Begin
     W:=(IB(P+7) Shl 8)+IB(P+8);
     H:=(IB(P+5) Shl 8)+IB(P+6);
     Nc:=IB(P+9);
     If(Nc<>1)and(Nc<>3)Then Exit;
     For I:=0 To Nc-1 Do Begin
      Cm[I].Id:=IB(P+10+I*3);
      Cm[I].H:=IB(P+11+I*3) Shr 4;
      Cm[I].V:=IB(P+11+I*3) And 15;
      Cm[I].Tq:=IB(P+12+I*3) And 3;
     End;
    End;
   $C2,$C3,$C5,$C6,$C7,$C9,$CA,$CB,$CD,$CE,$CF:Exit;
   $C4:Begin
     I:=P+4;
     While I<P+2+Len Do Begin
      T:=IB(I);
      Inc(I);
      Cnt:=0;
      If(T Shr 4)=0 Then Begin
       For K:=1 To 16 Do Begin Hdc[T And 3].Cnt[K]:=IB(I+K-1); Inc(Cnt,IB(I+K-1)); End;
       Inc(I,16);
       For K:=0 To Cnt-1 Do If K<256 Then Hdc[T And 3].Sym[K]:=IB(I+K);
      End
       Else Begin
        For K:=1 To 16 Do Begin Hac[T And 3].Cnt[K]:=IB(I+K-1); Inc(Cnt,IB(I+K-1)); End;
        Inc(I,16);
        For K:=0 To Cnt-1 Do If K<256 Then Hac[T And 3].Sym[K]:=IB(I+K);
       End;
      Inc(I,Cnt);
     End;
    End;
   $DD:Ri:=(IB(P+4) Shl 8)+IB(P+5);
   $DA:Begin
     For I:=0 To IB(P+4)-1 Do
      For K:=0 To Nc-1 Do
       If Cm[K].Id=IB(P+5+I*2)Then Begin
        Cm[K].Td:=IB(P+6+I*2) Shr 4;
        Cm[K].Ta:=IB(P+6+I*2) And 15;
       End;
     P:=P+2+Len;
     ScanDone:=True;
     Continue;
    End;
  End;
  P:=P+2+Len;
 End;
 If(W<1)or(H<1)or(Nc=0)or(W>12000)or(H>12000)Then Exit;
 Hm:=1; Vm:=1;
 For I:=0 To Nc-1 Do Begin
  If Cm[I].H>Hm Then Hm:=Cm[I].H;
  If Cm[I].V>Vm Then Vm:=Cm[I].V;
  If(Cm[I].H<1)or(Cm[I].V<1)Then Exit;
 End;
 McuX:=(W+8*Hm-1) Div (8*Hm);
 McuY:=(H+8*Vm-1) Div (8*Vm);
 For I:=0 To Nc-1 Do Begin
  Cm[I].PW:=McuX*Cm[I].H*8;
  Cm[I].PH:=McuY*Cm[I].V*8;
  GetMem(Cm[I].Plane,Cm[I].PW*Cm[I].PH+8);
  FillChar(Cm[I].Plane^,Cm[I].PW*Cm[I].PH,128);
  Cm[I].Pred:=0;
 End;
 JP:=P;
 JBits:=0;
 JBad:=False;
 Rst:=0;
 For My:=0 To McuY-1 Do
  For Mx:=0 To McuX-1 Do Begin
   If(Ri>0)and(Rst=Ri)Then Begin
    { marqueur RSTn }
    JBits:=0;
    While(JP<ILen-1)and Not((IB(JP)=$FF)and(IB(JP+1)>=$D0)and(IB(JP+1)<=$D7))Do Inc(JP);
    Inc(JP,2);
    For C:=0 To Nc-1 Do Cm[C].Pred:=0;
    Rst:=0;
   End;
   For C:=0 To Nc-1 Do
    For By:=0 To Cm[C].V-1 Do
     For Bx:=0 To Cm[C].H-1 Do
      If Not JBad Then Block(Cm[C],Mx*Cm[C].H+Bx,My*Cm[C].V+By);
   Inc(Rst);
  End;
 GetMem(Pix,W*H*3);
 For SY:=0 To H-1 Do
  For SX:=0 To W-1 Do Begin
   I:=(SY*W+SX)*3;
   Yv:=Cm[0].Plane^[(SY*Cm[0].V Div Vm)*Cm[0].PW+(SX*Cm[0].H Div Hm)];
   If Nc=3 Then Begin
    Cb:=Cm[1].Plane^[(SY*Cm[1].V Div Vm)*Cm[1].PW+(SX*Cm[1].H Div Hm)]-128;
    Cr:=Cm[2].Plane^[(SY*Cm[2].V Div Vm)*Cm[2].PW+(SX*Cm[2].H Div Hm)]-128;
    Rr:=Yv+1.402*Cr;
    Gg:=Yv-0.344136*Cb-0.714136*Cr;
    Bb:=Yv+1.772*Cb;
    Pix^[I]:=Clamp(Round(Rr),0,255);
    Pix^[I+1]:=Clamp(Round(Gg),0,255);
    Pix^[I+2]:=Clamp(Round(Bb),0,255);
   End
    Else Begin
     Pix^[I]:=Round(Yv); Pix^[I+1]:=Round(Yv); Pix^[I+2]:=Round(Yv);
    End;
  End;
 For I:=0 To Nc-1 Do FreeMem(Cm[I].Plane,Cm[I].PW*Cm[I].PH+8);
 Ok:=AddImageBuf(W,H,Pix,NIL);
 FreeMem(Pix,W*H*3);
 Run:=0; Sz:=0; Dc:=0; Ri:=0;
 LoadJPEGFile:=Ok;
End;

{ ------------------------------ EMF --------------------------------- }

Function LoadEMFFile:Boolean;
Type
 TEObj=Record
  Kind:Byte;
  PStyle:LongInt;
  PW:LongInt;
  PCol,BCol:LongInt;
  BStyle:LongInt;
 End;
Var Pos,Sz,Typ,I,K,N,J,BL,BT,BRr,BB,FL,FR:LongInt;
    Tab:Array[0..255] of TEObj;
    Pen,Brs:TEObj;
    HavePen,HaveBrs:Boolean;
    Sc:Double;
    TCol,MoveX,MoveY:LongInt;
    O:PObj;
 Function Cx(V:LongInt):LongInt;
 Begin
  Cx:=Round((V-BL)*Sc);
 End;
 Function Cy(V:LongInt):LongInt;
 Begin
  Cy:=Round((V-BT)*Sc);
 End;
 Procedure Style(O:PObj;Closed:Boolean);
 Begin
  If HavePen and(Pen.PStyle<>5)Then Begin
   O^.OutCol:=ImpColor(Pen.PCol And 255,(Pen.PCol Shr 8) And 255,(Pen.PCol Shr 16) And 255);
   O^.OutW:=Max(1,Round(Pen.PW*Sc));
  End
   Else O^.OutCol:=-1;
  If Closed and HaveBrs and(Brs.BStyle<>1)Then Begin
   O^.FillKind:=FK_SOLID;
   O^.FillCol:=ImpColor(Brs.BCol And 255,(Brs.BCol Shr 8) And 255,(Brs.BCol Shr 16) And 255);
  End
   Else Begin
    O^.FillKind:=FK_NONE;
    O^.FillCol:=-1;
   End;
  If(O^.OutCol<0)and(O^.FillKind=FK_NONE)Then O^.OutCol:=0;
  O^.Closed:=Closed;
  AddObj(O);
 End;
 { points de l'enregistrement : 16 bits (Short) ou 32 bits }
 Procedure Poly(At,Cnt:LongInt;Short,Closed:Boolean);
 Var O:PObj;
     Q:LongInt;
 Begin
  If(Cnt<2)or(Cnt>4000)Then Exit;
  If Closed and(Cnt>=3)Then O:=NewObj(K_POLY,Cnt)
   Else If Cnt=2 Then O:=NewObj(K_LINE,2)
   Else O:=NewObj(K_POLYLINE,Cnt);
  For Q:=0 To Cnt-1 Do
   If Short Then Begin
    O^.Pts^[Q].X:=Cx(IWs(At+Q*4));
    O^.Pts^[Q].Y:=Cy(IWs(At+Q*4+2));
   End
    Else Begin
     O^.Pts^[Q].X:=Cx(IL(At+Q*8));
     O^.Pts^[Q].Y:=Cy(IL(At+Q*8+4));
    End;
  Style(O,O^.Kind=K_POLY);
 End;
 Procedure Box(At:LongInt;Ell:Boolean);
 Var O:PObj;
 Begin
  If Ell Then O:=NewObj(K_ELLIPSE,2) Else O:=NewObj(K_RECT,2);
  O^.Pts^[0].X:=Cx(IL(At)); O^.Pts^[0].Y:=Cy(IL(At+4));
  O^.Pts^[1].X:=Cx(IL(At+8)); O^.Pts^[1].Y:=Cy(IL(At+12));
  ObjNormalize2(O);
  Style(O,True);
 End;
Begin
 LoadEMFFile:=False;
 If(IL(0)<>1)or(IL(40)<>$464D4520)Then Exit;
 BL:=IL(8); BT:=IL(12); BRr:=IL(16); BB:=IL(20);
 FL:=IL(24); FR:=IL(32);
 If BRr-BL>0 Then Sc:=(FR-FL)/10/(BRr-BL) Else Sc:=1;
 If Sc<=0 Then Sc:=1;
 FillChar(Tab,SizeOf(Tab),0);
 HavePen:=False; HaveBrs:=False;
 TCol:=0; MoveX:=0; MoveY:=0;
 INew:=ObjCount;
 Pos:=0;
 While Pos+8<=ILen Do Begin
  Typ:=IL(Pos);
  Sz:=IL(Pos+4);
  If(Sz<8)or(Typ=14)Then Break;
  Case Typ Of
   37:Begin
     K:=IL(Pos+8);
     If K<0 Then Begin
      { objets de reserve : bit de poids fort }
      K:=K And $7FFFFFFF;
      Case K Of
       4:Begin Brs.BStyle:=0; Brs.BCol:=0; HaveBrs:=True; End;
       0:Begin Brs.BStyle:=0; Brs.BCol:=$FFFFFF; HaveBrs:=True; End;
       5:Begin Brs.BStyle:=1; HaveBrs:=True; End;
       7:Begin Pen.PStyle:=0; Pen.PW:=1; Pen.PCol:=0; HavePen:=True; End;
       6:Begin Pen.PStyle:=0; Pen.PW:=1; Pen.PCol:=$FFFFFF; HavePen:=True; End;
       8:Begin Pen.PStyle:=5; HavePen:=True; End;
      End;
     End
      Else If(K>=0)and(K<=255)Then Begin
       If Tab[K].Kind=1 Then Begin Pen:=Tab[K]; HavePen:=True; End
        Else If Tab[K].Kind=2 Then Begin Brs:=Tab[K]; HaveBrs:=True; End;
      End;
    End;
   38:Begin
     K:=IL(Pos+8);
     If(K>=0)and(K<=255)Then Begin
      Tab[K].Kind:=1; Tab[K].PStyle:=IL(Pos+12); Tab[K].PW:=IL(Pos+16); Tab[K].PCol:=IL(Pos+24);
     End;
    End;
   95:Begin
     K:=IL(Pos+8);
     If(K>=0)and(K<=255)Then Begin
      Tab[K].Kind:=1; Tab[K].PStyle:=IL(Pos+28) And 15; Tab[K].PW:=IL(Pos+32); Tab[K].PCol:=IL(Pos+40);
     End;
    End;
   39:Begin
     K:=IL(Pos+8);
     If(K>=0)and(K<=255)Then Begin
      Tab[K].Kind:=2; Tab[K].BStyle:=IL(Pos+12); Tab[K].BCol:=IL(Pos+16);
     End;
    End;
   40:Begin
     K:=IL(Pos+8);
     If(K>=0)and(K<=255)Then Tab[K].Kind:=0;
    End;
   24:TCol:=IL(Pos+8);
   86:Poly(Pos+28,IL(Pos+24),True,True);
   87:Poly(Pos+28,IL(Pos+24),True,False);
   3:Poly(Pos+28,IL(Pos+24),False,True);
   4:Poly(Pos+28,IL(Pos+24),False,False);
   91:Begin
     N:=IL(Pos+24);
     If(N>0)and(N<=100)Then Begin
      J:=Pos+32+N*4;
      For K:=0 To N-1 Do Begin
       Poly(J,IL(Pos+32+K*4),True,True);
       J:=J+IL(Pos+32+K*4)*4;
      End;
     End;
    End;
   43:Box(Pos+8,False);
   42:Box(Pos+8,True);
   27:Begin MoveX:=IL(Pos+8); MoveY:=IL(Pos+12); End;
   54:Begin
     O:=NewObj(K_LINE,2);
     O^.Pts^[0].X:=Cx(MoveX); O^.Pts^[0].Y:=Cy(MoveY);
     O^.Pts^[1].X:=Cx(IL(Pos+8)); O^.Pts^[1].Y:=Cy(IL(Pos+12));
     Style(O,False);
     MoveX:=IL(Pos+8); MoveY:=IL(Pos+12);
    End;
  End;
  Pos:=Pos+Sz;
 End;
 If ObjCount<=INew Then Exit;
 NormalizeNew(1,True);
 LoadEMFFile:=True;
End;

Function ExtIs(Const E,List:String):Boolean;
Begin
 ExtIs:=Pos(E+';',List+';')>0;
End;

Function LoadForeign(Const Name:String;Append:Boolean):Boolean;
Var E:String;
    Ok:Boolean;
Begin
 LoadForeign:=False;
 E:=ExtOf(Name);
 If Not ReadWhole(Name)Then Exit;
 If Not Append Then Begin
  NewDocument;
  PageW:=2100;
  PageH:=2970;
 End;
 INewDoc:=Not Append;
 INew:=ObjCount;
 Ok:=False;
 If E='.DXF' Then Begin
  FreeWhole;
  Ok:=LoadDXFFile(Name);
 End
  Else Begin
   TBuf:=IBuf;
   If(E='.EPS')or(E='.PS')or(E='.AI')Then Begin
    If(IB(0)=Ord('%'))and(IB(1)=Ord('P'))and(IB(2)=Ord('D'))and(IB(3)=Ord('F'))Then Ok:=LoadPDFFile
     Else Ok:=LoadPSFile;
   End
    Else If E='.PDF' Then Ok:=LoadPDFFile
    Else If E='.WMF' Then Ok:=LoadWMFFile
    Else If E='.BMP' Then Ok:=LoadBMPFile
    Else If E='.PCX' Then Ok:=LoadPCXFile
    Else If E='.PNG' Then Ok:=LoadPNGFile
    Else If E='.GIF' Then Ok:=LoadGIFFile
    Else If(E='.TIF')or(E='.TIFF')Then Ok:=LoadTIFFFile
    Else If(E='.JPG')or(E='.JPEG')Then Ok:=LoadJPEGFile
    Else If E='.EMF' Then Ok:=LoadEMFFile;
   FreeWhole;
  End;
 If Not Append Then FromCorel:=True;
 LoadForeign:=Ok;
End;

{ ------------------------- Acces aux donnees ----------------------- }

Function D32(O:LongInt):LongInt;
Begin
 If(O<0)or(O+4>DatLen)Then Begin
  D32:=0;
  Exit;
 End;
 D32:=LongInt(Dat^[O])Or(LongInt(Dat^[O+1])Shl 8)Or(LongInt(Dat^[O+2])Shl 16)Or(LongInt(Dat^[O+3])Shl 24);
End;

Function D16(O:LongInt):LongInt;
Begin
 If(O<0)or(O+2>DatLen)Then Begin
  D16:=0;
  Exit;
 End;
 D16:=LongInt(Dat^[O])Or(LongInt(Dat^[O+1])Shl 8);
End;

Function D16s(O:LongInt):LongInt;
Var V:LongInt;
Begin
 V:=D16(O);
 If V>=32768 Then V:=V-65536;
 D16s:=V;
End;

Function DDbl(O:LongInt):Double;
Var R:Double;
Begin
 R:=0;
 If(O>=0)and(O+8<=DatLen)Then Move(Dat^[O],R,8);
 DDbl:=R;
End;

Function TagAt(O:LongInt):String;
Var S:String;
    I:Integer;
Begin
 S:='';
 If(O>=0)and(O+4<=DatLen)Then
  For I:=0 To 3 Do S:=S+Chr(Dat^[O+I]);
 TagAt:=S;
End;

{ ------------------------- Couleurs et tables ---------------------- }

Function ColorPal(Model:LongInt;B0,B1,B2,B3:Integer):Integer;
Var R,G,B:Integer;
    C,M,Y,K:Real;
Begin
 R:=128; G:=128; B:=128;
 Case Model Of
  5:Begin R:=B2; G:=B1; B:=B0; End;
  2,3,$11:Begin
   If Model=2 Then Begin
    C:=B0/100; M:=B1/100; Y:=B2/100; K:=B3/100;
   End
    Else Begin
     C:=B0/255; M:=B1/255; Y:=B2/255; K:=B3/255;
    End;
   R:=Round(255*(1-C)*(1-K));
   G:=Round(255*(1-M)*(1-K));
   B:=Round(255*(1-Y)*(1-K));
  End;
  4:Begin R:=255-B0; G:=255-B1; B:=255-B2; End;
  9:Begin R:=B0; G:=B0; B:=B0; End;
 End;
 If R<0 Then R:=0; If R>255 Then R:=255;
 If G<0 Then G:=0; If G>255 Then G:=255;
 If B<0 Then B:=0; If B>255 Then B:=255;
 ColorPal:=AddPalColor(R,G,B);
End;

Function ColorAt(O:LongInt):Integer;
Begin
 ColorAt:=ColorPal(D16(O),D32(O+8) And 255,(D32(O+8) Shr 8)And 255,
                   (D32(O+8) Shr 16)And 255,(D32(O+8) Shr 24)And 255);
End;

Function HashSlot(Id:LongInt):Integer;
Begin
 If Id<0 Then Id:=-(Id+1);
 HashSlot:=Integer(Id Mod HASH_N);
End;

Function FindFill(Id:LongInt):Integer;
Var S,N:Integer;
Begin
 FindFill:=-1;
 If Id=0 Then Exit;
 S:=HashSlot(Id);
 For N:=1 To HASH_N Do Begin
  If FillTab^[S].Id=Id Then Begin FindFill:=S; Exit; End;
  If FillTab^[S].Id=0 Then Exit;
  S:=(S+1) Mod HASH_N;
 End;
End;

Function FindOutl(Id:LongInt):Integer;
Var S,N:Integer;
Begin
 FindOutl:=-1;
 If Id=0 Then Exit;
 S:=HashSlot(Id);
 For N:=1 To HASH_N Do Begin
  If OutlTab^[S].Id=Id Then Begin FindOutl:=S; Exit; End;
  If OutlTab^[S].Id=0 Then Exit;
  S:=(S+1) Mod HASH_N;
 End;
End;

Procedure ReadFild(B,Sz:LongInt);
Var R:TFillRec;
    S,N,Cnt,Typ:LongInt;
Begin
 If Sz<8 Then Exit;
 R.Id:=D32(B);
 If R.Id=0 Then Exit;
 Typ:=D16(B+4);
 R.Kind:=FK_NONE;
 R.Special:=D16(B+6)=$F0FF;
 R.C1:=-1;
 R.C2:=15;
 R.GX:=0;
 R.GY:=0;
 R.Bmp:=0;
 R.TW:=0;
 R.TH:=0;
 Case Typ Of
  0:;
  1:If Sz>=20 Then Begin
   R.Kind:=FK_SOLID;
   R.C1:=ColorAt(B+8);
  End;
  2:Begin
   Cnt:=D32(B+52);
   If(Sz>=56)and(Cnt>=2)and(Cnt<64)and(56+16*Cnt<=Sz)Then Begin
    R.Kind:=FK_GRADV;
    { type 2 : radial, 3 : conique, 4 : carre }
    If(D32(B+8)>=2)and(D32(B+8)<=4)Then Begin
     R.Kind:=FK_RADIAL;
     If D32(B+8)=3 Then R.Kind:=FK_CONIC;
     If D32(B+8)=4 Then R.Kind:=FK_SQUARE;
     R.GX:=ShortInt(Clamp(D32(B+36),-100,100));
     R.GY:=ShortInt(Clamp(D32(B+40),-100,100));
    End;
    R.C1:=ColorAt(B+56);
    R.C2:=ColorAt(B+56+16*(Cnt-1));
   End
    Else Begin
     R.Kind:=FK_SOLID;
     R.C1:=7;
    End;
  End;
 Else Begin
  R.Kind:=FK_SOLID;
  R.C1:=7;
  { motif a deux couleurs : le dessin du motif n'est pas relu, on le remplace
    par une trame de ces deux couleurs }
  If(Typ=7)and(Sz>=60)and Not C9Old Then Begin
   R.Kind:=FK_PATTERN;
   R.C1:=ColorAt(B+28);
   R.C2:=ColorAt(B+44);
  End;
  { motif en couleurs, texture : bitmap en cache, designe par son numero }
  If(Typ>=9)and(Typ<=11)and(Sz>=52)and Not C9Old Then Begin
   R.Kind:=FK_IMAGE;
   R.Bmp:=D32(B+48);
   R.TW:=D32(B+32);
   R.TH:=D32(B+36);
  End;
 End;
 End;
 S:=HashSlot(R.Id);
 For N:=1 To HASH_N Do Begin
  If(FillTab^[S].Id=0)or(FillTab^[S].Id=R.Id)Then Break;
  S:=(S+1) Mod HASH_N;
 End;
 FillTab^[S]:=R;
End;

Procedure ReadOutl(B,Sz:LongInt);
Var R:TOutlRec;
    S,N:LongInt;
Begin
 If(Not C9Old)and(Sz<88)Then Exit;
 If C9Old and(Sz<28)Then Exit;
 R.Id:=D32(B);
 If R.Id=0 Then Exit;
 If C9Old Then R.W:=D16(B+10)*254 Else R.W:=D32(B+12);
 If OwnExport and(D16(B+4)=1)Then R.W:=0;
 If C9Old Then R.C:=ColorAt(B+16) Else R.C:=ColorAt(B+76);
 S:=HashSlot(R.Id);
 For N:=1 To HASH_N Do Begin
  If(OutlTab^[S].Id=0)or(OutlTab^[S].Id=R.Id)Then Break;
  S:=(S+1) Mod HASH_N;
 End;
 OutlTab^[S]:=R;
End;

Procedure ReadStyles(B,Sz:LongInt);
Var O,N,I:LongInt;
Begin
 SNF:=0; SNO:=0;
 StyOff:=B;
 StyLen:=Sz;
 If Sz<16 Then Exit;
 O:=B+4;
 N:=D32(O);
 Inc(O,4);
 If(N<0)or(N>1000)Then Exit;
 For I:=0 To N-1 Do Begin
  SKeyF[I]:=D32(O);
  SValF[I]:=D32(O+8);
  Inc(O,12);
 End;
 SNF:=N;
 N:=D32(O);
 Inc(O,4);
 If(N<0)or(N>1000)Then Exit;
 For I:=0 To N-1 Do Begin
  SKeyO[I]:=D32(O);
  SValO[I]:=D32(O+8);
  Inc(O,12);
 End;
 SNO:=N;
End;

{ ------------------------- Objets ---------------------------------- }

{ Termine le sous-chemin en cours : il rejoint la courbe composee de l'objet }
{ ------------------------- Bitmaps --------------------------------- }

Const
 BMAP_N=4096;

Var
 BmpId:Array[0..BMAP_N-1] of LongInt;
 BmpImg:Array[0..BMAP_N-1] of Integer;
 BmpOW,BmpOH:Array[0..BMAP_N-1] of LongInt;
 BmpUsed:Array[0..BMAP_N-1] of Boolean;
 BmpN:Integer;

{ Bloc 'bmp ' : numero, en-tete DIB (repere 'RI'), palette eventuelle puis
  points a la fin du bloc, ligne du bas en premier. Modeles : 1 = RVB 24 bits,
  3 = RVBA 32 bits, 10 = 8 bits avec palette (768 octets avant les points) }
Procedure DecodeBmp(B,Sz:LongInt);
Var M,I,Model,W,H,Bpp,Stride,Size,P,PalOff,Sc,NW,NH,X,Y,SX,SY,Row,Col,O,V:LongInt;
    SumR,SumG,SumB,SumA,SumW,Cnt,Rr,Gg,Bb,Aa,Wt:LongInt;
    HasA,Gray:Boolean;
    Idx:Integer;
    Im:PImage;
Begin
 If C9Old Then Exit;
 If(BmpN>=BMAP_N)or(Sz<80)Then Exit;
 For I:=0 To BmpN-1 Do
  If BmpId[I]=D32(B)Then Exit;
 M:=-1;
 For I:=24 To 56 Do
  If(I+46<=Sz)and(Dat^[B+I]=82)and(Dat^[B+I+1]=73)Then Begin
   M:=I;
   Break;
  End;
 If M<0 Then Exit;
 Model:=D32(B+M+14);
 W:=D32(B+M+22);
 H:=D32(B+M+26);
 Bpp:=D32(B+M+34);
 Stride:=D32(B+M+38);
 Size:=D32(B+M+42);
 If(W<1)or(W>30000)or(H<1)or(H>30000)or(Stride<1)or(Size<1)Then Exit;
 If(Size>Sz-(M+46))or(Stride*H>Size)Then Exit;
 If(Bpp<>1)and(Bpp<>8)and(Bpp<>24)and(Bpp<>32)Then Exit;
 If Stride<(W*Bpp+7) Div 8 Then Exit;
 P:=B+Sz-Size;
 PalOff:=P-768;
 Gray:=(Bpp=8)and(PalOff<B+M+46);
 HasA:=(Bpp=32)and(Model=3);
 Sc:=1;
 While(W Div Sc>IMG_SIDE)or(H Div Sc>IMG_SIDE)Do Inc(Sc);
 NW:=W Div Sc;
 NH:=H Div Sc;
 If NW<1 Then NW:=1;
 If NH<1 Then NH:=1;
 ImgPalSetup;
 Idx:=ImgNew(NW,NH,HasA);
 If Idx=0 Then Exit;
 Im:=Imgs[Idx];
 For Y:=0 To NH-1 Do
  For X:=0 To NW-1 Do Begin
   SumR:=0; SumG:=0; SumB:=0; SumA:=0; SumW:=0; Cnt:=0;
   For SY:=0 To Sc-1 Do
    For SX:=0 To Sc-1 Do Begin
     Row:=H-1-(Y*Sc+SY);
     If Row<0 Then Row:=0;
     Col:=X*Sc+SX;
     If Col>=W Then Col:=W-1;
     O:=P+Row*Stride;
     Aa:=255;
     Case Bpp Of
      24:Begin
       Bb:=Dat^[O+Col*3]; Gg:=Dat^[O+Col*3+1]; Rr:=Dat^[O+Col*3+2];
      End;
      32:Begin
       Bb:=Dat^[O+Col*4]; Gg:=Dat^[O+Col*4+1]; Rr:=Dat^[O+Col*4+2];
       If HasA Then Aa:=Dat^[O+Col*4+3];
      End;
      8:Begin
       V:=Dat^[O+Col];
       If Gray Then Begin Rr:=V; Gg:=V; Bb:=V; End
        Else Begin
         Bb:=Dat^[PalOff+3*V]; Gg:=Dat^[PalOff+3*V+1]; Rr:=Dat^[PalOff+3*V+2];
        End;
      End;
     Else Begin
      V:=(Dat^[O+(Col Shr 3)] Shr (7-(Col And 7)))And 1;
      Rr:=V*255; Gg:=Rr; Bb:=Rr;
     End;
     End;
     If HasA Then Wt:=Aa+1 Else Wt:=1;
     Inc(SumR,Rr*Wt); Inc(SumG,Gg*Wt); Inc(SumB,Bb*Wt);
     Inc(SumW,Wt);
     Inc(SumA,Aa);
     Inc(Cnt);
    End;
   O:=(Y*NW+X)*3;
   Im^.Pix^[O]:=SumR Div SumW;
   Im^.Pix^[O+1]:=SumG Div SumW;
   Im^.Pix^[O+2]:=SumB Div SumW;
   If HasA Then Im^.A^[Y*NW+X]:=SumA Div Cnt;
  End;
 ImgAverage(Idx);
 BmpId[BmpN]:=D32(B);
 BmpImg[BmpN]:=Idx;
 BmpOW[BmpN]:=W;
 BmpOH[BmpN]:=H;
 BmpUsed[BmpN]:=False;
 Inc(BmpN);
End;

{ Image de numero Id (motifs et textures) ; 0 si inconnue }
Function ImgOfBmp(Id:LongInt):Integer;
Var I:Integer;
Begin
 ImgOfBmp:=0;
 For I:=0 To BmpN-1 Do
  If BmpId[I]=Id Then Begin
   ImgOfBmp:=BmpImg[I];
   Exit;
  End;
End;

{ Bitmap de dimensions d'origine W x H (de preference non encore utilise) }
Function ImgOfDims(W,H:LongInt):Integer;
Var I,First:Integer;
Begin
 ImgOfDims:=0;
 First:=-1;
 For I:=0 To BmpN-1 Do
  If(BmpOW[I]=W)and(BmpOH[I]=H)Then Begin
   If First<0 Then First:=I;
   If Not BmpUsed[I]Then Begin
    BmpUsed[I]:=True;
    ImgOfDims:=BmpImg[I];
    Exit;
   End;
  End;
 If First>=0 Then ImgOfDims:=BmpImg[First];
End;

Procedure SubFlush;
Var I:Integer;
    Closed,Fill:Boolean;
Begin
 If SubN<2 Then Begin
  SubN:=0;
  Exit;
 End;
 Fill:=tFillKind<>FK_NONE;
 Closed:=SubClosed or Fill;
 If CompCnt=0 Then Begin
  For I:=0 To SubN-1 Do CompP[I]:=SubP[I];
  CompN:=SubN;
  CompLines:=SubAllLines;
  CompClosed:=Closed;
 End
  Else Begin
   If CompN+2+SubN<=7999 Then Begin
    CompP[CompN].X:=BRK; CompP[CompN].Y:=0;
    CompP[CompN+1].X:=BRK; CompP[CompN+1].Y:=0;
    Inc(CompN,2);
    For I:=0 To SubN-1 Do CompP[CompN+I]:=SubP[I];
    Inc(CompN,SubN);
    CompLines:=False;
    CompClosed:=CompClosed or Closed;
   End;
  End;
 Inc(CompCnt);
 SubN:=0;
End;

{ Cree l'objet a partir des sous-chemins accumules }
Procedure CompFlush;
Var O:PObj;
    A,I:Integer;
Begin
 If CompCnt=0 Then Exit;
 CompCnt:=0;
 If CompN<2 Then Begin
  CompN:=0;
  Exit;
 End;
 A:=(CompN-1) Div 3+1;
 If CompLines Then Begin
  If A<2 Then Begin CompN:=0; Exit; End;
  If CompClosed and(A>2)and(CompP[0].X=CompP[(A-1)*3].X)and(CompP[0].Y=CompP[(A-1)*3].Y)Then Dec(A);
  If CompClosed and(A>=3)Then O:=NewObj(K_POLY,A)
   Else If A=2 Then O:=NewObj(K_LINE,2)
   Else O:=NewObj(K_POLYLINE,A);
  For I:=0 To A-1 Do O^.Pts^[I]:=CompP[I*3];
  O^.Closed:=O^.Kind=K_POLY;
 End
  Else Begin
   O:=NewObj(K_BEZIER,CompN);
   For I:=0 To CompN-1 Do O^.Pts^[I]:=CompP[I];
   O^.Closed:=CompClosed;
  End;
 O^.Group:=tGroup;
 If(O^.Kind=K_POLY)or(O^.Closed)Then Begin
  O^.FillKind:=tFillKind;
  O^.FillCol:=tF1;
  O^.FillCol2:=tF2;
  If tFillKind=FK_NONE Then O^.FillCol:=-1;
 End
  Else Begin
   O^.FillKind:=FK_NONE;
   O^.FillCol:=-1;
  End;
 O^.OutCol:=tOut;
 O^.OutW:=tW;
 O^.LineStyle:=0;
 O^.GradX:=tGX;
 O^.GradY:=tGY;
 If tFillKind=FK_PATTERN Then O^.Pattern:=8;
 O^.Img:=tImg;
 O^.TileW:=tTW;
 O^.TileH:=tTH;
 If Not AddObj(O)Then C9Full:=True;
 CompN:=0;
End;

Procedure SubAdd(X,Y:LongInt);
Begin
 If SubN<8000 Then Begin
  SubP[SubN].X:=X;
  SubP[SubN].Y:=Y;
  Inc(SubN);
 End;
End;

Function ValidPoints(Off,Len:LongInt;Var N:LongInt):Boolean;
Var I:LongInt;
    T:Integer;
Begin
 ValidPoints:=False;
 If C9Old Then Begin
  If Len<9 Then Exit;
  N:=D16(Off);
  If(N<2)or(N>7900)or(4+5*N>Len)Then Exit;
  T:=Dat^[Off+4+4*N];
  If(T And $C0)<>0 Then Exit;
  For I:=0 To N-1 Do
   If(Dat^[Off+4+4*N+I] And 3)<>0 Then Exit;
  ValidPoints:=True;
  Exit;
 End;
 If Len<13 Then Exit;
 N:=D16(Off);
 If(N<2)or(N>7900)or(4+9*N>Len)Then Exit;
 T:=Dat^[Off+4+8*N];
 If(T And $C0)<>0 Then Exit;
 For I:=0 To N-1 Do
  If(Dat^[Off+4+8*N+I] And 3)<>0 Then Exit;
 ValidPoints:=True;
End;

Var
 TxsmOff,TxsmSz:LongInt;
 TxsmOk,BBoxOk:Boolean;
 BB1X,BB1Y,BB2X,BB2Y:LongInt;

{ Liste de points : n:Word ; 0:Word ; (x,y:LongInt)*n ; types:n.
  Retourne le nombre d'octets en trop (>=0) ou -1 si la liste est invalide. }
Function PtsExtra(Off,Len:LongInt;Var N:LongInt):LongInt;
Var I,X,Y:LongInt;
Begin
 PtsExtra:=-1;
 If Not ValidPoints(Off,Len,N)Then Exit;
 If C9Old Then Begin
  PtsExtra:=Len-(4+5*N);
  Exit;
 End;
 For I:=0 To N-1 Do Begin
  X:=D32(Off+4+8*I);
  Y:=D32(Off+8+8*I);
  If(Abs(X)>300000000)or(Abs(Y)>300000000)Then Exit;
 End;
 PtsExtra:=Len-(4+9*N);
End;

{ Convertit les coordonnees locales (unites CDR) en unites du document }
Procedure LocalToWorld(X,Y:Double;Var WX,WY:LongInt);
Var X2,Y2,CX,CY:Double;
Begin
 If HaveTrf Then Begin
  X2:=Trf[0]*X+Trf[1]*Y+Trf[2];
  Y2:=Trf[3]*X+Trf[4]*Y+Trf[5];
 End
  Else Begin
   X2:=X;
   Y2:=Y;
  End;
 CX:=X2*CoordK+PageW/2;
 CY:=PageH/2-Y2*CoordK;
 If CX<-2000000 Then CX:=-2000000;
 If CX>2000000 Then CX:=2000000;
 If CY<-2000000 Then CY:=-2000000;
 If CY>2000000 Then CY:=2000000;
 WX:=Round(CX);
 WY:=Round(CY);
End;

{ Extrait le texte d'un objet texte : lignes dans TxLines[0..TxN-1] }
Var
 TxLines:Array[0..299] of String[60];
 TxAdv:Array[0..299] of Double;
 TxN:Integer;
 TxAcc:Double;

Procedure TextPush(Var Cur:String);
Begin
 If TxN<300 Then Begin
  TxLines[TxN]:=Cur;
  TxAdv[TxN]:=TxAcc;
  Inc(TxN);
 End;
 Cur:='';
 TxAcc:=0;
End;

Procedure EmitText(Kind:LongInt);
Var B,Sz,O,C,F,Found,I,K,BestS,BestL,RunS,Len,L,CPL,MaxLen:LongInt;
    Cur:String;
    Raw:String;
    X1,Y1,X2,Y2,TX,TY,W,H:LongInt;
    Cell,CellA,CellP,Em,Size,Scale:Double;
    Obj:PObj;
    Wrap:Boolean;
 Procedure AddLine(Const S:String;X,Y,CellSz:LongInt);
 Begin
  If S='' Then Exit;
  Obj:=NewObj(K_TEXT,1);
  Obj^.Pts^[0].X:=X;
  Obj^.Pts^[0].Y:=Y;
  Obj^.Txt:=S;
  Obj^.TextSize:=Clamp(CellSz,15,3000);
  Obj^.Font:=0;
  Obj^.OutCol:=-1;
  Obj^.FillKind:=FK_SOLID;
  If(tFillKind<>FK_NONE)and(tF1>=0)Then Obj^.FillCol:=tF1 Else Obj^.FillCol:=0;
  Obj^.Group:=tGroup;
  If Not AddObj(Obj)Then C9Full:=True;
 End;
Begin
 If Not TxsmOk Then Begin
  Inc(SkipText);
  Exit;
 End;
 B:=TxsmOff;
 Sz:=TxsmSz;
 TxN:=0;
 TxAcc:=0;
 Cur:='';
 Found:=0;
 Wrap:=False;
 { methode A : enregistrements (avance, caractere, indicateur) }
 O:=0;
 While O+12<=Sz Do Begin
  C:=D32(B+O+4);
  F:=D32(B+O+8);
  If((F=LongInt($80000000))or(F=$10000000))and(C>=9)and(C<=255)Then Begin
   If C=13 Then TextPush(Cur)
    Else If C<>10 Then Begin
     If Length(Cur)>=60 Then TextPush(Cur);
     Cur:=Cur+Chr(C);
     TxAcc:=TxAcc+D32(B+O);
    End;
   Inc(Found);
   Inc(O,12);
  End
   Else Inc(O,4);
 End;
 If Cur<>'' Then TextPush(Cur);
 { methode C : CorelDRAW 5, enregistrements de 8 octets (avance, FFFF, caractere, indicateur) }
 If(Found=0)and C9Old Then Begin
  O:=0;
  While O+8<=Sz Do Begin
   C:=D16(B+O+4);
   If(D16(B+O+2)=$FFFF)and((C=13)or((C>=32)and(C<=255)))Then Begin
    If C=13 Then TextPush(Cur)
     Else Begin
      If Length(Cur)>=60 Then TextPush(Cur);
      Cur:=Cur+Chr(C);
      TxAcc:=TxAcc+D16(B+O);
     End;
    Inc(Found);
    Inc(O,8);
   End
    Else Inc(O,2);
  End;
  If Cur<>'' Then TextPush(Cur);
 End;
 { methode B : texte ASCII brut (CorelDRAW 8/9) }
 If Found=0 Then Begin
  BestS:=0; BestL:=0; RunS:=-1;
  For O:=0 To Sz Do Begin
   If(O<Sz)and(Dat^[B+O]>=32)and(Dat^[B+O]<127)Then Begin
    If RunS<0 Then RunS:=O;
   End
    Else Begin
     If(RunS>=0)and(O-RunS>BestL)Then Begin
      BestS:=RunS;
      BestL:=O-RunS;
     End;
     RunS:=-1;
    End;
  End;
  If BestL<3 Then Begin
   Inc(SkipText);
   Exit;
  End;
  Raw:='';
  For I:=0 To BestL-1 Do
   If Length(Raw)<255 Then Raw:=Raw+Chr(Dat^[B+BestS+I]);
  Wrap:=True;
 End;
 { position et taille }
 If BBoxOk Then Begin
  LocalToWorld(BB1X,BB1Y,X1,Y1);
  LocalToWorld(BB2X,BB2Y,X2,Y2);
  If X1>X2 Then Begin TX:=X1; X1:=X2; X2:=TX; End;
  If Y1>Y2 Then Begin TY:=Y1; Y1:=Y2; Y2:=TY; End;
  W:=Max(10,X2-X1);
  H:=Max(10,Y2-Y1);
  If Wrap Then Begin
   Len:=Length(Raw);
   CellA:=W/Len;
   If H/1.25<CellA Then CellA:=H/1.25;
   If H/(CellA*1.25)<1.8 Then Begin
    Cell:=CellA;
    TxLines[0]:=Copy(Raw,1,60);
    TxN:=1;
   End
    Else Begin
     CellP:=Sqrt(W*H/(Len*1.25));
     If CellP<15 Then CellP:=15;
     Cell:=CellP;
     CPL:=Trunc(W/Cell);
     If CPL<4 Then CPL:=4;
     If CPL>60 Then CPL:=60;
     TxN:=0;
     I:=1;
     While(I<=Len)and(TxN<300)Do Begin
      L:=CPL;
      If I+L-1<Len Then Begin
       K:=I+L-1;
       While(K>I)and(Raw[K]<>' ')Do Dec(K);
       If K>I Then L:=K-I+1;
      End;
      TxLines[TxN]:=Copy(Raw,I,L);
      Inc(TxN);
      Inc(I,L);
     End;
    End;
  End
   Else Begin
    MaxLen:=1;
    For I:=0 To TxN-1 Do If Length(TxLines[I])>MaxLen Then MaxLen:=Length(TxLines[I]);
    Cell:=W/MaxLen;
    If H/(TxN*1.25)<Cell Then Cell:=H/(TxN*1.25);
   End;
  For I:=0 To TxN-1 Do
   AddLine(TxLines[I],X1,Y1+Round(I*1.25*Cell),Round(Cell));
 End
  Else Begin
   If Not HaveTrf Then Begin
    Inc(SkipText);
    Exit;
   End;
   Scale:=Abs(Trf[0]);
   If Scale<0.0001 Then Scale:=1;
   If Wrap Then Begin
    TxLines[0]:=Copy(Raw,1,60);
    TxAdv[0]:=0;
    TxN:=1;
   End;
   LocalToWorld(0,0,TX,TY);
   { taille estimee a partir de la largeur totale (somme des avances) }
   Cell:=0;
   For I:=0 To TxN-1 Do
    If(Length(TxLines[I])>0)and(TxAdv[I]>0)Then Begin
     Em:=TxAdv[I]*Scale*CoordK/Length(TxLines[I]);
     If Em>Cell Then Cell:=Em;
    End;
   If Cell<15 Then Cell:=Max(15,Round(42333*Scale/1000*0.5));
   If Kind=6 Then TY:=TY+Round(Cell*1.6);
   For I:=0 To TxN-1 Do
    AddLine(TxLines[I],TX,TY-Round(Cell)+Round(I*2.5*Cell),Round(Cell));
  End;
End;

Procedure EmitObject;
Var Kind,NArg,OffT,I,Len,Slot,Q,V,PtsOff,PtsN,FillId,OutlId,Key,Ex,BestEx,RectArg,EllArg:LongInt;
    Offs:Array[0..63] of LongInt;
    K,T:Integer;
    PX0,PY0:LongInt;
    WX,WY:LongInt;
    X1,Y1,X2,Y2:LongInt;
    Obj:PObj;
    FxSkip:Boolean;
 { machine a etats du chemin : coordonnees locales X,Y et type de noeud }
 Procedure PathPt(X,Y:LongInt;T:Integer);
 Var KK:Integer;
     PT:TPt;
 Begin
  LocalToWorld(X,Y,WX,WY);
  PT.X:=WX;
  PT.Y:=WY;
  KK:=T And $C0;
  If KK=0 Then Begin
   SubFlush;
   SubN:=0;
   SubAllLines:=True;
   SubClosed:=False;
   PendCnt:=0;
   SubAdd(WX,WY);
  End
   Else
  If KK=$40 Then Begin
   If SubN>0 Then Begin
    PX0:=SubP[SubN-1].X;
    PY0:=SubP[SubN-1].Y;
    SubAdd(PX0+(WX-PX0) Div 3,PY0+(WY-PY0) Div 3);
    SubAdd(PX0+((WX-PX0)*2) Div 3,PY0+((WY-PY0)*2) Div 3);
    SubAdd(WX,WY);
   End;
   PendCnt:=0;
  End
   Else
  If KK=$C0 Then Begin
   If PendCnt<2 Then Begin
    PendC[PendCnt]:=PT;
    Inc(PendCnt);
   End;
  End
   Else Begin
    If SubN>0 Then Begin
     If PendCnt=2 Then Begin
      SubAdd(PendC[0].X,PendC[0].Y);
      SubAdd(PendC[1].X,PendC[1].Y);
      SubAdd(WX,WY);
      SubAllLines:=False;
     End
      Else Begin
       PX0:=SubP[SubN-1].X;
       PY0:=SubP[SubN-1].Y;
       SubAdd(PX0+(WX-PX0) Div 3,PY0+(WY-PY0) Div 3);
       SubAdd(PX0+((WX-PX0)*2) Div 3,PY0+((WY-PY0)*2) Div 3);
       SubAdd(WX,WY);
      End;
    End;
    PendCnt:=0;
   End;
  If((T And 8)<>0)and(KK<>0)and(SubN>1)Then Begin
   SubClosed:=True;
   SubFlush;
   SubN:=0;
   SubAllLines:=True;
   SubClosed:=False;
  End;
 End;

 { rectangle parametrique CorelDRAW 6 : largeur, hauteur (signees), rayon }
 Procedure RectPath(W,H,R:LongInt);
 Var SX,SY,KX,KY:LongInt;
 Begin
  If W=0 Then Exit;
  If H=0 Then Exit;
  If W<0 Then SX:=-1 Else SX:=1;
  If H<0 Then SY:=-1 Else SY:=1;
  R:=Abs(R);
  If R>Abs(W) Div 2 Then R:=Abs(W) Div 2;
  If R>Abs(H) Div 2 Then R:=Abs(H) Div 2;
  If R<=0 Then Begin
   PathPt(0,0,0);
   PathPt(W,0,$40);
   PathPt(W,H,$40);
   PathPt(0,H,$40);
   PathPt(0,0,$48);
  End
   Else Begin
    KX:=Round(R*0.4477)*SX;
    KY:=Round(R*0.4477)*SY;
    R:=R*1;
    PathPt(R*SX,0,0);
    PathPt(W-R*SX,0,$40);
    PathPt(W-KX,0,$C0); PathPt(W,KY,$C0); PathPt(W,R*SY,$80);
    PathPt(W,H-R*SY,$40);
    PathPt(W,H-KY,$C0); PathPt(W-KX,H,$C0); PathPt(W-R*SX,H,$80);
    PathPt(R*SX,H,$40);
    PathPt(KX,H,$C0); PathPt(0,H-KY,$C0); PathPt(0,H-R*SY,$80);
    PathPt(0,R*SY,$40);
    PathPt(0,KY,$C0); PathPt(KX,0,$C0); PathPt(R*SX,0,$88);
   End;
 End;

 { ellipse parametrique : centre a l'origine, rayons RX et RY }
 Procedure EllipsePath(RX,RY:LongInt);
 Var KX,KY:LongInt;
 Begin
  If(RX=0)or(RY=0)Then Exit;
  KX:=Round(RX*0.5523);
  KY:=Round(RY*0.5523);
  PathPt(RX,0,0);
  PathPt(RX,KY,$C0); PathPt(KX,RY,$C0); PathPt(0,RY,$80);
  PathPt(-KX,RY,$C0); PathPt(-RX,KY,$C0); PathPt(-RX,0,$80);
  PathPt(-RX,-KY,$C0); PathPt(-KX,-RY,$C0); PathPt(0,-RY,$80);
  PathPt(KX,-RY,$C0); PathPt(RX,-KY,$C0); PathPt(RX,0,$88);
 End;

Begin
 If C9Old Then Begin
  Kind:=D16(PendBody+8);
  NArg:=D16(PendBody+2);
  OffT:=D16(PendBody+4);
 End
  Else Begin
   Kind:=D32(PendBody+16);
   NArg:=D32(PendBody+4);
   OffT:=D32(PendBody+8);
  End;
 If(NArg<1)or(NArg>60)Then Exit;
 { bitmap : image decodee a l'emplacement du cadre, sinon cadre en trame grise }
 If Kind=5 Then Begin
  If BBoxOk Then Begin
   { le cadre englobant d'un bitmap est deja exprime apres transformation }
   HaveTrf:=False;
   LocalToWorld(BB1X,BB1Y,X1,Y1);
   LocalToWorld(BB2X,BB2Y,X2,Y2);
   Obj:=NewObj(K_BITMAP,2);
   Obj^.Closed:=True;
   Obj^.Pts^[0].X:=X1;
   Obj^.Pts^[0].Y:=Y1;
   Obj^.Pts^[1].X:=X2;
   Obj^.Pts^[1].Y:=Y2;
   ObjNormalize2(Obj);
   Obj^.FillKind:=FK_PATTERN;
   Obj^.Pattern:=8;
   Obj^.FillCol:=8;
   Obj^.FillCol2:=15;
   Obj^.OutCol:=8;
   Obj^.OutW:=1;
   Obj^.Group:=CurGroup;
   { l'argument du bitmap rappelle sa largeur et sa hauteur d'origine }
   If Not C9Old Then
    For I:=0 To NArg-1 Do
     If Obj^.Img=0 Then Begin
      Q:=D32(PendBody+OffT+4*I);
      If(Q>=0)and(Q+44<=PendSz)Then
       Obj^.Img:=ImgOfDims(D32(PendBody+Q+36),D32(PendBody+Q+40));
     End;
   If Obj^.Img>0 Then Begin
    Obj^.FillKind:=FK_SOLID;
    Obj^.FillCol:=NearestColor(Imgs[Obj^.Img]^.AR,Imgs[Obj^.Img]^.AG,Imgs[Obj^.Img]^.AB);
    Obj^.OutCol:=-1;
    Dec(SkipBmp);
   End;
   If Not AddObj(Obj)Then C9Full:=True;
  End;
  Inc(SkipBmp);
  Exit;
 End;
 If(Kind=0)or(Kind=7)or(Kind=8)or(Kind=11)or(Kind=12)or(Kind=15)or(Kind=17)or
   (Kind=23)or(Kind=28)Then Exit;
 For I:=0 To NArg-1 Do
  If C9Old Then Offs[I]:=D16(PendBody+OffT+2*I) Else Offs[I]:=D32(PendBody+OffT+4*I);
 PtsOff:=0; PtsN:=0;
 BestEx:=-1;
 RectArg:=0; EllArg:=0;
 FxSkip:=False;
 FillId:=-1;
 OutlId:=-1;
 For I:=0 To NArg-1 Do Begin
  If I<NArg-1 Then Len:=Offs[I+1]-Offs[I] Else Len:=PendSz-Offs[I];
  If Len=4 Then Begin
   V:=D32(PendBody+Offs[I]);
   If OwnExport Then Slot:=-1 Else Slot:=FindFill(V);
   If(Slot>=0)and(FillId<0)Then FillId:=Slot
    Else If OwnExport Then Begin End
    Else Begin
     Slot:=FindOutl(V);
     If(Slot>=0)and(OutlId<0)Then OutlId:=Slot
      Else Begin
       { cle de style -> identifiant }
       For K:=0 To SNF-1 Do
        If(SKeyF[K]=V)and(FillId<0)Then FillId:=FindFill(SValF[K]);
       For K:=0 To SNO-1 Do
        If(SKeyO[K]=V)and(OutlId<0)Then OutlId:=FindOutl(SValO[K]);
      End;
    End;
  End
   Else Begin
    Ex:=PtsExtra(PendBody+Offs[I],Len,Q);
    If(Ex>=0)and((BestEx<0)or(Ex<BestEx))Then Begin
     BestEx:=Ex;
     PtsOff:=PendBody+Offs[I];
     PtsN:=Q;
    End;
    If(Len=56)and(D32(PendBody+Offs[I])=4)Then FxSkip:=True;
    If(Len=6)and C9Old and(Kind=1)and(RectArg=0)Then RectArg:=PendBody+Offs[I];
    If(Len=10)and C9Old and(Kind=2)and(EllArg=0)Then EllArg:=PendBody+Offs[I];
    If(Len=12)and(Kind=1)and(RectArg=0)Then RectArg:=PendBody+Offs[I];
    If(Len=20)and(Kind=2)and(EllArg=0)Then EllArg:=PendBody+Offs[I];
   End;
 End;
 { objets d'effet (lentille, ombre...) : non representes }
 If FxSkip Then Begin
  Inc(SkipFx);
  Exit;
 End;
 { Styles ecrits par ce programme : arguments de style 3000+ }
 If(FillId<0)and(OutlId<0)and(StyLen>0)Then
  For I:=0 To NArg-1 Do Begin
   If I<NArg-1 Then Len:=Offs[I+1]-Offs[I] Else Len:=PendSz-Offs[I];
   If Len=4 Then Begin
    V:=D32(PendBody+Offs[I]);
    If OwnExport and(V>=3100)Then Begin
     Q:=StyOff;
     While Q+33<=StyOff+StyLen Do Begin
      If(D32(Q)=1)and(D32(Q+4)=V)and(D32(Q+8)=3000)Then Begin
       Key:=D32(Q+25);
       For K:=0 To SNF-1 Do If SKeyF[K]=Key Then FillId:=FindFill(SValF[K]);
       Key:=D32(Q+29);
       For K:=0 To SNO-1 Do If SKeyO[K]=Key Then OutlId:=FindOutl(SValO[K]);
       Break;
      End;
      Inc(Q);
     End;
    End;
   End;
  End;
 { Style de l'objet }
 tFillKind:=FK_NONE; tF1:=-1; tF2:=15;
 tGX:=0; tGY:=0;
 tImg:=0; tTW:=0; tTH:=0;
 If FillId>=0 Then Begin
  tFillKind:=FillTab^[FillId].Kind;
  tGX:=FillTab^[FillId].GX;
  tGY:=FillTab^[FillId].GY;
  tF1:=FillTab^[FillId].C1;
  tF2:=FillTab^[FillId].C2;
  If tF1<0 Then tFillKind:=FK_NONE;
  { motif ou texture : bitmap pave sur l'objet }
  If tFillKind=FK_IMAGE Then Begin
   tImg:=ImgOfBmp(FillTab^[FillId].Bmp);
   If tImg>0 Then Begin
    tTW:=Clamp(Round(FillTab^[FillId].TW*CoordK),20,32000);
    tTH:=Clamp(Round(FillTab^[FillId].TH*CoordK),20,32000);
    If FillTab^[FillId].TW<=0 Then tTW:=500;
    If FillTab^[FillId].TH<=0 Then tTH:=500;
    tF1:=NearestColor(Imgs[tImg]^.AR,Imgs[tImg]^.AG,Imgs[tImg]^.AB);
   End
    Else Begin
     tFillKind:=FK_SOLID;
     tF1:=7;
    End;
  End;
  { remplissage a transparence / lentille : non represente }
  If FillTab^[FillId].Special Then Begin
   tFillKind:=FK_NONE;
   tF1:=-1;
   If OutlId<0 Then Begin
    Inc(SkipFx);
    Exit;
   End;
  End;
 End;
 tOut:=-1; tW:=1;
 If OutlId>=0 Then Begin
  If OutlTab^[OutlId].W>0 Then Begin
   tOut:=OutlTab^[OutlId].C;
   tW:=OutlTab^[OutlId].W Div 1000;
   If tW<1 Then tW:=1;
   If tW>200 Then tW:=200;
  End;
 End
  Else
 If tFillKind=FK_NONE Then tOut:=0;
 tGroup:=CurGroup;
 If(Kind=4)or(Kind=6)Then Begin
  EmitText(Kind);
  Exit;
 End;
 { Parcours du chemin }
 CompCnt:=0;
 CompN:=0;
 SubN:=0;
 SubAllLines:=True;
 SubClosed:=False;
 PendCnt:=0;
 If PtsN>0 Then Begin
  If C9Old Then Begin
   For I:=0 To PtsN-1 Do
    PathPt(D16s(PtsOff+4+4*I),D16s(PtsOff+6+4*I),Dat^[PtsOff+4+4*PtsN+I]);
  End
   Else
  For I:=0 To PtsN-1 Do
   PathPt(D32(PtsOff+4+8*I),D32(PtsOff+8+8*I),Dat^[PtsOff+4+8*PtsN+I]);
 End
  Else
 If(RectArg>0)and C9Old Then RectPath(D16s(RectArg),D16s(RectArg+2),D16s(RectArg+4))
  Else
 If(EllArg>0)and C9Old Then EllipsePath(Abs(D16s(EllArg)),Abs(D16s(EllArg+2)))
  Else
 If RectArg>0 Then RectPath(D32(RectArg),D32(RectArg+4),D32(RectArg+8))
  Else
 If EllArg>0 Then EllipsePath(Abs(D32(EllArg)),Abs(D32(EllArg+4)))
  Else Begin
   Inc(SkipOther);
   Exit;
  End;
 SubFlush;
 CompFlush;
 T:=0;
End;

{ ------------------------- Parcours des chunks --------------------- }

Procedure C9Walk(Pos,EndPos:LongInt;Parent,Grand:String;Pass:Integer);Forward;

Procedure C9Chunk(Tag:String;B,Sz:LongInt;Parent,Grand:String;Pass:Integer);
Var Kind:LongInt;
    I,K,PgOff:Integer;
Begin
 If(Tag='bmp ')and(Parent='bmpt')and(Pass<=0)Then DecodeBmp(B,Sz);
 If Pass<0 Then Exit;
 If Pass=0 Then Begin
  If Tag='mcfg' Then Begin
   OwnExport:=D32(B)=8;
   { CorelDRAW 6 : dimensions de la page en +28/+32 ; versions 7 a 9 : +4/+8 }
   If C9Old Then Begin
    If(D16(B)>=1000)and(D16(B+2)>=1000)Then Begin
     PageW:=Round(D16(B)*0.254);
     PageH:=Round(D16(B+2)*0.254);
    End;
    Exit;
   End;
   If C9Ver<=6 Then PgOff:=28 Else PgOff:=4;
   If(D32(B+PgOff)>=500000)and(D32(B+PgOff)<=200000000)and
     (D32(B+PgOff+4)>=500000)and(D32(B+PgOff+4)<=200000000)Then Begin
    PageW:=D32(B+PgOff) Div 1000;
    PageH:=D32(B+PgOff+4) Div 1000;
   End;
  End
   Else
  If(Tag='fild')or(Tag='fill')Then ReadFild(B,Sz)
   Else
  If Tag='outl' Then ReadOutl(B,Sz);
  Exit;
 End;
 If(Tag='flgs')and(Parent='page')Then Begin
  If(D32(B) And $10000)<>0 Then CurPageSkip:=True;
 End
  Else
 If(Tag='txsm')and(Parent='obj ')Then Begin
  TxsmOff:=B;
  TxsmSz:=Sz;
  TxsmOk:=True;
 End
  Else
 If(Tag='bbox')and(Parent='obj ')and(Sz>=16)Then Begin
  BB1X:=D32(B);
  BB1Y:=D32(B+4);
  BB2X:=D32(B+8);
  BB2Y:=D32(B+12);
  BBoxOk:=True;
 End
  Else
 If(Tag='loda')and(Parent='lgob')Then Begin
  If C9Old Then Kind:=D16(B+8) Else Kind:=D32(B+16);
  If Grand='layr' Then
   SkipLayer:=(Kind=11)or(Kind=12)or(Kind=17)
  Else
  If(Grand='obj ')and Not CurPageSkip and(PagesDone=0)and Not SkipLayer Then Begin
   PendBody:=B;
   PendSz:=Sz;
   PendValid:=True;
   HaveTrf:=False;
  End;
 End
  Else
 If(Tag='trfd')and(Parent='trfl')and PendValid Then Begin
  { les 6 coefficients suivent 8 octets apres le debut du premier argument }
  If C9Old Then Begin
   I:=D16(B+10);
   If(I>=12)and(I+2+48<=Sz)Then Begin
    For K:=0 To 5 Do Trf[K]:=DDbl(B+I+2+8*K);
    HaveTrf:=True;
   End;
  End
   Else Begin
    I:=D32(B+16);
    If(I>=16)and(I+8+48<=Sz)Then Begin
     For K:=0 To 5 Do Trf[K]:=DDbl(B+I+8+8*K);
     HaveTrf:=True;
    End;
   End;
 End;
End;

Procedure C9List(LT:String;Pos,Sz:LongInt;Parent:String;Pass:Integer);
Var Descend:Boolean;
    SaveGroup:Integer;
Begin
 Descend:=False;
 If Pass<0 Then Descend:=(LT='bmpt')
  Else
 If Pass=0 Then Begin
  If(LT='stlt')and(C9Ver>6)Then ReadStyles(Pos+12,Sz-4);
  Descend:=(LT='doc ')or(LT='filt')or(LT='filc')or(LT='otlt')or(LT='bmpt');
 End
  Else
 Descend:=(LT='page')or(LT='gobj')or(LT='layr')or(LT='lgob')or(LT='obj ')or
          (LT='grp ')or(LT='trfl')or(LT='lnkg');
 If Not Descend Then Exit;
 SaveGroup:=CurGroup;
 If Pass=1 Then Begin
  If LT='page' Then CurPageSkip:=False;
  If LT='layr' Then SkipLayer:=False;
  If LT='obj ' Then Begin
   PendValid:=False;
   TxsmOk:=False;
   BBoxOk:=False;
  End;
  If(LT='grp ')or(LT='lnkg')Then Begin
   Inc(GroupSeq);
   CurGroup:=GroupSeq;
  End;
 End;
 C9Walk(Pos+12,Pos+8+Sz,LT,Parent,Pass);
 If Pass=1 Then Begin
  If(LT='obj ')and PendValid Then Begin
   EmitObject;
   PendValid:=False;
  End;
  If(LT='grp ')or(LT='lnkg')Then CurGroup:=SaveGroup;
  If(LT='page')Then Begin
   If Not CurPageSkip Then Inc(PagesDone);
  End;
 End;
End;

Procedure C9Walk(Pos,EndPos:LongInt;Parent,Grand:String;Pass:Integer);
Var Tag:String;
    Idx,Sz:LongInt;
Begin
 While(Pos+8<=EndPos)and Not C9Full Do Begin
  Tag:=TagAt(Pos);
  Idx:=D32(Pos+4);
  If(BlkN>0)and(Idx>=0)and(Idx<BlkN)Then Sz:=Blk^[Idx] Else Sz:=Idx;
  If(Sz<0)or(Pos+8+Sz>DatLen)Then Break;
  If Tag='LIST' Then Begin
   C9List(TagAt(Pos+8),Pos,Sz,Parent,Pass);
   Pos:=Pos+8+Sz;
  End
   Else Begin
    C9Chunk(Tag,Pos+8,Sz,Parent,Grand,Pass);
    Pos:=Pos+8+Sz+(Sz And 1);
   End;
 End;
End;

{ Analyse d'un jeu de donnees (deja decomprime) }
Procedure C9Process;
Var Pass:Integer;
Begin
 For Pass:=-1 To 1 Do Begin
  PendValid:=False;
  CurGroup:=0;
  C9Walk(0,DatLen,'','',Pass);
 End;
End;

{ ------------------------------------------------------------------ }
{ Decompression KWAJ (fichiers "xxx.CD_" des disquettes CorelDRAW 5)  }
{ Methodes 0 (copie), 1 (XOR 0xFF), 2 (SZDD) et 3 (LZ + Huffman).     }
{ ------------------------------------------------------------------ }

Type
 TKBuf=Array[0..1999999999] of Byte;
 PKBuf=^TKBuf;
 TKHuff=Record
  Cnt:Array[0..15] of LongInt;
  Sym:Array[0..255] of Integer;
 End;

Var
 KIn:PKBuf;
 KInLen,KBitPos,KBitEnd:LongInt;
 KBad,KEnd:Boolean;
 KOut:PKBuf;
 KOutLen,KOutCap:LongInt;

Function KBits(N:Integer):LongInt;
Var V:LongInt;
    I:Integer;
    P:LongInt;
Begin
 V:=0;
 For I:=1 To N Do Begin
  P:=KBitPos;
  If P>=KBitEnd Then Begin
   KEnd:=True;
   V:=V Shl 1;
  End
   Else V:=(V Shl 1)Or((KIn^[P Shr 3] Shr (7-(P And 7)))And 1);
  Inc(KBitPos);
 End;
 KBits:=V;
End;

Procedure KPut(B:Byte);
Var P:PKBuf;
Begin
 If KOutLen>=KOutCap Then Begin
  GetMem(P,KOutCap*2);
  Move(KOut^,P^,KOutLen);
  FreeMem(KOut,KOutCap);
  KOut:=P;
  KOutCap:=KOutCap*2;
 End;
 KOut^[KOutLen]:=B;
 Inc(KOutLen);
End;

{ Table de Huffman canonique : codes croissants par longueur puis par symbole }
Procedure KBuild(Var H:TKHuff;Var L:Array of Byte;N:Integer);
Var I,Len:Integer;
    Offs:Array[0..16] of Integer;
Begin
 For I:=0 To 15 Do H.Cnt[I]:=0;
 For I:=0 To N-1 Do Inc(H.Cnt[L[I]]);
 H.Cnt[0]:=0;
 Offs[1]:=0;
 For Len:=1 To 15 Do Offs[Len+1]:=Offs[Len]+H.Cnt[Len];
 For I:=0 To N-1 Do
  If L[I]<>0 Then Begin
   H.Sym[Offs[L[I]]]:=I;
   Inc(Offs[L[I]]);
  End;
End;

Function KSym(Var H:TKHuff):Integer;
Var Code,First,Index,Count:LongInt;
    Len:Integer;
Begin
 Code:=0; First:=0; Index:=0;
 For Len:=1 To 15 Do Begin
  Code:=Code Or KBits(1);
  Count:=H.Cnt[Len];
  If Code-Count<First Then Begin
   KSym:=H.Sym[Index+(Code-First)];
   Exit;
  End;
  Index:=Index+Count;
  First:=(First+Count) Shl 1;
  Code:=Code Shl 1;
 End;
 KBad:=True;
 KSym:=0;
End;

Procedure KReadLens(TypeV,N:Integer;Var L:Array of Byte);
Var I,C,Sel:Integer;
Begin
 C:=0;
 Case TypeV Of
  0:Begin
   Case N Of
    16:C:=4;
    32:C:=5;
    64:C:=6;
    256:C:=8;
   End;
   For I:=0 To N-1 Do L[I]:=C;
  End;
  1:Begin
   C:=KBits(4);
   L[0]:=C;
   For I:=1 To N-1 Do Begin
    Sel:=KBits(1);
    If Sel=0 Then L[I]:=C
     Else Begin
      Sel:=KBits(1);
      If Sel=0 Then Begin
       Inc(C);
       L[I]:=C;
      End
       Else Begin
        C:=KBits(4);
        L[I]:=C;
       End;
     End;
   End;
  End;
  2:Begin
   C:=KBits(4);
   L[0]:=C;
   For I:=1 To N-1 Do Begin
    Sel:=KBits(2);
    If Sel=3 Then C:=KBits(4)
     Else C:=C+Sel-1;
    L[I]:=C And 15;
   End;
  End;
 Else
  For I:=0 To N-1 Do L[I]:=KBits(4);
 End;
End;

{ Methode 3 : LZ (fenetre de 4096 octets) + Huffman }
Procedure KwajLZH;
Var Win:Array[0..4095] of Byte;
    Types:Array[0..5] of Integer;
    L1,L2,L3,L4,L5:Array[0..255] of Byte;
    H1,H2,H3,H4,H5:TKHuff;
    I,J,Len,Offset,Pos,Sym,LitRun:Integer;
Begin
 FillChar(Win,SizeOf(Win),32);
 For I:=0 To 5 Do Types[I]:=KBits(4);
 KReadLens(Types[0],16,L1); KBuild(H1,L1,16);
 KReadLens(Types[1],16,L2); KBuild(H2,L2,16);
 KReadLens(Types[2],32,L3); KBuild(H3,L3,32);
 KReadLens(Types[3],64,L4); KBuild(H4,L4,64);
 KReadLens(Types[4],256,L5); KBuild(H5,L5,256);
 Pos:=0;
 LitRun:=0;
 While Not KBad Do Begin
  If LitRun<>0 Then Len:=KSym(H2) Else Len:=KSym(H1);
  If KEnd Then Exit;
  If Len>0 Then Begin
   Inc(Len,2);
   LitRun:=0;
   J:=KSym(H4);
   Offset:=J Shl 6;
   Offset:=Offset Or KBits(6);
   If KEnd Then Exit;
   While Len>0 Do Begin
    Win[Pos]:=Win[(Pos+4096-Offset)And 4095];
    KPut(Win[Pos]);
    Pos:=(Pos+1)And 4095;
    Dec(Len);
   End;
  End
   Else Begin
    Len:=KSym(H3)+1;
    If KEnd Then Exit;
    If Len=32 Then LitRun:=0 Else LitRun:=1;
    While Len>0 Do Begin
     Sym:=KSym(H5);
     If KEnd Then Exit;
     Win[Pos]:=Sym;
     KPut(Sym);
     Pos:=(Pos+1)And 4095;
     Dec(Len);
    End;
   End;
 End;
End;

{ Decompresse un fichier KWAJ place en memoire ; retourne False si le
  format n'est pas reconnu. Le resultat est dans KOut/KOutLen. }
Function KwajExpand(Src:PKBuf;SrcLen:LongInt):Boolean;
Var Method,DataOff,Flags,I:LongInt;
Begin
 KwajExpand:=False;
 If SrcLen<14 Then Exit;
 If(Src^[0]<>Ord('K'))or(Src^[1]<>Ord('W'))or(Src^[2]<>Ord('A'))or(Src^[3]<>Ord('J'))Then Exit;
 Method:=Src^[8]+256*Src^[9];
 DataOff:=Src^[10]+256*Src^[11];
 Flags:=Src^[12]+256*Src^[13];
 If DataOff>=SrcLen Then Exit;
 KOutCap:=65536;
 GetMem(KOut,KOutCap);
 KOutLen:=0;
 KIn:=Src;
 KBad:=False;
 KEnd:=False;
 Case Method Of
  0:For I:=DataOff To SrcLen-1 Do KPut(Src^[I]);
  1:For I:=DataOff To SrcLen-1 Do KPut(Src^[I] Xor $FF);
  3:Begin
   KBitPos:=DataOff*8;
   KBitEnd:=SrcLen*8;
   KwajLZH;
  End;
 Else Begin
  FreeMem(KOut,KOutCap);
  KOut:=NIL;
  Exit;
 End;
 End;
 If Flags<>0 Then ;
 KwajExpand:=KOutLen>0;
End;

Function LoadCDR9(Const Name:String):Boolean;
Var F:File;
    Old:Byte;
    Pos,Sz,Total,P,Got,Chunk:LongInt;
    Cs,Us,Bi,Bu:LongInt;
    Body:LongInt;
    Ok:Boolean;
    LT:String;
    Tmp:PBig;
    TmpLen:LongInt;
    O1:PObj;
 Function F32(O:LongInt):LongInt;
 Begin
  F32:=LongInt(FileBuf^[O])Or(LongInt(FileBuf^[O+1])Shl 8)Or(LongInt(FileBuf^[O+2])Shl 16)Or(LongInt(FileBuf^[O+3])Shl 24);
 End;
Begin
 LoadCDR9:=False;
 C9Info:='';
 Old:=FileMode;
 FileMode:=0;
 Assign(F,Name);
 {$I-}Reset(F,1);{$I+}
 FileMode:=Old;
 If IOResult<>0 Then Exit;
 Total:=FileSize(F);
 If(Total<32)or(Total>200000000)Then Begin
  Close(F);
  Exit;
 End;
 GetMem(FileBuf,Total);
 P:=0;
 While P<Total Do Begin
  Chunk:=Total-P;
  If Chunk>32000 Then Chunk:=32000;
  {$I-}BlockRead(F,FileBuf^[P],Chunk,Got);{$I+}
  If(IOResult<>0)or(Got<=0)Then Break;
  Inc(P,Got);
 End;
 Close(F);
 If P<Total Then Begin
  FreeMem(FileBuf,Total);
  Exit;
 End;
 { fichier comprime KWAJ (xxx.CD_ des disquettes d'installation) }
 If(FileBuf^[0]=Ord('K'))and(FileBuf^[1]=Ord('W'))and(FileBuf^[2]=Ord('A'))and(FileBuf^[3]=Ord('J'))Then Begin
  If KwajExpand(PKBuf(FileBuf),Total)Then Begin
   FreeMem(FileBuf,Total);
   Total:=KOutLen;
   GetMem(FileBuf,Total);
   Move(KOut^,FileBuf^,Total);
   FreeMem(KOut,KOutCap);
   KOut:=NIL;
  End
   Else Begin
    FreeMem(FileBuf,Total);
    Exit;
   End;
 End;
 If(Total<32)or(Chr(FileBuf^[0])+Chr(FileBuf^[1])+Chr(FileBuf^[2])+Chr(FileBuf^[3])<>'RIFF')Then Begin
  FreeMem(FileBuf,Total);
  Exit;
 End;
 New(FillTab);
 New(OutlTab);
 FillChar(FillTab^,SizeOf(FillTab^),0);
 FillChar(OutlTab^,SizeOf(OutlTab^),0);
 SNF:=0; SNO:=0; StyOff:=0; StyLen:=0;
 OwnExport:=False;
 C9Ver:=9;
 If(Chr(FileBuf^[11])>='4')and(Chr(FileBuf^[11])<='9')Then C9Ver:=Ord(FileBuf^[11])-48;
 C9Old:=C9Ver<=5;
 If C9Old Then CoordK:=0.254 Else CoordK:=0.001;
 NewDocument;
 PagesDone:=0; CurPageSkip:=False; SkipLayer:=False; C9Full:=False;
 SkipText:=0; SkipBmp:=0; SkipOther:=0; SkipFx:=0;
 Ok:=False;
 BmpN:=0;
 Pos:=12;
 While Pos+8<=Total Do Begin
  Sz:=F32(Pos+4);
  If(Sz<0)or(Pos+8+Sz>Total)Then Break;
  If(Chr(FileBuf^[Pos])+Chr(FileBuf^[Pos+1])+Chr(FileBuf^[Pos+2])+Chr(FileBuf^[Pos+3])='LIST')and(Pos+16<=Total)Then Begin
   LT:=Chr(FileBuf^[Pos+8])+Chr(FileBuf^[Pos+9])+Chr(FileBuf^[Pos+10])+Chr(FileBuf^[Pos+11]);
   If LT='cmpr' Then Begin
    Body:=Pos+12;
    If Sz>=20 Then Begin
     Cs:=F32(Body);
     Us:=F32(Body+4);
     Bi:=F32(Body+8);
     Bu:=F32(Body+12);
     If(Us>0)and(Us<400000000)and(Cs>8)and(Body+16+Cs<=Pos+8+Sz)Then Begin
      GetMem(Dat,Us);
      DatLen:=Us;
      BlkN:=0;
      Blk:=NIL;
      Tmp:=@FileBuf^[Body+24];
      If Inflate(Tmp,Cs-8,Dat,Us)Then Begin
       If(Bi>8)and(Bu>=4)and(Body+16+Cs+Bi<=Pos+8+Sz+1)Then Begin
        GetMem(Blk,Bu);
        Tmp:=@FileBuf^[Body+16+Cs+8];
        If Inflate(Tmp,Bi-8,PBig(Blk),Bu)Then BlkN:=Bu Div 4;
       End;
       If BlkN>0 Then Begin
        C9Process;
        Ok:=True;
       End;
       If Blk<>NIL Then FreeMem(Blk,Bu);
       Blk:=NIL;
      End;
      FreeMem(Dat,Us);
      Dat:=NIL;
     End;
    End;
   End
    Else Begin
     { liste non comprimee (anciennes versions) : tailles litterales }
     Dat:=FileBuf;
     DatLen:=Total;
     BlkN:=0;
     Blk:=NIL;
     If LT='bmpt' Then C9Walk(Pos,Pos+8+Sz,'','',-1);
     If(LT='doc ')or(LT='page')Then Begin
      PendValid:=False;
      For Chunk:=0 To 1 Do Begin
       CurGroup:=0;
       C9Walk(Pos,Pos+8+Sz,'','',Chunk);
      End;
      Ok:=True;
     End;
    End;
  End;
  Pos:=Pos+8+Sz+(Sz And 1);
 End;
 Dispose(FillTab);
 Dispose(OutlTab);
 FreeMem(FileBuf,Total);
 FileBuf:=NIL;
 If Ok Then Begin
  { le fichier range les objets du premier plan vers l'arriere-plan }
  ListReverse;
  C9Info:=IStr(ObjCount)+' objets';
  If SkipText>0 Then C9Info:=C9Info+', '+IStr(SkipText)+' textes ignor'#130's';
  If ImgCount>0 Then C9Info:=C9Info+', '+IStr(ImgCount)+' images d'#130'cod'#130'es';
  If SkipBmp>0 Then C9Info:=C9Info+', '+IStr(SkipBmp)+' bitmaps remplac'#130's par un cadre';
  If SkipFx>0 Then C9Info:=C9Info+', '+IStr(SkipFx)+' effets ignor'#130's';
  If SkipOther>0 Then C9Info:=C9Info+', '+IStr(SkipOther)+' objets non reconnus';
  If C9Full Then C9Info:=C9Info+' (limite atteinte)';
  Modified:=False;
 End;
 LoadCDR9:=Ok;
End;
{$ENDIF}

{ ------------------------------------------------------------------ }
{ Exemples de dessins (generes sans interface graphique)            }
{ ------------------------------------------------------------------ }

Function Mk(Kind:Byte;N:Integer;Out,Fill:Integer;W:LongInt):PObj;
Var O:PObj;
Begin
 O:=NewObj(Kind,N);
 O^.OutCol:=Out;
 O^.OutW:=W;
 If Fill>=0 Then Begin
  O^.FillCol:=Fill;
  O^.FillKind:=FK_SOLID;
 End
  Else
 Begin
  O^.FillCol:=-1;
  O^.FillKind:=FK_NONE;
 End;
 Mk:=O;
End;

Procedure SRect(X1,Y1,X2,Y2:LongInt;Out,Fill:Integer;W:LongInt);
Var O:PObj;
Begin
 O:=Mk(K_RECT,2,Out,Fill,W);
 O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
 O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
 O^.Closed:=True;
 AddObj(O);
End;

Procedure SEllipse(X1,Y1,X2,Y2:LongInt;Out,Fill:Integer;W:LongInt);
Var O:PObj;
Begin
 O:=Mk(K_ELLIPSE,2,Out,Fill,W);
 O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
 O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
 O^.Closed:=True;
 AddObj(O);
End;

Procedure SLine(X1,Y1,X2,Y2:LongInt;Out:Integer;W:LongInt);
Var O:PObj;
Begin
 O:=Mk(K_LINE,2,Out,-1,W);
 O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
 O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
 AddObj(O);
End;

Procedure SText(X,Y,Size:LongInt;Const S:String;Col:Integer);
Var O:PObj;
Begin
 O:=Mk(K_TEXT,1,Col,Col,1);
 O^.Pts^[0].X:=X; O^.Pts^[0].Y:=Y;
 O^.TextSize:=Size;
 O^.Font:=0;
 O^.Txt:=Copy(S,1,60);
 AddObj(O);
End;

Procedure SShape(O:PObj;Out,Fill:Integer;W:LongInt);
Begin
 O^.OutCol:=Out;
 O^.OutW:=W;
 If Fill>=0 Then Begin
  O^.FillCol:=Fill;
  O^.FillKind:=FK_SOLID;
 End;
 AddObj(O);
End;

Function LastObj:PObj;
Begin
 LastObj:=ObjTail;
End;

Procedure SampleLogo;
Var O:PObj;
Begin
 NewDocument;
 PageW:=2970;
 PageH:=2100;
 SRect(0,0,2970,2100,-1,15,1);
 With LastObj^ Do Begin FillKind:=FK_GRADV; FillCol:=1; FillCol2:=11; End;
 SEllipse(1000,500,1970,1470,15,14,30);
 LastObj^.Shadow:=True;
 SShape(MakeRegular(1485,985,360,360,5,True),4,12,20);
 SText(560,1620,260,'CLONEDRAW',15);
 SText(940,1900,100,'Dessin vectoriel',14);
 SLine(300,1500,2670,1500,14,10);
End;

Procedure SampleShapes;
Var O:PObj;
    P:Array[0..4] of TPt;
Begin
 NewDocument;
 PageW:=2970;
 PageH:=2100;
 SText(300,100,180,'Formes de base',0);
 SRect(300,400,1000,800,0,9,10);
 SEllipse(1200,400,1900,800,0,10,10);
 SShape(MakeRegular(2400,600,350,230,6,False),0,12,10);
 SShape(MakeRegular(650,1200,300,280,5,True),0,14,10);
 SLine(1100,1000,1900,1450,4,40);
 O:=Mk(K_POLYLINE,5,1,-1,20);
 O^.Pts^[0].X:=2100; O^.Pts^[0].Y:=1000;
 O^.Pts^[1].X:=2300; O^.Pts^[1].Y:=1450;
 O^.Pts^[2].X:=2400; O^.Pts^[2].Y:=1050;
 O^.Pts^[3].X:=2600; O^.Pts^[3].Y:=1500;
 O^.Pts^[4].X:=2800; O^.Pts^[4].Y:=1000;
 AddObj(O);
 P[0].X:=300; P[0].Y:=1850;
 P[1].X:=800; P[1].Y:=1600;
 P[2].X:=1300; P[2].Y:=1950;
 P[3].X:=1800; P[3].Y:=1650;
 P[4].X:=2300; P[4].Y:=1900;
 O:=MakeSmoothCurve(P,5);
 O^.OutCol:=5;
 O^.OutW:=30;
 AddObj(O);
 SText(2350,1700,110,'Texte',4);
End;

Procedure SampleFills;
Var I:Integer;
    O:PObj;
Begin
 NewDocument;
 SText(300,150,180,'Remplissages',0);
 SRect(300,500,1000,1000,0,12,10);
 LastObj^.FillKind:=FK_GRADV; LastObj^.FillCol:=12; LastObj^.FillCol2:=14;
 SRect(1100,500,1800,1000,0,1,10);
 LastObj^.FillKind:=FK_GRADH; LastObj^.FillCol:=1; LastObj^.FillCol2:=15;
 For I:=1 To 8 Do Begin
  SRect(300+((I-1) Mod 4)*450,1200+((I-1) Div 4)*450,650+((I-1) Mod 4)*450,
        1550+((I-1) Div 4)*450,0,4,10);
  LastObj^.FillKind:=FK_PATTERN;
  LastObj^.Pattern:=I;
  LastObj^.FillCol:=1;
  LastObj^.FillCol2:=15;
 End;
 SEllipse(300,2300,900,2800,0,9,10);
 LastObj^.Extrude:=True;
 SEllipse(1200,2300,1800,2800,0,11,10);
 LastObj^.Shadow:=True;
End;

Procedure SampleCard;
Begin
 NewDocument;
 PageW:=1100;
 PageH:=650;
 SRect(0,0,1100,650,-1,15,1);
 SRect(0,0,1100,160,-1,1,1);
 LastObj^.FillKind:=FK_GRADH; LastObj^.FillCol:=1; LastObj^.FillCol2:=9;
 SText(60,40,80,'GLADIR INFORMATIQUE',15);
 SText(60,260,70,'Sylvain Maltais',0);
 SText(60,350,45,'Developpeur',8);
 SText(60,470,40,'support@gladir.com',1);
 SText(60,530,40,'www.gladir.com',1);
 SEllipse(860,230,1020,390,1,14,10);
 SShape(MakeRegular(940,310,60,60,5,True),4,12,5);
End;

Procedure MakeSamples;
Var Dir:String;
 Procedure Save(Const N:String);
 Begin
  If SaveCDR(Dir+N+'.CDR')Then WriteLn('  ',Dir,N,'.CDR')
   Else WriteLn('  Erreur : ',Dir,N,'.CDR');
 End;
Begin
 Dir:='SAMPLES\CORELDRAW\';
 {$I-}MkDir('SAMPLES');{$I+}
 If IOResult<>0 Then ;
 {$I-}MkDir('SAMPLES\CORELDRAW');{$I+}
 If IOResult<>0 Then ;
 WriteLn('Generation des exemples :');
 SampleLogo;   Save('LOGO');
 DocName:='LOGO.SVG';
 If SaveSVG(Dir+'LOGO.SVG')Then WriteLn('  ',Dir,'LOGO.SVG');
 SampleShapes; Save('FORMES');
 SampleFills;  Save('FILLS');
 SampleCard;   Save('CARTE');
End;

{ ------------------------------------------------------------------ }
{ OS2-Zero : Graph, Crt et souris sur Presentation Manager            }
{ ------------------------------------------------------------------ }
{ La version DOS dessine toute son interface avec l'unite Graph (menus,
  barres d'outils, palette, regles, barres de defilement, boites de
  dialogue) et lit la souris et le clavier dans sa propre boucle. Pour
  OS2-Zero :
   - la zone de dessin (regles + page) est une fenetre enfant de PM qui
     montre une image de 256 couleurs gardee en memoire (un octet par
     point, palette de CorailDRAW) ; les routines de Graph utilisees par
     le rendu (Line, Rectangle, Bar, Ellipse, Circle, Arc, FillEllipse,
     FillPoly, PutPixel, GetPixel, OutTextXY, styles de trait, mode XOR,
     SetViewPort) sont ecrites ici et dessinent dans cette image ; seules
     les zones modifiees sont recopiees par GpiDrawBits ;
   - une seconde image (AuxB) sert a dessiner les icones des boutons, la
     palette de couleurs et les illustrations des boites de PM ;
   - la souris (WM_MOUSEMOVE, WM_BUTTON*) et le clavier (WM_CHAR, traduit
     en codes de Crt.ReadKey) de la fenetre de dessin remplissent l'etat
     lu par PollMouse, KeyPressed et ReadKey ; les commandes des menus,
     des boutons et de la palette passent par une file de commandes.
  Le programme reste en un seul fichier : cette couche remplace les unites
  Graph, Crt et PtcMouse de la version Free Pascal. }

Const
 UI_BG=7; UI_HI=15; UI_SH=8; UI_DK=0; UI_SEL=1;
 CANVAS_BG=39;
 DM_NONE=0; DM_MOVE=1; DM_SIZE=2; DM_MARQUEE=3; DM_CREATE=4; DM_NODE=5;
 DM_PAN=6; DM_ZBOX=7; DM_SCROLLH=8; DM_SCROLLV=9; DM_GUIDE=10; DM_ROT=11; DM_SKEW=12;
 DM_BEZ=13; DM_GRAD=14;
 EXT_STEPS=8; EXT_STEP=18; SHADOW_OFF=70;

 { constantes du BGI utilisees par le rendu }
 EmptyFill=0; SolidFill=1;
 SolidLn=0; DottedLn=1; CenterLn=2; DashedLn=3; UserBitLn=4;
 NormWidth=1; ThickWidth=3;
 CopyPut=0; XORPut=1;
 DefaultFont=0; HorizDir=0; VertDir=1;
 grOk=0;

 { Presentation Manager }
 WM_CREATE=$0001; WM_SIZE=$0007; WM_COMMAND=$0020; WM_SYSCOMMAND=$0021; WM_PAINT=$0023;
 WM_TIMER=$0024; WM_CLOSE=$0029; WM_QUIT=$002A; WM_CONTROL=$0030; WM_VSCROLL=$0031;
 WM_HSCROLL=$0032; WM_INITMENU=$0033; WM_MENUEND=$0035; WM_MOUSEMOVE=$0070;
 WM_BUTTON1DOWN=$0071; WM_BUTTON1UP=$0072; WM_BUTTON1DBLCLK=$0073;
 WM_BUTTON2DOWN=$0074; WM_BUTTON2UP=$0075; WM_BUTTON2DBLCLK=$0076; WM_CHAR=$007A;
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_SIZEBORDER=8; FCF_MINBUTTON=$10; FCF_MAXBUTTON=$20;
 FCF_DLGBORDER=$100; FCF_TASKLIST=$800;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_ACTIVATE=$80;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10; MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MM_SETITEMATTR=$0192;
 MB_OK=0; MB_YESNO=4; MB_YESNOCANCEL=5; MB_ICONQUESTION=$10; MB_ICONEXCLAMATION=$20;
 MB_INFORMATION=$30; MB_MOVEABLE=$4000;
 MBID_CANCEL=2; MBID_YES=6; MBID_NO=7;
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SHIFT=8; KC_CTRL=$10; KC_ALT=$20; KC_KEYUP=$40;
 VK_BACKSPACE=$05; VK_TAB=$06; VK_BACKTAB=$07; VK_NEWLINE=$08; VK_ESC=$0F;
 VK_PAGEUP=$11; VK_PAGEDOWN=$12; VK_END=$13; VK_HOME=$14; VK_LEFT=$15; VK_UP=$16;
 VK_RIGHT=$17; VK_DOWN=$18; VK_INSERT=$1A; VK_DELETE=$1B; VK_ENTER=$1E; VK_F1=$20;
 PM_REMOVE=1;
 WC_BUTTON=$FFFF0003; WC_STATIC=$FFFF0005; WC_ENTRYFIELD=$FFFF0006; WC_LISTBOX=$FFFF0007;
 WC_SCROLLBAR=$FFFF0008;
 WS_VISIBLE=$80000000; WS_TABSTOP=$00020000;
 BS_PUSHBUTTON=0; BS_DEFAULT=$0400;
 SS_TEXT=1;
 ES_AUTOSCROLL=4; ES_MARGIN=8;
 SBS_HORZ=0; SBS_VERT=1;
 EM_SETSEL=$0142; EM_SETTEXTLIMIT=$0143;
 BM_SETHILITE=$0123;
 SBM_SETSCROLLBAR=$01A0; SBM_SETPOS=$01A1; SBM_SETTHUMBSIZE=$01A6;
 LM_INSERTITEM=$0161; LM_SETTOPINDEX=$0162; LM_SELECTITEM=$0164; LM_QUERYSELECTION=$0165;
 LM_DELETEALL=$016E;
 LN_SELECT=1; LN_ENTER=5;
 SB_LINEUP=1; SB_LINEDOWN=2; SB_PAGEUP=3; SB_PAGEDOWN=4; SB_SLIDERTRACK=5; SB_SLIDERPOSITION=6;
 CLR_WHITE=-2; CLR_BLACK=-1; CLR_DARKGRAY=8; CLR_PALEGRAY=15;
 FID_MENU=$8005;
 { image auxiliaire (icones, palette, illustrations) }
 AUX_W=640; AUX_H=200;

Type
 PointType=Record X,Y:Integer; End;
 TFbBuf=Array[0..99999999] of Byte;
 PFbBuf=^TFbBuf;

Function WinInitialize(Fl:LongInt):LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt; External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt; External 'PMWIN';
Function WinPeekMsg(Hab,P,HF,First,Last,Fl:LongInt):LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt; External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt; External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt; External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt; External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinSysClassProc(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN' Name 'WINSYSCLASSPROC';
Function WinSubclassWindow(H,Proc:LongInt):LongInt; External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt; External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt; External 'PMWIN';
Function WinFillRect(Hps,P,C:LongInt):LongInt; External 'PMWIN';
Function WinDrawText(Hps,Cch,P,PR,Fg,Bg,Fl:LongInt):LongInt; External 'PMWIN';
Function WinInvalidateRect(H,P,Inc:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt; External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt; External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt; External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt; External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinPostMsg(H,Msg,Mp1,Mp2:LongInt):LongInt; External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt; External 'PMWIN';
Function WinPopupMenu(HPar,HOwn,HMenu,X,Y,Id,Fs:LongInt):LongInt; External 'PMWIN';
Function WinWindowFromID(HPar,Id:LongInt):LongInt; External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt; External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinQueryFocus(HD:LongInt):LongInt; External 'PMWIN';
Function WinSetCapture(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt; External 'PMWIN';
Function WinGetPS(H:LongInt):LongInt; External 'PMWIN';
Function WinReleasePS(Hps:LongInt):LongInt; External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt; External 'PMWIN';
Function GpiDrawBits(Hps,PBits,Pbmi,N,P,Rop,Fl:LongInt):LongInt; External 'PMGPI';
Function DosSleep(Ms:LongInt):LongInt; External 'DOSCALLS';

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
 Hab,Hmq,Frame,Client,Canv,PalWin,HScr,VScr,Dummy:LongInt;
 { image de la zone de dessin : FbMaxW x FbMaxH allouee (taille de l'ecran),
   FbW x FbH visible (taille de la fenetre de dessin) ; lignes de bas en haut }
 Fb:PFbBuf;
 FbMaxW,FbMaxH,FbW,FbH:LongInt;
 AuxB:Array[0..AUX_W*AUX_H-1] of Byte;
 Bmi,BmiA:Array[0..16+256*4-1] of Byte;
 { cible courante de Graph }
 GBuf:PFbBuf;
 GStride,GRows,GW,GHt:LongInt;
 GMain:Boolean;
 DirtyX1,DirtyY1,DirtyX2,DirtyY2:LongInt;
 GColor,GFillColor,GFillStyle,GLineStyle,GLinePat,GThick,GWrite,GTextDir,GBkColor:LongInt;
 VOX,VOY,ClipX1,ClipY1,ClipX2,ClipY2:LongInt;
 { souris, clavier et commandes }
 EvMX,EvMY,EvMB,MLatch:LongInt;
 KeyQ:Array[0..127] of LongInt;
 KeyH,KeyT,PendScan:LongInt;
 CmdQ:Array[0..63] of LongInt;
 CmdH,CmdT:LongInt;
 Qmsg:Array[0..7] of LongInt;
 NameZ,NameZ2:Array[0..1023] of Byte;
 TxtBuf:Array[0..1023] of Byte;
 MenuT:Array[0..32767] of Byte;
 MenuLen:LongInt;
 PmMenuUp:Boolean;
 TestMode:Boolean;

{ --- memoire et chaines a zero final --- }

Procedure MemWrB(A,V:LongInt);
Type PB1=^Byte;
Var Q:PB1;
Begin
 Q:=Pointer(A);
 Q^:=V;
End;

Procedure MemWrW(A,V:LongInt);
Begin
 MemWrB(A,V And 255);
 MemWrB(A+1,(V Shr 8) And 255);
End;

Procedure MemWrL(A,V:LongInt);
Begin
 MemWrW(A,V And $FFFF);
 MemWrW(A+2,(V Shr 16) And $FFFF);
End;

Function MemRdB(A:LongInt):LongInt;
Type PB1=^Byte;
Var Q:PB1;
Begin
 Q:=Pointer(A);
 MemRdB:=Q^;
End;

Procedure PutZ(A:LongInt;S:String);
Var K:LongInt;
Begin
 For K:=1 To Length(S) Do MemWrB(A+K-1,Ord(S[K]));
 MemWrB(A+Length(S),0);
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

Function Lo16(V:LongInt):LongInt;
Begin
 Lo16:=V And $FFFF;
End;

Function Hi16(V:LongInt):LongInt;
Begin
 Hi16:=(V Shr 16) And $FFFF;
End;

Function S16(V:LongInt):LongInt;
Begin
 V:=V And $FFFF;
 If V>=$8000 Then V:=V-$10000;
 S16:=V;
End;

{ texte d'une fenetre de PM }
Function WinText(H:LongInt):String;
Var Buf:Array[0..259] of Byte;
    N,K:LongInt;
    S:String;
Begin
 N:=WinQueryWindowText(H,250,LongInt(@Buf));
 S:='';
 K:=0;
 While(K<N)and(K<250)and(Buf[K]<>0)Do Begin S:=S+Chr(Buf[K]); Inc(K); End;
 WinText:=S;
End;

{ trace sur le port serie COM1 (essais /TEST) }
Procedure LogCom(S:String);
Var I,C:LongInt;
Begin
 S:=S+Chr(13)+Chr(10);
 For I:=1 To Length(S) Do Begin
  C:=Ord(S[I]);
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

{ --- images et palette --- }

Procedure InitBmi;
Begin
 FillChar(Bmi,SizeOf(Bmi),0);
 MemWrL(LongInt(@Bmi),16); MemWrL(LongInt(@Bmi)+4,FbMaxW); MemWrL(LongInt(@Bmi)+8,FbMaxH);
 MemWrW(LongInt(@Bmi)+12,1); MemWrW(LongInt(@Bmi)+14,8);
 FillChar(BmiA,SizeOf(BmiA),0);
 MemWrL(LongInt(@BmiA),16); MemWrL(LongInt(@BmiA)+4,AUX_W); MemWrL(LongInt(@BmiA)+8,AUX_H);
 MemWrW(LongInt(@BmiA)+12,1); MemWrW(LongInt(@BmiA)+14,8);
End;

Procedure SetRGBPalette(I,R,G,B:LongInt);
Var A:LongInt;
Begin
 If(I<0)or(I>255)Then Exit;
 A:=16+I*4;
 Bmi[A]:=B And 255; Bmi[A+1]:=G And 255; Bmi[A+2]:=R And 255; Bmi[A+3]:=0;
 BmiA[A]:=B And 255; BmiA[A+1]:=G And 255; BmiA[A+2]:=R And 255; BmiA[A+3]:=0;
End;

{ cible de Graph : l'image de la zone de dessin ou l'image auxiliaire }
Procedure TargetMain;
Begin
 GBuf:=Fb; GStride:=FbMaxW; GRows:=FbMaxH; GW:=FbW; GHt:=FbH; GMain:=True;
 VOX:=0; VOY:=0; ClipX1:=0; ClipY1:=0; ClipX2:=GW-1; ClipY2:=GHt-1;
End;

Procedure TargetAux(W,H:LongInt);
Begin
 If W>AUX_W Then W:=AUX_W;
 If H>AUX_H Then H:=AUX_H;
 GBuf:=PFbBuf(@AuxB); GStride:=AUX_W; GRows:=AUX_H; GW:=W; GHt:=H; GMain:=False;
 VOX:=0; VOY:=0; ClipX1:=0; ClipY1:=0; ClipX2:=W-1; ClipY2:=H-1;
End;

Procedure GTouch(X1,Y1,X2,Y2:LongInt);
Begin
 If Not GMain Then Exit;
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 If DirtyX1<0 Then Begin
  DirtyX1:=X1; DirtyY1:=Y1; DirtyX2:=X2; DirtyY2:=Y2;
 End
  Else Begin
   If X1<DirtyX1 Then DirtyX1:=X1;
   If Y1<DirtyY1 Then DirtyY1:=Y1;
   If X2>DirtyX2 Then DirtyX2:=X2;
   If Y2>DirtyY2 Then DirtyY2:=Y2;
  End;
End;

Procedure Plot(X,Y,C:LongInt);
Var A:LongInt;
Begin
 If(X<ClipX1)or(Y<ClipY1)or(X>ClipX2)or(Y>ClipY2)Then Exit;
 A:=(GRows-1-Y)*GStride+X;
 If GWrite=XORPut Then GBuf^[A]:=(GBuf^[A] Xor C) And 255 Else GBuf^[A]:=C And 255;
End;

Procedure HSpan(X1,X2,Y,C:LongInt);
Var A,X:LongInt;
Begin
 If(Y<ClipY1)or(Y>ClipY2)Then Exit;
 If X1>X2 Then Begin A:=X1; X1:=X2; X2:=A; End;
 If X1<ClipX1 Then X1:=ClipX1;
 If X2>ClipX2 Then X2:=ClipX2;
 If X2<X1 Then Exit;
 A:=(GRows-1-Y)*GStride;
 If GWrite=XORPut Then
  For X:=X1 To X2 Do GBuf^[A+X]:=(GBuf^[A+X] Xor C) And 255
 Else
  FillChar(GBuf^[A+X1],X2-X1+1,C And 255);
End;

{ copie de l'image de la zone de dessin (rectangle X1..X2, Y1..Y2 compte
  depuis le haut) dans la fenetre de dessin }
Procedure BlitFb(Hps,X1,Y1,X2,Y2:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If X1<0 Then X1:=0;
 If Y1<0 Then Y1:=0;
 If X2>FbW-1 Then X2:=FbW-1;
 If Y2>FbH-1 Then Y2:=FbH-1;
 If(X2<X1)or(Y2<Y1)Then Exit;
 P[0]:=X1; P[1]:=FbH-1-Y2; P[2]:=X2+1; P[3]:=FbH-Y1;
 P[4]:=X1; P[5]:=FbMaxH-1-Y2; P[6]:=X2+1; P[7]:=FbMaxH-Y1;
 Dummy:=GpiDrawBits(Hps,LongInt(Fb),LongInt(@Bmi),4,LongInt(@P),$CC,0);
End;

{ copie d'un rectangle W x H de l'image auxiliaire (SX, SY depuis le haut)
  au point (DX, DY) d'une fenetre de hauteur WinH (DY depuis le haut) }
Procedure BlitAux(Hps,WinH,DX,DY,W,H,SX,SY:LongInt);
Var P:Array[0..7] of LongInt;
Begin
 If(W<=0)or(H<=0)Then Exit;
 P[0]:=DX; P[1]:=WinH-DY-H; P[2]:=DX+W; P[3]:=WinH-DY;
 P[4]:=SX; P[5]:=AUX_H-SY-H; P[6]:=SX+W; P[7]:=AUX_H-SY;
 Dummy:=GpiDrawBits(Hps,LongInt(@AuxB),LongInt(@BmiA),4,LongInt(@P),$CC,0);
End;

Procedure FlushScreen;
Var Hps:LongInt;
Begin
 If(DirtyX1<0)or(Canv=0)Then Exit;
 Hps:=WinGetPS(Canv);
 If Hps<>0 Then Begin
  BlitFb(Hps,DirtyX1,DirtyY1,DirtyX2,DirtyY2);
  Dummy:=WinReleasePS(Hps);
 End;
 DirtyX1:=-1;
End;

Procedure InvalidateAll;
Begin
 DirtyX1:=0; DirtyY1:=0; DirtyX2:=FbW-1; DirtyY2:=FbH-1;
End;

{ --- Graph : etat --- }

Procedure SetColor(C:LongInt);
Begin
 GColor:=C And 255;
End;

Function GetColor:LongInt;
Begin
 GetColor:=GColor;
End;

Procedure SetBkColor(C:LongInt);
Begin
 GBkColor:=C And 255;
End;

Procedure SetLineStyle(Style,Pattern,Thick:LongInt);
Begin
 GLineStyle:=Style;
 Case Style Of
  DottedLn:GLinePat:=$CCCC;
  CenterLn:GLinePat:=$FC78;
  DashedLn:GLinePat:=$F8F8;
  UserBitLn:GLinePat:=Pattern And $FFFF;
 Else GLinePat:=$FFFF;
 End;
 If Thick>=3 Then GThick:=3 Else GThick:=1;
End;

Procedure SetFillStyle(Pattern,Color:LongInt);
Begin
 GFillStyle:=Pattern;
 GFillColor:=Color And 255;
End;

Procedure SetTextStyle(Font,Dir,Size:LongInt);
Begin
 GTextDir:=Dir;
End;

Procedure SetWriteMode(M:LongInt);
Begin
 If M=XORPut Then GWrite:=XORPut Else GWrite:=CopyPut;
End;

Procedure SetViewPort(X1,Y1,X2,Y2:LongInt;Clip:Boolean);
Begin
 VOX:=X1; VOY:=Y1;
 ClipX1:=X1; ClipY1:=Y1; ClipX2:=X2; ClipY2:=Y2;
 If ClipX1<0 Then ClipX1:=0;
 If ClipY1<0 Then ClipY1:=0;
 If ClipX2>GW-1 Then ClipX2:=GW-1;
 If ClipY2>GHt-1 Then ClipY2:=GHt-1;
End;

Function GetMaxX:LongInt;
Begin
 GetMaxX:=GW-1;
End;

Function GetMaxY:LongInt;
Begin
 GetMaxY:=GHt-1;
End;

Function GraphResult:LongInt;
Begin
 GraphResult:=grOk;
End;

Procedure CloseGraph;
Begin
End;

Procedure ClearDevice;
Var Y:LongInt;
Begin
 For Y:=0 To GHt-1 Do FillChar(GBuf^[(GRows-1-Y)*GStride],GW,0);
 GTouch(0,0,GW-1,GHt-1);
End;

{ --- Graph : traits --- }

Procedure LineThin(X1,Y1,X2,Y2:LongInt);
Var Dx,Dy,Sx,Sy,E,E2,N:LongInt;
Begin
 Dx:=Abs(X2-X1); Dy:=-Abs(Y2-Y1);
 If X1<X2 Then Sx:=1 Else Sx:=-1;
 If Y1<Y2 Then Sy:=1 Else Sy:=-1;
 { segment horizontal plein : une seule passe }
 If(Dy=0)and(GLinePat=$FFFF)Then Begin
  HSpan(X1,X2,Y1,GColor);
  Exit;
 End;
 E:=Dx+Dy; N:=0;
 While True Do Begin
  If(GLinePat And($8000 Shr(N And 15)))<>0 Then Plot(X1,Y1,GColor);
  Inc(N);
  If(X1=X2)and(Y1=Y2)Then Exit;
  If N>20000 Then Exit;
  E2:=2*E;
  If E2>=Dy Then Begin E:=E+Dy; X1:=X1+Sx; End;
  If E2<=Dx Then Begin E:=E+Dx; Y1:=Y1+Sy; End;
 End;
End;

Procedure LineAbs(X1,Y1,X2,Y2:LongInt);
Var T:LongInt;
Begin
 { segments tres longs : coupes au cadre (zoom fort) }
 If(Abs(X1)>30000)or(Abs(X2)>30000)or(Abs(Y1)>30000)or(Abs(Y2)>30000)Then Exit;
 T:=X1; If X2<T Then T:=X2;
 If T>ClipX2+2 Then Exit;
 T:=X1; If X2>T Then T:=X2;
 If T<ClipX1-2 Then Exit;
 T:=Y1; If Y2<T Then T:=Y2;
 If T>ClipY2+2 Then Exit;
 T:=Y1; If Y2>T Then T:=Y2;
 If T<ClipY1-2 Then Exit;
 GTouch(Min(X1,X2)-1,Min(Y1,Y2)-1,Max(X1,X2)+1,Max(Y1,Y2)+1);
 If GThick=3 Then Begin
  If Abs(X2-X1)>=Abs(Y2-Y1)Then Begin
   LineThin(X1,Y1-1,X2,Y2-1); LineThin(X1,Y1,X2,Y2); LineThin(X1,Y1+1,X2,Y2+1);
  End
   Else Begin
    LineThin(X1-1,Y1,X2-1,Y2); LineThin(X1,Y1,X2,Y2); LineThin(X1+1,Y1,X2+1,Y2);
   End;
 End
  Else LineThin(X1,Y1,X2,Y2);
End;

Procedure Line(X1,Y1,X2,Y2:LongInt);
Begin
 LineAbs(X1+VOX,Y1+VOY,X2+VOX,Y2+VOY);
End;

Procedure Rectangle(X1,Y1,X2,Y2:LongInt);
Begin
 Line(X1,Y1,X2,Y1); Line(X2,Y1,X2,Y2);
 Line(X2,Y2,X1,Y2); Line(X1,Y2,X1,Y1);
End;

Procedure FillSpanG(X1,X2,Y:LongInt);
Begin
 If GFillStyle=EmptyFill Then HSpan(X1,X2,Y,GBkColor) Else HSpan(X1,X2,Y,GFillColor);
End;

Procedure Bar(X1,Y1,X2,Y2:LongInt);
Var Y,T:LongInt;
Begin
 X1:=X1+VOX; X2:=X2+VOX; Y1:=Y1+VOY; Y2:=Y2+VOY;
 If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
 If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
 If Y1<ClipY1 Then Y1:=ClipY1;
 If Y2>ClipY2 Then Y2:=ClipY2;
 If X1<ClipX1 Then X1:=ClipX1;
 If X2>ClipX2 Then X2:=ClipX2;
 If(X2<X1)or(Y2<Y1)Then Exit;
 GTouch(X1,Y1,X2,Y2);
 For Y:=Y1 To Y2 Do FillSpanG(X1,X2,Y);
End;

Procedure PutPixel(X,Y,C:LongInt);
Begin
 X:=X+VOX; Y:=Y+VOY;
 GTouch(X,Y,X,Y);
 Plot(X,Y,C);
End;

Function GetPixel(X,Y:LongInt):LongInt;
Begin
 X:=X+VOX; Y:=Y+VOY;
 If(X<0)or(Y<0)or(X>=GW)or(Y>=GHt)Then GetPixel:=0
  Else GetPixel:=GBuf^[(GRows-1-Y)*GStride+X];
End;

{ polygone plein (regle pair/impair), puis son contour }
Procedure FillPoly(N:LongInt;Var Pts);
Type TPA=Array[0..999] of PointType;
Var P:^TPA;
    I,J,Y,Y1,Y2,K,T,Xa,Xb,Ya,Yb:LongInt;
    Xs:Array[0..63] of LongInt;
Begin
 P:=@Pts;
 If N<2 Then Exit;
 Y1:=P^[0].Y; Y2:=P^[0].Y;
 For I:=1 To N-1 Do Begin
  If P^[I].Y<Y1 Then Y1:=P^[I].Y;
  If P^[I].Y>Y2 Then Y2:=P^[I].Y;
 End;
 For Y:=Y1 To Y2 Do Begin
  K:=0;
  For I:=0 To N-1 Do Begin
   J:=(I+1) Mod N;
   Xa:=P^[I].X; Ya:=P^[I].Y; Xb:=P^[J].X; Yb:=P^[J].Y;
   If((Ya<=Y)and(Yb>Y))or((Yb<=Y)and(Ya>Y))Then
    If K<64 Then Begin
     Xs[K]:=Xa+((Y-Ya)*(Xb-Xa)) Div (Yb-Ya);
     Inc(K);
    End;
  End;
  For I:=1 To K-1 Do Begin
   T:=Xs[I]; J:=I-1;
   While(J>=0)and(Xs[J]>T)Do Begin Xs[J+1]:=Xs[J]; Dec(J); End;
   Xs[J+1]:=T;
  End;
  I:=0;
  While I+1<K Do Begin
   GTouch(Xs[I]+VOX,Y+VOY,Xs[I+1]+VOX,Y+VOY);
   FillSpanG(Xs[I]+VOX,Xs[I+1]+VOX,Y+VOY);
   Inc(I,2);
  End;
 End;
 For I:=0 To N-1 Do Begin
  J:=(I+1) Mod N;
  Line(P^[I].X,P^[I].Y,P^[J].X,P^[J].Y);
 End;
End;

{ --- Graph : ellipses (angles en degres, sens trigonometrique) --- }

Procedure Ellipse(X,Y,StAngle,EndAngle,XR,YR:LongInt);
Var A,A2,Steps,K,Px,Py,Qx,Qy:LongInt;
    T:Double;
Begin
 X:=X+VOX; Y:=Y+VOY;
 If(XR<=0)and(YR<=0)Then Begin
  GTouch(X,Y,X,Y);
  Plot(X,Y,GColor);
  Exit;
 End;
 If(XR>20000)or(YR>20000)Then Exit;
 A:=StAngle; A2:=EndAngle;
 If A2<=A Then A2:=A2+360;
 If(StAngle=0)and(EndAngle=360)Then A2:=360;
 Steps:=((A2-A)*(XR+YR)) Div 60+8;
 If Steps>720 Then Steps:=720;
 GTouch(X-XR-2,Y-YR-2,X+XR+2,Y+YR+2);
 T:=A*Pi/180;
 Px:=X+Round(XR*Cos(T)); Py:=Y-Round(YR*Sin(T));
 For K:=1 To Steps Do Begin
  T:=(A+(A2-A)*K/Steps)*Pi/180;
  Qx:=X+Round(XR*Cos(T)); Qy:=Y-Round(YR*Sin(T));
  If(Qx<>Px)or(Qy<>Py)Then Begin
   LineAbs(Px,Py,Qx,Qy);
   Px:=Qx; Py:=Qy;
  End;
 End;
End;

Procedure FillEllipse(X,Y,XR,YR:LongInt);
Var Dy,W:LongInt;
    T:Double;
Begin
 If(XR>20000)or(YR>20000)Then Exit;
 GTouch(X+VOX-XR-1,Y+VOY-YR-1,X+VOX+XR+1,Y+VOY+YR+1);
 For Dy:=-YR To YR Do Begin
  If YR=0 Then W:=XR
   Else Begin
    T:=1-(Dy*Dy)/(YR*1.0*YR);
    If T<0 Then T:=0;
    W:=Round(XR*Sqrt(T));
   End;
  FillSpanG(X+VOX-W,X+VOX+W,Y+VOY+Dy);
 End;
 Ellipse(X,Y,0,360,XR,YR);
End;

Procedure Arc(X,Y,StAngle,EndAngle,Radius:LongInt);
Begin
 Ellipse(X,Y,StAngle,EndAngle,Radius,Radius);
End;

Procedure Circle(X,Y,Radius:LongInt);
Begin
 Ellipse(X,Y,0,360,Radius,Radius);
End;

{ --- Graph : texte (police 8 x 8 du BGI, fond transparent) --- }

Procedure OutTextXY(X,Y:LongInt;S:String);
Var I,R,K,B,Cx,Cy,N:LongInt;
Begin
 X:=X+VOX; Y:=Y+VOY;
 N:=Length(S);
 If N=0 Then Exit;
 If GTextDir=VertDir Then Begin
  { texte vertical : de bas en haut, les caracteres tournes d'un quart de tour }
  GTouch(X,Y,X+7,Y+N*8);
  For I:=1 To N Do
   For R:=0 To 7 Do Begin
    B:=Font8[Ord(S[I])*8+R];
    For K:=0 To 7 Do
     If(B And($80 Shr K))<>0 Then Begin
      Cx:=X+R; Cy:=Y+N*8-1-(I-1)*8-K;
      Plot(Cx,Cy,GColor);
     End;
   End;
  Exit;
 End;
 GTouch(X,Y,X+N*8,Y+8);
 For I:=1 To N Do
  For R:=0 To 7 Do Begin
   B:=Font8[Ord(S[I])*8+R];
   If B<>0 Then
    For K:=0 To 7 Do
     If(B And($80 Shr K))<>0 Then Plot(X+(I-1)*8+K,Y+R,GColor);
  End;
End;

Function TextWidth(S:String):LongInt;
Begin
 TextWidth:=Length(S)*8;
End;

{ --- Crt et souris emules --- }

Function KeyCode(Mp1,Mp2:LongInt):LongInt;
Var Fl,Ch,Vk,K:LongInt;
Begin
 KeyCode:=-1;
 Fl:=Lo16(Mp1); Ch:=Lo16(Mp2); Vk:=Hi16(Mp2);
 If(Fl And KC_KEYUP)<>0 Then Exit;
 K:=-1;
 If(Fl And KC_VIRTUALKEY)<>0 Then Begin
  Case Vk Of
   VK_ESC:K:=27;
   VK_NEWLINE,VK_ENTER:K:=13;
   VK_BACKSPACE:K:=8;
   VK_TAB:K:=9;
   VK_UP:K:=256+72;
   VK_DOWN:K:=256+80;
   VK_LEFT:K:=256+75;
   VK_RIGHT:K:=256+77;
   VK_HOME:K:=256+71;
   VK_END:K:=256+79;
   VK_PAGEUP:If(Fl And KC_CTRL)<>0 Then K:=256+132 Else K:=256+73;
   VK_PAGEDOWN:If(Fl And KC_CTRL)<>0 Then K:=256+118 Else K:=256+81;
   VK_INSERT:K:=256+82;
   VK_DELETE:K:=256+83;
  End;
  If(Vk>=VK_F1)and(Vk<=VK_F1+9)and((Fl And(KC_ALT Or KC_CTRL Or KC_SHIFT))=0)Then
   K:=256+59+Vk-VK_F1;
 End;
 If(K<0)and((Fl And KC_ALT)<>0)and((Ch=Ord('x'))or(Ch=Ord('X')))Then K:=256+45
 Else If(K<0)and((Fl And KC_ALT)=0)and((Fl And KC_CHAR)<>0)and(Ch>0)and(Ch<256)Then Begin
  K:=Ch;
  If((Fl And KC_CTRL)<>0)and(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then
   K:=Ord(UpCase(Chr(Ch)))-64;
 End;
 If(K<0)and((Fl And KC_CTRL)<>0)and((Fl And KC_ALT)=0)and(Ch>0)and(Ch<256)Then
  If(UpCase(Chr(Ch))>='A')and(UpCase(Chr(Ch))<='Z')Then K:=Ord(UpCase(Chr(Ch)))-64;
 KeyCode:=K;
End;

Procedure KeyPush(K:LongInt);
Var N:LongInt;
Begin
 N:=(KeyT+1) And 127;
 If N=KeyH Then Exit;
 KeyQ[KeyT]:=K;
 KeyT:=N;
End;

Procedure CmdPush(C:LongInt);
Var N:LongInt;
Begin
 N:=(CmdT+1) And 63;
 If N=CmdH Then Exit;
 CmdQ[CmdT]:=C;
 CmdT:=N;
End;

Function CmdPop(Var C:LongInt):Boolean;
Begin
 CmdPop:=False;
 If CmdH=CmdT Then Exit;
 C:=CmdQ[CmdH];
 CmdH:=(CmdH+1) And 63;
 CmdPop:=True;
End;

Procedure PumpMessages;
Begin
 While WinPeekMsg(Hab,LongInt(@Qmsg),0,0,0,PM_REMOVE)<>0 Do Begin
  If Qmsg[1]=WM_QUIT Then CmdPush(-1)
   Else Dummy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
 End;
End;

Function KeyPressed:Boolean;
Begin
 If PendScan=0 Then PumpMessages;
 KeyPressed:=(PendScan<>0)or(KeyH<>KeyT);
End;

Function ReadKey:Char;
Var K:LongInt;
Begin
 If PendScan<>0 Then Begin
  ReadKey:=Chr(PendScan);
  PendScan:=0;
  Exit;
 End;
 While KeyH=KeyT Do Begin
  PumpMessages;
  If KeyH=KeyT Then Dummy:=DosSleep(10);
 End;
 K:=KeyQ[KeyH];
 KeyH:=(KeyH+1) And 127;
 If K>=256 Then Begin
  PendScan:=K-256;
  ReadKey:=#0;
 End
  Else ReadKey:=Chr(K);
End;

Procedure Delay(Ms:LongInt);
Begin
 FlushScreen;
 PumpMessages;
 If Ms>0 Then Dummy:=DosSleep(Ms);
End;

{ fenetre de dessin : l'image, la souris et le clavier }
Function CanvasProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps:LongInt;
    K:LongInt;
Begin
 CanvasProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   BlitFb(Hps,0,0,FbW-1,FbH-1);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_MOUSEMOVE:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK,WM_BUTTON2DOWN,WM_BUTTON2DBLCLK:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If(Msg=WM_BUTTON1DOWN)or(Msg=WM_BUTTON1DBLCLK)Then K:=1 Else K:=2;
   EvMB:=EvMB Or K; MLatch:=MLatch Or K;
   Dummy:=WinSetFocus(HWND_DESKTOP,H);
   Dummy:=WinSetCapture(HWND_DESKTOP,H);
   CanvasProc:=1;
  End;
  WM_BUTTON1UP,WM_BUTTON2UP:Begin
   EvMX:=S16(Lo16(Mp1)); EvMY:=FbH-1-S16(Hi16(Mp1));
   If Msg=WM_BUTTON1UP Then EvMB:=EvMB And 2 Else EvMB:=EvMB And 1;
   If EvMB=0 Then Dummy:=WinSetCapture(HWND_DESKTOP,0);
   CanvasProc:=1;
  End;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin
    KeyPush(K);
    CanvasProc:=1;
   End
    Else CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
 Else
  CanvasProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ ------------------------------------------------------------------ }
{ Souris et graphique (interface de la version DOS)                  }
{ ------------------------------------------------------------------ }

Var
 MX,MY,MB,OldMB:Integer;
 MouseHidden:Boolean;
 HWMap:Array[0..255] of Byte;
 PaletteY:Integer;
 StatusMsg:String;

Procedure MouseInit;
Begin
End;

Procedure PollMouse;
Begin
 FlushScreen;
 PumpMessages;
 MX:=EvMX; MY:=EvMY; MB:=EvMB Or MLatch;
 MLatch:=0;
End;

Procedure MouseOff;
Begin
 MouseHidden:=True;
End;

Procedure MouseOn;
Begin
 MouseHidden:=False;
End;

Procedure SetCol(C:Integer);
Begin
 If C<0 Then C:=0;
 If C>=PalUsed Then C:=0;
 SetColor(HWMap[C]);
End;

Procedure SetFillCol(C:Integer);
Begin
 If C<0 Then C:=0;
 If C>=PalUsed Then C:=0;
 SetFillStyle(SolidFill,HWMap[C]);
End;

{ police 8 x 8 du texte bitmap : prise directement dans la police du BGI }
Procedure CaptureGlyphs;
Var C,X,Y,B:Integer;
Begin
 FillChar(GlyphRows,SizeOf(GlyphRows),0);
 For C:=32 To 255 Do
  For Y:=0 To 7 Do Begin
   B:=Font8[C*8+Y];
   For X:=0 To 7 Do
    If(B And($80 Shr X))<>0 Then GlyphRows[C,Y]:=GlyphRows[C,Y] Or(1 Shl X);
  End;
 GlyphsReady:=True;
End;

Procedure ApplyPalette;
Var I:Integer;
Begin
 For I:=0 To PalUsed-1 Do Begin
  SetRGBPalette(I,PalR[I],PalG[I],PalB[I]);
  HWMap[I]:=I;
 End;
 If ImgPalOn Then
  For I:=IMG_BASE To 255 Do Begin
   SetRGBPalette(I,PalR[I],PalG[I],PalB[I]);
   HWMap[I]:=I;
  End;
 PalDirty:=False;
 If PalWin<>0 Then Dummy:=WinInvalidateRect(PalWin,0,0);
 If Canv<>0 Then InvalidateAll;
End;

Procedure TxtOut(X,Y:Integer;Const S:String);
Begin
 SetTextStyle(DefaultFont,HorizDir,1);
 OutTextXY(X,Y,Conv(S));
End;

Function TxtW(Const S:String):Integer;
Begin
 TxtW:=Length(Conv(S))*8;
End;

Procedure Box(X1,Y1,X2,Y2,C:Integer);
Begin
 SetFillCol(C);
 Bar(X1,Y1,X2,Y2);
End;

Procedure Bevel(X1,Y1,X2,Y2:Integer;Raised:Boolean);
Begin
 If Raised Then SetCol(UI_HI) Else SetCol(UI_SH);
 Line(X1,Y1,X2-1,Y1);
 Line(X1,Y1,X1,Y2-1);
 If Raised Then SetCol(UI_SH) Else SetCol(UI_HI);
 Line(X2,Y1,X2,Y2);
 Line(X1,Y2,X2,Y2);
End;

Procedure Panel(X1,Y1,X2,Y2:Integer;Raised:Boolean);
Begin
 Box(X1,Y1,X2,Y2,UI_BG);
 Bevel(X1,Y1,X2,Y2,Raised);
End;

Function InRect(PXs,PYs,X,Y,W,H:Integer):Boolean;
Begin
 InRect:=(PXs>=X)and(PXs<X+W)and(PYs>=Y)and(PYs<Y+H);
End;


{ ------------------------------------------------------------------ }
{ Transformations monde <-> ecran (relatif a la zone de dessin)      }
{ ------------------------------------------------------------------ }

Function W2SX(X:LongInt):LongInt;
Begin
 W2SX:=((X-OrgX)*Zoom) Div 1000;
End;

Function W2SY(Y:LongInt):LongInt;
Begin
 W2SY:=((Y-OrgY)*Zoom) Div 1000;
End;

Function S2WX(X:LongInt):LongInt;
Begin
 S2WX:=OrgX+(X*1000) Div Zoom;
End;

Function S2WY(Y:LongInt):LongInt;
Begin
 S2WY:=OrgY+(Y*1000) Div Zoom;
End;

{ Aimantation aux reperes : Hor = reperes horizontaux (valeur Y) }
Function SnapGuide(V:LongInt;Hor:Boolean):LongInt;
Var I:Integer;
    Tol:LongInt;
Begin
 SnapGuide:=V;
 If Not(ShowGuides and SnapGuides)Then Exit;
 Tol:=(8*1000) Div Zoom+1;
 For I:=0 To GuideN-1 Do
  If(GuideHor[I]=Hor)and(Abs(GuidePos[I]-V)<=Tol)Then Begin
   SnapGuide:=GuidePos[I];
   Exit;
  End;
End;

Function SnapW(V:LongInt):LongInt;
Begin
 If Not SnapGrid Then Begin
  SnapW:=V;
  Exit;
 End;
 If V>=0 Then SnapW:=((V+GridSize Div 2) Div GridSize)*GridSize
         Else SnapW:=-(((-V)+GridSize Div 2) Div GridSize)*GridSize;
End;

Function SnapWX(V:LongInt):LongInt;
Var G:LongInt;
Begin
 G:=SnapGuide(V,False);
 If G<>V Then SnapWX:=G Else SnapWX:=SnapW(V);
End;

Function SnapWY(V:LongInt):LongInt;
Var G:LongInt;
Begin
 G:=SnapGuide(V,True);
 If G<>V Then SnapWY:=G Else SnapWY:=SnapW(V);
End;

Procedure ViewWorld(Var VW,VH:LongInt);
Begin
 VW:=(LongInt(CanvasW)*1000) Div Zoom;
 VH:=(LongInt(CanvasH)*1000) Div Zoom;
End;

Procedure ClampView;
Var VW,VH,MinX,MaxX,MinY,MaxY:LongInt;
Begin
 If Zoom<20 Then Zoom:=20;
 If Zoom>8000 Then Zoom:=8000;
 ViewWorld(VW,VH);
 MinX:=-1500; MaxX:=PageW+1500;
 MinY:=-1500; MaxY:=PageH+1500;
 If VW>=MaxX-MinX Then OrgX:=(PageW-VW) Div 2
  Else Begin
   If OrgX<MinX Then OrgX:=MinX;
   If OrgX>MaxX-VW Then OrgX:=MaxX-VW;
  End;
 If VH>=MaxY-MinY Then OrgY:=(PageH-VH) Div 2
  Else Begin
   If OrgY<MinY Then OrgY:=MinY;
   If OrgY>MaxY-VH Then OrgY:=MaxY-VH;
  End;
End;

Procedure ZoomAt(SX,SY:Integer;Num,Den:LongInt);
Var WX,WY:LongInt;
Begin
 WX:=S2WX(SX);
 WY:=S2WY(SY);
 Zoom:=Clamp((Zoom*Num) Div Den,20,8000);
 OrgX:=WX-(LongInt(SX)*1000) Div Zoom;
 OrgY:=WY-(LongInt(SY)*1000) Div Zoom;
 ClampView;
End;

Procedure ZoomFit;
Var Z1,Z2:LongInt;
    VW,VH:LongInt;
Begin
 Z1:=(LongInt(CanvasW-16)*1000) Div PageW;
 Z2:=(LongInt(CanvasH-16)*1000) Div PageH;
 Zoom:=Min(Z1,Z2);
 If Zoom<20 Then Zoom:=20;
 ViewWorld(VW,VH);
 OrgX:=(PageW-VW) Div 2;
 OrgY:=(PageH-VH) Div 2;
 ClampView;
End;

Procedure ZoomRect(X1,Y1,X2,Y2:LongInt);
Var Z1,Z2,VW,VH:LongInt;
Begin
 If X2-X1<20 Then X2:=X1+20;
 If Y2-Y1<20 Then Y2:=Y1+20;
 Z1:=(LongInt(CanvasW-16)*1000) Div (X2-X1);
 Z2:=(LongInt(CanvasH-16)*1000) Div (Y2-Y1);
 Zoom:=Min(Z1,Z2);
 If Zoom>8000 Then Zoom:=8000;
 If Zoom<20 Then Zoom:=20;
 ViewWorld(VW,VH);
 OrgX:=(X1+X2) Div 2-VW Div 2;
 OrgY:=(Y1+Y2) Div 2-VH Div 2;
 ClampView;
End;

{ ------------------------------------------------------------------ }
{ Geometrie ecran                                                    }
{ ------------------------------------------------------------------ }

Procedure AddP(X,Y:LongInt);
Begin
 If PN<MAXPOLY Then Begin
  PX[PN]:=X;
  PY[PN]:=Y;
  Inc(PN);
 End;
End;

{ Dernier indice du contour C du tampon }
Function PCE(C:Integer):Integer;
Var E:Integer;
Begin
 If C+1<PCN Then E:=PCS[C+1]-1 Else E:=PN-1;
 If E>PN-1 Then E:=PN-1;
 PCE:=E;
End;

Procedure BuildPoly(O:PObj;OX,OY:LongInt);
Var I,J,T:Integer;
    X1,Y1,X2,Y2,CX,CY,RX,RY:LongInt;
    U,TT,U3,U2,T2,T3,A,B,C,D:LongInt;
    P:Array[0..3] of TPt;
Begin
 PN:=0;
 PCN:=1;
 PCS[0]:=0;
 PClosed:=False;
 Case O^.Kind Of
  K_LINE,K_POLYLINE,K_POLY:Begin
   For I:=0 To O^.N-1 Do
    AddP(W2SX(O^.Pts^[I].X+OX),W2SY(O^.Pts^[I].Y+OY));
   PClosed:=O^.Kind=K_POLY;
  End;
  K_RECT,K_TEXT,K_BITMAP:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   AddP(W2SX(X1+OX),W2SY(Y1+OY));
   AddP(W2SX(X2+OX),W2SY(Y1+OY));
   AddP(W2SX(X2+OX),W2SY(Y2+OY));
   AddP(W2SX(X1+OX),W2SY(Y2+OY));
   PClosed:=True;
  End;
  K_ELLIPSE:Begin
   ObjBBox(O,X1,Y1,X2,Y2);
   CX:=(X1+X2) Div 2+OX;
   CY:=(Y1+Y2) Div 2+OY;
   RX:=(X2-X1) Div 2;
   RY:=(Y2-Y1) Div 2;
   For I:=0 To 47 Do
    AddP(W2SX(CX+(RX*ECos[I]) Div 1000),W2SY(CY+(RY*ESin[I]) Div 1000));
   PClosed:=True;
  End;
  K_BEZIER:Begin
   AddP(W2SX(O^.Pts^[0].X+OX),W2SY(O^.Pts^[0].Y+OY));
   I:=0;
   While I+3<=O^.N-1 Do Begin
    If O^.Pts^[I+1].X=BRK Then Begin
     If PCN<64 Then Begin
      PCS[PCN]:=PN;
      Inc(PCN);
     End;
     AddP(W2SX(O^.Pts^[I+3].X+OX),W2SY(O^.Pts^[I+3].Y+OY));
     Inc(I,3);
     Continue;
    End;
    For J:=0 To 3 Do Begin
     P[J].X:=O^.Pts^[I+J].X+OX;
     P[J].Y:=O^.Pts^[I+J].Y+OY;
    End;
    For T:=1 To 12 Do Begin
     TT:=T;
     U:=12-T;
     U3:=U*U*U;
     U2:=3*U*U*TT;
     T2:=3*U*TT*TT;
     T3:=TT*TT*TT;
     A:=(U3*P[0].X+U2*P[1].X+T2*P[2].X+T3*P[3].X) Div 1728;
     B:=(U3*P[0].Y+U2*P[1].Y+T2*P[2].Y+T3*P[3].Y) Div 1728;
     C:=A; D:=B;
     AddP(W2SX(C),W2SY(D));
    End;
    Inc(I,3);
   End;
   PClosed:=O^.Closed;
  End;
 End;
 For I:=0 To PN-1 Do Begin
  PX[I]:=Clamp(PX[I],-30000,30000);
  PY[I]:=Clamp(PY[I],-30000,30000);
 End;
End;

Function PointInPoly(X,Y:LongInt):Boolean;
Var I,J,C:Integer;
    Inside:Boolean;
Begin
 Inside:=False;
 For C:=0 To PCN-1 Do Begin
  J:=PCE(C);
  For I:=PCS[C] To PCE(C) Do Begin
   If((PY[I]>Y)<>(PY[J]>Y))Then
    If X<PX[I]+((Y-PY[I])*(PX[J]-PX[I])) Div (PY[J]-PY[I]) Then Inside:=Not Inside;
   J:=I;
  End;
 End;
 PointInPoly:=Inside;
End;

Function DistSeg(PXs,PYs,X1,Y1,X2,Y2:LongInt):LongInt;
Var DX,DY:Real;
    T,L2,QX,QY:Real;
Begin
 DX:=X2-X1;
 DY:=Y2-Y1;
 L2:=DX*DX+DY*DY;
 If L2=0 Then T:=0
  Else T:=((PXs-X1)*DX+(PYs-Y1)*DY)/L2;
 If T<0 Then T:=0;
 If T>1 Then T:=1;
 QX:=X1+T*DX-PXs;
 QY:=Y1+T*DY-PYs;
 DistSeg:=Round(Sqrt(QX*QX+QY*QY));
End;

{ Distance minimale du point (X,Y) au polygone courant }
Function PolyDist(X,Y:LongInt):LongInt;
Var I,J,Last,C,CS:Integer;
    D,Best:LongInt;
Begin
 Best:=MaxLongInt;
 If PN=1 Then Begin
  PolyDist:=Round(Sqrt(Sqr(X-PX[0])+Sqr(Y-PY[0])));
  Exit;
 End;
 For C:=0 To PCN-1 Do Begin
  CS:=PCS[C];
  Last:=PCE(C)-1;
  If PClosed Then Last:=PCE(C);
  For I:=CS To Last Do Begin
   J:=I+1;
   If J>PCE(C)Then J:=CS;
   D:=DistSeg(X,Y,PX[I],PY[I],PX[J],PY[J]);
   If D<Best Then Best:=D;
  End;
 End;
 PolyDist:=Best;
End;

{ ------------------------------------------------------------------ }
{ Remplissage et contours                                            }
{ ------------------------------------------------------------------ }

Const
 Bayer:Array[0..3,0..3] of Byte=((0,8,2,10),(12,4,14,6),(3,11,1,9),(15,7,13,5));

Var
 GFK,GPat:Byte;
 GC1,GC2:Integer;
 GMinX,GMaxX,GMinY,GMaxY:LongInt;
 GOffX,GOffY:Integer;
 GCX,GCY,GRad:LongInt;
 GImg:Integer;
 GAngle:Integer;
 GDirX,GDirY,GHalf:Double;
 GTW,GTH,GOX,GOY:LongInt;

{ Indice de palette (cube d'images) du point (IX,IY) de l'image P, tramage
  de Bayer d'apres la position ecran SX,SY ; -1 si le point est transparent }
Function ImgIndex(P:PImage;IX,IY,SX,SY:LongInt):Integer;
Var O,Bay,R,G,B,V:LongInt;
Begin
 ImgIndex:=-1;
 {$IFDEF FPC}
 O:=IY*P^.W+IX;
 If P^.Alpha and(P^.A^[O]<128)Then Exit;
 Bay:=Bayer[SX And 3,SY And 3];
 O:=O*3;
 V:=LongInt(P^.Pix^[O])*80 Div 255;
 R:=V Shr 4;
 If(V And 15)>Bay Then Inc(R);
 V:=LongInt(P^.Pix^[O+1])*80 Div 255;
 G:=V Shr 4;
 If(V And 15)>Bay Then Inc(G);
 V:=LongInt(P^.Pix^[O+2])*48 Div 255;
 B:=V Shr 4;
 If(V And 15)>Bay Then Inc(B);
 ImgIndex:=Integer(IMG_BASE+(R*6+G)*4+B);
 {$ELSE}
 O:=0; Bay:=0; R:=0; G:=0; B:=0; V:=IX+IY+SX+SY;
 {$ENDIF}
End;

Procedure DitherPixel(X,Y,Mix:Integer);
Begin
 If Bayer[X And 3,Y And 3]<Mix Then Begin
  If GC2<0 Then PutPixel(X,Y,HWMap[15]) Else PutPixel(X,Y,HWMap[GC2]);
 End
  Else PutPixel(X,Y,HWMap[GC1]);
End;

{ Degrade conique : 0 a l'angle 0, 16 a l'angle oppose (symetrique) }
Function ConicMix(DX,DY:LongInt):Integer;
Var A:Real;
Begin
 If(DX=0)and(DY=0)Then Begin
  ConicMix:=0;
  Exit;
 End;
 If DX=0 Then Begin
  If DY>0 Then A:=Pi/2 Else A:=-Pi/2;
 End
  Else Begin
   A:=ArcTan(DY/DX);
   If DX<0 Then Begin
    If DY>=0 Then A:=A+Pi Else A:=A-Pi;
   End;
  End;
 ConicMix:=Round(Abs(A)/Pi*16);
End;

Procedure FillSpan(XA,XB,Y:Integer);
Var X,Mix,Blk,E:Integer;
    D:LongInt;
Begin
 If XA<0 Then XA:=0;
 If XB>CanvasW-1 Then XB:=CanvasW-1;
 If XA>XB Then Exit;
 If((GFK=FK_GRADV)or(GFK=FK_GRADH))and(GAngle<>0)Then Begin
  For X:=XA To XB Do Begin
   Mix:=Trunc((((X-GCX)*GDirX+(Y-GCY)*GDirY)/(2*GHalf)+0.5)*17);
   If Mix<0 Then Mix:=0;
   If Mix>16 Then Mix:=16;
   DitherPixel(X,Y,Mix);
  End;
  Exit;
 End;
 Case GFK Of
  FK_SOLID:Begin
   SetCol(GC1);
   Line(XA,Y,XB,Y);
  End;
  FK_GRADV:Begin
   Mix:=((Y-GMinY)*17) Div (GMaxY-GMinY+1);
   If Mix<=0 Then Begin SetCol(GC1); Line(XA,Y,XB,Y); End
   Else If Mix>=16 Then Begin SetCol(GC2); Line(XA,Y,XB,Y); End
   Else For X:=XA To XB Do DitherPixel(X,Y,Mix);
  End;
  FK_GRADH:Begin
   D:=GMaxX-GMinX+1;
   For X:=XA To XB Do Begin
    Mix:=((X-GMinX)*17) Div D;
    DitherPixel(X,Y,Mix);
   End;
  End;
  FK_IMAGE:Begin
   If(GImg>=1)and(GImg<=ImgCount)and ImgPalOn Then Begin
    D:=Y-GOY;
    D:=((D Mod GTH)+GTH) Mod GTH;
    D:=D*Imgs[GImg]^.H Div GTH;
    For X:=XA To XB Do Begin
     E:=Integer((((X-GOX) Mod GTW)+GTW) Mod GTW);
     E:=Integer(LongInt(E)*Imgs[GImg]^.W Div GTW);
     Mix:=ImgIndex(Imgs[GImg],E,D,X,Y);
     If Mix>=0 Then PutPixel(X,Y,HWMap[Mix]);
    End;
   End
    Else Begin
     SetCol(GC1);
     Line(XA,Y,XB,Y);
    End;
  End;
  FK_RADIAL:Begin
   For X:=XA To XB Do Begin
    D:=Round(Sqrt(Sqr(X-GCX)+Sqr(Y-GCY)));
    Mix:=Integer((D*17) Div GRad);
    If Mix>16 Then Mix:=16;
    DitherPixel(X,Y,Mix);
   End;
  End;
  FK_CONIC:Begin
   For X:=XA To XB Do Begin
    Mix:=ConicMix(X-GCX,Y-GCY);
    DitherPixel(X,Y,Mix);
   End;
  End;
  FK_SQUARE:Begin
   For X:=XA To XB Do Begin
    D:=(Abs(X-GCX)*1000) Div Max(1,(GMaxX-GMinX) Div 2);
    E:=Integer((Abs(Y-GCY)*1000) Div Max(1,(GMaxY-GMinY) Div 2));
    If E>D Then D:=E;
    Mix:=Integer((D*17) Div 1000);
    If Mix>16 Then Mix:=16;
    DitherPixel(X,Y,Mix);
   End;
  End;
  FK_PATTERN:Begin
   If GC2>=0 Then Begin
    SetCol(GC2);
    Line(XA,Y,XB,Y);
   End;
   SetCol(GC1);
   Case GPat Of
    1:If Y Mod 4=0 Then Line(XA,Y,XB,Y);
    2:Begin
     X:=XA+((4-XA Mod 4) Mod 4);
     While X<=XB Do Begin PutPixel(X,Y,GetColor); Inc(X,4); End;
    End;
    3:Begin
     X:=XA;
     While X<=XB Do Begin
      If(X+Y) Mod 6=0 Then PutPixel(X,Y,GetColor);
      Inc(X);
     End;
    End;
    4:Begin
     X:=XA;
     While X<=XB Do Begin
      If((X-Y) Mod 6+6) Mod 6=0 Then PutPixel(X,Y,GetColor);
      Inc(X);
     End;
    End;
    5:Begin
     If Y Mod 6=0 Then Line(XA,Y,XB,Y)
      Else Begin
       X:=XA+((6-XA Mod 6) Mod 6);
       While X<=XB Do Begin PutPixel(X,Y,GetColor); Inc(X,6); End;
      End;
    End;
    6:If Y Mod 4=0 Then Begin
       X:=XA+((4-XA Mod 4) Mod 4);
       While X<=XB Do Begin PutPixel(X,Y,GetColor); Inc(X,4); End;
      End;
    7:Begin
     X:=XA;
     While X<=XB Do Begin
      Blk:=X Div 6;
      E:=Blk*6+5;
      If E>XB Then E:=XB;
      If Odd(Blk+Y Div 6)Then Line(X,Y,E,Y);
      X:=E+1;
     End;
    End;
    8:Begin
     X:=XA;
     While X<=XB Do Begin
      If Not Odd(X+Y)Then PutPixel(X,Y,GetColor);
      Inc(X);
     End;
    End;
   End;
  End;
 End;
End;

Procedure ScanFill(FK,Pat:Byte;C1,C2:Integer);
 { GOffX/GOffY : decalage du centre (degrade radial) }
Var Y,Y1,Y2,I,J,K,M,C:Integer;
    X:Array[0..511] of Integer;
    Ya,Yb,T:LongInt;
Begin
 If PN<3 Then Exit;
 GFK:=FK; GPat:=Pat; GC1:=C1; GC2:=C2;
 GMinX:=PX[0]; GMaxX:=PX[0]; GMinY:=PY[0]; GMaxY:=PY[0];
 For I:=1 To PN-1 Do Begin
  If PX[I]<GMinX Then GMinX:=PX[I];
  If PX[I]>GMaxX Then GMaxX:=PX[I];
  If PY[I]<GMinY Then GMinY:=PY[I];
  If PY[I]>GMaxY Then GMaxY:=PY[I];
 End;
 If GMaxX<0 Then Exit;
 If GMinX>CanvasW-1 Then Exit;
 GOX:=GMinX;
 GOY:=GMinY;
 GCX:=(GMinX+GMaxX) Div 2+((GMaxX-GMinX)*GOffX) Div 100;
 GDirX:=1; GDirY:=0;
 If GAngle<>0 Then Begin
  GDirX:=Cos((GAngle+Ord(FK=FK_GRADV)*(-90))*Pi/180);
  GDirY:=-Sin((GAngle+Ord(FK=FK_GRADV)*(-90))*Pi/180);
  GHalf:=(GMaxX-GMinX)/2*Abs(GDirX)+(GMaxY-GMinY)/2*Abs(GDirY)+0.5;
 End;
 GCY:=(GMinY+GMaxY) Div 2-((GMaxY-GMinY)*GOffY) Div 100;
 GRad:=Round(Sqrt(Sqr(GMaxX-GMinX)+Sqr(GMaxY-GMinY))*0.5)+1;
 Y1:=Integer(Max(GMinY,0));
 Y2:=Integer(Min(GMaxY,CanvasH-1));
 For Y:=Y1 To Y2 Do Begin
  M:=0;
  For C:=0 To PCN-1 Do Begin
   J:=PCE(C);
   For I:=PCS[C] To PCE(C) Do Begin
    Ya:=PY[J]; Yb:=PY[I];
    If((Y>=Ya)and(Y<Yb))or((Y>=Yb)and(Y<Ya))Then
     If M<512 Then Begin
      T:=PX[J]+((Y-Ya)*(PX[I]-PX[J])) Div (Yb-Ya);
      X[M]:=Integer(Clamp(T,-30000,30000));
      Inc(M);
     End;
    J:=I;
   End;
  End;
  For I:=1 To M-1 Do Begin
   K:=X[I];
   J:=I-1;
   While(J>=0)and(X[J]>K)Do Begin
    X[J+1]:=X[J];
    Dec(J);
   End;
   X[J+1]:=K;
  End;
  I:=0;
  While I+1<M Do Begin
   FillSpan(X[I],X[I+1],Y);
   Inc(I,2);
  End;
 End;
End;

Procedure ThickLine(X1,Y1,X2,Y2,W:Integer);
Var I,H:Integer;
Begin
 If W<=1 Then Line(X1,Y1,X2,Y2)
 Else Begin
  H:=W Div 2;
  If Abs(X2-X1)>=Abs(Y2-Y1)Then
   For I:=-H To W-H-1 Do Line(X1,Y1+I,X2,Y2+I)
  Else
   For I:=-H To W-H-1 Do Line(X1+I,Y1,X2+I,Y2);
 End;
End;

Procedure StrokePoly(Col:Integer;W:LongInt;Style:Byte);
Var I,J,Last,WP,C,CS:Integer;
Begin
 If PN<2 Then Exit;
 WP:=Integer(Clamp((W*Zoom+500) Div 1000,1,24));
 SetCol(Col);
 If Style=1 Then SetLineStyle(DottedLn,0,NormWidth)
  Else
 If Style=2 Then SetLineStyle(DashedLn,0,NormWidth)
  Else SetLineStyle(SolidLn,0,NormWidth);
 For C:=0 To PCN-1 Do Begin
  CS:=PCS[C];
  Last:=PCE(C)-1;
  If PClosed Then Last:=PCE(C);
  For I:=CS To Last Do Begin
   J:=I+1;
   If J>PCE(C)Then J:=CS;
   ThickLine(PX[I],PY[I],PX[J],PY[J],WP);
  End;
 End;
 SetLineStyle(SolidLn,0,NormWidth);
End;

Function DarkOf(C:Integer):Integer;
Begin
 If C<0 Then DarkOf:=8
 Else If C=15 Then DarkOf:=7
 Else If(C>=9)and(C<=14)Then DarkOf:=C-8
 Else If C>=16 Then DarkOf:=8
 Else If C=0 Then DarkOf:=8
 Else DarkOf:=0;
End;

Procedure DrawTextObj(O:PObj;OX,OY:LongInt;Col:Integer);
Var SX,SY,HS:LongInt;
    Sz:Integer;
    T:String;
    I:Integer;
    Pen:Double;
Begin
 If IsVec(O)Then Begin
  T:=Conv(O^.Txt);
  Pen:=0;
  For I:=1 To Length(T) Do Begin
   If MakeGlyph(O,T,I,Pen)Then Begin
    BuildPoly(TmpGlyph,OX,OY);
    ScanFill(FK_SOLID,0,Col,-1);
   End;
   Pen:=Pen+PenAfter(O,T,I);
  End;
  Exit;
 End;
 SX:=W2SX(O^.Pts^[0].X+OX);
 SY:=W2SY(O^.Pts^[0].Y+OY);
 HS:=(O^.TextSize*Zoom) Div 1000;
 Sz:=Integer((HS+4) Div 8);
 SetCol(Col);
 If Sz<1 Then Begin
  Line(CL(SX),CL(SY+HS Div 2),CL(SX+(Length(O^.Txt)*HS)),CL(SY+HS Div 2));
  Exit;
 End;
 If Sz>10 Then Sz:=10;
 SetTextStyle(DefaultFont,HorizDir,Sz);
 OutTextXY(CL(SX),CL(SY),Conv(O^.Txt));
 SetTextStyle(DefaultFont,HorizDir,1);
End;

{ Dessine un bitmap : echantillonnage au plus proche, tramage de Bayer }
Procedure DrawBitmapObj(O:PObj);
Var X1,Y1,X2,Y2,SX1,SY1,SX2,SY2,XA,XB,YA,YB,X,Y,IY,W:LongInt;
    Im:PImage;
    Idx:Integer;
    Col:Array[0..1023] of Integer;
Begin
 ObjBBox(O,X1,Y1,X2,Y2);
 SX1:=W2SX(X1); SY1:=W2SY(Y1);
 SX2:=W2SX(X2); SY2:=W2SY(Y2);
 If SX2<=SX1 Then SX2:=SX1+1;
 If SY2<=SY1 Then SY2:=SY1+1;
 If(O^.Img<1)or(O^.Img>ImgCount)or Not ImgPalOn or WireMode Then Begin
  BuildPoly(O,0,0);
  If Not WireMode Then ScanFill(FK_PATTERN,8,8,15);
  StrokePoly(8,1,0);
  Exit;
 End;
 Im:=Imgs[O^.Img];
 XA:=Max(SX1,0);
 XB:=Min(SX2,CanvasW-1);
 YA:=Max(SY1,0);
 YB:=Min(SY2,CanvasH-1);
 If(XA>XB)or(YA>YB)or(XB-XA>1023)Then Begin
  If XB-XA>1023 Then XB:=XA+1023 Else Exit;
 End;
 W:=SX2-SX1;
 For X:=XA To XB Do Col[X-XA]:=Integer((X-SX1)*Im^.W Div W);
 For Y:=YA To YB Do Begin
  IY:=(Y-SY1)*Im^.H Div (SY2-SY1);
  If IY>=Im^.H Then IY:=Im^.H-1;
  For X:=XA To XB Do Begin
   Idx:=ImgIndex(Im,Col[X-XA],IY,X,Y);
   If Idx>=0 Then PutPixel(X,Y,HWMap[Idx]);
  End;
 End;
End;

Procedure DrawObject(O:PObj);
Var I,K:Integer;
    TC:Integer;
Begin
 If WireMode Then Begin
  BuildPoly(O,0,0);
  SetCol(0);
  SetLineStyle(SolidLn,0,NormWidth);
  If O^.Kind=K_TEXT Then DrawTextObj(O,0,0,0);
  If PN>=2 Then Begin
   For K:=0 To PCN-1 Do Begin
    For I:=PCS[K] To PCE(K)-1 Do Line(PX[I],PY[I],PX[I+1],PY[I+1]);
    If PClosed Then Line(PX[PCE(K)],PY[PCE(K)],PX[PCS[K]],PY[PCS[K]]);
   End;
  End;
  Exit;
 End;
 If O^.Kind=K_BITMAP Then Begin
  DrawBitmapObj(O);
  Exit;
 End;
 If O^.Kind=K_TEXT Then Begin
  If O^.FillCol>=0 Then TC:=O^.FillCol Else TC:=O^.OutCol;
  If TC<0 Then TC:=0;
  If O^.Shadow Then DrawTextObj(O,SHADOW_OFF,SHADOW_OFF,8);
  If O^.Extrude Then
   For I:=EXT_STEPS DownTo 1 Do DrawTextObj(O,I*EXT_STEP Div 3,-I*EXT_STEP Div 3,DarkOf(TC));
  DrawTextObj(O,0,0,TC);
  Exit;
 End;
 If O^.Shadow Then Begin
  BuildPoly(O,SHADOW_OFF,SHADOW_OFF);
  If PClosed and(O^.FillKind<>FK_NONE)Then ScanFill(FK_SOLID,0,8,-1)
   Else StrokePoly(8,O^.OutW,0);
 End;
 If O^.Extrude Then
  For I:=EXT_STEPS DownTo 1 Do Begin
   BuildPoly(O,I*EXT_STEP,-I*EXT_STEP);
   If PClosed and(O^.FillKind<>FK_NONE)Then Begin
    ScanFill(FK_SOLID,0,DarkOf(O^.FillCol),-1);
    StrokePoly(0,1,0);
   End
    Else StrokePoly(DarkOf(O^.OutCol),O^.OutW,0);
  End;
 BuildPoly(O,0,0);
 If PClosed and(O^.FillKind<>FK_NONE)and(O^.FillCol>=0)Then
  Begin
   GOffX:=O^.GradX;
   GOffY:=O^.GradY;
   GImg:=O^.Img;
   GAngle:=O^.GradAng;
   GTW:=Max(2,(LongInt(O^.TileW)*Zoom) Div 1000);
   GTH:=Max(2,(LongInt(O^.TileH)*Zoom) Div 1000);
   ScanFill(O^.FillKind,O^.Pattern,O^.FillCol,O^.FillCol2);
  End;
 If O^.OutCol>=0 Then StrokePoly(O^.OutCol,O^.OutW,O^.LineStyle)
  Else
 If Not PClosed Then StrokePoly(0,1,0);
End;

Function HitObject(SX,SY:Integer):Integer;
Var I:LongInt;
    O:PObj;
Begin
 HitObject:=-1;
 For I:=ObjCount-1 DownTo 0 Do Begin
  O:=ObjAt(I);
  If Not ObjPickable(O)Then Continue;
  BuildPoly(O,0,0);
  If PN=0 Then Continue;
  If(O^.Kind=K_TEXT)Then Begin
   If PointInPoly(SX,SY)Then Begin HitObject:=I; Exit; End;
   Continue;
  End;
  If PClosed and(O^.FillKind<>FK_NONE)and(O^.FillCol>=0)and Not WireMode Then
   If PointInPoly(SX,SY)Then Begin HitObject:=I; Exit; End;
  If PolyDist(SX,SY)<=3+Integer(Min(3,(O^.OutW*Zoom) Div 2000))Then Begin
   HitObject:=I;
   Exit;
  End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Zone de dessin                                                     }
{ ------------------------------------------------------------------ }

Procedure BeginCanvas;
Begin
 SetViewPort(CanvasX,CanvasY,CanvasX+CanvasW-1,CanvasY+CanvasH-1,True);
End;

Procedure EndCanvas;
Begin
 SetViewPort(0,0,ScreenW-1,ScreenH-1,True);
End;

Procedure DrawGridPoints;
Var GX,GY,SX,SY,Step:LongInt;
Begin
 Step:=(GridSize*Zoom) Div 1000;
 If Step<5 Then Exit;
 SetCol(7);
 GX:=((OrgX Div GridSize)-1)*GridSize;
 While W2SX(GX)<CanvasW Do Begin
  SX:=W2SX(GX);
  GY:=((OrgY Div GridSize)-1)*GridSize;
  While W2SY(GY)<CanvasH Do Begin
   SY:=W2SY(GY);
   If(SX>=0)and(SY>=0)and(SX<CanvasW)and(SY<CanvasH)Then PutPixel(SX,SY,GetColor);
   Inc(GY,GridSize);
  End;
  Inc(GX,GridSize);
 End;
End;

Procedure DrawPage;
Var X1,Y1,X2,Y2:LongInt;
Begin
 X1:=CL(W2SX(0)); Y1:=CL(W2SY(0));
 X2:=CL(W2SX(PageW)); Y2:=CL(W2SY(PageH));
 Box(X1+4,Y1+4,X2+4,Y2+4,8);
 Box(X1,Y1,X2,Y2,15);
 SetCol(0);
 Rectangle(X1,Y1,X2,Y2);
End;

Procedure DrawHandleBox(X,Y:Integer);
Begin
 Box(X-3,Y-3,X+3,Y+3,15);
 SetCol(0);
 Rectangle(X-3,Y-3,X+3,Y+3);
 Box(X-1,Y-1,X+1,Y+1,0);
End;

Procedure HandlePos(H:Integer;X1,Y1,X2,Y2:Integer;Var HX,HY:Integer);
Begin
 Case H Of
  1:Begin HX:=X1; HY:=Y1; End;
  2:Begin HX:=(X1+X2) Div 2; HY:=Y1; End;
  3:Begin HX:=X2; HY:=Y1; End;
  4:Begin HX:=X2; HY:=(Y1+Y2) Div 2; End;
  5:Begin HX:=X2; HY:=Y2; End;
  6:Begin HX:=(X1+X2) Div 2; HY:=Y2; End;
  7:Begin HX:=X1; HY:=Y2; End;
 Else Begin HX:=X1; HY:=(Y1+Y2) Div 2; End;
 End;
End;

{ Boite englobante de la selection en coordonnees ecran (zone de dessin) }
Function SelScreenBox(Var X1,Y1,X2,Y2:Integer):Boolean;
Var A,B,C,D:LongInt;
Begin
 SelScreenBox:=False;
 If Not SelBBox(A,B,C,D)Then Exit;
 X1:=CL(W2SX(A))-3; Y1:=CL(W2SY(B))-3;
 X2:=CL(W2SX(C))+3; Y2:=CL(W2SY(D))+3;
 SelScreenBox:=True;
End;

Function HitHandle(SX,SY:Integer):Integer;
Var X1,Y1,X2,Y2,H,HX,HY:Integer;
Begin
 HitHandle:=0;
 If CurTool<>T_PICK Then Exit;
 If Not SelScreenBox(X1,Y1,X2,Y2)Then Exit;
 For H:=1 To 8 Do Begin
  HandlePos(H,X1,Y1,X2,Y2,HX,HY);
  If(Abs(SX-HX)<=5)and(Abs(SY-HY)<=5)Then Begin
   HitHandle:=H;
   Exit;
  End;
 End;
End;

Procedure DrawRotHandle(X,Y:Integer;Corner:Boolean);
Begin
 Box(X-4,Y-4,X+4,Y+4,15);
 SetCol(0);
 If Corner Then Begin
  Circle(X,Y,4);
  Box(X-1,Y-1,X+1,Y+1,0);
 End
  Else Begin
   Line(X-4,Y,X,Y-4); Line(X,Y-4,X+4,Y); Line(X+4,Y,X,Y+4); Line(X,Y+4,X-4,Y);
  End;
End;

{ Axe du degrade lineaire / centre du degrade radial de l'objet O }
Procedure DrawGradAxis(O:PObj);
Var X1,Y1,X2,Y2:LongInt;
    CX,CY,Dx,Dy,Hf,Th:Double;
Begin
 If Not(O^.FillKind in [FK_GRADV,FK_GRADH,FK_RADIAL,FK_CONIC,FK_SQUARE])Then Exit;
 ObjBBox(O,X1,Y1,X2,Y2);
 CX:=(W2SX(X1)+W2SX(X2))/2+(W2SX(X2)-W2SX(X1))*O^.GradX/100;
 CY:=(W2SY(Y1)+W2SY(Y2))/2-(W2SY(Y2)-W2SY(Y1))*O^.GradY/100;
 SetCol(0);
 If(O^.FillKind=FK_GRADV)or(O^.FillKind=FK_GRADH)Then Begin
  Th:=(O^.GradAng+Ord(O^.FillKind=FK_GRADV)*(-90))*Pi/180;
  Dx:=Cos(Th); Dy:=-Sin(Th);
  Hf:=(W2SX(X2)-W2SX(X1))/2*Abs(Dx)+(W2SY(Y2)-W2SY(Y1))/2*Abs(Dy);
  Line(CL(Round(CX-Dx*Hf)),CL(Round(CY-Dy*Hf)),CL(Round(CX+Dx*Hf)),CL(Round(CY+Dy*Hf)));
  Box(CL(Round(CX-Dx*Hf))-3,CL(Round(CY-Dy*Hf))-3,CL(Round(CX-Dx*Hf))+3,CL(Round(CY-Dy*Hf))+3,Integer(Max(0,O^.FillCol)));
  Rectangle(CL(Round(CX-Dx*Hf))-3,CL(Round(CY-Dy*Hf))-3,CL(Round(CX-Dx*Hf))+3,CL(Round(CY-Dy*Hf))+3);
  Box(CL(Round(CX+Dx*Hf))-3,CL(Round(CY+Dy*Hf))-3,CL(Round(CX+Dx*Hf))+3,CL(Round(CY+Dy*Hf))+3,Integer(Max(0,O^.FillCol2)));
  Rectangle(CL(Round(CX+Dx*Hf))-3,CL(Round(CY+Dy*Hf))-3,CL(Round(CX+Dx*Hf))+3,CL(Round(CY+Dy*Hf))+3);
 End
  Else Begin
   Circle(CL(Round(CX)),CL(Round(CY)),5);
   Box(CL(Round(CX))-2,CL(Round(CY))-2,CL(Round(CX))+2,CL(Round(CY))+2,Integer(Max(0,O^.FillCol)));
  End;
End;

Procedure DrawSelection;
Var X1,Y1,X2,Y2,H,HX,HY,K:Integer;
    I:LongInt;
    O:PObj;
    SX,SY,AX,AY:LongInt;
Begin
 If SelCount=0 Then Exit;
 If CurTool=T_SHAPE Then Begin
  For I:=0 To ObjCount-1 Do
   If ObjAt(I)^.Sel Then Begin
    O:=ObjAt(I);
    If O^.Kind=K_TEXT Then Continue;
    If O^.Kind=K_BEZIER Then Begin
     SetCol(8);
     K:=1;
     While K+2<O^.N Do Begin
      If O^.Pts^[K].X<>BRK Then Begin
       Line(CL(W2SX(O^.Pts^[K-1].X)),CL(W2SY(O^.Pts^[K-1].Y)),
            CL(W2SX(O^.Pts^[K].X)),CL(W2SY(O^.Pts^[K].Y)));
       Line(CL(W2SX(O^.Pts^[K+2].X)),CL(W2SY(O^.Pts^[K+2].Y)),
            CL(W2SX(O^.Pts^[K+1].X)),CL(W2SY(O^.Pts^[K+1].Y)));
      End;
      Inc(K,3);
     End;
    End;
    For K:=0 To O^.N-1 Do If O^.Pts^[K].X<>BRK Then Begin
     SX:=CL(W2SX(O^.Pts^[K].X));
     SY:=CL(W2SY(O^.Pts^[K].Y));
     If(O^.Kind=K_BEZIER)and(K Mod 3<>0)Then Begin
      SetCol(0);
      Circle(SX,SY,3);
     End
      Else
     Begin
      Box(SX-3,SY-3,SX+3,SY+3,15);
      SetCol(0);
      Rectangle(SX-3,SY-3,SX+3,SY+3);
     End;
    End;
   End;
  Exit;
 End;
 If Not SelScreenBox(X1,Y1,X2,Y2)Then Exit;
 SetCol(0);
 SetLineStyle(DashedLn,0,NormWidth);
 Rectangle(X1,Y1,X2,Y2);
 SetLineStyle(SolidLn,0,NormWidth);
 If CurTool=T_PICK Then
  For H:=1 To 8 Do Begin
   HandlePos(H,X1,Y1,X2,Y2,HX,HY);
   If RotMode Then DrawRotHandle(HX,HY,H In [1,3,5,7])
    Else DrawHandleBox(HX,HY);
  End;
 If RotMode and(CurTool=T_PICK)Then Begin
  SetCol(0);
  Line((X1+X2) Div 2-5,(Y1+Y2) Div 2,(X1+X2) Div 2+5,(Y1+Y2) Div 2);
  Line((X1+X2) Div 2,(Y1+Y2) Div 2-5,(X1+X2) Div 2,(Y1+Y2) Div 2+5);
 End;
 If CurTool=T_FILLI Then
  For I:=0 To ObjCount-1 Do
   If ObjAt(I)^.Sel Then DrawGradAxis(ObjAt(I));
 AX:=0; AY:=0;
End;

{ Reperes de dessin (lignes pointillees) }
Procedure DrawGuides;
Var I,S,K:Integer;
Begin
 If Not ShowGuides Then Exit;
 SetCol(9);
 For I:=0 To GuideN-1 Do Begin
  If GuideHor[I] Then Begin
   S:=Integer(W2SY(GuidePos[I]));
   If(S>=0)and(S<CanvasH)Then Begin
    K:=0;
    While K<CanvasW Do Begin
     Line(K,S,Min(K+5,CanvasW-1),S);
     Inc(K,9);
    End;
   End;
  End
   Else Begin
    S:=Integer(W2SX(GuidePos[I]));
    If(S>=0)and(S<CanvasW)Then Begin
     K:=0;
     While K<CanvasH Do Begin
      Line(S,K,S,Min(K+5,CanvasH-1));
      Inc(K,9);
     End;
    End;
   End;
 End;
End;

Procedure DrawCanvas;
Var I:LongInt;
Begin
 BeginCanvas;
 Box(0,0,CanvasW-1,CanvasH-1,CANVAS_BG);
 DrawPage;
 If ShowGrid Then DrawGridPoints;
 For I:=0 To ObjCount-1 Do If ObjShown(ObjAt(I))Then DrawObject(ObjAt(I));
 DrawGuides;
 DrawSelection;
 EndCanvas;
End;

{ ------------------------------------------------------------------ }
{ Commandes et menus                                                 }
{ ------------------------------------------------------------------ }

Const
 CM_NEW=1; CM_OPEN=2; CM_SAVE=3; CM_SAVEAS=4; CM_IMPORT=5; CM_EXPORTSVG=6;
 CM_INFO=7; CM_QUIT=8; CM_EXPORTCDR9=9;
 CM_UNDO=10; CM_REDO=11; CM_CUT=12; CM_COPY=13; CM_PASTE=14; CM_DUP=15;
 CM_DEL=16; CM_SELALL=17; CM_SELNONE=18; CM_SELNEXT=19;
 CM_ZIN=20; CM_ZOUT=21; CM_ZFIT=22; CM_Z100=23; CM_ZSEL=24; CM_WIRE=25;
 CM_GRID=26; CM_RULERS=27; CM_SNAP=28; CM_PREVIEW=29;
 CM_PAGE_A4=30; CM_PAGE_A5=31; CM_PAGE_A3=32; CM_PAGE_LET=33;
 CM_PORTRAIT=34; CM_LANDSCAPE=35; CM_GRIDSIZE=36;
 CM_FRONT=40; CM_BACK=41; CM_FWD=42; CM_BWD=43; CM_GROUP=44; CM_UNGROUP=45;
 CM_AL_L=46; CM_AL_C=47; CM_AL_R=48; CM_AL_T=49; CM_AL_M=50; CM_AL_B=51;
 CM_DISTH=52; CM_DISTV=53; CM_ROT90=54; CM_FLIPH=55; CM_FLIPV=56;
 CM_TOCURVE=57;
 CM_FILL_NONE=60; CM_FILL_SOLID=61; CM_FILL_GV=62; CM_FILL_GH=63;
 CM_FILL_RAD=58; CM_FILL_PAT=64; CM_OUT_NONE=65; CM_OUT_COLOR=66; CM_OUT_WIDTH=67;
 CM_OUT_STYLE=68; CM_SHADOW=69; CM_EXTRUDE=70;
 CM_TEXT_EDIT=80; CM_TEXT_BIG=81; CM_TEXT_SMALL=82;
 CM_SIDES=90; CM_RESETDEF=91; CM_STATS=92;
 CM_HELPKEYS=95; CM_ABOUT=96;
 CM_W1=100; CM_W2=101; CM_W3=102; CM_W4=103; CM_W5=104;
 CM_SIDES_UP=110; CM_SIDES_DN=111;
 CM_B_WELD=120; CM_B_INTER=121; CM_B_FMB=122; CM_B_BMF=123; CM_B_KNIFE=124;
 CM_COMBINE=125; CM_BREAK=126;
 CM_ROTATE=130; CM_SKEW=131; CM_SCALE=132; CM_WARP=133; CM_BLEND=134;
 CM_CONTOUR=135; CM_ROT_L=136; CM_ROT_R=137;
 CM_N_LINE=140; CM_N_CURVE=141; CM_N_SMOOTH=142; CM_N_SYM=143; CM_N_CUSP=144;
 CM_N_BREAK=145; CM_N_CLOSE=146;
 CM_FILL_CON=150; CM_FILL_SQ=151; CM_FILL_CMYK=152;
 CM_DIM_H=155; CM_DIM_V=156; CM_CONNECT=157;
 CM_LAYERS=160; CM_PAGE_NEXT=161; CM_PAGE_PREV=162; CM_PAGE_ADD=163;
 CM_PAGE_DEL=164; CM_PAGE_MASTER=165;
 CM_GUIDE_ADD=170; CM_GUIDE_CLEAR=171; CM_GUIDES=172; CM_GUIDE_SNAP=173;
 CM_EXPORTV=180; CM_FONT=185; CM_TXT_PATH=186; CM_TXT_REPL=181; CM_STY_SAVE=182; CM_STY_APPLY=183;
 CM_SEL_FILL=175; CM_SEL_OUT=176; CM_SEL_TYPE=177; CM_REPLACE=178;

 POPUP_IDX=10;
 ITEM_H=16; SEP_H=8;

Type
 TMenuItem=Record
  Cap:String[30];
  Short:String[10];
  Cmd:Integer;
 End;
 TMenu=Record
  Title:String[12];
  X,Y,W,N,TX:Integer;
  It:Array[0..31] of TMenuItem;
 End;

Var
 Menus:Array[0..POPUP_IDX] of TMenu;
 MenuIdx,MenuItemSel:Integer;
 NeedRedraw,Running:Boolean;

Procedure AddItem(M:Integer;Const Cap,Short:String;Cmd:Integer);
Begin
 With Menus[M] Do Begin
  It[N].Cap:=Cap;
  It[N].Short:=Short;
  It[N].Cmd:=Cmd;
  Inc(N);
 End;
End;

Procedure AddSep(M:Integer);
Begin
 AddItem(M,'','',0);
End;

Procedure SetMenuTitle(M:Integer;Const T:String);
Begin
 Menus[M].Title:=T;
 Menus[M].N:=0;
End;

Procedure FinishMenus;
Var I,J,W,A,B,X:Integer;
Begin
 X:=4;
 For I:=0 To POPUP_IDX Do Begin
  A:=0; B:=0;
  For J:=0 To Menus[I].N-1 Do Begin
   If TxtW(Menus[I].It[J].Cap)>A Then A:=TxtW(Menus[I].It[J].Cap);
   If TxtW(Menus[I].It[J].Short)>B Then B:=TxtW(Menus[I].It[J].Short);
  End;
  W:=A+B+44;
  If B=0 Then W:=A+34;
  Menus[I].W:=W;
  If I<POPUP_IDX Then Begin
   Menus[I].TX:=X;
   Menus[I].X:=X;
   If Menus[I].X+W>ScreenW-2 Then Menus[I].X:=ScreenW-2-W;
   Menus[I].Y:=MENUBAR_H;
   Inc(X,TxtW(Menus[I].Title)+14);
  End;
 End;
End;

Procedure InitMenus;
Var I:Integer;
Begin
 FillChar(Menus,SizeOf(Menus),0);
 SetMenuTitle(0,'Fichier');
 AddItem(0,'Nouveau','Ctrl+N',CM_NEW);
 AddItem(0,'Ouvrir...','Ctrl+O',CM_OPEN);
 AddItem(0,'Enregistrer','Ctrl+S',CM_SAVE);
 AddItem(0,'Enregistrer sous...','',CM_SAVEAS);
 AddSep(0);
 AddItem(0,'Importer...','',CM_IMPORT);
 AddItem(0,'Exporter en SVG...','',CM_EXPORTSVG);
 AddItem(0,'Exporter CorelDRAW 9...','',CM_EXPORTCDR9);
 AddItem(0,'Exporter PDF, EPS, DXF...','',CM_EXPORTV);
 AddSep(0);
 AddItem(0,'Informations...','',CM_INFO);
 AddSep(0);
 AddItem(0,'Quitter','Alt+X',CM_QUIT);

 SetMenuTitle(1,#144'dition');
 AddItem(1,'Annuler','Ctrl+Z',CM_UNDO);
 AddItem(1,'R'#130'tablir','Ctrl+Y',CM_REDO);
 AddSep(1);
 AddItem(1,'Couper','Ctrl+X',CM_CUT);
 AddItem(1,'Copier','Ctrl+C',CM_COPY);
 AddItem(1,'Coller','Ctrl+V',CM_PASTE);
 AddItem(1,'Dupliquer','Ctrl+D',CM_DUP);
 AddItem(1,'Supprimer','Suppr',CM_DEL);
 AddSep(1);
 AddItem(1,'Tout s'#130'lectionner','Ctrl+A',CM_SELALL);
 AddItem(1,'Objet suivant','Tab',CM_SELNEXT);
 AddItem(1,'D'#130's'#130'lectionner',#144'chap',CM_SELNONE);

 SetMenuTitle(2,'Vue');
 AddItem(2,'Zoom avant','+',CM_ZIN);
 AddItem(2,'Zoom arri'#138're','-',CM_ZOUT);
 AddItem(2,'Page enti'#138're','F4',CM_ZFIT);
 AddItem(2,'Zoom 100%','F3',CM_Z100);
 AddItem(2,'Zoom sur la s'#130'lection','F2',CM_ZSEL);
 AddSep(2);
 AddItem(2,'Filaments','',CM_WIRE);
 AddItem(2,'Grille','',CM_GRID);
 AddItem(2,'R'#138'gles','',CM_RULERS);
 AddItem(2,'Magn'#130'tisme de la grille','',CM_SNAP);
 AddSep(2);
 AddItem(2,'Aper'#135'u plein '#130'cran','F9',CM_PREVIEW);
 AddSep(2);
 AddItem(2,'Rep'#138'res visibles','',CM_GUIDES);
 AddItem(2,'Magn'#130'tisme des rep'#138'res','',CM_GUIDE_SNAP);
 AddItem(2,'Ajouter un rep'#138're...','',CM_GUIDE_ADD);
 AddItem(2,'Effacer les rep'#138'res','',CM_GUIDE_CLEAR);

 SetMenuTitle(3,'Page');
 AddItem(3,'Page A4','',CM_PAGE_A4);
 AddItem(3,'Page A5','',CM_PAGE_A5);
 AddItem(3,'Page A3','',CM_PAGE_A3);
 AddItem(3,'Page Lettre','',CM_PAGE_LET);
 AddSep(3);
 AddItem(3,'Orientation portrait','',CM_PORTRAIT);
 AddItem(3,'Orientation paysage','',CM_LANDSCAPE);
 AddSep(3);
 AddItem(3,'Pas de la grille...','',CM_GRIDSIZE);
 AddSep(3);
 AddItem(3,'Gestionnaire de calques...','',CM_LAYERS);
 AddSep(3);
 AddItem(3,'Page suivante','',CM_PAGE_NEXT);
 AddItem(3,'Page pr'#130'c'#130'dente','',CM_PAGE_PREV);
 AddItem(3,'Ins'#130'rer une page','',CM_PAGE_ADD);
 AddItem(3,'Supprimer la page','',CM_PAGE_DEL);
 AddItem(3,'Page ma'#140'tresse','',CM_PAGE_MASTER);

 SetMenuTitle(4,'Organiser');
 AddItem(4,'Premier plan','Ctrl+PgHaut',CM_FRONT);
 AddItem(4,'Arri'#138're-plan','Ctrl+PgBas',CM_BACK);
 AddItem(4,'Avancer d''un plan','PgHaut',CM_FWD);
 AddItem(4,'Reculer d''un plan','PgBas',CM_BWD);
 AddSep(4);
 AddItem(4,'Grouper','Ctrl+G',CM_GROUP);
 AddItem(4,'D'#130'grouper','Ctrl+U',CM_UNGROUP);
 AddSep(4);
 AddItem(4,'Aligner '#133' gauche','',CM_AL_L);
 AddItem(4,'Centrer horizontalement','',CM_AL_C);
 AddItem(4,'Aligner '#133' droite','',CM_AL_R);
 AddItem(4,'Aligner en haut','',CM_AL_T);
 AddItem(4,'Centrer verticalement','',CM_AL_M);
 AddItem(4,'Aligner en bas','',CM_AL_B);
 AddItem(4,'R'#130'partir horizontalement','',CM_DISTH);
 AddItem(4,'R'#130'partir verticalement','',CM_DISTV);
 AddSep(4);
 AddItem(4,'Rotation de 90'#248,'Ctrl+R',CM_ROT90);
 AddItem(4,'Miroir horizontal','',CM_FLIPH);
 AddItem(4,'Miroir vertical','',CM_FLIPV);
 AddSep(4);
 AddItem(4,'Convertir en courbes','Ctrl+Q',CM_TOCURVE);

 SetMenuTitle(5,'Effets');
 AddItem(5,'Remplissage uniforme...','',CM_FILL_SOLID);
 AddItem(5,'D'#130'grad'#130' vertical...','',CM_FILL_GV);
 AddItem(5,'D'#130'grad'#130' horizontal...','',CM_FILL_GH);
 AddItem(5,'D'#130'grad'#130' radial...','',CM_FILL_RAD);
 AddItem(5,'D'#130'grad'#130' conique...','',CM_FILL_CON);
 AddItem(5,'D'#130'grad'#130' carr'#130'...','',CM_FILL_SQ);
 AddItem(5,'Couleur CMJN...','',CM_FILL_CMYK);
 AddItem(5,'Motif...','',CM_FILL_PAT);
 AddItem(5,'Sans remplissage','',CM_FILL_NONE);
 AddSep(5);
 AddItem(5,'Couleur du contour...','',CM_OUT_COLOR);
 AddItem(5,'Sans contour','',CM_OUT_NONE);
 AddItem(5,#144'paisseur du contour...','',CM_OUT_WIDTH);
 AddItem(5,'Style du contour...','',CM_OUT_STYLE);
 AddSep(5);
 AddItem(5,'Ombre port'#130'e','',CM_SHADOW);
 AddItem(5,'Extrusion','',CM_EXTRUDE);

 SetMenuTitle(6,'Texte');
 AddItem(6,'Modifier le texte...','F8',CM_TEXT_EDIT);
 AddItem(6,'Police et style...','',CM_FONT);
 AddItem(6,'Texte sur un chemin','',CM_TXT_PATH);
 AddItem(6,'Agrandir','',CM_TEXT_BIG);
 AddItem(6,'R'#130'duire','',CM_TEXT_SMALL);

 SetMenuTitle(7,'Outils');
 AddItem(7,'Nombre de c'#147't'#130's...','',CM_SIDES);
 AddItem(7,'Styles par d'#130'faut','',CM_RESETDEF);
 AddItem(7,'Statistiques du dessin...','',CM_STATS);
 AddSep(7);
 AddItem(7,'Cote horizontale','',CM_DIM_H);
 AddItem(7,'Cote verticale','',CM_DIM_V);
 AddItem(7,'Connecteur','',CM_CONNECT);
 AddSep(7);
 AddItem(7,'S'#130'lectionner m'#136'me remplissage','',CM_SEL_FILL);
 AddItem(7,'S'#130'lectionner m'#136'me contour','',CM_SEL_OUT);
 AddItem(7,'S'#130'lectionner m'#136'me type','',CM_SEL_TYPE);
 AddItem(7,'Remplacer une couleur...','',CM_REPLACE);
 AddItem(7,'Remplacer le texte...','',CM_TXT_REPL);
 AddSep(7);
 AddItem(7,'Enregistrer un style...','',CM_STY_SAVE);
 AddItem(7,'Appliquer un style...','',CM_STY_APPLY);

 SetMenuTitle(8,'Formes');
 AddItem(8,'Souder','',CM_B_WELD);
 AddItem(8,'Intersection','',CM_B_INTER);
 AddItem(8,'Avant moins arri'#138're','',CM_B_FMB);
 AddItem(8,'Arri'#138're moins avant','',CM_B_BMF);
 AddItem(8,'Couteau (forme + ligne)','',CM_B_KNIFE);
 AddItem(8,'Combiner','',CM_COMBINE);
 AddItem(8,'S'#130'parer','',CM_BREAK);
 AddSep(8);
 AddItem(8,'Rotation...','[ ]',CM_ROTATE);
 AddItem(8,'Inclinaison...','',CM_SKEW);
 AddItem(8,#144'chelle / miroir...','',CM_SCALE);
 AddItem(8,'Perspective / enveloppe...','',CM_WARP);
 AddSep(8);
 AddItem(8,'M'#130'lange...','',CM_BLEND);
 AddItem(8,'Contour...','',CM_CONTOUR);
 AddSep(8);
 AddItem(8,'Noeud : segment en ligne','',CM_N_LINE);
 AddItem(8,'Noeud : segment en courbe','',CM_N_CURVE);
 AddItem(8,'Noeud lisse','',CM_N_SMOOTH);
 AddItem(8,'Noeud sym'#130'trique','',CM_N_SYM);
 AddItem(8,'Noeud anguleux','',CM_N_CUSP);
 AddItem(8,'Casser le chemin au noeud','',CM_N_BREAK);
 AddItem(8,'Fermer le chemin','',CM_N_CLOSE);

 SetMenuTitle(9,'Aide');
 AddItem(9,'Raccourcis clavier...','F1',CM_HELPKEYS);
 AddItem(9,'A propos de CorailDRAW...','',CM_ABOUT);

 SetMenuTitle(POPUP_IDX,'');
 FinishMenus;
 MenuIdx:=-1;
 MenuItemSel:=-1;
End;

Function FirstSel:PObj;
Var I:LongInt;
Begin
 FirstSel:=NIL;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then Begin
   FirstSel:=ObjAt(I);
   Exit;
  End;
End;

Function IsChecked(Cmd:Integer):Boolean;
Var O:PObj;
Begin
 IsChecked:=False;
 Case Cmd Of
  CM_WIRE:IsChecked:=WireMode;
  CM_GRID:IsChecked:=ShowGrid;
  CM_RULERS:IsChecked:=ShowRulers;
  CM_SNAP:IsChecked:=SnapGrid;
  CM_GUIDES:IsChecked:=ShowGuides;
  CM_GUIDE_SNAP:IsChecked:=SnapGuides;
  CM_PAGE_MASTER:IsChecked:=EditMaster;
  CM_SHADOW:Begin O:=FirstSel; IsChecked:=(O<>NIL)and O^.Shadow; End;
  CM_EXTRUDE:Begin O:=FirstSel; IsChecked:=(O<>NIL)and O^.Extrude; End;
 End;
End;

Function IsEnabled(Cmd:Integer):Boolean;
Var N:Integer;
Begin
 N:=SelCount;
 Case Cmd Of
  CM_UNDO:IsEnabled:=UndoCnt>0;
  CM_REDO:IsEnabled:=RedoCnt>0;
  CM_CUT,CM_COPY,CM_DUP,CM_DEL,CM_FRONT,CM_BACK,CM_FWD,CM_BWD,CM_ROT90,
  CM_FLIPH,CM_FLIPV,CM_TOCURVE,CM_FILL_SOLID,CM_FILL_GV,CM_FILL_GH,CM_FILL_RAD,CM_FILL_PAT,
  CM_FILL_NONE,CM_OUT_COLOR,CM_OUT_NONE,CM_OUT_WIDTH,CM_OUT_STYLE,CM_SHADOW,
  CM_EXTRUDE,CM_ZSEL,CM_TEXT_EDIT,CM_TEXT_BIG,CM_TEXT_SMALL:IsEnabled:=N>0;
  CM_GROUP,CM_AL_L,CM_AL_C,CM_AL_R,CM_AL_T,CM_AL_M,CM_AL_B:IsEnabled:=N>1;
  CM_DISTH,CM_DISTV:IsEnabled:=N>2;
  CM_UNGROUP:IsEnabled:=N>0;
  CM_PASTE:IsEnabled:=(ClipSnap<>NIL)and(ClipSnap^.N>0);
  CM_B_WELD,CM_B_INTER,CM_B_FMB,CM_B_BMF,CM_COMBINE,CM_BLEND,CM_CONNECT:IsEnabled:=N>1;
  CM_B_KNIFE:IsEnabled:=N=2;
  CM_BREAK,CM_ROTATE,CM_SKEW,CM_SCALE,CM_WARP,CM_CONTOUR,CM_ROT_L,CM_ROT_R,
  CM_DIM_H,CM_DIM_V,CM_SEL_FILL,CM_SEL_OUT,CM_SEL_TYPE,CM_N_CLOSE,CM_STY_SAVE,
  CM_FILL_CON,CM_FILL_SQ,CM_FILL_CMYK:IsEnabled:=N>0;
  CM_FONT:IsEnabled:=N>0;
  CM_TXT_PATH:IsEnabled:=N=2;
  CM_PAGE_PREV:IsEnabled:=CurPage>1;
  CM_PAGE_NEXT:IsEnabled:=CurPage<PageCnt;
  CM_PAGE_DEL:IsEnabled:=(PageCnt>1)and Not EditMaster;
  CM_PAGE_ADD:IsEnabled:=(PageCnt<PAGE_MAX)and Not EditMaster;
 Else IsEnabled:=True;
 End;
End;

{ ------------------------------------------------------------------ }
{ Barre d'icones, boite a outils, palette, regles, etat              }
{ ------------------------------------------------------------------ }

Const
 ICON_COUNT=20;
 TOOLBOX_Y0=66;
 TOOL_SIZE=18;

Var
 IconX:Array[0..ICON_COUNT-1] of Integer;
 IconCmd:Array[0..ICON_COUNT-1] of Integer;
 CurFillSwatch,CurOutSwatch:Integer;

Procedure InitIconBar;
Var I,X:Integer;
Const
 Cmds:Array[0..ICON_COUNT-1] of Integer=(CM_NEW,CM_OPEN,CM_SAVE,-1,CM_CUT,CM_COPY,
  CM_PASTE,-1,CM_UNDO,CM_REDO,-1,CM_ZIN,CM_ZOUT,CM_ZFIT,CM_WIRE,-1,CM_GROUP,
  CM_UNGROUP,CM_FRONT,CM_BACK);
Begin
 X:=4;
 For I:=0 To ICON_COUNT-1 Do Begin
  IconCmd[I]:=Cmds[I];
  IconX[I]:=X;
  If Cmds[I]=-1 Then Inc(X,8) Else Inc(X,22);
 End;
End;

Procedure DrawIconGlyph(Cmd,X,Y:Integer);
Begin
 SetLineStyle(SolidLn,0,NormWidth);
 Case Cmd Of
  CM_NEW:Begin
   Box(X+4,Y+2,X+13,Y+15,15);
   SetCol(0); Rectangle(X+4,Y+2,X+13,Y+15);
  End;
  CM_OPEN:Begin
   Box(X+2,Y+6,X+15,Y+14,14);
   SetCol(0); Rectangle(X+2,Y+6,X+15,Y+14);
   Box(X+2,Y+4,X+7,Y+6,14);
   Rectangle(X+2,Y+4,X+7,Y+6);
  End;
  CM_SAVE:Begin
   Box(X+2,Y+2,X+14,Y+14,1);
   Box(X+5,Y+2,X+11,Y+6,15);
   Box(X+5,Y+9,X+11,Y+14,7);
   SetCol(0); Rectangle(X+2,Y+2,X+14,Y+14);
  End;
  CM_CUT:Begin
   SetCol(0);
   Line(X+4,Y+2,X+11,Y+11);
   Line(X+12,Y+2,X+5,Y+11);
   Circle(X+4,Y+13,2);
   Circle(X+12,Y+13,2);
  End;
  CM_COPY:Begin
   Box(X+2,Y+2,X+9,Y+11,15);
   SetCol(0); Rectangle(X+2,Y+2,X+9,Y+11);
   Box(X+6,Y+6,X+13,Y+15,15);
   SetCol(0); Rectangle(X+6,Y+6,X+13,Y+15);
  End;
  CM_PASTE:Begin
   Box(X+2,Y+3,X+11,Y+14,6);
   Box(X+5,Y+1,X+8,Y+4,7);
   Box(X+7,Y+7,X+14,Y+15,15);
   SetCol(0); Rectangle(X+7,Y+7,X+14,Y+15);
  End;
  CM_UNDO:Begin
   SetCol(0);
   Arc(X+8,Y+9,0,180,5);
   Line(X+3,Y+9,X+3,Y+4);
   Line(X+3,Y+9,X+7,Y+9);
  End;
  CM_REDO:Begin
   SetCol(0);
   Arc(X+8,Y+9,0,180,5);
   Line(X+13,Y+9,X+13,Y+4);
   Line(X+13,Y+9,X+9,Y+9);
  End;
  CM_ZIN,CM_ZOUT:Begin
   SetCol(0);
   Circle(X+7,Y+7,5);
   Line(X+11,Y+11,X+15,Y+15);
   Line(X+4,Y+7,X+10,Y+7);
   If Cmd=CM_ZIN Then Line(X+7,Y+4,X+7,Y+10);
  End;
  CM_ZFIT:Begin
   SetCol(0);
   Rectangle(X+3,Y+2,X+13,Y+14);
   Box(X+4,Y+3,X+12,Y+13,15);
   SetCol(4);
   Rectangle(X+1,Y+1,X+15,Y+15);
  End;
  CM_WIRE:Begin
   SetCol(0);
   Rectangle(X+2,Y+3,X+14,Y+13);
   Circle(X+8,Y+8,4);
  End;
  CM_GROUP:Begin
   SetCol(0);
   Rectangle(X+1,Y+1,X+14,Y+14);
   Box(X+3,Y+3,X+8,Y+8,12);
   Rectangle(X+3,Y+3,X+8,Y+8);
   Box(X+7,Y+7,X+12,Y+12,9);
   Rectangle(X+7,Y+7,X+12,Y+12);
  End;
  CM_UNGROUP:Begin
   SetCol(0);
   Box(X+1,Y+1,X+7,Y+7,12);
   Rectangle(X+1,Y+1,X+7,Y+7);
   Box(X+9,Y+9,X+15,Y+15,9);
   Rectangle(X+9,Y+9,X+15,Y+15);
  End;
  CM_FRONT:Begin
   Box(X+2,Y+2,X+9,Y+9,9);
   Box(X+6,Y+6,X+13,Y+13,12);
   SetCol(0); Rectangle(X+2,Y+2,X+9,Y+9); Rectangle(X+6,Y+6,X+13,Y+13);
  End;
  CM_BACK:Begin
   Box(X+6,Y+6,X+13,Y+13,12);
   Box(X+2,Y+2,X+9,Y+9,9);
   SetCol(0); Rectangle(X+6,Y+6,X+13,Y+13); Rectangle(X+2,Y+2,X+9,Y+9);
  End;
 End;
End;

Procedure DrawToolGlyph(T,X,Y:Integer);
Var P:Array[0..4] of PointType;
    I:Integer;
    A:Real;
Begin
 SetCol(0);
 SetLineStyle(SolidLn,0,NormWidth);
 Case T Of
  T_PICK:Begin
   P[0].X:=X+5; P[0].Y:=Y+2;
   P[1].X:=X+5; P[1].Y:=Y+14;
   P[2].X:=X+8; P[2].Y:=Y+11;
   P[3].X:=X+12; P[3].Y:=Y+11;
   P[4].X:=X+5; P[4].Y:=Y+2;
   SetFillCol(0);
   FillPoly(5,P);
  End;
  T_SHAPE:Begin
   Arc(X+9,Y+13,30,150,9);
   SetCol(0);
   Rectangle(X+2,Y+9,X+5,Y+12);
   Box(X+13,Y+9,X+16,Y+12,0);
   Rectangle(X+9,Y+3,X+12,Y+6);
  End;
  T_ZOOM:Begin
   Circle(X+7,Y+7,5);
   Line(X+11,Y+11,X+15,Y+15);
   Line(X+7,Y+4,X+7,Y+10);
   Line(X+4,Y+7,X+10,Y+7);
  End;
  T_HAND:Begin
   Rectangle(X+5,Y+7,X+13,Y+14);
   Line(X+5,Y+7,X+5,Y+3);
   Line(X+7,Y+7,X+7,Y+2);
   Line(X+9,Y+7,X+9,Y+2);
   Line(X+11,Y+7,X+11,Y+3);
   Line(X+13,Y+9,X+16,Y+7);
  End;
  T_LINE:Line(X+3,Y+14,X+14,Y+3);
  T_POLYLINE:Begin
   Line(X+2,Y+13,X+6,Y+4);
   Line(X+6,Y+4,X+10,Y+12);
   Line(X+10,Y+12,X+15,Y+3);
  End;
  T_CURVE:Begin
   Arc(X+5,Y+9,270,360,5);
   Arc(X+13,Y+9,90,180,5);
   Line(X+5,Y+4,X+13,Y+14);
  End;
  T_RECT:Rectangle(X+3,Y+4,X+14,Y+13);
  T_ELLIPSE:Ellipse(X+9,Y+9,0,360,6,5);
  T_POLYGON:Begin
   Line(X+9,Y+2,X+15,Y+6);
   Line(X+15,Y+6,X+13,Y+14);
   Line(X+13,Y+14,X+5,Y+14);
   Line(X+5,Y+14,X+3,Y+6);
   Line(X+3,Y+6,X+9,Y+2);
  End;
  T_STAR:Begin
   For I:=0 To 4 Do Begin
    A:=-Pi/2+I*4*Pi/5;
    P[I].X:=X+9+Round(7*Cos(A));
    P[I].Y:=Y+9+Round(7*Sin(A));
   End;
   For I:=0 To 4 Do
    Line(P[I].X,P[I].Y,P[(I+1) Mod 5].X,P[(I+1) Mod 5].Y);
  End;
  T_TEXT:Begin
   TxtOut(X+5,Y+5,'A');
   TxtOut(X+6,Y+5,'A');
  End;
  T_BEZIER:Begin
   Line(X+3,Y+14,X+5,Y+8);  Line(X+5,Y+8,X+8,Y+5);  Line(X+8,Y+5,X+11,Y+5);
   Line(X+11,Y+5,X+14,Y+8); Line(X+14,Y+8,X+15,Y+14);
   Box(X+2,Y+13,X+5,Y+16,0);
   Box(X+13,Y+13,X+16,Y+16,0);
   Rectangle(X+7,Y+3,X+10,Y+6);
  End;
  T_FILLI:Begin
   For I:=0 To 11 Do Begin
    SetCol(Integer((I Div 3)*5));
    Line(X+3+I,Y+4,X+3+I,Y+13);
   End;
   SetCol(0);
   Rectangle(X+3,Y+4,X+14,Y+13);
   Line(X+3,Y+15,X+14,Y+15);
   Box(X+2,Y+14,X+4,Y+16,0);
   Box(X+13,Y+14,X+15,Y+16,0);
  End;
 End;
End;

Function ToolName(T:Integer):String;
Begin
 Case T Of
  T_PICK:ToolName:='Pointeur : s'#130'lection, d'#130'placement, redimensionnement';
  T_SHAPE:ToolName:='Forme : glisser les noeuds, double-clic = ajouter, Suppr = retirer';
  T_ZOOM:ToolName:='Zoom : clic = avant, clic droit = arri'#138're, glisser = zone';
  T_HAND:ToolName:='Main : glisser pour d'#130'placer la vue';
  T_LINE:ToolName:='Ligne : glisser';
  T_POLYLINE:ToolName:='Polyligne : clics, double-clic ou clic droit = fin';
  T_CURVE:ToolName:='Courbe : clics, double-clic ou clic droit = fin';
  T_RECT:ToolName:='Rectangle : glisser';
  T_ELLIPSE:ToolName:='Ellipse : glisser';
  T_POLYGON:ToolName:='Polygone : glisser (c'#147't'#130's dans la barre de propri'#130't'#130's)';
  T_STAR:ToolName:=#144'toile : glisser (pointes dans la barre de propri'#130't'#130's)';
  T_TEXT:ToolName:='Texte artistique : cliquer sur la page';
  T_BEZIER:ToolName:='B'#130'zier : clic = angle, glisser = noeud lisse, Entr'#130'e ou clic droit = fin';
  T_FILLI:ToolName:='D'#130'grad'#130' interactif : glisser sur l''objet (d'#130'but -> fin)';
 Else ToolName:='';
 End;
End;

{ Regles }
Procedure RulerStep(Var Major,Minor:LongInt);
Const Steps:Array[0..8] of Integer=(10,20,50,100,200,500,1000,2000,5000);
Var I:Integer;
Begin
 Major:=5000;
 For I:=0 To 8 Do
  If(LongInt(Steps[I])*Zoom) Div 1000>=44 Then Begin
   Major:=Steps[I];
   Break;
  End;
 Minor:=Major Div 5;
 If Minor<1 Then Minor:=1;
End;

Procedure DrawRulers;
Var Major,Minor,V,S:LongInt;
    VW,VH:LongInt;
Begin
 Box(CanvasX-RULER_SIZE,CanvasY-RULER_SIZE,CanvasX-1,CanvasY-1,UI_BG);
 If Not ShowRulers Then Begin
  Box(CanvasX,CanvasY-RULER_SIZE,CanvasX+CanvasW-1,CanvasY-1,UI_BG);
  Box(CanvasX-RULER_SIZE,CanvasY,CanvasX-1,CanvasY+CanvasH-1,UI_BG);
  Exit;
 End;
 RulerStep(Major,Minor);
 ViewWorld(VW,VH);
 { Regle horizontale }
 SetViewPort(CanvasX,CanvasY-RULER_SIZE,CanvasX+CanvasW-1,CanvasY-1,True);
 Box(0,0,CanvasW-1,RULER_SIZE-1,UI_BG);
 SetCol(0);
 V:=(OrgX Div Minor)*Minor;
 While V<=OrgX+VW Do Begin
  S:=W2SX(V);
  If V Mod Major=0 Then Begin
   Line(S,3,S,RULER_SIZE-1);
   TxtOut(S+2,2,IStr(V Div 10));
  End
   Else Line(S,8,S,RULER_SIZE-1);
  Inc(V,Minor);
 End;
 Line(0,RULER_SIZE-1,CanvasW-1,RULER_SIZE-1);
 { Regle verticale }
 SetViewPort(CanvasX-RULER_SIZE,CanvasY,CanvasX-1,CanvasY+CanvasH-1,True);
 Box(0,0,RULER_SIZE-1,CanvasH-1,UI_BG);
 SetCol(0);
 V:=(OrgY Div Minor)*Minor;
 While V<=OrgY+VH Do Begin
  S:=W2SY(V);
  If V Mod Major=0 Then Begin
   Line(3,S,RULER_SIZE-1,S);
   SetTextStyle(DefaultFont,VertDir,1);
   OutTextXY(2,S+2,IStr(V Div 10));
   SetTextStyle(DefaultFont,HorizDir,1);
  End
   Else Line(8,S,RULER_SIZE-1,S);
  Inc(V,Minor);
 End;
 Line(RULER_SIZE-1,0,RULER_SIZE-1,CanvasH-1);
 EndCanvas;
End;

{ Barres de defilement }
Procedure ScrollThumb(Horiz:Boolean;Var T1,T2,Track:Integer);
Var VW,VH,Range,View,Off,Len,Pos:LongInt;
Begin
 ViewWorld(VW,VH);
 If Horiz Then Begin
  Range:=PageW+3000; View:=VW; Off:=OrgX+1500; Track:=CanvasW-2;
 End
  Else
 Begin
  Range:=PageH+3000; View:=VH; Off:=OrgY+1500; Track:=CanvasH-2;
 End;
 Len:=(Track*View) Div Range;
 If Len<16 Then Len:=16;
 If Len>Track Then Len:=Track;
 If Range>View Then Pos:=((Track-Len)*Off) Div (Range-View) Else Pos:=0;
 Pos:=Clamp(Pos,0,Track-Len);
 T1:=Pos;
 T2:=Pos+Len;
End;

{ ------------------------------------------------------------------ }
{ Boites de dialogue                                                 }
{ ------------------------------------------------------------------ }

Var
 ChItems:Array[0..19] of String[36];
 TLines:Array[0..29] of String[100];
 TN:Integer;

Function GetKey(Var Ext:Boolean):Char;
Var C:Char;
Begin
 C:=ReadKey;
 Ext:=False;
 If C=#0 Then Begin
  Ext:=True;
  C:=ReadKey;
 End;
 GetKey:=C;
End;

Procedure WaitUp;
Begin
 Repeat
  PollMouse;
  Delay(5);
 Until MB=0;
 OldMB:=0;
End;

Function Pressed(Var Old:Integer):Boolean;
Begin
 Pressed:=((MB And 1)<>0)and((Old And 1)=0);
 Old:=MB;
End;

{ Illustration optionnelle en tete de TextBox (hauteur TBannerH, 0 = aucune) }
Var
 TBannerH:Integer;

{ Branche de corail : segment epais qui se divise en trois, de plus en plus fin }
Procedure CoralBranch(X,Y:Integer;A:Real;Len,Depth:Integer);
Var X2,Y2,C:Integer;
Begin
 X2:=X+Round(Cos(A)*Len);
 Y2:=Y+Round(Sin(A)*Len);
 Case Depth Of
  0:C:=17;
  1:C:=12;
  2,3:C:=27;
 Else C:=41;
 End;
 SetCol(C);
 If Depth>=3 Then SetLineStyle(SolidLn,0,ThickWidth);
 Line(X,Y,X2,Y2);
 SetLineStyle(SolidLn,0,NormWidth);
 If Depth>=2 Then Begin
  Line(X+1,Y,X2+1,Y2);
  Line(X-1,Y,X2-1,Y2);
 End;
 If Depth=0 Then Begin
  SetFillCol(44);
  SetCol(44);
  FillEllipse(X2,Y2,2,2);
 End
  Else
 Begin
  CoralBranch(X2,Y2,A-0.55,Len*3 Div 4,Depth-1);
  CoralBranch(X2,Y2,A+0.05,Len*4 Div 5,Depth-1);
  CoralBranch(X2,Y2,A+0.50,Len*3 Div 4,Depth-1);
 End;
End;

{ Un tableau de mer avec son corail et la palette du peintre }
Procedure DrawAboutBanner(X,Y,W:Integer);
Const
 PX:Array[0..6] of Integer=(-62,-42,-14,18,46,64,52);
 PY:Array[0..6] of Integer=(2,-24,-34,-30,-12,14,34);
 PC:Array[0..6] of Integer=(4,14,1,2,44,16,22);
Var FX,FY,FW,FH,I,CX,CY:Integer;
Begin
 { cadre du tableau }
 FX:=X+24; FY:=Y+30; FW:=290; FH:=106;
 Box(FX,FY,FX+FW,FY+FH,45);
 Box(FX+4,FY+4,FX+FW-4,FY+FH-4,19);
 { mer : trois bandes }
 Box(FX+8,FY+8,FX+FW-8,FY+38,42);
 Box(FX+8,FY+39,FX+FW-8,FY+68,21);
 Box(FX+8,FY+69,FX+FW-8,FY+FH-8,20);
 { fond sableux }
 SetFillCol(28);
 SetCol(28);
 FillEllipse(FX+FW Div 2,FY+FH-6,FW Div 2-8,10);
 Box(FX+8,FY+FH-8,FX+FW-8,FY+FH-8,20);
 { bulles }
 SetCol(11);
 Circle(FX+36,FY+30,3);
 Circle(FX+44,FY+48,2);
 Circle(FX+250,FY+26,3);
 Circle(FX+262,FY+46,2);
 Circle(FX+226,FY+60,2);
 { les coraux }
 CoralBranch(FX+FW Div 2,FY+FH-12,-1.5708,24,4);
 CoralBranch(FX+70,FY+FH-10,-1.80,13,3);
 CoralBranch(FX+222,FY+FH-10,-1.30,14,3);
 SetFillCol(43);
 SetCol(43);
 FillEllipse(FX+110,FY+FH-14,6,4);
 FillEllipse(FX+180,FY+FH-13,5,3);
 { palette du peintre }
 CX:=X+W-150;
 CY:=Y+84;
 SetFillCol(28);
 SetCol(45);
 FillEllipse(CX,CY,82,48);
 SetFillCol(UI_BG);
 FillEllipse(CX-34,CY+22,11,8);
 For I:=0 To 6 Do Begin
  SetFillCol(PC[I]);
  SetCol(0);
  FillEllipse(CX+PX[I],CY+PY[I],9,7);
 End;
 { pinceau pose en travers de la palette }
 SetCol(19);
 SetLineStyle(SolidLn,0,ThickWidth);
 Line(CX+20,CY+54,CX+96,CY+4);
 SetCol(37);
 Line(CX+8,CY+62,CX+22,CY+53);
 SetCol(44);
 Line(CX+96,CY+4,CX+108,CY-4);
 SetLineStyle(SolidLn,0,NormWidth);
End;

{ ---------------------------- Fichiers ----------------------------- }

Type
 TEntry=Record
  Name:String[40];
  IsDir:Boolean;
 End;

Var
 FEnt:Array[0..299] of TEntry;
 FN:Integer;
 LastFilter:Integer;

Function FltName(Const E:String):String;
Begin
 If E='.CD9' Then FltName:='CDR 9' Else FltName:=E;
End;

Var
 DragMode,HandleSel:Integer;
 DX0,DY0,DCX,DCY:Integer;
 PreviewOn:Boolean;
 PrevX,PrevY:Integer;
 Building:Boolean;
 BuildN:Integer;
 BuildPts:Array[0..299] of TPt;
 OBX1,OBY1,OBX2,OBY2:LongInt;
 LastClickT:LongInt;
 LastClickX,LastClickY:Integer;
 ScrollGrab:Integer;
 CursorTxt,LastCursorTxt:String;
 NodeUndone:Boolean;
 GuideDrag,GDX,GDY:Integer;


{ ------------------------------------------------------------------ }
{ OS2-Zero : boites de dialogue de Presentation Manager               }
{ ------------------------------------------------------------------ }
{ La version DOS dessinait elle-meme ses boites (cadre, boutons, champ
  de saisie, listes) et les gerait dans sa propre boucle. Ici ce sont de
  vraies fenetres de PM, modales (la fenetre principale est desactivee
  et les messages sont distribues par WinGetMsg) :
   - MsgBox et Ask3 : WinMessageBox (OK ; Oui, Non, Annuler) ;
   - InputBox : champ de saisie (WC_ENTRYFIELD), boutons OK et Annuler ;
   - ChoiceBox : liste de PM (WC_LISTBOX), double clic ou OK ;
   - ColorBox : les 48 couleurs de la palette (cliquer, OK), Aucune ;
   - TextBox : texte (et l'illustration du corail pour A propos) ;
   - FileDialog : nom (champ de saisie), liste des repertoires et des
     fichiers, liste des types de fichier, Ouvrir/Enregistrer, Annuler ;
   - gestionnaire de calques : liste des calques et boutons d'action. }

Const
 DK_INPUT=1; DK_LIST=2; DK_COLOR=3; DK_TEXT=4; DK_FILE=5; DK_LAYER=6;
 ID_POK=1; ID_PCANCEL=2; ID_PNONE=3; ID_PEF=20; ID_PLIST=21; ID_PTYPES=22; ID_PDIR=23;
 ID_LAY0=40;

Var
 PmLevel:Integer;
 PmEnd:Array[0..7] of Integer;
 DlgCl,DlgK,DlgH,DlgFr:Array[0..7] of LongInt;
 DlgClsDone:Boolean;
 { saisie }
 InP1,InP2,InVal:String;
 InEf:LongInt;
 { liste }
 LdLb,LdSel:LongInt;
 { couleurs }
 ColSel:Integer;
 ColNone:Boolean;
 { texte }
 TxL:Array[0..47] of String[90];
 TxCnt,TxBan:Integer;
 { fichiers }
 FdEf,FdLb,FdTy,FdDl:LongInt;
 FdDir,FdMsg:String;
 FdMode,FdFlt,FdNFlt,FdN:Integer;
 FdExt:Array[0..15] of String[6];
 FdItem:Array[0..399] of String[64];
 FdOk:Boolean;
 FdRes:String;
 { calques }
 LyLb:LongInt;

{ texte d'une ligne (Y depuis le haut) dans une zone de hauteur Hh }
Procedure PmText(Hps,Hh,X,Y:LongInt;S:String;Fg,Bg:LongInt);
Var Rc:Array[0..3] of LongInt;
Begin
 If S='' Then Exit;
 PutZ(LongInt(@TxtBuf),S);
 Rc[0]:=X; Rc[1]:=Hh-Y-16; Rc[2]:=X+Length(S)*8; Rc[3]:=Hh-Y;
 Dummy:=WinDrawText(Hps,Length(S),LongInt(@TxtBuf),LongInt(@Rc),Fg,Bg,0);
End;

Function PmLevelOf(H:LongInt):Integer;
Var L:Integer;
Begin
 PmLevelOf:=0;
 For L:=PmLevel DownTo 1 Do
  If DlgCl[L]=H Then Begin PmLevelOf:=L; Exit; End;
End;

Procedure PmDone(V:Integer);
Begin
 If PmLevel>0 Then PmEnd[PmLevel]:=V;
End;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt; Forward;

{ cadre de boite de dialogue (zone client W x H), centre sur l'ecran }
Function PmOpenBox(Kind:Integer;Title:String;W,H:LongInt;Var Cl:LongInt):LongInt;
Var Fl,Fr,Sw,Sh,X,Y:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 If Not DlgClsDone Then Begin
  DlgClsDone:=True;
  Dummy:=WinRegisterClass(Hab,OsZ('CDRWDLG'),LongInt(@DlgProc),0,0);
 End;
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
 Cl:=0;
 Fr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('CDRWDLG'),OsZ2(Title),0,0,0,LongInt(@Cl));
 If Fr<>0 Then Begin
  { niveau suivant : la procedure de la boite reconnait sa zone client }
  DlgCl[PmLevel+1]:=Cl; DlgK[PmLevel+1]:=Kind; DlgH[PmLevel+1]:=H; DlgFr[PmLevel+1]:=Fr;
  Rc[0]:=0; Rc[1]:=0; Rc[2]:=W; Rc[3]:=H;
  Dummy:=WinCalcFrameRect(Fr,LongInt(@Rc),0);
  W:=Rc[2]-Rc[0]; H:=Rc[3]-Rc[1];
  Sw:=WinQuerySysValue(HWND_DESKTOP,20); Sh:=WinQuerySysValue(HWND_DESKTOP,21);
  X:=(Sw-W) Div 2; Y:=(Sh-H) Div 2;
  If X<0 Then X:=0;
  If Y<0 Then Y:=0;
  Dummy:=WinSetWindowPos(Fr,HWND_TOP,X,Y,W,H,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,Fr);
 End;
 PmOpenBox:=Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] ;
  Ef : champ de saisie dont le texte est garde dans InVal }
Function PmModal(Fr,Focus,Ef:LongInt):Integer;
Var Lv:Integer;
Begin
 FlushScreen;
 Inc(PmLevel);
 Lv:=PmLevel;
 PmEnd[Lv]:=0;
 Dummy:=WinSetCapture(HWND_DESKTOP,0);
 EvMB:=0; MLatch:=0;
 If Frame<>0 Then Dummy:=WinEnableWindow(Frame,0);
 If Lv>1 Then Dummy:=WinEnableWindow(DlgFr[Lv-1],0);
 If Focus<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Focus);
 While PmEnd[Lv]=0 Do Begin
  If WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)=0 Then Begin
   CmdPush(-1);
   PmEnd[Lv]:=2;
  End
   Else Dummy:=WinDispatchMsg(Hab,LongInt(@Qmsg));
 End;
 PmModal:=PmEnd[Lv];
 If(Ef<>0)and(PmEnd[Lv]=1)Then InVal:=WinText(Ef);
 Dec(PmLevel);
 If(PmLevel=0)and(Frame<>0)Then Begin
  Dummy:=WinEnableWindow(Frame,1);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,Frame);
  If Canv<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
 End;
 If Lv>1 Then Begin
  Dummy:=WinEnableWindow(DlgFr[Lv-1],1);
  Dummy:=WinSetActiveWindow(HWND_DESKTOP,DlgFr[Lv-1]);
 End;
 Dummy:=WinDestroyWindow(Fr);
End;

Function PmButton(Cl:LongInt;Cap:String;X,Y,W,Id:LongInt;Def:Boolean):LongInt;
Var St:LongInt;
Begin
 St:=WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
 If Def Then St:=St Or BS_DEFAULT;
 PmButton:=WinCreateWindow(Cl,WC_BUTTON,OsZ(Cap),St,X,Y,W,26,Cl,HWND_TOP,Id,0,0);
End;

{ --- messages et questions --- }

Procedure MsgBox(Const Title,L1,L2:String);
Var S:String;
Begin
 S:=L1;
 If L2<>'' Then S:=S+#10+L2;
 PutZ(LongInt(@TxtBuf),S);
 Dummy:=WinMessageBox(HWND_DESKTOP,Frame,LongInt(@TxtBuf),OsZ(Title),0,
   MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
 If Canv<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
End;

{ Retourne 1 = Oui, 2 = Non, 0 = Annuler }
Function Ask3(Const Title,Msg:String;Three:Boolean):Integer;
Var R,Fl:LongInt;
Begin
 PutZ(LongInt(@TxtBuf),Msg);
 If Three Then Fl:=MB_YESNOCANCEL Else Fl:=MB_YESNO;
 R:=WinMessageBox(HWND_DESKTOP,Frame,LongInt(@TxtBuf),OsZ(Title),0,Fl Or MB_ICONQUESTION Or MB_MOVEABLE);
 If R=MBID_YES Then Ask3:=1 Else If R=MBID_NO Then Ask3:=2 Else Ask3:=0;
 If Canv<>0 Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
End;

{ --- saisie --- }

Function InputBox(Const Title,Prompt:String;Var S:String;MaxLen:Integer):Boolean;
Var Fr,Cl,W,H,K:LongInt;
Begin
 InP1:=Prompt; InP2:='';
 If Length(InP1)>56 Then Begin
  K:=56;
  While(K>1)and(InP1[K]<>' ')Do Dec(K);
  InP2:=Copy(InP1,K+1,255);
  InP1:=Copy(InP1,1,K);
 End;
 W:=480; H:=118;
 If InP2<>'' Then H:=H+16;
 Fr:=PmOpenBox(DK_INPUT,Title,W,H,Cl);
 If Fr=0 Then Begin InputBox:=False; Exit; End;
 InEf:=WinCreateWindow(Cl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12,44,W-24,20,Cl,HWND_TOP,ID_PEF,0,0);
 Dummy:=WinSendMsg(InEf,EM_SETTEXTLIMIT,MaxLen,0);
 Dummy:=WinSetWindowText(InEf,OsZ(S));
 Dummy:=WinSendMsg(InEf,EM_SETSEL,Length(S) Shl 16,0);
 Dummy:=PmButton(Cl,'OK',W-196,8,88,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-100,8,88,ID_PCANCEL,False);
 InVal:=S;
 If PmModal(Fr,InEf,InEf)=1 Then Begin
  S:=Copy(InVal,1,MaxLen);
  InputBox:=True;
 End
  Else InputBox:=False;
End;

{ --- choix dans une liste (ChItems[0..N-1]) ; -1 si annule --- }

Function ChoiceBox(Const Title:String;N,Sel:Integer):Integer;
Var Fr,Cl,W,H,I,Mx,Rows:LongInt;
Begin
 Mx:=Length(Title)+4;
 For I:=0 To N-1 Do If Length(ChItems[I])>Mx Then Mx:=Length(ChItems[I]);
 Rows:=N;
 If Rows<4 Then Rows:=4;
 If Rows>16 Then Rows:=16;
 W:=Mx*8+48;
 If W<320 Then W:=320;
 If W>600 Then W:=600;
 H:=Rows*16+4+60;
 Fr:=PmOpenBox(DK_LIST,Title,W,H,Cl);
 If Fr=0 Then Begin ChoiceBox:=-1; Exit; End;
 LdLb:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,10,46,W-20,Rows*16+4,Cl,HWND_TOP,ID_PLIST,0,0);
 Dummy:=PmButton(Cl,'OK',W-196,10,88,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-100,10,88,ID_PCANCEL,False);
 For I:=0 To N-1 Do Dummy:=WinSendMsg(LdLb,LM_INSERTITEM,-1,OsZ(ChItems[I]));
 If(Sel<0)or(Sel>=N)Then Sel:=0;
 Dummy:=WinSendMsg(LdLb,LM_SELECTITEM,Sel,1);
 If Sel>=Rows Then Dummy:=WinSendMsg(LdLb,LM_SETTOPINDEX,Sel-Rows+1,0);
 LdSel:=-1;
 If PmModal(Fr,LdLb,0)=1 Then ChoiceBox:=LdSel Else ChoiceBox:=-1;
End;

{ --- couleurs : -2 = annule, -1 = aucune --- }

Procedure ColPaint(Hps,Hh:LongInt);
Var I,CX,CY:Integer;
Begin
 TargetAux(8*28+4,6*28+4);
 Box(0,0,8*28+3,6*28+3,UI_BG);
 For I:=0 To PAL_COUNT-1 Do Begin
  CX:=2+(I Mod 8)*28;
  CY:=2+(I Div 8)*28;
  If I=ColSel Then Begin
   Box(CX-2,CY-2,CX+27,CY+27,0);
   Box(CX,CY,CX+25,CY+25,15);
  End;
  Box(CX+2,CY+2,CX+23,CY+23,I);
  SetCol(0);
  Rectangle(CX+2,CY+2,CX+23,CY+23);
 End;
 TargetMain;
 BlitAux(Hps,Hh,10,10,8*28+4,6*28+4,0,0);
End;

Function ColorBox(Const Title:String;AllowNone:Boolean):Integer;
Var Fr,Cl,W,H,R:LongInt;
Begin
 W:=8*28+24; H:=6*28+24+44;
 ColSel:=-3; ColNone:=False;
 Fr:=PmOpenBox(DK_COLOR,Title,W,H,Cl);
 If Fr=0 Then Begin ColorBox:=-2; Exit; End;
 If AllowNone Then Dummy:=PmButton(Cl,'Aucune',10,8,70,ID_PNONE,False);
 Dummy:=PmButton(Cl,'OK',W-166,8,74,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-88,8,78,ID_PCANCEL,False);
 R:=PmModal(Fr,Cl,0);
 If R<>1 Then ColorBox:=-2
  Else If ColNone Then ColorBox:=-1
  Else If ColSel<0 Then ColorBox:=-2
  Else ColorBox:=ColSel;
End;

{ --- texte (TLines[0..TN-1]) --- }

{ coupe les lignes trop longues (a un espace), avec un retrait de 2 }
Procedure TxWrap(Max:Integer);
Var I,K:Integer;
    S:String;
Begin
 TxCnt:=0;
 For I:=0 To TN-1 Do Begin
  S:=TLines[I];
  Repeat
   If Length(S)<=Max Then Begin
    If TxCnt<48 Then Begin TxL[TxCnt]:=S; Inc(TxCnt); End;
    S:='';
   End
    Else Begin
     K:=Max;
     While(K>1)and(S[K]<>' ')Do Dec(K);
     If K<=1 Then K:=Max;
     If TxCnt<48 Then Begin TxL[TxCnt]:=Copy(S,1,K); Inc(TxCnt); End;
     S:='  '+Copy(S,K+1,255);
    End;
  Until S='';
 End;
End;

Procedure TextBox(Const Title:String);
Var Fr,Cl,W,H,I,Mx:LongInt;
Begin
 TxWrap(72);
 Mx:=Length(Title)+6;
 For I:=0 To TxCnt-1 Do If Length(TxL[I])>Mx Then Mx:=Length(TxL[I]);
 W:=Mx*8+32;
 If W<360 Then W:=360;
 If TBannerH>0 Then W:=600;
 If W>600 Then W:=600;
 TxBan:=0;
 If TBannerH>0 Then TxBan:=146;
 H:=TxCnt*16+TxBan+60;
 Fr:=PmOpenBox(DK_TEXT,Title,W,H,Cl);
 If Fr=0 Then Exit;
 Dummy:=PmButton(Cl,'OK',(W-88) Div 2,10,88,ID_POK,True);
 PmModal(Fr,WinWindowFromID(Cl,ID_POK),0);
End;

{ --- fichiers --- }

Function FdUp(S:String):String;
Var I:Integer;
Begin
 For I:=1 To Length(S) Do S[I]:=UpCase(S[I]);
 FdUp:=S;
End;

Function FdExtOk(Const Nm:String):Boolean;
Var E,X:String;
Begin
 X:=FdExt[FdFlt];
 E:=FdUp(ExtOf(Nm));
 FdExtOk:=(X='*')or(E=X)or((X='.CD9')and(E='.CDR'))or((X='.CDR')and((E='.CDT')or(E='.CD_')))
          or((X='.TIF')and(E='.TIFF'))or((X='.JPG')and(E='.JPEG'))or((X='.EPS')and(E='.PS'));
End;

Procedure FdAdd(S:String);
Begin
 If FdN>399 Then Exit;
 FdItem[FdN]:=S;
 Inc(FdN);
 Dummy:=WinSendMsg(FdLb,LM_INSERTITEM,-1,OsZ(S));
End;

{ repertoires puis fichiers du type choisi, tries }
Procedure FdFill;
Var SR:SearchRec;
    N:String;
    Pass,I,J:Integer;
    T:String[64];
    Start:Integer;
Begin
 Dummy:=WinSendMsg(FdLb,LM_DELETEALL,0,0);
 FdN:=0;
 If Length(FdDir)>3 Then FdAdd('[..]');
 For Pass:=1 To 2 Do Begin
  Start:=FdN;
  FindFirst(FdDir+'*.*',AnyFile,SR);
  While DosError=0 Do Begin
   N:=SR.Name;
   If(N<>'.')and(N<>'..')Then Begin
    If Pass=1 Then Begin
     If(SR.Attr And Directory)<>0 Then If FdN<400 Then Begin FdItem[FdN]:='['+N+']'; Inc(FdN); End;
    End
     Else If((SR.Attr And(Directory Or VolumeID))=0)and FdExtOk(N)Then
      If FdN<400 Then Begin FdItem[FdN]:=N; Inc(FdN); End;
   End;
   FindNext(SR);
  End;
  { tri par ordre alphabetique }
  For I:=Start+1 To FdN-1 Do Begin
   T:=FdItem[I]; J:=I-1;
   While(J>=Start)and(FdUp(FdItem[J])>FdUp(T))Do Begin FdItem[J+1]:=FdItem[J]; Dec(J); End;
   FdItem[J+1]:=T;
  End;
 End;
 For I:=0 To FdN-1 Do Dummy:=WinSendMsg(FdLb,LM_INSERTITEM,-1,OsZ(FdItem[I]));
 Dummy:=WinSetWindowText(FdDl,OsZ(FdDir));
End;

Procedure FdEnter(D:String);
Var K:Integer;
Begin
 If D='..' Then Begin
  K:=Length(FdDir)-1;
  While(K>0)and(FdDir[K]<>'\')Do Dec(K);
  If K>0 Then FdDir:=Copy(FdDir,1,K);
 End
  Else FdDir:=FdDir+D+'\';
 FdFill;
End;

Function FdIsSave:Boolean;
Begin
 FdIsSave:=(FdMode=1)or(FdMode=3)or(FdMode=4)or(FdMode=6);
End;

{ choix du nom S : True si la boite est finie }
Function FdChoose(S:String):Boolean;
Var SR:SearchRec;
    E:String;
Begin
 FdChoose:=False;
 While(S<>'')and(S[1]=' ')Do Delete(S,1,1);
 While(S<>'')and(S[Length(S)]=' ')Do Delete(S,Length(S),1);
 If S='' Then Exit;
 If(S[1]='[')and(S[Length(S)]=']')Then Begin
  FdEnter(Copy(S,2,Length(S)-2));
  Exit;
 End;
 If(Length(S)=2)and(S[2]=':')Then S:=S+'\';
 If(Pos(':',S)=0)and(S[1]<>'\')Then S:=FdDir+S
  Else If S[1]='\' Then S:=Copy(FdDir,1,2)+S;
 If S[Length(S)]='\' Then Begin
  FdDir:=S;
  FdFill;
  Exit;
 End;
 FindFirst(S,Directory,SR);
 If(DosError=0)and((SR.Attr And Directory)<>0)Then Begin
  FdDir:=S+'\';
  FdFill;
  Exit;
 End;
 E:=ExtOf(S);
 If(E='')and(FdMode<>0)Then Begin
  If FdExt[FdFlt]='.CD9' Then S:=S+'.CDR'
   Else If FdExt[FdFlt]<>'*' Then S:=S+FdExt[FdFlt];
 End;
 If(E='')and(FdMode=0)and Not FileExists(S)and FileExists(S+FdExt[0])Then S:=S+FdExt[0];
 If FdIsSave Then Begin
  If FileExists(S)Then
   If Ask3('Remplacer','Le fichier existe d'#130'j'#133'. Le remplacer ?',False)<>1 Then Exit;
 End
  Else If Not FileExists(S)Then Begin
   FdMsg:='Fichier introuvable : '+BaseOf(S);
   If PmLevel>0 Then Dummy:=WinInvalidateRect(DlgCl[PmLevel],0,0);
   Exit;
  End;
 FdRes:=S;
 FdChoose:=True;
End;

{ Mode : 0 ouvrir, 1 enregistrer, 2 importer WPG, 3 exporter SVG,
  4 exporter CorelDRAW 9, 5 importer, 6 exporter PDF EPS DXF WMF BMP PNG }
Function FileDialog(Mode:Integer;Var Name:String):Boolean;
Var Fr,Cl,W,H,I:LongInt;
    S,Tl,Bt:String;
Begin
 FdMode:=Mode;
 Case Mode Of
  0:Begin FdExt[0]:='.CDR'; FdExt[1]:='.WPG'; FdExt[2]:='*'; FdNFlt:=3; End;
  1:Begin FdExt[0]:='.CDR'; FdExt[1]:='.SVG'; FdExt[2]:='.CD9'; FdNFlt:=3; End;
  2:Begin FdExt[0]:='.WPG'; FdNFlt:=1; End;
  4:Begin FdExt[0]:='.CDR'; FdNFlt:=1; End;
  5:Begin
   FdExt[0]:='.WPG'; FdExt[1]:='.DXF'; FdExt[2]:='.EPS'; FdExt[3]:='.PDF'; FdExt[4]:='.AI';
   FdExt[5]:='.WMF'; FdExt[6]:='.BMP'; FdExt[7]:='.PCX'; FdExt[8]:='.PNG'; FdExt[9]:='.GIF';
   FdExt[10]:='.TIF'; FdExt[11]:='.JPG'; FdExt[12]:='.EMF'; FdExt[13]:='*';
   FdNFlt:=14;
  End;
  6:Begin
   FdExt[0]:='.PDF'; FdExt[1]:='.EPS'; FdExt[2]:='.DXF'; FdExt[3]:='.WMF'; FdExt[4]:='.BMP'; FdExt[5]:='.PNG';
   FdNFlt:=6;
  End;
 Else Begin FdExt[0]:='.SVG'; FdNFlt:=1; End;
 End;
 Case Mode Of
  0:Begin Tl:='Ouvrir un dessin'; Bt:='Ouvrir'; End;
  1:Begin Tl:='Enregistrer le dessin sous'; Bt:='Enregistrer'; End;
  2:Begin Tl:='Importer un fichier WPG'; Bt:='Importer'; End;
  4:Begin Tl:='Exporter en CorelDRAW 9'; Bt:='Exporter'; End;
  5:Begin Tl:='Importer un fichier'; Bt:='Importer'; End;
  6:Begin Tl:='Exporter (PDF EPS DXF WMF BMP PNG)'; Bt:='Exporter'; End;
 Else Begin Tl:='Exporter en SVG'; Bt:='Exporter'; End;
 End;
 If FdDir='' Then Begin
  GetDir(0,FdDir);
  If(FdDir='')or(FdDir[Length(FdDir)]<>'\')Then FdDir:=FdDir+'\';
 End;
 FdFlt:=0; FdMsg:=''; FdRes:='';
 W:=520; H:=330;
 Fr:=PmOpenBox(DK_FILE,Tl,W,H,Cl);
 If Fr=0 Then Begin FileDialog:=False; Exit; End;
 FdEf:=WinCreateWindow(Cl,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   12,H-50,W-24,20,Cl,HWND_TOP,ID_PEF,0,0);
 Dummy:=WinSendMsg(FdEf,EM_SETTEXTLIMIT,250,0);
 FdDl:=WinCreateWindow(Cl,WC_STATIC,0,WS_VISIBLE Or SS_TEXT,110,H-76,W-120,16,Cl,HWND_TOP,ID_PDIR,0,0);
 FdLb:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,12,46,300,H-46-84,Cl,HWND_TOP,ID_PLIST,0,0);
 FdTy:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,324,H-84-8*16-4,W-336,8*16+4,Cl,HWND_TOP,ID_PTYPES,0,0);
 For I:=0 To FdNFlt-1 Do Begin
  If FdExt[I]='*' Then S:='Tous (*.*)'
   Else If FdExt[I]='.CD9' Then S:='CorelDRAW 9 (*.CDR)'
   Else S:='*'+FdExt[I];
  Dummy:=WinSendMsg(FdTy,LM_INSERTITEM,-1,OsZ(S));
 End;
 Dummy:=PmButton(Cl,Bt,W-216,10,100,ID_POK,True);
 Dummy:=PmButton(Cl,'Annuler',W-108,10,96,ID_PCANCEL,False);
 S:='';
 If(Mode=1)and(DocName<>'')Then S:=BaseOf(DocName);
 If(Mode=3)and(DocName<>'')Then S:=BaseOf(ForceExt(DocName,'.SVG'));
 If((Mode=4)or(Mode=6))and(DocName<>'')Then S:=BaseOf(DocName);
 FdFill;
 Dummy:=WinSendMsg(FdTy,LM_SELECTITEM,0,1);
 Dummy:=WinSetWindowText(FdEf,OsZ(S));
 Dummy:=WinSendMsg(FdEf,EM_SETSEL,Length(S) Shl 16,0);
 FdOk:=PmModal(Fr,FdEf,0)=1;
 If FdOk and(FdRes<>'')Then Begin
  Name:=FExpand(FdRes);
  LastFilter:=FdFlt;
  FileDialog:=True;
 End
  Else FileDialog:=False;
End;

{ --- gestionnaire de calques --- }

Procedure LyFill;
Var I:Integer;
    S:String;
Begin
 Dummy:=WinSendMsg(LyLb,LM_DELETEALL,0,0);
 For I:=1 To LAYER_N Do Begin
  S:=LayerName[I];
  While Length(S)<16 Do S:=S+' ';
  If I=ActLayer Then S:='* '+S Else S:='  '+S;
  If LayerVis[I] Then S:=S+'  V' Else S:=S+'  -';
  If LayerLock[I] Then S:=S+'L' Else S:=S+'-';
  If LayerPrn[I] Then S:=S+'P' Else S:=S+'-';
  Dummy:=WinSendMsg(LyLb,LM_INSERTITEM,-1,OsZ(S));
 End;
End;

Procedure LayerManager;
Const Caps:Array[0..5] of String[24]=('Rendre ~actif','A~fficher / masquer','~Verrouiller',
       '~Imprimable','~Renommer...','~Envoyer la s'#130'lection');
Var Fr,Cl,W,H,I:LongInt;
    P:PObj;
Begin
 W:=464; H:=6*30+60;
 Fr:=PmOpenBox(DK_LAYER,'Gestionnaire de calques',W,H,Cl);
 If Fr=0 Then Exit;
 LyLb:=WinCreateWindow(Cl,WC_LISTBOX,0,WS_VISIBLE Or WS_TABSTOP,10,H-10-6*16-4,250,6*16+4,Cl,HWND_TOP,ID_PLIST,0,0);
 For I:=0 To 5 Do Dummy:=PmButton(Cl,Caps[I],270,H-10-26-I*30,184,ID_LAY0+I,False);
 Dummy:=PmButton(Cl,'Fermer',W-100,10,90,ID_POK,True);
 LyFill;
 Dummy:=WinSendMsg(LyLb,LM_SELECTITEM,ActLayer-1,1);
 PmModal(Fr,LyLb,0);
 { un calque masque ou verrouille ne garde pas de selection }
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel and Not ObjPickable(P)Then P^.Sel:=False;
  P:=P^.Next;
 End;
End;

Procedure LayerAction(A:Integer);
Var L:Integer;
    Nm:String;
    P:PObj;
Begin
 L:=WinSendMsg(LyLb,LM_QUERYSELECTION,-1,0)+1;
 If(L<1)or(L>LAYER_N)Then Exit;
 Case A Of
  0:ActLayer:=L;
  1:LayerVis[L]:=Not LayerVis[L];
  2:LayerLock[L]:=Not LayerLock[L];
  3:LayerPrn[L]:=Not LayerPrn[L];
  4:Begin
   Nm:=LayerName[L];
   If InputBox('Calque','Nom du calque :',Nm,16)Then
    If Nm<>'' Then LayerName[L]:=Nm;
  End;
  5:If SelCount>0 Then Begin
   PushUndo;
   P:=ObjHead;
   While P<>NIL Do Begin
    If P^.Sel Then P^.Layer:=L;
    P:=P^.Next;
   End;
  End;
 End;
 LyFill;
 Dummy:=WinSendMsg(LyLb,LM_SELECTITEM,L-1,1);
 NeedRedraw:=True;
End;

{ --- procedure commune des boites --- }

Function DlgKey(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Fl,Vk:LongInt;
Begin
 Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
 DlgKey:=1;
 If((Fl And KC_KEYUP)=0)and((Fl And KC_VIRTUALKEY)<>0)and(Vk=VK_ESC)Then PmDone(2)
  Else DlgKey:=WinDefWindowProc(H,Msg,Mp1,Mp2);
End;

Function DlgProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,L,K,I,X,Y:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 DlgProc:=0;
 L:=PmLevelOf(H);
 If L=0 Then L:=PmLevel+1;
 K:=DlgK[L];
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
   Case K Of
    DK_INPUT:Begin
     PmText(Hps,Rc[3],12,8,InP1,CLR_BLACK,CLR_PALEGRAY);
     If InP2<>'' Then PmText(Hps,Rc[3],12,24,InP2,CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_COLOR:ColPaint(Hps,Rc[3]);
    DK_TEXT:Begin
     If TxBan>0 Then Begin
      TargetAux(Rc[2],TxBan);
      Box(0,0,Rc[2]-1,TxBan-1,UI_BG);
      DrawAboutBanner(-8,-14,Rc[2]+8);
      TargetMain;
      BlitAux(Hps,Rc[3],0,0,Rc[2],TxBan,0,0);
     End;
     For I:=0 To TxCnt-1 Do PmText(Hps,Rc[3],16,TxBan+8+I*16,TxL[I],CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_FILE:Begin
     PmText(Hps,Rc[3],12,8,'Nom du fichier :',CLR_BLACK,CLR_PALEGRAY);
     PmText(Hps,Rc[3],12,60,'R'#130'pertoire :',CLR_BLACK,CLR_PALEGRAY);
     PmText(Hps,Rc[3],324,60,'Type de fichier :',CLR_BLACK,CLR_PALEGRAY);
     If FdMsg<>'' Then PmText(Hps,Rc[3],12,Rc[3]-30,FdMsg,CLR_BLACK,CLR_PALEGRAY);
    End;
    DK_LAYER:Begin
     PmText(Hps,Rc[3],10,6*16+22,'* actif   V visible',CLR_BLACK,CLR_PALEGRAY);
     PmText(Hps,Rc[3],10,6*16+40,'L verrouill'#130'   P imprimable',CLR_BLACK,CLR_PALEGRAY);
    End;
   End;
   Dummy:=WinEndPaint(Hps);
  End;
  WM_BUTTON1DOWN,WM_BUTTON1DBLCLK:Begin
   If K=DK_COLOR Then Begin
    Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
    X:=S16(Lo16(Mp1))-12; Y:=Rc[3]-1-S16(Hi16(Mp1))-12;
    If(X>=0)and(Y>=0)and(X<8*28)and(Y<6*28)Then Begin
     I:=(Y Div 28)*8+(X Div 28);
     If I<PAL_COUNT Then Begin
      ColSel:=I;
      Dummy:=WinInvalidateRect(H,0,0);
      If Msg=WM_BUTTON1DBLCLK Then PmDone(1);
     End;
    End;
   End;
   DlgProc:=1;
  End;
  WM_CONTROL:Begin
   If(K=DK_LIST)and(Lo16(Mp1)=ID_PLIST)and(Hi16(Mp1)=LN_ENTER)Then Begin
    LdSel:=WinSendMsg(LdLb,LM_QUERYSELECTION,-1,0);
    If LdSel>=0 Then PmDone(1);
   End
    Else If(K=DK_FILE)and(Lo16(Mp1)=ID_PLIST)Then Begin
     I:=WinSendMsg(FdLb,LM_QUERYSELECTION,-1,0);
     If(I>=0)and(I<FdN)Then Begin
      If Hi16(Mp1)=LN_ENTER Then Begin
       If FdChoose(FdItem[I])Then PmDone(1);
      End
       Else If(Hi16(Mp1)=LN_SELECT)and(FdItem[I][1]<>'[')Then
        Dummy:=WinSetWindowText(FdEf,OsZ(FdItem[I]));
     End;
    End
    Else If(K=DK_FILE)and(Lo16(Mp1)=ID_PTYPES)and(Hi16(Mp1)=LN_SELECT)Then Begin
     I:=WinSendMsg(FdTy,LM_QUERYSELECTION,-1,0);
     If(I>=0)and(I<FdNFlt)and(I<>FdFlt)Then Begin
      FdFlt:=I;
      FdFill;
     End;
    End
    Else If(K=DK_LAYER)and(Lo16(Mp1)=ID_PLIST)and(Hi16(Mp1)=LN_ENTER)Then LayerAction(0);
  End;
  WM_COMMAND:Begin
   I:=Lo16(Mp1);
   If I=ID_PCANCEL Then PmDone(2)
    Else If I=ID_PNONE Then Begin ColNone:=True; PmDone(1); End
    Else If I=ID_POK Then Begin
     Case K Of
      DK_LIST:Begin
       LdSel:=WinSendMsg(LdLb,LM_QUERYSELECTION,-1,0);
       If LdSel>=0 Then PmDone(1);
      End;
      DK_FILE:If FdChoose(WinText(FdEf))Then PmDone(1);
     Else PmDone(1);
     End;
    End
    Else If(K=DK_LAYER)and(I>=ID_LAY0)and(I<=ID_LAY0+5)Then LayerAction(I-ID_LAY0);
  End;
  WM_CHAR:Begin
   If((Lo16(Mp1) And KC_KEYUP)=0)and((Lo16(Mp1) And KC_VIRTUALKEY)<>0)and
     ((Hi16(Mp2)=VK_ENTER)or(Hi16(Mp2)=VK_NEWLINE))Then Begin
    Case K Of
     DK_LIST:Begin
      LdSel:=WinSendMsg(LdLb,LM_QUERYSELECTION,-1,0);
      If LdSel>=0 Then PmDone(1);
     End;
     DK_FILE:Begin
      I:=WinQueryFocus(HWND_DESKTOP);
      If(I=FdLb)Then Begin
       I:=WinSendMsg(FdLb,LM_QUERYSELECTION,-1,0);
       If(I>=0)and(I<FdN)Then
        If FdChoose(FdItem[I])Then PmDone(1);
      End
       Else If FdChoose(WinText(FdEf))Then PmDone(1);
     End;
     DK_LAYER:LayerAction(0);
    Else PmDone(1);
    End;
    DlgProc:=1;
   End
    Else DlgProc:=DlgKey(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:PmDone(2);
 Else
  DlgProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;



{ ------------------------------------------------------------------ }
{ OS2-Zero : fenetre principale et controles de PM                    }
{ ------------------------------------------------------------------ }
{ Disposition de la zone client (de haut en bas) :
   - barre d'icones : boutons poussoirs de PM (WC_BUTTON) ; l'icone de
     chaque bouton est dessinee par les routines de la version DOS dans
     l'image auxiliaire, posee sur le bouton par une sous-classe (le
     bouton se dessine d'abord lui-meme : relief, enfonce, focus) ;
   - barre de proprietes : champs de saisie de PM (WC_ENTRYFIELD) pour
     X, Y, la largeur et la hauteur de la selection (en mm ; sans
     selection, la taille de la page), boutons d'epaisseur du contour,
     de remplissage, Ombre, Extrusion, et le nombre de cotes (ou la
     taille du texte) avec ses boutons - et + ; Entree applique un champ ;
   - a gauche, la boite a outils (14 boutons ; l'outil courant reste
     enfonce, BM_SETHILITE) ;
   - la zone de dessin (regles et page) et ses deux barres de
     defilement de PM (WC_SCROLLBAR) ;
   - la palette (clic : remplissage, clic droit : contour, X : aucune) ;
   - la barre d'etat (message, position du curseur, zoom, couleurs).
  La barre de menus est celle de PM, construite a partir des tables de
  menus de la version DOS ; coches et choix grises sont mis a jour a
  l'ouverture (WM_INITMENU). Le clic droit sur la page ouvre un menu
  contextuel de PM (WinPopupMenu). }

Const
 ID_ICON0=2000; ID_TOOL0=2100; ID_WID0=2200; ID_FILL0=2210; ID_SHADOW=2220; ID_EXTRUDE=2221;
 ID_SIDESDN=2222; ID_SIDESUP=2223; ID_EF0=2230;
 ID_HSCR=2300; ID_VSCR=2301; ID_CANV=2400; ID_PALW=2401;
 BK_TEXT=0; BK_ICON=1; BK_TOOL=2; BK_WIDTH=3; BK_FILL=4;
 MAXBTN=64;
 BAR_H=28; TOOLS_W=48; PALBAR_H=24; STATBAR_H=24; SCR_W=16;
 CMD_TOOL0=3000; CMD_EF0=3100; CMD_HLINE=3200; CMD_VLINE=3210; CMD_HPOS=4000; CMD_VPOS=6000;
 CMD_PALFILL=10000; CMD_PALOUT=20000;
 WVals:Array[0..4] of Integer=(1,2,5,10,20);

Var
 BtnN:Integer;
 BtnH,BtnId,BtnKind,BtnArg,BtnDis:Array[0..MAXBTN-1] of LongInt;
 EfH:Array[0..4] of LongInt;
 EfShown:Array[0..4] of String[20];
 CW,CH:LongInt;
 LastTitle,StatLine,StatCur,StatZoom:String;
 StatFill,StatOut:Integer;
 PopMenu:LongInt;
 MnStk,MnCnt:Array[0..7] of LongInt;
 MnDepth:LongInt;
 { etat de Graph mis de cote pendant le dessin d'une icone }
 SvBuf:PFbBuf;
 SvStride,SvRows,SvW,SvH,SvVOX,SvVOY,SvC1,SvC2,SvC3,SvC4:LongInt;
 SvColor,SvFillC,SvFillS,SvLineS,SvLineP,SvThick,SvWrite,SvDir:LongInt;
 SvMain:Boolean;

Procedure GxSave;
Begin
 SvBuf:=GBuf; SvStride:=GStride; SvRows:=GRows; SvW:=GW; SvH:=GHt; SvMain:=GMain;
 SvVOX:=VOX; SvVOY:=VOY; SvC1:=ClipX1; SvC2:=ClipY1; SvC3:=ClipX2; SvC4:=ClipY2;
 SvColor:=GColor; SvFillC:=GFillColor; SvFillS:=GFillStyle; SvLineS:=GLineStyle;
 SvLineP:=GLinePat; SvThick:=GThick; SvWrite:=GWrite; SvDir:=GTextDir;
 GWrite:=CopyPut;
End;

Procedure GxRestore;
Begin
 GBuf:=SvBuf; GStride:=SvStride; GRows:=SvRows; GW:=SvW; GHt:=SvH; GMain:=SvMain;
 VOX:=SvVOX; VOY:=SvVOY; ClipX1:=SvC1; ClipY1:=SvC2; ClipX2:=SvC3; ClipY2:=SvC4;
 GColor:=SvColor; GFillColor:=SvFillC; GFillStyle:=SvFillS; GLineStyle:=SvLineS;
 GLinePat:=SvLineP; GThick:=SvThick; GWrite:=SvWrite; GTextDir:=SvDir;
End;

{ --- boutons a icone --- }

Function BtnFind(H:LongInt):Integer;
Var I:Integer;
Begin
 BtnFind:=-1;
 For I:=0 To BtnN-1 Do If BtnH[I]=H Then Begin BtnFind:=I; Exit; End;
End;

Function BtnOfId(Id:LongInt):Integer;
Var I:Integer;
Begin
 BtnOfId:=-1;
 For I:=0 To BtnN-1 Do If BtnId[I]=Id Then Begin BtnOfId:=I; Exit; End;
End;

{ dessine l'icone du bouton I (18 x 18) dans l'image auxiliaire }
Procedure GlyphDraw(I:Integer);
Var J,K,H2:Integer;
Begin
 Box(0,0,19,19,UI_BG);
 SetLineStyle(SolidLn,0,NormWidth);
 Case BtnKind[I] Of
  BK_ICON:DrawIconGlyph(BtnArg[I],1,1);
  BK_TOOL:DrawToolGlyph(BtnArg[I],0,0);
  BK_WIDTH:Begin
   H2:=Min(WVals[BtnArg[I]],6) Div 2;
   SetFillCol(0);
   Bar(2,9-H2,15,9+H2);
  End;
  BK_FILL:Case BtnArg[I] Of
   0:Begin
    Box(3,3,14,14,15); SetCol(0); Rectangle(3,3,14,14);
    SetCol(4); Line(4,13,13,4);
   End;
   1:Begin Box(3,3,14,14,12); SetCol(0); Rectangle(3,3,14,14); End;
   2:Begin
    Box(3,3,14,6,1); Box(3,7,14,10,9); Box(3,11,14,14,11);
    SetCol(0); Rectangle(3,3,14,14);
   End;
   3:Begin
    Box(3,3,6,14,4); Box(7,3,10,14,12); Box(11,3,14,14,14);
    SetCol(0); Rectangle(3,3,14,14);
   End;
  End;
 End;
 { commande inactive : voile gris }
 If BtnDis[I]<>0 Then
  For K:=0 To 17 Do
   For J:=0 To 17 Do
    If Not Odd(K+J)Then PutPixel(K,J,HWMap[UI_BG]);
End;

Function BtnProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var I:Integer;
    Hps,Off:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 BtnProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
 If Msg<>WM_PAINT Then Exit;
 I:=BtnFind(H);
 If(I<0)or(BtnKind[I]=BK_TEXT)Then Exit;
 Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
 Off:=0;
 If WinSendMsg(H,$0122,0,0)<>0 Then Off:=1;
 GxSave;
 TargetAux(20,20);
 GlyphDraw(I);
 GxRestore;
 Hps:=WinGetPS(H);
 If Hps<>0 Then Begin
  BlitAux(Hps,Rc[3],(Rc[2]-18) Div 2+Off,(Rc[3]-18) Div 2+Off,18,18,0,0);
  Dummy:=WinReleasePS(Hps);
 End;
End;

Function MkButton(Id,Kind,Arg:LongInt;Cap:String):LongInt;
Var H:LongInt;
Begin
 H:=WinCreateWindow(Client,WC_BUTTON,OsZ(Cap),WS_VISIBLE Or BS_PUSHBUTTON,0,0,0,0,Client,HWND_TOP,Id,0,0);
 If BtnN<MAXBTN Then Begin
  BtnH[BtnN]:=H; BtnId[BtnN]:=Id; BtnKind[BtnN]:=Kind; BtnArg[BtnN]:=Arg; BtnDis[BtnN]:=0;
  Inc(BtnN);
 End;
 If Kind<>BK_TEXT Then Dummy:=WinSubclassWindow(H,LongInt(@BtnProc));
 MkButton:=H;
End;

{ placement d'un controle : (X, Y) depuis le coin haut-gauche de la zone client }
Procedure Place(H,X,Y,W,Ht:LongInt);
Begin
 If H<>0 Then Dummy:=WinSetWindowPos(H,0,X,CH-Y-Ht,W,Ht,SWP_SIZE Or SWP_MOVE);
End;

{ --- champs de saisie : Entree applique la valeur --- }

Function EfFind(H:LongInt):Integer;
Var I:Integer;
Begin
 EfFind:=-1;
 For I:=0 To 4 Do If EfH[I]=H Then Begin EfFind:=I; Exit; End;
End;

Function EfProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var I,Fl,Vk:LongInt;
Begin
 If Msg=WM_CHAR Then Begin
  Fl:=Lo16(Mp1); Vk:=Hi16(Mp2);
  If((Fl And KC_KEYUP)=0)and((Fl And KC_VIRTUALKEY)<>0)Then Begin
   I:=EfFind(H);
   If(Vk=VK_ENTER)or(Vk=VK_NEWLINE)Then Begin
    If I>=0 Then CmdPush(CMD_EF0+I);
    Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
    EfProc:=1;
    Exit;
   End;
   If Vk=VK_ESC Then Begin
    If I>=0 Then EfShown[I]:='?';
    NeedRedraw:=True;
    Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
    EfProc:=1;
    Exit;
   End;
  End;
 End;
 EfProc:=WinSysClassProc(H,Msg,Mp1,Mp2);
End;

Function MkField(I:Integer):LongInt;
Var H:LongInt;
Begin
 H:=WinCreateWindow(Client,WC_ENTRYFIELD,0,WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
   0,0,0,0,Client,HWND_TOP,ID_EF0+I,0,0);
 Dummy:=WinSendMsg(H,EM_SETTEXTLIMIT,10,0);
 Dummy:=WinSubclassWindow(H,LongInt(@EfProc));
 EfH[I]:=H;
 EfShown[I]:='?';
 MkField:=H;
End;

{ --- palette --- }

Function PalSwX(I:Integer):Integer;
Begin
 PalSwX:=24+I*12;
End;

Function PalProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,I,X,Y,C,W:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 PalProc:=0;
 Case Msg Of
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   W:=Rc[2];
   If W>AUX_W Then W:=AUX_W;
   GxSave;
   TargetAux(W,PALBAR_H);
   Box(0,0,W-1,PALBAR_H-1,UI_BG);
   SetCol(UI_HI); Line(0,0,W-1,0);
   { case "aucune couleur" }
   Box(6,6,17,17,15); SetCol(0); Rectangle(6,6,17,17);
   SetCol(4); Line(7,16,16,7); Line(7,7,16,16);
   For I:=0 To PAL_COUNT-1 Do
    If PalSwX(I)+10<W Then Begin
     Box(PalSwX(I),5,PalSwX(I)+10,18,I);
     SetCol(0);
     Rectangle(PalSwX(I),5,PalSwX(I)+10,18);
    End;
   GxRestore;
   BlitAux(Hps,Rc[3],0,0,W,PALBAR_H,0,0);
   If Rc[2]>W Then Begin
    Rc[0]:=W;
    Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
   End;
   Dummy:=WinEndPaint(Hps);
  End;
  WM_BUTTON1DOWN,WM_BUTTON2DOWN,WM_BUTTON1DBLCLK:Begin
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   X:=S16(Lo16(Mp1)); Y:=Rc[3]-1-S16(Hi16(Mp1));
   C:=-2;
   If(Y>=4)and(Y<=19)Then Begin
    If(X>=5)and(X<=18)Then C:=-1
     Else For I:=0 To PAL_COUNT-1 Do
      If(X>=PalSwX(I))and(X<=PalSwX(I)+10)Then C:=I;
   End;
   If C>-2 Then Begin
    If Msg=WM_BUTTON2DOWN Then CmdPush(CMD_PALOUT+C+1) Else CmdPush(CMD_PALFILL+C+1);
   End;
   PalProc:=1;
  End;
 Else
  PalProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ --- barre d'etat --- }

Procedure Sunken(Hps,X1,Y1,X2,Y2:LongInt);
Var Rc:Array[0..3] of LongInt;
Begin
 { Y compte depuis le haut de la zone client }
 Rc[0]:=X1; Rc[2]:=X2+1; Rc[1]:=CH-1-Y1; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
 Rc[0]:=X1; Rc[2]:=X1+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
 Rc[0]:=X1; Rc[2]:=X2+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y2;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
 Rc[0]:=X2; Rc[2]:=X2+1; Rc[1]:=CH-1-Y2; Rc[3]:=CH-Y1;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
End;

Procedure PaintStatus(Hps:LongInt);
Var Rc:Array[0..3] of LongInt;
    Y,X1,X2,N:LongInt;
    S:String;
Begin
 Y:=CH-STATBAR_H;
 Rc[0]:=0; Rc[1]:=0; Rc[2]:=CW; Rc[3]:=STATBAR_H;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
 X2:=CW-236;
 Sunken(Hps,2,Y+2,X2,CH-3);
 N:=(X2-10) Div 8;
 S:=StatLine;
 If Length(S)>N Then S:=Copy(S,1,N);
 PmText(Hps,CH,6,Y+4,S,CLR_BLACK,CLR_PALEGRAY);
 X1:=X2+4;
 Sunken(Hps,X1,Y+2,X1+128,CH-3);
 PmText(Hps,CH,X1+4,Y+4,Copy(StatCur,1,15),CLR_BLACK,CLR_PALEGRAY);
 X1:=X1+132;
 Sunken(Hps,X1,Y+2,X1+44,CH-3);
 PmText(Hps,CH,X1+4,Y+4,StatZoom,CLR_BLACK,CLR_PALEGRAY);
 X1:=X1+48;
 { couleurs courantes : remplissage (R) et contour (C) }
 GxSave;
 TargetAux(52,16);
 Box(0,0,51,15,UI_BG);
 SetCol(0);
 OutTextXY(0,4,'R');
 If StatFill>=0 Then Box(10,2,21,13,StatFill)
  Else Begin Box(10,2,21,13,15); SetCol(4); Line(10,13,21,2); End;
 SetCol(0); Rectangle(10,2,21,13);
 OutTextXY(28,4,'C');
 If StatOut>=0 Then Box(38,2,49,13,StatOut)
  Else Begin Box(38,2,49,13,15); SetCol(4); Line(38,13,49,2); End;
 SetCol(0); Rectangle(38,2,49,13);
 GxRestore;
 BlitAux(Hps,CH,X1,Y+4,52,16,0,0);
End;

Procedure UpdateStatus;
Var O:PObj;
    S:String;
    N:LongInt;
    Hps:LongInt;
Begin
 N:=SelCount;
 If StatusMsg<>'' Then S:=StatusMsg
  Else If N=0 Then S:=ToolName(CurTool)
  Else If N>1 Then S:=IStr(N)+' objets s'#130'lectionn'#130's'
  Else Begin
   O:=FirstSel;
   Case O^.Kind Of
    K_LINE:S:='Ligne';
    K_RECT:S:='Rectangle';
    K_BITMAP:S:='Bitmap';
    K_ELLIPSE:S:='Ellipse';
    K_POLY:S:='Polygone de '+IStr(O^.N)+' noeuds';
    K_POLYLINE:S:='Polyligne de '+IStr(O^.N)+' noeuds';
    K_BEZIER:S:='Courbe de '+IStr(O^.N)+' noeuds';
    K_TEXT:S:='Texte : '+O^.Txt;
   Else S:='Objet';
   End;
   S:=S+' s'#130'lectionn'#130;
  End;
 StatLine:=S;
 StatCur:=CursorTxt;
 StatZoom:=IStr((Zoom*100) Div 378)+'%';
 O:=FirstSel;
 If O<>NIL Then Begin StatFill:=O^.FillCol; StatOut:=O^.OutCol; End
  Else Begin StatFill:=DefFill; StatOut:=DefOut; End;
 If(Client=0)or(CH<=0)Then Exit;
 Hps:=WinGetPS(Client);
 If Hps<>0 Then Begin
  PaintStatus(Hps);
  Dummy:=WinReleasePS(Hps);
 End;
End;

{ --- zone client : fond, separateurs des barres, etiquettes, etat --- }

Procedure PaintClient(Hps:LongInt);
Var Rc:Array[0..3] of LongInt;
    Y:LongInt;
Begin
 Rc[0]:=0; Rc[1]:=STATBAR_H; Rc[2]:=CW; Rc[3]:=CH;
 Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
 For Y:=1 To 2 Do Begin
  Rc[0]:=0; Rc[2]:=CW; Rc[1]:=CH-Y*BAR_H; Rc[3]:=Rc[1]+1;
  Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_DARKGRAY);
  Rc[1]:=Rc[1]-1; Rc[3]:=Rc[1]+1;
  Dummy:=WinFillRect(Hps,LongInt(@Rc),CLR_WHITE);
 End;
 PmText(Hps,CH,4,BAR_H+6,'X',CLR_BLACK,CLR_PALEGRAY);
 PmText(Hps,CH,66,BAR_H+6,'Y',CLR_BLACK,CLR_PALEGRAY);
 PmText(Hps,CH,128,BAR_H+6,'L',CLR_BLACK,CLR_PALEGRAY);
 PmText(Hps,CH,190,BAR_H+6,'H',CLR_BLACK,CLR_PALEGRAY);
 PaintStatus(Hps);
End;

{ --- disposition --- }

Procedure Layout;
Var I,X,K,T,Top,Bot,Cw2,Ch2:LongInt;
Begin
 { barre d'icones }
 X:=4; K:=0;
 For I:=0 To ICON_COUNT-1 Do
  If IconCmd[I]=-1 Then Inc(X,8)
   Else Begin
    Place(BtnH[BtnOfId(ID_ICON0+I)],X,3,23,22);
    Inc(X,24);
   End;
 { barre de proprietes }
 For I:=0 To 3 Do Place(EfH[I],14+I*62,BAR_H+4,48,20);
 For I:=0 To 4 Do Place(BtnH[BtnOfId(ID_WID0+I)],254+I*21,BAR_H+3,21,22);
 For I:=0 To 3 Do Place(BtnH[BtnOfId(ID_FILL0+I)],364+I*21,BAR_H+3,21,22);
 Place(BtnH[BtnOfId(ID_SHADOW)],452,BAR_H+3,48,22);
 Place(BtnH[BtnOfId(ID_EXTRUDE)],502,BAR_H+3,44,22);
 Place(BtnH[BtnOfId(ID_SIDESDN)],552,BAR_H+3,18,22);
 Place(EfH[4],572,BAR_H+4,30,20);
 Place(BtnH[BtnOfId(ID_SIDESUP)],604,BAR_H+3,18,22);
 { boite a outils }
 Top:=2*BAR_H+2;
 For T:=0 To TOOL_COUNT-1 Do
  Place(BtnH[BtnOfId(ID_TOOL0+T)],2+(T Mod 2)*23,Top+(T Div 2)*23,22,22);
 { zone de dessin et barres de defilement }
 Bot:=CH-STATBAR_H-PALBAR_H;
 Cw2:=CW-TOOLS_W-SCR_W;
 Ch2:=Bot-Top-SCR_W;
 If Cw2<64 Then Cw2:=64;
 If Ch2<64 Then Ch2:=64;
 If Cw2>FbMaxW Then Cw2:=FbMaxW;
 If Ch2>FbMaxH Then Ch2:=FbMaxH;
 Place(Canv,TOOLS_W,Top,Cw2,Ch2);
 Place(VScr,TOOLS_W+Cw2,Top,SCR_W,Ch2);
 Place(HScr,TOOLS_W,Top+Ch2,Cw2,SCR_W);
 Place(PalWin,0,Bot,CW,PALBAR_H);
 FbW:=Cw2; FbH:=Ch2;
 ScreenW:=FbW; ScreenH:=FbH;
 CanvasX:=RULER_SIZE; CanvasY:=RULER_SIZE;
 CanvasW:=FbW-RULER_SIZE; CanvasH:=FbH-RULER_SIZE;
 PaletteY:=Bot;
 If GMain Then TargetMain;
 ClampView;
 For I:=0 To 4 Do EfShown[I]:='?';
 NeedRedraw:=True;
 InvalidateAll;
End;

Procedure CreateControls;
Var I:Integer;
Begin
 BtnN:=0;
 For I:=0 To ICON_COUNT-1 Do
  If IconCmd[I]<>-1 Then Dummy:=MkButton(ID_ICON0+I,BK_ICON,IconCmd[I],'');
 For I:=0 To 3 Do Dummy:=MkField(I);
 For I:=0 To 4 Do Dummy:=MkButton(ID_WID0+I,BK_WIDTH,I,'');
 For I:=0 To 3 Do Dummy:=MkButton(ID_FILL0+I,BK_FILL,I,'');
 Dummy:=MkButton(ID_SHADOW,BK_TEXT,0,'Ombre');
 Dummy:=MkButton(ID_EXTRUDE,BK_TEXT,0,'Extr.');
 Dummy:=MkButton(ID_SIDESDN,BK_TEXT,0,'-');
 Dummy:=MkField(4);
 Dummy:=MkButton(ID_SIDESUP,BK_TEXT,0,'+');
 For I:=0 To TOOL_COUNT-1 Do Dummy:=MkButton(ID_TOOL0+I,BK_TOOL,I,'');
 Canv:=WinCreateWindow(Client,OsZ('CDRWCANV'),0,WS_VISIBLE,0,0,0,0,Client,HWND_TOP,ID_CANV,0,0);
 HScr:=WinCreateWindow(Client,WC_SCROLLBAR,0,WS_VISIBLE Or SBS_HORZ,0,0,0,0,Client,HWND_TOP,ID_HSCR,0,0);
 VScr:=WinCreateWindow(Client,WC_SCROLLBAR,0,WS_VISIBLE Or SBS_VERT,0,0,0,0,Client,HWND_TOP,ID_VSCR,0,0);
 PalWin:=WinCreateWindow(Client,OsZ('CDRWPAL'),0,WS_VISIBLE,0,0,0,0,Client,HWND_TOP,ID_PALW,0,0);
End;

{ --- mise a jour des controles d'apres l'etat du dessin --- }

Procedure SetHilite(Id:LongInt;On:Boolean);
Var I:Integer;
    Cur:Boolean;
Begin
 I:=BtnOfId(Id);
 If I<0 Then Exit;
 Cur:=WinSendMsg(BtnH[I],$0122,0,0)<>0;
 If Cur<>On Then Dummy:=WinSendMsg(BtnH[I],BM_SETHILITE,Ord(On),0);
End;

Procedure SetEnabled(Id:LongInt;On:Boolean);
Var I:Integer;
Begin
 I:=BtnOfId(Id);
 If I<0 Then Exit;
 If(BtnDis[I]=0)=On Then Exit;
 BtnDis[I]:=Ord(Not On);
 Dummy:=WinEnableWindow(BtnH[I],Ord(On));
 Dummy:=WinInvalidateRect(BtnH[I],0,0);
End;

Procedure SetField(I:Integer;S:String);
Begin
 If EfH[I]=0 Then Exit;
 If WinQueryFocus(HWND_DESKTOP)=EfH[I] Then Exit;
 If EfShown[I]=S Then Exit;
 EfShown[I]:=S;
 Dummy:=WinSetWindowText(EfH[I],OsZ(S));
End;

Procedure RefreshControls;
Var I:Integer;
    O:PObj;
    WCur,X1,Y1,X2,Y2:LongInt;
    T1,T2,Tr:Integer;
    S:String;
    Sides:Boolean;
Begin
 If Client=0 Then Exit;
 For I:=0 To TOOL_COUNT-1 Do SetHilite(ID_TOOL0+I,I=CurTool);
 For I:=0 To ICON_COUNT-1 Do
  If IconCmd[I]<>-1 Then Begin
   SetEnabled(ID_ICON0+I,IsEnabled(IconCmd[I]));
   If IconCmd[I]=CM_WIRE Then SetHilite(ID_ICON0+I,WireMode);
  End;
 O:=FirstSel;
 If O<>NIL Then WCur:=O^.OutW Else WCur:=DefOutW;
 For I:=0 To 4 Do SetHilite(ID_WID0+I,WVals[I]=WCur);
 SetHilite(ID_SHADOW,IsChecked(CM_SHADOW));
 SetHilite(ID_EXTRUDE,IsChecked(CM_EXTRUDE));
 { X, Y, largeur, hauteur : la selection, sinon la page }
 If SelBBox(X1,Y1,X2,Y2)Then Begin
  SetField(0,MMStr(X1)); SetField(1,MMStr(Y1));
  SetField(2,MMStr(X2-X1)); SetField(3,MMStr(Y2-Y1));
 End
  Else Begin
   SetField(0,''); SetField(1,'');
   SetField(2,MMStr(PageW)); SetField(3,MMStr(PageH));
  End;
 Sides:=(CurTool=T_POLYGON)or(CurTool=T_STAR)or(CurTool=T_TEXT);
 SetEnabled(ID_SIDESDN,Sides);
 SetEnabled(ID_SIDESUP,Sides);
 If CurTool=T_TEXT Then S:=IStr(DefTextSize Div 10)
  Else If Sides Then S:=IStr(PolySides)
  Else S:='';
 SetField(4,S);
 { barres de defilement }
 If HScr<>0 Then Begin
  ScrollThumb(True,T1,T2,Tr);
  Dummy:=WinSendMsg(HScr,SBM_SETSCROLLBAR,T1,(LongInt(Max(0,Tr-(T2-T1))) Shl 16));
  Dummy:=WinSendMsg(HScr,SBM_SETTHUMBSIZE,LongInt(T2-T1) Or(LongInt(Tr) Shl 16),0);
  ScrollThumb(False,T1,T2,Tr);
  Dummy:=WinSendMsg(VScr,SBM_SETSCROLLBAR,T1,(LongInt(Max(0,Tr-(T2-T1))) Shl 16));
  Dummy:=WinSendMsg(VScr,SBM_SETTHUMBSIZE,LongInt(T2-T1) Or(LongInt(Tr) Shl 16),0);
 End;
 { titre }
 If DocName='' Then S:='CorailDRAW - (sans titre)' Else S:='CorailDRAW - '+BaseOf(DocName);
 If Modified Then S:=S+' *';
 If S<>LastTitle Then Begin
  LastTitle:=S;
  Dummy:=WinSetWindowText(Frame,OsZ(S));
 End;
 If PalDirty Then ApplyPalette;
 UpdateStatus;
End;

{ applique le champ I de la barre de proprietes (Entree) }
Procedure ApplyField(I:Integer);
Var S:String;
    R:Real;
    C,K:Integer;
    V,X1,Y1,X2,Y2,NX1,NY1,NX2,NY2:LongInt;
Begin
 S:=WinText(EfH[I]);
 For K:=1 To Length(S) Do If S[K]=',' Then S[K]:='.';
 While(S<>'')and(S[1]=' ')Do Delete(S,1,1);
 EfShown[I]:='?';
 NeedRedraw:=True;
 If S='' Then Exit;
 Val(S,R,C);
 If(C<>0)or(R>100000)or(R<-100000)Then Begin
  StatusMsg:='Valeur incorrecte : '+S;
  Exit;
 End;
 V:=Round(R*10);
 If I=4 Then Begin
  If CurTool=T_TEXT Then DefTextSize:=Clamp(V,20,1000)
   Else If(CurTool=T_POLYGON)or(CurTool=T_STAR)Then PolySides:=Clamp(Round(R),3,32);
  Exit;
 End;
 If SelBBox(X1,Y1,X2,Y2)Then Begin
  NX1:=X1; NY1:=Y1; NX2:=X2; NY2:=Y2;
  Case I Of
   0:Begin NX1:=V; NX2:=V+(X2-X1); End;
   1:Begin NY1:=V; NY2:=V+(Y2-Y1); End;
   2:If V>0 Then NX2:=X1+V;
   3:If V>0 Then NY2:=Y1+V;
  End;
  If(NX1=X1)and(NY1=Y1)and(NX2=X2)and(NY2=Y2)Then Exit;
  PushUndo;
  For K:=0 To ObjCount-1 Do
   If ObjAt(K)^.Sel Then Begin
    If(I>=2)Then Begin
     If X2-X1=0 Then ObjScale(ObjAt(K),X1,Y1,1,1,NY2-NY1,Max(1,Y2-Y1))
      Else If Y2-Y1=0 Then ObjScale(ObjAt(K),X1,Y1,NX2-NX1,X2-X1,1,1)
      Else ObjScale(ObjAt(K),X1,Y1,NX2-NX1,X2-X1,NY2-NY1,Y2-Y1);
    End;
    ObjMove(ObjAt(K),NX1-X1,NY1-Y1);
   End;
  Modified:=True;
 End
  Else Begin
   { sans selection : taille de la page (10 a 1000 mm) }
   If(I=2)and(V>=100)and(V<=10000)Then Begin PushUndo; PageW:=V; ZoomFit; End;
   If(I=3)and(V>=100)and(V<=10000)Then Begin PushUndo; PageH:=V; ZoomFit; End;
  End;
End;

{ --- menus de PM construits a partir des tables de la version DOS --- }

Procedure MnB(V:LongInt);
Begin
 MenuT[MenuLen]:=V And 255;
 Inc(MenuLen);
End;

Procedure MnW(V:LongInt);
Begin
 MnB(V And 255); MnB((V Shr 8) And 255);
End;

Procedure MnOpen;
Begin
 MnStk[MnDepth]:=MenuLen; MnCnt[MnDepth]:=0;
 Inc(MnDepth);
 MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose;
Var H:LongInt;
Begin
 Dec(MnDepth);
 H:=MnStk[MnDepth];
 MemWrW(LongInt(@MenuT)+H,MenuLen-H);
 MemWrW(LongInt(@MenuT)+H+4,MnCnt[MnDepth]);
End;

Procedure MnItem(Style,Attr,Id:LongInt;S:String);
Var K:LongInt;
Begin
 If MnDepth>0 Then Inc(MnCnt[MnDepth-1]);
 MnW(Style); MnW(Attr); MnW(Id);
 If(Style And MIS_SEPARATOR)=0 Then Begin
  For K:=1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

{ lettre soulignee (~) : la premiere lettre encore libre du menu }
Function Mnemo(S:String;Var Used:String):String;
Var I:Integer;
    C:Char;
Begin
 Mnemo:=S;
 { d'abord l'initiale d'un mot, puis n'importe quelle lettre }
 For I:=1 To Length(S) Do
  If(I=1)or(S[I-1]=' ')Then Begin
   C:=UpCase(S[I]);
   If(C>='A')and(C<='Z')and(Pos(C,Used)=0)Then Begin
    Used:=Used+C;
    Mnemo:=Copy(S,1,I-1)+'~'+Copy(S,I,255);
    Exit;
   End;
  End;
 For I:=1 To Length(S) Do Begin
  C:=UpCase(S[I]);
  If(C>='A')and(C<='Z')and(Pos(C,Used)=0)Then Begin
   Used:=Used+C;
   Mnemo:=Copy(S,1,I-1)+'~'+Copy(S,I,255);
   Exit;
  End;
 End;
End;

Procedure MenuItems(M:Integer;Attrs:Boolean);
Var J:Integer;
    A:LongInt;
    Used,S:String;
Begin
 Used:='';
 For J:=0 To Menus[M].N-1 Do
  If Menus[M].It[J].Cmd=0 Then MnItem(MIS_SEPARATOR,0,0,'')
   Else Begin
    S:=Mnemo(Menus[M].It[J].Cap,Used);
    If Menus[M].It[J].Short<>'' Then S:=S+#9+Menus[M].It[J].Short;
    A:=0;
    If Attrs Then Begin
     If IsChecked(Menus[M].It[J].Cmd)Then A:=A Or MIA_CHECKED;
     If Not IsEnabled(Menus[M].It[J].Cmd)Then A:=A Or MIA_DISABLED;
    End;
    MnItem(MIS_TEXT,A,Menus[M].It[J].Cmd,S);
   End;
End;

Procedure BuildMenuBar;
Const Titles:Array[0..9] of String[14]=('~Fichier',#144'~dition','~Vue','~Page','~Organiser',
       '~Effets','~Texte','O~utils','Fo~rmes','~Aide');
Var M:Integer;
Begin
 MenuLen:=0; MnDepth:=0;
 MnOpen;
 For M:=0 To 9 Do Begin
  MnItem(MIS_TEXT Or MIS_SUBMENU,0,1000+M,Titles[M]);
  MnOpen;
  MenuItems(M,False);
  MnClose;
 End;
 MnClose;
End;

{ coches et choix grises, a l'ouverture d'un menu }
Procedure UpdateMenuAttrs;
Var M,J:Integer;
    H,A,C:LongInt;
Begin
 H:=WinWindowFromID(Frame,FID_MENU);
 If H=0 Then Exit;
 For M:=0 To 9 Do
  For J:=0 To Menus[M].N-1 Do Begin
   C:=Menus[M].It[J].Cmd;
   If C>0 Then Begin
    A:=0;
    If IsChecked(C)Then A:=A Or MIA_CHECKED;
    If Not IsEnabled(C)Then A:=A Or MIA_DISABLED;
    Dummy:=WinSendMsg(H,MM_SETITEMATTR,C Or $10000,(MIA_CHECKED Or MIA_DISABLED) Or(A Shl 16));
   End;
  End;
End;

{ menu contextuel de PM (Menus[POPUP_IDX]) au point (SX, SY) de la zone de dessin }
Procedure ShowPopup(SX,SY:Integer);
Begin
 MenuLen:=0; MnDepth:=0;
 MnOpen;
 MenuItems(POPUP_IDX,True);
 MnClose;
 If PopMenu<>0 Then Dummy:=WinDestroyWindow(PopMenu);
 PopMenu:=WinCreateMenu(HWND_DESKTOP,LongInt(@MenuT));
 If PopMenu<>0 Then Dummy:=WinPopupMenu(Canv,Client,PopMenu,SX,FbH-1-SY,0,0);
End;

{ --- procedure de la zone client --- }

Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var Hps,Id,I,K,C:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 ClientProc:=0;
 Case Msg Of
  WM_SIZE:Begin
   Dummy:=WinQueryWindowRect(H,LongInt(@Rc));
   CW:=Rc[2]; CH:=Rc[3];
   If Canv<>0 Then Layout;
  End;
  WM_PAINT:Begin
   Hps:=WinBeginPaint(H,0,0);
   PaintClient(Hps);
   Dummy:=WinEndPaint(Hps);
  End;
  WM_COMMAND:Begin
   Id:=Lo16(Mp1);
   If(Id>=ID_ICON0)and(Id<ID_ICON0+ICON_COUNT)Then CmdPush(IconCmd[Id-ID_ICON0])
    Else If(Id>=ID_TOOL0)and(Id<ID_TOOL0+TOOL_COUNT)Then CmdPush(CMD_TOOL0+Id-ID_TOOL0)
    Else If(Id>=ID_WID0)and(Id<=ID_WID0+4)Then CmdPush(CM_W1+Id-ID_WID0)
    Else If Id=ID_FILL0 Then CmdPush(CM_FILL_NONE)
    Else If Id=ID_FILL0+1 Then CmdPush(CM_FILL_SOLID)
    Else If Id=ID_FILL0+2 Then CmdPush(CM_FILL_GV)
    Else If Id=ID_FILL0+3 Then CmdPush(CM_FILL_GH)
    Else If Id=ID_SHADOW Then CmdPush(CM_SHADOW)
    Else If Id=ID_EXTRUDE Then CmdPush(CM_EXTRUDE)
    Else If Id=ID_SIDESDN Then CmdPush(CM_SIDES_DN)
    Else If Id=ID_SIDESUP Then CmdPush(CM_SIDES_UP)
    Else If(Id>0)and(Id<1000)Then CmdPush(Id);
   If(Id>=ID_ICON0)and(Canv<>0)Then Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
  End;
  WM_HSCROLL,WM_VSCROLL:Begin
   C:=Hi16(Mp2); K:=S16(Lo16(Mp2));
   If Msg=WM_HSCROLL Then I:=CMD_HLINE Else I:=CMD_VLINE;
   Case C Of
    SB_LINEUP:CmdPush(I);
    SB_LINEDOWN:CmdPush(I+1);
    SB_PAGEUP:CmdPush(I+2);
    SB_PAGEDOWN:CmdPush(I+3);
    SB_SLIDERTRACK,SB_SLIDERPOSITION:Begin
     If K<0 Then K:=0;
     If K>1999 Then K:=1999;
     If Msg=WM_HSCROLL Then CmdPush(CMD_HPOS+K) Else CmdPush(CMD_VPOS+K);
    End;
   End;
  End;
  WM_INITMENU:UpdateMenuAttrs;
  WM_CHAR:Begin
   K:=KeyCode(Mp1,Mp2);
   If K>=0 Then Begin KeyPush(K); ClientProc:=1; End
    Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
  End;
  WM_CLOSE:CmdPush(CM_QUIT);
 Else
  ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;


{ ------------------------------------------------------------------ }
{ Edition                                                            }
{ ------------------------------------------------------------------ }

Var
 PasteN:Integer;
 StatsMsg:String;

Function CanFill(O:PObj):Boolean;
Begin
 CanFill:=(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)or(O^.Kind=K_POLY)or
          (O^.Kind=K_TEXT)or((O^.Kind=K_BEZIER)and O^.Closed);
End;

Procedure ApplyFillColor(C:Integer);
Var I:LongInt;
Begin
 If SelCount=0 Then Begin
  DefFill:=C;
  If C>=0 Then DefFillKind:=FK_SOLID;
  Exit;
 End;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then
   If CanFill(ObjAt(I))Then Begin
    If C<0 Then Begin
     If ObjAt(I)^.Kind=K_TEXT Then ObjAt(I)^.FillCol:=-1
      Else Begin ObjAt(I)^.FillKind:=FK_NONE; ObjAt(I)^.FillCol:=-1; End;
    End
     Else Begin
      ObjAt(I)^.FillCol:=C;
      If ObjAt(I)^.FillKind=FK_NONE Then ObjAt(I)^.FillKind:=FK_SOLID;
     End;
   End;
End;

Procedure ApplyOutColor(C:Integer);
Var I:LongInt;
Begin
 If SelCount=0 Then Begin
  DefOut:=C;
  Exit;
 End;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then ObjAt(I)^.OutCol:=C;
End;

Procedure ApplyOutWidth(W:LongInt);
Var I:LongInt;
Begin
 If SelCount=0 Then Begin
  DefOutW:=W;
  Exit;
 End;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then Begin
   ObjAt(I)^.OutW:=W;
   If ObjAt(I)^.OutCol<0 Then ObjAt(I)^.OutCol:=0;
  End;
End;

Procedure ApplyFillKind(FK:Byte;C1,C2:Integer);
Var I:LongInt;
Begin
 If SelCount=0 Then Begin
  DefFillKind:=FK;
  If C1>=0 Then DefFill:=C1;
  If C2>=0 Then DefFill2:=C2;
  Exit;
 End;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel and CanFill(ObjAt(I))and(ObjAt(I)^.Kind<>K_TEXT)Then Begin
   ObjAt(I)^.FillKind:=FK;
   If FK=FK_NONE Then ObjAt(I)^.FillCol:=-1
    Else Begin
     If C1>=0 Then ObjAt(I)^.FillCol:=C1;
     If ObjAt(I)^.FillCol<0 Then ObjAt(I)^.FillCol:=15;
     ObjAt(I)^.FillCol2:=C2;
    End;
  End;
End;

Procedure ClipCopy;
Begin
 If SelCount=0 Then Exit;
 FreeSnap(ClipSnap);
 ClipSnap:=TakeSnap(True);
 PasteN:=0;
End;

Procedure AddClones(S:PSnap;DX,DY:LongInt);
Var Base,MaxG:Integer;
    O,P:PObj;
Begin
 DeselectAll;
 Base:=GroupSeq;
 MaxG:=0;
 P:=S^.Head;
 While P<>NIL Do Begin
  O:=CloneObj(P);
  ObjMove(O,DX,DY);
  If O^.Group<>0 Then Begin
   If O^.Group>MaxG Then MaxG:=O^.Group;
   O^.Group:=Base+O^.Group;
  End;
  O^.Sel:=True;
  AddObj(O);
  P:=P^.Next;
 End;
 GroupSeq:=Base+MaxG;
End;

Procedure ClipPaste;
Begin
 If(ClipSnap=NIL)or(ClipSnap^.N=0)Then Exit;
 PushUndo;
 Inc(PasteN);
 AddClones(ClipSnap,150*PasteN,150*PasteN);
End;

Procedure Duplicate;
Var S:PSnap;
Begin
 If SelCount=0 Then Exit;
 PushUndo;
 S:=TakeSnap(True);
 AddClones(S,200,200);
 FreeSnap(S);
End;

Procedure SelectNext;
Var I,F,K,J:LongInt;
Begin
 If ObjCount=0 Then Exit;
 F:=-1;
 For I:=0 To ObjCount-1 Do If ObjAt(I)^.Sel Then F:=I;
 DeselectAll;
 For K:=1 To ObjCount Do Begin
  J:=(F+K+ObjCount) Mod ObjCount;
  If ObjPickable(ObjAt(J))Then Begin
   SelectIndex(J);
   Exit;
  End;
 End;
End;

Procedure SetPage(W,H:LongInt);
Begin
 PushUndo;
 If PageW>PageH Then Begin PageW:=H; PageH:=W; End
  Else Begin PageW:=W; PageH:=H; End;
 If PageW<PageH Then Begin End;
 ZoomFit;
End;

Procedure SetOrientation(Land:Boolean);
Var T:LongInt;
Begin
 If Land=(PageW>PageH)Then Exit;
 PushUndo;
 T:=PageW; PageW:=PageH; PageH:=T;
 ZoomFit;
End;

Procedure EditText;
Var I:LongInt;
    S:String;
Begin
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel and(ObjAt(I)^.Kind=K_TEXT)Then Begin
   S:=ObjAt(I)^.Txt;
   If InputBox('Modifier le texte','Texte :',S,60)Then Begin
    PushUndo;
    ObjAt(I)^.Txt:=S;
   End;
   Exit;
  End;
 StatusMsg:='S'#130'lectionnez d''abord un texte.';
End;

Procedure ResizeText(Delta:LongInt);
Var I:LongInt;
    Any:Boolean;
Begin
 Any:=False;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel and(ObjAt(I)^.Kind=K_TEXT)Then Any:=True;
 If Not Any Then Begin
  DefTextSize:=Clamp(DefTextSize+Delta,20,1000);
  Exit;
 End;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel and(ObjAt(I)^.Kind=K_TEXT)Then
   ObjAt(I)^.TextSize:=Clamp(ObjAt(I)^.TextSize+Delta,20,2000);
End;

Procedure ShowDocInfo(Stats:Boolean);
Var I,C:LongInt;
    Cnt:Array[1..8] of Integer;
    Pts:LongInt;
Begin
 FillChar(Cnt,SizeOf(Cnt),0);
 Pts:=0;
 For I:=0 To ObjCount-1 Do Begin
  Inc(Cnt[ObjAt(I)^.Kind]);
  Inc(Pts,ObjAt(I)^.N);
 End;
 TN:=0;
 TLines[TN]:='Fichier : '+DocName; Inc(TN);
 If DocName='' Then TLines[0]:='Fichier : (sans titre)';
 TLines[TN]:='Page : '+IStr(PageW Div 10)+' x '+IStr(PageH Div 10)+' mm'; Inc(TN);
 TLines[TN]:='Objets : '+IStr(ObjCount); Inc(TN);
 TLines[TN]:='Noeuds : '+IStr(Pts); Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Lignes : '+IStr(Cnt[K_LINE])+'   Rectangles : '+IStr(Cnt[K_RECT])+
             '   Ellipses : '+IStr(Cnt[K_ELLIPSE]); Inc(TN);
 TLines[TN]:='Polygones : '+IStr(Cnt[K_POLY])+'   Polylignes : '+IStr(Cnt[K_POLYLINE]); Inc(TN);
 TLines[TN]:='Courbes : '+IStr(Cnt[K_BEZIER])+'   Textes : '+IStr(Cnt[K_TEXT])+'   Bitmaps : '+IStr(Cnt[K_BITMAP]); Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Annulations possibles : '+IStr(UndoCnt)+'   R'#130'tablissements : '+IStr(RedoCnt); Inc(TN);
 C:=0;
 If Stats Then C:=1;
 If Stats Then TextBox('Statistiques du dessin') Else TextBox('Informations sur le document');
End;

Procedure ShowHelp;
Begin
 TN:=0;
 TLines[TN]:='Outils : P pointeur  N noeuds  Z zoom  H main  L ligne  K b'#130'zier  F d'#130'grad'#130; Inc(TN);
 TLines[TN]:='Pointeur : un 2e clic sur la s'#130'lection = poign'#130'es de rotation et d''inclinaison'; Inc(TN);
 TLines[TN]:='         Y polyligne  B courbe  R rectangle  E ellipse'; Inc(TN);
 TLines[TN]:='         G polygone  S '#130'toile  T texte'; Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Souris : clic gauche = remplissage, clic droit = contour (palette)'; Inc(TN);
 TLines[TN]:='         clic droit sur un objet = menu contextuel'; Inc(TN);
 TLines[TN]:='         double-clic sur un texte = modifier le texte'; Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Ctrl+N/O/S nouveau, ouvrir, enregistrer   Ctrl+Z/Y annuler, r'#130'tablir'; Inc(TN);
 TLines[TN]:='Ctrl+X/C/V couper, copier, coller         Ctrl+D dupliquer'; Inc(TN);
 TLines[TN]:='Ctrl+A tout s'#130'lectionner   Tab objet suivant   Suppr effacer'; Inc(TN);
 TLines[TN]:='Ctrl+G grouper   Ctrl+U d'#130'grouper   Ctrl+Q convertir en courbes'; Inc(TN);
 TLines[TN]:='Ctrl+R rotation de 90 degr'#130's   PgHaut/PgBas ordre des objets'; Inc(TN);
 TLines[TN]:='Fl'#138'ches = d'#130'placer la s'#130'lection (1 mm) ou la vue'; Inc(TN);
 TLines[TN]:='+ / - zoom   F2 s'#130'lection   F3 100%   F4 page   F9 aper'#135'u'; Inc(TN);
 TLines[TN]:='F8 modifier le texte   F10 menus   Alt+X quitter'; Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='[ ] rotation de 15 degr'#130's   Formes : soudure, intersection, couteau'; Inc(TN);
 TLines[TN]:='R'#138'gles : tirer un rep'#138're (le ramener sur la r'#138'gle le supprime)'; Inc(TN);
 TLines[TN]:='Outil noeuds : clic droit = lisse, sym'#130'trique, casser, fermer'; Inc(TN);
 TLines[TN]:='Fichier : importer DXF EPS PDF AI WMF EMF GIF TIF JPG BMP PCX PNG ; exporter PDF EPS DXF WMF BMP PNG'; Inc(TN);
 TextBox('Raccourcis clavier');
End;

Procedure ShowAbout;
Begin
 TN:=0;
 TLines[TN]:='CorailDRAW pour OS2-Zero (Presentation Manager)'; Inc(TN);
 TLines[TN]:='D''apr'#138's CORELDRW.PAS du d'#130'p'#147't CloneDRAW (Turbo Pascal / Free Pascal)'; Inc(TN);
 TLines[TN]:='Dessin vectoriel : courbes, formes, texte, remplissages.'; Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Formats : CDR (RIFF CDR4, objets propres '#133' ce clone),'; Inc(TN);
 TLines[TN]:='           CorelDRAW 5 '#133' 9, WPG, SVG, PDF, EPS, DXF, WMF, PNG...'; Inc(TN);
 TLines[TN]:=''; Inc(TN);
 TLines[TN]:='Auteur : Sylvain Maltais (support@gladir.com)'; Inc(TN);
 TLines[TN]:='https://www.gladir.com/clonedraw - https://www.gladir.com/os2-0'; Inc(TN);
 TBannerH:=124;
 TextBox('A propos de CorailDRAW');
 TBannerH:=0;
End;

{ ------------------------------------------------------------------ }
{ Fichier : nouveau / ouvrir / enregistrer                           }
{ ------------------------------------------------------------------ }

Function ConfirmDiscard:Boolean;
Var R:Integer;
Begin
 ConfirmDiscard:=True;
 If Not Modified Then Exit;
 R:=Ask3('CorailDRW','Enregistrer les modifications ?',True);
 If R=0 Then ConfirmDiscard:=False
  Else
 If R=1 Then Begin
  If DocName='' Then Begin
   ConfirmDiscard:=False;
   StatusMsg:='Utilisez Enregistrer sous... avant de continuer.';
  End
   Else Begin
    If Not SaveAny(DocName)Then Begin
     MsgBox('Erreur','Impossible d''enregistrer le fichier.',DocName);
     ConfirmDiscard:=False;
    End
     Else Modified:=False;
   End;
 End;
End;

{ Zoom sur la page et tous les objets }
Procedure ZoomAll;
Var I:LongInt;
    X1,Y1,X2,Y2,A,B,C,D:LongInt;
Begin
 X1:=0; Y1:=0; X2:=PageW; Y2:=PageH;
 For I:=0 To ObjCount-1 Do Begin
  ObjBBox(ObjAt(I),A,B,C,D);
  If A<X1 Then X1:=A;
  If B<Y1 Then Y1:=B;
  If C>X2 Then X2:=C;
  If D>Y2 Then Y2:=D;
 End;
 If((X2-X1)>3*PageW)or((Y2-Y1)>3*PageH)Then ZoomFit
  Else ZoomRect(X1-50,Y1-50,X2+50,Y2+50);
End;

Procedure DoNew;
Begin
 If Not ConfirmDiscard Then Exit;
 NewDocument;
 ZoomFit;
End;

Procedure DoOpen;
Var N:String;
Begin
 If Not ConfirmDiscard Then Exit;
 N:='';
 If Not FileDialog(0,N)Then Exit;
 If LoadAny(N)Then Begin
  { un fichier WPG ou CorelDRAW natif n'est jamais ecrase par Enregistrer }
  If(ExtOf(N)='.WPG')or FromCorel Then DocName:='' Else DocName:=N;
  Modified:=False;
  ClearList(UndoList,UndoCnt);
  ClearList(RedoList,RedoCnt);
  ZoomAll;
  If C9Info<>'' Then StatusMsg:=C9Info Else StatusMsg:=IStr(ObjCount)+' objets charg'#130's';
 End
  Else Begin
   MsgBox('Erreur','Fichier illisible ou format non reconnu :',BaseOf(N));
   NewDocument;
   ZoomFit;
  End;
End;

Procedure DoSaveAs;
Var N:String;
    Good,Cd9:Boolean;
Begin
 N:='';
 If Not FileDialog(1,N)Then Exit;
 If ExtOf(N)=''Then N:=N+'.CDR';
 Cd9:=(LastFilter=2)and(ExtOf(N)='.CDR');
 If Cd9 Then Good:=SaveFiltered(N,False) Else Good:=SaveAny(N);
 If Cd9 Then Begin
  StatusMsg:='Export'#130' CorelDRAW 9 : '+BaseOf(N);
  If Not GlyphsReady Then StatusMsg:=StatusMsg+' (texte omis)';
 End
  Else
 If Good Then Begin
  If ExtOf(N)<>'.SVG' Then Begin
   DocName:=N;
   Modified:=False;
  End;
  StatusMsg:='Enregistr'#130' : '+BaseOf(N);
 End
  Else MsgBox('Erreur','Impossible d''enregistrer le fichier :',BaseOf(N));
End;

Procedure DoSave;
Begin
 If DocName='' Then DoSaveAs
  Else
 If SaveAny(DocName)Then Begin
  Modified:=False;
  StatusMsg:='Enregistr'#130' : '+BaseOf(DocName);
 End
  Else MsgBox('Erreur','Impossible d''enregistrer le fichier :',BaseOf(DocName));
End;

Procedure DoImport;
Var N:String;
    Ok:Boolean;
Begin
 N:='';
 If Not FileDialog(5,N)Then Exit;
 PushUndo;
 {$IFDEF FPC}
 If IsForeignExt(ExtOf(N))Then Ok:=LoadForeign(N,True)
  Else
 {$ENDIF}
  Ok:=LoadWPG(N,True);
 If Ok Then StatusMsg:='Import'#130' : '+BaseOf(N)
  Else MsgBox('Erreur','Fichier illisible ou format non pris en charge :',BaseOf(N));
 Modified:=True;
End;

{ Exportation PDF / EPS (avec choix de la couleur), DXF, WMF, BMP, PNG }
Procedure DoExportVec;
Var N,E:String;
    K:Integer;
Begin
 N:='';
 If Not FileDialog(6,N)Then Exit;
 E:=ExtOf(N);
 If E=''Then Begin
  N:=N+'.PDF';
  E:='.PDF';
 End;
 ExpMode:=0;
 ExpCrop:=False;
 If(E='.PDF')or(E='.EPS')or(E='.PS')Then Begin
  ChItems[0]:='RVB ('#130'cran)';
  ChItems[1]:='CMJN (quadrichromie)';
  ChItems[2]:='S'#130'parations C, M, J, N (4 fichiers)';
  K:=ChoiceBox('Couleurs',3,0);
  If K<0 Then Exit;
  If K=0 Then ExpMode:=0 Else If K=1 Then ExpMode:=1 Else ExpMode:=6;
  ExpCrop:=Ask3('Rep'#138'res de coupe','Ajouter des rep'#138'res de coupe ?',False)=1;
 End;
 If SaveAny(N)Then Begin
  StatusMsg:='Export'#130' : '+BaseOf(N);
  If(E='.BMP')or(E='.PNG')Then StatusMsg:=StatusMsg+' (texte omis)';
 End
  Else MsgBox('Erreur','Impossible d'''#130'crire le fichier :',BaseOf(N));
 ExpMode:=0;
End;

Procedure DoExportSVG;
Var N:String;
Begin
 N:='';
 If Not FileDialog(3,N)Then Exit;
 If ExtOf(N)=''Then N:=N+'.SVG';
 If SaveFiltered(N,True)Then StatusMsg:='Export'#130' : '+BaseOf(N)
  Else MsgBox('Erreur','Impossible d'''#130'crire le fichier SVG :',BaseOf(N));
End;

Procedure DoExportCDR9;
Var N:String;
Begin
 N:='';
 If Not FileDialog(4,N)Then Exit;
 If ExtOf(N)=''Then N:=N+'.CDR';
 If SaveFiltered(N,False)Then Begin
  StatusMsg:='Export'#130' CorelDRAW 9 : '+BaseOf(N);
  If Not GlyphsReady Then StatusMsg:=StatusMsg+' (texte omis)';
 End
  Else MsgBox('Erreur','Impossible d'''#130'crire le fichier CorelDRAW 9 :',BaseOf(N));
End;

{ ------------------------------------------------------------------ }
{ Apercu plein ecran                                                 }
{ ------------------------------------------------------------------ }

Procedure ShowPreviewFull;
Var SX,SY,SW,SH:Integer;
    SZ,SOX,SOY:LongInt;
    SWire,SGrid:Boolean;
    I:LongInt;
    Old:Integer;
    K:Char;
    Ext:Boolean;
Begin
 SX:=CanvasX; SY:=CanvasY; SW:=CanvasW; SH:=CanvasH;
 SZ:=Zoom; SOX:=OrgX; SOY:=OrgY; SWire:=WireMode; SGrid:=ShowGrid;
 CanvasX:=0; CanvasY:=0; CanvasW:=ScreenW; CanvasH:=ScreenH;
 WireMode:=False;
 ZoomFit;
 MouseOff;
 BeginCanvas;
 Box(0,0,CanvasW-1,CanvasH-1,15);
 SetCol(0);
 Rectangle(W2SX(0),W2SY(0),W2SX(PageW),W2SY(PageH));
 For I:=0 To ObjCount-1 Do If ObjShown(ObjAt(I))Then DrawObject(ObjAt(I));
 EndCanvas;
 MouseOn;
 WaitUp;
 Old:=0;
 Repeat
  PollMouse;
  Delay(10);
 Until Pressed(Old)or KeyPressed;
 If KeyPressed Then K:=GetKey(Ext);
 WaitUp;
 CanvasX:=SX; CanvasY:=SY; CanvasW:=SW; CanvasH:=SH;
 Zoom:=SZ; OrgX:=SOX; OrgY:=SOY; WireMode:=SWire; ShowGrid:=SGrid;
End;

{ ------------------------------------------------------------------ }
{ Execution des commandes                                           }
{ ------------------------------------------------------------------ }

Procedure ToggleFlag(Which:Integer);
Var I:LongInt;
    V:Boolean;
    O:PObj;
Begin
 O:=FirstSel;
 If O=NIL Then Begin
  StatusMsg:='S'#130'lectionnez d''abord un objet.';
  Exit;
 End;
 If Which=0 Then V:=Not O^.Shadow Else V:=Not O^.Extrude;
 PushUndo;
 For I:=0 To ObjCount-1 Do
  If ObjAt(I)^.Sel Then
   If Which=0 Then ObjAt(I)^.Shadow:=V Else ObjAt(I)^.Extrude:=V;
End;

{ Styles : six emplacements (remplissage, contour, trame), duree de la session }
Type
 TStyle=Record
  Used:Boolean;
  Out,Fill,Fill2:Integer;
  FK,Pat,LS:Byte;
  OW:LongInt;
 End;
Var
 Styles:Array[1..6] of TStyle;

Procedure StyleSave;
Var I,K:Integer;
    O:PObj;
Begin
 O:=FirstSel;
 If O=NIL Then Exit;
 For I:=1 To 6 Do Begin
  If Styles[I].Used Then ChItems[I-1]:='Style '+IStr(I)+' (utilis'#130')' Else ChItems[I-1]:='Style '+IStr(I)+' (libre)';
 End;
 K:=ChoiceBox('Enregistrer le style de l''objet sous',6,0);
 If K<0 Then Exit;
 Inc(K);
 Styles[K].Used:=True;
 Styles[K].Out:=O^.OutCol;
 Styles[K].Fill:=O^.FillCol;
 Styles[K].Fill2:=O^.FillCol2;
 Styles[K].FK:=O^.FillKind;
 Styles[K].Pat:=O^.Pattern;
 Styles[K].LS:=O^.LineStyle;
 Styles[K].OW:=O^.OutW;
 StatusMsg:='Style '+IStr(K)+' enregistr'#130;
End;

Procedure StyleApply;
Var I,K,N:Integer;
    P:PObj;
Begin
 For I:=1 To 6 Do Begin
  If Styles[I].Used Then ChItems[I-1]:='Style '+IStr(I) Else ChItems[I-1]:='Style '+IStr(I)+' (vide)';
 End;
 K:=ChoiceBox('Appliquer le style',6,0);
 If K<0 Then Exit;
 Inc(K);
 If Not Styles[K].Used Then Begin
  StatusMsg:='Ce style est vide.';
  Exit;
 End;
 PushUndo;
 N:=0;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel and(P^.Kind<>K_TEXT)and(P^.Kind<>K_BITMAP)Then Begin
   P^.OutCol:=Styles[K].Out;
   P^.OutW:=Styles[K].OW;
   P^.LineStyle:=Styles[K].LS;
   If P^.Closed or(P^.Kind=K_RECT)or(P^.Kind=K_ELLIPSE)or(P^.Kind=K_POLY)Then Begin
    P^.FillCol:=Styles[K].Fill;
    P^.FillCol2:=Styles[K].Fill2;
    P^.FillKind:=Styles[K].FK;
    P^.Pattern:=Styles[K].Pat;
   End;
   Inc(N);
  End;
  P:=P^.Next;
 End;
 StatusMsg:=IStr(N)+' objet(s) modifi'#130'(s).';
End;

{ Remplace Fnd par Rep dans les textes ; retourne le nombre de remplacements }
Function ReplaceText(Const Fnd,Rep:String):Integer;
Var P:PObj;
    S:String;
    K,N,Q:Integer;
Begin
 N:=0;
 If Fnd='' Then Begin ReplaceText:=0; Exit; End;
 P:=ObjHead;
 While P<>NIL Do Begin
  If(P^.Kind=K_TEXT)and ObjPickable(P)Then Begin
   S:=P^.Txt;
   Q:=1;
   Repeat
    K:=Pos(Fnd,Copy(S,Q,255));
    If K=0 Then Break;
    K:=K+Q-1;
    If Length(S)-Length(Fnd)+Length(Rep)>60 Then Break;
    Delete(S,K,Length(Fnd));
    Insert(Rep,S,K);
    Inc(N);
    Q:=K+Length(Rep);
   Until False;
   P^.Txt:=S;
  End;
  P:=P^.Next;
 End;
 ReplaceText:=N;
End;

{ Saisie d'un nombre reel (virgule ou point) }
Function AskReal(Const Title,Prompt,Def:String;Var R:Real):Boolean;
Var S:String;
    C,I:Integer;
Begin
 AskReal:=False;
 S:=Def;
 If Not InputBox(Title,Prompt,S,10)Then Exit;
 For I:=1 To Length(S) Do If S[I]=',' Then S[I]:='.';
 Val(S,R,C);
 AskReal:=C=0;
End;

Procedure DeletePage;
Var P,Nx:PObj;
Begin
 P:=ObjHead;
 While P<>NIL Do Begin
  Nx:=P^.Next;
  If P^.Page=CurPage Then DeleteObj(P)
   Else If(P^.Page>CurPage)Then Dec(P^.Page);
  P:=Nx;
 End;
 Dec(PageCnt);
 If CurPage>PageCnt Then CurPage:=PageCnt;
End;

Procedure AddGuide;
Var S:String;
    N,C:LongInt;
    K:Integer;
Begin
 If GuideN>=GUIDE_MAX Then Exit;
 ChItems[0]:='Rep'#138're horizontal';
 ChItems[1]:='Rep'#138're vertical';
 K:=ChoiceBox('Ajouter un rep'#138're',2,0);
 If K<0 Then Exit;
 S:='50';
 If InputBox('Rep'#138're','Position (mm) :',S,6)Then Begin
  Val(S,N,C);
  If C=0 Then Begin
   GuideHor[GuideN]:=K=0;
   GuidePos[GuideN]:=N*10;
   Inc(GuideN);
   ShowGuides:=True;
  End;
 End;
End;

Procedure DoEdit(Cmd:Integer);
Var A,B,R:Real;
    C,C2,K:Integer;
    S,Nm:String;
    V:Array[0..3] of Real;
    I,N:Integer;
Begin
 EditMsg:='';
 Case Cmd Of
  CM_B_WELD:BoolSel(0);
  CM_B_INTER:BoolSel(1);
  CM_B_FMB:BoolSel(2);
  CM_B_BMF:BoolSel(3);
  CM_B_KNIFE:KnifeSel;
  CM_COMBINE:CombineSel;
  CM_BREAK:BreakApartSel;
  CM_ROTATE:If AskReal('Rotation','Angle en degr'#130's (sens anti-horaire) :','15',A)Then RotateSel(A);
  CM_ROT_L:RotateSel(15);
  CM_ROT_R:RotateSel(-15);
  CM_SKEW:Begin
   If AskReal('Inclinaison','Inclinaison horizontale (degr'#130's) :','15',A)Then
    If AskReal('Inclinaison','Inclinaison verticale (degr'#130's) :','0',B)Then Begin
     If(Abs(A)<89)and(Abs(B)<89)Then SkewSel(A,B)
      Else EditMsg:='Angle limit'#130' '#133' 89 degr'#130's.';
    End;
  End;
  CM_SCALE:Begin
   If AskReal(#144'chelle','Largeur en % (n'#130'gatif = miroir) :','100',A)Then
    If AskReal(#144'chelle','Hauteur en % (n'#130'gatif = miroir) :','100',B)Then Begin
     If(A<>0)and(B<>0)Then AffineSel(A/100,0,0,B/100)
      Else EditMsg:='Une '#130'chelle nulle est refus'#130'e.';
    End;
  End;
  CM_WARP:Begin
   ChItems[0]:='Haut plus '#130'troit';
   ChItems[1]:='Bas plus '#130'troit';
   ChItems[2]:='Gauche plus '#130'troite';
   ChItems[3]:='Droite plus '#130'troite';
   ChItems[4]:='Arc horizontal';
   ChItems[5]:='Arc vertical';
   ChItems[6]:='Vague';
   K:=ChoiceBox('Perspective / enveloppe',7,0);
   If K>=0 Then
    If AskReal('Perspective / enveloppe','Amplitude en % :','30',A)Then Begin
     If A<0 Then A:=0;
     If(K<4)and(A>90)Then A:=90;
     If A>200 Then A:=200;
     WarpSel(K,Round(A));
    End;
  End;
  CM_BLEND:Begin
   If AskReal('M'#130'lange','Nombre d'''#130'tapes (1 '#133' 50) :','5',A)Then
    If AskReal('M'#130'lange','Rotation totale des '#130'tapes (degr'#130's) :','0',B)Then Begin
     N:=Round(A);
     If N<1 Then N:=1;
     If N>50 Then N:=50;
     BlendSel(N,B);
    End;
  End;
  CM_CONTOUR:Begin
   If AskReal('Contour','Nombre de contours (1 '#133' 20) :','3',A)Then
    If AskReal('Contour','Distance en mm (n'#130'gatif = int'#130'rieur) :','2',B)Then Begin
     N:=Round(A);
     If N<1 Then N:=1;
     If N>20 Then N:=20;
     If B=0 Then EditMsg:='Distance nulle.'
      Else ContourSel(N,Round(B*10));
    End;
  End;
  CM_N_LINE:NodeOp(1);
  CM_N_CURVE:NodeOp(2);
  CM_N_SMOOTH:NodeOp(3);
  CM_N_SYM:NodeOp(4);
  CM_N_CUSP:NodeOp(5);
  CM_N_BREAK:NodeOp(6);
  CM_N_CLOSE:NodeOp(7);
  CM_FILL_CON,CM_FILL_SQ:Begin
   C:=ColorBox('D'#130'grad'#130' : couleur de d'#130'part',False);
   If C>=0 Then Begin
    C2:=ColorBox('D'#130'grad'#130' : couleur de fin',False);
    If C2>=0 Then Begin
     If Cmd=CM_FILL_CON Then ApplyFillKind(FK_CONIC,C,C2)
                        Else ApplyFillKind(FK_SQUARE,C,C2);
    End;
   End;
  End;
  CM_FILL_CMYK:Begin
   S:='0,0,0,100';
   If InputBox('Couleur CMJN','Cyan,Magenta,Jaune,Noir (0-100) :',S,24)Then Begin
    For I:=1 To Length(S) Do If S[I]=',' Then S[I]:=' ';
    For I:=0 To 3 Do V[I]:=0;
    N:=0;
    K:=1;
    While(K<=Length(S))and(N<4)Do Begin
     While(K<=Length(S))and(S[K]=' ')Do Inc(K);
     If K<=Length(S)Then Begin
      Nm:='';
      While(K<=Length(S))and(S[K]<>' ')Do Begin Nm:=Nm+S[K]; Inc(K); End;
      Val(Nm,R,C);
      If C=0 Then Begin
       If R<0 Then R:=0;
       If R>100 Then R:=100;
       V[N]:=R/100;
      End;
      Inc(N);
     End;
    End;
    C:=AddPalColor(Round(255*(1-V[0])*(1-V[3])),Round(255*(1-V[1])*(1-V[3])),Round(255*(1-V[2])*(1-V[3])));
    ApplyFillColor(C);
   End;
  End;
  CM_DIM_H:DimensionSel(False);
  CM_DIM_V:DimensionSel(True);
  CM_CONNECT:ConnectSel;
  CM_SEL_FILL:SelectSame(0);
  CM_SEL_OUT:SelectSame(1);
  CM_SEL_TYPE:SelectSame(2);
  CM_REPLACE:Begin
   C:=ColorBox('Remplacer : couleur '#133' chercher',False);
   If C>=0 Then Begin
    C2:=ColorBox('Remplacer : nouvelle couleur',False);
    If C2>=0 Then Begin
     ChItems[0]:='Remplissages';
     ChItems[1]:='Contours';
     ChItems[2]:='Les deux';
     K:=ChoiceBox('Remplacer dans',3,2);
     If K>=0 Then Begin
      PushUndo;
      N:=ReplaceColor(C,C2,K<>1,K<>0);
      EditMsg:=IStr(N)+' modification(s).';
     End;
    End;
   End;
  End;
  CM_LAYERS:LayerManager;
  CM_FONT:Begin
   ChItems[0]:='Police bitmap ('#130'cran)';
   ChItems[1]:='Arial';
   ChItems[2]:='Times New Roman';
   ChItems[3]:='Courier New';
   K:=ChoiceBox('Police',4,Integer(DefFont And 3));
   If K>=0 Then Begin
    ChItems[0]:='Normal';
    ChItems[1]:='Gras';
    ChItems[2]:='Italique';
    ChItems[3]:='Gras italique';
    C:=0;
    If K>0 Then C:=ChoiceBox('Style',4,0);
    If C>=0 Then Begin
     I:=K;
     If(C And 1)<>0 Then I:=I+16;
     If(C And 2)<>0 Then I:=I+32;
     If(K>0)and Not FontReady(I)Then EditMsg:='Police introuvable dans le dossier Fonts de Windows.'
      Else Begin
       PushUndo;
       DefFont:=I;
       For N:=0 To ObjCount-1 Do
        If ObjAt(N)^.Sel and(ObjAt(N)^.Kind=K_TEXT)Then ObjAt(N)^.Font:=I;
      End;
    End;
   End;
  End;
  CM_TXT_PATH:TextOnPath;
  CM_TXT_REPL:Begin
   S:='';
   If InputBox('Remplacer le texte','Texte '#133' chercher :',S,40)Then Begin
    Nm:='';
    If InputBox('Remplacer le texte','Remplacer par :',Nm,40)Then Begin
     PushUndo;
     N:=ReplaceText(S,Nm);
     EditMsg:=IStr(N)+' remplacement(s).';
    End;
   End;
  End;
  CM_STY_SAVE:StyleSave;
  CM_STY_APPLY:StyleApply;
  CM_PAGE_NEXT:If CurPage<PageCnt Then Begin
   DeselectAll;
   Inc(CurPage);
   EditMsg:='Page '+IStr(CurPage)+' / '+IStr(PageCnt);
  End;
  CM_PAGE_PREV:If CurPage>1 Then Begin
   DeselectAll;
   Dec(CurPage);
   EditMsg:='Page '+IStr(CurPage)+' / '+IStr(PageCnt);
  End;
  CM_PAGE_ADD:If PageCnt<PAGE_MAX Then Begin
   DeselectAll;
   Inc(PageCnt);
   CurPage:=PageCnt;
   EditMsg:='Page '+IStr(CurPage)+' / '+IStr(PageCnt);
  End;
  CM_PAGE_DEL:If PageCnt>1 Then Begin
   If Ask3('Supprimer la page','Supprimer la page '+IStr(CurPage)+' et son contenu ?',False)=1 Then Begin
    PushUndo;
    DeselectAll;
    DeletePage;
   End;
  End;
  CM_PAGE_MASTER:Begin
   DeselectAll;
   EditMaster:=Not EditMaster;
   If EditMaster Then EditMsg:='Page ma'#140'tresse (visible sur toutes les pages)'
    Else EditMsg:='Page '+IStr(CurPage)+' / '+IStr(PageCnt);
  End;
  CM_GUIDES:ShowGuides:=Not ShowGuides;
  CM_GUIDE_SNAP:Begin
   SnapGuides:=Not SnapGuides;
   If SnapGuides Then ShowGuides:=True;
  End;
  CM_GUIDE_ADD:AddGuide;
  CM_GUIDE_CLEAR:GuideN:=0;
 End;
 If EditMsg<>'' Then StatusMsg:=EditMsg;
End;

Procedure DoCommand(Cmd:Integer);
Var C,C2:Integer;
    I:LongInt;
    S:String;
    N:LongInt;
    X1,Y1,X2,Y2:LongInt;
Begin
 StatusMsg:='';
 If Not IsEnabled(Cmd)Then Exit;
 NeedRedraw:=True;
 Case Cmd Of
  CM_NEW:DoNew;
  CM_OPEN:DoOpen;
  CM_SAVE:DoSave;
  CM_SAVEAS:DoSaveAs;
  CM_IMPORT:DoImport;
  CM_EXPORTSVG:DoExportSVG;
  CM_EXPORTCDR9:DoExportCDR9;
  CM_EXPORTV:DoExportVec;
  CM_INFO:ShowDocInfo(False);
  CM_STATS:ShowDocInfo(True);
  CM_QUIT:If ConfirmDiscard Then Running:=False;
  CM_UNDO:DoUndo;
  CM_REDO:DoRedo;
  CM_CUT:Begin ClipCopy; PushUndo; DeleteSelection; End;
  CM_COPY:Begin ClipCopy; StatusMsg:='Copi'#130; End;
  CM_PASTE:ClipPaste;
  CM_DUP:Duplicate;
  CM_DEL:Begin PushUndo; DeleteSelection; End;
  CM_SELALL:Begin
   For I:=0 To ObjCount-1 Do If ObjPickable(ObjAt(I))Then ObjAt(I)^.Sel:=True;
  End;
  CM_SELNONE:DeselectAll;
  CM_SELNEXT:SelectNext;
  CM_ZIN:ZoomAt(CanvasW Div 2,CanvasH Div 2,3,2);
  CM_ZOUT:ZoomAt(CanvasW Div 2,CanvasH Div 2,2,3);
  CM_ZFIT:ZoomFit;
  CM_Z100:Begin
   ZoomAt(CanvasW Div 2,CanvasH Div 2,1,1);
   Zoom:=378;
   ClampView;
  End;
  CM_ZSEL:If SelBBox(X1,Y1,X2,Y2)Then ZoomRect(X1,Y1,X2,Y2);
  CM_WIRE:WireMode:=Not WireMode;
  CM_GRID:ShowGrid:=Not ShowGrid;
  CM_RULERS:ShowRulers:=Not ShowRulers;
  CM_SNAP:SnapGrid:=Not SnapGrid;
  CM_PREVIEW:ShowPreviewFull;
  CM_PAGE_A4:SetPage(2100,2970);
  CM_PAGE_A5:SetPage(1480,2100);
  CM_PAGE_A3:SetPage(2970,4200);
  CM_PAGE_LET:SetPage(2160,2790);
  CM_PORTRAIT:SetOrientation(False);
  CM_LANDSCAPE:SetOrientation(True);
  CM_GRIDSIZE:Begin
   S:=IStr(GridSize Div 10);
   If InputBox('Grille','Pas de la grille (mm) :',S,5)Then Begin
    Val(S,N,C);
    If(C=0)and(N>=1)and(N<=100)Then GridSize:=N*10;
   End;
  End;
  CM_FRONT:Begin PushUndo; ToFront; End;
  CM_BACK:Begin PushUndo; ToBack; End;
  CM_FWD:Begin PushUndo; OneForward; End;
  CM_BWD:Begin PushUndo; OneBackward; End;
  CM_GROUP:Begin PushUndo; GroupSel; End;
  CM_UNGROUP:Begin PushUndo; UngroupSel; End;
  CM_AL_L..CM_AL_B:Begin PushUndo; AlignSel(Cmd-CM_AL_L); End;
  CM_DISTH:Begin PushUndo; DistributeSel(True); End;
  CM_DISTV:Begin PushUndo; DistributeSel(False); End;
  CM_ROT90:Begin PushUndo; TransformSel(0); End;
  CM_FLIPH:Begin PushUndo; TransformSel(1); End;
  CM_FLIPV:Begin PushUndo; TransformSel(2); End;
  CM_TOCURVE:Begin PushUndo; ConvertToCurves; TextsToCurves; End;
  CM_FILL_NONE:Begin ApplyFillKind(FK_NONE,-1,-1); If SelCount=0 Then DefFill:=-1; End;
  CM_FILL_SOLID:Begin
   C:=ColorBox('Remplissage uniforme',False);
   If C>=0 Then ApplyFillKind(FK_SOLID,C,15);
  End;
  CM_FILL_GV,CM_FILL_GH,CM_FILL_RAD:Begin
   C:=ColorBox('D'#130'grad'#130' : couleur de d'#130'part',False);
   If C>=0 Then Begin
    C2:=ColorBox('D'#130'grad'#130' : couleur de fin',False);
    If C2>=0 Then Begin
     If Cmd=CM_FILL_GV Then ApplyFillKind(FK_GRADV,C,C2)
      Else If Cmd=CM_FILL_RAD Then ApplyFillKind(FK_RADIAL,C,C2)
      Else ApplyFillKind(FK_GRADH,C,C2);
    End;
   End;
  End;
  CM_FILL_PAT:Begin
   ChItems[0]:='Lignes horizontales';
   ChItems[1]:='Lignes verticales';
   ChItems[2]:='Hachures /';
   ChItems[3]:='Hachures \';
   ChItems[4]:='Quadrillage';
   ChItems[5]:='Points';
   ChItems[6]:='Damier';
   ChItems[7]:='Trame 50%';
   I:=ChoiceBox('Motif de remplissage',8,0);
   If I>=0 Then Begin
    C:=ColorBox('Motif : couleur du dessin',False);
    If C>=0 Then Begin
     C2:=ColorBox('Motif : couleur du fond',True);
     If C2>-2 Then Begin
      DefPattern:=I+1;
      ApplyFillKind(FK_PATTERN,C,C2);
      For N:=0 To ObjCount-1 Do
       If ObjAt(N)^.Sel and(ObjAt(N)^.FillKind=FK_PATTERN)Then ObjAt(N)^.Pattern:=I+1;
     End;
    End;
   End;
  End;
  CM_OUT_COLOR:Begin
   C:=ColorBox('Couleur du contour',True);
   If C>-2 Then ApplyOutColor(C);
  End;
  CM_OUT_NONE:ApplyOutColor(-1);
  CM_OUT_WIDTH:Begin
   ChItems[0]:='Tr'#138's fin';
   ChItems[1]:='0,2 mm';
   ChItems[2]:='0,5 mm';
   ChItems[3]:='1 mm';
   ChItems[4]:='2 mm';
   ChItems[5]:='3 mm';
   ChItems[6]:='4 mm';
   I:=ChoiceBox(#144'paisseur du contour',7,3);
   Case I Of
    0:ApplyOutWidth(1);
    1:ApplyOutWidth(2);
    2:ApplyOutWidth(5);
    3:ApplyOutWidth(10);
    4:ApplyOutWidth(20);
    5:ApplyOutWidth(30);
    6:ApplyOutWidth(40);
   End;
  End;
  CM_OUT_STYLE:Begin
   ChItems[0]:='Continu';
   ChItems[1]:='Pointill'#130;
   ChItems[2]:='Tirets';
   I:=ChoiceBox('Style du contour',3,0);
   If I>=0 Then Begin
    If SelCount=0 Then DefLineStyle:=I
     Else Begin
      PushUndo;
      For N:=0 To ObjCount-1 Do If ObjAt(N)^.Sel Then ObjAt(N)^.LineStyle:=I;
     End;
   End;
  End;
  CM_SHADOW:ToggleFlag(0);
  CM_EXTRUDE:ToggleFlag(1);
  CM_TEXT_EDIT:EditText;
  CM_TEXT_BIG:ResizeText(20);
  CM_TEXT_SMALL:ResizeText(-20);
  CM_SIDES:Begin
   S:=IStr(PolySides);
   If InputBox('Polygone / '#130'toile','Nombre de c'#147't'#130's (3 '#133' 32) :',S,3)Then Begin
    Val(S,N,C);
    If(C=0)and(N>=3)and(N<=32)Then PolySides:=N;
   End;
  End;
  CM_RESETDEF:ResetDefaults;
  CM_HELPKEYS:ShowHelp;
  CM_ABOUT:ShowAbout;
  CM_W1..CM_W5:Begin
   Case Cmd Of
    CM_W1:ApplyOutWidth(1);
    CM_W2:ApplyOutWidth(2);
    CM_W3:ApplyOutWidth(5);
    CM_W4:ApplyOutWidth(10);
    CM_W5:ApplyOutWidth(20);
   End;
  End;
  CM_SIDES_UP:If CurTool=T_TEXT Then ResizeText(20)
              Else If PolySides<32 Then Inc(PolySides);
  CM_SIDES_DN:If CurTool=T_TEXT Then ResizeText(-20)
              Else If PolySides>3 Then Dec(PolySides);
  Else DoEdit(Cmd);
 End;
End;

Procedure RedrawAll;
Begin
 If PalDirty Then ApplyPalette;
 TargetMain;
 SetWriteMode(CopyPut);
 SetLineStyle(SolidLn,0,NormWidth);
 DrawCanvas;
 DrawRulers;
 PreviewOn:=False;
 RefreshControls;
 FlushScreen;
End;

Procedure RefreshStatus;
Begin
 UpdateStatus;
End;

{ ------------------------------------------------------------------ }
{ Apercus XOR                                                        }
{ ------------------------------------------------------------------ }


Procedure SizeBoxFor(CX,CY:Integer;Var NX1,NY1,NX2,NY2:LongInt);
Var MXw,MYw:LongInt;
Begin
 MXw:=SnapWX(S2WX(CX));
 MYw:=SnapWY(S2WY(CY));
 NX1:=OBX1; NY1:=OBY1; NX2:=OBX2; NY2:=OBY2;
 Case HandleSel Of
  1:Begin NX1:=MXw; NY1:=MYw; End;
  2:NY1:=MYw;
  3:Begin NX2:=MXw; NY1:=MYw; End;
  4:NX2:=MXw;
  5:Begin NX2:=MXw; NY2:=MYw; End;
  6:NY2:=MYw;
  7:Begin NX1:=MXw; NY2:=MYw; End;
  8:NX1:=MXw;
 End;
 If NX2-NX1<10 Then Begin
  If HandleSel In [1,7,8] Then NX1:=NX2-10 Else NX2:=NX1+10;
 End;
 If NY2-NY1<10 Then Begin
  If HandleSel In [1,2,3] Then NY1:=NY2-10 Else NY2:=NY1+10;
 End;
End;

Procedure MoveDeltaFor(CX,CY:Integer;Var DX,DY:LongInt);
Var NX,NY:LongInt;
Begin
 NX:=SnapWX(OBX1+((LongInt(CX)-DX0)*1000) Div Zoom);
 NY:=SnapWY(OBY1+((LongInt(CY)-DY0)*1000) Div Zoom);
 DX:=NX-OBX1;
 DY:=NY-OBY1;
End;

{ Angle en degres (sens trigonometrique a l'ecran) du vecteur (DX,DY) }
Function AngleOf(DX,DY:Double):Double;
Var A:Double;
Begin
 If(DX=0)and(DY=0)Then Begin AngleOf:=0; Exit; End;
 If DX=0 Then Begin
  If DY<0 Then AngleOf:=90 Else AngleOf:=-90;
  Exit;
 End;
 A:=ArcTan(-DY/DX)*180/Pi;
 If DX<0 Then Begin
  If A>0 Then A:=A-180 Else A:=A+180;
 End;
 AngleOf:=A;
End;

Procedure RotCenter(Var CX,CY:Double);
Begin
 CX:=W2SX((OBX1+OBX2) Div 2);
 CY:=W2SY((OBY1+OBY2) Div 2);
End;

{ Rotation (degres) decrite par la souris en (CX,CY) }
Function RotDeltaFor(CX,CY:Integer):Double;
Var RX,RY,D:Double;
Begin
 RotCenter(RX,RY);
 D:=AngleOf(CX-RX,CY-RY)-AngleOf(DX0-RX,DY0-RY);
 While D>180 Do D:=D-360;
 While D<-180 Do D:=D+360;
 RotDeltaFor:=D;
End;

{ Inclinaison horizontale et verticale (degres) decrite par la souris }
Procedure SkewDeltaFor(CX,CY:Integer;Var HD,VD:Double);
Var RX,RY,HW,HH:Double;
Begin
 RotCenter(RX,RY);
 HW:=Abs(W2SX(OBX2)-W2SX(OBX1))/2+1;
 HH:=Abs(W2SY(OBY2)-W2SY(OBY1))/2+1;
 HD:=0; VD:=0;
 Case HandleSel Of
  2:HD:=ArcTan((CX-DX0)/HH)*180/Pi;
  6:HD:=-ArcTan((CX-DX0)/HH)*180/Pi;
  4:VD:=ArcTan(-(CY-DY0)/HW)*180/Pi;
  8:VD:=-ArcTan(-(CY-DY0)/HW)*180/Pi;
 End;
 If HD>85 Then HD:=85;
 If HD<-85 Then HD:=-85;
 If VD>85 Then VD:=85;
 If VD<-85 Then VD:=-85;
End;

{ Courbe en cours de construction (outil Bezier) vers le curseur }
Procedure XorBez(CX,CY:Integer);
Var I,K:Integer;
    P0,C1,C2,P1:TPt;
    X0,Y0,X1,Y1,T,U:Double;
    WX,WY:LongInt;
Begin
 If BzN=0 Then Exit;
 BeginCanvas;
 SetWriteMode(XORPut);
 SetColor(15);
 WX:=S2WX(CX); WY:=S2WY(CY);
 For I:=0 To BzN-1 Do Begin
  P0:=BzP[I]; C1:=BzO[I];
  If I<BzN-1 Then Begin C2:=BzI[I+1]; P1:=BzP[I+1]; End
   Else Begin C2.X:=WX; C2.Y:=WY; P1.X:=WX; P1.Y:=WY; End;
  X0:=W2SX(P0.X); Y0:=W2SY(P0.Y);
  For K:=1 To 16 Do Begin
   T:=K/16; U:=1-T;
   X1:=U*U*U*W2SX(P0.X)+3*U*U*T*W2SX(C1.X)+3*U*T*T*W2SX(C2.X)+T*T*T*W2SX(P1.X);
   Y1:=U*U*U*W2SY(P0.Y)+3*U*U*T*W2SY(C1.Y)+3*U*T*T*W2SY(C2.Y)+T*T*T*W2SY(P1.Y);
   Line(CL(Round(X0)),CL(Round(Y0)),CL(Round(X1)),CL(Round(Y1)));
   X0:=X1; Y0:=Y1;
  End;
 End;
 { poignees du dernier noeud }
 Line(CL(W2SX(BzI[BzN-1].X)),CL(W2SY(BzI[BzN-1].Y)),CL(W2SX(BzO[BzN-1].X)),CL(W2SY(BzO[BzN-1].Y)));
 SetWriteMode(CopyPut);
 EndCanvas;
End;

Procedure PolyOutlineXor;
Var I:Integer;
Begin
 If PN<2 Then Exit;
 For I:=0 To PN-2 Do Line(PX[I],PY[I],PX[I+1],PY[I+1]);
 If PClosed Then Line(PX[PN-1],PY[PN-1],PX[0],PY[0]);
End;

Procedure XorShape(CX,CY:Integer);
Var DXw,DYw,NX1,NY1,NX2,NY2:LongInt;
    RcX,RcY,Th,Ma,Mb,Mc,Md,HD,VD,Qx,Qy:Double;
    Px4,Py4:Array[0..3] of Integer;
    I:LongInt;
    O:PObj;
    X1,Y1,X2,Y2:Integer;
Begin
 BeginCanvas;
 SetWriteMode(XORPut);
 SetColor(15);
 SetLineStyle(SolidLn,0,NormWidth);
 Case DragMode Of
  DM_MOVE:Begin
   MoveDeltaFor(CX,CY,DXw,DYw);
   If SelCount<=12 Then Begin
    For I:=0 To ObjCount-1 Do
     If ObjAt(I)^.Sel Then Begin
      BuildPoly(ObjAt(I),DXw,DYw);
      PolyOutlineXor;
     End;
   End
    Else
   Rectangle(CL(W2SX(OBX1+DXw)),CL(W2SY(OBY1+DYw)),CL(W2SX(OBX2+DXw)),CL(W2SY(OBY2+DYw)));
  End;
  DM_SIZE:Begin
   SizeBoxFor(CX,CY,NX1,NY1,NX2,NY2);
   Rectangle(CL(W2SX(NX1)),CL(W2SY(NY1)),CL(W2SX(NX2)),CL(W2SY(NY2)));
  End;
  DM_MARQUEE,DM_ZBOX:Begin
   SetLineStyle(DashedLn,0,NormWidth);
   Rectangle(DX0,DY0,CX,CY);
  End;
  DM_ROT,DM_SKEW:Begin
   RotCenter(RcX,RcY);
   If DragMode=DM_ROT Then Begin
    Th:=RotDeltaFor(CX,CY)*Pi/180;
    Ma:=Cos(Th); Mb:=-Sin(Th); Mc:=Sin(Th); Md:=Cos(Th);
   End
    Else Begin
     SkewDeltaFor(CX,CY,HD,VD);
     Ma:=1; Mb:=-Sin(VD*Pi/180)/Cos(VD*Pi/180); Mc:=-Sin(HD*Pi/180)/Cos(HD*Pi/180); Md:=1;
    End;
   For I:=0 To 3 Do Begin
    If I In [0,3] Then Qx:=W2SX(OBX1) Else Qx:=W2SX(OBX2);
    If I In [0,1] Then Qy:=W2SY(OBY1) Else Qy:=W2SY(OBY2);
    Px4[I]:=Round(RcX+Ma*(Qx-RcX)+Mc*(Qy-RcY));
    Py4[I]:=Round(RcY+Mb*(Qx-RcX)+Md*(Qy-RcY));
   End;
   For I:=0 To 3 Do Line(Px4[I],Py4[I],Px4[(I+1) Mod 4],Py4[(I+1) Mod 4]);
  End;
  DM_GRAD:Begin
   Line(DX0,DY0,CX,CY);
   Circle(DX0,DY0,3);
   Rectangle(CX-2,CY-2,CX+2,CY+2);
  End;
  DM_CREATE:Begin
   Case CurTool Of
    T_LINE:Line(DX0,DY0,CX,CY);
    T_RECT:Rectangle(DX0,DY0,CX,CY);
    T_ELLIPSE:Begin
     X1:=(DX0+CX) Div 2; Y1:=(DY0+CY) Div 2;
     X2:=Abs(CX-DX0) Div 2; Y2:=Abs(CY-DY0) Div 2;
     If(X2>0)and(Y2>0)Then Ellipse(X1,Y1,0,360,X2,Y2);
    End;
    T_POLYGON,T_STAR:Begin
     If(Abs(CX-DX0)>2)and(Abs(CY-DY0)>2)Then Begin
      O:=MakeRegular(S2WX((DX0+CX) Div 2),S2WY((DY0+CY) Div 2),
                     (Abs(CX-DX0)*500) Div Zoom,(Abs(CY-DY0)*500) Div Zoom,
                     PolySides,CurTool=T_STAR);
      BuildPoly(O,0,0);
      PolyOutlineXor;
      FreeObj(O);
     End;
    End;
   End;
  End;
 End;
 SetWriteMode(CopyPut);
 EndCanvas;
End;

{ Segment elastique pendant la construction d'une polyligne/courbe }
Procedure XorBuild(CX,CY:Integer);
Var I:Integer;
Begin
 If BuildN=0 Then Exit;
 BeginCanvas;
 SetWriteMode(XORPut);
 SetColor(15);
 For I:=0 To BuildN-2 Do
  Line(CL(W2SX(BuildPts[I].X)),CL(W2SY(BuildPts[I].Y)),
       CL(W2SX(BuildPts[I+1].X)),CL(W2SY(BuildPts[I+1].Y)));
 Line(CL(W2SX(BuildPts[BuildN-1].X)),CL(W2SY(BuildPts[BuildN-1].Y)),CX,CY);
 SetWriteMode(CopyPut);
 EndCanvas;
End;

Procedure ErasePreview;
Begin
 If PreviewOn Then Begin
  MouseOff;
  If Building Then Begin
   If CurTool=T_BEZIER Then XorBez(PrevX,PrevY) Else XorBuild(PrevX,PrevY);
  End Else XorShape(PrevX,PrevY);
  MouseOn;
  PreviewOn:=False;
 End;
End;

Procedure ShowPreviewAt(CX,CY:Integer);
Begin
 ErasePreview;
 MouseOff;
 If Building Then Begin
  If CurTool=T_BEZIER Then XorBez(CX,CY) Else XorBuild(CX,CY);
 End Else XorShape(CX,CY);
 MouseOn;
 PrevX:=CX; PrevY:=CY;
 PreviewOn:=True;
End;

{ ------------------------------------------------------------------ }
{ Creation d'objets                                                  }
{ ------------------------------------------------------------------ }

{ Applique le glisser (DX0,DY0) -> (CX,CY) comme axe du degrade des objets selectionnes }
Procedure ApplyGradDrag(CX,CY:Integer);
Var P:PObj;
    X1,Y1,X2,Y2:LongInt;
    W,H,MX,MY:Double;
    Th:Double;
    Any:Boolean;
Begin
 Th:=AngleOf(CX-DX0,CY-DY0);
 Any:=False;
 P:=ObjHead;
 While P<>NIL Do Begin
  If P^.Sel and CanFill(P)and(P^.Kind<>K_TEXT)Then Begin
   If Not Any Then Begin PushUndo; Any:=True; End;
   ObjBBox(P,X1,Y1,X2,Y2);
   W:=Abs(W2SX(X2)-W2SX(X1))+1;
   H:=Abs(W2SY(Y2)-W2SY(Y1))+1;
   If Not(P^.FillKind in [FK_GRADV,FK_GRADH,FK_RADIAL,FK_CONIC,FK_SQUARE])Then Begin
    P^.FillKind:=FK_GRADH;
    If P^.FillCol<0 Then P^.FillCol:=DefOut;
    If P^.FillCol<0 Then P^.FillCol:=0;
    If P^.FillCol=15 Then P^.FillCol2:=0 Else P^.FillCol2:=15;
   End;
   If(P^.FillKind=FK_GRADV)or(P^.FillKind=FK_GRADH)Then Begin
    P^.FillKind:=FK_GRADH;
    P^.GradAng:=Round(Th);
    { centre du degrade = milieu du glisser }
    MX:=(DX0+CX)/2; MY:=(DY0+CY)/2;
   End
    Else Begin
     MX:=DX0; MY:=DY0;
    End;
   P^.GradX:=Clamp(Round((MX-(W2SX(X1)+W2SX(X2))/2)/W*100),-100,100);
   P^.GradY:=Clamp(Round(-(MY-(W2SY(Y1)+W2SY(Y2))/2)/H*100),-100,100);
  End;
  P:=P^.Next;
 End;
 If Not Any Then StatusMsg:='S'#130'lectionnez un objet ferm'#130'.';
End;

Procedure CommitObject(O:PObj);
Begin
 DeselectAll;
 O^.Sel:=True;
 If Not AddObj(O)Then StatusMsg:='Nombre maximum d''objets atteint';
 NeedRedraw:=True;
End;

{ Cree l'objet courbe a partir des noeuds a poignees (Close : ferme le chemin) }
Procedure FinishBez(Close:Boolean);
Var O:PObj;
    I,N:Integer;
Begin
 ErasePreview;
 If BzN>=2 Then Begin
  PushUndo;
  N:=3*(BzN-1)+1;
  If Close Then N:=3*BzN+1;
  O:=NewObj(K_BEZIER,N);
  For I:=0 To BzN-1 Do Begin
   O^.Pts^[3*I]:=BzP[I];
   If 3*I+1<N Then O^.Pts^[3*I+1]:=BzO[I];
   If I>0 Then O^.Pts^[3*I-1]:=BzI[I];
  End;
  If Close Then Begin
   O^.Pts^[3*BzN-1]:=BzI[0];
   O^.Pts^[3*BzN]:=BzP[0];
   O^.Closed:=True;
   O^.FillKind:=DefFillKind;
   O^.FillCol:=DefFill;
   O^.FillCol2:=DefFill2;
   If DefFill<0 Then O^.FillKind:=FK_NONE;
  End;
  CommitObject(O);
 End;
 Building:=False;
 BuildN:=0;
 BzN:=0;
 NeedRedraw:=True;
End;

Procedure FinishBuild;
Var O:PObj;
    I:Integer;
Begin
 If CurTool=T_BEZIER Then Begin
  FinishBez(False);
  Exit;
 End;
 ErasePreview;
 If BuildN>=2 Then Begin
  PushUndo;
  If CurTool=T_CURVE Then O:=MakeSmoothCurve(BuildPts,BuildN)
  Else Begin
   O:=NewObj(K_POLYLINE,BuildN);
   For I:=0 To BuildN-1 Do O^.Pts^[I]:=BuildPts[I];
  End;
  CommitObject(O);
 End;
 Building:=False;
 BuildN:=0;
 NeedRedraw:=True;
End;

Procedure CancelBuild;
Begin
 ErasePreview;
 Building:=False;
 BuildN:=0;
 BzN:=0;
 NeedRedraw:=True;
End;

Procedure CreateFromDrag(CX,CY:Integer);
Var X1,Y1,X2,Y2,T:LongInt;
    O:PObj;
Begin
 If(Abs(CX-DX0)<3)and(Abs(CY-DY0)<3)Then Exit;
 X1:=SnapWX(S2WX(DX0)); Y1:=SnapWY(S2WY(DY0));
 X2:=SnapWX(S2WX(CX)); Y2:=SnapWY(S2WY(CY));
 If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
 If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
 PushUndo;
 O:=NIL;
 Case CurTool Of
  T_LINE:Begin
   O:=NewObj(K_LINE,2);
   O^.Pts^[0].X:=SnapWX(S2WX(DX0)); O^.Pts^[0].Y:=SnapWY(S2WY(DY0));
   O^.Pts^[1].X:=SnapWX(S2WX(CX)); O^.Pts^[1].Y:=SnapWY(S2WY(CY));
  End;
  T_RECT:Begin
   O:=NewObj(K_RECT,2);
   O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
   O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
   O^.Closed:=True;
  End;
  T_ELLIPSE:Begin
   O:=NewObj(K_ELLIPSE,2);
   O^.Pts^[0].X:=X1; O^.Pts^[0].Y:=Y1;
   O^.Pts^[1].X:=X2; O^.Pts^[1].Y:=Y2;
   O^.Closed:=True;
  End;
  T_POLYGON,T_STAR:
   O:=MakeRegular((X1+X2) Div 2,(Y1+Y2) Div 2,(X2-X1) Div 2,(Y2-Y1) Div 2,PolySides,CurTool=T_STAR);
 End;
 If O<>NIL Then CommitObject(O);
End;

Procedure CreateText(CX,CY:Integer);
Var S:String;
    O:PObj;
Begin
 S:='';
 If Not InputBox('Texte artistique','Texte :',S,60)Then Exit;
 If S='' Then Exit;
 PushUndo;
 O:=NewObj(K_TEXT,1);
 O^.Pts^[0].X:=SnapWX(S2WX(CX));
 O^.Pts^[0].Y:=SnapWY(S2WY(CY));
 O^.Txt:=S;
 O^.TextSize:=DefTextSize;
 If DefFill>=0 Then O^.FillCol:=DefFill Else O^.FillCol:=DefOut;
 If O^.FillCol<0 Then O^.FillCol:=0;
 O^.FillKind:=FK_SOLID;
 O^.OutCol:=-1;
 CommitObject(O);
End;

{ ------------------------------------------------------------------ }
{ Noeuds (outil Forme)                                               }
{ ------------------------------------------------------------------ }

Function HitNode(SX,SY:Integer;Var OI,NI:Integer):Boolean;
Var I,K:LongInt;
    O:PObj;
Begin
 HitNode:=False;
 For I:=ObjCount-1 DownTo 0 Do
  If ObjAt(I)^.Sel and(ObjAt(I)^.Kind<>K_TEXT)Then Begin
   O:=ObjAt(I);
   For K:=O^.N-1 DownTo 0 Do
    If(O^.Pts^[K].X<>BRK)and(Abs(SX-W2SX(O^.Pts^[K].X))<=5)and(Abs(SY-W2SY(O^.Pts^[K].Y))<=5)Then Begin
     OI:=I; NI:=K;
     HitNode:=True;
     Exit;
    End;
  End;
End;

Procedure MoveNode(OI,NI:Integer;WX,WY:LongInt);
Var O:PObj;
    DX,DY:LongInt;
Begin
 O:=ObjAt(OI);
 DX:=WX-O^.Pts^[NI].X;
 DY:=WY-O^.Pts^[NI].Y;
 O^.Pts^[NI].X:=WX;
 O^.Pts^[NI].Y:=WY;
 If(O^.Kind=K_BEZIER)and(NI Mod 3=0)Then Begin
  If(NI>0)and(O^.Pts^[NI-1].X<>BRK)Then Begin Inc(O^.Pts^[NI-1].X,DX); Inc(O^.Pts^[NI-1].Y,DY); End;
  If(NI<O^.N-1)and(O^.Pts^[NI+1].X<>BRK)Then Begin Inc(O^.Pts^[NI+1].X,DX); Inc(O^.Pts^[NI+1].Y,DY); End;
  If O^.Closed and(NI=0)and Not HasBrk(O)Then Begin
   O^.Pts^[O^.N-1].X:=WX; O^.Pts^[O^.N-1].Y:=WY;
   Inc(O^.Pts^[O^.N-2].X,DX); Inc(O^.Pts^[O^.N-2].Y,DY);
  End;
  If O^.Closed and(NI=O^.N-1)and Not HasBrk(O)Then Begin
   O^.Pts^[0].X:=WX; O^.Pts^[0].Y:=WY;
   Inc(O^.Pts^[1].X,DX); Inc(O^.Pts^[1].Y,DY);
  End;
 End;
End;

Procedure InsertNodeAt(SX,SY:Integer);
Var I,K,Best,Seg:Integer;
    O:PObj;
    D,BD:LongInt;
    P:Array[0..3] of TPt;
    L1,M,R2,L2,R1,S:TPt;
    J:Integer;
Begin
 O:=FirstSel;
 If(O=NIL)or(O^.Kind=K_TEXT)Then Exit;
 If(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)or(O^.Kind=K_BITMAP)Then Exit;
 If HasBrk(O)Then Exit;
 BD:=MaxLongInt;
 Seg:=-1;
 If O^.Kind=K_BEZIER Then Begin
  K:=0;
  I:=0;
  While K+3<=O^.N-1 Do Begin
   For J:=0 To 3 Do P[J]:=O^.Pts^[K+J];
   D:=Round(Sqrt(Sqr(SX-W2SX((P[0].X+3*P[1].X+3*P[2].X+P[3].X) Div 8))+
                 Sqr(SY-W2SY((P[0].Y+3*P[1].Y+3*P[2].Y+P[3].Y) Div 8))));
   If D<BD Then Begin BD:=D; Seg:=K; End;
   Inc(K,3);
  End;
  If(Seg<0)or(BD>60)Then Exit;
  PushUndo;
  For J:=0 To 3 Do P[J]:=O^.Pts^[Seg+J];
  L1.X:=(P[0].X+P[1].X) Div 2; L1.Y:=(P[0].Y+P[1].Y) Div 2;
  M.X:=(P[1].X+P[2].X) Div 2;  M.Y:=(P[1].Y+P[2].Y) Div 2;
  R2.X:=(P[2].X+P[3].X) Div 2; R2.Y:=(P[2].Y+P[3].Y) Div 2;
  L2.X:=(L1.X+M.X) Div 2;      L2.Y:=(L1.Y+M.Y) Div 2;
  R1.X:=(M.X+R2.X) Div 2;      R1.Y:=(M.Y+R2.Y) Div 2;
  S.X:=(L2.X+R1.X) Div 2;      S.Y:=(L2.Y+R1.Y) Div 2;
  If O^.N+3>7990 Then Exit;
  ObjSetN(O,O^.N+3);
  For J:=O^.N-1 DownTo Seg+7 Do O^.Pts^[J]:=O^.Pts^[J-3];
  O^.Pts^[Seg+1]:=L1; O^.Pts^[Seg+2]:=L2; O^.Pts^[Seg+3]:=S;
  O^.Pts^[Seg+4]:=R1; O^.Pts^[Seg+5]:=R2;
 End
  Else
 Begin
  K:=O^.N-2;
  If O^.Kind=K_POLY Then K:=O^.N-1;
  For I:=0 To K Do Begin
   J:=I+1;
   If J>=O^.N Then J:=0;
   D:=DistSeg(SX,SY,W2SX(O^.Pts^[I].X),W2SY(O^.Pts^[I].Y),W2SX(O^.Pts^[J].X),W2SY(O^.Pts^[J].Y));
   If D<BD Then Begin BD:=D; Seg:=I; End;
  End;
  If(Seg<0)or(BD>6)Then Exit;
  If O^.N+1>7990 Then Exit;
  PushUndo;
  ObjSetN(O,O^.N+1);
  For J:=O^.N-1 DownTo Seg+2 Do O^.Pts^[J]:=O^.Pts^[J-1];
  O^.Pts^[Seg+1].X:=S2WX(SX);
  O^.Pts^[Seg+1].Y:=S2WY(SY);
 End;
 Best:=0;
End;

Procedure DeleteNode;
Var O:PObj;
    I,K,A:LongInt;
Begin
 If(NodeObj<0)or(NodeObj>=ObjCount)Then Exit;
 O:=ObjAt(NodeObj);
 If NodeIdx<0 Then Exit;
 If HasBrk(O)Then Exit;
 If O^.Kind=K_BEZIER Then Begin
  If(NodeIdx Mod 3<>0)or(O^.N<=4)Then Exit;
  A:=NodeIdx-1;
  If NodeIdx=0 Then A:=0
   Else If NodeIdx=O^.N-1 Then A:=O^.N-3;
  PushUndo;
  O:=ObjAt(NodeObj);
  For I:=A To O^.N-4 Do O^.Pts^[I]:=O^.Pts^[I+3];
  Dec(O^.N,3);
 End
  Else
 Begin
  If((O^.Kind=K_POLY)and(O^.N<=3))or(O^.N<=2)or(O^.Kind=K_RECT)or(O^.Kind=K_ELLIPSE)or(O^.Kind=K_BITMAP)Then Exit;
  PushUndo;
  O:=ObjAt(NodeObj);
  For I:=NodeIdx To O^.N-2 Do O^.Pts^[I]:=O^.Pts^[I+1];
  Dec(O^.N);
 End;
 K:=0;
 NodeIdx:=-1;
 NeedRedraw:=True;
End;

{ ------------------------------------------------------------------ }
{ Menu contextuel                                                    }
{ ------------------------------------------------------------------ }

{ menu contextuel : le menu de la version DOS (Menus[POPUP_IDX]) devient
  un menu surgissant de PM }
Procedure OpenPopup(SX,SY:Integer;OnObject:Boolean);
Begin
 SetMenuTitle(POPUP_IDX,'');
 If OnObject Then Begin
  AddItem(POPUP_IDX,'Couper','Ctrl+X',CM_CUT);
  AddItem(POPUP_IDX,'Copier','Ctrl+C',CM_COPY);
  AddItem(POPUP_IDX,'Coller','Ctrl+V',CM_PASTE);
  AddItem(POPUP_IDX,'Dupliquer','Ctrl+D',CM_DUP);
  AddItem(POPUP_IDX,'Supprimer','Suppr',CM_DEL);
  AddSep(POPUP_IDX);
  AddItem(POPUP_IDX,'Premier plan','',CM_FRONT);
  AddItem(POPUP_IDX,'Arri'#138're-plan','',CM_BACK);
  AddSep(POPUP_IDX);
  AddItem(POPUP_IDX,'Grouper','Ctrl+G',CM_GROUP);
  AddItem(POPUP_IDX,'D'#130'grouper','Ctrl+U',CM_UNGROUP);
  AddItem(POPUP_IDX,'Convertir en courbes','',CM_TOCURVE);
  If CurTool=T_SHAPE Then Begin
   AddSep(POPUP_IDX);
   AddItem(POPUP_IDX,'Segment en ligne','',CM_N_LINE);
   AddItem(POPUP_IDX,'Segment en courbe','',CM_N_CURVE);
   AddItem(POPUP_IDX,'Noeud lisse','',CM_N_SMOOTH);
   AddItem(POPUP_IDX,'Noeud sym'#130'trique','',CM_N_SYM);
   AddItem(POPUP_IDX,'Casser au noeud','',CM_N_BREAK);
   AddItem(POPUP_IDX,'Fermer le chemin','',CM_N_CLOSE);
  End;
  AddSep(POPUP_IDX);
  AddItem(POPUP_IDX,'Remplissage uniforme...','',CM_FILL_SOLID);
  AddItem(POPUP_IDX,'Couleur du contour...','',CM_OUT_COLOR);
  AddItem(POPUP_IDX,'Ombre port'#130'e','',CM_SHADOW);
 End
  Else
 Begin
  AddItem(POPUP_IDX,'Coller','Ctrl+V',CM_PASTE);
  AddItem(POPUP_IDX,'Tout s'#130'lectionner','Ctrl+A',CM_SELALL);
  AddSep(POPUP_IDX);
  AddItem(POPUP_IDX,'Page enti'#138're','F4',CM_ZFIT);
  AddItem(POPUP_IDX,'Grille','',CM_GRID);
  AddItem(POPUP_IDX,'R'#138'gles','',CM_RULERS);
 End;
 { l'affichage en cours (selection) avant le menu }
 RedrawAll;
 ShowPopup(SX,SY);
End;

{ menus deroulants : ceux de PM (F10 ouvre la barre de menus) }
Procedure CloseMenu;
Begin
 MenuIdx:=-1;
 MenuItemSel:=-1;
End;

Procedure OpenMenu(Idx:Integer);
Begin
 MenuIdx:=-1;
End;

{ ------------------------------------------------------------------ }
{ Souris                                                             }
{ ------------------------------------------------------------------ }

Procedure UpdateCursorText(InCanvas:Boolean;CX,CY:Integer);
Begin
 If InCanvas Then CursorTxt:='X:'+MMStr(S2WX(CX))+' Y:'+MMStr(S2WY(CY))
  Else CursorTxt:='';
 If CursorTxt<>LastCursorTxt Then Begin
  LastCursorTxt:=CursorTxt;
  RefreshStatus;
 End;
End;

Procedure StartDrag(Mode,CX,CY:Integer);
Var X1,Y1,X2,Y2:LongInt;
Begin
 DragMode:=Mode;
 DX0:=CX; DY0:=CY; DCX:=CX; DCY:=CY;
 If SelBBox(X1,Y1,X2,Y2)Then Begin
  OBX1:=X1; OBY1:=Y1; OBX2:=X2; OBY2:=Y2;
 End;
 PreviewOn:=False;
End;

Procedure ScrollTo(Horiz:Boolean;Pos:Integer);
Var T1,T2,Tr:Integer;
    VW,VH,Range,View:LongInt;
Begin
 ScrollThumb(Horiz,T1,T2,Tr);
 ViewWorld(VW,VH);
 If Horiz Then Begin Range:=PageW+3000; View:=VW; End
          Else Begin Range:=PageH+3000; View:=VH; End;
 If Tr-(T2-T1)<=0 Then Exit;
 Pos:=Integer(Clamp(Pos,0,Tr-(T2-T1)));
 If Horiz Then OrgX:=-1500+(LongInt(Pos)*(Range-View)) Div (Tr-(T2-T1))
          Else OrgY:=-1500+(LongInt(Pos)*(Range-View)) Div (Tr-(T2-T1));
 ClampView;
End;

Procedure EndDrag(CX,CY:Integer);
Var DXw,DYw,NX1,NY1,NX2,NY2:LongInt;
    I:LongInt;
    X1,Y1,X2,Y2,T:Integer;
    HDeg,VDeg:Double;
    A,B,C,D:LongInt;
Begin
 ErasePreview;
 Case DragMode Of
  DM_ROT:Begin
   If Abs(RotDeltaFor(CX,CY))>=0.5 Then RotateSel(RotDeltaFor(CX,CY));
  End;
  DM_SKEW:Begin
   SkewDeltaFor(CX,CY,HDeg,VDeg);
   If(Abs(HDeg)>=0.5)or(Abs(VDeg)>=0.5)Then SkewSel(HDeg,VDeg);
  End;
  DM_GRAD:If(Abs(CX-DX0)>=4)or(Abs(CY-DY0)>=4)Then ApplyGradDrag(CX,CY);
  DM_BEZ:Begin
   If(BzN>0)and(Abs(CX-DX0)<3)and(Abs(CY-DY0)<3)Then Begin
    BzO[BzN-1]:=BzP[BzN-1];
    BzI[BzN-1]:=BzP[BzN-1];
   End;
  End;
  DM_MOVE:Begin
   If(Abs(CX-DX0)<=3)and(Abs(CY-DY0)<=3)Then Begin DXw:=0; DYw:=0; End
    Else MoveDeltaFor(CX,CY,DXw,DYw);
   If(DXw=0)and(DYw=0)and WasSel Then RotMode:=Not RotMode;
   If(DXw<>0)or(DYw<>0)Then Begin
    PushUndo;
    For I:=0 To ObjCount-1 Do If ObjAt(I)^.Sel Then ObjMove(ObjAt(I),DXw,DYw);
   End;
  End;
  DM_SIZE:Begin
   SizeBoxFor(CX,CY,NX1,NY1,NX2,NY2);
   If(NX1<>OBX1)or(NY1<>OBY1)or(NX2<>OBX2)or(NY2<>OBY2)Then Begin
    PushUndo;
    For I:=0 To ObjCount-1 Do
     If ObjAt(I)^.Sel Then Begin
      If OBX2-OBX1=0 Then ObjScale(ObjAt(I),OBX1,OBY1,1,1,NY2-NY1,Max(1,OBY2-OBY1))
      Else If OBY2-OBY1=0 Then ObjScale(ObjAt(I),OBX1,OBY1,NX2-NX1,OBX2-OBX1,1,1)
      Else ObjScale(ObjAt(I),OBX1,OBY1,NX2-NX1,OBX2-OBX1,NY2-NY1,OBY2-OBY1);
      ObjMove(ObjAt(I),NX1-OBX1,NY1-OBY1);
     End;
   End;
  End;
  DM_MARQUEE:Begin
   X1:=DX0; Y1:=DY0; X2:=CX; Y2:=CY;
   If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
   If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
   If(X2-X1>3)or(Y2-Y1>3)Then Begin
    A:=S2WX(X1); B:=S2WY(Y1); C:=S2WX(X2); D:=S2WY(Y2);
    DeselectAll;
    For I:=0 To ObjCount-1 Do Begin
     ObjBBox(ObjAt(I),NX1,NY1,NX2,NY2);
     If ObjPickable(ObjAt(I))and(NX1>=A)and(NX2<=C)and(NY1>=B)and(NY2<=D)Then SelectIndex(I);
    End;
   End;
  End;
  DM_ZBOX:Begin
   X1:=DX0; Y1:=DY0; X2:=CX; Y2:=CY;
   If X1>X2 Then Begin T:=X1; X1:=X2; X2:=T; End;
   If Y1>Y2 Then Begin T:=Y1; Y1:=Y2; Y2:=T; End;
   If(X2-X1>4)and(Y2-Y1>4)Then ZoomRect(S2WX(X1),S2WY(Y1),S2WX(X2),S2WY(Y2))
    Else ZoomAt(CX,CY,2,1);
  End;
  DM_CREATE:CreateFromDrag(CX,CY);
  DM_GUIDE:Begin
   { un repere rejete sur la regle est supprime }
   If(GuideDrag>=0)and(GuideDrag<GuideN)Then
    If(GuideHor[GuideDrag]and(GDY<0))or(Not GuideHor[GuideDrag]and(GDX<0))Then Begin
     For I:=GuideDrag To GuideN-2 Do Begin
      GuideHor[I]:=GuideHor[I+1];
      GuidePos[I]:=GuidePos[I+1];
     End;
     Dec(GuideN);
    End;
   Modified:=True;
   GuideDrag:=-1;
  End;
 End;
 DragMode:=DM_NONE;
 NeedRedraw:=True;
End;

Procedure DragStep(CX,CY:Integer);
Var T1,T2,Tr:Integer;
    VW,VH:LongInt;
Begin
 Case DragMode Of
  DM_PAN:Begin
   OrgX:=OrgX-(LongInt(CX-DCX)*1000) Div Zoom;
   OrgY:=OrgY-(LongInt(CY-DCY)*1000) Div Zoom;
   ClampView;
   DCX:=CX; DCY:=CY;
   NeedRedraw:=True;
  End;
  DM_NODE:Begin
   If(CX<>DCX)or(CY<>DCY)Then Begin
    If Not NodeUndone Then Begin
     PushUndo;
     NodeUndone:=True;
    End;
    MoveNode(NodeObj,NodeIdx,SnapWX(S2WX(CX)),SnapWY(S2WY(CY)));
    DCX:=CX; DCY:=CY;
    NeedRedraw:=True;
   End;
  End;
  DM_BEZ:Begin
   If BzN>0 Then Begin
    BzO[BzN-1].X:=SnapWX(S2WX(CX));
    BzO[BzN-1].Y:=SnapWY(S2WY(CY));
    BzI[BzN-1].X:=2*BzP[BzN-1].X-BzO[BzN-1].X;
    BzI[BzN-1].Y:=2*BzP[BzN-1].Y-BzO[BzN-1].Y;
   End;
   ShowPreviewAt(CX,CY);
   DCX:=CX; DCY:=CY;
  End;
  DM_GUIDE:Begin
   GDX:=CX;
   GDY:=CY;
   If(GuideDrag>=0)and(GuideDrag<GuideN)Then Begin
    If GuideHor[GuideDrag]Then GuidePos[GuideDrag]:=S2WY(CY)
     Else GuidePos[GuideDrag]:=S2WX(CX);
   End;
   NeedRedraw:=True;
  End;
  DM_SCROLLH:Begin
   ScrollTo(True,MX-CanvasX-1-ScrollGrab);
   NeedRedraw:=True;
  End;
  DM_SCROLLV:Begin
   ScrollTo(False,MY-CanvasY-1-ScrollGrab);
   NeedRedraw:=True;
  End;
 Else
  If(CX<>DCX)or(CY<>DCY)or Not PreviewOn Then Begin
   ShowPreviewAt(CX,CY);
   DCX:=CX; DCY:=CY;
  End;
 End;
 T1:=0; T2:=0; Tr:=0; VW:=0; VH:=0;
End;

Function HitGuide(CX,CY:Integer):Integer;
Var I:Integer;
Begin
 HitGuide:=-1;
 If Not ShowGuides Then Exit;
 For I:=GuideN-1 DownTo 0 Do Begin
  If GuideHor[I]Then Begin
   If Abs(W2SY(GuidePos[I])-CY)<=3 Then Begin HitGuide:=I; Exit; End;
  End
   Else If Abs(W2SX(GuidePos[I])-CX)<=3 Then Begin HitGuide:=I; Exit; End;
 End;
End;

Procedure CanvasPress(CX,CY:Integer);
Var H,I,OI,NI:Integer;
    NowT:LongInt;
    Dbl:Boolean;
    O:PObj;
Begin
 NowT:=Ticks;
 Dbl:=(Abs(NowT-LastClickT)<40)and(Abs(CX-LastClickX)<5)and(Abs(CY-LastClickY)<5);
 LastClickT:=NowT;
 LastClickX:=CX;
 LastClickY:=CY;
 Case CurTool Of
  T_PICK:Begin
   H:=HitHandle(CX,CY);
   If H>0 Then Begin
    HandleSel:=H;
    If RotMode Then Begin
     If H In [1,3,5,7] Then StartDrag(DM_ROT,CX,CY) Else StartDrag(DM_SKEW,CX,CY);
    End
     Else StartDrag(DM_SIZE,CX,CY);
   End
    Else
   Begin
    I:=HitObject(CX,CY);
    If I>=0 Then Begin
     If Dbl and(ObjAt(I)^.Kind=K_TEXT)Then Begin
      DeselectAll;
      SelectIndex(I);
      EditText;
      NeedRedraw:=True;
      Exit;
     End;
     WasSel:=ObjAt(I)^.Sel;
     If Not WasSel Then Begin
      RotMode:=False;
      DeselectAll;
      SelectIndex(I);
      NeedRedraw:=True;
      RedrawAll;
      NeedRedraw:=False;
     End;
     StartDrag(DM_MOVE,CX,CY);
    End
     Else
    Begin
     If SelCount>0 Then Begin
      DeselectAll;
      NeedRedraw:=True;
      RedrawAll;
      NeedRedraw:=False;
     End;
     GuideDrag:=HitGuide(CX,CY);
     If GuideDrag>=0 Then Begin
      GDX:=CX;
      GDY:=CY;
      StartDrag(DM_GUIDE,CX,CY);
     End
      Else Begin
       RotMode:=False;
       StartDrag(DM_MARQUEE,CX,CY);
      End;
    End;
   End;
  End;
  T_SHAPE:Begin
   If HitNode(CX,CY,OI,NI)Then Begin
    NodeObj:=OI; NodeIdx:=NI;
    NodeUndone:=False;
    StartDrag(DM_NODE,CX,CY);
   End
    Else
   Begin
    I:=HitObject(CX,CY);
    If I>=0 Then Begin
     If Dbl and ObjAt(I)^.Sel Then Begin
      InsertNodeAt(CX,CY);
      NeedRedraw:=True;
     End
      Else Begin
       DeselectAll;
       SelectIndex(I);
       NodeObj:=-1; NodeIdx:=-1;
       NeedRedraw:=True;
      End;
    End
     Else Begin
      DeselectAll;
      NeedRedraw:=True;
     End;
   End;
  End;
  T_ZOOM:StartDrag(DM_ZBOX,CX,CY);
  T_HAND:StartDrag(DM_PAN,CX,CY);
  T_LINE,T_RECT,T_ELLIPSE,T_POLYGON,T_STAR:StartDrag(DM_CREATE,CX,CY);
  T_TEXT:CreateText(CX,CY);
  T_FILLI:Begin
   I:=HitObject(CX,CY);
   If(I>=0)and Not ObjAt(I)^.Sel Then Begin
    DeselectAll;
    SelectIndex(I);
    NeedRedraw:=True;
    RedrawAll;
    NeedRedraw:=False;
   End;
   StartDrag(DM_GRAD,CX,CY);
  End;
  T_BEZIER:Begin
   If Not Building Then Begin
    Building:=True;
    BuildN:=0;
    BzN:=0;
   End;
   ErasePreview;
   If Dbl and(BzN>=2)Then FinishBez(False)
    Else
   If(BzN>=3)and(Abs(CX-W2SX(BzP[0].X))<6)and(Abs(CY-W2SY(BzP[0].Y))<6)Then FinishBez(True)
    Else
   If BzN<95 Then Begin
    BzP[BzN].X:=SnapWX(S2WX(CX));
    BzP[BzN].Y:=SnapWY(S2WY(CY));
    BzO[BzN]:=BzP[BzN];
    BzI[BzN]:=BzP[BzN];
    Inc(BzN);
    BuildN:=BzN;
    StartDrag(DM_BEZ,CX,CY);
   End;
  End;
  T_POLYLINE,T_CURVE:Begin
   If Not Building Then Begin
    Building:=True;
    BuildN:=0;
   End;
   ErasePreview;
   If Dbl and(BuildN>=1)Then Begin
    FinishBuild;
   End
    Else
   If BuildN<299 Then Begin
    BuildPts[BuildN].X:=SnapWX(S2WX(CX));
    BuildPts[BuildN].Y:=SnapWY(S2WY(CY));
    Inc(BuildN);
    ShowPreviewAt(CX,CY);
   End;
  End;
 End;
 O:=NIL;
End;

Procedure ChooseTool(T:Integer);
Begin
 If Building Then CancelBuild;
 RotMode:=False;
 CurTool:=T;
 NeedRedraw:=True;
End;

{ clic dans la fenetre de dessin : regles (reperes) ou page ; les menus,
  les boutons, la palette et les barres de defilement sont des controles
  de PM (file de commandes) }
Procedure HandlePress(RightBtn:Boolean);
Var CX,CY,I:Integer;
    InCanvas:Boolean;
Begin
 CX:=MX-CanvasX;
 CY:=MY-CanvasY;
 InCanvas:=(CX>=0)and(CY>=0)and(CX<CanvasW)and(CY<CanvasH);
 StatusMsg:='';
 If RightBtn Then Begin
  If InCanvas Then Begin
   Case CurTool Of
    T_POLYLINE,T_CURVE,T_BEZIER:Begin
     If Building Then FinishBuild;
    End;
    T_ZOOM:Begin
     ZoomAt(CX,CY,1,2);
     NeedRedraw:=True;
    End;
   Else Begin
    I:=HitObject(CX,CY);
    If I>=0 Then Begin
     If Not ObjAt(I)^.Sel Then Begin
      DeselectAll;
      SelectIndex(I);
     End;
     OpenPopup(MX,MY,True);
    End
     Else OpenPopup(MX,MY,False);
   End;
   End;
  End;
  Exit;
 End;
 { Regles : on en tire un repere }
 If ShowRulers and(GuideN<GUIDE_MAX)Then Begin
  If InRect(MX,MY,CanvasX,CanvasY-RULER_SIZE,CanvasW,RULER_SIZE)Then Begin
   GuideHor[GuideN]:=True;
   GuidePos[GuideN]:=S2WY(0);
   GuideDrag:=GuideN;
   Inc(GuideN);
   ShowGuides:=True;
   GDX:=0; GDY:=-1;
   StartDrag(DM_GUIDE,CX,0);
   NeedRedraw:=True;
   Exit;
  End;
  If InRect(MX,MY,CanvasX-RULER_SIZE,CanvasY,RULER_SIZE,CanvasH)Then Begin
   GuideHor[GuideN]:=False;
   GuidePos[GuideN]:=S2WX(0);
   GuideDrag:=GuideN;
   Inc(GuideN);
   ShowGuides:=True;
   GDX:=-1; GDY:=0;
   StartDrag(DM_GUIDE,0,CY);
   NeedRedraw:=True;
   Exit;
  End;
 End;
 If InCanvas Then CanvasPress(CX,CY);
End;

Procedure HandleMouse;
Var L,R,LP,RP:Boolean;
    CX,CY:Integer;
    InCanvas:Boolean;
Begin
 L:=(MB And 1)<>0;
 R:=(MB And 2)<>0;
 LP:=L And((OldMB And 1)=0);
 RP:=R And((OldMB And 2)=0);
 CX:=MX-CanvasX;
 CY:=MY-CanvasY;
 InCanvas:=(CX>=0)and(CY>=0)and(CX<CanvasW)and(CY<CanvasH);
 If DragMode<>DM_NONE Then Begin
  If L Then Begin
   If InCanvas or(DragMode>=DM_PAN)Then DragStep(CX,CY)
    Else DragStep(Integer(Clamp(CX,0,CanvasW-1)),Integer(Clamp(CY,0,CanvasH-1)));
  End
   Else Begin
    EndDrag(Integer(Clamp(DCX,0,CanvasW-1)),Integer(Clamp(DCY,0,CanvasH-1)));
   End;
  Exit;
 End;
 UpdateCursorText(InCanvas,CX,CY);
 If LP Then HandlePress(False)
  Else If RP Then HandlePress(True)
  Else
 If Building and InCanvas Then Begin
  If(CX<>PrevX)or(CY<>PrevY)or Not PreviewOn Then ShowPreviewAt(CX,CY);
 End;
End;

{ ------------------------------------------------------------------ }
{ Clavier                                                            }
{ ------------------------------------------------------------------ }

Procedure Nudge(DX,DY:LongInt);
Var I:LongInt;
Begin
 PushUndo;
 For I:=0 To ObjCount-1 Do If ObjAt(I)^.Sel Then ObjMove(ObjAt(I),DX,DY);
 NeedRedraw:=True;
End;

Procedure ScrollView(DX,DY:Integer);
Begin
 OrgX:=OrgX+(LongInt(DX)*30*1000) Div Zoom;
 OrgY:=OrgY+(LongInt(DY)*30*1000) Div Zoom;
 ClampView;
 NeedRedraw:=True;
End;

Procedure HandleKey;
Var K:Char;
    Ext:Boolean;
    Step:LongInt;
Begin
 K:=GetKey(Ext);
 StatusMsg:='';
 If Building Then Begin
  If(K=#13)and Not Ext Then Begin FinishBuild; Exit; End;
  If(K=#27)and Not Ext Then Begin CancelBuild; Exit; End;
  If(K=#8)and Not Ext Then Begin
   ErasePreview;
   If BuildN>0 Then Dec(BuildN);
   If CurTool=T_BEZIER Then BzN:=BuildN;
   If BuildN=0 Then Building:=False;
   Exit;
  End;
 End;
 If Ext Then Begin
  Step:=10;
  Case K Of
   #83:If(CurTool=T_SHAPE)and(NodeIdx>=0)Then DeleteNode
        Else DoCommand(CM_DEL);
   #72:If SelCount>0 Then Nudge(0,-Step) Else ScrollView(0,-1);
   #80:If SelCount>0 Then Nudge(0,Step) Else ScrollView(0,1);
   #75:If SelCount>0 Then Nudge(-Step,0) Else ScrollView(-1,0);
   #77:If SelCount>0 Then Nudge(Step,0) Else ScrollView(1,0);
   #73:DoCommand(CM_FWD);
   #81:DoCommand(CM_BWD);
   #132:DoCommand(CM_FRONT);
   #118:DoCommand(CM_BACK);
   #59:DoCommand(CM_HELPKEYS);
   #60:DoCommand(CM_ZSEL);
   #61:DoCommand(CM_Z100);
   #62:DoCommand(CM_ZFIT);
   #66:DoCommand(CM_TEXT_EDIT);
   #67:DoCommand(CM_PREVIEW);
   #68:OpenMenu(0);
   #45:DoCommand(CM_QUIT);
  End;
  Exit;
 End;
 Case K Of
  #14:DoCommand(CM_NEW);
  #15:DoCommand(CM_OPEN);
  #19:DoCommand(CM_SAVE);
  #26:DoCommand(CM_UNDO);
  #25:DoCommand(CM_REDO);
  #24:DoCommand(CM_CUT);
  #3:DoCommand(CM_COPY);
  #22:DoCommand(CM_PASTE);
  #4:DoCommand(CM_DUP);
  #1:DoCommand(CM_SELALL);
  #7:DoCommand(CM_GROUP);
  #21:DoCommand(CM_UNGROUP);
  #17:DoCommand(CM_TOCURVE);
  #18:DoCommand(CM_ROT90);
  #9:DoCommand(CM_SELNEXT);
  #27:Begin
   DeselectAll;
   NeedRedraw:=True;
  End;
  '+','=':DoCommand(CM_ZIN);
  '-','_':DoCommand(CM_ZOUT);
  '[':DoCommand(CM_ROT_L);
  ']':DoCommand(CM_ROT_R);
  'p','P':ChooseTool(T_PICK);
  'n','N':ChooseTool(T_SHAPE);
  'z','Z':ChooseTool(T_ZOOM);
  'h','H':ChooseTool(T_HAND);
  'l','L':ChooseTool(T_LINE);
  'y','Y':ChooseTool(T_POLYLINE);
  'b','B':ChooseTool(T_CURVE);
  'r','R':ChooseTool(T_RECT);
  'e','E':ChooseTool(T_ELLIPSE);
  'g','G':ChooseTool(T_POLYGON);
  's','S':ChooseTool(T_STAR);
  't','T':ChooseTool(T_TEXT);
  'k','K':ChooseTool(T_BEZIER);
  'f','F':ChooseTool(T_FILLI);
 End;
End;

{ ------------------------------------------------------------------ }
{ OS2-Zero : boucle principale et demarrage sous PM                   }
{ ------------------------------------------------------------------ }

{ commande de la file (menus, boutons, palette, barres de defilement) }
Procedure RunCmd(C:LongInt);
Begin
 If C=-1 Then Begin
  Running:=False;
  Exit;
 End;
 NeedRedraw:=True;
 If C>=CMD_PALOUT Then Begin
  StatusMsg:='';
  ApplyOutColor(C-CMD_PALOUT-1);
 End
  Else If C>=CMD_PALFILL Then Begin
   StatusMsg:='';
   ApplyFillColor(C-CMD_PALFILL-1);
  End
  Else If C>=CMD_VPOS Then ScrollTo(False,C-CMD_VPOS)
  Else If C>=CMD_HPOS Then ScrollTo(True,C-CMD_HPOS)
  Else If C>=CMD_VLINE Then Begin
   Case C-CMD_VLINE Of
    0:ScrollView(0,-1);
    1:ScrollView(0,1);
    2:ScrollView(0,-(CanvasH Div 40));
    3:ScrollView(0,CanvasH Div 40);
   End;
  End
  Else If C>=CMD_HLINE Then Begin
   Case C-CMD_HLINE Of
    0:ScrollView(-1,0);
    1:ScrollView(1,0);
    2:ScrollView(-(CanvasW Div 40),0);
    3:ScrollView(CanvasW Div 40,0);
   End;
  End
  Else If C>=CMD_EF0 Then ApplyField(C-CMD_EF0)
  Else If C>=CMD_TOOL0 Then ChooseTool(C-CMD_TOOL0)
  Else DoCommand(C);
End;

Procedure MainLoop;
Var C:LongInt;
Begin
 Running:=True;
 NeedRedraw:=True;
 OldMB:=0;
 While Running Do Begin
  PollMouse;
  HandleMouse;
  While KeyPressed And Running Do HandleKey;
  While Running And(DragMode=DM_NONE)And CmdPop(C)Do RunCmd(C);
  If NeedRedraw Then Begin
   NeedRedraw:=False;
   RedrawAll;
  End;
  FlushScreen;
  OldMB:=MB;
  If(MB=0)and(CmdH=CmdT)and(KeyH=KeyT)Then Dummy:=DosSleep(8);
 End;
End;

Procedure RunInteractive;
Var FileArg:String;
    I:Integer;
    Fl,Sw,Sh:LongInt;
    Rc:Array[0..3] of LongInt;
Begin
 Hab:=WinInitialize(0);
 Hmq:=WinCreateMsgQueue(Hab,256);
 Sw:=WinQuerySysValue(HWND_DESKTOP,20);
 Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 If Sw<640 Then Sw:=640;
 If Sh<480 Then Sh:=480;
 FbMaxW:=Sw; FbMaxH:=Sh;
 GetMem(Fb,FbMaxW*FbMaxH);
 FillChar(Fb^,FbMaxW*FbMaxH,CANVAS_BG);
 FbW:=FbMaxW; FbH:=FbMaxH;
 InitBmi;
 ApplyPalette;
 CaptureGlyphs;
 GfxReady:=True;
 TargetMain;
 SetLineStyle(SolidLn,0,NormWidth);
 SetWriteMode(CopyPut);
 DirtyX1:=-1;
 InitIconBar;
 InitMenus;
 CurTool:=T_PICK;
 DragMode:=DM_NONE;
 Building:=False;
 BuildN:=0;
 NodeObj:=-1;
 NodeIdx:=-1;
 CursorTxt:='';
 LastCursorTxt:='';
 StatusMsg:='';
 PasteN:=0;
 Zoom:=100;
 Dummy:=WinRegisterClass(Hab,OsZ('CORELDRW'),LongInt(@ClientProc),0,0);
 Dummy:=WinRegisterClass(Hab,OsZ('CDRWCANV'),LongInt(@CanvasProc),0,0);
 Dummy:=WinRegisterClass(Hab,OsZ('CDRWPAL'),LongInt(@PalProc),0,0);
 Fl:=FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
 Client:=0;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),OsZ('CORELDRW'),OsZ2('CorailDRAW'),0,0,0,
   LongInt(@Client));
 BuildMenuBar;
 Dummy:=WinCreateMenu(Frame,LongInt(@MenuT));
 CreateControls;
 Dummy:=WinSetWindowPos(Frame,HWND_TOP,0,0,Sw,Sh,SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy:=WinQueryWindowRect(Client,LongInt(@Rc));
 CW:=Rc[2]; CH:=Rc[3];
 Layout;
 ZoomFit;
 { premier argument qui n'est pas une option : le fichier a ouvrir }
 FileArg:='';
 For I:=1 To ParamCount Do
  If(FileArg='')and(Copy(ParamStr(I),1,1)<>'-')and(Copy(ParamStr(I),1,1)<>'/')Then FileArg:=ParamStr(I);
 If FileArg<>'' Then Begin
  If FileExists(FileArg)Then Begin
   If LoadAny(FileArg)Then Begin
    If(ExtOf(FileArg)='.WPG')or FromCorel Then DocName:=''
                                 Else DocName:=FExpand(FileArg);
    Modified:=False;
    ZoomAll;
   End;
  End;
 End;
 Dummy:=WinSetFocus(HWND_DESKTOP,Canv);
 RedrawAll;
 MainLoop;
 Dummy:=WinDestroyWindow(Frame);
End;

{ ------------------------------------------------------------------ }
{ Essais (/TEST, resultats sur le port serie COM1)                   }
{ ------------------------------------------------------------------ }

Var
 TOk,TBad:Integer;
 TDir:String;

Procedure TFail(S:String);
Begin
 Inc(TBad);
 LogCom('  erreur : '+S);
End;

Procedure TVerdict(N:Integer;S:String);
Begin
 If TBad=0 Then Begin
  Inc(TOk);
  LogCom('TEST'+IStr(N)+' OK '+S);
 End
  Else LogCom('TEST'+IStr(N)+' ECHEC '+S+' ('+IStr(TBad)+' erreurs)');
 TBad:=0;
End;

Function TSize(Const Nm:String):LongInt;
Var F:File;
Begin
 TSize:=-1;
 Assign(F,Nm);
 {$I-}Reset(F,1);{$I+}
 If IOResult<>0 Then Exit;
 TSize:=FileSize(F);
 Close(F);
End;

Procedure TSelAll;
Var I:LongInt;
Begin
 For I:=0 To ObjCount-1 Do ObjAt(I)^.Sel:=True;
End;

{ points de l'image (zone de la page) differents du fond }
Function TCountInk(Bg:Integer):LongInt;
Var X,Y,N:LongInt;
Begin
 N:=0;
 For Y:=CanvasY To CanvasY+CanvasH-1 Do
  For X:=CanvasX To CanvasX+CanvasW-1 Do
   If(Fb^[(FbMaxH-1-Y)*FbMaxW+X]<>Bg)and(Fb^[(FbMaxH-1-Y)*FbMaxW+X]<>CANVAS_BG)Then Inc(N);
 TCountInk:=N;
End;

Function TColors(X1,Y1,X2,Y2:LongInt):Integer;
Var Seen:Array[0..255] of Boolean;
    X,Y,N:LongInt;
Begin
 FillChar(Seen,SizeOf(Seen),0);
 N:=0;
 For Y:=Y1 To Y2 Do
  For X:=X1 To X2 Do
   If Not Seen[Fb^[(FbMaxH-1-Y)*FbMaxW+X]]Then Begin
    Seen[Fb^[(FbMaxH-1-Y)*FbMaxW+X]]:=True;
    Inc(N);
   End;
 TColors:=N;
End;

Procedure RunTests;
Const Exts:Array[0..6] of String[4]=('.SVG','.PDF','.EPS','.DXF','.WMF','.BMP','.PNG');
      FKs:Array[0..6] of Byte=(FK_SOLID,FK_GRADV,FK_GRADH,FK_PATTERN,FK_RADIAL,FK_CONIC,FK_SQUARE);
Var K,N,N2,I,J,M:LongInt;
    S,Used,T:String;
    F:File;
    Sum,Tot:LongInt;
    Save:PFbBuf;
    X1,Y1,X2,Y2:LongInt;
Begin
 TOk:=0; TBad:=0;
 LogCom('CORELDRW /TEST : CorailDRAW');
 { repertoire d'essai : le disque virtuel D: s'il existe, sinon le repertoire courant }
 TDir:='D:\';
 Assign(F,TDir+'CDRWTEST.TMP');
 {$I-}Rewrite(F,1);{$I+}
 If IOResult=0 Then Begin Close(F); {$I-}Erase(F);{$I+} If IOResult<>0 Then ; End
  Else TDir:='';
 { image de 640 x 480 pour les essais de rendu (sans fenetre) }
 FbMaxW:=640; FbMaxH:=480;
 GetMem(Fb,FbMaxW*FbMaxH);
 FillChar(Fb^,FbMaxW*FbMaxH,0);
 FbW:=600; FbH:=420;
 ScreenW:=FbW; ScreenH:=FbH;
 CanvasX:=RULER_SIZE; CanvasY:=RULER_SIZE;
 CanvasW:=FbW-RULER_SIZE; CanvasH:=FbH-RULER_SIZE;
 InitBmi;
 ApplyPalette;
 CaptureGlyphs;
 GfxReady:=True;
 TargetMain;
 SetLineStyle(SolidLn,0,NormWidth);
 SetWriteMode(CopyPut);
 DirtyX1:=-1;

 { TEST1 : les quatre exemples enregistres en CDR puis relus }
 Tot:=0;
 For K:=0 To 3 Do Begin
  Case K Of
   0:SampleLogo;
   1:SampleShapes;
   2:SampleFills;
  Else SampleCard;
  End;
  N:=ObjCount;
  Tot:=Tot+N;
  If Not SaveCDR(TDir+'CDRWT.CDR')Then TFail('enregistrement CDR de l''exemple '+IStr(K));
  NewDocument;
  If Not LoadAny(TDir+'CDRWT.CDR')Then TFail('relecture CDR de l''exemple '+IStr(K))
   Else If ObjCount<>N Then TFail('exemple '+IStr(K)+' : '+IStr(ObjCount)+' objets relus sur '+IStr(N));
 End;
 TVerdict(1,'4 dessins enregistres et relus en CDR ('+IStr(Tot)+' objets)');

 { TEST2 : exportations, puis CorelDRAW 9 ecrit et relu }
 SampleFills;
 N:=ObjCount;
 S:='';
 For K:=0 To 6 Do Begin
  ExpMode:=0;
  { images : une petite page (le disque virtuel D: fait 4 Mo) }
  If K=5 Then Begin PageW:=500; PageH:=400; End;
  If Not SaveAny(TDir+'CDRWT'+Exts[K])Then TFail('exportation '+Exts[K])
   Else Begin
    I:=TSize(TDir+'CDRWT'+Exts[K]);
    If I<=0 Then TFail('fichier '+Exts[K]+' vide') Else S:=S+' '+Copy(Exts[K],2,3)+':'+IStr(I);
   End;
  Assign(F,TDir+'CDRWT'+Exts[K]);
  {$I-}Erase(F);{$I+}
  If IOResult<>0 Then ;
 End;
 If Not SaveFiltered(TDir+'CDRWT9.CDR',False)Then TFail('exportation CorelDRAW 9')
  Else Begin
   NewDocument;
   If Not LoadAny(TDir+'CDRWT9.CDR')Then TFail('relecture CorelDRAW 9')
    Else If ObjCount<N-2 Then TFail('CorelDRAW 9 : '+IStr(ObjCount)+' objets relus sur '+IStr(N));
  End;
 TVerdict(2,'exportations'+S+', CDR 9 relu ('+IStr(ObjCount)+' objets)');

 { TEST3 : outils de formes, annulation }
 NewDocument;
 SRect(200,200,800,800,0,12,10);
 SRect(500,500,1100,1100,0,9,10);
 TSelAll;
 BoolSel(0);
 If ObjCount<>1 Then TFail('soudure : '+IStr(ObjCount)+' objets');
 DoUndo;
 If ObjCount<>2 Then TFail('annuler la soudure : '+IStr(ObjCount)+' objets');
 TSelAll;
 BoolSel(1);
 If ObjCount<>1 Then TFail('intersection : '+IStr(ObjCount)+' objets')
  Else Begin
   SelBBox(X1,Y1,X2,Y2);
   If(Abs(X1-500)>5)or(Abs(X2-800)>5)Then TFail('intersection : '+IStr(X1)+'..'+IStr(X2));
  End;
 DoUndo;
 TSelAll;
 N:=ObjCount;
 BlendSel(5,0);
 N2:=ObjCount;
 If N2<N+5 Then TFail('melange : '+IStr(N2)+' objets');
 DeselectAll;
 SelectIndex(0);
 ContourSel(3,50);
 If ObjCount<N2+3 Then TFail('contour : '+IStr(ObjCount)+' objets');
 DeselectAll;
 SelectIndex(0);
 SelBBox(X1,Y1,X2,Y2);
 RotateSel(45);
 SelBBox(I,J,K,M);
 If(K-I)<=(X2-X1)Then TFail('rotation de 45 degres sans effet');
 TVerdict(3,'soudure, intersection, melange ('+IStr(N2-N)+'), contour, rotation, annuler');

 { TEST4 : rendu dans l'image (page, objets, regles) et apercus en XOR }
 SampleLogo;
 Zoom:=100;
 ZoomFit;
 DrawCanvas;
 DrawRulers;
 N:=TCountInk(15);
 If N<5000 Then TFail('dessin presque vide : '+IStr(N)+' points');
 GetMem(Save,FbMaxW*FbMaxH);
 Move(Fb^,Save^,FbMaxW*FbMaxH);
 For K:=1 To 2 Do Begin
  BeginCanvas;
  SetWriteMode(XORPut);
  SetColor(15);
  Rectangle(20,20,300,200);
  Line(10,10,400,300);
  Ellipse(200,150,0,360,90,60);
  SetLineStyle(DashedLn,0,NormWidth);
  Rectangle(40,40,250,180);
  SetLineStyle(SolidLn,0,NormWidth);
  SetWriteMode(CopyPut);
  EndCanvas;
 End;
 Sum:=0;
 For I:=0 To FbMaxW*FbMaxH-1 Do If Fb^[I]<>Save^[I]Then Inc(Sum);
 If Sum<>0 Then TFail('apercu XOR : '+IStr(Sum)+' points differents');
 FreeMem(Save,FbMaxW*FbMaxH);
 TVerdict(4,'page dessinee ('+IStr(N)+' points), apercus XOR effaces');

 { TEST5 : remplissages et menus de PM }
 S:='';
 For K:=0 To 6 Do Begin
  NewDocument;
  SRect(300,300,1800,1800,0,1,10);
  ObjAt(0)^.FillKind:=FKs[K];
  ObjAt(0)^.FillCol:=1;
  ObjAt(0)^.FillCol2:=14;
  ObjAt(0)^.Pattern:=3;
  ZoomFit;
  DrawCanvas;
  X1:=CanvasX+W2SX(500); Y1:=CanvasY+W2SY(500);
  X2:=CanvasX+W2SX(1600); Y2:=CanvasY+W2SY(1600);
  I:=TColors(X1,Y1,X2,Y2);
  If(K=0)and(I<>1)Then TFail('remplissage uniforme : '+IStr(I)+' couleurs');
  If(K>0)and(I<2)Then TFail('remplissage '+IStr(FKs[K])+' : '+IStr(I)+' couleur');
  S:=S+' '+IStr(I);
 End;
 InitIconBar;
 InitMenus;
 BuildMenuBar;
 If MenuLen<500 Then TFail('barre de menus : '+IStr(MenuLen)+' octets');
 { lettres soulignees : uniques dans chaque menu ; commandes uniques }
 N:=0;
 For M:=0 To 9 Do Begin
  Used:='';
  For J:=0 To Menus[M].N-1 Do
   If Menus[M].It[J].Cmd<>0 Then Begin
    Inc(N);
    T:=Mnemo(Menus[M].It[J].Cap,Used);
    For I:=0 To 9 Do
     For K:=0 To Menus[I].N-1 Do
      If((I<>M)or(K<>J))and(Menus[I].It[K].Cmd=Menus[M].It[J].Cmd)Then
       TFail('commande '+IStr(Menus[M].It[J].Cmd)+' en double');
   End;
 End;
 TVerdict(5,'7 remplissages (couleurs :'+S+'), '+IStr(N)+' commandes dans 10 menus');
 LogCom('CORELDRW /TEST : '+IStr(TOk)+'/5');
End;


Procedure ShowUsage;
Begin
 WriteLn('CORELDRW : Cette commande permet de lancer CorailDRW, un clone de CorelDRAW (dessin vectoriel).');
 WriteLn;
 WriteLn('Syntaxe : CORELDRW [-maxscreen] [fichier.cdr|fichier.wpg]');
 WriteLn('          CORELDRW /SAMPLES');
 WriteLn('          CORELDRW /CONVERT entree sortie   (CDR, WPG vers CDR ou SVG)');
 WriteLn;
 WriteLn('Options :');
 WriteLn('  -maxscreen           Utilise la resolution maximale disponible.');
End;

{ /CONVERT ... /DO:op,op : applique des operations d'edition avant
  l'enregistrement (essais et traitements par lots). Operations : SEL:n
  SELALL DESEL WELD INTER FMB BMF KNIFE COMBINE BREAK ROT:deg SKEW:h:v
  SCALE:sx:sy WARP:mode:pct BLEND:n CONTOUR:n:dist DIMH DIMV CONNECT
  SAMEFILL TOCURVE NODE:objet:noeud:op CLOSE PADD PNEXT LAYER:n
  HIDE:n LOCK:n GUIDE:h:pos CON SQ }
Procedure BatchOps(Const Spec:String);
Var Rest,Tok:String;
    A:Array[0..3] of Real;
    P,N,C,I:Integer;
    Nm:String;
    O,Q,R,T:PObj;
Begin
 Rest:=Spec+',';
 While Rest<>'' Do Begin
  P:=Pos(',',Rest);
  Tok:=Copy(Rest,1,P-1);
  Delete(Rest,1,P);
  If Tok='' Then Continue;
  N:=0;
  For I:=0 To 3 Do A[I]:=0;
  P:=Pos(':',Tok);
  If P=0 Then Nm:=UpStr(Tok)
   Else Begin
    Nm:=UpStr(Copy(Tok,1,P-1));
    Delete(Tok,1,P);
    Tok:=Tok+':';
    While(Tok<>'')and(N<4)Do Begin
     P:=Pos(':',Tok);
     Val(Copy(Tok,1,P-1),A[N],C);
     Inc(N);
     Delete(Tok,1,P);
    End;
   End;
  EditMsg:='';
  If Nm='SEL' Then Begin
   O:=ObjAt(Round(A[0]));
   If O<>NIL Then O^.Sel:=True;
  End
  Else If Nm='SELALL' Then Begin
   O:=ObjHead;
   While O<>NIL Do Begin O^.Sel:=True; O:=O^.Next; End;
  End
  Else If Nm='DESEL' Then DeselectAll
  Else If Nm='MOVE' Then Begin
   O:=ObjHead;
   While O<>NIL Do Begin
    If O^.Sel Then ObjMove(O,Round(A[0]),Round(A[1]));
    O:=O^.Next;
   End;
  End
  Else If Nm='DUP' Then Begin
   O:=ObjHead;
   Q:=ObjTail;
   While O<>NIL Do Begin
    R:=O^.Next;
    If O^.Sel Then Begin
     T:=CloneObj(O);
     ObjMove(T,Round(A[0]),Round(A[1]));
     AddObj(T);
    End;
    If O=Q Then Break;
    O:=R;
   End;
  End
  Else If Nm='LINE' Then Begin
   T:=NewLine(Round(A[0]),Round(A[1]),Round(A[2]),Round(A[3]));
   T^.Sel:=True;
   AddObj(T);
  End
  Else If Nm='WELD' Then BoolSel(0)
  Else If Nm='INTER' Then BoolSel(1)
  Else If Nm='FMB' Then BoolSel(2)
  Else If Nm='BMF' Then BoolSel(3)
  Else If Nm='KNIFE' Then KnifeSel
  Else If Nm='COMBINE' Then CombineSel
  Else If Nm='BREAK' Then BreakApartSel
  Else If Nm='ROT' Then RotateSel(A[0])
  Else If Nm='SKEW' Then SkewSel(A[0],A[1])
  Else If Nm='SCALE' Then AffineSel(A[0],0,0,A[1])
  Else If Nm='WARP' Then WarpSel(Round(A[0]),Round(A[1]))
  Else If Nm='BLEND' Then BlendSel(Round(A[0]),A[1])
  Else If Nm='CROP' Then ExpCrop:=True
  Else If Nm='CONTOUR' Then ContourSel(Round(A[0]),Round(A[1]))
  Else If Nm='DIMH' Then DimensionSel(False)
  Else If Nm='DIMV' Then DimensionSel(True)
  Else If Nm='CONNECT' Then ConnectSel
  Else If Nm='SAMEFILL' Then SelectSame(0)
  Else If Nm='TOCURVE' Then ConvertToCurves
  Else If Nm='NODE' Then Begin
   NodeObj:=Round(A[0]);
   NodeIdx:=Round(A[1]);
   NodeOp(Round(A[2]));
  End
  Else If Nm='CLOSE' Then NodeOp(7)
  Else If Nm='PADD' Then Begin
   Inc(PageCnt);
   CurPage:=PageCnt;
  End
  Else If Nm='PNEXT' Then Begin
   If CurPage<PageCnt Then Inc(CurPage);
  End
  Else If Nm='LAYER' Then ActLayer:=Clamp(Round(A[0]),1,LAYER_N)
  Else If Nm='HIDE' Then LayerVis[Clamp(Round(A[0]),1,LAYER_N)]:=False
  Else If Nm='LOCK' Then LayerLock[Clamp(Round(A[0]),1,LAYER_N)]:=True
  Else If Nm='GUIDE' Then Begin
   If GuideN<GUIDE_MAX Then Begin
    GuideHor[GuideN]:=A[0]<>0;
    GuidePos[GuideN]:=Round(A[1]);
    Inc(GuideN);
   End;
  End
  Else If Nm='CON' Then ApplyFillKind(FK_CONIC,0,15)
  Else If Nm='SQ' Then ApplyFillKind(FK_SQUARE,0,15)
  Else If Nm='FONT' Then Begin
   O:=ObjHead;
   While O<>NIL Do Begin
    If O^.Sel and(O^.Kind=K_TEXT)Then O^.Font:=Round(A[0]);
    O:=O^.Next;
   End;
  End
  Else If Nm='SIZE' Then Begin
   O:=ObjHead;
   While O<>NIL Do Begin
    If O^.Sel and(O^.Kind=K_TEXT)Then O^.TextSize:=Round(A[0]);
    O:=O^.Next;
   End;
  End
  Else If Nm='ANG' Then Begin
   O:=ObjHead;
   While O<>NIL Do Begin
    If O^.Sel Then O^.GradAng:=Round(A[0]);
    O:=O^.Next;
   End;
  End
  Else If Nm='TXTC' Then TextsToCurves
  Else If Nm='TXTP' Then TextOnPath
  Else If Nm='CMYK' Then ExpMode:=1
  Else If Nm='GV' Then ApplyFillKind(FK_GRADV,1,12)
  Else If Nm='GH' Then ApplyFillKind(FK_GRADH,4,14)
  Else If Nm='RAD' Then ApplyFillKind(FK_RADIAL,14,1)
  Else If Nm='SEP' Then ExpMode:=6
  Else WriteLn('Operation inconnue : ',Nm);
  If EditMsg<>'' Then WriteLn(Nm,' : ',EditMsg);
 End;
End;

Var LogF:Text; BI:Integer;

BEGIN
 MaxScreen:=False;
 InitPaletteTable;
 InitTrig;
 ResetDefaults;
 Zoom:=100;
 ShowGrid:=False;
 ShowRulers:=True;
 SnapGrid:=False;
 WireMode:=False;
 ClipSnap:=NIL;
 UndoCnt:=0;
 RedoCnt:=0;
 ObjCount:=0;
 NewDocument;
 For BI:=1 To ParamCount Do
  If(UpStr(ParamStr(BI))='-MAXSCREEN')or(UpStr(ParamStr(BI))='/MAXSCREEN')Then MaxScreen:=True;
 If(ParamStr(1)='/?')or(ParamStr(1)='-h')or(ParamStr(1)='--help')Then ShowUsage
  Else
 If UpStr(ParamStr(1))='/TEST' Then RunTests
  Else
 If UpStr(ParamStr(1))='/SAMPLES' Then MakeSamples
  Else
 If(UpStr(ParamStr(1))='/CONVERT')and(ParamCount>=3)Then Begin
  DbgTrace:=UpStr(ParamStr(ParamCount))='/TRACE';
  If DbgTrace Then Begin Assign(DbgF,ParamStr(3)+'.trace'); Rewrite(DbgF); End;
  If Not LoadAny(ParamStr(2))Then Begin
   WriteLn('Erreur de lecture : ',ParamStr(2));
   Halt(1);
  End;
  DocName:=ParamStr(3);
  For BI:=4 To ParamCount Do
   If Copy(UpStr(ParamStr(BI)),1,4)='/DO:' Then BatchOps(Copy(ParamStr(BI),5,255));
  If DbgTrace Then Close(DbgF);
  If Not SaveAny(ParamStr(3))Then Begin
   WriteLn('Erreur d''ecriture : ',ParamStr(3));
   Halt(1);
  End;
  WriteLn(ParamStr(2),' -> ',ParamStr(3),' (',ObjCount,' objets)');
  If(ParamCount>=4)and((UpStr(ParamStr(4))='/LOG')or(UpStr(ParamStr(ParamCount))='/LOG'))Then Begin
   Assign(LogF,ParamStr(3)+'.log');
   Rewrite(LogF);
   WriteLn(LogF,ObjCount,' objets ; ',C9Info);
   Close(LogF);
  End;
 End
  Else RunInteractive;
 ClearDoc;
END.
