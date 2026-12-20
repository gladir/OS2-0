# -*- coding: utf-8 -*-
# @author: Sylvain Maltais (support@gladir.com)
# @created: 2026
# @website(https://www.gladir.com/os2-0)
# @description: MKISCII - outil hote : ecrit DLL/ISCII.PAS, la DLL des
#   ecritures de l'Inde d'OS2-Zero (pages de codes ISCII 57002 a 57011) :
#   glyphes de 16 x 16 tires de GNU Unifont et table de faconnage de
#   chaque octet.
#
#   python3 TOOLS/MKISCII.PY <dossier de unifont.hex> [<racine du depot>]
#
# Les pages ISCII (ISCII-91, une par ecriture : 57002 devanagari pour le
# hindi et le marathi, 57003 bengali, 57004 tamoul, 57005 telougou, 57007
# odia, 57008 kannada, 57009 malayalam, 57010 gujarati, 57011 gurmukhi
# pour le pendjabi) gardent le texte dans l'ordre logique, un octet par
# lettre : PMWIN le met en forme au moment de le dessiner, avec la table
# de faconnage de cette DLL. Chaque octet recoit une classe :
#   1 BASE    lettre (consonne, voyelle independante, chiffre, danda) :
#             glyphe de 16 x 16 dans deux cellules de 8 points ;
#   2 DESSUS  signe pose sur la derniere lettre du groupe (voyelles du
#             dessus et du dessous, anusvara, candrabindu...), sans largeur ;
#   3 AVANT   voyelle dessinee avant le groupe de consonnes (voyelle i du
#             devanagari quand elle ne tient pas sur la lettre, e du
#             tamoul, du bengali, du malayalam...), dans sa propre cellule ;
#   4 APRES   voyelle ou signe dans sa propre cellule apres la lettre ;
#   5 AVANTD  voyelle posee sur la premiere lettre du groupe (a gauche),
#             sans largeur ;
#   6 DEUX    voyelle en deux parties (o et au du bengali, du tamoul, du
#             malayalam, de l'odia) : une partie avant, une partie apres ;
#   7 HALANT  virama : pose sur la lettre (visible) ; la consonne qui suit
#             reste dans le meme groupe ;
#   8 NUKTA   point sous la lettre.
# La classe vient de la position du signe dans l'ecriture (categorie
# Indic_Positional_Category d'Unicode) et d'un essai de collision : le
# glyphe d'Unifont d'un signe est dessine pour etre pose sur la cellule
# de 16 points de la lettre ; s'il touche les lettres de l'ecriture, il
# recoit sa propre cellule (son dessin est alors decale contre le bord).
# Les ligatures (consonnes conjointes, demi-formes, reph) ne sont pas
# faites : le virama reste visible.
#
# La police GNU Unifont est distribuee sous la licence SIL Open Font
# License 1.1 (ou GNU GPL 2+ avec l'exception des polices) ; la notice est
# recopiee dans la DLL.
import sys, os, unicodedata, importlib.machinery

HERE = os.path.dirname(os.path.abspath(__file__))
lg = importlib.machinery.SourceFileLoader('langues', os.path.join(HERE, 'LANGUES.PY')).load_module()

BASE, OVER, PRE, POST, PREOVER, SPLIT, HALANT, NUKTA = 1, 2, 3, 4, 5, 6, 7, 8

# voyelles dessinees avant la consonne (Indic_Positional_Category=Left)
LEFT = set([0x093F, 0x094E, 0x09BF, 0x09C7, 0x09C8, 0x0A3F, 0x0ABF, 0x0B47, 0x0BC6, 0x0BC7, 0x0BC8,
            0x0D46, 0x0D47, 0x0D48])
# voyelles en deux parties : (partie avant, partie apres)
SPLITS = {0x09CB: (0x09C7, 0x09BE), 0x09CC: (0x09C7, 0x09D7), 0x0B4B: (0x0B47, 0x0B3E),
          0x0B4C: (0x0B47, 0x0B57), 0x0B48: (0x0B47, 0x0B56), 0x0BCA: (0x0BC6, 0x0BBE),
          0x0BCB: (0x0BC7, 0x0BBE), 0x0BCC: (0x0BC6, 0x0BD7), 0x0D4A: (0x0D46, 0x0D3E),
          0x0D4B: (0x0D47, 0x0D3E), 0x0D4C: (0x0D46, 0x0D57)}


def load_unifont(d):
    u = {}
    for l in open(os.path.join(d, 'unifont.hex'), encoding='ascii'):
        l = l.strip()
        if ':' in l:
            c, h = l.split(':')
            u[int(c, 16)] = h
    return u


