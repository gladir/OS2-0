# MKSONS.PY - fabrique les sons du systeme d'OS2-Zero (demande 174) :
# des fichiers WAV courts et originaux (22 050 Hz, 16 bits, mono), synthetises
# ici (sinus, harmoniques, enveloppes), ranges dans IMAGE/SONS. BUILD.sh et
# BUILD.BAT copient deja IMAGE/SONS/*.WAV sur le CD ; INSTALL.EXE les met
# dans le composant Multimedia. MDM.DLL les joue (MDMSYSSOUND) ; les noms
# par defaut sont dans la table SysDefFile de DLL/MDM.PAS.
#
#   python3 TOOLS/MKSONS.PY IMAGE/SONS
#
# Les WAV sont dans le depot : la construction n'a pas besoin de Python.
# Chaque son tient dans 128 Ko (SYSMAX de MDM.DLL).
import math, struct, sys, os

RATE = 22050
out = sys.argv[1] if len(sys.argv) > 1 else 'IMAGE/SONS'


def note(f, dur, amp=0.5, att=0.005, dec=3.0, harm=(1.0, 0.3, 0.12), t0=0.0, total=None):
    """une note : fondamentale + harmoniques, attaque courte, decroissance
    exponentielle ; rendue comme liste d'echantillons a partir de t0"""
    n = int(dur * RATE)
    s = []
    for i in range(n):
        t = i / RATE
        e = min(1.0, t / att) * math.exp(-dec * t)
        v = 0.0
        for k, a in enumerate(harm):
            v += a * math.sin(2 * math.pi * f * (k + 1) * t)
        s.append(amp * e * v / sum(harm))
    return s


def mix(parts, length):
    buf = [0.0] * int(length * RATE)
    for t0, smp in parts:
        o = int(t0 * RATE)
        for i, v in enumerate(smp):
            if o + i < len(buf):
                buf[o + i] += v
    return buf


def fade(buf, ms=20):
    n = int(ms / 1000 * RATE)
    for i in range(min(n, len(buf))):
        buf[len(buf) - 1 - i] *= i / n
    return buf


def write(name, buf):
    pk = max(1e-9, max(abs(v) for v in buf))
    g = 0.7 / pk if pk > 0.7 else 1.0
    data = b''.join(struct.pack('<h', max(-32767, min(32767, int(v * g * 32767)))) for v in buf)
    hdr = b'RIFF' + struct.pack('<I', 36 + len(data)) + b'WAVE'
    hdr += b'fmt ' + struct.pack('<IHHIIHH', 16, 1, 1, RATE, RATE * 2, 2, 16)
    hdr += b'data' + struct.pack('<I', len(data))
    p = os.path.join(out, name)
    with open(p, 'wb') as f:
        f.write(hdr + data)
    assert len(hdr + data) <= 131072, name
    print(p, len(hdr + data))


def glide(f1, f2, dur, amp=0.4):
    """glissando sinusoidal (phase continue) avec enveloppe en cloche"""
    n = int(dur * RATE)
    s = []
    ph = 0.0
    for i in range(n):
        x = i / n
        f = f1 * (f2 / f1) ** x
        ph += 2 * math.pi * f / RATE
        e = math.sin(math.pi * x) ** 0.7
        s.append(amp * e * (math.sin(ph) + 0.2 * math.sin(2 * ph)))
    return s


# demarrage : accord montant (do - sol - do - mi), tenu
write('SYSDEMAR.WAV', fade(mix([(0.00, note(261.63, 1.6, 0.35, dec=1.6)),
                                (0.15, note(392.00, 1.45, 0.30, dec=1.6)),
                                (0.30, note(523.25, 1.30, 0.30, dec=1.7)),
                                (0.45, note(659.26, 1.15, 0.28, dec=1.8))], 1.6), 80))
# arret : accord descendant
write('SYSARRET.WAV', fade(mix([(0.00, note(659.26, 1.3, 0.28, dec=2.0)),
                                (0.15, note(523.25, 1.15, 0.30, dec=2.0)),
                                (0.30, note(392.00, 1.00, 0.30, dec=2.0)),
                                (0.45, note(261.63, 0.85, 0.35, dec=2.2))], 1.3), 80))
# avertissement : deux notes graves repetees (la, fa)
write('SYSAVERT.WAV', fade(mix([(0.00, note(440.0, 0.25, 0.5, dec=8, harm=(1, 0.5, 0.3, 0.2))),
                                (0.18, note(349.23, 0.30, 0.5, dec=7, harm=(1, 0.5, 0.3, 0.2)))], 0.5)))
# information : petit carillon (mi aigu puis si)
write('SYSINFO.WAV', fade(mix([(0.00, note(1318.5, 0.5, 0.4, dec=6, harm=(1, 0.2, 0.05))),
                               (0.12, note(987.77, 0.5, 0.4, dec=6, harm=(1, 0.2, 0.05)))], 0.6)))
# erreur : son grave et rauque
write('SYSERREU.WAV', fade(mix([(0.00, note(196.0, 0.45, 0.5, dec=5, harm=(1, 0.7, 0.5, 0.35, 0.25))),
                                (0.00, note(207.65, 0.45, 0.4, dec=5, harm=(1, 0.6, 0.4)))], 0.45)))
# question : deux notes montantes (sol, re aigu)
write('SYSQUEST.WAV', fade(mix([(0.00, note(783.99, 0.3, 0.4, dec=7)),
                                (0.14, note(1174.66, 0.4, 0.4, dec=6))], 0.55)))
# ouverture / fermeture d'une fenetre : glissandos tres courts
write('SYSOUVRE.WAV', fade(glide(400, 1200, 0.12, 0.3), 10))
write('SYSFERME.WAV', fade(glide(1200, 400, 0.12, 0.3), 10))
# reduction / agrandissement
write('SYSREDUI.WAV', fade(glide(900, 300, 0.09, 0.25), 10))
write('SYSAGRAN.WAV', fade(glide(300, 900, 0.09, 0.25), 10))
# debut d'un glisser : clic leger
write('SYSGLISS.WAV', fade(note(1760.0, 0.05, 0.3, att=0.001, dec=60, harm=(1, 0.3)), 5))
# depot : petit "plop" (note qui descend vite)
write('SYSDEPOS.WAV', fade(glide(700, 250, 0.10, 0.45), 10))
# suppression : bruit filtre qui s'eteint (froissement)
import random
random.seed(174)
b = []
lp = 0.0
for i in range(int(0.35 * RATE)):
    t = i / RATE
    lp += 0.25 * (random.uniform(-1, 1) - lp)
    b.append(0.6 * lp * math.exp(-9 * t) * min(1, t / 0.01))
write('SYSSUPPR.WAV', fade(b))
