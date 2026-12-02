{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: Turbo Pascal, Free Pascal)
}

Program CMD;

{$M 16384,0,0}

Uses Crt,DOS;

Const
 CommandList:Array[0..37]of String[8]=(
  'BREAK','CALL','CD','CHCP','CHDIR','CLS','COPY','CTTY','DEL','DELETE',
  'DIR','ECHO','ERA','ERASE','EXIT','FOR','HELP','IF','LOADHIGH','MD','MKDIR',
  'PATH','PAUSE','PROMPT','RD','REM','REN','RENAME','RMDIR','SET',
  'SHIFT','TIME','TRUENAME','TYPE','VER','VERIFY','VOL','DATE'
 );

Var
 Language:(_French,_English,_Germany,_Italian,_Spain);
 TmpLanguage:String;
 Pipe,PipeToCommand:Boolean;
 PipeFile:Text;
 RedirOn:Boolean;      { sortie standard redirigee (>, >> ou |) }
 RedirLevel:Byte;      { niveau de traitement par lots de la redirection }
 RedirFile:Text;
 InCmd:Byte;
 Option:(optNone,optCommand);
 Echo:Boolean;
 CommandFound,Terminated:Boolean;
 CmdStr:String;
 CurrCommand,ParamList,PipeCommand:String;
 I,J:Byte;

Function PadRight(S:String;Space:Byte):String;
Var
 I:Byte;
Begin
 If Length(S)<Space Then For I:=Length(S)+1 to Space do S:=S+' ';
 PadRight:=S;
End;

Function PadZeroLeft(Value:Integer;Space:Byte):String;
Var
 S:String;
Begin
 Str(Value,S);
 While Length(S)<Space do S:='0'+S;
 PadZeroLeft:=S;
End;

Function TrimL(S:String):String;
Var
 I:Byte;
Begin
 For I:=1to Length(S)do Begin
  If S[I]<>' 'Then Begin
   TrimL:=Copy(S,I,255);
   Exit;
  End;
 End;
 TrimL:=S;
End;

Function StrToUpper(S:String):String;
Var
 I:Byte;
Begin
 For I:=1 to Length(S)do Begin
  If S[I] in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 End;
 StrToUpper:=S;
End;

Function GetCurrentDisk:Char;
Var
 CurrentDir:String;
Begin
 GetDir(0,CurrentDir);
 GetCurrentDisk:=CurrentDir[1];
End;

Function FileExist(Name:String):Boolean;
Var
 Rec:SearchRec;
Begin
 FindFirst(Name,AnyFile,Rec);
 FileExist:=DosError=0;
End;

Function Path2Drive(Path:String):Char;Begin
 Path:=FExpand(Path);
 Path2Drive:=Path[1];
End;

Function GetDiskLabel(Dsk:Byte):String;
Var
 Info:SearchRec;
 CurrentDir:String;
Begin
 If Dsk=0Then GetDir(0,CurrentDir)
         Else CurrentDir:=Char(Dsk+64);
 FindFirst(CurrentDir[1]+':\*.*',VolumeID,Info);
 While DosError=0do Begin
  If(Info.Attr = VolumeID)Then Begin
   GetDiskLabel:=Info.Name;
   Exit;
  End;
  FindNext(Info);
 End;
 GetDiskLabel:=''
End;

Function CopyFile(Source,Target:String;ShowProgression:Boolean):Boolean;
Var
 SourceFile,TargetFile:File;
 RecordsRead:Integer;
 Buffer:Array[1..1000]of Byte;
Begin
 CopyFile:=False;
 Assign(SourceFile,Source);
 {$I-}Reset(SourceFile,1);{$I+}
 If IOResult<>0Then Begin
  WriteLn('Fichier source introuvable ',Source);
  Exit;
 End;
 Assign(TargetFile,Target);
 {$I-}Rewrite(TargetFile,1);
 If(ShowProgression)Then WriteLn('. = 1000 octets de copies');
 BlockRead(SourceFile,Buffer,SizeOf(Buffer),RecordsRead);
 While RecordsRead>0 do Begin
  If(ShowProgression)Then Write('.');
  BlockWrite(TargetFile,Buffer,RecordsRead);
  BlockRead(SourceFile,Buffer,SizeOf(Buffer),RecordsRead);
 End;
 If(ShowProgression)Then WriteLn;
 Close(SourceFile);
 Close(TargetFile);
 {$I+}
 CopyFile:=True;
End;

Function GetErrorMessage(Code:Word):String;Begin
 Case Code of
  0:GetErrorMessage:='';
  2:GetErrorMessage:='Fichier introuvable';
  3:GetErrorMessage:='Chemin introuvable';
  4:GetErrorMessage:='Trop de fichiers ouvert';
  5:GetErrorMessage:='Acces refuse';
  6:GetErrorMessage:='Handle de fichier invalide';
  12:GetErrorMessage:='Mode d''acces sur disque invalide';
  15:GetErrorMessage:='NumÇro de disque invalide';
  16:GetErrorMessage:='Impossible de supprimer le rÇpertoire';
  17:GetErrorMessage:='Impossible de renommer sur plusieurs volumes';
  100:GetErrorMessage:='Erreur de lecture Ö partir du disque';
  101:GetErrorMessage:='Erreur d''ecriture sur le disque';
  102:GetErrorMessage:='Fichier non attribue';
  103:GetErrorMessage:='Le fichier n''est pas ouvert';
  104:GetErrorMessage:='Le fichier n''est pas ouvert Ö l''entree';
  105:GetErrorMessage:='Le fichier n''est pas ouvert Ö la sortie';
  106:GetErrorMessage:='Numero invalide';
  150:GetErrorMessage:='Disque protege en ecriture';
  151:GetErrorMessage:='Peripherique est inconnu';
  152:GetErrorMessage:='Disque pas pret';
  153:GetErrorMessage:='Commande inconnue';
  154:GetErrorMessage:='Echec de verification CRC';
  155:GetErrorMessage:='Disque invalide';
  156:GetErrorMessage:='Erreur de recherche sur disque';
  157:GetErrorMessage:='Type de media invalide';
  158:GetErrorMessage:='Secteur introuvable';
  159:GetErrorMessage:='L''imprimante n''a plus de papier';
  160:GetErrorMessage:='Erreur d''ecriture sur le peripherique';
  161:GetErrorMessage:='Erreur de lecture sur le peripherique';
  162:GetErrorMessage:='Defaillance materielle';
  Else GetErrorMessage:='Erreur inconnue';
 End;
End;

{$IFDEF OS2PC}
Function SetStdHandle(N,H:LongInt):LongInt; External 'DOSCALLS';
Function VioGetMode(P,H:LongInt):LongInt; External 'VIOCALLS';
Function VioSetMode(P,H:LongInt):LongInt; External 'VIOCALLS';

{ Un programme (Presentation Manager, graphiques) a laisse l'ecran en
  mode graphique : revenir au mode texte 80 x 25 }
Procedure TextModeBack;
Var
 M:Array[0..39]of Byte;
 I:Integer;
Begin
 For I:=0 to 39 do M[I]:=0;
 M[0]:=12;
 If VioGetMode(LongInt(@M),0)=0Then If(M[2]and 2)<>0Then Begin
  For I:=0 to 39 do M[I]:=0;
  M[0]:=8;M[2]:=1;M[3]:=4;M[4]:=80;M[6]:=25;
  VioSetMode(LongInt(@M),0);
 End;
