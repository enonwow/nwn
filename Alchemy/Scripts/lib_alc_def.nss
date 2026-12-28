#include "lib_nui"
#include "sql_alc"

// Tygiel Alchemika - ingredient blending, hidden recipes, toxicity.
// Hooks: OnModuleLoad -> sys_on_load, OnClientEnter -> sys_on_enter,
//        OnActivateItem -> sys_on_activate.
// Placeables: cauldron OnUsed -> test_alc, herb patch OnUsed -> test_alc_herbs.

const string ALC_WINDOW       = "ALC_WIN";
const string ALC_EV_SCRIPT    = "lib_alc_ev";

// Ingredient / potion item identity
const string ALC_ING_TAG_PREFIX  = "ALC_ING_";
const string ALC_POTION_TAG_PREFIX = "ALC_POTION_"; // + recipe + "_" + quality, so unequal potions never stack
const string ALC_ING_BLUEPRINT   = "nw_it_msmlmisc01";
const string ALC_POTION_BLUEPRINT = "nw_it_mpotion001";

// Session-only LVARs (slot i holds ingredient id, -1 = empty)
const string ALC_LVAR_SLOT_PREFIX = "ALC_SLOT_";
const string ALC_LVAR_LOG         = "ALC_LOG";

// Tunables
const int ALC_SLOT_COUNT        = 3;
const int ALC_MIN_INGREDIENTS   = 2;
const int ALC_TOX_PER_POTION    = 25;
const int ALC_TOX_MAX           = 100;
const int ALC_TOX_DECAY_S       = 10;
const float ALC_EFFECT_DURATION = 300.0;
const float ALC_OVERDOSE_DURATION = 180.0;
const float ALC_TICK_S          = 5.0;

// Aspects
const int ALC_ASP_VITAE   = 0;
const int ALC_ASP_VENOM   = 1;
const int ALC_ASP_IGNIS   = 2;
const int ALC_ASP_UMBRA   = 3;
const int ALC_ASP_COUNT   = 4;

// Ingredients
const int ALC_ING_PALELEAF  = 0;
const int ALC_ING_NIGHTSHADE = 1;
const int ALC_ING_BLOODWORT = 2;
const int ALC_ING_SULPHUR   = 3;
const int ALC_ING_GRAVEMOSS = 4;
const int ALC_ING_GALLOWASH = 5;
const int ALC_ING_COUNT     = 6;

// Recipes
const int ALC_REC_HEAL      = 0;
const int ALC_REC_ANTIDOTE  = 1;
const int ALC_REC_FIREOIL   = 2;
const int ALC_REC_VENOM     = 3;
const int ALC_REC_SHADE     = 4;
const int ALC_REC_BERSERK   = 5;
const int ALC_REC_COUNT     = 6;
const int ALC_REC_NONE      = -1;

// Quality
const int ALC_Q_POOR    = 1;
const int ALC_Q_COMMON  = 2;
const int ALC_Q_FINE    = 3;

// Alchemist ranks: successful brews needed
const int ALC_RANK_COUNT = 5;

// Bind names
const string ALC_BIND_TITLE       = "alc_title";
const string ALC_BIND_RANK_LBL    = "alc_rank";
const string ALC_BIND_TOX_PROG    = "alc_tox_prog";
const string ALC_BIND_TOX_COLOR   = "alc_tox_color";
const string ALC_BIND_TOX_LBL     = "alc_tox_lbl";
const string ALC_BIND_PREVIEW     = "alc_preview";
const string ALC_BIND_LOG         = "alc_log";
const string ALC_BIND_BREW_ENA    = "alc_brew_ena";
const string ALC_BIND_ING_NAME    = "alc_ing_name";
const string ALC_BIND_ING_ASP     = "alc_ing_asp";
const string ALC_BIND_ING_HAVE    = "alc_ing_have";
const string ALC_BIND_ING_ENA     = "alc_ing_ena";
const string ALC_BIND_ING_LEN     = "alc_ing_len";
const string ALC_BIND_SLOT_NAME   = "alc_slot_name";
const string ALC_BIND_SLOT_ENA    = "alc_slot_ena";
const string ALC_BIND_SLOT_LEN    = "alc_slot_len";
const string ALC_BIND_REC_NAME    = "alc_rec_name";
const string ALC_BIND_REC_DESC    = "alc_rec_desc";
const string ALC_BIND_REC_LEN     = "alc_rec_len";

// Button IDs
const string ALC_BTN_CLOSE   = "alc_close";
const string ALC_BTN_ADD     = "alc_add";
const string ALC_BTN_REMOVE  = "alc_rm";
const string ALC_BTN_BREW    = "alc_brew";
const string ALC_BTN_CLEAR   = "alc_clear";

// Layout
const float ALC_W = 640.0;
const float ALC_H = 880.0;

string AlcIngName(int n)
{
    switch(n)
    {
        case ALC_ING_PALELEAF:   return "Bladolist";
        case ALC_ING_NIGHTSHADE: return "Wilcza Jagoda";
        case ALC_ING_BLOODWORT:  return "Krwawnik";
        case ALC_ING_SULPHUR:    return "Siarkowy Proszek";
        case ALC_ING_GRAVEMOSS:  return "Grobowy Mech";
        case ALC_ING_GALLOWASH:  return "Popiol Szubienicy";
    }
    return "?";
}

