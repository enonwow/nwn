// sql_shw.nss — SQLite persistence for Shadow Walk (Umbra) module

void ShwCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "CREATE TABLE IF NOT EXISTS shw_state ("
        "uuid TEXT PRIMARY KEY, "
        "corruption INTEGER DEFAULT 0, "
        "charges INTEGER DEFAULT 5, "
        "last_charge INTEGER DEFAULT 0)");
    SqlStep(q);
}

void ShwInitPC(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "INSERT OR IGNORE INTO shw_state "
        "(uuid, corruption, charges, last_charge) "
        "VALUES (@uuid, 0, 5, strftime('%s','now'))");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

int ShwDbGetCorruption(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "SELECT corruption FROM shw_state WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if (SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int ShwDbGetCharges(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "SELECT charges FROM shw_state WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if (SqlStep(q)) return SqlGetInt(q, 0);
    return 5;
}

int ShwDbGetLastCharge(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "SELECT last_charge FROM shw_state WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if (SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void ShwDbSaveState(object oPC, int nCorruption, int nCharges)
{
    sqlquery q = SqlPrepareQueryCampaign("shw",
        "INSERT OR REPLACE INTO shw_state "
        "(uuid, corruption, charges, last_charge) "
        "VALUES (@uuid, @cor, @chg, strftime('%s','now'))");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt(q, "@cor", nCorruption);
    SqlBindInt(q, "@chg", nCharges);
    SqlStep(q);
}

int ShwDbGetNow()
{
    sqlquery q = SqlPrepareQueryCampaign("shw", "SELECT strftime('%s','now')");
    if (SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
