#include "lib_nui"
#include "sql_ptm"

void PtmCreateTables();
void PtmOpenWindow(object oPC);
void PtmRestoreEffects(object oPC);
void PtmFeedGallery(object oPC, int nToken);
void PtmFeedDetail(object oPC, int nToken);
void PtmSwapToGallery(object oPC, int nToken);
void PtmSwapToDetail(object oPC, int nToken);
void PtmApplyTierEffects(object oPC, int nPatronId, int nTier);
void PtmStripEffects(object oPC);
string PtmRitualReadyMsg(object oPC, int nTargetTier);
void PtmPerformRitual(object oPC, int nPatronId, int nTargetTier);
void PtmForsake(object oPC);

// ----------------------------------------------------------------
// Window / group IDs
// ----------------------------------------------------------------

const string PTM_WINDOW          = "PTM_WINDOW";
const string PTM_EV_SCRIPT       = "lib_ptm_ev";
const string PTM_GRP_SWAP        = "PTM_GRP_SWAP";
const string PTM_WIN_CONFIRM     = "PTM_WIN_CONFIRM";
const string PTM_WIN_GEOM        = "ptm_win_geom";

// ----------------------------------------------------------------
// Bind names
// ----------------------------------------------------------------

// Gallery
const string PTM_BIND_ROW_NAME   = "ptm_row_name";
const string PTM_BIND_ROW_FLAVOR = "ptm_row_flavor";
const string PTM_BIND_ROW_ENC    = "ptm_row_enc";

// Detail — header
const string PTM_BIND_PATRON_LBL = "ptm_patron_lbl";
const string PTM_BIND_LORE_TXT   = "ptm_lore_txt";
const string PTM_BIND_PROHIB_TXT = "ptm_prohib_txt";

// Detail — tier circles
const string PTM_BIND_TIER1_COL  = "ptm_t1_col";
const string PTM_BIND_TIER2_COL  = "ptm_t2_col";
const string PTM_BIND_TIER3_COL  = "ptm_t3_col";
const string PTM_BIND_TIER_LBL   = "ptm_tier_lbl";

// Detail — powers
const string PTM_BIND_POW1_TXT   = "ptm_pow1_txt";
const string PTM_BIND_POW2_TXT   = "ptm_pow2_txt";
const string PTM_BIND_POW3_TXT   = "ptm_pow3_txt";

// Detail — ritual
const string PTM_BIND_RITUAL_TXT = "ptm_ritual_txt";
const string PTM_BIND_RITUAL_ENA = "ptm_ritual_ena";
const string PTM_BIND_ADVANCE_LBL= "ptm_advance_lbl";

// Confirm popup
const string PTM_BIND_CONF_MSG   = "ptm_conf_msg";

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string PTM_BTN_CLOSE       = "ptm_btn_close";
const string PTM_BTN_ROW         = "ptm_btn_row";
const string PTM_BTN_ADVANCE     = "ptm_btn_advance";
const string PTM_BTN_FORSAKE     = "ptm_btn_forsake";
const string PTM_BTN_CONF_YES    = "ptm_btn_cyes";
const string PTM_BTN_CONF_NO     = "ptm_btn_cno";

// ----------------------------------------------------------------
// LVars on PC
// ----------------------------------------------------------------

const string PTM_LVAR_CONFIRM    = "PTM_LVAR_CONFIRM";   // 1=advance 2=forsake
const string PTM_LVAR_SEL_PATRON = "PTM_LVAR_SEL_PATRON";// gallery selection

// ----------------------------------------------------------------
// Patron IDs
// ----------------------------------------------------------------

const int PTM_PATRON_NONE        = 0;
const int PTM_PATRON_SHADOW      = 1;  // Mrok Wieczny
const int PTM_PATRON_BONE        = 2;  // Kościana Matka
const int PTM_PATRON_IRON        = 3;  // Żelazny Pan
const int PTM_PATRON_MASK        = 4;  // Niewidzialna Twarz
const int PTM_PATRON_BLOOD       = 5;  // Płomień Krwi
const int PTM_PATRON_CHAOS       = 6;  // Taniec Zagłady
const int PTM_PATRON_VOID        = 7;  // Szepcząca Próżnia

const int PTM_PATRON_COUNT       = 7;

// ----------------------------------------------------------------
// Tiers
// ----------------------------------------------------------------

const int PTM_TIER_NONE          = 0;
const int PTM_TIER_INITIATE      = 1;  // Zaprzysiężony
const int PTM_TIER_MARKED        = 2;  // Naznaczony
const int PTM_TIER_DEVOTED       = 3;  // Oddany

// ----------------------------------------------------------------
// Ritual requirements
// ----------------------------------------------------------------

const int PTM_RITUAL_T1_GOLD     = 200;
const int PTM_RITUAL_T1_POTIONS  = 3;    // potions to destroy (ITEM_TYPE_HEAL)
const int PTM_RITUAL_T2_GOLD     = 1000;
const int PTM_RITUAL_T2_HOURS    = 48;   // min hours since T1
const int PTM_RITUAL_T2_XP_DRAIN = 1000;
const int PTM_RITUAL_T3_GOLD     = 5000;
const int PTM_RITUAL_T3_HOURS    = 168;  // 7 days since T2
const int PTM_RITUAL_T3_XP_DRAIN = 5000;

// HP threshold (must be below 50% for T1, 25% for T2, 10% for T3)
const float PTM_RITUAL_T1_HP_PCT = 0.5;
const float PTM_RITUAL_T2_HP_PCT = 0.25;
const float PTM_RITUAL_T3_HP_PCT = 0.10;

// ----------------------------------------------------------------
// Layout
// ----------------------------------------------------------------

const float PTM_W                = 740.0;
const float PTM_H                = 560.0;
