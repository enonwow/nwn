// lib_grob_def.nss — constants, NUI bind IDs, button IDs and forward declarations.

#include "lib_nui"
#include "sql_grob"

void GrobOpenWindow(object oPC, object oGrave);
void GrobFeedInspect(object oPC, int nToken, object oGrave);
void GrobFeedResult(object oPC, int nToken, int bSuccess,
                    int bTrapped, int bCursed, string sLootDesc, int nGold);
void GrobDoRob(object oPC, int nToken);
void GrobDoRespect(object oPC, int nToken);
void GrobDoReseal(object oPC, int nToken);
void GrobDoTakeLoot(object oPC, int nToken);

// ----------------------------------------------------------------
// Window / group identifiers
// ----------------------------------------------------------------

const string GROB_WINDOW      = "GROB_WINDOW";
const string GROB_EV_SCRIPT   = "lib_grob_ev";
const string GROB_GRP_SWAP    = "GROB_GRP_SWAP";
const string GROB_WIN_GEOM    = "grob_win_geom";

// ----------------------------------------------------------------
// Inspect-view binds
// ----------------------------------------------------------------

const string GROB_BIND_EPITAPH    = "grob_epitaph";      // text area
const string GROB_BIND_TIER_LBL   = "grob_tier_lbl";     // string
const string GROB_BIND_TIER_COLOR = "grob_tier_color";   // NuiColor
const string GROB_BIND_AGE_LBL    = "grob_age_lbl";      // string
const string GROB_BIND_RISK_VAL   = "grob_risk_val";     // float 0–1
const string GROB_BIND_RISK_LBL   = "grob_risk_lbl";     // string
const string GROB_BIND_DESECR_VAL = "grob_desecr_val";   // float 0–1
const string GROB_BIND_DESECR_LBL = "grob_desecr_lbl";   // string
const string GROB_BIND_DESECR_TTL = "grob_desecr_ttl";   // string (title)
const string GROB_BIND_ROB_ENA    = "grob_rob_ena";      // bool
const string GROB_BIND_RESP_ENA   = "grob_resp_ena";     // bool
const string GROB_BIND_ROB_LBL    = "grob_rob_lbl";      // "Zbezcześć" / "Już zbezczeszczony"

// ----------------------------------------------------------------
// Result-view binds
// ----------------------------------------------------------------

const string GROB_BIND_OUT_LBL    = "grob_out_lbl";      // outcome title
const string GROB_BIND_OUT_COLOR  = "grob_out_color";    // NuiColor
const string GROB_BIND_OUT_TXT    = "grob_out_txt";      // description text
const string GROB_BIND_GOLD_LBL   = "grob_gold_lbl";     // "Znaleziono: X złota"
const string GROB_BIND_TAKE_ENA   = "grob_take_ena";     // bool
const string GROB_BIND_RESEAL_ENA = "grob_reseal_ena";   // bool

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string GROB_BTN_CLOSE   = "grob_btn_close";
const string GROB_BTN_ROB     = "grob_btn_rob";
const string GROB_BTN_RESPECT = "grob_btn_respect";
const string GROB_BTN_TAKE    = "grob_btn_take";
const string GROB_BTN_RESEAL  = "grob_btn_reseal";
const string GROB_BTN_BACK    = "grob_btn_back";

// ----------------------------------------------------------------
// Local variables stored on PC while window is open
// ----------------------------------------------------------------

const string GROB_LVAR_GRAVE_UUID = "GROB_GRAVE_UUID";
const string GROB_LVAR_GRAVE_TIER = "GROB_GRAVE_TIER";
const string GROB_LVAR_LOOT_DESC  = "GROB_LOOT_DESC";    // string
const string GROB_LVAR_LOOT_GOLD  = "GROB_LOOT_GOLD";    // int
const string GROB_LVAR_EPITAPH    = "GROB_EPITAPH";      // string (cached for reseal)

// ----------------------------------------------------------------
// Gameplay tuning
// ----------------------------------------------------------------

// Tag of the consumable tool item required to rob graves.
// Set the tag on your placeable item in the toolset.
// If GROB_TOOLS_REQUIRED = FALSE, any PC can rob without it.
const int    GROB_TOOLS_REQUIRED   = TRUE;
const string GROB_TOOLS_TAG        = "gr_tools";

// Desecration thresholds (PC-level).
const int    GROB_DESECR_WARN     = 10;   // church takes notice
const int    GROB_DESECR_PROFANER = 30;   // "Profaner" title + stat debuff
const int    GROB_DESECR_DEFILER  = 60;   // "Kaliciel Grobów" + stronger debuff
const int    GROB_DESECR_MAX      = 100;  // "Bezczeszciel Umarłych" + harsh penalty

// Penance can be performed once per 24 real hours.
const int    GROB_PENANCE_COOLDOWN = 86400;

// Gold cost to pay respects (can be 0 for free).
const int    GROB_RESPECT_GOLD     = 10;

// Desecration change per action.
const int    GROB_DESECR_PER_ROB     = 10;  // gained per robbery
const int    GROB_DESECR_PER_RESEAL  = 2;   // reduced by resealing
const int    GROB_DESECR_PER_RESPECT = 1;   // reduced by paying respects

// Window dimensions (pre-scale).
const float  GROB_W  = 620.0;
const float  GROB_H  = 500.0;
