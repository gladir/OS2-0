#!/usr/bin/env python3
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKCUISIN - outil hote : ecrit le texte et les vignettes de
#   Cuisiner dans APPS/CUISINE.PAS.
#
# MKCUISIN.PY - fabrique les donnees de l'application Cuisiner
# (APPS/CUISINE.PAS) a partir des pages de la section Cuisine du site de
# l'auteur (https://www.gladir.com/CUISINE/) et de leurs photos. Le bloc
# entre les lignes "{ --- Donnees : debut ..." et "{ --- Donnees : fin ..."
# de CUISINE.PAS est remplace (pas de fichier inclus).
#
#   python3 TOOLS/MKCUISIN.PY <pages> <photos> APPS/CUISINE.PAS
#
# <pages>  : repertoire des pages HTML (ISO-8859-1) : index.htm,
#            recettes.htm, sauce-spaghetti.htm, sauce-aux-champignons.htm,
#            ingredients.htm, les cinq pages ingredients-*.htm et les six
#            pages de l'annexe ; la page du pate a la viande (recette de
#            l'auteur, absente du site) est ecrite plus bas (EXTRA) ;
# <photos> : repertoire des photos des pages (brochettes-aux-boeufs1.jpeg,
#            sauce-spaghetti-etape-1.png...) et des six photos brutes du
#            pate a la viande (pate-a-la-viande-1.jpg a -6.jpg, voir PREP).
#
# Ce qui est ecrit dans CUISINE.PAS :
# - TXP : le texte (page de codes 850) dans des reservoirs de 254
#   caracteres (POOL ; une chaine d'OS2PC garde 254 caracteres au plus,
#   suivis d'un NUL), mis bout a bout ; les pages sont des
#   suites de blocs (une lettre de sorte, le texte, #1 a la fin du bloc,
#   #2 entre les champs, #3 pour un saut de ligne dans une case) ; DocOff
#   donne le debut de chaque page, IngOff celui de chaque ingredient
#   (francais, anglais, espagnol, latin, description, categories) ;
# - les vignettes des photos (96 x 72 pour les repas, 72 x 96 pour les
#   etapes de la sauce a spaghetti et du pate a la viande, 96 x 128 pour
#   leur photo principale),
#   recadrees, reduites et tramees (Floyd-Steinberg) dans une palette
#   commune de 92 couleurs : un caractere imprimable par point (code 32 a
#   126 sans l'apostrophe et les accolades) dans les reservoirs PXP.
# Seuls les points des photos sont gardes (les metadonnees EXIF des
# fichiers, dont la position GPS, ne vont pas dans le source).
# Necessite Pillow (PIL). Le source de CUISINE.PAS contient deja le
# resultat : la construction (BUILD.sh, BUILD.BAT) n'a pas besoin de Python.
import sys, os, re, unicodedata
from html.parser import HTMLParser
from PIL import Image, ImageOps, ImageFilter, ImageEnhance

PAGES, PHOTOS, DST = sys.argv[1], sys.argv[2], sys.argv[3]
BEGIN = '{ --- Donnees : debut (bloc ecrit par TOOLS/MKCUISIN.PY, ne pas modifier a la main) --- }'
END = '{ --- Donnees : fin --- }'

# Coquilles evidentes corrigees (le sens ne change pas)
FIX = [('Steak/Fites', 'Steak/Frites'), ('sandwitch', 'sandwich'), ('Moutard\n', 'Moutarde\n'),
       ('Brocolli', 'Brocoli'), ('petit poids', 'petit pois'), (' rap\u00e9', ' r\u00e2p\u00e9'),
       ('Moutard$', 'Moutarde')]


def clean(s):
    s = s.replace('\u00a0', ' ')
    s = re.sub(r'[ \t\r\n]+', ' ', s)
    return s.strip()


def fixtxt(s):
    for a, b in FIX:
        if a.endswith('$'):
            if s.endswith(a[:-1]):
                s = s[:-len(a) + 1] + b
        else:
            s = s.replace(a, b)
    return s


