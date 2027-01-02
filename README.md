# Open GEM Max

GEM desktop for DOS with task switching (FreeGEM/XM), brought up to date,
built with CMake and Open Watcom, and made to work with
[Open 386MAX](https://github.com/geosone/Open386MAX) and
[Open MaxView](https://github.com/geosone/OpenMaxView).

Working name of the repository so far: FreeGEM-XM (fork of niutech/FreeGEM-XM,
FreeGEM/XM 3.0beta4 by Ben A L Jemmett, from the Digital Research / Caldera
GEM/XM sources).  Licence: GNU General Public License (see LICENSE.TXT and the
notices in the sources).

## What GEM/XM does

GEM/XM (Digital Research, 1986/87) is GEM 3 with a task switcher:  up to ten
GEM and DOS programs at once, swapped out to expanded memory (XM).  The `+`
key of the keypad opens the DOS menu to switch to another program or copy and
paste between DOS programs.

## Layout

| path | content |
|---|---|
| `src/aes`, `src/desktop`, `src/gdos` | the XM sources (AES, Desktop, GDOS with the task switcher); shared between machines (`#if I8086` / `#if MC68K` as in the original DRI code) |
| `src/vdi` | GEM 3 VDI source (from OpenGEM 7) |
| `src/drivers/{video,sound,printer}` | display, sound (Pascal, built with FPC) and printer drivers |
| `src/cpi`, `src/apps/{output,rcs3d,iconedit,sysfont,workbench}` | CPI, FreeGEM Output, RCS 3D, icon and font editors |
| `src/atari` | Atari ST 68k GEM (AES, VDI, DESKTOP) from EmuTOS, GPL-2+; for the Atari port, not built yet |
| `src/platform/<machine>` | machine dependent modules of each port (DOS: assembler/DOS glue, moving here step by step) |
| `reference/` | other GEM source trees for comparison and merging: `xm-3.0beta4` (the release as it was), `gem3-caldera` (GEM/3 3.13 AES, DESKTOP, GDOS incl. GDOS source, drivers), `viewmax` (ViewMAX AES/Desktop/GDOS), OpenGEM's Desktop 3.2.3 and AES port |
| `apps-bin` | binary GEM apps of the FreeGEM/OpenGEM 7 distribution (games, tools; no source) |
| `src/gdos` (targets `gdos_vm`, `gdos_vm_debug`) | GDOS built from the ViewMAX source with the XM channel layer (`cmake --build build --target gdos_vm`, result `vmgdos.exe`, installed as `GEMSYS/GEMVDI.EXE`); DOS applications, cut and paste work, see `docs/gdos.md` (known gaps: Exit to DOS from the desktop menu, `v_contourfill`/`v_get_pixel`) |
| `lang`, `tools/rsctool.py` | language packs (Deutsch, English): translation tables for the resource files, tool that extracts and rebuilds the `.RSC`; `cmake --build build --target lang` |
| `docs` | `sources.md` (where each part comes from, licences), `gem-sources.md` (links of the gemworld page) |
| `cmake`, `CMakeLists.txt` | the build; `-DGEM_PLATFORM=dos` (default) or `atari-st`;  one file per machine in `cmake/platform/` |
| `tests` | compatibility tests (QEMU, the harness of Open 386MAX) |

One tree for all variants:  XM (multitasking, DOS), OpenGEM 7 / FreeGEM (VDI,
drivers, apps), the Atari ST code.  A new computer is a new
`cmake/platform/<name>.cmake` and a directory in `src/platform/`.

## The Open GEM Max project:  changes against FreeGEM/XM 3.0beta4

Done:

- **DESKTOP.APP builds** (`src/desktop`, `cmake --build build --target desktop`, 65 KB) with Open Watcom/JWasm and runs on the test image with the new `GEM.EXE`:  windows, icons, menus, DOS shell round trip.  Changes:  Metaware High C specifics out (`HCSMALL.C`, `RTLASM.A86`), pointer-type casts, `dos_func` takes the packed far pointer, `NULLPTR` is `0`, `DESKSTAR`/`DESKOS30`/`PROEND` ported to JWasm (G, the global structure, sits behind the image like the AES's D;  its size comes from `sizeglo()`), long-pointer helpers and `GSX2`/`CHASM` shared with the AES, names longer than 8 characters (Link86 cut them) fixed (`inf_folder` to `inf_fold`, `debug_run`).  The old A86 files are in `reference/xm-3.0beta4/desktop-a86`.

- Sources of OpenGEM 7 RC3 imported (`src/vdi`, `src/drivers`, `src/apps`, `src/cpi`); GPL sources only, no
  binaries, no third-party tools.
- Source tree sorted: sources in `src/`, the old release in `reference/`.
- Ctrl-Z end-of-file bytes removed from the DOS sources (Open Watcom stops at
  them).
- CMake build with an Open Watcom toolchain file; all 31 AES C modules
  compile (-DMULTIAPP=1).  Changes for Watcom: nested comments (Lattice
  allowed them, `cmake/denest.py`), K&R calls with packed LONG arguments
  (`forkq`, `dos_func`), pointer casts, varargs of `dbg`/`sprintf`.
- Compatibility, measured with the original binaries (QEMU, MS-DOS 6.22):  the
  desktop starts without a memory manager and with Open 386MAX 9.00
  (`DOS=HIGH,UMB`).

Planned:

- The C modules of Desktop and GDOS.
- The A86 modules to JWasm or C; AES linked and compared with the finished
  `GEM.EXE`.  Done in C: `LARGE.C` (long-pointer helpers, far pointers), `CHASM.C`
  (BIOS keyboard and serial calls).  Left: `GEMASM`, `GEMDOSIF`, `GEMOBJOP`,
  `GEMSTART`/`GEMGMAIN` (start-up and segment layout), `GSX2`, `OPTIMOPT`.  Done in
  JWasm: `GEMASM.ASM` (dispatcher, context switch), byte for byte as the original
  code in `GEM.EXE` apart from the relocation fields (`tests/cmpexe.py`), and
  `GEMDOSIF.ASM` (DOS interface, interrupt handlers; made with `cmake/a86conv.py`,
  instruction by instruction as the original, `tests/cmpasm.py`), `GEMOBJOP.ASM`,
  `GSX2.ASM` and `OPTIMOPT.ASM` (all three instruction by instruction as the
  original), `GEMSTART.ASM`, `GEMGMAIN.ASM`, `PROEND.ASM` (start-up; `PROGEND` in its
  own last segment).  The AES now links to `GEM.EXE` (`cmake --build build`, wlink,
  71.9 KB; the original is 77.3 KB).  Status:  on the test image (original GEMVDI) the new `GEM.EXE` starts, takes the
  interrupts, creates its 12 processes, runs the dispatcher and event loop
  (ctlmgr and the null managers wait in `ev_multi`), loads GEM.RSC, switches to the
  graphics screen and starts the original DESKTOP.APP:  the desktop with menu bar, file windows, icons and mouse works Mouse (CTMOUSE), menus and `Options -> Enter DOS commands` (switch to a DOS shell and back after `exit`) work: `tests/qemu-desktop.sh`.  XM swaps to the highest drive letter (`LASTDRIVE=Z`, `SUBST Z: C:\XMSWAP`; without it the original GEM.EXE hangs the same way).  The DOS shell runs through GDOS (`pr_exec`/`pr_load`), like with the original;  the numeric-keypad `+` popup does not appear in QEMU, neither with the original GEM.EXE.  Accessory start and several programs at once are not tested yet.  Debug aid:  `-DTRACE=1` (`XMTRACE.H`, macro
  `MK('x')`) writes progress letters to QEMU's debug port 0xE9
  (`-debugcon file:...`).  Pitfalls found so far:  Lattice callers restored SP
  from BP, so asm routines popped their own arguments (`xmabi.h` marks them
  callee-cleaning);  the asm routines (`inside`, `rc_copy`, ...) trash SI/DI, so
  the default calling convention declares them modified;  `D`, the global
  structure, lives behind the program image (`PROEND.ASM`) and must be the last
  data of the group;  `disp()` needs the Lattice stack frame for `savestat`
  (now in `GEMASM.ASM`, the rest is `disp2()`);  `xmabi.h` is a build dependency
  of every C module (it is force-included).

## Build

    cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE=cmake/watcom-dos.cmake
    cmake --build build

Open Watcom is expected in `/opt/watcom` (`-DWATCOM=` to change).


## Pascal parts (Free Pascal is a build dependency)

The sound drivers (`src/drivers/sound`, Turbo/Borland Pascal) are part of the system, so
`fpc` is required.  FPC has no 16-bit DOS compiler in its packages, so CMake builds
the `i8086-msdos` cross compiler and RTL once from the installed FPC sources
(`cmake/build-fpc-i8086.sh`, needs `fpc`, `make`, `nasm`, Open Watcom `wlink`) into
`build/fpc8086`;  `-DFPC8086=/path/to/ppc8086` uses an existing one.
`cmake --build . --target sound` builds the drivers;  they are being ported
(Turbo Pascal `inline(...)` machine code to `asm` blocks, pointer types), so the
target is not in the default build yet.
