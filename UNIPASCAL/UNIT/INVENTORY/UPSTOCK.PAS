{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - inventaire : stock par produit et entrepot
                (en main, reserve, disponible), receptions, ajustements,
                reservations des commandes confirmees et livraisons ; chaque
                variation laisse un mouvement (InvMove).
}

Unit UpStock;

Interface

Uses UpCore, UpDb;

{ un produit de la categorie Services n'est pas tenu en stock }
Function Stockable(ProductId : Integer) : Boolean;
Function OnHand(ProductId, WarehouseId : Integer) : Double;
Function Reserved(ProductId, WarehouseId : Integer) : Double;
Function Available(ProductId, WarehouseId : Integer) : Double;
Function StockReceive(ProductId, WarehouseId : Integer; Qty : Double; Ref : String; Var Err : String) : Boolean;
Function StockAdjust(ProductId, WarehouseId : Integer; NewQty : Double; Ref : String; Var Err : String) : Boolean;
Function StockReserve(ProductId, WarehouseId : Integer; Qty : Double; Var Err : String) : Boolean;
Procedure StockRelease(ProductId, WarehouseId : Integer; Qty : Double);
Function StockShip(ProductId, WarehouseId : Integer; Qty : Double; Ref : String; Var Err : String) : Boolean;

Implementation

Function Stockable(ProductId : Integer) : Boolean;
Begin
  Stockable := DbScalar('SELECT Category FROM SalProduct WHERE Id = ' + IntToStr(ProductId)) <> 'Services';
End;

{ ligne de stock du produit dans l'entrepot (creee au besoin) }
Function StockRow(ProductId, WarehouseId : Integer) : Integer;
Var Rs : RecordSet; Id : Integer;
Begin
  Id := 0;
  Rs := Db.Query('SELECT Id, WarehouseId FROM InvStock WHERE ProductId = ' + IntToStr(ProductId));
  While Not Rs.Eof Do
  Begin
    If Rs['WarehouseId'] = WarehouseId Then Id := Rs['Id'];
    Rs.Next;
  End;
  Rs.Close;
  If Id = 0 Then
  Begin
    Db.Execute('INSERT INTO InvStock (ProductId, WarehouseId, QtyOnHand, QtyReserved) VALUES (' + IntToStr(ProductId) + ', ' +
               IntToStr(WarehouseId) + ', 0, 0)');
    Id := Db.LastInsertId;
  End;
  StockRow := Id;
End;

Function StockField(ProductId, WarehouseId : Integer; Field : String) : Double;
Begin
  StockField := NumOf(DbScalar('SELECT ' + Field + ' FROM InvStock WHERE Id = ' + IntToStr(StockRow(ProductId, WarehouseId))));
End;

Function OnHand(ProductId, WarehouseId : Integer) : Double;
Begin
  OnHand := StockField(ProductId, WarehouseId, 'QtyOnHand');
End;

Function Reserved(ProductId, WarehouseId : Integer) : Double;
Begin
  Reserved := StockField(ProductId, WarehouseId, 'QtyReserved');
End;

Function Available(ProductId, WarehouseId : Integer) : Double;
Begin
  Available := StockField(ProductId, WarehouseId, 'QtyOnHand - QtyReserved');
End;

Procedure Move(ProductId, WarehouseId : Integer; Kind : String; Qty : Double; Ref : String);
Begin
  Db.Execute('INSERT INTO InvMove (ProductId, WarehouseId, MoveDate, Kind, Qty, Reference, UserId) VALUES (' +
             IntToStr(ProductId) + ', ' + IntToStr(WarehouseId) + ', ' + SqlS(NowIso) + ', ' + SqlS(Kind) + ', ' + SqlN(Qty) +
             ', ' + SqlS(Clip(Ref, 40)) + ', ' + IntToStr(DbUserId) + ')');
End;

Function StockReceive(ProductId, WarehouseId : Integer; Qty : Double; Ref : String; Var Err : String) : Boolean;
Var R : Integer;
Begin
  StockReceive := False;
  Err := '';
  If Qty <= 0 Then Err := 'La quantité reçue doit être positive.'
  Else If Not Stockable(ProductId) Then Err := 'Ce produit (service) n''est pas tenu en stock.';
  If Err <> '' Then Exit;
  R := StockRow(ProductId, WarehouseId);
  Db.Execute('UPDATE InvStock SET QtyOnHand = QtyOnHand + ' + SqlN(Qty) + ' WHERE Id = ' + IntToStr(R));
  Move(ProductId, WarehouseId, 'Réception', Qty, Ref);
  StockReceive := True;
End;

Function StockAdjust(ProductId, WarehouseId : Integer; NewQty : Double; Ref : String; Var Err : String) : Boolean;
Var R : Integer; Old : Double;
Begin
  StockAdjust := False;
  Err := '';
  If NewQty < 0 Then Err := 'Le stock ne peut pas être négatif.'
  Else If NewQty < Reserved(ProductId, WarehouseId) Then Err := 'Le stock compté est inférieur aux quantités réservées.';
  If Err <> '' Then Exit;
  R := StockRow(ProductId, WarehouseId);
  Old := OnHand(ProductId, WarehouseId);
  Db.Execute('UPDATE InvStock SET QtyOnHand = ' + SqlN(NewQty) + ' WHERE Id = ' + IntToStr(R));
  Move(ProductId, WarehouseId, 'Ajustement', NewQty - Old, Ref);
  StockAdjust := True;
End;

Function StockReserve(ProductId, WarehouseId : Integer; Qty : Double; Var Err : String) : Boolean;
Var R : Integer;
Begin
  StockReserve := False;
  Err := '';
  If Not Stockable(ProductId) Then
  Begin
    StockReserve := True;
    Exit;
  End;
  If Available(ProductId, WarehouseId) < Qty Then
  Begin
    Err := 'Stock insuffisant pour ' + DbScalar('SELECT Code FROM SalProduct WHERE Id = ' + IntToStr(ProductId)) +
           ' : ' + Num2(Available(ProductId, WarehouseId)) + ' disponible(s), ' + Num2(Qty) + ' demandé(s).';
    Exit;
  End;
  R := StockRow(ProductId, WarehouseId);
  Db.Execute('UPDATE InvStock SET QtyReserved = QtyReserved + ' + SqlN(Qty) + ' WHERE Id = ' + IntToStr(R));
  StockReserve := True;
End;

Procedure StockRelease(ProductId, WarehouseId : Integer; Qty : Double);
Var R : Integer;
Begin
  If Not Stockable(ProductId) Then Exit;
  R := StockRow(ProductId, WarehouseId);
  Db.Execute('UPDATE InvStock SET QtyReserved = QtyReserved - ' + SqlN(Qty) + ' WHERE Id = ' + IntToStr(R));
End;

Function StockShip(ProductId, WarehouseId : Integer; Qty : Double; Ref : String; Var Err : String) : Boolean;
Var R : Integer;
Begin
  StockShip := False;
  Err := '';
  If Not Stockable(ProductId) Then
  Begin
    StockShip := True;
    Exit;
  End;
  If OnHand(ProductId, WarehouseId) < Qty Then
  Begin
    Err := 'Stock en main insuffisant pour livrer.';
    Exit;
  End;
  R := StockRow(ProductId, WarehouseId);
  Db.Execute('UPDATE InvStock SET QtyOnHand = QtyOnHand - ' + SqlN(Qty) + ', QtyReserved = QtyReserved - ' + SqlN(Qty) +
             ' WHERE Id = ' + IntToStr(R));
  Move(ProductId, WarehouseId, 'Livraison', -Qty, Ref);
  StockShip := True;
End;

End.
