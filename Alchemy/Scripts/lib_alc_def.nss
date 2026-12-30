#include "lib_nui"
#include "sql_alc"

const string ALC_WINDOW       = "ALC_WINDOW";
const string ALC_EV_SCRIPT    = "lib_alc_ev";
const string ALC_WIN_GEOM     = "alc_win_geom";

// Binds
const string ALC_BIND_TITLE        = "alc_title";
const string ALC_BIND_SLOT_LBL     = "alc_slot_lbl";    // + slot index
const string ALC_BIND_SLOT_ESS     = "alc_slot_ess";    // + slot index
const string ALC_BIND_SLOT_ANA_ENA = "alc_slot_ana";    // + slot index
const string ALC_BIND_HEAT_LBL     = "alc_heat_lbl";    // + heat 1..3
const string ALC_BIND_BREW_ENA     = "alc_brew_ena";
const string ALC_BIND_LOG          = "alc_log";
const string ALC_BIND_REC_NAME     = "alc_rec_name";
const string ALC_BIND_REC_COUNT    = "alc_rowcount_recipes";
const string ALC_BIND_DETAIL       = "alc_detail";

// Buttons
const string ALC_BTN_SLOT          = "alc_btn_slot";    // + slot index
const string ALC_BTN_ANALYZE       = "alc_btn_ana";     // + slot index
const string ALC_BTN_HEAT          = "alc_btn_heat";    // + heat 1..3
const string ALC_BTN_BREW          = "alc_btn_brew";
const string ALC_BTN_RECIPE        = "alc_btn_recipe";

// LVARs on PC
const string ALC_LVAR_SLOT         = "ALC_SLOT_";       // + slot index, object
const string ALC_LVAR_HEAT         = "ALC_HEAT";
const string ALC_LVAR_TARGET_SLOT  = "ALC_TARGET_SLOT"; // slot + 1, 0 = not targeting
const string ALC_LVAR_SEL_RECIPE   = "ALC_SEL_RECIPE";

// Tuning
const int    ALC_SLOTS             = 3;
const int    ALC_MIN_INGREDIENTS   = 2;
const int    ALC_ANALYZE_DC        = 12;
const int    ALC_BASE_DC           = 8;
const int    ALC_DC_PER_TIER       = 4;
const int    ALC_KNOWN_DC_BONUS    = 3;
const int    ALC_MASTERWORK_MARGIN = 10;
const int    ALC_STARTER_RECIPE    = 1;
const string ALC_STAT_BREWS        = "brews";
const string ALC_STAT_SUCCESS      = "success";
const string ALC_STAT_INIT         = "init";

// Layout
const float  ALC_W                 = 760.0;
const float  ALC_H                 = 480.0;
