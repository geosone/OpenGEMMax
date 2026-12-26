# Atari ST GEM (68k) from EmuTOS - reference only, NOT part of the build

AES, VDI and DESKTOP of the Atari ST, as maintained in EmuTOS
(https://github.com/emutos/emutos, commit 5428e0d, 2026-12-24; includes `aes/ vdi/ desk/ include/`).
Licence: GPL-2.0-or-later (see `doc/license.txt`); the code derives from the Caldera 1999 GPL
release of DRI GEM, with the EmuTOS team's changes.  Kept here so it can be ported to Open GEM
Max later (68k to x86 16-bit), where the licence fits.  Not compiled by CMake.

ARAnyM 2.2.0 itself contains no GEM source (it boots EmuTOS/TOS); the Atari GEM
developer kit (DRI, licence unclear) is only linked in `docs/gem-sources.md`.
