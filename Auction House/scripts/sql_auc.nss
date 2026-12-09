void AucCreateTables()
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "CREATE TABLE IF NOT EXISTS auc_listings ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "seller_uuid TEXT NOT NULL,"
        "seller_name TEXT NOT NULL,"
        "item_json TEXT NOT NULL,"
        "item_name TEXT NOT NULL,"
        "item_icon TEXT NOT NULL DEFAULT '',"
        "start_price INTEGER NOT NULL DEFAULT 1,"
        "buyout_price INTEGER NOT NULL DEFAULT 0,"
        "current_bid INTEGER NOT NULL DEFAULT 0,"
        "bidder_uuid TEXT NOT NULL DEFAULT '',"
        "bidder_name TEXT NOT NULL DEFAULT '',"
        "expires_at INTEGER NOT NULL,"
        "created_at INTEGER NOT NULL,"
        "status INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);

    // 0 = active, 1 = sold (highest bid), 2 = expired (no bids), 3 = cancelled by seller

    q = SqlPrepareQueryCampaign("auc",
        "CREATE TABLE IF NOT EXISTS auc_outbox ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "target_uuid TEXT NOT NULL,"
        "gold INTEGER NOT NULL DEFAULT 0,"
        "item_json TEXT NOT NULL DEFAULT '',"
        "item_name TEXT NOT NULL DEFAULT '',"
        "message TEXT NOT NULL DEFAULT '',"
        "created_at INTEGER NOT NULL DEFAULT 0"
        ")");
    SqlStep(q);
}

json AucGetListings()
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, seller_name, item_name, item_icon, start_price, buyout_price,"
        " current_bid, bidder_name, expires_at"
        " FROM auc_listings WHERE status = 0 ORDER BY created_at DESC LIMIT 50");
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",           JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "seller_name",  JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "item_name",    JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "item_icon",    JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "start_price",  JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "buyout_price", JsonInt   (SqlGetInt   (q, 5)));
        jRow = JsonObjectSet(jRow, "current_bid",  JsonInt   (SqlGetInt   (q, 6)));
        jRow = JsonObjectSet(jRow, "bidder_name",  JsonString(SqlGetString(q, 7)));
        jRow = JsonObjectSet(jRow, "expires_at",   JsonInt   (SqlGetInt   (q, 8)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

json AucGetListingById(int nId)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, seller_uuid, seller_name, item_json, item_name, item_icon,"
        " start_price, buyout_price, current_bid, bidder_uuid, bidder_name,"
        " expires_at, status"
        " FROM auc_listings WHERE id = @id");
    SqlBindInt(q, "@id", nId);
    if(!SqlStep(q)) return JsonNull();
    json jRow = JsonObject();
    jRow = JsonObjectSet(jRow, "id",           JsonInt   (SqlGetInt   (q, 0)));
    jRow = JsonObjectSet(jRow, "seller_uuid",  JsonString(SqlGetString(q, 1)));
    jRow = JsonObjectSet(jRow, "seller_name",  JsonString(SqlGetString(q, 2)));
    jRow = JsonObjectSet(jRow, "item_json",    JsonString(SqlGetString(q, 3)));
    jRow = JsonObjectSet(jRow, "item_name",    JsonString(SqlGetString(q, 4)));
    jRow = JsonObjectSet(jRow, "item_icon",    JsonString(SqlGetString(q, 5)));
    jRow = JsonObjectSet(jRow, "start_price",  JsonInt   (SqlGetInt   (q, 6)));
    jRow = JsonObjectSet(jRow, "buyout_price", JsonInt   (SqlGetInt   (q, 7)));
    jRow = JsonObjectSet(jRow, "current_bid",  JsonInt   (SqlGetInt   (q, 8)));
    jRow = JsonObjectSet(jRow, "bidder_uuid",  JsonString(SqlGetString(q, 9)));
    jRow = JsonObjectSet(jRow, "bidder_name",  JsonString(SqlGetString(q, 10)));
    jRow = JsonObjectSet(jRow, "expires_at",   JsonInt   (SqlGetInt   (q, 11)));
    jRow = JsonObjectSet(jRow, "status",       JsonInt   (SqlGetInt   (q, 12)));
    return jRow;
}

