#include "lib_nui"

const string ALC_WINDOW        = "ALC_WINDOW";
const string ALC_EV_SCRIPT     = "lib_alc_ev";
const string ALC_WIN_GEOM      = "alc_win_geom";

const string ALC_BIND_SLOT_LBL  = "alc_slot_lbl";     // + index
const string ALC_BIND_TEMP      = "alc_temp";
const string ALC_BIND_TEMP_LBL  = "alc_temp_lbl";
const string ALC_BIND_STATE_LBL = "alc_state_lbl";
const string ALC_BIND_ESS_LBL   = "alc_ess_lbl";
const string ALC_BIND_RANK_LBL  = "alc_rank_lbl";
const string ALC_BIND_BREW_ENA  = "alc_brew_ena";
const string ALC_BIND_ROW_NAME  = "alc_row_name";
const string ALC_BIND_ROW_COLOR = "alc_row_color";
const string ALC_BIND_ROW_ENC   = "alc_row_enc";
const string ALC_BIND_ROW_COUNT = "alc_row_count";
const string ALC_BIND_DETAIL    = "alc_detail";

const string ALC_BTN_SLOT       = "alc_btn_slot";     // + index
const string ALC_BTN_FEED       = "alc_btn_feed";
const string ALC_BTN_DAMP       = "alc_btn_damp";
const string ALC_BTN_BREW       = "alc_btn_brew";
const string ALC_BTN_EMPTY      = "alc_btn_empty";
const string ALC_BTN_ROW        = "alc_btn_row";
const string ALC_BTN_CLOSE      = "alc_btn_close";

const string ALC_LVAR_SLOTS     = "ALC_SLOTS";        // JsonArray of item UUIDs, "" = empty
const string ALC_LVAR_TEMP      = "ALC_TEMP";
const string ALC_LVAR_TARGET    = "ALC_TARGET_SLOT";
const string ALC_LVAR_SEL       = "ALC_SEL_RECIPE";
const string ALC_LVAR_CAULDRON  = "ALC_CAULDRON";
const string ALC_LVAR_POTION    = "ALC_POTION_ID";
const string ALC_LVAR_QUALITY   = "ALC_POTION_QUALITY";

const string ALC_TAG_POTION     = "ALC_POTION";
const string ALC_TAG_SLUDGE     = "ALC_SLUDGE";
const string ALC_REAGENT_PREFIX = "ALC_R_";

const int ALC_SLOT_COUNT   = 3;
const int ALC_TEMP_MIN     = 0;
const int ALC_TEMP_MAX     = 100;
const int ALC_TEMP_STEP    = 10;
const int ALC_TEMP_START   = 20;
const int ALC_BLAST_TEMP   = 90;

const int ALC_ESS_VITAE    = 0;
const int ALC_ESS_MORTIS   = 1;
const int ALC_ESS_IGNIS    = 2;
const int ALC_ESS_UMBRA    = 3;

const float ALC_W          = 760.0;
const float ALC_H          = 520.0;
