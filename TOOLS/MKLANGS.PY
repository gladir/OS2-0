#!/usr/bin/env python3
# -*- coding: utf-8 -*-
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKLANGS - outil hote : ecrit dans INSTALL.PAS, PMSHELL.PAS
#   et LAUNCHPAD.PAS les tables des 49 langues et les textes des 32
#   langues ajoutees en 2026-12 (Bengali a Vietnamien) et des deux de la
#   demande 162 (irlandais, maltais).
#
# Usage : python3 TOOLS/MKLANGS.PY            (ecrit les trois sources)
#         python3 TOOLS/MKLANGS.PY --ref [XX] (liste des textes a traduire,
#                                              avec leur cle ; XX : seulement
#                                              ceux qui manquent a la langue XX)
#
# Les traductions sont dans TOOLS/TRAD/<code>.TXT (UTF-8), une ligne par
# texte "cle<TAB>traduction" sous trois sections :
#   [INSTALL]    textes de l'assistant d'installation ; cle du texte
#                anglais (premier element de la table T de MKCJKTX.PY) ;
#                un % est une partie variable (nom de langue, de systeme
#                de fichiers...), reprise a sa place dans la traduction ;
#   [BUREAU]     textes du bureau ; cle du texte francais (table T de
#                MKSHELTX.PY) ;
#   [LAUNCHPAD]  textes propres au LaunchPad (table TL de MKSHELTX.PY).
# La cle est calculee par LANGUES.cle (CRC-32 de l'UTF-8, 24 bits, 6 chiffres hexadecimaux). Un
# texte sans traduction est affiche en anglais.
#
# Ecrit entre les lignes
#   { --- debut des trente-deux langues (TOOLS/MKLANGS.PY) --- }
#   { --- fin des trente-deux langues --- }
# de chaque source :
#   - les tables Lx* des 49 langues (code de SET LANGUAGE=, codes aussi
#     reconnus, page de codes, pays, ecriture de droite a gauche, nom en
#     lettres latines, nom dans sa propre ecriture et sa page de codes,
#     ordre de la liste des langues) ;
#   - INSTALL.PAS : NxIdx (numero d'un texte anglais) et NxText (texte
#     dans la langue Lg, 15 a 48) ;
#   - PMSHELL.PAS et LAUNCHPAD.PAS : NtGet (texte K de TrIdx dans la
#     langue Lg, 15 a 48).
# Les lignes de debut et de fin gardent leur texte ("trente-deux
# langues") : elles reperent la partie ecrite dans les sources.
# Les textes sont mis bout a bout (chacun precede de sa longueur) dans un
# tableau de chaines de 254 octets (le runtime d'OS2PC ne copie pas plus
# de 254 caracteres), en octets de la page de codes de la
# langue (ordre visuel pour l'hebreu et l'ourdou, ISCII pour les
# ecritures de l'Inde) : le source reste en ASCII et la construction n'a
# pas besoin de Python.
import os, re, sys, ast, importlib.machinery

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..')
lg = importlib.machinery.SourceFileLoader('langues', os.path.join(HERE, 'LANGUES.PY')).load_module()

BEGIN = '{ --- debut des trente-deux langues (TOOLS/MKLANGS.PY) --- }'
END = '{ --- fin des trente-deux langues --- }'


def table(path, start, stop):
    s = open(path, encoding='utf-8').read()
    a = s.index(start)
    a = s.index('[', a)
    b = s.index(stop, a)
    return ast.literal_eval(s[a:b].strip())


T_INS = [r[0] for r in table(os.path.join(HERE, 'MKCJKTX.PY'), '\nT = [', '\n# anglais -> (russe, arabe)')]
T_DESK = table(os.path.join(HERE, 'MKSHELTX.PY'), '\nT = [', '# --- fin de la table ---')
T_LP = table(os.path.join(HERE, 'MKSHELTX.PY'), '\nTL = [', '# --- fin de la table du LaunchPad ---')


def same_everywhere(row):
    """nom propre : meme texte dans les quinze langues"""
    return all(x == row[0] for x in row[1:12])