class Article(HTMLParser):
    """Decoupe <article> en blocs (sorte, texte ou cases)."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.inart = False
        self.blocks = []
        self.cur = None       # texte en cours
        self.kind = None
        self.lists = []       # pile 'ul' / 'ol' (+ compteur)
        self.table = None     # lignes de la table en cours
        self.row = None
        self.cell = None
        self.imgs = []
        self.date = False
        self.skipa = 0

    def flush(self):
        if self.cur is not None and self.table is None:
            t = clean(self.cur)
            if t:
                self.blocks.append((self.kind, t))
        self.cur = None
        self.kind = None

    def endrow(self):
        # </td> et </tr> manquent parfois : la rangee se termine aussi au
        # <tr> suivant ou a </table>
        if self.cell is not None and self.row is not None:
            self.row.append(self.cell)
        self.cell = None
        if self.row:
            self.table.append(self.row)
        self.row = None

    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == 'article':
            self.inart = True
            return
        if not self.inart:
            return
        if tag == 'div' and a.get('class') == 'datePublished':
            self.flush()
            self.cur = ''
            self.kind = 'D'
            return
        if tag == 'img':
            if self.imgs is not None:
                self.imgs.append(a.get('src'))
            if self.cell is not None:
                self.cell.append(('img', a.get('src')))
            elif self.cur is None or not clean(self.cur):
                self.blocks.append(('I', a.get('src')))
            return
        if self.table is not None:
            if tag == 'tr':
                self.endrow()
                self.row = []
            elif tag in ('td', 'th'):
                if self.cell is not None and self.row is not None:
                    self.row.append(self.cell)
                self.cell = [('txt', '')]
            elif tag == 'br' and self.cell is not None:
                self.cell.append(('br', ''))
            elif tag == 'ol' and self.cell is not None:
                self.lists.append(['ol', 0])
            elif tag == 'li' and self.cell is not None:
                self.lists[-1][1] += 1
                self.cell.append(('br', ''))
                self.cell.append(('txt', '%d. ' % self.lists[-1][1]))
            return
        if tag in ('h3', 'h4'):
            self.flush()
            self.cur = ''
            self.kind = 'T' if tag == 'h3' else 'H'
        elif tag == 'p':
            self.flush()
            self.cur = ''
            self.kind = 'P'
        elif tag in ('ul', 'ol'):
            self.flush()
            self.lists.append([tag, 0])
        elif tag == 'li':
            self.flush()
            self.cur = ''
            self.kind = 'L' if self.lists and self.lists[-1][0] == 'ul' else 'N'
        elif tag == 'table':
            self.flush()
            self.table = []
        elif tag == 'br':
            if self.cur is not None:
                self.cur += ' '

    def handle_endtag(self, tag):
        if not self.inart:
            return
        if tag == 'article':
            self.flush()
            self.inart = False
            return
        if self.table is not None:
            if tag in ('td', 'th'):
                pass
            elif tag == 'tr':
                self.endrow()
            elif tag == 'ol' and self.lists:
                self.lists.pop()
            elif tag == 'table':
                self.endrow()
                self.blocks.append(('TABLE', self.table))
                self.table = None
            return
        if tag in ('h3', 'h4', 'p', 'li'):
            self.flush()
        elif tag in ('ul', 'ol'):
            self.flush()
            if self.lists:
                self.lists.pop()
        elif tag == 'div' and self.kind == 'D':
            self.flush()

    def handle_data(self, d):
        if not self.inart:
            return
        if self.table is not None:
            if self.cell is not None:
                self.cell.append(('txt', d))
            return
        if self.cur is None:
            if clean(d):
                self.cur = d
                self.kind = 'P'
        else:
            self.cur += d


# Page ajoutee a l'application (elle n'est pas sur le site) : la recette
# du pate a la viande de l'auteur, avec ses photos d'etapes. Texte en HTML
# (entites pour les accents) decoupe comme les pages du site.
EXTRA = {'pate-a-la-viande.htm': """<article>
<img src="pate-a-la-viande.png" />
<h3>P&acirc;t&eacute; &agrave; la viande</h3>
<p>Les p&acirc;t&eacute;s &agrave; la viande maison sont un d&eacute;licieux mets traditionnel qu&eacute;b&eacute;cois,
particuli&egrave;rement appr&eacute;ci&eacute; durant le temps des F&ecirc;tes. Compos&eacute;s d'une p&acirc;te tendre et
feuillet&eacute;e et d'une garniture de porc hach&eacute; assaisonn&eacute;e &agrave; la soupe &agrave; l'oignon, ils peuvent
&ecirc;tre servis en repas principal ou accompagn&eacute;s de l&eacute;gumes et de marinades.</p>
<h4>Cuisson</h4>
<ul>
<li>Temps de cuisson : 45 minutes</li>
<li>Temp&eacute;rature du four : 400 &deg;F (205 &deg;C)</li>
</ul>
<h4>Ingr&eacute;dients de la p&acirc;te</h4>
<ul>
<li>6 tasses de farine tout usage</li>
<li>1 livre de graisse v&eacute;g&eacute;tale ou de saindoux (454 g la livre)</li>
<li>2 tasses d'eau froide</li>
<li>1 cuill&egrave;re &agrave; soupe de poudre &agrave; p&acirc;te</li>
<li>&frac14; de cuill&egrave;re &agrave; th&eacute; de sel</li>
</ul>
<h4>Ingr&eacute;dients de la garniture</h4>
<ul>
<li>Porc hach&eacute;</li>
<li>1 sachet de pr&eacute;paration pour soupe &agrave; l'oignon</li>
</ul>
<img src="pate-a-la-viande-etape-1.png" />
<h4>Pr&eacute;paration de la p&acirc;te</h4>
<p>Dans un grand bol, m&eacute;langer la farine, la poudre &agrave; p&acirc;te et le sel. Incorporer progressivement la graisse
&agrave; la farine &agrave; l'aide d'un coupe-p&acirc;te ou d'une fourchette, jusqu'&agrave; l'obtention d'une texture granuleuse.
Ajouter graduellement l'eau froide tout en m&eacute;langeant jusqu'&agrave; ce que la p&acirc;te forme une boule homog&egrave;ne.
&Eacute;viter de trop travailler la p&acirc;te afin de conserver sa tendret&eacute;. Sur une surface l&eacute;g&egrave;rement
enfarin&eacute;e, abaisser la p&acirc;te &agrave; l'aide d'un rouleau &agrave; p&acirc;tisserie.</p>
<img src="pate-a-la-viande-etape-2.png" />
<h4>Pr&eacute;paration de la garniture</h4>
<p>Dans une grande po&ecirc;le, faire cuire le porc hach&eacute; &agrave; feu moyen en remuant r&eacute;guli&egrave;rement afin de bien
&eacute;mietter la viande. Ajouter le contenu du sachet de pr&eacute;paration pour soupe &agrave; l'oignon et m&eacute;langer
soigneusement afin de r&eacute;partir les assaisonnements. Poursuivre la cuisson jusqu'&agrave; ce que le porc soit
enti&egrave;rement cuit. Retirer du feu et laisser ti&eacute;dir la pr&eacute;paration avant de garnir les p&acirc;t&eacute;s.</p>
<img src="pate-a-la-viande-etape-3.png" />
<img src="pate-a-la-viande-etape-4.png" />
<h4>Assemblage et cuisson des p&acirc;t&eacute;s</h4>
<p>Pr&eacute;chauffer le four &agrave; 400 &deg;F (205 &deg;C). D&eacute;couper des portions de p&acirc;te et les d&eacute;poser dans de
petits moules &agrave; tarte en aluminium. Remplir chaque moule avec la pr&eacute;paration de porc, puis recouvrir d'une
seconde abaisse de p&acirc;te. Presser les contours &agrave; l'aide d'une fourchette afin de bien sceller les deux abaisses.
Retirer l'exc&eacute;dent de p&acirc;te et pratiquer deux petites incisions sur le dessus de chaque p&acirc;t&eacute; pour permettre
&agrave; la vapeur de s'&eacute;chapper pendant la cuisson. Enfourner pendant environ 45 minutes, ou jusqu'&agrave; ce que la
cro&ucirc;te soit bien dor&eacute;e. Laisser reposer quelques minutes avant de servir.</p>
<img src="pate-a-la-viande-etape-5.png" />
<img src="pate-a-la-viande-etape-6.png" />
<h4>Conservation</h4>
<p>Les p&acirc;t&eacute;s &agrave; la viande se conservent au r&eacute;frig&eacute;rateur pendant 3 &agrave; 4 jours ou au cong&eacute;lateur
pendant environ 2 &agrave; 3 mois. Leur format individuel permet de les r&eacute;chauffer facilement selon les besoins.</p>
<div class="datePublished">Derni&egrave;re mise &agrave; jour : Lundi, le 21 d&eacute;cembre 2026</div>
</article>
"""}

# Photos brutes de cette recette (pate-a-la-viande-1.jpg a -6.jpg, 1500 x 2000)
# : vignette -> (photo, rectangle a garder). Les photos sont recadrees sur
# le sujet, puis le contraste et les couleurs sont un peu releves.
PREP = {'pate-a-la-viande.png': ('pate-a-la-viande-5.jpg', (112, 200, 1387, 1900)),
        'pate-a-la-viande-etape-1.png': ('pate-a-la-viande-1.jpg', (0, 0, 1125, 1500)),
        'pate-a-la-viande-etape-2.png': ('pate-a-la-viande-2.jpg', (250, 150, 1500, 1817)),
        'pate-a-la-viande-etape-3.png': ('pate-a-la-viande-4.jpg', (150, 200, 1500, 2000)),
        'pate-a-la-viande-etape-4.png': ('pate-a-la-viande-6.jpg', (300, 400, 1500, 2000)),
        'pate-a-la-viande-etape-5.png': ('pate-a-la-viande-5.jpg', (300, 733, 1250, 2000)),
        'pate-a-la-viande-etape-6.png': ('pate-a-la-viande-3.jpg', (100, 0, 1500, 1867))}
BIG = ('sauce-spaghetti.png', 'pate-a-la-viande.png')    # photos principales (96 x 128)


def article(name):
    p = Article()
    if name in EXTRA:
        p.feed(EXTRA[name])
    else:
        p.feed(open(os.path.join(PAGES, name), encoding='latin-1').read())
    return p


def celltext(cell):
    """texte d'une case : segments separes par \x03 (saut de ligne)"""
    segs, cur = [], ''
    for k, v in cell:
        if k == 'txt':
            cur += v
        elif k == 'br':
            if clean(cur):
                segs.append(clean(cur))
            cur = ''
    if clean(cur):
        segs.append(clean(cur))
    return '\x03'.join(fixtxt(s) for s in segs)


