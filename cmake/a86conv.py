#!/usr/bin/env python3
"""a86conv.py IN.A86 OUT.ASM [--data NAME ...]  -- first pass of the A86 to JWasm
port (the result is then fixed by hand).  Converts the operand syntax
(4[bp] -> [bp+4], es:2[bx] -> es:[bx+2], es:word ptr [bx] -> word ptr es:[bx]),
cseg/dseg, rb/rw, jmps/jmpf, and puts a leading underscore on the C data
names (EXTRN x:word/byte and the names given with --data)."""
import re, sys
src, dst = sys.argv[1], sys.argv[2]
data = set(sys.argv[4:]) if len(sys.argv) > 4 and sys.argv[3] == '--data' else set()
lines = open(src, 'rb').read().decode('latin1').replace('\x1a', '').splitlines()
# C data names:  EXTRN x:word / :byte
for l in lines:
    m = re.match(r'\s*extrn\s+(.*)', l, re.I)
    if m:
        for it in m.group(1).split(';')[0].split(','):
            it = it.strip()
            if re.match(r'\w+\s*:\s*(word|byte|dword)', it, re.I):
                data.add(it.split(':')[0].strip())
data = {d for d in data}
out = ['; converted from %s by cmake/a86conv.py, then fixed by hand' % src.split('/')[-1],
       '\t.8086', '\t.model\tsmall', '\toption\tcasemap:none', '']
def ren(t):
    for d in sorted(data, key=len, reverse=True):
        t = re.sub(r'(?<![\w.])%s(?!\w)' % re.escape(d), '_' + d, t)
    return t
for l in lines:
    code, sc, cm = l.partition(';')
    c = code
    if re.match(r'\s*(cseg)\s*$', c, re.I): out.append('\t.code' + (';' + cm if sc else '')); continue
    if re.match(r'\s*(dseg)\s*$', c, re.I): out.append('\t.data' + (';' + cm if sc else '')); continue
    if re.match(r'\s*end\s*$', c, re.I): out.append('\tend'); continue
    # operands
    c = re.sub(r'\b(es|cs|ds|ss):\s*(word|byte|dword)\s+ptr\s*\[', lambda m: '%s ptr %s:[' % (m.group(2), m.group(1)), c, flags=re.I)
    c = re.sub(r'\b(es|cs|ds|ss):\s*(word|byte|dword)\s+ptr\s+(\w+)', lambda m: '%s ptr %s:%s' % (m.group(2), m.group(1), m.group(3)), c, flags=re.I)
    c = re.sub(r'(\b(?:es|cs|ds|ss):)?\s*(-?\w+)\[(\w+(?:\+\w+)?)\]', lambda m: '%s[%s+%s]' % (m.group(1) or '', m.group(3), m.group(2)), c)
    c = re.sub(r'\bjmps\b', 'jmp short', c, flags=re.I)
    c = re.sub(r'\bjmpf\b', 'jmp', c, flags=re.I)
    c = re.sub(r'\bcallf\b', 'call', c, flags=re.I)
    c = re.sub(r'\brb\s+(\w+)', r'db \1 dup (?)', c, flags=re.I)
    c = re.sub(r'\brw\s+(\w+)', r'dw \1 dup (?)', c, flags=re.I)
    c = re.sub(r'\bextrn\s+(\w+):word\b', r'extrn \1:word', c, flags=re.I)
    c = ren(c)
    parts = [x.strip() for x in c.split('!')] if '!' in c else [c]
    for k, pt in enumerate(parts):
        out.append(('\t' + pt if k else pt) + (';' + cm if sc and k == len(parts) - 1 else ''))
open(dst, 'w', newline='\n').write('\n'.join(out) + '\n')
