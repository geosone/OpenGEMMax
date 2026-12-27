#!/bin/bash
# Experimental:  build the ViewMAX GDOS (reference/viewmax/gdos, Caldera 1992/1999, GPL) from source
# with JWasm + Open Watcom.  Usage:  tools/build-vmgdos.sh OUTDIR [GEM=TRUE|FALSE]  (default TRUE = fonts etc.)
# Result: OUTDIR/vmgdos.exe  (about 21 KB with GEM=TRUE, 14 KB with FALSE).  Not yet a GEMVDI replacement:
# it wants VIEWMAX.INI ([DRIVERS] CurrentDrv/DriverN/MouseType/MousePort/VidPatch) and scans for SD*.* drivers.
set -e
OUT=${1:?outdir}; GEM=${2:-TRUE}
SRC=$(cd "$(dirname "$0")/.." && pwd)/reference/viewmax/gdos/SRC
WATCOM=${WATCOM:-/opt/watcom}; export WATCOM PATH=$WATCOM/binl64:$WATCOM/binl:$PATH
mkdir -p "$OUT/src"
for f in "$SRC"/*; do [ -f "$f" ] && cp "$f" "$OUT/src/$(basename "$f" | tr A-Z a-z)"; done  # includes are lower case
cp "$SRC/MSG/GDOSMSG.DAS" "$OUT/src/gdosmsg.asm"
sed -i "s/^GEM\\([[:space:]]*\\)equ\\([[:space:]]*\\)[A-Z]*/GEM\\1equ\\2$GEM/" "$OUT/src/equates.inc"
# Open GEM Max: the loaded shell is GEM.EXE instead of the ViewMAX overlay (name field is 17 bytes)
sed -i "s/^app_name\([[:space:]]*\)db\([[:space:]]*\)'VIEWMAX.OVL',0,0,0,0,0,0/app_name\1db\2'${SHELLNAME:-GEM.EXE}',0,0,0,0,0,0,0,0,0/" "$OUT/src/data.asm"
# the INT EF entry signature: GEM.EXE (GEMSTART) checks for "GEMVDI" at offset 2 of the handler
sed -i "s/db\([[:space:]]*\)'ViewMAX1',0/db\1'GEMVDI',0,0/" "$OUT/src/entry.asm"
# Open GEM Max:  XM multitasking "channel" escapes (contrl[5] = 10..18, 30) as single-task stubs, so GEM.EXE's AES can
# start the desktop on this GDOS (the real channel layer, src/gdos/CH.C, is not linked yet).  intout[0..5] = 0,
# intout[2] = intin[0] (pr_load: "the loaded pid").  Set XM_STUB=0 to build the plain ViewMAX GDOS.
if [ "${XM_STUB:-1}" = 1 ]; then python3 - "$OUT/src/escape.asm" <<'PY'
import sys,re
p=sys.argv[1]; s=open(p,encoding='latin1').read()
s=s.replace("ge_check_app_buff:\n\t\tcmp\tax, 6\n\t\tjne\tend_gdos_escape\n\t\tcall\tesc_app_buff\n",
"ge_check_app_buff:\n\t\tcmp\tax, 6\n\t\tjne\tge_check_xm\n\t\tcall\tesc_app_buff\n\t\tjmp short end_gdos_escape\nge_check_xm:\n\t\tcmp\tax, 30\n\t\tje\tge_xm\n\t\tcmp\tax, 10\n\t\tjb\tend_gdos_escape\n\t\tcmp\tax, 18\n\t\tja\tend_gdos_escape\nge_xm:\n\t\tcall\tesc_xm_stub\n",1)
assert 'esc_xm_stub' in s
s=s.replace("end_gdos_escape:\n\t\tret\n","end_gdos_escape:\n\t\tret\n\nesc_xm_stub:\n\t\tlds\tbx, cs:intin\n\t\tmov\tdx, [bx]\n\t\tles\tdi, cs:intout\n\t\txor\tax, ax\n\t\tmov\tcx, 6\n\trep\tstosw\n\t\tles\tdi, cs:intout\n\t\tmov\tes:4[di], dx\n\t\tret\n",1)
open(p,'w',encoding='latin1').write(s)
PY
fi
cd "$OUT/src"
MODS="entry gextend escape control fonts decode headers driver utility dosutil data loader dbcs chev overlay stack command inifile gdosmsg"
for f in $MODS; do jwasm -q -Zm -I. -Fo../$f.obj $f.asm; done
# MS C names (_name, cdecl); the assembler symbols are lower case, so link case-insensitive
wcc -bt=dos -mc -zq -s -zl -ecc -DBEZ -I. -fo=../bezier.obj bezier.c
cd ..
{ echo "format dos"; echo "name vmgdos.exe"; echo "option map=vmgdos.map, quiet, nodefaultlibs, nocaseexact"
  for f in entry bezier gextend escape control fonts decode headers driver utility dosutil data loader dbcs chev overlay stack command inifile gdosmsg; do echo "file $f.obj"; done; } > l.lnk
wlink @l.lnk
# like ViewMAX's "EXEMOD /max 256":  without it DOS gives the program all memory and its INT 21h/48h (INI file buffer) fails
python3 - <<'PY'
import struct
d=bytearray(open('vmgdos.exe','rb').read())
min_=struct.unpack('<H',d[10:12])[0]
struct.pack_into('<H',d,12,max(256,min_))
open('vmgdos.exe','wb').write(d)
PY
ls -l vmgdos.exe
