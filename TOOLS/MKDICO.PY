# MKDICO.PY - fabrique le dictionnaire du jeu Maitre des mots (MAITMOTS.PAS),
# ecrit directement dans le source (pas de fichier inclus : le bloc entre les
# lignes "{ --- Dictionnaire : debut ..." et "{ --- Dictionnaire : fin ..."
# est remplace).
#
#   python3 TOOLS/MKDICO.PY chemin/index.json MAITMOTS.PAS
#
# La liste de mots est "an-array-of-french-words" de Zeke Sikelianos (licence
# MIT, environ 336 000 mots francais, derivee de la liste du jeu Letterpress) :
# "npm pack an-array-of-french-words" puis extraire package/index.json. Elle
# n'est pas copiee dans le depot : seul le graphe compact (DAWG) est ecrit
# dans MAITMOTS.PAS.
#
# Traitement :
#   - les accents sont retires (E pour e accent aigu, grave, circonflexe...),
#     oe et ae lies deviennent OE et AE, tout est mis en majuscules ;
#   - seuls les mots de 2 a 15 lettres de A a Z sont gardes (pas de trait
#     d'union, d'apostrophe ni d'espace) ;
#   - les abreviations sont retirees : mots de 2 ou 3 lettres sans voyelle
#     (CC, CF, KG, KM, MG, MS, DL...).
# Le graphe des mots (DAWG minimal, algorithme incremental de Daciuk) est
# ecrit sous la forme d'un tableau d'aretes : chaque noeud est une suite
# d'aretes consecutives, triees par lettre. Une arete tient en 24 bits :
#   bits 0-4   lettre (1 = A ... 26 = Z)
#   bit 5      fin de mot (le chemin jusqu'a cette arete forme un mot)
#   bit 6      derniere arete du noeud
#   bits 7-23  indice de la premiere arete du noeud fils (0 : aucun fils)
# L'arete 0 n'est pas utilisee ; le noeud racine commence a l'arete 1.
# Les 24 bits deviennent 4 caracteres de 6 bits (de '0' = 0 a 'o' = 63, sans
# apostrophe), 63 aretes (252 caracteres) par chaine constante.
# Le source contient deja le resultat : la construction (BUILD.sh, BUILD.BAT)
# n'a pas besoin de Python.
import sys, json, unicodedata, collections

src, dst = sys.argv[1], sys.argv[2]
BEGIN = '{ --- Dictionnaire : debut (bloc ecrit par TOOLS/MKDICO.PY, ne pas modifier a la main) --- }'
END = '{ --- Dictionnaire : fin --- }'


def norm(s):
    s = unicodedata.normalize('NFD', s.lower())
    s = ''.join(c for c in s if unicodedata.category(c) != 'Mn')
    s = s.replace('œ', 'oe').replace('æ', 'ae')
    return s.upper()


words = set()
for x in json.load(open(src, encoding='utf-8')):
    n = norm(x)
    if not (n.isascii() and n.isalpha() and 2 <= len(n) <= 15):
        continue
    if len(n) <= 3 and not any(c in 'AEIOUY' for c in n):
        continue
    words.add(n)
words = sorted(words)


class Node:
    __slots__ = ('e', 't')

    def __init__(self):
        self.e = {}
        self.t = False


reg = {}
root = Node()
unchecked = []
prev = ''


def key(n):
    return (n.t, tuple(sorted((c, id(ch)) for c, ch in n.e.items())))


def minimize(down):
    while len(unchecked) > down:
        p, c, ch = unchecked.pop()
        k = key(ch)
        if k in reg:
            p.e[c] = reg[k]
        else:
            reg[k] = ch


for w in words:
    cp = 0
    while cp < min(len(w), len(prev)) and w[cp] == prev[cp]:
        cp += 1
    minimize(cp)
    node = unchecked[-1][2] if unchecked else root
    for c in w[cp:]:
        nn = Node()
        node.e[c] = nn
        unchecked.append((node, c, nn))
        node = nn
    node.t = True
    prev = w
minimize(0)

# numerotation : chaque noeud qui a des aretes recoit un bloc d'aretes
first = {}
order = []
nxt = 1
queue = collections.deque([root])
first[id(root)] = 1
nxt = 1 + len(root.e)
order.append(root)
while queue:
    n = queue.popleft()
    for c in sorted(n.e):
        ch = n.e[c]
        if ch.e and id(ch) not in first:
            first[id(ch)] = nxt
            nxt += len(ch.e)
            order.append(ch)
            queue.append(ch)
nedge = nxt
edges = [0] * nedge
for n in order:
    b = first[id(n)]
    ks = sorted(n.e)
    for i, c in enumerate(ks):
        ch = n.e[c]
        v = ord(c) - 64
        if ch.t:
            v |= 32
        if i == len(ks) - 1:
            v |= 64
        if ch.e:
            v |= first[id(ch)] << 7
        edges[b + i] = v
assert nedge < (1 << 17)

# verification : relire tous les mots
def walk(w):
    e = 1
    for i, c in enumerate(w):
        L = ord(c) - 64
        while True:
            v = edges[e]
            if v & 31 == L:
                break
            if v & 64:
                return False
            e += 1
        if i == len(w) - 1:
            return bool(v & 32)
        e = v >> 7
        if e == 0:
            return False
    return False


for w in words[::997]:
    assert walk(w), w
assert not walk('XQZW')

ALPHA = ''.join(chr(48 + i) for i in range(64))
assert "'" not in ALPHA
chars = []
for v in edges:
    chars.append(ALPHA[v & 63])
    chars.append(ALPHA[(v >> 6) & 63])
    chars.append(ALPHA[(v >> 12) & 63])
    chars.append(ALPHA[(v >> 18) & 63])
text = ''.join(chars)
per = 252
parts = [text[i:i + per] for i in range(0, len(text), per)]

out = [BEGIN,
       '{ ' + str(len(words)) + ' mots de 2 a 15 lettres ; DAWG de ' + str(len(order)) + ' noeuds et ' +
       str(nedge - 1) + ' aretes }',
       'Const',
       '  NDicoWords = ' + str(len(words)) + ';',
       '  NEdges = ' + str(nedge) + ';',
       '  NDicoStr = ' + str(len(parts)) + ';',
       '  DicoStr : Array[0..' + str(len(parts) - 1) + '] Of String[' + str(per) + '] = (']
for i, p in enumerate(parts):
    out.append("    '" + p + "'" + (',' if i < len(parts) - 1 else ');'))
out.append(END)

s = open(dst, encoding='ascii').read()
a = s.index(BEGIN)
b = s.index(END) + len(END)
s = s[:a] + '\n'.join(out) + s[b:]
open(dst, 'w', encoding='ascii', newline='\n').write(s)
print(len(words), 'mots,', len(order), 'noeuds,', nedge - 1, 'aretes,', len(parts), 'chaines')
