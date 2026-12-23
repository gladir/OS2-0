{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Serveur Web d'OS2-Zero, pages PSP)
  @description: JURON - textes longs (descriptions des tickets et des
                projets, commentaires) dans la base Btrieve, par morceaux.
}

Unit JrText;

{ Un champ VARCHAR de Btrieve 5.x tient au plus 254 caracteres ; une
  description de ticket est donc rangee dans la table JrText (fichier
  TEXTS.DAT) en morceaux de 240 octets : Kind ('I' ticket, 'C'
  commentaire, 'P' projet), OwnerId (numero du ticket...), Seq (ordre),
  Chunk. L'index IxTextOwner (sur OwnerId) les retrouve par l'arbre B. Le
  texte est relu bout a bout dans l'ordre de Seq. Un texte est limite a
  TextMax caracteres (64 morceaux). }

Interface

Uses JrCore, JrDb;

Const
  TextChunk = 240;
  TextMax = 15000;

Function TextGet(Kind : String; Id : Integer) : String;
Procedure TextSet(Kind : String; Id : Integer; S : String);
Procedure TextDel(Kind : String; Id : Integer);

Implementation

Function TextGet(Kind : String; Id : Integer) : String;
Var Rs : RecordSet; R : String;
Begin
  R := '';
  Rs := Db.Query('SELECT Chunk FROM JrText WHERE OwnerId = ' + IntToStr(Id) + ' AND Kind = ' + SqlS(Kind) +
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
  Db.Execute('DELETE FROM JrText WHERE OwnerId = ' + IntToStr(Id) + ' AND Kind = ' + SqlS(Kind));
End;

Procedure TextSet(Kind : String; Id : Integer; S : String);
Var K, N, Seq : Integer;
Begin
  TextDel(Kind, Id);
  If Length(S) > TextMax Then S := Copy(S, 1, TextMax);
  N := Length(S);
  K := 1; Seq := 1;
  While K <= N Do
  Begin
    Db.Execute('INSERT INTO JrText (Kind, OwnerId, Seq, Chunk) VALUES (' + SqlS(Kind) + ', ' + IntToStr(Id) + ', ' +
               IntToStr(Seq) + ', ' + SqlS(Copy(S, K, TextChunk)) + ')');
    K := K + TextChunk;
    Seq := Seq + 1;
  End;
End;

End.
