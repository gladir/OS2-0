# CLASSES.PY - classes, heritage, proprietes et methodes speciales
import math


class Forme:
    """Classe de base : une forme nommee."""

    def __init__(self, nom):
        self.nom = nom

    def aire(self):
        raise NotImplementedError

    def __repr__(self):
        return f"{self.nom} (aire {self.aire():.2f})"

    def __lt__(self, autre):
        return self.aire() < autre.aire()


class Rectangle(Forme):
    def __init__(self, largeur, hauteur):
        super().__init__("Rectangle")
        self.largeur = largeur
        self.hauteur = hauteur

    def aire(self):
        return self.largeur * self.hauteur


class Cercle(Forme):
    def __init__(self, rayon):
        super().__init__("Cercle")
        self.rayon = rayon

    @property
    def diametre(self):
        return 2 * self.rayon

    def aire(self):
        return math.pi * self.rayon ** 2


formes = [Rectangle(3, 4), Cercle(1.5), Rectangle(1, 10), Cercle(2)]
for f in sorted(formes):
    print(f)
print("Diamètre du dernier cercle :", formes[-1].diametre)
print("Aire totale :", round(sum(f.aire() for f in formes), 3))