def cellimg(cell):
    for k, v in cell:
        if k == 'img':
            return v
    return None


# ---------------------------------------------------------------- images
IMGS = []        # (nom de fichier, largeur, hauteur)
IMGIDX = {}


def addimg(name, w, h):
    if name not in IMGIDX:
        IMGIDX[name] = len(IMGS)
        IMGS.append((name, w, h))
    return IMGIDX[name]


# ---------------------------------------------------------------- pages
DOCS = []        # liste de blocs (sorte, texte)


def enc_blocks(blocks):
    out = []
    for k, t in blocks:
        out.append(k + t + '\x01')
    return ''.join(out)


DOCNAMES = ['recettes.htm', 'sauce-spaghetti.htm', 'sauce-aux-champignons.htm',
            'utilisation-des-herbes.htm', 'confitures-gelees-marinades.htm',
            'conseils-generaux-sur-les-marinades.htm', 'conseils-generaux-de-confitures.htm',
            'conseils-generaux-de-gelees.htm', 'la-congelation-des-aliments.htm',
            'pate-a-la-viande.htm']

docs_txt = []
for dn in DOCNAMES:
    art = article(dn)
    blocks = []
    if dn == 'recettes.htm':
        blocks.append(('T', 'Liste des recettes'))
        for k, t in art.blocks:
            if k == 'TABLE':
                for row in t[1:]:
                    name = clean(celltext(row[0]).replace('\x03', ' '))
                    img = cellimg(row[1])
                    ii = addimg(img, 96, 72) if img else -3
                    lines = celltext(row[2]).split('\x03')
                    ls = []
                    for ln in lines:
                        if clean(ln).lower() == 'sauce \u00e0 spaghetti':
                            ln = '\x04' + chr(48 + 1) + ln      # lien vers la page 1
                        ls.append(ln)
                    blocks.append(('M', name + '\x02' + chr(48 + ii) + '\x02' + '\x02'.join(ls)))
            elif k == 'D':
                blocks.append(('D', t))
    else:
        inqty = False
        imgrow = []
        for k, t in art.blocks:
            if k != 'I' and imgrow:
                blocks.append(('I', ''.join(chr(48 + i) for i in imgrow)))
                imgrow = []
            if k == 'I':
                if t in BIG:
                    imgrow.append(addimg(t, 96, 128))
                else:
                    imgrow.append(addimg(t, 72, 96))
            elif k == 'TABLE':
                hdr = [celltext(c) for c in t[0]]
                blocks.append(('C', '\x02'.join(hdr)))
                for row in t[1:]:
                    blocks.append(('R', '\x02'.join(celltext(c) for c in row)))
            else:
                if k in ('T', 'H'):
                    inqty = (k == 'H' and t.lower().startswith('ingr'))
                if k == 'L' and inqty:
                    k = 'Q'
                if k == 'P' and dn == 'sauce-aux-champignons.htm' and t.startswith('Voici'):
                    inqty = False
                blocks.append((k, fixtxt(t)))
        if imgrow:
            blocks.append(('I', ''.join(chr(48 + i) for i in imgrow)))
        if len(blocks) > 1 and blocks[0][0] == 'I' and blocks[1][0] == 'T':
            blocks[0], blocks[1] = blocks[1], blocks[0]
    docs_txt.append(enc_blocks(blocks))

