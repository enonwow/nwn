// Marrow & Fang — SQL schema and query helpers

#include "lib_mf_def"

// ----------------------------------------------------------------
// Schema init — call once from sys_on_load
// ----------------------------------------------------------------

void MfCreateTables()
{
    // Per-player harvested parts inventory
    SqlPrepareQueryCampaign("nwn_marrow",
        "CREATE TABLE IF NOT EXISTS mf_parts ("
        " id          INTEGER PRIMARY KEY AUTOINCREMENT,"
        " player_uuid TEXT    NOT NULL,"
        " part_type   INTEGER NOT NULL,"
        " quality     INTEGER NOT NULL DEFAULT 2,"  // 1=poor 2=normal 3=fine
        " quantity    INTEGER NOT NULL DEFAULT 1"
        ");");
    SqlStep();

    // Index for fast per-player lookups
    SqlPrepareQueryCampaign("nwn_marrow",
        "CREATE INDEX IF NOT EXISTS idx_mf_parts_uuid ON mf_parts(player_uuid);");
    SqlStep();

    // Craft log
    SqlPrepareQueryCampaign("nwn_marrow",
        "CREATE TABLE IF NOT EXISTS mf_crafted ("
        " id          INTEGER PRIMARY KEY AUTOINCREMENT,"
        " player_uuid TEXT    NOT NULL,"
        " recipe_id   INTEGER NOT NULL,"
        " quality     INTEGER NOT NULL DEFAULT 2,"
        " crafted_at  INTEGER NOT NULL"
        ");");
    SqlStep();
}

// ----------------------------------------------------------------
// Get all parts for a player — returns JsonArray of objects
// {part_type, quality, quantity}
// ----------------------------------------------------------------

json MfGetParts(object oPC)
{
    string sUUID = GetObjectUUID(oPC);
    SqlPrepareQueryCampaign("nwn_marrow",
        "SELECT part_type, quality, quantity FROM mf_parts"
        " WHERE player_uuid = @uuid ORDER BY part_type, quality DESC;");
    SqlBindString("@uuid", sUUID);

    json jRows = JsonArray();
    while(SqlStep())
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "part_type", JsonInt(SqlGetInt(0)));
        jRow = JsonObjectSet(jRow, "quality",   JsonInt(SqlGetInt(1)));
        jRow = JsonObjectSet(jRow, "quantity",  JsonInt(SqlGetInt(2)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

// ----------------------------------------------------------------
// Get total quantity of a specific part type for a player
// ----------------------------------------------------------------

int MfGetPartCount(object oPC, int nPartType)
{
    string sUUID = GetObjectUUID(oPC);
    SqlPrepareQueryCampaign("nwn_marrow",
        "SELECT COALESCE(SUM(quantity),0) FROM mf_parts"
        " WHERE player_uuid = @uuid AND part_type = @pt;");
    SqlBindString("@uuid", sUUID);
    SqlBindInt("@pt", nPartType);
    if(SqlStep()) return SqlGetInt(0);
    return 0;
}

// ----------------------------------------------------------------
// Add parts — merges into existing row of same type/quality
// ----------------------------------------------------------------

void MfAddPart(object oPC, int nPartType, int nQuality, int nQuantity)
{
    string sUUID = GetObjectUUID(oPC);
    SqlPrepareQueryCampaign("nwn_marrow",
        "SELECT id, quantity FROM mf_parts"
        " WHERE player_uuid = @uuid AND part_type = @pt AND quality = @q LIMIT 1;");
    SqlBindString("@uuid", sUUID);
    SqlBindInt("@pt", nPartType);
    SqlBindInt("@q", nQuality);

    if(SqlStep())
    {
        int nId  = SqlGetInt(0);
        int nOld = SqlGetInt(1);
        SqlPrepareQueryCampaign("nwn_marrow",
            "UPDATE mf_parts SET quantity = @qty WHERE id = @id;");
        SqlBindInt("@qty", nOld + nQuantity);
        SqlBindInt("@id", nId);
        SqlStep();
    }
    else
    {
        SqlPrepareQueryCampaign("nwn_marrow",
            "INSERT INTO mf_parts(player_uuid, part_type, quality, quantity)"
            " VALUES(@uuid, @pt, @q, @n);");
        SqlBindString("@uuid", sUUID);
        SqlBindInt("@pt", nPartType);
        SqlBindInt("@q", nQuality);
        SqlBindInt("@n", nQuantity);
        SqlStep();
    }
}

// ----------------------------------------------------------------
// Consume parts (called on successful craft)
// Removes nQuantity of nPartType from the player's inventory.
// Returns TRUE if enough parts existed.
// ----------------------------------------------------------------

int MfConsumePart(object oPC, int nPartType, int nQuantity)
{
    string sUUID = GetObjectUUID(oPC);
    int nHave = MfGetPartCount(oPC, nPartType);
    if(nHave < nQuantity) return FALSE;

    // Collect rows into JsonArray first — reusing SqlPrepareQueryCampaign
    // inside a while(SqlStep()) loop would reset the cursor.
    SqlPrepareQueryCampaign("nwn_marrow",
        "SELECT id, quantity FROM mf_parts"
        " WHERE player_uuid = @uuid AND part_type = @pt"
        " ORDER BY quality ASC, id ASC;");
    SqlBindString("@uuid", sUUID);
    SqlBindInt("@pt", nPartType);

    json jRows = JsonArray();
    while(SqlStep())
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",  JsonInt(SqlGetInt(0)));
        jRow = JsonObjectSet(jRow, "qty", JsonInt(SqlGetInt(1)));
        jRows = JsonArrayInsert(jRows, jRow);
    }

    int nRemaining = nQuantity;
    int i;
    for(i = 0; i < JsonGetLength(jRows) && nRemaining > 0; i++)
    {
        json jRow = JsonArrayGet(jRows, i);
        int nId   = JsonGetInt(JsonObjectGet(jRow, "id"));
        int nQty  = JsonGetInt(JsonObjectGet(jRow, "qty"));

        if(nQty <= nRemaining)
        {
            SqlPrepareQueryCampaign("nwn_marrow",
                "DELETE FROM mf_parts WHERE id = @id;");
            SqlBindInt("@id", nId);
            SqlStep();
            nRemaining -= nQty;
        }
        else
        {
            SqlPrepareQueryCampaign("nwn_marrow",
                "UPDATE mf_parts SET quantity = quantity - @n WHERE id = @id;");
            SqlBindInt("@n", nRemaining);
            SqlBindInt("@id", nId);
            SqlStep();
            nRemaining = 0;
        }
    }
    return TRUE;
}

// ----------------------------------------------------------------
// Log a craft event
// ----------------------------------------------------------------

void MfLogCraft(object oPC, int nRecipeId, int nQuality)
{
    string sUUID = GetObjectUUID(oPC);
    SqlPrepareQueryCampaign("nwn_marrow",
        "INSERT INTO mf_crafted(player_uuid, recipe_id, quality, crafted_at)"
        " VALUES(@uuid, @r, @q, @t);");
    SqlBindString("@uuid", sUUID);
    SqlBindInt("@r", nRecipeId);
    SqlBindInt("@q", nQuality);
    SqlBindInt("@t", GetCalendarYear() * 365 * 24 + GetCalendarMonth() * 30 * 24 + GetCalendarDay() * 24 + GetTimeHour());
    SqlStep();
}
