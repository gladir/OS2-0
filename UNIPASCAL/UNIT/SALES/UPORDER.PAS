{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - commandes : lignes (prix du produit, remise),
                totaux et taxes (TPS, TVQ), cycle Brouillon -> Confirmee
                (limite de credit, reservation du stock) -> Livree (sortie
                du stock) -> Facturee (facture) ; annulation.
}

Unit UpOrder;

Interface

Uses UpCore, UpDb, UpStock, UpInvoic, UpRel;

Type
  TOrder = Record
    Id : Integer;
    OrderNo : String;
    AccountId, ContactId, OppId : Integer;
    OrderDate, Status : String;
    SubTotal, Tax1, Tax2, Total : Double;
    WarehouseId, OwnerId : Integer;
    Notes : String;
  End;

Function OrderLoad(Id : Integer; Var O : TOrder) : Boolean;
Function OrderCreate(AccountId, ContactId, OppId : Integer; Var Err : String) : Integer;
Function OrderSaveHeader(Var O : TOrder; Var Err : String) : Boolean;
Function OrderAddLine(OrderId, ProductId : Integer; Qty, Discount : Double; Var Err : String) : Boolean;
Function OrderRemoveLine(OrderId, LineId : Integer; Var Err : String) : Boolean;
Procedure OrderRecalc(OrderId : Integer);
Function OrderConfirm(OrderId : Integer; Var Err : String) : Boolean;
Function OrderShip(OrderId : Integer; Var Err : String) : Boolean;
{ rend la facture creee }
Function OrderInvoice(OrderId : Integer; Var InvoiceId : Integer; Var Err : String) : Boolean;
Function OrderCancel(OrderId : Integer; Var Err : String) : Boolean;
Function OrderDelete(OrderId : Integer; Var Err : String) : Boolean;
Function TaxName(N : Integer) : String;
Function TaxRate(N : Integer) : Double;

Implementation

Function TaxName(N : Integer) : String;
Begin
  TaxName := Setting('tax' + IntToStr(N) + '.name', 'Taxe ' + IntToStr(N));
End;

Function TaxRate(N : Integer) : Double;
Begin
  TaxRate := NumOf(Setting('tax' + IntToStr(N) + '.rate', '0'));
End;

Function OrderLoad(Id : Integer; Var O : TOrder) : Boolean;
Var Rs : RecordSet;
Begin
  O.Id := 0;
  Rs := Db.Query('SELECT * FROM SalOrder WHERE Id = ' + IntToStr(Id));
  OrderLoad := Not Rs.Eof;
  If Not Rs.Eof Then
  Begin
    O.Id := Rs['Id']; O.OrderNo := Rs['OrderNo']; O.AccountId := Rs['AccountId']; O.ContactId := Rs['ContactId'];
    O.OppId := Rs['OppId']; O.OrderDate := Rs['OrderDate']; O.Status := Rs['Status']; O.SubTotal := NumOf(Rs['SubTotal']);
    O.Tax1 := NumOf(Rs['Tax1']); O.Tax2 := NumOf(Rs['Tax2']); O.Total := NumOf(Rs['Total']);
    O.WarehouseId := Rs['WarehouseId']; O.OwnerId := Rs['OwnerId']; O.Notes := Rs['Notes'];
  End;
  Rs.Close;
End;

