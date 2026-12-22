-- Base de donnees : Ecole
-- Ecole primaire : eleves, matieres et notes
-- Exemple de AccŠs (OS2-Zero) : ouvrir avec ACCES ECOLE.SQL
--@BASE Ecole

-- Table : Classes (Groupes)
CREATE TABLE Classes (
  NoClasse AUTONUMBER PRIMARY KEY,
  Groupe TEXT(4),
  Titulaire TEXT(30),
  Local INTEGER,
  Places INTEGER
);
INSERT INTO Classes VALUES (1, '5A', 'Mme Caron', 12, 24);
INSERT INTO Classes VALUES (2, '6B', 'M. Lapointe', 14, 26);

-- Table : Eleves (Eleves inscrits)
CREATE TABLE Eleves (
  NoEleve AUTONUMBER PRIMARY KEY,
  Nom TEXT(30),
  Prenom TEXT(30),
  Naissance DATE,
  Groupe TEXT(4)
);
INSERT INTO Eleves VALUES (1, 'Fortin', 'Emile', '2014-05-12', '5A');
INSERT INTO Eleves VALUES (2, 'Gauthier', 'L‚a', '2014-09-30', '5A');
INSERT INTO Eleves VALUES (3, 'B‚rub‚', 'Thomas', '2014-02-03', '5A');
INSERT INTO Eleves VALUES (4, 'Ouellet', 'Chlo‚', '2013-11-21', '6B');
INSERT INTO Eleves VALUES (5, 'Paquette', 'Noah', '2013-07-08', '6B');
INSERT INTO Eleves VALUES (6, 'Simard', 'Rosalie', '2013-12-15', '6B');
INSERT INTO Eleves VALUES (7, 'Dub‚', 'William', '2014-04-27', '5A');
INSERT INTO Eleves VALUES (8, 'Lessard', 'Florence', '2013-03-19', '6B');

-- Table : Matieres (Matieres enseignees)
CREATE TABLE Matieres (
  NoMatiere AUTONUMBER PRIMARY KEY,
  Nom TEXT(30),
  Enseignant TEXT(30),
  Heures INTEGER
);
INSERT INTO Matieres VALUES (1, 'Fran‡ais', 'Mme Caron', 6);
INSERT INTO Matieres VALUES (2, 'Math‚matique', 'M. Lapointe', 5);
INSERT INTO Matieres VALUES (3, 'Sciences', 'Mme Nadeau', 3);
INSERT INTO Matieres VALUES (4, 'Anglais', 'Mr. Smith', 2);
INSERT INTO Matieres VALUES (5, 'Univers social', 'M. Lapointe', 2);

-- Table : Notes (Resultats par etape)
CREATE TABLE Notes (
  NoNote AUTONUMBER PRIMARY KEY,
  NoEleve LONG,
  NoMatiere LONG,
  Etape TEXT(10),
  Resultat INTEGER
);
INSERT INTO Notes VALUES (1, 1, 1, 'Etape 1', 90);
INSERT INTO Notes VALUES (2, 1, 2, 'Etape 1', 89);
INSERT INTO Notes VALUES (3, 1, 3, 'Etape 1', 91);
INSERT INTO Notes VALUES (4, 1, 4, 'Etape 1', 64);
INSERT INTO Notes VALUES (5, 2, 1, 'Etape 1', 94);
INSERT INTO Notes VALUES (6, 2, 2, 'Etape 1', 92);
INSERT INTO Notes VALUES (7, 2, 3, 'Etape 1', 84);
INSERT INTO Notes VALUES (8, 2, 4, 'Etape 1', 68);
INSERT INTO Notes VALUES (9, 3, 1, 'Etape 1', 82);
INSERT INTO Notes VALUES (10, 3, 2, 'Etape 1', 67);
INSERT INTO Notes VALUES (11, 3, 3, 'Etape 1', 78);
INSERT INTO Notes VALUES (12, 3, 4, 'Etape 1', 79);
INSERT INTO Notes VALUES (13, 4, 1, 'Etape 1', 93);
INSERT INTO Notes VALUES (14, 4, 2, 'Etape 1', 84);
INSERT INTO Notes VALUES (15, 4, 3, 'Etape 1', 93);
INSERT INTO Notes VALUES (16, 4, 4, 'Etape 1', 79);
INSERT INTO Notes VALUES (17, 5, 1, 'Etape 1', 88);
INSERT INTO Notes VALUES (18, 5, 2, 'Etape 1', 63);
INSERT INTO Notes VALUES (19, 5, 3, 'Etape 1', 86);
INSERT INTO Notes VALUES (20, 5, 4, 'Etape 1', 96);
INSERT INTO Notes VALUES (21, 6, 1, 'Etape 1', 98);
INSERT INTO Notes VALUES (22, 6, 2, 'Etape 1', 91);
INSERT INTO Notes VALUES (23, 6, 3, 'Etape 1', 74);
INSERT INTO Notes VALUES (24, 6, 4, 'Etape 1', 70);
INSERT INTO Notes VALUES (25, 7, 1, 'Etape 1', 74);
INSERT INTO Notes VALUES (26, 7, 2, 'Etape 1', 71);
INSERT INTO Notes VALUES (27, 7, 3, 'Etape 1', 81);
INSERT INTO Notes VALUES (28, 7, 4, 'Etape 1', 93);
INSERT INTO Notes VALUES (29, 8, 1, 'Etape 1', 72);
INSERT INTO Notes VALUES (30, 8, 2, 'Etape 1', 91);
INSERT INTO Notes VALUES (31, 8, 3, 'Etape 1', 63);
INSERT INTO Notes VALUES (32, 8, 4, 'Etape 1', 81);

-- Relations, requetes, formulaires et etats (commentaires lus par Acces)
--@REL EleveNotes|Eleves|NoEleve|Notes|NoEleve|1|1|1
--@REL MatiereNotes|Matieres|NoMatiere|Notes|NoMatiere|1|0|0
--@REL ClasseEleves|Classes|Groupe|Eleves|Groupe|0|0|0
--@REQ Groupe5A
--@SQL SELECT Prenom, Nom, Naissance FROM Eleves WHERE Groupe = '5A' ORDER BY Nom
--@REQ NotesSous70
--@SQL SELECT NoEleve, NoMatiere, Resultat FROM Notes\r\nWHERE Resultat < 70\r\nORDER BY Resultat
--@REQ Excellence
--@SQL SELECT NoEleve, NoMatiere, Resultat FROM Notes WHERE Resultat >= 90 ORDER BY Resultat DESC
--@FRM FicheEleve|Eleves
--@FRM SaisieNotes|Notes
--@ETAT ListeDesEleves|Eleves
--@ETAT Bulletin|Notes
