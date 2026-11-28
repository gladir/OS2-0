{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - schema de la base Btrieve : tables de base
                (systeme, securite, CRM, ventes, finances, inventaire,
                Studio), index et donnees de depart. Chaque table est un
                fichier .DAT (format original de Btrieve 5.x) decrit dans
                FILE.DDF, FIELD.DDF et INDEX.DDF.
}

Unit UpSchema;

Interface

Uses UpCore, UpDb;

{ cree ce qui manque (sans toucher aux donnees existantes) ; Log : etapes }
Procedure SchemaInstall(Var Log : String);
{ comptes, contacts, produits... pour essayer l'application }
Procedure SchemaSampleData(Var Log : String);
{ utilisateur administrateur (mot de passe deja hache) }
Procedure SchemaAdmin(Login, FullName, Salt, Hash : String; Var Log : String);

Implementation

Procedure T(Var Log : String; Sql, What : String);
Begin
  Db.Execute(Sql);
  Log := Log + What + #10;
End;

Procedure Ix(Var Log : String; Name, Table, Col : String);
Var Rs : RecordSet;
Begin
  { l'index n'est cree qu'une fois (INDEX.DDF le connait ensuite) }
  Rs := Db.Query('SELECT COUNT(*) AS N FROM SysSetting WHERE SKey = ' + SqlS('ix.' + Name));
  If Rs['N'] = 0 Then
  Begin
    Db.Execute('CREATE INDEX ' + Name + ' ON ' + Table + ' (' + Col + ')');
    Db.Execute('INSERT INTO SysSetting (SKey, SValue) VALUES (' + SqlS('ix.' + Name) + ', ' + SqlS(NowIso) + ')');
    Log := Log + 'Index ' + Name + ' (' + Table + '.' + Col + ')' + #10;
  End;
  Rs.Close;
End;

Procedure Role(Name, Descr, Privs : String);
Begin
  If DbCount('SecRole', 'Name = ' + SqlS(Name)) = 0 Then
    Db.Execute('INSERT INTO SecRole (Name, Description, Privs) VALUES (' + SqlS(Name) + ', ' + SqlS(Descr) + ', ' +
               SqlS(Privs) + ')');
End;

Procedure Def(Key, Value : String);
Begin
  If DbCount('SysSetting', 'SKey = ' + SqlS(Key)) = 0 Then
    Db.Execute('INSERT INTO SysSetting (SKey, SValue) VALUES (' + SqlS(Key) + ', ' + SqlS(Value) + ')');
End;

Procedure SchemaInstall(Var Log : String);
Begin
  { --- systeme --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS SysSetting (Id IDENTITY PRIMARY KEY, SKey VARCHAR(40) UNIQUE, ' +
         'SValue VARCHAR(200)) USING ''SYSSET.DAT''', 'Table SysSetting (parametres)');
  T(Log, 'CREATE TABLE IF NOT EXISTS SysAudit (Id IDENTITY PRIMARY KEY, At CHAR(19), UserId INTEGER, ' +
         'Entity VARCHAR(30), RecId INTEGER, Action VARCHAR(20), Detail VARCHAR(200)) USING ''SYSAUDIT.DAT''',
         'Table SysAudit (journal d''audit)');
  { --- securite --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS SecRole (Id IDENTITY PRIMARY KEY, Name VARCHAR(40) UNIQUE, ' +
         'Description VARCHAR(120), Privs VARCHAR(160)) USING ''SECROLE.DAT''', 'Table SecRole (roles)');
  T(Log, 'CREATE TABLE IF NOT EXISTS SecUser (Id IDENTITY PRIMARY KEY, Login VARCHAR(30) UNIQUE, ' +
         'FullName VARCHAR(60), Email VARCHAR(80), RoleId INTEGER, Salt CHAR(32), PassHash CHAR(64), ' +
         'Active INTEGER, FailCount INTEGER, LockedUntil CHAR(19), LastLogin CHAR(19), Created CHAR(19)) ' +
         'USING ''SECUSER.DAT''', 'Table SecUser (utilisateurs)');
  { --- CRM --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS CrmAccount (Id IDENTITY PRIMARY KEY, AccountNo VARCHAR(20) UNIQUE, ' +
         'Name VARCHAR(80), Industry VARCHAR(40), Phone VARCHAR(30), Email VARCHAR(80), Website VARCHAR(80), ' +
         'Address VARCHAR(120), City VARCHAR(50), Province VARCHAR(30), PostalCode VARCHAR(12), ' +
         'Country VARCHAR(40), CreditLimit DECIMAL(12,2), Status VARCHAR(12), OwnerId INTEGER, ' +
         'Notes VARCHAR(250), Created CHAR(19), Modified CHAR(19)) USING ''CRMACCT.DAT''', 'Table CrmAccount (clients)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CrmContact (Id IDENTITY PRIMARY KEY, AccountId INTEGER, ' +
         'FirstName VARCHAR(40), LastName VARCHAR(40), JobTitle VARCHAR(60), Email VARCHAR(80), ' +
         'Phone VARCHAR(30), Mobile VARCHAR(30), City VARCHAR(50), OwnerId INTEGER, Notes VARCHAR(250), ' +
         'Created CHAR(19), Modified CHAR(19)) USING ''CRMCONT.DAT''', 'Table CrmContact (contacts)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CrmLead (Id IDENTITY PRIMARY KEY, Subject VARCHAR(100), ' +
         'FirstName VARCHAR(40), LastName VARCHAR(40), Company VARCHAR(80), Email VARCHAR(80), ' +
         'Phone VARCHAR(30), Source VARCHAR(30), Status VARCHAR(20), EstValue DECIMAL(12,2), ' +
         'OwnerId INTEGER, AccountId INTEGER, OppId INTEGER, Notes VARCHAR(250), Created CHAR(19), ' +
         'Modified CHAR(19)) USING ''CRMLEAD.DAT''', 'Table CrmLead (pistes)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CrmOpportunity (Id IDENTITY PRIMARY KEY, Name VARCHAR(100), ' +
         'AccountId INTEGER, ContactId INTEGER, Amount DECIMAL(12,2), Probability INTEGER, ' +
         'Stage VARCHAR(20), CloseDate CHAR(10), OwnerId INTEGER, Notes VARCHAR(250), Created CHAR(19), ' +
         'Modified CHAR(19)) USING ''CRMOPP.DAT''', 'Table CrmOpportunity (opportunites)');
  T(Log, 'CREATE TABLE IF NOT EXISTS CrmActivity (Id IDENTITY PRIMARY KEY, Kind VARCHAR(15), ' +
         'Subject VARCHAR(100), RegEntity VARCHAR(20), RegId INTEGER, DueDate CHAR(10), Done INTEGER, ' +
         'OwnerId INTEGER, Notes VARCHAR(250), Created CHAR(19)) USING ''CRMACT.DAT''', 'Table CrmActivity (activites)');
  { --- ventes --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS SalProduct (Id IDENTITY PRIMARY KEY, Code VARCHAR(20) UNIQUE, ' +
         'Name VARCHAR(80), Category VARCHAR(40), Price DECIMAL(12,2), Cost DECIMAL(12,2), Unit VARCHAR(10), ' +
         'Taxable INTEGER, Active INTEGER, ReorderLevel INTEGER, Created CHAR(19)) USING ''SALPROD.DAT''',
         'Table SalProduct (produits)');
  T(Log, 'CREATE TABLE IF NOT EXISTS SalOrder (Id IDENTITY PRIMARY KEY, OrderNo VARCHAR(20) UNIQUE, ' +
         'AccountId INTEGER, ContactId INTEGER, OppId INTEGER, OrderDate CHAR(10), Status VARCHAR(15), ' +
         'SubTotal DECIMAL(12,2), Tax1 DECIMAL(12,2), Tax2 DECIMAL(12,2), Total DECIMAL(12,2), ' +
         'WarehouseId INTEGER, OwnerId INTEGER, Notes VARCHAR(250), Created CHAR(19), Modified CHAR(19)) ' +
         'USING ''SALORD.DAT''', 'Table SalOrder (commandes)');
  T(Log, 'CREATE TABLE IF NOT EXISTS SalOrderLine (Id IDENTITY PRIMARY KEY, OrderId INTEGER, ' +
         'ProductId INTEGER, Description VARCHAR(100), Qty DECIMAL(10,2), UnitPrice DECIMAL(12,2), ' +
         'Discount DECIMAL(5,2), Taxable INTEGER, Amount DECIMAL(12,2)) USING ''SALLINE.DAT''',
         'Table SalOrderLine (lignes de commande)');
  { --- finances --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS FinInvoice (Id IDENTITY PRIMARY KEY, InvoiceNo VARCHAR(20) UNIQUE, ' +
         'OrderId INTEGER, AccountId INTEGER, InvDate CHAR(10), DueDate CHAR(10), Status VARCHAR(15), ' +
         'SubTotal DECIMAL(12,2), Tax1 DECIMAL(12,2), Tax2 DECIMAL(12,2), Total DECIMAL(12,2), ' +
         'Paid DECIMAL(12,2), Created CHAR(19)) USING ''FININV.DAT''', 'Table FinInvoice (factures)');
  T(Log, 'CREATE TABLE IF NOT EXISTS FinPayment (Id IDENTITY PRIMARY KEY, InvoiceId INTEGER, ' +
         'PayDate CHAR(10), Amount DECIMAL(12,2), Method VARCHAR(20), Reference VARCHAR(40), ' +
         'UserId INTEGER, Created CHAR(19)) USING ''FINPAY.DAT''', 'Table FinPayment (paiements)');
  { --- inventaire --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS InvWarehouse (Id IDENTITY PRIMARY KEY, Code VARCHAR(10) UNIQUE, ' +
         'Name VARCHAR(60), City VARCHAR(50)) USING ''INVWHS.DAT''', 'Table InvWarehouse (entrepots)');
  T(Log, 'CREATE TABLE IF NOT EXISTS InvStock (Id IDENTITY PRIMARY KEY, ProductId INTEGER, ' +
         'WarehouseId INTEGER, QtyOnHand DECIMAL(12,2), QtyReserved DECIMAL(12,2)) USING ''INVSTOCK.DAT''',
         'Table InvStock (stocks)');
  T(Log, 'CREATE TABLE IF NOT EXISTS InvMove (Id IDENTITY PRIMARY KEY, ProductId INTEGER, ' +
         'WarehouseId INTEGER, MoveDate CHAR(19), Kind VARCHAR(15), Qty DECIMAL(12,2), ' +
         'Reference VARCHAR(40), UserId INTEGER) USING ''INVMOVE.DAT''', 'Table InvMove (mouvements)');
  { --- Studio (personnalisation) --- }
  T(Log, 'CREATE TABLE IF NOT EXISTS StdEntity (Id IDENTITY PRIMARY KEY, Name VARCHAR(30) UNIQUE, ' +
         'TableName VARCHAR(20), FileName VARCHAR(12), Label VARCHAR(60), PluralLabel VARCHAR(60), ' +
         'AppName VARCHAR(30), Version INTEGER, Published INTEGER, Created CHAR(19)) USING ''STDENT.DAT''',
         'Table StdEntity (entites du Studio)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdField (Id IDENTITY PRIMARY KEY, EntityId INTEGER, Name VARCHAR(30), ' +
         'Label VARCHAR(60), FType VARCHAR(12), Size INTEGER, Required INTEGER, Choices VARCHAR(200), ' +
         'LookupEntity VARCHAR(30), FormOrder INTEGER, InList INTEGER, Section VARCHAR(40)) ' +
         'USING ''STDFLD.DAT''', 'Table StdField (champs)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdView (Id IDENTITY PRIMARY KEY, EntityId INTEGER, Name VARCHAR(60), ' +
         'Columns VARCHAR(200), FilterField VARCHAR(30), FilterOp VARCHAR(4), FilterValue VARCHAR(60), ' +
         'SortField VARCHAR(30), SortDesc INTEGER, IsDefault INTEGER) USING ''STDVIEW.DAT''', 'Table StdView (vues)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdForm (Id IDENTITY PRIMARY KEY, EntityId INTEGER, Name VARCHAR(60), ' +
         'Layout VARCHAR(250), IsDefault INTEGER) USING ''STDFORM.DAT''', 'Table StdForm (formulaires)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdWorkflow (Id IDENTITY PRIMARY KEY, EntityId INTEGER, ' +
         'Name VARCHAR(60), OnEvent VARCHAR(12), CondField VARCHAR(30), CondOp VARCHAR(4), ' +
         'CondValue VARCHAR(60), Action VARCHAR(20), ActField VARCHAR(30), ActValue VARCHAR(100), ' +
         'Active INTEGER, Runs INTEGER) USING ''STDWF.DAT''', 'Table StdWorkflow (flux de travail)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdRelation (Id IDENTITY PRIMARY KEY, Name VARCHAR(60), ' +
         'FromEntity VARCHAR(30), ToEntity VARCHAR(30), FieldName VARCHAR(30), Kind VARCHAR(4)) ' +
         'USING ''STDREL.DAT''', 'Table StdRelation (relations)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdComponent (Id IDENTITY PRIMARY KEY, Name VARCHAR(60), ' +
         'Kind VARCHAR(12), EntityName VARCHAR(30), ViewId INTEGER, Position INTEGER, Active INTEGER) ' +
         'USING ''STDCOMP.DAT''', 'Table StdComponent (composants)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdApp (Id IDENTITY PRIMARY KEY, Name VARCHAR(30) UNIQUE, ' +
         'Label VARCHAR(60), Entities VARCHAR(200), Active INTEGER) USING ''STDAPP.DAT''',
         'Table StdApp (applications)');
  { barre de commandes : boutons ajoutes aux fiches et aux listes d'une
    entite du Studio ou d'une entite standard (Account, Contact...) }
  T(Log, 'CREATE TABLE IF NOT EXISTS StdCommand (Id IDENTITY PRIMARY KEY, EntityName VARCHAR(30), ' +
         'Place VARCHAR(8), Label VARCHAR(40), Action VARCHAR(16), Field VARCHAR(30), Value VARCHAR(200), ' +
         'WorkflowId INTEGER, RoleName VARCHAR(40), CondField VARCHAR(30), CondOp VARCHAR(4), CondValue VARCHAR(60), ' +
         'Confirm VARCHAR(120), Position INTEGER, Active INTEGER) USING ''STDCMD.DAT''', 'Table StdCommand (commandes)');
  { extensions des entites standard (champs ajoutes), relations 1:N et N:N,
    concepteur de formulaires, ressources Web (une base plus ancienne recoit
    ces tables a sa premiere page : UpMeta) }
  T(Log, 'CREATE TABLE IF NOT EXISTS StdExt (Id IDENTITY PRIMARY KEY, SysEntity VARCHAR(30) UNIQUE, EntityName VARCHAR(30)) ' +
         'USING ''STDEXT.DAT''', 'Table StdExt (champs ajoutés aux entités standard)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdRel (Id IDENTITY PRIMARY KEY, Name VARCHAR(60), Kind VARCHAR(4), ' +
         'ParentEntity VARCHAR(30), ChildEntity VARCHAR(30), FieldName VARCHAR(30), AssocTable VARCHAR(20), ' +
         'OnDelete VARCHAR(12), Label VARCHAR(60)) USING ''STDREL2.DAT''', 'Table StdRel (relations 1:N et N:N)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdFormDef (Id IDENTITY PRIMARY KEY, EntityName VARCHAR(30), Name VARCHAR(60), ' +
         'RoleName VARCHAR(40), IsDefault INTEGER, ScriptRes VARCHAR(60), Position INTEGER, Active INTEGER) ' +
         'USING ''STDFDEF.DAT''', 'Table StdFormDef (formulaires conçus)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdFormItem (Id IDENTITY PRIMARY KEY, FormId INTEGER, Kind VARCHAR(10), ' +
         'Name VARCHAR(30), Label VARCHAR(60), Cols INTEGER, Position INTEGER, ReadOnly INTEGER, Hidden INTEGER, ' +
         'Required INTEGER, CondKind VARCHAR(16), CondField VARCHAR(30), CondOp VARCHAR(4), CondValue VARCHAR(60), ' +
         'RelId INTEGER) USING ''STDFITEM.DAT''', 'Table StdFormItem (éléments des formulaires)');
  T(Log, 'CREATE TABLE IF NOT EXISTS StdResource (Id IDENTITY PRIMARY KEY, Name VARCHAR(30) UNIQUE, Kind VARCHAR(12), ' +
         'Size INTEGER, Description VARCHAR(120), Updated CHAR(19)) USING ''STDRES.DAT''', 'Table StdResource (ressources Web)');
  { --- index des cles etrangeres (recherches par l'arbre B) --- }
  Ix(Log, 'IxUserRole', 'SecUser', 'RoleId');
  Ix(Log, 'IxContactAcct', 'CrmContact', 'AccountId');
  Ix(Log, 'IxLeadStatus', 'CrmLead', 'Status');
  Ix(Log, 'IxOppAcct', 'CrmOpportunity', 'AccountId');
  Ix(Log, 'IxOppStage', 'CrmOpportunity', 'Stage');
  Ix(Log, 'IxActReg', 'CrmActivity', 'RegId');
  Ix(Log, 'IxActOwner', 'CrmActivity', 'OwnerId');
  Ix(Log, 'IxOrderAcct', 'SalOrder', 'AccountId');
  Ix(Log, 'IxLineOrder', 'SalOrderLine', 'OrderId');
  Ix(Log, 'IxInvOrder', 'FinInvoice', 'OrderId');
  Ix(Log, 'IxInvAcct', 'FinInvoice', 'AccountId');
  Ix(Log, 'IxPayInv', 'FinPayment', 'InvoiceId');
  Ix(Log, 'IxStockProd', 'InvStock', 'ProductId');
  Ix(Log, 'IxMoveProd', 'InvMove', 'ProductId');
  Ix(Log, 'IxFieldEnt', 'StdField', 'EntityId');
  Ix(Log, 'IxViewEnt', 'StdView', 'EntityId');
  Ix(Log, 'IxWfEnt', 'StdWorkflow', 'EntityId');
  Ix(Log, 'IxFItemForm', 'StdFormItem', 'FormId');
  { --- roles et parametres de depart --- }
  Role('Administrateur', 'Tous les droits, administration et Studio', '*=W');
  Role('Gestionnaire des ventes', 'CRM, ventes et inventaire ; finances en lecture',
       'CRM=W;SALES=W;INVENTORY=W;FINANCE=R;ADMIN=-;STUDIO=-');
  Role('Représentant', 'CRM et commandes ; produits en lecture', 'CRM=W;SALES=W;INVENTORY=R;FINANCE=-;ADMIN=-;STUDIO=-');
  Role('Comptable', 'Finances ; CRM et ventes en lecture', 'CRM=R;SALES=R;INVENTORY=R;FINANCE=W;ADMIN=-;STUDIO=-');
  Role('Lecture seule', 'Consultation seulement', 'CRM=R;SALES=R;INVENTORY=R;FINANCE=R;ADMIN=-;STUDIO=-');
  Def('company.name', 'Ma compagnie inc.');
  Def('tax1.name', 'TPS'); Def('tax1.rate', '5');
  Def('tax2.name', 'TVQ'); Def('tax2.rate', '9.975');
  Def('invoice.terms', '30');
  Def('page.size', '20');
  Def('schema.version', '1');
  Def('schema.studio2', NowIso);
  Def('res.maxkb', '512');
  If DbCount('InvWarehouse', '') = 0 Then
    Db.Execute('INSERT INTO InvWarehouse (Code, Name, City) VALUES (''PRINC'', ''Entrepôt principal'', ''Montréal'')');
  Log := Log + 'Rôles, paramètres et entrepôt principal' + #10;
End;

Procedure SchemaAdmin(Login, FullName, Salt, Hash : String; Var Log : String);
Var R : String;
Begin
  If DbCount('SecUser', 'Login = ' + SqlS(Login)) > 0 Then
  Begin
    Log := Log + 'Utilisateur ' + Login + ' deja present' + #10;
    Exit;
  End;
  R := DbScalar('SELECT Id FROM SecRole WHERE Name = ''Administrateur''');
  Db.Execute('INSERT INTO SecUser (Login, FullName, Email, RoleId, Salt, PassHash, Active, FailCount, LockedUntil, ' +
             'LastLogin, Created) VALUES (' + SqlS(Login) + ', ' + SqlS(FullName) + ', '''', ' + R + ', ' +
             SqlS(Salt) + ', ' + SqlS(Hash) + ', 1, 0, '''', '''', ' + SqlS(NowIso) + ')');
  Log := Log + 'Utilisateur administrateur : ' + Login + #10;
End;

Procedure Acct(No, Name, Industry, Phone, City, Prov : String; Limit : Integer);
Begin
  Db.Execute('INSERT INTO CrmAccount (AccountNo, Name, Industry, Phone, Email, Website, Address, City, Province, ' +
             'PostalCode, Country, CreditLimit, Status, OwnerId, Notes, Created, Modified) VALUES (' + SqlS(No) +
             ', ' + SqlS(Name) + ', ' + SqlS(Industry) + ', ' + SqlS(Phone) + ', '''', '''', '''', ' + SqlS(City) +
             ', ' + SqlS(Prov) + ', '''', ''Canada'', ' + IntToStr(Limit) + ', ''Actif'', 1, '''', ' + SqlS(NowIso) +
             ', ' + SqlS(NowIso) + ')');
End;

Procedure Cont(AcctNo : Integer; First, Last, Title, Email, Phone : String);
Begin
  Db.Execute('INSERT INTO CrmContact (AccountId, FirstName, LastName, JobTitle, Email, Phone, Mobile, City, OwnerId, ' +
             'Notes, Created, Modified) VALUES (' + IntToStr(AcctNo) + ', ' + SqlS(First) + ', ' + SqlS(Last) + ', ' +
             SqlS(Title) + ', ' + SqlS(Email) + ', ' + SqlS(Phone) + ', '''', '''', 1, '''', ' + SqlS(NowIso) + ', ' +
             SqlS(NowIso) + ')');
End;

Procedure Prod(Code, Name, Cat : String; Price, Cost : Double; Qty : Integer);
Var Id : Integer;
Begin
  Db.Execute('INSERT INTO SalProduct (Code, Name, Category, Price, Cost, Unit, Taxable, Active, ReorderLevel, Created) ' +
             'VALUES (' + SqlS(Code) + ', ' + SqlS(Name) + ', ' + SqlS(Cat) + ', ' + SqlN(Price) + ', ' + SqlN(Cost) +
             ', ''unite'', 1, 1, 5, ' + SqlS(NowIso) + ')');
  Id := Db.LastInsertId;
  Db.Execute('INSERT INTO InvStock (ProductId, WarehouseId, QtyOnHand, QtyReserved) VALUES (' + IntToStr(Id) +
             ', 1, ' + IntToStr(Qty) + ', 0)');
  Db.Execute('INSERT INTO InvMove (ProductId, WarehouseId, MoveDate, Kind, Qty, Reference, UserId) VALUES (' +
             IntToStr(Id) + ', 1, ' + SqlS(NowIso) + ', ''Réception'', ' + IntToStr(Qty) + ', ''Inventaire initial'', 1)');
End;

Procedure SchemaSampleData(Var Log : String);
Begin
  If DbCount('CrmAccount', '') > 0 Then
  Begin
    Log := Log + 'Données d''exemple : déjà présentes' + #10;
    Exit;
  End;
  Acct('CPT-000001', 'Boulangerie Saint-Laurent', 'Alimentation', '514 555-0101', 'Montréal', 'Québec', 15000);
  Acct('CPT-000002', 'Transports Laurentides', 'Transport', '450 555-0102', 'Saint-Jérôme', 'Québec', 50000);
  Acct('CPT-000003', 'Clinique Dentaire du Parc', 'Santé', '418 555-0103', 'Québec', 'Québec', 10000);
  Acct('CPT-000004', 'Ateliers Gatineau', 'Fabrication', '819 555-0104', 'Gatineau', 'Québec', 75000);
  Acct('CPT-000005', 'Librairie Le Signet', 'Commerce de détail', '514 555-0105', 'Laval', 'Québec', 5000);
  SetSetting('cnt.ACCOUNT', '5');
  Cont(1, 'Marie', 'Tremblay', 'Propriétaire', 'marie@boulangerie.exemple', '514 555-0111');
  Cont(1, 'Luc', 'Gagnon', 'Gérant', 'luc@boulangerie.exemple', '514 555-0112');
  Cont(2, 'Sophie', 'Roy', 'Directrice des achats', 'sroy@transports.exemple', '450 555-0121');
  Cont(3, 'André', 'Côté', 'Dentiste', 'acote@clinique.exemple', '418 555-0131');
  Cont(4, 'Julie', 'Bouchard', 'Contrôleuse', 'jbouchard@ateliers.exemple', '819 555-0141');
  Cont(5, 'Pierre', 'Lavoie', 'Libraire', 'pierre@signet.exemple', '514 555-0151');
  Prod('ORD-PC1', 'Poste de travail OS/2-0', 'Informatique', 1299.00, 850.00, 12);
  Prod('ECR-24', 'Écran 24 pouces', 'Informatique', 249.99, 160.00, 30);
  Prod('IMP-LAS', 'Imprimante laser', 'Informatique', 399.00, 250.00, 8);
  Prod('SRV-INST', 'Installation sur place (heure)', 'Services', 95.00, 0, 0);
  Prod('PAP-500', 'Papier (500 feuilles)', 'Fournitures', 8.49, 4.10, 200);
  Db.Execute('INSERT INTO CrmLead (Subject, FirstName, LastName, Company, Email, Phone, Source, Status, EstValue, ' +
             'OwnerId, AccountId, OppId, Notes, Created, Modified) VALUES (''Renouvellement du parc informatique'', ' +
             '''Nathalie'', ''Pelletier'', ''Cabinet Pelletier avocats'', ''np@pelletier.exemple'', ''514 555-0161'', ' +
             '''Site Web'', ''Nouvelle'', 12000, 1, 0, 0, '''', ' + SqlS(NowIso) + ', ' + SqlS(NowIso) + ')');
  Db.Execute('INSERT INTO CrmOpportunity (Name, AccountId, ContactId, Amount, Probability, Stage, CloseDate, OwnerId, ' +
             'Notes, Created, Modified) VALUES (''Postes de travail pour la logistique'', 2, 3, 18500, 60, ' +
             '''Proposition'', ' + SqlS(AddDaysIso(TodayIso, 30)) + ', 1, '''', ' + SqlS(NowIso) + ', ' +
             SqlS(NowIso) + ')');
  Db.Execute('INSERT INTO CrmActivity (Kind, Subject, RegEntity, RegId, DueDate, Done, OwnerId, Notes, Created) VALUES ' +
             '(''Appel'', ''Relancer Sophie Roy pour la proposition'', ''Opportunity'', 1, ' +
             SqlS(AddDaysIso(TodayIso, 2)) + ', 0, 1, '''', ' + SqlS(NowIso) + ')');
  Log := Log + 'Données d''exemple : 5 comptes, 6 contacts, 5 produits, 1 piste, 1 opportunité' + #10;
End;

End.
