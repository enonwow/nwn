#include "nw_inc_nui"

const string ATL_DB_CAMPAIGN   = "atl";

const string ATL_WINDOW        = "ATL_WINDOW";
const string ATL_EV_SCRIPT     = "lib_atl_ev";

// Item tags
const string ATL_TAG_INKWELL   = "atl_inkwell";
const string ATL_TAG_VIAL      = "atl_ink_vial";
const string ATL_VAR_INK       = "atl_ink";

// PC locals
const string ATL_LVAR_VIEW_AREA    = "atl_view_area";
const string ATL_LVAR_LAST_AREA    = "atl_last_area";
const string ATL_LVAR_TIER         = "atl_tier";
const string ATL_LVAR_TICKING      = "atl_ticking";
const string ATL_LVAR_TARGET_MODE  = "atl_target_mode";
const string ATL_LVAR_PEND_KIND    = "atl_pend_kind";
const string ATL_LVAR_PEND_NOTE    = "atl_pend_note";
const string ATL_LVAR_PINS         = "atl_pins_cache";
const string ATL_LVAR_AREAS        = "atl_areas_cache";
const string ATL_LVAR_DRY_WARNED   = "atl_dry_warned";

const int ATL_MODE_NONE  = 0;
const int ATL_MODE_PIN   = 1;
const int ATL_MODE_SHARE = 2;
const int ATL_MODE_VIAL  = 3;

// Tunables
const float ATL_TILE_SIZE      = 10.0;
const float ATL_TICK_SECONDS   = 6.0;
const int   ATL_REVEAL_RADIUS  = 2;
const int   ATL_INK_PER_CELL   = 1;
const int   ATL_INK_PER_PIN    = 2;
const int   ATL_INK_PER_SHARE  = 15;
const int   ATL_INK_MAX        = 250;
const int   ATL_VIAL_INK       = 60;
const int   ATL_MAX_PINS       = 14;
const int   ATL_NOTE_MAX       = 40;
const float ATL_SHARE_RANGE    = 5.0;
// Charted cells fade to "dawne wspomnienie" after this many real seconds without a revisit.
const int   ATL_STALE_SECS     = 259200;
// An area counts as fully known at this share of its tiles; most tiles are unreachable rock or wall.
const float ATL_COVERAGE_TARGET = 0.5;
const int   ATL_SHARED_AGE_SECS = 129600;

// Familiarity tiers (percent of target coverage)
const int ATL_TIER_1_PCT = 25;
const int ATL_TIER_2_PCT = 55;
const int ATL_TIER_3_PCT = 85;
const string ATL_EFFECT_TAG = "ATL_FAMILIARITY";

// Pin kinds
const int ATL_PIN_CAMP     = 0;
const int ATL_PIN_DANGER   = 1;
const int ATL_PIN_TREASURE = 2;
const int ATL_PIN_SHRINE   = 3;
const int ATL_PIN_TRAP     = 4;
const int ATL_PIN_NOTE     = 5;
const int ATL_PIN_KINDS    = 6;

// Canvas
const float ATL_CANVAS     = 440.0;
const float ATL_WIN_W      = 760.0;
const float ATL_WIN_H      = 520.0;
const float ATL_PANEL_W    = 250.0;

// Binds
const string ATL_BIND_DRAW        = "atl_draw";
const string ATL_BIND_AREA_NAME   = "atl_area_name";
const string ATL_BIND_STATS       = "atl_stats";
const string ATL_BIND_TIER        = "atl_tier_lbl";
const string ATL_BIND_INK         = "atl_ink_lbl";
const string ATL_BIND_KIND_SEL    = "atl_kind_sel";
const string ATL_BIND_NOTE        = "atl_note";
const string ATL_BIND_PIN_COUNT   = "atl_pin_count";
const string ATL_BIND_PIN_LABEL   = "atl_pin_label";
const string ATL_BIND_PIN_COLOR   = "atl_pin_color";
const string ATL_BIND_PLACE_ENA   = "atl_place_ena";
const string ATL_BIND_SHARE_ENA   = "atl_share_ena";
const string ATL_BIND_PREV_ENA    = "atl_prev_ena";
const string ATL_BIND_NEXT_ENA    = "atl_next_ena";
const string ATL_BIND_WIN_TITLE   = "atl_win_title";

// Buttons
const string ATL_BTN_PREV    = "atl_btn_prev";
const string ATL_BTN_NEXT    = "atl_btn_next";
const string ATL_BTN_PLACE   = "atl_btn_place";
const string ATL_BTN_SHARE   = "atl_btn_share";
const string ATL_BTN_VIAL    = "atl_btn_vial";
const string ATL_BTN_PIN_DEL = "atl_btn_pin_del";
const string ATL_BTN_CLOSE   = "atl_btn_close";
