{ IMPRIM - accessoire de bureau : configuration de l'imprimante.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Lit et ecrit la configuration par XBIOS Setprt (33) : type, couleur,
  pixels par ligne, qualite, port et papier. Les sorties vers
  l'imprimante (PRN:) sont recopiees par l'emulateur dans C:\IMPRIM.TXT.
  Compiler avec le type Accessoire (.ACC). }
PROGRAM Imprim;

CONST
  {$I GEMCONST.PAS}
  NLig = 6;

TYPE
  {$I GEMTYPE.PAS}

VAR
  ap, ev, key, bs, bc, mx, my, kb, i, r : INTEGER;
  msg : Message_Buffer;
  dlg : Dialog_Ptr;
  opt : ARRAY[1..NLig, 0..1] OF INTEGER;
  d_ok, d_ann, d_essai : INTEGER;

{$I GEMSUBS.PAS}

FUNCTION Setprt(config : INTEGER) : INTEGER; XBIOS(33);
FUNCTION Bconout(dev, c : INTEGER) : INTEGER; BIOS(3);

FUNCTION Item(typ, flags, x, y, w : INTEGER; texte : Str255) : INTEGER;
VAR n : INTEGER;
BEGIN
  n := Add_DItem(dlg, typ, flags, x, y, w, 1, 0, $1180);
  IF typ = G_Button THEN Set_DText(dlg, n, texte, System_Font, TE_Center)
  ELSE Set_DText(dlg, n, texte, System_Font, TE_Left);
  Item := n;
END;

PROCEDURE Ligne(l : INTEGER; titre, a, b : Str255);
BEGIN
  { 39 colonnes au plus : le dialogue tient en basse resolution }
  i := Item(G_String, None, 1, 2 + l * 2, 12, titre);
  opt[l, 0] := Item(G_Button, Selectable | Touch_Exit, 13, 2 + l * 2, 12, a);
  opt[l, 1] := Item(G_Button, Selectable | Touch_Exit, 26, 2 + l * 2, 12, b);
END;

PROCEDURE Construire;
BEGIN
  dlg := New_Dialog(24, 0, 0, 39, 19);
  i := Item(G_String, None, 7, 1, 24, 'CONFIGURATION IMPRIMANTE');
  Ligne(1, 'Type :', 'Matricielle', 'Marguerite');
  Ligne(2, 'Couleur :', 'Noir/blanc', 'Couleur');
  Ligne(3, 'Points :', '1280', '960');
  Ligne(4, 'Qualit'#130' :', 'Brouillon', 'Finale');
  Ligne(5, 'Port :', 'Imprimante', 'Modem');
  Ligne(6, 'Papier :', 'Continu', 'Feuille');
  d_essai := Item(G_Button, Selectable | Exit_Btn, 2, 17, 10, 'Essai');
  d_ok := Item(G_Button, Selectable | Exit_Btn | Default, 14, 17, 10, 'OK');
  d_ann := Item(G_Button, Selectable | Exit_Btn, 26, 17, 10, 'Annuler');
  Center_Dialog(dlg);
END;

PROCEDURE Lire;
VAR c, l, b : INTEGER;
BEGIN
  c := Setprt(-1);
  b := 1;
  FOR l := 1 TO NLig DO
  BEGIN
    IF (c & b) <> 0 THEN
    BEGIN
      Obj_SetState(dlg, opt[l, 0], Normal, FALSE);
      Obj_SetState(dlg, opt[l, 1], Selected, FALSE);
    END
    ELSE
    BEGIN
      Obj_SetState(dlg, opt[l, 0], Selected, FALSE);
      Obj_SetState(dlg, opt[l, 1], Normal, FALSE);
    END;
    b := b * 2;
  END;
END;

PROCEDURE Ecrire;
VAR c, l, b : INTEGER;
BEGIN
  c := 0; b := 1;
  FOR l := 1 TO NLig DO
  BEGIN
    IF (Obj_State(dlg, opt[l, 1]) & Selected) <> 0 THEN c := c | b;
    b := b * 2;
  END;
  i := Setprt(c);
END;

PROCEDURE Essai;
VAR s : Str255; k : INTEGER;
BEGIN
  s := 'Page d''essai de l''imprimante ATARIST';
  FOR k := 1 TO LENGTH(s) DO i := Bconout(0, ORD(s[k]));
  i := Bconout(0, 13); i := Bconout(0, 10);
  i := Do_Alert('[1][Page d''essai envoy'#130'e|vers l''imprimante (PRN:),|recopi'#130'e dans C:\IMPRIM.TXT.][ OK ]', 1);
END;

PROCEDURE Panneau;
VAR fini : BOOLEAN; l, k : INTEGER;
BEGIN
  Lire;
  fini := FALSE;
  r := Do_Dialog(dlg, 0);
  REPEAT
    r := r & $7FFF;
    IF (r = d_ok) OR (r = d_ann) THEN fini := TRUE
    ELSE IF r = d_essai THEN
    BEGIN
      End_Dialog(dlg);
      Obj_SetState(dlg, r, Normal, FALSE);
      Ecrire;
      Essai;
      r := Do_Dialog(dlg, 0);
    END
    ELSE
    BEGIN
      FOR l := 1 TO NLig DO
        FOR k := 0 TO 1 DO
          IF r = opt[l, k] THEN
          BEGIN
            Obj_SetState(dlg, opt[l, 1 - k], Normal, TRUE);
            Obj_SetState(dlg, r, Selected, TRUE);
          END;
      r := Redo_Dialog(dlg, 0);
    END;
  UNTIL fini;
  End_Dialog(dlg);
  Obj_SetState(dlg, r, Normal, FALSE);
  IF r = d_ok THEN Ecrire;
END;

BEGIN
  ap := Init_Gem;
  IF ap >= 0 THEN
  BEGIN
    Menu_Register(ap, '  Imprimante');
    Construire;
    WHILE TRUE DO
    BEGIN
      ev := Get_Event(E_Message, 0, 0, 0, 0, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      IF msg[0] = AC_Open THEN Panneau;
    END;
  END;
END.
