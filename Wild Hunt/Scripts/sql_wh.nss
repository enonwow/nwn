// sql_wh.nss — Wild Hunt: SQL schema and query helpers

void WHSqlCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "CREATE TABLE IF NOT EXISTS wh_records ("
        "  uuid           TEXT    NOT NULL PRIMARY KEY,"
        "  char_name      TEXT    DEFAULT '',"
        "  trophies       INTEGER DEFAULT 0,"
        "  times_caught   INTEGER DEFAULT 0,"
        "  hunts_survived INTEGER DEFAULT 0"
        ")");
    SqlStep(q);
}

void WHSqlEnsurePlayer(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "INSERT OR IGNORE INTO wh_records (uuid, char_name) VALUES (@uuid, @name)");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindString(q, "@name", GetName(oPC));
    SqlStep(q);
}

void WHSqlUpdateName(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "UPDATE wh_records SET char_name = @name WHERE uuid = @uuid");
    SqlBindString(q, "@name", GetName(oPC));
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

void WHSqlRecordCaught(object oPC)
{
    WHSqlEnsurePlayer(oPC);
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "UPDATE wh_records SET times_caught = times_caught + 1 WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

void WHSqlAwardTrophy(object oPC)
{
    WHSqlEnsurePlayer(oPC);
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "UPDATE wh_records SET trophies = trophies + 1, hunts_survived = hunts_survived + 1 "
        "WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

int WHSqlGetTrophies(object oPC)
{
    WHSqlEnsurePlayer(oPC);
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "SELECT trophies FROM wh_records WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int WHSqlGetTimesCaught(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "SELECT times_caught FROM wh_records WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int WHSqlGetHuntsSurvived(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("wild_hunt",
        "SELECT hunts_survived FROM wh_records WHERE uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
