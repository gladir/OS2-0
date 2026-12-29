{ GLTEST.PAS - Essai d'OpenGL d'OS/2-0 (OPENGL.DLL, Presentation Manager).

  Compilation : OS2PC GLTEST.PAS GLTEST.EXE

  Le programme d'essai d'OpenGL de Pasdows 95 (EXAMPLES/GLTEST.PAS, sur
  WGL et l'API Win32) reecrit pour Presentation Manager et l'interface
  PGL d'OS/2 : fenetre standard de PM, pglChooseConfig (RGBA, double
  tampon, Z), pglCreateContext, pglMakeCurrent, pglSwapBuffers. Une
  image toutes les 40 ms (minuterie de PM) :
    - cube texture (damier 64 x 64 : glTexImage2D) et eclaire
      (glBegin/glEnd, normales, glColorMaterial) ;
    - pyramide en tableaux de sommets et de couleurs (glVertexPointer,
      glColorPointer, glDrawElements) ;
    - sol dans le brouillard (GL_FOG lineaire) ;
    - carre translucide devant (glBlendFunc, glDepthMask) ;
    - tampon Z et double tampon.
  Echap ou fermeture de la fenetre pour quitter. Le journal (port serie)
  recoit le nom du rendu, puis le nombre d'images et l'erreur GL.

  GLTEST /BENCH (banc d'essai d'OPENGL.DLL, demande 376) : ouvre la
  meme fenetre (zone client 384 x 288), dessine sans attendre la
  minuterie une suite de scenes fixes qui passent par tous les chemins
  du moteur logiciel (scene de l'essai, recopie dans la fenetre,
  effacement, triangles de Gouraud, textures 32 et 16 bits repetees,
  bornees et de taille quelconque, eclairage a trois lumieres avec
  speculaire, melanges, test alpha et brouillard EXP2, lignes, points
  et glPolygonMode, deux unites de texture, glDrawPixels et
  glReadPixels, tableaux entrelaces, glScissor et couleur unie), deux
  tours, puis se ferme. Pour chaque scene, le journal (COM1) recoit le
  temps de dessin en millisecondes (DosQuerySysInfo, lecture des
  pixels non comptee) et le CRC-32 des images lues par glReadPixels :
  les memes CRC avec deux OPENGL.DLL veulent dire le meme rendu, pixel
  par pixel.

  Les fonctions d'OpenGL qui prennent des flottants sont declarees avec
  des LongInt : FB donne les bits d'un flottant 32 bits, DLo et DHi les
  deux moities d'un flottant 64 bits (glFrustum). }

Program GLTest;

Const
  WM_SIZE = $0007; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40; VK_ESC = $0F;
  { PGL }
  PGL_RGBA = 4; PGL_DOUBLEBUFFER = 5; PGL_DEPTH_SIZE = 12; PGL_RED_SIZE = 8;
  { OpenGL }
  GL_TEXTURE_2D = $0DE1;
  GL_DEPTH_TEST = $0B71;
  GL_CULL_FACE = $0B44;
  GL_LIGHTING = $0B50;
  GL_LIGHT0 = $4000;
  GL_COLOR_MATERIAL = $0B57;
  GL_FOG = $0B60;
  GL_BLEND = $0BE2;
  GL_QUADS = 7;
  GL_TRIANGLES = 4;
  GL_TRIANGLE_STRIP = 5;
  GL_POINTS = 0; GL_LINES = 1; GL_LINE_STRIP = 3; GL_TRIANGLE_FAN = 6;
  GL_ALPHA_TEST = $0BC0; GL_SCISSOR_TEST = $0C11; GL_NORMALIZE = $0BA1;
  GL_LIGHT1 = $4001; GL_LIGHT2 = $4002;

  { faces du cube : normale, puis 4 coins }
  CubeN : Array[0..17] Of Single = (0, 0, 1, 0, 0, -1, 1, 0, 0, -1, 0, 0,
    0, 1, 0, 0, -1, 0);
  CubeV : Array[0..71] Of Single = (
    -1, -1, 1, 1, -1, 1, 1, 1, 1, -1, 1, 1,
    1, -1, -1, -1, -1, -1, -1, 1, -1, 1, 1, -1,
    1, -1, 1, 1, -1, -1, 1, 1, -1, 1, 1, 1,
    -1, -1, -1, -1, -1, 1, -1, 1, 1, -1, 1, -1,
    -1, 1, 1, 1, 1, 1, 1, 1, -1, -1, 1, -1,
    -1, -1, -1, 1, -1, -1, 1, -1, 1, -1, -1, 1);
  TC : Array[0..7] Of Single = (0, 0, 1, 0, 1, 1, 0, 1);
  { pyramide : sommets, couleurs (RGBA) et indices }
  PyrV : Array[0..14] Of Single = (0, 1.2, 0, -1, -0.6, 1, 1, -0.6, 1,
    1, -0.6, -1, -1, -0.6, -1);
  PyrC : Array[0..19] Of Byte = (255, 255, 255, 255, 255, 40, 40, 255,
    40, 255, 40, 255, 40, 40, 255, 255, 255, 230, 40, 255);
  PyrI : Array[0..11] Of Word = (0, 1, 2, 0, 2, 3, 0, 3, 4, 0, 4, 1);
  LPos : Array[0..3] Of Single = (2, 3, 4, 0);
  LAmb : Array[0..3] Of Single = (0.25, 0.25, 0.3, 1);
  LDif : Array[0..3] Of Single = (1, 1, 0.95, 1);
  FogC : Array[0..3] Of Single = (0.05, 0.07, 0.15, 1);

Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';

Function pglChooseConfig(Hab, PList : LongInt) : LongInt; External 'OPENGL' Name 'pglChooseConfig';
Function pglCreateContext(Hab, PVc, Share, Direct : LongInt) : LongInt; External 'OPENGL' Name 'pglCreateContext';
Function pglMakeCurrent(Hab, Hgc, Hwnd : LongInt) : LongInt; External 'OPENGL' Name 'pglMakeCurrent';
Function pglDestroyContext(Hab, Hgc : LongInt) : LongInt; External 'OPENGL' Name 'pglDestroyContext';
Function pglSwapBuffers(Hab, Hwnd : LongInt) : LongInt; External 'OPENGL' Name 'pglSwapBuffers';

Function glGetString(N : LongInt) : LongInt; External 'OPENGL' Name 'glGetString';
Function glGetError : LongInt; External 'OPENGL' Name 'glGetError';
Procedure glGenTextures(N, P : LongInt); External 'OPENGL' Name 'glGenTextures';
Procedure glBindTexture(Tg, T : LongInt); External 'OPENGL' Name 'glBindTexture';
Procedure glTexParameteri(Tg, N, V : LongInt); External 'OPENGL' Name 'glTexParameteri';
Procedure glTexImage2D(Tg, Lv, IFmt, W, H, B, F, T, P : LongInt); External 'OPENGL' Name 'glTexImage2D';
Procedure glTexEnvi(Tg, N, V : LongInt); External 'OPENGL' Name 'glTexEnvi';
Procedure glViewport(X, Y, W, H : LongInt); External 'OPENGL' Name 'glViewport';
Procedure glMatrixMode(M : LongInt); External 'OPENGL' Name 'glMatrixMode';
Procedure glLoadIdentity; External 'OPENGL' Name 'glLoadIdentity';
Procedure glFrustum(LL, LH, RL, RH, BL, BH, TL, TH, NL, NH, FL, FH : LongInt); External 'OPENGL' Name 'glFrustum';
Procedure glEnable(C : LongInt); External 'OPENGL' Name 'glEnable';
Procedure glDisable(C : LongInt); External 'OPENGL' Name 'glDisable';
Procedure glClearColor(R, G, B, A : LongInt); External 'OPENGL' Name 'glClearColor';
Procedure glClear(M : LongInt); External 'OPENGL' Name 'glClear';
Procedure glLightfv(L, N, P : LongInt); External 'OPENGL' Name 'glLightfv';
Procedure glColorMaterial(F, M : LongInt); External 'OPENGL' Name 'glColorMaterial';
Procedure glFogi(N, V : LongInt); External 'OPENGL' Name 'glFogi';
Procedure glFogf(N, V : LongInt); External 'OPENGL' Name 'glFogf';
Procedure glFogfv(N, P : LongInt); External 'OPENGL' Name 'glFogfv';
Procedure glPushMatrix; External 'OPENGL' Name 'glPushMatrix';
Procedure glPopMatrix; External 'OPENGL' Name 'glPopMatrix';
Procedure glTranslatef(X, Y, Z : LongInt); External 'OPENGL' Name 'glTranslatef';
Procedure glRotatef(A, X, Y, Z : LongInt); External 'OPENGL' Name 'glRotatef';
Procedure glBegin(M : LongInt); External 'OPENGL' Name 'glBegin';
Procedure glEnd; External 'OPENGL' Name 'glEnd';
Procedure glColor3f(R, G, B : LongInt); External 'OPENGL' Name 'glColor3f';
Procedure glColor4f(R, G, B, A : LongInt); External 'OPENGL' Name 'glColor4f';
Procedure glNormal3fv(P : LongInt); External 'OPENGL' Name 'glNormal3fv';
Procedure glTexCoord2fv(P : LongInt); External 'OPENGL' Name 'glTexCoord2fv';
Procedure glVertex3fv(P : LongInt); External 'OPENGL' Name 'glVertex3fv';
Procedure glVertex3f(X, Y, Z : LongInt); External 'OPENGL' Name 'glVertex3f';
Procedure glEnableClientState(A : LongInt); External 'OPENGL' Name 'glEnableClientState';
Procedure glDisableClientState(A : LongInt); External 'OPENGL' Name 'glDisableClientState';
Procedure glVertexPointer(Sz, Ty, St, P : LongInt); External 'OPENGL' Name 'glVertexPointer';
Procedure glColorPointer(Sz, Ty, St, P : LongInt); External 'OPENGL' Name 'glColorPointer';
Procedure glDrawElements(M, N, Ty, P : LongInt); External 'OPENGL' Name 'glDrawElements';
Procedure glBlendFunc(S, D : LongInt); External 'OPENGL' Name 'glBlendFunc';
Procedure glDepthMask(F : LongInt); External 'OPENGL' Name 'glDepthMask';
{ banc d'essai (GLTEST /BENCH) }
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Procedure glReadPixels(X, Y, W, H, F, T, P : LongInt); External 'OPENGL' Name 'glReadPixels';
Procedure glDrawPixels(W, H, F, T, P : LongInt); External 'OPENGL' Name 'glDrawPixels';
Procedure glRasterPos2i(X, Y : LongInt); External 'OPENGL' Name 'glRasterPos2i';
Procedure glShadeModel(M : LongInt); External 'OPENGL' Name 'glShadeModel';
Procedure glPolygonMode(F, M : LongInt); External 'OPENGL' Name 'glPolygonMode';
Procedure glAlphaFunc(F, R : LongInt); External 'OPENGL' Name 'glAlphaFunc';
Procedure glMaterialfv(F, N, P : LongInt); External 'OPENGL' Name 'glMaterialfv';
Procedure glMaterialf(F, N, V : LongInt); External 'OPENGL' Name 'glMaterialf';
Procedure glLightf(L, N, V : LongInt); External 'OPENGL' Name 'glLightf';
Procedure glNormal3f(X, Y, Z : LongInt); External 'OPENGL' Name 'glNormal3f';
Procedure glTexCoord2f(X, Y : LongInt); External 'OPENGL' Name 'glTexCoord2f';
Procedure glScissor(X, Y, W, H : LongInt); External 'OPENGL' Name 'glScissor';
Procedure glVertex2f(X, Y : LongInt); External 'OPENGL' Name 'glVertex2f';
Procedure glColor4ub(X, Y, Z, W : LongInt); External 'OPENGL' Name 'glColor4ub';
Procedure glInterleavedArrays(F, St, P : LongInt); External 'OPENGL' Name 'glInterleavedArrays';
Procedure glActiveTextureARB(U : LongInt); External 'OPENGL' Name 'glActiveTextureARB';
Procedure glMultiTexCoord2fARB(U, X, Y : LongInt); External 'OPENGL' Name 'glMultiTexCoord2fARB';
Procedure glDepthFunc(F : LongInt); External 'OPENGL' Name 'glDepthFunc';
Procedure glOrtho(LL, LH, RL, RH, BL, BH, TL, TH, NL, NH, FL, FH : LongInt); External 'OPENGL' Name 'glOrtho';
Procedure glDrawArrays(Md, F, N : LongInt); External 'OPENGL' Name 'glDrawArrays';

Type
  PByte = ^Byte;

Var
  Hab, Hmq, Frame, Client, Hgc, Vc, Dummy, Frame0 : LongInt;
  Tex : Array[0..64 * 64 * 4 - 1] Of Byte;
  NameZ, NameZ2 : Array[0..255] Of Byte;
  FpuCw : Word;

Function FB(X : Single) : LongInt;
Var L : LongInt;
Begin
  Move(X, L, 4);
  FB := L;
End;

Function DLo(X : Double) : LongInt;
Var A : Array[0..1] Of LongInt;
Begin
  Move(X, A, 8);
  DLo := A[0];
End;

Function DHi(X : Double) : LongInt;
Var A : Array[0..1] Of LongInt;
Begin
  Move(X, A, 8);
  DHi := A[1];
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function Z(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameZ[K - 1] := Ord(S[K]);
  NameZ[Length(S)] := 0;
  Z := LongInt(@NameZ);
End;

Function Z2(S : String) : LongInt;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do NameZ2[K - 1] := Ord(S[K]);
  NameZ2[Length(S)] := 0;
  Z2 := LongInt(@NameZ2);
End;

Function GetZ(A : LongInt) : String;
Var S : String; Q : PByte;
Begin
  S := '';
  If A <> 0 Then
  Begin
    Q := Pointer(A);
    While (Q^ <> 0) And (Length(S) < 200) Do
    Begin
      S := S + Chr(Q^);
      Inc(A);
      Q := Pointer(A);
    End;
  End;
  GetZ := S;
End;

{ journal : port serie COM1 }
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

{ damier 64 x 64 (RGBA) : bleu et blanc, bord orange }
Procedure MakeTex;
Var X, Y, P : LongInt;
Begin
  For Y := 0 To 63 Do
    For X := 0 To 63 Do
    Begin
      P := (Y * 64 + X) * 4;
      If (X < 3) Or (Y < 3) Or (X > 60) Or (Y > 60) Then
      Begin
        Tex[P] := 255; Tex[P + 1] := 140; Tex[P + 2] := 0;
      End
      Else If (((X Shr 3) Xor (Y Shr 3)) And 1) <> 0 Then
      Begin
        Tex[P] := 30; Tex[P + 1] := 80; Tex[P + 2] := 200;
      End
      Else
      Begin
        Tex[P] := 235; Tex[P + 1] := 235; Tex[P + 2] := 235;
      End;
      Tex[P + 3] := 255;
    End;
End;

Procedure Frustum(W, H : LongInt);
Var A : Double; I : LongInt;
    V : Array[0..5] Of Double; Q : Array[0..11] Of LongInt;
Begin
  If H < 1 Then H := 1;
  A := W / H;
  V[0] := -0.6 * A; V[1] := 0.6 * A; V[2] := -0.6; V[3] := 0.6;
  V[4] := 1; V[5] := 40;
  { chaque double en deux mots, calcules avant l'appel }
  For I := 0 To 5 Do
  Begin
    Q[I * 2] := DLo(V[I]); Q[I * 2 + 1] := DHi(V[I]);
  End;
  glMatrixMode($1701);
  glLoadIdentity;
  glFrustum(Q[0], Q[1], Q[2], Q[3], Q[4], Q[5], Q[6], Q[7], Q[8], Q[9], Q[10], Q[11]);
  glMatrixMode($1700);
End;

Procedure Resize;
Var R : Array[0..3] Of LongInt;
Begin
  If Hgc = 0 Then Exit;
  Dummy := WinQueryWindowRect(Client, LongInt(@R));
  glViewport(0, 0, R[2] - R[0], R[3] - R[1]);
  Frustum(R[2] - R[0], R[3] - R[1]);
End;

Procedure GLInit;
Var Attr : Array[0..7] Of LongInt; TexN : LongInt;
Begin
  Attr[0] := PGL_RGBA; Attr[1] := PGL_DOUBLEBUFFER; Attr[2] := PGL_DEPTH_SIZE; Attr[3] := 16;
  Attr[4] := PGL_RED_SIZE; Attr[5] := 4; Attr[6] := 0;
  Vc := pglChooseConfig(Hab, LongInt(@Attr));
  If Vc = 0 Then Exit;
  Hgc := pglCreateContext(Hab, Vc, 0, 1);
  If Hgc = 0 Then Exit;
  If pglMakeCurrent(Hab, Hgc, Client) = 0 Then
  Begin
    Hgc := 0;
    Exit;
  End;
  Log('GLTEST : ' + GetZ(glGetString($1F01)) + ', OpenGL ' + GetZ(glGetString($1F02)));

  MakeTex;
  TexN := 0;
  glGenTextures(1, LongInt(@TexN));
  glBindTexture(GL_TEXTURE_2D, TexN);
  glTexParameteri(GL_TEXTURE_2D, $2801, $2601);
  glTexParameteri(GL_TEXTURE_2D, $2800, $2601);
  glTexImage2D(GL_TEXTURE_2D, 0, $1908, 64, 64, 0, $1908, $1401, LongInt(@Tex));
  glTexEnvi($2300, $2200, $2100);

  Resize;
  glEnable(GL_DEPTH_TEST);
  glEnable(GL_CULL_FACE);
  glClearColor(FB(FogC[0]), FB(FogC[1]), FB(FogC[2]), FB(1));
  glLightfv(GL_LIGHT0, $1200, LongInt(@LAmb));
  glLightfv(GL_LIGHT0, $1201, LongInt(@LDif));
  glEnable(GL_LIGHT0);
  glEnable(GL_COLOR_MATERIAL);
  glColorMaterial($408, $1602);
  glFogi($0B65, $2601);
  glFogf($0B63, FB(4));
  glFogf($0B64, FB(14));
  glFogfv($0B66, LongInt(@FogC));
  glEnable(GL_FOG);
End;

{ la scene de l'essai (image Frame0), sans la recopie }
Procedure RenderScene;
Var F, K : LongInt;
Begin
  glClear($4000 Or $100);
  glLoadIdentity;
  glLightfv(GL_LIGHT0, $1203, LongInt(@LPos));

  { cube : texture, eclairage }
  glPushMatrix;
  glTranslatef(FB(-1.3), FB(0.2), FB(-6.5));
  glRotatef(FB(Frame0 * 3.0), FB(0.3), FB(1), FB(0.2));
  glEnable(GL_LIGHTING);
  glEnable(GL_TEXTURE_2D);
  glColor3f(FB(1), FB(1), FB(1));
  glBegin(GL_QUADS);
  For F := 0 To 5 Do
  Begin
    glNormal3fv(LongInt(@CubeN[F * 3]));
    For K := 0 To 3 Do
    Begin
      glTexCoord2fv(LongInt(@TC[K * 2]));
      glVertex3fv(LongInt(@CubeV[(F * 4 + K) * 3]));
    End;
  End;
  glEnd;
  glDisable(GL_TEXTURE_2D);
  glDisable(GL_LIGHTING);
  glPopMatrix;

  { pyramide : tableaux de sommets et de couleurs }
  glPushMatrix;
  glTranslatef(FB(1.5), FB(-0.1), FB(-7.5));
  glRotatef(FB(-Frame0 * 2.0), FB(0), FB(1), FB(0));
  glEnableClientState($8074);
  glEnableClientState($8076);
  glVertexPointer(3, $1406, 0, LongInt(@PyrV));
  glColorPointer(4, $1401, 0, LongInt(@PyrC));
  glDrawElements(GL_TRIANGLES, 12, $1403, LongInt(@PyrI));
  glDisableClientState($8076);
  glDisableClientState($8074);
  glPopMatrix;

  { sol lointain (brouillard) et carre translucide devant }
  glDisable(GL_CULL_FACE);
  glBegin(GL_TRIANGLE_STRIP);
  glColor3f(FB(0.3), FB(0.6), FB(0.3));
  glVertex3f(FB(-8), FB(-1.8), FB(-3));
  glVertex3f(FB(8), FB(-1.8), FB(-3));
  glVertex3f(FB(-8), FB(-1.8), FB(-20));
  glVertex3f(FB(8), FB(-1.8), FB(-20));
  glEnd;
  glEnable(GL_BLEND);
  glBlendFunc($0302, $0303);
  glDepthMask(0);
  glBegin(GL_QUADS);
  glColor4f(FB(1), FB(0.9), FB(0.2), FB(0.35));
  glVertex3f(FB(-0.9), FB(-1.2), FB(-4.2));
  glVertex3f(FB(0.9), FB(-1.2), FB(-4.2));
  glColor4f(FB(1), FB(0.3), FB(0.1), FB(0.6));
  glVertex3f(FB(0.9), FB(0.1), FB(-4.2));
  glVertex3f(FB(-0.9), FB(0.1), FB(-4.2));
  glEnd;
  glDepthMask(1);
  glDisable(GL_BLEND);
  glEnable(GL_CULL_FACE);
End;

Procedure Render;
Begin
  If Hgc = 0 Then Exit;
  RenderScene;
  Dummy := pglSwapBuffers(Hab, Client);
  Inc(Frame0);
  If Frame0 = 30 Then Log('GLTEST : 30 images, erreur GL ' + IStr(glGetError));
End;


{ ==================================================================== }
{ Banc d'essai d'OPENGL.DLL (GLTEST /BENCH, demande 376)                }
{ ==================================================================== }

Const
  BMaxW = 640; BMaxH = 480;
  GL_RGBA_ = $1908; GL_UBYTE = $1401;

Var
  BenchV : Boolean;
  CrcTab : Array[0..255] Of LongInt;
  CrcV, Seed, BW, BH, TAcc, TTot : LongInt;
  RdBuf : Array[0..BMaxW * BMaxH * 4 - 1] Of Byte;
  PixImg : Array[0..128 * 96 * 4 - 1] Of Byte;
  BTex : Array[0..4] Of LongInt;
  Grid : Array[0..24 * 24 * 6 - 1] Of Single;   { T2F_C4UB_V3F : 24 octets }
  GridI : Array[0..23 * 23 * 6 - 1] Of Word;
  MSpec : Array[0..3] Of Single;
  LP1, LP2, LD2, LC1, LC2 : Array[0..3] Of Single;

Procedure CrcInit;
Var I, J, C : LongInt;
Begin
  For I := 0 To 255 Do
  Begin
    C := I;
    For J := 0 To 7 Do
      If (C And 1) <> 0 Then C := ((C Shr 1) And $7FFFFFFF) Xor LongInt($EDB88320)
      Else C := (C Shr 1) And $7FFFFFFF;
    CrcTab[I] := C;
  End;
End;

Function HexL(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 7 DownTo 0 Do S := S + Hx[((V Shr (I * 4)) And 15) + 1];
  HexL := S;
End;

Function Ms : LongInt;
Var T : LongInt;
Begin
  T := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@T), 4);
  Ms := T;
End;

{ CRC de l'image courante (tampon arriere), hors du temps mesure }
Procedure ReadCrc;
Var N, I, C : LongInt;
Begin
  glReadPixels(0, 0, BW, BH, GL_RGBA_, GL_UBYTE, LongInt(@RdBuf));
  N := BW * BH * 4;
  C := CrcV Xor -1;
  For I := 0 To N - 1 Do
    C := CrcTab[(C Xor RdBuf[I]) And 255] Xor ((C Shr 8) And $00FFFFFF);
  CrcV := C Xor -1;
End;

Function Rnd : Single;
Begin
  Seed := Seed * 1103515245 + 12345;
  Rnd := ((Seed Shr 8) And $FFFF) / 65536.0;
End;

Procedure TStart;
Begin
  TAcc := TAcc - Ms;
End;

Procedure TStop;
Begin
  TAcc := TAcc + Ms;
End;

Procedure Report(Nm : String);
Begin
  Log('GLBENCH ' + Nm + ' : ' + IStr(TAcc) + ' ms, crc ' + HexL(CrcV));
  TTot := TTot + TAcc;
End;

Procedure Ortho2D;
Var Q : Array[0..11] Of LongInt; V : Array[0..5] Of Double; I : LongInt;
Begin
  V[0] := 0; V[1] := BW; V[2] := 0; V[3] := BH; V[4] := -1; V[5] := 1;
  For I := 0 To 5 Do
  Begin
    Q[I * 2] := DLo(V[I]); Q[I * 2 + 1] := DHi(V[I]);
  End;
  glMatrixMode($1701);
  glLoadIdentity;
  glOrtho(Q[0], Q[1], Q[2], Q[3], Q[4], Q[5], Q[6], Q[7], Q[8], Q[9], Q[10], Q[11]);
  glMatrixMode($1700);
  glLoadIdentity;
End;

{ etat de depart de chaque scene }
Procedure BReset;
Begin
  glDisable(GL_LIGHTING); glDisable(GL_TEXTURE_2D); glDisable(GL_FOG);
  glDisable(GL_BLEND); glDisable(GL_ALPHA_TEST); glDisable(GL_CULL_FACE);
  glDisable(GL_SCISSOR_TEST); glDisable(GL_COLOR_MATERIAL);
  glDisable(GL_LIGHT0); glDisable(GL_LIGHT1); glDisable(GL_LIGHT2);
  glEnable(GL_DEPTH_TEST); glDepthMask(1); glDepthFunc($203);
  glShadeModel($1D01); glPolygonMode($408, $1B02);
  glTexEnvi($2300, $2200, $2100);
  glViewport(0, 0, BW, BH);
  Frustum(BW, BH);
  glLoadIdentity;
  glClearColor(FB(0.1), FB(0.1), FB(0.2), FB(1));
  Seed := 12345;
End;

{ textures : 0 damier RGBA 64 x 64, 1 RGB5 64 x 64, 2 RGBA4 32 x 32
  (alpha variable), 3 RGBA 48 x 40 (taille quelconque), 4 RGB5_A1 }
Procedure MakeTexB(K, W, H : LongInt);
Var X, Y, P : LongInt;
Begin
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      P := (Y * W + X) * 4;
      Tex[P] := (X * 255) Div W; Tex[P + 1] := (Y * 255) Div H;
      Tex[P + 2] := ((X Xor Y) * 37 + K * 50) And 255;
      Tex[P + 3] := ((X + Y) * 255) Div (W + H);
      If ((X Div 5 + Y Div 3) Mod 3) = 0 Then Tex[P + 3] := 0;
    End;
End;

Procedure BTexInit;
Begin
  glGenTextures(5, LongInt(@BTex));
  MakeTex;
  glBindTexture(GL_TEXTURE_2D, BTex[0]);
  glTexParameteri(GL_TEXTURE_2D, $2802, $2901); glTexParameteri(GL_TEXTURE_2D, $2803, $2901);
  glTexImage2D(GL_TEXTURE_2D, 0, $1908, 64, 64, 0, $1908, $1401, LongInt(@Tex));
  MakeTexB(1, 64, 64);
  glBindTexture(GL_TEXTURE_2D, BTex[1]);
  glTexParameteri(GL_TEXTURE_2D, $2802, $2900); glTexParameteri(GL_TEXTURE_2D, $2803, $2900);
  glTexImage2D(GL_TEXTURE_2D, 0, $8050, 64, 64, 0, $1908, $1401, LongInt(@Tex));
  MakeTexB(2, 32, 32);
  glBindTexture(GL_TEXTURE_2D, BTex[2]);
  glTexParameteri(GL_TEXTURE_2D, $2802, $2901); glTexParameteri(GL_TEXTURE_2D, $2803, $2900);
  glTexImage2D(GL_TEXTURE_2D, 0, $8056, 32, 32, 0, $1908, $1401, LongInt(@Tex));
  MakeTexB(3, 48, 40);
  glBindTexture(GL_TEXTURE_2D, BTex[3]);
  glTexParameteri(GL_TEXTURE_2D, $2802, $2901); glTexParameteri(GL_TEXTURE_2D, $2803, $2901);
  glTexImage2D(GL_TEXTURE_2D, 0, $1908, 48, 40, 0, $1908, $1401, LongInt(@Tex));
  MakeTexB(4, 32, 32);
  glBindTexture(GL_TEXTURE_2D, BTex[4]);
  glTexParameteri(GL_TEXTURE_2D, $2802, $2901); glTexParameteri(GL_TEXTURE_2D, $2803, $2901);
  glTexImage2D(GL_TEXTURE_2D, 0, $8057, 32, 32, 0, $1908, $1401, LongInt(@Tex));
End;

{ 1. la scene de l'essai, 40 images }
Procedure BScene;
Var I : LongInt;
Begin
  BReset;
  glEnable(GL_CULL_FACE);
  glClearColor(FB(FogC[0]), FB(FogC[1]), FB(FogC[2]), FB(1));
  glEnable(GL_LIGHT0);
  glEnable(GL_COLOR_MATERIAL);
  { etat de l'essai (les autres scenes changent le brouillard, la
    lumiere 0 et le materiau) : le meme a chaque tour }
  glFogi($0B65, $2601); glFogf($0B63, FB(4)); glFogf($0B64, FB(14));
  glFogfv($0B66, LongInt(@FogC));
  glEnable(GL_FOG);
  MSpec[0] := 1; MSpec[1] := 1; MSpec[2] := 1; MSpec[3] := 1;
  glLightfv(GL_LIGHT0, $1200, LongInt(@LAmb));
  glLightfv(GL_LIGHT0, $1201, LongInt(@LDif));
  glLightfv(GL_LIGHT0, $1202, LongInt(@MSpec));
  MSpec[0] := 0; MSpec[1] := 0; MSpec[2] := 0;
  glMaterialfv($408, $1202, LongInt(@MSpec));
  glMaterialf($408, $1601, FB(0));
  glBindTexture(GL_TEXTURE_2D, BTex[0]);
  { une image non comptee : la premiere image apres GLInit ne part pas
    tout a fait du meme etat que les suivantes (couleur, tableaux) }
  Frame0 := 0;
  RenderScene;
  For I := 0 To 39 Do
  Begin
    Frame0 := I * 3;
    TStart; RenderScene; TStop;
    ReadCrc;
    If BenchV Then Log('  image ' + IStr(I) + ' crc ' + HexL(CrcV));
  End;
  glDisable(GL_FOG);
End;

{ 2. recopie dans la fenetre (pglSwapBuffers), 40 fois }
Procedure BSwap;
Var I : LongInt;
Begin
  For I := 0 To 39 Do
  Begin
    TStart; Dummy := pglSwapBuffers(Hab, Client); TStop;
  End;
End;

{ 3. effacement couleur et Z, 100 fois }
Procedure BClear;
Var I : LongInt;
Begin
  BReset;
  TStart;
  For I := 0 To 99 Do glClear($4100);
  TStop;
  ReadCrc;
End;

{ 4. 400 triangles de Gouraud avec tampon Z, 5 images }
Procedure BGouraud;
Var F, I, K : LongInt; X, Y, Z : Single;
Begin
  BReset;
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    glBegin(GL_TRIANGLES);
    For I := 0 To 399 Do
    Begin
      X := Rnd * 8 - 4; Y := Rnd * 6 - 3; Z := -3 - Rnd * 9;
      For K := 0 To 2 Do
      Begin
        glColor3f(FB(Rnd), FB(Rnd), FB(Rnd));
        glVertex3f(FB(X + Rnd * 1.6 - 0.8), FB(Y + Rnd * 1.6 - 0.8), FB(Z + Rnd - 0.5));
      End;
    End;
    glEnd;
    TStop;
    ReadCrc;
  End;
End;

{ quadrilatere texture (Rep : nombre de repetitions de la texture) }
Procedure TexQuad(X, Y, Z, S, A, Rep : Single);
Begin
  glPushMatrix;
  glTranslatef(FB(X), FB(Y), FB(Z));
  glRotatef(FB(A), FB(1), FB(0.4), FB(0));
  glBegin(GL_QUADS);
  glTexCoord2f(FB(0), FB(0)); glVertex3f(FB(-S), FB(-S), FB(0));
  glTexCoord2f(FB(Rep), FB(0)); glVertex3f(FB(S), FB(-S), FB(0));
  glTexCoord2f(FB(Rep), FB(Rep)); glVertex3f(FB(S), FB(S), FB(0));
  glTexCoord2f(FB(0), FB(Rep)); glVertex3f(FB(-S), FB(S), FB(0));
  glEnd;
  glPopMatrix;
End;

{ 5. textures : 5 sortes, 4 modes, 5 images }
Procedure BTextures;
Const Env : Array[0..3] Of LongInt = ($2100, $1E01, $2101, $0104);
Var F, I, K : LongInt;
Begin
  BReset;
  glEnable(GL_TEXTURE_2D);
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    For I := 0 To 19 Do
    Begin
      K := I Mod 5;
      glBindTexture(GL_TEXTURE_2D, BTex[K]);
      glTexEnvi($2300, $2200, Env[(I Div 5 + F) And 3]);
      If K = 2 Then
      Begin
        glEnable(GL_BLEND); glBlendFunc($0302, $0303);
      End
      Else glDisable(GL_BLEND);
      glColor4f(FB(0.5 + 0.1 * K), FB(1 - 0.15 * K), FB(0.8), FB(0.7));
      TexQuad((I Mod 5) * 1.7 - 3.4, (I Div 5) * 1.3 - 2.0, -6 - (I Mod 3),
              0.75, F * 9 + I * 17, 1 + (I Mod 3));
    End;
    TStop;
    ReadCrc;
  End;
  glDisable(GL_BLEND);
End;

{ 6. eclairage : grille 16 x 16 ondulee, trois lumieres, speculaire }
Procedure BLights;
Var F, I, J : LongInt; X, Y, Z0, Z1, Z2, Z3 : Single;
  Function Hz(A, B : LongInt) : Single;
  Begin
    Hz := 0.25 * Sin(A * 0.7 + F * 0.3) * Cos(B * 0.5);
  End;
Begin
  BReset;
  MSpec[0] := 1; MSpec[1] := 1; MSpec[2] := 0.9; MSpec[3] := 1;
  LP1[0] := -2; LP1[1] := 1; LP1[2] := -4; LP1[3] := 1;
  LC1[0] := 0.2; LC1[1] := 0.9; LC1[2] := 0.3; LC1[3] := 1;
  LP2[0] := 2; LP2[1] := 2; LP2[2] := -3; LP2[3] := 1;
  LD2[0] := -0.3; LD2[1] := -0.6; LD2[2] := -0.7; LD2[3] := 0;
  LC2[0] := 1; LC2[1] := 0.3; LC2[2] := 0.2; LC2[3] := 1;
  glEnable(GL_LIGHTING); glEnable(GL_NORMALIZE);
  glEnable(GL_LIGHT0); glEnable(GL_LIGHT1); glEnable(GL_LIGHT2);
  glLightfv(GL_LIGHT0, $1203, LongInt(@LPos));
  glLightfv(GL_LIGHT0, $1201, LongInt(@LDif));
  glLightfv(GL_LIGHT0, $1202, LongInt(@MSpec));
  glLightfv(GL_LIGHT1, $1203, LongInt(@LP1));
  glLightfv(GL_LIGHT1, $1201, LongInt(@LC1));
  glLightf(GL_LIGHT1, $1208, FB(0.15));
  glLightfv(GL_LIGHT2, $1203, LongInt(@LP2));
  glLightfv(GL_LIGHT2, $1201, LongInt(@LC2));
  glLightfv(GL_LIGHT2, $1204, LongInt(@LD2));
  glLightf(GL_LIGHT2, $1206, FB(35));
  glLightf(GL_LIGHT2, $1205, FB(4));
  glMaterialfv($408, $1202, LongInt(@MSpec));
  glMaterialf($408, $1601, FB(20));
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    glLoadIdentity;
    glTranslatef(FB(0), FB(-0.3), FB(-7));
    glRotatef(FB(-60 + F * 4), FB(1), FB(0), FB(0));
    glRotatef(FB(F * 7), FB(0), FB(0), FB(1));
    glBegin(GL_QUADS);
    For J := 0 To 15 Do
      For I := 0 To 15 Do
      Begin
        X := I * 0.4 - 3.2; Y := J * 0.4 - 3.2;
        Z0 := Hz(I, J); Z1 := Hz(I + 1, J); Z2 := Hz(I + 1, J + 1); Z3 := Hz(I, J + 1);
        glNormal3f(FB(Z0 - Z1), FB(Z0 - Z3), FB(0.4));
        glVertex3f(FB(X), FB(Y), FB(Z0));
        glVertex3f(FB(X + 0.4), FB(Y), FB(Z1));
        glVertex3f(FB(X + 0.4), FB(Y + 0.4), FB(Z2));
        glVertex3f(FB(X), FB(Y + 0.4), FB(Z3));
      End;
    glEnd;
    TStop;
    ReadCrc;
  End;
  glDisable(GL_NORMALIZE);
End;

{ 7. melanges, test alpha, brouillard EXP2 }
Procedure BBlend;
Const SF : Array[0..3] Of LongInt = (1, $0306, $0302, $0307);
      DF : Array[0..3] Of LongInt = (1, 0, $0303, 1);
Var F, I : LongInt; X, Y : Single;
Begin
  BReset;
  glFogi($0B65, $0801);
  glFogf($0B62, FB(0.12));
  glFogfv($0B66, LongInt(@FogC));
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    glBegin(GL_QUADS);
    glColor3f(FB(0.9), FB(0.2), FB(0.1)); glVertex3f(FB(-6), FB(-4), FB(-9));
    glColor3f(FB(0.1), FB(0.9), FB(0.2)); glVertex3f(FB(6), FB(-4), FB(-9));
    glColor3f(FB(0.1), FB(0.2), FB(0.9)); glVertex3f(FB(6), FB(4), FB(-9));
    glColor3f(FB(0.9), FB(0.9), FB(0.9)); glVertex3f(FB(-6), FB(4), FB(-9));
    glEnd;
    glEnable(GL_BLEND);
    For I := 0 To 31 Do
    Begin
      glBlendFunc(SF[I And 3], DF[I And 3]);
      If (I And 4) <> 0 Then
      Begin
        glEnable(GL_ALPHA_TEST); glAlphaFunc($204, FB(0.3));
      End
      Else glDisable(GL_ALPHA_TEST);
      If (I And 8) <> 0 Then glEnable(GL_FOG) Else glDisable(GL_FOG);
      X := Rnd * 7 - 3.5; Y := Rnd * 5 - 2.5;
      glBegin(GL_QUADS);
      glColor4f(FB(Rnd), FB(Rnd), FB(Rnd), FB(0));
      glVertex3f(FB(X - 1), FB(Y - 0.8), FB(-5 - F * 0.5));
      glColor4f(FB(Rnd), FB(Rnd), FB(Rnd), FB(0.5));
      glVertex3f(FB(X + 1), FB(Y - 0.8), FB(-5 - F * 0.5));
      glColor4f(FB(Rnd), FB(Rnd), FB(Rnd), FB(1));
      glVertex3f(FB(X + 1), FB(Y + 0.8), FB(-6 - F * 0.5));
      glColor4f(FB(Rnd), FB(Rnd), FB(Rnd), FB(0.8));
      glVertex3f(FB(X - 1), FB(Y + 0.8), FB(-6 - F * 0.5));
      glEnd;
    End;
    glDisable(GL_BLEND); glDisable(GL_ALPHA_TEST); glDisable(GL_FOG);
    TStop;
    ReadCrc;
  End;
End;

{ 8. lignes, points, glPolygonMode }
Procedure BLines;
Var F, I, K : LongInt;
Begin
  BReset;
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    glBegin(GL_LINES);
    For I := 0 To 299 Do
    Begin
      glColor3f(FB(Rnd), FB(Rnd), FB(Rnd));
      glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-4 - Rnd * 6));
      glColor3f(FB(Rnd), FB(Rnd), FB(Rnd));
      glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-4 - Rnd * 6));
    End;
    glEnd;
    glBegin(GL_LINE_STRIP);
    For I := 0 To 99 Do
    Begin
      glColor3f(FB(1), FB(I / 100), FB(0));
      glVertex3f(FB(Sin(I * 0.2 + F) * 3), FB(Cos(I * 0.13) * 2), FB(-5));
    End;
    glEnd;
    glBegin(GL_POINTS);
    For I := 0 To 599 Do
    Begin
      glColor3f(FB(Rnd), FB(1), FB(Rnd));
      glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-4 - Rnd * 6));
    End;
    glEnd;
    For K := 0 To 1 Do
    Begin
      If K = 0 Then glPolygonMode($408, $1B01) Else glPolygonMode($408, $1B00);
      glBegin(GL_TRIANGLES);
      For I := 0 To 39 Do
      Begin
        glColor3f(FB(Rnd), FB(Rnd), FB(1));
        glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-6));
        glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-6));
        glVertex3f(FB(Rnd * 8 - 4), FB(Rnd * 6 - 3), FB(-6));
      End;
      glEnd;
    End;
    glPolygonMode($408, $1B02);
    TStop;
    ReadCrc;
  End;
