// Alchemy - persistence. Per-character data lives in the PC's own database,
// the global "first discoverer" ledger in campaign DB "alc".

const string ALC_DB = "alc";

void AlcCreateTablesObject(object oPC)
{
    sqlquery q;

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_char ("
        + "id INTEGER PRIMARY KEY CHECK (id = 1), "
        + "xp INTEGER DEFAULT 0, "
        + "tox INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_char (id) VALUES (1)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_known ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "best_q INTEGER DEFAULT 0, "
        + "brewed INTEGER DEFAULT 0, "
        + "found_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

void AlcCreateTablesCampaign()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_firsts ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "finder_name TEXT DEFAULT '', "
        + "found_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

int AlcSqlGetXp(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT xp FROM alc_char WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSqlAddXp(object oPC, int nAmount)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_char SET xp = xp + @a WHERE id = 1");
    SqlBindInt(q, "@a", nAmount);
    SqlStep(q);
}

int AlcSqlGetTox(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT tox FROM alc_char WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSqlSetTox(object oPC, int nTox)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_char SET tox = @t WHERE id = 1");
    SqlBindInt(q, "@t", nTox);
    SqlStep(q);
}

// -1 when the recipe is not in the grimoire yet.
int AlcSqlGetBestQuality(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT best_q FROM alc_known WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return -1;
}

int AlcSqlGetBrewed(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT brewed FROM alc_known WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcSqlLearn(object oPC, int nRecipe)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_known (recipe_id, found_at) "
        + "VALUES (@r, strftime('%s','now'))");
    SqlBindInt(q, "@r", nRecipe);
    SqlStep(q);
}

void AlcSqlRecordBrew(object oPC, int nRecipe, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_known SET brewed = brewed + 1, "
        + "best_q = MAX(best_q, @q) WHERE recipe_id = @r");
    SqlBindInt(q, "@q", nQuality);
    SqlBindInt(q, "@r", nRecipe);
    SqlStep(q);
}

// TRUE only for the first character on the server to ever find the recipe.
int AlcSqlClaimFirst(int nRecipe, string sName)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT 1 FROM alc_firsts WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return FALSE;

    q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR IGNORE INTO alc_firsts (recipe_id, finder_name, found_at) "
        + "VALUES (@r, @n, strftime('%s','now'))");
    SqlBindInt(q, "@r", nRecipe);
    SqlBindString(q, "@n", sName);
    SqlStep(q);
    return TRUE;
}

string AlcSqlGetFirstFinder(int nRecipe)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT finder_name FROM alc_firsts WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRecipe);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "";
}
