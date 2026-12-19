# MKDBCS.PY - fabrique les trois DLL de police a double octet (DBCS)
# d'OS2-Zero, chacune ecrite en un seul fichier Pascal (glyphes en
# constantes, pas de fichier inclus) :
#
#   DLL/DBCSJPN.PAS  japonais,         page de codes 932  (Shift-JIS)
#   DLL/DBCSCHS.PAS  chinois simplifie, page de codes 1381 (GB 2312)
#   DLL/DBCSKOR.PAS  coreen,           page de codes 949  (KS X 1001)
#
#   python3 TOOLS/MKDBCS.PY dossier_unifont DLL
#
# dossier_unifont contient unifont.hex et unifont_jp.hex de GNU Unifont
# 15.1 (paquet unifont de Debian ou d'Ubuntu : /usr/share/unifont ; ou
# https://unifoundry.com). Les polices Unifont sont sous double licence :
# SIL Open Font License 1.1, ou GNU GPL 2 ou ulterieure avec l'exception
# d'incorporation des polices ; OS2-Zero les utilise sous l'OFL 1.1, dont
# la notice est recopiee dans chaque DLL.
#
# Chaque caractere a double octet de la page de codes recoit un glyphe de
# 16 x 16 points (16 rangees de 16 bits, deux rangees par LongInt : la
# rangee paire dans les 16 bits forts). Les glyphes japonais viennent de
# unifont_jp.hex (formes des kanji du Japon), les autres de unifont.hex ;
# un glyphe de 8 points de large (lettre grecque, cyrillique...) est
# centre. Les katakana a demi-chasse de la page 932 (octets A1h a DFh)
# ont un glyphe de 8 x 16 points. Une case sans caractere reste vide.
# Les sources des DLL contiennent deja le resultat : la construction
# (BUILD.sh, BUILD.BAT) n'a pas besoin de Python.
import sys, os

src, dst = sys.argv[1], sys.argv[2]

def load(name):
    g = {}
    with open(os.path.join(src, name)) as f:
        for ln in f:
            ln = ln.strip()
            if ':' not in ln:
                continue
            a, b = ln.split(':', 1)
            g[int(a, 16)] = b
    return g

UNI = load('unifont.hex')
UJP = load('unifont_jp.hex')

def rows16(h):
    """16 rangees de 16 bits d'un glyphe hexadecimal d'Unifont"""
    if len(h) == 64:
        return [int(h[i * 4:i * 4 + 4], 16) for i in range(16)]
    if len(h) == 32:
        return [int(h[i * 2:i * 2 + 2], 16) << 4 for i in range(16)]
    return [0] * 16

def rows8(h):
    if len(h) == 32:
        return [int(h[i * 2:i * 2 + 2], 16) for i in range(16)]
    return [0] * 16

OFL = """  Police : GNU Unifont 15.1 (https://unifoundry.com), glyphes de
  16 x 16 points. Copyright (C) 1998-2023 Roman Czyborra, Paul Hardy,
  Qianqian Fang, Andrew Miller, Johnnie Weaver, David Corbett, Nils
  Moskopp, Rebecca Bettencourt et al. ; glyphes japonais (unifont_jp)
  derives des polices Izumi16 et Shinonome (domaine public). Utilisee
  ici sous la SIL Open Font License, version 1.1 :

  This Font Software is licensed under the SIL Open Font License,
  Version 1.1 (https://openfontlicense.org). PERMISSION & CONDITIONS :
  Permission is hereby granted, free of charge, to any person obtaining
  a copy of the Font Software, to use, study, copy, merge, embed,
  modify, redistribute, and sell modified and unmodified copies of the
  Font Software, subject to the following conditions: 1) Neither the
  Font Software nor any of its individual components, in Original or
  Modified Versions, may be sold by itself. 2) Original or Modified
  Versions of the Font Software may be bundled, redistributed and/or
  sold with any software, provided that each copy contains the above
  copyright notice and this license. These can be included either as
  stand-alone text files, human-readable headers or in the appropriate
  machine-readable metadata fields within text or binary files as long
  as those fields can be easily viewed by the user. 3) No Modified
  Version of the Font Software may use the Reserved Font Name(s) unless
  explicit written permission is granted by the corresponding Copyright
  Holder. This restriction only applies to the primary font name as
  presented to the users. 4) The name(s) of the Copyright Holder(s) and
  the Author(s) of the Font Software shall not be used to promote,
  endorse or advertise any Modified Version, except to acknowledge the
  contribution(s) of the Copyright Holder(s) and the Author(s) or with
  their explicit written permission. 5) The Font Software, modified or
  unmodified, in part or in whole, must be distributed entirely under
  this license, and must not be distributed under any other license.
  The requirement for fonts to remain under this license does not apply
  to any document created using the Font Software. TERMINATION : This
  license becomes null and void if any of the above conditions are not
  met. DISCLAIMER : THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT
  WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO
  ANY WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE
  AND NONINFRINGEMENT OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT.
  IN NO EVENT SHALL THE COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM,
  DAMAGES OR OTHER LIABILITY, INCLUDING ANY GENERAL, SPECIAL, INDIRECT,
  INCIDENTAL, OR CONSEQUENTIAL DAMAGES, WHETHER IN AN ACTION OF CONTRACT,
  TORT OR OTHERWISE, ARISING FROM, OUT OF THE USE OR INABILITY TO USE
  THE FONT SOFTWARE OR FROM OTHER DEALINGS IN THE FONT SOFTWARE."""

