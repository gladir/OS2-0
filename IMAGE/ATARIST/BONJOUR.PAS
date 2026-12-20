{ BONJOUR - premier programme GEM en Personal Pascal.
  Programme original ecrit pour ATARIST (OS2-Zero) : une fenetre avec
  un texte, une alerte du GEM, puis la fin quand on ferme la fenetre.
  Ouvrir dans PASCAL.PRG, puis Compiler -> Tout faire et executer. }
PROGRAM Bonjour;

CONST
  {$I GEMCONST.PAS}

TYPE
  {$I GEMTYPE.PAS}

VAR
  ap, wh, ev, key, bs, bc, mx, my, kb, r : INTEGER;
  msg : Message_Buffer;
  fini : BOOLEAN;

{$I GEMSUBS.PAS}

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
      Text_Color(Black);
      Draw_String(16, 24, 'Bonjour depuis Personal Pascal !');
      Draw_String(16, 48, 'Fermez la fen'#136'tre pour quitter.');
      Set_Window(0);
    END;
    Next_Rect(wh, x, y, w, h);
  END;
  Show_Mouse;
END;

BEGIN
  ap := Init_Gem;
  IF ap >= 0 THEN
  BEGIN
    wh := New_Window(G_Name | G_Close | G_Move, ' Bonjour ', 0, 0, 0, 0);
    Open_Window(wh, 8, 40, 300, 100);
    r := Do_Alert('[1][Bonjour !|Premier programme GEM|en Personal Pascal.][ OK ]', 1);
    fini := FALSE;
    WHILE NOT fini DO
    BEGIN
      ev := Get_Event(E_Message, 0, 0, 0, 0, FALSE, 0, 0, 0, 0, FALSE, 0, 0, 0, 0,
                      msg, key, bs, bc, mx, my, kb);
      CASE msg[0] OF
        WM_Redraw : IF msg[3] = wh THEN Dessiner(msg[4], msg[5], msg[6], msg[7]);
        WM_Topped : IF msg[3] = wh THEN Bring_To_Front(wh);
        WM_Moved : IF msg[3] = wh THEN Set_WSize(wh, msg[4], msg[5], msg[6], msg[7]);
        WM_Closed : fini := TRUE;
      END;
    END;
    Close_Window(wh);
    Delete_Window(wh);
    Exit_Gem;
  END;
END.