Function OrderCreate(AccountId, ContactId, OppId : Integer; Var Err : String) : Integer;
Var No : String; Id : Integer;
Begin
  OrderCreate := 0;
  Err := '';
  If DbScalar('SELECT Status FROM CrmAccount WHERE Id = ' + IntToStr(AccountId)) <> 'Actif' Then
  Begin
    Err := 'Choisissez un compte actif.';
    Exit;
  End;
  No := NextNumber('ORDER', 'CMD-');
  Db.Execute('INSERT INTO SalOrder (OrderNo, AccountId, ContactId, OppId, OrderDate, Status, SubTotal, Tax1, Tax2, Total, ' +
             'WarehouseId, OwnerId, Notes, Created, Modified) VALUES (' + SqlS(No) + ', ' + IntToStr(AccountId) + ', ' +
             IntToStr(ContactId) + ', ' + IntToStr(OppId) + ', ' + SqlS(TodayIso) + ', ''Brouillon'', 0, 0, 0, 0, 1, ' +
             IntToStr(DbUserId) + ', '''', ' + SqlS(NowIso) + ', ' + SqlS(NowIso) + ')');
  Id := Db.LastInsertId;
  Audit('SalOrder', Id, 'Création', No);
  OrderCreate := Id;
End;

Function OrderSaveHeader(Var O : TOrder; Var Err : String) : Boolean;
Begin
  OrderSaveHeader := False;
  Err := '';
  If O.Status <> 'Brouillon' Then Err := 'Seule une commande en brouillon se modifie.'
  Else If Not ValidDate(O.OrderDate) Then Err := 'Date de commande invalide.'
  Else If DbCount('InvWarehouse', 'Id = ' + IntToStr(O.WarehouseId)) = 0 Then Err := 'Entrepôt inconnu.';
  If Err <> '' Then Exit;
  Db.Execute('UPDATE SalOrder SET ContactId = ' + IntToStr(O.ContactId) + ', OrderDate = ' + SqlS(O.OrderDate) +
             ', WarehouseId = ' + IntToStr(O.WarehouseId) + ', Notes = ' + SqlS(O.Notes) + ', Modified = ' + SqlS(NowIso) +
             ' WHERE Id = ' + IntToStr(O.Id));
  OrderSaveHeader := True;
End;

Procedure OrderRecalc(OrderId : Integer);
Var Rs : RecordSet; Sub, Taxable, T1, T2 : Double;
Begin
  Sub := 0; Taxable := 0;
  Rs := Db.Query('SELECT Amount, Taxable FROM SalOrderLine WHERE OrderId = ' + IntToStr(OrderId));
  While Not Rs.Eof Do
  Begin
    Sub := Sub + NumOf(Rs['Amount']);
    If Rs['Taxable'] = 1 Then Taxable := Taxable + NumOf(Rs['Amount']);
    Rs.Next;
  End;
  Rs.Close;
  T1 := Round2(Taxable * TaxRate(1) / 100);
  T2 := Round2(Taxable * TaxRate(2) / 100);
  Db.Execute('UPDATE SalOrder SET SubTotal = ' + SqlN(Round2(Sub)) + ', Tax1 = ' + SqlN(T1) + ', Tax2 = ' + SqlN(T2) +
             ', Total = ' + SqlN(Round2(Sub + T1 + T2)) + ', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(OrderId));
End;

Function OrderAddLine(OrderId, ProductId : Integer; Qty, Discount : Double; Var Err : String) : Boolean;
Var Rs : RecordSet; Price, Amount : Double; Desc : String; Tax : Integer;
Begin
  OrderAddLine := False;
  Err := '';
  If DbScalar('SELECT Status FROM SalOrder WHERE Id = ' + IntToStr(OrderId)) <> 'Brouillon' Then
    Err := 'Seule une commande en brouillon se modifie.'
  Else If Qty <= 0 Then Err := 'La quantité doit être positive.'
  Else If (Discount < 0) Or (Discount > 100) Then Err := 'La remise va de 0 à 100 %.';
  If Err <> '' Then Exit;
  Rs := Db.Query('SELECT Code, Name, Price, Taxable, Active FROM SalProduct WHERE Id = ' + IntToStr(ProductId));
  If Rs.Eof Then
  Begin
    Err := 'Produit inconnu.';
    Exit;
  End;
  If Rs['Active'] <> 1 Then
  Begin
    Err := 'Ce produit n''est plus vendu.';
    Exit;
  End;
  Price := NumOf(Rs['Price']); Desc := Rs['Code'] + ' - ' + Rs['Name']; Tax := Rs['Taxable'];
  Rs.Close;
  Amount := Round2(Qty * Price * (100 - Discount) / 100);
  Db.Execute('INSERT INTO SalOrderLine (OrderId, ProductId, Description, Qty, UnitPrice, Discount, Taxable, Amount) VALUES (' +
             IntToStr(OrderId) + ', ' + IntToStr(ProductId) + ', ' + SqlS(Clip(Desc, 100)) + ', ' + SqlN(Qty) + ', ' +
             SqlN(Price) + ', ' + SqlN(Discount) + ', ' + IntToStr(Tax) + ', ' + SqlN(Amount) + ')');
  OrderRecalc(OrderId);
  OrderAddLine := True;
End;

Function OrderRemoveLine(OrderId, LineId : Integer; Var Err : String) : Boolean;
Begin
  OrderRemoveLine := False;
  Err := '';
  If DbScalar('SELECT Status FROM SalOrder WHERE Id = ' + IntToStr(OrderId)) <> 'Brouillon' Then
  Begin
    Err := 'Seule une commande en brouillon se modifie.';
    Exit;
  End;
  Db.Execute('DELETE FROM SalOrderLine WHERE Id = ' + IntToStr(LineId) + ' AND OrderId = ' + IntToStr(OrderId));
  OrderRecalc(OrderId);
  OrderRemoveLine := True;
End;

Function OrderConfirm(OrderId : Integer; Var Err : String) : Boolean;
Var O : TOrder; Rs : RecordSet; Limit, Owed : Double; Ok : Boolean; Done : Array[1..200] Of Integer; Qd : Array[1..200] Of Double;
    N, K : Integer;
Begin
  OrderConfirm := False;
  Err := '';
  If Not OrderLoad(OrderId, O) Then
  Begin
    Err := 'Commande introuvable.';
    Exit;
  End;
  If O.Status <> 'Brouillon' Then Err := 'Seule une commande en brouillon se confirme.'
  Else If DbCount('SalOrderLine', 'OrderId = ' + IntToStr(OrderId)) = 0 Then Err := 'Ajoutez au moins une ligne.';
  If Err <> '' Then Exit;
  { limite de credit : factures ouvertes + commandes confirmees ou livrees + celle-ci }
  Limit := NumOf(DbScalar('SELECT CreditLimit FROM CrmAccount WHERE Id = ' + IntToStr(O.AccountId)));
  If Limit > 0 Then
  Begin
    Owed := NumOf(DbScalar('SELECT SUM(Total - Paid) FROM FinInvoice WHERE AccountId = ' + IntToStr(O.AccountId) +
                           ' AND Status = ''Ouverte''')) +
            NumOf(DbScalar('SELECT SUM(Total) FROM SalOrder WHERE AccountId = ' + IntToStr(O.AccountId) +
                           ' AND (Status = ''Confirmée'' OR Status = ''Livrée'')'));
    If Owed + O.Total > Limit Then
    Begin
      Err := 'Limite de crédit dépassée : ' + Money(Owed) + ' déjà dû ou engagé + ' + Money(O.Total) + ' > ' + Money(Limit) + '.';
      Exit;
    End;
  End;
  { reservation du stock, ligne par ligne ; en cas de manque, on defait }
  N := 0; Ok := True;
  Rs := Db.Query('SELECT ProductId, Qty FROM SalOrderLine WHERE OrderId = ' + IntToStr(OrderId));
  While Ok And Not Rs.Eof Do
  Begin
    If StockReserve(Rs['ProductId'], O.WarehouseId, NumOf(Rs['Qty']), Err) Then
    Begin
      If N < 200 Then
      Begin
        N := N + 1; Done[N] := Rs['ProductId']; Qd[N] := NumOf(Rs['Qty']);
      End;
    End
    Else Ok := False;
    Rs.Next;
  End;
  Rs.Close;
  If Not Ok Then
  Begin
    For K := 1 To N Do StockRelease(Done[K], O.WarehouseId, Qd[K]);
    Exit;
  End;
  Db.Execute('UPDATE SalOrder SET Status = ''Confirmée'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(OrderId));
  Audit('SalOrder', OrderId, 'Confirmation', O.OrderNo + ' ' + Money(O.Total));
  OrderConfirm := True;
