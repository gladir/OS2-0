# FIBO.PY - fonctions, recursion, memoisation et generateurs
from functools import lru_cache


def fib_iter(n):
    """n-ieme nombre de Fibonacci (boucle)."""
    a, b = 0, 1
    for _ in range(n):
        a, b = b, a + b
    return a


@lru_cache(maxsize=None)
def fib_rec(n):
    """n-ieme nombre de Fibonacci (recursion memorisee)."""
    if n < 2:
        return n
    return fib_rec(n - 1) + fib_rec(n - 2)


def suite(limite):
    """Generateur : les nombres de Fibonacci inferieurs a limite."""
    a, b = 0, 1
    while a < limite:
        yield a
        a, b = b, a + b


print("Boucle    :", [fib_iter(n) for n in range(15)])
print("Récursion :", [fib_rec(n) for n in range(15)])
print("Générateur:", list(suite(1000)))
print("fib(100)  =", fib_iter(100))
