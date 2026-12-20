{ CONTROLE - accessoire de bureau : panneau de controle.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Regle l'heure et la date, le clic des touches, la sonnerie, la vitesse
  de repetition du clavier et les couleurs de la palette (XBIOS Setcolor).
  Compiler avec le type Accessoire (.ACC). }
PROGRAM Controle;

CONST
  {$I GEMCONST.PAS}
  conterm = $484;

TYPE
  {$I GEMTYPE.PAS}

VAR
  ap, ev, key, bs, bc, mx, my, kb, i, r, ncol, coul, rez : INTEGER;
  msg : Message_Buffer;
  dlg : Dialog_Ptr;
  d_heure, d_date, d_clic1, d_clic0, d_son1, d_son0 : INTEGER;
  d_rep1, d_rep2, d_rep3, d_ok, d_ann : INTEGER;
  d_moins, d_plus, d_val : ARRAY[0..2] OF INTEGER;
  d_coul : ARRAY[0..15] OF INTEGER;
  pal, palav : ARRAY[0..15] OF INTEGER;
  s : Str255;

{$I GEMSUBS.PAS}

FUNCTION Setcolor(n, c : INTEGER) : INTEGER; XBIOS(7);
FUNCTION Getrez : INTEGER; XBIOS(4);
FUNCTION Kbrate(initial, vitesse : INTEGER) : INTEGER; XBIOS(35);

FUNCTION Deux(n : INTEGER) : Str255;
VAR r : Str255;
BEGIN
  r := '00';
  r[1] := CHR(48 + n DIV 10);
  r[2] := CHR(48 + n MOD 10);
  Deux := r;
END;

FUNCTION Val2(VAR t : Str255; p : INTEGER) : INTEGER;
VAR v, k : INTEGER;
BEGIN
  v := 0;
  FOR k := p TO p + 1 DO
    IF (k <= LENGTH(t)) AND (t[k] >= '0') AND (t[k] <= '9') THEN
      v := v * 10 + ORD(t[k]) - 48;
  Val2 := v;
END;

FUNCTION Item(typ, flags, x, y, w, h : INTEGER; texte : Str255) : INTEGER;
VAR n : INTEGER;
BEGIN
  n := Add_DItem(dlg, typ, flags, x, y, w, h, 0, D_Color(Black, Black, TRUE, 0, White));
  IF typ = G_BoxText THEN
    Set_DText(dlg, n, texte, System_Font, TE_Center)
  ELSE IF typ <> G_Box THEN
    Set_DText(dlg, n, texte, System_Font, TE_Left);
  IF typ = G_Button THEN Set_DText(dlg, n, texte, System_Font, TE_Center);
  Item := n;
END;

PROCEDURE Composante(k : INTEGER);
VAR v : INTEGER;
BEGIN
  CASE k OF
    0 : v := (pal[coul] DIV 256) & 7;
    1 : v := (pal[coul] DIV 16) & 7;
    2 : v := pal[coul] & 7;
  END;
  s := ' ';
  s[1] := CHR(48 + v);
  Set_DText(dlg, d_val[k], s, System_Font, TE_Center);
END;