// Aspect strength of ingredient n in aspect a.
int AlcIngAspect(int n, int a)
{
    switch(n)
    {
        case ALC_ING_PALELEAF:
            if(a == ALC_ASP_VITAE) return 3;
            if(a == ALC_ASP_UMBRA) return 1;
            break;
        case ALC_ING_NIGHTSHADE:
            if(a == ALC_ASP_VENOM) return 3;
            if(a == ALC_ASP_UMBRA) return 1;
            break;
        case ALC_ING_BLOODWORT:
            if(a == ALC_ASP_VITAE) return 2;
            if(a == ALC_ASP_IGNIS) return 2;
            break;
        case ALC_ING_SULPHUR:
            if(a == ALC_ASP_IGNIS) return 3;
            if(a == ALC_ASP_VENOM) return 1;
            break;
        case ALC_ING_GRAVEMOSS:
            if(a == ALC_ASP_UMBRA) return 3;
            if(a == ALC_ASP_VITAE) return 1;
            break;
        case ALC_ING_GALLOWASH:
            if(a == ALC_ASP_UMBRA) return 2;
            if(a == ALC_ASP_IGNIS) return 1;
            if(a == ALC_ASP_VENOM) return 1;
            break;
    }
    return 0;
}

string AlcAspectName(int a)
{
    switch(a)
    {
        case ALC_ASP_VITAE: return "Zywot";
        case ALC_ASP_VENOM: return "Jad";
        case ALC_ASP_IGNIS: return "Ogien";
        case ALC_ASP_UMBRA: return "Cien";
    }
    return "?";
}

string AlcIngAspectText(int n)
{
    string s = "";
    int a;
    for(a = 0; a < ALC_ASP_COUNT; a++)
    {
        int v = AlcIngAspect(n, a);
        if(v > 0)
        {
            if(s != "") s += ", ";
            s += AlcAspectName(a) + " " + IntToString(v);
        }
    }
    return s;
}

string AlcRecipeName(int n)
{
    switch(n)
    {
        case ALC_REC_HEAL:     return "Eliksir Zywotnosci";
        case ALC_REC_ANTIDOTE: return "Antidotum Grabarza";
        case ALC_REC_FIREOIL:  return "Plomienny Olej";
        case ALC_REC_VENOM:    return "Jad Pokutnika";
        case ALC_REC_SHADE:    return "Wywar Cienia";
        case ALC_REC_BERSERK:  return "Krew Berserkera";
    }
    return "?";
}

// Cryptic hint shown before the recipe is discovered.
string AlcRecipeHint(int n)
{
    switch(n)
    {
        case ALC_REC_HEAL:     return "Czysta esencja zycia, nic ponad nia.";
        case ALC_REC_ANTIDOTE: return "Zycie i jad trzymaja sie za rece.";
        case ALC_REC_FIREOIL:  return "To, co plonie, a nie daje ciepla.";
        case ALC_REC_VENOM:    return "Gorzka kropla dla tych, ktorzy zawinili.";
        case ALC_REC_SHADE:    return "Szept tam, gdzie nie siega swiatlo.";
        case ALC_REC_BERSERK:  return "Krew, ktora wrze zanim zdazysz pomyslec.";
    }
    return "";
}

string AlcRecipeEffectText(int n)
{
    switch(n)
    {
        case ALC_REC_HEAL:     return "Leczy rany.";
        case ALC_REC_ANTIDOTE: return "Usuwa trucizny i choroby, chroni przed nimi.";
        case ALC_REC_FIREOIL:  return "Ogniste obrazenia na ostrzu.";
        case ALC_REC_VENOM:    return "Zrace obrazenia i celnosc na ostrzu.";
        case ALC_REC_SHADE:    return "Skradanie sie i zaslona cienia.";
        case ALC_REC_BERSERK:  return "Sila i zywotnosc kosztem obrony.";
    }
    return "";
}

// Minimum aspect sum needed for recipe n.
int AlcRecipeReq(int n, int a)
{
    switch(n)
    {
        case ALC_REC_HEAL:
            if(a == ALC_ASP_VITAE) return 5;
            break;
        case ALC_REC_ANTIDOTE:
            if(a == ALC_ASP_VITAE) return 3;
            if(a == ALC_ASP_VENOM) return 3;
            break;
        case ALC_REC_FIREOIL:
            if(a == ALC_ASP_IGNIS) return 5;
            break;
        case ALC_REC_VENOM:
            if(a == ALC_ASP_VENOM) return 5;
            break;
        case ALC_REC_SHADE:
            if(a == ALC_ASP_UMBRA) return 5;
            break;
        case ALC_REC_BERSERK:
            if(a == ALC_ASP_VITAE) return 3;
            if(a == ALC_ASP_IGNIS) return 3;
            break;
    }
    return 0;
}

int AlcRankBrewsReq(int nRank)
{
    switch(nRank)
    {
        case 1: return 0;
        case 2: return 5;
        case 3: return 15;
        case 4: return 35;
        case 5: return 70;
    }
    return 9999;
}

string AlcRankName(int nRank)
{
    switch(nRank)
    {
        case 1: return "Uczen Tygla";
        case 2: return "Czeladnik";
        case 3: return "Zielarz";
        case 4: return "Alchemik";
        case 5: return "Mistrz Tygla";
    }
    return "?";
}

string AlcQualityName(int nQ)
{
    switch(nQ)
    {
        case ALC_Q_POOR:   return "Mierny";
        case ALC_Q_COMMON: return "Zwykly";
        case ALC_Q_FINE:   return "Doskonaly";
    }
    return "Cuchnaca breja";
}
