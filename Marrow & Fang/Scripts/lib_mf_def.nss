// Marrow & Fang — constants, bind IDs, part types, recipe definitions

#include "lib_nui"

// ----------------------------------------------------------------
// Part types (stored as integer in SQL)
// ----------------------------------------------------------------
const int MF_PART_PELT              = 1;
const int MF_PART_TEETH             = 2;
const int MF_PART_MARROW            = 3;
const int MF_PART_GRAVE_DUST        = 4;
const int MF_PART_SOUL_SHARD        = 5;
const int MF_PART_CURSED_BONE       = 6;
const int MF_PART_MANA_GLAND        = 7;
const int MF_PART_EXOTIC_SCALE      = 8;
const int MF_PART_MYSTICAL_EYE      = 9;
const int MF_PART_DRAGON_SCALE      = 10;
const int MF_PART_DRAGON_CLAW       = 11;
const int MF_PART_DRAGON_BLOOD      = 12;
const int MF_PART_ELEMENTAL_CORE    = 13;
const int MF_PART_ELEM_ESSENCE      = 14;
const int MF_PART_INFERNAL_ICHOR    = 15;
const int MF_PART_DEMON_HUSK        = 16;
const int MF_PART_ABERRANT_TISSUE   = 17;
const int MF_PART_WRITHING_TENDRIL  = 18;
const int MF_PART_FEY_DUST          = 19;
const int MF_PART_GOSSAMER_WING     = 20;
const int MF_PART_MAX               = 20;

// ----------------------------------------------------------------
// Recipe IDs
// ----------------------------------------------------------------
const int MF_RECIPE_FUR_LINING      = 1;
const int MF_RECIPE_SCALE_CLOAK     = 2;
const int MF_RECIPE_BONE_TOTEM      = 3;
const int MF_RECIPE_ARCANE_CAT      = 4;
const int MF_RECIPE_DFIRE_SALVE     = 5;
const int MF_RECIPE_BRAND_GEH       = 6;
const int MF_RECIPE_ELEM_FOCUS      = 7;
const int MF_RECIPE_MUT_SERUM       = 8;
const int MF_RECIPE_BLIND_PWDR      = 9;
const int MF_RECIPE_GLAMOUR_VEIL    = 10;
const int MF_RECIPE_MAX             = 10;

// ----------------------------------------------------------------
// Window IDs
// ----------------------------------------------------------------
const string MF_WIN_HARVEST         = "MF_WIN_HARVEST";
const string MF_WIN_WORKSHOP        = "MF_WIN_WORKSHOP";
const string MF_GRP_SWAP            = "MF_GRP_SWAP";
const string MF_EV_SCRIPT           = "lib_mf_ev";

// ----------------------------------------------------------------
// Harvest window binds
// ----------------------------------------------------------------
const string MF_BIND_HARV_TITLE     = "mf_harv_title";
const string MF_BIND_HARV_PART_NAME = "mf_harv_pname";
const string MF_BIND_HARV_PART_DIFF = "mf_harv_pdiff";
const string MF_BIND_HARV_PART_ENC  = "mf_harv_penc";
const string MF_BIND_HARV_PART_COL  = "mf_harv_pcol";
const string MF_BIND_HARV_RESULT    = "mf_harv_result";
const string MF_BIND_HARV_ROWCOUNT  = "mf_harv_rowcnt";
const string MF_BIND_HARV_BTN_ENA   = "mf_harv_btn_ena";

// ----------------------------------------------------------------
// Workshop window binds
// ----------------------------------------------------------------
const string MF_BIND_WS_PARTS_NAME  = "mf_ws_pname";
const string MF_BIND_WS_PARTS_QTY   = "mf_ws_pqty";
const string MF_BIND_WS_PARTS_COL   = "mf_ws_pcol";
const string MF_BIND_WS_PARTS_ENC   = "mf_ws_penc";
const string MF_BIND_WS_PARTS_CNT   = "mf_ws_pcnt";
const string MF_BIND_WS_RCP_NAME    = "mf_ws_rname";
const string MF_BIND_WS_RCP_DESC    = "mf_ws_rdesc";
const string MF_BIND_WS_RCP_ENC     = "mf_ws_renc";
const string MF_BIND_WS_RCP_COL     = "mf_ws_rcol";
const string MF_BIND_WS_RCP_CNT     = "mf_ws_rcnt";
const string MF_BIND_WS_DETAIL      = "mf_ws_detail";
const string MF_BIND_WS_CRAFT_ENA   = "mf_ws_craft_ena";
const string MF_BIND_WS_MSG         = "mf_ws_msg";

