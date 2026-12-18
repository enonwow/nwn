#include "lib_ldr_def"

// Per-character data lives in the PC's own database (SqlPrepareQueryObject),
// area darkness presets are global (campaign database).

void LdrCreateCampaignTables()
{
    sqlquery q = SqlPrepareQueryCampaign(LDR_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS ldr_area_dark ("
        + "area_tag TEXT PRIMARY KEY,"
        + "level INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);
}

void LdrCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS ldr_state ("
        + "k TEXT PRIMARY KEY,"
        + "v INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS ldr_journal ("
        + "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        + "ts INTEGER NOT NULL DEFAULT 0,"
        + "line TEXT NOT NULL DEFAULT '')");
    SqlStep(q);

    // fails silently when the column already exists
    q = SqlPrepareQueryObject(oPC,
        "ALTER TABLE ldr_journal ADD COLUMN kind INTEGER NOT NULL DEFAULT 0");
    SqlStep(q);
}

int LdrNowEpoch()
{
    sqlquery q = SqlPrepareQueryCampaign(LDR_CAMPAIGN, "SELECT strftime('%s','now')");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int LdrStateGet(object oPC, string sKey, int nDefault = 0)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT v FROM ldr_state WHERE k = @k");
    SqlBindString(q, "@k", sKey);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return nDefault;
}

void LdrStateSet(object oPC, string sKey, int nValue)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO ldr_state (k, v) VALUES (@k, @v) "
        + "ON CONFLICT(k) DO UPDATE SET v = @v");
    SqlBindString(q, "@k", sKey);
    SqlBindInt(q, "@v", nValue);
    SqlStep(q);
}

void LdrJournalAdd(object oPC, int nKind, string sLine)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO ldr_journal (ts, line, kind) VALUES (strftime('%s','now'), @l, @k)");
    SqlBindString(q, "@l", sLine);
    SqlBindInt(q, "@k", nKind);
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "DELETE FROM ldr_journal WHERE id NOT IN "
        + "(SELECT id FROM ldr_journal ORDER BY id DESC LIMIT @n)");
    SqlBindInt(q, "@n", LDR_JOURNAL_MAX);
    SqlStep(q);
}

// Newest first: [{"line": "...", "kind": 0}, ...]
json LdrJournalGet(object oPC)
{
    json jOut = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT line, kind FROM ldr_journal ORDER BY id DESC LIMIT @n");
    SqlBindInt(q, "@n", LDR_JOURNAL_MAX);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "line", JsonString(SqlGetString(q, 0)));
        jRow = JsonObjectSet(jRow, "kind", JsonInt(SqlGetInt(q, 1)));
        jOut = JsonArrayInsert(jOut, jRow);
    }
    return jOut;
}

int LdrAreaDarkLoad(string sAreaTag)
{
    sqlquery q = SqlPrepareQueryCampaign(LDR_CAMPAIGN,
        "SELECT level FROM ldr_area_dark WHERE area_tag = @t");
    SqlBindString(q, "@t", sAreaTag);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return -1;
}

void LdrAreaDarkSave(string sAreaTag, int nLevel)
{
    sqlquery q = SqlPrepareQueryCampaign(LDR_CAMPAIGN,
        "INSERT INTO ldr_area_dark (area_tag, level) VALUES (@t, @l) "
        + "ON CONFLICT(area_tag) DO UPDATE SET level = @l");
    SqlBindString(q, "@t", sAreaTag);
    SqlBindInt(q, "@l", nLevel);
    SqlStep(q);
}