LANGS = [
    # nom, page, codec, premiers octets, seconds octets, langue, glyphes japonais
    ('DBCSJPN', 932, 'cp932', list(range(0x81, 0xA0)) + list(range(0xE0, 0xED)),
     [t for t in range(0x40, 0xFD) if t != 0x7F], 'japonais (Shift-JIS, JIS X 0208)', True),
    ('DBCSCHS', 1381, 'gb2312', list(range(0xA1, 0xF8)), list(range(0xA1, 0xFF)),
     'chinois simplifie (GB 2312, EUC-CN)', False),
    ('DBCSKOR', 949, 'euc_kr', list(range(0xA1, 0xFF)), list(range(0xA1, 0xFF)),
     'coreen (KS X 1001, EUC-KR : hangeul et hanja)', False),
]

def ranges(v):
    r = []
    for x in v:
        if r and r[-1][1] == x - 1:
            r[-1][1] = x
        else:
            r.append([x, x])
    return r

for name, cp, codec, leads, trails, desc, jp in LANGS:
    words = []
    have = 0
    for ld in leads:
        for tr in trails:
            try:
                u = bytes([ld, tr]).decode(codec)
            except UnicodeDecodeError:
                u = ''
            r = [0] * 16
            if len(u) == 1:
                c = ord(u)
                h = (UJP.get(c) if jp else None) or UNI.get(c)
                if h:
                    r = rows16(h)
                    have += 1
            for k in range(8):
                words.append((r[2 * k] << 16) | r[2 * k + 1])
    half = []
    if jp:
        for b in range(0xA1, 0xE0):
            u = bytes([b]).decode(codec)
            h = UJP.get(ord(u)) or UNI.get(ord(u))
            r = rows8(h) if h else [0] * 16
            for k in range(4):
                half.append(r[4 * k] | (r[4 * k + 1] << 8) | (r[4 * k + 2] << 16) | (r[4 * k + 3] << 24))
    nt = len(trails)
    # index du premier octet : table de 256 octets (255 = pas un premier octet)
    lidx = [255] * 256
    for i, ld in enumerate(leads):
        lidx[ld] = i
    tidx = [255] * 256
    for i, tr in enumerate(trails):
        tidx[tr] = i
    o = []
    o.append('{ @author: Sylvain Maltais (support@gladir.com)')
    o.append('  @created: 2026')
    o.append('  @website(https://www.gladir.com/os2-0)')
    o.append('  @abstract(Target: OS2PC -COS2)')
    o.append('  @description: Bibliotheque %s.DLL d\'OS2-Zero : police a double' % name)
    o.append('                octet du %s, page de codes %d.' % (desc.split(' (')[0], cp))
    o.append('}')
    o.append('')
    o.append('Library %s;' % name)
    o.append('')
    o.append('{$IMAGEBASE $00800000}')
    o.append('{$R-,S-,I-}')
    o.append('')
    o.append('{ Compilation : OS2PC %s.PAS   (produit %s.DLL)' % (name, name))
    o.append('')
    o.append('  FICHIER ECRIT PAR TOOLS/MKDBCS.PY : ne pas le modifier a la main.')
    o.append('')
    o.append('  %s.DLL donne les glyphes des caracteres a double octet (DBCS)' % name)
    o.append('  du %s. PMWIN.DLL et PMGPI.DLL la chargent' % desc)
    o.append('  (DosLoadModule) la premiere fois qu\'un processus dont la page de')
    o.append('  codes est %d (DosSetProcessCp, WinSetCp, GpiSetCp) dessine du texte ;' % cp)
    o.append('  un caractere y occupe deux octets et 16 points de large, soit deux')
    o.append('  cellules de 8 points de la police de PM : les largeurs calculees a')
    o.append('  8 points par octet restent justes.')
    o.append('')
    o.append('  Premiers octets : %s ; seconds octets : %s.' % (
        ', '.join('%02Xh-%02Xh' % (a, b) if a != b else '%02Xh' % a for a, b in ranges(leads)),
        ', '.join('%02Xh-%02Xh' % (a, b) if a != b else '%02Xh' % a for a, b in ranges(trails))))
    o.append('  %d caracteres ont un glyphe (%d cases).' % (have, len(leads) * nt))
    if jp:
        o.append('  Les octets A1h a DFh sont les katakana a demi-chasse (8 x 16 points).')
    o.append('')
    o.append('  Fonctions exportees :')
    o.append('    1 DbcsGlyph(Code, PBuf) : glyphe du caractere Code (premier octet')
    o.append('      * 256 + second octet, ou un octet seul) ; 2 : 32 octets ecrits en')
    o.append('      PBuf (16 rangees de 16 bits, poids fort a gauche, rangee du haut')
    o.append('      d\'abord) ; 1 : 16 octets (glyphe de 8 x 16) ; 0 : pas de glyphe.')
    o.append('    2 DbcsLead(B) : 1 si l\'octet B est un premier octet de la page.')
    o.append('    3 DbcsPage : la page de codes (%d).' % cp)
    o.append('')
    o.append(OFL)
    o.append('}')
    o.append('')
    o.append('Const')
    o.append('  NTrail = %d;' % nt)
    o.append('  NGlyph = %d;' % (len(leads) * nt))
    o.append('  LeadIdx : Array[0..255] Of Byte = (')
    for i in range(0, 256, 16):
        o.append('    ' + ', '.join('%d' % v for v in lidx[i:i + 16]) + (',' if i < 240 else ');'))
    o.append('  TrailIdx : Array[0..255] Of Byte = (')
    for i in range(0, 256, 16):
        o.append('    ' + ', '.join('%d' % v for v in tidx[i:i + 16]) + (',' if i < 240 else ');'))
    if jp:
        o.append('  { katakana a demi-chasse A1h-DFh : 4 LongInt par glyphe (16 rangees de 8 bits, la rangee du haut dans l\'octet de poids faible) }')
        o.append('  HalfTab : Array[0..%d] Of LongInt = (' % (len(half) - 1))
        for i in range(0, len(half), 8):
            o.append('    ' + ', '.join('$%08X' % v for v in half[i:i + 8]) + (',' if i + 8 < len(half) else ');'))
    o.append('  { glyphes : 8 LongInt (16 rangees de 16 bits) par case, premier octet')
    o.append('    puis second octet }')
    o.append('  GlyphTab : Array[0..%d] Of LongInt = (' % (len(words) - 1))
    for i in range(0, len(words), 8):
        o.append('    ' + ','.join('$%X' % v for v in words[i:i + 8]) + (',' if i + 8 < len(words) else ');'))
    o.append('')
    o.append('Type')
    o.append('  PLong = ^LongInt;')
    o.append('  PWord = ^Word;')
    o.append('')
    o.append('Function DbcsGlyph(Code, PBuf : LongInt) : LongInt;')
    o.append('Var L, T, I, K : LongInt;')
    o.append('Begin')
    o.append('  DbcsGlyph := 0;')
    if jp:
        o.append('  If (Code >= $A1) And (Code <= $DF) Then')
        o.append('  Begin')
        o.append('    K := (Code - $A1) * 4;')
        o.append('    For I := 0 To 3 Do PLong(PBuf + I * 4)^ := HalfTab[K + I];')
        o.append('    DbcsGlyph := 1;')
        o.append('    Exit;')
        o.append('  End;')
    o.append('  L := LeadIdx[(Code Shr 8) And 255]; T := TrailIdx[Code And 255];')
    o.append('  If (Code < 256) Or (L = 255) Or (T = 255) Then Exit;')
    o.append('  K := (L * NTrail + T) * 8;')
    o.append('  For I := 0 To 7 Do')
    o.append('  Begin')
    o.append('    PWord(PBuf + I * 4)^ := (GlyphTab[K + I] Shr 16) And $FFFF;')
    o.append('    PWord(PBuf + I * 4 + 2)^ := GlyphTab[K + I] And $FFFF;')
    o.append('  End;')
    o.append('  DbcsGlyph := 2;')
    o.append('End;')
    o.append('')
    o.append('Function DbcsLead(B : LongInt) : LongInt;')
    o.append('Begin')
    o.append('  If LeadIdx[B And 255] <> 255 Then DbcsLead := 1 Else DbcsLead := 0;')
    o.append('End;')
    o.append('')
    o.append('Function DbcsPage : LongInt;')
    o.append('Begin')
    o.append('  DbcsPage := %d;' % cp)
    o.append('End;')
    o.append('')
    o.append('Exports')
    o.append('  DbcsGlyph Index 1 Name \'DbcsGlyph\',')
    o.append('  DbcsLead Index 2 Name \'DbcsLead\',')
    o.append('  DbcsPage Index 3 Name \'DbcsPage\';')
    o.append('')
    o.append('Begin')
    o.append('End.')
    with open(os.path.join(dst, name + '.PAS'), 'w') as f:
        f.write('\n'.join(o) + '\n')
    print(name, cp, have, 'glyphes', len(words), 'LongInt')
