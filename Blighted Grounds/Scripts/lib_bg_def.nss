#include "sql_bg"

void BG_OpenAtlas(object oPC);
void BG_FeedAtlas(object oPC, int nToken);
void BG_DesecrateSite(object oArea, int nAmount, string sDesc);
void BG_StartHeartbeat(object oPC);
void BG_StopHeartbeat(object oPC);

// ----------------------------------------------------------------
// Window / event identifiers
// ----------------------------------------------------------------

const string BG_WINDOW_ATLAS     = "BG_ATLAS";
const string BG_EV_SCRIPT        = "lib_bg_ev";
const string BG_WIN_GEOM         = "bg_win_geom";

const string BG_WIN_RITUAL       = "BG_RITUAL";
const string BG_RITUAL_GEOM      = "bg_ritual_geom";

// ----------------------------------------------------------------
// Atlas binds
// ----------------------------------------------------------------

const string BG_BIND_SITE_NAME   = "bg_site_name";
const string BG_BIND_SITE_TIER   = "bg_site_tier";
const string BG_BIND_SITE_LEVEL  = "bg_site_level";
const string BG_BIND_SITE_COLOR  = "bg_site_color";
const string BG_BIND_SITE_ENC    = "bg_site_enc";
const string BG_BIND_INFO_TXT    = "bg_info_txt";
const string BG_BIND_PURIFY_ENA  = "bg_purify_ena";
const string BG_BIND_PURIFY_LBL  = "bg_purify_lbl";
const string BG_BIND_STATUS_LBL  = "bg_status_lbl";

// ----------------------------------------------------------------
// Ritual binds
// ----------------------------------------------------------------

const string BG_BIND_RIT_PROG    = "bg_rit_prog";
const string BG_BIND_RIT_LBL    = "bg_rit_lbl";
const string BG_BIND_RIT_PARTI   = "bg_rit_parti";

// ----------------------------------------------------------------
// Buttons
// ----------------------------------------------------------------

const string BG_BTN_ROW          = "bg_btn_row";
const string BG_BTN_PURIFY       = "bg_btn_purify";
const string BG_BTN_CLOSE        = "bg_btn_close";
const string BG_BTN_RITUAL_STOP  = "bg_btn_ritcancel";

// ----------------------------------------------------------------
// Local variables on PC
// ----------------------------------------------------------------

const string BG_LVAR_SEL_TAG     = "BG_SEL_TAG";
const string BG_LVAR_HB_ACTIVE   = "BG_HB_ACTIVE";
const string BG_LVAR_HB_GEN      = "BG_HB_GEN";
const string BG_LVAR_IN_RITUAL   = "BG_IN_RITUAL";
const string BG_LVAR_RITUAL_TAG  = "BG_RITUAL_TAG";
const string BG_LVAR_RITUAL_GEN  = "BG_RITUAL_GEN";

// ----------------------------------------------------------------
// Desecration tiers (0-100 scale)
// ----------------------------------------------------------------

const int BG_TIER1_MIN  = 20;
const int BG_TIER2_MIN  = 40;
const int BG_TIER3_MIN  = 60;
const int BG_TIER4_MIN  = 80;
const int BG_TIER5_MIN  = 100;

// ----------------------------------------------------------------
// Ritual parameters
// ----------------------------------------------------------------

const float BG_HB_INTERVAL      = 6.0;   // seconds between effect ticks
const int   BG_RITUAL_TICKS     = 6;     // 6 x 10s = 60s ritual
const float BG_RITUAL_TICK_T    = 10.0;  // seconds per ritual tick
const int   BG_PURIFY_PER_TICK  = 12;    // desecration removed per tick per participant (capped at 30)
const int   BG_PURIFY_MAX_TICK  = 30;    // cap per tick

// ----------------------------------------------------------------
// Window dimensions
// ----------------------------------------------------------------

const float BG_W = 720.0;
const float BG_H = 520.0;
