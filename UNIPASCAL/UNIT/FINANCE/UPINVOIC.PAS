{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - finances : factures (numero, echeance selon les
                conditions de paiement, solde), paiements (jamais plus que
                le solde ; la facture payee au complet passe a Payee),
                annulation d'une facture sans paiement, retards.
}

Unit UpInvoic;

Interface

Uses UpCore, UpDb;

Const
  PayMethods = 'Chèque|Virement|Carte de crédit|Comptant|Interac';

Function InvoiceCreate(OrderId, AccountId : Integer; SubTotal, Tax1, Tax2, Total : Double; Var Err : String) : Integer;
Function InvoiceBalance(Id : Integer) : Double;
Function InvoiceOverdue(Status, DueDate : String) : Boolean;
{ statut affiche : Ouverte, En retard, Payee, Annulee }
Function InvoiceShownStatus(Status, DueDate : String) : String;
Function PaymentAdd(InvoiceId : Integer; Amount : Double; Method, Ref, PayDate : String; Var Err : String) : Boolean;
Function InvoiceCancel(Id : Integer; Var Err : String) : Boolean;

Implementation

Function InvoiceCreate(OrderId, AccountId : Integer; SubTotal, Tax1, Tax2, Total : Double; Var Err : String) : Integer;
Var No, Due : String; Id : Integer;
Begin
  InvoiceCreate := 0;
  Err := '';
  If DbCount('FinInvoice', 'OrderId = ' + IntToStr(OrderId) + ' AND Status <> ''Annulée''') > 0 Then
  Begin
    Err := 'Cette commande est déjà facturée.';
    Exit;
  End;
  If Total <= 0 Then
  Begin
    Err := 'Une facture doit avoir un montant.';
    Exit;
  End;
  No := NextNumber('INVOICE', 'FAC-');
  Due := AddDaysIso(TodayIso, StrToIntDef(Setting('invoice.terms', '30'), 30));
  Db.Execute('INSERT INTO FinInvoice (InvoiceNo, OrderId, AccountId, InvDate, DueDate, Status, SubTotal, Tax1, Tax2, Total, Paid, ' +
             'Created) VALUES (' + SqlS(No) + ', ' + IntToStr(OrderId) + ', ' + IntToStr(AccountId) + ', ' + SqlS(TodayIso) + ', ' +
             SqlS(Due) + ', ''Ouverte'', ' + SqlN(SubTotal) + ', ' + SqlN(Tax1) + ', ' + SqlN(Tax2) + ', ' + SqlN(Total) + ', 0, ' +
             SqlS(NowIso) + ')');
  Id := Db.LastInsertId;
  Audit('FinInvoice', Id, 'Création', No + ' ' + Money(Total));
  InvoiceCreate := Id;
End;

Function InvoiceBalance(Id : Integer) : Double;
Begin
  InvoiceBalance := Round2(NumOf(DbScalar('SELECT Total - Paid FROM FinInvoice WHERE Id = ' + IntToStr(Id))));
End;

Function InvoiceOverdue(Status, DueDate : String) : Boolean;
Begin
  InvoiceOverdue := (Status = 'Ouverte') And (DueDate < TodayIso);
End;

Function InvoiceShownStatus(Status, DueDate : String) : String;
Begin
  If InvoiceOverdue(Status, DueDate) Then InvoiceShownStatus := 'En retard' Else InvoiceShownStatus := Status;
End;

Function PaymentAdd(InvoiceId : Integer; Amount : Double; Method, Ref, PayDate : String; Var Err : String) : Boolean;
Var Bal : Double; St : String;
Begin
  PaymentAdd := False;
  Err := '';
  St := DbScalar('SELECT Status FROM FinInvoice WHERE Id = ' + IntToStr(InvoiceId));
  Bal := InvoiceBalance(InvoiceId);
  Amount := Round2(Amount);
  If St <> 'Ouverte' Then Err := 'Cette facture n''est pas ouverte (' + St + ').'
  Else If Amount <= 0 Then Err := 'Le montant du paiement doit être positif.'
  Else If Amount > Bal + 0.001 Then Err := 'Le paiement (' + Money(Amount) + ') dépasse le solde (' + Money(Bal) + ').'
  Else If Not ValidDate(PayDate) Then Err := 'Date de paiement invalide.'
  Else If Pos('|' + Method + '|', '|' + PayMethods + '|') = 0 Then Err := 'Mode de paiement inconnu.';
  If Err <> '' Then Exit;
  Db.Execute('INSERT INTO FinPayment (InvoiceId, PayDate, Amount, Method, Reference, UserId, Created) VALUES (' +
             IntToStr(InvoiceId) + ', ' + SqlS(PayDate) + ', ' + SqlN(Amount) + ', ' + SqlS(Method) + ', ' + SqlS(Ref) + ', ' +
             IntToStr(DbUserId) + ', ' + SqlS(NowIso) + ')');
  Db.Execute('UPDATE FinInvoice SET Paid = Paid + ' + SqlN(Amount) + ' WHERE Id = ' + IntToStr(InvoiceId));
  If InvoiceBalance(InvoiceId) <= 0.001 Then
    Db.Execute('UPDATE FinInvoice SET Status = ''Payée'' WHERE Id = ' + IntToStr(InvoiceId));
  Audit('FinInvoice', InvoiceId, 'Paiement', Money(Amount) + ' ' + Method);
  PaymentAdd := True;
End;

Function InvoiceCancel(Id : Integer; Var Err : String) : Boolean;
Var OrderId : String;
Begin
  InvoiceCancel := False;
  Err := '';
  If NumOf(DbScalar('SELECT Paid FROM FinInvoice WHERE Id = ' + IntToStr(Id))) > 0 Then
  Begin
    Err := 'Une facture qui a reçu un paiement ne peut pas être annulée.';
    Exit;
  End;
  Db.Execute('UPDATE FinInvoice SET Status = ''Annulée'' WHERE Id = ' + IntToStr(Id));
  OrderId := DbScalar('SELECT OrderId FROM FinInvoice WHERE Id = ' + IntToStr(Id));
  If OrderId <> '' Then Db.Execute('UPDATE SalOrder SET Status = ''Livrée'' WHERE Id = ' + OrderId);
  Audit('FinInvoice', Id, 'Annulation', '');
  InvoiceCancel := True;
End;

End.
