{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -CAPPLEIIBIN)
  @description: BARRES - les 16 couleurs de la basse resolution de
                l'Apple II.
}

{ Compile par "OS2PC -CAPPLEIIBIN BARRES.PAS BARRES.BIN". Le programme
  passe en basse resolution (commutateurs $C050 graphique, $C053 mixte,
  $C054 page 1, $C056 basse resolution) et ecrit directement la memoire
  de l'ecran : la ligne L de blocs (0 a 47) est la moitie basse (L paire)
  ou haute (L impaire) des octets de la ligne de texte L Div 2, a
  l'adresse $400 + (T Mod 8) x 128 + (T Div 8) x 40 (table Ligne,
  calculee une fois). Seize barres
  verticales, une par couleur ; les quatre lignes du bas (texte) donnent
  la legende. Une touche ramene l'ecran de texte et le BASIC. }

Program Barres;

Procedure Cout(C : Byte); External $FDED;
Procedure CrOut; External $FD8E;
Procedure Home; External $FC58;

Var T, X, C, K : Byte;
    A : Word;
    Ligne : Array[0..19] Of Word;

Procedure Ecrire(P : Word);
Var J : Byte;
Begin
  J := 0;
  While Mem[P + J] <> 0 Do
  Begin
    Cout(Mem[P + J] Or $80);
    Inc(J);
  End;
End;

Begin
  Home;
  For T := 0 To 19 Do Ligne[T] := $400 + (T And 7) * 128 + (T Shr 3) * 40;
  For X := 0 To 39 Do
  Begin
    C := (X * 2) Div 5;
    C := C * 17;
    For T := 0 To 19 Do Mem[Ligne[T] + X] := C;
  End;
  { les 4 lignes de texte du bas (20 a 23) }
  Mem[$25] := 20;
  CrOut;
  Ecrire('LES 16 COULEURS DE LA BASSE RESOLUTION');
  CrOut;
  Ecrire('(OS2PC -CAPPLEIIBIN) UNE TOUCHE...');
  K := Mem[$C050];
  K := Mem[$C053];
  K := Mem[$C054];
  K := Mem[$C056];
  K := Mem[$C010];
  While Mem[$C000] < $80 Do ;
  K := Mem[$C010];
  K := Mem[$C051];
  Home;
End.
