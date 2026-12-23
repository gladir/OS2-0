{ Bonjour le monde : le premier programme Pascal (WriteLn)

  Exemple 01 de Pascal Developer (C:\PASCAL).

  Un programme Pascal commence par l'en-tete Program, suivi du bloc
  principal Begin ... End. (avec un point final). WriteLn ecrit une
  ligne a l'ecran, Write ecrit sans passer a la ligne. Une apostrophe
  dans une chaine se double ('').

  Dans Pascal Developer : Alt+F9 compile, Ctrl+F9 compile au besoin puis
  execute. Un programme sans fenetre PM s'execute dans une fenetre OS/2
  et attend une touche a la fin. }

Program Bonjour;

Begin
  WriteLn('Bonjour le monde !');
  Write('Ceci est votre premier programme ');
  WriteLn('Pascal sous OS2-Zero.');
  WriteLn;
  { les lettres accentuees s'ecrivent par leur code (page de code 850) }
  WriteLn('Aujourd''hui, l'#130'l'#138've '#130'crit en Pascal.');
End.
