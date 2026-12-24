#!/usr/bin/env python3
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKSBCS - outil hote : ecrit dans DLL/PMWIN.PAS et
#   DLL/PMGPI.PAS la moitie haute (octets 80h a FFh) des polices 8 x 16
#   des pages de codes 866 (cyrillique), 864 (arabe), 852 (Europe
#   centrale : roumain) et 850 (Europe de l'Ouest : portugais, danois...),
#   tiree de la police GNU Unifont (fichier
#   unifont.hex).
#
# Usage : python3 TOOLS/MKSBCS.PY <dossier de unifont.hex> [<racine du depot>]
#
# Le texte genere va entre les lignes
#   { --- debut des polices 866 et 864 (TOOLS/MKSBCS.PY) --- }
#   { --- fin des polices 866 et 864 --- }
# de chaque DLL (tableau SbFontL : 4 pages x 128 caracteres x 16 rangees,
# quatre rangees par LongInt, rangee 0 dans l'octet de poids faible).
# Les octets sans caractere dans la page (864 : 9Bh, 9Ch, 9Fh, A6h, A7h,
# FFh) restent vides ; un glyphe de 16 points de large (trait d'union
# conditionnel de la 864) est remplace par un trait d'union. Les lettres
# de la 866 sont mises en gras (traits de deux points, comme la police VGA
# de Presentation Manager) ; les caracteres de cadre B0h-DFh ne le sont pas.
# Page 852 : un caractere qui a la meme place dans les pages 437 et 850
# (e accent aigu, u trema, cadres...) est pris dans la police du systeme
# (tableau Sb852Map : octet de la police du systeme, 0 = glyphe de
# SbFontL) ; les autres (a breve, s et t cedille...) viennent de Unifont,
# en gras.
# Page 850 (nouveau) : la police du systeme est celle du VGA, en page 437 ;
# les lettres de la 850 absentes de la 437 (a et o tilde, o barre,
# majuscules accentuees...) viennent de Unifont, en gras (page 3 de
# SbFontL), les autres de la police du systeme (tableau Sb850Map, comme
# Sb852Map). PMWIN ne s'en sert que pour une file de messages dont la page
# a ete choisie par WinSetCp(..., 850) (bureau, LaunchPad, installation).
#
# Pages ajoutees (nouveau, 2026-12) : 857 (turc), 869 (grec), 862
# (hebreu), 874 (thai), 921 (lituanien), 1125 (ukrainien), 1048 (kazakh),
# 1258 (vietnamien) et 1006 (ourdou) : pages 4 a 12 de SbFontL, en gras
# sauf l'ourdou ; un caractere de la page 437 vient de la police du
# systeme (SbNewMap). SbZwMap marque les octets sans largeur (voyelles et
# tons du thai, tons du vietnamien), poses sur la cellule precedente ;
# VnKey et VnFontL donnent les lettres vietnamiennes precomposees (base +
# ton) qui n'ont pas d'octet dans la page 1258. L'outil ecrit aussi dans
# DLL/DOSCALLS.PAS (entre les lignes "debut/fin des majuscules des pages")
# la table des majuscules de ces pages (DosMapCase).
#
# Page ajoutee par la demande 162 : 853 (Latin-3, maltais : c, g, z
# pointes, h barre), page 13 de SbFontL, en gras comme les autres ; Python
# ne connait pas cette page : son codec 'cp853' est declare par
# TOOLS/CP853.PY.
#
# La police GNU Unifont est distribuee sous la licence SIL Open Font
# License 1.1 (ou GNU GPL 2+ avec l'exception des polices) ; la notice est
# rappelee dans le texte genere.
import sys, os, importlib.machinery

# page 853 (Latin-3) : codec 'cp853' declare par CP853.PY
importlib.machinery.SourceFileLoader('cp853', os.path.join(os.path.dirname(os.path.abspath(__file__)),
                                                           'CP853.PY')).load_module()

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

# pages ajoutees en 2026-12 (pages 4 a 12 de SbFontL) et par la demande
# 162 (page 13 : 853, maltais) : page, codec
# Python, glyphes en gras ; un caractere present dans la page 437 est
# pris dans la police du systeme (tableau SbNewMap : octet de la police du
# systeme, 0 = glyphe de SbFontL)
NEWPAGES = [(857, 'cp857', True), (869, 'cp869', True), (862, 'cp862', True), (874, 'cp874', True),
            (921, 'iso8859_13', True), (1125, 'cp1125', True), (1048, 'kz1048', True),
            (1258, 'cp1258', True), (1006, 'cp1006', False), (853, 'cp853', True)]
# octets sans largeur (marques posees sur le caractere precedent) :
# voyelles et tons du thai (874), tons du vietnamien (1258)
ZW874 = [0xD1] + list(range(0xD4, 0xDB)) + list(range(0xE7, 0xEF))
ZW1258 = [0xCC, 0xD2, 0xDE, 0xEC, 0xF2]


def bold(g):
    return [r | (r >> 1) for r in g]


