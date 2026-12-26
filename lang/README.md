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

    cmake --build build --target lang        ->  build/lang/<code>/GEMBOOT/GEM.R<CODE>, GEMDESK/DESKTOP.R<CODE>

Choosing the language:  `SET GEMLANG=DE` (two letters, in AUTOEXEC.BAT or at the DOS prompt) before
starting GEM.  The AES itself (`rs_readit`, so every program that loads a resource, Desktop and Output included) turns `NAME.RSC` into `NAME.RDE`, i.e. loads `GEM.RDE`, `DESKTOP.RDE`, `OUTPUT.RDE` (the files
`cmake --build build --target lang` puts in `build/lang/de/GEMBOOT` and `.../GEMDESK`; copy them next to
`GEM.RSC` and `DESKTOP.RSC`);  without `GEMLANG`, or when the language file is missing, the `.RSC` files
(English) are used.  So several languages can sit side by side (`GEM.RDE`, `GEM.RFR`, ...).
A new language is a new directory with the same two tables.  OUTPUT.RSC is translated too .  Not covered yet:  GEMSETUP.MSG,
GDOS messages, texts compiled into the C code.
