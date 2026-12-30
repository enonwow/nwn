// Global data (ingredients, recipes) lives in the campaign DB "alchemy".
// Per-character knowledge lives on the PC's .bic via SqlPrepareQueryObject.

struct AlcEssence
{
    int nVit;
    int nVen;
    int nIgn;
    int nUmb;
    int nFound;
};

const string ALC_CAMPAIGN = "alchemy";

void AlcSeedIngredient(string sResref, string sName, int nVit, int nVen, int nIgn, int nUmb)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "INSERT OR REPLACE INTO alc_ingredients (resref, name, vitae, venenum, ignis, umbra) VALUES (@r, @n, @v, @ve, @i, @u)");
    SqlBindString(q, "@r", sResref);
    SqlBindString(q, "@n", sName);
    SqlBindInt(q, "@v", nVit);
    SqlBindInt(q, "@ve", nVen);
    SqlBindInt(q, "@i", nIgn);
    SqlBindInt(q, "@u", nUmb);
    SqlStep(q);
}

void AlcSeedRecipe(int nId, string sName, int nVit, int nVen, int nIgn, int nUmb, int nHeat, int nTier, int nYield, string sResult, string sFlavor)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "INSERT OR REPLACE INTO alc_recipes (id, name, vitae, venenum, ignis, umbra, heat, tier, yield, result_resref, flavor) " +
        "VALUES (@id, @n, @v, @ve, @i, @u, @h, @t, @y, @rr, @f)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@n", sName);
    SqlBindInt(q, "@v", nVit);
    SqlBindInt(q, "@ve", nVen);
    SqlBindInt(q, "@i", nIgn);
    SqlBindInt(q, "@u", nUmb);
    SqlBindInt(q, "@h", nHeat);
    SqlBindInt(q, "@t", nTier);
    SqlBindInt(q, "@y", nYield);
    SqlBindString(q, "@rr", sResult);
    SqlBindString(q, "@f", sFlavor);
    SqlStep(q);
}

void AlcCreateGlobalTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS alc_ingredients (" +
        "resref TEXT PRIMARY KEY, name TEXT NOT NULL DEFAULT '', " +
        "vitae INTEGER NOT NULL DEFAULT 0, venenum INTEGER NOT NULL DEFAULT 0, " +
        "ignis INTEGER NOT NULL DEFAULT 0, umbra INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS alc_recipes (" +
        "id INTEGER PRIMARY KEY, name TEXT NOT NULL DEFAULT '', " +
        "vitae INTEGER NOT NULL DEFAULT 0, venenum INTEGER NOT NULL DEFAULT 0, " +
        "ignis INTEGER NOT NULL DEFAULT 0, umbra INTEGER NOT NULL DEFAULT 0, " +
        "heat INTEGER NOT NULL DEFAULT 2, tier INTEGER NOT NULL DEFAULT 1, " +
        "yield INTEGER NOT NULL DEFAULT 1, result_resref TEXT NOT NULL DEFAULT '', " +
        "flavor TEXT NOT NULL DEFAULT '')");
    SqlStep(q);

    // Essence order: Krew (vitae), Jad (venenum), Żar (ignis), Cień (umbra).
    AlcSeedIngredient("alc_ing_bloodmoss",   "Krwawy mech",          2, 0, 0, 0);
    AlcSeedIngredient("alc_ing_silverleaf",  "Srebrnolist",          1, 1, 0, 0);
    AlcSeedIngredient("alc_ing_nightshade",  "Pokrzyk wilczej jagody", 0, 2, 0, 0);
    AlcSeedIngredient("alc_ing_widowvenom",  "Jad czarnej wdowy",    0, 3, 0, 0);
    AlcSeedIngredient("alc_ing_gravedust",   "Grobowy pył",     0, 0, 0, 2);
    AlcSeedIngredient("alc_ing_ravenfeather","Pióro kruka",     0, 0, 0, 3);
    AlcSeedIngredient("alc_ing_emberroot",   "Żarujący korzeń", 0, 0, 2, 0);
    AlcSeedIngredient("alc_ing_sulfur",      "Siarka",               0, 0, 3, 0);
    AlcSeedIngredient("alc_ing_ghoulfat",    "Tłuszcz ghula",   0, 1, 0, 1);
    AlcSeedIngredient("alc_ing_wyrmscale",   "Łuska smoczka",   1, 0, 1, 0);

    AlcSeedRecipe(1, "Krwawa Esencja",       4, 0, 0, 0, 1, 1, 1, "alc_pot_blood",
        "Gęsta, ciepła ciecz. Pachnie żelazem i przysięgą.");
    AlcSeedRecipe(2, "Antidotum Wdowy",      2, 2, 0, 0, 1, 1, 1, "alc_pot_antidote",
        "Gorzkie jak zdrada, lecz płuca znowu chcą oddychać.");
    AlcSeedRecipe(3, "Olej Płomienia",  0, 0, 4, 0, 3, 2, 1, "alc_oil_fire",
        "Ostrze wilgotne od ognia, który nie zna litości.");
    AlcSeedRecipe(4, "Trucizna Ostrza",      0, 5, 0, 0, 2, 2, 1, "alc_pot_venom",
        "Jedna kropla wystarczy, by cisza została w ranie na zawsze.");
    AlcSeedRecipe(5, "Wywar Cienia",         0, 0, 0, 4, 2, 2, 1, "alc_pot_shadow",
        "Płyn pije się jak noc — bez smaku i bez końca.");
    AlcSeedRecipe(6, "Eliksir Czuwania",     0, 0, 2, 2, 2, 2, 1, "alc_pot_vigil",
        "Sen odchodzi, ale to, co obserwuje cię z ciemności, też.");
    AlcSeedRecipe(7, "Wywar Grozy",          2, 0, 0, 3, 3, 3, 1, "alc_pot_dread",
        "Zmarli rozpoznają ten zapach. Pamiętaj, że oni też pamiętają.");
    AlcSeedRecipe(8, "Płynny Ogień Łowcy", 0, 3, 3, 0, 3, 3, 1, "alc_pot_wyrmfire",
        "Układ służył do polowania na smoki. Smoki już go nie potrzebują.");
}

void AlcCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known_ingredients (resref TEXT PRIMARY KEY)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known_recipes (recipe_id INTEGER PRIMARY KEY, learned_at INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_stats (stat TEXT PRIMARY KEY, val INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    int bHas = FALSE;
    sqlquery qInfo = SqlPrepareQueryObject(oPC, "PRAGMA table_info(alc_known_recipes)");
    while(SqlStep(qInfo))
    {
        if(SqlGetString(qInfo, 1) == "times_brewed") { bHas = TRUE; break; }
    }
    if(!bHas)
    {
        sqlquery qAlt = SqlPrepareQueryObject(oPC,
            "ALTER TABLE alc_known_recipes ADD COLUMN times_brewed INTEGER NOT NULL DEFAULT 0");
        SqlStep(qAlt);
    }
}

struct AlcEssence AlcGetIngredient(string sResref)
{
    struct AlcEssence e;
    e.nFound = FALSE;
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT vitae, venenum, ignis, umbra FROM alc_ingredients WHERE resref = @r");
    SqlBindString(q, "@r", sResref);
    if(SqlStep(q))
    {
        e.nVit = SqlGetInt(q, 0);
        e.nVen = SqlGetInt(q, 1);
        e.nIgn = SqlGetInt(q, 2);
        e.nUmb = SqlGetInt(q, 3);
        e.nFound = TRUE;
    }
    return e;
}

string AlcGetIngredientName(string sResref)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT name FROM alc_ingredients WHERE resref = @r");
    SqlBindString(q, "@r", sResref);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return sResref;
}

int AlcIsIngredientKnown(object oPC, string sResref)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT 1 FROM alc_known_ingredients WHERE resref = @r");
    SqlBindString(q, "@r", sResref);
    return SqlStep(q);
}

void AlcLearnIngredient(object oPC, string sResref)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_known_ingredients (resref) VALUES (@r)");
    SqlBindString(q, "@r", sResref);
    SqlStep(q);
}

