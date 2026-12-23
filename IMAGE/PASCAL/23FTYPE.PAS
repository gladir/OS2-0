{ Fichiers types (File Of) : acces direct avec Seek et FileSize

  Exemple 23 de Pascal Developer (C:\PASCAL).

  Un fichier type contient des enregistrements de meme taille : Write et
  Read les ecrivent et les lisent tels quels (en binaire). Seek(F, N)
  place la lecture ou l'ecriture sur l'enregistrement N (le premier est
  0) et FileSize donne leur nombre : on peut modifier une fiche au
  milieu du fichier sans le reecrire. Le fichier STOCK.DAT est ecrit a
  cote du programme. }

Program FichiersTypes;

Type
  TArticle = Record
    Code : LongInt;
    Nom : String[20];
    Quantite : Integer;
    Prix : Real;
  End;

Var
  F : File Of TArticle;
  A : TArticle;
  I : Integer;
  Valeur : Real;

Function Dossier : String;
Var S : String; I : Integer;
Begin
  S := ParamStr(0);
  I := Length(S);
  While (I > 0) And (S[I] <> '\') Do Dec(I);
  Dossier := Copy(S, 1, I);
End;

Procedure Ajouter(C : LongInt; N : String; Q : Integer; P : Real);
Begin
  A.Code := C; A.Nom := N; A.Quantite := Q; A.Prix := P;
  Write(F, A);
End;

Procedure Lister;
Begin
  Seek(F, 0);
  Valeur := 0;
  While Not Eof(F) Do
  Begin
    Read(F, A);
    WriteLn(A.Code:6, '  ', A.Nom, '':20 - Length(A.Nom), A.Quantite:5, A.Prix:9:2);
    Valeur := Valeur + A.Quantite * A.Prix;
  End;
  WriteLn('Valeur du stock : ', Valeur:0:2, ' $');
End;

Begin
  Assign(F, Dossier + 'STOCK.DAT');
  Rewrite(F);
  Ajouter(1001, 'Vis 3 mm', 500, 0.05);
  Ajouter(1002, 'Ecrous', 350, 0.04);
  Ajouter(1003, 'Marteau', 12, 18.99);
  Ajouter(1004, 'Tournevis', 25, 7.49);
  Ajouter(1005, 'Scie', 6, 24.50);
  WriteLn('Fiches : ', FileSize(F), ', taille d''une fiche : ', SizeOf(TArticle), ' octets');
  Lister;

  { acces direct : la fiche 2 (le marteau) }
  Seek(F, 2);
  Read(F, A);
  WriteLn;
  WriteLn('Fiche 2 : ', A.Nom, ', vente de 5 : ', A.Quantite, ' -> ', A.Quantite - 5);
  A.Quantite := A.Quantite - 5;
  Seek(F, 2);
  Write(F, A);

  { une fiche de plus a la fin }
  Seek(F, FileSize(F));
  Ajouter(1006, 'Pinceau', 40, 3.25);
  WriteLn;
  Lister;
  Close(F);
End.