End;

{ 9. deux unites de texture (GL_ARB_multitexture) }
Procedure BMulti;
Var F, I : LongInt; X, Y : Single;
Begin
  BReset;
  glActiveTextureARB($84C1);
  glEnable(GL_TEXTURE_2D);
  glBindTexture(GL_TEXTURE_2D, BTex[3]);
  glTexEnvi($2300, $2200, $0104);
  glActiveTextureARB($84C0);
  glEnable(GL_TEXTURE_2D);
  glBindTexture(GL_TEXTURE_2D, BTex[0]);
  glTexEnvi($2300, $2200, $2100);
  For F := 0 To 2 Do
  Begin
    TStart;
    glClear($4100);
    For I := 0 To 5 Do
    Begin
      X := (I Mod 3) * 2.4 - 2.4; Y := (I Div 3) * 2.2 - 1.1;
      glColor3f(FB(1), FB(0.8), FB(0.6));
      glBegin(GL_QUADS);
      glTexCoord2f(FB(0), FB(0)); glMultiTexCoord2fARB($84C1, FB(0), FB(0));
      glVertex3f(FB(X - 1), FB(Y - 1), FB(-6 - F * 0.3));
      glTexCoord2f(FB(2), FB(0)); glMultiTexCoord2fARB($84C1, FB(1), FB(0));
      glVertex3f(FB(X + 1), FB(Y - 1), FB(-6));
      glTexCoord2f(FB(2), FB(2)); glMultiTexCoord2fARB($84C1, FB(1), FB(1));
      glVertex3f(FB(X + 1), FB(Y + 1), FB(-7));
      glTexCoord2f(FB(0), FB(2)); glMultiTexCoord2fARB($84C1, FB(0), FB(1));
      glVertex3f(FB(X - 1), FB(Y + 1), FB(-7 - F * 0.3));
      glEnd;
    End;
    TStop;
    ReadCrc;
  End;
  glActiveTextureARB($84C1);
  glDisable(GL_TEXTURE_2D);
  glActiveTextureARB($84C0);
  glDisable(GL_TEXTURE_2D);
