# ERREUR.PY - une exception non attrapee : la pile d'appels (traceback)
# s'affiche dans la Sortie ; un double-clic sur une ligne File "...",
# line N (ou Ctrl+F8) ouvre le fichier a cette ligne.


def diviser(a, b):
    return a / b


def moyenne(valeurs):
    return diviser(sum(valeurs), len(valeurs))


def rapport(groupes):
    for nom, valeurs in groupes.items():
        print(f"{nom} : {moyenne(valeurs):.2f}")


rapport({"lundi": [3, 5, 7], "mardi": [10, 20], "mercredi": []})
