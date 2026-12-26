# PAS.PY - programme a suivre pas a pas (menu Deboguer de Python Developer)
# F9 pose un point d'arret, F5 demarre, F8 passe a la ligne suivante,
# F7 entre dans une fonction ; la fenetre Variables montre les valeurs.


def carre(x):
    resultat = x * x
    return resultat


def somme_des_carres(n):
    total = 0
    for i in range(1, n + 1):
        total += carre(i)
    return total


notes = {"Ada": [15, 18], "Alan": [12, 14, 16]}
for nom, valeurs in notes.items():
    moyenne = sum(valeurs) / len(valeurs)
    print(nom, moyenne)
print("Somme des carrés de 1 à 5 :", somme_des_carres(5))
