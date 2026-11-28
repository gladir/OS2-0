{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Turbo Pascal 7, Free Pascal 3.2)
  @description: Fabrique une archive .PAK (UNIPASCL.PAK) a partir d'un
                dossier et de ses sous-dossiers, pour le CD-ROM d'OS/2-0
                (MAKEISO ne place des fichiers qu'a la racine du CD).
}

Program MKPAK;

{ Syntaxe :
    MKPAK archive.pak dossier [dossier_vide ...]

  - Format (petit-boutiste) : 'UPAK', octet de version (1), puis des
    entrees : 'D' longueur nom (dossier), 'F' longueur nom taille(4) donnees
    (fichier), 'E' (fin). Les noms sont relatifs au dossier, separes par
    '\', en majuscules.
  - Les dossiers suivant le premier sont crees vides dans l'archive (par
    exemple DB, LOG, TEMP : la base est creee par l'installation).
  - Les fichiers de la base (*.DAT, *.DDF) et les fichiers caches ne sont
    pas recopies.
  - L'archive est extraite par UniPascal Administration (APPS/UPADMIN.PAS)
    vers C:\SERVER\UNIPASCAL (ou D:\SERVER\UNIPASCAL depuis le CD-ROM). }

{$IFDEF FPC}
  {$MODE TP}
{$ENDIF}

Uses Dos;

Const
  {$IFDEF UNIX}
  PathSep = '/';
  {$ELSE}
  PathSep = '\';
  {$ENDIF}

Var
  Pak : File;
  NFiles, NDirs : LongInt;
  Total : LongInt;
  Buf : Array[0..32767] Of Byte;

Function Up(S : String) : String;
Var K : Integer;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  Up := S;
End;

Procedure PutB(B : Byte);
Begin
  BlockWrite(Pak, B, 1);
End;

Procedure PutName(Kind : Char; Name : String);
Begin
  PutB(Ord(Kind));
  PutB(Length(Name));
  If Length(Name) > 0 Then BlockWrite(Pak, Name[1], Length(Name));
End;

Procedure PutLong(V : LongInt);
Begin
  PutB(V And 255); PutB((V Shr 8) And 255); PutB((V Shr 16) And 255); PutB((V Shr 24) And 255);
End;

Function Skip(Name : String) : Boolean;
Var E : String; P : Integer;
Begin
  Skip := (Name = '') Or (Name[1] = '.');
  P := Length(Name);
  While (P > 0) And (Name[P] <> '.') Do Dec(P);
  If P > 0 Then
  Begin
    E := Up(Copy(Name, P, 4));
    If (E = '.DAT') Or (E = '.DDF') Or (E = '.BAK') Then Skip := True;
  End;
End;

Procedure AddFile(Src, Rel : String);
Var F : File; N, Sz : LongInt; R : Word;
Begin
  Assign(F, Src);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('MKPAK : lecture impossible : ', Src);
    Halt(1);
  End;
  Sz := FileSize(F);
  PutName('F', Rel);
  PutLong(Sz);
  N := Sz;
  While N > 0 Do
  Begin
    If N > SizeOf(Buf) Then R := SizeOf(Buf) Else R := N;
    BlockRead(F, Buf, R);
    BlockWrite(Pak, Buf, R);
    Dec(N, R);
  End;
  Close(F);
  Inc(NFiles);
  Inc(Total, Sz);
End;

Procedure AddDir(Src, Rel : String);
Var SR : SearchRec; Names : Array[1..64] Of String[64]; IsDir : Array[1..64] Of Boolean; N, K : Integer;
    Sep, Sub : String;
Begin
  If Rel <> '' Then
  Begin
    PutName('D', Rel);
    Inc(NDirs);
  End;
  { d'abord la liste (FindFirst ne peut pas etre imbrique sous TP) }
  N := 0;
  FindFirst(Src + PathSep + '*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And (N < 64) Then
    Begin
      Inc(N);
      Names[N] := SR.Name;
      IsDir[N] := (SR.Attr And Directory) <> 0;
    End;
    FindNext(SR);
  End;
  {$IFDEF FPC}
  FindClose(SR);
  {$ENDIF}
  If Rel = '' Then Sep := '' Else Sep := Rel + '\';
  For K := 1 To N Do
  Begin
    Sub := Src + PathSep + Names[K];
    If IsDir[K] Then AddDir(Sub, Sep + Up(Names[K]))
    Else If Not Skip(Names[K]) Then AddFile(Sub, Sep + Up(Names[K]));
  End;
End;

Var
  K : Integer;

Begin
  If ParamCount < 2 Then
  Begin
    WriteLn('Syntaxe : MKPAK archive.pak dossier [dossier_vide ...]');
    Halt(1);
  End;
  Assign(Pak, ParamStr(1));
  {$I-} Rewrite(Pak, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    WriteLn('MKPAK : ecriture impossible : ', ParamStr(1));
    Halt(1);
  End;
  BlockWrite(Pak, 'UPAK', 4);
  PutB(1);
  NFiles := 0; NDirs := 0; Total := 0;
  AddDir(ParamStr(2), '');
  For K := 3 To ParamCount Do
  Begin
    PutName('D', Up(ParamStr(K)));
    Inc(NDirs);
  End;
  PutB(Ord('E'));
  Close(Pak);
  WriteLn(ParamStr(1), ' : ', NFiles, ' fichiers, ', NDirs, ' dossiers, ', Total, ' octets.');
End.