def ev(e):
    r = ''
    for t in re.findall(r"'(?:[^']|'')*'|#\$[0-9A-Fa-f]+|#\d+", e):
        if t.startswith("'"):
            r += t[1:-1].replace("''", "'")
        elif t.startswith('#$'):
            r += chr(int(t[2:], 16))
        else:
            r += chr(int(t[1:]))
    return r


def lp_rows():
    """meme choix de textes que MKSHELTX.PY pour LAUNCHPAD.PAS"""
    src = open(os.path.join(ROOT, 'LAUNCHPAD.PAS'), encoding='latin-1').read()
    a = src.index('{ --- debut des traductions du bureau (TOOLS/MKSHELTX.PY) --- }')
    b = src.index('{ --- fin des traductions du bureau --- }')
    src = src[:a] + src[b:]
    lits = set()
    for m in re.finditer(r"(?:'(?:[^']|'')*'|#\$?[0-9A-Fa-f]+)+", src):
        lits.add(ev(m.group(0)))
    return [('B', r) for r in T_DESK if r[0].encode('cp850').decode('latin-1') in lits] + [('L', r) for r in T_LP]


def pas(s):
    return "'" + s.replace("'", "''") + "'"


def lit(b):
    return lg.lit(b, '\n    + ')


# ---------------------------------------------------------------------
# ordre de la liste des langues : ecritures latines (par nom latin), grec,
# cyrillique, hebreu, arabe, ecritures de l'Inde, thai, chinois, japonais,
# coreen
# ---------------------------------------------------------------------
def group(l):
    cp = l['cp']
    if cp in (850, 852, 853, 857, 921, 1258):
        return 0
    if cp == 869:
        return 1
    if cp in (866, 1048, 1125):
        return 2
    if cp == 862:
        return 3
    if cp in (864, 1006):
        return 4
    if cp in lg.ISCII_CP:
        return 5
    if cp == 874:
        return 6
    return 7


ORDER = sorted(range(lg.NLANG), key=lambda n: (group(lg.LANGS[n]), lg.LANGS[n]['latin'].lower()))


def lang_tables():
    L = lg.LANGS
    o = []
    o.append('{ ECRIT PAR TOOLS/MKLANGS.PY (donnees de TOOLS/LANGUES.PY et')
    o.append('  TOOLS/TRAD/*.TXT) : ne pas modifier a la main.')
    o.append('  Les %d langues : LxCode' % len(L) + ' (SET LANGUAGE=), LxCp (page de codes de')
    o.append('  l\'affichage), LxCtry (pays, code de COUNTRY=), LxRtl (1 : ecriture')
    o.append('  de droite a gauche, texte en ordre visuel), LxLatin (nom en lettres')
    o.append('  latines), LxNative (nom dans sa propre ecriture, octets de la page')
    o.append('  LxCp), LxOrder (ordre de la liste des langues : ecritures latines,')
    o.append('  grec, cyrillique, hebreu, arabe, Inde, thai, Asie de l\'Est). }')
    o.append('Const')
    o.append('  LxN = %d;' % len(L))
    o.append('  LxCode : Array[0..%d] Of String[4] = (' % (len(L) - 1))
    o.append('    ' + ', '.join(pas(l['code']) for l in L) + ');')
    o.append('  LxCp : Array[0..%d] Of LongInt = (' % (len(L) - 1))
    o.append('    ' + ', '.join(str(l['cp']) for l in L) + ');')
    o.append('  LxCtry : Array[0..%d] Of LongInt = (' % (len(L) - 1))
    o.append('    ' + ', '.join(str(l['ctry']) for l in L) + ');')
    o.append('  LxRtl : Array[0..%d] Of Byte = (' % (len(L) - 1))
    o.append('    ' + ', '.join('1' if l['rtl'] else '0' for l in L) + ');')
    o.append('  LxOrder : Array[0..%d] Of Byte = (' % (len(L) - 1))
    o.append('    ' + ', '.join(str(n) for n in ORDER) + ');')
    o.append('  LxLatin : Array[0..%d] Of String[20] = (' % (len(L) - 1))
    for i, l in enumerate(L):
        o.append('    ' + pas(l['latin']) + (',' if i < len(L) - 1 else ');'))
    o.append('  LxNative : Array[0..%d] Of String[40] = (' % (len(L) - 1))
    for i, l in enumerate(L):
        if l['cp'] == 864:
            b = lg.cp864.visual(l['native'])
        elif l['cp'] in (932, 1381, 949):
            b = l['native'].encode({932: 'cp932', 1381: 'gb2312', 949: 'euc_kr'}[l['cp']])
        else:
            b = lg.enc(l['native'], i)
        o.append('    ' + lit(b) + (',' if i < len(L) - 1 else ');') + '   { %s }' % l['code'])
    o.append('')
    o.append('{ numero de la langue du code S (en majuscules) de SET LANGUAGE=, ou')
    o.append('  d\'un code aussi reconnu ; -1 s\'il est inconnu }')
    o.append('Function LxOfCode(S : String) : LongInt;')
    o.append('Var K : LongInt;')
    o.append('Begin')
    o.append('  LxOfCode := -1;')
    for l in L:
        for a in [x for x in l['alias'].split(',') if x]:
            o.append('  If S = %s Then S := %s;' % (pas(a), pas(l['code'])))
    o.append('  For K := 0 To LxN - 1 Do')
    o.append('    If LxCode[K] = S Then LxOfCode := K;')
    o.append('End;')
    o.append('')
    return o


