#include "lib_nui"

const string ALC_WINDOW        = "ALC_WIN";
const string ALC_WIN_BOOK      = "ALC_WIN_BOOK";
const string ALC_EV_SCRIPT     = "lib_alc_ev";

const float  ALC_W             = 470.0;
const float  ALC_H             = 470.0;
const float  ALC_BOOK_W        = 520.0;
const float  ALC_BOOK_H        = 380.0;

const string ALC_BTN_BREW      = "ALC_BTN_BREW";
const string ALC_BTN_BOOK      = "ALC_BTN_BOOK";
const string ALC_BTN_BOOK_CLOSE = "ALC_BTN_BOOK_CLOSE";

const string ALC_BIND_GEOM     = "ALC_BIND_GEOM";
const string ALC_BIND_BOOK_GEOM = "ALC_BIND_BOOK_GEOM";
const string ALC_BIND_ENTRIES  = "ALC_BIND_ENTRIES";
const string ALC_BIND_SLOT1    = "ALC_BIND_SLOT1";
const string ALC_BIND_SLOT2    = "ALC_BIND_SLOT2";
const string ALC_BIND_SLOT3    = "ALC_BIND_SLOT3";
const string ALC_BIND_HEAT     = "ALC_BIND_HEAT";
const string ALC_BIND_TEMP     = "ALC_BIND_TEMP";
const string ALC_BIND_STATUS   = "ALC_BIND_STATUS";
const string ALC_BIND_SKILL    = "ALC_BIND_SKILL";
const string ALC_BIND_ENABLED  = "ALC_BIND_ENABLED";
const string ALC_BIND_BOOK_LEN  = "ALC_BIND_BOOK_LEN";
const string ALC_BIND_BOOK_NAME = "ALC_BIND_BOOK_NAME";
const string ALC_BIND_BOOK_ING  = "ALC_BIND_BOOK_ING";
const string ALC_BIND_BOOK_HEAT = "ALC_BIND_BOOK_HEAT";
const string ALC_BIND_BOOK_SUM  = "ALC_BIND_BOOK_SUM";

const string ALC_LVAR_BREWING  = "ALC_BREWING";
const string ALC_LVAR_SESSION  = "ALC_SESSION";
const string ALC_LVAR_RECIPE   = "ALC_RECIPE";
const string ALC_LVAR_IDEAL    = "ALC_IDEAL";
const string ALC_LVAR_TOL      = "ALC_TOL";
const string ALC_LVAR_TEMP     = "ALC_TEMP";
const string ALC_LVAR_SCORE    = "ALC_SCORE";
const string ALC_LVAR_HOT      = "ALC_HOT";
const string ALC_LVAR_KNOWN    = "ALC_KNOWN_RECIPE";
const string ALC_LVAR_TOXICITY = "ALC_TOXICITY";
const string ALC_LVAR_POT_RECIPE  = "ALC_POT_RECIPE";
const string ALC_LVAR_POT_POTENCY = "ALC_POT_POTENCY";

const string ALC_ING_RESREF    = "alc_ing";
const string ALC_VIAL_RESREF   = "alc_vial";
const string ALC_ING_TAG_PREFIX = "alc_ing_";
const string ALC_POT_TAG_PREFIX = "alc_pot_";

const int    ALC_ING_COUNT     = 6;
const int    ALC_BREW_TICKS    = 10;
const float  ALC_TICK_SECONDS  = 1.5;
const int    ALC_START_TEMP    = 20;
const int    ALC_OVERHEAT_TEMP = 95;
const int    ALC_OVERHEAT_TICKS = 3;
const int    ALC_MIN_QUALITY   = 35;
const int    ALC_SKILL_XP_PER_LEVEL = 12;
const int    ALC_SKILL_MAX_LEVEL    = 10;
const int    ALC_TOX_LIMIT     = 3;
const float  ALC_TOX_DECAY_S   = 300.0;

const int    ALC_EFFECT_IRON_SKIN  = 1;
const int    ALC_EFFECT_NIGHT_EYE  = 2;
const int    ALC_EFFECT_BLOOD      = 3;
const int    ALC_EFFECT_ANTIDOTE   = 4;
const int    ALC_EFFECT_FIRE       = 5;
const int    ALC_EFFECT_GRAVE_FURY = 6;

// Index order is alphabetical by key so a sorted index list yields a canonical recipe key.
string AlcIngKey(int nIng)
{
    switch(nIng)
    {
        case 0: return "gallowsash";
        case 1: return "gravemoss";
        case 2: return "myrrh";
        case 3: return "nightshade";
        case 4: return "silverroot";
        case 5: return "wyrmblood";
    }
    return "";
}

string AlcIngName(int nIng)
{
    switch(nIng)
    {
        case 0: return "Popiół z Szubienicy";
        case 1: return "Grobowy Mech";
        case 2: return "Żywica Mirry";
        case 3: return "Pokrzyk Nocny";
        case 4: return "Srebrokorzeń";
        case 5: return "Krew Wyrma";
    }
    return "";
}

string AlcIngTag(int nIng)
{
    return ALC_ING_TAG_PREFIX + AlcIngKey(nIng);
}
