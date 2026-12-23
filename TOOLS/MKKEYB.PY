# -*- coding: utf-8 -*-
# MKKEYB.PY - outil hote : ecrit les tables des dispositions de clavier dans
# KEYB.PAS (entre les lignes "debut des tables" et "fin des tables").
#
#   python3 TOOLS/MKKEYB.PY KEYB.PAS
#
# Nouveau : sans parametre, l'outil ecrit les memes tables dans KEYB.PAS
# et dans PMSHELL.PAS (objet Clavier du dossier Configuration du systeme :
# liste des dispositions, dessin du clavier et chargement dans le noyau
# par KrnKbdCtl 6, comme KEYB.EXE) ; chaque programme reste autonome.
#
#   python3 TOOLS/MKKEYB.PY              (KEYB.PAS et PMSHELL.PAS du depot)
#   python3 TOOLS/MKKEYB.PY F1.PAS ...   (les fichiers donnes)
#
# Chaque disposition est donnee en Unicode, par rangees de touches :
#   rangee 1 : ` 1 2 3 4 5 6 7 8 9 0 - =   (codes 29h, 02h a 0Dh)
#   rangee 2 : q w e r t y u i o p [ ]     (10h a 1Bh)
#   rangee 3 : a s d f g h j k l ; ' \     (1Eh a 28h, 2Bh)
#   rangee 4 : < z x c v b n m , . /       (56h, 2Ch a 35h)
# pour les plans normal, Maj et Alt Gr. "∅" : pas de caractere. Les touches
# mortes sont ecrites avec des lettres modificatrices distinctes des
# caracteres simples : ˆ (circonflexe), ˋ (grave), ˜ (tilde), ´ (aigu),
# ¨ (trema), ¸ (cedille), ˇ (caron), ˘ (breve), ˛ (ogonek), ˙ (point),
# ˝ (double aigu), ˚ (rond).
#
# KEYB.PAS garde les dispositions en Unicode (mots de 16 bits, bit 15 :
# lettre que Verr maj met en majuscule), les tables Unicode des pages de
# codes 437, 850, 852, 860, 863 et 865 (octets 80h a FFh) et les
# combinaisons des touches mortes (rendues par la decomposition Unicode) ;
# il construit la table de la page de codes choisie a l'execution.

import sys, unicodedata

POS = [0x29] + list(range(0x02, 0x0E)) + list(range(0x10, 0x1C)) + \
      list(range(0x1E, 0x29)) + [0x2B] + [0x56] + list(range(0x2C, 0x36))
assert len(POS) == 48

DEAD = 'ˆˋ˜´¨¸ˇ˘˛˙˝˚'
COMB = ['\u0302', '\u0300', '\u0303', '\u0301', '\u0308', '\u0327',
        '\u030C', '\u0306', '\u0328', '\u0307', '\u030B', '\u030A']
SPACING = ['^', '`', '~', '\u00B4', '\u00A8', '\u00B8',
           '\u02C7', '\u02D8', '\u02DB', '\u02D9', '\u02DD', '\u00B0']
CPS = [437, 850, 852, 860, 863, 865]
N = '∅'

# code, page de codes par defaut, identificateurs (/ID), plans (4 rangees)
L = []
def lay(code, cp, ids, norm, shift, altgr):
    L.append((code, cp, ids, norm, shift, altgr))

NONE4 = [N * 13, N * 12, N * 12, N * 11]
ALTEU = N * 12  # rien

lay('US', 437, '103',
    ['`1234567890-=', 'qwertyuiop[]', "asdfghjkl;'\\", '\\zxcvbnm,./'],
    ['~!@#$%^&*()_+', 'QWERTYUIOP{}', 'ASDFGHJKL:"|', '|ZXCVBNM<>?'],
    NONE4)
lay('FR', 850, '189,120',
    ['²&é"\'(-è_çà)=', 'azertyuiopˆ$', 'qsdfghjklmù*', '<wxcvbn,;:!'],
    [N + '1234567890°+', 'AZERTYUIOP¨£', 'QSDFGHJKLM%µ', '>WXCVBN?./§'],
    [N + N + '~#{[|`\\^@]}', N * 11 + '¤', N * 12, N * 11])
lay('CF', 863, '058',
    ['#1234567890-=', 'qwertyuiopˆ¸', 'asdfghjkl;ˋ<', '«zxcvbnm,.é'],
    ['|!"/$%?&*()_+', 'QWERTYUIOPˆ¨', 'ASDFGHJKL:ˋ>', '»ZXCVBNM\'.É'],
    ['\\±@£¢¤¬¦²³¼½¾', N * 8 + '§¶[]', N * 9 + '~{}', '°' + N * 6 + 'µ¯-´'])