def blob_get(prefix):
    return ['{ texte qui commence a l\'octet O de %sBlob (longueur, puis octets) }' % prefix,
            'Function %sGet(O : LongInt) : String;' % prefix,
            'Var R : String; N, J : LongInt;',
            'Begin',
            '  N := Ord(%sBlob[O Div 254][O Mod 254 + 1]);' % prefix,
            "  R := '';",
            '  For J := 1 To N Do R := R + %sBlob[(O + J) Div 254][(O + J) Mod 254 + 1];' % prefix,
            '  %sGet := R;' % prefix,
            'End;',
            '']


def encode_all(rows_of, section_of):
    """rows_of : liste des cles par numero de texte ; rend (textes, decalages
    par langue * numero, manques)"""
    texts = []
    ofs = []
    miss = {}
    pos = 0
    for n in lg.NEW:
        tr = lg.trad(n)
        for k, (sec, key, orig) in enumerate(rows_of):
            v = tr.get(sec, {}).get(key)
            if v is None:
                ofs.append(-1)
                miss.setdefault(lg.LANGS[n]['code'], []).append(orig)
                continue
            # espaces au debut et a la fin du texte d'origine (morceau de
            # phrase complete a l'execution) : gardes dans la traduction
            # (les editeurs les enlevent souvent en fin de ligne)
            if orig.endswith(' ') and not v.endswith(' '):
                v = v + ' '
            if orig.startswith(' ') and not v.startswith(' '):
                v = ' ' + v
            b = lg.enc(v, n)
            if len(b) > 254:
                sys.exit('%s : trop long (%d octets, 254 au plus) : %s' % (lg.LANGS[n]['code'], len(b), v))
            if '%' in orig and b.count(b'%') != 1:
                sys.exit('%s : le %% manque ou est en double : %s' % (lg.LANGS[n]['code'], v))
            ofs.append(pos)
            texts.append(b)
            pos += len(b) + 1
    return texts, ofs, miss


def ofs_lines(name, ofs, per):
    o = ['  %s : Array[0..%d] Of LongInt = (' % (name, len(ofs) - 1)]
    for i in range(0, len(ofs), per):
        chunk = ofs[i:i + per]
        o.append('    ' + ', '.join(str(x) for x in chunk) + (',' if i + per < len(ofs) else ');'))
    return o


