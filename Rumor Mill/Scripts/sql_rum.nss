#include "lib_rum_def"

// rum_rumors / rum_areas: campaign DB, shared by all players.
// rum_ledger / rum_standing: stored on the PC's .bic, survive server resets.
void RumCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "CREATE TABLE IF NOT EXISTS rum_rumors (id INTEGER PRIMARY KEY AUTOINCREMENT, kind INTEGER DEFAULT 0, area_tag TEXT NOT NULL, area_name TEXT DEFAULT '', body TEXT NOT NULL, grade INTEGER DEFAULT 1, is_true INTEGER DEFAULT 0, created_at INTEGER DEFAULT 0, expires_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryCampaign(RUM_DB,
        "CREATE TABLE IF NOT EXISTS rum_areas (tag TEXT PRIMARY KEY, name TEXT DEFAULT '', visits INTEGER DEFAULT 0)");
    SqlStep(q);
}

void RumCreatePlayerTables(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS rum_ledger (rumor_id INTEGER PRIMARY KEY, body TEXT NOT NULL, area_tag TEXT NOT NULL, area_name TEXT DEFAULT '', grade INTEGER DEFAULT 1, is_true INTEGER DEFAULT 0, price INTEGER DEFAULT 0, reward INTEGER DEFAULT 0, state INTEGER DEFAULT 0, expires_at INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC,
        "CREATE TABLE IF NOT EXISTS rum_standing (id INTEGER PRIMARY KEY CHECK (id = 1), points INTEGER DEFAULT 0)");
    SqlStep(q);

    q = SqlPrepareQueryObject(oPC, "INSERT OR IGNORE INTO rum_standing (id, points) VALUES (1, 0)");
    SqlStep(q);

    int bHasReported = FALSE;
    q = SqlPrepareQueryObject(oPC, "PRAGMA table_info(rum_ledger)");
    while(SqlStep(q))
    {
        if(SqlGetString(q, 1) == "reported_at")
            bHasReported = TRUE;
    }
    if(!bHasReported)
    {
        q = SqlPrepareQueryObject(oPC, "ALTER TABLE rum_ledger ADD COLUMN reported_at INTEGER DEFAULT 0");
        SqlStep(q);
    }
}

void RumRegisterArea(string sTag, string sName)
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "INSERT INTO rum_areas (tag, name, visits) VALUES (@tag, @name, 1) ON CONFLICT(tag) DO UPDATE SET visits = visits + 1, name = @name");
    SqlBindString(q, "@tag", sTag);
    SqlBindString(q, "@name", sName);
    SqlStep(q);
}

json RumPickRandomArea()
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "SELECT tag, name FROM rum_areas ORDER BY RANDOM() LIMIT 1");
    if(!SqlStep(q)) return JsonNull();

    json jArea = JsonObject();
    jArea = JsonObjectSet(jArea, "tag",  JsonString(SqlGetString(q, 0)));
    jArea = JsonObjectSet(jArea, "name", JsonString(SqlGetString(q, 1)));
    return jArea;
}

void RumAddRumor(int nKind, string sAreaTag, string sAreaName, string sBody, int nGrade, int bTrue)
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "INSERT INTO rum_rumors (kind, area_tag, area_name, body, grade, is_true, created_at, expires_at) VALUES (@kind, @tag, @name, @body, @grade, @true, strftime('%s','now'), strftime('%s','now') + @ttl * 3600)");
    SqlBindInt(q, "@kind", nKind);
    SqlBindString(q, "@tag", sAreaTag);
    SqlBindString(q, "@name", sAreaName);
    SqlBindString(q, "@body", sBody);
    SqlBindInt(q, "@grade", nGrade);
    SqlBindInt(q, "@true", bTrue);
    SqlBindInt(q, "@ttl", RUM_TTL_HOURS);
    SqlStep(q);
}

void RumExpireOld()
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "DELETE FROM rum_rumors WHERE expires_at < strftime('%s','now')");
    SqlStep(q);
}

int RumCountOpen()
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "SELECT COUNT(*) FROM rum_rumors WHERE expires_at >= strftime('%s','now')");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

json RumRowToJson(sqlquery q)
{
    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",         JsonInt(SqlGetInt(q, 0)));
    jRow = JsonObjectSet(jRow, "kind",       JsonInt(SqlGetInt(q, 1)));
    jRow = JsonObjectSet(jRow, "area_tag",   JsonString(SqlGetString(q, 2)));
    jRow = JsonObjectSet(jRow, "area_name",  JsonString(SqlGetString(q, 3)));
    jRow = JsonObjectSet(jRow, "body",       JsonString(SqlGetString(q, 4)));
    jRow = JsonObjectSet(jRow, "grade",      JsonInt(SqlGetInt(q, 5)));
    jRow = JsonObjectSet(jRow, "is_true",    JsonInt(SqlGetInt(q, 6)));
    jRow = JsonObjectSet(jRow, "expires_at", JsonInt(SqlGetInt(q, 7)));
    return jRow;
}

json RumGetOffers(int nMaxGrade)
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "SELECT id, kind, area_tag, area_name, body, grade, is_true, expires_at FROM rum_rumors WHERE expires_at >= strftime('%s','now') AND grade <= @maxgrade ORDER BY created_at DESC, id DESC LIMIT @lim");
    SqlBindInt(q, "@maxgrade", nMaxGrade);
    SqlBindInt(q, "@lim", RUM_MAX_OFFERS);

    json jList = JsonArray();
    while(SqlStep(q))
        jList = JsonArrayInsert(jList, RumRowToJson(q));
    return jList;
}

