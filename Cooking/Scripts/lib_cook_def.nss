#include "lib_nui"
#include "sql_cook"

// Forward declarations
void CookCreateWindow(object oPC);
void FeedSlots(object oPC, int nToken);
void FeedRecipePanel(object oPC, int nToken);
void CookClearSlots(object oPC, int nToken);
void CookOnPlayerTarget(object oPC);
void CookCreateRecipePopup(object oPC);
void CookFeedRecipePopup(object oPC, int nToken);

// ----------------------------------------------------------------
// Window / UI identifiers
// ----------------------------------------------------------------

const string COOK_WINDOW           = "COOK_WINDOW";
const string COOK_EV_SCRIPT        = "lib_cook_ev";
const string COOK_WIN_RECIPES      = "COOK_WIN_RECIPES";
const string COOK_WIN_GEOM         = "cook_win_geom";

// Bind names — ingredient slots
const string COOK_BIND_SLOT_IMG    = "cook_slot_img";   // + IntToString(i)
const string COOK_BIND_SLOT_TIP    = "cook_slot_tip";   // + IntToString(i)
const string COOK_BIND_SLOT_ENA    = "cook_slot_ena";   // + IntToString(i)

// Bind names — recipe recognition panel
const string COOK_BIND_REC_HEADER  = "cook_rec_header";
const string COOK_BIND_REC_DESC    = "cook_rec_desc";
const string COOK_BIND_REC_EFF     = "cook_rec_eff";
const string COOK_BIND_REC_COLOR   = "cook_rec_color";

// Bind names — cook button
const string COOK_BIND_COOK_ENA    = "cook_cook_ena";

// Bind names — recipe book popup
const string COOK_BIND_BOOK_NAME   = "cook_book_name";   // list bind
const string COOK_BIND_BOOK_ING    = "cook_book_ing";    // list bind
const string COOK_BIND_BOOK_EFF    = "cook_book_eff";    // list bind

// Button identifiers
const string COOK_BTN_CLOSE        = "cook_btn_close";
const string COOK_BTN_COOK         = "cook_btn_cook";
const string COOK_BTN_CLEAR        = "cook_btn_clear";
const string COOK_BTN_RECIPES      = "cook_btn_recipes";
const string COOK_BTN_SLOT         = "cook_btn_slot";    // + IntToString(i)
const string COOK_BTN_BOOK_CLOSE   = "cook_btn_bclose";

// Local variables on PC
const string COOK_LVAR_SLOTS       = "COOK_SLOTS";       // JsonArray[6] of slot objects or null
const string COOK_LVAR_MATCH_ID    = "COOK_MATCH_ID";    // matched recipe id; -1 = none
const string COOK_LVAR_TARGETING   = "COOK_TARGETING";   // slot index being filled, -1 = not targeting

// Limits & layout
const int    COOK_MAX_SLOTS        = 6;
const float  COOK_W                = 500.0;
const float  COOK_H                = 460.0;
const string COOK_ICON_EMPTY       = "ir_barter";        // resref for empty slot placeholder

// ----------------------------------------------------------------
// Recipe definitions
// ----------------------------------------------------------------
// Each recipe: {id, name, desc, flavor, ingredients (JsonArray of tags, may repeat),
//               eff_type (string), eff_sub (int), eff_amount (int),
//               eff_dur_min (int), eff_label (string)}
//
// eff_type values: "ability" | "saves" | "attack" | "hp"