def rows16(u, c):
    h = u.get(c)
    if h is None:
        return None
    if len(h) == 64:
        return [int(h[i * 4:i * 4 + 4], 16) for i in range(16)]
    if len(h) == 32:
        # glyphe de 8 points (chiffres...) : centre dans la cellule de 16
        return [int(h[i * 2:i * 2 + 2], 16) << 4 for i in range(16)]
    return None


def ink(g):
    """colonnes occupees (0 a 15, de gauche a droite)"""
    m = 0
    for r in g:
        m |= r
    cols = [i for i in range(16) if (m >> (15 - i)) & 1]
    return (cols[0], cols[-1]) if cols else (0, -1)


def shift(g, d):
    """decaler le glyphe de d colonnes vers la droite (d < 0 : gauche)"""
    if d >= 0:
        return [(r >> d) & 0xFFFF for r in g]
    return [(r << -d) & 0xFFFF for r in g]


def headlines(bases):
    """rangees de la ligne de tete (matra) de l'ecriture : au moins 10
    points dans 60 % des lettres (devanagari, bengali, gurmukhi)"""
    return [r for r in range(16) if sum(1 for b in bases if bin(b[r]).count('1') >= 10) >= 0.6 * len(bases)]


def collide(sign, bases):
    """points communs moyens du signe pose sur les lettres de l'ecriture,
    hors de la ligne de tete (ou le signe doit se raccorder)"""
    hd = headlines(bases)
    t = 0
    for b in bases:
        t += sum(bin(b[r] & sign[r]).count('1') for r in range(16) if r not in hd)
    return t / max(1, len(bases))


TOUCH = 1.5     # au-dela : le signe recoit sa propre cellule


def own_cell(g, pre):
    """glyphe d'un signe dans sa propre cellule : (glyphe decale, cellules)"""
    a, b = ink(g)
    if b < a:
        return g, 1
    w = b - a + 1
    cells = 1 if w <= 6 else 2
    # avant : contre le bord droit de sa cellule (pres de la lettre) ;
    # apres : contre le bord gauche
    if pre:
        d = (cells * 8 - 1) - b
    else:
        d = 1 - a
    return shift(g, d), cells


def tables(u):
    """par ecriture : classes (256 entiers) et glyphes {code: rangees}"""
    res = []
    for s, cp, blk, nm in lg.ISCII_SCRIPTS:
        rev = {}
        for b, o in lg.ISCII_OFS.items():
            rev[b] = blk + o
        for b, c in lg.ISCII_EXT.get(s, {}).items():
            rev[b] = c
        rev[0xEA] = 0x0964
        cons = []
        for b in range(0xB3, 0xD9):
            try:
                unicodedata.name(chr(rev[b]))
            except ValueError:
                continue
            g = rows16(u, rev[b])
            if g and any(g):
                cons.append(g)
        cls = [0] * 256
        info = {}
        glyphs = {}
        for b in sorted(rev):
            c = rev[b]
            g = rows16(u, c)
            try:
                cat = unicodedata.category(chr(c))
                nmu = unicodedata.name(chr(c))
            except ValueError:
                continue
            if g is None or not any(g):
                continue
            if c in SPLITS:
                pa, pb = SPLITS[c]
                ga, gb = rows16(u, pa), rows16(u, pb)
                if ga is None or gb is None:
                    continue
                if collide(ga, cons) > TOUCH:
                    ga2, ca = own_cell(ga, True)
                    k1 = (PRE, ca)
                else:
                    ga2, k1 = ga, (PREOVER, 0)
                if collide(gb, cons) > TOUCH:
                    gb2, cb = own_cell(gb, False)
                    k2 = (POST, cb)
                else:
                    gb2, k2 = gb, (OVER, 0)
                cls[b] = SPLIT | (k1[0] << 8) | (k1[1] << 12) | (k2[0] << 16) | (k2[1] << 20)
                glyphs[b] = ga2
                glyphs[256 + b] = gb2
                info[b] = (c, 'DEUX', k1, k2)
                continue
            if cat in ('Lo', 'Nd', 'Po', 'So') and 'SIGN' not in nmu:
                cls[b] = BASE | (2 << 4)
                glyphs[b] = g
                info[b] = (c, 'BASE')
                continue
            if b == 0xE9:
                cls[b] = NUKTA
                glyphs[b] = g
                info[b] = (c, 'NUKTA')
                continue
            if 'VIRAMA' in nmu:
                cls[b] = HALANT
                glyphs[b] = g
                info[b] = (c, 'HALANT')
                continue
            if 'NUKTA' in nmu:
                cls[b] = NUKTA
                glyphs[b] = g
                info[b] = (c, 'NUKTA')
                continue
            # signe : avant, ou pose, ou dans sa cellule
            n = collide(g, cons)
            if c in LEFT:
                if n > TOUCH:
                    g2, k = own_cell(g, True)
                    cls[b] = PRE | (k << 4)
                    info[b] = (c, 'AVANT', k, n)
                else:
                    g2 = g
                    cls[b] = PREOVER
                    info[b] = (c, 'AVANTD', n)
            elif n > TOUCH or (b in (0xA2, 0xA3) and cat == 'Mc'):
                # anusvara et visarga a chasse (Mc) : dans leur cellule
                g2, k = own_cell(g, False)
                cls[b] = POST | (k << 4)
                info[b] = (c, 'APRES', k, n)
            else:
                g2 = g
                cls[b] = OVER
                info[b] = (c, 'DESSUS', n)
            glyphs[b] = g2
        res.append((s, cp, nm, cls, glyphs, info))
    return res


