void AlcCreateTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known (recipe_id INTEGER PRIMARY KEY, brewed INTEGER DEFAULT 0, best_quality INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_meta (k TEXT PRIMARY KEY, v INTEGER DEFAULT 0)");
    SqlStep(q);
}

int AlcGetMeta(object oPC, string sKey)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT v FROM alc_meta WHERE k = @k");
    SqlBindString(q, "@k", sKey);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSetMeta(object oPC, string sKey, int nVal)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_meta (k, v) VALUES (@k, @v) ON CONFLICT(k) DO UPDATE SET v = @v");
    SqlBindString(q, "@k", sKey);
    SqlBindInt(q, "@v", nVal);
    SqlStep(q);
}

int AlcIsKnown(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipe);
    return SqlStep(q);
}

int AlcGetBrewed(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT brewed FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipe);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcGetBestQuality(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT best_quality FROM alc_known WHERE recipe_id = @id");
    SqlBindInt(q, "@id", nRecipe);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcRecordBrew(object oPC, int nRecipe, int nQuality)
{
    int bNew = !AlcIsKnown(oPC, nRecipe);
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_known (recipe_id, brewed, best_quality) VALUES (@id, 1, @q) "
        "ON CONFLICT(recipe_id) DO UPDATE SET brewed = brewed + 1, best_quality = MAX(best_quality, @q)");
    SqlBindInt(q, "@id", nRecipe);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
    return bNew;
}
