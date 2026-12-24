# MKMODS.PY - compose les modules d'exemple de Zero Scream Tracker (ST.PAS)
# et les ecrit dans IMAGE/ST : musiques originales, echantillons synthetises
# (aucune donnee copiee d'un autre module ou d'un autre logiciel).
#
#   python3 TOOLS/MKMODS.PY IMAGE/ST
#
# Modules produits (noms 8.3) :
#   ETOILES.MOD  ProTracker M.K., 4 canaux, 31 instruments
#   CASCADE.STM  Scream Tracker 2 (STM), 4 canaux, effets A a J
#   HORIZON.MOD  8 canaux (8CHN), accords, echo, boucle de pattern
#   RETRO.MOD    ancien format Soundtracker a 15 instruments (sans signature)
#
# Les echantillons sont fabriques par de petites formules (dents de scie,
# carre, sinus, bruit pseudo-aleatoire a graine fixe) en 8 bits signes ; les
# notes viennent de tables ecrites ici (accords, basse, melodies). Le
# resultat est deterministe : relancer le script redonne les memes octets.
# Python 3 seul (module math) ; les modules sont deja dans le depot : la
# construction (BUILD.sh, BUILD.BAT) n'a pas besoin de Python.
import math, os, struct, sys

OUT = sys.argv[1] if len(sys.argv) > 1 else 'IMAGE/ST'

NOTES = {'C-': 0, 'C#': 1, 'D-': 2, 'D#': 3, 'E-': 4, 'F-': 5, 'F#': 6,
         'G-': 7, 'G#': 8, 'A-': 9, 'A#': 10, 'B-': 11}
# periodes d'Amiga (finetune 0), octaves 1 a 3 de ProTracker
PER = [856, 808, 762, 720, 678, 640, 604, 570, 538, 508, 480, 453,
       428, 404, 381, 360, 339, 320, 302, 285, 269, 254, 240, 226,
       214, 202, 190, 180, 170, 160, 151, 143, 135, 127, 120, 113]


def nidx(s):
    """'C-2' -> (octave, demi-ton)"""
    return int(s[2]), NOTES[s[:2]]


def name_to_k(s):
    o, n = nidx(s)
    return o * 12 + n


K_NAMES = [k + o for o in '01234567' for k in
           ['C-', 'C#', 'D-', 'D#', 'E-', 'F-', 'F#', 'G-', 'G#', 'A-', 'A#', 'B-']]


def k_to_name(k):
    return K_NAMES[k]


# ------------------------------------------------------------------ sons
class Rnd:
    def __init__(self, s):
        self.s = s

    def next(self):
        self.s = (self.s * 1103515245 + 12345) & 0x7FFFFFFF
        return (self.s >> 8) / float(1 << 23) * 2.0 - 1.0


def clip8(v):
    v = int(round(v))
    return max(-127, min(127, v))


def to_bytes(xs):
    return bytes([(clip8(x) & 255) for x in xs])


def saw_cycle(n, harm=12):
    # dent de scie a bande limitee (somme de sinus) : moins dure a l'oreille
    out = []
    for i in range(n):
        v = 0.0
        for h in range(1, harm + 1):
            v += math.sin(2 * math.pi * h * i / n) / h
        out.append(v)
    m = max(abs(x) for x in out)
    return [x / m for x in out]


def square_cycle(n, duty=0.5, harm=15):
    out = []
    for i in range(n):
        v = 0.0
        for h in range(1, harm + 1):
            v += math.sin(math.pi * h * duty) * math.cos(2 * math.pi * h * (i / n - duty / 2)) / h
        out.append(v)
    m = max(abs(x) for x in out)
    return [x / m for x in out]


def s_bass():
    # basse : dent de scie douce, 32 points par periode, attaque puis boucle
    cyc = saw_cycle(32, 6)
    data = []
    for c in range(48):
        f = 1.0 - 0.5 * min(1.0, c / 40.0)
        data += [x * 110 * f for x in cyc]
    return to_bytes(data), 32 * 40, 32 * 8


def s_pluck(seed=7):
    # corde pincee (Karplus-Strong simplifie), sans boucle
    r = Rnd(seed)
    n = 64
    buf = [r.next() for _ in range(n)]
    out = []
    for i in range(7000):
        v = buf[i % n]
        nv = 0.5 * (buf[i % n] + buf[(i + 1) % n]) * 0.996
        buf[i % n] = nv
        out.append(v * 120)
    return to_bytes(out), 0, 0


