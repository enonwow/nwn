#include "lib_nui"
#include "sql_alc"

// Alchemy - constants and static recipe data.
// Ingredient blueprints: tag == uppercase of resref (alc_ing_*), see INTEGRATION.md.

const string ALC_WINDOW       = "ALC_WINDOW";
const string ALC_EV_SCRIPT    = "lib_alc_ev";

// Binds
const string ALC_BIND_TITLE     = "alc_title";
const string ALC_BIND_RANK      = "alc_rank";
const string ALC_BIND_TOX_PROG  = "alc_tox_prog";
const string ALC_BIND_TOX_LBL   = "alc_tox_lbl";
const string ALC_BIND_TOX_COLOR = "alc_tox_color";
const string ALC_BIND_ING_LEN   = "alc_ing_len";
const string ALC_BIND_ING_NAME  = "alc_ing_name";
const string ALC_BIND_ING_ENA   = "alc_ing_ena";
const string ALC_BIND_SLOT_LBL  = "alc_slot_lbl";
const string ALC_BIND_HEAT      = "alc_heat";
const string ALC_BIND_HEAT_LBL  = "alc_heat_lbl";
const string ALC_BIND_BREW_ENA  = "alc_brew_ena";
const string ALC_BIND_LOG       = "alc_log";
const string ALC_BIND_REC_LEN   = "alc_rec_len";
const string ALC_BIND_REC_NAME  = "alc_rec_name";
const string ALC_BIND_REC_INFO  = "alc_rec_info";
const string ALC_BIND_REC_COLOR = "alc_rec_color";
const string ALC_BIND_REC_ENA   = "alc_rec_ena";

// Buttons
const string ALC_BTN_CLOSE    = "alc_btn_close";
const string ALC_BTN_ING_ROW  = "alc_btn_ing";
const string ALC_BTN_SLOT     = "alc_btn_slot";
const string ALC_BTN_BREW     = "alc_btn_brew";
const string ALC_BTN_REC_ROW  = "alc_btn_rec";

// LVARs on PC
const string ALC_LVAR_SLOT    = "ALC_SLOT_";     // + 0..2, ingredient id or -1
const string ALC_LVAR_TOX     = "ALC_TOX";
const string ALC_LVAR_XP      = "ALC_XP";
const string ALC_LVAR_TICKING = "ALC_TICKING";
const string ALC_LVAR_LOG     = "ALC_LOG";

// LVARs on potion item
const string ALC_ITEM_RECIPE  = "ALC_RECIPE";
const string ALC_ITEM_QUALITY = "ALC_QUALITY";

const string ALC_POTION_RESREF = "alc_potion";
const string ALC_SLUDGE_RESREF = "alc_sludge";

const int ALC_SLOTS            = 3;
const int ALC_ING_COUNT        = 8;
const int ALC_RECIPE_COUNT     = 6;
const int ALC_TOX_MAX          = 100;
const int ALC_TOX_WARN         = 70;
const int ALC_BOIL_MARGIN      = 25;
const float ALC_TOX_TICK       = 30.0;
const int ALC_TOX_DECAY        = 5;

const float ALC_W = 780.0;
const float ALC_H = 560.0;

string AlcIngTag(int nIng)
{
    switch(nIng)
    {
        case 0: return "ALC_ING_NIGHTSHADE";
        case 1: return "ALC_ING_GRAVEMOSS";
        case 2: return "ALC_ING_TROLLBLOOD";
        case 3: return "ALC_ING_BONEASH";
        case 4: return "ALC_ING_TOADGALL";
        case 5: return "ALC_ING_BRIMSTONE";
        case 6: return "ALC_ING_RAVENEYE";
        case 7: return "ALC_ING_WYRMSCALE";
    }
    return "";
}

string AlcIngName(int nIng)
{
    switch(nIng)
    {
        case 0: return "Wilcza Jagoda";
        case 1: return "Grobowy Mech";
        case 2: return "Krew Trolla";
        case 3: return "Popiół Kości";
        case 4: return "Żółć Ropuchy";
        case 5: return "Siarka";
        case 6: return "Oko Kruka";
        case 7: return "Łuska Żmija";
    }
    return "";
}

string AlcRecipeName(int nRecipe)
{
    switch(nRecipe)
    {
        case 0: return "Wywar Krwi Trolla";
        case 1: return "Esencja Żelaznej Skóry";
        case 2: return "Kroplina Nocnego Wzroku";
        case 3: return "Napar Ognistego Serca";
        case 4: return "Lodowy Spokój";
        case 5: return "Gorzkie Panaceum";
    }
    return "";
}

string AlcRecipeFlavor(int nRecipe)
{
    switch(nRecipe)
    {
        case 0: return "Rany zasklepiają się, jakby sama ziemia je łatała.";
        case 1: return "Skóra twardnieje niczym zimny żużel.";
        case 2: return "Mrok przestaje być przeszkodą - pozostaje tylko cieniem.";
        case 3: return "W piersi tli się żar, który nie pyta o zgodę.";
        case 4: return "Strach i płomienie odpływają daleko stąd.";
        case 5: return "Trucizna ucieka z krwi, zostawiając gorycz na języku.";
    }
    return "";
}

// Bitmask of 1 << ingredient id.
int AlcRecipeMask(int nRecipe)
{
    switch(nRecipe)
    {
        case 0: return (1 << 1) | (1 << 2) | (1 << 4);
        case 1: return (1 << 3) | (1 << 5) | (1 << 7);
        case 2: return (1 << 0) | (1 << 1) | (1 << 6);
        case 3: return (1 << 2) | (1 << 5) | (1 << 6);
        case 4: return (1 << 1) | (1 << 6) | (1 << 7);
        case 5: return (1 << 0) | (1 << 2) | (1 << 4);
    }
    return 0;
}

int AlcRecipeHeatLo(int nRecipe)
{
    switch(nRecipe)
    {
        case 0: return 40;
        case 1: return 70;
        case 2: return 20;
        case 3: return 80;
        case 4: return 5;
        case 5: return 55;
    }
    return 0;
}

int AlcRecipeHeatHi(int nRecipe)
{
    return AlcRecipeHeatLo(nRecipe) + 20;
}

int AlcRecipeTox(int nRecipe)
{
    switch(nRecipe)
    {
        case 0: return 25;
        case 1: return 30;
        case 2: return 15;
        case 3: return 40;
        case 4: return 20;
        case 5: return 0;
    }
    return 0;
}

string AlcQualityName(int nQuality)
{
    switch(nQuality)
    {
        case 0: return "Marny";
        case 1: return "Zwykły";
        case 2: return "Dobry";
        case 3: return "Mistrzowski";
    }
    return "";
}

int AlcRankFromXp(int nXp)
{
    if(nXp >= 700) return 4;
    if(nXp >= 300) return 3;
    if(nXp >= 120) return 2;
    if(nXp >= 40)  return 1;
    return 0;
}

int AlcRankFloorXp(int nRank)
{
    switch(nRank)
    {
        case 1: return 40;
        case 2: return 120;
        case 3: return 300;
        case 4: return 700;
    }
    return 0;
}

string AlcRankName(int nRank)
{
    switch(nRank)
    {
        case 0: return "Uczeń Kotła";
        case 1: return "Czeladnik";
        case 2: return "Adept Retorty";
        case 3: return "Mistrz Alembiku";
        case 4: return "Arcyalchemik";
    }
    return "";
}
