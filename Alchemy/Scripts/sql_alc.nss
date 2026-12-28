// Tygiel Alchemika - persistence.
// Per-character state lives in the player's own database (SqlPrepareQueryObject),
// world-first discoveries live in the campaign database "alc".

const string ALC_DB = "alc";

int AlcGetNowSeconds()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT CAST(strftime('%s','now') AS INTEGER)");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcCreateWorldTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_world_discovery ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "discoverer TEXT DEFAULT '', "
        + "discovered_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

void AlcEnsureColumn(object oPC, string sTable, string sColumn, string sDef)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT COUNT(*) FROM pragma_table_info('" + sTable + "') "
        + "WHERE name = @c");
    SqlBindString(q, "@c", sColumn);
    if(SqlStep(q) && SqlGetInt(q, 0) > 0) return;

    q = SqlPrepareQueryObject(oPC,
        "ALTER TABLE " + sTable + " ADD COLUMN " + sColumn + " " + sDef);
    SqlStep(q);
}

void AlcCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_char ("
        + "id INTEGER PRIMARY KEY CHECK (id = 1), "
        + "brews_ok INTEGER DEFAULT 0, "
        + "tox_base INTEGER DEFAULT 0)");
    SqlStep(q);

    AlcEnsureColumn(oPC, "alc_char", "brews_failed", "INTEGER DEFAULT 0");
    AlcEnsureColumn(oPC, "alc_char", "tox_ts", "INTEGER DEFAULT 0");

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "best_quality INTEGER DEFAULT 0, "
        + "times_brewed INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_char (id) VALUES (1)");
    SqlStep(q);
}

int AlcGetBrewsOk(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT brews_ok FROM alc_char WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcCountBrew(object oPC, int bSuccess)
{
    string sCol = "brews_failed";
    if(bSuccess) sCol = "brews_ok";
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_char SET " + sCol + " = " + sCol + " + 1 WHERE id = 1");
    SqlStep(q);
}

int AlcGetBrewsFailed(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT brews_failed FROM alc_char WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Toxicity decays linearly with wall-clock time, so only base + timestamp are stored.
int AlcGetToxicity(object oPC, int nDecayS)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT tox_base, tox_ts FROM alc_char WHERE id = 1");
    if(!SqlStep(q)) return 0;
    int nBase = SqlGetInt(q, 0);
    int nTs   = SqlGetInt(q, 1);
    if(nBase <= 0) return 0;
    int nLeft = nBase - (AlcGetNowSeconds() - nTs) / nDecayS;
    if(nLeft < 0) nLeft = 0;
    return nLeft;
}

void AlcSetToxicity(object oPC, int nValue)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_char SET tox_base = @v, tox_ts = @t WHERE id = 1");
    SqlBindInt(q, "@v", nValue);
    SqlBindInt(q, "@t", AlcGetNowSeconds());
    SqlStep(q);
}

int AlcIsKnown(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT 1 FROM alc_known WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    return SqlStep(q);
}

int AlcGetBestQuality(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT best_quality FROM alc_known WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns TRUE when the recipe was unknown before this call.
int AlcRecordBrew(object oPC, int nRecipe, int nQuality)
{
    int bNew = !AlcIsKnown(oPC, nRecipe);

    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_known (recipe_id, best_quality, times_brewed) "
        + "VALUES (@r, @q, 1) "
        + "ON CONFLICT(recipe_id) DO UPDATE SET "
        + "times_brewed = times_brewed + 1, "
        + "best_quality = MAX(best_quality, @q)");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
    return bNew;
}

void AlcWorldRecordDiscovery(int nRecipe, string sName)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR IGNORE INTO alc_world_discovery "
        + "(recipe_id, discoverer, discovered_at) "
        + "VALUES (@r, @n, strftime('%s','now'))");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindString(q, "@n", sName);
    SqlStep(q);
}

string AlcWorldDiscoverer(int nRecipe)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT discoverer FROM alc_world_discovery WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "";
}
