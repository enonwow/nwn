#include "lib_nui"
#include "sql_alc"

void AlcFeedAll(object oPC, int nToken);
void AlcRefreshCauldron(object oPC, int nToken);

const string ALC_WINDOW        = "ALC_WINDOW";
const string ALC_EV_SCRIPT     = "lib_alc_ev";
const string ALC_WIN_GEOM      = "alc_win_geom";

// Pouch list
const string ALC_BIND_P_TEXT   = "alc_p_text";
const string ALC_BIND_P_CNT    = "alc_p_cnt";

// Cauldron
const string ALC_BIND_SLOT     = "alc_slot_";        // + slot index
const string ALC_BIND_SUMS     = "alc_sums";
const string ALC_BIND_HINT     = "alc_hint";
const string ALC_BIND_PROGRESS = "alc_progress";
const string ALC_BIND_STATUS   = "alc_status";
const string ALC_BIND_BREW_ENA = "alc_brew_ena";
const string ALC_BIND_EDIT_ENA = "alc_edit_ena";

// Flasks and recipes
const string ALC_BIND_F_TEXT   = "alc_f_text";
const string ALC_BIND_F_CNT    = "alc_f_cnt";
const string ALC_BIND_R_TEXT   = "alc_r_text";
const string ALC_BIND_R_COLOR  = "alc_r_color";
const string ALC_BIND_R_CNT    = "alc_r_cnt";

// Header
const string ALC_BIND_LEVEL    = "alc_level";
const string ALC_BIND_TOX_BAR  = "alc_tox_bar";
const string ALC_BIND_TOX_LBL  = "alc_tox_lbl";
const string ALC_BIND_TOX_COL  = "alc_tox_col";

// Buttons
const string ALC_BTN_ADD       = "alc_btn_add";
const string ALC_BTN_SLOT      = "alc_btn_slot_";    // + slot index
const string ALC_BTN_CLEAR     = "alc_btn_clear";
const string ALC_BTN_BREW      = "alc_btn_brew";
const string ALC_BTN_DRINK     = "alc_btn_drink";

// LVARs on PC
const string ALC_LVAR_SLOTS    = "ALC_SLOTS_JSON";   // [reagent_id, ...]
const string ALC_LVAR_POUCH    = "ALC_POUCH_JSON";   // cached pouch rows, indexed like the list
const string ALC_LVAR_FLASKS   = "ALC_FLASKS_JSON";  // cached flask rows, indexed like the list
const string ALC_LVAR_SESSION  = "ALC_BREW_SESSION"; // 0 = idle; otherwise id of the running brew
const string ALC_LVAR_COUNTER  = "ALC_BREW_COUNTER";
const string ALC_LVAR_TICKING  = "ALC_TOX_TICKING";

// Stat keys (alc_stats)
const string ALC_STAT_XP       = "xp";
const string ALC_STAT_TOX      = "tox";

// Tuning
const int    ALC_MAX_SLOTS     = 3;
const int    ALC_MIN_SLOTS     = 2;
const int    ALC_MAX_DIST      = 1;     // max L1 distance between essence sums and a recipe to still brew it
const int    ALC_BREW_SECONDS  = 10;
const int    ALC_FORAGE_CD     = 300;   // real seconds between foraging at the same spot
const int    ALC_MAX_LEVEL     = 5;
const int    ALC_TOX_MAX       = 120;
const int    ALC_TOX_TIER1     = 40;
const int    ALC_TOX_TIER2     = 70;
const int    ALC_TOX_TIER3     = 100;
const float  ALC_TOX_TICK      = 30.0;  // real seconds; each tick drains 1 point of toxicity
const string ALC_TAG_TOX       = "ALC_TOX_DEBUFF";

// Layout
const float  ALC_W             = 800.0;
const float  ALC_H             = 540.0;

int AlcXpForLevel(int nLevel)
{
    switch(nLevel)
    {
        case 2: return 50;
        case 3: return 150;
        case 4: return 350;
        case 5: return 700;
    }
    return 0;
}

int AlcGetLevel(object oPC)
{
    int nXp = AlcGetStat(oPC, ALC_STAT_XP);
    int nLvl = 1;
    while(nLvl < ALC_MAX_LEVEL && nXp >= AlcXpForLevel(nLvl + 1))
        nLvl++;
    return nLvl;
}

string AlcQualityName(int nQuality)
{
    switch(nQuality)
    {
        case 1: return "Metny";
        case 2: return "Czysty";
        case 3: return "Doskonaly";
    }
    return "?";
}

string AlcEssenceText(int nV, int nI, int nM, int nU)
{
    return "Vita " + IntToString(nV) + "  Ignis " + IntToString(nI) + "  Mors " + IntToString(nM) + "  Umbra " + IntToString(nU);
}