# ---------------------------------------------------------------- ingredients
CATPAGES = ['ingredients-fruits-legumes-et-champignons.htm', 'ingredients-herbes-epices-et-graines.htm',
            'ingredients-huiles-et-matieres-grasses.htm', 'ingredients-miels-et-confitures.htm',
            'ingredients-produits-laitiers-et-fermiers.htm']


def table_rows(name):
    art = article(name)
    for k, t in art.blocks:
        if k == 'TABLE':
            return [[clean(celltext(c).replace('\x03', ' ')) for c in r] for r in t[1:]]
    return []


def norm(s):
    s = unicodedata.normalize('NFD', s.lower())
    return ''.join(c for c in s if not unicodedata.combining(c))


# la derniere rangee de la page est un gabarit ("...") : ignoree
allrows = [r for r in table_rows('ingredients.htm') if len(r) >= 5 and r[0] not in ('', '...')]
catof = {}
for ci, cp in enumerate(CATPAGES):
    for r in table_rows(cp):
        if len(r) < 5:
            continue
        key = (r[0], r[4])
        catof[key] = catof.get(key, 0) | (1 << ci)
miss = 0
ing_txt = []
PRE = 'Cet ingr\u00e9dient est '
for r in allrows:
    m = catof.get((r[0], r[4]), 0)
    if m == 0:
        # meme nom (sans tenir compte des accents ni de la casse) ou meme
        # description : categorie de la page de la categorie
        for (n, d), v in catof.items():
            if norm(n) == norm(r[0]) or d == r[4]:
                m |= v
    if m == 0:
        miss += 1
        sys.stderr.write('  sans categorie : %r\n' % (r,))
    d = r[4]
    if d.startswith(PRE):
        d = '\x05' + d[len(PRE):]
    ing_txt.append('\x02'.join([r[0], r[1], r[2], r[3], d]) + '\x02' + chr(64 + m) + '\x01')
