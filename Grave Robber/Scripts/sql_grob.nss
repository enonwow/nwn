// sql_grob.nss — SQLite schema and queries for the Grave Robber system.

void GrobCreateTables()
{
    sqlquery q;

    // Persistent state of every grave in the world.
    q = SqlPrepareQueryCampaign("grave_robber",
        "CREATE TABLE IF NOT EXISTS gr_graves ("
        "grave_uuid    TEXT    PRIMARY KEY,"
        "tier          INTEGER DEFAULT 0,"
        "epitaph       TEXT    DEFAULT '',"
        "is_robbed     INTEGER DEFAULT 0,"
        "robbed_by_uuid TEXT   DEFAULT '',"
        "robbed_at     INTEGER DEFAULT 0)");
    SqlStep(q);

    // Per-PC desecration state and penance cooldown.
    q = SqlPrepareQueryCampaign("grave_robber",
        "CREATE TABLE IF NOT EXISTS gr_pc_state ("
        "pc_uuid          TEXT    PRIMARY KEY,"
        "desecr_pts       INTEGER DEFAULT 0,"
        "last_penance_at  INTEGER DEFAULT 0)");
    SqlStep(q);

    // Tracks which PCs paid respects at which grave and when.
    q = SqlPrepareQueryCampaign("grave_robber",
        "CREATE TABLE IF NOT EXISTS gr_respects ("
        "pc_uuid    TEXT NOT NULL,"
        "grave_uuid TEXT NOT NULL,"
        "paid_at    INTEGER DEFAULT 0,"
        "PRIMARY KEY (pc_uuid, grave_uuid))");
    SqlStep(q);

    // Per-zone desecration accumulation (triggers undead spawns).
    q = SqlPrepareQueryCampaign("grave_robber",
        "CREATE TABLE IF NOT EXISTS gr_zone_desecr ("
        "zone_tag       TEXT    PRIMARY KEY,"
        "desecr_pts     INTEGER DEFAULT 0,"
        "last_undead_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

// Idempotent registration — called each time a grave NUI is opened.
void GrobEnsureGrave(string sUuid, int nTier, string sEpitaph)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "INSERT OR IGNORE INTO gr_graves (grave_uuid, tier, epitaph) "
        "VALUES (@uuid, @tier, @epi)");
    SqlBindString(q, "@uuid", sUuid);
    SqlBindInt(q,    "@tier", nTier);
    SqlBindString(q, "@epi",  sEpitaph);
    SqlStep(q);
}

int GrobIsRobbed(string sUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "SELECT is_robbed FROM gr_graves WHERE grave_uuid = @uuid");
    SqlBindString(q, "@uuid", sUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void GrobMarkRobbed(string sUuid, string sPCUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "UPDATE gr_graves SET is_robbed = 1, robbed_by_uuid = @pc, "
        "robbed_at = strftime('%s','now') WHERE grave_uuid = @uuid");
    SqlBindString(q, "@pc",   sPCUuid);
    SqlBindString(q, "@uuid", sUuid);
    SqlStep(q);
}

int GrobGetDesecration(string sPCUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "SELECT desecr_pts FROM gr_pc_state WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", sPCUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// nPoints may be negative (reduce desecration).
void GrobChangeDesecration(string sPCUuid, int nPoints)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "INSERT INTO gr_pc_state (pc_uuid, desecr_pts) VALUES (@uuid, MAX(0, @pts)) "
        "ON CONFLICT(pc_uuid) DO UPDATE SET "
        "desecr_pts = MAX(0, desecr_pts + @pts)");
    SqlBindString(q, "@uuid", sPCUuid);
    SqlBindInt(q,    "@pts",  nPoints);
    SqlStep(q);
}

int GrobGetPenanceTime(string sPCUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "SELECT last_penance_at FROM gr_pc_state WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", sPCUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void GrobSetPenanceTime(string sPCUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "INSERT INTO gr_pc_state (pc_uuid, last_penance_at) "
        "VALUES (@uuid, strftime('%s','now')) "
        "ON CONFLICT(pc_uuid) DO UPDATE SET last_penance_at = strftime('%s','now')");
    SqlBindString(q, "@uuid", sPCUuid);
    SqlStep(q);
}

int GrobCanPayRespects(string sPCUuid, string sGraveUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "SELECT paid_at FROM gr_respects "
        "WHERE pc_uuid = @pc AND grave_uuid = @grave");
    SqlBindString(q, "@pc",    sPCUuid);
    SqlBindString(q, "@grave", sGraveUuid);
    if(!SqlStep(q)) return TRUE;
    int nLastPaid = SqlGetInt(q, 0);
    sqlquery qt = SqlPrepareQueryCampaign("grave_robber",
        "SELECT strftime('%s','now') - @ts < @cd");
    SqlBindInt(qt, "@ts", nLastPaid);
    SqlBindInt(qt, "@cd", 86400);
    if(SqlStep(qt)) return !SqlGetInt(qt, 0);
    return TRUE;
}

void GrobSetRespect(string sPCUuid, string sGraveUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "INSERT INTO gr_respects (pc_uuid, grave_uuid, paid_at) "
        "VALUES (@pc, @grave, strftime('%s','now')) "
        "ON CONFLICT(pc_uuid, grave_uuid) DO UPDATE SET paid_at = strftime('%s','now')");
    SqlBindString(q, "@pc",    sPCUuid);
    SqlBindString(q, "@grave", sGraveUuid);
    SqlStep(q);
}

int GrobGetZoneDesecration(string sZoneTag)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "SELECT desecr_pts FROM gr_zone_desecr WHERE zone_tag = @tag");
    SqlBindString(q, "@tag", sZoneTag);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void GrobAddZoneDesecration(string sZoneTag, int nPoints)
{
    sqlquery q = SqlPrepareQueryCampaign("grave_robber",
        "INSERT INTO gr_zone_desecr (zone_tag, desecr_pts) VALUES (@tag, @pts) "
        "ON CONFLICT(zone_tag) DO UPDATE SET desecr_pts = desecr_pts + @pts");
    SqlBindString(q, "@tag", sZoneTag);
    SqlBindInt(q,    "@pts", nPoints);
    SqlStep(q);
}