int AlcIsRecipeKnown(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT 1 FROM alc_known_recipes WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipe);
    return SqlStep(q);
}

void AlcLearnRecipe(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_known_recipes (recipe_id, learned_at) VALUES (@id, strftime('%s','now'))");
    SqlBindInt(q, "@id", nRecipe);
    SqlStep(q);
}

void AlcBumpRecipe(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_known_recipes SET times_brewed = times_brewed + 1 WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipe);
    SqlStep(q);
}

int AlcGetStat(object oPC, string sStat)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT val FROM alc_stats WHERE stat = @s");
    SqlBindString(q, "@s", sStat);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddStat(object oPC, string sStat, int nDelta)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_stats (stat, val) VALUES (@s, @d) ON CONFLICT(stat) DO UPDATE SET val = val + @d");
    SqlBindString(q, "@s", sStat);
    SqlBindInt(q, "@d", nDelta);
    SqlStep(q);
}

json AlcGetRecipe(int nRecipe)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT id, name, vitae, venenum, ignis, umbra, heat, tier, yield, result_resref, flavor FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nRecipe);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "id",     JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "name",   JsonString(SqlGetString(q, 1)));
    j = JsonObjectSet(j, "vit",    JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "ven",    JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "ign",    JsonInt(SqlGetInt(q, 4)));
    j = JsonObjectSet(j, "umb",    JsonInt(SqlGetInt(q, 5)));
    j = JsonObjectSet(j, "heat",   JsonInt(SqlGetInt(q, 6)));
    j = JsonObjectSet(j, "tier",   JsonInt(SqlGetInt(q, 7)));
    j = JsonObjectSet(j, "yield",  JsonInt(SqlGetInt(q, 8)));
    j = JsonObjectSet(j, "result", JsonString(SqlGetString(q, 9)));
    j = JsonObjectSet(j, "flavor", JsonString(SqlGetString(q, 10)));
    return j;
}

// Closest recipe to the brewed mixture: dist = L1 distance of essence sums, heatdiff = signed (brewed - required).
json AlcFindClosestRecipe(struct AlcEssence eSum, int nHeat)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT id, ABS(vitae - @v) + ABS(venenum - @ve) + ABS(ignis - @i) + ABS(umbra - @u) AS dist, @h - heat " +
        "FROM alc_recipes ORDER BY dist ASC, ABS(@h - heat) ASC LIMIT 1");
    SqlBindInt(q, "@v", eSum.nVit);
    SqlBindInt(q, "@ve", eSum.nVen);
    SqlBindInt(q, "@i", eSum.nIgn);
    SqlBindInt(q, "@u", eSum.nUmb);
    SqlBindInt(q, "@h", nHeat);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "id",       JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "dist",     JsonInt(SqlGetInt(q, 1)));
    j = JsonObjectSet(j, "heatdiff", JsonInt(SqlGetInt(q, 2)));
    return j;
}

json AlcGetKnownRecipes(object oPC)
{
    json jIds = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT recipe_id, times_brewed FROM alc_known_recipes ORDER BY recipe_id");
    while(SqlStep(q))
    {
        json jEntry = JsonObject();
        jEntry = JsonObjectSet(jEntry, "id",    JsonInt(SqlGetInt(q, 0)));
        jEntry = JsonObjectSet(jEntry, "times", JsonInt(SqlGetInt(q, 1)));
        jIds = JsonArrayInsert(jIds, jEntry);
    }

    json jOut = JsonArray();
    int nCount = JsonGetLength(jIds);
    int i;
    for(i = 0; i < nCount; i++)
    {
        json jEntry = JsonArrayGet(jIds, i);
        json jRec = AlcGetRecipe(JsonGetInt(JsonObjectGet(jEntry, "id")));
        if(JsonGetType(jRec) == JSON_TYPE_NULL) continue;
        jRec = JsonObjectSet(jRec, "times", JsonObjectGet(jEntry, "times"));
        jOut = JsonArrayInsert(jOut, jRec);
    }
    return jOut;
}
