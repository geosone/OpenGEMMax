#!/bin/sh
# Build the Free Pascal cross compiler  i8086-msdos  (16-bit DOS target) and its
# RTL from the installed FPC sources (/usr/lib/fpc/<ver>/source) into a private
# directory (nothing is installed into the system).
# Needs:  fpc (host), make, nasm, Open Watcom wlink (for linking DOS programs).
# Usage:  build-fpc-i8086.sh OUTDIR [WATCOM_BINDIR]
#         ->  OUTDIR/bin/ppc8086  (compiler),  OUTDIR/units/msdos  (RTL),
#             OUTDIR/tools/msdos-nasm (the name the FPC makefiles expect)
set -e
OUT=$(realpath -m "$1")
WBIN=${2:-/opt/watcom/binl64}
SRC=/usr/lib/fpc/$(fpc -iV)/source
[ -d "$SRC/compiler/i8086" ] || { echo "FPC sources with compiler/i8086 not found in $SRC" >&2; exit 1; }
command -v nasm >/dev/null || { echo "nasm not found" >&2; exit 1; }
WORK=$OUT/work
rm -rf "$WORK"; mkdir -p "$WORK" "$OUT/bin" "$OUT/tools" "$OUT/units"
cp -r "$SRC/compiler" "$SRC/rtl" "$SRC/packages" "$WORK/"
cp "$SRC/Makefile" "$SRC/Makefile.fpc" "$WORK/"
ln -sf "$(command -v nasm)" "$OUT/tools/msdos-nasm"
make -C "$WORK/compiler" compiler PP=fpc PPC_TARGET=i8086 CPU_TARGET=x86_64 OS_TARGET=linux >"$OUT/compiler.log" 2>&1
cp "$WORK/compiler/ppc8086" "$OUT/bin/"
PATH=$OUT/tools:$WBIN:$PATH make -C "$WORK/rtl" PP="$OUT/bin/ppc8086" CPU_TARGET=i8086 OS_TARGET=msdos all >"$OUT/rtl.log" 2>&1
cp "$WORK"/rtl/units/msdos/* "$OUT/units/"
echo "ready: $OUT/bin/ppc8086"
