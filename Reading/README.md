# Reading

Books that a character can read only as well as they have learned to read. Three feats, each requiring the one before, and a feat for a foreign language:

| Feat | What the page looks like |
|---|---|
| none | the letters of every word are shuffled, numbers too |
| Reading I | the first letter of every word is in place, numbers are right |
| Reading II | only longer words are shuffled, their first and last letter are in place |
| Reading III | clean text |

A book in a language the character does not know is nothing but runes, at any reading level. With the feat **Dwarven Language** the dwarven book looks like any other book at the character's reading level.

All texts are in Polish and English through the talk table.

## What is here

| Folder | Content |
|---|---|
| [Module](Module) | `DEMO-Reading.mod`, the playable demo |
| [Hak](Hak) | `reading.hak`: pictures, icons, font, `feat.2da`, `read_lines.2da`, `nui_skin.tml` |
| [Tlk](Tlk) | `reading.tlk` in English (`en`) and Polish (`pl`), same row numbers |
| [Scripts](Scripts) | NWScript source, already compiled in the module |
| [Images](Images) | the window, the turning page and the feat icons, as packed in the hak |
| [2da](2da) | the two tables, as packed in the hak |
| [Font](Font) | the font with 24 invented runes and its licence, and `nui_skin.tml`, which defines it for the windows |
| [Texts](Texts) | every text of the demo and its books, Polish and English |
| [Tools](Tools) | `letters.py`, which shuffles a text and turns it into runes |

No other hak and no NWNX are needed.

## Install

1. `Module/DEMO-Reading.mod` to `modules`, `Hak/reading.hak` to `hak`.
2. One of `Tlk/en/reading.tlk` or `Tlk/pl/reading.tlk` to `tlk`. The row numbers are the same, so each player picks a language.

## In the demo

- **Scribe**: teaches Reading I for gold after a short test.
- **Bookshelf**: gives six books, one of them dwarven. Use a book from the inventory to read it. A new book counts once every spread has been open for 10 seconds: 2 books give Reading II, 3 more give Reading III, at most 3 books a game day. A book in an unknown language teaches nothing.
- **Levers**: next character level (the feats can be chosen at level-up), next reading feat (what a DM would grant), Dwarven Language, forget reading.

## Use it in your module

- `reading.hak` carries `feat.2da` with rows 1537 to 1540 added to the base-game file. If your module has its own `feat.2da`, copy those four rows into it. If you move them to other numbers, change `cfg_reading.nss`, `PREREQFEAT1` and `SUCCESSOR`.
- The hak also carries `nui_skin.tml` with the fonts `read_14` to `read_46`. The game uses only one such file, so if your module has its own, copy these font entries from [Font/nui_skin.tml](Font/nui_skin.tml) into it. A size is part of the entry: a script picks the font by its name, `NuiStyleFont(jElement, JsonString("read_28"))`.
- Scripts: `cfg_reading.nss` (every setting), `lib_read_learn.nss` (feats, languages, learning), `lib_read_anim.nss` (writing and page turning), `lib_reading.nss` (the windows; include this one).
- Every setting is in `Scripts/cfg_reading.nss`: feat rows, price, number of books, daily limit, reading time, text size, page turning. `READ_TEXT_ANIM` 1 writes the text out line by line (`READ_WRITE_LINE` seconds per line, a click on the page finishes it), 0 shows it at once. `READ_TEXT_TURN` 1 lets the old text leave with the turning page, 0 leaves the pages blank.
- `read_lines.2da` holds the length of each line of the demo's books, so the pen skips the empty ends. Your own books work without it: the pen then crosses every line in full.
- A book is an item with the property Unique Power Self Only and the local ints `READ_TITLE` and `READ_FIRST` (StrRef of the title and of page 1), `READ_PAGES` and, for a foreign language, `READ_LANG`. Each text takes five talk table rows in a row: no feat, I, II, III, runes.
- `READ_LANG` 1 is dwarven and needs the feat in row `READ_FEAT_LANG` (1540), 2 the feat in the next row, and so on. A new language needs no script change.
- Call `ReadingOpenItem(oPC, oBook)` from the module's OnActivateItem, as `read_activate.nss` does.
- Call `ReadingRestore(oPC)` from the module's OnClientEnter, as `read_enter.nss` does: feats given by script are stored on the character and given back after a load.
- Give books neutral names and leave their description empty: the engine shows both to everyone.
- A feat given by script is an effect. The engine does not accept it as a prerequisite when a feat is chosen at level-up. With NWNX, replace it in `ReadingGive` with `NWNX_Creature_AddFeat`.
- The clean text is in the talk table on the player's computer, so a player who opens that file can read it.

## Credits

Font: Cormorant Garamond (SIL Open Font License 1.1), renamed and extended with 24 invented signs.

## Write your own book

1. `python Tools/letters.py en "Text of the page"` prints the five versions of a text: no feat, I, II, III, runes. For Polish use `pl`. Python 3 is all it needs.
2. Put them into five consecutive rows of your talk table, in that order. The title is one such text, then every page follows as the next five rows. Keep a page to about 450 characters.
3. Give the book item the local ints from the list above.

The runes sit in the font in place of 24 letters that Polish and English do not use (such as `á`, `ç`, `é`), so a text cannot contain those. `letters.py` stops when it finds one.

## Licence

Everything here is under the MIT licence of this repository, except the font. `reading.ttf` is Cormorant Garamond with 24 added runes, under the SIL Open Font License 1.1: [Font/OFL.txt](Font/OFL.txt).
