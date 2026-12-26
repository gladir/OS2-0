# MOTS.PY - dictionnaires, ensembles et comprehensions : compter les mots
texte = """Python est un langage de programmation. Python est simple,
lisible et puissant. Un programme Python se lit comme un texte."""

mots = [m.strip(".,").lower() for m in texte.split()]
compte = {}
for m in mots:
    compte[m] = compte.get(m, 0) + 1

print("Mots :", len(mots), "- différents :", len(set(mots)))
for mot, n in sorted(compte.items(), key=lambda p: (-p[1], p[0]))[:5]:
    print(f"{mot:<12} {'*' * n} {n}")

longueurs = {len(m) for m in mots}
print("Longueurs :", sorted(longueurs))
par_lettre = {}
for m in set(mots):
    par_lettre.setdefault(m[0], []).append(m)
print("Mots en p :", sorted(par_lettre.get("p", [])))
