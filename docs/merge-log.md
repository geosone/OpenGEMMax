# What was merged from the other trees (Open GEM Max)

Analysis reports (2026-12-26) compared our AES, Desktop and VDI/GDOS at function level with GEM/3 3.13
(`reference/gem3-caldera`), ViewMAX, FreeGEM/OpenGEM 3.2.3 and EmuTOS.  Merged so far:

## Desktop (from GEM/3 3.13)
- `DESKINF.C`: year in `fmt_date` (a 3-digit year overran the 7 byte buffer from 2000 on).
- `DESKACT.C`: rubber-band selection limited to the window's work area, Y offset fix.
- `DESKDIR.C`: `fold_wind` (an open folder cannot be deleted), `d_dofcopy` conflict logic and file handle
  closed on an empty new name, debug output removed.
- `DESKFPD.C/H`: path-too-long check (`fpd_bldspec` returns a status, `pn_open` returns NULL),
  `S_DISK` sort (drive icons by drive letter), debug counter removed.
- `DESKWIN.C`: window columns/rows without the part under the scroll bar, slider reset on sort, disk sort.
- `DESKPRO.C`: working directory of "Enter DOS commands" is the whole COMSPEC directory.
- `DESKSUPP.C`: DESKTOP.APP is not started inside itself, path-too-deep alert, slider reset, NULL `pn_open`.
- `DESKTOP.C`: ^U (to Output) and ^Q (quit) keys, menu update after keys, `can_output`, memory of
  Output/COMMAND from the installed application entry instead of a constant.
- `DESKFUN.C`: debug output removed, `do_chkall` after deleting a disk.

Open (rated in the reports):  drive/CD-ROM detection (3.2.3), Show contents viewer, copy menu item,
attribute editing, language strings via `ini_str` (needs new resource strings), 3D look (needs AES),
ViewMAX/EmuTOS ideas, AES keyboard/menu/window extras, `menu_click`, idle call (INT 2Fh/1680h), VDI
core fixes, drivers.

## AES (from John Elliott's OpenGEM AES / ViewMAX)
- `GEMDISP.C`, `GEMDOSIF.ASM`: `idle()` = INT 2Fh AX=1680h when the dispatcher has nothing to run (no more 100% CPU).
- `GEMINIT.C`, `GEMGRLIB.C`, `GEMDOS.C`: `ini_timer`, `gl_boxtick`, `dos_getticks`:  zoom boxes wait a calibrated time.
- `APPL_BVEXT` (18):  32 drive bit vectors (`gl_bvdisk`/`gl_bvhard` are 32 bit, bit 31 = A:, the old word is the upper half);
  the file selector lists drives up to Z:;  `DESKTOP.INF` `#M` lines with drive letters above P: are accepted.
- `FSEL_EXINPUT` (91) as `FSEL_INPUT` (caption ignored:  needs a resource object).
- build:  header changes now regenerate the lower-case include directories (AES and Desktop).
- `GEMFMLIB.C`: ESC in `form_do` selects the object with the `ESCCANCEL` flag (0x0200, ViewMAX resources); `GEMGRAF.C`: icons without label no longer crash (`gr_gicon`).

## AES still open (see the analysis report;  ranked)
menu keyboard navigation and ALT shortcuts, window keys (ALT-F4/F5, PgUp/PgDn; our `ctlmgr` does not receive keys, they
need to be forwarded from `chkkbd`), `form_do` arrows/default highlight, desktop image and colour categories
(`XGRF_*`), 3D look, colour icons `G_CLRICN`, `prop_*`/`GEM.CFG`, `xapp_getinfo`, `xshl_*`, `MENU_CLICK`, silent fields,
DBCS (deferred).  Needs the real rig or QEMU key tests;  each is a separate step.

## Things Apple's 1985 lawsuit made DRI remove (restored here)
Video "GEM: The Lost GUI That Almost Beat Windows" (Tech History Stories, youtube 8uDhjq_vYm8; not watched, title only).
- **Overlapping windows:** the AES never lost them (`w_cpwalk`, rect lists, compared with EmuTOS:  same);  ALT-F5 shows a full-size
  window over another and the one below is redrawn correctly.  The Desktop only *starts* with two stacked windows.
- **Trash can (Wastebasket) on the desktop:** the icon (`IG_TRASH`), the drop handling (`AT_ISTRSH` in `fun_disk`/`fun_wdst`) were still in the
  Desktop code, only the INF entry and its parsing were gone.  Restored:  `#T` line in `DESKTOP.INF` (`app_parse`, INF reader, `app_save`),
  menu items disabled for the trash (`ILL_TRSH`).  A ready INF is `src/desktop/DESKTOP.INF` (`#T000203FF   Wastebasket@ @`).
  Not yet verified on screen:  the two Desktop windows cover the whole desktop (move/size them to see the icons).

## Desktop like the Atari ST (drive and trash icons on the desktop, movable windows)
- Desktop takes over the background (`wind_set(0, WF_NEWDESK, ..., DROOT)`), so the disk and trash icons are drawn on the desktop; given back on exit.
- INF icon positions (`#M`/`#T` x y) are icon cells and are now converted to pixels at load (as the Atari `app_start`).  `src/desktop/DESKTOP.INF` puts them in the right column.
- Windows are created with MOVER and SIZER again (0x11EF);  `WM_MOVED`/`WM_SIZED` handled like the Atari `hndl_msg`.
- Verified in QEMU: icons on the desktop, window moved by dragging its title bar.
- Still open:  dragging icons on the desktop (`fun_desk2desk`), dropping files on the trash on the desktop (only tested the code path exists).
- Desktop icons can be dragged to a new (grid-snapped) spot (`move_dskicons`/`snap_icon`, Atari `move_drvicon`/`snap_icon`), selection is redrawn on the desktop (`do_wredraw(0,...)`).
  Dropping files from a window on a desktop disk icon copies them there, on the Wastebasket deletes them (`fun_drag`, written, **not yet tested by mouse**: QEMU pointer is too imprecise).
