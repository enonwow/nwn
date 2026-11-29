void WbfCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("wbf",
        "CREATE TABLE IF NOT EXISTS wbf_sessions ("
        "  id              INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  leader_uuid     TEXT    NOT NULL,"
        "  formation_id    INTEGER NOT NULL,"
        "  member_count    INTEGER NOT NULL DEFAULT 1,"
        "  activated_at    INTEGER NOT NULL DEFAULT 0,"
        "  duration_sec    INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);
}

int WbfGetUnixTime()
{
    sqlquery q = SqlPrepareQueryCampaign("wbf", "SELECT strftime('%s','now')");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void WbfLogSession(string sLeaderUuid, int nFormId, int nMemberCount, int nActivatedAt)
{
    int nNow      = WbfGetUnixTime();
    int nDuration = nNow - nActivatedAt;
    if(nDuration < 0) nDuration = 0;

    sqlquery q = SqlPrepareQueryCampaign("wbf",
        "INSERT INTO wbf_sessions (leader_uuid, formation_id, member_count, activated_at, duration_sec)"
        " VALUES (@uuid, @form, @cnt, @at, @dur)");
    SqlBindString(q, "@uuid", sLeaderUuid);
    SqlBindInt   (q, "@form", nFormId);
    SqlBindInt   (q, "@cnt",  nMemberCount);
    SqlBindInt   (q, "@at",   nActivatedAt);
    SqlBindInt   (q, "@dur",  nDuration);
    SqlStep(q);
}

// Returns total sessions led and total time (seconds) in formation, for a given leader.
json WbfGetLeaderStats(string sUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("wbf",
        "SELECT COUNT(*), COALESCE(SUM(duration_sec),0) FROM wbf_sessions WHERE leader_uuid = @uuid");
    SqlBindString(q, "@uuid", sUuid);
    json jOut = JsonObject();
    if(SqlStep(q))
    {
        jOut = JsonObjectSet(jOut, "sessions",   JsonInt(SqlGetInt(q, 0)));
        jOut = JsonObjectSet(jOut, "total_time", JsonInt(SqlGetInt(q, 1)));
    }
    return jOut;
}

// Returns the formation_id most used by sUuid as leader (0 if none).
int WbfGetFavoriteFormation(string sUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("wbf",
        "SELECT formation_id FROM wbf_sessions WHERE leader_uuid = @uuid"
        " GROUP BY formation_id ORDER BY COUNT(*) DESC LIMIT 1");
    SqlBindString(q, "@uuid", sUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
