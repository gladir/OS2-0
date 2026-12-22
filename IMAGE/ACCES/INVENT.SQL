-- Base de donnees : Inventaire
-- Inventaire de quincaillerie
-- Exemple de AccŠs (OS2-Zero) : ouvrir avec ACCES INVENT.SQL
--@BASE Inventaire

-- Table : Fournisseurs (Fournisseurs)
CREATE TABLE Fournisseurs (
  NoFournisseur AUTONUMBER PRIMARY KEY,
  Nom TEXT(40),
  Ville TEXT(30),
  Telephone TEXT(20),
  Actif BOOLEAN
);
INSERT INTO Fournisseurs VALUES (1, 'Quincaillerie Bor‚ale', 'Qu‚bec', '418-555-0201', 1);
INSERT INTO Fournisseurs VALUES (2, 'Outils Laurentides inc.', 'Saint-J‚r“me', '450-555-0202', 1);
INSERT INTO Fournisseurs VALUES (3, 'Electro-PiŠces', 'Longueuil', '450-555-0203', 0);
INSERT INTO Fournisseurs VALUES (4, 'Bois et Fer Gasp‚sie', 'Gasp‚', '418-555-0204', 1);

-- Table : Articles (Articles en stock)
CREATE TABLE Articles (
  NoArticle AUTONUMBER PRIMARY KEY,
  Code TEXT(10),
  Description TEXT(40),
  NoFournisseur LONG,
  Categorie TEXT(20),
  PrixUnitaire CURRENCY,
  Quantite LONG,
  SeuilMinimum LONG,
  Emplacement TEXT(6)
);
INSERT INTO Articles VALUES (1, 'MAR-16', 'Marteau 16 oz', 1, 'Outils', 18.95, 25, 10, 'A1');
INSERT INTO Articles VALUES (2, 'TOU-PH2', 'Tournevis Phillips no 2', 2, 'Outils', 6.49, 40, 15, 'A1');
INSERT INTO Articles VALUES (3, 'VIS-100', 'Vis … bois 1 1/4 (100)', 1, 'Quincaillerie', 7.99, 8, 20, 'B3');
INSERT INTO Articles VALUES (4, 'CLO-500', 'Clous 2 po (500 g)', 4, 'Quincaillerie', 5.25, 60, 20, 'B3');
INSERT INTO Articles VALUES (5, 'RUB-48', 'Ruban … mesurer 25 pi', 2, 'Outils', 14.5, 12, 5, 'A2');
INSERT INTO Articles VALUES (6, 'PER-18V', 'Perceuse sans fil 18 V', 2, 'Electrique', 129, 4, 3, 'C1');
INSERT INTO Articles VALUES (7, 'RAL-25', 'Rallonge 25 pi', 3, 'Electrique', 22.75, 0, 5, 'C2');
INSERT INTO Articles VALUES (8, 'GAN-L', 'Gants de travail (L)', 1, 'S‚curit‚', 9.95, 30, 10, 'D1');
INSERT INTO Articles VALUES (9, 'LUN-SEC', 'Lunettes de s‚curit‚', 1, 'S‚curit‚', 7.5, 3, 10, 'D1');
INSERT INTO Articles VALUES (10, 'PLA-2X4', 'Planche 2 x 4 x 8 pi', 4, 'Bois', 4.85, 150, 50, 'E1');
INSERT INTO Articles VALUES (11, 'CON-3/4', 'Contreplaqu‚ 3/4 po', 4, 'Bois', 54.9, 11, 10, 'E2');
INSERT INTO Articles VALUES (12, 'SCI-CIR', 'Scie circulaire 7 1/4', 2, 'Electrique', 149.99, 2, 2, 'C1');

-- Table : Mouvements (Entrees et sorties de stock)
CREATE TABLE Mouvements (
  NoMouvement AUTONUMBER PRIMARY KEY,
  NoArticle LONG,
  DateMvt DATE,
  TypeMvt TEXT(10),
  Quantite LONG,
  Note TEXT(40)
);
INSERT INTO Mouvements VALUES (1, 3, '2026-03-01', 'Sortie', -12, 'Chantier Dub‚');
INSERT INTO Mouvements VALUES (2, 6, '2026-03-02', 'Entr‚e', 4, 'Commande 1042');
INSERT INTO Mouvements VALUES (3, 7, '2026-03-03', 'Sortie', -5, 'Vente comptoir');
INSERT INTO Mouvements VALUES (4, 10, '2026-03-03', 'Entr‚e', 100, 'Commande 1043');
INSERT INTO Mouvements VALUES (5, 9, '2026-03-06', 'Sortie', -7, 'Chantier Dub‚');
INSERT INTO Mouvements VALUES (6, 1, '2026-03-07', 'Sortie', -2, 'Vente comptoir');
INSERT INTO Mouvements VALUES (7, 12, '2026-03-08', 'Sortie', -1, 'Location');

-- Relations, requetes, formulaires et etats (commentaires lus par Acces)
--@REL FournisseurArticles|Fournisseurs|NoFournisseur|Articles|NoFournisseur|1|1|0
--@REL ArticleMouvements|Articles|NoArticle|Mouvements|NoArticle|1|0|1
--@REQ ACommander
--@SQL SELECT Code, Description, Quantite, SeuilMinimum FROM Articles\r\nWHERE Quantite < SeuilMinimum\r\nORDER
--@SQL  BY Quantite
--@REQ OutilsElectriques
--@SQL SELECT Code, Description, PrixUnitaire FROM Articles WHERE Categorie = 'Electrique' ORDER BY PrixUni
--@SQL taire DESC
--@REQ Sorties
--@SQL SELECT NoArticle, DateMvt, Quantite, Note FROM Mouvements WHERE TypeMvt = 'Sortie' ORDER BY DateMvt
--@FRM FicheArticle|Articles
--@FRM FicheFournisseur|Fournisseurs
--@ETAT EtatDuStock|Articles