OFL = None


def dll(res):
    mkdbcs = open(os.path.join(HERE, 'MKDBCS.PY'), encoding='utf-8').read()
    a = mkdbcs.index('OFL = """') + len('OFL = """')
    ofl = mkdbcs[a:mkdbcs.index('"""', a)]
    ofl = ofl.replace("; glyphes japonais (unifont_jp)\n  derives des polices Izumi16 et Shinonome (domaine public)", '')
    codes = []
    gl = []
    for s, cp, nm, cls, glyphs, info in res:
        for k in sorted(glyphs):
            codes.append(s * 512 + k)
            g = glyphs[k]
            for i in range(0, 16, 2):
                gl.append((g[i] << 16) | g[i + 1])
    out = []
    out.append('''{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: Bibliotheque ISCII.DLL d'OS2-Zero : police et table de
                faconnage des ecritures de l'Inde (pages de codes ISCII
                57002 a 57011).
}

Library ISCII;

{$IMAGEBASE $00B00000}
{$R-,S-,I-}

{ Compilation : OS2PC ISCII.PAS   (produit ISCII.DLL)

  FICHIER ECRIT PAR TOOLS/MKISCII.PY : ne pas le modifier a la main.

  Pages de codes : ISCII-91 (Indian Script Code for Information
  Interchange), une page par ecriture, numerotees comme dans Windows et
  .NET : 57002 devanagari (hindi, marathi), 57003 bengali, 57004 tamoul,
  57005 telougou, 57007 odia, 57008 kannada, 57009 malayalam, 57010
  gujarati, 57011 gurmukhi (pendjabi). Octets 00h-7Fh : ASCII ; A1h-FAh :
  la meme disposition ISCII pour toutes les ecritures (A4h-B2h voyelles,
  B3h-D8h consonnes, DAh-E7h signes des voyelles, E8h virama, E9h nukta,
  EAh danda, F1h-FAh chiffres). Extensions d'OS2-Zero (octets 80h-86h,
  libres dans ISCII-91) : gurmukhi 80h tippi, 81h addak, 82h rra ;
  malayalam 80h-85h chillus, 86h longueur de au ; bengali 80h khanda ta,
  81h longueur de au ; odia 80h wa, 81h longueur de au ; tamoul 80h
  longueur de au ; kannada 80h et 81h longueurs ; telougou 80h longueur
  de ai.

  Le texte est garde dans l'ordre logique (comme il se tape). PMWIN.DLL
  le met en forme quand il le dessine (procedures Ix* de PMWIN, partie
  "ecritures de l'Inde"), avec la classe de chaque octet donnee par
  IsciiTable : un groupe (consonne, virama, consonne..., signes) occupe
  deux cellules de 8 points par lettre ; les signes poses n'ont pas de
  largeur ; la voyelle i (et e, ai des ecritures du sud et de l'est) est
  dessinee avant la premiere consonne du groupe. Pas de ligatures : le
  virama reste visible (comme dans un texte ISCII affiche en mode simple).

  Fonctions exportees :
    1 IsciiGlyph(Code, PBuf) : glyphe de Code (ecriture * 512 + octet,
      + 256 pour la seconde partie d'une voyelle en deux parties) ;
      2 : 32 octets ecrits en PBuf (16 rangees de 16 bits, poids fort a
      gauche, rangee du haut d'abord) ; 0 : pas de glyphe.
    2 IsciiTable(Ecriture, PBuf) : 256 LongInt en PBuf, classe de chaque
      octet : bits 0-3 classe (0 aucune, 1 lettre, 2 signe pose, 3 avant
      dans sa cellule, 4 apres dans sa cellule, 5 avant pose sur la
      premiere lettre, 6 deux parties, 7 virama, 8 nukta), bits 4-7
      cellules ; deux parties : bits 8-11 et 12-15 classe et cellules de
      la partie avant, bits 16-19 et 20-23 ceux de la partie apres. Rend 1.
    3 IsciiScript(Cp) : ecriture (0 a 8) de la page de codes Cp, ou -1.
''')
    out.append('  Glyphes : ' + str(len(codes)) + ' (16 x 16).')
    out.append('')
    out.append('  Police : GNU Unifont 15.1 (https://unifoundry.com), glyphes de')
    out.append(ofl.split('\n', 1)[1] + ' }')
    out.append('')
    out.append('Const')
    out.append('  NGlyph = %d;' % len(codes))
    out.append('  IsCp : Array[0..%d] Of LongInt = (%s);' % (len(res) - 1, ', '.join(str(r[1]) for r in res)))
    out.append('  { codes des glyphes (croissants) : ecriture * 512 + octet (+ 256) }')
    out.append('  GCode : Array[0..%d] Of LongInt = (' % (len(codes) - 1))
    for i in range(0, len(codes), 12):
        out.append('    ' + ', '.join('%d' % x for x in codes[i:i + 12]) + (',' if i + 12 < len(codes) else ');'))
    out.append('  { 16 rangees de 16 bits, deux rangees par LongInt (rangee paire dans')
    out.append('    les 16 bits forts) }')
    out.append('  GBits : Array[0..%d] Of LongInt = (' % (len(gl) - 1))
    for i in range(0, len(gl), 8):
        out.append('    ' + ', '.join('$%08X' % x for x in gl[i:i + 8]) + (',' if i + 8 < len(gl) else ');'))
    out.append('  { classe de chaque octet, par ecriture (voir IsciiTable) }')
    allc = []
    for r in res:
        allc += r[3]
    out.append('  GClass : Array[0..%d] Of LongInt = (' % (len(allc) - 1))
    for i in range(0, len(allc), 12):
        out.append('    ' + ', '.join('$%X' % x for x in allc[i:i + 12]) + (',' if i + 12 < len(allc) else ');'))
    out.append('''
Type
  PWord = ^Word;
  PLong = ^LongInt;

Function IsciiGlyph(Code, PBuf : LongInt) : LongInt;
Var A, B, M, I, K : LongInt;
Begin
  IsciiGlyph := 0;
  { recherche dichotomique dans GCode }
  A := 0; B := NGlyph - 1; K := -1;
  While (A <= B) And (K < 0) Do
  Begin
    M := (A + B) Div 2;
    If GCode[M] = Code Then K := M
    Else If GCode[M] < Code Then A := M + 1
    Else B := M - 1;
  End;
  If K < 0 Then Exit;
  For I := 0 To 7 Do
  Begin
    PWord(PBuf + I * 4)^ := (GBits[K * 8 + I] Shr 16) And $FFFF;
    PWord(PBuf + I * 4 + 2)^ := GBits[K * 8 + I] And $FFFF;
  End;
  IsciiGlyph := 2;
End;

Function IsciiTable(S, PBuf : LongInt) : LongInt;
Var I : LongInt;
Begin
  IsciiTable := 0;
  If (S < 0) Or (S > %d) Then Exit;
  For I := 0 To 255 Do PLong(PBuf + I * 4)^ := GClass[S * 256 + I];
  IsciiTable := 1;
End;

Function IsciiScript(Cp : LongInt) : LongInt;
Var I : LongInt;
Begin
  IsciiScript := -1;
  For I := 0 To %d Do
    If IsCp[I] = Cp Then IsciiScript := I;
End;

Exports
  IsciiGlyph Index 1 Name 'IsciiGlyph',
  IsciiTable Index 2 Name 'IsciiTable',
  IsciiScript Index 3 Name 'IsciiScript';

Begin
End.''' % (len(res) - 1, len(res) - 1))
    return '\n'.join(out) + '\n'


def main():
    if len(sys.argv) < 2:
        print('Usage : python3 TOOLS/MKISCII.PY <dossier de unifont.hex> [<racine du depot>]')
        sys.exit(2)
    root = sys.argv[2] if len(sys.argv) > 2 else os.path.join(HERE, '..')
    u = load_unifont(sys.argv[1])
    res = tables(u)
    for s, cp, nm, cls, glyphs, info in res:
        print('%-11s %d :' % (nm, cp), ' '.join('%02X=%s' % (b, info[b][1]) for b in sorted(info)
                                               if info[b][1] not in ('BASE',)))
    open(os.path.join(root, 'DLL', 'ISCII.PAS'), 'w', encoding='ascii', newline='\n').write(dll(res))
    print('MKISCII : DLL/ISCII.PAS ecrit')


if __name__ == '__main__':
    main()
