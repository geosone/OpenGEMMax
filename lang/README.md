# Language packs (Deutsch / English)

The texts of GEM live in the resource files (`GEM.RSC` = AES: file selector, alerts;
`DESKTOP.RSC` = desktop menus and dialogs).  `tools/rsctool.py` extracts them (`dump`) and builds a
translated resource file from a table (`apply`);  one directory per language holds the tables:

    lang/en/GEM.txt  DESKTOP.txt      English (what the base resources contain; the reference for translators)
    lang/de/GEM.txt  DESKTOP.txt      Deutsch

Lines are `id<TAB>text` (`T<tree>.O<object>` menu/dialog text, `F<n>` free string / alert,
`\n` = line break); texts that are not listed stay as they are (file names, valid-character
sets, templates).  Menu titles and dialog fields have fixed widths:  keep translations about as short
as the English text.  The text is cp437 (umlauts work with the IBM fonts).

    cmake --build build --target lang        ->  build/lang/<code>/GEMBOOT/GEM.RSC, GEMDESK/DESKTOP.RSC

Switching at run time:  put `build/lang/*` as `C:\GEMLANG\<code>\...` and `lang/GEMLANG.BAT` on the path, then `GEMLANG DE` (or `GEMLANG EN`) copies that language's resource files over the installed ones;  restart GEM.  (Doing it by hand:  copy the two files over `C:\GEMBOOT\GEM.RSC` and `C:\GEMDESK\DESKTOP.RSC`.)  Choosing the language inside the AES (environment variable) needs the Desktop source built first, because `DESKTOP.RSC` is loaded by the Desktop.
A new language is a new directory with the same two tables.  Not covered yet:  OUTPUT.RSC, GEMSETUP.MSG,
GDOS messages, texts compiled into the C code.
