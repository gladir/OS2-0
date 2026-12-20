{ DEMOGEM - demonstration du GEM ecrite en Personal Pascal.
  Programme original pour ATARIST (OS2-Zero) : une fenetre redimension-
  nable ou l'on choisit, par le menu Demo, une figure animee (lignes
  rebondissantes, courbes de Lissajous, cercles, motifs de remplissage,
  texte) ; le menu Couleurs fait tourner la palette. Montre les menus,
  les fenetres (redessin rectangle par rectangle), les evenements de la
  minuterie, les boites d'alerte et le dessin du VDI. }
PROGRAM DemoGem;

CONST
  {$I GEMCONST.PAS}
  NL = 12;

TYPE
  {$I GEMTYPE.PAS}

VAR
  wh, ev, key, bs, bc, mx, my, kb, i, r, demo, etape, ncol : INTEGER;
  msg : Message_Buffer;
  menu : Menu_Ptr;
  t_demo, t_coul, i_lig, i_lis, i_cer, i_mot, i_txt, i_quit, i_tour, i_norm : INTEGER;
  ax, ay, bx, by, vax, vay, vbx, vby : INTEGER;
  hx1, hy1, hx2, hy2 : ARRAY[0..NL] OF INTEGER;
  fini, tourne : BOOLEAN;
  dx, dy, dw, dh : INTEGER;
  pal0 : ARRAY[0..15] OF INTEGER;

{$I GEMSUBS.PAS}

FUNCTION Setcolor(n, c : INTEGER) : INTEGER; XBIOS(7);
FUNCTION Getrez : INTEGER; XBIOS(4);

PROCEDURE Zone(VAR w, h : INTEGER);
VAR x, y : INTEGER;
BEGIN
  Work_Rect(wh, x, y, w, h);
END;

PROCEDURE Couleur(k : INTEGER);
BEGIN
  IF ncol > 2 THEN Line_Color(1 + k MOD (ncol - 1)) ELSE Line_Color(Black);
END;

