// lib_shw_def.nss — constants, bind names, and forward declarations for Shadow Walk

#include "lib_nui"
#include "sql_shw"

// ----------------------------------------------------------------
// Forward declarations
// ----------------------------------------------------------------

void ShwOpenPanel(object oPC);
void ShwUpdatePanel(object oPC);
void ShwDoStep(object oPC);
void ShwExecuteStep(object oPC, location lTarget);
void ShwApplyCorruptionEffects(object oPC, int nCorruption);
void ShwRemoveCorruptionEffects(object oPC);
void ShwDoCleanse(object oPC);
int  ShwIsNearShrine(object oPC);
void ShwTickDecay(object oPC);

// ----------------------------------------------------------------
// Window / event script IDs
// ----------------------------------------------------------------

const string SHW_WINDOW         = "SHW_WINDOW";
const string SHW_EV_SCRIPT      = "lib_shw_ev";

// ----------------------------------------------------------------
// Bind names (prefix SHW_ to avoid collisions)
// ----------------------------------------------------------------

const string SHW_BIND_GEOM      = "shw_geom";
const string SHW_BIND_CHARGES   = "shw_charges";       // "3 / 5"
const string SHW_BIND_COR_VAL   = "shw_cor_val";       // progress bar value
const string SHW_BIND_COR_MAX   = "shw_cor_max";       // progress bar max (always 100)
const string SHW_BIND_COR_LBL   = "shw_cor_lbl";       // "Mrok: 47 / 100"
const string SHW_BIND_STATUS    = "shw_status";         // localized tier label
const string SHW_BIND_STATUS_COL= "shw_status_col";    // NuiColor per tier
const string SHW_BIND_STEP_ENA  = "shw_step_ena";      // button enabled
const string SHW_BIND_STEP_TIP  = "shw_step_tip";      // button tooltip
const string SHW_BIND_CLNS_ENA  = "shw_clns_ena";
const string SHW_BIND_CLNS_VIS  = "shw_clns_vis";      // show Cleanse row only near shrine

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string SHW_BTN_STEP       = "shw_btn_step";
const string SHW_BTN_CLEANSE    = "shw_btn_clns";
const string SHW_BTN_CLOSE      = "shw_btn_close";

// ----------------------------------------------------------------
// Local variables on PC
// ----------------------------------------------------------------

const string SHW_LVAR_TARGETING = "SHW_TARGETING";     // 1 = awaiting cursor pick
const string SHW_LVAR_CHARGES   = "SHW_CHARGES";       // runtime cache
const string SHW_LVAR_CORRUPTION= "SHW_CORRUPTION";    // runtime cache

// ----------------------------------------------------------------
// Effect identity tag for clean removal
// ----------------------------------------------------------------

const string SHW_EFFECT_TAG     = "SHW_COR";

// ----------------------------------------------------------------
// Gameplay tuning
// ----------------------------------------------------------------

const int    SHW_MAX_CHARGES    = 5;
const int    SHW_CHARGE_SEC     = 60;   // seconds per charge recharge
const int    SHW_STEP_RANGE     = 10;   // max teleport distance in metres
const int    SHW_COR_PER_STEP   = 12;   // corruption per shadow step
const int    SHW_DECAY_PER_TICK = 2;    // corruption decayed per 60s heartbeat tick

// Corruption thresholds
const int    SHW_COR_TOUCHED    = 25;   // "Dotknięty Cieniem"
const int    SHW_COR_MARKED     = 55;   // "Naznaczony Mrokiem"
const int    SHW_COR_CONSUMED   = 80;   // "Pochłonięty przez Mrok"
const int    SHW_COR_MAX        = 100;

// Cleanse at shrine
const int    SHW_CLEANSE_HP     = 20;
const int    SHW_CLEANSE_GOLD   = 150;

// Tag of the cleansing shrine placeable (must be placed in the module)
const string SHW_SHRINE_TAG     = "shw_shrine";

// ----------------------------------------------------------------
// Visual effect constants
// ----------------------------------------------------------------

const int    SHW_VFX_STEP_DEPART = VFX_FNF_SUMMON_MONSTER_3;
const int    SHW_VFX_STEP_ARRIVE = VFX_FNF_SUMMON_MONSTER_1;
const int    SHW_VFX_HAUNT       = VFX_FNF_UNDEAD_DRAGON_BREATH;
