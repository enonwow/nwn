// sql_hunt.nss — schema + queries for Hunter's Lament

void HuntCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "CREATE TABLE IF NOT EXISTS hunt_traps ("
        "  id          INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  pc_uuid     TEXT    NOT NULL,"
        "  area_tag    TEXT    NOT NULL DEFAULT '',"
        "  trap_type   INTEGER NOT NULL DEFAULT 0,"
        "  bait_type   INTEGER NOT NULL DEFAULT 0,"
        "  placed_at   INTEGER NOT NULL DEFAULT 0,"
        "  collected   INTEGER NOT NULL DEFAULT 0,"
        "  animal_type INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("hunt",
        "CREATE TABLE IF NOT EXISTS hunt_log ("
        "  id           INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  pc_uuid      TEXT    NOT NULL,"
        "  animal_type  INTEGER NOT NULL DEFAULT 0,"
        "  area_tag     TEXT    NOT NULL DEFAULT '',"
        "  components   TEXT    NOT NULL DEFAULT '[]',"
        "  killed_at    INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Trap CRUD
// ----------------------------------------------------------------

int HuntSetTrap(string sPcUuid, string sAreaTag, int nTrapType, int nBaitType)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "INSERT INTO hunt_traps (pc_uuid, area_tag, trap_type, bait_type, placed_at)"
        " VALUES (@uuid, @area, @trap, @bait, strftime('%s','now'))");
    SqlBindString(q, "@uuid",  sPcUuid);
    SqlBindString(q, "@area",  sAreaTag);
    SqlBindInt   (q, "@trap",  nTrapType);
    SqlBindInt   (q, "@bait",  nBaitType);
    SqlStep(q);

    sqlquery qId = SqlPrepareQueryCampaign("hunt", "SELECT last_insert_rowid()");
    if(SqlStep(qId)) return SqlGetInt(qId, 0);
    return 0;
}

// Returns JsonArray of active (not collected) traps for this PC
json HuntGetActiveTraps(string sPcUuid)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT id, area_tag, trap_type, bait_type, placed_at, animal_type"
        " FROM hunt_traps"
        " WHERE pc_uuid = @uuid AND collected = 0"
        " ORDER BY placed_at ASC");
    SqlBindString(q, "@uuid", sPcUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "area_tag",    JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "trap_type",   JsonInt   (SqlGetInt   (q, 2)));
        jRow = JsonObjectSet(jRow, "bait_type",   JsonInt   (SqlGetInt   (q, 3)));
        jRow = JsonObjectSet(jRow, "placed_at",   JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "animal_type", JsonInt   (SqlGetInt   (q, 5)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

int HuntCountActiveTraps(string sPcUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT COUNT(*) FROM hunt_traps WHERE pc_uuid = @uuid AND collected = 0");
    SqlBindString(q, "@uuid", sPcUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void HuntMarkTrapTriggered(int nTrapId, int nAnimalType)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "UPDATE hunt_traps SET animal_type = @atype WHERE id = @id");
    SqlBindInt(q, "@atype", nAnimalType);
    SqlBindInt(q, "@id",    nTrapId);
    SqlStep(q);
}

void HuntMarkTrapCollected(int nTrapId)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "UPDATE hunt_traps SET collected = 1 WHERE id = @id");
    SqlBindInt(q, "@id", nTrapId);
    SqlStep(q);
}

// Clears all collected traps older than 7 days
void HuntPurgeOldTraps()
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "DELETE FROM hunt_traps"
        " WHERE collected = 1 AND placed_at < strftime('%s','now') - 604800");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Kill log
// ----------------------------------------------------------------

void HuntLogKill(string sPcUuid, int nAnimalType, string sAreaTag, json jComponents)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "INSERT INTO hunt_log (pc_uuid, animal_type, area_tag, components, killed_at)"
        " VALUES (@uuid, @atype, @area, @comp, strftime('%s','now'))");
    SqlBindString(q, "@uuid",  sPcUuid);
    SqlBindInt   (q, "@atype", nAnimalType);
    SqlBindString(q, "@area",  sAreaTag);
    SqlBindString(q, "@comp",  JsonDump(jComponents));
    SqlStep(q);
}

// Returns the 20 most recent kill log entries for this PC
json HuntGetKillLog(string sPcUuid)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT animal_type, area_tag, components, killed_at"
        " FROM hunt_log"
        " WHERE pc_uuid = @uuid"
        " ORDER BY killed_at DESC LIMIT 20");
    SqlBindString(q, "@uuid", sPcUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "animal_type", JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "area_tag",    JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "components",  JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "killed_at",   JsonInt   (SqlGetInt   (q, 3)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

int HuntGetTotalKills(string sPcUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT COUNT(*) FROM hunt_log WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", sPcUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// "DD.MM" formatted date from unix timestamp
string HuntFormatDate(int nUnix)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT strftime('%d.%m', @ts, 'unixepoch')");
    SqlBindInt(q, "@ts", nUnix);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "";
}

// Age in minutes (how long ago trap was placed)
int HuntTrapAgeMinutes(int nPlacedAt)
{
    sqlquery q = SqlPrepareQueryCampaign("hunt",
        "SELECT CAST((strftime('%s','now') - @placed) / 60 AS INTEGER)");
    SqlBindInt(q, "@placed", nPlacedAt);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