sys.stderr.write('ingredients : %d (sans categorie : %d)\n' % (len(allrows), miss))

# ---------------------------------------------------------------- flux de texte
stream = b''
docoff = []
for t in docs_txt:
    docoff.append(len(stream))
    stream += t.encode('cp850')
docoff.append(len(stream))
ingoff = []
for t in ing_txt:
    ingoff.append(len(stream))
    stream += t.encode('cp850')
ingoff.append(len(stream))


def pas_lit(bs):
    """chaine Pascal (ASCII) : imprimables entre apostrophes, sinon #nnn"""
    out, q = [], False
    for b in bs:
        if 32 <= b < 127 and b not in (123, 125):
            if not q:
                out.append("'")
                q = True
            out.append("''" if b == 39 else chr(b))
        else:
            if q:
                out.append("'")
                q = False
            out.append('#%d' % b)
    if q:
        out.append("'")
    return ''.join(out) if out else "''"


POOL = 254


def chunks(bs, n=POOL):
    return [bs[i:i + n] for i in range(0, len(bs), n)] or [b'']


# ---------------------------------------------------------------- vignettes
def thumb(name, w, h):
    if name in PREP:
        raw, box = PREP[name]
        im = ImageOps.exif_transpose(Image.open(os.path.join(PHOTOS, raw))).convert('RGB').crop(box)
        im = ImageOps.autocontrast(im, cutoff=1)
        im = ImageEnhance.Color(im).enhance(1.15)
        return im.resize((w, h), Image.LANCZOS).filter(ImageFilter.UnsharpMask(radius=1, percent=60, threshold=2))
    im = Image.open(os.path.join(PHOTOS, name))
    im = ImageOps.exif_transpose(im)
    if im.mode in ('RGBA', 'LA', 'P'):
        im = im.convert('RGBA')
        bg = Image.new('RGBA', im.size, (255, 255, 255, 255))
        bg.alpha_composite(im)
        im = bg
    im = im.convert('RGB')
    sw, sh = im.size
    if sw * h > sh * w:
        nw = sh * w // h
        im = im.crop(((sw - nw) // 2, 0, (sw - nw) // 2 + nw, sh))
    else:
        nh = sw * h // w
        im = im.crop((0, (sh - nh) // 2, sw, (sh - nh) // 2 + nh))
    im = im.resize((w, h), Image.LANCZOS)
    return im.filter(ImageFilter.UnsharpMask(radius=1, percent=60, threshold=2))


ALPHA = [c for c in range(32, 127) if c not in (39, 123, 125)]
NPAL = len(ALPHA)
thumbs = [thumb(n, w, h) for n, w, h in IMGS]
tw = sum(t.size[0] for t in thumbs)
th = max(t.size[1] for t in thumbs)
mosaic = Image.new('RGB', (tw, th), (255, 255, 255))
x = 0
for t in thumbs:
    mosaic.paste(t, (x, 0))
    x += t.size[0]
palimg = mosaic.quantize(colors=NPAL, method=Image.Quantize.MEDIANCUT, kmeans=4, dither=Image.Dither.NONE)
pal = palimg.getpalette()[:NPAL * 3]
pal += [0] * (NPAL * 3 - len(pal))
pimg = Image.new('P', (1, 1))
pimg.putpalette(pal + [0] * (768 - len(pal)))
pix = b''
imgoff = []
for t in thumbs:
    q = t.quantize(palette=pimg, dither=Image.Dither.FLOYDSTEINBERG)
    imgoff.append(len(pix))
    w, h = t.size
    pix += bytes(ALPHA[min(q.getpixel((xx, yy)), NPAL - 1)] for yy in range(h) for xx in range(w))
imgoff.append(len(pix))

# ---------------------------------------------------------------- sortie
L = []
L.append(BEGIN)
L.append('{ Texte et vignettes de la section Cuisine de gladir.com (fabriques par')
L.append('  TOOLS/MKCUISIN.PY) : voir le commentaire en tete du programme. }')
L.append('')
L.append('Const')
L.append('  POOL = %d;' % POOL)
tc = chunks(stream)
L.append('  TXLEN = %d;' % len(stream))
L.append('  NTXP = %d;' % len(tc))
L.append('  TXP : Array[0..NTXP - 1] Of String[255] = (')
for i, c in enumerate(tc):
    L.append('    ' + pas_lit(c) + (',' if i < len(tc) - 1 else ');'))
L.append('  NDOC = %d;' % len(DOCNAMES))
L.append('  DocOff : Array[0..NDOC] Of LongInt = (' + ', '.join(str(v) for v in docoff) + ');')
L.append('  NING = %d;' % len(ing_txt))
L.append('  IngOff : Array[0..NING] Of LongInt = (')
for i in range(0, len(ingoff), 12):
    part = ', '.join(str(v) for v in ingoff[i:i + 12])
    L.append('    ' + part + (',' if i + 12 < len(ingoff) else ');'))
L.append('  NIMG = %d;' % len(IMGS))
L.append('  ImgW : Array[0..NIMG - 1] Of LongInt = (' + ', '.join(str(t.size[0]) for t in thumbs) + ');')
L.append('  ImgH : Array[0..NIMG - 1] Of LongInt = (' + ', '.join(str(t.size[1]) for t in thumbs) + ');')
L.append('  ImgOff : Array[0..NIMG] Of LongInt = (' + ', '.join(str(v) for v in imgoff) + ');')
L.append('  NPAL = %d;' % NPAL)
L.append('  PalRgb : Array[0..NPAL - 1] Of LongInt = (')
cols = ['$%02X%02X%02X' % (pal[i * 3], pal[i * 3 + 1], pal[i * 3 + 2]) for i in range(NPAL)]
for i in range(0, NPAL, 10):
    L.append('    ' + ', '.join(cols[i:i + 10]) + (',' if i + 10 < NPAL else ');'))
pc = chunks(pix)
L.append('  PXLEN = %d;' % len(pix))
L.append('  NPXP = %d;' % len(pc))
L.append('  PXP : Array[0..NPXP - 1] Of String[255] = (')
for i, c in enumerate(pc):
    L.append('    ' + pas_lit(c) + (',' if i < len(pc) - 1 else ');'))
L.append(END)

src = open(DST, encoding='latin-1').read()
a = src.find(BEGIN)
b = src.find(END)
if a < 0 or b < 0:
    sys.exit('marqueurs absents de ' + DST)
src = src[:a] + '\n'.join(L) + src[b + len(END):]
open(DST, 'w', encoding='latin-1', newline='\n').write(src)
sys.stderr.write('texte %d octets (%d chaines), %d images, points %d octets (%d chaines)\n' %
                 (len(stream), len(tc), len(IMGS), len(pix), len(pc)))
