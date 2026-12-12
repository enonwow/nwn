// ================================================================
// sql_psych.nss  —  Psychometria: schemat bazy danych i zapytania
// ================================================================

void PsychCreateTables()
{
    // Imprints na przedmiotach — rejestrowane zdarzenia bojowe i notatki DM
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "CREATE TABLE IF NOT EXISTS psych_imprints ("
        "  id          INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  item_uuid   TEXT    NOT NULL,"
        "  imp_type    TEXT    NOT NULL,"   // 'kill' | 'death' | 'dm_note'
        "  killer_name TEXT    DEFAULT '',"
        "  victim_name TEXT    DEFAULT '',"
        "  area_name   TEXT    DEFAULT '',"
        "  note_text   TEXT    DEFAULT '',"
        "  created_at  INTEGER DEFAULT (strftime('%s','now'))"
        ")");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("psych",
        "CREATE INDEX IF NOT EXISTS idx_psych_imp_uuid ON psych_imprints(item_uuid)");
    SqlStep(q);

    // Pula wglądu per postać
    q = SqlPrepareQueryCampaign("psych",
        "CREATE TABLE IF NOT EXISTS psych_insight ("
        "  player_uuid TEXT PRIMARY KEY,"
        "  charges     INTEGER DEFAULT 5,"
        "  total_reads INTEGER DEFAULT 0,"
        "  last_rest   INTEGER DEFAULT 0"
        ")");
    SqlStep(q);

    // Dziennik wizji per postać (ograniczony do PSYCH_JOURNAL_MAX wpisów)
    q = SqlPrepareQueryCampaign("psych",
        "CREATE TABLE IF NOT EXISTS psych_vision_log ("
        "  id          INTEGER PRIMARY KEY AUTOINCREMENT,"
        "  player_uuid TEXT    NOT NULL,"
        "  subject     TEXT    DEFAULT '',"   // nazwa przedmiotu / obszaru
        "  read_type   INTEGER DEFAULT 1,"    // PSYCH_READ_* constant
        "  quality     INTEGER DEFAULT 0,"
        "  vision_text TEXT    DEFAULT '',"
        "  roll_val    INTEGER DEFAULT 0,"
        "  created_at  INTEGER DEFAULT (strftime('%s','now'))"
        ")");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("psych",
        "CREATE INDEX IF NOT EXISTS idx_psych_vlog_pc ON psych_vision_log(player_uuid, created_at DESC)");
    SqlStep(q);
}

// ----------------------------------------------------------------
// Insight (ładunki wglądu)
// ----------------------------------------------------------------

void PsychEnsureInsightRow(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "INSERT OR IGNORE INTO psych_insight (player_uuid) VALUES (@uuid)");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

int PsychGetCharges(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT charges FROM psych_insight WHERE player_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

void PsychSetCharges(object oPC, int nCharges)
{
    if(nCharges < 0) nCharges = 0;
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "UPDATE psych_insight SET charges = @c WHERE player_uuid = @uuid");
    SqlBindInt(q,    "@c",    nCharges);
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

void PsychConsumeCharge(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "UPDATE psych_insight SET charges = MAX(0, charges - 1), total_reads = total_reads + 1 WHERE player_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

void PsychRestoreChargesOnRest(object oPC, int nAmount)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "UPDATE psych_insight SET charges = MIN(5, charges + @n), last_rest = strftime('%s','now') WHERE player_uuid = @uuid");
    SqlBindInt(q,    "@n",    nAmount);
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlStep(q);
}

int PsychGetTotalReads(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT total_reads FROM psych_insight WHERE player_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// ----------------------------------------------------------------
// Imprints
// ----------------------------------------------------------------

void PsychAddKillImprint(string sItemUuid, string sKillerName, string sVictimName, string sAreaName)
{
    // Keep at most 5 imprints per item to avoid bloat
    sqlquery qDel = SqlPrepareQueryCampaign("psych",
        "DELETE FROM psych_imprints WHERE item_uuid = @uuid AND id NOT IN "
        "(SELECT id FROM psych_imprints WHERE item_uuid = @uuid ORDER BY id DESC LIMIT 4)");
    SqlBindString(qDel, "@uuid", sItemUuid);
    SqlStep(qDel);

    sqlquery q = SqlPrepareQueryCampaign("psych",
        "INSERT INTO psych_imprints (item_uuid, imp_type, killer_name, victim_name, area_name) "
        "VALUES (@uuid, 'kill', @killer, @victim, @area)");
    SqlBindString(q, "@uuid",   sItemUuid);
    SqlBindString(q, "@killer", sKillerName);
    SqlBindString(q, "@victim", sVictimName);
    SqlBindString(q, "@area",   sAreaName);
    SqlStep(q);
}

void PsychAddDeathImprint(string sItemUuid, string sOwnerName, string sAreaName)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "INSERT INTO psych_imprints (item_uuid, imp_type, victim_name, area_name) "
        "VALUES (@uuid, 'death', @owner, @area)");
    SqlBindString(q, "@uuid",  sItemUuid);
    SqlBindString(q, "@owner", sOwnerName);
    SqlBindString(q, "@area",  sAreaName);
    SqlStep(q);
}

