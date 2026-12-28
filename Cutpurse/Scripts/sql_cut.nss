// Bractwo Szarych Palcow - persistence.
// Per-character state lives in the player's own database (SqlPrepareQueryObject),
// per-district alarm lives in the campaign database "cut".

const string CUT_DB = "cut";

int CutGetNowSeconds()
{
    sqlquery q = SqlPrepareQueryCampaign(CUT_DB,
        "SELECT CAST(strftime('%s','now') AS INTEGER)");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void CutCreateWorldTables()
{
    sqlquery q = SqlPrepareQueryCampaign(CUT_DB,
        "CREATE TABLE IF NOT EXISTS cut_alarm ("
        + "area_tag TEXT PRIMARY KEY, "
        + "level INTEGER DEFAULT 0, "
        + "updated_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

void CutEnsureColumn(object oPC, string sTable, string sColumn, string sDef)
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

void CutCreateCharTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS cut_char ("
        + "id INTEGER PRIMARY KEY CHECK (id = 1), "
        + "lifts_ok INTEGER DEFAULT 0, "
        + "caught INTEGER DEFAULT 0, "
        + "heat INTEGER DEFAULT 0, "
        + "heat_ts INTEGER DEFAULT 0)");
    SqlStep(q);

    CutEnsureColumn(oPC, "cut_char", "gold_stolen", "INTEGER DEFAULT 0");
    CutEnsureColumn(oPC, "cut_char", "gold_fenced", "INTEGER DEFAULT 0");

    q = SqlPrepareQueryObject(oPC,
        "INSERT OR IGNORE INTO cut_char (id, heat_ts) VALUES (1, @t)");
    SqlBindInt(q, "@t", CutGetNowSeconds());
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS cut_victim ("
        + "victim_uuid TEXT PRIMARY KEY, "
        + "robbed_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

int CutDbGetInt(object oPC, string sColumn)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT " + sColumn + " FROM cut_char WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void CutDbAddInt(object oPC, string sColumn, int nDelta)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE cut_char SET " + sColumn + " = MAX(0, " + sColumn + " + @d) WHERE id = 1");
    SqlBindInt(q, "@d", nDelta);
    SqlStep(q);
}

int CutGetHeat(object oPC)
{
    int nNow  = CutGetNowSeconds();
    int nHeat = CutDbGetInt(oPC, "heat");
    int nTs   = CutDbGetInt(oPC, "heat_ts");
    if(nHeat <= 0) return 0;

    int nDecayed = (nNow - nTs) / CUT_HEAT_DECAY_S;
    if(nDecayed <= 0) return nHeat;

    nHeat -= nDecayed;
    if(nHeat < 0) nHeat = 0;

    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE cut_char SET heat = @h, heat_ts = @t WHERE id = 1");
    SqlBindInt(q, "@h", nHeat);
    SqlBindInt(q, "@t", nNow);
    SqlStep(q);
    return nHeat;
}

void CutAddHeat(object oPC, int nDelta)
{
    int nHeat = CutGetHeat(oPC) + nDelta;
    if(nHeat > CUT_HEAT_MAX) nHeat = CUT_HEAT_MAX;
    if(nHeat < 0) nHeat = 0;

    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE cut_char SET heat = @h, heat_ts = @t WHERE id = 1");
    SqlBindInt(q, "@h", nHeat);
    SqlBindInt(q, "@t", CutGetNowSeconds());
    SqlStep(q);
}

int CutGetAlarm(string sAreaTag)
{
    sqlquery q = SqlPrepareQueryCampaign(CUT_DB,
        "SELECT level, updated_at FROM cut_alarm WHERE area_tag = @a");
    SqlBindString(q, "@a", sAreaTag);
    if(!SqlStep(q)) return 0;

    int nLevel = SqlGetInt(q, 0);
    int nTs    = SqlGetInt(q, 1);
    nLevel -= (CutGetNowSeconds() - nTs) / CUT_ALARM_DECAY_S;
    if(nLevel < 0) nLevel = 0;
    return nLevel;
}

void CutAddAlarm(string sAreaTag, int nDelta)
{
    int nLevel = CutGetAlarm(sAreaTag) + nDelta;
    if(nLevel > CUT_ALARM_MAX) nLevel = CUT_ALARM_MAX;

    sqlquery q = SqlPrepareQueryCampaign(CUT_DB,
        "INSERT INTO cut_alarm (area_tag, level, updated_at) VALUES (@a, @l, @t) "
        + "ON CONFLICT(area_tag) DO UPDATE SET level = @l, updated_at = @t");
    SqlBindString(q, "@a", sAreaTag);
    SqlBindInt(q, "@l", nLevel);
    SqlBindInt(q, "@t", CutGetNowSeconds());
    SqlStep(q);
}

int CutVictimOnCooldown(object oPC, string sUuid)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT robbed_at FROM cut_victim WHERE victim_uuid = @u");
    SqlBindString(q, "@u", sUuid);
    if(!SqlStep(q)) return FALSE;
    return (CutGetNowSeconds() - SqlGetInt(q, 0)) < CUT_VICTIM_COOLDOWN_S;
}

void CutMarkVictim(object oPC, string sUuid)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT OR REPLACE INTO cut_victim (victim_uuid, robbed_at) VALUES (@u, @t)");
    SqlBindString(q, "@u", sUuid);
    SqlBindInt(q, "@t", CutGetNowSeconds());
    SqlStep(q);
}