json AucGetMyListings(string sUuid)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, item_name, item_icon, start_price, buyout_price,"
        " current_bid, bidder_name, expires_at"
        " FROM auc_listings WHERE seller_uuid = @uuid AND status = 0"
        " ORDER BY created_at DESC");
    SqlBindString(q, "@uuid", sUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",           JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "item_name",    JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "item_icon",    JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "start_price",  JsonInt   (SqlGetInt   (q, 3)));
        jRow = JsonObjectSet(jRow, "buyout_price", JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "current_bid",  JsonInt   (SqlGetInt   (q, 5)));
        jRow = JsonObjectSet(jRow, "bidder_name",  JsonString(SqlGetString(q, 6)));
        jRow = JsonObjectSet(jRow, "expires_at",   JsonInt   (SqlGetInt   (q, 7)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

json AucGetMyBids(string sUuid)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, item_name, item_icon, seller_name, current_bid, expires_at"
        " FROM auc_listings WHERE bidder_uuid = @uuid AND status = 0"
        " ORDER BY expires_at ASC");
    SqlBindString(q, "@uuid", sUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",          JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "item_name",   JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "item_icon",   JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "seller_name", JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "current_bid", JsonInt   (SqlGetInt   (q, 4)));
        jRow = JsonObjectSet(jRow, "expires_at",  JsonInt   (SqlGetInt   (q, 5)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    return jRows;
}

int AucGetMyActiveCount(string sUuid)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT COUNT(*) FROM auc_listings WHERE seller_uuid = @uuid AND status = 0");
    SqlBindString(q, "@uuid", sUuid);
    if(SqlStep(q)) return SqlGetInt(q, 0);
    return 0;
}

int AucCreateListing(string sSellerUuid, string sSellerName,
                     string sItemJson, string sItemName, string sItemIcon,
                     int nStartPrice, int nBuyoutPrice, int nDurationDays)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "INSERT INTO auc_listings"
        " (seller_uuid, seller_name, item_json, item_name, item_icon,"
        "  start_price, buyout_price, expires_at, created_at)"
        " VALUES (@suuid, @sname, @ijson, @iname, @iicon, @sprice, @bprice,"
        "  strftime('%s','now') + @dur * 86400, strftime('%s','now'))");
    SqlBindString(q, "@suuid",  sSellerUuid);
    SqlBindString(q, "@sname",  sSellerName);
    SqlBindString(q, "@ijson",  sItemJson);
    SqlBindString(q, "@iname",  sItemName);
    SqlBindString(q, "@iicon",  sItemIcon);
    SqlBindInt   (q, "@sprice", nStartPrice);
    SqlBindInt   (q, "@bprice", nBuyoutPrice);
    SqlBindInt   (q, "@dur",    nDurationDays);
    SqlStep(q);
    sqlquery qId = SqlPrepareQueryCampaign("auc", "SELECT last_insert_rowid()");
    if(SqlStep(qId)) return SqlGetInt(qId, 0);
    return 0;
}

void AucUpdateBid(int nId, string sBidderUuid, string sBidderName, int nBid)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "UPDATE auc_listings SET current_bid = @bid, bidder_uuid = @buuid, bidder_name = @bname"
        " WHERE id = @id AND status = 0");
    SqlBindInt   (q, "@bid",   nBid);
    SqlBindString(q, "@buuid", sBidderUuid);
    SqlBindString(q, "@bname", sBidderName);
    SqlBindInt   (q, "@id",    nId);
    SqlStep(q);
}

void AucSetStatus(int nId, int nStatus)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "UPDATE auc_listings SET status = @s WHERE id = @id");
    SqlBindInt(q, "@s",  nStatus);
    SqlBindInt(q, "@id", nId);
    SqlStep(q);
}

void AucAddOutbox(string sTargetUuid, int nGold, string sItemJson, string sItemName, string sMsg)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "INSERT INTO auc_outbox (target_uuid, gold, item_json, item_name, message, created_at)"
        " VALUES (@tuuid, @gold, @ijson, @iname, @msg, strftime('%s','now'))");
    SqlBindString(q, "@tuuid", sTargetUuid);
    SqlBindInt   (q, "@gold",  nGold);
    SqlBindString(q, "@ijson", sItemJson);
    SqlBindString(q, "@iname", sItemName);
    SqlBindString(q, "@msg",   sMsg);
    SqlStep(q);
}

