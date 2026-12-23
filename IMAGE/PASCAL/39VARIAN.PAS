{ Enregistrements a variantes : un Record dont les champs changent

  Exemple 39 de Pascal Developer (C:\PASCAL).

  La partie variante d'un Record (Case Genre : TGenre Of ...) donne des
  champs differents selon la valeur d'un champ selecteur : un cercle a
  un rayon, un rectangle une largeur et une hauteur. Les variantes se
  partagent la meme memoire : SizeOf donne la taille de la plus grande.
  Une variante sans selecteur (Case Integer Of) permet aussi de voir
  les memes octets sous deux types (ici un LongInt et ses 4 octets). }

Program Variantes;

Type
  TGenre = (Cercle, Rectangle, Triangle);
  TForme = Record
    Nom : String[10];
    Case Genre : TGenre Of
      Cercle : (Rayon : Real);
      Rectangle : (Largeur, Hauteur : Real);
      Triangle : (A, B, C : Real);
  End;
  TMot = Record
    Case Integer Of
      0 : (Valeur : LongInt);
      1 : (Octets : Array[0..3] Of Byte);
  End;

Function Aire(Const F : TForme) : Real;
Var S : Real;
Begin
  Case F.Genre Of
    Cercle : Aire := Pi * Sqr(F.Rayon);
    Rectangle : Aire := F.Largeur * F.Hauteur;
    Triangle :
      Begin
        { formule de Heron }
        S := (F.A + F.B + F.C) / 2;
        Aire := Sqrt(S * (S - F.A) * (S - F.B) * (S - F.C));
      End;
  End;
End;

Var
  Formes : Array[1..4] Of TForme;
  M : TMot;
  I : Integer;

Begin
  Formes[1].Nom := 'roue'; Formes[1].Genre := Cercle; Formes[1].Rayon := 2;
  Formes[2].Nom := 'porte'; Formes[2].Genre := Rectangle;
  Formes[2].Largeur := 0.9; Formes[2].Hauteur := 2.1;
  Formes[3].Nom := 'voile'; Formes[3].Genre := Triangle;
  Formes[3].A := 3; Formes[3].B := 4; Formes[3].C := 5;
  Formes[4].Nom := 'table'; Formes[4].Genre := Cercle; Formes[4].Rayon := 0.6;
  For I := 1 To 4 Do
  Begin
    Write(Formes[I].Nom, '':8 - Length(Formes[I].Nom));
    Case Formes[I].Genre Of
      Cercle : Write('cercle de rayon ', Formes[I].Rayon:0:1, '          ');
      Rectangle : Write('rectangle ', Formes[I].Largeur:0:1, ' x ', Formes[I].Hauteur:0:1, '          ');
      Triangle : Write('triangle ', Formes[I].A:0:0, '-', Formes[I].B:0:0, '-', Formes[I].C:0:0, '               ');
    End;
    WriteLn('aire ', Aire(Formes[I]):7:3);
  End;
  WriteLn('SizeOf(TForme) = ', SizeOf(TForme), ' octets (les trois variantes se superposent)');
  WriteLn;
  M.Valeur := $12345678;
  WriteLn('LongInt $12345678 vu octet par octet (ordre Intel, poids faible d''abord) :');
  For I := 0 To 3 Do Write('  octet ', I, ' = ', M.Octets[I]);
  WriteLn;
  M.Octets[3] := 0;
  WriteLn('Octet 3 mis '#133' 0 : Valeur = ', M.Valeur);
End.
