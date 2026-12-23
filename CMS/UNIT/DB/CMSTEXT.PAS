{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: CMS OS2-Zero - textes longs (contenu des articles et des
                pages, commentaires) dans la base Btrieve, par morceaux.
}

Unit CmsText;

{ Un champ VARCHAR de Btrieve 5.x tient au plus 254 caracteres ; le
  contenu d'un article est donc range dans la table CmsText (fichier
  TEXTS.DAT) en morceaux de 240 octets : Kind ('P' article ou page, 'C'
  commentaire, 'R' revision), OwnerId (numero de l'article...), Seq
  (ordre), Chunk. L'index IxTextOwner (sur OwnerId) les retrouve par
  l'arbre B. Le texte est relu bout a bout dans l'ordre de Seq ; un
  morceau garde ses espaces de fin (zstring de Btrieve). }

Interface

Uses CmsCore, CmsDb;

Const
  TextChunk = 240;

Function TextGet(Kind : String; Id : Integer) : String;
Procedure TextSet(Kind : String; Id : Integer; S : String);
Procedure TextDel(Kind : String; Id : Integer);

Implementation

Function TextGet(Kind : String; Id : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Chunk FROM CmsText WHERE OwnerId = ' + IntToStr(Id) + ' AND Kind = ' + SqlS(Kind) +
                 ' ORDER BY Seq');
  While Not Rs.Eof Do
  Begin
    R := R + Rs['Chunk'];
    Rs.Next;
  End;
  Rs.Close;
  TextGet := R;
End;

Procedure TextDel(Kind : String; Id : Integer);
Begin
  Db.Execute('DELETE FROM CmsText WHERE OwnerId = ' + IntToStr(Id) + ' AND Kind = ' + SqlS(Kind));
End;

Procedure TextSet(Kind : String; Id : Integer; S : String);
Var K, N, Seq : Integer;
Begin
  TextDel(Kind, Id);
  N := Length(S);
  K := 1; Seq := 1;
  While K <= N Do
  Begin
    Db.Execute('INSERT INTO CmsText (Kind, OwnerId, Seq, Chunk) VALUES (' + SqlS(Kind) + ', ' + IntToStr(Id) + ', ' +
               IntToStr(Seq) + ', ' + SqlS(Copy(S, K, TextChunk)) + ')');
    K := K + TextChunk;
    Seq := Seq + 1;
  End;
End;

End.
