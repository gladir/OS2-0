{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - cadre des pages : barre de navigation du haut,
                onglets du projet courant, messages, petits outils de
                formulaire.
}

Unit JrLay;

{ PageOpen(titre, rubrique, projet) verifie la connexion (sinon renvoie a
  LOGIN.PSP) et ecrit le haut de la page : barre bleue (JURON, Tableau
  de bord, Projets, Tickets, Creer, Administration pour les
  administrateurs, utilisateur, deconnexion), puis, si un projet est
  ouvert, sa ligne d'onglets (Backlog pour un projet Scrum, Tableau,
  Rapports, Tickets, Parametres) ; enfin une fenetre a barre de titre
  bleue. PageClose la ferme.
  L'ecran de base d'OS2-Zero fait 640 x 480 : pas de barre laterale, les
  onglets du projet sont sur une ligne, et la page se lit dans le
  Navigateur Web d'OS2-Zero (tableaux HTML, valign, CSS 2 simple).
  Flash / FlashErr gardent un message dans la session pour la page
  suivante (apres une redirection), affiche par PageOpen.
  ProjParam lit le projet de l'adresse (?p=CLE ou numero), le charge
  (JrProj.ProjLoad) et refuse la page (403) si l'utilisateur ne le voit
  pas. }

Interface

Uses JrCore, JrDb, JrSec, JrUser, JrProj;

Procedure PageOpen(Title, Section : String; P : Integer);
Procedure PageClose;
Procedure Flash(Msg : String);
Procedure FlashErr(Msg : String);
Procedure ShowErr(Msg : String);
Procedure ShowOk(Msg : String);
Function SelectBox(Name, Items, Cur : String) : String;
Function CheckBox(Name, Lbl : String; On_ : Boolean) : String;
Function Btn(Lbl : String) : String;
Function BtnP(Lbl : String) : String;
Function ActLink(Url, Lbl : String) : String;
Function ProjParam : Integer;
Function SiteTitle : String;

Implementation

Function SiteTitle : String;
Begin
  SiteTitle := Opt('title', JrName);
End;

Procedure Flash(Msg : String);
Begin
  Session('jrflash') := Msg;
End;

Procedure FlashErr(Msg : String);
Begin
  Session('jrflasherr') := Msg;
End;

Procedure ShowErr(Msg : String);
Begin
  If Msg <> '' Then WriteLn('<div class="notice error">' + H(Msg) + '</div>');
End;

Procedure ShowOk(Msg : String);
Begin
  If Msg <> '' Then WriteLn('<div class="notice ok">' + H(Msg) + '</div>');
End;

Function SelectBox(Name, Items, Cur : String) : String;
Var R, F : String; K : Integer;
Begin
  R := '<select name="' + Name + '">';
  K := 1;
  F := Field(Items, '|', K);
  While F <> '' Do
  Begin
    R := R + '<option value="' + H(Field(F, '=', 1)) + '"' + IfS(Field(F, '=', 1) = Cur, ' selected', '') + '>' +
         H(Copy(F, Pos('=', F) + 1, Length(F))) + '</option>';
    K := K + 1;
    F := Field(Items, '|', K);
  End;
  SelectBox := R + '</select>';
End;

Function CheckBox(Name, Lbl : String; On_ : Boolean) : String;
Begin
  CheckBox := '<label><input type="checkbox" name="' + Name + '" value="1"' + IfS(On_, ' checked', '') + '> ' + H(Lbl) + '</label>';
End;

Function Btn(Lbl : String) : String;
Begin
  Btn := '<button type="submit" class="button">' + H(Lbl) + '</button>';
End;

Function BtnP(Lbl : String) : String;
Begin
  BtnP := '<button type="submit" class="button primary">' + H(Lbl) + '</button>';
End;

Function ActLink(Url, Lbl : String) : String;
Var Sep : String;
Begin
  If Pos('?', Url) > 0 Then Sep := '&amp;' Else Sep := '?';
  ActLink := '<a href="' + Url + Sep + 'csrf=' + CsrfToken + '">' + Lbl + '</a>';
End;

