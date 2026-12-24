{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CC64)
  @description: BONJOUR - premier programme pour l'emulateur C64 d'OS2-Zero,
                compile par OS2PC pour la cible C64 (fichier .PRG).
}

{ Compilation : OS2PC -Q -CC64 BONJOUR.PAS BONJOUR.PRG

  La cible -CC64 d'OS2PC donne un programme .PRG du C64 (chargement en
  $0801, ligne BASIC "SYS" en tete). Le programme affiche une salutation
  et les carres des nombres de 1 a 5 ; "C64 /TEST" le charge et le lance
  pour verifier l'emulateur. }

Program Bonjour;

Var I : Integer;

Begin
  WriteLn('BONJOUR DE OS2PC');
  For I := 1 To 5 Do Write(I * I, ' ');
  WriteLn;
End.
