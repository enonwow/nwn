// lib_abs_def.nss — constants, bind names and forward declarations.

#include "lib_nui"
#include "sql_abs"

void AbsCreateWindow(object oPC);
void AbsFeedMain(object oPC, int nToken);
void AbsRefreshAllEffects(object oPC);
void AbsOnKillEnemy(object oKiller);

// ----------------------------------------------------------------
// Sin types
// ----------------------------------------------------------------
const int ABS_SIN_BLOOD         = 0;  // kills of innocents / creatures not in combat
const int ABS_SIN_GREED         = 1;  // accumulated wealth / theft
const int ABS_SIN_DARKNESS      = 2;  // necromancy / dark magic use
const int ABS_SIN_COUNT         = 3;

// ----------------------------------------------------------------
// Tier thresholds (marks required)
// ----------------------------------------------------------------
const int ABS_TIER1_MIN         = 1;
const int ABS_TIER2_MIN         = 4;
const int ABS_TIER3_MIN         = 8;

// ----------------------------------------------------------------
// Penance types
// ----------------------------------------------------------------
const int ABS_PENANCE_ALMS      = 0;  // donate gold to the confessor
const int ABS_PENANCE_SERVICE   = 1;  // kill enemies tagged "abs_enemy"
const int ABS_PENANCE_PRAYER    = 2;  // visit shrines tagged "abs_shrine"

// ----------------------------------------------------------------
// Effect tags (NWN:EE TagEffect)
// ----------------------------------------------------------------
const string ABS_FX_BLOOD       = "ABS_FX_BLOOD";
const string ABS_FX_GREED       = "ABS_FX_GREED";
const string ABS_FX_DARK        = "ABS_FX_DARK";

// ----------------------------------------------------------------
// NUI window / group IDs
// ----------------------------------------------------------------
const string ABS_WINDOW         = "ABS_WINDOW";
const string ABS_EV_SCRIPT      = "lib_abs_ev";
const string ABS_GRP_CONTENT    = "ABS_GRP";

// ----------------------------------------------------------------
// Bind names — per-sin (suffix _0 / _1 / _2)
// ----------------------------------------------------------------
const string ABS_BIND_SIN_NAME  = "abs_sname";   // + IntToString(i)
const string ABS_BIND_SIN_MARKS = "abs_smarks";
const string ABS_BIND_SIN_TIER  = "abs_stier";
const string ABS_BIND_SIN_DESC  = "abs_sdesc";
const string ABS_BIND_SIN_COLOR = "abs_scol";

// ----------------------------------------------------------------
// Bind names — summary / penance
// ----------------------------------------------------------------
const string ABS_BIND_WIN_GEOM      = "abs_geom";
const string ABS_BIND_PURITY        = "abs_purity";
const string ABS_BIND_PEN_DESC      = "abs_pen_desc";
const string ABS_BIND_ALMS_LBL      = "abs_alms_lbl";
const string ABS_BIND_CONFESS_ENA   = "abs_conf_ena";
const string ABS_BIND_ALMS_ENA      = "abs_alms_ena";
const string ABS_BIND_SERVICE_PROG  = "abs_srv_prog";
const string ABS_BIND_SERVICE_ENA   = "abs_srv_ena";

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------
const string ABS_BTN_CLOSE      = "abs_btn_x";
const string ABS_BTN_CONFESS    = "abs_btn_conf";
const string ABS_BTN_ALMS       = "abs_btn_alms";
const string ABS_BTN_SERVICE    = "abs_btn_srv";

// ----------------------------------------------------------------
// Local vars on PC
// ----------------------------------------------------------------
const string ABS_LVAR_PEN_ID    = "ABS_PEN_ID";   // active penance SQL id

// ----------------------------------------------------------------
// Layout
// ----------------------------------------------------------------
const float ABS_W               = 480.0;
const float ABS_H               = 540.0;
