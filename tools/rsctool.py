#!/usr/bin/env python3
"""rsctool - extract and replace the texts of a GEM resource file (.RSC) for language packs.

  rsctool.py dump  IN.RSC            > texts.txt     one text per entry:  id<TAB>text
  rsctool.py apply IN.RSC TEXTS OUT.RSC              replace texts by the translated ones

An entry id says where the text sits:  T<tree>.O<object>  (G_STRING, G_BUTTON, G_TITLE, the template of
G_TEXT/G_BOXTEXT/G_FTEXT/G_FBOXTEXT),  F<n> (free string, alerts),  I<n> (icon text).
Editable fields (te_ptext, te_pvalid) are never changed.  Text in the file uses the DOS code page
(cp437);  dump writes and apply reads UTF-8 text (umlauts as such);
"\\n" in a text stands for a line break.
Translations are not limited to the old length:  changed texts are appended to the end of the
file and the pointers re-aimed (the old bytes stay as unused garbage);  rsh_rssize grows.
Needs only the standard library.  GEM resource format: DRI GEM Programmer's Guide, GEM AES 3.
"""
import struct, sys

def hdr(d):
    return list(struct.unpack_from('<18H', d, 0))

NAMES = ('vrsn object tedinfo iconblk bitblk frstr string imdata frimg trindex nobs ntree nted nib nbb nstring nimages rssize').split()
G_BOX, G_TEXT, G_BOXTEXT, G_IMAGE, G_PROGDEF, G_IBOX, G_BUTTON, G_BOXCHAR, G_STRING, G_FTEXT, G_FBOXTEXT, G_ICON, G_TITLE = 20,21,22,23,24,25,26,27,28,29,30,31,32

def entries(d):
    """-> list of (id, offset of the 4-byte pointer field, current string offset)"""
    h = hdr(d); H = dict(zip(NAMES, h))
    out = []
    # trees -> objects
    tree_of = {}
    trees = struct.unpack_from('<%dI' % H['ntree'], d, H['trindex'])
    # trindex holds offsets of root objects; map object index -> (tree, obj)
    for t, root in enumerate(trees):
        i0 = (root - H['object']) // 24
        # objects of a tree: from root until the object with ob_flags LASTOB (0x20)
        i = i0
        while i < H['nobs']:
            tree_of[i] = (t, i - i0)
            fl = struct.unpack_from('<H', d, H['object'] + 24 * i + 8)[0]
            if fl & 0x20:
                break
            i += 1
    for i in range(H['nobs']):
        o = H['object'] + 24 * i
        typ = struct.unpack_from('<H', d, o + 6)[0] & 0xff
        spec = struct.unpack_from('<I', d, o + 12)[0]
        t, k = tree_of.get(i, (-1, i))
        if typ in (G_STRING, G_BUTTON, G_TITLE):
            out.append(('T%d.O%d' % (t, k), o + 12, spec))
        elif typ in (G_TEXT, G_BOXTEXT, G_FTEXT, G_FBOXTEXT):
            out.append(('T%d.O%d' % (t, k), spec + 4, struct.unpack_from('<I', d, spec + 4)[0]))
    for n in range(H['nstring']):
        p = H['frstr'] + 4 * n
        out.append(('F%d' % n, p, struct.unpack_from('<I', d, p)[0]))
    for n in range(H['nib']):
        p = H['iconblk'] + 34 * n + 8
        out.append(('I%d' % n, p, struct.unpack_from('<I', d, p)[0]))
    return out

def cstr(d, off):
    e = d.index(b'\0', off)
    return d[off:e].decode('cp437')

def dump(path):
    d = open(path, 'rb').read()
    seen = set()
    for ident, pos, off in entries(d):
        if off == 0 or off >= len(d):
            continue
        s = cstr(d, off)
        if s == '' or s in ('\xff',):
            continue
        print('%s\t%s' % (ident, s.replace('\\', '\\\\').replace('\n', '\\n').replace('\r', '\\r')))

def unesc(s):
    out, i = '', 0
    while i < len(s):
        c = s[i]
        if c == '\\' and i + 1 < len(s):
            n = s[i + 1]; i += 2
            out += {'n': '\n', 'r': '\r', '\\': '\\'}.get(n, '\\' + n)
        else:
            out += c; i += 1
    return out

def apply(inp, texts, outp):
    d = bytearray(open(inp, 'rb').read())
    tr = {}
    for line in open(texts, encoding='utf-8'):
        line = line.rstrip('\n').rstrip('\r')
        if not line or line.startswith('#') or '\t' not in line:
            continue
        k, v = line.split('\t', 1)
        tr[k] = unesc(v)
    new = bytearray()
    base = len(d)
    if base & 1:
        d.append(0); base += 1
    cache = {}
    n = 0
    for ident, pos, off in entries(bytes(d)):
        if ident not in tr or off == 0:
            continue
        old = cstr(d, off)
        txt = tr[ident]
        if txt == old:
            continue
        data = txt.encode('cp437') + b'\0'
        if len(data) <= len(old) + 1:           # fits:  overwrite in place
            d[off:off + len(data)] = data
        else:
            if txt not in cache:
                cache[txt] = base + len(new)
                new += data
            struct.pack_into('<I', d, pos, cache[txt])
        n += 1
    d += new
    struct.pack_into('<H', d, 34, len(d))       # rsh_rssize
    open(outp, 'wb').write(d)
    print('%d texts replaced, %d bytes added' % (n, len(new)), file=sys.stderr)

if __name__ == '__main__':
    a = sys.argv[1:]
    if len(a) == 2 and a[0] == 'dump':
        dump(a[1])
    elif len(a) == 4 and a[0] == 'apply':
        apply(a[1], a[2], a[3])
    else:
        sys.exit(__doc__)
