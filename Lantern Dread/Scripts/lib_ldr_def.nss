const string LDR_CAMPAIGN = "lantern_dread";

const int LDR_DREAD_MAX = 1000;
const int LDR_STAGE_COUNT = 5;
const int LDR_STAGE_CALM = 0;
const int LDR_STAGE_UNEASY = 1;
const int LDR_STAGE_FEARFUL = 2;
const int LDR_STAGE_TERROR = 3;
const int LDR_STAGE_PANIC = 4;

const int LDR_THRESH_UNEASY = 200;
const int LDR_THRESH_FEARFUL = 400;
const int LDR_THRESH_TERROR = 600;
const int LDR_THRESH_PANIC = 800;
const int LDR_BREAKDOWN_RESET = 650;

// Dread change per heartbeat (6s); darkness 0 = lit, 1 = dusk/dim, 2 = pitch black
const int LDR_DELTA_LIT_AREA = -2;
const int LDR_DELTA_DIM_NO_FLAME = 3;
const int LDR_DELTA_DIM_FLAME = -1;
const int LDR_DELTA_PITCH_NO_FLAME = 8;
const int LDR_DELTA_PITCH_FLAME = 2;
const int LDR_DELTA_PITCH_FLICKER = 5;
const int LDR_DELTA_BRAZIER = -6;
const int LDR_DELTA_REST = -10;
const int LDR_DELTA_ENEMY_NEAR = 2;
const float LDR_BRAZIER_RANGE = 8.0;
const float LDR_ENEMY_RANGE = 10.0;
const int LDR_OFFLINE_RELIEF_CAP = 400;
const int LDR_PERSIST_EVERY = 10;

const int LDR_LIGHT_NONE = 0;
const int LDR_LIGHT_TORCH = 1;
const int LDR_LIGHT_LAMP = 2;
const int LDR_LIGHT_LANTERN = 3;

const string LDR_TAG_TORCH = "ldr_torch";
const string LDR_TAG_LAMP = "ldr_lamp";
const string LDR_TAG_LANTERN = "ldr_lantern";
const string LDR_TAG_OIL = "ldr_oil";
const string LDR_TAG_BRAZIER = "ldr_brazier";

// Fuel unit = one heartbeat (6s of burning)
const int LDR_FUEL_TORCH = 300;
const int LDR_FUEL_LAMP = 600;
const int LDR_FUEL_LANTERN = 1200;
const int LDR_FUEL_OIL_FLASK = 300;
const int LDR_FUEL_LOW_PCT = 15;

const string LDR_LVAR_FUEL = "ldr_fuel";
const string LDR_LVAR_FUEL_INIT = "ldr_fuel_init";
const string LDR_LVAR_LIT_ITEM = "ldr_lit_item";
const string LDR_LVAR_SEL_ITEM = "ldr_sel_item";
const string LDR_LVAR_DREAD = "ldr_dread";
const string LDR_LVAR_STAGE = "ldr_stage";
const string LDR_LVAR_TICK = "ldr_tick";
const string LDR_LVAR_FLAME_ON = "ldr_flame_on";
const string LDR_LVAR_LOW_WARNED = "ldr_low_warned";
const string LDR_LVAR_ROW_ITEMS = "ldr_row_items";
const string LDR_LVAR_DARK = "ldr_dark";
const string LDR_LVAR_DARK_SET = "ldr_dark_set";
const string LDR_LVAR_DARK_LOADED = "ldr_dark_loaded";

const string LDR_FX_FLAME_TAG = "ldr_flame_fx";
const string LDR_FX_DREAD_TAG = "ldr_dread_fx";

const int LDR_JOURNAL_MAX = 20;
const int LDR_JOURNAL_NOTE = 0;
const int LDR_JOURNAL_FLAME = 1;
const int LDR_JOURNAL_DREAD = 2;

const string LDR_WINDOW = "LDR_WINDOW";
const string LDR_EV_SCRIPT = "lib_ldr_ev";
const string LDR_WIN_GEOM = "ldr_win_geom";

const string LDR_BIND_DREAD_PCT = "ldr_dread_pct";
const string LDR_BIND_DREAD_LBL = "ldr_dread_lbl";
const string LDR_BIND_STAGE_LBL = "ldr_stage_lbl";
const string LDR_BIND_STAGE_COLOR = "ldr_stage_color";
const string LDR_BIND_FLAME_LBL = "ldr_flame_lbl";
const string LDR_BIND_FUEL_PCT = "ldr_fuel_pct";
const string LDR_BIND_FUEL_LBL = "ldr_fuel_lbl";
const string LDR_BIND_LIGHT_LBL = "ldr_light_lbl";
const string LDR_BIND_LIGHT_ENA = "ldr_light_ena";
const string LDR_BIND_REFUEL_ENA = "ldr_refuel_ena";
const string LDR_BIND_ROW_COUNT = "ldr_rowcount_items";
const string LDR_BIND_ROW_NAME = "ldr_row_name";
const string LDR_BIND_ROW_FUEL = "ldr_row_fuel";
const string LDR_BIND_ROW_ENC = "ldr_row_enc";
const string LDR_BIND_LOG_COUNT = "ldr_rowcount_log";
const string LDR_BIND_LOG_LINE = "ldr_log_line";
const string LDR_BIND_LOG_COLOR = "ldr_log_color";

const string LDR_BTN_CLOSE = "ldr_btn_close";
const string LDR_BTN_ROW = "ldr_btn_row";
const string LDR_BTN_LIGHT = "ldr_btn_light";
const string LDR_BTN_REFUEL = "ldr_btn_refuel";
