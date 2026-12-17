#include "lib_nui"
#include "sql_hunt"

void HuntOpenWindow(object oPC);
void HuntFeedTab(object oPC, int nToken, int nTab);
void HuntFeedTrackTab(object oPC, int nToken);
void HuntFeedTrapsTab(object oPC, int nToken);
void HuntFeedSpoilsTab(object oPC, int nToken);
void HuntFeedHarvestView(object oPC, int nToken, int nAnimalType);
void HuntBeginHarvest(object oPC, int nToken, int nAnimalType);

// ----------------------------------------------------------------
// Window / group IDs
// ----------------------------------------------------------------

const string HUNT_WINDOW     = "HUNT_WINDOW";
const string HUNT_EV_SCRIPT  = "lib_hunt_ev";
const string HUNT_GRP_SWAP   = "HUNT_GRP_SWAP";
const string HUNT_WIN_GEOM   = "hunt_win_geom";

// ----------------------------------------------------------------
// Tabs
// ----------------------------------------------------------------

const int    HUNT_TAB_TRACK  = 0;
const int    HUNT_TAB_TRAPS  = 1;
const int    HUNT_TAB_SPOILS = 2;
const int    HUNT_TAB_COUNT  = 3;

// ----------------------------------------------------------------
// Bind names
// ----------------------------------------------------------------

const string HUNT_BIND_TAB_ENC       = "hunt_tab_enc";     // array, length 3
const string HUNT_BIND_TAB_LBL       = "hunt_tab_lbl";     // array, length 3

// Track tab
const string HUNT_BIND_AREA_LBL      = "hunt_area_lbl";
const string HUNT_BIND_TRACK_MSG     = "hunt_track_msg";
const string HUNT_BIND_TRACK_BTN_ENA = "hunt_track_btn_ena";
const string HUNT_BIND_PREY_VIS      = "hunt_prey_vis";
const string HUNT_BIND_PREY_LBL      = "hunt_prey_lbl";
const string HUNT_BIND_PREY_DESC     = "hunt_prey_desc";
const string HUNT_BIND_ACTION_VIS    = "hunt_action_vis";
const string HUNT_BIND_TRAP_SEL      = "hunt_trap_sel";    // watch — selected trap type (int)
const string HUNT_BIND_BAIT_SEL      = "hunt_bait_sel";    // watch — selected bait type (int)
const string HUNT_BIND_TRAP_LBL      = "hunt_trap_lbl";    // display: trap type name
const string HUNT_BIND_BAIT_LBL      = "hunt_bait_lbl";    // display: bait type name
const string HUNT_BIND_CONFIRM_ENA   = "hunt_confirm_ena";

// Traps tab
const string HUNT_BIND_TRAP_ROW_AREA = "hunt_trow_area";
const string HUNT_BIND_TRAP_ROW_TYPE = "hunt_trow_type";
const string HUNT_BIND_TRAP_ROW_AGE  = "hunt_trow_age";
const string HUNT_BIND_TRAP_ROW_ENC  = "hunt_trow_enc";
const string HUNT_BIND_TRAP_CNT      = "hunt_trap_cnt";

// Spoils tab
const string HUNT_BIND_LOG_ANIMAL    = "hunt_log_animal";
const string HUNT_BIND_LOG_AREA      = "hunt_log_area";
const string HUNT_BIND_LOG_COMP      = "hunt_log_comp";
const string HUNT_BIND_LOG_DATE      = "hunt_log_date";
const string HUNT_BIND_LOG_ENC       = "hunt_log_enc";
const string HUNT_BIND_LOG_CNT       = "hunt_log_cnt";
const string HUNT_BIND_TOTAL_LBL     = "hunt_total_lbl";

// Harvest view (shown in spoils tab on harvest state)
const string HUNT_BIND_HARV_TITLE    = "hunt_harv_title";
const string HUNT_BIND_HARV_COMP_LBL = "hunt_harv_comp";   // array — component names
const string HUNT_BIND_HARV_COMP_ENA = "hunt_harv_cena";   // array — button enabled
const string HUNT_BIND_HARV_MSG      = "hunt_harv_msg";

// ----------------------------------------------------------------
// Button IDs
// ----------------------------------------------------------------