End;

{ 10. glDrawPixels (20 fois) et glReadPixels (10 fois) }
Procedure BPixels;
Var I, X, Y, P : LongInt;
Begin
  BReset;
  For Y := 0 To 95 Do
    For X := 0 To 127 Do
    Begin
      P := (Y * 128 + X) * 4;
      PixImg[P] := X * 2; PixImg[P + 1] := Y * 2; PixImg[P + 2] := (X * Y) And 255;
      PixImg[P + 3] := 255;
    End;
  Ortho2D;
  glDisable(GL_DEPTH_TEST);
  TStart;
  glClear($4100);
  For I := 0 To 19 Do
  Begin
    glRasterPos2i((I * 37) Mod (BW - 100), (I * 23) Mod (BH - 80));
    glDrawPixels(128, 96, GL_RGBA_, GL_UBYTE, LongInt(@PixImg));
  End;
  For I := 0 To 9 Do
    glReadPixels(0, 0, BW, BH, GL_RGBA_, GL_UBYTE, LongInt(@RdBuf));
  TStop;
  ReadCrc;
End;

{ 11. tableaux entrelaces (T2F_C4UB_V3F), glScissor, couleur unie }
Procedure BArrays;
Var F, I, J, P, K : LongInt; C : LongInt; Q : ^LongInt;
Begin
  BReset;
  For J := 0 To 23 Do
    For I := 0 To 23 Do
    Begin
      P := (J * 24 + I) * 6;
      Grid[P] := I / 8; Grid[P + 1] := J / 8;
      C := ((I * 10) And 255) Or (((J * 10) And 255) Shl 8) Or ($C0 Shl 16) Or (LongInt($FF) Shl 24);
      Q := @Grid[P + 2]; Q^ := C;
      Grid[P + 3] := I * 0.3 - 3.45; Grid[P + 4] := J * 0.25 - 2.9;
      Grid[P + 5] := -6 - 0.5 * Sin(I * 0.5) * Cos(J * 0.4);
    End;
  K := 0;
  For J := 0 To 22 Do
    For I := 0 To 22 Do
    Begin
      P := J * 24 + I;
      GridI[K] := P; GridI[K + 1] := P + 1; GridI[K + 2] := P + 25;
      GridI[K + 3] := P; GridI[K + 4] := P + 25; GridI[K + 5] := P + 24;
      K := K + 6;
    End;
  glEnable(GL_TEXTURE_2D);
  glBindTexture(GL_TEXTURE_2D, BTex[1]);
  glInterleavedArrays($2A29, 0, LongInt(@Grid));
  For F := 0 To 4 Do
  Begin
    TStart;
    glClear($4100);
    glEnable(GL_TEXTURE_2D);
    glDrawElements(GL_TRIANGLES, 23 * 23 * 6, $1403, LongInt(@GridI));
    glDisable(GL_TEXTURE_2D);
    glEnable(GL_SCISSOR_TEST);
    glScissor(40 + F * 10, 30, 200, 150);
    glShadeModel($1D00);
    glBegin(GL_TRIANGLE_FAN);
    glColor3f(FB(1), FB(1), FB(0)); glVertex3f(FB(0), FB(0), FB(-4));
    For I := 0 To 12 Do
    Begin
      glColor3f(FB(I / 12), FB(0.3), FB(1 - I / 12));
      glVertex3f(FB(Cos(I * 0.5236) * 1.8), FB(Sin(I * 0.5236) * 1.8), FB(-4));
    End;
    glEnd;
    glShadeModel($1D01);
    glDisable(GL_SCISSOR_TEST);
    glDrawArrays(GL_POINTS, 0, 24 * 24);
    TStop;
    ReadCrc;
  End;
  glDisableClientState($8074); glDisableClientState($8076);
  glDisableClientState($8078);
