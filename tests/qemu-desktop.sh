#!/bin/bash
# Smoke test: boot the msdos622 test image (Open386MAX build/dosdisk, partition at
# 32256) with GEMVDI + the new GEM.EXE + CTMOUSE under QEMU, open Options ->
# "Enter DOS commands" with the mouse, type `ver` and `exit`, screenshots in OUTDIR.
# XM swaps to the highest drive letter:  LASTDRIVE=Z and SUBST Z: C:\XMSWAP (without it
# even the original GEM.EXE hangs at "Enter DOS commands").
# usage: tests/qemu-desktop.sh IMAGE OUTDIR [GEM.EXE]   (IMAGE is modified!)
# needs Open386MAX (linux/test/dosboot.sh) in $OPEN386MAX (default ~/mars/DOS/Open386MAX)
# and CTMOUSE.EXE in $CTMOUSE.  The mouse is relative: QEMU units ~ 1.25-2 px.
IMG=$1; OUT=$2; GEM=${3:-$(dirname $0)/../build/src/aes/gem.exe}
O=${OPEN386MAX:-$HOME/mars/DOS/Open386MAX}
mcopy -o -i $IMG@@32256 "$GEM" ::/GEMBOOT/GEM.EXE
mcopy -o -i $IMG@@32256 "${CTMOUSE:?set CTMOUSE=path/CTMOUSE.EXE}" ::/CTMOUSE.EXE
a=""; for i in 1 2 3 4 5 6; do a="$a mon:mouse_move+8+0 sleep:0.3"; done
b=""; for i in $(seq 1 20); do b="$b mon:mouse_move+0+5 sleep:0.3"; done
cd $O && ACCEL="-accel tcg" TESTDIR=$OUT CONFIG='LASTDRIVE=Z|FILES=40|BUFFERS=20|SHELL=C:\COMMAND.COM C:\ /E:1024 /P' \
 AUTO='@ECHO OFF|PATH C:\;C:\GEMBOOT|MD C:\XMSWAP|SUBST Z: C:\XMSWAP|CTMOUSE|CD \GEMSYS|GEMVDI|CD \GEMBOOT|GEM' \
 STEPS="sleep:50 shot:desktop mon:mouse_move+-400+-400 sleep:1 $a $b shot:menu mon:mouse_button+1 sleep:1 mon:mouse_button+0 sleep:8 shot:dos type:ver sleep:3 shot:ver type:exit sleep:10 shot:back" \
 timeout 280 linux/test/dosboot.sh $IMG