def gen_install():
    rows = [('INSTALL', lg.cle(e), e) for e in T_INS]
    texts, ofs, miss = encode_all(rows, 'INSTALL')
    o = [BEGIN]
    o += lang_tables()
    o.append('{ textes de l\'assistant dans les langues 15 a %d : NxOfs[(langue - 15)' % (lg.NLANG - 1))
    o.append('  * NxN + numero] (-1 : pas de traduction, le texte reste en anglais) }')
    o.append('Const')
    o.append('  NxN = %d;' % len(rows))
    bl, bofs = lg.blob(texts, 'NxBlob')
    o += bl
    it = iter(bofs)
    ofs = [next(it) if x >= 0 else -1 for x in ofs]
    o += ofs_lines('NxOfs', ofs, 12)
    o.append('')
    o += blob_get('Nx')
    o.append('{ numero du texte anglais E (-1 : inconnu) ; V : sa partie variable }')
    o.append('Function NxIdx(E : String; Var V : String) : LongInt;')
    o.append('Begin')
    o.append('  NxIdx := -1;')
    o.append("  V := '';")
    for k, e in enumerate(T_INS):
        if '%' not in e:
            o.append('  If E = %s Then' % pas(e))
            o.append('  Begin')
            o.append('    NxIdx := %d;' % k)
            o.append('    Exit;')
            o.append('  End;')
    for k, e in enumerate(T_INS):
        if '%' in e:
            a, b = e.split('%')
            o.append('  If (Length(E) > %d) And (Copy(E, 1, %d) = %s) And (Copy(E, Length(E) - %d, %d) = %s) Then'
                     % (len(a) + len(b), len(a), pas(a), len(b) - 1, len(b), pas(b)))
            o.append('  Begin')
            o.append('    V := Copy(E, %d, Length(E) - %d);' % (len(a) + 1, len(a) + len(b)))
            o.append('    NxIdx := %d;' % k)
            o.append('    Exit;')
            o.append('  End;')
    o.append('End;')
    o.append('')
    o.append('{ texte anglais E dans la langue Lg (15 a %d) ; faux sans traduction }' % (lg.NLANG - 1))
    o.append('Function NxText(Lg : LongInt; E : String; Var R : String) : Boolean;')
    o.append('Var K, O, P : LongInt; V : String;')
    o.append('Begin')
    o.append('  NxText := False;')
    o.append('  If (Lg < 15) Or (Lg >= LxN) Then Exit;')
    o.append('  K := NxIdx(E, V);')
    o.append('  If K < 0 Then Exit;')
    o.append('  O := NxOfs[(Lg - 15) * NxN + K];')
    o.append('  If O < 0 Then Exit;')
    o.append('  R := NxGet(O);')
    o.append("  P := Pos('%', R);")
    o.append('  If P > 0 Then R := Copy(R, 1, P - 1) + V + Copy(R, P + 1, 255);')
    o.append('  NxText := True;')
    o.append('End;')
    o.append(END)
    return o, miss


def gen_shell(rows):
    texts, ofs, miss = encode_all(rows, None)
    o = [BEGIN]
    o += lang_tables()
    o.append('{ textes du bureau dans les langues 15 a %d : NtOfs[(langue - 15) * NtN' % (lg.NLANG - 1))
    o.append('  + K] (K : numero de TrIdx ; -1 : pas de traduction, texte anglais) }')
    o.append('Const')
    o.append('  NtN = %d;' % len(rows))
    bl, bofs = lg.blob(texts, 'NtBlob')
    o += bl
    it = iter(bofs)
    ofs = [next(it) if x >= 0 else -1 for x in ofs]
    o += ofs_lines('NtOfs', ofs, 12)
    o.append('')
    o += blob_get('Nt')
    o.append('{ texte K (numero de TrIdx) dans la langue Lg (15 a %d) ; \'\' sans' % (lg.NLANG - 1))
    o.append('  traduction }')
    o.append('Function NtText(K, Lg : LongInt) : String;')
    o.append('Begin')
    o.append("  NtText := '';")
    o.append('  If (Lg < 15) Or (Lg >= LxN) Or (K < 0) Or (K >= NtN) Then Exit;')
    o.append('  If NtOfs[(Lg - 15) * NtN + K] >= 0 Then NtText := NtGet(NtOfs[(Lg - 15) * NtN + K]);')
    o.append('End;')
    o.append(END)
    return o, miss


