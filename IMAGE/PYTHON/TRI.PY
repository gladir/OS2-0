# TRI.PY - trois algorithmes de tri, compares au tri integre
import random


def tri_bulles(t):
    t = list(t)
    for fin in range(len(t) - 1, 0, -1):
        for i in range(fin):
            if t[i] > t[i + 1]:
                t[i], t[i + 1] = t[i + 1], t[i]
    return t


def tri_insertion(t):
    t = list(t)
    for i in range(1, len(t)):
        v = t[i]
        j = i - 1
        while j >= 0 and t[j] > v:
            t[j + 1] = t[j]
            j -= 1
        t[j + 1] = v
    return t


def tri_fusion(t):
    if len(t) <= 1:
        return list(t)
    m = len(t) // 2
    a, b = tri_fusion(t[:m]), tri_fusion(t[m:])
    r = []
    while a and b:
        r.append(a.pop(0) if a[0] <= b[0] else b.pop(0))
    return r + a + b


donnees = [random.randint(0, 99) for _ in range(15)]
print("Données   :", donnees)
for f in (tri_bulles, tri_insertion, tri_fusion):
    r = f(donnees)
    print(f"{f.__name__:<14}", r, "ok" if r == sorted(donnees) else "ERREUR")
