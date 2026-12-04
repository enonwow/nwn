// sql_dmt.nss — SQLite schema and CRUD for Dead Man's Testimony

void DmtInitDb()
{
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "CREATE TABLE IF NOT EXISTS dmt_deaths ("
        "id            INTEGER PRIMARY KEY AUTOINCREMENT,"
        "victim_name   TEXT    NOT NULL DEFAULT '',"
        "victim_tag    TEXT    NOT NULL DEFAULT '',"
        "victim_cr     REAL    NOT NULL DEFAULT 0.0,"
        "killer_uuid   TEXT    NOT NULL DEFAULT '',"
        "killer_name   TEXT    NOT NULL DEFAULT '',"
        "area_name     TEXT    NOT NULL DEFAULT '',"
        "area_tag      TEXT    NOT NULL DEFAULT '',"
        "weapon_name   TEXT    NOT NULL DEFAULT '',"
        "death_type    INTEGER NOT NULL DEFAULT 0,"
        "game_hour     INTEGER NOT NULL DEFAULT 0,"
        "game_day      INTEGER NOT NULL DEFAULT 0,"
        "game_month    INTEGER NOT NULL DEFAULT 0,"
        "game_year     INTEGER NOT NULL DEFAULT 0,"
        "recorded_at   INTEGER NOT NULL DEFAULT (strftime('%s','now'))"
        ")");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("dmt",
        "CREATE INDEX IF NOT EXISTS dmt_idx_victim ON dmt_deaths (victim_name COLLATE NOCASE)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("dmt",
        "CREATE INDEX IF NOT EXISTS dmt_idx_killer ON dmt_deaths (killer_uuid)");
    SqlStep(q);
}

void DmtPurgeOldRecords(int nKeep)
{
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "DELETE FROM dmt_deaths WHERE id NOT IN ("
        "SELECT id FROM dmt_deaths ORDER BY id DESC LIMIT @keep"
        ")");
    SqlBindInt(q, "@keep", nKeep);
    SqlStep(q);
}

void DmtRecordDeath(
    string sVictimName, string sVictimTag, float fCR,
    string sKillerUuid, string sKillerName,
    string sAreaName,   string sAreaTag,
    int    nDeathType,  string sWeaponName)
{
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "INSERT INTO dmt_deaths ("
        "victim_name, victim_tag, victim_cr, killer_uuid, killer_name,"
        "area_name, area_tag, weapon_name, death_type,"
        "game_hour, game_day, game_month, game_year"
        ") VALUES ("
        "@vname, @vtag, @vcr, @kuuid, @kname,"
        "@aname, @atag, @wname, @dtype,"
        "@ghour, @gday, @gmonth, @gyear"
        ")");
    SqlBindString(q, "@vname",  sVictimName);
    SqlBindString(q, "@vtag",   sVictimTag);
    SqlBindFloat (q, "@vcr",    fCR);
    SqlBindString(q, "@kuuid",  sKillerUuid);
    SqlBindString(q, "@kname",  sKillerName);
    SqlBindString(q, "@aname",  sAreaName);
    SqlBindString(q, "@atag",   sAreaTag);
    SqlBindString(q, "@wname",  sWeaponName);
    SqlBindInt   (q, "@dtype",  nDeathType);
    SqlBindInt   (q, "@ghour",  GetTimeHour());
    SqlBindInt   (q, "@gday",   GetCalendarDay());
    SqlBindInt   (q, "@gmonth", GetCalendarMonth());
    SqlBindInt   (q, "@gyear",  GetCalendarYear());
    SqlStep(q);
}