lay('BE', 850, '120',
    ['²&é"\'(§è!çà)-', 'azertyuiopˆ$', 'qsdfghjklmùµ', '<wxcvbn,;:='],
    ['³1234567890°_', 'AZERTYUIOP¨*', 'QSDFGHJKLM%£', '>WXCVBN?./+'],
    [N + '|@#' + N * 2 + '^' + N * 2 + '{}' + N * 2, N * 10 + '[]', N * 10 + '´ˋ', '\\' + N * 9 + '˜'])
lay('GR', 850, '129',
    ['ˆ1234567890ß´', 'qwertzuiopü+', 'asdfghjklöä#', '<yxcvbnm,.-'],
    ['°!"§$%&/()=?ˋ', 'QWERTZUIOPÜ*', "ASDFGHJKLÖÄ'", '>YXCVBNM;:_'],
    [N * 2 + '²³' + N * 3 + '{[]}\\' + N, '@' + N * 10 + '~', N * 12, '|' + N * 6 + 'µ' + N * 3])
lay('SG', 850, '000',
    ['§1234567890\'ˆ', 'qwertzuiopü¨', 'asdfghjklöä$', '<yxcvbnm,.-'],
    ['°+"*ç%&/()=?ˋ', 'QWERTZUIOPè!', 'ASDFGHJKLéà£', '>YXCVBNM;:_'],
    [N + '¦@#°§¬|¢' + N * 2 + '´˜', N * 10 + '[]', N * 10 + '{}', '\\' + N * 10])
lay('SF', 850, '150',
    ['§1234567890\'ˆ', 'qwertzuiopè¨', 'asdfghjkléà$', '<yxcvbnm,.-'],
    ['°+"*ç%&/()=?ˋ', 'QWERTZUIOPü!', 'ASDFGHJKLöä£', '>YXCVBNM;:_'],
    [N + '¦@#°§¬|¢' + N * 2 + '´˜', N * 10 + '[]', N * 10 + '{}', '\\' + N * 10])
lay('IT', 850, '141,142',
    ['\\1234567890\'ì', 'qwertyuiopè+', 'asdfghjklòàù', '<zxcvbnm,.-'],
    ['|!"£$%&/()=?^', 'QWERTYUIOPé*', 'ASDFGHJKLç°§', '>ZXCVBNM;:_'],
    [N * 13, N * 10 + '[]', N * 9 + '@#' + N, N * 11])
lay('SP', 850, '172',
    ['º1234567890\'¡', 'qwertyuiopˋ+', 'asdfghjklñ´ç', '<zxcvbnm,.-'],
    ['ª!"·$%&/()=?¿', 'QWERTYUIOPˆ*', 'ASDFGHJKLÑ¨Ç', '>ZXCVBNM;:_'],
    ['\\|@#~' + N + '¬' + N * 6, N * 10 + '[]', N * 10 + '{}', N * 11])
lay('LA', 850, '171',
    ['|1234567890\'¿', 'qwertyuiop´+', 'asdfghjklñ{}', '<zxcvbnm,.-'],
    ['°!"#$%&/()=?¡', 'QWERTYUIOP¨*', 'ASDFGHJKLÑ[]', '>ZXCVBNM;:_'],
    ['¬' + N * 10 + '\\' + N, '@' + N * 10 + '~', N * 10 + '^`', N * 11])
lay('PO', 860, '163',
    ['\\1234567890\'«', 'qwertyuiop+´', 'asdfghjklçº˜', '<zxcvbnm,.-'],
    ['|!"#$%&/()=?»', 'QWERTYUIOP*ˋ', 'ASDFGHJKLÇªˆ', '>ZXCVBNM;:_'],
    [N * 2 + '@£§' + N * 2 + '{[]}' + N * 2, N * 10 + '¨' + N, N * 12, N * 11])
lay('BR', 850, '275',
    ['\'1234567890-=', 'qwertyuiop´[', 'asdfghjklç˜]', '\\zxcvbnm,.;'],
    ['"!@#$%¨&*()_+', 'QWERTYUIOPˋ{', 'ASDFGHJKLÇˆ}', '|ZXCVBNM<>:'],
    [N + '¹²³£¢¬' + N * 5 + '§', '/?°' + N * 8 + 'ª', N * 11 + 'º', N * 11])