Function ProjParam : Integer;
Var V : String; P : Integer;
Begin
  V := Param('p');
  P := StrToIntDef(V, 0);
  If (P = 0) And (V <> '') Then P := ProjIdByKey(V);
  If Not ProjLoad(P) Then
  Begin
    Response.Status := '404 Not Found';
    Deny('Projet introuvable.');
  End;
  If Not CanBrowse(P) Then Deny('Vous n''êtes pas membre du projet ' + CurPKey + '.');
  ProjParam := P;
End;

Procedure Tab(Url, Lbl, Section, Cur : String);
Begin
  Write('<td class="tab' + IfS(Section = Cur, ' on', '') + '" nowrap><a href="' + Url + '">' + StrReplace(Lbl, ' ', '&nbsp;') + '</a></td>');
End;

Procedure PageOpen(Title, Section : String; P : Integer);
Var Msg, Er, K : String;
Begin
  RequireLogin;
  WriteLn('<!DOCTYPE html>');
  WriteLn('<html lang="fr"><head><meta charset="utf-8"><title>' + H(Title) + ' - ' + H(SiteTitle) + '</title>');
  WriteLn('<link rel="stylesheet" href="/SHARED/JURON.CSS"></head><body>');
  WriteLn('<table id="top" width="100%" cellspacing="0" cellpadding="3"><tr valign="middle">');
  WriteLn('<td class="logo"><a href="/DASHBOARD.PSP">' + JrName + '</a></td>');
  WriteLn('<td class="nav">' +
          '<a href="/DASHBOARD.PSP"' + IfS(Section = 'dash', ' class="on"', '') + '>Tableau&nbsp;de&nbsp;bord</a> ' +
          '<a href="/PROJECTS.PSP"' + IfS(Section = 'projects', ' class="on"', '') + '>Projets</a> ' +
          '<a href="/SEARCH.PSP"' + IfS(Section = 'search', ' class="on"', '') + '>Tickets</a> ' +
          IfS(Can('create_issue'), '<a class="create" href="/CREATE.PSP' + IfS(P > 0, '?p=' + IntToStr(P), '') + '">+&nbsp;Créer</a> ', '') +
          IfS(IsAdmin, '<a href="/ADMIN/USERS.PSP"' + IfS(Section = 'admin', ' class="on"', '') + '>Administration</a>', '') +
          '</td>');
  WriteLn('<td class="who" align="right" nowrap><a href="/PROFILE.PSP">' + H(UserName) + '</a> ' +
          '<a href="/LOGOUT.PSP?csrf=' + CsrfToken + '">Quitter</a></td></tr></table>');
  If (P > 0) And (CurPId = P) Then
  Begin
    K := IntToStr(P);
    WriteLn('<table class="ptabs" width="100%" cellspacing="0" cellpadding="3"><tr><td class="pname">' +
            '<img src="/SHARED/PROJ.GIF" width="16" height="16" alt=""> <b>' + H(CurPKey) + '</b> <span class="hint">' +
            H(Clip(CurPName, 28)) + '</span></td>');
    If CurPBoard = 'scrum' Then Tab('/BACKLOG.PSP?p=' + K, 'Backlog', 'backlog', Section);
    Tab('/BOARD.PSP?p=' + K, IfS(CurPBoard = 'scrum', 'Sprint actif', 'Tableau'), 'board', Section);
    Tab('/REPORTS.PSP?p=' + K, 'Rapports', 'reports', Section);
    Tab('/SEARCH.PSP?p=' + K + '&amp;st=open', 'Tickets', 'issues', Section);
    Tab('/PROJECT.PSP?p=' + K, 'Paramètres', 'settings', Section);
    WriteLn('</tr></table>');
  End;
  WriteLn('<div id="main"><div class="titlebar">' + H(Title) + '</div><div class="panel">');
  Msg := Session('jrflash');
  Er := Session('jrflasherr');
  If Msg <> '' Then
  Begin
    ShowOk(Msg);
    Session('jrflash') := '';
  End;
  If Er <> '' Then
  Begin
    ShowErr(Er);
    Session('jrflasherr') := '';
  End;
End;

Procedure PageClose;
Begin
  WriteLn('</div><p class="footer">' + JrName + ' ' + JrVersion + ' &middot; gestion de projets agile en Pascal Server Pages ' +
          '&middot; Serveur Web d''OS2-Zero &middot; base Btrieve</p></div></body></html>');
End;

End.
