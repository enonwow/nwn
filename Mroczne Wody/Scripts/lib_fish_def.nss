// lib_fish_def.nss — constants, bind IDs, fish catalogue for the Mroczne Wody module
#include "lib_nui"
#include "sql_fish"

// ---- Window & script IDs ----

const string FISH_WINDOW      = "FISH_WINDOW";
const string FISH_EV_SCRIPT   = "lib_fish_ev";

// ---- Bind names ----

const string FISH_BIND_STATUS  = "fish_status";   // main status text
const string FISH_BIND_ZONE    = "fish_zone";      // zone label
const string FISH_BIND_CAUGHT  = "fish_caught";    // total caught count
const string FISH_BIND_BEST    = "fish_best";      // personal best string
const string FISH_BIND_SCENE   = "fish_scene";     // DrawList JSON for water canvas
const string FISH_BIND_CAST_EN = "fish_cast_en";   // cast button enabled
const string FISH_BIND_STRK_EN = "fish_strk_en";   // strike button enabled
const string FISH_WIN_GEOM     = "fish_win_geom";  // window geometry bind

// ---- Button IDs ----

const string FISH_BTN_CAST     = "fish_btn_cast";
const string FISH_BTN_STRIKE   = "fish_btn_strike";
const string FISH_BTN_CLOSE    = "fish_btn_close";

// ---- Local variables on PC ----

const string FISH_LVAR_STATE   = "FISH_STATE";     // int: current state
const string FISH_LVAR_ZONE    = "FISH_ZONE";      // int: zone type
const string FISH_LVAR_TIMER   = "FISH_TIMER_ID";  // int: incrementing ID guards stale DelayCommands

// ---- Fishing states ----

const int FISH_STATE_IDLE    = 0;
const int FISH_STATE_CAST    = 1;   // line in water, waiting for bite
const int FISH_STATE_BITE    = 2;   // fish is biting — 2.5 s window
const int FISH_STATE_MISSED  = 3;   // window expired
const int FISH_STATE_REEL    = 4;   // mid-reel resolve
const int FISH_STATE_RESULT  = 5;   // catch revealed, auto-resets

// ---- Zone types ----

const int FISH_ZONE_POND     = 1;
const int FISH_ZONE_RIVER    = 2;
const int FISH_ZONE_CURSED   = 3;
const int FISH_ZONE_SHADOW   = 4;

// ---- Local variable on fishing-spot placeables ----

const string FISH_LVAR_ZONE_TYPE = "FISH_ZONE_TYPE"; // int: set by DM to control fish table

// ---- Layout dimensions ----

const float FISH_WIN_W       = 540.0;
const float FISH_WIN_H       = 460.0;
const float FISH_CANVAS_H    = 260.0;  // height of water scene canvas

// ---- Fish rarity ----

const int FISH_RARITY_COMMON    = 1;
const int FISH_RARITY_UNCOMMON  = 2;
const int FISH_RARITY_RARE      = 3;
const int FISH_RARITY_LEGENDARY = 4;

// ---- Zone name in Polish ----

string FishZoneName(int nZone)
{
    switch(nZone)
    {
        case FISH_ZONE_POND:   return "Spokojny Staw";
        case FISH_ZONE_RIVER:  return "Nurt Rzeki";
        case FISH_ZONE_CURSED: return "Przeklęte Jezioro";
        case FISH_ZONE_SHADOW: return "Mroczna Sadzawka";
    }
    return "Nieznane Wody";
}

// ---- Fish catalogue ----
// Each entry: {id, name, desc, weight_min, weight_max, rarity, zone_flags,
//              food_hp, is_corrupted, item_resref}
//
// zone_flags bitmask: 1=pond  2=river  4=cursed  8=shadow
// food_hp: HP healed when item eaten (negative = damage); 0 = not food
// is_corrupted: 1 = causes CON drain on eat
// item_resref: vanilla NWN base item used to create the physical catch

