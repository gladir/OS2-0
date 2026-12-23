{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - mise en forme du contenu : paragraphes
                automatiques, nettoyage du HTML, marque "Lire la suite",
                texte des commentaires.
}

Unit CmsFmt;

{ Le contenu d'un article est du HTML simple ecrit dans l'editeur ; les
  lignes vides separent les paragraphes (Autop les entoure de <p>, une
  fin de ligne seule devient <br>), sauf autour des blocs deja balises
  (<h2>, <ul>, <blockquote>, <pre>, <table>, <figure>...).
  La marque <!--suite--> coupe l'article : la page d'accueil et les
  archives n'en montrent que le debut, suivi du lien "Lire la suite".
  Sanitize retire ce qui peut executer du code dans le navigateur des
  visiteurs (<script>, <iframe>, <object>, <embed>, <style>, <form>,
  attributs on...=, adresses javascript:) : il s'applique a tout ce
  qu'ecrivent les auteurs et contributeurs ; les administrateurs et
  editeurs ont la capacite unfiltered_html. Un commentaire n'accepte
  aucune balise : il est echappe en entier. }

Interface

Uses CmsCore;

Const
  MoreTag = '<!--suite-->';

Function Autop(S : String) : String;
Function Sanitize(S : String) : String;
Function HasMore(S : String) : Boolean;
Function BeforeMore(S : String) : String;
Function CommentHtml(S : String) : String;

Implementation

Function IsBlock(S : String) : Boolean;
Var L : String;
Begin
  L := LowerCase(Copy(Trim(S), 1, 12));
  IsBlock := (Copy(L, 1, 2) = '<h') Or (Copy(L, 1, 3) = '<ul') Or (Copy(L, 1, 3) = '<ol') Or (Copy(L, 1, 3) = '<li') Or
             (Copy(L, 1, 11) = '<blockquote') Or (Copy(L, 1, 4) = '<pre') Or (Copy(L, 1, 6) = '<table') Or
             (Copy(L, 1, 4) = '<div') Or (Copy(L, 1, 2) = '<p') Or (Copy(L, 1, 7) = '<figure') Or (Copy(L, 1, 3) = '<hr') Or
             (Copy(L, 1, 4) = '<!--') Or (Copy(L, 1, 3) = '<dl') Or (Copy(L, 1, 8) = '<section');
End;

{ bloc qui garde ses lignes telles quelles (texte preformate, tableau...) }
Function IsRaw(S : String) : Boolean;
Var L : String;
Begin
  L := LowerCase(Copy(Trim(S), 1, 12));
  IsRaw := (Copy(L, 1, 4) = '<pre') Or (Copy(L, 1, 6) = '<table') Or (Copy(L, 1, 11) = '<blockquote') Or
           (Copy(L, 1, 4) = '<div') Or (Copy(L, 1, 7) = '<figure') Or (Copy(L, 1, 8) = '<section');
End;

{ bloc melant des lignes d'elements (<h2>, <ul>...) et du texte : le texte
  est mis en paragraphes, les elements restent tels quels }
Function MixedBlock(B : String) : String;
Var R, Par, Ln, Rest : String; P : Integer;
Begin
  R := ''; Par := '';
  Rest := B + #10;
  While Rest <> '' Do
  Begin
    P := Pos(#10, Rest);
    Ln := Trim(Copy(Rest, 1, P - 1));
    Rest := Copy(Rest, P + 1, Length(Rest));
    If IsBlock(Ln) Or (Copy(Ln, 1, 2) = '</') Then
    Begin
      If Par <> '' Then R := R + '<p>' + Par + '</p>' + #10;
      Par := '';
      R := R + Ln + #10;
    End
    Else If Ln <> '' Then
    Begin
      If Par <> '' Then Par := Par + '<br>' + #10;
      Par := Par + Ln;
    End;
  End;
  If Par <> '' Then R := R + '<p>' + Par + '</p>' + #10;
  MixedBlock := R;
End;

Function Autop(S : String) : String;
Var R, B, Rest : String; P : Integer;
Begin
  R := '';
  S := StrReplace(S, #13, '');
  Rest := S + #10#10;
  While Rest <> '' Do
  Begin
    P := Pos(#10#10, Rest);
    If P = 0 Then
    Begin
      B := Rest; Rest := '';
    End
    Else
    Begin
      B := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 2, Length(Rest));
    End;
    B := Trim(B);
    If B <> '' Then
    Begin
      If IsRaw(B) Then R := R + B + #10
      Else If IsBlock(B) Then R := R + MixedBlock(B)
      Else R := R + '<p>' + StrReplace(B, #10, '<br>' + #10) + '</p>' + #10;
    End;
  End;
  Autop := R;
End;

{ retire les elements Tag (ouverture ... fermeture) ; L est S en minuscules }
Function DropElem(S, Tag : String) : String;
Var L : String; P, Q : Integer;
Begin
  L := LowerCase(S);
  P := Pos('<' + Tag, L);
  While P > 0 Do
  Begin
    Q := Pos('</' + Tag, Copy(L, P, Length(L)));
    If Q = 0 Then
    Begin
      { sans fermeture : jusqu'a la fin de la balise ouvrante }
      Q := Pos('>', Copy(L, P, Length(L)));
      If Q = 0 Then Q := Length(L) - P + 1;
    End
    Else
    Begin
      Q := Q + Length(Tag) + 2;
      While (P + Q - 1 <= Length(L)) And (Copy(L, P + Q - 1, 1) <> '>') Do Q := Q + 1;
    End;
    S := Copy(S, 1, P - 1) + Copy(S, P + Q, Length(S));
    L := LowerCase(S);
    P := Pos('<' + Tag, L);
  End;
  DropElem := S;
End;

Function Sanitize(S : String) : String;
Var L, C : String; P, K : Integer;
Begin
  S := DropElem(S, 'script');
  S := DropElem(S, 'style');
  S := DropElem(S, 'iframe');
  S := DropElem(S, 'object');
  S := DropElem(S, 'embed');
  S := DropElem(S, 'form');
  S := DropElem(S, 'meta');
  S := DropElem(S, 'link');
  { attributs on...= : " onclick=" -> " data-x=" }
  L := LowerCase(S);
  P := Pos(' on', L);
  While P > 0 Do
  Begin
    K := P + 3;
    C := Copy(L, K, 1);
    While (C >= 'a') And (C <= 'z') Do
    Begin
      K := K + 1;
      C := Copy(L, K, 1);
    End;
    If (C = '=') And (K > P + 3) Then
    Begin
      S := Copy(S, 1, P) + 'data-x' + Copy(S, K, Length(S));
      L := LowerCase(S);
    End;
    K := Pos(' on', Copy(L, P + 1, Length(L)));
    If K = 0 Then P := 0 Else P := P + K;
  End;
  L := LowerCase(S);
  P := Pos('javascript:', L);
  While P > 0 Do
  Begin
    S := Copy(S, 1, P - 1) + 'x-' + Copy(S, P + 11, Length(S));
    L := LowerCase(S);
    P := Pos('javascript:', L);
  End;
  Sanitize := S;
End;

Function HasMore(S : String) : Boolean;
Begin
  HasMore := Pos(MoreTag, S) > 0;
End;

Function BeforeMore(S : String) : String;
Var P : Integer;
Begin
  P := Pos(MoreTag, S);
  If P > 0 Then BeforeMore := Copy(S, 1, P - 1) Else BeforeMore := S;
End;

Function CommentHtml(S : String) : String;
Begin
  CommentHtml := Autop(H(S));
End;

End.