const string HUNT_BTN_CLOSE        = "hunt_btn_close";
const string HUNT_BTN_TAB          = "hunt_btn_tab";       // + IntToString(0..2)
const string HUNT_BTN_SEARCH       = "hunt_btn_search";
const string HUNT_BTN_STALK        = "hunt_btn_stalk";
const string HUNT_BTN_SET_TRAP     = "hunt_btn_settrap";
const string HUNT_BTN_CONFIRM_TRAP = "hunt_btn_confirmtrap";
const string HUNT_BTN_TRAP_ROW     = "hunt_btn_trow";
const string HUNT_BTN_CHECK_TRAP   = "hunt_btn_checktrap"; // + IntToString(trapId)
const string HUNT_BTN_HARV_COMP    = "hunt_btn_harvc";     // + IntToString(compIdx)
const string HUNT_BTN_HARV_DONE    = "hunt_btn_harvdone";
const string HUNT_BTN_NEXT_TRAP    = "hunt_btn_nexttrap";  // cycle trap type
const string HUNT_BTN_NEXT_BAIT    = "hunt_btn_nextbait";  // cycle bait type

// ----------------------------------------------------------------
// Local vars on PC
// ----------------------------------------------------------------

const string HUNT_LVAR_TAB          = "HUNT_TAB";
const string HUNT_LVAR_STATE        = "HUNT_STATE";     // 0=idle,1=tracked,2=trapping,3=harvesting
const string HUNT_LVAR_PREY_TYPE    = "HUNT_PREY";
const string HUNT_LVAR_TRAP_TYPE    = "HUNT_TRAP_TYPE";
const string HUNT_LVAR_BAIT_TYPE    = "HUNT_BAIT_TYPE";
const string HUNT_LVAR_HARV_ANIMAL  = "HUNT_HARV_ANIMAL";
const string HUNT_LVAR_HARV_JSON    = "HUNT_HARV_JSON";  // JsonArray of harvested component names
const string HUNT_LVAR_TRACK_COOLDOWN = "HUNT_TRACK_CD"; // unix ts of last search
const string HUNT_LVAR_SEL_TRAP_ID  = "HUNT_SEL_TRAP";

// ----------------------------------------------------------------
// States
// ----------------------------------------------------------------

const int HUNT_STATE_IDLE      = 0;
const int HUNT_STATE_TRACKED   = 1;
const int HUNT_STATE_TRAPPING  = 2;
const int HUNT_STATE_HARVESTING = 3;

// ----------------------------------------------------------------
// Animal types
// ----------------------------------------------------------------

const int HUNT_ANIMAL_NONE    = 0;
const int HUNT_ANIMAL_WOLF    = 1;
const int HUNT_ANIMAL_BOAR    = 2;
const int HUNT_ANIMAL_DEER    = 3;
const int HUNT_ANIMAL_BEAR    = 4;
const int HUNT_ANIMAL_DIREWOLF= 5;
const int HUNT_ANIMAL_COUNT   = 5;

// ----------------------------------------------------------------
// Trap types
// ----------------------------------------------------------------

const int HUNT_TRAP_SNARE     = 1;   // Sidło — catches smaller prey
const int HUNT_TRAP_PITFALL   = 2;   // Wilcza jama — catches larger prey
const int HUNT_TRAP_LURE      = 3;   // Wabik — draws prey by smell
const int HUNT_TRAP_COUNT     = 3;

// ----------------------------------------------------------------
// Bait types
// ----------------------------------------------------------------

const int HUNT_BAIT_NONE      = 1;   // Bez przynęty
const int HUNT_BAIT_MEAT      = 2;   // Surowe mięso — attracts wolves, bears
const int HUNT_BAIT_BERRIES   = 3;   // Jagody — attracts deer, boar
const int HUNT_BAIT_BLOOD     = 4;   // Krew — attracts direwolves, all predators
const int HUNT_BAIT_COUNT     = 4;

// ----------------------------------------------------------------
// Component constants (resrefs must exist in HAK)
// ----------------------------------------------------------------

const string HUNT_ITEM_HIDE       = "hunt_hide";      // Skóra zwierzęca
const string HUNT_ITEM_MEAT       = "hunt_meat";      // Surowe mięso
const string HUNT_ITEM_BONE       = "hunt_bone";      // Kość
const string HUNT_ITEM_SINEW      = "hunt_sinew";     // Ścięgno
const string HUNT_ITEM_FANG       = "hunt_fang";      // Kieł
const string HUNT_ITEM_TUSK       = "hunt_tusk";      // Ciosowy
const string HUNT_ITEM_ANTLER     = "hunt_antler";    // Poroże
const string HUNT_ITEM_CLAW       = "hunt_claw";      // Szpon
const string HUNT_ITEM_DIRE_HEART = "hunt_direhrt";   // Mroczne serce

