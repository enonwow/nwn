// SQL layer for the Campfire Cooking module.
// Uses campaign DB "cooking" so data persists across resets.

void CookCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "CREATE TABLE IF NOT EXISTS cook_discovered ("
        "  pc_uuid  TEXT NOT NULL,"
        "  recipe_id INTEGER NOT NULL,"
        "  PRIMARY KEY (pc_uuid, recipe_id)"
        ")");
    SqlStep(q);

    // Track total meals cooked per character (flavour / possible achievement hook)
    q = SqlPrepareQueryCampaign("cooking",
        "CREATE TABLE IF NOT EXISTS cook_stats ("
        "  pc_uuid   TEXT PRIMARY KEY,"
        "  char_name TEXT DEFAULT '',"
        "  meals_cooked INTEGER DEFAULT 0"
        ")");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Discovery
// ----------------------------------------------------------------

int CookHasDiscovered(object oPC, int nRecipeId)
{
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "SELECT 1 FROM cook_discovered WHERE pc_uuid = @uuid AND recipe_id = @id");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt   (q, "@id",   nRecipeId);
    return SqlStep(q);
}

void CookMarkDiscovered(object oPC, int nRecipeId)
{
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "INSERT OR IGNORE INTO cook_discovered (pc_uuid, recipe_id) VALUES (@uuid, @id)");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt   (q, "@id",   nRecipeId);
    SqlStep(q);
}

// Returns JsonArray of recipe ids (integers) discovered by this PC
json CookGetDiscoveredIds(object oPC)
{
    json jIds = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "SELECT recipe_id FROM cook_discovered WHERE pc_uuid = @uuid ORDER BY recipe_id");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    while(SqlStep(q))
        jIds = JsonArrayInsert(jIds, JsonInt(SqlGetInt(q, 0)));
    return jIds;
}

// ----------------------------------------------------------------
// Stats
// ----------------------------------------------------------------

void CookRecordMeal(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "INSERT INTO cook_stats (pc_uuid, char_name, meals_cooked) VALUES (@uuid, @name, 1)"
        " ON CONFLICT(pc_uuid) DO UPDATE SET meals_cooked = meals_cooked + 1, char_name = @name");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindString(q, "@name", GetName(oPC));
    SqlStep(q);
}

int CookGetMealsCooked(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("cooking",
        "SELECT meals_cooked FROM cook_stats WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
