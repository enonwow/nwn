const string RSEAL_DB = "rseal";

void RsealCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign(RSEAL_DB,
        "CREATE TABLE IF NOT EXISTS rseal_solved ("
        "char_uuid  TEXT NOT NULL, "
        "seal_uuid  TEXT NOT NULL, "
        "puzzle_idx INTEGER DEFAULT 0, "
        "solved_at  INTEGER DEFAULT 0, "
        "PRIMARY KEY(char_uuid, seal_uuid))");
    SqlStep(q);
}

int RsealIsSolved(object oPC, string sSealUUID)
{
    sqlquery q = SqlPrepareQueryCampaign(RSEAL_DB,
        "SELECT 1 FROM rseal_solved "
        "WHERE char_uuid=@pc AND seal_uuid=@seal");
    SqlBindString(q, "@pc",   GetObjectUUID(oPC));
    SqlBindString(q, "@seal", sSealUUID);
    return SqlStep(q);
}

void RsealMarkSolved(object oPC, string sSealUUID, int nPuzzle)
{
    sqlquery q = SqlPrepareQueryCampaign(RSEAL_DB,
        "INSERT OR IGNORE INTO rseal_solved "
        "(char_uuid, seal_uuid, puzzle_idx, solved_at) "
        "VALUES (@pc, @seal, @pidx, strftime('%s','now'))");
    SqlBindString(q, "@pc",   GetObjectUUID(oPC));
    SqlBindString(q, "@seal", sSealUUID);
    SqlBindInt   (q, "@pidx", nPuzzle);
    SqlStep(q);
}

int RsealGetSolveCount(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign(RSEAL_DB,
        "SELECT COUNT(*) FROM rseal_solved WHERE char_uuid=@pc");
    SqlBindString(q, "@pc", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}
