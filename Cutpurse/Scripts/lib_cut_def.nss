// Bractwo Szarych Palcow - pickpocketing minigame, guild ranks, heat, fence.
// Hooks: OnModuleLoad -> sys_on_load, OnClientEnter -> sys_on_enter,
//        OnPlayerTarget -> sys_on_target.
// Placeables: guild board OnUsed -> test_cut, fence OnUsed -> test_cut_fence.

const string CUT_WINDOW      = "CUT_WIN";
const string CUT_EV_SCRIPT   = "lib_cut_ev";

// Window geometry
const float CUT_W = 520.0;
const float CUT_H = 470.0;

// Binds
const string CUT_BIND_TITLE     = "cut_title";
const string CUT_BIND_RANK_LBL  = "cut_rank_lbl";
const string CUT_BIND_HEAT_LBL  = "cut_heat_lbl";
const string CUT_BIND_HEAT_PROG = "cut_heat_prog";
const string CUT_BIND_HEAT_COL  = "cut_heat_col";
const string CUT_BIND_TARGET    = "cut_target";
const string CUT_BIND_STAGE     = "cut_stage";
const string CUT_BIND_ZONE_RECT = "cut_zone_rect";
const string CUT_BIND_CURSOR_RECT = "cut_cursor_rect";
const string CUT_BIND_SUSP_LBL  = "cut_susp_lbl";
const string CUT_BIND_SUSP_PROG = "cut_susp_prog";
const string CUT_BIND_LOG       = "cut_log";
const string CUT_BIND_PICK_ENA  = "cut_pick_ena";
const string CUT_BIND_STRIKE_ENA= "cut_strike_ena";
const string CUT_BIND_WALK_ENA  = "cut_walk_ena";
const string CUT_BIND_FENCE_VIS = "cut_fence_vis";
const string CUT_BIND_STREET_VIS= "cut_street_vis";
const string CUT_BIND_FENCE_LBL = "cut_fence_lbl";
const string CUT_BIND_SELL_ENA  = "cut_sell_ena";
const string CUT_BIND_STATS_LBL = "cut_stats_lbl";
const string CUT_BIND_TRACK_VIS = "cut_track_vis";

// Button ids
const string CUT_BTN_CLOSE  = "cut_btn_close";
const string CUT_BTN_PICK   = "cut_btn_pick";
const string CUT_BTN_STRIKE = "cut_btn_strike";
const string CUT_BTN_WALK   = "cut_btn_walk";
const string CUT_BTN_SELL   = "cut_btn_sell";

// Session-only LVARs on the PC
const string CUT_LVAR_TARGET   = "CUT_TARGET";
const string CUT_LVAR_SESSION  = "CUT_SESSION";
const string CUT_LVAR_STAGE    = "CUT_STAGE";
const string CUT_LVAR_POS      = "CUT_POS";
const string CUT_LVAR_DIR      = "CUT_DIR";
const string CUT_LVAR_ZONE     = "CUT_ZONE";
const string CUT_LVAR_ZONE_W   = "CUT_ZONE_W";
const string CUT_LVAR_SUSP     = "CUT_SUSP";
const string CUT_LVAR_LOG      = "CUT_LOG";
const string CUT_LVAR_FENCE    = "CUT_FENCE_MODE";
const string CUT_LVAR_SPEED    = "CUT_SPEED";

// Loot item identity
const string CUT_LOOT_TAG_PREFIX = "CUT_LOOT_";
const string CUT_LOOT_BLUEPRINT  = "nw_it_msmlmisc01";
const string CUT_LVAR_VALUE      = "CUT_LOOT_VALUE";

// Guards react to a caught thief when this local int is set on them
const string CUT_LVAR_IS_GUARD = "CUT_IS_GUARD";

// Tunables
const int   CUT_TRACK_LEN       = 30;
const int   CUT_STAGE_COUNT     = 3;
const float CUT_TICK_S          = 0.2;
const int   CUT_SUSP_PER_MISS   = 40;
const int   CUT_SUSP_MAX        = 100;
const int   CUT_HEAT_MAX        = 100;
const int   CUT_HEAT_DECAY_S    = 30;
const int   CUT_HEAT_CAUGHT     = 30;
const int   CUT_HEAT_MISS       = 6;
const int   CUT_HEAT_LIFT       = 4;
const int   CUT_HEAT_FENCE_MAX  = 70;
const int   CUT_ALARM_MAX       = 100;
const int   CUT_ALARM_DECAY_S   = 20;
const int   CUT_ALARM_CAUGHT    = 25;
const int   CUT_ALARM_LOCKDOWN  = 60;
const int   CUT_VICTIM_COOLDOWN_S = 1200;
const float CUT_MAX_RANGE       = 3.5;
const float CUT_GUARD_RADIUS    = 25.0;
const float CUT_GUARD_HUNT_S    = 90.0;
const int   CUT_FENCE_TITHE_PCT = 15;
const int   CUT_LOOT_CHANCE_PCT = 35;

// Guild ranks (lifts needed -> rank)
const int CUT_RANK_COUNT = 4;
const float CUT_TRACK_PX = 440.0;
const float CUT_TRACK_PH = 34.0;
