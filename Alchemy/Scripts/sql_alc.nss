#include "lib_alc_def"

// Global (campaign db "alchemy"): alc_ingredients, alc_recipes.
// Per character (.bic): alc_book, alc_known, alc_meta.

void AlcSeedIngredient(string sResRef, string sName, int nVit, int nVen, int nEmb, int nShd, int nVol)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR IGNORE INTO alc_ingredients (resref, name, vit, ven, emb, shd, vol) " +
        "VALUES (@r, @n, @v, @e, @m, @s, @o)");
    SqlBindString(q, "@r", sResRef);
    SqlBindString(q, "@n", sName);
    SqlBindInt(q, "@v", nVit);
    SqlBindInt(q, "@e", nVen);
    SqlBindInt(q, "@m", nEmb);
    SqlBindInt(q, "@s", nShd);
    SqlBindInt(q, "@o", nVol);
    SqlStep(q);
}

void AlcSeedRecipe(int nId, string sName, int nVit, int nVen, int nEmb, int nShd, int nTol,
                   int nHeatMin, int nHeatMax, int nTier, string sProduct, string sHint)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR IGNORE INTO alc_recipes (id, name, vit, ven, emb, shd, tol, heat_min, heat_max, tier, product, hint) " +
        "VALUES (@id, @n, @v, @e, @m, @s, @t, @h1, @h2, @tr, @p, @hint)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@n", sName);
    SqlBindInt(q, "@v", nVit);
    SqlBindInt(q, "@e", nVen);
    SqlBindInt(q, "@m", nEmb);
    SqlBindInt(q, "@s", nShd);
    SqlBindInt(q, "@t", nTol);
    SqlBindInt(q, "@h1", nHeatMin);
    SqlBindInt(q, "@h2", nHeatMax);
    SqlBindInt(q, "@tr", nTier);
    SqlBindString(q, "@p", sProduct);
    SqlBindString(q, "@hint", sHint);
    SqlStep(q);
}

void AlcCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_ingredients (resref TEXT PRIMARY KEY, name TEXT DEFAULT '', " +
        "vit INTEGER DEFAULT 0, ven INTEGER DEFAULT 0, emb INTEGER DEFAULT 0, shd INTEGER DEFAULT 0, vol INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_recipes (id INTEGER PRIMARY KEY, name TEXT DEFAULT '', " +
        "vit INTEGER DEFAULT 0, ven INTEGER DEFAULT 0, emb INTEGER DEFAULT 0, shd INTEGER DEFAULT 0, " +
        "tol INTEGER DEFAULT 3, heat_min INTEGER DEFAULT 0, heat_max INTEGER DEFAULT 100, " +
        "tier INTEGER DEFAULT 1, product TEXT DEFAULT '', hint TEXT DEFAULT '')");
    SqlStep(q);

    AlcSeedIngredient("alc_nightshade",  "Pokrzyk Wilczej Jagody", 0, 6, 0, 3, 4);
    AlcSeedIngredient("alc_bloodmoss",   "Krwawy Mech",            6, 0, 2, 0, 1);
    AlcSeedIngredient("alc_ashroot",     "Popielny Korzen",        1, 0, 6, 2, 3);
    AlcSeedIngredient("alc_gravemold",   "Cmentarna Plesn",        0, 2, 0, 6, 2);
    AlcSeedIngredient("alc_spiderfang",  "Kiel Pajaka Jaskiniowego", 0, 7, 1, 1, 3);
    AlcSeedIngredient("alc_embercap",    "Zarzacy Kapelusz",       0, 0, 7, 0, 5);
    AlcSeedIngredient("alc_wraithdust",  "Proch Upiora",           0, 1, 0, 8, 4);
    AlcSeedIngredient("alc_trollsweat",  "Pot Trolla",             7, 1, 0, 0, 1);
    AlcSeedIngredient("alc_sulfur",      "Siarka Kopalna",         0, 2, 5, 1, 6);
    AlcSeedIngredient("alc_saintsalt",   "Sol Swietych",           4, 0, 0, 0, 0);
    AlcSeedIngredient("alc_ravenbone",   "Kosc Kruka",             1, 0, 1, 5, 1);
    AlcSeedIngredient("alc_dragonscale", "Luska Smoczka",          2, 0, 6, 2, 2);

    AlcSeedRecipe(1, "Wywar Krzepy",       12, 0, 0,  0, 4, 20, 45, 1, "alc_p_heal",
        "Krew i zycie, ogien ledwie tlacy sie pod tyglem.");
    AlcSeedRecipe(2, "Plyn Czarnej Zmii",   0, 13, 0, 2, 4, 30, 55, 1, "alc_p_venom",
        "Jad, tylko jad, i odrobina mroku.");
    AlcSeedRecipe(3, "Ognista Esencja",     0, 0, 12, 2, 4, 60, 85, 2, "alc_p_fire",
        "Zar, ktory musi sie rozjarzyc do bialosci.");
    AlcSeedRecipe(4, "Mgla Cienia",         0, 2, 0, 14, 4, 25, 50, 2, "alc_p_shadow",
        "Cien gestszy od smoly, nad chlodnym plomieniem.");
    AlcSeedRecipe(5, "Eliksir Trolla",     13, 2, 6,  1, 3, 45, 70, 3, "alc_p_regen",
        "Zycie z domieszka zaru i szczypta jadu.");
    AlcSeedRecipe(6, "Krew Upiora",         5, 1, 1, 12, 4, 50, 75, 4, "alc_p_wraith",
        "Smierc, ktora pamieta zycie.");
}

void AlcCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_book (recipe_id INTEGER PRIMARY KEY, brewed INTEGER DEFAULT 0, best_quality INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known (resref TEXT PRIMARY KEY)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_meta (k TEXT PRIMARY KEY, v INTEGER DEFAULT 0)");
    SqlStep(q);

    int bHasBest = FALSE;
    sqlquery qInfo = SqlPrepareQueryObject(oPC, "PRAGMA table_info(alc_book)");
    while(SqlStep(qInfo))
    {
        if(SqlGetString(qInfo, 1) == "best_quality") { bHasBest = TRUE; break; }
    }
    if(!bHasBest)
    {
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE alc_book ADD COLUMN best_quality INTEGER DEFAULT 0");
        SqlStep(q);
    }
}

json AlcRowToObject(sqlquery q)
{
    json j = JsonObject();
    j = JsonObjectSet(j, "name", JsonString(SqlGetString(q, 0)));
    j = JsonObjectSet(j, "ess",  JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArray(),
        JsonInt(SqlGetInt(q, 1))), JsonInt(SqlGetInt(q, 2))), JsonInt(SqlGetInt(q, 3))), JsonInt(SqlGetInt(q, 4))));
    j = JsonObjectSet(j, "vol",  JsonInt(SqlGetInt(q, 5)));
    return j;
}

json AlcGetIngredient(string sResRef)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT name, vit, ven, emb, shd, vol FROM alc_ingredients WHERE resref = @r");
    SqlBindString(q, "@r", sResRef);
    if(SqlStep(q)) return AlcRowToObject(q);
    return JsonNull();
}

json AlcGetRecipes()
{
    json jOut = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT id, name, vit, ven, emb, shd, tol, heat_min, heat_max, tier, product, hint FROM alc_recipes ORDER BY id");
    while(SqlStep(q))
    {
        json j = JsonObject();
        j = JsonObjectSet(j, "id",       JsonInt(SqlGetInt(q, 0)));
        j = JsonObjectSet(j, "name",     JsonString(SqlGetString(q, 1)));
        j = JsonObjectSet(j, "ess",      JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArrayInsert(JsonArray(),
            JsonInt(SqlGetInt(q, 2))), JsonInt(SqlGetInt(q, 3))), JsonInt(SqlGetInt(q, 4))), JsonInt(SqlGetInt(q, 5))));
        j = JsonObjectSet(j, "tol",      JsonInt(SqlGetInt(q, 6)));
        j = JsonObjectSet(j, "heat_min", JsonInt(SqlGetInt(q, 7)));
        j = JsonObjectSet(j, "heat_max", JsonInt(SqlGetInt(q, 8)));
        j = JsonObjectSet(j, "tier",     JsonInt(SqlGetInt(q, 9)));
        j = JsonObjectSet(j, "product",  JsonString(SqlGetString(q, 10)));
        j = JsonObjectSet(j, "hint",     JsonString(SqlGetString(q, 11)));
        jOut = JsonArrayInsert(jOut, j);
    }
    return jOut;
}

json AlcGetBook(object oPC)
{
    json jOut = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT recipe_id, brewed, best_quality FROM alc_book ORDER BY recipe_id");
    while(SqlStep(q))
    {
        json j = JsonObject();
        j = JsonObjectSet(j, "id",     JsonInt(SqlGetInt(q, 0)));
        j = JsonObjectSet(j, "brewed", JsonInt(SqlGetInt(q, 1)));
        j = JsonObjectSet(j, "best",   JsonInt(SqlGetInt(q, 2)));
        jOut = JsonArrayInsert(jOut, j);
    }
    return jOut;
}

int AlcRecipeKnown(object oPC, int nRecipeId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_book WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipeId);
    return SqlStep(q);
}

void AlcRecordBrew(object oPC, int nRecipeId, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_book (recipe_id, brewed, best_quality) VALUES (@id, 1, @q) " +
        "ON CONFLICT(recipe_id) DO UPDATE SET brewed = brewed + 1, " +
        "best_quality = MAX(best_quality, @q)");
    SqlBindInt(q, "@id", nRecipeId);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
}

int AlcIngredientKnown(object oPC, string sResRef)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_known WHERE resref = @r");
    SqlBindString(q, "@r", sResRef);
    return SqlStep(q);
}

void AlcMarkIngredientKnown(object oPC, string sResRef)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO alc_known (resref) VALUES (@r)");
    SqlBindString(q, "@r", sResRef);
    SqlStep(q);
}

int AlcGetXp(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT v FROM alc_meta WHERE k = 'xp'");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddXp(object oPC, int nXp)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_meta (k, v) VALUES ('xp', @x) ON CONFLICT(k) DO UPDATE SET v = v + @x");
    SqlBindInt(q, "@x", nXp);
    SqlStep(q);
}
