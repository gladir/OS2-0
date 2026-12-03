{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: AGENTIA - Agent conversationnel d'OS2-Zero : grand modele
  de langage (LLM) au format GGUF execute localement, telechargement des
  modeles depuis Hugging Face.
}

{ AGENTIA - Agent conversationnel (dossier Outils IA)

  Compilation : OS2PC -Q APPS\AGENTIA.PAS AGENTIA.EXE

  Origine : le moteur est celui de LLAMA-CLI.PAS du depot VIE de l'auteur
  (clone Pascal de la commande llama-cli de llama.cpp) : lecture des
  fichiers GGUF, quantifications (Q4_0, Q4_1, Q5_0, Q5_1, Q8_0, K-quants
  Q2_K a Q6_K, IQ4), vocabulaires SPM/BPE/WPM, architectures Llama,
  Qwen2, Phi-3, Gemma..., passe avant (attention a cache KV, RoPE, YaRN,
  SwiGLU, experts), echantillonnage (penalites, DRY, Top-K, Top-P, Min-P,
  XTC, temperature, Mirostat), grammaires GBNF et modeles de conversation
  (chatml, llama3, phi3, gemma...). Il est repris tel quel, apres
  resolution des branches conditionnelles ($IFDEF WINDOWS, UNIX...), sauf :
   - la console (journal, couleurs, lecture des lignes) et la ligne de
     commande sont remplacees par une fenetre de Presentation Manager ;
   - Fatal ne termine plus le programme : il leve une exception rattrapee
     par le fil de calcul (le modele n'est pas charge, la reponse est
     interrompue) ;
   - les appels reseau de Windows (WinInet) sont remplaces par un client
     HTTP/HTTPS sur TCPIP32.DLL et TLS32.DLL (proxy CONNECT, redirections,
     transfert par morceaux) ;
   - les boucles longues (produits matriciels, lecture du fichier GGUF)
     rendent la main au fil des fenetres (EngYield), les allocations sont
     verifiees et le modele peut etre decharge (EngFree).

  Deux fils d'execution :
   - le fil des fenetres (PM) : fenetre principale, menus, boites de
     dialogue ; il n'utilise que des chaines courtes ;
   - le fil de calcul (EngThread) : chargement du modele, lecture de la
     question, generation jeton par jeton, liste et telechargement des
     fichiers de Hugging Face. Il recoit une commande (EngCmd) et renvoie
     l'etat (EngBusy, EngInfo, EngProg) et le texte de la reponse, deja
     converti d'UTF-8 en page de code 850, par l'anneau OutRing.
  Les programmes de PM ne sont pas preemptes : le fil de calcul cede le
  processeur toutes les 20 ms environ, le bureau reste utilisable pendant
  qu'un jeton est calcule.

  Fenetre principale (apparence de Warp 3) :
   - menus Fichier (Nouvelle conversation, Enregistrer la conversation,
     Quitter), Edition (Copier la derniere reponse, Copier toute la
     conversation, Coller dans le message, Effacer le message), Modele
     (Ouvrir un modele, Telecharger depuis Hugging Face, Decharger,
     Informations), Options (Parametres de generation, Invite systeme,
     Date et heure automatiques, Journal du moteur), Aide ;
   - en haut, le modele charge (nom, architecture, taille, contexte) ;
   - la conversation (Vous / Agent), avec le gras (**...**), le code
     (`...`) et les titres (#) du Markdown produit par les modeles, et une
     barre de defilement ;
   - la zone de saisie de plusieurs lignes (Entree envoie, Maj+Entree
     ajoute une ligne, fleche haut rappelle le dernier message) avec les
     boutons Envoyer et Arreter (ou Echap) ;
   - la ligne d'etat : etape en cours, progression (chargement, lecture de
     la question, telechargement), occupation du contexte, vitesse en
     jetons par seconde.

  Telecharger depuis Hugging Face : modeles suggeres (SmolLM2 135M et
  360M, Qwen2.5 0.5B) ou n'importe quel depot utilisateur/modele ; la
  liste des fichiers GGUF vient de l'API (api/models/.../tree/main) avec
  leur taille, le fichier choisi (Q4_K_M propose) est telecharge dans
  C:\MODELES (avec ses parties s'il est fractionne) puis charge. Proxy :
  SET HTTPS_PROXY=hote:port ; depot prive : SET HF_TOKEN=jeton (envoye a
  huggingface.co seulement).

  Les reglages (dernier modele, dossier, parametres, invite systeme) sont
  gardes dans C:\AGENTIA.INI ; le dernier modele est recharge au
  demarrage. AGENTIA fichier.gguf charge ce fichier. }

Program AgentIA;

{$MODE OBJFPC}
{$H+}
{$R-,S-,I-}
{$Q-}

Uses DOS;

Const
 VersionStr   = '1.0 (clone Pascal de llama.cpp llama-cli)';
 BuildNumber  = 1;
 NegInf       = -1.0e30;     { remplace -INFINITY }
 TokenNull    = -1;

 { Types GGUF }
 GT_UINT8=0; GT_INT8=1; GT_UINT16=2; GT_INT16=3; GT_UINT32=4; GT_INT32=5;
 GT_FLOAT32=6; GT_BOOL=7; GT_STRING=8; GT_ARRAY=9; GT_UINT64=10;
 GT_INT64=11; GT_FLOAT64=12;

 { Types de tenseurs GGML }
 TY_F32=0; TY_F16=1; TY_Q4_0=2; TY_Q4_1=3; TY_Q5_0=6; TY_Q5_1=7;
 TY_Q8_0=8; TY_Q8_1=9; TY_Q2_K=10; TY_Q3_K=11; TY_Q4_K=12; TY_Q5_K=13;
 TY_Q6_K=14; TY_Q8_K=15; TY_IQ4_NL=20; TY_IQ4_XS=23; TY_I8=24; TY_I16=25;
 TY_I32=26; TY_I64=27; TY_F64=28; TY_BF16=30;

 { Attributs de jetons }
 TA_UNDEFINED=0; TA_UNKNOWN=1; TA_UNUSED=2; TA_NORMAL=4; TA_CONTROL=8;
 TA_USER_DEFINED=16; TA_BYTE=32;

Type
 PSingleArr = ^TSingleArr;
 TSingleArr = Array[0..0]of Single;
 PIntArr = ^TIntArr;
 TIntArr = Array[0..0]of LongInt;
 PWordArr = ^TWordArr;
 TWordArr = Array[0..0]of Word;
 TStrArray = Array of AnsiString;
 TIntArray = Array of LongInt;
 TSingleArray = Array of Single;
 TByteArray = Array of Byte;
 TBoolArray = Array of Boolean;
 TQuad = Int64;

Var
 F16Tab:Array[0..65535]of Single;
 StartTick:Int64;

{ ------------------------------------------------------------------ }
{ Utilitaires de chaines                                              }
{ ------------------------------------------------------------------ }

Function IStr(N:Int64):AnsiString;
Var
 S:AnsiString;
Begin
 Str(N,S);
 IStr:=S;
End;

Function FStr(X:Double;Dec:Integer):AnsiString;
Var
 S:AnsiString;
Begin
 Str(X:0:Dec,S);
 FStr:=S;
End;

Function FStrW(X:Double;W,Dec:Integer):AnsiString;
Var
 S:AnsiString;
Begin
 Str(X:W:Dec,S);
 FStrW:=S;
End;

Function PadLeft(S:AnsiString;W:Integer):AnsiString;
Begin
 While Length(S)<W do S:=' '+S;
 PadLeft:=S;
End;

Function PadRight(S:AnsiString;W:Integer):AnsiString;
Begin
 While Length(S)<W do S:=S+' ';
 PadRight:=S;
End;

Function LoStr(S:AnsiString):AnsiString;
Var
 I:LongInt;
Begin
 For I:=1 to Length(S)do If S[I]in['A'..'Z']Then S[I]:=Chr(Ord(S[I])+32);
 LoStr:=S;
End;

Function UpStr(S:AnsiString):AnsiString;
Var
 I:LongInt;
Begin
 For I:=1 to Length(S)do If S[I]in['a'..'z']Then S[I]:=Chr(Ord(S[I])-32);
 UpStr:=S;
End;

Function StartsWith(Const S,Prefix:AnsiString):Boolean;
Begin
 StartsWith:=(Length(S)>=Length(Prefix))and(Copy(S,1,Length(Prefix))=Prefix);
End;

Function EndsWith(Const S,Suffix:AnsiString):Boolean;
Begin
 EndsWith:=(Length(S)>=Length(Suffix))and
           (Copy(S,Length(S)-Length(Suffix)+1,Length(Suffix))=Suffix);
End;

Function Contains(Const S,Sub:AnsiString):Boolean;
Begin
 Contains:=(Sub<>'')and(Pos(Sub,S)>0);
End;

Function PosFrom(Const Sub,S:AnsiString;From:LongInt):LongInt;
Var
 I,L,M:LongInt;
 Ch:Char;
Begin
 PosFrom:=0;
 L:=Length(S);M:=Length(Sub);
 If M=0 Then Exit;
 If From<1 Then From:=1;
 Ch:=Sub[1];
 I:=From;
 While I<=L-M+1 do Begin
  If S[I]=Ch Then Begin
   If(M=1)or(CompareByte(S[I],Sub[1],M)=0)Then Begin
    PosFrom:=I;Exit;
   End;
  End;
  Inc(I);
 End;
End;

Function ReplaceAll(Const S,FromS,ToS:AnsiString):AnsiString;
Var
 R:AnsiString;
 P,Q:LongInt;
Begin
 If FromS='' Then Begin ReplaceAll:=S;Exit;End;
 R:='';
 P:=1;
 While True do Begin
  Q:=PosFrom(FromS,S,P);
  If Q=0 Then Begin
   R:=R+Copy(S,P,Length(S)-P+1);
   Break;
  End;
  R:=R+Copy(S,P,Q-P)+ToS;
  P:=Q+Length(FromS);
 End;
 ReplaceAll:=R;
End;

Function IsSpaceCh(C:Char):Boolean;
Begin
 IsSpaceCh:=C in[' ',#9,#10,#11,#12,#13];
End;

Function TrimS(Const S:AnsiString):AnsiString;
Var
 A,B:LongInt;
Begin
 A:=1;B:=Length(S);
 While(A<=B)and IsSpaceCh(S[A])do Inc(A);
 While(B>=A)and IsSpaceCh(S[B])do Dec(B);
 TrimS:=Copy(S,A,B-A+1);
End;

Function RTrimS(Const S:AnsiString):AnsiString;
Var
 B:LongInt;
Begin
 B:=Length(S);
 While(B>=1)and IsSpaceCh(S[B])do Dec(B);
 RTrimS:=Copy(S,1,B);
End;

Function LTrimS(Const S:AnsiString):AnsiString;
Var
 A:LongInt;
Begin
 A:=1;
 While(A<=Length(S))and IsSpaceCh(S[A])do Inc(A);
 LTrimS:=Copy(S,A,Length(S)-A+1);
End;

Procedure AddStr(Var A:TStrArray;Const S:AnsiString);
Var
 N:LongInt;
Begin
 N:=Length(A);
 SetLength(A,N+1);
 A[N]:=S;
End;

Procedure AddInt(Var A:TIntArray;V:LongInt);
Var
 N:LongInt;
Begin
 N:=Length(A);
 SetLength(A,N+1);
 A[N]:=V;
End;

Function SplitStr(Const S:AnsiString;Sep:Char):TStrArray;
Var
 R:TStrArray;
 P,Q:LongInt;
Begin
 SetLength(R,0);
 P:=1;
 While True do Begin
  Q:=P;
  While(Q<=Length(S))and(S[Q]<>Sep)do Inc(Q);
  AddStr(R,Copy(S,P,Q-P));
  If Q>Length(S)Then Break;
  P:=Q+1;
 End;
 SplitStr:=R;
End;

Function ParseInt(Const S:AnsiString;Var V:Int64):Boolean;
Var
 Code:LongInt;
 T:AnsiString;
Begin
 T:=TrimS(S);
 If(T<>'')and(T[1]='+')Then Delete(T,1,1);
 If T='' Then Begin ParseInt:=False;Exit;End;
 Val(T,V,Code);
 ParseInt:=Code=0;
End;

Function ParseFloat(Const S:AnsiString;Var V:Double):Boolean;
Var
 Code:LongInt;
 T:AnsiString;
 Neg:Boolean;
Begin
 T:=TrimS(S);
 Neg:=False;
 If(T<>'')and(T[1]='+')Then Delete(T,1,1);
 If(T<>'')and(T[1]='-')Then Begin Neg:=True;Delete(T,1,1);End;
 If T='' Then Begin ParseFloat:=False;Exit;End;
 If T[1]='.' Then T:='0'+T;
 If LoStr(T)='inf' Then Begin V:=3.0e38;If Neg Then
   V:=-V;ParseFloat:=True;Exit;End;
 If LoStr(T)='infinity' Then Begin V:=3.0e38;If Neg Then
   V:=-V;ParseFloat:=True;Exit;End;
 Val(T,V,Code);
 If Neg Then V:=-V;
 ParseFloat:=Code=0;
End;

Function StrToIntDef(Const S:AnsiString;Def:Int64):Int64;
Var
 V:Int64;
Begin
 If ParseInt(S,V)Then StrToIntDef:=V Else StrToIntDef:=Def;
End;

Function StrToFloatDef(Const S:AnsiString;Def:Double):Double;
Var
 V:Double;
Begin
 If ParseFloat(S,V)Then StrToFloatDef:=V Else StrToFloatDef:=Def;
End;

Function HexStr2(B:Byte):AnsiString;
Const
 Hx:AnsiString='0123456789ABCDEF';
Begin
 HexStr2:=Hx[(B shr 4)+1]+Hx[(B and 15)+1];
End;

Function HexVal(C:Char):LongInt;
Begin
 Case C of
  '0'..'9':HexVal:=Ord(C)-48;
  'a'..'f':HexVal:=Ord(C)-87;
  'A'..'F':HexVal:=Ord(C)-55;
  Else HexVal:=-1;
 End;
End;

{ Encode un point de code Unicode en UTF-8 }
Function CpToUtf8(Cp:LongWord):AnsiString;
Begin
 If Cp<$80 Then CpToUtf8:=Chr(Cp)
 Else If Cp<$800 Then CpToUtf8:=Chr($C0 or(Cp shr 6))+Chr($80 or(Cp and $3F))
 Else If Cp<$10000 Then CpToUtf8:=Chr($E0 or(Cp shr 12))+Chr($80 or((Cp shr
   6)and $3F))+
                                   Chr($80 or(Cp and $3F))
 Else CpToUtf8:=Chr($F0 or(Cp shr 18))+Chr($80 or((Cp shr 12)and $3F))+
                Chr($80 or((Cp shr 6)and $3F))+Chr($80 or(Cp and $3F));
End;

Function Utf8Len(C:Byte):LongInt;
Begin
 If C<$80 Then Utf8Len:=1
 Else If C<$C0 Then Utf8Len:=1
 Else If C<$E0 Then Utf8Len:=2
 Else If C<$F0 Then Utf8Len:=3
 Else Utf8Len:=4;
End;

{ Decode la chaine UTF-8 en points de code }
Procedure Utf8ToCps(Const S:AnsiString;Var Cps:TIntArray;Var Offs:TIntArray);
Var
 I,N,L,K:LongInt;
 C:LongWord;
 B:Byte;
Begin
 SetLength(Cps,Length(S));
 SetLength(Offs,Length(S)+1);
 N:=0;I:=1;
 While I<=Length(S)do Begin
  B:=Ord(S[I]);
  L:=Utf8Len(B);
  If I+L-1>Length(S)Then L:=1;
  If L=1 Then C:=B
  Else Begin
   Case L of
    2:C:=B and $1F;
    3:C:=B and $0F;
    Else C:=B and $07;
   End;
   For K:=1 to L-1 do C:=(C shl 6)or(Ord(S[I+K])and $3F);
  End;
  Cps[N]:=LongInt(C);
  Offs[N]:=I-1;
  Inc(N);
  Inc(I,L);
 End;
 Offs[N]:=Length(S);
 SetLength(Cps,N);
 SetLength(Offs,N+1);
End;

{ ------------------------------------------------------------------ }
{ Temps et hasard                                                     }
{ ------------------------------------------------------------------ }

Var
 LastHs:Int64;
 DayOfs:Int64;

{ temps ecoule en millisecondes (resolution fine quand le systeme le permet) }
Function NowMsF:Double;

Var
 H,M,S,S100:Word;
 T:Int64;
Begin
 GetTime(H,M,S,S100);
 T:=((Int64(H)*60+M)*60+S)*100+S100;
 If T<LastHs-1000 Then Inc(DayOfs,8640000);
 LastHs:=T;
 NowMsF:=(T+DayOfs)*10.0;
End;

Function NowMs:Int64;
Begin
 NowMs:=Trunc(NowMsF);
End;

Type
 TMT=Record
  S:Array[0..623]of LongWord;
  I:LongInt;
 End;

Procedure MTSeed(Var M:TMT;Seed:LongWord);
Var
 I:LongInt;
Begin
 M.S[0]:=Seed;
 For I:=1 to 623 do
  M.S[I]:=LongWord(Int64(1812433253)*(M.S[I-1]xor(M.S[I-1]shr 30))+I);
 M.I:=624;
End;

Procedure MTTwist(Var M:TMT);
Var
 I:LongInt;
 Y:LongWord;
Begin
 For I:=0 to 623 do Begin
  Y:=(M.S[I]and $80000000)or(M.S[(I+1)mod 624]and $7FFFFFFF);
  M.S[I]:=M.S[(I+397)mod 624]xor(Y shr 1);
  If(Y and 1)<>0 Then M.S[I]:=M.S[I]xor $9908B0DF;
 End;
 M.I:=0;
End;

Function MTNext(Var M:TMT):LongWord;
Var
 Y:LongWord;
Begin
 If M.I>=624 Then MTTwist(M);
 Y:=M.S[M.I];Inc(M.I);
 Y:=Y xor(Y shr 11);
 Y:=Y xor((Y shl 7)and $9D2C5680);
 Y:=Y xor((Y shl 15)and $EFC60000);
 Y:=Y xor(Y shr 18);
 MTNext:=Y;
End;

{ equivalent de std::uniform_real_distribution<double>(0,1) de libstdc++ }
Function MTUniform(Var M:TMT):Double;
Var
 A,B:Double;
 R:Double;
Begin
 A:=MTNext(M);
 B:=MTNext(M);
 R:=(A+B*4294967296.0)/18446744073709551616.0;
 If R>=1.0 Then R:=1.0-1.0e-16;
 MTUniform:=R;
End;

{ equivalent de std::uniform_real_distribution<float>(0,1) }
Function MTUniformF(Var M:TMT):Single;
Var
 A:Double;
 R:Single;
Begin
 A:=MTNext(M);
 R:=A/4294967296.0;
 If R>=1.0 Then R:=0.99999994;
 MTUniformF:=R;
End;

Function MakeSeed:LongWord;
Var
 H,M,S,S100,Y,Mo,D,Dw:Word;
Begin
 GetTime(H,M,S,S100);
 GetDate(Y,Mo,D,Dw);
 MakeSeed:=LongWord(((Int64(H)*60+M)*60+S)*100+
   S100)xor(LongWord(D)*2654435761)xor
           (LongWord(Mo)*40503)xor(LongWord(Y)*65599);
End;

{ ------------------------------------------------------------------ }
{ Fonctions mathematiques                                             }
{ ------------------------------------------------------------------ }

Function FPow(X,Y:Double):Double;
Begin
 If Y=0 Then FPow:=1.0
 Else If X=0 Then FPow:=0.0
 Else If X>0 Then FPow:=Exp(Y*Ln(X))
 Else Begin
  { base negative : valide seulement pour exposant entier }
  If Frac(Y)=0 Then Begin
   If Odd(Trunc(Y))Then FPow:=-Exp(Y*Ln(-X))Else FPow:=Exp(Y*Ln(-X));
  End
   Else FPow:=0.0;
 End;
End;

Function FTanh(X:Double):Double;
Var
 E:Double;
Begin
 If X>20 Then FTanh:=1.0
 Else If X<-20 Then FTanh:=-1.0
 Else Begin
  E:=Exp(2.0*X);
  FTanh:=(E-1.0)/(E+1.0);
 End;
End;

Function FLog2(X:Double):Double;
Begin
 FLog2:=Ln(X)/0.693147180559945309;
End;

Function FMin(A,B:Double):Double;Begin If A<B Then FMin:=A Else FMin:=B;End;
Function FMax(A,B:Double):Double;Begin If A>B Then FMax:=A Else FMax:=B;End;
Function IMin(A,B:Int64):Int64;Begin If A<B Then IMin:=A Else IMin:=B;End;
Function IMax(A,B:Int64):Int64;Begin If A>B Then IMax:=A Else IMax:=B;End;

{ ------------------------------------------------------------------ }
{ Demi-precision                                                      }
{ ------------------------------------------------------------------ }

Function HalfToFloatSlow(H:Word):Single;
Var
 Sg,Ex,Mn:LongWord;
 Bits:LongWord;
 R:Single;
Begin
 Sg:=(H shr 15)and 1;
 Ex:=(H shr 10)and $1F;
 Mn:=H and $3FF;
 If Ex=0 Then Begin
  If Mn=0 Then Bits:=Sg shl 31
  Else Begin
   Ex:=1;
   While(Mn and $400)=0 do Begin
    Mn:=Mn shl 1;
    Dec(Ex);
   End;
   Mn:=Mn and $3FF;
   Bits:=(Sg shl 31)or((Ex+112)shl 23)or(Mn shl 13);
  End;
 End
  Else If Ex=31 Then Bits:=(Sg shl 31)or($FF shl 23)or(Mn shl 13)
  Else Bits:=(Sg shl 31)or((Ex+112)shl 23)or(Mn shl 13);
 PLongWord(@R)^:=Bits;
 HalfToFloatSlow:=R;
End;

Procedure InitHalfTable;
Var
 I:LongInt;
Begin
 For I:=0 to 65535 do F16Tab[I]:=HalfToFloatSlow(I);
End;

Function BF16ToFloat(H:Word):Single;
Var
 R:Single;
Begin
 PLongWord(@R)^:=LongWord(H)shl 16;
 BF16ToFloat:=R;
End;

Function FloatToHalf(F:Single):Word;
Var
 B:LongWord;
 Sg,Ex,Mn:LongInt;
Begin
 B:=PLongWord(@F)^;
 Sg:=(B shr 16)and $8000;
 Ex:=LongInt((B shr 23)and $FF)-127+15;
 Mn:=B and $7FFFFF;
 If((B shr 23)and $FF)=$FF Then Begin
  If Mn<>0 Then FloatToHalf:=Word(Sg or $7E00)Else FloatToHalf:=Word(Sg or
    $7C00);
  Exit;
 End;
 If Ex>=31 Then FloatToHalf:=Word(Sg or $7C00)
 Else If Ex<=0 Then Begin
  If Ex<-10 Then FloatToHalf:=Word(Sg)
  Else Begin
   Mn:=(Mn or $800000)shr(1-Ex);
   If(Mn and $1000)<>0 Then Mn:=Mn+$2000;
   FloatToHalf:=Word(Sg or(Mn shr 13));
  End;
 End
  Else Begin
   If(Mn and $1000)<>0 Then Begin
    Mn:=Mn+$2000;
    If(Mn and $800000)<>0 Then Begin Mn:=0;Inc(Ex);End;
   End;
   If Ex>=31 Then FloatToHalf:=Word(Sg or $7C00)
              Else FloatToHalf:=Word(Sg or(Ex shl 10)or(Mn shr 13));
  End;
End;

{ ------------------------------------------------------------------ }

{ points de code Unicode des caracteres 128..255 de la page de code 850 }
Const
 Cp850Uni:Array[128..255]of Word=(
  $00C7,$00FC,$00E9,$00E2,$00E4,$00E0,$00E5,$00E7,
  $00EA,$00EB,$00E8,$00EF,$00EE,$00EC,$00C4,$00C5,
  $00C9,$00E6,$00C6,$00F4,$00F6,$00F2,$00FB,$00F9,
  $00FF,$00D6,$00DC,$00F8,$00A3,$00D8,$00D7,$0192,
  $00E1,$00ED,$00F3,$00FA,$00F1,$00D1,$00AA,$00BA,
  $00BF,$00AE,$00AC,$00BD,$00BC,$00A1,$00AB,$00BB,
  $2591,$2592,$2593,$2502,$2524,$00C1,$00C2,$00C0,
  $00A9,$2563,$2551,$2557,$255D,$00A2,$00A5,$2510,
  $2514,$2534,$252C,$251C,$2500,$253C,$00E3,$00C3,
  $255A,$2554,$2569,$2566,$2560,$2550,$256C,$00A4,
  $00F0,$00D0,$00CA,$00CB,$00C8,$0131,$00CD,$00CE,
  $00CF,$2518,$250C,$2588,$2584,$00A6,$00CC,$2580,
  $00D3,$00DF,$00D4,$00D2,$00F5,$00D5,$00B5,$00FE,
  $00DE,$00DA,$00DB,$00D9,$00FD,$00DD,$00AF,$00B4,
  $00AD,$00B1,$2017,$00BE,$00B6,$00A7,$00F7,$00B8,
  $00B0,$00A8,$00B7,$00B9,$00B3,$00B2,$25A0,$00A0
 );
{ U+00A0..U+00FF -> page 850 (0 : absent) }
 Lat1To850:Array[$A0..$FF]of Byte=(
  255,173,189,156,207,190,221,245,249,184,166,174,
  170,240,169,238,248,241,253,252,239,230,244,250,
  247,251,167,175,172,171,243,168,183,181,182,199,
  142,143,146,128,212,144,210,211,222,214,215,216,
  209,165,227,224,226,229,153,158,157,235,233,234,
  154,237,232,225,133,160,131,198,132,134,145,135,
  138,130,136,137,141,161,140,139,208,164,149,162,
  147,228,148,246,155,151,163,150,129,236,231,152
 );

{ ------------------------------------------------------------------ }
{ Journal (remplace la console de LLAMA-CLI)                          }
{ ------------------------------------------------------------------ }

{ Les messages du moteur (chargement, avertissements, erreurs) vont dans
  un journal circulaire de lignes courtes, affiche par Affichage ->
  Journal. Fatal ne termine plus le programme : il note le message et
  leve une exception, rattrapee par le fil de calcul (le modele n'est
  alors pas charge, ou la reponse est interrompue). Le journal n'est
  ecrit que par le fil de calcul et lu par le fil des fenetres ; avec
  l'ordonnancement cooperatif des programmes de PM, une ligne n'est
  jamais lue a moitie ecrite. }

Const
 LogMax=200;

Var
 LogLines:Array[0..LogMax-1]of String[120];
 LogFirst,LogCount:LongInt;
 LogPart:AnsiString;
 FatalMsg:ShortString;
 LogLevel:LongInt=3;

Procedure LogAddLine(Const S:AnsiString);
Var
 K:LongInt;
 T:String[120];
Begin
 T:=Copy(S,1,120);
 If LogCount<LogMax Then Begin
  K:=(LogFirst+LogCount)mod LogMax;
  Inc(LogCount);
 End
  Else Begin
   K:=LogFirst;
   LogFirst:=(LogFirst+1)mod LogMax;
  End;
 LogLines[K]:=T;
End;

Procedure LogOut(Level:LongInt;Const S:AnsiString);
Var
 I:LongInt;
Begin
 If Level>4 Then Exit;
 For I:=1 to Length(S)do Begin
  If S[I]=#10 Then Begin
   LogAddLine(LogPart);
   LogPart:='';
  End
   Else If S[I]<>#13 Then LogPart:=LogPart+S[I];
 End;
 If Length(LogPart)>240 Then Begin
  LogAddLine(LogPart);
  LogPart:='';
 End;
End;

Procedure LogErr(Const S:AnsiString);Begin LogOut(1,S);End;
Procedure LogWrn(Const S:AnsiString);Begin LogOut(2,S);End;
Procedure LogInf(Const S:AnsiString);Begin LogOut(3,S);End;
Procedure LogDbg(Const S:AnsiString);Begin LogOut(5,S);End;

Type
 PEngXc=^TEngXc;
 TEngXc=Record
  Vmt:Pointer;
  Code:LongInt;
 End;

Procedure Fatal(Const S:AnsiString);
Var
 X:PEngXc;
Begin
 LogOut(1,'erreur : '+S+#10);
 FatalMsg:=Copy(S,1,255);
 New(X);
 X^.Code:=1;
 Raise Pointer(X);
End;

{ ------------------------------------------------------------------ }
{ Partage du processeur avec le fil des fenetres                      }
{ ------------------------------------------------------------------ }

{ Les fils d'un programme de PM ne sont pas preemptes : le fil de calcul
  doit rendre la main de lui-meme, sinon le bureau reste fige pendant le
  calcul d'un jeton. EngYield est appele dans les boucles du moteur (une
  fois par ligne de produit matriciel, par bloc de lecture du fichier) ;
  toutes les 20 ms environ, il cede le processeur par DosSleep(0). Si
  l'utilisateur a demande l'arret (EngStop) pendant un calcul qu'on peut
  interrompre (EngAbortable), il leve l'exception de code 2. }

Function DosSleep(Ms:LongInt):LongInt;External 'DOSCALLS';
Function DosQuerySysInfo(I0,I1,PBuf,Cb:LongInt):LongInt;External 'DOSCALLS';
Function DosScanEnv(PName,PPValue:LongInt):LongInt;External 'DOSCALLS';
Function DosCreateThread(PTid,PFn,Arg,Flags,Stack:LongInt):LongInt;External 'DOSCALLS';

Var
 EngStop:LongInt;
 EngAbortable:Boolean;
 EngYCount,EngYLast:LongInt;

Function MsCount:LongInt;
Var
 V:LongInt;
Begin
 V:=0;
 DosQuerySysInfo(14,14,LongInt(@V),4);
 MsCount:=V;
End;

Procedure EngAbort;
Var
 X:PEngXc;
Begin
 New(X);
 X^.Code:=2;
 Raise Pointer(X);
End;

Procedure EngYield;
Var
 T:LongInt;
Begin
 Inc(EngYCount);
 If(EngYCount and 7)<>0 Then Exit;
 T:=MsCount;
 If(T-EngYLast>=20)or(T<EngYLast)Then Begin
  DosSleep(0);
  EngYLast:=MsCount;
  If(EngStop<>0)and EngAbortable Then EngAbort;
 End;
End;

{ operations atomiques du groupe de fils du moteur : un seul fil de calcul
  ici (les fils de PM ne sont pas preemptes), de simples operations }
Function InterLockedIncrement(Var T:LongInt):LongInt;
Begin
 Inc(T);
 InterLockedIncrement:=T;
End;

Function InterLockedExchange(Var T:LongInt;V:LongInt):LongInt;
Begin
 InterLockedExchange:=T;
 T:=V;
End;

Function InterLockedCompareExchange(Var T:LongInt;V,C:LongInt):LongInt;
Begin
 InterLockedCompareExchange:=T;
 If T=C Then T:=V;
End;

{ ------------------------------------------------------------------ }
{ Etat partage entre le fil des fenetres et le fil de calcul          }
{ ------------------------------------------------------------------ }

{ Le fil des fenetres (PM) n'utilise que des chaines courtes et des
  tableaux ; les AnsiString (et leurs temporaires, communs a tout le
  programme dans le runtime d'OS2PC) restent dans le fil de calcul. Les
  deux fils se parlent par les variables ci-dessous : une commande
  (EngCmd) et ses parametres vont du PM vers le moteur ; l'etat, la
  progression et le texte de la reponse (anneau OutRing, deja converti
  en page de code 850) vont du moteur vers le PM, qui les lit a la
  minuterie. Comme les fils de PM ne sont pas preemptes, une valeur
  n'est jamais lue a moitie ecrite. }

Const
 EC_NONE=0; EC_LOAD=1; EC_CHAT=2; EC_RESET=3; EC_LIST=4; EC_DOWNLOAD=5;
 EC_UNLOAD=6;
 EB_IDLE=0; EB_LOAD=1; EB_PROMPT=2; EB_GEN=3; EB_LIST=4; EB_DOWN=5;
 OutMax=65536;
 HfMax=64;

Var
 EngCmd:LongInt;
 EngBusy:LongInt;
 EngLoaded:Boolean;
 EngDoneSeq:LongInt;
 EngModel:String[80];
 EngPath:String[255];
 EngRepo:String[127];
 EngFile:String[200];
 EngMsg:Array[0..4095]of Char;
 EngMsgLen:LongInt;
 EngInfo:String[255];
 EngErr:String[255];
 EngProg:LongInt;
 EngPDone,EngPTot:LongInt;   { jetons de la question lus / a lire }
 EngNPast,EngNCtx:LongInt;
 EngTps10:LongInt;
 EngMsTok:LongInt;   { millisecondes par jeton }
 EngNOut:LongInt;
 EngTpl:String[40];
 EngArch:String[40];
 EngParams:String[40];
 { fichiers GGUF d'un depot Hugging Face }
 HfCount:LongInt;
 HfNames:Array[0..HfMax-1]of String[120];
 HfSizes:Array[0..HfMax-1]of Int64;
 { parametres de generation (modifies par le PM) }
 PrmTemp,PrmTopP,PrmMinP,PrmRepeat:LongInt;  { x 100 }
 PrmTopK,PrmNPredict,PrmNCtx,PrmSeed:LongInt;
 PrmSys:String[255];
 PrmDateTime:Boolean;
 PrmDir:String[200];
 PrmToken:String[120];
 PrmChanged:Boolean;
 { texte de la reponse (CP850) }
 OutRing:Array[0..OutMax-1]of Char;
 OutHead,OutTail:LongInt;

{ Fichiers                                                            }
{ ------------------------------------------------------------------ }

Function FileExistsP(Const Name:AnsiString):Boolean;
Var
 SR:SearchRec;
Begin
 FindFirst(Name,AnyFile,SR);
 FileExistsP:=(DosError=0)and((SR.Attr and Directory)=0);
 FindClose(SR);
End;

Function FileSizeP(Const Name:AnsiString):Int64;
Var
 SR:SearchRec;
Begin
 FindFirst(Name,AnyFile,SR);
 If DosError=0 Then FileSizeP:=SR.Size Else FileSizeP:=-1;
 FindClose(SR);
End;

Function ReadWholeFile(Const Name:AnsiString;Var Content:AnsiString):Boolean;
Var
 F:File;
 Sz:Int64;
 Got:LongInt;
 Done:Int64;
 Chunk:LongInt;
Begin
 ReadWholeFile:=False;
 Content:='';
 Assign(F,Name);
 Reset(F,1);
 If IOResult<>0 Then Exit;
 Sz:=FileSize(F);
 SetLength(Content,Sz);
 Done:=0;
 While Done<Sz do Begin
  Chunk:=1048576;
  If Sz-Done<Chunk Then Chunk:=Sz-Done;
  BlockRead(F,Content[Done+1],Chunk,Got);
  If Got<=0 Then Break;
  Inc(Done,Got);
 End;
 Close(F);
 If IOResult<>0 Then;
 ReadWholeFile:=Done=Sz;
End;

Function WriteWholeFile(Const Name,Content:AnsiString):Boolean;
Var
 F:File;
Begin
 WriteWholeFile:=False;
 Assign(F,Name);
 Rewrite(F,1);
 If IOResult<>0 Then Exit;
 If Length(Content)>0 Then BlockWrite(F,Content[1],Length(Content));
 Close(F);
 WriteWholeFile:=IOResult=0;
End;

Function PathLastPart(Const P:AnsiString):AnsiString;
Var
 I:LongInt;
Begin
 I:=Length(P);
 While(I>=1)and not(P[I]in['/','\',':'])do Dec(I);
 PathLastPart:=Copy(P,I+1,Length(P)-I);
End;

Function PathDir(Const P:AnsiString):AnsiString;
Var
 I:LongInt;
Begin
 I:=Length(P);
 While(I>=1)and not(P[I]in['/','\',':'])do Dec(I);
 PathDir:=Copy(P,1,I);
End;

Function PathSep:AnsiString;
Begin

  PathSep:='\';

End;

Function DirExistsP(Const Name:AnsiString):Boolean;
Var
 SR:SearchRec;
 N:AnsiString;
Begin
 N:=Name;
 While(Length(N)>1)and(N[Length(N)]in['/','\'])do Delete(N,Length(N),1);
 FindFirst(N,Directory or AnyFile,SR);
 DirExistsP:=(DosError=0)and((SR.Attr and Directory)<>0);
 FindClose(SR);
End;

Procedure MakeDirs(Const Path:AnsiString);
Var
 I:LongInt;
 Cur:AnsiString;
Begin
 Cur:='';
 For I:=1 to Length(Path)do Begin
  If(Path[I]in['/','\'])and(Cur<>'')and not(Cur[Length(Cur)]in[':','/',
    '\'])Then Begin
   If not DirExistsP(Cur)Then Begin
    MkDir(Cur);
    If IOResult<>0 Then;
   End;
  End;
  Cur:=Cur+Path[I];
 End;
 If(Cur<>'')and not DirExistsP(Cur)Then Begin
  MkDir(Cur);
  If IOResult<>0 Then;
 End;
End;

{ Format d'octets lisible }
Function HumanBytes(N:Double):AnsiString;
Begin
 If N<1024 Then HumanBytes:=FStr(N,0)+' B'
 Else If N<1048576.0 Then HumanBytes:=FStr(N/1024.0,2)+' KiB'
 Else If N<1073741824.0 Then HumanBytes:=FStr(N/1048576.0,2)+' MiB'
 Else HumanBytes:=FStr(N/1073741824.0,2)+' GiB';
End;

{ ------------------------------------------------------------------ }
{ Lecteur GGUF                                                        }
{ ------------------------------------------------------------------ }

Type
 TGKV=Record
  Key:AnsiString;
  Typ:LongInt;           { type GGUF (scalaire) ou GT_ARRAY }
  ArrTyp:LongInt;
  N:Int64;               { longueur du tableau }
  I:Int64;
  F:Double;
  S:AnsiString;
  SA:Array of AnsiString;
  IA:Array of LongInt;
  FA:Array of Single;
 End;

 TTensorInfo=Record
  Name:AnsiString;
  Typ:LongInt;
  NDims:LongInt;
  Ne:Array[0..3]of Int64;
  Ofs:Int64;
  FileIdx:LongInt;
  NBytes:Int64;
  Data:PByte;
 End;

 TGGUF=Record
  Version:LongInt;
  KV:Array of TGKV;
  T:Array of TTensorInfo;
  Align:Int64;
  Files:TStrArray;
  DataOfs:Array of Int64;
  NTotalBytes:Int64;
 End;

Var
 RF:File;
 RBuf:PByte;
 RPos,RLen:LongInt;
 RFileOfs:Int64;
 RName:AnsiString;
Const
 RBufSize=1048576;

Procedure RFill;
Var
 Got:LongInt;
Begin
 Inc(RFileOfs,RLen);
 BlockRead(RF,RBuf^,RBufSize,Got);
 If IOResult<>0 Then Got:=0;
 RLen:=Got;
 RPos:=0;
End;

Procedure ROpen(Const Name:AnsiString);
Begin
 RName:=Name;
 Assign(RF,Name);
 Reset(RF,1);
 If IOResult<>0 Then Fatal('impossible d''ouvrir le fichier mod'+#138+'le : '+
   Name);
 If RBuf=Nil Then GetMem(RBuf,RBufSize);
 RFileOfs:=0;RLen:=0;RPos:=0;
 RFill;
End;

Procedure RClose;
Begin
 Close(RF);
 If IOResult<>0 Then;
End;

Function RTell:Int64;
Begin
 RTell:=RFileOfs+RPos;
End;

Procedure RGet(Dst:Pointer;N:Int64);
Var
 C:Int64;
Begin
 While N>0 do Begin
  If RPos>=RLen Then Begin
   RFill;
   If RLen=0 Then Fatal('fin de fichier inattendue dans '+RName);
  End;
  C:=RLen-RPos;
  If C>N Then C:=N;
  Move(RBuf[RPos],Dst^,C);
  Inc(RPos,C);
  Dst:=Pointer(PtrUInt(Dst)+PtrUInt(C));
  Dec(N,C);
 End;
End;

Procedure RSkip(N:Int64);
Var
 C:Int64;
Begin
 While N>0 do Begin
  If RPos>=RLen Then Begin
   RFill;
   If RLen=0 Then Fatal('fin de fichier inattendue dans '+RName);
  End;
  C:=RLen-RPos;
  If C>N Then C:=N;
  Inc(RPos,C);
  Dec(N,C);
 End;
End;

Function RU8:Byte;Var V:Byte;Begin RGet(@V,1);RU8:=V;End;
Function RU16:Word;Var V:Word;Begin RGet(@V,2);RU16:=V;End;
Function RU32:LongWord;Var V:LongWord;Begin RGet(@V,4);RU32:=V;End;
Function RU64:QWord;Var V:QWord;Begin RGet(@V,8);RU64:=V;End;
Function RF32:Single;Var V:Single;Begin RGet(@V,4);RF32:=V;End;
Function RF64:Double;Var V:Double;Begin RGet(@V,8);RF64:=V;End;

Function RStr:AnsiString;
Var
 L:QWord;
 S:AnsiString;
Begin
 L:=RU64;
 If L>(1 shl 30)Then Fatal('cha'+#140+'ne GGUF invalide (longueur '+IStr(L)+
   ')');
 SetLength(S,L);
 If L>0 Then RGet(@S[1],L);
 RStr:=S;
End;

Function GGUFTypeSize(T:LongInt):LongInt;
Begin
 Case T of
  GT_UINT8,GT_INT8,GT_BOOL:GGUFTypeSize:=1;
  GT_UINT16,GT_INT16:GGUFTypeSize:=2;
  GT_UINT32,GT_INT32,GT_FLOAT32:GGUFTypeSize:=4;
  GT_UINT64,GT_INT64,GT_FLOAT64:GGUFTypeSize:=8;
  Else GGUFTypeSize:=0;
 End;
End;

Procedure ReadScalar(Typ:LongInt;Var KV:TGKV);
Begin
 Case Typ of
  GT_UINT8:KV.I:=RU8;
  GT_INT8:KV.I:=ShortInt(RU8);
  GT_UINT16:KV.I:=RU16;
  GT_INT16:KV.I:=SmallInt(RU16);
  GT_UINT32:KV.I:=RU32;
  GT_INT32:KV.I:=LongInt(RU32);
  GT_BOOL:KV.I:=RU8;
  GT_UINT64:KV.I:=Int64(RU64);
  GT_INT64:KV.I:=Int64(RU64);
  GT_FLOAT32:KV.F:=RF32;
  GT_FLOAT64:KV.F:=RF64;
  GT_STRING:KV.S:=RStr;
  Else Fatal('type de valeur GGUF inconnu : '+IStr(Typ));
 End;
 If Typ in[GT_UINT8,GT_INT8,GT_UINT16,GT_INT16,GT_UINT32,GT_INT32,GT_BOOL,
   GT_UINT64,GT_INT64]Then
  KV.F:=KV.I
 Else If Typ in[GT_FLOAT32,GT_FLOAT64]Then KV.I:=Trunc(KV.F);
End;

Procedure ReadKV(Var KV:TGKV;Keep:Boolean);
Var
 I:LongInt;
 Tmp:TGKV;
 ET:LongInt;
Begin
 KV.Key:=RStr;
 KV.Typ:=LongInt(RU32);
 KV.I:=0;KV.F:=0;KV.S:='';KV.N:=0;KV.ArrTyp:=0;
 If KV.Typ=GT_ARRAY Then Begin
  ET:=LongInt(RU32);
  KV.ArrTyp:=ET;
  KV.N:=Int64(RU64);
  If not Keep Then Begin
   { on saute les valeurs }
   If ET=GT_STRING Then Begin
    For I:=1 to LongInt(KV.N)do RSkip(RU64);
   End
    Else If GGUFTypeSize(ET)>0 Then RSkip(KV.N*GGUFTypeSize(ET))
    Else Fatal('tableau GGUF imbriqu'+#130+' non support'+#130);
   Exit;
  End;
  Case ET of
   GT_STRING:Begin
    SetLength(KV.SA,KV.N);
    For I:=0 to LongInt(KV.N)-1 do KV.SA[I]:=RStr;
   End;
   GT_FLOAT32:Begin
    SetLength(KV.FA,KV.N);
    If KV.N>0 Then RGet(@KV.FA[0],KV.N*4);
   End;
   GT_FLOAT64:Begin
    SetLength(KV.FA,KV.N);
    For I:=0 to LongInt(KV.N)-1 do KV.FA[I]:=RF64;
   End;
   GT_UINT8,GT_INT8,GT_UINT16,GT_INT16,GT_UINT32,GT_INT32,GT_BOOL,GT_UINT64,
     GT_INT64:Begin
    SetLength(KV.IA,KV.N);
    For I:=0 to LongInt(KV.N)-1 do Begin
     Tmp.I:=0;Tmp.F:=0;Tmp.S:='';
     ReadScalar(ET,Tmp);
     KV.IA[I]:=LongInt(Tmp.I);
    End;
   End;
   Else Fatal('tableau GGUF imbriqu'+#130+' non support'+#130);
  End;
 End
  Else ReadScalar(KV.Typ,KV);
End;

{ Lit l'en-tete d'un fichier GGUF (ou d'une partie) }
Procedure ParseGGUFHeader(Const Name:AnsiString;FileIdx:LongInt;Var
  G:TGGUF;KeepKV:Boolean);
Var
 Magic:LongWord;
 NT,NK:Int64;
 I,J:LongInt;
 K0:Int64;
 KV:TGKV;
 TI:TTensorInfo;
 Pos0,Al,Ofs0:Int64;
 Nel:Int64;
Begin
 ROpen(Name);
 Magic:=RU32;
 If Magic<>$46554747 Then Fatal(Name+
   ' n''est pas un fichier GGUF valide (signature absente)');
 G.Version:=LongInt(RU32);
 If(G.Version<2)or(G.Version>3)Then
  Fatal('version GGUF non support'+#130+'e : '+IStr(G.Version));
 NT:=Int64(RU64);
 NK:=Int64(RU64);
 If(NT<0)or(NT>1000000)or(NK<0)or(NK>1000000)Then Fatal('en-t'+#136+
   'te GGUF corrompu');
 K0:=Length(G.KV);
 For I:=0 to LongInt(NK)-1 do Begin
  ReadKV(KV,KeepKV);
  If KeepKV Then Begin
   SetLength(G.KV,K0+I+1);
   G.KV[K0+I]:=KV;
  End;
  KV.SA:=Nil;KV.IA:=Nil;KV.FA:=Nil;
 End;
 If KeepKV Then Begin
  G.Align:=32;
  For I:=0 to High(G.KV)do
   If G.KV[I].Key='general.alignment' Then G.Align:=G.KV[I].I;
 End;
 If G.Align<=0 Then G.Align:=32;
 K0:=Length(G.T);
 SetLength(G.T,K0+NT);
 For I:=0 to LongInt(NT)-1 do Begin
  TI.Name:=RStr;
  TI.NDims:=LongInt(RU32);
  If(TI.NDims<1)or(TI.NDims>4)Then Fatal('tenseur '+TI.Name+
    ' : nombre de dimensions invalide');
  For J:=0 to 3 do TI.Ne[J]:=1;
  For J:=0 to TI.NDims-1 do TI.Ne[J]:=Int64(RU64);
  TI.Typ:=LongInt(RU32);
  TI.Ofs:=Int64(RU64);
  TI.FileIdx:=FileIdx;
  TI.Data:=Nil;
  TI.NBytes:=0;
  G.T[K0+I]:=TI;
 End;
 Pos0:=RTell;
 Al:=G.Align;
 Ofs0:=((Pos0+Al-1)div Al)*Al;
 If Length(G.DataOfs)<=FileIdx Then SetLength(G.DataOfs,FileIdx+1);
 G.DataOfs[FileIdx]:=Ofs0;
 RClose;
End;

Function KVFind(Const G:TGGUF;Const Key:AnsiString):LongInt;
Var
 I:LongInt;
Begin
 KVFind:=-1;
 For I:=0 to High(G.KV)do
  If G.KV[I].Key=Key Then Begin KVFind:=I;Exit;End;
End;

Function KVInt(Const G:TGGUF;Const Key:AnsiString;Def:Int64):Int64;
Var
 I:LongInt;
Begin
 I:=KVFind(G,Key);
 If(I<0)or(G.KV[I].Typ=GT_ARRAY)or(G.KV[I].Typ=GT_STRING)Then KVInt:=Def
                                                         Else KVInt:=G.KV[I].I;
End;

Function KVHas(Const G:TGGUF;Const Key:AnsiString):Boolean;
Begin
 KVHas:=KVFind(G,Key)>=0;
End;

Function KVFloat(Const G:TGGUF;Const Key:AnsiString;Def:Double):Double;
Var
 I:LongInt;
Begin
 I:=KVFind(G,Key);
 If(I<0)or(G.KV[I].Typ=GT_ARRAY)or(G.KV[I].Typ=GT_STRING)Then KVFloat:=Def
                                                         Else
                                                           KVFloat:=G.KV[I].F;
End;

Function KVStr(Const G:TGGUF;Const Key:AnsiString;Const
  Def:AnsiString):AnsiString;
Var
 I:LongInt;
Begin
 I:=KVFind(G,Key);
 If(I<0)or(G.KV[I].Typ<>GT_STRING)Then KVStr:=Def Else KVStr:=G.KV[I].S;
End;

{ Valeur d'un tableau d'entiers, ou scalaire repete }
Function KVIntAt(Const G:TGGUF;Const
  Key:AnsiString;Idx:LongInt;Def:Int64):Int64;
Var
 I:LongInt;
Begin
 I:=KVFind(G,Key);
 If I<0 Then Begin KVIntAt:=Def;Exit;End;
 If G.KV[I].Typ=GT_ARRAY Then Begin
  If(Idx>=0)and(Idx<Length(G.KV[I].IA))Then KVIntAt:=G.KV[I].IA[Idx]
  Else If(Idx>=0)and(Idx<Length(G.KV[I].FA))Then KVIntAt:=Trunc(G.KV[I].FA[Idx])
  Else KVIntAt:=Def;
 End
  Else If G.KV[I].Typ=GT_STRING Then KVIntAt:=Def
  Else KVIntAt:=G.KV[I].I;
End;

Function FindTensor(Const G:TGGUF;Const Name:AnsiString):LongInt;
Var
 I:LongInt;
Begin
 FindTensor:=-1;
 For I:=0 to High(G.T)do
  If G.T[I].Name=Name Then Begin FindTensor:=I;Exit;End;
End;

{ ------------------------------------------------------------------ }
{ Types de quantification                                             }
{ ------------------------------------------------------------------ }

Function TypeBlockSize(T:LongInt):LongInt;
Begin
 Case T of
  TY_F32,TY_F16,TY_BF16,TY_F64,TY_I8,TY_I16,TY_I32,TY_I64:TypeBlockSize:=1;
  TY_Q4_0,TY_Q4_1,TY_Q5_0,TY_Q5_1,TY_Q8_0,TY_Q8_1,TY_IQ4_NL:TypeBlockSize:=32;
  TY_Q2_K,TY_Q3_K,TY_Q4_K,TY_Q5_K,TY_Q6_K,TY_Q8_K,TY_IQ4_XS:TypeBlockSize:=256;
  Else TypeBlockSize:=0;
 End;
End;

Function TypeByteSize(T:LongInt):LongInt;
Begin
 Case T of
  TY_F32:TypeByteSize:=4;
  TY_F16,TY_BF16:TypeByteSize:=2;
  TY_F64:TypeByteSize:=8;
  TY_I8:TypeByteSize:=1;
  TY_I16:TypeByteSize:=2;
  TY_I32:TypeByteSize:=4;
  TY_I64:TypeByteSize:=8;
  TY_Q4_0:TypeByteSize:=18;
  TY_Q4_1:TypeByteSize:=20;
  TY_Q5_0:TypeByteSize:=22;
  TY_Q5_1:TypeByteSize:=24;
  TY_Q8_0:TypeByteSize:=34;
  TY_Q8_1:TypeByteSize:=36;
  TY_IQ4_NL:TypeByteSize:=18;
  TY_Q2_K:TypeByteSize:=84;
  TY_Q3_K:TypeByteSize:=110;
  TY_Q4_K:TypeByteSize:=144;
  TY_Q5_K:TypeByteSize:=176;
  TY_Q6_K:TypeByteSize:=210;
  TY_Q8_K:TypeByteSize:=292;
  TY_IQ4_XS:TypeByteSize:=136;
  Else TypeByteSize:=0;
 End;
End;

Function TypeName(T:LongInt):AnsiString;
Begin
 Case T of
  TY_F32:TypeName:='F32';
  TY_F16:TypeName:='F16';
  TY_BF16:TypeName:='BF16';
  TY_F64:TypeName:='F64';
  TY_Q4_0:TypeName:='Q4_0';
  TY_Q4_1:TypeName:='Q4_1';
  TY_Q5_0:TypeName:='Q5_0';
  TY_Q5_1:TypeName:='Q5_1';
  TY_Q8_0:TypeName:='Q8_0';
  TY_Q8_1:TypeName:='Q8_1';
  TY_Q2_K:TypeName:='Q2_K';
  TY_Q3_K:TypeName:='Q3_K';
  TY_Q4_K:TypeName:='Q4_K';
  TY_Q5_K:TypeName:='Q5_K';
  TY_Q6_K:TypeName:='Q6_K';
  TY_Q8_K:TypeName:='Q8_K';
  TY_IQ4_NL:TypeName:='IQ4_NL';
  TY_IQ4_XS:TypeName:='IQ4_XS';
  TY_I8:TypeName:='I8';
  TY_I16:TypeName:='I16';
  TY_I32:TypeName:='I32';
  TY_I64:TypeName:='I64';
  Else TypeName:='type'+IStr(T);
 End;
End;

Function RowBytes(T:LongInt;N:Int64):Int64;
Var
 B:LongInt;
Begin
 B:=TypeBlockSize(T);
 If B=0 Then RowBytes:=0 Else RowBytes:=(N div B)*TypeByteSize(T);
End;

Function TensorElems(Const T:TTensorInfo):Int64;
Begin
 TensorElems:=T.Ne[0]*T.Ne[1]*T.Ne[2]*T.Ne[3];
End;

Const
 KValuesIQ4NL:Array[0..15]of ShortInt=
  (-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113);

Procedure DeqQ4_0(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D:Single;
 Q:PByte;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  Q:=Src+2;
  For J:=0 to 15 do Begin
   Dst[J]:=((Q[J]and $F)-8)*D;
   Dst[J+16]:=((Q[J]shr 4)-8)*D;
  End;
  Inc(Src,18);Inc(Dst,32);
 End;
End;

Procedure DeqQ4_1(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D,M:Single;
 Q:PByte;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  M:=F16Tab[PWord(Src+2)^];
  Q:=Src+4;
  For J:=0 to 15 do Begin
   Dst[J]:=(Q[J]and $F)*D+M;
   Dst[J+16]:=(Q[J]shr 4)*D+M;
  End;
  Inc(Src,20);Inc(Dst,32);
 End;
End;

Procedure DeqQ5_0(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D:Single;
 Q:PByte;
 QH:LongWord;
 X0,X1:LongInt;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  QH:=PLongWord(Src+2)^;
  Q:=Src+6;
  For J:=0 to 15 do Begin
   X0:=(Q[J]and $F)or(((QH shr J)shl 4)and $10);
   X1:=(Q[J]shr 4)or((QH shr(J+12))and $10);
   Dst[J]:=(X0-16)*D;
   Dst[J+16]:=(X1-16)*D;
  End;
  Inc(Src,22);Inc(Dst,32);
 End;
End;

Procedure DeqQ5_1(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D,M:Single;
 Q:PByte;
 QH:LongWord;
 X0,X1:LongInt;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  M:=F16Tab[PWord(Src+2)^];
  QH:=PLongWord(Src+4)^;
  Q:=Src+8;
  For J:=0 to 15 do Begin
   X0:=(Q[J]and $F)or(((QH shr J)shl 4)and $10);
   X1:=(Q[J]shr 4)or((QH shr(J+12))and $10);
   Dst[J]:=X0*D+M;
   Dst[J+16]:=X1*D+M;
  End;
  Inc(Src,24);Inc(Dst,32);
 End;
End;

Procedure DeqQ8_0(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D:Single;
 Q:PShortInt;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  Q:=PShortInt(Src+2);
  For J:=0 to 31 do Dst[J]:=Q[J]*D;
  Inc(Src,34);Inc(Dst,32);
 End;
End;

Procedure DeqIQ4NL(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J:LongInt;
 D:Single;
 Q:PByte;
Begin
 NB:=N shr 5;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  Q:=Src+2;
  For J:=0 to 15 do Begin
   Dst[J]:=D*KValuesIQ4NL[Q[J]and $F];
   Dst[J+16]:=D*KValuesIQ4NL[Q[J]shr 4];
  End;
  Inc(Src,18);Inc(Dst,32);
 End;
End;

Procedure DeqIQ4XS(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,IB,J:LongInt;
 D,DL:Single;
 Q:PByte;
 SH:Word;
 LS:LongInt;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  SH:=PWord(Src+2)^;
  Q:=Src+8;
  For IB:=0 to 7 do Begin
   LS:=((Src[4+(IB shr 1)]shr(4*(IB and 1)))and $F)or(((SH shr(2*IB))and 3)shl
     4);
   DL:=D*(LS-32);
   For J:=0 to 15 do Begin
    Dst[J]:=DL*KValuesIQ4NL[Q[J]and $F];
    Dst[J+16]:=DL*KValuesIQ4NL[Q[J]shr 4];
   End;
   Inc(Dst,32);Inc(Q,16);
  End;
  Inc(Src,136);
 End;
End;

Procedure DeqQ2K(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,NN,J,L,Shift,IS_:LongInt;
 D,Mn,DL,ML:Single;
 Q,Sc:PByte;
 SCv:Byte;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  Sc:=Src;
  Q:=Src+16;
  D:=F16Tab[PWord(Src+80)^];
  Mn:=F16Tab[PWord(Src+82)^];
  IS_:=0;
  NN:=0;
  While NN<256 do Begin
   Shift:=0;
   For J:=0 to 3 do Begin
    SCv:=Sc[IS_];Inc(IS_);
    DL:=D*(SCv and $F);ML:=Mn*(SCv shr 4);
    For L:=0 to 15 do Dst[L]:=DL*((Q[L]shr Shift)and 3)-ML;
    Inc(Dst,16);
    SCv:=Sc[IS_];Inc(IS_);
    DL:=D*(SCv and $F);ML:=Mn*(SCv shr 4);
    For L:=0 to 15 do Dst[L]:=DL*((Q[L+16]shr Shift)and 3)-ML;
    Inc(Dst,16);
    Inc(Shift,2);
   End;
   Inc(Q,32);
   Inc(NN,128);
  End;
  Inc(Src,84);
 End;
End;

Procedure DeqQ3K(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,NN,J,L,Shift,IS_:LongInt;
 DAll,DL:Single;
 Q,HM:PByte;
 M:Byte;
 Aux:Array[0..3]of LongWord;
 Tmp:LongWord;
 Sc:Array[0..15]of ShortInt;
 V:LongInt;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  HM:=Src;
  Q:=Src+32;
  DAll:=F16Tab[PWord(Src+108)^];
  Move(Src[96],Aux[0],12);
  Tmp:=Aux[2];
  Aux[2]:=((Aux[0]shr 4)and $0F0F0F0F)or(((Tmp shr 4)and $03030303)shl 4);
  Aux[3]:=((Aux[1]shr 4)and $0F0F0F0F)or(((Tmp shr 6)and $03030303)shl 4);
  Aux[0]:=(Aux[0]and $0F0F0F0F)or(((Tmp shr 0)and $03030303)shl 4);
  Aux[1]:=(Aux[1]and $0F0F0F0F)or(((Tmp shr 2)and $03030303)shl 4);
  Move(Aux[0],Sc[0],16);
  M:=1;
  IS_:=0;
  NN:=0;
  While NN<256 do Begin
   Shift:=0;
   For J:=0 to 3 do Begin
    DL:=DAll*(Sc[IS_]-32);Inc(IS_);
    For L:=0 to 15 do Begin
     V:=(Q[L]shr Shift)and 3;
     If(HM[L]and M)=0 Then V:=V-4;
     Dst[L]:=DL*V;
    End;
    Inc(Dst,16);
    DL:=DAll*(Sc[IS_]-32);Inc(IS_);
    For L:=0 to 15 do Begin
     V:=(Q[L+16]shr Shift)and 3;
     If(HM[L+16]and M)=0 Then V:=V-4;
     Dst[L]:=DL*V;
    End;
    Inc(Dst,16);
    Inc(Shift,2);
    M:=M shl 1;
   End;
   Inc(Q,32);
   Inc(NN,128);
  End;
  Inc(Src,110);
 End;
End;

Procedure ScaleMinK4(J:LongInt;Q:PByte;Var D,M:Byte);
Begin
 If J<4 Then Begin
  D:=Q[J]and 63;M:=Q[J+4]and 63;
 End
  Else Begin
   D:=(Q[J+4]and $F)or((Q[J-4]shr 6)shl 4);
   M:=(Q[J+4]shr 4)or((Q[J]shr 6)shl 4);
  End;
End;

Procedure DeqQ4K(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J,L,IS_:LongInt;
 D,Mn,D1,D2,M1,M2:Single;
 Q:PByte;
 Sc,M:Byte;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  Mn:=F16Tab[PWord(Src+2)^];
  Q:=Src+16;
  IS_:=0;
  J:=0;
  While J<256 do Begin
   ScaleMinK4(IS_,Src+4,Sc,M);
   D1:=D*Sc;M1:=Mn*M;
   ScaleMinK4(IS_+1,Src+4,Sc,M);
   D2:=D*Sc;M2:=Mn*M;
   For L:=0 to 31 do Dst[L]:=D1*(Q[L]and $F)-M1;
   For L:=0 to 31 do Dst[L+32]:=D2*(Q[L]shr 4)-M2;
   Inc(Dst,64);
   Inc(Q,32);
   Inc(IS_,2);
   Inc(J,64);
  End;
  Inc(Src,144);
 End;
End;

Procedure DeqQ5K(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,J,L,IS_:LongInt;
 D,Mn,D1,D2,M1,M2:Single;
 QL,QH:PByte;
 Sc,M,U1,U2:Byte;
 V1,V2:LongInt;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src)^];
  Mn:=F16Tab[PWord(Src+2)^];
  QH:=Src+16;
  QL:=Src+48;
  IS_:=0;
  U1:=1;U2:=2;
  J:=0;
  While J<256 do Begin
   ScaleMinK4(IS_,Src+4,Sc,M);
   D1:=D*Sc;M1:=Mn*M;
   ScaleMinK4(IS_+1,Src+4,Sc,M);
   D2:=D*Sc;M2:=Mn*M;
   For L:=0 to 31 do Begin
    V1:=(QL[L]and $F);
    If(QH[L]and U1)<>0 Then Inc(V1,16);
    Dst[L]:=D1*V1-M1;
   End;
   For L:=0 to 31 do Begin
    V2:=(QL[L]shr 4);
    If(QH[L]and U2)<>0 Then Inc(V2,16);
    Dst[L+32]:=D2*V2-M2;
   End;
   Inc(Dst,64);
   Inc(QL,32);
   Inc(IS_,2);
   U1:=U1 shl 2;U2:=U2 shl 2;
   Inc(J,64);
  End;
  Inc(Src,176);
 End;
End;

Procedure DeqQ6K(Src:PByte;Dst:PSingle;N:LongInt);
Var
 NB,I,NN,L,IS_:LongInt;
 D:Single;
 QL,QH:PByte;
 Sc:PShortInt;
 Q1,Q2,Q3,Q4:LongInt;
Begin
 NB:=N shr 8;
 For I:=0 to NB-1 do Begin
  D:=F16Tab[PWord(Src+208)^];
  QL:=Src;
  QH:=Src+128;
  Sc:=PShortInt(Src+192);
  NN:=0;
  While NN<256 do Begin
   For L:=0 to 31 do Begin
    IS_:=L shr 4;
    Q1:=LongInt((QL[L]and $F)or(((QH[L]shr 0)and 3)shl 4))-32;
    Q2:=LongInt((QL[L+32]and $F)or(((QH[L]shr 2)and 3)shl 4))-32;
    Q3:=LongInt((QL[L]shr 4)or(((QH[L]shr 4)and 3)shl 4))-32;
    Q4:=LongInt((QL[L+32]shr 4)or(((QH[L]shr 6)and 3)shl 4))-32;
    Dst[L]:=D*Sc[IS_]*Q1;
    Dst[L+32]:=D*Sc[IS_+2]*Q2;
    Dst[L+64]:=D*Sc[IS_+4]*Q3;
    Dst[L+96]:=D*Sc[IS_+6]*Q4;
   End;
   Inc(Dst,128);
   Inc(QL,64);
   Inc(QH,32);
   Inc(Sc,8);
   Inc(NN,128);
  End;
  Inc(Src,210);
 End;
End;

{ appele depuis un fil de calcul : evite toute chaine temporaire (cadre d'exception) dans DequantRow }
Procedure BadQuantType(T:LongInt);
Begin
 Fatal('type de quantification non support'+#130+' : '+TypeName(T));
End;

{ Deplie une ligne de N elements du type T vers des flottants }
Procedure DequantRow(T:LongInt;Src:PByte;Dst:PSingle;N:LongInt);
Var
 I:LongInt;
Begin
 Case T of
  TY_F32:Move(Src^,Dst^,N*4);
  TY_F16:For I:=0 to N-1 do Dst[I]:=F16Tab[PWord(Src)[I]];
  TY_BF16:For I:=0 to N-1 do Dst[I]:=BF16ToFloat(PWord(Src)[I]);
  TY_F64:For I:=0 to N-1 do Dst[I]:=PDouble(Src)[I];
  TY_Q4_0:DeqQ4_0(Src,Dst,N);
  TY_Q4_1:DeqQ4_1(Src,Dst,N);
  TY_Q5_0:DeqQ5_0(Src,Dst,N);
  TY_Q5_1:DeqQ5_1(Src,Dst,N);
  TY_Q8_0:DeqQ8_0(Src,Dst,N);
  TY_IQ4_NL:DeqIQ4NL(Src,Dst,N);
  TY_IQ4_XS:DeqIQ4XS(Src,Dst,N);
  TY_Q2_K:DeqQ2K(Src,Dst,N);
  TY_Q3_K:DeqQ3K(Src,Dst,N);
  TY_Q4_K:DeqQ4K(Src,Dst,N);
  TY_Q5_K:DeqQ5K(Src,Dst,N);
  TY_Q6_K:DeqQ6K(Src,Dst,N);
  Else BadQuantType(T);
 End;
End;

Function TypeSupported(T:LongInt):Boolean;
Begin
 TypeSupported:=T in[TY_F32,TY_F16,TY_BF16,TY_F64,TY_Q4_0,TY_Q4_1,TY_Q5_0,
   TY_Q5_1,
                     TY_Q8_0,TY_IQ4_NL,TY_IQ4_XS,TY_Q2_K,TY_Q3_K,TY_Q4_K,
                       TY_Q5_K,TY_Q6_K];
End;

{ Charge toutes les donnees de tenseurs en memoire }
Procedure LoadTensorData(Var G:TGGUF;Verbose:Boolean);
Var
 I,Cur:LongInt;
 F:File;
 Tot,Done:Int64;
 Remaining,Chunk:Int64;
 Got:LongInt;
 P:PByte;
 Last:LongInt;
 NEl:Int64;
 Name:AnsiString;
Begin
 Tot:=0;
 For I:=0 to High(G.T)do Begin
  G.T[I].Data:=Nil;
  If not TypeSupported(G.T[I].Typ)Then Begin
   G.T[I].NBytes:=0;
   Continue;
  End;
  NEl:=TensorElems(G.T[I]);
  If(TypeBlockSize(G.T[I].Typ)>0)and((G.T[I].Ne[0]mod
    TypeBlockSize(G.T[I].Typ))<>0)Then
   Fatal('le tenseur '+G.T[I].Name+
     ' a une taille de ligne incompatible avec son type');
  G.T[I].NBytes:=RowBytes(G.T[I].Typ,
    G.T[I].Ne[0])*G.T[I].Ne[1]*G.T[I].Ne[2]*G.T[I].Ne[3];
  Inc(Tot,G.T[I].NBytes);
 End;
 G.NTotalBytes:=Tot;
 Done:=0;
 For Cur:=0 to High(G.Files)do Begin
  Assign(F,G.Files[Cur]);
  Reset(F,1);
  If IOResult<>0 Then Fatal('impossible d''ouvrir '+G.Files[Cur]);
  Last:=0;
  For I:=0 to High(G.T)do Begin
   If(G.T[I].FileIdx<>Cur)or(G.T[I].NBytes=0)Then Continue;
   GetMem(G.T[I].Data,G.T[I].NBytes+64);
   If G.T[I].Data=Nil Then Fatal('m'+#130+'moire insuffisante pour le tenseur '+
     G.T[I].Name+' ('+HumanBytes(G.T[I].NBytes)+')');
   Seek(F,G.DataOfs[Cur]+G.T[I].Ofs);
   If IOResult<>0 Then Fatal('positionnement impossible dans '+G.Files[Cur]);
   P:=G.T[I].Data;
   Remaining:=G.T[I].NBytes;
   While Remaining>0 do Begin
    Chunk:=1048576;
    If Remaining<Chunk Then Chunk:=Remaining;
    BlockRead(F,P^,Chunk,Got);
    If(IOResult<>0)or(Got<>Chunk)Then
     Fatal('lecture tronqu'+#130+'e du tenseur '+G.T[I].Name+
       ' (fichier incomplet ?)');
    Inc(P,Chunk);
    Dec(Remaining,Chunk);
    EngProg:=(Done+G.T[I].NBytes-Remaining)*1000 div(Tot+1);
    DosSleep(0);
    If(EngStop<>0)and EngAbortable Then EngAbort;
   End;
   Inc(Done,G.T[I].NBytes);
   If Verbose Then Begin
    If(Done*50 div(Tot+1))>Last Then Begin
     Last:=Done*50 div(Tot+1);
    End;
   End;
  End;
  Close(F);
  If IOResult<>0 Then;
 End;
End;

{ ------------------------------------------------------------------ }
{ Table de hachage chaine -> entier                                   }
{ ------------------------------------------------------------------ }

Type
 THash=Record
  Keys:TStrArray;
  Vals:TIntArray;
  Used:TBoolArray;
  Mask:LongInt;
  Count:LongInt;
 End;

Function HashStr(Const S:AnsiString):LongWord;
Var
 H:LongWord;
 I:LongInt;
Begin
 H:=2166136261;
 For I:=1 to Length(S)do Begin
  H:=H xor Ord(S[I]);
  H:=H*16777619;
 End;
 HashStr:=H;
End;

Procedure HInit(Var H:THash;N:LongInt);
Var
 Cap:LongInt;
Begin
 Cap:=1024;
 While Cap<N*2+16 do Cap:=Cap*2;
 SetLength(H.Keys,Cap);
 SetLength(H.Vals,Cap);
 SetLength(H.Used,Cap);
 FillChar(H.Used[0],Cap,0);
 H.Mask:=Cap-1;
 H.Count:=0;
End;

Procedure HGrow(Var H:THash);Forward;

Function HFind(Const H:THash;Const K:AnsiString):LongInt;
Var
 I:LongInt;
Begin
 HFind:=-1;
 If H.Mask=0 Then Exit;
 I:=HashStr(K)and H.Mask;
 While H.Used[I]do Begin
  If H.Keys[I]=K Then Begin HFind:=H.Vals[I];Exit;End;
  I:=(I+1)and H.Mask;
 End;
End;

Procedure HPutRaw(Var H:THash;Const K:AnsiString;V:LongInt);
Var
 I:LongInt;
Begin
 I:=HashStr(K)and H.Mask;
 While H.Used[I]do Begin
  If H.Keys[I]=K Then Begin H.Vals[I]:=V;Exit;End;
  I:=(I+1)and H.Mask;
 End;
 H.Used[I]:=True;
 H.Keys[I]:=K;
 H.Vals[I]:=V;
 Inc(H.Count);
End;

Procedure HGrow(Var H:THash);
Var
 Old:THash;
 I:LongInt;
Begin
 Old:=H;
 HInit(H,(Old.Mask+1));
 For I:=0 to Old.Mask do
  If Old.Used[I]Then HPutRaw(H,Old.Keys[I],Old.Vals[I]);
End;

Procedure HPut(Var H:THash;Const K:AnsiString;V:LongInt);
Begin
 If(H.Count+1)*2>H.Mask Then HGrow(H);
 HPutRaw(H,K,V);
End;

{ ------------------------------------------------------------------ }
{ Classification Unicode (approximation sans tables)                  }
{ ------------------------------------------------------------------ }

Function CpIsSpace(C:LongInt):Boolean;
Begin
 CpIsSpace:=((C>=9)and(C<=13))or(C=32)or(C=$85)or(C=$A0)or(C=$1680)or
            ((C>=$2000)and(C<=$200A))or(C=$2028)or(C=$2029)or(C=$202F)or
            (C=$205F)or(C=$3000);
End;

Function CpIsNumber(C:LongInt):Boolean;
Begin
 If C<128 Then CpIsNumber:=(C>=48)and(C<=57)
 Else CpIsNumber:=(C=$B2)or(C=$B3)or(C=$B9)or((C>=$BC)and(C<=$BE))or
   ((C>=$660)and(C<=$669))or((C>=$6F0)and(C<=$6F9))or((C>=$966)and(C<=$96F))or
   ((C>=$9E6)and(C<=$9EF))or((C>=$E50)and(C<=$E59))or((C>=$2070)and(C<=$2079))or
   ((C>=$2080)and(C<=$2089))or((C>=$2150)and(C<=$2189))or((C>=$2460)and(C<=$249B))or
   ((C>=$FF10)and(C<=$FF19))or((C>=$1D7CE)and(C<=$1D7FF));
End;

Function CpIsMark(C:LongInt):Boolean;
Begin
 CpIsMark:=((C>=$300)and(C<=$36F))or((C>=$483)and(C<=$489))or((C>=$591)and(C<=$5BD))or
           ((C>=$610)and(C<=$61A))or((C>=$64B)and(C<=$65F))or((C>=$900)and(C<=$903))or
           ((C>=$93A)and(C<=$94F))or((C>=$1AB0)and(C<=$1AFF))or((C>=$1DC0)and(C<=$1DFF))or
           ((C>=$20D0)and(C<=$20FF))or((C>=$FE00)and(C<=$FE0F))or((C>=$FE20)and(C<=$FE2F));
End;

Function CpIsLetter(C:LongInt):Boolean;
Begin
 If C<128 Then Begin
  CpIsLetter:=((C>=65)and(C<=90))or((C>=97)and(C<=122));
  Exit;
 End;
 If C<$C0 Then Begin
  CpIsLetter:=(C=$AA)or(C=$B5)or(C=$BA);
  Exit;
 End;
 If C<$370 Then Begin
  CpIsLetter:=(C<>$D7)and(C<>$F7)and not((C>=$2C2)and(C<=$2C5))and
    not((C>=$2D2)and(C<=$2DF))
              and not((C>=$300)and(C<=$36F));
  Exit;
 End;
 If CpIsMark(C)or CpIsNumber(C)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$2000)and(C<=$2BFF)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$2E00)and(C<=$2E7F)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$3000)and(C<=$3004)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$3008)and(C<=$3020)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$3030)and(C<=$3040)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FE30)and(C<=$FE6F)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FF00)and(C<=$FF0F)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FF1A)and(C<=$FF20)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FF3B)and(C<=$FF40)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FF5B)and(C<=$FF65)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$FFF0)and(C<=$FFFF)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$E000)and(C<=$F8FF)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$1F000)and(C<=$1FAFF)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$E0000)Then Begin CpIsLetter:=False;Exit;End;
 If(C>=$37E)and(C<=$385)Then Begin CpIsLetter:=C=$386;Exit;End;
 CpIsLetter:=True;
End;

Function CpIsPunct(C:LongInt):Boolean;
Begin
 If C<128 Then
  CpIsPunct:=(C in[33..35,37..42,44..47,58,59,63,64,91..93,95,123,125])
 Else CpIsPunct:=(C=$A1)or(C=$A7)or(C=$AB)or(C=$B6)or(C=$B7)or(C=$BB)or(C=$BF)or
   ((C>=$2010)and(C<=$2027))or((C>=$2030)and(C<=$205E))or((C>=$3001)and(C<=$3003))or
   ((C>=$3008)and(C<=$3011))or((C>=$FF01)and(C<=$FF03))or((C>=$FF05)and(C<=$FF0A))or
   ((C>=$FF0C)and(C<=$FF0F))or(C=$FF1A)or(C=$FF1B)or(C=$FF1F)or(C=$FF20);
End;

Function CpToLower(C:LongInt):LongInt;
Begin
 If(C>=65)and(C<=90)Then CpToLower:=C+32 Else CpToLower:=C;
End;

{ ------------------------------------------------------------------ }
{ Vocabulaire et tokeniseur                                           }
{ ------------------------------------------------------------------ }

Const
 VT_NONE=0;
 VT_SPM=1;
 VT_BPE=2;

 PRE_DEFAULT=0; PRE_LLAMA3=1; PRE_QWEN2=2; PRE_QWEN35=3; PRE_GPT2=4;
 PRE_SMOLLM=5; PRE_FALCON=6; PRE_DEEPSEEK_LLM=7; PRE_DEEPSEEK_CODER=8;
   PRE_BLOOM=9;
 PRE_VIKING=10;

Type
 TVocab=Record
  Model:AnsiString;
  PreName:AnsiString;
  VType:LongInt;
  PreType:LongInt;
  NTokens:LongInt;
  Text:TStrArray;
  Score:TSingleArray;
  Attr:TIntArray;
  TokHash:THash;
  MergeHash:THash;
  BOS,EOS,EOT,EOM,UNK,SEP,PAD,MASK,NL:LongInt;
  FimPre,FimSuf,FimMid,FimPad,FimRep,FimSep:LongInt;
  AddBOS,AddEOS,AddSep,AddSpacePrefix,RemoveExtraWs,EscapeWs,CleanSpaces,
    IgnoreMerges:Boolean;
  EOG:TBoolArray;
  Specials:TIntArray;
  ByteTok:Array[0..255]of LongInt;
  ChatTemplate:AnsiString;
  MaxTokLen:LongInt;
 End;

Var
 ByteToUniCp:Array[0..255]of LongInt;
 ByteToUniStr:Array[0..255]of AnsiString;
 UniToByteTab:Array[0..511]of LongInt;

Procedure InitByteUnicode;
Var
 B,N:LongInt;
Begin
 For B:=0 to 511 do UniToByteTab[B]:=-1;
 N:=0;
 For B:=0 to 255 do Begin
  If((B>=33)and(B<=126))or((B>=161)and(B<=172))or((B>=174)and(B<=255))Then
   ByteToUniCp[B]:=B
  Else Begin
   ByteToUniCp[B]:=256+N;
   Inc(N);
  End;
  ByteToUniStr[B]:=CpToUtf8(ByteToUniCp[B]);
  UniToByteTab[ByteToUniCp[B]]:=B;
 End;
End;

Function VocabTextToToken(Const V:TVocab;Const S:AnsiString):LongInt;
Begin
 VocabTextToToken:=HFind(V.TokHash,S);
End;

Function VocabByteToToken(Const V:TVocab;B:Byte):LongInt;
Var
 R:LongInt;
Begin
 R:=HFind(V.TokHash,'<0x'+HexStr2(B)+'>');
 If R<0 Then R:=HFind(V.TokHash,Chr(B));
 If R<0 Then R:=V.UNK;
 VocabByteToToken:=R;
End;

Function VocabIsEOG(Const V:TVocab;Tok:LongInt):Boolean;
Begin
 If(Tok<0)or(Tok>=V.NTokens)Then VocabIsEOG:=False
 Else VocabIsEOG:=V.EOG[Tok];
End;

Function VocabIsControl(Const V:TVocab;Tok:LongInt):Boolean;
Begin
 If(Tok<0)or(Tok>=V.NTokens)Then VocabIsControl:=False
 Else VocabIsControl:=(V.Attr[Tok]and TA_CONTROL)<>0;
End;

{ Convertit le texte d'un jeton BPE (octets encodes en unicode) vers les octets reels }
Function DecodeBpeText(Const S:AnsiString):AnsiString;
Var
 Cps,Offs:TIntArray;
 I,B:LongInt;
 R:AnsiString;
Begin
 Utf8ToCps(S,Cps,Offs);
 R:='';
 For I:=0 to High(Cps)do Begin
  If(Cps[I]>=0)and(Cps[I]<512)and(UniToByteTab[Cps[I]]>=0)Then
   R:=R+Chr(UniToByteTab[Cps[I]])
  Else Begin
   R:=R+'[UNK_BYTE_0x';
   For B:=Offs[I]+1 to Offs[I+1]do R:=R+LoStr(HexStr2(Ord(S[B])));
   R:=R+S+']';
  End;
 End;
 DecodeBpeText:=R;
End;

{ Equivalent de llama_token_to_piece }
Function TokenToPiece(Const
  V:TVocab;Tok:LongInt;Special:Boolean;LStrip:LongInt):AnsiString;
Var
 A:LongInt;
 R:AnsiString;
Begin
 TokenToPiece:='';
 If(Tok<0)or(Tok>=V.NTokens)Then Exit;
 A:=V.Attr[Tok];
 If(not Special)and((A and(TA_UNKNOWN or TA_CONTROL))<>0)Then Exit;
 R:='';
 If V.VType=VT_NONE Then Exit;
 If(A and(TA_UNKNOWN or TA_CONTROL or TA_USER_DEFINED))<>0 Then R:=V.Text[Tok]
 Else If(A and TA_NORMAL)<>0 Then Begin
  If(V.VType=VT_SPM)or V.EscapeWs Then R:=ReplaceAll(V.Text[Tok],#$E2#$96#$81,
    ' ')
  Else R:=DecodeBpeText(V.Text[Tok]);
 End
  Else If(A and TA_BYTE)<>0 Then Begin
   R:=V.Text[Tok];
   If(Length(R)=6)and(Copy(R,1,3)='<0x')and(R[6]='>')Then
    R:=Chr(HexVal(R[4])*16+HexVal(R[5]))
   Else R:='';
  End
  Else R:='';
 While(LStrip>0)and(R<>'')and(R[1]=' ')do Begin
  Delete(R,1,1);
  Dec(LStrip);
 End;
 TokenToPiece:=R;
End;

Function DetokenizeTokens(Const V:TVocab;Const
  Toks:TIntArray;Count:LongInt;Special:Boolean;
                          RemoveSpecial:Boolean):AnsiString;
Var
 I,Start,Fin:LongInt;
 R:AnsiString;
 RemoveSpace:Boolean;
Begin
 R:='';
 Start:=0;Fin:=Count;
 RemoveSpace:=V.AddSpacePrefix;
 If RemoveSpecial and V.AddBOS Then Begin
  If(Fin>0)and(Toks[0]=V.BOS)Then Begin RemoveSpace:=False;Inc(Start);End;
 End;
 If RemoveSpecial and V.AddEOS Then Begin
  If(Fin>Start)and(Toks[Fin-1]=V.EOS)Then Dec(Fin);
 End;
 For I:=Start to Fin-1 do Begin
  If RemoveSpace Then R:=R+TokenToPiece(V,Toks[I],Special,1)
                 Else R:=R+TokenToPiece(V,Toks[I],Special,0);
  RemoveSpace:=False;
 End;
 DetokenizeTokens:=R;
End;

{ --- pre-tokeniseur : decoupage en mots (portage de unicode_regex_split_custom_*) --- }

Type
 TWordList=Array of LongInt;   { longueurs successives en points de code }

Procedure WLAdd(Var W:TWordList;N:LongInt);
Var
 L:LongInt;
Begin
 If N<=0 Then Exit;
 L:=Length(W);
 SetLength(W,L+1);
 W[L]:=N;
End;

{ Applique le decoupeur `Kind` a chaque segment (liste des longueurs) }
Const
 SPL_GPT2=1; SPL_LLAMA3=2; SPL_QWEN2=3; SPL_QWEN35=4; SPL_DIGIT1=5; SPL_PUNCT=6;
 SPL_NUMS=7; SPL_DIG3=8; SPL_NL=9; SPL_SPL=10; SPL_SPP=11; SPL_CJK=12;
   SPL_ENDWS=13;
 SPL_DSPUNCT=14; SPL_BLOOM=15;

Function CpAt(Const Cps:TIntArray;Pos,Ini,Fin:LongInt):LongInt;
Begin
 If(Pos>=Ini)and(Pos<Fin)Then CpAt:=Cps[Pos]Else CpAt:=-1;
End;

Function IsDsP(C:LongInt):Boolean;
Begin
 IsDsP:=((C>=33)and(C<=47))or((C>=58)and(C<=126))or((C>=$FF01)and(C<=$FF0F))or
        ((C>=$FF1A)and(C<=$FF5E))or((C>=$2018)and(C<=$201F))or((C>=$3000)and(C<=$3002));
End;

Function IsBloomCh(C:LongInt):Boolean;
Begin
 IsBloomCh:=not(CpIsSpace(C)or(C=40)or(C=41)or(C=124)or(C=46)or(C=44)or(C=33)or(C=63)or
                (C=$2026)or(C=$3002)or(C=$FF0C)or(C=$3001)or(C=$964)or(C=$6D4)or(C=$60C));
End;

Function SplitSegment(Const Cps:TIntArray;Ini,Fin:LongInt;Kind:LongInt;Var
  Out:TWordList):LongInt;
Var
 Pos,PrevEnd,C,C2,CN,CNN,Ini2,NumWs,LastRN,T:LongInt;
 Skip:Boolean;
 Flags2Space,Flags2Letter,Flags2Num:Boolean;
 Q:LongInt;

 Procedure AddTok(E:LongInt);
 Begin
  If E>PrevEnd Then WLAdd(Out,E-PrevEnd);
  PrevEnd:=E;
 End;

 Function IsL(P:LongInt):Boolean;
 Var
  X:LongInt;
 Begin
  X:=CpAt(Cps,P,Ini,Fin);
  If X<0 Then IsL:=False
  Else If Kind=SPL_QWEN35 Then IsL:=CpIsLetter(X)or CpIsMark(X)
  Else IsL:=CpIsLetter(X);
 End;
 Function IsN(P:LongInt):Boolean;
 Var
  X:LongInt;
 Begin
  X:=CpAt(Cps,P,Ini,Fin);
  IsN:=(X>=0)and CpIsNumber(X);
 End;
 Function IsS(P:LongInt):Boolean;
 Var
  X:LongInt;
 Begin
  X:=CpAt(Cps,P,Ini,Fin);
  IsS:=(X>=0)and CpIsSpace(X);
 End;
 Function IsPunctLike(P:LongInt):Boolean;
 Var
  X:LongInt;
 Begin
  X:=CpAt(Cps,P,Ini,Fin);
  IsPunctLike:=(X>=0)and(CpIsPunct(X)or(X=36)or(X=43)or(X=60)or(X=61)or(X=62)or(X=94)or(X=124)or(X=126));
 End;
 Function IsOther(P:LongInt):Boolean;  { [^\s\p{L}\p{N}] avec drapeaux non nuls
   }
 Begin
  IsOther:=(CpAt(Cps,P,Ini,Fin)>=0)and not IsS(P)and not IsL(P)and not IsN(P);
 End;

Begin
 PrevEnd:=Ini;
 Pos:=Ini;
 SplitSegment:=0;
 If Kind in[SPL_NL,SPL_SPL,SPL_SPP,SPL_CJK,SPL_ENDWS,SPL_DSPUNCT,SPL_BLOOM]Then
   Begin
  While Pos<Fin do Begin
   Q:=0;
   Case Kind of
    SPL_NL:If(Cps[Pos]=10)or(Cps[Pos]=13)Then Q:=1;
    SPL_SPL:Begin
     If IsL(Pos)Then T:=Pos
     Else If IsS(Pos)and IsL(Pos+1)Then T:=Pos+1
     Else T:=-1;
     If T>=0 Then Begin
      Q:=T;
      While IsL(Q)do Inc(Q);
      Q:=Q-Pos;
     End;
    End;
    SPL_SPP:Begin
     If CpIsPunct(Cps[Pos])Then T:=Pos
     Else If IsS(Pos)and(Pos+1<Fin)and CpIsPunct(Cps[Pos+1])Then T:=Pos+1
     Else T:=-1;
     If T>=0 Then Begin
      Q:=T;
      While(Q<Fin)and CpIsPunct(Cps[Q])do Inc(Q);
      Q:=Q-Pos;
     End;
    End;
    SPL_CJK:Begin
     If((Cps[Pos]>=$4E00)and(Cps[Pos]<=$9FA5))or((Cps[Pos]>=$800)and(Cps[Pos]<=$4E00))or
        ((Cps[Pos]>=$AC00)and(Cps[Pos]<=$D7FF))Then Begin
      Q:=Pos;
      While(Q<Fin)and(((Cps[Q]>=$4E00)and(Cps[Q]<=$9FA5))or((Cps[Q]>=$800)and(Cps[Q]<=$4E00))or
        ((Cps[Q]>=$AC00)and(Cps[Q]<=$D7FF)))do Inc(Q);
      Q:=Q-Pos;
     End;
    End;
    SPL_ENDWS:Begin
     If IsS(Pos)Then Begin
      Q:=Pos;
      While IsS(Q)do Inc(Q);
      If Q=Fin Then Q:=Q-Pos Else Q:=0;
     End;
    End;
    SPL_DSPUNCT:Begin
     { \s?[!-/:-~???-??????-??????-??????-???]+ }
     If IsDsP(Cps[Pos])Then T:=Pos
     Else If IsS(Pos)and(Pos+1<Fin)and IsDsP(Cps[Pos+1])Then T:=Pos+1
     Else T:=-1;
     If T>=0 Then Begin
      Q:=T;
      While(Q<Fin)and IsDsP(Cps[Q])do Inc(Q);
      Q:=Q-Pos;
     End;
    End;
    SPL_BLOOM:Begin
     { ' ?[^(\s|.,!?'#226#128#166#227#128#130#239#188#140#227#128#129#224#165#164#219#148#216#140')]+' }
     If Cps[Pos]=32 Then T:=Pos+1 Else T:=Pos;
     If(T<Fin)and IsBloomCh(Cps[T])Then Begin
      Q:=T;
      While(Q<Fin)and IsBloomCh(Cps[Q])do Inc(Q);
      Q:=Q-Pos;
     End;
    End;
   End;
   If Q>0 Then Begin
    AddTok(Pos);Inc(Pos,Q);AddTok(Pos);
   End
    Else Inc(Pos);
  End;
  AddTok(Fin);
  Exit;
 End;
 Case Kind of
  SPL_DIGIT1:Begin
   While Pos<Fin do Begin
    If CpIsNumber(Cps[Pos])Then Begin
     AddTok(Pos);Inc(Pos);AddTok(Pos);
    End
     Else Inc(Pos);
   End;
   AddTok(Fin);
   Exit;
  End;
  SPL_NUMS:Begin
   While Pos<Fin do Begin
    If CpIsNumber(Cps[Pos])Then Begin
     AddTok(Pos);
     While(Pos<Fin)and CpIsNumber(Cps[Pos])do Inc(Pos);
     AddTok(Pos);
    End
     Else Inc(Pos);
   End;
   AddTok(Fin);
   Exit;
  End;
  SPL_PUNCT:Begin
   While Pos<Fin do Begin
    If IsPunctLike(Pos)Then Begin
     AddTok(Pos);
     While(Pos<Fin)and IsPunctLike(Pos)do Inc(Pos);
     AddTok(Pos);
    End
     Else Inc(Pos);
   End;
   AddTok(Fin);
   Exit;
  End;
  SPL_DIG3:Begin
   While Pos<Fin do Begin
    If(Pos+2<Fin)and(Cps[Pos]>=48)and(Cps[Pos]<=57)and(Cps[Pos+
      1]>=48)and(Cps[Pos+1]<=57)and
      (Cps[Pos+2]>=48)and(Cps[Pos+2]<=57)Then Begin
     AddTok(Pos);Inc(Pos,3);AddTok(Pos);
    End
     Else Inc(Pos);
   End;
   AddTok(Fin);
   Exit;
  End;
 End;
 { GPT2, LLAMA3, QWEN2, QWEN35 }
 While Pos<Fin do Begin
  C:=Cps[Pos];
  { contractions }
  If(C=39)and(Pos+1<Fin)Then Begin
   If Kind=SPL_GPT2 Then CN:=CpAt(Cps,Pos+1,Ini,Fin)Else CN:=CpToLower(CpAt(Cps,
     Pos+1,Ini,Fin));
   If(CN=Ord('s'))or(CN=Ord('t'))or(CN=Ord('m'))or(CN=Ord('d'))Then Begin
    AddTok(Pos+2);Pos:=PrevEnd;Continue;
   End;
   If Pos+2<Fin Then Begin
    If Kind=SPL_GPT2 Then CNN:=CpAt(Cps,Pos+2,Ini,Fin)Else
      CNN:=CpToLower(CpAt(Cps,Pos+2,Ini,Fin));
    If((CN=Ord('r'))and(CNN=Ord('e')))or((CN=Ord('v'))and(CNN=Ord('e')))or
       ((CN=Ord('l'))and(CNN=Ord('l')))Then Begin
     AddTok(Pos+3);Pos:=PrevEnd;Continue;
    End;
   End;
  End;
  If Kind=SPL_GPT2 Then Begin
   { <espace>?\p{L}+ }
   If C=32 Then Q:=Pos+1 Else Q:=Pos;
   If IsL(Q)Then Begin
    Pos:=Q;
    While IsL(Pos)do Inc(Pos);
    AddTok(Pos);Continue;
   End;
   If IsN(Q)Then Begin
    Pos:=Q;
    While IsN(Pos)do Inc(Pos);
    AddTok(Pos);Continue;
   End;
   If IsOther(Q)Then Begin
    Pos:=Q;
    While IsOther(Pos)do Inc(Pos);
    AddTok(Pos);Continue;
   End;
   NumWs:=0;
   While IsS(Pos+NumWs)do Inc(NumWs);
   If(NumWs>1)and(CpAt(Cps,Pos+NumWs,Ini,Fin)>=0)Then Begin
    Pos:=Pos+NumWs-1;AddTok(Pos);Continue;
   End;
   If NumWs>0 Then Begin
    Pos:=Pos+NumWs;AddTok(Pos);Continue;
   End;
   Inc(Pos);AddTok(Pos);
  End
  Else Begin
   { LLAMA3, QWEN2, QWEN35 : [^\r\n\p{L}\p{N}]?\p{L}+ }
   If not((C=13)or(C=10)or CpIsNumber(C))Then Begin
    If IsL(Pos)or IsL(Pos+1)Then Begin
     Inc(Pos);
     While IsL(Pos)do Inc(Pos);
     AddTok(Pos);Continue;
    End;
   End;
   If CpIsNumber(C)Then Begin
    If Kind=SPL_LLAMA3 Then Begin
     Ini2:=Pos;
     While IsN(Pos)do Begin
      Inc(Pos);
      If Pos-Ini2>=3 Then Begin AddTok(Pos);Ini2:=Pos;End;
     End;
     AddTok(Pos);
    End
     Else Begin
      Inc(Pos);AddTok(Pos);
     End;
    Continue;
   End;
   { <espace>?[^\s\p{L}\p{N}]+[\r\n]* }
   If C=32 Then Q:=Pos+1 Else Q:=Pos;
   If IsOther(Q)and not((Kind<>SPL_QWEN35)and False)Then Begin
    Pos:=Q;
    While IsOther(Pos)and(not((Kind=SPL_QWEN35)and CpIsMark(Cps[Pos])))do
      Inc(Pos);
    C2:=CpAt(Cps,Pos,Ini,Fin);
    While(C2=13)or(C2=10)do Begin Inc(Pos);C2:=CpAt(Cps,Pos,Ini,Fin);End;
    AddTok(Pos);Continue;
   End;
   NumWs:=0;LastRN:=0;
   While IsS(Pos+NumWs)do Begin
    C2:=CpAt(Cps,Pos+NumWs,Ini,Fin);
    If(C2=13)or(C2=10)Then LastRN:=Pos+NumWs+1;
    Inc(NumWs);
   End;
   If LastRN>0 Then Begin
    Pos:=LastRN;AddTok(Pos);Continue;
   End;
   If(NumWs>1)and(CpAt(Cps,Pos+NumWs,Ini,Fin)>=0)Then Begin
    Pos:=Pos+NumWs-1;AddTok(Pos);Continue;
   End;
   If NumWs>0 Then Begin
    Pos:=Pos+NumWs;AddTok(Pos);Continue;
   End;
   Inc(Pos);AddTok(Pos);
  End;
 End;
 AddTok(Fin);
End;

{ Decoupe le texte en mots selon la liste de decoupeurs }
Procedure PreTokenize(Const Text:AnsiString;Const Kinds:TIntArray;Var
  Words:TStrArray);
Var
 Cps,Offs:TIntArray;
 Cur,Nxt:TWordList;
 K,I,J,Start:LongInt;
Begin
 SetLength(Words,0);
 Utf8ToCps(Text,Cps,Offs);
 SetLength(Cur,1);
 Cur[0]:=Length(Cps);
 If Length(Cps)=0 Then Exit;
 For K:=0 to High(Kinds)do Begin
  SetLength(Nxt,0);
  Start:=0;
  For I:=0 to High(Cur)do Begin
   SplitSegment(Cps,Start,Start+Cur[I],Kinds[K],Nxt);
   Inc(Start,Cur[I]);
  End;
  Cur:=Nxt;
 End;
 Start:=0;
 For I:=0 to High(Cur)do Begin
  AddStr(Words,Copy(Text,Offs[Start]+1,Offs[Start+Cur[I]]-Offs[Start]));
  Inc(Start,Cur[I]);
 End;
End;

{ --- file de priorite binaire pour les fusions --- }

Type
 TBigram=Record
  Key:Double;       { plus petit = prioritaire }
  Left,Right:LongInt;
  Size:LongInt;
 End;
 TBigramHeap=Record
  A:Array of TBigram;
  N:LongInt;
 End;

Function BigramLess(Const X,Y:TBigram):Boolean;
Begin
 BigramLess:=(X.Key<Y.Key)or((X.Key=Y.Key)and(X.Left<Y.Left));
End;

Procedure HeapPush(Var H:TBigramHeap;Const B:TBigram);
Var
 I,P:LongInt;
Begin
 If H.N>=Length(H.A)Then SetLength(H.A,Length(H.A)*2+16);
 I:=H.N;Inc(H.N);
 H.A[I]:=B;
 While I>0 do Begin
  P:=(I-1)shr 1;
  If BigramLess(H.A[I],H.A[P])Then Begin
   H.A[I]:=H.A[P];H.A[P]:=B;
   I:=P;
  End
   Else Break;
 End;
End;

Function HeapPop(Var H:TBigramHeap):TBigram;
Var
 I,C:LongInt;
 Last:TBigram;
Begin
 HeapPop:=H.A[0];
 Dec(H.N);
 If H.N>0 Then Begin
  Last:=H.A[H.N];
  I:=0;
  While True do Begin
   C:=2*I+1;
   If C>=H.N Then Break;
   If(C+1<H.N)and BigramLess(H.A[C+1],H.A[C])Then Inc(C);
   If BigramLess(H.A[C],Last)Then Begin
    H.A[I]:=H.A[C];I:=C;
   End
    Else Break;
  End;
  H.A[I]:=Last;
 End;
End;

Type
 TSym=Record
  Off:LongInt;   { decalage 1-base dans le texte }
  N:LongInt;
  Prev,Next:LongInt;
 End;

{ Tokenisation SPM (identique a llm_tokenizer_spm_session) }
Procedure TokenizeSPM(Const V:TVocab;Const Text:AnsiString;Var
  Output:TIntArray);
Var
 Sym:Array of TSym;
 NS,Offs,Len,I:LongInt;
 Heap:TBigramHeap;
 B:TBigram;

 Procedure TryAdd(L,R:LongInt);
 Var
  Tk:LongInt;
  S:AnsiString;
  Bg:TBigram;
 Begin
  If(L<0)or(R<0)Then Exit;
  S:=Copy(Text,Sym[L].Off,Sym[L].N+Sym[R].N);
  Tk:=HFind(V.TokHash,S);
  If(Tk<0)or(Tk>=V.NTokens)Then Exit;
  Bg.Key:=-V.Score[Tk];
  Bg.Left:=L;Bg.Right:=R;Bg.Size:=Sym[L].N+Sym[R].N;
  HeapPush(Heap,Bg);
 End;

 Procedure Reseg(Const Sy:TSym);
 Var
  S:AnsiString;
  Tk,J:LongInt;
 Begin
  S:=Copy(Text,Sy.Off,Sy.N);
  Tk:=HFind(V.TokHash,S);
  If Tk>=0 Then Begin AddInt(Output,Tk);Exit;End;
  For J:=1 to Sy.N do AddInt(Output,VocabByteToToken(V,Ord(S[J])));
 End;

Begin
 NS:=0;
 SetLength(Sym,Length(Text)+1);
 Offs:=1;
 While Offs<=Length(Text)do Begin
  Len:=Utf8Len(Ord(Text[Offs]));
  If Offs+Len-1>Length(Text)Then Len:=Length(Text)-Offs+1;
  Sym[NS].Off:=Offs;Sym[NS].N:=Len;
  Sym[NS].Prev:=NS-1;
  Inc(Offs,Len);
  If Offs>Length(Text)Then Sym[NS].Next:=-1 Else Sym[NS].Next:=NS+1;
  Inc(NS);
 End;
 Heap.N:=0;SetLength(Heap.A,64);
 For I:=1 to NS-1 do TryAdd(I-1,I);
 While Heap.N>0 do Begin
  B:=HeapPop(Heap);
  If(Sym[B.Left].N=0)or(Sym[B.Right].N=0)or(Sym[B.Left].N+
    Sym[B.Right].N<>B.Size)Then Continue;
  Inc(Sym[B.Left].N,Sym[B.Right].N);
  Sym[B.Right].N:=0;
  Sym[B.Left].Next:=Sym[B.Right].Next;
  If Sym[B.Right].Next>=0 Then Sym[Sym[B.Right].Next].Prev:=B.Left;
  TryAdd(Sym[B.Left].Prev,B.Left);
  TryAdd(B.Left,Sym[B.Left].Next);
 End;
 If NS>0 Then Begin
  I:=0;
  While I<>-1 do Begin
   Reseg(Sym[I]);
   I:=Sym[I].Next;
  End;
 End;
End;

{ Tokenisation BPE d'un mot deja decoupe (octets -> unicode puis fusions) }
Procedure TokenizeBPEWord(Const V:TVocab;Const
  WordRaw:AnsiString;ByteEncode:Boolean;Var Output:TIntArray);
Var
 Word,S,Key:AnsiString;
 I,Tk,J,NS,Offs,Len,R:LongInt;
 Sym:Array of TSym;
 Heap:TBigramHeap;
 B:TBigram;

 Procedure TryAdd(L,Rg:LongInt);
 Var
  Rk:LongInt;
  Bg:TBigram;
 Begin
  If(L<0)or(Rg<0)Then Exit;
  Key:=Copy(Word,Sym[L].Off,Sym[L].N)+#1+Copy(Word,Sym[Rg].Off,Sym[Rg].N);
  Rk:=HFind(V.MergeHash,Key);
  If Rk<0 Then Exit;
  Bg.Key:=Rk;Bg.Left:=L;Bg.Right:=Rg;Bg.Size:=Sym[L].N+Sym[Rg].N;
  HeapPush(Heap,Bg);
 End;

Begin
 If ByteEncode Then Begin
  Word:='';
  For I:=1 to Length(WordRaw)do Word:=Word+ByteToUniStr[Ord(WordRaw[I])];
 End
  Else Word:=WordRaw;
 If Word='' Then Exit;
 If V.IgnoreMerges Then Begin
  Tk:=HFind(V.TokHash,Word);
  If Tk>=0 Then Begin AddInt(Output,Tk);Exit;End;
 End;
 NS:=0;
 SetLength(Sym,Length(Word)+1);
 Offs:=1;
 While Offs<=Length(Word)do Begin
  Len:=Utf8Len(Ord(Word[Offs]));
  If Offs+Len-1>Length(Word)Then Len:=Length(Word)-Offs+1;
  Sym[NS].Off:=Offs;Sym[NS].N:=Len;
  Sym[NS].Prev:=NS-1;
  Inc(Offs,Len);
  If Offs>Length(Word)Then Sym[NS].Next:=-1 Else Sym[NS].Next:=NS+1;
  Inc(NS);
 End;
 Heap.N:=0;SetLength(Heap.A,64);
 For I:=1 to NS-1 do TryAdd(I-1,I);
 While Heap.N>0 do Begin
  B:=HeapPop(Heap);
  If(Sym[B.Left].N=0)or(Sym[B.Right].N=0)or(Sym[B.Left].N+
    Sym[B.Right].N<>B.Size)Then Continue;
  Inc(Sym[B.Left].N,Sym[B.Right].N);
  Sym[B.Right].N:=0;
  Sym[B.Left].Next:=Sym[B.Right].Next;
  If Sym[B.Right].Next>=0 Then Sym[Sym[B.Right].Next].Prev:=B.Left;
  TryAdd(Sym[B.Left].Prev,B.Left);
  TryAdd(B.Left,Sym[B.Left].Next);
 End;
 I:=0;
 While I<>-1 do Begin
  If Sym[I].N>0 Then Begin
   S:=Copy(Word,Sym[I].Off,Sym[I].N);
   Tk:=HFind(V.TokHash,S);
   If Tk<0 Then Begin
    For J:=1 to Length(S)do Begin
     If ByteEncode Then R:=HFind(V.TokHash,Chr(Ord(S[J])))
     Else R:=HFind(V.TokHash,'<0x'+HexStr2(Ord(S[J]))+'>');
     If R>=0 Then AddInt(Output,R);
    End;
   End
    Else AddInt(Output,Tk);
  End;
  I:=Sym[I].Next;
 End;
End;

Type
 TFrag=Record
  IsTok:Boolean;
  Tok:LongInt;
  Txt:AnsiString;
 End;
 TFragArr=Array of TFrag;

Procedure FragAdd(Var A:TFragArr;Var N:LongInt;IsTok:Boolean;Tok:LongInt;Const
  Txt:AnsiString);
Begin
 If N>=Length(A)Then SetLength(A,Length(A)*2+8);
 A[N].IsTok:=IsTok;A[N].Tok:=Tok;A[N].Txt:=Txt;
 Inc(N);
End;

Var
 PreKinds:TIntArray;

{ Equivalent de llama_vocab::tokenize }
Function VocabTokenize(Const V:TVocab;Const Raw:AnsiString;AddSpecial,
  ParseSpecial:Boolean):TIntArray;
Var
 Out:TIntArray;
 Frags,NewF:TFragArr;
 NF,NN,I,J,K,P,Q:LongInt;
 Sp:LongInt;
 SpT:AnsiString;
 Txt:AnsiString;
 IsPrevSpecial:Boolean;
 Words:TStrArray;
 Kinds:TIntArray;
Begin
 SetLength(Out,0);
 NF:=0;
 SetLength(Frags,0);
 If Raw<>'' Then Begin
  FragAdd(Frags,NF,False,0,Raw);
  For K:=0 to High(V.Specials)do Begin
   Sp:=V.Specials[K];
   If(not ParseSpecial)and((V.Attr[Sp]and(TA_CONTROL or TA_UNKNOWN))<>0)Then
     Continue;
   SpT:=V.Text[Sp];
   If SpT='' Then Continue;
   NN:=0;
   SetLength(NewF,0);
   For I:=0 to NF-1 do Begin
    If Frags[I].IsTok Then Begin
     FragAdd(NewF,NN,True,Frags[I].Tok,'');
     Continue;
    End;
    Txt:=Frags[I].Txt;
    P:=1;
    While True do Begin
     Q:=PosFrom(SpT,Txt,P);
     If Q=0 Then Begin
      If P<=Length(Txt)Then FragAdd(NewF,NN,False,0,Copy(Txt,P,Length(Txt)-P+
        1));
      Break;
     End;
     If Q>P Then FragAdd(NewF,NN,False,0,Copy(Txt,P,Q-P));
     FragAdd(NewF,NN,True,Sp,'');
     P:=Q+Length(SpT);
    End;
   End;
   Frags:=NewF;NF:=NN;
  End;
 End;
 Case V.VType of
  VT_SPM:Begin
   IsPrevSpecial:=True;
   If AddSpecial and V.AddBOS and(V.BOS>=0)Then Begin
    AddInt(Out,V.BOS);IsPrevSpecial:=True;
   End;
   For I:=0 to NF-1 do Begin
    If not Frags[I].IsTok Then Begin
     Txt:=Frags[I].Txt;
     If V.AddSpacePrefix and IsPrevSpecial Then Txt:=' '+Txt;
     Txt:=ReplaceAll(Txt,' ',#$E2#$96#$81);
     TokenizeSPM(V,Txt,Out);
     IsPrevSpecial:=False;
    End
     Else Begin
      AddInt(Out,Frags[I].Tok);
      IsPrevSpecial:=True;
     End;
   End;
   If AddSpecial and V.AddEOS and(V.EOS>=0)Then AddInt(Out,V.EOS);
  End;
  VT_BPE:Begin
   If AddSpecial and V.AddBOS and(V.BOS>=0)Then AddInt(Out,V.BOS);
   For I:=0 to NF-1 do Begin
    If not Frags[I].IsTok Then Begin
     Txt:=Frags[I].Txt;
     If V.EscapeWs Then Txt:=ReplaceAll(Txt,' ',#$E2#$96#$81);
     PreTokenize(Txt,PreKinds,Words);
     For J:=0 to High(Words)do TokenizeBPEWord(V,Words[J],True,Out);
    End
     Else AddInt(Out,Frags[I].Tok);
   End;
   If AddSpecial and V.AddEOS and(V.EOS>=0)Then AddInt(Out,V.EOS);
  End;
 End;
 VocabTokenize:=Out;
End;

Procedure SetPreKinds(PreType:LongInt);
Begin
 SetLength(PreKinds,0);
 Case PreType of
  PRE_LLAMA3:AddInt(PreKinds,SPL_LLAMA3);
  PRE_QWEN2:AddInt(PreKinds,SPL_QWEN2);
  PRE_QWEN35:AddInt(PreKinds,SPL_QWEN35);
  PRE_GPT2:AddInt(PreKinds,SPL_GPT2);
  PRE_SMOLLM:Begin AddInt(PreKinds,SPL_DIGIT1);AddInt(PreKinds,SPL_GPT2);End;
  PRE_FALCON:Begin AddInt(PreKinds,SPL_PUNCT);AddInt(PreKinds,
    SPL_GPT2);AddInt(PreKinds,SPL_DIG3);End;
  PRE_DEEPSEEK_LLM:Begin
   AddInt(PreKinds,SPL_NL);AddInt(PreKinds,SPL_SPL);AddInt(PreKinds,
     SPL_DSPUNCT);
   AddInt(PreKinds,SPL_ENDWS);AddInt(PreKinds,SPL_CJK);AddInt(PreKinds,
     SPL_NUMS);
  End;
  PRE_DEEPSEEK_CODER:Begin
   AddInt(PreKinds,SPL_NL);AddInt(PreKinds,SPL_SPL);AddInt(PreKinds,SPL_SPP);
   AddInt(PreKinds,SPL_CJK);AddInt(PreKinds,SPL_DIGIT1);
  End;
  PRE_BLOOM:AddInt(PreKinds,SPL_BLOOM);
  PRE_VIKING:Begin AddInt(PreKinds,SPL_BLOOM);AddInt(PreKinds,SPL_DIGIT1);End;
  Else Begin
   AddInt(PreKinds,SPL_PUNCT);AddInt(PreKinds,SPL_GPT2);AddInt(PreKinds,
     SPL_NUMS);AddInt(PreKinds,SPL_DIG3);
  End;
 End;
End;

Function PreTypeFromName(Const N:AnsiString;Var Known:Boolean):LongInt;
Begin
 Known:=True;
 If(N='')or(N='default')Then PreTypeFromName:=PRE_DEFAULT
 Else
   If(N='llama3')or(N='llama-v3')or(N='llama-bpe')or(N='falcon3')or(N='falcon-'+
   'h1')or(N='pixtral')or
    (N='midm-2.0')or(N='lfm2')or(N='jina-v5-nano')or(N='dbrx')or(N='smaug-bp'+
      'e')or(N='chatglm-bpe')or
    (N='glm4')or(N='glm5')Then PreTypeFromName:=PRE_LLAMA3
 Else
   If(N='qwen2')or(N='deepseek-r1-qwen')or(N='kormo')or(N='f2llmv2')or(N='stab'+
   'lelm2')or(N='hunyuan')or
    (N='solar-open')or(N='megrez')Then PreTypeFromName:=PRE_QWEN2
 Else If N='qwen35' Then PreTypeFromName:=PRE_QWEN35
 Else
   If(N='gpt-2')or(N='phi-2')or(N='jina-es')or(N='jina-de')or(N='gigacha'+
   't')or(N='jina-v2-es')or
    (N='jina-v2-de')or(N='a.x-4.0')or(N='mellum')or(N='modern-bert')or(N='mp'+
      't')or(N='olmo')or(N='jais')or
    (N='trillion')or(N='granite-docling')or(N='exaone4')or(N='jina-v1-e'+
      'n')or(N='jina-v2-code')or
    (N='roberta-bpe')Then PreTypeFromName:=PRE_GPT2
 Else
   If(N='starcoder')or(N='refact')or(N='command-r')or(N='smollm')or(N='codeshe'+
   'll')or(N='exaone')or
    (N='minerva-7b')or(N='mellum2')Then PreTypeFromName:=PRE_SMOLLM
 Else If N='falcon' Then PreTypeFromName:=PRE_FALCON
 Else If(N='deepseek-llm')Then PreTypeFromName:=PRE_DEEPSEEK_LLM
 Else If(N='deepseek-coder')Then PreTypeFromName:=PRE_DEEPSEEK_CODER
 Else If(N='poro-chat')or(N='bloom')or(N='gpt3-finnish')Then
   PreTypeFromName:=PRE_BLOOM
 Else If N='viking' Then PreTypeFromName:=PRE_VIKING
 Else
   If(N='gpt-4o')or(N='llama4')or(N='kanana2')or(N='talkie')or(N='tekken')Then
   PreTypeFromName:=PRE_LLAMA3
 Else Begin
  Known:=False;
  PreTypeFromName:=PRE_DEFAULT;
 End;
End;

Procedure LoadVocab(Var V:TVocab;Const G:TGGUF);
Var
 TI,SI,YI,MI,I,J,K,P:LongInt;
 Known:Boolean;
 T:AnsiString;
 Tmp:TIntArray;
 N:LongInt;
 Cnt:LongInt;
 SpSet:TBoolArray;

 Function GetId(Const Key:AnsiString;Def:LongInt):LongInt;
 Var
  X:Int64;
 Begin
  X:=KVInt(G,Key,Def);
  If(X<0)or(X>=V.NTokens)Then Begin
   If KVHas(G,Key)and(X>=V.NTokens)Then
    LogWrn('avertissement : '+Key+' = '+IStr(X)+' hors vocabulaire, ignor'+#130+
      #10);
   If X>=V.NTokens Then GetId:=-1 Else GetId:=Def;
  End
   Else GetId:=X;
 End;

 Procedure MarkEog(Id:LongInt);
 Begin
  If(Id>=0)and(Id<V.NTokens)Then V.EOG[Id]:=True;
 End;

Begin
 V.Model:=KVStr(G,'tokenizer.ggml.model','');
 V.PreName:=KVStr(G,'tokenizer.ggml.pre','');
 V.ChatTemplate:=KVStr(G,'tokenizer.chat_template','');
 V.VType:=VT_NONE;
 V.BOS:=-1;V.EOS:=-1;V.EOT:=-1;V.EOM:=-1;V.UNK:=-1;V.SEP:=-1;V.PAD:=-1;V.MASK:=-1;V.NL:=-1;
 V.FimPre:=-1;V.FimSuf:=-1;V.FimMid:=-1;V.FimPad:=-1;V.FimRep:=-1;V.FimSep:=-1;
 V.AddBOS:=False;V.AddEOS:=False;V.AddSep:=False;V.AddSpacePrefix:=False;
 V.RemoveExtraWs:=False;V.EscapeWs:=True;V.CleanSpaces:=False;V.IgnoreMerges:=False;
 V.PreType:=PRE_DEFAULT;
 V.NTokens:=0;
 If(V.Model='no_vocab')or(V.Model='none')or(V.Model='')Then Begin
  Fatal('le mod'+#138+
    'le ne contient pas de vocabulaire (tokenizer.ggml.model absent)');
 End;
 TI:=KVFind(G,'tokenizer.ggml.tokens');
 If(TI<0)or(G.KV[TI].Typ<>GT_ARRAY)or(G.KV[TI].ArrTyp<>GT_STRING)Then
  Fatal('vocabulaire introuvable dans le fichier mod'+#138+
    'le (tokenizer.ggml.tokens)');
 V.NTokens:=Length(G.KV[TI].SA);
 If V.Model='llama' Then Begin
  V.VType:=VT_SPM;
  V.BOS:=1;V.EOS:=2;V.UNK:=0;
  V.AddSpacePrefix:=True;V.AddBOS:=True;V.AddEOS:=False;V.EscapeWs:=True;
 End
  Else If(V.Model='gpt2')Then Begin
   V.VType:=VT_BPE;
   V.BOS:=11;V.EOS:=11;
   V.AddSpacePrefix:=False;V.EscapeWs:=False;V.CleanSpaces:=True;
   V.PreType:=PreTypeFromName(V.PreName,Known);
   If V.PreName='' Then LogWrn('avertissement : pr'+#130+
     '-tokeniseur absent, utilisation de ''default'''+#10)
   Else If not Known Then
    LogWrn('avertissement : pr'+#130+'-tokeniseur inconnu ('+V.PreName+
      '), approximation utilis'+#130+'e'+#10);
   If(V.PreName='llama-bpe')or(V.PreName='llama3')Then V.IgnoreMerges:=True;
   If(V.PreName='tekken')or(V.PreName='gpt-4o')Then V.IgnoreMerges:=True;
   If(V.PreName='qwen2')Then V.IgnoreMerges:=False;
   MI:=KVFind(G,'tokenizer.ggml.merges');
   If MI<0 Then Fatal('fusions BPE introuvables dans le fichier mod'+#138+
     'le (tokenizer.ggml.merges)');
   HInit(V.MergeHash,Length(G.KV[MI].SA));
   For I:=0 to High(G.KV[MI].SA)do Begin
    T:=G.KV[MI].SA[I];
    P:=PosFrom(' ',T,2);
    If P>0 Then Begin
     HPut(V.MergeHash,Copy(T,1,P-1)+#1+Copy(T,P+1,Length(T)-P),I);
    End;
   End;
  End
  Else Fatal('type de tokeniseur non support'+#130+' : '+V.Model);
 V.IgnoreMerges:=KVInt(G,'tokenizer.ggml.ignore_merges',Ord(V.IgnoreMerges))<>0;
 SetPreKinds(V.PreType);
 { options }
 If KVHas(G,'tokenizer.ggml.add_space_prefix')Then
  V.AddSpacePrefix:=KVInt(G,'tokenizer.ggml.add_space_prefix',0)<>0;
 If KVHas(G,'tokenizer.ggml.remove_extra_whitespaces')Then
  V.RemoveExtraWs:=KVInt(G,'tokenizer.ggml.remove_extra_whitespaces',0)<>0;
 { jetons }
 SetLength(V.Text,V.NTokens);
 SetLength(V.Score,V.NTokens);
 SetLength(V.Attr,V.NTokens);
 SetLength(V.EOG,V.NTokens);
 FillChar(V.EOG[0],V.NTokens,0);
 HInit(V.TokHash,V.NTokens);
 SI:=KVFind(G,'tokenizer.ggml.scores');
 YI:=KVFind(G,'tokenizer.ggml.token_type');
 For I:=0 to V.NTokens-1 do Begin
  T:=G.KV[TI].SA[I];
  If T='' Then T:='[EMPTY_'+IStr(I)+']';
  V.Text[I]:=T;
  HPut(V.TokHash,T,I);
  If Length(T)>V.MaxTokLen Then V.MaxTokLen:=Length(T);
  If(SI>=0)and(I<Length(G.KV[SI].FA))Then V.Score[I]:=G.KV[SI].FA[I]
  Else If(SI>=0)and(I<Length(G.KV[SI].IA))Then V.Score[I]:=G.KV[SI].IA[I]
  Else V.Score[I]:=0;
  V.Attr[I]:=TA_NORMAL;
  If(YI>=0)and(I<Length(G.KV[YI].IA))Then Begin
   Case G.KV[YI].IA[I]of
    1:V.Attr[I]:=TA_NORMAL;
    2:V.Attr[I]:=TA_UNKNOWN;
    3:V.Attr[I]:=TA_CONTROL;
    4:V.Attr[I]:=TA_USER_DEFINED;
    5:V.Attr[I]:=TA_UNUSED;
    6:V.Attr[I]:=TA_BYTE;
    Else V.Attr[I]:=TA_UNDEFINED;
   End;
  End;
 End;
 { jetons octets }
 For I:=0 to 255 do V.ByteTok[I]:=-1;
 For I:=0 to 255 do Begin
  J:=HFind(V.TokHash,'<0x'+HexStr2(I)+'>');
  If J>=0 Then V.ByteTok[I]:=J;
 End;
 { identifiants speciaux }
 V.BOS:=GetId('tokenizer.ggml.bos_token_id',V.BOS);
 V.EOS:=GetId('tokenizer.ggml.eos_token_id',V.EOS);
 V.EOT:=GetId('tokenizer.ggml.eot_token_id',-1);
 V.EOM:=GetId('tokenizer.ggml.eom_token_id',-1);
 V.UNK:=GetId('tokenizer.ggml.unknown_token_id',V.UNK);
 V.SEP:=GetId('tokenizer.ggml.seperator_token_id',-1);
 V.PAD:=GetId('tokenizer.ggml.padding_token_id',-1);
 V.MASK:=GetId('tokenizer.ggml.mask_token_id',-1);
 V.FimPre:=GetId('tokenizer.ggml.fim_pre_token_id',-1);
 V.FimSuf:=GetId('tokenizer.ggml.fim_suf_token_id',-1);
 V.FimMid:=GetId('tokenizer.ggml.fim_mid_token_id',-1);
 V.FimPad:=GetId('tokenizer.ggml.fim_pad_token_id',-1);
 V.FimRep:=GetId('tokenizer.ggml.fim_rep_token_id',-1);
 V.FimSep:=GetId('tokenizer.ggml.fim_sep_token_id',-1);
 If KVHas(G,'tokenizer.ggml.add_bos_token')Then V.AddBOS:=KVInt(G,
   'tokenizer.ggml.add_bos_token',0)<>0;
 If KVHas(G,'tokenizer.ggml.add_eos_token')Then V.AddEOS:=KVInt(G,
   'tokenizer.ggml.add_eos_token',0)<>0;
 If KVHas(G,'tokenizer.ggml.add_sep_token')Then V.AddSep:=KVInt(G,
   'tokenizer.ggml.add_sep_token',0)<>0;
 { jetons de fin de generation (EOG) }
 For I:=0 to V.NTokens-1 do Begin
  T:=V.Text[I];
  If(T='<|eot_id|>')or(T='<|im_end|>')or(T='<|end|>')or(T='<|return|>')or(T='<'+
    '|call|>')or
    (T='<|flush|>')or(T='<|calls|>')or(T='<end_of_turn>')or(T='<|endoftext|'+
      '>')or(T='</s>')or
    (T='<|eom_id|>')or(T='<EOT>')or(T='_<EOT>')or(T='[EOT]')or(T='[EOS'+
      ']')or(T='<|end_of_text|>')or
    (T='<end_of_utterance>')or(T='<eos>')or(T='<turn|>')or(T='<|tool_response'+
      '>')or
    (T='<'#239#189#156'end'#226#150#129'of'#226#150#129'sentence'#239#189#156'>')or(T='[e~[')Then Begin
   V.EOG[I]:=True;
   V.Attr[I]:=V.Attr[I]or TA_CONTROL;
  End;
  If V.EOT<0 Then Begin
   If(T='<|eot_id|>')or(T='<|im_end|>')or(T='<|end|>')or(T='<end_of_turn'+
     '>')or(T='<|endoftext|>')or
     (T='<|end_of_text|>')or(T='<EOT>')or(T='_<EOT>')or(T='[EOT]')or(T='<end_o'+
       'f_utterance>')Then
    V.EOT:=I;
  End;
  If V.FimPre<0 Then
   If(T='<|fim_prefix|>')or(T='<fim-prefix>')or(T='<fim_prefix>')or(T='<PRE'+
     '>')or(T=#226#150#129'<PRE>')Then V.FimPre:=I;
  If V.FimSuf<0 Then
   If(T='<|fim_suffix|>')or(T='<fim-suffix>')or(T='<fim_suffix>')or(T='<SUF'+
     '>')or(T=#226#150#129'<SUF>')Then V.FimSuf:=I;
  If V.FimMid<0 Then
   If(T='<|fim_middle|>')or(T='<fim-middle>')or(T='<fim_middle>')or(T='<MID'+
     '>')or(T=#226#150#129'<MID>')Then V.FimMid:=I;
 End;
 MarkEog(V.EOS);MarkEog(V.EOT);MarkEog(V.EOM);
 MarkEog(V.FimPad);MarkEog(V.FimRep);MarkEog(V.FimSep);
 { jetons speciaux tries par longueur decroissante (tri par comptage) }
 Cnt:=0;
 For I:=0 to V.NTokens-1 do
  If(V.Attr[I]and(TA_CONTROL or TA_USER_DEFINED or TA_UNKNOWN))<>0 Then
    Inc(Cnt);
 SetLength(V.Specials,Cnt);
 SetLength(Tmp,V.MaxTokLen+2);
 For I:=0 to V.MaxTokLen+1 do Tmp[I]:=0;
 For I:=0 to V.NTokens-1 do
  If(V.Attr[I]and(TA_CONTROL or TA_USER_DEFINED or TA_UNKNOWN))<>0 Then
   Inc(Tmp[Length(V.Text[I])]);
 { positions de depart : longueurs les plus grandes d'abord }
 P:=0;
 For K:=V.MaxTokLen downto 0 do Begin
  J:=Tmp[K];Tmp[K]:=P;Inc(P,J);
 End;
 For I:=0 to V.NTokens-1 do
  If(V.Attr[I]and(TA_CONTROL or TA_USER_DEFINED or TA_UNKNOWN))<>0 Then Begin
   K:=Length(V.Text[I]);
   V.Specials[Tmp[K]]:=I;
   Inc(Tmp[K]);
  End;
 { jeton de saut de ligne }
 If V.VType=VT_SPM Then Begin
  V.NL:=V.ByteTok[10];
  If V.NL<0 Then V.NL:=V.PAD;
 End
  Else Begin
   Tmp:=VocabTokenize(V,#10,False,False);
   If Length(Tmp)>0 Then V.NL:=Tmp[0]Else V.NL:=V.PAD;
  End;
End;

{ ------------------------------------------------------------------ }
{ Modele : hyperparametres, tenseurs                                  }
{ ------------------------------------------------------------------ }

Const
 AR_LLAMA=1; AR_QWEN2=2; AR_QWEN3=3; AR_PHI3=4; AR_GEMMA=5; AR_GEMMA2=6;
 AR_GEMMA3=7; AR_GRANITE=8; AR_QWEN3MOE=9; AR_QWEN2MOE=10;

 RS_NONE=0; RS_LINEAR=1; RS_YARN=2; RS_LONGROPE=3;

Type
 TLayer=Record
  AttnNorm,FfnNorm,QNorm,KNorm,PostAttnNorm,PostFfnNorm:TSingleArray;
  Bq,Bk,Bv,Bo:TSingleArray;
  Wq,Wk,Wv,Wo,Wqkv,FfnGate,FfnUp,FfnDown:LongInt;
    { index dans G.T, -1 si absent }
  GateInp,GateExps,UpExps,DownExps:LongInt;
  GateInpShexp,GateShexp,UpShexp,DownShexp:LongInt;
  IsSWA:Boolean;
 End;

 TModel=Record
  G:TGGUF;
  V:TVocab;
  Arch:AnsiString;
  ArchId:LongInt;
  Name:AnsiString;
  NEmbd,NLayer,NHead,NHeadKV,NFF,HeadK,HeadV,NRot,NCtxTrain,NVocab:LongInt;
  NExpert,NExpertUsed,NFFExp,NFFShexp:LongInt;
  ExpertWScale:Single;
  NormEps:Single;
  RopeNeox:Boolean;
  RopeBase,RopeBaseSWA:Single;
  RopeScaleTrain,RopeScaleSWA:Single;
  RopeScalingType:LongInt;
  NCtxOrigYarn:LongInt;
  RopeAttnFactor:Single;
  YarnLogMul:Single;
  YarnExtFactor,YarnBetaFast,YarnBetaSlow:Single;
  EmbScale,ResidualScale,LogitScale,AttnScale:Single;
  AttnSoftCap,FinalSoftCap:Single;
  NSwa:LongInt;
  GeluFFN:Boolean;
  UseQKNorm:Boolean;
  TokEmbd,Output,OutputIdx:LongInt;
  OutputNorm:TSingleArray;
  OutputBias:TSingleArray;
  RopeFreqs,RopeLong,RopeShort:TSingleArray;
  Layers:Array of TLayer;
  FileType:AnsiString;
  NElements:Int64;
  NBytes:Int64;
 End;

Type
 TOverride=Record
  Key,Typ,Val:AnsiString;
 End;

Var
 KVOverrides:Array of TOverride;

Function LayerTensor(Const G:TGGUF;L:LongInt;Const Part:AnsiString):LongInt;
Begin
 LayerTensor:=FindTensor(G,'blk.'+IStr(L)+'.'+Part);
End;

Procedure LoadVec(Const G:TGGUF;Idx:LongInt;Var Dst:TSingleArray);
Var
 N:Int64;
Begin
 SetLength(Dst,0);
 If Idx<0 Then Exit;
 N:=TensorElems(G.T[Idx]);
 SetLength(Dst,N);
 If N>0 Then DequantRow(G.T[Idx].Typ,G.T[Idx].Data,@Dst[0],N);
End;

Function ArchIdFromName(Const A:AnsiString):LongInt;
Begin
 If A='llama' Then ArchIdFromName:=AR_LLAMA
 Else If A='qwen2' Then ArchIdFromName:=AR_QWEN2
 Else If A='qwen3' Then ArchIdFromName:=AR_QWEN3
 Else If A='qwen3moe' Then ArchIdFromName:=AR_QWEN3MOE
 Else If A='phi3' Then ArchIdFromName:=AR_PHI3
 Else If A='gemma' Then ArchIdFromName:=AR_GEMMA
 Else If A='gemma2' Then ArchIdFromName:=AR_GEMMA2
 Else If A='gemma3' Then ArchIdFromName:=AR_GEMMA3
 Else If A='granite' Then ArchIdFromName:=AR_GRANITE
 Else ArchIdFromName:=0;
End;

Function FileTypeName(Ft:LongInt):AnsiString;
Begin
 Case Ft of
  0:FileTypeName:='all F32';
  1:FileTypeName:='F16';
  2:FileTypeName:='Q4_0';
  3:FileTypeName:='Q4_1';
  7:FileTypeName:='Q8_0';
  8:FileTypeName:='Q5_0';
  9:FileTypeName:='Q5_1';
  10:FileTypeName:='Q2_K - Medium';
  11:FileTypeName:='Q3_K - Small';
  12:FileTypeName:='Q3_K - Medium';
  13:FileTypeName:='Q3_K - Large';
  14:FileTypeName:='Q4_K - Small';
  15:FileTypeName:='Q4_K - Medium';
  16:FileTypeName:='Q5_K - Small';
  17:FileTypeName:='Q5_K - Medium';
  18:FileTypeName:='Q6_K';
  25:FileTypeName:='IQ4_NL';
  30:FileTypeName:='IQ4_XS';
  32:FileTypeName:='BF16';
  Else FileTypeName:='inconnu';
 End;
End;

{ Detecte un nom de fichier de la forme xxx-00001-of-00003.gguf }
Function SplitFileNames(Const Path:AnsiString;Var Names:TStrArray):Boolean;
Var
 P,N,I:LongInt;
 Base,Pre:AnsiString;
 NumS:AnsiString;
 Cnt,Cur:Int64;
Begin
 SetLength(Names,1);
 Names[0]:=Path;
 SplitFileNames:=False;
 If not EndsWith(Path,'.gguf')Then Exit;
 Base:=Copy(Path,1,Length(Path)-5);
 P:=Length(Base)-12;     { -00001-of-00003 }
 If P<1 Then Exit;
 If(Copy(Base,P,1)<>'-')or(Copy(Base,P+6,4)<>'-of-')Then Exit;
 If not ParseInt(Copy(Base,P+1,5),Cur)Then Exit;
 If not ParseInt(Copy(Base,P+10,5),Cnt)Then Exit;
 If(Cnt<2)or(Cnt>9999)Then Exit;
 Pre:=Copy(Base,1,P-1);
 SetLength(Names,Cnt);
 For I:=1 to Cnt do Begin
  NumS:=IStr(I);
  While Length(NumS)<5 do NumS:='0'+NumS;
  Names[I-1]:=Pre+'-'+NumS+'-of-'+Copy(Base,P+10,5)+'.gguf';
 End;
 SplitFileNames:=True;
End;

Procedure LoadModelMeta(Const Path:AnsiString;Var M:TModel);
Var
 Names:TStrArray;
 I:LongInt;
Begin
 SetLength(M.G.KV,0);SetLength(M.G.T,0);
 SplitFileNames(Path,Names);
 M.G.Files:=Names;
 If not FileExistsP(Names[0])Then Fatal('le fichier mod'+#138+
   'le est introuvable : '+Names[0]);
 For I:=0 to High(Names)do Begin
  If not FileExistsP(Names[I])Then Fatal('fichier du mod'+#138+'le fractionn'+
    #130+' introuvable : '+Names[I]);
  ParseGGUFHeader(Names[I],I,M.G,I=0);
 End;
End;

Procedure LoadHParams(Var M:TModel);
Var
 A:AnsiString;
 G:^TGGUF;
 I:LongInt;
 Pat:Int64;
 ScaleT:AnsiString;
 RopeFactor:Double;
 TmpIdx:LongInt;
 Known:Boolean;
Begin
 G:=@M.G;
 M.Arch:=KVStr(G^,'general.architecture','');
 M.Name:=KVStr(G^,'general.name','');
 M.ArchId:=ArchIdFromName(M.Arch);
 If M.ArchId=0 Then
  Fatal('architecture de mod'+#138+'le non support'+#130+'e : '''+M.Arch+
    ''' (support'+#130+'es : llama, qwen2, qwen3, '+
        'qwen3moe, phi3, gemma, gemma2, gemma3, granite)');
 A:=M.Arch+'.';
 M.NCtxTrain:=KVInt(G^,A+'context_length',0);
 M.NEmbd:=KVInt(G^,A+'embedding_length',0);
 M.NLayer:=KVInt(G^,A+'block_count',0);
 If(M.NEmbd<=0)or(M.NLayer<=0)Then Fatal('m'+#130+'tadonn'+#130+'es du mod'+
   #138+'le invalides (embedding_length/block_count)');
 M.NFF:=KVIntAt(G^,A+'feed_forward_length',0,0);
 M.NHead:=KVIntAt(G^,A+'attention.head_count',0,0);
 If M.NHead<=0 Then Fatal('m'+#130+'tadonn'+#130+'e '+A+
   'attention.head_count absente');
 M.NHeadKV:=KVIntAt(G^,A+'attention.head_count_kv',0,M.NHead);
 If M.NHeadKV<=0 Then M.NHeadKV:=M.NHead;
 M.NormEps:=KVFloat(G^,A+'attention.layer_norm_rms_epsilon',1e-6);
 M.HeadK:=KVInt(G^,A+'attention.key_length',M.NEmbd div M.NHead);
 M.HeadV:=KVInt(G^,A+'attention.value_length',M.HeadK);
 M.NRot:=KVInt(G^,A+'rope.dimension_count',M.HeadK);
 M.NExpert:=KVInt(G^,A+'expert_count',0);
 M.NExpertUsed:=KVInt(G^,A+'expert_used_count',0);
 M.NFFExp:=KVInt(G^,A+'expert_feed_forward_length',M.NFF);
 M.NFFShexp:=KVInt(G^,A+'expert_shared_feed_forward_length',0);
 M.ExpertWScale:=KVFloat(G^,A+'expert_weights_scale',0);
 M.RopeBase:=KVFloat(G^,A+'rope.freq_base',10000.0);
 M.RopeBaseSWA:=KVFloat(G^,A+'rope.freq_base_swa',10000.0);
 M.NCtxOrigYarn:=KVInt(G^,A+'rope.scaling.original_context_length',M.NCtxTrain);
 ScaleT:=KVStr(G^,A+'rope.scaling.type','linear');
 If ScaleT='none' Then M.RopeScalingType:=RS_NONE
 Else If ScaleT='yarn' Then M.RopeScalingType:=RS_YARN
 Else If ScaleT='longrope' Then M.RopeScalingType:=RS_LONGROPE
 Else M.RopeScalingType:=RS_LINEAR;
 RopeFactor:=KVFloat(G^,A+'rope.scaling.factor',0);
 If RopeFactor=0 Then RopeFactor:=KVFloat(G^,A+'rope.scale_linear',0);
 If RopeFactor=0 Then M.RopeScaleTrain:=1.0 Else
   M.RopeScaleTrain:=1.0/RopeFactor;
 M.RopeScaleSWA:=1.0;
 M.RopeAttnFactor:=KVFloat(G^,A+'rope.scaling.attn_factor',1.0);
 M.YarnLogMul:=KVFloat(G^,A+'rope.scaling.yarn_log_multiplier',0);
 M.YarnExtFactor:=-1;
 M.YarnBetaFast:=32;M.YarnBetaSlow:=1;
 M.EmbScale:=1;M.ResidualScale:=1;M.LogitScale:=0;M.AttnScale:=0;
 M.AttnSoftCap:=0;M.FinalSoftCap:=0;
 M.NSwa:=0;
 M.GeluFFN:=False;
 M.UseQKNorm:=False;
 M.RopeNeox:=True;
 Case M.ArchId of
  AR_LLAMA:M.RopeNeox:=False;
  AR_GRANITE:Begin
   M.RopeNeox:=False;
   M.EmbScale:=KVFloat(G^,A+'embedding_scale',0);
   If M.EmbScale=0 Then M.EmbScale:=1;
   M.ResidualScale:=KVFloat(G^,A+'residual_scale',0);
   If M.ResidualScale=0 Then M.ResidualScale:=1;
   M.LogitScale:=KVFloat(G^,A+'logit_scale',0);
   M.AttnScale:=KVFloat(G^,A+'attention.scale',0);
  End;
  AR_QWEN3,AR_QWEN3MOE:M.UseQKNorm:=True;
  AR_GEMMA,AR_GEMMA2,AR_GEMMA3:Begin
   M.GeluFFN:=True;
   M.EmbScale:=Sqrt(M.NEmbd);
  End;
 End;
 If M.ArchId in[AR_GEMMA2,AR_GEMMA3]Then Begin
  M.NSwa:=KVInt(G^,A+'attention.sliding_window',0);
  If M.ArchId=AR_GEMMA2 Then Begin
   If M.NSwa=0 Then M.NSwa:=4096;
   M.AttnSoftCap:=KVFloat(G^,A+'attn_logit_softcapping',0);
   M.FinalSoftCap:=KVFloat(G^,A+'final_logit_softcapping',0);
   Pat:=2;
  End
   Else Begin
    M.FinalSoftCap:=KVFloat(G^,A+'final_logit_softcapping',0);
    Pat:=6;
    M.UseQKNorm:=True;
   End;
  Pat:=KVInt(G^,A+'attention.sliding_window_pattern',Pat);
  SetLength(M.Layers,M.NLayer);
  For I:=0 to M.NLayer-1 do Begin
   If M.NSwa>0 Then Begin
    If Pat=0 Then M.Layers[I].IsSWA:=True
    Else M.Layers[I].IsSWA:=(I mod Pat)<(Pat-1);
   End
    Else M.Layers[I].IsSWA:=False;
  End;
  { echelle d'attention }
  If((M.ArchId=AR_GEMMA2)and(M.NLayer=46))or((M.ArchId=AR_GEMMA3)and(M.NLayer=62))Then
   M.AttnScale:=1.0/Sqrt(M.NEmbd div M.NHead)
  Else M.AttnScale:=1.0/Sqrt(M.HeadK);
 End
  Else Begin
   SetLength(M.Layers,M.NLayer);
   For I:=0 to M.NLayer-1 do M.Layers[I].IsSWA:=False;
  End;
 If(M.ArchId=AR_PHI3)and(M.NSwa>0)Then M.NSwa:=0;
End;

{ Associe les tenseurs de chaque couche }
Procedure BindTensors(Var M:TModel);
Var
 I:LongInt;
 G:^TGGUF;
 Idx:LongInt;
 NV:LongInt;

 Procedure Need(Idx:LongInt;Const Name:AnsiString);
 Begin
  If Idx<0 Then Fatal('tenseur manquant dans le mod'+#138+'le : '+Name);
  If not TypeSupported(G^.T[Idx].Typ)Then
   Fatal('le tenseur '+Name+' utilise un type de quantification non support'+
     #130+' ('+TypeName(G^.T[Idx].Typ)+')');
 End;

 Function Pref(L:LongInt;Const Part:AnsiString):LongInt;
 Begin
  Pref:=LayerTensor(G^,L,Part);
 End;

Begin
 G:=@M.G;
 M.TokEmbd:=FindTensor(G^,'token_embd.weight');
 Need(M.TokEmbd,'token_embd.weight');
 M.Output:=FindTensor(G^,'output.weight');
 If M.Output<0 Then M.Output:=M.TokEmbd;
 Idx:=FindTensor(G^,'output_norm.weight');
 Need(Idx,'output_norm.weight');
 LoadVec(G^,Idx,M.OutputNorm);
 LoadVec(G^,FindTensor(G^,'output.bias'),M.OutputBias);
 LoadVec(G^,FindTensor(G^,'rope_freqs.weight'),M.RopeFreqs);
 LoadVec(G^,FindTensor(G^,'rope_factors_long.weight'),M.RopeLong);
 LoadVec(G^,FindTensor(G^,'rope_factors_short.weight'),M.RopeShort);
 M.NVocab:=G^.T[M.TokEmbd].Ne[1];
 If M.V.NTokens<>M.NVocab Then Begin
  LogWrn('avertissement : taille du vocabulaire ('+IStr(M.V.NTokens)+') diff'+
    #130+'rente de token_embd ('+
         IStr(M.NVocab)+')'+#10);
  If M.NVocab>M.V.NTokens Then M.NVocab:=M.V.NTokens;
 End;
 For I:=0 to M.NLayer-1 do Begin
  With M.Layers[I]do Begin
   Idx:=Pref(I,'attn_norm.weight');Need(Idx,'blk.'+IStr(I)+'.attn_norm.weight');
   LoadVec(G^,Idx,AttnNorm);
   Idx:=Pref(I,'ffn_norm.weight');
   LoadVec(G^,Idx,FfnNorm);
   LoadVec(G^,Pref(I,'attn_q_norm.weight'),QNorm);
   LoadVec(G^,Pref(I,'attn_k_norm.weight'),KNorm);
   LoadVec(G^,Pref(I,'post_attention_norm.weight'),PostAttnNorm);
   LoadVec(G^,Pref(I,'post_ffw_norm.weight'),PostFfnNorm);
   LoadVec(G^,Pref(I,'attn_q.bias'),Bq);
   LoadVec(G^,Pref(I,'attn_k.bias'),Bk);
   LoadVec(G^,Pref(I,'attn_v.bias'),Bv);
   LoadVec(G^,Pref(I,'attn_output.bias'),Bo);
   Wqkv:=Pref(I,'attn_qkv.weight');
   Wq:=Pref(I,'attn_q.weight');
   Wk:=Pref(I,'attn_k.weight');
   Wv:=Pref(I,'attn_v.weight');
   If Wqkv<0 Then Begin
    Need(Wq,'blk.'+IStr(I)+'.attn_q.weight');
    Need(Wk,'blk.'+IStr(I)+'.attn_k.weight');
    Need(Wv,'blk.'+IStr(I)+'.attn_v.weight');
   End
    Else Need(Wqkv,'blk.'+IStr(I)+'.attn_qkv.weight');
   Wo:=Pref(I,'attn_output.weight');Need(Wo,'blk.'+IStr(I)+
     '.attn_output.weight');
   If Length(FfnNorm)=0 Then Fatal('tenseur manquant dans le mod'+#138+
     'le : blk.'+IStr(I)+'.ffn_norm.weight');
   FfnGate:=Pref(I,'ffn_gate.weight');
   FfnUp:=Pref(I,'ffn_up.weight');
   FfnDown:=Pref(I,'ffn_down.weight');
   GateInp:=Pref(I,'ffn_gate_inp.weight');
   GateExps:=Pref(I,'ffn_gate_exps.weight');
   UpExps:=Pref(I,'ffn_up_exps.weight');
   DownExps:=Pref(I,'ffn_down_exps.weight');
   GateInpShexp:=Pref(I,'ffn_gate_inp_shexp.weight');
   GateShexp:=Pref(I,'ffn_gate_shexp.weight');
   UpShexp:=Pref(I,'ffn_up_shexp.weight');
   DownShexp:=Pref(I,'ffn_down_shexp.weight');
   If GateInp>=0 Then Begin
    Need(UpExps,'blk.'+IStr(I)+'.ffn_up_exps.weight');
    Need(DownExps,'blk.'+IStr(I)+'.ffn_down_exps.weight');
    Need(GateExps,'blk.'+IStr(I)+'.ffn_gate_exps.weight');
    If M.NExpert=0 Then M.NExpert:=G^.T[GateInp].Ne[1];
    If M.NExpertUsed=0 Then M.NExpertUsed:=2;
    If M.NFFExp=0 Then M.NFFExp:=G^.T[GateExps].Ne[1];
   End
    Else Begin
     Need(FfnUp,'blk.'+IStr(I)+'.ffn_up.weight');
     Need(FfnDown,'blk.'+IStr(I)+'.ffn_down.weight');
     If FfnGate<0 Then Begin
      { gate+up fusionnes (phi3) }
     End
      Else Need(FfnGate,'blk.'+IStr(I)+'.ffn_gate.weight');
     If M.NFF=0 Then M.NFF:=G^.T[FfnDown].Ne[0];
    End;
  End;
 End;
End;

Procedure ModelCountSize(Var M:TModel);
Var
 I:LongInt;
Begin
 M.NElements:=0;M.NBytes:=0;
 For I:=0 to High(M.G.T)do Begin
  Inc(M.NElements,TensorElems(M.G.T[I]));
  Inc(M.NBytes,M.G.T[I].NBytes);
 End;
End;

Function ModelDominantType(Const M:TModel):AnsiString;
Var
 Cnt:Array[0..63]of Int64;
 I,Best:LongInt;
Begin
 For I:=0 to 63 do Cnt[I]:=0;
 For I:=0 to High(M.G.T)do
  If(M.G.T[I].Typ>=0)and(M.G.T[I].Typ<64)and(M.G.T[I].NDims>=2)Then
    Inc(Cnt[M.G.T[I].Typ]);
 Best:=0;
 For I:=0 to 63 do If Cnt[I]>Cnt[Best]Then Best:=I;
 ModelDominantType:=TypeName(Best);
End;

Function ModelHasChatTemplate(Const M:TModel):Boolean;
Begin
 ModelHasChatTemplate:=M.V.ChatTemplate<>'';
End;

Procedure PrintModelInfo(Const M:TModel);
Var
 I:LongInt;
Begin
 LogOut(4,'print_info: arch             = '+M.Arch+#10);
 LogOut(4,'print_info: n_ctx_train      = '+IStr(M.NCtxTrain)+#10);
 LogOut(4,'print_info: n_embd           = '+IStr(M.NEmbd)+#10);
 LogOut(4,'print_info: n_layer          = '+IStr(M.NLayer)+#10);
 LogOut(4,'print_info: n_head           = '+IStr(M.NHead)+#10);
 LogOut(4,'print_info: n_head_kv        = '+IStr(M.NHeadKV)+#10);
 LogOut(4,'print_info: n_rot            = '+IStr(M.NRot)+#10);
 LogOut(4,'print_info: n_embd_head_k    = '+IStr(M.HeadK)+#10);
 LogOut(4,'print_info: n_embd_head_v    = '+IStr(M.HeadV)+#10);
 LogOut(4,'print_info: n_ff             = '+IStr(M.NFF)+#10);
 If M.NExpert>0 Then Begin
  LogOut(4,'print_info: n_expert         = '+IStr(M.NExpert)+#10);
  LogOut(4,'print_info: n_expert_used    = '+IStr(M.NExpertUsed)+#10);
 End;
 LogOut(4,'print_info: f_norm_rms_eps   = '+FStr(M.NormEps*1.0e5,3)+'e-05'+#10);
 LogOut(4,'print_info: freq_base_train  = '+FStr(M.RopeBase,1)+#10);
 LogOut(4,'print_info: freq_scale_train = '+FStr(M.RopeScaleTrain,3)+#10);
 LogOut(4,'print_info: n_vocab          = '+IStr(M.V.NTokens)+#10);
 LogOut(4,'print_info: file format      = GGUF V'+IStr(M.G.Version)+#10);
 LogOut(4,'print_info: file type        = '+ModelDominantType(M)+#10);
 LogOut(4,'print_info: file size        = '+HumanBytes(M.NBytes)+' ('+
   FStr(M.NBytes*8.0/(M.NElements+1),2)+' BPW)'+#10);
 LogOut(4,'print_info: general.name     = '+M.Name+#10);
 If M.V.BOS>=0 Then LogOut(4,'print_info: BOS token        = '+IStr(M.V.BOS)+
   ' '''+M.V.Text[M.V.BOS]+''''+#10);
 If M.V.EOS>=0 Then LogOut(4,'print_info: EOS token        = '+IStr(M.V.EOS)+
   ' '''+M.V.Text[M.V.EOS]+''''+#10);
 If M.V.EOT>=0 Then LogOut(4,'print_info: EOT token        = '+IStr(M.V.EOT)+
   ' '''+M.V.Text[M.V.EOT]+''''+#10);
 If M.V.UNK>=0 Then LogOut(4,'print_info: UNK token        = '+IStr(M.V.UNK)+
   ' '''+M.V.Text[M.V.UNK]+''''+#10);
 If M.V.PAD>=0 Then LogOut(4,'print_info: PAD token        = '+IStr(M.V.PAD)+
   ' '''+M.V.Text[M.V.PAD]+''''+#10);
 If M.V.NL>=0 Then LogOut(4,'print_info: LF token         = '+IStr(M.V.NL)+#10);
 For I:=0 to M.V.NTokens-1 do
  If M.V.EOG[I]Then LogOut(4,'print_info: EOG token        = '+IStr(I)+' '''+
    M.V.Text[I]+''''+#10);
End;

Procedure ApplyKVOverrides(Var G:TGGUF);
Var
 I,K:LongInt;
 V:Int64;
 F:Double;
Begin
 For I:=0 to High(KVOverrides)do Begin
  K:=KVFind(G,KVOverrides[I].Key);
  If K<0 Then Begin
   K:=Length(G.KV);
   SetLength(G.KV,K+1);
   G.KV[K].Key:=KVOverrides[I].Key;
   G.KV[K].N:=0;G.KV[K].ArrTyp:=0;
  End;
  G.KV[K].SA:=Nil;G.KV[K].IA:=Nil;G.KV[K].FA:=Nil;
  G.KV[K].I:=0;G.KV[K].F:=0;G.KV[K].S:='';
  If KVOverrides[I].Typ='int' Then Begin
   G.KV[K].Typ:=GT_INT64;
   If ParseInt(KVOverrides[I].Val,V)Then G.KV[K].I:=V;
   G.KV[K].F:=G.KV[K].I;
  End
   Else If KVOverrides[I].Typ='float' Then Begin
    G.KV[K].Typ:=GT_FLOAT64;
    If ParseFloat(KVOverrides[I].Val,F)Then G.KV[K].F:=F;
    G.KV[K].I:=Trunc(G.KV[K].F);
   End
   Else If KVOverrides[I].Typ='bool' Then Begin
    G.KV[K].Typ:=GT_BOOL;
    If(LoStr(KVOverrides[I].Val)='true')or(KVOverrides[I].Val='1')Then
      G.KV[K].I:=1;
    G.KV[K].F:=G.KV[K].I;
   End
   Else Begin
    G.KV[K].Typ:=GT_STRING;
    G.KV[K].S:=KVOverrides[I].Val;
   End;
 End;
End;

Procedure LoadModel(Const Path:AnsiString;Var M:TModel;Verbose:Boolean);
Var
 T0:Int64;
Begin
 T0:=NowMs;
 LoadModelMeta(Path,M);
 ApplyKVOverrides(M.G);
 LoadHParams(M);
 LoadVocab(M.V,M.G);
 LogOut(4,'llama_model_loader: chargement de '+IStr(Length(M.G.T))+
   ' tenseurs depuis '+Path+#10);
 LoadTensorData(M.G,Verbose);
 ModelCountSize(M);
 BindTensors(M);
 If M.NCtxTrain<=0 Then M.NCtxTrain:=4096;
 PrintModelInfo(M);
 LogOut(4,'load_tensors: mod'+#138+'le charg'+#130+' en '+IStr(NowMs-T0)+' ms'+
   #10);
End;

{ ------------------------------------------------------------------ }
{ Noyaux de calcul                                                    }
{ ------------------------------------------------------------------ }

Type
 TCtx=Record
  NCtx,NBatch:LongInt;
  KC,VC:Array of PSingle;
  NPast:LongInt;
  X,XN,Q,Kb,Vb,AO,OB,FG,FU,QKV,Logits,Scores,W4,Hid,Acc,RL,RopeCs,RopeCsS,
    Tmp:PSingle;
  QD,KD,VD,AOD,MaxFF:LongInt;
  FreqBase,FreqScale,ExtFactor,AttnFactor,BetaFast,BetaSlow:Single;
  CorrLo,CorrHi:Single;
  Factors:PSingle;
  NCtxOrig:LongInt;
  ScalingType:LongInt;
  UseSWA:Boolean;
  NThreads:LongInt;
  KVBytes:Int64;
 End;

 TRopeOpts=Record
  Base,Scale:Single;           { 0 = valeur du modele }
  ScalingType:LongInt;         { -1 = valeur du modele }
  OrigCtx:LongInt;
  ExtFactor,AttnFactor,BetaFast,BetaSlow:Single;   { <0 = valeur du modele }
 End;

Procedure Dot4(W0,W1,W2,W3,X:PSingle;K:LongInt;R:PSingle);
Var
 I:LongInt;
 A0,A1,A2,A3,B0,B1,B2,B3,X0,X1:Single;
Begin
 A0:=0;A1:=0;A2:=0;A3:=0;B0:=0;B1:=0;B2:=0;B3:=0;
 I:=0;
 While I<K-1 do Begin
  X0:=X[I];X1:=X[I+1];
  A0:=A0+W0[I]*X0;B0:=B0+W0[I+1]*X1;
  A1:=A1+W1[I]*X0;B1:=B1+W1[I+1]*X1;
  A2:=A2+W2[I]*X0;B2:=B2+W2[I+1]*X1;
  A3:=A3+W3[I]*X0;B3:=B3+W3[I+1]*X1;
  Inc(I,2);
 End;
 If I<K Then Begin
  X0:=X[I];
  A0:=A0+W0[I]*X0;A1:=A1+W1[I]*X0;A2:=A2+W2[I]*X0;A3:=A3+W3[I]*X0;
 End;
 R[0]:=A0+B0;R[1]:=A1+B1;R[2]:=A2+B2;R[3]:=A3+B3;
End;

Function Dot1(W,X:PSingle;K:LongInt):Single;
Var
 I:LongInt;
 A,B,C,D:Single;
Begin
 A:=0;B:=0;C:=0;D:=0;
 I:=0;
 While I<K-3 do Begin
  A:=A+W[I]*X[I];B:=B+W[I+1]*X[I+1];C:=C+W[I+2]*X[I+2];D:=D+W[I+3]*X[I+3];
  Inc(I,4);
 End;
 While I<K do Begin A:=A+W[I]*X[I];Inc(I);End;
 Dot1:=(A+B)+(C+D);
End;

{ ------------------------------------------------------------------ }
{ Produits scalaires entiers (activations quantifiees Q8_0 / Q8_K,    }
{ comme ggml_vec_dot_*_q8_*)                                          }
{ ------------------------------------------------------------------ }

Const
 XQ0Stride=36;     { Single d + 32 x Int8 }
 XQKStride=292;    { Single d + 256 x Int8 + 16 x Int16 (bsums) }

Var
 NoIntDot:Boolean=False;
 XQBuf:PByte=Nil;
 XQBufSize:Int64=0;

Function XQRowBytes(IT,K:LongInt):Int64;
Begin
 If IT=1 Then XQRowBytes:=Int64(K shr 5)*XQ0Stride
  Else XQRowBytes:=Int64(K shr 8)*XQKStride;
End;

Function IntDotType(T:LongInt;K:LongInt):LongInt;
  { 0 = non, 1 = Q8_0, 2 = Q8_K }
Begin
 IntDotType:=0;
 If NoIntDot Then Exit;
 Case T of
  TY_Q4_0,TY_Q5_0,TY_Q8_0:If(K and 31)=0 Then IntDotType:=1;
  TY_Q4_K,TY_Q5_K,TY_Q6_K:If(K and 255)=0 Then IntDotType:=2;
 End;
End;

Procedure QuantRowQ8_0(X:PSingle;Dst:PByte;K:LongInt);
Var
 NB,I,J:LongInt;
 AMax,V,D,ID:Single;
 Q:PShortInt;
Begin
 NB:=K shr 5;
 For I:=0 to NB-1 do Begin
  AMax:=0;
  For J:=0 to 31 do Begin
   V:=Abs(X[J]);
   If V>AMax Then AMax:=V;
  End;
  D:=AMax/127.0;
  If D<>0 Then ID:=1.0/D Else ID:=0;
  PSingle(Dst)^:=D;
  Q:=PShortInt(Dst+4);
  For J:=0 to 31 do Q[J]:=Round(X[J]*ID);
  Inc(X,32);Inc(Dst,XQ0Stride);
 End;
End;

Procedure QuantRowQ8_K(X:PSingle;Dst:PByte;K:LongInt);
Var
 NB,I,J:LongInt;
 AMax,Mx,V,ISc:Single;
 Q:PShortInt;
 BS:PSmallInt;
 S,C:LongInt;
Begin
 NB:=K shr 8;
 For I:=0 to NB-1 do Begin
  AMax:=0;Mx:=0;
  For J:=0 to 255 do Begin
   V:=Abs(X[J]);
   If V>AMax Then Begin AMax:=V;Mx:=X[J];End;
  End;
  Q:=PShortInt(Dst+4);
  BS:=PSmallInt(Dst+260);
  If AMax=0 Then Begin
   PSingle(Dst)^:=0;
   FillChar(Dst[4],288,0);
  End
   Else Begin
    ISc:=-127.0/Mx;
    For J:=0 to 255 do Begin
     C:=Round(ISc*X[J]);
     If C>127 Then C:=127;
     If C<-128 Then C:=-128;
     Q[J]:=C;
    End;
    For J:=0 to 15 do Begin
     S:=0;
     For C:=0 to 15 do Inc(S,Q[J*16+C]);
     BS[J]:=S;
    End;
    PSingle(Dst)^:=1.0/ISc;
   End;
  Inc(X,256);Inc(Dst,XQKStride);
 End;
End;

Function DotQ4_0Q8(W,Y:PByte;NB:LongInt):Single;
Var
 I,J,S0,S1:LongInt;
 Q:PByte;
 YQ:PShortInt;
 SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  Q:=W+2;
  YQ:=PShortInt(Y+4);
  S0:=0;S1:=0;
  For J:=0 to 15 do Begin
   Inc(S0,((Q[J]and $F)-8)*YQ[J]);
   Inc(S1,((Q[J]shr 4)-8)*YQ[J+16]);
  End;
  SumF:=SumF+(S0+S1)*F16Tab[PWord(W)^]*PSingle(Y)^;
  Inc(W,18);Inc(Y,XQ0Stride);
 End;
 DotQ4_0Q8:=SumF;
End;

Function DotQ5_0Q8(W,Y:PByte;NB:LongInt):Single;
Var
 I,J,S0,S1,X0,X1:LongInt;
 QH:LongWord;
 Q:PByte;
 YQ:PShortInt;
 SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  QH:=PLongWord(W+2)^;
  Q:=W+6;
  YQ:=PShortInt(Y+4);
  S0:=0;S1:=0;
  For J:=0 to 15 do Begin
   X0:=((Q[J]and $F)or(((QH shr J)and 1)shl 4))-16;
   X1:=((Q[J]shr 4)or(((QH shr(J+12))and $10)))-16;
   Inc(S0,X0*YQ[J]);
   Inc(S1,X1*YQ[J+16]);
  End;
  SumF:=SumF+(S0+S1)*F16Tab[PWord(W)^]*PSingle(Y)^;
  Inc(W,22);Inc(Y,XQ0Stride);
 End;
 DotQ5_0Q8:=SumF;
End;

Function DotQ8_0Q8(W,Y:PByte;NB:LongInt):Single;
Var
 I,J,S:LongInt;
 Q,YQ:PShortInt;
 SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  Q:=PShortInt(W+2);
  YQ:=PShortInt(Y+4);

  S:=0;
  For J:=0 to 31 do Inc(S,Q[J]*YQ[J]);

  SumF:=SumF+S*F16Tab[PWord(W)^]*PSingle(Y)^;
  Inc(W,34);Inc(Y,XQ0Stride);
 End;
 DotQ8_0Q8:=SumF;
End;

Function DotQ4_KQ8(W,Y:PByte;NB:LongInt):Single;
Var
 I,G,L,S0,S1,SumI,SumM,T:LongInt;
 Sc,M:Byte;
 Q:PByte;
 YQ:PShortInt;
 BS:PSmallInt;
 Mins:Array[0..7]of LongInt;
 Scl:Array[0..7]of LongInt;
 Gs:Array[0..3]of LongInt;
 YD,SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  YD:=PSingle(Y)^;
  YQ:=PShortInt(Y+4);
  BS:=PSmallInt(Y+260);
  For T:=0 to 7 do Begin
   ScaleMinK4(T,W+4,Sc,M);
   Scl[T]:=Sc;Mins[T]:=M;
  End;
  SumM:=0;
  For T:=0 to 15 do Inc(SumM,BS[T]*Mins[T shr 1]);
  Q:=W+16;
  SumI:=0;
  For G:=0 to 3 do Begin

   S0:=0;S1:=0;
   For L:=0 to 31 do Begin
    Inc(S0,(Q[L]and $F)*YQ[L]);
    Inc(S1,(Q[L]shr 4)*YQ[L+32]);
   End;

   Inc(SumI,Scl[2*G]*S0+Scl[2*G+1]*S1);
   Inc(Q,32);Inc(YQ,64);
  End;
  SumF:=SumF+F16Tab[PWord(W)^]*YD*SumI-F16Tab[PWord(W+2)^]*YD*SumM;
  Inc(W,144);Inc(Y,XQKStride);
 End;
 DotQ4_KQ8:=SumF;
End;

Function DotQ5_KQ8(W,Y:PByte;NB:LongInt):Single;
Var
 I,G,L,S0,S1,SumI,SumM,T,Mk:LongInt;
 Sc,M:Byte;
 Q,HM:PByte;
 YQ:PShortInt;
 BS:PSmallInt;
 Mins:Array[0..7]of LongInt;
 Scl:Array[0..7]of LongInt;
 YD,SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  YD:=PSingle(Y)^;
  YQ:=PShortInt(Y+4);
  BS:=PSmallInt(Y+260);
  For T:=0 to 7 do Begin
   ScaleMinK4(T,W+4,Sc,M);
   Scl[T]:=Sc;Mins[T]:=M;
  End;
  SumM:=0;
  For T:=0 to 15 do Inc(SumM,BS[T]*Mins[T shr 1]);
  HM:=W+16;
  Q:=W+48;
  SumI:=0;
  Mk:=0;
  For G:=0 to 3 do Begin
   S0:=0;S1:=0;
   For L:=0 to 31 do Begin
    Inc(S0,((Q[L]and $F)or(((HM[L]shr Mk)and 1)shl 4))*YQ[L]);
    Inc(S1,((Q[L]shr 4)or(((HM[L]shr(Mk+1))and 1)shl 4))*YQ[L+32]);
   End;
   Inc(SumI,Scl[2*G]*S0+Scl[2*G+1]*S1);
   Inc(Q,32);Inc(YQ,64);Inc(Mk,2);
  End;
  SumF:=SumF+F16Tab[PWord(W)^]*YD*SumI-F16Tab[PWord(W+2)^]*YD*SumM;
  Inc(W,176);Inc(Y,XQKStride);
 End;
 DotQ5_KQ8:=SumF;
End;

Function DotQ6_KQ8(W,Y:PByte;NB:LongInt):Single;
Var
 I,CH,L,SumI,IS_:LongInt;
 QL,QH:PByte;
 SC:PShortInt;
 YQ:PShortInt;
 A0,A1,A2,A3,S0,S1,S2,S3:LongInt;
 BS:PSmallInt;
 Gs:Array[0..3]of LongInt;

 SumF:Single;
Begin
 SumF:=0;
 For I:=0 to NB-1 do Begin
  YQ:=PShortInt(Y+4);
  QL:=W;QH:=W+128;SC:=PShortInt(W+192);
  SumI:=0;
  For CH:=0 to 1 do Begin
   For IS_:=0 to 1 do Begin

    S0:=0;S1:=0;S2:=0;S3:=0;
    For L:=IS_*16 to IS_*16+15 do Begin
     A0:=LongInt((QL[L]and $F)or(((QH[L])and 3)shl 4))-32;
     A1:=LongInt((QL[L+32]and $F)or(((QH[L]shr 2)and 3)shl 4))-32;
     A2:=LongInt((QL[L]shr 4)or(((QH[L]shr 4)and 3)shl 4))-32;
     A3:=LongInt((QL[L+32]shr 4)or(((QH[L]shr 6)and 3)shl 4))-32;
     Inc(S0,A0*YQ[L]);
     Inc(S1,A1*YQ[L+32]);
     Inc(S2,A2*YQ[L+64]);
     Inc(S3,A3*YQ[L+96]);
    End;

    Inc(SumI,SC[IS_]*S0+SC[IS_+2]*S1+SC[IS_+4]*S2+SC[IS_+6]*S3);
   End;
   Inc(QL,64);Inc(QH,32);Inc(SC,8);Inc(YQ,128);
  End;
  SumF:=SumF+F16Tab[PWord(W+208)^]*PSingle(Y)^*SumI;
  Inc(W,210);Inc(Y,XQKStride);
 End;
 DotQ6_KQ8:=SumF;
End;

Function DotInt(T:LongInt;W,Y:PByte;K:LongInt):Single;
Begin
 Case T of
  TY_Q4_0:DotInt:=DotQ4_0Q8(W,Y,K shr 5);
  TY_Q5_0:DotInt:=DotQ5_0Q8(W,Y,K shr 5);
  TY_Q8_0:DotInt:=DotQ8_0Q8(W,Y,K shr 5);
  TY_Q4_K:DotInt:=DotQ4_KQ8(W,Y,K shr 8);
  TY_Q5_K:DotInt:=DotQ5_KQ8(W,Y,K shr 8);
  Else DotInt:=DotQ6_KQ8(W,Y,K shr 8);
 End;
End;

{ ------------------------------------------------------------------ }
{ Fils d'execution (Windows : CreateThread, Unix : pthread)           }
{ ------------------------------------------------------------------ }

Const
 MaxThreads=32;
 ChunkRows=16;

Type
 TMMJob=Record
  Typ:LongInt;
  Data:PByte;
  K,M:LongInt;
  X,Y:PSingle;
  NTok:LongInt;
  XQ:PByte;
  IT:LongInt;
 End;

Var
 GNThreads:LongInt=0;
 PoolN:LongInt=1;
 PoolGen:LongInt=0;
 PoolDone:LongInt=0;
 PoolNext:LongInt=0;
 PoolQuit:LongInt=0;
 PoolJob:TMMJob;
 PoolScratch:Array[0..MaxThreads-1]of PSingle;
 PoolScratchSize:Int64=0;
 PoolReady:Boolean=False;

Procedure PoolSleepUs(Us:LongWord);
Begin

End;

Function CpuCount:LongInt;
Var
 N:Int64;
Begin
 CpuCount:=1;

 If CpuCount<1 Then CpuCount:=1;
End;

{ multiplication d'un paquet de lignes [R0,R1) }
Procedure MatMulRows(Const J:TMMJob;R0,R1:LongInt;Scratch:PSingle);
Var
 R,JJ,NR,T,K,M:LongInt;
 RB,XS:Int64;
 Wp:Array[0..3]of PSingle;
 Xp:PSingle;
 Tmp4:Array[0..3]of Single;
Begin
 K:=J.K;M:=J.M;
 RB:=RowBytes(J.Typ,K);
 If J.IT<>0 Then Begin
  XS:=XQRowBytes(J.IT,K);
  For R:=R0 to R1-1 do Begin
   EngYield;
   For T:=0 to J.NTok-1 do
    J.Y[T*M+R]:=DotInt(J.Typ,J.Data+R*RB,J.XQ+T*XS,K);
  End;
  Exit;
 End;
 R:=R0;
 While R<R1 do Begin
  EngYield;
  NR:=R1-R;
  If NR>4 Then NR:=4;
  For JJ:=0 to NR-1 do Begin
   If J.Typ=TY_F32 Then Wp[JJ]:=PSingle(J.Data+(R+JJ)*RB)
   Else Begin
    DequantRow(J.Typ,J.Data+(R+JJ)*RB,Scratch+JJ*K,K);
    Wp[JJ]:=Scratch+JJ*K;
   End;
  End;
  If NR=4 Then Begin
   For T:=0 to J.NTok-1 do Begin
    Xp:=J.X+T*K;
    Dot4(Wp[0],Wp[1],Wp[2],Wp[3],Xp,K,@Tmp4[0]);
    J.Y[T*M+R]:=Tmp4[0];J.Y[T*M+R+1]:=Tmp4[1];J.Y[T*M+R+2]:=Tmp4[2];J.Y[T*M+R+
      3]:=Tmp4[3];
   End;
  End
   Else Begin
    For T:=0 to J.NTok-1 do Begin
     Xp:=J.X+T*K;
     For JJ:=0 to NR-1 do J.Y[T*M+R+JJ]:=Dot1(Wp[JJ],Xp,K);
    End;
   End;
  Inc(R,NR);
 End;
End;

Procedure PoolRunChunks(Tid:LongInt);
Var
 C,R0,R1:LongInt;
Begin
 While True do Begin
  C:=InterLockedIncrement(PoolNext)-1;
  R0:=C*ChunkRows;
  If R0>=PoolJob.M Then Break;
  R1:=R0+ChunkRows;
  If R1>PoolJob.M Then R1:=PoolJob.M;
  MatMulRows(PoolJob,R0,R1,PoolScratch[Tid]);
 End;
End;

Procedure PoolWorkerLoop(Tid:LongInt);
Var
 Seen,G:LongInt;
 IdleStart,Now_:Double;
Begin
 Seen:=0;
 IdleStart:=NowMsF;
 While InterLockedCompareExchange(PoolQuit,0,0)=0 do Begin
  G:=InterLockedCompareExchange(PoolGen,0,0);
  If G<>Seen Then Begin
   Seen:=G;
   PoolRunChunks(Tid);
   InterLockedIncrement(PoolDone);
   IdleStart:=NowMsF;
  End
   Else Begin
    Now_:=NowMsF;
    If Now_-IdleStart>3.0 Then PoolSleepUs(200);
   End;
 End;
End;

Var
 PoolTidCounter:LongInt=0;

{ cree le groupe de fils (appele une fois, avec la taille maximale de ligne) }
Procedure PoolInit(NThreads:LongInt;MaxK:LongInt);
Var
 I:LongInt;
 Created:LongInt;

 Th:PtrUInt;

Begin
 If PoolReady Then Exit;
 PoolReady:=True;
 If NThreads<1 Then NThreads:=1;
 If NThreads>MaxThreads Then NThreads:=MaxThreads;
 PoolScratchSize:=Int64(MaxK)*4*4+256;
 For I:=0 to NThreads-1 do Begin
  GetMem(PoolScratch[I],PoolScratchSize);
  FillChar(PoolScratch[I]^,PoolScratchSize,0);
 End;
 Created:=1;

 PoolN:=Created;
 { les fils crees portent les numeros 1..Created-1 : les numeros inutilises restent libres }
End;

Procedure PoolStop;
Begin
 InterLockedExchange(PoolQuit,1);
End;

{ Y[t*M+r] = somme_k W[r][k] * X[t*K+k] ; W : M lignes de K elements (type Typ) }
{ ------------------------------------------------------------------ }
{ GPU : shaders de calcul Direct3D 11 (HLSL compile a l'execution).    }
{ Windows seulement ; sans GPU le calcul reste sur le microprocesseur. }
{ ------------------------------------------------------------------ }

Type
 TGpuDev=Record
  Name:AnsiString;
  Adapter:Pointer;
  Vendor:LongWord;
  VRam,Free,Ded:Int64;
 End;
 TGpuTensor=Record
  Data:PByte;
  Typ,K,M:LongInt;
  SRV:Pointer;
 End;

Var
 GpuDevs:Array of TGpuDev;
 GpuEnumDone:Boolean=False;
 GpuOn:Boolean=False;
 GpuTensors:Array of TGpuTensor;
 GpuNT:LongInt=0;
 GpuLast:LongInt=0;
 GpuTotalBytes:Int64=0;
 GpuBatch:Boolean=False;
 GpuPend:LongInt=0;
 GpuPendY:Array[0..7]of PSingle;
 GpuPendOff,GpuPendLen:Array[0..7]of LongInt;
 GpuYOff:LongInt=0;
 GpuXDone:Boolean=False;

Procedure GpuEnumDevices;
Begin
 GpuEnumDone:=True;
End;

Function GpuEligible(Const T:TTensorInfo):Boolean;
Begin
 GpuEligible:=False;
End;

Function GpuTensorBytes(Typ:LongInt;NBytes:Int64):Int64;
Begin
 GpuTensorBytes:=NBytes;
End;

Function GpuMatMul(Typ:LongInt;Data:PByte;K,M:LongInt;X,
  Y:PSingle;NTok:LongInt):Boolean;
Begin
 GpuMatMul:=False;
End;

Procedure GpuBatchBegin;
Begin
End;

Procedure GpuBatchEnd;
Begin
End;

Function GpuLayerOf(Const Name:AnsiString):LongInt;
Var
 I:LongInt;
 V:LongInt;
Begin
 GpuLayerOf:=-1;
 If Copy(Name,1,4)<>'blk.' Then Exit;
 I:=5;V:=0;
 While(I<=Length(Name))and(Name[I]in['0'..'9'])do Begin
  V:=V*10+Ord(Name[I])-48;
  Inc(I);
 End;
 GpuLayerOf:=V;
End;

{ Nom du tenseur de sortie (logits) : output.weight, sinon token_embd.weight (poids partages) }
Function GpuOutputName(Const M:TModel):AnsiString;
Var
 I:LongInt;
Begin
 GpuOutputName:='token_embd.weight';
 For I:=0 to High(M.G.T)do If M.G.T[I].Name='output.weight' Then
   GpuOutputName:='output.weight';
End;

{ taille GPU necessaire pour deporter NGL couches (llama.cpp : les dernieres couches, puis la sortie) }
Function GpuBytesForNGL(Const M:TModel;NGL:LongInt;Const
  OutName:AnsiString):Int64;
Var
 I,L,Start:LongInt;
 Tot:Int64;
Begin
 Tot:=0;
 Start:=M.NLayer-NGL;
 If Start<0 Then Start:=0;
 For I:=0 to High(M.G.T)do Begin
  If not GpuEligible(M.G.T[I])Then Continue;
  L:=GpuLayerOf(M.G.T[I].Name);
  If L>=0 Then Begin
   If L>=Start Then Inc(Tot,GpuTensorBytes(M.G.T[I].Typ,M.G.T[I].NBytes));
  End
   Else If(M.G.T[I].Name=OutName)and(NGL>M.NLayer)Then Inc(Tot,
     GpuTensorBytes(M.G.T[I].Typ,M.G.T[I].NBytes));
 End;
 GpuBytesForNGL:=Tot;
End;

Function GpuDevName(I:LongInt):AnsiString;
Begin
 GpuDevName:='D3D'+IStr(I);
End;

Procedure GpuPrintDevices;
Var
 I:LongInt;
Begin
 GpuEnumDevices;
 WriteLn('Available devices:');
 If Length(GpuDevs)=0 Then WriteLn('  (aucun p'+#130+'riph'+#130+
   'rique GPU Direct3D 11 d'+#130+'tect'+#130+')');
 For I:=0 to High(GpuDevs)do
  WriteLn('  '+GpuDevName(I)+': '+GpuDevs[I].Name+' ('+IStr(GpuDevs[I].VRam shr
    20)+' MiB, '+
          IStr(GpuDevs[I].Free shr 20)+' MiB free)');
End;

{ choix du peripherique, envoi des poids en VRAM et activation du calcul GPU
  NGL : -1 = automatique, 0 = aucun, N = nombre de couches ; ne fait rien sans GPU }
Procedure GpuSetup(Var M:TModel;NGL:LongInt;Const
  DevStr:AnsiString;MainGpu:LongInt;Fit:Boolean);

Begin
End;

Procedure MatMulPtr(Typ:LongInt;Data:PByte;K,M:LongInt;X,
  Y:PSingle;NTok:LongInt;Scratch:PSingle);
Var
 J:TMMJob;
 Expect,T:LongInt;
 XS:Int64;
Begin
 If GpuOn Then If GpuMatMul(Typ,Data,K,M,X,Y,NTok)Then Exit;
 J.Typ:=Typ;J.Data:=Data;J.K:=K;J.M:=M;J.X:=X;J.Y:=Y;J.NTok:=NTok;
 J.IT:=IntDotType(Typ,K);J.XQ:=Nil;
 { prefill : produits entiers aussi (noyaux SIMD) }
 If J.IT<>0 Then Begin
  XS:=XQRowBytes(J.IT,K);
  If XS*NTok>XQBufSize Then Begin
   If XQBuf<>Nil Then FreeMem(XQBuf);
   XQBufSize:=XS*NTok;
   GetMem(XQBuf,XQBufSize);
  End;
  J.XQ:=XQBuf;
  For T:=0 to NTok-1 do
   If J.IT=1 Then QuantRowQ8_0(X+T*K,XQBuf+T*XS,K) Else QuantRowQ8_K(X+T*K,
     XQBuf+T*XS,K);
 End;
 If(PoolN<=1)or(M<4*ChunkRows)or(Int64(M)*K*NTok<200000)Then Begin
  MatMulRows(J,0,M,Scratch);
  Exit;
 End;
 PoolJob:=J;
 InterLockedExchange(PoolNext,0);
 InterLockedExchange(PoolDone,0);
 InterLockedIncrement(PoolGen);
 PoolRunChunks(0);
 Expect:=PoolN-1;
 While InterLockedCompareExchange(PoolDone,0,0)<Expect do;
End;

Procedure RMSNorm(X,W,Dst:PSingle;N:LongInt;Eps:Single);
Var
 I:LongInt;
 SS:Double;
 Sc:Single;
Begin
 SS:=0;
 For I:=0 to N-1 do SS:=SS+Double(X[I])*X[I];
 Sc:=1.0/Sqrt(SS/N+Eps);
 If W<>Nil Then Begin
  For I:=0 to N-1 do Dst[I]:=X[I]*Sc*W[I];
 End
  Else For I:=0 to N-1 do Dst[I]:=X[I]*Sc;
End;

Function YarnRamp(Lo,Hi:Single;I0:LongInt):Single;
Var
 Y:Single;
Begin
 Y:=((I0 div 2)-Lo)/FMax(0.001,Hi-Lo);
 If Y<0 Then Y:=0;
 If Y>1 Then Y:=1;
 YarnRamp:=1.0-Y;
End;

Function FFloor(X:Double):Double;
Begin
 If Frac(X)<0 Then FFloor:=Int(X)-1 Else FFloor:=Int(X);
End;

Function FCeil(X:Double):Double;
Begin
 If Frac(X)>0 Then FCeil:=Int(X)+1 Else FCeil:=Int(X);
End;

Function GetMscaleF(Scale,Ms:Double):Double;
Begin
 If Scale<=1.0 Then GetMscaleF:=1.0 Else GetMscaleF:=0.1*Ms*Ln(Scale)+1.0;
End;

Function CorrDim(NDims,NCtxOrig:LongInt;NRot,Base:Single):Single;
Begin
 CorrDim:=NDims*Ln(NCtxOrig/(NRot*2*Pi))/(2*Ln(Base));
End;

{ cos/sin pour une position ; Dst = [cos0,sin0,cos1,sin1,...] }
Procedure RopeCacheInit(Var C:TCtx;Dst:PSingle;Pos:LongInt;FreqBase,
  FreqScale:Single;NRot:LongInt;
                        Ext,Attn:Single;Fact:PSingle);
Var
 IC:LongInt;
 TE,TI,Th,Ramp,Ms:Double;
Begin
 For IC:=0 to NRot div 2-1 do Begin
  TE:=Pos*FPow(FreqBase,-2.0*IC/NRot);
  If Fact<>Nil Then TE:=TE/Fact[IC];
  TI:=FreqScale*TE;
  Th:=TI;
  Ms:=Attn;
  If Ext<>0 Then Begin
   Ramp:=YarnRamp(C.CorrLo,C.CorrHi,2*IC)*Ext;
   Th:=TI*(1-Ramp)+TE*Ramp;
   Ms:=Ms*(1.0+0.1*Ln(1.0/FreqScale));
  End;
  Dst[2*IC]:=Cos(Th)*Ms;
  Dst[2*IC+1]:=Sin(Th)*Ms;
 End;
End;

Procedure ApplyRope(V:PSingle;NHeads,
  HeadDim:LongInt;Cs:PSingle;NRot:LongInt;Neox:Boolean);
Var
 H,IC,Half:LongInt;
 P:PSingle;
 X0,X1,Cc,Ss:Single;
Begin
 Half:=NRot div 2;
 For H:=0 to NHeads-1 do Begin
  P:=V+H*HeadDim;
  If Neox Then Begin
   For IC:=0 to Half-1 do Begin
    X0:=P[IC];X1:=P[IC+Half];Cc:=Cs[2*IC];Ss:=Cs[2*IC+1];
    P[IC]:=X0*Cc-X1*Ss;
    P[IC+Half]:=X0*Ss+X1*Cc;
   End;
  End
   Else Begin
    For IC:=0 to Half-1 do Begin
     X0:=P[2*IC];X1:=P[2*IC+1];Cc:=Cs[2*IC];Ss:=Cs[2*IC+1];
     P[2*IC]:=X0*Cc-X1*Ss;
     P[2*IC+1]:=X0*Ss+X1*Cc;
    End;
   End;
 End;
End;

Function ActSilu(X:Single):Single;
Begin
 ActSilu:=X/(1.0+Exp(-X));
End;

Function ActGelu(X:Single):Single;
Begin
 ActGelu:=0.5*X*(1.0+FTanh(0.79788456080286535588*(X+0.044715*X*X*X)));
End;

{ ------------------------------------------------------------------ }
{ Contexte (cache KV, tampons)                                        }
{ ------------------------------------------------------------------ }

Function KVBytesFor(Const M:TModel;NCtx:LongInt):Int64;
Begin
 KVBytesFor:=Int64(NCtx)*M.NLayer*(Int64(M.NHeadKV)*M.HeadK+
   Int64(M.NHeadKV)*M.HeadV)*4;
End;

Function AllocF(N:Int64):PSingle;
Var
 P:Pointer;
Begin
 GetMem(P,N*4+64);
 If P=Nil Then Fatal('m'+#130+'moire insuffisante ('+HumanBytes(N*4.0)+')');
 FillChar(P^,N*4+64,0);
 AllocF:=PSingle(P);
End;

Procedure CtxInit(Const M:TModel;Var C:TCtx;NCtx,NBatch:LongInt;Const
  RO:TRopeOpts);
Var
 I,MaxF,Wmax:LongInt;
 Fac,CD0,CD1:Double;
Begin
 C.NCtx:=NCtx;
 C.NBatch:=NBatch;
 C.NPast:=0;
 C.QD:=M.NHead*M.HeadK;
 C.KD:=M.NHeadKV*M.HeadK;
 C.VD:=M.NHeadKV*M.HeadV;
 C.AOD:=M.NHead*M.HeadV;
 SetLength(C.KC,M.NLayer);
 SetLength(C.VC,M.NLayer);
 For I:=0 to M.NLayer-1 do Begin
  C.KC[I]:=AllocF(Int64(NCtx)*C.KD);
  C.VC[I]:=AllocF(Int64(NCtx)*C.VD);
 End;
 C.KVBytes:=KVBytesFor(M,NCtx);
 { dimension maximale des couches FFN }
 MaxF:=M.NFF;
 If M.NFFExp>MaxF Then MaxF:=M.NFFExp;
 If M.NFFShexp>MaxF Then MaxF:=M.NFFShexp;
 For I:=0 to M.NLayer-1 do Begin
  If M.Layers[I].FfnUp>=0 Then If M.G.T[M.Layers[I].FfnUp].Ne[1]>MaxF Then
    MaxF:=M.G.T[M.Layers[I].FfnUp].Ne[1];
 End;
 C.MaxFF:=MaxF;
 Wmax:=M.NEmbd;
 If C.QD>Wmax Then Wmax:=C.QD;
 If C.AOD>Wmax Then Wmax:=C.AOD;
 If MaxF>Wmax Then Wmax:=MaxF;
 If GNThreads<=0 Then Begin
  GNThreads:=CpuCount;
  { l'hyperthreading n'aide pas : un fil par coeur physique }
  If GNThreads>=4 Then GNThreads:=GNThreads div 2;
 End;
 If GNThreads>16 Then GNThreads:=16;
 NoIntDot:=GetEnv('LLAMA_NO_INTDOT')<>'';
 PoolInit(GNThreads,Wmax+M.NEmbd);
 C.NThreads:=PoolN;
 C.X:=AllocF(Int64(NBatch)*M.NEmbd);
 C.XN:=AllocF(Int64(NBatch)*M.NEmbd);
 C.OB:=AllocF(Int64(NBatch)*M.NEmbd);
 C.Q:=AllocF(Int64(NBatch)*C.QD);
 C.Kb:=AllocF(Int64(NBatch)*C.KD);
 C.Vb:=AllocF(Int64(NBatch)*C.VD);
 C.QKV:=AllocF(Int64(NBatch)*(C.QD+C.KD+C.VD));
 C.AO:=AllocF(Int64(NBatch)*C.AOD);
 C.FG:=AllocF(Int64(NBatch)*MaxF);
 C.FU:=AllocF(Int64(NBatch)*MaxF*2);
 C.Hid:=AllocF(Int64(NBatch)*MaxF);
 C.Acc:=AllocF(Int64(M.NEmbd)*2);
 C.Tmp:=AllocF(Int64(MaxF)*2+M.NEmbd);
 C.RL:=AllocF(Int64(NBatch)*(M.NExpert+1));
 If M.G.T[M.Output].Ne[1]>M.NVocab Then C.Logits:=AllocF(M.G.T[M.Output].Ne[1]+
   16)
 Else C.Logits:=AllocF(M.NVocab+16);
 C.Scores:=AllocF(NCtx+16);
 C.W4:=AllocF(Int64(Wmax+M.NEmbd)*4*2);
 C.RopeCs:=AllocF(Int64(NBatch)*(M.NRot+2));
 C.RopeCsS:=AllocF(Int64(NBatch)*(M.NRot+2));
 { parametres de rope }
 C.ScalingType:=M.RopeScalingType;
 If RO.ScalingType>=0 Then C.ScalingType:=RO.ScalingType;
 C.FreqBase:=M.RopeBase;
 If RO.Base<>0 Then C.FreqBase:=RO.Base;
 C.FreqScale:=M.RopeScaleTrain;
 If RO.Scale<>0 Then C.FreqScale:=RO.Scale;
 If C.ScalingType=RS_NONE Then C.FreqScale:=1.0;
 If RO.OrigCtx<>0 Then C.NCtxOrig:=RO.OrigCtx Else C.NCtxOrig:=M.NCtxOrigYarn;
 If C.NCtxOrig=0 Then C.NCtxOrig:=M.NCtxTrain;
 C.ExtFactor:=-1;
 If RO.ExtFactor>=0 Then C.ExtFactor:=RO.ExtFactor;
 C.AttnFactor:=1.0;
 If RO.AttnFactor>=0 Then C.AttnFactor:=RO.AttnFactor;
 C.BetaFast:=32;If RO.BetaFast>=0 Then C.BetaFast:=RO.BetaFast;
 C.BetaSlow:=1;If RO.BetaSlow>=0 Then C.BetaSlow:=RO.BetaSlow;
 If C.ExtFactor<0 Then Begin
  If C.ScalingType=RS_YARN Then C.ExtFactor:=1.0 Else C.ExtFactor:=0.0;
 End;
 If C.ExtFactor<>0 Then Begin
  Fac:=1.0/C.FreqScale;
  If M.YarnLogMul<>0 Then
   C.AttnFactor:=GetMscaleF(Fac,1.0)/GetMscaleF(Fac,M.YarnLogMul)
  Else C.AttnFactor:=GetMscaleF(Fac,1.0);
  C.AttnFactor:=C.AttnFactor*(1.0/(1.0+0.1*Ln(Fac)));
 End;
 C.AttnFactor:=C.AttnFactor*M.RopeAttnFactor;
 CD0:=CorrDim(M.NRot,C.NCtxOrig,C.BetaFast,C.FreqBase);
 CD1:=CorrDim(M.NRot,C.NCtxOrig,C.BetaSlow,C.FreqBase);
 C.CorrLo:=FFloor(CD0);
 If C.CorrLo<0 Then C.CorrLo:=0;
 C.CorrHi:=FCeil(CD1);
 If C.CorrHi>M.NRot-1 Then C.CorrHi:=M.NRot-1;
 { facteurs de frequences }
 C.Factors:=Nil;
 If Length(M.RopeFreqs)>0 Then C.Factors:=@M.RopeFreqs[0]
 Else If(NCtx>C.NCtxOrig)and(Length(M.RopeLong)>0)Then C.Factors:=@M.RopeLong[0]
 Else If Length(M.RopeShort)>0 Then C.Factors:=@M.RopeShort[0];
 C.UseSWA:=False;
 For I:=0 to M.NLayer-1 do If M.Layers[I].IsSWA Then C.UseSWA:=True;
End;

Procedure CtxClear(Var C:TCtx);
Begin
 C.NPast:=0;
End;

{ Decale le cache KV : supprime NDiscard positions apres NKeep }
Procedure CtxShift(Const M:TModel;Var C:TCtx;NKeep,NDiscard:LongInt);
Var
 L,J,NMove:LongInt;
 FB,FS:Single;
Begin
 If NDiscard<=0 Then Exit;
 NMove:=C.NPast-NKeep-NDiscard;
 If NMove<0 Then NMove:=0;
 For L:=0 to M.NLayer-1 do Begin
  If NMove>0 Then Begin
   Move((C.KC[L]+(Int64(NKeep+NDiscard)*C.KD))^,(C.KC[L]+Int64(NKeep)*C.KD)^,
     Int64(NMove)*C.KD*4);
   Move((C.VC[L]+(Int64(NKeep+NDiscard)*C.VD))^,(C.VC[L]+Int64(NKeep)*C.VD)^,
     Int64(NMove)*C.VD*4);
  End;
  If M.Layers[L].IsSWA Then Begin FB:=M.RopeBaseSWA;FS:=M.RopeScaleSWA;End
                       Else Begin FB:=C.FreqBase;FS:=C.FreqScale;End;
  RopeCacheInit(C,C.RopeCs,-NDiscard,FB,FS,M.NRot,0,1.0,C.Factors);
  For J:=0 to NMove-1 do
   ApplyRope(C.KC[L]+Int64(NKeep+J)*C.KD,M.NHeadKV,M.HeadK,C.RopeCs,M.NRot,
     M.RopeNeox);
 End;
 Dec(C.NPast,NDiscard);
End;

{ Retire les positions >= P du cache }
Procedure CtxTruncate(Var C:TCtx;P:LongInt);
Begin
 If P<C.NPast Then C.NPast:=P;
End;

Procedure MatMulT(Const M:TModel;Idx:LongInt;X,Y:PSingle;NTok:LongInt;Var
  C:TCtx);
Begin
 MatMulPtr(M.G.T[Idx].Typ,M.G.T[Idx].Data,M.G.T[Idx].Ne[0],M.G.T[Idx].Ne[1],X,Y,
   NTok,C.W4);
End;

{ Produit matrice-vecteur sur un expert (tenseur 3D) }
Procedure MatMulExpert(Const M:TModel;Idx,E:LongInt;X,Y:PSingle;Var C:TCtx);
Var
 T:^TTensorInfo;
Begin
 T:=@M.G.T[Idx];
 MatMulPtr(T^.Typ,T^.Data+Int64(E)*T^.Ne[1]*RowBytes(T^.Typ,T^.Ne[0]),T^.Ne[0],
   T^.Ne[1],X,Y,1,C.W4);
End;

{ ------------------------------------------------------------------ }
{ Passe avant                                                         }
{ ------------------------------------------------------------------ }

Procedure AddBias(Y:PSingle;Const B:TSingleArray;N,NTok:LongInt);
Var
 T,I:LongInt;
Begin
 If Length(B)=0 Then Exit;
 For T:=0 to NTok-1 do
  For I:=0 to N-1 do Y[T*N+I]:=Y[T*N+I]+B[I];
End;

Procedure HeadNorm(V:PSingle;NHeads,HeadDim:LongInt;Const
  W:TSingleArray;Eps:Single);
Var
 H:LongInt;
Begin
 For H:=0 to NHeads-1 do
  RMSNorm(V+H*HeadDim,@W[0],V+H*HeadDim,HeadDim,Eps);
End;

Procedure Decode(Const M:TModel;Var C:TCtx;Toks:PLongInt;N,Pos0:LongInt);
Var
 L,T,I,J,H,G_,NRep,P,JMin,D,FF,E,Sel,K2,Q_:LongInt;
 Lay:^TLayer;
 Xt,Xn,Qv,Kv,Vv,Aov,Sc:PSingle;
 Scale,Mx,Sum,S_,Cap,Inv:Single;
 Cs:PSingle;
 EmbT:^TTensorInfo;
 Neox:Boolean;
 FB,FS:Single;
 TopW:Array[0..63]of Single;
 TopI:Array[0..63]of LongInt;
 Tot:Single;
 FuT,FgT:PSingle;
 Pr:PSingle;
 Best:LongInt;
 BV:Single;
 Used:Array[0..255]of Boolean;
 UseSw:Boolean;
Begin
 D:=M.NEmbd;
 Neox:=M.RopeNeox;
 EmbT:=@M.G.T[M.TokEmbd];
 { plongement des jetons }
 For T:=0 to N-1 do Begin
  DequantRow(EmbT^.Typ,EmbT^.Data+Int64(Toks[T])*RowBytes(EmbT^.Typ,
    EmbT^.Ne[0]),C.X+T*D,D);
  If M.EmbScale<>1.0 Then For I:=0 to D-1 do C.X[T*D+I]:=C.X[T*D+I]*M.EmbScale;
 End;
 { tables de rotation }
 For T:=0 to N-1 do Begin
  RopeCacheInit(C,C.RopeCs+T*M.NRot,Pos0+T,C.FreqBase,C.FreqScale,M.NRot,
    C.ExtFactor,C.AttnFactor,C.Factors);
  If C.UseSWA Then
   RopeCacheInit(C,C.RopeCsS+T*M.NRot,Pos0+T,M.RopeBaseSWA,M.RopeScaleSWA,
     M.NRot,C.ExtFactor,C.AttnFactor,C.Factors);
 End;
 Scale:=M.AttnScale;
 If Scale=0 Then Scale:=1.0/Sqrt(M.HeadK);
 NRep:=M.NHead div M.NHeadKV;
 For L:=0 to M.NLayer-1 do Begin
  Lay:=@M.Layers[L];
  UseSw:=Lay^.IsSWA and(M.NSwa>0);
  { --- attention --- }
  For T:=0 to N-1 do
   RMSNorm(C.X+T*D,@Lay^.AttnNorm[0],C.XN+T*D,D,M.NormEps);
  If Lay^.Wqkv>=0 Then Begin
   MatMulT(M,Lay^.Wqkv,C.XN,C.QKV,N,C);
   J:=C.QD+C.KD+C.VD;
   For T:=0 to N-1 do Begin
    Move(C.QKV[T*J],C.Q[T*C.QD],C.QD*4);
    Move(C.QKV[T*J+C.QD],C.Kb[T*C.KD],C.KD*4);
    Move(C.QKV[T*J+C.QD+C.KD],C.Vb[T*C.VD],C.VD*4);
   End;
  End
   Else Begin
    GpuBatchBegin;
    MatMulT(M,Lay^.Wq,C.XN,C.Q,N,C);
    MatMulT(M,Lay^.Wk,C.XN,C.Kb,N,C);
    MatMulT(M,Lay^.Wv,C.XN,C.Vb,N,C);
    GpuBatchEnd;
   End;
  AddBias(C.Q,Lay^.Bq,C.QD,N);
  AddBias(C.Kb,Lay^.Bk,C.KD,N);
  AddBias(C.Vb,Lay^.Bv,C.VD,N);
  If Lay^.IsSWA and C.UseSWA Then Cs:=C.RopeCsS Else Cs:=C.RopeCs;
  For T:=0 to N-1 do Begin
   If Length(Lay^.QNorm)>0 Then HeadNorm(C.Q+T*C.QD,M.NHead,M.HeadK,Lay^.QNorm,
     M.NormEps);
   If Length(Lay^.KNorm)>0 Then HeadNorm(C.Kb+T*C.KD,M.NHeadKV,M.HeadK,
     Lay^.KNorm,M.NormEps);
   ApplyRope(C.Q+T*C.QD,M.NHead,M.HeadK,Cs+T*M.NRot,M.NRot,Neox);
   ApplyRope(C.Kb+T*C.KD,M.NHeadKV,M.HeadK,Cs+T*M.NRot,M.NRot,Neox);
   Move(C.Kb[T*C.KD],C.KC[L][Int64(Pos0+T)*C.KD],C.KD*4);
   Move(C.Vb[T*C.VD],C.VC[L][Int64(Pos0+T)*C.VD],C.VD*4);
  End;
  { produit scalaire causal }
  For T:=0 to N-1 do Begin
   P:=Pos0+T;
   JMin:=0;
   If UseSw Then Begin
    JMin:=P-M.NSwa+1;
    If JMin<0 Then JMin:=0;
   End;
   For H:=0 to M.NHead-1 do Begin
    G_:=H div NRep;
    Qv:=C.Q+T*C.QD+H*M.HeadK;
    Sc:=C.Scores;
    Mx:=-1.0e30;
    For J:=JMin to P do Begin
     Kv:=C.KC[L]+Int64(J)*C.KD+G_*M.HeadK;
     S_:=Dot1(Qv,Kv,M.HeadK)*Scale;
     If M.AttnSoftCap>0 Then S_:=M.AttnSoftCap*FTanh(S_/M.AttnSoftCap);
     Sc[J-JMin]:=S_;
     If S_>Mx Then Mx:=S_;
    End;
    Sum:=0;
    For J:=0 to P-JMin do Begin
     S_:=Exp(Sc[J]-Mx);
     Sc[J]:=S_;
     Sum:=Sum+S_;
    End;
    Inv:=1.0/Sum;
    Aov:=C.AO+T*C.AOD+H*M.HeadV;
    For I:=0 to M.HeadV-1 do Aov[I]:=0;
    For J:=JMin to P do Begin
     S_:=Sc[J-JMin]*Inv;
     Vv:=C.VC[L]+Int64(J)*C.VD+G_*M.HeadV;
     For I:=0 to M.HeadV-1 do Aov[I]:=Aov[I]+S_*Vv[I];
    End;
   End;
  End;
  MatMulT(M,Lay^.Wo,C.AO,C.OB,N,C);
  AddBias(C.OB,Lay^.Bo,D,N);
  If Length(Lay^.PostAttnNorm)>0 Then
   For T:=0 to N-1 do RMSNorm(C.OB+T*D,@Lay^.PostAttnNorm[0],C.OB+T*D,D,
     M.NormEps);
  If M.ResidualScale<>1.0 Then
   For T:=0 to N*D-1 do C.OB[T]:=C.OB[T]*M.ResidualScale;
  For T:=0 to N*D-1 do C.X[T]:=C.X[T]+C.OB[T];
  { --- reseau feed-forward --- }
  For T:=0 to N-1 do
   RMSNorm(C.X+T*D,@Lay^.FfnNorm[0],C.XN+T*D,D,M.NormEps);
  If Lay^.GateInp>=0 Then Begin
   { melange d'experts }
   MatMulT(M,Lay^.GateInp,C.XN,C.RL,N,C);
   For T:=0 to N-1 do Begin
    Pr:=C.RL+T*M.NExpert;
    Mx:=Pr[0];
    For E:=1 to M.NExpert-1 do If Pr[E]>Mx Then Mx:=Pr[E];
    Sum:=0;
    For E:=0 to M.NExpert-1 do Begin Pr[E]:=Exp(Pr[E]-Mx);Sum:=Sum+Pr[E];End;
    For E:=0 to M.NExpert-1 do Pr[E]:=Pr[E]/Sum;
    FillChar(Used,SizeOf(Used),0);
    Tot:=0;
    For Sel:=0 to M.NExpertUsed-1 do Begin
     Best:=-1;BV:=-1;
     For E:=0 to M.NExpert-1 do
      If(not Used[E])and(Pr[E]>BV)Then Begin BV:=Pr[E];Best:=E;End;
     Used[Best]:=True;
     TopI[Sel]:=Best;TopW[Sel]:=BV;
     Tot:=Tot+BV;
    End;
    If Tot<6.103515625e-5 Then Tot:=6.103515625e-5;
    For Sel:=0 to M.NExpertUsed-1 do Begin
     TopW[Sel]:=TopW[Sel]/Tot;
     If(M.ExpertWScale<>0)and(M.ExpertWScale<>1.0)Then
       TopW[Sel]:=TopW[Sel]*M.ExpertWScale;
    End;
    For I:=0 to D-1 do C.Acc[I]:=0;
    FF:=M.G.T[Lay^.UpExps].Ne[1];
    FgT:=C.Tmp;
    FuT:=C.Tmp+FF;
    For Sel:=0 to M.NExpertUsed-1 do Begin
     E:=TopI[Sel];
     MatMulExpert(M,Lay^.GateExps,E,C.XN+T*D,FgT,C);
     MatMulExpert(M,Lay^.UpExps,E,C.XN+T*D,FuT,C);
     For I:=0 to FF-1 do FgT[I]:=ActSilu(FgT[I])*FuT[I];
     MatMulExpert(M,Lay^.DownExps,E,FgT,C.OB+T*D,C);
     For I:=0 to D-1 do C.Acc[I]:=C.Acc[I]+TopW[Sel]*C.OB[T*D+I];
    End;
    For I:=0 to D-1 do C.OB[T*D+I]:=C.Acc[I];
   End;
  End
   Else Begin
    FF:=M.G.T[Lay^.FfnDown].Ne[0];
    If Lay^.FfnGate>=0 Then Begin
     GpuBatchBegin;
     MatMulT(M,Lay^.FfnGate,C.XN,C.FG,N,C);
     MatMulT(M,Lay^.FfnUp,C.XN,C.FU,N,C);
     GpuBatchEnd;
     If M.GeluFFN Then
      For T:=0 to N*FF-1 do C.Hid[T]:=ActGelu(C.FG[T])*C.FU[T]
     Else
      For T:=0 to N*FF-1 do C.Hid[T]:=ActSilu(C.FG[T])*C.FU[T];
    End
     Else Begin
      { gate et up fusionnes dans ffn_up (2*n_ff lignes) }
      MatMulT(M,Lay^.FfnUp,C.XN,C.FU,N,C);
      For T:=0 to N-1 do
       For I:=0 to FF-1 do
        C.Hid[T*FF+I]:=ActSilu(C.FU[T*2*FF+I])*C.FU[T*2*FF+FF+I];
     End;
    MatMulT(M,Lay^.FfnDown,C.Hid,C.OB,N,C);
   End;
  If Length(Lay^.PostFfnNorm)>0 Then
   For T:=0 to N-1 do RMSNorm(C.OB+T*D,@Lay^.PostFfnNorm[0],C.OB+T*D,D,
     M.NormEps);
  If M.ResidualScale<>1.0 Then
   For T:=0 to N*D-1 do C.OB[T]:=C.OB[T]*M.ResidualScale;
  For T:=0 to N*D-1 do C.X[T]:=C.X[T]+C.OB[T];
 End;
 { --- sortie : dernier jeton uniquement --- }
 RMSNorm(C.X+(N-1)*D,@M.OutputNorm[0],C.XN,D,M.NormEps);
 MatMulT(M,M.Output,C.XN,C.Logits,1,C);
 If Length(M.OutputBias)>0 Then
  For I:=0 to M.NVocab-1 do C.Logits[I]:=C.Logits[I]+M.OutputBias[I];
 If M.LogitScale<>0 Then
  For I:=0 to M.NVocab-1 do C.Logits[I]:=C.Logits[I]/M.LogitScale;
 If M.FinalSoftCap>0 Then
  For I:=0 to M.NVocab-1 do
    C.Logits[I]:=M.FinalSoftCap*FTanh(C.Logits[I]/M.FinalSoftCap);
 If Pos0+N>C.NPast Then C.NPast:=Pos0+N;
End;

{ ------------------------------------------------------------------ }
{ JSON minimal                                                        }
{ ------------------------------------------------------------------ }

Const
 JK_NULL=0; JK_BOOL=1; JK_INT=2; JK_FLOAT=3; JK_STR=4; JK_ARR=5; JK_OBJ=6;

Type
 PJ=^TJ;
 TJ=Record
  Kind:LongInt;
  B:Boolean;
  I:Int64;
  F:Double;
  S:AnsiString;
  Items:Array of PJ;
  Keys:TStrArray;
 End;

Var
 JErr:AnsiString;

Function JNew(K:LongInt):PJ;
Var
 P:PJ;
Begin
 New(P);
 P^.Kind:=K;P^.B:=False;P^.I:=0;P^.F:=0;P^.S:='';
 SetLength(P^.Items,0);SetLength(P^.Keys,0);
 JNew:=P;
End;

Procedure JAddItem(A:PJ;V:PJ);
Var
 N:LongInt;
Begin
 N:=Length(A^.Items);
 SetLength(A^.Items,N+1);
 A^.Items[N]:=V;
End;

Procedure JAddKey(A:PJ;Const K:AnsiString;V:PJ);
Var
 N,I:LongInt;
Begin
 For I:=0 to High(A^.Keys)do
  If A^.Keys[I]=K Then Begin A^.Items[I]:=V;Exit;End;
 N:=Length(A^.Items);
 SetLength(A^.Items,N+1);
 SetLength(A^.Keys,N+1);
 A^.Items[N]:=V;
 A^.Keys[N]:=K;
End;

Function JGet(O:PJ;Const K:AnsiString):PJ;
Var
 I:LongInt;
Begin
 JGet:=Nil;
 If(O=Nil)or(O^.Kind<>JK_OBJ)Then Exit;
 For I:=0 to High(O^.Keys)do
  If O^.Keys[I]=K Then Begin JGet:=O^.Items[I];Exit;End;
End;

Function JHas(O:PJ;Const K:AnsiString):Boolean;
Begin
 JHas:=JGet(O,K)<>Nil;
End;

Var
 JSrc:AnsiString;
 JPos:LongInt;
 JFail:Boolean;

Procedure JSkipWs;
Begin
 While(JPos<=Length(JSrc))and(JSrc[JPos]in[' ',#9,#10,#13])do Inc(JPos);
End;

Function JParseValue():PJ;Forward;

Function JParseString:AnsiString;
Var
 R:AnsiString;
 C:Char;
 Cp,Lo:LongWord;
Begin
 R:='';
 Inc(JPos);
 While True do Begin
  If JPos>Length(JSrc)Then Begin JFail:=True;JErr:='cha'+#140+'ne non termin'+
    #130+'e';Break;End;
  C:=JSrc[JPos];
  If C='"' Then Begin Inc(JPos);Break;End;
  If C='\' Then Begin
   Inc(JPos);
   If JPos>Length(JSrc)Then Begin JFail:=True;Break;End;
   C:=JSrc[JPos];
   Case C of
    'n':R:=R+#10;
    't':R:=R+#9;
    'r':R:=R+#13;
    'b':R:=R+#8;
    'f':R:=R+#12;
    '/':R:=R+'/';
    '\':R:=R+'\';
    '"':R:=R+'"';
    'u':Begin
     If JPos+4>Length(JSrc)Then Begin JFail:=True;Break;End;
     Cp:=LongWord(HexVal(JSrc[JPos+1]))*4096+LongWord(HexVal(JSrc[JPos+2]))*256+
         LongWord(HexVal(JSrc[JPos+3]))*16+LongWord(HexVal(JSrc[JPos+4]));
     Inc(JPos,4);
     If(Cp>=$D800)and(Cp<=$DBFF)and(JPos+6<=Length(JSrc))and(JSrc[JPos+
       1]='\')and(JSrc[JPos+2]='u')Then Begin
      Lo:=LongWord(HexVal(JSrc[JPos+3]))*4096+LongWord(HexVal(JSrc[JPos+
        4]))*256+
          LongWord(HexVal(JSrc[JPos+5]))*16+LongWord(HexVal(JSrc[JPos+6]));
      If(Lo>=$DC00)and(Lo<=$DFFF)Then Begin
       Cp:=$10000+((Cp-$D800)shl 10)+(Lo-$DC00);
       Inc(JPos,6);
      End;
     End;
     R:=R+CpToUtf8(Cp);
    End;
    Else Begin JFail:=True;JErr:=#130+'chappement inconnu';End;
   End;
   Inc(JPos);
  End
   Else Begin
    R:=R+C;
    Inc(JPos);
   End;
 End;
 JParseString:=R;
End;

Function JParseValue():PJ;
Var
 V,E:PJ;
 K:AnsiString;
 St:LongInt;
 T:AnsiString;
 IsF:Boolean;
 Code:LongInt;
 D:Double;
 N:Int64;
Begin
 JParseValue:=Nil;
 JSkipWs;
 If(JPos>Length(JSrc))or JFail Then Begin JFail:=True;Exit;End;
 Case JSrc[JPos]of
  '{':Begin
   V:=JNew(JK_OBJ);
   Inc(JPos);
   JSkipWs;
   If(JPos<=Length(JSrc))and(JSrc[JPos]='}')Then Begin
     Inc(JPos);JParseValue:=V;Exit;End;
   While True do Begin
    JSkipWs;
    If(JPos>Length(JSrc))or(JSrc[JPos]<>'"')Then Begin JFail:=True;JErr:='cl'+
      #130+' d''objet attendue';Exit;End;
    K:=JParseString;
    JSkipWs;
    If(JPos>Length(JSrc))or(JSrc[JPos]<>':')Then Begin
      JFail:=True;JErr:='":" attendu';Exit;End;
    Inc(JPos);
    E:=JParseValue();
    If JFail Then Exit;
    JAddKey(V,K,E);
    JSkipWs;
    If JPos>Length(JSrc)Then Begin JFail:=True;Exit;End;
    If JSrc[JPos]=',' Then Begin Inc(JPos);Continue;End;
    If JSrc[JPos]='}' Then Begin Inc(JPos);Break;End;
    JFail:=True;JErr:='"," ou "}" attendu';Exit;
   End;
   JParseValue:=V;
  End;
  '[':Begin
   V:=JNew(JK_ARR);
   Inc(JPos);
   JSkipWs;
   If(JPos<=Length(JSrc))and(JSrc[JPos]=']')Then Begin
     Inc(JPos);JParseValue:=V;Exit;End;
   While True do Begin
    E:=JParseValue();
    If JFail Then Exit;
    JAddItem(V,E);
    JSkipWs;
    If JPos>Length(JSrc)Then Begin JFail:=True;Exit;End;
    If JSrc[JPos]=',' Then Begin Inc(JPos);Continue;End;
    If JSrc[JPos]=']' Then Begin Inc(JPos);Break;End;
    JFail:=True;JErr:='"," ou "]" attendu';Exit;
   End;
   JParseValue:=V;
  End;
  '"':Begin
   V:=JNew(JK_STR);
   V^.S:=JParseString;
   JParseValue:=V;
  End;
  't':Begin
   If Copy(JSrc,JPos,4)='true' Then Begin V:=JNew(JK_BOOL);V^.B:=True;Inc(JPos,
     4);JParseValue:=V;End
   Else JFail:=True;
  End;
  'f':Begin
   If Copy(JSrc,JPos,5)='false' Then Begin V:=JNew(JK_BOOL);Inc(JPos,
     5);JParseValue:=V;End
   Else JFail:=True;
  End;
  'n':Begin
   If Copy(JSrc,JPos,4)='null' Then Begin V:=JNew(JK_NULL);Inc(JPos,
     4);JParseValue:=V;End
   Else JFail:=True;
  End;
  Else Begin
   St:=JPos;
   IsF:=False;
   While(JPos<=Length(JSrc))and(JSrc[JPos]in['0'..'9','-','+','.','e','E'])do
     Begin
    If JSrc[JPos]in['.','e','E']Then IsF:=True;
    Inc(JPos);
   End;
   T:=Copy(JSrc,St,JPos-St);
   If T='' Then Begin JFail:=True;JErr:='valeur JSON inattendue';Exit;End;
   If IsF Then Begin
    Val(T,D,Code);
    If Code<>0 Then Begin JFail:=True;Exit;End;
    V:=JNew(JK_FLOAT);V^.F:=D;
   End
    Else Begin
     Val(T,N,Code);
     If Code<>0 Then Begin
      Val(T,D,Code);
      If Code<>0 Then Begin JFail:=True;Exit;End;
      V:=JNew(JK_FLOAT);V^.F:=D;
     End
      Else Begin V:=JNew(JK_INT);V^.I:=N;V^.F:=N;End;
    End;
   JParseValue:=V;
  End;
 End;
End;

Function JParse(Const S:AnsiString):PJ;
Var
 V:PJ;
Begin
 JSrc:=S;JPos:=1;JFail:=False;JErr:='';
 V:=JParseValue();
 If not JFail Then Begin
  JSkipWs;
  If JPos<=Length(JSrc)Then JFail:=True;
 End;
 If JFail Then Begin
  If JErr='' Then JErr:='JSON invalide';
  JParse:=Nil;
 End
  Else JParse:=V;
End;

Function JEscapeStr(Const S:AnsiString):AnsiString;
Var
 R:AnsiString;
 I:LongInt;
 C:Byte;
Begin
 R:='"';
 For I:=1 to Length(S)do Begin
  C:=Ord(S[I]);
  Case C of
   34:R:=R+'\"';
   92:R:=R+'\\';
   8:R:=R+'\b';
   9:R:=R+'\t';
   10:R:=R+'\n';
   12:R:=R+'\f';
   13:R:=R+'\r';
   Else If C<32 Then R:=R+'\u00'+LoStr(HexStr2(C))
        Else R:=R+Chr(C);
  End;
 End;
 JEscapeStr:=R+'"';
End;

Function JFloatStr(F:Double):AnsiString;
Var
 S:AnsiString;
 I:LongInt;
Begin
 If(Frac(F)=0)and(Abs(F)<1.0e15)Then Begin
  Str(F:0:1,S);
  JFloatStr:=S;
  Exit;
 End;
 For I:=1 to 17 do Begin
  Str(F:0:I,S);
  If Abs(StrToFloatDef(S,0)-F)<=Abs(F)*1.0e-16 Then Break;
 End;
 While(Length(S)>1)and(S[Length(S)]='0')and(Pos('.',S)>0)do Delete(S,Length(S),
   1);
 JFloatStr:=S;
End;

Function JDump(V:PJ):AnsiString;
Var
 R:AnsiString;
 I:LongInt;
Begin
 If V=Nil Then Begin JDump:='null';Exit;End;
 Case V^.Kind of
  JK_NULL:JDump:='null';
  JK_BOOL:If V^.B Then JDump:='true' Else JDump:='false';
  JK_INT:JDump:=IStr(V^.I);
  JK_FLOAT:JDump:=JFloatStr(V^.F);
  JK_STR:JDump:=JEscapeStr(V^.S);
  JK_ARR:Begin
   R:='[';
   For I:=0 to High(V^.Items)do Begin
    If I>0 Then R:=R+',';
    R:=R+JDump(V^.Items[I]);
   End;
   JDump:=R+']';
  End;
  Else Begin
   R:='{';
   For I:=0 to High(V^.Items)do Begin
    If I>0 Then R:=R+',';
    R:=R+JEscapeStr(V^.Keys[I])+':'+JDump(V^.Items[I]);
   End;
   JDump:=R+'}';
  End;
 End;
End;

Function JIsTrue(V:PJ):Boolean;
Begin
 JIsTrue:=(V<>Nil)and(V^.Kind=JK_BOOL)and V^.B;
End;

{ ------------------------------------------------------------------ }
{ Convertisseur JSON schema -> grammaire GBNF                         }
{ ------------------------------------------------------------------ }

Type
 TRuleKV=Record
  Name,Rule:AnsiString;
 End;

Var
 SRules:Array of TRuleKV;
 SRefsInProgress:TStrArray;
 SErrors,SWarnings:TStrArray;
 SRoot:PJ;
 SDotAll:Boolean;

Const
 NPrim=12;
 NFmt=6;

Type
 TBuiltin=Record
  Name,Content,Deps:AnsiString;
 End;

Var
 PrimRules:Array[0..NPrim-1]of TBuiltin;
 FmtRules:Array[0..NFmt-1]of TBuiltin;

Procedure SetB(Var B:TBuiltin;Const N,C,D:AnsiString);
Begin
 B.Name:=N;B.Content:=C;B.Deps:=D;
End;

Procedure InitBuiltins;
Begin
 SetB(PrimRules[0],'boolean','("true" | "false")','');
 SetB(PrimRules[1],'decimal-part','[0-9]{1,16}','');
 SetB(PrimRules[2],'integral-part','[0] | [1-9] [0-9]{0,15}','');
 SetB(PrimRules[3],'number',
   '("-"? integral-part) ("." decimal-part)? ([eE] [-+]? integral-part)?',
   'integral-part,decimal-part');
 SetB(PrimRules[4],'integer','("-"? integral-part)','integral-part');
 SetB(PrimRules[5],'value','object | array | string | number | boolean | null',
   'object,array,string,number,boolean,null');
 SetB(PrimRules[6],'object',
   '"{" space ( string ":" space value ("," space string ":" space value)* )? '+
   'space "}"','string,value');
 SetB(PrimRules[7],'array','"[" space ( value ("," space value)* )? space "]"',
   'value');
 SetB(PrimRules[8],'uuid',
   '"\"" [0-9a-fA-F]{8} "-" [0-9a-fA-F]{4} "-" [0-9a-fA-F]{4} "-" [0-9a-fA-F]{'+
   '4} "-" [0-9a-fA-F]{12} "\""','');
 SetB(PrimRules[9],'char',
   '[^"\\\x7F\x00-\x1F] | [\\] (["\\bfnrt] | "u" [0-9a-fA-F]{4})','');
 SetB(PrimRules[10],'string','"\"" char* "\""','char');
 SetB(PrimRules[11],'null','"null"','');
 SetB(FmtRules[0],'date',
   '[0-9]{4} "-" ( "0" [1-9] | "1" [0-2] ) "-" ( "0" [1-9] | [1-2] [0-9] | "3"'+
   ' [0-1] )','');
 SetB(FmtRules[1],'time',
   '([01] [0-9] | "2" [0-3]) ":" [0-5] [0-9] ":" [0-5] [0-9] ( "." [0-9]{3} )?'+
   ' ( "Z" | ( "+" | "-" ) ( [01] [0-9] | "2" [0-3] ) ":" [0-5] [0-9] )','');
 SetB(FmtRules[2],'date-time','date "T" time','date,time');
 SetB(FmtRules[3],'date-string','"\"" date "\""','date');
 SetB(FmtRules[4],'time-string','"\"" time "\""','time');
 SetB(FmtRules[5],'date-time-string','"\"" date-time "\""','date-time');
End;

Function FindBuiltin(Const N:AnsiString;Var B:TBuiltin):Boolean;
Var
 I:LongInt;
Begin
 FindBuiltin:=True;
 For I:=0 to NPrim-1 do If PrimRules[I].Name=N Then Begin
   B:=PrimRules[I];Exit;End;
 For I:=0 to NFmt-1 do If FmtRules[I].Name=N Then Begin B:=FmtRules[I];Exit;End;
 FindBuiltin:=False;
End;

Function IsReservedName(Const N:AnsiString):Boolean;
Var
 B:TBuiltin;
Begin
 IsReservedName:=(N='root')or FindBuiltin(N,B);
End;

Function RuleIndex(Const N:AnsiString):LongInt;
Var
 I:LongInt;
Begin
 RuleIndex:=-1;
 For I:=0 to High(SRules)do If SRules[I].Name=N Then Begin
   RuleIndex:=I;Exit;End;
End;

Procedure SetRule(Const N,R:AnsiString);
Var
 I:LongInt;
Begin
 I:=RuleIndex(N);
 If I<0 Then Begin
  I:=Length(SRules);
  SetLength(SRules,I+1);
  SRules[I].Name:=N;
 End;
 SRules[I].Rule:=R;
End;

Function SchemaEscName(Const N:AnsiString):AnsiString;
Var
 R:AnsiString;
 I:LongInt;
 Last:Boolean;
Begin
 R:='';Last:=False;
 For I:=1 to Length(N)do Begin
  If N[I]in['a'..'z','A'..'Z','0'..'9','-']Then Begin R:=R+N[I];Last:=False;End
  Else Begin
   If not Last Then R:=R+'-';
   Last:=True;
  End;
 End;
 SchemaEscName:=R;
End;

Function AddRule(Const Name,Rule:AnsiString):AnsiString;
Var
 Esc,Key:AnsiString;
 I,K:LongInt;
Begin
 Esc:=SchemaEscName(Name);
 I:=RuleIndex(Esc);
 If(I<0)or(SRules[I].Rule=Rule)Then Begin
  SetRule(Esc,Rule);
  AddRule:=Esc;
  Exit;
 End;
 K:=0;
 While True do Begin
  Key:=Esc+IStr(K);
  I:=RuleIndex(Key);
  If(I<0)or(SRules[I].Rule=Rule)Then Break;
  Inc(K);
 End;
 SetRule(Key,Rule);
 AddRule:=Key;
End;

Function AddPrimitive(Const Name:AnsiString;Const B:TBuiltin):AnsiString;
Var
 N:AnsiString;
 Deps:TStrArray;
 I:LongInt;
 D:TBuiltin;
Begin
 N:=AddRule(Name,B.Content);
 If B.Deps<>'' Then Begin
  Deps:=SplitStr(B.Deps,',');
  For I:=0 to High(Deps)do Begin
   If not FindBuiltin(Deps[I],D)Then Begin
    AddStr(SErrors,'Rule '+Deps[I]+' not known');
    Continue;
   End;
   If RuleIndex(Deps[I])<0 Then AddPrimitive(Deps[I],D);
  End;
 End;
 AddPrimitive:=N;
End;

Function PrimRule(Const N:AnsiString):AnsiString;
Var
 B:TBuiltin;
Begin
 FindBuiltin(N,B);
 PrimRule:=AddPrimitive(N,B);
End;

Function VisitPrim(Const RuleName,TypeName:AnsiString):AnsiString;
Var
 B:TBuiltin;
Begin
 FindBuiltin(TypeName,B);
 If RuleName='root' Then VisitPrim:=AddPrimitive('root',B)
                    Else VisitPrim:=AddPrimitive(TypeName,B);
End;

Function FormatLiteral(Const S:AnsiString):AnsiString;
Var
 R:AnsiString;
 I:LongInt;
Begin
 R:='"';
 For I:=1 to Length(S)do Begin
  Case S[I]of
   #13:R:=R+'\r';
   #10:R:=R+'\n';
   '"':R:=R+'\"';
   '\':R:=R+'\\';
   Else R:=R+S[I];
  End;
 End;
 FormatLiteral:=R+'"';
End;

Function BuildRepetition(Const Item:AnsiString;MinI,MaxI:LongInt;Const
  Sep:AnsiString):AnsiString;
Var
 HasMax:Boolean;
 R:AnsiString;
 NM:LongInt;
Begin
 HasMax:=MaxI<>MaxLongInt;
 If MaxI=0 Then Begin BuildRepetition:='';Exit;End;
 If(MinI=0)and(MaxI=1)Then Begin BuildRepetition:=Item+'?';Exit;End;
 If Sep='' Then Begin
  If(MinI=1)and not HasMax Then Begin BuildRepetition:=Item+'+';Exit;End;
  If(MinI=0)and not HasMax Then Begin BuildRepetition:=Item+'*';Exit;End;
  If HasMax Then BuildRepetition:=Item+'{'+IStr(MinI)+','+IStr(MaxI)+'}'
            Else BuildRepetition:=Item+'{'+IStr(MinI)+',}';
  Exit;
 End;
 If MinI=0 Then NM:=0 Else NM:=MinI-1;
 If HasMax Then R:=Item+' '+BuildRepetition('('+Sep+' '+Item+')',NM,MaxI-1,'')
           Else R:=Item+' '+BuildRepetition('('+Sep+' '+Item+')',NM,MaxI,'');
 If MinI=0 Then R:='('+R+')?';
 BuildRepetition:=R;
End;

Function StrRepeat(Const S:AnsiString;N:LongInt):AnsiString;
Var
 R:AnsiString;
 I:LongInt;
Begin
 R:='';
 For I:=1 to N do R:=R+S;
 StrRepeat:=R;
End;

Const
 I64Min=Int64($8000000000000000);
 I64Max=Int64($7FFFFFFFFFFFFFFF);

Procedure BuildMinMaxInt(MinV,MaxV:Int64;Var
  Outp:AnsiString;DecimalsLeft:LongInt;TopLevel:Boolean);
Var
 HasMin,HasMax:Boolean;
 LessDec,MinD,MaxD,Digits:LongInt;
 MinS,MaxS:AnsiString;
 C:Char;
 Len:LongInt;
 RangeStart:Char;

 Procedure DigitRange(F,T:Char);
 Begin
  Outp:=Outp+'[';
  If F=T Then Outp:=Outp+F Else Outp:=Outp+F+'-'+T;
  Outp:=Outp+']';
 End;

 Procedure MoreDigits(MnD,MxD:LongInt);
 Begin
  Outp:=Outp+'[0-9]';
  If(MnD=MxD)and(MnD=1)Then Exit;
  Outp:=Outp+'{'+IStr(MnD);
  If MxD<>MnD Then Begin
   Outp:=Outp+',';
   If MxD<>MaxLongInt Then Outp:=Outp+IStr(MxD);
  End;
  Outp:=Outp+'}';
 End;

 Procedure UniformRange(Const From,To_:AnsiString);
 Var
  I,SubLen:LongInt;
  FromSub,ToSub,SubZeros,SubNines:AnsiString;
  ToReached:Boolean;
 Begin
  I:=0;
  While(I<Length(From))and(I<Length(To_))and(From[I+1]=To_[I+1])do Inc(I);
  If I>0 Then Outp:=Outp+'"'+Copy(From,1,I)+'"';
  If(I<Length(From))and(I<Length(To_))Then Begin
   If I>0 Then Outp:=Outp+' ';
   SubLen:=Length(From)-I-1;
   If SubLen>0 Then Begin
    FromSub:=Copy(From,I+2,Length(From));
    ToSub:=Copy(To_,I+2,Length(To_));
    SubZeros:=StrRepeat('0',SubLen);
    SubNines:=StrRepeat('9',SubLen);
    ToReached:=False;
    Outp:=Outp+'(';
    If FromSub=SubZeros Then Begin
     DigitRange(From[I+1],Chr(Ord(To_[I+1])-1));
     Outp:=Outp+' ';
     MoreDigits(SubLen,SubLen);
    End
     Else Begin
      Outp:=Outp+'['+From[I+1]+'] ';
      Outp:=Outp+'(';
      UniformRange(FromSub,SubNines);
      Outp:=Outp+')';
      If From[I+1]<Chr(Ord(To_[I+1])-1)Then Begin
       Outp:=Outp+' | ';
       If ToSub=SubNines Then Begin
        DigitRange(Chr(Ord(From[I+1])+1),To_[I+1]);
        ToReached:=True;
       End
        Else DigitRange(Chr(Ord(From[I+1])+1),Chr(Ord(To_[I+1])-1));
       Outp:=Outp+' ';
       MoreDigits(SubLen,SubLen);
      End;
     End;
    If not ToReached Then Begin
     Outp:=Outp+' | ';
     DigitRange(To_[I+1],To_[I+1]);
     Outp:=Outp+' ';
     UniformRange(SubZeros,ToSub);
    End;
    Outp:=Outp+')';
   End
    Else Outp:=Outp+'['+From[I+1]+'-'+To_[I+1]+']';
  End;
 End;

Begin
 HasMin:=MinV<>I64Min;
 HasMax:=MaxV<>I64Max;
 If HasMin and HasMax Then Begin
  If(MinV<0)and(MaxV<0)Then Begin
   Outp:=Outp+'"-" (';
   BuildMinMaxInt(-MaxV,-MinV,Outp,DecimalsLeft,True);
   Outp:=Outp+')';
   Exit;
  End;
  If MinV<0 Then Begin
   Outp:=Outp+'"-" (';
   BuildMinMaxInt(0,-MinV,Outp,DecimalsLeft,True);
   Outp:=Outp+') | ';
   MinV:=0;
  End;
  MinS:=IStr(MinV);
  MaxS:=IStr(MaxV);
  MinD:=Length(MinS);
  MaxD:=Length(MaxS);
  For Digits:=MinD to MaxD-1 do Begin
   UniformRange(MinS,StrRepeat('9',Digits));
   MinS:='1'+StrRepeat('0',Digits);
   Outp:=Outp+' | ';
  End;
  UniformRange(MinS,MaxS);
  Exit;
 End;
 LessDec:=DecimalsLeft-1;
 If LessDec<1 Then LessDec:=1;
 If HasMin Then Begin
  If MinV<0 Then Begin
   Outp:=Outp+'"-" (';
   BuildMinMaxInt(I64Min,-MinV,Outp,DecimalsLeft,False);
   Outp:=Outp+') | [0] | [1-9] ';
   MoreDigits(0,DecimalsLeft-1);
  End
   Else If MinV=0 Then Begin
    If TopLevel Then Begin
     Outp:=Outp+'[0] | [1-9] ';
     MoreDigits(0,LessDec);
    End
     Else MoreDigits(1,DecimalsLeft);
   End
   Else If MinV<=9 Then Begin
    C:=Chr(Ord('0')+MinV);
    If TopLevel Then RangeStart:='1' Else RangeStart:='0';
    If C>RangeStart Then Begin
     DigitRange(RangeStart,Chr(Ord(C)-1));
     Outp:=Outp+' ';
     MoreDigits(1,LessDec);
     Outp:=Outp+' | ';
    End;
    DigitRange(C,'9');
    Outp:=Outp+' ';
    MoreDigits(0,LessDec);
   End
   Else Begin
    MinS:=IStr(MinV);
    Len:=Length(MinS);
    C:=MinS[1];
    If C>'1' Then Begin
     If TopLevel Then DigitRange('1',Chr(Ord(C)-1))Else DigitRange('0',
       Chr(Ord(C)-1));
     Outp:=Outp+' ';
     MoreDigits(Len,LessDec);
     Outp:=Outp+' | ';
    End;
    DigitRange(C,C);
    Outp:=Outp+' (';
    BuildMinMaxInt(StrToIntDef(Copy(MinS,2,Length(MinS)),0),I64Max,Outp,LessDec,
      False);
    Outp:=Outp+')';
    If C<'9' Then Begin
     Outp:=Outp+' | ';
     DigitRange(Chr(Ord(C)+1),'9');
     Outp:=Outp+' ';
     MoreDigits(Len-1,LessDec);
    End;
   End;
  Exit;
 End;
 If HasMax Then Begin
  If MaxV>=0 Then Begin
   If TopLevel Then Begin
    Outp:=Outp+'"-" [1-9] ';
    MoreDigits(0,LessDec);
    Outp:=Outp+' | ';
   End;
   BuildMinMaxInt(0,MaxV,Outp,DecimalsLeft,True);
  End
   Else Begin
    Outp:=Outp+'"-" (';
    BuildMinMaxInt(-MaxV,I64Max,Outp,DecimalsLeft,False);
    Outp:=Outp+')';
   End;
 End;
End;

Function SchemaVisit(S:PJ;Const Name:AnsiString):AnsiString;Forward;

{ --- gestion des motifs (pattern) --- }

Function GbnfEscapeLength(Const P:AnsiString;Pos:LongInt):LongInt;
Var
 NHex,I:LongInt;
 C:Char;
Begin
 GbnfEscapeLength:=0;
 If(Pos+1>Length(P))or(P[Pos]<>'\')Then Exit;
 Case P[Pos+1]of
  'x':NHex:=2;
  'u':NHex:=4;
  'U':NHex:=8;
  't','r','n','\','"','[',']','-':Begin GbnfEscapeLength:=2;Exit;End;
  Else Exit;
 End;
 If Pos+2+NHex-1>Length(P)Then Exit;
 For I:=Pos+2 to Pos+1+NHex do Begin
  C:=P[I];
  If not(C in['0'..'9','a'..'f','A'..'F'])Then Exit;
 End;
 GbnfEscapeLength:=2+NHex;
End;

Type
 EPatternErr=Record
  Kind:LongInt;     { 0 = ok, 1 = non supporte, 2 = invalide }
  Msg:AnsiString;
 End;

Var
 PatErr:EPatternErr;
 PatSub:AnsiString;
 PatI,PatLen,PatDepth:LongInt;
 PatName:AnsiString;
 SubRuleIds:Array of TRuleKV;

Type
 TLit=Record
  S:AnsiString;
  IsLit:Boolean;
 End;
 TLitSeq=Array of TLit;

Function LitToRule(Const L:TLit):AnsiString;
Begin
 If L.IsLit Then LitToRule:='"'+L.S+'"' Else LitToRule:=L.S;
End;

Procedure PatFail(K:LongInt;Const M:AnsiString);
Begin
 If PatErr.Kind=0 Then Begin PatErr.Kind:=K;PatErr.Msg:=M;End;
End;

Function PatTransform():TLit;
Var
 Seq:TLitSeq;
 NSeq:LongInt;
 C:Char;
 Br,Lit,Nxt:AnsiString;
 Sq:AnsiString;
 EL:LongInt;
 Item:TLit;
 Nums:TStrArray;
 MinT,MaxT:Int64;
 Sub:AnsiString;
 SubLit:Boolean;
 K:LongInt;
 NonLit:Boolean;

 Procedure Push(Const S:AnsiString;IsL:Boolean);
 Begin
  SetLength(Seq,NSeq+1);
  Seq[NSeq].S:=S;Seq[NSeq].IsLit:=IsL;
  Inc(NSeq);
 End;

 Function JoinSeq:TLit;
 Var
  R,Lt:AnsiString;
  J:LongInt;
  Res:TLit;
 Begin
  R:='';Lt:='';
  For J:=0 to NSeq-1 do Begin
   If Seq[J].IsLit Then Lt:=Lt+Seq[J].S
   Else Begin
    If Lt<>'' Then Begin
     If R<>'' Then R:=R+' ';
     R:=R+'"'+Lt+'"';
     Lt:='';
    End;
    If R<>'' Then R:=R+' ';
    R:=R+Seq[J].S;
   End;
  End;
  If Lt<>'' Then Begin
   If R<>'' Then R:=R+' ';
   R:=R+'"'+Lt+'"';
  End;
  Res.S:=R;Res.IsLit:=False;
  JoinSeq:=Res;
 End;

 Function IsNonLiteral(Ch:Char):Boolean;
 Begin
  IsNonLiteral:=Ch in['|','.','(',')','[',']','{','}','*','+','?','^','$'];
 End;

Begin
 NSeq:=0;
 SetLength(Seq,0);
 While PatI<=PatLen do Begin
  If PatErr.Kind<>0 Then Break;
  C:=PatSub[PatI];
  If C='.' Then Begin
   If SDotAll Then Push(AddRule('dot','[\U00000000-\U0010FFFF]'),False)
              Else Push(AddRule('dot','[^\x0A\x0D]'),False);
   Inc(PatI);
  End
  Else If C='(' Then Begin
   Inc(PatI);
   If(PatI<=PatLen)and(PatSub[PatI]='?')Then Begin
    If(PatI+1<=PatLen)and(PatSub[PatI+1]=':')Then Inc(PatI,2)
    Else Begin PatFail(1,'unsupported group syntax');Break;End;
   End;
   Inc(PatDepth);
   If PatDepth>100 Then Begin PatFail(1,'pattern nesting too deep');Break;End;
   Item:=PatTransform();
   Push('('+LitToRule(Item)+')',False);
  End
  Else If C=')' Then Begin
   Inc(PatI);
   If PatDepth=0 Then Begin PatFail(2,'unbalanced parentheses');Break;End;
   Dec(PatDepth);
   PatTransform:=JoinSeq;
   Exit;
  End
  Else If(C='^')or(C='$')Then Begin PatFail(1,
    'anchor inside the pattern');Break;End
  Else If C='[' Then Begin
   Sq:='[';
   Inc(PatI);
   While(PatI<=PatLen)and(PatSub[PatI]<>']')do Begin
    If PatSub[PatI]='\' Then Begin
     EL:=GbnfEscapeLength(PatSub,PatI);
     If EL=0 Then Begin PatFail(1,
       'unsupported escape in character class');Break;End;
     Sq:=Sq+Copy(PatSub,PatI,EL);
     Inc(PatI,EL);
    End
     Else Begin Sq:=Sq+PatSub[PatI];Inc(PatI);End;
   End;
   If PatErr.Kind<>0 Then Break;
   If PatI>PatLen Then Begin PatFail(2,
     'unterminated character class');Break;End;
   Sq:=Sq+']';
   Inc(PatI);
   Push(Sq,False);
  End
  Else If C='|' Then Begin Push('|',False);Inc(PatI);End
  Else If(C='*')or(C='+')or(C='?')Then Begin
   If NSeq=0 Then Begin PatFail(2,'nothing to repeat');Break;End;
   Seq[NSeq-1].S:=LitToRule(Seq[NSeq-1])+C;
   Seq[NSeq-1].IsLit:=False;
   Inc(PatI);
  End
  Else If C='{' Then Begin
   Br:='{';
   Inc(PatI);
   While(PatI<=PatLen)and(PatSub[PatI]<>'}')do Begin Br:=Br+
     PatSub[PatI];Inc(PatI);End;
   If PatI>PatLen Then Begin PatFail(1,'unterminated curly brackets');Break;End;
   Br:=Br+'}';
   Inc(PatI);
   Nums:=SplitStr(Copy(Br,2,Length(Br)-2),',');
   MinT:=0;MaxT:=MaxLongInt;
   If(Length(Nums)<>1)and(Length(Nums)<>2)Then Begin PatFail(1,
     'wrong number of values in curly brackets');Break;End;
   If Length(Nums)=1 Then Begin
    If not ParseInt(Nums[0],MinT)Then Begin PatFail(1,
      'invalid number in curly brackets');Break;End;
    MaxT:=MinT;
   End
    Else Begin
     If Nums[0]<>'' Then If not ParseInt(Nums[0],MinT)Then Begin PatFail(1,
       'invalid number in curly brackets');Break;End;
     If Nums[1]<>'' Then If not ParseInt(Nums[1],MaxT)Then Begin PatFail(1,
       'invalid number in curly brackets');Break;End;
    End;
   If NSeq=0 Then Begin PatFail(2,'nothing to repeat');Break;End;
   Sub:=Seq[NSeq-1].S;
   SubLit:=Seq[NSeq-1].IsLit;
   If not SubLit Then Begin
    K:=-1;
    For EL:=0 to High(SubRuleIds)do If SubRuleIds[EL].Name=Sub Then K:=EL;
    If K<0 Then Begin
     K:=Length(SubRuleIds);
     SetLength(SubRuleIds,K+1);
     SubRuleIds[K].Name:=Sub;
     SubRuleIds[K].Rule:=AddRule(PatName+'-'+IStr(K+1),Sub);
    End;
    Sub:=SubRuleIds[K].Rule;
   End;
   If SubLit Then Seq[NSeq-1].S:=BuildRepetition('"'+Sub+'"',MinT,MaxT,'')
             Else Seq[NSeq-1].S:=BuildRepetition(Sub,MinT,MaxT,'');
   Seq[NSeq-1].IsLit:=False;
  End
  Else Begin
   Lit:='';
   While PatI<=PatLen do Begin
    If PatSub[PatI]='\' Then Begin
     If PatI=PatLen Then Begin PatFail(2,'trailing backslash');Break;End;
     Nxt:=PatSub[PatI+1];
     If Nxt[1]in['^','$','.','[',']','(',')','|','{','}','*','+','?']Then Begin
      Inc(PatI);
      Lit:=Lit+PatSub[PatI];
      Inc(PatI);
     End
      Else Begin
       EL:=GbnfEscapeLength(PatSub,PatI);
       If EL=0 Then Begin PatFail(1,'unsupported escape');Break;End;
       Lit:=Lit+Copy(PatSub,PatI,EL);
       Inc(PatI,EL);
      End;
    End
    Else If PatSub[PatI]='"' Then Begin Lit:=Lit+'\"';Inc(PatI);End
    Else Begin
     NonLit:=IsNonLiteral(PatSub[PatI]);
     If(not NonLit)and((PatI=PatLen)or(Lit='')or(PatSub[PatI+1]='.')or not
       IsNonLiteral(PatSub[PatI+1]))Then Begin
      Lit:=Lit+PatSub[PatI];Inc(PatI);
     End
      Else Break;
    End;
   End;
   If PatErr.Kind<>0 Then Break;
   If Lit='' Then Begin PatFail(1,'unsupported character: '+C);Break;End;
   Push(Lit,True);
  End;
 End;
 PatTransform:=JoinSeq;
End;

Function VisitPattern(Const Pattern,Name:AnsiString):AnsiString;
Var
 Snap:Array of TRuleKV;
 R:TLit;
Begin
 Snap:=Copy(SRules,0,Length(SRules));
 If(Length(Pattern)<2)or(Pattern[1]<>'^')or(Pattern[Length(Pattern)]<>'$')Then
   Begin
  AddStr(SWarnings,'pattern '+Pattern+
    ' is not supported (not anchored with ''^'' and ''$''), accepting any stri'+
    'ng');
  VisitPattern:=AddRule(Name,PrimRule('string'));
  Exit;
 End;
 PatSub:=Copy(Pattern,2,Length(Pattern)-2);
 PatI:=1;PatLen:=Length(PatSub);PatDepth:=0;PatName:=Name;
 PatErr.Kind:=0;PatErr.Msg:='';
 SetLength(SubRuleIds,0);
 R:=PatTransform();
 If(PatErr.Kind=0)and(PatDepth<>0)Then PatFail(2,'unbalanced parentheses');
 If PatErr.Kind=1 Then Begin
  SRules:=Snap;
  AddStr(SWarnings,'pattern '+Pattern+' is not supported ('+PatErr.Msg+
    '), accepting any string');
  VisitPattern:=AddRule(Name,PrimRule('string'));
  Exit;
 End;
 If PatErr.Kind=2 Then Begin
  SRules:=Snap;
  AddStr(SErrors,'Invalid pattern '+Pattern+': '+PatErr.Msg);
  VisitPattern:='';
  Exit;
 End;
 VisitPattern:=AddRule(Name,'"\"" ('+LitToRule(R)+') "\""');
End;

{ --- chaines interdites (trie) --- }

Type
 TTrieNode=Record
  Cps:Array of LongInt;
  Kids:Array of LongInt;
  Terminal:Boolean;
 End;

Var
 TrieNodes:Array of TTrieNode;

Function TrieNewNode:LongInt;
Var
 N:LongInt;
Begin
 N:=Length(TrieNodes);
 SetLength(TrieNodes,N+1);
 SetLength(TrieNodes[N].Cps,0);
 SetLength(TrieNodes[N].Kids,0);
 TrieNodes[N].Terminal:=False;
 TrieNewNode:=N;
End;

Function NotStrings(Const Strs:TStrArray):AnsiString;
Var
 I,J,Cur,K,Found:LongInt;
 Cps,Offs:TIntArray;
 CharRule:AnsiString;
 Outp:AnsiString;

 Procedure Visit(Idx:LongInt);
 Var
  Rejects,C:AnsiString;
  First:Boolean;
  Q:LongInt;
 Begin
  Rejects:='';First:=True;
  For Q:=0 to High(TrieNodes[Idx].Cps)do Begin
   C:=CpToUtf8(TrieNodes[Idx].Cps[Q]);
   Rejects:=Rejects+C;
   If First Then First:=False Else Outp:=Outp+' | ';
   Outp:=Outp+'['+C+']';
   If Length(TrieNodes[TrieNodes[Idx].Kids[Q]].Cps)>0 Then Begin
    Outp:=Outp+' (';
    Visit(TrieNodes[Idx].Kids[Q]);
    Outp:=Outp+')';
   End
    Else Outp:=Outp+' '+CharRule+'+';
  End;
  If Length(TrieNodes[Idx].Cps)>0 Then
   Outp:=Outp+' | [^"'+Rejects+'] '+CharRule+'*';
 End;

Begin
 SetLength(TrieNodes,0);
 TrieNewNode;
 For I:=0 to High(Strs)do Begin
  Utf8ToCps(Strs[I],Cps,Offs);
  Cur:=0;
  For J:=0 to High(Cps)do Begin
   Found:=-1;
   For K:=0 to High(TrieNodes[Cur].Cps)do
    If TrieNodes[Cur].Cps[K]=Cps[J]Then Found:=TrieNodes[Cur].Kids[K];
   If Found<0 Then Begin
    Found:=TrieNewNode;
    K:=Length(TrieNodes[Cur].Cps);
    SetLength(TrieNodes[Cur].Cps,K+1);
    SetLength(TrieNodes[Cur].Kids,K+1);
    While(K>0)and(TrieNodes[Cur].Cps[K-1]>Cps[J])do Begin
     TrieNodes[Cur].Cps[K]:=TrieNodes[Cur].Cps[K-1];
     TrieNodes[Cur].Kids[K]:=TrieNodes[Cur].Kids[K-1];
     Dec(K);
    End;
    TrieNodes[Cur].Cps[K]:=Cps[J];
    TrieNodes[Cur].Kids[K]:=Found;
   End;
   Cur:=Found;
  End;
  TrieNodes[Cur].Terminal:=True;
 End;
 CharRule:=PrimRule('char');
 Outp:='["] ( ';
 Visit(0);
 Outp:=Outp+' )';
 If not TrieNodes[0].Terminal Then Outp:=Outp+'?';
 Outp:=Outp+' ["]';
 NotStrings:=Outp;
End;

Function JoinStrs(Const A:TStrArray;Const Sep:AnsiString):AnsiString;
Var
 I:LongInt;
 R:AnsiString;
Begin
 R:='';
 For I:=0 to High(A)do Begin
  If I>0 Then R:=R+Sep;
  R:=R+A[I];
 End;
 JoinStrs:=R;
End;

Function ResolveRefTarget(Const Ref:AnsiString):PJ;
Var
 Toks:TStrArray;
 I:LongInt;
 T:PJ;
 Idx:Int64;
Begin
 ResolveRefTarget:=Nil;
 Toks:=SplitStr(Copy(Ref,2,Length(Ref)-1),'/');
 T:=SRoot;
 For I:=1 to High(Toks)do Begin
  If T=Nil Then Exit;
  If(T^.Kind=JK_OBJ)and JHas(T,Toks[I])Then T:=JGet(T,Toks[I])
  Else If T^.Kind=JK_ARR Then Begin
   If not ParseInt(Toks[I],Idx)or(Idx<0)or(Idx>=Length(T^.Items))Then Exit;
   T:=T^.Items[Idx];
  End
   Else Exit;
 End;
 ResolveRefTarget:=T;
End;

Function SchemaIsRefBusy(Const Ref:AnsiString):Boolean;
Var
 I:LongInt;
Begin
 SchemaIsRefBusy:=False;
 For I:=0 to High(SRefsInProgress)do If SRefsInProgress[I]=Ref Then
   SchemaIsRefBusy:=True;
End;

Function ResolveRef(Const Ref:AnsiString):AnsiString;
Var
 P:LongInt;
 Frag,RefName:AnsiString;
 T:PJ;
 I:LongInt;
Begin
 P:=Pos('#',Ref);
 If P>0 Then Frag:=Copy(Ref,P+1,Length(Ref))Else Frag:=Ref;
 RefName:='ref'+SchemaEscName(Frag);
 If(RuleIndex(RefName)<0)and not SchemaIsRefBusy(Ref)Then Begin
  T:=ResolveRefTarget(Ref);
  If T=Nil Then Begin
   AddStr(SErrors,'Unresolved $ref '+Ref);
   ResolveRef:='';
   Exit;
  End;
  AddStr(SRefsInProgress,Ref);
  RefName:=SchemaVisit(T,RefName);
  I:=High(SRefsInProgress);
  SetLength(SRefsInProgress,I);
 End;
 ResolveRef:=RefName;
End;

Function BuildObjectRule(Const PropNames:TStrArray;Const PropSchemas:Array of
  PJ;
                         Const Required:TStrArray;Const Name:AnsiString;
                         HasAdd:Boolean;AddSchema:PJ;AddIsAny:Boolean):AnsiString;
Var
 ReqProps,OptProps:TStrArray;
 KvNames:Array of TRuleKV;
 I,J:LongInt;
 PropRuleName,Pfx,SubName,ValueRule,KeyRule,KvRule,Rule:AnsiString;
 IsReq:Boolean;

 Function KvOf(Const K:AnsiString):AnsiString;
 Var
  Q:LongInt;
 Begin
  KvOf:='';
  For Q:=0 to High(KvNames)do If KvNames[Q].Name=K Then Begin
    KvOf:=KvNames[Q].Rule;Exit;End;
 End;

 Procedure SetKv(Const K,V:AnsiString);
 Var
  Q:LongInt;
 Begin
  For Q:=0 to High(KvNames)do If KvNames[Q].Name=K Then Begin
    KvNames[Q].Rule:=V;Exit;End;
  Q:=Length(KvNames);
  SetLength(KvNames,Q+1);
  KvNames[Q].Name:=K;KvNames[Q].Rule:=V;
 End;

 Function GetRec(Const
   Ks:TStrArray;First:Integer;FirstIsOpt:Boolean):AnsiString;
 Var
  Res,KvName,CommaRef,K:AnsiString;
  Rest:TStrArray;
  Q:LongInt;
 Begin
  Res:='';
  If First>High(Ks)Then Begin GetRec:='';Exit;End;
  K:=Ks[First];
  KvName:=KvOf(K);
  CommaRef:='( "," space '+KvName+' )';
  If FirstIsOpt Then Begin
   If K='*' Then Res:=CommaRef+'*' Else Res:=CommaRef+'?';
  End
   Else Begin
    If K='*' Then Res:=KvName+' '+CommaRef+'*' Else Res:=KvName;
   End;
  If First<High(Ks)Then Begin
   SetLength(Rest,0);
   For Q:=First+1 to High(Ks)do AddStr(Rest,Ks[Q]);
   If Pfx='' Then
    Res:=Res+' '+AddRule(K+'-rest',GetRec(Rest,0,True))
   Else
    Res:=Res+' '+AddRule(Name+'-'+K+'-rest',GetRec(Rest,0,True));
  End;
  GetRec:=Res;
 End;

Var
 Sub:TStrArray;
 Q:LongInt;
Begin
 SetLength(ReqProps,0);SetLength(OptProps,0);SetLength(KvNames,0);
 If Name='' Then Pfx:='' Else Pfx:=Name+'-';
 For I:=0 to High(PropNames)do Begin
  PropRuleName:=SchemaVisit(PropSchemas[I],Pfx+PropNames[I]);
  SetKv(PropNames[I],AddRule(Pfx+PropNames[I]+'-kv',
        FormatLiteral(JEscapeStr(PropNames[I]))+' space ":" space '+
          PropRuleName));
  IsReq:=False;
  For J:=0 to High(Required)do If Required[J]=PropNames[I]Then IsReq:=True;
  If IsReq Then AddStr(ReqProps,PropNames[I])Else AddStr(OptProps,PropNames[I]);
 End;
 If HasAdd Then Begin
  SubName:=Pfx+'additional';
  If not AddIsAny Then ValueRule:=SchemaVisit(AddSchema,SubName+'-value')
                  Else ValueRule:=PrimRule('value');
  If Length(PropNames)=0 Then KeyRule:=PrimRule('string')
  Else KeyRule:=AddRule(SubName+'-k',NotStrings(PropNames));
  KvRule:=AddRule(SubName+'-kv',KeyRule+' ":" space '+ValueRule);
  SetKv('*',KvRule);
  AddStr(OptProps,'*');
 End;
 If(Length(ReqProps)=0)and(Length(OptProps)=0)Then Begin
  BuildObjectRule:='"{" space "}"';
  Exit;
 End;
 Rule:='"{" space ';
 For I:=0 to High(ReqProps)do Begin
  If I>0 Then Rule:=Rule+' "," space ';
  Rule:=Rule+KvOf(ReqProps[I]);
 End;
 If Length(OptProps)>0 Then Begin
  Rule:=Rule+' (';
  If Length(ReqProps)>0 Then Rule:=Rule+' "," space ( ';
  For I:=0 to High(OptProps)do Begin
   If I>0 Then Rule:=Rule+' | ';
   SetLength(Sub,0);
   For Q:=I to High(OptProps)do AddStr(Sub,OptProps[Q]);
   Rule:=Rule+GetRec(Sub,0,False);
  End;
  If Length(ReqProps)>0 Then Rule:=Rule+' )';
  Rule:=Rule+' )?';
 End;
 Rule:=Rule+' space "}"';
 BuildObjectRule:=Rule;
End;

Function PJStrIs(V:PJ;Const S:AnsiString):Boolean;
Begin
 PJStrIs:=(V<>Nil)and(V^.Kind=JK_STR)and(V^.S=S);
End;

Function CopyObjWithType(S:PJ;Const T:AnsiString):PJ;
Var
 R,TV:PJ;
 I:LongInt;
Begin
 R:=JNew(JK_OBJ);
 For I:=0 to High(S^.Keys)do
  If S^.Keys[I]<>'type' Then JAddKey(R,S^.Keys[I],S^.Items[I]);
 TV:=JNew(JK_STR);TV^.S:=T;
 JAddKey(R,'type',TV);
 CopyObjWithType:=R;
End;

Function SchemaIsAny(S:PJ):Boolean;
Var
 Ap:PJ;
Begin
 SchemaIsAny:=False;
 If(S=Nil)or(S^.Kind<>JK_OBJ)Then Exit;
 If JHas(S,'$ref')or JHas(S,'oneOf')or JHas(S,'anyOf')or JHas(S,'type')or
   JHas(S,'const')or
    JHas(S,'enum')or JHas(S,'properties')or JHas(S,'allOf')or JHas(S,'items')or
      JHas(S,'prefixItems')or
    JHas(S,'pattern')or JHas(S,'minLength')or JHas(S,'maxLength')or JHas(S,
      'format')Then Exit;
 Ap:=JGet(S,'additionalProperties');
 If(Ap<>Nil)and not JIsTrue(Ap)Then Exit;
 SchemaIsAny:=True;
End;

Function GetCount(S:PJ;Const Key:AnsiString;Def:LongInt):LongInt;
Var
 V:PJ;
Begin
 V:=JGet(S,Key);
 If V=Nil Then Begin GetCount:=Def;Exit;End;
 If(V^.Kind<>JK_INT)or(V^.I<0)Then Begin
  AddStr(SErrors,Key+' must be a non-negative integer');
  GetCount:=Def;
  Exit;
 End;
 GetCount:=V^.I;
End;

Function GetBound(S:PJ;Const Key:AnsiString;RoundUp:Boolean):Int64;
Var
 V:PJ;
Begin
 V:=JGet(S,Key);
 If V^.Kind=JK_INT Then GetBound:=V^.I
 Else If V^.Kind=JK_FLOAT Then Begin
  If RoundUp Then GetBound:=Trunc(FCeil(V^.F))Else
    GetBound:=Trunc(FFloor(V^.F));
 End
  Else Begin
   AddStr(SErrors,Key+' must be a number');
   GetBound:=0;
  End;
End;

Function SchemaVisit(S:PJ;Const Name:AnsiString):AnsiString;
Var
 RuleName,SubName,TypeName,Key,Rule,ItemRule,Fmt,PrimName,CharRule,
   Res:AnsiString;
 TV,Alts,Props,Ap,V:PJ;
 EnumKeys:TStrArray;
 EnumCnt:TIntArray;
 EnumInter:TStrArray;
 I,J,Q_,MinI,MaxI,MinL,MaxL:LongInt;
 Rules:TStrArray;
 HasProps:Boolean;
 PN:TStrArray;
 PS:Array of PJ;
 Req:TStrArray;
 MnV,MxV:Int64;
 Tmp:AnsiString;
 AllOfRes:AnsiString;

 { allOf : fusionne les proprietes }
 Procedure AddComponent(Comp:PJ;IsReq:Boolean);
 Var
  Pr:PJ;
  Q,J2,K2:LongInt;
  Tmp2:AnsiString;
 Begin
  If Comp=Nil Then Exit;
  If JHas(Comp,'$ref')Then Begin
   If JGet(Comp,'$ref')^.Kind=JK_STR Then
     AddComponent(ResolveRefTarget(JGet(Comp,'$ref')^.S),IsReq);
   Exit;
  End;
  If JHas(Comp,'enum')and(JGet(Comp,'enum')^.Kind=JK_ARR)Then Begin
   For Q:=0 to High(JGet(Comp,'enum')^.Items)do Begin
    Tmp2:=FormatLiteral(JDump(JGet(Comp,'enum')^.Items[Q]));
    J2:=-1;
    For K2:=0 to High(EnumKeys)do If EnumKeys[K2]=Tmp2 Then J2:=K2;
    If J2<0 Then Begin
     AddStr(EnumKeys,Tmp2);AddInt(EnumCnt,1);
    End
     Else Inc(EnumCnt[J2]);
   End;
  End;
  If JHas(Comp,'properties')Then Begin
   Pr:=JGet(Comp,'properties');
   For Q:=0 to High(Pr^.Keys)do Begin
    SetLength(PS,Length(PN)+1);
    PS[Length(PN)]:=Pr^.Items[Q];
    AddStr(PN,Pr^.Keys[Q]);
    If IsReq Then AddStr(Req,Pr^.Keys[Q]);
   End;
  End;
 End;

Begin
 Res:='';
 If IsReservedName(Name)Then RuleName:=Name+'-'
 Else If Name='' Then RuleName:='root'
 Else RuleName:=Name;
 If Name='' Then SubName:='' Else SubName:=Name+'-';
 If(S=Nil)or(S^.Kind<>JK_OBJ)Then Begin
  AddStr(SErrors,'schema must be an object');
  SchemaVisit:='';
  Exit;
 End;
 If JHas(S,'$ref')Then Begin
  If JGet(S,'$ref')^.Kind<>JK_STR Then Begin AddStr(SErrors,
    '$ref must be a string');SchemaVisit:='';Exit;End;
  If Copy(JGet(S,'$ref')^.S,1,2)<>'#/' Then Begin
   AddStr(SErrors,'unsupported $ref '+JGet(S,'$ref')^.S+
     ', only references into the same document are supported');
   SchemaVisit:='';Exit;
  End;
  SchemaVisit:=AddRule(RuleName,ResolveRef(JGet(S,'$ref')^.S));
  Exit;
 End;
 If JHas(S,'oneOf')or JHas(S,'anyOf')Then Begin
  If JHas(S,'oneOf')Then Alts:=JGet(S,'oneOf')Else Alts:=JGet(S,'anyOf');
  If(Alts^.Kind<>JK_ARR)or(Length(Alts^.Items)=0)Then Begin
   AddStr(SErrors,'oneOf/anyOf must be a non-empty array of schemas');
   SchemaVisit:='';Exit;
  End;
  SetLength(Rules,0);
  For I:=0 to High(Alts^.Items)do Begin
   If Name='' Then Tmp:='alternative-' Else Tmp:=Name+'-';
   AddStr(Rules,SchemaVisit(Alts^.Items[I],Tmp+IStr(I)));
  End;
  SchemaVisit:=AddRule(RuleName,JoinStrs(Rules,' | '));
  Exit;
 End;
 TV:=JGet(S,'type');
 If(TV<>Nil)and(TV^.Kind=JK_ARR)Then Begin
  If Length(TV^.Items)=0 Then Begin AddStr(SErrors,
    'type must not be empty');SchemaVisit:='';Exit;End;
  SetLength(Rules,0);
  For I:=0 to High(TV^.Items)do Begin
   If TV^.Items[I]^.Kind<>JK_STR Then Begin AddStr(SErrors,
     'type must be a string or an array of strings');Break;End;
   If Name='' Then Tmp:='alternative-' Else Tmp:=Name+'-';
   AddStr(Rules,SchemaVisit(CopyObjWithType(S,TV^.Items[I]^.S),Tmp+IStr(I)));
  End;
  SchemaVisit:=AddRule(RuleName,JoinStrs(Rules,' | '));
  Exit;
 End;
 If JHas(S,'const')Then Begin
  SchemaVisit:=AddRule(RuleName,FormatLiteral(JDump(JGet(S,'const'))));
  Exit;
 End;
 If JHas(S,'enum')Then Begin
  Alts:=JGet(S,'enum');
  If(Alts^.Kind<>JK_ARR)or(Length(Alts^.Items)=0)Then Begin
   AddStr(SErrors,'enum must be a non-empty array');SchemaVisit:='';Exit;
  End;
  SetLength(Rules,0);
  For I:=0 to High(Alts^.Items)do AddStr(Rules,
    FormatLiteral(JDump(Alts^.Items[I])));
  SchemaVisit:=AddRule(RuleName,'('+JoinStrs(Rules,' | ')+')');
  Exit;
 End;
 If(TV<>Nil)and(TV^.Kind<>JK_STR)and(TV^.Kind<>JK_NULL)Then Begin
  AddStr(SErrors,
    'type must be a string or an array of strings');SchemaVisit:='';Exit;
 End;
 If(TV<>Nil)and(TV^.Kind=JK_STR)Then TypeName:=TV^.S Else TypeName:='';
 Ap:=JGet(S,'additionalProperties');
 HasProps:=JHas(S,'properties')or((Ap<>Nil)and not JIsTrue(Ap));
 If TypeName='' Then Begin
  If HasProps Then TypeName:='object'
  Else If JHas(S,'allOf')Then TypeName:='@allOf'
  Else If JHas(S,'items')or JHas(S,'prefixItems')Then TypeName:='array'
  Else If JHas(S,'pattern')or JHas(S,'minLength')or JHas(S,'maxLength')or
    JHas(S,'format')Then TypeName:='string'
  Else TypeName:='@any';
 End
  Else If((TypeName='object')and not HasProps)or(TypeName='string')Then Begin
   If JHas(S,'allOf')and((TypeName='string')or not HasProps)Then
     TypeName:='@allOf';
  End;
 If TypeName='@any' Then Begin
  SchemaVisit:=AddRule(RuleName,PrimRule('value'));
  Exit;
 End;
 If TypeName='@allOf' Then Begin
  Alts:=JGet(S,'allOf');
  If(Alts^.Kind<>JK_ARR)or(Length(Alts^.Items)=0)Then Begin
   AddStr(SErrors,'allOf must be a non-empty array');SchemaVisit:='';Exit;
  End;
  SetLength(PN,0);SetLength(PS,0);SetLength(Req,0);
  SetLength(EnumKeys,0);SetLength(EnumCnt,0);SetLength(EnumInter,0);
  For I:=0 to High(Alts^.Items)do Begin
   V:=Alts^.Items[I];
   If JHas(V,'anyOf')Then Begin
    For J:=0 to High(JGet(V,'anyOf')^.Items)do AddComponent(JGet(V,
      'anyOf')^.Items[J],False);
   End
    Else AddComponent(V,True);
  End;
  If Length(EnumKeys)>0 Then Begin
   { tri alphabetique (std::map) puis intersection }
   For I:=1 to High(EnumKeys)do Begin
    Tmp:=EnumKeys[I];J:=EnumCnt[I];
    Q_:=I-1;
    While(Q_>=0)and(EnumKeys[Q_]>Tmp)do Begin
     EnumKeys[Q_+1]:=EnumKeys[Q_];EnumCnt[Q_+1]:=EnumCnt[Q_];Dec(Q_);
    End;
    EnumKeys[Q_+1]:=Tmp;EnumCnt[Q_+1]:=J;
   End;
   For I:=0 to High(EnumKeys)do
    If EnumCnt[I]=Length(Alts^.Items)Then AddStr(EnumInter,EnumKeys[I]);
   If Length(EnumInter)>0 Then Begin
    SchemaVisit:=AddRule(RuleName,'('+JoinStrs(EnumInter,' | ')+')');
    Exit;
   End;
  End;
  SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,Name,False,Nil,
    False));
  Exit;
 End;
 If TypeName='object' Then Begin
  Props:=JGet(S,'properties');
  If(Props=Nil)and((Ap=Nil)or JIsTrue(Ap))Then Begin
   SchemaVisit:=AddRule(RuleName,PrimRule('object'));
   Exit;
  End;
  SetLength(PN,0);SetLength(PS,0);SetLength(Req,0);
  If(Props<>Nil)Then Begin
   If Props^.Kind<>JK_OBJ Then Begin AddStr(SErrors,
     'properties must be an object');SchemaVisit:='';Exit;End;
   For I:=0 to High(Props^.Keys)do Begin
    AddStr(PN,Props^.Keys[I]);
    SetLength(PS,Length(PN));
    PS[Length(PN)-1]:=Props^.Items[I];
   End;
  End;
  V:=JGet(S,'required');
  If(V<>Nil)and(V^.Kind=JK_ARR)Then
   For I:=0 to High(V^.Items)do If V^.Items[I]^.Kind=JK_STR Then AddStr(Req,
     V^.Items[I]^.S);
  If Ap<>Nil Then Begin
   If Ap^.Kind=JK_BOOL Then Begin
    If Ap^.B Then SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,Name,
      True,Nil,True))
             Else SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,Name,
               False,Nil,False));
   End
    Else If Ap^.Kind=JK_OBJ Then
     SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,Name,True,Ap,
       False))
    Else Begin
     AddStr(SErrors,
       'additionalProperties must be a boolean or a schema');SchemaVisit:='';
    End;
  End
   Else Begin
    If Props=Nil Then SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,
      Name,True,Nil,True))
    Else SchemaVisit:=AddRule(RuleName,BuildObjectRule(PN,PS,Req,Name,False,Nil,
      False));
   End;
  Exit;
 End;
 If TypeName='array' Then Begin
  V:=Nil;
  If JHas(S,'items')Then Key:='items' Else If JHas(S,'prefixItems')Then
    Key:='prefixItems' Else Key:='';
  If Key<>'' Then V:=JGet(S,Key);
  If SchemaIsAny(V)Then V:=Nil;
  If(V<>Nil)and(V^.Kind=JK_ARR)Then Begin
   Rule:='"[" space ';
   For I:=0 to High(V^.Items)do Begin
    If I>0 Then Rule:=Rule+' "," space ';
    Rule:=Rule+SchemaVisit(V^.Items[I],SubName+'tuple-'+IStr(I));
   End;
   Rule:=Rule+' space "]"';
   SchemaVisit:=AddRule(RuleName,Rule);
   Exit;
  End;
  MinI:=GetCount(S,'minItems',0);
  MaxI:=GetCount(S,'maxItems',-1);
  If(V=Nil)and(MinI=0)and(MaxI<0)Then Begin
   SchemaVisit:=VisitPrim(RuleName,'array');
   Exit;
  End;
  If V=Nil Then ItemRule:=AddRule(SubName+'item',PrimRule('value'))
  Else ItemRule:=SchemaVisit(V,SubName+'item');
  If MaxI<0 Then MaxI:=MaxLongInt;
  SchemaVisit:=AddRule(RuleName,'"[" space '+BuildRepetition(ItemRule,MinI,MaxI,
    '"," space')+' space "]"');
  Exit;
 End;
 If TypeName='string' Then Begin
  If JHas(S,'pattern')Then Begin
   If JGet(S,'pattern')^.Kind<>JK_STR Then Begin AddStr(SErrors,
     'pattern must be a string');SchemaVisit:='';Exit;End;
   SchemaVisit:=VisitPattern(JGet(S,'pattern')^.S,RuleName);
   Exit;
  End;
  Fmt:='';
  If JHas(S,'format')and(JGet(S,'format')^.Kind=JK_STR)Then Fmt:=JGet(S,
    'format')^.S;
  If(Fmt='uuid')or((Length(Fmt)=5)and(Copy(Fmt,1,
    4)='uuid')and(Fmt[5]in['1'..'5']))Then Begin
   SchemaVisit:=VisitPrim(RuleName,'uuid');
   Exit;
  End;
  If(Fmt='date')or(Fmt='time')or(Fmt='date-time')Then Begin
   PrimName:=Fmt+'-string';
   SchemaVisit:=AddRule(RuleName,PrimRule(PrimName));
   Exit;
  End;
  MinL:=GetCount(S,'minLength',0);
  MaxL:=GetCount(S,'maxLength',-1);
  If(MinL>0)or(MaxL>=0)Then Begin
   CharRule:=PrimRule('char');
   If MaxL<0 Then MaxL:=MaxLongInt;
   SchemaVisit:=AddRule(RuleName,'"\"" '+BuildRepetition(CharRule,MinL,MaxL,'')+
     ' "\""');
   Exit;
  End;
  SchemaVisit:=VisitPrim(RuleName,'string');
  Exit;
 End;
 If TypeName='integer' Then Begin
  MnV:=I64Min;MxV:=I64Max;
  If JHas(S,'minimum')Then MnV:=GetBound(S,'minimum',True)
  Else If JHas(S,'exclusiveMinimum')Then MnV:=GetBound(S,'exclusiveMinimum',
    False)+1;
  If JHas(S,'maximum')Then MxV:=GetBound(S,'maximum',False)
  Else If JHas(S,'exclusiveMaximum')Then MxV:=GetBound(S,'exclusiveMaximum',
    True)-1;
  If(MnV=I64Min)and(MxV=I64Max)Then Begin
   SchemaVisit:=VisitPrim(RuleName,'integer');
   Exit;
  End;
  Tmp:='(';
  BuildMinMaxInt(MnV,MxV,Tmp,16,True);
  Tmp:=Tmp+')';
  SchemaVisit:=AddRule(RuleName,Tmp);
  Exit;
 End;
 If(TypeName='number')or(TypeName='boolean')or(TypeName='null')Then Begin
  SchemaVisit:=VisitPrim(RuleName,TypeName);
  Exit;
 End;
 AddStr(SErrors,'unrecognized type '+TypeName);
 SchemaVisit:='';
End;

{ Convertit un schema JSON en texte GBNF ; Ok=False en cas d'erreur }
Function JsonSchemaToGrammar(Const SchemaText:AnsiString;Var Ok:Boolean;Var
  Err:AnsiString):AnsiString;
Var
 V:PJ;
 I,J:LongInt;
 Tmp:TRuleKV;
 R:AnsiString;
Begin
 Ok:=False;Err:='';JsonSchemaToGrammar:='';
 V:=JParse(SchemaText);
 If V=Nil Then Begin Err:='JSON schema invalide : '+JErr;Exit;End;
 InitBuiltins;
 SetLength(SRules,0);SetLength(SErrors,0);SetLength(SWarnings,
   0);SetLength(SRefsInProgress,0);
 SRoot:=V;SDotAll:=False;
 SetRule('space','| " " | "\n"{1,2} [ \t]{0,20}');
 SchemaVisit(V,'');
 If Length(SErrors)>0 Then Begin
  Err:='JSON schema conversion failed:'+#10+JoinStrs(SErrors,#10);
  Exit;
 End;
 If Length(SWarnings)>0 Then
  LogWrn('WARNING: JSON schema conversion was incomplete: '+JoinStrs(SWarnings,
    '; ')+#10);
 { tri par nom (comme std::map) }
 For I:=1 to High(SRules)do Begin
  Tmp:=SRules[I];
  J:=I-1;
  While(J>=0)and(SRules[J].Name>Tmp.Name)do Begin SRules[J+
    1]:=SRules[J];Dec(J);End;
  SRules[J+1]:=Tmp;
 End;
 R:='';
 For I:=0 to High(SRules)do R:=R+SRules[I].Name+' ::= '+SRules[I].Rule+#10;
 JsonSchemaToGrammar:=R;
 Ok:=True;
End;

{ ------------------------------------------------------------------ }
{ Candidats d'echantillonnage                                         }
{ ------------------------------------------------------------------ }

Type
 TCand=Record
  Id:LongInt;
  Logit:Single;
  P:Single;
 End;
 TCandSet=Record
  D:Array of TCand;
  N:LongInt;
  Sorted:Boolean;
  Selected:LongInt;
 End;

{ ------------------------------------------------------------------ }
{ Grammaires GBNF                                                     }
{ ------------------------------------------------------------------ }

Const
 GRE_END=0; GRE_ALT=1; GRE_RULE_REF=2; GRE_CHAR=3; GRE_CHAR_NOT=4;
 GRE_CHAR_RNG_UPPER=5; GRE_CHAR_ALT=6; GRE_CHAR_ANY=7; GRE_TOKEN=8;
   GRE_TOKEN_NOT=9;
 MaxRepetitionThreshold=2000;

Type
 TGE=Record
  T:LongInt;
  V:LongWord;
 End;
 TGRule=Array of TGE;
 TGStack=Array of Int64;      { (regle shl 32) or indice d'element }
 TGStackList=Array of TGStack;
 TGCand=Record
  Index:LongInt;
  CP:LongInt;                 { decalage dans le tampon de points de code }
  PV:LongWord;
  PN:LongInt;
  Id:LongInt;
 End;
 TGCandArr=Array of TGCand;

 TGrammar=Record
  Rules:Array of TGRule;
  SymNames:TStrArray;
  SymHash:THash;
  Stacks:TGStackList;
  PartialV:LongWord;
  PartialN:LongInt;
  Root:LongInt;
  Ok:Boolean;
 End;

Var
 GErr:AnsiString;
 GSrc:AnsiString;
 GCpPool:Array of LongWord;
 GCpPoolN:LongInt;
 GVocab:^TVocab;

Function GCh(P:LongInt):Char;
Begin
 If(P>=1)and(P<=Length(GSrc))Then GCh:=GSrc[P]Else GCh:=#0;
End;

Procedure GFail(Const Msg:AnsiString);
Begin
 If GErr='' Then GErr:=Msg;
End;

Function GIsDigit(C:Char):Boolean;Begin GIsDigit:=(C>='0')and(C<='9');End;
Function GIsWord(C:Char):Boolean;Begin GIsWord:=(C in['a'..'z','A'..'Z','-'])or
  GIsDigit(C);End;

Function GParseSpace(P:LongInt;NewlineOk:Boolean):LongInt;
Begin
 While(GCh(P)=' ')or(GCh(P)=#9)or(GCh(P)='#')or(NewlineOk
   and((GCh(P)=#13)or(GCh(P)=#10)))do Begin
  If GCh(P)='#' Then Begin
   While(GCh(P)<>#0)and(GCh(P)<>#13)and(GCh(P)<>#10)do Inc(P);
  End
   Else Inc(P);
 End;
 GParseSpace:=P;
End;

Function GParseName(P:LongInt):LongInt;
Var
 Q:LongInt;
Begin
 Q:=P;
 While GIsWord(GCh(Q))do Inc(Q);
 If Q=P Then GFail('expecting name at '+Copy(GSrc,P,20));
 GParseName:=Q;
End;

Function GParseInt(P:LongInt):LongInt;
Var
 Q:LongInt;
Begin
 Q:=P;
 While GIsDigit(GCh(Q))do Inc(Q);
 If Q=P Then GFail('expecting integer at '+Copy(GSrc,P,20));
 GParseInt:=Q;
End;

Function GParseHex(P:LongInt;Size:LongInt;Var V:LongWord):LongInt;
Var
 Q,E:LongInt;
 H:LongInt;
Begin
 Q:=P;E:=P+Size;V:=0;
 While(Q<E)and(GCh(Q)<>#0)do Begin
  H:=HexVal(GCh(Q));
  If H<0 Then Break;
  V:=(V shl 4)+LongWord(H);
  Inc(Q);
 End;
 If Q<>E Then GFail('expecting '+IStr(Size)+' hex chars at '+Copy(GSrc,P,20));
 GParseHex:=Q;
End;

Function GDecodeUtf8At(P:LongInt;Var V:LongWord):LongInt;
Var
 B:Byte;
 L,K:LongInt;
Begin
 B:=Ord(GCh(P));
 If B<$80 Then L:=1
 Else If B<$C0 Then L:=1
 Else If B<$E0 Then L:=2
 Else If B<$F0 Then L:=3
 Else L:=4;
 Case L of
  1:V:=B;
  2:V:=B and $1F;
  3:V:=B and $0F;
  Else V:=B and $07;
 End;
 For K:=1 to L-1 do Begin
  If GCh(P+K)=#0 Then Begin GDecodeUtf8At:=P+K;Exit;End;
  V:=(V shl 6)+(Ord(GCh(P+K))and $3F);
 End;
 GDecodeUtf8At:=P+L;
End;

Function GParseChar(P:LongInt;Var V:LongWord):LongInt;
Begin
 V:=0;
 If GCh(P)='\' Then Begin
  Case GCh(P+1)of
   'x':GParseChar:=GParseHex(P+2,2,V);
   'u':GParseChar:=GParseHex(P+2,4,V);
   'U':GParseChar:=GParseHex(P+2,8,V);
   't':Begin V:=9;GParseChar:=P+2;End;
   'r':Begin V:=13;GParseChar:=P+2;End;
   'n':Begin V:=10;GParseChar:=P+2;End;
   '\','"','[',']','-':Begin V:=Ord(GCh(P+1));GParseChar:=P+2;End;
   Else Begin GFail('unknown escape at '+Copy(GSrc,P,20));GParseChar:=P+2;End;
  End;
 End
  Else If GCh(P)<>#0 Then GParseChar:=GDecodeUtf8At(P,V)
  Else Begin GFail('unexpected end of input');GParseChar:=P;End;
End;

Function GSymbolId(Var G:TGrammar;Const Name:AnsiString):LongInt;
Var
 R,N:LongInt;
Begin
 R:=HFind(G.SymHash,Name);
 If R>=0 Then Begin GSymbolId:=R;Exit;End;
 N:=Length(G.SymNames);
 AddStr(G.SymNames,Name);
 HPut(G.SymHash,Name,N);
 GSymbolId:=N;
End;

Function GGenSymbolId(Var G:TGrammar;Const Base:AnsiString):LongInt;
Var
 N:LongInt;
Begin
 N:=Length(G.SymNames);
 AddStr(G.SymNames,Base+'_'+IStr(N));
 HPut(G.SymHash,Base+'_'+IStr(N),N);
 GGenSymbolId:=N;
End;

Procedure GAddRule(Var G:TGrammar;Id:LongInt;Const R:TGRule);
Begin
 If Length(G.Rules)<=Id Then SetLength(G.Rules,Id+1);
 G.Rules[Id]:=R;
End;

Procedure GPush(Var R:TGRule;T:LongInt;V:LongWord);
Var
 N:LongInt;
Begin
 N:=Length(R);
 SetLength(R,N+1);
 R[N].T:=T;R[N].V:=V;
End;

Function GParseAlternates(Var G:TGrammar;P:LongInt;Const
  RuleName:AnsiString;RuleId:LongInt;
                          Nested:Boolean):LongInt;Forward;

Function GParseToken(P:LongInt;Var TokId:LongWord):LongInt;
Var
 Q,E:LongInt;
 Id:Int64;
 Tx:AnsiString;
 T:TIntArray;
Begin
 TokId:=0;
 If GCh(P)<>'<' Then Begin GFail('expecting ''<'' at '+Copy(GSrc,P,
   20));GParseToken:=P;Exit;End;
 Q:=P+1;
 If GCh(Q)='[' Then Begin
  Inc(Q);
  E:=GParseInt(Q);
  ParseInt(Copy(GSrc,Q,E-Q),Id);
  TokId:=LongWord(Id);
  Q:=E;
  If GCh(Q)<>']' Then GFail('expecting '']'' at '+Copy(GSrc,Q,20));
  Inc(Q);
  If GCh(Q)<>'>' Then GFail('expecting ''>'' at '+Copy(GSrc,Q,20));
  Inc(Q);
  GParseToken:=Q;
  Exit;
 End;
 If GVocab=Nil Then Begin GFail('no vocab to parse token at '+Copy(GSrc,P,
   20));GParseToken:=P;Exit;End;
 While(GCh(Q)<>#0)and(GCh(Q)<>'>')do Inc(Q);
 If GCh(Q)<>'>' Then Begin GFail('expecting ''>'' at '+Copy(GSrc,Q,
   20));GParseToken:=P;Exit;End;
 Inc(Q);
 Tx:=Copy(GSrc,P,Q-P);
 T:=VocabTokenize(GVocab^,Tx,False,True);
 If Length(T)<>1 Then Begin GFail('invalid token '''+Tx+
   '''');GParseToken:=P;Exit;End;
 TokId:=LongWord(T[0]);
 GParseToken:=Q;
End;

Function GParseSequence(Var G:TGrammar;P:LongInt;Const RuleName:AnsiString;Var
  Rule:TGRule;
                        Nested:Boolean):LongInt;
Var
 LastSymStart:LongInt;
 NPrevRules:Int64;
 Pos_:LongInt;
 V:LongWord;
 StartType,Typ:LongInt;
 Q,IntEnd:LongInt;
 SubRuleId,NRulesBefore,RefId:LongInt;
 MinTimes,MaxTimes:Int64;
 EndV:LongWord;
 NoMax:Boolean;
 Id:Int64;
 TokType:LongInt;
 TokId:LongWord;

 Procedure HandleRepetitions(MinT,MaxT:Int64);
 Var
  NoMax_:Boolean;
  PrevRule,RecRule:TGRule;
  TotalRules:Int64;
  I:LongInt;
  LastRecRuleId,RecRuleId:LongInt;
  NOpt:Int64;
  J:LongInt;
 Begin
  NoMax_:=MaxT=-1;
  If LastSymStart=Length(Rule)Then Begin
   GFail('expecting preceding item to */+/?/{ at '+Copy(GSrc,Pos_,20));
   Exit;
  End;
  SetLength(PrevRule,Length(Rule)-LastSymStart);
  For J:=0 to High(PrevRule)do PrevRule[J]:=Rule[LastSymStart+J];
  TotalRules:=1;
  If(not NoMax_)and(MaxT>0)Then TotalRules:=MaxT
  Else If MinT>0 Then TotalRules:=MinT;
  If NPrevRules*TotalRules>MaxRepetitionThreshold Then Begin
   GFail('number of rules that are going to be repeated multiplied by the new '+
     'repetition exceeds sane defaults, please reduce the number of repetition'+
     's or rule complexity');
   Exit;
  End;
  If MinT=0 Then SetLength(Rule,LastSymStart)
  Else Begin
   For I:=1 to LongInt(MinT)-1 do
    For J:=0 to High(PrevRule)do GPush(Rule,PrevRule[J].T,PrevRule[J].V);
  End;
  LastRecRuleId:=0;
  If NoMax_ Then NOpt:=1 Else NOpt:=MaxT-MinT;
  RecRule:=Copy(PrevRule,0,Length(PrevRule));
  For I:=0 to LongInt(NOpt)-1 do Begin
   SetLength(RecRule,Length(PrevRule));
   RecRuleId:=GGenSymbolId(G,RuleName);
   If(I>0)or NoMax_ Then Begin
    If NoMax_ Then GPush(RecRule,GRE_RULE_REF,RecRuleId)
              Else GPush(RecRule,GRE_RULE_REF,LastRecRuleId);
   End;
   GPush(RecRule,GRE_ALT,0);
   GPush(RecRule,GRE_END,0);
   GAddRule(G,RecRuleId,RecRule);
   LastRecRuleId:=RecRuleId;
  End;
  If NOpt>0 Then GPush(Rule,GRE_RULE_REF,LastRecRuleId);
  NPrevRules:=NPrevRules*TotalRules;
 End;

Begin
 LastSymStart:=Length(Rule);
 Pos_:=P;
 NPrevRules:=1;
 While(GCh(Pos_)<>#0)and(GErr='')do Begin
  If GCh(Pos_)='"' Then Begin
   Inc(Pos_);
   LastSymStart:=Length(Rule);
   NPrevRules:=1;
   While(GCh(Pos_)<>'"')and(GErr='')do Begin
    If GCh(Pos_)=#0 Then Begin GFail('unexpected end of input');Break;End;
    Pos_:=GParseChar(Pos_,V);
    GPush(Rule,GRE_CHAR,V);
   End;
   If GErr='' Then Pos_:=GParseSpace(Pos_+1,Nested);
  End
  Else If GCh(Pos_)='[' Then Begin
   Inc(Pos_);
   StartType:=GRE_CHAR;
   If GCh(Pos_)='^' Then Begin Inc(Pos_);StartType:=GRE_CHAR_NOT;End;
   LastSymStart:=Length(Rule);
   NPrevRules:=1;
   While(GCh(Pos_)<>']')and(GErr='')do Begin
    If GCh(Pos_)=#0 Then Begin GFail('unexpected end of input');Break;End;
    Pos_:=GParseChar(Pos_,V);
    If LastSymStart<Length(Rule)Then Typ:=GRE_CHAR_ALT Else Typ:=StartType;
    GPush(Rule,Typ,V);
    If(GCh(Pos_)='-')and(GCh(Pos_+1)<>']')Then Begin
     If GCh(Pos_+1)=#0 Then Begin GFail('unexpected end of input');Break;End;
     Pos_:=GParseChar(Pos_+1,EndV);
     GPush(Rule,GRE_CHAR_RNG_UPPER,EndV);
    End;
   End;
   If GErr='' Then Pos_:=GParseSpace(Pos_+1,Nested);
  End
  Else If(GCh(Pos_)='<')or(GCh(Pos_)='!')Then Begin
   TokType:=GRE_TOKEN;
   If GCh(Pos_)='!' Then Begin TokType:=GRE_TOKEN_NOT;Inc(Pos_);End;
   Q:=GParseToken(Pos_,TokId);
   If GErr<>'' Then Break;
   LastSymStart:=Length(Rule);
   NPrevRules:=1;
   GPush(Rule,TokType,TokId);
   Pos_:=GParseSpace(Q,Nested);
  End
  Else If GIsWord(GCh(Pos_))Then Begin
   Q:=GParseName(Pos_);
   If GErr<>'' Then Break;
   RefId:=GSymbolId(G,Copy(GSrc,Pos_,Q-Pos_));
   Pos_:=GParseSpace(Q,Nested);
   LastSymStart:=Length(Rule);
   NPrevRules:=1;
   GPush(Rule,GRE_RULE_REF,RefId);
  End
  Else If GCh(Pos_)='(' Then Begin
   Pos_:=GParseSpace(Pos_+1,True);
   NRulesBefore:=Length(G.SymNames);
   SubRuleId:=GGenSymbolId(G,RuleName);
   Pos_:=GParseAlternates(G,Pos_,RuleName,SubRuleId,True);
   NPrevRules:=Length(G.SymNames)-NRulesBefore;
   If NPrevRules<1 Then NPrevRules:=1;
   LastSymStart:=Length(Rule);
   GPush(Rule,GRE_RULE_REF,SubRuleId);
   If GErr<>'' Then Break;
   If GCh(Pos_)<>')' Then Begin GFail('expecting '')'' at '+Copy(GSrc,Pos_,
     20));Break;End;
   Pos_:=GParseSpace(Pos_+1,Nested);
  End
  Else If GCh(Pos_)='.' Then Begin
   LastSymStart:=Length(Rule);
   NPrevRules:=1;
   GPush(Rule,GRE_CHAR_ANY,0);
   Pos_:=GParseSpace(Pos_+1,Nested);
  End
  Else If GCh(Pos_)='*' Then Begin
   Pos_:=GParseSpace(Pos_+1,Nested);
   HandleRepetitions(0,-1);
  End
  Else If GCh(Pos_)='+' Then Begin
   Pos_:=GParseSpace(Pos_+1,Nested);
   HandleRepetitions(1,-1);
  End
  Else If GCh(Pos_)='?' Then Begin
   Pos_:=GParseSpace(Pos_+1,Nested);
   HandleRepetitions(0,1);
  End
  Else If GCh(Pos_)='{' Then Begin
   Pos_:=GParseSpace(Pos_+1,Nested);
   If not GIsDigit(GCh(Pos_))Then Begin GFail('expecting an int at '+Copy(GSrc,
     Pos_,20));Break;End;
   IntEnd:=GParseInt(Pos_);
   ParseInt(Copy(GSrc,Pos_,IntEnd-Pos_),MinTimes);
   Pos_:=GParseSpace(IntEnd,Nested);
   MaxTimes:=-1;
   If GCh(Pos_)='}' Then Begin
    MaxTimes:=MinTimes;
    Pos_:=GParseSpace(Pos_+1,Nested);
   End
    Else If GCh(Pos_)=',' Then Begin
     Pos_:=GParseSpace(Pos_+1,Nested);
     If GIsDigit(GCh(Pos_))Then Begin
      IntEnd:=GParseInt(Pos_);
      ParseInt(Copy(GSrc,Pos_,IntEnd-Pos_),MaxTimes);
      Pos_:=GParseSpace(IntEnd,Nested);
     End;
     If GCh(Pos_)<>'}' Then Begin GFail('expecting ''}'' at '+Copy(GSrc,Pos_,
       20));Break;End;
     Pos_:=GParseSpace(Pos_+1,Nested);
    End
    Else Begin GFail('expecting '','' at '+Copy(GSrc,Pos_,20));Break;End;
   If MinTimes>MaxRepetitionThreshold Then Begin
    GFail('number of repetitions exceeds sane defaults, please reduce the numb'+
      'er of repetitions');Break;
   End;
   If(MaxTimes<>-1)and(MaxTimes>MaxRepetitionThreshold)Then MaxTimes:=-1;
   HandleRepetitions(MinTimes,MaxTimes);
  End
  Else Break;
 End;
 GParseSequence:=Pos_;
End;

Function GParseAlternates(Var G:TGrammar;P:LongInt;Const
  RuleName:AnsiString;RuleId:LongInt;
                          Nested:Boolean):LongInt;
Var
 Rule:TGRule;
 Pos_:LongInt;
Begin
 SetLength(Rule,0);
 Pos_:=GParseSequence(G,P,RuleName,Rule,Nested);
 While(GCh(Pos_)='|')and(GErr='')do Begin
  GPush(Rule,GRE_ALT,0);
  Pos_:=GParseSpace(Pos_+1,True);
  Pos_:=GParseSequence(G,Pos_,RuleName,Rule,Nested);
 End;
 GPush(Rule,GRE_END,0);
 GAddRule(G,RuleId,Rule);
 GParseAlternates:=Pos_;
End;

Function GParseRule(Var G:TGrammar;P:LongInt):LongInt;
Var
 NameEnd,Pos_,RuleId:LongInt;
 Name:AnsiString;
Begin
 NameEnd:=GParseName(P);
 If GErr<>'' Then Begin GParseRule:=P;Exit;End;
 Pos_:=GParseSpace(NameEnd,False);
 Name:=Copy(GSrc,P,NameEnd-P);
 RuleId:=GSymbolId(G,Name);
 If not((GCh(Pos_)=':')and(GCh(Pos_+1)=':')and(GCh(Pos_+2)='='))Then Begin
  GFail('expecting ::= at '+Copy(GSrc,Pos_,20));
  GParseRule:=Pos_;Exit;
 End;
 Pos_:=GParseSpace(Pos_+3,True);
 Pos_:=GParseAlternates(G,Pos_,Name,RuleId,False);
 If GErr<>'' Then Begin GParseRule:=Pos_;Exit;End;
 If GCh(Pos_)=#13 Then Begin
  If GCh(Pos_+1)=#10 Then Inc(Pos_,2)Else Inc(Pos_);
 End
  Else If GCh(Pos_)=#10 Then Inc(Pos_)
  Else If GCh(Pos_)<>#0 Then GFail('expecting newline or end at '+Copy(GSrc,
    Pos_,20));
 GParseRule:=GParseSpace(Pos_,True);
End;

Function GIsEndOfSeq(Const R:TGRule;I:LongInt):Boolean;
Begin
 GIsEndOfSeq:=(R[I].T=GRE_END)or(R[I].T=GRE_ALT);
End;

Function GDetectLeftRec(Const G:TGrammar;RuleIdx:LongInt;Var Visited,InProgress,
  MayBeEmpty:TBoolArray):Boolean;
Var
 R:TGRule;
 AtStart,Recurse:Boolean;
 I:LongInt;
Begin
 If InProgress[RuleIdx]Then Begin GDetectLeftRec:=True;Exit;End;
 InProgress[RuleIdx]:=True;
 R:=G.Rules[RuleIdx];
 AtStart:=True;
 For I:=0 to High(R)do Begin
  If GIsEndOfSeq(R,I)Then Begin
   If AtStart Then Begin MayBeEmpty[RuleIdx]:=True;Break;End;
   AtStart:=True;
  End
   Else AtStart:=False;
 End;
 Recurse:=True;
 For I:=0 to High(R)do Begin
  If(R[I].T=GRE_RULE_REF)and Recurse Then Begin
   If GDetectLeftRec(G,R[I].V,Visited,InProgress,MayBeEmpty)Then Begin
     GDetectLeftRec:=True;Exit;End;
   If not MayBeEmpty[R[I].V]Then Recurse:=False;
  End
   Else If GIsEndOfSeq(R,I)Then Recurse:=True
   Else Recurse:=False;
 End;
 InProgress[RuleIdx]:=False;
 Visited[RuleIdx]:=True;
 GDetectLeftRec:=False;
End;

{ --- pile --- }

Function StackEq(Const A,B:TGStack):Boolean;
Var
 I:LongInt;
Begin
 StackEq:=False;
 If Length(A)<>Length(B)Then Exit;
 For I:=0 to High(A)do If A[I]<>B[I]Then Exit;
 StackEq:=True;
End;

Function StackFind(Const L:TGStackList;Const S:TGStack):Boolean;
Var
 I:LongInt;
Begin
 StackFind:=False;
 For I:=0 to High(L)do If StackEq(L[I],S)Then Begin StackFind:=True;Exit;End;
End;

Procedure StackAdd(Var L:TGStackList;Const S:TGStack);
Var
 N:LongInt;
Begin
 N:=Length(L);
 SetLength(L,N+1);
 L[N]:=S;
End;

Function StackPush(Const S:TGStack;V:Int64):TGStack;
Var
 R:TGStack;
 N:LongInt;
Begin
 N:=Length(S);
 SetLength(R,N+1);
 If N>0 Then Move(S[0],R[0],N*8);
 R[N]:=V;
 StackPush:=R;
End;

Function StackPopTop(Const S:TGStack):TGStack;
Var
 R:TGStack;
 N:LongInt;
Begin
 N:=Length(S)-1;
 SetLength(R,N);
 If N>0 Then Move(S[0],R[0],N*8);
 StackPopTop:=R;
End;

Function SRule(P:Int64):LongInt;Begin SRule:=LongInt(P shr 32);End;
Function SElem(P:Int64):LongInt;Begin SElem:=LongInt(P and $FFFFFFFF);End;
Function SMake(R,E:LongInt):Int64;Begin SMake:=(Int64(R)shl 32)or Int64(E);End;

Procedure GAdvanceStack(Const G:TGrammar;Const Stack:TGStack;Var
  NewStacks:TGStackList);
Var
 Todo,Seen:TGStackList;
 Cur,Nx:TGStack;
 Pos_:Int64;
 R,E,SubE:LongInt;
 NT:LongInt;
Begin
 SetLength(Todo,0);SetLength(Seen,0);
 StackAdd(Todo,Stack);
 While Length(Todo)>0 do Begin
  Cur:=Todo[High(Todo)];
  SetLength(Todo,Length(Todo)-1);
  If StackFind(Seen,Cur)Then Continue;
  StackAdd(Seen,Cur);
  If Length(Cur)=0 Then Begin
   If not StackFind(NewStacks,Cur)Then StackAdd(NewStacks,Cur);
   Continue;
  End;
  Pos_:=Cur[High(Cur)];
  R:=SRule(Pos_);E:=SElem(Pos_);
  Case G.Rules[R][E].T of
   GRE_RULE_REF:Begin
    NT:=G.Rules[R][E].V;
    SubE:=0;
    While True do Begin
     Nx:=StackPopTop(Cur);
     If not GIsEndOfSeq(G.Rules[R],E+1)Then Nx:=StackPush(Nx,SMake(R,E+1));
     If not GIsEndOfSeq(G.Rules[NT],SubE)Then Nx:=StackPush(Nx,SMake(NT,SubE));
     StackAdd(Todo,Nx);
     While not GIsEndOfSeq(G.Rules[NT],SubE)do Inc(SubE);
     If G.Rules[NT][SubE].T=GRE_ALT Then Inc(SubE)Else Break;
    End;
   End;
   GRE_CHAR,GRE_CHAR_NOT,GRE_CHAR_ANY,GRE_TOKEN,GRE_TOKEN_NOT:Begin
    If not StackFind(NewStacks,Cur)Then StackAdd(NewStacks,Cur);
   End;
   Else Begin
    { ne devrait jamais arriver }
   End;
  End;
 End;
End;

{ Teste si chr satisfait l'intervalle a la position ; renvoie la position apres }
Function GMatchChar(Const R:TGRule;E:LongInt;Chr:LongWord;Var
  After:LongInt):Boolean;
Var
 Found,IsPos:Boolean;
Begin
 Found:=False;
 IsPos:=(R[E].T=GRE_CHAR)or(R[E].T=GRE_CHAR_ANY);
 Repeat
  If R[E+1].T=GRE_CHAR_RNG_UPPER Then Begin
   Found:=Found or((R[E].V<=Chr)and(Chr<=R[E+1].V));
   Inc(E,2);
  End
   Else If R[E].T=GRE_CHAR_ANY Then Begin
    Found:=True;
    Inc(E);
   End
   Else Begin
    Found:=Found or(R[E].V=Chr);
    Inc(E);
   End;
 Until R[E].T<>GRE_CHAR_ALT;
 After:=E;
 GMatchChar:=(Found=IsPos);
End;

Function GMatchPartialChar(Const
  R:TGRule;E:LongInt;PV:LongWord;PN:LongInt):Boolean;
Var
 IsPos:Boolean;
 Low,High_:LongWord;
Begin
 IsPos:=(R[E].T=GRE_CHAR)or(R[E].T=GRE_CHAR_ANY);
 If(PN<0)or((PN=1)and(PV<2))Then Begin GMatchPartialChar:=False;Exit;End;
 Low:=PV shl(PN*6);
 High_:=Low or((LongWord(1)shl(PN*6))-1);
 If Low=0 Then Begin
  If PN=2 Then Low:=LongWord(1)shl 11
  Else If PN=3 Then Low:=LongWord(1)shl 16;
 End;
 Repeat
  If R[E+1].T=GRE_CHAR_RNG_UPPER Then Begin
   If(R[E].V<=High_)and(Low<=R[E+1].V)Then Begin
     GMatchPartialChar:=IsPos;Exit;End;
   Inc(E,2);
  End
   Else If R[E].T=GRE_CHAR_ANY Then Begin GMatchPartialChar:=True;Exit;End
   Else Begin
    If(Low<=R[E].V)and(R[E].V<=High_)Then Begin
      GMatchPartialChar:=IsPos;Exit;End;
    Inc(E);
   End;
 Until R[E].T<>GRE_CHAR_ALT;
 GMatchPartialChar:=not IsPos;
End;

Function GMatchToken(T:LongInt;V:LongWord;Tok:LongInt):Boolean;
Begin
 If T=GRE_TOKEN Then GMatchToken:=V=LongWord(Tok)
 Else GMatchToken:=V<>LongWord(Tok);
End;

Procedure GAcceptChr(Const G:TGrammar;Const Stack:TGStack;Chr:LongWord;Var
  NewStacks:TGStackList);
Var
 Pos_:Int64;
 R,E,After:LongInt;
 Nx:TGStack;
Begin
 If Length(Stack)=0 Then Exit;
 Pos_:=Stack[High(Stack)];
 R:=SRule(Pos_);E:=SElem(Pos_);
 If(G.Rules[R][E].T=GRE_TOKEN)or(G.Rules[R][E].T=GRE_TOKEN_NOT)Then Exit;
 If GMatchChar(G.Rules[R],E,Chr,After)Then Begin
  Nx:=StackPopTop(Stack);
  If not GIsEndOfSeq(G.Rules[R],After)Then Nx:=StackPush(Nx,SMake(R,After));
  GAdvanceStack(G,Nx,NewStacks);
 End;
End;

Procedure GAcceptCp(Var G:TGrammar;Chr:LongWord);
Var
 New_:TGStackList;
 I:LongInt;
Begin
 SetLength(New_,0);
 For I:=0 to High(G.Stacks)do GAcceptChr(G,G.Stacks[I],Chr,New_);
 G.Stacks:=New_;
End;

Function GPoolPtr(Off:LongInt):LongWord;
Begin
 GPoolPtr:=GCpPool[Off];
End;

Function GRejectCands(Const G:TGrammar;Const Stacks:TGStackList;Const
  Cands:TGCandArr):TGCandArr;Forward;

Function GRejectForStack(Const G:TGrammar;Const Stack:TGStack;Const
  Cands:TGCandArr):TGCandArr;
Var
 Rej,Next,NextRej:TGCandArr;
 NR,NN:LongInt;
 I:LongInt;
 Pos_:Int64;
 R,E,After:LongInt;
 Tk:TGCand;
 StackAfter:TGStack;
 NextStacks:TGStackList;
 Cp:LongWord;

 Procedure AddRej(Const C:TGCand);
 Begin
  If NR>=Length(Rej)Then SetLength(Rej,Length(Rej)*2+16);
  Rej[NR]:=C;Inc(NR);
 End;

Begin
 NR:=0;
 SetLength(Rej,Length(Cands)+1);
 If Length(Stack)=0 Then Begin
  For I:=0 to High(Cands)do Begin
   Tk:=Cands[I];
   If(GCpPool[Tk.CP]<>0)or(Tk.PN<>0)Then AddRej(Tk);
  End;
  SetLength(Rej,NR);
  GRejectForStack:=Rej;
  Exit;
 End;
 Pos_:=Stack[High(Stack)];
 R:=SRule(Pos_);E:=SElem(Pos_);
 If(G.Rules[R][E].T=GRE_TOKEN)or(G.Rules[R][E].T=GRE_TOKEN_NOT)Then Begin
  For I:=0 to High(Cands)do Begin
   Tk:=Cands[I];
   If GCpPool[Tk.CP]=0 Then Begin
    If Tk.PN<>0 Then AddRej(Tk);
   End
    Else If not GMatchToken(G.Rules[R][E].T,G.Rules[R][E].V,Tk.Id)Then
      AddRej(Tk);
  End;
  SetLength(Rej,NR);
  GRejectForStack:=Rej;
  Exit;
 End;
 NN:=0;
 SetLength(Next,Length(Cands)+1);
 For I:=0 to High(Cands)do Begin
  Tk:=Cands[I];
  Cp:=GCpPool[Tk.CP];
  If Cp=0 Then Begin
   If(Tk.PN<>0)and not GMatchPartialChar(G.Rules[R],E,Tk.PV,Tk.PN)Then
     AddRej(Tk);
  End
   Else If GMatchChar(G.Rules[R],E,Cp,After)Then Begin
    Next[NN]:=Tk;Inc(Next[NN].CP);Inc(NN);
   End
   Else AddRej(Tk);
 End;
 SetLength(Next,NN);
 GMatchChar(G.Rules[R],E,0,After);
 StackAfter:=StackPopTop(Stack);
 If not GIsEndOfSeq(G.Rules[R],After)Then StackAfter:=StackPush(StackAfter,
   SMake(R,After));
 SetLength(NextStacks,0);
 GAdvanceStack(G,StackAfter,NextStacks);
 NextRej:=GRejectCands(G,NextStacks,Next);
 For I:=0 to High(NextRej)do Begin
  Tk:=NextRej[I];
  Dec(Tk.CP);
  AddRej(Tk);
 End;
 SetLength(Rej,NR);
 GRejectForStack:=Rej;
End;

Function GRejectCands(Const G:TGrammar;Const Stacks:TGStackList;Const
  Cands:TGCandArr):TGCandArr;
Var
 Rej:TGCandArr;
 I:LongInt;
Begin
 If Length(Cands)=0 Then Begin SetLength(Rej,0);GRejectCands:=Rej;Exit;End;
 Rej:=GRejectForStack(G,Stacks[0],Cands);
 For I:=1 to High(Stacks)do Rej:=GRejectForStack(G,Stacks[I],Rej);
 GRejectCands:=Rej;
End;

{ decode_utf8 avec etat partiel : ajoute les points de code au tampon, termine par 0 }
Procedure GDecodeToPool(Const S:AnsiString;Var PV:LongWord;Var PN:LongInt);
Var
 I,L:LongInt;
 B:Byte;
 Value:LongWord;
 NRemain:LongInt;
 Lookup:Array[0..15]of LongInt;

 Procedure Put(V:LongWord);
 Begin
  If GCpPoolN>=Length(GCpPool)Then SetLength(GCpPool,Length(GCpPool)*2+1024);
  GCpPool[GCpPoolN]:=V;Inc(GCpPoolN);
 End;

Begin
 Lookup[0]:=1;Lookup[1]:=1;Lookup[2]:=1;Lookup[3]:=1;Lookup[4]:=1;Lookup[5]:=1;Lookup[6]:=1;Lookup[7]:=1;
 Lookup[8]:=0;Lookup[9]:=0;Lookup[10]:=0;Lookup[11]:=0;Lookup[12]:=2;Lookup[13]:=2;Lookup[14]:=3;Lookup[15]:=4;
 Value:=PV;NRemain:=PN;
 I:=1;L:=Length(S);
 While(I<=L)and(NRemain>0)do Begin
  B:=Ord(S[I]);
  If(B shr 6)<>2 Then Begin
   Put(0);
   PV:=0;PN:=-1;
   Exit;
  End;
  Value:=(Value shl 6)+(B and $3F);
  Inc(I);Dec(NRemain);
 End;
 If(PN>0)and(NRemain=0)Then Put(Value);
 While I<=L do Begin
  B:=Ord(S[I]);
  NRemain:=Lookup[B shr 4]-1;
  If NRemain<0 Then Begin
   { sequence invalide : on annule }
   Put(0);
   PV:=0;PN:=NRemain;
   Exit;
  End;
  Value:=B and((1 shl(7-NRemain))-1);
  Inc(I);
  While(I<=L)and(NRemain>0)do Begin
   Value:=(Value shl 6)+(Ord(S[I])and $3F);
   Inc(I);Dec(NRemain);
  End;
  If NRemain=0 Then Put(Value);
 End;
 Put(0);
 PV:=Value;PN:=NRemain;
End;

Function GrammarInit(Const Src,RootName:AnsiString;Var V:TVocab;Var
  G:TGrammar):Boolean;
Var
 Pos_,I,J,RootId,Start:LongInt;
 Visited,InProg,MayEmpty:TBoolArray;
 Stacks:TGStackList;
 St:TGStack;
 R:TGRule;
 SymName:AnsiString;
 Found:Boolean;
Begin
 GrammarInit:=False;
 GErr:='';
 GSrc:=Src;
 GVocab:=@V;
 SetLength(G.Rules,0);SetLength(G.SymNames,0);SetLength(G.Stacks,0);
 HInit(G.SymHash,64);
 G.PartialV:=0;G.PartialN:=0;
 Pos_:=GParseSpace(1,True);
 While(GCh(Pos_)<>#0)and(GErr='')do Pos_:=GParseRule(G,Pos_);
 If GErr='' Then Begin
  For I:=0 to High(G.Rules)do Begin
   If Length(G.Rules[I])=0 Then Begin GFail('Undefined rule');Break;End;
   For J:=0 to High(G.Rules[I])do
    If G.Rules[I][J].T=GRE_RULE_REF Then Begin
     If(G.Rules[I][J].V>=LongWord(Length(G.Rules)))or(Length(G.Rules[G.Rules[I][J].V])=0)Then Begin
      SymName:='?';
      If G.Rules[I][J].V<LongWord(Length(G.SymNames))Then
        SymName:=G.SymNames[G.Rules[I][J].V];
      GFail('Undefined rule identifier '''+SymName+'''');
     End;
    End;
   If GErr<>'' Then Break;
  End;
 End;
 If(GErr='')and(Length(G.Rules)=0)Then GFail('grammaire vide');
 If GErr<>'' Then Begin
  LogErr('GBNF : erreur d''analyse de la grammaire : '+GErr+#10+#10+Src+#10);
  Exit;
 End;
 RootId:=HFind(G.SymHash,RootName);
 If RootId<0 Then Begin
  LogErr('la grammaire ne contient pas de symbole '''+RootName+''''+#10);
  Exit;
 End;
 G.Root:=RootId;
 SetLength(Visited,Length(G.Rules));SetLength(InProg,
   Length(G.Rules));SetLength(MayEmpty,Length(G.Rules));
 For I:=0 to High(G.Rules)do Begin
   Visited[I]:=False;InProg[I]:=False;MayEmpty[I]:=False;End;
 For I:=0 to High(G.Rules)do Begin
  If Visited[I]Then Continue;
  If GDetectLeftRec(G,I,Visited,InProg,MayEmpty)Then Begin
   LogErr('grammaire non support'+#130+'e : r'+#130+'cursion '+#133+' gauche d'+
     #130+'tect'+#130+'e pour le non-terminal '+#133+' l''indice '+IStr(I)+#10);
   Exit;
  End;
 End;
 { piles initiales }
 SetLength(G.Stacks,0);
 R:=G.Rules[RootId];
 Start:=0;
 Repeat
  SetLength(St,0);
  If not GIsEndOfSeq(R,Start)Then St:=StackPush(St,SMake(RootId,Start));
  GAdvanceStack(G,St,G.Stacks);
  While not GIsEndOfSeq(R,Start)do Inc(Start);
  If R[Start].T=GRE_ALT Then Begin Inc(Start);Found:=True;End Else Found:=False;
 Until not Found;
 GrammarInit:=True;
End;

Function GrammarClone(Const G:TGrammar):TGrammar;
Begin
 GrammarClone:=G;
End;

{ Applique la grammaire aux candidats : met a -inf ceux qui sont rejetes }
Procedure GrammarApply(Var G:TGrammar;Var V:TVocab;Var C:TCandSet);
Var
 AllowEog:Boolean;
 I:LongInt;
 Cands:TGCandArr;
 NC:LongInt;
 Rej:TGCandArr;
 Piece:AnsiString;
 PV:LongWord;
 PN:LongInt;
 Id:LongInt;
Begin
 AllowEog:=False;
 For I:=0 to High(G.Stacks)do If Length(G.Stacks[I])=0 Then Begin
   AllowEog:=True;Break;End;
 GCpPoolN:=0;
 SetLength(GCpPool,1024);
 SetLength(Cands,C.N);
 NC:=0;
 For I:=0 to C.N-1 do Begin
  Id:=C.D[I].Id;
  If VocabIsEOG(V,Id)Then Begin
   If not AllowEog Then C.D[I].Logit:=NegInf;
  End
   Else Begin
    Piece:=TokenToPiece(V,Id,True,0);
    If(Piece='')or(Piece[1]=#0)Then C.D[I].Logit:=NegInf
    Else Begin
     PV:=G.PartialV;PN:=G.PartialN;
     Cands[NC].Index:=I;
     Cands[NC].CP:=GCpPoolN;
     Cands[NC].Id:=Id;
     GDecodeToPool(Piece,PV,PN);
     Cands[NC].PV:=PV;Cands[NC].PN:=PN;
     Inc(NC);
    End;
   End;
 End;
 SetLength(Cands,NC);
 Rej:=GRejectCands(G,G.Stacks,Cands);
 For I:=0 to High(Rej)do C.D[Rej[I].Index].Logit:=NegInf;
End;

Procedure GrammarAcceptToken(Var G:TGrammar;Var V:TVocab;Tok:LongInt);
Var
 Piece:AnsiString;
 Cur,Nxt:TGStackList;
 NewS:TGStackList;
 I,K,Off:LongInt;
 PV:LongWord;
 PN:LongInt;
 Pos_:Int64;
 R,E:LongInt;
 Nx:TGStack;
 Cp:LongWord;
 Surv:TGStackList;
Begin
 Piece:=TokenToPiece(V,Tok,True,0);
 If VocabIsEOG(V,Tok)Then Begin
  For I:=0 to High(G.Stacks)do If Length(G.Stacks[I])=0 Then Exit;
  Exit;
 End;
 GCpPoolN:=0;
 SetLength(GCpPool,1024);
 PV:=G.PartialV;PN:=G.PartialN;
 Off:=0;
 GDecodeToPool(Piece,PV,PN);
 SetLength(NewS,0);
 For I:=0 to High(G.Stacks)do Begin
  If Length(G.Stacks[I])=0 Then Continue;
  Pos_:=G.Stacks[I][High(G.Stacks[I])];
  R:=SRule(Pos_);E:=SElem(Pos_);
  If(G.Rules[R][E].T=GRE_TOKEN)or(G.Rules[R][E].T=GRE_TOKEN_NOT)Then Begin
   If GMatchToken(G.Rules[R][E].T,G.Rules[R][E].V,Tok)Then Begin
    Nx:=StackPopTop(G.Stacks[I]);
    If not GIsEndOfSeq(G.Rules[R],E+1)Then Nx:=StackPush(Nx,SMake(R,E+1));
    GAdvanceStack(G,Nx,NewS);
   End;
  End
   Else Begin
    SetLength(Cur,0);
    StackAdd(Cur,G.Stacks[I]);
    K:=0;
    While GCpPool[K]<>0 do Begin
     SetLength(Nxt,0);
     Cp:=GCpPool[K];
     For E:=0 to High(Cur)do GAcceptChr(G,Cur[E],Cp,Nxt);
     Cur:=Nxt;
     If Length(Cur)=0 Then Break;
     Inc(K);
    End;
    For E:=0 to High(Cur)do
     If not StackFind(NewS,Cur[E])Then StackAdd(NewS,Cur[E]);
   End;
 End;
 G.Stacks:=NewS;
 G.PartialV:=PV;G.PartialN:=PN;
End;

Function GrammarIsComplete(Const G:TGrammar):Boolean;
Var
 I:LongInt;
Begin
 GrammarIsComplete:=False;
 For I:=0 to High(G.Stacks)do If Length(G.Stacks[I])=0 Then
   GrammarIsComplete:=True;
End;

{ ------------------------------------------------------------------ }
{ Echantillonnage                                                     }
{ ------------------------------------------------------------------ }

Const
 SK_PENALTIES=1; SK_DRY=2; SK_TOPNSIGMA=3; SK_TOPK=4; SK_TYPP=5; SK_TOPP=6;
 SK_MINP=7; SK_XTC=8; SK_TEMP=9; SK_INFILL=10; SK_ADAPTIVE=11;
 DefaultSeed=$FFFFFFFF;

Type
 TLogitBias=Record
  Tok:LongInt;
  Bias:Single;
 End;

 TSampParams=Record
  Seed:LongWord;
  NPrev:LongInt;
  TopK:LongInt;
  TopP,MinP,TopNSigma,XtcP,XtcT,TypP:Single;
  Temp,DynRange,DynExp:Single;
  PenaltyLastN:LongInt;
  PenaltyRepeat,PenaltyFreq,PenaltyPresent:Single;
  DryMult,DryBase:Single;
  DryAllowed,DryLastN:LongInt;
  DryBreakers:TStrArray;
  Mirostat:LongInt;
  MiroTau,MiroEta:Single;
  AdaptiveTarget,AdaptiveDecay:Single;
  MinKeep:LongInt;
  Order:TIntArray;
  Bias:Array of TLogitBias;
  Grammar:AnsiString;
  IgnoreEos:Boolean;
 End;

 TDryBreaker=Record
  Head:LongInt;
  Tail:TIntArray;
 End;

 TSampler=Record
  P:TSampParams;
  SeedCur:LongWord;
  NVocab:LongInt;
  Prev:TIntArray;
  PrevN:LongInt;
  PenRing:TIntArray;
  PenPos,PenCount:LongInt;
  PenCnt:TIntArray;
  DryLast:TIntArray;
  DryBr:Array of TDryBreaker;
  Mu:Single;
  RngDist,RngXtc,RngMiro:TMT;
  Gram:TGrammar;
  HasGrammar:Boolean;
  AdaptiveTargetCur,AdaptiveWeighted,AdaptiveTotal:Double;
  Cands:TCandSet;
  EogBias:Boolean;
 End;

Procedure SampDefaults(Var P:TSampParams);
Begin
 P.Seed:=DefaultSeed;
 P.NPrev:=64;
 P.TopK:=40;P.TopP:=0.95;P.MinP:=0.05;P.TopNSigma:=-1;
 P.XtcP:=0;P.XtcT:=0.1;P.TypP:=1.0;
 P.Temp:=0.8;P.DynRange:=0;P.DynExp:=1.0;
 P.PenaltyLastN:=64;P.PenaltyRepeat:=1.0;P.PenaltyFreq:=0;P.PenaltyPresent:=0;
 P.DryMult:=0;P.DryBase:=1.75;P.DryAllowed:=2;P.DryLastN:=64;
 SetLength(P.DryBreakers,0);
 AddStr(P.DryBreakers,#10);AddStr(P.DryBreakers,':');AddStr(P.DryBreakers,
   '"');AddStr(P.DryBreakers,'*');
 P.Mirostat:=0;P.MiroTau:=5.0;P.MiroEta:=0.1;
 P.AdaptiveTarget:=-1;P.AdaptiveDecay:=0.9;
 P.MinKeep:=0;
 SetLength(P.Order,0);
 AddInt(P.Order,SK_PENALTIES);AddInt(P.Order,SK_DRY);AddInt(P.Order,
   SK_TOPNSIGMA);
 AddInt(P.Order,SK_TOPK);AddInt(P.Order,SK_TYPP);AddInt(P.Order,SK_TOPP);
 AddInt(P.Order,SK_MINP);AddInt(P.Order,SK_XTC);AddInt(P.Order,SK_TEMP);
 SetLength(P.Bias,0);
 P.Grammar:='';
 P.IgnoreEos:=False;
End;

{ tri decroissant sur Logit (ties : identifiant croissant) }
Function CandBefore(Const A,B:TCand):Boolean;
Begin
 CandBefore:=(A.Logit>B.Logit)or((A.Logit=B.Logit)and(A.Id<B.Id));
End;

Procedure QSortCands(Var D:Array of TCand;Lo,Hi:LongInt);
Var
 I,J:LongInt;
 Piv,T:TCand;
Begin
 While Lo<Hi do Begin
  If Hi-Lo<16 Then Begin
   For I:=Lo+1 to Hi do Begin
    T:=D[I];J:=I-1;
    While(J>=Lo)and CandBefore(T,D[J])do Begin D[J+1]:=D[J];Dec(J);End;
    D[J+1]:=T;
   End;
   Exit;
  End;
  { pivot : mediane de trois }
  I:=(Lo+Hi)shr 1;
  If CandBefore(D[I],D[Lo])Then Begin T:=D[I];D[I]:=D[Lo];D[Lo]:=T;End;
  If CandBefore(D[Hi],D[Lo])Then Begin T:=D[Hi];D[Hi]:=D[Lo];D[Lo]:=T;End;
  If CandBefore(D[Hi],D[I])Then Begin T:=D[Hi];D[Hi]:=D[I];D[I]:=T;End;
  Piv:=D[I];
  I:=Lo;J:=Hi;
  Repeat
   While CandBefore(D[I],Piv)do Inc(I);
   While CandBefore(Piv,D[J])do Dec(J);
   If I<=J Then Begin
    T:=D[I];D[I]:=D[J];D[J]:=T;
    Inc(I);Dec(J);
   End;
  Until I>J;
  If J-Lo<Hi-I Then Begin
   QSortCands(D,Lo,J);
   Lo:=I;
  End
   Else Begin
    QSortCands(D,I,Hi);
    Hi:=J;
   End;
 End;
End;

{ Conserve les K meilleurs candidats tries (K <= N) }
Procedure PartialSortDesc(Var C:TCandSet;K:LongInt);
Var
 Heap:Array of TCand;
 HN,I,P,Ch:LongInt;
 T:TCand;
Begin
 If K>=C.N Then Begin
  QSortCands(C.D,0,C.N-1);
  C.Sorted:=True;
  Exit;
 End;
 If K<=0 Then Begin C.N:=0;C.Sorted:=True;Exit;End;
 { tas minimal de taille K : la racine est le plus mauvais retenu }
 SetLength(Heap,K);
 HN:=0;
 For I:=0 to C.N-1 do Begin
  If HN<K Then Begin
   Heap[HN]:=C.D[I];
   P:=HN;Inc(HN);
   While P>0 do Begin
    Ch:=(P-1)shr 1;
    If CandBefore(Heap[Ch],Heap[P])Then Begin
      T:=Heap[Ch];Heap[Ch]:=Heap[P];Heap[P]:=T;P:=Ch;End
    Else Break;
   End;
  End
   Else If CandBefore(C.D[I],Heap[0])Then Begin
    Heap[0]:=C.D[I];
    P:=0;
    While True do Begin
     Ch:=2*P+1;
     If Ch>=HN Then Break;
     If(Ch+1<HN)and CandBefore(Heap[Ch],Heap[Ch+1])Then Inc(Ch);
     If CandBefore(Heap[P],Heap[Ch])Then Begin
       T:=Heap[P];Heap[P]:=Heap[Ch];Heap[Ch]:=T;P:=Ch;End
     Else Break;
    End;
   End;
 End;
 For I:=0 to K-1 do C.D[I]:=Heap[I];
 C.N:=K;
 QSortCands(C.D,0,K-1);
 C.Sorted:=True;
End;

Procedure SoftmaxCands(Var C:TCandSet;DoSort:Boolean);
Var
 I:LongInt;
 Mx,Sum:Single;
Begin
 If C.N=0 Then Exit;
 If DoSort and not C.Sorted Then PartialSortDesc(C,C.N);
 Mx:=C.D[0].Logit;
 If not C.Sorted Then
  For I:=1 to C.N-1 do If C.D[I].Logit>Mx Then Mx:=C.D[I].Logit;
 Sum:=0;
 For I:=0 to C.N-1 do Begin
  C.D[I].P:=Exp(C.D[I].Logit-Mx);
  Sum:=Sum+C.D[I].P;
 End;
 For I:=0 to C.N-1 do C.D[I].P:=C.D[I].P/Sum;
End;

Procedure TempImpl(Var C:TCandSet;Temp:Single);
Var
 I,MaxI:LongInt;
 MaxL:Single;
Begin
 If C.N=0 Then Exit;
 If Temp<=0 Then Begin
  MaxI:=0;MaxL:=C.D[0].Logit;
  For I:=1 to C.N-1 do Begin
   If C.D[I].Logit>MaxL Then Begin
    C.D[MaxI].Logit:=NegInf;
    MaxI:=I;MaxL:=C.D[I].Logit;
   End
    Else C.D[I].Logit:=NegInf;
  End;
  Exit;
 End;
 For I:=0 to C.N-1 do C.D[I].Logit:=C.D[I].Logit/Temp;
End;

Procedure TopKImpl(Var C:TCandSet;K:LongInt);
Begin
 If K<=0 Then Exit;
 If K>C.N Then K:=C.N;
 If not C.Sorted Then PartialSortDesc(C,K)
 Else C.N:=K;
End;

Procedure ApplyTopP(Var C:TCandSet;P:Single;MinKeep:LongInt);
Var
 I,Last:LongInt;
 Cum:Single;
Begin
 If P>=1.0 Then Exit;
 SoftmaxCands(C,False);
 If not C.Sorted Then PartialSortDesc(C,C.N);
 Cum:=0;
 Last:=C.N;
 For I:=0 to C.N-1 do Begin
  Cum:=Cum+C.D[I].P;
  If(Cum>=P)and(I+1>=MinKeep)Then Begin Last:=I+1;Break;End;
 End;
 C.N:=Last;
End;

Procedure ApplyMinP(Var C:TCandSet;P:Single;MinKeep:LongInt);
Var
 I,K:LongInt;
 MaxL,MinL:Single;
 Applied:Boolean;
 Tmp:Array of TCand;
Begin
 If(P<=0)or(C.N=0)Then Exit;
 Applied:=False;
 If not C.Sorted Then Begin
  MaxL:=-3.4e38;
  For I:=0 to C.N-1 do If C.D[I].Logit>MaxL Then MaxL:=C.D[I].Logit;
  MinL:=MaxL+Ln(P);
  K:=0;
  For I:=0 to C.N-1 do If C.D[I].Logit>=MinL Then Inc(K);
  If(K>0)and(K>=MinKeep)Then Begin
   SetLength(Tmp,K);
   K:=0;
   For I:=0 to C.N-1 do If C.D[I].Logit>=MinL Then Begin
     Tmp[K]:=C.D[I];Inc(K);End;
   For I:=0 to K-1 do C.D[I]:=Tmp[I];
   C.N:=K;
   Applied:=True;
  End;
 End;
 If not Applied Then Begin
  If not C.Sorted Then PartialSortDesc(C,C.N);
  MinL:=C.D[0].Logit+Ln(P);
  I:=1;
  While I<C.N do Begin
   If(C.D[I].Logit<MinL)and(I>=MinKeep)Then Break;
   Inc(I);
  End;
  C.N:=I;
 End;
End;

Procedure ApplyTypical(Var C:TCandSet;P:Single;MinKeep:LongInt);
Var
 I,J,Last:LongInt;
 Entropy,Cum:Single;
 Shifted:Array of Single;
 Idx:Array of LongInt;
 T:LongInt;
 NewD:Array of TCand;
Begin
 If P>=1.0 Then Exit;
 SoftmaxCands(C,True);
 Entropy:=0;
 For I:=0 to C.N-1 do Entropy:=Entropy-C.D[I].P*Ln(C.D[I].P);
 SetLength(Shifted,C.N);SetLength(Idx,C.N);
 For I:=0 to C.N-1 do Begin
  Shifted[I]:=Abs(-Ln(C.D[I].P)-Entropy);
  Idx[I]:=I;
 End;
 { tri par insertion/fusion simplifie : tri a bulles evite -> tri par insertion sur indices (stable) }
 For I:=1 to C.N-1 do Begin
  T:=Idx[I];J:=I-1;
  While(J>=0)and(Shifted[Idx[J]]>Shifted[T])do Begin Idx[J+
    1]:=Idx[J];Dec(J);End;
  Idx[J+1]:=T;
 End;
 Cum:=0;Last:=C.N;
 For I:=0 to C.N-1 do Begin
  Cum:=Cum+C.D[Idx[I]].P;
  If(Cum>P)and((MinKeep=0)or(I>=MinKeep-1))Then Begin Last:=I+1;Break;End;
 End;
 SetLength(NewD,Last);
 For I:=0 to Last-1 do NewD[I]:=C.D[Idx[I]];
 For I:=0 to Last-1 do C.D[I]:=NewD[I];
 C.N:=Last;
 C.Sorted:=False;
End;

Procedure ApplyTempExt(Var C:TCandSet;Temp,Delta,Expo:Single);
Var
 I:LongInt;
 MinT,MaxT,MaxEnt,Entropy,Pr,NormEnt,Dyn:Single;
 MaxL,Sum,Pd:Double;
Begin
 If Delta>0 Then Begin
  MinT:=FMax(0,Temp-Delta);
  MaxT:=Temp+Delta;
  If C.N<=1 Then Exit;
  MaxEnt:=-Ln(1.0/C.N);
  SoftmaxCands(C,True);
  Entropy:=0;
  For I:=0 to C.N-1 do Begin
   Pr:=C.D[I].P;
   If Pr>0 Then Entropy:=Entropy-Pr*Ln(Pr);
  End;
  NormEnt:=Entropy/MaxEnt;
  Dyn:=MinT+(MaxT-MinT)*FPow(NormEnt,Expo);
  TempImpl(C,Dyn);
  MaxL:=C.D[0].Logit;
  Sum:=0;
  For I:=0 to C.N-1 do Begin
   Pd:=Exp(C.D[I].Logit-MaxL);
   C.D[I].P:=Pd;
   Sum:=Sum+Pd;
  End;
  For I:=0 to C.N-1 do C.D[I].P:=C.D[I].P/Sum;
 End
  Else TempImpl(C,Temp);
End;

Procedure ApplyXtc(Var C:TCandSet;Var S:TSampler);
Var
 Chance:Single;
 I,PosLast:LongInt;
Begin
 If(S.P.XtcP<=0)or(S.P.XtcT>0.5)or(C.N<2)Then Exit;
 Chance:=MTUniformF(S.RngXtc);
 If Chance>S.P.XtcP Then Exit;
 SoftmaxCands(C,True);
 PosLast:=0;
 For I:=0 to C.N-1 do Begin
  If C.D[I].P>=S.P.XtcT Then PosLast:=I Else Break;
 End;
 If(C.N-PosLast>=S.P.MinKeep)and(PosLast>0)Then Begin
  Move(C.D[PosLast],C.D[0],(C.N-PosLast)*SizeOf(TCand));
  Dec(C.N,PosLast);
 End;
End;

Procedure ApplyTopNSigma(Var C:TCandSet;N:Single);
Var
 I,Valid:LongInt;
 Mx,Sum,Mean,Acc,Sd:Double;
Begin
 If(N<=0)or(C.N<=1)Then Exit;
 Mx:=C.D[0].Logit;Sum:=0;Valid:=0;
 For I:=0 to C.N-1 do
  If C.D[I].Logit>NegInf/2 Then Begin
   If C.D[I].Logit>Mx Then Mx:=C.D[I].Logit;
   Sum:=Sum+C.D[I].Logit;
   Inc(Valid);
  End;
 If Valid>0 Then Mean:=Sum/Valid Else Mean:=0;
 Acc:=0;
 For I:=0 to C.N-1 do
  If C.D[I].Logit>NegInf/2 Then Acc:=Acc+Sqr(C.D[I].Logit-Mean);
 If Valid>0 Then Sd:=Sqrt(Acc/Valid)Else Sd:=0;
 For I:=0 to C.N-1 do
  If C.D[I].Logit<Mx-(N*Sd)Then C.D[I].Logit:=NegInf;
End;

Function PenaltiesDisabled(Const S:TSampler):Boolean;
Begin
 PenaltiesDisabled:=(S.P.PenaltyLastN<=0)or((S.P.PenaltyRepeat=1.0)and(S.P.PenaltyFreq=0)and(S.P.PenaltyPresent=0));
End;

Procedure ApplyPenalties(Var C:TCandSet;Var S:TSampler);
Var
 I,Cnt:LongInt;
Begin
 If PenaltiesDisabled(S)Then Exit;
 For I:=0 to C.N-1 do Begin
  Cnt:=S.PenCnt[C.D[I].Id];
  If Cnt<=0 Then Continue;
  If C.D[I].Logit<=0 Then C.D[I].Logit:=C.D[I].Logit*S.P.PenaltyRepeat
                     Else C.D[I].Logit:=C.D[I].Logit/S.P.PenaltyRepeat;
  C.D[I].Logit:=C.D[I].Logit-(Cnt*S.P.PenaltyFreq+
    Ord(Cnt>0)*S.P.PenaltyPresent);
 End;
 C.Sorted:=False;
End;

Function DryRat(Const S:TSampler;I:LongInt):LongInt;
Begin
 DryRat:=S.DryLast[Length(S.DryLast)-1-I];
End;

Procedure ApplyDry(Var C:TCandSet;Var S:TSampler);
Var
 LastN,RepLimit,I,J,K,Off,Best,SeqLen,LongestMatch,N,Lt,Rt,P,RightPart,Last_,
   RepeatLen:LongInt;
 RepCount:TIntArray;
 MaxTokRepeat:Array of LongInt;       { par identifiant de jeton, 0 = absent }
 Match:Boolean;
 Tok:LongInt;
 MaxExp:LongInt;
 ExpV:LongInt;
 Pen:Single;
 UsedToks:TIntArray;
Begin
 If(S.P.DryMult=0)or(S.P.DryBase<1.0)or(S.P.DryLastN=0)Then Exit;
 LastN:=Length(S.DryLast);
 If LastN>S.P.DryLastN Then LastN:=S.P.DryLastN;
 If LastN<=S.P.DryAllowed Then Exit;
 SetLength(RepCount,LastN);
 For I:=0 to LastN-1 do RepCount[I]:=0;
 { etape 1 : sequences de redemarrage }
 RepLimit:=LastN;
 For I:=0 to LastN-1 do Begin
  Tok:=DryRat(S,I);
  LongestMatch:=-1;
  For J:=0 to High(S.DryBr)do Begin
   If S.DryBr[J].Head<>Tok Then Continue;
   SeqLen:=Length(S.DryBr[J].Tail);
   If(SeqLen>LongestMatch)and(SeqLen<=I)Then Begin
    Match:=True;
    For Off:=0 to SeqLen-1 do
     If S.DryBr[J].Tail[Off]<>DryRat(S,I-Off-1)Then Begin
       Match:=False;Break;End;
    If Match Then LongestMatch:=SeqLen;
   End;
  End;
  If LongestMatch>=0 Then Begin
   RepLimit:=I-LongestMatch;
   Break;
  End;
 End;
 If RepLimit<S.P.DryAllowed Then Exit;
 { etape 2 : algorithme Z a l'envers }
 Last_:=LastN-1;
 Rt:=0;Lt:=0;
 For K:=1 to LastN-1 do Begin
  If K>Rt Then Begin
   N:=0;
   While(N+K<LastN)and(DryRat(S,N)=DryRat(S,N+K))do Inc(N);
   RepCount[Last_-K]:=IMin(N,RepLimit);
   If N>0 Then Begin Lt:=K;Rt:=K+N-1;End;
  End
   Else Begin
    P:=K-Lt;
    RightPart:=Rt-K+1;
    If RepCount[Last_-P]<RightPart Then Begin
     N:=IMin(RepCount[Last_-P],RepLimit);
     RepCount[Last_-K]:=N;
    End
     Else Begin
      I:=Rt+1;
      While(I<LastN)and(DryRat(S,I)=DryRat(S,I-K))do Inc(I);
      N:=IMin(I-K,RepLimit);
      RepCount[Last_-K]:=N;
      Lt:=K;Rt:=I-1;
     End;
   End;
 End;
 { etape 3 : longueur maximale par jeton }
 SetLength(MaxTokRepeat,S.NVocab);
 SetLength(UsedToks,0);
 For I:=0 to LastN-2 do Begin
  RepeatLen:=RepCount[I];
  If RepeatLen>=S.P.DryAllowed Then Begin
   Tok:=DryRat(S,LastN-2-I);
   If(Tok>=0)and(Tok<S.NVocab)Then Begin
    If MaxTokRepeat[Tok]=0 Then AddInt(UsedToks,Tok);
    If MaxTokRepeat[Tok]<RepeatLen Then MaxTokRepeat[Tok]:=RepeatLen;
   End;
  End;
 End;
 { etape 4 : penalites }
 MaxExp:=0;
 If S.P.DryBase>1.000001 Then MaxExp:=Trunc(88.7228391/Ln(S.P.DryBase));
 For I:=0 to C.N-1 do Begin
  Tok:=C.D[I].Id;
  If(Tok>=0)and(Tok<S.NVocab)and(MaxTokRepeat[Tok]>0)Then Begin
   ExpV:=MaxTokRepeat[Tok]-S.P.DryAllowed;
   If(MaxExp>0)and(ExpV>MaxExp)Then ExpV:=MaxExp;
   Pen:=S.P.DryMult*FPow(S.P.DryBase,ExpV);
   C.D[I].Logit:=C.D[I].Logit-Pen;
  End;
 End;
 C.Sorted:=False;
End;

Function DistSample(Var C:TCandSet;Var R:TMT):LongInt;
Var
 I:LongInt;
 Mx:Single;
 SumCum,Rnd,SumRun,SumTgt:Double;
 Found:Boolean;
Begin
 If C.N=0 Then Begin DistSample:=-1;Exit;End;
 If C.N=1 Then Begin
  MTUniform(R);
  C.D[0].P:=1.0;
  DistSample:=0;
  Exit;
 End;
 Mx:=C.D[0].Logit;
 If not C.Sorted Then
  For I:=1 to C.N-1 do If C.D[I].Logit>Mx Then Mx:=C.D[I].Logit;
 SumCum:=0;
 For I:=0 to C.N-1 do Begin
  C.D[I].P:=Exp(C.D[I].Logit-Mx);
  SumCum:=SumCum+C.D[I].P;
 End;
 Rnd:=MTUniform(R);
 SumRun:=0;SumTgt:=SumCum*Rnd;
 Found:=False;
 DistSample:=C.N-1;
 For I:=0 to C.N-1 do Begin
  If not Found Then Begin
   SumRun:=SumRun+C.D[I].P;
   If SumRun>=SumTgt Then Begin DistSample:=I;Found:=True;End;
  End;
  C.D[I].P:=C.D[I].P/SumCum;
 End;
End;

Function ApplyMirostat(Var C:TCandSet;Var S:TSampler):LongInt;
Var
 I,Idx,M_:LongInt;
 SHat,SumTiBi,SumTiSq,Ti,Bi,Eps,K,Surprise,E:Single;
Begin
 M_:=100;
 SoftmaxCands(C,True);
 SHat:=0;SumTiBi:=0;SumTiSq:=0;
 I:=0;
 While(I<M_-1)and(I<C.N-1)do Begin
  Ti:=Ln((I+2)/(I+1));
  Bi:=Ln(C.D[I].P/C.D[I+1].P);
  SumTiBi:=SumTiBi+Ti*Bi;
  SumTiSq:=SumTiSq+Ti*Ti;
  Inc(I);
 End;
 SHat:=SumTiBi/SumTiSq;
 Eps:=SHat-1;
 K:=FPow((Eps*FPow(2,S.Mu))/(1-FPow(S.NVocab,-Eps)),1/SHat);
 TopKImpl(C,IMax(Trunc(K),1));
 SoftmaxCands(C,True);
 Idx:=DistSample(C,S.RngMiro);
 Surprise:=-FLog2(C.D[Idx].P);
 E:=Surprise-S.P.MiroTau;
 S.Mu:=S.Mu-S.P.MiroEta*E;
 ApplyMirostat:=Idx;
End;

Function ApplyMirostatV2(Var C:TCandSet;Var S:TSampler):LongInt;
Var
 I,Idx:LongInt;
 Surprise,E:Single;
Begin
 SoftmaxCands(C,True);
 I:=0;
 While I<C.N do Begin
  If -FLog2(C.D[I].P)>S.Mu Then Break;
  Inc(I);
 End;
 C.N:=I;
 If C.N=0 Then C.N:=1;
 SoftmaxCands(C,True);
 Idx:=DistSample(C,S.RngMiro);
 Surprise:=-FLog2(C.D[Idx].P);
 E:=Surprise-S.P.MiroTau;
 S.Mu:=S.Mu-S.P.MiroEta*E;
 ApplyMirostatV2:=Idx;
End;

{ ---- initialisation des sequences de rupture DRY ---- }
Procedure DryInitBreakers(Var S:TSampler;Var V:TVocab);
Var
 I,T,P,L,M_,J,K:LongInt;
 Word_,Brk:AnsiString;
 Toks:TIntArray;
 Found:Boolean;
 Match:Boolean;
 N:LongInt;
Begin
 SetLength(S.DryBr,0);
 If(S.P.DryMult=0)or(S.P.DryBase<1.0)or(S.P.DryLastN=0)Then Exit;
 For I:=0 to High(S.P.DryBreakers)do Begin
  Brk:=S.P.DryBreakers[I];
  If Brk='' Then Continue;
  If Length(Brk)>40 Then Brk:=Copy(Brk,1,40);
  For T:=0 to V.NTokens-1 do Begin
   SetLength(Toks,1);Toks[0]:=T;
   Word_:=DetokenizeTokens(V,Toks,1,True,False);
   If Pos(Brk,Word_)>0 Then Begin
    N:=Length(S.DryBr);
    SetLength(S.DryBr,N+1);
    S.DryBr[N].Head:=T;
    SetLength(S.DryBr[N].Tail,0);
   End
    Else Begin
     L:=Length(Word_);
     P:=0;
     While True do Begin
      P:=PosFrom(Brk[1],Word_,P+1);
      If P=0 Then Break;
      { P est 1-base ; comparer Word_[P..] avec Brk }
      Match:=True;
      K:=1;
      While(K<Length(Brk))and(P+K<=L)do Begin
       If Word_[P+K]<>Brk[K+1]Then Begin Match:=False;Break;End;
       Inc(K);
      End;
      If Match Then Begin
       Toks:=VocabTokenize(V,Copy(Brk,K+1,Length(Brk)),False,False);
       If Length(Toks)>20 Then SetLength(Toks,20);
       Found:=False;
       For J:=0 to High(S.DryBr)do
        If(S.DryBr[J].Head=T)and(Length(S.DryBr[J].Tail)=Length(Toks))Then Begin
         Found:=True;
         For M_:=0 to High(Toks)do If S.DryBr[J].Tail[M_]<>Toks[M_]Then
           Found:=False;
         If Found Then Break;
        End;
       If not Found Then Begin
        N:=Length(S.DryBr);
        SetLength(S.DryBr,N+1);
        S.DryBr[N].Head:=T;
        S.DryBr[N].Tail:=Copy(Toks,0,Length(Toks));
       End;
      End;
     End;
    End;
  End;
 End;
End;

Procedure SamplerReset(Var S:TSampler);
Var
 I:LongInt;
Begin
 S.PrevN:=0;
 S.PenPos:=0;S.PenCount:=0;
 For I:=0 to High(S.PenCnt)do S.PenCnt[I]:=0;
 SetLength(S.DryLast,0);
 S.Mu:=2.0*S.P.MiroTau;
 If S.P.Seed=DefaultSeed Then S.SeedCur:=MakeSeed Else S.SeedCur:=S.P.Seed;
 MTSeed(S.RngDist,S.SeedCur);
 MTSeed(S.RngXtc,S.SeedCur);
 MTSeed(S.RngMiro,S.SeedCur);
 S.AdaptiveTargetCur:=S.P.AdaptiveTarget;
End;

Function SamplerInit(Var S:TSampler;Var V:TVocab;Const
  P:TSampParams;NVocab:LongInt):Boolean;
Var
 I:LongInt;
Begin
 S.P:=P;
 S.NVocab:=NVocab;
 If(S.P.PenaltyRepeat<=0)Then Begin
  LogErr('erreur : penalty_repeat doit '+#136+'tre > 0'+#10);
  SamplerInit:=False;Exit;
 End;
 SetLength(S.PenCnt,NVocab);
 If S.P.PenaltyLastN<0 Then S.P.PenaltyLastN:=0;
 SetLength(S.PenRing,S.P.PenaltyLastN+1);
 SetLength(S.Cands.D,NVocab);
 SamplerReset(S);
 DryInitBreakers(S,V);
 S.HasGrammar:=False;
 If S.P.Grammar<>'' Then Begin
  If not GrammarInit(S.P.Grammar,'root',V,S.Gram)Then Begin
   LogErr('erreur : '+#130+'chec de l''analyse de la grammaire'+#10);
   SamplerInit:=False;Exit;
  End;
  S.HasGrammar:=True;
 End;
 SamplerInit:=True;
End;

Procedure SamplerAccept(Var S:TSampler;Var
  V:TVocab;Tok:LongInt;AcceptGrammar:Boolean);
Var
 Old,N:LongInt;
Begin
 If AcceptGrammar and S.HasGrammar Then GrammarAcceptToken(S.Gram,V,Tok);
 { penalites : fenetre glissante }
 If not PenaltiesDisabled(S)Then Begin
  If S.PenCount>=S.P.PenaltyLastN Then Begin
   Old:=S.PenRing[S.PenPos];
   If(Old>=0)and(Old<S.NVocab)Then Dec(S.PenCnt[Old]);
   S.PenRing[S.PenPos]:=Tok;
   S.PenPos:=(S.PenPos+1)mod S.P.PenaltyLastN;
  End
   Else Begin
    S.PenRing[(S.PenPos+S.PenCount)mod S.P.PenaltyLastN]:=Tok;
    Inc(S.PenCount);
   End;
  If(Tok>=0)and(Tok<S.NVocab)Then Inc(S.PenCnt[Tok]);
 End;
 { DRY }
 If(S.P.DryMult<>0)and(S.P.DryBase>=1.0)and(S.P.DryLastN<>0)Then Begin
  N:=Length(S.DryLast);
  If N>=S.P.DryLastN Then Begin
   Move(S.DryLast[1],S.DryLast[0],(N-1)*4);
   S.DryLast[N-1]:=Tok;
  End
   Else Begin
    SetLength(S.DryLast,N+1);
    S.DryLast[N]:=Tok;
   End;
 End;
End;

{ remplit les candidats depuis les logits }
Procedure SamplerSetCands(Var S:TSampler;Logits:PSingle);
Var
 I:LongInt;
Begin
 S.Cands.N:=S.NVocab;
 For I:=0 to S.NVocab-1 do Begin
  S.Cands.D[I].Id:=I;
  S.Cands.D[I].Logit:=Logits[I];
  S.Cands.D[I].P:=0;
 End;
 S.Cands.Sorted:=False;
 S.Cands.Selected:=-1;
End;

Procedure SamplerRunChain(Var S:TSampler);
Var
 K,I:LongInt;
 Sel:LongInt;
 Done:Boolean;
Begin
 If S.P.Mirostat=0 Then Begin
  For K:=0 to High(S.P.Order)do Begin
   If S.Cands.N=0 Then Break;
   Case S.P.Order[K]of
    SK_PENALTIES:ApplyPenalties(S.Cands,S);
    SK_DRY:ApplyDry(S.Cands,S);
    SK_TOPNSIGMA:ApplyTopNSigma(S.Cands,S.P.TopNSigma);
    SK_TOPK:TopKImpl(S.Cands,S.P.TopK);
    SK_TYPP:ApplyTypical(S.Cands,S.P.TypP,S.P.MinKeep);
    SK_TOPP:ApplyTopP(S.Cands,S.P.TopP,S.P.MinKeep);
    SK_MINP:ApplyMinP(S.Cands,S.P.MinP,S.P.MinKeep);
    SK_XTC:ApplyXtc(S.Cands,S);
    SK_TEMP:ApplyTempExt(S.Cands,S.P.Temp,S.P.DynRange,S.P.DynExp);
   End;
  End;
  S.Cands.Selected:=DistSample(S.Cands,S.RngDist);
 End
  Else Begin
   TempImpl(S.Cands,S.P.Temp);
   If S.P.Mirostat=1 Then S.Cands.Selected:=ApplyMirostat(S.Cands,S)
                     Else S.Cands.Selected:=ApplyMirostatV2(S.Cands,S);
  End;
End;

{ Echantillonne un jeton a partir des logits ; renvoie -1 si impossible }
Function SamplerSample(Var S:TSampler;Var V:TVocab;Logits:PSingle):LongInt;
Var
 I:LongInt;
 Id:LongInt;
 One:TCandSet;
 Valid:Boolean;
Begin
 For I:=0 to High(S.P.Bias)do
  If(S.P.Bias[I].Tok>=0)and(S.P.Bias[I].Tok<S.NVocab)Then
   Logits[S.P.Bias[I].Tok]:=Logits[S.P.Bias[I].Tok]+S.P.Bias[I].Bias;
 SamplerSetCands(S,Logits);
 SamplerRunChain(S);
 If S.Cands.Selected<0 Then Begin SamplerSample:=-1;Exit;End;
 Id:=S.Cands.D[S.Cands.Selected].Id;
 If not S.HasGrammar Then Begin SamplerSample:=Id;Exit;End;
 { verifie que le jeton respecte la grammaire }
 SetLength(One.D,1);
 One.N:=1;One.Sorted:=False;One.Selected:=0;
 One.D[0].Id:=Id;One.D[0].Logit:=1.0;One.D[0].P:=1.0;
 GrammarApply(S.Gram,V,One);
 Valid:=One.D[0].Logit>NegInf/2;
 If Valid Then Begin SamplerSample:=Id;Exit;End;
 { rejet : on recommence avec la grammaire en premier }
 SamplerSetCands(S,Logits);
 GrammarApply(S.Gram,V,S.Cands);
 Valid:=False;
 For I:=0 to S.Cands.N-1 do If S.Cands.D[I].Logit>NegInf/2 Then Begin
   Valid:=True;Break;End;
 If not Valid Then Begin SamplerSample:=-1;Exit;End;
 SamplerRunChain(S);
 If S.Cands.Selected<0 Then Begin SamplerSample:=-1;Exit;End;
 SamplerSample:=S.Cands.D[S.Cands.Selected].Id;
End;

{ ------------------------------------------------------------------ }
{ Modeles de conversation (equivalent de llama-chat.cpp)              }
{ ------------------------------------------------------------------ }

Type
 TChatMsg=Record
  Role,Content:AnsiString;
 End;
 TChatMsgs=Array of TChatMsg;

Const
 NBuiltinTpl=49;
 BuiltinTplNames:Array[0..NBuiltinTpl-1]of AnsiString=(
  'bailing','bailing-think','bailing2','chatglm3','chatglm4','chatml',
    'command-r','deepseek','deepseek-ocr',
  'deepseek2','deepseek3','exaone-moe','exaone3','exaone4','falcon3','gemma',
    'gigachat','glmedge','gpt-oss',
  'granite','granite-4.0','granite-4.1','grok-2','hunyuan-dense','hunyuan-moe',
    'hunyuan-vl','kimi-k2','llama2',
  'llama2-sys','llama2-sys-bos','llama2-sys-strip','llama3','llama4','megrez',
    'minicpm','mistral-v1','mistral-v3',
  'mistral-v3-tekken','mistral-v7','mistral-v7-tekken','monarch','openchat',
    'orion','pangu-embedded','phi3','phi4',
  'rwkv-world','seed_oss','smolvlm');

Function IsBuiltinTemplate(Const N:AnsiString):Boolean;
Var
 I:LongInt;
Begin
 IsBuiltinTemplate:=False;
 For I:=0 to NBuiltinTpl-1 do If BuiltinTplNames[I]=N Then
   IsBuiltinTemplate:=True;
 If(N='vicuna')or(N='vicuna-orca')or(N='zephyr')or(N='yandex')or(N='solar-ope'+
   'n')Then IsBuiltinTemplate:=True;
End;

Function ChatTemplateList:AnsiString;
Var
 L:TStrArray;
 I,J:LongInt;
 T:AnsiString;
Begin
 SetLength(L,0);
 For I:=0 to NBuiltinTpl-1 do AddStr(L,BuiltinTplNames[I]);
 AddStr(L,'solar-open');AddStr(L,'vicuna');AddStr(L,'vicuna-orca');AddStr(L,
   'yandex');AddStr(L,'zephyr');
 For I:=1 to High(L)do Begin
  T:=L[I];J:=I-1;
  While(J>=0)and(L[J]>T)do Begin L[J+1]:=L[J];Dec(J);End;
  L[J+1]:=T;
 End;
 ChatTemplateList:=JoinStrs(L,', ');
End;

Function ChatTemplateDetect(Const T:AnsiString):AnsiString;
 Function C(Const S:AnsiString):Boolean;
 Begin
  C:=Pos(S,T)>0;
 End;
Begin
 If IsBuiltinTemplate(T)Then Begin ChatTemplateDetect:=T;Exit;End;
 ChatTemplateDetect:='';
 If C('<|im_start|>')Then Begin
  If C('<|im_sep|>')Then ChatTemplateDetect:='phi4'
  Else If C('<end_of_utterance>')Then ChatTemplateDetect:='smolvlm'
  Else ChatTemplateDetect:='chatml';
 End
 Else If(Copy(T,1,7)='mistral')or C('[INST]')Then Begin
  If C('[SYSTEM_PROMPT]')Then ChatTemplateDetect:='mistral-v7'
  Else If C(''' [INST] '' + system_message')or C('[AVAILABLE_TOOLS]')Then Begin
   If C(' [INST]')Then ChatTemplateDetect:='mistral-v1'
   Else If C('"[INST]"')Then ChatTemplateDetect:='mistral-v3-tekken'
   Else ChatTemplateDetect:='mistral-v3';
  End
  Else Begin
   If C('content.strip()')Then ChatTemplateDetect:='llama2-sys-strip'
   Else If C('bos_token + ''[INST]')Then ChatTemplateDetect:='llama2-sys-bos'
   Else If C('<<SYS>>')Then ChatTemplateDetect:='llama2-sys'
   Else ChatTemplateDetect:='llama2';
  End;
 End
 Else If C('<|assistant|>')and C('<|end|>')Then ChatTemplateDetect:='phi3'
 Else If C('[gMASK]<sop>')Then ChatTemplateDetect:='chatglm4'
 Else If C('<|assistant|>')and C('<|user|>')Then Begin
  If C('<|tool_declare|>')Then ChatTemplateDetect:='exaone-moe'
  Else If C('</s>')Then ChatTemplateDetect:='falcon3'
  Else ChatTemplateDetect:='glmedge';
 End
 Else If C('<|{{ item[''role''] }}|>')and C('<|begin_of_image|>')Then
   ChatTemplateDetect:='glmedge'
 Else If C('<|user|>')and C('<|endoftext|>')Then ChatTemplateDetect:='zephyr'
 Else If C('bos_token + message[''role'']')Then ChatTemplateDetect:='monarch'
 Else If C('<start_of_turn>')Then ChatTemplateDetect:='gemma'
 Else If C('''\n\nAssistant: '' + eos_token')Then ChatTemplateDetect:='orion'
 Else If C('GPT4 Correct ')Then ChatTemplateDetect:='openchat'
 Else If C('USER: ')and C('ASSISTANT: ')Then Begin
  If C('SYSTEM: ')Then ChatTemplateDetect:='vicuna-orca' Else
    ChatTemplateDetect:='vicuna';
 End
 Else If C('### Instruction:')and C('<|EOT|>')Then
   ChatTemplateDetect:='deepseek'
 Else If C('<|START_OF_TURN_TOKEN|>')and C('<|USER_TOKEN|>')Then
   ChatTemplateDetect:='command-r'
 Else If C('<|start_header_id|>')and C('<|end_header_id|>')Then
   ChatTemplateDetect:='llama3'
 Else If C('[gMASK]sop')Then ChatTemplateDetect:='chatglm3'
 Else If C('<'#231#148#168#230#136#183'>')Then ChatTemplateDetect:='minicpm'
 Else If C('''Assistant: '' + message[''content''] + eos_token')Then
   ChatTemplateDetect:='deepseek2'
 Else If C('<'#239#189#156'Assistant'#239#189#156'>')and C('<'#239#189#156'User'#239#189#156'>')and C('<'#239#189#156'end'#226#150#129'of'#226#150#129'sentence'#239#189#156'>')Then
   ChatTemplateDetect:='deepseek3'
 Else If C('[|system|]')and C('[|assistant|]')and C('[|endofturn|]')Then Begin
  If C('[|tool|]')Then ChatTemplateDetect:='exaone4' Else
    ChatTemplateDetect:='exaone3';
 End
 Else If C('rwkv-world')or
   C('{{- ''User: '' + message[''content'']|trim + ''\n\n'' -}}')Then
   ChatTemplateDetect:='rwkv-world'
 Else If C('<|start_of_role|>')Then Begin
  If C('<tool_call>')or C('<tools>')Then Begin
   If C('g4_default_system_message')Then ChatTemplateDetect:='granite-4.0' Else
     ChatTemplateDetect:='granite-4.1';
  End
   Else ChatTemplateDetect:='granite';
 End
 Else If
   C('message[''role''] + additional_special_tokens[0] + message[''content''] '+
   '+ additional_special_tokens[1]')Then
  ChatTemplateDetect:='gigachat'
 Else If C('<|role_start|>')Then ChatTemplateDetect:='megrez'
 Else If C(' '#208#144#209#129#209#129#208#184#209#129#209#130#208#181#208#189#209#130':')Then ChatTemplateDetect:='yandex'
 Else If C('<role>ASSISTANT</role>')and C('''HUMAN''')Then
   ChatTemplateDetect:='bailing'
 Else If C('<role>ASSISTANT</role>')and C('"HUMAN"')and C('<think>')Then
   ChatTemplateDetect:='bailing-think'
 Else If C('<role>ASSISTANT</role>')and C('<role>HUMAN</role>')and
   C('<|role_end|>')Then ChatTemplateDetect:='bailing2'
 Else If C('<|header_start|>')and C('<|header_end|>')Then
   ChatTemplateDetect:='llama4'
 Else If C('<|endofuserprompt|>')Then ChatTemplateDetect:='dots1'
 Else If C('<|extra_0|>')and C('<|extra_4|>')Then
   ChatTemplateDetect:='hunyuan-moe'
 Else If C('<|start|>')and C('<|channel|>')Then ChatTemplateDetect:='gpt-oss'
 Else If C('<'#239#189#156'hy_Assistant'#239#189#156'>')and C('<'#239#189#156'hy_begin'#226#150#129'of'#226#150#129'sentence'#239#189#156'>')Then
   ChatTemplateDetect:='hunyuan-vl'
 Else If C('<'#239#189#156'hy_Assistant'#239#189#156'>')and C('<'#239#189#156'hy_place'#226#150#129'holder'#226#150#129'no'#226#150#129'3'#239#189#156'>')Then
   ChatTemplateDetect:='hunyuan-dense'
 Else If C('<|im_assistant|>assistant<|im_middle|>')Then
   ChatTemplateDetect:='kimi-k2'
 Else If C('<seed:bos>')Then ChatTemplateDetect:='seed_oss'
 Else If C('''Assistant: ''  + message[''content''] + ''<|separator|>')Then
   ChatTemplateDetect:='grok-2'
 Else If C('[unused9]'#231#179#187#231#187#159#239#188#154'[unused10]')Then ChatTemplateDetect:='pangu-embedded'
 Else If C('<|begin|>')and C('<|end|>')and C('<|content|>')Then
   ChatTemplateDetect:='solar-open';
End;

Function UpFirst(Const S:AnsiString):AnsiString;
Begin
 If S='' Then UpFirst:=S Else UpFirst:=UpStr(Copy(S,1,1))+Copy(S,2,Length(S));
End;

Function ChatTemplateApply(Const Tpl:AnsiString;Const
  Chat:TChatMsgs;AddAss:Boolean;Var Dest:AnsiString):Boolean;
Var
 SS:AnsiString;
 I:LongInt;
 Role,Content,SysPrompt,Lead,Trail:AnsiString;
 Inside:Boolean;
 SupportSys,BosInside,StripMsg,TrimAsst:Boolean;
 HasSys:Boolean;
Begin
 SS:='';
 ChatTemplateApply:=True;
 If Tpl='chatml' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|im_start|>'+Chat[I].Role+#10+
    Chat[I].Content+'<|im_end|>'#10;
  If AddAss Then SS:=SS+'<|im_start|>assistant'#10;
 End
 Else If(Tpl='mistral-v7')or(Tpl='mistral-v7-tekken')Then Begin
  If Tpl='mistral-v7' Then Trail:=' ' Else Trail:='';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;Content:=Chat[I].Content;
   If Role='system' Then SS:=SS+'[SYSTEM_PROMPT]'+Trail+Content+
     '[/SYSTEM_PROMPT]'
   Else If Role='user' Then SS:=SS+'[INST]'+Trail+Content+'[/INST]'
   Else SS:=SS+Trail+Content+'</s>';
  End;
 End
 Else If(Tpl='mistral-v1')or(Tpl='mistral-v3')or(Tpl='mistral-v3-tekken')Then
   Begin
  If Tpl='mistral-v1' Then Lead:=' ' Else Lead:='';
  If Tpl='mistral-v3-tekken' Then Trail:='' Else Trail:=' ';
  TrimAsst:=Tpl='mistral-v3';
  Inside:=False;
  For I:=0 to High(Chat)do Begin
   If not Inside Then Begin SS:=SS+Lead+'[INST]'+Trail;Inside:=True;End;
   Role:=Chat[I].Role;Content:=Chat[I].Content;
   If Role='system' Then SS:=SS+Content+#10#10
   Else If Role='user' Then SS:=SS+Content+Lead+'[/INST]'
   Else Begin
    If TrimAsst Then SS:=SS+Trail+TrimS(Content)+'</s>' Else SS:=SS+Trail+
      Content+'</s>';
    Inside:=False;
   End;
  End;
 End
 Else
   If(Tpl='llama2')or(Tpl='llama2-sys')or(Tpl='llama2-sys-bos')or(Tpl='llama2-'+
   'sys-strip')Then Begin
  SupportSys:=Tpl<>'llama2';
  BosInside:=Tpl='llama2-sys-bos';
  StripMsg:=Tpl='llama2-sys-strip';
  Inside:=True;
  SS:='[INST] ';
  For I:=0 to High(Chat)do Begin
   If StripMsg Then Content:=TrimS(Chat[I].Content)Else
     Content:=Chat[I].Content;
   Role:=Chat[I].Role;
   If not Inside Then Begin
    Inside:=True;
    If BosInside Then SS:=SS+'<s>[INST] ' Else SS:=SS+'[INST] ';
   End;
   If Role='system' Then Begin
    If SupportSys Then SS:=SS+'<<SYS>>'#10+Content+#10'<</SYS>>'#10#10
                  Else SS:=SS+Content+#10;
   End
   Else If Role='user' Then SS:=SS+Content+' [/INST]'
   Else Begin SS:=SS+Content+'</s>';Inside:=False;End;
  End;
 End
 Else If Tpl='phi3' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10+Chat[I].Content+
    '<|end|>'#10;
  If AddAss Then SS:=SS+'<|assistant|>'#10;
 End
 Else If Tpl='phi4' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|im_start|>'+Chat[I].Role+'<|im_sep|>'+
    Chat[I].Content+'<|im_end|>';
  If AddAss Then SS:=SS+'<|im_start|>assistant<|im_sep|>';
 End
 Else If Tpl='falcon3' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10+Chat[I].Content+#10;
  If AddAss Then SS:=SS+'<|assistant|>'#10;
 End
 Else If Tpl='zephyr' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10+Chat[I].Content+
    '<|endoftext|>'#10;
  If AddAss Then SS:=SS+'<|assistant|>'#10;
 End
 Else If Tpl='monarch' Then Begin
  For I:=0 to High(Chat)do Begin
   If I=0 Then Lead:='' Else Lead:='<s>';
   SS:=SS+Lead+Chat[I].Role+#10+Chat[I].Content+'</s>'#10;
  End;
  If AddAss Then SS:=SS+'<s>assistant'#10;
 End
 Else If Tpl='gemma' Then Begin
  SysPrompt:='';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then Begin SysPrompt:=SysPrompt+
     TrimS(Chat[I].Content);Continue;End;
   If Role='assistant' Then Role:='model';
   SS:=SS+'<start_of_turn>'+Role+#10;
   If(SysPrompt<>'')and(Role<>'model')Then Begin SS:=SS+SysPrompt+
     #10#10;SysPrompt:='';End;
   SS:=SS+TrimS(Chat[I].Content)+'<end_of_turn>'#10;
  End;
  If AddAss Then SS:=SS+'<start_of_turn>model'#10;
 End
 Else If Tpl='orion' Then Begin
  SysPrompt:='';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then Begin SysPrompt:=SysPrompt+Chat[I].Content;Continue;End
   Else If Role='user' Then Begin
    SS:=SS+'Human: ';
    If SysPrompt<>'' Then Begin SS:=SS+SysPrompt+#10#10;SysPrompt:='';End;
    SS:=SS+Chat[I].Content+#10#10'Assistant: </s>';
   End
   Else SS:=SS+Chat[I].Content+'</s>';
  End;
 End
 Else If Tpl='openchat' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+Chat[I].Content+'<|end_of_turn|>'
   Else SS:=SS+'GPT4 Correct '+UpFirst(Role)+': '+Chat[I].Content+
     '<|end_of_turn|>';
  End;
  If AddAss Then SS:=SS+'GPT4 Correct Assistant:';
 End
 Else If(Tpl='vicuna')or(Tpl='vicuna-orca')Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then Begin
    If Tpl='vicuna-orca' Then SS:=SS+'SYSTEM: '+Chat[I].Content+#10
                         Else SS:=SS+Chat[I].Content+#10#10;
   End
   Else If Role='user' Then SS:=SS+'USER: '+Chat[I].Content+#10
   Else If Role='assistant' Then SS:=SS+'ASSISTANT: '+Chat[I].Content+'</s>'#10;
  End;
  If AddAss Then SS:=SS+'ASSISTANT:';
 End
 Else If Tpl='deepseek' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+Chat[I].Content
   Else If Role='user' Then SS:=SS+'### Instruction:'#10+Chat[I].Content+#10
   Else If Role='assistant' Then SS:=SS+'### Response:'#10+Chat[I].Content+
     #10'<|EOT|>'#10;
  End;
  If AddAss Then SS:=SS+'### Response:'#10;
 End
 Else If Tpl='command-r' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'<|START_OF_TURN_TOKEN|><|SYSTEM_TOKEN|>'+
     TrimS(Chat[I].Content)+'<|END_OF_TURN_TOKEN|>'
   Else If Role='user' Then SS:=SS+'<|START_OF_TURN_TOKEN|><|USER_TOKEN|>'+
     TrimS(Chat[I].Content)+'<|END_OF_TURN_TOKEN|>'
   Else If Role='assistant' Then SS:=SS+
     '<|START_OF_TURN_TOKEN|><|CHATBOT_TOKEN|>'+TrimS(Chat[I].Content)+
     '<|END_OF_TURN_TOKEN|>';
  End;
  If AddAss Then SS:=SS+'<|START_OF_TURN_TOKEN|><|CHATBOT_TOKEN|>';
 End
 Else If Tpl='llama3' Then Begin
  For I:=0 to High(Chat)do
   SS:=SS+'<|start_header_id|>'+Chat[I].Role+'<|end_header_id|>'#10#10+
     TrimS(Chat[I].Content)+'<|eot_id|>';
  If AddAss Then SS:=SS+'<|start_header_id|>assistant<|end_header_id|>'#10#10;
 End
 Else If Tpl='chatglm3' Then Begin
  SS:='[gMASK]sop';
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10' '+Chat[I].Content;
  If AddAss Then SS:=SS+'<|assistant|>';
 End
 Else If Tpl='chatglm4' Then Begin
  SS:='[gMASK]<sop>';
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10+Chat[I].Content;
  If AddAss Then SS:=SS+'<|assistant|>'#10;
 End
 Else If Tpl='glmedge' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|'+Chat[I].Role+'|>'#10+Chat[I].Content;
  If AddAss Then SS:=SS+'<|assistant|>';
 End
 Else If Tpl='minicpm' Then Begin
  For I:=0 to High(Chat)do Begin
   If Chat[I].Role='user' Then SS:=SS+'<'#231#148#168#230#136#183'>'+TrimS(Chat[I].Content)+'<AI>'
   Else SS:=SS+TrimS(Chat[I].Content);
  End;
 End
 Else If Tpl='deepseek2' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+Chat[I].Content+#10#10
   Else If Role='user' Then SS:=SS+'User: '+Chat[I].Content+#10#10
   Else If Role='assistant' Then SS:=SS+'Assistant: '+Chat[I].Content+
     '<'#239#189#156'end'#226#150#129'of'#226#150#129'sentence'#239#189#156'>';
  End;
  If AddAss Then SS:=SS+'Assistant:';
 End
 Else If Tpl='deepseek3' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+Chat[I].Content+#10#10
   Else If Role='user' Then SS:=SS+'<'#239#189#156'User'#239#189#156'>'+Chat[I].Content
   Else If Role='assistant' Then SS:=SS+'<'#239#189#156'Assistant'#239#189#156'>'+Chat[I].Content+
     '<'#239#189#156'end'#226#150#129'of'#226#150#129'sentence'#239#189#156'>';
  End;
  If AddAss Then SS:=SS+'<'#239#189#156'Assistant'#239#189#156'>';
 End
 Else If Tpl='deepseek-ocr' Then Begin
  For I:=0 to High(Chat)do SS:=SS+Chat[I].Content;
 End
 Else If(Tpl='exaone3')or(Tpl='exaone4')Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'[|system|]'+TrimS(Chat[I].Content)+
     '[|endofturn|]'#10
   Else If Role='user' Then SS:=SS+'[|user|]'+TrimS(Chat[I].Content)+#10
   Else If Role='assistant' Then SS:=SS+'[|assistant|]'+TrimS(Chat[I].Content)+
     '[|endofturn|]'#10
   Else If(Role='tool')and(Tpl='exaone4')Then SS:=SS+'[|tool|]'+
     TrimS(Chat[I].Content)+'[|endofturn|]'#10;
  End;
  If AddAss Then SS:=SS+'[|assistant|]';
 End
 Else If Tpl='exaone-moe' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If(Role='system')or(Role='user')or(Role='assistant')or(Role='tool')Then
    SS:=SS+'<|'+Role+'|>'#10+TrimS(Chat[I].Content)+'<|endofturn|>'#10;
  End;
  If AddAss Then SS:=SS+'<|assistant|>'#10;
 End
 Else If Tpl='rwkv-world' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'System: '+TrimS(Chat[I].Content)+#10#10
   Else If Role='user' Then Begin
    SS:=SS+'User: '+TrimS(Chat[I].Content)+#10#10;
    If I=High(Chat)Then SS:=SS+'Assistant:';
   End
   Else If Role='assistant' Then SS:=SS+'Assistant: '+TrimS(Chat[I].Content)+
     #10#10;
  End;
 End
 Else If(Tpl='granite')or(Tpl='granite-4.0')or(Tpl='granite-4.1')Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Tpl='granite' Then Begin
    SS:=SS+'<|start_of_role|>'+Role+'<|end_of_role|>';
    If Role='assistant_tool_call' Then SS:=SS+'<|tool_call|>';
   End
    Else Begin
     If Role='assistant_tool_call' Then SS:=SS+
       '<|start_of_role|>assistant<|end_of_role|><|tool_call|>'
     Else SS:=SS+'<|start_of_role|>'+Role+'<|end_of_role|>';
    End;
   SS:=SS+Chat[I].Content+'<|end_of_text|>'#10;
  End;
  If AddAss Then SS:=SS+'<|start_of_role|>assistant<|end_of_role|>';
 End
 Else If Tpl='gigachat' Then Begin
  HasSys:=(Length(Chat)>0)and(Chat[0].Role='system');
  If HasSys Then SS:='<s>'+Chat[0].Content+'<|message_sep|>' Else SS:='<s>';
  For I:=Ord(HasSys)to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='user' Then SS:=SS+'user<|role_sep|>'+Chat[I].Content+
     '<|message_sep|>available functions<|role_sep|>[]<|message_sep|>'
   Else If Role='assistant' Then SS:=SS+'assistant<|role_sep|>'+Chat[I].Content+
     '<|message_sep|>';
  End;
  If AddAss Then SS:=SS+'assistant<|role_sep|>';
 End
 Else If Tpl='megrez' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|role_start|>'+Chat[I].Role+'<|role_end|>'+
    Chat[I].Content+'<|turn_end|>';
  If AddAss Then SS:=SS+'<|role_start|>assistant<|role_end|>';
 End
 Else If Tpl='yandex' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='user' Then SS:=SS+' '#208#159#208#190#208#187#209#140#208#183#208#190#208#178#208#176#209#130#208#181#208#187#209#140': '+Chat[I].Content+#10#10
   Else If Role='assistant' Then SS:=SS+' '#208#144#209#129#209#129#208#184#209#129#209#130#208#181#208#189#209#130': '+Chat[I].Content+#10#10;
  End;
  If AddAss Then SS:=SS+' '#208#144#209#129#209#129#208#184#209#129#209#130#208#181#208#189#209#130':[SEP]';
 End
 Else If(Tpl='bailing')or(Tpl='bailing-think')Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='user' Then Role:='HUMAN' Else Role:=UpStr(Role);
   SS:=SS+'<role>'+Role+'</role>'+Chat[I].Content;
  End;
  If AddAss Then Begin
   SS:=SS+'<role>ASSISTANT</role>';
   If Tpl='bailing-think' Then SS:=SS+'<think>';
  End;
 End
 Else If Tpl='bailing2' Then Begin
  HasSys:=(Length(Chat)>0)and(Chat[0].Role='system');
  If not HasSys Then SS:='<role>SYSTEM</role>detailed thinking off<|role_end|>';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='user' Then Role:='HUMAN' Else Role:=UpStr(Role);
   SS:=SS+'<role>'+Role+'</role>'+Chat[I].Content+'<|role_end|>';
  End;
  If AddAss Then SS:=SS+'<role>ASSISTANT</role>';
 End
 Else If Tpl='llama4' Then Begin
  For I:=0 to High(Chat)do
   SS:=SS+'<|header_start|>'+Chat[I].Role+'<|header_end|>'#10#10+
     TrimS(Chat[I].Content)+'<|eot|>';
  If AddAss Then SS:=SS+'<|header_start|>assistant<|header_end|>'#10#10;
 End
 Else If Tpl='smolvlm' Then Begin
  SS:='<|im_start|>';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+Chat[I].Content+#10#10
   Else If Role='user' Then SS:=SS+'User: '+Chat[I].Content+
     '<end_of_utterance>'#10
   Else SS:=SS+'Assistant: '+Chat[I].Content+'<end_of_utterance>'#10;
  End;
  If AddAss Then SS:=SS+'Assistant:';
 End
 Else If Tpl='dots1' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'<|system|>'+Chat[I].Content+'<|endofsystem|>'
   Else If Role='user' Then SS:=SS+'<|userprompt|>'+Chat[I].Content+
     '<|endofuserprompt|>'
   Else SS:=SS+'<|response|>'+Chat[I].Content+'<|endofresponse|>';
  End;
  If AddAss Then SS:=SS+'<|response|>';
 End
 Else If Tpl='hunyuan-moe' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'<|startoftext|>'+Chat[I].Content+'<|extra_4|>'
   Else If Role='assistant' Then SS:=SS+Chat[I].Content+'<|eos|>'
   Else SS:=SS+'<|startoftext|>'+Chat[I].Content+'<|extra_0|>';
  End;
 End
 Else If Tpl='gpt-oss' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   SS:=SS+'<|start|>'+Role+'<|message|>'+Chat[I].Content;
   If Role='assistant' Then SS:=SS+'<|return|>' Else SS:=SS+'<|end|>';
  End;
  If AddAss Then SS:=SS+'<|start|>assistant';
 End
 Else If Tpl='hunyuan-dense' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If(I=0)and(Role='system')Then SS:=SS+Chat[I].Content+
     '<'#239#189#156'hy_place'#226#150#129'holder'#226#150#129'no'#226#150#129'3'#239#189#156'>';
   If Role='assistant' Then SS:=SS+'<'#239#189#156'hy_Assistant'#239#189#156'>'+Chat[I].Content+
     '<'#239#189#156'hy_place'#226#150#129'holder'#226#150#129'no'#226#150#129'2'#239#189#156'>'
   Else If Role='user' Then SS:=SS+'<'#239#189#156'hy_User'#239#189#156'>'+Chat[I].Content+
     '<'#239#189#156'hy_Assistant'#239#189#156'>';
  End;
 End
 Else If Tpl='hunyuan-vl' Then Begin
  SS:='<'#239#189#156'hy_begin'#226#150#129'of'#226#150#129'sentence'#239#189#156'>';
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If(I=0)and(Role='system')Then Begin SS:=SS+Chat[I].Content+
     '<'#239#189#156'hy_place'#226#150#129'holder'#226#150#129'no'#226#150#129'3'#239#189#156'>';Continue;End;
   If Role='user' Then SS:=SS+Chat[I].Content+'<'#239#189#156'hy_User'#239#189#156'>'
   Else If Role='assistant' Then SS:=SS+Chat[I].Content+'<'#239#189#156'hy_Assistant'#239#189#156'>';
  End;
 End
 Else If Tpl='kimi-k2' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'<|im_system|>system<|im_middle|>'
   Else If Role='user' Then SS:=SS+'<|im_user|>user<|im_middle|>'
   Else If Role='assistant' Then SS:=SS+'<|im_assistant|>assistant<|im_middle|>'
   Else If Role='tool' Then SS:=SS+'<|im_system|>tool<|im_middle|>';
   SS:=SS+Chat[I].Content+'<|im_end|>';
  End;
  If AddAss Then SS:=SS+'<|im_assistant|>assistant<|im_middle|>';
 End
 Else If Tpl='seed_oss' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='assistant' Then SS:=SS+'<seed:bos>'+Role+#10+TrimS(Chat[I].Content)+
     '<seed:eos>'
   Else SS:=SS+'<seed:bos>'+Role+#10+Chat[I].Content+'<seed:eos>';
  End;
  If AddAss Then SS:=SS+'<seed:bos>assistant'#10;
 End
 Else If Tpl='grok-2' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;
   If Role='system' Then SS:=SS+'System: '+TrimS(Chat[I].Content)+
     '<|separator|>'#10#10
   Else If Role='user' Then SS:=SS+'Human: '+TrimS(Chat[I].Content)+
     '<|separator|>'#10#10
   Else If Role='assistant' Then SS:=SS+'Assistant: '+Chat[I].Content+
     '<|separator|>'#10#10;
  End;
  If AddAss Then SS:=SS+'Assistant:';
 End
 Else If Tpl='pangu-embedded' Then Begin
  For I:=0 to High(Chat)do Begin
   Role:=Chat[I].Role;Content:=Chat[I].Content;
   If(I=0)and(Role<>'system')Then SS:=SS+'[unused9]'#231#179#187#231#187#159#239#188#154'[unused10]';
   If Role='system' Then SS:=SS+'[unused9]'#231#179#187#231#187#159#239#188#154+Content+'[unused10]'
   Else If Role='user' Then SS:=SS+'[unused9]'#231#148#168#230#136#183#239#188#154+Content+'[unused10]'
   Else If Role='assistant' Then SS:=SS+'[unused9]'#229#138#169#230#137#139#239#188#154+Content+'[unused10]'
   Else If Role='tool' Then SS:=SS+'[unused9]'#229#183#165#229#133#183#239#188#154+Content+'[unused10]'
   Else If Role='function' Then SS:=SS+'[unused9]'#230#150#185#230#179#149#239#188#154+Content+'[unused10]';
  End;
  If AddAss Then SS:=SS+'[unused9]'#229#138#169#230#137#139#239#188#154;
 End
 Else If Tpl='solar-open' Then Begin
  For I:=0 to High(Chat)do SS:=SS+'<|begin|>'+Chat[I].Role+'<|content|>'+
    Chat[I].Content+'<|end|>';
  If AddAss Then SS:=SS+'<|begin|>assistant';
 End
 Else ChatTemplateApply:=False;
 Dest:=SS;
End;

{ ------------------------------------------------------------------ }

{ ------------------------------------------------------------------ }
{ Nom de fichier local d'un fichier telecharge                       }
{ ------------------------------------------------------------------ }

Function SafeCacheName(Const S:AnsiString):AnsiString;
Var
 I:LongInt;
 R:AnsiString;
Begin
 R:=S;
 For I:=1 to Length(R)do If R[I]in['/','\',':','*','?','"','<','>','|']Then
   R[I]:='_';
 SafeCacheName:=R;
End;

{ ------------------------------------------------------------------ }
{ Client HTTP/HTTPS (TCPIP32.DLL + TLS32.DLL)                         }
{ ------------------------------------------------------------------ }

{ Remplace WinInet de LLAMA-CLI (Windows). Utilise seulement par le fil
  de calcul : les adresses signees du CDN de Hugging Face font souvent
  plus de 255 caracteres, d'ou les AnsiString. Une seule connexion a la
  fois (TLS32 ne garde qu'une session), fermee apres chaque reponse
  (Connection: close). Le proxy est pris dans HTTPS_PROXY ou HTTP_PROXY
  (SET HTTP_PROXY=hote:port dans CONFIG.SYS) : tunnel CONNECT pour
  https://. Les redirections (301, 302, 303, 307, 308), absolues ou
  relatives, sont suivies (10 au plus) ; le jeton (HF_TOKEN) n'est envoye
  qu'a huggingface.co, jamais au CDN. }

Function SockInit:LongInt;External 'TCPIP32' Name 'sock_init';
Function Socket(D,T,P:LongInt):LongInt;External 'TCPIP32' Name 'socket';
Function Connect(S,A,L:LongInt):LongInt;External 'TCPIP32' Name 'connect';
Function Send(S,B,L,F:LongInt):LongInt;External 'TCPIP32' Name 'send';
Function Recv(S,B,L,F:LongInt):LongInt;External 'TCPIP32' Name 'recv';
Function SoClose(S:LongInt):LongInt;External 'TCPIP32' Name 'soclose';
Function SockErrno:LongInt;External 'TCPIP32' Name 'sock_errno';
Function GetHostByName(P:LongInt):LongInt;External 'TCPIP32' Name 'gethostbyname';
Function TlsOpen(S,PHost:LongInt):LongInt;External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H,B,L:LongInt):LongInt;External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H,B,L:LongInt):LongInt;External 'TLS32' Name 'TLSRECV';
Function TlsClose(H:LongInt):LongInt;External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B,Cb:LongInt):LongInt;External 'TLS32' Name 'TLSERROR';

Var
 NetReady:LongInt;
 NSock,NTls:LongInt;
 NConn:Boolean;
 NRBuf:Array[0..16383]of Byte;
 NRPos,NRLen:LongInt;
 NetProxyHost:AnsiString;
 NetProxyPort:LongInt;
 NetProxyRead:Boolean;
 { progression d'un telechargement (lue par le fil des fenetres) }
 DlDone,DlTotal:Int64;

Function EnvValue(Const Name:AnsiString):AnsiString;
Var
 Z:Array[0..63]of Byte;
 P,K:LongInt;
 R:AnsiString;
Begin
 EnvValue:='';
 For K:=1 to Length(Name)do Z[K-1]:=Ord(Name[K]);
 Z[Length(Name)]:=0;
 P:=0;
 If DosScanEnv(LongInt(@Z),LongInt(@P))<>0 Then Exit;
 If P=0 Then Exit;
 R:='';
 K:=0;
 While(K<1000)and(PByte(P+K)^<>0)do Begin
  R:=R+Chr(PByte(P+K)^);
  Inc(K);
 End;
 EnvValue:=R;
End;

Procedure NetReadProxy;
Var
 S:AnsiString;
 K:LongInt;
Begin
 If NetProxyRead Then Exit;
 NetProxyRead:=True;
 NetProxyHost:='';NetProxyPort:=0;
 S:=EnvValue('HTTPS_PROXY');
 If S='' Then S:=EnvValue('HTTP_PROXY');
 If LoStr(Copy(S,1,7))='http://' Then Delete(S,1,7);
 K:=Pos('@',S);
 If K>0 Then Delete(S,1,K);
 While(Length(S)>0)and(S[Length(S)]='/')do Delete(S,Length(S),1);
 K:=Pos(':',S);
 If K>1 Then Begin
  NetProxyHost:=Copy(S,1,K-1);
  NetProxyPort:=StrToIntDef(Copy(S,K+1,6),0);
  If NetProxyPort<=0 Then NetProxyHost:='';
 End;
End;

Function NetSupported:Boolean;
Begin
 If NetReady=0 Then Begin
  If SockInit=0 Then NetReady:=1 Else NetReady:=-1;
 End;
 NetSupported:=NetReady=1;
End;

Function HostIp(Const H:AnsiString;Var Ip:LongWord):Boolean;
Var
 K,N,V,R,P:LongInt;
 Num:Boolean;
 B:Array[0..3]of Byte;
 Z:Array[0..255]of Byte;
Begin
 HostIp:=False;
 Num:=H<>'';
 For K:=1 to Length(H)do If not(H[K]in['0'..'9','.'])Then Num:=False;
 If Num Then Begin
  N:=0;V:=0;
  For K:=1 to Length(H)do
   If H[K]='.' Then Begin
    If N<4 Then B[N]:=V and 255;
    Inc(N);V:=0;
   End
    Else V:=V*10+Ord(H[K])-48;
  If N<>3 Then Exit;
  B[3]:=V and 255;
 End
  Else Begin
   If Length(H)>250 Then Exit;
   For K:=1 to Length(H)do Z[K-1]:=Ord(H[K]);
   Z[Length(H)]:=0;
   R:=GetHostByName(LongInt(@Z));
   If R=0 Then Exit;
   P:=PLongInt(PLongInt(R+16)^)^;
   If P=0 Then Exit;
   For K:=0 to 3 do B[K]:=PByte(P+K)^;
  End;
 Ip:=B[0]or(B[1]shl 8)or(B[2]shl 16)or(LongWord(B[3])shl 24);
 HostIp:=True;
End;

Procedure NetClose;
Begin
 If NConn Then Begin
  If NTls<>0 Then TlsClose(1);
  SoClose(NSock);
 End;
 NConn:=False;NTls:=0;NRPos:=0;NRLen:=0;
End;

Function NSend(Const S:AnsiString):Boolean;
Begin
 If Length(S)=0 Then Begin NSend:=True;Exit;End;
 If NTls<>0 Then NSend:=TlsSend(1,LongInt(@S[1]),Length(S))=Length(S)
  Else NSend:=Send(NSock,LongInt(@S[1]),Length(S),0)=Length(S);
End;

Function NFill:Boolean;
Begin
 NRPos:=0;
 If EngStop<>0 Then Begin NRLen:=0;NFill:=False;Exit;End;
 If NTls<>0 Then NRLen:=TlsRecv(1,LongInt(@NRBuf),SizeOf(NRBuf))
  Else NRLen:=Recv(NSock,LongInt(@NRBuf),SizeOf(NRBuf),0);
 If NRLen<0 Then NRLen:=0;
 NFill:=NRLen>0;
End;

Function NGetLine(Var S:AnsiString):Boolean;
Var
 C:Byte;
Begin
 NGetLine:=False;
 S:='';
 Repeat
  If NRPos>=NRLen Then If not NFill Then Exit;
  C:=NRBuf[NRPos];
  Inc(NRPos);
  If C=10 Then Begin NGetLine:=True;Exit;End;
  If(C<>13)and(Length(S)<8192)Then S:=S+Chr(C);
 Until False;
End;

{ decoupe une adresse http(s)://hote[:port]/chemin }
Function SplitUrl(Const Url:AnsiString;Var Https:Boolean;Var Host:AnsiString;
  Var Port:LongInt;Var Path:AnsiString):Boolean;
Var
 U:AnsiString;
 K:LongInt;
Begin
 SplitUrl:=False;
 U:=Url;
 If LoStr(Copy(U,1,8))='https://' Then Begin Https:=True;Delete(U,1,8);Port:=443;End
  Else If LoStr(Copy(U,1,7))='http://' Then Begin Https:=False;Delete(U,1,7);Port:=80;End
  Else Exit;
 K:=Pos('/',U);
 If K=0 Then Begin Host:=U;Path:='/';End
  Else Begin Host:=Copy(U,1,K-1);Path:=Copy(U,K,Length(U));End;
 K:=Pos(':',Host);
 If K>0 Then Begin
  Port:=StrToIntDef(Copy(Host,K+1,6),Port);
  Host:=Copy(Host,1,K-1);
 End;
 SplitUrl:=Host<>'';
End;

Function NetOpen(Https:Boolean;Const Host:AnsiString;Port:LongInt;
  Var Err:AnsiString):Boolean;
Var
 Ad:Array[0..15]of Byte;
 Ip:LongWord;
 CHost,Line:AnsiString;
 CPort,K,St:LongInt;
 Z:Array[0..259]of Byte;
Begin
 NetOpen:=False;
 NetClose;
 If not NetSupported Then Begin
  Err:='le r'+#130+'seau n''est pas disponible (carte r'+#130+
    'seau, DHCP : voir IFCONFIG)';
  Exit;
 End;
 NetReadProxy;
 CHost:=Host;CPort:=Port;
 If NetProxyHost<>'' Then Begin CHost:=NetProxyHost;CPort:=NetProxyPort;End;
 If not HostIp(CHost,Ip)Then Begin
  Err:='h'+#147+'te inconnu : '+CHost+' (serveur de noms injoignable ?)';
  Exit;
 End;
 FillChar(Ad,SizeOf(Ad),0);
 Ad[0]:=16;Ad[1]:=2;Ad[2]:=(CPort shr 8)and 255;Ad[3]:=CPort and 255;
 Move(Ip,Ad[4],4);
 NSock:=Socket(2,1,0);
 If NSock<0 Then Begin Err:='impossible de cr'+#130+'er une connexion';Exit;End;
 If Connect(NSock,LongInt(@Ad),16)<>0 Then Begin
  Err:='connexion impossible '+#133+' '+CHost+':'+IStr(CPort)+' (erreur '+
    IStr(SockErrno)+')';
  SoClose(NSock);
  Exit;
 End;
 NConn:=True;NTls:=0;NRPos:=0;NRLen:=0;
 If Https Then Begin
  If NetProxyHost<>'' Then Begin
   If not NSend('CONNECT '+Host+':'+IStr(Port)+' HTTP/1.1'+#13#10+'Host: '+
     Host+':'+IStr(Port)+#13#10#13#10)Then Begin
    Err:='le proxy ne r'+#130+'pond pas';NetClose;Exit;
   End;
   St:=0;
   Repeat
    If not NGetLine(Line)Then Begin
     Err:='le proxy a ferm'+#130+' la connexion';NetClose;Exit;
    End;
    If(St=0)and(Line<>'')Then Begin
     K:=Pos(' ',Line);
     If K>0 Then St:=StrToIntDef(Copy(Line,K+1,3),0);
    End;
   Until Line='';
   If(St<200)or(St>299)Then Begin
    Err:='le proxy refuse le tunnel vers '+Host+' (code '+IStr(St)+')';
    NetClose;Exit;
   End;
  End;
  For K:=1 to Length(Host)do Z[K-1]:=Ord(Host[K]);
  Z[Length(Host)]:=0;
  If TlsOpen(NSock,LongInt(@Z))<>1 Then Begin
   TlsError(LongInt(@Z),250);
   Line:='';K:=0;
   While(K<250)and(Z[K]<>0)do Begin Line:=Line+Chr(Z[K]);Inc(K);End;
   Err:='connexion s'+#130+'curis'+#130+'e impossible avec '+Host+' : '+Line;
   SoClose(NSock);NConn:=False;
   Exit;
  End;
  NTls:=1;
 End;
 NetOpen:=True;
End;

Function NetHexVal(Const S:AnsiString):Int64;
Var
 I:LongInt;
 V:Int64;
 C:Char;
Begin
 V:=0;
 For I:=1 to Length(S)do Begin
  C:=UpCase(S[I]);
  If C in['0'..'9']Then V:=V*16+Ord(C)-48
   Else If C in['A'..'F']Then V:=V*16+Ord(C)-55
   Else Break;
 End;
 NetHexVal:=V;
End;

{ Demande GET. Dest='' : le corps va dans Body ; sinon il est ecrit dans
  le fichier Dest (via Dest.part, renomme a la fin ; seulement si la
  reponse est 200). Une connexion coupee pendant un telechargement est
  reprise la ou elle s'est arretee (Range: bytes=N-, reponse 206), 30 fois
  au plus. Resultat : vrai si tout est recu ; Status recoit le code HTTP
  (0 en cas d'erreur reseau) et Err le message. }
Function HttpGet(Const Url0,Token,Dest:AnsiString;Var Body:AnsiString;
  Var Status:LongInt;Var Err:AnsiString):Boolean;
Var
 Url,Line,Loc,Tmp:AnsiString;
 Chunked,HasLen,Ok:Boolean;
 Hops,W,Retry:LongInt;
 CLen,CSize,Total:Int64;
 F:File;
 FOpen:Boolean;

 Procedure Sink(P,Cnt:LongInt);
 Var
  L0:LongInt;
 Begin
  If Cnt<=0 Then Exit;
  If FOpen Then Begin
   BlockWrite(F,NRBuf[P],Cnt,W);
   If(IOResult<>0)or(W<>Cnt)Then Begin
    Ok:=False;
    Err:='erreur d'''+#130+'criture (disque plein ?) : '+Tmp;
   End;
  End
   Else Begin
    If Length(Body)>16777216 Then Exit;
    L0:=Length(Body);
    SetLength(Body,L0+Cnt);
    Move(NRBuf[P],Body[L0+1],Cnt);
   End;
  Inc(DlDone,Cnt);
 End;

 { copie au plus Cnt octets du flux (Cnt<0 : jusqu'a la fermeture) ;
   faux si le flux s'arrete avant }
 Function CopyBody(Cnt:Int64):Boolean;
 Var
  Av:LongInt;
 Begin
  CopyBody:=True;
  While Ok and((Cnt<0)or(Cnt>0))do Begin
   If NRPos>=NRLen Then Begin
    If not NFill Then Begin CopyBody:=Cnt<0;Exit;End;
   End;
   Av:=NRLen-NRPos;
   If(Cnt>=0)and(Av>Cnt)Then Av:=Cnt;
   Sink(NRPos,Av);
   Inc(NRPos,Av);
   If Cnt>0 Then Dec(Cnt,Av);
   If EngStop<>0 Then Begin Ok:=False;Err:='t'+#130+'l'+#130+
     'chargement interrompu';End;
  End;
  If not Ok Then CopyBody:=False;
 End;

 { envoie la demande (a partir de l'octet From si From>0) et lit l'entete }
 Function Request(Const U:AnsiString;From:Int64):Boolean;
 Var
  Https:Boolean;
  Host,Path,Req,HN,HV:AnsiString;
  Port,K:LongInt;
 Begin
  Request:=False;
  Status:=0;
  If not SplitUrl(U,Https,Host,Port,Path)Then Begin
   Err:='adresse non valable : '+Copy(U,1,200);Exit;
  End;
  EngInfo:=Copy('Connexion '+#133+' '+Host+'...',1,255);
  If not NetOpen(Https,Host,Port,Err)Then Exit;
  If(NetProxyHost<>'')and not Https Then Req:='GET '+U+' HTTP/1.1'
   Else Req:='GET '+Path+' HTTP/1.1';
  Req:=Req+#13#10+'Host: '+Host;
  If(Https and(Port<>443))or(not Https and(Port<>80))Then Req:=Req+':'+IStr(Port);
  Req:=Req+#13#10+'User-Agent: AGENTIA/1.0 (OS2-Zero)'+#13#10+
    'Accept: */*'+#13#10+'Accept-Encoding: identity'+#13#10;
  If From>0 Then Req:=Req+'Range: bytes='+IStr(From)+'-'+#13#10;
  If(Token<>'')and(LoStr(Host)='huggingface.co')Then
   Req:=Req+'Authorization: Bearer '+Token+#13#10;
  Req:=Req+'Connection: close'+#13#10#13#10;
  If not NSend(Req)or not NGetLine(Line)Then Begin
   Err:='le serveur '+Host+' a ferm'+#130+' la connexion';
   NetClose;Exit;
  End;
  K:=Pos(' ',Line);
  If K>0 Then Status:=StrToIntDef(Copy(Line,K+1,3),0);
  Chunked:=False;HasLen:=False;CLen:=0;Loc:='';
  Repeat
   If not NGetLine(Line)Then Begin
    Err:='r'+#130+'ponse incompl'+#138+'te de '+Host;NetClose;Exit;
   End;
   K:=Pos(':',Line);
   If K>0 Then Begin
    HN:=LoStr(Copy(Line,1,K-1));
    HV:=Copy(Line,K+1,Length(Line));
    While(Length(HV)>0)and(HV[1]=' ')do Delete(HV,1,1);
    If HN='content-length' Then Begin HasLen:=True;CLen:=StrToIntDef(HV,0);End
     Else If HN='transfer-encoding' Then Chunked:=Pos('chunked',LoStr(HV))>0
     Else If HN='location' Then Begin
      Loc:=HV;
      { adresse relative : meme serveur }
      If Copy(Loc,1,2)='//' Then Begin
       If Https Then Loc:='https:'+Loc Else Loc:='http:'+Loc;
      End
       Else If Copy(Loc,1,1)='/' Then Begin
        If Https Then Loc:='https://'+Host Else Loc:='http://'+Host;
        If(Https and(Port<>443))or(not Https and(Port<>80))Then Loc:=Loc+':'+IStr(Port);
        Loc:=Loc+HV;
       End;
     End;
   End;
  Until Line='';
  Request:=True;
 End;

 { motif donne par TLS32 apres une coupure (journal du moteur) }
 Procedure TlsWhy;
 Var
  Z:Array[0..259]of Byte;
  K:LongInt;
  S:AnsiString;
 Begin
  If NTls=0 Then Exit;
  Z[0]:=0;
  TlsError(LongInt(@Z),250);
  S:='';K:=0;
  While(K<250)and(Z[K]<>0)do Begin S:=S+Chr(Z[K]);Inc(K);End;
  If S<>'' Then LogWrn('TLS : '+S+#10);
 End;

Begin
 HttpGet:=False;
 Body:='';Status:=0;Err:='';
 Url:=Url0;
 FOpen:=False;
 DlDone:=0;DlTotal:=0;
 NetReadProxy;
 Hops:=0;
 Repeat
  If not Request(Url,0)Then Exit;
  If((Status=301)or(Status=302)or(Status=303)or(Status=307)or(Status=308))and
    (Loc<>'')Then Begin
   NetClose;
   Url:=Loc;
   Inc(Hops);
   If Hops>10 Then Begin Err:='trop de redirections';Exit;End;
  End
   Else Break;
 Until False;
 Ok:=True;
 DlDone:=0;
 If HasLen Then DlTotal:=CLen Else DlTotal:=0;
 Total:=CLen;
 If(Status=200)and(Dest<>'')Then Begin
  Tmp:=Dest+'.part';
  Assign(F,Tmp);
  Rewrite(F,1);
  If IOResult<>0 Then Begin
   Err:='impossible de cr'+#130+'er le fichier '+Tmp;NetClose;Exit;
  End;
  FOpen:=True;
 End;
 If Chunked Then Begin
  Repeat
   If not NGetLine(Line)Then Begin Ok:=False;Err:='flux interrompu';Break;End;
   CSize:=NetHexVal(Line);
   If CSize=0 Then Begin
    Repeat Until not NGetLine(Line)or(Line='');
    Break;
   End;
   If not CopyBody(CSize)Then Begin
    If Err='' Then Err:='flux interrompu';
    Ok:=False;Break;
   End;
   NGetLine(Line);
  Until not Ok;
 End
  Else If HasLen Then Begin
   Retry:=0;
   While Ok and not CopyBody(Total-DlDone)do Begin
    { connexion coupee : reprise a partir de l'octet DlDone (fichier seulement) }
    TlsWhy;
    NetClose;
    If not FOpen or((Status<>200)and(Status<>206))Then Begin Ok:=False;Break;End;
    Inc(Retry);
    If Retry>30 Then Begin Ok:=False;Break;End;
    LogWrn('connexion coup'+#130+'e apr'+#138+'s '+IStr(DlDone)+' octets : reprise ('+
      IStr(Retry)+')'+#10);
    DosSleep(1000);
    If EngStop<>0 Then Begin Ok:=False;Err:='t'+#130+'l'+#130+'chargement interrompu';Break;End;
    If not Request(Url,DlDone)Then Begin Status:=206;Continue;End;
    If Status=206 Then Continue;
    If Status=200 Then Begin
     { le serveur ne sait pas reprendre : on recommence au debut }
     Seek(F,0);Truncate(F);
     If IOResult<>0 Then;
     DlDone:=0;
     Continue;
    End;
    Ok:=False;
   End;
   If not Ok and(Err='')Then
    Err:='connexion coup'+#130+'e ('+IStr(DlDone)+' octets sur '+IStr(Total)+')';
   If Ok Then Status:=200;
  End
  Else CopyBody(-1);
 NetClose;
 If FOpen Then Begin
  Close(F);
  If IOResult<>0 Then;
  FOpen:=False;
  If not Ok Then Begin
   Erase(F);If IOResult<>0 Then;
   Exit;
  End;
  Assign(F,Dest);
  Erase(F);
  If IOResult<>0 Then;
  Assign(F,Tmp);
  Rename(F,Dest);
  If IOResult<>0 Then Begin Err:='impossible de renommer '+Tmp;Exit;End;
 End;
 If not Ok Then Exit;
 If Status<>200 Then Begin
  Err:='le serveur r'+#130+'pond '+IStr(Status);
  If Status=401 Then Err:=Err+' (d'+#130+'p'+#147+
    't priv'+#130+' ou inexistant : jeton HF_TOKEN ?)'
  Else If Status=404 Then Err:=Err+' (introuvable)';
  Exit;
 End;
 HttpGet:=True;
End;

Function HttpGetString(Const Url,Token:AnsiString;Var Body:AnsiString;Var
  Status:LongInt):Boolean;
Var
 Err:AnsiString;
Begin
 HttpGetString:=HttpGet(Url,Token,'',Body,Status,Err);
 If Err<>'' Then LogErr('r'+#130+'seau : '+Err+#10);
End;

Function HttpDownload(Const Url,Token,Dest:AnsiString;Var
  Err:AnsiString):Boolean;
Var
 Body:AnsiString;
 Status:LongInt;
Begin
 HttpDownload:=HttpGet(Url,Token,Dest,Body,Status,Err);
End;

{ ------------------------------------------------------------------ }
{ Conversions UTF-8 <-> page de code 850 (fil de calcul)              }
{ ------------------------------------------------------------------ }

Function Utf8Enc(U:LongInt):AnsiString;
Begin
 If U<$80 Then Utf8Enc:=Chr(U)
 Else If U<$800 Then Utf8Enc:=Chr($C0 or(U shr 6))+Chr($80 or(U and $3F))
 Else Utf8Enc:=Chr($E0 or(U shr 12))+Chr($80 or((U shr 6)and $3F))+
   Chr($80 or(U and $3F));
End;

Function Cp850ToUtf8(P:PChar;N:LongInt):AnsiString;
Var
 I,C:LongInt;
 R:AnsiString;
Begin
 R:='';
 For I:=0 to N-1 do Begin
  C:=Ord(P[I]);
  If C<128 Then R:=R+Chr(C) Else R:=R+Utf8Enc(Cp850Uni[C]);
 End;
 Cp850ToUtf8:=R;
End;

{ caractere Unicode -> CP850 ; '' si rien d'approchant (emoji...) }
Function UniTo850(U:LongInt):AnsiString;
Var
 I:LongInt;
Begin
 UniTo850:='';
 If U<128 Then Begin UniTo850:=Chr(U);Exit;End;
 If(U>=$A0)and(U<=$FF)Then Begin
  If U=$A0 Then UniTo850:=' ' Else UniTo850:=Chr(Lat1To850[U]);
  Exit;
 End;
 For I:=128 to 255 do If Cp850Uni[I]=U Then Begin UniTo850:=Chr(I);Exit;End;
 Case U of
  $2018,$2019,$201A,$2032:UniTo850:='''';
  $201C,$201D,$201E,$2033:UniTo850:='"';
  $2010,$2011,$2012,$2013,$2014,$2015,$2212:UniTo850:='-';
  $2026:UniTo850:='...';
  $2022,$2023,$25CF,$2043:UniTo850:=Chr(254);
  $2002,$2003,$2009,$202F,$200A:UniTo850:=' ';
  $2192:UniTo850:='->';
  $2190:UniTo850:='<-';
  $2264:UniTo850:='<=';
  $2265:UniTo850:='>=';
  $2260:UniTo850:='!=';
  $00D7:UniTo850:='x';
  $0152:UniTo850:='OE';
  $0153:UniTo850:='oe';
  $20AC:UniTo850:='EUR';
  $2122:UniTo850:='(TM)';
 End;
End;

Var
 U8Pend:AnsiString;

Procedure OutPut850(Const S:AnsiString);
Var
 I,Nx:LongInt;
Begin
 For I:=1 to Length(S)do Begin
  Nx:=(OutHead+1)mod OutMax;
  While Nx=OutTail do Begin
   DosSleep(10);
   If EngStop<>0 Then Exit;
  End;
  OutRing[OutHead]:=S[I];
  OutHead:=Nx;
 End;
End;

{ morceau de texte UTF-8 produit par le modele -> anneau de sortie }
Procedure EmitUtf8(Const S:AnsiString);
Var
 B:AnsiString;
 I,C,L,U,K:LongInt;
 R:AnsiString;
Begin
 B:=U8Pend+S;
 U8Pend:='';
 R:='';
 I:=1;
 While I<=Length(B)do Begin
  C:=Ord(B[I]);
  If C<$80 Then Begin
   If C<>13 Then R:=R+Chr(C);
   Inc(I);Continue;
  End;
  If(C and $E0)=$C0 Then L:=2
   Else If(C and $F0)=$E0 Then L:=3
   Else If(C and $F8)=$F0 Then L:=4
   Else Begin Inc(I);Continue;End;
  If I+L-1>Length(B)Then Begin
   U8Pend:=Copy(B,I,L);
   Break;
  End;
  If L=2 Then U:=C and $1F Else If L=3 Then U:=C and $0F Else U:=C and 7;
  For K:=1 to L-1 do U:=(U shl 6)or(Ord(B[I+K])and $3F);
  R:=R+UniTo850(U);
  Inc(I,L);
 End;
 If R<>'' Then OutPut850(R);
End;

Var
 Mdl:TModel;
 Cx:TCtx;
 Smp:TSampler;
 TplName:AnsiString;
 ChatMsgs:TChatMsgs;

{ ------------------------------------------------------------------ }
{ Conversation : formatage des messages (de LLAMA-CLI)               }
{ ------------------------------------------------------------------ }

Function RenderChat(Const Msgs:TChatMsgs;AddAss:Boolean):AnsiString;
Var
 R:AnsiString;
Begin
 R:='';
 If not ChatTemplateApply(TplName,Msgs,AddAss,R)Then R:='';
 RenderChat:=R;
End;

{ equivalent de common_chat_format_single + ajout du message a l'historique }
{ date et heure du moment, en francais et en UTF-8 (texte destine au modele) }
Function DateTimeText:AnsiString;
Const
 Jours:Array[0..6]of AnsiString=('dimanche','lundi','mardi','mercredi','jeudi','vendredi','samedi');
Var
 Y,Mo,D,Dw,H,Mi,S,S100:Word;
 NomMois:AnsiString;
Begin
 GetDate(Y,Mo,D,Dw);
 GetTime(H,Mi,S,S100);
 Case Mo of
  1:NomMois:='janvier';
  2:NomMois:='f'+Chr($C3)+Chr($A9)+'vrier';
  3:NomMois:='mars';
  4:NomMois:='avril';
  5:NomMois:='mai';
  6:NomMois:='juin';
  7:NomMois:='juillet';
  8:NomMois:='ao'+Chr($C3)+Chr($BB)+'t';
  9:NomMois:='septembre';
  10:NomMois:='octobre';
  11:NomMois:='novembre';
  Else NomMois:='d'+Chr($C3)+Chr($A9)+'cembre';
 End;
 DateTimeText:='Nous sommes le '+Jours[Dw]+' '+IStr(D)+' '+NomMois+' '+IStr(Y)+
  ' et il est '+IStr(H)+' h '+Chr(48+Mi div 10)+Chr(48+Mi mod 10)+
  '. R'+Chr($C3)+Chr($A9)+'ponds en utilisant ces informations.';
End;

{ le message de l'utilisateur parle-t-il de la date ou de l'heure ? (mots entiers) }
Function AsksDateTime(Const Msg:AnsiString):Boolean;
Const
 NW=24;
 Mots:Array[1..NW]of AnsiString=('heure','heures','date','dates','aujourd','demain','hier',
  'maintenant','mois','semaine','jour','jours','annee','time','today','tomorrow','yesterday',
  'now','day','month','year','week','clock','journee');
Var
 I,J:LongInt;
 W,L:AnsiString;
Begin
 AsksDateTime:=False;
 L:=LoStr(Msg)+' ';
 W:='';
 For I:=1 to Length(L)do Begin
  If L[I]in['a'..'z','0'..'9',#128..#255]Then W:=W+L[I]
   Else Begin
    If W<>'' Then Begin
     If W=('ann'+Chr($C3)+Chr($A9)+'e')Then W:='annee';
     For J:=1 to NW do If W=Mots[J]Then Begin AsksDateTime:=True;Exit;End;
    End;
    W:='';
   End;
 End;
End;

Var
 DateTimeAuto:Boolean=True;

Function ChatAddAndFormat(Const Role,Content:AnsiString):AnsiString;
Var
 Past,All:TChatMsgs;
 FmtPast,Full,SS,Msg:AnsiString;
 N:LongInt;
 AddAss:Boolean;
Begin
 AddAss:=Role='user';
 Msg:=Content;
 If AddAss and DateTimeAuto and AsksDateTime(Content)Then Msg:='['+DateTimeText+']'+#10+Content;
 Past:=Copy(ChatMsgs,0,Length(ChatMsgs));
 FmtPast:='';
 If Length(Past)>0 Then FmtPast:=RenderChat(Past,False);
 N:=Length(ChatMsgs);
 SetLength(ChatMsgs,N+1);
 ChatMsgs[N].Role:=Role;ChatMsgs[N].Content:=Msg;
 Full:=RenderChat(ChatMsgs,AddAss);
 SS:='';
 If AddAss and(FmtPast<>'')and(FmtPast[Length(FmtPast)]=#10)Then SS:=#10;
 SS:=SS+Copy(Full,Length(FmtPast)+1,Length(Full));
 ChatAddAndFormat:=SS;
End;

Function TokenizeText(Const Text:AnsiString;AddSpecial,
  ParseSpecial:Boolean):TIntArray;
Var
 Sp:Boolean;
Begin
 Sp:=AddSpecial;
 { si le texte commence deja par BOS (modele de conversation), on ne le rajoute pas }
 If Sp and(Mdl.V.BOS>=0)and(Mdl.V.Text[Mdl.V.BOS]<>'')and StartsWith(Text,
   Mdl.V.Text[Mdl.V.BOS])Then Sp:=False;
 TokenizeText:=VocabTokenize(Mdl.V,Text,Sp,ParseSpecial);
End;

Function Piece(Tok:LongInt;Special:Boolean):AnsiString;
Begin
 Piece:=TokenToPiece(Mdl.V,Tok,Special,0);
End;

Procedure AppendInts(Var A:TIntArray;Const B:TIntArray);
Var
 N,I:LongInt;
Begin
 N:=Length(A);
 SetLength(A,N+Length(B));
 For I:=0 to High(B)do A[N+I]:=B[I];
End;

{ ------------------------------------------------------------------ }
{ Fil de calcul : chargement, conversation, Hugging Face              }
{ ------------------------------------------------------------------ }

Var
 AssistantSS:AnsiString;
 PendTok:TIntArray;
 NeedResync:Boolean;
 NKeep:LongInt;
 UBatch:LongInt;

Function ShortOf(Const S:AnsiString):ShortString;
Begin
 ShortOf:=Copy(S,1,255);
End;

Procedure SetInfo(Const S:AnsiString);
Begin
 EngInfo:=ShortOf(S);
End;

{ parametres d'echantillonnage choisis dans Options }
Procedure EngSamplerSetup;
Var
 SP:TSampParams;
Begin
 SampDefaults(SP);
 SP.Temp:=PrmTemp/100.0;
 SP.TopK:=PrmTopK;
 SP.TopP:=PrmTopP/100.0;
 SP.MinP:=PrmMinP/100.0;
 SP.PenaltyRepeat:=PrmRepeat/100.0;
 SP.PenaltyLastN:=64;
 If PrmSeed>=0 Then SP.Seed:=PrmSeed;
 If not SamplerInit(Smp,Mdl.V,SP,Mdl.NVocab)Then
  Fatal('param'+#138+'tres d'''+#130+'chantillonnage non valables');
 PrmChanged:=False;
End;

Procedure FreeP(Var P:PSingle);
Begin
 If P<>Nil Then FreeMem(P);
 P:=Nil;
End;

{ libere le modele, le contexte et les tampons des produits matriciels }
Procedure EngFree;
Var
 I:LongInt;
Begin
 For I:=0 to High(Mdl.G.T)do
  If Mdl.G.T[I].Data<>Nil Then Begin
   FreeMem(Mdl.G.T[I].Data);
   Mdl.G.T[I].Data:=Nil;
  End;
 For I:=0 to High(Cx.KC)do FreeP(Cx.KC[I]);
 For I:=0 to High(Cx.VC)do FreeP(Cx.VC[I]);
 SetLength(Cx.KC,0);SetLength(Cx.VC,0);
 FreeP(Cx.X);FreeP(Cx.XN);FreeP(Cx.OB);FreeP(Cx.Q);FreeP(Cx.Kb);FreeP(Cx.Vb);
 FreeP(Cx.QKV);FreeP(Cx.AO);FreeP(Cx.FG);FreeP(Cx.FU);FreeP(Cx.Hid);
 FreeP(Cx.Acc);FreeP(Cx.Tmp);FreeP(Cx.RL);FreeP(Cx.Logits);FreeP(Cx.Scores);
 FreeP(Cx.W4);FreeP(Cx.RopeCs);FreeP(Cx.RopeCsS);
 If PoolReady Then Begin
  For I:=0 to PoolN-1 do If PoolScratch[I]<>Nil Then Begin
   FreeMem(PoolScratch[I]);PoolScratch[I]:=Nil;
  End;
  PoolReady:=False;
 End;
 If XQBuf<>Nil Then FreeMem(XQBuf);
 XQBuf:=Nil;XQBufSize:=0;
 EngLoaded:=False;
 EngModel:='';
 EngNPast:=0;
End;

Procedure EngResetChat;
Begin
 SetLength(ChatMsgs,0);
 If EngLoaded Then Begin
  CtxClear(Cx);
  SamplerReset(Smp);
 End;
 SetLength(PendTok,0);
 NeedResync:=True;
 AssistantSS:='';
 U8Pend:='';
 If PrmSys<>'' Then Begin
  SetLength(ChatMsgs,1);
  ChatMsgs[0].Role:='system';
  ChatMsgs[0].Content:=Cp850ToUtf8(@PrmSys[1],Length(PrmSys));
 End;
 EngNPast:=0;
End;

Procedure EngLoad(Const Path:AnsiString);
Var
 NCtx,K:LongInt;
 Rope:TRopeOpts;
 TplSrc:AnsiString;
Begin
 EngBusy:=EB_LOAD;
 EngProg:=0;
 SetInfo('Chargement de '+PathLastPart(Path)+'...');
 If EngLoaded or(Length(Mdl.G.T)>0)Then EngFree;
 EngAbortable:=True;
 LogInf('chargement du mod'+#138+'le '+Path+#10);
 LoadModel(Path,Mdl,False);
 EngAbortable:=False;
 NCtx:=PrmNCtx;
 If NCtx<128 Then NCtx:=128;
 If(Mdl.NCtxTrain>0)and(NCtx>Mdl.NCtxTrain)Then NCtx:=Mdl.NCtxTrain;
 { cache KV limite a 96 Mo }
 While(NCtx>256)and(KVBytesFor(Mdl,NCtx)>100663296)do NCtx:=NCtx div 2;
 UBatch:=16;
 If UBatch>NCtx Then UBatch:=NCtx;
 FillChar(Rope,SizeOf(Rope),0);
 Rope.ScalingType:=-1;Rope.ExtFactor:=-1;Rope.AttnFactor:=-1;
 Rope.BetaFast:=-1;Rope.BetaSlow:=-1;
 GNThreads:=1;
 CtxInit(Mdl,Cx,NCtx,UBatch,Rope);
 If(Cx.Logits=Nil)or(Cx.KC[0]=Nil)Then Fatal('m'+#130+'moire insuffisante pour le contexte');
 EngNCtx:=NCtx;
 LogInf('contexte : '+IStr(NCtx)+' jetons, cache KV : '+HumanBytes(Cx.KVBytes)+#10);
 EngSamplerSetup;
 TplSrc:=Mdl.V.ChatTemplate;
 TplName:='chatml';
 If TplSrc<>'' Then Begin
  TplName:=ChatTemplateDetect(TplSrc);
  If TplName='' Then Begin
   LogWrn('mod'+#138+'le de conversation non reconnu : chatml'+#10);
   TplName:='chatml';
  End;
 End;
 EngTpl:=ShortOf(TplName);
 EngArch:=ShortOf(Mdl.Arch);
 EngParams:=ShortOf(HumanBytes(Mdl.NBytes));
 EngLoaded:=True;
 If Mdl.Name<>'' Then EngModel:=Copy(Mdl.Name,1,80)
  Else EngModel:=Copy(PathLastPart(Path),1,80);
 K:=Length(EngModel);
 While(K>0)and(EngModel[K]<' ')do Dec(K);
 EngModel[0]:=Chr(K);
 EngResetChat;
 SetInfo('Mod'+#138+'le pr'+#136+'t : '+EngModel+' ('+EngParams+', contexte '+IStr(NCtx)+')');
End;

{ decale le contexte s'il ne reste pas Need positions libres }
Procedure EnsureRoom(Need:LongInt);
Var
 NLeft,NDisc:LongInt;
Begin
 If Cx.NPast+Need<EngNCtx Then Exit;
 NLeft:=Cx.NPast-NKeep;
 NDisc:=NLeft div 2;
 If NDisc<Need Then NDisc:=Need;
 If NDisc>NLeft Then NDisc:=NLeft;
 LogInf('contexte plein : '+IStr(NDisc)+' jetons oubli'+#130+'s'+#10);
 CtxShift(Mdl,Cx,NKeep,NDisc);
End;

Procedure EvalTokens(Const T:TIntArray);
Var
 I,Chunk,Tot:LongInt;
Begin
 Tot:=Length(T);
 EngPTot:=Tot;EngPDone:=0;
 I:=0;
 While I<Tot do Begin
  Chunk:=Tot-I;
  If Chunk>UBatch Then Chunk:=UBatch;
  EnsureRoom(Chunk);
  Decode(Mdl,Cx,@T[I],Chunk,Cx.NPast);
  Inc(I,Chunk);
  EngProg:=Int64(I)*1000 div Tot;
  EngPDone:=I;
  EngNPast:=Cx.NPast;
 End;
End;

{ supprime le plus ancien echange (hors message systeme) }
Function DropOldest:Boolean;
Var
 I,F:LongInt;
Begin
 DropOldest:=False;
 F:=0;
 If(Length(ChatMsgs)>0)and(ChatMsgs[0].Role='system')Then F:=1;
 If Length(ChatMsgs)-F<=1 Then Exit;
 For I:=F to High(ChatMsgs)-1 do ChatMsgs[I]:=ChatMsgs[I+1];
 SetLength(ChatMsgs,Length(ChatMsgs)-1);
 DropOldest:=True;
End;

Procedure EngChat(Const UserText:AnsiString);
Var
 UserFmt,Full,Pc:AnsiString;
 Toks,Line:TIntArray;
 Id,N,T0,I:LongInt;
 One:Array[0..0]of LongInt;
 Stopped:Boolean;
Begin
 If not EngLoaded Then Fatal('aucun mod'+#138+'le n''est charg'+#130);
 EngBusy:=EB_PROMPT;
 EngProg:=0;
 EngTps10:=0;EngNOut:=0;
 If PrmChanged Then EngSamplerSetup;
 DateTimeAuto:=PrmDateTime;
 SetInfo('Lecture de la question...');
 EngAbortable:=True;
 AssistantSS:='';
 U8Pend:='';
 UserFmt:=ChatAddAndFormat('user',UserText);
 If NeedResync or(Cx.NPast=0)Then Begin
  { tout l'historique est (re)lu : apres Nouvelle conversation, Arreter,
    ou une reponse coupee }
  Repeat
   Full:=RenderChat(ChatMsgs,True);
   Toks:=TokenizeText(Full,Mdl.V.AddBOS,True);
   If Length(Toks)<EngNCtx-64 Then Break;
  Until not DropOldest;
  If Length(Toks)>=EngNCtx-16 Then Fatal('message trop long pour le contexte ('+
    IStr(Length(Toks))+' jetons sur '+IStr(EngNCtx)+')');
  CtxClear(Cx);
  SamplerReset(Smp);
  NKeep:=0;
  If Mdl.V.AddBOS Then NKeep:=1;
  If(Length(ChatMsgs)>0)and(ChatMsgs[0].Role='system')Then Begin
   SetLength(Line,0);
   Line:=TokenizeText(RenderChat(Copy(ChatMsgs,0,1),False),Mdl.V.AddBOS,True);
   NKeep:=Length(Line);
   If NKeep>EngNCtx div 2 Then NKeep:=EngNCtx div 2;
  End;
  NeedResync:=False;
 End
  Else Begin
   Toks:=Copy(PendTok,0,Length(PendTok));
   AppendInts(Toks,VocabTokenize(Mdl.V,UserFmt,False,True));
  End;
 SetLength(PendTok,0);
 For I:=0 to High(Toks)do SamplerAccept(Smp,Mdl.V,Toks[I],False);
 LogInf('question : '+IStr(Length(Toks))+' jetons'+#10);
 EvalTokens(Toks);
 { generation }
 EngBusy:=EB_GEN;
 SetInfo('R'+#130+'daction de la r'+#130+'ponse...');
 N:=0;
 Stopped:=True;
 T0:=MsCount;
 Repeat
  Id:=SamplerSample(Smp,Mdl.V,Cx.Logits);
  If Id<0 Then Break;
  SamplerAccept(Smp,Mdl.V,Id,True);
  If VocabIsEOG(Mdl.V,Id)Then Begin
   SetLength(PendTok,1);PendTok[0]:=Id;
   Stopped:=False;
   Break;
  End;
  Pc:=Piece(Id,False);
  AssistantSS:=AssistantSS+Pc;
  EmitUtf8(Pc);
  Inc(N);
  EngNOut:=N;
  If MsCount-T0>0 Then EngTps10:=Int64(N)*10000 div(MsCount-T0);
  EngMsTok:=(MsCount-T0)div N;
  If EngStop<>0 Then Break;
  If(PrmNPredict>0)and(N>=PrmNPredict)Then Break;
  EnsureRoom(1);
  One[0]:=Id;
  Decode(Mdl,Cx,@One[0],1,Cx.NPast);
  EngNPast:=Cx.NPast;
 Until False;
 EngAbortable:=False;
 If Stopped Then NeedResync:=True;
 ChatAddAndFormat('assistant',AssistantSS);
 EngNPast:=Cx.NPast;
 If EngStop<>0 Then SetInfo('R'+#130+'ponse interrompue.')
  Else If Stopped and(PrmNPredict>0)and(N>=PrmNPredict)Then
   SetInfo('R'+#130+'ponse coup'+#130+'e '+#133+' '+IStr(N)+' jetons (Options -> Param'+
     #138+'tres).')
  Else If EngTps10>=10 Then SetInfo(IStr(N)+' jetons, '+IStr(EngTps10 div 10)+','+
   IStr(EngTps10 mod 10)+' jetons/s')
  Else SetInfo(IStr(N)+' jetons, '+IStr(EngMsTok div 1000)+','+IStr((EngMsTok mod 1000)div 100)+
   ' s par jeton');
End;

{ liste des fichiers GGUF d'un depot }
Procedure EngList(Const Repo:AnsiString);
Var
 Body:AnsiString;
 Status,I:LongInt;
 Tree,E,Sz:PJ;
 Nm:AnsiString;
Begin
 EngBusy:=EB_LIST;
 HfCount:=0;
 SetInfo('Liste des fichiers de '+Repo+'...');
 If Pos('/',Repo)=0 Then Fatal('le d'+#130+'p'+#147+'t doit '+#136+
   'tre de la forme utilisateur/mod'+#138+'le');
 If not HttpGetString('https://huggingface.co/api/models/'+Repo+
   '/tree/main?recursive=true',PrmToken,Body,Status)Then
  Fatal('impossible de lister les fichiers de '+Repo+' (HTTP '+IStr(Status)+')');
 Tree:=JParse(Body);
 If(Tree=Nil)or(Tree^.Kind<>JK_ARR)Then Fatal('r'+#130+'ponse invalide de Hugging Face');
 For I:=0 to High(Tree^.Items)do Begin
  E:=JGet(Tree^.Items[I],'path');
  If(E=Nil)or(E^.Kind<>JK_STR)Then Continue;
  Nm:=E^.S;
  If not EndsWith(LoStr(Nm),'.gguf')or(Pos('mmproj',LoStr(Nm))>0)Then Continue;
  If HfCount>=HfMax Then Break;
  HfNames[HfCount]:=Copy(Nm,1,120);
  Sz:=JGet(Tree^.Items[I],'size');
  If(Sz<>Nil)and(Sz^.Kind=JK_INT)Then HfSizes[HfCount]:=Sz^.I
   Else If(Sz<>Nil)and(Sz^.Kind=JK_FLOAT)Then HfSizes[HfCount]:=Trunc(Sz^.F)
   Else HfSizes[HfCount]:=0;
  Inc(HfCount);
 End;
 If HfCount=0 Then Fatal('aucun fichier GGUF dans '+Repo);
 SetInfo(IStr(HfCount)+' fichier(s) GGUF dans '+Repo);
End;

Function LocalName(Const Dir,FName:AnsiString):AnsiString;
Var
 D:AnsiString;
Begin
 D:=Dir;
 While(Length(D)>3)and(D[Length(D)]='\')do Delete(D,Length(D),1);
 If(Length(D)>0)and(D[Length(D)]<>'\')Then D:=D+'\';
 LocalName:=D+SafeCacheName(PathLastPart(FName));
End;

{ telecharge un fichier (et les parties d'un modele fractionne) puis le charge }
Procedure EngDownload(Const Repo,FName,Dir:AnsiString);
Var
 Url,Local,Err,Cand:AnsiString;
 P,I,NParts:LongInt;
Begin
 EngBusy:=EB_DOWN;
 DlDone:=0;DlTotal:=0;
 MakeDirs(Dir);
 Local:=LocalName(Dir,FName);
 If not FileExistsP(Local)Then Begin
  Url:='https://huggingface.co/'+Repo+'/resolve/main/'+FName;
  SetInfo('T'+#130+'l'+#130+'chargement de '+PathLastPart(FName)+'...');
  LogInf('t'+#130+'l'+#130+'chargement de '+Url+' vers '+Local+#10);
  If not HttpDownload(Url,PrmToken,Local,Err)Then Fatal(Err);
  P:=Pos('-00001-of-',FName);
  If P>0 Then Begin
   NParts:=StrToIntDef(Copy(FName,P+10,5),1);
   For I:=2 to NParts do Begin
    Cand:=Copy(FName,1,P-1)+'-'+Copy('00000'+IStr(I),Length(IStr(I))+1,5)+
      Copy(FName,P+6,Length(FName));
    Url:='https://huggingface.co/'+Repo+'/resolve/main/'+Cand;
    SetInfo('T'+#130+'l'+#130+'chargement de '+PathLastPart(Cand)+'...');
    If not HttpDownload(Url,PrmToken,LocalName(Dir,Cand),Err)Then Fatal(Err);
   End;
  End;
  LogInf('t'+#130+'l'+#130+'chargement termin'+#130+' : '+Local+#10);
 End;
 EngPath:=ShortOf(Local);
 EngLoad(Local);
End;

Function EngThread(Arg:LongInt):LongInt;
Var
 C,Code:LongInt;
 X:PEngXc;
Begin
 EngThread:=0;
 { tables du moteur (demi-precision, octets -> Unicode) et jeton HF }
 EngBusy:=EB_LOAD;
 InitHalfTable;
 InitByteUnicode;
 PrmToken:=ShortOf(EnvValue('HF_TOKEN'));
 EngBusy:=EB_IDLE;
 Repeat
  If EngCmd=EC_NONE Then Begin
   DosSleep(30);
   Continue;
  End;
  C:=EngCmd;
  EngErr:='';
  FatalMsg:='';
  Code:=0;
  Try
   Case C of
    EC_LOAD:EngLoad(EngPath);
    EC_CHAT:EngChat(Cp850ToUtf8(@EngMsg[0],EngMsgLen));
    EC_RESET:Begin
     EngResetChat;
     SetInfo('Nouvelle conversation.');
    End;
    EC_LIST:EngList(EngRepo);
    EC_DOWNLOAD:EngDownload(EngRepo,EngFile,PrmDir);
    EC_UNLOAD:Begin
     EngFree;
     SetInfo('Mod'+#138+'le d'+#130+'charg'+#130+'.');
    End;
   End;
  Except
   X:=PEngXc(Pointer(ExceptObject));
   If X<>Nil Then Code:=X^.Code;
  End;
  EngAbortable:=False;
  NetClose;
  If Code<>0 Then Begin
   If(C=EC_CHAT)and EngLoaded Then Begin
    NeedResync:=True;
    If(Length(ChatMsgs)>0)and(ChatMsgs[High(ChatMsgs)].Role='user')Then
     ChatAddAndFormat('assistant',AssistantSS);
   End;
   If(C=EC_LOAD)or(C=EC_DOWNLOAD)Then Begin
    If not EngLoaded Then EngFree;
   End;
   If Code=2 Then SetInfo('Op'+#130+'ration interrompue.')
    Else Begin
     EngErr:=FatalMsg;
     If EngErr='' Then EngErr:='erreur inattendue';
     SetInfo('Erreur : '+EngErr);
    End;
  End;
  EngStop:=0;
  EngBusy:=EB_IDLE;
  EngCmd:=EC_NONE;
  Inc(EngDoneSeq);
 Until False;
End;

{ ------------------------------------------------------------------ }
{ Interface de Presentation Manager                                   }
{ ------------------------------------------------------------------ }

{ Tout ce qui suit s'execute dans le fil des fenetres : chaines courtes
  seulement (String = ShortString par $H-), aucune AnsiString. }

{$H-}

Const
 WM_CREATE=$0001; WM_SIZE=$0007; WM_SETFOCUS=$000F; WM_COMMAND=$0020;
 WM_PAINT=$0023; WM_TIMER=$0024; WM_CLOSE=$0029; WM_QUIT=$002A;
 WM_CONTROL=$0030; WM_VSCROLL=$0031; WM_INITMENU=$0033;
 WM_BUTTON1DOWN=$0071; WM_CHAR=$007A;
 FCF_TITLEBAR=1; FCF_SYSMENU=2; FCF_SIZEBORDER=8; FCF_MINBUTTON=$10;
 FCF_MAXBUTTON=$20; FCF_VERTSCROLL=$40; FCF_DLGBORDER=$200; FCF_TASKLIST=$800;
 FID_VERTSCROLL=$8006;
 HWND_DESKTOP=1; HWND_TOP=3;
 SWP_SIZE=1; SWP_MOVE=2; SWP_ZORDER=4; SWP_SHOW=8; SWP_ACTIVATE=$80;
 WS_VISIBLE=$80000000; WS_TABSTOP=$00020000;
 WC_BUTTON=$FFFF0003; WC_STATIC=$FFFF0005; WC_ENTRYFIELD=$FFFF0006;
 WC_LISTBOX=$FFFF0007;
 BS_PUSHBUTTON=0; BS_AUTOCHECKBOX=2; BS_DEFAULT=$0400;
 SS_TEXT=1; DT_VCENTER=$0400;
 ES_AUTOSCROLL=4; ES_MARGIN=8;
 EM_SETTEXTLIMIT=$0143; EM_SETSEL=$0142;
 BM_QUERYCHECK=$0124; BM_SETCHECK=$0125;
 LM_INSERTITEM=$0161; LM_SELECTITEM=$0164; LM_QUERYSELECTION=$0165;
 LM_DELETEALL=$016E;
 LN_SELECT=1; LN_ENTER=5;
 SBM_SETSCROLLBAR=$01A0; SBM_SETTHUMBSIZE=$01A6;
 SB_LINEUP=1; SB_LINEDOWN=2; SB_PAGEUP=3; SB_PAGEDOWN=4; SB_SLIDERTRACK=5;
 SB_SLIDERPOSITION=6;
 MM_SETITEMATTR=$0192;
 MIS_TEXT=1; MIS_SEPARATOR=4; MIS_SUBMENU=$10;
 MIA_CHECKED=$2000; MIA_DISABLED=$4000;
 MB_OK=0; MB_YESNO=4; MB_ICONQUESTION=$10; MB_WARNING=$20;
 MB_INFORMATION=$30; MB_ERROR=$40; MB_MOVEABLE=$4000;
 MBID_YES=6;
 KC_CHAR=1; KC_VIRTUALKEY=2; KC_SHIFT=8; KC_CTRL=$10; KC_ALT=$20; KC_KEYUP=$40;
 VK_BACKSPACE=$05; VK_TAB=$06; VK_NEWLINE=$08; VK_ESC=$0F;
 VK_PAGEUP=$11; VK_PAGEDOWN=$12; VK_END=$13; VK_HOME=$14;
 VK_LEFT=$15; VK_UP=$16; VK_RIGHT=$17; VK_DOWN=$18; VK_DELETE=$1B;
 VK_ENTER=$1E; VK_F1=$20;
 CLR_WHITE=-2; CLR_BLACK=-1; CLR_BLUE=1; CLR_RED=2; CLR_GREEN=4;
 CLR_DARKGRAY=8; CLR_DARKBLUE=9; CLR_DARKRED=10; CLR_DARKGREEN=12;
 CLR_DARKCYAN=13; CLR_PALEGRAY=15;
 { menus }
 idFileM=100; idNewChat=101; idSaveChat=102; idExit=103;
 idEditM=110; idCopyLast=111; idCopyAll=112; idPasteMsg=113; idClearMsg=114;
 idModelM=120; idOpenModel=121; idDownload=122; idUnload=123; idModelInfo=124;
 idOptM=130; idParams=131; idSysPrompt=132; idDateTime=133; idLog=134;
 idHelpM=140; idHelpUse=141; idAbout=142;
 idSend=201; idStop=202;
 { boites de dialogue }
 ID_OK=1; ID_CANCEL=2; ID_EF=20; ID_LIST=21; ID_CHK=22; ID_LIST2=23;
 ID_LISTF=24; ID_DEF=25; ID_EF2=26;
 ID_E0=30;
 ChW=8; ChH=16;
 TrCap=262144;
 MsgMax=512;
 LineMax=12000;
 InMax=4000;
 R_USER=0; R_AGENT=1; R_SYS=2;
 { mise en page de la zone client }
 InfoH=22; StatH=22; InRows=4;

Type
 TMsgRec=Record
  Role:Byte;
  Start,Len:LongInt;
 End;
 TLineRec=Record
  Ofs,Len:LongInt;
  Msg:Word;
  Kind:Byte;          { 0 en-tete, 1 texte, 2 ligne vide }
  Bold,Code,Head:Boolean;
 End;
 PTrBuf=^TTrBuf;
 TTrBuf=Array[0..TrCap-1]of Char;

Function WinInitialize(Fl:LongInt):LongInt;External 'PMWIN';
Function WinCreateMsgQueue(Hab,N:LongInt):LongInt;External 'PMWIN';
Function WinGetMsg(Hab,P,HF,First,Last:LongInt):LongInt;External 'PMWIN';
Function WinDispatchMsg(Hab,P:LongInt):LongInt;External 'PMWIN';
Function WinRegisterClass(Hab,PName,Proc,Style,Cb:LongInt):LongInt;External 'PMWIN';
Function WinCreateStdWindow(HPar,Style,PFl,PCls,PTitle,CStyle,Hmod,Id,PClient:LongInt):LongInt;External 'PMWIN';
Function WinCreateWindow(HPar,PCls,PName,Style,X,Y,Cx,Cy,HOwn,HBehind,Id,PCtl,PPres:LongInt):LongInt;External 'PMWIN';
Function WinDestroyWindow(H:LongInt):LongInt;External 'PMWIN';
Function WinDefWindowProc(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinBeginPaint(H,Hps,P:LongInt):LongInt;External 'PMWIN';
Function WinEndPaint(Hps:LongInt):LongInt;External 'PMWIN';
Function WinFillRect(Hps,P,C:LongInt):LongInt;External 'PMWIN';
Function WinDrawText(Hps,Cch,P,PR,Fg,Bg,Fl:LongInt):LongInt;External 'PMWIN';
Function WinInvalidateRect(H,P,Inc:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowRect(H,P:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowPos(H,HB,X,Y,Cx,Cy,Fl:LongInt):LongInt;External 'PMWIN';
Function WinSetWindowText(H,P:LongInt):LongInt;External 'PMWIN';
Function WinQueryWindowText(H,Cch,P:LongInt):LongInt;External 'PMWIN';
Function WinMessageBox(HPar,HOwn,PText,PCap,Id,Fl:LongInt):LongInt;External 'PMWIN';
Function WinSendMsg(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinPostMsg(H,Msg,Mp1,Mp2:LongInt):LongInt;External 'PMWIN';
Function WinOpenClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinEmptyClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinSetClipbrdData(Hab,Data,Fmt,Info:LongInt):LongInt;External 'PMWIN';
Function WinQueryClipbrdData(Hab,Fmt:LongInt):LongInt;External 'PMWIN';
Function WinCloseClipbrd(Hab:LongInt):LongInt;External 'PMWIN';
Function WinCreateMenu(HPar,P:LongInt):LongInt;External 'PMWIN';
Function WinQuerySysValue(HD,Ix:LongInt):LongInt;External 'PMWIN';
Function WinSetFocus(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinSetActiveWindow(HD,H:LongInt):LongInt;External 'PMWIN';
Function WinEnableWindow(H,En:LongInt):LongInt;External 'PMWIN';
Function WinWindowFromID(H,Id:LongInt):LongInt;External 'PMWIN';
Function WinCalcFrameRect(H,P,FClient:LongInt):LongInt;External 'PMWIN';
Function WinSetPresParam(H,Id,Cb,P:LongInt):LongInt;External 'PMWIN';
Function WinStartTimer(Hab,H,Id,Dt:LongInt):LongInt;External 'PMWIN';
Function WinAlarm(HD,Typ:LongInt):LongInt;External 'PMWIN';
Function GpiCharStringAt(Hps,PPt,N,P:LongInt):LongInt;External 'PMGPI';
Function GpiSetColor(Hps,C:LongInt):LongInt;External 'PMGPI';
Function DosOpen(PName,PHf,PAct,Cb,Attr,Fl,Mode,PEa:LongInt):LongInt;External 'DOSCALLS';
Function DosRead(H,B,Cb,PA:LongInt):LongInt;External 'DOSCALLS';
Function DosWrite(H,B,Cb,PA:LongInt):LongInt;External 'DOSCALLS';
Function DosClose(H:LongInt):LongInt;External 'DOSCALLS';
Function DosFindFirst(PSpec,PHDir,Attr,PBuf,CbBuf,PCount,Level:LongInt):LongInt;External 'DOSCALLS';
Function DosFindNext(HDir,PBuf,CbBuf,PCount:LongInt):LongInt;External 'DOSCALLS';
Function DosFindClose(HDir:LongInt):LongInt;External 'DOSCALLS';

Var
 Hab,Hmq,Frame,Client,MenuHw,Dummy,BtnSend,BtnStop:LongInt;
 NameZ,NameZ2,TxtBuf:Array[0..511]of Byte;
 BigZ:Array[0..2047]of Byte;
 MenuT:Array[0..4095]of Byte;
 MenuLen:LongInt;
 Qmsg:Array[0..7]of LongInt;
 CliW,CliH:LongInt;
 { conversation affichee }
 Tr:PTrBuf;
 TrLen:LongInt;
 Msgs:Array[0..MsgMax-1]of TMsgRec;
 MsgCount:LongInt;
 Lines:Array[0..LineMax-1]of TLineRec;
 NLines,TopLn:LongInt;
 Follow:Boolean;
 GenMsg:LongInt;
 LastCols:LongInt;
 { ligne de saisie }
 InBuf:Array[0..InMax+15]of Char;
 InLen,InCur:LongInt;
 LastIn:Array[0..InMax+15]of Char;
 LastInLen:LongInt;
 { etat }
 LastSeq,LastBusy,Blink:LongInt;
 ShownInfo:String;
 ShownProg:LongInt;
 ShownNPast:LongInt;
 ShownLoaded:Boolean;
 ShownNOut,ShownPDone:LongInt;
 ShownDl:Int64;
 WasCmd:LongInt;
 ModelPath:String;
 { boites de dialogue }
 DlgEnd:LongInt;
 DlgFr,DlgCl,DlgEf,DlgLb,DlgDl,DlgCk,DlgLb2,DlgEf2:LongInt;
 DlgE:Array[0..9]of LongInt;
 InDownload:Boolean;
 FdDir,FdMask,FdRes:String;
 FdN:LongInt;
 FdItem:Array[0..399]of String[64];
 FindBuf:Array[0..4095]of Byte;
 IoBuf:Array[0..4095]of Byte;

{ ---------------------------------------------------------- utilitaires }

Procedure PutZ(A:LongInt;Const S:String);
Var
 K:LongInt;
Begin
 For K:=1 to Length(S)do PByte(A+K-1)^:=Ord(S[K]);
 PByte(A+Length(S))^:=0;
End;

Function GetZ(A:LongInt):String;
Var
 S:String;
Begin
 S:='';
 If A<>0 Then
  While(PByte(A)^<>0)and(Length(S)<250)do Begin
   S:=S+Chr(PByte(A)^);
   Inc(A);
  End;
 GetZ:=S;
End;

Function Z(Const S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ),S);
 Z:=LongInt(@NameZ);
End;

Function Z2(Const S:String):LongInt;
Begin
 PutZ(LongInt(@NameZ2),S);
 Z2:=LongInt(@NameZ2);
End;

Function Lo16(V:LongInt):LongInt;
Begin
 Lo16:=V and $FFFF;
End;

Function Hi16(V:LongInt):LongInt;
Begin
 Hi16:=(V shr 16)and $FFFF;
End;

Function S16(V:LongInt):LongInt;
Begin
 V:=V and $FFFF;
 If V>=$8000 Then V:=V-$10000;
 S16:=V;
End;

Function MinL(A,B:LongInt):LongInt;
Begin
 If A<B Then MinL:=A Else MinL:=B;
End;

Function MaxL(A,B:LongInt):LongInt;
Begin
 If A>B Then MaxL:=A Else MaxL:=B;
End;

Function SInt(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 SInt:=S;
End;

Function UpS(S:String):String;
Var
 K:LongInt;
Begin
 For K:=1 to Length(S)do S[K]:=UpCase(S[K]);
 UpS:=S;
End;

Function Trim(S:String):String;
Begin
 While(S<>'')and(S[1]=' ')do Delete(S,1,1);
 While(S<>'')and(S[Length(S)]=' ')do Delete(S,Length(S),1);
 Trim:=S;
End;

{ taille en octets -> "12,3 Mo" }
Function SizeTxt(N:Int64):String;
Var
 M:Int64;
Begin
 If N<1024 Then SizeTxt:=SInt(N)+' octets'
 Else If N<1048576 Then SizeTxt:=SInt(N div 1024)+' Ko'
 Else Begin
  M:=N*10 div 1048576;
  SizeTxt:=SInt(M div 10)+','+SInt(M mod 10)+' Mo';
 End;
End;

{ valeur x100 -> "0,80" }
Function Dec2(V:LongInt):String;
Var
 S:String;
Begin
 S:=SInt(Abs(V)mod 100);
 If Length(S)<2 Then S:='0'+S;
 S:=SInt(Abs(V)div 100)+','+S;
 If V<0 Then S:='-'+S;
 Dec2:=S;
End;

{ "0,8" ou "0.80" -> 80 ; Def si invalide }
Function ParseDec2(S:String;Def:LongInt):LongInt;
Var
 I,Ip,Fp,Nf:LongInt;
 Neg,Seen,Ok:Boolean;
Begin
 S:=Trim(S);
 ParseDec2:=Def;
 If S='' Then Exit;
 Neg:=False;
 If S[1]='-' Then Begin Neg:=True;Delete(S,1,1);End;
 Ip:=0;Fp:=0;Nf:=0;Seen:=False;Ok:=False;
 For I:=1 to Length(S)do Begin
  If(S[I]='.')or(S[I]=',')Then Begin
   If Seen Then Exit;
   Seen:=True;
  End
   Else If S[I]in['0'..'9']Then Begin
    Ok:=True;
    If not Seen Then Begin
     If Ip>100000 Then Exit;
     Ip:=Ip*10+Ord(S[I])-48;
    End
     Else If Nf<2 Then Begin Fp:=Fp*10+Ord(S[I])-48;Inc(Nf);End;
   End
   Else Exit;
 End;
 If not Ok Then Exit;
 If Nf=1 Then Fp:=Fp*10;
 Ip:=Ip*100+Fp;
 If Neg Then Ip:=-Ip;
 ParseDec2:=Ip;
End;

Function UiInt(S:String;Def:LongInt):LongInt;
Var
 V,C:LongInt;
Begin
 Val(Trim(S),V,C);
 If C<>0 Then UiInt:=Def Else UiInt:=V;
End;

Function BaseName(S:String):String;
Var
 K:LongInt;
Begin
 K:=Length(S);
 While(K>0)and(S[K]<>'\')and(S[K]<>':')do Dec(K);
 BaseName:=Copy(S,K+1,255);
End;

Function DirOf(S:String):String;
Var
 K:LongInt;
Begin
 K:=Length(S);
 While(K>0)and(S[K]<>'\')do Dec(K);
 DirOf:=Copy(S,1,K);
End;

Const
 AppTitle='Agent conversationnel';

Function MsgBox(T:String;Fl:LongInt):LongInt;
Var
 I:LongInt;
Begin
 For I:=1 to Length(T)do If T[I]='|' Then T[I]:=Chr(10);
 MsgBox:=WinMessageBox(HWND_DESKTOP,Frame,Z(T),Z2(AppTitle),0,Fl or MB_MOVEABLE);
End;

{ boite de message de plus de 255 caracteres : morceaux mis bout a bout }
Var
 BigLen:LongInt;

Procedure BigAdd(Const S:String);
Var
 I:LongInt;
Begin
 For I:=1 to Length(S)do
  If BigLen<High(BigZ)-1 Then Begin
   If S[I]='|' Then BigZ[BigLen]:=10 Else BigZ[BigLen]:=Ord(S[I]);
   Inc(BigLen);
  End;
 BigZ[BigLen]:=0;
End;

Procedure BigShow(Const Title:String;Fl:LongInt);
Begin
 WinMessageBox(HWND_DESKTOP,Frame,LongInt(@BigZ),Z2(Title),0,Fl or MB_MOVEABLE);
 BigLen:=0;
End;

{ ------------------------------------------------- reglages (AGENTIA.INI) }

Const
 IniName='C:\AGENTIA.INI';

Procedure IniWrite;
Var
 H,Act,W:LongInt;
 S:String;

 Procedure Ln(Const T:String);
 Begin
  S:=T+#13#10;
  DosWrite(H,LongInt(@S[1]),Length(S),LongInt(@W));
 End;

Begin
 H:=0;Act:=0;
 If DosOpen(Z(IniName),LongInt(@H),LongInt(@Act),0,0,$12,$0011,0)<>0 Then Exit;
 Ln('[AGENTIA]');
 Ln('Modele='+ModelPath);
 Ln('Dossier='+PrmDir);
 Ln('Temperature='+SInt(PrmTemp));
 Ln('TopK='+SInt(PrmTopK));
 Ln('TopP='+SInt(PrmTopP));
 Ln('MinP='+SInt(PrmMinP));
 Ln('Repetition='+SInt(PrmRepeat));
 Ln('Jetons='+SInt(PrmNPredict));
 Ln('Contexte='+SInt(PrmNCtx));
 Ln('Graine='+SInt(PrmSeed));
 Ln('DateHeure='+SInt(Ord(PrmDateTime)));
 Ln('Systeme='+PrmSys);
 DosClose(H);
End;

Procedure IniRead;
Var
 H,Act,N,I,K:LongInt;
 S,Key,V:String;

 Procedure Apply;
 Begin
  K:=Pos('=',S);
  If K=0 Then Exit;
  Key:=UpS(Copy(S,1,K-1));
  V:=Copy(S,K+1,255);
  If Key='MODELE' Then ModelPath:=V
  Else If Key='DOSSIER' Then Begin If V<>'' Then PrmDir:=V;End
  Else If Key='TEMPERATURE' Then PrmTemp:=UiInt(V,PrmTemp)
  Else If Key='TOPK' Then PrmTopK:=UiInt(V,PrmTopK)
  Else If Key='TOPP' Then PrmTopP:=UiInt(V,PrmTopP)
  Else If Key='MINP' Then PrmMinP:=UiInt(V,PrmMinP)
  Else If Key='REPETITION' Then PrmRepeat:=UiInt(V,PrmRepeat)
  Else If Key='JETONS' Then PrmNPredict:=UiInt(V,PrmNPredict)
  Else If Key='CONTEXTE' Then PrmNCtx:=UiInt(V,PrmNCtx)
  Else If Key='GRAINE' Then PrmSeed:=UiInt(V,PrmSeed)
  Else If Key='DATEHEURE' Then PrmDateTime:=V<>'0'
  Else If Key='SYSTEME' Then PrmSys:=V;
 End;

Begin
 H:=0;Act:=0;
 If DosOpen(Z(IniName),LongInt(@H),LongInt(@Act),0,0,1,$0040,0)<>0 Then Exit;
 N:=0;
 DosRead(H,LongInt(@IoBuf),SizeOf(IoBuf),LongInt(@N));
 DosClose(H);
 S:='';
 For I:=0 to N-1 do Begin
  If IoBuf[I]=10 Then Begin Apply;S:='';End
   Else If(IoBuf[I]<>13)and(Length(S)<255)Then S:=S+Chr(IoBuf[I]);
 End;
 Apply;
End;

Procedure ParamsDefault;
Begin
 PrmTemp:=80;PrmTopK:=40;PrmTopP:=95;PrmMinP:=5;PrmRepeat:=100;
 PrmNPredict:=512;PrmNCtx:=2048;PrmSeed:=-1;
End;

{ ------------------------------------------------- conversation affichee }

Function TrCols:LongInt;
Begin
 TrCols:=MaxL(16,(CliW-8-16-8)div ChW);
End;

Function InTop:LongInt;
Begin
 InTop:=StatH+8+InRows*ChH+8;
End;

{ zone de la conversation : de TrBot (bas) a TrTopY (haut) }
Function TrBot:LongInt;
Begin
 TrBot:=InTop+6;
End;

Function TrTopY:LongInt;
Begin
 TrTopY:=CliH-InfoH-2;
End;

Function Rows:LongInt;
Begin
 Rows:=MaxL(1,(TrTopY-TrBot-4)div ChH);
End;

Procedure AddLine(Ofs,Len,M,Kind:LongInt;Bold,Code,Head:Boolean);
Begin
 If NLines>=LineMax Then Exit;
 Lines[NLines].Ofs:=Ofs;Lines[NLines].Len:=Len;Lines[NLines].Msg:=M;
 Lines[NLines].Kind:=Kind;Lines[NLines].Bold:=Bold;Lines[NLines].Code:=Code;
 Lines[NLines].Head:=Head;
 Inc(NLines);
End;

{ decoupe le message M en lignes de Cols caracteres visibles au plus
  (les marques ** et ` ne comptent pas) }
Procedure LayoutMsg(M:LongInt);
Var
 P,E,LS,Vis,LastSp,LastSpVis,I,Cols:LongInt;
 Bold,Code,B0,C0,Head:Boolean;
 C:Char;
Begin
 Cols:=TrCols;
 AddLine(0,0,M,0,False,False,False);
 P:=Msgs[M].Start;
 E:=P+Msgs[M].Len;
 Bold:=False;Code:=False;
 If Msgs[M].Len=0 Then AddLine(P,0,M,1,False,False,False);
 While P<E do Begin
  LS:=P;Vis:=0;LastSp:=-1;LastSpVis:=0;
  B0:=Bold;C0:=Code;
  Head:=Tr^[P]='#';
  I:=P;
  While(I<E)and(Tr^[I]<>#10)do Begin
   C:=Tr^[I];
   If(C='*')and(I+1<E)and(Tr^[I+1]='*')Then Begin
    Bold:=not Bold;Inc(I,2);Continue;
   End;
   If C='`' Then Begin Code:=not Code;Inc(I);Continue;End;
   If Vis>=Cols Then Break;
   If C=' ' Then Begin LastSp:=I;LastSpVis:=Vis;End;
   Inc(Vis);Inc(I);
  End;
  If(I<E)and(Tr^[I]<>#10)and(LastSp>LS)and(LastSpVis>Cols div 3)Then Begin
   { coupure au dernier espace : on recalcule l'etat gras/code }
   I:=LastSp;
   Bold:=B0;Code:=C0;
   P:=LS;
   While P<I do Begin
    If(Tr^[P]='*')and(P+1<I)and(Tr^[P+1]='*')Then Begin Bold:=not Bold;Inc(P,2);End
     Else Begin If Tr^[P]='`' Then Code:=not Code;Inc(P);End;
   End;
   AddLine(LS,I-LS,M,1,B0,C0,Head);
   P:=I+1;
  End
   Else Begin
    AddLine(LS,I-LS,M,1,B0,C0,Head);
    P:=I;
    If(P<E)and(Tr^[P]=#10)Then Begin
     Inc(P);
     Bold:=False;Code:=False;
     If P=E Then AddLine(P,0,M,1,False,False,False);
    End;
   End;
 End;
 AddLine(0,0,M,2,False,False,False);
End;

Procedure Relayout;
Var
 M:LongInt;
Begin
 NLines:=0;
 For M:=0 to MsgCount-1 do LayoutMsg(M);
 LastCols:=TrCols;
End;

{ refait seulement la mise en page du dernier message }
Procedure RelayoutLast;
Var
 K:LongInt;
Begin
 If MsgCount=0 Then Exit;
 K:=NLines;
 While(K>0)and(Lines[K-1].Msg=MsgCount-1)do Dec(K);
 NLines:=K;
 LayoutMsg(MsgCount-1);
End;

Procedure UpdateBars;
Var
 H:LongInt;
Begin
 H:=WinWindowFromID(Frame,FID_VERTSCROLL);
 If H<>0 Then Begin
  WinSendMsg(H,SBM_SETTHUMBSIZE,Rows or(MaxL(NLines,1)shl 16),0);
  WinSendMsg(H,SBM_SETSCROLLBAR,TopLn,MaxL(0,NLines-Rows)shl 16);
  WinEnableWindow(H,Ord(NLines>Rows));
 End;
End;

Procedure ClampTop;
Begin
 If TopLn>NLines-Rows Then TopLn:=NLines-Rows;
 If TopLn<0 Then TopLn:=0;
End;

Procedure InvTr;
Var
 Rc:Array[0..3]of LongInt;
Begin
 Rc[0]:=0;Rc[1]:=TrBot;Rc[2]:=CliW;Rc[3]:=CliH;
 WinInvalidateRect(Client,LongInt(@Rc),0);
End;

{ invalide la conversation de la ligne L jusqu'en bas }
Procedure InvFrom(L:LongInt);
Var
 Rc:Array[0..3]of LongInt;
Begin
 If L<TopLn Then L:=TopLn;
 Rc[0]:=4;Rc[1]:=TrBot;Rc[2]:=CliW-4;
 Rc[3]:=TrTopY-2-(L-TopLn)*ChH;
 If Rc[3]<=Rc[1]Then Exit;
 WinInvalidateRect(Client,LongInt(@Rc),0);
End;

{ premiere ligne du message M }
Function MsgLine(M:LongInt):LongInt;
Var
 K:LongInt;
Begin
 K:=NLines;
 While(K>0)and(Lines[K-1].Msg>=M)do Dec(K);
 MsgLine:=K;
End;

Procedure ScrollEnd;
Begin
 TopLn:=NLines-Rows;
 ClampTop;
 Follow:=True;
End;

{ supprime le plus ancien message (place pour les nouveaux) }
Procedure DropFirstMsg;
Var
 N,I:LongInt;
Begin
 If MsgCount<=1 Then Exit;
 N:=Msgs[1].Start;
 Move(Tr^[N],Tr^[0],TrLen-N);
 Dec(TrLen,N);
 For I:=1 to MsgCount-1 do Begin
  Msgs[I-1]:=Msgs[I];
  Dec(Msgs[I-1].Start,N);
 End;
 Dec(MsgCount);
 If GenMsg>=0 Then Dec(GenMsg);
 Relayout;
End;

Procedure NewMsg(Role:LongInt);
Begin
 While(MsgCount>=MsgMax)or(NLines>LineMax-400)do Begin
  If MsgCount<=1 Then Break;
  DropFirstMsg;
 End;
 Msgs[MsgCount].Role:=Role;
 Msgs[MsgCount].Start:=TrLen;
 Msgs[MsgCount].Len:=0;
 Inc(MsgCount);
End;

{ ajoute des caracteres au dernier message }
Procedure AppendLast(P:PChar;N:LongInt);
Var
 I:LongInt;
Begin
 If MsgCount=0 Then Exit;
 While(TrLen+N>TrCap-16)and(MsgCount>1)do DropFirstMsg;
 If TrLen+N>TrCap-16 Then N:=TrCap-16-TrLen;
 For I:=0 to N-1 do Begin
  If P[I]=#9 Then Tr^[TrLen]:=' ' Else Tr^[TrLen]:=P[I];
  Inc(TrLen);
 End;
 Inc(Msgs[MsgCount-1].Len,N);
End;

Procedure AppendStr(Const S:String);
Begin
 If S<>'' Then AppendLast(@S[1],Length(S));
End;

Procedure AddMsg(Role:LongInt;Const S:String);
Begin
 NewMsg(Role);
 AppendStr(S);
 RelayoutLast;
 ScrollEnd;
 UpdateBars;
 InvTr;
End;

Procedure ClearTranscript;
Begin
 TrLen:=0;MsgCount:=0;NLines:=0;TopLn:=0;GenMsg:=-1;
End;

{ ------------------------------------------------------------- dessin }

Procedure Box(Hps,X0,Y0,X1,Y1,C:LongInt);
Var
 Rc:Array[0..3]of LongInt;
Begin
 If(X1<=X0)or(Y1<=Y0)Then Exit;
 Rc[0]:=X0;Rc[1]:=Y0;Rc[2]:=X1;Rc[3]:=Y1;
 WinFillRect(Hps,LongInt(@Rc),C);
End;

{ cadre en creux (gris fonce en haut a gauche, blanc en bas a droite) }
Procedure Sunken(Hps,X0,Y0,X1,Y1:LongInt);
Begin
 Box(Hps,X0-1,Y1,X1+1,Y1+1,CLR_DARKGRAY);
 Box(Hps,X0-1,Y0-1,X0,Y1+1,CLR_DARKGRAY);
 Box(Hps,X0-1,Y0-1,X1+1,Y0,CLR_WHITE);
 Box(Hps,X1,Y0-1,X1+1,Y1+1,CLR_WHITE);
End;

Procedure TextXY(Hps,X,Y:LongInt;Const S:String;Fg,Bg:LongInt);
Var
 Rc:Array[0..3]of LongInt;
Begin
 If S='' Then Exit;
 PutZ(LongInt(@TxtBuf),S);
 Rc[0]:=X;Rc[1]:=Y;Rc[2]:=X+Length(S)*ChW;Rc[3]:=Y+ChH;
 WinDrawText(Hps,Length(S),LongInt(@TxtBuf),LongInt(@Rc),Fg,Bg,0);
End;

{ gras : le texte est repasse un point plus a droite, sans fond (GPI) }
Procedure TextStyled(Hps,X,Y:LongInt;Const S:String;Fg,Bg:LongInt;Bold:Boolean);
Var
 Pt:Array[0..1]of LongInt;
Begin
 TextXY(Hps,X,Y,S,Fg,Bg);
 If Bold and(S<>'')Then Begin
  PutZ(LongInt(@TxtBuf),S);
  GpiSetColor(Hps,Fg);
  Pt[0]:=X+1;Pt[1]:=Y+4;
  GpiCharStringAt(Hps,LongInt(@Pt),Length(S),LongInt(@TxtBuf));
 End;
End;

Function RoleName(R:LongInt):String;
Begin
 Case R of
  R_USER:RoleName:='Vous';
  R_AGENT:RoleName:='Agent';
 Else RoleName:='Syst'+#138+'me';
 End;
End;

Function RoleColor(R:LongInt):LongInt;
Begin
 Case R of
  R_USER:RoleColor:=CLR_DARKBLUE;
  R_AGENT:RoleColor:=CLR_DARKGREEN;
 Else RoleColor:=CLR_DARKRED;
 End;
End;

Procedure PaintLine(Hps,L,Y:LongInt);
Var
 P,E,X,Fg:LongInt;
 Bold,Code,Bd:Boolean;
 S:String;
 C:Char;

 Procedure Flush;
 Begin
  If S='' Then Exit;
  If Code Then Fg:=CLR_DARKCYAN Else Fg:=CLR_BLACK;
  Bd:=Bold or Lines[L].Head;
  TextStyled(Hps,X,Y,S,Fg,CLR_WHITE,Bd);
  Inc(X,Length(S)*ChW);
  S:='';
 End;

Begin
 Case Lines[L].Kind of
  0:Begin
   S:=RoleName(Msgs[Lines[L].Msg].Role);
   TextStyled(Hps,10,Y,S,RoleColor(Msgs[Lines[L].Msg].Role),CLR_WHITE,True);
   If(Lines[L].Msg=GenMsg)and(EngBusy=EB_PROMPT)Then
    TextXY(Hps,10+(Length(S)+2)*ChW,Y,'(lecture de la question : '+SInt(EngPDone)+' sur '+
      SInt(EngPTot)+' jetons)',CLR_DARKGRAY,CLR_WHITE)
   Else If(Lines[L].Msg=GenMsg)and(EngBusy=EB_GEN)Then
    TextXY(Hps,10+(Length(S)+2)*ChW,Y,'(r'+#130+'daction...)',CLR_DARKGRAY,CLR_WHITE);
  End;
  1:Begin
   X:=26;
   Bold:=Lines[L].Bold;Code:=Lines[L].Code;
   P:=Lines[L].Ofs;E:=P+Lines[L].Len;
   S:='';
   If Lines[L].Head Then
    While(P<E)and((Tr^[P]='#')or(Tr^[P]=' '))do Inc(P);
   While P<E do Begin
    C:=Tr^[P];
    If(C='*')and(P+1<E)and(Tr^[P+1]='*')Then Begin
     Flush;Bold:=not Bold;Inc(P,2);Continue;
    End;
    If C='`' Then Begin Flush;Code:=not Code;Inc(P);Continue;End;
    If C<' ' Then C:=' ';
    S:=S+C;
    If Length(S)>=200 Then Flush;
    Inc(P);
   End;
   Flush;
   { curseur clignotant au bout de la reponse en cours }
   If(Lines[L].Msg=GenMsg)and((L=NLines-2)or(L=NLines-1))and(Lines[L].Kind=1)and
     (EngBusy=EB_GEN)Then
    Box(Hps,X+1,Y+2,X+ChW-1,Y+4,CLR_BLACK);
  End;
  2:If Lines[L].Msg<MsgCount-1 Then Box(Hps,10,Y+ChH div 2,CliW-10,Y+ChH div 2+1,CLR_PALEGRAY);
 End;
End;

Procedure DrawInput(Hps:LongInt);
Var
 X0,Y0,X1,Y1,Cols,R,P,LS,K,CurR,CurC,First,NR:LongInt;
 RowS:Array[0..255]of LongInt;
 RowE:Array[0..255]of LongInt;
 S:String;
Begin
 X0:=10;Y0:=StatH+8;X1:=CliW-112;Y1:=Y0+InRows*ChH+4;
 Box(Hps,X0,Y0,X1,Y1,CLR_WHITE);
 Sunken(Hps,X0,Y0,X1,Y1);
 Cols:=MaxL(8,(X1-X0-8)div ChW);
 { lignes de la saisie }
 NR:=0;P:=0;LS:=0;
 RowS[0]:=0;
 While True do Begin
  If(P>=InLen)or(InBuf[P]=#10)or(P-LS>=Cols)Then Begin
   RowE[NR]:=P;
   If NR<255 Then Inc(NR);
   If P>=InLen Then Break;
   If InBuf[P]=#10 Then Inc(P);
   LS:=P;
   RowS[NR]:=P;
   If NR>=255 Then Break;
   Continue;
  End;
  Inc(P);
 End;
 CurR:=0;CurC:=0;
 For R:=0 to NR-1 do
  If(InCur>=RowS[R])and(InCur<=RowE[R])Then Begin CurR:=R;CurC:=InCur-RowS[R];End;
 First:=0;
 If CurR>=InRows Then First:=CurR-InRows+1;
 If InLen=0 Then Begin
  TextXY(Hps,X0+4,Y1-2-ChH,Copy('Votre message (Entr'+#130+'e : envoyer, Maj+Entr'+#130+'e : ligne)',1,Cols),CLR_DARKGRAY,CLR_WHITE);
 End;
 For R:=First to MinL(NR-1,First+InRows-1)do Begin
  S:='';
  For K:=RowS[R] to RowE[R]-1 do
   If Length(S)<250 Then S:=S+InBuf[K];
  TextXY(Hps,X0+4,Y1-2-(R-First+1)*ChH,S,CLR_BLACK,CLR_WHITE);
 End;
 { curseur }
 K:=X0+4+CurC*ChW;
 Box(Hps,K,Y1-2-(CurR-First+1)*ChH+1,K+2,Y1-2-(CurR-First)*ChH-1,CLR_BLACK);
End;

Function BusyText:String;
Begin
 Case EngBusy of
  EB_LOAD:BusyText:='Chargement du mod'+#138+'le';
  EB_PROMPT:BusyText:='Lecture de la question';
  EB_GEN:BusyText:='R'+#130+'daction';
  EB_LIST:BusyText:='Hugging Face';
  EB_DOWN:BusyText:='T'+#130+'l'+#130+'chargement';
 Else BusyText:='';
 End;
End;

Function ProgValue:LongInt;
Begin
 ProgValue:=-1;
 Case EngBusy of
  EB_LOAD,EB_PROMPT:ProgValue:=EngProg;
  EB_DOWN:If DlTotal>0 Then ProgValue:=DlDone*1000 div DlTotal;
 End;
End;

Procedure DrawStatus(Hps:LongInt);
Var
 S:String;
 W,X,Pv:LongInt;
Begin
 Box(Hps,0,0,CliW,StatH,CLR_PALEGRAY);
 Box(Hps,0,StatH-1,CliW,StatH,CLR_WHITE);
 Sunken(Hps,4,3,CliW-190,StatH-4);
 S:=EngInfo;
 If(EngBusy=EB_GEN)and(EngNOut>0)Then
  If EngTps10>=10 Then
   S:='R'+#130+'daction : '+SInt(EngNOut)+' jetons, '+SInt(EngTps10 div 10)+','+
     SInt(EngTps10 mod 10)+' jetons/s'
  Else S:='R'+#130+'daction : '+SInt(EngNOut)+' jetons, '+SInt(EngMsTok div 1000)+','+
     SInt((EngMsTok mod 1000)div 100)+' s par jeton';
 If(EngBusy=EB_DOWN)and((DlDone>0)or(DlTotal>0))Then Begin
  S:='T'+#130+'l'+#130+'chargement : '+SizeTxt(DlDone);
  If DlTotal>0 Then S:=S+' sur '+SizeTxt(DlTotal);
 End;
 W:=(CliW-190-12)div ChW;
 If Length(S)>W Then S:=Copy(S,1,MaxL(0,W-3))+'...';
 TextXY(Hps,8,3,S,CLR_BLACK,CLR_PALEGRAY);
 { progression ou occupation du contexte }
 X:=CliW-182;
 Sunken(Hps,X,3,CliW-6,StatH-4);
 Pv:=ProgValue;
 If Pv>=0 Then Begin
  If Pv>1000 Then Pv:=1000;
  Box(Hps,X,3,X+(CliW-6-X)*Pv div 1000,StatH-4,CLR_DARKBLUE);
  S:=SInt(Pv div 10)+' %';
  If Pv>=500 Then TextXY(Hps,X+(CliW-6-X-Length(S)*ChW)div 2,3,S,CLR_WHITE,CLR_DARKBLUE)
   Else TextXY(Hps,X+(CliW-6-X-Length(S)*ChW)div 2,3,S,CLR_BLACK,CLR_PALEGRAY);
 End
  Else If EngLoaded Then Begin
   S:='Contexte '+SInt(EngNPast)+'/'+SInt(EngNCtx);
   TextXY(Hps,X+4,3,S,CLR_BLACK,CLR_PALEGRAY);
  End;
End;

Procedure DrawInfo(Hps:LongInt);
Var
 S:String;
Begin
 Box(Hps,0,CliH-InfoH,CliW,CliH,CLR_PALEGRAY);
 Box(Hps,0,CliH-InfoH,CliW,CliH-InfoH+1,CLR_DARKGRAY);
 If EngLoaded Then Begin
  TextStyled(Hps,8,CliH-InfoH+3,'Mod'+#138+'le :',CLR_BLACK,CLR_PALEGRAY,True);
  S:=EngModel+'  ('+EngArch+', '+EngParams+', contexte '+SInt(EngNCtx)+')';
  TextXY(Hps,8+9*ChW,CliH-InfoH+3,Copy(S,1,MaxL(0,(CliW-90)div ChW)),CLR_DARKBLUE,CLR_PALEGRAY);
 End
  Else TextXY(Hps,8,CliH-InfoH+3,'Aucun mod'+#138+'le charg'+#130+
   ' - Mod'+#138+'le -> Ouvrir ou T'+#130+'l'+#130+'charger',CLR_DARKRED,CLR_PALEGRAY);
End;

Procedure Paint(H:LongInt);
Var
 Hps,R,L,Y,Y0,Y1:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 Hps:=WinBeginPaint(H,0,0);
 WinQueryWindowRect(H,LongInt(@Rc));
 CliW:=Rc[2];CliH:=Rc[3];
 { fond gris de la fenetre }
 Box(Hps,0,StatH,CliW,TrBot,CLR_PALEGRAY);
 Box(Hps,0,TrBot,4,CliH-InfoH,CLR_PALEGRAY);
 Box(Hps,CliW-4,TrBot,CliW,CliH-InfoH,CLR_PALEGRAY);
 DrawInfo(Hps);
 { conversation }
 Y0:=TrBot;Y1:=TrTopY;
 Box(Hps,4,Y0,CliW-4,Y1,CLR_WHITE);
 Sunken(Hps,4,Y0,CliW-4,Y1);
 If MsgCount=0 Then Begin
  TextStyled(Hps,26,Y1-2*ChH,'Agent conversationnel d''OS2-Zero',CLR_DARKBLUE,CLR_WHITE,True);
  TextXY(Hps,26,Y1-4*ChH,'1. Mod'+#138+'le -> T'+#130+'l'+#130+'charger depuis Hugging Face...',
    CLR_BLACK,CLR_WHITE);
  TextXY(Hps,26,Y1-5*ChH,'   (par exemple SmolLM2 135M Instruct, environ 100 Mo)',
    CLR_DARKGRAY,CLR_WHITE);
  TextXY(Hps,26,Y1-6*ChH,'   ou Mod'+#138+'le -> Ouvrir un mod'+#138+'le... (fichier GGUF) ;',
    CLR_BLACK,CLR_WHITE);
  TextXY(Hps,26,Y1-7*ChH,'2. tapez votre question en bas, puis Entr'+#130+'e.',
    CLR_BLACK,CLR_WHITE);
 End;
 Y:=Y1-2-ChH;
 For R:=0 to Rows-1 do Begin
  L:=TopLn+R;
  If L>=NLines Then Break;
  PaintLine(Hps,L,Y);
  Dec(Y,ChH);
 End;
 DrawInput(Hps);
 DrawStatus(Hps);
 WinEndPaint(Hps);
End;

Procedure InvStatus;
Var
 Rc:Array[0..3]of LongInt;
Begin
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=CliW;Rc[3]:=StatH;
 WinInvalidateRect(Client,LongInt(@Rc),0);
 Rc[0]:=0;Rc[1]:=CliH-InfoH;Rc[2]:=CliW;Rc[3]:=CliH;
 WinInvalidateRect(Client,LongInt(@Rc),0);
End;

Procedure InvInput;
Var
 Rc:Array[0..3]of LongInt;
Begin
 Rc[0]:=0;Rc[1]:=StatH;Rc[2]:=CliW-104;Rc[3]:=TrBot;
 WinInvalidateRect(Client,LongInt(@Rc),0);
End;

Procedure PlaceButtons;
Var
 Y:LongInt;
Begin
 Y:=StatH+8+InRows*ChH+4;
 WinSetWindowPos(BtnSend,HWND_TOP,CliW-100,Y-28,92,28,SWP_SIZE or SWP_MOVE or SWP_SHOW);
 WinSetWindowPos(BtnStop,HWND_TOP,CliW-100,StatH+8,92,28,SWP_SIZE or SWP_MOVE or SWP_SHOW);
End;

Procedure SetTitle;
Var
 S:String;
Begin
 If EngLoaded Then S:=AppTitle+' - '+EngModel Else S:=AppTitle;
 WinSetWindowText(Frame,Z(S));
End;

Procedure UpdateButtons;
Begin
 WinEnableWindow(BtnSend,Ord((EngBusy=EB_IDLE)and(EngCmd=EC_NONE)and EngLoaded and(InLen>0)));
 WinEnableWindow(BtnStop,Ord((EngBusy<>EB_IDLE)or(EngCmd<>EC_NONE)));
End;

{ --------------------------------------------------------- commandes }

Function EngFree_:Boolean;
Begin
 EngFree_:=(EngBusy=EB_IDLE)and(EngCmd=EC_NONE);
End;

Procedure PostCmd(C:LongInt);
Begin
 EngStop:=0;
 WasCmd:=C;
 EngCmd:=C;
 UpdateButtons;
 InvStatus;
End;

Procedure SendMessage_;
Var
 I,N:LongInt;
Begin
 If InLen=0 Then Exit;
 If not EngLoaded Then Begin
  MsgBox('Aucun mod'+#138+'le n''est charg'+#130+'.||Utilisez Mod'+#138+
    'le -> T'+#130+'l'+#130+'charger depuis Hugging Face... ou Mod'+#138+
    'le -> Ouvrir un mod'+#138+'le...',MB_OK or MB_INFORMATION);
  Exit;
 End;
 If not EngFree_ Then Exit;
 N:=InLen;
 While(N>0)and(InBuf[N-1]in[' ',#10])do Dec(N);
 I:=0;
 While(I<N)and(InBuf[I]in[' ',#10])do Inc(I);
 If I>=N Then Exit;
 NewMsg(R_USER);
 AppendLast(@InBuf[I],N-I);
 RelayoutLast;
 Move(InBuf[I],EngMsg[0],N-I);
 EngMsgLen:=N-I;
 Move(InBuf,LastIn,InLen);LastInLen:=InLen;
 InLen:=0;InCur:=0;
 NewMsg(R_AGENT);
 GenMsg:=MsgCount-1;
 RelayoutLast;
 ScrollEnd;
 UpdateBars;
 OutTail:=OutHead;
 PrmDateTime:=PrmDateTime;
 PostCmd(EC_CHAT);
 WinInvalidateRect(Client,0,0);
End;

Procedure NewChat;
Begin
 If not EngFree_ Then Begin
  EngStop:=1;
  Exit;
 End;
 ClearTranscript;
 PostCmd(EC_RESET);
 UpdateBars;
 WinInvalidateRect(Client,0,0);
End;

Procedure ToClipboard(P:PChar;N:LongInt);
Var
 T:PChar;
 I,K:LongInt;
Begin
 If N<=0 Then Exit;
 GetMem(T,N*2+16);
 K:=0;
 For I:=0 to N-1 do Begin
  If P[I]=#10 Then Begin T[K]:=#13;Inc(K);End;
  T[K]:=P[I];Inc(K);
 End;
 T[K]:=#0;
 If WinOpenClipbrd(Hab)<>0 Then Begin
  WinEmptyClipbrd(Hab);
  WinSetClipbrdData(Hab,LongInt(T),1,$400);
  WinCloseClipbrd(Hab);
 End;
 FreeMem(T,N*2+16);
End;

Procedure CopyLast;
Var
 M:LongInt;
Begin
 M:=MsgCount-1;
 While(M>=0)and(Msgs[M].Role<>R_AGENT)do Dec(M);
 If M<0 Then Exit;
 ToClipboard(@Tr^[Msgs[M].Start],Msgs[M].Len);
End;

{ conversation entiere en texte ("Vous :", "Agent :") dans Dst }
Function ChatText(Dst:PChar;Cap:LongInt):LongInt;
Var
 M,K:LongInt;

 Procedure Put(Const S:String);
 Var
  I:LongInt;
 Begin
  For I:=1 to Length(S)do If K<Cap Then Begin Dst[K]:=S[I];Inc(K);End;
 End;

Begin
 K:=0;
 For M:=0 to MsgCount-1 do Begin
  Put(RoleName(Msgs[M].Role)+' :'+#10);
  If K+Msgs[M].Len<Cap Then Begin
   Move(Tr^[Msgs[M].Start],Dst[K],Msgs[M].Len);
   Inc(K,Msgs[M].Len);
  End;
  Put(#10#10);
 End;
 ChatText:=K;
End;

Procedure CopyAll;
Var
 T:PChar;
 N:LongInt;
Begin
 If MsgCount=0 Then Exit;
 GetMem(T,TrLen+MsgCount*32+16);
 N:=ChatText(T,TrLen+MsgCount*32);
 ToClipboard(T,N);
 FreeMem(T,TrLen+MsgCount*32+16);
End;

Procedure InInsert(P:PChar;N:LongInt);
Var
 I:LongInt;
Begin
 If N>InMax-InLen Then N:=InMax-InLen;
 If N<=0 Then Exit;
 Move(InBuf[InCur],InBuf[InCur+N],InLen-InCur);
 For I:=0 to N-1 do Begin
  If P[I]in[#13,#9]Then Begin
   If P[I]=#9 Then InBuf[InCur+I]:=' ' Else InBuf[InCur+I]:=#10;
  End
   Else InBuf[InCur+I]:=P[I];
 End;
 Inc(InLen,N);Inc(InCur,N);
End;

Procedure PasteIn;
Var
 A,N,I,K:LongInt;
 T:Array[0..InMax]of Char;
Begin
 If WinOpenClipbrd(Hab)=0 Then Exit;
 A:=WinQueryClipbrdData(Hab,1);
 If A<>0 Then Begin
  N:=0;K:=0;
  While(N<InMax)and(PByte(A+N)^<>0)do Begin
   If PByte(A+N)^<>10 Then Begin T[K]:=Chr(PByte(A+N)^);Inc(K);End
    Else If(N=0)or(PByte(A+N-1)^<>13)Then Begin T[K]:=#13;Inc(K);End;
   Inc(N);
  End;
  InInsert(@T[0],K);
 End;
 WinCloseClipbrd(Hab);
 InvInput;UpdateButtons;
End;

{ ------------------------------------------------- boites de dialogue }

Function DlgOpen(Const Cls,Title:String;W,H:LongInt):Boolean;
Var
 Fl,X,Y:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_DLGBORDER;
 DlgCl:=0;
 DlgFr:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),Z(Cls),Z2(Title),0,0,0,LongInt(@DlgCl));
 DlgOpen:=DlgFr<>0;
 If DlgFr=0 Then Exit;
 Rc[0]:=0;Rc[1]:=0;Rc[2]:=W;Rc[3]:=H;
 WinCalcFrameRect(DlgFr,LongInt(@Rc),0);
 W:=Rc[2]-Rc[0];H:=Rc[3]-Rc[1];
 X:=MaxL(0,(WinQuerySysValue(HWND_DESKTOP,20)-W)div 2);
 Y:=MaxL(0,(WinQuerySysValue(HWND_DESKTOP,21)-H)div 2);
 WinSetWindowPos(DlgFr,HWND_TOP,X,Y,W,H,SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
End;

Function DlgRun(Focus:LongInt):LongInt;
Begin
 WinEnableWindow(Frame,0);
 WinSetActiveWindow(HWND_DESKTOP,DlgFr);
 If Focus<>0 Then WinSetFocus(HWND_DESKTOP,Focus);
 DlgEnd:=0;
 While DlgEnd=0 do
  If WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)=0 Then DlgEnd:=ID_CANCEL
   Else WinDispatchMsg(Hab,LongInt(@Qmsg));
 DlgRun:=DlgEnd;
End;

Procedure DlgClose;
Begin
 WinEnableWindow(Frame,1);
 WinSetActiveWindow(HWND_DESKTOP,Frame);
 WinSetFocus(HWND_DESKTOP,Client);
 WinDestroyWindow(DlgFr);
 DlgFr:=0;
End;

Function Ctl(Cls,Txt:LongInt;Style,X,Y,W,H,Id:LongInt):LongInt;
Begin
 Ctl:=WinCreateWindow(DlgCl,Cls,Txt,Style or WS_VISIBLE,X,Y,W,H,DlgCl,HWND_TOP,Id,0,0);
End;

Procedure Gray(H:LongInt);
Var
 C:LongInt;
Begin
 C:=CLR_PALEGRAY;
 WinSetPresParam(H,4,4,LongInt(@C));
End;

Function Lbl(Const S:String;X,Y,W:LongInt):LongInt;
Var
 C:LongInt;
Begin
 C:=Ctl(WC_STATIC,Z(S),SS_TEXT or DT_VCENTER,X,Y,W,20,0);
 Gray(C);
 Lbl:=C;
End;

Function Entry(Const S:String;X,Y,W,Id,Lim:LongInt):LongInt;
Var
 C:LongInt;
Begin
 C:=Ctl(WC_ENTRYFIELD,0,WS_TABSTOP or ES_AUTOSCROLL or ES_MARGIN,X,Y,W,20,Id);
 WinSendMsg(C,EM_SETTEXTLIMIT,Lim,0);
 WinSetWindowText(C,Z(S));
 Entry:=C;
End;

Function Button(Const S:String;X,Y,W,Id:LongInt;Def:Boolean):LongInt;
Var
 St:LongInt;
Begin
 St:=WS_TABSTOP or BS_PUSHBUTTON;
 If Def Then St:=St or BS_DEFAULT;
 Button:=Ctl(WC_BUTTON,Z(S),St,X,Y,W,26,Id);
End;

Function CtlText(H:LongInt):String;
Var
 N:LongInt;
 B:Array[0..259]of Byte;
 S:String;
Begin
 N:=WinQueryWindowText(H,250,LongInt(@B));
 S:='';
 While(Length(S)<N)and(B[Length(S)]<>0)do S:=S+Chr(B[Length(S)]);
 CtlText:=S;
End;

Function DlgKey(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 Fl,Vk:LongInt;
Begin
 Fl:=Lo16(Mp1);Vk:=Hi16(Mp2);
 DlgKey:=1;
 If((Fl and KC_KEYUP)=0)and((Fl and KC_VIRTUALKEY)<>0)and((Vk=VK_ENTER)or(Vk=VK_NEWLINE))Then
  WinPostMsg(H,WM_COMMAND,ID_OK,0)
 Else If((Fl and KC_KEYUP)=0)and((Fl and KC_VIRTUALKEY)<>0)and(Vk=VK_ESC)Then DlgEnd:=ID_CANCEL
 Else DlgKey:=WinDefWindowProc(H,Msg,Mp1,Mp2);
End;

Procedure DlgPaint(H:LongInt);
Var
 Hps:LongInt;
 Rc:Array[0..3]of LongInt;
Begin
 Hps:=WinBeginPaint(H,0,0);
 WinQueryWindowRect(H,LongInt(@Rc));
 WinFillRect(Hps,LongInt(@Rc),CLR_PALEGRAY);
 WinEndPaint(Hps);
End;

Function SimpleProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Begin
 SimpleProc:=0;
 Case Msg of
  WM_PAINT:DlgPaint(H);
  WM_COMMAND:
   If Lo16(Mp1)=ID_OK Then DlgEnd:=ID_OK
   Else If Lo16(Mp1)=ID_CANCEL Then DlgEnd:=ID_CANCEL
   Else If Lo16(Mp1)=ID_DEF Then DlgEnd:=ID_DEF;
  WM_CHAR:SimpleProc:=DlgKey(H,Msg,Mp1,Mp2);
  WM_CLOSE:DlgEnd:=ID_CANCEL;
 Else SimpleProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ --- Ouvrir un modele (fichiers *.GGUF) et Enregistrer la conversation --- }

Function FdMatch(N,M:String):Boolean;
Var
 I,J,SI,SJ:LongInt;
Begin
 N:=UpS(N);M:=UpS(M);
 I:=1;J:=1;SI:=0;SJ:=0;
 While I<=Length(N)do Begin
  If(J<=Length(M))and((M[J]='?')or(M[J]=N[I]))Then Begin Inc(I);Inc(J);End
  Else If(J<=Length(M))and(M[J]='*')Then Begin SJ:=J;SI:=I;Inc(J);End
  Else If SJ>0 Then Begin J:=SJ+1;Inc(SI);I:=SI;End
  Else Begin FdMatch:=False;Exit;End;
 End;
 While(J<=Length(M))and(M[J]='*')do Inc(J);
 FdMatch:=J>Length(M);
End;

Procedure FdAdd(Const S:String);
Begin
 If FdN>399 Then Exit;
 FdItem[FdN]:=S;Inc(FdN);
 WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z(S));
End;

Procedure FdFill;
Var
 H,N,Rc,Off,A,K,Pass:LongInt;
 S:String;
Begin
 WinSendMsg(DlgLb,LM_DELETEALL,0,0);
 FdN:=0;
 If Length(FdDir)>3 Then FdAdd('[..]');
 For Pass:=1 to 2 do Begin
  H:=-1;N:=1;
  Rc:=DosFindFirst(Z(FdDir+'*.*'),LongInt(@H),$37,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1);
  While(Rc=0)and(N>0)do Begin
   Off:=0;
   While N>0 do Begin
    A:=FindBuf[Off+24];
    S:='';
    For K:=0 to FindBuf[Off+28]-1 do S:=S+Chr(FindBuf[Off+29+K]);
    If(S<>'.')and(S<>'..')Then Begin
     If Pass=1 Then Begin
      If(A and $10)<>0 Then FdAdd('['+S+']');
     End
      Else If((A and $10)=0)and((FdMask='*.*')or FdMatch(S,FdMask))Then FdAdd(S);
    End;
    Dec(N);
    K:=FindBuf[Off]or(FindBuf[Off+1]shl 8);
    If K=0 Then N:=0 Else Off:=Off+K;
   End;
   N:=1;
   Rc:=DosFindNext(H,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N));
  End;
  If H<>-1 Then DosFindClose(H);
 End;
 WinSetWindowText(DlgDl,Z(FdDir+FdMask));
End;

Procedure FdEnter(Const D:String);
Var
 K:LongInt;
Begin
 If D='..' Then Begin
  K:=Length(FdDir)-1;
  While(K>0)and(FdDir[K]<>'\')do Dec(K);
  If K>0 Then FdDir:=Copy(FdDir,1,K);
 End
  Else FdDir:=FdDir+D+'\';
 FdFill;
End;

Function FdChoose(S:String):Boolean;
Var
 H,N,A:LongInt;
Begin
 FdChoose:=False;
 S:=Trim(S);
 If S='' Then Exit;
 If(S[1]='[')and(S[Length(S)]=']')Then Begin
  FdEnter(Copy(S,2,Length(S)-2));
  Exit;
 End;
 If(Pos('*',S)>0)or(Pos('?',S)>0)Then Begin
  FdMask:=S;FdFill;
  Exit;
 End;
 If(Length(S)=2)and(S[2]=':')Then S:=S+'\';
 If(Pos(':',S)=0)and(S[1]<>'\')Then S:=FdDir+S
  Else If S[1]='\' Then S:=Copy(FdDir,1,2)+S;
 If S[Length(S)]='\' Then Begin
  FdDir:=S;FdFill;
  Exit;
 End;
 H:=-1;N:=1;
 If DosFindFirst(Z(S),LongInt(@H),$37,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1)=0 Then Begin
  A:=FindBuf[24];
  DosFindClose(H);
  If(A and $10)<>0 Then Begin
   FdDir:=S+'\';FdFill;
   Exit;
  End;
 End;
 FdRes:=S;
 FdChoose:=True;
End;

Function FileProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 I:LongInt;
Begin
 FileProc:=0;
 Case Msg of
  WM_PAINT:DlgPaint(H);
  WM_CONTROL:
   If Lo16(Mp1)=ID_LIST Then Begin
    I:=WinSendMsg(DlgLb,LM_QUERYSELECTION,-1,0);
    If(I>=0)and(I<FdN)Then Begin
     If Hi16(Mp1)=LN_ENTER Then Begin
      If FdChoose(FdItem[I])Then DlgEnd:=ID_OK;
     End
      Else If Hi16(Mp1)=LN_SELECT Then
       If FdItem[I][1]<>'[' Then WinSetWindowText(DlgEf,Z(FdItem[I]));
    End;
   End;
  WM_COMMAND:
   If Lo16(Mp1)=ID_OK Then Begin
    If FdChoose(CtlText(DlgEf))Then DlgEnd:=ID_OK;
   End
    Else If Lo16(Mp1)=ID_CANCEL Then DlgEnd:=ID_CANCEL;
  WM_CHAR:FileProc:=DlgKey(H,Msg,Mp1,Mp2);
  WM_CLOSE:DlgEnd:=ID_CANCEL;
 Else FileProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Function DirExists(Const D:String):Boolean;
Var
 H,N:LongInt;
 S:String;
Begin
 S:=D;
 While(Length(S)>3)and(S[Length(S)]='\')do Delete(S,Length(S),1);
 H:=-1;N:=1;
 DirExists:=False;
 If DosFindFirst(Z(S),LongInt(@H),$37,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1)=0 Then Begin
  DirExists:=(FindBuf[24]and $10)<>0;
  DosFindClose(H);
 End;
 If Length(S)<=3 Then DirExists:=True;
End;

Function FileDialog(Save:Boolean;Const Title,Mask:String;Var Name:String):Boolean;
Var
 W,H:LongInt;
 S:String;
Begin
 FileDialog:=False;
 W:=440;H:=330;
 If not DlgOpen('AGFILE',Title,W,H)Then Exit;
 Lbl('Nom du fichier :',10,H-28,W-20);
 DlgEf:=Entry('',10,H-52,W-20,ID_EF,250);
 Lbl('R'+#130+'pertoire :',10,H-78,100);
 DlgDl:=Ctl(WC_STATIC,0,SS_TEXT or DT_VCENTER,110,H-78,W-120,20,12);
 Gray(DlgDl);
 DlgLb:=Ctl(WC_LISTBOX,0,WS_TABSTOP,10,44,W-20,H-44-86,ID_LIST);
 If Save Then S:='Enregistrer' Else S:='Ouvrir';
 Button(S,W-208,8,96,ID_OK,True);
 Button('Annuler',W-104,8,96,ID_CANCEL,False);
 FdMask:=Mask;
 FdDir:=DirOf(Name);
 If(FdDir='')or not DirExists(FdDir)Then FdDir:='C:\';
 S:=BaseName(Name);
 FdFill;
 WinSetWindowText(DlgEf,Z(S));
 WinSendMsg(DlgEf,EM_SETSEL,Length(S)shl 16,0);
 FdRes:='';
 If DlgRun(DlgEf)=ID_OK Then Begin
  Name:=FdRes;
  FileDialog:=True;
 End;
 DlgClose;
End;

Procedure OpenModel;
Var
 S:String;
Begin
 If not EngFree_ Then Exit;
 S:=ModelPath;
 If S='' Then S:=PrmDir+'\';
 If not FileDialog(False,'Ouvrir un mod'+#138+'le GGUF','*.GGUF',S)Then Exit;
 ModelPath:=S;
 EngPath:=S;
 IniWrite;
 PostCmd(EC_LOAD);
 InvTr;
End;

Procedure SaveChat;
Var
 S:String;
 H,Act,W,N,I,K:LongInt;
 T,U:PChar;
Begin
 If MsgCount=0 Then Begin
  MsgBox('La conversation est vide.',MB_OK or MB_INFORMATION);
  Exit;
 End;
 S:='C:\CONVERS.TXT';
 If not FileDialog(True,'Enregistrer la conversation','*.TXT',S)Then Exit;
 GetMem(T,TrLen+MsgCount*32+16);
 GetMem(U,(TrLen+MsgCount*32)*2+16);
 N:=ChatText(T,TrLen+MsgCount*32);
 K:=0;
 For I:=0 to N-1 do Begin
  If T[I]=#10 Then Begin U[K]:=#13;Inc(K);End;
  U[K]:=T[I];Inc(K);
 End;
 H:=0;Act:=0;
 If DosOpen(Z(S),LongInt(@H),LongInt(@Act),0,0,$12,$0011,0)<>0 Then
  MsgBox('Impossible de cr'+#130+'er '+S,MB_OK or MB_ERROR)
 Else Begin
  DosWrite(H,LongInt(U),K,LongInt(@W));
  DosClose(H);
 End;
 FreeMem(U,(TrLen+MsgCount*32)*2+16);
 FreeMem(T,TrLen+MsgCount*32+16);
End;

{ --- Telecharger depuis Hugging Face --- }

Const
 SugN=3;
 SugRepo:Array[0..SugN-1]of String[60]=(
  'bartowski/SmolLM2-135M-Instruct-GGUF',
  'bartowski/SmolLM2-360M-Instruct-GGUF',
  'Qwen/Qwen2.5-0.5B-Instruct-GGUF');
 SugDesc:Array[0..SugN-1]of String[60]=(
  'SmolLM2 135M Instruct (environ 100 Mo)',
  'SmolLM2 360M Instruct (environ 270 Mo)',
  'Qwen2.5 0.5B Instruct (environ 400 Mo)');

Procedure HfFillList;
Var
 I,Best:LongInt;
 S:String;
Begin
 WinSendMsg(DlgLb,LM_DELETEALL,0,0);
 Best:=-1;
 For I:=0 to HfCount-1 do Begin
  S:=HfNames[I];
  If HfSizes[I]>0 Then S:=S+'   ('+SizeTxt(HfSizes[I])+')';
  WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z(S));
  If(Best<0)and(Pos('Q4_K_M',UpS(HfNames[I]))>0)Then Best:=I;
 End;
 If(Best<0)and(HfCount>0)Then Best:=0;
 If Best>=0 Then WinSendMsg(DlgLb,LM_SELECTITEM,Best,1);
End;

Function HfProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 I:LongInt;
Begin
 HfProc:=0;
 Case Msg of
  WM_PAINT:DlgPaint(H);
  WM_CONTROL:Begin
   If(Lo16(Mp1)=ID_LIST2)and(Hi16(Mp1)=LN_SELECT)Then Begin
    I:=WinSendMsg(DlgLb2,LM_QUERYSELECTION,-1,0);
    If(I>=0)and(I<SugN)Then WinSetWindowText(DlgEf,Z(SugRepo[I]));
   End;
   If(Lo16(Mp1)=ID_LIST2)and(Hi16(Mp1)=LN_ENTER)Then WinPostMsg(H,WM_COMMAND,ID_DEF,0);
   If(Lo16(Mp1)=ID_LISTF)and(Hi16(Mp1)=LN_ENTER)Then WinPostMsg(H,WM_COMMAND,ID_OK,0);
  End;
  WM_COMMAND:
   Case Lo16(Mp1)of
    ID_DEF:If EngFree_ Then Begin
     EngRepo:=Trim(CtlText(DlgEf));
     HfCount:=0;
     WinSendMsg(DlgLb,LM_DELETEALL,0,0);
     WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z('Recherche des fichiers GGUF...'));
     PostCmd(EC_LIST);
    End;
    ID_OK:Begin
     I:=WinSendMsg(DlgLb,LM_QUERYSELECTION,-1,0);
     { Entree sur un depot pas encore liste : Lister les fichiers }
     If((HfCount=0)or(Trim(CtlText(DlgEf))<>EngRepo))and EngFree_ Then
      WinPostMsg(H,WM_COMMAND,ID_DEF,0)
     Else If(I<0)or(I>=HfCount)Then
      MsgBox('Choisissez d''abord un fichier dans la liste (bouton Lister les fichiers).',
        MB_OK or MB_INFORMATION)
     Else If EngFree_ Then Begin
      EngFile:=HfNames[I];
      PrmDir:=Trim(CtlText(DlgEf2));
      If PrmDir='' Then PrmDir:='C:\MODELES';
      DlgEnd:=ID_OK;
     End;
    End;
    ID_CANCEL:DlgEnd:=ID_CANCEL;
   End;
  WM_CHAR:HfProc:=DlgKey(H,Msg,Mp1,Mp2);
  WM_CLOSE:DlgEnd:=ID_CANCEL;
 Else HfProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

Procedure DownloadDialog;
Var
 W,H,I:LongInt;
Begin
 If not EngFree_ Then Begin
  MsgBox('Le moteur est occup'+#130+'. Attendez la fin de l''op'+#130+
    'ration en cours.',MB_OK or MB_INFORMATION);
  Exit;
 End;
 W:=460;H:=360;
 If not DlgOpen('AGHF','T'+#130+'l'+#130+'charger depuis Hugging Face',W,H)Then Exit;
 Lbl('Mod'+#138+'les sugg'+#130+'r'+#130+'s :',10,H-28,W-20);
 DlgLb2:=Ctl(WC_LISTBOX,0,WS_TABSTOP,10,H-90,W-20,60,ID_LIST2);
 For I:=0 to SugN-1 do WinSendMsg(DlgLb2,LM_INSERTITEM,-1,Z(SugDesc[I]));
 Lbl('D'+#130+'p'+#147+'t (utilisateur/mod'+#138+'le) :',10,H-116,W-20);
 DlgEf:=Entry(EngRepo,10,H-140,W-204,ID_EF,120);
 Button('~Lister les fichiers',W-186,H-143,176,ID_DEF,False);
 Lbl('Fichiers GGUF du d'+#130+'p'+#147+'t :',10,H-166,W-20);
 DlgLb:=Ctl(WC_LISTBOX,0,WS_TABSTOP,10,H-262,W-20,94,ID_LISTF);
 Lbl('Dossier de destination :',10,H-290,180);
 DlgEf2:=Entry(PrmDir,190,H-290,W-200,ID_EF2,190);
 Button('~T'+#130+'l'+#130+'charger',W-232,8,110,ID_OK,True);
 Button('Annuler',W-114,8,104,ID_CANCEL,False);
 If HfCount>0 Then HfFillList;
 InDownload:=True;
 I:=DlgRun(DlgEf);
 InDownload:=False;
 DlgClose;
 If I=ID_OK Then Begin
  IniWrite;
  ModelPath:=PrmDir+'\'+BaseName(EngFile);
  PostCmd(EC_DOWNLOAD);
 End;
End;

{ --- Parametres de generation --- }

Procedure ParamsDialog;
Var
 W,H,I,R,Y:LongInt;
 Lb:Array[0..7]of String[60];
 V:Array[0..7]of String[20];
 OldCtx:LongInt;
Begin
 W:=420;H:=310;
 Lb[0]:='Temp'+#130+'rature (0 = d'+#130+'terministe) :';
 Lb[1]:='Top-K (nombre de candidats) :';
 Lb[2]:='Top-P (probabilit'+#130+' cumul'+#130+'e) :';
 Lb[3]:='Min-P (probabilit'+#130+' minimale) :';
 Lb[4]:='P'+#130+'nalit'+#130+' de r'+#130+'p'+#130+'tition :';
 Lb[5]:='Jetons par r'+#130+'ponse (0 = sans limite) :';
 Lb[6]:='Taille du contexte (jetons) :';
 Lb[7]:='Graine (-1 = al'+#130+'atoire) :';
 Repeat
  V[0]:=Dec2(PrmTemp);V[1]:=SInt(PrmTopK);V[2]:=Dec2(PrmTopP);V[3]:=Dec2(PrmMinP);
  V[4]:=Dec2(PrmRepeat);V[5]:=SInt(PrmNPredict);V[6]:=SInt(PrmNCtx);V[7]:=SInt(PrmSeed);
  If not DlgOpen('AGSIMPLE','Param'+#138+'tres de g'+#130+'n'+#130+'ration',W,H)Then Exit;
  For I:=0 to 7 do Begin
   Y:=H-34-I*28;
   Lbl(Lb[I],10,Y,280);
   DlgE[I]:=Entry(V[I],300,Y,100,ID_E0+I,12);
  End;
  Lbl('Le contexte s''applique au prochain chargement.',10,44,W-20);
  Button('OK',W-318,8,96,ID_OK,True);
  Button('~Par d'+#130+'faut',W-214,8,100,ID_DEF,False);
  Button('Annuler',W-106,8,96,ID_CANCEL,False);
  R:=DlgRun(DlgE[0]);
  If R=ID_OK Then Begin
   OldCtx:=PrmNCtx;
   PrmTemp:=MaxL(0,MinL(500,ParseDec2(CtlText(DlgE[0]),PrmTemp)));
   PrmTopK:=MaxL(0,MinL(1000,UiInt(CtlText(DlgE[1]),PrmTopK)));
   PrmTopP:=MaxL(1,MinL(100,ParseDec2(CtlText(DlgE[2]),PrmTopP)));
   PrmMinP:=MaxL(0,MinL(100,ParseDec2(CtlText(DlgE[3]),PrmMinP)));
   PrmRepeat:=MaxL(50,MinL(300,ParseDec2(CtlText(DlgE[4]),PrmRepeat)));
   PrmNPredict:=MaxL(0,MinL(100000,UiInt(CtlText(DlgE[5]),PrmNPredict)));
   PrmNCtx:=MaxL(128,MinL(32768,UiInt(CtlText(DlgE[6]),PrmNCtx)));
   PrmSeed:=UiInt(CtlText(DlgE[7]),PrmSeed);
   If PrmSeed<-1 Then PrmSeed:=-1;
   PrmChanged:=True;
   IniWrite;
  End;
  DlgClose;
  If R=ID_DEF Then ParamsDefault;
 Until R<>ID_DEF;
 If(R=ID_OK)and EngLoaded and(PrmNCtx<>OldCtx)Then
  If MsgBox('Recharger le mod'+#138+'le maintenant avec un contexte de '+SInt(PrmNCtx)+
    ' jetons ?',MB_YESNO or MB_ICONQUESTION)=MBID_YES Then Begin
   If EngFree_ and(ModelPath<>'')Then Begin
    EngPath:=ModelPath;
    ClearTranscript;
    PostCmd(EC_LOAD);
    WinInvalidateRect(Client,0,0);
   End;
  End;
End;

{ --- Invite systeme --- }

Procedure SysPromptDialog;
Var
 W,H,R:LongInt;
 S:String;
Begin
 W:=460;H:=170;
 If not DlgOpen('AGSIMPLE','Invite syst'+#138+'me',W,H)Then Exit;
 Lbl('Consignes donn'+#130+'es au mod'+#138+'le au d'+#130+'but de chaque conversation :',
   10,H-28,W-20);
 DlgEf:=Entry(PrmSys,10,H-54,W-20,ID_EF,250);
 DlgCk:=Ctl(WC_BUTTON,Z('Donner la ~date et l''heure quand la question en parle'),
   WS_TABSTOP or BS_AUTOCHECKBOX,10,H-90,W-20,22,ID_CHK);
 Gray(DlgCk);
 WinSendMsg(DlgCk,BM_SETCHECK,Ord(PrmDateTime),0);
 Lbl('S''applique '+#133+' la prochaine conversation.',10,44,W-20);
 Button('OK',W-212,8,96,ID_OK,True);
 Button('Annuler',W-106,8,96,ID_CANCEL,False);
 R:=DlgRun(DlgEf);
 If R=ID_OK Then Begin
  S:=CtlText(DlgEf);
  PrmDateTime:=WinSendMsg(DlgCk,BM_QUERYCHECK,0,0)<>0;
  PrmSys:=S;
  IniWrite;
 End;
 DlgClose;
 If(R=ID_OK)and(MsgCount>0)Then
  If MsgBox('Commencer une nouvelle conversation avec cette invite ?',
    MB_YESNO or MB_ICONQUESTION)=MBID_YES Then NewChat;
End;

{ --- Journal du moteur --- }

Procedure LogDialog;
Var
 W,H,I:LongInt;
Begin
 W:=600;H:=360;
 If not DlgOpen('AGSIMPLE','Journal du moteur',W,H)Then Exit;
 DlgLb:=Ctl(WC_LISTBOX,0,WS_TABSTOP,10,44,W-20,H-54,ID_LIST);
 For I:=0 to LogCount-1 do
  WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z(LogLines[(LogFirst+I)mod LogMax]));
 If LogCount=0 Then WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z('(journal vide)'));
 If LogCount>0 Then WinSendMsg(DlgLb,LM_SELECTITEM,LogCount-1,1);
 Button('Fermer',W-106,8,96,ID_OK,True);
 DlgRun(DlgLb);
 DlgClose;
End;

Procedure ModelInfo;
Begin
 If not EngLoaded Then Begin
  MsgBox('Aucun mod'+#138+'le n''est charg'+#130+'.',MB_OK or MB_INFORMATION);
  Exit;
 End;
 BigLen:=0;
 BigAdd('Mod'+#138+'le : '+EngModel+'|');
 BigAdd('Fichier : '+ModelPath+'|');
 BigAdd('Architecture : '+EngArch+'|');
 BigAdd('Taille des poids : '+EngParams+'|');
 BigAdd('Mod'+#138+'le de conversation : '+EngTpl+'|');
 BigAdd('Contexte : '+SInt(EngNCtx)+' jetons ('+SInt(EngNPast)+' utilis'+#130+'s)');
 BigShow('Informations sur le mod'+#138+'le',MB_OK or MB_INFORMATION);
End;

Procedure HelpUse;
Begin
 BigLen:=0;
 BigAdd('L''Agent conversationnel ex'+#130+'cute un grand mod'+#138+'le de langage (LLM) ');
 BigAdd('au format GGUF directement dans OS2-Zero, sans serveur ni carte graphique.||');
 BigAdd('1. Mod'+#138+'le -> T'+#130+'l'+#130+'charger depuis Hugging Face : choisissez un ');
 BigAdd('mod'+#138+'le sugg'+#130+'r'+#130+' ou tapez un d'+#130+'p'+#147+'t, Lister les fichiers, ');
 BigAdd('puis T'+#130+'l'+#130+'charger (Q4_K_M conseill'+#130+'). Le fichier va dans ');
 BigAdd('C:\MODELES et le mod'+#138+'le est charg'+#130+' ensuite.|');
 BigAdd('2. Tapez la question en bas puis Entr'+#130+'e ; Maj+Entr'+#130+'e ajoute une ligne. ');
 BigAdd('Arr'+#136+'ter (ou Echap) interrompt la r'+#130+'ponse.|');
 BigAdd('3. Options -> Param'+#138+'tres : temp'+#130+'rature, Top-K/P, longueur des ');
 BigAdd('r'+#130+'ponses, contexte ; Invite syst'+#138+'me : consignes du mod'+#138+'le.||');
 BigAdd('Proxy : SET HTTPS_PROXY=hote:port dans CONFIG.SYS. D'+#130+'p'+#147+'t priv'+#130+' : ');
 BigAdd('SET HF_TOKEN=jeton.|Raccourcis : Ctrl+N nouvelle conversation, Ctrl+O ouvrir, ');
 BigAdd('Ctrl+S enregistrer, Ctrl+C copier la r'+#130+'ponse, Ctrl+V coller.');
 BigShow('Utilisation de l''Agent conversationnel',MB_OK or MB_INFORMATION);
End;

Procedure About;
Begin
 BigLen:=0;
 BigAdd('Agent conversationnel pour OS2-Zero|Version 1.0||');
 BigAdd('Moteur : LLAMA-CLI du d'+#130+'p'+#147+'t VIE (clone Pascal de llama.cpp), ');
 BigAdd('compil'+#130+' par OS2PC.|Mod'+#138+'les GGUF : Llama, Qwen2, Phi-3, Gemma, ');
 BigAdd('SmolLM... quantifi'+#130+'s Q4_0 '+#133+' Q8_0, K-quants.|');
 BigAdd('T'+#130+'l'+#130+'chargement depuis Hugging Face par TCPIP32.DLL et TLS32.DLL.||');
 BigAdd('(C) 2026 Sylvain Maltais - www.gladir.com/os2-0');
 BigShow('A propos de l''Agent conversationnel',MB_OK or MB_INFORMATION);
End;

{ ------------------------------------------------------------- menus }

Procedure MB_(V:LongInt);
Begin
 MenuT[MenuLen]:=V and 255;
 Inc(MenuLen);
End;

Procedure MW(V:LongInt);
Begin
 MB_(V and 255);MB_((V shr 8)and 255);
End;

Function MenuOpen:LongInt;
Begin
 MenuOpen:=MenuLen;
 MW(0);MW(0);MW(0);
End;

Procedure MenuClose(H,Count:LongInt);
Begin
 MenuT[H]:=(MenuLen-H)and 255;MenuT[H+1]:=((MenuLen-H)shr 8)and 255;
 MenuT[H+4]:=Count and 255;MenuT[H+5]:=(Count shr 8)and 255;
End;

Procedure MItem(Style,Attr,Id:LongInt;Const S:String);
Var
 K:LongInt;
Begin
 MW(Style);MW(Attr);MW(Id);
 If(Style and MIS_SEPARATOR)=0 Then Begin
  For K:=1 to Length(S)do MB_(Ord(S[K]));
  MB_(0);
 End;
End;

Procedure BuildMenu;
Var
 H0,H1:LongInt;
Begin
 MenuLen:=0;
 H0:=MenuOpen;
 MItem(MIS_TEXT or MIS_SUBMENU,0,idFileM,'~Fichier');
 H1:=MenuOpen;
 MItem(MIS_TEXT,0,idNewChat,'~Nouvelle conversation'+#9+'Ctrl+N');
 MItem(MIS_TEXT,0,idSaveChat,'~Enregistrer la conversation...'+#9+'Ctrl+S');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idExit,'~Quitter');
 MenuClose(H1,4);
 MItem(MIS_TEXT or MIS_SUBMENU,0,idEditM,'~Edition');
 H1:=MenuOpen;
 MItem(MIS_TEXT,0,idCopyLast,'~Copier la derni'+#138+'re r'+#130+'ponse'+#9+'Ctrl+C');
 MItem(MIS_TEXT,0,idCopyAll,'Copier ~toute la conversation');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idPasteMsg,'C~oller dans le message'+#9+'Ctrl+V');
 MItem(MIS_TEXT,0,idClearMsg,'~Effacer le message');
 MenuClose(H1,5);
 MItem(MIS_TEXT or MIS_SUBMENU,0,idModelM,'~Mod'+#138+'le');
 H1:=MenuOpen;
 MItem(MIS_TEXT,0,idOpenModel,'~Ouvrir un mod'+#138+'le...'+#9+'Ctrl+O');
 MItem(MIS_TEXT,0,idDownload,'~T'+#130+'l'+#130+'charger depuis Hugging Face...'+#9+'Ctrl+H');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idUnload,'~D'+#130+'charger le mod'+#138+'le');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idModelInfo,'~Informations sur le mod'+#138+'le...');
 MenuClose(H1,6);
 MItem(MIS_TEXT or MIS_SUBMENU,0,idOptM,'~Options');
 H1:=MenuOpen;
 MItem(MIS_TEXT,0,idParams,'~Param'+#138+'tres de g'+#130+'n'+#130+'ration...');
 MItem(MIS_TEXT,0,idSysPrompt,'~Invite syst'+#138+'me...');
 MItem(MIS_TEXT,0,idDateTime,'~Date et heure automatiques');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idLog,'~Journal du moteur...');
 MenuClose(H1,5);
 MItem(MIS_TEXT or MIS_SUBMENU,0,idHelpM,'A~ide');
 H1:=MenuOpen;
 MItem(MIS_TEXT,0,idHelpUse,'~Utilisation...'+#9+'F1');
 MItem(MIS_SEPARATOR,0,0,'');
 MItem(MIS_TEXT,0,idAbout,'~A propos de l''Agent conversationnel...');
 MenuClose(H1,3);
 MenuClose(H0,5);
 MenuHw:=WinCreateMenu(Frame,LongInt(@MenuT));
End;

Procedure MenuGray(Id:LongInt;Off:Boolean);
Var
 V:LongInt;
Begin
 If Off Then V:=MIA_DISABLED Else V:=0;
 WinSendMsg(MenuHw,MM_SETITEMATTR,Id or $10000,MIA_DISABLED or(V shl 16));
End;

Procedure MenuCheck(Id:LongInt;On:Boolean);
Var
 V:LongInt;
Begin
 If On Then V:=MIA_CHECKED Else V:=0;
 WinSendMsg(MenuHw,MM_SETITEMATTR,Id or $10000,MIA_CHECKED or(V shl 16));
End;

Procedure Command(Id:LongInt);
Begin
 Case Id of
  idNewChat:NewChat;
  idSaveChat:SaveChat;
  idExit:WinPostMsg(Client,WM_CLOSE,0,0);
  idCopyLast:CopyLast;
  idCopyAll:CopyAll;
  idPasteMsg:PasteIn;
  idClearMsg:Begin InLen:=0;InCur:=0;InvInput;UpdateButtons;End;
  idOpenModel:OpenModel;
  idDownload:DownloadDialog;
  idUnload:If EngFree_ and EngLoaded Then Begin
   ClearTranscript;
   PostCmd(EC_UNLOAD);
   WinInvalidateRect(Client,0,0);
  End;
  idModelInfo:ModelInfo;
  idParams:ParamsDialog;
  idSysPrompt:SysPromptDialog;
  idDateTime:Begin PrmDateTime:=not PrmDateTime;IniWrite;End;
  idLog:LogDialog;
  idHelpUse:HelpUse;
  idAbout:About;
  idSend:SendMessage_;
  idStop:EngStop:=1;
 End;
 WinSetFocus(HWND_DESKTOP,Client);
End;

{ ---------------------------------------------------------- clavier }

Procedure DoKey(Fl,Ch,Vk:LongInt);
Var
 Sh,Ctrl:Boolean;
 C:Char;
Begin
 Sh:=(Fl and KC_SHIFT)<>0;
 Ctrl:=(Fl and KC_CTRL)<>0;
 If Ctrl and((Fl and KC_CHAR)<>0)or Ctrl and(Ch>0)and((Fl and KC_VIRTUALKEY)=0)Then Begin
  If(Ch>=1)and(Ch<=26)Then Ch:=Ch+64;
  Case UpCase(Chr(Ch))of
   'N':Command(idNewChat);
   'S':Command(idSaveChat);
   'O':Command(idOpenModel);
   'H':Command(idDownload);
   'C':Command(idCopyLast);
   'V':Command(idPasteMsg);
  End;
  Exit;
 End;
 If(Fl and KC_VIRTUALKEY)<>0 Then Begin
  Case Vk of
   VK_ENTER,VK_NEWLINE:Begin
    If Sh Then Begin C:=#13;InInsert(@C,1);End
     Else SendMessage_;
   End;
   VK_BACKSPACE:If InCur>0 Then Begin
    Move(InBuf[InCur],InBuf[InCur-1],InLen-InCur);
    Dec(InCur);Dec(InLen);
   End;
   VK_DELETE:If InCur<InLen Then Begin
    Move(InBuf[InCur+1],InBuf[InCur],InLen-InCur-1);
    Dec(InLen);
   End;
   VK_LEFT:If InCur>0 Then Dec(InCur);
   VK_RIGHT:If InCur<InLen Then Inc(InCur);
   VK_HOME:InCur:=0;
   VK_END:InCur:=InLen;
   VK_UP:If(InLen=0)and(LastInLen>0)Then Begin
    Move(LastIn,InBuf,LastInLen);InLen:=LastInLen;InCur:=InLen;
   End;
   VK_PAGEUP:Begin TopLn:=TopLn-Rows+1;ClampTop;Follow:=False;UpdateBars;InvTr;End;
   VK_PAGEDOWN:Begin
    TopLn:=TopLn+Rows-1;ClampTop;
    Follow:=TopLn>=NLines-Rows;
    UpdateBars;InvTr;
   End;
   VK_ESC:If not EngFree_ Then EngStop:=1;
   VK_F1:HelpUse;
  Else
   If((Fl and KC_CHAR)<>0)and(Ch>=32)Then Begin C:=Chr(Ch);InInsert(@C,1);End;
  End;
  InvInput;UpdateButtons;
  Exit;
 End;
 If((Fl and KC_CHAR)<>0)and(Ch>=32)Then Begin
  C:=Chr(Ch);
  InInsert(@C,1);
  InvInput;UpdateButtons;
 End;
End;

{ --------------------------------------------- minuterie : suivi du moteur }

Procedure Poll;
Var
 N,K,OldTop:LongInt;
 T:Array[0..4095]of Char;
 Changed:Boolean;
Begin
 Inc(Blink);
 Changed:=False;
 { texte de la reponse }
 N:=0;
 While(OutTail<>OutHead)and(N<4096)do Begin
  T[N]:=OutRing[OutTail];
  OutTail:=(OutTail+1)mod OutMax;
  Inc(N);
 End;
 If(N>0)and(GenMsg>=0)and(GenMsg=MsgCount-1)Then Begin
  K:=0;
  { pas d'espaces ni de lignes vides au debut de la reponse }
  If Msgs[GenMsg].Len=0 Then
   While(K<N)and(T[K]in[' ',#10])do Inc(K);
  AppendLast(@T[K],N-K);
  K:=NLines;
  RelayoutLast;
  OldTop:=TopLn;
  If Follow Then ScrollEnd;
  UpdateBars;
  If TopLn<>OldTop Then Changed:=True
   Else InvFrom(MaxL(MsgLine(GenMsg),K-3));
 End;
 { fin d'une commande }
 If EngDoneSeq<>LastSeq Then Begin
  LastSeq:=EngDoneSeq;
  If GenMsg>=0 Then Begin
   If(GenMsg<MsgCount)and(Msgs[GenMsg].Len=0)Then Begin
    If EngErr<>'' Then AppendStr('(erreur : '+EngErr+')')
     Else AppendStr('(pas de r'+#130+'ponse)');
    RelayoutLast;
   End;
   { blancs en fin de reponse }
   If GenMsg=MsgCount-1 Then Begin
    While(Msgs[GenMsg].Len>0)and(Tr^[TrLen-1]in[' ',#10])do Begin
     Dec(TrLen);Dec(Msgs[GenMsg].Len);
    End;
    RelayoutLast;
   End;
   GenMsg:=-1;
   If Follow Then ScrollEnd;
   UpdateBars;
   Changed:=True;
  End
   Else If EngErr<>'' Then Begin
    If(WasCmd=EC_LOAD)or(WasCmd=EC_DOWNLOAD)Then
     MsgBox('Le mod'+#138+'le n''a pas pu '+#136+'tre charg'+#130+'.||'+EngErr,MB_OK or MB_ERROR)
    Else If(WasCmd=EC_LIST)and InDownload Then Begin
     WinSendMsg(DlgLb,LM_DELETEALL,0,0);
     WinSendMsg(DlgLb,LM_INSERTITEM,-1,Z('Erreur : '+Copy(EngErr,1,200)));
    End
     Else MsgBox(EngErr,MB_OK or MB_ERROR);
   End
   Else If(WasCmd=EC_LIST)and InDownload Then HfFillList;
  If(WasCmd=EC_LOAD)or(WasCmd=EC_DOWNLOAD)Then Begin
   If EngLoaded Then Begin
    ModelPath:=EngPath;
    IniWrite;
    ClearTranscript;
    Changed:=True;
   End;
  End;
  SetTitle;
  WasCmd:=EC_NONE;
  UpdateButtons;
  WinInvalidateRect(Client,0,0);
  Exit;
 End;
 { ligne d'etat }
 If(ShownInfo<>EngInfo)or(ShownProg<>ProgValue)or(ShownNPast<>EngNPast)or
   (ShownLoaded<>EngLoaded)or(LastBusy<>EngBusy)or(ShownNOut<>EngNOut)or
   ((EngBusy=EB_DOWN)and(ShownDl<>DlDone))or(ShownInfo<>EngInfo)or((EngBusy=EB_PROMPT)and(ShownPDone<>EngPDone))Then Begin
  If(LastBusy<>EngBusy)or(ShownLoaded<>EngLoaded)Then Begin
   UpdateButtons;
   If GenMsg>=0 Then InvFrom(MsgLine(GenMsg));
  End;
  If(EngBusy=EB_PROMPT)and(ShownPDone<>EngPDone)and(GenMsg>=0)Then InvFrom(MsgLine(GenMsg));
  ShownNOut:=EngNOut;ShownDl:=DlDone;ShownPDone:=EngPDone;
  ShownInfo:=EngInfo;ShownProg:=ProgValue;ShownNPast:=EngNPast;
  ShownLoaded:=EngLoaded;LastBusy:=EngBusy;
  InvStatus;
 End;
  If Changed Then InvTr;
End;

{ ------------------------------------------------------- zone client }

Function ClientProc(H,Msg,Mp1,Mp2:LongInt):LongInt;
Var
 Rc:Array[0..3]of LongInt;
Begin
 ClientProc:=0;
 Case Msg of
  WM_PAINT:Paint(H);
  WM_SIZE:Begin
   WinQueryWindowRect(H,LongInt(@Rc));
   CliW:=Rc[2];CliH:=Rc[3];
   If TrCols<>LastCols Then Relayout;
   If Follow Then ScrollEnd Else ClampTop;
   PlaceButtons;
   UpdateBars;
   WinInvalidateRect(H,0,0);
  End;
  WM_TIMER:Poll;
  WM_BUTTON1DOWN:Begin
   WinSetFocus(HWND_DESKTOP,H);
   ClientProc:=1;
  End;
  WM_VSCROLL:Begin
   Case Hi16(Mp2)of
    SB_LINEUP:Dec(TopLn);
    SB_LINEDOWN:Inc(TopLn);
    SB_PAGEUP:TopLn:=TopLn-Rows+1;
    SB_PAGEDOWN:TopLn:=TopLn+Rows-1;
    SB_SLIDERTRACK,SB_SLIDERPOSITION:TopLn:=S16(Mp2);
   End;
   ClampTop;
   Follow:=TopLn>=NLines-Rows;
   UpdateBars;InvTr;
  End;
  WM_CHAR:Begin
   If(Lo16(Mp1)and KC_KEYUP)=0 Then Begin
    If(Lo16(Mp1)and KC_ALT)<>0 Then Begin
     ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
     Exit;
    End;
    DoKey(Lo16(Mp1),Lo16(Mp2)and 255,Hi16(Mp2));
   End;
   ClientProc:=1;
  End;
  WM_INITMENU:
   Case Lo16(Mp1)of
    idFileM:MenuGray(idSaveChat,MsgCount=0);
    idEditM:Begin
     MenuGray(idCopyLast,MsgCount=0);
     MenuGray(idCopyAll,MsgCount=0);
     MenuGray(idClearMsg,InLen=0);
    End;
    idModelM:Begin
     MenuGray(idOpenModel,not EngFree_);
     MenuGray(idDownload,not EngFree_);
     MenuGray(idUnload,not EngFree_ or not EngLoaded);
     MenuGray(idModelInfo,not EngLoaded);
    End;
    idOptM:MenuCheck(idDateTime,PrmDateTime);
   End;
  WM_COMMAND:Command(Lo16(Mp1));
  WM_CLOSE:Begin
   If not EngFree_ Then Begin
    EngStop:=1;
    If MsgBox('Le moteur travaille encore. Quitter quand m'+#136+'me ?',
      MB_YESNO or MB_ICONQUESTION)<>MBID_YES Then Exit;
   End;
   IniWrite;
   WinPostMsg(H,WM_QUIT,0,0);
  End;
 Else ClientProc:=WinDefWindowProc(H,Msg,Mp1,Mp2);
 End;
End;

{ ---------------------------------------------------------- programme }

Function FileThere(Const S:String):Boolean;
Var
 H,N:LongInt;
Begin
 FileThere:=False;
 If S='' Then Exit;
 H:=-1;N:=1;
 If DosFindFirst(Z(S),LongInt(@H),$27,LongInt(@FindBuf),SizeOf(FindBuf),LongInt(@N),1)=0 Then Begin
  FileThere:=True;
  DosFindClose(H);
 End;
End;

Var
 Fl,Sw,Sh,W,H,Tid:LongInt;
 Arg:String;

BEGIN
 GetMem(Tr,SizeOf(TTrBuf));
 ClearTranscript;
 ParamsDefault;
 PrmDir:='C:\MODELES';
 PrmSys:='Tu es un assistant serviable. R'+#130+'ponds clairement et bri'+#138+
   'vement, dans la langue de la question.';
 PrmDateTime:=True;
 ModelPath:='';
 IniRead;
 EngRepo:=SugRepo[0];
 Follow:=True;
 InLen:=0;InCur:=0;LastInLen:=0;
 LastSeq:=0;LastBusy:=-1;ShownInfo:='';ShownProg:=-2;
 CliW:=600;CliH:=400;
 EngInfo:='Pr'+#136+'t.';
 Hab:=WinInitialize(0);
 Hmq:=WinCreateMsgQueue(Hab,0);
 WinRegisterClass(Hab,Z('AGENTIA'),LongInt(@ClientProc),0,0);
 WinRegisterClass(Hab,Z('AGFILE'),LongInt(@FileProc),0,0);
 WinRegisterClass(Hab,Z('AGHF'),LongInt(@HfProc),0,0);
 WinRegisterClass(Hab,Z('AGSIMPLE'),LongInt(@SimpleProc),0,0);
 Fl:=FCF_TITLEBAR or FCF_SYSMENU or FCF_SIZEBORDER or FCF_MINBUTTON or FCF_MAXBUTTON or
   FCF_TASKLIST or FCF_VERTSCROLL;
 Client:=0;
 Frame:=WinCreateStdWindow(HWND_DESKTOP,0,LongInt(@Fl),Z('AGENTIA'),Z2(AppTitle),0,0,0,
   LongInt(@Client));
 BuildMenu;
 BtnSend:=WinCreateWindow(Client,WC_BUTTON,Z('~Envoyer'),WS_VISIBLE or BS_PUSHBUTTON,
   0,0,92,28,Client,HWND_TOP,idSend,0,0);
 BtnStop:=WinCreateWindow(Client,WC_BUTTON,Z('~Arr'+#136+'ter'),WS_VISIBLE or BS_PUSHBUTTON,
   0,0,92,28,Client,HWND_TOP,idStop,0,0);
 Sw:=WinQuerySysValue(HWND_DESKTOP,20);Sh:=WinQuerySysValue(HWND_DESKTOP,21);
 W:=MinL(620,Sw);H:=MinL(440,Sh);
 WinSetWindowPos(Frame,HWND_TOP,(Sw-W)div 2,MaxL(0,(Sh-H)div 2),W,H,
   SWP_SIZE or SWP_MOVE or SWP_ZORDER or SWP_SHOW or SWP_ACTIVATE);
 UpdateButtons;
 { fil de calcul (pile de 1 Mo : grammaires et JSON recursifs) }
 Tid:=0;
 If DosCreateThread(LongInt(@Tid),LongInt(@EngThread),0,0,1048576)<>0 Then
  MsgBox('Impossible de cr'+#130+'er le fil de calcul.',MB_OK or MB_ERROR);
 WinStartTimer(Hab,Client,1,150);
 { modele de la ligne de commande, sinon le dernier utilise }
 Arg:='';
 If ParamCount>=1 Then Arg:=ParamStr(1);
 If(Arg<>'')and(Arg[1]='"')Then Arg:=Copy(Arg,2,Length(Arg)-2);
 If Arg<>'' Then ModelPath:=Arg;
 If FileThere(ModelPath)Then Begin
  EngPath:=ModelPath;
  PostCmd(EC_LOAD);
 End;
 WinSetActiveWindow(HWND_DESKTOP,Frame);
 WinSetFocus(HWND_DESKTOP,Client);
 While WinGetMsg(Hab,LongInt(@Qmsg),0,0,0)<>0 do WinDispatchMsg(Hab,LongInt(@Qmsg));
 WinDestroyWindow(Frame);
 Halt(0);
END.
