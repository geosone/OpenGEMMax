# GDOS / GEMVDI:  which tree has what

Compared on 2026-12-26 (sources in `reference/`, `src/vdi`, `src/gdos`).

| Tree | What it is | Date | Special |
|------|------------|------|---------|
| `src/vdi` (= `reference/gem3-caldera/MRS/GEM3X/GDOS` = OpenGEM SDK "GEM 3 VDI source code", byte-identical) | GEM VDI/GDOS core, GEMVDI "Version 2.3", RASM-86 (A86) | 1987 | the base |
| `reference/viewmax/gdos` | ViewMAX GDOS, Caldera Thin Clients, converted from RASM-86 to MASM on 23.7.1992, GPL | 1992 / released 1999 | **newer**:  Bezier curves (`GEXTEND.ASM`, `BEZIER.C`), double byte characters (`DBCS.ASM`), country/environment switch `CHGENV` (`parse_country`), INI-file loader (`INIFILE.ASM`), overlay start-up (`OVERLAY.ASM`), language-dependent messages (`MSG/GDOSMSG.DAS`), `CHEV.ASM`.  Loader reduced to 268 lines (577 in 1987). |
| FreeGEM/XM `GDOS.OBJ` + `LOAD.OBJ` (`reference/xm-3.0beta4/gdos-objects-without-source`) | GEMVDI "Version 3.0 beta 4", ASSIGN.SYS driver loading, built with RASM-86 1.3 (1984) | 2000 | **no source**.  Its symbol table (`GEMVDI.SYM`) matches the 1987 core (WS_*, ASSIGN_SEG, CHECK_AND_LOAD, STEP_ASIDE ...).  No Bezier, no DBCS. |
| `src/gdos` (XM C and A86 sources) | the multitasking part around the core:  task switch (`SW.C`), menu (`MN.C`), cut and paste (`DOSCUT.C`, `DOSPASTE.C`), keyboard steal, INT hooks, ASSIGN.SYS table parser (`TBLPARSE.C`), GDOS escapes 10..17 (pr_exec ...) | 1999/2000 | XM only |

Result:  XM's GDOS core is the older (1987) line;  the *newer* VDI functions (Bezier, DBCS,
CHGENV, INI file, messages) exist only in the ViewMAX tree.  The multitasking part only in XM.
Of the XM symbols, only `LOAD_DRIVER`, `NUM_DRIVER_RECORDS`, `SIZE_FILE`, `GDOS20`, `CH_STK`,
`LABELS` are in no source (the driver loader inside `LOAD.OBJ`).

## Plan (keep every function)

1. Rebuild the 1987 core from `src/vdi` and check it against `GDOS.OBJ`/`GEMVDI.SYM` (same symbols,
   same size order of magnitude) so that the `.OBJ` without source can be replaced.
2. Replace `LOAD.OBJ` (loader) by the 1999 ViewMAX `LOADER.ASM`/`INIFILE.ASM` ideas or a new
   `LOAD_DRIVER` written from the 1987 `LOADER.A86` (ASSIGN.SYS format must stay).
3. Add, switchable in CMake (`GDOS_BEZIER`, `GDOS_DBCS`, `GDOS_CHGENV`):  `GEXTEND.ASM` +
   `BEZIER.C`, `DBCS.ASM`, `parse_country` from ViewMAX.
4. Keep all XM additions of `src/gdos` (multitasking, cut and paste, escapes 10..17).
5. Test with VDI programs (Desktop, Output, Bezier test) in QEMU and under Open386MAX/MaxView.

## Corrections after the detailed comparison (2026-12-26)

- XM's core is the 1986 GEM/2 VDI (not the 1987 one);  neither newer core reads ASSIGN.SYS (both
  scan `SD*.*`), so the loader and the XM glue symbols (`GD_CLI`, `AD_*`, `GSX_SAV`, `GDOS_13_ENTRY` ...)
  must be recreated for a replacement of `GDOS.OBJ`/`LOAD.OBJ`.
- All 19 ViewMAX GDOS modules assemble with JWasm (tested, not linked), with `GEM=TRUE` and `FALSE`.
  ViewMAX ships `GEM=FALSE`;  Bezier is compiled out unless `-DBEZ`.
