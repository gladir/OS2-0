{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS/2-0, pages PSP)
  @description: UniPascal Studio - theme du site : logo de l'entreprise
                (ressource Web), nom affiche, couleurs (bandeau, couleur
                principale, liens, boutons, plan du site, fond), police et
                taille du texte, feuille de style supplementaire. Le theme
                est ecrit dans WEB\SHARED\THEME.CSS (version dans
                l'adresse pour le cache) et dans les parametres theme.* ;
                l'apercu applique les valeurs a un exemple sans les
                enregistrer.
}

Unit UpTheme;

Interface

Uses UpCore, UpDb, UpRes;

Const
  ThemeFonts = 'Segoe UI|Helvetica|Arial|Verdana|Tahoma|Trebuchet MS|Georgia|Times New Roman|Courier New';

Type
  TTheme = Record
    Logo, Brand, Banner, BannerText, Primary, Link, Button, ButtonText, Nav, Bg, Font, Extra : String;
    Size : Integer;
  End;

Procedure ThemeDefaults(Var T : TTheme);
Procedure ThemeLoad(Var T : TTheme);
Procedure ThemeFromForm(Var T : TTheme);
{ couleurs #RGB ou #RRGGBB (ramenees a #rrggbb), police connue, taille 10 a
  20, logo : ressource image, feuille supplementaire : ressource CSS }