End;

Procedure Bench;
Var R, T0 : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  BW := Rc[2] - Rc[0]; BH := Rc[3] - Rc[1];
  If BW > BMaxW Then BW := BMaxW;
  If BH > BMaxH Then BH := BMaxH;
  Log('GLBENCH debut : zone client ' + IStr(BW) + ' x ' + IStr(BH));
  CrcInit;
  BTexInit;
  For R := 1 To 2 Do
  Begin
    Log('GLBENCH tour ' + IStr(R));
   
    TTot := 0; T0 := Ms;
    TAcc := 0; CrcV := 0; BScene; Report('scene');
    TAcc := 0; CrcV := 0; BSwap; Report('recopie');
    TAcc := 0; CrcV := 0; BClear; Report('effacement');
    TAcc := 0; CrcV := 0; BGouraud; Report('gouraud');
    TAcc := 0; CrcV := 0; BTextures; Report('textures');
    TAcc := 0; CrcV := 0; BLights; Report('eclairage');
    TAcc := 0; CrcV := 0; BBlend; Report('melange');
    TAcc := 0; CrcV := 0; BLines; Report('lignes');
    TAcc := 0; CrcV := 0; BMulti; Report('multitexture');
    TAcc := 0; CrcV := 0; BPixels; Report('pixels');
    TAcc := 0; CrcV := 0; BArrays; Report('tableaux');
    Log('GLBENCH total ' + IStr(R) + ' : ' + IStr(TTot) + ' ms (tour complet ' + IStr(Ms - T0) +
        ' ms), erreur GL ' + IStr(glGetError));
  End;
  Log('GLBENCH fin');
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_SIZE : Resize;
    WM_PAINT :
    Begin
      Hps := WinBeginPaint(H, 0, 0);
      Dummy := WinEndPaint(Hps);
      If Hgc <> 0 Then Dummy := pglSwapBuffers(Hab, H);
    End;
    WM_TIMER : Render;
    WM_CHAR :
      If ((Mp1 And KC_KEYUP) = 0) And ((Mp1 And KC_VIRTUALKEY) <> 0) And (((Mp2 Shr 16) And $FFFF) = VK_ESC) Then
        Dummy := WinPostMsg(H, WM_CLOSE, 0, 0)
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Var
  Fl, Sw, Sh, Fw, Fh, X, Y : LongInt;
  Rc : Array[0..3] Of LongInt;
  Qmsg : Array[0..7] Of LongInt;
  BenchMode : Boolean;
  Arg : String;

