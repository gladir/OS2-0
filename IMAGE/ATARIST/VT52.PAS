{ VT52 - accessoire de bureau : emulateur de terminal VT52.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Une fenetre de 40 colonnes sur 12 lignes : les touches frappees
  partent sur le port serie (BIOS, peripherique 1 = AUX:), les octets
  recus sont affiches avec les sequences VT52 usuelles (ESC A, B, C, D,
  E, H, J, K, Y ligne colonne). Option Echo local (touche F1) pour
  essayer sans modem. Compiler avec le type Accessoire (.ACC). }
PROGRAM Vt52;

CONST
  {$I GEMCONST.PAS}
  NCol = 40;
  NLig = 12;
  Aux = 1;

TYPE
  {$I GEMTYPE.PAS}
  Ligne = STRING[NCol];

VAR
  ap, wh, ev, key, bs, bc, mx, my, kb, i, cx, cy, etat, ylig : INTEGER;
  msg : Message_Buffer;
  ecran : ARRAY[0..NLig] OF Ligne;
  echo : BOOLEAN;
  hc : INTEGER;
  nc, dx, dy, dw, dh, ww : INTEGER;   { colonnes visibles, bureau }
  bo : INTEGER;                       { decalage de la ligne de base (petite police) }

{$I GEMSUBS.PAS}

FUNCTION Bconstat(dev : INTEGER) : INTEGER; BIOS(1);
FUNCTION Bconin(dev : INTEGER) : LONG_INTEGER; BIOS(2);
FUNCTION Bconout(dev, c : INTEGER) : INTEGER; BIOS(3);

PROCEDURE Effacer;
VAR k : INTEGER;
BEGIN
  FOR k := 0 TO NLig - 1 DO ecran[k] := '';
  cx := 0; cy := 0;
END;

PROCEDURE DessinerLigne(k, ox, oy : INTEGER);
VAR s : Ligne;
BEGIN
  s := ecran[k];
  WHILE LENGTH(s) < nc DO s := CONCAT(s, ' ');
  IF LENGTH(s) > nc THEN s := COPY(s, 1, nc);
  Draw_String(ox, oy + (k + 1) * hc - 3 + bo, s);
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
      Text_Color(Black);
      FOR k := 0 TO NLig - 1 DO DessinerLigne(k, 4, 2);
      { curseur }
      Paint_Color(Black);
      Paint_Rect(4 + cx * 8, 2 + (cy + 1) * hc - 2 + bo, 8, 2);
      Set_Window(0);
    END;
    Next_Rect(wh, x, y, w, h);
  END;
  Show_Mouse;
END;

PROCEDURE Rafraichir;
VAR x, y, w, h : INTEGER;
BEGIN
  IF wh > 0 THEN
  BEGIN
    Work_Rect(wh, x, y, w, h);
    Dessiner(x, y, w, h);
  END;
END;

{ redessine seulement les lignes a et b (la ligne du curseur) }
PROCEDURE RafLignes(a, b : INTEGER);
VAR x, y, w, h, t : INTEGER;
BEGIN
  IF wh > 0 THEN
  BEGIN
    IF a > b THEN BEGIN t := a; a := b; b := t; END;
    Work_Rect(wh, x, y, w, h);
    Dessiner(x, y + 2 + bo + a * hc, w, (b - a + 1) * hc);
  END;
END;

PROCEDURE Defiler;
VAR k : INTEGER;
BEGIN
  FOR k := 0 TO NLig - 2 DO ecran[k] := ecran[k + 1];
  ecran[NLig - 1] := '';
END;

PROCEDURE Poser(c : INTEGER);
VAR s : Ligne;
BEGIN
  s := ecran[cy];
  WHILE LENGTH(s) < cx DO s := CONCAT(s, ' ');
  IF cx < LENGTH(s) THEN s[cx + 1] := CHR(c)
  ELSE s := CONCAT(s, CHR(c));
  ecran[cy] := s;
  cx := cx + 1;
  IF cx >= nc THEN
  BEGIN
    cx := 0; cy := cy + 1;
    IF cy >= NLig THEN BEGIN Defiler; cy := NLig - 1; END;
  END;
END;

