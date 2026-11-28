{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - produits : code unique, prix et cout positifs,
                marge, categorie (Services : non tenu en stock), produit
                inactif (ne se vend plus, garde son historique).
}

Unit UpProd;

Interface

Uses UpCore, UpDb, UpRel;

Const
  ProductCategories = 'Informatique|Fournitures|Mobilier|Services|Logiciels|Autre';

Type
  TProduct = Record
    Id : Integer;
    Code, Name, Category : String;
    Price, Cost : Double;
    Unit_ : String;
    Taxable, Active, ReorderLevel : Integer;
  End;

Procedure ProductNew(Var P : TProduct);
Function ProductLoad(Id : Integer; Var P : TProduct) : Boolean;
Procedure ProductFromForm(Var P : TProduct);
Function ProductSave(Var P : TProduct; Var Err : String) : Boolean;
Function ProductDelete(Id : Integer; Var Err : String) : Boolean;
{ marge en pourcentage du prix }
Function Margin(Var P : TProduct) : Double;

Implementation

Procedure ProductNew(Var P : TProduct);
Begin
  P.Id := 0; P.Code := ''; P.Name := ''; P.Category := 'Informatique'; P.Price := 0; P.Cost := 0; P.Unit_ := 'unité';
  P.Taxable := 1; P.Active := 1; P.ReorderLevel := 0;
End;

Function ProductLoad(Id : Integer; Var P : TProduct) : Boolean;
Var Rs : RecordSet;
Begin
  ProductNew(P);
  Rs := Db.Query('SELECT * FROM SalProduct WHERE Id = ' + IntToStr(Id));
  ProductLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    P.Id := Rs['Id']; P.Code := Rs['Code']; P.Name := Rs['Name']; P.Category := Rs['Category'];
    P.Price := NumOf(Rs['Price']); P.Cost := NumOf(Rs['Cost']); P.Unit_ := Rs['Unit']; P.Taxable := Rs['Taxable'];
    P.Active := Rs['Active']; P.ReorderLevel := Rs['ReorderLevel'];
  End;
  Rs.Close;
End;

Procedure ProductFromForm(Var P : TProduct);
Begin
  P.Code := UpperCase(Param('Code')); P.Name := Param('Name'); P.Category := Param('Category');
  P.Price := ParamNum('Price'); P.Cost := ParamNum('Cost'); P.Unit_ := Param('Unit');
  P.Taxable := Ord(ParamBool('Taxable')); P.Active := Ord(ParamBool('Active')); P.ReorderLevel := ParamInt('ReorderLevel', 0);
End;

Function ProductSave(Var P : TProduct; Var Err : String) : Boolean;
Begin
  ProductSave := False;
  Err := '';
  If (Length(P.Code) < 2) Or (Pos(' ', P.Code) > 0) Then Err := 'Code obligatoire, sans espace (2 caractères ou plus).'
  Else If P.Name = '' Then Err := 'Le nom du produit est obligatoire.'
  Else If (P.Price < 0) Or (P.Cost < 0) Then Err := 'Le prix et le coût ne peuvent pas être négatifs.'
  Else If P.ReorderLevel < 0 Then Err := 'Le seuil de réapprovisionnement ne peut pas être négatif.'
  Else If DbCount('SalProduct', 'Code = ' + SqlS(P.Code) + ' AND Id <> ' + IntToStr(P.Id)) > 0 Then
    Err := 'Ce code est déjà utilisé par un autre produit.';
  If Err <> '' Then Exit;
  If P.Unit_ = '' Then P.Unit_ := 'unité';
  If P.Id = 0 Then
  Begin
    Db.Execute('INSERT INTO SalProduct (Code, Name, Category, Price, Cost, Unit, Taxable, Active, ReorderLevel, Created) VALUES (' +
               SqlS(P.Code) + ', ' + SqlS(P.Name) + ', ' + SqlS(P.Category) + ', ' + SqlN(P.Price) + ', ' + SqlN(P.Cost) + ', ' +
               SqlS(P.Unit_) + ', ' + IntToStr(P.Taxable) + ', ' + IntToStr(P.Active) + ', ' + IntToStr(P.ReorderLevel) + ', ' +
               SqlS(NowIso) + ')');
    P.Id := Db.LastInsertId;
    Audit('SalProduct', P.Id, 'Création', P.Code + ' ' + P.Name);
  End
  Else
  Begin
    Db.Execute('UPDATE SalProduct SET Code = ' + SqlS(P.Code) + ', Name = ' + SqlS(P.Name) + ', Category = ' + SqlS(P.Category) +
               ', Price = ' + SqlN(P.Price) + ', Cost = ' + SqlN(P.Cost) + ', Unit = ' + SqlS(P.Unit_) + ', Taxable = ' +
               IntToStr(P.Taxable) + ', Active = ' + IntToStr(P.Active) + ', ReorderLevel = ' + IntToStr(P.ReorderLevel) +
               ' WHERE Id = ' + IntToStr(P.Id));
    Audit('SalProduct', P.Id, 'Modification', P.Code);
  End;
  ProductSave := True;
End;

Function ProductDelete(Id : Integer; Var Err : String) : Boolean;
Begin
  ProductDelete := False;
  Err := '';
  If DbCount('SalOrderLine', 'ProductId = ' + IntToStr(Id)) > 0 Then
  Begin
    Err := 'Ce produit figure sur des commandes : rendez-le plutôt inactif.';
    Exit;
  End;
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Product', Id, Err) Then
  Begin
    ProductDelete := False;
    Exit;
  End;
  RelOnDelete('Product', Id);
  Db.Execute('DELETE FROM InvStock WHERE ProductId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM InvMove WHERE ProductId = ' + IntToStr(Id));
  Db.Execute('DELETE FROM SalProduct WHERE Id = ' + IntToStr(Id));
  Audit('SalProduct', Id, 'Suppression', '');
  ProductDelete := True;
End;

Function Margin(Var P : TProduct) : Double;
Begin
  If P.Price <= 0 Then Margin := 0 Else Margin := Round2((P.Price - P.Cost) * 100 / P.Price);
End;

End.