json CookGetAllRecipes()
{
    json jList = JsonArray();
    json jR;
    json jIng;

    // ---- 1: Pieczone Mięso ----------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_rawmeat"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_salt"));
    jR = JsonObjectSet(jR, "id",          JsonInt(1));
    jR = JsonObjectSet(jR, "name",        JsonString("Pieczone Mięso"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Surowe mięso przypieczone w płomieniu ogniska."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Tłuszcz skwierczy. Zapach mięsa mówi, że wciąż żyjesz."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("ability"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(ABILITY_STRENGTH));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(90));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Siły, 90 minut"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Surowe mięso + Sól"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 2: Zupa z Kości ------------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_bone"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_root"));
    jR = JsonObjectSet(jR, "id",          JsonInt(2));
    jR = JsonObjectSet(jR, "name",        JsonString("Zupa z Kości"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Bulion gotowany na kościach z korzeniem. Pożywny, jeśli pominąć pochodzenie."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Treściwa, ciepła. Czujesz się mniej kruchy."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("hp"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(0));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(15));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(120));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+15 pkt. życia, 2 godziny"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Kości + Korzeń"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 3: Gulasz Wojenny ----------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_rawmeat"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_root"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_salt"));
    jR = JsonObjectSet(jR, "id",          JsonInt(3));
    jR = JsonObjectSet(jR, "name",        JsonString("Gulasz Wojenny"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Mięso z korzeniem i solą. Trzyma żołnierzy na nogach od wieków."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Gęsty, lekko gorzki od korzenia. Ciało twardnieje w oczekiwaniu na cios."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("saves"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(SAVING_THROW_FORT));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(90));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Wytrwałości, 90 minut"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Surowe mięso + Korzeń + Sól"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 4: Wywar z Ziół ------------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_herb"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_herb")); // 2x to sharpen the mind
    jR = JsonObjectSet(jR, "id",          JsonInt(4));
    jR = JsonObjectSet(jR, "name",        JsonString("Wywar z Ziół"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Dwie garści dzikich ziół gotowane w wodzie. Ostrzy zmysły."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Gorzki, zielonkawy. Myśli stają się wyraźniejsze i spokojniejsze."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("ability"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(ABILITY_WISDOM));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(60));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Mądrości, 1 godzina"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Zioło + Zioło (2 szt.)"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 5: Czarny Chleb ------------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_grain"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_salt"));
    jR = JsonObjectSet(jR, "id",          JsonInt(5));
    jR = JsonObjectSet(jR, "name",        JsonString("Czarny Chleb"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Ciężki bochenek z mąki żytniej. Podróżnicy cenią jego trwałość."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Suchy, ciemny. Smakuje jak determinacja."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("saves"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(SAVING_THROW_REFLEX));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(120));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Refleksu, 2 godziny"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Zboże + Sól"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 6: Mroczna Kiełbasa --------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_rawmeat"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_blood"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_spice"));
    jR = JsonObjectSet(jR, "id",          JsonInt(6));
    jR = JsonObjectSet(jR, "name",        JsonString("Mroczna Kiełbasa"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Mięso zapeklowane we krwi z ciemnymi przyprawami. Niepokojąco skuteczna."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Słodko-słona, o zapachu żelaza. Coś w tobie budzi się do walki."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("attack"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(0));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(60));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 do ataku, 1 godzina"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Surowe mięso + Krew + Przyprawa"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 7: Zupa Grzybowa -----------------------------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_mushroom"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_herb"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_root"));
    jR = JsonObjectSet(jR, "id",          JsonInt(7));
    jR = JsonObjectSet(jR, "name",        JsonString("Zupa Grzybowa"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Leśne grzyby z ziołem i korzeniem. Niewinnie wyglądająca mikstura."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Oddech głębokiego lasu. Rozum staje się ostry jak nóż rzeźnika."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("ability"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(ABILITY_INTELLIGENCE));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(60));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Inteligencji, 1 godzina"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Grzyb + Zioło + Korzeń"));
    jList = JsonArrayInsert(jList, jR);

    // ---- 8: Proch z Kości (nekromanckie danie) --------------------
    jR   = JsonObject();
    jIng = JsonArray();
    jIng = JsonArrayInsert(jIng, JsonString("cook_bone"));
    jIng = JsonArrayInsert(jIng, JsonString("cook_mushroom"));
    jR = JsonObjectSet(jR, "id",          JsonInt(8));
    jR = JsonObjectSet(jR, "name",        JsonString("Proch z Kości"));
    jR = JsonObjectSet(jR, "desc",        JsonString("Spalone kości rozdrobnione z grzybem. Rytualne pożywienie nekromantów i złodziei grobów."));
    jR = JsonObjectSet(jR, "flavor",      JsonString("Pył i grzyb. Ciało oswaja się ze śmiercią i przestaje jej słuchać."));
    jR = JsonObjectSet(jR, "ingredients", jIng);
    jR = JsonObjectSet(jR, "eff_type",    JsonString("saves"));
    jR = JsonObjectSet(jR, "eff_sub",     JsonInt(SAVING_THROW_WILL));
    jR = JsonObjectSet(jR, "eff_amount",  JsonInt(2));
    jR = JsonObjectSet(jR, "eff_dur_min", JsonInt(90));
    jR = JsonObjectSet(jR, "eff_label",   JsonString("+2 Woli, 90 minut"));
    jR = JsonObjectSet(jR, "ing_label",   JsonString("Kości + Grzyb"));
    jList = JsonArrayInsert(jList, jR);

    return jList;
}

// ----------------------------------------------------------------
// Recipe lookup helpers
// ----------------------------------------------------------------

// Checks whether two multisets of ingredient tags are equal.
// jSlotTags  — JsonArray of tag strings from filled slots
// jRecipeIng — JsonArray of tag strings from recipe definition
int CookIngredientsMatch(json jSlotTags, json jRecipeIng)
{
    int nSlot = JsonGetLength(jSlotTags);
    int nRec  = JsonGetLength(jRecipeIng);
    if(nSlot != nRec) return FALSE;

    int i, j;
    for(i = 0; i < nRec; i++)
    {
        string sTag = JsonGetString(JsonArrayGet(jRecipeIng, i));
        int nExpected = 0;
        for(j = 0; j < nRec; j++)
            if(JsonGetString(JsonArrayGet(jRecipeIng, j)) == sTag) nExpected++;
        int nActual = 0;
        for(j = 0; j < nSlot; j++)
            if(JsonGetString(JsonArrayGet(jSlotTags, j)) == sTag) nActual++;
        if(nActual != nExpected) return FALSE;
    }
    return TRUE;
}

// Returns recipe id of matching recipe, or -1 if no match.
int CookGetMatchedRecipeId(object oPC)
{
    json jSlots = GetLocalJson(oPC, COOK_LVAR_SLOTS);
    json jTags  = JsonArray();
    int i;
    for(i = 0; i < COOK_MAX_SLOTS; i++)
    {
        json jSlot = JsonArrayGet(jSlots, i);
        if(JsonGetType(jSlot) == JSON_TYPE_NULL) continue;
        jTags = JsonArrayInsert(jTags, JsonObjectGet(jSlot, "tag"));
    }

    json jRecipes = CookGetAllRecipes();
    int nCount = JsonGetLength(jRecipes);
    for(i = 0; i < nCount; i++)
    {
        json jR = JsonArrayGet(jRecipes, i);
        if(CookIngredientsMatch(jTags, JsonObjectGet(jR, "ingredients")))
            return JsonGetInt(JsonObjectGet(jR, "id"));
    }
    return -1;
}

// Returns recipe json object by id, or JsonNull.
json CookGetRecipeById(int nId)
{
    json jRecipes = CookGetAllRecipes();
    int i;
    for(i = 0; i < JsonGetLength(jRecipes); i++)
    {
        json jR = JsonArrayGet(jRecipes, i);
        if(JsonGetInt(JsonObjectGet(jR, "id")) == nId) return jR;
    }
    return JsonNull();
}