def build(u):
    rows = []
    for cp in ('cp866', 'cp864', 'cp852', 'cp850'):
        for b in range(128, 256):
            g = glyph(u, cp, b)
            if cp == 'cp852':
                g = [r | (r >> 1) for r in g] if map852(b) == 0 else [0] * 16
            elif cp == 'cp850':
                g = [r | (r >> 1) for r in g] if map850(b) == 0 else [0] * 16
            elif cp == 'cp866' and b not in range(0xB0, 0xE0):
                # lettres cyrilliques en gras, comme la police VGA de PM
                # (traits de deux points) ; les cadres B0h-DFh restent tels quels
                g = [r | (r >> 1) for r in g]
            rows += g
    for pg, cd, bd in NEWPAGES:
        for b in range(128, 256):
            if mapnew(cd, b) != 0:
                rows += [0] * 16
                continue
            g = glyph(u, cd, b)
            if bd:
                g = bold(g)
            rows += g
    return longs_of(rows)


def longs_of(rows):
    longs = []
    for i in range(0, len(rows), 4):
        v = rows[i] | (rows[i + 1] << 8) | (rows[i + 2] << 16) | (rows[i + 3] << 24)
        longs.append(v)
    return longs


def mapnew(cd, b):
    """octet de la police du systeme (page 437) pour l'octet b de la page,
    ou 0 s'il faut le glyphe de Unifont"""
    try:
        ch = bytes([b]).decode(cd)
    except Exception:
        return 0
    if cd == 'cp874' and b in ZW874 or cd == 'cp1258' and b in ZW1258:
        return 0
    try:
        return ch.encode('cp437')[0]
    except Exception:
        return 0


def vn_composites(u):
    """lettres vietnamiennes base + ton absentes de la page 1258 : (octet de
    base, octet du ton, glyphe precompose de Unifont, en gras)"""
    import unicodedata
    tones = {0xCC: '\u0300', 0xEC: '\u0301', 0xDE: '\u0303', 0xD2: '\u0309', 0xF2: '\u0323'}
    res = []
    for b in range(0x41, 0x100):
        try:
            base = bytes([b]).decode('cp1258')
        except Exception:
            continue
        if unicodedata.normalize('NFD', base)[0] not in 'aeiouyAEIOUY':
            continue
        for t, m in sorted(tones.items()):
            c = unicodedata.normalize('NFC', base + m)
            if len(c) != 1:
                continue
            try:
                c.encode('cp1258')
                continue
            except UnicodeEncodeError:
                pass
            h = u.get(ord(c))
            if h is None or len(h) != 32:
                continue
            res.append((b, t, bold([int(h[i * 2:i * 2 + 2], 16) for i in range(16)])))
    return res


def map850(b):
    """octet de la police du systeme (page 437) pour l'octet b de la page
    850, ou 0 s'il faut le glyphe de Unifont"""
    ch = bytes([b]).decode('cp850')
    try:
        return ch.encode('cp437')[0]
    except Exception:
        return 0

def map852(b):
    """octet de la police du systeme (pages 437 et 850) pour l'octet b de
    la page 852, ou 0 s'il faut le glyphe de Unifont"""
    ch = bytes([b]).decode('cp852')
    try:
        q = ch.encode('cp437')[0]
        if ch.encode('cp850')[0] == q:
            return q
    except Exception:
        pass
    return 0

BEGIN = '{ --- debut des polices 866 et 864 (TOOLS/MKSBCS.PY) --- }'
END = '{ --- fin des polices 866 et 864 --- }'

def arr(out, name, vals, typ, fmt, per=16):
    out.append('  %s : Array[0..%d] Of %s = (' % (name, len(vals) - 1, typ))
    for i in range(0, len(vals), per):
        out.append('    ' + ', '.join(fmt % x for x in vals[i:i + per]) + (',' if i + per < len(vals) else ');'))


