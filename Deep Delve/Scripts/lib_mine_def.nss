#include "nw_inc_nui"
#include "sql_mine"

void CreateMineWindow(object oPC, object oVein);
void MineRetreat(object oPC, int nToken);

const string MINE_WINDOW     = "MINE_WINDOW";
const string MINE_EV_SCRIPT  = "lib_mine_ev";

// Binds
const string MINE_BIND_TITLE     = "mine_title";
const string MINE_BIND_STAMINA   = "mine_stamina";
const string MINE_BIND_STA_LBL   = "mine_sta_lbl";
const string MINE_BIND_CAVE      = "mine_cave";
const string MINE_BIND_CAVE_LBL  = "mine_cave_lbl";
const string MINE_BIND_HAUL      = "mine_haul";
const string MINE_BIND_LOG       = "mine_log";
const string MINE_BIND_MODE_LBL  = "mine_mode_lbl";
const string MINE_BIND_CELL_TXT  = "mine_cell_txt";   // + IntToString(i)
const string MINE_BIND_CELL_ENA  = "mine_cell_ena";   // + IntToString(i)
const string MINE_BIND_CELL_COL  = "mine_cell_col";   // + IntToString(i)

// Buttons
const string MINE_BTN_CELL    = "mine_btn_cell";      // + IntToString(i)
const string MINE_BTN_MODE    = "mine_btn_mode";
const string MINE_BTN_RETREAT = "mine_btn_retreat";

// LVARs
const string MINE_LVAR_STATE  = "MINE_STATE_JSON";
const string MINE_LVAR_VEIN   = "MINE_VEIN_OBJ";

// Vein placeable variables
const string MINE_VAR_TIER    = "MINE_TIER";          // 1-3, default 1
const string MINE_VAR_NAME    = "MINE_VEIN_NAME";     // optional display name

// Resrefs of the loot blueprints and of the tool, to be provided by the module
const string MINE_TAG_PICKAXE = "mine_pickaxe";
const string MINE_RES_IRON    = "mine_ore_iron";
const string MINE_RES_SILVER  = "mine_ore_silver";
const string MINE_RES_GEM     = "mine_gem_raw";

// Grid
const int MINE_COLS      = 5;
const int MINE_CELLS     = 25;

// Cell types
const int MINE_CELL_ROCK   = 0;
const int MINE_CELL_IRON   = 1;
const int MINE_CELL_SILVER = 2;
const int MINE_CELL_GEM    = 3;
const int MINE_CELL_GAS    = 4;
const int MINE_CELL_WEAK   = 5;

// Tuning
const int MINE_BASE_STAMINA     = 14;
const int MINE_STAMINA_PER_LVL  = 2;
const int MINE_CAVE_PER_STRIKE  = 3;
const int MINE_CAVE_WEAK_HIT    = 30;
const int MINE_CAVE_GAS_HIT     = 10;
const int MINE_CAVE_SHORE_EASE  = 12;
const int MINE_VEIN_COOLDOWN    = 1800;
const int MINE_SEER_LEVEL       = 4;     // from this skill level one hazard is marked at the start

// Layout
const float MINE_W = 440.0;
const float MINE_H = 590.0;

// Cell colours
const int MINE_COL_HIDDEN  = 0;
const int MINE_COL_ROCK    = 1;
const int MINE_COL_ORE     = 2;
const int MINE_COL_DANGER  = 3;
const int MINE_COL_SHORED  = 4;

json MineColor(int nCol)
{
    switch(nCol)
    {
        case MINE_COL_ROCK:   return NuiColor(150, 150, 150);
        case MINE_COL_ORE:    return NuiColor(230, 190, 90);
        case MINE_COL_DANGER: return NuiColor(210, 60, 50);
        case MINE_COL_SHORED: return NuiColor(140, 190, 120);
    }
    return NuiColor(90, 85, 80);
}

float MineScale(object oPC, float fDim)
{
    float fScale = GetPlayerDeviceProperty(oPC, PLAYER_DEVICE_PROPERTY_GUI_SCALE) / 100.0;
    if(fScale > 1.5) fScale = 1.5;
    if(fScale < 0.5) fScale = 0.5;
    return fDim / fScale;
}

// NUI event names
const string MINE_EVENT_CLICK = "click";
const string MINE_EVENT_CLOSE = "close";
