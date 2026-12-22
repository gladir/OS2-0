# Solution DEMO de Vitrine Studio

Cette solution montre ce que sait faire Vitrine Studio, l'environnement de
développement d'OS2-Zero. Ce sont de vrais fichiers de Visual Studio 2022 :

- **Bonjour** (`Bonjour.csproj`) : programme console C# ; il référence le
  projet Outils et c'est le projet de démarrage.
- **Outils** (`Outils.csproj`) : bibliothèque de classes C# (`Calcul.cs`,
  `Texte.cs`).
- **CppDemo** (`CppDemo.vcxproj`) : programme console C++ en deux unités de
  traduction (`Main.cpp`, `Formes.cpp`, `Formes.h`).
- **Documentation** : dossier de solution qui contient ce fichier.

## Essayer

1. Générer, Générer la solution (Ctrl+Maj+B) : Zero C# (C:\CSC.EXE) compile
   Bonjour avec les sources d'Outils, CPPC (C:\CPPC.EXE) compile CppDemo.
2. Déboguer, Démarrer sans débogage (Ctrl+F5) : Bonjour s'exécute dans une
   session OS/2 en fenêtre.
3. Clic droit sur CppDemo, Définir comme projet de démarrage, puis Ctrl+F5.
4. Git, Créer un dépôt Git : Zero Git (C:\GIT.EXE) suit la solution ; la
   fenêtre Modifications Git (Ctrl+Alt+G) indexe et valide.

Les trois projets sont dans le même répertoire (le CD d'OS2-Zero n'a qu'un
niveau de répertoires) : chaque projet C# donne la liste de ses sources
(`EnableDefaultItems` à `false`).