- The screen driver sources are not in `src/drivers/video` (only the Display control panel):  they are in the
  OpenGEM RC3 SDK (`SOURCE CODE - All Normal Drivers`, 40 FreeGEM drivers, VESA up to 1280x1024, `v_delay`
  1000, Bezier 136/137, code pages).  Licence: GPL-2, but 107 of 466 `.a86` have no header and 34 contain
  disassembler artefacts (parts disassembled from DRI binaries) - unclear, to be checked file by file.
- `v_contourfill` (103) and `v_get_pixel` (105) are `v_nop` in all PC drivers;  EmuTOS has both in C.
- `src/cpi/GEM.CPI` (13 code pages) is newer than `apps-bin/GEMSYS/GEM.CPI` (9).

## Status 2026-12-27:  the ViewMAX GDOS builds from source
`tools/build-vmgdos.sh OUTDIR` assembles all 19 modules of `reference/viewmax/gdos` with JWasm (lower-case copy of the sources,
the includes are lower case), compiles `BEZIER.C` with Open Watcom (`-ecc -DBEZ`, MS C names) and links with `wlink`
(`nodefaultlibs, nocaseexact`) to `vmgdos.exe` (21 KB with `GEM=TRUE`).  Put into the QEMU test image as `GEMSYS\GEMVDI.EXE`
it starts and prints "Bad or missing VIEWMAX.INI file":  it reads `[DRIVERS] CurrentDrv/DriverN/MouseType/MousePort/VidPatch`
from `VIEWMAX.INI` (path = `%DRDOSCFG%` or the load directory) and scans `SD*.*` drivers.  A `VIEWMAX.INI` in `C:\GEMSYS`
(also with `SET DRDOSCFG=C:\GEMSYS`, upper and mixed case) was still refused;  the cause is not found yet (read `INIFILE.ASM`
`find_section/find_item`, debug with the KVM+gdb method).  Next:  get it to load `IBMVGAP9.SYS`, then re-add the XM glue (see Plan).

