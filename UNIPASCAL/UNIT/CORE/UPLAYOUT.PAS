{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal - mise en page : barre du haut, plan du site par
                module (selon les privileges), barre de commandes, messages,
                formulaires, grilles et pagination.
}

Unit UpLayout;

Interface

Uses UpCore, UpDb, UpSec;

Procedure PageBegin(Title, Module : String);
Procedure PageEnd;
{ balises ajoutees a l'en-tete (<head>) de la prochaine page : script d'un
  formulaire du Studio... }
Procedure HeadAdd(S : String);
{ message affiche a la page suivante (apres une redirection) }
Procedure Flash(Msg : String);
Procedure FlashErr(Msg : String);
Procedure ShowError(Msg : String);
{ barre de commandes : Cmd('Nouveau', '/CRM/ACCOUNT.PSP') ... }
Procedure CmdBegin;
Procedure Cmd(Lbl, Url : String);
Procedure CmdPost(Lbl, Action, Confirm : String);
Procedure CmdEnd;
{ formulaires (deux colonnes) }
Procedure FormBegin(Action : String);
Procedure FormEnd;
Procedure Section(Title : String);
Procedure FText(Lbl, Name, Value : String; Req : Boolean);
Procedure FPass(Lbl, Name : String);
Procedure FArea(Lbl, Name, Value : String);
Procedure FDate(Lbl, Name, Value : String);
{ Options : 'valeur=Libelle|valeur2=Libelle 2' (ou 'A|B|C') }
Procedure FSelect(Lbl, Name, Options, Value : String);
{ liste tiree de la base : SELECT Id, Libelle ... }
Procedure FLookup(Lbl, Name, Sql, Value : String; Blank : Boolean);
Procedure FCheck(Lbl, Name : String; Checked : Boolean);
Procedure FHidden(Name, Value : String);
Procedure FRead(Lbl, Value : String);
Procedure FButtons(SaveLbl, CancelUrl : String);
{ grilles }
Procedure GridBegin(Cols : String);
Procedure GridEnd(Empty : Boolean);
Procedure Pager(Total, Page, Size : Integer; BaseUrl : String);
Function Badge(Text : String) : String;
Function Lnk(Url, Text : String) : String;
Procedure SearchBox(Action, Value, Hint : String);
Function PageSize : Integer;
Procedure KpiBegin;
Procedure Kpi(Lbl, Value, Url : String);
Procedure KpiEnd;

Implementation

Var
  CurModule, PageHead : String;

Procedure HeadAdd(S : String);
Begin
  PageHead := PageHead + S;
End;

Procedure NavItem(Url, Lbl, Module : String);
Begin
  If Module = CurModule Then Write('<a class="on" href="' + Url + '">' + Lbl + '</a>')
  Else Write('<a href="' + Url + '">' + Lbl + '</a>');
End;

Procedure NavGroup(Title : String);
Begin
  Write('<div class="grp">' + Title + '</div>');
End;

{ applications du Studio : un groupe par application active, une entree
  par entite publiee (StdApp.Entities = 'nom,nom') }
Procedure NavApps;
Var Rs, R : RecordSet; C, Nm : String; P : Integer;
Begin
  Rs := Db.Query('SELECT Label, Entities FROM StdApp WHERE Active = 1 ORDER BY Label');
  While Not Rs.Eof Do
  Begin
    NavGroup(H(Rs['Label']));
    C := Rs['Entities'] + ',';
    While C <> '' Do
    Begin
      P := Pos(',', C);
      Nm := Trim(Copy(C, 1, P - 1));
      C := Copy(C, P + 1, 500);
      If Nm <> '' Then
      Begin
        R := Db.Query('SELECT PluralLabel FROM StdEntity WHERE Name = ' + SqlS(Nm) + ' AND Published = 1');
        If Not R.Eof Then NavItem('/STUDIO/ENTITIES/RECORDS.PSP?e=' + Nm, H(R['PluralLabel']), 'X:' + Nm);
        R.Close;
      End;
    End;
    Rs.Next;
  End;
  Rs.Close;
End;

