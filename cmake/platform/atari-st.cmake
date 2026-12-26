# Atari ST (68k, TOS/GEMDOS).  Not built yet:  the 68k sources (AES, VDI, DESKTOP and
# the BIOS-side glue, from EmuTOS, GPL-2+) are in src/atari for porting.  Planned
# toolchain:  vbcc (vbccm68k, installed) or Calypsi 68000 (/opt/calypsi/68000),
# defines MC68K=1 GEM_ATARI=1;  GEM_PLATFORM_DIR = src/platform/atari.
set(GEM_PLATFORM_DEFS MC68K=1 GEM_ATARI=1)
set(GEM_PLATFORM_DIR ${CMAKE_SOURCE_DIR}/src/platform/atari)
message(STATUS "GEM_PLATFORM=atari-st: nothing to build yet (sources: src/atari)")
