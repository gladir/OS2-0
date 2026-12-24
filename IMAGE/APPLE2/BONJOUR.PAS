{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CAPPLEIIBIN)
  @description: BONJOUR - premier programme binaire pour l'emulateur
                Apple II d'OS2-Zero.
}

{ Compile par "OS2PC -CAPPLEIIBIN BONJOUR.PAS BONJOUR.BIN" : fichier
  binaire de DOS 3.3 (adresse et longueur sur 4 octets, puis le code du
  6502, charge en $0803). Le programme ecrit par les routines du
  moniteur de la ROM (COUT en $FDED, CROUT en $FD8E) : un message, puis
  les carres de 1 a 10 et leur somme, calcules en 16 bits. Il rend la
  main au BASIC par RTS (Fichier -> Ouvrir de l'emulateur, ou
  APPLE2 BONJOUR.BIN). }

Program Bonjour;

Procedure Cout(C : Byte); External $FDED;
Procedure CrOut; External $FD8E;

Var I : Byte;
    W, Somme : Word;

{ chaine terminee par 0 (adresse d'une chaine litterale) }
Procedure Ecrire(P : Word);
Var K : Byte;
Begin
  K := 0;
  While Mem[P + K] <> 0 Do
  Begin
    Cout(Mem[P + K] Or $80);
    Inc(K);
  End;
End;

{ nombre de 0 a 65535 en decimal }
Procedure EcrireNombre(N : Word);
Var D : Array[0..5] Of Byte; K : Byte;
Begin
  K := 0;
  Repeat
    D[K] := N Mod 10;
    N := N Div 10;
    Inc(K);
  Until N = 0;
  Repeat
    Dec(K);
    Cout(D[K] + $B0);
  Until K = 0;
End;

Begin
  CrOut;
  Ecrire('BONJOUR DE PASCAL');
  CrOut;
  Ecrire('(OS2PC -CAPPLEIIBIN)');
  CrOut;
  Somme := 0;
  For I := 1 To 10 Do
  Begin
    W := I * I;
    Somme := Somme + W;
    EcrireNombre(W);
    Cout($A0);
  End;
  CrOut;
  Ecrire('SOMME : ');
  EcrireNombre(Somme);
  CrOut;
End.