{ dessine la figure entiere (redessin) }
PROCEDURE Figure(w, h : INTEGER);
VAR k, x, y, n : INTEGER; a : REAL;
BEGIN
  CASE demo OF
    1 : FOR k := 0 TO NL DO
        BEGIN
          Couleur(k);
          Line(hx1[k], hy1[k], hx2[k], hy2[k]);
        END;
    2 : BEGIN
          Couleur(etape);
          n := 360;
          FOR k := 0 TO n DO
          BEGIN
            a := k * 3.14159 / 180.0;
            x := w DIV 2 + ROUND((w DIV 2 - 10) * SIN(3.0 * a + etape * 0.1));
            y := h DIV 2 + ROUND((h DIV 2 - 10) * SIN(2.0 * a));
            IF k = 0 THEN Move_To(x, y) ELSE Line_To(x, y);
          END;
        END;
    3 : FOR k := 1 TO 12 DO
        BEGIN
          Couleur(k + etape);
          Frame_Oval(w DIV 2, h DIV 2, ((k * 13 + etape * 3) MOD 160) + 4, ((k * 9 + etape * 2) MOD 100) + 3);
        END;
    4 : FOR k := 0 TO 23 DO
        BEGIN
          Paint_Color(Black);
          IF ncol > 2 THEN Paint_Color(1 + (k + etape) MOD (ncol - 1));
          Paint_Style(2 + k);
          x := (k MOD 6) * (w DIV 6); y := (k DIV 6) * (h DIV 4);
          Paint_Rect(x + 2, y + 2, w DIV 6 - 4, h DIV 4 - 4);
          Line_Color(Black);
          Frame_Rect(x + 2, y + 2, w DIV 6 - 4, h DIV 4 - 4);
        END;
    5 : BEGIN
          Text_Color(Black);
          Draw_String(20, 30, 'Personal Pascal pour ATARIST');
          Draw_String(20, 50, 'Le GEM est r'#130#130'crit en Pascal :');
          Draw_String(20, 70, 'AES, VDI, bureau et TOS.');
          FOR k := 0 TO 7 DO
          BEGIN
            Text_Color(Black);
            IF ncol > 2 THEN Text_Color(1 + (k + etape) MOD (ncol - 1));
            Draw_String(20 + k * 24 + (etape MOD 8) * 2, 110 + k * 12, 'GEM');
          END;
        END;
  END;
END;

PROCEDURE Dessiner(x0, y0, w0, h0 : INTEGER);
VAR x, y, w, h : INTEGER;
BEGIN
  Hide_Mouse;
  First_Rect(wh, x, y, w, h);
  WHILE (w > 0) AND (h > 0) DO
  BEGIN
    IF Rect_Intersect(x0, y0, w0, h0, x, y, w, h) THEN
    BEGIN
      Set_Clip(x, y, w, h);
      Set_Window(wh);
      Work_Rect(wh, x, y, w, h);
      Paint_Color(White); Paint_Style(1);
      Paint_Rect(0, 0, w, h);
      Figure(w, h);
      Set_Window(0);
    END;
    Next_Rect(wh, x, y, w, h);
  END;
  Show_Mouse;
END;

PROCEDURE Rafraichir;
VAR x, y, w, h : INTEGER;
BEGIN
  Work_Rect(wh, x, y, w, h);
  Dessiner(x, y, w, h);
END;

PROCEDURE Rebond(VAR p, v : INTEGER; max : INTEGER);
BEGIN
  p := p + v;
  IF p < 0 THEN BEGIN p := 0; v := -v; END;
  IF p >= max THEN BEGIN p := max - 1; v := -v; END;
END;

{ une etape des lignes rebondissantes : on efface la plus ancienne }
PROCEDURE Lignes;
VAR x, y, w, h, k : INTEGER;
BEGIN
  Work_Rect(wh, x, y, w, h);
  Rebond(ax, vax, w); Rebond(ay, vay, h); Rebond(bx, vbx, w); Rebond(by, vby, h);
  Hide_Mouse;
  Set_Clip(x, y, w, h);
  Set_Window(wh);
  Line_Color(White);
  Line(hx1[0], hy1[0], hx2[0], hy2[0]);
  FOR k := 0 TO NL - 1 DO
  BEGIN
    hx1[k] := hx1[k + 1]; hy1[k] := hy1[k + 1]; hx2[k] := hx2[k + 1]; hy2[k] := hy2[k + 1];
  END;
  hx1[NL] := ax; hy1[NL] := ay; hx2[NL] := bx; hy2[NL] := by;
  Couleur(etape DIV 8);
  Line(ax, ay, bx, by);
  Set_Window(0);
  Show_Mouse;
END;

PROCEDURE Choisir(d : INTEGER);
VAR k : INTEGER;
BEGIN
  Menu_Check(menu, i_lig, d = 1); Menu_Check(menu, i_lis, d = 2);
  Menu_Check(menu, i_cer, d = 3); Menu_Check(menu, i_mot, d = 4);
  Menu_Check(menu, i_txt, d = 5);
  demo := d; etape := 0;
  ax := 10; ay := 20; bx := 200; by := 120; vax := 7; vay := 5; vbx := -4; vby := 6;
  FOR k := 0 TO NL DO BEGIN hx1[k] := 0; hy1[k] := 0; hx2[k] := 0; hy2[k] := 0; END;
  CASE d OF
    1 : Set_WName(wh, ' D'#130'mo GEM : lignes ');
    2 : Set_WName(wh, ' D'#130'mo GEM : Lissajous ');
    3 : Set_WName(wh, ' D'#130'mo GEM : cercles ');
    4 : Set_WName(wh, ' D'#130'mo GEM : motifs ');
    5 : Set_WName(wh, ' D'#130'mo GEM : texte ');
  END;
  Rafraichir;
END;

PROCEDURE TournerPalette;
VAR k, c : INTEGER;
BEGIN
  IF ncol > 2 THEN
  BEGIN
    c := Setcolor(1, -1);
    FOR k := 1 TO ncol - 2 DO i := Setcolor(k, Setcolor(k + 1, -1));
    i := Setcolor(ncol - 1, c);
  END;
END;

BEGIN
  IF Init_Gem >= 0 THEN
  BEGIN
    IF Getrez = 0 THEN ncol := 16 ELSE IF Getrez = 1 THEN ncol := 4 ELSE ncol := 2;
    FOR i := 0 TO 15 DO IF i < ncol THEN pal0[i] := Setcolor(i, -1);
    menu := New_Menu(16, '  A propos de D'#130'mo GEM...');
    t_demo := Add_MTitle(menu, ' D'#130'mo ');
    t_coul := Add_MTitle(menu, ' Couleurs ');
    i_lig := Add_MItem(menu, t_demo, '  Lignes rebondissantes');
    i_lis := Add_MItem(menu, t_demo, '  Courbe de Lissajous');
    i_cer := Add_MItem(menu, t_demo, '  Cercles');
    i_mot := Add_MItem(menu, t_demo, '  Motifs de remplissage');
    i_txt := Add_MItem(menu, t_demo, '  Texte');
    i_quit := Add_MItem(menu, t_demo, '  Quitter');
    i_tour := Add_MItem(menu, t_coul, '  Faire tourner la palette');
    i_norm := Add_MItem(menu, t_coul, '  Palette d''origine');
    Draw_Menu(menu);
    wh := New_Window(G_Name | G_Close | G_Move | G_Size | G_Full, ' D'#130'mo GEM ', 0, 0, 0, 0);
    Wind_Get(0, WF_WorkXYWH, dx, dy, dw, dh);
    Open_Window(wh, dx + dw DIV 16, dy + dh DIV 12, (dw * 7) DIV 8, (dh * 5) DIV 6);
    fini := FALSE; tourne := FALSE;
    Choisir(1);
    REPEAT
      ev := Get_Event(E_Message | E_Keyboard | E_Timer, 0, 0, 0, 40, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      IF (ev & E_Message) <> 0 THEN
        CASE msg[0] OF
          MN_Selected :
            BEGIN
              IF msg[4] = i_lig THEN Choisir(1)
              ELSE IF msg[4] = i_lis THEN Choisir(2)
              ELSE IF msg[4] = i_cer THEN Choisir(3)
              ELSE IF msg[4] = i_mot THEN Choisir(4)
              ELSE IF msg[4] = i_txt THEN Choisir(5)
              ELSE IF msg[4] = i_quit THEN fini := TRUE
              ELSE IF msg[4] = i_tour THEN
              BEGIN
                tourne := NOT tourne;
                Menu_Check(menu, i_tour, tourne);
              END
              ELSE IF msg[4] = i_norm THEN
              BEGIN
                tourne := FALSE;
                Menu_Check(menu, i_tour, FALSE);
                FOR i := 0 TO ncol - 1 DO r := Setcolor(i, pal0[i]);
              END
              ELSE r := Do_Alert('[1][D'#130'mo GEM|Programme original|en Personal Pascal|pour le GEM d''ATARIST][ OK ]', 1);
              Menu_Normal(menu, msg[3]);
            END;
          WM_Redraw : Dessiner(msg[4], msg[5], msg[6], msg[7]);
          WM_Topped : Bring_To_Front(msg[3]);
          WM_Closed : fini := TRUE;
          WM_Fulled : BEGIN
                        Set_WSize(wh, dx, dy, dw, dh);
                        Rafraichir;
                      END;
          WM_Sized, WM_Moved : Set_WSize(msg[3], msg[4], msg[5], msg[6], msg[7]);
        END;
      IF (ev & E_Keyboard) <> 0 THEN
        IF (key & 255) = 27 THEN fini := TRUE
        ELSE IF ((key & 255) >= 49) AND ((key & 255) <= 53) THEN Choisir((key & 255) - 48);
      IF ((ev & E_Timer) <> 0) AND (wh = Front_Window) THEN
      BEGIN
        etape := etape + 1;
        IF demo = 1 THEN Lignes
        ELSE IF (etape MOD 5) = 0 THEN Rafraichir;
        IF tourne AND ((etape MOD 3) = 0) THEN TournerPalette;
      END;
    UNTIL fini;
    FOR i := 0 TO ncol - 1 DO r := Setcolor(i, pal0[i]);
    Close_Window(wh); Delete_Window(wh);
    Erase_Menu(menu);
    Exit_Gem;
  END;
END.
