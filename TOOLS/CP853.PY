# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: CP853 - module des outils hotes LANGUES.PY et MKSBCS.PY :
#   la page de codes 853 d'IBM (Latin-3, Europe du Sud : maltais,
#   esperanto, turc d'avant la page 857), que Python ne connait pas.
#
# Le module declare le codec 'cp853' aupres de Python (codecs.register) :
# ensuite texte.encode('cp853') et octets.decode('cp853') marchent comme
# pour les autres pages. La moitie haute suit la disposition de la page
# 850 (cadres, lettres accentuees aux memes places : a accent grave 85h,
# e accent grave 8Ah...) ; les lettres du Latin-3 prennent la place de
# celles de la 850 qui manquent : c, g, h, j, s, u avec circonflexe ou
# breve (esperanto), c et g pointes, h barre, z pointe (maltais), G breve,
# I pointe, i sans point, S cedille (turc). Octets sans caractere : AAh,
# D0h, D1h, DDh, EEh, F1h, FBh.
#
# Lettres du maltais : c pointe 91h (majuscule 92h), g pointe E5h (E4h),
# h barre E8h (E7h), z pointe BEh (BDh), a, e, i, o, u accent grave 85h,
# 8Ah, 8Dh, 95h, 97h (B7h, D4h, DEh, E3h, EBh).
#
# Emploi : depuis un autre outil,
#   import importlib.machinery
#   importlib.machinery.SourceFileLoader('cp853', '.../CP853.PY').load_module()
#   octets = texte.encode('cp853')
import codecs

# octets 80h a FFh (None : pas de caractere)
HIGH = [
    # 80h
    '\u00C7', '\u00FC', '\u00E9', '\u00E2', '\u00E4', '\u00E0', '\u0109', '\u00E7',
    '\u00EA', '\u00EB', '\u00E8', '\u00EF', '\u00EE', '\u00EC', '\u00C4', '\u0108',
    # 90h
    '\u00C9', '\u010B', '\u010A', '\u00F4', '\u00F6', '\u00F2', '\u00FB', '\u00F9',
    '\u0130', '\u00D6', '\u00DC', '\u011D', '\u00A3', '\u011C', '\u00D7', '\u0135',
    # A0h
    '\u00E1', '\u00ED', '\u00F3', '\u00FA', '\u00F1', '\u00D1', '\u011E', '\u011F',
    '\u0124', '\u0125', None, '\u00BD', '\u0134', '\u015F', '\u00AB', '\u00BB',
    # B0h
    '\u2591', '\u2592', '\u2593', '\u2502', '\u2524', '\u00C1', '\u00C2', '\u00C0',
    '\u015E', '\u2563', '\u2551', '\u2557', '\u255D', '\u017B', '\u017C', '\u2510',
    # C0h
    '\u2514', '\u2534', '\u252C', '\u251C', '\u2500', '\u253C', '\u015C', '\u015D',
    '\u255A', '\u2554', '\u2569', '\u2566', '\u2560', '\u2550', '\u256C', '\u00A4',
    # D0h
    None, None, '\u00CA', '\u00CB', '\u00C8', '\u0131', '\u00CD', '\u00CE',
    '\u00CF', '\u2518', '\u250C', '\u2588', '\u2584', None, '\u00CC', '\u2580',
    # E0h
    '\u00D3', '\u00DF', '\u00D4', '\u00D2', '\u0120', '\u0121', '\u00B5', '\u0126',
    '\u0127', '\u00DA', '\u00DB', '\u00D9', '\u016C', '\u016D', None, '\u00B4',
    # F0h
    '\u00AD', None, '\u2113', '\u0149', '\u02D8', '\u00A7', '\u00F7', '\u00B8',
    '\u00B0', '\u00A8', '\u02D9', None, '\u00B3', '\u00B2', '\u25A0', '\u00A0',
]
assert len(HIGH) == 128

DECODING_TABLE = ''.join(chr(i) for i in range(128)) + ''.join(c if c else '\uFFFE' for c in HIGH)
ENCODING_TABLE = codecs.charmap_build(DECODING_TABLE)


class Codec(codecs.Codec):
    def encode(self, s, errors='strict'):
        return codecs.charmap_encode(s, errors, ENCODING_TABLE)

    def decode(self, b, errors='strict'):
        return codecs.charmap_decode(b, errors, DECODING_TABLE)


def _search(name):
    if name.replace('-', '_').lower() not in ('cp853', 'ibm853'):
        return None
    c = Codec()
    return codecs.CodecInfo(name='cp853', encode=c.encode, decode=c.decode)


codecs.register(_search)
