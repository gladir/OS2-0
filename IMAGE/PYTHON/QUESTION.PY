# QUESTION.PY - input() lit la zone Entree de la fenetre Sortie
import random

nom = input("Votre nom ? ")
print(f"Bonjour {nom} ! Devinez un nombre entre 1 et 20.")
secret = random.randint(1, 20)
essais = 0
while True:
    texte = input("Votre proposition ? ")
    if not texte.strip().isdigit():
        print("Un nombre, s'il vous plaît.")
        continue
    essais += 1
    n = int(texte)
    if n < secret:
        print("Plus grand.")
    elif n > secret:
        print("Plus petit.")
    else:
        print(f"Bravo {nom}, trouvé en {essais} essai(s) !")
        break
