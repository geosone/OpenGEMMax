# opengem/ -- components imported from OpenGEM 7

Imported 2026-12-26 from https://github.com/shanecoughlan/OpenGEM
(commit ac06b1a, "Prepared OpenGEM 7 RC3", source/OpenGEM-7-RC3-SDK).
OpenGEM is an extended FreeGEM distribution (GPL, Caldera Thin Clients /
Digital Research code).  The SDK's own licence text is GPL version 2; its
README says individual files stay the property of their authors, so every
directory keeps its own copyright headers and COPYING files.

Only source and resource files are taken.  Left out: binaries (*.EXE, *.COM,
*.OBJ, *.LIB, *.SYM, *.MAP), archives, the Pacific C compiler, the Turbo
Pascal and BASIC bindings, third-party programs (unzip, ctmouse, choice) and
the documentation PDFs.

| directory | what | OpenGEM path |
|---|---|---|
| src/vdi | GEM 3 VDI source | GEM VDI AND SOURCE CODE |
| src/drivers/video | display drivers (source) | VIDEO AND SOUND DRIVERS.../Display (source code) |
| src/drivers/sound | sound drivers | .../Sound Drivers for GEM |
| src/cpi | GEM CPI | .../GEM CPI SOURCE CODE |
| src/drivers/printer | printer drivers | PRINTER DRIVERS AND SOURCE CODE |
| src/apps/output | FreeGEM Output | GEM OUTPUT AND SOURCE CODE |
| src/apps/rcs3d | RCS 3D version | GEM RCS TOOLS |
| src/apps/iconedit | Icon Editor 2.00 | GEM FONT AND ICON EDITORS... |
| src/apps/sysfont | SYSFONT font editor | same |
| reference/desktop-3.2.3 | FreeGEM Desktop 3.2.3 | GEM DESKTOP AND SOURCE CODE (zip, unpacked) |
| reference/aes-opengem-ref | FreeGEM AES 3.0 as ported to Pacific C; reference only, the AES of this repo is SOURCE/AES (XM, multitasking) |

SegHaxx/FreeGEM (https://github.com/SegHaxx/FreeGEM, 2022) is a turnkey
OpenGEM 7 tree with Pacific C and DJGPP SDKs and holds no source of its own,
so nothing is imported from it; its GEM.BAT (starts GEMVDI with LH) and
GEMAPPS layout are the model for the start files.


## Other sources in this tree

- `src/atari`: EmuTOS (https://github.com/emutos/emutos, 5428e0d, 2026-12-24) aes, vdi, desk, include;
  GPL-2.0-or-later, derived from the Caldera 1999 GPL release of DRI GEM.
- `apps-bin`: GEMAPPS of SegHaxx/FreeGEM (https://github.com/SegHaxx/FreeGEM, c988fc8), the OpenGEM 7
  turnkey tree: binaries only, GPL.  The rest of that repository (Pacific C, DJGPP SDKs) is not taken.
- `reference/xm-3.0beta4`: niutech/FreeGEM-XM, the base of this repository.
