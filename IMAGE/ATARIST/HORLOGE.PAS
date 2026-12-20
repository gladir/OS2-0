{ HORLOGE - accessoire de bureau : horloge et calendrier.
  Programme original ecrit en Personal Pascal pour ATARIST (OS2-Zero).
  Compiler avec le type Accessoire (.ACC) ; copier HORLOGE.ACC dans C:\
  de la machine pour qu'il soit charge au demarrage du bureau. }
PROGRAM Horloge;

CONST
  {$I GEMCONST.PAS}

TYPE
  {$I GEMTYPE.PAS}

VAR
  ap, wh, ev, key, bs, bc, mx, my, kb, x, y, w, h : INTEGER;
  msg : Message_Buffer;
  maintenant : LONG_INTEGER;
  derniere : LONG_INTEGER;
  s : Str255;
  dx, dy, dw, dh : INTEGER;

{$I GEMSUBS.PAS}

FUNCTION Deux(n : LONG_INTEGER) : Str255;
VAR r : Str255;
BEGIN
  r := '00';
  r[1] := CHR(48 + n DIV 10);
  r[2] := CHR(48 + n MOD 10);
  Deux := r;
END;

FUNCTION Heure : Str255;
VAR hh, mm, ss : INTEGER;
BEGIN
  Get_Time(hh, mm, ss);
  maintenant := hh * 3600 + mm * 60 + ss;
  Heure := CONCAT(Deux(hh), ':', Deux(mm), ':', Deux(ss));
END;

FUNCTION Date : Str255;
VAR jj, mo, aa : INTEGER;
BEGIN
  Get_Date(mo, jj, aa);
  Date := CONCAT(Deux(jj), '/', Deux(mo), '/', Deux(aa DIV 100), Deux(aa MOD 100));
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
      Paint_Color(White); Paint_Style(1);
      Work_Rect(wh, x, y, w, h);
      Paint_Rect(0, 0, w, h);
      Line_Color(Black);
      Frame_Round_Rect(6, 6, w - 12, h - 12);
      Text_Color(Black);
      Draw_String(w DIV 2 - 32, h DIV 2 - 4, Heure);
      Draw_String(w DIV 2 - 40, h DIV 2 + 16, Date);
      Set_Window(0);
    END;
    Next_Rect(wh, x, y, w, h);
  END;
  Show_Mouse;
END;

PROCEDURE Rafraichir;
BEGIN
  Work_Rect(wh, x, y, w, h);
  Dessiner(x, y, w, h);
END;

PROCEDURE Ouvrir;
BEGIN
  IF wh > 0 THEN Bring_To_Front(wh)
  ELSE
  BEGIN
    wh := New_Window(G_Name | G_Close | G_Move, ' Horloge ', 0, 0, 0, 0);
    { en haut a droite du bureau, quelle que soit la resolution }
    Wind_Get(0, WF_WorkXYWH, dx, dy, dw, dh);
    IF wh > 0 THEN Open_Window(wh, dx + dw - 196, dy + 16, 180, 100);
  END;
END;

BEGIN
  ap := Init_Gem;
  IF ap >= 0 THEN
  BEGIN
    Menu_Register(ap, '  Horloge');
    wh := 0;
    derniere := -1;
    WHILE TRUE DO
    BEGIN
      ev := Get_Event(E_Message | E_Timer, 0, 0, 0, 500, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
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
      IF ((ev & E_Timer) <> 0) AND (wh > 0) THEN
      BEGIN
        s := Heure;
        IF maintenant <> derniere THEN
        BEGIN
          derniere := maintenant;
          IF wh = Front_Window THEN Rafraichir;
        END;
      END;
    END;
  END;
END.
