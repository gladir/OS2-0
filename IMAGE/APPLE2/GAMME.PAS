{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CAPPLEIIBIN)
  @description: GAMME - la gamme de do majeur sur le haut-parleur de
                l'Apple II.
}

{ Compile par "OS2PC -CAPPLEIIBIN GAMME.PAS GAMME.BIN". Le haut-parleur
  de l'Apple II est une simple membrane : chaque lecture de $C030 la fait
  basculer. La procedure Note (en assembleur 6502, dans le source Pascal)
  lit $C030 puis attend 9 x P cycles, 256 fois : une note de frequence
  1 020 484 / (18 x P) Hz environ. Le nom de chaque note est affiche par
  COUT ($FDED). }

Program Gamme;

Procedure Cout(C : Byte); External $FDED;
Procedure CrOut; External $FD8E;

Const
  Periode : Array Of Byte = (216, 193, 172, 162, 145, 129, 115, 108);
  Noms : Array Of Byte = ('DO RE MI FA SOLLA SI DO ');

{ une note : P arrive dans A (premier parametre) }
Procedure Note(P : Byte); Assembler;
Asm
  STA $06
  LDA #1
  STA $07
@1:
  LDX #0
@2:
  LDA $C030
  LDY $06
@3:
  NOP
  NOP
  DEY
  BNE @3
  DEX
  BNE @2
  DEC $07
  BNE @1
End;

Var I, K : Byte;

Begin
  CrOut;
  For I := 0 To 7 Do
  Begin
    For K := 0 To 2 Do Cout(Noms[I * 3 + K] Or $80);
    Cout($A0);
    Note(Periode[I]);
  End;
  CrOut;
End.
