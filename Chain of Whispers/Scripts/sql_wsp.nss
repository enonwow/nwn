// ----------------------------------------------------------------
// Chain of Whispers - SQLite schema + queries
// Global campaign DB: wsp
// ----------------------------------------------------------------

void WspCreateTables()
{
    // Per-PC spirit cabinet (spirits survive relog)
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "CREATE TABLE IF NOT EXISTS wsp_cabinet ("
        "  id        INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  pc_uuid   TEXT    NOT NULL,"
        "  name      TEXT    NOT NULL DEFAULT '',"
        "  type      INTEGER NOT NULL DEFAULT 0,"
        "  charges   INTEGER NOT NULL DEFAULT 3,"
        "  captured_at INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);

    // Global log of meaningful events (query responses, releases, bindings)
    q = SqlPrepareQueryCampaign("wsp",
        "CREATE TABLE IF NOT EXISTS wsp_events ("
        "  id         INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  pc_uuid    TEXT    NOT NULL,"
        "  pc_name    TEXT    NOT NULL DEFAULT '',"
        "  event_type TEXT    NOT NULL DEFAULT '',"
        "  spirit_name TEXT   NOT NULL DEFAULT '',"
        "  happened_at INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Cabinet queries
// ----------------------------------------------------------------

int WspCountSpirits(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "SELECT COUNT(*) FROM wsp_cabinet WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns JsonArray of {id, name, type, charges, captured_at}
json WspGetCabinet(object oPC)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "SELECT id, name, type, charges, captured_at FROM wsp_cabinet "
        "WHERE pc_uuid = @uuid ORDER BY captured_at ASC");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "name",        JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "type",        JsonInt   (SqlGetInt   (q, 2)));
        jRow = JsonObjectSet(jRow, "charges",     JsonInt   (SqlGetInt   (q, 3)));
        jRow = JsonObjectSet(jRow, "captured_at", JsonInt   (SqlGetInt   (q, 4)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

int WspAddSpirit(object oPC, string sName, int nType)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "INSERT INTO wsp_cabinet (pc_uuid, name, type, charges, captured_at) "
        "VALUES (@uuid, @name, @type, 3, strftime('%s','now'))");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindString(q, "@name", sName);
    SqlBindInt   (q, "@type", nType);
    SqlStep(q);
    sqlquery qId = SqlPrepareQueryCampaign("wsp", "SELECT last_insert_rowid()");
    if(SqlStep(qId)) return SqlGetInt(qId, 0);
    return 0;
}

void WspConsumeCharge(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "UPDATE wsp_cabinet SET charges = charges - 1 WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}

void WspDeleteSpirit(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "DELETE FROM wsp_cabinet WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}

json WspGetSpirit(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "SELECT id, name, type, charges FROM wsp_cabinet WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",      JsonInt   (SqlGetInt   (q, 0)));
    jRow = JsonObjectSet(jRow, "name",    JsonString(SqlGetString(q, 1)));
    jRow = JsonObjectSet(jRow, "type",    JsonInt   (SqlGetInt   (q, 2)));
    jRow = JsonObjectSet(jRow, "charges", JsonInt   (SqlGetInt   (q, 3)));
    return jRow;
}

// ----------------------------------------------------------------
// Event log
// ----------------------------------------------------------------

void WspLogEvent(object oPC, string sEventType, string sSpiritName)
{
    sqlquery q = SqlPrepareQueryCampaign("wsp",
        "INSERT INTO wsp_events (pc_uuid, pc_name, event_type, spirit_name, happened_at) "
        "VALUES (@uuid, @name, @etype, @sname, strftime('%s','now'))");
    SqlBindString(q, "@uuid",  GetObjectUUID(oPC));
    SqlBindString(q, "@name",  GetName(oPC));
    SqlBindString(q, "@etype", sEventType);
    SqlBindString(q, "@sname", sSpiritName);
    SqlStep(q);
}
