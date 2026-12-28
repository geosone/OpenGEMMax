#!/bin/bash
# Experimental:  build the ViewMAX GDOS (reference/viewmax/gdos, Caldera 1992/1999, GPL) from source
# with JWasm + Open Watcom.  Usage:  tools/build-vmgdos.sh OUTDIR [GEM=TRUE|FALSE]  (default TRUE = fonts etc.)
# Result: OUTDIR/vmgdos.exe  (about 21 KB with GEM=TRUE, 14 KB with FALSE).  Not yet a GEMVDI replacement:
# it wants VIEWMAX.INI ([DRIVERS] CurrentDrv/DriverN/MouseType/MousePort/VidPatch) and scans for SD*.* drivers.
set -e
OUT=${1:?outdir}; GEM=${2:-TRUE}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SRC=$ROOT/reference/viewmax/gdos/SRC
XM=${XM:-0}     # XM=1: link the FreeGEM/XM channel layer (src/gdos) into the core
[ "$XM" = 1 ] && XM_STUB=${XM_STUB:-0}
WATCOM=${WATCOM:-/opt/watcom}; export WATCOM PATH=$WATCOM/binl64:$WATCOM/binl:$PATH
mkdir -p "$OUT/src"
for f in "$SRC"/*; do [ -f "$f" ] && cp "$f" "$OUT/src/$(basename "$f" | tr A-Z a-z)"; done  # includes are lower case
cp "$SRC/MSG/GDOSMSG.DAS" "$OUT/src/gdosmsg.asm"
sed -i "s/^GEM\\([[:space:]]*\\)equ\\([[:space:]]*\\)[A-Z]*/GEM\\1equ\\2$GEM/" "$OUT/src/equates.inc"
# Open GEM Max: the loaded shell is GEM.EXE instead of the ViewMAX overlay (name field is 17 bytes)
sed -i "s/^app_name\([[:space:]]*\)db\([[:space:]]*\)'VIEWMAX.OVL',0,0,0,0,0,0/app_name\1db\2'${SHELLNAME:-GEM.EXE}',0,0,0,0,0,0,0,0,0/" "$OUT/src/data.asm"
# Open GEM Max: GEMVDI execs GEM.EXE with the command tail, and the AES takes the first word of the tail as the program to
# run instead of the desktop.  Blank the GEMVDI switches (/M= and so on) after they are read (the lines are commented out
# in the ViewMAX source, whose shell ignores the tail).
sed -i 's/^;;;;;//' "$OUT/src/command.asm"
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
if [ "$XM" = 1 ]; then python3 - "$OUT/src" <<'PY'
import sys
d=sys.argv[1]
def rd(n): return open(d+'/'+n,encoding='latin1').read()
def wr(n,t): open(d+'/'+n,'w',encoding='latin1').write(t)
e=rd('entry.asm')
a="\t\tcld\t\t\t\t; clear direction flag\n"
assert a in e
e=e.replace(a,a+"\n; Open GEM Max:  XM channel escapes (10..18, 30) and the ESC key go to the channel layer\n\t\textrn\txm_hook:near\n\t\tcall\txm_hook\n\t\tjnc\txm_normal\n\t\tjmp\tgood_citizen\nxm_normal:\n",1)
wr('entry.asm',e)
l=rd('loader.asm')
a="; Load and execute the application.\n"
assert a in l
l=l.replace(a,"\t\textrn\txm_start:near, xm_end:near\n\t\tcall\txm_start\t\t; Open GEM Max:  channel layer on\n"+a,1)
b="\t\tmov\tss, ss_save\n\t\tsti\n"
assert b in l
l=l.replace(b,b+"\t\tcall\txm_end\t\t\t; channel layer off (keeps the flags)\n",1)
import os
if os.environ.get('XMDBG'):
    c='\t\tint\tPCDOS\n\n; Restore the environment.\n'
    assert c in l
    l=l.replace(c,'\t\tint\tPCDOS\n\t\textrn\txm_dbgax:near\n\t\tcall\txm_dbgax\n\n; Restore the environment.\n',1)
o=rd('overlay.asm')
a='\t\tmov\tax, offset loader_code_start\n\t\tmov\tcl, 4\n\t\tshr\tax, cl\n\t\tadd\tax, seg loader_code_start\n\t\tinc\tax\n'
assert a in o
# the resident image now includes the XM code, the C code and DGROUP:  the overlay point is the end of the image
if not os.environ.get('XMNOOV'): o=o.replace(a,'\t\textrn\txm_end_seg:word\n\t\textrn\txm_end_off:word\n\t\tmov\tcl, 4\n\t\tmov\tax, xm_end_off\n\t\tadd\tax, 15\n\t\tshr\tax, cl\n\t\tadd\tax, xm_end_seg\n\t\tinc\tax\n',1)
wr('overlay.asm',o)
wr('loader.asm',l)
PY
fi
cd "$OUT/src"
MODS="entry gextend escape control fonts decode headers driver utility dosutil data loader dbcs chev overlay stack command inifile gdosmsg"
for f in $MODS; do jwasm -q -Zm -I. -Fo../$f.obj $f.asm; done
# MS C names (_name, cdecl); the assembler symbols are lower case, so link case-insensitive
wcc -bt=dos -mc -zq -s -zl -ecc -DBEZ -I. -fo=../bezier.obj bezier.c
XMOBJS=""; XMFIRST=""
if [ "$XM" = 1 ]; then
  # the FreeGEM/XM channel layer:  C sources of src/gdos (Open Watcom compact model, near code in _TEXT,
  # arguments on the stack, names without underscore) and the JWasm glue XMCORE.ASM
  mkdir -p xm && for f in "$ROOT"/src/gdos/*.[CH] "$ROOT"/src/aes/LARGE.C "$ROOT"/src/aes/CHASM.C; do cp "$f" xm/$(basename "$f" | tr A-Z a-z); done
  cp "$ROOT/src/gdos/XMCORE.ASM" xmcore.asm; cp equates.inc xm/
  jwasm -q -Zm ${XMDBG:+-DXMDBG=1} ${XMNOHOOK:+-DXMNOHOOK=1} ${XMNOSTART:+-DXMNOSTART=1} -I. -Fo../xmcore.obj xmcore.asm
  XMFLAGS="-bt=dos -mc -zu -nt=CODE -nc=CODE -zq -s -os -j -fpc -D__GEMXM__ -DI8086=1 ${XMDBG:+-DXMDBG=1} -w0 -fi=$ROOT/src/aes/xmabi.h -I."
  ( cd xm && for f in ch sw mn doscut dospaste tblparse gemdos large chasm xmstubs; do
      if [ -f $f.c ]; then wcc $XMFLAGS -fo=../../$f.obj $f.c; fi; done )
  XMOBJS="ch sw mn doscut dospaste tblparse gemdos large chasm xmstubs"; XMOBJS="xmcore $XMOBJS"
fi
cd ..
{ echo "format dos"; echo "name vmgdos.exe"; echo "option map=vmgdos.map, quiet, nodefaultlibs, nocaseexact"
  for f in entry bezier gextend escape control fonts decode headers driver utility dosutil data loader dbcs chev $XMFIRST overlay stack command inifile gdosmsg $XMOBJS; do echo "file $f.obj"; done
  if [ "$XM" = 1 ]; then echo "library ${WATCOM}/lib286/dos/clibc.lib"; fi; } > l.lnk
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