def s_lead():
    # carre a 25 % : melodie, longue boucle
    cyc = square_cycle(32, 0.25, 10)
    data = []
    for c in range(64):
        data += [x * 90 for x in cyc]
    return to_bytes(data), 32 * 8, 32 * 56


def s_pad():
    # nappe : deux dents de scie legerement desaccordees (chorus)
    n = 4096
    a = saw_cycle(64, 8)
    out = []
    for i in range(n):
        p1 = a[(i * 2) % 64]
        p2 = a[int(i * 2 * 1.0117) % 64]
        out.append((p1 + p2) * 45)
    return to_bytes(out), 0, n


def s_kick():
    out = []
    ph = 0.0
    for i in range(2400):
        f = 120.0 * math.exp(-i / 500.0) + 45.0
        ph += 2 * math.pi * f / 8363.0
        out.append(math.sin(ph) * 127 * math.exp(-i / 900.0))
    return to_bytes(out), 0, 0


def s_snare(seed=3):
    r = Rnd(seed)
    out = []
    ph = 0.0
    for i in range(2600):
        ph += 2 * math.pi * 190.0 / 8363.0
        e = math.exp(-i / 450.0)
        out.append((r.next() * 100 + math.sin(ph) * 50 * math.exp(-i / 200.0)) * e)
    return to_bytes(out), 0, 0


def s_hat(seed=11):
    r = Rnd(seed)
    out = []
    last = 0.0
    for i in range(900):
        v = r.next()
        hp = v - last
        last = v
        out.append(hp * 70 * math.exp(-i / 160.0))
    return to_bytes(out), 0, 0


def s_bell():
    out = []
    for i in range(6000):
        t = i / 8363.0
        v = (math.sin(2 * math.pi * 523.25 * t) + 0.5 * math.sin(2 * math.pi * 523.25 * 2.76 * t)
             + 0.25 * math.sin(2 * math.pi * 523.25 * 5.4 * t))
        out.append(v * 70 * math.exp(-t * 3.0))
    return to_bytes(out), 0, 0


def s_organ():
    n = 64
    cyc = []
    for i in range(n):
        x = 2 * math.pi * i / n
        cyc.append(math.sin(x) + 0.5 * math.sin(2 * x) + 0.3 * math.sin(4 * x))
    m = max(abs(v) for v in cyc)
    data = []
    for c in range(32):
        data += [v / m * 100 for v in cyc]
    return to_bytes(data), 0, 64 * 32


def s_sine():
    n = 32
    data = []
    for c in range(32):
        data += [math.sin(2 * math.pi * i / n) * 115 for i in range(n)]
    return to_bytes(data), 0, 32 * 32


# ------------------------------------------------------------ partition
class Song:
    def __init__(self, title, chans):
        self.title = title
        self.chans = chans
        self.samples = []     # (nom, octets, debut boucle, longueur boucle, volume, finetune)
        self.patterns = []    # [ligne][canal] = (note k ou None/'cut', instr, vol ou None, eff, param)
        self.orders = []
        self.restart = 0

    def add_sample(self, name, snd, vol=64, ft=0):
        data, ls, ll = snd
        if len(data) & 1:
            data += b'\x00'
        self.samples.append((name, data, ls & ~1, ll & ~1, vol, ft))
        return len(self.samples)

    def new_pattern(self):
        p = [[None] * self.chans for _ in range(64)]
        self.patterns.append(p)
        return p

    @staticmethod
    def put(p, row, ch, note=None, ins=0, vol=None, eff=0, par=0):
        if isinstance(note, str):
            note = name_to_k(note)
        p[row][ch] = (note, ins, vol, eff, par)


def fx(p, row, ch, eff, par):
    if row >= 64:
        return
    c = p[row][ch]
    if c is None:
        p[row][ch] = (None, 0, None, eff, par)
    else:
        p[row][ch] = (c[0], c[1], c[2], eff, par)


