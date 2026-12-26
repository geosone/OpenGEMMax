#!/usr/bin/env python3
"""Lattice C allows nested comments, Open Watcom does not.  Rewrite the inner
/* ... */ pairs of a nested comment to (* ... *) so the outer one ends at its
own closing delimiter.  Usage: denest.py FILE...  (in place, byte safe)."""
import sys
def denest(b):
    out = bytearray(); i = 0; n = len(b); depth = 0; ch = 0
    instr = None
    while i < n:
        c = b[i:i+1]
        if depth == 0:
            if instr:
                out += c
                if c == b'\\': out += b[i+1:i+2]; i += 1
                elif c == instr: instr = None
                i += 1; continue
            if c in (b'"', b"'"): instr = c; out += c; i += 1; continue
            if b[i:i+2] == b'/*': depth = 1; out += b'/*'; i += 2; continue
            out += c; i += 1; continue
        if b[i:i+2] == b'/*': depth += 1; out += b'(*'; i += 2; ch += 1; continue
        if b[i:i+2] == b'*/':
            depth -= 1
            out += b'*/' if depth == 0 else b'*)'
            i += 2; continue
        out += c; i += 1
    return bytes(out), ch
tot = 0
for p in sys.argv[1:]:
    b = open(p, 'rb').read()
    o, ch = denest(b)
    if o != b:
        open(p, 'wb').write(o); tot += 1; print(p, ch)
print(tot, 'files changed')
