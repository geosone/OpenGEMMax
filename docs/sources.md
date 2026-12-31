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

## From the gemworld page (http://www.retroarchive.org/cpm/archive/unofficial/gemworld.html)

Downloaded 2026-12-26 (zips in untrusted download directories, source files only, no binaries):

| in this tree | archive | what | licence |
|---|---|---|---|
| `reference/gem3-caldera` | gemfull.zip | GEM/3 v3.13 full source: AES, DESKTOP, GDOS, screen and printer drivers, SBKSETUP (`MRS/GEM3X/...`), with `license.txt` | Caldera 1999, GPL-2 |
| `reference/viewmax/{aes,desktop,gdos}` | viewaes, viewdesk, vm_gdos | ViewMAX (late GEM incarnation, Caldera/DRI) source, AES in C, GDOS in assembler; BETA code | Caldera 1999, GPL |
| `src/apps/workbench` | bench.zip | GEM Programmers' Workbench (C library for GEM apps, needs the Programmers' Toolkit) | GPL-2, Cyberspace Services 1999 |

Looked at, **not** taken (licence unclear or no source): the Atari ST GEM developer kit (alcyon/alcyon2/distkit,
DRI, Alcyon C and sample apps), GEM notes by Ken Mauro, the Cirrus Logic drivers (gem_scr, binary drivers), ViewMax
icons, the German GEM system/driver/app archives (binaries and resources only - useful for the language packs, to be
looked at), all application archives (Artline, GEM Draw, Paint, Publisher ... are commercial programs).  Still only
linked in `gem-sources.md`.

## Licence check of the driver sources (2026-12-31)

| directory | licence found | verdict |
|---|---|---|
| `src/drivers/video` | `license.txt` = GPL-2 (Caldera, from the OpenGEM tree) | fits |
| `src/drivers/printer` | `license.txt` = GPL-2 (Caldera) | fits |
| `src/drivers/mouse/VMMOUSE.ASM` | own code of this project | fits |
| `src/drivers/sound` (BDSB, BDSBPRO, BDSB16, BDCS4235 `.PAS`, `SND.TXT`) | **none**:  no licence text and no licence line in any file, only "written by Heinz Rath and Peter Sieg" in `SND.TXT` | **unclear**:  ask the authors (address in `SND.TXT`) for a GPL-compatible licence before a release;  until then do not rely on it for the Pascal rewrite, and keep it out of release archives |

The licence files only cover what the tree they came from says;  single files with their own copyright headers (for example the DRI headers in `src/vdi`) were not checked one by one.
