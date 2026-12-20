{ SERPENT - jeu du serpent pour le GEM, a la manette ou au clavier.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Le serpent mange les pommes et grandit ; il ne doit toucher ni les
  murs ni lui-meme. Commandes : manette 1 (port joystick du ST, reliee
  a la manette d'OS2-Zero) ou fleches du clavier ; Espace : pause ;
  Echap : quitter. La manette est lue dans le tampon ou le TOS
  d'ATARIST range le dernier paquet joystick du clavier IKBD ($BB2 :
  bit 0 haut, 1 bas, 2 gauche, 3 droite, 7 bouton). }
PROGRAM Serpent;

CONST
  {$I GEMCONST.PAS}
  NX = 30;
  NY = 18;
  MaxL = 540;
  JoyBuf = $BB2;

TYPE
  {$I GEMTYPE.PAS}

VAR
  wh, ev, key, bs, bc, mx, my, kb, i, r : INTEGER;
  msg : Message_Buffer;
  menu : Menu_Ptr;
  t_jeu, i_nouv, i_pause, i_quit, i_vite : INTEGER;
  sx, sy : ARRAY[0..MaxL] OF INTEGER;
  tete, queue, taille, dx, dy, ndx, ndy, px, py, score, meilleur, delai : INTEGER;
  grille : ARRAY[0..NX, 0..NY] OF BOOLEAN;
  fini, mort, pause, rapide, couleur : BOOLEAN;
  info : Str255;
  cx, cy, rez : INTEGER;   { taille d'une case selon la resolution }

{$I GEMSUBS.PAS}

FUNCTION Getrez : INTEGER; XBIOS(4);

FUNCTION Nombre(n : INTEGER) : Str255;
VAR s : Str255; c : CHAR;
BEGIN
  s := '';
  REPEAT
    c := CHR(48 + n MOD 10);
    s := CONCAT(c, s);
    n := n DIV 10;
  UNTIL n = 0;
  Nombre := s;
END;

PROCEDURE Infos;
BEGIN
  info := CONCAT(' Score : ', Nombre(score), '    Record : ', Nombre(meilleur));
  IF pause THEN info := CONCAT(info, '    (pause)');
  Set_WInfo(wh, info);
END;

{ une case de la grille : 0 vide, 1 serpent, 2 tete, 3 pomme }
PROCEDURE Case_(x, y, quoi : INTEGER);
VAR ox, oy, w, h : INTEGER;
BEGIN
  Work_Rect(wh, ox, oy, w, h);
  Hide_Mouse;
  Set_Clip(ox, oy, w, h);
  Set_Window(wh);
  Paint_Style(1);
  CASE quoi OF
    0 : BEGIN Paint_Color(White); Paint_Rect(x * cx, y * cy, cx, cy); END;
    1 : BEGIN
          IF couleur THEN Paint_Color(Green) ELSE Paint_Color(Black);
          Paint_Rect(x * cx + 1, y * cy + 1, cx - 2, cy - 2);
        END;
    2 : BEGIN
          IF couleur THEN Paint_Color(Blue) ELSE Paint_Color(Black);
          Paint_Rect(x * cx, y * cy, cx, cy);
        END;
    3 : BEGIN
          IF couleur THEN Paint_Color(Red) ELSE Paint_Color(Black);
          Paint_Oval(x * cx + cx DIV 2, y * cy + cy DIV 2, cx DIV 2 - 1, cy DIV 2 - 1);
        END;
  END;
  Set_Window(0);
  Show_Mouse;
END;

PROCEDURE Pomme;
BEGIN
  REPEAT
    px := RANDOM(NX); py := RANDOM(NY);
  UNTIL NOT grille[px, py];
  Case_(px, py, 3);
END;

PROCEDURE Dessiner(x0, y0, w0, h0 : INTEGER);
VAR x, y, w, h, k : INTEGER;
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
      Set_Window(0);
      k := queue;
      WHILE k <> tete DO
      BEGIN
        Case_(sx[k], sy[k], 1);
        k := (k + 1) MOD (MaxL + 1);
      END;
      Case_(sx[tete], sy[tete], 2);
      Case_(px, py, 3);
      Set_Clip(x, y, w, h);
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

PROCEDURE Nouvelle;
VAR x, y : INTEGER;
BEGIN
  FOR x := 0 TO NX DO FOR y := 0 TO NY DO grille[x, y] := FALSE;
  queue := 0; tete := 3; taille := 4;
  FOR x := 0 TO 3 DO
  BEGIN
    sx[x] := 5 + x; sy[x] := NY DIV 2;
    grille[sx[x], sy[x]] := TRUE;
  END;
  dx := 1; dy := 0; ndx := 1; ndy := 0;
  score := 0; mort := FALSE; pause := FALSE;
  REPEAT
    px := RANDOM(NX); py := RANDOM(NY);
  UNTIL NOT grille[px, py];
  Infos;
  Rafraichir;
END;

PROCEDURE Direction(x, y : INTEGER);
BEGIN
  { pas de demi-tour sur place }
  IF (x <> -dx) OR (y <> -dy) THEN BEGIN ndx := x; ndy := y; END;
END;

PROCEDURE Manette;
VAR j : INTEGER;
BEGIN
  j := PEEK(JoyBuf);
  IF (j & 1) <> 0 THEN Direction(0, -1)
  ELSE IF (j & 2) <> 0 THEN Direction(0, 1)
  ELSE IF (j & 4) <> 0 THEN Direction(-1, 0)
  ELSE IF (j & 8) <> 0 THEN Direction(1, 0);
  IF ((j & 128) <> 0) AND mort THEN Nouvelle;
END;

PROCEDURE Avancer;
VAR nx0, ny0, k : INTEGER; mange : BOOLEAN;
BEGIN
  dx := ndx; dy := ndy;
  nx0 := sx[tete] + dx; ny0 := sy[tete] + dy;
  IF (nx0 < 0) OR (nx0 >= NX) OR (ny0 < 0) OR (ny0 >= NY) THEN mort := TRUE
  ELSE IF grille[nx0, ny0] AND NOT ((nx0 = sx[queue]) AND (ny0 = sy[queue])) THEN mort := TRUE;
  IF mort THEN
  BEGIN
    IF score > meilleur THEN meilleur := score;
    Infos;
    r := Do_Alert(CONCAT('[1][Le serpent est mort !|Score : ', Nombre(score), '][Rejouer|Quitter]'), 1);
    IF r = 1 THEN Nouvelle ELSE fini := TRUE;
  END
  ELSE
  BEGIN
  mange := (nx0 = px) AND (ny0 = py);
  IF NOT mange THEN
  BEGIN
    grille[sx[queue], sy[queue]] := FALSE;
    Case_(sx[queue], sy[queue], 0);
    queue := (queue + 1) MOD (MaxL + 1);
  END
  ELSE
  BEGIN
    score := score + 10;
    taille := taille + 1;
    Infos;
  END;
  Case_(sx[tete], sy[tete], 1);
  tete := (tete + 1) MOD (MaxL + 1);
  sx[tete] := nx0; sy[tete] := ny0;
  grille[nx0, ny0] := TRUE;
  Case_(nx0, ny0, 2);
  IF mange THEN Pomme;
  END;
END;

BEGIN
  IF Init_Gem >= 0 THEN
  BEGIN
    rez := Getrez;
    couleur := rez < 2;
    { cases carrees a l'ecran : basse 320x200, moyenne 640x200 (points
      deux fois plus hauts que larges), haute 640x400 }
    IF rez = 0 THEN BEGIN cx := 8; cy := 7; END
    ELSE IF rez = 1 THEN BEGIN cx := 14; cy := 7; END
    ELSE BEGIN cx := 10; cy := 10; END;
    menu := New_Menu(12, '  A propos de Serpent...');
    t_jeu := Add_MTitle(menu, ' Jeu ');
    i_nouv := Add_MItem(menu, t_jeu, '  Nouvelle partie');
    i_pause := Add_MItem(menu, t_jeu, '  Pause         Espace');
    i_vite := Add_MItem(menu, t_jeu, '  Rapide');
    i_quit := Add_MItem(menu, t_jeu, '  Quitter       Echap');
    Draw_Menu(menu);
    wh := New_Window(G_Name | G_Info | G_Close | G_Move, ' Serpent ', 0, 0, 0, 0);
    IF rez = 2 THEN Open_Window(wh, 20, 40, NX * cx + 2, NY * cy + 40)
    ELSE Open_Window(wh, 8, 24, NX * cx + 2, NY * cy + 26);
    FOR i := 1 TO (Clock MOD 97) DO r := RANDOM(10);
    meilleur := 0; rapide := FALSE; delai := 150;
    fini := FALSE;
    Nouvelle;
    REPEAT
      ev := Get_Event(E_Message | E_Keyboard | E_Timer, 0, 0, 0, delai, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      IF (ev & E_Message) <> 0 THEN
        CASE msg[0] OF
          MN_Selected :
            BEGIN
              IF msg[4] = i_nouv THEN Nouvelle
              ELSE IF msg[4] = i_pause THEN BEGIN pause := NOT pause; Infos; END
              ELSE IF msg[4] = i_vite THEN
              BEGIN
                rapide := NOT rapide;
                Menu_Check(menu, i_vite, rapide);
                IF rapide THEN delai := 80 ELSE delai := 150;
              END
              ELSE IF msg[4] = i_quit THEN fini := TRUE
              ELSE r := Do_Alert('[1][Serpent|Jeu original|en Personal Pascal|Manette ou fl'#138'ches][ OK ]', 1);
              Menu_Normal(menu, msg[3]);
            END;
          WM_Redraw : Dessiner(msg[4], msg[5], msg[6], msg[7]);
          WM_Topped : Bring_To_Front(msg[3]);
          WM_Closed : fini := TRUE;
          WM_Moved : Set_WSize(msg[3], msg[4], msg[5], msg[6], msg[7]);
        END;
      IF (ev & E_Keyboard) <> 0 THEN
        CASE key DIV 256 OF
          $48 : Direction(0, -1);
          $50 : Direction(0, 1);
          $4B : Direction(-1, 0);
          $4D : Direction(1, 0);
          $39 : BEGIN pause := NOT pause; Infos; END;
          $01 : fini := TRUE;
        END;
      IF ((ev & E_Timer) <> 0) AND NOT pause AND NOT fini THEN
      BEGIN
        Manette;
        IF wh = Front_Window THEN Avancer;
      END;
    UNTIL fini;
    Close_Window(wh); Delete_Window(wh);
    Erase_Menu(menu);
    Exit_Gem;
  END;
END.