// ----------------------------------------------------------------
// Limits
// ----------------------------------------------------------------

const int   HUNT_MAX_TRAPS         = 5;
const int   HUNT_TRAP_WAIT_MINUTES = 30;    // minimum wait before checking trap
const int   HUNT_TRAP_CATCH_CHANCE = 60;    // base % chance trap caught something
const int   HUNT_HARVEST_DC_BASE   = 12;    // base DC for harvesting skill checks
const int   HUNT_TRACK_COOLDOWN_S  = 120;   // seconds between search attempts

// ----------------------------------------------------------------
// Window dimensions
// ----------------------------------------------------------------

const float HUNT_W    = 700.0;
const float HUNT_H    = 480.0;

// ----------------------------------------------------------------
// Utility helpers
// ----------------------------------------------------------------

string HuntAnimalName(int nType)
{
    switch(nType)
    {
        case HUNT_ANIMAL_WOLF:    return "Wilk";
        case HUNT_ANIMAL_BOAR:    return "Dzik";
        case HUNT_ANIMAL_DEER:    return "Jeleń";
        case HUNT_ANIMAL_BEAR:    return "Niedźwiedź";
        case HUNT_ANIMAL_DIREWOLF:return "Mroczny wilk";
    }
    return "Nieznane stworzenie";
}

string HuntAnimalDesc(int nType)
{
    switch(nType)
    {
        case HUNT_ANIMAL_WOLF:
            return "Trop wilka — głęboki odcisk łap w błocie. Zwierz jest aktywny i głodny.";
        case HUNT_ANIMAL_BOAR:
            return "Rycie dzika — korzenie wyrwane z ziemi, szczecina na korze. Blisko wodopoju.";
        case HUNT_ANIMAL_DEER:
            return "Ślady jelenia — smukłe kopyta, połamane gałęzie na wysokości wieńca. Spokojny.";
        case HUNT_ANIMAL_BEAR:
            return "Ślady niedźwiedzia — ogromne łapy, drzewo podrapane na znak terytorialny.";
        case HUNT_ANIMAL_DIREWOLF:
            return "Czarny trop — wypalona trawa, woń siarki. To nie jest zwykłe zwierzę.";
    }
    return "Niezidentyfikowane ślady.";
}

string HuntTrapName(int nType)
{
    switch(nType)
    {
        case HUNT_TRAP_SNARE:   return "Sidło";
        case HUNT_TRAP_PITFALL: return "Wilcza jama";
        case HUNT_TRAP_LURE:    return "Wabik";
    }
    return "Nieznana pułapka";
}

string HuntBaitName(int nType)
{
    switch(nType)
    {
        case HUNT_BAIT_NONE:    return "Bez przynęty";
        case HUNT_BAIT_MEAT:    return "Surowe mięso";
        case HUNT_BAIT_BERRIES: return "Jagody";
        case HUNT_BAIT_BLOOD:   return "Zakrwawiony ochłap";
    }
    return "Nieznana przynęta";
}