End;

Function OrderShip(OrderId : Integer; Var Err : String) : Boolean;
Var O : TOrder; Rs : RecordSet;
Begin
  OrderShip := False;
  Err := '';
  If Not OrderLoad(OrderId, O) Then Err := 'Commande introuvable.'
  Else If O.Status <> 'Confirmée' Then Err := 'Seule une commande confirmée se livre.';
  If Err <> '' Then Exit;
  Rs := Db.Query('SELECT ProductId, Qty FROM SalOrderLine WHERE OrderId = ' + IntToStr(OrderId));
  While Not Rs.Eof Do
  Begin
    If Not StockShip(Rs['ProductId'], O.WarehouseId, NumOf(Rs['Qty']), O.OrderNo, Err) Then Exit;
    Rs.Next;
  End;
  Rs.Close;
  Db.Execute('UPDATE SalOrder SET Status = ''Livrée'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(OrderId));
  Audit('SalOrder', OrderId, 'Livraison', O.OrderNo);
  OrderShip := True;
End;

Function OrderInvoice(OrderId : Integer; Var InvoiceId : Integer; Var Err : String) : Boolean;
Var O : TOrder;
Begin
  OrderInvoice := False;
  InvoiceId := 0;
  Err := '';
  If Not OrderLoad(OrderId, O) Then Err := 'Commande introuvable.'
  Else If O.Status <> 'Livrée' Then Err := 'Seule une commande livrée se facture.';
  If Err <> '' Then Exit;
  InvoiceId := InvoiceCreate(OrderId, O.AccountId, O.SubTotal, O.Tax1, O.Tax2, O.Total, Err);
  If InvoiceId = 0 Then Exit;
  Db.Execute('UPDATE SalOrder SET Status = ''Facturée'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(OrderId));
  Audit('SalOrder', OrderId, 'Facturation', O.OrderNo);
  OrderInvoice := True;
