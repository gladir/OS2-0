{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CC64ROM)
  @description: DEMO - demonstration de l'emulateur C64 d'OS2-Zero :
                bandes de couleur dans la bordure, une balle (sprite)
                qui rebondit et un texte en couleurs.
}

{ Compilation : OS2PC -Q -CC64ROM DEMO.PAS DEMO.PRG

  Le moteur 6502 natif d'OS2PC (celui de la ROM maison, APPS/C64ROM.PAS)
  sait aussi faire un programme .PRG : le segment Prg commence en $0801
  et le compilateur y met de lui-meme la ligne BASIC "SYS 2061", si bien
  que LOAD"DEMO",8 puis RUN le lancent comme un programme du C64.

  Le programme ecrit sur l'ecran par CHROUT ($FFD2, table de saut du
  KERNAL), copie la forme de la balle dans le bloc 13 ($0340), allume
  le sprite 0, puis tourne : la couleur de la bordure suit la ligne du
  balayage ($D012), d'ou les bandes, et la balle avance d'un point par
  image quand le balayage passe en bas de l'ecran. Une touche rend la
  main au BASIC. }

Program Demo;

Segment Prg = $0801..$9FFF;
Pool Zp = $FB..$FE;
Pool Zp2 = $22..$2A;
Pool Ram = $C000..$CFFF;

Const
  Titre = 'DEMONSTRATION DE L''EMULATEUR C64';
  Ligne2 = 'OS2PC -CC64ROM : 6502 NATIF';
  Ligne3 = 'UNE TOUCHE POUR REVENIR AU BASIC';
  Balle : Array[0..62] Of Byte = (
    $00, $7E, $00, $03, $FF, $C0, $07, $FF, $E0, $1F, $FF, $F8,
    $1F, $FF, $F8, $3F, $FF, $FC, $7F, $FF, $FE, $7F, $FF, $FE,
    $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF, $FF,
    $FF, $FF, $FF, $7F, $FF, $FE, $7F, $FF, $FE, $3F, $FF, $FC,
    $1F, $FF, $F8, $1F, $FF, $F8, $07, $FF, $E0, $03, $FF, $C0,
    $00, $7E, $00);
  Couleurs : Array[0..7] Of Byte = (5, 28, 159, 156, 30, 150, 158, 129);

Var
  X, Y, L, I, Bord : Byte;
  Droite, Bas, Fait : Byte;

Procedure ChrOut(C : Char); Assembler;
Asm
  JSR $FFD2
End;

Procedure Ecrit(S : Word);
Var N, K : Byte;
Begin
  N := Mem[S];
  For K := 1 To N Do
  Begin
    ChrOut(Char(Couleurs[K And 7]));
    ChrOut(Char(Mem[S + K]));
  End;
  ChrOut(#13);
End;

Begin
  Bord := Mem[$D020];
  ChrOut(#147);
  ChrOut(#13);
  Ecrit(Titre);
  ChrOut(#13);
  Ecrit(Ligne2);
  ChrOut(#13);
  Ecrit(Ligne3);
  ChrOut(#154);
  For I := 0 To 62 Do Mem[$0340 + I] := Balle[I];
  Mem[$07F8] := 13;
  Mem[$D027] := 7;
  Mem[$D010] := 0;
  X := 60; Y := 120;
  Droite := 1; Bas := 1; Fait := 0;
  Mem[$D000] := X;
  Mem[$D001] := Y;
  Mem[$D015] := 1;
  Mem[$C6] := 0;
  While Mem[$C6] = 0 Do
  Begin
    L := Mem[$D012];
    Mem[$D020] := L Shr 3;
    If L < 8 Then Fait := 0;
    If (L >= 250) And (Fait = 0) Then
    Begin
      Fait := 1;
      If Droite = 1 Then
      Begin
        Inc(X);
        If X >= 250 Then Droite := 0;
      End
      Else
      Begin
        Dec(X);
        If X <= 24 Then Droite := 1;
      End;
      If Bas = 1 Then
      Begin
        Inc(Y);
        If Y >= 229 Then Bas := 0;
      End
      Else
      Begin
        Dec(Y);
        If Y <= 50 Then Bas := 1;
      End;
      Mem[$D000] := X;
      Mem[$D001] := Y;
    End;
  End;
  Mem[$C6] := 0;
  Mem[$D015] := 0;
  Mem[$D020] := Bord;
End.
