// sql_abs.nss — persistent storage for the Absolution system.
// All data lives in campaign DB "absolution".

void AbsCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "CREATE TABLE IF NOT EXISTS abs_sins ("
        "pc_uuid TEXT NOT NULL, "
        "sin_type INTEGER NOT NULL, "
        "marks INTEGER NOT NULL DEFAULT 0, "
        "PRIMARY KEY (pc_uuid, sin_type))");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("absolution",
        "CREATE TABLE IF NOT EXISTS abs_penances ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT, "
        "pc_uuid TEXT NOT NULL, "
        "sin_type INTEGER NOT NULL, "
        "penance_type INTEGER NOT NULL, "
        "amount_req INTEGER NOT NULL DEFAULT 1, "
        "amount_done INTEGER NOT NULL DEFAULT 0, "
        "assigned_at INTEGER DEFAULT 0, "
        "completed_at INTEGER DEFAULT 0)");
    SqlStep(q);
}

int AbsGetMarks(string sPcUuid, int nSinType)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "SELECT marks FROM abs_sins WHERE pc_uuid = @uuid AND sin_type = @type");
    SqlBindString(q, "@uuid", sPcUuid);
    SqlBindInt   (q, "@type", nSinType);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void AbsSetMarks(string sPcUuid, int nSinType, int nMarks)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "INSERT OR REPLACE INTO abs_sins (pc_uuid, sin_type, marks) "
        "VALUES (@uuid, @type, @marks)");
    SqlBindString(q, "@uuid",  sPcUuid);
    SqlBindInt   (q, "@type",  nSinType);
    SqlBindInt   (q, "@marks", nMarks < 0 ? 0 : nMarks);
    SqlStep(q);
}

void AbsAddMarks(string sPcUuid, int nSinType, int nAmount)
{
    int nCurrent = AbsGetMarks(sPcUuid, nSinType);
    AbsSetMarks(sPcUuid, nSinType, nCurrent + nAmount);
}

// 0 means no active penance.
int AbsGetActivePenanceId(string sPcUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "SELECT id FROM abs_penances "
        "WHERE pc_uuid = @uuid AND completed_at = 0 "
        "ORDER BY assigned_at DESC LIMIT 1");
    SqlBindString(q, "@uuid", sPcUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns JsonObject {id, sin_type, penance_type, amount_req, amount_done}, or JsonNull.
json AbsGetPenance(int nId)
{
    if(nId <= 0) return JsonNull();
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "SELECT id, sin_type, penance_type, amount_req, amount_done "
        "FROM abs_penances WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json j = JsonObject();
    j = JsonObjectSet(j, "id",           JsonInt(SqlGetInt(q, 0)));
    j = JsonObjectSet(j, "sin_type",     JsonInt(SqlGetInt(q, 1)));
    j = JsonObjectSet(j, "penance_type", JsonInt(SqlGetInt(q, 2)));
    j = JsonObjectSet(j, "amount_req",   JsonInt(SqlGetInt(q, 3)));
    j = JsonObjectSet(j, "amount_done",  JsonInt(SqlGetInt(q, 4)));
    return j;
}

// Returns new penance id.
int AbsAssignPenance(string sPcUuid, int nSinType, int nPenanceType, int nAmountReq)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "INSERT INTO abs_penances "
        "(pc_uuid, sin_type, penance_type, amount_req, assigned_at) "
        "VALUES (@uuid, @stype, @ptype, @amt, strftime('%s','now'))");
    SqlBindString(q, "@uuid",  sPcUuid);
    SqlBindInt   (q, "@stype", nSinType);
    SqlBindInt   (q, "@ptype", nPenanceType);
    SqlBindInt   (q, "@amt",   nAmountReq);
    SqlStep(q);
    sqlquery qId = SqlPrepareQueryCampaign("absolution",
        "SELECT last_insert_rowid()");
    if(SqlStep(qId)) return SqlGetInt(qId, 0);
    return 0;
}

void AbsIncrementPenance(int nId, int nAmount)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "UPDATE abs_penances SET amount_done = MIN(amount_done + @amt, amount_req) "
        "WHERE id = @id AND completed_at = 0");
    SqlBindInt(q, "@amt", nAmount);
    SqlBindInt(q, "@id",  nId);
    SqlStep(q);
}

void AbsCompletePenance(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("absolution",
        "UPDATE abs_penances "
        "SET completed_at = strftime('%s','now'), amount_done = amount_req "
        "WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}
