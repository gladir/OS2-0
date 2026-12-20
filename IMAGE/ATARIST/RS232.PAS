{ RS232 - accessoire de bureau : configuration du port serie.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Vitesse, parite, bits de donnees, bits d'arret et protocole, ecrits
  par XBIOS Rsconf (15). Compiler avec le type Accessoire (.ACC). }
PROGRAM Rs232;

CONST
  {$I GEMCONST.PAS}
  NLig = 5;

TYPE
  {$I GEMTYPE.PAS}

VAR
  ap, ev, key, bs, bc, mx, my, kb, i, r : INTEGER;
  msg : Message_Buffer;
  dlg : Dialog_Ptr;
  opt : ARRAY[1..NLig, 0..5] OF INTEGER;
  nopt, choix : ARRAY[1..NLig] OF INTEGER;
  code : ARRAY[0..5] OF INTEGER;
  d_ok, d_ann : INTEGER;

{$I GEMSUBS.PAS}

FUNCTION Rsconf(vitesse, controle, ucr, rsr, tsr, scr : INTEGER) : LONG_INTEGER; XBIOS(15);

FUNCTION Item(typ, flags, x, y, w : INTEGER; texte : Str255) : INTEGER;
VAR n : INTEGER;
BEGIN
  n := Add_DItem(dlg, typ, flags, x, y, w, 1, 0, $1180);
  IF typ = G_Button THEN Set_DText(dlg, n, texte, System_Font, TE_Center)
  ELSE Set_DText(dlg, n, texte, System_Font, TE_Left);
  Item := n;
END;

PROCEDURE Option(l, k : INTEGER; texte : Str255);
VAR y : INTEGER;
BEGIN
  { trois options par rangee : le dialogue tient en 39 colonnes
    (basse resolution : 40 caracteres) ; la vitesse prend deux rangees }
  IF l = 1 THEN y := 3 ELSE y := 2 + l * 2;
  opt[l, k] := Item(G_Button, Selectable | Touch_Exit, 12 + (k MOD 3) * 9, y + k DIV 3, 8, texte);
  IF k + 1 > nopt[l] THEN nopt[l] := k + 1;
END;

PROCEDURE Construire;
VAR l : INTEGER;
BEGIN
  dlg := New_Dialog(40, 0, 0, 39, 17);
  i := Item(G_String, None, 6, 1, 26, 'CONFIGURATION DU PORT S'#144'RIE');
  FOR l := 1 TO NLig DO nopt[l] := 0;
  i := Item(G_String, None, 1, 3, 10, 'Vitesse :');
  Option(1, 0, '19200'); Option(1, 1, '9600'); Option(1, 2, '4800');
  Option(1, 3, '2400'); Option(1, 4, '1200'); Option(1, 5, '300');
  code[0] := 0; code[1] := 1; code[2] := 2; code[3] := 4; code[4] := 7; code[5] := 9;
  i := Item(G_String, None, 1, 6, 10, 'Parit'#130' :');
  Option(2, 0, 'Aucune'); Option(2, 1, 'Impair'); Option(2, 2, 'Pair');
  i := Item(G_String, None, 1, 8, 10, 'Donn'#130'es :');
  Option(3, 0, '8'); Option(3, 1, '7');
  i := Item(G_String, None, 1, 10, 10, 'Arr'#136't :');
  Option(4, 0, '1'); Option(4, 1, '2');
  i := Item(G_String, None, 1, 12, 10, 'Protocole:');
  Option(5, 0, 'Aucun'); Option(5, 1, 'XON'); Option(5, 2, 'RTS');
  d_ok := Item(G_Button, Selectable | Exit_Btn | Default, 5, 15, 12, 'OK');
  d_ann := Item(G_Button, Selectable | Exit_Btn, 22, 15, 12, 'Annuler');
  Center_Dialog(dlg);
END;

PROCEDURE Marquer;
VAR l, k : INTEGER;
BEGIN
  FOR l := 1 TO NLig DO
    FOR k := 0 TO nopt[l] - 1 DO
      IF k = choix[l] THEN Obj_SetState(dlg, opt[l, k], Selected, FALSE)
      ELSE Obj_SetState(dlg, opt[l, k], Normal, FALSE);
END;

PROCEDURE Lire;
VAR v, u, k : INTEGER; x : LONG_INTEGER;
BEGIN
  x := Rsconf(-2, -1, -1, -1, -1, -1);
  v := x;
  choix[1] := 1;
  FOR k := 0 TO 5 DO IF code[k] = v THEN choix[1] := k;
  x := Rsconf(-1, -1, -1, -1, -1, -1);
  u := (x DIV 16777216) & 255;
  IF (u & 4) = 0 THEN choix[2] := 0 ELSE IF (u & 2) = 0 THEN choix[2] := 1 ELSE choix[2] := 2;
  IF (u & $60) = 0 THEN choix[3] := 0 ELSE choix[3] := 1;
  IF (u & $18) = $18 THEN choix[4] := 1 ELSE choix[4] := 0;
  IF choix[5] < 0 THEN choix[5] := 0;
  Marquer;
END;

PROCEDURE Ecrire;
VAR u : INTEGER; x : LONG_INTEGER;
BEGIN
  u := $80;
  IF choix[2] = 1 THEN u := u | 4;
  IF choix[2] = 2 THEN u := u | 6;
  IF choix[3] = 1 THEN u := u | $20;
  IF choix[4] = 1 THEN u := u | $18 ELSE u := u | $08;
  x := Rsconf(code[choix[1]], choix[5], u, -1, -1, -1);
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
    ELSE
    BEGIN
      FOR l := 1 TO NLig DO
        FOR k := 0 TO nopt[l] - 1 DO
          IF r = opt[l, k] THEN
          BEGIN
            Obj_SetState(dlg, opt[l, choix[l]], Normal, TRUE);
            choix[l] := k;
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
    Menu_Register(ap, '  Port s'#130'rie RS232');
    choix[5] := 0;
    Construire;
    WHILE TRUE DO
    BEGIN
      ev := Get_Event(E_Message, 0, 0, 0, 0, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      IF msg[0] = AC_Open THEN Panneau;
    END;
  END;
END.