// Returns JsonArray of imprint objects: [{type, killer, victim, area, created_at}, ...]
json PsychGetImprints(string sItemUuid)
{
    json jResult = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT imp_type, killer_name, victim_name, area_name, created_at "
        "FROM psych_imprints WHERE item_uuid = @uuid ORDER BY created_at DESC LIMIT 5");
    SqlBindString(q, "@uuid", sItemUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "type",    JsonString(SqlGetString(q, 0)));
        jRow = JsonObjectSet(jRow, "killer",  JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "victim",  JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "area",    JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "ts",      JsonInt(SqlGetInt(q, 4)));
        jResult = JsonArrayInsert(jResult, jRow);
    }
    return jResult;
}

// ----------------------------------------------------------------
// Vision log
// ----------------------------------------------------------------

void PsychAddVisionLog(object oPC, string sSubject, int nReadType, int nQuality, string sVisionText, int nRoll)
{
    // Prune oldest entries beyond limit
    sqlquery qPrune = SqlPrepareQueryCampaign("psych",
        "DELETE FROM psych_vision_log WHERE player_uuid = @uuid AND id NOT IN "
        "(SELECT id FROM psych_vision_log WHERE player_uuid = @uuid ORDER BY id DESC LIMIT 29)");
    SqlBindString(qPrune, "@uuid", GetObjectUUID(oPC));
    SqlStep(qPrune);

    sqlquery q = SqlPrepareQueryCampaign("psych",
        "INSERT INTO psych_vision_log (player_uuid, subject, read_type, quality, vision_text, roll_val) "
        "VALUES (@uuid, @subj, @rtype, @qual, @text, @roll)");
    SqlBindString(q, "@uuid",  GetObjectUUID(oPC));
    SqlBindString(q, "@subj",  sSubject);
    SqlBindInt(q,    "@rtype", nReadType);
    SqlBindInt(q,    "@qual",  nQuality);
    SqlBindString(q, "@text",  sVisionText);
    SqlBindInt(q,    "@roll",  nRoll);
    SqlStep(q);
}

// Returns JsonArray of log rows newest first: [{id, subject, read_type, quality, vision_text, roll_val, created_at}, ...]
json PsychGetVisionLog(object oPC)
{
    json jResult = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT id, subject, read_type, quality, vision_text, roll_val, created_at "
        "FROM psych_vision_log WHERE player_uuid = @uuid ORDER BY id DESC LIMIT 30");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt(SqlGetInt(q, 0)));
        jRow = JsonObjectSet(jRow, "subject",     JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "read_type",   JsonInt(SqlGetInt(q, 2)));
        jRow = JsonObjectSet(jRow, "quality",     JsonInt(SqlGetInt(q, 3)));
        jRow = JsonObjectSet(jRow, "vision_text", JsonString(SqlGetString(q, 4)));
        jRow = JsonObjectSet(jRow, "roll_val",    JsonInt(SqlGetInt(q, 5)));
        jRow = JsonObjectSet(jRow, "created_at",  JsonInt(SqlGetInt(q, 6)));
        jResult = JsonArrayInsert(jResult, jRow);
    }
    return jResult;
}

// Returns single log entry by id
json PsychGetVisionById(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT id, subject, read_type, quality, vision_text, roll_val, created_at "
        "FROM psych_vision_log WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",          JsonInt(SqlGetInt(q, 0)));
    jRow = JsonObjectSet(jRow, "subject",     JsonString(SqlGetString(q, 1)));
    jRow = JsonObjectSet(jRow, "read_type",   JsonInt(SqlGetInt(q, 2)));
    jRow = JsonObjectSet(jRow, "quality",     JsonInt(SqlGetInt(q, 3)));
    jRow = JsonObjectSet(jRow, "vision_text", JsonString(SqlGetString(q, 4)));
    jRow = JsonObjectSet(jRow, "roll_val",    JsonInt(SqlGetInt(q, 5)));
    jRow = JsonObjectSet(jRow, "created_at",  JsonInt(SqlGetInt(q, 6)));
    return jRow;
}

// Formats unix timestamp as "DD.MM.RRRR"
string PsychFormatDate(int nUnix)
{
    sqlquery q = SqlPrepareQueryCampaign("psych",
        "SELECT strftime('%d.%m.%Y', @ts, 'unixepoch')");
    SqlBindInt(q, "@ts", nUnix);
    if(SqlStep(q)) return SqlGetString(q, 0);
    return "??";
}