BEGIN
  FpuCw := $037F;
  asm
    fldcw FpuCw
  end;
  Hgc := 0; Frame0 := 0;
  Arg := ParamStr(1);
  BenchMode := (Arg = '/BENCH') Or (Arg = '/bench') Or (Arg = '-BENCH') Or (Arg = '/BENCHV');
  BenchV := Arg = '/BENCHV';
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('GLTEST'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('GLTEST'), Z2('Essai OpenGL'), 0, 0, 0,
                              LongInt(@Client));
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 384; Rc[3] := 288;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  GLInit;
  If Hgc = 0 Then
  Begin
    Log('GLTEST : OPENGL.DLL ne cree pas de contexte');
    Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z('OpenGL (OPENGL.DLL) ne peut pas creer de contexte.'),
                           Z2('Essai OpenGL'), 0, $40);
  End
  Else If BenchMode Then Bench
  Else Dummy := WinStartTimer(Hab, Client, 1, 40);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If Not BenchMode Then
    While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinStopTimer(Hab, Client, 1);
  If Hgc <> 0 Then
  Begin
    Dummy := pglMakeCurrent(Hab, 0, 0);
    Dummy := pglDestroyContext(Hab, Hgc);
  End;
  Dummy := WinDestroyWindow(Frame);
END.