// ----------------------------------------------------------------
// Buttons
// ----------------------------------------------------------------
const string MF_BTN_CLOSE           = "mf_btn_close";
const string MF_BTN_HARVEST_ROW     = "mf_btn_harv_row";
const string MF_BTN_HARVEST         = "mf_btn_harvest";
const string MF_BTN_WS_PART_ROW     = "mf_btn_ws_part";
const string MF_BTN_WS_RCP_ROW      = "mf_btn_ws_rcp";
const string MF_BTN_CRAFT           = "mf_btn_craft";

// ----------------------------------------------------------------
// Local variables on PC
// ----------------------------------------------------------------
const string MF_LVAR_SEL_PART_IDX   = "MF_SEL_PART_IDX";
const string MF_LVAR_SEL_RCP_ID     = "MF_SEL_RCP_ID";
const string MF_LVAR_CORPSE_OBJ     = "MF_CORPSE_OBJ";

// Local variable on harvestable corpse
const string MF_VAR_RACIAL_TYPE     = "MF_RACIAL_TYPE";
const string MF_VAR_CR              = "MF_CR";
const string MF_VAR_HARVESTED       = "MF_HARVESTED";   // JsonArray of harvested part indices

// ----------------------------------------------------------------
// Layout
// ----------------------------------------------------------------
const float MF_WIN_W                = 760.0;
const float MF_WIN_H                = 500.0;

// ----------------------------------------------------------------
// Part name helper
// ----------------------------------------------------------------

string MfPartName(int nPart)
{
    switch(nPart)
    {
        case MF_PART_PELT:             return "Skóra bestii";
        case MF_PART_TEETH:            return "Kły i zęby";
        case MF_PART_MARROW:           return "Kość i szpik";
        case MF_PART_GRAVE_DUST:       return "Proch grobowy";
        case MF_PART_SOUL_SHARD:       return "Drzazga duszy";
        case MF_PART_CURSED_BONE:      return "Przeklęta kość";
        case MF_PART_MANA_GLAND:       return "Żelazo many";
        case MF_PART_EXOTIC_SCALE:     return "Egzotyczna łuska";
        case MF_PART_MYSTICAL_EYE:     return "Mistyczne oko";
        case MF_PART_DRAGON_SCALE:     return "Smocza łuska";
        case MF_PART_DRAGON_CLAW:      return "Smoczy szpon";
        case MF_PART_DRAGON_BLOOD:     return "Smocza krew";
        case MF_PART_ELEMENTAL_CORE:   return "Jądro żywiołu";
        case MF_PART_ELEM_ESSENCE:     return "Esencja żywiołu";
        case MF_PART_INFERNAL_ICHOR:   return "Piekielny jad";
        case MF_PART_DEMON_HUSK:       return "Demoniczna powłoka";
        case MF_PART_ABERRANT_TISSUE:  return "Aberracyjna tkanka";
        case MF_PART_WRITHING_TENDRIL  : return "Wijący się czułek";
        case MF_PART_FEY_DUST:         return "Pył wróżki";
        case MF_PART_GOSSAMER_WING:    return "Przejrzyste skrzydło";
    }
    return "Nieznana część";
}

// ----------------------------------------------------------------
// Recipe name helper
// ----------------------------------------------------------------

string MfRecipeName(int nRecipe)
{
    switch(nRecipe)
    {
        case MF_RECIPE_FUR_LINING:   return "Podszewka ze skóry";
        case MF_RECIPE_SCALE_CLOAK:  return "Płaszcz z łusek";
        case MF_RECIPE_BONE_TOTEM:   return "Totem z kości";
        case MF_RECIPE_ARCANE_CAT:   return "Katalizator arkaniczny";
        case MF_RECIPE_DFIRE_SALVE:  return "Maść smoczyc ognia";
        case MF_RECIPE_BRAND_GEH:    return "Piętno Gehenny";
        case MF_RECIPE_ELEM_FOCUS:   return "Kamień skupienia żywiołu";
        case MF_RECIPE_MUT_SERUM:    return "Serum mutacji";
        case MF_RECIPE_BLIND_PWDR:   return "Proszek oślepiający";
        case MF_RECIPE_GLAMOUR_VEIL: return "Zasłona złudzenia";
    }
    return "Nieznana receptura";
}
