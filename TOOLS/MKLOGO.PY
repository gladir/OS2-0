# MKLOGO.PY - fabrique le logo de l'ecran de demarrage, ecrit directement
# dans KERNEL/OS2KRNL.PAS (pas de fichier inclus : le bloc entre les lignes
# "{ --- Logo : debut ..." et "{ --- Logo : fin ..." est remplace).
#
#   python3 TOOLS/MKLOGO.PY IMAGE/LOGO_OS2ZERO.png KERNEL/OS2KRNL.PAS
#
# Le logo "OS/2 ZERO (CLONE)" est recadre, reduit a 128 x 172 points et
# trame (Floyd-Steinberg) dans une palette de 16 couleurs : 7 couleurs de
# l'interface (noir, bleu fonce du titre, vert des coches, gris clair,
# gris fonce, blanc, fond sombre) et 9 teintes du logo (k-moyennes sur ses
# points clairs, plus deux gris bleutes sombres). Le noyau programme cette
# palette dans le DAC du mode 640 x 480 x 16 couleurs (mode 12h).
# Necessite Pillow (PIL). Le source du noyau contient deja le resultat :
# la construction (BUILD.sh, BUILD.BAT) n'a pas besoin de Python.
import sys, random
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
BEGIN = '{ --- Logo : debut (bloc ecrit par TOOLS/MKLOGO.PY, ne pas modifier a la main) --- }'
END = '{ --- Logo : fin --- }'
im = Image.open(src).convert('RGB')
crop = im.crop((318, 40, 706, 560))
H = 172
W = 128
small = crop.resize((W, H), Image.LANCZOS)
px = [small.getpixel((x, y)) for y in range(H) for x in range(W)]
bright = [p for p in px if sum(p) > 200]
random.seed(1)

def kmeans(pts, k, it=25):
    c = random.sample(pts, k)
    for _ in range(it):
        g = [[] for _ in range(k)]
        for p in pts:
            j = min(range(k), key=lambda i: sum((p[t] - c[i][t]) ** 2 for t in range(3)))
            g[j].append(p)
        c = [tuple(sum(q[t] for q in gg) // len(gg) for t in range(3)) if gg else c[i] for i, gg in enumerate(g)]
    return c

lc = sorted(kmeans(bright, 7), key=sum)
pal = [(0, 0, 0), (0, 0, 128), (0, 128, 0), (192, 192, 192), (128, 128, 128), (255, 255, 255), (20, 28, 36),
       (36, 48, 60), (10, 18, 28)] + lc
pimg = Image.new('P', (1, 1))
pimg.putpalette([c for t in pal for c in t] + [0] * (768 - 48))
q = small.quantize(palette=pimg, dither=Image.FLOYDSTEINBERG)
data = []
for y in range(H):
    for x in range(0, W, 2):
        data.append((q.getpixel((x, y)) << 4) | q.getpixel((x + 1, y)))
out = []
out.append(BEGIN)
out.append('{ Logo de l\'ecran de demarrage (fabrique par TOOLS/MKLOGO.PY depuis')
out.append('  IMAGE/LOGO_OS2ZERO.png) : %d x %d points, 4 bits par point (deux' % (W, H))
out.append('  points par octet, le premier dans les bits forts), palette de 16')
out.append('  couleurs (rouge, vert, bleu sur 8 bits). }')
out.append('')
out.append('Const')
out.append('  SplLogoW = %d;' % W)
out.append('  SplLogoH = %d;' % H)
out.append('  SplPal : Array[0..47] Of Byte = (')
v = [c for t in pal for c in t]
for i in range(0, 48, 12):
    out.append('    ' + ', '.join('%d' % b for b in v[i:i + 12]) + (',' if i + 12 < 48 else ');'))
out.append('  SplLogo : Array[0..%d] Of Byte = (' % (len(data) - 1))
for i in range(0, len(data), 20):
    out.append('    ' + ','.join('$%02X' % b for b in data[i:i + 20]) + (',' if i + 20 < len(data) else ');'))
out.append(END)
src_pas = open(dst, encoding='latin-1').read()
i = src_pas.index(BEGIN)
j = src_pas.index(END, i) + len(END)
src_pas = src_pas[:i] + '\n'.join(out) + src_pas[j:]
open(dst, 'w', encoding='latin-1', newline='\n').write(src_pas)
print('%s : logo %d x %d, %d octets' % (dst, W, H, len(data)))