def write(path, out):
    src = open(path, encoding='latin-1', newline='').read()
    nl = '\r\n' if '\r\n' in src else '\n'
    a = src.index(BEGIN)
    b = src.index(END) + len(END)
    src = src[:a] + nl.join(out) + src[b:]
    open(path, 'w', encoding='latin-1', newline='').write(src)


def desk_rows():
    return [('BUREAU', lg.cle(r[0]), r[0]) for r in T_DESK]


def lpad_rows():
    return [('BUREAU' if k == 'B' else 'LAUNCHPAD', lg.cle(r[0]), r[0]) for k, r in lp_rows()]


def ref(code):
    """liste des textes a traduire (pour ecrire TOOLS/TRAD/<code>.TXT)"""
    have = {}
    if code:
        have = lg.trad(lg.LANGS.index(lg.by_code(code)))
    print('[INSTALL]')
    for e in T_INS:
        k = lg.cle(e)
        if k not in have.get('INSTALL', {}):
            print('%s\t%s' % (k, e))
    print('[BUREAU]')
    for r in T_DESK:
        k = lg.cle(r[0])
        if same_everywhere(r) or k in have.get('BUREAU', {}):
            continue
        print('%s\t%s\t(%s)' % (k, r[1], r[0]))
    print('[LAUNCHPAD]')
    for r in T_LP:
        k = lg.cle(r[0])
        if k not in have.get('LAUNCHPAD', {}):
            print('%s\t%s\t(%s)' % (k, r[1], r[0]))


def check_keys():
    for nm, texts in (('INSTALL', T_INS), ('BUREAU', [r[0] for r in T_DESK]), ('LAUNCHPAD', [r[0] for r in T_LP])):
        seen = {}
        for t in texts:
            k = lg.cle(t)
            if k in seen and seen[k] != t:
                sys.exit('%s : meme cle %s pour %r et %r' % (nm, k, seen[k], t))
            seen[k] = t


def check_trad():
    """cles inconnues ou mnemoniques perdus dans TOOLS/TRAD/*.TXT"""
    known = {'INSTALL': dict((lg.cle(e), e) for e in T_INS),
             'BUREAU': dict((lg.cle(r[0]), r[0]) for r in T_DESK),
             'LAUNCHPAD': dict((lg.cle(r[0]), r[0]) for r in T_LP)}
    for n in lg.NEW:
        tr = lg.trad(n)
        for sec, d in tr.items():
            if sec not in known:
                sys.exit('%s : section inconnue [%s]' % (lg.LANGS[n]['code'], sec))
            for k, v in d.items():
                if k not in known[sec]:
                    sys.exit('%s : cle inconnue %s dans [%s] : %s' % (lg.LANGS[n]['code'], k, sec, v))
                if '~' in known[sec][k] and '~' not in v:
                    print('%s : sans ~ : %s' % (lg.LANGS[n]['code'], v))


if __name__ == '__main__':
    check_keys()
    check_trad()
    if len(sys.argv) > 1 and sys.argv[1] == '--ref':
        ref(sys.argv[2].upper() if len(sys.argv) > 2 else None)
        sys.exit(0)
    out, miss = gen_install()
    write(os.path.join(ROOT, 'INSTALL.PAS'), out)
    out, miss2 = gen_shell(desk_rows())
    write(os.path.join(ROOT, 'PMSHELL.PAS'), out)
    out, miss3 = gen_shell(lpad_rows())
    write(os.path.join(ROOT, 'LAUNCHPAD.PAS'), out)
    skip = set(r[0] for r in T_DESK if same_everywhere(r))
    for n in lg.NEW:
        c = lg.LANGS[n]['code']
        a = len(miss.get(c, []))
        b = len([x for x in miss2.get(c, []) if x not in skip])
        d = len([x for x in miss3.get(c, []) if x not in skip])
        if a or b or d:
            print('%s : sans traduction : %d (installation), %d (bureau), %d (LaunchPad)' % (c, a, b, d))
    print('MKLANGS : %d textes d\'installation, %d du bureau, %d du LaunchPad' % (len(T_INS), len(T_DESK),
          len(lpad_rows())))