json AucConsumeOutbox(string sUuid)
{
    json jRows = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, gold, item_json, item_name, message FROM auc_outbox WHERE target_uuid = @uuid");
    SqlBindString(q, "@uuid", sUuid);
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",        JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "gold",      JsonInt   (SqlGetInt   (q, 1)));
        jRow = JsonObjectSet(jRow, "item_json", JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "item_name", JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "message",   JsonString(SqlGetString(q, 4)));
        jRows = JsonArrayInsert(jRows, jRow);
    }
    sqlquery qDel = SqlPrepareQueryCampaign("auc",
        "DELETE FROM auc_outbox WHERE target_uuid = @uuid");
    SqlBindString(qDel, "@uuid", sUuid);
    SqlStep(qDel);
    return jRows;
}

// Processes expired active auctions, writes results to outbox.
// Called lazily on window open and player enter.
void AucProcessExpired()
{
    json jExpired = JsonArray();
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT id, seller_uuid, seller_name, item_json, item_name,"
        " current_bid, bidder_uuid, bidder_name"
        " FROM auc_listings WHERE status = 0 AND expires_at <= strftime('%s','now')");
    while(SqlStep(q))
    {
        json jRow = JsonObject();
        jRow = JsonObjectSet(jRow, "id",           JsonInt   (SqlGetInt   (q, 0)));
        jRow = JsonObjectSet(jRow, "seller_uuid",  JsonString(SqlGetString(q, 1)));
        jRow = JsonObjectSet(jRow, "seller_name",  JsonString(SqlGetString(q, 2)));
        jRow = JsonObjectSet(jRow, "item_json",    JsonString(SqlGetString(q, 3)));
        jRow = JsonObjectSet(jRow, "item_name",    JsonString(SqlGetString(q, 4)));
        jRow = JsonObjectSet(jRow, "current_bid",  JsonInt   (SqlGetInt   (q, 5)));
        jRow = JsonObjectSet(jRow, "bidder_uuid",  JsonString(SqlGetString(q, 6)));
        jRow = JsonObjectSet(jRow, "bidder_name",  JsonString(SqlGetString(q, 7)));
        jExpired = JsonArrayInsert(jExpired, jRow);
    }

    int i;
    int nCount = JsonGetLength(jExpired);
    for(i = 0; i < nCount; i++)
    {
        json jRow        = JsonArrayGet(jExpired, i);
        int    nId       = JsonGetInt   (JsonObjectGet(jRow, "id"));
        string sSelUuid  = JsonGetString(JsonObjectGet(jRow, "seller_uuid"));
        string sItemJson = JsonGetString(JsonObjectGet(jRow, "item_json"));
        string sItemName = JsonGetString(JsonObjectGet(jRow, "item_name"));
        int    nBid      = JsonGetInt   (JsonObjectGet(jRow, "current_bid"));
        string sBidUuid  = JsonGetString(JsonObjectGet(jRow, "bidder_uuid"));

        if(sBidUuid != "" && nBid > 0)
        {
            int nFee        = nBid * AUC_FEE_PERCENT / 100;
            int nSellerGets = nBid - nFee;
            AucAddOutbox(sSelUuid,  nSellerGets, "", "",
                "Sprzedano: " + sItemName + " za " + IntToString(nSellerGets) + " sz. (po opłacie " + IntToString(AUC_FEE_PERCENT) + "%).");
            AucAddOutbox(sBidUuid, 0, sItemJson, sItemName,
                "Wygrałeś licytację: " + sItemName + ".");
            AucSetStatus(nId, 1);
        }
        else
        {
            AucAddOutbox(sSelUuid, 0, sItemJson, sItemName,
                "Aukcja wygasła bez ofert. Zwrócono: " + sItemName + ".");
            AucSetStatus(nId, 2);
        }
    }
}

string AucFormatTimeLeft(int nExpiresAt)
{
    sqlquery q = SqlPrepareQueryCampaign("auc",
        "SELECT MAX(0, @exp - CAST(strftime('%s','now') AS INTEGER))");
    SqlBindInt(q, "@exp", nExpiresAt);
    if(!SqlStep(q)) return "?";
    int nSecs = SqlGetInt(q, 0);
    if(nSecs <= 0)    return "Wygasła";
    if(nSecs < 3600)  return IntToString(nSecs / 60) + "m";
    if(nSecs < 86400) return IntToString(nSecs / 3600) + "h";
    return IntToString(nSecs / 86400) + "d";
}

string AucFormatPrice(int nPrice)
{
    if(nPrice <= 0) return "—";
    return IntToString(nPrice) + " sz.";
}