End;

Function OrderCancel(OrderId : Integer; Var Err : String) : Boolean;
Var O : TOrder; Rs : RecordSet;
Begin
  OrderCancel := False;
  Err := '';
  If Not OrderLoad(OrderId, O) Then Err := 'Commande introuvable.'
  Else If (O.Status <> 'Brouillon') And (O.Status <> 'Confirmée') Then
    Err := 'Une commande livrée ou facturée ne s''annule pas (annulez la facture, puis faites un retour).';
  If Err <> '' Then Exit;
  If O.Status = 'Confirmée' Then
  Begin
    Rs := Db.Query('SELECT ProductId, Qty FROM SalOrderLine WHERE OrderId = ' + IntToStr(OrderId));
    While Not Rs.Eof Do
    Begin
      StockRelease(Rs['ProductId'], O.WarehouseId, NumOf(Rs['Qty']));
      Rs.Next;
    End;
    Rs.Close;
  End;
  Db.Execute('UPDATE SalOrder SET Status = ''Annulée'', Modified = ' + SqlS(NowIso) + ' WHERE Id = ' + IntToStr(OrderId));
  Audit('SalOrder', OrderId, 'Annulation', O.OrderNo);
  OrderCancel := True;
End;

Function OrderDelete(OrderId : Integer; Var Err : String) : Boolean;
Begin
  OrderDelete := False;
  Err := '';
  If DbScalar('SELECT Status FROM SalOrder WHERE Id = ' + IntToStr(OrderId)) <> 'Brouillon' Then
  Begin
    Err := 'Seule une commande en brouillon se supprime (sinon : annuler).';
    Exit;
  End;
  { relations du Studio (Restreindre, Detacher, Cascade), liens N:N et champs ajoutes }
  If Not RelCanDelete('Order', OrderId, Err) Then
  Begin
    OrderDelete := False;
    Exit;
  End;
  RelOnDelete('Order', OrderId);
  Db.Execute('DELETE FROM SalOrderLine WHERE OrderId = ' + IntToStr(OrderId));
  Db.Execute('DELETE FROM SalOrder WHERE Id = ' + IntToStr(OrderId));
  Audit('SalOrder', OrderId, 'Suppression', '');
  OrderDelete := True;
End;

End.
