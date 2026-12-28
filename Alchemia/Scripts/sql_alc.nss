#include "lib_alc_def"

const string ALC_DB = "alc";

void AlcCreateCampaignTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_recipes ("
        + "id INTEGER PRIMARY KEY, "
        + "name TEXT NOT NULL, "
        + "ingredients TEXT NOT NULL UNIQUE, "
        + "heat INTEGER NOT NULL, "
        + "tolerance INTEGER NOT NULL, "
        + "effect INTEGER NOT NULL, "
        + "potency INTEGER NOT NULL, "
        + "duration INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    int bHasLore = FALSE;
    sqlquery qInfo = SqlPrepareQueryCampaign(ALC_DB, "PRAGMA table_info(alc_recipes)");
    while(SqlStep(qInfo))
    {
        if(SqlGetString(qInfo, 1) == "lore") { bHasLore = TRUE; break; }
    }
    if(!bHasLore)
    {
        sqlquery qAlt = SqlPrepareQueryCampaign(ALC_DB,
            "ALTER TABLE alc_recipes ADD COLUMN lore TEXT DEFAULT ''");
        SqlStep(qAlt);
    }
}

void AlcSeedRecipe(int nId, string sName, string sIng, int nHeat, int nTol,
    int nEffect, int nPotency, int nDur, string sLore)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR REPLACE INTO alc_recipes "
        + "(id, name, ingredients, heat, tolerance, effect, potency, duration, lore) "
        + "VALUES (@id, @name, @ing, @heat, @tol, @eff, @pot, @dur, @lore)");
    SqlBindInt(q, "@id", nId);
    SqlBindString(q, "@name", sName);
    SqlBindString(q, "@ing", sIng);
    SqlBindInt(q, "@heat", nHeat);
    SqlBindInt(q, "@tol", nTol);
    SqlBindInt(q, "@eff", nEffect);
    SqlBindInt(q, "@pot", nPotency);
    SqlBindInt(q, "@dur", nDur);
    SqlBindString(q, "@lore", sLore);
    SqlStep(q);
}

void AlcSeedRecipes()
{
    AlcSeedRecipe(1, "Napar Żelaznej Skóry", "1,4", 40, 12, ALC_EFFECT_IRON_SKIN, 3, 180,
        "Skóra twardnieje jak garbowana kora, a ciało drętwieje od stóp po kark.");
    AlcSeedRecipe(2, "Eliksir Nocnego Wzroku", "0,3", 55, 10, ALC_EFFECT_NIGHT_EYE, 1, 600,
        "Źrenice rozlewają się w czerń. Mrok przestaje być przeszkodą — staje się domem.");
    AlcSeedRecipe(3, "Esencja Krwi", "4,5", 70, 10, ALC_EFFECT_BLOOD, 40, 0,
        "Gęsta, ciepła, pachnie żelazem. Rany zasklepiają się, jakby krew pamiętała drogę.");
    AlcSeedRecipe(4, "Antidotum Cmentarne", "0,1,2", 30, 14, ALC_EFFECT_ANTIDOTE, 1, 0,
        "Gorzka papka z popiołu i grobowego mchu. Wypłukuje z żył jad i zarazę.");
    AlcSeedRecipe(5, "Płynny Ogień", "0,3,5", 88, 6, ALC_EFFECT_FIRE, 4, 0,
        "Fiolka drży w dłoni. Rzucona, rozbija się w płomienną pożogę. Nie trzymaj jej zbyt długo.");
    AlcSeedRecipe(6, "Wywar Furii Grobu", "1,3,5", 75, 8, ALC_EFFECT_GRAVE_FURY, 4, 120,
        "Mięśnie nabrzmiewają siłą umarłych. Umysł płaci za to pustką.");
}

json AlcGetRecipe(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT name, ingredients, heat, tolerance, effect, potency, duration, lore "
        + "FROM alc_recipes WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json jRec = JsonObject();
    jRec = JsonObjectSet(jRec, "id", JsonInt(nId));
    jRec = JsonObjectSet(jRec, "name", JsonString(SqlGetString(q, 0)));
    jRec = JsonObjectSet(jRec, "ingredients", JsonString(SqlGetString(q, 1)));
    jRec = JsonObjectSet(jRec, "heat", JsonInt(SqlGetInt(q, 2)));
    jRec = JsonObjectSet(jRec, "tolerance", JsonInt(SqlGetInt(q, 3)));
    jRec = JsonObjectSet(jRec, "effect", JsonInt(SqlGetInt(q, 4)));
    jRec = JsonObjectSet(jRec, "potency", JsonInt(SqlGetInt(q, 5)));
    jRec = JsonObjectSet(jRec, "duration", JsonInt(SqlGetInt(q, 6)));
    jRec = JsonObjectSet(jRec, "lore", JsonString(SqlGetString(q, 7)));
    return jRec;
}

int AlcFindRecipeId(string sIngredients)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT id FROM alc_recipes WHERE ingredients = @ing");
    SqlBindString(q, "@ing", sIngredients);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcCountRecipes()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB, "SELECT COUNT(*) FROM alc_recipes");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcCreateObjectTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "learned_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_skill ("
        + "id INTEGER PRIMARY KEY CHECK (id = 1), "
        + "xp INTEGER DEFAULT 0, "
        + "brewed INTEGER DEFAULT 0, "
        + "ruined INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO alc_skill (id) VALUES (1)");
    SqlStep(q);
}

int AlcIsKnown(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT 1 FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nId);
    return SqlStep(q);
}

int AlcLearnRecipe(object oPC, int nId)
{
    if(AlcIsKnown(oPC, nId)) return FALSE;
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_known (recipe_id, learned_at) VALUES (@id, strftime('%s','now'))");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
    return TRUE;
}

json AlcGetKnownIds(object oPC)
{
    json jIds = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT recipe_id FROM alc_known ORDER BY recipe_id");
    while(SqlStep(q)) jIds = JsonArrayInsert(jIds, JsonInt(SqlGetInt(q, 0)));
    return jIds;
}

int AlcGetSkillXp(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT xp FROM alc_skill WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcGetSkillLevel(object oPC)
{
    int nLvl = 1 + AlcGetSkillXp(oPC) / ALC_SKILL_XP_PER_LEVEL;
    return nLvl > ALC_SKILL_MAX_LEVEL ? ALC_SKILL_MAX_LEVEL : nLvl;
}

void AlcAddSkill(object oPC, int nXp, int bSuccess)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_skill SET xp = xp + @xp, "
        + "brewed = brewed + @ok, ruined = ruined + @bad WHERE id = 1");
    SqlBindInt(q, "@xp", nXp);
    SqlBindInt(q, "@ok", bSuccess ? 1 : 0);
    SqlBindInt(q, "@bad", bSuccess ? 0 : 1);
    SqlStep(q);
}

int AlcGetBrewedCount(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT brewed FROM alc_skill WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcGetRuinedCount(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT ruined FROM alc_skill WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
