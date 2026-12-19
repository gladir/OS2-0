# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: CP864 - module des outils hotes MKCJKTX.PY et MKSHELTX.PY :
#   texte arabe (Unicode, ordre logique) -> octets de la page de codes 864
#   en ordre visuel, prets a etre affiches de gauche a droite par PMWIN.
#
# La page 864 ne contient que des formes de presentation (isolee,
# initiale, mediane, finale) : l'outil choisit la forme de chaque lettre
# selon ses voisines (lettres qui se lient des deux cotes, lettres qui ne
# se lient qu'a la precedente : alif, dal, dhal, ra, zay, waw, ta marbuta),
# forme les ligatures lam-alif, puis met le texte dans l'ordre visuel :
# les suites arabes sont inversees (lecture de droite a gauche), les
# suites latines et les chiffres gardent leur ordre, les parentheses des
# suites arabes sont retournees. Un ~ (lettre soulignee des menus) reste
# devant la lettre qu'il marque. Quand la page n'a pas la forme demandee,
# une forme voisine la remplace (mediane -> initiale, finale -> isolee...).
#
# Emploi : depuis un autre outil,
#   import importlib.machinery
#   cp864 = importlib.machinery.SourceFileLoader('cp864', '.../CP864.PY').load_module()
#   octets = cp864.visual(texte)
import unicodedata

# lettres qui ne se lient qu'a la lettre precedente (type R d'Unicode)
RJOIN = set('\u0622\u0623\u0624\u0625\u0627\u0629\u062F\u0630\u0631\u0632\u0648')
# lettres sans liaison
NJOIN = set('\u0621')
ALEFS = {'\u0622': 'ALEF WITH MADDA ABOVE', '\u0623': 'ALEF WITH HAMZA ABOVE',
         '\u0625': 'ALEF WITH HAMZA BELOW', '\u0627': 'ALEF'}
MIRROR = {'(': ')', ')': '(', '[': ']', ']': '[', '<': '>', '>': '<', '{': '}', '}': '{'}

# table Unicode -> octet de la page 864 (octets 80h a FFh ; les octets
# 00h a 7Fh sont l'ASCII)
ENC = {}
for _b in range(128, 256):
    try:
        ENC[bytes([_b]).decode('cp864')] = _b
    except UnicodeDecodeError:
        pass


def is_ar_letter(c):
    return '\u0621' <= c <= '\u064A' or c == '\u0640'


def dual(c):
    return is_ar_letter(c) and c not in RJOIN and c not in NJOIN


def joins_left(c):
    """la lettre se lie a la lettre suivante (a sa gauche)"""
    return dual(c) or c == '\u0640'


def pres(c, form):
    """forme de presentation de c (form : ISOLATED, INITIAL, MEDIAL,
    FINAL), ou forme voisine que la page 864 possede"""
    name = unicodedata.name(c)
    order = {'ISOLATED': ['ISOLATED', 'FINAL', 'INITIAL', 'MEDIAL'],
             'FINAL': ['FINAL', 'ISOLATED', 'MEDIAL', 'INITIAL'],
             'INITIAL': ['INITIAL', 'MEDIAL', 'ISOLATED', 'FINAL'],
             'MEDIAL': ['MEDIAL', 'INITIAL', 'FINAL', 'ISOLATED']}[form]
    for f in order:
        try:
            p = unicodedata.lookup(name + ' ' + f + ' FORM')
        except KeyError:
            continue
        if p in ENC:
            return p
    if c in ENC:
        return c
    if c == '\u0625':
        # alif hamza en dessous : absent de la page, alif simple
        return pres('\u0627', form)
    return '?'


