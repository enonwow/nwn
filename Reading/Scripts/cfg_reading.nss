// cfg_reading.nss - every setting of the reading system. Change values here, then recompile the module.

// ===== Feats (rows of feat.2da) =====
const int READ_FEAT_1 = 1537;            // Reading I. Must match feat.2da.
const int READ_FEAT_2 = 1538;            // Reading II, requires Reading I.
const int READ_FEAT_3 = 1539;            // Reading III, requires Reading II.
const int READ_FEAT_LANG = 1540;         // Dwarven Language. A book with the item variable READ_LANG = n needs the feat READ_FEAT_LANG + n - 1.

// ===== Scribe =====
const int READ_PRICE = 50;               // Gold for Reading I, taken after the test is passed. 0 = free.

// ===== Learning from books =====
const int READ_BOOKS_2 = 2;              // New books read at Reading I that give Reading II. Demo 2; a server could use 5.
const int READ_BOOKS_3 = 3;              // New books read at Reading II that give Reading III. Demo 3; a server could use 10.
const int READ_PER_DAY = 3;              // Books that count in one game day. Range 1 and up.
const float READ_SECONDS = 10.0;         // Seconds a spread must stay open to count as read. Range 1.0 and up.

// ===== Window =====
const int READ_FONT_MIN = 14;            // Smallest and largest text size; the window scales with it to fit the screen.
const int READ_FONT_MAX = 34;            // Even numbers only: nui_skin.tml has the fonts read_14, read_16 ... read_46.
const int READ_TITLE_ADD = 10;           // The title is this much larger than the text. Even number, up to 12.
const float READ_TURN_TICK = 0.04;       // Seconds per frame of the turning page. Range 0.03 to 0.1.
const int READ_TURN_FRAMES = 14;         // Pictures read_turn_1, 2 ... in the HAK (tools/leaf.py FRAMES). 0 = no animation. Even number.
const int READ_TEXT_TURN = 1;            // 1 = the old text leaves with the turning page. 0 = the pages are blank while a page turns.
const int READ_TEXT_ANIM = 1;            // 1 = the text of a newly opened spread appears as if someone were writing it. 0 = at once.
const float READ_WRITE_LINE = 0.6;       // Seconds the pen needs for one full line. Range 0.1 to 3.0. A click on the page finishes the text.

// ===== Texts (StrRefs of reading.tlk; the build stops when one does not match source/texts.csv) =====
const int TXT_CLOSE = 16777223;          // Tooltips of the window buttons.
const int TXT_HELP = 16777224;
const int TXT_PREV = 16777225;
const int TXT_NEXT = 16777226;
const int TXT_HELP_TITLE = 16777227;     // The "?" window.
const int TXT_HELP_TEXT = 16777228;
const int TXT_EMPTY = 16777229;          // Messages to the reader.
const int TXT_COUNTED = 16777230;
const int TXT_TIRED = 16777231;
const int TXT_LEARNED_1 = 16777232;
const int TXT_LEARNED_2 = 16777233;
const int TXT_LEARNED_3 = 16777234;
const int TXT_KNOWS_ALL = 16777235;
const int TXT_SHELF_FULL = 16777236;
const int TXT_LEARNED_LANG = 16777261;
const int TXT_RESET = 16777237;
const int TXT_RUNE_NO = 16777263;               // Number of page 1 in runes, then page 2 ...
const int TXT_TEST = 16777376;           // The scribe's test card.

// ===== Internal: names and measures tied to the pictures and the TLK. Not settings, leave them. =====
const int READ_ROWS = 5;                 // TLK rows per text: no feat, Reading I, II, III, runes (tools/letters.py VERSIONS)
const int READ_RUNES = 4;                // the row with the runes
const string READ_WINDOW = "read_window";
const string READ_HELP = "read_help";
const string READ_EVENTS = "read_ev";
const string READ_ID_CLOSE = "read_close";
const string READ_ID_HELP = "read_info";
const string READ_ID_PREV = "read_prev";
const string READ_ID_NEXT = "read_next";
const string READ_ID_BODY = "read_body";
const string READ_LVAR_TURN = "READ_TURN";     // 1 while a page is turning
const string READ_LVAR_SEEN = "READ_SEEN";     // bit per spread that stayed open long enough
const string READ_LVAR_RUN = "READ_RUN";       // number of the writing in progress; a change stops it
const string READ_LVAR_WRITTEN = "READ_WRITTEN"; // bit per spread already written out in this window
const string READ_EFFECT = "READING_FEAT";     // tag of the effects that carry feats given by script

// Layout at text size 28; everything is multiplied by (text size / 28).
const float READ_BOOK_W = 1330.0;              // read_book.png
const float READ_BOOK_H = 760.0;
const float READ_PAGE_X = 157.0;               // left edge of the left text column on the book
const float READ_PAGE_X2 = 714.0;              // left edge of the right text column
const float READ_PAGE_Y = 65.0;
const float READ_BOOK_UP = 12.0;                // the picture is clear above the book and beside its corners,
const float READ_BOOK_SIDE = 28.0;             // so it moves up, and "?" and X move left, to meet the corner
const float READ_PAGE_W = 460.0;
const float READ_TEXT_H = 519.0;               // text height, title included
const float READ_TITLE_H = 62.0;
const float READ_ICON = 34.0;                  // "?" and X, screen pixels at any UI scale
// The leaf that turns: read_turn_1.png ... in the book's size, starting this much above it (tools/leaf.py UP).
const float READ_TURN_UP = 34.0;
const float READ_PAPER_H = 527.0;              // text column with its margin, above the page number
const float READ_WRITE_TICK = 0.04;