lay('NL', 850, '143',
    ['@1234567890/°', 'qwertyuiop¨*', 'asdfghjkl+´<', ']zxcvbnm,.-'],
    ['§!"#$%&_\'()?˜', 'QWERTYUIOPˆ|', 'ASDFGHJKL±ˋ>', '[ZXCVBNM;:='],
    ['¬¹²³¼½¾£{}' + N + '\\¸', N * 3 + '¶' + N * 8, N + 'ß' + N * 10, '|«»¢' + N * 3 + 'µ' + N + '·' + N])
lay('DK', 865, '159',
    ['½1234567890+´', 'qwertyuiopå¨', "asdfghjklæø'", '<zxcvbnm,.-'],
    ['§!"#¤%&/()=?ˋ', 'QWERTYUIOPÅˆ', 'ASDFGHJKLÆØ*', '>ZXCVBNM;:_'],
    [N * 2 + '@£$' + N * 2 + '{[]}' + N + '|', N * 11 + '˜', N * 12, '\\' + N * 6 + 'µ' + N * 3])
lay('NO', 865, '155',
    ['|1234567890+\\', 'qwertyuiopå¨', "asdfghjkløæ'", '<zxcvbnm,.-'],
    ['§!"#¤%&/()=?ˋ', 'QWERTYUIOPÅˆ', 'ASDFGHJKLØÆ*', '>ZXCVBNM;:_'],
    [N * 2 + '@£$' + N * 2 + '{[]}' + N + '´', N * 11 + '˜', N * 12, N * 11])
lay('SV', 850, '153',
    ['§1234567890+´', 'qwertyuiopå¨', "asdfghjklöä'", '<zxcvbnm,.-'],
    ['½!"#¤%&/()=?ˋ', 'QWERTYUIOPÅˆ', 'ASDFGHJKLÖÄ*', '>ZXCVBNM;:_'],
    [N * 2 + '@£$' + N * 2 + '{[]}\\' + N, N * 11 + '˜', N * 12, '|' + N * 6 + 'µ' + N * 3])
lay('SU', 850, '153',
    ['§1234567890+´', 'qwertyuiopå¨', "asdfghjklöä'", '<zxcvbnm,.-'],
    ['½!"#¤%&/()=?ˋ', 'QWERTYUIOPÅˆ', 'ASDFGHJKLÖÄ*', '>ZXCVBNM;:_'],
    [N * 2 + '@£$' + N * 2 + '{[]}\\' + N, N * 11 + '˜', N * 12, '|' + N * 6 + 'µ' + N * 3])
lay('UK', 850, '166,168',
    ['`1234567890-=', 'qwertyuiop[]', "asdfghjkl;'#", '\\zxcvbnm,./'],
    ['¬!"£$%^&*()_+', 'QWERTYUIOP{}', 'ASDFGHJKL:@~', '|ZXCVBNM<>?'],
    ['¦' + N * 12, N * 12, N * 12, N * 11])
EE_ALT1 = N + '~ˇ^˘˚˛`˙´˝¨¸'
lay('CZ', 852, '243',
    [';+ěščřžýáíé=´', 'qwertzuiopú)', 'asdfghjklů§¨', '\\yxcvbnm,.-'],
    ['°1234567890%ˇ', 'QWERTZUIOP/(', 'ASDFGHJKL"!\'', '|YXCVBNM?:_'],
    [EE_ALT1, '\\|€' + N * 7 + '÷×', N + 'đĐ[]' + N * 2 + 'łŁ$ß¤', N * 2 + '#&@{}' + N + '<>*'])
lay('PL', 852, '214',
    ['˛1234567890+\'', 'qwertzuiopżś', 'asdfghjklłąó', '<yxcvbnm,.-'],
    ['·!"#¤%&/()=?*', 'QWERTZUIOPńć', 'ASDFGHJKLŁęź', '>YXCVBNM;:_'],
    [EE_ALT1, '\\|€' + N * 7 + '÷×', N + 'đĐ' + N * 6 + '$ß¤', N * 4 + '@{}§<>' + N])
lay('HU', 852, '208',
    ['0123456789öüó', 'qwertzuiopőú', 'asdfghjkléáű', 'íyxcvbnm,.-'],
    ['§\'"+!%/=()ÖÜÓ', 'QWERTZUIOPŐÚ', 'ASDFGHJKLÉÁŰ', 'ÍYXCVBNM?:_'],
    [EE_ALT1, '\\|Ä' + N * 3 + '€Í' + N * 2 + '÷×', 'äđĐ[]' + N + 'íłŁ$ß¤', '<>#&@{}<;>*'])
lay('SL', 852, '234',
    ['¸1234567890\'+', 'qwertzuiopšđ', 'asdfghjklčćž', '<yxcvbnm,.-'],
    ['¨!"#$%&/()=?*', 'QWERTZUIOPŠĐ', 'ASDFGHJKLČĆŽ', '>YXCVBNM;:_'],
    [EE_ALT1, '\\|€' + N * 7 + '÷×', N * 3 + '[]' + N * 2 + 'łŁ' + N + 'ß¤', N * 4 + '@{}§<>' + N])