Procedure PageBegin(Title, Module : String);
Var F, Fe, Top : String;
Begin
  CurModule := Module;
  WriteLn('<!DOCTYPE html>');
  WriteLn('<html lang="fr"><head><meta charset="utf-8"><title>' + H(Title) + ' - ' + UpAppName + '</title>');
  { theme du Studio (Studio > Theme) : feuille THEME.CSS et ressource CSS }
  WriteLn('<link rel="stylesheet" href="/SHARED/STYLE.CSS">' + Setting('theme.head', '') +
          '<script src="/SHARED/APP.JS"></script>' + PageHead + '</head><body>');
  Top := Setting('theme.top', '');
  If Top = '' Then Top := UpAppName;
  Write('<table class="top" cellspacing="0"><tr><td class="brand"><a href="/INDEX.PSP">' + Top + '</a></td>');
  Write('<td class="co">' + H(Setting('company.name', '')) + '</td>');
  { environnement (DEV, QA... : Studio > Environnements) }
  F := Setting('env.top', '');
  If (F <> '') Or (CurEnv <> '') Then Write('<td class="envc">' + IfS(F <> '', F, '<a class="env" href="/ENV.PSP">' + CurEnv + '</a>') + '</td>');
  If LoggedIn Then
    Write('<td class="user">' + H(UserName) + ' &middot; ' + H(UserRole) +
          ' &middot; <a href="/ADMIN/PROFILE.PSP">Profil</a> &middot; <a href="/ENV.PSP">Environnement</a> &middot; ' +
          '<a href="/LOGOUT.PSP">D&eacute;connexion</a></td>');
  WriteLn('</tr></table>');
  WriteLn('<table class="frame" cellspacing="0"><tr><td class="nav">');
  If LoggedIn Then
  Begin
    NavItem('/INDEX.PSP', 'Tableau de bord', 'HOME');
    If Can('CRM', 'R') Then
    Begin
      NavGroup('Clients (CRM)');
      NavItem('/CRM/ACCOUNTS.PSP', 'Comptes', 'ACCOUNT');
      NavItem('/CRM/CONTACTS.PSP', 'Contacts', 'CONTACT');
      NavItem('/CRM/LEADS.PSP', 'Pistes', 'LEAD');
      NavItem('/CRM/OPPS.PSP', 'Opportunit&eacute;s', 'OPP');
      NavItem('/CRM/ACTIVITS.PSP', 'Activit&eacute;s', 'ACTIVITY');
    End;
    If Can('SALES', 'R') Then
    Begin
      NavGroup('Ventes');
      NavItem('/SALES/ORDERS.PSP', 'Commandes', 'ORDER');
      NavItem('/SALES/PRODUCTS.PSP', 'Produits', 'PRODUCT');
    End;
    If Can('FINANCE', 'R') Then
    Begin
      NavGroup('Finances');
      NavItem('/FINANCE/INVOICES.PSP', 'Factures', 'INVOICE');
      NavItem('/FINANCE/PAYMENTS.PSP', 'Paiements', 'PAYMENT');
    End;
    If Can('INVENTORY', 'R') Then
    Begin
      NavGroup('Inventaire');
      NavItem('/INVENTORY/STOCK.PSP', 'Stocks', 'STOCK');
      NavItem('/INVENTORY/MOVES.PSP', 'Mouvements', 'MOVE');
    End;
    If Can('ADMIN', 'R') Then
    Begin
      NavGroup('Administration');
      NavItem('/ADMIN/USERS.PSP', 'Utilisateurs', 'USER');
      NavItem('/ADMIN/ROLES.PSP', 'R&ocirc;les', 'ROLE');
      NavItem('/ADMIN/SETTINGS.PSP', 'Param&egrave;tres', 'SETTING');
      NavItem('/ADMIN/AUDIT.PSP', 'Journal d''audit', 'AUDIT');
    End;
    NavApps;
    If Can('STUDIO', 'R') Then
    Begin
      NavGroup('Studio');
      NavItem('/STUDIO/INDEX.PSP', 'Personnalisation', 'STUDIO');
    End;
  End;
  WriteLn('</td><td class="main">');
  WriteLn('<h1>' + H(Title) + '</h1>');
  F := Session('flash'); Fe := Session('flasherr');
  If F <> '' Then
  Begin
    WriteLn('<div class="msg ok">' + H(F) + '</div>');
    Session('flash') := '';
  End;
  If Fe <> '' Then
  Begin
    WriteLn('<div class="msg err">' + H(Fe) + '</div>');
    Session('flasherr') := '';
  End;
End;

Procedure PageEnd;
Begin
  WriteLn('</td></tr></table>');
  WriteLn('<div class="foot">' + UpAppName + ' ' + UpVersion + ' &middot; Pascal Server Pages &middot; Serveur Web d''OS/2-0 &middot; base Btrieve</div>');
  WriteLn('</body></html>');