json RumGetRumor(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign(RUM_DB,
        "SELECT id, kind, area_tag, area_name, body, grade, is_true, expires_at FROM rum_rumors WHERE id = @id AND expires_at >= strftime('%s','now')");
    SqlBindInt(q, "@id", nId);
    if(SqlStep(q)) return RumRowToJson(q);
    return JsonNull();
}

int RumGetStanding(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT points FROM rum_standing WHERE id = 1");
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void RumAddStanding(object oPC, int nDelta)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "UPDATE rum_standing SET points = points + @d WHERE id = 1");
    SqlBindInt(q, "@d", nDelta);
    SqlStep(q);
}

int RumLedgerHas(object oPC, int nRumorId)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT COUNT(*) FROM rum_ledger WHERE rumor_id = @id");
    SqlBindInt(q, "@id", nRumorId);
    if(SqlStep(q)) return SqlGetInt(q, 0) > 0;
    return FALSE;
}

int RumLedgerCountHeld(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC, "SELECT COUNT(*) FROM rum_ledger WHERE state = @st");
    SqlBindInt(q, "@st", RUM_STATE_HELD);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void RumLedgerAdd(object oPC, json jRumor, int nPrice, int nReward)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "INSERT INTO rum_ledger (rumor_id, body, area_tag, area_name, grade, is_true, price, reward, state, expires_at) VALUES (@id, @body, @tag, @name, @grade, @true, @price, @reward, @st, @exp)");
    SqlBindInt(q, "@id",     JsonGetInt(JsonObjectGet(jRumor, "id")));
    SqlBindString(q, "@body", JsonGetString(JsonObjectGet(jRumor, "body")));
    SqlBindString(q, "@tag",  JsonGetString(JsonObjectGet(jRumor, "area_tag")));
    SqlBindString(q, "@name", JsonGetString(JsonObjectGet(jRumor, "area_name")));
    SqlBindInt(q, "@grade",  JsonGetInt(JsonObjectGet(jRumor, "grade")));
    SqlBindInt(q, "@true",   JsonGetInt(JsonObjectGet(jRumor, "is_true")));
    SqlBindInt(q, "@price",  nPrice);
    SqlBindInt(q, "@reward", nReward);
    SqlBindInt(q, "@st",     RUM_STATE_HELD);
    SqlBindInt(q, "@exp",    JsonGetInt(JsonObjectGet(jRumor, "expires_at")));
    SqlStep(q);
}

json RumLedgerRowToJson(sqlquery q)
{
    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",        JsonInt(SqlGetInt(q, 0)));
    jRow = JsonObjectSet(jRow, "body",      JsonString(SqlGetString(q, 1)));
    jRow = JsonObjectSet(jRow, "area_tag",  JsonString(SqlGetString(q, 2)));
    jRow = JsonObjectSet(jRow, "area_name", JsonString(SqlGetString(q, 3)));
    jRow = JsonObjectSet(jRow, "grade",     JsonInt(SqlGetInt(q, 4)));
    jRow = JsonObjectSet(jRow, "is_true",   JsonInt(SqlGetInt(q, 5)));
    jRow = JsonObjectSet(jRow, "price",     JsonInt(SqlGetInt(q, 6)));
    jRow = JsonObjectSet(jRow, "reward",    JsonInt(SqlGetInt(q, 7)));
    jRow = JsonObjectSet(jRow, "state",     JsonInt(SqlGetInt(q, 8)));
    jRow = JsonObjectSet(jRow, "expires_at", JsonInt(SqlGetInt(q, 9)));
    return jRow;
}

void RumLedgerFadeExpired(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE rum_ledger SET state = @faded WHERE state = @held AND expires_at < strftime('%s','now')");
    SqlBindInt(q, "@faded", RUM_STATE_FADED);
    SqlBindInt(q, "@held", RUM_STATE_HELD);
    SqlStep(q);
}

json RumLedgerGetAll(object oPC)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT rumor_id, body, area_tag, area_name, grade, is_true, price, reward, state, expires_at FROM rum_ledger WHERE state <> @rep ORDER BY state DESC, rumor_id DESC LIMIT 30");
    SqlBindInt(q, "@rep", RUM_STATE_REPORTED);

    json jList = JsonArray();
    while(SqlStep(q))
        jList = JsonArrayInsert(jList, RumLedgerRowToJson(q));
    return jList;
}

json RumLedgerGetHeldForArea(object oPC, string sAreaTag)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT rumor_id, body, area_tag, area_name, grade, is_true, price, reward, state, expires_at FROM rum_ledger WHERE state = @held AND area_tag = @tag AND expires_at >= strftime('%s','now')");
    SqlBindInt(q, "@held", RUM_STATE_HELD);
    SqlBindString(q, "@tag", sAreaTag);

    json jList = JsonArray();
    while(SqlStep(q))
        jList = JsonArrayInsert(jList, RumLedgerRowToJson(q));
    return jList;
}

json RumLedgerGet(object oPC, int nRumorId)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "SELECT rumor_id, body, area_tag, area_name, grade, is_true, price, reward, state, expires_at FROM rum_ledger WHERE rumor_id = @id");
    SqlBindInt(q, "@id", nRumorId);
    if(SqlStep(q)) return RumLedgerRowToJson(q);
    return JsonNull();
}

void RumLedgerSetState(object oPC, int nRumorId, int nState)
{
    sqlquery q = SqlPrepareQueryObject(oPC,
        "UPDATE rum_ledger SET state = @st, reported_at = CASE WHEN @st = @rep THEN strftime('%s','now') ELSE reported_at END WHERE rumor_id = @id");
    SqlBindInt(q, "@st", nState);
    SqlBindInt(q, "@rep", RUM_STATE_REPORTED);
    SqlBindInt(q, "@id", nRumorId);
    SqlStep(q);
}
