# BONJOUR.PY - premier programme Python
# Lancer : python BONJOUR.PY Marie Paul   (F5 dans Python Developer,
# Ctrl+F5 pour donner les arguments)
import sys
import os


def main(args):
    qui = " et ".join(args) if args else "le monde"
    print(f"Bonjour, {qui} !")
    print("Python", sys.version.split()[0], "sur", sys.platform)
    print("Répertoire courant :", os.getcwd())
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
