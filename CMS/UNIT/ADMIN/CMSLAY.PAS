{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - cadre des pages d'administration : barre du
                haut, menu lateral selon le role, messages, petits outils
                de formulaire.
}

Unit CmsLay;

{ AdminOpen(titre, rubrique) verifie la connexion (sinon renvoie a
  LOGIN.PSP), publie les articles planifies arrives a echeance et ecrit
  le haut de la page : barre du site (nom du site, lien "Voir le site",
  utilisateur, deconnexion), menu lateral dont les rubriques dependent
  des capacites du role (CmsSec.Can), puis le titre. AdminClose ferme la
  page. Flash / FlashErr gardent un message dans la session pour la page
  suivante (apres une redirection), affiche par AdminOpen.
  L'apparence (SHARED\ADMIN.CSS) reprend celle d'OS/2 Warp : fond gris,
  barre de titre bleue, boutons en relief. }

Interface

Uses CmsCore, CmsDb, CmsSec, CmsPost, CmsCmt;

Procedure AdminOpen(Title, Section : String);
Procedure AdminClose;
Procedure Flash(Msg : String);
Procedure FlashErr(Msg : String);
Procedure ShowErr(Msg : String);
Procedure ShowOk(Msg : String);
{ liste de choix : Items = 'valeur=libelle|valeur=libelle' }
Function SelectBox(Name, Items, Cur : String) : String;
Function CheckBox(Name, Lbl : String; On_ : Boolean) : String;
Function Btn(Lbl : String) : String;
{ lien d'action protege (jeton CSRF dans l'adresse, pour les GET) }
Function ActLink(Url, Lbl : String) : String;
Function CsrfGetOk : Boolean;
Procedure BackTo(Url : String);

Implementation

Procedure Flash(Msg : String);
Begin
  Session('cmsflash') := Msg;
End;

Procedure FlashErr(Msg : String);
Begin
  Session('cmsflasherr') := Msg;
End;

Procedure ShowErr(Msg : String);
Begin
  If Msg <> '' Then WriteLn('<div class="notice error"><p>' + H(Msg) + '</p></div>');
End;

Procedure ShowOk(Msg : String);
Begin
  If Msg <> '' Then WriteLn('<div class="notice ok"><p>' + H(Msg) + '</p></div>');
End;

Procedure BackTo(Url : String);
Begin
  Response.Redirect(Url);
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

Function ActLink(Url, Lbl : String) : String;
Var Sep : String;
Begin
  If Pos('?', Url) > 0 Then Sep := '&amp;' Else Sep := '?';
  ActLink := '<a href="' + Url + Sep + 'csrf=' + CsrfToken + '">' + H(Lbl) + '</a>';
End;

Function CsrfGetOk : Boolean;
Begin
  CsrfGetOk := (Request.QueryString('csrf') <> '') And (Request.QueryString('csrf') = CsrfToken);
End;

Procedure Item(Url, Lbl, Section, Cur : String; Badge : Integer);
Begin
  Write('<li' + IfS(Section = Cur, ' class="on"', '') + '><a href="' + Url + '">' + Lbl);
  If Badge > 0 Then Write(' <span class="badge">' + IntToStr(Badge) + '</span>');
  WriteLn('</a></li>');
End;

Procedure Sub(Url, Lbl : String);
Begin
  WriteLn('<li class="sub"><a href="' + Url + '">' + Lbl + '</a></li>');
End;