{ un octet recu (ou tape en echo local), sequences VT52 comprises }
PROCEDURE Recevoir(c : INTEGER);
BEGIN
  CASE etat OF
    0 : IF c = 27 THEN etat := 1
        ELSE IF c = 13 THEN cx := 0
        ELSE IF c = 10 THEN
        BEGIN
          cy := cy + 1;
          IF cy >= NLig THEN BEGIN Defiler; cy := NLig - 1; END;
        END
        ELSE IF c = 8 THEN BEGIN IF cx > 0 THEN cx := cx - 1; END
        ELSE IF c = 7 THEN i := Bconout(2, 7)
        ELSE IF c >= 32 THEN Poser(c);
    1 : BEGIN
          etat := 0;
          CASE c OF
            65 : IF cy > 0 THEN cy := cy - 1;
            66 : IF cy < NLig - 1 THEN cy := cy + 1;
            67 : IF cx < nc - 1 THEN cx := cx + 1;
            68 : IF cx > 0 THEN cx := cx - 1;
            69 : Effacer;
            72 : BEGIN cx := 0; cy := 0; END;
            74 : BEGIN
                   ecran[cy] := COPY(ecran[cy], 1, cx);
                   FOR i := cy + 1 TO NLig - 1 DO ecran[i] := '';
                 END;
            75 : ecran[cy] := COPY(ecran[cy], 1, cx);
            89 : etat := 2;
          END;
        END;
    2 : BEGIN ylig := c - 32; etat := 3; END;
    3 : BEGIN
          etat := 0;
          IF (ylig >= 0) AND (ylig < NLig) THEN cy := ylig;
          IF (c - 32 >= 0) AND (c - 32 < nc) THEN cx := c - 32;
        END;
  END;
END;

PROCEDURE Ouvrir;
BEGIN
  IF wh > 0 THEN Bring_To_Front(wh)
  ELSE
  BEGIN
    wh := New_Window(G_Name | G_Close | G_Move | G_Info, ' Terminal VT52 ', 0, 0, 0, 0);
    Set_WInfo(wh, ' F1 : '#130'cho local   F2 : effacer');
    { basse resolution (320 points) : moins de 40 colonnes visibles }
    Wind_Get(0, WF_WorkXYWH, dx, dy, dw, dh);
    nc := (dw - 16) DIV 8;
    IF nc > NCol THEN nc := NCol;
    IF cx >= nc THEN cx := nc - 1;
    ww := nc * 8 + 8 + 2;
    IF wh > 0 THEN Open_Window(wh, dx + (dw - ww) DIV 2, dy + 16, ww, NLig * hc + 4 + bo + 40);
  END;
END;

BEGIN
  ap := Init_Gem;
  IF ap >= 0 THEN
  BEGIN
    Menu_Register(ap, '  Terminal VT52');
    Sys_Font_Size(i, hc, cx, cy);
    IF hc < 8 THEN hc := 16;
    bo := (16 - hc) DIV 4;
    nc := NCol;
    wh := 0; etat := 0; echo := TRUE;
    Effacer;
    Recevoir(27); Recevoir(69);
    WHILE TRUE DO
    BEGIN
      IF wh > 0 THEN
        ev := Get_Event(E_Message | E_Keyboard | E_Timer, 0, 0, 0, 100, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                        msg, key, bs, bc, mx, my, kb)
      ELSE
        ev := Get_Event(E_Message, 0, 0, 0, 0, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                        msg, key, bs, bc, mx, my, kb);
      IF (ev & E_Message) <> 0 THEN
        CASE msg[0] OF
          AC_Open : Ouvrir;
          AC_Close : wh := 0;
          WM_Redraw : IF msg[3] = wh THEN Dessiner(msg[4], msg[5], msg[6], msg[7]);
          WM_Topped : IF msg[3] = wh THEN Bring_To_Front(wh);
          WM_Closed : IF msg[3] = wh THEN
                      BEGIN
                        Close_Window(wh); Delete_Window(wh); wh := 0;
                      END;
          WM_Moved : IF msg[3] = wh THEN Set_WSize(wh, msg[4], msg[5], msg[6], msg[7]);
        END;
      IF ((ev & E_Keyboard) <> 0) AND (wh > 0) THEN
      BEGIN
        IF (key DIV 256) = $3B THEN
        BEGIN
          echo := NOT echo;
          IF echo THEN Set_WInfo(wh, ' F1 : '#130'cho local (actif)   F2 : effacer')
          ELSE Set_WInfo(wh, ' F1 : '#130'cho local   F2 : effacer');
        END
        ELSE IF (key DIV 256) = $3C THEN BEGIN Effacer; Rafraichir; END
        ELSE IF (key & 255) <> 0 THEN
        BEGIN
          i := Bconout(Aux, key & 255);
          IF echo THEN
          BEGIN
            ylig := cy;
            Recevoir(key & 255);
            IF (key & 255) = 13 THEN Recevoir(10);
            IF (ylig = NLig - 1) AND ((key & 255) = 13) THEN Rafraichir
            ELSE RafLignes(ylig, cy);
          END;
        END;
      END;
      IF ((ev & E_Timer) <> 0) AND (wh > 0) THEN
        IF Bconstat(Aux) <> 0 THEN
        BEGIN
          WHILE Bconstat(Aux) <> 0 DO Recevoir(Bconin(Aux) & 255);
          Rafraichir;
        END;
    END;
  END;
END.
