{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2021
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2, Turbo Pascal 7, Free Pascal 3.2)
  @description: WC - compte les lignes, les mots et les octets.
  Porte du depot corail (https://www.gladir.com/corail) pour OS2-Zero :
  compile par OS2PC comme les autres commandes de CMD.EXE.
}

{ WC [-l] [-w] [-c] [-m] [-L] [fichier...]

  Comme la commande wc d'Unix : sans option, WC affiche pour chaque
  fichier le nombre de lignes, de mots et d'octets, puis le nom ; avec
  plusieurs fichiers (ou des jokers, ex. WC *.PAS), une ligne "total"
  suit. Les options choisissent les colonnes, toujours dans l'ordre
  lignes, mots, caracteres, octets, plus longue ligne :
    -l, --lines            lignes (nombre de sauts de ligne LF)
    -w, --words            mots (suites de caracteres separees par des
                           espaces, tabulations ou fins de ligne)
    -c, --bytes, --byte    octets (taille exacte du fichier)
    -m, -C, --chars        caracteres (sans les CR des fins de ligne
                           CR LF de DOS et d'OS/2)
    -L, --max-line-length  longueur de la plus longue ligne
  Les options s'ecrivent aussi avec / (/L, /W...). Sans fichier, WC lit
  l'entree standard (ex. DIR | WC -l).

  Changements par rapport a la version de corail : comptage par defaut
  des trois valeurs (la version d'origine affichait "Compteur indefini"),
  plusieurs colonnes a la fois, total de plusieurs fichiers, fichiers
  d'un autre repertoire (le chemin du joker est garde : la version
  d'origine n'ouvrait que le nom trouve, dans le repertoire courant),
  octets exacts (le fichier est lu par blocs de 16 Ko au lieu de compter
  la longueur des lignes plus 2), mots separes par tout blanc et lignes
  de plus de 255 caracteres comptees juste. Code de sortie : 0, ou 1 si
  un fichier est introuvable. }

Program WC(Input,Output);

{$R-,S-,I-}

Uses DOS;

Const
 BufSize=16384;  { un compte de 32768 ne tient pas dans un Integer de 16 bits }

Type
 TCount=Record
  Lines,Words,Chars,Bytes,MaxLen:LongInt;
 End;

Var
 Info:SearchRec;
 ShowL,ShowW,ShowC,ShowM,ShowMax:Boolean;
 Buf:Array[0..BufSize-1]of Byte;
 Total,Cur:TCount;
 InWord:Boolean;
 LineLen:LongInt;
 NFiles,NPat,I,Code:Integer;
 Pats:Array[1..64]of String;
 S,Dir:String;

Procedure Clear(Var C:TCount);
Begin
 C.Lines:=0; C.Words:=0; C.Chars:=0; C.Bytes:=0; C.MaxLen:=0;
End;

{ Un octet de plus dans le compte courant }
Procedure CountByte(B:Byte);
Begin
 Inc(Cur.Bytes);
 If B<>13 Then Inc(Cur.Chars);
 If B=10 Then Begin
  Inc(Cur.Lines);
  If LineLen>Cur.MaxLen Then Cur.MaxLen:=LineLen;
  LineLen:=0;
 End
  Else
 If B<>13 Then Begin
  If B=9 Then LineLen:=(LineLen+8) and Not 7
         Else Inc(LineLen);
 End;
 If(B=32)or(B=9)or(B=10)or(B=13)or(B=12)or(B=11)Then InWord:=False Else
 If Not InWord Then Begin
  InWord:=True;
  Inc(Cur.Words);
 End;
End;

Procedure StartCount;
Begin
 Clear(Cur);
 InWord:=False;
 LineLen:=0;
End;

Procedure EndCount;
Begin
 If LineLen>Cur.MaxLen Then Cur.MaxLen:=LineLen;
End;

Function Num(V:LongInt):String;
Var
 T:String;
Begin
 Str(V:7,T);
 Num:=T;
End;

Procedure Show(Const C:TCount;Const Name:String);
Var
 T:String;
Begin
 T:='';
 If ShowL Then T:=T+Num(C.Lines)+' ';
 If ShowW Then T:=T+Num(C.Words)+' ';
 If ShowM Then T:=T+Num(C.Chars)+' ';
 If ShowC Then T:=T+Num(C.Bytes)+' ';
 If ShowMax Then T:=T+Num(C.MaxLen)+' ';
 WriteLn(T,Name);
End;

Procedure AddTotal;
Begin
 Inc(Total.Lines,Cur.Lines);
 Inc(Total.Words,Cur.Words);
 Inc(Total.Chars,Cur.Chars);
 Inc(Total.Bytes,Cur.Bytes);
 If Cur.MaxLen>Total.MaxLen Then Total.MaxLen:=Cur.MaxLen;
End;

{ Fichier lu par blocs de 16 Ko }
Function CountFile(Const Name:String):Boolean;
Var
 F:File;
 N,K:Word;
Begin
 CountFile:=False;
 Assign(F,Name);
 FileMode:=0;
 Reset(F,1);
 If IOResult<>0 Then Exit;
 StartCount;
 Repeat
  BlockRead(F,Buf,BufSize,N);
  If IOResult<>0 Then N:=0;
  For K:=1 to N do CountByte(Buf[K-1]);
 Until N<BufSize;
 Close(F);
 EndCount;
 CountFile:=True;
End;

{$IFDEF OS2PC}
Function DosRead(H,PBuf,N,PActual:LongInt):LongInt; External 'DOSCALLS';
{$ENDIF}

{ Entree standard (ex. DIR | WC -l) }
Procedure CountInput;
{$IFDEF OS2PC}
Var
 Got,K:LongInt;
 Fin:Boolean;
Begin
 { sous OS2-Zero, l'entree standard (handle 0) se lit par DosRead : un
   tube de CMD.EXE rend une ligne par lecture, 0 octet a la fin ; au
   clavier, Ctrl+Z termine }
 StartCount;
 Fin:=False;
 Repeat
  Got:=0;
  If DosRead(0,LongInt(@Buf),BufSize,LongInt(@Got))<>0 Then Got:=0;
  If Got<=0 Then Fin:=True;
  K:=0;
  While (K<Got)And Not Fin do Begin
   If Buf[K]=26 Then Fin:=True
                Else CountByte(Buf[K]);
   Inc(K);
  End;
 Until Fin;
 EndCount;
End;
{$ELSE}
Var
 C:Char;
Begin
 StartCount;
 While Not EOF(Input) do Begin
  Read(Input,C);
  If C=#26 Then Break;
  CountByte(Ord(C));
 End;
 EndCount;
End;
{$ENDIF}

Function DirOf(Const P:String):String;
Var
 K:Integer;
Begin
 K:=Length(P);
 While(K>0)and(P[K]<>'\')and(P[K]<>'/')and(P[K]<>':')do Dec(K);
 DirOf:=Copy(P,1,K);
End;

Function Upper(S:String):String;
Var
 K:Integer;
Begin
 For K:=1 to Length(S)do S[K]:=UpCase(S[K]);
 Upper:=S;
End;

Procedure Help;
Begin
 WriteLn('WC : Cette commande permet de compter le nombre de lignes, de mots et d''octets.');
 WriteLn;
 WriteLn('Syntaxe : WC [-l] [-w] [-c] [-m] [-L] [fichier(s)]');
 WriteLn;
 WriteLn(' fichier(s)  Fichiers a compter (jokers * et ? acceptes) ;');
 WriteLn('             sans fichier : l''entree standard (ex. DIR | WC -l)');
 WriteLn(' -l --lines  Ce param'#138'tre permet de compter les lignes');
 WriteLn(' -w --words  Ce param'#138'tre permet de compter les mots');
 WriteLn(' -c --bytes  Ce param'#138'tre permet de compter les octets');
 WriteLn(' -m -C       Ce param'#138'tre permet de compter les caract'#138'res');
 WriteLn('    --chars  (sans les CR des fins de ligne)');
 WriteLn(' -L          Ce param'#138'tre permet d''afficher la plus longue ligne');
 WriteLn;
 WriteLn('Sans option : lignes, mots et octets. Les options s''ecrivent aussi avec /.');
End;

BEGIN
 ShowL:=False; ShowW:=False; ShowC:=False; ShowM:=False; ShowMax:=False;
 NPat:=0;
 For I:=1 to ParamCount do Begin
  S:=ParamStr(I);
  If(S='/?')or(S='--help')or(S='-h')or(S='-?')Then Begin
   Help;
   Halt(0);
  End;
  If(Length(S)=2)and((S[1]='-')or(S[1]='/'))and(S[2]in['l','L','w','W','c','C','m','M'])Then Begin
   Case S[2]of
    'l':ShowL:=True;
    'L':If S[1]='/'Then ShowL:=True Else ShowMax:=True;
    'w','W':ShowW:=True;
    'c':ShowC:=True;
    'C','m','M':ShowM:=True;
   End;
  End
   Else
  If(S='--lines')Then ShowL:=True Else
  If(S='--words')Then ShowW:=True Else
  If(S='--bytes')or(S='--byte')Then ShowC:=True Else
  If(S='--chars')Then ShowM:=True Else
  If(S='--max-line-length')or(Upper(S)='/MAX')Then ShowMax:=True Else
  If NPat<64 Then Begin
   Inc(NPat);
   Pats[NPat]:=S;
  End;
 End;
 If Not(ShowL or ShowW or ShowC or ShowM or ShowMax)Then Begin
  ShowL:=True; ShowW:=True; ShowC:=True;
 End;
 Clear(Total);
 Code:=0;
 If NPat=0 Then Begin
  CountInput;
  Show(Cur,'');
 End
  Else
 Begin
  NFiles:=0;
  For I:=1 to NPat do Begin
   Dir:=DirOf(Pats[I]);
   FindFirst(Pats[I],ReadOnly+Hidden+SysFile+Archive,Info);
   If DOSError<>0 Then Begin
    WriteLn('WC : ',Pats[I],' : fichier introuvable');
    Code:=1;
   End;
   While DOSError=0 do Begin
    If Info.Attr and Directory=0 Then Begin
     If CountFile(Dir+Info.Name)Then Begin
      Show(Cur,Dir+Info.Name);
      AddTotal;
      Inc(NFiles);
     End
      Else
     Begin
      WriteLn('WC : ',Dir+Info.Name,' : lecture impossible');
      Code:=1;
     End;
    End;
    FindNext(Info);
   End;
  End;
  If NFiles>1 Then Show(Total,'total');
 End;
 Halt(Code);
END.
