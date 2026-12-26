# PREMIERS.PY - crible d'Eratosthene et mesure du temps
import time


def crible(n):
    est = [True] * (n + 1)
    est[0] = est[1] = False
    i = 2
    while i * i <= n:
        if est[i]:
            for j in range(i * i, n + 1, i):
                est[j] = False
        i += 1
    return [k for k in range(n + 1) if est[k]]


debut = time.time()
premiers = crible(20000)
duree = time.time() - debut
print(f"{len(premiers)} nombres premiers jusqu'à 20000")
print("Les 20 premiers :", premiers[:20])
print("Le dernier :", premiers[-1])
print(f"Durée : {duree:.3f} s")