lay('YU', 852, '234',
    ['¸1234567890\'+', 'qwertzuiopšđ', 'asdfghjklčćž', '<yxcvbnm,.-'],
    ['¨!"#$%&/()=?*', 'QWERTZUIOPŠĐ', 'ASDFGHJKLČĆŽ', '>YXCVBNM;:_'],
    [EE_ALT1, '\\|€' + N * 7 + '÷×', N * 3 + '[]' + N * 2 + 'łŁ' + N + 'ß¤', N * 4 + '@{}§<>' + N])

L.sort(key=lambda t: t[0])

def enc_any(u):
    for cp in CPS:
        try:
            u.encode('cp%d' % cp)
            return True
        except UnicodeEncodeError:
            pass
    return False

data = []
for code, cp, ids, norm, shift, altgr in L:
    planes = []
    for pl in (norm, shift, altgr):
        s = ''.join(pl)
        assert len(s) == 48, (code, pl, [len(r) for r in pl])
        planes.append(s)
    for p, s in enumerate(planes):
        for i, ch in enumerate(s):
            if ch == N:
                v = 0
            else:
                v = ord(ch)
                assert v < 0x8000
                if ch not in DEAD and not enc_any(ch) and ch != '€':
                    print('avertissement : %s %r absent des pages de codes' % (code, ch), file=sys.stderr)
            if p == 0 and ch != N and ch.isalpha() and planes[1][i] == ch.upper() and ch.upper() != ch:
                v |= 0x8000
            data.append(v)

# combinaisons : touche morte + lettre de base -> lettre composee
comp = []
for d, c in enumerate(COMB):
    for b in 'aeiouyAEIOUYcCnNsSzZrRgGkKlLtTdDwWhHjJxX':
        r = unicodedata.normalize('NFC', b + c)
        if len(r) == 1 and enc_any(r):
            comp.append((d, ord(b), ord(r)))

cpuni = []
for cp in CPS:
    for b in range(128, 256):
        cpuni.append(ord(bytes([b]).decode('cp%d' % cp)))

def warr(name, vals, per=12):
    out = ' %s:Array[0..%d]of Word=(\n' % (name, len(vals) - 1)
    lines = []
    for k in range(0, len(vals), per):
        lines.append('  ' + ','.join('$%04X' % v for v in vals[k:k + per]))
    return out + ',\n'.join(lines) + '\n );\n'

o = []
o.append('{ --- debut des tables (ecrites par TOOLS/MKKEYB.PY) --- }\n')
o.append('Const\n')
o.append(' KbCount=%d;\n' % len(L))
o.append(' KbCompN=%d;\n' % len(comp))
o.append(' KbCode:Array[0..%d]of String[2]=(\n  %s\n );\n' % (len(L) - 1, ','.join("'%s'" % t[0] for t in L)))
o.append(' KbDefCp:Array[0..%d]of Word=(\n  %s\n );\n' % (len(L) - 1, ','.join(str(t[1]) for t in L)))
o.append(' KbIds:Array[0..%d]of String[12]=(\n  %s\n );\n' % (len(L) - 1, ','.join("'%s'" % t[2] for t in L)))
o.append(' KbPos:Array[0..47]of Byte=(\n  %s\n );\n' % ','.join('$%02X' % p for p in POS))
o.append(' CpList:Array[0..5]of Word=(%s);\n' % ','.join(str(c) for c in CPS))
o.append(warr('DeadUni', [ord(c) for c in DEAD]))
o.append(warr('DeadSpc', [ord(c) for c in SPACING]))
flat = []
for d, b, r in comp:
    flat += [d, b, r]
o.append(warr('KbComp', flat, 12))
o.append(warr('CpUni', cpuni, 16))
o.append(warr('KbData', data, 12))
o.append('{ --- fin des tables --- }\n')
block = ''.join(o)

import os
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
paths = sys.argv[1:] or [os.path.join(ROOT, 'KEYB.PAS'), os.path.join(ROOT, 'PMSHELL.PAS')]
for path in paths:
    src = open(path, encoding='latin-1').read()
    a = src.index('{ --- debut des tables')
    b = src.index('{ --- fin des tables --- }\n') + len('{ --- fin des tables --- }\n')
    src = src[:a] + block + src[b:]
    open(path, 'w', encoding='latin-1', newline='').write(src)
print('%d dispositions, %d combinaisons' % (len(L), len(comp)))