**Cause of "Bad or missing VIEWMAX.INI" found (2026-12-27):**  with per-call-site error codes the failing call was `allocate_memory` (INT 21h/48h for the INI buffer):  the linked EXE had max-alloc 0xFFFF, so DOS gave it all memory.  ViewMAX runs `EXEMOD /max 256`;  `tools/build-vmgdos.sh` now patches the EXE header the same way (max-alloc 256).  Not yet re-tested in QEMU (the host's single QEMU slot was needed by another job).

**QEMU test with max-alloc 256 (2026-12-27):** the INI error is gone.  With `VIEWMAX.INI` in `C:\GEMSYS` and `SET DRDOSCFG=C:\GEMSYS` the source-built GDOS gets past INI parsing and driver selection and then prints "ViewMAX not found":  it is the ViewMAX loader and wants to exec `VIEWMAX.EXE` (the shell) after installing itself.  To use it for Open GEM Max the exec target has to become `GEMBOOT`/`GEM.EXE` and the XM glue symbols (see Plan) are still missing.

**Shell name (2026-12-27):** `tools/build-vmgdos.sh` now patches `app_name` (`VIEWMAX.OVL`) to `GEM.EXE` (env `SHELLNAME`).  In QEMU the source-built GDOS then starts `GEM.EXE`, which stops with "GEMVDI not present in memory":  the XM interface (the `GEMVDI` presence check / INT 0xEF-style entry, `GD_CLI`, `AD_*`, `GSX_SAV`) is what is still missing.

**GEM runs on the source-built GDOS (2026-12-27):** with the INT EF signature patched to `GEMVDI` (GEMSTART checks it), `GEM.EXE` starts on top of the ViewMAX-source GDOS in QEMU, loads the screen driver, and the AES draws (white screen with an AES alert "This application cannot find the folder or document ..." from the desktop start, most likely the working directory / DESKTOP.INF path of the test image, to be checked).  Open:  verify fonts, mouse, VDI test programs, then the XM glue (multitasking escapes, cut and paste, ASSIGN.SYS loader).

**Cause of the AES alert found (2026-12-27, INT 21h trace `tools/trace21.asm`):**  no DOS call fails.  The AES (`sh_main` -> `pr_load(pid)` -> `gsx_ncode`, `contrl[5]=12`) asks the GDOS for the XM *channel/switcher* escapes (`CH.C`: 10 create, 11 shrink, 12 load, 13 exec dos, 14 exit, 15 menu address, 16 channel info, 17 memory alloc, 18 soft interrupt, 30 snapshot).  The ViewMAX GDOS does not know them, returns a non-zero `intout[0]`, `fm_error` shows "cannot find the folder or document" and the desktop is never started.  So the missing XM glue is not only symbols:  the whole channel layer (`src/gdos/CH.C`, `SW.C`, `MN.C`, `DOSCUT/PASTE`, `GEMDOS.C`, asm) has to be linked into the new core and entered from `gdos_entry` for these escape numbers (single-task fallback:  `11`/`12`/`13`/`14` could be stubs that return 0 with `intout[2]=pid`).
Other findings:  the loader sets the DOS directory to `app_path` (default `\`) before the exec (harmless);  `SHELLNAME=COMMAND.COM tools/build-vmgdos.sh` gives a DOS prompt with the GDOS resident (for debugging).

**Stub for the XM channel escapes (2026-12-27):** `tools/build-vmgdos.sh` (default `XM_STUB=1`) patches the copy of `ESCAPE.ASM`:  escapes 10..18 and 30 return zeros with `intout[2]=intin[0]` (single-task fallback: "load OK, pid loaded").  Built (21766 bytes), not yet tested in QEMU (slot with pcgeos).  Expected: the AES starts the desktop;  no multitasking/swapping until `CH.C`/`SW.C` are linked in.

**The desktop runs on the source-built GDOS (2026-12-27, QEMU):** with `XM_STUB=1` the AES starts `DESKTOP`:  menu bar, the `C:\` window with folders/files, the "Disk Drives" window (hard disk, floppy), icons, pointer all draw correctly on the ViewMAX-source GDOS + `IBMVGAP9.SYS` (640x480x16).  Still stubbed:  multitasking/swapper, cut and paste, desk accessories (channel layer).  Next:  mouse/keyboard checks, VDI test programs, then link `CH.C`/`SW.C`.

## Plan:  link the XM channel layer into the source-built GDOS (2026-12-27)
Compile test with Open Watcom (`wcc -bt=dos -mc -zq -s -os -j -fpc -D__GEMXM__ -fi=src/aes/xmabi.h -I.`, lower-case copies of the headers):
`DOSCUT.C` and `TBLPARSE.C` compile cleanly;  `CH.C` (3 errors), `MN.C` (4), `DOSPASTE.C` (3), `GEMDOS.C` (8), `SW.C` (~16) fail only on
Lattice-isms:  old-style declarations vs. calls (`dos_func(ax, lodsdx, hidsdx)` called with a LONG), undeclared core symbols
(`ad_intout`, `ad_rdbuff`) and `SIZEARENA` (`CH.H` has two definitions under `#if`).  The 8 `.A86` files (`CHASM`, `CUTASM`, `DOSASM`,
`INTS`, `LARGE`, `STEALKBD`, `CXC33`, about 1100 lines) need RASM-86 -> JWasm conversion (`cseg`, `rd`, `.380h` absolute operands).
Steps:  (1) fix the C compile errors;  (2) port the A86 files;  (3) export from the ViewMAX core what the channel layer reads
(`intin/intout/contrl` pointers as `ad_*`, `gsx_sav`, `GD_CLI`, `AD_*`) and call `ch_entry` from `gdos_entry` instead of the stubs;
(4) hook INT 16h/21h (INTS) and the keyboard stealer;  (5) test (AES multitasking, DOS apps, cut and paste).

**Step 1 progress (2026-12-27):**  `src/gdos/GEMDOS.C` now has the AES-style `dos_func(ax, LONG dsdx)` / `dos_gcdir(drive, LONG)`.  With `-DI8086=1` (needed for `SIZEARENA` in `CH.H`) `GEMDOS`, `MN`, `DOSCUT`, `TBLPARSE` compile;  `SW.C` (ULLESS/ULGREQ/ULGRTR/ULLSEQ unsigned-long compares: asm helpers in the old `GDOS.OBJ`/`DOSASM`, to be recreated), `CH.C` (`ad_intout`, i.e. the core's `AD_*` pointers; the ViewMAX core calls them `contrl/intin/ptsin/intout/ptsout`) and `DOSPASTE.C` (`ad_rdbuff`) still need core symbols.
Tried and dropped:  linking XM's prebuilt `obj-gdos/*.OBJ` (CH, SW, ...) with the ViewMAX objects:  wlink refuses (segment CODE in groups CGROUP and PGROUP, `CHASM.OBJ` invalid);  the C sources are the way.

## XM channel layer linked into the source-built GDOS (2026-12-27)
`XM=1 tools/build-vmgdos.sh OUTDIR` now links the whole FreeGEM/XM channel layer into the ViewMAX-source GDOS (38 KB `vmgdos.exe`):
the C sources of `src/gdos` (`CH SW MN DOSCUT DOSPASTE TBLPARSE GEMDOS` + `src/aes/LARGE.C CHASM.C` + `XMSTUBS.C`, Open Watcom compact model,
`-fi=src/aes/xmabi.h`) and `src/gdos/XMCORE.ASM` (JWasm, in the core's CODE segment:  `INTS`, `STEALKBD`, `CUTASM`, `DOSASM`, the CHASM BIOS helpers and
the GDOS-core interface listed in `GDOSLOAD.EXP`:  `gd_cli`, `gd_exec`, `gdos_ds`, `ad_contr/intin/intout`).  Hooks patched into the core copies:
`ENTRY.ASM` calls `xm_hook` first (XM escapes 10..18/30 and the ESC key go to `ch_entry`, the stack is switched to `gl_curss:gl_cursp` after it, like XM's GDOS did),
`LOADER.ASM` calls `xm_start` (`ch_start`, `chg_ints`) before and `xm_end` (`rest_ints`, `ch_end`) after the exec of the shell.  Lattice leftovers fixed:  6-character external names
(`dos_pars` = `dos_parsefilename`, `ros_revv` ...), `ch_setgdint` = `ch_setgdints`.  Not tested in QEMU yet.

First QEMU run of the XM=1 build hung before the desktop:  Open Watcom's compact model assumes SS = DGROUP, the loader runs on its own stack, so
`ch_start` wrote its globals through `ss:`.  The XM C sources are now compiled with `-zu` (globals through `ds:`).

## The XM channel layer runs: desktop boots (2026-12-27, QEMU)
`XM=1 tools/build-vmgdos.sh OUTDIR TRUE` (about 60 KB `vmgdos.exe`) + the normal `gem.exe` boots to the full desktop (menu bar, `C:\` and "Disk Drives" windows, icons, mouse).  `ch_start`, escape 15 (menu address), 11 (shrink) and 10 (create) return correctly.  The bugs found on the way (all fixed):
- **Overlay size:**  the loader's overlay computes `overlay_segment` from `prog_size`.  The patched `overlay.asm` now uses `xm_end_seg:xm_end_off` (marker `xm_end_marker` after the last XM code) so the whole image, C code included, stays resident.  Using only the segment was about 0x2f paragraphs too low.
- **C code in the CODE segment:**  Open Watcom `switch` jump tables are addressed relative to the text segment (`mov ax,cs:[table+di]; jmp ax`).  The C files must be in the same segment as the asm code: `-nt=CODE -nc=CODE`.  Otherwise `ch_entry` jumped to garbage.
- **C stack:**  `ADDR(&local)` and `-zu` assume SS = DS, so the stack lives in DGROUP (`XMCORE.ASM`, `dw 8192 dup(0)` = 16 KB).  3 KB overflowed into the data (dispatcher hang, random crashes at `0000:0017`), 4 KB gave only the menu bar.  The stack can be shrunk after measuring.
- **Font reserve:**  `ch_start` takes all free DOS memory for the swap arena, but the font loader at `v_opnwk` needs memory.  `CH.C` keeps 32 KB outside the arena (96 KB failed with "GEM 3.0 needs 512K").
- **Unsigned long compares** in `SW.C` need casts (`ULONG` is signed in this tree).
- Debug switches (all `ifdef`ed): `XMDBG=1` (logs opcode/escape/SS words to physical `9E00:0000`, read it with the QEMU monitor `xp /900xh 0x9e000`), `XMNOHOOK=1`, `XMNOSTART=1`;  AES `-DTRACE=1` writes markers to port 0xE9 (`-debugcon file:...`).

**Desk accessories work (2026-12-28, QEMU):**  the "desk" menu of this desktop is the title on the right ("DESKTOP"); F10 opens it with "Desktop info...", Calculator, Clock and Print Spooler, i.e. `CALCLOCK.ACC` was loaded by `sh_ldacc` through escapes 10/12 and registered itself with `menu_register`.  The earlier "no Desk menu" was a misreading.  The `-DTRACE=1` AES + `XMDBG` GDOS combination ends with "Unable to free memory" after the accessory starts (debug-build artefact; the normal build is fine).  Not yet tested with the channel layer: opening an accessory, a second GEM app, DOS app launch (12/13), cut and paste.  Mouse movement through the QEMU monitor does not reach the guest in this setup (keyboard/F10 only).

## Mouse in the QEMU tests (2026-12-28)
- The ViewMAX screen driver (`IBMVGAP9.SYS`) has **mouse type 0 (none) by default**:  the pointer then only moves with the arrow keys.  The type is patched into the driver by the GDOS command line `GEMVDI /M=<port><type>` (`mouse_switch`/`mouse_patch`, the driver's `zyxg` marker; one decimal digit each, `:` = 10).  Type **2** = INT 33h mouse (functions 0, 0Ch with mask FFh, 7, 8, 0Fh, 4), type **10** = PS/2 BIOS (INT 15h C2xx), others serial (COM1/COM2).
- `src/drivers/mouse/VMMOUSE.ASM` (`jwasm -bin`, 800 bytes):  INT 33h TSR for QEMU/VMware "vmmouse" (backdoor port 5658h, absolute pointer, polled from INT 08h).  The QEMU monitor `mouse_move` sends only relative events, which an absolute device drops;  use QMP `input-send-event` with `abs` axes (0..7FFF) and `btn`.  Checked:  the guest receives the packets and converts them to pixel positions (QMP 100,100 -> 99,99).  `-DVMDEBUG=1` writes status words to 9F00:0.
- **Open:**  with a real mouse type (`/M=02`, also with CTMOUSE instead of VMMOUSE) the source-built GDOS + XM channel layer stops at an empty blue desktop (no menu bar, no windows, pointer drawn).  With type 0 the desktop comes up normally.  Analysis so far (QEMU monitor): the AES sits in its idle loop (`chkkbd`: VDI opcodes 128/33/31 repeated, no XM escape 10..18 ever follows `v_opnwk`);  `info registers` shows IF = 0 in AES code (CS = AES, DS = SS = GDOS), and `info pic` shows `pic0 isr=01 irr=11`:  IRQ0 is in service and never got its EOI, so the AES gets no ticks and no process becomes ready.  Hypothesis: a driver/GDOS path for the mouse types leaves interrupts disabled (or the timer chain ends inside the AES tick handler).  Type 10 (`/M=0:`, PS/2 BIOS) hangs the same way, so it is not the INT 33h path.  The BIOS sends the IRQ0 EOI only after the INT 1Ch chain, so a tick handler (VDI timer vector = AES tick code) is probably stuck;  two monitor samples had CS = AES at `ob_user+0x2a` and `fm_alert+8` (map of the normal build), DS = SS = GDOS stack.  To do: log entry/exit of the AES tick handler (`-DTRACE` marks) and check what it calls when a mouse type is set.

### Mouse "hang" solved: the AES ran the switch as a program (2026-12-29)

The earlier analysis (wild jump to an empty segment) was a follow-on effect. The real cause: GDOS
passes its own command tail to the AES (`GEMVDI /M=02` gives the AES the tail `/M=02`), and the AES takes the first
word of the tail as the program to run instead of the desktop (`/M=02.APP`). The mouse worked, but there was no
desktop; the failed start ended in a stale return address.  Any switch had the same effect (`/O=0`, `/Z=1`, even
`/M=00`), with or without a mouse driver.

Fix: `tools/build-vmgdos.sh` re-enables the blanking of the switch in the command tail (the lines are commented out in
the ViewMAX source, whose shell ignores the tail).  With it `GEMVDI /M=02` shows the normal desktop, the
CPU idles in the BIOS (CS=F000, IF=1).

### Click test with the XM channel layer (2026-12-29)

Setup: `GEMVDI /M=02`, `VMMOUSE.COM`, QEMU with QMP absolute input (`qmpmouse.py`).  Clicking the DESKTOP title opens the
desk menu; Clock and Calculator both open and run at the same time (the clock shows the time and date, the calculator is
usable).  So desk accessories under the XM layer work with the mouse.  Still to test by clicking: a second GEM app,
DOS app launch (escapes 12/13), cut and paste.

More click tests (2026-12-29, same setup):
- Second GEM app: double-click on GEMAPPS opens the folder; double-click on FILTER.APP starts it (menu title
  "FILTER" at the right, its dialog is drawn).  Works.
- DOS app: double-click on COMMAND.COM opens the "OPEN APPLICATION" dialog (name, parameters).  Works.  After OK the
  screen switches to text mode (black, cursor top left) and the CPU is at CS=0000: the DOS launch path (escapes 12/13)
  crashes.  Next to debug.

DOS app launch, XMDBG log (2026-12-29): after OK in the "OPEN APPLICATION" dialog the escape log ends with
`0b` (create channel), then `10` (get channel info) and nothing more; the CPU is at CS=0000 (executing the interrupt
table).  The expected `0d` (set DOS exec variables) and `0c` (load, which runs `gd_exec` -> `INT 21h/4B00h`) never
appear, so the crash is before the exec, in or right after escape 16 (`ch_entry` case 16, or the AES code that
uses its result `ad_intout+20` = address of `gl_gdint`).  The exec parameter block (`environ`, `tail`, `fcb1`, `fcb2`
as static locals of `ch_entry`) is laid out contiguously by Open Watcom (checked with `wdis`), so that is not the
problem.  Next: log inside `ch_entry` (cases 13, 16) and read the return path of escape 16.

## DOS app launch fixed: `ADDR()` used the wrong segment (2026-12-29)

`ch_getgdints()` / `ch_setgdints()` copy the interrupt vector table to and
from `gl_gdint` with `ADDR(far gl_gdint)`.  In the compact-model GDOS the
AES helper `ADDR()` (`src/aes/LARGE.C`) built the address from the current
`DS` and ignored the segment of the far pointer, so the copies went to the
wrong segment: `gl_gdint` stayed empty, `ch_setgdints()` loaded zeros into the
IVT, and `INT 21h` in `gd_exec` jumped to 0000:0000.

Fix: for `__COMPACT__` `ADDR()` returns the far pointer itself (small AES
build unchanged).  Test: double-click `COMMAND.COM`, OK, `VER` prints
"MS-DOS Version 6.22"; the IVT now holds the real vectors (21h = 0019:4111).
`EXIT` returns to the GEM desktop (tested, also with the non-debug build).  Not yet tested: cut and paste.

## Cut and paste in a DOS app works (2026-12-30)

Hotkey: the keypad `+` key (scan code 4Eh) opens the menu COPY / PASTE /
CANCEL (plus the accessories and DESKTOP).  COPY -> SELECT AREA, arrow keys
move the cursor, `End` starts the mark, `Home` ends it, COPY MARKED AREA writes
`C:\GEMSCRAP\SCRAP.TXT` (the directory must exist).  PASTE types it into the app.

Four bugs had to be fixed:

1. `ch_setgdints()` loaded the IVT from a snapshot taken before the hooks, so
   a DOS app ran without the INT 16h/21h hooks (`set_hooks` puts them back).
2. DOS 6.x reads the keyboard with INT 16h 10h/11h; the hook only knew 00h/01h.
3. The same in `handl_kbd` (paste): 10h/11h/12h act like 00h/01h/02h now, else
   the keyboard stayed dead during the paste.
4. `dp_bufftst()` had no `return` on an empty table.  The old compiler left 0
   in AX by luck; now it returned garbage, the end of the text was not
   noticed and `dp_kbint` fed memory (read backwards) as keys.

Test notes: with `C:\GEMSCRAP` existing at boot and QMP active the QEMU run
died early (not understood); creating the directory from the DOS prompt works.

## CMake target (2026-12-30)

`cmake --build build --target gdos_vm` builds the GDOS (ViewMAX GDOS + XM
channel layer) with `tools/build-vmgdos.sh`; the result is
`build/src/gdos/vmgdos/vmgdos.exe` (identical to the script's output).  Copy it
as `GEMSYS/GEMVDI.EXE`.  `gdos_vm_debug` builds the XMDBG variant.  Neither is
part of `all` (they need the ViewMAX GDOS source in `reference/`).

## Known gaps (2026-12-31)
- **Exit to DOS:** "Unable to free memory" (INT 21h/4Ah shrink in `GEMSTART.ASM`) means an AES start happens a second time after `File > Exit to DOS` (`pro_exit` -> `shel_write(0,0,1,...)`).  Not yet checked with the channel layer;  a keyboard ^Q in the QEMU test did nothing, so the next test must use the menu (mouse through QMP) and dump the MCB chain afterwards.
- `v_contourfill` (103) and `v_get_pixel` (105) are only bound in `src/drivers/video/VDIBIND.C`;  the Caldera screen drivers have no code for them (device data entry only).  Would need new driver code for the four video modes;  few apps use them.
- The C stack of the channel layer is 2 KB now (measured use: 274 bytes).
- The AES clipboard (`scrp_read/scrp_write`) between two GEM apps is untested.
- QEMU dies at boot when `C:\GEMSCRAP` exists together with `-qmp` (workaround:  create the directory from the DOS prompt).

### Exit to DOS, trace result (2026-12-31)
Reproduced in QEMU with the menu (File > Exit to DOS by mouse through QMP):  "Unable to free memory. Execution terminated." is printed over the desktop, the desktop stays up.  AES built with `-DTRACE=1` (`cmake -DXM_CFLAGS=...;-DTRACE=1`, `-debugcon file:`) and temporary markers in `sh_write` / `sh_ldapp`:  `sh_write` is called once with doex=0, isover=1, isgem=0 (as `pro_exit` passes), then **`sh_ldapp` never gets past its `dos_exec` of the desktop**:  neither the "exec return" path nor `ldend` is reached, only AES idle ticks follow.  So the desktop's `ap_exit` -> `dos_term()` (INT 21h/4Ch in the desktop's channel) does not come back into the AES `dos_exec`;  whatever DOS resumes then prints the message (a program start with the INT 21h/4Ah shrink of `GEMSTART`/`DESKSTAR`).  Next step:  find the terminate address DOS uses for the desktop channel (PSP:0Ah) and what `pr_load`/`cpmcod` (INT EFh) set there.  The original xm-3.0beta4 GEM.EXE hangs at the same place (merge-log), so this predates our changes.

### Exit to DOS, second trace (2026-12-31)
`XMDBG` GDOS now logs every INT 21h `AX` in a ring at physical `9F300h` (128 words, write offset in the word at `9F4FEh`), and for AH=4Bh the file name (`9F500h`) and the caller `CS:IP` (`9F540h`), read with `mon:xp+/160xh+0x9f300>ring` etc.
- Before the click: the last EXEC is `C:\GEMDESK\DESKTOP.APP` (the desktop start).  After `File > Exit to DOS` (menu, mouse through QMP) many more INT 21h calls follow and the last EXEC is **`C:\GEMBOOT\GEM.EXE`**:  the AES starts itself a second time, and its `GEMSTART` prints "Unable to free memory" (the 4Ah shrink fails while the first copy is resident).  No 4Ch (terminate) is logged.
- It is **not** the command that the desktop hands to `shel_write`:  with a desktop built from `src/desktop` that clears `G.g_cmd`/`g_tail` before `pro_exit` the same `GEM.EXE` is executed (that change was dropped again).  The caller of the EXEC is the channel layer (`gd_exec`, escape 12) running the AES' `ad_scmd`, so the AES puts `GEM.EXE` (probably the default shell command `gl_shcmd` / `sh_desk`, or `sh_find` on an empty name) into `ad_scmd` after the desktop quits.
- Note:  the test image so far used the xm-3.0beta4 `GEMDESK/DESKTOP.APP` (52634 bytes), not the one built from `src/desktop` (67204 bytes);  the second was also tried with the same result.
- Next:  find where `ad_scmd` is set to `GEM.EXE` after `sh_write(0,0,1,...)` (`sh_ldapp` `ldend`/`sh_dosexec`/`GEMINIT` 559-567), and make the quit path end the AES (`sh_main` returns -> GEMSTART terminate) instead of running the default shell.

### Exit to DOS, third trace (2026-12-31)
- The AES `pr_exec` (escape 13, the only code that sets the channel layer's `cmd`) is **not** called at the exit (a `-DTRACE` marker that printed the command string never fired).  So the EXEC of `C:\GEMBOOT\GEM.EXE` is not a new `shel_write`/`pr_exec` request.  The caller `CS:IP` of the 4Bh is `0000:02B1` of the GDOS code segment, i.e. `gd_exec` in `XMCORE.ASM` (`CH.C` case 12, "first load of a DOS app");  `cmd` there is a stale far pointer from the last case 13, so the string it runs is whatever the AES has in that buffer.
- Open:  why does a case-12 load with `created == pid` and `gl_isgem[pid] == 0` happen after the desktop quit, and what is in the buffer then.  Candidates:  `pr_create`/`pr_load(SCR_MGR)` in `GEMINIT.C` after `sh_main`, and the `sh_isgem = FALSE` set by `sh_write(0,0,1)` seen by a later `pr_load`.

## Exit to DOS, fourth trace (2027-01-01)

`XMDBG` builds now also log every channel call (function, intin[0], `created`, `gl_isgem[pid]`,
current pid) into a ring at physical 0x9F700 (16 bytes per call, counter at 0x9F7FE).

Result (boot without a click, and boot with the click on File / Exit to DOS):

- Both runs show the same 12 calls at start-up: 15 (menu), 11/10/12/11/16 for the desktop (pid 2),
  then create + first load + shrink + info of pid 0, info of pid 1, load of pid 2, and a load of pid 0.
- The click adds exactly **one** call: a normal (not first-load, `created` = -1) `12` load of pid 0.
  `gd_exec` is therefore **not** run by the channel layer at exit.
- So the earlier reading "CH.C case 12 runs a stale `cmd`" was wrong. The caller 0F50:02B1 of the
  INT 21h 4B00 is the common `__DOS` stub in the GDOS segment, i.e. the AES itself (`dos_exec`
  in `sh_ldapp`, run by pid 0 = `nulmgr`) executes `C:\GEMBOOT\GEM.EXE`.
- Open: who sends `NP_RUNIT` to pid 0 after the desktop quits (`pr_run`) and why `ad_scmd` holds
  `GEM.EXE` then. Next trace: marker in `pr_run` and in `sh_ldapp` for pid 0 (AES `-DTRACE` build).

## AES clipboard (`scrp_read`/`scrp_write`), review (2027-01-01)

`src/aes/GEMSCLIB.C` is unchanged Digital Research code (only touched by the tree sort).
It works on plain files `SCRAP.CSV/TXT/GEM/IMG/DCA/USR` in the directory set by the desktop
(`scrp_write`, here `C:\GEMSCRAP`); it uses `dos_sfirst`/`dos_delete` of the AES, no channel
layer call. It therefore does not depend on the XM changes. Not tested in QEMU between two
GEM apps (needs two apps that use it, e.g. desktop + an editor); the GDOS cut/paste for
DOS apps (`dc_cut`, `do_paste`) is a separate mechanism and is tested.

## C stack high-water mark (2027-01-02)

Method: the 16 KB stack in `XMCORE.ASM` is zero-filled in the image.  QEMU `pmemsave` of the
first 640 KB after the desktop came up (`XMDBG` build, image located by its data bytes),
then the lowest non-zero byte of the stack block.  `XMDBG` now also logs SS in the channel-call ring
(`tr[3]`).

Result at the desktop (start-up + idle, no DOS app run): **214 bytes** of the 16 KB were used.
Not yet measured: first load of a DOS application, cut and paste, nested channel calls.
Until those are measured the stack stays at 16 KB (an earlier 4 KB test failed, cause not
separated from the SS = DS problem).  Next: same dump after running a DOS app and a paste; then
try 4 KB.

Second measurement (same method, image with the cut-and-paste GDOS build): after
`Options -> Enter DOS commands` (first load of a DOS channel through `pr_exec`/`gd_exec`), `VER`,
return, cut and paste: **274 bytes** used.  The stack can be cut from 16 KB to 2 KB (7x margin);
to be proven with one more QEMU run of the same sequence.

Result of the 2 KB run: the C stack in `XMCORE.ASM` is now 2 KB (`dw 1024 dup(0)`).  The same
sequence in QEMU (Enter DOS commands, `VER`, copy and paste of a line) works as with 16 KB, and
`GEMVDI.EXE` (XMDBG build) shrinks from 62 KB to 47 KB.