End;
{$ENDIF}

Function TrimR(S:String):String;
Begin
 While(Length(S)>0)and(S[Length(S)]in[' ',#9])do S:=Copy(S,1,Length(S)-1);
 TrimR:=S;
End;

 { Rediriger la sortie standard vers le fichier ou le peripherique Name
   (Add : ajout a la fin, >>). Sous OS/2-0, le noyau redirige la sortie
   standard du processus (SetStdHandle) : les commandes internes et les
   programmes lances y ecrivent ; ailleurs, Output est reassigne. }
Procedure StartRedir(Name:String;Add:Boolean);
Var
 Err:Integer;
 {$IFDEF OS2PC}
 PL:^LongInt;
 R:LongInt;
 {$ENDIF}
Begin
 If(RedirOn)or(Name='')Then Exit;
 Assign(RedirFile,Name);
 {$I-}
 If(Add)Then Begin
  Append(RedirFile);
  If IoResult<>0 Then Rewrite(RedirFile);
 End
  Else
 Rewrite(RedirFile);
 Err:=IoResult;
 {$I+}
 If Err<>0Then Begin
  WriteLn('Redirection impossible vers ',Name,' : ',GetErrorMessage(Err));
  Exit;
 End;
 {$IFDEF OS2PC}
  PL:=@RedirFile;
  R:=SetStdHandle(-11,PL^);
 {$ELSE}
  Close(RedirFile);
  Assign(Output,Name);
  Append(Output);
 {$ENDIF}
 RedirOn:=True;
 RedirLevel:=InCmd;
End;

 { Retour de la sortie standard a la console }
Procedure StopRedir;
{$IFDEF OS2PC}
Var
 R:LongInt;
{$ENDIF}
Begin
 If Not(RedirOn)Then Exit;
 {$IFDEF OS2PC}
  R:=SetStdHandle(-11,0);
  Close(RedirFile);
 {$ELSE}
  Close(Output);
  AssignCrt(Output);
  Rewrite(Output);
 {$ENDIF}
 RedirOn:=False;
End;

Procedure ExtractCommand;
Var
 I,J:Byte;
 Target:String;
 Add,Path:Boolean;
Begin
 { nom de programme entre guillemets ("PROG.EXE" arguments) : retirer
   les guillemets (un nom sans espace) }
 If(Length(CmdStr)>2)and(CmdStr[1]='"')Then Begin
  J:=2;
  While(J<=Length(CmdStr))and(CmdStr[J]<>'"')do Inc(J);
  If(J<=Length(CmdStr))and(Pos(' ',Copy(CmdStr,2,J-2))=0)Then
   CmdStr:=Copy(CmdStr,2,J-2)+Copy(CmdStr,J+1,255);
 End;
 { chemin explicite (C:\REP\PROG, D:PROG.EXE) : le nom va jusqu'a
   l'espace ou au premier caractere special }
 Path:=(Length(CmdStr)>2)and(CmdStr[2]=':')and(CmdStr[3]<>' ');
 For I:=1 to Length(CmdStr)do Begin
  { PROG.EXE, PROG.COM, PROG.CMD, PROG.BAT : l'extension fait partie du nom
    (CD.. et ECHO. restent des commandes suivies de leur parametre) }
  If(Not Path)and(I>1)and(CmdStr[I]='.')and
    ((StrToUpper(Copy(CmdStr,I,4))='.EXE')or(StrToUpper(Copy(CmdStr,I,4))='.COM')or
     (StrToUpper(Copy(CmdStr,I,4))='.CMD')or(StrToUpper(Copy(CmdStr,I,4))='.BAT'))and
    ((I+4>Length(CmdStr))or Not(CmdStr[I+4]in['A'..'Z','a'..'z','_','-','0'..'9','.']))Then
   Continue;
  If(Path and(CmdStr[I]in[' ','/','|','>','<',',',';','=']))or
    (Not Path and Not(CmdStr[I]in['A'..'Z','a'..'z','_','-','0'..'9']))Then Begin
   CurrCommand:=StrToUpper(Copy(CmdStr,1,I-1));
   ParamList:=TrimL(Copy(CmdStr,I,255));
   For J:=1 to Length(ParamList)do Begin
    Case ParamList[J]of
     '|':Begin
       { la sortie de la commande va dans COMMAND.TMP, lu ensuite par MORE }
      StartRedir('COMMAND.TMP',False);
      PipeToCommand:=True;
      PipeCommand:=TrimL(Copy(ParamList,J+1,255));
      If J=1 Then ParamList:=''
             Else ParamList:=TrimR(Copy(ParamList,1,J-1));
      Break;
     End;
     '>':Begin
       { > fichier : remplacer ; >> fichier : ajouter a la fin }
      Target:=Copy(ParamList,J+1,255);
      Add:=False;
      If(Length(Target)>0)and(Target[1]='>')Then Begin
       Add:=True;
       Target:=Copy(Target,2,255);
      End;
      StartRedir(TrimR(TrimL(Target)),Add);
      If J=1 Then ParamList:=''
             Else ParamList:=TrimR(Copy(ParamList,1,J-1));
      Break;
     End;
    End;
   End;
   Exit;
  End;
 End;
 CurrCommand:=StrToUpper(CmdStr);
 ParamList:='';
End;

Function ExtractParam(Index:Byte):String;
Var
 Count:Word;
 LocalIndex:Word;
 l:Byte;
 Temp:String;
Begin
 Temp:='';Count:=1;LocalIndex:=1;l:=0;
 While Count<=Length(ParamList)do Begin
  If Not(ParamList[Count] in [' ',#9])then Begin
   If LocalIndex=Index Then Begin
    While (Count<=Length(ParamList)) and (Not(ParamList[count] in[' ',#9])) and (l < 256) do Begin
     Temp:=Temp+ParamList[count];
     Inc(l);
     Inc(Count);
    end;
    Temp[0]:=Char(l);
    ExtractParam:=Temp;
    Exit;
   End;
   While (Count<=Length(ParamList)) and (Not(ParamList[count] in [' ',#9])) do Inc(Count);
   Inc(LocalIndex);
  End;
  If Count>=Length(ParamList)Then Break;
  Inc(Count);
 End;
 ExtractParam:=Temp;
End;

Procedure HomeMessage;Begin
 Window(1,1,Lo(WindMax)+1,Hi(WindMax));
 TextBackground(0);
 TextColor(7);
 ClrScr;
 TextBackground(1);
 TextColor(15);
 Write('  OS/2');
 ClrEol;
 GotoXY(63,1);
 Write('Type HELP = aide');
 Window(1,2,Lo(WindMax)+1,Hi(WindMax));
 TextBackground(0);
 TextColor(7);
 WriteLn;
 WriteLn('Operating System/2 Command Interpreter');
 WriteLn;
End;

Procedure ShowPrompt;
Var
 CurrentDir:String;
Begin
 If Not(Echo)Then Exit;
 GetDir(0,CurrentDir);
 Write('[',CurrentDir,']');
End;

Procedure InvalidParam(P:Byte);Begin
 WriteLn('Le parametre suivant est invalide : ',ExtractParam(P));
End;

Procedure BreakCommand;
Var
 FirstParam:String;
 X:Boolean;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display, enable, or disable Ctrl-C and Ctrl-Break checking.');
    WriteLn;
    WriteLn('Format:  BREAK [/?] [OFF|ON]');
   End;
   Else Begin
    WriteLn('BREAK   Cette commande permet de fixer ou de demander l''Çtat du Ctrl+Break.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('BREAK [/?] [OFF|ON]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn('  OFF   Ce paramätre permet de dÇsactiver le Ctrl+C ou Ctrl+Break.');
    WriteLn('  ON    Ce paramätre permet d''activer le Ctrl+C ou Ctrl+Break.');
   End;
  End;
 End
  Else
 If StrToUpper(ParamList)='OFF'Then SetCBreak(False) Else
 If StrToUpper(ParamList)='ON'Then SetCBreak(True)
  Else
 Begin
  GetCBreak(X);
  If(Pipe)Then Begin
   Write(PipeFile,'BREAK = ');
   If(X)Then WriteLn(PipeFile,'on')
        Else WriteLn(PipeFile,'off');
  End
   Else
  Begin
   Write('BREAK = ');
   If(X)Then WriteLn('on')
        Else WriteLn('off');
  End;
 End;
End;

Procedure CallCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure ChDirCommand;
Var
 Drive:Char;
 Error:Word;
 FirstParam,Dir,CurrPath:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display or change the current directory.');
    WriteLn;
    WriteLn('Format:   CD [path | -]');
    WriteLn(' ':14,'or');
    WriteLn(' ':10,'CHDIR [path | -]');
   End;
   Else Begin
    WriteLn('CHDIR   Cette commande permet de fixer ou de demander le rÇpertoire courant.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('CD [/?] chemin');
    WriteLn('CHDIR [/?] chemin');
    WriteLn;
    WriteLn('  /?     Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn(' chemin  Ce paramätre permet d''indiquer le chemin du rep,rtoire.');
   End;
  End;
 End
  Else
 If Length(FirstParam)>0Then Begin
  GetDir(0,CurrPath);
  Drive:=GetCurrentDisk;
  {$I-} ChDir(FirstParam);{$I+}
  Error:=IoResult;
  If Error<>0Then WriteLn(GetErrorMessage(Error));
  If Drive<>GetCurrentDisk Then ChDir(CurrPath);
 End
  Else
 Begin
  GetDir(0,Dir);
  WriteLn(Dir);
 End;
End;

Procedure CHCPCommand;
Var
 Err:Word;
 Regs:Registers;
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  WriteLn('CHCP   Cette commande permet de fixer ou de demander la page de codes.');
  WriteLn;
  WriteLn('Syntaxe:');
  WriteLn;
  WriteLn('CHCP [/?] [code]');
  WriteLn;
  WriteLn('  /?     Ce parametre permet d''afficher l''aide sur cette commande');
  WriteLn(' code    Ce parametre permet d''indiquer la page de code');
 End
  Else
 If FirstParam<>''Then Begin
  Regs.AX:=$6602;
  Val(FirstParam,Regs.BX,Err);
  If Err=0Then Begin
   Intr($21,Regs);
   If(Regs.Flags and FCarry=FCarry)Then Begin
    WriteLn('Impossible de changer le code de page actif');
   End;
  End
   Else
  WriteLn('Code de page invalide.');
 End
  Else
 Begin
  Regs.AX:=$6601;
  Intr($21,Regs);
  If(Regs.Flags and FCarry=FCarry)Then Begin
   WriteLn('Page de code active inconnnu');
  End
   Else
  WriteLn('Page de code active : ',Regs.BX);
 End;
End;

Procedure CLSCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Clear the video display and move the cursor to the upper left');
    WriteLn;
    WriteLn('Format:   CLS [/?]');
   End;
   Else Begin
    WriteLn('CLS   Cette commande permet d''effacer l''Çcran.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('CLS [/?]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  ClrScr;
 End;
End;

{ Le chemin designe-t-il un repertoire existant (racine comprise) ? }
Function IsDirPath(S:String):Boolean;
Var
 Info:SearchRec;
Begin
 IsDirPath:=False;
 If S=''Then Exit;
 If(Pos('*',S)>0)or(Pos('?',S)>0)Then Exit;
 If(S[Length(S)]='\')or((Length(S)=2)and(S[2]=':'))Then Begin
  IsDirPath:=True;
  Exit;
 End;
 FindFirst(S,AnyFile,Info);
 If DosError=0Then IsDirPath:=(Info.Attr and Directory)=Directory;
End;

{ Repertoire d'un chemin (avec la barre finale) }
Function DirPart(S:String):String;
Var
 I:Integer;
Begin
 DirPart:='';
 For I:=Length(S)downto 1do If(S[I]='\')or(S[I]=':')Then Begin
  DirPart:=Copy(S,1,I);
  Exit;
 End;
End;

Procedure CopyCommand;
Var
 P:Byte;
 ShowProgression:Boolean;
 F:File;
 CurrParam,Source,Target,T:String;
 Info:SearchRec;
 N:Integer;
 TDir:Boolean;
Begin
 P:=0;
 ShowProgression:=False;
 Source:='';
 Target:='';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Copy data between disks, directories or files.');
     WriteLn;
     WriteLn('Format:   COPY [/?] [/P] source destination');
     Exit;
    End;
    Else Begin
     WriteLn('COPY   Cette commande permet d''effacer la copie de fichier vers un autre emplacement.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('COPY [/?] [/P] source destination');
     WriteLn;
     WriteLn('    /?       Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('    /P       Ce parametre permet d''afficher la progression de la copie');
     WriteLn('source       Ce parametre permet d''indiquer le fichier source');
     WriteLn('destination  Ce parametre permet d''indiquer le fichier destination');
     Exit;
    End;
   End;
  End
   Else
  If(CurrParam='/P')or(CurrParam='/p')Then ShowProgression:=True
   Else
  If CurrParam<>''Then
  Begin
   If Source=''Then Source:=CurrParam
               Else Target:=CurrParam;
  End;
  If P>9Then Break;
 Until CurrParam='';
 If(Source='')or(Target='')Then Begin
  WriteLn('La source et la destination sont requises');
 End
  Else
 Begin
  { source avec jokers : chaque fichier ; destination repertoire : meme nom }
  If(Pos('*',Source)>0)or(Pos('?',Source)>0)Then Begin
   N:=0;
   { avant la recherche : FindFirst n'a qu'une recherche a la fois }
   TDir:=IsDirPath(Target);
   FindFirst(Source,ReadOnly+Archive+Hidden+SysFile,Info);
   While DosError=0do Begin
    If(Info.Attr and Directory)=0Then Begin
     If TDir Then Begin
      If Target[Length(Target)]='\'Then T:=Target+Info.Name
                                    Else T:=Target+'\'+Info.Name;
     End
      Else
     T:=Target;
     WriteLn(DirPart(Source)+Info.Name);
     If CopyFile(DirPart(Source)+Info.Name,T,ShowProgression)Then Inc(N);
    End;
    FindNext(Info);
   End;
   WriteLn(N,' fichier(s) copie(s)');
  End
   Else
  Begin
   If IsDirPath(Target)Then Begin
    T:=Source;
    While(Pos('\',T)>0)do T:=Copy(T,Pos('\',T)+1,255);
    If Pos(':',T)>0Then T:=Copy(T,Pos(':',T)+1,255);
    If Target[Length(Target)]='\'Then Target:=Target+T
                                  Else Target:=Target+'\'+T;
   End;
   If CopyFile(Source,Target,ShowProgression)Then WriteLn('1 fichier copie')
                                             Else WriteLn('Echec de copie de fichier');
  End;
 End;
End;

Procedure CTTYCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure DateCommand;
Var
 FirstParam:String;
 Year,Month,Day,DayOfMonth:Word;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display and optionnally change the system date.');
    WriteLn;
    WriteLn('Format:   DATE [/?]');
   End;
   Else Begin
    WriteLn('DATE   Cette commande permet de fixer ou de demander la date du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('DATE [/?]');
    WriteLn;
    WriteLn('  /?    Ce paramätre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  GetDate(Year,Month,Day,DayOfMonth);
  If(Pipe)Then WriteLn(PipeFile,'La date du jour est ',Year:4,'-',PadZeroLeft(Month,2),'-',PadZeroLeft(Day,2))
          Else WriteLn('La date du jour est ',Year:4,'-',PadZeroLeft(Month,2),'-',PadZeroLeft(Day,2));
 End;
End;

Procedure DeleteCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Erase one file');
     WriteLn;
     WriteLn('Format:   DEL [/?] file');
     Exit;
    End;
    Else Begin
     WriteLn('DEL   Cette commande permet d''effectuer la suppression de fichier sur un unitÇ de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('DEL [/?] fichier');
     WriteLn;
     WriteLn('    /?    Ce paramätre permet d''afficher l''aide sur cette commande');
     WriteLn(' fichier  Ce paramätre permet d''indiquer le nom du fichier a supprimer.');
     Exit;
    End;
   End;
  End;
  {$I-}Assign(F,CurrParam);
  Erase(F);
  {$I+}
  Err:=IoResult;
  If Err=0Then WriteLn('1 fichier de supprime')
          Else WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure DirCommand;
Var
 P:Byte;
 Info:SearchRec;
 T:DateTime;
 Option:Set of (Pause,Subdirectory,Lower,Brief,Description);
 Column:Set Of (Double,Width);
 TotalNumFiles,TotalSize:LongInt;
 CurrParam,ShowDir,CurrLabel:String;
 CurrDrive:Char;
Begin
 Option:=[];
 Column:=[];
 P:=0;
 ShowDir:='*.*';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If Length(CurrParam)=0Then Break;
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Display information about files and subdirectories.');
     WriteLn;
     WriteLn('Format:   DIR [/?] [/2|/W] [/B] [/P] [path]');
     Exit;
    End;
    Else Begin
     WriteLn('DIR   Cette commande permet d''afficher le contenu d''un repertoire dans l''unit, de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('DIR [/?] [/2|/W] [/B] [/P] [chemin]');
     WriteLn;
     WriteLn(' /?   Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn(' /2   Ce parametre permet d''afficher sur 2 colonnes');
     WriteLn(' /B   Ce parametre enleve l''ent^te et les d,tails de la fin');
     WriteLN(' /P   Ce parametre affiche une pause apres l''affichage d''une page pleine');
     WriteLn(' /W   Ce parametre affiche seulement les fichiers sur plein de colonnes');
     Exit;
    End;
   End;
  End
   Else
  If CurrParam='/2'Then Include(Column,Double) Else
  If(CurrParam='/B')or(CurrParam='/b')Then Include(Option,Brief) Else
  If(CurrParam='/L')or(CurrParam='/l')Then Include(Option,Lower) Else
  If(CurrParam='/P')or(CurrParam='/p')Then Include(Option,Pause) Else
  If(CurrParam='/W')or(CurrParam='/w')Then Include(Column,Width)
                   Else ShowDir:=CurrParam;
  If P>99Then Break;
 Until CurrParam='';
 { repertoire sans masque : son contenu }
 If IsDirPath(ShowDir)Then Begin
  If ShowDir[Length(ShowDir)]='\'Then ShowDir:=ShowDir+'*.*'
                                  Else ShowDir:=ShowDir+'\*.*';
 End;
 CurrDrive:=Path2Drive(ShowDir);
 CurrLabel:=GetDiskLabel(Byte(CurrDrive)-64);
 P:=0;
 FindFirst(ShowDir,AnyFile,Info);
 If(Width)in(Column)Then While DOSError=0 do Begin
  Write(PadRight(Info.Name,16));
  FindNext(Info);
  If(Pause)in(Option)Then Begin
   Inc(P);
   If P=Hi(WindMax)Then Begin
    Write('Presse une touche pour continuer...');
    If ReadKey=#27Then Exit;
    WriteLn;
    P:=0;
   End;
  End;
 End
  Else
 If(Double)in(Column)Then While DOSError=0 do Begin
  Write(PadRight(Info.Name,13));
  If Info.Attr and Directory=Directory Then Begin
   If(Pipe)Then Write(PipeFile,PadRight('<DIR>',9))
           Else Write(PadRight('<DIR>',9));
  End
   Else
  Write(Info.Size:9);
  UnpackTime(Info.Time,T);
  If(Pipe)Then Begin
   Write(PipeFile,' ',T.Year:4,'-',PadZeroLeft(T.Month,2),'-',
         PadZeroLeft(T.Day,2),' ',T.Hour:2,':',PadZeroLeft(T.Min,2),' ');
  End
   Else
  Begin
   Write(' ',T.Year:4,'-',PadZeroLeft(T.Month,2),'-',PadZeroLeft(T.Day,2),' ',
         T.Hour:2,':',PadZeroLeft(T.Min,2),' ');
  End;
  FindNext(Info);
  If(Pause)in(Option)Then Begin
   Inc(P);
   If P=Hi(WindMax)Then Begin
    Write('Presse une touche pour continuer...');
    If ReadKey=#27Then Exit;
    WriteLn;
    P:=0;
   End;
  End;
 End
  Else
 Begin
  TotalNumFiles:=0;
  TotalSize:=0;
  If Not((Brief)in(Option))Then Begin
   Inc(P,2);
   If(Pipe)Then Begin
    WriteLn(PipeFile,'Le volume de l''unite '+CurrDrive+' est '+CurrLabel);
    WriteLn(PipeFile);
   End
    Else
   Begin
    WriteLn('Le volume de l''unite '+CurrDrive+' est '+CurrLabel);
    WriteLn;
   End;
  End;
  While DOSError=0 do Begin
   If(Pipe)Then Write(PipeFile,PadRight(Info.Name,13))
           Else Write(PadRight(Info.Name,13));
   If Info.Attr and Directory=Directory Then Begin
    If(Pipe)Then Write(PipeFile,PadRight('<DIR>',15))
            Else Write(PadRight('<DIR>',15));
   End
    Else
   Begin
    If(Pipe)Then Write(PipeFile,Info.Size:15)
            Else Write(Info.Size:15);
   End;
   UnpackTime(Info.Time,T);
   If(Pipe)Then Begin
    WriteLn(PipeFile,' ',T.Year:4,'-',PadZeroLeft(T.Month,2),'-',
            PadZeroLeft(T.Day,2),' ',T.Hour:2,':',PadZeroLeft(T.Min,2));
   End
    Else
   Begin
    WriteLn(' ',T.Year:4,'-',PadZeroLeft(T.Month,2),'-',
            PadZeroLeft(T.Day,2),' ',T.Hour:2,':',PadZeroLeft(T.Min,2));
   End;
   Inc(TotalNumFiles);
   Inc(TotalSize,Info.Size);
   FindNext(Info);
   If(Pause)in(Option)Then Begin
    Inc(P);
    If P=Hi(WindMax)Then Begin
     Write('Presse une touche pour continuer...');
     If ReadKey=#27Then Exit;
     WriteLn;
     P:=0;
    End;
   End;
  End;
  If Not((Brief)in(Option))Then Begin
   If(Pipe)Then Begin
    WriteLn(PipeFile,' Les ',TotalNumFiles,' fichier(s) utilisent ',TotalSize,' octet(s)');
    WriteLn(PipeFile,DiskFree(Byte(CurrDrive)-64):10,' octet(s) de libre');
   End
    Else
   Begin
    WriteLn(' Les ',TotalNumFiles,' fichier(s) utilisent ',TotalSize,' octet(s)');
    WriteLn(DiskFree(Byte(CurrDrive)-64):10,' octet(s) de libre');
   End;
  End;
 End;
End;


Procedure EchoCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display a message, enable or disable batch file or command-line');
    WriteLn(' ':10,'echoing, or display the echo status.');
    WriteLn;
    WriteLn('Format:   ECHO [ON | OFF | message]');
   End;
   Else Begin
    WriteLn('ECHO   Cette commande permet d''activer ou desactiver le prompt de commande ',
            'ou d''afficher un message sur le console du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('ECHO [/?] message');
    WriteLn('ECHO [OFF|ON]');
    WriteLn;
    WriteLn('       /?  Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn('  message  Ce parametre permet d''afficher un message');
    WriteLn('      OFF  Ce parametre permet de desactiver le prompt.');
    WriteLn('       ON  Ce parametre permet d''activer le prompt.');
   End;
  End;
 End
  Else
 If ParamList='.'Then WriteLn Else
 If StrToUpper(ParamList)='OFF'Then Echo:=False Else
 If StrToUpper(ParamList)='ON'Then Echo:=True
                              Else WriteLn(ParamList);
End;

Procedure EraseCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Erase one file');
     WriteLn;
     WriteLn('Format:   ERASE [/?] file');
     Exit;
    End;
    Else Begin
     WriteLn('ERASE   Cette commande permet d''effectuer la suppression de fichier sur un unitÇ de disque.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('ERASE [/?] fichier');
     WriteLn;
     WriteLn('      /?    Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('  fichier   Ce parametre permet d''indiquer le nom du fichier a supprimer.');
     Exit;
    End;
   End;
  End;
  {$I-}Assign(F,CurrParam);
  Erase(F);
  {$I+}
  Err:=IoResult;
  If Err=0Then WriteLn('1 fichier de supprime')
          Else WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Function ExitCommand:Boolean;
Var
 FirstParam:String;
 N,Err:Integer;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Return from CMD.');
    WriteLn;
    WriteLn('Format:   EXIT [value]');
   End;
   Else Begin
    WriteLn('EXIT  Cette commande permet de quitter l''interpreteur de commande.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('EXIT [/?] [CodeSortie]');
    WriteLn;
    WriteLn(' CodeSortie   Ce parametre permet d''indiquer le code de sortie a ',
                           'retourner a l''application parent');
    WriteLn('        /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
  ExitCommand:=False;
 End
  Else
 If Length(FirstParam)>0Then Begin
  Val(FirstParam,N,Err);
  Halt(N);
  ExitCommand:=True;
 End
  Else
 ExitCommand:=True;
End;

Procedure ForCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure IfCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure LoadHighCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure MkDirCommand;Var
 P:Byte;
 Err:Word;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Create a subdirectory.');
     WriteLn;
     WriteLn('MKDIR [/?] path');
    End;
    Else Begin
     WriteLn('MKDIR   Cette commande permet de creer un repertoire.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('MKDIR [/?] nomrepertoire');
     WriteLn;
     WriteLn('  nomrepertoire   Ce parametre permet d''indiquer le nom du repertoire');
     WriteLn('            /?    Ce parametre permet d''afficher l''aide sur cette commande');
    End;
   End;
   Exit;
  End;
  {$I-}MkDir(CurrParam);{$I+}
  Err:=IoResult;
  If Err<>0Then WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure PathCommand;Begin
 WriteLn(GetEnv('PATH'));
End;

Procedure PauseCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Suspend batch file or alias extension.');
    WriteLn;
    WriteLn('PAUSE [text]');
   End;
   Else Begin
    WriteLn('PAUSE   Cette commande permet d''afficher un message de pause et une ',
            'attente d''une action utilisateur pour poursuivre.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('PAUSE [/?] [texte]');
    WriteLn;
    WriteLn('   /?    Ce paramätre permet d''afficher l''aide sur cette commande');
    WriteLn(' texte   Ce paramätre permet d''indiquer le message de remplacement.');
   End;
  End;
 End
  Else
 If FirstParam<>''Then Begin
  WriteLn(ParamList);
  ReadKey;
 End
  Else
 Begin
  WriteLn('Presse une touche pour continuer...');
  ReadKey;
 End;
End;

Procedure PromptCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure RmDirCommand;Var
 P:Byte;
 Err:Word;
 CurrParam:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Remove one or more subdirectories.');
     WriteLn;
     WriteLn('Format:   RMDIR path');
    End;
    Else Begin
     WriteLn('RMDIR   Cette commande permet de supprimer un repertoire vide.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('RMDIR [/?] nomrepertoire');
     WriteLn;
     WriteLn('  /?           Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('nomrepertoire  Ce parametre permet d''indiquer le nom du repertoire');
    End;
   End;
   Exit;
  End;
  {$I-}RmDir(CurrParam);{$I+}
  Err:=IoResult;
  If Err<>0Then WriteLn(GetErrorMessage(Err));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure RemCommand;
Var
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  WriteLn('REM   Cette commande permet d''indiquer une remarque.');
  WriteLn;
  WriteLn('Syntaxe:');
  WriteLn;
  WriteLn('REM [/?] commentaires');
  WriteLn;
  WriteLn('  /?           Ce parametre permet d''afficher l''aide sur cette commande');
  WriteLn('commentaires   Ce parametre permet d''indiquer une remarque');
 End;
End;

Procedure RenameCommand;
Var
 P:Byte;
 Err:Word;
 F:File;
 CurrParam,Source,Target:String;
Begin
 P:=0;
 Source:='';
 Target:='';
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    WriteLn('Paramätre requis');
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Rename files.');
     WriteLn;
     WriteLn('Format:   REN old_name new_name');
    End;
    Else Begin
     WriteLn('RENAME   Cette commande permet de renommer un fichier.');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('RENAME [/?] anciennom nouveaunom');
     WriteLn;
     WriteLn(' /?         Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('anciennom   Ce parametre permet d''indiquer l''ancien nom');
     WriteLn('nouveaunom  Ce parametre permet d''indiquer le nouveau nom');
    End;
   End;
   Exit;
  End
   Else
  If CurrParam<>''Then
  Begin
   If Source=''Then Source:=CurrParam
               Else Target:=CurrParam;
  End;
  If P>9Then Break;
 Until CurrParam='';
 If(Source='')or(Target='')Then Begin
  WriteLn('La source et la destination sont requises');
 End
  Else
 Begin
  { le nouveau nom est dans le dossier de la source (comme REN d'OS/2) }
  If(Pos('\',Target)=0)and(Pos(':',Target)=0)Then Begin
   P:=Length(Source);
   While(P>0)and(Source[P]<>'\')and(Source[P]<>':')do Dec(P);
   Target:=Copy(Source,1,P)+Target;
  End;
  {$I-}Assign(F,Source);
  Rename(F,Target);
  {$I+}
  Err:=IoResult;
  If Err=0Then WriteLn('1 fichier de renomme')
          Else WriteLn(GetErrorMessage(Err));
 End;
End;

Procedure SetCommand;
Var
 Pause:Boolean;
 I,P:Integer;
 FirstParam:String;
Begin
 Pause:=False;
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display, create, modify, or delete environment variables.');
    WriteLn;
    WriteLn('Format:   SET [/?] [/P]');
   End;
   Else Begin
    WriteLn('SET   Cette commande permet de fixer ou demander le contenu des ',
            'variables d''environnement du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('SET [/?] [/P]');
    WriteLn;
    WriteLn(' /?   Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' /P   Ce parametre permet d''effectuer une pause entre chaque page');
   End;
  End;
  Exit;
 End
  Else
 If(FirstParam='/P')or(FirstParam='/p')Then Pause:=True;
 P:=0;
 For I:=0to EnvCount do Begin
  WriteLn(EnvStr(I));
  If(Pause)Then Begin
   Inc(P);
   If P=Hi(WindMax)Then Begin
    Write('Presse une touche pour continuer...');
    ReadKey;
    WriteLn;
    P:=0;
   End;
  End;
 End;
End;

Procedure ShiftCommand;Begin
 WriteLn('Cette commande n''est pas mise en oeuvre');
End;

Procedure TimeCommand;
Var
 FirstParam:String;
 Hour,Minute,Second,CentSec:Word;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display or set the current system time.');
    WriteLn;
    WriteLn('Format:   TIME [/?]');
   End;
   Else Begin
    WriteLn('TIME   Cette commande permet de fixer ou de demander l''heure du systeme d''exploitation');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('TIME [/?]');
    WriteLn;
    WriteLn('  /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  GetTime(Hour,Minute,Second,CentSec);
  WriteLn('L''heure actuelle est ',Hour:2,':',PadZeroLeft(Minute,2),':',PadZeroLeft(Second,2),',',CentSec);
 End;
End;

Procedure TrueNameCommand;
Var
 P:Byte;
 CurrParam:String;
 CurrDirectory:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If CurrParam=''Then Begin
   If P=1Then Begin
    GetDir(0,CurrDirectory);
    WriteLn(CurrDirectory);
   End;
   Break;
  End
   Else
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Find the full, true path and file name for a file.');
     WriteLn;
     WriteLn('Format:   TRUENAME file');
    End;
    Else Begin
     WriteLn('TRUENAME   Cette commande permet d''afficher le nom complet d''un unite, repertoire ou d''un nom de fichier');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('TRUENAME [/?] [chemin]');
     WriteLn;
     WriteLn(' /?     Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('chemin  Ce parametre permet d''indiquer le nom du chemin a analyser');
    End;
   End;
   Exit;
  End;
  WriteLn(FExpand(CurrParam));
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure TypeCommand;
Var
 P:Byte;
 Err:Word;
 Handle:Text;
 CurrParam,CurrLine:String;
Begin
 P:=0;
 Repeat
  Inc(P);
  CurrParam:=ExtractParam(P);
  If(Length(CurrParam)=0)and(P=1)Then Begin
   WriteLn('La syntaxe est incorrecte');
   Exit;
  End;
  If CurrParam='/?'Then Begin
   Case Language of
    _English:Begin
     WriteLn('Purpose:  Display the contents of the specified file(s).');
     WriteLn;
     WriteLn('TYPE [/?] [file]');
     Exit;
    End;
    Else Begin
     WriteLn('TYPE   Cette commande permet d''afficher le contenu d''un fichier');
     WriteLn;
     WriteLn('Syntaxe:');
     WriteLn;
     WriteLn('TYPE [/?] [fichier]');
     WriteLn;
     WriteLn('  /?     Ce parametre permet d''afficher l''aide sur cette commande');
     WriteLn('fichier  Ce parametre permet d''indiquer le nom du fichier a afficher');
     Exit;
    End;
   End;
  End;
  If CurrParam<>''Then Begin
   Assign(Handle,CurrParam);
   {$I-}Reset(Handle);{$I+}
   Err:=IOResult;
   If Err<>0Then Begin
    WriteLn('Nom du fichier : "',CurrParam,'"');
    WriteLn(GetErrorMessage(Err));
    Exit;
   End;
   While NOT EOF(Handle)do Begin
    ReadLn(Handle,CurrLine);
    If(Pipe)Then WriteLn(PipeFile,CurrLine)
            Else WriteLn(CurrLine);
   End;
   Close(Handle);
  End;
  If P>9Then Break;
 Until CurrParam='';
End;

Procedure VerCommand;
Var
 Ver:Word;
 FirstParam:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display the current command processor and operating system');
    WriteLn(' ':10,'versions.');
    WriteLn;
    WriteLn('Format:   VER [/?]');
   End;
   Else Begin
    WriteLn('VER   Cette commande permet de demander la version du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VER [/?]');
    WriteLn;
    WriteLn(' /?    Ce parametre permet d''afficher l''aide sur cette commande');
   End;
  End;
 End
  Else
 Begin
  Ver:=DosVersion;
  WriteLn('DOS version ',Lo(Ver),'.',Hi(Ver));
 End;
End;

Procedure VerifyCommand;Var
 FirstParam:String;
 X:Boolean;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Enable or disable disk write verification or display the');
    WriteLn(' ':10,'verification state.');
    WriteLn;
    WriteLn('Format:   VERIFY [ON | OFF]');
   End;
   Else Begin
    WriteLn('VERIFY   Cette commande permet de fixer ou de demander l''etat du ',
            'drapeau de verification de lecture de secteur d''unite d''allocation du systeme d''exploitation.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VERIFY [/?] [OFF|ON]');
    WriteLn;
    WriteLn('  /?    Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' OFF    Ce parametre permet d''activer la verification');
    WriteLn(' ON     Ce parametre permet de desactiver la verification');
   End;
  End;
 End
  Else
 If StrToUpper(ParamList)='OFF'Then SetVerify(False) Else
 If StrToUpper(ParamList)='ON'Then SetVerify(True)
  Else
 Begin
  GetVerify(X);
  Write('VERIFY = ');
  If(X)Then WriteLn('on')
       Else WriteLn('off');
 End;
End;

Procedure VolCommand;
Var
 FirstParam,Volume:String;
Begin
 FirstParam:=ExtractParam(1);
 If FirstParam='/?'Then Begin
  Case Language of
   _English:Begin
    WriteLn('Purpose:  Display disk volume label(s).');
    WriteLn;
    WriteLn('Format:   VOL [d:] ...');
   End;
   Else Begin
    WriteLn('VOL   Cette commande permet d''afficher le nom du volume d''une unite de disque.');
    WriteLn;
    WriteLn('Syntaxe:');
    WriteLn;
    WriteLn('VOL [/?] [unite:]');
    WriteLn;
    WriteLn(' /?      Ce parametre permet d''afficher l''aide sur cette commande');
    WriteLn(' unite:  Ce paramtre permet d''indiquer la lettre d''unite de disque');
   End;
  End;
 End
  Else
 If(Length(FirstParam)=2) and (FirstParam[2]=':')Then Begin
  If FirstParam[2]=':'Then Begin
   Write('Le volume de l''unite ',UpCase(FirstParam[1]));
   Volume:=GetDiskLabel(Byte(UpCase(FirstParam[1]))-64);
   If Length(Volume)=0Then WriteLn(' n''a pas d''etiquette')
                      Else WriteLn(Volume);
  End
   Else
  InvalidParam(1);
 End
  Else
 If Length(FirstParam)>0Then Begin
  InvalidParam(1);
 End
  Else
 Begin
   Write('Le volume de l''unite ',GetCurrentDisk);
   Volume:=GetDiskLabel(0);
   If Length(Volume)=0Then WriteLn(' n''a pas d''etiquette')
                      Else WriteLn(Volume);
 End;
End;

Procedure HelpCommand;Begin
 If ParamList<>''Then Begin
  For J:=Low(CommandList) to High(CommandList) do Begin
   If StrToUpper(ParamList)=CommandList[J]Then Begin
    CurrCommand:=ParamList;
    ParamList:='/?';
    Case(J)of
     0:BreakCommand;
     1:CallCommand;
     2:ChDirCommand;
     3:CHCPCommand;
     4:ChDirCommand;
     5:CLSCommand;
     6:CopyCommand;
     7:CTTYCommand;
     8:DeleteCommand;
     9:DeleteCommand;
     10:DirCommand;
     11:EchoCommand;
     12:EraseCommand;
     13:EraseCommand;
     14:Terminated:=ExitCommand;
     15:ForCommand;
     16:HelpCommand;
     17:IfCommand;
     18:LoadHighCommand;
     19:MkDirCommand;
     20:MkDirCommand;
     21:PathCommand;
     22:PauseCommand;
     23:PromptCommand;
     24:RmDirCommand;
     25:RemCommand;
     26:RenameCommand;
     27:RenameCommand;
     28:RmDirCommand;
     29:SetCommand;
     30:ShiftCommand;
     31:TimeCommand;
     32:TrueNameCommand;
     33:TypeCommand;
     34:VerCommand;
     35:VerifyCommand;
     36:VolCommand;
     37:DateCommand;
    End;
    Exit;
   End;
  End;
 End;
 WriteLn('BREAK     Cette commande permet de fixer ou de demander l''etat du Ctrl+Break.');
 WriteLn('CALL      Cette commande permet d''appeler une sous-routine');
 WriteLn('CD        Cette commande permet de fixer ou de demander le repertoire courant.');
 WriteLn('CHCP      Cette commande permet de changer le page de code');
 WriteLn('CHDIR     Cette commande permet de fixer ou de demander le repertoire courant.');
 WriteLn('CLS       Cette commande permet d''effacer l''ecran.');
 WriteLn('COPY      Cette commande permet d''effacer la copie de fichier vers un autre ',
                  'emplacement.');
 WriteLn('CTTY      Cette commande permet de changer un peripherique du prompt ',
                  'de commande du systäme d''exploitation.');
 WriteLn('DATE      Cette commande permet de fixer ou de demander la date du systeme d''exploitation');
 WriteLn('DEL       Cette commande permet d''effectuer la suppression de fichier sur un ',
                  'unite de disque.');
 WriteLn('DELETE    Cette commande permet d''effectuer la suppression de fichier sur un ',
                  'unite de disque.');
 WriteLn('DIR       Cette commande permet d''afficher le contenu d''un repertoire dans ',
                 'l''unite de disque.');
 WriteLn('ECHO      Cette commande permet d''activer ou desactiver le prompt de commande ',
                 'ou d''afficher un message sur le console du systeme d''exploitation.');
 WriteLn('ERA       Cette commande permet d''effectuer la suppression de fichier sur un unite de disque.');
 WriteLn('ERASE     Cette commande permet d''effectuer la suppression de fichier sur un unite de disque.');
 WriteLn('EXIT      Cette commande permet de quitter l''interpreteur de commande.');
 WriteLn('FOR       Cette commande permet d''effectuer le traitement d''un groupe de ',
                  'fichier a une commande.');
 WriteLn('HELP      Cette commande permet d''afficher la liste des commandes');
 WriteLn('IF        Cette commande permet d''effectuer une commande conditionnelle.');
 WriteLn('LOADHIGH  Cette commande permet d''effectuer le chargement d''un programme dans la mÇmoire ',
                    'supÇrieur (entre le 640 Ko et 1 Mo).');
 WriteLn('MD        Cette commande permet de creer un repertoire.');
 WriteLn('MKDIR     Cette commande permet de creer un repertoire.');
 WriteLn('PATH      Cette commande permet de fixer ou de demander les chemins de recherche par dÇfaut pour ',
                    'trouver les exÇcutables dans le systäme d''exploitation.');
 WriteLn('PAUSE     Cette commande permet d''afficher un message de pause et une ',
                  'attente d''une action utilisateur pour poursuivre.');
 WriteLn('PROMPT    Cette commande permet de fixer ou de demander le prompt affichÇ par l''interprÇteur ',
                    'de commande du systäme d''exploitation.');
 WriteLn('RD        Cette commande permet de supprimer un repertoire vide.');
 WriteLn('REM       Cette commande permet d''indiquer une remarque.');
 WriteLn('REN       Cette commande permet de renommer un fichier.');
 WriteLn('RENAME    Cette commande permet de renommer un fichier.');
 WriteLn('RMDIR     Cette commande permet de supprimer un repertoire vide.');
 WriteLn('SET       Cette commande permet de fixer ou demander le contenu des ',
          'variables d''environnement du systeme d''exploitation');
 WriteLn('SHIFT     Cette commande permet de changer la position d''un paramätre ',
                    'de fichier de traitement par lots (Batch).');
 WriteLn('TIME      Cette commande permet de fixer ou l''heure du systeme ',
                 'd''exploitation');
 WriteLn('TRUENAME  Cette commande permet d''afficher le nom complet d''un unite, repertoire ou d''un nom de fichier');
 WriteLn('TYPE      Cette commande permet d''afficher le contenu d''un fichier');
 WriteLn('VER       Cette commande permet de demander la version du systeme d''exploitation.');
 WriteLn('VERIFY    Cette commande permet de fixer ou de demander l''etat du ',
                    'drapeau de verification de lecture de secteur d''unite ',
                    'd''allocation du systeme d''exploitation.');
 WriteLn('VOL       Cette commande permet d''afficher le nom du volume d''une unite de disque.');
End;

Procedure UnknownCommand;
Var
 Err:Word;
Begin
 Exec(CurrCommand,ParamList);
 Err:=DosError;
 {$IFDEF OS2PC}
  TextModeBack;
 {$ENDIF}
  { les messages qui suivent vont a la console }
 If(RedirOn)and(RedirLevel=InCmd)Then StopRedir;
 Case Err of
  0:;
  2:WriteLn('Commande ou nom de fichier non reconnu');
  Else Write(GetErrorMessage(Err));
 End;
 WriteLn;
End;

{ Fichier de commandes : NOM.CMD (OS/2) ou NOM.BAT, ou le nom donne avec
  son extension ; '' sinon }
Function BatchName(S:String):String;
Var
 U:String;
Begin
 BatchName:='';
 U:=StrToUpper(S);
 If((Copy(U,Length(U)-3,4)='.CMD')or(Copy(U,Length(U)-3,4)='.BAT'))and FileExist(S)Then BatchName:=S Else
 If FileExist(S+'.CMD')Then BatchName:=S+'.CMD' Else
 If FileExist(S+'.BAT')Then BatchName:=S+'.BAT';
End;

Procedure RunCommand;
Label
 Restart;
Var
 LastEcho:Boolean;
 FileBat:Text;
 OY:Byte;
 Error:Word;
 PipeS:String;
 WasRedir:Boolean;
Begin
 WasRedir:=RedirOn;
  { Change d'unit, de disque A:, B:, C:, D:,... }
 If(Length(CmdStr)=2)and(CmdStr[2]=':')and(CmdStr[1]in['A'..'Z','a'..'z'])Then Begin
  {$I-}GetDir(Ord(UpCase(CmdStr[1]))-64,PipeS);
  If PipeS<>''Then ChDir(PipeS)
              Else ChDir(CmdStr+'\');{$I+}
  Error:=IoResult;
  If Error<>0Then WriteLn(GetErrorMessage(Error));
  Exit;
 End;
  { Recherche une commande interne }
Restart:
 ExtractCommand;
 CommandFound:=False;
 For J:=Low(CommandList) to High(CommandList) do Begin
  If(PipeToCommand)and(StrToUpper(CurrCommand)='MORE')Then Begin
   Assign(PipeFile,'COMMAND.TMP');
   {$I-}Reset(PipeFile);{$I+}
   If IoResult<>0Then Begin
    PipeToCommand:=False;
    Exit;
   End;
   OY:=1;
   While Not EOF(PipeFile)do Begin
    ReadLn(PipeFile,PipeS);
    WriteLn(PipeS);
    Inc(OY);
    If OY=25 Then Begin
     Write('Presse ESC pour quitter ou une autre touche pour continuer...');
     If ReadKey=#27 Then Begin
      WriteLn;
      Break;
     End;
     OY:=1;
    End;
   End;
   Close(PipeFile);
   Pipe:=False;
   PipeToCommand:=False;
   CommandFound:=True;
   WriteLn;
   Exit;
  End
   Else
  If CurrCommand=CommandList[J]Then Begin
   Case(J)of
    0:BreakCommand;
    1:CallCommand;
    2:ChDirCommand;
    3:CHCPCommand;
    4:ChDirCommand;
    5:CLSCommand;
    6:CopyCommand;
    7:CTTYCommand;
    8:DeleteCommand;
    9:DeleteCommand;
    10:DirCommand;
    11:EchoCommand;
    12:EraseCommand;
    13:EraseCommand;
    14:Terminated:=ExitCommand;
    15:ForCommand;
    16:HelpCommand;
    17:IfCommand;
    18:LoadHighCommand;
    19:MkDirCommand;
    20:MkDirCommand;
    21:PathCommand;
    22:PauseCommand;
    23:PromptCommand;
    24:RmDirCommand;
    25:RemCommand;
    26:RenameCommand;
    27:RenameCommand;
    28:RmDirCommand;
    29:SetCommand;
    30:ShiftCommand;
    31:TimeCommand;
    32:TrueNameCommand;
    33:TypeCommand;
    34:VerCommand;
    35:VerifyCommand;
    36:VolCommand;
    37:DateCommand;
   End;
   If J<=High(CommandList)Then Begin
    CommandFound:=True;
    Break;
   End;
  End;
 End;
  { un programme externe ecrit lui aussi dans la redirection (heritee) }
 If Not(CommandFound)and(PipeToCommand)Then Begin
  UnknownCommand;
  CommandFound:=True;
 End;
 If(PipeToCommand)Then Begin
  If Not(WasRedir)Then StopRedir;
  CmdStr:=PipeCommand;
  PipeCommand:='';
  If CmdStr=''Then Begin
   PipeToCommand:=False;
   Exit;
  End;
  Goto Restart;
 End;
 If(CommandFound)Then Begin
  If Not(WasRedir)Then StopRedir;
  WriteLn;
 End;
 If Not(CommandFound)Then Begin
  If CmdStr='?'Then Begin
   For I:=Low(CommandList) to High(CommandList) do Write(PadRight(CommandList[I],10));
   WriteLn;
   WriteLn;
  End
   Else
  If BatchName(CmdStr)<>''Then Begin
   Inc(InCmd);
   If InCmd>20Then Begin
    WriteLn('Limite de 20 fichiers de traitements par lots maximum.');
    Exit;
   End;
   LastEcho:=Echo;
   Assign(FileBat,BatchName(CmdStr));
   {$I-}Reset(FileBat);{$I+}
   If IOResult=0Then Begin
    While Not EOF(FileBat)do Begin
     ReadLn(FileBat,CmdStr);
     If(Echo)Then WriteLn(CmdStr);
     RunCommand;
    End;
   End
    Else
   WriteLn('Probleme de lecture du fichier de traitement par lot');
   Close(FileBat);
   Echo:=LastEcho;
   Dec(InCmd);
  End
   Else
  UnknownCommand;
  If Not(WasRedir)Then StopRedir;
 End;
End;

BEGIN
 {$IFDEF FPC}
  {$IFDEF WINDOWS}
   {$IFNDEF OS2PC}
    SetUseACP(False);
   {$ENDIF}
  {$ENDIF}
 {$ENDIF}
 Language:=_French;
 TmpLanguage:=GetEnv('LANGUAGE');
 If TmpLanguage<>''Then Begin
  If TmpLanguage[1]='"'Then TmpLanguage:=Copy(TmpLanguage,2,255);
  If StrToUpper(Copy(TmpLanguage,1,2))='EN'Then Language:=_English Else
  If StrToUpper(Copy(TmpLanguage,1,2))='GR'Then Language:=_Germany Else
  If StrToUpper(Copy(TmpLanguage,1,2))='IT'Then Language:=_Italian Else
  If(StrToUpper(Copy(TmpLanguage,1,2))='SP')or(StrToUpper(Copy(TmpLanguage,1,2))='ES')Then Language:=_Spain;
 End;
 Echo:=True;Pipe:=False;PipeToCommand:=False;RedirOn:=False;
 InCmd:=0;
 If(ParamStr(1)='/?')or(ParamStr(1)='--help')or(ParamStr(1)='-h')Then Begin
  Case Language of
   _English:Begin
    WriteLn('CMD : Start a new copy of the DOS Command Interpreter.');
    WriteLn;
    WriteLn('Syntax :  CMD [/C command]');
   End;
   Else Begin
    WriteLn('CMD : Cette commande permet de lancer l''interpreteur de commande.');
    WriteLn;
    WriteLn('Syntaxe : CMD [/C commande]');
   End;
  End;
 End
  Else
 If ParamCount>1Then Begin
  Option:=optNone;
  For I:=1 to ParamCount do Begin
   If(Option=optCommand)Then Begin
    { CMD /C commande parametres... : tout ce qui suit /C est la commande }
    CmdStr:=ParamStr(I);
    For J:=I+1 to ParamCount do CmdStr:=CmdStr+' '+ParamStr(J);
    RunCommand;
    Option:=optNone;
    Break;
   End
    Else
   If StrToUpper(ParamStr(I))='/C'Then Option:=optCommand
    Else
   Begin
    WriteLn('Parametre non reconnu : ',ParamStr(I));
   End;
  End;
 End
  Else
 Begin
  Terminated:=False;
  HomeMessage;
  Repeat
   ShowPrompt;
   ReadLn(CmdStr);
   RunCommand;
  Until Terminated;
 End;
END.