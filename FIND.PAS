{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Turbo Pascal, Free Pascal)
}

Program FIND(Input,Output);

Uses DOS;

Const
 MaxFiles=32;

Var
 Language:(_French,_English,_Germany,_Italian,_Spain);
 TmpLanguage:String;
 Option:Set of (NoCaseSensitive,NotInLine,ShowLine,CountOnly);
 I,J,K,NFiles,NbFound:Integer;
 FindSet,AnyFound,AnyError:Boolean;
 FileList:Array[1..MaxFiles]of String;
 UpFind,Dir:String;
 LineNumber,Count:LongInt;
 Found:Boolean;
 FileFind:Text;
 Info:SearchRec;
 FindStr,CurrLine:String;

Function StrToUpper(S:String):String;
Var
 I:Byte;
Begin
 For I:=1 to Length(S)do Begin
  If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

Function Match(Const L:String):Boolean;
Var
 R:Boolean;
Begin
 If NoCaseSensitive in Option Then R:=Pos(UpFind,StrToUpper(L))>0
                              Else R:=Pos(UpFind,L)>0;
 If NotInLine in Option Then R:=Not R;
 Match:=R;
End;

Procedure DoLine;
Begin
 Inc(LineNumber);
 If Match(CurrLine)Then Begin
  Inc(Count);
  If Not(CountOnly in Option)Then Begin
   If ShowLine in Option Then WriteLn('[',LineNumber,']',' ':4,CurrLine)
                         Else WriteLn(CurrLine);
  End;
 End;
End;

