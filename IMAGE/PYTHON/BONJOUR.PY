# BONJOUR.PY - premier programme Python
# Lancer : python BONJOUR.PY Marie Paul   (F5 dans Python Developer,
# Ctrl+F5 pour donner les arguments)
import sys
import os


def main(args):
    qui = " et ".join(args) if args else "le monde"
    print(f"Bonjour, {qui} !")
    # sys.platform vaut "win32" sous OS2-Zero (sa bibliotheque standard
    # suit les chemins de Windows et d'OS/2) : afficher le vrai systeme
    systeme = "OS2-Zero" if "[OS2PC]" in sys.version else sys.platform
    print("Python", sys.version.split()[0], "sur", systeme)
    print("Répertoire courant :", os.getcwd())
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
