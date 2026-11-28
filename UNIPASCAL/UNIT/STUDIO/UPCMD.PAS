{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - barre de commandes personnalisable :
                boutons ajoutes a la fiche ou a la liste d'une entite (du
                Studio ou standard : comptes, contacts, pistes...), avec
                leur action, le role qui les voit, la condition qui les
                montre sur la fiche et la confirmation demandee.
}

Unit UpCmd;

Interface

Uses UpCore, UpDb, UpSec, UpLayout, UpMeta, UpRec, UpCust;

Const
  CmdActions = 'Adresse|Définir champ|Créer tâche|Flux de travail|Supprimer';
  CmdPlaces = 'Fiche|Liste';
  { entites standard : nom=libelle }
  SysEntities = 'Account=Comptes|Contact=Contacts|Lead=Pistes|Opportunity=Opportunités|Product=Produits|' +
                'Order=Commandes|Invoice=Factures';

{ table d'une entite standard ('' si ce n'en est pas une) }
Function SysTable(Ent : String) : String;
{ module des privileges d'une entite standard (CRM, SALES, FINANCE) }
Function SysModule(Ent : String) : String;
{ adresse de la fiche d'un enregistrement (entite standard ou du Studio) }
Function RecordUrl(Ent : String; Id : Integer) : String;
{ table d'une entite (standard ou du Studio ; '' si inconnue) }
Function EntityTable(Ent : String) : String;
{ libelle d'une entite (standard ou du Studio) }
Function EntityLabel(Ent : String) : String;
{ options des entites pour une liste deroulante : standard puis Studio }
Function CmdEntityOptions : String;
Function CmdSave(Var Id : Integer; Ent, Place, Lbl, Action, Field, Value : String; WfId : Integer;
                 RoleName, CField, COp, CValue, Confirm : String; Active : Integer; Var Err : String) : Boolean;
Procedure CmdDelete(Id : Integer);
Procedure CmdMove(Id, Dir : Integer);
{ boutons de la fiche (entre CmdBegin et CmdEnd) : SelfUrl recoit
  &act=cmd&cmd=N par POST }
Procedure CmdBarForm(Ent : String; RecId : Integer; SelfUrl : String);
{ boutons de la liste : liens (Adresse) ; Sel : vrai s'il y a des commandes
  qui agissent sur la selection (la page met alors la grille dans un
  formulaire avec une case par ligne : s<Id>) }
Procedure CmdBarList(Ent : String; Var Sel : Boolean);
{ boutons d'envoi des commandes de selection (dans le formulaire) }
Procedure CmdListButtons(Ent : String);
{ execute la commande sur les enregistrements Ids ('3,5,8') ; Url : adresse
  ou aller (Adresse) ; Msg : bilan }
Function CmdRun(CmdId : Integer; Ids : String; Var Msg, Url : String) : Boolean;
{ ids coches d'une liste : champs s<Id> parmi Ids ('3,5,8') }
Function CheckedIds(Ids : String) : String;
{ fiche : execute la commande ParamInt('cmd') sur RecId, puis va a son
  adresse (Adresse) ou revient a BackUrl avec le bilan ; Err sinon }
Procedure CmdHandle(RecId : Integer; BackUrl : String; Var Err : String);

Implementation

Function SysTable(Ent : String) : String;
Begin
  If Ent = 'Account' Then SysTable := 'CrmAccount'
  Else If Ent = 'Contact' Then SysTable := 'CrmContact'
  Else If Ent = 'Lead' Then SysTable := 'CrmLead'
  Else If Ent = 'Opportunity' Then SysTable := 'CrmOpportunity'
  Else If Ent = 'Product' Then SysTable := 'SalProduct'
  Else If Ent = 'Order' Then SysTable := 'SalOrder'
  Else If Ent = 'Invoice' Then SysTable := 'FinInvoice'
  Else SysTable := '';
End;

Function SysModule(Ent : String) : String;
Begin
  If (Ent = 'Product') Or (Ent = 'Order') Then SysModule := 'SALES'
  Else If Ent = 'Invoice' Then SysModule := 'FINANCE'
  Else SysModule := 'CRM';
End;

Function RecordUrl(Ent : String; Id : Integer) : String;
Var U : String;
Begin
  If Ent = 'Account' Then U := '/CRM/ACCOUNT.PSP?id='
  Else If Ent = 'Contact' Then U := '/CRM/CONTACT.PSP?id='
  Else If Ent = 'Lead' Then U := '/CRM/LEAD.PSP?id='
  Else If Ent = 'Opportunity' Then U := '/CRM/OPP.PSP?id='
  Else If Ent = 'Product' Then U := '/SALES/PRODUCT.PSP?id='
  Else If Ent = 'Order' Then U := '/SALES/ORDER.PSP?id='
  Else If Ent = 'Invoice' Then U := '/FINANCE/INVOICE.PSP?id='
  Else U := '/STUDIO/ENTITIES/RECORD.PSP?e=' + Ent + '&id=';
  RecordUrl := U + IntToStr(Id);
End;

Function EntityTable(Ent : String) : String;
Var E : TEntity;
Begin
  EntityTable := SysTable(Ent);
  If SysTable(Ent) = '' Then
    If EntityByName(Ent, E) Then EntityTable := E.TableName;
End;

Function EntityLabel(Ent : String) : String;
Var P : Integer; E : TEntity; L : String;
Begin
  L := Ent;
  P := Pos('|' + Ent + '=', '|' + SysEntities);
  If P > 0 Then
  Begin
    L := Copy(SysEntities, P + Length(Ent) + 1, 40);
    P := Pos('|', L);
    If P > 0 Then L := Copy(L, 1, P - 1);
  End
  Else If EntityByName(Ent, E) Then L := E.PluralLabel;
  EntityLabel := L;
End;

Function CmdEntityOptions : String;
Var Rs : RecordSet; S : String;
Begin
  S := '=|' + SysEntities;
  Rs := Db.Query('SELECT Name, PluralLabel FROM StdEntity ORDER BY Label');
  While Not Rs.Eof Do
  Begin
    S := S + '|' + Rs['Name'] + '=' + Rs['PluralLabel'] + ' (Studio)';
    Rs.Next;
  End;
  Rs.Close;
  CmdEntityOptions := S;
End;

{ colonnes que les commandes ne touchent pas sur les entites standard :
  elles suivent les regles d'affaires (numeros, etats, montants) }
Function Protected_(Col : String) : Boolean;
Begin
  Col := UpperCase(Col);
  Protected_ := (Pos('|' + Col + '|', '|ID|ACCOUNTNO|ORDERNO|INVOICENO|STATUS|STAGE|SUBTOTAL|TAX1|TAX2|TOTAL|PAID|' +
                 'AMOUNT|PROBABILITY|CREDITLIMIT|PRICE|COST|ACCOUNTID|CONTACTID|OPPID|ORDERID|OWNERID|CREATED|' +
                 'MODIFIED|CODE|WAREHOUSEID|') > 0);
End;

Function CmdSave(Var Id : Integer; Ent, Place, Lbl, Action, Field, Value : String; WfId : Integer;
                 RoleName, CField, COp, CValue, Confirm : String; Active : Integer; Var Err : String) : Boolean;
Var E : TEntity; Sys : Boolean; Tab, Cols : String; Pos_ : Integer;
Begin
  CmdSave := False;
  Err := '';
  Sys := SysTable(Ent) <> '';
  If Not Sys And Not EntityByName(Ent, E) Then
  Begin
    Err := 'Choisissez une entité.';
    Exit;
  End;
  Tab := EntityTable(Ent);
  If Tab <> '' Then Cols := TableColumns(Tab) Else Cols := '|';
  If Lbl = '' Then Err := 'Le libellé du bouton est obligatoire.'
  Else If Pos('|' + Place + '|', '|' + CmdPlaces + '|') = 0 Then Err := 'Emplacement invalide.'
  Else If Pos('|' + Action + '|', '|' + CmdActions + '|') = 0 Then Err := 'Action invalide.'
  Else If (Action = 'Adresse') And (Value = '') Then Err := 'Indiquez l''adresse (ex. /CRM/ACCOUNT.PSP?id={Id}).'
  Else If (Action = 'Définir champ') And (Pos('|' + UpperCase(Field) + '|', Cols) = 0) Then
    Err := 'Champ inconnu (publié) : ' + Field
  Else If (Action = 'Définir champ') And Sys And Protected_(Field) Then
    Err := 'Le champ ' + Field + ' suit les règles d''affaires : il ne peut pas être défini par une commande.'
  Else If (Action = 'Créer tâche') And (Value = '') Then Err := 'Indiquez l''objet de la tâche.'
  Else If (Action = 'Flux de travail') And Sys Then Err := 'Les flux de travail sont ceux des entités du Studio.'
  Else If (Action = 'Flux de travail') And
          (DbCount('StdWorkflow', 'Id = ' + IntToStr(WfId) + ' AND EntityId = ' + IntToStr(E.Id)) = 0) Then
    Err := 'Choisissez un flux de travail de l''entité.'
  Else If (Action = 'Supprimer') And Sys Then
    Err := 'Les fiches standard se suppriment par leur page (règles d''affaires).'
  Else If Sys And (Place = 'Liste') And (Action <> 'Adresse') Then
    Err := 'Sur les listes standard, seules les commandes Adresse sont possibles.'
  Else If (CField <> '') And (Pos('|' + UpperCase(CField) + '|', Cols) = 0) Then Err := 'Champ de condition inconnu : ' + CField
  Else If (RoleName <> '') And (DbCount('SecRole', 'Name = ' + SqlS(RoleName)) = 0) Then Err := 'Rôle inconnu : ' + RoleName;
  If Err <> '' Then Exit;
  If CField = '' Then COp := '*' Else COp := OpOf(COp);
  If Action <> 'Définir champ' Then Field := '';
  If Action <> 'Flux de travail' Then WfId := 0;
  If Id = 0 Then
  Begin
    Pos_ := DbCount('StdCommand', 'EntityName = ' + SqlS(Ent)) + 1;
    Db.Execute('INSERT INTO StdCommand (EntityName, Place, Label, Action, Field, Value, WorkflowId, RoleName, CondField, CondOp, ' +
               'CondValue, Confirm, Position, Active) VALUES (' + SqlS(Ent) + ', ' + SqlS(Place) + ', ' + SqlS(Lbl) + ', ' +
               SqlS(Action) + ', ' + SqlS(Field) + ', ' + SqlS(Value) + ', ' + IntToStr(WfId) + ', ' + SqlS(RoleName) + ', ' +
               SqlS(CField) + ', ' + SqlS(COp) + ', ' + SqlS(CValue) + ', ' + SqlS(Confirm) + ', ' + IntToStr(Pos_) + ', ' +
               IntToStr(Active) + ')');
    Id := Db.LastInsertId;
  End
  Else
    Db.Execute('UPDATE StdCommand SET EntityName = ' + SqlS(Ent) + ', Place = ' + SqlS(Place) + ', Label = ' + SqlS(Lbl) +
               ', Action = ' + SqlS(Action) + ', Field = ' + SqlS(Field) + ', Value = ' + SqlS(Value) + ', WorkflowId = ' +
               IntToStr(WfId) + ', RoleName = ' + SqlS(RoleName) + ', CondField = ' + SqlS(CField) + ', CondOp = ' + SqlS(COp) +
               ', CondValue = ' + SqlS(CValue) + ', Confirm = ' + SqlS(Confirm) + ', Active = ' + IntToStr(Active) +
               ' WHERE Id = ' + IntToStr(Id));
  Audit('StdCommand', Id, 'Enregistrement', Ent + ' : ' + Lbl);
  CmdSave := True;
End;

Procedure CmdDelete(Id : Integer);
Begin
  Db.Execute('DELETE FROM StdCommand WHERE Id = ' + IntToStr(Id));
  Audit('StdCommand', Id, 'Suppression', '');
End;

Procedure CmdMove(Id, Dir : Integer);
Var Rs : RecordSet; Ent : String; K, Ord_, Other : Integer;
Begin
  Ent := DbScalar('SELECT EntityName FROM StdCommand WHERE Id = ' + IntToStr(Id));
  If Ent = '' Then Exit;
  K := 0;
  Rs := Db.Query('SELECT Id FROM StdCommand WHERE EntityName = ' + SqlS(Ent) + ' ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    K := K + 1;
    Db.Execute('UPDATE StdCommand SET Position = ' + IntToStr(K) + ' WHERE Id = ' + IntToStr(Rs[0]));
    Rs.Next;
  End;
  Rs.Close;
  Ord_ := StrToIntDef(DbScalar('SELECT Position FROM StdCommand WHERE Id = ' + IntToStr(Id)), 0);
  If (Ord_ + Dir < 1) Or (Ord_ + Dir > K) Then Exit;
  Other := StrToIntDef(DbScalar('SELECT Id FROM StdCommand WHERE EntityName = ' + SqlS(Ent) + ' AND Position = ' +
                                IntToStr(Ord_ + Dir)), 0);
  Db.Execute('UPDATE StdCommand SET Position = ' + IntToStr(Ord_ + Dir) + ' WHERE Id = ' + IntToStr(Id));
  Db.Execute('UPDATE StdCommand SET Position = ' + IntToStr(Ord_) + ' WHERE Id = ' + IntToStr(Other));
End;

{ remplace les marques Champ et Id entre accolades par les valeurs de l'enregistrement ;
  et aussi aujourdhui, maintenant, utilisateur, vide (entre accolades) }
Function Expand(S, Tab : String; RecId : Integer; ForUrl : Boolean) : String;
Var R, Nm, V : String; P, Q : Integer; Rs : RecordSet; Have : Boolean;
Begin
  R := '';
  Have := False;
  While S <> '' Do
  Begin
    P := Pos('{', S);
    If P = 0 Then
    Begin
      R := R + S;
      S := '';
    End
    Else
    Begin
      R := R + Copy(S, 1, P - 1);
      S := Copy(S, P + 1, 500);
      Q := Pos('}', S);
      If Q = 0 Then
      Begin
        R := R + '{' + S;
        S := '';
      End
      Else
      Begin
        Nm := Copy(S, 1, Q - 1);
        S := Copy(S, Q + 1, 500);
        If LowerCase(Nm) = 'aujourdhui' Then V := TodayIso
        Else If LowerCase(Nm) = 'maintenant' Then V := Copy(NowIso, 1, 16)
        Else If LowerCase(Nm) = 'utilisateur' Then V := UserName
        Else If LowerCase(Nm) = 'vide' Then V := ''
        Else If UpperCase(Nm) = 'ID' Then V := IntToStr(RecId)
        Else If (Tab <> '') And (RecId > 0) And (Pos('|' + UpperCase(Nm) + '|', TableColumns(Tab)) > 0) Then
        Begin
          If Not Have Then
          Begin
            Rs := Db.Query('SELECT * FROM ' + Tab + ' WHERE Id = ' + IntToStr(RecId));
            Have := True;
          End;
          If Rs.Eof Then V := '' Else V := Rs[Nm];
        End
        Else V := '{' + Nm + '}';
        If ForUrl Then R := R + UrlE(V) Else R := R + V;
      End;
    End;
  End;
  If Have Then Rs.Close;
  Expand := R;
End;

{ la commande est-elle visible (role) et active (condition) pour RecId ? }
Function CmdVisible(Rs : RecordSet; Tab : String; RecId : Integer) : Boolean;
Var R : RecordSet; Cur : String;
Begin
  CmdVisible := False;
  If (Rs['RoleName'] <> '') And (Rs['RoleName'] <> UserRole) And (UserPrivs <> '*=W') Then Exit;
  If (Rs['CondField'] <> '') And (RecId > 0) And (Tab <> '') Then
  Begin
    R := Db.Query('SELECT ' + Rs['CondField'] + ' FROM ' + Tab + ' WHERE Id = ' + IntToStr(RecId));
    If R.Eof Then Cur := '' Else Cur := R[0];
    R.Close;
    If Not CondCheck(Rs['CondOp'], Cur, Rs['CondValue']) Then Exit;
  End;
  CmdVisible := True;
End;

{ ecriture permise sur l'entite ? }
Function CanWrite(Ent : String) : Boolean;
Begin
  If SysTable(Ent) <> '' Then CanWrite := Can(SysModule(Ent), 'W') Else CanWrite := LoggedIn;
End;

Procedure CmdBarForm(Ent : String; RecId : Integer; SelfUrl : String);
Var Rs : RecordSet; Tab, U : String;
Begin
  If RecId <= 0 Then Exit;
  Tab := EntityTable(Ent);
  Rs := Db.Query('SELECT * FROM StdCommand WHERE EntityName = ' + SqlS(Ent) + ' AND Place = ''Fiche'' AND Active = 1 ' +
                 'ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If CmdVisible(Rs, Tab, RecId) Then
    Begin
      If Rs['Action'] = 'Adresse' Then
      Begin
        U := Expand(Rs['Value'], Tab, RecId, True);
        Cmd(H(Rs['Label']), H(U));
      End
      Else If CanWrite(Ent) Then
        CmdPost(H(Rs['Label']), SelfUrl + '&act=cmd&cmd=' + IntToStr(Rs['Id']), Rs['Confirm']);
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure CmdBarList(Ent : String; Var Sel : Boolean);
Var Rs : RecordSet;
Begin
  Sel := False;
  Rs := Db.Query('SELECT * FROM StdCommand WHERE EntityName = ' + SqlS(Ent) + ' AND Place = ''Liste'' AND Active = 1 ' +
                 'ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If CmdVisible(Rs, '', 0) Then
    Begin
      If Rs['Action'] = 'Adresse' Then Cmd(H(Rs['Label']), H(Expand(Rs['Value'], '', 0, True)))
      Else If CanWrite(Ent) Then Sel := True;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure CmdListButtons(Ent : String);
Var Rs : RecordSet; C : String;
Begin
  Write('<div class="cmd">');
  Rs := Db.Query('SELECT * FROM StdCommand WHERE EntityName = ' + SqlS(Ent) + ' AND Place = ''Liste'' AND Active = 1 ' +
                 'ORDER BY Position');
  While Not Rs.Eof Do
  Begin
    If (Rs['Action'] <> 'Adresse') And CmdVisible(Rs, '', 0) And CanWrite(Ent) Then
    Begin
      C := '';
      If Rs['Confirm'] <> '' Then C := ' onclick="return confirm(''' + StrReplace(H(Rs['Confirm']), '''', '\''') + ''')"';
      Write('<button class="btn" type="submit" name="cmd" value="' + IntToStr(Rs['Id']) + '"' + C + '>' + H(Rs['Label']) +
            '</button> ');
    End;
    Rs.Next;
  End;
  Rs.Close;
  WriteLn('<span class="hint">(sur les lignes cochées)</span></div>');
End;

Function CheckedIds(Ids : String) : String;
Var R, T : String; P : Integer;
Begin
  R := '';
  Ids := Ids + ',';
  While Ids <> '' Do
  Begin
    P := Pos(',', Ids);
    T := Trim(Copy(Ids, 1, P - 1));
    Ids := Copy(Ids, P + 1, 4000);
    If (T <> '') And ParamBool('s' + T) Then
    Begin
      If R <> '' Then R := R + ',';
      R := R + IntToStr(StrToIntDef(T, 0));
    End;
  End;
  CheckedIds := R;
End;

Function CmdRun(CmdId : Integer; Ids : String; Var Msg, Url : String) : Boolean;
Var Rs, F : RecordSet; Ent, Tab, T, Lit, Vl, Err, Lb : String; E : TEntity; Sys, Ok : Boolean; P, RecId, N, Skip : Integer;
Begin
  CmdRun := False;
  Msg := ''; Url := '';
  Rs := Db.Query('SELECT * FROM StdCommand WHERE Id = ' + IntToStr(CmdId) + ' AND Active = 1');
  If Rs.Eof Then
  Begin
    Msg := 'Commande introuvable ou inactive.';
    Exit;
  End;
  Ent := Rs['EntityName']; Lb := Rs['Label'];
  Sys := SysTable(Ent) <> '';
  If Not Sys Then
    If Not EntityByName(Ent, E) Then
    Begin
      Msg := 'Entité introuvable.';
      Exit;
    End;
  Tab := EntityTable(Ent);
  If Not CanWrite(Ent) Then
  Begin
    Msg := 'Vous n''avez pas le droit de modifier ' + EntityLabel(Ent) + '.';
    Exit;
  End;
  If Ids = '' Then
  Begin
    Msg := 'Cochez au moins une ligne.';
    Exit;
  End;
  N := 0; Skip := 0;
  Ids := Ids + ',';
  While Ids <> '' Do
  Begin
    P := Pos(',', Ids);
    RecId := StrToIntDef(Copy(Ids, 1, P - 1), 0);
    Ids := Copy(Ids, P + 1, 4000);
    If (RecId > 0) And (DbCount(Tab, 'Id = ' + IntToStr(RecId)) > 0) Then
    Begin
      If Not CmdVisible(Rs, Tab, RecId) Then Skip := Skip + 1
      Else
      Begin
        T := Rs['Action'];
        If T = 'Adresse' Then Url := Expand(Rs['Value'], Tab, RecId, True)
        Else If T = 'Définir champ' Then
        Begin
          Vl := Expand(Rs['Value'], Tab, RecId, False);
          If Sys Then
          Begin
            If ColumnNumeric(Tab, Rs['Field']) Then Lit := SqlN(NumOf(Vl)) Else Lit := SqlS(Vl);
          End
          Else
          Begin
            F := Db.Query('SELECT FType, Size, Choices FROM StdField WHERE EntityId = ' + IntToStr(E.Id) + ' AND Name = ' +
                          SqlS(Rs['Field']));
            If F.Eof Then Lit := SqlS(Vl) Else Lit := ConvValue(F['FType'], F['Size'], F['Choices'], Vl, Ok);
            F.Close;
          End;
          Db.Execute('UPDATE ' + Tab + ' SET ' + Rs['Field'] + ' = ' + Lit + ' WHERE Id = ' + IntToStr(RecId));
          Audit(Ent, RecId, 'Commande', Rs['Label'] + ' : ' + Rs['Field'] + ' = ' + Vl);
          If Not Sys Then RunWorkflows(E, RecId, 'Modification');
        End
        Else If T = 'Créer tâche' Then
        Begin
          Db.Execute('INSERT INTO CrmActivity (Kind, Subject, RegEntity, RegId, DueDate, Done, OwnerId, Notes, Created) VALUES (' +
                     '''Tâche'', ' + SqlS(Clip(Expand(Rs['Value'], Tab, RecId, False), 100)) + ', ' + SqlS(Ent) + ', ' +
                     IntToStr(RecId) + ', ' + SqlS(AddDaysIso(TodayIso, 1)) + ', 0, ' + IntToStr(DbUserId) + ', ' +
                     SqlS('Commande : ' + Rs['Label']) + ', ' + SqlS(NowIso) + ')');
          Audit(Ent, RecId, 'Commande', Rs['Label'] + ' : tâche');
        End
        Else If T = 'Flux de travail' Then
        Begin
          If Not WorkflowApply(E, RecId, Rs['WorkflowId'], '') Then Skip := Skip + 1;
        End
        Else If T = 'Supprimer' Then
        Begin
          If Not RecordDelete(E, RecId, Err) Then Skip := Skip + 1;
        End;
        N := N + 1;
      End;
    End;
  End;
  Rs.Close;
  If Url <> '' Then Msg := ''
  Else
  Begin
    Msg := Lb + ' : ' + IntToStr(N) + ' enregistrement(s)';
    If Skip > 0 Then Msg := Msg + ', ' + IntToStr(Skip) + ' ignoré(s) (condition non remplie)';
    Msg := Msg + '.';
  End;
  CmdRun := N > 0;
End;

Procedure CmdHandle(RecId : Integer; BackUrl : String; Var Err : String);
Var Msg, Go : String;
Begin
  If CmdRun(ParamInt('cmd', 0), IntToStr(RecId), Msg, Go) Then
  Begin
    If Go <> '' Then Response.Redirect(Go);
    Flash(Msg);
    Response.Redirect(BackUrl);
  End
  Else Err := Msg;
End;

Initialization
  { base installee avant la barre de commandes (mise a jour de UniPascal
    sans reinitialiser la base) : la table est creee a la premiere page }
  If DbInstalled Then
    If TableColumns('StdCommand') = '|' Then
      Db.Execute('CREATE TABLE IF NOT EXISTS StdCommand (Id IDENTITY PRIMARY KEY, EntityName VARCHAR(30), ' +
                 'Place VARCHAR(8), Label VARCHAR(40), Action VARCHAR(16), Field VARCHAR(30), Value VARCHAR(200), ' +
                 'WorkflowId INTEGER, RoleName VARCHAR(40), CondField VARCHAR(30), CondOp VARCHAR(4), CondValue VARCHAR(60), ' +
                 'Confirm VARCHAR(120), Position INTEGER, Active INTEGER) USING ''STDCMD.DAT''');
End.
