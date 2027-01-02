const int MINE_SKILL_XP_STEP = 20;
const int MINE_SKILL_MAX     = 10;

void MineCreateCampaignTables()
{
    sqlquery q = SqlPrepareQueryCampaign("deep_delve",
        "CREATE TABLE IF NOT EXISTS mine_veins (vein_tag TEXT PRIMARY KEY, ready_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

void MineCreatePlayerTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS mine_skill (id INTEGER PRIMARY KEY CHECK (id = 1), xp INTEGER DEFAULT 0, iron INTEGER DEFAULT 0, silver INTEGER DEFAULT 0, gems INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO mine_skill (id) VALUES (1)");
    SqlStep(q);

    // v2 columns, added only once so the script can run on every login
    q = SqlPrepareQueryObject(oPC,
        "SELECT COUNT(*) FROM pragma_table_info('mine_skill') WHERE name = 'collapses'");
    if(SqlStep(q) && SqlGetInt(q, 0) == 0)
    {
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE mine_skill ADD COLUMN collapses INTEGER DEFAULT 0");
        SqlStep(q);
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE mine_skill ADD COLUMN deepest_tier INTEGER DEFAULT 0");
        SqlStep(q);
    }
}

int MineGetXp(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT xp FROM mine_skill WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int MineGetLevel(object oPC)
{
    int nLevel = 1 + FloatToInt(sqrt(IntToFloat(MineGetXp(oPC)) / IntToFloat(MINE_SKILL_XP_STEP)));
    return nLevel > MINE_SKILL_MAX ? MINE_SKILL_MAX : nLevel;
}

void MineAddProgress(object oPC, int nXp, int nIron, int nSilver, int nGems, int nTier)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE mine_skill SET xp = xp + @xp, iron = iron + @iron, silver = silver + @silver, gems = gems + @gems, deepest_tier = MAX(deepest_tier, @tier) WHERE id = 1");
    SqlBindInt(q, "@xp",     nXp);
    SqlBindInt(q, "@iron",   nIron);
    SqlBindInt(q, "@silver", nSilver);
    SqlBindInt(q, "@gems",   nGems);
    SqlBindInt(q, "@tier",   nTier);
    SqlStep(q);
}

void MineAddCollapse(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE mine_skill SET collapses = collapses + 1 WHERE id = 1");
    SqlStep(q);
}

json MineGetStats(object oPC)
{
    json jStats = JsonObject();
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT iron, silver, gems, collapses, deepest_tier FROM mine_skill WHERE id = 1");
    if(SqlStep(q))
    {
        jStats = JsonObjectSet(jStats, "iron",      JsonInt(SqlGetInt(q, 0)));
        jStats = JsonObjectSet(jStats, "silver",    JsonInt(SqlGetInt(q, 1)));
        jStats = JsonObjectSet(jStats, "gems",      JsonInt(SqlGetInt(q, 2)));
        jStats = JsonObjectSet(jStats, "collapses", JsonInt(SqlGetInt(q, 3)));
        jStats = JsonObjectSet(jStats, "deepest",   JsonInt(SqlGetInt(q, 4)));
    }
    return jStats;
}

// Seconds left until the vein can be worked again, 0 when ready
int MineGetVeinWait(string sVeinTag)
{
    sqlquery q = SqlPrepareQueryCampaign("deep_delve",
        "SELECT MAX(0, ready_at - strftime('%s','now')) FROM mine_veins WHERE vein_tag = @tag");
    SqlBindString(q, "@tag", sVeinTag);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void MineSetVeinCooldown(string sVeinTag, int nSeconds)
{
    sqlquery q = SqlPrepareQueryCampaign("deep_delve",
        "INSERT OR REPLACE INTO mine_veins (vein_tag, ready_at) VALUES (@tag, strftime('%s','now') + @sec)");
    SqlBindString(q, "@tag", sVeinTag);
    SqlBindInt   (q, "@sec", nSeconds);
    SqlStep(q);
}
