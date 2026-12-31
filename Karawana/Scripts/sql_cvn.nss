const string CVN_CAMPAIGN = "cvn";
const int CVN_MARKET_REFRESH = 3600;
const int CVN_CARGO_TYPES    = 4;

int CvnNow()
{
    sqlquery q = SqlPrepareQueryCampaign(CVN_CAMPAIGN, "SELECT strftime('%s','now')");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void CvnCreateGlobalTables()
{
    sqlquery q = SqlPrepareQueryCampaign(CVN_CAMPAIGN,
        "CREATE TABLE IF NOT EXISTS cvn_market (cargo INTEGER PRIMARY KEY, demand INTEGER NOT NULL DEFAULT 100, updated INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);

    int i;
    for(i = 0; i < CVN_CARGO_TYPES; i++)
    {
        q = SqlPrepareQueryCampaign(CVN_CAMPAIGN,
            "INSERT OR IGNORE INTO cvn_market (cargo, demand, updated) VALUES (@c, 100, 0)");
        SqlBindInt(q, "@c", i);
        SqlStep(q);
    }
}

int CvnGetDemand(int nCargo)
{
    sqlquery q = SqlPrepareQueryCampaign(CVN_CAMPAIGN, "SELECT demand FROM cvn_market WHERE cargo = @c");
    SqlBindInt(q, "@c", nCargo);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 100;
}

void CvnSetDemand(int nCargo, int nDemand)
{
    if(nDemand < 60)  nDemand = 60;
    if(nDemand > 150) nDemand = 150;
    sqlquery q = SqlPrepareQueryCampaign(CVN_CAMPAIGN,
        "UPDATE cvn_market SET demand = @d, updated = @t WHERE cargo = @c");
    SqlBindInt(q, "@d", nDemand);
    SqlBindInt(q, "@t", CvnNow());
    SqlBindInt(q, "@c", nCargo);
    SqlStep(q);
}

// Random walk with a pull towards 100 so no cargo stays worthless or booming forever
void CvnDriftMarket()
{
    int nNow = CvnNow();
    json jStale = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign(CVN_CAMPAIGN,
        "SELECT cargo FROM cvn_market WHERE updated < @t");
    SqlBindInt(q, "@t", nNow - CVN_MARKET_REFRESH);
    while(SqlStep(q))
        jStale = JsonArrayInsert(jStale, JsonInt(SqlGetInt(q, 0)));

    int i;
    int nLen = JsonGetLength(jStale);
    for(i = 0; i < nLen; i++)
    {
        int nCargo  = JsonGetInt(JsonArrayGet(jStale, i));
        int nDemand = CvnGetDemand(nCargo);
        int nStep   = Random(21) - 10;
        if(nDemand > 115) nStep -= 4;
        if(nDemand < 85)  nStep += 4;
        CvnSetDemand(nCargo, nDemand + nStep);
    }
}

int CvnColumnExists(object oPC, string sColumn)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT COUNT(*) FROM pragma_table_info('cvn_caravans') WHERE name = @n");
    SqlBindString(q, "@n", sColumn);
    if(SqlStep(q)) return SqlGetInt(q, 0) > 0;
    return FALSE;
}

void CvnCreatePlayerTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS cvn_caravans (id INTEGER PRIMARY KEY AUTOINCREMENT, cargo INTEGER NOT NULL, units INTEGER NOT NULL, route INTEGER NOT NULL, guards INTEGER NOT NULL DEFAULT 0, invested INTEGER NOT NULL DEFAULT 0, started INTEGER NOT NULL, delay INTEGER NOT NULL DEFAULT 0, leg INTEGER NOT NULL DEFAULT 0, event INTEGER NOT NULL DEFAULT -1, event_at INTEGER NOT NULL DEFAULT 0, cargo_pct INTEGER NOT NULL DEFAULT 100, state INTEGER NOT NULL DEFAULT 0, log TEXT NOT NULL DEFAULT '[]')");
    SqlStep(q);

    if(!CvnColumnExists(oPC, "tolls"))
    {
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE cvn_caravans ADD COLUMN tolls INTEGER NOT NULL DEFAULT 0");
        SqlStep(q);
    }

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS cvn_standing (id INTEGER PRIMARY KEY CHECK (id = 1), points INTEGER NOT NULL DEFAULT 0, delivered INTEGER NOT NULL DEFAULT 0)");
    SqlStep(q);
    q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO cvn_standing (id, points, delivered) VALUES (1, 0, 0)");
    SqlStep(q);
}

