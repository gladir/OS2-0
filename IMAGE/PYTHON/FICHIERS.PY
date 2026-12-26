# FICHIERS.PY - ecrire et relire un fichier texte, lister un dossier
import os

nom = "NOTES.TXT"
with open(nom, "w") as f:
    for i in range(1, 6):
        f.write(f"Ligne {i} : {i * i}\n")

with open(nom) as f:
    lignes = f.readlines()
print(f"{nom} : {len(lignes)} lignes")
for ligne in lignes:
    print("  ", ligne.rstrip())

total = 0
for entree in sorted(os.listdir(".")):
    if entree.upper().endswith(".PY"):
        taille = os.path.getsize(entree)
        total += taille
        print(f"{entree:<14}{taille:>8} octets")
print(f"{'Total':<14}{total:>8} octets")
os.remove(nom)
