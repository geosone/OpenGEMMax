#!/usr/bin/env python3
"""cmpexe.py OBJ EXE [SEG [START]]  -- find the first code segment (LEDATA) of a ported
module OBJ in the original EXE and count identical bytes.  Differences are
expected only in relocation fields (2-4 bytes each).  Prints the match, the
EXE offset and the positions that differ."""
import struct, sys
obj = open(sys.argv[1], 'rb').read()
exe = open(sys.argv[2], 'rb').read()
want = int(sys.argv[3]) if len(sys.argv) > 3 else 1
start = int(sys.argv[4], 0) if len(sys.argv) > 4 else 0   # skip data at the start
i = 0; code = b''
while i < len(obj):
    t = obj[i]; l = struct.unpack('<H', obj[i+1:i+3])[0]; body = obj[i+3:i+3+l-1]
    if t in (0xA0, 0xA1) and body[0] == want:
        off = struct.unpack('<H', body[1:3])[0]
        code = code.ljust(off, b'\0') + body[3:]
    i += 3 + l
j = exe.find(code[start:start+16]) - start
if j < 0:
    print('no match of the first 16 bytes'); sys.exit(1)
diff = [k for k, b in enumerate(code) if exe[j+k] != b]
print('%d of %d bytes identical, EXE offset 0x%x, differing at %s' % (len(code)-len(diff), len(code), j, diff))