Procedure AdminOpen(Title, Section : String);
Var Msg, Er : String;
Begin
  RequireLogin;
  PublishDue;
  WriteLn('<!DOCTYPE html>');
  WriteLn('<html lang="fr"><head><meta charset="utf-8"><title>' + H(Title) + ' - ' + H(Opt('blogname', CmsName)) +
          ' &mdash; Administration</title>');
  WriteLn('<link rel="stylesheet" href="/SHARED/ADMIN.CSS"><script src="/SHARED/ADMIN.JS"></script></head><body class="admin">');
  WriteLn('<div id="topbar"><span class="logo">' + CmsName + '</span> <a href="/">' + H(Opt('blogname', CmsName)) +
          '</a> &middot; <a href="/" target="_blank">Voir le site</a>' +
          IfS(Can('edit_posts'), ' &middot; <a href="/ADMIN/POST.PSP">+ Créer</a>', '') +
          '<span class="who">Bonjour, <a href="/ADMIN/PROFILE.PSP">' + H(UserName) + '</a> (' + H(RoleLabel(UserRole)) +
          ') &middot; <a href="/LOGOUT.PSP?csrf=' + CsrfToken + '">Se déconnecter</a></span></div>');
  WriteLn('<table id="wrap" cellspacing="0" cellpadding="0"><tr><td id="side" valign="top" width="150"><ul class="adminmenu">');
  Item('/ADMIN/INDEX.PSP', 'Tableau de bord', 'dashboard', Section, 0);
  If Can('edit_posts') Then
  Begin
    Item('/ADMIN/POSTS.PSP', 'Articles', 'posts', Section, 0);
    If Section = 'posts' Then
    Begin
      Sub('/ADMIN/POSTS.PSP', 'Tous les articles');
      Sub('/ADMIN/POST.PSP', 'Ajouter');
      If Can('manage_categories') Then
      Begin
        Sub('/ADMIN/TERMS.PSP?tax=category', 'Catégories');
        Sub('/ADMIN/TERMS.PSP?tax=tag', 'Étiquettes');
      End;
    End;
  End;
  If Can('upload_files') Then Item('/ADMIN/MEDIA.PSP', 'Médias', 'media', Section, 0);
  If Can('edit_pages') Then
  Begin
    Item('/ADMIN/POSTS.PSP?type=page', 'Pages', 'pages', Section, 0);
    If Section = 'pages' Then
    Begin
      Sub('/ADMIN/POSTS.PSP?type=page', 'Toutes les pages');
      Sub('/ADMIN/POST.PSP?type=page', 'Ajouter');
    End;
  End;
  If Can('moderate_comments') Then Item('/ADMIN/COMMENTS.PSP', 'Commentaires', 'comments', Section, PendingComments);
  If Can('manage_options') Then
  Begin
    Item('/ADMIN/THEMES.PSP', 'Apparence', 'appearance', Section, 0);
    If Section = 'appearance' Then
    Begin
      Sub('/ADMIN/THEMES.PSP', 'Thèmes');
      Sub('/ADMIN/MENUS.PSP', 'Menus');
      Sub('/ADMIN/WIDGETS.PSP', 'Widgets');
    End;
    Item('/ADMIN/PLUGINS.PSP', 'Extensions', 'plugins', Section, 0);
  End;
  If Can('list_users') Then
  Begin
    Item('/ADMIN/USERS.PSP', 'Utilisateurs', 'users', Section, 0);
    If Section = 'users' Then
    Begin
      Sub('/ADMIN/USERS.PSP', 'Tous les utilisateurs');
      Sub('/ADMIN/USER.PSP', 'Ajouter');
      Sub('/ADMIN/PROFILE.PSP', 'Votre profil');
    End;
  End
  Else Item('/ADMIN/PROFILE.PSP', 'Profil', 'profile', Section, 0);
  If Can('manage_options') Then
  Begin
    Item('/ADMIN/TOOLS.PSP', 'Outils', 'tools', Section, 0);
    Item('/ADMIN/SETTINGS.PSP', 'Réglages', 'settings', Section, 0);
    If Section = 'settings' Then
    Begin
      Sub('/ADMIN/SETTINGS.PSP?tab=general', 'Général');
      Sub('/ADMIN/SETTINGS.PSP?tab=lecture', 'Lecture');
      Sub('/ADMIN/SETTINGS.PSP?tab=discussion', 'Discussion');
      Sub('/ADMIN/SETTINGS.PSP?tab=medias', 'Médias');
      Sub('/ADMIN/SETTINGS.PSP?tab=permaliens', 'Permaliens');
    End;
  End;
  WriteLn('</ul></td><td id="main" valign="top">');
  WriteLn('<div class="titlebar">' + H(Title) + '</div><div class="panel">');
  Msg := Session('cmsflash');
  Er := Session('cmsflasherr');
  If Msg <> '' Then
  Begin
    ShowOk(Msg);
    Session('cmsflash') := '';
  End;
  If Er <> '' Then
  Begin
    ShowErr(Er);
    Session('cmsflasherr') := '';
  End;
End;

Procedure AdminClose;
Begin
  WriteLn('</div><p class="footer">' + CmsName + ' ' + CmsVersion + ' &middot; Pascal Server Pages sur le Serveur Web ' +
          'd''OS2-Zero &middot; base Btrieve</p></td></tr></table></body></html>');
End;

End.
