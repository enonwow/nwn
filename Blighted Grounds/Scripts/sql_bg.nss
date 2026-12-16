// SQLite schema and queries for Blighted Grounds.
// Campaign DB: "blighted_grounds"
// All desecration values are clamped to [0, 100] at write time.

void BG_CreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "CREATE TABLE IF NOT EXISTS bg_sites ("
        "  area_tag       TEXT PRIMARY KEY,"
        "  area_name      TEXT DEFAULT '',"
        "  desecration    INTEGER DEFAULT 0,"
        "  last_event     INTEGER DEFAULT 0,"
        "  last_desc      TEXT DEFAULT '',"
        "  purified_count INTEGER DEFAULT 0"
        ")");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Reads
// ----------------------------------------------------------------

int BG_GetDesecration(string sTag)
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "SELECT desecration FROM bg_sites WHERE area_tag = @tag");
    SqlBindString(q, "@tag", sTag);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

json BG_GetSite(string sTag)
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "SELECT area_tag, area_name, desecration, last_event, last_desc, purified_count "
        "FROM bg_sites WHERE area_tag = @tag");
    SqlBindString(q, "@tag", sTag);
    if(!SqlStep(q)) return JsonNull();

    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "tag",        JsonString(SqlGetString(q, 0)));
    jRow = JsonObjectSet(jRow, "name",       JsonString(SqlGetString(q, 1)));
    jRow = JsonObjectSet(jRow, "desolation", JsonInt   (SqlGetInt   (q, 2)));
    jRow = JsonObjectSet(jRow, "last_event", JsonInt   (SqlGetInt   (q, 3)));
    jRow = JsonObjectSet(jRow, "last_desc",  JsonString(SqlGetString(q, 4)));
    jRow = JsonObjectSet(jRow, "purified",   JsonInt   (SqlGetInt   (q, 5)));
    return jRow;
}

json BG_GetAllSites()
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "SELECT area_tag, area_name, desecration, last_event, last_desc, purified_count "
        "FROM bg_sites ORDER BY desecration DESC");
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "tag",        JsonString(SqlGetString(q, 0)));
        jRow = JsonObjectSet(jRow, "name",       JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "desolation", JsonInt   (SqlGetInt   (q, 2)));
        jRow = JsonObjectSet(jRow, "last_event", JsonInt   (SqlGetInt   (q, 3)));
        jRow = JsonObjectSet(jRow, "last_desc",  JsonString(SqlGetString(q, 4)));
        jRow = JsonObjectSet(jRow, "purified",   JsonInt   (SqlGetInt   (q, 5)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

// ----------------------------------------------------------------
// Writes
// ----------------------------------------------------------------

void BG_UpsertSite(string sTag, string sName, int nAdd, string sDesc)
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "INSERT INTO bg_sites (area_tag, area_name, desecration, last_event, last_desc) "
        "VALUES (@tag, @name, min(100, max(0, @add)), strftime('%s','now'), @desc) "
        "ON CONFLICT(area_tag) DO UPDATE SET "
        "  area_name   = excluded.area_name,"
        "  desecration = min(100, max(0, desecration + @add)),"
        "  last_event  = strftime('%s','now'),"
        "  last_desc   = excluded.last_desc");
    SqlBindString(q, "@tag",  sTag);
    SqlBindString(q, "@name", sName);
    SqlBindInt   (q, "@add",  nAdd);
    SqlBindString(q, "@desc", sDesc);
    SqlStep(q);
}

void BG_ApplyPurification(string sTag, int nAmount)
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "UPDATE bg_sites SET "
        "  desecration    = max(0, desecration - @amt),"
        "  purified_count = purified_count + 1,"
        "  last_event     = strftime('%s','now'),"
        "  last_desc      = 'Rytuał oczyszczenia zakończony.'"
        " WHERE area_tag = @tag");
    SqlBindInt   (q, "@amt", nAmount);
    SqlBindString(q, "@tag", sTag);
    SqlStep(q);
}

string BG_FormatDate(int nUnix)
{
    sqlquery q = SqlPrepareQueryCampaign("blighted_grounds",
        "SELECT strftime('%d.%m %H:%M', @ts, 'unixepoch')");
    SqlBindInt(q, "@ts", nUnix);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "--";
}
