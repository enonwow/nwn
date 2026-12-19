#include "lib_alc_def"

void AlcCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS alc_reagents (tag TEXT PRIMARY KEY, name TEXT NOT NULL, sulfur INTEGER DEFAULT 0, mercury INTEGER DEFAULT 0, blood INTEGER DEFAULT 0, ash INTEGER DEFAULT 0, toxicity INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS alc_recipes (id INTEGER PRIMARY KEY, name TEXT NOT NULL, resref TEXT NOT NULL, sulfur INTEGER DEFAULT 0, mercury INTEGER DEFAULT 0, blood INTEGER DEFAULT 0, ash INTEGER DEFAULT 0, heat_lo INTEGER DEFAULT 40, heat_hi INTEGER DEFAULT 60, xp INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "CREATE UNIQUE INDEX IF NOT EXISTS idx_alc_recipe_vec ON alc_recipes (sulfur, mercury, blood, ash)");
    SqlStep(q);
}

void AlcSeedReagent(string sTag, string sName, int nS, int nR, int nB, int nA, int nTox)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "INSERT OR IGNORE INTO alc_reagents (tag, name, sulfur, mercury, blood, ash, toxicity) VALUES (@tag, @name, @s, @r, @b, @a, @t)");
    SqlBindString(q, "@tag", sTag);
    SqlBindString(q, "@name", sName);
    SqlBindInt(q, "@s", nS);
    SqlBindInt(q, "@r", nR);
    SqlBindInt(q, "@b", nB);
    SqlBindInt(q, "@a", nA);
    SqlBindInt(q, "@t", nTox);
    SqlStep(q);
}

void AlcSeedRecipe(int nId, string sName, string sResref, int nS, int nR, int nB, int nA, int nLo, int nHi, int nXp)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "INSERT OR IGNORE INTO alc_recipes (id, name, resref, sulfur, mercury, blood, ash, heat_lo, heat_hi, xp) VALUES (@id, @name, @res, @s, @r, @b, @a, @lo, @hi, @xp)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@name", sName);
    SqlBindString(q, "@res", sResref);
    SqlBindInt(q, "@s", nS);
    SqlBindInt(q, "@r", nR);
    SqlBindInt(q, "@b", nB);
    SqlBindInt(q, "@a", nA);
    SqlBindInt(q, "@lo", nLo);
    SqlBindInt(q, "@hi", nHi);
    SqlBindInt(q, "@xp", nXp);
    SqlStep(q);
}

void AlcSeedDefaults()
{
    AlcSeedReagent("ALC_R_BLOODMOSS",   "Krwawy Mech",        0, 0, 2, 0, 0);
    AlcSeedReagent("ALC_R_GRAVEASH",    "Popiół Grobowy",     0, 0, 0, 2, 0);
    AlcSeedReagent("ALC_R_BRIMSTONE",   "Siarka Piekielna",   2, 0, 0, 0, 1);
    AlcSeedReagent("ALC_R_QUICKSILVER", "Rtęć Alchemiczna",   0, 2, 0, 0, 2);
    AlcSeedReagent("ALC_R_NIGHTSHADE",  "Wilcza Jagoda",      1, 0, 1, 1, 3);
    AlcSeedReagent("ALC_R_WRAITHDUST",  "Pył Zjawy",          0, 1, 0, 2, 1);
    AlcSeedReagent("ALC_R_TROLLBLOOD",  "Krew Trolla",        1, 0, 2, 0, 1);
    AlcSeedReagent("ALC_R_BONEMARROW",  "Szpik Kostny",       0, 1, 1, 1, 0);

    AlcSeedRecipe(1, "Wywar Krwawego Mchu",    "nw_it_mpotion001", 0, 0, 4, 0, 40, 60, 40);
    AlcSeedRecipe(2, "Kadzidło Grobowe",       "nw_it_mpotion002", 0, 0, 2, 2, 50, 70, 70);
    AlcSeedRecipe(3, "Eliksir Żaru",           "nw_it_mpotion003", 3, 0, 2, 0, 65, 85, 110);
    AlcSeedRecipe(4, "Esencja Trolla",         "nw_it_mpotion004", 3, 1, 3, 1, 70, 90, 180);
}

void AlcCreatePcTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known (recipe_id INTEGER PRIMARY KEY, discovered_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_stats (stat TEXT PRIMARY KEY, value INTEGER DEFAULT 0)");
    SqlStep(q);
}