PROCEDURE Construire;
VAR k, x : INTEGER;
BEGIN
  { 39 colonnes au plus : le dialogue tient aussi en basse resolution
    (320 points = 40 caracteres) }
  dlg := New_Dialog(60, 0, 0, 39, 20);
  i := Item(G_String, None, 9, 1, 22, 1, 'PANNEAU DE CONTROLE');
  i := Item(G_String, None, 2, 3, 8, 1, 'Heure :');
  d_heure := Add_DItem(dlg, G_FText, Editable, 16, 3, 8, 1, 0, $1180);
  Set_DEdit(dlg, d_heure, '__:__:__', '999999', '', System_Font, TE_Left);
  i := Item(G_String, None, 2, 4, 7, 1, 'Date :');
  d_date := Add_DItem(dlg, G_FText, Editable, 16, 4, 10, 1, 0, $1180);
  Set_DEdit(dlg, d_date, '__/__/____', '99999999', '', System_Font, TE_Left);

  i := Item(G_String, None, 2, 6, 13, 1, 'Clic touches :');
  d_clic1 := Item(G_Button, Selectable | Touch_Exit, 18, 6, 7, 1, 'Oui');
  d_clic0 := Item(G_Button, Selectable | Touch_Exit, 28, 6, 7, 1, 'Non');
  i := Item(G_String, None, 2, 8, 13, 1, 'Sonnerie :');
  d_son1 := Item(G_Button, Selectable | Touch_Exit, 18, 8, 7, 1, 'Oui');
  d_son0 := Item(G_Button, Selectable | Touch_Exit, 28, 8, 7, 1, 'Non');
  i := Item(G_String, None, 2, 10, 13, 1, 'R'#130'p'#130'tition :');
  d_rep1 := Item(G_Button, Selectable | Touch_Exit, 3, 11, 9, 1, 'Lente');
  d_rep2 := Item(G_Button, Selectable | Touch_Exit, 15, 11, 9, 1, 'Moyenne');
  d_rep3 := Item(G_Button, Selectable | Touch_Exit, 27, 11, 9, 1, 'Rapide');

  i := Item(G_String, None, 2, 13, 10, 1, 'Couleurs :');
  FOR k := 0 TO 15 DO
  BEGIN
    IF k < ncol THEN
    BEGIN
      x := 4 + k * 2;
      d_coul[k] := Add_DItem(dlg, G_Box, Touch_Exit, x, 14, 1, 1, 1,
                             D_Color(Black, Black, TRUE, 7, k));
    END
    ELSE d_coul[k] := -1;
  END;
  FOR k := 0 TO 2 DO
  BEGIN
    x := 2 + k * 13;
    CASE k OF
      0 : i := Item(G_String, None, x, 15, 6, 1, 'Rouge');
      1 : i := Item(G_String, None, x, 15, 6, 1, 'Vert');
      2 : i := Item(G_String, None, x, 15, 6, 1, 'Bleu');
    END;
    d_moins[k] := Item(G_Button, Selectable | Touch_Exit, x, 16, 3, 1, '-');
    d_val[k] := Item(G_BoxText, None, x + 4, 16, 3, 1, '0');
    d_plus[k] := Item(G_Button, Selectable | Touch_Exit, x + 8, 16, 3, 1, '+');
  END;
  d_ok := Item(G_Button, Selectable | Exit_Btn | Default, 6, 18, 10, 1, 'OK');
  d_ann := Item(G_Button, Selectable | Exit_Btn, 23, 18, 10, 1, 'Annuler');
  Center_Dialog(dlg);
END;

PROCEDURE Lire;
VAR hh, mm, ss, jj, mo, aa, c : INTEGER;
BEGIN
  Get_Time(hh, mm, ss);
  s := CONCAT(Deux(hh), Deux(mm), Deux(ss));
  Set_DEdit(dlg, d_heure, '__:__:__', '999999', s, System_Font, TE_Left);
  Get_Date(mo, jj, aa);
  s := CONCAT(Deux(jj), Deux(mo), Deux(aa DIV 100), Deux(aa MOD 100));
  Set_DEdit(dlg, d_date, '__/__/____', '99999999', s, System_Font, TE_Left);
  c := PEEK(conterm);
  Obj_SetState(dlg, d_clic1, Normal, FALSE); Obj_SetState(dlg, d_clic0, Normal, FALSE);
  Obj_SetState(dlg, d_son1, Normal, FALSE); Obj_SetState(dlg, d_son0, Normal, FALSE);
  IF (c & 1) <> 0 THEN Obj_SetState(dlg, d_clic1, Selected, FALSE)
  ELSE Obj_SetState(dlg, d_clic0, Selected, FALSE);
  IF (c & 4) <> 0 THEN Obj_SetState(dlg, d_son1, Selected, FALSE)
  ELSE Obj_SetState(dlg, d_son0, Selected, FALSE);
  r := Kbrate(-1, -1);
  Obj_SetState(dlg, d_rep1, Normal, FALSE); Obj_SetState(dlg, d_rep2, Normal, FALSE);
  Obj_SetState(dlg, d_rep3, Normal, FALSE);
  IF (r & 255) >= 4 THEN Obj_SetState(dlg, d_rep1, Selected, FALSE)
  ELSE IF (r & 255) >= 2 THEN Obj_SetState(dlg, d_rep2, Selected, FALSE)
  ELSE Obj_SetState(dlg, d_rep3, Selected, FALSE);
  FOR c := 0 TO 15 DO
  BEGIN
    IF c < ncol THEN pal[c] := Setcolor(c, -1) & $777 ELSE pal[c] := 0;
    palav[c] := pal[c];
    IF d_coul[c] >= 0 THEN Obj_SetState(dlg, d_coul[c], Normal, FALSE);
  END;
  coul := 0;
  Obj_SetState(dlg, d_coul[0], Outlined, FALSE);
  FOR c := 0 TO 2 DO Composante(c);
END;

PROCEDURE Changer(k, delta : INTEGER);
VAR r0, g0, b0 : INTEGER;
BEGIN
  r0 := (pal[coul] DIV 256) & 7; g0 := (pal[coul] DIV 16) & 7; b0 := pal[coul] & 7;
  CASE k OF
    0 : r0 := r0 + delta;
    1 : g0 := g0 + delta;
    2 : b0 := b0 + delta;
  END;
  IF r0 < 0 THEN r0 := 0; IF r0 > 7 THEN r0 := 7;
  IF g0 < 0 THEN g0 := 0; IF g0 > 7 THEN g0 := 7;
  IF b0 < 0 THEN b0 := 0; IF b0 > 7 THEN b0 := 7;
  pal[coul] := r0 * 256 + g0 * 16 + b0;
  i := Setcolor(coul, pal[coul]);
  Composante(k);
  Show_Dialog(dlg, d_val[k]);
END;

PROCEDURE Appliquer;
VAR c : INTEGER;
BEGIN
  Get_DEdit(dlg, d_heure, s);
  IF LENGTH(s) >= 4 THEN Set_Time(Val2(s, 1), Val2(s, 3), Val2(s, 5));
  Get_DEdit(dlg, d_date, s);
  IF LENGTH(s) >= 8 THEN Set_Date(Val2(s, 3), Val2(s, 1), Val2(s, 5) * 100 + Val2(s, 7));
  c := PEEK(conterm) & $FA;
  IF (Obj_State(dlg, d_clic1) & Selected) <> 0 THEN c := c | 1;
  IF (Obj_State(dlg, d_son1) & Selected) <> 0 THEN c := c | 4;
  POKE(conterm, c);
  IF (Obj_State(dlg, d_rep1) & Selected) <> 0 THEN r := Kbrate(25, 5)
  ELSE IF (Obj_State(dlg, d_rep2) & Selected) <> 0 THEN r := Kbrate(15, 2)
  ELSE r := Kbrate(8, 1);
END;

{ boutons exclusifs geres par le programme : les boutons radio du GEM
  sont groupes par parent, et tous les articles d'un dialogue de
  Personal Pascal ont la racine pour parent }
PROCEDURE Choix(a, b, c, r : INTEGER);
BEGIN
  IF a <> r THEN Obj_SetState(dlg, a, Normal, TRUE);
  IF b <> r THEN Obj_SetState(dlg, b, Normal, TRUE);
  IF (c >= 0) AND (c <> r) THEN Obj_SetState(dlg, c, Normal, TRUE);
  Obj_SetState(dlg, r, Selected, TRUE);
END;

PROCEDURE Panneau;
VAR fini : BOOLEAN; k : INTEGER;
BEGIN
  Lire;
  fini := FALSE;
  r := Do_Dialog(dlg, d_heure);
  REPEAT
    r := r & $7FFF;
    IF (r = d_ok) OR (r = d_ann) THEN fini := TRUE
    ELSE
    BEGIN
      FOR k := 0 TO 15 DO
        IF (d_coul[k] >= 0) AND (r = d_coul[k]) THEN
        BEGIN
          Obj_SetState(dlg, d_coul[coul], Normal, FALSE);
          Obj_SetState(dlg, d_coul[k], Outlined, FALSE);
          coul := k;
          Composante(0); Composante(1); Composante(2);
          Show_Dialog(dlg, 0);
        END;
      IF (r = d_clic1) OR (r = d_clic0) THEN Choix(d_clic1, d_clic0, -1, r);
      IF (r = d_son1) OR (r = d_son0) THEN Choix(d_son1, d_son0, -1, r);
      IF (r = d_rep1) OR (r = d_rep2) OR (r = d_rep3) THEN Choix(d_rep1, d_rep2, d_rep3, r);
      FOR k := 0 TO 2 DO
      BEGIN
        IF r = d_moins[k] THEN BEGIN Changer(k, -1); Obj_SetState(dlg, r, Normal, TRUE); END;
        IF r = d_plus[k] THEN BEGIN Changer(k, 1); Obj_SetState(dlg, r, Normal, TRUE); END;
      END;
      r := Redo_Dialog(dlg, d_heure);
    END;
  UNTIL fini;
  End_Dialog(dlg);
  Obj_SetState(dlg, r, Normal, FALSE);
  IF r = d_ok THEN Appliquer
  ELSE
    FOR k := 0 TO ncol - 1 DO i := Setcolor(k, palav[k]);
END;

BEGIN
  ap := Init_Gem;
  IF ap >= 0 THEN
  BEGIN
    Menu_Register(ap, '  Panneau de contr'#147'le');
    rez := Getrez;
    IF rez = 0 THEN ncol := 16 ELSE IF rez = 1 THEN ncol := 4 ELSE ncol := 2;
    Construire;
    WHILE TRUE DO
    BEGIN
      ev := Get_Event(E_Message, 0, 0, 0, 0, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      IF msg[0] = AC_Open THEN Panneau;
    END;
  END;
END.
