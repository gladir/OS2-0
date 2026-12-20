{ DEMOTOS - demonstration d'un programme TOS ecrit en Personal Pascal.
  Programme original pour ATARIST (OS2-Zero), a lancer depuis le bureau
  (DEMOTOS.TOS : la console VT52 du TOS remplace le bureau). Il montre
  les sequences VT52 (effacement, position du curseur, video inverse,
  couleurs en basse et moyenne resolution), la lecture au clavier, le
  calcul en nombres reels (ensemble de Mandelbrot en caracteres) et le
  crible d'Eratosthene. }
PROGRAM DemoTos;

CONST
  Esc = 27;
  NPrem = 400;

VAR
  nom : STRING[40];
  c : CHAR;
  i, j, k, n, rez, ncol, larg : INTEGER;
  crible : ARRAY[2..NPrem] OF BOOLEAN;
  x, y, zx, zy, t : REAL;

FUNCTION Getrez : INTEGER; XBIOS(4);

PROCEDURE Seq(c : CHAR);
BEGIN
  WRITE(CHR(Esc), c);
END;

PROCEDURE Aller(lig, col : INTEGER);
BEGIN
  WRITE(CHR(Esc), 'Y', CHR(32 + lig), CHR(32 + col));
END;

PROCEDURE Encre(k : INTEGER);
BEGIN
  IF ncol > 2 THEN WRITE(CHR(Esc), 'b', CHR(k MOD ncol));
END;

PROCEDURE Attendre;
BEGIN
  Encre(1);
  WRITELN;
  WRITE('Appuyez sur Retour pour continuer...');
  READLN;
END;

PROCEDURE Titre(s : STRING);
BEGIN
  Seq('E');
  Seq('p');
  WRITE(' ', s, ' ');
  Seq('q');
  WRITELN;
  WRITELN;
END;

BEGIN
  rez := Getrez;
  IF rez = 0 THEN ncol := 16 ELSE IF rez = 1 THEN ncol := 4 ELSE ncol := 2;
  IF rez = 0 THEN larg := 38 ELSE larg := 64;
  Seq('E'); Seq('e');
  Titre('D'#130'monstration TOS en Personal Pascal');
  WRITELN('Ce programme tourne dans la console');
  WRITELN('VT52 du TOS d''ATARIST, sans le GEM.');
  WRITELN;
  WRITE('Votre nom : ');
  READLN(nom);
  IF nom = '' THEN nom := 'inconnu';
  WRITELN('Bonjour, ', nom, ' !');
  Attendre;

  Titre('S'#130'quences VT52');
  FOR k := 0 TO 7 DO
  BEGIN
    Aller(4 + k, 4 + k * 3);
    Encre(k + 1);
    WRITE('ATARIST ligne ', k + 1);
  END;
  Encre(1);
  Aller(14, 0);
  Seq('p'); WRITE(' vid'#130'o inverse '); Seq('q');
  WRITE('  normale');
  Attendre;

  Titre('Ensemble de Mandelbrot');
  FOR j := 0 TO 15 DO
  BEGIN
    y := -1.2 + j * 0.16;
    FOR i := 0 TO larg - 1 DO
    BEGIN
      x := -2.1 + i * (2.9 / larg);
      zx := 0.0; zy := 0.0; n := 0;
      WHILE (n < 24) AND (zx * zx + zy * zy < 4.0) DO
      BEGIN
        t := zx * zx - zy * zy + x;
        zy := 2.0 * zx * zy + y;
        zx := t;
        n := n + 1;
      END;
      IF n >= 24 THEN BEGIN Encre(1); WRITE('#'); END
      ELSE BEGIN Encre(2 + n MOD 6); WRITE(COPY(' .:-=+*%', 1 + n MOD 8, 1)); END;
    END;
    WRITELN;
  END;
  Attendre;

  Titre('Nombres premiers (crible)');
  FOR i := 2 TO NPrem DO crible[i] := TRUE;
  FOR i := 2 TO 20 DO
    IF crible[i] THEN
    BEGIN
      j := i * i;
      WHILE j <= NPrem DO BEGIN crible[j] := FALSE; j := j + i; END;
    END;
  k := 0;
  FOR i := 2 TO NPrem DO
    IF crible[i] THEN
    BEGIN
      WRITE(i : 5);
      k := k + 1;
      IF (k MOD (larg DIV 5)) = 0 THEN WRITELN;
    END;
  WRITELN;
  WRITELN;
  WRITELN(k, ' nombres premiers.');
  Attendre;
  Seq('E');
END.
