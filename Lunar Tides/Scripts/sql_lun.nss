// sql_lun.nss — Lunar Tides: SQLite schema and query helpers
//
// Schema:
//   lun_cycle  — single-row table tracking the current moon state
//   lun_pc     — per-PC effect version, so effects can be re-applied after re-log
//
// All times are Unix epoch integers (strftime('%s','now')).

void LunCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "CREATE TABLE IF NOT EXISTS lun_cycle ("
        "  id              INTEGER PRIMARY KEY CHECK (id = 1),"
        "  moon_day        INTEGER NOT NULL DEFAULT 1,"   // 1-28
        "  last_advanced   INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);

    // Seed row if empty (single-row keyed by id=1)
    q = SqlPrepareQueryCampaign("lun",
        "INSERT OR IGNORE INTO lun_cycle (id, moon_day, last_advanced)"
        " VALUES (1, 1, strftime('%s','now'))");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("lun",
        "CREATE TABLE IF NOT EXISTS lun_pc ("
        "  uuid            TEXT PRIMARY KEY,"
        "  applied_phase   INTEGER NOT NULL DEFAULT 0"   // last phase effects were applied for
        ")");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Cycle helpers
// ----------------------------------------------------------------

int LunGetMoonDay()
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "SELECT moon_day FROM lun_cycle WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 1;
}

int LunGetLastAdvanced()
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "SELECT last_advanced FROM lun_cycle WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void LunSetMoonDay(int nDay)
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "UPDATE lun_cycle SET moon_day = @day, last_advanced = strftime('%s','now') WHERE id = 1");
    SqlBindInt(q, "@day", nDay);
    SqlStep(q);
}

// ----------------------------------------------------------------
// Per-PC helpers
// ----------------------------------------------------------------

int LunGetPCAppliedPhase(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "SELECT applied_phase FROM lun_pc WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return -1; // never applied
}

void LunSetPCAppliedPhase(object oPC, int nPhase)
{
    sqlquery q = SqlPrepareQueryCampaign("lun",
        "INSERT OR REPLACE INTO lun_pc (uuid, applied_phase) VALUES (@uuid, @phase)");
    SqlBindString(q, "@uuid",  GetObjectUUID(oPC));
    SqlBindInt   (q, "@phase", nPhase);
    SqlStep(q);
}
