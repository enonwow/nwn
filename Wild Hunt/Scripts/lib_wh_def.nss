// lib_wh_def.nss — Wild Hunt: constants, bind names, forward declarations
#include "lib_nui"
#include "sql_wh"

void WHOpenWindow(object oPC);
void WHFeedWindow(object oPC, int nToken);
void WHBeginHunt();
void WHEndHunt();
void WHTickHunt();

// --- NUI identifiers ---
const string WH_WINDOW         = "WH_WINDOW";
const string WH_EV_SCRIPT      = "lib_wh_ev";
const string WH_WIN_GEOM       = "wh_win_geom";

// Bind names — all prefixed WH_
const string WH_BIND_PHASE_LBL = "wh_phase_lbl";
const string WH_BIND_FLAVOR    = "wh_flavor";
const string WH_BIND_PHASE_CLR = "wh_phase_clr";
const string WH_BIND_SCENT_LBL = "wh_scent_lbl";
const string WH_BIND_SCENT_CLR = "wh_scent_clr";
const string WH_BIND_TIMER_LBL = "wh_timer_lbl";
const string WH_BIND_REFUGE    = "wh_refuge";
const string WH_BIND_TROPHY    = "wh_trophy";
const string WH_BIND_STATUS    = "wh_status";
const string WH_BIND_STATUS_CLR= "wh_status_clr";

// Button IDs
const string WH_BTN_CLOSE      = "wh_btn_close";

// --- Phase constants ---
const int WH_PHASE_DORMANT     = 0;
const int WH_PHASE_APPROACH    = 1;
const int WH_PHASE_ACTIVE      = 2;
const int WH_PHASE_PEAK        = 3;
const int WH_PHASE_WANING      = 4;

// Phase durations in heartbeat ticks (1 tick ~= 6 seconds)
const int WH_TICKS_APPROACH    = 20;   // ~2 min
const int WH_TICKS_ACTIVE      = 100;  // ~10 min
const int WH_TICKS_PEAK        = 30;   // ~3 min
const int WH_TICKS_WANING      = 20;   // ~2 min

// Auto-trigger interval in ticks (~1 real hour between hunts)
const int WH_AUTO_TICKS        = 600;

// --- Scent (0–100) ---
const int WH_SCENT_MAX         = 100;
const int WH_SCENT_CHASE       = 70;   // above this: "caught" risk each tick
const int WH_SCENT_WARN        = 40;   // above this: warning color

// Scent delta per heartbeat tick
const int WH_SCENT_D_IDLE      = 2;
const int WH_SCENT_D_COMBAT    = 8;
const int WH_SCENT_D_HOLY      = -12;
const int WH_SCENT_D_WATER     = -5;

// Radius within which a sanctuary object reduces scent
const float WH_SANCTUARY_RANGE = 10.0;

// Tags for objects that suppress scent
const string WH_TAG_HOLY       = "WH_HOLY";
const string WH_TAG_WATER      = "WH_WATER";

// Tag for waypoints used when displacing caught PCs
const string WH_TAG_WAYPOINT   = "WH_WAYPOINT";

// --- Campaign variable names ---
const string WH_CAMPAIGN       = "wild_hunt";
const string WH_CVAR_PHASE     = "WH_PHASE";
const string WH_CVAR_TICK      = "WH_TICK";
const string WH_CVAR_PHASE_T   = "WH_PHASE_TICK";
const string WH_CVAR_NEXT_T    = "WH_NEXT_TRIG";
const string WH_CVAR_HUNT_N    = "WH_HUNT_NUM";

// --- PC local variable names ---
const string WH_LVAR_SCENT     = "WH_SCENT";
const string WH_LVAR_MARKED    = "WH_MARKED";    // 1 if caught this hunt
const string WH_LVAR_TROPHY_C  = "WH_TROPHY_C";  // cached trophy count for display

// --- Catch penalty ---
const int WH_CATCH_HP_PCT      = 25;   // percent of max HP drained on catch
const int WH_CATCH_CURSE_STR   = -3;
const int WH_CATCH_CURSE_DEX   = -3;
// Duration: 1 in-game hour (NWN duration = real seconds * time_scale; 3600s base)
const float WH_CATCH_CURSE_DUR = 3600.0;

// --- Window dimensions ---
const float WH_W               = 430.0;
const float WH_H               = 330.0;