{ Parcourt un fichier (Name<>'') ou l'entree standard (Name='') ;
  /C n'affiche que le nombre de lignes retenues }
Procedure ScanText(Var T:Text;Const Name:String);
Begin
 LineNumber:=0;
 Count:=0;
 If Name=''Then Begin
  While Not EOF do Begin
   ReadLn(CurrLine);
   DoLine;
  End;
 End
  Else
 Begin
  If Not(CountOnly in Option)Then WriteLn('-------- ',Name);
  While Not EOF(T)do Begin
   ReadLn(T,CurrLine);
   DoLine;
  End;
 End;
 If CountOnly in Option Then Begin
  If Name<>''Then WriteLn('-------- ',Name,' : ',Count)
             Else WriteLn(Count);
 End
  Else
 If Name<>''Then WriteLn;
 If Count>0 Then AnyFound:=True;
End;

BEGIN
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English Else
  If StrToUpper(Copy(TmpLanguage,1,2))='GR'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='IT'Then Language:=_Italian Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='SP')or(StrToUpper(Copy(TmpLanguage,1,2))='ES')Then Language:=_Spain;
 End;
 If(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')or
   (ParamStr(1)='/h')or(ParamStr(1)='/H')Then Begin
  Case Language of
   _Germany:Begin
    WriteLn('Sucht in einer oder mehreren Dateien nach einer Zeichenfolge.');
    WriteLn;
    WriteLn('FIND [/V] [/C] [/N] [/I] "Zeichenfolge" [[Laufwerk:][Pad]Dateiname[...]]');
    WriteLn;
    WriteLn('Zeichenfolge Die zu suchende Zeichenfolge.');
    WriteLn(' /I          Ignoriert Groá-/Kleinschreibung bei der Suche.');
    WriteLn(' /C          Zeigt nur die Anzahl der Zeilen an, die die Zeichenfolge enthalten.');
    WriteLn(' /N          Zeigt die Zeilen mit ihren Zeilennummern an.');
    WriteLn(' /V          Zeigt alle Zeilen an, die die Zeichenfolge NICHT enthalten.');
   End;
   _English:Begin
    WriteLn('Searches for a text string in a file or files.');
    WriteLn;
    WriteLn('FIND [/V] [/C] [/N] [/I] "string" [[drive:][[path]filename[...]]');
    WriteLn;
    WriteLn('"string" Specifies the text string to find.');
    WriteLn('/I       Ignores the case of characters when searching for the string.');
    WriteLn('/C       Displays only the count of lines containing the string.');
    WriteLn('/N       Displays line numbers with the displayed lines.');
    WriteLn('/V       Display all lines NOT containing the specified string.');
   End;
   Else Begin
    WriteLn('FIND : Cette commande permet de rechercher une chaine de caractŠres dans des fichiers.');
    WriteLn;
    WriteLn('Syntaxe : FIND "chaine" [fichier...] [/C] [/I] [/N] [/V]');
    WriteLn;
    WriteLn('"chaine"  Indique la chaŒne de caractŠres … rechercher dans les fichiers.');
    WriteLn('/I        Il ne faut pas effectuer de distinction entre les majuscules et minuscules.');
    WriteLn('/C        Affiche seulement le nombre de lignes contenant la cha'#140'ne.');
    WriteLn('/N        Affiche le num‚ro contenant la chaŒne de caractŠres trouv‚s.');
    WriteLn('/V        Affiche toutes les lignes ne contenant pas la chaŒne de caractŠres recherch‚s.');
   End;
  End;
 End
  Else
 If ParamCount>0Then Begin
  Option:=[];
  FindStr:='';
  FindSet:=False;
  NFiles:=0;
  For I:=1 to ParamCount do Begin
   If StrToUpper(ParamStr(I))='/I'Then Include(Option,NoCaseSensitive) Else
   If StrToUpper(ParamStr(I))='/N'Then Include(Option,ShowLine) Else
   If StrToUpper(ParamStr(I))='/V'Then Include(Option,NotInLine) Else
   If StrToUpper(ParamStr(I))='/C'Then Include(Option,CountOnly)
    Else
   Begin
    If(FindStr='')and(Not FindSet)Then Begin
     FindStr:=ParamStr(I);
     If(Length(FindStr)>=2)and(FindStr[1]='"')and(FindStr[Length(FindStr)]='"')Then
      FindStr:=Copy(FindStr,2,Length(FindStr)-2);
     FindSet:=True;
    End
     Else
    If NFiles<MaxFiles Then Begin
     Inc(NFiles);
     FileList[NFiles]:=ParamStr(I);
    End;
   End;
  End;
  If FindStr=''Then Begin
   WriteLn('Chaine de caracteres de recherche requis !');
   Halt(2);
  End;
  If NoCaseSensitive in Option Then UpFind:=StrToUpper(FindStr)
                               Else UpFind:=FindStr;
  AnyFound:=False;
  AnyError:=False;
  If NFiles=0 Then ScanText(FileFind,'')
   Else
  For J:=1 to NFiles do Begin
   { le repertoire du masque est garde devant le nom trouve }
   Dir:=FileList[J];
   K:=Length(Dir);
   While(K>0)and(Not(Dir[K]in['\','/',':']))do Dec(K);
   Dir:=Copy(Dir,1,K);
   NbFound:=0;
   FindFirst(FileList[J],AnyFile,Info);
   While DOSError=0 do Begin
    If Info.Attr and (Directory or VolumeID)=0 Then Begin
     Inc(NbFound);
     Assign(FileFind,Dir+Info.Name);
     {$I-}Reset(FileFind);{$I-}
     If IOResult=0 Then Begin
      ScanText(FileFind,Info.Name);
      Close(FileFind);
     End
      Else
     Begin
      WriteLn('Fichier inaccessible : ',Dir+Info.Name);
      AnyError:=True;
     End;
    End;
    FindNext(Info);
   End;
   If NbFound=0 Then Begin
    WriteLn('Fichier introuvable : ',FileList[J]);
    AnyError:=True;
   End;
  End;
  If(NFiles>0)and(Not AnyFound)and(Not(CountOnly in Option))and(Not AnyError)Then
   WriteLn('Aucun resultat de trouve');
  { code de retour : 0 trouve, 1 rien trouve, 2 erreur (IF ERRORLEVEL) }
  If AnyError Then Halt(2) Else
  If AnyFound Then Halt(0)
              Else Halt(1);
 End
  Else
 Begin
  WriteLn('Parametre requis !');
  Halt(2);
 End;
END.
