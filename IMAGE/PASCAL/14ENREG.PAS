{ Enregistrements (Record) : regrouper des champs, With, tableau de fiches

  Exemple 14 de Pascal Developer (C:\PASCAL).

  Un Record regroupe des champs de types differents sous un seul nom ;
  P.Nom designe le champ Nom de P. With P Do evite de repeter P. Un
  enregistrement peut contenir un autre enregistrement (la date) et
  s'affecter d'un bloc (A := B). }

Program Enregistrements;

Type
  TDate = Record
    Jour, Mois, Annee : Integer;
  End;
  TEleve = Record
    Nom : String[20];
    Naissance : TDate;
    Moyenne : Real;
  End;

Const
  NbEleves = 4;

Var
  Classe : Array[1..NbEleves] Of TEleve;
  Meilleur : TEleve;
  I : Integer;

Procedure Saisir(Var E : TEleve; N : String; J, M, A : Integer; Moy : Real);
Begin
  With E Do
  Begin
    Nom := N;
    Naissance.Jour := J;
    Naissance.Mois := M;
    Naissance.Annee := A;
    Moyenne := Moy;
  End;
End;

Function DateTexte(D : TDate) : String;
Var J, M, A : String[4];
Begin
  Str(D.Jour, J); Str(D.Mois, M); Str(D.Annee, A);
  If Length(J) = 1 Then J := '0' + J;
  If Length(M) = 1 Then M := '0' + M;
  DateTexte := J + '/' + M + '/' + A;
End;

Begin
  Saisir(Classe[1], 'Alice', 14, 3, 2010, 85.5);
  Saisir(Classe[2], 'Bruno', 2, 11, 2009, 78.0);
  Saisir(Classe[3], 'Chlo'#130, 27, 6, 2010, 91.25);
  Saisir(Classe[4], 'David', 9, 1, 2011, 69.75);

  Meilleur := Classe[1];
  For I := 1 To NbEleves Do
  Begin
    With Classe[I] Do
      WriteLn(Nom, '':10 - Length(Nom), DateTexte(Naissance), Moyenne:8:2);
    If Classe[I].Moyenne > Meilleur.Moyenne Then Meilleur := Classe[I];
  End;
  WriteLn;
  WriteLn('Meilleure moyenne : ', Meilleur.Nom, ' (', Meilleur.Moyenne:0:2, ')');
  WriteLn('Taille d''une fiche : ', SizeOf(TEleve), ' octets');
End.