End;

Procedure Flash(Msg : String);
Begin
  Session('flash') := Msg;
End;

Procedure FlashErr(Msg : String);
Begin
  Session('flasherr') := Msg;
End;

Procedure ShowError(Msg : String);
Begin
  If Msg <> '' Then WriteLn('<div class="msg err">' + H(Msg) + '</div>');
End;

Procedure CmdBegin;
Begin
  Write('<div class="cmd">');
End;

Procedure Cmd(Lbl, Url : String);
Begin
  Write('<a class="btn" href="' + Url + '">' + Lbl + '</a>');
End;

{ commande qui modifie des donnees : un petit formulaire POST (jeton CSRF) }
Procedure CmdPost(Lbl, Action, Confirm : String);
Begin
  Write('<form class="inl" method="post" action="' + Action + '"');
  If Confirm <> '' Then Write(' onsubmit="return confirm(''' + StrReplace(H(Confirm), '''', '\''') + ''')"');
  Write('><input type="hidden" name="csrf" value="' + CsrfToken + '"><button class="btn" type="submit">' + Lbl + '</button></form>');
End;

Procedure CmdEnd;
Begin
  WriteLn('</div>');
End;

Procedure FormBegin(Action : String);
Begin
  WriteLn('<form method="post" action="' + Action + '"><input type="hidden" name="csrf" value="' + CsrfToken + '">');
  WriteLn('<table class="form">');
End;

Procedure FormEnd;
Begin
  WriteLn('</table></form>');
End;

Procedure Section(Title : String);
Begin
  WriteLn('<tr><td colspan="2" class="sec">' + H(Title) + '</td></tr>');
End;

Procedure LblCell(Lbl : String; Req : Boolean);
Begin
  Write('<tr><td class="lbl">' + H(Lbl));
  If Req Then Write(' <span class="req">*</span>');
  Write('</td><td>');
End;

Procedure FText(Lbl, Name, Value : String; Req : Boolean);
Begin
  LblCell(Lbl, Req);
  WriteLn('<input type="text" name="' + Name + '" value="' + H(Value) + '" size="40"></td></tr>');
End;

Procedure FPass(Lbl, Name : String);
Begin
  LblCell(Lbl, False);
  WriteLn('<input type="password" name="' + Name + '" size="30"></td></tr>');
End;

Procedure FArea(Lbl, Name, Value : String);
Begin
  LblCell(Lbl, False);
  WriteLn('<textarea name="' + Name + '" rows="4" cols="50">' + H(Value) + '</textarea></td></tr>');
End;

Procedure FDate(Lbl, Name, Value : String);
Begin
  LblCell(Lbl, False);
  WriteLn('<input type="text" name="' + Name + '" value="' + H(Value) + '" size="12"> <span class="hint">AAAA-MM-JJ</span></td></tr>');
End;

Procedure FSelect(Lbl, Name, Options, Value : String);
Var S, Item, V, L : String; P, Q : Integer;
Begin
  LblCell(Lbl, False);
  Write('<select name="' + Name + '">');
  S := Options + '|';
  While S <> '' Do
  Begin
    P := Pos('|', S);
    Item := Copy(S, 1, P - 1);
    S := Copy(S, P + 1, 2000);
    If Item <> '' Then
    Begin
      Q := Pos('=', Item);
      If Q > 0 Then
      Begin
        V := Copy(Item, 1, Q - 1); L := Copy(Item, Q + 1, 200);
      End
      Else
      Begin
        V := Item; L := Item;
      End;
      Write('<option value="' + H(V) + '"' + IfS(V = Value, ' selected', '') + '>' + H(L) + '</option>');
    End;
  End;
  WriteLn('</select></td></tr>');
End;

Procedure FLookup(Lbl, Name, Sql, Value : String; Blank : Boolean);
Var Rs : RecordSet; V : String;
Begin
  LblCell(Lbl, False);
  Write('<select name="' + Name + '">');
  If Blank Then Write('<option value="0">(aucun)</option>');
  Rs := Db.Query(Sql);
  While Not Rs.Eof Do
  Begin
    V := Rs[0];
    Write('<option value="' + H(V) + '"' + IfS(V = Value, ' selected', '') + '>' + H(Rs[1]) + '</option>');
    Rs.Next;
  End;
  Rs.Close;
  WriteLn('</select></td></tr>');
End;

Procedure FCheck(Lbl, Name : String; Checked : Boolean);
Begin
  LblCell(Lbl, False);
  WriteLn('<input type="checkbox" name="' + Name + '" value="1"' + IfS(Checked, ' checked', '') + '></td></tr>');
End;

Procedure FHidden(Name, Value : String);
Begin
  WriteLn('<input type="hidden" name="' + Name + '" value="' + H(Value) + '">');
End;

Procedure FRead(Lbl, Value : String);
Begin
  LblCell(Lbl, False);
  WriteLn(Value + '</td></tr>');
End;

Procedure FButtons(SaveLbl, CancelUrl : String);
Begin
  Write('<tr><td></td><td class="buttons"><button class="btn pri" type="submit">' + SaveLbl + '</button>');
  If CancelUrl <> '' Then Write(' <a class="btn" href="' + CancelUrl + '">Annuler</a>');
  WriteLn('</td></tr>');
End;

Procedure GridBegin(Cols : String);
Var S : String; P : Integer;
Begin
  Write('<table class="grid" cellspacing="0"><tr>');
  S := Cols + '|';
  While S <> '' Do
  Begin
    P := Pos('|', S);
    If P > 1 Then Write('<th>' + Copy(S, 1, P - 1) + '</th>');
    S := Copy(S, P + 1, 2000);
  End;
  WriteLn('</tr>');
End;

Procedure GridEnd(Empty : Boolean);
Begin
  If Empty Then WriteLn('<tr><td colspan="20" class="empty">Aucun enregistrement.</td></tr>');
  WriteLn('</table>');
End;

Procedure Pager(Total, Page, Size : Integer; BaseUrl : String);
Var N, Sep : String;
Begin
  If Pos('?', BaseUrl) > 0 Then Sep := '&' Else Sep := '?';
  N := IntToStr((Total + Size - 1) Div Size);
  If Total <= Size Then
  Begin
    WriteLn('<div class="pager">' + IntToStr(Total) + ' enregistrement(s)</div>');
    Exit;
  End;
  Write('<div class="pager">' + IntToStr(Total) + ' enregistrement(s) &middot; page ' + IntToStr(Page) + ' de ' + N + ' ');
  If Page > 1 Then Write('<a href="' + BaseUrl + Sep + 'page=' + IntToStr(Page - 1) + '">&laquo; Pr&eacute;c&eacute;dente</a> ');
  If Page * Size < Total Then Write('<a href="' + BaseUrl + Sep + 'page=' + IntToStr(Page + 1) + '">Suivante &raquo;</a>');
  WriteLn('</div>');
End;

Function Badge(Text : String) : String;
Var C : String;
Begin
  C := 'b';
  If (Text = 'Actif') Or (Text = 'Gagnée') Or (Text = 'Payée') Or (Text = 'Qualifiée') Or (Text = 'Livrée') Or
     (Text = 'Facturée') Or (Text = 'Terminée') Then C := 'b ok'
  Else If (Text = 'Perdue') Or (Text = 'Annulée') Or (Text = 'Disqualifiée') Or (Text = 'Inactif') Or
          (Text = 'En retard') Then C := 'b bad'
  Else If (Text = 'Brouillon') Or (Text = 'Nouvelle') Or (Text = 'Ouverte') Or (Text = 'Confirmée') Then C := 'b new';
  Badge := '<span class="' + C + '">' + H(Text) + '</span>';
End;

Function Lnk(Url, Text : String) : String;
Begin
  Lnk := '<a href="' + Url + '">' + H(Text) + '</a>';
End;

Procedure SearchBox(Action, Value, Hint : String);
Begin
  WriteLn('<form class="search" method="get" action="' + Action + '"><input type="text" name="q" value="' + H(Value) +
          '" size="30" placeholder="' + H(Hint) + '"> <button class="btn" type="submit">Rechercher</button></form>');
End;

Function PageSize : Integer;
Begin
  PageSize := StrToIntDef(Setting('page.size', '20'), 20);
End;

Procedure KpiBegin;
Begin
  Write('<table class="kpis" cellspacing="8"><tr>');
End;

Procedure Kpi(Lbl, Value, Url : String);
Begin
  Write('<td class="kpi"><a href="' + Url + '"><div class="v">' + Value + '</div><div class="l">' + Lbl + '</div></a></td>');
End;

Procedure KpiEnd;
Begin
  WriteLn('</tr></table>');
End;

Initialization
  CurModule := ''; PageHead := '';
End.