- Open from the Atari comparison (report in the session scratchpad): drag outline (live `gr_bwait`), WM_SIZED redraw after shrink, rubber band to the left/up, keyboard (arrows, PgUp/PgDn, ^A, ^N, ^W), Move (Ctrl-drag), drop document on program,
  hidden files, 32 drive letters in the Desktop, more than 2 windows, new RSC items (Search, mask, close folder) -- rsctool cannot add objects yet.
- Desktop keys ^A (select all), ^W (close window = go up one level), rubber band left/up, redraw after WM_SIZED: done, ^A/^W checked in QEMU.
- **Known bug (found, not yet fixed):** `^Q` / File > Exit to DOS in the QEMU test prints "Unable to free memory. Execution terminated." and the Desktop stays up (DOS memory-free error in the exit path, probably the MULTIAPP shell/memory handling).  Present with and without the new desktop-background code.
- The `apps-bin/GEMSYS/DESKTOP.RSC` (FreeGEM 3.2.3) is only a reference copy:  our build ships the xm-3.0beta4 RSC whose item ids match `DESKTOP.H`, so there is no id mismatch.
- Drag outline restored (`gr_drgplns` with `gr_bwait`/`gr_plns`; it was commented out in GEM/3 too -- the "copying metaphor" change).  Checked in QEMU with a desktop icon.
- Exit to DOS investigated:  with the original xm-3.0beta4 GEM.EXE the screen goes white with the busy cursor and DOS does not come back either;  with the new GEM.EXE the message "Unable to free memory" (a startup message of DESKSTAR/GEMSTART, so something is started again) appears.  Cause not found.

## AES menu keyboard (from OpenGEM AES, John Elliott)
- `GEMMNLIB.C`: `menu_keys` (collects `_X` shortcut letters and the order of enabled titles/items), `find_shortcut`, `menu_item_find`, `mn_do(ptitle, pitem, key)` with keyboard branch (arrows, Enter, ALT-letter, ESC) and `gl_mnkeys`.
  `GEMDISP.C chkkbd`: F10 and ALT-<menu letter> (and, while a menu is running, every key) go to the control manager; `GEMCTRL.C`: `hctl_rect(key)`, `ctlmgr` calls `menu_keys` and starts the menu on F10/ALT keys.
  F1 ("help menu") is not forwarded, so apps keep F1.  `gl_mnclick` (MENU_CLICK) not ported.
- Checked in QEMU:  F10 drops the first menu (Desktop), Enter selects "Desktop info...", ESC closes, mouse menus work as before.
  **Not checkable here:** the arrow keys; in this QEMU/GEMVDI setup the arrow keys move the mouse pointer (even without a menu) so they never reach the AES.  The arrow branches are the OpenGEM code unchanged.
- Underlined shortcut letters (`_` in menu text drawn underlined) are not ported;  our RSC has no `_` in the menu text yet, so the only shortcut is F10.

## AES window page keys, code size
- PgUp/PgDn/Ctrl-PgUp/Ctrl-PgDn page the top window when it has the matching slider (`win_pagekey` in `GEMCTRL.C`, forwarded by `chkkbd`, sent as `WM_ARROWED` with `WA_UPPAGE`..`WA_RTPAGE`).  Built and boots;  not visible in the QEMU test (the windows fit their content, and the arrow/page keys do not arrive there, see above).
- **GEM.EXE hit the 64K code limit of the small model** (+109 bytes).  `GEMDBG.C` (debug output, ~1.8K) is now replaced by the stub `GEMDBGS.C` unless `-DXM_AES_DEBUG=ON`.  `_TEXT` is now 0xF98F = about 1.6K free.  Every further AES merge has to fit into that, or the AES must move to the medium model / have code moved out (the A86 modules to C/JWasm may help).

## GDOS with the XM channel layer, DOS apps (2026-12-30)
- `src/gdos` = ViewMAX GDOS source plus the XM channel layer, built by `tools/build-vmgdos.sh` or the CMake targets `gdos_vm` / `gdos_vm_debug`.  Details and all test results in `docs/gdos.md`.
- **`ADDR()` in `src/aes/LARGE.C`** (compact model) returned the wrong segment, so `gd_exec` jumped to 0000:0000 and a DOS app could not be launched from GEM.  Fixed:  the far pointer is the address.  EXIT in the DOS app returns to the desktop.
- `ch_setgdints()` now calls `set_hooks()` (the IVT snapshot predates our INT 16h/21h hooks).
- `gd_int16`/`handl_kbd` also handle AH=10h/11h/12h (DOS 6.22 reads the keyboard that way).
- `dp_bufftst()` (`DOSPASTE.C`) lacked a return value, so paste fed random memory.
- Cut and paste in a DOS app works (keypad `+`, `C:\GEMSCRAP\SCRAP.TXT`).
- Open:  "Unable to free memory" on Exit to DOS (message comes from the INT 21h/4Ah shrink in `GEMSTART.ASM`, so the AES is started a second time);  QEMU dies at boot when `C:\GEMSCRAP` exists together with `-qmp`;  AES clipboard `scrp_read/scrp_write` between two GEM apps untested.