def shape(s):
    """formes contextuelles (ordre logique) ; rend une liste de
    caracteres de presentation"""
    out = []
    i = 0
    n = len(s)
    while i < n:
        c = s[i]
        if not is_ar_letter(c):
            out.append(c)
            i += 1
            continue
        prev = s[i - 1] if i > 0 else ''
        jp = prev != '' and joins_left(prev)
        if c == '\u0644' and i + 1 < n and s[i + 1] in ALEFS:
            nm = 'ARABIC LIGATURE LAM WITH ' + ALEFS[s[i + 1]] + (' FINAL FORM' if jp else ' ISOLATED FORM')
            try:
                p = unicodedata.lookup(nm)
            except KeyError:
                p = ''
            if p not in ENC:
                # lam-alif hamza en dessous : absent de la page, lam-alif
                try:
                    p = unicodedata.lookup('ARABIC LIGATURE LAM WITH ALEF' + (' FINAL FORM' if jp else ' ISOLATED FORM'))
                except KeyError:
                    p = ''
            if p in ENC:
                out.append(p)
            else:
                out.append(pres(c, 'MEDIAL' if jp else 'INITIAL'))
                out.append(pres(s[i + 1], 'FINAL'))
            i += 2
            continue
        nxt = s[i + 1] if i + 1 < n else ''
        jn = joins_left(c) and nxt != '' and is_ar_letter(nxt) and nxt not in NJOIN
        if c in NJOIN:
            jp = False
        if jp and jn:
            f = 'MEDIAL'
        elif jp:
            f = 'FINAL'
        elif jn:
            f = 'INITIAL'
        else:
            f = 'ISOLATED'
        if c == '\u0640':
            out.append(c if c in ENC else '_')
        else:
            out.append(pres(c, f))
        i += 1
    return out


def kind(c):
    if c >= '\u0600' or c in ('\u060C', '\u061F', '\u061B'):
        return 'R'
    if c.isalnum() or c == '%':
        return 'L'
    return 'N'


def visual(s):
    """texte arabe (ordre logique) -> octets de la page 864 en ordre
    visuel (paragraphe de droite a gauche)"""
    # le ~ suit la lettre qu'il marque
    marks = set()
    t = ''
    for c in s:
        if c == '~':
            marks.add(len(t))
        else:
            t += c
    ch = shape(t)
    # un caractere de t donne un caractere de forme, sauf lam-alif (2 -> 1)
    idx = []
    j = 0
    i = 0
    while i < len(t):
        idx.append(i)
        if t[i] == '\u0644' and i + 1 < len(t) and t[i + 1] in ALEFS and j < len(ch) and \
           unicodedata.name(ch[j], '').startswith('ARABIC LIGATURE LAM'):
            i += 2
        else:
            i += 1
        j += 1
    ks = [kind(c) for c in ch]
    # neutres : direction des voisins s'ils sont les memes, sinon R
    n = len(ch)
    k = 0
    while k < n:
        if ks[k] != 'N':
            k += 1
            continue
        e = k
        while e < n and ks[e] == 'N':
            e += 1
        a = ks[k - 1] if k > 0 else 'R'
        b = ks[e] if e < n else 'R'
        d = 'L' if (a == 'L' and b == 'L') else 'R'
        for q in range(k, e):
            ks[q] = d
        k = e
    # inversion de l'ensemble, puis des suites L (qui retrouvent leur ordre)
    seq = list(range(n))[::-1]
    res = []
    q = 0
    while q < n:
        p = seq[q]
        if ks[p] == 'L':
            e = q
            while e < n and ks[seq[e]] == 'L':
                e += 1
            res += seq[q:e][::-1]
            q = e
        else:
            res.append(p)
            q += 1
    out = bytearray()
    for p in res:
        if idx[p] in marks:
            out.append(ord('~'))
        c = ch[p]
        if ks[p] == 'R' and c in MIRROR:
            c = MIRROR[c]
        if ord(c) < 128:
            out.append(ord(c))
        elif c in ENC:
            out.append(ENC[c])
        else:
            out.append(ord('?'))
    return bytes(out)


if __name__ == '__main__':
    import sys
    for a in sys.argv[1:]:
        print(visual(a).hex(' '))
