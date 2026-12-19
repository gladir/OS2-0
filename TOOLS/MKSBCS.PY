#!/usr/bin/env python3
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKSBCS - outil hote : ecrit dans DLL/PMWIN.PAS et
#   DLL/PMGPI.PAS la moitie haute (octets 80h a FFh) des polices 8 x 16
#   des pages de codes 866 (cyrillique) et 864 (arabe), tiree de la police
#   GNU Unifont (fichier unifont.hex).
#
# Usage : python3 TOOLS/MKSBCS.PY <dossier de unifont.hex> [<racine du depot>]
#
# Le texte genere va entre les lignes
#   { --- debut des polices 866 et 864 (TOOLS/MKSBCS.PY) --- }
#   { --- fin des polices 866 et 864 --- }
# de chaque DLL (tableau SbFontL : 2 pages x 128 caracteres x 16 rangees,
# quatre rangees par LongInt, rangee 0 dans l'octet de poids faible).
# Les octets sans caractere dans la page (864 : 9Bh, 9Ch, 9Fh, A6h, A7h,
# FFh) restent vides ; un glyphe de 16 points de large (trait d'union
# conditionnel de la 864) est remplace par un trait d'union. Les lettres
# de la 866 sont mises en gras (traits de deux points, comme la police VGA
# de Presentation Manager) ; les caracteres de cadre B0h-DFh ne le sont pas.
#
# La police GNU Unifont est distribuee sous la licence SIL Open Font
# License 1.1 (ou GNU GPL 2+ avec l'exception des polices) ; la notice est
# rappelee dans le texte genere.
import sys, os

def load_unifont(d):
    u = {}
    for name in ('unifont.hex',):
        for l in open(os.path.join(d, name), encoding='ascii'):
            l = l.strip()
            if not l or ':' not in l:
                continue
            c, h = l.split(':')
            u[int(c, 16)] = h
    return u

def glyph(u, cp, b):
    try:
        ch = bytes([b]).decode(cp)
    except Exception:
        return [0] * 16
    h = u.get(ord(ch))
    if h is None:
        return [0] * 16
    if len(h) != 32:
        h = u.get(0x2D)
    return [int(h[i * 2:i * 2 + 2], 16) for i in range(16)]

def build(u):
    rows = []
    for cp in ('cp866', 'cp864'):
        for b in range(128, 256):
            g = glyph(u, cp, b)
            if cp == 'cp866' and b not in range(0xB0, 0xE0):
                # lettres cyrilliques en gras, comme la police VGA de PM
                # (traits de deux points) ; les cadres B0h-DFh restent tels quels
                g = [r | (r >> 1) for r in g]
            rows += g
    longs = []
    for i in range(0, len(rows), 4):
        v = rows[i] | (rows[i + 1] << 8) | (rows[i + 2] << 16) | (rows[i + 3] << 24)
        longs.append(v)
    return longs

BEGIN = '{ --- debut des polices 866 et 864 (TOOLS/MKSBCS.PY) --- }'
END = '{ --- fin des polices 866 et 864 --- }'

def gen(longs):
    out = [BEGIN,
           '{ Moitie haute (80h a FFh) des polices 8 x 16 des pages de codes 866',
           '  (cyrillique) et 864 (arabe, formes de presentation en ordre visuel),',
           '  tiree de GNU Unifont 15.1 (Unifont : SIL Open Font License 1.1, ou',
           '  GNU GPL 2+ avec l''exception des polices ; Roman Czyborra, Paul',
           '  Hardy et les contributeurs). Ecrit par TOOLS/MKSBCS.PY : ne pas',
           '  modifier a la main. Index : (page * 128 + octet - 128) * 4 + rangee',
           '  Div 4 ; page 0 : 866, page 1 : 864. }',
           'Const',
           '  SbFontL : Array[0..%d] Of LongInt = (' % (len(longs) - 1)]
    line = '    '
    for i, v in enumerate(longs):
        s = '$%08X' % v
        if i < len(longs) - 1:
            s += ','
        if len(line) + len(s) + 1 > 110:
            out.append(line.rstrip())
            line = '    '
        line += s + ' '
    out.append(line.rstrip() + ');')
    out.append(END)
    return '\n'.join(out) + '\n'

def patch(path, text):
    s = open(path, encoding='latin-1').read()
    a = s.find(BEGIN)
    b = s.find(END)
    if a < 0 or b < 0:
        print('MKSBCS : marques absentes dans', path)
        sys.exit(1)
    b += len(END) + 1
    s = s[:a] + text + s[b:]
    open(path, 'w', encoding='latin-1', newline='').write(s)
    print('MKSBCS :', path, 'mis a jour')

def main():
    if len(sys.argv) < 2:
        print('Usage : python3 TOOLS/MKSBCS.PY <dossier de unifont.hex> [<racine du depot>]')
        sys.exit(2)
    root = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), '..')
    u = load_unifont(sys.argv[1])
    text = gen(build(u))
    for f in ('DLL/PMWIN.PAS', 'DLL/PMGPI.PAS'):
        patch(os.path.join(root, f), text)

main()
