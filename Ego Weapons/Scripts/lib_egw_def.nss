// lib_egw_def.nss — Ego Weapons: constants, bind names, forward declarations
#include "lib_nui"
#include "sql_egw"

// ----------------------------------------------------------------
// Window / event-script IDs
// ----------------------------------------------------------------

const string EGW_WINDOW         = "EGW_WINDOW";
const string EGW_EV_SCRIPT      = "lib_egw_ev";
const string EGW_GRP_SWAP       = "EGW_GRP_SWAP";

// ----------------------------------------------------------------
// Bind names
// ----------------------------------------------------------------

const string EGW_BIND_WIN_GEOM       = "egw_win_geom";
const string EGW_BIND_TITLE          = "egw_title";
const string EGW_BIND_POWER_LBL      = "egw_power_lbl";
const string EGW_BIND_POWER_COL      = "egw_power_col";
const string EGW_BIND_EGO_PROGRESS   = "egw_ego_prog";
const string EGW_BIND_EGO_LBL        = "egw_ego_lbl";
const string EGW_BIND_DEMAND_LBL     = "egw_demand_lbl";
const string EGW_BIND_VOICE_LBL      = "egw_voice_lbl";
const string EGW_BIND_AWAKEN_ENA     = "egw_awaken_ena";
const string EGW_BIND_AWAKEN_VIS     = "egw_awaken_vis";
const string EGW_BIND_SEVER_ENA      = "egw_sever_ena";
const string EGW_BIND_SEVER_VIS      = "egw_sever_vis";
const string EGW_BIND_SACRIFICE_ENA  = "egw_sacrifice_ena";
const string EGW_BIND_SACRIFICE_VIS  = "egw_sacrifice_vis";
const string EGW_BIND_STATUS_COL     = "egw_status_col";
const string EGW_BIND_PENALTY_LBL    = "egw_penalty_lbl";
const string EGW_BIND_PENALTY_VIS    = "egw_penalty_vis";

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string EGW_BTN_CLOSE       = "egw_btn_close";
const string EGW_BTN_AWAKEN      = "egw_btn_awaken";
const string EGW_BTN_SEVER       = "egw_btn_sever";
const string EGW_BTN_SACRIFICE   = "egw_btn_sacrifice";

// ----------------------------------------------------------------
// Local variable names on PC
// ----------------------------------------------------------------

const string EGW_LVAR_PENDING_SEVER = "EGW_PENDING_SEVER";

// ----------------------------------------------------------------
// Demand types
// ----------------------------------------------------------------

const int EGW_DEMAND_KILLS_ANY       = 1;
const int EGW_DEMAND_KILLS_UNDEAD    = 2;
const int EGW_DEMAND_KILLS_HUMANOID  = 3;
const int EGW_DEMAND_SACRIFICE_BLOOD = 4;
const int EGW_DEMAND_KILLS_OUTSIDER  = 5;

// ----------------------------------------------------------------
// Power levels
// ----------------------------------------------------------------

const int EGW_POWER_DORMANT     = 0; // unused, all awakened start at 1
const int EGW_POWER_AWAKENED    = 1; // +1 AB
const int EGW_POWER_HUNGRY      = 2; // +1 AB, +1d4 negative
const int EGW_POWER_RAVENOUS    = 3; // +2 AB, +1d6 negative
const int EGW_POWER_DOMINANT    = 4; // +2 AB, +2d6 negative, regen 1/round

// Ego thresholds for power level advance
const int EGW_EGO_THRESHOLD_2   = 30;
const int EGW_EGO_THRESHOLD_3   = 60;
const int EGW_EGO_THRESHOLD_4   = 90;
const int EGW_EGO_MAX            = 100;

// Cost to awaken or sever (pct of max HP)
const int EGW_AWAKEN_HP_PCT     = 25;
const int EGW_SEVER_HP_PCT      = 25;

// Penalty effect: saving throw penalty when demand is overdue (last_demand_met > N seconds ago, N demand_progress=0)
// Applied as EffectSavingThrowDecrease.
const int EGW_PENALTY_SAVE_MOD  = -2;

// Window dimensions
const float EGW_W               = 460.0;
const float EGW_H               = 420.0;

// ----------------------------------------------------------------
// Forward declarations
// ----------------------------------------------------------------

void EgwCreateWindow(object oPC);
void EgwFeedStatus(object oPC, int nToken);
void EgwFeedIdle(object oPC, int nToken);
void EgwApplyBonuses(object oPC, int nPowerLevel);
void EgwRemoveBonuses(object oPC);
void EgwCheckAndApplyPenalty(object oPC, json jWeapon);
void EgwRemovePenalty(object oPC);
object EgwFindBondedItem(object oPC, string sBondedUUID);
int EgwDetermineNewDemandType(int nEgo);
int EgwDetermineNewDemandTarget(int nDemandType, int nEgo);
string EgwGetDemandText(int nDemandType, int nDemandTarget, int nDemandProgress);
string EgwGetVoice(int nPowerLevel, int nDemandType);
string EgwGetPowerName(int nPowerLevel);
json EgwGetPowerColor(int nPowerLevel);
void EgwAwaken(object oPC, object oWeapon);
void EgwSeverBond(object oPC);
void EgwSacrificeBood(object oPC);
void EgwOnPCKill(object oPC, object oKilled);
void EgwGrantEgoAndCheckLevelUp(object oPC, json jWeapon, int nEgoGain);