// Returns JsonArray of {resref, label, dc} for harvesting nType animal
json HuntGetComponents(int nAnimalType)
{
    json jComps = JsonArray();
    json jC;

    // All animals yield hide (lower DC for deer, higher for bear/direwolf)
    jC = JsonObject();
    jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_HIDE));
    jC = JsonObjectSet(jC, "label",  JsonString("Skóra"));
    jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE));
    jComps = JsonArrayInsert(jComps, jC);

    // Meat — from prey animals and wolves
    if(nAnimalType != HUNT_ANIMAL_DIREWOLF)
    {
        jC = JsonObject();
        jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_MEAT));
        jC = JsonObjectSet(jC, "label",  JsonString("Mięso"));
        jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE - 2));
        jComps = JsonArrayInsert(jComps, jC);
    }

    // Bone — all
    jC = JsonObject();
    jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_BONE));
    jC = JsonObjectSet(jC, "label",  JsonString("Kość"));
    jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE - 3));
    jComps = JsonArrayInsert(jComps, jC);

    switch(nAnimalType)
    {
        case HUNT_ANIMAL_WOLF:
        {
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_SINEW));
            jC = JsonObjectSet(jC, "label",  JsonString("Ścięgno"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 2));
            jComps = JsonArrayInsert(jComps, jC);
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_FANG));
            jC = JsonObjectSet(jC, "label",  JsonString("Kieł"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE));
            jComps = JsonArrayInsert(jComps, jC);
            break;
        }
        case HUNT_ANIMAL_BOAR:
        {
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_TUSK));
            jC = JsonObjectSet(jC, "label",  JsonString("Ciosowy"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 1));
            jComps = JsonArrayInsert(jComps, jC);
            break;
        }
        case HUNT_ANIMAL_DEER:
        {
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_ANTLER));
            jC = JsonObjectSet(jC, "label",  JsonString("Poroże"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 1));
            jComps = JsonArrayInsert(jComps, jC);
            break;
        }
        case HUNT_ANIMAL_BEAR:
        {
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_CLAW));
            jC = JsonObjectSet(jC, "label",  JsonString("Szpon"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 3));
            jComps = JsonArrayInsert(jComps, jC);
            break;
        }
        case HUNT_ANIMAL_DIREWOLF:
        {
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_FANG));
            jC = JsonObjectSet(jC, "label",  JsonString("Kieł"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 2));
            jComps = JsonArrayInsert(jComps, jC);
            jC = JsonObject();
            jC = JsonObjectSet(jC, "resref", JsonString(HUNT_ITEM_DIRE_HEART));
            jC = JsonObjectSet(jC, "label",  JsonString("Mroczne serce"));
            jC = JsonObjectSet(jC, "dc",     JsonInt(HUNT_HARVEST_DC_BASE + 6));
            jComps = JsonArrayInsert(jComps, jC);
            break;
        }
    }
    return jComps;
}

// Roll 1d20 + DEX or WIS (survival-flavored) vs DC; returns TRUE on success
int HuntRollHarvest(object oPC, int nDC)
{
    int nRoll = d20();
    int nMod  = GetAbilityModifier(ABILITY_DEXTERITY, oPC);
    return (nRoll + nMod >= nDC);
}

// Roll tracking vs DC — higher WIS = better tracking
int HuntRollTracking(object oPC, int nDC)
{
    int nRoll = d20();
    int nMod  = GetAbilityModifier(ABILITY_WISDOM, oPC);
    int nSkill = GetSkillRank(SKILL_SEARCH, oPC);
    return (nRoll + nMod + nSkill / 2 >= nDC);
}

// Pick a random animal weighted by bait affinity
int HuntPickAnimalByBait(int nBaitType)
{
    int nRoll = d100();
    switch(nBaitType)
    {
        case HUNT_BAIT_MEAT:
            if(nRoll <= 40) return HUNT_ANIMAL_WOLF;
            if(nRoll <= 65) return HUNT_ANIMAL_BEAR;
            if(nRoll <= 85) return HUNT_ANIMAL_BOAR;
            if(nRoll <= 95) return HUNT_ANIMAL_DEER;
            return HUNT_ANIMAL_DIREWOLF;

        case HUNT_BAIT_BERRIES:
            if(nRoll <= 50) return HUNT_ANIMAL_DEER;
            if(nRoll <= 80) return HUNT_ANIMAL_BOAR;
            if(nRoll <= 90) return HUNT_ANIMAL_BEAR;
            if(nRoll <= 97) return HUNT_ANIMAL_WOLF;
            return HUNT_ANIMAL_DIREWOLF;

        case HUNT_BAIT_BLOOD:
            if(nRoll <= 35) return HUNT_ANIMAL_DIREWOLF;
            if(nRoll <= 65) return HUNT_ANIMAL_WOLF;
            if(nRoll <= 85) return HUNT_ANIMAL_BEAR;
            if(nRoll <= 95) return HUNT_ANIMAL_BOAR;
            return HUNT_ANIMAL_DEER;

        default: // no bait — roughly equal distribution, no direwolf
            if(nRoll <= 25) return HUNT_ANIMAL_WOLF;
            if(nRoll <= 50) return HUNT_ANIMAL_BOAR;
            if(nRoll <= 75) return HUNT_ANIMAL_DEER;
            return HUNT_ANIMAL_BEAR;
    }
}