# --------------------------------------------------------------- ecriture
def mod_bytes(song, sig=b'M.K.', n_ins=31):
    out = bytearray()
    out += song.title.encode('ascii')[:20].ljust(20, b'\x00')
    for i in range(n_ins):
        if i < len(song.samples):
            name, data, ls, ll, vol, ft = song.samples[i]
            out += name.encode('ascii')[:22].ljust(22, b'\x00')
            out += struct.pack('>H', len(data) // 2)
            out += bytes([ft & 15, vol])
            if ll > 2:
                out += struct.pack('>HH', ls // 2, ll // 2)
            else:
                out += struct.pack('>HH', 0, 1)
        else:
            out += b'\x00' * 22 + struct.pack('>HBBHH', 0, 0, 0, 0, 1)
    out += bytes([len(song.orders), song.restart if n_ins == 31 else 120])
    orders = song.orders + [0] * (128 - len(song.orders))
    out += bytes(orders)
    if sig:
        out += sig
    for p in song.patterns:
        for row in p:
            for c in row:
                if c is None:
                    out += b'\x00\x00\x00\x00'
                    continue
                note, ins, vol, eff, par = c
                per = 0
                if note is not None:
                    k = note - 12          # octave 1 = premiere de la table
                    if k < 0 or k >= 36:
                        raise ValueError('note hors des octaves 1 a 3 : %s' % k_to_name(note))
                    per = PER[k]
                if vol is not None and eff == 0 and par == 0:
                    eff, par = 0xC, vol
                out += bytes([(ins & 0xF0) | (per >> 8), per & 255, ((ins & 15) << 4) | eff, par])
    for name, data, ls, ll, vol, ft in song.samples:
        d = bytearray(data)
        if len(d) >= 2:
            d[0] = 0
            d[1] = 0
        out += d
    return bytes(out)


STM_FX = {'A': 1, 'B': 2, 'C': 3, 'D': 4, 'E': 5, 'F': 6, 'G': 7, 'H': 8, 'I': 9, 'J': 10}


def stm_bytes(song, tempo=0x60):
    assert song.chans == 4
    hdr = bytearray()
    hdr += song.title.encode('ascii')[:20].ljust(20, b'\x00')
    hdr += b'!Scream!' + bytes([0x1A, 2, 2, 21, tempo, len(song.patterns), 64]) + b'\x00' * 13
    # positions des echantillons (alignees sur 16 octets)
    pos = 48 + 31 * 32 + 128 + 1024 * len(song.patterns)
    pos = (pos + 15) & ~15
    smp_hdr = bytearray()
    blobs = []
    for i in range(31):
        if i < len(song.samples):
            name, data, ls, ll, vol, ft = song.samples[i]
            c2 = int(round(8363 * 2 ** (ft / 96.0))) if ft else 8448
            le = ls + ll if ll > 2 else 0xFFFF
            smp_hdr += name.encode('ascii')[:12].ljust(12, b'\x00')
            smp_hdr += bytes([0, 0]) + struct.pack('<HHHHBBH', pos >> 4, len(data), ls if ll > 2 else 0, le, vol, 0, c2)
            smp_hdr += b'\x00' * 6
            blobs.append((pos, data))
            pos = (pos + len(data) + 15) & ~15
        else:
            smp_hdr += b'\x00' * 14 + struct.pack('<HHHHBBH', 0, 0, 0, 0xFFFF, 0, 0, 8448) + b'\x00' * 6
    orders = song.orders + [99] * (128 - len(song.orders))
    out = bytearray(hdr + smp_hdr + bytes(orders))
    for p in song.patterns:
        for row in p:
            for c in row:
                if c is None:
                    out += b'\xFF\x01\x80\x00'
                    continue
                note, ins, vol, eff, par = c
                if note is None:
                    nb = 0xFF
                elif note == 'cut':
                    nb = 0xFE
                else:
                    o, s = divmod(note, 12)
                    nb = (o << 4) | s
                v = 65 if vol is None else vol
                e = STM_FX[eff] if isinstance(eff, str) else 0
                if not isinstance(eff, str):
                    par = 0
                out += bytes([nb, ((ins & 31) << 3) | (v & 7), ((v >> 3) << 4) | e, par])
    for p0, data in blobs:
        while len(out) < p0:
            out.append(0)
        out += data
    while len(out) & 15:
        out.append(0)
    return bytes(out)


# ------------------------------------------------------------- morceaux
SCALE_MIN = [0, 2, 3, 5, 7, 8, 10]          # mineur naturel
SCALE_MAJ = [0, 2, 4, 5, 7, 9, 11]


def chord_notes(root, minor):
    return [root, root + (3 if minor else 4), root + 7]


def etoiles():
    """ETOILES.MOD : 4 canaux ; la mineur, progression Am F C G, arpeges,
    basse, melodie au carre avec vibrato, batterie (grosse caisse, caisse
    claire, charleston avec redeclenchement), glissements, boucle finale."""
    s = Song('Etoiles filantes', 4)
    BASS = s.add_sample('basse douce', s_bass(), 64)
    LEAD = s.add_sample('carre 25%', s_lead(), 48)
    KICK = s.add_sample('grosse caisse', s_kick(), 64)
    SNARE = s.add_sample('caisse claire', s_snare(), 56)
    HAT = s.add_sample('charleston', s_hat(), 40)
    PLUCK = s.add_sample('corde pincee', s_pluck(), 52)
    BELL = s.add_sample('cloche', s_bell(), 44, ft=2)
    s.add_sample('Zero Scream Tracker', (b'', 0, 0), 0)
    s.add_sample('exemple original OS2-Zero', (b'', 0, 0), 0)
    prog = [('A-', True), ('F-', False), ('C-', False), ('G-', False)]
    roots = {'A-': 9, 'F-': 5, 'C-': 0, 'G-': 7}

    def drums(p, fill=False):
        for r in range(0, 64, 16):
            Song.put(p, r, 3, 'C-2', KICK)
            Song.put(p, r + 8, 3, 'C-2', SNARE)
            Song.put(p, r + 4, 3, 'G-3', HAT, 32)
            Song.put(p, r + 12, 3, 'G-3', HAT, 28)
            Song.put(p, r + 10, 3, 'C-2', KICK, 48)
        if fill:
            for r in range(56, 64, 2):
                Song.put(p, r, 3, 'D-2', SNARE, 30 + (r - 56) * 4)
            fx(p, 62, 3, 0xE, 0x93)             # redeclenchement
        else:
            Song.put(p, 60, 3, 'G-3', HAT, 36)
            fx(p, 60, 3, 0xE, 0x92)

    def bass(p, pat_chords):
        for i, (rt, mn) in enumerate(pat_chords):
            b = 12 + roots[rt]
            for r in range(0, 16, 4):
                nn = b if r != 12 else b + 7
                Song.put(p, i * 16 + r, 0, k_to_name(nn), BASS)
            fx(p, i * 16 + 15, 0, 0xA, 0x04)

    def arps(p, pat_chords, ch, ins, vol=36):
        for i, (rt, mn) in enumerate(pat_chords):
            n = 24 + roots[rt]
            Song.put(p, i * 16, ch, k_to_name(n), ins, vol)
            for r in range(16):
                fx(p, i * 16 + r, ch, 0x0, 0x37 if mn else 0x47)
            fx(p, i * 16 + 14, ch, 0xA, 0x08)

    melody_a = ['E-3', None, 'D-3', 'C-3', 'B-2', None, 'C-3', 'A-2',
                'A-2', None, 'C-3', None, 'F-3', None, 'E-3', None]
    melody_b = ['G-3', None, 'E-3', None, 'D-3', 'C-3', 'D-3', None,
                'E-3', None, None, 'D-3', 'C-3', None, 'B-2', None]

    def lead(p, mel, ins, octave_up=False):
        r = 0
        for m in mel + mel[::-1]:
            if m is not None:
                if octave_up:
                    m = m[:2] + str(int(m[2]) + 0)
                Song.put(p, r, 2, m, ins)
                fx(p, r + 2, 2, 0x4, 0x34)
                fx(p, r + 3, 2, 0x4, 0x00)
            r += 2
        Song.put(p, 62, 2, None, 0, None, 0xE, 0xC3)

    # 0 : introduction (arpeges seuls, entree progressive)
    p0 = s.new_pattern()
    arps(p0, prog, 1, PLUCK, 20)
    for r in range(0, 64, 8):
        Song.put(p0, r, 3, 'G-3', HAT, 16 + r // 4)
    Song.put(p0, 0, 0, 'A-1', BASS, 40)
    fx(p0, 0, 0, 0xF, 6)
    # 1 : basse + batterie + arpeges
    p1 = s.new_pattern()
    bass(p1, prog)
    arps(p1, prog, 1, PLUCK)
    drums(p1)
    # 2 : melodie A
    p2 = s.new_pattern()
    bass(p2, prog)
    arps(p2, prog, 1, PLUCK, 28)
    drums(p2)
    lead(p2, melody_a, LEAD)
    # 3 : melodie B, porte de ton et glissements
    p3 = s.new_pattern()
    bass(p3, prog)
    arps(p3, prog, 1, PLUCK, 28)
    drums(p3, fill=True)
    lead(p3, melody_b, LEAD)
    Song.put(p3, 48, 2, 'A-3', LEAD)
    fx(p3, 50, 2, 0x3, 0x08)
    Song.put(p3, 50, 2, 'E-3', 0)
    fx(p3, 50, 2, 0x3, 0x10)
    fx(p3, 52, 2, 0x3, 0x00)
    fx(p3, 56, 2, 0x2, 0x02)
    fx(p3, 58, 2, 0x1, 0x03)
    # 4 : pont : cloche, accords descendants, delai de note
    p4 = s.new_pattern()
    prog2 = [('F-', False), ('G-', False), ('A-', True), ('A-', True)]
    bass(p4, prog2)
    for i, (rt, mn) in enumerate(prog2):
        for j, n in enumerate(chord_notes(24 + roots[rt], mn)):
            Song.put(p4, i * 16 + j * 3, 1, k_to_name(n), BELL, 40 - j * 6)
            if j == 2:
                fx(p4, i * 16 + j * 3, 1, 0xE, 0xD2)
    drums(p4)
    for r in range(0, 64, 4):
        Song.put(p4, r, 2, k_to_name(36 - (r // 4) % 7), PLUCK, 24)
    fx(p4, 63, 2, 0xF, 5)
    # 5 : reprise plus rapide, tempo (BPM) change puis coupure de pattern
    p5 = s.new_pattern()
    bass(p5, prog)
    arps(p5, prog, 1, PLUCK, 32)
    drums(p5, fill=True)
    lead(p5, melody_a, LEAD)
    fx(p5, 0, 3, 0xF, 0x8C)                      # 140 BPM
    fx(p5, 47, 0, 0xD, 0x00)                     # coupure a la ligne 48
    # 6 : fin : accord tenu, volume qui descend, retour au debut
    p6 = s.new_pattern()
    Song.put(p6, 0, 0, 'A-1', BASS)
    Song.put(p6, 0, 1, 'A-2', BELL)
    Song.put(p6, 0, 2, 'E-3', LEAD, 40)
    Song.put(p6, 0, 3, 'C-2', KICK)
    fx(p6, 0, 3, 0xF, 0x7D)                      # 125 BPM
    for r in range(1, 31):
        fx(p6, r, 2, 0xA, 0x02)
        fx(p6, r, 0, 0xA, 0x01)
    Song.put(p6, 16, 1, 'E-2', BELL, 30)
    fx(p6, 31, 3, 0xF, 6)
    fx(p6, 31, 1, 0xB, 0x01)                     # boucle : ordre 1
    s.orders = [0, 1, 2, 3, 1, 2, 4, 5, 3, 6]
    return s


def cascade():
    """CASCADE.STM : Scream Tracker 2, 4 canaux ; arpeges J, vibrato H,
    glissements D, porte de ton G, tempo A, coupure C, colonne volume."""
    s = Song('Cascade', 4)
    ORG = s.add_sample('ORGUE.SMP', s_organ(), 48)
    BAS = s.add_sample('BASSE.SMP', s_bass(), 64)
    SIN = s.add_sample('SINUS.SMP', s_sine(), 50)
    KCK = s.add_sample('CAISSE.SMP', s_kick(), 64)
    SNR = s.add_sample('CLAIRE.SMP', s_snare(5), 50)
    HAT = s.add_sample('CHARLEST.SMP', s_hat(17), 36)
    prog = [(2, True), (10, False), (5, False), (0, False)]    # Rem, Sib, Fa, Do

    def base(p, arp_vol=40):
        for i, (rt, mn) in enumerate(prog):
            Song.put(p, i * 16, 0, k_to_name(12 + rt), BAS, 64)
            Song.put(p, i * 16 + 8, 0, k_to_name(12 + rt), BAS, 48)
            Song.put(p, i * 16 + 12, 0, k_to_name(24 + rt), BAS, 40)
            Song.put(p, i * 16, 1, k_to_name(24 + rt), ORG, arp_vol)
            for r in range(16):
                fx(p, i * 16 + r, 1, 'J', 0x37 if mn else 0x47)
            for r in range(0, 16, 4):
                Song.put(p, i * 16 + r, 3, 'C-2', KCK if r % 8 == 0 else SNR)
                Song.put(p, i * 16 + r + 2, 3, 'C-3', HAT, 30)

    mel = ['A-3', 'F-3', 'D-3', 'F-3', 'A-3', 'C-4', 'A#3', 'A-3',
           'G-3', 'A-3', 'F-3', 'D-3', 'E-3', 'F-3', 'G-3', 'E-3']
    p0 = s.new_pattern()
    base(p0, 24)
    fx(p0, 0, 2, 'A', 0x60)
    p1 = s.new_pattern()
    base(p1)
    for i, m in enumerate(mel):
        Song.put(p1, i * 4, 2, m, SIN, 50)
        fx(p1, i * 4 + 1, 2, 'H', 0x44)
        fx(p1, i * 4 + 2, 2, 'H', 0x44)
        fx(p1, i * 4 + 3, 2, 'D', 0x02)
    p2 = s.new_pattern()
    base(p2)
    for i, m in enumerate(mel[::-1]):
        Song.put(p2, i * 4, 2, m, SIN, 50)
        if i % 4 == 2:
            fx(p2, i * 4, 2, 'G', 0x20)
        else:
            fx(p2, i * 4 + 2, 2, 'H', 0x63)
    fx(p2, 32, 3, 'A', 0x50)                     # plus vite
    fx(p2, 59, 0, 'C', 0x00)                     # coupure
    p3 = s.new_pattern()
    base(p3, 30)
    Song.put(p3, 0, 2, 'D-4', SIN, 60)
    for r in range(1, 64):
        fx(p3, r, 2, 'D', 0x01 if r > 16 else 0x00)
        if r <= 16:
            fx(p3, r, 2, 'F', 0x01)
    fx(p3, 0, 3, 'A', 0x60)
    fx(p3, 63, 2, 'B', 0x01)
    s.orders = [0, 1, 2, 1, 3]
    return s


def horizon():
    """HORIZON.MOD : 8 canaux (8CHN) ; accords de nappe, echo par canaux
    retardes, tremolo, decalage d'echantillon, boucle de pattern (E6x),
    glissements fins, changement de tempo."""
    s = Song('Horizon (8 canaux)', 8)
    PAD = s.add_sample('nappe', s_pad(), 40)
    BAS = s.add_sample('basse', s_bass(), 64)
    BEL = s.add_sample('cloche', s_bell(), 48)
    KCK = s.add_sample('grosse caisse', s_kick(), 64)
    SNR = s.add_sample('caisse claire', s_snare(9), 52)
    HAT = s.add_sample('charleston', s_hat(23), 34)
    PLK = s.add_sample('corde', s_pluck(29), 50)
    prog = [(0, False), (9, True), (5, False), (7, False)]     # C Am F G
    pats = []
    for v in range(3):
        p = s.new_pattern()
        for i, (rt, mn) in enumerate(prog):
            for j, n in enumerate(chord_notes(24 + rt, mn)):
                Song.put(p, i * 16, j, k_to_name(n), PAD, 30)
                if v == 1:
                    fx(p, i * 16 + 4, j, 0x7, 0x44)
                    fx(p, i * 16 + 5, j, 0x7, 0x00)
            fx(p, i * 16 + 12, 0, 0xA, 0x03)
            Song.put(p, i * 16, 3, k_to_name(12 + rt), BAS)
            Song.put(p, i * 16 + 6, 3, k_to_name(12 + rt), BAS, 44)
            Song.put(p, i * 16 + 10, 3, k_to_name(19 + rt), BAS, 50)
            for r in range(0, 16, 4):
                Song.put(p, i * 16 + r, 4, 'C-2', KCK if r in (0, 8) else SNR)
                Song.put(p, i * 16 + r + 2, 5, 'A-3', HAT, 24 + 4 * (r // 4))
            if v >= 1:
                mel = [24 + rt + x for x in (12, 7, 4, 7)] if not mn else [24 + rt + x for x in (12, 7, 3, 7)]
                for q, n in enumerate(mel):
                    Song.put(p, i * 16 + q * 4, 6, k_to_name(min(n, 47)), BEL if v == 2 else PLK, 48)
                    # echo : meme note deux lignes plus tard, plus faible
                    Song.put(p, i * 16 + q * 4 + 2, 7, k_to_name(min(n, 47)), BEL if v == 2 else PLK, 18)
        if v == 2:
            fx(p, 0, 4, 0xE, 0x60)                # debut de boucle
            fx(p, 15, 4, 0xE, 0x61)               # une repetition
            fx(p, 32, 6, 0x9, 0x08)               # decalage d'echantillon
            fx(p, 40, 3, 0xE, 0x12)               # glissement fin
            fx(p, 48, 0, 0xE, 0xA4)
        pats.append(p)
    p = s.new_pattern()
    Song.put(p, 0, 0, 'C-2', PAD, 40)
    Song.put(p, 0, 1, 'E-2', PAD, 40)
    Song.put(p, 0, 2, 'G-2', PAD, 40)
    Song.put(p, 0, 3, 'C-1', BAS)
    Song.put(p, 0, 6, 'C-3', BEL)
    fx(p, 0, 4, 0xF, 0x70)                        # 112 BPM
    for r in range(4, 31):
        for c in range(3):
            fx(p, r, c, 0xA, 0x01)
    fx(p, 31, 4, 0xF, 0x7D)
    fx(p, 31, 5, 0xB, 0x00)
    s.orders = [0, 1, 2, 1, 2, 3]
    return s


def retro():
    """RETRO.MOD : format Soundtracker a 15 instruments (sans signature
    M.K.), effets de l'epoque : arpege, glissements, volume, vitesse."""
    s = Song('Retro 15 instr.', 4)
    SQ = s.add_sample('st-01:carre', (to_bytes([x * 80 for x in square_cycle(32, 0.5, 9)] * 16), 0, 512), 50)
    BS = s.add_sample('st-01:basse', s_bass(), 64)
    KK = s.add_sample('st-01:caisse', s_kick(), 64)
    NZ = s.add_sample('st-01:bruit', s_snare(31), 44)
    melody = ['C-3', 'E-3', 'G-3', 'E-3', 'F-3', 'A-3', 'C-3', 'A-2',
              'G-2', 'B-2', 'D-3', 'B-2', 'C-3', 'G-2', 'E-2', 'C-2']
    p0 = s.new_pattern()
    p1 = s.new_pattern()
    for pi, p in enumerate((p0, p1)):
        for i in range(16):
            r = i * 4
            m = melody[i] if pi == 0 else melody[(i * 5) % 16]
            Song.put(p, r, 0, m, SQ, 48)
            fx(p, r + 1, 0, 0x0, 0x47 if pi else 0x37)
            fx(p, r + 2, 0, 0x0, 0x47 if pi else 0x37)
            root = ['C-1', 'F-1', 'G-1', 'C-1'][i // 4]
            Song.put(p, r, 1, root, BS)
            if i % 2:
                fx(p, r + 2, 1, 0x2, 0x04)
            Song.put(p, r, 2, 'C-2', KK if i % 2 == 0 else NZ)
            Song.put(p, r + 2, 3, 'C-3', NZ, 16)
        fx(p0, 0, 2, 0xF, 5)
    s.orders = [0, 1, 0, 1]
    return s


def main():
    os.makedirs(OUT, exist_ok=True)
    for fn, data in (('ETOILES.MOD', mod_bytes(etoiles())),
                     ('CASCADE.STM', stm_bytes(cascade())),
                     ('HORIZON.MOD', mod_bytes(horizon(), b'8CHN')),
                     ('RETRO.MOD', mod_bytes(retro(), None, 15))):
        with open(os.path.join(OUT, fn), 'wb') as f:
            f.write(data)
        print('%-12s %7d octets' % (fn, len(data)))


main()
