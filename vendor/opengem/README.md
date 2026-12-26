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
| vdi | GEM 3 VDI source | GEM VDI AND SOURCE CODE |
| drivers-video | display drivers (source) | VIDEO AND SOUND DRIVERS.../Display (source code) |
| (sound drivers moved to src/sound) | sound drivers | .../Sound Drivers for GEM |
| cpi | GEM CPI | .../GEM CPI SOURCE CODE |
| drivers-printer | printer drivers | PRINTER DRIVERS AND SOURCE CODE |
| output | FreeGEM Output | GEM OUTPUT AND SOURCE CODE |
| rcs3d | RCS 3D version | GEM RCS TOOLS |
| iconedit | Icon Editor 2.00 | GEM FONT AND ICON EDITORS... |
| sysfont | SYSFONT font editor | same |
| desktop-3.2.3 | FreeGEM Desktop 3.2.3 | GEM DESKTOP AND SOURCE CODE (zip, unpacked) |
| aes-opengem-ref | FreeGEM AES 3.0 as ported to Pacific C; reference only, the AES of this repo is SOURCE/AES (XM, multitasking) |

SegHaxx/FreeGEM (https://github.com/SegHaxx/FreeGEM, 2022) is a turnkey
OpenGEM 7 tree with Pacific C and DJGPP SDKs and holds no source of its own,
so nothing is imported from it; its GEM.BAT (starts GEMVDI with LH) and
GEMAPPS layout are the model for the start files.
