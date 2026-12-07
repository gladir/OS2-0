{ ARTICLES.P4 - regles de validation (DOMAIN, PATTERN, RANGE, VALIDATE),
  formulaire (FORM / CALL SCREEN) et ecran (SCREEN), tables internes
  (MODIFY, INSERT INDEX, DELETE ADJACENT DUPLICATES, FILTER), MOVE-CORRESPONDING,
  AUTHORITY CHECK, ENQUEUE/DEQUEUE, TRY, TRANSACTION ... EXCEPT et curseur SQL.
  Compiler : PASCAL4 ARTICLES.P4    Lancer : ARTICLES
}
Program Articles;

Domain Code = String[5] Pattern '[A-Z][A-Z0-9]*' Required;

Type
  TArt = Record
    Code : Code;
    Nom : String[20];
    Prix : Decimal[10, 2] Range 0 To 1000;
    Stock : Integer Default 10;
  End;
  TArt2 = Record
    Nom : String[20];
    Code : String[5];
    Autre : Integer;
  End;

Parameters
  PCat : String[10] Default 'OUTILS' Required Label 'Categorie';
  PFull : Boolean Default 'X' Label 'Detail';
SelectOptions
  SCode : String[5];

Var
  Arts : Standard Table Of TArt With Key Code;
  A : TArt;
  B : TArt2;
  Arts2 : Table Of TArt2;
  N, I, Rc : Integer;
  C : Cursor;
  Prix : Decimal[10, 2] Maximum 500;

Form Fiche;
  Title 'Fiche article';
  Field Code : Code Label 'Code';
  Field Nom : String[20] Required Label 'Nom';
  Field Qte : Integer Range 1 To 99;
  Button OK Caption 'Enregistrer';
  Button CANCEL Caption 'Annuler';
End;

Screen Accueil;
  Title 'Accueil';
  Text 'Bienvenue' At 1, 2;
  Field A.Nom At 3, 2;
  Field Prix At 4, 2 Label 'Prix';
  Button OK Caption 'Continuer' At 6, 2;
End;

Validate TArt.Nom;
Begin
  If Nom = 'INTERDIT' Then Message 'Nom interdit' Type 'E';
End;

On Validate
Begin
  If PCat = 'MAUVAIS' Then Message 'Categorie refusee' Type 'E';
End;

Procedure Afficher(Var T : Table Of TArt);
Var X : TArt;
Begin
  Loop At T Into X;
    At First;
      WriteLn('--- debut ---');
    EndAt;
    WriteLn(Sys.TabIndex:2, ' ', X.Code:6, ' ', X.Nom:20, ' ', X.Prix:8, ' ', X.Stock:4);
    At Last;
      WriteLn('--- fin ---');
    EndAt;
  EndLoop;
End;

Begin
  WriteLn('Categorie : ', PCat, ' detail ', PFull);
  For I := 1 To 6 Do
  Begin
    Clear A;
    A.Code := 'A' + IntStr(7 - I);
    A.Nom := 'Article ' + IntStr(I);
    A.Prix := I * 1.25;
    If A.Code In SCode Then Append A To Arts;
  End;
  Describe Table Arts Lines N;
  WriteLn('Lignes : ', N);
  Sort Arts By Code;
  Afficher(Arts);
  Read Table Arts With Key Code = 'A3' Binary Search Into A;
  WriteLn('A3 -> ', Sys.SubRC, ' ', A.Nom, ' idx ', Sys.TabIndex);
  A.Nom := 'Modifie';
  Modify Arts From A Index Sys.TabIndex;
  Insert A Into Arts Index 1;
  Delete Adjacent Duplicates From Arts Comparing Code;
  Filter Arts Where Prix > 2;
  Afficher(Arts);
  Move-Corresponding A To B;
  WriteLn('B : ', B.Nom, ' ', B.Code);
  Move-Corresponding Arts To Arts2;
  WriteLn('Arts2 : ', Lines(Arts2));
  A.Nom := 'INTERDIT';
  Try
    Validate A;
    WriteLn('Valide');
  Except
    WriteLn('Validate refuse : ', Sys.Message, ' rc=', Sys.SubRC);
  End;
  Prix := 600;
  Authority Check Object 'Z_ART' Id 'ACTVT' Field '02';
  WriteLn('Autorisation : ', Sys.SubRC);
  Enqueue 'ART' Key 'A1';
  WriteLn('Verrou : ', Sys.SubRC);
  Dequeue 'ART' Key 'A1';
  Call Screen Fiche;
  WriteLn('Fiche : ', Sys.UCommand);
  Accueil;
  Connect To SQLite 'articles.db' As base2;
  WriteLn('connect ', Sys.SubRC);
  Exec Sql DROP TABLE IF EXISTS t EndExec;
  Exec Sql CREATE TABLE t (a INTEGER, b TEXT) EndExec;
  WriteLn('create ', Sys.SubRC, ' ', Sys.Message);
  For I := 1 To 3 Do
    Insert Into t (a, b) Values (:I, 'x');
  Commit Work;
  Transaction
    Insert Into t (a, b) Values (99, 'y');
    Message 'Echec voulu' Type 'E';
  Except
    WriteLn('Transaction annulee : ', Sys.Message);
  End;
  Open Cursor C For Select a, b From t Order By a;
  Repeat
    Fetch Next Cursor C Into (N, A.Nom);
    If Sys.SubRC = 0 Then WriteLn('curseur ', N, ' ', A.Nom);
  Until Sys.SubRC <> 0;
  Close Cursor C;
  Disconnect base2;
  Free Arts;
  WriteLn('Fin ', Lines(Arts));
End.