int DmtGetTotalCount()
{
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "SELECT COUNT(*) FROM dmt_deaths");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns JsonArray [{id, victim_name, killer_name, area_name, game_day, game_month,
//                     game_year, game_hour, death_type, victim_cr}, ...]
json DmtGetRecentDeaths(int nLimit, int nOffset)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "SELECT id, victim_name, killer_name, area_name,"
        "game_day, game_month, game_year, game_hour, death_type, victim_cr "
        "FROM dmt_deaths ORDER BY id DESC LIMIT @lim OFFSET @off");
    SqlBindInt(q, "@lim", nLimit);
    SqlBindInt(q, "@off", nOffset);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "victim_name", JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "killer_name", JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "area_name",   JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "game_day",    JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "game_month",  JsonInt   (SqlGetInt   (q, 5)));
        jRow = JsonObjectSet(jRow, "game_year",   JsonInt   (SqlGetInt   (q, 6)));
        jRow = JsonObjectSet(jRow, "game_hour",   JsonInt   (SqlGetInt   (q, 7)));
        jRow = JsonObjectSet(jRow, "death_type",  JsonInt   (SqlGetInt   (q, 8)));
        jRow = JsonObjectSet(jRow, "victim_cr",   JsonFloat (SqlGetFloat (q, 9)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

// Returns full record for a single death (adds victim_tag, area_tag, killer_uuid, weapon_name)
json DmtGetDeathById(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "SELECT id, victim_name, victim_tag, victim_cr, killer_uuid, killer_name,"
        "area_name, area_tag, weapon_name, death_type,"
        "game_hour, game_day, game_month, game_year "
        "FROM dmt_deaths WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();

    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q,  0)));
    jRow = JsonObjectSet(jRow, "victim_name", JsonString(SqlGetString(q,  1)));
    jRow = JsonObjectSet(jRow, "victim_tag",  JsonString(SqlGetString(q,  2)));
    jRow = JsonObjectSet(jRow, "victim_cr",   JsonFloat (SqlGetFloat (q,  3)));
    jRow = JsonObjectSet(jRow, "killer_uuid", JsonString(SqlGetString(q,  4)));
    jRow = JsonObjectSet(jRow, "killer_name", JsonString(SqlGetString(q,  5)));
    jRow = JsonObjectSet(jRow, "area_name",   JsonString(SqlGetString(q,  6)));
    jRow = JsonObjectSet(jRow, "area_tag",    JsonString(SqlGetString(q,  7)));
    jRow = JsonObjectSet(jRow, "weapon_name", JsonString(SqlGetString(q,  8)));
    jRow = JsonObjectSet(jRow, "death_type",  JsonInt   (SqlGetInt   (q,  9)));
    jRow = JsonObjectSet(jRow, "game_hour",   JsonInt   (SqlGetInt   (q, 10)));
    jRow = JsonObjectSet(jRow, "game_day",    JsonInt   (SqlGetInt   (q, 11)));
    jRow = JsonObjectSet(jRow, "game_month",  JsonInt   (SqlGetInt   (q, 12)));
    jRow = JsonObjectSet(jRow, "game_year",   JsonInt   (SqlGetInt   (q, 13)));
    return jRow;
}

// Returns JsonArray of search hits matching victim_name, ordered newest first, max 50
json DmtSearchByName(string sQuery)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("dmt",
        "SELECT id, victim_name, killer_name, area_name,"
        "game_day, game_month, game_year, game_hour, death_type "
        "FROM dmt_deaths "
        "WHERE LOWER(victim_name) LIKE LOWER('%' || @query || '%') "
        "ORDER BY id DESC LIMIT 50");
    SqlBindString(q, "@query", sQuery);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "victim_name", JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "killer_name", JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "area_name",   JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "game_day",    JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "game_month",  JsonInt   (SqlGetInt   (q, 5)));
        jRow = JsonObjectSet(jRow, "game_year",   JsonInt   (SqlGetInt   (q, 6)));
        jRow = JsonObjectSet(jRow, "game_hour",   JsonInt   (SqlGetInt   (q, 7)));
        jRow = JsonObjectSet(jRow, "death_type",  JsonInt   (SqlGetInt   (q, 8)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}
