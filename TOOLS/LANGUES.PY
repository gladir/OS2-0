# -*- coding: utf-8 -*-
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: LANGUES - module des outils hotes (MKCJKTX.PY, MKSHELTX.PY,
#   MKSBCS.PY, MKISCII.PY, MKLANGS.PY) : les 49 langues d'OS2-Zero, leur
#   page de codes, et la conversion d'un texte Unicode en octets de cette
#   page (ordre visuel pour l'hebreu et l'ourdou, ISCII pour les ecritures
#   de l'Inde, lettres vietnamiennes decomposees pour la page 1258).
#
# Emploi : depuis un autre outil,
#   import importlib.machinery
#   lg = importlib.machinery.SourceFileLoader('langues', '.../LANGUES.PY').load_module()
#   lg.LANGS[n]          (dictionnaire de la langue n)
#   lg.enc(texte, n)     (octets de la page de codes de la langue n)
#   lg.trad(n)           (traductions de TOOLS/TRAD/<code>.TXT)
#
# Les 15 premieres langues (0 a 14) sont celles d'avant 2026-12 ; leurs
# textes restent dans MKCJKTX.PY et MKSHELTX.PY. Les 32 suivantes (15 a
# 46) ont leurs traductions dans TOOLS/TRAD/<code>.TXT (UTF-8), comme les
# deux de la demande 162 (47 irlandais, 48 maltais) : une ligne
# par texte, "cle<TAB>traduction", ou la cle est le hachage (6 chiffres
# hexadecimaux, voir cle()) du texte d'origine : texte anglais pour
# l'installation ([INSTALL]), texte francais pour le bureau ([BUREAU]) et
# le LaunchPad ([LAUNCHPAD]). "python3 TOOLS/MKLANGS.PY --ref" ecrit la
# liste des textes a traduire avec leur cle.
import os, unicodedata, zlib, importlib.machinery

HERE = os.path.dirname(os.path.abspath(__file__))
TRAD = os.path.join(HERE, 'TRAD')

# ---------------------------------------------------------------------
# Les langues : numero (Lang de INSTALL.PAS, LangTr de PMSHELL.PAS), code
# de SET LANGUAGE=, codes aussi reconnus, page de codes de l'affichage,
# pays par defaut (code de COUNTRY=), clavier par defaut (code de KEYB),
# nom dans sa propre ecriture, nom en lettres latines (ASCII), ecriture
# de droite a gauche.
# ---------------------------------------------------------------------
def L(n, code, alias, cp, ctry, kbd, native, latin, rtl=False):
    return dict(n=n, code=code, alias=alias, cp=cp, ctry=ctry, kbd=kbd, native=native,
                latin=latin, rtl=rtl)

LANGS = [
    L(0, 'FR', '', 850, 33, 'FR', 'Français', 'Francais'),
    L(1, 'EN', '', 850, 1, 'US', 'English', 'English'),
    L(2, 'GR', 'DE', 850, 49, 'GR', 'Deutsch', 'Deutsch'),
    L(3, 'SP', 'ES', 850, 34, 'SP', 'Español', 'Espanol'),
    L(4, 'IT', '', 850, 39, 'IT', 'Italiano', 'Italiano'),
    L(5, 'ALB', 'SQ', 850, 355, 'AL', 'Shqip', 'Shqip'),
    L(6, 'PT', 'PRT', 850, 351, 'PO', 'Português', 'Portugues'),
    L(7, 'SE', 'SWE', 850, 46, 'SV', 'Svenska', 'Svenska'),
    L(8, 'DK', 'DNK', 850, 45, 'DK', 'Dansk', 'Dansk'),
    L(9, 'JP', 'JPN,JA', 932, 81, 'JP', '日本語', 'Nihongo'),
    L(10, 'CN', 'ZH,CHN,ZHO', 1381, 86, 'US', '中文', 'Zhongwen'),
    L(11, 'KR', 'KO,KOR', 949, 82, 'US', '한국어', 'Hangugeo'),
    L(12, 'RU', 'RUS', 866, 7, 'US', 'Русский', 'Russkiy'),
    L(13, 'AR', 'ARA', 864, 785, 'US', 'العربية', 'Arabiya', True),
    L(14, 'RO', 'ROU,RUM', 852, 40, 'US', 'Română', 'Romana'),
    # --- 32 langues ajoutees en 2026-12 (ordre de la demande) ---
    L(15, 'BN', 'BEN', 57003, 880, 'US', 'বাংলা', 'Bangla'),
    L(16, 'BG', 'BUL', 866, 359, 'US', 'Български', 'Balgarski'),
    L(17, 'CA', 'CAT', 850, 34, 'SP', 'Català', 'Catala'),
    L(18, 'HR', 'HRV,CRO', 852, 385, 'YU', 'Hrvatski', 'Hrvatski'),
    L(19, 'FI', 'FIN', 850, 358, 'SU', 'Suomi', 'Suomi'),
    L(20, 'EL', 'ELL,GRE', 869, 30, 'US', 'Ελληνικά', 'Ellinika'),
    L(21, 'GU', 'GUJ', 57010, 91, 'US', 'ગુજરાતી', 'Gujarati'),
    L(22, 'HE', 'HEB,IW', 862, 972, 'US', 'עברית', 'Ivrit', True),
    L(23, 'HI', 'HIN', 57002, 91, 'US', 'हिन्दी', 'Hindi'),
    L(24, 'HU', 'HUN', 852, 36, 'HU', 'Magyar', 'Magyar'),
    L(25, 'ID', 'IND', 850, 62, 'US', 'Bahasa Indonesia', 'Bahasa Indonesia'),
    L(26, 'KN', 'KAN', 57008, 91, 'US', 'ಕನ್ನಡ', 'Kannada'),
    L(27, 'KK', 'KAZ,KZ', 1048, 997, 'US', 'Қазақ тілі', 'Qazaq tili'),
    L(28, 'LT', 'LIT', 921, 370, 'LT', 'Lietuvių', 'Lietuviu'),
    L(29, 'MS', 'MSA,MAY', 850, 60, 'US', 'Bahasa Melayu', 'Bahasa Melayu'),
    L(30, 'ML', 'MAL', 57009, 91, 'US', 'മലയാളം', 'Malayalam'),
    L(31, 'MR', 'MAR', 57002, 91, 'US', 'मराठी', 'Marathi'),
    L(32, 'NL', 'NLD,DUT', 850, 31, 'NL', 'Nederlands', 'Nederlands'),
    L(33, 'NO', 'NOR,NB', 850, 47, 'NO', 'Norsk', 'Norsk'),
    L(34, 'OR', 'ORI,ORY', 57007, 91, 'US', 'ଓଡ଼ିଆ', 'Odia'),
    L(35, 'UR', 'URD', 1006, 92, 'US', 'اردو', 'Urdu', True),
    L(36, 'PA', 'PAN,PUN', 57011, 91, 'US', 'ਪੰਜਾਬੀ', 'Panjabi'),
    L(37, 'PL', 'POL', 852, 48, 'PL', 'Polski', 'Polski'),
    L(38, 'SK', 'SLK,SLO', 852, 422, 'SK', 'Slovenčina', 'Slovencina'),
    L(39, 'SL', 'SLV', 852, 386, 'SL', 'Slovenščina', 'Slovenscina'),
    L(40, 'TA', 'TAM', 57004, 91, 'US', 'தமிழ்', 'Tamil'),
    L(41, 'CS', 'CZ,CES,CZE', 852, 421, 'CZ', 'Čeština', 'Cestina'),
    L(42, 'TE', 'TEL', 57005, 91, 'US', 'తెలుగు', 'Telugu'),
    L(43, 'TH', 'THA', 874, 66, 'US', 'ไทย', 'Thai'),
    L(44, 'TR', 'TUR', 857, 90, 'TR', 'Türkçe', 'Turkce'),
    L(45, 'UA', 'UKR', 1125, 380, 'US', 'Українська', 'Ukrainska'),
    L(46, 'VI', 'VIE,VN', 1258, 84, 'US', 'Tiếng Việt', 'Tieng Viet'),
    # --- 2 langues ajoutees par la demande 162 : irlandais (page 850,
    # pays 353 Irlande) et maltais (page 853, Latin-3, pour c, g, z
    # pointes et h barre ; pays 356 Malte) ; clavier du Royaume-Uni (KEYB
    # n'a pas de disposition irlandaise ni maltaise) ---
    L(47, 'GA', 'GLE', 850, 353, 'UK', 'Gaeilge', 'Gaeilge'),
    L(48, 'MT', 'MLT', 853, 356, 'UK', 'Malti', 'Malti'),
]
NLANG = len(LANGS)
NEW = list(range(15, NLANG))

def by_code(code):
    for l in LANGS:
        if l['code'] == code:
            return l
    raise KeyError(code)

# ---------------------------------------------------------------------
# Pages de codes ISCII (une par ecriture de l'Inde) : numeros des pages
# ISCII de Windows et de .NET (57002 a 57011), meme disposition ISCII-91
# pour toutes les ecritures (l'octet donne la meme lettre "abstraite") ;
# 57006 (assamais) n'est pas utilisee.
# ---------------------------------------------------------------------
ISCII_SCRIPTS = [
    # numero d'ecriture, page, bloc Unicode, nom
    (0, 57002, 0x0900, 'devanagari'),
    (1, 57003, 0x0980, 'bengali'),
    (2, 57004, 0x0B80, 'tamoul'),
    (3, 57005, 0x0C00, 'telougou'),
    (4, 57007, 0x0B00, 'odia'),
    (5, 57008, 0x0C80, 'kannada'),
    (6, 57009, 0x0D00, 'malayalam'),
    (7, 57010, 0x0A80, 'gujarati'),
    (8, 57011, 0x0A00, 'gurmukhi'),
]
ISCII_CP = dict((cp, (s, base)) for s, cp, base, nm in ISCII_SCRIPTS)

# octet ISCII-91 -> decalage dans le bloc (devanagari : 0900h + decalage)
ISCII_OFS = {
    0xA1: 0x01, 0xA2: 0x02, 0xA3: 0x03, 0xA4: 0x05, 0xA5: 0x06, 0xA6: 0x07, 0xA7: 0x08,
    0xA8: 0x09, 0xA9: 0x0A, 0xAA: 0x0B, 0xAB: 0x0E, 0xAC: 0x0F, 0xAD: 0x10, 0xAE: 0x0D,
    0xAF: 0x12, 0xB0: 0x13, 0xB1: 0x14, 0xB2: 0x11,
    0xB3: 0x15, 0xB4: 0x16, 0xB5: 0x17, 0xB6: 0x18, 0xB7: 0x19, 0xB8: 0x1A, 0xB9: 0x1B,
    0xBA: 0x1C, 0xBB: 0x1D, 0xBC: 0x1E, 0xBD: 0x1F, 0xBE: 0x20, 0xBF: 0x21, 0xC0: 0x22,
    0xC1: 0x23, 0xC2: 0x24, 0xC3: 0x25, 0xC4: 0x26, 0xC5: 0x27, 0xC6: 0x28, 0xC7: 0x29,
    0xC8: 0x2A, 0xC9: 0x2B, 0xCA: 0x2C, 0xCB: 0x2D, 0xCC: 0x2E, 0xCD: 0x2F, 0xCE: 0x5F,
    0xCF: 0x30, 0xD0: 0x31, 0xD1: 0x32, 0xD2: 0x33, 0xD3: 0x34, 0xD4: 0x35, 0xD5: 0x36,
    0xD6: 0x37, 0xD7: 0x38, 0xD8: 0x39,
    0xDA: 0x3E, 0xDB: 0x3F, 0xDC: 0x40, 0xDD: 0x41, 0xDE: 0x42, 0xDF: 0x43, 0xE0: 0x46,
    0xE1: 0x47, 0xE2: 0x48, 0xE3: 0x45, 0xE4: 0x4A, 0xE5: 0x4B, 0xE6: 0x4C, 0xE7: 0x49,
    0xE8: 0x4D, 0xE9: 0x3C, 0xEA: 0x64,
    0xF1: 0x66, 0xF2: 0x67, 0xF3: 0x68, 0xF4: 0x69, 0xF5: 0x6A, 0xF6: 0x6B, 0xF7: 0x6C,
    0xF8: 0x6D, 0xF9: 0x6E, 0xFA: 0x6F,
}
# extensions d'OS2-Zero (octets 80h a 9Fh, libres dans ISCII-91) : lettres
# d'une ecriture qui n'ont pas de place dans ISCII-91
ISCII_EXT = {
    8: {0x80: 0x0A70, 0x81: 0x0A71, 0x82: 0x0A5C},             # gurmukhi : tippi, addak, rra
    6: {0x80: 0x0D7A, 0x81: 0x0D7B, 0x82: 0x0D7C, 0x83: 0x0D7D, 0x84: 0x0D7E, 0x85: 0x0D7F,
        0x86: 0x0D57},                                          # malayalam : chillus, au
    1: {0x80: 0x09CE, 0x81: 0x09D7},                            # bengali : khanda ta, au
    4: {0x80: 0x0B71, 0x81: 0x0B57},                            # odia : wa, au
    2: {0x80: 0x0BD7},                                          # tamoul : au
    5: {0x80: 0x0CD5, 0x81: 0x0CD6},                            # kannada : longueurs
    3: {0x80: 0x0C56},                                          # telougou : ai
}


def iscii_table(s):
    """Unicode -> octet ISCII pour l'ecriture s (et lettres a nukta)"""
    base = ISCII_SCRIPTS[s][2]
    t = {}
    for b, o in ISCII_OFS.items():
        t[chr(base + o)] = bytes([b])
    for b, u in ISCII_EXT.get(s, {}).items():
        t[chr(u)] = bytes([b])
    # danda et double danda (communs, bloc devanagari)
    t['\u0964'] = b'\xEA'
    t['\u0965'] = b'\xEA\xEA'
    return t


def iscii(txt, s):
    t = iscii_table(s)
    base = ISCII_SCRIPTS[s][2]
    # NFC : voyelles en deux parties gardees entieres (un octet ISCII),
    # lettres a nukta decomposees (lettre + nukta E9h)
    txt = unicodedata.normalize('NFC', txt)
    out = bytearray()
    for c in txt:
        if c in ('\u200C', '\u200D'):
            # ZWNJ / ZWJ : halant explicite / halant doux d'ISCII
            if out and out[-1] == 0xE8:
                out.append(0xE8 if c == '\u200C' else 0xE9)
            continue
        if ord(c) < 128:
            out.append(ord(c))
        elif c in t:
            out += t[c]
        else:
            d = unicodedata.normalize('NFD', c)
            if len(d) > 1 and all(x in t for x in d):
                for x in d:
                    out += t[x]
            else:
                raise ValueError('ISCII (%s) : %r (U+%04X) absent' % (ISCII_SCRIPTS[s][3], c, ord(c)))
    return bytes(out)


# ---------------------------------------------------------------------
# Vietnamien, page 1258 : lettres de base (avec circonflexe, breve, corne)
# dans la page, ton en caractere combinant (CCh grave, ECh aigu, DEh
# tilde, D2h crochet, F2h point dessous)
# ---------------------------------------------------------------------
VN_TONES = {'\u0300': 0xCC, '\u0301': 0xEC, '\u0303': 0xDE, '\u0309': 0xD2, '\u0323': 0xF2}


def cp1258(txt):
    out = bytearray()
    for c in unicodedata.normalize('NFC', txt):
        try:
            out += c.encode('cp1258')
            continue
        except UnicodeEncodeError:
            pass
        d = unicodedata.normalize('NFD', c)
        tone = [x for x in d if x in VN_TONES]
        rest = unicodedata.normalize('NFC', ''.join(x for x in d if x not in VN_TONES))
        out += rest.encode('cp1258')
        for x in tone:
            out.append(VN_TONES[x])
    return bytes(out)


# ---------------------------------------------------------------------
# Ecritures de droite a gauche : hebreu (page 862) et ourdou (page 1006,
# formes de presentation) en ordre visuel, comme l'arabe (TOOLS/CP864.PY)
# ---------------------------------------------------------------------
cp864 = importlib.machinery.SourceFileLoader('cp864', os.path.join(HERE, 'CP864.PY')).load_module()
# page 853 (Latin-3, maltais) : codec 'cp853' declare par CP853.PY
importlib.machinery.SourceFileLoader('cp853', os.path.join(HERE, 'CP853.PY')).load_module()

# lettres de l'ourdou qui ne se lient qu'a la precedente
UR_RJOIN = set('\u0622\u0623\u0624\u0625\u0627\u0629\u062F\u0630\u0631\u0632\u0648'
               '\u0688\u0691\u0698\u06C0\u06C3\u06D2\u06D3')
UR_NJOIN = set('\u0621')
# lettres de l'ourdou remplacees par leur forme de la page 1006
UR_SUBST = {'\u06A9': '\u0643', '\u06CC': '\u064A', '\u0649': '\u064A', '\u06BE': '\u06BE',
            '\u06C3': '\u0629', '\u06C2': '\u06C1',
            # ddal : la page 1006 le code par la forme de dahal (U+FB84) ;
            # heh arabe : heh goal de l'ourdou
            '\u0688': '\u068C', '\u0647': '\u06C1'}
ENC1006 = {}
for _b in range(0xA0, 0x100):
    try:
        ENC1006[bytes([_b]).decode('cp1006')] = _b
    except UnicodeDecodeError:
        pass


def ur_letter(c):
    return ('\u0621' <= c <= '\u064A') or ('\u0671' <= c <= '\u06D3') or c == '\u0640'


def ur_form(c, form):
    """octet de la page 1006 pour la lettre c a la forme demandee (ou une
    forme voisine que la page possede)"""
    c = UR_SUBST.get(c, c)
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
        if p in ENC1006:
            return ENC1006[p]
    if c in ENC1006:
        return ENC1006[c]
    raise ValueError('page 1006 : %r (U+%04X) absent' % (c, ord(c)))


def ur_shape(t):
    """formes contextuelles de l'ourdou : liste d'octets (None : caractere
    hors de l'ecriture arabe, garde tel quel)"""
    out = []
    n = len(t)
    for i, c in enumerate(t):
        if not ur_letter(c):
            out.append(None)
            continue
        prev = t[i - 1] if i > 0 else ''
        nxt = t[i + 1] if i + 1 < n else ''
        jp = prev != '' and ur_letter(prev) and prev not in UR_RJOIN and prev not in UR_NJOIN
        jn = (c not in UR_RJOIN and c not in UR_NJOIN and nxt != '' and ur_letter(nxt))
        if c in UR_NJOIN:
            jp = False
        f = 'MEDIAL' if jp and jn else 'FINAL' if jp else 'INITIAL' if jn else 'ISOLATED'
        out.append(ur_form(c, f))
    return out


DIGITS_UR = dict((chr(0x06F0 + i), 0xA1 + i) for i in range(10))
PUNCT_UR = {'\u060C': 0xAB, '\u061B': 0xAC, '\u061F': 0xAE, '\u06D4': ord('.')}


def visual_rtl(s, cp):
    """texte hebreu (862) ou ourdou (1006) en ordre logique -> octets en
    ordre visuel (paragraphe de droite a gauche, suites latines et
    chiffres dans leur ordre ; le ~ reste devant la lettre qu'il marque)"""
    marks = set()
    t = ''
    for c in s:
        if c == '~':
            marks.add(len(t))
        else:
            t += c
    t = unicodedata.normalize('NFC', t)
    if cp == 1006:
        shp = ur_shape(t)
    n = len(t)

    def kind(c):
        if '\u0590' <= c <= '\u05FF' or '\u0600' <= c <= '\u06FF' and c not in DIGITS_UR:
            return 'R'
        if c.isalnum() or c in '%' or c in DIGITS_UR:
            return 'L'
        return 'N'
    ks = [kind(c) for c in t]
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
        if p in marks:
            out.append(ord('~'))
        c = t[p]
        if ks[p] == 'R' and c in cp864.MIRROR:
            c = cp864.MIRROR[c]
        if ord(c) < 128:
            out.append(ord(c))
        elif cp == 1006 and shp[p] is not None:
            out.append(shp[p])
        elif cp == 1006 and c in DIGITS_UR:
            out.append(DIGITS_UR[c])
        elif cp == 1006 and c in PUNCT_UR:
            out.append(PUNCT_UR[c])
        elif cp == 862:
            out += c.encode('cp862')
        else:
            raise ValueError('page %d : %r absent' % (cp, c))
    return bytes(out)


# ---------------------------------------------------------------------
# Conversion d'un texte de la langue n
# ---------------------------------------------------------------------
# ponctuation typographique absente des pages : remplacee
PUNCT = {'\u2019': "'", '\u2018': "'", '\u02BC': "'", '\u201C': '"', '\u201D': '"', '\u201E': '"',
         '\u2013': '-', '\u2014': '-', '\u2026': '...', '\u00A0': ' ', '\u202F': ' ', '\u2009': ' ',
         '\u2212': '-', '\u2011': '-'}
CODEC = {850: 'cp850', 852: 'cp852', 853: 'cp853', 857: 'cp857', 866: 'cp866', 869: 'cp869', 874: 'cp874',
         921: 'iso8859_13', 1048: 'kz1048', 1125: 'cp1125'}
RO852 = str.maketrans('șțȘȚ', 'şţŞŢ')


def enc(txt, n):
    l = LANGS[n]
    cp = l['cp']
    keep = {850: '«»', 852: '«»', 853: '«»', 921: '„“”«»', 1258: '“”‘’«»–—…', 874: '“”‘’–—…'}.get(cp, '')
    t = ''.join(c if c in keep else PUNCT.get(c, c) for c in txt)
    if l['code'] == 'BG':
        t = t.replace('ѝ', 'и').replace('Ѝ', 'И')
    if cp == 852:
        t = t.translate(RO852)
    if cp in (862, 1006):
        return visual_rtl(t, cp)
    if cp == 1258:
        return cp1258(t)
    if cp in ISCII_CP:
        return iscii(t, ISCII_CP[cp][0])
    try:
        return t.encode(CODEC[cp])
    except UnicodeEncodeError as e:
        raise ValueError('%s (page %d) : %r' % (l['code'], cp, t[e.start:e.end]))


# ---------------------------------------------------------------------
# Traductions (TOOLS/TRAD/<code>.TXT)
# ---------------------------------------------------------------------
def cle(s):
    """cle d'un texte d'origine : 6 chiffres hexadecimaux (CRC-32 de son
    UTF-8, 24 bits de poids faible ; MKLANGS.PY refuse deux textes de meme
    cle)"""
    return '%06X' % (zlib.crc32(s.encode('utf-8')) & 0xFFFFFF)


def trad(n):
    """traductions de la langue n : {section: {cle: texte}}"""
    code = LANGS[n]['code']
    path = os.path.join(TRAD, code + '.TXT')
    r = {}
    if not os.path.exists(path):
        return r
    sec = None
    for ln in open(path, encoding='utf-8'):
        ln = ln.rstrip('\n').rstrip('\r')
        if not ln.strip() or ln.startswith('#'):
            continue
        if ln.startswith('[') and ln.endswith(']'):
            sec = ln[1:-1]
            r.setdefault(sec, {})
            continue
        if '\t' not in ln:
            raise ValueError('%s : ligne sans tabulation : %r' % (path, ln))
        k, v = ln.split('\t', 1)
        k = k.strip().upper()
        if k in r[sec]:
            raise ValueError('%s : cle en double %s' % (path, k))
        r[sec][k] = v
    return r


def lit(b, sep='\n        + '):
    """octets -> expression Pascal : 'texte'#$82..., coupee en lignes"""
    parts = []
    cur = ''
    inq = False
    for x in b:
        if 32 <= x < 127 and x != 39:
            if not inq:
                cur += "'"
                inq = True
            cur += chr(x)
        else:
            if inq:
                cur += "'"
                inq = False
            cur += '#39' if x == 39 else '#$%02X' % x
        if len(cur) > 70 and not inq:
            parts.append(cur)
            cur = ''
    if inq:
        cur += "'"
    if cur:
        parts.append(cur)
    if not parts:
        return "''"
    return sep.join(parts)


def blob(texts, name, width=254):
    """lignes Pascal d'un bloc de textes : une constante Name (tableau de
    chaines de 254 octets, les textes mis bout a bout, chacun precede de
    sa longueur) ; rend (lignes, decalages). 254 et non 255 : le runtime
    d'OS2PC copie une chaine en 254 caracteres au plus (octet de longueur,
    254 caracteres et NUL), le 255e caractere d'un morceau se perdait."""
    data = bytearray()
    ofs = []
    for b in texts:
        if len(b) > 254:
            raise ValueError('texte de plus de 254 octets : %r' % b[:40])
        ofs.append(len(data))
        data.append(len(b))
        data += b
    chunks = [bytes(data[i:i + width]) for i in range(0, len(data), width)] or [b'']
    out = ['  %s : Array[0..%d] Of String[%d] = (' % (name, len(chunks) - 1, width)]
    for i, c in enumerate(chunks):
        out.append('    ' + lit(c, '\n    + ') + (',' if i < len(chunks) - 1 else ');'))
    return out, ofs
