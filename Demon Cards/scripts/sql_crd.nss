// sql_crd.nss — Zakrwawione Karty / Demon Cards — persistent storage

void CrdCreateTables()
{
    sqlquery q;

    q = SqlPrepareQueryCampaign("demon_cards",
        "CREATE TABLE IF NOT EXISTS crd_collection ("
        "pc_uuid TEXT NOT NULL, card_id INTEGER NOT NULL, quantity INTEGER DEFAULT 1, "
        "PRIMARY KEY (pc_uuid, card_id))");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("demon_cards",
        "CREATE TABLE IF NOT EXISTS crd_deck ("
        "pc_uuid TEXT NOT NULL, slot INTEGER NOT NULL, card_id INTEGER NOT NULL, "
        "PRIMARY KEY (pc_uuid, slot))");
    SqlStep(q);

    q = SqlPrepareQueryCampaign("demon_cards",
        "CREATE TABLE IF NOT EXISTS crd_stats ("
        "pc_uuid TEXT PRIMARY KEY, wins INTEGER DEFAULT 0, losses INTEGER DEFAULT 0, "
        "games INTEGER DEFAULT 0)");
    SqlStep(q);
}

int CrdHasStarterDeck(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "SELECT COUNT(*) FROM crd_collection WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    if(SqlStep(q)) return SqlGetInt(q, 0) > 0;
    return 0;
}

void CrdAddCard(object oPC, int nCardId, int nQty)
{
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "INSERT INTO crd_collection (pc_uuid, card_id, quantity) VALUES (@uuid, @id, @qty) "
        "ON CONFLICT(pc_uuid, card_id) DO UPDATE SET quantity = quantity + @qty");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt(q, "@id",  nCardId);
    SqlBindInt(q, "@qty", nQty);
    SqlStep(q);
}

int CrdGetCardCount(object oPC, int nCardId)
{
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "SELECT quantity FROM crd_collection WHERE pc_uuid = @uuid AND card_id = @id");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt(q, "@id", nCardId);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

// Returns JsonArray of {card_id, quantity} sorted by card_id
json CrdGetCollection(object oPC)
{
    json jResult = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "SELECT card_id, quantity FROM crd_collection WHERE pc_uuid = @uuid ORDER BY card_id");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "card_id",  JsonInt(SqlGetInt(q, 0)));
        jRow = JsonObjectSet(jRow, "quantity", JsonInt(SqlGetInt(q, 1)));
        jResult = JsonArrayInsert(jResult, jRow);
    }
    return jResult;
}

// Returns JsonArray of card_ids (up to CRD_DECK_SIZE) for active deck
json CrdGetDeck(object oPC)
{
    json jDeck = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "SELECT card_id FROM crd_deck WHERE pc_uuid = @uuid ORDER BY slot");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    while(SqlStep(q))
        jDeck = JsonArrayInsert(jDeck, JsonInt(SqlGetInt(q, 0)));
    return jDeck;
}

void CrdSaveDeck(object oPC, json jDeck)
{
    sqlquery qDel = SqlPrepareQueryCampaign("demon_cards",
        "DELETE FROM crd_deck WHERE pc_uuid = @uuid");
    SqlBindString(qDel, "@uuid", GetObjectUUID(oPC));
    SqlStep(qDel);

    int i, nLen = JsonGetLength(jDeck);
    for(i = 0; i < nLen; i++)
    {
        sqlquery qIns = SqlPrepareQueryCampaign("demon_cards",
            "INSERT INTO crd_deck (pc_uuid, slot, card_id) VALUES (@uuid, @slot, @id)");
        SqlBindString(qIns, "@uuid", GetObjectUUID(oPC));
        SqlBindInt(qIns, "@slot", i);
        SqlBindInt(qIns, "@id",   JsonGetInt(JsonArrayGet(jDeck, i)));
        SqlStep(qIns);
    }
}

void CrdRecordResult(object oPC, int bWon)
{
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "INSERT INTO crd_stats (pc_uuid, wins, losses, games) VALUES (@uuid, @w, @l, 1) "
        "ON CONFLICT(pc_uuid) DO UPDATE SET "
        "wins = wins + @w, losses = losses + @l, games = games + 1");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    SqlBindInt(q, "@w", bWon ? 1 : 0);
    SqlBindInt(q, "@l", bWon ? 0 : 1);
    SqlStep(q);
}

json CrdGetStats(object oPC)
{
    sqlquery q = SqlPrepareQueryCampaign("demon_cards",
        "SELECT wins, losses, games FROM crd_stats WHERE pc_uuid = @uuid");
    SqlBindString(q, "@uuid", GetObjectUUID(oPC));
    json jStats = JsonObject();
    if(SqlStep(q))
    {
        jStats = JsonObjectSet(jStats, "wins",   JsonInt(SqlGetInt(q, 0)));
        jStats = JsonObjectSet(jStats, "losses", JsonInt(SqlGetInt(q, 1)));
        jStats = JsonObjectSet(jStats, "games",  JsonInt(SqlGetInt(q, 2)));
    }
    return jStats;
}