int CvnGetPoints(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT points FROM cvn_standing WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int CvnGetDelivered(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT delivered FROM cvn_standing WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void CvnAddStanding(object oPC, int nPoints, int nDelivered)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE cvn_standing SET points = MAX(0, points + @p), delivered = delivered + @d WHERE id = 1");
    SqlBindInt(q, "@p", nPoints);
    SqlBindInt(q, "@d", nDelivered);
    SqlStep(q);
}

int CvnCountActive(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT COUNT(*) FROM cvn_caravans");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int CvnInsertCaravan(object oPC, int nCargo, int nUnits, int nRoute, int nGuards, int nInvested)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO cvn_caravans (cargo, units, route, guards, invested, started) VALUES (@c, @u, @r, @g, @i, @t)");
    SqlBindInt(q, "@c", nCargo);
    SqlBindInt(q, "@u", nUnits);
    SqlBindInt(q, "@r", nRoute);
    SqlBindInt(q, "@g", nGuards);
    SqlBindInt(q, "@i", nInvested);
    SqlBindInt(q, "@t", CvnNow());
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "SELECT last_insert_rowid()");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

json CvnListCaravanIds(object oPC)
{
    json jIds = JsonArray();
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT id FROM cvn_caravans ORDER BY id");
    while(SqlStep(q))
        jIds = JsonArrayInsert(jIds, JsonInt(SqlGetInt(q, 0)));
    return jIds;
}

json CvnLoadCaravan(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT cargo, units, route, guards, invested, started, delay, leg, event, event_at, cargo_pct, state, log, tolls FROM cvn_caravans WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();

    json j = JsonObject();
    j = JsonObjectSet(j, "id",        JsonInt(nId));
    j = JsonObjectSet(j, "cargo",     JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "units",     JsonInt(SqlGetInt(q, 1)));
    j = JsonObjectSet(j, "route",     JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "guards",    JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "invested",  JsonInt(SqlGetInt(q, 4)));
    j = JsonObjectSet(j, "started",   JsonInt(SqlGetInt(q, 5)));
    j = JsonObjectSet(j, "delay",     JsonInt(SqlGetInt(q, 6)));
    j = JsonObjectSet(j, "leg",       JsonInt(SqlGetInt(q, 7)));
    j = JsonObjectSet(j, "event",     JsonInt(SqlGetInt(q, 8)));
    j = JsonObjectSet(j, "event_at",  JsonInt(SqlGetInt(q, 9)));
    j = JsonObjectSet(j, "cargo_pct", JsonInt(SqlGetInt(q, 10)));
    j = JsonObjectSet(j, "state",     JsonInt(SqlGetInt(q, 11)));
    j = JsonObjectSet(j, "log",       JsonParse(SqlGetString(q, 12)));
    j = JsonObjectSet(j, "tolls",     JsonInt(SqlGetInt(q, 13)));
    return j;
}

void CvnSaveCaravan(object oPC, json j)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE cvn_caravans SET guards = @g, delay = @d, leg = @l, event = @e, event_at = @ea, cargo_pct = @p, state = @s, log = @log, tolls = @t WHERE id = @id");
    SqlBindInt(q, "@g",  JsonGetInt(JsonObjectGet(j, "guards")));
    SqlBindInt(q, "@d",  JsonGetInt(JsonObjectGet(j, "delay")));
    SqlBindInt(q, "@l",  JsonGetInt(JsonObjectGet(j, "leg")));
    SqlBindInt(q, "@e",  JsonGetInt(JsonObjectGet(j, "event")));
    SqlBindInt(q, "@ea", JsonGetInt(JsonObjectGet(j, "event_at")));
    SqlBindInt(q, "@p",  JsonGetInt(JsonObjectGet(j, "cargo_pct")));
    SqlBindInt(q, "@s",  JsonGetInt(JsonObjectGet(j, "state")));
    SqlBindString(q, "@log", JsonDump(JsonObjectGet(j, "log")));
    SqlBindInt(q, "@t",  JsonGetInt(JsonObjectGet(j, "tolls")));
    SqlBindInt(q, "@id", JsonGetInt(JsonObjectGet(j, "id")));
    SqlStep(q);
}

void CvnDeleteCaravan(object oPC, int nId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "DELETE FROM cvn_caravans WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}
