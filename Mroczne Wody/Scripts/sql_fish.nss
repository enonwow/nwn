// sql_fish.nss — persistent storage for the Dark Waters fishing module
// Campaign DB: "fish"
// Per-character data stored by player UUID so it survives BI resets.

void FishCreateTables()
{
    sqlquery q;

    q = SqlPrepareQueryCampaign("fish",
        "CREATE TABLE IF NOT EXISTS fish_log ("
        " id INTEGER PRIMARY KEY AUTOINCREMENT,"
        " player_uuid TEXT NOT NULL,"
        " fish_id INTEGER NOT NULL,"
        " fish_name TEXT DEFAULT '',"
        " weight_g INTEGER DEFAULT 0,"
        " zone INTEGER DEFAULT 0,"
        " caught_at INTEGER DEFAULT (strftime('%s','now'))"
        ")");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("fish",
        "CREATE TABLE IF NOT EXISTS fish_records ("
        " player_uuid TEXT NOT NULL,"
        " zone INTEGER NOT NULL,"
        " fish_id INTEGER NOT NULL,"
        " fish_name TEXT DEFAULT '',"
        " weight_g INTEGER DEFAULT 0,"
        " caught_at INTEGER DEFAULT (strftime('%s','now')),"
        " PRIMARY KEY (player_uuid, zone)"
        ")");
    SqlStep(q);
}

void FishLogCatch(object oPC, int nFishId, string sFishName, int nWeightG, int nZone)
{
    string sUUID = GetObjectUUID(oPC);

    sqlquery q = SqlPrepareQueryCampaign("fish",
        "INSERT INTO fish_log (player_uuid, fish_id, fish_name, weight_g, zone)"
        " VALUES (@uuid, @fid, @fname, @wg, @zone)");
    SqlBindString(q, "@uuid",  sUUID);
    SqlBindInt   (q, "@fid",   nFishId);
    SqlBindString(q, "@fname", sFishName);
    SqlBindInt   (q, "@wg",    nWeightG);
    SqlBindInt   (q, "@zone",  nZone);
    SqlStep(q);

    // Update zone record if this catch is heavier
    sqlquery qExist = SqlPrepareQueryCampaign("fish",
        "SELECT weight_g FROM fish_records WHERE player_uuid = @uuid AND zone = @zone");
    SqlBindString(qExist, "@uuid", sUUID);
    SqlBindInt   (qExist, "@zone", nZone);

    int bExists = SqlStep(qExist);
    int nOldBest = bExists ? SqlGetInt(qExist, 0) : 0;

    if(!bExists || nWeightG > nOldBest)
    {
        sqlquery qUp = SqlPrepareQueryCampaign("fish",
            "INSERT OR REPLACE INTO fish_records (player_uuid, zone, fish_id, fish_name, weight_g)"
            " VALUES (@uuid, @zone, @fid, @fname, @wg)");
        SqlBindString(qUp, "@uuid",  sUUID);
        SqlBindInt   (qUp, "@zone",  nZone);
        SqlBindInt   (qUp, "@fid",   nFishId);
        SqlBindString(qUp, "@fname", sFishName);
        SqlBindInt   (qUp, "@wg",    nWeightG);
        SqlStep(qUp);
    }
}

int FishGetTotalCaught(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("fish",
        "SELECT COUNT(*) FROM fish_log WHERE player_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns {fish_name, weight_g, zone} of personal best catch across all zones.
// Returns JsonNull if no catches recorded.
json FishGetPersonalBest(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("fish",
        "SELECT fish_name, weight_g, zone"
        " FROM fish_records WHERE player_uuid = @uuid"
        " ORDER BY weight_g DESC LIMIT 1");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(!SqlStep(q)) return JsonNull();

    json jBest = JsonObject();
    jBest = JsonObjectSet(jBest, "fish_name", JsonString(SqlGetString(q, 0)));
    jBest = JsonObjectSet(jBest, "weight_g",  JsonInt   (SqlGetInt   (q, 1)));
    jBest = JsonObjectSet(jBest, "zone",      JsonInt   (SqlGetInt   (q, 2)));
    return jBest;
}

// Returns personal best weight for a given zone (0 if none).
int FishGetZoneBest(object oPC, int nZone)
{
    sqlquery q = SqlPrepareQueryCampaign("fish",
        "SELECT weight_g FROM fish_records WHERE player_uuid = @uuid AND zone = @zone");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt   (q, "@zone", nZone);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Human-readable weight string: "1.2 kg" or "340 g"
string FishFormatWeight(int nGrams)
{
    if(nGrams >= 1000)
    {
        int nKg  = nGrams / 1000;
        int nFrac = (nGrams % 1000) / 100;
        return IntToString(nKg) + "." + IntToString(nFrac) + " kg";
    }
    return IntToString(nGrams) + " g";
}