def gen(longs, vn):
    out = [BEGIN,
           '{ Moitie haute (80h a FFh) des polices 8 x 16 des pages de codes 866',
           '  (cyrillique) et 864 (arabe, formes de presentation en ordre visuel),',
           '  tiree de GNU Unifont 15.1 (Unifont : SIL Open Font License 1.1, ou',
           '  GNU GPL 2+ avec l''exception des polices ; Roman Czyborra, Paul',
           '  Hardy et les contributeurs). Ecrit par TOOLS/MKSBCS.PY : ne pas',
           '  modifier a la main. Index : (page * 128 + octet - 128) * 4 + rangee',
           '  Div 4 ; page 0 : 866, page 1 : 864, page 2 : 852 (Sb852Map : octet',
           '  de la police du systeme pour un caractere commun aux pages 437 et',
           '  850, 0 = glyphe de la page 2), page 3 : 850 (Sb850Map : octet de la',
           '  police du systeme, en page 437, 0 = glyphe de la page 3).',
           '  Pages 4 a 12 (nouveau) : 857 (turc), 869 (grec), 862 (hebreu, ordre',
           '  visuel), 874 (thai), 921 (lituanien), 1125 (ukrainien), 1048',
           '  (kazakh), 1258 (vietnamien) et 1006 (ourdou, formes de presentation',
           '  en ordre visuel) ; page 13 (demande 162) : 853 (Latin-3, maltais) ;',
           '  SbNewMap : octet de la police du systeme (page',
           '  437) pour un caractere de la page 437, 0 = glyphe de SbFontL.',
           '  SbZwMap : 1 pour un octet sans largeur, pose sur la cellule',
           '  precedente (0..127 : page 874, voyelles et tons du thai ; 128..255 :',
           '  page 1258, tons du vietnamien). VnKey, VnFontL : lettre de base',
           '  (octet de la page 1258) * 256 + ton -> glyphe precompose (VnN',
           '  glyphes de 8 x 16, quatre rangees par LongInt). }',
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
    m = [map852(b) for b in range(128, 256)]
    out.append('  Sb852Map : Array[0..127] Of Byte = (')
    for i in range(0, 128, 16):
        out.append('    ' + ', '.join('$%02X' % x for x in m[i:i + 16]) + (',' if i < 112 else ');'))
    m = [map850(b) for b in range(128, 256)]
    out.append('  Sb850Map : Array[0..127] Of Byte = (')
    for i in range(0, 128, 16):
        out.append('    ' + ', '.join('$%02X' % x for x in m[i:i + 16]) + (',' if i < 112 else ');'))
    m = []
    for pg, cd, bd in NEWPAGES:
        m += [mapnew(cd, b) for b in range(128, 256)]
    arr(out, 'SbNewMap', m, 'Byte', '$%02X')
    arr(out, 'SbNewCp', [pg for pg, cd, bd in NEWPAGES], 'LongInt', '%d')
    z = [1 if (b + 128) in ZW874 else 0 for b in range(128)] + [1 if (b + 128) in ZW1258 else 0 for b in range(128)]
    arr(out, 'SbZwMap', z, 'Byte', '%d', 32)
    out.append('  VnN = %d;' % len(vn))
    arr(out, 'VnKey', [b * 256 + t for b, t, g in vn], 'LongInt', '$%04X', 12)
    rows = []
    for b, t, g in vn:
        rows += g
    arr(out, 'VnFontL', longs_of(rows), 'LongInt', '$%08X', 8)
    out.append(END)
    return '\n'.join(out) + '\n'


UBEGIN = '{ --- debut des majuscules des pages (TOOLS/MKSBCS.PY) --- }'
UEND = '{ --- fin des majuscules des pages --- }'


def gen_upper():
    """DOSCALLS : majuscule de chaque octet 80h-FFh des pages ajoutees"""
    out = [UBEGIN,
           '{ Pages ajoutees en 2026-12 (UpNewCp) et majuscule de chaque octet',
           '  80h a FFh (UpNewTab[page * 128 + octet - 128]), tirees des tables',
           '  Unicode de Python. Ecrit par TOOLS/MKSBCS.PY : ne pas modifier a la',
           '  main. Les pages ISCII (57002 a 57011, ecritures de l''Inde) n''ont',
           '  pas de majuscules. }',
           'Const',
           '  UpNewN = %d;' % len(NEWPAGES)]
    arr(out, 'UpNewCp', [pg for pg, cd, bd in NEWPAGES], 'LongInt', '%d')
    m = []
    for pg, cd, bd in NEWPAGES:
        for b in range(128, 256):
            r = b
            try:
                ch = bytes([b]).decode(cd)
                up = ch.upper()
                if len(up) == 1 and up != ch:
                    r = up.encode(cd)[0]
            except Exception:
                pass
            if pg == 857 and b == 0x8D:
                r = ord('I')          # i sans point -> I
            m.append(r)
    arr(out, 'UpNewTab', m, 'Byte', '$%02X')
    out.append(UEND)
    return '\n'.join(out) + '\n'


def patch(path, text, begin=BEGIN, end=END):
    s = open(path, encoding='latin-1').read()
    a = s.find(begin)
    b = s.find(end)
    if a < 0 or b < 0:
        print('MKSBCS : marques absentes dans', path)
        sys.exit(1)
    b += len(end) + 1
    s = s[:a] + text + s[b:]
    open(path, 'w', encoding='latin-1', newline='').write(s)
    print('MKSBCS :', path, 'mis a jour')

def main():
    if len(sys.argv) < 2:
        print('Usage : python3 TOOLS/MKSBCS.PY <dossier de unifont.hex> [<racine du depot>]')
        sys.exit(2)
    root = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(__file__), '..')
    u = load_unifont(sys.argv[1])
    text = gen(build(u), vn_composites(u))
    for f in ('DLL/PMWIN.PAS', 'DLL/PMGPI.PAS'):
        patch(os.path.join(root, f), text)
    patch(os.path.join(root, 'DLL/DOSCALLS.PAS'), gen_upper(), UBEGIN, UEND)

main()