Function ThemeCheck(Var T : TTheme; Var Err : String) : Boolean;
{ feuille de style du theme ; Scope : prefixe des selecteurs ('.pv' pour
  l'apercu, '' pour le site) }
Function ThemeCss(Var T : TTheme; Scope : String) : String;
Function ThemeSave(Var T : TTheme; Var Err : String) : Boolean;
Procedure ThemeReset;
{ en-tete du site (nom et logo) selon le theme }
Function ThemeBrandHtml(Var T : TTheme) : String;
{ le theme est-il personnalise ? }
Function ThemeActive : Boolean;

Implementation

Procedure ThemeDefaults(Var T : TTheme);
Begin
  T.Logo := ''; T.Brand := 'UniPascal'; T.Banner := '#002050'; T.BannerText := '#ffffff'; T.Primary := '#0078d4';
  T.Link := '#005a9e'; T.Button := '#0078d4'; T.ButtonText := '#ffffff'; T.Nav := '#ffffff'; T.Bg := '#f3f2f1';
  T.Font := 'Segoe UI'; T.Extra := ''; T.Size := 14;
End;

Procedure ThemeLoad(Var T : TTheme);
Begin
  ThemeDefaults(T);
  T.Logo := Setting('theme.logo', T.Logo); T.Brand := Setting('theme.brand', T.Brand);
  T.Banner := Setting('theme.banner', T.Banner); T.BannerText := Setting('theme.bannertext', T.BannerText);
  T.Primary := Setting('theme.primary', T.Primary); T.Link := Setting('theme.link', T.Link);
  T.Button := Setting('theme.button', T.Button); T.ButtonText := Setting('theme.buttontext', T.ButtonText);
  T.Nav := Setting('theme.nav', T.Nav); T.Bg := Setting('theme.bg', T.Bg); T.Font := Setting('theme.font', T.Font);
  T.Extra := Setting('theme.css', T.Extra); T.Size := StrToIntDef(Setting('theme.size', '14'), 14);
End;

Procedure ThemeFromForm(Var T : TTheme);
Begin
  T.Logo := Param('Logo'); T.Brand := Param('Brand'); T.Banner := Param('Banner'); T.BannerText := Param('BannerText');
  T.Primary := Param('Primary'); T.Link := Param('Link'); T.Button := Param('Button'); T.ButtonText := Param('ButtonText');
  T.Nav := Param('Nav'); T.Bg := Param('Bg'); T.Font := Param('Font'); T.Extra := Param('Extra');
  T.Size := ParamInt('Size', 14);
End;

{ couleur normalisee (#rrggbb) ; '' si invalide }
Function NormColor(C : String) : String;
Var K : Integer; D, R : String;
Begin
  C := LowerCase(Trim(C));
  If Copy(C, 1, 1) <> '#' Then C := '#' + C;
  If Length(C) = 4 Then C := '#' + Copy(C, 2, 1) + Copy(C, 2, 1) + Copy(C, 3, 1) + Copy(C, 3, 1) + Copy(C, 4, 1) + Copy(C, 4, 1);
  R := C;
  If Length(C) <> 7 Then R := ''
  Else
    For K := 2 To 7 Do
    Begin
      D := Copy(C, K, 1);
      If Pos(D, '0123456789abcdef') = 0 Then R := '';
    End;
  NormColor := R;
End;

Function Hex2(S : String) : Integer;
Begin
  Hex2 := (Pos(Copy(S, 1, 1), '0123456789abcdef') - 1) * 16 + Pos(Copy(S, 2, 1), '0123456789abcdef') - 1;
End;

Function ToHex2(N : Integer) : String;
Var D : String;
Begin
  D := '0123456789abcdef';
  If N < 0 Then N := 0;
  If N > 255 Then N := 255;
  ToHex2 := Copy(D, N Div 16 + 1, 1) + Copy(D, N Mod 16 + 1, 1);
End;

{ teinte claire d'une couleur (melange avec du blanc, Pct de la couleur) }
Function Tint(C : String; Pct : Integer) : String;
Var R, G, B : Integer;
Begin
  C := NormColor(C);
  If C = '' Then
  Begin
    Tint := '#eeeeee';
    Exit;
  End;
  R := Hex2(Copy(C, 2, 2)); G := Hex2(Copy(C, 4, 2)); B := Hex2(Copy(C, 6, 2));
  R := 255 - ((255 - R) * Pct) Div 100; G := 255 - ((255 - G) * Pct) Div 100; B := 255 - ((255 - B) * Pct) Div 100;
  Tint := '#' + ToHex2(R) + ToHex2(G) + ToHex2(B);
End;

Function ColorOk(Lbl : String; Var C : String; Var Err : String) : Boolean;
Begin
  If (Err = '') And (NormColor(C) = '') Then Err := Lbl + ' : couleur #RRGGBB attendue (exemple : #0078d4).';
  If Err = '' Then C := NormColor(C);
  ColorOk := Err = '';
End;

Function ThemeCheck(Var T : TTheme; Var Err : String) : Boolean;
Begin
  Err := '';
  T.Brand := Trim(T.Brand);
  If T.Brand = '' Then T.Brand := 'UniPascal';
  If Length(T.Brand) > 40 Then Err := 'Nom affiché : 40 caractères au plus.';
  If ColorOk('Bandeau', T.Banner, Err) Then ;
  If ColorOk('Texte du bandeau', T.BannerText, Err) Then ;
  If ColorOk('Couleur principale', T.Primary, Err) Then ;
  If ColorOk('Liens', T.Link, Err) Then ;
  If ColorOk('Boutons', T.Button, Err) Then ;
  If ColorOk('Texte des boutons', T.ButtonText, Err) Then ;
  If ColorOk('Plan du site', T.Nav, Err) Then ;
  If ColorOk('Fond des pages', T.Bg, Err) Then ;
  If (Err = '') And (Pos('|' + T.Font + '|', '|' + ThemeFonts + '|') = 0) Then Err := 'Police inconnue.';
  If (Err = '') And ((T.Size < 10) Or (T.Size > 20)) Then Err := 'Taille du texte : 10 à 20 points.';
  If (Err = '') And (T.Logo <> '') And Not (ResExists(T.Logo) And (ResKindOf(T.Logo) = 'Image')) Then
    Err := 'Logo : choisissez une image des ressources Web (Studio > Ressources).';
  If (Err = '') And (T.Extra <> '') And Not (ResExists(T.Extra) And (ResKindOf(T.Extra) = 'Feuille de style')) Then
    Err := 'Feuille de style supplémentaire : choisissez une ressource CSS.';
  ThemeCheck := Err = '';
End;

Function FontStack(F : String) : String;
Begin
  If (F = 'Georgia') Or (F = 'Times New Roman') Then FontStack := '"' + F + '", Georgia, "Times New Roman", serif'
  Else If F = 'Courier New' Then FontStack := '"Courier New", Courier, monospace'
  Else FontStack := '"' + F + '", Helvetica, Arial, sans-serif';
End;

{ regle CSS : chaque selecteur recoit le prefixe Scope ; body -> Scope }
Function Rule(Scope, Sels, Body : String) : String;
Var R, S : String; P : Integer;
Begin
  R := '';
  Sels := Sels + ',';
  While Sels <> '' Do
  Begin
    P := Pos(',', Sels);
    S := Trim(Copy(Sels, 1, P - 1));
    Sels := Copy(Sels, P + 1, 1000);
    If S <> '' Then
    Begin
      If R <> '' Then R := R + ', ';
      If Scope = '' Then R := R + S
      Else If S = 'body' Then R := R + Scope
      Else R := R + Scope + ' ' + S;
    End;
  End;
  Rule := R + ' { ' + Body + ' }' + Chr(10);
End;

Function ThemeCss(Var T : TTheme; Scope : String) : String;
Var S : String;
Begin
  S := '/* UniPascal - theme du site (Studio > Theme) */' + Chr(10);
  S := S + Rule(Scope, 'body', 'font-family: ' + FontStack(T.Font) + '; font-size: ' + IntToStr(T.Size) + 'px; background: ' + T.Bg + ';');
  S := S + Rule(Scope, 'a', 'color: ' + T.Link + ';');
  S := S + Rule(Scope, 'table.top', 'background: ' + T.Banner + '; color: ' + T.BannerText + ';');
  S := S + Rule(Scope, 'td.brand a, td.user a', 'color: ' + T.BannerText + ';');
  S := S + Rule(Scope, 'td.co, td.user', 'color: ' + T.BannerText + '; opacity: 0.85;');
  S := S + Rule(Scope, 'td.brand img.logo', 'height: 28px; vertical-align: middle; margin-right: 8px; border: 0;');
  S := S + Rule(Scope, 'td.nav', 'background: ' + T.Nav + ';');
  S := S + Rule(Scope, 'td.nav a.on', 'background: ' + Tint(T.Primary, 15) + '; border-left-color: ' + T.Primary + ';');
  S := S + Rule(Scope, 'td.sec, td.kpi .v', 'color: ' + T.Primary + ';');
  S := S + Rule(Scope, 'table.grid tr:hover td', 'background: ' + Tint(T.Primary, 6) + ';');
  S := S + Rule(Scope, '.bar div', 'background: ' + T.Primary + ';');
  S := S + Rule(Scope, '.bar', 'background: ' + Tint(T.Primary, 15) + ';');
  S := S + Rule(Scope, '.b.new', 'background: ' + Tint(T.Primary, 15) + '; color: ' + T.Primary + ';');
  S := S + Rule(Scope, '.btn.pri', 'background: ' + T.Button + '; border-color: ' + T.Button + '; color: ' + T.ButtonText + ';');
  S := S + Rule(Scope, '.login h1', 'color: ' + T.Banner + ';');
  ThemeCss := S;
End;

Function ThemeBrandHtml(Var T : TTheme) : String;
Var S : String;
Begin
  S := '';
  If T.Logo <> '' Then S := '<img class="logo" src="' + ResUrl(T.Logo) + '" alt="">';
  ThemeBrandHtml := S + H(T.Brand);
End;

Function ThemeActive : Boolean;
Begin
  ThemeActive := Setting('theme.head', '') <> '';
End;

Procedure Put(K, V : String);
Begin
  SetSetting('theme.' + K, V);
End;

Function ThemeSave(Var T : TTheme; Var Err : String) : Boolean;
Var V, Head : String;
Begin
  ThemeSave := False;
  If Not ThemeCheck(T, Err) Then Exit;
  If Not WriteTextFile(EnvThemeFile(CurEnv), ThemeCss(T, '')) Then
  Begin
    Err := 'La feuille WEB\SHARED\THEME.CSS n''a pas pu être écrite.';
    Exit;
  End;
  Put('logo', T.Logo); Put('brand', T.Brand); Put('banner', T.Banner); Put('bannertext', T.BannerText);
  Put('primary', T.Primary); Put('link', T.Link); Put('button', T.Button); Put('buttontext', T.ButtonText);
  Put('nav', T.Nav); Put('bg', T.Bg); Put('font', T.Font); Put('css', T.Extra); Put('size', IntToStr(T.Size));
  { version dans l'adresse : les navigateurs reprennent la nouvelle feuille }
  V := StrReplace(StrReplace(StrReplace(NowIso, '-', ''), ':', ''), ' ', '');
  Head := '<link rel="stylesheet" href="' + EnvThemeFile(CurEnv) + '?v=' + V + '">';
  If T.Extra <> '' Then Head := Head + '<link rel="stylesheet" href="' + ResUrl(T.Extra) + '">';
  Put('head', Head);
  Put('top', ThemeBrandHtml(T));
  Audit('SysSetting', 0, 'Thème', T.Brand + ' ' + T.Banner + ' ' + T.Primary + ' ' + T.Font);
  ThemeSave := True;
End;

Procedure ThemeReset;
Begin
  Db.Execute('DELETE FROM SysSetting WHERE SKey LIKE ''theme.%''');
  If DeleteFile(EnvThemeFile(CurEnv)) Then ;
  Audit('SysSetting', 0, 'Thème', 'réinitialisé');
End;

End.
