#include "lib_alc_def"

// Global (campaign "alc"): who first brewed a recipe on this server.
// Per character (object DB): skill, toxicity, recipe book, studied ingredients, vials.
const string ALC_DB = "alc";

void AlcCreateGlobalTables()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "CREATE TABLE IF NOT EXISTS alc_firsts ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "char_name TEXT DEFAULT '', "
        + "found_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

void AlcCreateTables(object oPC)
{
    sqlquery q;

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_state ("
        + "id INTEGER PRIMARY KEY CHECK (id = 1), "
        + "xp INTEGER DEFAULT 0, "
        + "tox INTEGER DEFAULT 0, "
        + "tox_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_recipes ("
        + "recipe_id INTEGER PRIMARY KEY, "
        + "brewed INTEGER DEFAULT 0, "
        + "best_quality INTEGER DEFAULT 0, "
        + "found_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_ingredients ("
        + "ing_id INTEGER PRIMARY KEY, "
        + "studied_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS alc_vials ("
        + "recipe_id INTEGER, "
        + "quality INTEGER, "
        + "qty INTEGER DEFAULT 0, "
        + "PRIMARY KEY (recipe_id, quality))");
    SqlStep(q);

    // v2: blast counter; guarded so repeated logins do not fail on ALTER.
    q = SqlPrepareQueryObject(oPC,
        "SELECT COUNT(*) FROM pragma_table_info('alc_state') WHERE name = 'blasts'");
    if(SqlStep(q) && SqlGetInt(q, 0) == 0)
    {
        q = SqlPrepareQueryObject(oPC,
            "ALTER TABLE alc_state ADD COLUMN blasts INTEGER DEFAULT 0");
        SqlStep(q);
    }

    q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO alc_state (id) VALUES (1)");
    SqlStep(q);
}

int AlcNow()
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB, "SELECT CAST(strftime('%s','now') AS INTEGER)");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcGetXp(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT xp FROM alc_state WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddXp(object oPC, int nXp)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "UPDATE alc_state SET xp = xp + @n WHERE id = 1");
    SqlBindInt(q, "@n", nXp);
    SqlStep(q);
}

int AlcGetBlasts(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT blasts FROM alc_state WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddBlast(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "UPDATE alc_state SET blasts = blasts + 1 WHERE id = 1");
    SqlStep(q);
}

// Toxicity is stored as a value plus the moment it was written; decay is derived on read.
int AlcGetTox(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT tox, tox_at FROM alc_state WHERE id = 1");
    if(!SqlStep(q)) return 0;
    int nTox = SqlGetInt(q, 0) - (AlcNow() - SqlGetInt(q, 1)) / ALC_TOX_DECAY_SECS;
    return nTox < 0 ? 0 : nTox;
}

void AlcSetTox(object oPC, int nTox)
{
    if(nTox < 0) nTox = 0;
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_state SET tox = @t, tox_at = @now WHERE id = 1");
    SqlBindInt(q, "@t", nTox);
    SqlBindInt(q, "@now", AlcNow());
    SqlStep(q);
}

int AlcRecipeBrewed(object oPC, int nRec)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT brewed FROM alc_recipes WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRec);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AlcRecipeBestQuality(object oPC, int nRec)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT best_quality FROM alc_recipes WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRec);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcRecordBrew(object oPC, int nRec, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_recipes (recipe_id, brewed, best_quality, found_at) "
        + "VALUES (@r, 1, @q, @now) "
        + "ON CONFLICT(recipe_id) DO UPDATE SET brewed = brewed + 1, "
        + "best_quality = MAX(best_quality, @q)");
    SqlBindInt(q, "@r", nRec);
    SqlBindInt(q, "@q", nQuality);
    SqlBindInt(q, "@now", AlcNow());
    SqlStep(q);
}

int AlcIsIngStudied(object oPC, int nIng)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT 1 FROM alc_ingredients WHERE ing_id = @i");
    SqlBindInt(q, "@i", nIng);
    return SqlStep(q);
}

void AlcMarkIngStudied(object oPC, int nIng)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO alc_ingredients (ing_id, studied_at) VALUES (@i, @now)");
    SqlBindInt(q, "@i", nIng);
    SqlBindInt(q, "@now", AlcNow());
    SqlStep(q);
}

int AlcVialTotal(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT COALESCE(SUM(qty), 0) FROM alc_vials");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AlcAddVial(object oPC, int nRec, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO alc_vials (recipe_id, quality, qty) VALUES (@r, @q, 1) "
        + "ON CONFLICT(recipe_id, quality) DO UPDATE SET qty = qty + 1");
    SqlBindInt(q, "@r", nRec);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);
}

int AlcTakeVial(object oPC, int nRec, int nQuality)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT qty FROM alc_vials WHERE recipe_id = @r AND quality = @q");
    SqlBindInt(q, "@r", nRec);
    SqlBindInt(q, "@q", nQuality);
    if(!SqlStep(q) || SqlGetInt(q, 0) <= 0) return FALSE;

    q = SqlPrepareQueryObject(oPC,
        "UPDATE alc_vials SET qty = qty - 1 WHERE recipe_id = @r AND quality = @q");
    SqlBindInt(q, "@r", nRec);
    SqlBindInt(q, "@q", nQuality);
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "DELETE FROM alc_vials WHERE qty <= 0");
    SqlStep(q);
    return TRUE;
}

// Array of [recipe_id, quality, qty] triples, best quality first.
json AlcGetVials(object oPC)
{
    json jOut = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT recipe_id, quality, qty FROM alc_vials ORDER BY recipe_id, quality DESC");
    while(SqlStep(q))
    {
        json jRow = JsonArray();
        jRow = JsonArrayInsert(jRow, JsonInt(SqlGetInt(q, 0)));
        jRow = JsonArrayInsert(jRow, JsonInt(SqlGetInt(q, 1)));
        jRow = JsonArrayInsert(jRow, JsonInt(SqlGetInt(q, 2)));
        jOut = JsonArrayInsert(jOut, jRow);
    }
    return jOut;
}

string AlcGetFirstDiscoverer(int nRec)
{
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "SELECT char_name FROM alc_firsts WHERE recipe_id = @r");
    SqlBindInt(q, "@r", nRec);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "";
}

int AlcClaimFirst(int nRec, string sName)
{
    if(AlcGetFirstDiscoverer(nRec) != "") return FALSE;
    sqlquery q = SqlPrepareQueryCampaign(ALC_DB,
        "INSERT OR IGNORE INTO alc_firsts (recipe_id, char_name, found_at) VALUES (@r, @n, @now)");
    SqlBindInt(q, "@r", nRec);
    SqlBindString(q, "@n", sName);
    SqlBindInt(q, "@now", AlcNow());
    SqlStep(q);
    return TRUE;
}