json FishBuildCatalogue()
{
    json jT = JsonArray();
    json jF;

    // ---- Common (rarity 1) ----

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(1));
    jF = JsonObjectSet(jF, "name",       JsonString("Płoć"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Pospolita ryba, śmierdząca jak grób przy wilgoci."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(10));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(60));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_COMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(15));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(2));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(2));
    jF = JsonObjectSet(jF, "name",       JsonString("Okoń"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Kolczasty drapieżnik o pomarańczowych paskach. Patrzy z pogardą."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(20));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(90));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_COMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(15));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(3));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(3));
    jF = JsonObjectSet(jF, "name",       JsonString("Leszcz"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Płaski jak deska trumny. Smakuje jak nasiąknięte błoto."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(50));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(300));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_COMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(7));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(4));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    // ---- Uncommon (rarity 2) ----

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(4));
    jF = JsonObjectSet(jF, "name",       JsonString("Szczupak"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Zęby jak sztychy sztyletu. Żeruje na wszystkim, co płynie."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(100));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(800));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_UNCOMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(7));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(6));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(5));
    jF = JsonObjectSet(jF, "name",       JsonString("Sum"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Bezoka bestia z wąsami jak liny powieszonego."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(300));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(2000));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_UNCOMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(5));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(8));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(6));
    jF = JsonObjectSet(jF, "name",       JsonString("Pstrąg Górski"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Wyśmienite mięso, rzadkie jak uczciwy karczmarz."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(50));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(400));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_UNCOMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(2));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(10));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(7));
    jF = JsonObjectSet(jF, "name",       JsonString("Zatruty Sum"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Skóra rozkłada się przy dotyku. Ciągnie ciemność za sobą."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(200));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(1200));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_UNCOMMON));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(4));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(-3));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(1));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    // ---- Rare (rarity 3) ----

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(8));
    jF = JsonObjectSet(jF, "name",       JsonString("Łosoś Popiołu"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Srebrny, łuski zimne jak popiół. Żeruje na martwej wodzie."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(400));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(1500));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_RARE));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(2));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(15));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(9));
    jF = JsonObjectSet(jF, "name",       JsonString("Karp Nocy"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Czarny jak smoła, łuski chłodne jak grób. Coś w nim stuka."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(200));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(900));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_RARE));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(4));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(12));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(10));
    jF = JsonObjectSet(jF, "name",       JsonString("Węgorz Błędny"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Skręca się jakby uciekał od własnego cienia."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(100));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(600));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_RARE));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(12));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(10));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(11));
    jF = JsonObjectSet(jF, "name",       JsonString("Żyjące Oko"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Nie ryba. Jedno wielkie oko obserwuje cię z wnętrza."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(5));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(20));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_RARE));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(8));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(0));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(1));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    // ---- Legendary (rarity 4) ----

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(12));
    jF = JsonObjectSet(jF, "name",       JsonString("Srebrzysty Duch"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Półprzezroczysty. Przesuwa się między warstwami rzeczywistości."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(1));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(10));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_LEGENDARY));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(8));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(20));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    jF = JsonObject();
    jF = JsonObjectSet(jF, "id",         JsonInt(13));
    jF = JsonObjectSet(jF, "name",       JsonString("Rekin Czarnych Wód"));
    jF = JsonObjectSet(jF, "desc",       JsonString("Stworzenie, które powinno być niemożliwe. Ciągnie łódź za sobą we śnie."));
    jF = JsonObjectSet(jF, "weight_min", JsonInt(5000));
    jF = JsonObjectSet(jF, "weight_max", JsonInt(20000));
    jF = JsonObjectSet(jF, "rarity",     JsonInt(FISH_RARITY_LEGENDARY));
    jF = JsonObjectSet(jF, "zone_flags", JsonInt(4));
    jF = JsonObjectSet(jF, "food_hp",    JsonInt(25));
    jF = JsonObjectSet(jF, "is_corrupted", JsonInt(0));
    jF = JsonObjectSet(jF, "item_resref",  JsonString("nw_it_food001"));
    jT = JsonArrayInsert(jT, jF);

    return jT;
}

// Returns fish entries eligible for a given zone (zone_flags & (1 << (nZone-1))).
json FishGetZoneTable(int nZone)
{
    int nBit = 1 << (nZone - 1);
    json jAll = FishBuildCatalogue();
    json jOut = JsonArray();
    int nCount = JsonGetLength(jAll);
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jF = JsonArrayGet(jAll, i);
        int nFlags = JsonGetInt(JsonObjectGet(jF, "zone_flags"));
        if(nFlags & nBit)
            jOut = JsonArrayInsert(jOut, jF);
    }
    return jOut;
}