json AlcLoadReagentCache()
{
    json jCache = JsonObject();
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT tag, name, sulfur, mercury, blood, ash, toxicity FROM alc_reagents");
    while(SqlStep(q))
    {
        json jR = JsonObject();
        jR = JsonObjectSet(jR, "name", JsonString(SqlGetString(q, 1)));
        jR = JsonObjectSet(jR, "s", JsonInt(SqlGetInt(q, 2)));
        jR = JsonObjectSet(jR, "r", JsonInt(SqlGetInt(q, 3)));
        jR = JsonObjectSet(jR, "b", JsonInt(SqlGetInt(q, 4)));
        jR = JsonObjectSet(jR, "a", JsonInt(SqlGetInt(q, 5)));
        jR = JsonObjectSet(jR, "t", JsonInt(SqlGetInt(q, 6)));
        jCache = JsonObjectSet(jCache, SqlGetString(q, 0), jR);
    }
    return jCache;
}

json AlcFindRecipeByVector(int nS, int nR, int nB, int nA)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT id, name, resref, heat_lo, heat_hi, xp FROM alc_recipes WHERE sulfur = @s AND mercury = @r AND blood = @b AND ash = @a");
    SqlBindInt(q, "@s", nS);
    SqlBindInt(q, "@r", nR);
    SqlBindInt(q, "@b", nB);
    SqlBindInt(q, "@a", nA);
    if(!SqlStep(q)) return JsonNull();

    json jRec = JsonObject();
    jRec = JsonObjectSet(jRec, "id", JsonInt(SqlGetInt(q, 0)));
    jRec = JsonObjectSet(jRec, "name", JsonString(SqlGetString(q, 1)));
    jRec = JsonObjectSet(jRec, "resref", JsonString(SqlGetString(q, 2)));
    jRec = JsonObjectSet(jRec, "lo", JsonInt(SqlGetInt(q, 3)));
    jRec = JsonObjectSet(jRec, "hi", JsonInt(SqlGetInt(q, 4)));
    jRec = JsonObjectSet(jRec, "xp", JsonInt(SqlGetInt(q, 5)));
    return jRec;
}

json AlcGetRecipeById(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_CAMPAIGN,
        "SELECT id, name, resref, heat_lo, heat_hi, xp, sulfur, mercury, blood, ash FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();

    json jRec = JsonObject();
    jRec = JsonObjectSet(jRec, "id", JsonInt(SqlGetInt(q, 0)));
    jRec = JsonObjectSet(jRec, "name", JsonString(SqlGetString(q, 1)));
    jRec = JsonObjectSet(jRec, "resref", JsonString(SqlGetString(q, 2)));
    jRec = JsonObjectSet(jRec, "lo", JsonInt(SqlGetInt(q, 3)));
    jRec = JsonObjectSet(jRec, "hi", JsonInt(SqlGetInt(q, 4)));
    jRec = JsonObjectSet(jRec, "xp", JsonInt(SqlGetInt(q, 5)));
    jRec = JsonObjectSet(jRec, "s", JsonInt(SqlGetInt(q, 6)));
    jRec = JsonObjectSet(jRec, "r", JsonInt(SqlGetInt(q, 7)));
    jRec = JsonObjectSet(jRec, "b", JsonInt(SqlGetInt(q, 8)));
    jRec = JsonObjectSet(jRec, "a", JsonInt(SqlGetInt(q, 9)));
    return jRec;
}

int AlcIsRecipeKnown(object oPC, int nRecipeId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipeId);
    return SqlStep(q);
}

void AlcLearnRecipe(object oPC, int nRecipeId)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_known (recipe_id, discovered_at) VALUES (@id, strftime('%s','now'))");
    SqlBindInt(q, "@id", nRecipeId);
    SqlStep(q);
}

json AlcGetKnownRecipeIds(object oPC)
{
    json jIds = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT recipe_id FROM alc_known ORDER BY discovered_at, recipe_id");
    while(SqlStep(q))
        jIds = JsonArrayInsert(jIds, JsonInt(SqlGetInt(q, 0)));
    return jIds;
}

int AlcGetStat(object oPC, string sStat)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT value FROM alc_stats WHERE stat = @stat");
    SqlBindString(q, "@stat", sStat);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddStat(object oPC, string sStat, int nDelta)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_stats (stat, value) VALUES (@stat, @d) ON CONFLICT(stat) DO UPDATE SET value = value + @d");
    SqlBindString(q, "@stat", sStat);
    SqlBindInt(q, "@d", nDelta);
    SqlStep(q);
}
