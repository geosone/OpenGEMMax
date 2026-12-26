#!/usr/bin/env python3
"""cmpasm.py OBJ EXE EXEOFF [START [LEN]]  -- compare the instruction streams (mnemonics
and operand shapes with numbers masked) of the code of a ported module with the
original code in the EXE at EXEOFF; jmp short/near differences and relocation
numbers are ignored.  Exit status 1 if the streams differ."""
import struct, subprocess, sys, re
obj = open(sys.argv[1], 'rb').read(); exe = open(sys.argv[2], 'rb').read()
eo = int(sys.argv[3], 0); start = int(sys.argv[4], 0) if len(sys.argv) > 4 else 0
i = 0; code = b''
while i < len(obj):
    t = obj[i]; l = struct.unpack('<H', obj[i+1:i+3])[0]; b = obj[i+3:i+3+l-1]
    if t in (0xA0, 0xA1) and b[0] == 1:
        o = struct.unpack('<H', b[1:3])[0]; code = code.ljust(o, b'\0') + b[3:]
    i += 3 + l
code = code[start:]
n = int(sys.argv[5], 0) if len(sys.argv) > 5 else len(code)
def dis(data):
    r = subprocess.run(['ndisasm', '-b16', '-'], input=data, capture_output=True).stdout.decode()
    out = []
    for ln in r.splitlines():
        p = ln.split(None, 2)
        if len(p) < 3: continue
        ins = p[2]
        ins = re.sub(r'0x[0-9a-fA-F]+', 'N', ins)
        ins = re.sub(r'\b(jmp|jmp short|jmp near)\b', 'jmp', ins)
        ins = re.sub(r'\b(j[a-z]+)\s+(short|near)\b', r'\1', ins)
        ins = re.sub(r'\s+', ' ', ins).strip()
        ins = re.sub(r'(jmp|j[a-z]+) N$', r'\1', ins)
        out.append(ins)
    return out
a = dis(code[:n]); b = dis(exe[eo:eo+n+64])
bad = 0
for k in range(min(len(a), len(b))):
    if a[k] != b[k]:
        bad += 1
        if bad <= 12: print(k, 'mine:', a[k], '| orig:', b[k])
print('%d instructions compared, %d differ' % (min(len(a), len(b)), bad))
sys.exit(1 if bad else 0)
